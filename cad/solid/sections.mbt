///|
// Adjacent sections share all vertices. A non-planar quad is split on
// the same diagonal throughout a loft. Axis edges vanish on revolution.
fn strip(faces : Array[Polygon], a : Array[Vec], b : Array[Vec]) -> Unit raise {
  for i, p in a {
    let j = (i + 1) % a.length()
    let q = a[j]
    let r = b[j]
    let s = b[i]
    if p == s && q == r {
      continue
    }
    let normal = q.sub(p).cross(r.sub(p))
    if p == s ||
      q == r ||
      normal.dot(s.sub(p)).abs() <= normal.length() * 1.0e-9 {
      guard polygon([p, q, r, s]) is Some(side) else {
        fail("Collapsed section side")
      }
      faces.push(side)
    } else {
      guard polygon([p, q, r]) is Some(first) &&
        polygon([p, r, s]) is Some(second) &&
        first.plane.normal.dot(second.plane.normal) > 0 else {
        fail("Folded loft side")
      }
      faces.push(first)
      faces.push(second)
    }
  }
}

///|
/// Connect two corresponding, consistently ordered XY contours. Unlike
/// loft, this operation permits non-parallel edges with triangular sides.
///
/// ```mbt check
/// test {
///   let a = [@solid.v(0, 0, 0), @solid.v(2, 0, 0), @solid.v(0, 1, 0)]
///   assert_true(
///     (@solid.blend(a, a.map(p => @solid.v(p.x, p.y, 4))).volume() - 4).abs() <
///     1.0e-8,
///   )
/// }
/// ```
pub fn blend(a : Array[Vec], b : Array[Vec]) -> Solid raise {
  guard a.length() >= 3 &&
    a.length() <= 256 &&
    b.length() == a.length() &&
    b[0].z - a[0].z > WELD_TOLERANCE_MM else {
    fail("Loft needs matching rings and positive height")
  }
  check_ring(a)
  check_ring(b)
  for k in 1..<8 {
    let t = k.to_double() / 8
    check_ring(a.mapi((i, p) => p.scale(1 - t).add(b[i].scale(t))))
  }
  let faces = cap_faces(a).map(p => p.flip())
  strip(faces, a, b)
  faces.append(cap_faces(b))
  { faces, }
}

///|
fn section_cap(
  profile : Array[Vec],
  frame : Frame,
  start : Bool,
) -> Array[Polygon] raise {
  let cap : Solid = { faces: cap_faces(profile), }
  let faces = cap.transform(frame).faces
  if start {
    faces.map(p => p.flip())
  } else {
    faces
  }
}

///|
/// Turn an XY radius/height section about local Z, starting on +X and
/// proceeding clockwise when seen from above. Share the seam on full turns.
///
/// ```mbt check
/// test {
///   let p = [
///     @solid.v(0, 0, 0),
///     @solid.v(1, 0, 0),
///     @solid.v(1, 2, 0),
///     @solid.v(0, 2, 0),
///   ]
///   assert_true((@solid.revolve(p, 360, 4).volume() - 4).abs() < 1.0e-8)
/// }
/// ```
pub fn revolve(
  profile : Array[Vec],
  degrees : Double,
  sectors : Int32,
) -> Solid raise {
  guard profile.length() >= 3 &&
    profile.length() <= 256 &&
    profile.length() * sectors <= 8192 &&
    degrees >= 0.01 &&
    degrees <= 360 &&
    sectors >= 1 &&
    sectors <= 256 &&
    degrees <= 90 * sectors.to_double() &&
    profile.iter().all(p => p.x >= 0 && p.z == 0) else {
    fail("Invalid revolution")
  }
  check_ring(profile)
  fn at(angle : Double) -> Frame {
    let f = rz(-angle)
    { x: f.x, y: f.z, z: f.y.scale(-1), origin: f.origin, }
  }
  let start = at(0)
  let closed = degrees == 360
  let faces = if closed { [] } else { section_cap(profile, start, true) }
  let first = profile.map(p => start.point(p))
  let mut prev = first
  for k in 1..<=sectors {
    let frame = at(degrees * k.to_double() / sectors.to_double())
    let ring = if k == sectors && closed {
      first
    } else {
      profile.map(p => frame.point(p))
    }
    strip(faces, prev, ring)
    prev = ring
  }
  if !closed {
    faces.append(section_cap(profile, at(degrees), false))
  }
  { faces, }
}

///|
// Minimal rotation from one tangent to the next. Avoid the arbitrary
// twist that a new global up vector at each bend would introduce.
fn transport(x : Vec, from : Vec, to : Vec) -> Vec raise {
  let d = 1.0 + from.dot(to)
  guard d > 1.0e-7 else { fail("Rail reverses direction") }
  let axis = from.cross(to)
  x.add(axis.cross(x)).add(axis.cross(axis.cross(x)).scale(1 / d)).unit()
}

///|
/// Sweep a closed XY section along an open polyline. Project both
/// incident profiles onto their common bisecting plane at each bend.
///
/// ```mbt check
/// test {
///   let p = [@solid.v(0, 0, 0), @solid.v(1, 0, 0), @solid.v(0, 2, 0)]
///   assert_true(
///     (@solid.sweep(p, [@solid.v(0, 0, 0), @solid.v(0, 0, 3)]).volume() - 3).abs() <
///     1.0e-8,
///   )
/// }
/// ```
pub fn sweep(profile : Array[Vec], rail : Array[Vec]) -> Solid raise {
  guard profile.length() >= 3 &&
    profile.length() <= 256 &&
    profile.iter().all(p => p.z == 0) &&
    rail.length() >= 2 &&
    rail.length() <= 64 &&
    rail.length() * profile.length() <= 8192 &&
    rail
    .iter()
    .all(p => p.x.abs() <= 10000 && p.y.abs() <= 10000 && p.z.abs() <= 10000) else {
    fail("Invalid sweep")
  }
  check_ring(profile)
  let dirs : Array[Vec] = []
  for i in 1..<rail.length() {
    let tangent = rail[i].sub(rail[i - 1])
    guard tangent.length() > WELD_TOLERANCE_MM else {
      fail("Collapsed rail segment")
    }
    dirs.push(tangent.unit())
  }
  let z = dirs[0]
  let x = if z.z < -0.999999 {
    v(0, 1, 0).cross(z).unit()
  } else {
    transport(v(1, 0, 0), v(0, 0, 1), z)
  }
  let mut frame : Frame = { x, y: z.cross(x), z, origin: rail[0], }
  let faces = section_cap(profile, frame, true)
  let mut prev = profile.map(p => frame.point(p))
  for i, dir in dirs {
    let next = if i + 1 < dirs.length() { dirs[i + 1] } else { dir }
    let nx = transport(frame.x, dir, next)
    let bisect = dir.add(next)
    let origin = rail[i + 1]
    let ring = profile.map(p => {
      let d = frame.direction(p)
      origin.add(d).sub(dir.scale(d.dot(bisect) / dir.dot(bisect)))
    })
    for j, pt in ring {
      guard pt.sub(prev[j]).dot(dir) > WELD_TOLERANCE_MM else {
        fail("Sweep folds at a short bend")
      }
    }
    strip(faces, prev, ring)
    prev = ring
    frame = { x: nx, y: next.cross(nx), z: next, origin, }
  }
  faces.append(section_cap(profile, frame, false))
  { faces, }
}
