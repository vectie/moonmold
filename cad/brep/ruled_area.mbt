///|
// Integrate along each ruling from its first rail to the UV trim.
// Green's theorem gives +H dv for U rulings and -H du for V rulings.
// Keeping the known p-curve avoids projecting the edge onto the wrong
// turn of a folded support. The ruling has just one knot interval.
fn ruled_area(
  s : @nurbs.Surface,
  loops : Array[Array[@nurbs.Curve]],
) -> Double raise {
  let along_u = s.net.length() == 2
  let axis = if along_u { v(0, 1, 0) } else { v(1, 0, 0) }
  let knots = if along_u { s.v.breaks() } else { s.u.breaks() }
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
    guard depth < 15 else { fail("Unresolved ruling integral") }
    let m = (a + b) / 2
    integral(f, a, m, depth + 1) + integral(f, m, b, depth + 1)
  }
  let mut area = 0.0
  for loop_ in loops {
    for edge in loop_ {
      let c = Curve::Rational(edge, 0, 1)
      let stops = edge.basis.breaks() + trim_stations(c, axis, knots)
      stops.sort()
      fn strip(t : Double) -> Double raise {
        let j = edge.at(t)
        let d = if along_u { j.tangent.y } else { -j.tangent.x }
        if d == 0 {
          return 0
        }
        fn density(r : Double) -> Double raise {
          let (_, n) = if along_u {
            s.area_sample(r, j.point.y)
          } else {
            s.area_sample(j.point.x, r)
          }
          let h = n.length()
          guard h > 1.0e-14 else { fail("Singular ruled surface") }
          h
        }
        d * integral(density, 0, if along_u { j.point.x } else { j.point.y }, 0)
      }
      for i in 1..<stops.length() {
        if stops[i] > stops[i - 1] {
          area += integral(strip, stops[i - 1], stops[i], 0)
        }
      }
    }
  }
  guard area > 0 else { fail("Empty ruled face") }
  area
}
