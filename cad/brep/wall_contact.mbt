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
  ring : (Int32, Int32)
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
  ring : (Int32, Int32),
  net : @nurbs.Surface,
  u0 : Double,
  u1 : Double,
  v0 : Double,
  v1 : Double,
) -> WallCell {
  {
    net,
    ring,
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
    (
      wall_cell(a.ring, l, a.u0, u, a.v0, a.v1),
      wall_cell(a.ring, r, u, a.u1, a.v0, a.v1),
    )
  } else {
    let (l, r) = a.net.transpose().split(0.5)
    let t = (a.v0 + a.v1) / 2
    (
      wall_cell(a.ring, l.transpose(), a.u0, a.u1, a.v0, t),
      wall_cell(a.ring, r.transpose(), a.u0, a.u1, t, a.v1),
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
// A local supporting plane can separate almost touching corners
// even when the box centres and the closest-point iteration cannot.
// Its direction only proposes an axis. Every pole must clear it.
fn WallCell::corner_axes(a : WallCell, axes : Array[Vec]) -> Unit {
  let m = a.net.u.degree
  let n = a.net.v.degree
  for i in [0, m] {
    for j in [0, n] {
      let p = a.net.net[i][j].point
      let du = a.net.net[if i == 0 { 1 } else { m - 1 }][j].point.sub(p)
      let dv = a.net.net[i][if j == 0 { 1 } else { n - 1 }].point.sub(p)
      let normal = du.cross(dv)
      axes.push(normal)
      axes.push(normal.scale(-1))
    }
  }
}

///|
priv struct EndPlane {
  attached : Array[(Int32, Int32)]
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
  attached : Array[(Int32, Int32)],
  floor~ : Bool = false,
) -> EndPlane {
  let poles = []
  for span in attached {
    for j in span.0..<span.1 {
      let s = walls[j]
      let row = s.net[if first { 0 } else { s.net.length() - 1 }]
      for p in row {
        poles.push(p.point)
      }
    }
  }
  let origin = poles[0]
  // Solid end faces look out. A floor looks back into the passage.
  let inward = cap.outward(origin).scale(if floor { 1 } else { -1 })
  { first, origin, inward, poles, attached, }
}

///|
// Only the attached row may lie on the plane. Remote cells may
// cross the extended plane if they miss the whole filled end.
fn EndPlane::clear(cap : EndPlane, a : WallCell) -> Bool {
  let attached = cap.attached.contains(a.ring) &&
    (if cap.first { a.u0 == 0 } else { a.u1 == 1 })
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
  caps : Array[EndPlane],
  rings : Array[(Int32, Int32)],
) -> Unit raise {
  for cap in caps {
    for span in cap.attached {
      for j in span.0..<span.1 {
        for t in [0.0, 0.25, 0.5, 0.75, 1] {
          let du = walls[j].at(if cap.first { 0 } else { 1 }, t).du
          guard du.dot(cap.inward) * (if cap.first { 1 } else { -1 }) > EPS else {
            fail("Orient each profile counterclockwise along the path")
          }
        }
      }
    }
  }
  // A single transported contour already proves clearance of its caps.
  check_surface_cells(walls, swept, true, if swept { [] } else { caps }, rings~)
}

///|
fn check_surface_cells(
  walls : Array[@nurbs.Surface],
  swept : Bool,
  closed : Bool,
  caps : Array[EndPlane],
  owners~ : Array[Array[String]] = [],
  rings~ : Array[(Int32, Int32)] = [],
  bands~ : Int32 = 1,
) -> Unit raise {
  fn label(i : Int32) -> String {
    if i < owners.length() && !owners[i].is_empty() {
      owners[i].join(", ")
    } else {
      (i + 1).to_string()
    }
  }
  // A through shell closes in both directions. Consecutive bands
  // traverse its offset, far end, original skin and near end. The
  // ordinary loft has just one band, open along its length.
  let count = walls.length() / bands
  let spans = Array::make(count, (0, count))
  for span in rings {
    for j in span.0..<span.1 {
      spans[j] = span
    }
  }
  let length = bands.to_double()
  let ruled = Array::makei(bands, i => {
    bands > 1 &&
    walls[i * count:(i + 1) * count].all(s => {
      s.u.degree == 1 && s.net.length() == 2
    })
  })
  let mut remaining = 32768
  fn clear(a : WallCell, b : WallCell, depth : Int32) -> Bool raise {
    if !a.bounds.overlaps(b.bounds) {
      return true
    }
    let longitudinal = (a.u0 <= b.u1 && b.u0 <= a.u1) ||
      (
        bands > 1 &&
        ((a.u0 == 0 && b.u1 == length) || (b.u0 == 0 && a.u1 == length))
      )
    // Only a wire can wrap onto itself. The last wall of one passage
    // and the first wall of another never share a seam.
    let start = a.ring.0.to_double()
    let end = a.ring.1.to_double()
    let seam = a.ring == b.ring &&
      (
        a.v0 == b.v1 ||
        b.v0 == a.v1 ||
        (
          closed &&
          ((a.v0 == start && b.v1 == end) || (b.v0 == start && a.v1 == end))
        )
      )
    let transverse = seam || (a.v0 < b.v1 && b.v0 < a.v1)
    // A straight seam can run at different speeds on its two
    // faces. Even disjoint U ranges can share part of that line.
    // The common projection puts the two interiors on opposite
    // sides of the projected line, independent of their speeds.
    let band = a.u0.to_int()
    let linear_join = seam && band == b.u0.to_int() && ruled[band]
    if (longitudinal && transverse) || linear_join {
      if joint_projection(a, b) {
        return true
      }
    } else {
      let delta = b.bounds.low
        .sub(a.bounds.low)
        .add(b.bounds.high.sub(a.bounds.high))
      let axes = [delta]
      if bands > 1 {
        a.corner_axes(axes)
        b.corner_axes(axes)
      }
      if hulls_apart(a.points(), b.points(), axes) {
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
    let band = j / count
    let column = j % count
    let ring = spans[column]
    let next = walls[band * count +
      (if column + 1 == ring.1 { ring.0 } else { column + 1 })]
    if closed {
      let a = s.transpose().iso(1)
      let b = next.transpose().iso(0)
      let paired = if ruled[band] {
        near(a.at(0).point, b.at(0).point) && near(a.at(1).point, b.at(1).point)
      } else {
        same_rail(a, b)
      }
      guard paired else {
        fail(
          "Wall rails disagree. Align the section weights or supply a common guide",
        )
      }
    }
    if bands > 1 {
      let across = (j + count) % walls.length()
      guard same_rail(s.iso(1), walls[across].iso(0)) else {
        fail(
          "Unmatched sleeve boundary between " +
          label(j) +
          " and " +
          label(across),
        )
      }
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
        let offset = column.to_double()
        let cell = wall_cell(
          ring,
          net,
          band.to_double() + us[i - 1],
          band.to_double() + us[i],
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
