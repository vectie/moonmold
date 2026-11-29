///|
priv struct Plane {
  normal : Vec
  w : Double
}

///|
struct Polygon {
  points : Array[Vec]
  plane : Plane
}

///|
fn polygon(points : Array[Vec]) -> Polygon? {
  clean_polygon(points)
}

///|
fn Polygon::flip(p : Polygon) -> Polygon {
  {
    points: p.points.rev(),
    plane: { normal: p.plane.normal.scale(-1), w: -p.plane.w, },
  }
}

///|
fn Plane::split(
  p : Plane,
  poly : Polygon,
  cf : Array[Polygon],
  cb : Array[Polygon],
  front : Array[Polygon],
  back : Array[Polygon],
) -> Unit {
  let types : Array[Int32] = []
  let mut kind = 0
  for pt in poly.points {
    let d = p.normal.dot(pt) - p.w
    let t = if d < -0.0000001 { 2 } else if d > 0.0000001 { 1 } else { 0 }
    types.push(t)
    kind = kind.lor(t)
  }
  match kind {
    0 =>
      if p.normal.dot(poly.plane.normal) > 0 {
        cf.push(poly)
      } else {
        cb.push(poly)
      }
    1 => front.push(poly)
    2 => back.push(poly)
    _ => {
      let f : Array[Vec] = []
      let b : Array[Vec] = []
      for i in 0..<poly.points.length() {
        let j = (i + 1) % poly.points.length()
        let vi = poly.points[i]
        let vj = poly.points[j]
        if types[i] != 2 {
          f.push(vi)
        }
        if types[i] != 1 {
          b.push(vi)
        }
        if types[i].lor(types[j]) == 3 {
          let t = (p.w - p.normal.dot(vi)) / p.normal.dot(vj.sub(vi))
          let pt = vi.add(vj.sub(vi).scale(t))
          f.push(pt)
          b.push(pt)
        }
      }
      if polygon(f) is Some(p) {
        front.push({ ..p, plane: poly.plane, })
      }
      if polygon(b) is Some(p) {
        back.push({ ..p, plane: poly.plane, })
      }
    }
  }
}

///|
priv struct Bsp {
  mut plane : Plane?
  mut faces : Array[Polygon]
  mut front : Bsp?
  mut back : Bsp?
  bounds : (Vec, Vec)?
  mut inverted : Bool
}

///|
fn bsp(faces : Array[Polygon]) -> Bsp {
  let b = {
    plane: None,
    faces: [],
    front: None,
    back: None,
    bounds: if faces.is_empty() {
      None
    } else {
      Some(Solid::{ faces, }.bounds())
    },
    inverted: false,
  }
  b.build(faces)
  b
}

///|
fn Bsp::build(b : Bsp, polys : Array[Polygon]) -> Unit {
  if polys.is_empty() {
    return
  }
  if b.plane is None {
    b.plane = Some(polys[0].plane)
  }
  let f : Array[Polygon] = []
  let r : Array[Polygon] = []
  let p = b.plane.unwrap()
  for poly in polys {
    p.split(poly, b.faces, b.faces, f, r)
  }
  if !f.is_empty() {
    if b.front is None {
      b.front = Some(bsp([]))
    }
    b.front.unwrap().build(f)
  }
  if !r.is_empty() {
    if b.back is None {
      b.back = Some(bsp([]))
    }
    b.back.unwrap().build(r)
  }
}

///|
fn Bsp::invert(b : Bsp) -> Unit {
  b.inverted = !b.inverted
  b.faces = b.faces.map(p => p.flip())
  if b.plane is Some(p) {
    b.plane = Some({ normal: p.normal.scale(-1), w: -p.w, })
  }
  if b.front is Some(f) {
    f.invert()
  }
  if b.back is Some(r) {
    r.invert()
  }
  let f = b.front
  b.front = b.back
  b.back = f
}

///|
fn Bsp::clip(
  b : Bsp,
  polys : Array[Polygon],
  drop~ : Bool = false,
) -> Array[Polygon] {
  guard b.plane is Some(p) else { return polys }
  let f : Array[Polygon] = []
  let r : Array[Polygon] = []
  for poly in polys {
    p.split(poly, if drop { r } else { f }, r, f, r)
  }
  let f = if b.front is Some(n) { n.clip(f, drop~) } else { f }
  let r = if b.back is Some(n) { n.clip(r, drop~) } else { [] }
  f + r
}

