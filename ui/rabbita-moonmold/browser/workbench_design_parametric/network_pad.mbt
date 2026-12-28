///|
// A rectangular sketch controls the footprint, even when its seam or
// winding changes. Both curve families pass through the same nine
// values. Moving an intermediate station rebuilds all incident curves.
fn network_pad(
  trims : Array[(String, Trim)],
  h : Array[Double],
  u : Double,
  w : Double,
) -> @brep.Construction raise {
  guard h.length() == 9 &&
    h.all(z => z > 0 && z <= 10000) &&
    u > 0 &&
    u < 1 &&
    w > 0 &&
    w < 1 else {
    fail(
      "Keep each crossing above the datum and both middle stations between 0 and 1",
    )
  }
  let points = rectangle_marks(trims, u, w)
  let xs = [0.0, u, 1]
  let ys = [0.0, w, 1]
  fn point(i : Int32, j : Int32) -> @solid.Vec {
    let p = points[j * 3 + i]
    @solid.v(p.x, p.y, h[j * 3 + i])
  }
  let rows = xs.mapi((i, _) => @nurbs.spline(ys, ys.mapi((j, _) => point(i, j))))
  let guides = ys.mapi((j, _) => {
    @nurbs.spline(xs, xs.mapi((i, _) => point(i, j)))
  })
  NetworkPad(xs, rows, ys, guides)
}

///|
fn rectangle_marks(
  trims : Array[(String, Trim)],
  u : Double,
  w : Double,
) -> Array[V3] raise {
  let message = "Draw an axis-aligned rectangle with four straight edges"
  guard trims.length() == 4 else { fail(message) }
  let corners = trims.map(item => {
    guard item.1 is Line(a, b) && (a.x == b.x) != (a.y == b.y) else {
      fail(message)
    }
    a
  })
  guard grid_marks(corners, u, w) is Some(points) else { fail(message) }
  points
}

///|
fn grid_marks(points : Array[V3], u : Double, w : Double) -> Array[V3]? {
  guard points.length() == 4 && u > 0 && u < 1 && w > 0 && w < 1 else {
    return None
  }
  let mut x = points[0].x
  let mut y = points[0].y
  let mut right = x
  let mut top = y
  for p in points {
    x = x.min(p.x)
    y = y.min(p.y)
    right = right.max(p.x)
    top = top.max(p.y)
  }
  guard x < right && y < top else { return None }
  for a in [x, right] {
    for b in [y, top] {
      guard points.any(p => p.x == a && p.y == b) else { return None }
    }
  }
  let xs = [x, x + (right - x) * u, right]
  let ys = [y, y + (top - y) * w, top]
  Some(Array::makei(9, i => vec(xs[i % 3], ys[i / 3], 0)))
}
