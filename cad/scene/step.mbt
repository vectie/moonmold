///|
// STEP Part 21. Share every edge between adjacent faces. Two semicircles
// give each cylindrical patch a pair of distinct generator edges.
priv struct Step {
  rows : Array[String]
  mm : Double
  rad : Double
}

///|
fn Step::add(s : Step, entity : String) -> String {
  let key = "#" + (s.rows.length() + 1).to_string()
  s.rows.push(key + "=" + entity + ";")
  key
}

///|
fn step_real(v : Double) -> String {
  let text = v.to_string().to_upper()
  let (base, exponent) = match text.split_once("E") {
    Some((a, b)) => (a.to_owned(), "E" + b.to_owned())
    None => (text, "")
  }
  (if base.contains(".") { base } else { base + "." }) + exponent
}

///|
fn coords(p : @solid.Vec) -> String {
  "(" + [p.x, p.y, p.z].map(step_real).join(",") + ")"
}

///|
fn Step::point(s : Step, p : @solid.Vec) -> String {
  s.add("CARTESIAN_POINT('',\{coords(p.scale(1.0/s.mm))})")
}

///|
fn Step::dir(s : Step, p : @solid.Vec) -> String {
  s.add("DIRECTION('',\{coords(p)})")
}

///|
fn Step::axis(
  s : Step,
  p : @solid.Vec,
  n : @solid.Vec,
  u : @solid.Vec,
) -> String {
  s.add("AXIS2_PLACEMENT_3D('',\{s.point(p)},\{s.dir(n)},\{s.dir(u)})")
}

///|
fn Step::line(s : Step, p : @solid.Vec, q : @solid.Vec) -> String {
  let vec = s.add("VECTOR('',\{s.dir(q.sub(p).unit())},1.)")
  s.add("LINE('',\{s.point(p)},\{vec})")
}

///|
fn Step::edge(s : Step, a : String, b : String, curve : String) -> String {
  s.add("EDGE_CURVE('',\{a},\{b},\{curve},.T.)")
}

///|
fn Step::loop_bound(
  s : Step,
  edges : Array[(String, Bool)],
  outer : Bool,
) -> String {
  let refs = edges.map(pair => {
    let (edge, forward) = pair
    let sense = if forward { ".T." } else { ".F." }
    s.add("ORIENTED_EDGE('',*,*,\{edge},\{sense})")
  })
  let loop_ref = s.add("EDGE_LOOP('',(\{refs.join(",")}))")
  let kind = if outer { "FACE_OUTER_BOUND" } else { "FACE_BOUND" }
  s.add("\{kind}('',\{loop_ref},.T.)")
}

///|
// Time a whole cubic trace by chord length once for all incident
// faces. Each adaptive piece retains its original control polygon.
fn step_trace(poles : Array[@solid.Vec]) -> @nurbs.Curve raise {
  let knots = Array::make(4, 0.0)
  let mut length = 0.0
  for i in 1..<=(poles.length() / 3) {
    length += poles[3 * i].sub(poles[3 * i - 3]).length()
    knots.append(Array::make(3, length))
  }
  knots.push(length)
  @nurbs.curve(
    @nurbs.basis(3, knots.map(t => t / length)),
    poles.map(point => { point, weight: 1.0, }),
  )
}

