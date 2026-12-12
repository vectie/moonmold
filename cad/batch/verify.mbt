///|
pub fn verify(input_path : String, output : String) -> Unit raise {
  verify_files(input_path, output, false)
}

///|
/// Check the editable assembly companion as well as the v1 export evidence.
///
/// ```mbt check
/// test {
///   let check_files : (String, String) -> Unit raise = @batch.verify_editable
///   ignore(check_files)
/// }
/// ```
pub fn verify_editable(input_path : String, output : String) -> Unit raise {
  verify_files(input_path, output, true)
}

///|
fn verify_files(
  input_path : String,
  output : String,
  editable : Bool,
) -> Unit raise {
  let input = @fs.read_file_to_bytes(input_path)
  let (project, expected, _, assembly, _) = decode(
    @fs.read_file_to_string(input_path),
  )
  if editable {
    let file = output + "/assembly.json"
    assert_true(@fs.path_exists(file), msg="missing assembly.json")
    let saved = @json.parse(@fs.read_file_to_string(file))
    assert_eq(
      saved,
      assembly,
      msg="assembly.json differs from the supplied request",
    )
    for p in expected {
      let name = p.part + ".recipe.json"
      assert_true(@fs.path_exists(output + "/" + name), msg="missing " + name)
    }
  }
  let report = @json.parse(@fs.read_file_to_string(output + "/manifest.json"))
  guard report
    is {
      "schema": String("vectie.moonmold.native-cad.report.v1"),
      "project": String(name),
      "request_crc32": String(input_crc),
      "weld_tolerance_mm": Number(tolerance, ..),
      "construction_release": False,
      "parts": Array(rows),
      "assembly_crc32": String(scene_crc),
      "assembly_png_crc32": String(scene_png_crc),
      ..
    } else {
    fail("invalid MoonMold CAD report")
  }
  assert_eq(name, project)
  assert_eq(input_crc, @format.crc32(input).to_string())
  assert_eq(tolerance, @solid.WELD_TOLERANCE_MM)
  assert_eq(rows.length(), expected.length())
  let names : Map[String, Bool] = Map([])
  for p in expected {
    let matches = rows.filter(row => {
      row is { "part": String(name), .. } && name == p.part
    })
    assert_eq(matches.length(), 1, msg="missing or duplicate part report")
    let row = matches[0]
    guard row
      is {
        "part": String(name),
        "quantity": Number(qty, ..),
        "density_kg_per_mm3": Number(density, ..),
        "volume_mm3": Number(volume, ..),
        "mass_kg": Number(mass, ..),
        "mesh_crc32": String(mesh_crc),
        "png_crc32": String(png_crc),
        "maximum_sealed_loop_span_mm": Number(span, ..),
        "topology": {
          "boundary_edges": Number(boundary, ..),
          "nonmanifold_edges": Number(nonmanifold, ..),
          "orientation_errors": Number(orientation, ..),
          ..
        },
        ..
      } else {
      fail("invalid part report")
    }
    assert_true(!names.contains(name))
    names[name] = true
    assert_eq(qty, p.quantity.to_double())
    assert_eq(density, p.density_kg_per_mm3)
    assert_true(volume > 0 && (mass - volume * density).abs() < 0.000000001)
    assert_eq(boundary, 0)
    assert_eq(nonmanifold, 0)
    assert_eq(orientation, 0)
    assert_true(span >= 0 && span <= 0.001)
    assert_eq(
      mesh_crc,
      @format.crc32(@fs.read_file_to_bytes(output + "/" + name + ".3mf")).to_string(),
    )
    assert_eq(
      png_crc,
      @format.crc32(@fs.read_file_to_bytes(output + "/" + name + ".png")).to_string(),
    )
    let value = @json.parse(
      @fs.read_file_to_string(output + "/" + name + ".recipe.json"),
    )
    guard value
      is {
        "schema": String("vectie.moonmold.shape.v1"),
        "part": String(recipe_name),
        "units": String("mm"),
        "shape": shape,
        ..
      } else {
      fail("invalid exported recipe")
    }
    assert_eq(recipe_name, p.part)
    assert_eq(
      shape.stringify(),
      @json.ToJson::to_json(p.shape).stringify(),
      msg="recipe mismatch: " + p.part,
    )
  }
  assert_eq(
    scene_crc,
    @format.crc32(@fs.read_file_to_bytes(output + "/assembly.3mf")).to_string(),
  )
  assert_eq(
    scene_png_crc,
    @format.crc32(@fs.read_file_to_bytes(output + "/assembly.png")).to_string(),
  )
  println(
    "MoonMold verified \{expected.length()} part artifacts against the versioned request. Construction release remains false.",
  )
}

///|
pub fn render_recipe(input_path : String, output_path : String) -> Unit raise {
  let text = @fs.read_file_to_string(input_path)
  assert_true(text.length() < 2000000, msg="recipe is too large")
  let value = @json.parse(text)
  guard value
    is { "schema": String(schema), "units": String("mm"), "shape": shape, .. } else {
    fail("invalid recipe contract")
  }
  assert_true(
    schema == "vectie.moonmold.shape.v1" || schema == "vectie.moonlink.shape.v1",
    msg="unsupported recipe schema",
  )
  let shape : @recipe.Shape = @json.from_json(shape)
  assert_true(shape.valid(), msg="invalid or excessive geometry recipe")
  let (mesh, _, _) = shape.mesh().mesh().seal_numerical_gaps()
  let topology = mesh.topology()
  assert_eq(topology.boundary_edges, 0)
  assert_eq(topology.nonmanifold_edges, 0)
  assert_eq(topology.orientation_errors, 0)
  @fs.write_bytes_to_file(output_path, @format.three_mf(mesh))
  println("MoonMold recipe regenerated: \{mesh.triangles.length()} triangles")
}
