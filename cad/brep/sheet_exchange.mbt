///|
// Interpolate local homogeneous coordinates. Keep the original endpoint
// poles, including their weights, where successive spans share a knot.
fn exchange_span(c : @nurbs.Curve, degree : Int32) -> @nurbs.Curve? raise {
  let origin = c.poles[0]
  let xyz = []
  let ws = []
  for i in 0..<=degree {
    let t = i.to_double() / degree.to_double()
    let w = path_weight(c, t) / origin.weight
    xyz.push(c.at(t).point.sub(origin.point).scale(w))
    ws.push(v(w - 1, 0, 0))
  }
  let points = bernstein_controls(xyz)
  let weights = bernstein_controls(ws)
  let poles = [origin]
  for i in 1..<degree {
    let w = 1.0 + weights[i].x
    guard w > 0 && w.is_finite() else { return None }
    poles.push({
      point: origin.point.add(points[i].scale(1 / w)),
      weight: w * origin.weight,
    })
  }
  poles.push(c.poles[c.poles.length() - 1])
  Some(@nurbs.curve(@nurbs.bezier(degree), poles))
}

///|
// Elevate every candidate to the original basis. For tensor basis B,
// original poles (p,w) and candidate (q,z), the difference times sum B*w
// is sum B*(w*(p-q) + (w-z)*(q-candidate)). Positive weights put the
// candidate inside its control box, including between the rails.
fn exchange_error(
  rows : Array[@nurbs.Curve],
  fit : Array[@nurbs.Curve],
) -> Double raise {
  let mut low = fit[0].poles[0].point
  let mut high = low
  for c in fit {
    for pole in c.poles {
      let q = pole.point
      low = v(low.x.min(q.x), low.y.min(q.y), low.z.min(q.z))
      high = v(high.x.max(q.x), high.y.max(q.y), high.z.max(q.z))
    }
  }
  let diameter = high.sub(low).length()
  let mut bound = 0.0
  for i, row in rows {
    let mut copy = fit[i]
    while copy.basis.degree < row.basis.degree {
      copy = copy.elevate()
    }
    for j, p in row.poles {
      let q = copy.poles[j]
      let delta = p.point.sub(q.point).length() +
        diameter * ((p.weight - q.weight) / p.weight).abs()
      guard delta.is_finite() else { fail("Unresolved exchange weights") }
      bound = bound.max(delta)
    }
  }
  bound
}

///|
// Split the complete strip at once so that all rows keep a common
// parameter and an identical join sequence. No degree change in place.
fn exchange_rows(
  rows : Array[@nurbs.Curve],
) -> (Array[@nurbs.Curve], Double) raise {
  let degree = 10
  let knots = Array::make(degree + 1, 0.0)
  let result : Array[Array[@nurbs.Pole]] = rows.map(c => [c.poles[0]])
  let mut worst = 0.0
  fn append(
    strip : Array[@nurbs.Curve],
    a : Double,
    b : Double,
    depth : Int32,
  ) -> Unit raise {
    let fit = []
    for c in strip {
      guard exchange_span(c, degree) is Some(copy) else { break }
      fit.push(copy)
    }
    if fit.length() == strip.length() {
      let bound = exchange_error(strip, fit)
      if bound <= EPS / 100 {
        worst = worst.max(bound)
        for i, c in fit {
          result[i].append(c.poles[1:].to_owned())
        }
        knots.append(Array::make(degree, b))
        return
      }
    }
    let mid = (a + b) / 2
    guard depth < 16 && mid > a && mid < b else {
      fail("Cannot bound STEP degree reduction")
    }
    let split = strip.map(c => c.split(0.5))
    append(split.map(pair => pair.0), a, mid, depth + 1)
    append(split.map(pair => pair.1), mid, b, depth + 1)
  }
  let spans = rows.map(c => c.spans(0, 1))
  let basis = @nurbs.bezier(rows[0].basis.degree)
  for i, (a, b, _) in spans[0] {
    append(spans.map(row => @nurbs.curve(basis, row[i].2)), a, b, 0)
  }
  knots.push(1)
  let target = @nurbs.basis(degree, knots)
  (result.map(poles => @nurbs.curve(target, poles)), worst)
}

