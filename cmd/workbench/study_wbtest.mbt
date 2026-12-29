///|
test "independent open sheets keep choices through edits, undo and document reload" {
  let d = Desk::open(sample())
  let saved = d.model.source
  revision(d, "action=demo-pair")
  guard d.study is Some(s) else { fail("No sheet document") }
  let fixture = read_source(
    @fs.read_file_to_string("fixtures/kernel/crossing.sheet-pair.json"),
  )
  assert_eq(Json(s.source), fixture)
  revision(d, "action=keep&sheet=a&index=0")
  revision(d, "action=keep&sheet=b&index=1")
  let first = s.source
  let area = s.division.first[0].area_mm2
  revision(d, "action=offset&sheet=b&dx=0.5&dy=0&dz=0")
  assert_true((area - s.division.first[0].area_mm2).abs() > 1)
  revision(d, "action=adjust&net=0&sheet=a&u=2&v=2&dx=0&dy=0&dz=0.4")
  assert_true(first.first != s.source.first && first.second != s.source.second)
  assert_true(
    first.keep_first == s.source.keep_first &&
    first.keep_second == s.source.keep_second,
  )
  let both = Json(s.source)
  let copy = Desk::open(read_source(both.stringify()))
  guard copy.study is Some(reopened) else { fail("Lost pair") }
  for second in [false, true] {
    guard reopened.selection(second).recipes is [piece] else {
      fail("Lost selection")
    }
    assert_true(piece.face().area_mm2 > 0)
  }
  revision(d, "action=undo")
  assert_true(s.source.first == first.first)
  revision(d, "action=redo")
  assert_eq(Json(s.source), both)
  let version = d.version
  for
    bad in [
      "offset&sheet=b&dx=100&dy=0&dz=0", "keep&sheet=a&index=-1", "adjust&sheet=b&net=0&u=0&v=1&dx=0&dy=0&dz=1",
    ] {
    assert_true(
      try {
        revision(d, "action=" + bad)
        false
      } catch {
        _ => true
      },
    )
    assert_eq(Json(s.source), both)
    assert_eq(d.version, version)
  }
  let page = copy.page(None)
  assert_true(page.contains("/a.sheet.json") && page.contains("/b.sheet.json"))
  assert_false(page.contains("<script"))
  revision(d, "action=language")
  assert_true(d.page(None).contains("公共交线"))
  revision(d, "action=close")
  assert_eq(d.model.source, saved)
  assert_true(d.undo.is_empty())
  revision(copy, "action=solid&sheet=a&distance=0.25&tol=0.001")
  assert_true(copy.study is None)
  assert_true(
    copy.model.parts[0].shape
    is ["Freeform", ["SheetSkin", ["Divide", _, _, false, _], _, _]],
  )
  round_trip_volume(copy, copy.model.parts[0].volume)
}

///|
test "existing net inputs retain world placement and a missing key requires explicit reselection" {
  let pair = crossing_example()
  guard pair.first is Net(a) && pair.second is Net(b) else {
    fail("Missing supports")
  }
  let doc = scene_of(
    [
      part("panel", "alloy", 12, [
        "Feature",
        "roof",
        ["SplinePad", Json(a.placed(@solid.translation(@solid.v(10, 10, 5))))],
      ]),
      part(
        "wall",
        "alloy",
        35,
        moved(10, 10, 5, ["Freeform", ["NormalSkin", Json(b), 0.25, 0.001]]),
      ),
    ],
    analytic=true,
  )
  let d = Desk::open(doc)
  assert_true(d.page(None).contains("value='divide'"))
  revision(d, "action=divide&first=0&second=1")
  guard d.study is Some(s) else { fail("No study") }
  assert_true(s.division.seams.all(e => e.edge.at(0.5).x >= 11.0 - 1.0e-7))
  revision(d, "action=keep&sheet=a&index=0")
  let draft = { ..s.source, first: Swap(s.source.first), }
  s.apply(draft)
  assert_true(s.first.recipes.is_empty())
  assert_true(d.page(None).contains("Pick again"))
  assert_true(
    try {
      revision(d, "action=solid&sheet=a&distance=0.1&tol=0.01")
      false
    } catch {
      _ => true
    },
  )
  revision(d, "action=keep&sheet=a&index=1")
  assert_true(s.first.recipes is [_])
}

