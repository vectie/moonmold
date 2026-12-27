///|
/// Enclose a directional maximum by subdividing the positive-weight
/// control hull. The lower witness is on the surface. A refinement
/// limit preserves the remaining upper bound instead of silently
/// replacing it with a high sample.
pub fn Surface::maximum(
  s : Surface,
  axis : Vec,
  tolerance~ : Double = 1.0e-8,
) -> (Double, Double) {
  let mut witness = s.net[0][0].point.dot(axis)
  let mut budget = 2048
  fn bound(net : Surface, depth : Int32) -> Double {
    let mut upper = -1.0e300
    let mut du = 0.0
    let mut dv = 0.0
    for i, row in net.net {
      for j, p in row {
        let z = p.point.dot(axis)
        upper = upper.max(z)
        if i > 0 {
          du = du.max((z - net.net[i - 1][j].point.dot(axis)).abs())
        }
        if j > 0 {
          dv = dv.max((z - row[j - 1].point.dot(axis)).abs())
        }
        if (i == 0 || i + 1 == net.net.length()) &&
          (j == 0 || j + 1 == row.length()) {
          witness = witness.max(z)
        }
      }
    }
    if upper <= witness + tolerance || depth >= 64 || budget <= 0 {
      return upper
    }
    budget -= 1
    witness = witness.max(net.at(0.5, 0.5).point.dot(axis))
    if upper <= witness + tolerance {
      return upper
    }
    let work = if dv > du { net.transpose() } else { net }
    let (a, b) = work.split(0.5) catch { _ => return upper }
    let first = a.at(0.5, 0.5).point.dot(axis) >= b.at(0.5, 0.5).point.dot(axis)
    let left = bound(if first { a } else { b }, depth + 1)
    let right = bound(if first { b } else { a }, depth + 1)
    left.max(right)
  }
  let high = bound(s, 0)
  (witness, high.max(witness))
}
