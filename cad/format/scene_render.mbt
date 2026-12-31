///|
fn pack(r : Int32, g : Int32, b : Int32) -> Int32 {
  (r << 16).lor(g << 8).lor(b)
}

///|
fn tint(rgb : Int32, light : Double, glint : Double) -> Int32 {
  fn channel(c : Int32) -> Int32 {
    Int32::min(255, (c.land(255).to_double() * light + glint).round().to_int())
  }
  pack(channel(rgb >> 16), channel(rgb >> 8), channel(rgb))
}

///|
/// Screen-space samples. Ownership is local to this frame and never
/// substitutes for a reference on the engineering body.
pub struct Raster {
  width : Int32
  height : Int32
  colors : FixedArray[Int32]
  depth : FixedArray[Double]
  owners : FixedArray[Int32]
}

///|
/// Allocate a pickable color buffer with -1 for uncovered pixels.
///
/// ```mbt check
/// test {
///   let r = @format.Raster::new(32, 24, 0xffffff)
///   r.triangle(
///     @solid.v(0, 0, 1),
///     @solid.v(8, 0, 1),
///     @solid.v(0, 8, 1),
///     0,
///     owner=4,
///   )
///   assert_eq(r.owners[1], 4)
/// }
/// ```
pub fn Raster::new(
  width : Int32,
  height : Int32,
  background : Int32,
) -> Raster raise {
  guard width > 0 && height > 0 && width <= 8192 && height <= 8192 else {
    fail("Invalid viewport size")
  }
  let n = width * height
  {
    width,
    height,
    colors: FixedArray::make(n, background),
    depth: FixedArray::make(n, -1.0e30),
    owners: FixedArray::make(n, -1),
  }
}

///|
/// Capture a frame at its actual pixel resolution.
pub fn Raster::png(r : Raster) -> Bytes {
  encode_rgb(
    Array::makei(r.colors.length(), i => r.colors[i]),
    r.width,
    r.height,
  )
}

///|
/// Draw a projected triangle. The nearest fragment owns the pixel.
pub fn Raster::triangle(
  r : Raster,
  a : @solid.Vec,
  b : @solid.Vec,
  c : @solid.Vec,
  rgb : Int32,
  owner~ : Int32 = -1,
) -> Unit {
  let det = (b.y - c.y) * (a.x - c.x) + (c.x - b.x) * (a.y - c.y)
  if det.abs() < 1.0e-9 {
    return
  }
  let minx = Int32::max(
    0,
    Double::min(a.x, Double::min(b.x, c.x)).floor().to_int(),
  )
  let maxx = Int32::min(
    r.width - 1,
    Double::max(a.x, Double::max(b.x, c.x)).ceil().to_int(),
  )
  let miny = Int32::max(
    0,
    Double::min(a.y, Double::min(b.y, c.y)).floor().to_int(),
  )
  let maxy = Int32::min(
    r.height - 1,
    Double::max(a.y, Double::max(b.y, c.y)).ceil().to_int(),
  )
  for y in miny..<=maxy {
    let dy = y.to_double() + 0.5 - c.y
    for x in minx..<=maxx {
      let dx = x.to_double() + 0.5 - c.x
      let wa = ((b.y - c.y) * dx + (c.x - b.x) * dy) / det
      let wb = ((c.y - a.y) * dx + (a.x - c.x) * dy) / det
      let wc = 1.0 - wa - wb
      if wa >= -1.0e-8 && wb >= -1.0e-8 && wc >= -1.0e-8 {
        let z = wa * a.z + wb * b.z + wc * c.z
        let i = y * r.width + x
        if z > r.depth[i] {
          r.depth[i] = z
          r.colors[i] = rgb
          if r.owners.length() > 0 {
            r.owners[i] = owner
          }
        }
      }
    }
  }
}

///|
/// Darken only nearby recesses in the image. The orthographic depth buffer
/// and all neighborhood distances use the same pixel scale.
fn Raster::finish(r : Raster) -> Bytes {
  let w = r.width / 2
  let h = r.height / 2
  let offsets = [
    -6,
    6,
    -6 * r.width,
    6 * r.width,
    4 * r.width + 4,
    4 * r.width - 4,
    -4 * r.width + 4,
    -4 * r.width - 4,
  ]
  let pixels = Array::make(w * h, 0)
  for y in 0..<h {
    let bg = tint(0xe4ebef, 1.07 - 0.12 * y.to_double() / h.to_double(), 0)
    for x in 0..<w {
      let mut red = 0
      let mut green = 0
      let mut blue = 0
      for j in 0..<4 {
        let i = (y * 2 + j / 2) * r.width + x * 2 + j % 2
        let z = r.depth[i]
        let color = if z == -1.0e30 {
          bg
        } else {
          let mut occlusion = 0
          if x >= 3 && x + 3 < w && y >= 3 && y + 3 < h {
            for delta in offsets {
              let diff = r.depth[i + delta] - z
              if diff > 3 && diff < 72 {
                occlusion += 1
              }
            }
          }
          tint(r.colors[i], 1 - 0.048 * occlusion.to_double(), 0)
        }
        red += color >> 16
        green += (color >> 8).land(255)
        blue += color.land(255)
      }
      pixels[y * w + x] = pack((red + 2) / 4, (green + 2) / 4, (blue + 2) / 4)
    }
  }
  encode_rgb(pixels, w, h)
}

