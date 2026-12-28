///|
// On a shared chart a repeated branch of a quadratic gap has a
// rational parameterization. Verify B² = A*C as a Bernstein identity
// over the entire interval before using v = B/A. The gap is
// A(u) v² - 2 B(u) v + C(u), up to a positive denominator.
fn repeated_branch(tile : @nurbs.Surface) -> @nurbs.Curve? raise {
  let d = tile.v.degree
  guard d >= 2 && tile.net[0].length() == d + 1 else { return None }
  let a = []
  let b = []
  let c = []
  for row in tile.net {
    let p = row[0].point.z
    let q = (p - row[1].point.z) * d.to_double() / 2
    let r = row[d].point.z - p + 2 * q
    // Verify degree reduction when either input has been elevated.
    for i, pole in row {
      let x = i.to_double() / d.to_double()
      let y = (i * (i - 1)).to_double() / (d * (d - 1)).to_double()
      if (p - 2 * q * x + r * y - pole.point.z).abs() > 1.0e-12 {
        return None
      }
    }
    a.push(r)
    b.push(q)
    c.push(p)
  }
  let sign = if a[0] > 0 { 1.0 } else { -1.0 }
  guard a.all(x => x * sign > 1.0e-12) else { return None }
  let bb = bernstein_product(b, b)
  let ac = bernstein_product(a, c)
  let aa = bernstein_product(a, a)
  for i, h in bb {
    if (h - ac[i]).abs() > 1.0e-13 * aa[i] {
      return None
    }
  }
  let x = bernstein_product(a, [0, 1])
  let y = bernstein_product(b, [1, 1])
  let w = bernstein_product(a, [1, 1])
  // Undo redundant degree elevation before composing with the support.
  let mut h = x.mapi((i, k) => v(k, y[i], w[i]).scale(sign))
  while h.length() > 2 {
    let n = h.length() - 1
    let row = [h[0]]
    for i in 1..<n {
      let t = i.to_double() / n.to_double()
      row.push(h[i].sub(row[i - 1].scale(t)).scale(1 / (1 - t)))
    }
    guard row[n - 1].sub(h[n]).length() <= 1.0e-13 * h[n].z &&
      row.all(p => p.z > 0) else {
      break
    }
    h = row
  }
  Some(
    @nurbs.curve(
      @nurbs.bezier(h.length() - 1),
      h.map(p => { point: v(p.x / p.z, p.y / p.z, 0), weight: p.z / h[0].z, }),
    ),
  )
}

///|
// Clip the repeated graph to the chart rectangle before lifting it.
// Each U knot span can have a different rational expression.
fn SectionField::tangent_graph(field : SectionField) -> Array[Curve]? raise {
  guard field.common && field.numerator() is Some(net) else { return None }
  for flip in [false, true] {
    let s = if flip { net.transpose() } else { net }
    let base = if flip { field.net.transpose() } else { field.net }
    let us = s.u.breaks()
    let lines = []
    let mut complete = true
    for i in 1..<us.length() {
      let lo = us[i - 1]
      let hi = us[i]
      guard repeated_branch(s.trim(lo, hi, 0, 1)) is Some(path) else {
        complete = false
        break
      }
      let support = base.trim(lo, hi, 0, 1)
      for uv in clip_v_domain(path) {
        lines.push(Curve::Rational(lift_trim(support, uv), 0, 1))
      }
    }
    if complete && !lines.is_empty() {
      return Some(lines)
    }
  }
  None
}

///|
// The path already lies in the U interval. Split at both V walls
// before lifting, keeping only open spans inside the support.
fn clip_v_domain(path : @nurbs.Curve) -> Array[@nurbs.Curve] raise {
  let graph = Curve::Rational(path, 0, 1)
  let y = v(0, 1, 0)
  let stops = [0.0, 1.0]
  for t in [0.0, 1] {
    stops.append(graph.pierce(Plane(y.scale(t), y)))
  }
  stops.sort()
  let paths = []
  for i in 1..<stops.length() {
    let a = stops[i - 1]
    let b = stops[i]
    if b - a <= 1.0e-12 {
      continue
    }
    let t = graph.at((a + b) / 2).y
    if t > 0 && t < 1 {
      paths.push(subcurve_uv(path, a, b))
    }
  }
  paths
}
