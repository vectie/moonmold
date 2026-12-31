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
  source : Json
  revision : @scene.Revision
  parts : Array[Part]
}

///|
fn compile(source : Json, previous : Design?) -> Design raise {
  guard source is { "objects": Array(items), .. } else {
    fail("Expected a native scene")
  }
  let revision = @scene.revision(
    source.stringify(),
    previous.map(d => d.revision),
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
  { source, revision, parts, }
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
  let key = d.reference(p)
  guard d.source is Object(doc) &&
    doc.get("objects") is Some(Array(rows)) &&
    rows[p.part] is Object(item) &&
    item.get("shape") is Some(shape) else {
    fail("Missing feature")
  }
  let obj = item.copy()
  let objects = rows.copy()
  let next = doc.copy()
  let mut k = 1
  let input = shape.stringify()
  while input.contains("\"edit-" + k.to_string() + "\"") {
    k += 1
  }
  obj["shape"] = [
    "Direct",
    "edit-" + k.to_string(),
    Json(key),
    Json(edit),
    shape,
  ]
  objects[p.part] = Json::object(obj)
  next["objects"] = Json::array(objects)
  compile(Json::object(next), Some(d))
}

///|
fn Design::bounds(d : Design) -> (Vec, Vec) {
  let (a, b) = d.parts[0].body.bounds()
  let mut lo = a
  let mut hi = b
  for part in d.parts {
    let (x, y) = part.body.bounds()
    lo = v(lo.x.min(x.x), lo.y.min(x.y), lo.z.min(x.z))
    hi = v(hi.x.max(y.x), hi.y.max(y.y), hi.z.max(y.z))
  }
  (lo, hi)
}
