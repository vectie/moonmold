///|
fn merged(a : Polygon, b : Polygon, i : Int32, j : Int32) -> Polygon? {
  if a.plane.normal.dot(b.plane.normal) < 0.999999999 ||
    (a.plane.w - b.plane.w).abs() > 0.000001 {
    return None
  }
  let points : Array[Vec] = []
  for k in 0..<a.points.length() {
    points.push(a.points[(i + 1 + k) % a.points.length()])
  }
  for k in 2..<b.points.length() {
    points.push(b.points[(j + k) % b.points.length()])
  }
  let unique : Map[(Int64, Int64, Int64), Bool] = Map([])
  for p in points {
    let key = (
      (p.x * 1000000).round().to_int64(),
      (p.y * 1000000).round().to_int64(),
      (p.z * 1000000).round().to_int64(),
    )
    if unique.contains(key) {
      return None
    }
    unique[key] = true
  }
  let cleaned : Array[Vec] = []
  for k in 0..<points.length() {
    let before = points[(k + points.length() - 1) % points.length()]
    let here = points[k]
    let after = points[(k + 1) % points.length()]
    let turn = here.sub(before).cross(after.sub(here)).dot(a.plane.normal)
    if turn < -0.00000001 {
      return None
    }
    if turn.abs() < 0.0000000001 {
      if here.sub(before).dot(after.sub(here)) < 0 {
        return None
      }
    } else {
      cleaned.push(here)
    }
  }
  if cleaned.length() < 3 {
    return None
  }
  let candidate = polygon(cleaned)
  if candidate is Some(p) && p.plane.normal.dot(a.plane.normal) < 0.999999999 {
    return None
  }
  candidate.map(p => { ..p, plane: a.plane, })
}

///|
pub fn Solid::simplify(s : Solid) -> Solid {
  let coords : Map[(Int64, Int64, Int64), Int32] = Map([])
  fn id(p : Vec) -> Int32 {
    let key = (
      (p.x * 1000000).round().to_int64(),
      (p.y * 1000000).round().to_int64(),
      (p.z * 1000000).round().to_int64(),
    )
    if coords.get(key) is Some(i) {
      return i
    }
    let n = coords.length()
    coords[key] = n
    n
  }
  let edges : Map[(Int32, Int32), (Int32, Int32)] = Map([])
  let polys : Array[Polygon?] = []
  for poly in s.faces {
    let mut current = poly
    let mut again = true
    while again {
      again = false
      for i in 0..<current.points.length() {
        let a = id(current.points[i])
        let b = id(current.points[(i + 1) % current.points.length()])
        if edges.get((b, a)) is Some((other, j)) {
          if polys[other] is Some(q) {
            if merged(current, q, i, j) is Some(result) {
              for k in 0..<q.points.length() {
                let key = (
                  id(q.points[k]),
                  id(q.points[(k + 1) % q.points.length()]),
                )
                if edges.get(key) is Some((owner, _)) && owner == other {
                  let _ = edges.remove(key)
                }
              }
              polys[other] = None
              current = result
              again = true
              break
            }
          }
        }
      }
    }
    let owner = polys.length()
    polys.push(Some(current))
    for i in 0..<current.points.length() {
      edges[(
        id(current.points[i]),
        id(current.points[(i + 1) % current.points.length()]),
      )] = (owner, i)
    }
  }
  { faces: polys.filter_map(p => p), }
}
