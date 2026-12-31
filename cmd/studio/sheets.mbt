///|
#derive(FromJson, ToJson)
priv enum SheetEdit {
  Open(Patch)
  Crop(Int32, Double, Double, Double, Double)
  Divide(Int32, Double)
  MovePoles(Int32, Int32, Int32, Vec)
  MatchEdge(Int32, Int32, Int32, Int32, Int32)
}

///|
fn Timeline::nets(t : Timeline) -> Array[@nurbs.Surface] raise {
  let nets = []
  fn sheet(i : Int32) -> @nurbs.Surface raise {
    guard nets.get(i) is Some(s) else { fail("Choose a sheet number") }
    s
  }
  for edit in t.sheets.unwrap_or([]) {
    match edit {
      Open(p) => {
        guard p.surfaces(t).0 is SheetSkin(Net(s), _, _) else {
          fail("Use an open surface recipe")
        }
        nets.push(s)
      }
      Crop(i, a, b, c, d) => nets[i] = sheet(i).trim(a, b, c, d)
      Divide(i, u) => {
        let (a, b) = sheet(i).split(u)
        nets[i] = a
        nets.push(b)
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
        nets[i] = @nurbs.surface(s.u, s.v, net)
      }
      MatchEdge(i, j, a, b, k) => {
        let edges = [@nurbs.Side::U0, U1, V0, V1]
        guard i != j && edges.get(a) is Some(x) && edges.get(b) is Some(y) else {
          fail("Choose distinct sheets and edges 1 to 4")
        }
        nets[i] = sheet(i).match_boundary(x, sheet(j), y, false, k, 1)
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
  guard t.nets().get(index) is Some(s) && wall != 0 else {
    fail("Choose an open sheet and nonzero thickness")
  }
  SheetSkin(Net(s), wall, 0.01)
}

///|
fn Timeline::wire_grid(t : Timeline) -> Array[(Vec, Vec)] raise {
  let lines = []
  for sheet in t.nets() {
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
