///|
fn station_example(name : String) -> Desk raise {
  Desk::open(
    read_source(
      @fs.read_file_to_string("fixtures/kernel/" + name + ".scene.json"),
    ),
  )
}

///|
test "sample twisted passage walls without a second fit, reopen, remove, and edit" {
  let d = station_example("bent-passage")
  revision(d, "action=route&twist=35&tolerance=0.01&xx=1&xy=0&xz=0")
  revision(d, "action=branch&branch=1")
  revision(d, "action=locate&u=2&v=1")
  revision(d, "action=contour&cx=0.5&cy=-0.5&sx=125&sy=125&angle=0")
  let before = d.model.source
  let first = d.model.parts[0]
  let step = @scene.step_text(before.stringify())
  assert_true((first.volume - 1466.6818749265788).abs() < 1.0e-6)
  revision(d, "action=station&station=0.375")
  revision(d, "action=station&station=0.175")
  assert_true(d.model.revision.part(0).2 && d.model.revision.step == step)
  let saved = d.model.source
  let fresh = Desk::open(read_source(saved.stringify()))
  assert_true(fresh.model.parts[0].volume == first.volume)
  assert_true(@scene.step_text(saved.stringify()) == step)
  for k in [0, 1] {
    revision(fresh, "action=branch&branch=\{k}")
    let s = section_set(fresh)
    assert_eq(s.ts, [0.0, 0.175, 0.375, 0.5, 1])
    guard fresh.surface() is Some(e) else { fail("Select the section") }
    assert_true(e.walls == first.surfaces[k].walls)
    let n = s.rows[0].length()
    let points = fresh.points()
    for i, t in s.ts {
      for j, wall in e.walls {
        assert_true(
          points[i * n + j].sub(wall.at(t, 0).point).length() < 1.0e-9,
        )
      }
    }
  }
  revision(fresh, "action=locate&u=2&v=1")
  revision(fresh, "action=unmark")
  revision(fresh, "action=unmark")
  assert_eq(fresh.model.source, before)
  revision(d, "action=language")
  assert_true(d.page(None).contains("移除参考截面"))
  revision(d, "action=editprofile")
  revision(d, "action=useprofile")
  assert_eq(d.model.source, saved)
  revision(d, "action=contour&cx=0&cy=0&sx=90&sy=90&angle=0")
  assert_false(d.model.source.stringify().contains("Stations"))
  assert_false(d.model.revision.part(0).2)
  assert_true(
    d.model.revision.step == @scene.step_text(d.model.source.stringify()),
  )
  assert_true((d.model.parts[0].volume - first.volume).abs() > 0.001)
  assert_eq(section_set(d).rows.length(), 5)
  revision(d, "action=undo")
  assert_eq(d.model.source, saved)
}

///|
test "repeated reference creation is order independent and path changes keep it live" {
  let a = station_example("driven-sweep")
  let b = station_example("driven-sweep")
  for t in ["0.22", "0.69", "0.8"] {
    revision(a, "action=station&station=" + t)
  }
  for t in ["0.8", "0.22", "0.69"] {
    revision(b, "action=station&station=" + t)
  }
  assert_eq(a.model.source, b.model.source)
  let before = a.model.source
  let version = a.version
  for
    op in [
      "station&station=0", "station&station=0.69", "station&station=1", "station&station=-1",
    ] {
    assert_true(
      try {
        revision(a, "action=" + op)
        false
      } catch {
        _ => true
      },
    )
    assert_true(a.model.source == before && a.version == version)
  }
  revision(a, "action=route&xx=0&xy=1&xz=0&twist=0&tolerance=0.01")
  revision(a, "action=branch&branch=1")
  revision(a, "action=dimension&rule=2&d=18")
  round_trip_volume(a, 720)
  revision(a, "action=branch&branch=0")
  assert_true(a.model.source.stringify().contains("Stations"))
  assert_eq(section_set(a).ts, [0.0, 0.22, 0.69, 0.8, 1])
  revision(a, "action=locate&u=1&v=1")
  assert_true(
    try {
      revision(a, "action=unmark")
      false
    } catch {
      _ => true
    },
  )
  revision(a, "action=table")
  guard a.sizes is Some(grid) else { fail("Expected size table") }
  let options = grid.grid.parameters(0, reset=false)
  guard options.search_by(p => p.3 == "Path2") is Some(i) else {
    fail("Missing path driver")
  }
  revision(a, "action=sizes&structure=add&parameter=\{options[i].0}")
  revision(a, "action=sizes&n0=15")
  guard grid.selected() is Some(row) else { fail("Missing row") }
  assert_true(row.stringify().contains("Stations"))
  round_trip_volume(Desk::open(row), 600)
}

///|
test "reference station preserves a sleeve and downstream cap references" {
  let d = station_example("sleeve")
  let original = d.model.source
  let step = @scene.step_text(original.stringify())
  revision(d, "action=station&station=0.376")
  assert_true(@scene.step_text(d.model.source.stringify()) == step)
  revision(d, "action=solid")
  assert_true(d.page(None).contains("Open both ends"))
  revision(d, "action=sleeve&wall=1.5&tolerance=0.01")
  assert_true(@scene.step_text(d.model.source.stringify()) == step)
  revision(d, "action=locate&u=2&v=1")
  guard section_set(d).ts.search_by(t => t == 0.376) is Some(index) else {
    fail("Missing reference")
  }
  revision(d, "action=locate&u=\{index+1}&v=1")
  revision(d, "action=unmark")
  assert_eq(d.model.source, original)
}
