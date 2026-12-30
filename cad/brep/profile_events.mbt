///|
// One directed Bezier span in the image. X and Y are the image
// coordinates in a local frame, with X increasing on both profiles.
priv struct Profile(Array[@nurbs.Pole])

///|
fn Profile::first(c : Profile) -> Vec {
  c.0[0].point
}

///|
fn Profile::last(c : Profile) -> Vec {
  c.0[c.0.length() - 1].point
}

///|
// Invert the monotone coordinate using the original Bernstein row,
// then split homogeneously at that parameter. The two profiles
// generally reach the same image station at different parameters.
fn Profile::cut(c : Profile, x : Double) -> (Profile, Profile) {
  let g = c.0.map(p => (p.point.x - x) * p.weight)
  let mut a = 0.0
  let mut b = 1.0
  for _ in 0..<54 {
    let mid = (a + b) / 2
    if view_value(g, mid) < 0 {
      a = mid
    } else {
      b = mid
    }
  }
  let t = (a + b) / 2
  let work = c.0.copy()
  let left = []
  let right = []
  for n = work.length() - 1; n >= 0; n = n - 1 {
    left.push(work[0])
    right.push(work[n])
    for i in 0..<n {
      let p = work[i]
      let q = work[i + 1]
      let w = (1.0 - t) * p.weight + t * q.weight
      work[i] = {
        point: p.point.add(q.point.sub(p.point).scale(t * q.weight / w)),
        weight: w,
      }
    }
  }
  (Profile(left), Profile(right.rev()))
}

///|
fn Profile::between(
  row : Array[@nurbs.Pole],
  lo : Double,
  hi : Double,
) -> Profile {
  let c = Profile(
    if row[0].point.x < row[row.length() - 1].point.x {
      row
    } else {
      row.rev()
    },
  )
  let c = if c.first().x < lo { c.cut(lo).1 } else { c }
  if c.last().x > hi {
    c.cut(hi).0
  } else {
    c
  }
}

///|
// Scaling weight i by r^i replaces the Bezier parameter by
// rt/(1-t+rt), preserving the directed locus. Compare the leading
// X displacement at the start. A ratio of end weights alone would
// depend on the degree used to represent the same arc.
fn Profile::timed_gap(c : Profile, other : Profile) -> Array[Vec]? {
  fn coefficient(p : Profile, i : Int32) {
    let q = p.0[i]
    choose(p.0.length() - 1, i) *
    (q.point.x - p.first().x) *
    q.weight /
    p.0[0].weight
  }
  for i in 1..<c.0.length().min(other.0.length()) {
    let a = coefficient(c, i)
    let b = coefficient(other, i)
    if a == 0 && b == 0 {
      continue
    }
    guard a > 0 && b > 0 else { return None }
    let factor = @math.pow(b / a, 1.0 / i.to_double())
    let ps = c.0.mapi((j, p) => @nurbs.Pole::{
      ..p,
      weight: p.weight * @math.pow(factor, j.to_double()),
    })
    guard ps.all(p => p.weight.is_finite() && p.weight > 0) else { return None }
    let gap = Profile(ps).gap(other)
    let tol = 1.0e-13 * (c.last().x - c.first().x).min(10)
    guard gap.all(q => q.x.abs() <= tol) else { return None }
    return Some(gap)
  }
  None
}

///|
fn Profile::synchronize(
  c : Profile,
  other : Profile,
  emit : (Vec) -> Unit,
) -> Bool {
  guard c.timed_gap(other) is Some(gap) else { return false }
  if !gap.all(q => q.y.abs() < 1.0e-12) {
    for t in station_roots(gap.map(q => q.y * q.z)) {
      emit(other.point(t))
    }
  }
  true
}

///|
fn Profile::point(c : Profile, t : Double) -> Vec {
  let w = view_value(c.0.map(q => q.weight), t)
  let x = view_value(c.0.map(q => q.point.x * q.weight), t)
  let y = view_value(c.0.map(q => q.point.y * q.weight), t)
  v(x / w, y / w, 0)
}

