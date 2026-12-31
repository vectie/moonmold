///|
test "exact folds, open hem, clipped corners and reliefs have consistent flat lengths" {
  for angle in [90.0, -90, 180] {
    for corners in [false, true] {
      let stock = Stock::Fold(56, 18, 26, 2, angle, 3, 0.4, true, corners)
      let expected = 74.0 + angle.abs() * @math.PI / 180 * 3.8
      for flat in [true, false] {
        let (shape, report) = stock.compile(flat)
        let s = Studio::new(stock_scene(shape), 700, 520)
        let ideal = (if flat {
            expected
          } else {
            74.0 + angle.abs() * @math.PI / 180 * 4.0
          }) *
          26 *
          2 -
          32 -
          (if corners { 32 } else { 0 })
        assert_true(
          report is { "developed_mm": Number(n, ..), .. } &&
          (n - expected).abs() < 1.0e-7,
        )
        assert_true((s.design.parts[0].volume - ideal).abs() < 1.0e-5)
      }
    }
  }
}

///|
fn stock_scene(shape : Json) -> Json {
  stock(shape, "component")
}

///|
test "hollow mitered member preserves section area times centerline" {
  let r = Stock::Beam(180, 20, 30, 2, 45, -30)
  let (shape, report) = r.compile(false)
  let s = Studio::new(stock_scene(shape), 700, 520)
  assert_true((s.design.parts[0].volume - 180 * (600 - 16 * 26)).abs() < 1.0e-6)
  assert_true(report is { "blank_mm": Number(n, ..), .. } && n > 195 && n < 196)
}

///|
test "rib union" {
  mold_sample(Rib)
}

///|
test "socket union" {
  mold_sample(Boss)
}

///|
test "cantilever on selected plane" {
  mold_sample(Clip)
}

///|
test "perimeter lip" {
  mold_sample(Lip)
}

///|
test "annular groove" {
  mold_sample(Groove)
}

///|
fn mold_sample(kind : Detail) -> Unit raise {
  let s = paired()
  let d = s.design
  let key = d.reference(support(d, 0, "plate/top"))
  let r : Molding = { kind, span: 18, rise: 7, wall: 1.5, u: 0, w: 0, }
  let next = rebuild(d.timeline.add("base", Mold(key, r)), Some(d))
  let delta = next.parts[0].volume - d.parts[0].volume
  assert_true(if kind is Groove { delta < 0 } else { delta > 0 })
  s.accept(next)
  let reopened = Studio::new(@json.parse(s.journal().stringify()), 800, 600)
  assert_eq(reopened.design.source, next.source)
}

///|
test "flat review never applies over formed stock and changed bends rebuild" {
  let s = Studio::new(blank(), 800, 600)
  s.start = true
  s.action(OpenTool(Flange))
  assert_true(!s.start)
  s.key(27, false)
  assert_true(s.start)
  s.action(OpenTool(Flange))
  let a = s.station.unwrap()
  a.values[4] = "180"
  a.choices[0] = 3
  a.command(s, 6)
  let flat = s.draft.unwrap().parts[0].volume
  assert_true(a.flat)
  a.command(s, 2)
  assert_true(s.design.parts.is_empty())
  let paint = Paint::open(1234, 730)
  defer paint.close()
  ignore(s.panel(paint))
  if @env.get_env_var("MOONMOLD_STUDIO_EVIDENCE") is Some(dir) {
    @fs.write_bytes_to_file(dir + "/flat.png", paint.canvas.png())
    @fs.write_string_to_file(
      dir + "/hem.stock.json",
      a.recipe().review().0.stringify(indent=2) + "\n",
    )
  }
  s.key(13, false)
  assert_true(!a.flat && s.draft.unwrap().parts[0].volume > flat)
  ignore(s.panel(paint))
  s.key(13, false)
  let folded = s.design.source
  if @env.get_env_var("MOONMOLD_STUDIO_EVIDENCE") is Some(dir) {
    @fs.write_bytes_to_file(dir + "/hem.png", paint.canvas.png())
    @fs.write_string_to_file(
      dir + "/hem.mold.json",
      s.journal().stringify(indent=2) + "\n",
    )
  }
  s.focus_step(0)
  s.action(OpenTool(Flange))
  let edit = s.station.unwrap()
  assert_eq(edit.index(4), 179)
  edit.values[4] = "90"
  s.key(13, false)
  s.key(13, false)
  assert_true(s.design.source != folded && s.design.parts.length() == 1)
  s.action(Undo)
  assert_eq(s.design.source, folded)
}

///|
test "preview a frame and reject crossed cuts and a disconnected rib" {
  let s = paired()
  s.action(OpenTool(Member))
  let a = s.station.unwrap()
  a.command(s, 1)
  assert_eq(s.draft.unwrap().parts.length(), 3)
  a.values[0] = "4"
  let blocked = try {
    a.command(s, 1)
    false
  } catch {
    _ => true
  }
  assert_true(blocked && s.draft is None)
  s.action(OpenTool(Plastic))
  let b = s.station.unwrap()
  b.picks.push(support(s.design, 0, "plate/top"))
  b.values[3] = "200"
  let outside = try {
    b.command(s, 1)
    false
  } catch {
    _ => true
  }
  assert_true(outside && s.draft is None)
  b.values[3] = "0"
  b.command(s, 1)
  b.command(s, 2)
  s.focus_step(0)
  s.action(OpenTool(Plastic))
  let edit = s.station.unwrap()
  edit.values[1] = "9"
  edit.command(s, 1)
  assert_true(s.draft.unwrap().parts[0].volume > s.design.parts[0].volume)
}
