///|
// A closed support has no physical edge at the parameter seam. Cut
// the universal cover into two half periods. Only the two end rims
// and tagged trim segments generate walls in the thickened result.
priv struct PeriodicBand {
  start : Double
  faces : Array[Array[Array[Side]]]
}

///|
priv struct PeriodicLayout {
  surface : @nurbs.Surface
  axis : Int32
  bands : Array[PeriodicBand]
}

///|
fn closes_u(t : @nurbs.Surface) -> Bool {
  let a = t.net[0]
  let b = t.net[t.net.length() - 1]
  let scale = a[0].weight / b[0].weight
  for i, p in a {
    if p.point.sub(b[i].point).length() > 1.0e-10 ||
      (p.weight - scale * b[i].weight).abs() > 1.0e-12 * p.weight {
      return false
    }
  }
  true
}

///|
/// Detect a coincident rational seam in U (1), then V (2), or neither (0).
pub fn periodic_axis(s : @nurbs.Surface) -> Int32 {
  if closes_u(s) {
    1
  } else if closes_u(s.transpose()) {
    2
  } else {
    0
  }
}

///|
// A seam through a trim extremum can leave a zero-width wedge.
// Use the native seam when possible. Otherwise put both cuts in
// the interior of an interval between consecutive events modulo 1/2.
fn cut_phase(events : Array[Double]) -> Double {
  if events.is_empty() {
    return 0
  }
  let xs = events.map(x => x - (2.0 * x).floor() * 0.5)
  xs.sort()
  if xs[0] > 1.0e-5 && xs[xs.length() - 1] < 0.5 - 1.0e-5 {
    return 0
  }
  let mut width = 0.0
  let mut phase = 0.0
  let mut prev = 0.0
  for x in xs + [0.5] {
    if x - prev > width {
      width = x - prev
      phase = (x + prev) * 0.5
    }
    prev = x
  }
  phase
}

///|
fn periodic_layout(
  s : @nurbs.Surface,
  input : Array[SheetLoop],
  cutter? : @nurbs.Surface,
) -> PeriodicLayout? raise {
  let axis = covered_sheet(s, input, cutting=cutter is Some(_))
  if axis == 0 {
    return None
  }
  // Keep orientation when bringing a V seam into the U direction.
  let surface = if axis == 1 { s } else { s.oriented(V0, true, true) }
  let loops = []
  let mut band : SheetLoop? = None
  let checked : Array[TrimIndex] = []
  let events = []
  let mut sector = None
  for w in input.filter(w => w.outer) + input.filter(w => !w.outer) {
    let planar = if axis == 1 {
      w
    } else {
      let edges = w.edges.map(c => {
        @nurbs.curve(
          c.basis,
          c.poles.map(p => {
            ..p,
            point: v(p.point.y, 1 - p.point.x, p.point.z),
          }),
        )
      })
      { ..w, edges, }
    }
    if planar.name == "/band" {
      guard band is None && planar.outer else {
        fail("Expected one winding boundary")
      }
      let (rim, _) = planar.check(wrap=true)
      for i, edge in rim.edges {
        if rim.connector(edge) {
          continue
        }
        // A turn at a join is an extremum of the whole wire even
        // when both incident rational segments are monotone there.
        let prev = rim.edges[(i + rim.edges.length() - 1) % rim.edges.length()]
        if !rim.connector(prev) &&
          prev.at(1).tangent.x * edge.at(0).tangent.x <= 0 {
          events.push(edge.at(0).point.x)
        }
        let c = Curve::Rational(edge, 0, 1)
        let ts = c.extrema(v(1, 0, 0))
        for k in 1..<(ts.length() - 1) {
          events.push(c.at(ts[k]).x)
        }
        if edge.poles.all(p => p.point.x == edge.poles[0].point.x) {
          events.push(edge.poles[0].point.x)
        }
      }
      band = Some(rim)
      continue
    }
    let (oriented, index) = planar.check(wrap=true)
    // A single closed edge also acquires a vertex at its half
    // parameter. That vertex need not be a coordinate extremum.
    if oriented.edges.length() != planar.edges.length() {
      for edge in oriented.edges {
        events.push(edge.at(0).point.x)
      }
    }
    for part in index.parts {
      events.push(part.curve.at(0).x)
    }
    if w.outer {
      check_periodic_loop(index, [], None)
      sector = Some(index)
    } else {
      check_periodic_loop(index, checked, sector)
      checked.push(index)
    }
    let lo = index.tree.bounds().x0
    loops.push((oriented, -lo.floor()))
  }
  if band is Some(rim) {
    for hole in checked {
      rim.contains_hole(hole.parts)
    }
    loops.push((rim, 0.0))
  }
  // A midpoint between trim events can miss a support knot by a few
  // ulps. Splitting there adds a vanishing span to the intersection
  // curve. Move only the artificial cut, keeping both rims exact.
  let candidate = cut_phase(events)
  let mut phase = if candidate != 0 &&
    surface.u.knots.any(k => {
      let d = k - candidate
      (d - (2.0 * d).round() * 0.5).abs() < 1.0e-5
    }) {
    cut_phase(events + surface.u.knots)
  } else {
    candidate
  }
  // The plane may contain a whole generator. Keep the section inside
  // the chart instead of tracing it along an artificial boundary.
  if cutter is Some(tool) &&
    !input.is_empty() &&
    spline_plane(tool) is Some(Plane(p, n)) {
    for _ in 0..<surface.net.length() {
      if [phase, phase + 0.5].all(u => {
          surface.iso(u).poles.any(q => q.point.sub(p).dot(n).abs() > EPS)
        }) {
        break
      }
      events.push(phase)
      phase = cut_phase(events + surface.u.knots)
    }
  }
  let bands = [phase, phase + 0.5].map(start => cut_band(start, loops))
  Some({ surface, axis, bands, })
}

