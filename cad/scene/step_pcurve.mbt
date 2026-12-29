///|
fn step_plane(o : @solid.Vec, n : @solid.Vec) -> @solid.Frame {
  let tangent = if n.x.abs() < 0.8 {
    @solid.v(1, 0, 0)
  } else {
    @solid.v(0, 1, 0)
  }
  let x = n.cross(tangent).unit()
  { origin: o, x, y: n.cross(x), z: n, }
}

///|
fn Step::pcurve(s : Step, surface : String, uv : String) -> String {
  let context = s.add(
    "(GEOMETRIC_REPRESENTATION_CONTEXT(2) PARAMETRIC_REPRESENTATION_CONTEXT() REPRESENTATION_CONTEXT('2D SPACE',''))",
  )
  let rep = s.add("DEFINITIONAL_REPRESENTATION('',(\{uv}),\{context})")
  s.add("PCURVE('',\{surface},\{rep})")
}

///|
// The tensor reader normalizes the knot ranges. Apply the very same
// affine maps to the UV poles. These coordinates have no length unit.
priv struct StepChart {
  id : Int32
  surface : @nurbs.Surface
  u : (Double, Double)
  v : (Double, Double)
}

///|
fn Exchange::chart(
  db : Exchange,
  link : Field,
  surface : @nurbs.Surface,
) -> StepChart raise {
  let id = link.id()
  // Count out the active interval [k_degree, k_control_count].
  // Exterior knots do not extend the p-curve's parameter range.
  fn range(
    counts : Array[Field],
    knots : Array[Field],
    degree : Int32,
  ) -> (Double, Double) raise {
    fn end(reverse : Bool) -> Double raise {
      let mut remaining = degree
      for i in 0..<counts.length() {
        let j = if reverse { counts.length() - 1 - i } else { i }
        remaining -= counts[j].real().to_int()
        if remaining < 0 {
          return knots[j].real()
        }
      }
      fail("Empty STEP knot range")
    }
    let lo = end(false)
    (lo, end(true) - lo)
  }
  for (key, args) in db.rows[id] {
    if key == "B_SPLINE_SURFACE_WITH_KNOTS" &&
      args is [.., Group(a), Group(b), Group(us), Group(vs), _] {
      return {
        id,
        surface,
        u: range(a, us, surface.u.degree),
        v: range(b, vs, surface.v.degree),
      }
    }
  }
  fail("Missing STEP surface knot ranges")
}

///|
fn StepChart::uv(q : StepChart, x : Double, y : Double) -> @solid.Vec {
  @solid.v((x - q.u.0) / q.u.1, (y - q.v.0) / q.v.1, 0)
}

///|
// Check the bounded edge against each associated p-curve on its
// incident face even when the file gives the 3D curve precedence.
fn Exchange::check_pcurves(
  db : Exchange,
  link : Field,
  c : @brep.Curve,
  chart : StepChart?,
) -> Unit raise {
  guard db.curve_record(link)
    is (
      "SURFACE_CURVE"
      | "SEAM_CURVE"
      | "INTERSECTION_CURVE",
      [_, basis, Group(items), _],
    ) else {
    return
  }
  // A Trace uses equal span durations internally. Keep the original
  // knot times while checking the two STEP representations.
  let edge = if c is Trace(_) {
    @brep.Curve::Rational(db.edge_spline(basis), 0, 1)
  } else {
    c
  }
  for item in items {
    if db.rows.get(item.id()) is Some([("PCURVE", [_, surface, rep])]) &&
      db.args(rep, "DEFINITIONAL_REPRESENTATION") is [_, Group([uv]), _] &&
      db.curve_record(uv).0 == "B_SPLINE_CURVE_WITH_KNOTS" {
      if chart is Some(q) && surface.id() == q.id {
        let path = db.edge_spline(uv, space=Parametric(q))
        // Some writers fit an independent piecewise cubic on the face.
        if db.rows[uv.id()] is [("B_SPLINE_CURVE_WITH_KNOTS", _)] &&
          path.basis.degree == 3 &&
          path.poles.length() > 4 {
          if fitted_pcurve(q.surface, path, edge) {
            continue
          }
        }
        guard edge.matches_pcurve(q.surface, path) else {
          fail(
            "Inconsistent STEP p-curve #" +
            item.id().to_string() +
            " on surface #" +
            q.id.to_string(),
          )
        }
        continue
      }
      guard db.rows.get(surface.id()) is Some([("PLANE", [_, frame])]) else {
        continue
      }
      let net = db.edge_spline(uv, space=Planar(db.frame(frame)))
      let samples = c_sample_parameters(edge)
      for t in samples {
        let p = edge.at(t)
        if net.at(t).point.sub(p).length() > 1.0e-7 &&
          net.at(net.project(p)).point.sub(p).length() > 1.0e-7 {
          fail("Inconsistent STEP plane p-curve")
        }
      }
    }
  }
}

