///|
priv struct Camera {
  target : Vec
  yaw : Double
  pitch : Double
  scale : Double
  x : Double
  y : Double
}

///|
priv struct Basis {
  cam : Camera
  right : Vec
  down : Vec
  eye : Vec
}

///|
fn Camera::basis(cam : Camera) -> Basis {
  let c = @math.cos(cam.yaw)
  let s = @math.sin(cam.yaw)
  let right = v(c, s, 0)
  let r = @math.cos(cam.pitch)
  let eye = v(s * r, -c * r, @math.sin(cam.pitch))
  { cam, right, down: right.cross(eye), eye, }
}

///|
fn Basis::project(b : Basis, pt : Vec) -> Vec {
  let d = pt.sub(b.cam.target)
  v(
    b.cam.x + d.dot(b.right) * b.cam.scale,
    b.cam.y + d.dot(b.down) * b.cam.scale,
    d.dot(b.eye) * b.cam.scale,
  )
}

///|
fn Camera::zoom(c : Camera, x : Double, y : Double, steps : Double) -> Camera {
  let scale = (c.scale * @math.exp(steps * 0.13)).max(0.00001).min(100000)
  let r = scale / c.scale
  { ..c, scale, x: x + (c.x - x) * r, y: y + (c.y - y) * r, }
}

///|
fn fit(
  d : Design,
  w : Int32,
  h : Int32,
  yaw~ : Double = 0.59,
  pitch~ : Double = 0.62,
) -> Camera {
  let (lo, hi) = d.bounds()
  let c = Camera::{
    target: lo.add(hi).scale(0.5),
    yaw,
    pitch,
    scale: 1,
    x: 0,
    y: 0,
  }
  let basis = c.basis()
  let mut dx = 0.001
  let mut dy = 0.001
  for (u, r) in d.grid {
    for a in [u, r] {
      let q = basis.project(a)
      dx = dx.max(q.x.abs())
      dy = dy.max(q.y.abs())
    }
  }
  for p in d.parts {
    for pt in p.view.mesh.vertices {
      let q = basis.project(pt)
      dx = dx.max(q.x.abs())
      dy = dy.max(q.y.abs())
    }
  }
  {
    ..c,
    scale: (w.to_double() * 0.39 / dx).min(h.to_double() * 0.36 / dy),
    x: w.to_double() * 0.5,
    y: h.to_double() * 0.5,
  }
}

///|
priv struct Picture {
  raster : @format.Raster
  faces : Array[Pick]
  points : Array[Array[Vec]]
}

///|
fn shade(rgb : Int32, brightness : Double) -> Int32 {
  fn ch(k : Int32) {
    ((rgb >> k).land(255).to_double() * brightness + 8).min(255).to_int() << k
  }
  ch(16) + ch(8) + ch(0)
}

///|
fn Picture::render(
  d : Design,
  c : Camera,
  w : Int32,
  h : Int32,
  focus : Pick?,
  overlay~ : Overlay? = None,
) -> Picture raise {
  let raster = @format.Raster::new(w, h, 0xEDF1F4)
  let basis = c.basis()
  let points = d.parts.map(part => {
    part.view.mesh.vertices.map(q => basis.project(q))
  })
  let faces = []
  let light = basis.eye
    .scale(0.54)
    .sub(basis.right.scale(0.35))
    .sub(basis.down.scale(0.76))
    .unit()
  for i, p in d.parts {
    let m = p.view.mesh
    for j, _ in p.body.faces {
      let pick = Pick::{ part: i, kind: Face, index: j, }
      let owner = faces.length()
      faces.push(pick)
      let rgb = overlay
        .bind(o => o.colors.get(owner))
        .unwrap_or(if focus == Some(pick) { 0x36B8AC } else { p.rgb })
      for k in p.view.starts[j]..<p.view.starts[j + 1] {
        let (a, b, t) = m.triangles[k]
        let normal = m.vertices[b]
          .sub(m.vertices[a])
          .cross(m.vertices[t].sub(m.vertices[a]))
        if normal.length() < 1.0e-14 {
          continue
        }
        let lum = normal.unit().dot(light)
        let color = if overlay is Some({ zebra: true, .. }) {
          let u = normal.unit()
          let ray = u.scale(2 * u.dot(basis.eye)).sub(basis.eye)
          if @math.sin(28 * ray.dot(basis.right)) > 0 {
            0xF4F7FA
          } else {
            0x193544
          }
        } else {
          shade(rgb, 0.68 + 0.5 * lum)
        }
        raster.triangle(points[i][a], points[i][b], points[i][t], color, owner~)
      }
    }
  }
  { raster, faces, points, }
}

///|
fn Picture::visible(f : Picture, q : Vec) -> Bool {
  let x = q.x.floor().to_int()
  let y = q.y.floor().to_int()
  let r = f.raster
  x >= 0 &&
  y >= 0 &&
  x < r.width &&
  y < r.height &&
  q.z + 1.25 >= r.depth[y * r.width + x]
}

///|
fn nearest(a : Vec, b : Vec, x : Double, y : Double) -> Vec {
  let delta = b.sub(a)
  let len2 = delta.x * delta.x + delta.y * delta.y
  let t = if len2 < 1.0e-12 {
    if a.z > b.z {
      0.0
    } else {
      1.0
    }
  } else {
    (((x - a.x) * delta.x + (y - a.y) * delta.y) / len2).max(0).min(1)
  }
  a.add(delta.scale(t))
}

///|
fn Picture::pick(
  f : Picture,
  d : Design,
  x : Int32,
  y : Int32,
  filter : @brep.Kind?,
) -> Pick? {
  let r = f.raster
  guard x >= 0 && y >= 0 && x < r.width && y < r.height else { return None }
  let px = x.to_double() + 0.5
  let py = y.to_double() + 0.5
  let mut found = None
  let mut dist = 49.0
  let mut z = -1.0e30
  fn consider(q : Vec, p : Pick) {
    let d2 = (q.x - px) * (q.x - px) + (q.y - py) * (q.y - py)
    if (d2 < dist || (d2 == dist && q.z > z)) && f.visible(q) {
      found = Some(p)
      dist = d2
      z = q.z
    }
  }
  if filter is (None | Some(Vertex)) {
    for i, part in d.parts {
      for j, _ in part.body.vertices {
        consider(f.points[i][j], { part: i, kind: Vertex, index: j, })
      }
    }
    if found is Some(_) || filter is Some(Vertex) {
      return found
    }
  }
  if filter is (None | Some(Edge)) {
    dist = 25
    for i, part in d.parts {
      for j, indices in part.view.paths {
        for k in 1..<indices.length() {
          let a = f.points[i][indices[k - 1]]
          let b = f.points[i][indices[k]]
          consider(nearest(a, b, px, py), { part: i, kind: Edge, index: j, })
        }
      }
    }
    if found is Some(_) || filter is Some(Edge) {
      return found
    }
  }
  let owner = r.owners[y * r.width + x]
  if owner < 0 {
    None
  } else {
    f.faces.get(owner)
  }
}
