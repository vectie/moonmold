///|
// Bernstein coefficients of the difference of two rational curves,
// multiplied by both positive denominators. The positive common
// factor C(m+n,k) cancels from numerator and denominator.
fn control_differences(
  a : Array[@nurbs.Pole],
  b : Array[@nurbs.Pole],
) -> Array[Vec] {
  let m = a.length() - 1
  let n = b.length() - 1
  let coeff = a.mapi((i, p) => p.weight * choose(m, i))
  let other = b.mapi((i, p) => p.weight * choose(n, i))
  Array::makei(m + n + 1, k => {
    let mut delta = v(0, 0, 0)
    let mut mass = 0.0
    for i in (k - n).max(0)..<=k.min(m) {
      let j = k - i
      let w = coeff[i] * other[j]
      delta = delta.add(a[i].point.sub(b[j].point).scale(w))
      mass += w
    }
    delta.scale(1 / mass)
  })
}

///|
// Adjacent walls may have unequal weights and knots. A shared
// parameter edge is needed for the two-chart test below.
fn same_rail(a : @nurbs.Curve, b : @nurbs.Curve) -> Bool {
  if a == b {
    return true
  }
  let knots = a.basis.breaks() + b.basis.breaks()
  knots.sort()
  for i in 1..<knots.length() {
    let x = knots[i - 1]
    let y = knots[i]
    if y > x {
      let p = a.spans(x, y)[0].2
      let q = b.spans(x, y)[0].2
      if !control_differences(p, q).all(d => d.length() <= EPS) {
        return false
      }
    }
  }
  true
}

///|
// At fixed v a rational Bezier curve's derivative is a positive
// combination of forward control differences (expand P'W-PW' in
// pairs i>j, then telescope). Its effective controls are the row
// curves evaluated at v. Bound all v with the shared products above.
priv struct Directions {
  rays : Array[Vec]
  mean : Vec
  span : Double
}

///|
fn directions(rows : Array[Array[@nurbs.Pole]]) -> Directions {
  let rays = []
  let mut mean = v(0, 0, 0)
  let mut span = 0.0
  for i in 1..<rows.length() {
    let mut longest = 0.0
    for d in control_differences(rows[i], rows[i - 1]) {
      let length = d.length()
      let ray = if length > 1.0e-13 { d.scale(1 / length) } else { v(0, 0, 0) }
      rays.push(ray)
      mean = mean.add(ray)
      longest = longest.max(length)
    }
    span += longest
  }
  { rays, mean: mean.scale(1 / rays.length().to_double()), span, }
}

///|
priv struct WallCell {
  net : @nurbs.Surface
  bounds : Limits
  u0 : Double
  u1 : Double
  v0 : Double
  v1 : Double
  along : Directions
  across : Directions
}

///|
fn wall_cell(
  net : @nurbs.Surface,
  u0 : Double,
  u1 : Double,
  v0 : Double,
  v1 : Double,
) -> WallCell {
  {
    net,
    bounds: spline_limits(net),
    u0,
    u1,
    v0,
    v1,
    along: directions(net.net),
    across: directions(net.transpose().net),
  }
}

///|
// In a common projection every pair of longitudinal and transverse
// directions has a strictly positive determinant. A monotone path in
// parameter space between two points in one rectangle or two touching
// rectangles then has independent net U and V displacements. Only
// points with the same parameters can coincide.
fn joint_projection(a : WallCell, b : WallCell) -> Bool {
  common_projection(a.along, a.across, b.along, b.across)
}

///|
fn common_projection(
  au : Directions,
  av : Directions,
  bu : Directions,
  bv : Directions,
) -> Bool {
  let n = au.mean.add(bu.mean).cross(av.mean.add(bv.mean))
  if !(n.length() > 1.0e-10) {
    return false
  }
  let axis = n.unit()
  fn positive(x : Directions, y : Directions) -> Bool {
    for ray in x.rays {
      let t = axis.cross(ray)
      for q in y.rays {
        if !(t.dot(q) > 1.0e-10) {
          return false
        }
      }
    }
    true
  }
  positive(au, av) && positive(au, bv) && positive(bu, av) && positive(bu, bv)
}

