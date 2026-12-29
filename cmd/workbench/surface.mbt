///|
priv enum Grid {
  Sections(Loft)
  Path(@nurbs.Curve)
  Sketch(@sketch.Spatial, @sketch.Path)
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
  stations : StationSet?
  body : Skin?
  pad : Bool
  frame : @solid.Frame
  walls : Array[@nurbs.Surface]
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
  // Keep the established pick order of composite sheets. The first
  // net also decides whether distant poles should be hidden on open.
  let profiles : Array[Editor] = []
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
      ["Freeform", ["Through" | "Spine" | "GuidedSpine", ..]]
      | ["Sectioned", _, _]
      | ["Coupled", _, _, _]
      | ["SpatialSweep", ..]
      | ["Stations", _, _]
      | ["Passages" | "IndependentPassages", _, _] => {
        let (base, marks, lens) : (Json, Array[Double], (Json) -> Json) = match
          node {
          ["Stations", times, child] =>
            (child, @json.from_json(times), wrapped(wrap, args, 2))
          _ => (node, [], wrap)
        }
        guard base is Array(parts) else { fail("Check the reference sections") }
        let (outer, children, edit_outer) = match base {
          ["Passages" | "IndependentPassages", outer, Array(children)] =>
            (outer, children, wrapped(lens, parts, 1))
          _ => (base, [], lens)
        }
        let (shell, path) = read_sections(outer, edit_outer, frame, name)
        let holes = children.map(child => {
          guard child is [String(key), form] else {
            fail("Check passage source")
          }
          let (stop, source) : (@brep.PassageStop?, Json) = match form {
            ["Blind", limit, child] => (Some(@json.from_json(limit)), child)
            _ => (None, form)
          }
          let (hole, _) = read_sections(source, x => x, frame, key)
          (key, { ..hole, stop, authored: Some(form), })
        })
        // Keep the accepted world-space fit for display. Editing a sweep
        // uses the corresponding local profile before path transport.
        let rings = if shell.sweep is Some(_) ||
          holes.any(h => h.1.stop is Some(_)) {
          shell
          .source()
          .section_rings(
            holes.map(h => h.1.source()),
            shared=base is ["Passages", _, _],
            stops=holes.map(h => h.1.stop),
          )
        } else {
          []
        }
        // Line up the editor rows without adding interpolation
        // conditions to any contour that does not own that station.
        let times = shell.ts + marks
        for (_, loop_) in holes {
          for t in loop_.ts {
            if !times.contains(t) {
              times.push(t)
            }
          }
        }
        times.sort()
        let sampled = shell.sampled(times)
        let openings = holes.map(h => (h.0, h.1.sampled(times)))
        for i in 0..<=holes.length() {
          let loft = if holes.is_empty() {
            sampled
          } else {
            WireGroup::{ shell: sampled, holes: openings, active: i, }.view()
          }
          let driver = if holes.is_empty() {
            shell
          } else {
            WireGroup::{ shell, holes, active: i, }.view()
          }
          let label = if i == 0 { name } else { holes[i - 1].0 }
          out.push({
            name: label,
            grid: Sections(loft),
            stations: Some({ base, marks, driver, }),
            body: None,
            pad: false,
            frame,
            walls: rings.get(i).unwrap_or([]),
            wrap,
          })
        }
        if path is Some(e) {
          out.push(e)
        }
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
      ["Sewn", Array(faces)] => {
        let list = wrapped(wrap, args, 1)
        for k, entry in faces {
          guard entry is Array(fields) && fields is [String(id), child, _] else {
            fail("Invalid sheet entry")
          }
          visit(
            child,
            frame,
            id,
            wrapped(wrapped(list, faces, k), fields, 1),
            None,
          )
        }
      }
      ["Rule", _, _] | ["Turn", _, _, _, _] =>
        for k in (if args[0] == "Rule" { [1, 2] } else { [1] }) {
          let target = if args[0] == "Turn" { profiles } else { out }
          target.push({
            name,
            grid: Path(@json.from_json(args[k])),
            stations: None,
            body: None,
            pad: false,
            frame,
            walls: [],
            wrap: wrapped(wrap, args, k),
          })
        }
      ["Net", data]
      | ["SplinePad", data]
      | ["Thicken", data, _]
      | ["NormalSkin", data, _, _] =>
        out.push({
          name,
          grid: Net(@json.from_json(data)),
          stations: None,
          body: skin,
          pad: args[0] == "SplinePad" || args[0] == "Thicken",
          frame,
          walls: [],
          wrap: wrapped(wrap, args, 1),
        })
      ["NetworkPad", u, r, v, g] | ["Network", u, r, v, g] =>
        out.push({
          name,
          grid: Crossing(
            @json.from_json(u),
            @json.from_json(r),
            @json.from_json(v),
            @json.from_json(g),
          ),
          stations: None,
          body: skin,
          pad: args[0] == "NetworkPad",
          frame,
          walls: [],
          wrap,
        })
      _ => ()
    }
  }
  visit(shape, @solid.identity(), "", x => x, None)
  out + profiles
}

///|
fn Grid::size(grid : Grid) -> (Int32, Int32) {
  match grid {
    Sketch(_, solution) => (solution.points.length(), 1)
    Path(c) => (c.poles.length(), 1)
    Sections(s) => (s.ts.length(), s.rows[0].length())
    Net(s) => (s.net.length(), s.net[0].length())
    Crossing(us, _, vs, _) => (us.length(), vs.length())
  }
}

