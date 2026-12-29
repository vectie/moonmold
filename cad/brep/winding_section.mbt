///|
// A section is followed in one coordinate of the tool.
// Unwrap the sleeve only at joins and require agreement in both UVs.
fn ruling_chains(spans : Array[RulingSpan]) -> Array[Array[RulingSpan]] raise {
  let chains : Array[Array[RulingSpan]] = []
  spans.sort_by((a, b) => a.lo.compare(b.lo))
  fn boundary(piece : RulingSpan, end : Int32) {
    let y = piece.sleeve[end].point.y
    let r = piece.blade[end].point.y
    y == 0 || y == 1 || r == 0 || r == 1
  }
  for part in spans {
    let p = part.sleeve[0].point
    if part.lo == 0 {
      chains.push([part])
      continue
    }
    let matches = chains.filter(chain => {
      let last = chain[chain.length() - 1]
      let q = last.sleeve[3].point
      (last.hi - part.lo).abs() < 1.0e-11 &&
      near(last.blade[3].point, part.blade[0].point) &&
      near(q, align_turn(p, q))
    })
    if matches.is_empty() && boundary(part, 0) {
      chains.push([part])
      continue
    }
    guard matches is [chain] else { fail("Unresolved ruling branch") }
    let shift = (chain[chain.length() - 1].sleeve[3].point.x - p.x).round()
    chain.push({
      ..part,
      sleeve: part.sleeve.map(a => { ..a, point: a.point.add(v(shift, 0, 0)), }),
    })
  }
  guard chains.all(chain => {
    let last = chain[chain.length() - 1]
    (last.hi - 1).abs() < 1.0e-11 || boundary(last, 3)
  }) else {
    fail("Ruling branch ends inside a chart")
  }
  chains
}

///|
// Remove artificial split points on an affine trace. Retain the full
// time map of a curved or variable-speed trace.
fn ruling_path(
  chain : Array[RulingSpan],
  first : Bool,
  swap : Bool,
  adaptive~ : Bool,
) -> @nurbs.Curve raise {
  let start = chain[0].lo
  let length = chain[chain.length() - 1].hi - start
  let rows = chain.map(e => {
    (
      (e.hi - start) / length,
      if first {
        e.sleeve
      } else if swap {
        e.blade.map(p => { ..p, point: v(p.point.y, p.point.x, 0), })
      } else {
        e.blade
      },
    )
  })
  if adaptive {
    return trim_rows_curve(3, rows)
  }
  let a = rows[0].1[0]
  let b = rows[rows.length() - 1].1[3]
  let d = b.point.sub(a.point)
  let mut lo = 0.0
  for (hi, ps) in rows {
    for i, p in ps {
      let t = lo + (hi - lo) * i.to_double() / 3
      if p.point.sub(a.point.add(d.scale(t))).length() > 1.0e-12 {
        return trim_rows_curve(3, rows)
      }
    }
    lo = hi
  }
  @nurbs.curve(@nurbs.bezier(1), [a, b])
}

///|
// A crossing box isolates a candidate at modelling tolerance. The
// two trim endpoints must meet at the tighter UV loop tolerance.
// Solve the original two parameter equations before splitting either
// trace, including the translated copy of a curved opening.
fn ruling_station(path : Curve, rim : Curve, p : Vec) -> Double raise {
  guard path.parameter(p) is Some(a) && rim.parameter(p) is Some(b) else {
    fail("Unresolved ruling trim")
  }
  let mut t = a
  let mut u = b
  for _ in 0..<8 {
    let gap = rim.at(u).sub(path.at(t))
    if gap.length() < 1.0e-13 && near(path.at(t), p) {
      return t
    }
    let x = path.derivative(t)
    let y = rim.derivative(u)
    let det = x.cross(y).z
    if det.abs() <= 1.0e-14 * x.length() * y.length() {
      break
    }
    t = (t + gap.cross(y).z / det).clamp(min=0, max=1)
    u = (u + gap.cross(x).z / det).clamp(min=0, max=1)
  }
  fail("Unresolved ruling trim")
}

///|
// Inspection and division share the surface and the active trims.
// A measured face is only needed once the regions have been built.
priv struct TraceDomain {
  axis : Int32
  support : @nurbs.Surface
  loops : Array[SheetLoop]
}

///|
fn SheetDomain::trace_domain(f : SheetDomain) -> TraceDomain {
  { axis: f.axis, support: f.support, loops: f.loops, }
}

///|
fn TraceDomain::local_point(f : TraceDomain, p : Vec) -> Vec {
  if f.axis == 0 {
    p
  } else {
    wrap_point(p, both=f.axis == 3)
  }
}

