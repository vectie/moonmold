///|
using @solid {type Vec, v}

///|
priv struct Part {
  id : String
  body : @brep.Body
  view : @brep.Display
  volume : Double
  rgb : Int32
  presentation : Bool
}

///|
priv struct Design {
  grid : Array[(Vec, Vec)]
  lowered : Map[(String, String), Lowering]
  timeline : Timeline
  source : Json
  rest : Design?
  findings : Array[Finding]
  rig : @motion.Rig?
  revision : @scene.Revision?
  parts : Array[Part]
}

///|
fn compile(source : Json, previous : Design?) -> Design raise {
  rebuild(Timeline::read(source), previous)
}

///|
fn rebuild(input : Timeline, previous : Design?) -> Design raise {
  if input.family is Some(sizes) {
    check_family(sizes, input.table())
  }
  let timeline = input.measured(previous)
  let lowered = Map([])
  let source = timeline.source(
    prior=previous.map(d => d.lowered).unwrap_or(Map([])),
    lowered~,
  )
  let result = if timeline.joints().is_empty() &&
    timeline.groups.unwrap_or([]).is_empty() {
    evaluate(timeline, source, previous)
  } else {
    let raw = evaluate(
      timeline,
      source,
      previous.map(old => old.rest.unwrap_or(old)),
    )
    raw.assemble(previous)
  }
  for i, profile in timeline.sketches() {
    if !timeline.steps.any(f => f.op is Build(recipe) && recipe.sketch == i) {
      ignore(profile.solve(result))
    }
  }
  if timeline.cursor == timeline.steps.length() {
    Design::{ ..result, lowered, }.validate_fit()
  }
  { ..result.refresh(previous), lowered, grid: timeline.wire_grid(), }
}

///|
fn evaluate(
  timeline : Timeline,
  source : Json,
  previous : Design?,
) -> Design raise {
  guard source is { "objects": Array(items), .. } else {
    fail("Expected a native scene")
  }
  if items.is_empty() &&
    source is { "schema": "vectie.moonmold.sketch-space.v1", .. } {
    let result = Design::{
      grid: [],
      lowered: Map([]),
      source,
      timeline,
      rest: None,
      findings: [],
      rig: None,
      revision: None,
      parts: [],
    }

    return result
  }
  let revision = @scene.revision(
    source.stringify(),
    previous.bind(d => d.revision),
  )
  let parts = items.mapi((i, obj) => {
    guard obj
      is {
        "id": String(id),
        "rgb": Number(color, ..),
        "presentation_only": presentation,
        ..
      } else {
      fail("Missing part identity")
    }
    let (body, volume, retained) = revision.part(i)
    let view = if retained && previous is Some(old) {
      old.parts[i].view
    } else {
      body.display(density=64)
    }
    Part::{
      id,
      body,
      view,
      volume,
      rgb: color.to_int(),
      presentation: presentation is True,
    }
  })
  guard !parts.is_empty() else { fail("The scene has no parts") }
  let result = Design::{
    grid: [],
    lowered: Map([]),
    timeline,
    source,
    rest: None,
    findings: [],
    rig: None,
    revision: Some(revision),
    parts,
  }

  result
}

///|
fn stock(shape : Json, name : String) -> Json {
  {
    "schema": "vectie.moonmold.native-scene.v3",
    "coordinate_frame": "z-up-right-handed",
    "units": "mm",
    "objects": [
      {
        "id": name,
        "material": "steel",
        "rgb": 9222832,
        "presentation_only": false,
        "shape": shape,
      },
    ],
    "views": [
      {
        "name": "iso",
        "width": 960,
        "height": 720,
        "eye": { "x": 1, "y": -1.4, "z": 1 },
        "up": { "x": 0, "y": 0, "z": 1 },
        "hide": [],
      },
    ],
  }
}

///|
fn plate() -> Json {
  let top : Json = {
    "occurrence": "mount",
    "kind": "Face",
    "owners": [["plate/top"]],
    "seams": [],
  }
  fn hole(offset : Double) -> Json {
    Json(
      @brep.Edit::Drill({
        u: offset,
        v: 0,
        diameter: 16,
        depth: None,
        entry: Plain,
      }),
    )
  }
  let a : Json = [
    "Direct",
    "left",
    top,
    hole(-26),
    ["Feature", "plate", ["Box", 88, 56, 12]],
  ]
  stock(["Direct", "right", top, hole(26), a], "mount")
}

///|
#derive(Eq)
priv struct Pick {
  part : Int32
  kind : @brep.Kind
  index : Int32
}

///|
fn Design::reference(d : Design, p : Pick) -> @brep.Reference raise {
  guard d.parts.get(p.part) is Some(part) && !part.presentation else {
    fail("Pick an engineering part")
  }
  let key = part.body.bind(part.id, p.kind, p.index)
  guard part.body.locate(part.id, key) == p.index else {
    fail("Ambiguous selection")
  }
  key
}

///|
fn Design::change(d : Design, p : Pick, edit : @brep.Edit) -> Design raise {
  guard p.kind == edit.target_kind() else { fail("Select a compatible entity") }
  let key = d.author_key(p)
  rebuild(d.timeline.add(key.occurrence, Direct(key, edit)), Some(d))
}

///|
fn Design::bounds(d : Design) -> (Vec, Vec) {
  if d.parts.is_empty() && d.grid.is_empty() {
    return (v(-50, -32, 0), v(50, 32, 0))
  }
  let (a, b) = if d.parts.is_empty() {
    (d.grid[0].0, d.grid[0].0)
  } else {
    d.parts[0].body.bounds()
  }
  let mut lo = a
  let mut hi = b
  for part in d.parts {
    let (x, y) = part.body.bounds()
    lo = v(lo.x.min(x.x), lo.y.min(x.y), lo.z.min(x.z))
    hi = v(hi.x.max(y.x), hi.y.max(y.y), hi.z.max(y.z))
  }
  for (q, r) in d.grid {
    lo = v(
      lo.x.min(q.x).min(r.x),
      lo.y.min(q.y).min(r.y),
      lo.z.min(q.z).min(r.z),
    )
    hi = v(
      hi.x.max(q.x).max(r.x),
      hi.y.max(q.y).max(r.y),
      hi.z.max(q.z).max(r.z),
    )
  }
  (lo, hi)
}

///|
fn blank() -> Json {
  { "schema": "vectie.moonmold.sketch-space.v1", "objects": [] }
}
