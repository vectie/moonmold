///|
// On both supports the curved boundary lies inside the natural
// parameter rectangle. Each neighbouring wall also uses that curve.
fn shared_view_panel(
  right : Bool,
  lo~ : Double = 0,
  hi~ : Double = 1,
  knot~ : Double? = None,
) -> Body raise {
  let net = [-4.0, 4.0].map(x => {
    [0.0, 4.0, 8.0].mapi((i, y) => @nurbs.Pole::{
      point: v(
        x + (if i == 1 { 1.0 } else { 0.0 }),
        y,
        if right {
          x * 0.2
        } else {
          0.0
        },
      ),
      weight: 1,
    })
  })
  let s = @nurbs.surface(@nurbs.bezier(1), @nurbs.bezier(2), net)
  let s = if knot is Some(t) { s.refine(along_u=false, knot=t) } else { s }
  let start = if right { 0.5 } else { 0.0 }
  let edges = natural_perimeter().edges.map(c => {
    @nurbs.curve(
      c.basis,
      c.poles.map(p => {
        ..p,
        point: v(start + p.point.x / 2, lo + (hi - lo) * p.point.y, 0),
      }),
    )
  })
  let face = Sheet::Bound(Net(s), [{ name: "panel", outer: true, edges, }])
  construct(if right { "right" } else { "left" }, SheetSkin(face, -0.1, 0.001)).body()
}

///|
test "a shared spline trim stays visible except behind a third body" {
  let a = shared_view_panel(false)
  let b = shared_view_panel(true)
  check_shared_screen(a, b)
}

///|
fn check_shared_screen(a : Body, b : Body) -> Unit raise {
  let plate = block("screen", 4, 2, 1)
    .transform(@solid.translation(v(-2, 3, 3)))
    .body()
  for bodies in [[a, b, plate], [b, a, plate]] {
    let spans = visibility(bodies, v(0, 0, 1))
    for i in [0, 1] {
      guard bodies[i].edges.search_by(e => {
          e.curve.parameter(v(0.5, 4, 0)) is Some(_)
        })
        is Some(index) else {
        fail("Missing curved trim")
      }
      let marks = spans.filter(e => e.body == i && e.edge == Some(index))
      assert_eq(marks.map(m => m.hidden), [false, true, false])
      let middle = marks[1]
      let p = middle.curve.at(middle.start)
      let q = middle.curve.at(middle.end)
      close(p.y.min(q.y), 3)
      close(p.y.max(q.y), 5)
    }
  }
}

///|
fn Curve::shared_path(c : Curve, other : Curve) -> Bool raise {
  let left = []
  let right = []
  for a in c.trim_spans() {
    for b in other.trim_spans() {
      a.common(b, left, right)
    }
  }
  trim_union(left) == [(0.0, 1.0)] && trim_union(right) == [(0.0, 1.0)]
}

///|
test "five agreeing probe stations do not certify a shared trim" {
  // The two rational edges agree at the five stations sampled by
  // same(). Only the second one makes an excursion in depth.
  fn edge_with_gap(h : Double) -> Curve raise {
    let samples = Array::makei(6, i => {
      let t = i.to_double() / 5
      v(t, t * t, h * t * (t - 0.25) * (t - 0.5) * (t - 0.75) * (t - 1))
    })
    let ps = bernstein_controls(samples).map(point => @nurbs.Pole::{
      point,
      weight: 1,
    })
    Rational(@nurbs.curve(@nurbs.bezier(5), ps), 0, 1)
  }
  let a = edge_with_gap(0)
  let b = edge_with_gap(1)
  assert_true(a.same(b))
  assert_false(a.shared_path(b))
}

///|
test "a small refit of a rational trim survives reversal but a displaced edge stays independent" {
  let a = skew_profile(0.54, 0)
  let edge = Curve::Rational(a, 0, 1)
  for h in [2.0e-9, 2.0e-8] {
    let poles = a.poles.map(p => { ..p, point: p.point.add(v(0, 0, h)), })
    let b = @nurbs.curve(a.basis, poles)
    for c in [Curve::Rational(b, 0, 1), Rational(b, 1, 0)] {
      assert_eq(edge.shared_path(c), h < EPS / 16)
    }
  }
}

