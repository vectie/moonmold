///|
// Rows follow the first parameter and columns the second.
fn Net::du(a : Net) -> Net {
  let m = a.0.length() - 1
  Net(
    Array::makei(m, i => {
      a.0[i].mapi((j, x) => (a.0[i + 1][j] - x) * m.to_double())
    }),
  )
}

///|
fn Net::minus(a : Net, b : Net) -> Net {
  Net(a.0.mapi((i, row) => row.mapi((j, x) => x - b.0[i][j])))
}

///|
// For the homogeneous image H=(X,Y,W), the projected Jacobian is
// det(H,Hu,Hv)/W³. Positive weights preserve the sign. Taking the
// determinant before subdivision also detects closed folds with
// equal signs at all four corners.
fn view_determinant(s : @nurbs.Surface, eye : Vec) -> Net {
  let o = s.net[0][0].point
  let axis = perpendicular(eye)
  fn coordinate(d : Vec) -> Net {
    Net(s.net.map(row => row.map(p => p.point.sub(o).dot(d) * p.weight)))
  }
  let x = coordinate(axis)
  let y = coordinate(eye.cross(axis))
  let w : Net = Net(s.net.map(row => row.map(p => p.weight)))
  fn minor(a : Net, b : Net) {
    a
    .du()
    .product(b.transpose().du().transpose())
    .minus(b.du().product(a.transpose().du().transpose()))
  }
  w
  .product(minor(x, y))
  .minus(x.product(minor(w, y)))
  .minus(y.product(minor(x, w)))
}

///|
// A whole rim may be tangent to the eye. Factor out its known
// parameter zero before looking for other folds leaving that rim.
fn Net::remove_rim(net : Net, tol : Double) -> Net {
  let mut rows = net.0
  while rows.length() > 1 && rows[0].all(k => k.abs() <= tol) {
    let m = (rows.length() - 1).to_double()
    rows = rows[1:]
      .to_owned()
      .mapi((i, row) => row.map(k => k * m / (i + 1).to_double()))
  }
  Net(rows.rev())
}

///|
// Use the original Bernstein coefficients for inversion. Conversion
// to power form near the far edge can swamp a very shallow fold.
fn view_value(row : Array[Double], u : Double) -> Double {
  let a = row.copy()
  for i in 1..<a.length() {
    for k in 0..<(a.length() - i) {
      a[k] += u * (a[k + 1] - a[k])
    }
  }
  a[0]
}

///|
fn Net::fold_graphs(
  net : Net,
  emit : ((Double) -> Vec) -> Unit raise,
) -> Unit raise {
  let first = net.0[0]
  let last = net.0.last().unwrap()
  let stops = [0.0, 1.0] + power(first).roots() + power(last).roots()
  stops.sort()
  let increasing = net.0[1][0] > first[0]
  for i in 1..<stops.length() {
    let a = stops[i - 1]
    let b = stops[i]
    let mid = (a + b) / 2
    if b - a < 1.0e-13 || view_value(first, mid) * view_value(last, mid) > 0 {
      continue
    }
    emit(t => {
      let x = a + (b - a) * t
      let row = net.0.map(r => view_value(r, x))
      let mut lo = 0.0
      let mut hi = 1.0
      for _ in 0..<52 {
        let m = (lo + hi) / 2
        if (view_value(row, m) < 0) == increasing {
          lo = m
        } else {
          hi = m
        }
      }
      v(x, (lo + hi) / 2, 0)
    })
  }
}

///|
fn Net::fold_axis(net : Net, tol : Double) -> Bool {
  if !net.monotone(tol) {
    return false
  }
  let mut lower = 1.0e40
  for row in net.du().0 {
    for k in row {
      lower = lower.min(k.abs())
    }
  }
  net.transpose().du().0.all(row => row.all(k => k.abs() <= 8 * lower))
}

///|
// A stationary isocurve can be a fold, an inflection or a whole
// ruling viewed end-on. On a single knot cell the Jacobian is a
// polynomial. Only sign-changing lines have a visible outline.
fn Net::fold_field(field : Net, scale : Double) -> @nurbs.Surface raise {
  @nurbs.surface(
    @nurbs.bezier(field.0.length() - 1),
    @nurbs.bezier(field.0[0].length() - 1),
    field.0.map(row => row.map(h => { point: v(0, 0, h / scale), weight: 1, })),
  )
}

///|
// A strictly increasing image coordinate depending only on u makes
// every projected fold a graph. Separable weights keep v out of it.
fn longitudinal_view(s : @nurbs.Surface, eye : Vec) -> Bool {
  let head = s.net[0]
  let last = s.net[s.net.length() - 1][0].point
  let delta = last.sub(head[0].point)
  let along = eye.cross(head[head.length() - 1].point.sub(head[0].point))
  let axis = if along.dot(delta) < 0 { along.scale(-1) } else { along }
  if axis.length() <= EPS {
    return false
  }
  for i, row in s.net {
    let p = row[0]
    if i > 0 && p.point.sub(s.net[i - 1][0].point).dot(axis) <= 0 {
      return false
    }
    for j, q in row {
      if q.point.sub(p.point).dot(axis) != 0 ||
        q.weight * head[0].weight != head[j].weight * p.weight {
        return false
      }
    }
  }
  true
}

