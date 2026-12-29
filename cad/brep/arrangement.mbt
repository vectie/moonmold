///|
// Trim curves in the workplane. Source labels travel with the analytic
// subintervals and are never inferred from a tessellated contour.
priv struct Side {
  curve : Curve
  sources : Array[String]
}

///|
fn Side::reverse(s : Side) -> Side {
  { ..s, curve: s.curve.reverse(), }
}

///|
fn unique(keys : Array[String]) -> Array[String] {
  let result = []
  for k in keys {
    if !result.contains(k) {
      result.push(k)
    }
  }
  result.sort()
  result
}

///|
fn Curve::angle_at(c : Curve, p : Vec) -> Double {
  guard c is Arc(o, x, y, span) else { return -1 }
  let d = p.sub(o)
  let z = x.cross(y)
  let theta = @math.atan2(x.cross(d).dot(z), d.cross(y).dot(z))
  (if theta < -1.0e-12 { theta + 2 * @math.PI } else { theta }) / span
}

///|
fn Curve::extrema(
  c : Curve,
  d : Vec,
  bernstein~ : Bool = false,
) -> Array[Double] {
  let result = [0.0, 1.0]
  fn add(t : Double) {
    if t > 1.0e-12 && t < 1.0 - 1.0e-12 {
      result.push(t)
    }
  }
  match c {
    Rational(net, a, b) =>
      for (u, w, poles) in net.spans(a, b) {
        add(u)
        // Positive weights preserve monotonicity of ordered scalar
        // controls. This includes stationary span ends. Converting a
        // repeated endpoint to powers can invent extra nearby roots.
        let mut up = true
        let mut down = true
        for i in 1..<poles.length() {
          let delta = poles[i].point.sub(poles[i - 1].point).dot(d)
          if delta < 0 {
            up = false
          }
          if delta > 0 {
            down = false
          }
        }
        if up || down {
          continue
        }
        if bernstein && net.basis.degree > 3 {
          // Up to a positive factor the derivative of X/W is
          // X_right W_left - X_left W_right, with the first or
          // last pole removed from each Bernstein row. Preserve
          // stationary image bounds at the far end of long rows.
          let n = net.basis.degree
          let x = poles.map(q => q.point.sub(poles[0].point).dot(d) * q.weight)
          let weights = poles.map(q => q.weight)
          let r = bernstein_product(x[1:].to_owned(), weights[:n].to_owned())
          let l = bernstein_product(x[:n].to_owned(), weights[1:].to_owned())
          for t in station_roots(r.mapi((i, z) => z - l[i])) {
            add(u + t * (w - u))
          }
          continue
        }
        // Translation cancels from X′W − XW′. Remove it first so a
        // stationary end does not split again just before its knot.
        let p = homogeneous_span(
          poles.map(t => { ..t, point: t.point.sub(poles[0].point), }),
        )
        let x = Poly(p.coeff.map(q => q.dot(d)))
        for
          t in x
          .diff()
          .times(p.weight)
          .plus(p.weight.diff().times(x).scale(-1))
          .roots() {
          if t > 0 && t < 1 {
            add(u + t * (w - u))
          }
        }
      }
    Trace(poles) => {
      let n = poles.length() / 3
      for i in 0..<n {
        for t in span_at(poles, i).extrema(d) {
          if t < 1 {
            add((i.to_double() + t) / n.to_double())
          }
        }
      }
    }
    Line(_, _) => ()
    Arc(_, x, y, s) => {
      let angle = @math.atan2(y.dot(d), x.dot(d))
      for i in -1..<=3 {
        add((angle + i.to_double() * @math.PI) / s)
      }
    }
    Bezier(a, b, p, q) => {
      let u = b.sub(a).dot(d)
      let v = p.sub(b).dot(d)
      let w = q.sub(p).dot(d)
      let aa = u - 2 * v + w
      let bb = v - u
      if aa.abs() < 1.0e-14 {
        if bb.abs() > 1.0e-14 {
          add(-u / (2 * bb))
        }
      } else if bb * bb >= aa * u {
        let h = (bb * bb - aa * u).sqrt()
        add((-bb + h) / aa)
        add((-bb - h) / aa)
      }
    }
  }
  result.sort()
  result
}

