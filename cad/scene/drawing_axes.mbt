///|
priv suberror AxisIssue {
  AxisIssue(String)
}

///|
// Keep every patch of a datum cylinder together. The first member
// identifies the feature even when two controls pick opposite seams.
priv struct ControlAxis {
  datums : Array[Array[Int32]]
  frame : @solid.Frame
  kind : String
  position : Vec?
}

///|
fn datum_plane(face : @brep.Face) -> (Vec, Vec) raise {
  guard plane_direction(face) is Some(plane) else { raise AxisIssue("frame") }
  let (point, normal) = match face.surface {
    Plane(o, _) => (o, plane)
    Spline(s) => {
      let f = s.at(0.5, 0.5)
      let n = f.normal() catch { _ => raise AxisIssue("frame") }
      (f.point, if plane.dot(n) < 0 { plane.scale(-1) } else { plane })
    }
    _ => raise AxisIssue("frame")
  }
  (point, if face.positive { normal } else { normal.scale(-1) })
}

///|
// Z follows the primary face, X points into the part from the
// secondary plane. The tertiary fixes the last translation along Y.
// Translate relative to A to avoid cancellation far from world zero.
fn position_axis(
  body : @brep.Body,
  target : Int32,
  primary : Int32,
  secondary : Int32,
  tertiary : Int32,
) -> ControlAxis raise {
  guard body.faces[target].surface is Cylinder(axis, _) else {
    raise AxisIssue("cylinder")
  }
  let (a, z) = datum_plane(body.faces[primary])
  let (b, n) = datum_plane(body.faces[secondary])
  let (c, m) = datum_plane(body.faces[tertiary])
  guard n.dot(z).abs() <= 1.0e-10 &&
    m.dot(z).abs() <= 1.0e-10 &&
    n.dot(m).abs() <= 1.0e-10 else {
    raise AxisIssue("frame")
  }
  guard axis.z.cross(z).length() <= 1.0e-10 else {
    raise AxisIssue("alignment")
  }
  let y = n.cross(z).unit()
  let x = y.cross(z)
  let dx = b.sub(a).dot(n) / x.dot(n)
  let dy = c.sub(a).sub(x.scale(dx)).dot(m) / y.dot(m)
  let origin = a.add(x.scale(dx)).add(y.scale(dy))
  let d = axis.origin.sub(origin)
  let p = d.sub(axis.z.scale(d.dot(z) / axis.z.dot(z)))
  {
    datums: [[primary], [secondary], [tertiary]],
    frame: { x, y, z, origin, },
    kind: "diametrical",
    position: Some(v(p.dot(x), p.dot(y), 0)),
  }
}

///|
fn resolve_axis(
  body : @brep.Body,
  target : Int32,
  control : SurfaceControl,
) -> ControlAxis raise {
  guard control.datum is Some(d) else { raise AxisIssue("datum") }
  let j = body.locate("part", d)
  if control.rule is Position(basic) {
    let info = position_axis(
      body,
      target,
      j,
      body.locate("part", basic.secondary),
      body.locate("part", basic.tertiary),
    )
    guard info.position is Some(q) &&
      q.sub(v(basic.x_mm, basic.y_mm, 0)).length() <= 1.0e-7 else {
      raise AxisIssue("position")
    }
    return info
  }
  let group = cylinder_faces(body, j)
  guard !group.contains(target) &&
    body.faces[group[0]].surface is Cylinder(frame, _) else {
    raise AxisIssue("axis")
  }
  let kind = match body.faces[target].surface {
    Cylinder(g, _) => {
      guard g.z.cross(frame.z).length() <= 1.0e-10 &&
        g.origin.sub(frame.origin).cross(frame.z).length() <= 1.0e-7 else {
        raise AxisIssue("coaxial")
      }
      "radial"
    }
    _ => {
      guard plane_direction(body.faces[target]) is Some(n) &&
        n.cross(frame.z).length() <= 1.0e-10 else {
        raise AxisIssue("runout")
      }
      "axial"
    }
  }
  { datums: [group], frame, kind, position: None, }
}

///|
/// Read signed nominal X and Y in a three-plane frame. Persist both
/// numbers when accepting a position requirement. Never recenter an
/// existing zone automatically after the model changes.
///
/// ```mbt check
/// test {
///   let plan = @json.parse(
///     @fs.read_file_to_string("fixtures/kernel/position.drawings.json"),
///   )
///   let drawing = @scene.drawing_review(plan)
///   let left = drawing.controls[3]
///   guard left.rule is Position(p) else { fail("Expected position") }
///   let xy = drawing.basic_position(
///     "plate",
///     left.face,
///     left.datum.unwrap(),
///     p.secondary,
///     p.tertiary,
///   )
///   assert_eq(xy, (15.0, 27.0))
/// }
/// ```
pub fn DrawingReview::basic_position(
  r : DrawingReview,
  object : String,
  face : @brep.Reference,
  primary : @brep.Reference,
  secondary : @brep.Reference,
  tertiary : @brep.Reference,
) -> (Double, Double) raise {
  guard r.objects.search_by(id => id == object) is Some(i) else {
    fail("Control part")
  }
  let body = r.bodies[i]
  fn locate(key : @brep.Reference) -> Int32 raise {
    guard key.kind is Face && key.occurrence == "part" else {
      fail("Control frame")
    }
    body.locate("part", key)
  }
  let axis = position_axis(
    body,
    locate(face),
    locate(primary),
    locate(secondary),
    locate(tertiary),
  ) catch {
    AxisIssue(reason) => fail("Control " + reason)
    _ => fail("Control frame")
  }
  let p = axis.position.unwrap()
  (p.x, p.y)
}