///|
fn Net::grid_folds(
  field : Net,
  scale : Double,
  cell : @nurbs.Surface,
  eye : Vec,
  add : (Curve, (Double) -> Vec) -> Unit raise,
  separated : (Curve, FoldFamily) -> Unit raise,
) -> Bool raise {
  let gap = field.fold_field(scale)
  guard sign_grid(gap) is Some((us, vs, signs)) else {
    // Subdivision cannot establish a strict derivative on a
    // repeated branch. Test the whole signed field first.
    for flip in [false, true] {
      let chart = if flip { cell.transpose() } else { cell }
      let field = if flip { gap.transpose() } else { gap }
      guard factored_branches(chart, field, flip, true) is Some(lines) else {
        continue
      }
      // At each u the image height is strictly monotone between
      // adjacent turning points. With just two folds the only common
      // image points are the chart encounters already split above.
      // With a single turn, its height is the unique extremum on
      // each profile. Even factors are stationary inflections and
      // cannot supply a second point on that ray.
      let count = lines.filter(l => l.edge is Rational(_, 0.0, _)).length()
      let simple = (count == 1 || count == 2) && longitudinal_view(chart, eye)
      for item in lines {
        let c = item.edge
        if simple {
          separated(c, if count == 1 { SingleTurn } else { TwoTurns })
        } else {
          add(c, t => c.at(t))
        }
      }
      return true
    }
    return false
  }
  fn emit(path : @nurbs.Curve) -> Unit raise {
    let p = path.poles[0].point
    if path.poles.all(q => q.point.sub(p).cross(eye).length() < EPS / 8) {
      return
    }
    let c = Curve::Rational(path, 0, 1)
    add(c, t => c.at(t))
  }
  // On one polynomial span a complete factor has constant
  // multiplicity away from the isolated intersections.
  for i in 1..<signs.length() {
    if signs[i - 1][0] != signs[i][0] {
      emit(cell.iso(us[i]))
    }
  }
  for j in 1..<signs[0].length() {
    if signs[0][j - 1] != signs[0][j] {
      emit(cell.transpose().iso(vs[j]))
    }
  }
  true
}

///|
// For quadratic profiles with a common projective speed q,
// the derivative vanishes at v = d0/(d0-q d1), where the d's
// are consecutive height differences in the physical chart.
// Opposite signs give a unique turn on every profile. Verify
// the candidate against the actual image determinant per span.
fn quadratic_turn(s : @nurbs.Surface, eye : Vec) -> Curve? raise {
  guard s.v.degree == 2 && s.net[0].length() == 3 && longitudinal_view(s, eye) else {
    return None
  }
  let row = s.net[0]
  let axis = eye.cross(row[2].point.sub(row[0].point))
  let height = axis.cross(eye).unit()
  let speed = row[1].weight / row[0].weight
  let us = s.u.breaks()
  let spans = []
  let mut orientation = 0.0
  for i in 1..<us.length() {
    let x = us[i - 1]
    let y = us[i]
    let cell = s.trim(x, y, 0, 1)
    let a = []
    let b = []
    for ps in cell.net {
      let l = ps[1].point.sub(ps[0].point).dot(height)
      let r = ps[2].point.sub(ps[1].point).dot(height)
      if orientation == 0 {
        orientation = if l > 0 { 1 } else { -1 }
      }
      guard orientation * l > 1.0e-12 && orientation * r < -1.0e-12 else {
        return None
      }
      let w = orientation * ps[0].weight / row[0].weight
      a.push(w * (l - speed * r))
      b.push(w * l)
    }
    let g = RootGraph::{ a, b, order: 1, positive: true, }
    let det = view_determinant(cell, eye)
    let range = det.range()
    let scale = range[0].abs().max(range[1].abs())
    guard scale > 0 &&
      verified_factors(det.fold_field(scale), [g], speed, true) is Some(_) else {
      return None
    }
    spans.push(remap_u(g.path(), x, y - x))
  }
  guard join_graph_spans(spans) is Some(path) else { return None }
  Some(Rational(lift_trim(s, path), 0, 1))
}

