///|
// Construction patches own oriented trimming curves. Stitching interns
// coincident endpoints and edges, checking the geometry as well as the
// incidence. Indices in a Body have no identity outside that Body.
priv struct Patch {
  sources : Array[String]
  surface : Surface
  loops : Array[Array[Curve]]
  positive : Bool
}

///|
#derive(ToJson)
pub struct Edge {
  curve : Curve
  start : Int32
  end : Int32
  faces : Array[Int32]
}

///|
#derive(ToJson)
pub struct Use {
  edge : Int32
  forward : Bool
}

///|
#derive(ToJson)
pub struct Face {
  sources : Array[String]
  surface : Surface
  positive : Bool
  loops : Array[Array[Use]]
}

///|
#derive(ToJson)
pub struct Body {
  vertices : Array[Vec]
  edges : Array[Edge]
  faces : Array[Face]
  shells : Array[Array[Int32]]
}

///|
fn Body::trim(body : Body, u : Use) -> Curve {
  let c = body.edges[u.edge].curve
  if u.forward {
    c
  } else {
    c.reverse()
  }
}

///|
fn Body::patches(body : Body) -> Array[Patch] {
  body.faces.map(face => body.patch(face))
}

///|
fn Body::patch(body : Body, face : Face) -> Patch {
  {
    sources: face.sources,
    surface: face.surface,
    positive: face.positive,
    loops: face.loops.map(w => w.map(e => body.trim(e))),
  }
}

///|
fn connected(
  nodes : Array[Int32],
  neighbors : (Int32) -> Array[Int32],
) -> Array[Array[Int32]] {
  let seen : Map[Int32, Bool] = Map([])
  let groups = []
  for seed in nodes {
    if seen.contains(seed) {
      continue
    }
    let group = [seed]
    seen[seed] = true
    let mut i = 0
    while i < group.length() {
      for j in neighbors(group[i]) {
        if !seen.contains(j) {
          seen[j] = true
          group.push(j)
        }
      }
      i += 1
    }
    groups.push(group)
  }
  groups
}

