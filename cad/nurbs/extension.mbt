///|
fn Curve::continued(c : Curve, delta : Double) -> Curve raise {
  let rows = c.spans(-delta, 1 + delta)
  let degree = c.basis.degree
  let knots = Array::make(degree + 1, 0.0)
  let poles = [rows[0].2[0]]
  for (_, stop, row) in rows {
    poles.append(row[1:].to_owned())
    knots.append(Array::make(degree, stop))
  }
  knots.push(1)
  curve(basis(degree, knots), poles)
}

///|
/// Continue the end spans in homogeneous coordinates and normalize
/// the expanded domain. Reject a non-positive extrapolated weight.
///
/// ```mbt check
/// test {
///   let f : (@nurbs.Surface, Double) -> @nurbs.Surface raise = @nurbs.Surface::extended
///   ignore(f)
/// }
/// ```
pub fn Surface::extended(s : Surface, delta : Double) -> Surface raise {
  guard delta > 0 && delta.is_finite() else {
    fail("Expected a positive continuation interval")
  }
  fn along(net : Surface) -> Surface raise {
    let rows = net.net.map(poles => curve(net.v, poles).continued(delta))
    surface(net.u, rows[0].basis, rows.map(row => row.poles))
  }
  along(along(s).transpose()).transpose()
}
