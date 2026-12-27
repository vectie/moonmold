///|
// Multiply homogeneous numerator and denominator by the same positive
// B-spline weight function. Both curves have full multiplicity at the
// same breaks, so multiplication is local to each Bernstein span.
fn with_factor(c : Curve, factor : Curve) -> Curve raise {
  let n = c.basis.degree
  let m = factor.basis.degree
  let d = n + m
  let breaks = c.basis.breaks()
  let knots = Array::make(d + 1, 0.0)
  let poles : Array[Pole] = []
  // For each output k, the coefficient of (i,j) is
  // C(n,i) C(m,j) / C(n+m,k), i+j=k.
  fn row(p : Int32) -> Array[Double] {
    let a = [1.0]
    for i in 0..<p {
      a.push(a[i] * (p - i).to_double() / (i + 1).to_double())
    }
    a
  }
  let a = row(n)
  let b = row(m)
  let total = row(d)
  for span in 0..<(breaks.length() - 1) {
    for k in 0..<=d {
      if k == 0 && span > 0 {
        continue
      }
      let s = sum()
      for j in (k - n).max(0)..<=k.min(m) {
        let i = k - j
        s.add(
          c.poles[span * n + i],
          factor.poles[span * m + j].weight * a[i] * b[j] / total[k],
        )
      }
      poles.push({ point: s.point(), weight: s.w, })
    }
    knots.append(Array::make(d, breaks[span + 1]))
  }
  knots.push(1)
  curve(basis(d, knots), poles)
}

///|
// Append natural cubic cardinal functions to the family. A shared
// denominator lets linear combinations operate on Euclidean poles
// even when different guides have different weight functions.
fn gordon_basis(
  family : Array[Curve],
  ts : Array[Double],
) -> Array[Curve] raise {
  let cardinals = ts.mapi((i, _) => {
    spline(ts, ts.mapi((j, _) => v(if i == j { 1 } else { 0 }, 0, 0)))
  })
  let rows = compatible(family + cardinals)
  let factors : Array[Curve] = []
  let weights : Array[Array[Double]] = []
  let normalized = rows.map(c => {
    let poles = c.poles.map(p => { ..p, weight: p.weight / c.poles[0].weight, })
    let row = curve(c.basis, poles)
    let ws = poles.map(p => p.weight)
    if !ws.all(w => w == 1) && !weights.contains(ws) {
      weights.push(ws)
      factors.push(row)
    }
    row
  })
  if factors.is_empty() {
    return normalized
  }
  compatible(
    normalized.map(c => {
      let ws = c.poles.map(p => p.weight)
      let mut r = c
      for i, factor in factors {
        if weights[i] != ws {
          r = with_factor(r, factor)
        }
      }
      r
    }),
  )
}