///|
// On a monotone interval intersect a line using a bracketed root. The
// returned parameter always belongs to the authored curve.
fn Curve::root(
  c : Curve,
  a : Double,
  b : Double,
  n : Vec,
  k : Double,
) -> Double {
  let x = c.at(a).dot(n)
  let y = c.at(b).dot(n)
  if c is Line(_, _) {
    return a + (k - x) * (b - a) / (y - x)
  }
  let mut lo = a
  let mut hi = b
  for _ in 0..<56 {
    let t = (lo + hi) * 0.5
    if (c.at(t).dot(n) < k) == (x < y) {
      lo = t
    } else {
      hi = t
    }
  }
  (lo + hi) * 0.5
}

///|
fn Curve::parameter(c : Curve, p : Vec) -> Double? {
  let t = match c {
    Line(a, b) => {
      let d = b.sub(a)
      p.sub(a).dot(d) / d.dot(d)
    }
    Arc(_, _, _, _) => c.angle_at(p)
    Trace(poles) => {
      let n = poles.length() / 3
      for i in 0..<n {
        if span_at(poles, i).parameter(p) is Some(t) {
          return Some((i.to_double() + t) / n.to_double())
        }
      }
      return None
    }
    Bezier(_, _, _, _) | Rational(_, _, _) => {
      let a = c.at(0)
      if near(a, p) {
        return Some(0)
      }
      // A closed return has no chord. Try each axis so that a
      // stationary projection does not hide a regular point.
      let b = c.at(1)
      let directions = if near(a, b) {
        [v(1, 0, 0), v(0, 1, 0), v(0, 0, 1)]
      } else {
        [b.sub(a).unit()]
      }
      for d in directions {
        let knots = c.extrema(d)
        let k = d.dot(p)
        for i in 1..<knots.length() {
          let a = knots[i - 1]
          let b = knots[i]
          if near(c.at(a), p) {
            return Some(a)
          }
          if near(c.at(b), p) {
            return Some(b)
          }
          if (c.at(a).dot(d) - k) * (c.at(b).dot(d) - k) < 0 {
            let t = c.root(a, b, d, k)
            if near(c.at(t), p) {
              return Some(t)
            }
          }
        }
      }
      return None
    }
  }
  let bounded = t.clamp(min=0, max=1)
  if near(c.at(bounded), p) {
    Some(bounded)
  } else {
    None
  }
}

///|
fn inside(sides : Array[Side], p : Vec) -> Bool {
  let mut odd = false
  for side in sides {
    let c = side.curve
    let ts = match c {
      Line(_, _) => [0.0, 1.0]
      _ => c.extrema(v(0, 1, 0))
    }
    for i in 1..<ts.length() {
      let a = ts[i - 1]
      let b = ts[i]
      let left = c.at(a)
      let right = c.at(b)
      // Shared endpoints may differ by a few ulps after rotating a
      // semicircle. Count a ray through a joined vertex exactly once.
      if (left.y - p.y > EPS) == (right.y - p.y > EPS) {
        continue
      }
      if left.x.max(right.x) < p.x && c is Line(_, _) {
        continue
      }
      let t = if (left.y - p.y).abs() <= EPS {
        a
      } else if (right.y - p.y).abs() <= EPS {
        b
      } else {
        c.root(a, b, v(0, 1, 0), p.y)
      }
      if c.at(t).x > p.x {
        odd = !odd
      }
    }
  }
  odd
}

