///|
fn Exchange::unit_scale(
  db : Exchange,
  id : Int32,
  depth : Int32,
) -> Double raise {
  guard depth < 4 && db.rows.get(id) is Some(parts) else {
    fail("Invalid STEP length unit")
  }
  for (kind, args) in parts {
    match (kind, args) {
      ("SI_UNIT", [Atom(prefix), Atom(".METRE.")]) =>
        return match prefix {
          "$" => 1000
          ".MILLI." => 1
          ".CENTI." => 10
          ".MICRO." => 0.001
          ".DECI." => 100
          _ => fail("Unsupported STEP metre prefix")
        }
      ("CONVERSION_BASED_UNIT", [_, measure]) => {
        let (k, values) = db.record(measure)
        guard k is ("LENGTH_MEASURE_WITH_UNIT" | "MEASURE_WITH_UNIT") &&
          values is [Typed("LENGTH_MEASURE", [ratio]), Ref(base)] else {
          fail("Invalid STEP conversion")
        }
        return ratio.real() * db.unit_scale(base, depth + 1)
      }
      _ => ()
    }
  }
  fail("Unsupported STEP length unit")
}

///|
fn Exchange::angle_scale(
  db : Exchange,
  id : Int32,
  depth : Int32,
) -> Double raise {
  guard depth < 4 &&
    db.rows.get(id) is Some(parts) &&
    parts.any(p => p.0 == "PLANE_ANGLE_UNIT") else {
    fail("Invalid STEP angle unit")
  }
  for (kind, args) in parts {
    match (kind, args) {
      ("SI_UNIT", [Atom("$"), Atom(".RADIAN.")]) => return 1.0
      ("CONVERSION_BASED_UNIT", [_, measure]) => {
        let (k, values) = db.record(measure)
        guard k is ("PLANE_ANGLE_MEASURE_WITH_UNIT" | "MEASURE_WITH_UNIT") &&
          values is [Typed("PLANE_ANGLE_MEASURE", [ratio]), Ref(base)] &&
          ratio.real() > 0 else {
          fail("Invalid STEP angle conversion")
        }
        return ratio.real() * db.angle_scale(base, depth + 1)
      }
      _ => ()
    }
  }
  fail("Unsupported STEP angle unit")
}

///|
fn Exchange::units(db : Exchange) -> Unit raise {
  let mut mm = 0.0
  let mut radians = 0.0
  for _, rows in db.rows {
    for (name, args) in rows {
      if name == "GLOBAL_UNIT_ASSIGNED_CONTEXT" && args is [Group(units)] {
        for u in units {
          guard db.rows.get(u.id()) is Some(parts) else {
            fail("Missing STEP units")
          }
          if parts.any(p => p.0 == "LENGTH_UNIT") {
            let factor = db.unit_scale(u.id(), 0)
            guard factor > 0 && (mm == 0 || mm == factor) else {
              fail("Mixed STEP length units")
            }
            mm = factor
          }
          if parts.any(p => p.0 == "PLANE_ANGLE_UNIT") {
            let a = db.angle_scale(u.id(), 0)
            guard a.is_finite() && a > 0 && (radians == 0 || radians == a) else {
              fail("Mixed STEP angle units")
            }
            radians = a
          }
        }
      }
    }
  }
  guard mm > 0 else { fail("Missing STEP length unit") }
  db.scale = mm
  db.radians = if radians == 0 { 1 } else { radians }
}

///|
fn Exchange::xyz(
  db : Exchange,
  link : Field,
  kind : String,
) -> @solid.Vec raise {
  guard db.args(link, kind) is [_, Group([x, y, z])] else {
    fail("Expected 3D " + kind)
  }
  @solid.v(x.real(), y.real(), z.real())
}

///|
fn Exchange::point(db : Exchange, link : Field) -> @solid.Vec raise {
  let p = db.xyz(link, "CARTESIAN_POINT").scale(db.scale)
  guard bounded(p) else { fail("STEP point outside model range") }
  p
}

///|
fn Exchange::vertex(db : Exchange, link : Field) -> @solid.Vec raise {
  guard db.args(link, "VERTEX_POINT") is [_, p] else {
    fail("Invalid STEP vertex")
  }
  db.point(p)
}

///|
fn Exchange::dir(db : Exchange, link : Field) -> @solid.Vec raise {
  db.xyz(link, "DIRECTION").unit()
}

///|
fn Exchange::vector(db : Exchange, link : Field) -> @solid.Vec raise {
  guard db.args(link, "VECTOR") is [_, d, m] && m.real() > 0 else {
    fail("Invalid STEP vector")
  }
  db.dir(d)
}

