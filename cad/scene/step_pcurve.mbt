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
  fn range(knots : Array[Field]) -> (Double, Double) raise {
    let lo = knots[0].real()
    (lo, knots[knots.length() - 1].real() - lo)
  }
  for (key, args) in db.rows[id] {
    if key == "B_SPLINE_SURFACE_WITH_KNOTS" &&
      args is [.., Group(us), Group(vs), _] {
      return { id, surface, u: range(us), v: range(vs), }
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
  for item in items {
    if db.rows.get(item.id()) is Some([("PCURVE", [_, surface, rep])]) &&
      db.args(rep, "DEFINITIONAL_REPRESENTATION") is [_, Group([uv]), _] &&
      db.curve_record(uv).0 == "B_SPLINE_CURVE_WITH_KNOTS" {
      if chart is Some(q) && surface.id() == q.id {
        let path = db.edge_spline(uv, space=Parametric(q))
        // Some writers fit an independent piecewise cubic on the face.
        // Trace gives every span equal time. Use the file's original
        // knot spacing for comparison before discarding the fitted UV.
        if db.rows[uv.id()] is [("B_SPLINE_CURVE_WITH_KNOTS", _)] &&
          path.basis.degree == 3 &&
          path.poles.length() > 4 {
          let edge = if c is Trace(_) {
            @brep.Curve::Rational(db.edge_spline(basis), 0, 1)
          } else {
            c
          }
          if fitted_pcurve(q.surface, path, edge) {
            continue
          }
        }
        guard c.matches_pcurve(q.surface, path) else {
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
      let samples = c_sample_parameters(c)
      for t in samples {
        let p = c.at(t)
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