///|
fn subcurve_uv(c : @nurbs.Curve, a : Double, b : Double) -> @nurbs.Curve raise {
  // Isolating a crossing at a reparameterized knot should not add a
  // second, microscopic span on the same side of that knot.
  fn station(curve : @nurbs.Curve, t : Double) {
    for k in curve.basis.knots {
      if (t - k).abs() < 1.0e-13 {
        return k
      }
    }
    t
  }
  let end = station(c, b)
  guard end > a else { fail("Collapsed parameter interval") }
  let first = if end == 1 { c } else { c.split(end).0 }
  let start = station(first, a / end)
  if start == 0 {
    first
  } else {
    first.split(start).1
  }
}

///|
// Clip oriented hole edges to the strip. At either cut each pair
// of transverse crossings removes exactly one interval of the seam.
fn cut_band(
  start : Double,
  loops : Array[(SheetLoop, Double)],
) -> PeriodicBand raise {
  let left : Array[Double] = []
  let right : Array[Double] = []
  let sides : Array[Side] = []
  if !loops.any(item => item.0.outer) {
    left.append([0, 1])
    right.append([0, 1])
    sides.push({ curve: Line(v(0, 0, 0), v(1, 0, 0)), sources: ["rim/0"], })
    sides.push({ curve: Line(v(1, 1, 0), v(0, 1, 0)), sources: ["rim/2"], })
  }
  let x = v(1, 0, 0)
  for (w, shift) in loops {
    for i, edge in w.edges {
      if w.connector(edge) {
        continue
      }
      let c = Curve::Rational(edge, 0, 1)
      let ts = c.extrema(x)
      let first = c.at(0).x
      let mut low = first
      let mut high = first
      for t in ts {
        let u = c.at(t).x
        low = low.min(u)
        high = high.max(u)
      }
      for k in turn_copies(low + shift, high + shift, start, start + 0.5) {
        let lo = start - shift - k
        let stops = [0.0, 1]
        for j in 1..<ts.length() {
          let a = ts[j - 1]
          let b = ts[j]
          for u in [lo, lo + 0.5] {
            let l = c.at(a).x - u
            let r = c.at(b).x - u
            if l * r < 0 && l.abs() > 1.0e-12 && r.abs() > 1.0e-12 {
              stops.push(c.root(a, b, x, u))
            }
          }
        }
        stops.sort()
        for j in 1..<stops.length() {
          let a = stops[j - 1]
          let b = stops[j]
          let mid = c.at((a + b) / 2).x
          if mid < lo || mid > lo + 0.5 {
            continue
          }
          let piece = subcurve_uv(edge, a, b)
          let uv = @nurbs.curve(
            piece.basis,
            piece.poles.map(p => {
              ..p,
              point: v((p.point.x - lo) * 2, p.point.y, 0),
            }),
          )
          // Count the endpoints of the retained intervals only. This
          // also counts a vertex already on a cut exactly once.
          for p in [uv.at(0).point, uv.at(1).point] {
            if p.x.abs() < 1.0e-10 {
              left.push(p.y)
            }
            if (p.x - 1).abs() < 1.0e-10 {
              right.push(p.y)
            }
          }
          let prefix = if w.name == "/band" {
            "band/"
          } else {
            "loop/" + w.name + "/"
          }
          sides.push({
            curve: Rational(uv, 0, 1),
            sources: [prefix + i.to_string()],
          })
        }
      }
    }
  }
  for (u, ys) in [(0.0, left), (1.0, right)] {
    ys.sort()
    guard ys.length() % 2 == 0 else { fail("Incomplete periodic trim") }
    for i in 0..<(ys.length() / 2) {
      let a = v(u, ys[2 * i], 0)
      let b = v(u, ys[2 * i + 1], 0)
      sides.push({
        curve: if u == 0 {
          Line(b, a)
        } else {
          Line(a, b)
        },
        sources: [],
      })
    }
  }
  { start, faces: regions(sides), }
}

