///|
// Find every intersection with a translated half-period grid line.
// Extrema include the knots and partition the original parameter into
// monotone intervals. Only actual crossings split the authored edge.
fn grid_crossings(c : Curve, direction : Vec, phase : Double) -> Array[Double] {
  let ts = c.extrema(direction)
  let hits = []
  for i in 1..<ts.length() {
    let a = ts[i - 1]
    let b = ts[i]
    let x = c.at(a).dot(direction)
    let y = c.at(b).dot(direction)
    let lo = 2.0 * (x.min(y) - phase)
    let hi = 2.0 * (x.max(y) - phase)
    let first = lo.floor() + 1
    for k in 0..<(hi.ceil() - first).to_int() {
      hits.push(c.root(a, b, direction, phase + 0.5 * (first + k.to_double())))
    }
  }
  hits
}

///|
// A corner is a regular point by construction. A disk can occupy
// any translate of that point, even after several turns in both axes.
fn TrimIndex::contains_copy(index : TrimIndex, p : Vec) -> Bool {
  let b = index.tree.bounds()
  for dx in turn_copies(p.x, p.x, b.x0, b.x1) {
    for dy in turn_copies(p.y, p.y, b.y0, b.y1) {
      if inside(index.parts, p.add(v(dx, dy, 0))) {
        return true
      }
    }
  }
  false
}

///|
// Walk the local square counterclockwise. Every clipped end changes
// the state along the perimeter once. Label only physical trim edges.
fn clipped_regions(
  sides : Array[Side],
  initial : Bool,
) -> Array[Array[Array[Side]]] raise {
  let hits : Array[Array[Double]] = Array::makei(4, _ => [])
  for side in sides {
    for p in [side.curve.at(0), side.curve.at(1)] {
      if p.y == 0 {
        hits[0].push(p.x)
      }
      if p.x == 1 {
        hits[1].push(p.y)
      }
      if p.y == 1 {
        hits[2].push(1 - p.x)
      }
      if p.x == 0 {
        hits[3].push(1 - p.y)
      }
    }
  }
  fn point(i : Int32, t : Double) -> Vec {
    match i {
      0 => v(t, 0, 0)
      1 => v(1, t, 0)
      2 => v(1 - t, 1, 0)
      _ => v(0, 1 - t, 0)
    }
  }
  let mut keep = initial
  for i, stops in hits {
    stops.sort()
    let mut a = 0.0
    for b in stops + [1.0] {
      guard b - a > EPS else { fail("Coincident chart crossings") }
      if keep {
        sides.push({ curve: Line(point(i, a), point(i, b)), sources: [], })
      }
      if b < 1 {
        keep = !keep
      }
      a = b
    }
  }
  guard keep == initial else { fail("Unpaired chart crossings") }
  regions(sides)
}

///|
// connect_rims closes its planar walk with two opposite translates
// of the last link. In source coordinates these need not be vertical.
fn band_links(w : SheetLoop) -> (Int32, Int32) raise {
  let last = w.edges.length() - 1
  let a = w.edges[last].at(0).point
  let b = w.edges[last].at(1).point
  let mut partner = None
  for i in 0..<last {
    let c = w.edges[i]
    if c.poles.length() != 2 {
      continue
    }
    let d = c.at(0).point.sub(b)
    let shift = v(d.x.round(), d.y.round(), 0)
    if shift.length() > 0 && near(d, shift) && near(c.at(1).point, a.add(shift)) {
      guard partner is None else { fail("Ambiguous chart links") }
      partner = Some(i)
    }
  }
  guard partner is Some(i) else { fail("Missing winding link") }
  (i, last)
}

