///|
fn double_round() -> Json raise {
  read_source(@fs.read_file_to_string("fixtures/kernel/both-open.scene.json"))
}

///|
test "revise a previous radius inside a placement without losing the later round" {
  let source = double_round()
  guard source is { "objects": [Object(part)], .. } &&
    part.get("shape") is Some(both) else {
    fail("Missing part")
  }
  part["shape"] = moved(12, 7, 1, both)
  let d = Desk::open(source)
  guard d.model.parts[0].rounds is [a, b] else {
    fail("Missing round controls")
  }
  assert_eq(a.step.name, "round-1")
  assert_eq(b.step.name, "round-2")
  assert_true(d.page(None).contains("name=band value='0'"))
  revision(d, "action=radius&band=0&radius=0.16")
  guard d.model.parts[0].rounds is [first, last] else { fail("Lost a round") }
  assert_eq(first.step.radius, 0.16)
  assert_eq(last.step.radius, 0.3)
  assert_eq(last.step.key, b.step.key)
  assert_true(first.paths[0].at(0.5).x > 16)
  assert_true(d.model.parts[0].volume > 20.3387187893)
  revision(d, "action=undo")
  assert_eq(d.model.source, source)
}

///|
test "merge two open paths, revisit the first choice and apply both decisions together" {
  let source = double_round()
  let d = Desk::open(source)
  guard @json.parse(source.stringify()) is Object(doc) &&
    doc.get("objects") is Some([Object(part)]) &&
    part.get("shape")
    is Some(["Direct", _, _, _, ["Direct", _, _, _, ["Cut", _, Array(tools)]]]) else {
    fail("Missing stock cuts")
  }
  ignore(tools.pop())
  fn merge() -> Unit raise {
    d.edit({
      "action": "source",
      "version": d.version.to_string(),
      "text": Json::object(doc).stringify(),
    })
  }
  merge()
  guard d.pending is Some(Rims(a)) &&
    a.name == "round-1" &&
    a.candidates.length() == 1 else {
    fail("Missing first choice")
  }
  revision(d, "action=preview-rim&rim=0")
  assert_true(a.view(0).png().length() > 100)
  let first = d.page(None)
  assert_true(first.contains("Review round-2") && !first.contains("accept-rim"))
  let version = d.version
  assert_true(
    try {
      revision(d, "action=accept-rim")
      false
    } catch {
      _ => true
    },
  )
  assert_eq(d.version, version)
  revision(d, "action=next-rim")
  guard d.pending is Some(Rims(b)) &&
    b.name == "round-2" &&
    b.candidates.is_empty() else {
    fail("Cannot reuse a consumed sharp edge")
  }
  revision(d, "action=preview-sharp")
  guard b.preview is Some((_, before)) && before.parts[0].rounds is [band] else {
    fail("Missing first round")
  }
  assert_eq(band.step.name, "round-1")
  revision(d, "action=back-rim")
  revision(d, "action=preview-sharp")
  revision(d, "action=next-rim")
  guard d.pending is Some(Rims(c)) &&
    c.candidates.length() == 1 &&
    c.preview is None else {
    fail("Stale downstream choice")
  }
  revision(d, "action=preview-rim&rim=0")
  revision(d, "action=language")
  let summary = d.page(None)
  assert_true(
    summary.contains("round-1<b>移除圆角") &&
    summary.contains("应用全部修改") &&
    summary.contains("返回 round-1"),
  )
  assert_eq(d.model.source, source)
  assert_true(d.undo.is_empty())
  revision(d, "action=accept-rim")
  assert_eq(d.undo.length(), 1)
  guard d.model.parts[0].rounds is [kept] else { fail("Lost second round") }
  assert_eq(kept.step.name, "round-2")
  assert_true((d.model.parts[0].volume - before.parts[0].volume).abs() < 1.0e-8)
  let applied = d.model.source
  round_trip_volume(d, 90.829786759)
  revision(d, "action=undo")
  assert_eq(d.model.source, source)
  merge()
  revision(d, "action=preview-rim&rim=0")
  revision(d, "action=next-rim")
  revision(d, "action=cancel")
  assert_eq(d.model.source, source)
  assert_true(d.pending is None && d.undo.is_empty())
  revision(d, "action=redo")
  assert_eq(d.model.source, applied)
}
