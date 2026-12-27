///|
// Convert the homogeneous Bernstein coordinates of a single knot
// span to power coefficients for the existing implicit intersection.
fn homogeneous_span(poles : Array[@nurbs.Pole]) -> Path {
  let n = poles.length() - 1
  let coords = Array::make(n + 1, v(0, 0, 0))
  let w = Array::make(n + 1, 0.0)
  for i, p in poles {
    for j in i..<=n {
      let a = p.weight *
        choose(n, i) *
        choose(n - i, j - i) *
        (if (j - i) % 2 == 0 { 1.0 } else { -1.0 })
      coords[j] = coords[j].add(p.point.scale(a))
      w[j] += a
    }
  }
  { coeff: coords, weight: Poly(w), }
}

///|
fn Poly::diff(p : Poly) -> Poly {
  Poly(Array::makei(p.0.length() - 1, i => (i + 1).to_double() * p.0[i + 1]))
}

///|
// Include every knot before checking support, computing moments or
// integrating a trim. Reversal must reverse the knot order too.
fn Curve::partitions(c : Curve, count : Int32) -> Array[Double] {
  if c is Rational(net, a, b) {
    let out = [0.0, 1.0]
    for k in net.basis.breaks() {
      let t = (k - a) / (b - a)
      if t > 0 && t < 1 {
        out.push(t)
      }
    }
    out.sort()
    return out
  }
  let n = match c {
    Trace(poles) => poles.length() / 3
    _ => count
  }
  Array::makei(n + 1, i => i.to_double() / n.to_double())
}