///|
// Two different nonlinear parameters can describe the same graph
// without a projective reparameterization. Interpolation proposes a
// local polynomial height. Substitution in both homogeneous curves
// must certify the residual over the entire shared interval. An
// isolated contact cannot be extended into an overlap by this test.
fn Profile::same_graph(a : Profile, b : Profile, depth : Int32) -> Bool {
  if a.first().sub(b.first()).length() > 1.0e-12 ||
    a.last().sub(b.last()).length() > 1.0e-12 {
    return false
  }
  let lo = a.first().x
  let width = a.last().x - lo
  guard width > 0 else { return false }
  let mid = lo + width / 2
  let (left, right) = a.cut(mid)
  let (lower, upper) = b.cut(mid)
  if left.last().sub(lower.last()).length() > 1.0e-12 {
    return false
  }
  // A low degree keeps the local interpolation well conditioned.
  // Subdivide the shared domain for a non-polynomial graph.
  for n in (if depth == 0 { 2 } else { 6 })..<=6 {
    let samples = Array::makei(n + 1, i => {
      if i == 0 {
        a.first()
      } else if i == n {
        a.last()
      } else if 2 * i == n {
        left.last()
      } else {
        a.cut(lo + width * i.to_double() / n.to_double()).0.last()
      }
    })
    let height = bernstein_controls(samples)
    fn follows(c : Profile) {
      let coord = c.0.map(p => (p.point.x - lo) / width)
      if coord.any(x => x < -1.0e-12 || x > 1.0 + 1.0e-12) {
        return false
      }
      let mapping = chart_substitution(c.0, coord, n)
      for k, values in mapping.source {
        let mut z = 0.0
        for i, s in values {
          z += s * c.0[i].point.y
        }
        for i, t in mapping.target[k] {
          z -= t * height[i].y
        }
        if !(z.abs() < 5.0e-13) {
          return false
        }
      }
      true
    }
    if follows(a) && follows(b) {
      return true
    }
  }
  depth < 8 &&
  left.same_graph(lower, depth + 1) &&
  right.same_graph(upper, depth + 1)
}

///|
// The weighted gap at equal local parameters is a rational curve.
// Form its Bernstein controls from point differences before summing.
// The first two coordinates are the Euclidean gap, the third is
// the product weight for recovering its signed numerator.
// This works for unequal degrees, weights and parameter speeds.
fn Profile::gap(a : Profile, b : Profile) -> Array[Vec] {
  let m = a.0.length() - 1
  let n = b.0.length() - 1
  let x = a.0.mapi((i, p) => choose(m, i) * p.weight)
  let y = b.0.mapi((i, p) => choose(n, i) * p.weight)
  Array::makei(m + n + 1, k => {
    let mut total = 0.0
    let mut delta = v(0, 0, 0)
    for i in (k - n).max(0)..<=k.min(m) {
      let j = k - i
      let w = x[i] * y[j]
      delta = delta.add(a.0[i].point.sub(b.0[j].point).scale(w))
      total += w
    }
    v(delta.x / total, delta.y / total, total / choose(m + n, k))
  })
}

///|
// If A(t)=B(s), the gap at equal parameters A(t)-B(t) is a chord of B.
// Every directed chord lies in the cone of the directed control
// polygon edges (positive rational Bernstein weights). A gap strictly
// to one side of every edge cannot be a chord in either direction.
// The same argument holds on A. No control order is assumed here.
fn Profile::separated(c : Profile, gap : Array[Vec]) -> Bool {
  let mut positive = true
  let mut negative = true
  for i in 1..<c.0.length() {
    let d = c.0[i].point.sub(c.0[i - 1].point)
    if d.x == 0 && d.y == 0 {
      continue
    }
    for q in gap {
      let z = d.x * q.y - d.y * q.x
      positive = positive && z > 0
      negative = negative && z < 0
      if !positive && !negative {
        return false
      }
    }
  }
  positive != negative
}