///|
fn clip_closed_sheet(
  s : @nurbs.Surface,
  input : Array[SheetLoop],
  tool? : @nurbs.Surface,
) -> Array[ClosedTile] raise {
  let holes : Array[TrimIndex] = []
  let mut outer : TrimIndex? = None
  let mut rims = None
  let edges = []
  let xs = s.u.knots.copy()
  let ys = s.v.knots.copy()
  for loop_ in input.filter(w => w.outer) + input.filter(w => !w.outer) {
    let (wire, index) = loop_.check(planar=true)
    let band = loop_.name == "/band"
    let (i, j) = if band { band_links(loop_) } else { (-1, -1) }
    if band {
      // The band has already passed copy tests in its winding frame.
      // The planar cut still participates in containment tests, but
      // a hole can cross that cut without touching either real rim.
      let ties = [loop_.edges[i], loop_.edges[j]]
      let physical = index.parts.filter(e => {
        !ties.any(t => {
          near(e.curve.at(0), t.at(0).point) &&
          near(e.curve.at(1), t.at(1).point)
        })
      })
      guard physical.length() + 2 == index.parts.length() else {
        fail("Broken winding links")
      }
      rims = Some(TrimIndex::monotone(physical))
    } else {
      check_periodic_loop(index, holes, outer, both=true, rims?)
    }
    if wire.outer {
      guard outer is None else { fail("Select one outer sheet boundary") }
      outer = Some(index)
    } else {
      holes.push(index)
    }
    for part in index.parts {
      xs.push(part.curve.at(0).x)
      ys.push(part.curve.at(0).y)
    }
    let reverse = band && winding(index.parts) < 0
    let prefix = if band { "band/" } else { "loop/" + wire.name + "/" }
    for k, original in (if band { loop_.edges } else { wire.edges }) {
      let e = if reverse { reversed_uv(original) } else { original }
      xs.push(e.at(0).point.x)
      ys.push(e.at(0).point.y)
      edges.push(
        (e, if k == i || k == j { "" } else { prefix + k.to_string() }),
      )
    }
  }
  // Place U cuts first. Include the V coordinates of their actual
  // crossings when placing V cuts so no corner lies on a wire.
  // Keep an entire plane section off a grid edge and isolated
  // crossings off grid corners. The cut still belongs to the tool.
  let plane = if tool is Some(t) { spline_plane(t) } else { None }
  if plane is Some(p) {
    for t in [0.0, 0.25, 0.5, 0.75] {
      xs.append(Curve::Rational(s.transpose().iso(t), 0, 1).pierce(p))
    }
  }
  let u = cut_phase(xs)
  if plane is Some(p) {
    for t in [u, u + 0.5] {
      ys.append(Curve::Rational(s.iso(t), 0, 1).pierce(p))
    }
  }
  let paths = []
  for (e, name) in edges {
    let c = Curve::Rational(e, 0, 1)
    let stops = grid_crossings(c, v(1, 0, 0), u)
    for t in stops {
      ys.push(c.at(t).y)
    }
    if !name.is_empty() {
      paths.push((e, name, stops))
    }
  }
  let y = cut_phase(ys)
  let grid = closed_grid(u, u + 0.5, y, y + 0.5)
  let bins : Array[Array[Side]] = grid.map(_ => [])
  fn snap(x : Double) -> Double {
    if x.abs() < 1.0e-10 {
      0
    } else if (x - 1).abs() < 1.0e-10 {
      1
    } else {
      x
    }
  }
  for (edge, name, stops) in paths {
    let c = Curve::Rational(edge, 0, 1)
    stops.append(grid_crossings(c, v(0, 1, 0), y))
    stops.append([0, 1])
    stops.sort()
    for i in 1..<stops.length() {
      let a = stops[i - 1]
      let b = stops[i]
      let mid = c.at((a + b) / 2)
      let col = (2.0 * (mid.x - u)).floor()
      let row = (2.0 * (mid.y - y)).floor()
      let idx = (col.to_int() & 1) + 2 * (row.to_int() & 1)
      let part = subcurve_uv(edge, a, b)
      let uv = @nurbs.curve(
        part.basis,
        part.poles.mapi((k, p) => {
          let x = 2.0 * (p.point.x - u) - col
          let local_y = 2.0 * (p.point.y - y) - row
          let end = k == 0 || k == part.poles.length() - 1
          {
            ..p,
            point: if end {
              v(snap(x), snap(local_y), 0)
            } else {
              v(x, local_y, 0)
            },
          }
        }),
      )
      bins[idx].push({ curve: Rational(uv, 0, 1), sources: [name], })
    }
  }
  let pieces = []
  for i, tile in grid {
    let p = v(tile.u, tile.v, 0)
    let initial = (
        outer is None || (outer is Some(rim) && rim.contains_copy(p))
      ) &&
      !holes.any(h => h.contains_copy(p))
    for wires in clipped_regions(bins[i], initial) {
      pieces.push({ ..tile, region: Clipped(wires), })
    }
  }
  guard !pieces.is_empty() else { fail("No material on the closed sheet") }
  pieces
}

///|
fn ClosedTile::clipped_chart(
  tile : ClosedTile,
  s : @nurbs.Surface,
) -> SheetChart raise {
  guard tile.region is Clipped(wires) else { fail("Expected a clipped chart") }
  regular_chart(
    tile.support(s),
    wires,
    3,
    tile.u,
    Some((tile.u, tile.v, tile.width, tile.height)),
  )
}