///|
fn stitch(patches : Array[Patch]) -> Body raise {
  guard !patches.is_empty() else { fail("Empty boundary") }
  let vertices : Array[Vec] = []
  let buckets : Map[(Int64, Int64, Int64), Array[Int32]] = Map([])
  let incident : Array[Array[Int32]] = []
  fn vertex(p : Vec) -> Int32 raise {
    guard p.x.abs() <= 1.0e9 && p.y.abs() <= 1.0e9 && p.z.abs() <= 1.0e9 else {
      fail("Invalid vertex")
    }
    let x = (p.x / EPS).floor().to_int64()
    let y = (p.y / EPS).floor().to_int64()
    let z = (p.z / EPS).floor().to_int64()
    for dx in -1..<=1 {
      for dy in -1..<=1 {
        for dz in -1..<=1 {
          if buckets.get(
              (x + dx.to_int64(), y + dy.to_int64(), z + dz.to_int64()),
            )
            is Some(indices) {
            for i in indices {
              if near(vertices[i], p) {
                return i
              }
            }
          }
        }
      }
    }
    let idx = vertices.length()
    vertices.push(p)
    incident.push([])
    let key = (x, y, z)
    if buckets.get(key) is Some(a) {
      a.push(idx)
    } else {
      buckets[key] = [idx]
    }
    idx
  }
  let edges : Array[Edge] = []
  let by_ends : Map[(Int32, Int32), Array[Int32]] = Map([])
  fn attach(curve : Curve, face : Int32) -> Use raise {
    let a = vertex(curve.at(0))
    let b = vertex(curve.at(1))
    guard a != b else { fail("Collapsed edge") }
    let key = (a.min(b), a.max(b))
    if by_ends.get(key) is Some(ids) {
      for id in ids {
        let e = edges[id]
        let forward = e.start == a
        if curve.same(if forward { e.curve } else { e.curve.reverse() }) {
          guard !forward && e.faces.length() == 1 && e.faces[0] != face else {
            fail("Nonmanifold or misoriented edge")
          }
          e.faces.push(face)
          return { edge: id, forward: false, }
        }
      }
    }
    let id = edges.length()
    if by_ends.get(key) is Some(ids) {
      ids.push(id)
    } else {
      by_ends[key] = [id]
    }
    edges.push({ curve, start: a, end: b, faces: [face], })
    incident[a].push(id)
    incident[b].push(id)
    { edge: id, forward: true, }
  }
  let faces : Array[Face] = []
  for i, patch in patches {
    guard !patch.sources.is_empty() && !patch.loops.is_empty() else {
      fail("Unbounded face")
    }
    let loops = patch.loops.map(wire => {
      guard wire.length() >= 2 else { fail("Incomplete wire") }
      let seen : Map[Int32, Bool] = Map([])
      wire.mapi((j, c) => {
        guard near(c.at(1), wire[(j + 1) % wire.length()].at(0)) else {
          fail("Open wire")
        }
        let stops = c.partitions(1)
        for k in 1..<stops.length() {
          guard [0.0, 0.25, 0.5, 0.75, 1.0].all(t => {
            patch.surface.on_edge(c, stops[k - 1] * (1 - t) + stops[k] * t)
          }) else {
            fail("Edge off support surface")
          }
        }
        let u = attach(c, i)
        let e = edges[u.edge]
        let a = if u.forward { e.start } else { e.end }
        guard !seen.contains(a) else { fail("Self-touching wire") }
        seen[a] = true
        u
      })
    })
    faces.push({
      loops,
      sources: patch.sources,
      surface: patch.surface,
      positive: patch.positive,
    })
  }
  let adjacent = Array::makei(faces.length(), _ => [])
  for edge in edges {
    guard edge.faces is [a, b] else {
      fail("Open shell at " + Json(vertices[edge.start]).stringify())
    }
    adjacent[a].push(b)
    adjacent[b].push(a)
  }
  // Each vertex link must be one cycle. Two closed shells which touch at
  // just a point would otherwise pass the two-uses-per-edge test.
  for ids in incident {
    let link : Map[Int32, Array[Int32]] = Map([])
    for id in ids {
      for f in edges[id].faces {
        if link.get(f) is Some(row) {
          row.push(id)
        } else {
          link[f] = [id]
        }
      }
    }
    for _, row in link {
      guard row.length() == 2 else { fail("Invalid vertex link") }
    }
    let fans = connected(ids, k => {
      link[edges[k].faces[0]] + link[edges[k].faces[1]]
    })
    guard fans.length() == 1 else { fail("Nonmanifold vertex") }
  }
  let shells = connected(Array::makei(faces.length(), i => i), i => adjacent[i])
  { vertices, edges, faces, shells, }
}

///|
pub fn Body::transform(b : Body, f : Frame) -> Body raise {
  guard (f.x.cross(f.y).dot(f.z) - 1).abs() < EPS &&
    [f.x, f.y, f.z].all(d => (d.length() - 1).abs() < EPS) &&
    f.x.dot(f.y).abs() < EPS &&
    f.y.dot(f.z).abs() < EPS &&
    f.z.dot(f.x).abs() < EPS else {
    fail("Expected a rigid right-handed placement")
  }
  {
    ..b,
    vertices: b.vertices.map(p => f.point(p)),
    edges: b.edges.map(e => { ..e, curve: e.curve.placed(f), }),
    faces: b.faces.map(p => { ..p, surface: p.surface.placed(f), }),
  }
}

///|
/// Recheck oriented use, geometric incidence and shell connectedness
/// after transport or before serialization.
pub fn Body::validate(body : Body) -> Unit raise {
  ignore(body.validated_solids())
}

///|
// A checked single shell has the positive volume already required
// by properties(). Only multiple shells need separate sign and void
// ownership tests. Return the groups to callers that need them.
fn Body::validated_solids(body : Body) -> Array[Array[Int32]] raise {
  let checked = stitch(body.patches())
  guard checked.vertices.length() == body.vertices.length() &&
    checked.edges.length() == body.edges.length() &&
    checked.shells == body.shells else {
    fail("Inconsistent boundary tables")
  }
  for i, e in body.edges {
    let q = checked.edges[i]
    guard q.start == e.start &&
      q.end == e.end &&
      e.faces == q.faces &&
      near(body.vertices[e.start], e.curve.at(0)) &&
      near(body.vertices[e.end], e.curve.at(1)) else {
      fail("Stale incidence")
    }
  }
  ignore(body.properties())
  if body.shells.length() == 1 {
    [[0]]
  } else {
    body.solids()
  }
}
