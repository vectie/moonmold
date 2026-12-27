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
// A parameter-space curve on a plane lifts by an affine transform of
// the poles. Check the bounded edge against the lifted curve even if
// the file gives the 3D curve precedence.
fn Exchange::check_plane_curves(
  db : Exchange,
  link : Field,
  c : @brep.Curve,
) -> Unit raise {
  guard db.curve_record(link)
    is (
      "SURFACE_CURVE"
      | "SEAM_CURVE"
      | "INTERSECTION_CURVE",
      [_, _, Group(items), _],
    ) else {
    return
  }
  for item in items {
    if db.rows.get(item.id()) is Some([("PCURVE", [_, surface, rep])]) &&
      db.rows.get(surface.id()) is Some([("PLANE", [_, frame])]) &&
      db.args(rep, "DEFINITIONAL_REPRESENTATION") is [_, Group([uv]), _] &&
      db.curve_record(uv).0 == "B_SPLINE_CURVE_WITH_KNOTS" {
      let net = db.edge_spline(uv, plane=db.frame(frame))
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
