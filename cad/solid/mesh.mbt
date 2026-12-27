///|
pub const WELD_TOLERANCE_MM : Double = 0.00001

///|
#derive(Debug, ToJson)
pub(all) struct Mesh {
  vertices : Array[Vec]
  triangles : Array[(Int32, Int32, Int32)]
}

///|
pub fn Mesh::transform(mesh : Mesh, frame : Frame) -> Mesh {
  {
    vertices: mesh.vertices.map(p => frame.point(p)),
    triangles: if frame.x.cross(frame.y).dot(frame.z) < 0 {
      mesh.triangles.map(t => (t.0, t.2, t.1))
    } else {
      mesh.triangles
    },
  }
}

///|
pub fn Mesh::volume(mesh : Mesh) -> Double {
  if mesh.vertices.is_empty() {
    return 0
  }
  let origin = mesh.vertices[0]
  let mut sum = 0.0
  for (a, b, c) in mesh.triangles {
    sum += mesh.vertices[a]
      .sub(origin)
      .dot(mesh.vertices[b].sub(origin).cross(mesh.vertices[c].sub(origin))) /
      6
  }
  sum
}

///|
pub fn combine_meshes(meshes : Array[Mesh]) -> Mesh {
  let vertices : Array[Vec] = []
  let triangles : Array[(Int32, Int32, Int32)] = []
  for mesh in meshes {
    let offset = vertices.length()
    vertices.append(mesh.vertices)
    for (a, b, c) in mesh.triangles {
      triangles.push((a + offset, b + offset, c + offset))
    }
  }
  { vertices, triangles, }
}

///|
priv enum Index {
  Leaf(Array[Vec])
  Branch(Vec, Vec, Index, Index)
}

///|
fn axis(v : Vec, k : Int32) -> Double {
  if k == 0 {
    v.x
  } else if k == 1 {
    v.y
  } else {
    v.z
  }
}

///|
fn index(points : Array[Vec], depth : Int32) -> Index {
  if points.length() <= 24 {
    return Leaf(points)
  }
  let mut lo = v(1.0e30, 1.0e30, 1.0e30)
  let mut hi = lo.scale(-1)
  for p in points {
    lo = v(minimum(lo.x, p.x), minimum(lo.y, p.y), minimum(lo.z, p.z))
    hi = v(maximum(hi.x, p.x), maximum(hi.y, p.y), maximum(hi.z, p.z))
  }
  let k = depth % 3
  points.sort_by((a, b) => {
    if axis(a, k) < axis(b, k) {
      -1
    } else if axis(a, k) > axis(b, k) {
      1
    } else {
      0
    }
  })
  let n = points.length() / 2
  Branch(
    lo,
    hi,
    index(points[:n].to_owned(), depth + 1),
    index(points[n:].to_owned(), depth + 1),
  )
}

///|
fn Index::query(tree : Index, lo : Vec, hi : Vec, out : Array[Vec]) -> Unit {
  match tree {
    Leaf(points) =>
      for p in points {
        if p.x >= lo.x &&
          p.x <= hi.x &&
          p.y >= lo.y &&
          p.y <= hi.y &&
          p.z >= lo.z &&
          p.z <= hi.z {
          out.push(p)
        }
      }
    Branch(a, b, left, right) => {
      if b.x < lo.x ||
        a.x > hi.x ||
        b.y < lo.y ||
        a.y > hi.y ||
        b.z < lo.z ||
        a.z > hi.z {
        return
      }
      left.query(lo, hi, out)
      right.query(lo, hi, out)
    }
  }
}

///|
pub fn Solid::mesh(s : Solid) -> Mesh {
  s.triangulate(false)
}

///|
/// Triangulate convex CSG faces without center vertices where possible.
/// Keep all split boundary points so adjacent faces still agree exactly.
///
/// ```mbt check
/// test {
///   let box = @solid.box(1, 2, 3).compact_mesh()
///   assert_eq(box.triangles.length(), 12)
///   assert_eq(box.vertices.length(), 8)
/// }
/// ```
pub fn Solid::compact_mesh(s : Solid) -> Mesh {
  s.triangulate(true)
}

