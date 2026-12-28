///|
// A saddle is a junction, not a continuation rule. Keep four outgoing
// directions in chart coordinates until each incident edge has been fit.
priv struct Saddle {
  uv : Vec
  rays : Array[Vec]
}

///|
// Solve the two partial derivative equations on a scalar chart.
// The caller checks both the actual gap and the neighbourhood.
fn stationary_uv(s : @nurbs.Surface) -> Vec? {
  let mut u = 0.5
  let mut t = 0.5
  for _ in 0..<20 {
    let f = s.at(u, t)
    let det = f.duu.z * f.dvv.z - f.duv.z * f.duv.z
    guard det != 0 else { return None }
    let du = (f.du.z * f.dvv.z - f.dv.z * f.duv.z) / det
    let dv = (f.dv.z * f.duu.z - f.du.z * f.duv.z) / det
    if du.abs() + dv.abs() < 1.0e-12 {
      return Some(v(u, t, 0))
    }
    u = (u - du).clamp(min=0, max=1)
    t = (t - dv).clamp(min=0, max=1)
  }
  None
}

///|
// A Newton solve from the cell centre can converge to another
// extremum of a higher degree patch. Inspect each proposed divider
// directly. On an identically zero divider the transverse derivative
// supplies the isolated stationary points instead.
fn on_saddle_divider(net : @nurbs.Surface, t : Double) -> Bool raise {
  let z = v(0, 0, 1)
  for s in [net, net.transpose()] {
    let iso = s.iso(t)
    if iso.poles.all(p => p.point.z > 1.0e-13) ||
      iso.poles.all(p => p.point.z < -1.0e-13) {
      continue
    }
    for (lo, hi, span) in iso.spans(0, 1) {
      let h = homogeneous_span(span).dot(z)
      let candidates = if h.0.all(a => a.abs() <= 1.0e-13) {
        let (left, _) = s.split(t)
        let row = left.net[left.net.length() - 2]
        let next = @nurbs.curve(left.v, row)
        let roots = []
        for (a, b, ps) in next.spans(lo, hi) {
          for u in homogeneous_span(ps).dot(z).roots() {
            roots.push(a + (b - a) * u)
          }
        }
        roots
      } else {
        h.diff().roots()
      }
      for k in candidates {
        let v = lo + (hi - lo) * k
        if v <= 1.0e-10 || v >= 1 - 1.0e-10 {
          continue
        }
        let f = s.at(t, v)
        if f.point.z.abs() < 1.0e-13 &&
          f.du.z.abs() + f.dv.z.abs() < 1.0e-9 &&
          f.duu.z * f.dvv.z < f.duv.z * f.duv.z {
          return true
        }
      }
    }
  }
  false
}

///|
// Every averaged Hessian along a chord lies in the same intervals.
// If every such matrix has negative determinant, the gradient is
// injective. A hidden closed branch would enclose another critical point.
fn saddle_cell(s : @nurbs.Surface) -> Bool {
  guard second_bounds(s) is Some(a) && second_bounds(s.transpose()) is Some(b) else {
    return false
  }
  let product = (a.low * b.low)
    .max(a.low * b.high)
    .max(a.high * b.low)
    .max(a.high * b.high)
  let mixed = a.mixed_low.max(-a.mixed_high).max(0)
  let size = a.low.abs().max(a.high.abs()) +
    b.low.abs().max(b.high.abs()) +
    a.mixed_low.abs().max(a.mixed_high.abs())
  product - mixed * mixed < -1.0e-12 * size * size
}

///|
// Solve a du² + 2b du dv + c dv² = 0 without dividing by an
// individual diagonal. Either diagonal may vanish on a ruled patch.
fn saddle_rays(f : @nurbs.Frame) -> Array[Vec] {
  let a = f.duu.z
  let b = f.duv.z
  let c = f.dvv.z
  let r = (b * b - a * c).sqrt()
  let d = if b > 0 { -b - r } else { -b + r }
  let x = v(d, a, 0).unit()
  let y = v(c, d, 0).unit()
  [x, x.scale(-1), y, y.scale(-1)]
}

///|
// Retire a box only with one distinct exit per ray. If a branch
// turns too far or a side lies on the section, subdivide instead.
fn SectionField::crossing(
  g : SectionField,
  s : @nurbs.Surface,
  x : Double,
  y : Double,
  w : Double,
  nodes : Array[Saddle],
  segments : Array[(Vec, Vec)],
) -> Bool raise {
  guard saddle_cell(s) &&
    stationary_uv(s) is Some(p) &&
    p.x > 1.0e-10 &&
    p.x < 1 - 1.0e-10 &&
    p.y > 1.0e-10 &&
    p.y < 1 - 1.0e-10 else {
    return false
  }
  fn lift(q : Vec) {
    v(x + q.x * w, y + q.y * w, 0)
  }
  let uv = lift(p)
  let (gap, grad) = g.value(uv)
  guard gap.abs() <= 1.0e-14 && grad.length() < 1.0e-10 else { return false }
  let rays = saddle_rays(s.at(p.x, p.y))
  let exits : Array[Vec] = []
  for flip, chart in [s, s.transpose()] {
    for end in [0.0, 1] {
      for (lo, hi, span) in chart.iso(end).spans(0, 1) {
        let h = homogeneous_span(span).dot(v(0, 0, 1))
        guard h.0.any(a => a.abs() > 1.0e-14) else { return false }
        for t in h.roots() {
          let z = lo + (hi - lo) * t
          let q = if flip == 0 { v(end, z, 0) } else { v(z, end, 0) }
          let jet = s.at(q.x, q.y)
          let slope = if flip == 0 { jet.dv.z } else { jet.du.z }
          guard slope.abs() > 1.0e-10 * (jet.du.z.abs() + jet.dv.z.abs()) else {
            return false
          }
          if !exits.any(r => r.sub(q).length() < 1.0e-11) {
            exits.push(q)
          }
        }
      }
    }
  }
  guard exits.length() == 4 else { return false }
  for ray in rays {
    guard exits
      .filter(q => {
        let d = q.sub(p).unit()
        let score = d.dot(ray)
        score > 0.9 && rays.all(r => r == ray || d.dot(r) < score - 1.0e-6)
      })
      .length() ==
      1 else {
      return false
    }
  }
  for q in exits {
    let end = lift(q)
    let (h, n) = g.value(end)
    guard h.abs() < 1.0e-10 &&
      n.cross(end.sub(uv)).z.abs() > n.length() * end.sub(uv).length() / 3 else {
      return false
    }
  }
  nodes.push({ uv, rays, })
  for q in exits {
    segments.push((uv, lift(q)))
  }
  true
}