///|
// The two passes preserve the same chart. Use the triangle inequality
// when a tensor product needs reduction in both directions.
fn exchange_net(net : @nurbs.Surface) -> (@nurbs.Surface, Double) raise {
  let mut copy = net
  let mut bound = 0.0
  for (flip, degree) in [(false, net.v.degree), (true, net.u.degree)] {
    if degree <= 25 {
      continue
    }
    let s = if flip { copy.transpose() } else { copy }
    let rails = s.net.map(row => @nurbs.curve(s.v, row))
    let (fit, error) = exchange_rows(rails)
    bound += error
    let reduced = @nurbs.surface(s.u, fit[0].basis, fit.map(c => c.poles))
    copy = if flip { reduced.transpose() } else { reduced }
  }
  (copy, bound)
}

///|
/// Produce a separate sheet body for STEP readers limited to degree 25.
/// The second result bounds control-net approximation in millimetres.
pub fn Body::sheet_step_copy(body : Body) -> (Body, Double) raise {
  let mut worst = 0.0
  let edges = body.edges.copy()
  let faces = body.faces.copy()
  for i, f in body.faces {
    guard f.surface is Spline(net) else { fail("Expected spline sheet faces") }
    if net.u.degree <= 25 && net.v.degree <= 25 {
      continue
    }
    let (copy, error) = exchange_net(net)
    worst = worst.max(error)
    faces[i] = { ..f, surface: Spline(copy), }
    // Reuse both fitted rails for every incident face, even when the
    // shared edge has the opposite orientation to the wall.
    fn reuse(s : @nurbs.Surface, t : @nurbs.Surface) -> Unit raise {
      for loop_ in f.loops {
        for item in loop_ {
          let e = edges[item.edge]
          guard e.curve is Rational(c, a, b) && c.basis == s.v else { continue }
          for
            (before, after) in [
              (0, 0),
              (s.net.length() - 1, t.net.length() - 1),
            ] {
            if s.net[before] == c.poles {
              let curve = @nurbs.curve(t.v, t.net[after])
              edges[item.edge] = { ..e, curve: Rational(curve, a, b), }
            }
          }
        }
      }
    }
    if net.v.degree > 25 {
      reuse(net, copy)
    }
    if net.u.degree > 25 {
      reuse(net.transpose(), copy.transpose())
    }
  }
  for i, e in edges {
    if e.curve is Rational(c, a, b) && c.basis.degree > 25 {
      let (fit, error) = exchange_rows([c])
      worst = worst.max(error)
      edges[i] = { ..e, curve: Rational(fit[0], a, b), }
    }
  }
  let copy = { ..body, faces, edges, }
  copy.validate()
  (copy, worst)
}

///|
// A reader can retime an entire knot strip. Pair its spans in order
// and compare the whole tensor net on each common local interval.
// A different partition still needs the general correspondence test.
fn same_exchange_strip(a : @nurbs.Surface, b : @nurbs.Surface) -> Bool raise {
  if a.u.degree > b.u.degree && a.v == b.v {
    return same_exchange_strip(a.transpose(), b.transpose())
  }
  guard a.u == b.u &&
    a.v.degree > b.v.degree &&
    near(a.net[0][0].point, b.net[0][0].point) &&
    a.v.breaks().length() == b.v.breaks().length() else {
    return false
  }
  fn pieces(s : @nurbs.Surface) raise {
    let basis = @nurbs.bezier(s.v.degree)
    s.net.map(row => {
      @nurbs.curve(s.v, row)
      .spans(0, 1)
      .map(part => @nurbs.curve(basis, part.2))
    })
  }
  let rows = pieces(a)
  let fit = pieces(b)
  for i in 0..<rows[0].length() {
    guard exchange_error(rows.map(r => r[i]), fit.map(r => r[i])) <= EPS else {
      return false
    }
  }
  true
}
