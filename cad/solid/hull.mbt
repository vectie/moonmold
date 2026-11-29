///|
pub fn convex_hull_prism(points : Array[Vec], h : Double) -> Solid {
  let p = points.copy()
  p.sort_by((a, b) => {
    if a.x < b.x {
      -1
    } else if a.x > b.x {
      1
    } else if a.y < b.y {
      -1
    } else if a.y > b.y {
      1
    } else {
      0
    }
  })
  let lower : Array[Vec] = []
  let upper : Array[Vec] = []
  for point in p {
    while lower.length() >= 2 {
      let n = lower.length()
      if lower[n - 1].sub(lower[n - 2]).cross(point.sub(lower[n - 1])).z >
        0.000000001 {
        break
      }
      let _ = lower.pop()
    }
    lower.push(point)
  }
  for point in p.rev() {
    while upper.length() >= 2 {
      let n = upper.length()
      if upper[n - 1].sub(upper[n - 2]).cross(point.sub(upper[n - 1])).z >
        0.000000001 {
        break
      }
      let _ = upper.pop()
    }
    upper.push(point)
  }
  let _ = lower.pop()
  let _ = upper.pop()
  prism(lower + upper, h)
}
