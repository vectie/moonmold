///|
test "review an end margin in both languages, apply once and cancel a dropped request" {
  let s = open_design(
    "fixtures/studio/mounting-rails.mold.json",
    900 - LEFT - RIGHT,
    600 - TOP - FOOT,
  )
  let original = s.journal()
  let canvas = Paint::open(900, 600)
  defer canvas.close()
  assert_true(s.panel(canvas).any(b => b.action == ReviewAction(0)))
  s.action(ReviewAction(0))
  assert_true(s.overlay() is Some({ strokes: [_], .. }))
  for _ in 0..<4 {
    s.action(ReviewAction(4))
  }
  for zh in [false, true] {
    s.zh = zh
    if zh {
      s.action(Cancel)
      s.action(ReviewAction(0))
      for _ in 0..<4 {
        s.action(ReviewAction(4))
      }
    }
    s.action(ReviewAction(6))
    assert_true(s.draft is Some(_))
    let controls = s.panel(canvas)
    assert_true(controls.any(b => b.action == Apply))
    for a in controls {
      assert_true(
        a.x >= 0 && a.x + a.width <= 900 && a.y >= 0 && a.y + a.height <= 600,
      )
    }
    if @env.get_env_var("MOONMOLD_REVIEW_EVIDENCE") is Some(dir) {
      @fs.write_bytes_to_file(
        dir + (if zh { "/review-zh.png" } else { "/review.png" }),
        canvas.canvas.png(),
      )
    }
  }
  s.key(13, false)
  assert_true(s.review is None && s.undo.length() == 1)
  s.action(Undo)
  assert_eq(s.design.source, Studio::new(original, 800, 600).design.source)
  let prior = s.journal()
  s.drop_step("fixtures/studio/rails.configuration.json")
  assert_true(s.show().effects().length() == 2)
  s.key(27, false)
  assert_true(s.journal() == prior && s.draft is None && s.review is None)
  s.action(ReviewAction(0))
  s.action(ReviewAction(7))
  assert_true(s.show().timeline.book is Some(_))
  s.action(Cancel)
  s.action(Parameters)
  s.action(Param(PickRow(1)))
  s.action(Param(Explore))
  let scan = s.editor.unwrap().scan.unwrap()
  scan.advance()
  ignore(s.panel(canvas))
  assert_true(scan.pass[0] == 21)
  s.action(Param(Explore))
  assert_true(s.editor.unwrap().scan is None)
}

///|
test "load a page across the previous 128 limit and follow a shared edit" {
  let t = Timeline::read(stock(["Feature", "plate", ["Box", 10, 8, 4]], "tile"))
  let group = Module::{
    id: 1,
    parent: 0,
    pose: @solid.translation(v(0, 20, 0)),
  }
  let copies = Array::makei(257, i => Instance::{
    slot: "copy-" + i.to_string(),
    group: 1,
    source: Shared("tile"),
    pose: @solid.translation(v(12 * i.to_double(), 0, 0)),
  })
  let layout = { ..t, instances: Some(copies), modules: Some([group]), }
  let idx = layout.index_layout(None)
  let cache : LayoutCache = @json.from_json(
    @json.parse(Json(idx.cache()).stringify()),
  )
  let (page, n) = cache.page(v(-2, 0, 0), v(4000, 40, 12), 2)
  assert_eq(n, 258)
  assert_eq(scene_objects(page).length(), 2)
  let shifted = layout.layout_edit(Shift(copies[256].name(), v(-3, 0, 0)))
  let next = shifted.index_layout(Some(idx))
  assert_eq(next.reused, 257)
  assert_eq(next.candidates().length(), 1)
  let base = compile(t.base, None)
  let key = base.reference(support(base, 0, "plate/top"))
  let changed = shifted.layout_edit(EditDefinition(Modify(key, Offset(2))))
  let all = changed.index_layout(Some(next))
  assert_eq(all.compiled, 1)
  assert_eq(all.entries[copies[256].name()].high.z, 6.0)
  assert_eq(all.entries[copies[0].name()].high.z, 6.0)
}

///|
test "solve indexed mate endpoints across pages and compare the placed geometry" {
  let s = paired()
  ignore(couple(s))
  let idx = s.design.timeline.index_layout(None)
  let (lo, hi) = idx.world("puck").bounds()
  let (a, b) = s.design.body("puck").bounds()
  assert_true(lo.sub(a).length() < 1.0e-7 && hi.sub(b).length() < 1.0e-7)
  let next = s.design.timeline.layout_edit(Drive(0, 0, 2))
  let moved = next.index_layout(Some(idx))
  assert_eq(moved.compiled, 0)
  assert_true((moved.world("puck").bounds().0.z - 14).abs() < 1.0e-7)
  assert_true(moved.pair_report("puck", "base") is { "result": _, .. })
}

///|
test "four independent modelling experiments with STEP round trips" {
  let invalid = { ..generate_case(0), width: -1, }
  assert_eq(invalid.trial(0, true).0, "rejected")
  for i in 0..<4 {
    let c = generate_case(i)
    let (status, reason) = c.trial(i, true)
    if status != "agree" {
      fail(reason)
    }
  }
}
