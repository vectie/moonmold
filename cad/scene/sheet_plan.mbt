///|
/// v2 choices are sets of boundary references, never display indices.
#derive(FromJson)
pub(all) struct SheetPlan {
  schema : String
  first : @brep.Sheet
  second : @brep.Sheet
  keep_first : Array[@brep.SheetPieceKey]
  keep_second : Array[@brep.SheetPieceKey]
}

///|
pub fn sheet_plan(value : Json) -> SheetPlan raise {
  if value is { "schema": "moonmold.sheet-pair.v1", .. } {
    let old = sheet_pair(value)
    return {
      schema: old.schema,
      first: old.first,
      second: old.second,
      keep_first: match old.keep_first {
        Some(k) => [k]
        None => []
      },
      keep_second: match old.keep_second {
        Some(k) => [k]
        None => []
      },
    }
  }
  let plan : SheetPlan = @json.from_json(value)
  guard value == Json(plan) && plan.schema == "moonmold.sheet-pair.v2" else {
    fail("Expected a sheet pair construction")
  }
  for keys in [plan.keep_first, plan.keep_second] {
    let seen : Map[@brep.SheetPieceKey, Bool] = Map([])
    for k in keys {
      guard !seen.contains(k) else { fail("Repeated sheet region") }
      seen[k] = true
    }
  }
  plan
}

///|
pub impl ToJson for SheetPlan with fn to_json(p) {
  if p.schema == "moonmold.sheet-pair.v1" &&
    p.keep_first.length() <= 1 &&
    p.keep_second.length() <= 1 {
    Json(SheetPair::{
      schema: p.schema,
      first: p.first,
      second: p.second,
      keep_first: p.keep_first.get(0),
      keep_second: p.keep_second.get(0),
    })
  } else {
    {
      "schema": "moonmold.sheet-pair.v2",
      "first": p.first,
      "second": p.second,
      "keep_first": p.keep_first,
      "keep_second": p.keep_second,
    }
  }
}

///|
#derive(ToJson)
pub struct SheetSelection {
  missing : Array[@brep.SheetPieceKey]
  components : Array[@brep.SheetComponent]
  recipes : Array[@brep.Sheet]
  area_mm2 : Double
}

///|
/// A stale reference invalidates the whole selection on this side.
/// The opposite chart may still be useful.
pub fn SheetPlan::selection(
  p : SheetPlan,
  split : @brep.SheetDivision,
  second : Bool,
) -> SheetSelection raise {
  let (keys, cells) = if second {
    (p.keep_second, split.second)
  } else {
    (p.keep_first, split.first)
  }
  let missing = keys.filter(key => !cells.any(c => c.key == key))
  if !missing.is_empty() {
    return { missing, components: [], recipes: [], area_mm2: 0, }
  }
  let components = split.retain(second, keys)
  let mut area = 0.0
  let recipes : Array[@brep.Sheet] = components.map(c => {
    area += c.area_mm2
    match c.keys {
      [key] => Divide(p.first, p.second, second, key)
      keys => Keep(p.first, p.second, second, keys)
    }
  })
  { missing, components, recipes, area_mm2: area, }
}

///|
pub fn SheetPlan::shared(
  p : SheetPlan,
  split : @brep.SheetDivision,
) -> @brep.Sheet? {
  split.shared_holes().map(holes => Shared(p.first, p.second, holes))
}

///|
pub fn SheetPlan::sheet_set(p : SheetPlan, second : Bool) -> Json {
  { "schema": "moonmold.sheet-set.v1", "pair": Json(p), "second": second }
}

///|
pub fn sheet_set(value : Json) -> (SheetPlan, Bool) raise {
  guard value is { "pair": doc, "second": flag, .. } else {
    fail("Invalid sheet set")
  }
  let second : Bool = @json.from_json(flag)
  let pair = sheet_plan(doc)
  guard value == pair.sheet_set(second) else { fail("Expected a sheet set") }
  (pair, second)
}

///|
fn inspect_sheet_set(value : Json) -> Json raise {
  let (pair, second) = sheet_set(value)
  let split = pair.first.divide(pair.second)
  let keys = if second { pair.keep_second } else { pair.keep_first }
  guard !keys.is_empty() else { fail("Select sheet regions again") }
  sheet_faces_report(split.retained_faces(second, keys))
}

///|
fn sheet_faces_report(faces : Array[@brep.SheetFace]) -> Json {
  let mut area = 0.0
  for f in faces {
    area += f.area_mm2
  }
  { "schema": "moonmold.sheet-faces.v1", "faces": faces, "area_mm2": area }
}