///|
test "toggle, combine, clear and thicken strips into independent editable parts" {
  let value = read_source(
    @fs.read_file_to_string("fixtures/kernel/strips.sheet-pair.json"),
  )
  let d = Desk::open(value)
  guard d.study is Some(s) else { fail("No strip study") }
  fn toggle(index : Int32) -> Unit raise {
    revision(d, "action=toggle&sheet=a&index=\{index}")
  }
  let cells = s.division.first
  guard cells.search_by(p => p.label_uv.x < 0.3) is Some(left) &&
    cells.search_by(p => p.label_uv.x > 0.7) is Some(right) else {
    fail("Missing outer regions")
  }
  let middle = 3 - left - right
  toggle(left)
  toggle(right)
  assert_true(d.page(None).contains("/a.sheets.json"))
  assert_eq(s.first.recipes.length(), 2)
  assert_true((s.first.area_mm2 - 240).abs() < 1.0e-6)
  let copy = Desk::open(s.source.sheet_set(false))
  revision(d, "action=all&sheet=b")
  assert_eq(s.second.recipes.length(), 1)
  revision(d, "action=clear&sheet=a")
  assert_true(s.first.recipes.is_empty() && s.second.recipes.length() == 1)
  revision(d, "action=undo")
  toggle(right)
  toggle(middle)
  assert_eq(s.first.recipes.length(), 1)
  assert_true((s.first.area_mm2 - 280).abs() < 1.0e-6)
  revision(d, "action=offset&sheet=b&dx=1&dy=0&dz=0")
  assert_true((s.first.area_mm2 - 300).abs() < 1.0e-6)
  revision(d, "action=undo")
  let solid = "action=solid&sheet=a&distance=0.25&tol=0.001"
  revision(d, solid)
  assert_eq(d.model.parts.length(), 1)
  assert_eq(editors(d.model.parts[0].shape).length(), 2)
  round_trip_volume(d, 70)
  revision(copy, solid)
  let reopened = compile_model(
    read_source(@scene.step_text(copy.model.source.stringify())),
  )
  for m in [copy.model, reopened] {
    assert_eq(m.parts.length(), 2)
    for item in m.parts {
      assert_true((item.volume - 30).abs() < 1.0e-6)
    }
  }
}

///|
test "saving a second region upgrades v1 without mutating undo history" {
  let d = Desk::open(sample())
  revision(d, "action=demo-pair")
  guard d.study is Some(s) else { fail("Missing pair") }
  revision(d, "action=toggle&sheet=a&index=0")
  let old = Json(s.source)
  assert_true(old is { "schema": "moonmold.sheet-pair.v1", .. })
  revision(d, "action=toggle&sheet=a&index=1")
  assert_true(
    Json(s.source)
    is { "schema": "moonmold.sheet-pair.v2", "keep_first": [_, _], .. },
  )
  revision(d, "action=undo")
  assert_eq(Json(s.source), old)
}

