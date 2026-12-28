///|
// A chart on the first support and a transverse coordinate on the
// second. The second chart may have a different basis and placement.
priv struct SectionField {
  net : @nurbs.Surface
  other : Surface
  axis : Vec
  common : Bool
}

///|
fn SectionField::new(
  net : @nurbs.Surface,
  other : Surface,
  common~ : Bool = false,
) -> SectionField raise {
  let axis = match other {
    Spline(b) =>
      try {
        graph_grid(b)
        v(0, 0, 1)
      } catch {
        _ => b.at(0.5, 0.5).normal()
      }
    _ => v(0, 0, 1)
  }
  { net, other, axis, common, }
}

///|
// Intersect a line parallel to axis with the second chart. Outside
// the chart continue its boundary tangent plane for bracketing only.
// Actual endpoints and retained intervals must lie on both domains.
fn transverse(s : @nurbs.Surface, axis : Vec, p : Vec) -> (Double, Vec) raise {
  let mut x = 0.5
  let mut y = 0.5
  for _ in 0..<24 {
    let f = s.at(x, y)
    let d = p.sub(f.point)
    let n = f.du.cross(f.dv)
    let det = n.dot(axis)
    guard det > 1.0e-10 * n.length() else {
      fail("Folded transverse spline chart")
    }
    let u = (x + d.cross(f.dv).dot(axis) / det).max(0).min(1)
    let t = (y + f.du.cross(d).dot(axis) / det).max(0).min(1)
    if (u - x).abs() + (t - y).abs() < 1.0e-13 {
      return (d.dot(n) / det, n.scale(1 / det))
    }
    x = u
    y = t
  }
  fail("Unresolved transverse spline chart")
}

///|
fn SectionField::value(g : SectionField, uv : Vec) -> (Double, Vec) raise {
  let a = g.net.at(uv.x, uv.y)
  let p = a.point
  let (h, n) = match g.other {
    Spline(b) if g.common => {
      let q = b.at(uv.x, uv.y)
      return (
        p.sub(q.point).dot(g.axis),
        v(a.du.sub(q.du).dot(g.axis), a.dv.sub(q.dv).dot(g.axis), 0),
      )
    }
    Spline(b) => transverse(b, g.axis, p)
    Plane(o, m) => (p.sub(o).dot(m), m)
    Sphere(f, r) => {
      let d = p.sub(f.origin)
      (d.length() - r, if d.length() > EPS { d.unit() } else { f.x })
    }
    Cylinder(f, r) | Cone(f, r, _) | Torus(f, r, _) => {
      let d = p.sub(f.origin)
      let z = d.dot(f.z)
      let radial = d.sub(f.z.scale(z))
      let u = if radial.length() > EPS { radial.unit() } else { f.x }
      match g.other {
        Cone(_, _, k) => (radial.length() - r - k * z, u.sub(f.z.scale(k)))
        Torus(_, _, t) => {
          let q = d.sub(u.scale(r))
          (q.length() - t, if q.length() > EPS { q.unit() } else { u })
        }
        _ => (radial.length() - r, u)
      }
    }
    Extrusion(_, _) => fail("Unsupported spline and swept wall section")
  }
  (h, v(a.du.dot(n), a.dv.dot(n), 0))
}

///|
fn SectionField::root(
  g : SectionField,
  a : Vec,
  b : Vec,
  start : Double,
) -> Vec raise {
  let mut lo = a
  let mut hi = b
  for _ in 0..<48 {
    let m = lo.add(hi).scale(0.5)
    let h = g.value(m).0
    if h.abs() < 1.0e-12 {
      return m
    }
    if start * h > 0 {
      lo = m
    } else {
      hi = m
    }
  }
  lo.add(hi).scale(0.5)
}

///|
// Correct an interpolated UV point along the local gradient. The
// tangent is perpendicular to that gradient in the parameter plane.
fn SectionField::correct(g : SectionField, seed : Vec) -> Vec raise {
  let mut q = seed
  for _ in 0..<12 {
    let (h, n) = g.value(q)
    guard n.length() > 1.0e-9 else { fail("Singular freeform section") }
    if h.abs() < 1.0e-11 {
      // A small height residual can still put this shared endpoint
      // outside both child fits. Subdivision cannot move it later.
      let f = g.net.at(q.x, q.y)
      let step = f.du.scale(n.x).add(f.dv.scale(n.y)).length() * h.abs()
      if step <= EPS * n.dot(n) / 2 {
        return q
      }
    }
    q = q.sub(n.scale(h / n.dot(n)))
    guard q.x >= 0 && q.x <= 1 && q.y >= 0 && q.y <= 1 else {
      fail("Section left spline chart")
    }
  }
  fail("Unresolved freeform correction")
}

///|
fn SectionField::fit(
  g : SectionField,
  a : Vec,
  b : Vec,
  poles : Array[Vec],
  depth : Int32,
  nodes : Array[Saddle],
) -> Unit raise {
  let d = b.sub(a)
  fn handle(p : Vec) -> Vec raise {
    for node in nodes {
      if p == node.uv {
        let toward = if p == a { d } else { d.scale(-1) }
        let mut ray = node.rays[0]
        for r in node.rays {
          if r.dot(toward) > ray.dot(toward) {
            ray = r
          }
        }
        guard ray.dot(toward) > 0.8 * d.length() else {
          fail("Ambiguous crossing tangent")
        }
        return ray.scale(d.dot(d) / (3 * ray.dot(d)))
      }
    }
    let grad = g.value(p).1
    let t = v(-grad.y, grad.x, 0)
    guard t.dot(d).abs() > 1.0e-10 * t.length() * d.length() else {
      fail("Unresolved section fold")
    }
    t.scale(d.dot(d) / (3 * t.dot(d)))
  }
  fn lift(p : Vec, t : Vec) -> Vec {
    let f = g.net.at(p.x, p.y)
    f.point.add(f.du.scale(t.x)).add(f.dv.scale(t.y))
  }
  let u = handle(a)
  let w = handle(b).scale(-1)
  let uv = Curve::Bezier(a, a.add(u), b.add(w), b)
  let p = g.net.at(a.x, a.y).point
  let q = g.net.at(b.x, b.y).point
  let x = lift(a, u)
  let y = lift(b, w)
  let c = Curve::Bezier(p, x, y, q)
  for t in [0.5, 0.25, 0.75, 0.125, 0.375, 0.625, 0.875] {
    let r = uv.at(t)
    let sample = g.net.at(r.x, r.y)
    let (h, n) = g.value(r)
    let lift_error = sample.point.sub(c.at(t)).length()
    // A small separation of near-tangent supports can still put the
    // trim far from its intersection. Lift the first Newton correction
    // into model space and bound it independently of chart scaling.
    let movement = sample.du.scale(n.x).add(sample.dv.scale(n.y)).length() *
      h.abs()
    if lift_error + h.abs() > EPS / 16 ||
      movement > (EPS - lift_error) * n.dot(n) {
      guard depth < 16 else { fail("Unresolved spline section tolerance") }
      let m = g.correct(uv.at(0.5))
      g.fit(a, m, poles, depth + 1, nodes)
      g.fit(m, b, poles, depth + 1, nodes)
      return
    }
  }
  guard poles.length() + 3 <= 3073 else {
    fail("Section exceeds STEP trim capacity")
  }
  poles.append([x, y, q])
}
