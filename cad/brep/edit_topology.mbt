///|
// Follow a boss, bore or pocket up to complete inner wires of the host.
// A second opening or an interrupted rim requires explicit reconstruction.
fn Body::remove_island(b : Body, start : Int32, shift : Vec?) -> Body raise {
  let island = [start]
  let mut k = 0
  while k < island.length() {
    let i = island[k]
    k += 1
    guard b.faces[i].loops.length() == 1 else {
      fail("Choose an isolated boss or pocket")
    }
    for u in b.faces[i].loops[0] {
      let pair = b.edges[u.edge].faces
      let j = if pair[0] == i { pair[1] } else { pair[0] }
      if !island.contains(j) && b.faces[j].loops[0].any(q => q.edge == u.edge) {
        island.push(j)
      }
    }
  }
  let patches = []
  let mut openings = 0
  for i, face in b.faces {
    if island.contains(i) {
      if shift is Some(delta) {
        let f = @solid.translation(delta)
        patches.push(Patch::{
          sources: face.sources,
          positive: face.positive,
          surface: face.surface.placed(f),
          loops: b.patch(face).loops.map(w => w.map(c => c.placed(f))),
        })
      }
      continue
    }
    let loops = []
    for j, w in face.loops {
      let boundary = w.filter(u => {
        b.edges[u.edge].faces.any(t => island.contains(t))
      })
      if boundary.is_empty() {
        loops.push(w.map(u => b.trim(u)))
      } else {
        guard j > 0 &&
          boundary.length() == w.length() &&
          face.surface is Plane(_, n) else {
          fail("Feature does not have a closed rim")
        }
        openings += 1
        if shift is Some(delta) {
          guard delta.dot(n).abs() < EPS else {
            fail("Move the feature along its base")
          }
          loops.push(w.map(u => b.trim(u).placed(@solid.translation(delta))))
        }
      }
    }
    patches.push({ ..b.patch(face), loops, })
  }
  guard openings > 0 else { fail("Choose an isolated boss or pocket") }
  checked_patches(patches)
}

///|
fn Body::merge_face(b : Body, i : Int32, j : Int32, f : Frame) -> Body raise {
  guard b.faces[i].surface is Plane(_, _) &&
    b.faces[j].surface is Plane(o, n) &&
    coplanar(f, normal_frame(o, n)) &&
    (if b.faces[j].positive { n } else { n.scale(-1) }).dot(f.z) > 0 else {
    fail("Choose coplanar faces")
  }
  let sides = []
  let mut adjacent = false
  for k in [i, j] {
    for w in b.faces[k].loops {
      for u in w {
        if b.edges[u.edge].faces.contains(if i == k { j } else { i }) {
          adjacent = true
        } else {
          sides.push(Side::{
            curve: b.trim(u).placed(f.inverse()),
            sources: b.faces[k].sources,
          })
        }
      }
    }
  }
  guard adjacent else { fail("Faces do not share an edge") }
  let merged = plane_patches(
    sides,
    f,
    true,
    unique(b.faces[i].sources + b.faces[j].sources),
  )
  guard merged.length() == 1 else { fail("Disconnected merge") }
  for k, face in b.faces {
    if k != i && k != j {
      merged.push(b.patch(face))
    }
  }
  checked_patches(merged)
}