///|
fn Step::curve(s : Step, c : @brep.Curve) -> String raise {
  match c {
    Rational(net, a, b) => s.rational_edge(net, a, b)
    Trace(poles) => s.rational_edge(step_trace(poles), 0, 1)
    Line(a, b) => s.line(a, b)
    Arc(o, x, y, _) => {
      // Diagonalize conjugate radii. Trimming and oblique sections
      // rotate the parameter origin away from the principal axes.
      let theta = @math.atan2(2.0 * x.dot(y), x.dot(x) - y.dot(y)) / 2
      let a = x.scale(@math.cos(theta)).add(y.scale(@math.sin(theta)))
      let b = y.scale(@math.cos(theta)).sub(x.scale(@math.sin(theta)))
      let pos = s.axis(o, x.cross(y).unit(), a.unit())
      if (a.length() - b.length()).abs() < 1.0e-9 {
        s.add("CIRCLE('',\{pos},\{step_real(a.length()/s.mm)})")
      } else {
        s.add(
          "ELLIPSE('',\{pos},\{step_real(a.length()/s.mm)},\{step_real(b.length()/s.mm)})",
        )
      }
    }
    Bezier(a, b, p, q) => {
      let controls = [a, b, p, q].map(k => s.point(k)).join(",")
      s.add(
        "B_SPLINE_CURVE_WITH_KNOTS('',3,(\{controls}),.UNSPECIFIED.,.F.,.F.,(4,4),(0.,1.),.UNSPECIFIED.)",
      )
    }
  }
}

///|
fn Step::support(s : Step, surface : @brep.Surface) -> String raise {
  fn axis(f : @solid.Frame) -> String {
    s.axis(f.origin, f.z, f.x)
  }
  match surface {
    Spline(net) => s.tensor(net)
    Plane(o, n) => s.add("PLANE('',\{axis(step_plane(o,n))})")
    Cylinder(f, r) =>
      s.add("CYLINDRICAL_SURFACE('',\{axis(f)},\{step_real(r/s.mm)})")
    Cone(f, r, m) =>
      s.add(
        "CONICAL_SURFACE('',\{axis(f)},\{step_real(r/s.mm)},\{step_real(@math.atan(m)/s.rad)})",
      )
    Sphere(f, r) =>
      s.add("SPHERICAL_SURFACE('',\{axis(f)},\{step_real(r/s.mm)})")
    Torus(f, r, t) =>
      s.add(
        "TOROIDAL_SURFACE('',\{axis(f)},\{step_real(r/s.mm)},\{step_real(t/s.mm)})",
      )
    Extrusion(c, d) => {
      let vector = s.add("VECTOR('',\{s.dir(d)},1.)")
      s.add("SURFACE_OF_LINEAR_EXTRUSION('',\{s.curve(c)},\{vector})")
    }
  }
}

