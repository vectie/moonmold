///|
test "an explicit side fixes asymmetric setbacks through replay" {
  let d = paired().design
  let top = support(d, 0, "plate/top")
  let b = d.body("base")
  let i = b.faces[top.index].loops[0][0].edge
  let edge = b.bind("base", Edge, i)
  let length = b.edges[i].curve.at(1).sub(b.edges[i].curve.at(0)).length()
  let next = d.revise([Model("base", BevelPair(edge, d.reference(top), 2, 3))])
  assert_true(
    (d.parts[0].volume - next.parts[0].volume - 3 * length).abs() < 1.0e-6,
  )
  let replay = rebuild(@json.from_json(Json(next.timeline)), None)
  assert_eq(next.source, replay.source)
}

///|
test "two depths and a through tool shared by separate definitions" {
  let d = paired().design
  let p = empty_profile(XY).draw(Rectangle, [v(6, 15, 0), v(102, 22, 0)])
  let cell = p.solve(d).cells()[0]
  let f = Feature::{
    sketch: 0,
    region: cell.key,
    tool: Both,
    amount: 9,
    second: 4,
    mode: Create,
    stop: None,
  }
  let a = d.revise([AddSketch(p), Model("blank", Build(f))])
  let (lo, hi) = a.body("blank").bounds()
  assert_true(lo.z == -4 && hi.z == 9)
  let b = d.revise([
    AddSketch(p),
    Across(["base", "puck"], { ..f, tool: Through, mode: Subtract, }),
  ])
  assert_true((b.parts[0].volume - (80 * 48 - 74 * 7) * 12).abs() < 1.0e-6)
  assert_true((b.parts[1].volume - (16 * 16 - 12 * 7) * 8).abs() < 1.0e-6)
  let station = Station::new(paired(), Solid)
  station.choices[0] = 7
  assert_true(station.visible(2) && station.visible(3))
  station.choices[0] = 8
  assert_true(!station.visible(2) && !station.visible(3))
  let target = d.reference(support(d, 0, "plate/top"))
  let stopped = { ..f, tool: StopShort, stop: Some(target), amount: 2, }
  let limited = d.revise([AddSketch(p), Model("slab", Build(stopped))])
  assert_true((limited.body("slab").bounds().1.z - 10).abs() < 1.0e-7)
}

///|
test "rotating path placements carry each tangent" {
  let form = Station::new(paired(), Replicate)
  form.choices[0] = 5
  assert_true(form.visible(3) && form.visible(7) && !form.visible(5))
  let p = empty_profile(XY)
    .draw(Path, [v(0, 0, 0)])
    .draw(Path, [v(10, 0, 0)])
    .draw(Path, [v(20, 10, 0)])
  let c = p.rail.unwrap().solve().curve
  let frames = path_poses(c, 3)
  for i, f in frames {
    let q = c.at((i + 1).to_double() / 3)
    assert_true(f.point(c.at(0).point).sub(q.point).length() < 1.0e-7)
    assert_true(
      f.direction(c.at(0).tangent.unit()).sub(q.tangent.unit()).length() <
      1.0e-7,
    )
  }
}
