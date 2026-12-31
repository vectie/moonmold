///|
// Jacobi relaxation of control points with the perimeter locked. A locked
// second ring preserves the boundary derivatives as well as positions.
fn fair_net(
  s : @nurbs.Surface,
  count : Int32,
  amount : Double,
  limit : Double,
  locked : Bool,
) -> @nurbs.Surface raise {
  let n = s.net.length()
  let m = s.net[0].length()
  let keep = if locked { 2 } else { 1 }
  guard count >= 1 &&
    count <= 256 &&
    amount > 0 &&
    amount <= 1 &&
    limit > 0 &&
    n > 2 * keep &&
    m > 2 * keep else {
    fail(
      "Choose a net with free interior poles, 1–256 steps, strength in (0,1] and a displacement limit",
    )
  }
  let mut grid = s.net
  for _ in 0..<count {
    let next = grid.map(row => row.copy())
    for i in keep..<(n - keep) {
      for j in keep..<(m - keep) {
        let p = grid[i][j]
        let mean = grid[i - 1][j].point
          .add(grid[i + 1][j].point)
          .add(grid[i][j - 1].point)
          .add(grid[i][j + 1].point)
          .scale(0.25)
        let original = s.net[i][j].point
        let step = p.point.add(mean.sub(p.point).scale(amount)).sub(original)
        let point = original.add(
          if step.length() > limit {
            step.scale(limit / step.length())
          } else {
            step
          },
        )
        next[i][j] = { ..p, point, }
      }
    }
    grid = next
  }
  @nurbs.surface(s.u, s.v, grid)
}

///|
fn Timeline::quality(t : Timeline) -> Json raise {
  let rows : Array[Json] = t
    .patches()
    .mapi((i, patch) => {
      let net = patch.build()
      let mut peak = 0.0
      let mut unknown = 0
      let mut where_at = (0.0, 0.0)
      for a in 0..<=16 {
        for b in 0..<=16 {
          let u = a.to_double() / 16
          let w = b.to_double() / 16
          try {
            let (gaussian, mean) = net.at(u, w).curvature()
            let k = mean.abs() + (mean * mean - gaussian).max(0).sqrt()
            if k > peak {
              peak = k
              where_at = (u, w)
            }
          } catch {
            _ => unknown += 1
          }
        }
      }
      {
        "index": i,
        "poles": [net.net.length(), net.net[0].length()],
        "sampled_peak_per_mm": peak,
        "uv": Json(where_at),
        "unknown": unknown,
      }
    })
  {
    "scope": "17x17 support samples including trimmed-away regions",
    "surfaces": Json(rows),
  }
}
