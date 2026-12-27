///|
// For a rational Bezier P/W and a cubic Q, bound (P-WQ)/W using
// the Bernstein product coefficients and the positive denominator.
// Equal weights with degree <= 3 give an exact Hermite span.
fn bounded_cubic(c : @nurbs.Curve, q : Array[Vec]) -> Bool {
  let n = c.basis.degree
  for k in 0..<=(n + 3) {
    let mut error = v(0, 0, 0)
    let mut w = 0.0
    for j in 0..<=3 {
      let i = k - j
      if i < 0 || i > n {
        continue
      }
      let p = c.poles[i]
      let a = p.weight * choose(n, i) * choose(3, j)
      error = error.add(p.point.sub(q[j]).scale(a))
      w += a
    }
    if !(error.length() <= w * EPS / 16) {
      return false
    }
  }
  true
}

///|
fn spline_trace(c : @nurbs.Curve) -> Curve raise {
  let poles = [c.poles[0].point]
  fn span(piece : @nurbs.Curve, depth : Int32) -> Unit raise {
    let p = piece.at(0)
    let q = piece.at(1)
    let x = p.point.add(p.tangent.scale(1.0 / 3))
    let y = q.point.sub(q.tangent.scale(1.0 / 3))
    if bounded_cubic(piece, [p.point, x, y, q.point]) {
      guard poles.length() + 3 <= 3073 else {
        fail("Spline edge exceeds trim capacity")
      }
      poles.append([x, y, q.point])
      return
    }
    guard depth < 20 else { fail("Spline boundary tolerance unresolved") }
    let (a, b) = piece.split(0.5)
    span(a, depth + 1)
    span(b, depth + 1)
  }
  let mut rest = c
  // Read the next actual knot from the normalized remainder. A
  // recomputed quotient can create a second, nearly coincident knot.
  while rest.poles.length() > rest.basis.degree + 1 {
    let (a, b) = rest.split(rest.basis.knots[rest.basis.degree + 1])
    span(a, 0)
    rest = b
  }
  span(rest, 0)
  match poles {
    [a, b, d, e] => Bezier(a, b, d, e)
    _ => Trace(poles)
  }
}