///|
test "a transverse approach just short of a rim stays disjoint" {
  let s = @nurbs.surface(
    @nurbs.bezier(1),
    @nurbs.bezier(1),
    [0.0, 1.0].map(x => [0.0, 1.0].map(y => { point: v(x, y, 0), weight: 1, })),
  )
  fn segment(delta : Double) {
    Curve::Line(v(0.43, -1, 0.25 - delta), v(0.43, 0, -delta))
  }
  let c = segment(6.5e-11)
  assert_eq(c.spline_hits(s), [])
  assert_eq(c.reverse().spline_hits(s), [])
  assert_eq(segment(1.0e-8).spline_hits(s), [])
  let through = Curve::Line(v(0.43, 0.01, 0.25), v(0.43, 0.21, -0.25))
  assert_eq(through.spline_hits(s), [0.5])
}

///|
test "the projection bound preserves pairwise orientation on curved and folded charts" {
  for h in [0.0, 0.4, 2.0] {
    let s = @nurbs.surface(
      @nurbs.bezier(2),
      @nurbs.bezier(2),
      [0.0, 0.5, 1.0].map(x => {
        [0.0, 0.5, 1.0].map(y => {
          point: v(x + h * y * y, y + h * x * x, x * y),
          weight: 1 + x * y,
        })
      }),
    )
    let u = chart_directions(s).rays
    let w = chart_directions(s.transpose()).rays
    for
      axis in [
        v(0, 0, 1),
        v(0, 0, -1),
        v(1, -2, 0),
        v(0.25, -0.1, 1),
        v(0, 0, 1.0e-10),
      ] {
      let sign = if u[0].cross(w[0]).dot(axis) > 0 { 1.0 } else { -1.0 }
      let expected = u.all(a => {
        w.all(b => sign * a.cross(b).dot(axis) > 1.0e-10)
      })
      assert_eq(injective_projection(s, axis), expected)
    }
  }
}

///|
test "a knot added to one panel leaves the visible intervals unchanged" {
  check_shared_screen(
    shared_view_panel(false),
    shared_view_panel(true, knot=Some(0.57)),
  )
}

///|
test "the shorter trim is contained in the other panel" {
  check_shared_screen(
    shared_view_panel(false),
    shared_view_panel(true, lo=0.25, hi=0.75),
  )
}

///|
test "the shared interval can end inside both independently refined panels" {
  let a = shared_view_panel(false, hi=0.875, knot=Some(0.36))
  let b = shared_view_panel(true, lo=0.25, knot=Some(0.57))
  check_shared_screen(a, b)
  // Move the screen to the unmatched portion. Only A is under it.
  let screen = block("outboard", 4, 1, 1)
    .transform(@solid.translation(v(-2, 0.5, 3)))
    .body()
  let spans = visibility([a, b, screen], v(0, 0, 1))
  for i, body in [a, b] {
    guard body.edges.search_by(e => e.curve.parameter(v(0.5, 4, 0)) is Some(_))
      is Some(k) else {
      fail("Missing curved trim")
    }
    let hidden = spans.filter(s => s.body == i && s.edge == Some(k) && s.hidden)
    if i == 0 {
      guard hidden is [span] else { fail("Expected one hidden interval") }
      let p = span.curve.at(span.start)
      let q = span.curve.at(span.end)
      close(p.y.min(q.y), 0.5)
      close(p.y.max(q.y), 1.5)
    } else {
      assert_true(hidden.is_empty())
    }
  }
}

///|
test "a clipped trace keeps unequal original cubic intervals after conversion" {
  let c = Curve::Trace([
    v(0, 0, 0),
    v(1, 1, 0),
    v(2, 1, 0),
    v(3, 0, 0),
    v(4, -1, 0),
    v(5, -1, 0),
    v(6, 0, 0),
  ])
  let tail = c.overlap_curve().trim(0.125, 0.75)
  for t in [0.0, 0.23, 0.5, 0.6, 0.79, 1.0] {
    assert_true(near(tail.at(t), c.at(0.125 + 0.625 * t)))
  }
  assert_true(c.shared_path(c.reverse()))
}

///|
test "unequal knots and projective speed preserve the directed overlap extent" {
  let basis = @nurbs.bezier(2)
  let ps = [v(0, 0, 0), v(1, 2, 0), v(2, 0, 0)]
  let a = @nurbs.curve(basis, ps.map(point => { point, weight: 1, })).insert(
    0.27,
  )
  let b = @nurbs.curve(
      basis,
      ps.mapi((i, point) => { point, weight: [1.0, 2, 4][i], }),
    )
    .elevate()
    .insert(0.6)
  let left = []
  let right = []
  for p in Curve::Rational(a, 0, 0.8).trim_spans() {
    for q in Curve::Rational(b, 1, 0.125).trim_spans() {
      p.common(q, left, right)
    }
  }
  guard trim_union(left) is [(x, y)] && trim_union(right) is [(u, w)] else {
    fail("Expected one shared interval")
  }
  // Parameter on A is 2t / (1+t) in terms of the parameter on B.
  close(x, 2.0 / 9 / 0.8)
  close(y, 1)
  close(u, (1.0 - 2.0 / 3) / 0.875)
  close(w, 1)
}

