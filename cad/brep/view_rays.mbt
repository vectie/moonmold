///|
// Both planes contain the sightline. A positive-weight span outside
// either slab cannot supply an accepted point on that line. Isolate
// roots on the surviving spans in their original parameter intervals.
fn Curve::ray_stations(
  edge : Curve,
  p : Vec,
  x : Vec,
  y : Vec,
) -> Array[Double] raise {
  guard edge is Rational(net, a, b) else {
    return edge.pierce(Plane(p, x)) + edge.pierce(Plane(p, y))
  }
  let first = []
  let second = []
  for (lo, hi, row) in net.spans(a, b) {
    fn clear(axis : Vec) {
      row.all(q => q.point.sub(p).dot(axis) > EPS) ||
      row.all(q => q.point.sub(p).dot(axis) < -EPS)
    }
    if clear(x) || clear(y) {
      continue
    }
    let path = homogeneous_span(row)
    for (axis, stops) in [(x, first), (y, second)] {
      for t in path.relative(p, axis).roots() {
        stops.push(lo + t * (hi - lo))
      }
    }
  }
  first + second
}

///|
// A line on a supporting plane of the control hull may touch a whole
// trim instead of piercing the patch. Positive basis functions on each
// open knot cell (and knot line) confine those contacts to the rim.
fn Curve::rim_hits(c : Curve, s : @nurbs.Surface) -> Array[Double]? raise {
  guard c is Line(p, q) else { return None }
  let delta = q.sub(p)
  fn stations(b : @nurbs.Basis) {
    let cuts = b.breaks()
    let out = []
    for i in 1..<cuts.length() {
      out.push((cuts[i - 1] + cuts[i]) / 2)
      if i + 1 < cuts.length() {
        out.push(cuts[i])
      }
    }
    out
  }
  for axis in [v(1, 0, 0), v(0, 1, 0), v(0, 0, 1)] {
    if axis.dot(delta).abs() > 1.0e-10 {
      continue
    }
    let mut low = 1.0e40
    let mut high = -1.0e40
    for row in s.net {
      for pole in row {
        let h = pole.point.sub(p).dot(axis)
        low = low.min(h)
        high = high.max(h)
      }
    }
    if low > EPS || high < -EPS {
      return Some([])
    }
    if low.abs().min(high.abs()) > 1.0e-10 {
      continue
    }
    let vs = stations(s.v)
    if stations(s.u).any(u => {
        vs.any(t => s.area_sample(u, t).0.sub(p).dot(axis).abs() < EPS)
      }) {
      continue
    }
    let hits = []
    let normal = axis.cross(delta).unit()
    for edge in spline_wire(s) {
      let stops = edge.extrema(delta.unit()) +
        edge.ray_stations(p, normal, axis)
      for t in stops {
        if c.parameter(edge.at(t)) is Some(k) {
          hits.push(k)
        }
      }
    }
    return Some(hits)
  }
  None
}

///|
fn Curve::view_hits(c : Curve, s : Surface) -> Array[Double] raise {
  if s is Spline(net) && c is Line(_, _) {
    if c.rim_hits(net) is Some(ts) {
      return ts
    }
    // End caps of two abutting panels can be coplanar. The line
    // touches the other cap at just one corner and extends away.
    for t in [0.0, 1.0] {
      if c.leaves_corner(net, t) {
        return [t]
      }
    }
  }
  c.pierce(s)
}

///|
fn Net::range(a : Net) -> Array[Double] {
  let mut low = 1.0e40
  let mut high = -1.0e40
  for row in a.0 {
    for x in row {
      low = low.min(x)
      high = high.max(x)
    }
  }
  [low, high]
}

