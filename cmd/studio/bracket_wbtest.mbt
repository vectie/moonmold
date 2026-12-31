///|
fn bracket_stock() -> Studio raise {
  let q = empty_profile(XY).draw(Rectangle, [v(-44, -28, 0), v(44, 28, 0)])
  let s = pad_for(q)
  s.action(OpenTool(Solid))
  s.action(CommandAction(1))
  guard s.draft is Some(_) else { fail("preview") }
  s.action(CommandAction(2))
  s
}

///|
fn edge_pair(s : Studio) -> Station raise {
  let tool = Station::new(s, RoundEdges)
  let part = s.design.parts[0]
  tool.picks.clear()
  for i, e in part.body.edges {
    let a = part.body.vertices[e.start]
    let b = part.body.vertices[e.end]
    if (a.z - b.z).abs() > 11.99 && a.y < 0 {
      tool.picks.push({ part: 0, kind: Edge, index: i, })
    }
  }
  guard tool.picks.length() == 2 else { fail("Choose the two front corners") }
  tool
}

///|
test "native station cancels a multi-edge round and rejects a stale preview" {
  let s = bracket_stock()
  let original = s.design.source
  let pair = edge_pair(s)
  s.station = Some(pair)
  pair.command(s, 1)
  guard s.draft is Some(updated) else { fail("No edge preview") }
  assert_true(
    (updated.parts[0].volume - 12 * (4928 - 2 * (4 - @math.PI))).abs() < 1.0e-5,
  )
  pair.key(s, 57)
  pair.key(s, 57)
  assert_true(s.draft is None)
  let failed = try {
    pair.command(s, 1)
    false
  } catch {
    _ => true
  }
  assert_true(failed && s.draft is None)
  pair.key(s, 27)
  assert_eq(s.design.source, original)
}

///|
fn ribbed() -> Studio raise {
  let s = bracket_stock()
  s.accept(edge_pair(s).build(s))
  s.action(Sketch(-1))
  let pad = s.pad.unwrap()
  let profile = empty_profile(XY).draw(Rectangle, [v(-40, 14, 0), v(40, 20, 0)])
  pad.update(profile, s.design)
  s.action(PadAction(1))
  s.action(OpenTool(Solid))
  s.action(Cycle(1, 4))
  s.action(SetValue(2))
  s.key(50, false)
  s.key(52, false)
  s.key(13, false)
  s.key(13, false)
  return s
}

///|
test "native bracket combines the rib and the rounded base" {
  let s = ribbed()
  assert_true(
    (s.design.parts[0].volume - 12 * (4928 - 2 * (4 - @math.PI) + 480)).abs() <
    1.0e-5,
  )
  s.action(View(1))
  let paint = Paint::open(1234, 730)
  defer paint.close()
  let tool = top_station(s, Rows)
  tool.choices[1] = 1
  s.station = Some(tool)
  let buttons = s.panel(paint)
  assert_true(buttons.any(b => b.action == CommandAction(1)))
  if @env.get_env_var("MOONMOLD_STUDIO_EVIDENCE") is Some(dir) {
    @fs.write_bytes_to_file(dir + "/solid.png", paint.canvas.png())
  }
}

///|
test "extent linked to upper plane, cut and intersection rerun on editing target" {
  let s = bracket_stock()
  s.action(View(1))
  s.begin(400, 300, 1)
  let key = s.design.reference(s.selected.unwrap())
  let sketch = empty_profile(XY).draw(Rectangle, [v(-4, -4, 0), v(4, 4, 0)])
  let t = s.design.timeline.sketch(1, sketch)
  s.accept(rebuild(t, Some(s.design)))
  let r = Feature::{
    sketch: 1,
    region: sketch.solve(s.design).cells()[0].key,
    amount: 20,
    second: 0,
    tool: ToFace,
    mode: Subtract,
    stop: Some(key),
  }
  let cut = s.solid_preview(r)
  assert_true((cut.parts[0].volume - 12 * (4928 - 64)).abs() < 1.0e-6)
  let common = s.solid_preview({ ..r, mode: Intersect, })
  assert_true((common.parts[0].volume - 12 * 64).abs() < 1.0e-6)
  s.accept(cut)
  s.action(Inspect(0))
  s.action(Field(0))
  s.typed = "16"
  s.submit()
  assert_true((s.design.parts[0].volume - 16 * (4928 - 64)).abs() < 1.0e-6)
}

///|
test "sketch size collapse and invalid draft cannot replace the solid" {
  let s = bracket_stock()
  let old = s.design.source
  let r = first_feature(s)
  for tool in [FormTool::Thin, Taper] {
    let rejected = try {
      ignore(s.solid_preview({ ..r, tool, second: 95, }))
      false
    } catch {
      _ => true
    }
    assert_true(rejected)
  }
  assert_eq(s.design.source, old)
}
