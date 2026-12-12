///|
fn turn(a : Vec, b : Vec, c : Vec) -> Double {
  (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)
}

///|
/// Reject self intersections, repeated vertices, reversed rings and collinear
/// vertices before ear clipping. Coordinates are in local plane units.
fn check_ring(ring : Array[Vec]) -> Unit raise {
  let n = ring.length()
  let mut area = 0.0
  for i, a in ring {
    let b = ring[(i + 1) % n]
    guard a.x.abs() <= 10000 &&
      a.y.abs() <= 10000 &&
      a.z == ring[0].z &&
      a.z.abs() <= 10000 &&
      a.sub(b).length() > WELD_TOLERANCE_MM &&
      turn(a, b, ring[(i + 2) % n]).abs() > 1.0e-9 else {
      fail("invalid loft vertex")
    }
    area += a.x * b.y - a.y * b.x
    for j in (i + 2)..<n {
      if i == 0 && j == n - 1 {
        continue
      }
      let c = ring[j]
      let d = ring[(j + 1) % n]
      if maximum(a.x, b.x) < minimum(c.x, d.x) ||
        maximum(c.x, d.x) < minimum(a.x, b.x) ||
        maximum(a.y, b.y) < minimum(c.y, d.y) ||
        maximum(c.y, d.y) < minimum(a.y, b.y) {
        continue
      }
      if turn(a, b, c) * turn(a, b, d) <= 0 &&
        turn(c, d, a) * turn(c, d, b) <= 0 {
        fail("self-intersecting loft")
      }
    }
  }
  guard area > 1.0e-8 else {
    fail("loft requires counterclockwise profile rings")
  }
}

///|
fn cap_faces(ring : Array[Vec]) -> Array[Polygon] raise {
  let n = ring.length()
  let mut convex = true
  for i in 0..<n {
    if turn(ring[i], ring[(i + 1) % n], ring[(i + 2) % n]) < 0 {
      convex = false
    }
  }
  if convex {
    return [polygon(ring).unwrap()]
  }
  let points = ring.copy()
  let faces = []
  while points.length() > 3 {
    let count = points.length()
    for i, b in points {
      let a = points[(i + count - 1) % count]
      let c = points[(i + 1) % count]
      if turn(a, b, c) <= 1.0e-9 {
        continue
      }
      if points.any(p => {
          p != a &&
          p != b &&
          p != c &&
          turn(a, b, p) >= -1.0e-9 &&
          turn(b, c, p) >= -1.0e-9 &&
          turn(c, a, p) >= -1.0e-9
        }) {
        continue
      }
      faces.push(polygon([a, b, c]).unwrap())
      ignore(points.remove(i))
      break
    }
    if count == points.length() {
      fail("invalid loft cap")
    }
  }
  guard polygon(points) is Some(face) && face.plane.normal.z > 0 else {
    fail("degenerate loft cap")
  }
  faces.push(face)
  faces
}

///|
/// Loft matching horizontal rings, including concave profiles. Parallel
/// corresponding edges keep every side planar. No twist or interpolation
/// of mismatched point counts is inferred.
///
/// ```mbt check
/// test {
///   let base = [@solid.v(0, 0, 0), @solid.v(2, 0, 0), @solid.v(0, 1, 0)]
///   let top = base.map(p => @solid.v(p.x, p.y, 3))
///   assert_true((@solid.loft(base, top).volume() - 3).abs() < 1.0e-8)
/// }
/// ```
pub fn loft(base : Array[Vec], top : Array[Vec]) -> Solid raise {
  let n = base.length()
  guard n >= 3 &&
    n <= 256 &&
    top.length() == n &&
    top[0].z - base[0].z > WELD_TOLERANCE_MM else {
    fail("invalid loft rings")
  }
  check_ring(base)
  check_ring(top)
  let faces = cap_faces(base).map(p => p.flip())
  faces.append(cap_faces(top))
  for i in 0..<n {
    let j = (i + 1) % n
    let lower = base[j].sub(base[i])
    let upper = top[j].sub(top[i])
    guard lower.dot(upper) > 0 &&
      lower.unit().cross(upper.unit()).length() < 1.0e-8 &&
      polygon([base[i], base[j], top[j], top[i]]) is Some(side) else {
      fail("loft sides must be planar and consistently ordered")
    }
    faces.push(side)
  }
  { faces, }
}