///|
fn spline_folds(
  s : @nurbs.Surface,
  eye : Vec,
  add : (Curve, (Double) -> Vec) -> Unit raise,
  separated~ : ((Curve, FoldFamily) -> Unit)? = None,
) -> Bool raise {
  let mut projects = false
  let us = s.u.breaks()
  let vs = s.v.breaks()
  // A trimmed domain still needs its own rim intersections and
  // depth samples. Only a complete support can take this path.
  if separated is Some(emit) {
    for flip in [false, true] {
      if (if flip { s.u.degree } else { s.v.degree }) != 2 {
        continue
      }
      let net = if flip { s.transpose() } else { s }
      if quadratic_turn(net, eye) is Some(c) {
        emit(c, SingleTurn)
        return true
      }
    }
  }
  let mut remaining = 8192
  for i in 1..<us.length() {
    for j in 1..<vs.length() {
      let cell = s.trim(us[i - 1], us[i], vs[j - 1], vs[j])
      guard cell.net.length() == cell.u.degree + 1 &&
        cell.net[0].length() == cell.v.degree + 1 else {
        fail("Unresolved spline knot interval")
      }
      let field = view_determinant(cell, eye)
      let mut scale = 0.0
      for row in field.0 {
        for k in row {
          scale = scale.max(k.abs())
        }
      }
      let (_, normal) = cell.area_sample(0.5, 0.5)
      let centre_weight = view_value(
        cell.net.map(row => view_value(row.map(p => p.weight), 0.5)),
        0.5,
      )
      let area_scale = normal.length() *
        centre_weight *
        centre_weight *
        centre_weight
      // Normalize by the same homogeneous factor as the Jacobian.
      // A rank-one image can still have nonzero roundoff on a fitted wall.
      if scale <= area_scale * 1.0e-11 {
        continue
      }
      projects = true
      let recorded : Array[(Bool, Double)] = []
      // A cell may contain regular arcs on either side of a cusp.
      // Delay publishing them until the complete cell is accounted for.
      let pending : Array[(Curve, (Double) -> Vec)] = []
      let mut stalled = false
      fn visit(input : Net, u : Double, v0 : Double, w : Double) -> Unit raise {
        if stalled {
          return
        }
        let extrema = input.range()
        let tol = if w == 1 {
          area_scale.max(scale) * 1.0e-12
        } else {
          extrema[0].abs().max(extrema[1].abs()) * 1.0e-12
        }
        // A zero along a subdivision edge is a whole polynomial
        // isocurve. Keep it once on the high side of that split.
        for transpose in [false, true] {
          let grid = if transpose { input.transpose() } else { input }
          let k = if transpose { v0 } else { u }
          if (k > 0 || (if transpose { j > 1 } else { i > 1 })) &&
            grid.0.length() > 1 &&
            grid.0[0].all(x => x.abs() <= tol) &&
            !recorded.contains((transpose, k)) {
            let curve = Curve::Rational(
              (if transpose { cell.transpose() } else { cell }).iso(k),
              0,
              1,
            )
            if w == 1 {
              add(curve, t => curve.at(t))
            } else {
              pending.push((curve, t => curve.at(t)))
            }
            recorded.push((transpose, k))
          }
        }
        // Keep any shared knot above, then try complete isocurves
        // on this knot cell before subdividing a singular branch.
        if w == 1 &&
          extrema[0] < -tol &&
          extrema[1] > tol &&
          !input.fold_axis(tol) &&
          !input.transpose().fold_axis(tol) &&
          input.grid_folds(scale, cell, eye, add, (c, family) => {
            if us.length() == 2 && vs.length() == 2 && separated is Some(emit) {
              emit(c, family)
            } else {
              add(c, t => c.at(t))
            }
          }) {
          return
        }
        let net = input
          .remove_rim(tol)
          .remove_rim(tol)
          .transpose()
          .remove_rim(tol)
          .remove_rim(tol)
          .transpose()
        remaining -= 1
        guard remaining > 0 else {
          stalled = true
          return
        }
        if net.0.all(row => row.all(k => k >= -tol)) ||
          net.0.all(row => row.all(k => k <= tol)) {
          return
        }
        let swap = !net.fold_axis(tol)
        let graph = if swap { net.transpose() } else { net }
        if !swap || graph.fold_axis(tol) {
          graph.fold_graphs(path => {
            fn point(t : Double) {
              let uv = path(t)
              let x = u + w * (if swap { uv.x } else { uv.y })
              let y = v0 + w * (if swap { uv.y } else { uv.x })
              cell.area_sample(x, y).0
            }
            if near(point(0), point(1)) {
              return
            }
            let knots = []
            let trace = fit_space_trace(t => point(t), _ => true, knots)
            pending.push((trace, t => point(trace_station(knots, t))))
          })
          return
        }
        guard w > 1.0e-11 else {
          stalled = true
          return
        }
        let half = w / 2
        for a, row in net.transpose().halves() {
          for b, part in row.transpose().halves() {
            visit(
              part,
              u + a.to_double() * half,
              v0 + b.to_double() * half,
              half,
            )
          }
        }
      }
      visit(field, 0, 0, 1)
      if stalled {
        // The signed determinant separates front and back exactly
        // as a height gap separates the sides of a section. Recover
        // every branch together, including the non-regular tip.
        guard singular_branches(cell, field.fold_field(scale)) is Some(edges) else {
          fail("Unresolved spline silhouette")
        }
        for item in edges {
          let c = item.edge
          if item.crossing {
            add(c, t => c.at(t))
          }
        }
      } else {
        for (curve, sample) in pending {
          add(curve, sample)
        }
      }
    }
  }
  projects
}
