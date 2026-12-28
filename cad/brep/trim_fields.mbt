///|
// Pack the two scalar numerators into a single polynomial net. Every
// point in the image lies in the convex hull of the paired coefficients.
// At a double contact both coordinates can straddle zero long after
// a separating line in the residual plane excludes the origin.
fn contact_box(net : @nurbs.Surface) -> Bool {
  let lo = net.net[0][0].point
  fn excludes(n : Vec) {
    let mut positive = true
    let mut negative = true
    for row in net.net {
      for p in row {
        let x = p.point.dot(n)
        positive = positive && x > 2.0e-14
        negative = negative && x < -2.0e-14
        if !positive && !negative {
          return false
        }
      }
    }
    true
  }
  if excludes(v(1, 0, 0)) || excludes(v(0, 1, 0)) {
    return false
  }
  for p in [net.net[net.u.degree][0], net.net[0][net.v.degree]] {
    let d = p.point.sub(lo)
    if d.length() > 1.0e-14 && excludes(v(-d.y, d.x, 0).unit()) {
      return false
    }
  }
  true
}

///|
// At a regular crossing solve F = G = 0. At tangency the two gradients
// are parallel. Solve F = det(dF,dG) = 0 using second derivatives,
// then independently check G. A nearby extremum alone is not a hit.
fn trim_station(
  net : @nurbs.Surface,
  seed : Vec,
  radius : Double,
  tangent : Bool,
) -> Vec? {
  let mut q = seed
  for _ in 0..<16 {
    let jet = net.at(q.x, q.y)
    let f = jet.point
    let a = jet.du
    let b = jet.dv
    let det = a.cross(b).z
    let (h, u, t) = if tangent {
      (
        det,
        jet.duu.cross(b).z + a.cross(jet.duv).z,
        jet.duv.cross(b).z + a.cross(jet.dvv).z,
      )
    } else {
      (f.y, a.y, b.y)
    }
    let d = a.x * t - b.x * u
    guard d.abs() > 1.0e-16 else { return None }
    let step = v(b.x * h - t * f.x, u * f.x - a.x * h, 0).scale(1 / d)
    if step.length() < 1.0e-12 && f.length() < 5.0e-14 {
      if !tangent &&
        radius > 4.0e-6 &&
        det.abs() < 1.0e-5 * (a.dot(a) + b.dot(b)) {
        return None
      }
      return Some(q)
    }
    let p = q.add(step)
    guard p.sub(seed).length() <= radius &&
      p.x >= -1.0e-11 &&
      p.y >= -1.0e-11 &&
      p.x <= 1 + 1.0e-11 &&
      p.y <= 1 + 1.0e-11 else {
      return None
    }
    q = v(p.x.max(0).min(1), p.y.max(0).min(1), 0)
  }
  None
}

///|
// Each partial derivative is a convex combination of adjacent
// pole differences. A consistent cross product sign also holds
// on the two integrated derivatives between any pair of points.
// Thus a converged regular crossing is unique in this cell.
fn isolated_station(s : @nurbs.Surface) -> Bool {
  let us = []
  let vs = []
  for i, row in s.net {
    for j, p in row {
      if i > 0 {
        us.push(p.point.sub(s.net[i - 1][j].point))
      }
      if j > 0 {
        vs.push(p.point.sub(row[j - 1].point))
      }
    }
  }
  let sense = us[0].cross(vs[0]).z > 0
  us.all(a => {
    vs.all(b => {
      let d = a.cross(b).z
      d != 0 && (d > 0) == sense
    })
  })
}