///|
/// Orthographic colored CAD view. Eye is the direction from the scene to
/// the camera. The projection, lighting and contact shading never alter meshes.
///
/// ```mbt check
/// test {
///   let view = @format.scene_png(
///     [(@solid.box(2, 3, 4).mesh(), 0x205679)],
///     128,
///     96,
///     @solid.v(2, -3, 1),
///     @solid.v(0, 0, 1),
///   )
///   assert_true(view.length() > 64)
/// }
/// ```
pub fn scene_png(
  objects : Array[(@solid.Mesh, Int32)],
  width : Int32,
  height : Int32,
  eye : @solid.Vec,
  up : @solid.Vec,
) -> Bytes raise {
  viewport(objects, width, height, eye, up).png()
}

///|
/// Orthographic fit shared by the supersampled PNG and point handles.
pub struct Viewport {
  priv objects : Array[(@solid.Mesh, Int32)]
  priv width : Int32
  priv height : Int32
  priv facing : @solid.Vec
  priv right : @solid.Vec
  priv vertical : @solid.Vec
  priv cx : Double
  priv cy : Double
  priv scale : Double
}

///|
pub fn viewport(
  objects : Array[(@solid.Mesh, Int32)],
  width : Int32,
  height : Int32,
  eye : @solid.Vec,
  up : @solid.Vec,
  handles~ : Array[@solid.Vec] = [],
) -> Viewport raise {
  guard width >= 64 &&
    height >= 64 &&
    width <= 2048 &&
    height <= 2048 &&
    width * height <= 2000000 &&
    eye.length() > 1.0e-8 &&
    up.cross(eye).length() > 1.0e-8 else {
    fail("invalid native camera or image size")
  }
  let facing = eye.unit()
  let right = up.cross(facing).unit()
  let vertical = facing.cross(right)
  let mut minx = 1.0e30
  let mut miny = 1.0e30
  let mut maxx = -1.0e30
  let mut maxy = -1.0e30
  fn fit(p : @solid.Vec) {
    let x = p.dot(right)
    let y = -p.dot(vertical)
    minx = Double::min(minx, x)
    miny = Double::min(miny, y)
    maxx = Double::max(maxx, x)
    maxy = Double::max(maxy, y)
  }
  for (mesh, _) in objects {
    mesh.vertices.each(fit)
  }
  handles.each(fit)
  guard maxx > minx && maxy > miny else { fail("empty native projection") }
  let scale = 1.8 *
    Double::min(
      width.to_double() / (maxx - minx),
      height.to_double() / (maxy - miny),
    )
  {
    objects,
    width,
    height,
    facing,
    right,
    vertical,
    cx: (minx + maxx) / 2,
    cy: (miny + maxy) / 2,
    scale,
  }
}

///|
fn Viewport::sample(v : Viewport, p : @solid.Vec) -> @solid.Vec {
  @solid.v(
    v.width.to_double() + (p.dot(v.right) - v.cx) * v.scale,
    v.height.to_double() + (-p.dot(v.vertical) - v.cy) * v.scale,
    p.dot(v.facing) * v.scale,
  )
}

///|
/// Pixel position relative to the upper left corner.
pub fn Viewport::project(v : Viewport, p : @solid.Vec) -> (Double, Double) {
  let q = v.sample(p)
  (q.x / 2, q.y / 2)
}

///|
pub fn Viewport::png(v : Viewport) -> Bytes {
  let { width, height, objects, right, vertical, facing, .. } = v
  let r : Raster = {
    width: width * 2,
    height: height * 2,
    colors: FixedArray::make(width * height * 4, 0),
    depth: FixedArray::make(width * height * 4, -1.0e30),
    owners: [],
  }
  let key = facing
    .scale(0.7)
    .add(vertical.scale(0.55))
    .sub(right.scale(0.46))
    .unit()
  let halfway = key.add(facing).unit()
  for (mesh, rgb) in objects {
    let points = mesh.vertices.map(p => v.sample(p))
    for (i, j, k) in mesh.triangles {
      let normal = mesh.vertices[j]
        .sub(mesh.vertices[i])
        .cross(mesh.vertices[k].sub(mesh.vertices[i]))
      if normal.length() < 1.0e-13 {
        continue
      }
      let n = normal.unit()
      let diffuse = 0.55 +
        0.55 * Double::max(0, n.dot(key)) +
        0.1 * Double::max(0, n.dot(right))
      let specular = Double::max(0, n.dot(halfway))
      let spec4 = specular * specular * specular * specular
      let color = tint(rgb, diffuse, 16 * spec4 * spec4 * spec4)
      r.triangle(points[i], points[j], points[k], color)
    }
  }
  r.finish()
}
