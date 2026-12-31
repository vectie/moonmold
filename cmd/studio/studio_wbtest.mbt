///|
fn example() -> Studio raise {
  let s = Studio::new(plate(), 800, 600)
  s.action(View(1))
  s
}

///|
test "native plate through bores stay empty, edges and vertices own exact references" {
  let s = example()
  let f = s.frame()
  let camera = s.camera.basis()
  let bore = camera.project(v(18, 28, 12))
  assert_true(f.pick(s.design, bore.x.to_int(), bore.y.to_int(), None) is None)
  let p = camera.project(v(44, 28, 12))
  guard f.pick(s.design, p.x.to_int(), p.y.to_int(), None) is Some(top) else {
    fail("top")
  }
  assert_true(top.kind is Face)
  assert_true(s.design.reference(top).owners.contains(["plate/top"]))
  for (q, k) in [(v(44, 0, 12), @brep.Kind::Edge), (v(0, 0, 12), Vertex)] {
    let z = camera.project(q)
    guard f.pick(s.design, z.x.to_int(), z.y.to_int(), None) is Some(hit) else {
      fail("rim")
    }
    assert_true(hit.kind == k)
    assert_true(s.design.reference(hit).owners.contains(["plate/top"]))
  }
}

///|
test "snap, cancel, numeric commit, reopen, undo and redo" {
  let s = example()
  let before = s.design.source
  s.begin(400, 300, 1)
  ignore(s.motion(400, 279))
  s.gesture = Idle
  guard s.draft is Some(proposed) else { fail("Missing preview " + s.notice) }
  assert_true(proposed.parts[0].volume > s.design.parts[0].volume)
  assert_eq(s.design.source, before)
  s.action(Cancel)
  assert_true(s.draft is None)
  s.key(51, false)
  s.key(13, false)
  let after = s.design.source
  assert_true(after != before)
  let reopened = compile(@json.parse(after.stringify()), None)
  assert_eq(reopened.revision.unwrap().step, s.design.revision.unwrap().step)
  let area = 88.0 * 56 - 128 * @math.PI
  assert_true((reopened.parts[0].volume - 15 * area).abs() < 0.00001)
  s.action(Undo)
  assert_eq(s.design.source, before)
  s.action(Redo)
  assert_eq(s.design.source, after)
}

///|
test "failed direct edit keeps the source and rejects stale previews" {
  let s = example()
  let before = s.design.source
  s.begin(400, 300, 1)
  s.preview("3")
  assert_true(s.draft is Some(_))
  s.preview("-50")
  assert_true(s.problem && s.draft is None)
  s.action(Apply)
  assert_eq(s.design.source, before)
  assert_true(s.undo.is_empty())
}

///|
test "both treatments on the same selected rim have independent exact volumes" {
  let s = example()
  s.action(Make(0))
  s.action(View(1))
  let q = s.camera.basis().project(v(40, 0, 12))
  s.begin(q.x.to_int(), q.y.to_int(), 1)
  guard s.selected is Some({ kind: Edge, .. }) else { fail("Expected an edge") }
  for (t, loss) in [(Round, 80.0 * (4 - @math.PI)), (Bevel, 160.0)] {
    s.action(Use(t))
    s.preview("2")
    guard s.draft is Some(d) else { fail(s.notice) }
    let expected = 80.0 * 48 * 12 - loss
    assert_true((d.parts[0].volume - expected).abs() < 1.0e-6)
    s.action(Cancel)
  }
}

///|
test "zoom anchor, orbit, pan, resize and input filters" {
  let s = example()
  let world = v(33, 21, 12)
  let a = s.camera.basis().project(world)
  s.camera = s.camera.zoom(a.x, a.y, 3)
  let b = s.camera.basis().project(world)
  assert_true((a.x - b.x).abs() + (a.y - b.y).abs() < 1.0e-8)
  s.begin(0, 0, 3)
  ignore(s.motion(20, -18))
  assert_true(s.camera.yaw.abs() > 0.1)
  let x = s.camera.x
  s.begin(0, 0, 2)
  ignore(s.motion(20, -18))
  assert_eq(s.camera.x, x + 20)
  s.resize(900, 600)
  s.action(View(1))
  s.action(Filter(Some(Vertex)))
  s.begin(233, 235, 1)
  assert_true(s.selected is None)
  s.action(Filter(Some(Face)))
  s.begin(233, 235, 1)
  assert_true(s.selected is Some({ kind: Face, .. }))
  s.action(Snap)
  s.action(Step(1))
  assert_eq(s.typed, "0.1")
}

///|
test "native host events select the current front face and rebuild in Chinese" {
  let s = example()
  s.resize(900, 600)
  s.action(View(1))
  s.action(Language)
  let paint = Paint::open(900, 600)
  defer paint.close()
  let buttons = s.panel(paint)
  let e : FixedArray[Int32] = FixedArray::make(32, 0)
  e[0] = 0x401
  e[6] = 1
  e[7] = Float::from_int(LEFT + 233).reinterpret_as_int()
  e[8] = Float::from_int(TOP + 235).reinterpret_as_int()
  ignore(s.event(e, buttons))
  e[0] = 0x402
  ignore(s.event(e, buttons))
  e[0] = 0x300
  e[7] = 51
  ignore(s.event(e, buttons))
  assert_true(s.draft is Some(_))
  let draft = s.panel(paint)
  assert_true(draft.any(b => b.action == Apply))
  if @env.get_env_var("MOONMOLD_STUDIO_EVIDENCE") is Some(dir) {
    @fs.write_bytes_to_file(dir + "/preview-zh.png", paint.canvas.png())
  }
}

///|
test "create a cylinder, change diameter and apply a centered through hole" {
  let s = example()
  s.action(Make(1))
  s.action(View(2))
  s.begin(400, 300, 1)
  s.preview("40")
  guard s.draft is Some(_) else { fail(s.notice) }
  s.action(Apply)
  assert_true((s.design.parts[0].volume - 12800 * @math.PI).abs() < 1.0e-6)
  s.action(View(1))
  s.begin(400, 300, 1)
  s.action(Use(Bore))
  s.preview("8")
  guard s.draft is Some(d) else { fail(s.notice) }
  assert_true((d.parts[0].volume - 12288 * @math.PI).abs() < 1.0e-6)
}
