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
  { name, dir, first, second, inside, width, }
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
    selected[k] = b.rail(b.edges[k], size, round, name)
  }
  let ends = b.rail_points(selected)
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
    Line(x, y)
  }
  let additions = []
  let corners : Map[Int32, Array[Curve]] = Map([])
  let caps = Map([])
  for k in indices {
    let r = selected[k]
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
      let rim = r.cap(
        ends[(k, i, vertex)],
        ends[(k, j, vertex)],
        size,
        axis,
        round,
      )
      let curve = if start { rim } else { rim.reverse() }
      seams.push(curve)
      if others.is_empty() {
        caps[vertex] = curve.reverse()
      } else if others.length() == 2 {
        let loop_curves = corners.get(vertex).unwrap_or([])
        loop_curves.push(curve.reverse())
        corners[vertex] = loop_curves
      }
    }
    let p = first.at(0)
    let surface = if round {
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
      loops: [[first.reverse(), seams[0], second, seams[1]]],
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
      Sphere(normal_frame(o, n), size)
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
          !selected.contains(u.edge) &&
          !selected.contains(wire[(j + 1) % wire.length()].edge) {
          curves.push(cap)
        }
      }
      loops.push(curves)
    }
    out.push({ ..b.patch(face), loops, })
  }
  out.append(additions)
  checked_patches(out)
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
  let indices = []
  let catalog = b.catalog(jobs[0].refs[0].occurrence)
  for job in jobs {
    for i, key in job.refs {
      let idx = catalog.resolve(key) catch { _ => return None }
      guard b.edges[idx].curve is Line(_, _) && !indices.contains(idx) else {
        return None
      }
      indices.push(idx)
      names.push(job.tag + "/edge/" + i.to_string())
    }
  }
  Some(b.blend_lines(indices, jobs[0].tag, jobs[0].size, jobs[0].round, names~))
}
