///|
// The blossom of (x - h)^r at a control address is the average
// product over r distinct local knots. This also handles refinement
// and degree elevation without fitting samples.
fn shifted_moments(
  b : @nurbs.Basis,
  i : Int32,
  h : Double,
) -> (Double, Double, Double) {
  let mut a = 0.0
  let mut q = 0.0
  let mut c = 0.0
  for j in 1..<=b.degree {
    let x = b.knots[i + j] - h
    c += q * x
    q += a * x
    a += x
  }
  (
    a / b.degree.to_double(),
    q / choose(b.degree, 2),
    if b.degree >= 3 {
      c / choose(b.degree, 3)
    } else {
      0.0
    },
  )
}

///|
// A cusp is a double point with one tangent. In coordinates relative
// to the tip, F/A = (y - slope*x)^2 + C(x,y), with C homogeneous
// cubic. Put the stronger second derivative on the v axis.
priv struct CubicCusp {
  tip : Vec
  slope : Double
  cubic : Array[Double]
  positive : Bool
}

///|
// Recover a candidate power polynomial from end values and end
// derivatives. The blossom check below rejects higher terms or
// changes hidden behind interior knots.
fn end_cubic(axis : @nurbs.Basis, row : Array[Double]) -> Array[Double] {
  let n = row.length() - 1
  let d = axis.degree.to_double()
  let a = (row[1] - row[0]) * d / axis.knots[axis.degree + 1]
  let b = (row[n] - row[n - 1]) * d / (1.0 - axis.knots[n])
  let h = row[n] - row[0]
  [row[0], a, 3.0 * h - 2.0 * a - b, a + b - 2.0 * h]
}

///|
// The discriminant in v has a root of multiplicity at least three
// at an ordinary cusp. Its second derivative supplies candidate
// abscissas, including the case of a quadratic in v.
fn cusp_candidates(p : Array[Poly]) -> Array[Vec] {
  let a = p[3].0[0]
  let b = p[2]
  let c = p[1]
  let d = p[0]
  let disc = b
    .square()
    .times(c.square().plus(b.times(d).scale(-4)))
    .plus(b.times(c).times(d).scale(18.0 * a))
    .plus(c.square().times(c).scale(-4.0 * a))
    .plus(d.square().scale(-27.0 * a * a))
  let out = []
  for x in disc.diff().diff().roots() {
    let dy = Poly([c.value(x), 2.0 * b.value(x), 3.0 * a])
    for y in dy.roots() {
      out.push(v(x, y, 0))
    }
  }
  out
}

///|
// The quadratic and cubic terms must account for the entire signed
// homogeneous gap. Compare in model units, independent of weight scale.
fn CubicCusp::matches(c : CubicCusp, s : @nurbs.Surface, a : Double) -> Bool {
  let vs = Array::makei(s.net[0].length(), j => shifted_moments(s.v, j, c.tip.y))
  let w = s.net[0][0].weight
  for i, row in s.net {
    let (x, x2, x3) = shifted_moments(s.u, i, c.tip.x)
    for j, p in row {
      let (y, y2, y3) = vs[j]
      let gap = y2 -
        2.0 * c.slope * x * y +
        c.slope * c.slope * x2 +
        c.cubic[0] * x3 +
        c.cubic[1] * x2 * y +
        c.cubic[2] * x * y2 +
        c.cubic[3] * y3
      guard (gap * a * (w / p.weight) - p.point.z).abs() <= 1.0e-12 else {
        return false
      }
    }
  }
  true
}

///|
fn cubic_cusp(s : @nurbs.Surface) -> CubicCusp? {
  guard s.u.degree >= 2 && s.v.degree >= 2 else { return None }
  let w = s.net[0][0].weight
  let rows = s.net.map(row => {
    end_cubic(s.v, row.map(p => p.point.z * (p.weight / w)))
  })
  let p = Array::makei(4, j => {
    let coeff = end_cubic(s.u, rows.map(row => row[j]))
    Poly(Array::makei(4 - j, i => coeff[i]))
  })
  for tip in cusp_candidates(p) {
    let x = tip.x
    let y = tip.y
    let a = p[2].value(x) + 3.0 * p[3].0[0] * y
    guard a.abs() > 1.0e-12 && x > 0 && x < 1 && y > 0 && y < 1 else {
      continue
    }
    let slope = -(p[1].diff().value(x) / 2 + p[2].0[1] * y) / a
    guard slope.abs() <= 1.0 + 1.0e-10 else { continue }
    let cubic = Array::makei(4, i => p[i].0[3 - i] / a)
    // A common tangent factor would give a line component.
    guard Poly(cubic).value(slope).abs() > 1.0e-12 else { continue }
    let c : CubicCusp = { tip, slope, cubic, positive: a > 0, }
    if c.matches(s, a) {
      return Some(c)
    }
  }
  None
}

