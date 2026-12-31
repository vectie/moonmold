///|
fn path_session(lines : Array[(Vec, Vec)]) -> Studio raise {
  let s = Studio::new(blank(), 900 - LEFT - RIGHT, 600 - TOP - FOOT)
  let profiles = lines.map(pair => {
    empty_profile(XY).draw(Path, [pair.0]).draw(Path, [pair.1])
  })
  s.accept(rebuild({ ..s.design.timeline, profiles: Some(profiles), }, None))
  s.action(OpenTool(Surfaces))
  s
}

///|
test "skin a loft, edit and extend a pole net, reopen and check blend seams" {
  let s = path_session([0.0, 10, 20, 30].map(x => (v(x, 0, 0), v(x, 6, 0))))
  let a = s.station.unwrap()
  a.command(s, 1)
  assert_true((s.draft.unwrap().parts[0].volume - 60).abs() < 1.0e-6)
  let paint = Paint::open(900, 600)
  defer paint.close()
  let buttons = s.panel(paint)
  assert_true(buttons.any(b => b.action == SetValue(7)))
  a.command(s, 2)
  s.action(Inspect(0))
  s.action(OpenTool(Surfaces))
  let b = s.station.unwrap()
  b.values[3] = "0.1"
  b.values[5] = "-1"
  b.command(s, 1)
  assert_true(s.draft.unwrap().parts[0].volume > 60)
  b.command(s, 2)
  let replay = Studio::new(s.journal(), 800, 600)
  assert_eq(replay.design.source, s.design.source)
  s.restore(false)
  s.restore(false)
  s.action(OpenTool(Surfaces))
  let c = s.station.unwrap()
  c.choices[0] = 2
  c.choices[1] = 1
  c.command(s, 1)
  assert_true(c.result.contains("/mm"))
  assert_true((s.draft.unwrap().parts[0].volume - 60).abs() < 1.0e-6)
}

///|
test "fill an exact planar loop and stitch a closed shell from ordered face paths" {
  let o = v(0, 0, 0)
  let x = v(10, 0, 0)
  let y = v(0, 6, 0)
  let z = v(0, 0, 4)
  let s = path_session([(o, x), (y, y.add(x)), (o, y), (x, x.add(y))])
  let a = s.station.unwrap()
  a.choices[0] = 1
  a.command(s, 1)
  assert_true((s.draft.unwrap().parts[0].volume - 60).abs() < 1.0e-6)
  let rails = []
  for
    (p, u, w) in [
      (o, y, x),
      (z, x, y),
      (o, x, z),
      (y, z, x),
      (o, z, y),
      (x, y, z),
    ] {
    rails.push((p, p.add(w)))
    rails.push((p.add(u), p.add(u).add(w)))
  }
  let closed = path_session(rails)
  let t = closed.design.timeline
  let patches = Array::makei(6, i => {
    SheetEdit::Load(Rule(t.path_curve(2 * i), t.path_curve(2 * i + 1)))
  })
  let rows = Array::makei(6, i => ("panel-" + i.to_string(), i, true))
  let open = rebuild({ ..t, sheets: Some(patches), }, None)
  let stitched = rebuild(
    RevisionEdit::StitchSheets("box", rows).plan(open),
    Some(open),
  )
  assert_true((stitched.parts[0].volume - 240).abs() < 1.0e-6)
  let cold = rebuild(@json.from_json(Json(stitched.timeline)), None)
  assert_eq(cold.source, stitched.source)
  assert_true(
    try {
      ignore(
        rebuild(
          RevisionEdit::StitchSheets("bad", rows[:5].to_owned()).plan(open),
          Some(open),
        ),
      )
      false
    } catch {
      _ => true
    },
  )
  let tool = closed.station.unwrap()
  tool.choices[0] = 3
  tool.values[1] = "12"
  tool.command(closed, 1)
  assert_true((closed.draft.unwrap().parts[0].volume - 240).abs() < 1.0e-6)
  tool.values[1] = "10"
  assert_true(
    try {
      tool.command(closed, 1)
      false
    } catch {
      _ => true
    },
  )
  assert_true(closed.draft is None)
}
