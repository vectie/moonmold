///|
test "reparent a shared part through three levels and edit the definition from its occurrence" {
  let s = paired()
  s.action(OpenTool(Components))
  let a = s.station.unwrap()
  a.values[1] = "3"
  a.command(s, 1)
  a.command(s, 2)
  for id in [3, 2, 1] {
    s.action(OpenTool(Components))
    let b = s.station.unwrap()
    b.choices[0] = 6
    b.values[0] = id.to_string()
    b.values[1] = (id - 1).to_string()
    b.values[2] = "10"
    b.values[5] = "0"
    b.command(s, 1)
    b.command(s, 2)
  }
  let d = s.design
  assert_true((d.parts[2].body.bounds().0.x - 130).abs() < 1.0e-6)
  assert_true(d.bom() is [{ "module_paths": [[], [1, 2, 3]], .. }, _])
  let changed = d.change(support(d, 2, "plate/top"), Offset(2))
  assert_eq(changed.parts[0].volume, changed.parts[2].volume)
  assert_true(changed.parts[0].volume > d.parts[0].volume)
  let replay = from_step(changed.exchange_step(), 800, 600)
  let (ok, report, _) = changed.compare_exchange(replay.design)
  guard ok else { fail(report.stringify()) }
  let t = d.timeline
  let cycle = {
    ..t,
    modules: Some([
      { id: 1, parent: 3, pose: @solid.identity(), },
      { id: 3, parent: 1, pose: @solid.identity(), },
    ]),
  }
  assert_true(
    try {
      ignore(rebuild(cycle, None))
      false
    } catch {
      _ => true
    },
  )
}

///|
test "a saved variant can drive one occurrence independently" {
  let s = bracket_stock()
  let t = s.design.timeline
  let f = t.steps[0]
  let p : Parameter = {
    name: "W",
    unit: Millimetres,
    source: Fixed(f.op.numbers()[0]),
  }
  let table = Parameters::{ rows: [p], bindings: [], }.bind(
    FeatureField(f.part, f.id, f.op.category(), 0),
    Some("W"),
  )
  let size = table.assign({ ..p, source: Fixed(19), }).capture("large")
  let copy : Instance = {
    slot: "wide",
    group: 0,
    pose: @solid.translation(v(130, 0, 0)),
    source: Sized(f.part, size.name),
  }
  let out = rebuild(
    {
      ..t,
      instances: Some([copy]),
      parameters: Some(table),
      family: Some([size]),
    },
    None,
  )
  assert_true((out.parts[1].volume - out.parts[0].volume).abs() > 1)
}

///|
test "detaching a joint never retargets a saved travel limit" {
  let s = paired()
  ignore(couple(s))
  let t = s.design.timeline
  let r : Study = {
    joint: 0,
    channel: 0,
    first: "base",
    second: "puck",
    start: 5,
    stop: 0,
    allow_touch: true,
  }
  let saved = { ..t, gauges: Some([TravelLimit(r)]), }
  ignore(saved.drive(0, 0, Drive(4)))
  assert_true(
    try {
      ignore(saved.detach(0))
      false
    } catch {
      _ => true
    },
  )
}