///|
test "periodic cuts reopen with the same region, projection and solid volume" {
  for name in ["sector", "sleeve"] {
    let doc = read_source(
      @fs.read_file_to_string("fixtures/kernel/" + name + ".sheet-pair.json"),
    )
    let d = Desk::open(doc)
    guard d.study is Some(s) else { fail("Missing periodic study") }
    let html = d.page(None)
    assert_true(
      html.contains("Edges wrap") &&
      html.contains("fill-rule='nonzero'") &&
      !html.contains("View unavailable"),
    )
    // Looking straight down an open cylinder cannot produce filled discs.
    let support = s.division.support(false)
    for piece in s.division.first {
      let cover = wrapped_projection(
        piece,
        p => {
          let q = support.at(p.x - p.x.floor(), p.y).point
          (q.x, q.y)
        },
        1,
      )
      assert_eq(cover, "")
    }
    guard s.division.first.search_by(p => p.area_mm2 < 250) is Some(k) else {
      fail("Missing smaller region")
    }
    revision(d, "action=toggle&sheet=a&index=" + k.to_string())
    let area = s.first.area_mm2
    if name == "sleeve" {
      revision(d, "action=offset&sheet=b&dx=0&dy=0&dz=1")
      assert_true((s.first.area_mm2 - area - 62.8318530718).abs() < 1.0e-5)
    } else {
      revision(d, "action=offset&sheet=b&dx=0&dy=-4&dz=0")
      assert_true((s.first.area_mm2 + area - 502.654824574).abs() < 1.0e-5)
    }
    revision(d, "action=undo")
    let copy = Desk::open(Json(s.source))
    revision(copy, "action=solid&sheet=a&distance=1&tol=0.001")
    let volume = copy.model.parts[0].volume
    assert_true((volume - area * 1.05).abs() < 0.05)
    round_trip_volume(copy, volume)
  }
}

///|
test "cut an active band again, reopen the chain and undo without losing either prior selection" {
  let value = read_source(
    @fs.read_file_to_string("fixtures/kernel/perforated.sheet-pair.json"),
  )
  let d = Desk::open(value)
  guard d.study is Some(s) else { fail("Missing perforated sleeve") }
  guard s.division.first.search_by(p => p.loops.length() == 3) is Some(k) else {
    fail("Missing lower piece")
  }
  revision(d, "action=toggle&sheet=a&index=" + k.to_string())
  revision(d, "action=toggle&sheet=b&index=0")
  let before = Json(s.source)
  assert_true(d.page(None).contains("Cut again"))
  let version = d.version
  for bad in ["0", "100", "0&cutter=%7B%7D"] {
    assert_true(
      try {
        revision(d, "action=recut&sheet=a&dx=0&dy=0&dz=" + bad)
        false
      } catch {
        _ => true
      },
    )
    assert_eq(Json(s.source), before)
    assert_eq(d.version, version)
  }
  revision(d, "action=recut&sheet=a&dx=0&dy=0&dz=-4")
  assert_true(s.first.recipes.is_empty() && s.second.recipes.is_empty())
  assert_true(s.source.first is Divide(_, _, false, _))
  assert_true(s.division.first.all(p => p.loops.length() == 2))
  let after = Json(s.source)
  revision(d, "action=undo")
  assert_eq(Json(s.source), before)
  revision(d, "action=redo")
  assert_eq(Json(s.source), after)
  guard s.division.first.search_by(p => p.loops.any(w => w.name == "window"))
    is Some(j) else {
    fail("Missing middle band")
  }
  revision(d, "action=toggle&sheet=a&index=" + j.to_string())
  assert_true((s.first.area_mm2 - 248.52043262244817).abs() < 1.0e-6)
  let copy = Desk::open(Json(s.source))
  revision(copy, "action=solid&sheet=a&distance=1&tol=0.001")
  let volume = copy.model.parts[0].volume
  assert_true((volume - 248.52043262244817 * 1.05).abs() < 0.05)
  round_trip_volume(copy, volume)
  revision(d, "action=offset&sheet=b&dx=0&dy=0&dz=0.25")
  assert_true((s.first.area_mm2 - 232.8124693544992).abs() < 1.0e-6)
}

