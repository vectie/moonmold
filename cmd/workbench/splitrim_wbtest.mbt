///|
test "preview both successors, cancel or apply once, reopen the chosen side and undo" {
  let source = read_source(
    @fs.read_file_to_string("fixtures/kernel/split-rim.scene.json"),
  )
  let d = Desk::open(source)
  let modify = "action=point&px=2&py=2&pz=1.7&weight=1&track=u"
  revision(d, modify)
  guard d.pending is Some(Rims(r)) else { fail("Expected a rim review") }
  assert_eq(r.candidates.length(), 2)
  let page = d.page(None)
  assert_true(
    page.contains("1 → 2") &&
    page.contains("Original path") &&
    !page.contains("accept-rim"),
  )
  assert_true(r.view(0).png().length() > 100)
  let version = d.version
  for bad in ["action=accept-rim", "action=preview-rim&rim=2", "action=undo"] {
    assert_true(
      try {
        revision(d, bad)
        false
      } catch {
        _ => true
      },
    )
    assert_eq(d.version, version)
  }
  revision(d, "action=preview-sharp")
  guard r.preview is Some((-1, raw)) else { fail("No sharp preview") }
  assert_true(raw.parts[0].rolling is None)
  revision(d, "action=cancel")
  assert_eq(d.model.source, source)
  assert_true(d.pending is None && d.undo.is_empty())
  revision(d, modify)
  revision(d, "action=language")
  assert_true(d.page(None).contains("原路径"))
  guard d.pending is Some(Rims(p)) else { fail("Missing revision") }
  for i in 0..<2 {
    revision(d, "action=preview-rim&rim=" + i.to_string())
    guard p.preview is Some((active, draft)) &&
      draft.parts[0].rolling is Some(f) else {
      fail("No preview")
    }
    assert_eq(active, i)
    let left = p.candidates[i].1[0].at(0).x < 2
    assert_true(f.paths.all(path => (path.at(0.5).x < 2) == left))
    assert_eq(d.model.source, source)
    assert_true(d.undo.is_empty())
  }
  let confirmed = p.preview.unwrap().1.source
  revision(d, "action=accept-rim")
  assert_eq(d.undo.length(), 1)
  assert_eq(d.model.source, confirmed)
  let reopened = Desk::open(read_source(confirmed.stringify()))
  assert_eq(reopened.model.parts[0].rims.length(), 1)
  let sibling = reopened.page(None)
  assert_true(sibling.contains("Path 1") && sibling.contains("X 1.074"))
  revision(reopened, "action=round&rim=0&radius=0.08")
  assert_eq(reopened.model.parts[0].rims.length(), 0)
  round_trip_volume(reopened, 61.42559178252315)
  revision(reopened, "action=sharp")
  assert_eq(reopened.model.source, confirmed)
  revision(d, "action=undo")
  assert_eq(d.model.source, source)
  revision(d, "action=redo")
  assert_eq(d.model.source, confirmed)
  revision(d, "action=point&px=2&py=2&pz=2.633333333333333&weight=1")
  assert_true(d.pending is Some(Rims(_)))
  assert_true(d.page(None).contains("2 → 1"))
  revision(d, "action=preview-sharp")
  revision(d, "action=accept-rim")
  assert_true(d.model.parts[0].rolling is None)
  assert_eq(d.model.parts[0].rims.length(), 1)
}

///|
test "a missing support offers removal without inventing another path" {
  let source = read_source(
    @fs.read_file_to_string("fixtures/kernel/split-rim.scene.json"),
  )
  let d = Desk::open(source)
  guard @json.parse(source.stringify()) is Object(doc) &&
    doc.get("objects") is Some([Object(part)]) &&
    part.get("shape") is Some(["Direct", tag, key, op, ["Common", _, plate]]) else {
    fail("Missing stock")
  }
  part["shape"] = ["Direct", tag, key, op, plate]
  d.edit({
    "version": "0",
    "action": "source",
    "text": Json::object(doc).stringify(),
  })
  guard d.pending is Some(Rims(r)) else { fail("Missing review") }
  assert_true(r.candidates.is_empty())
  assert_true(d.page(None).contains("No closed path remains"))
  revision(d, "action=preview-sharp")
  assert_eq(d.model.source, source)
  revision(d, "action=accept-rim")
  assert_eq(d.model.parts[0].shape, plate)
  revision(d, "action=undo")
  assert_eq(d.model.source, source)
}
