///|
// Subdividing near a flat zero shrinks the signed coefficients
// without shrinking the error in the input heights. Carry the
// same model-space resolution through homogeneous differences.
fn span_stations(
  ps : Array[@nurbs.Pole],
  row : Array[Double],
  interior_start : Bool,
) -> Array[Double] {
  let noise = ps.fold(init=0.0, (m, p) => m.max(p.weight)) * 1.0e-12
  let ts = station_roots(row, noise~)
  if interior_start && row[0].abs() <= 1.0e-12 * ps[0].weight {
    ts.insert(0, 0.0)
  }
  ts
}

///|
// High-degree projected determinants lose repeated roots on
// conversion to powers. Isolate derivative roots recursively in
// Bernstein form and evaluate each bracket on the original row.
fn station_roots(row : Array[Double], noise~ : Double = 0) -> Array[Double] {
  let scale = row.fold(init=0.0, (m, v) => m.max(v.abs()))
  if row.length() < 2 ||
    scale == 0 ||
    row.all(x => x > 0) ||
    row.all(x => x < 0) {
    return []
  }
  let diff = Array::makei(row.length() - 1, i => row[i + 1] - row[i])
  let stops = [0.0] + station_roots(diff, noise=2 * noise) + [1.0]
  let tol = (scale * 2.0e-14).max(noise)
  let roots = []
  let mut left = row[0]
  for i in 1..<stops.length() {
    let mut lo = stops[i - 1]
    let mut hi = stops[i]
    let right = view_value(row, hi)
    if left.abs() > tol && right.abs() > tol && (left < 0) != (right < 0) {
      for _ in 0..<52 {
        let mid = (lo + hi) / 2
        if (view_value(row, mid) < 0) == (left < 0) {
          lo = mid
        } else {
          hi = mid
        }
      }
      roots.push((lo + hi) / 2)
    } else if right.abs() <= tol && hi < 1 {
      roots.push(hi)
    }
    left = right
  }
  roots
}

///|
// A plane can meet a spline along an entire stationary isocurve.
// Work on the signed homogeneous numerator. Each full zero at fixed
// u is a root of every coefficient curve in u. Choose the strongest
// column to propose cuts, then check the complete control net.
fn section_stations(s : @nurbs.Surface) -> Array[Double] raise {
  let mut col = 0
  let mut size = 0.0
  for row in s.net {
    for j, p in row {
      if p.point.z.abs() * p.weight > size {
        col = j
        size = p.point.z.abs() * p.weight
      }
    }
  }
  let path = @nurbs.curve(s.u, s.net.map(row => row[col]))
  let cuts = s.u.breaks()
  for (a, b, poles) in path.spans(0, 1) {
    for root in station_roots(poles.map(p => p.point.z * p.weight)) {
      let t = a + (b - a) * root
      if !cuts.any(x => (x - t).abs() < 1.0e-12) &&
        s.iso(t).poles.all(p => p.point.z.abs() < 1.0e-12) {
        cuts.push(t)
      }
    }
  }
  cuts.sort()
  cuts
}

///|
// Every Bernstein basis function is positive inside a knot cell.
// One strict coefficient and no opposing sign therefore certify the
// whole open cell. Leave mixed and wholly coincident cells unresolved.
fn section_sign(s : @nurbs.Surface) -> Bool? {
  let mut low = 0.0
  let mut high = 0.0
  for row in s.net {
    for p in row {
      low = low.min(p.point.z)
      high = high.max(p.point.z)
    }
  }
  if low >= -1.0e-12 && high > 1.0e-12 {
    Some(true)
  } else if high <= 1.0e-12 && low < -1.0e-12 {
    Some(false)
  } else {
    None
  }
}

///|
// The same sign changes bound a material section and separate
// front-facing from back-facing patches in an orthographic view.
fn sign_grid(
  s : @nurbs.Surface,
) -> (Array[Double], Array[Double], Array[Array[Bool]])? raise {
  let us = section_stations(s)
  let vs = section_stations(s.transpose())
  let signs : Array[Array[Bool]] = []
  for i in 1..<us.length() {
    let row = []
    for j in 1..<vs.length() {
      let cell = s.trim(us[i - 1], us[i], vs[j - 1], vs[j])
      guard section_sign(cell) is Some(sign) else { return None }
      row.push(sign)
    }
    signs.push(row)
  }
  Some((us, vs, signs))
}

///|
fn Pair::clip_separator(
  pair : Pair,
  curves : Array[Curve],
  c : Curve,
  forward : Bool,
) -> Unit raise {
  let stops = []
  for p in pair.events {
    if c.parameter(p) is Some(t) {
      stops.push(t)
    }
  }
  for piece in c.pieces(stops) {
    if pair.within(piece.at(0.5)) {
      guard pair.within(piece.at(0)) && pair.within(piece.at(1)) else {
        fail("Unresolved section trim")
      }
      curves.push(if forward { piece } else { piece.reverse() })
    }
  }
}

///|
// An odd-order zero separates two signs even when the gradient
// vanishes. An even-order touch adds no material boundary. Orient
// the retained isocurves with material on the left before clipping.
fn Pair::singular_section(
  pair : Pair,
  net : @nurbs.Surface,
) -> Array[Curve]? raise {
  guard pair.b.patch.surface is Plane(o, n) else { return None }
  // Keep the original weights so the zero tests are in model units
  // even when every weight is rescaled by the same factor.
  let s = @nurbs.surface(
    net.u,
    net.v,
    net.net.map(row => {
      row.map(p => { ..p, point: v(0, 0, p.point.sub(o).dot(n)), })
    }),
  )
  guard sign_grid(s) is Some((us, vs, signs)) else {
    guard singular_branches(net, s) is Some(branches) else { return None }
    let curves = []
    for branch in branches {
      if branch.crossing {
        pair.clip_separator(curves, branch.edge, pair.a.patch.positive)
      }
    }
    return Some(curves)
  }
  let curves = []
  let positive = pair.a.patch.positive
  let transposed = net.transpose()
  for i, row in signs {
    for j, above in row {
      if i > 0 && above != signs[i - 1][j] {
        pair.clip_separator(
          curves,
          Rational(net.iso(us[i]), vs[j], vs[j + 1]),
          positive != above,
        )
      }
      if j > 0 && above != row[j - 1] {
        pair.clip_separator(
          curves,
          Rational(transposed.iso(vs[j]), us[i], us[i + 1]),
          positive == above,
        )
      }
    }
  }
  Some(curves)
}
