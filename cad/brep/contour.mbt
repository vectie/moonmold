///|
// Polynomial in two bounded coordinates, in tensor Bernstein form.
// The convex hull excludes empty cells. A strict derivative sign in
// either direction certifies a single-valued graph in that cell.
priv struct Net(Array[Array[Double]])

///|
fn choose(n : Int32, k : Int32) -> Double {
  let mut c = 1.0
  for i in 0..<k {
    c = c * (n - i).to_double() / (i + 1).to_double()
  }
  c
}

///|
fn Net::from_power(p : Poly, stride : Int32) -> Net {
  let m = stride - 1
  let n = (p.0.length() - 1) / stride
  let rows = Array::makei(n + 1, j => {
    Array::makei(m + 1, i => {
      let mut x = 0.0
      for k in 0..<=i {
        x += p.0.get(j * stride + k).unwrap_or(0.0) *
          choose(i, k) /
          choose(m, k)
      }
      x
    })
  })
  Net(
    Array::makei(n + 1, j => {
      Array::makei(m + 1, i => {
        let mut y = 0.0
        for k in 0..<=j {
          y += rows[k][i] * choose(j, k) / choose(n, k)
        }
        y
      })
    }),
  )
}

///|
fn Net::transpose(a : Net) -> Net {
  Net(Array::makei(a.0[0].length(), i => a.0.map(r => r[i])))
}

///|
fn Net::halves(a : Net) -> Array[Net] {
  let left = []
  let right = []
  for row in a.0 {
    let v = row.copy()
    let x = [v[0]]
    let y = [v[v.length() - 1]]
    for i in 1..<v.length() {
      for j in 0..<(v.length() - i) {
        v[j] = (v[j] + v[j + 1]) * 0.5
      }
      x.push(v[0])
      y.push(v[v.length() - i - 1])
    }
    left.push(x)
    right.push(y.rev())
  }
  [Net(left), Net(right)]
}

///|
fn Net::monotone(a : Net, tol : Double) -> Bool {
  let mut pos = true
  let mut neg = true
  for i in 1..<a.0.length() {
    for j, x in a.0[i] {
      let d = x - a.0[i - 1][j]
      if d <= tol {
        pos = false
      }
      if d >= -tol {
        neg = false
      }
    }
  }
  a.0.length() > 1 && (pos || neg)
}

///|
fn power(row : Array[Double]) -> Poly {
  let n = row.length() - 1
  let v = row.copy()
  let coeff = [row[0]]
  for i in 1..<=n {
    for j in 0..<(row.length() - i) {
      v[j] = v[j + 1] - v[j]
    }
    coeff.push(v[0] * choose(n, i))
  }
  Poly(coeff)
}

///|
fn Net::graphs(
  net : Net,
  tol : Double,
  emit : ((Double) -> Vec) -> Unit raise,
) -> Unit raise {
  let rows = net.0.map(power)
  let first = rows[0]
  let last = rows[rows.length() - 1]
  let stops = [0.0, 1.0] + first.roots() + last.roots()
  stops.sort()
  for i in 1..<stops.length() {
    let a = stops[i - 1]
    let b = stops[i]
    if b - a < 1.0e-12 {
      continue
    }
    let x = (a + b) / 2
    let u = first.value(x)
    let v0 = last.value(x)
    if u * v0 > 0 && u.abs().min(v0.abs()) > tol {
      continue
    }
    emit(t => {
      let x = a + (b - a) * t
      let coefficients = power(rows.map(r => r.value(x)))
      let mut low = 0.0
      let mut high = 1.0
      for _ in 0..<48 {
        let y = (low + high) / 2
        let w = coefficients.value(y)
        if (w < 0) == (u < v0) {
          low = y
        } else {
          high = y
        }
      }
      v(x, (low + high) / 2, 0)
    })
  }
}

///|
// Encode u^i v^j at i + stride*j. The stride exceeds the highest
// possible u degree of the composed implicit equation. Thus the same
// homogeneous polynomial operations used for trim roots apply here.
priv struct Tile {
  path : Path
  stride : Int32
  eval : (Double, Double) -> Vec
}

