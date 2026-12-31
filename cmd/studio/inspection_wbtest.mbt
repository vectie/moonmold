///|
test "density, datum distance, wall, signed draft and dimensions update on revision" {
  let s = paired()
  let d = s.design
  let top = d.reference(support(d, 0, "plate/top"))
  let bottom = d.reference(support(d, 0, "plate/bottom"))
  let other = d.reference(support(d, 1, "rider/top"))
  let checks : Array[Gauge] = [
    Mass("base", 7.85),
    Distance(bottom, top),
    Local(top, v(0, 0, 1), 11, 1),
    Clearance("base", "puck"),
    Stack([bottom, top, other, top], v(0, 0, 1), 15, 0.15),
    Mass("puck", 2.7),
  ]
  let first = rebuild({ ..d.timeline, gauges: Some(checks), }, Some(d))
  let results = first.findings
  assert_eq(results.length(), 6)
  assert_true(
    results[0].evidence is { "mass_g": Number(m, ..), .. } &&
    (m - 361.728).abs() < 1.0e-6,
  )
  assert_eq(results[1].rows[0].2, "12 mm")
  assert_eq(results[2].disposition, "sample")
  assert_eq(results[2].rows[0].2, "12 mm")
  assert_eq(results[2].rows[1].2, "90 °")
  assert_eq(results[3].disposition, "separated")
  assert_eq(results[4].disposition, "within")
  let next = first.change(support(first, 0, "plate/top"), Offset(-2))
  assert_true(!next.findings[0].reused && next.findings[5].reused)
  assert_eq(next.findings[1].rows[0].2, "10 mm")
  assert_eq(next.findings[2].disposition, "review")
  assert_eq(next.findings[4].disposition, "review")
  s.accept(next)
  let r = Studio::new(@json.parse(s.journal().stringify()), 800, 600)
  assert_eq(r.design.findings[4].evidence, next.findings[4].evidence)
  r.action(OpenTool(Results))
  let paint = Paint::open(1234, 730)
  defer paint.close()
  ignore(r.panel(paint))
  if @env.get_env_var("MOONMOLD_STUDIO_EVIDENCE") is Some(dir) {
    @fs.write_bytes_to_file(dir + "/checks.png", paint.canvas.png())
    @fs.write_string_to_file(
      dir + "/inspection.json",
      r.design.inspection().stringify(indent=2) + "\n",
    )
  }
}

///|
test "probe distinguishes reversed access and cylindrical curvature from a flat face" {
  let s = example()
  let d = s.design
  let top = d.reference(support(d, 0, "plate/top"))
  let f = Gauge::Local(top, v(0, 0, -1), 0, 0).inspect(d)
  assert_eq(f.disposition, "review")
  let body = d.parts[0].body
  for i, face in body.faces {
    if face.surface is Cylinder(_, _) {
      let k = body.bind("mount", Face, i)
      let p = body.probe("mount", k, v(0, 0, 1))
      assert_eq(p.principal_abs_per_mm, Some((0.0, 0.125)))
      return
    }
  }
  fail("No bore")
}

///|
test "adding and removing an inspection changes history without editing geometry" {
  let s = paired()
  let before = s.design.source
  s.action(OpenTool(Weight))
  s.action(CommandAction(1))
  assert_true(s.draft is Some(d) && d.findings.length() == 1)
  s.action(CommandAction(2))
  assert_eq(s.design.source, before)
  s.action(OpenTool(Results))
  s.action(CommandAction(1))
  s.action(CommandAction(2))
  assert_true(s.design.findings.is_empty())
  s.action(Undo)
  assert_eq(s.design.findings.length(), 1)
}

///|
test "review the mounted bracket after the dimensional revision" {
  let s = Studio::new(
    @json.parse(@fs.read_file_to_string("fixtures/studio/assembly.mold.json")),
    800,
    600,
  )
  let d = s.design
  let body = d.parts[0].body
  let bottom = body.faces.search_by(f => {
    f.sources.any(tag => tag.has_suffix("/bottom")) &&
    f.surface is Plane(p, _) &&
    p.z.abs() < 1.0e-7
  })
  guard bottom is Some(i) else { fail("No bracket base") }
  let zero = body.bind(d.parts[0].id, Face, i)
  let cap = d.timeline.joints()[0].base
  let gauge = Gauge::Distance(zero, cap)
  let height = gauge.inspect(d)
  assert_eq(height.rows[3].2, "24 mm")
  let a = Station::new(s, Weight)
  let with_mass = a.inspect(s)
  let density = with_mass.findings[0].evidence
  assert_true(density is { "mass_g": Number(m, ..), .. } && m > 600 && m < 602)
  let stack = Gauge::Stack([zero, cap], v(0, 0, 1), 23.8, 0.1)
  assert_eq(stack.inspect(d).disposition, "within")
  let measured = [with_mass.findings[0], height, stack.inspect(d)]
  let reviewed = Design::{
    ..with_mass,
    findings: measured,
    timeline: { ..d.timeline, gauges: Some(measured.map(f => f.request)), },
  }
  s.accept(reviewed)
  if @env.get_env_var("MOONMOLD_STUDIO_EVIDENCE") is Some(dir) {
    @fs.write_string_to_file(
      dir + "/reviewed.mold.json",
      s.journal().stringify(indent=2) + "\n",
    )
    @fs.write_string_to_file(
      dir + "/bracket.inspection.json",
      reviewed.inspection().stringify(indent=2) + "\n",
    )
  }
}