///|
// Both fitted paths have the same parameter. Clip once in their
// common interval, including every relevant translated trim loop.
fn TraceDomain::ruling_limits(
  f : TraceDomain,
  uv : @nurbs.Curve,
  stops : Array[Double],
) -> ((Double) -> Bool) raise {
  let path = Curve::Rational(uv, 0, 1)
  // The unit rims are coordinate equations. A translated corner
  // can otherwise register twice on adjacent copies of the same rim.
  fn station(t : Double) {
    if !stops.any(k => (k - t).abs() < 1.0e-10) {
      stops.push(t)
    }
  }
  let wires = []
  let (low, high) = path.cut_range(v(0, 0, 0), v(1, 0, 0))
  for loop_ in f.loops {
    if loop_.name == "" {
      for axis in [v(0, 1, 0), v(1, 0, 0)] {
        if f.axis != 0 && axis.x == 1 {
          continue
        }
        let parts = path.extrema(axis)
        for k in [0.0, 1] {
          let mut before = 0.0
          let mut prior = 0.0
          for t in parts {
            let d = path.at(t).dot(axis) - k
            if d.abs() < 1.0e-12 {
              station(t)
            } else if d * prior < 0 && prior.abs() >= 1.0e-12 {
              station(path.root(before, t, axis, k))
            }
            before = t
            prior = d
          }
        }
      }
      continue
    }
    let sides = loop_.edges.map(edge => Side::{
      curve: Rational(edge, 0, 1),
      sources: [],
    })
    let (a, b) = cover_limits(sides)
    let shifts = if f.axis == 0 { [0.0] } else { turn_copies(a, b, low, high) }
    let rows = if f.axis == 3 {
      let box = region_box(sides.map(e => e.curve))
      let (bottom, top) = path.cut_range(v(0, 0, 0), v(0, 1, 0))
      turn_copies(box.y0, box.y1, bottom, top)
    } else {
      [0.0]
    }
    for k in shifts {
      for row in rows {
        let shift = @solid.translation(v(k, row, 0))
        let wire = sides.map(e => { ..e, curve: e.curve.placed(shift), })
        wires.push((loop_.outer, wire))
        for j, side in wire {
          if f.axis != 0 && loop_.connector(loop_.edges[j], both=f.axis == 3) {
            continue
          }
          let hits = []
          crossings(path, side.curve, p => hits.push(p))
          for p in hits {
            station(ruling_station(path, side.curve, p))
          }
        }
      }
    }
  }
  let outer = f.loops.any(w => w.outer && w.name != "")
  fn(t) {
    let p = path.at(t)
    (f.axis == 3 || (p.y > 0 && p.y < 1)) &&
    (f.axis != 0 || (p.x > 0 && p.x < 1)) &&
    (!outer || wires.any(w => w.0 && inside(w.1, p))) &&
    !wires.any(w => !w.0 && inside(w.1, p))
  }
}

///|
fn SheetDomain::winding_sections(
  sleeve : SheetDomain,
  tool : SheetDomain,
  reverse : Bool,
) -> Array[SheetSeam]? raise {
  let s = sleeve.support
  let t = tool.support
  guard sleeve.axis != 0 && spline_plane(t) is None else { return None }
  let periodic = tool.axis != 0
  let swap = !periodic &&
    (
      t.net.length() == 2 ||
      (t.net[0].length() > 2 && t.u.breaks().length() < t.v.breaks().length())
    )
  let oriented = if swap { t.transpose() } else { t }
  let (chains, adaptive) = if periodic || sleeve.axis == 3 {
    (patch_chains(s, oriented, adaptive=true, periodic~), true)
  } else {
    try {
      if s.net[0].length() == 2 && oriented.net[0].length() == 2 {
        (ruling_chains(ruled_spans(s, oriented)), false)
      } else {
        (patch_chains(s, oriented, adaptive=false, periodic~), false)
      }
    } catch {
      _ => (patch_chains(s, oriented, adaptive=true, periodic~), true)
    }
  }
  let result = sleeve
    .trace_domain()
    .section_paths(tool.trace_domain(), chains, adaptive~, swap~, reverse~)
  if result.is_empty() {
    None
  } else {
    Some(result)
  }
}