///|
test "place a named UV opening on the seam, reject an overlapping one and restore the original area" {
  let source = read_source(
    @fs.read_file_to_string("fixtures/kernel/sleeve.sheet-pair.json"),
  )
  let d = Desk::open(source)
  guard d.study is Some(s) else { fail("Expected the sleeve") }
  let form = "action=opening&sheet=a&u=0&v=0.25&width=0.06&height=0.1&label="
  revision(d, form + "window")
  let saved = Json(s.source)
  assert_true(d.page(None).contains("Fill window"))
  let hole = 2.80697966473528
  guard s.division.first.filter(p => p.loops.length() == 2) is [cut] else {
    fail("Missing perforation")
  }
  assert_true((cut.area_mm2 - 188.49555921538757 + hole).abs() < 1.0e-6)
  let version = d.version
  for name in ["other", "window", "illegal%2Fkey"] {
    assert_true(
      try {
        revision(d, form + name)
        false
      } catch {
        _ => true
      },
    )
    assert_eq(Json(s.source), saved)
    assert_eq(d.version, version)
  }
  revision(d, "action=restore-hole&sheet=a&hole=0")
  assert_true(s.division.openings(false).is_empty())
  assert_true(
    s.division.first.any(p => (p.area_mm2 - 188.49555921538757).abs() < 1.0e-6),
  )
  revision(d, "action=undo")
  assert_eq(Json(s.source), saved)
  let copy = Desk::open(saved)
  assert_true(copy.page(None).contains("Fill window"))
  revision(copy, "action=restore-hole&sheet=a&hole=0")
  revision(copy, form + "opening-1")
  revision(copy, "action=restore-hole&sheet=a&hole=0")
  assert_true(copy.page(None).contains("name=label value='opening-2'"))
  revision(copy, form + "opening-2")
  assert_true(copy.page(None).contains("Fill opening-2"))
}

///|
test "cut with a replacement sheet recipe on side B" {
  let value = read_source(
    @fs.read_file_to_string("fixtures/kernel/sleeve.sheet-pair.json"),
  )
  let pair = @scene.sheet_plan(value)
  let swapped = { ..pair, first: pair.second, second: pair.first, }
  let d = Desk::open(Json(swapped))
  guard d.study is Some(s) else { fail("Missing sleeve") }
  guard s.division.second.search_by(p => p.area_mm2 > 250) is Some(index) else {
    fail("Missing upper band")
  }
  revision(d, "action=keep&sheet=b&index=" + index.to_string())
  let tool : @brep.Sheet = Shift(pair.second, @solid.v(0, 0, 2))
  revision(
    d,
    "action=recut&sheet=b&dx=0&dy=0&dz=0&cutter=" + Json(tool).stringify(),
  )
  assert_true(s.source.second is Divide(_, _, true, _))
  assert_true(
    s.division.second.any(p => (p.area_mm2 - 125.66370614359172).abs() < 1.0e-6),
  )
}

///|
test "changing a curved cutter's limits preserves a partial trace until both sheets divide" {
  let d = Desk::open(
    read_source(
      @fs.read_file_to_string("fixtures/kernel/short.sheet-pair.json"),
    ),
  )
  guard d.study is Some(s) else { fail("Missing short pair") }
  assert_eq(s.division.first.length(), 1)
  assert_eq(s.division.second.length(), 2)
  assert_true(!s.division.imprints(false).is_empty())
  let page = d.page(None)
  assert_true(
    page.contains("Dashed lines") && page.contains("Restore full surface"),
  )
  revision(d, "action=keep&sheet=a&index=0")
  revision(d, "action=keep&sheet=b&index=1")
  let area = s.first.area_mm2
  let small = s.second.area_mm2
  let original = Json(s.source)
  let version = d.version
  let cut = "action=extent&sheet=b&v0=0&v1=1&"
  for invalid in ["u0=0.3&u1=0.3", "u0=0.7&u1=0.2", "u0=0&u1=1.1"] {
    assert_true(
      try {
        revision(d, cut + invalid)
        false
      } catch {
        _ => true
      },
    )
    assert_eq(d.version, version)
    assert_eq(Json(s.source), original)
  }
  revision(d, "action=offset&sheet=b&dx=0.5&dy=0&dz=0")
  revision(d, cut + "u0=0.1&u1=0.9")
  assert_true(s.source.second is Trim(Shift(Net(_), _), _, _, _, _))
  assert_true((s.first.area_mm2 - area).abs() < 1.0e-6)
  assert_true(s.second.area_mm2 > small)
  revision(d, "action=full-extent&sheet=b")
  assert_true(s.source.second is Shift(Net(_), _))
  assert_true(s.division.imprints(false).is_empty())
  assert_eq(s.division.first.length(), 2)
  assert_eq(s.first.missing.length(), 1)
  assert_true(s.second.area_mm2 > small && s.first.recipes.is_empty())
  revision(d, "action=undo")
  assert_true(!s.division.imprints(false).is_empty())
  revision(d, "action=redo")
  revision(d, cut + "u0=0.2&u1=0.8")
  assert_eq(s.first.missing.length(), 0)
  let copy = Desk::open(Json(s.source))
  revision(copy, "action=language")
  assert_true(copy.page(None).contains("虚线处材料仍相连"))
  revision(copy, "action=solid&sheet=a&distance=0.25&tol=0.001")
  round_trip_volume(copy, copy.model.parts[0].volume)
}

