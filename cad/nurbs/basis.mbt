///|
using @solid {type Vec, v}

///|
/// Open clamped B-spline basis with a normalized parameter interval.
/// Multiplicities are represented by repeated knots.
#derive(Eq, Hash, ToJson, FromJson)
pub struct Basis {
  degree : Int32
  knots : Array[Double]
}

///|
pub fn Basis::validate(b : Basis, n : Int32) -> Unit raise {
  let p = b.degree
  guard p >= 1 && p < n && b.knots.length() == n + p + 1 else {
    fail("Invalid spline degree or knot count")
  }
  for i, t in b.knots {
    guard (if i <= p {
        t == 0
      } else if i >= n {
        t == 1
      } else {
        t > 0 && t < 1
      }) &&
      (i == 0 || t >= b.knots[i - 1]) &&
      (i <= p || i >= n || t > b.knots[i - p]) else {
      fail("Invalid clamping or knot multiplicity")
    }
  }
}

///|
pub fn basis(degree : Int32, knots : Array[Double]) -> Basis raise {
  let b : Basis = { degree, knots: knots.copy(), }
  b.validate(knots.length() - degree - 1)
  b
}

///|
pub fn bezier(degree : Int32) -> Basis raise {
  guard degree > 0 else { fail("Invalid Bezier degree") }
  basis(degree, Array::make(degree + 1, 0.0) + Array::make(degree + 1, 1.0))
}

///|
pub fn Basis::breaks(b : Basis) -> Array[Double] {
  let out = [0.0]
  for t in b.knots {
    if t > out[out.length() - 1] {
      out.push(t)
    }
  }
  out
}

///|
/// Guaranteed continuity from the basis, irrespective of extra
/// smoothness supplied by a particular control polygon.
pub fn Basis::continuity(b : Basis, t : Double) -> Int32 {
  b.degree - b.knots.filter(x => x == t).length()
}

///|
fn Basis::span(b : Basis, t : Double) -> Int32 {
  let mut lo = b.degree
  let mut hi = b.knots.length() - b.degree - 1
  while hi > lo + 1 {
    let m = (lo + hi) / 2
    if b.knots[m] > t {
      hi = m
    } else {
      lo = m
    }
  }
  lo
}

///|
// Propagate first and second derivatives alongside de Boor coefficients.
// At a multiple knot take the right derivative, except at the final end.
priv struct BasisJet {
  start : Int32
  value : Array[Double]
  first : Array[Double]
  second : Array[Double]
}

///|
fn Basis::jet(b : Basis, t : Double, left~ : Bool = false) -> BasisJet {
  let mut k = b.span(t)
  if left {
    while k > b.degree && t == b.knots[k] {
      k -= 1
    }
  }
  let p = b.degree
  let value = Array::make(p + 1, 0.0)
  let first = Array::make(p + 1, 0.0)
  let second = Array::make(p + 1, 0.0)
  value[p] = 1
  for d in 1..<=p {
    for j in (p - d)..<=p {
      let i = k - p + j
      let mut a = 0.0
      let mut da = 0.0
      let mut dda = 0.0
      if j > p - d {
        let h = b.knots[i + d] - b.knots[i]
        let u = (t - b.knots[i]) / h
        a = value[j] * u
        da = first[j] * u + value[j] / h
        dda = second[j] * u + 2 * first[j] / h
      }
      if j < p {
        let h = b.knots[i + d + 1] - b.knots[i + 1]
        let u = (b.knots[i + d + 1] - t) / h
        a += value[j + 1] * u
        da += first[j + 1] * u - value[j + 1] / h
        dda += second[j + 1] * u - 2 * first[j + 1] / h
      }
      value[j] = a
      first[j] = da
      second[j] = dda
    }
  }
  { start: k - p, value, first, second, }
}
