///|
/// Extract each directed Bezier span with the blossom of the original
/// curve. Continue the terminal polynomial spans for outside limits.
///
/// ```mbt check
/// test {
///   let c = @nurbs.interpolate([@solid.v(0, 0, 0), @solid.v(4, 0, 0)]).0
///   assert_true((c.spans(0.75, 0.25)[0].2[0].point.x - 3).abs() < 1.0e-10)
/// }
/// ```
pub fn Curve::spans(
  c : Curve,
  a : Double,
  b : Double,
) -> Array[(Double, Double, Array[Pole])] {
  let p = c.basis.degree
  let knots = c.basis.knots
  let out = []
  let start = a.min(b)
  let end = a.max(b)
  for k in p..<c.poles.length() {
    let left = if k == p { start } else { start.max(knots[k]) }
    let right = if k + 1 == c.poles.length() {
      end
    } else {
      end.min(knots[k + 1])
    }
    if left >= right {
      continue
    }
    // At two saturated knots the existing p+1 controls already
    // form the exact Bezier span. Clipped or continued intervals
    // and lower knot multiplicities still need the blossom.
    let row = if knots[k - p + 1] == left &&
      knots[k] == left &&
      knots[k + 1] == right &&
      knots[k + p] == right {
      c.poles[k - p:k + 1].to_owned()
    } else {
      Array::makei(p + 1, i => {
        let work = Array::makei(p + 1, j => c.poles[k - p + j])
        for r in 1..<=p {
          let t = if r <= p - i { left } else { right }
          for j = p; j >= r; j = j - 1 {
            let index = k - p + j
            let u = (t - knots[index]) /
              (knots[index + p - r + 1] - knots[index])
            work[j] = work[j - 1].mix(work[j], u)
          }
        }
        work[p]
      })
    }
    if b > a {
      out.push(((left - a) / (b - a), (right - a) / (b - a), row))
    } else {
      out.push(((right - a) / (b - a), (left - a) / (b - a), row.rev()))
    }
  }
  if b > a {
    out
  } else {
    out.rev()
  }
}

///|
/// Preserve the basis and weights under rigid placement.
///
/// ```mbt check
/// test {
///   let c = @nurbs.interpolate([@solid.v(0, 0, 0), @solid.v(4, 0, 0)]).0
///   assert_true(c.placed(@solid.identity()) == c)
/// }
/// ```
pub fn Curve::placed(c : Curve, frame : @solid.Frame) -> Curve {
  { ..c, poles: c.poles.map(p => { ..p, point: frame.point(p.point), }), }
}