///|
// If A = 0 at both ends of a chart chord, its slope k = du/dv
// lies between the extrema of -Av/Au. Bound the second derivative
// of the other coordinate along every such chord. B has zero value
// and derivative at a contour point, so a strict curvature sign
// excludes any further zero along the chord.
fn Net::single_fold(a : Net, b : Net) -> Bool {
  let u = a.du().range()
  if u[0] * u[1] <= 0 {
    return false
  }
  let mut lo = 1.0e40
  let mut hi = -1.0e40
  for v0 in a.transpose().du().range() {
    for x in u {
      lo = lo.min(-v0 / x)
      hi = hi.max(-v0 / x)
    }
  }
  let bu = b.du()
  let uu = if bu.0.length() == 1 { [0.0] } else { bu.du().range() }
  let bv = b.transpose().du()
  let vv = if bv.0.length() == 1 { [0.0] } else { bv.du().range() }
  let uv = bu.transpose().du().range()
  let mut low = 1.0e40
  let mut high = -1.0e40
  for x in uu {
    for y in uv {
      let ks = [lo, hi]
      if x != 0 {
        ks.push((-y / x).clamp(min=lo, max=hi))
      }
      for k in ks {
        let value = k * (x * k + 2 * y)
        low = low.min(value)
        high = high.max(value)
      }
    }
  }
  low + vv[0] > 0 || high + vv.last().unwrap() < 0
}

///|
fn isolated_fold(s : @nurbs.Surface, p : Vec, n : Vec, eye : Vec) -> Bool {
  if s.net.length() != s.u.degree + 1 || s.net[0].length() != s.v.degree + 1 {
    return false
  }
  fn component(d : Vec) -> Net {
    Net(s.net.map(row => row.map(q => q.point.sub(p).dot(d) * q.weight)))
  }
  let a = component(eye.cross(n))
  let b = component(n)
  a.single_fold(b) || a.transpose().single_fold(b.transpose())
}

///|
// A strictly monotone coordinate perpendicular to the ray fixes
// one isocurve. Near a straight rim the rest of the control hull
// can overlap the ray long after this profile has cleared it.
fn clear_profile(
  s : @nurbs.Surface,
  p : Vec,
  eye : Vec,
  source : (Double, Vec)?,
) -> Bool {
  guard sheet_coordinate(s) is Some(axis) && axis.dot(eye).abs() < 1.0e-14 else {
    return false
  }
  guard source is Some((u, n)) else {
    let path = Curve::Rational(s.transpose().iso(0), 0, 1)
    let t = path.root(0, 1, axis, p.dot(axis))
    let profile = Curve::Rational(s.iso(t), 0, 1)
    let (low, high) = profile.cut_range(p, eye.cross(axis))
    return low > EPS || high < -EPS
  }
  // At the originating fold, tangency gives a double root of
  // the homogeneous normal gap. A strictly signed second
  // difference rules out any other root, even close to a rim
  // where the curvature of neighbouring profiles vanishes.
  guard s.v.degree >= 2 && s.net[0].length() == s.v.degree + 1 else {
    return false
  }
  let gap = s.iso(u).poles.map(q => q.point.sub(p).dot(n) * q.weight)
  let mut positive = true
  let mut negative = true
  for i in 2..<gap.length() {
    let h = gap[i] - 2 * gap[i - 1] + gap[i - 2]
    positive = positive && h > 1.0e-12
    negative = negative && h < -1.0e-12
  }
  positive || negative
}

///|
// Orthographic rays through a face have the same direction. The
// split nets and injectivity certificate belong to the view. Depth,
// first contact, fold exclusions and trim acceptance belong to the ray.
priv struct ViewCell {
  net : @nurbs.Surface
  eye : Vec
  mut bounds : Limits?
  mut single : Bool?
  mut children : Array[ViewCell]?
}

///|
fn ViewCell::new(net : @nurbs.Surface, eye : Vec) -> ViewCell {
  { net, eye, bounds: None, single: None, children: None, }
}

///|
// Test the positive-weight control hull in the view frame before
// solving rim equations. Use a local origin for translated bodies.
fn ViewCell::misses(cell : ViewCell, p : Vec) -> Bool {
  let origin = cell.net.net[0][0].point
  let x = perpendicular(cell.eye)
  let y = cell.eye.cross(x)
  fn project(point : Vec) {
    let d = point.sub(origin)
    v(d.dot(x), d.dot(y), d.dot(cell.eye))
  }
  let box = if cell.bounds is Some(saved) {
    saved
  } else {
    let mut low = v(0, 0, 0)
    let mut high = low
    for row in cell.net.net {
      for pole in row {
        let q = project(pole.point)
        low = v(low.x.min(q.x), low.y.min(q.y), low.z.min(q.z))
        high = v(high.x.max(q.x), high.y.max(q.y), high.z.max(q.z))
      }
    }
    let value = Limits::{ low, high, }
    cell.bounds = Some(value)
    value
  }
  let q = project(p)
  q.x < box.low.x - EPS ||
  q.x > box.high.x + EPS ||
  q.y < box.low.y - EPS ||
  q.y > box.high.y + EPS ||
  q.z > box.high.z + EPS
}

