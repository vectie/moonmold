///|
// On both supports the curved boundary lies inside the natural
// parameter rectangle. Each neighbouring wall also uses that curve.
fn shared_view_panel(right : Bool) -> Body raise {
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
  let start = if right { 0.5 } else { 0.0 }
  let edges = natural_perimeter().edges.map(c => {
    @nurbs.curve(
      c.basis,
      c.poles.map(p => { ..p, point: v(start + p.point.x / 2, p.point.y, 0), }),
    )
  })
  let face = Sheet::Bound(Net(s), [{ name: "panel", outer: true, edges, }])
  construct(if right { "right" } else { "left" }, SheetSkin(face, -0.1, 0.001)).body()
}

///|
test "a shared spline trim stays visible except behind a third body" {
  let a = shared_view_panel(false)
  let b = shared_view_panel(true)
  let plate = block("screen", 4, 2, 1)
    .transform(@solid.translation(v(-2, 3, 3)))
    .body()
  for bodies in [[a, b, plate], [b, a, plate]] {
    let spans = visibility(bodies, v(0, 0, 1))
    for i in [0, 1] {
      guard bodies[i].edges.search_by(e => near(e.curve.at(0.5), v(0.5, 4, 0)))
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
test "five agreeing probe stations do not certify a shared trim" {
  let body = shared_view_panel(false)
  guard body.edges.search_by(e => near(e.curve.at(0.5), v(0.5, 4, 0)))
    is Some(index) else {
    fail("Missing trim")
  }
  let edge = body.edges[index]
  let face = body.patch(body.faces[edge.faces[0]])
  let c = edge.curve
  assert_true(c.follows_trim(face))
  assert_true(c.reverse().follows_trim(face))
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
