///|
// The first setback follows an explicitly picked side. Restrict this
// through-cut to a complete convex straight edge between square planes.
fn Design::bevel_pair(
  d : Design,
  id : String,
  body : Json,
  edge : @brep.Reference,
  side : @brep.Reference,
  a : Double,
  b : Double,
) -> Json raise {
  let (solid, i) = d.resolve(edge)
  let (_, j) = d.resolve(side)
  guard edge.occurrence == side.occurrence &&
    edge.kind is Edge &&
    side.kind is Face &&
    solid.edges[i].curve is Line(start, end) &&
    solid.edges[i].faces is [left, right] &&
    (left == j || right == j) &&
    a > 0 &&
    b > 0 else {
    fail("Pick a line edge, its first face and two setbacks")
  }
  let other = if left == j { right } else { left }
  guard solid.faces[j].surface is Plane(_, _) &&
    solid.faces[other].surface is Plane(_, _) else {
    fail("Choose planar sides")
  }
  let x = d.datum(solid.bind(side.occurrence, Face, other)).z.scale(-1)
  let y = d.datum(side).z.scale(-1)
  guard x.dot(y).abs() < 1.0e-7 else { fail("Choose square sides") }
  let z = x.cross(y)
  let h = end.sub(start).length()
  let origin = if z.dot(end.sub(start)) > 0 { start } else { end }
  let frame = @solid.Frame::{ origin, x, y, z, }
  let inv = frame.inverse()
  let vertices = solid.vertices.map(p => inv.point(p))
  guard vertices.all(p => {
    p.x >= -1.0e-7 &&
    p.y >= -1.0e-7 &&
    p.z >= -1.0e-7 &&
    p.z <= h + 1.0e-7 &&
    (p.x + p.y < 1.0e-7 || p.x / a + p.y / b > 1 + 1.0e-7)
  }) else {
    fail("Setbacks cross a vertex or only part of an edge")
  }
  let points = [v(-a, -b, 0), v(2 * a, -b, 0), v(-a, 2 * b, 0)]
  let loop_ = points.mapi((k, p) => {
    ("side-" + k.to_string(), @brep.Curve::Line(p, points[(k + 1) % 3]))
  })
  let tool : Json = [
    "Transform",
    Json(@solid.Frame::{ ..frame, origin: origin.sub(z), }),
    ["Feature", Json(id), ["Extrude", Json(loop_), Json(h + 2)]],
  ]
  ["Cut", body, [tool]]
}

///|
fn path_poses(curve : @nurbs.Curve, count : Int32) -> Array[@solid.Frame] raise {
  let start = curve.at(0)
  guard start.tangent.length() > 1.0e-9 else {
    fail("Missing initial path direction")
  }
  let x = start.tangent.unit()
  let up = if x.z.abs() < 0.9 { v(0, 0, 1) } else { v(0, 1, 0) }
  let y = up.cross(x).unit()
  let initial = @solid.Frame::{ origin: start.point, x, y, z: x.cross(y), }
  let mut frame = initial
  let out = []
  for i in 1..<=count {
    let jet = curve.at(i.to_double() / count.to_double())
    guard jet.tangent.length() > 1.0e-9 else { fail("Undefined path tangent") }
    let tangent = jet.tangent.unit()
    let sum = frame.x.add(tangent)
    guard sum.length() > 1.0e-7 else { fail("Add stations before a reversal") }
    let next = frame.y
      .sub(sum.scale(2 * frame.y.dot(sum) / sum.dot(sum)))
      .unit()
    frame = { origin: jet.point, x: tangent, y: next, z: tangent.cross(next), }
    out.push(frame.then(initial.inverse()))
  }
  out
}
