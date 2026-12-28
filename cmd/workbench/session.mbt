///|
priv struct Desk {
  mut model : Model
  mut selected : Int32
  mut angle : String
  mut version : Int32
  mut zh : Bool
  undo : Array[(Json, Int32)]
  redo : Array[(Json, Int32)]
}

///|
fn Desk::open(source : Json) -> Desk raise {
  {
    model: compile_model(source),
    selected: 0,
    angle: "iso",
    version: 0,
    zh: false,
    undo: [],
    redo: [],
  }
}

///|
fn sample() -> Json {
  scene_of([
    part("plate", "alloy", 0x518290, [
      "Cut",
      ["Box", 90, 54, 12],
      [
        moved(15, 27, -1, ["Cylinder", 14, 14, 14, 64]),
        moved(75, 27, -1, ["Cylinder", 14, 14, 14, 64]),
      ],
    ]),
  ])
}

///|
fn placement(shape : Json) -> (Double, Double, Double, Json) {
  if shape
    is [
      "Move",
      { "x": Number(x, ..), "y": Number(y, ..), "z": Number(z, ..), .. },
      child,
    ] {
    (x, y, z, child)
  } else {
    (0, 0, 0, shape)
  }
}

///|
// Keep the cutter's position, axial extent and segment count when
// editing a diameter. Other cutters stay in their original order.
fn bore(tool : Json) -> Double? {
  match tool {
    ["Move", _, ["Cylinder", Number(a, ..), Number(b, ..), _, _]] if a == b =>
      Some(a)
    _ => None
  }
}

///|
fn Desk::commit(d : Desk, source : Json, index : Int32) -> Unit raise {
  let next = compile_model(source)
  guard index >= 0 && index < next.parts.length() else { fail("Select a part") }
  d.undo.push((d.model.source, d.selected))
  if d.undo.length() > 40 {
    ignore(d.undo.remove(0))
  }
  d.redo.clear()
  d.model = next
  d.selected = index
}

///|
fn Desk::edit(d : Desk, fields : Map[String, String]) -> Unit raise {
  fn field(key : String) -> String raise {
    guard fields.get(key) is Some(value) else { fail("Missing " + key) }
    value
  }
  fn value(key : String) -> Double raise {
    let n = @string.parse_double(field(key))
    guard n.is_finite() && n.abs() <= 1000000 else { fail("Invalid " + key) }
    n
  }
  fn positive(key : String) -> Double raise {
    let n = value(key)
    guard n >= 0.001 else { fail("Invalid dimension") }
    n
  }
  guard field("version") == d.version.to_string() else {
    fail("Stale revision")
  }
  let action = field("action")
  match action {
    "language" => d.zh = !d.zh
    "top" | "front" | "right" | "iso" => d.angle = action
    "pick" => {
      let i = @string.parse_int(field("index"))
      guard i >= 0 && i < d.model.parts.length() else { fail("Unknown part") }
      d.selected = i
    }
    "undo" | "redo" => {
      let (prev, next) = if action == "undo" {
        (d.undo, d.redo)
      } else {
        (d.redo, d.undo)
      }
      guard prev.last() is Some((s, i)) else { fail("No previous revision") }
      let restored = compile_model(s)
      next.push((d.model.source, d.selected))
      ignore(prev.pop())
      d.model = restored
      d.selected = i
    }
    "source" => d.commit(read_source(field("text")), 0)
    "sample" => d.commit(sample(), 0)
    _ => {
      guard d.model.source is Object(root) &&
        root.get("objects") is Some(Array(old)) else {
        fail("Missing objects")
      }
      let rows = old.copy()
      let i = d.selected
      let (_, _, _, base) = placement(d.model.parts[i].shape)
      let mut pick = i
      match action {
        "newbox" | "newcylinder" | "box" | "cylinder" => {
          let box = action.has_suffix("box")
          let kind = if box { "box" } else { "cylinder" }
          let shape : Json = if box {
            ["Box", 60, 40, 20]
          } else {
            ["Cylinder", 30, 30, 45, 64]
          }
          if action.has_prefix("new") {
            d.commit(scene_of([part(kind + "-1", "alloy", 0x528092, shape)]), 0)
            d.version += 1
            return
          }
          let mut n = 1
          while d.model.parts.any(p => p.id == kind + "-" + n.to_string()) {
            n += 1
          }
          let dx = d.model.parts.fold(init=0.0, (m, p) => m.max(p.max_x))
          pick = rows.length()
          rows.push(
            part(
              kind + "-" + n.to_string(),
              "alloy",
              0x528092,
              moved(dx + 24, 0, 0, shape),
            ),
          )
        }
        "delete" => {
          guard rows.length() > 1 else { fail("Keep one part") }
          ignore(rows.remove(i))
          pick = i.min(rows.length() - 1)
        }
        "apply" => {
          let shape : Json = match base {
            ["Cut", stock, Array(tools)] => {
              let changed = tools.mapi((k, tool) => {
                guard bore(tool) is Some(_) &&
                  tool is ["Move", pos, ["Cylinder", _, _, h, n]] else {
                  return tool
                }
                let diameter = positive("bore-" + k.to_string())
                (["Move", pos, ["Cylinder", diameter, diameter, h, n]] : Json)
              })
              ["Cut", stock, Json::array(changed)]
            }
            ["Box", _, _, _] =>
              ["Box", positive("width"), positive("depth"), positive("height")]
            ["Cylinder", Number(a, ..), Number(b, ..), _, sides] if a == b => {
              let diameter = positive("diameter")
              ["Cylinder", diameter, diameter, positive("height"), sides]
            }
            _ => base
          }
          guard rows[i] is Object(item) else { fail("Invalid object") }
          let obj = item.copy()
          let (x, y, z) = (value("x"), value("y"), value("z"))
          obj["shape"] = if x == 0 &&
            y == 0 &&
            z == 0 &&
            !(d.model.parts[i].shape is ["Move", _, _]) {
            shape
          } else {
            moved(x, y, z, shape)
          }
          rows[i] = Json::object(obj)
        }
        _ => fail("Unknown edit")
      }
      let doc = root.copy()
      doc["objects"] = Json::array(rows)
      d.commit(Json::object(doc), pick)
    }
  }
  d.version += 1
}
