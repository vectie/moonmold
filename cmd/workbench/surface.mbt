///|
priv enum Grid {
  Sections(Loft)
  Net(@nurbs.Surface)
  Crossing(
    Array[Double],
    Array[@nurbs.Curve],
    Array[Double],
    Array[@nurbs.Curve],
  )
}

///|
// Keep the original operator and its enclosing history. The grid is a
// lens onto the accepted source, never a second geometric authority.
priv struct Editor {
  name : String
  grid : Grid
  body : Skin?
  pad : Bool
  frame : @solid.Frame
  wrap : (Json) -> Json
}

///|
fn wrapped(
  parent : (Json) -> Json,
  args : Array[Json],
  slot : Int32,
) -> (Json) -> Json {
  child => {
    let copy = args.copy()
    copy[slot] = child
    parent(Json::array(copy))
  }
}

///|
// One placement convention for pole edits and downstream path previews.
fn placed_child(
  node : Json,
  frame : @solid.Frame,
) -> (Int32, @solid.Frame)? raise {
  match node {
    ["Move", offset, _] =>
      Some((2, frame.then(@solid.translation(@json.from_json(offset)))))
    ["Shift", _, offset] =>
      Some((1, frame.then(@solid.translation(@json.from_json(offset)))))
    ["Transform", t, _] => Some((2, frame.then(@json.from_json(t))))
    _ => None
  }
}

///|
// Visit only the typed operands of a construction. Shared picks and
// sibling tools stay in the original source and are checked on rebuild.
fn editors(shape : Json) -> Array[Editor] raise {
  let out : Array[Editor] = []
  fn visit(
    node : Json,
    frame : @solid.Frame,
    name : String,
    wrap : (Json) -> Json,
    body : Skin?,
  ) -> Unit raise {
    guard node is Array(args) else { return }
    let skin = match node {
      ["SplinePad", _] | ["Freeform", ["NetworkPad", ..]] =>
        Some(Skin::{ mode: "pad", d: 2, tol: 0.01, wrap, })
      ["Thicken", _, Number(d, ..)] => Some({ mode: "z", d, tol: 0.01, wrap, })
      ["Freeform", ["NormalSkin", _, Number(d, ..), Number(tol, ..)]]
      | [
        "Freeform",
        ["SheetSkin", ["Network", ..], Number(d, ..), Number(tol, ..)],
      ] => Some({ mode: "normal", d, tol, wrap, })
      _ => body
    }
    fn descend(k : Int32) -> Unit raise {
      visit(args[k], frame, name, wrapped(wrap, args, k), skin)
    }
    if placed_child(node, frame) is Some((i, next)) {
      return visit(args[i], next, name, wrapped(wrap, args, i), skin)
    }
    match node {
      ["Feature", String(id), _] =>
        visit(args[2], frame, id, wrapped(wrap, args, 2), skin)
      ["Dimensioned", _, _] => descend(2)
      ["Finish", _, _, _, _] | ["Direct", _, _, _, _] => descend(4)
      ["Cut", _, Array(children)] | ["Join", Array(children)] => {
        if args[0] == "Cut" {
          descend(1)
        }
        let list = wrapped(wrap, args, args.length() - 1)
        for k, child in children {
          visit(child, frame, name, wrapped(list, children, k), None)
        }
      }
      ["Divide", _, _, _, _]
      | ["Keep", _, _, _, _]
      | ["FollowTrim", _, _, _]
      | ["MutualTrim", _, _, _]
      | ["TrimMaterial", _, _, _]
      | ["Common", _, _]
      | ["Match", _, _, _]
      | ["MatchBoundary", _, _, _, _, _, _, _] => {
        descend(1)
        descend(2)
      }
      ["Blend", _, _, _, _] | ["BlendTrims", _, _, _, _] => {
        descend(1)
        descend(3)
      }
      ["Freeform", _]
      | ["SheetSkin", _, _, _]
      | ["Bound", _, _]
      | ["Trim", _, _, _, _, _]
      | ["Offset", _, _, _]
      | ["Restore", _, _]
      | ["Swap", _]
      | ["Untrim", _]
      | ["Extend", _, _] => descend(1)
      ["Net", data]
      | ["SplinePad", data]
      | ["Thicken", data, _]
      | ["NormalSkin", data, _, _] =>
        out.push({
          name,
          grid: Net(@json.from_json(data)),
          body: skin,
          pad: args[0] == "SplinePad" || args[0] == "Thicken",
          frame,
          wrap: wrapped(wrap, args, 1),
        })
      ["Through", us, contours, rails] => {
        let loft = Loft::{
          ts: @json.from_json(us),
          rows: @brep.correspond(@json.from_json(contours)),
          rails: @json.from_json(rails),
        }
        out.push({
          name,
          grid: Sections(loft),
          body: None,
          pad: false,
          frame,
          wrap,
        })
      }
      ["NetworkPad", u, r, v, g] | ["Network", u, r, v, g] =>
        out.push({
          name,
          grid: Crossing(
            @json.from_json(u),
            @json.from_json(r),
            @json.from_json(v),
            @json.from_json(g),
          ),
          body: skin,
          pad: args[0] == "NetworkPad",
          frame,
          wrap,
        })
      _ => ()
    }
  }
  visit(shape, @solid.identity(), "", x => x, None)
  out
}

