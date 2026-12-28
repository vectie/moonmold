///|
// The saddle z = 1.5 + uv is cut along u = p + h v(1-v).
// Neither child stores the original surface. The two physical seams
// are a parabola on the base and a cubic on the saddle.
fn divided_roof(
  cuts : Array[(Double, Double)],
  change~ : Double = 0,
  turn~ : Bool = false,
  flat~ : Bool = false,
  bow~ : Double = 0,
  across~ : Double = 0,
  rise~ : Double = 0,
) -> Form raise {
  let stations = [(0.0, 0.0)] + cuts + [(1.0, 0.0)]
  let faces : Array[(String, @brep.Sheet, Bool)] = []
  fn push(id : String, s : @nurbs.Surface, positive : Bool) -> Unit raise {
    // The last half gains 3*rise*t²*(1-t) in height, with local
    // t=2v-1. Position and slope agree across v=1/2, curvature jumps.
    let s = if rise != 0 && id.has_suffix("b") && !id.has_prefix("base") {
      let side = id == "leftb" || id == "rightb"
      let net = s.net.mapi((i, row) => {
        row.mapi((j, p) => {
          if (side && i == 2 && j == 1) || (!side && j == 2) {
            { ..p, point: p.point.add(v(0, 0, rise)), }
          } else {
            p
          }
        })
      })
      @nurbs.surface(s.u, s.v, net)
    } else {
      s
    }
    if turn && faces.length() % 2 == 0 {
      faces.push((id, Net(s.oriented(U1, true, false)), !positive))
    } else if turn {
      faces.push((id, Net(s.transpose()), !positive))
    } else {
      faces.push((id, Net(s), positive))
    }
  }
  fn add(id : String, s : @nurbs.Surface, positive : Bool) -> Unit raise {
    if across == 0 || id.has_prefix("front") || id.has_prefix("back") {
      push(id, s, positive)
    } else if id == "left" || id == "right" {
      push(id + "a", s.trim(0, across, 0, 1), positive)
      push(id + "b", s.trim(across, 1, 0, 1), positive)
    } else {
      push(id + "a", s.trim(0, 1, 0, across), positive)
      push(id + "b", s.trim(0, 1, across, 1), positive)
    }
  }
  fn point(x : Double, y : Double, xy : Double, upper : Bool) -> Vec {
    v(10 * x, 8 * y, if !upper { 0 } else if flat { 1.5 } else { 1.5 + xy })
  }
  fn rail(i : Int32, upper : Bool) -> @nurbs.Curve raise {
    let (p, h) = stations[i]
    if h == 0 && (!upper || bow == 0) {
      return sheet_line(point(p, 0, 0, upper), point(p, 1, p, upper))
    }
    let x = p + h / 3
    let path = @nurbs.curve(
      @nurbs.bezier(3),
      [
        point(p, 0, 0, upper),
        point(x, 1.0 / 3, (p + bow) / 3, upper),
        point(x, 2.0 / 3, (2 * p + h + bow) / 3, upper),
        point(p, 1, p, upper),
      ].map(point => { point, weight: 1, }),
    )
    if !upper || across != 0 || rise == 0 {
      return path
    }
    // Store the same two cubics as a C1 spline without a topological
    // edge at the join. Its shared point is the mean of the two
    // neighbouring controls. Raise only the penultimate control.
    let (a, b) = path.split(0.5)
    let q = b.poles[2]
    @nurbs.curve(@nurbs.basis(3, [0, 0, 0, 0, 0.5, 0.5, 1, 1, 1, 1]), [
      a.poles[0],
      a.poles[1],
      a.poles[2],
      b.poles[1],
      { ..q, point: q.point.add(v(0, 0, rise)), },
      b.poles[3],
    ])
  }
  for i in 1..<stations.length() {
    let suffix = i.to_string()
    let lower = @nurbs.ruled(rail(i - 1, false), rail(i, false))
    let upper = @nurbs.ruled(rail(i - 1, true), rail(i, true))
    add("base" + suffix, lower, false)
    if change != 0 && i == 1 {
      let a = upper.iso(0)
      let b = upper.iso(1)
      // Leave the shared edge and its first derivative unchanged.
      let mid = upper.iso(1.0 / 3)
      let row = mid.poles.copy()
      // With an internal join this pole affects the last span only.
      let j = if rise != 0 && across == 0 { row.length() - 2 } else { 1 }
      row[j] = { ..row[j], point: row[j].point.add(v(0, 0, change)), }
      add(
        "top" + suffix,
        @nurbs.bezier_rows([
          a,
          @nurbs.curve(mid.basis, row),
          upper.iso(2.0 / 3),
          b,
        ]),
        true,
      )
    } else {
      add("top" + suffix, upper, true)
    }
    for t in [0.0, 1] {
      let side = @nurbs.ruled(
        lower.transpose().iso(t),
        upper.transpose().iso(t),
      ).transpose()
      add((if t == 0 { "front" } else { "back" }) + suffix, side, t == 0)
    }
  }
  for i in [0, stations.length() - 1] {
    let side = @nurbs.ruled(rail(i, false), rail(i, true)).transpose()
    add(if i == 0 { "left" } else { "right" }, side, i != 0)
  }
  Feature("cover", Freeform(Sewn(if turn { faces.rev() } else { faces })))
}

