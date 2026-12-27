///|
// A directional maximum is on a trim or at an interior stationary
// point. Bound the sign of d(X/W) using dX - z*dW for every z in the
// positive-weight hull. Strict monotonicity excludes stationary points.
fn monotone_axis(
  net : @nurbs.Surface,
  d : Vec,
  low : Double,
  high : Double,
) -> Bool {
  let mut pos = true
  let mut neg = true
  for row in net.net {
    for i in 1..<row.length() {
      let a = row[i - 1]
      let b = row[i]
      for z in [low, high] {
        let step = (b.point.dot(d) - z) * b.weight -
          (a.point.dot(d) - z) * a.weight
        pos = pos && step > 0
        neg = neg && step < 0
      }
      if !pos && !neg {
        return false
      }
    }
  }
  true
}

///|
fn Domain::upper(
  domain : Domain,
  s : @nurbs.Surface,
  d : Vec,
  edge : Double,
) -> Double {
  let mut budget = 2048
  let mut witness = edge
  fn visit(net : @nurbs.Surface, depth : Int32) -> Double {
    let mut high = -1.0e50
    let mut low = 1.0e50
    let mut dx = 0.0
    let mut dy = 0.0
    for i, row in net.net {
      for j, p in row {
        let h = p.point.dot(d)
        high = high.max(h)
        low = low.min(h)
        if i > 0 {
          dx = dx.max((h - net.net[i - 1][j].point.dot(d)).abs())
        }
        if j > 0 {
          dy = dy.max((h - row[j - 1].point.dot(d)).abs())
        }
      }
    }
    if high <= witness + 1.0e-8 || depth >= 64 || budget <= 0 {
      return high
    }
    budget -= 1
    if monotone_axis(net, d, low, high) ||
      monotone_axis(net.transpose(), d, low, high) {
      return witness
    }
    // A connected cell wholly above all boundary extrema cannot
    // cross a trim. One membership query then decides the entire cell.
    if low > edge + EPS {
      if !domain.contains(net.at(0.5, 0.5).point) {
        return witness
      }
      let (sample, upper) = net.maximum(d)
      witness = witness.max(sample)
      return upper
    }
    let work = if dy > dx { net.transpose() } else { net }
    let (a, b) = work.split(0.5) catch { _ => return high }
    visit(a, depth + 1).max(visit(b, depth + 1))
  }
  visit(s, 0).max(witness)
}
