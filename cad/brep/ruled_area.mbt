///|
// Integral of |p + t(q-p)| on [0,1]. In coordinates along the segment
// this is the primitive of sqrt(x²+h²). Factor the endpoint products
// and use the half-angle identity to avoid subtracting close values.
fn mean_ruling_normal(p : Vec, q : Vec) -> Double raise {
  let d = q.sub(p)
  let len = d.length()
  let sum = p.length() + q.length()
  guard sum > 2.0e-14 else { fail("Singular ruled surface") }
  if len <= 1.0e-12 * sum {
    return sum / 2
  }
  let dir = d.scale(1 / len)
  let x = p.dot(dir)
  let y = q.dot(dir)
  let h = p.cross(dir).length()
  let mid = (x + y) / sum
  let base = sum * (1 + mid * mid) / 4
  if h <= 1.0e-14 * sum {
    return base
  }
  let half_angle = if len < 0.5 * sum {
    @math.atanh(len / sum)
  } else {
    (@math.asinh(y / h) - @math.asinh(x / h)) / 2
  }
  base + h * (h / len) * half_angle
}

///|
// Integrate from the coordinate axis to the known UV trim.
// Green's theorem gives +H dv for U rulings and -H du for V rulings.
// Keeping the known p-curve avoids projecting the edge onto the wrong
// turn of a folded support. On a ruled chart the inner integral is analytic.
fn uv_wire_area(
  s : @nurbs.Surface,
  loops : Array[Array[@nurbs.Curve]],
) -> Double raise {
  let along_u = s.net.length() == 2 ||
    (s.net[0].length() > 2 && s.u.breaks().length() < s.v.breaks().length())
  let axis = if along_u { v(0, 1, 0) } else { v(1, 0, 0) }
  let knots = if along_u { s.v.breaks() } else { s.u.breaks() }
  let rails = if along_u { s } else { s.transpose() }
  let first = rails.iso(0)
  let last = rails.iso(1)
  let ruled = rails.net.length() == 2
  let inner = rails.u.breaks()
  let equal = ruled &&
    first.poles.mapi((i, p) => p.weight == last.poles[i].weight).all(x => x)
  let across = rails.transpose()
  fn integral(
    f : (Double) -> Double raise,
    a : Double,
    b : Double,
    depth : Int32,
  ) -> Double raise {
    fn sum(rule : Array[(Double, Double)]) -> Double raise {
      let mut total = 0.0
      for (k, w) in rule {
        total += w * f(a + (b - a) * k)
      }
      total * (b - a)
    }
    let lo = sum(gl4)
    let hi = sum(gl8)
    if (hi - lo).abs() <= 1.0e-10 * (1 + hi.abs()) {
      return hi
    }
    guard depth < 15 else { fail("Unresolved surface integral") }
    let m = (a + b) / 2
    integral(f, a, m, depth + 1) + integral(f, m, b, depth + 1)
  }
  fn swept(station : Double, r : Double) -> Double raise {
    let mut sum = 0.0
    for i in 1..<inner.length() {
      let start = inner[i - 1]
      let stop = inner[i].min(r)
      if stop <= start {
        break
      }
      sum += integral(
        t => {
          let (_, n) = rails.area_sample(t, station)
          guard n.length() > 1.0e-14 else { fail("Singular trimmed surface") }
          n.length()
        },
        start,
        stop,
        0,
      )
    }
    sum
  }
  let mut area = 0.0
  for loop_ in loops {
    for edge in loop_ {
      let c = Curve::Rational(edge, 0, 1)
      let stops = edge.basis.breaks() + trim_stations(c, axis, knots)
      if !ruled {
        stops.append(trim_stations(c, v(axis.y, axis.x, 0), inner))
      }
      stops.sort()
      fn strip(t : Double) -> Double raise {
        let j = edge.at(t)
        let d = if along_u { j.tangent.y } else { -j.tangent.x }
        if d == 0 {
          return 0
        }
        let (station, r) = if along_u {
          (j.point.y, j.point.x)
        } else {
          (j.point.x, j.point.y)
        }
        if r == 0 {
          return 0
        }
        if !ruled {
          return d * swept(station, r)
        }
        // The position on a rational ruling is a physical fraction f
        // of B-A. The derivative of f along the rail is parallel to the
        // ruling and cancels from the cross product.
        let f = if equal {
          r
        } else {
          let w = across.iso(station).poles
          let b = r * w[1].weight
          b / ((1 - r) * w[0].weight + b)
        }
        let a = first.at(station)
        let b = last.at(station)
        let line = b.point.sub(a.point)
        let normal = line.cross(a.tangent)
        let end = normal.add(line.cross(b.tangent.sub(a.tangent)).scale(f))
        d * f * mean_ruling_normal(normal, end)
      }
      for i in 1..<stops.length() {
        if stops[i] > stops[i - 1] {
          area += integral(strip, stops[i - 1], stops[i], 0)
        }
      }
    }
  }
  guard area > 0 else { fail("Empty trimmed face") }
  area
}
