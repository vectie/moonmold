///|
fn partition_sheet(split : Array[Double], delta~ : Double = 0) -> Form raise {
  let sheet = @brep.Sheet::Extrude(
    sheet_line(v(0, 0, 0), v(0, 8, 0)),
    v(10, 0, 0),
  )
  let loops = named_apertures()
  for index, w in loops {
    let edges = []
    for i, c in w.edges {
      if i == 0 && !split.is_empty() {
        let mut tail = c
        let mut t = 0.0
        for x in split {
          let (a, b) = tail.split((x - t) / (1 - t))
          edges.push(a)
          tail = b
          t = x
        }
        edges.push(tail)
      } else {
        edges.push(c)
      }
    }
    if delta != 0 && index == 0 {
      let e = edges[0]
      let ps = e.poles.copy()
      ps[1] = { ..ps[1], point: ps[1].point.add(v(0, delta, 0)), }
      edges[0] = @nurbs.curve(e.basis, ps)
    }
    loops[index] = { ..w, edges, }
  }
  Feature("panel", Freeform(SheetSkin(Bound(sheet, loops), 1.5, 0.001)))
}

///|
test "an imported sheet supports read-only comparison without a named thickness recipe" {
  let a = partition_sheet([])
  let source = import_step(exported([a])).stringify()
  let step = exported([partition_sheet([0.27, 0.68])])
  guard recover_sheet(source, step, None)
    is { "schema": "moonmold.sheet-recovery.v2", "faces": Array(rows), .. } else {
    fail("expected split faces")
  }
  assert_eq(rows.length(), 18)
  assert_true(
    (Some(recover_sheet(source, step, Some("vent"))) catch { _ => None })
    is None,
  )
}

///|
test "a STEP writer can partition the rational vent and polygonal drain independently" {
  let a = partition_sheet([])
  let b = partition_sheet([0.27, 0.68])
  for (parent, copy) in [(a, b), (b, a)] {
    let step = exported([copy])
    guard match_sheet(Json(parent), step)
      is { "schema": "moonmold.sheet-recovery.v2", "faces": Array(entries), .. } else {
      fail("expected face groups")
    }
    assert_eq(entries.length(), 18)
    let from = decode_scene(import_step(step).stringify())
    let source = Json(Scene::{
      ..from,
      objects: [{ ..from.objects[0], shape: parent, }],
    }).stringify()
    let changed = decode_scene(
      recover_sheet(source, step, Some("vent")).stringify(),
    )
    let body = boundary_for(changed.objects[0].shape)
    assert_true(body.faces.any(f => f.sources.contains("panel/loop/drain/1")))
    assert_false(body.faces.any(f => f.sources.contains("panel/loop/vent/1")))
    assert_true(
      body.properties().volume_mm3 >
      boundary_for(parent).properties().volume_mm3,
    )
  }
  let edited = partition_sheet([0.27, 0.68], delta=0.005)
  let shifted = partition_sheet([0.15, 0.48, 0.91])
  for (p, q) in [(b, shifted), (shifted, b)] {
    guard match_sheet(Json(p), exported([q]))
      is { "schema": "moonmold.sheet-recovery.v2", "faces": Array(rows), .. } else {
      fail("expected overlap map")
    }
    assert_eq(rows.length(), 24)
  }
  assert_true(
    (Some(match_sheet(Json(a), exported([edited]))) catch { _ => None }) is None,
  )
}

///|
test "curved support tiles with changed UV orientation retain the actual skin and reject a raised interior" {
  let base = @brep.Sheet::Turn(
    sheet_line(v(8, 0, 0), v(9, 0, 7)),
    v(0, 0, 0),
    v(0, 0, 1),
    65,
  )
  let parent = Form::Freeform(SheetSkin(base, 0.8, 0.001))
  let s = base.build()
  let (a, b) = s.aligned(s.normal_offset(0.8, 0.001))
  let us = [0.0, 0.31, 0.79, 1]
  let vs = [0.0, 0.63, 1]
  fn tiled(change : Bool) -> Form raise {
    let faces : Array[(String, @brep.Sheet, Bool)] = []
    fn add(net : @nurbs.Surface, positive : Bool) -> Unit raise {
      let i = faces.length()
      let rotated = net.oriented(U0, i % 2 == 0, i % 2 == 1)
      let flip = i % 3 != 0
      let surface = if flip { rotated.transpose() } else { rotated }
      faces.push(("patch" + i.to_string(), Net(surface), positive != flip))
    }
    for j in 1..<us.length() {
      for k in 1..<vs.length() {
        let p = a.trim(us[j - 1], us[j], vs[k - 1], vs[k])
        let r = b.trim(us[j - 1], us[j], vs[k - 1], vs[k])
        add(p, false)
        if change && j == 2 && k == 1 {
          let net = r.net.map(row => row.copy())
          let pole = net[1][1]
          net[1][1] = { ..pole, point: pole.point.add(v(0.03, 0, 0)), }
          add(@nurbs.surface(r.u, r.v, net), true)
        } else {
          add(r, true)
        }
      }
    }
    for h in [0.0, 1.0] {
      let side = @nurbs.ruled(a.iso(h), b.iso(h)).transpose()
      let end = @nurbs.ruled(a.transpose().iso(h), b.transpose().iso(h)).transpose()
      for k in 1..<vs.length() {
        add(side.trim(vs[k - 1], vs[k], 0, 1), h == 1)
      }
      for j in 1..<us.length() {
        add(end.trim(us[j - 1], us[j], 0, 1), h == 0)
      }
    }
    Freeform(Sewn(faces))
  }
  let part = tiled(false)
  let plain = boundary_for(parent)
  let split = boundary_for(part)
  assert_eq(split.faces.length(), 22)
  assert_eq(split.sheet_correspondence(plain).length(), 22)
  let step = exported([part])
  guard match_sheet(Json(part), exported([parent]))
    is { "source_count": 22, "step_count": 6, .. } else {
    fail("missing merged patches")
  }
  assert_true(
    (Some(part.recovered_sheet(Some("window"))) catch { _ => None }) is None,
  )
  guard match_sheet(Json(parent), step)
    is { "source_count": 6, "step_count": 22, .. } else {
    fail("missing skin tiles")
  }
  let altered = exported([tiled(true)])
  assert_true(
    (Some(match_sheet(Json(parent), altered)) catch { _ => None }) is None,
  )
}