///|
fn Tile::contours(
  tile : Tile,
  s : Surface,
  pair : Pair,
  parts : Array[Curve],
) -> Unit raise {
  let equation = s.implicit(tile.path)
  let root = Net::from_power(equation, tile.stride)
  let mut scale = 0.0
  for row in root.0 {
    for x in row {
      scale = scale.max(x.abs())
    }
  }
  guard scale > 1.0e-14 else { fail("Coincident parameter patches") }
  let tol = scale * 1.0e-13
  let mut remaining = 8192
  fn visit(net : Net, x : Double, y : Double, size : Double) -> Unit raise {
    remaining -= 1
    guard remaining >= 0 else { fail("Unresolved contour branches") }
    if net.0.all(r => r.all(x => x > tol)) ||
      net.0.all(r => r.all(x => x < -tol)) {
      return
    }
    let other = net.transpose()
    let swap = !net.monotone(tol)
    if !swap || other.monotone(tol) {
      let graph = if swap { other } else { net }
      graph.graphs(tol, path => {
        fn point(t : Double) {
          let uv = path(t)
          if swap {
            (tile.eval)(x + size * uv.y, y + size * uv.x)
          } else {
            (tile.eval)(x + size * uv.x, y + size * uv.y)
          }
        }
        if near(point(0), point(1)) {
          return
        }
        let c = pair.approximate(point)
        let params = []
        for q in pair.events {
          if c.parameter(q) is Some(t) {
            params.push(t)
          }
        }
        for arc in c.pieces(params) {
          if pair.within(arc.at(0.5)) &&
            !parts.any(r => r.same(arc) || r.same(arc.reverse())) {
            parts.push(arc)
          }
        }
      })
      return
    }
    guard size > 1.0e-7 else { fail("Singular or tangent surface contour") }
    let half = size / 2
    for i, l in net.halves() {
      for j, q in l.transpose().halves() {
        visit(
          q.transpose(),
          x + i.to_double() * half,
          y + j.to_double() * half,
          half,
        )
      }
    }
  }
  visit(root, 0, 0, 1)
}

///|
fn Pair::wall(pair : Pair, wall : Domain, s : Surface) -> Array[Curve] raise {
  guard wall.patch.surface is Extrusion(c, z) && c is Bezier(a, b, d, e) else {
    fail("Expected a cubic wall")
  }
  let mut lo = 1.0e50
  let mut hi = -1.0e50
  for curve in wall.patch.loops[0] {
    for t in curve.extrema(z) {
      let h = curve.at(t).sub(a).dot(z)
      lo = lo.min(h)
      hi = hi.max(h)
    }
  }
  let stride = 13
  if s is Spline(_) {
    // The wall chart has a finite range even when the extrusion
    // support is unbounded. Preserve the original cubic parameters
    // and use the same trim events as the neighbouring faces.
    fn edge(h : Double) -> @nurbs.Curve raise {
      @nurbs.curve(
        @nurbs.bezier(3),
        [a, b, d, e].map(p => { point: p.add(z.scale(h)), weight: 1, }),
      )
    }
    return pair.freeform(@nurbs.ruled(edge(lo), edge(hi)).transpose(), s)
  }
  let coeff = Array::make(stride + 1, v(0, 0, 0))
  coeff[0] = a.add(z.scale(lo))
  coeff[1] = b.sub(a).scale(3)
  coeff[2] = d.sub(b).scale(3).sub(coeff[1])
  coeff[3] = e.sub(a).sub(coeff[1]).sub(coeff[2])
  coeff[stride] = z.scale(hi - lo)
  let tile : Tile = {
    stride,
    path: { coeff, weight: Poly([1]), },
    eval: (u, h) => c.at(u).add(z.scale(lo + h * (hi - lo))),
  }
  let parts = []
  tile.contours(s, pair, parts)
  pair.connect(parts)
}

///|
fn Pair::ring(
  pair : Pair,
  f : Frame,
  r : Double,
  t : Double,
  s : Surface,
) -> Array[Curve] raise {
  let parts = []
  // Each chart is the product of two rational quarter turns. No poles.
  let stride = 9
  for x in [f.x, f.y, f.x.scale(-1), f.y.scale(-1)] {
    let y = f.z.cross(x)
    for i in 0..<4 {
      let coeff = Array::make(2 * stride + 3, v(0, 0, 0))
      let weights = Array::make(coeff.length(), 0.0)
      let cos = [1.0, 0, -1, 0][i]
      let sin = [0.0, 1, 0, -1][i]
      let a = [cos, -2 * sin, -cos]
      let b = [sin, 2 * cos, -sin]
      let w = [1.0, 0, 1]
      for j in 0..<3 {
        for k, u in [x, y.scale(2), x.scale(-1)] {
          let index = j * stride + k
          weights[index] = w[j] * w[k]
          coeff[index] = f.origin
            .scale(weights[index])
            .add(u.scale(r * w[j] + t * a[j]))
            .add(f.z.scale(w[k] * t * b[j]))
        }
      }
      let tile : Tile = {
        stride,
        path: { coeff, weight: Poly(weights), },
        eval: (u, h) => {
          let az = 2.0 * @math.atan(u)
          let beta = i.to_double() * @math.PI / 2 + 2 * @math.atan(h)
          let radial = x.scale(@math.cos(az)).add(y.scale(@math.sin(az)))
          f.origin
          .add(radial.scale(r + t * @math.cos(beta)))
          .add(f.z.scale(t * @math.sin(beta)))
        },
      }
      tile.contours(s, pair, parts)
    }
  }
  pair.connect(parts)
}