///|
fn Solid::triangulate(s : Solid, compact : Bool) -> Mesh {
  let vertices : Array[Vec] = []
  let ids : Map[(Int64, Int64, Int64), Array[Int32]] = Map([])
  fn register(p : Vec) -> Int32 {
    let key = (
      (p.x * 100000).floor().to_int64(),
      (p.y * 100000).floor().to_int64(),
      (p.z * 100000).floor().to_int64(),
    )
    for x in [-1L, 0, 1] {
      for y in [-1L, 0, 1] {
        for z in [-1L, 0, 1] {
          if ids.get((key.0 + x, key.1 + y, key.2 + z)) is Some(candidates) {
            for id in candidates {
              if vertices[id].sub(p).length() <= WELD_TOLERANCE_MM {
                return id
              }
            }
          }
        }
      }
    }
    let id = vertices.length()
    vertices.push(p)
    if ids.get(key) is Some(bucket) {
      bucket.push(id)
    } else {
      ids[key] = [id]
    }
    id
  }
  let original : Array[Vec] = []
  let exact : Map[(Int64, Int64, Int64), Bool] = Map([])
  for poly in s.faces {
    for p in poly.points {
      let _ = register(p)
      let key = (
        (p.x * 1000000000).round().to_int64(),
        (p.y * 1000000000).round().to_int64(),
        (p.z * 1000000000).round().to_int64(),
      )
      if !exact.contains(key) {
        exact[key] = true
        original.push(p)
      }
    }
  }
  let tree = index(original, 0)
  let triangles : Array[(Int32, Int32, Int32)] = []
  for poly in s.faces {
    let mut center = v(0, 0, 0)
    for p in poly.points {
      center = center.add(p)
    }
    center = center.scale(1.0 / poly.points.length().to_double())
    let ci = if compact { -1 } else { register(center) }
    let boundary = []
    for i in 0..<poly.points.length() {
      let a = poly.points[i]
      let b = poly.points[(i + 1) % poly.points.length()]
      let delta = b.sub(a)
      let length2 = delta.dot(delta)
      if length2 < 0.000000000001 {
        continue
      }
      let eps = 0.0000001
      let lo = v(
        minimum(a.x, b.x) - eps,
        minimum(a.y, b.y) - eps,
        minimum(a.z, b.z) - eps,
      )
      let hi = v(
        maximum(a.x, b.x) + eps,
        maximum(a.y, b.y) + eps,
        maximum(a.z, b.z) + eps,
      )
      let candidates : Array[Vec] = []
      tree.query(lo, hi, candidates)
      let splits : Array[(Double, Int32)] = [
        (0.0, register(a)),
        (1.0, register(b)),
      ]
      for p in candidates {
        let ratio = p.sub(a).dot(delta) / length2
        if ratio > 0.000000001 &&
          ratio < 0.999999999 &&
          p.sub(a.add(delta.scale(ratio))).length() < eps {
          splits.push((ratio, register(p)))
        }
      }
      splits.sort_by((a, b) => {
        if a.0 < b.0 {
          -1
        } else if a.0 > b.0 {
          1
        } else {
          0
        }
      })
      for j in 0..<(splits.length() - 1) {
        let ai = splits[j].1
        let bi = splits[j + 1].1
        if compact {
          if ai != bi {
            boundary.push(ai)
          }
          continue
        }
        if ai != bi &&
          ai != ci &&
          bi != ci &&
          vertices[ai]
          .sub(vertices[ci])
          .cross(vertices[bi].sub(vertices[ci]))
          .length() >
          0.0000000000000001 {
          triangles.push((ci, ai, bi))
        }
      }
    }
    if compact && boundary.length() >= 3 {
      let clipped = clip_ring(vertices, boundary, poly.plane.normal)
      if clipped is Some(faces) {
        triangles.append(faces)
      } else {
        let mid = register(center)
        for i, a in boundary {
          let b = boundary[(i + 1) % boundary.length()]
          if mid != a && mid != b && a != b {
            triangles.push((mid, a, b))
          }
        }
      }
    }
  }
  { vertices, triangles, }
}

///|
#derive(Debug, ToJson)
pub(all) struct Topology {
  boundary_edges : Int32
  nonmanifold_edges : Int32
  orientation_errors : Int32
}

///|
pub fn Mesh::topology(m : Mesh) -> Topology {
  let edges : Map[(Int32, Int32), (Int32, Int32)] = Map([])
  for (a, b, c) in m.triangles {
    for (i, j) in [(a, b), (b, c), (c, a)] {
      let key = if i < j { (i, j) } else { (j, i) }
      let (count, direction) = edges.get(key).unwrap_or((0, 0))
      edges[key] = (count + 1, direction + (if i < j { 1 } else { -1 }))
    }
  }
  let mut boundary_edges = 0
  let mut nonmanifold_edges = 0
  let mut orientation_errors = 0
  for _, (n, direction) in edges {
    if n == 1 {
      boundary_edges += 1
    } else if n != 2 {
      nonmanifold_edges += 1
    }
    if n == 2 && direction != 0 {
      orientation_errors += 1
    }
  }
  { boundary_edges, nonmanifold_edges, orientation_errors, }
}

