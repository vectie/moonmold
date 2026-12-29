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
  reuse~ : Bool = false,
) -> Array[Curve] raise {
  let cardinals = ts.mapi((i, _) => {
    spline(ts, ts.mapi((j, _) => v(if i == j { 1 } else { 0 }, 0, 0)))
  })
  // A section sampled on the network already carries the common
  // denominator. Recover it from the original, lower-degree family
  // before considering products with the elevated sections.
  let degree = family.fold(init=3, (d, c) => d.max(c.basis.degree))
  if reuse && degree > 3 {
    let base = family.filter(c => c.basis.degree < degree)
    let high = family.filter(c => c.basis.degree == degree)
    if !base.is_empty() && !high.is_empty() {
      let lower = common_weights(base + cardinals)
      let all = compatible(lower + high)
      let target = all[0]
      let mut i = 0
      let mut j = lower.length()
      let result = []
      for c in family {
        if c.basis.degree < degree {
          result.push(all[i])
          i += 1
        } else {
          let row = all[j]
          if !shares_denominator(row, target) {
            return common_weights(family + cardinals)
          }
          result.push(
            curve(
              target.basis,
              row.poles.mapi((k, p) => { ..p, weight: target.poles[k].weight, }),
            ),
          )
          j += 1
        }
      }
      result.append(all[base.length():lower.length()].to_owned())
      return result
    }
  }
  common_weights(family + cardinals)
}

///|
// Positive rational basis functions form a partition of unity. A
// relative perturbation e of each normalized weight moves a point by
// at most e/(1-e) times the pole diameter. Allow only evaluation
// roundoff and bound the displacement even for very large profiles.
fn shares_denominator(row : Curve, target : Curve) -> Bool {
  let origin = row.poles[0]
  let mut radius = 0.0
  let mut error = 0.0
  for k, p in row.poles {
    let ratio = target.poles[k].weight /
      target.poles[0].weight /
      (p.weight / origin.weight)
    guard (ratio - 1).abs() <= 4.0e-15 else { return false }
    error = error.max((ratio - 1).abs())
    radius = radius.max(p.point.sub(origin.point).length())
  }
  2.0 * radius * error <= 1.0e-12 * (1 - error)
}

///|
fn common_weights(family : Array[Curve]) -> Array[Curve] raise {
  let rows = compatible(family)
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
