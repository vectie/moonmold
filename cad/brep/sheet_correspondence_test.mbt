///|
fn turned_skin(
  seam : Int32,
  shift~ : Double = 0,
  speed~ : Double = 1,
) -> @brep.Body raise {
  let (x, y) = [(10.0, 0.0), (0.0, 10.0), (-10.0, 0.0), (0.0, -10.0)][seam]
  let meridian = @nurbs.curve(@nurbs.bezier(1), [
    { point: @solid.v(x, y, 0), weight: 1, },
    { point: @solid.v(x, y, 8), weight: 1, },
  ])
  let offset = seam.to_double() / 4
  let round = round_uv(0.04 - offset + shift, 0.6, 0.09)
  for i, edge in round.edges {
    let mut r = 1.0
    round.edges[i] = @nurbs.curve(
      edge.basis,
      edge.poles.map(p => {
        let weight = p.weight * r
        r *= speed
        { ..p, weight, }
      }),
    )
  }
  let slot = polygon_uv("slot", false, [
    (0.16 - offset, 0.14),
    (0.33 - offset, 0.14),
    (0.33 - offset, 0.28),
    (0.16 - offset, 0.28),
  ])
  let recipe = @brep.Sheet::Bound(
    Turn(meridian, @solid.v(0, 0, 0), @solid.v(0, 0, 1), 360),
    [round, slot],
  )
  @brep.construct("ring", SheetSkin(recipe, 1.0, 0.001)).body()
}

///|
test "change the meridian by a quarter turn through two openings" {
  let a = turned_skin(0)
  let b = turned_skin(1)
  let links = a.sheet_correspondence(b)
  let inverse = b.sheet_correspondence(a)
  assert_eq(links.length(), inverse.length())
  let mut sources = 0
  for (i, j) in links {
    assert_true(inverse.contains((j, i)))
    assert_eq(a.faces[i].sources, b.faces[j].sources)
    if a.faces[i].sources == ["ring/source"] {
      sources += 1
    }
  }
  assert_eq(sources, 4)
  for speed in [0.5, 1.8] {
    let other = turned_skin(1, speed~)
    assert_eq(a.sheet_correspondence(other), links)
  }
  let moved = turned_skin(1, shift=0.01)
  assert_true((Some(a.sheet_correspondence(moved)) catch { _ => None }) is None)
  let tangent = turned_skin(0, shift=0.05)
  let rephased = turned_skin(1, shift=0.05)
  assert_eq(
    tangent.sheet_correspondence(rephased).length(),
    rephased.sheet_correspondence(tangent).length(),
  )
}

