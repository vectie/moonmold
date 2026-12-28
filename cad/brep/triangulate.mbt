///|
fn turn(a : Vec, b : Vec, c : Vec, n : Vec) -> Double {
  b.sub(a).cross(c.sub(a)).dot(n)
}

///|
fn bridge(
  vertices : Array[Vec],
  rings : Array[Array[Int32]],
  normal : Vec,
) -> Array[Int32] raise {
  let outer = rings[0].copy()
  let x = vertices[outer[1]].sub(vertices[outer[0]]).unit()
  let y = normal.cross(x)
  fn crosses(a : Vec, b : Vec, c : Vec, d : Vec) -> Bool {
    let s = turn(a, b, c, normal)
    let t = turn(a, b, d, normal)
    let u = turn(c, d, a, normal)
    let v = turn(c, d, b, normal)
    (s * t <= 0 && u * v <= 0) &&
    (
      s.abs() + t.abs() > 1.0e-13 ||
      c.sub(a).dot(c.sub(b)) <= 0 ||
      d.sub(a).dot(d.sub(b)) <= 0
    )
  }
  fn visible(i : Int32, j : Int32) -> Bool {
    let a = vertices[i]
    let b = vertices[j]
    let m = a.add(b).scale(0.5)
    let mut odd = false
    for loop_index, ring in rings {
      let wire = if loop_index == 0 { outer } else { ring }
      for h, k in wire {
        let l = wire[(h + 1) % wire.length()]
        let p = vertices[k]
        let q = vertices[l]
        if i != k && i != l && j != k && j != l && crosses(a, b, p, q) {
          return false
        }
      }
      for h, k in ring {
        let p = vertices[k].sub(m)
        let q = vertices[ring[(h + 1) % ring.length()]].sub(m)
        let u = p.dot(y)
        let v = q.dot(y)
        if (u > 0) != (v > 0) && (p.dot(x) * v - q.dot(x) * u) / (v - u) > 0 {
          odd = !odd
        }
      }
    }
    odd
  }
  // A previous bridge visits its endpoints twice. Test the sector of
  // this particular visit, or another hole may be spliced into the
  // wrong side of the slit even though its midpoint is in material.
  fn sector(ring : Array[Int32], i : Int32, other : Int32) -> Bool {
    let n = ring.length()
    let p = vertices[ring[(i + n - 1) % n]]
    let q = vertices[ring[i]]
    let r = vertices[ring[(i + 1) % n]]
    let d = vertices[other]
    let left = turn(p, q, d, normal) > 1.0e-12
    let right = turn(q, r, d, normal) > 1.0e-12
    if turn(p, q, r, normal) >= 0 {
      left && right
    } else {
      left || right
    }
  }
  for k in 1..<rings.length() {
    let hole = rings[k]
    let mut a = -1
    let mut b = -1
    let mut best = 1.0e40
    for i, m in outer {
      for j, n in hole {
        let d = vertices[m].sub(vertices[n]).length()
        if d < best &&
          sector(outer, i, n) &&
          sector(hole, j, m) &&
          visible(m, n) {
          best = d
          a = i
          b = j
        }
      }
    }
    guard a >= 0 else { fail("No interior bridge to a trimmed hole") }
    let start = outer[a]
    for j in 0..<=hole.length() {
      outer.insert(a + 1 + j, hole[(b + j) % hole.length()])
    }
    outer.insert(a + 2 + hole.length(), start)
  }
  outer
}