///|
fn ViewCell::one_hit(cell : ViewCell) -> Bool raise {
  if cell.single is Some(ok) {
    return ok
  }
  // Use the direction directly. Subtracting translated endpoints
  // would make this parallel-ray test depend on the world origin.
  let ok = single_hit(cell.net, Line(v(0, 0, 0), cell.eye))
  cell.single = Some(ok)
  ok
}

///|
fn ViewCell::split(cell : ViewCell, depth : Int32) -> Array[ViewCell] raise {
  if cell.children is Some(children) {
    return children
  }
  let (left, right) = split_hit_box(cell.net)
  let children = []
  for column in [left, right] {
    let (low, high) = split_hit_box(column.transpose())
    for row in [low, high] {
      children.push(ViewCell::new(row.transpose(), cell.eye))
    }
  }
  // Keep the shared top of the tree (at most 85 cells per face).
  // Deep grazing paths are transient and still use the full ray budget.
  if depth < 3 {
    cell.children = Some(children)
  }
  children
}

///|
// A drawing ray needs only one forward witness. Clip the surface
// directly against the ray in the image plane, without subdividing
// the empty interval between the source and a remote patch.
fn Domain::spline_blocks(
  d : Domain,
  root : ViewCell,
  p : Vec,
  source : Bool,
  accepts : (Vec) -> Bool,
) -> Bool raise {
  let net = root.net
  let eye = root.eye
  let x = perpendicular(eye)
  let y = eye.cross(x)
  let mut remaining = 16384
  let origin = if source {
    let (u, t) = pullback(net, p)
    let f = net.at(u, t)
    if near(f.point, p) {
      Some((u, t, f.normal()))
    } else {
      None
    }
  } else {
    None
  }
  // Opposite rims can coincide in projection over an entire interval.
  // A forward point on either trim is already a visibility witness.
  if origin is Some((i, j, _)) && i.min(1 - i).min(j).min(1 - j) < 1.0e-10 {
    for wire in d.patch.loops {
      for edge in wire {
        for t in edge.ray_stations(p, x, y) {
          let delta = edge.at(t).sub(p)
          if delta.dot(eye) > EPS && delta.cross(eye).length() < 1.0e-10 {
            return true
          }
        }
      }
    }
  }
  let mut excluded = None
  if !source &&
    (
      clear_profile(net, p, eye, None) ||
      clear_profile(net.transpose(), p, eye, None)
    ) {
    return false
  }
  if origin is Some((i, j, n)) && n.dot(eye).abs() < 1.0e-11 {
    if clear_profile(net, p, eye, Some((i, n))) ||
      clear_profile(net.transpose(), p, eye, Some((j, n))) {
      return false
    }
    let (l, r) = trim_cell(net.u.breaks(), i)
    let (b, t) = trim_cell(net.v.breaks(), j)
    let mut step = 1.0
    for _ in 0..<16 {
      let a0 = l.max(i - step * (r - l))
      let a1 = r.min(i + step * (r - l))
      let b0 = b.max(j - step * (t - b))
      let b1 = t.min(j + step * (t - b))
      if isolated_fold(net.trim(a0, a1, b0, b1), p, n, eye) {
        excluded = Some((a0, a1, b0, b1))
        break
      }
      step *= 0.5
    }
  }
  fn visit(
    cell : ViewCell,
    u : Double,
    v0 : Double,
    w : Double,
    depth : Int32,
  ) -> Bool raise {
    let s = cell.net
    if excluded is Some((a0, a1, b0, b1)) &&
      u >= a0 &&
      u + w <= a1 &&
      v0 >= b0 &&
      v0 + w <= b1 {
      return false
    }
    remaining -= 1
    guard remaining > 0 else { fail("Unresolved projected spline contact") }
    if depth > 0 && depth <= 3 && cell.misses(p) {
      return false
    }
    if s.net.all(row => row.all(q => q.point.sub(p).dot(eye) <= EPS)) {
      return false
    }
    fn misses(axis : Vec) {
      s.net.all(row => row.all(q => q.point.sub(p).dot(axis) > 2.0e-14)) ||
      s.net.all(row => row.all(q => q.point.sub(p).dot(axis) < -2.0e-14))
    }
    if misses(x) || misses(y) {
      return false
    }
    let f = s.at(0.5, 0.5)
    for tangent in [f.du, f.dv] {
      let a = eye.cross(tangent)
      if a.length() > 1.0e-15 && misses(a.unit()) {
        return false
      }
    }
    if origin is Some((i, j, n)) &&
      i >= u - 1.0e-12 &&
      i <= u + w + 1.0e-12 &&
      j >= v0 - 1.0e-12 &&
      j <= v0 + w + 1.0e-12 {
      if n.dot(eye).abs() < 1.0e-11 && isolated_fold(s, p, n, eye) {
        return false
      }
      if cell.one_hit() {
        return false
      }
    }
    // A shared rim can lie just outside the Newton step after
    // rounding. Resolve it geometrically once the entire remaining
    // control hull fits within a small fraction of model tolerance.
    if depth >= 12 &&
      s.net.all(row => row.all(q => q.point.sub(f.point).length() < EPS / 32)) {
      return f.point.sub(p).dot(eye) > EPS &&
        f.point.sub(p).cross(eye).length() < EPS / 16 &&
        accepts(f.point)
    }
    let mut a = 0.5
    let mut b = 0.5
    for _ in 0..<12 {
      let g = s.at(a, b)
      let h = g.du.cross(g.dv).dot(eye)
      if h.abs() < 1.0e-13 * g.du.length() * g.dv.length() || h == 0 {
        break
      }
      let delta = p.sub(g.point)
      let da = delta.cross(g.dv).dot(eye) / h
      let db = g.du.cross(delta).dot(eye) / h
      if delta.cross(eye).length() < 1.0e-10 &&
        da.abs() * g.du.length() + db.abs() * g.dv.length() < 1.0e-9 {
        // A parent cell can straddle the certified fold and still
        // converge to its double root. Near tangency the residual
        // can vanish well before depth converges. Keep searching
        // outside the fold instead of accepting that self-hit.
        if excluded is Some((a0, a1, b0, b1)) &&
          u + a * w >= a0 &&
          u + a * w <= a1 &&
          v0 + b * w >= b0 &&
          v0 + b * w <= b1 {
          break
        }
        if delta.dot(eye) < -EPS && accepts(g.point) {
          return true
        }
        if cell.one_hit() {
          return false
        }
        break
      }
      a += da
      b += db
      if a < 0 || a > 1 || b < 0 || b > 1 {
        // Two projected rims can coincide to STEP precision. A
        // Newton step just outside the original parameter rectangle
        // still proposes a boundary witness. Check its actual
        // sightline, depth and retained trim before accepting it.
        if !source &&
          (
            (a < 0 && u == 0) ||
            (a > 1 && u + w == 1) ||
            (b < 0 && v0 == 0) ||
            (b > 1 && v0 + w == 1)
          ) {
          let rim = s.at(a.clamp(min=0, max=1), b.clamp(min=0, max=1)).point
          let gap = rim.sub(p)
          if gap.dot(eye) > EPS &&
            gap.cross(eye).length() < 1.0e-12 &&
            accepts(rim) {
            return true
          }
        }
        break
      }
    }
    guard depth < 36 else { fail("Unresolved spline sightline") }
    let half = w / 2
    for k, child in cell.split(depth) {
      if visit(
          child,
          u + (k / 2).to_double() * half,
          v0 + (k % 2).to_double() * half,
          half,
          depth + 1,
        ) {
        return true
      }
    }
    false
  }
  visit(root, 0, 0, 1, 0)
}