///|
// Sample both partitions and project locally to account for different
// speeds. A fitted UV is a consistency check on import only. Never use
// these samples to recover references or replace an engineering edge.
fn fitted_pcurve(
  s : @nurbs.Surface,
  uv : @nurbs.Curve,
  edge : @brep.Curve,
) -> Bool {
  // Surface.at clamps its arguments. Do not let an off-chart fit
  // appear to lie on a boundary because of that clamp.
  guard uv.poles.all(p => {
    p.point.x >= -1.0e-11 &&
    p.point.x <= 1 + 1.0e-11 &&
    p.point.y >= -1.0e-11 &&
    p.point.y <= 1 + 1.0e-11
  }) else {
    return false
  }
  fn lifted(t : Double) -> (@solid.Vec, @solid.Vec) {
    let j = uv.at(t)
    let f = s.at(j.point.x, j.point.y)
    (f.point, f.du.scale(j.tangent.x).add(f.dv.scale(j.tangent.y)))
  }
  fn spatial(t : Double) -> (@solid.Vec, @solid.Vec) {
    (edge.at(t), edge.derivative(t))
  }
  for t in [0.0, 1.0] {
    guard lifted(t).0.sub(edge.at(t)).length() <= 1.0e-7 else { return false }
  }
  fn follows(
    ts : Array[Double],
    from : (Double) -> (@solid.Vec, @solid.Vec),
    to : (Double) -> (@solid.Vec, @solid.Vec),
  ) {
    let mut last = 0.0
    for i in 1..<ts.length() {
      let a = ts[i - 1]
      let b = ts[i]
      for k in 1..<=6 {
        let t = if k == 6 { b } else { a + (b - a) * k.to_double() / 6 }
        let p = from(t).0
        let mut u = t
        for _ in 0..<8 {
          let (x, d) = to(u)
          let r = p.sub(x)
          if r.length() <= 1.0e-10 || d.dot(d) == 0 {
            break
          }
          u = (u + r.dot(d) / d.dot(d)).max(0).min(1)
        }
        guard u >= last && p.sub(to(u).0).length() <= 1.0e-6 else {
          return false
        }
        last = u
      }
    }
    true
  }
  let stops = if edge is Rational(net, a, b) {
    net.basis.breaks().filter(t => t > a && t < b).map(t => (t - a) / (b - a))
  } else {
    []
  }
  follows(uv.basis.breaks(), lifted, spatial) &&
  follows([0.0] + stops + [1.0], spatial, lifted)
}

///|
fn c_sample_parameters(c : @brep.Curve) -> Array[Double] {
  let ts = [0.0]
  if c is Rational(net, a, b) {
    for (u, w, _) in net.spans(a, b) {
      for i in 1..<=4 {
        ts.push(u + (w - u) * i.to_double() / 4)
      }
    }
  } else {
    for i in 1..<=8 {
      ts.push(i.to_double() / 8)
    }
  }
  ts
}

///|
// For a bored or tapered wall STEP measures U in radians and V along
// the axis. A sphere uses longitude and latitude. Fit at the writer's actual 3D knot times. Unwrap each
// new angle near the last accepted point, including across the seam.
fn wall_pcurve(
  edge : @brep.Curve,
  frame : @solid.Frame,
  radius : Double,
  slope : Double,
  sphere~ : Bool = false,
) -> @nurbs.Curve? {
  let to_frame = frame.inverse()
  let period = 2.0 * @math.PI
  fn uv(t : Double, near : Double) -> @solid.Vec {
    let q = to_frame.point(edge.at(t))
    let a = @math.atan2(q.y, q.x)
    let y = if sphere {
      @math.atan2(q.z, (q.x * q.x + q.y * q.y).sqrt())
    } else {
      q.z
    }
    v(a + ((near - a) / period).round() * period, y, 0)
  }
  fn lift(r : @solid.Vec) {
    let (d, z) = if sphere {
      (radius * @math.cos(r.y), radius * @math.sin(r.y))
    } else {
      (radius + slope * r.y, r.y)
    }
    frame.point(v(d * @math.cos(r.x), d * @math.sin(r.x), z))
  }
  timed_pcurve(edge, uv, lift)
}

