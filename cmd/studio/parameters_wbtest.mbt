///|
fn parameter_bracket(width : Double) -> Timeline raise {
  let s = bracket_assembly()
  let t = s.design.timeline
  let q = t.sketches()[0]
  let length : @sketch.Rule = {
    kind: Length,
    a: q.plan.entities[0].id,
    b: 0,
    axis: 0,
    value: 88,
  }
  let base = t.sketch(0, q.rule(s.design, length))
  let rows : Array[Parameter] = [
    { name: "P", unit: Millimetres, source: Difference("W", "Margins"), },
    { name: "W", unit: Millimetres, source: Fixed(width), },
    { name: "E", unit: Millimetres, source: Fixed(22), },
    { name: "Pair", unit: Scalar, source: Fixed(2), },
    { name: "Margins", unit: Millimetres, source: Scale("E", "Pair"), },
    { name: "T", unit: Millimetres, source: Fixed(12), },
    { name: "Half", unit: Scalar, source: Fixed(0.5), },
    { name: "Cap", unit: Millimetres, source: Scale("T", "Half"), },
    { name: "Gap", unit: Millimetres, source: Difference("Cap", "Cap"), },
  ]
  let table = Parameters::{ rows, bindings: [], }
    .bind(SketchRule(0, { ..length, value: 0, }), Some("W"))
    .bind(FeatureField(t.steps[3].part, t.steps[3].id, "Row", 1), Some("P"))
    .bind(FeatureField(t.steps[0].part, t.steps[0].id, "OneSide", 0), Some("T"))
    .bind(
      FeatureField(t.steps[4].part, t.steps[4].id, "OneSide", 0),
      Some("Cap"),
    )
    .bind(
      MateGap(t.joints()[0].base.occurrence, t.joints()[0].follower.occurrence),
      Some("Gap"),
    )
  { ..base, parameters: Some(table), }
}

///|
test "typed parameters reach sketch, pattern, second part and mate and survive a journal" {
  let before = rebuild(parameter_bracket(88), None)
  let t = before.timeline
  assert_eq(t.steps[3].op.numbers()[1], 44.0)
  let table = t
    .table()
    .assign({ name: "W", unit: Millimetres, source: Fixed(96), })
    .assign({ name: "Gap", unit: Millimetres, source: Fixed(3), })
    .assign({ name: "T", unit: Millimetres, source: Fixed(14), })
  let d = rebuild({ ..t, parameters: Some(table), }, Some(before))
  let (a, b) = d.parts[0].body.bounds()
  assert_true((b.x - a.x - 96).abs() < 1.0e-6)
  assert_eq(d.timeline.steps[3].op.numbers()[1], 52.0)
  assert_eq(d.timeline.steps[0].op.numbers()[0], 14.0)
  let (lo, hi) = d.parts[1].body.bounds()
  assert_true((lo.z - 27).abs() < 1.0e-6 && (hi.z - 34).abs() < 1.0e-6)
  let source = Json(Journal::{
    schema: BOOK,
    design: d.timeline,
    undo: [t],
    redo: [],
  })
  let opened = Studio::new(@json.parse(source.stringify()), 800, 600)
  assert_eq(opened.design.source, d.source)
  opened.restore(false)
  assert_eq(opened.design.source, before.source)
  opened.restore(true)
  assert_eq(opened.design.source, d.source)
  if @env.get_env_var("MOONMOLD_PARAMETER_EVIDENCE") is Some(dir) {
    @fs.write_string_to_file(
      dir + "/parameters.mold.json",
      Json(Journal::{ schema: BOOK, design: t, undo: [], redo: [], }).stringify(
        indent=2,
      ) +
      "\n",
    )
  }
}

///|
test "cyclic, stale, dimensionally invalid or ambiguous bindings fail before acceptance" {
  let journal : Journal = @json.from_json(
    @json.parse(@fs.read_file_to_string("fixtures/studio/parameters.mold.json")),
  )
  let t = journal.design
  let rows = t.table()
  for
    broken in [
      rows.assign({ name: "W", unit: Millimetres, source: Sum("E", "P"), }),
      rows.assign({ name: "E", unit: Degrees, source: Fixed(22), }),
      rows.assign({ name: "W", unit: Millimetres, source: Sum("missing", "P"), }),
      rows.assign({ name: "W", unit: Millimetres, source: Fixed(1.0 / 0.0), }),
      rows.bind(FeatureField("missing", "id", "Row", 1), Some("W")),
      { ..rows, bindings: rows.bindings + [rows.bindings[0]], },
    ] {
    let rejected = try {
      ignore(rebuild({ ..t, parameters: Some(broken), }, None))
      false
    } catch {
      _ => true
    }
    assert_true(rejected)
  }
  let d = rebuild(t, None)
  let rejected = try {
    ignore(
      rebuild(
        d.timeline.change(3, Redefine(d.timeline.steps[3].op.replace(1, 46))),
        Some(d),
      ),
    )
    false
  } catch {
    _ => true
  }
  assert_true(rejected)
}

///|
test "studio parameter editor stages, invalidates, renames, unlinks, cancels and commits" {
  let s = Studio::new(plate(), 900 - LEFT - RIGHT, 600 - TOP - FOOT)
  let paint = Paint::open(900, 600)
  defer paint.close()
  assert_true(s.panel(paint).any(b => b.action == Parameters))
  s.action(Parameters)
  s.action(Param(Add))
  s.action(Param(EditName))
  s.typed = "孔径"
  s.key(13, false)
  s.action(Param(Link))
  s.action(Param(EditNumber))
  s.typed = "13"
  s.action(Param(Set))
  s.action(Param(Preview))
  assert_eq(s.draft.unwrap().timeline.steps[0].op.numbers()[0], 13.0)
  assert_eq(s.design.timeline.steps[0].op.numbers()[0], 16.0)
  for lang in [false, true] {
    s.zh = lang
    s.action(Param(Preview))
    let buttons = s.panel(paint)
    assert_true(buttons.any(b => b.action == Param(Commit)))
    if @env.get_env_var("MOONMOLD_PARAMETER_EVIDENCE") is Some(dir) {
      @fs.write_bytes_to_file(
        dir + (if lang { "/zh.png" } else { "/en.png" }),
        paint.canvas.png(),
      )
    }
  }
  s.action(Param(Link))
  assert_true(s.draft is None && s.editor.unwrap().table.bindings.is_empty())
  s.key(27, false)
  assert_true(s.editor is None && s.undo.is_empty())
  s.action(Parameters)
  s.action(Param(Add))
  s.action(Param(Link))
  s.action(Param(Preview))
  s.key(13, false)
  assert_true(
    s.editor is None && s.design.timeline.table().bindings.length() == 1,
  )
  s.restore(false)
  assert_true(s.design.timeline.parameters is None)
}