///|
test "an open barrel touch can become a lens and undo without choosing a side" {
  let pair = read_source(
    @fs.read_file_to_string("fixtures/kernel/turning-touch.sheet-pair.json"),
  )
  let d = Desk::open(pair)
  guard d.study is Some(s) else { fail("Expected sheet pair") }
  let page = d.page(None)
  assert_true(
    page.contains("Point contact · 1") &&
    page.contains("Both sheets remain whole."),
  )
  assert_false(
    page.contains("View unavailable") || page.contains("Shared section"),
  )
  revision(d, "action=language")
  assert_true(d.page(None).contains("相切点 · 1"))
  revision(d, "action=keep&sheet=a&index=0")
  revision(d, "action=keep&sheet=b&index=0")
  let selected = Json(s.source)
  let version = d.version
  assert_true(
    try {
      revision(d, "action=offset&sheet=b&dx=0.001&dy=0&dz=0")
      false
    } catch {
      _ => true
    },
  )
  assert_eq(d.version, version)
  assert_eq(Json(s.source), selected)
  revision(d, "action=offset&sheet=b&dx=-0.001&dy=0&dz=0")
  assert_true(s.division.touches.is_empty())
  assert_eq(s.division.seams.length(), 2)
  assert_eq(s.division.first.length(), 2)
  assert_eq(s.division.second.length(), 2)
  assert_eq(s.first.missing.length(), 1)
  assert_eq(s.second.missing.length(), 1)
  assert_true(d.page(None).contains("公共交线"))
  revision(d, "action=undo")
  assert_eq(Json(s.source), selected)
  let copy = Desk::open(selected)
  guard copy.study is Some(saved) else { fail("Lost contact") }
  assert_eq(saved.division.touches.length(), 1)
  assert_eq(Json(saved.division), Json(s.division))
  for second in [false, true] {
    guard saved.selection(second).recipes is [panel] else { fail("Lost panel") }
    assert_true(panel.face().area_mm2 > 0)
  }
  revision(d, "action=redo")
  assert_eq(s.division.seams.length(), 2)
}