///|
fn Grid::point(grid : Grid, i : Int32, j : Int32) -> @solid.Vec {
  match grid {
    Sketch(_, solution) => solution.points[i].1
    Path(c) => c.poles[i].point
    Sections(s) => s.rows[i][j].poles[0].point
    Net(s) => s.net[i][j].point
    Crossing(_, rows, vs, _) => rows[i].at(vs[j]).point
  }
}

///|
fn Grid::closed_path(grid : Grid) -> Bool {
  guard grid is Path(c) else { return false }
  let a = c.poles[0]
  let b = c.poles[c.poles.length() - 1]
  a.weight == b.weight && a.point.sub(b.point).length() == 0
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
    Sketch(_, _) => fail("Use the path sketch editor")
    Path(c) => {
      let poles = c.poles.copy()
      poles[i] = { point: p, weight, }
      let last = poles.length() - 1
      if (i == 0 || i == last) && grid.closed_path() {
        poles[last - i] = poles[i]
      }
      Path(@nurbs.curve(c.basis, poles))
    }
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
    Path(c) => Json(c)
    Sketch(plan, _) => Json(plan)
    Sections(s) => e.edited_sections(s)
    Crossing(us, rows, vs, guides) => {
      let name = if e.pad { "NetworkPad" } else { "Network" }
      [name, Json(us), Json(rows), Json(vs), Json(guides)]
    }
    Net(s) => Json(s)
  }
  (e.wrap)(node)
}

///|
fn revolved_ring(major : Double, minor : Double) -> Json raise {
  guard major > minor && minor > 0 else {
    fail("Tube radius must be smaller than ring radius")
  }
  let b = @nurbs.basis(2, [0, 0, 0, 0.25, 0.25, 0.5, 0.5, 0.75, 0.75, 1, 1, 1])
  let profile : Array[(Double, Double)] = [
    (1, 0),
    (1, 1),
    (0, 1),
    (-1, 1),
    (-1, 0),
    (-1, -1),
    (0, -1),
    (1, -1),
    (1, 0),
  ]
  let circle = @nurbs.curve(
    b,
    profile.mapi((i, p) => {
      point: @solid.v(major + minor * p.0, 0, minor * p.1),
      weight: if i % 2 == 0 {
        1.0
      } else {
        0.5.sqrt()
      },
    }),
  )
  let turn : Json = [
    "Turn",
    Json(circle),
    Json(@solid.v(0, 0, 0)),
    Json(@solid.v(0, 0, 1)),
    360,
  ]
  ["Freeform", ["Sewn", [["ring", turn, true]]]]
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

///|
fn read_sections(
  node : Json,
  wrap : (Json) -> Json,
  frame : @solid.Frame,
  name : String,
) -> (Loft, Editor?) raise {
  guard node is Array(args) else { fail("Check section source") }
  let (bindings, links, body, body_wrap) : (
    Array[@sketch.SectionPlan],
    Array[@sketch.Coupling],
    Json,
    (Json) -> Json,
  ) = match node {
    ["Sectioned", data, child] =>
      (@json.from_json(data), [], child, wrapped(wrap, args, 2))
    ["Coupled", data, joints, child] =>
      (
        @json.from_json(data),
        @json.from_json(joints),
        child,
        wrapped(wrap, args, 3),
      )
    _ => ([], [], node, wrap)
  }
  guard body is Array(parts) else { fail("Check section source") }
  let (raw, inner) = match body {
    ["Freeform", spec] => (spec, wrapped(body_wrap, parts, 1))
    _ => (body, body_wrap)
  }
  guard raw is Array(slots) else { fail("Check section source") }
  let (input, sketch) : (@brep.Construction, (@sketch.Spatial, @sketch.Path)?) = match
    raw {
    ["SpatialSweep", raw, ts, rows, x, Number(a, ..), Number(tol, ..)] => {
      let plan : @sketch.Spatial = @json.from_json(raw)
      let solved = plan.solve()
      (
        Spine(
          @json.from_json(ts),
          @json.from_json(rows),
          solved.curve,
          @json.from_json(x),
          a,
          tol,
        ),
        Some((plan, solved)),
      )
    }
    _ => (@json.from_json(raw), None)
  }
  let (input, status) = if bindings.is_empty() && links.is_empty() {
    (input, (0, []))
  } else {
    let result = @sketch.solve_sections(bindings, links, input)
    (result.construction, (result.freedom, result.redundant))
  }
  let loft = Loft::read(
    input,
    bindings~,
    links~,
    status~,
    plan=sketch.map(p => p.0),
  )

  let route_editor = if sketch is Some((plan, solved)) {
    Some(Editor::{
      name,
      grid: Sketch(plan, solved),
      stations: None,
      body: None,
      pad: false,
      frame,
      walls: [],
      wrap: wrapped(inner, slots, 1),
    })
  } else if loft.sweep is Some(route) {
    Some({
      name,
      grid: Path(route.path),
      stations: None,
      body: None,
      pad: false,
      frame,
      walls: [],
      wrap: wrapped(inner, slots, if route.guided { 4 } else { 3 }),
    })
  } else {
    None
  }
  ({ ..loft, authored: Some(node), }, route_editor)
}
