///|
fn Step::rational_edge(
  s : Step,
  net : @nurbs.Curve,
  a : Double,
  b : Double,
  plane? : @solid.Frame,
) -> String {
  let p = net.basis.degree
  let (poles, mult, knots) = if a == 0 && b == 1 {
    let (counts, stops) = knot_fields(net.basis)
    (net.poles, counts, stops)
  } else {
    let pieces = net.spans(a, b)
    let row = []
    let stops = ["0."]
    let counts = [(p + 1).to_string()]
    for i, (_, end, segment) in pieces {
      if i == 0 {
        row.push(segment[0])
      }
      row.append(segment[1:].to_owned())
      stops.push(step_real(end))
      counts.push(
        (if i + 1 == pieces.length() { p + 1 } else { p }).to_string(),
      )
    }
    (row, "(" + counts.join(",") + ")", "(" + stops.join(",") + ")")
  }
  let controls = poles
    .map(q => {
      match plane {
        None => s.point(q.point)
        Some(f) => {
          let uv = f.inverse().point(q.point)
          s.add(
            "CARTESIAN_POINT('',(" +
            step_real(uv.x) +
            "," +
            step_real(uv.y) +
            "))",
          )
        }
      }
    })
    .join(",")
  let weights = poles.map(q => step_real(q.weight)).join(",")
  s.add(
    "(BOUNDED_CURVE() B_SPLINE_CURVE(\{p},(\{controls}),.UNSPECIFIED.,.F.,.F.) B_SPLINE_CURVE_WITH_KNOTS(\{mult},\{knots},.UNSPECIFIED.) CURVE() GEOMETRIC_REPRESENTATION_ITEM() RATIONAL_B_SPLINE_CURVE((\{weights})) REPRESENTATION_ITEM(''))",
  )
}

///|
priv enum StepCurveSpace {
  Spatial
  Planar(@solid.Frame)
  Parametric(StepChart)
}

///|
fn Exchange::edge_spline(
  db : Exchange,
  link : Field,
  space~ : StepCurveSpace = Spatial,
) -> @nurbs.Curve raise {
  guard db.rows.get(link.id()) is Some(rows) else { fail("Missing STEP curve") }
  let (base, params, weights) = match rows {
    [("B_SPLINE_CURVE_WITH_KNOTS", [_, a, b, c, d, e, f, g, h])] =>
      ([a, b, c, d, e], [f, g, h], None)
    [
      ("BOUNDED_CURVE", []),
      ("B_SPLINE_CURVE", spec),
      ("B_SPLINE_CURVE_WITH_KNOTS", knots),
      ("CURVE", []),
      ("GEOMETRIC_REPRESENTATION_ITEM", []),
      ("RATIONAL_B_SPLINE_CURVE", [Group(w)]),
      ("REPRESENTATION_ITEM", [_]),
    ] => (spec, knots, Some(w))
    _ => fail("Unsupported STEP spline curve")
  }
  guard base is [degree, Group(controls), _, Atom(flag), _] &&
    (flag == ".F." || (flag == ".T." && space is Planar(_))) &&
    params is [m, k, _] else {
    fail("Expected an open STEP spline curve")
  }
  let basis = read_basis(
    degree,
    m,
    k,
    controls.length(),
    closed_plane_curve=flag == ".T.",
  )
  let w = match weights {
    None => Array::make(controls.length(), 1.0)
    Some(values) => {
      guard values.length() == controls.length() else {
        fail("Invalid STEP curve weight count")
      }
      values.map(x => x.real())
    }
  }
  let c = @nurbs.curve(
    basis,
    controls.mapi((i, q) => {
      fn uv() -> (Double, Double) raise {
        guard db.args(q, "CARTESIAN_POINT") is [_, Group([x, y])] else {
          fail("Invalid STEP p-curve coordinates")
        }
        (x.real(), y.real())
      }
      let point = match space {
        Spatial => db.point(q)
        Planar(f) => {
          let (x, y) = uv()
          f.point(@solid.v(x * db.scale, y * db.scale, 0))
        }
        Parametric(chart) => {
          let (x, y) = uv()
          chart.uv(x, y)
        }
      }
      { point, weight: w[i], }
    }),
  )
  guard flag != ".T." || c.at(0).point.sub(c.at(1).point).length() <= 1.0e-7 else {
    fail("Open seam in closed STEP plane p-curve")
  }
  c
}

///|
fn Exchange::spline(db : Exchange, link : Field) -> @brep.Curve raise {
  let net = db.edge_spline(link)
  if net.basis.degree == 3 &&
    net.poles.all(p => p.weight == 1) &&
    net.basis
    .breaks()
    .all(k => k == 0 || k == 1 || net.basis.continuity(k) == 0) {
    return match net.poles.map(p => p.point) {
      [a, b, c, d] => Bezier(a, b, c, d)
      path => Trace(path)
    }
  }
  Rational(net, 0, 1)
}

///|
fn Exchange::curve_record(
  db : Exchange,
  link : Field,
) -> (String, Array[Field]) raise {
  if db.rows.get(link.id()) is Some(records) &&
    records.any(r => r.0 == "B_SPLINE_CURVE_WITH_KNOTS") {
    return ("B_SPLINE_CURVE_WITH_KNOTS", [])
  }
  db.record(link)
}
