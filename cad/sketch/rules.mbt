///|
fn State::errors(s : State, r : Rule) -> Array[Double] raise {
  let { kind, a, b, axis, value: x, } = r
  let one = kind is (Length | Radius | Diameter)
  guard a > 0 &&
    (if one { b == 0 } else { b > 0 }) &&
    (if kind is Symmetry { axis > 0 } else { axis == 0 }) else {
    fail("Check constraint references")
  }
  match kind {
    Angle => {
      guard x.abs() <= 180 else { fail("Use an angle from −180 to 180") }
    }
    Offset => {
      guard x.abs() <= 20000 else { fail("Check signed offset") }
    }
    Length | Radius | Diameter | Distance => {
      guard x > 0 && x <= 20000 else { fail("Check sketch dimension") }
    }
    _ => {
      guard x == 0 else { fail("Unexpected constraint dimension") }
    }
  }
  fn pair(d : Vec) -> Array[Double] {
    [d.x, d.y]
  }
  match kind {
    Curvature => {
      // Ordered cubic joins. Tangency uses the signed turn and curvature
      // uses dP × ddP / |dP|³, independent of the two parameter speeds.
      guard s.shape(a) is Cubic(_, p, q, r) &&
        s.shape(b) is Cubic(j, k, l, _) &&
        r == j else {
        fail("Join the end of one cubic to the start of the next")
      }
      let u = s.point(r).sub(s.point(q))
      let w = s.point(k).sub(s.point(r))
      let n = u.length().min(w.length())
      guard n > 1.0e-7 else { fail("Separate endpoint handles") }
      let first = u.unit().cross(s.point(p).sub(s.point(q))).z / u.dot(u)
      let second = w.unit().cross(s.point(l).sub(s.point(k))).z / w.dot(w)
      [
        n * @math.atan2(u.cross(w).z, u.dot(w)),
        n * n * (first - second) * 2 / 3,
      ]
    }
    Distance | Horizontal | Vertical | Coincident => {
      let d = s.point(b).sub(s.point(a))
      match kind {
        Distance => [d.length() - x]
        Horizontal => [d.y]
        Vertical => [d.x]
        _ => pair(d)
      }
    }
    Length => [s.line(a).1.length() - x]
    Radius | Diameter =>
      [s.round(a).1 * (if kind is Diameter { 2 } else { 1 }) - x]
    Equal =>
      if s.shape(a) is Line(_, _) {
        [s.line(a).1.length() - s.line(b).1.length()]
      } else {
        [s.round(a).1 - s.round(b).1]
      }
    Concentric | External | Internal => {
      let (p, u) = s.round(a)
      let (q, w) = s.round(b)
      if kind is Concentric {
        pair(q.sub(p))
      } else {
        [
          q.sub(p).length() -
          (if kind is External { u + w } else { (u - w).abs() }),
        ]
      }
    }
    TangentLeft | TangentRight => {
      let (p, d) = s.line(a)
      let (o, radius) = s.round(b)
      [
        left(d.unit()).dot(o.sub(p)) -
        (if kind is TangentLeft { radius } else { -radius }),
      ]
    }
    Midpoint => {
      let (p, d) = s.line(b)
      pair(s.point(a).sub(p.add(d.scale(0.5))))
    }
    Symmetry => {
      let (o, d) = s.line(axis)
      let p = s.point(a)
      let q = s.point(b)
      [left(d.unit()).dot(p.add(q).scale(0.5).sub(o)), d.unit().dot(q.sub(p))]
    }
    On | Offset => {
      let p = s.point(a)
      if s.shape(b) is Line(_, _) {
        let (q, d) = s.line(b)
        [left(d.unit()).dot(p.sub(q)) - x]
      } else {
        let (o, radius) = s.round(b)
        [p.sub(o).length() - radius - x]
      }
    }
    Angle | Parallel | Collinear | Perpendicular => {
      let (p, u) = s.line(a)
      let (q, w) = s.line(b)
      let scale = u.length().min(w.length())
      let c = u.unit().dot(w.unit())
      let z = u.unit().cross(w.unit()).z
      match kind {
        // Signed angular residuals can leave an exactly parallel seed
        // when a perpendicular constraint is first added (and vice versa).
        Parallel => [scale * @math.atan2(z, c.abs())]
        Collinear =>
          [scale * @math.atan2(z, c.abs()), left(u.unit()).dot(q.sub(p))]
        Perpendicular => [scale * @math.atan2(c, z.abs())]
        _ => {
          let theta = x * @math.PI / 180
          let co = @math.cos(theta)
          let si = @math.sin(theta)
          [scale * @math.atan2(z * co - c * si, c * co + z * si)]
        }
      }
    }
  }
}
