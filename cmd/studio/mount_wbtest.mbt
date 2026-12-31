///|
fn bracket_assembly() -> Studio raise {
  let book : Journal = @json.from_json(
    @json.parse(@fs.read_file_to_string("fixtures/studio/bracket.mold.json")),
  )
  let q = empty_profile(XY).draw(Rectangle, [v(60, 0, 0), v(80, 6, 0)])
  let shape = q.plan.solve(q.points).cells()[0].key
  let sk = book.design.sketches().length()
  let t = book.design
    .sketch(sk, q)
    .make("", {
      sketch: sk,
      region: shape,
      tool: OneSide,
      mode: Create,
      amount: 5,
      second: 0,
      stop: None,
    })
  let s = Studio::new(
    Json(Journal::{ ..book, design: t, undo: book.undo + [book.design], }),
    800,
    600,
  )
  let a = s.design.parts[0]
  let b = s.design.parts[1]
  let top = a.body.faces.search_by(f => {
    f.surface is Plane(p, _) &&
    (p.z - 24).abs() < 1.0e-7 &&
    f.sources.any(tag => tag.has_suffix("/top"))
  })
  let bottom = b.body.faces.search_by(f => {
    f.sources.any(tag => tag.has_suffix("/bottom"))
  })
  guard top is Some(i) && bottom is Some(j) else { fail("Missing mount faces") }
  s.action(OpenTool(Attach))
  let station = s.station.unwrap()
  station.picks.push({ part: 0, kind: Face, index: i, })
  station.picks.push({ part: 1, kind: Face, index: j, })
  station.command(s, 1)
  station.command(s, 2)
  s
}

///|
test "mount a second component on the actual rib after changing thread spacing and plate thickness" {
  let s = bracket_assembly()
  let (lo, hi) = s.design.parts[1].body.bounds()
  assert_true((lo.z - 24).abs() < 1.0e-6 && (hi.z - 29).abs() < 1.0e-6)
  assert_eq(s.design.rig.unwrap().remaining, 0)
  if @env.get_env_var("MOONMOLD_STUDIO_EVIDENCE") is Some(dir) {
    @fs.write_string_to_file(
      dir + "/assembly.mold.json",
      s.journal().stringify(indent=2) + "\n",
    )
    s.action(View(0))
    let p = Paint::open(1234, 730)
    defer p.close()
    ignore(s.panel(p))
    @fs.write_bytes_to_file(dir + "/assembly.png", p.canvas.png())
  }
}
