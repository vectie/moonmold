///|
test "switch, compare and issue two saved sizes from a single parametric template" {
  let s = bracket_stock()
  let t = s.design.timeline
  s.accept(
    rebuild(
      { ..t, gauges: Some([Mass(t.steps[0].part, 7.85)]), },
      Some(s.design),
    ),
  )
  s.action(Parameters)
  s.action(Param(Add))
  s.action(Param(Link))
  s.action(Param(NewSize))
  s.typed = "Compact"
  s.key(13, false)
  s.action(Param(EditNumber))
  s.typed = "18"
  s.key(13, false)
  s.action(Param(NewSize))
  s.typed = "Tall"
  s.key(13, false)
  s.action(Param(EditName))
  s.typed = "Height"
  s.key(13, false)
  s.action(Param(NextSize))
  assert_eq(s.draft.unwrap().timeline.steps[0].op.numbers()[0], 12.0)
  s.action(Param(NextSize))
  let tall = s.draft.unwrap()
  assert_eq(tall.timeline.steps[0].op.numbers()[0], 18.0)
  assert_true(tall.findings[0].evidence != s.design.findings[0].evidence)
  s.action(Param(Commit))
  let opened = Studio::new(
    @json.parse(s.journal().stringify()),
    900 - LEFT - RIGHT,
    600 - TOP - FOOT,
  )
  let design = opened.design
  assert_eq(design.timeline.family.unwrap().length(), 2)
  opened.action(Parameters)
  opened.action(Param(NextSize))
  let paint = Paint::open(900, 600)
  defer paint.close()
  for zh in [false, true] {
    opened.zh = zh
    let buttons = opened.panel(paint)
    for i, a in buttons {
      assert_true(
        a.x >= 0 && a.y >= 0 && a.x + a.width <= 900 && a.y + a.height <= 600,
      )
      for j in 0..<i {
        let b = buttons[j]
        assert_true(
          a.x + a.width <= b.x ||
          b.x + b.width <= a.x ||
          a.y + a.height <= b.y ||
          b.y + b.height <= a.y,
        )
      }
    }
  }
  opened.action(Param(DropSize))
  opened.key(27, false)
  assert_eq(opened.design.timeline.family.unwrap().length(), 2)
  if @env.get_env_var("MOONMOLD_PARAMETER_EVIDENCE") is Some(dir) {
    let out = fresh_file(dir + "/sizes", ".delivery")
    @fs.write_string_to_file(
      dir + "/sizes.mold.json",
      opened.journal().stringify(indent=2) + "\n",
    )
    opened.family(out)
    assert_true(@fs.path_exists(out + "/family.json"))
    let original = opened.journal()
    assert_true(
      try {
        opened.family(out)
        false
      } catch {
        _ => true
      },
    )
    let invalid = Variant::{
      name: "Too thin",
      settings: None,
      inputs: [{ name: "Height", unit: Millimetres, source: Fixed(-1), }],
    }
    let broken = Studio::{
      ..opened,
      design: {
        ..design,
        timeline: {
          ..design.timeline,
          family: Some([design.timeline.family.unwrap()[0], invalid]),
        },
      },
    }
    let partial = fresh_file(dir + "/rejected", ".delivery")
    assert_true(
      try {
        broken.family(partial)
        false
      } catch {
        _ => true
      },
    )
    assert_false(@fs.path_exists(partial + "/family.json"))
    assert_true(@fs.path_exists(partial + "/size-1/delivery.json"))
    assert_eq(opened.journal(), original)
    for i in 1..<=2 {
      let folder = out + "/size-" + i.to_string()
      for
        file in [
          "model.step", "bom.json", "checks.json", "changes.json", "source.mold.json",
          "sheets/sheet-1.svg", "comparison.json",
        ] {
        assert_true(@fs.path_exists(folder + "/" + file))
      }
      let replay = open_design(folder + "/source.mold.json", 800, 600)
      let height = if i == 1 { 12.0 } else { 18.0 }
      assert_true(
        (replay.design.parts[0].volume - 88 * 56 * height).abs() < 1.0e-6,
      )
      assert_eq(replay.design.timeline.table().values()["Height"], height)
    }
  }
}

///|
test "a size never replaces a derived relation or an incompatible input" {
  let t = Parameters::{
    rows: [{ name: "H", unit: Millimetres, source: Fixed(10), }],
    bindings: [],
  }
  let size = t.capture("A")
  for
    table in [
      t.assign({ name: "H", unit: Degrees, source: Fixed(10), }),
      t.assign({ name: "H", unit: Millimetres, source: Sum("a", "b"), }),
    ] {
    assert_true(
      try {
        ignore(size.apply(table))
        false
      } catch {
        _ => true
      },
    )
  }
  assert_true(
    try {
      check_family([size, size], t)
      false
    } catch {
      _ => true
    },
  )
}