///|
fn Curve::image_controls(c : Curve) -> Array[@nurbs.Pole]? {
  match c {
    Rational(net, a, b) => {
      guard net.spans(a, b) is [(_, _, poles)] else { return None }
      Some(poles)
    }
    Bezier(p, q, r, s) => Some([p, q, r, s].map(point => { point, weight: 1, }))
    _ => None
  }
}

///|
// Image spans have already been split at knots and at both sets of
// extrema. Work on the shared coordinate range. Endpoint contacts,
// including the ends of partial overlaps, are owned by split_pair.
fn ImageSpan::profile_hits(
  a : ImageSpan,
  b : ImageSpan,
  add : (Vec) -> Unit,
) -> Bool raise {
  guard a.c.image_controls() is Some(first) &&
    b.c.image_controls() is Some(second) else {
    return false
  }
  let ox = a.low.x.max(b.low.x)
  let oy = a.low.y.max(b.low.y)
  let dx = a.high.x.min(b.high.x) - ox
  let dy = a.high.y.min(b.high.y) - oy
  if dx <= 0 || dy <= 0 {
    return true
  }
  let swap = dx < dy
  fn in_frame(p : @nurbs.Pole) {
    let x = p.point.x - ox
    let y = p.point.y - oy
    @nurbs.Pole::{ ..p, point: if swap { v(y, x, 0) } else { v(x, y, 0) }, }
  }
  fn emit(q : Vec) {
    add(if swap { v(ox + q.y, oy + q.x, 0) } else { v(ox + q.x, oy + q.y, 0) })
  }
  let width = dx.max(dy)
  let u = Profile::between(first.map(in_frame), 0, width)
  let w = Profile::between(second.map(in_frame), 0, width)
  if u.synchronize(w, emit) || u.same_graph(w, 0) {
    return true
  }
  // Opposite slopes can meet at most once. For matching slopes
  // use X ± Y as the common coordinate. Its variation bounds
  // both image components, even where X rounds to a vertical tip.
  let h = u.last().y - u.first().y
  let k = w.last().y - w.first().y
  if h * k <= 0 {
    return false
  }
  let sign = if h > 0 { 1.0 } else { -1.0 }
  // At a vertical tangent, height over X can have a singular
  // derivative while X over signed Y is a low-degree polynomial.
  if u.first().sub(w.first()).length() <= 1.0e-12 &&
    u.last().sub(w.last()).length() <= 1.0e-12 {
    fn transpose(p : @nurbs.Pole) {
      @nurbs.Pole::{ ..p, point: v(sign * p.point.y, p.point.x, 0), }
    }
    if Profile(u.0.map(transpose)).same_graph(Profile(w.0.map(transpose)), 0) {
      return true
    }
  }
  fn shear(p : @nurbs.Pole) {
    let q = p.point
    @nurbs.Pole::{ ..p, point: v(q.x + sign * q.y, q.y, 0), }
  }
  let left = u.0.map(shear)
  let right = w.0.map(shear)
  let start = left[0].point.x.max(right[0].point.x)
  let end = left[left.length() - 1].point.x.min(
    right[right.length() - 1].point.x,
  )
  if end <= start {
    return true
  }
  let p = Profile::between(left, start, end)
  let q = Profile::between(right, start, end)
  if p.same_graph(q, 0) {
    return true
  }
  let mut remaining = 12000
  fn visit(u : Profile, w : Profile, lo : Double, hi : Double) -> Unit raise {
    remaining -= 1
    guard remaining > 0 else { fail("Unresolved projected profile contact") }
    let gap = u.gap(w)
    if u.separated(gap) || w.separated(gap) {
      return
    }
    if hi - lo < EPS / 16 {
      let q = u.first().add(u.last()).scale(0.5)
      emit(v(q.x - sign * q.y, q.y, 0))
      return
    }
    let mid = (lo + hi) / 2
    guard mid > lo && mid < hi else { fail("Unresolved profile station") }
    let (left, right) = u.cut(mid)
    let (lower, upper) = w.cut(mid)
    visit(left, lower, lo, mid)
    visit(right, upper, mid, hi)
  }
  visit(p, q, start, end)
  true
}