///|
// A 10 by 8 parabolic roof with a rectangular window. Each side of
// the comparison has different cuts, one shared divide and one hole.
fn cut_roof(
  cuts : Array[(Double, Double)],
  drift~ : Double = 0,
  bow? : Double,
  bounds~ : (Double, Double, Double, Double) = (0, 1, 0, 1),
) -> @brep.Body raise {
  let faces : Array[(String, @brep.Sheet, Bool)] = []
  let z = @solid.v(0, 0, 2)
  fn rail(
    a : (Double, Double),
    b : (Double, Double),
    h : Double,
  ) -> @nurbs.Curve raise {
    let x = a.0
    let y = b.0
    @nurbs.curve(@nurbs.bezier(2), [
      { point: @solid.v(10 * x, 8 * a.1, h + 4 * x * (1 - x)), weight: 1, },
      {
        point: @solid.v(
          5 * (x + y),
          4 * (a.1 + b.1),
          h + 2 * (x + y) - 4 * x * y,
        ),
        weight: 1,
      },
      { point: @solid.v(10 * y, 8 * b.1, h + 4 * y * (1 - y)), weight: 1, },
    ])
  }
  let hole = [
    (0.46 + drift, 0.4),
    (0.51 + drift, 0.4),
    (0.51 + drift, 0.6),
    (0.46 + drift, 0.6),
  ]
  for i in 1..<cuts.length() {
    let region = [
      (cuts[i - 1].0, 0.0),
      (cuts[i].0, 0.0),
      (cuts[i].1, 1.0),
      (cuts[i - 1].1, 1.0),
    ]
    let loops = [polygon_uv("edge", true, region)]
    if bow is Some(x) && i <= 2 {
      let j = if i == 1 { 1 } else { 3 }
      let ps = loops[0].edges[j].poles
      loops[0].edges[j] = @nurbs.curve(@nurbs.bezier(2), [
        ps[0],
        { point: @solid.v(x, 0.5, 0), weight: 1, },
        ps[1],
      ])
    }
    if i == 2 {
      loops.push(polygon_uv("window", false, hole))
    }
    let (l, r, b, t) = bounds
    for w in loops {
      for j, edge in w.edges {
        w.edges[j] = @nurbs.curve(
          edge.basis,
          edge.poles.map(p => {
            let uv = @solid.v(
              (p.point.x - l) / (r - l),
              (p.point.y - b) / (t - b),
              0,
            )
            { ..p, point: uv, }
          }),
        )
      }
    }
    for h in [0.0, 2] {
      let net = @brep.Sheet::Rule(
        rail((l, b), (r, b), h),
        rail((l, t), (r, t), h),
      )
      let label = (if h == 0 { "bottom" } else { "top" }) + i.to_string()
      faces.push((label, Bound(Swap(net), loops), h != 0))
    }
    for j in [0, 2] {
      faces.push(
        (
          "rim" + j.to_string() + i.to_string(),
          Extrude(rail(region[j], region[j + 1], 0), z),
          false,
        ),
      )
    }
  }
  faces.push(("right", Extrude(rail((1, 0), (1, 1), 0), z), false))
  faces.push(("left", Extrude(rail((0, 1), (0, 0), 0), z), false))
  for i, p in hole {
    faces.push(
      (
        "window" + i.to_string(),
        Extrude(rail(p, hole[(i + 1) % 4], 0), z),
        true,
      ),
    )
  }
  @brep.construct("roof", Sewn(faces)).body()
}

///|
test "independently extended supports retain exactly the roof overlaps and hole" {
  let left = [(0.0, 0.0), (0.24, 0.24), (0.56, 0.56), (0.86, 0.86), (1, 1)]
  let right = [(0.0, 0.0), (0.1, 0.42), (0.56, 0.56), (0.75, 0.91), (1, 1)]
  let a = cut_roof(left, bounds=(-0.17, 1.07, -0.04, 1.1))
  let bounds = (-0.03, 1.4, -0.25, 1.05)
  let b = cut_roof(right, bounds~)
  let expected = cut_roof(left).sheet_correspondence(cut_roof(right))
  for body in [a, b] {
    sheet_close(body.properties().volume_mm3, 158.4)
  }
  assert_eq(a.sheet_correspondence(b), expected)
  let inverse = b.sheet_correspondence(a)
  assert_eq(inverse.length(), expected.length())
  for (i, j) in expected {
    assert_true(inverse.contains((j, i)))
  }
  let changed = cut_roof(right, bounds~, drift=0.02)
  sheet_close(changed.properties().volume_mm3, 158.4)
  assert_true(
    (Some(a.sheet_correspondence(changed)) catch { _ => None }) is None,
  )
}

///|
test "oblique cuts on a perforated roof match by positive area, not common edges or common support" {
  let a = cut_roof([(0, 0), (0.24, 0.24), (0.56, 0.56), (0.86, 0.86), (1, 1)])
  let cuts = [(0.0, 0.0), (0.1, 0.42), (0.56, 0.56), (0.75, 0.91), (1, 1)]
  let b = cut_roof(cuts)
  for body in [a, b] {
    sheet_close(body.properties().volume_mm3, 158.4)
  }
  let links = a.sheet_correspondence(b)
  let inverse = b.sheet_correspondence(a)
  assert_eq(inverse.length(), links.length())
  let top = []
  for (i, j) in links {
    assert_true(inverse.contains((j, i)))
    let src = a.faces[i].sources[0]
    let dst = b.faces[j].sources[0]
    if src.contains("top") {
      top.push((src, dst))
    }
  }
  assert_eq(top.length(), 8)
  for x in 1..<=4 {
    for y in 1..<=4 {
      assert_eq(
        top.contains(("roof/top" + x.to_string(), "roof/top" + y.to_string())),
        (x <= 2) == (y <= 2),
      )
    }
  }
  let shifted = cut_roof(cuts, drift=0.02)
  sheet_close(shifted.properties().volume_mm3, 158.4)
  assert_true(
    (Some(a.sheet_correspondence(shifted)) catch { _ => None }) is None,
  )
}

