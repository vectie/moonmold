///|
#derive(FromJson, ToJson)
priv enum SheetEdit {
  Network(Array[(Int32, Double)], Array[(Int32, Double)])
  Fair(Int32, Int32, Double, Double, Bool)
  Open(Patch)
  Crop(Int32, Double, Double, Double, Double)
  Divide(Int32, Double)
  MovePoles(Int32, Int32, Int32, Vec)
  MatchEdge(Int32, Int32, Int32, Int32, Int32)
  Load(@brep.Sheet)
  Boundary(Int32, Array[@brep.SheetLoop])
  SketchTrim(Int32, Int32, String)
  Retain(Int32, Int32, Array[@brep.SheetPieceKey])
  Mutual(Int32, Int32, Array[@brep.SheetPieceKey], Array[@brep.SheetPieceKey])
  RestoreLoop(Int32, String)
  Untrim(Int32)
}

///|
fn Timeline::nets(t : Timeline) -> Array[@nurbs.Surface] raise {
  t.patches().map(s => s.build())
}

///|
fn Timeline::patches(t : Timeline) -> Array[@brep.Sheet] raise {
  let nets : Array[@brep.Sheet] = []
  fn patch(i : Int32) -> @brep.Sheet raise {
    guard nets.get(i) is Some(s) else { fail("Choose a sheet number") }
    s
  }
  fn sheet(i : Int32) -> @nurbs.Surface raise {
    guard patch(i) is Net(s) else { fail("Edit the support before trimming") }
    s
  }
  for edit in t.sheets.unwrap_or([]) {
    match edit {
      Network(rows, cols) => {
        let net = @nurbs.network(
          rows.map(p => p.1),
          rows.map(p => t.path_curve(p.0)),
          cols.map(p => p.1),
          cols.map(p => t.path_curve(p.0)),
        )
        nets.push(Net(net))
      }
      Fair(i, iterations, strength, limit, tangents) =>
        nets[i] = Net(fair_net(sheet(i), iterations, strength, limit, tangents))
      Load(s) => nets.push(s)
      Boundary(i, loops) => nets[i] = Bound(patch(i), loops)
      SketchTrim(i, index, key) => {
        guard t.sketches().get(index) is Some(profile) else {
          fail("Choose a cutting sketch")
        }
        let seed = evaluate(t, t.base, None)
        let cells = profile.solve(seed).cells()
        guard cells.search_by(c => c.key == key) is Some(j) else {
          fail("Choose the cutting region again")
        }
        let frame = profile.plane.frame(seed)
        let support = patch(i).build()
        let loops = cells[j].loops.mapi((n, wire) => {
          let edges = wire.map(pair => pullback(pair.1, frame, support))
          @brep.SheetLoop::{
            name: "sketch-" + index.to_string() + "-" + n.to_string(),
            outer: n == 0,
            edges,
          }
        })
        nets[i] = Bound(patch(i), loops)
      }
      Mutual(i, j, left, right) => {
        guard i != j && !left.is_empty() && !right.is_empty() else {
          fail("Select regions on both sheets")
        }
        let a = patch(i)
        let b = patch(j)
        nets[i] = Keep(a, b, false, left)
        nets[j] = Keep(a, b, true, right)
      }
      Retain(i, j, keys) => {
        guard i != j && !keys.is_empty() else {
          fail("Choose a cutting sheet and regions")
        }
        let keep = @brep.Sheet::Keep(patch(i), patch(j), false, keys)
        ignore(keep.open_faces())
        nets[i] = keep
      }
      Untrim(i) => nets[i] = Net(patch(i).build())
      RestoreLoop(i, name) => nets[i] = Restore(patch(i), name)
      Open(p) => {
        guard p.surfaces(t).0 is SheetSkin(Net(s), _, _) else {
          fail("Use an open surface recipe")
        }
        nets.push(Net(s))
      }
      Crop(i, a, b, c, d) => nets[i] = Net(sheet(i).trim(a, b, c, d))
      Divide(i, u) => {
        let base = sheet(i)
        // Reparameterising a crop can shift an existing interior knot by
        // one ulp. Splitting beside it creates a nearly zero width span.
        let knots = base.u.breaks()
        let exact = knots.search_by(x => {
          x > 0 && x < 1 && (x - u).abs() < 1.0e-14
        })
        let (a, b) = base.split(exact.map(k => knots[k]).unwrap_or(u))
        nets[i] = Net(a)
        nets.push(Net(b))
      }
      MovePoles(i, start, count, delta) => {
        let s = sheet(i)
        let net = s.net.map(row => row.copy())
        let n = net[0].length()
        guard start >= 0 && count > 0 && start <= net.length() * n - count else {
          fail("Check the pole range")
        }
        for j in start..<(start + count) {
          let p = net[j / n][j % n]
          net[j / n][j % n] = { ..p, point: p.point.add(delta), }
        }
        nets[i] = Net(@nurbs.surface(s.u, s.v, net))
      }
      MatchEdge(i, j, a, b, k) => {
        let edges = [@nurbs.Side::U0, U1, V0, V1]
        guard i != j && edges.get(a) is Some(x) && edges.get(b) is Some(y) else {
          fail("Choose distinct sheets and edges 1 to 4")
        }
        nets[i] = Net(sheet(i).match_boundary(x, sheet(j), y, false, k, 1))
      }
    }
  }
  nets
}