///|
test "contact reports preserve both sheets and switch to real cuts only on penetration" {
  for
    (name, en, zh) in [
      ("touch", "Point contact", "相切点"),
      ("overlap", "Coincident area", "重合面积"),
      ("grazing", "Tangent contact", "相切曲线"),
      ("tangent", "Tangent contact", "相切曲线"),
    ] {
    let d = Desk::open(
      read_source(
        @fs.read_file_to_string("fixtures/kernel/" + name + ".sheet-pair.json"),
      ),
    )
    guard d.study is Some(s) else { fail("Expected a study") }
    let page = d.page(None)
    assert_true(page.contains(en) && page.contains("Both sheets remain whole."))
    assert_false(
      page.contains("Shared section") || page.contains("View unavailable"),
    )
    assert_eq(s.division.first.length(), 1)
    assert_eq(s.division.second.length(), 1)
    revision(d, "action=language")
    assert_true(d.page(None).contains(zh))
    revision(d, "action=keep&sheet=a&index=0")
    revision(d, "action=keep&sheet=b&index=0")
    let saved = Json(s.source)
    let copy = Desk::open(saved)
    guard copy.study is Some(next) else { fail("Lost pair") }
    assert_eq(Json(next.division), Json(s.division))
    if name == "overlap" {
      assert_true(page.contains("224 mm²"))
      revision(d, "action=offset&sheet=b&dx=2&dy=0&dz=0")
      assert_true(d.page(None).contains("192 mm²"))
      assert_true((s.first.area_mm2 - 400).abs() < 1.0e-5)
      revision(
        d, "action=opening&sheet=a&label=left&u=0.65&v=0.6&width=0.1&height=0.1",
      )
      assert_true(d.page(None).contains("188 mm²"))
      revision(
        d, "action=opening&sheet=b&label=right&u=0.3&v=0.4&width=0.1&height=0.1",
      )
      assert_true(d.page(None).contains("186 mm²"))
      revision(d, "action=undo")
      assert_true(d.page(None).contains("188 mm²"))
    } else if name == "tangent" {
      revision(d, "action=extent&sheet=b&u0=0.2&u1=0.8&v0=0.1&v1=0.9")
      guard s.division.tangencies is [curve] else {
        fail("Lost trimmed tangent")
      }
      assert_true(
        (curve.edge.at(0).sub(curve.edge.at(1)).length() - 16).abs() < 1.0e-6,
      )
      assert_true((curve.first.at(0.5).point.x - 0.5).abs() < 1.0e-6)
      revision(d, "action=undo")
      let version = d.version
      assert_true(
        try {
          revision(d, "action=offset&sheet=b&dx=0&dy=0&dz=0.25")
          false
        } catch {
          _ => true
        },
      )
      assert_eq(d.version, version)
      revision(d, "action=offset&sheet=b&dx=0&dy=0&dz=-1.6")
      assert_eq(s.division.first.length(), 3)
      assert_eq(s.division.second.length(), 3)
      assert_eq(s.first.missing.length(), 1)
      assert_eq(s.second.missing.length(), 1)
      assert_true(d.page(None).contains("公共交线"))
      revision(d, "action=undo")
      assert_eq(Json(s.source), saved)
      revision(copy, "action=solid&sheet=a&distance=1&tol=0.001")
      assert_true((copy.model.parts[0].volume - 400).abs() < 1.0e-6)
      round_trip_volume(copy, 400)
    }
  }
}

///|
test "save and thicken just the common material after changing parameter speed" {
  let pair = read_source(
    @fs.read_file_to_string("fixtures/kernel/retimed.sheet-pair.json"),
  )
  let d = Desk::open(pair)
  guard d.study is Some(s) else { fail("Expected a pair") }
  guard s.source.shared(s.division) is Some(original) else {
    fail("Missing shared sheet")
  }
  let area = 400.0 - 16 - (625.0 - 16) / 49
  assert_true((original.face().area_mm2 - area).abs() < 1.0e-6)
  assert_true(original is Shared(_, _, 1))
  assert_true(d.page(None).contains("/shared.sheet.json"))
  revision(d, "action=language")
  assert_true(d.page(None).contains("加厚重合曲面"))
  revision(d, "action=offset&sheet=b&dx=2&dy=0&dz=0")
  let moved = 360.0 - 16 - 625.0 / 49
  guard s.source.shared(s.division) is Some(updated) else {
    fail("Lost shared sheet")
  }
  assert_true(updated is Shared(_, _, 2))
  assert_true((updated.face().area_mm2 - moved).abs() < 1.0e-6)
  let stale = @brep.Sheet::Shared(s.source.first, s.source.second, 1)
  assert_true(
    try {
      ignore(stale.face())
      false
    } catch {
      _ => true
    },
  )
  let copy = Desk::open(Json(s.source))
  revision(copy, "action=solid&sheet=shared&distance=1&tol=0.001")
  round_trip_volume(copy, moved)
  revision(d, "action=undo")
  assert_eq(Json(s.source), pair)
  revision(d, "action=solid&sheet=shared&distance=1&tol=0.001")
  round_trip_volume(d, area)
}