///|
fn Bsp::clip_fast(
  b : Bsp,
  polys : Array[Polygon],
  drop~ : Bool = false,
) -> Array[Polygon] {
  guard b.bounds is Some((lo, hi)) else { return b.clip(polys, drop~) }
  let out : Array[Polygon] = []
  let near : Array[Polygon] = []
  for poly in polys {
    let (p, q) = Solid::{ faces: [poly], }.bounds()
    if q.x < lo.x - 0.0000001 ||
      p.x > hi.x + 0.0000001 ||
      q.y < lo.y - 0.0000001 ||
      p.y > hi.y + 0.0000001 ||
      q.z < lo.z - 0.0000001 ||
      p.z > hi.z + 0.0000001 {
      if !b.inverted {
        out.push(poly)
      }
    } else {
      near.push(poly)
    }
  }
  out.append(b.clip(near, drop~))
  out
}

///|
fn Bsp::clip_to(a : Bsp, b : Bsp) -> Unit {
  a.faces = b.clip_fast(a.faces)
  if a.front is Some(n) {
    n.clip_to(b)
  }
  if a.back is Some(n) {
    n.clip_to(b)
  }
}

///|
fn Bsp::all(b : Bsp) -> Array[Polygon] {
  let result = b.faces.copy()
  if b.front is Some(n) {
    result.append(n.all())
  }
  if b.back is Some(n) {
    result.append(n.all())
  }
  result
}

///|
pub struct Solid {
  faces : Array[Polygon]
}

///|
pub fn empty() -> Solid {
  { faces: [], }
}

///|
fn Solid::bounds(s : Solid) -> (Vec, Vec) {
  let mut lo = v(1.0e30, 1.0e30, 1.0e30)
  let mut hi = v(-1.0e30, -1.0e30, -1.0e30)
  for p in s.faces {
    for q in p.points {
      lo = v(minimum(lo.x, q.x), minimum(lo.y, q.y), minimum(lo.z, q.z))
      hi = v(maximum(hi.x, q.x), maximum(hi.y, q.y), maximum(hi.z, q.z))
    }
  }
  (lo, hi)
}

///|
fn disjoint(a : Solid, b : Solid) -> Bool {
  let (al, ah) = a.bounds()
  let (bl, bh) = b.bounds()
  ah.x < bl.x - 0.0000001 ||
  bh.x < al.x - 0.0000001 ||
  ah.y < bl.y - 0.0000001 ||
  bh.y < al.y - 0.0000001 ||
  ah.z < bl.z - 0.0000001 ||
  bh.z < al.z - 0.0000001
}

///|
pub fn Solid::union(a : Solid, b : Solid) -> Solid {
  if a.faces.is_empty() {
    return b
  }
  if b.faces.is_empty() {
    return a
  }
  if disjoint(a, b) {
    return { faces: a.faces + b.faces, }
  }
  let aa = bsp(a.faces)
  let bb = bsp(b.faces)
  aa.clip_to(bb)
  bb.clip_to(aa)
  bb.invert()
  bb.clip_to(aa)
  bb.invert()
  aa.build(bb.all())
  { faces: aa.all(), }
}

///|
pub fn Solid::subtract(a : Solid, b : Solid) -> Solid {
  if a.faces.is_empty() || b.faces.is_empty() || disjoint(a, b) {
    return a
  }
  let aa = bsp(a.faces)
  let bb = bsp(b.faces)
  aa.invert()
  aa.clip_to(bb)
  bb.clip_to(aa)
  bb.invert()
  bb.clip_to(aa)
  bb.invert()
  aa.build(bb.all())
  aa.invert()
  { faces: aa.all(), }
}

///|
pub fn Solid::intersect(a : Solid, b : Solid) -> Solid {
  if a.faces.is_empty() || b.faces.is_empty() || disjoint(a, b) {
    return empty()
  }
  let aa = bsp(a.faces)
  let bb = bsp(b.faces)
  aa.invert()
  bb.clip_to(aa)
  bb.invert()
  aa.clip_to(bb)
  bb.clip_to(aa)
  aa.build(bb.all())
  aa.invert()
  { faces: aa.all(), }
}

///|
pub fn Solid::transform(s : Solid, f : Frame) -> Solid {
  let flip = f.x.cross(f.y).dot(f.z) < 0
  {
    faces: s.faces.map(p => {
      let points = p.points.map(q => f.point(q))
      let normal = f.direction(p.plane.normal).unit()
      {
        points: if flip {
          points.rev()
        } else {
          points
        },
        plane: { normal, w: normal.dot(points[0]), },
      }
    }),
  }
}

///|
pub fn Solid::volume(s : Solid) -> Double {
  let mut sum = 0.0
  // Rebase to bound centre: distant world datums must not amplify cancellation.
  let (lo, hi) = s.bounds()
  let origin = lo.add(hi).scale(0.5)
  for p in s.faces {
    let a = p.points[0].sub(origin)
    for i in 1..<(p.points.length() - 1) {
      sum += a.dot(p.points[i].sub(origin).cross(p.points[i + 1].sub(origin))) /
        6
    }
  }
  sum
}
