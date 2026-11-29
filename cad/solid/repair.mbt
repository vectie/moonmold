///|
/// Close only isolated boundary loops smaller than one micrometre. Larger
/// openings and branched/nonmanifold boundaries are preserved for rejection.
pub fn Mesh::seal_numerical_gaps(mesh : Mesh) -> (Mesh, Int32, Double) {
  let mesh = mesh.deduplicate()
  let edges : Map[(Int32, Int32), (Int32, Int32, Int32)] = Map([])
  for (a, b, c) in mesh.triangles {
    for (i, j) in [(a, b), (b, c), (c, a)] {
      let key = if i < j { (i, j) } else { (j, i) }
      let (n, _, _) = edges.get(key).unwrap_or((0, i, j))
      edges[key] = (n + 1, i, j)
    }
  }
  let next : Map[Int32, Array[Int32]] = Map([])
  for _, (n, i, j) in edges {
    if n == 1 {
      if next.get(i) is Some(list) {
        list.push(j)
      } else {
        next[i] = [j]
      }
    }
  }
  let visited : Map[Int32, Bool] = Map([])
  let triangles = mesh.triangles.copy()
  let mut repaired = 0
  let mut maximum_span = 0.0
  for start, _ in next {
    if visited.contains(start) {
      continue
    }
    let path : Array[Int32] = []
    let mut here = start
    let mut closed = false
    for _ in 0..<64 {
      if visited.contains(here) {
        closed = here == start
        break
      }
      visited[here] = true
      path.push(here)
      guard next.get(here) is Some([j]) else { break }
      here = j
    }
    if !closed || path.length() < 3 {
      continue
    }
    let mut span = 0.0
    for i in path {
      for j in path {
        span = maximum(span, mesh.vertices[i].sub(mesh.vertices[j]).length())
      }
    }
    if span > 0.001 {
      continue
    }
    for i in 1..<(path.length() - 1) {
      triangles.push((path[0], path[i + 1], path[i]))
    }
    repaired += 1
    maximum_span = maximum(maximum_span, span)
  }
  ({ ..mesh, triangles, }.deduplicate(), repaired, maximum_span)
}

///|
pub fn Mesh::deduplicate(mesh : Mesh) -> Mesh {
  let faces : Map[(Int32, Int32, Int32), Int32] = Map([])
  for (a, b, c) in mesh.triangles {
    if a == b || b == c || c == a {
      continue
    }
    let (a, b, c) = if a < b && a < c {
      (a, b, c)
    } else if b < c {
      (b, c, a)
    } else {
      (c, a, b)
    }
    let (key, sign) = if b < c { ((a, b, c), 1) } else { ((a, c, b), -1) }
    faces[key] = faces.get(key).unwrap_or(0) + sign
  }
  let triangles : Array[(Int32, Int32, Int32)] = []
  for (a, b, c), count in faces {
    if count > 0 {
      triangles.push((a, b, c))
    } else if count < 0 {
      triangles.push((a, c, b))
    }
  }
  { ..mesh, triangles, }
}