///|
// Constrained ears preserve every existing edge split. Planar decomposition
// uses exactly the input vertices and introduces no curved approximation.
fn triangles(
  vertices : Array[Vec],
  rings : Array[Array[Int32]],
  normal : Vec,
) -> Array[(Int32, Int32, Int32)] raise {
  let boundary = bridge(vertices, rings, normal)
  let output = []
  let mut i = 0
  let mut rejected = 0
  let mut tol = 1.0e-12
  let mut min_width = 1.0e-10
  let mut prefer_width = true
  while boundary.length() >= 3 {
    let n = boundary.length()
    if rejected >= n {
      // A genuinely thin feature may have no wider choice.
      if prefer_width {
        prefer_width = false
        rejected = 0
        continue
      }
      // A short curved trim can leave only a tiny fan in UV.
      // A turn is twice an area. Apply the same relative test in
      // the remaining polygon's own units on both axes.
      let p = vertices[boundary[0]]
      let mut span = 0.0
      for j in boundary {
        span = span.max(vertices[j].sub(p).length())
      }
      let scaled = 1.0e-12 * span * span
      guard span > 0 && scaled < tol else {
        fail("Trimmed face cannot be triangulated")
      }
      tol = scaled
      // The distance to the remaining material has units of length.
      // At a cusp scale it with the same span as the area test above.
      min_width = 1.0e-10 * span
      rejected = 0
    }
    i = i % n
    let x = boundary[(i + n - 1) % n]
    let y = boundary[i]
    let z = boundary[(i + 1) % n]
    let a = vertices[x]
    let b = vertices[y]
    let c = vertices[z]
    // Pulling back a STEP edge can leave a near-straight chain.
    // Keep a vertex on the material side of the proposed diagonal.
    // Do not remove the final corner across a nearly straight run
    // of fitted points. First try ears leaving material at least a
    // millionth of the diagonal away. Keep every boundary vertex.
    let length = c.sub(a).length()
    let margin = length *
      (if prefer_width { (1.0e-6 * length).max(min_width) } else { min_width })
    if turn(a, b, c, normal) > tol &&
      (
        n == 3 ||
        boundary.any(j => j != y && turn(a, c, vertices[j], normal) > margin)
      ) &&
      !boundary.any(j => {
        if j == x || j == y || j == z {
          return false
        }
        let p = vertices[j]
        turn(a, b, p, normal) >= -tol &&
        turn(b, c, p, normal) >= -tol &&
        turn(c, a, p, normal) >= -tol
      }) {
      output.push((x, y, z))
      ignore(boundary.remove(i))
      tol = 1.0e-12
      min_width = 1.0e-10
      prefer_width = true
      rejected = 0
    } else {
      rejected += 1
      i += 1
    }
  }
  output
}

///|
fn Curve::divisions(c : Curve, density : Int32) -> Int32 {
  match c {
    Line(_, _) => 1
    Arc(_, _, _, a) =>
      (a * density.to_double() / (2 * @math.PI) - 1.0e-9).ceil().to_int().max(2)
    Bezier(_, _, _, _) => density.max(12)
    Trace(_) => density.max(12)
    Rational(net, _, _) => density.max(net.poles.length() * 2).max(12)
  }
}

///|
/// Sample each edge once. Both adjacent faces consume the same indices.
pub fn Body::mesh(b : Body, density~ : Int32 = 48) -> @solid.Mesh raise {
  b.display(density~).mesh
}

///|
/// Ephemeral correspondence for one tessellation. An edge path indexes
/// mesh vertices. Face i owns triangles in [starts[i], starts[i+1]).
pub struct Display {
  mesh : @solid.Mesh
  paths : Array[Array[Int32]]
  starts : Array[Int32]
}

///|
pub fn Body::display(b : Body, density~ : Int32 = 48) -> Display raise {
  guard density >= 3 && density <= 512 else {
    fail("Invalid display resolution")
  }
  b.sample_faces(density, Map([]), 0)
}

