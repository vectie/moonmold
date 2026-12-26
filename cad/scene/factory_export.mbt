///|
/// Generate an editable native scene for each distinct station arrangement.
/// Return (geometry report, coordinate inputs, scene directory and scene text).
/// The report describes only static envelopes. It cannot authorize equipment.
///
/// ```mbt check
/// test {
///   let job =
///     #|{"schema":"moonsuite.factory.job.v1","factory_id":"factory-01",
///     #|"product_id":"t2-compute","revision":"rev-n","board_mm":[122,111.5,1.6],
///     #|"payload_kg":1,"cases":[{"id":"t1-standard","platform":"t1",
///     #|"layout":"standard","wrist_mm":110,"pick_mm":[260,300,800],
///     #|"place_mm":[400,150,800],"yaw_deg":60}]}
///   let (report, _, scenes) = @scene.plan_factory(job)
///   assert_true(
///     report is { "released": false, "cases": [{ "fits": true, .. }], .. },
///   )
///   assert_eq(scenes[0].0, "cell-1")
/// }
/// ```
pub fn plan_factory(
  text : String,
) -> (Json, Json, Array[(String, String)]) raise {
  let job = decode_factory(text)
  let board = job.board()
  let scenes = []
  let layouts : Map[String, String] = Map([])
  let cases = []
  for c in job.cases {
    let cell = cell_for(board, c)
    // A different platform, approach or wrist does not move a bench
    // object. A shifted tray requires new evidence even for the same id.
    let key = @json.to_json((c.pick_mm, c.place_mm)).stringify()
    let dir = match layouts.get(key) {
      Some(existing) => existing
      None => {
        let dir = "cell-\{scenes.length()+1}"
        layouts[key] = dir
        scenes.push((dir, @json.to_json(cell.scene()).stringify(indent=2)))
        dir
      }
    }
    cases.push(cell.geometry(c, dir, job.population))
  }
  let report : Json = {
    "schema": "moonsuite.factory.geometry.v1",
    "generator": FACTORY_PROTOCOL,
    "factory_id": job.factory_id,
    "product_id": job.product_id,
    "revision": job.revision,
    "board_mm": @json.to_json(job.board_mm),
    "population": job.population,
    "payload_kg": job.payload_kg,
    "populated_pickup": {
      "cup_mm": 24,
      "obstruction_local": board.blocker().bounds(),
      "gap_mm": board.blocker().cup_gap(),
    },
    "mount_pitch_mm": [board.pitch_x, board.pitch_y],
    "mount_diameter_mm": 3.2,
    "mount_centres_mm": @json.to_json(board.mounts().map(p => (p.x, p.y))),
    "frame": "floor_mm_x_forward_y_left_z_up",
    "scope": "nominal_station_footprints_and_bare_board",
    "cases": Json::array(cases),
    "measured": false,
    "released": false,
    "physical_effects": false,
  }
  (report, @json.to_json(job), scenes)
}

///|
/// Write a fresh directory of Factory 01 scenes. Publish geometry.json only
/// after every scene passes native solid evaluation and export.
///
/// ```mbt check
/// test {
///   let write : (String, String) -> Unit raise = @scene.export_factory
///   ignore(write)
/// }
/// ```
pub fn export_factory(input : String, output : String) -> Unit raise {
  let (report, parameters, scenes) = plan_factory(
    @fs.read_file_to_string(input),
  )
  if @fs.path_exists(output) {
    guard @fs.is_dir(output) && @fs.read_dir(output).is_empty() else {
      fail("factory output must be empty")
    }
  } else {
    @fs.create_dir(output)
  }
  @fs.write_string_to_file(
    output + "/parameters.json",
    parameters.stringify(indent=2),
  )
  for (dir, scene) in scenes {
    write_scene(scene, output + "/" + dir)
  }
  @fs.write_string_to_file(
    output + "/geometry.json",
    report.stringify(indent=2),
  )
}