///|
// An open surface can turn back just like a sleeve, but both ends
// of its U range are real boundaries. Never translate an open UV.
fn joint_sections(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  first~ : Array[SheetLoop] = [],
  second~ : Array[SheetLoop] = [],
  touches~ : Array[SheetTouch] = [],
) -> Array[SheetSeam] raise {
  let left = TraceDomain::{ axis: 0, support: a, loops: first, }
  let right = TraceDomain::{ axis: 0, support: b, loops: second, }
  let contacts = []
  let chains = patch_chains(
    a,
    b,
    adaptive=true,
    periodic=false,
    wrap_sleeve=false,
    contacts~,
  )
  let seams = left.section_paths(
    right,
    chains,
    adaptive=true,
    swap=false,
    reverse=false,
  )
  let points : Array[SheetTouch] = []
  for t in contacts {
    if !left.active_touch(t.left) || !right.active_touch(t.right) {
      continue
    }
    // Return a point on both source surfaces. Subdivision and the
    // local stationary equations use independently rounded nets.
    let p = a.at(t.left.x, t.left.y).point
    let q = b.at(t.right.x, t.right.y).point
    guard p.sub(q).length() < 1.0e-10 && p.sub(t.hit.point).length() < 1.0e-10 else {
      fail("Contact misses the original patch pair")
    }
    if points.search_by(p => near(p.point, t.hit.point)) is Some(i) {
      guard points[i].normal.dot(t.hit.normal) > 1 - 1.0e-9 else {
        fail("Inconsistent contact normals")
      }
    } else {
      points.push(t.hit)
    }
  }
  touches.append(points)
  seams
}

///|
fn TraceDomain::section_paths(
  sleeve : TraceDomain,
  tool : TraceDomain,
  chains : Array[Array[RulingSpan]],
  adaptive~ : Bool,
  swap~ : Bool,
  reverse~ : Bool,
) -> Array[SheetSeam] raise {
  let s = sleeve.support
  let t = tool.support
  let periodic = tool.axis != 0
  let result = []
  for chain in chains {
    let first = ruling_path(chain, true, false, adaptive~)
    let second = ruling_path(chain, false, swap, adaptive~)
    let stops = [0.0, 1]
    let active = sleeve.ruling_limits(first, stops)
    let material = tool.ruling_limits(second, stops)
    stops.sort()
    for i in 1..<stops.length() {
      let lo = stops[i - 1]
      let hi = stops[i]
      let m = (lo + hi) / 2
      if !active(m) || !material(m) {
        continue
      }
      let x = subcurve_uv(first, lo, hi)
      let y = subcurve_uv(second, lo, hi)
      let curve = if adaptive {
        joined_trace(s, t, x, y, periodic~, wrap_sleeve=sleeve.axis != 0)
      } else {
        lift_trim(t, y)
      }
      let p = sleeve.local_point(x.at(0.5).point)
      let q = tool.local_point(y.at(0.5).point)
      let dir = s.at(p.x, p.y).normal().cross(t.at(q.x, q.y).normal())
      guard dir.length() > 1.0e-9 else { fail("Expected transverse rulings") }
      let flip = (dir.dot(curve.at(0.5).tangent) < 0) != reverse
      let edge = Curve::Rational(
        if flip {
          reversed_uv(curve)
        } else {
          curve
        },
        0,
        1,
      )
      let a = if flip { reversed_uv(x) } else { x }
      let b = if flip { reversed_uv(y) } else { y }
      result.push(
        if reverse {
          SheetSeam::{ edge, first: b, second: a, }
        } else {
          { edge, first: a, second: b, }
        },
      )
    }
  }
  result
}

///|
fn ruled_spans(
  s : @nurbs.Surface,
  t : @nurbs.Surface,
) -> Array[RulingSpan] raise {
  let rise = s.net[0][1].point.sub(s.net[0][0].point)
  let delta = if s.net.all(row => {
      row[0].weight == row[1].weight &&
      row[1].point.sub(row[0].point).sub(rise).length() < 1.0e-11
    }) {
    Some(rise)
  } else {
    None
  }
  let ends = s.transpose()
  let profile = ends.iso(0)
  let lower = profile.spans(0, 1)
  let upper = ends.iso(1).spans(0, 1)
  let rails = t.transpose()
  let left = rails.iso(0)
  let right = rails.iso(1)
  let pieces = []
  let spans = right.spans(0, 1)
  for i, (lo, hi, ps) in left.spans(0, 1) {
    let basis = @nurbs.bezier(left.basis.degree)
    let a = @nurbs.curve(basis, ps)
    let b = @nurbs.curve(basis, spans[i].2)
    for j, (u, r, row) in lower {
      let arc = @nurbs.curve(@nurbs.bezier(profile.basis.degree), row)
      let top = @nurbs.curve(arc.basis, upper[j].2)
      let cell = RulingCell::{ profile: arc, top, delta, a, b, }
      cell.trace(u, r - u, lo, hi - lo, pieces)
    }
  }
  pieces
}
