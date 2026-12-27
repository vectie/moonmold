///|
fn dot_row(x : Array[Double], y : Array[Double]) -> Double {
  let mut total = 0.0
  for i, v in x {
    total += v * y[i]
  }
  total
}

///|
/// Orthogonalize a rectangular Jacobian in place. Each residual has
/// one row of the given width. The minimum-length step leaves free
/// directions alone. Only use the redundancy report at convergence.
///
/// ```mbt check
/// test {
///   let (step, _, free) = @sketch.project_rows([[1, 0]], [-4], 2)
///   assert_eq(step, [4.0, 0.0])
///   assert_eq(free, 1)
/// }
/// ```
pub fn project_rows(
  rows : Array[Array[Double]],
  errors : Array[Double],
  width : Int32,
) -> (Array[Double], Array[Int32], Int32) {
  let basis : Array[Array[Double]] = []
  let redundant = []
  let delta = Array::make(width, 0.0)
  for i, row in rows {
    let rhs = -errors[i] - dot_row(delta, row)
    for _ in 0..<2 {
      for b in basis {
        let coeff = dot_row(row, b)
        for j, x in b {
          row[j] -= coeff * x
        }
      }
    }
    let norm = dot_row(row, row).sqrt()
    if norm <= 0.0000001 {
      redundant.push(i + 1)
      continue
    }
    for j in 0..<width {
      row[j] /= norm
      delta[j] += row[j] * rhs / norm
    }
    basis.push(row)
  }
  (delta, redundant, width - basis.length())
}