///|
test "a high-degree sheet offers a separate copy while keeping exact STEP" {
  let plain = Desk::open(sample())
  assert_false(plain.page(None).contains("/sheet.zip"))
  let d = Desk::open(
    read_source(
      @fs.read_file_to_string("fixtures/kernel/degree-ten-plug.scene.json"),
    ),
  )
  let exact = d.model.revision.step
  assert_true(exact.contains("B_SPLINE_SURFACE(39,1,"))
  assert_true(d.page(None).contains("/sheet.zip?v=0"))
  revision(d, "action=language")
  let page = d.page(None)
  assert_true(
    page.contains("兼容 STEP") &&
    page.contains("/sheet.zip?v=1") &&
    page.contains("/model.step"),
  )
  guard d.model.revision.sheet_bundle()
    is [
      ("source.scene.json", source),
      ("exchange.step", copy),
      ("report.json", report),
    ] else {
    fail("Incomplete sheet download")
  }
  assert_eq(@json.parse(source), d.model.source)
  assert_true(
    copy.contains("derived sheet copy") &&
    !copy.contains("B_SPLINE_CURVE(39,") &&
    !copy.contains("B_SPLINE_SURFACE(39,"),
  )
  guard @json.parse(report)
    is {
      "source_degree": 39,
      "exchange_degree": 10,
      "bound_mm": Number(e, ..),
      ..
    } else {
    fail("Missing reduction result")
  }
  assert_true(e > 0 && e < 1.0e-9)
  assert_true(d.points().is_empty())
  revision(d, "action=handles")
  assert_eq(d.points().length(), 33)
  assert_true(d.model.revision.step == exact)
}

///|
test "double periodic charts keep independent choices on both translated surfaces" {
  let d = Desk::open(
    read_source(
      @fs.read_file_to_string("fixtures/kernel/ring-pair.sheet-pair.json"),
    ),
  )
  guard d.study is Some(s) else { fail("Missing ring pair") }
  let page = d.page(None)
  assert_true(
    page.contains("Both directions wrap") && !page.contains("<script"),
  )
  revision(d, "action=keep&sheet=a&index=0")
  revision(d, "action=keep&sheet=b&index=1")
  let original = s.source
  revision(d, "action=offset&sheet=b&dx=0&dy=0&dz=-2")
  for side in [false, true] {
    let chosen = s.selection(side)
    assert_true(chosen.missing.is_empty())
    guard chosen.recipes is [band] else { fail("Expected retained band") }
    let mut area = 0.0
    for face in band.open_faces() {
      area += face.area_mm2
    }
    assert_true((area - 861.32462359483).abs() < 1.0e-5)
  }
  revision(d, "action=undo")
  assert_eq(Json(s.source), Json(original))
  revision(d, "action=language")
  assert_true(d.page(None).contains("左右、上下边相接"))
}

///|
test "diagonal rims preserve both endpoint winding numbers in the form" {
  let source = read_source(
    @fs.read_file_to_string("fixtures/kernel/pierced.sheet-pair.json"),
  )
  let d = Desk::open(source)
  guard d.study is Some(s) && band_editor(s.source.first, 3) is Some(e) else {
    fail("No rim editor")
  }
  let a = band_lines(e.low, 3)
  let b = band_lines(e.high, 3)
  assert_true((e.rebuild)(Band(e.base, a, b)) == s.source.first)
  for line in [a, b] {
    let delta = line[line.length() - 1].at(1).point.sub(line[0].at(0).point)
    assert_true(delta.x.abs() == 1 && delta.y.abs() == 1)
  }
}
