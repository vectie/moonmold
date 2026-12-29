///|
// Shortest rotation between successive unit tangents. Keep twist
// independent of the transport to avoid accumulating the user angle.
fn carry(old : Frame, p : @nurbs.Jet) -> Frame raise {
  guard p.tangent.length() > EPS else { fail("Stationary sweep path") }
  let z = p.tangent.unit()
  let k = old.z.cross(z)
  let c = old.z.dot(z)
  guard c > -0.99999999 else { fail("Sweep doubles back") }
  let x = old.x
    .add(k.cross(old.x))
    .add(k.cross(k.cross(old.x)).scale(1 / (1 + c)))
  axis(p.point, z.cross(x).cross(z).unit(), z)
}

///|
fn transported(
  frame : Frame,
  c : @nurbs.Curve,
  twist : Double,
) -> @nurbs.Curve raise {
  let f = frame.then(@solid.rz(twist))
  @nurbs.curve(c.basis, c.poles.map(p => { ..p, point: f.point(p.point), }))
}

///|
// Successive rotations on a spatial path depend on the subdivision.
// Integrate a common orientation field using only the path. For a
// planar rail all tangent rotations share an axis and commute.
fn path_frames(
  path : @nurbs.Curve,
  initial : Frame,
) -> Array[(Double, Frame)] raise {
  let offsets = path.poles.map(p => p.point.sub(initial.origin))
  let mut normal = v(0, 0, 0)
  for d in offsets {
    let n = initial.z.cross(d)
    if n.length() > normal.length() {
      normal = n
    }
  }
  if normal.length() <= 1.0e-12 ||
    offsets.all(d => d.dot(normal.unit()).abs() <= 1.0e-12) {
    return []
  }
  let field = [(0.0, initial)]
  fn integrate(
    a : Double,
    b : Double,
    old : Frame,
    depth : Int32,
  ) -> Frame raise {
    let m = (a + b) / 2
    let mid = path.at(m)
    let end = path.at(b)
    let left = carry(old, mid)
    let right = carry(left, end)
    if old.z.dot(left.z) > 0.99 &&
      left.z.dot(right.z) > 0.99 &&
      right.x.sub(carry(old, end).x).length() < 1.0e-9 {
      field.push((b, right))
      return right
    }
    guard depth < 18 else { fail("Sweep orientation unresolved") }
    let f = integrate(a, m, old, depth + 1)
    integrate(m, b, f, depth + 1)
  }
  let knots = path.basis.breaks()
  let mut last = initial
  for i in 1..<knots.length() {
    last = integrate(knots[i - 1], knots[i], last, 0)
  }
  field
}

///|
fn transport(
  rings : Array[Array[@nurbs.Surface]],
  path : @nurbs.Curve,
  x : Vec,
  twist : Double,
  tolerance : Double,
  stops~ : Array[PassageStop?] = [],
) -> Array[Array[@nurbs.Surface]] raise {
  path.validate()
  guard tolerance > 0 &&
    tolerance.is_finite() &&
    twist.is_finite() &&
    rings.all(profiles => {
      profiles.all(s => s.net.all(row => row.all(p => p.point.z.abs() <= EPS)))
    }) else {
    fail("Provide planar local sections and a positive fitting tolerance")
  }
  let p = path.at(0)
  guard p.tangent.length() > EPS && p.tangent.unit().cross(x).length() > EPS else {
    fail("Choose a section axis transverse to the path")
  }
  let z = p.tangent.unit()
  let initial = axis(p.point, z.cross(x).cross(z).unit(), z)
  let field = if rings.length() == 1 { [] } else { path_frames(path, initial) }
  rings.mapi((i, profiles) => {
    let stop = if i == 0 || stops.is_empty() { None } else { stops[i - 1] }
    fit_ring(profiles, path, initial, field, twist, tolerance, stop)
  })
}

///|
fn fit_ring(
  profiles : Array[@nurbs.Surface],
  path : @nurbs.Curve,
  initial : Frame,
  field : Array[(Double, Frame)],
  twist : Double,
  tolerance : Double,
  stop : PassageStop?,
) -> Array[@nurbs.Surface] raise {
  fn orient(t : Double, a : Double, old : Frame) -> Frame raise {
    if field.is_empty() {
      return carry(carry(old, path.at((a + t) / 2)), path.at(t))
    }
    let mut lo = 0
    let mut hi = field.length()
    while lo + 1 < hi {
      let k = (lo + hi) / 2
      if field[k].0 <= t {
        lo = k
      } else {
        hi = k
      }
    }
    let (start, f) = field[lo]
    if start == t {
      f
    } else {
      carry(carry(f, path.at((start + t) / 2)), path.at(t))
    }
  }
  // A guide knot may occur only on the two walls incident on it.
  // Carry every section and guide knot, in a common station list.
  let mut ts = []
  for wall in profiles {
    for t in wall.u.breaks() {
      if !ts.contains(t) {
        ts.push(t)
      }
    }
  }
  // Land the floor in the true moving frame, even between fitted rows.
  if stop is Some(limit) && !ts.contains(limit.station) {
    ts.push(limit.station)
  }
  for t in path.basis.breaks() {
    // Chord length normalization can differ from a station ratio by
    // one ulp. Keep the authored section in that case.
    if !ts.any(u => (t - u).abs() <= 1.0e-14) {
      ts.push(t)
    }
  }
  ts.sort()
  if twist == 0 &&
    rational_transport(profiles, path, initial, ts) is Some(walls) {
    return walls
  }
  // Evaluate the rail and frame between fitted stations. Refine only
  // intervals whose lifted control points miss the requested tolerance.
  for _ in 0..<20 {
    guard ts.length() <= 1025 else { fail("Sweep fit exceeds edge capacity") }
    let frames = [initial]
    let next = [0.0]
    for i in 1..<ts.length() {
      let u = ts[i - 1]
      let t = ts[i]
      let mid = (t + u) / 2
      let f = carry(frames[i - 1], path.at(mid))
      let g = if field.is_empty() {
        carry(f, path.at(t))
      } else {
        orient(t, u, frames[i - 1])
      }
      if (t - u) * twist.abs() > 30 ||
        frames[i - 1].z.dot(f.z) < 0.95 ||
        g.z.dot(f.z) < 0.95 {
        next.push(mid)
      }
      next.push(t)
      frames.push(g)
    }
    if ts.length() != next.length() {
      ts = next
      continue
    }
    let sheets = profiles.map(s => {
      @nurbs.loft(
        ts,
        ts.mapi((i, t) => transported(frames[i], s.iso(t), twist * t)),
      )
    })
    let refined = [0.0]
    for i in 1..<ts.length() {
      let a = ts[i - 1]
      let b = ts[i]
      let mut split = false
      for k in [0.25, 0.5, 0.75] {
        let t = a + (b - a) * k
        let f = orient(t, a, frames[i - 1])
        for j, s in profiles {
          let target = transported(f, s.iso(t), twist * t)
          let actual = sheets[j].iso(t)
          for h, q in target.poles {
            if q.point.sub(actual.poles[h].point).length() > tolerance {
              split = true
              break
            }
          }
          if split {
            break
          }
        }
        if split {
          break
        }
      }
      if split {
        refined.push((a + b) / 2)
      }
      refined.push(b)
    }
    if refined.length() == ts.length() {
      check_sweep_spans(sheets, frames)
      return sheets
    }
    ts = refined
  }
  fail("Sweep did not reach the requested tolerance")
}
