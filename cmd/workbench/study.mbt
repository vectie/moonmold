///|
// An open pair has its own document and choices. A solid scene is
// created only by the explicit, validated thickening operation.
priv struct Study {
  mut source : @scene.SheetPair
  mut division : @brep.SheetDivision
  undo : Array[@scene.SheetPair]
  redo : Array[@scene.SheetPair]
}

///|
fn Study::open(source : @scene.SheetPair) -> Study raise {
  { source, division: source.first.divide(source.second), undo: [], redo: [], }
}

///|
fn Study::restore(s : Study, next : @scene.SheetPair) -> Unit raise {
  if next.first != s.source.first || next.second != s.source.second {
    s.division = next.first.divide(next.second)
  }
  s.source = next
}

///|
fn Study::apply(s : Study, next : @scene.SheetPair) -> Unit raise {
  let before = s.source
  s.restore(next)
  s.undo.push(before)
  if s.undo.length() > 40 {
    ignore(s.undo.remove(0))
  }
  s.redo.clear()
}

///|
fn crossing_example() -> @scene.SheetPair raise {
  let line = @nurbs.bezier(1)
  let quad = @nurbs.bezier(2)
  let top = @nurbs.surface(
    line,
    quad,
    [-10.0, 10].map(x => {
      [-10.0, 0, 10].map(y => {
        point: @solid.v(x, y, if y == 0 { 4 } else { 0 }),
        weight: 1,
      })
    }),
  )
  let wall = @nurbs.surface(
    quad,
    line,
    [10.0, 0, -10].map(y => {
      [-10.0, 10].map(z => {
        point: @solid.v(if y == 0 { 7.4 } else { 1 }, y, z),
        weight: 1,
      })
    }),
  )
  {
    schema: "moonmold.sheet-pair.v1",
    first: Net(top),
    second: Net(wall),
    keep_first: None,
    keep_second: None,
  }
}

///|
// Only offer a complete source sheet, including the object's placement.
// Never promote an arbitrary post-boolean surface or an imported display.
fn open_support(shape : Json) -> Json? {
  match shape {
    ["Feature", _, child] | ["Dimensioned", _, child] => open_support(child)
    ["Move", pos, child] => open_support(child).map(s => ["Shift", s, pos])
    ["SplinePad", s]
    | ["Thicken", s, _]
    | ["Freeform", ["NormalSkin", s, _, _]] => Some(["Net", s])
    ["Freeform", ["NetworkPad", u, r, v, g]] => Some(["Network", u, r, v, g])
    ["Freeform", ["SheetSkin", s, _, _]] => Some(s)
    _ => None
  }
}

///|
fn Model::open_pair(m : Model, a : Int32, b : Int32) -> @scene.SheetPair raise {
  guard a != b &&
    m.parts.get(a) is Some(x) &&
    m.parts.get(b) is Some(y) &&
    open_support(x.shape) is Some(p) &&
    open_support(y.shape) is Some(q) else {
    fail("Select two different sheet sources")
  }
  {
    schema: "moonmold.sheet-pair.v1",
    first: @json.from_json(p),
    second: @json.from_json(q),
    keep_first: None,
    keep_second: None,
  }
}

///|
fn Desk::study_edit(
  d : Desk,
  s : Study,
  action : String,
  fields : Map[String, String],
) -> Unit raise {
  fn field(name : String) -> String raise {
    guard fields.get(name) is Some(v) else { fail("Missing " + name) }
    v
  }
  fn number(name : String) -> Double raise {
    let n = @string.parse_double(field(name))
    guard n.is_finite() else { fail("Invalid " + name) }
    n
  }
  let pair = s.source
  match action {
    "close" => d.study = None
    "iso" | "front" | "top" | "right" => d.angle = action
    "language" => d.zh = !d.zh
    "undo" | "redo" => {
      let (past, future) = if action == "undo" {
        (s.undo, s.redo)
      } else {
        (s.redo, s.undo)
      }
      guard past.last() is Some(next) else { fail("No previous revision") }
      s.restore(next)
      ignore(past.pop())
      future.push(pair)
    }
    "source" =>
      s.apply(
        @scene.sheet_pair(
          @json.parse(field("text"), reject_duplicate_keys=true),
        ),
      )
    "keep" | "offset" | "solid" | "adjust" => {
      let sheet = field("sheet")
      guard sheet == "a" || sheet == "b" else { fail("Select a sheet") }
      let second = sheet == "b"
      let recipe = if second { pair.second } else { pair.first }
      match action {
        "keep" => {
          let pieces = if second { s.division.second } else { s.division.first }
          guard pieces.get(@string.parse_int(field("index"))) is Some(piece) else {
            fail("Unknown sheet region")
          }
          s.apply(
            if second {
              { ..pair, keep_second: Some(piece.key), }
            } else {
              { ..pair, keep_first: Some(piece.key), }
            },
          )
        }
        "solid" => {
          guard pair.selected(s.division, second) is Some(chosen) else {
            fail("Select the piece again")
          }
          let shape : Json = [
            "Freeform",
            ["SheetSkin", Json(chosen), number("distance"), number("tol")],
          ]
          d.commit(
            scene_of(
              [part("sheet-" + sheet, "alloy", 0x528092, shape)],
              analytic=true,
            ),
            0,
          )
          d.study = None
        }
        _ => {
          let edited : @brep.Sheet = if action == "offset" {
            let delta = @solid.v(number("dx"), number("dy"), number("dz"))
            match recipe {
              Shift(base, prev) => Shift(base, prev.add(delta))
              _ => Shift(recipe, delta)
            }
          } else {
            let list = editors(Json(recipe))
            guard list.get(@string.parse_int(field("net"))) is Some(e) else {
              fail("Select a surface")
            }
            let (m, n) = e.grid.size()
            let i = @string.parse_int(field("u")) - 1
            let j = @string.parse_int(field("v")) - 1
            guard i >= 0 && i < m && j >= 0 && j < n else {
              fail("Unknown point")
            }
            let q = e.grid.point(i, j)
            let p = q.add(@solid.v(number("dx"), number("dy"), number("dz")))
            let weight = if e.grid is Net(net) {
              net.net[i][j].weight
            } else {
              1.0
            }
            @json.from_json(
              e.build(e.grid.replace(i, j, p, weight, false, false)),
            )
          }
          s.apply(
            if second {
              { ..pair, second: edited, }
            } else {
              { ..pair, first: edited, }
            },
          )
        }
      }
    }
    _ => fail("Unknown sheet action")
  }
}
