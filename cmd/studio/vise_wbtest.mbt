///|
fn vise_face(d : Design, name : String, normal : Vec) -> @brep.Reference raise {
  let body = d.body(name)
  for i, f in body.faces {
    if f.surface is Plane(_, n) &&
      (if f.positive { n } else { n.scale(-1) }).dot(normal) > 0.999999 {
      return body.bind(name, Face, i)
    }
  }
  fail("Missing support on " + name)
}

///|
fn opening(n : Double) -> Parameter {
  { name: "Opening", unit: Millimetres, source: Fixed(n), }
}

///|
fn vise_design() -> Design raise {
  let source = stock(
    ["Feature", "screw", ["Cylinder", 8, 8, 88, 32]],
    "spindle",
  )
  let mut t = Timeline::read(source).add(
    "base",
    Formed(Beam(92, 56, 10, 0, 0, 0)),
  )
  let plate = rebuild(t, None)
  let z = v(0, 0, 1)
  let x = v(1, 0, 0)
  t = t
    .add(
      "base",
      Row(vise_face(plate, "base", z), {
        diameter: 5.5,
        pitch: 80,
        count: 2,
        shift: -22,
        entry: Plain,
        style: 0,
      }),
    )
    .add("guide", Formed(Beam(92, 5, 5, 0, 0, 0)))
    .add("jaw", Formed(Beam(12, 40, 22, 0, 0, 0)))
    .add("guard", Formed(Fold(80, 6, 12, 1, 90, 2, 0.4, false, false)))
    .add(
      "handle",
      Formed(
        Catalog({
          form: ArcStock,
          a: 18,
          b: 8,
          c: 8,
          t: 0,
          angle: 90,
          radius: 0,
          notch: 0,
          k: 0.4,
        }),
      ),
    )
  for i, pt in [v(0, -14, 10), v(12, 0, 15), v(6, 26, 10)] {
    t.steps[i + 2] = { ..t.steps[i + 2], offset: Some(pt), }
  }
  t = t.add("bearing", Formed(Beam(10, 20, 32, 0, 0, 0)))
  t.steps[6] = { ..t.steps[6], offset: Some(v(82, 0, 10)), }
  let bearing = vise_face(rebuild(t, None), "bearing", x)
  t = t.add(
    "bearing",
    Direct(
      bearing,
      Drill({ u: 0, v: 0, diameter: 8.5, depth: None, entry: Plain, }),
    ),
  )
  let copies : Array[Instance] = [
    {
      slot: "guide2",
      group: 0,
      source: Shared("guide"),
      pose: @solid.translation(v(0, 28, 0)),
    },
    {
      slot: "slide",
      group: 0,
      source: Shared("jaw"),
      pose: @solid.translation(v(56, 0, 0)),
    },
    {
      slot: "bolt1",
      group: 0,
      source: Fastener(5, 10),
      pose: @solid.translation(v(6, -22, 0.25)),
    },
    {
      slot: "bolt2",
      group: 0,
      source: Fastener(5, 10),
      pose: @solid.translation(v(86, -22, 0.25)),
    },
  ]
  t = { ..t, instances: Some(copies), }
  let rest = rebuild(t, None)
  let mates : Array[Mate] = [
    {
      base: vise_face(rest, "jaw", x),
      follower: vise_face(rest, "slide", x.scale(-1)),
      kind: Slider,
      channels: [{ low: -44, high: 0, input: Drive(0), }],
      oppose: true,
      gap: 44,
    },
    {
      base: vise_face(rest, "slide", x),
      follower: vise_face(rest, "spindle", z.scale(-1)),
      kind: Pivot,
      channels: [{ low: -9000, high: 9000, input: Ratio(0, 0, 90, 0), }],
      oppose: true,
      gap: 0,
    },
    {
      base: vise_face(rest, "spindle", z),
      follower: vise_face(rest, "handle", v(0, -1, 0)),
      kind: Fixed,
      channels: [],
      oppose: true,
      gap: 0,
    },
  ]
  let rows : Array[Parameter] = [
    opening(44),
    { name: "BearingWidth", unit: Millimetres, source: Fixed(10), },
    {
      name: "BearingX",
      unit: Millimetres,
      source: Difference("Length", "BearingWidth"),
    },
    { name: "EndSpace", unit: Millimetres, source: Fixed(48), },
    { name: "Margin", unit: Millimetres, source: Fixed(6), },
    { name: "Jaw", unit: Millimetres, source: Fixed(12), },
    { name: "Length", unit: Millimetres, source: Sum("Opening", "EndSpace"), },
    {
      name: "BoltX",
      unit: Millimetres,
      source: Difference("Length", "Margin"),
    },
    { name: "Pitch", unit: Millimetres, source: Difference("BoltX", "Margin"), },
    { name: "Rest", unit: Millimetres, source: Sum("Opening", "Jaw"), },
    { name: "Zero", unit: Millimetres, source: Difference("Jaw", "Jaw"), },
    { name: "Close", unit: Millimetres, source: Difference("Zero", "Opening"), },
  ]
  let mut table = Parameters::{ rows, bindings: [], }
    .bind(MateGap("jaw", "slide"), Some("Opening"))
    .bind(SlideLimit("jaw", "slide", false), Some("Close"))
    .bind(InstanceOffset("bolt2", 0), Some("BoltX"))
    .bind(InstanceOffset("bolt1", 0), Some("Margin"))
    .bind(InstanceOffset("slide", 0), Some("Rest"))
    .bind(StockOffset("guard", t.steps[4].id, 0), Some("Margin"))
    .bind(StockOffset("bearing", t.steps[6].id, 0), Some("BearingX"))
    .bind(
      FeatureField("bearing", t.steps[6].id, "Beam", 0),
      Some("BearingWidth"),
    )
  for i, name in ["Length", "Pitch", "Length", "Jaw", "Pitch"] {
    let f = t.steps[i]
    table = table.bind(
      FeatureField(f.part, f.id, f.op.category(), if i == 1 { 1 } else { 0 }),
      Some(name),
    )
  }
  let sizes = [44.0, 52, 68].map(n => {
    table.assign(opening(n)).capture("V" + n.to_string())
  })
  rebuild(
    {
      ..t,
      parameters: Some(table),
      family: Some(sizes),
      mates: Some(mates),
      requirements: Some([
        Linked(
          InstanceOffset("bolt1", 0),
          StockOffset("guard", t.steps[4].id, 0),
        ),
        Gap("base", "bolt1", 0),
        Gap("base", "bolt2", 0),
        Gap("bearing", "slide", 1),
      ]),
      gauges: Some([
        Mass("base", 7.85),
        Clearance("jaw", "slide"),
        Survey(0, z, 0.9, 1),
      ]),
    },
    None,
  )
}