///|
// Rejoin two trimmed pieces at the former parameter seam in
// homogeneous coordinates, preserving speed on both sides.
fn PeriodicBand::support(
  band : PeriodicBand,
  s : @nurbs.Surface,
) -> @nurbs.Surface raise {
  half_window(s, band.start)
}

///|
fn half_window(s : @nurbs.Surface, origin : Double) -> @nurbs.Surface raise {
  // Fitting a normal offset introduces knots after the cuts were
  // chosen. Use the exact station for both half turns if either end
  // coincides with a new knot. A sliver a few ulps wide loses its
  // tangent when a STEP writer rounds neighbouring control points.
  for k in s.u.knots {
    let start = k + (2.0 * (origin - k)).round() * 0.5
    if (start - origin).abs() < 2.0e-15 {
      return periodic_window(s, start, 0.5)
    }
  }
  periodic_window(s, origin, 0.5)
}

///|
// Keep the original speed across any connected interval of a turn.
fn periodic_window(
  s : @nurbs.Surface,
  origin : Double,
  width : Double,
) -> @nurbs.Surface raise {
  guard width > 0 && width < 1 else { fail("Expected less than a turn") }
  let start = origin - origin.floor()
  if start + width <= 1 {
    return s.trim(start, start + width, 0, 1)
  }
  let a = s.trim(start, 1, 0, 1)
  let b = s.trim(0, start + width - 1, 0, 1)
  let t = (1.0 - start) / width
  let n = a.u.degree
  let knots = a.u.knots[:a.u.knots.length() - 1].to_owned().map(u => u * t)
  knots.append(b.u.knots[n + 1:].to_owned().map(u => t + (1 - t) * u))
  let row = a.net[a.net.length() - 1]
  let ratio = row[0].weight / b.net[0][0].weight
  for i, p in row {
    guard near(p.point, b.net[0][i].point) &&
      (p.weight - b.net[0][i].weight * ratio).abs() < 1.0e-10 * p.weight else {
      fail("Discontinuous periodic support")
    }
  }
  let net = a.net.copy()
  for r in b.net[1:] {
    net.push(r.map(p => { ..p, weight: p.weight * ratio, }))
  }
  @nurbs.surface(@nurbs.basis(n, knots), s.v, net)
}
