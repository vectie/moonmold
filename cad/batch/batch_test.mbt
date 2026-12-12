///|
fn sample() -> String {
  let value =
    #|{"schema":"vectie.moonmold.native-cad.batch.v1","project":"sample","units":"mm","parts":[{"part":"plate","quantity":2,"density_kg_per_mm3":0.0000027,"shape":["Box",10,20,3]}],"envelopes":[],"assembly":{"schema":"vectie.moonmold.assembly.v1","construction_release":false,"instances":[{"part":"plate","frame":{"x":{"x":1,"y":0,"z":0},"y":{"x":0,"y":1,"z":0},"z":{"x":0,"y":0,"z":1},"origin":{"x":0,"y":0,"z":0}}}]}}
  value
}

///|
fn rejected(input : String) -> Bool {
  try @batch.decode(input) catch {
    _ => true
  } noraise {
    _ => false
  }
}

///|
test "Versioned transport validates ownership, identity, units and bounded operations" {
  let (name, parts, _, _, instances) = @batch.decode(sample())
  assert_eq(name, "sample")
  assert_eq(parts.length(), 1)
  assert_eq(instances.length(), 1)
  assert_true(rejected(sample().replace(old="batch.v1", new="batch.v2")))
  assert_true(rejected(sample().replace(old="\"mm\"", new="\"cm\"")))
  assert_true(rejected(sample().replace(old="\"plate\"", new="\"../plate\"")))
  assert_true(rejected(sample().replace(old="\"Box\"", new="\"Shell\"")))
  assert_true(
    rejected(sample().replace(old="\"quantity\":2", new="\"quantity\":0")),
  )
  assert_true(
    rejected(
      sample().replace(old="[\"Box\",10,20,3]", new="[\"Box\",-10,20,3]"),
    ),
  )
}

///|
test "Artifact names cannot become output paths" {
  assert_true(@batch.valid_name("a_A-123"))
  for name in ["", "..", "../file", "a/b", "a\\b", "a b", "构件"] {
    assert_true(!@batch.valid_name(name))
  }
}

///|
test "preview binds local geometry and validates omitted inputs" {
  let rows = @batch.preview(sample(), ["plate"])
  guard rows
    is {
      "plate": {
        "mesh": { "triangles": Array(faces), .. },
        "volume_mm3": Number(volume, ..),
        ..
      },
      ..
    } else {
    fail("missing geometry")
  }
  assert_true(faces.length() > 0)
  assert_true((volume - 600).abs() < 0.00001)
  assert_eq(@batch.preview(sample(), []).stringify(), "{}")
  for names in [["plate", "plate"], ["absent"]] {
    let bad = try @batch.preview(sample(), names) catch {
      _ => true
    } noraise {
      _ => false
    }
    assert_true(bad)
  }
}
