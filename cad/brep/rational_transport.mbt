///|
// For a circle, the radial unit vector is affine in the path point.
// The binormal stays fixed under parallel transport. Test plane and
// circle identities coefficient by coefficient on every rational span.
priv struct CircleFrame {
  centre : Vec
  radial : Vec
  normal : Vec
  radius : Double
}

///|
fn CircleFrame::accepts(c : CircleFrame, row : Array[@nurbs.Pole]) -> Bool {
  let n = row.length() - 1
  let tol = (1.0e-9 / c.radius).min(1.0e-12)
  let r = row.map(p => p.point.sub(c.centre).scale(1 / c.radius))
  for i, p in r {
    guard p.dot(c.normal).abs() <= tol else { return false }
    // Positive projective angular speed. The derivative numerator
    // is a positive combination of ordered control-pair cross products.
    for j in 0..<i {
      guard r[j].cross(p).dot(c.normal) > 0 else { return false }
    }
  }
  for k in 0..<=(2 * n) {
    let mut residual = 0.0
    let mut weight = 0.0
    for i in (k - n).max(0)..<=k.min(n) {
      let j = k - i
      let w = choose(n, i) * choose(n, j) * row[i].weight * row[j].weight
      residual += w * (r[i].dot(r[j]) - 1)
      weight += w
    }
    guard residual.abs() <= tol * weight else { return false }
  }
  true
}

///|
// On each common Bezier interval multiply the path and local
// section in homogeneous coordinates. This retains profile weights
// and path speed, including variable sections and local guide knots.
fn rational_transport(
  profiles : Array[@nurbs.Surface],
  path : @nurbs.Curve,
  first : Frame,
  ts : Array[Double],
) -> Array[@nurbs.Surface]? raise {
  let jet = path.at(0)
  let bend = first.z.cross(jet.acceleration)
  let circle = if bend.length() > EPS {
    let normal = bend.unit()
    let radial = first.z.cross(normal)
    let radius = jet.tangent.dot(jet.tangent) / bend.length()
    Some(CircleFrame::{
      normal,
      radial,
      radius,
      centre: first.origin.sub(radial.scale(radius)),
    })
  } else {
    None
  }
  let routes = []
  let frames = [first]
  for k in 1..<ts.length() {
    let (a, b) = (ts[k - 1], ts[k])
    guard path.spans(a, b) is [(_, _, row)] else { return None }
    if circle is Some(c) {
      guard c.accepts(row) else { return None }
    } else {
      for i, p in row {
        guard p.point.sub(first.origin).cross(first.z).length() <= 1.0e-12 &&
          (i == 0 || p.point.sub(row[i - 1].point).dot(first.z) > 0) else {
          return None
        }
      }
    }
    routes.push(row)
    let mid = carry(frames[k - 1], path.at((a + b) / 2))
    frames.push(carry(mid, path.at(b)))
  }
  fn placed(p : Vec, offset : Vec) {
    let q = first.direction(offset)
    if circle is Some(c) {
      p
      .add(p.sub(c.centre).scale(c.radial.dot(q) / c.radius))
      .add(c.normal.scale(c.normal.dot(q)))
    } else {
      p.add(q)
    }
  }
  let walls = []
  for s in profiles {
    let n = path.basis.degree
    let m = s.u.degree
    let degree = n + m
    let knots = Array::make(degree + 1, 0.0)
    let net : Array[Array[@nurbs.Pole]] = []
    let columns = s.transpose().net.map(poles => @nurbs.curve(s.u, poles))
    for k, route in routes {
      let rows = []
      for column in columns {
        guard column.spans(ts[k], ts[k + 1]) is [(_, _, poles)] else {
          return None
        }
        rows.push(poles)
      }
      let begin = if k == 0 { 0 } else { 1 }
      for h in begin..<=degree {
        net.push(
          rows.map(row => {
            let mut total = 0.0
            let mut point = v(0, 0, 0)
            for i in (h - m).max(0)..<=h.min(n) {
              let j = h - i
              let w = choose(n, i) *
                choose(m, j) *
                route[i].weight *
                row[j].weight
              point = point.add(placed(route[i].point, row[j].point).scale(w))
              total += w
            }
            {
              point: point.scale(1 / total),
              weight: total / choose(degree, h),
            }
          }),
        )
      }
      knots.append(Array::make(degree, ts[k + 1]))
    }
    knots.push(1)
    walls.push(@nurbs.surface(@nurbs.basis(degree, knots), s.v, net))
  }
  check_sweep_spans(walls, frames)
  Some(walls)
}
