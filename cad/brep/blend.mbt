///|
// A rail lies on a supporting face, parallel to the selected edge.
// The two trimmed rails bound one cylindrical or planar blend.
priv struct Blend {
  name : String
  dir : Vec
  first : Vec
  second : Vec
  inside : Double
  width : Double
  size : Double
}

///|
fn Body::plane_normal(b : Body, i : Int32) -> Vec raise {
  let face = b.faces[i]
  guard face.surface is Plane(_, n) else { fail("Choose edges between planes") }
  if face.positive {
    n
  } else {
    n.scale(-1)
  }
}

///|
fn Body::rail(
  b : Body,
  edge : Edge,
  radius : Double,
  round : Bool,
  name : String,
) -> Blend raise {
  guard edge.curve is Line(p, q) else {
    fail("Choose a straight edge or a round rim")
  }
  let dir = q.sub(p).unit()
  let first = b.plane_normal(edge.faces[0])
  let second = b.plane_normal(edge.faces[1])
  let dot = first.dot(second)
  let sine = first.cross(second).length()
  guard sine > EPS else { fail("Select a sharp edge") }
  let width = if round { radius * sine / (1 + dot) } else { radius }
  let inside = if first.cross(dir).dot(second) < 0 { 1.0 } else { -1.0 }
  { name, dir, first, second, inside, width, size: radius, }
}

///|
fn rail_join(p : Vec, a : Vec, x : Vec, b : Vec, y : Vec) -> Vec raise {
  let n = x.cross(y)
  guard n.length() > EPS else { fail("Interrupted edge chain") }
  p.add(a).add(x.scale(b.sub(a).cross(y).dot(n) / n.dot(n)))
}

///|
fn Edge::away(e : Edge, vertex : Int32) -> Vec {
  e.curve.derivative(0).unit().scale(if e.start == vertex { 1.0 } else { -1.0 })
}

///|
// Solve each face corner once. Intersections with an untreated edge
// must coincide on its two sides unless the end face needs a new trim.
fn Body::rail_points(
  b : Body,
  selected : Map[Int32, Blend],
  mixed : Map[Int32, Junction],
  profiles? : Map[Int32, RoundProfile],
) -> Map[(Int32, Int32, Int32), Vec] raise {
  let ends = Map([])
  for i, face in b.faces {
    for wire in face.loops {
      for j, u in wire {
        let w = wire[(j + 1) % wire.length()]
        if !selected.contains(u.edge) && !selected.contains(w.edge) {
          continue
        }
        let a = b.edges[u.edge]
        let c = b.edges[w.edge]
        guard a.curve is Line(_, _) && c.curve is Line(_, _) else {
          fail("Interrupted edge chain")
        }
        let vtx = if u.forward { a.end } else { a.start }
        let n = b.plane_normal(i)
        let x = a.away(vtx).scale(-1)
        let y = c.away(vtx)
        fn offset(k : Int32, d : Vec) -> Vec {
          if profiles is Some(rows) && rows.get(k) is Some(row) {
            return n
              .cross(d)
              .scale(if b.edges[k].start == vtx { row.start } else { row.end })
          }
          n.cross(d).scale(selected.get(k).map(r => r.width).unwrap_or(0))
        }
        let p = rail_join(
          b.vertices[vtx],
          offset(u.edge, x),
          x,
          offset(w.edge, y),
          y,
        )
        for e in [u.edge, w.edge] {
          let f = if selected.contains(e) { i } else { -1 }
          let k = (e, f, vtx)
          if mixed.get(vtx) is Some(m) && (f == -1 || f != m.shared) {
            ends[k] = if e == m.small { m.tip } else { m.end_point }
            continue
          }
          if ends.get(k) is Some(old) && !near(p, old) {
            fail("Incompatible edge setbacks")
          }
          ends[k] = p
        }
      }
    }
  }
  ends
}

///|
fn Blend::cap(
  r : Blend,
  a : Vec,
  b : Vec,
  size : Double,
  normal : Vec,
  round : Bool,
) -> Curve raise {
  if !round {
    return Line(a, b)
  }
  let u = r.first.scale(r.inside * size)
  let x = r.first.dot(r.second)
  let y = r.second.sub(r.first.scale(x)).unit().scale(size * r.inside)
  let arc = Curve::Arc(a.sub(u), u, y, @math.acos(x))
  let cut = project_rim(arc, r.dir, a, normal)
  guard near(cut.at(1), b) else { fail("Incompatible edge setbacks") }
  cut
}

