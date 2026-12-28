///|
// The centre circle projects to an ellipse. Its two signed offsets
// are generally non-rational. Parameterize one quadrant from the
// minor-radius plane where the eye is perpendicular to the radius.
priv struct RingView {
  origin : Vec
  x : Vec
  y : Vec
  z : Vec
  eye : Vec
  major : Double
  offset : Double
  axial : Double
  flat : Double
}

///|
fn RingView::g(r : RingView, a : Double) -> Double {
  let d = r.flat * @math.sin(a)
  r.axial * r.axial + d * d
}

///|
// The normal lies in the meridian and is perpendicular to the eye.
// It rotates in the image plane with angular speed axial / g.
fn RingView::jet(r : RingView, a : Double) -> (Vec, Vec) {
  let c = @math.cos(a)
  let s = @math.sin(a)
  let u = r.x.scale(c).add(r.y.scale(s))
  let du = r.y.scale(c).sub(r.x.scale(s))
  let g = r.g(a)
  let n = u.scale(r.axial).sub(r.z.scale(r.flat * s)).scale(1 / g.sqrt())
  let spin = r.eye.dot(r.x.cross(r.y)) / g
  (
    r.origin.add(u.scale(r.major)).add(n.scale(r.offset)),
    du.scale(r.major).add(r.eye.cross(n).scale(r.offset * spin)),
  )
}

///|
// On [a,b] in this quadrant g >= g(a). Bound the first three
// derivatives of g divided by g, then those of angular speed p.
// For a unit normal N the norm of N'''' is bounded by
// p^4 + 6 p² |p'| + 3 p'² + 4 p |p''| + |p'''|.
fn RingView::fourth_bound(r : RingView, a : Double) -> Double {
  let g = r.g(a)
  let p = r.axial / g
  let q = 2.0 * r.flat.abs() / g.sqrt()
  let w = 2.0 * r.flat * r.flat / g
  let d1 = p * q
  let d2 = p * (2 * q * q + w)
  let d3 = p * (6 * q * q * q + 6 * q * w + 4 * q)
  r.major +
  r.offset.abs() *
  (p * p * p * p + 6 * p * p * d1 + 3 * d1 * d1 + 4 * p * d2 + d3)
}

///|
// Hermite remainder <= max |P''''| (b-a)^4 / 384. The trace supplies
// image intersections and paper strokes. Visibility rays originate
// on the analytic contour at the corresponding angle.
fn RingView::trace(
  r : RingView,
  start : Double,
  end : Double,
  add : (Curve, (Double) -> Vec) -> Unit,
) -> Unit raise {
  let angles = [start]
  let poles = [r.jet(start).0]
  fn fit(a : Double, b : Double, depth : Int32) -> Unit raise {
    let w = b - a
    if r.fourth_bound(a) * w * w * w * w > 384 * EPS / 4 {
      guard depth < 60 else { fail("Unresolved torus contour") }
      let m = (a + b) / 2
      fit(a, m, depth + 1)
      fit(m, b, depth + 1)
      return
    }
    let (p, dp) = r.jet(a)
    let (q, dq) = r.jet(b)
    poles.append([p.add(dp.scale(w / 3)), q.sub(dq.scale(w / 3)), q])
    angles.push(b)
  }
  fit(start, end, 0)
  add(Trace(poles), t => {
    let n = angles.length() - 1
    let u = t * n.to_double()
    let i = u.floor().to_int().min(n - 1)
    r.jet(angles[i] + (angles[i + 1] - angles[i]) * (u - i.to_double())).0
  })
}

///|
// Restrict the directional derivative of the implicit torus quartic
// to each trim. The homogeneous weight keeps rational trims exact.
fn Domain::ring_contours(
  d : Domain,
  f : Frame,
  major : Double,
  tube : Double,
  eye : Vec,
  add : (Curve, (Double) -> Vec) -> Unit,
) -> Unit raise {
  let z = if f.z.dot(eye) > 0 { f.z } else { f.z.scale(-1) }
  let axial = eye.dot(z)
  let flat = eye.cross(z).length()
  let x = eye.cross(z).unit()
  let y = z.cross(x)
  let stops = [0.0, @math.PI / 2]
  for wire in d.patch.loops {
    for edge in wire {
      let hits = edge.polynomial_roots(p => {
        let w2 = p.weight.square()
        let u = p.relative(f.origin, x)
        let v = p.relative(f.origin, y)
        let h = p.relative(f.origin, z)
        let a = u
          .square()
          .plus(v.square())
          .plus(h.square())
          .plus(w2.scale(major * major - tube * tube))
        a
        .times(p.relative(f.origin, eye))
        .plus(v.times(w2).scale(-2 * major * major * flat))
      })
      hits.push(0)
      for t in hits {
        let q = edge.at(t).sub(f.origin)
        stops.push(@math.atan2(q.dot(y).abs(), q.dot(x).abs()))
      }
    }
  }
  // The two remaining ray roots coincide at a double tangent.
  // One reaches zero at a cusp. Both events can occur inside a
  // single quadrant of the inner contour, away from any trim.
  for h in [tube / (major * axial), @math.pow(tube * axial / major, 1.0 / 3)] {
    if h > axial && h < 1 {
      stops.push(@math.asin(((h - axial) * (h + axial)).sqrt() / flat))
    }
  }
  stops.sort()
  for sx in [-1.0, 1] {
    for sy in [-1.0, 1] {
      for offset in [-tube, tube] {
        let r : RingView = {
          origin: f.origin,
          x: x.scale(sx),
          y: y.scale(sy),
          z,
          eye,
          major,
          offset,
          axial,
          flat: flat * sy,
        }
        for i in 1..<stops.length() {
          let a = stops[i - 1]
          let b = stops[i]
          if b <= a || near(r.jet(a).0, r.jet(b).0) {
            continue
          }
          let mid = r.jet((a + b) / 2).0
          if d.contains(mid) || d.border(mid) {
            r.trace(a, b, add)
          }
        }
      }
    }
  }
}

///|
// A contour ray already has a double root at zero. Deflate it
// before deciding whether another part of the same ring blocks it.
// Solving the unmodified quartic near zero gives false self-hits.
fn Domain::ring_blocks(
  d : Domain,
  f : Frame,
  major : Double,
  p : Vec,
  eye : Vec,
) -> Bool {
  let u = p.sub(f.origin)
  let radius = u.cross(f.z).length()
  let flat = eye.cross(f.z).length()
  let disc = major * (major * flat * flat - radius)
  if disc < -1.0e-13 * major * major {
    return false
  }
  let b = u.dot(eye)
  let root = disc.max(0).sqrt()
  for t in [-2.0 * (b + root), -2.0 * (b - root)] {
    if t > EPS {
      let q = p.add(eye.scale(t))
      if d.contains(q) || d.border(q) {
        return true
      }
    }
  }
  false
}