///|
test "a curved division in space retains both halves through STEP in either direction" {
  let plain = divided_roof([])
  for cuts in [[(0.42, 0.48)], [(0.26, -0.22), (0.68, 0.37)]] {
    let f = divided_roof(cuts, turn=true)
    let b = boundary_for(f)
    assert_true((b.properties().volume_mm3 - 140).abs() < 1.0e-7)
    let count = 6 + 4 * cuts.length()
    assert_eq(b.faces.length(), count)
    for (left, right) in [(f, plain), (plain, f)] {
      guard match_sheet(Json(left), exported([right]))
        is { "faces": Array(pairs), .. } else {
        fail("missing faces")
      }
      assert_eq(pairs.length(), count)
    }
    let modified = divided_roof(cuts, change=0.015)
    let bad = exported([modified])
    assert_true(
      (Some(match_sheet(Json(plain), bad)) catch { _ => None }) is None,
    )
  }
}

///|
test "crossing and nested dividers keep only positive-area owners" {
  let a = boundary_for(divided_roof([(0.42, 0.48)]))
  for (p, h, n) in [(0.5, -0.2, 16), (0.42, -0.12, 12), (0.76, 0.11, 14)] {
    let b = boundary_for(divided_roof([(p, h)], turn=true))
    let pairs = a.sheet_correspondence(b)
    let back = b.sheet_correspondence(a)
    assert_eq(pairs.length(), n)
    for face in ["cover/base", "cover/top"] {
      fn linked(x : String, y : String) {
        pairs.any(pair => {
          a.faces[pair.0].sources == [face + x] &&
          b.faces[pair.1].sources == [face + y]
        })
      }
      assert_true(linked("1", "1") && linked("2", "2"))
      assert_eq(linked("1", "2"), p < 0.51)
      assert_eq(linked("2", "1"), p != 0.42)
    }
    assert_eq(pairs.length(), back.length())
    for (i, j) in pairs {
      assert_true(back.contains((j, i)))
    }
  }
}

///|
test "a narrow overlap disappears at tangency, in either order" {
  let a = boundary_for(divided_roof([(0.42, 0.48)], bow=0.6))
  // A decimal rewrite can put a theoretical double root 1e-12 mm
  // inside the other patch. It must not invent a sliver of material.
  for (p, n) in [(0.5899, 16), (0.59 - 1.0e-13, 14), (0.59, 14), (0.5901, 14)] {
    let b = boundary_for(divided_roof([(p, -0.2)], bow=0.6, turn=true))
    let pairs = a.sheet_correspondence(b)
    let back = b.sheet_correspondence(a)
    assert_eq(pairs.length(), n)
    assert_eq(back.length(), n)
    for (i, j) in pairs {
      assert_true(back.contains((j, i)))
    }
  }
}

///|
test "both copies can also divide the curved rails at different stations" {
  let a = divided_roof([(0.42, 0.48)], bow=0.6, across=0.31)
  let b = divided_roof([(0.5, -0.2)], bow=0.6, turn=true, across=0.67)
  for (p, q) in [(a, b), (b, a)] {
    guard match_sheet(Json(p), exported([q]))
      is { "source_count": 16, "step_count": 16, "faces": Array(rows), .. } else {
      fail("missing grid")
    }
    // Each skin has 4 + 3 + 4 overlaps. Each wall has three.
    assert_eq(rows.length(), 34)
  }
}

///|
test "keep a real curvature break with differently divided join curves" {
  let a = divided_roof([(0.42, 0.48)], bow=0.6, across=0.5, rise=0.12)
  let b = divided_roof([(0.5, -0.2)], bow=0.6, across=0.5, rise=0.12, turn=true)
  for (p, q) in [(a, b), (b, a)] {
    assert_true(
      (boundary_for(p).properties().volume_mm3 - 149.2).abs() < 1.0e-7,
    )
    guard match_sheet(Json(p), exported([q])) is { "faces": Array(rows), .. } else {
      fail("missing spans")
    }
    assert_eq(rows.length(), 26)
  }
  let altered = divided_roof(
    [(0.5, -0.2)],
    bow=0.6,
    across=0.5,
    rise=0.12,
    change=0.02,
  )
  let wrong = exported([altered])
  assert_true((Some(match_sheet(Json(a), wrong)) catch { _ => None }) is None)
}

