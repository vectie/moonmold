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
) -> @scene.SheetPlan raise {
  let upper = top.unwrap_or(radius)
  guard upper.is_finite() &&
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
  let profile = @nurbs.curve(@nurbs.bezier(1), [
    { point: @solid.v(radius, 0, 0), weight: 1, },
    { point: @solid.v(upper, 0, height), weight: 1, },
  ])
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
  let reach = radius.max(upper) + extra
  {
    schema: "moonmold.sheet-pair.v2",
    first: Turn(profile, origin, axis, 360),
    second: Rule(rail(-reach), rail(reach)),
    keep_first: [],
    keep_second: [],
  }
}

///|
// Expose dimensions again after reopening only if regenerating both
// surfaces reproduces the exact source, including all rail weights.
fn twist_dimensions(
  pair : @scene.SheetPlan,
) -> (Double, Double, Double, Double, Int32)? {
  guard pair.first is Turn(c, _, _, _) &&
    c.poles.length() == 2 &&
    pair.second is Rule(_, b) &&
    b.poles.length() >= 13 else {
    return None
  }
  let r = c.poles[0].point.x
  let top = c.poles[1].point.x
  let h = c.poles[1].point.z
  let extra = b.poles[0].point.y - r.max(top)
  let turns = (b.poles.length() - 1) /
    12 *
    (if b.poles[1].point.x < 0 { 1 } else { -1 })
  let check = twisted_pair(r, h, extra, turns, top~) catch { _ => return None }
  if pair.first == check.first && pair.second == check.second {
    Some((r, top, h, extra, turns))
  } else {
    None
  }
}
