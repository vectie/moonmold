///|
/// The UV coordinates follow Edge.faces order. Each is a point in
/// its face chart with z = 0. Distance is measured after lifting.
#derive(ToJson)
pub struct TrimSample {
  parameter : Double
  point : Vec
  uv : Array[Vec]
  residual_mm : Double
}

///|
/// Evaluate both p-curves at the same oriented edge parameter.
///
/// ```mbt check
/// test {
///   let b = @brep.block("stock", 4, 5, 6).body()
///   let sample = b.trim_sample(0, 0.5)
///   assert_eq(sample.uv.length(), 2)
///   assert_true(sample.residual_mm < 1.0e-7)
/// }
/// ```
pub fn Body::trim_sample(
  b : Body,
  index : Int32,
  parameter : Double,
) -> TrimSample raise {
  guard index >= 0 &&
    index < b.edges.length() &&
    parameter >= 0 &&
    parameter <= 1 else {
    fail("Invalid trim sample")
  }
  let edge = b.edges[index]
  let point = edge.curve.at(parameter)
  let mut residual_mm = 0.0
  let uv = edge.faces.map(i => {
    let domain = b.patch(b.faces[i]).domain()
    let q = domain.uv(point)
    let error = point.sub(domain.point(q)).length()
    guard error <= EPS else { fail("Trim sample off support") }
    residual_mm = residual_mm.max(error)
    q
  })
  { parameter, point, uv, residual_mm, }
}
