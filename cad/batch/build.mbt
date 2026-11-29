///|
pub fn build(input_path : String, output : String) -> Unit raise {
  let input = @fs.read_file_to_bytes(input_path)
  let text = @fs.read_file_to_string(input_path)
  let (project, parts, envelopes, assembly, instances) = decode(text)
  if @fs.path_exists(output) {
    assert_true(
      @fs.is_dir(output) && @fs.read_dir(output).is_empty(),
      msg="CAD output must be an empty directory",
    )
  } else {
    @fs.create_dir(output)
  }
  let meshes : Map[String, @solid.Mesh] = Map([])
  let rows : Array[Json] = []
  for p in parts {
    println("MoonMold: \{p.part}")
    let solid = p.shape.mesh()
    let (mesh, repaired, span) = solid.mesh().seal_numerical_gaps()
    let volume = solid.volume()
    let topology = mesh.topology()
    assert_true(
      volume > 0 && (volume - mesh.volume()).abs() < volume * 0.0001,
      msg="mesh volume diverged from solid",
    )
    assert_eq(topology.boundary_edges, 0, msg="open mesh: " + p.part)
    assert_eq(topology.nonmanifold_edges, 0, msg="nonmanifold mesh: " + p.part)
    assert_eq(
      topology.orientation_errors,
      0,
      msg="inconsistent mesh orientation: " + p.part,
    )
    meshes[p.part] = mesh
    let archive = @format.three_mf(mesh)
    let preview = @format.png(mesh)
    let recipe = Json::object({
      "schema": Json::string("vectie.moonmold.shape.v1"),
      "part": Json::string(p.part),
      "units": Json::string("mm"),
      "shape": @json.ToJson::to_json(p.shape),
    }).stringify(indent=2)
    @fs.write_bytes_to_file(output + "/" + p.part + ".3mf", archive)
    @fs.write_bytes_to_file(output + "/" + p.part + ".png", preview)
    @fs.write_string_to_file(output + "/" + p.part + ".recipe.json", recipe)
    rows.push(
      Json::object({
        "part": Json::string(p.part),
        "quantity": Json::number(p.quantity.to_double()),
        "density_kg_per_mm3": Json::number(p.density_kg_per_mm3),
        "volume_mm3": Json::number(volume),
        "mass_kg": Json::number(volume * p.density_kg_per_mm3),
        "triangles": Json::number(mesh.triangles.length().to_double()),
        "sealed_numerical_loops": Json::number(repaired.to_double()),
        "maximum_sealed_loop_span_mm": Json::number(span),
        "topology": @json.ToJson::to_json(topology),
        "mesh_crc32": Json::string(@format.crc32(archive).to_string()),
        "png_crc32": Json::string(@format.crc32(preview).to_string()),
      }),
    )
  }
  for p in envelopes {
    meshes[p.part] = p.shape.mesh().mesh()
  }
  @fs.write_string_to_file(
    output + "/assembly.json",
    assembly.stringify(indent=2),
  )
  let scene = @format.scene_three_mf(
    meshes.to_array(),
    instances.map(i => (i.part, i.frame)),
  )
  @fs.write_bytes_to_file(output + "/assembly.3mf", scene)
  let combined = @solid.combine_meshes(
    instances.map(i => meshes[i.part].transform(i.frame)),
  )
  let preview = @format.png(combined, size=1400)
  @fs.write_bytes_to_file(output + "/assembly.png", preview)
  @fs.write_string_to_file(
    output + "/manifest.json",
    Json::object({
      "schema": Json::string("vectie.moonmold.native-cad.report.v1"),
      "project": Json::string(project),
      "implementation": Json::string("MoonMold native MoonBit CAD"),
      "request_crc32": Json::string(@format.crc32(input).to_string()),
      "weld_tolerance_mm": Json::number(@solid.WELD_TOLERANCE_MM),
      "construction_release": Json::boolean(false),
      "parts": Json::array(rows),
      "assembly_crc32": Json::string(@format.crc32(scene).to_string()),
      "assembly_png_crc32": Json::string(@format.crc32(preview).to_string()),
    }).stringify(indent=2),
  )
  println(
    "MoonMold exported \{parts.length()} part definitions; engineering review only.",
  )
}
