///|
priv struct Budget {
  mut remaining : Int32
}

///|
fn finite(n : Double) -> Bool {
  n.abs() <= 10000
}

///|
fn positive(n : Double) -> Bool {
  n > 0 && finite(n)
}

///|
fn vector(p : @solid.Vec) -> Bool {
  finite(p.x) && finite(p.y) && finite(p.z)
}

///|
fn frame(f : @solid.Frame) -> Bool {
  vector(f.origin) &&
  (f.x.length() - 1).abs() < 0.0000001 &&
  (f.y.length() - 1).abs() < 0.0000001 &&
  (f.z.length() - 1).abs() < 0.0000001 &&
  f.x.dot(f.y).abs() < 0.0000001 &&
  f.y.dot(f.z).abs() < 0.0000001 &&
  f.z.dot(f.x).abs() < 0.0000001
}

///|
fn Shape::bounded(s : Shape, depth : Int32, budget : Budget) -> Bool {
  budget.remaining -= 1
  if depth > 64 || budget.remaining < 0 {
    return false
  }
  match s {
    Box(x, y, z) => positive(x) && positive(y) && positive(z)
    Cylinder(d1, d2, h, n) =>
      positive(d1) && positive(d2) && positive(h) && n >= 3 && n <= 1024
    Rounded(w, d, h, r) =>
      positive(w) &&
      positive(d) &&
      positive(h) &&
      positive(r) &&
      r * 2 <= w &&
      r * 2 <= d
    Capsule(a, b, d, h) =>
      vector(a) &&
      vector(b) &&
      positive(d) &&
      positive(h) &&
      a.z.abs() < 0.0000001 &&
      b.z.abs() < 0.0000001
    Hull(points, h) =>
      points.length() >= 3 &&
      points.length() <= 1024 &&
      positive(h) &&
      points.all(p => vector(p) && p.z.abs() < 0.0000001)
    Rod(a, b, d) =>
      vector(a) && vector(b) && a.sub(b).length() > 0.00000001 && positive(d)
    Join(parts) =>
      parts.length() <= 1024 && parts.all(p => p.bounded(depth + 1, budget))
    Cut(base, tools) =>
      tools.length() <= 1024 &&
      base.bounded(depth + 1, budget) &&
      tools.all(p => p.bounded(depth + 1, budget))
    Transform(f, child) => frame(f) && child.bounded(depth + 1, budget)
  }
}

///|
pub fn Shape::valid(s : Shape) -> Bool {
  s.bounded(0, { remaining: 20000, })
}
