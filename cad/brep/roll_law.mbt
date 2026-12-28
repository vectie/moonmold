///|
// Stations are fractions of the whole directed path. A quintic between
// prescribed radii has zero slope and curvature at both ends, so even
// unequal intervals meet smoothly without overshooting either value.
priv struct RollLaw {
  rows : Array[(Double, Double)]
  anchor : Vec
}

///|
fn RollLaw::at(law : RollLaw, t : Double, signed : Double) -> (Double, Double) {
  let sign = if signed > 0 { 1.0 } else { -1.0 }
  for i in 1..<law.rows.length() {
    let (b, y) = law.rows[i]
    if t <= b {
      let (a, x) = law.rows[i - 1]
      let u = ((t - a) / (b - a)).max(0).min(1)
      let h = u * u * u * (10 + u * (6 * u - 15))
      let slope = 30.0 * u * u * (1 - u) * (1 - u) / (b - a)
      return (sign * (x + (y - x) * h), sign * (y - x) * slope)
    }
  }
  (sign * law.rows[law.rows.length() - 1].1, 0)
}

///|
fn Body::profiled_rim(
  b : Body,
  index : Int32,
  tag : String,
  op : Finish,
  anchor : Vec,
) -> Body raise {
  let rows = round_stations(op)
  guard rows.length() >= 2 && rows[0].0 == 0 && rows[rows.length() - 1].0 == 1 else {
    fail("Radius stations must span the full path")
  }
  let mut peak = 0.0
  for k, row in rows {
    guard (k == 0 || row.0 > rows[k - 1].0) && row.1 > EPS && row.1 <= 10000 else {
      fail("Use increasing stations and positive radii")
    }
    peak = peak.max(row.1)
  }
  if rows.all(row => row.1 == peak) {
    return b.rolling_rim([index], tag, peak)
  }
  guard b.rim_pair(index) is None || rows[0].1 == rows[rows.length() - 1].1 else {
    fail("Match the start and end radii on a closed path")
  }
  b.rolling_rim([index], tag, peak, law={ rows, anchor, })
}

///|
// At a moving plane P.(C-O)=0 differentiate both offset constraints
// n.C'=-r' and the plane equation. Envelope normals m must satisfy
// m.C'=-r' too. Their circle on the sphere is displaced from C.
fn canal_arc(
  center : Vec,
  x : RollContact,
  y : RollContact,
  plane : Vec,
  origin : Vec,
  r : Double,
  motion : (Double, Vec, Vec),
) -> Array[@nurbs.Pole] raise {
  let (dr, dplane, dorigin) = motion
  let advance = plane.dot(dorigin) + dplane.dot(origin.sub(center))
  let tangent = x.normal.cross(y.normal)
  let velocity = y.normal
    .cross(plane)
    .add(plane.cross(x.normal))
    .scale(-dr)
    .add(tangent.scale(advance))
    .scale(1 / tangent.dot(plane))
  let speed2 = velocity.dot(velocity)
  guard advance > 0 && speed2 > dr * dr else {
    fail("Collapsed rolling envelope")
  }
  let shift = velocity.scale(r * dr / speed2)
  let a = x.normal.scale(r).add(shift)
  let b = y.normal.scale(r).add(shift)
  let w = ((1.0 + a.unit().dot(b.unit())) * 0.5).sqrt()
  guard w > 1.0e-5 && a.cross(b).dot(velocity) * r > 0 else {
    fail("Folded rolling envelope")
  }
  [
    { point: x.point, weight: 1, },
    {
      point: center.sub(shift).add(a.add(b).scale(1 / (2 * w * w))),
      weight: w,
    },
    { point: y.point, weight: 1, },
  ]
}
