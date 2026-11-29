///|
pub fn prism(points : Array[Vec], h : Double) -> Solid {
  require(points.length() >= 3 && h > 0)
  let top = points.map(p => p.add(v(0, 0, h)))
  let faces = [polygon(points.rev()).unwrap(), polygon(top).unwrap()]
  for i in 0..<points.length() {
    let j = (i + 1) % points.length()
    faces.push(polygon([points[i], points[j], top[j], top[i]]).unwrap())
  }
  { faces, }
}

///|
pub fn box(x : Double, y : Double, z : Double) -> Solid {
  require(x > 0 && y > 0 && z > 0)
  prism([v(0, 0, 0), v(x, 0, 0), v(x, y, 0), v(0, y, 0)], z)
}

///|
fn clean_polygon(points : Array[Vec]) -> Polygon? {
  let clean : Array[Vec] = []
  for p in points {
    if clean.is_empty() ||
      p.sub(clean[clean.length() - 1]).length() > 0.00000001 {
      clean.push(p)
    }
  }
  if clean.length() > 1 &&
    clean[0].sub(clean[clean.length() - 1]).length() < 0.00000001 {
    let _ = clean.pop()
  }
  if clean.length() < 3 {
    return None
  }
  let a = clean[0]
  let mut best = v(0, 0, 0)
  for i in 1..<(clean.length() - 1) {
    let n = clean[i].sub(a).cross(clean[i + 1].sub(a))
    if n.length() > best.length() {
      best = n
    }
  }
  if best.length() <= 0.0000000001 {
    return None
  }
  let normal = best.unit()
  Some({ points: clean, plane: { normal, w: normal.dot(a), }, })
}

///|
pub fn cylinder(d : Double, h : Double, segments~ : Int32 = 64) -> Solid {
  frustum(d, d, h, segments~)
}

///|
pub fn frustum(
  d1 : Double,
  d2 : Double,
  h : Double,
  segments~ : Int32 = 64,
) -> Solid {
  require(d1 > 0 && d2 > 0 && h > 0 && segments >= 3)
  let points = Array::makei(segments, i => {
    let a = i.to_double() * 2 * @math.PI / segments.to_double()
    v(d1 / 2 * @math.cos(a), d1 / 2 * @math.sin(a), 0)
  })
  let top = points.map(p => v(p.x * d2 / d1, p.y * d2 / d1, h))
  let faces = [polygon(points.rev()).unwrap(), polygon(top).unwrap()]
  for i in 0..<segments {
    let j = (i + 1) % segments
    faces.push(polygon([points[i], points[j], top[j], top[i]]).unwrap())
  }
  { faces, }
}

///|
pub fn rounded_box(
  w : Double,
  d : Double,
  h : Double,
  r : Double,
  segments~ : Int32 = 64,
) -> Solid {
  require(r > 0 && r * 2 <= w && r * 2 <= d && segments % 4 == 0)
  let points : Array[Vec] = []
  for k in 0..<4 {
    let x = if k == 0 || k == 3 { w / 2 - r } else { -w / 2 + r }
    let y = if k < 2 { d / 2 - r } else { -d / 2 + r }
    for i in 0..<=(segments / 4) {
      let a = (k.to_double() * 90 + i.to_double() * 360 / segments.to_double()) *
        @math.PI /
        180
      points.push(v(x + r * @math.cos(a), y + r * @math.sin(a), 0))
    }
  }
  prism(points, h)
}

///|
pub fn rod(a : Vec, b : Vec, d : Double, segments~ : Int32 = 64) -> Solid {
  let delta = b.sub(a)
  let length = delta.length()
  if length < 0.0000001 {
    return empty()
  }
  let z = delta.unit()
  let basis = if z.z.abs() < 0.9 { v(0, 0, 1) } else { v(0, 1, 0) }
  let x = basis.cross(z).unit()
  let y = z.cross(x)
  cylinder(d, length, segments~).transform({ x, y, z, origin: a, })
}

///|
pub fn capsule(
  a : Vec,
  b : Vec,
  d : Double,
  h : Double,
  segments~ : Int32 = 64,
) -> Solid {
  let direction = b.sub(a)
  let angle = @math.atan2(direction.y, direction.x)
  let points : Array[Vec] = []
  for i in 0..<=(segments / 2) {
    let r = angle -
      @math.PI / 2 +
      i.to_double() * 2 * @math.PI / segments.to_double()
    points.push(b.add(v(d / 2 * @math.cos(r), d / 2 * @math.sin(r), 0)))
  }
  for i in 0..<=(segments / 2) {
    let r = angle +
      @math.PI / 2 +
      i.to_double() * 2 * @math.PI / segments.to_double()
    points.push(a.add(v(d / 2 * @math.cos(r), d / 2 * @math.sin(r), 0)))
  }
  prism(points, h)
}

///|
pub fn union_all(parts : Array[Solid]) -> Solid {
  if parts.is_empty() {
    return empty()
  }
  let trees = parts.map(p => bsp(p.faces))
  let faces : Array[Polygon] = []
  for i in 0..<parts.length() {
    let mut boundary = parts[i].faces
    for j in 0..<parts.length() {
      if i != j && !disjoint(parts[i], parts[j]) {
        boundary = trees[j].clip_fast(boundary, drop=i > j)
      }
    }
    faces.append(boundary)
  }
  { faces, }
}