///|
test "an arc crossing a divider twice adds a partner while touching it does not" {
  let a = cut_roof([(0, 0), (0.24, 0.24), (0.56, 0.56), (0.86, 0.86), (1, 1)])
  for bow in [0.4, 0.32] {
    let b = cut_roof(
      [(0, 0), (0.16, 0.16), (0.56, 0.56), (0.75, 0.91), (1, 1)],
      bow~,
    )
    let links = a.sheet_correspondence(b)
    assert_eq(
      links.any(p => {
        a.faces[p.0].sources == ["roof/top2"] &&
        b.faces[p.1].sources == ["roof/top1"]
      }),
      bow > 0.32,
    )
  }
}

///|
test "an unchanged middle band separates two independent changes on one support" {
  let a = cut_roof([
    (0, 0),
    (0.24, 0.24),
    (0.56, 0.56),
    (0.6, 0.6),
    (0.86, 0.86),
    (1, 1),
  ])
  let b = cut_roof([
    (0, 0),
    (0.1, 0.42),
    (0.56, 0.56),
    (0.6, 0.6),
    (0.75, 0.91),
    (1, 1),
  ])
  let links = a.sheet_correspondence(b)
  let top = links.filter(p => a.faces[p.0].sources[0].contains("top"))
  assert_eq(top.length(), 9)
  assert_eq(top.filter(p => a.faces[p.0].sources == ["roof/top3"]).length(), 1)
}

///|
test "two curved seams cross inside the roof while the other pair stays apart" {
  let a = cut_roof([(0, 0), (0.2, 0.28), (0.56, 0.56), (0.66, 0.7), (1, 1)])
  let b = cut_roof([(0, 0), (0.1, 0.42), (0.56, 0.56), (0.75, 0.91), (1, 1)])
  let links = a.sheet_correspondence(b)
  let inverse = b.sheet_correspondence(a)
  let top = []
  for (i, j) in links {
    assert_true(inverse.contains((j, i)))
    let name = a.faces[i].sources[0]
    if name.contains("top") {
      top.push((name, b.faces[j].sources[0]))
    }
  }
  assert_eq(top.length(), 7)
  assert_true(top.contains(("roof/top2", "roof/top1")))
  assert_true(top.contains(("roof/top1", "roof/top2")))
  assert_true(top.contains(("roof/top4", "roof/top3")))
  assert_false(top.contains(("roof/top3", "roof/top4")))
}