///|
fn crossings(
  a : Curve,
  b : Curve,
  emit : (Vec) -> Unit,
  monotone~ : Bool = false,
) -> Unit raise {
  for p in [a.at(0), a.at(1), b.at(0), b.at(1)] {
    if a.parameter(p) is Some(_) && b.parameter(p) is Some(_) {
      emit(p)
    }
  }
  if a.same(b) || a.same(b.reverse()) {
    return
  }
  fn hit(p : Vec) {
    if b.parameter(p) is Some(_) && a.parameter(p) is Some(_) {
      emit(p)
    }
  }
  match (a, b) {
    (Line(p, q), other) | (other, Line(p, q)) => {
      let d = q.sub(p)
      let normal = v(-d.y, d.x, 0).unit()
      let k = normal.dot(p)
      let knots = other.extrema(normal)
      for i in 1..<knots.length() {
        let l = knots[i - 1]
        let h = knots[i]
        let u = other.at(l).dot(normal) - k
        let w = other.at(h).dot(normal) - k
        if u.abs() <= EPS {
          hit(other.at(l))
        }
        if u * w < 0 {
          hit(other.at(other.root(l, h, normal, k)))
        }
      }
    }
    (Arc(p, x, _, _), Arc(q, y, _, _)) => {
      let d = q.sub(p)
      let len = d.length()
      if len <= EPS {
        return
      }
      let u = d.unit()
      let t = (x.dot(x) - y.dot(y) + len * len) / (2 * len)
      let sq = x.dot(x) - t * t
      if sq >= 0 {
        let m = p.add(u.scale(t))
        let offset = v(-u.y, u.x, 0).scale(sq.sqrt())
        hit(m.add(offset))
        hit(m.sub(offset))
      }
    }
    _ => {
      // Subdivide parameter intervals by analytic bounding boxes. A hit
      // is retained only after both curves agree at modelling tolerance.
      fn bounds(c : Curve) -> (Double, Double, Double, Double) {
        // Image spans already split at every X and Y extremum.
        // Restriction preserves monotonicity in either orientation.
        if monotone {
          let p = c.at(0)
          let q = c.at(1)
          return (p.x.min(q.x), p.y.min(q.y), p.x.max(q.x), p.y.max(q.y))
        }
        let mut x0 = 1.0e40
        let mut y0 = 1.0e40
        let mut x1 = -1.0e40
        let mut y1 = -1.0e40
        for t in c.extrema(v(1, 0, 0)) + c.extrema(v(0, 1, 0)) {
          let p = c.at(t)
          x0 = x0.min(p.x)
          y0 = y0.min(p.y)
          x1 = x1.max(p.x)
          y1 = y1.max(p.y)
        }
        (x0, y0, x1, y1)
      }
      let mut remaining = 12000
      fn visit(
        u : Curve,
        w : Curve,
        first : (Double, Double, Double, Double),
        second : (Double, Double, Double, Double),
      ) -> Unit raise {
        remaining -= 1
        guard remaining > 0 else { fail("Unresolved coincident spline trims") }
        let (x, y, r, s) = first
        let (i, j, k, l) = second
        if x > k || i > r || y > l || j > s {
          return
        }
        let left = (r - x).max(s - y)
        let right = (k - i).max(l - j)
        if left.max(right) < EPS / 16 {
          hit(u.at(0.5))
          return
        }
        if left >= right {
          let lo = u.trim(0, 0.5)
          let hi = u.trim(0.5, 1)
          visit(lo, w, bounds(lo), second)
          visit(hi, w, bounds(hi), second)
        } else {
          let lo = w.trim(0, 0.5)
          let hi = w.trim(0.5, 1)
          visit(u, lo, first, bounds(lo))
          visit(u, hi, first, bounds(hi))
        }
      }
      visit(a, b, bounds(a), bounds(b))
    }
  }
}

///|
fn Curve::pieces(c : Curve, params : Array[Double]) -> Array[Curve] {
  // The adjacent face may recover this split from its point. Use
  // the same shared cubic endpoint on both sides. A residual span
  // shorter than the vertex tolerance changes the trace indexing.
  if c is Trace(poles) {
    let n = (poles.length() / 3).to_double()
    for i, t in params {
      let knot = (t * n).round() / n
      if near(c.at(t), c.at(knot)) {
        params[i] = knot
      }
    }
  }
  params.sort()
  let parts = []
  let mut a = 0.0
  for b in params {
    if near(c.at(a), c.at(b)) || near(c.at(b), c.at(1)) {
      continue
    }
    parts.push(c.trim(a, b))
    a = b
  }
  parts.push(if a == 0 { c } else { c.trim(a, 1) })
  parts
}