///|
fn Timeline::skin(
  t : Timeline,
  index : Int32,
  wall : Double,
) -> @brep.Construction raise {
  guard t.patches().get(index) is Some(s) && wall != 0 else {
    fail("Choose an open sheet and nonzero thickness")
  }
  SheetSkin(s, wall, 0.01)
}

///|
fn Timeline::wire_grid(t : Timeline) -> Array[(Vec, Vec)] raise {
  let lines = []
  for recipe in t.patches() {
    guard recipe is Net(sheet) else {
      for face in recipe.open_faces() {
        for wire in face.wires {
          for edge in wire {
            for j in 0..<32 {
              lines.push(
                (edge.at(j.to_double() / 32), edge.at((j + 1).to_double() / 32)),
              )
            }
          }
        }
      }
      continue
    }
    for i in 0..<=10 {
      let a = i.to_double() / 10
      let mut u = sheet.at(a, 0).point
      let mut w = sheet.at(0, a).point
      for j in 1..<=24 {
        let b = j.to_double() / 24
        let x = sheet.at(a, b).point
        let y = sheet.at(b, a).point
        lines.push((u, x))
        lines.push((w, y))
        u = x
        w = y
      }
    }
  }
  lines
}

///|
fn Station::sheet_build(a : Station, s : Studio) -> Design raise {
  let t = s.design.timeline
  let edits = t.sheets.unwrap_or([]).copy()
  let i = a.index(0)
  let k = a.choices[0]
  fn open_sheet(first : Int32, count : Int32, tool : PatchTool) {
    edits.push(
      Open({
        tool,
        first,
        count,
        wall: 1,
        extension: 0,
        pole: 0,
        shift: v(0, 0, 0),
        order: 0,
      }),
    )
  }
  match k {
    4 => open_sheet(i, a.index(1) + 1, Loft)
    5 => open_sheet(i, 4, Fill)
    6 => edits.push(Crop(i, a.number(1), a.number(2), a.number(3), a.number(4)))
    7 => edits.push(Divide(i, a.number(1)))
    8 =>
      edits.push(
        MovePoles(
          i,
          a.index(1),
          a.index(2) + 1,
          v(a.number(5), a.number(6), a.number(7)),
        ),
      )
    9 =>
      edits.push(MatchEdge(i, a.index(1), a.index(2), a.index(3), a.choices[1]))
    10 => {
      guard t.steps.get(i) is Some({ op: Skin(p), .. }) && p.tool == Stitch else {
        fail("Choose a stitched shell feature")
      }
      for j in 0..<(p.count / 2) {
        open_sheet(p.first + 2 * j, 2, Loft)
      }
    }
    11 =>
      return rebuild(
        t.add("part-" + t.next_id(), Thicken(i, a.number(2))),
        Some(s.design),
      )
    _ => fail("Unknown sheet operation")
  }
  rebuild({ ..t, sheets: Some(edits), }, Some(s.design))
}

///|
fn pullback(
  c : @brep.Curve,
  f : @solid.Frame,
  s : @nurbs.Surface,
) -> @nurbs.Curve raise {
  let edge : @brep.Curve = match c {
    Line(a, b) => Line(f.point(a), f.point(b))
    Arc(o, x, y, a) => Arc(f.point(o), f.direction(x), f.direction(y), a)
    Bezier(a, b, c, d) => Bezier(f.point(a), f.point(b), f.point(c), f.point(d))
    Rational(q, a, b) => Rational(q.placed(f), a, b)
    Trace(_) => fail("Choose an exact sketch edge")
  }
  if edge.exchange_pcurve(s) is Some(path) {
    return path
  }
  guard edge.fitted_pcurve(s) is Some(path) else {
    fail("Place the trim wire on the sheet")
  }
  path
}