///|
fn Body::sample_faces(
  b : Body,
  density : Int32,
  adjusted : Map[Int32, Array[Double]],
  round : Int32,
) -> Display raise {
  let vertices = b.vertices.copy()
  let counts = b.edges.map(e => {
    if e.faces.any(i => b.faces[i].surface is Spline(_)) {
      density.max(12)
    } else {
      e.curve.divisions(density)
    }
  })
  // Long, multi-span rails need more samples than a short transverse
  // rim. Propagate each direction independently over shared edges.
  let pairs = []
  let tensor = b.faces.map(face => {
    guard face.surface is Spline(s) && complete_tensor(s, b.patch(face)) else {
      return false
    }
    let loop_ = face.loops[0]
    let wire = if face.positive {
      loop_
    } else {
      loop_.rev().map(u => { ..u, forward: !u.forward, })
    }
    guard wire.search_by(u => near(b.trim(u).at(0), s.net[0][0].point))
      is Some(k) else {
      fail("Missing spline corner")
    }
    for i, basis in [s.u, s.v] {
      let a = wire[(k + i) % 4].edge
      let c = wire[(k + i + 2) % 4].edge
      let n = (basis.breaks().length() - 1).min(512)
      counts[a] = counts[a].max(n)
      pairs.push((a, c))
    }
    true
  })
  let mut changed = true
  while changed {
    changed = false
    for (a, c) in pairs {
      if counts[a] != counts[c] {
        counts[a] = counts[a].max(counts[c])
        counts[c] = counts[a]
        changed = true
      }
    }
  }
  let extra = b.cusp_stations(counts)
  for i, ts in adjusted {
    extra[i].append(ts)
  }
  let samples = b.edges.mapi((i, e) => {
    let n = counts[i]
    let row = [e.start]
    let ts = extra[i]
    if ts.is_empty() {
      for j in 1..<n {
        row.push(vertices.length())
        vertices.push(e.curve.at(j.to_double() / n.to_double()))
      }
      row.push(e.end)
      return row
    }
    for j in 1..<n {
      ts.push(j.to_double() / n.to_double())
    }
    ts.sort()
    for t in ts {
      let p = e.curve.at(t)
      if near(p, vertices[row[row.length() - 1]]) || near(p, vertices[e.end]) {
        continue
      }
      row.push(vertices.length())
      vertices.push(p)
    }
    row.push(e.end)
    row
  })
  fn path(u : Use) -> Array[Int32] {
    if u.forward {
      samples[u.edge]
    } else {
      samples[u.edge].rev()
    }
  }
  let faces = []
  let starts = []
  for i, face in b.faces {
    starts.push(faces.length())
    if face.surface is Spline(net) && tensor[i] {
      let paths = face.loops[0].map(path)
      faces.append(spline_grid(net, paths, face.positive, vertices))
      continue
    }
    let loops = face.loops.map(wire => {
      let ring = []
      for u in wire {
        let points = path(u)
        for j in 0..<(points.length() - 1) {
          ring.push(points[j])
        }
      }
      ring
    })
    if !b.structured(face) {
      let domain = b.patch(face).domain()
      faces.append(domain.tessellate(vertices, loops, density)) catch {
        err => {
          guard face.surface is Spline(_) &&
            round < 16 &&
            b.uncross_chords(face, domain, samples, vertices, adjusted) else {
            raise err
          }
          return b.sample_faces(density, adjusted, round + 1)
        }
      }
      continue
    }
    match face.surface {
      Plane(_, n) =>
        faces.append(
          triangles(
            vertices,
            loops,
            if face.positive {
              n
            } else {
              n.scale(-1)
            },
          ),
        )
      _ => {
        if face.loops is [[a, b]] && face.surface is Cylinder(_, _) {
          let low = path(a)
          let high = path(b).rev()
          guard low.length() == high.length() else {
            fail("Unequal intersection arc divisions")
          }
          for j in 1..<low.length() {
            if low[j] != high[j] {
              faces.push((low[j - 1], low[j], high[j]))
            }
            if low[j - 1] != high[j - 1] {
              faces.push((low[j - 1], high[j], high[j - 1]))
            }
          }
          continue
        }
        guard face.loops is [wire] && (wire.length() == 3 || wire.length() == 4) else {
          fail("Unsupported surface mesh trim")
        }
        let lo = path(wire[0])
        let right = path(wire[1])
        let left = path(wire[wire.length() - 1]).rev()
        let hi = if wire.length() == 4 {
          path(wire[2]).rev()
        } else {
          Array::make(lo.length(), left[left.length() - 1])
        }
        guard lo.length() == hi.length() && left.length() == right.length() else {
          fail("Mismatched surface rails")
        }
        let mut prev = lo
        for j in 1..<left.length() {
          let row = if j == left.length() - 1 {
            hi
          } else {
            guard b.trim(wire[0]) is Arc(o, x, y, angle) else {
              fail("Missing parallel")
            }
            let result = [left[j]]
            for i in 1..<(lo.length() - 1) {
              result.push(vertices.length())
              vertices.push(
                spin(
                  vertices[left[j]],
                  o,
                  x.cross(y).unit(),
                  angle * i.to_double() / (lo.length() - 1).to_double(),
                ),
              )
            }
            result.push(right[j])
            result
          }
          for i in 1..<lo.length() {
            faces.push((prev[i - 1], prev[i], row[i]))
            if row[i] != row[i - 1] {
              faces.push((prev[i - 1], row[i], row[i - 1]))
            }
          }
          prev = row
        }
      }
    }
  }
  let result : @solid.Mesh = { vertices, triangles: faces, }
  let t = result.topology()
  guard t.boundary_edges == 0 &&
    t.nonmanifold_edges == 0 &&
    t.orientation_errors == 0 else {
    fail("Nonmanifold derived mesh " + Json(t).stringify())
  }
  starts.push(faces.length())
  { mesh: result, paths: samples, starts, }
}