///|
fn vise_journal(t : Timeline) -> Json {
  Json(Journal::{ schema: BOOK, design: t, undo: [], redo: [], })
}

///|
test "vise family rebuilds the stock, holes, copies, stops, checks, exchange and drawings" {
  let d = vise_design()
  let t = d.timeline
  let s = Studio::new(vise_journal(t), 900, 600)
  assert_eq(s.design.source, d.source)
  assert_eq(d.parts.length(), 11)
  let saved = open_design("fixtures/studio/vise.mold.json", 900, 600)
  assert_eq(saved.design.source, d.source)
  assert_eq(Json(saved.design.timeline), Json(t))
  let out = @env.get_env_var("MOONMOLD_VISE_EVIDENCE")
  if out is Some(dir) {
    @fs.write_string_to_file(
      dir + "/vise.mold.json",
      vise_journal(t).stringify(indent=2) + "\n",
    )
    let paint = Paint::open(900 + LEFT + RIGHT, 600 + TOP + FOOT)
    defer paint.close()
    ignore(s.panel(paint))
    @fs.write_bytes_to_file(dir + "/vise.png", paint.canvas.png())
  }
  for i, size in t.family.unwrap() {
    let table = size.apply(t.table())
    let next = { ..t, parameters: Some(table), }
    let model = rebuild(next, Some(d))
    let fresh = rebuild(next, None)
    let n = table.values()["Opening"]
    assert_eq(model.source, fresh.source)
    assert_eq(model.revision.unwrap().step, fresh.revision.unwrap().step)
    assert_eq(model.timeline.joints()[0].channels[0].low, -n)
    assert_eq(model.timeline.steps[1].op.numbers()[1], n + 36)
    for id in ["base", "guide", "guide2"] {
      assert_true((model.body(id).bounds().1.x - n - 48).abs() < 1.0e-6)
    }
    assert_true((model.body("slide").bounds().0.x - n - 24).abs() < 1.0e-6)
    assert_true((model.body("bolt2").bounds().0.x - n - 38).abs() < 1.0e-6)
    assert_true(
      model.findings[2].evidence is { "data": Array(faces), .. } &&
      faces.length() > 60,
    )
    if i > 0 {
      assert_true(
        d.findings[0].evidence != model.findings[0].evidence &&
        d.bom() != model.bom(),
      )
    }
    let travel = model.trajectory(0, 0, -n, 5)
    assert_true((travel[0].distance.gap_mm - n).abs() < 1.0e-6)
    assert_true(travel[5].distance.contact is Touching)
    assert_true((travel[5].positions[1][0] + n * 90).abs() < 1.0e-6)
    assert_true((travel[1].positions[1][0] + n * 18).abs() < 1.0e-6)
    for sample in travel {
      assert_eq(sample.pairs.length(), 55)
      for p in sample.pairs {
        if p.distance.contact is Interference {
          fail("Overlap " + p.first + " / " + p.second)
        }
      }
    }
    if out is Some(dir) {
      @fs.write_string_to_file(
        dir + "/" + size.name + "-travel.json",
        Json(travel).stringify(indent=2),
      )
    }
  }
  let before = s.journal()
  let rejected = try {
    s.accept(
      rebuild(
        { ..t, parameters: Some(t.table().assign(opening(-1))), },
        Some(d),
      ),
    )
    false
  } catch {
    _ => true
  }
  assert_true(rejected && s.journal() == before)
  s.accept(
    rebuild({ ..t, parameters: Some(t.table().assign(opening(52))), }, Some(d)),
  )
  assert_eq(s.design.timeline.joints()[0].gap, 52.0)
  s.restore(false)
  assert_eq(s.design.source, d.source)
  if out is Some(dir) {
    s.family(dir + "/vise-deliveries")
    let manifest = @json.parse(
      @fs.read_file_to_string(dir + "/vise-deliveries/family.json"),
    )
    assert_true(
      manifest is { "sizes": Array(rows), .. } &&
      rows.length() == 3 &&
      rows.all(r => r is { "travel": "sample", .. }),
    )
  }
}
