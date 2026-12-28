///|
/// Displace one interpolation station. On each adjoining Bezier span the
/// first three homogeneous controls translate by delta times their own
/// weights. This leaves both Euclidean derivatives unchanged there. Degree
/// five keeps these controls disjoint from the three at the opposite end.
pub fn Curve::move_station(
  c : Curve,
  stations : Array[Double],
  index : Int32,
  delta : Vec,
) -> Curve raise {
  check_stations(stations, stations.length())
  guard index >= 0 && index < stations.length() else { fail("Unknown station") }
  c.validate()
  if delta.length() == 0 {
    return c
  }
  let mut x = c
  while x.basis.degree < 5 {
    x = x.elevate()
  }
  let t = stations[index]
  // Only isolate the two spans touched by this edit, even on a dense
  // imported spline. An intervening knot further limits the support.
  let mut a = stations[(index - 1).max(0)]
  let mut b = stations[(index + 1).min(stations.length() - 1)]
  for u in x.basis.breaks() {
    if u < t {
      a = a.max(u)
    }
    if u > t {
      b = b.min(u)
    }
  }
  for u in [a, t, b] {
    if u > 0 && u < 1 {
      for _ in 0..<x.basis.continuity(u) {
        x = x.insert(u)
      }
    }
  }
  let k = x.basis.knots.filter(u => u <= t).length() - 1 - x.basis.degree
  let center = if t == 1 { x.poles.length() - 1 } else { k }
  let poles = x.poles.copy()
  for i in (center - 2).max(0)..<(center + 3).min(poles.length()) {
    poles[i] = { ..poles[i], point: poles[i].point.add(delta), }
  }
  curve(x.basis, poles)
}

///|
/// Refine all iso-direction control polygons together. Each operation
/// works in homogeneous coordinates, including on nonuniform rational nets.
pub fn Surface::refine(
  s : Surface,
  along_u~ : Bool,
  knot? : Double,
) -> Surface raise {
  let working = if along_u { s.transpose() } else { s }
  let rows = working.net.map(ps => {
    let c = curve(working.v, ps)
    match knot {
      Some(t) => c.insert(t)
      None => c.elevate()
    }
  })
  let refined = surface(working.u, rows[0].basis, rows.map(c => c.poles))
  if along_u {
    refined.transpose()
  } else {
    refined
  }
}
