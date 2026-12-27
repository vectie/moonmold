///|
// Exact conversion for unweighted spans of degree at most three.
// Keep rational and higher-degree trims in their native basis.
fn spline_trace(c : @nurbs.Curve) -> Curve raise {
  let mut cubic = c
  while cubic.basis.degree < 3 {
    cubic = cubic.elevate()
  }
  let poles = [c.poles[0].point]
  for (_, _, span) in cubic.spans(0, 1) {
    guard span is [_, p, q, b] else { fail("Expected a cubic span") }
    poles.append([p.point, q.point, b.point])
  }
  match poles {
    [a, b, d, e] => Bezier(a, b, d, e)
    _ => Trace(poles)
  }
}