///|
// The weight at the centre couples u and v. Add a homogeneous
// displacement proportional to (u-.2)(u-.8)(v-.25)(v-.75). It is
// identically zero on every edge of the retained rectangle.
fn extended_crown(
  l : Double,
  r : Double,
  b : Double,
  t : Double,
  lift~ : Double = 0,
  oblique~ : Bool = false,
  weight~ : Double = 0.71,
) -> @brep.Body raise {
  let a = [0.16, -0.34, 0.16]
  let d = [0.1875, -0.3125, 0.1875]
  let rows = a.mapi((i, x) => {
    d.mapi((j, y) => {
      let middle = i == 1 && j == 1
      let w = if middle { 1.2 } else { 1.0 }
      let z = (if middle { 2.0 } else { 0.0 }) + lift * x * y / w
      @nurbs.Pole::{
        point: @solid.v(i.to_double() * 5, j.to_double() * 4, z),
        weight: w,
      }
    })
  })
  let full = @nurbs.surface(@nurbs.bezier(2), @nurbs.bezier(2), rows)
  let p = full.trim(0.2, 0.8, 0.25, 0.75)
  let u0 = (0.2 - l) / (r - l)
  let u1 = (0.8 - l) / (r - l)
  let v0 = (0.25 - b) / (t - b)
  let v1 = (0.75 - b) / (t - b)
  let loop_ = polygon_uv("rim", true, [(u0, v0), (u1, v0), (u1, v1), (u0, v1)])
  let z = @solid.v(0, 0, 1)
  let s = full.trim(l, r, b, t)
  if oblique {
    let rim = polygon_uv("rim", true, [
      (u0, (0.34 - b) / (t - b)),
      ((0.72 - l) / (r - l), v0),
      (u1, (0.68 - b) / (t - b)),
      ((0.35 - l) / (r - l), v1),
    ])
    let ends = rim.edges[0].poles
    rim.edges[0] = @nurbs.curve(@nurbs.bezier(2), [
      ends[0],
      {
        point: @solid.v((0.39 - l) / (r - l), (0.17 - b) / (t - b), 0),
        weight,
      },
      ends[1],
    ])
    let bottom = @brep.Sheet::Bound(Net(s), [rim])
    let faces : Array[(String, @brep.Sheet, Bool)] = [
      ("lower", bottom, false),
      ("upper", Bound(Net(s.placed(@solid.translation(z))), [rim]), true),
    ]
    for i, c in bottom.face().wires[0] {
      guard c is Rational(net, _, _) else { fail("expected a lifted edge") }
      faces.push(("wall" + i.to_string(), Extrude(net, z), false))
    }
    return @brep.construct("crown", Sewn(faces)).body()
  }
  @brep.construct(
    "crown",
    Sewn([
      ("bottom", Bound(Net(s), [loop_]), false),
      ("top", Bound(Net(s.placed(@solid.translation(z))), [loop_]), true),
      ("left", Extrude(p.iso(0), z), true),
      ("right", Extrude(p.iso(1), z), false),
      ("front", Extrude(p.transpose().iso(0), z), false),
      ("back", Extrude(p.transpose().iso(1), z), true),
    ]),
  ).body()
}

///|
test "different margins on a coupled rational crown require the entire retained net" {
  let a = extended_crown(0, 0.9, 0.15, 1)
  let b = extended_crown(0.1, 1, 0, 0.85)
  let changed = extended_crown(0.1, 1, 0, 0.85, lift=3)
  for copy in [b, changed] {
    sheet_close(a.properties().volume_mm3, copy.properties().volume_mm3)
  }
  assert_eq(a.sheet_correspondence(b).length(), 6)
  assert_eq(b.sheet_correspondence(a).length(), 6)
  assert_true(
    (Some(a.sheet_correspondence(changed)) catch { _ => None }) is None,
  )
}

///|
test "recover a slanted rational rim with an interior UV extremum on a coupled crown" {
  let a = extended_crown(0, 0.9, 0.15, 1, oblique=true)
  let b = extended_crown(0.1, 1, 0, 0.85, oblique=true)
  sheet_close(a.properties().volume_mm3, b.properties().volume_mm3)
  assert_eq(a.sheet_correspondence(b).length(), 6)
  assert_eq(b.sheet_correspondence(a).length(), 6)
  let changed = extended_crown(0.1, 1, 0, 0.85, oblique=true, weight=0.72)
  assert_true(
    (Some(a.sheet_correspondence(changed)) catch { _ => None }) is None,
  )
}