///|
fn Grid::size(grid : Grid) -> (Int32, Int32) {
  match grid {
    Sections(s) => (s.ts.length(), s.rows[0].length())
    Net(s) => (s.net.length(), s.net[0].length())
    Crossing(us, _, vs, _) => (us.length(), vs.length())
  }
}

///|
fn Grid::point(grid : Grid, i : Int32, j : Int32) -> @solid.Vec {
  match grid {
    Sections(s) => s.rows[i][j].poles[0].point
    Net(s) => s.net[i][j].point
    Crossing(_, rows, vs, _) => rows[i].at(vs[j]).point
  }
}

///|
fn Grid::replace(
  grid : Grid,
  i : Int32,
  j : Int32,
  p : @solid.Vec,
  weight : Double,
  pad : Bool,
  along_u : Bool,
) -> Grid raise {
  match grid {
    Sections(s) => Sections(s.corner(i, j, p))
    Crossing(us, sections, vs, guides) => {
      let rows = sections.copy()
      let rails = guides.copy()
      let delta = p.sub(grid.point(i, j))
      rows[i] = rows[i].move_station(vs, j, delta)
      rails[j] = rails[j].move_station(us, i, delta)
      Crossing(us, rows, vs, rails)
    }
    Net(s) => {
      let before = s.net[i][j]
      let net = s.net.mapi((a, row) => {
        row.mapi((b, q) => {
          if i == a && j == b {
            @nurbs.Pole::{ point: p, weight, }
          } else if pad {
            // A graph pad needs ordered tracks and separable rational weights.
            let x = if i == a { p.x } else { q.point.x }
            let y = if j == b { p.y } else { q.point.y }
            let w = if (if along_u { i == a } else { j == b }) {
              q.weight * (weight / before.weight)
            } else {
              q.weight
            }
            { point: @solid.v(x, y, q.point.z), weight: w, }
          } else {
            q
          }
        })
      })
      Net(@nurbs.surface(s.u, s.v, net))
    }
  }
}

///|
fn Editor::build(e : Editor, grid : Grid) -> Json {
  let node : Json = match grid {
    Sections(s) => Json(s.source())
    Crossing(us, rows, vs, guides) => {
      let name = if e.pad { "NetworkPad" } else { "Network" }
      [name, Json(us), Json(rows), Json(vs), Json(guides)]
    }
    Net(s) => Json(s)
  }
  (e.wrap)(node)
}

///|
fn new_surface(
  network : Bool,
  m : Int32,
  n : Int32,
  w : Double,
  depth : Double,
  height : Double,
  rise : Double,
) -> Json raise {
  guard m >= 2 && m <= 8 && n >= 2 && n <= 8 else {
    fail("Use 2–8 points per direction")
  }
  let us = Array::makei(m, i => i.to_double() / (m - 1).to_double())
  let vs = Array::makei(n, j => j.to_double() / (n - 1).to_double())
  fn profile(t : Double, k : Int32) {
    if k == 2 {
      return t
    }
    let peak = (k / 2).to_double() / (k - 1).to_double()
    t * (1 - t) / (peak * (1 - peak))
  }
  let points = us.map(u => {
    vs.map(t => {
      @solid.v(w * u, depth * t, height + rise * profile(u, m) * profile(t, n))
    })
  })
  if network {
    let rows = points.map(ps => @nurbs.spline(vs, ps))
    let guides = vs.mapi((j, _) => @nurbs.spline(us, points.map(row => row[j])))
    ["Freeform", ["NetworkPad", Json(us), Json(rows), Json(vs), Json(guides)]]
  } else {
    let net = points.map(row => {
      row.map(point => @nurbs.Pole::{ point, weight: 1, })
    })
    let s = @nurbs.surface(@nurbs.bezier(m - 1), @nurbs.bezier(n - 1), net)
    ["SplinePad", Json(s)]
  }
}

///|
// Only expose mode changes when the entire input can be retained.
// In particular, never discard a sheet trim just to turn it into a pad.
priv struct Skin {
  mode : String
  d : Double
  tol : Double
  wrap : (Json) -> Json
}

///|
fn Skin::build(
  s : Skin,
  grid : Grid,
  mode : String,
  d : Double,
  tol : Double,
) -> Json raise {
  let form : Json = match (grid, mode) {
    (Net(net), "pad") => ["SplinePad", Json(net)]
    (Net(net), "z") => ["Thicken", Json(net), d]
    (Net(net), "normal") => ["Freeform", ["NormalSkin", Json(net), d, tol]]
    (Crossing(u, r, v, g), "normal") =>
      [
        "Freeform",
        ["SheetSkin", ["Network", Json(u), Json(r), Json(v), Json(g)], d, tol],
      ]
    (Crossing(u, r, v, g), "pad") =>
      ["Freeform", ["NetworkPad", Json(u), Json(r), Json(v), Json(g)]]
    _ => fail("Invalid thickness method")
  }
  (s.wrap)(form)
}