///|
test "a real depth change beyond a coincident run survives clipping and reversal" {
  let surface = @nurbs.surface(
    @nurbs.bezier(1),
    @nurbs.bezier(1),
    [0.0, 1.0].map(x => [0.0, 1.0].map(y => { point: v(x, y, 0), weight: 1, })),
  )
  // On the second span z = t(t-1/2), leaving the sheet at the
  // shared stop and crossing it again at global parameter 5/8.
  let curve = Curve::Rational(
    @nurbs.curve(
      @nurbs.basis(2, [0, 0, 0, 0.25, 0.25, 1, 1, 1]),
      [0.0, 0.125, 0.25, 0.625, 1.0].mapi((i, y) => {
        point: v(0.5, y, [0.0, 0.0, 0.0, -0.25, 0.5][i]),
        weight: 1,
      }),
    ),
    0,
    1,
  )
  for
    (edge, run, stop) in [
      (curve, (0.0, 0.25), 0.625),
      (curve.reverse(), (0.75, 1.0), 0.375),
    ] {
    let cuts = []
    edge.unshared_hits(surface, [run], cuts)
    assert_true(cuts.any(t => (t - stop).abs() < 1.0e-9))
    assert_true(
      cuts.all(t => t == run.0 || t == run.1 || (t - stop).abs() < 1.0e-9),
    )
  }
}

///|
test "a coplanar end edge can leave a corner or continue inside the adjacent cap" {
  let cap = @nurbs.surface(
    @nurbs.bezier(1),
    @nurbs.bezier(1),
    [-4.0, 0.0].map(x => [-0.1, 0.0].map(z => { point: v(x, 0, z), weight: 1, })),
  )
  let p = v(0, 0, 0)
  let outside = Curve::Line(p, v(4, 0, 0.8))
  assert_eq(outside.view_hits(Spline(cap)), [0.0])
  assert_eq(outside.reverse().view_hits(Spline(cap)), [1.0])
  let inside = Curve::Line(p, v(-2, 0, -0.05))
  assert_false(inside.leaves_corner(cap, 0))
  assert_false(inside.reverse().leaves_corner(cap, 1))
}

///|
test "a rounded support boundary blocks only a retained rim in front" {
  let s = @nurbs.surface(
    @nurbs.bezier(1),
    @nurbs.bezier(2),
    [-4.0, 4.0].map(x => {
      [0.0, 4.0, 8.0].mapi((i, y) => {
        point: v(x + (if i == 1 { 1.0 } else { 0.0 }), y, 0),
        weight: 1,
      })
    }),
  ).refine(along_u=false, knot=0.36)
  let patch : Patch = {
    surface: Spline(s),
    positive: true,
    loops: [spline_wire(s)],
    sources: ["panel"],
  }
  let d = patch.domain()
  let root = ViewCell::new(s, v(0, 0, 1))
  let q = s.at(0, 0.6874995831480747).point
  let p = q.add(v(-7.8e-14, 0, -0.1))
  assert_true(d.spline_blocks(root, p, false, _ => true))
  assert_false(d.spline_blocks(root, p, false, _ => false))
  assert_false(d.spline_blocks(root, p.add(v(0, 0, 0.2)), false, _ => true))
  assert_false(d.spline_blocks(root, p.add(v(-2.0e-9, 0, 0)), false, _ => true))
}

///|
test "a reversed overlap ending at a knot leaves exactly one outgoing span" {
  let k = 0.21428571428571436
  let net = @nurbs.curve(
    @nurbs.basis(1, [0, 0, k, 1, 1]),
    [v(0, 8, 0), v(0, 6.5, 0), v(0, 1, 0)].map(point => { point, weight: 1, }),
  )
  let c = Curve::Rational(net, 1, 0)
  let split = c.trim_spans()[0].hi
  assert_true(1.0 - split > k)
  let tail = c.trim_overlap(split, 1)
  assert_eq(tail.trim_spans().length(), 1)
  assert_eq(tail.at(0), v(0, 6.5, 0))
  assert_eq(c.trim_overlap(split - 1.0e-12, 1).trim_spans().length(), 2)
}
