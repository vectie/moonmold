///|
// Orthographic drawing coordinates are right-handed. Positive Z points
// toward the viewer. The display mesh supplies occlusion and silhouettes.
// Source dimensions always use the corresponding analytic body.
priv struct ViewLine {
  a : Vec
  b : Vec
  hidden : Bool
}

///|
priv struct Occluder {
  a : Vec
  b : Vec
  c : Vec
  normal : Vec
  low : Vec
  high : Vec
}

///|
priv enum OcclusionTree {
  Leaf(Array[Occluder])
  Branch(Vec, Vec, OcclusionTree, OcclusionTree)
}

///|
fn lower_corner(a : Vec, b : Vec) -> Vec {
  v(a.x.min(b.x), a.y.min(b.y), a.z.min(b.z))
}

///|
fn upper_corner(a : Vec, b : Vec) -> Vec {
  v(a.x.max(b.x), a.y.max(b.y), a.z.max(b.z))
}

///|
fn occlusion_tree(rows : Array[Occluder]) -> OcclusionTree {
  if rows.length() <= 10 {
    return Leaf(rows)
  }
  let mut lo = rows[0].low
  let mut hi = rows[0].high
  for r in rows {
    lo = lower_corner(lo, r.low)
    hi = upper_corner(hi, r.high)
  }
  let wide = hi.x - lo.x > hi.y - lo.y
  fn mid(r : Occluder) -> Double {
    if wide {
      r.low.x + r.high.x
    } else {
      r.low.y + r.high.y
    }
  }
  rows.sort_by((a, b) => mid(a).compare(mid(b)))
  let i = rows.length() / 2
  Branch(
    lo,
    hi,
    occlusion_tree(rows[:i].to_owned()),
    occlusion_tree(rows[i:].to_owned()),
  )
}

///|
// Intersect the segment parameter with the three projected half-planes
// and the strictly-behind half-space. A crossing can split a long edge
// even if both its endpoints are visible.
fn OcclusionTree::project(
  tree : OcclusionTree,
  a : Vec,
  b : Vec,
  lines : Array[ViewLine],
) -> Unit {
  let low = lower_corner(a, b)
  let high = upper_corner(a, b)
  if high.x - low.x < 1.0e-9 && high.y - low.y < 1.0e-9 {
    return
  }
  let delta = b.sub(a)
  let intervals : Array[(Double, Double)] = []
  fn behind(r : Occluder) {
    let mut lo = 0.0
    let mut hi = 1.0
    fn clip(u : Double, w : Double) {
      if u < 0 && w < 0 {
        hi = -1
      } else if u < 0 {
        lo = lo.max(u / (u - w))
      } else if w < 0 {
        hi = hi.min(u / (u - w))
      }
    }
    let cutoff = 1.0e-8 * r.normal.length()
    clip(r.normal.dot(r.a.sub(a)) - cutoff, r.normal.dot(r.a.sub(b)) - cutoff)
    if lo >= hi {
      return
    }
    fn side(p : Vec, q : Vec) {
      let d = q.sub(p)
      clip(d.cross(a.sub(p)).z, d.cross(b.sub(p)).z)
    }
    side(r.a, r.b)
    side(r.b, r.c)
    side(r.c, r.a)
    if hi - lo > 1.0e-10 {
      intervals.push((lo, hi))
    }
  }
  fn overlap(p : Vec, q : Vec) {
    low.x <= q.x &&
    high.x >= p.x &&
    low.y <= q.y &&
    high.y >= p.y &&
    low.z < q.z
  }
  fn visit(node : OcclusionTree) -> Unit {
    match node {
      Leaf(rows) =>
        for row in rows {
          if overlap(row.low, row.high) {
            behind(row)
          }
        }
      Branch(p, q, x, y) =>
        if overlap(p, q) {
          visit(x)
          visit(y)
        }
    }
  }
  visit(tree)
  intervals.sort_by((i, j) => i.0.compare(j.0))
  fn emit(x : Double, y : Double, hidden : Bool) {
    if y - x > 1.0e-9 {
      lines.push({ a: a.add(delta.scale(x)), b: a.add(delta.scale(y)), hidden, })
    }
  }
  let mut start = 0.0
  let mut end = 0.0
  for (u, w) in intervals {
    if u > end + 1.0e-9 {
      emit(start, end, true)
      emit(end, u, false)
      start = u
    }
    end = end.max(w)
  }
  emit(start, end, true)
  emit(end, 1, false)
}

///|
fn visible_lines(
  displays : Array[@brep.Display],
  project : (Vec) -> Vec,
) -> Array[ViewLine] {
  let rows = []
  let edges = []
  for display in displays {
    let points = display.mesh.vertices.map(project)
    let candidates = Map([])
    fn key(i : Int32, j : Int32) {
      (i.min(j), i.max(j))
    }
    for path in display.paths {
      for i in 1..<path.length() {
        candidates[key(path[i - 1], path[i])] = true
      }
    }
    let front = Map([])
    for (i, j, k) in display.mesh.triangles {
      let a = points[i]
      let b = points[j]
      let c = points[k]
      let n = b.sub(a).cross(c.sub(a))
      let facing = n.z > 1.0e-10 * n.length()
      for e in [key(i, j), key(j, k), key(k, i)] {
        if front.get(e) is Some(other) && facing != other {
          candidates[e] = true
        }
        front[e] = facing
      }
      if facing {
        rows.push(Occluder::{
          a,
          b,
          c,
          normal: n,
          low: lower_corner(a, lower_corner(b, c)),
          high: upper_corner(a, upper_corner(b, c)),
        })
      }
    }
    for (i, j), _ in candidates {
      edges.push((points[i], points[j]))
    }
  }
  let tree = occlusion_tree(rows)
  let lines = []
  for (a, b) in edges {
    tree.project(a, b, lines)
  }
  lines
}
