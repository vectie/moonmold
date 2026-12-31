///|
test "vise intent follows both bolts and rejects invalid fit and missing links" {
  let d = vise_design()
  let t = d.timeline
  if @env.get_env_var("MOONMOLD_FIXTURE_DIR") is Some(dir) {
    @fs.write_string_to_file(
      dir + "/vise.mold.json",
      vise_journal(t).stringify(indent=2) + "\n",
    )
  }
  let table = t
    .table()
    .assign({ name: "Margin", unit: Millimetres, source: Fixed(10), })
  let ok = rebuild({ ..t, parameters: Some(table), }, Some(d))
  assert_true((ok.body("bolt1").bounds().0.x - 6).abs() < 1.0e-6)
  assert_true(
    ok.body("bolt1").clearance(ok.body("base")).contact != Interference,
  )
  for
    (k, id, n) in [
      (1, "BearingWidth", 14.0),
      (2, "Jaw", 16.0),
      (0, "Margin", 10.0),
    ] {
    let sized = t.family.unwrap()[k]
      .apply(t.table())
      .assign({ name: id, unit: Millimetres, source: Fixed(n), })
    let bad = if k == 0 {
      sized.bind(InstanceOffset("bolt1", 0), None)
    } else {
      sized
    }
    let error = try {
      ignore(rebuild({ ..t, parameters: Some(bad), }, Some(d)))
      ""
    } catch {
      err => err.to_string()
    }
    assert_true(error.contains(if k == 0 { "Link" } else { "bearing / slide" }))
  }
}

///|
test "dimensions from earlier geometry are refreshed and cannot drive their own producer" {
  let t = Timeline::read(blank())
    .add("rail", Formed(Beam(64, 3, 4, 0, 0, 0)))
    .add("rod", Formed(Beam(7, 3, 4, 0, 0, 0)))
  let table = t
    .table()
    .assign({ name: "Size", unit: Millimetres, source: Extent("rail", 0, 1), })
    .assign({ name: "Slope", unit: Degrees, source: Fixed(30), })
    .assign({ name: "H", unit: Millimetres, source: Rise("Size", "Slope"), })
    .assign({ name: "Ratio", unit: Scalar, source: Divide("Size", "H"), })
    .assign({ name: "Fits", unit: Millimetres, source: AtMost("H", "Size"), })
    .bind(FeatureField("rod", t.steps[1].id, "Beam", 0), Some("H"))
  let d = rebuild({ ..t, parameters: Some(table), }, None)
  assert_true((d.body("rod").bounds().1.x - 32).abs() < 1.0e-7)
  assert_true((d.timeline.table().values()["Ratio"] - 2).abs() < 1.0e-7)
  let changed = rebuild(
    d.timeline.change(0, Redefine(Formed(Beam(72, 3, 4, 0, 0, 0)))),
    Some(d),
  )
  assert_true((changed.body("rod").bounds().1.x - 36).abs() < 1.0e-7)
  for
    bad in [
      table.bind(FeatureField("rail", t.steps[0].id, "Beam", 0), Some("H")),
      table.assign({
        name: "Fits",
        unit: Millimetres,
        source: AtLeast("H", "Size"),
      }),
    ] {
    assert_true(
      try {
        ignore(rebuild({ ..t, parameters: Some(bad), }, None))
        false
      } catch {
        _ => true
      },
    )
  }
}

///|
test "early definition queries retain occurrence and joint parameters while resolving bindings" {
  let t = vise_design().timeline
  let table = t
    .table()
    .assign({
      name: "MeasuredBase",
      unit: Millimetres,
      source: Extent("base", 0, 1),
    })
  let measured = { ..t, parameters: Some(table), }
  let d = rebuild(measured, None)
  assert_eq(d.timeline.table().values()["MeasuredBase"], 92.0)
  let trace = measured.trace_references()
  guard trace is { "features": Array(items), .. } &&
    items.length() == 2 &&
    items.all(item => {
      item is { "references": [{ "status": "retained", .. }], .. }
    }) else {
    fail(trace.stringify())
  }
}
