///|
#derive(Debug, Eq, Hash, ToJson, FromJson)
pub(all) struct Vec {
  x : Double
  y : Double
  z : Double
}

///|
pub fn v(x : Double, y : Double, z : Double) -> Vec {
  { x, y, z, }
}

///|
pub fn Vec::add(a : Vec, b : Vec) -> Vec {
  v(a.x + b.x, a.y + b.y, a.z + b.z)
}

///|
pub fn Vec::sub(a : Vec, b : Vec) -> Vec {
  v(a.x - b.x, a.y - b.y, a.z - b.z)
}

///|
pub fn Vec::scale(a : Vec, s : Double) -> Vec {
  v(a.x * s, a.y * s, a.z * s)
}

///|
pub fn Vec::dot(a : Vec, b : Vec) -> Double {
  a.x * b.x + a.y * b.y + a.z * b.z
}

///|
pub fn Vec::cross(a : Vec, b : Vec) -> Vec {
  v(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x)
}

///|
pub fn Vec::length(a : Vec) -> Double {
  a.dot(a).sqrt()
}

///|
pub fn Vec::unit(a : Vec) -> Vec {
  a.scale(1.0 / a.length())
}

///|
#derive(Debug, Eq, Hash, ToJson, FromJson)
pub(all) struct Frame {
  x : Vec
  y : Vec
  z : Vec
  origin : Vec
}

///|
pub fn identity() -> Frame {
  { x: v(1, 0, 0), y: v(0, 1, 0), z: v(0, 0, 1), origin: v(0, 0, 0), }
}

///|
pub fn translation(p : Vec) -> Frame {
  { ..identity(), origin: p, }
}

///|
pub fn Frame::direction(f : Frame, p : Vec) -> Vec {
  f.x.scale(p.x).add(f.y.scale(p.y)).add(f.z.scale(p.z))
}

///|
pub fn Frame::point(f : Frame, p : Vec) -> Vec {
  f.direction(p).add(f.origin)
}

///|
pub fn Frame::then(a : Frame, b : Frame) -> Frame {
  {
    x: a.direction(b.x),
    y: a.direction(b.y),
    z: a.direction(b.z),
    origin: a.point(b.origin),
  }
}

///|
pub fn Frame::inverse(f : Frame) -> Frame {
  let r = {
    x: v(f.x.x, f.y.x, f.z.x),
    y: v(f.x.y, f.y.y, f.z.y),
    z: v(f.x.z, f.y.z, f.z.z),
    origin: v(0, 0, 0),
  }
  { ..r, origin: r.direction(f.origin).scale(-1), }
}

///|
pub fn rx(a : Double) -> Frame {
  let c = @math.cos(a * @math.PI / 180)
  let s = @math.sin(a * @math.PI / 180)
  { ..identity(), y: v(0, c, s), z: v(0, -s, c), }
}

///|
pub fn ry(a : Double) -> Frame {
  let c = @math.cos(a * @math.PI / 180)
  let s = @math.sin(a * @math.PI / 180)
  { ..identity(), x: v(c, 0, -s), z: v(s, 0, c), }
}

///|
pub fn rz(a : Double) -> Frame {
  let c = @math.cos(a * @math.PI / 180)
  let s = @math.sin(a * @math.PI / 180)
  { ..identity(), x: v(c, s, 0), y: v(-s, c, 0), }
}

///|
pub fn mirror_y() -> Frame {
  { ..identity(), y: v(0, -1, 0), }
}

///|
fn require(ok : Bool) -> Unit {
  if !ok {
    abort("invalid solid dimensions")
  }
}

///|
fn minimum(a : Double, b : Double) -> Double {
  if a < b {
    a
  } else {
    b
  }
}

///|
fn maximum(a : Double, b : Double) -> Double {
  if a > b {
    a
  } else {
    b
  }
}
