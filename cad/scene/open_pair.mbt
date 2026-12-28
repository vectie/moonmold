///|
/// Portable construction of two open sheets with independent choices.
#derive(FromJson, ToJson)
pub(all) struct SheetPair {
  schema : String
  first : @brep.Sheet
  second : @brep.Sheet
  keep_first : @brep.SheetPieceKey?
  keep_second : @brep.SheetPieceKey?
}

///|
pub fn sheet_pair(value : Json) -> SheetPair raise {
  let pair : SheetPair = @json.from_json(value)
  guard value == Json(pair) && pair.schema == "moonmold.sheet-pair.v1" else {
    fail("Expected a moonmold.sheet-pair.v1 construction")
  }
  pair
}

///|
pub fn SheetPair::selected(
  pair : SheetPair,
  division : @brep.SheetDivision,
  second : Bool,
) -> @brep.Sheet? {
  let (choice, cells) = if second {
    (pair.keep_second, division.second)
  } else {
    (pair.keep_first, division.first)
  }
  if choice is Some(key) && cells.any(p => p.key == key) {
    Some(Divide(pair.first, pair.second, second, key))
  } else {
    None
  }
}

///|
/// Report both partitions even when a previous reference needs repair.
/// A selected recipe embeds both sources so it can be rebuilt without
/// using sampled traces or retaining the reporting process.
pub fn inspect_division(text : String) -> Json raise {
  let value = @json.parse(text, reject_duplicate_keys=true)
  if value is { "schema": "moonmold.sheet-pair.v2", .. } {
    let plan = sheet_plan(value)
    let split = plan.first.divide(plan.second)
    let a = plan.selection(split, false)
    let b = plan.selection(split, true)
    let report : Map[String, Json] = {
      "schema": "moonmold.sheet-division.v2",
      "division": Json(split),
      "first": Json(a),
      "second": Json(b),
      "repair_first": Json(!a.missing.is_empty()),
      "repair_second": Json(!b.missing.is_empty()),
    }
    if plan.shared(split) is Some(sheet) {
      report["shared"] = Json(sheet)
    }
    return Json::object(report)
  }
  let pair = sheet_pair(value)
  let split = pair.first.divide(pair.second)
  let a = pair.selected(split, false)
  let b = pair.selected(split, true)
  {
    "schema": "moonmold.sheet-division.v1",
    "division": split,
    "first": match a {
      Some(recipe) => Json(recipe)
      None => Json::null()
    },
    "second": match b {
      Some(recipe) => Json(recipe)
      None => Json::null()
    },
    "repair_first": pair.keep_first is Some(_) && a is None,
    "repair_second": pair.keep_second is Some(_) && b is None,
  }
}
