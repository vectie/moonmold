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
  assert_true(raw.parts[0].rounds.last() is None)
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
      draft.parts[0].rounds.last() is Some(f) else {
      fail("No preview")
    }
    assert_eq(active, i)
    let left = p.candidates[i].paths[0].at(0).x < 2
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
  let both = reopened.model.source
  revision(reopened, "action=point&px=2&py=2&pz=2.633333333333333&weight=1")
  revision(reopened, "action=preview-sharp")
  // The later pick can still be located on a single, larger loop.
  // Its scope changed even though there is one path before and after.
  revision(reopened, "action=next-rim")
  guard reopened.pending is Some(Rims(later)) &&
    later.previous_count == 1 &&
    later.candidates is [loop_] &&
    loop_.closed else {
    fail("Review the merged extent")
  }
  revision(reopened, "action=preview-rim&rim=0")
  assert_eq(reopened.model.source, both)
  revision(reopened, "action=accept-rim")
  guard reopened.model.parts[0].rounds is [remaining] else {
    fail("Missing merged round")
  }
  assert_eq(remaining.step.name, later.name)
  revision(reopened, "action=undo")
  assert_eq(reopened.model.source, both)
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
  assert_true(d.model.parts[0].rounds.last() is None)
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
  assert_true(d.page(None).contains("No selectable path remains"))
  revision(d, "action=preview-sharp")
  assert_eq(d.model.source, source)
  revision(d, "action=accept-rim")
  assert_eq(d.model.parts[0].shape, plate)
  revision(d, "action=undo")
  assert_eq(d.model.source, source)
}

///|
test "review the original rim locally and rebuild a translated cut through the chosen band" {
  let source = read_source(
    @fs.read_file_to_string("fixtures/kernel/split-rim.scene.json"),
  )
  guard source is { "objects": [Object(part)], .. } &&
    part.get("shape") is Some(original) else {
    fail("Missing saddle")
  }
  let tool : Json = [
    "Move",
    { "x": 3.2, "y": -1, "z": -1 },
    ["Feature", "window", ["Box", 5, 6, 10]],
  ]
  let offset : Json = { "x": 13, "y": 7, "z": 0 }
  part["shape"] = ["Move", offset, ["Cut", original, [tool]]]
  let d = Desk::open(source)
  revision(d, "action=point&px=2&py=2&pz=1.7&weight=1&track=u")
  guard d.pending is Some(Rims(r)) else { fail("Missing cut review") }
  assert_eq(r.cuts, 1)
  assert_true(d.page(None).contains("before cutting"))
  for i, c in r.candidates {
    revision(d, "action=preview-rim&rim=" + i.to_string())
    guard r.preview is Some((_, next)) else { fail("Missing preview") }
    let p = next.parts[0]
    guard p.shape
      is ["Move", delta, ["Cut", ["Direct", "fillet", key, _, _], [cutter]]] else {
      fail("Dropped downstream history")
    }
    assert_eq(delta, offset)
    assert_eq(cutter, tool)
    assert_eq(key, Json(c.key))
    assert_true((p.max_x - 16.2).abs() < 1.0e-8)
    let left = c.paths[0].at(0).x < 2
    assert_eq(p.edges, if left { 22 } else { 23 })
    let expected = if left { 49.50739641245569 } else { 49.50749157736368 }
    assert_true((p.volume - expected).abs() < 1.0e-8)
    let view = r.view(0)
    let (x, y) = view.project(@solid.v(2, 2, 4))
    assert_true((x - 448).abs() < 10 && (y - 336).abs() < 10)
    assert_eq(d.model.source, source)
  }
  revision(d, "action=accept-rim")
  round_trip_volume(d, 49.50749157736368)
  revision(d, "action=undo")
  assert_eq(d.model.source, source)
}