///|
// Each line through the double point has just one further
// intersection. In increasing projective angle the tangent agrees
// with (F_v,-F_u) when A is positive. No normal at the tip is needed.
fn CubicCusp::sector(c : CubicCusp, start : Vec, end : Vec) -> Array[Vec] {
  let x = [start.x, end.x]
  let y = [start.y, end.y]
  let linear = [start.y - c.slope * start.x, end.y - c.slope * end.x]
  let square = bernstein_product(linear, linear)
  let dx = bernstein_product(x, square)
  let dy = bernstein_product(y, square)
  let xx = bernstein_product(x, x)
  let yy = bernstein_product(y, y)
  let terms = [
    bernstein_product(x, xx),
    bernstein_product(y, xx),
    bernstein_product(x, yy),
    bernstein_product(y, yy),
  ]
  Array::makei(4, i => {
    let mut w = 0.0
    for j, coeff in c.cubic {
      w += coeff * terms[j][i]
    }
    v(c.tip.x * w - dx[i], c.tip.y * w - dy[i], w)
  })
}

///|
// Subdivide homogeneous controls until every retained weight has
// one sign. Keep internal joins in the basis, not as new face edges.
fn cusp_span(h : Array[Vec]) -> @nurbs.Curve raise {
  let knots = [0.0]
  let poles = []
  let scale = 1.0 / h[0].z
  fn emit(
    row : Array[Vec],
    lo : Double,
    hi : Double,
    depth : Int32,
  ) -> Unit raise {
    if row.all(p => p.z * scale > 0) {
      for i, p in row {
        if i > 0 || poles.is_empty() {
          poles.push(@nurbs.Pole::{
            point: v(p.x / p.z, p.y / p.z, 0),
            weight: p.z * scale,
          })
        }
      }
      knots.append([lo, lo, lo])
      return
    }
    guard depth < 24 else { fail("Unresolved cusp weight") }
    let a = row[0].add(row[1]).scale(0.5)
    let b = row[1].add(row[2]).scale(0.5)
    let d = row[2].add(row[3]).scale(0.5)
    let l = a.add(b).scale(0.5)
    let r = b.add(d).scale(0.5)
    let m = l.add(r).scale(0.5)
    let mid = (lo + hi) / 2
    emit([row[0], a, l, m], lo, mid, depth + 1)
    emit([m, r, d, row[3]], mid, hi, depth + 1)
  }
  emit(h, 0, 1, 0)
  knots.append([1.0, 1, 1, 1])
  @nurbs.curve(@nurbs.basis(3, knots), poles)
}

///|
// Every entry or exit appears on one of the four support walls.
// Sort unoriented lines modulo pi. An interior point determines
// which sectors lie in the rectangle since all wall hits are known.
fn CubicCusp::paths(
  c : CubicCusp,
  s : @nurbs.Surface,
) -> Array[@nurbs.Curve] raise {
  let angles = []
  for i, net in [s, s.transpose()] {
    for x in [0.0, 1] {
      for (lo, hi, row) in net.iso(x).spans(0, 1) {
        for t in homogeneous_span(row).dot(v(0, 0, 1)).roots() {
          let y = lo + (hi - lo) * t
          let q = if i == 0 { v(x, y, 0) } else { v(y, x, 0) }
          let d = q.sub(c.tip)
          let angle = @math.atan2(d.y, d.x)
          let a = if angle < 0 { angle + @math.PI } else { angle }
          if !angles.any(b => @math.sin(a - b).abs() < 1.0e-12) {
            angles.push(a)
          }
        }
      }
    }
  }
  guard angles.length() >= 2 else { fail("Missing cusp wall crossings") }
  angles.sort()
  angles.push(angles[0] + @math.PI)
  let paths = []
  fn ray(t : Double) {
    v(@math.cos(t), @math.sin(t), 0)
  }
  for i in 1..<angles.length() {
    let h = c.sector(ray(angles[i - 1]), ray(angles[i]))
    let p = h[0].add(h[3]).add(h[1].add(h[2]).scale(3))
    if p.z != 0 &&
      p.x / p.z > 0 &&
      p.x / p.z < 1 &&
      p.y / p.z > 0 &&
      p.y / p.z < 1 {
      paths.push(cusp_span(h))
    }
  }
  guard !paths.is_empty() else { fail("Missing cusp branch") }
  paths
}