///|
fn WallCell::halve(a : WallCell) -> (WallCell, WallCell) raise {
  if a.along.span >= a.across.span {
    let (l, r) = a.net.split(0.5)
    let u = (a.u0 + a.u1) / 2
    (wall_cell(l, a.u0, u, a.v0, a.v1), wall_cell(r, u, a.u1, a.v0, a.v1))
  } else {
    let (l, r) = a.net.transpose().split(0.5)
    let t = (a.v0 + a.v1) / 2
    (
      wall_cell(l.transpose(), a.u0, a.u1, a.v0, t),
      wall_cell(r.transpose(), a.u0, a.u1, t, a.v1),
    )
  }
}

///|
fn WallCell::points(a : WallCell) -> Array[Vec] {
  let points = []
  for row in a.net.net {
    for pole in row {
      points.push(pole.point)
    }
  }
  points
}

///|
priv struct EndPlane {
  first : Bool
  origin : Vec
  inward : Vec
  poles : Array[Vec]
}

///|
fn end_plane(
  walls : Array[@nurbs.Surface],
  cap : Patch,
  first : Bool,
) -> EndPlane {
  let poles = []
  for s in walls {
    let row = s.net[if first { 0 } else { s.net.length() - 1 }]
    for p in row {
      poles.push(p.point)
    }
  }
  let origin = poles[0]
  { first, origin, inward: cap.outward(origin).scale(-1), poles, }
}

///|
// Only the attached row may lie on the plane. Remote cells may
// cross the extended plane if they miss the whole filled end.
fn EndPlane::clear(cap : EndPlane, a : WallCell) -> Bool {
  let attached = if cap.first { a.u0 == 0 } else { a.u1 == 1 }
  let row = if cap.first { 0 } else { a.net.net.length() - 1 }
  let mut inside = true
  let mut outside = true
  for i, r in a.net.net {
    if attached && i == row {
      continue
    }
    for p in r {
      let h = p.point.sub(cap.origin).dot(cap.inward)
      inside = inside && h > EPS
      outside = outside && h < -EPS
    }
  }
  inside || (!attached && (outside || hulls_apart(cap.poles, a.points(), [])))
}

///|
fn check_walls(
  walls : Array[@nurbs.Surface],
  swept : Bool,
  start : Patch,
  finish : Patch,
) -> Unit raise {
  // Sweeps already separate transported spans and their end planes.
  let caps = if swept {
    []
  } else {
    [end_plane(walls, start, true), end_plane(walls, finish, false)]
  }
  check_surface_cells(walls, swept, true, caps)
}

