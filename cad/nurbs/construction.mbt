///|
fn check_stations(ts : Array[Double], n : Int32) -> Unit raise {
  guard n >= 2 && ts.length() == n && ts[0] == 0 && ts[n - 1] == 1 else {
    fail("Provide one normalized parameter per section")
  }
  for i in 1..<n {
    guard ts[i] > ts[i - 1] else { fail("Sections must be ordered") }
  }
}

///|
// Solve for the second derivatives of a cubic at the stations.
// A prescribed endpoint tangent replaces the natural boundary row.
// Keep the actual parameter intervals when converting to Bezier spans.
fn cubic_points(
  ts : Array[Double],
  ps : Array[Vec],
  start? : Vec,
  end? : Vec,
) -> Array[Vec] {
  let n = ps.length()
  let second = Array::make(n, v(0, 0, 0))
  let upper = Array::make(n, 0.0)
  if start is Some(d) {
    let h = ts[1] - ts[0]
    second[0] = ps[1].sub(ps[0]).scale(1 / h).sub(d).scale(3 / h)
    upper[0] = 0.5
  }
  for i in 1..<(n - 1) {
    let a = ts[i] - ts[i - 1]
    let b = ts[i + 1] - ts[i]
    let rhs = ps[i + 1]
      .sub(ps[i])
      .scale(1 / b)
      .sub(ps[i].sub(ps[i - 1]).scale(1 / a))
      .scale(6)
    let pivot = 2.0 * (a + b) - a * upper[i - 1]
    upper[i] = b / pivot
    second[i] = rhs.sub(second[i - 1].scale(a)).scale(1 / pivot)
  }
  if end is Some(d) {
    let h = ts[n - 1] - ts[n - 2]
    second[n - 1] = d
      .sub(ps[n - 1].sub(ps[n - 2]).scale(1 / h))
      .scale(6 / h)
      .sub(second[n - 2])
      .scale(1 / (2 - upper[n - 2]))
  }
  for i = n - 2; i >= 0; i = i - 1 {
    second[i] = second[i].sub(second[i + 1].scale(upper[i]))
  }
  let poles = [ps[0]]
  for i in 1..<n {
    let h = ts[i] - ts[i - 1]
    let d = ps[i].sub(ps[i - 1]).scale(1.0 / 3)
    let a = second[i - 1].scale(h * h / 18)
    let b = second[i].scale(h * h / 18)
    poles.push(ps[i - 1].add(d).sub(a.scale(2)).sub(b))
    poles.push(ps[i].sub(d).sub(a).sub(b.scale(2)))
    poles.push(ps[i])
  }
  poles
}

///|
fn cubic_basis(ts : Array[Double]) -> Basis raise {
  let knots = Array::make(4, 0.0)
  for i in 1..<ts.length() {
    knots.append(Array::make(3, ts[i]))
  }
  knots.push(1)
  basis(3, knots)
}

///|
/// Natural C2 interpolation with explicit station parameters.
///
/// ```mbt check
/// test {
///   let a = @solid.v(0, 0, 0)
///   let c = @nurbs.spline([0, 1], [a, @solid.v(4, 0, 0)])
///   assert_eq(c.at(0.5).point.x, 2.0)
/// }
/// ```
pub fn spline(ts : Array[Double], ps : Array[Vec]) -> Curve raise {
  spline_with_tangents(ts, ps)
}

///|
/// Interpolate C2 cubic spans. Each supplied end derivative is with
/// respect to the normalized station parameter. Free ends are natural.
pub fn spline_with_tangents(
  ts : Array[Double],
  ps : Array[Vec],
  start? : Vec,
  end? : Vec,
) -> Curve raise {
  check_stations(ts, ps.length())
  curve(
    cubic_basis(ts),
    cubic_points(ts, ps, start?, end?).map(point => { point, weight: 1, }),
  )
}

///|
// Elevate first, then insert the union of span breaks with full
// interior multiplicity. This changes neither shape nor parameters.
fn compatible(curves : Array[Curve]) -> Array[Curve] raise {
  let mut degree = 1
  let stops = []
  for c in curves {
    c.validate()
    degree = degree.max(c.basis.degree)
    for t in c.basis.breaks() {
      if t > 0 && t < 1 && !stops.contains(t) {
        stops.push(t)
      }
    }
  }
  stops.sort()
  curves.map(c => {
    let mut x = c
    while x.basis.degree < degree {
      x = x.elevate()
    }
    for t in stops {
      for _ in 0..<x.basis.continuity(t) {
        x = x.insert(t)
      }
    }
    x
  })
}

///|
/// Interpolate entire rational sections in homogeneous coordinates.
/// The returned surface has u along the loft and v along each section.
///
/// ```mbt check
/// test {
///   let build : (Array[Double], Array[@nurbs.Curve]) -> @nurbs.Surface raise = @nurbs.loft
///   ignore(build)
/// }
/// ```
pub fn loft(ts : Array[Double], sections : Array[Curve]) -> Surface raise {
  check_stations(ts, sections.length())
  let rows = compatible(sections)
  let columns = Array::makei(rows[0].poles.length(), j => {
    let ps = rows.map(r => r.poles[j])
    let points = cubic_points(ts, ps.map(p => p.point.scale(p.weight)))
    let weights = cubic_points(ts, ps.map(p => v(p.weight, 0, 0)))
    points.mapi((i, p) => {
      let weight = weights[i].x
      guard weight > 0 else { fail("Loft crosses the rational weight limit") }
      Pole::{ point: p.scale(1 / weight), weight, }
    })
  })
  surface(rows[0].basis, cubic_basis(ts), columns).transpose()
}

