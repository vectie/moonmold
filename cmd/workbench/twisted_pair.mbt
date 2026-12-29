///|
priv struct Twist {
  base : Double
  top : Double
  height : Double
  extra : Double
  turns : Int32
  bulge : Double
  bow : Double
}

///|
// r(t) = (1-t)R + tr + 4t(1-t)b. The middle control point
// sets twice the displacement at half height. Keep the cutter clear
// of the actual maximum, even when it is away from the midpoint.
fn widest_radius(base : Double, top : Double, bulge : Double) -> Double raise {
  let maximum = base.max(top)
  if bulge == 0 {
    return maximum
  }
  let t = 0.5 + (top - base) / (8 * bulge)
  if t <= 0 || t >= 1 {
    return maximum
  }
  let radius = (1.0 - t) * base + t * top + 4.0 * t * (1.0 - t) * bulge
  guard radius > 0 else { fail("Sleeve reaches axis") }
  maximum.max(radius)
}

///|
// The two rails of the cutter are independent cubic rational curves.
// Elevate the quadratic circle and multiply its denominator by the
// linear rise on each quadrant. No section curves are authored here.
fn twisted_pair(
  radius : Double,
  height : Double,
  extra : Double,
  turns : Int32,
  top? : Double,
  bulge~ : Double = 0,
  bow~ : Double = 0,
) -> @scene.SheetPlan raise {
  let upper = top.unwrap_or(radius)
  guard bulge.is_finite() &&
    bow.is_finite() &&
    upper.is_finite() &&
    upper > 0 &&
    radius.is_finite() &&
    height.is_finite() &&
    extra.is_finite() &&
    radius > 0 &&
    height > 0 &&
    extra > 0 &&
    turns != 0 &&
    turns >= -4 &&
    turns <= 4 else {
    fail("Check twist dimensions")
  }
  let axis = @solid.v(0, 0, 1)
  let origin = @solid.v(0, 0, 0)
  let reach = widest_radius(radius, upper, bulge) + extra
  let points = [@solid.v(radius, 0, 0)]
  if bulge != 0 {
    points.push(@solid.v((radius + upper) / 2 + 2 * bulge, 0, height / 2))
  }
  points.push(@solid.v(upper, 0, height))
  let profile = @nurbs.curve(
    @nurbs.bezier(points.length() - 1),
    points.map(point => { point, weight: 1, }),
  )
  let count = 4 * turns.abs()
  let x = @solid.v(if turns > 0 { -1 } else { 1 }, 0, 0)
  let y = @solid.v(0, 1, 0)
  let dirs = [y, x, y.scale(-1), x.scale(-1)]
  let knots = [0.0]
  for i in 0..<=count {
    knots.append(Array::make(3, i.to_double() / count.to_double()))
  }
  knots.push(1)
  let basis = @nurbs.basis(3, knots)
  fn rail(r : Double) -> @nurbs.Curve raise {
    let w = 2.0 * 0.5.sqrt()
    let q = w / (1.0 + w)
    let k = (1.0 + w) / 3
    let poles = []
    for i in 0..<count {
      let a = dirs[i % 4]
      let b = dirs[(i + 1) % 4]
      fn emit(p : @solid.Vec, z : Double, weight : Double) {
        let rise = height * (i.to_double() + z) / count.to_double()
        poles.push(@nurbs.Pole::{
          point: p.scale(r).add(axis.scale(rise)),
          weight,
        })
      }
      if i == 0 {
        emit(a, 0, 1)
      }
      emit(a.add(b.scale(q)), 1 / (1.0 + w), k)
      emit(a.scale(q).add(b), q, k)
      emit(b, 1, 1)
    }
    @nurbs.curve(basis, poles)
  }
  let left = rail(-reach)
  let right = rail(reach)
  let second : @brep.Sheet = if bow == 0 {
    Rule(left, right)
  } else {
    // A rotating quadratic section with a measured centre displacement.
    let centre = rail(2 * bow).poles.map(p => {
      ..p,
      point: @solid.v(p.point.y, -p.point.x, p.point.z),
    })
    Net(@nurbs.bezier_rows([left, @nurbs.curve(basis, centre), right]))
  }
  {
    schema: "moonmold.sheet-pair.v2",
    first: Turn(profile, origin, axis, 360),
    second,
    keep_first: [],
    keep_second: [],
  }
}

///|
// Expose dimensions again after reopening only if regenerating both
// surfaces reproduces the exact source, including all rail weights.
fn twist_dimensions(pair : @scene.SheetPlan) -> Twist? {
  guard pair.first is Turn(c, _, _, _) &&
    (c.poles.length() == 2 || c.poles.length() == 3) else {
    return None
  }
  let (rail, bow) = match pair.second {
    Rule(_, b) => (b.poles, 0.0)
    Net(s) if s.net.length() == 3 && !s.net[1].is_empty() =>
      (s.net[2], s.net[1][0].point.x / 2)
    _ => return None
  }
  guard rail.length() >= 13 else { return None }
  let base = c.poles[0].point.x
  let last = c.poles[c.poles.length() - 1].point
  let top = last.x
  let height = last.z
  let bulge = if c.poles.length() == 3 {
    (c.poles[1].point.x - (base + top) / 2) / 2
  } else {
    0.0
  }
  let maximum = widest_radius(base, top, bulge) catch { _ => return None }
  let extra = rail[0].point.y - maximum
  let turns = (rail.length() - 1) /
    12 *
    (if rail[1].point.x < 0 { 1 } else { -1 })
  let check = twisted_pair(base, height, extra, turns, top~, bulge~, bow~) catch {
    _ => return None
  }
  if pair.first == check.first && pair.second == check.second {
    Some({ base, top, height, extra, turns, bulge, bow, })
  } else {
    None
  }
}