///|
// A straight UV interval may run along a line or conic with the wrong
// speed. Preserve the spatial primitive and follow its own parameter.
fn iso_pcurve(edge : @brep.Curve, surface : @nurbs.Surface) -> @nurbs.Curve? {
  let source = if edge is Line(_, _) {
    edge.exchange_pcurve(surface)
  } else {
    edge.sheet_pcurve(surface)
  }
  guard source is Some(line) && line.basis.degree == 1 else { return source }
  let a = line.at(0).point
  let b = line.at(1).point
  let fixed_u = a.x == b.x
  guard fixed_u || a.y == b.y else { return source }
  let iso = if fixed_u {
    surface.iso(a.x)
  } else {
    surface.transpose().iso(a.y)
  }
  if edge is Line(_, _) {
    let x = if fixed_u { a.y } else { a.x }
    let y = if fixed_u { b.y } else { b.x }
    if uniform_line(edge, iso, x, y) {
      return source
    }
    // A ruled side may connect two rails with different weights.
    // Its straight generator advances by w1*t / ((1-t)*w0+t*w1).
    // Swapping the restricted endpoint weights gives its exact
    // inverse, including when the edge runs backwards.
    if iso.spans(x, y) is [(_, _, [left, right])] &&
      left.point.sub(edge.at(0)).length() <= 1.0e-9 &&
      right.point.sub(edge.at(1)).length() <= 1.0e-9 {
      let inverse = @nurbs.curve(@nurbs.bezier(1), [
        { point: a, weight: right.weight, },
        { point: b, weight: left.weight, },
      ]) catch {
        _ => return None
      }
      return Some(inverse)
    }
  }
  fn uv(t : Double, _near : Double) {
    if t == 0 {
      return a
    }
    if t == 1 {
      return b
    }
    let x = iso.project(edge.at(t))
    if fixed_u {
      v(a.x, x, 0)
    } else {
      v(x, a.y, 0)
    }
  }
  let path = timed_pcurve(edge, uv, pt => surface.at(pt.x, pt.y).point)
  guard path is Some(p) && edge.matches_pcurve(surface, p) else {
    return source
  }
  Some(p)
}

///|
fn timed_pcurve(
  edge : @brep.Curve,
  uv : (Double, Double) -> @solid.Vec,
  lift : (@solid.Vec) -> @solid.Vec,
) -> @nurbs.Curve? {
  let knots = Array::make(4, 0.0)
  let poles : Array[@nurbs.Pole] = []
  let tolerance = if edge is (Arc(_, _, _, _) | Line(_, _)) {
    1.0e-9
  } else {
    9.0e-8
  }
  fn span(
    lo : Double,
    hi : Double,
    a : @solid.Vec,
    depth : Int32,
  ) -> @solid.Vec raise {
    let h = (hi - lo) / 3
    let m = uv(lo + h, a.x)
    let n = uv(hi - h, m.x)
    let b = uv(hi, n.x)
    let p = m
      .scale(3)
      .sub(n.scale(1.5))
      .add(b.scale(1.0 / 3))
      .sub(a.scale(5.0 / 6))
    let q = n
      .scale(3)
      .sub(m.scale(1.5))
      .add(a.scale(1.0 / 3))
      .sub(b.scale(5.0 / 6))
    let path = @brep.Curve::Bezier(a, p, q, b)
    for k in 0..<=12 {
      let t = k.to_double() / 12
      let r = path.at(t)
      if lift(r).sub(edge.at(lo + (hi - lo) * t)).length() > tolerance {
        guard depth > 0 && k > 0 && k < 12 else {
          fail("Unresolved wall parameter curve")
        }
        let mid = (lo + hi) / 2
        let split = span(lo, mid, a, depth - 1)
        return span(mid, hi, split, depth - 1)
      }
    }
    for point in [p, q, b] {
      poles.push({ point, weight: 1, })
    }
    knots.append(Array::make(3, hi))
    b
  }
  try {
    let mut a = uv(0, uv(0.5, @math.PI).x)
    poles.push({ point: a, weight: 1, })
    match edge {
      Rational(net, start, end) =>
        for (lo, hi, _) in net.spans(start, end) {
          a = span(lo, hi, a, 12)
        }
      Line(_, _) | Arc(_, _, _, _) | Bezier(_, _, _, _) =>
        ignore(span(0, 1, a, 12))
      _ => return None
    }
    knots.push(1)
    Some(@nurbs.curve(@nurbs.basis(3, knots), poles))
  } catch {
    _ => None
  }
}

///|
// Compare X(t) with W(t) times the line on each directed knot span.
// Elevating the numerator once puts the two in the same basis.
fn uniform_line(
  edge : @brep.Curve,
  iso : @nurbs.Curve,
  a : Double,
  b : Double,
) -> Bool {
  for (lo, hi, row) in iso.spans(a, b) {
    let p = edge.at(lo)
    let q = edge.at(hi)
    let n = row.length()
    for k in 0..<=n {
      let left = row[k.min(n - 1)]
      let right = row[(k - 1).max(0)]
      let u = (n - k).to_double() * left.weight
      let v = k.to_double() * right.weight
      let diff = left.point.sub(p).scale(u).add(right.point.sub(q).scale(v))
      guard diff.length() <= 1.0e-9 * (u + v) else { return false }
    }
  }
  true
}
