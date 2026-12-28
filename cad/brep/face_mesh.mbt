///|
// The structured mesher is valid only for corresponding rails and
// meridians. A Boolean patch with the same edge count can have entirely
// different adjacency in parameter space.
fn Body::structured(b : Body, face : Face) -> Bool {
  guard face.loops is [w] else { return false }
  let edges = w.map(u => b.trim(u))
  match face.surface {
    Plane(_, _) => true
    Spline(_) => false
    Extrusion(_, _) =>
      edges is [Bezier(_, _, _, _), Line(_, _), Bezier(_, _, _, _), Line(_, _)]
    Cylinder(_, _) | Cone(_, _, _) =>
      match edges {
        [Arc(_, _, _, a), Line(_, _), Arc(_, _, _, b), Line(_, _)]
        | [Arc(_, _, _, a), Arc(_, _, _, b)] => (a - b).abs() < 1.0e-10
        [Arc(_, _, _, _), Line(_, _), Line(_, _)] => true
        _ => false
      }
    Sphere(f, _) | Torus(f, _, _) => {
      guard edges is [Arc(_, x, y, _), Arc(_, u, v, _), ..] &&
        x.cross(y).unit().cross(f.z).length() < EPS &&
        u.cross(v).unit().dot(f.z).abs() < EPS else {
        return false
      }
      guard edges is [.., Arc(_, a, b, _)] &&
        a.cross(b).unit().dot(f.z).abs() < EPS else {
        return false
      }
      match edges {
        [_, _, _] => true
        [_, _, Arc(_, m, n, _), _] =>
          m.cross(n).unit().cross(f.z).length() < EPS
        _ => false
      }
    }
  }
}

///|
// A diagonal left by clipping an ear can span an entire half-cylinder.
// Prefer shorter convex diagonals before lifting triangles. Never move
// an edge of the original constraint graph.
fn shorten(uv : Array[Vec], tris : Array[(Int32, Int32, Int32)]) -> Unit {
  for _ in 0..<tris.length() {
    let adj : Map[(Int32, Int32), (Int32, Int32)] = Map([])
    let changed : Map[Int32, Bool] = Map([])
    for i, t in tris {
      let (a, b, c) = t
      for (x, y, z) in [(a, b, c), (b, c, a), (c, a, b)] {
        if adj.get((y, x)) is Some((j, q)) && !changed.contains(j) {
          let u = uv[z]
          let v = uv[q]
          if u.sub(v).length() + EPS < uv[x].sub(uv[y]).length() &&
            v.sub(u).cross(uv[y].sub(u)).z > 1.0e-12 &&
            u.sub(v).cross(uv[x].sub(v)).z > 1.0e-12 {
            tris[i] = (z, q, y)
            tris[j] = (q, z, x)
            changed[i] = true
            changed[j] = true
            break
          }
        }
        adj[(x, y)] = (i, z)
      }
    }
    if changed.is_empty() {
      break
    }
  }
}

///|
fn Domain::tessellate(
  d : Domain,
  points : Array[Vec],
  loops : Array[Array[Int32]],
  density : Int32,
) -> Array[(Int32, Int32, Int32)] raise {
  let boundary : Map[(Int32, Int32), Bool] = Map([])
  let uv = []
  let index = []
  let rings = loops.map(w => {
    let row = w.map(j => {
      let i = uv.length()
      uv.push(d.uv(points[j]))
      index.push(j)
      i
    })
    for k, x in row {
      let y = row[(k + 1) % row.length()]
      boundary[(x.min(y), x.max(y))] = true
    }
    if d.patch.positive {
      row
    } else {
      row.rev()
    }
  })
  let tris = triangles(uv, rings, v(0, 0, 1))
  shorten(uv, tris)
  // Two distinct patches can have the same boundary vertices, even
  // when their interiors lie on different sides of a cylinder. An
  // interior chord needs a vertex owned by this patch.
  let original = uv.length()
  let radius = match d.patch.surface {
    Cylinder(_, r) | Sphere(_, r) | Torus(_, _, r) => r
    Cone(_, r, _) => r.max(1)
    _ => 1.0
  }
  let mut tolerance = radius *
    (1 - @math.cos(@math.PI / density.to_double().max(12)))
  // A chord through an inflection can meet the curve exactly at
  // its midpoint. A missed long chord then forces the other two
  // sides of a sliver to alternate indefinitely.
  fn deviation(a : Int32, b : Int32, mid : Vec) -> Double {
    let centre = mid.sub(points[index[a]].add(points[index[b]]).scale(0.5))
    let mut error = centre.length()
    if d.patch.surface is (Extrusion(_, _) | Spline(_)) {
      // Across an inflection the two residuals can have opposite
      // signs. A subchord interpolates between those residuals, so
      // measure their spread too, even if each is small on its own.
      let mut previous = centre
      for (x, y) in [(a, b), (b, a)] {
        let q = d.point(uv[x].scale(0.75).add(uv[y].scale(0.25)))
        let r = points[index[x]].scale(0.75).add(points[index[y]].scale(0.25))
        let delta = q.sub(r)
        error = error
          .max(delta.length())
          .max(delta.sub(centre).length())
          .max(delta.sub(previous).length())
        previous = delta
      }
    }
    error
  }
  // Refinement cannot reduce the sagitta of a shared boundary chord.
  // Trying to do so would bisect edges converging to it indefinitely.
  for (a, b), _ in boundary {
    let p = d.point(uv[a].add(uv[b]).scale(0.5))
    tolerance = tolerance.max(deviation(a, b, p) * 1.001)
  }
  let seams : Map[(Int32, Int32), Int32] = Map([])
  let out = []
  fn divide(i : Int32, j : Int32, k : Int32, depth : Int32) -> Unit raise {
    let mut best = -1.0
    let mut target = None
    for (a, b, c) in [(i, j, k), (j, k, i), (k, i, j)] {
      let key = (a.min(b), a.max(b))
      if boundary.contains(key) {
        continue
      }
      let m = uv[a].add(uv[b]).scale(0.5)
      let p = d.point(m)
      let span = uv[a].sub(uv[b]).length()
      let chord = a < original && b < original
      if span > best && (chord || deviation(a, b, p) > tolerance) {
        target = Some((a, b, c, key, m, p))
        best = span
      }
    }
    if target is Some((a, b, c, key, m, p)) {
      guard depth < 40 && points.length() < 500000 else {
        fail("Surface refinement limit on " + d.patch.sources.join("+"))
      }
      let mid = match seams.get(key) {
        Some(n) => n
        None => {
          let n = uv.length()
          seams[key] = n
          uv.push(m)
          index.push(points.length())
          points.push(p)
          n
        }
      }
      divide(a, mid, c, depth + 1)
      divide(mid, b, c, depth + 1)
    } else {
      out.push(
        if d.patch.positive {
          (index[i], index[j], index[k])
        } else {
          (index[j], index[i], index[k])
        },
      )
    }
  }
  for (a, b, c) in tris {
    divide(a, b, c, 0)
  }
  out
}