///|
// Cut a planar patch with a line. Split each incident curve on both
// sides of the seam. Stable signs identify the children after a resize.
fn Body::divide_face(
  b : Body,
  i : Int32,
  f : Frame,
  n : Vec,
  h : Double,
  tag : String,
) -> Body raise {
  let cut = f.origin.dot(n) + h
  let parts : Map[Int32, Array[Curve]] = Map([])
  let hits = []
  let sides : Array[Array[Side]] = [[], []]
  let inv = f.inverse()
  for w in b.faces[i].loops {
    for u in w {
      let c = b.edges[u.edge].curve
      let ts = c.extrema(n)
      let splits = []
      for k in 1..<ts.length() {
        let x = ts[k - 1]
        let y = ts[k]
        let a = c.at(x).dot(n) - cut
        let z = c.at(y).dot(n) - cut
        guard a.abs() > EPS && z.abs() > EPS else {
          fail("Move the split away from a vertex or tangent")
        }
        if a * z < 0 {
          let t = c.root(x, y, n, cut)
          splits.push(t)
          hits.push(c.at(t))
        }
      }
      let pieces = c.pieces(splits)
      parts[u.edge] = pieces
      for piece in pieces {
        let side = if piece.at(0.5).dot(n) > cut { 1 } else { 0 }
        sides[side].push({
          curve: (if u.forward { piece } else { piece.reverse() }).placed(inv),
          sources: [tag],
        })
      }
    }
  }
  guard hits is [a, z] else { fail("Split must cross two boundary edges") }
  let dir = f.z.cross(n)
  let edge : Curve = if z.sub(a).dot(dir) > 0 { Line(a, z) } else { Line(z, a) }
  let patches = []
  for k, row in sides {
    row.push({
      curve: (if k == 0 { edge } else { edge.reverse() }).placed(inv),
      sources: [tag],
    })
    let names = b.faces[i].sources.map(s => s + "#" + tag + "." + k.to_string())
    patches.append(plane_patches(row, f, true, names))
  }
  guard patches.length() == 2 else { fail("Disconnected split") }
  for j, face in b.faces {
    if j == i {
      continue
    }
    let loops = face.loops.map(w => {
      let out = []
      for u in w {
        if parts.get(u.edge) is Some(cs) {
          out.append(
            if u.forward {
              cs
            } else {
              cs.rev().map(c => c.reverse())
            },
          )
        } else {
          out.push(b.trim(u))
        }
      }
      out
    })
    patches.push({ ..b.patch(face), loops, })
  }
  checked_patches(patches)
}

///|
// A pocket driven through another level can lose its floor entirely.
// A split cap needs a new wall along its seam. Use a bounded swept
// volume in these cases so the Boolean also updates the exit face.
fn Part::push_plane(
  p : Part,
  b : Body,
  i : Int32,
  f : Frame,
  h : Double,
  tag : String,
) -> Body raise {
  let selected = b.faces[i]
  let inv = f.inverse()
  let mut seam = false
  let mut upright = true
  let sides = []
  for wire in selected.loops {
    for u in wire {
      let pair = b.edges[u.edge].faces
      let j = if pair[0] == i { pair[1] } else { pair[0] }
      let wall = b.faces[j]
      let names = match wall.surface {
        Plane(_, n) if n.cross(f.z).length() < EPS => {
          seam = true
          [tag + "/step"]
        }
        Plane(_, n) if n.dot(f.z).abs() < EPS => wall.sources
        Cylinder(frame, _) if frame.z.cross(f.z).length() < EPS => wall.sources
        Extrusion(_, d) if d.cross(f.z).length() < EPS => wall.sources
        _ => {
          upright = false
          wall.sources
        }
      }
      sides.push(Side::{ sources: names, curve: b.trim(u).placed(inv), })
    }
  }
  let span = h.min(0)
  // A previous edit may have converted a layered stock into a boundary.
  // Detect a breakthrough on the current solid in either representation.
  let through_level = b.faces.any(face => {
    guard face.surface is Plane(o, n) && f.z.cross(n).length() < EPS else {
      return false
    }
    let level = o.sub(f.origin).dot(f.z)
    level.abs() > EPS && level >= span - EPS && level <= h.max(0) + EPS
  })
  if upright && (seam || through_level) {
    let cap = Cap::{ sides, top: false, sources: selected.sources, }
    let tool = Part::{
      form: Layers({
        frame: { ..f, origin: f.point(v(0, 0, span)), },
        levels: [
          { height: 0, above: sides, caps: [cap], },
          { height: h.abs(), above: [], caps: [{ ..cap, top: true, }], },
        ],
      }),
    }
    let out = p.combine(tool, if h < 0 { Cut } else { Join }).body()
    guard !out.faces.is_empty() else { fail("Face would collapse") }
    return out
  }
  b.change_plane(i, { ..f, origin: f.point(v(0, 0, h)), })
}