///|
fn Step::solids(
  s : Step,
  id : String,
  b : @brep.Body,
  sheet_source? : @brep.Body,
) -> Array[String] raise {
  let vertices = b.vertices.map(p => s.add("VERTEX_POINT('',\{s.point(p)})"))
  let supports = b.faces.map(f => s.support(f.surface))
  let edges = b.edges.mapi((i, e) => {
    let space = match e.curve {
      Trace(ps) => @brep.Curve::Rational(step_trace(ps), 0, 1)
      c => c
    }
    let curve = s.curve(space)
    let pcurves = []
    for j in e.faces {
      match (b.faces[j].surface, space) {
        (Plane(o, n), Rational(net, a, end)) => {
          let uv = s.rational_edge(
            net,
            a,
            end,
            plane=step_plane(o, n),
            units=(s.mm, s.mm),
          )
          pcurves.push(s.pcurve(supports[j], uv))
        }
        (
          Cylinder(frame, radius)
          | Cone(frame, radius, _),
          Rational(_, _, _)
          | Bezier(_, _, _, _),
        ) => {
          let slope = match b.faces[j].surface {
            Cone(_, _, k) => k
            _ => 0.0
          }
          if wall_pcurve(space, frame, radius, slope) is Some(path) {
            let uv = s.rational_edge(
              path,
              0,
              1,
              plane=@solid.identity(),
              units=(s.rad, s.mm),
            )
            pcurves.push(s.pcurve(supports[j], uv))
          }
        }
        (Sphere(frame, radius), Arc(_, _, _, _)) if e.faces.any(k => {
            b.faces[k].surface is Spline(_)
          }) =>
          if wall_pcurve(space, frame, radius, 0, sphere=true) is Some(path) {
            let uv = s.rational_edge(
              path,
              0,
              1,
              plane=@solid.identity(),
              units=(s.rad, s.rad),
            )
            pcurves.push(s.pcurve(supports[j], uv))
          }
        (Spline(surface), _) => {
          let chart = if sheet_source is Some(source) &&
            source.edges[i].curve is Rational(rail, _, _) &&
            rail.basis.degree > 25 &&
            source.faces[j].surface is Spline(original) {
            source.edges[i].curve.exchange_pcurve(original, timed=true)
          } else if space is (Arc(_, _, _, _) | Line(_, _)) {
            iso_pcurve(space, surface)
          } else if e.curve is Trace(_) {
            space.fitted_pcurve(surface)
          } else {
            space.exchange_pcurve(surface, timed=true)
          }
          if sheet_source is Some(_) {
            guard chart is Some(uv) &&
              uv.basis.degree <= 25 &&
              space.matches_pcurve(surface, uv) else {
              fail(
                "Missing or inconsistent parameter curve on sheet face \{j}, edge \{i}",
              )
            }
          }
          if chart is Some(path) {
            let uv = s.rational_edge(path, 0, 1, plane=@solid.identity())
            pcurves.push(s.pcurve(supports[j], uv))
          }
        }
        _ => ()
      }
    }
    let geometry = if pcurves.is_empty() {
      curve
    } else {
      s.add("SURFACE_CURVE('',\{curve},(\{pcurves.join(",")}),.CURVE_3D.)")
    }
    s.edge(vertices[e.start], vertices[e.end], geometry)
  })
  fn shell(k : Int32, flip : Bool) -> String {
    let refs = b.shells[k].map(j => {
      let face = b.faces[j]
      let bounds = face.loops.mapi((i, wire) => {
        let ordered = if flip { wire.rev() } else { wire }
        s.loop_bound(
          ordered.map(u => (edges[u.edge], u.forward != flip)),
          i == 0,
        )
      })
      let sense = if face.positive != flip { ".T." } else { ".F." }
      s.add("ADVANCED_FACE('',(\{bounds.join(",")}),\{supports[j]},\{sense})")
    })
    s.add("CLOSED_SHELL('',(\{refs.join(",")}))")
  }
  b
  .solids()
  .mapi((i, group) => {
    let exterior = shell(group[0], false)
    let name = if i == 0 { id } else { id + "." + i.to_string() }
    if group.length() == 1 {
      s.add("MANIFOLD_SOLID_BREP('\{name}',\{exterior})")
    } else {
      let voids = []
      for j in 1..<group.length() {
        voids.push(
          s.add("ORIENTED_CLOSED_SHELL('',*,\{shell(group[j],true)},.F.)"),
        )
      }
      s.add("BREP_WITH_VOIDS('\{name}',\{exterior},(\{voids.join(",")}))")
    }
  })
}

