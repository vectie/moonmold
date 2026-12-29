///|
test "start on an open intersection, change the radius and review the returning loop" {
  let source = read_source(
    @fs.read_file_to_string("fixtures/kernel/open-rim.scene.json"),
  )
  let d = Desk::open(source)
  let page = d.page(None)
  assert_true(
    page.contains("Open intersections") &&
    page.contains("Round to end faces") &&
    !page.contains("Round loop"),
  )
  revision(d, "action=language")
  assert_true(d.page(None).contains("倒圆至端面"))
  revision(d, "action=round&rim=0&radius=0.3")
  let applied = d.model.source
  guard d.model.parts[0].rounds.last() is Some(f) && f.paths is [line] else {
    fail("Expected one rounded chain")
  }
  for t in [0.0, 1] {
    assert_true((line.at(t).x - 5.25).abs() < 1.0e-7)
  }
  assert_true(d.model.parts[0].rims.is_empty())
  round_trip_volume(d, 90.829786759)
  let version = d.version
  assert_true(
    try {
      revision(d, "action=radius&radius=100")
      false
    } catch {
      _ => true
    },
  )
  assert_eq(d.version, version)
  assert_eq(d.model.source, applied)
  revision(d, "action=radius&radius=0.01")
  assert_true((d.model.parts[0].volume - 90.829842508).abs() < 1.0e-7)
  revision(d, "action=sharp")
  assert_eq(d.model.source, source)
  revision(d, "action=undo")
  revision(d, "action=undo")
  assert_eq(d.model.source, applied)
  // The witness may still be on the surviving half. Changing a chain
  // into a complete loop needs a separate choice even at equal count.
  guard @json.parse(applied.stringify()) is Object(doc) &&
    doc.get("objects") is Some([Object(part)]) &&
    part.get("shape") is Some(["Direct", tag, key, op, ["Cut", base, _]]) else {
    fail("Missing cutter")
  }
  part["shape"] = ["Direct", tag, key, op, base]
  d.edit({
    "action": "source",
    "version": d.version.to_string(),
    "text": Json::object(doc).stringify(),
  })
  guard d.pending is Some(Rims(r)) && r.candidates is [replacement] else {
    fail("Expected replacement loop")
  }
  assert_true(!r.was_closed && replacement.closed)
  revision(d, "action=preview-rim&rim=0")
  assert_eq(d.model.source, applied)
  revision(d, "action=accept-rim")
  assert_true(d.model.parts[0].volume > 273)
  revision(d, "action=undo")
  assert_eq(d.model.source, applied)
}

///|
test "a second cutter divides the selected open chain into named fragments" {
  let source = read_source(
    @fs.read_file_to_string("fixtures/kernel/open-rim.scene.json"),
  )
  let d = Desk::open(source)
  revision(d, "action=round&rim=0&radius=0.3")
  let applied = d.model.source
  guard @json.parse(applied.stringify()) is Object(doc) &&
    doc.get("objects") is Some([Object(part)]) &&
    part.get("shape") is Some(["Direct", _, _, _, ["Cut", _, Array(tools)]]) else {
    fail("Missing cut")
  }
  tools.push([
    "Move",
    { "x": -4.25, "y": -1, "z": -1 },
    ["Feature", "cut-west", ["Box", 9, 12, 10]],
  ])
  d.edit({
    "action": "source",
    "version": d.version.to_string(),
    "text": Json::object(doc).stringify(),
  })
  guard d.pending is Some(Rims(r)) && r.candidates.length() == 2 else {
    fail("Lost the two fragments")
  }
  assert_true(d.page(None).contains("1 → 2"))
  let sides = []
  for i, choice in r.candidates {
    assert_false(choice.closed)
    revision(d, "action=preview-rim&rim=" + i.to_string())
    guard r.preview is Some((_, preview)) &&
      preview.parts[0].rounds.last() is Some(band) &&
      band.paths is [line] else {
      fail("Missing rounded interval")
    }
    let south = choice.key.witness.unwrap().point.y < 4
    sides.push(south)
    assert_eq(line.at(0.5).y < 4, south)
    assert_true((line.at(0).x - line.at(1).x).abs() > 0.49)
    assert_eq(preview.parts[0].rims.length(), 1)
    assert_true((preview.parts[0].volume - 20.338726523).abs() < 1.0e-8)
    assert_eq(d.model.source, applied)
  }
  assert_true(sides[0] != sides[1])
  revision(d, "action=accept-rim")
  let repaired = Desk::open(read_source(d.model.source.stringify()))
  assert_eq(repaired.model.parts[0].rims.length(), 1)
  revision(d, "action=undo")
  assert_eq(d.model.source, applied)
}

///|
test "twelve rim labels sharing a projected endpoint remain distinguishable" {
  for step in [40.0, 88] {
    for (x, y) in [(48.0, 624.0), (716, 395), (848, 48)] {
      let labels = RimLabels::{ centers: [], pitch: step, }
      assert_eq(labels.place(x, y), (x, y))
      for i in 1..<12 {
        let p = labels.place(x, y)
        assert_true(p.0 >= 48 && p.0 <= 848 && p.1 >= 48 && p.1 <= 624)
        for j in 0..<i {
          let q = labels.centers[j]
          assert_true((p.0 - q.0).abs() >= step || (p.1 - q.1).abs() >= step)
        }
      }
    }
  }
}
