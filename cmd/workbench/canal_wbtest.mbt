///|
test "variable open round survives preview, change to loop, STEP and undo" {
  let source = read_source(
    @fs.read_file_to_string("fixtures/kernel/open-rim.scene.json"),
  )
  let d = Desk::open(source)
  assert_true(d.page(None).contains("Variable radius"))
  revision(d, "action=round&rim=0&radius=0.12&middle=0.25&end=0.16")
  let first = d.model.parts[0].rounds[0].step
  assert_eq(first.profile, Some((0.25, 0.16)))
  let initial = d.model.source
  round_trip_volume(d, d.model.parts[0].volume)
  revision(d, "action=radius&radius=0.12&middle=0.25&end=")
  let applied = d.model.source
  guard @json.parse(applied.stringify()) is Object(doc) &&
    doc.get("objects") is Some([Object(part)]) &&
    part.get("shape") is Some(["Direct", tag, key, op, ["Cut", base, _]]) else {
    fail("Lost radius feature")
  }
  assert_eq(op, (["VaryRadius", 0.12, 0.25, 0.12] : Json))
  part["shape"] = ["Direct", tag, key, op, base]
  d.edit({
    "action": "source",
    "version": d.version.to_string(),
    "text": Json::object(doc).stringify(),
  })
  assert_true(d.page(None).contains("0.12 → 0.25 → 0.12"))
  revision(d, "action=preview-rim&rim=0")
  assert_eq(d.model.source, applied)
  revision(d, "action=accept-rim")
  assert_eq(d.model.parts[0].rounds[0].step.profile, Some((0.25, 0.12)))
  let closed = d.model.source
  assert_true(
    try {
      revision(d, "action=radius&radius=0.12&middle=0.25&end=0.16")
      false
    } catch {
      _ => true
    },
  )
  assert_eq(d.model.source, closed)
  revision(d, "action=radius&radius=0.12&middle=&end=")
  assert_eq(d.model.parts[0].rounds[0].step.profile, None)
  revision(d, "action=undo")
  assert_eq(d.model.source, closed)
  revision(d, "action=undo")
  assert_eq(d.model.source, applied)
  revision(d, "action=undo")
  assert_eq(d.model.source, initial)
}
