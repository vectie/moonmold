///|
test "a saved open division drives an editable sheet skin and survives exact exchange" {
  let source = @fs.read_file_to_string(
    "fixtures/kernel/crossing.sheet-pair.json",
  )
  let pair = sheet_pair(@json.parse(source))
  let split = pair.first.divide(pair.second)
  let selected = {
    ..pair,
    keep_first: Some(split.first[0].key),
    keep_second: Some(split.second[1].key),
  }
  guard inspect_division(Json(selected).stringify())
    is {
      "first": left,
      "second": right,
      "repair_first": false,
      "repair_second": false,
      ..
    } else {
    fail("Lost sheet choices")
  }
  for recipe in [left, right] {
    guard inspect_sheet(recipe.stringify())
      is { "face": { "area_mm2": Number(a, ..), .. }, .. } &&
      a > 0 else {
      fail("Empty open sheet")
    }
    let form = Form::Freeform(SheetSkin(@json.from_json(recipe), 0.25, 0.001))
    let before = boundary_for(form)
    before.validate()
    let imported = decode_scene(import_step(exported([form])).stringify())
    let after = boundary_for(imported.objects[0].shape)
    assert_true(
      (before.properties().volume_mm3 - after.properties().volume_mm3).abs() <
      1.0e-6,
    )
  }
}

///|
test "sheet sets resolve a partition once and block partial export of stale selections" {
  let value = @json.parse(
    @fs.read_file_to_string("fixtures/kernel/strips.sheet-pair.json"),
  )
  let p = sheet_plan(value)
  assert_eq(value, Json(p))
  let split = p.first.divide(p.second)
  let sides = split.first.filter(c => c.area_mm2 < 130).map(c => c.key)
  let selected = {
    ..p,
    keep_first: sides,
    keep_second: split.second.map(c => c.key),
  }
  let set = selected.sheet_set(false)
  guard inspect_sheet(set.stringify())
    is { "faces": [_, _], "area_mm2": Number(n, ..), .. } else {
    fail("Expected two faces")
  }
  assert_true((n - 240).abs() < 1.0e-6)
  assert_true(
    inspect_division(Json(selected).stringify())
    is {
      "schema": "moonmold.sheet-division.v2",
      "first": { "recipes": [_, _], .. },
      "second": { "recipes": [["Keep", _, _, true, _]], .. },
      ..
    },
  )
  let stale = { ..selected, first: Swap(p.first), }
  assert_true(
    inspect_division(Json(stale).stringify())
    is { "repair_first": true, "first": { "recipes": [], .. }, .. },
  )
  assert_true(
    try {
      ignore(inspect_sheet(stale.sheet_set(false).stringify()))
      false
    } catch {
      _ => true
    },
  )
  let repeated = { ..selected, keep_first: sides + sides, }
  assert_true(
    try {
      ignore(sheet_plan(Json(repeated)))
      false
    } catch {
      _ => true
    },
  )
}
