///|
// LP64 system handles never escape a frame. The frame retains pixels
// until the bitmap context is released. CoreText copies its font name.
#borrow(chars)
extern "c" fn cf_string(
  allocator : UInt64,
  chars : String,
  n : Int64,
) -> UInt64 = "CFStringCreateWithCharacters"

///|
extern "c" fn release(obj : UInt64) -> Unit = "CFRelease"

///|
extern "c" fn make_font(
  name : UInt64,
  size : Double,
  matrix : UInt64,
) -> UInt64 = "CTFontCreateWithName"

///|
#borrow(text, glyphs)
extern "c" fn map_glyphs(
  font : UInt64,
  text : String,
  glyphs : FixedArray[UInt16],
  n : Int64,
) -> Byte = "CTFontGetGlyphsForCharacters"

///|
#borrow(glyphs, sizes)
extern "c" fn advances(
  font : UInt64,
  axis : Int32,
  glyphs : FixedArray[UInt16],
  sizes : FixedArray[Double],
  n : Int64,
) -> Double = "CTFontGetAdvancesForGlyphs"

///|
#borrow(glyphs, points)
extern "c" fn draw_font(
  font : UInt64,
  glyphs : FixedArray[UInt16],
  points : FixedArray[Double],
  count : Int64,
  ctx : UInt64,
) -> Unit = "CTFontDrawGlyphs"

///|
extern "c" fn space_rgb() -> UInt64 = "CGColorSpaceCreateDeviceRGB"

///|
#borrow(pixels)
extern "c" fn bitmap(
  pixels : FixedArray[Int32],
  w : UInt64,
  h : UInt64,
  bits : UInt64,
  stride : UInt64,
  space : UInt64,
  info : UInt32,
) -> UInt64 = "CGBitmapContextCreate"

///|
extern "c" fn ink(
  ctx : UInt64,
  r : Double,
  g : Double,
  b : Double,
  a : Double,
) -> Unit = "CGContextSetRGBFillColor"

///|
extern "c" fn flush(ctx : UInt64) -> Unit = "CGContextFlush"

///|
priv struct Paint {
  canvas : @format.Raster
  ctx : UInt64
  fonts : Map[(Int32, Bool), UInt64]
}

///|
fn Paint::open(w : Int32, h : Int32) -> Paint raise {
  let canvas = @format.Raster::new(w, h, 0xffffff)
  let space = space_rgb()
  let ctx = bitmap(
    canvas.colors,
    w.to_uint64(),
    h.to_uint64(),
    8,
    (4 * w).to_uint64(),
    space,
    0x2006,
  )
  release(space)
  guard ctx != 0 else { fail("Cannot create the drawing surface") }
  { canvas, ctx, fonts: Map([]), }
}

///|
fn Paint::close(p : Paint) -> Unit {
  for _, font in p.fonts {
    release(font)
  }
  release(p.ctx)
}

///|
fn Paint::font(p : Paint, size : Int32, strong : Bool) -> UInt64 {
  let key = (size, strong)
  if p.fonts.get(key) is Some(handle) {
    return handle
  }
  let name = if size < 0 {
    if strong {
      "HelveticaNeue-Bold"
    } else {
      "HelveticaNeue"
    }
  } else if strong {
    "PingFangSC-Semibold"
  } else {
    "PingFangSC-Regular"
  }
  let str = cf_string(0, name, name.length().to_int64())
  let handle = make_font(str, size.abs().to_double(), 0)
  release(str)
  p.fonts[key] = handle
  handle
}

///|
fn Paint::text(
  p : Paint,
  x : Int32,
  baseline : Int32,
  text : String,
  color : Int32,
  size~ : Int32 = 13,
  strong~ : Bool = false,
  center~ : Bool = false,
  limit~ : Int32 = 1024,
) -> Unit {
  let n = text.length().min(512)
  if n == 0 {
    return
  }
  let font = p.font(
    if text.all(c => c.to_int() < 0x3000) {
      -size
    } else {
      size
    },
    strong,
  )
  let glyphs : FixedArray[UInt16] = FixedArray::make(n, 0)
  ignore(map_glyphs(font, text, glyphs, n.to_int64()))
  let pos = FixedArray::make(n * 2, 0.0)
  let width = advances(font, 0, glyphs, pos, n.to_int64())
  let mut cursor = x.to_double() - (if center { width * 0.5 } else { 0.0 })
  let mut count = 0
  for i in 0..<n {
    let dx = pos[2 * i]
    if cursor + dx > (x + limit).to_double() {
      break
    }
    pos[2 * i] = cursor
    pos[2 * i + 1] = (p.canvas.height - baseline).to_double()
    cursor += dx
    count += 1
  }
  fn channel(k : Int32) {
    (color >> k).land(255).to_double() / 255
  }
  ink(p.ctx, channel(16), channel(8), channel(0), 1)
  draw_font(font, glyphs, pos, count.to_int64(), p.ctx)
}

///|
fn Paint::rect(
  p : Paint,
  x : Int32,
  y : Int32,
  w : Int32,
  h : Int32,
  color : Int32,
  r~ : Int32 = 0,
) -> Unit {
  let c = p.canvas
  for j in y.max(0)..<(y + h).min(c.height) {
    let d = (j - y).min(y + h - 1 - j)
    let off = if d >= r {
      0
    } else {
      let dy = (r - d).to_double() - 0.5
      (r.to_double() - (r.to_double() * r.to_double() - dy * dy).sqrt())
      .round()
      .to_int()
    }
    let start = j * c.width
    for i in (x + off).max(0)..<(x + w - off).min(c.width) {
      c.colors[start + i] = color
    }
  }
}

///|
fn Paint::line(
  p : Paint,
  x : Int32,
  y : Int32,
  u : Int32,
  w : Int32,
  color : Int32,
  thickness~ : Int32 = 1,
) -> Unit {
  let n = (x - u).abs().max((y - w).abs()).max(1)
  for i in 0..<=n {
    p.rect(
      x + (u - x) * i / n,
      y + (w - y) * i / n,
      thickness,
      thickness,
      color,
    )
  }
}
