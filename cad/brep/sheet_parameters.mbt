///|
// On one rational Bezier patch, the substitution
// t' = r t / (1 - t + r t), r > 0, multiplies weight i by r^i.
// For two axes these factors must be separable. Compare the complete
// net, including the mixed terms, rather than only its four borders.
fn equivalent_weights(
  a : Array[Array[@nurbs.Pole]],
  b : Array[Array[@nurbs.Pole]],
  tolerance~ : Double = EPS,
) -> Bool {
  if a.length() != b.length() || a[0].length() != b[0].length() {
    return false
  }
  let scale = a[0][0].weight / b[0][0].weight
  let u = if a.length() == 1 {
    1.0
  } else {
    a[1][0].weight / b[1][0].weight / scale
  }
  let v = a[0][1].weight / b[0][1].weight / scale
  let mut row = scale
  for i, ps in a {
    let mut factor = row
    for j, p in ps {
      let q = b[i][j]
      if !(factor > 0 && factor.is_finite()) ||
        p.point.sub(q.point).length() > tolerance ||
        (p.weight - factor * q.weight).abs() >
        (tolerance * 0.001).min(1.0e-10) * p.weight {
        return false
      }
      factor *= v
    }
    row *= u
  }
  true
}

///|
// Positive projective changes fix both endpoints. Corresponding
// Bezier spans can therefore have different knot intervals.
fn equivalent_path(a : @nurbs.Curve, b : @nurbs.Curve) -> Bool raise {
  let left = a.spans(0, 1)
  let right = b.spans(0, 1)
  if left.length() == right.length() {
    let mut same = true
    for i, span in left {
      let agrees = if a.basis.degree == b.basis.degree {
        equivalent_weights([span.2], [right[i].2])
      } else {
        bounded_difference(span.2, right[i].2)
      }
      if !agrees {
        same = false
        break
      }
    }
    if same {
      return true
    }
  }
  let pair = @nurbs.ruled(a, b)
  let first = pair.net[0]
  let last = pair.net[1]
  same_poles(first, last, first[0].weight / last[0].weight)
}

///|
fn equivalent_patch(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  tolerance~ : Double = EPS,
) -> Bool raise {
  if tolerance == EPS && same_support(Spline(a), Spline(b)) {
    return true
  }
  if a.u.degree == b.u.degree && a.v.degree == b.v.degree {
    let us = a.u.breaks()
    let vs = a.v.breaks()
    let xs = b.u.breaks()
    let ys = b.v.breaks()
    if us.length() == xs.length() && vs.length() == ys.length() {
      let mut same = true
      for i in 1..<us.length() {
        if !same {
          break
        }
        for j in 1..<vs.length() {
          let l = a.trim(us[i - 1], us[i], vs[j - 1], vs[j])
          let r = b.trim(xs[i - 1], xs[i], ys[j - 1], ys[j])
          if !equivalent_weights(l.net, r.net, tolerance~) {
            same = false
            break
          }
        }
      }
      if same {
        return true
      }
    }
  }
  let (l, r) = a.aligned(b)
  if (tolerance == EPS && same_support(Spline(l), Spline(r))) ||
    fitted_patch(l, r, tolerance~) {
    return true
  }
  // Start with the smaller substitution. A map may be polynomial
  // in only one direction, even when both surfaces are regular.
  let (x, y) = if a.u.degree + a.v.degree < b.u.degree + b.v.degree {
    (b, a)
  } else {
    (a, b)
  }
  (transferred_patch(x, y, tolerance) catch { _ => false }) ||
  (transferred_patch(y, x, tolerance) catch { _ => false }) ||
  (common_chart_fit(x, y, tolerance) catch { _ => false })
}