///|
fn split_at(sides : Array[Side], points : Array[Vec]) -> Array[Side] {
  let result = []
  for side in sides {
    let ts = []
    for p in points {
      if side.curve.parameter(p) is Some(t) {
        ts.push(t)
      }
    }
    for c in side.curve.pieces(ts) {
      result.push({ ..side, curve: c, })
    }
  }
  result
}

///|
#derive(Eq)
pub(all) enum Boolean {
  Join
  Cut
  Common
}

///|
fn Boolean::select(op : Boolean, a : Bool, b : Bool) -> Bool {
  match op {
    Join => a || b
    Cut => a && !b
    Common => a && b
  }
}

///|
// After splitting, a coincident span has a well-defined material side.
// Evaluate the Boolean truth table on both sides without offset probes.
fn overlay(a : Array[Side], b : Array[Side], op : Boolean) -> Array[Side] {
  let result = []
  fn collect(left : Array[Side], right : Array[Side], swap : Bool) {
    for s in left {
      let c = s.curve
      let mid = c.at(0.5)
      let mut owners = s.sources
      let mut at = inside(right, mid)
      let mut away = at
      for t in right {
        if !near(mid, t.curve.at(0.5)) {
          continue
        }
        let forward = c.same(t.curve)
        if !forward && !c.same(t.curve.reverse()) {
          continue
        }
        at = forward
        away = !forward
        owners = unique(s.sources + t.sources)
        break
      }
      if swap && at != away {
        continue
      }
      let l = if swap { op.select(at, true) } else { op.select(true, at) }
      let r = if swap { op.select(away, false) } else { op.select(false, away) }
      if l != r {
        result.push({ sources: owners, curve: if l { c } else { c.reverse() }, })
      }
    }
  }
  collect(a, b, false)
  collect(b, a, true)
  result
}

///|
/// World bounds of the trimmed faces, independent of display resolution.
pub fn Body::bounds(b : Body) -> (Vec, Vec) {
  let lo = [1.0e40, 1.0e40, 1.0e40]
  let hi = [-1.0e40, -1.0e40, -1.0e40]
  for i, d in [v(1, 0, 0), v(0, 1, 0), v(0, 0, 1)] {
    fn extend_bounds(c : Curve) {
      for t in c.extrema(d) {
        let x = c.at(t).dot(d)
        lo[i] = lo[i].min(x)
        hi[i] = hi[i].max(x)
      }
    }
    for edge in b.edges {
      extend_bounds(edge.curve)
    }
    // Ruled faces reach extrema on their trims. For a round support
    // test its stationary points against the actual surviving domain.
    for face in b.faces {
      if face.surface is Spline(net) {
        let patch = b.patch(face)
        if complete_tensor(net, patch) {
          lo[i] = lo[i].min(-net.maximum(d.scale(-1)).1)
          hi[i] = hi[i].max(net.maximum(d).1)
        } else {
          let domain = patch.domain(cache_trims=true)
          lo[i] = -domain.upper(net, d.scale(-1), -lo[i])
          hi[i] = domain.upper(net, d, hi[i])
        }
        continue
      }
      guard face.surface is (Sphere(_, _) | Torus(_, _, _)) else { continue }
      let domain = b.patch(face).domain()
      fn extend_stationary(p : Vec) {
        if domain.contains(p) {
          lo[i] = lo[i].min(p.dot(d))
          hi[i] = hi[i].max(p.dot(d))
        }
      }
      for sign in [1.0, -1.0] {
        match face.surface {
          Sphere(f, r) => extend_stationary(f.origin.add(d.scale(sign * r)))
          Torus(f, r, t) => {
            let u = d.sub(f.z.scale(f.z.dot(d)))
            let x = if u.length() > 1.0e-12 { u.unit() } else { f.x }
            let p = f.origin.add(d.scale(sign * t))
            extend_stationary(p.add(x.scale(r)))
            extend_stationary(p.sub(x.scale(r)))
          }
          _ => ()
        }
      }
    }
  }
  (v(lo[0], lo[1], lo[2]), v(hi[0], hi[1], hi[2]))
}