///|
test "recover a curvature break hidden inside a face on either or both sides" {
  let a = divided_roof([(0.42, 0.48)], bow=0.6, rise=0.12)
  let altered = divided_roof([(0.42, 0.48)], bow=0.6, rise=0.12, change=0.02)
  let bad = exported([altered])
  for (across, n) in [(0.5, 26), (0.0, 16)] {
    let b = divided_roof([(0.5, -0.2)], bow=0.6, across~, rise=0.12, turn=true)
    assert_true((Some(match_sheet(Json(b), bad)) catch { _ => None }) is None)
    let src = boundary_for(a)
    let dst = boundary_for(b)
    let forward = src.sheet_correspondence(dst)
    let reverse = dst.sheet_correspondence(src)
    assert_eq(forward.length(), n)
    assert_eq(reverse.length(), n)
    for (i, j) in forward {
      assert_true(reverse.contains((j, i)))
    }
    for part in [src, dst] {
      assert_true((part.properties().volume_mm3 - 149.2).abs() < 1.0e-7)
    }
    for (p, q) in [(a, b), (b, a)] {
      guard match_sheet(Json(p), exported([q])) is { "faces": Array(rows), .. } else {
        fail("missing joined span")
      }
      assert_eq(rows.length(), n)
    }
  }
}

///|
test "two exported partitions of a cambered saddle recover their common curved rails" {
  let a = divided_roof([(0.42, 0.48)], bow=0.6)
  let b = divided_roof([(0.5, -0.2)], bow=0.6, turn=true)
  for (p, q) in [(a, b), (b, a)] {
    let part = boundary_for(p)
    assert_true((part.properties().volume_mm3 - 148).abs() < 1.0e-7)
    guard match_sheet(Json(p), exported([q])) is { "faces": Array(rows), .. } else {
      fail("missing cambered top")
    }
    assert_eq(rows.length(), 16)
  }
  let changed = divided_roof([(0.5, -0.2)], bow=0.6, change=0.02)
  let bad = exported([changed])
  assert_true((Some(match_sheet(Json(a), bad)) catch { _ => None }) is None)
}

///|
// Split both skins between the holes. Use only the two restricted
// charts, the original opening wires and the independently split walls.
fn split_openings(h : Double, delta~ : Double = 0) -> Form raise {
  fn read(form : Form) -> Array[@brep.InputFace] raise {
    let imported = decode_scene(import_step(exported([form])).stringify())
    guard imported.objects[0].shape is Imported(faces) else {
      fail("missing faces")
    }
    faces
  }
  let pieces = read(divided_roof([(0.48, h)], turn=true, flat=true))
  let original = read(partition_sheet([0.27, 0.68], delta~))
  for f in original {
    if f.loops is [_, a, b] {
      for loop_ in [a, b] {
        let p = loop_[0].at(0)
        let caps = pieces.filter(g => {
          guard g.surface is Spline(s) else { return false }
          let q = s.at(0.5, 0.5).point
          (p.z - q.z).abs() < 1.0e-8 && (q.x < 5) == (p.x < 5)
        })
        guard caps is [cap] else { fail("ambiguous cap") }
        cap.loops.push(loop_)
      }
    } else {
      let p = f.loops[0][0].at(0)
      if p.x > 0.1 && p.x < 9.9 && p.y > 0.1 && p.y < 7.9 {
        pieces.push(f)
      }
    }
  }
  Imported(pieces.mapi((i, f) => { ..f, entity: i + 1, }).rev())
}

///|
test "an opening can be restored after a curved split left a hole in each subface" {
  let plain = partition_sheet([])
  let copy = split_openings(0.14)
  let step = exported([copy])
  let source = Json(
    step_scene([
      {
        id: "panel",
        shape: plain,
        material: "alloy",
        rgb: 1,
        presentation_only: false,
      },
    ]),
  ).stringify()
  guard recover_sheet(source, step, None) is { "faces": Array(rows), .. } else {
    fail("missing cover")
  }
  assert_eq(rows.length(), 22)
  let vent = 0.11 * 0.11 * 3.141592653589793
  for
    (name, other, area) in [("drain", "vent", vent), ("vent", "drain", 0.0568)] {
    let revised = decode_scene(
      recover_sheet(source, step, Some(name)).stringify(),
    )
    let body = boundary_for(revised.objects[0].shape)
    body.validate()
    assert_true(
      (body.properties().volume_mm3 - 120 * (1 - area)).abs() < 1.0e-6,
    )
    assert_true(
      body.faces.any(f => f.sources.contains("panel/loop/" + other + "/0")),
    )
  }
  let changed = exported([split_openings(0.14, delta=0.005)])
  for stale in [changed, exported([copy, copy])] {
    assert_true(
      (Some(recover_sheet(source, stale, Some("drain"))) catch { _ => None })
      is None,
    )
  }
}