///|
pub fn Mesh::defects(m : Mesh) -> Array[(Vec, Vec, Int32, Int32)] {
  let edges : Map[(Int32, Int32), (Int32, Int32)] = Map([])
  for (a, b, c) in m.triangles {
    for (i, j) in [(a, b), (b, c), (c, a)] {
      let key = if i < j { (i, j) } else { (j, i) }
      let (n, d) = edges.get(key).unwrap_or((0, 0))
      edges[key] = (n + 1, d + (if i < j { 1 } else { -1 }))
    }
  }
  let out : Array[(Vec, Vec, Int32, Int32)] = []
  for (a, b), (n, d) in edges {
    if n != 2 || d != 0 {
      out.push((m.vertices[a], m.vertices[b], n, d))
    }
  }
  out
}

///|
pub fn Mesh::stl(m : Mesh) -> Bytes {
  let out = @buffer.Buffer()
  let header = b"MoonMold native CAD; tessellated review geometry; no fabrication authority"
  out.write_bytesview(header[:Int32::min(header.length(), 80)])
  for _ in header.length()..<80 {
    out.write_byte(b' ')
  }
  out.write_int_le(m.triangles.length())
  for (a, b, c) in m.triangles {
    let va = m.vertices[a]
    let vb = m.vertices[b]
    let vc = m.vertices[c]
    let n = vb.sub(va).cross(vc.sub(va)).unit()
    for p in [n, va, vb, vc] {
      out.write_float_le(Float::from_double(p.x))
      out.write_float_le(Float::from_double(p.y))
      out.write_float_le(Float::from_double(p.z))
    }
    out.write_int16_le(0)
  }
  out.to_bytes()
}

///|
pub fn Mesh::svg(m : Mesh) -> String {
  let out = StringBuilder()
  let projected = m.vertices.map(p => {
    (0.8660254038 * (p.x - p.y), 0.5 * (p.x + p.y) - p.z)
  })
  let mut minx = 1.0e30
  let mut maxx = -1.0e30
  let mut miny = 1.0e30
  let mut maxy = -1.0e30
  for (x, y) in projected {
    minx = minimum(minx, x)
    maxx = maximum(maxx, x)
    miny = minimum(miny, y)
    maxy = maximum(maxy, y)
  }
  let scale = 900.0 / maximum(maxx - minx, maxy - miny)
  out.write_string(
    "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"1000\" height=\"1000\" viewBox=\"0 0 1000 1000\"><rect width=\"1000\" height=\"1000\" fill=\"#101b25\"/>",
  )
  let triangles = m.triangles.copy()
  triangles.sort_by((a, b) => {
    let aa = m.vertices[a.0].add(m.vertices[a.1]).add(m.vertices[a.2])
    let bb = m.vertices[b.0].add(m.vertices[b.1]).add(m.vertices[b.2])
    if aa.x + aa.y + aa.z < bb.x + bb.y + bb.z {
      -1
    } else {
      1
    }
  })
  for (a, b, c) in triangles {
    let n = m.vertices[b]
      .sub(m.vertices[a])
      .cross(m.vertices[c].sub(m.vertices[a]))
      .unit()
    let shade = (140.0 + 65 * n.dot(v(0.3, -0.4, 0.866))).to_int()
    out.write_string("<polygon points=\"")
    for i in [a, b, c] {
      let (x, y) = projected[i]
      out.write_string("\{50.0+(x-minx)*scale},\{50.0+(y-miny)*scale} ")
    }
    out.write_string("\" fill=\"rgb(\{shade-20},\{shade},\{shade+10})\"/>")
  }
  out.write_string(
    "<text x=\"28\" y=\"974\" fill=\"white\" font-family=\"sans-serif\">MoonMold / Native MoonBit / engineering review</text></svg>",
  )
  out.to_string()
}

///|
/// Explicitly lower an oriented derived mesh into the polygon backend.
pub fn from_boundary(mesh : Mesh) -> Solid raise {
  let faces = mesh.triangles.map(t => {
    let (i, j, k) = t
    guard polygon([mesh.vertices[i], mesh.vertices[j], mesh.vertices[k]])
      is Some(face) else {
      fail("Invalid triangle in derived boundary")
    }
    face
  })
  { faces, }
}
