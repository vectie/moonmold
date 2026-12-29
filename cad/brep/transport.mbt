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
fn transport(
  profiles : Array[@nurbs.Surface],
  path : @nurbs.Curve,
  x : Vec,
  twist : Double,
  tolerance : Double,
) -> Array[@nurbs.Surface] raise {
  path.validate()
  guard tolerance > 0 &&
    tolerance.is_finite() &&
    twist.is_finite() &&
    profiles.all(s => s.net.all(row => row.all(p => p.point.z.abs() <= EPS))) else {
    fail("Provide planar local sections and a positive fitting tolerance")
  }
  let p = path.at(0)
  guard p.tangent.length() > EPS && p.tangent.unit().cross(x).length() > EPS else {
    fail("Choose a section axis transverse to the path")
  }
  let z = p.tangent.unit()
  let initial = axis(p.point, z.cross(x).cross(z).unit(), z)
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
      let g = carry(f, path.at(t))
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
        let f = carry(carry(frames[i - 1], path.at((a + t) / 2)), path.at(t))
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