///|
fn align_rows(nets : Array[Surface]) -> Array[Surface] raise {
  let curves = []
  for s in nets {
    for row in s.net {
      curves.push(curve(s.v, row))
    }
  }
  let rows = compatible(curves)
  let mut k = 0
  nets.map(s => {
    let start = k
    k += s.net.length()
    surface(s.u, rows[0].basis, rows[start:k].to_owned().map(c => c.poles)).transpose()
  })
}

///|
/// Gordon interpolation through crossing rational sections and guides.
/// The parameters give the crossing on the opposite family of curves.
///
/// ```mbt check
/// test {
///   let build : (
///     Array[Double],
///     Array[@nurbs.Curve],
///     Array[Double],
///     Array[@nurbs.Curve],
///   ) -> @nurbs.Surface raise = @nurbs.network
///   ignore(build)
/// }
/// ```
pub fn network(
  us : Array[Double],
  sections : Array[Curve],
  vs : Array[Double],
  guides : Array[Curve],
) -> Surface raise {
  section_network(us, sections, vs, guides, reuse=false)
}

///|
/// Interpolate a network whose sections may include isocurves sampled
/// from an earlier fit. The guide family has independent weights.
pub fn section_network(
  us : Array[Double],
  sections : Array[Curve],
  vs : Array[Double],
  guides : Array[Curve],
  reuse~ : Bool,
) -> Surface raise {
  check_stations(us, sections.length())
  check_stations(vs, guides.length())
  for c in sections + guides {
    c.validate()
  }
  let grid = sections.mapi((i, c) => {
    vs.mapi((j, t) => {
      let p = c.at(t).point
      guard p.sub(guides[j].at(us[i]).point).length() <= 1.0e-8 else {
        fail(
          "Guide misses section at crossing " +
          i.to_string() +
          "/" +
          j.to_string(),
        )
      }
      p
    })
  })
  let x = gordon_basis(guides, us)
  let y = gordon_basis(sections, vs, reuse~)
  // Subtract the crossing interpolant once, in the section basis.
  let residual = grid.mapi((i, row) => {
    y[i].poles.mapi((k, p) => {
      let mut q = p.point
      for j, point in row {
        q = q.sub(point.scale(y[sections.length() + j].poles[k].point.x))
      }
      q
    })
  })
  surface(
    x[0].basis,
    y[0].basis,
    x[0].poles.mapi((h, a) => {
      y[0].poles.mapi((k, b) => {
        let mut q = v(0, 0, 0)
        for j in 0..<guides.length() {
          q = q.add(
            x[j].poles[h].point.scale(y[sections.length() + j].poles[k].point.x),
          )
        }
        for i, r in residual {
          q = q.add(r[k].scale(x[guides.length() + i].poles[h].point.x))
        }
        { point: q, weight: a.weight * b.weight, }
      })
    }),
  )
}

///|
/// Match position, tangent or curvature at a common u seam.
/// Enforce the stronger parametric C0, C1 or C2 condition by solving
/// the clamped endpoint equations in homogeneous coordinates.
///
/// ```mbt check
/// test {
///   let join : (@nurbs.Surface, @nurbs.Surface, Int32) -> @nurbs.Surface raise = @nurbs.Surface::match_seam
///   ignore(join)
/// }
/// ```
pub fn Surface::match_seam(
  s : Surface,
  prev : Surface,
  order : Int32,
) -> Surface raise {
  s.match_rows(prev, order, 1)
}

///|
fn Surface::match_rows(
  s : Surface,
  prev : Surface,
  order : Int32,
  scale : Double,
) -> Surface raise {
  guard order >= 0 &&
    order <= 2 &&
    s.u.degree >= order &&
    s.net.length() > order + 1 else {
    fail("Need a free row beyond the matched controls")
  }
  let both = align_rows([prev, s])
  let left = both[0]
  let right = both[1]
  let end = left.v.jet(1)
  let start = right.v.jet(0)
  let rows = right.net.mapi((i, row) => {
    let result = row.copy()
    for k in 0..<=order {
      let source = [end.value, end.first, end.second][k]
      let dest = [start.value, start.first, start.second][k]
      let mut xyz = v(0, 0, 0)
      let mut w = 0.0
      let factor = [1.0, scale, scale * scale][k]
      for j, coefficient in source {
        let a = coefficient * factor
        let p = left.net[i][end.start + j]
        w += a * p.weight
        xyz = xyz.add(p.point.scale(a * p.weight))
      }
      for j in 0..<k {
        let p = result[j]
        w -= dest[j] * p.weight
        xyz = xyz.sub(p.point.scale(dest[j] * p.weight))
      }
      guard w / dest[k] > 0 else {
        fail("Seam match needs a nonpositive weight")
      }
      result[k] = { point: xyz.scale(1 / w), weight: w / dest[k], }
    }
    result
  })
  surface(right.u, right.v, rows).transpose()
}