///|
fn common_stations(
  gap : @nurbs.Surface,
  wall : @nurbs.Surface,
) -> Array[Vec] raise {
  let (a, b) = gap.aligned(wall)
  fn scale(s : @nurbs.Surface) -> Double raise {
    let mut high = 0.0
    for row in s.net {
      for p in row {
        high = high.max(p.point.z.abs())
      }
    }
    guard high > 1.0e-14 else { fail("Coincident trim fields") }
    1 / high
  }
  let x = scale(a)
  let y = scale(b)
  let net = @nurbs.surface(
    a.u,
    a.v,
    a.net.mapi((i, row) => {
      row.mapi((j, p) => {
        point: v(p.point.z * x, b.net[i][j].point.z * y, 0),
        weight: 1,
      })
    }),
  )
  let result : Array[Vec] = []
  let mut budget = 4096
  fn visit(
    cell : @nurbs.Surface,
    lo : Vec,
    w : Double,
    depth : Int32,
  ) -> Unit raise {
    if !contact_box(cell) {
      return
    }
    budget -= 1
    guard budget > 0 else { fail("Unresolved shared trim interval") }
    if depth >= 4 {
      let mid = lo.add(v(w / 2, w / 2, 0))
      let regular = isolated_station(cell)
      for tangent in [true, false] {
        if (if tangent { depth >= 19 } else { regular }) &&
          trim_station(net, mid, w * 2, tangent) is Some(q) &&
          (
            depth >= 19 ||
            (
              q.x >= lo.x - 1.0e-12 &&
              q.x <= lo.x + w + 1.0e-12 &&
              q.y >= lo.y - 1.0e-12 &&
              q.y <= lo.y + w + 1.0e-12
            )
          ) {
          if !result.any(p => p.sub(q).length() < 1.0e-10) {
            result.push(q)
          }
          return
        }
      }
      guard depth < 25 else { fail("Unresolved triple intersection") }
    }
    let (l, r) = cell.split(0.5)
    let h = w / 2
    for i, col in [l, r] {
      let (s, t) = col.transpose().split(0.5)
      for j, row in [s, t] {
        visit(
          row.transpose(),
          lo.add(v(i.to_double() * h, j.to_double() * h, 0)),
          h,
          depth + 1,
        )
      }
    }
  }
  visit(net, v(0, 0, 0), 1, 0)
  result
}

///|
fn grid_spans(s : @nurbs.Surface) -> Array[@nurbs.Surface] raise {
  let xs = s.u.breaks()
  let ys = s.v.breaks()
  let spans = []
  for i in 1..<xs.length() {
    for j in 1..<ys.length() {
      let patch = s.trim(xs[i - 1], xs[i], ys[j - 1], ys[j])
      // Strip only a proven fractional change of parameter.
      spans.push(
        if polynomial_roof(patch) {
          @nurbs.surface(
            patch.u,
            patch.v,
            patch.net.map(row => row.map(p => { ..p, weight: 1, })),
          )
        } else {
          patch
        },
      )
    }
  }
  spans
}

///|
// Work in a shared chart when possible. On folds and dissimilar
// parameterizations solve in both charts independently.
fn wall_stations(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  wall : Surface,
  rim : Curve,
) -> Array[Vec]? raise {
  guard wall is (Cylinder(_, _) | Plane(_, _) | Cone(_, _, _) | Sphere(_, _)) else {
    return None
  }
  try {
    graph_grid(a)
    graph_grid(b)
  } catch {
    _ => return Some(spatial_stations(a, b, wall, rim))
  }
  let right = grid_spans(b)
  let result = []
  for s in grid_spans(a) {
    let x = spline_limits(s)
    for t in right {
      let y = spline_limits(t)
      let width = x.high.x.min(y.high.x) - x.low.x.max(y.low.x)
      let height = x.high.y.min(y.high.y) - x.low.y.max(y.low.y)
      if !x.overlaps(y) || width <= 0 || height <= 0 {
        continue
      }
      guard width > EPS && height > EPS else { return None }
      guard roof_overlap(s, t) is Some((l, r)) &&
        shared_chart(l.net, r.net, v(0, 0, 1)) is Some(field) &&
        field.numerator() is Some(gap) &&
        SectionField::new(field.net, wall).numerator() is Some(boundary) else {
        return Some(spatial_stations(a, b, wall, rim))
      }
      for uv in common_stations(gap, boundary) {
        let p = field.net.at(uv.x, uv.y).point
        guard Surface::Spline(b).on(p) && wall.on(p) else {
          fail("Inaccurate triple intersection")
        }
        if rim.parameter(p) is Some(_) && !result.any(q => near(p, q)) {
          result.push(p)
        }
      }
    }
  }
  Some(result)
}
