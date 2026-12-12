///|
/// Clip ears of a convex ring by largest turn. The remaining signed
/// area must be positive so no step can strand collinear edge splits.
fn clip_ring(
  vertices : Array[Vec],
  ring : Array[Int32],
  normal : Vec,
) -> Array[(Int32, Int32, Int32)]? {
  if ring.length() > 512 {
    return None
  }
  let left = ring.copy()
  let faces = []
  let origin = vertices[left[0]]
  let mut area = 0.0
  for i, a in left {
    let b = left[(i + 1) % left.length()]
    area += vertices[a].sub(origin).cross(vertices[b].sub(origin)).dot(normal)
  }
  while left.length() > 3 {
    let n = left.length()
    let mut best = -1
    let mut largest = 1.0e-11
    for i, b in left {
      let a = left[(i + n - 1) % n]
      let c = left[(i + 1) % n]
      let turn = vertices[b]
        .sub(vertices[a])
        .cross(vertices[c].sub(vertices[b]))
        .dot(normal)
      if turn < -1.0e-8 {
        return None
      }
      if turn > largest && area - turn > 1.0e-10 {
        best = i
        largest = turn
      }
    }
    if best < 0 {
      return None
    }
    area -= largest
    faces.push((left[(best + n - 1) % n], left[best], left[(best + 1) % n]))
    ignore(left.remove(best))
  }
  guard left is [a, b, c] &&
    vertices[b].sub(vertices[a]).cross(vertices[c].sub(vertices[b])).dot(normal) >
    1.0e-11 else {
    return None
  }
  faces.push((a, b, c))
  Some(faces)
}