///|
// A second CAD writer fits the space curve with unequal cubic spans.
// Retain the original supports and edge incidences, but no UV records.
fn refit_crown(
  body : @brep.Body,
  split~ : Bool = false,
  speed~ : Double = 0.2,
  drift~ : Double = 0,
) -> @brep.Body raise {
  let edges = body.edges.map(e => {
    let c = e.curve
    guard c is Rational(net, _, _) && net.basis.degree == 8 else { return c }
    let ps = [c.at(0)]
    let mut a = 0.0
    for i in 1..<=96 {
      let x = i.to_double() / 96
      let b = x * (1 - speed + speed * x)
      let d = (b - a) / 3
      ps.push(c.at(a).add(c.derivative(a).scale(d)))
      ps.push(c.at(b).sub(c.derivative(b).scale(d)))
      ps.push(c.at(b))
      a = b
    }
    Trace(ps)
  })
  assert_eq(edges.filter(e => e is Trace(_)).length(), 2)
  let faces = body.faces.mapi((i, f) => {
    let loops = f.loops.map(w => {
      let wire = []
      for e in w {
        let c = edges[e.edge]
        let path = if e.forward { c } else { c.reverse() }
        if split && path is Trace(ps) {
          // Two new vertices. Neither end of the middle piece is
          // a vertex of the original solid.
          wire.push(@brep.Curve::Trace(ps[:97].to_owned()))
          wire.push(Trace(ps[96:193].to_owned()))
          wire.push(Trace(ps[192:].to_owned()))
        } else {
          wire.push(path)
        }
      }
      wire
    })
    let surface = if drift != 0 &&
      f.surface is Spline(s) &&
      s.u.degree == 2 &&
      s.v.degree == 2 {
      let net = s.net.map(r => r.copy())
      let p = net[1][1]
      net[1][1] = { ..p, weight: p.weight + drift, }
      @brep.Surface::Spline(@nurbs.surface(s.u, s.v, net))
    } else {
      f.surface
    }
    @brep.InputFace::{ entity: i + 1, surface, positive: f.positive, loops, }
  })
  @brep.sew(faces).body()
}

///|
test "a recropped crown survives independently fitted space curves in either direction" {
  let a = extended_crown(0, 0.9, 0.15, 1, oblique=true)
  let b = extended_crown(0.1, 1, 0, 0.85, oblique=true)
  let fit = refit_crown(b)
  assert_eq(b.sheet_correspondence(fit).length(), 6)
  assert_eq(a.sheet_correspondence(fit).length(), 6)
  assert_eq(fit.sheet_correspondence(a).length(), 6)
  let split = refit_crown(b, split=true)
  assert_eq(split.edges.length(), b.edges.length() + 4)
  assert_eq(a.sheet_correspondence(split).length(), 6)
  assert_eq(split.sheet_correspondence(a).length(), 6)
  let wrong = refit_crown(
    extended_crown(0.1, 1, 0, 0.85, oblique=true, weight=0.710005),
    split=true,
  )
  assert_true((Some(a.sheet_correspondence(wrong)) catch { _ => None }) is None)
  assert_true((Some(wrong.sheet_correspondence(a)) catch { _ => None }) is None)
}

///|
test "independent fits on both sides retain the oblique rim through a split" {
  let original = extended_crown(0, 0.9, 0.15, 1, oblique=true)
  let cropped = extended_crown(0.1, 1, 0, 0.85, oblique=true)
  let first = refit_crown(original, speed=-0.17)
  let split = refit_crown(cropped, split=true)
  let reference = original.properties()
  for part in [first, split] {
    let actual = part.properties()
    sheet_close(actual.area_mm2, reference.area_mm2)
    sheet_close(actual.volume_mm3, reference.volume_mm3)
    sheet_close(actual.centroid_mm.sub(reference.centroid_mm).length(), 0)
    for i, m in actual.inertia_mm5 {
      sheet_close(m, reference.inertia_mm5[i])
    }
  }
  assert_eq(first.sheet_correspondence(split).length(), 6)
  assert_eq(split.sheet_correspondence(first).length(), 6)
}

///|
test "independent fits also change the support weights inside tolerance" {
  let original = extended_crown(0, 0.9, 0.15, 1, oblique=true)
  let cropped = extended_crown(0.1, 1, 0, 0.85, oblique=true)
  let a = refit_crown(original, speed=-0.17, drift=-2.0e-9)
  let b = refit_crown(cropped, split=true, drift=3.0e-9)
  assert_eq(a.sheet_correspondence(b).length(), 6)
  assert_eq(b.sheet_correspondence(a).length(), 6)
  let changed = refit_crown(
    extended_crown(0.1, 1, 0, 0.85, oblique=true, weight=0.710005),
    split=true,
  )
  assert_true(
    (Some(a.sheet_correspondence(changed)) catch { _ => None }) is None,
  )
}
