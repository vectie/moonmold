///|
test "STEP conversion-based angle is applied only to angular measures" {
  let db : Exchange = { rows: Map([]), scale: 1, radians: 1, }
  db.rows[1] = [("GLOBAL_UNIT_ASSIGNED_CONTEXT", [Group([Ref(2), Ref(3)])])]
  db.rows[2] = [
    ("LENGTH_UNIT", []),
    ("SI_UNIT", [Atom(".MILLI."), Atom(".METRE.")]),
  ]
  db.rows[3] = [
    ("PLANE_ANGLE_UNIT", []),
    ("CONVERSION_BASED_UNIT", [Text("DEGREES"), Ref(4)]),
  ]
  db.rows[4] = [
    (
      "PLANE_ANGLE_MEASURE_WITH_UNIT",
      [Typed("PLANE_ANGLE_MEASURE", [Atom("0.017453292519943295")]), Ref(5)],
    ),
  ]
  db.rows[5] = [
    ("PLANE_ANGLE_UNIT", []),
    ("SI_UNIT", [Atom("$"), Atom(".RADIAN.")]),
  ]
  db.rows[6] = [
    ("CARTESIAN_POINT", [Text(""), Group([Atom("0."), Atom("0."), Atom("0.")])]),
  ]
  db.rows[7] = [
    ("AXIS2_PLACEMENT_3D", [Text(""), Ref(6), Atom("$"), Atom("$")]),
  ]
  db.rows[8] = [
    ("CONICAL_SURFACE", [Text(""), Ref(7), Atom("2."), Atom("45.")]),
  ]
  db.units()
  guard db.support(Ref(8)) is Cone(_, r, m) else { fail("Expected a cone") }
  assert_eq(r, 2.0)
  assert_true((m - 1).abs() < 1.0e-12)
  db.rows[5] = db.rows[3]
  assert_true(
    try {
      db.units()
      false
    } catch {
      _ => true
    },
  )
}

///|
test "STEP independent round bounds share a meridian even when their starting angles differ" {
  let db : Exchange = { rows: Map([]), scale: 1, radians: 1, }
  let z = v(0, 0, 1)
  let rims : Array[Array[@brep.Curve]] = []
  for i in 0..<=1 {
    let h = Atom(i.to_string())
    db.rows[1] = [
      ("CARTESIAN_POINT", [Text(""), Group([Atom("0."), Atom("0."), h])]),
    ]
    db.rows[2] = [
      ("AXIS2_PLACEMENT_3D", [Text(""), Ref(1), Atom("$"), Atom("$")]),
    ]
    db.rows[3] = [("CIRCLE", [Text(""), Ref(2), Atom("2.")])]
    db.rows[4] = [
      (
        "CARTESIAN_POINT",
        [
          Text(""),
          Group([
            Atom(if i == 0 { "2." } else { "0." }),
            Atom(if i == 0 { "0." } else { "2." }),
            h,
          ]),
        ],
      ),
    ]
    db.rows[5] = [("VERTEX_POINT", [Text(""), Ref(4)])]
    db.rows[6] = [
      ("INTERSECTION_CURVE", [Text(""), Ref(3), Group([]), Atom(".CURVE_3D.")]),
    ]
    db.rows[7] = [
      ("EDGE_CURVE", [Text(""), Ref(5), Ref(5), Ref(6), Atom(".T.")]),
    ]
    db.rows[8] = [
      (
        "ORIENTED_EDGE",
        [
          Text(""),
          Atom("*"),
          Atom("*"),
          Ref(7),
          Atom(if i == 0 { ".T." } else { ".F." }),
        ],
      ),
    ]
    db.rows[9] = [("EDGE_LOOP", [Text(""), Group([Ref(8)])])]
    rims.push(db.wire(Ref(9), Map([])))
    if i == 0 {
      let fixed = db.wire(Ref(9), Map([(7, true)]))
      assert_true(fixed[0].at(0).sub(v(2, 0, 0)).length() < 1.0e-9)
    }
  }
  let f : Form = Imported([
    {
      entity: 1,
      surface: Cylinder(@solid.identity(), 2),
      loops: rims,
      positive: true,
    },
    {
      entity: 2,
      surface: Plane(v(0, 0, 0), z),
      loops: [flip_wire(rims[0])],
      positive: false,
    },
    {
      entity: 3,
      surface: Plane(z, z),
      loops: [flip_wire(rims[1])],
      positive: true,
    },
  ])
  let b = boundary_for(f)
  assert_eq(b.faces.length(), 4)
  assert_true((b.properties().volume_mm3 - 4 * @math.PI).abs() < 1.0e-8)
  assert_eq(b.mesh().topology().boundary_edges, 0)
}