///|
fn Body::blend_lines(
  b : Body,
  indices : Array[Int32],
  tag : String,
  size : Double,
  round : Bool,
  names? : Array[String],
  sizes? : Array[Double],
  profiles? : Map[Int32, RoundProfile],
) -> Body raise {
  let selected = Map([])
  let incident = Array::makei(b.vertices.length(), _ => [])
  for i, e in b.edges {
    incident[e.start].push(i)
    incident[e.end].push(i)
  }
  for i, k in indices {
    let name = if names is Some(keys) {
      keys[i]
    } else {
      tag + "/edge/" + i.to_string()
    }
    selected[k] = b.rail(
      b.edges[k],
      if sizes is Some(values) {
        values[i]
      } else {
        size
      },
      round,
      name,
    )
  }
  let mixed = Map([])
  for vertex, row in incident {
    let chosen = row.filter(k => selected.contains(k))
    guard profiles is None &&
      chosen is [a, ..] &&
      chosen.any(k => selected[k].size != selected[a].size) else {
      continue
    }
    guard round && row.length() == 3 && chosen is [x, y] else {
      fail("Incompatible corner radii")
    }
    let (small, large) = if selected[x].size < selected[y].size {
      (x, y)
    } else {
      (y, x)
    }
    mixed[vertex] = b.junction(vertex, small, large, selected)
  }
  let ends = b.rail_points(selected, mixed, profiles?)
  fn line(k : Int32, face : Int32) -> Curve raise {
    let e = b.edges[k]
    let i = if selected.contains(k) { face } else { -1 }
    let p = ends.get((k, i, e.start))
    let q = ends.get((k, i, e.end))
    if p is None && q is None {
      return e.curve
    }
    guard e.curve is Line(a, c) else { fail("Interrupted edge chain") }
    let x = p.unwrap_or(a)
    let y = q.unwrap_or(c)
    guard y.sub(x).dot(c.sub(a).unit()) > EPS else {
      fail("Reduce the edge size")
    }
    if i >= 0 && profiles is Some(rows) {
      return spline_edge(rows[k].rail(e.curve, x, y))
    }
    Line(x, y)
  }
  let additions = []
  let corners : Map[Int32, Array[Curve]] = Map([])
  let caps = Map([])
  for k in indices {
    let r = selected[k]
    let size = r.size
    let e = b.edges[k]
    let i = e.faces[0]
    let j = e.faces[1]
    let first = line(k, i)
    let second = line(k, j)
    let seams = []
    for vertex in [e.start, e.end] {
      guard incident[vertex].length() == 3 else {
        fail("Interrupted edge chain")
      }
      let others = incident[vertex].filter(t => t != k && selected.contains(t))
      let axis = match others {
        [] => {
          let faces = incident[vertex].map(t => b.edges[t].faces).flatten()
          guard faces.search_by(t => t != i && t != j) is Some(index) else {
            fail("Interrupted edge chain")
          }
          b.plane_normal(faces[index])
        }
        [other] => e.away(vertex).sub(b.edges[other].away(vertex)).unit()
        _ => r.dir
      }
      let start = vertex == e.start
      if mixed.get(vertex) is Some(m) {
        let curves = if k == m.small { [m.trace] } else { [m.trace, m.arc] }
        let path = if (i == m.shared) == start {
          curves
        } else {
          curves.rev().map(c => c.reverse())
        }
        seams.push(path)
        if k != m.small {
          caps[vertex] = path.filter(c => c is Arc(_, _, _, _))[0].reverse()
        }
        continue
      }
      let rim = r.cap(
        ends[(k, i, vertex)],
        ends[(k, j, vertex)],
        if !start && profiles is Some(rows) {
          rows[k].end
        } else {
          size
        },
        axis,
        round,
      )
      let curve = if start { rim } else { rim.reverse() }
      seams.push([curve])
      if others.is_empty() {
        caps[vertex] = curve.reverse()
      } else if others.length() == 2 {
        let loop_curves = corners.get(vertex).unwrap_or([])
        loop_curves.push(curve.reverse())
        corners[vertex] = loop_curves
      }
    }
    let p = first.at(0)
    let surface = if profiles is Some(rows) && !rows[k].constant {
      rows[k].strip(seams[0][0], seams[1][0], e.curve)
    } else if round {
      Cylinder(
        axis(p.sub(r.first.scale(size * r.inside)), r.first, r.dir),
        size,
      )
    } else {
      Plane(p, r.first.add(r.second).unit())
    }
    additions.push(Patch::{
      sources: [r.name],
      surface,
      positive: !round || r.inside > 0,
      loops: [[first.reverse()] + seams[0] + [second] + seams[1]],
    })
  }
  for vertex, edges in corners {
    let ordered = [edges[0]]
    for _ in 0..<2 {
      let last = ordered.last().unwrap().at(1)
      guard edges.search_by(c => near(c.at(0), last)) is Some(i) else {
        fail("Incompatible corner")
      }
      ordered.push(edges[i])
    }
    let a = ordered[0].at(0)
    let n = ordered[1].at(0).sub(a).cross(ordered[2].at(0).sub(a)).unit()
    let sign = selected[incident[vertex][0]].inside
    let surface = if round {
      guard ordered[0] is Arc(o, _, _, _) &&
        ordered.all(c => c is Arc(p, _, _, _) && near(o, p)) &&
        incident[vertex].all(k => selected[k].inside == sign) else {
        fail("Incompatible corner")
      }
      // Keep both poles and the longitude seam outside the spherical
      // triangle. Otherwise STEP readers can split it at an interior pole
      // and introduce a fitted seam that no longer lies on the sphere.
      let pole = ordered[1].at(0).sub(a).unit()
      let seam = if n.dot(a.sub(o)) > 0 { n.scale(-1) } else { n }
      Sphere(
        axis(o, seam, pole),
        if profiles is Some(_) {
          a.sub(o).length()
        } else {
          selected[incident[vertex][0]].size
        },
      )
    } else {
      Plane(a, n)
    }
    let owners = incident[vertex].map(i => selected[i].name)
    owners.sort()
    additions.push({
      surface,
      positive: !round || sign > 0,
      sources: [owners.join("+") + "/corner"],
      loops: [ordered],
    })
  }
  let out = []
  for i, face in b.faces {
    let loops = []
    for wire in face.loops {
      let curves = []
      for j, u in wire {
        let c = line(u.edge, i)
        curves.push(if u.forward { c } else { c.reverse() })
        let e = b.edges[u.edge]
        let vertex = if u.forward { e.end } else { e.start }
        if caps.get(vertex) is Some(cap) &&
          (if mixed.get(vertex) is Some(m) {
            i == m.side
          } else {
            !selected.contains(u.edge) &&
            !selected.contains(wire[(j + 1) % wire.length()].edge)
          }) {
          curves.push(cap)
        }
      }
      loops.push(curves)
    }
    out.push({ ..b.patch(face), loops, })
  }
  out.append(additions)
  if profiles is Some(_) {
    return stitch(out)
  }
  let reason = try checked_patches(out) catch {
    err => err
  } noraise {
    valid => return valid
  }
  // A rail entering an opening changes the cap's wire count.
  // Re-intersect the through wall with the finished stock.
  for k in indices {
    let r = selected[k]
    for i in b.edges[k].faces {
      for w in b.faces[i].loops[1:] {
        let rail = line(k, i)
        let f = normal_frame(rail.at(0), b.plane_normal(i)).inverse()
        let mut crosses = false
        for u in w {
          crossings(rail.placed(f), b.trim(u).placed(f), _ => crosses = true)
        }
        if crosses && r.inside > 0 {
          let (filled, tool) = b.through_tool(i, w)
          let mapped = indices.map(j => {
            let c = b.edges[j].curve
            guard filled.edges.search_by(e => {
                c.same(e.curve) || c.same(e.curve.reverse())
              })
              is Some(index) else {
              fail("Interrupted edge chain")
            }
            index
          })
          let stock = filled.blend_lines(
            mapped,
            tag,
            size,
            round,
            names?,
            sizes?,
          )
          let cut = spatial_boolean(stock, tool, Cut).body()
          cut.validate()
          return cut
        }
      }
    }
  }
  raise reason
}

///|
// Keep the sharp input and the named constraints for a later direct
// support change. Recompute the tangencies rather than stretching a blend.
priv struct EdgeSet {
  tag : String
  size : Double
  round : Bool
  refs : Array[Reference]
}

///|
fn Part::group_blends(base : Part, jobs : Array[EdgeSet]) -> Body? raise {
  let b = base.body()
  let names = []
  let sizes = []
  let indices = []
  for job in jobs {
    for i, key in job.refs {
      let idx = b.locate(key.occurrence, key) catch { _ => return None }
      guard b.edges[idx].curve is Line(_, _) && !indices.contains(idx) else {
        return None
      }
      indices.push(idx)
      sizes.push(job.size)
      names.push(job.tag + "/edge/" + i.to_string())
    }
  }
  Some(
    b.blend_lines(
      indices,
      jobs[0].tag,
      jobs[0].size,
      jobs[0].round,
      names~,
      sizes~,
    ),
  )
}