///|
fn check_surface_cells(
  walls : Array[@nurbs.Surface],
  swept : Bool,
  closed : Bool,
  caps : Array[EndPlane],
  owners~ : Array[Array[String]] = [],
) -> Unit raise {
  fn label(i : Int32) -> String {
    if i < owners.length() && !owners[i].is_empty() {
      owners[i].join(", ")
    } else {
      (i + 1).to_string()
    }
  }
  let end = walls.length().to_double()
  let mut remaining = 32768
  fn clear(a : WallCell, b : WallCell, depth : Int32) -> Bool raise {
    if !a.bounds.overlaps(b.bounds) {
      return true
    }
    let adjacent = a.u0 <= b.u1 &&
      b.u0 <= a.u1 &&
      (
        (a.v0 <= b.v1 && b.v0 <= a.v1) ||
        (closed && a.v0 == 0 && b.v1 == end) ||
        (closed && b.v0 == 0 && a.v1 == end)
      )
    if adjacent {
      if joint_projection(a, b) {
        return true
      }
    } else {
      let delta = b.bounds.low
        .sub(a.bounds.low)
        .add(b.bounds.high.sub(a.bounds.high))
      if hulls_apart(a.points(), b.points(), [delta]) {
        return true
      }
    }
    if depth >= 36 || remaining <= 0 {
      return false
    }
    remaining -= 1
    let (big, small) = if a.along.span.max(a.across.span) >=
      b.along.span.max(b.across.span) {
      (a, b)
    } else {
      (b, a)
    }
    let (l, r) = big.halve()
    clear(l, small, depth + 1) && clear(r, small, depth + 1)
  }
  fn regular(cell : WallCell, depth : Int32) -> Bool raise {
    if joint_projection(cell, cell) {
      return true
    }
    if depth >= 18 || remaining <= 0 {
      return false
    }
    remaining -= 1
    let (l, r) = cell.halve()
    regular(l, depth + 1) && regular(r, depth + 1) && clear(l, r, 0)
  }
  fn clears_cap(cap : EndPlane, a : WallCell, depth : Int32) -> Bool raise {
    if cap.clear(a) {
      return true
    }
    if depth >= 18 || remaining <= 0 {
      return false
    }
    remaining -= 1
    let (l, r) = a.halve()
    clears_cap(cap, l, depth + 1) && clears_cap(cap, r, depth + 1)
  }
  let groups : Array[Array[(Int32, WallCell)]] = Array::makei(
    if swept {
      walls[0].u.breaks().length() - 1
    } else {
      1
    },
    _ => [],
  )
  for j, s in walls {
    let next = walls[(j + 1) % walls.length()]
    guard !closed || same_rail(s.transpose().iso(1), next.transpose().iso(0)) else {
      fail(
        "Wall rails disagree. Align the section weights or supply a common guide",
      )
    }
    let us = s.u.breaks()
    let vs = s.v.breaks()
    let m = s.u.degree
    let n = s.v.degree
    // The loft and Gordon builders insert full multiplicity at each
    // break. Work directly with their Bezier cells.
    guard s.net.length() == (us.length() - 1) * m + 1 &&
      s.net[0].length() == (vs.length() - 1) * n + 1 else {
      fail("Expected fully segmented loft walls")
    }
    let ub = @nurbs.bezier(m)
    let vb = @nurbs.bezier(n)
    for i in 1..<us.length() {
      let previous = groups[if swept { i - 1 } else { 0 }]
      for k in 1..<vs.length() {
        let net = @nurbs.surface(
          ub,
          vb,
          Array::makei(m + 1, r => {
            s.net[(i - 1) * m + r][(k - 1) * n:k * n + 1].to_owned()
          }),
        )
        let offset = j.to_double()
        let cell = wall_cell(
          net,
          us[i - 1],
          us[i],
          offset + vs[k - 1],
          offset + vs[k],
        )
        guard regular(cell, 0) else {
          fail(
            "Wall clearance unresolved on " +
            (if owners.is_empty() { "profile edge " } else { "" }) +
            label(j) +
            ". Check section alignment and curve handles",
          )
        }
        for cap in caps {
          guard clears_cap(cap, cell, 0) else {
            fail(
              "Cap clearance unresolved at " +
              (if cap.first { "start" } else { "end" }) +
              " on profile edge " +
              (j + 1).to_string() +
              ". Move intermediate sections away from the cap",
            )
          }
        }
        for (index, other) in previous {
          guard clear(other, cell, 0) else {
            fail(
              "Wall clearance unresolved between " +
              (if owners.is_empty() { "profile edges " } else { "" }) +
              label(index) +
              " and " +
              label(j) +
              (if owners.is_empty() {
                ". Move the sections or adjust the guides"
              } else {
                ". Reduce the wall thickness or adjust the guides"
              }),
            )
          }
        }
        previous.push((j, cell))
      }
    }
  }
}
