///|
test "project persists renamed history, cursor, suppression and both undo stacks" {
  let s = example()
  s.action(Inspect(0))
  s.action(Field(-1))
  s.typed = "定位孔"
  s.action(Apply)
  let v = s.design.parts[0].volume
  s.action(History(3))
  assert_eq(s.design.timeline.steps[1].label, "定位孔")
  s.action(History(1))
  assert_eq(s.design.timeline.steps.length(), 3)
  assert_true(!s.design.timeline.steps[2].enabled)
  s.action(History(4))
  s.action(Undo)
  let r = Studio::new(@json.parse(s.journal().stringify()), 800, 600)
  assert_eq(r.design.timeline.cursor, 3)
  assert_eq(r.design.timeline.steps[1].label, "定位孔")
  r.action(Redo)
  assert_eq(r.design.timeline.cursor, 2)
  r.action(Inspect(0))
  r.action(History(4))
  assert_true(r.design.parts[0].volume > v)
  r.action(History(5))
  assert_true((r.design.parts[0].volume - v).abs() < 1.0e-6)
  r.action(Inspect(2))
  r.action(History(6))
  assert_eq(r.design.timeline.steps.length(), 2)
}

///|
test "interruption reopens the accepted project, excluding a failed change" {
  let s = example()
  if @env.get_env_var("MOONMOLD_STUDIO_EVIDENCE") is Some(dir) {
    s.recovery = Some(dir + "/mount.mold.json")
  }
  s.action(Inspect(0))
  s.action(Field(1))
  s.typed = "-24"
  s.submit()
  s.action(Inspect(1))
  s.action(Field(1))
  s.typed = "24"
  s.submit()
  let after = s.journal()
  s.action(Field(0))
  s.typed = "-8"
  let rejected = try {
    s.submit()
    false
  } catch {
    _ => true
  }
  assert_true(rejected)
  assert_eq(s.journal(), after)
  if s.recovery is Some(path) {
    let r = Studio::new(@json.parse(@fs.read_file_to_string(path)), 800, 600)
    assert_eq(r.journal(), after)
    r.action(Undo)
    r.action(Undo)
    assert_eq(r.design.source, example().design.source)
  }
}

///|
test "dependent hole wall edit cannot precede or lose its producer" {
  let s = example()
  let part = s.design.parts[0]
  for i, face in part.body.faces {
    if face.surface is Cylinder(_, _) {
      let pick = Pick::{ part: 0, kind: Face, index: i, }
      let next = s.design.change(pick, Diameter(12))
      let t = next.timeline
      let producer = if t.dependents(0).is_empty() { 1 } else { 0 }
      assert_eq(t.dependents(producer), [2])
      for op in [Change::Reorder(2), Toggle, Remove] {
        let rejected = try {
          ignore(t.change(producer, op).source())
          false
        } catch {
          _ => true
        }
        assert_true(rejected)
      }
      return
    }
  }
  fail("Missing hole")
}

///|
test "only roots affected by a dimension change rebuild" {
  guard plate() is Object(base) && base.get("objects") is Some(Array(items)) else {
    fail("plate")
  }
  items.push({
    "id": "block",
    "material": "steel",
    "rgb": 9222832,
    "presentation_only": false,
    "shape": ["Feature", "base", ["Box", 10, 12, 14]],
  })
  let s = Studio::new(Json::object(base), 800, 600)
  s.action(Inspect(0))
  s.action(Field(0))
  s.typed = "14"
  s.submit()
  let (_, _, a) = s.design.revision.unwrap().part(0)
  let (_, _, b) = s.design.revision.unwrap().part(1)
  assert_true(!a && b)
  let paint = Paint::open(900, 600)
  defer paint.close()
  s.resize(900, 600)
  let list = s.panel(paint)
  assert_true(list.any(b => b.action == History(7)))
  if @env.get_env_var("MOONMOLD_STUDIO_EVIDENCE") is Some(dir) {
    @fs.write_bytes_to_file(dir + "/history.png", paint.canvas.png())
  }
}

///|
test "repair the support from an earlier cursor and replay on the other bore" {
  let s = example()
  let body = s.design.parts[0].body
  let ids : Array[@brep.Reference] = []
  for i, f in body.faces {
    if f.surface is Cylinder(_, _) {
      let key = body.bind("mount", Face, i)
      if !ids.any(k => k.owners == key.owners) {
        ids.push(key)
      }
    }
  }
  guard ids.length() >= 2 else { fail("Missing distinct bores") }
  let a = ids[0]
  let b = ids.last().unwrap()
  let d = rebuild(
    s.design.timeline.add("mount", Direct(a, Diameter(12))),
    Some(s.design),
  )
  s.accept(d)
  s.action(Inspect(2))
  s.action(History(4))
  s.action(History(7))
  let hit = s.design.parts[0].body.locate("mount", b)
  let index = s.focus.unwrap()
  let k = s.design.reference({ part: 0, kind: Face, index: hit, })
  assert_true(k.same_supports(b))
  s.modify(Redefine(Direct(k, Diameter(12))))
  s.action(History(5))
  let fixed = s.design.timeline.steps[index].op.keys()[0]
  assert_true(fixed.same_supports(b) && !fixed.same_supports(a))
  assert_true((s.design.parts[0].volume - d.parts[0].volume).abs() < 1.0e-6)
}

///|
test "reject a dangling producer even when the cursor is rolled back" {
  let s = example()
  let base = s.design.timeline
  let missing = {
    ..base,
    steps: [{ ..base.steps[0], part: "missing", }],
    cursor: 0,
  }
  let rejected = try {
    ignore(missing.source())
    false
  } catch {
    _ => true
  }
  assert_true(rejected)
}
