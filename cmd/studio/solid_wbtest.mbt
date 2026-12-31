///|
fn pad_for(q : Profile) -> Studio raise {
  let s = Studio::new(blank(), 800, 600)
  let p = blank_pad(s)
  p.update(q, s.design)
  s.action(PadAction(1))
  s
}

///|
fn rectangle_profile() -> Profile raise {
  empty_profile(XY).draw(Rectangle, [v(0, 0, 0), v(80, 48, 0)])
}

///|
fn first_feature(s : Studio) -> Feature raise {
  let cells = s.design.timeline.sketches()[0].solve(s.design).cells()
  let mut best = cells[0]
  for c in cells {
    if c.area_mm2 > best.area_mm2 {
      best = c
    }
  }
  {
    sketch: 0,
    region: best.key,
    amount: 12,
    second: 2,
    tool: OneSide,
    mode: Create,
    stop: None,
  }
}

///|
test "from blank through parametric holes, thickness, history and undo" {
  let s = pad_for(mounting_profile())
  let recipe = first_feature(s)
  let d = s.solid_preview(recipe)
  let area = 4928.0 - 128 * @math.PI
  assert_true((d.parts[0].volume - area * 12).abs() < 1.0e-5)
  s.accept(d)
  s.action(Inspect(0))
  s.action(Field(0))
  s.typed = "15"
  s.submit()
  let t = s.design.timeline
  let changed = t.sketches()[0].drag(s.design, 5, v(-26, 0, 0))
  let rebuilt = rebuild(t.sketch(0, changed), Some(s.design))
  assert_true((rebuilt.parts[0].volume - area * 15).abs() < 1.0e-5)
  s.accept(rebuilt)
  let opened = Studio::new(@json.parse(s.journal().stringify()), 800, 600)
  assert_eq(
    opened.design.revision.unwrap().step,
    s.design.revision.unwrap().step,
  )
  opened.action(Inspect(0))
  opened.action(History(4))
  assert_true(opened.design.parts.is_empty())
  opened.action(History(5))
  assert_eq(opened.design.source, rebuilt.source)
}

///|
test "symmetric reverse thin and draft extrusions have expected material and bounds" {
  let s = pad_for(rectangle_profile())
  let r = first_feature(s)
  for
    (tool, z) in [(FormTool::Symmetric, -6.0), (Reverse, -12.0), (OneSide, 0.0)] {
    let d = s.solid_preview({ ..r, tool, })
    let (lo, hi) = d.bounds()
    assert_true((lo.z - z).abs() < 1.0e-6 && (hi.z - z - 12).abs() < 1.0e-6)
  }
  let thin = s.solid_preview({ ..r, tool: Thin, })
  assert_true((thin.parts[0].volume - 12 * (80 * 48 - 76 * 44)).abs() < 1.0e-6)
  let draft = s.solid_preview({ ..r, tool: Taper, })
  let w = 12.0 * @math.tan(2.0 * @math.PI / 180)
  assert_true(
    (draft.parts[0].volume - 12.0 * (80 * 48 - 128 * w + 4 * w * w / 3)).abs() <
    1.0e-5,
  )
}

///|
test "revolve an annulus around a construction line on a non-default plane" {
  let q = empty_profile(YZ).draw(Rectangle, [v(8, 0, 0), v(13, 4, 0)])
  let (a, i) = q.add_point(v(3, 0, 0))
  let (b, j) = a.add_point(v(3, 10, 0))
  let s = pad_for(b.entity(Line(i, j), construction=true))
  let r = first_feature(s)
  let d = s.solid_preview({ ..r, tool: Turn, amount: 270, })
  assert_true((d.parts[0].volume - 225 * @math.PI).abs() < 1.0e-5)
  let (lo, hi) = d.bounds()
  assert_true(lo.z.abs() < 1.0e-7 && (hi.z - 4).abs() < 1.0e-7)
}

///|
fn top_station(s : Studio, op : Command) -> Station raise {
  s.action(View(1))
  s.begin(s.width / 2, s.height / 2, 1)
  s.gesture = Idle
  guard s.selected is Some({ kind: Face, .. }) else { fail("Select top") }
  Station::new(s, op)
}

///|
test "mount twin round threads, change pitch, preserve volume and replay" {
  let s = ribbed()
  let original = s.design.parts[0].volume
  let a = top_station(s, Rows)
  a.choices[1] = 1
  let d = a.build(s)
  assert_true(d.parts[0].volume < original - 32 * @math.PI * 12)
  s.accept(d)
  s.action(Inspect(3))
  s.action(Field(1))
  s.typed = "44"
  s.submit()
  let volumes = (original, d.parts[0].volume, s.design.parts[0].volume)
  s.action(Inspect(0))
  s.action(Field(0))
  s.typed = "15"
  s.submit()
  assert_true(s.design.parts[0].volume > d.parts[0].volume)
  let r = Studio::new(@json.parse(s.journal().stringify()), 800, 600)
  assert_eq(s.design.source, r.design.source)
  if @env.get_env_var("MOONMOLD_STUDIO_EVIDENCE") is Some(dir) {
    @fs.write_string_to_file(
      dir + "/bracket.mold.json",
      s.journal().stringify(indent=2) + "\n",
    )
    @fs.write_string_to_file(
      dir + "/bracket.scene.json",
      s.design.source.stringify(indent=2) + "\n",
    )
    r.action(View(0))
    let paint = Paint::open(1234, 730)
    defer paint.close()
    ignore(r.panel(paint))
    @fs.write_bytes_to_file(dir + "/bracket.png", paint.canvas.png())
  }
  assert_true((volumes.1 - volumes.2).abs() < 1.0e-6)
}

///|
test "hole families, mirrored bores, hollow and invalid blind depths" {
  let s = example()
  s.action(Make(0))
  let a = top_station(s, Drill)
  for choice in 0..<3 {
    a.choices[0] = choice
    a.values[5] = if choice == 2 { "90" } else { "2" }
    let d = a.build(s)
    assert_true(d.parts[0].volume < s.design.parts[0].volume)
  }
  a.values[3] = "50"
  let failed = try {
    ignore(a.build(s))
    false
  } catch {
    _ => true
  }
  assert_true(failed)
  let pattern = top_station(s, Rows)
  pattern.choices[0] = 3
  let d = pattern.build(s)
  assert_true((d.parts[0].volume - 12 * (3840 - 32 * @math.PI)).abs() < 1.0e-5)
  let open = top_station(s, Hollow).build(s)
  assert_true((open.parts[0].volume - 12 * 3840 + 10 * 76 * 44).abs() < 1.0e-5)
}
