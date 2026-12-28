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
