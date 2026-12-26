///|
/// Compile a versioned native scene into an empty local output directory.
/// Emit the manifest last, only after every named component and view succeeds.
///
/// ```mbt check
/// test {
///   let export_scene : (String, String) -> Unit raise = @scene.export_scene
///   ignore(export_scene)
/// }
/// ```
pub fn export_scene(input : String, output : String) -> Unit raise {
  write_scene(@fs.read_file_to_string(input), output)
}

///|
fn write_scene(text : String, output : String) -> Unit raise {
  let scene = decode_scene(text)
  if @fs.path_exists(output) {
    guard @fs.is_dir(output) && @fs.read_dir(output).is_empty() else {
      fail("scene output must be empty")
    }
  } else {
    @fs.create_dir(output)
  }
  let meshes : Array[(@solid.Mesh, Int32)] = []
  let parts : Array[(String, String, Int32, @solid.Mesh)] = []
  let rows : Array[Json] = []
  let files : Array[Json] = []
  let budget = Budget::{ remaining: 6000, }
  let mut triangles = 0
  let lo = [1.0e30, 1.0e30, 1.0e30]
  let hi = [-1.0e30, -1.0e30, -1.0e30]
  fn save(name : String, bytes : Bytes) -> Unit raise {
    @fs.write_bytes_to_file(output + "/" + name, bytes)
    files.push({
      "name": name,
      "bytes": bytes.length(),
      "crc32": @format.crc32(bytes).to_string(),
    })
  }
  for i, obj in scene.objects {
    let body = obj.shape.evaluate(budget, 0)
    guard !body.faces.is_empty() else { fail("empty object: " + obj.id) }
    let (mesh, repairs, span) = body.compact_mesh().seal_numerical_gaps()
    triangles += mesh.triangles.length()
    guard triangles <= 500000 else {
      fail("native scene exceeds triangle budget")
    }
    let topo = mesh.topology()
    let volume = body.volume()
    guard volume > 0 &&
      (volume - mesh.volume()).abs() < volume * 0.0001 &&
      topo.boundary_edges == 0 &&
      topo.orientation_errors == 0 &&
      topo.nonmanifold_edges == 0 else {
      fail(
        "invalid solid " +
        obj.id +
        " " +
        @json.ToJson::to_json(topo).stringify(),
      )
    }
    meshes.push((mesh, obj.rgb))
    if !obj.presentation_only {
      parts.push((obj.id, obj.material, obj.rgb, mesh))
      for p in mesh.vertices {
        for k, v in [p.x, p.y, p.z] {
          lo[k] = Double::min(lo[k], v)
          hi[k] = Double::max(hi[k], v)
        }
      }
      save("part-\{i}.stl", mesh.stl())
    }
    rows.push({
      "id": obj.id,
      "material": obj.material,
      "presentation_only": obj.presentation_only,
      "volume_mm3": volume,
      "triangles": mesh.triangles.length(),
      "topology": @json.ToJson::to_json(topo),
      "sealed_numerical_loops": repairs,
      "maximum_sealed_loop_span_mm": span,
    })
  }
  save("model.glb", @format.scene_glb(parts))
  save("model.stl", @solid.combine_meshes(parts.map(p => p.3)).stl())
  save(
    "model.3mf",
    @format.scene_three_mf(
      parts.map(p => (p.0, p.3)),
      parts.map(p => (p.0, @solid.identity())),
    ),
  )
  for view in scene.views {
    let visible = []
    for i, obj in scene.objects {
      if !view.hide.contains(obj.id) {
        visible.push(meshes[i])
      }
    }
    save(
      view.name + ".png",
      @format.scene_png(visible, view.width, view.height, view.eye, view.up),
    )
  }
  @fs.write_string_to_file(output + "/model.scene.json", text)
  let report : Json = {
    "schema": "vectie.moonmold.native-scene.report.v1",
    "source": "model.scene.json",
    "units": "mm",
    "coordinate_frame": "z-up-right-handed",
    "bounds_mm": {
      "min": @json.ToJson::to_json(lo),
      "max": @json.ToJson::to_json(hi),
    },
    "objects": Json::array(rows),
    "files": Json::array(files),
    "physical_effects": false,
    "construction_release": false,
    "simulation_evidence": false,
  }
  @fs.write_string_to_file(
    output + "/scene-manifest.json",
    report.stringify(indent=2),
  )
}
