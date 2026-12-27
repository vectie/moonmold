///|
fn fixture_part(id : String, base : Stock) -> Component {
  {
    id,
    name: id,
    geometry: None,
    seed: None,
    peers: Map([]),
    grouped: false,
    tree: Some({ base, steps: [], rules: [], next_id: 1, }),
    pose: identity(),
  }
}

///|
fn fixture_link(joint : Joint) -> Coupling {
  {
    parent: "base",
    source: "+Z",
    target: "-Z",
    joint,
    offset: vec(0, 0, 0),
    clocking: 0,
    size: Independent,
  }
}

///|
fn mate(id : String, m : Coupling) -> MateEdit {
  { kind: "mate", id, placement: Attach(m), }
}

///|
test "frame placements, stock anchors and angular presets are right handed" {
  let base = fixture_part("base", Box(80, 40, 6))
  let child = fixture_part("cover", Box(60, 20, 2))
  for
    (joint, dot) in [
      (Coincident, -1.0),
      (Distance(3), -1.0),
      (Parallel, 1.0),
      (Perpendicular, 0.0),
      (Angle(60), 0.5),
      (Fixed, 1.0),
      (Concentric, 1.0),
    ] {
    let solved = resolve_mates([child, base], [
      mate("cover", fixture_link(joint)),
    ])
    let p = solved[0].pose
    assert_true((p.x.cross(p.y).dot(p.z) - 1).abs() < 0.00000001)
    let f = p.compose(child.mount_point("-Z"))
    assert_true((f.z.z - dot).abs() < 0.00000001)
    assert_true(f.origin.z == (if joint is Distance(_) { 9 } else { 6 }))
    assert_eq(f.origin.x, 40.0)
    assert_eq(f.origin.y, 20.0)
  }
}

///|
test "reversed order, movement, shared lengths and release preserve world coordinates" {
  let base = {
    ..fixture_part("base", Box(90, 50, 8)),
    pose: { ..identity(), origin: vec(-10, 25, 3), },
  }
  let pin = fixture_part("pin", Cylinder(6, 6, 10, 48))
  let tray = fixture_part("tray", Box(30, 20, 4))
  let shaft = {
    ..fixture_link(Fixed),
    source: "X",
    target: "Z",
    size: Follow("width", "height", 1, 6),
  }
  let hinge = {
    ..fixture_link(Revolute(20, 90, 90)),
    source: "Z",
    target: "X",
    parent: "pin",
    size: Follow("height", "width", 1, -6),
  }
  let edits = [
    mate("tray", hinge),
    mate("pin", shaft),
    { kind: "mate", id: "base", placement: Ground, },
  ]
  let out = resolve_mates([tray, pin, base], edits)
  assert_eq(out[0].extent().x, 90.0)
  assert_eq(out[1].extent().z, 96.0)
  assert_eq(out[0].pose.y.z, 1.0)
  assert_eq(Json(out[0].pose.point(out[0].centre())), Json(vec(35, 50, 7)))
  let release = change_mate(edits, {
    kind: "mate",
    id: "tray",
    placement: Release,
  })
  assert_eq(Json(resolve_mates(out, release)[0].pose), Json(out[0].pose))
  let again = resolve_mates(out, edits)
  assert_eq(Json(again[0].pose), Json(out[0].pose))
}

///|
test "slider separates, touches and overlaps at three positions" {
  let base = fixture_part("base", Box(10, 10, 10))
  let block = fixture_part("block", Box(10, 10, 10))
  for x in [8.0, 10.0, 12.0] {
    let m = { ..fixture_link(Slider(0, 12, x)), source: "Z", target: "Z", }
    let out = resolve_mates([base, block], [mate("block", m)])
    assert_eq(out[1].pose.origin.z, x)
    assert_eq(stock_overlap(base, out[1]), x < 10)
  }
  let sweep = range_check(
    [base, block],
    [],
    mate("block", {
      ..fixture_link(Slider(0, 12, 0)),
      source: "Z",
      target: "Z",
    }),
  )
  assert_true(sweep.contains("interference 10 · touch 1 · unresolved 0"))
  assert_true(sweep.contains("Gap 1 mm"))
}

///|
test "only a centred narrow shaft has nominal bore clearance" {
  let stock = fixture_part("base", Box(20, 20, 5))
  let body = { ..stock, tree: Some(with_hole(stock.tree.unwrap(), [])), }
  let pin = fixture_part("pin", Cylinder(1, 1, 8, 48))
  let joint = { ..fixture_link(Concentric), source: "1:0:mid", target: "Z", }
  let fitted = resolve_mates([body, pin], [mate("pin", joint)])[1]
  assert_true(stock_overlap(body, fitted))
  assert_true(nominal_bore(fitted, body))
  assert_false(nominal_bore({ ..fitted, pose: identity(), }, body))
  let wide = fixture_part("wide", Cylinder(3, 3, 8, 48))
  assert_false(nominal_bore({ ..wide, pose: fitted.pose, }, body))
  let query = SolidQuery::new()
  let fitted_report = query.pairs([body, fitted], None)[0]
  assert_true(fitted_report.summary().contains("Gap 0.5 mm"))
  let oversized = { ..fitted, tree: wide.tree, }
  let interference = query.pairs([body, oversized], None)[0].result.unwrap()
  assert_true(interference.contact is Interference)
  assert_true((interference.common_mm3 - 6.25 * @math.PI).abs() < 0.00001)
  let missing = { ..body, tree: None, }
  assert_true(query.pairs([missing, fitted], None)[0].result is None)
}

///|
test "reject loops, missing datums, duplicated owners and invalid joint travel" {
  let parts = [
    fixture_part("base", Box(40, 15, 3)),
    fixture_part("b", Box(10, 20, 4)),
  ]
  let link = fixture_link(Fixed)
  let b = mate("b", link)
  for
    edits in [
      [b, b],
      [b, mate("base", { ..link, parent: "b", })],
      [mate("b", { ..link, parent: "b", })],
      [mate("b", { ..link, parent: "absent", })],
      [mate("b", { ..link, source: "1:3", })],
      [mate("b", { ..link, size: Follow("width", "width", 1, -40), })],
      [mate("b", fixture_link(Revolute(20, 75, 80)))],
      [mate("b", fixture_link(Slider(1, 1, 1)))],
      [mate("b", { ..fixture_link(Concentric), offset: vec(1, 0, 0), })],
    ] {
    try resolve_mates(parts, edits) catch {
      _ => ()
    } noraise {
      _ => fail("Invalid mate accepted")
    }
  }
}

///|
test "slider travel detects a thin stop between the thirteen sampled poses" {
  let base = fixture_part("base", Box(2, 2, 0.2))
  let block = fixture_part("block", Box(2, 2, 0.2))
  let link = { ..fixture_link(Slider(-5, 115, 0)), source: "Z", target: "Z", }
  let text = range_check([base, block], [], mate("block", link))
  assert_true(text.contains("interference 0 · touch 0"))
  assert_true(
    text.contains("Contact at") && text.contains("block ↔ base"),
    msg=text,
  )
}