///|
test "a projective change of aperture speed preserves the hole but one changed weight does not" {
  let plane = @brep.Sheet::Extrude(
    sheet_line(v(0, 0, 0), v(0, 8, 0)),
    v(10, 0, 0),
  )
  fn revised(r : Double, change : Double) -> Form raise {
    let openings = named_apertures()
    let w = openings[0]
    let edges = w.edges.map(c => {
      let mut factor = 1.0
      let poles = c.poles.mapi((i, p) => {
        let weight = p.weight * factor * (if i == 1 { change } else { 1 })
        factor *= r
        { ..p, weight, }
      })
      @nurbs.curve(c.basis, poles)
    })
    openings[0] = { ..w, edges, }
    Feature("aperture", Freeform(SheetSkin(Bound(plane, openings), 1.5, 0.001)))
  }
  let a = revised(1, 1)
  for factor in [0.5, 1.8] {
    let b = revised(factor, 1)
    assert_true(
      (boundary_for(a).properties().volume_mm3 -
      boundary_for(b).properties().volume_mm3).abs() <
      1.0e-7,
    )
    guard match_sheet(Json(a), exported([b]))
      is { "schema": "moonmold.sheet-recovery.v1", "faces": Array(rows), .. } &&
      rows.length() == 14 else {
      fail("lost loop")
    }
    let wrong = exported([revised(factor, 1.01)])
    assert_true((Some(match_sheet(Json(a), wrong)) catch { _ => None }) is None)
  }
}

///|
// Give the rectangular stock an explicit trim so that its supporting
// plane can extend independently in all four directions.
fn margin_panel(
  l : Double,
  b : Double,
  r : Double,
  t : Double,
  shift~ : Double = 0,
) -> Form raise {
  let sheet = @brep.Sheet::Extrude(
    sheet_line(v(l, b, 0), v(l, t, 0)),
    v(r - l, 0, 0),
  )
  let corners = [v(0, 0, 0), v(1, 0, 0), v(1, 1, 0), v(0, 1, 0)]
  let loops = named_apertures()
  loops.push({
    name: "stock",
    outer: true,
    edges: corners.mapi((i, p) => sheet_line(p, corners[(i + 1) % 4])),
  })
  for w in loops {
    for i, edge in w.edges {
      w.edges[i] = @nurbs.curve(
        edge.basis,
        edge.poles.map(p => {
          let x = p.point.x * 10 + (if w.name == "vent" { shift } else { 0 })
          {
            ..p,
            point: v((x - l) / (r - l), (8 * p.point.y - b) / (t - b), 0),
          }
        }),
      )
    }
  }
  Feature("panel", Freeform(SheetSkin(Bound(sheet, loops), 1.5, 0.001)))
}

///|
test "recover just the vent on an independently trimmed STEP panel" {
  let a = margin_panel(-2, -1, 11, 10)
  let b = margin_panel(-1, -3, 14, 9)
  for (parent, copy) in [(a, b), (b, a)] {
    let step = exported([copy])
    let from = decode_scene(import_step(step).stringify())
    let source = Json(Scene::{
      ..from,
      objects: [{ ..from.objects[0], shape: parent, }],
    }).stringify()
    let changed = decode_scene(
      recover_sheet(source, step, Some("vent")).stringify(),
    )
    let body = boundary_for(changed.objects[0].shape)
    assert_true(body.faces.any(f => f.sources.contains("panel/loop/drain/1")))
    assert_false(body.faces.any(f => f.sources.contains("panel/loop/vent/1")))
    // Shoelace area of the drain is 0.0568 of the stock. The ellipse
    // removes pi times its two physical radii times the thickness.
    let filled = 10.0 * 8 * 1.5 * (1 - 0.0568)
    let expected = filled - 3.141592653589793 * 1.1 * 0.88 * 1.5
    assert_true(
      (boundary_for(parent).properties().volume_mm3 - expected).abs() < 1.0e-6,
    )
    assert_true((body.properties().volume_mm3 - filled).abs() < 1.0e-6)
  }
  let moved = margin_panel(-1, -3, 14, 9, shift=0.125)
  let duplicate = exported([b, b])
  assert_true(
    (Some(match_sheet(Json(a), duplicate)) catch { _ => None }) is None,
  )
  assert_true(
    (Some(match_sheet(Json(a), exported([moved]))) catch { _ => None }) is None,
  )
}
