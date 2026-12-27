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
  ignore(Compiler::new().build(text, output))
}

///|
/// A local compilation session. Only a completed export advances the snapshot.
pub struct Compiler {
  priv mut previous : Generation?
}

///|
/// Start an empty session.
///
/// ```mbt check
/// test {
///   let _compiler = @scene.Compiler::new()
/// }
/// ```
pub fn Compiler::new() -> Compiler {
  { previous: None, }
}

///|
/// Export one scene and return ephemeral compile counts separately from evidence.
///
/// ```mbt check
/// test {
///   let run : (@scene.Compiler, String, String) -> Json raise = @scene.Compiler::build
///   ignore(run)
/// }
/// ```
pub fn Compiler::build(
  self : Compiler,
  text : String,
  output : String,
) -> Json raise {
  let scene = decode_scene(text)
  let generation = scene.compile(self.previous)
  let mut triangles = 0
  let surfaces = scene.objects.mapi((i, obj) => {
    let s = generation.surface(i, obj.id)
    triangles += s.mesh.triangles.length()
    guard triangles <= 500000 else {
      fail("native scene exceeds triangle budget")
    }
    s
  })
  prepare_directory(output)
  let meshes : Array[(@solid.Mesh, Int32)] = []
  let parts : Array[(String, String, Int32, @solid.Mesh)] = []
  let rows : Array[Json] = []
  let files : Array[Json] = []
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
    let { mesh, repairs, span, volume, topology: topo, engineering, } = surfaces[i]
    meshes.push((mesh, obj.rgb))
    if !obj.presentation_only {
      parts.push((obj.id, obj.material, obj.rgb, mesh))
      let limits = match engineering {
        Ok((body, _)) => {
          let (low, high) = body.bounds()
          [low, high]
        }
        Err(_) => mesh.vertices
      }
      for p in limits {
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
      "mesh_volume_mm3": mesh.volume(),
      "geometry": match engineering {
        Ok((b, m)) =>
          (
            {
              "kind": "brep",
              "properties": Json(m),
              "vertices": b.vertices.length(),
              "edges": b.edges.length(),
              "faces": b.faces.length(),
              "shells": b.shells.length(),
            } : Json)
        Err(why) => ({ "kind": "polygon", "reason": why } : Json)
      },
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
  generation.polygons.clear()
  self.previous = Some(generation)
  generation.stats()
}

///|
fn prepare_directory(output : String) -> Unit raise {
  if @fs.path_exists(output) {
    guard @fs.is_dir(output) && @fs.read_dir(output).is_empty() else {
      fail("scene output must be empty")
    }
  } else {
    @fs.create_dir(output)
  }
}
