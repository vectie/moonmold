///|
using @solid {type Vec, v}

///|
/// Ground pivots at the origin and (ground,0,0). Choose the assembly
/// branch once for the entire input sweep.
#derive(ToJson, FromJson)
pub(all) struct FourBar {
  ground : Double
  crank : Double
  coupler : Double
  rocker : Double
  positive : Bool
}

///|
#derive(ToJson)
pub struct Pose {
  degrees : Double
  joint : Vec
  follower : Vec
  marker : Vec
  velocity_per_radian : Vec
  holding_nmm : Double
}

///|
/// Close both distance constraints, differentiate the closure equations
/// and use virtual work for the static holding torque of a point load.
/// Marker coordinates are local to the coupler, force is in world N.
pub fn FourBar::solve(
  m : FourBar,
  degrees : Double,
  marker : Vec,
  force : Vec,
) -> Pose raise {
  guard [m.ground, m.crank, m.coupler, m.rocker].all(n => n > 0 && n.is_finite()) else {
    fail("Positive link lengths required")
  }
  let z = v(0, 0, 1)
  let center = v(m.ground, 0, 0)
  let joint = @solid.rz(degrees).x.scale(m.crank)
  let axis = center.sub(joint)
  let d = axis.length()
  guard d > 1.0e-9 else { fail("Coincident linkage pivots") }
  let u = axis.scale(1 / d)
  let x = (m.coupler * m.coupler - m.rocker * m.rocker + d * d) / (2 * d)
  let h2 = m.coupler * m.coupler - x * x
  guard h2 > 1.0e-14 else { fail("Unreachable or singular linkage pose") }
  let follower = joint
    .add(u.scale(x))
    .add(z.cross(u).scale(if m.positive { h2.sqrt() } else { -h2.sqrt() }))
  let arm = follower.sub(joint).unit()
  let tangent = z.cross(follower.sub(center))
  let a = z.cross(joint)
  let b = tangent.scale(a.dot(arm) / tangent.dot(arm))
  let du = b.sub(a).scale(1 / m.coupler)
  let point = joint
    .add(arm.scale(marker.x))
    .add(z.cross(arm).scale(marker.y))
    .add(z.scale(marker.z))
  let velocity = a.add(du.scale(marker.x)).add(z.cross(du).scale(marker.y))
  {
    degrees,
    joint,
    follower,
    marker: point,
    velocity_per_radian: velocity,
    holding_nmm: -force.dot(velocity),
  }
}

///|
pub fn FourBar::trace(
  m : FourBar,
  angles : Array[Double],
  marker : Vec,
  force : Vec,
) -> Array[Pose?] {
  angles.map(deg => Some(m.solve(deg, marker, force)) catch { _ => None })
}