///|
fn encode_step(
  parts : Array[Component],
  bodies : Array[@brep.Body],
  tree? : ProductTree,
  length_unit~ : Double = 1,
  angle_unit~ : Double = 1,
  sheet_source? : @brep.Body,
) -> String raise {
  guard length_unit.is_finite() &&
    length_unit > 0 &&
    angle_unit.is_finite() &&
    angle_unit > 0 else {
    fail("Invalid exchange units")
  }
  let s : Step = { rows: [], mm: length_unit, rad: angle_unit, }
  let app = s.add("APPLICATION_CONTEXT('automotive design')")
  ignore(
    s.add(
      "APPLICATION_PROTOCOL_DEFINITION('international standard','automotive_design',2000,\{app})",
    ),
  )
  let context = s.add("PRODUCT_CONTEXT('',\{app},'mechanical')")
  let product = s.add("PRODUCT('MoonMold','MoonMold','',(\{context}))")
  let formation = s.add("PRODUCT_DEFINITION_FORMATION('','',\{product})")
  let view = s.add(
    "PRODUCT_DEFINITION_CONTEXT('part definition',\{app},'design')",
  )
  let def = s.add("PRODUCT_DEFINITION('design','',\{formation},\{view})")
  let shape = s.add("PRODUCT_DEFINITION_SHAPE('','',\{def})")
  let metric = s.add("(LENGTH_UNIT() NAMED_UNIT(*) SI_UNIT(.MILLI.,.METRE.))")
  let mm = if s.mm == 1 {
    metric
  } else {
    let dims = s.add("DIMENSIONAL_EXPONENTS(1.,0.,0.,0.,0.,0.,0.)")
    let ratio = s.add(
      "LENGTH_MEASURE_WITH_UNIT(LENGTH_MEASURE(\{step_real(s.mm)}),\{metric})",
    )
    let label = if s.mm == 25.4 {
      "INCH"
    } else if s.mm == 1000 {
      "METRE"
    } else if s.mm == 10 {
      "CENTIMETRE"
    } else {
      "LENGTH"
    }
    s.add(
      "(CONVERSION_BASED_UNIT('\{label}',\{ratio}) LENGTH_UNIT() NAMED_UNIT(\{dims}))",
    )
  }
  let radians = s.add("(NAMED_UNIT(*) PLANE_ANGLE_UNIT() SI_UNIT($,.RADIAN.))")
  let rad = if s.rad == 1 {
    radians
  } else {
    let dims = s.add("DIMENSIONAL_EXPONENTS(0.,0.,0.,0.,0.,0.,0.)")
    let ratio = s.add(
      "PLANE_ANGLE_MEASURE_WITH_UNIT(PLANE_ANGLE_MEASURE(\{step_real(s.rad)}),\{radians})",
    )
    let label = if (s.rad - @math.PI / 180).abs() < 1.0e-14 {
      "DEGREE"
    } else {
      "ANGLE"
    }
    s.add(
      "(CONVERSION_BASED_UNIT('\{label}',\{ratio}) NAMED_UNIT(\{dims}) PLANE_ANGLE_UNIT())",
    )
  }
  let sr = s.add("(NAMED_UNIT(*) SI_UNIT($,.STERADIAN.) SOLID_ANGLE_UNIT())")
  let uncertainty = if s.mm == 1 { "1.E-7" } else { step_real(1.0e-7 / s.mm) }
  let tol = s.add(
    "UNCERTAINTY_MEASURE_WITH_UNIT(LENGTH_MEASURE(\{uncertainty}),\{mm},'distance_accuracy_value','')",
  )
  let geo = s.add(
    "(GEOMETRIC_REPRESENTATION_CONTEXT(3) GLOBAL_UNCERTAINTY_ASSIGNED_CONTEXT((\{tol})) GLOBAL_UNIT_ASSIGNED_CONTEXT((\{mm},\{rad},\{sr})) REPRESENTATION_CONTEXT('','3D'))",
  )
  if tree is Some(assembly) {
    s.structure(assembly, context, view, def, shape, geo)
  } else {
    let models = parts
      .mapi((i, p) => s.solids(p.id, bodies[i], sheet_source?))
      .flatten()
    let rep = s.add(
      "ADVANCED_BREP_SHAPE_REPRESENTATION('',(\{models.join(",")}),\{geo})",
    )
    ignore(s.add("SHAPE_DEFINITION_REPRESENTATION(\{shape},\{rep})"))
  }
  [
    "ISO-10303-21;",
    "HEADER;",
    if sheet_source is Some(_) {
      "FILE_DESCRIPTION(('MoonMold derived sheet copy, degree limit 25'),'2;1');"
    } else if parts.any(p => p.shape.polygon_sections()) {
      "FILE_DESCRIPTION(('MoonMold BREP includes polygon sections. Smooth source curves are not reconstructed.'),'2;1');"
    } else {
      "FILE_DESCRIPTION(('MoonMold boundary solids'),'2;1');"
    },
    "FILE_NAME('model.step','1970-01-01T00:00:00',('MoonMold'),('MoonMold'),'MoonMold','MoonMold','');",
    "FILE_SCHEMA(('AUTOMOTIVE_DESIGN'));",
    "ENDSEC;",
    "DATA;",
    ..s.rows,
    "ENDSEC;",
    "END-ISO-10303-21;",
    "",
  ].join("\n")
}
