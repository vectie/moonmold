///|
#derive(ToJson)
pub(all) struct Witness {
  first : String
  second : String
  clearance : @brep.Clearance
}

///|
#derive(ToJson)
pub struct Sample {
  at : Double
  witness : Witness
}

///|
#derive(ToJson)
pub struct Sweep {
  nearest : Sample?
  lower_mm : Double
  contact : Sample?
  unresolved : Array[(Double, Double)]
  evaluations : Int32
}

///|
/// Given a bound on relative speed in mm per unit of travel, enclose
/// the minimum gap and bracket the earliest witnessed contact. A lost
/// witness or exhausted budget leaves an explicit interval.
pub fn inspect_range(
  start : Double,
  stop : Double,
  speed : Double,
  probe : (Double) -> Witness?,
  invariant? : Witness,
  tolerance~ : Double = 0.001,
  limit~ : Int32 = 256,
  contact_only~ : Bool = false,
) -> Sweep raise {
  guard stop > start &&
    start.is_finite() &&
    stop.is_finite() &&
    speed >= 0 &&
    speed.is_finite() &&
    tolerance > 0 &&
    limit >= 2 else {
    fail("Invalid motion bounds")
  }
  let mut best = match invariant {
    Some(w) => w.clearance.gap_mm.max(0)
    None => 1.0e100
  }
  let mut lower = best
  let mut nearest = invariant.map(witness => Sample::{ at: start, witness, })
  let mut contact = if invariant is Some(w) && w.clearance.contact != Separated {
    nearest
  } else {
    None
  }
  let mut count = 0
  let holes = []
  fn sample(t : Double) -> Double? {
    count += 1
    guard probe(t) is Some(witness) else { return None }
    let gap = witness.clearance.gap_mm.max(0)
    let s : Sample = { at: t, witness, }
    if gap < best {
      best = gap
      nearest = Some(s)
    }
    if witness.clearance.contact != Separated {
      if contact is None {
        contact = Some(s)
      } else if contact is Some(c) && t < c.at {
        contact = Some(s)
      }
    }
    Some(gap)
  }
  fn visit(
    a : Double,
    b : Double,
    left : Double?,
    right : Double?,
    depth : Int32,
  ) -> Unit {
    if contact is Some(first) && first.at <= a {
      lower = 0
      return
    }
    guard left is Some(x) && right is Some(y) else {
      holes.push((a, b))
      lower = 0
      return
    }
    let span = (b - a) * speed
    // Gap is Lipschitz, so intersect the two endpoint cones.
    let bound = ((x + y - span) * 0.5 - 1.0e-7).max(0).min(x).min(y)
    if bound > 0 &&
      (contact_only || contact is Some(_) || bound >= best - tolerance) {
      lower = lower.min(bound)
      return
    }
    let mid = (a + b) * 0.5
    if count >= limit ||
      depth >= 56 ||
      mid <= a ||
      mid >= b ||
      span <= tolerance {
      lower = lower.min(bound)
      if bound <= 0 || bound < best - tolerance {
        holes.push((a, b))
      }
      return
    }
    let gap = sample(mid)
    visit(a, mid, left, gap, depth + 1)
    visit(mid, b, gap, right, depth + 1)
  }
  let left = sample(start)
  let right = sample(stop)
  visit(start, stop, left, right, 0)
  {
    nearest,
    lower_mm: lower.min(best),
    contact,
    unresolved: holes,
    evaluations: count,
  }
}

///|
#derive(Eq, ToJson, FromJson)
pub(all) enum Drive {
  Slide(@solid.Vec, Double)
  Spin(@solid.Frame, Double)
}

///|
/// The ratio maps a common input to displacement or angle. Negative
/// ratios reverse a follower. A screw and gear pair can share one input.
pub fn Drive::pose(d : Drive, travel : Double) -> @solid.Frame {
  match d {
    Slide(dir, ratio) => @solid.translation(dir.scale(travel * ratio))
    Spin(f, ratio) => f.then(@solid.rz(travel * ratio)).then(f.inverse())
  }
}

///|
pub fn Drive::speed(d : Drive, body : @brep.Body) -> Double {
  match d {
    Slide(dir, ratio) => dir.length() * ratio.abs()
    Spin(f, ratio) => {
      let (a, b) = body.bounds()
      let mut radius = 0.0
      for x in [a.x, b.x] {
        for y in [a.y, b.y] {
          for z in [a.z, b.z] {
            radius = radius.max(
              @solid.v(x, y, z).sub(f.origin).cross(f.z).length(),
            )
          }
        }
      }
      radius * ratio.abs() * @math.PI / 180
    }
  }
}

///|
pub fn sweep_pair(
  a : @brep.Body,
  first : Drive,
  b : @brep.Body,
  second : Drive,
  lo : Double,
  hi : Double,
) -> Sweep raise {
  inspect_range(lo, hi, first.speed(a) + second.speed(b), t => {
    try {
      let x = a.transform(first.pose(t))
      let y = b.transform(second.pose(t))
      Some({ first: "a", second: "b", clearance: x.clearance(y), })
    } catch {
      _ => None
    }
  })
}
