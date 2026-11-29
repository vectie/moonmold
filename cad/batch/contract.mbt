///|
pub const PROTOCOL : String = "vectie.moonmold.native-cad.batch.v1"

///|
#derive(FromJson, ToJson)
pub(all) struct Part {
  part : String
  quantity : Int32
  density_kg_per_mm3 : Double
  shape : @recipe.Shape
}

///|
#derive(FromJson, ToJson)
pub(all) struct Envelope {
  part : String
  shape : @recipe.Shape
}

///|
#derive(FromJson, ToJson)
pub(all) struct Instance {
  part : String
  frame : @solid.Frame
}

///|
pub fn valid_name(name : String) -> Bool {
  if name.is_empty() || name.length() > 64 {
    return false
  }
  for c in name {
    if !(c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9' | '-' | '_')) {
      return false
    }
  }
  true
}

///|
pub fn decode(
  input : String,
) -> (String, Array[Part], Array[Envelope], Json, Array[Instance]) raise {
  assert_true(input.length() <= 20000000, msg="CAD batch exceeds input bound")
  let value = @json.parse(input)
  guard value
    is {
      "schema": String(schema),
      "project": String(project),
      "units": String("mm"),
      "parts": parts,
      "envelopes": envelopes,
      "assembly": assembly,
      ..
    } else {
    fail("invalid native CAD batch")
  }
  assert_eq(schema, PROTOCOL, msg="unsupported native CAD protocol")
  assert_true(valid_name(project), msg="invalid project identifier")
  let parts : Array[Part] = @json.from_json(parts)
  let envelopes : Array[Envelope] = @json.from_json(envelopes)
  assert_true(
    !parts.is_empty() && parts.length() <= 512 && envelopes.length() <= 128,
    msg="CAD inventory exceeds bounds",
  )
  let names : Map[String, Bool] = Map([])
  for part in parts {
    assert_true(
      valid_name(part.part) && !names.contains(part.part),
      msg="invalid or duplicate part name",
    )
    assert_true(
      part.quantity > 0 &&
      part.quantity <= 100000 &&
      part.density_kg_per_mm3 > 0 &&
      part.density_kg_per_mm3 <= 1,
      msg="invalid part quantity or density",
    )
    assert_true(part.shape.valid(), msg="invalid part recipe: " + part.part)
    names[part.part] = true
  }
  for envelope in envelopes {
    assert_true(
      valid_name(envelope.part) &&
      !names.contains(envelope.part) &&
      envelope.shape.valid(),
      msg="invalid envelope recipe",
    )
    names[envelope.part] = true
  }
  guard assembly
    is {
      "schema": String("vectie.moonmold.assembly.v1"),
      "instances": instances,
      "construction_release": False,
      ..
    } else {
    fail("invalid CAD assembly contract")
  }
  let instances : Array[Instance] = @json.from_json(instances)
  assert_true(
    !instances.is_empty() && instances.length() <= 4096,
    msg="assembly requires 1 to 4096 instances",
  )
  for i in instances {
    assert_true(names.contains(i.part), msg="assembly references unknown part")
    assert_true(
      @recipe.Shape::Transform(i.frame, Box(1, 1, 1)).valid(),
      msg="invalid assembly frame",
    )
  }
  (project, parts, envelopes, assembly, instances)
}
