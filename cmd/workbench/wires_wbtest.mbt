///|
fn hollow_blank(op : String) -> Desk raise {
  let d = Desk::open(sample())
  section_start(d, op)
  lines(d, [(0, 0), (20, 0), (20, 16), (0, 16)])
  revision(d, "action=useprofile")
  revision(d, "action=drawpassage")
  lines(d, [(3, 3), (3, 9), (7, 9), (7, 3)])
  revision(d, "action=useprofile")
  d
}

///|
test "independent rational and polygon passages share a pair of material caps and a single path" {
  for op in ["newloft", "newsweep", "newsweep&driver=sketch"] {
    let d = hollow_blank(op)
    assert_true(section_set(d).inner())
    round_trip_volume(d, 3552)
    revision(d, "action=branch&branch=0")
    revision(d, "action=drawpassage")
    guard d.pending is Some(Profile(board)) else { fail("Missing passage") }
    assert_eq(board.context.length(), 2)
    lines(d, [(12, 4), (16, 4), (16, 8), (12, 8)])
    revision(d, "action=pickpole&edge=1&pole=0")
    revision(d, "action=arc&angle=180")
    revision(d, "action=useprofile")
    assert_eq(d.branch, 2)
    let v = 12.0 * (280.0 - 2.0 * @math.PI)
    round_trip_volume(d, v)
    revision(d, "action=station&station=0.375")
    round_trip_volume(d, v)
    let cold = Desk::open(d.model.source)
    let parts = cold.model.parts[cold.selected].surfaces
    assert_eq(parts.length(), if op == "newloft" { 3 } else { 4 })
    for i in 0..<3 {
      guard parts[i].grid is Sections(s) else { fail("Missing loop") }
      assert_eq(s.ts, [0.0, 0.375, 1.0])
    }
    revision(cold, "action=branch&branch=1")
    revision(cold, "action=fillpassage")
    assert_eq(cold.branch, 0)
    assert_eq(cold.model.parts[cold.selected].surfaces[1].name, "bore2")
    round_trip_volume(cold, v + 288)
    revision(cold, "action=branch&branch=1")
    revision(cold, "action=fillpassage")
    assert_false(cold.model.source.stringify().contains("Passages"))
    round_trip_volume(cold, 3840)
    revision(cold, "action=undo")
    round_trip_volume(cold, v + 288)
  }
}

///|
test "an invalid opening retains the draft and original body" {
  let d = hollow_blank("newloft")
  revision(d, "action=branch&branch=0")
  let accepted = d.model.source
  for
    loop_ in [
      [(4, 4), (6, 4), (6, 6), (4, 6)],
      [(2, 2), (8, 2), (8, 11), (2, 11)],
      [(7, 5), (9, 5), (9, 6), (7, 6)],
      [(5, 6), (11, 6), (11, 12), (5, 12)],
      [(18, 2), (21, 2), (21, 5), (18, 5)],
      [(23, 2), (25, 2), (25, 4), (23, 4)],
    ] {
    revision(d, "action=drawpassage")
    lines(d, loop_)
    let version = d.version
    assert_true(
      try {
        revision(d, "action=useprofile")
        false
      } catch {
        _ => true
      },
    )
    assert_true(
      d.version == version &&
      d.pending is Some(Profile(_)) &&
      d.model.source == accepted,
    )
    revision(d, "action=cancel")
  }
  revision(d, "action=branch&branch=1")
  assert_true(
    try {
      revision(d, "action=guide&gx=-2&gy=3&gz=6")
      false
    } catch {
      _ => true
    },
  )
  assert_eq(d.model.source, accepted)
}

///|
test "independent passage dimensions follow one shared sweep sketch" {
  let d = Desk::open(sample())
  section_start(d, "newsweep&driver=sketch")
  lines(d, [(0, 0), (20, 0), (20, 16), (0, 16)])
  revision(d, "action=useprofile")
  revision(d, "action=drawpassage")
  lines(d, [(2, 2), (6, 2), (6, 6), (2, 6)])
  for i in [2, 1] {
    revision(d, "action=pickpole&edge=\{i}&pole=0")
    revision(d, "action=allow&axis=x")
  }
  revision(d, "action=relate&kind=vertical&b=3")
  revision(d, "action=pickpole&edge=0&pole=0")
  revision(d, "action=relate&kind=length&d=5")
  revision(d, "action=useprofile")
  round_trip_volume(d, 3600)
  revision(d, "action=branch&branch=2")
  revision(d, "action=dimension&rule=2&d=16")
  round_trip_volume(d, 4800)
  let source = d.model.source
  revision(d, "action=table")
  guard d.sizes is Some(grid) else { fail("Missing passage parameters") }
  let options = grid.grid.parameters(0, reset=false)
  for name in ["Section 0 #2", "Section 1 #2"] {
    guard options.search_by(p => p.2 == "sweep:bore1" && p.3 == name) is Some(i) else {
      fail("Missing bore rule")
    }
    revision(d, "action=sizes&structure=add&parameter=\{options[i].0}")
  }
  revision(d, "action=sizes&n0=8&n1=8")
  guard grid.selected() is Some(row) else { fail("Missing driven row") }
  round_trip_volume(Desk::open(row), 4608)
  revision(d, "action=sizes&n1=22")
  assert_true(grid.selected() is None)
  revision(d, "action=language")
  assert_true(d.page(None).contains("壁面之间"))
  assert_eq(d.model.source, source)
}

///|
test "transform a whole end about the outer centre without losing the bore" {
  let d = hollow_blank("newloft")
  revision(d, "action=branch&branch=0")
  revision(d, "action=locate&u=2&v=1")
  let edit = "action=contour&cx=12&cy=10&cz=14&sx=100&sy=100&angle=0"
  let accepted = d.model.source
  assert_true(
    try {
      revision(d, edit)
      false
    } catch {
      _ => true
    },
  )
  assert_eq(d.model.source, accepted)
  revision(d, edit + "&together=yes")
  round_trip_volume(d, 4144)
  revision(d, "action=branch&branch=1")
  let s = section_set(d)
  assert_true(s.centre(1).sub(@solid.v(7, 8, 14)).length() < 1.0e-8)
  assert_true(s.centre(0).sub(@solid.v(5, 6, 0)).length() < 1.0e-8)
}
