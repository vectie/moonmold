///|
// Keep placement and dimension records outside the finish. Reuse the
// authored end references even when the hole changes the resulting faces.
priv struct Sleeve {
  name : String
  start : Json
  end : Json
  stock : Json
  wrap : (Json) -> Json
  current : (Double, Double)?
}

///|
fn sleeve_target(
  shape : Json,
  body : @brep.Body,
  wrap : (Json) -> Json,
) -> Sleeve? {
  guard shape is Array(args) else { return None }
  match shape {
    ["Move", _, child] | ["Transform", _, child] | ["Dimensioned", _, child] =>
      sleeve_target(child, body, wrapped(wrap, args, 2))
    ["Shift", child, _] => sleeve_target(child, body, wrapped(wrap, args, 1))
    [
      "Finish",
      String(name),
      start,
      ["ThroughShell", end, Number(d, ..), Number(t, ..)],
      stock,
    ] => Some({ name, start, end, stock, wrap, current: Some((d, t)), })
    [
      "Feature",
      String(id),
      ["Freeform", ["Spine" | "Through" | "GuidedSpine", ..]],
    ]
    | [
      "Feature",
      String(id),
      [
        "Stations",
        _,
        ["Freeform" | "SpatialSweep" | "Sectioned" | "Coupled", ..],
      ],
    ]
    | ["Feature", String(id), ["SpatialSweep" | "Sectioned" | "Coupled", ..]] => {
      guard body.faces.search_by(f => f.sources.contains(id + "/start"))
        is Some(i) &&
        body.faces.search_by(f => f.sources.contains(id + "/end")) is Some(j) else {
        return None
      }
      let names = body.catalog("part")
      Some({
        name: if id == "hollow" {
          "hollow-1"
        } else {
          "hollow"
        },
        start: Json(names.faces[i].plain()),
        end: Json(names.faces[j].plain()),
        stock: shape,
        wrap,
        current: None,
      })
    }
    _ => None
  }
}

///|
fn Sleeve::change(s : Sleeve, wall : (Double, Double)?) -> Json raise {
  if wall is Some((d, tol)) {
    guard d.abs() > tol && tol > 0 else {
      fail("Use a positive fit tolerance smaller than the wall thickness")
    }
    (s.wrap)([
      "Finish",
      Json(s.name),
      s.start,
      ["ThroughShell", s.end, Json(d), Json(tol)],
      s.stock,
    ])
  } else {
    guard s.current is Some(_) else { fail("Select a sleeve") }
    (s.wrap)(s.stock)
  }
}