///|
// A coarse chord can cross a nearby hole even though the trims are
// disjoint. Only retry on an actual crossing. Insert the station on
// the shared edge so the neighbouring patch gets the same vertex.
fn Body::uncross_chords(
  b : Body,
  face : Face,
  domain : Domain,
  samples : Array[Array[Int32]],
  vertices : Array[Vec],
  adjusted : Map[Int32, Array[Double]],
) -> Bool {
  let rows = []
  for loop_ in face.loops {
    for u in loop_ {
      let ids = samples[u.edge]
      let uv = ids.map(i => domain.uv(vertices[i]))
      rows.push((u.edge, uv))
    }
  }
  let normal = v(0, 0, 1)
  let mut changed = false
  for i, (left, x) in rows {
    for j in 0..<i {
      let (right, y) = rows[j]
      for k in 1..<x.length() {
        let a = x[k - 1]
        let c = x[k]
        for l in 1..<y.length() {
          let p = y[l - 1]
          let q = y[l]
          if turn(a, c, p, normal) * turn(a, c, q, normal) < 0 &&
            turn(p, q, a, normal) * turn(p, q, c, normal) < 0 {
            let (edge, r) = if b.edges[left].curve is Trace(_) &&
              (
                !(b.edges[right].curve is Trace(_)) ||
                a.sub(c).length() >= p.sub(q).length()
              ) {
              (left, k)
            } else {
              (right, l)
            }
            let curve = b.edges[edge].curve
            let ids = samples[edge]
            if curve is Trace(_) &&
              curve.parameter(vertices[ids[r - 1]]) is Some(lo) &&
              curve.parameter(vertices[ids[r]]) is Some(hi) {
              let t = (lo + hi) / 2
              let ts = adjusted.get(edge).unwrap_or([])
              if !ts.contains(t) {
                ts.push(t)
                adjusted[edge] = ts
                changed = true
              }
            }
          }
        }
      }
    }
  }
  changed
}

///|
// Two traces leaving a cusp have the same tangent. Independent first
// chords can cross even though the curves do not. Give their samples
// matching distances along the tangent before either face uses them.
fn Body::cusp_stations(b : Body, counts : Array[Int32]) -> Array[Array[Double]] {
  let extra = Array::makei(b.edges.length(), _ => [])
  for face in b.faces {
    for wire in face.loops {
      for i, next in wire {
        let prev = wire[(i + wire.length() - 1) % wire.length()]
        guard b.edges[prev.edge].curve is Trace(_) &&
          b.edges[next.edge].curve is Trace(_) else {
          continue
        }
        fn away(edge : Edge, forward : Bool) -> Vec {
          if forward {
            edge.curve.derivative(0).unit()
          } else {
            edge.curve.derivative(1).unit().scale(-1)
          }
        }
        let d = away(b.edges[prev.edge], !prev.forward)
        guard d.dot(away(b.edges[next.edge], next.forward)) > 1 - 1.0e-6 else {
          continue
        }
        let a = b.trim({ ..prev, forward: !prev.forward, })
        let c = b.trim(next)
        fn limit(curve : Curve) -> Double {
          let mut end = 0.0
          for t in curve.extrema(d) {
            if t > 0 && curve.derivative((end + t) / 2).dot(d) <= 0 {
              break
            }
            end = t
          }
          end
        }
        let end_a = limit(a)
        let end_c = limit(c)
        fn match_samples(
          source : Curve,
          n : Int32,
          stop : Double,
          target : Curve,
          end : Double,
          edge : Int32,
          forward : Bool,
        ) {
          let high = target.at(end).dot(d)
          for j in 1..<n {
            let t = j.to_double() / n.to_double()
            if t >= stop {
              break
            }
            let h = source.at(t).dot(d)
            if h >= high {
              break
            }
            let u = target.root(0, end, d, h)
            extra[edge].push(if forward { u } else { 1 - u })
          }
        }
        match_samples(
          a,
          counts[prev.edge],
          end_a,
          c,
          end_c,
          next.edge,
          next.forward,
        )
        match_samples(
          c,
          counts[next.edge],
          end_c,
          a,
          end_a,
          prev.edge,
          !prev.forward,
        )
      }
    }
  }
  extra
}
