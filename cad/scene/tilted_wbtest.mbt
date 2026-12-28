///|
// The gap vanishes on the unit circle around (5,4). At (6,4,5.96)
// its tangent is (0,1,0.015). Offset the axis along the common
// perpendicular by one bore radius to obtain exact tangency.
fn inclined_bore(
  offset : Double,
  side : Double,
  tilt : Double,
) -> (Form, Form) raise {
  let (a, b) = drilled_roofs(0.4)
  guard a is Cut(stock, [fixed, Move(_, tool)]) else { fail("Missing bore") }
  let c = (1.0 - tilt * tilt).sqrt()
  let h = 0.015 * tilt
  let normal = v(c, h, -tilt).unit()
  let z = v(tilt, 0, c)
  let origin = v(6 + offset, 4, 5.96)
    .sub(normal.scale(0.6 * side))
    .sub(z.scale(7))
  let frame = @solid.Frame::{ origin, x: v(c, 0, -tilt), y: v(0, 1, 0), z, }
  (Cut(stock, [fixed, Transform(frame, tool)]), b)
}

///|
fn knot_rows(net : @nurbs.Surface, t : Double) -> @nurbs.Surface raise {
  let rows = net.net.map(row => @nurbs.curve(net.v, row).insert(t))
  @nurbs.surface(net.u, rows[0].basis, rows.map(r => r.poles))
}

///|
fn knot_pad(a : Form, u : Double, y : Double) -> Form raise {
  guard a is Feature(id, SplinePad(s)) else { fail("Missing roof") }
  let t = knot_rows(s.transpose(), u).transpose()
  Feature(id, SplinePad(knot_rows(t, y)))
}

///|
fn multi_bore(
  offset : Double,
  side : Double,
  tilt : Double,
) -> (Form, Form) raise {
  let (a, b) = inclined_bore(offset, side, tilt)
  guard a is Cut(first, tools) else { fail("Missing cut") }
  (Cut(knot_pad(first, 0.5, 4.0 / 7), tools), knot_pad(b, 0.32, 0.46))
}

///|
test "an inclined bore at a knot crossing has one vertex and survives STEP" {
  for (side, expected) in [(1.0, 262.15858245123707), (-1.0, 262.2093531985131)] {
    let (a, b) = multi_bore(0, side, 0.28)
    let form = Form::Common(a, b)
    let p = v(6, 4, 5.96)
    let exact = boundary_for(form)
    assert_eq(
      exact.vertices.filter(q => q.sub(p).length() < 1.0e-7).length(),
      1,
    )
    recut_volume(exact, expected)
    recut_volume(boundary_for(Common(b, a)), expected)
    let read = decode_scene(import_step(exported([form])).stringify())
    recut_volume(boundary_for(read.objects[0].shape), expected)
  }
}

///|
test "crossing, clearance and return to a tilted bore contact" {
  let (a, b) = inclined_bore(0, 1, 0.28)
  let warm = compiled([Common(a, b)], None)
  let mut model = warm
  for
    (d, expected) in [
      (-0.001, 262.1586174879707),
      (0.001, 262.15854732220913),
      (0, 262.15858245123707),
    ] {
    let (stock, second) = inclined_bore(d, 1, 0.28)
    model = compiled([Common(stock, second)], Some(model))
    recut_volume(model.exact.boundary(0), expected)
  }
  assert_eq(Json(model.exact.boundary(0)), Json(warm.exact.boundary(0)))
  recut_volume(boundary_for(Join([a, b])), 583.5911083648351)
}

///|
test "a rational multi-span pad retains both intersections after moving the tool" {
  let (a, b) = multi_bore(0.3, 1, 0.28)
  recut_volume(boundary_for(Common(a, b)), 262.1496871187624)
  recut_volume(boundary_for(Cut(a, [b])), 162.70811634449277)
}
