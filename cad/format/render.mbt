///|
fn chunk(out : @buffer.Buffer, kind : Bytes, data : Bytes) -> Unit {
  out.write_int_be(data.length())
  out.write_bytesview(kind[:])
  out.write_bytesview(data[:])
  let check = @buffer.Buffer()
  check.write_bytesview(kind[:])
  check.write_bytesview(data[:])
  out.write_uint_be(crc32(check.to_bytes()))
}

///|
pub fn png(mesh : @solid.Mesh, size~ : Int32 = 1000) -> Bytes {
  let projected = mesh.vertices.map(p => {
    (0.8660254037844386 * (p.x - p.y), 0.5 * (p.x + p.y) - p.z, p.x + p.y + p.z)
  })
  let mut minx = 1.0e30
  let mut maxx = -1.0e30
  let mut miny = 1.0e30
  let mut maxy = -1.0e30
  for (x, y, _) in projected {
    minx = Double::min(minx, x)
    maxx = Double::max(maxx, x)
    miny = Double::min(miny, y)
    maxy = Double::max(maxy, y)
  }
  let scale = (size.to_double() - 60) / Double::max(maxx - minx, maxy - miny)
  let projected = projected.map(p => {
    (30.0 + (p.0 - minx) * scale, 30.0 + (p.1 - miny) * scale, p.2)
  })
  let colors = Array::make(size * size, 0x101b25)
  let depth = Array::make(size * size, -1.0e30)
  for (i, j, k) in mesh.triangles {
    let a = projected[i]
    let b = projected[j]
    let c = projected[k]
    let denominator = (b.1 - c.1) * (a.0 - c.0) + (c.0 - b.0) * (a.1 - c.1)
    if denominator.abs() < 0.00000001 {
      continue
    }
    let lo_x = Int32::max(
      0,
      Double::min(a.0, Double::min(b.0, c.0)).floor().to_int(),
    )
    let hi_x = Int32::min(
      size - 1,
      Double::max(a.0, Double::max(b.0, c.0)).ceil().to_int(),
    )
    let lo_y = Int32::max(
      0,
      Double::min(a.1, Double::min(b.1, c.1)).floor().to_int(),
    )
    let hi_y = Int32::min(
      size - 1,
      Double::max(a.1, Double::max(b.1, c.1)).ceil().to_int(),
    )
    let normal = mesh.vertices[j]
      .sub(mesh.vertices[i])
      .cross(mesh.vertices[k].sub(mesh.vertices[i]))
      .unit()
    let shade = (145.0 + 70 * normal.dot(@solid.v(0.3, -0.4, 0.866))).to_int()
    let color = ((shade - 20) << 16).lor(shade << 8).lor(shade + 10)
    for y in lo_y..<=hi_y {
      for x in lo_x..<=hi_x {
        let px = x.to_double() + 0.5
        let py = y.to_double() + 0.5
        let wa = ((b.1 - c.1) * (px - c.0) + (c.0 - b.0) * (py - c.1)) /
          denominator
        let wb = ((c.1 - a.1) * (px - c.0) + (a.0 - c.0) * (py - c.1)) /
          denominator
        let wc = 1.0 - wa - wb
        if wa >= -0.000001 && wb >= -0.000001 && wc >= -0.000001 {
          let d = wa * a.2 + wb * b.2 + wc * c.2
          let index = y * size + x
          if d > depth[index] {
            depth[index] = d
            colors[index] = color
          }
        }
      }
    }
  }
  encode_rgb(colors, size, size)
}

///|
fn encode_rgb(colors : Array[Int32], width : Int32, height : Int32) -> Bytes {
  let raw = @buffer.Buffer()
  for y in 0..<height {
    raw.write_byte(0)
    for x in 0..<width {
      let c = colors[y * width + x]
      raw.write_byte((c >> 16).land(255).to_byte())
      raw.write_byte((c >> 8).land(255).to_byte())
      raw.write_byte(c.land(255).to_byte())
    }
  }
  let raw = raw.to_bytes()
  let zlib = @buffer.Buffer()
  zlib.write_byte(0x78)
  zlib.write_byte(0x01)
  zlib.write_bytesview(deflate(raw)[:])
  let mut s1 = 1U
  let mut s2 = 0U
  for byte in raw {
    s1 = (s1 + byte.to_uint()) % 65521U
    s2 = (s2 + s1) % 65521U
  }
  zlib.write_uint_be((s2 << 16).lor(s1))
  let out = @buffer.Buffer()
  out.write_bytesview(b"\x89PNG\r\n\x1a\n"[:])
  let header = @buffer.Buffer()
  header.write_int_be(width)
  header.write_int_be(height)
  for byte in [b'\x08', b'\x02', b'\x00', b'\x00', b'\x00'] {
    header.write_byte(byte)
  }
  chunk(out, b"IHDR", header.to_bytes())
  chunk(out, b"IDAT", zlib.to_bytes())
  chunk(out, b"IEND", b"")
  out.to_bytes()
}
