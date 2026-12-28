///|
test "a bounded arc can use part of a closed plane p-curve with exterior knots" {
  let db : Exchange = { rows: Map([]), scale: 1, radians: 1, }
  let controls : Array[Field] = []
  let weights : Array[Field] = []
  for
    i, p in [
      (1, 0),
      (1, 1),
      (0, 1),
      (-1, 1),
      (-1, 0),
      (-1, -1),
      (0, -1),
      (1, -1),
      (1, 0),
    ] {
    db.rows[i + 1] = [
      (
        "CARTESIAN_POINT",
        [Text(""), Group([Atom(p.0.to_string()), Atom(p.1.to_string())])],
      ),
    ]
    controls.push(Ref(i + 1))
    weights.push(Atom(if i % 2 == 0 { "1." } else { "0.7071067811865476" }))
  }
  db.rows[10] = [
    ("BOUNDED_CURVE", []),
    (
      "B_SPLINE_CURVE",
      [
        Atom("2"),
        Group(controls),
        Atom(".UNSPECIFIED."),
        Atom(".T."),
        Atom(".F."),
      ],
    ),
    (
      "B_SPLINE_CURVE_WITH_KNOTS",
      [
        Group([1, 2, 2, 2, 2, 2, 1].map(x => Atom(x.to_string()))),
        Group([-1, 0, 1, 2, 3, 4, 5].map(x => Atom(x.to_string()))),
        Atom(".UNSPECIFIED."),
      ],
    ),
    ("CURVE", []),
    ("GEOMETRIC_REPRESENTATION_ITEM", []),
    ("RATIONAL_B_SPLINE_CURVE", [Group(weights)]),
    ("REPRESENTATION_ITEM", [Text("")]),
  ]
  let net = db.edge_spline(Ref(10), space=Planar(@solid.identity()))
  for i in 0..<=17 {
    let p = net.at(i.to_double() / 17).point
    assert_true((p.length() - 1).abs() < 1.0e-12)
  }
  assert_true(net.at(0.25).point.sub(v(0, 1, 0)).length() < 1.0e-12)
  assert_true((Some(db.edge_spline(Ref(10))) catch { _ => None }) is None)
  controls[8] = Ref(2)
  assert_true(
    (Some(db.edge_spline(Ref(10), space=Planar(@solid.identity()))) catch {
      _ => None
    })
    is None,
  )
}
