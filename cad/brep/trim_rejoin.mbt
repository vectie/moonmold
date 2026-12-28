///|
// Consecutive restrictions are normalized independently to [0,1].
// Their end speeds are proportional to the two original parameter
// widths. A common tangent alone is insufficient. Continue the longer
// of the adjoining polynomial spans over the shorter and compare the
// full rational rows, allowing one constant weight factor per edge.
fn merge_trim_split(
  left : @nurbs.Curve,
  right : @nurbs.Curve,
) -> @nurbs.Curve? raise {
  let degree = left.basis.degree
  guard degree > 1 && right.basis.degree == degree else { return None }
  let a = left.at(1)
  let b = right.at(0)
  let x = a.tangent.length()
  let y = b.tangent.length()
  guard x > 0 &&
    y > 0 &&
    trim_coincident(a.point, b.point) &&
    trim_coincident(a.tangent.unit(), b.tangent.unit()) else {
    return None
  }
  let t = x / (x + y)
  guard t > 0 && t < 1 else { return None }
  let l = left.spans(0, 1)
  let r = right.spans(0, 1)
  let li = l.length() - 1
  let start = t * l[li].0
  let end = t + (1 - t) * r[0].1
  guard start < t && t < end else { return None }
  let q = (t - start) / (end - start)
  let basis = @nurbs.bezier(degree)
  let controls = if q >= 0.5 {
    @nurbs.curve(basis, l[li].2).spans(0, 1 / q)[0].2
  } else {
    @nurbs.curve(basis, r[0].2).spans(-q / (1 - q), 1)[0].2
  }
  let whole = @nurbs.curve(basis, controls) catch { _ => return None }
  fn agrees(u : Array[@nurbs.Pole], v : Array[@nurbs.Pole]) -> Bool {
    let scale = u[0].weight / v[0].weight
    for k, p in u {
      if !trim_coincident(p.point, v[k].point) ||
        !((p.weight - scale * v[k].weight).abs() <= 1.0e-11 * p.weight) {
        return false
      }
    }
    true
  }
  guard agrees(l[li].2, whole.spans(0, q)[0].2) &&
    agrees(r[0].2, whole.spans(q, 1)[0].2) else {
    return None
  }
  if li == 0 && r.length() == 1 {
    return Some(whole)
  }
  let rows = []
  for i in 0..<li {
    rows.push((t * l[i].1, l[i].2))
  }
  rows.push((end, controls))
  for i in 1..<r.length() {
    rows.push((t + (1 - t) * r[i].1, r[i].2))
  }
  Some(trim_rows_curve(degree, rows))
}

///|
// Join Bezier spans without approximating them. The shared pole appears
// once, so transfer its homogeneous scale to the entire next span.
fn trim_rows_curve(
  degree : Int32,
  rows : Array[(Double, Array[@nurbs.Pole])],
) -> @nurbs.Curve raise {
  let knots = Array::make(degree + 1, 0.0)
  let poles = [rows[0].1[0]]
  for i, (t, ps) in rows {
    let scale = poles[poles.length() - 1].weight / ps[0].weight
    for j in 1..<=degree {
      poles.push({ ..ps[j], weight: ps[j].weight * scale, })
    }
    knots.append(
      Array::make(degree, if i + 1 == rows.length() { 1.0 } else { t }),
    )
  }
  knots.push(1)
  @nurbs.curve(@nurbs.basis(degree, knots), poles)
}

///|
// A smooth outline interpolates its editable points at equal parameter
// intervals. Inserting a point changes the neighbours too. Require every
// old landmark in cyclic order and verify the interpolation rule on all
// current spans before spanning the new point. Never fit through samples.
fn TrimPath::interpolated(
  path : TrimPath,
  edges : Array[@nurbs.Curve],
) -> Array[Int32]? {
  let n = edges.length()
  let m = path.corners.length()
  guard n > m && m >= 3 else { return None }
  let ps = edges.map(c => c.poles[0].point)
  for i, c in edges {
    let p = ps[i]
    let q = ps[(i + 1) % n]
    guard c.basis.degree == 3 &&
      c.poles.length() == 4 &&
      c.poles.all(x => x.weight == c.poles[0].weight) &&
      trim_coincident(
        c.poles[1].point,
        p.add(q.sub(ps[(i + n - 1) % n]).scale(1.0 / 6)),
      ) &&
      trim_coincident(
        c.poles[2].point,
        q.sub(ps[(i + 2) % n].sub(p).scale(1.0 / 6)),
      ) else {
      return None
    }
  }
  let ids = []
  let mut distance = 0
  for i, p in path.corners {
    guard ps.search_by(q => trim_coincident(p, q)) is Some(j) else {
      return None
    }
    if i > 0 {
      distance += (j + n - ids[i - 1]) % n
    }
    ids.push(j)
  }
  guard distance < n else { return None }
  Some(ids)
}