///|
fn Exchange::frame(db : Exchange, link : Field) -> @solid.Frame raise {
  guard db.args(link, "AXIS2_PLACEMENT_3D") is [_, p, z0, x0] else {
    fail("Invalid STEP frame")
  }
  let z = if z0 is Atom("$") { @solid.v(0, 0, 1) } else { db.dir(z0) }
  let u = if x0 is Atom("$") {
    if z.x.abs() > 0.99 {
      @solid.v(0, 1, 0)
    } else {
      @solid.v(1, 0, 0)
    }
  } else {
    db.dir(x0)
  }
  let y = z.cross(u).unit()
  { origin: db.point(p), x: y.cross(z), y, z, }
}

///|
fn Exchange::support(db : Exchange, link : Field) -> @brep.Surface raise {
  if db.rows.get(link.id()) is Some(records) &&
    records.any(r => r.0 == "B_SPLINE_SURFACE_WITH_KNOTS") {
    return Spline(db.tensor(records))
  }
  match db.record(link) {
    ("PLANE", [_, p]) => {
      let f = db.frame(p)
      Plane(f.origin, f.z)
    }
    ("CYLINDRICAL_SURFACE", [_, p, r]) =>
      Cylinder(db.frame(p), r.real() * db.scale)
    ("CONICAL_SURFACE", [_, p, r, a]) =>
      Cone(db.frame(p), r.real() * db.scale, @math.tan(a.real() * db.radians))
    ("SPHERICAL_SURFACE", [_, p, r]) => Sphere(db.frame(p), r.real() * db.scale)
    ("TOROIDAL_SURFACE", [_, p, r, s]) =>
      Torus(db.frame(p), r.real() * db.scale, s.real() * db.scale)
    ("SURFACE_OF_LINEAR_EXTRUSION", [_, curve, d]) =>
      Extrusion(db.spline(curve), db.vector(d))
    (kind, _) =>
      fail("Unsupported STEP surface #" + link.id().to_string() + " " + kind)
  }
}

///|
fn Exchange::curve(
  db : Exchange,
  link : Field,
  a : @solid.Vec,
  b : @solid.Vec,
) -> @brep.Curve raise {
  let basis = match db.curve_record(link) {
    ("SURFACE_CURVE" | "SEAM_CURVE" | "INTERSECTION_CURVE", [_, c, _, _]) => c
    _ => link
  }
  let c : @brep.Curve = match db.curve_record(basis) {
    ("LINE", [_, p, v]) => {
      let o = db.point(p)
      let d = db.vector(v)
      guard b.sub(a).dot(d) > 0 &&
        [a, b].all(q => q.sub(o).cross(d).length() < 1.0e-7) else {
        fail("Invalid STEP line trim")
      }
      Line(a, b)
    }
    ("CIRCLE", [_, pos, r]) | ("ELLIPSE", [_, pos, r, _]) => {
      let f = db.frame(pos)
      let u = r.real() * db.scale
      let v = if db.record(basis).1 is [_, _, _, s] {
        s.real() * db.scale
      } else {
        u
      }
      guard u > 0 && v > 0 else { fail("Invalid STEP radii") }
      fn angle(q : @solid.Vec) -> Double {
        let d = q.sub(f.origin)
        @math.atan2(d.dot(f.y) / v, d.dot(f.x) / u)
      }
      let t = angle(a)
      let delta = angle(b) - t
      let y = f.y.scale(v * @math.cos(t)).sub(f.x.scale(u * @math.sin(t)))
      let x = f.x.scale(u * @math.cos(t)).add(f.y.scale(v * @math.sin(t)))
      Arc(f.origin, x, y, if delta <= 0 { delta + 2 * @math.PI } else { delta })
    }
    ("B_SPLINE_CURVE_WITH_KNOTS", _) => {
      let full = db.spline(basis)
      if a.sub(full.at(0)).length() < 1.0e-7 &&
        b.sub(full.at(1)).length() < 1.0e-7 {
        full
      } else {
        let net = db.edge_spline(basis)
        let u = net.project(a)
        let v = net.project(b)
        guard u < v else { fail("Invalid STEP spline orientation") }
        Rational(net, u, v)
      }
    }
    (kind, _) =>
      fail("Unsupported STEP curve #" + basis.id().to_string() + " " + kind)
  }
  guard a.sub(c.at(0)).length() < 1.0e-7 && b.sub(c.at(1)).length() < 1.0e-7 else {
    fail("Invalid STEP curve endpoints")
  }
  db.check_plane_curves(link, c)
  c
}
