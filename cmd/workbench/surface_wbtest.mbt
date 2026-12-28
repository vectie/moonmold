///|
fn revision(d : Desk, payload : String) -> Unit raise {
  d.edit(fields(@utf8.encode("version=\{d.version}&\{payload}")))
}

///|
fn round_trip_volume(d : Desk, expected : Double) -> Unit raise {
  let input = d.model.source.stringify()
  let body = compile_model(read_source(@scene.step_text(input)))
  for m in [d.model, compile_model(read_source(input)), body] {
    let volume = m.parts[d.selected].volume
    guard (volume - expected).abs() < 1.0e-6 else {
      fail("volume \{volume} expected \{expected}")
    }
  }
}

///|
test "edit both Gordon families, replay and exchange exact material" {
  let d = Desk::open(sample())
  revision(
    d, "action=newsurface&kind=network&u=3&v=3&width=10&depth=8&height=6&rise=0",
  )
  round_trip_volume(d, 480)
  revision(d, "action=select&index=4")
  revision(d, "action=point&pz=10")
  // Center natural cubic cardinal integrates to 5/8. Each symmetric
  // quintic station bump integrates to 1/2. Subtract the tensor overlap.
  round_trip_volume(d, 80 * (6 + 4 * (2 * 0.625 * 0.5 - 0.625 * 0.625)))
  guard d.surface() is Some({ grid: Crossing(us, r, vs, g), .. }) else {
    fail("missing controls")
  }
  for i, u in us {
    for j, t in vs {
      let p = @solid.v(10 * u, 8 * t, if i == 1 && j == 1 { 10 } else { 6 })
      assert_true(p.sub(r[i].at(t).point).length() < 1.0e-9)
      assert_true(p.sub(g[j].at(u).point).length() < 1.0e-9)
    }
  }
  let saved = d.model.source.stringify()
  revision(d, "action=undo")
  round_trip_volume(d, 480)
  revision(d, "action=redo")
  assert_eq(d.model.source.stringify(), saved)
  revision(d, "action=point&pz=6")
  round_trip_volume(d, 480)
}

///|
test "add a net, edit one pole and retain translation through exact refinement" {
  let d = Desk::open(sample())
  let original = d.model.parts[0].shape
  revision(
    d, "action=surface&kind=net&u=3&v=4&width=10&depth=9&height=6&rise=0",
  )
  assert_eq(d.selected, 1)
  revision(d, "action=select&index=5")
  revision(d, "action=point&px=5&py=3&pz=10&weight=1")
  round_trip_volume(d, 570)
  for
    action in [
      "insert&axis=u&knot=0.32", "elevate&axis=v", "insert&axis=v&knot=0.5", "elevate&axis=u",
    ] {
    revision(d, "action=" + action)
    round_trip_volume(d, 570)
    assert_eq(d.model.parts[0].shape, original)
    assert_true(d.model.parts[1].shape is ["Move", _, ["SplinePad", _]])
  }
}

///|
test "inclined NURBS and Gordon surfaces distinguish normal from vertical thickness" {
  for kind in ["net", "network"] {
    let d = Desk::open(sample())
    revision(
      d,
      "action=newsurface&kind=" +
      kind +
      "&u=2&v=2&width=10&depth=8&height=2&rise=0",
    )
    for index in ["2", "3"] {
      revision(d, "action=select&index=" + index)
      let y = if index == "2" { "0" } else { "8" }
      revision(d, "action=point&px=10&py=" + y + "&pz=9.5&weight=1")
    }
    if kind == "net" {
      round_trip_volume(d, 460)
      revision(d, "action=skin&mode=z&thickness=2")
      round_trip_volume(d, 160)
      revision(d, "action=skin&mode=normal&thickness=2&tolerance=0.001")
      round_trip_volume(d, 200)
      revision(d, "action=skin&mode=normal&thickness=-2&tolerance=0.001")
      round_trip_volume(d, 200)
    } else {
      // The local crossing edit preserves original derivatives. Supply a
      // straight ramp for the independent area check.
      let ts = [0.0, 1]
      let rows = ts.map(x => {
        @nurbs.spline(ts, ts.map(y => @solid.v(10 * x, 8 * y, 2 + 7.5 * x)))
      })
      let guides = ts.map(y => {
        @nurbs.spline(ts, ts.map(x => @solid.v(10 * x, 8 * y, 2 + 7.5 * x)))
      })
      let shape : Json = [
        "Feature",
        "ramp",
        [
          "Freeform",
          ["NetworkPad", Json(ts), Json(rows), Json(ts), Json(guides)],
        ],
      ]
      d.commit(scene_of([part("a", "alloy", 12345, shape)], analytic=true), 0)
      revision(d, "action=skin&mode=normal&thickness=2&tolerance=0.001")
      round_trip_volume(d, 200)
      assert_true(
        d.model.parts[0].shape
        is [
          "Feature",
          "ramp",
          ["Freeform", ["SheetSkin", ["Network", ..], _, _]],
        ],
      )
    }
    revision(d, "action=skin&mode=pad")
    round_trip_volume(d, 460)
  }
}

///|
test "weighted pad edits stay atomic and preserve the nested feature and view" {
  let raw = new_surface(false, 3, 3, 10, 8, 6, 3)
  let shape = moved(16, -4, 8, ["Feature", "crown", raw])
  let d = Desk::open(scene_of([part("cap", "alloy", 42, shape)], analytic=true))
  let a = d.page(None)
  assert_true(a.contains("aria-label='Pole U2 V2'"))
  assert_false(a.contains("<script"))
  assert_true(d.points()[4] == @solid.v(21, 0, 17))
  revision(d, "action=locate&u=2&v=2")
  revision(d, "action=point&px=4&py=3&pz=11&weight=0.6&track=v")
  guard d.surface() is Some({ grid: Net(s), .. }) else { fail("Expected net") }
  for i, row in s.net {
    for j, q in row {
      if i == 1 {
        assert_eq(q.point.x, 4)
      }
      if j == 1 {
        assert_eq(q.point.y, 3)
      }
      assert_eq(q.weight, if j == 1 { 0.6 } else { 1 })
      assert_eq(q.point.z, if i == 1 && j == 1 { 11 } else { 6 })
    }
  }
  assert_true(
    d.model.parts[0].shape
    is ["Move", _, ["Feature", "crown", ["SplinePad", _]]],
  )
  let accepted = d.model.source.stringify()
  let count = d.undo.length()
  for
    bad in [
      "point&px=-2&py=3&pz=11&weight=1", "point&px=4&py=3&pz=11&weight=-1", "locate&u=0&v=3",
      "select&index=9", "insert&knot=1&axis=v", "skin&mode=normal&thickness=0&tolerance=0.001",
    ] {
    assert_true(
      try {
        revision(d, "action=" + bad)
        false
      } catch {
        _ => true
      },
    )
    assert_eq(d.version, 2)
    assert_eq(d.undo.length(), count)
    assert_eq(d.model.source.stringify(), accepted)
  }
  revision(d, "action=handles")
  assert_true(d.points().is_empty())
  assert_false(d.page(None).contains("class=pin"))
  revision(d, "action=undo")
  assert_eq(d.model.parts[0].shape, shape)
  revision(d, "action=redo")
  assert_eq(d.model.source.stringify(), accepted)
}

///|
test "edit both operands of a tracked trim without replacing its region keys" {
  let src = read_source(
    @fs.read_file_to_string("fixtures/kernel/follow-trim.scene.json"),
  )
  let d = Desk::open(src)
  let original = d.model.parts[0]
  guard original.shape is ["FollowTrim", a, b, keys] else {
    fail("Expected a tracked trim")
  }
  assert_eq(original.surfaces.length(), 2)
  assert_true(d.page(None).contains("2 · basin"))
  revision(d, "action=branch&branch=1")
  revision(d, "action=point&px=5&py=4&pz=7.40&weight=1")
  guard d.model.parts[0].shape is ["FollowTrim", l, r, choices] else {
    fail("Lost operation")
  }
  assert_eq(d.branch, 1)
  assert_eq(a, l)
  assert_true(r != b)
  assert_eq(keys, choices)
  revision(d, "action=branch&branch=0")
  let accepted = d.model.source
  let before = d.undo.length()
  revision(d, "action=point&px=5&py=4&pz=6.60&weight=1")
  guard d.pending is Some(Regions(proposal)) && proposal.changed() else {
    fail("Expected changed boundaries")
  }
  assert_true(d.page(None).contains("Choose a surface for each region"))
  assert_eq(proposal.regions.length(), 1)
  assert_true(d.page(None).contains("3 → 1"))
  assert_eq(d.model.source, accepted)
  assert_eq(d.undo.length(), before)
  assert_true(
    try {
      revision(d, "action=resolve")
      false
    } catch {
      _ => true
    },
  )
  revision(d, "action=cancel")
  assert_eq(d.model.source, accepted)
  assert_eq(d.undo.length(), before)
  revision(d, "action=point&px=5&py=4&pz=6.60&weight=1")
  let selected = StringBuilder()
  for k, _ in proposal.regions {
    selected.write_string("&cell-\{k}=a")
  }
  revision(d, "action=resolve" + selected.to_string())
  assert_true(d.pending is None)
  assert_true(d.model.source != accepted)
  revision(d, "action=point&px=5&py=4&pz=6.60&weight=2.25")
  assert_true(d.page(None).contains("Choose…"))
  assert_true(d.page(None).contains("1 → 3"))
  revision(d, "action=cancel")
  revision(d, "action=undo")
  assert_eq(d.model.source, accepted)
  revision(d, "action=point&px=5&py=4&pz=6.60&weight=2.25")
  guard d.model.parts[0].shape is ["FollowTrim", left, right, same] else {
    fail("Lost operation")
  }
  assert_true(left != a)
  assert_eq(r, right)
  assert_eq(keys, same)
  assert_true((original.volume - d.model.parts[0].volume).abs() > 1.0e-6)
  round_trip_volume(d, d.model.parts[0].volume)
  revision(d, "action=undo")
  revision(d, "action=undo")
  assert_eq(d.model.source, src)
}

///|
test "a rectangular sheet trim survives a free XYZ and rational pole edit" {
  guard new_surface(false, 3, 3, 10, 8, 2, 0) is ["SplinePad", data] else {
    fail("Expected net")
  }
  let leaf : Json = ["Trim", ["Net", data], 0.1, 0.9, 0.25, 0.75]
  let shape : Json = ["Freeform", ["SheetSkin", leaf, 1, 0.001]]
  let d = Desk::open(scene_of([part("c", "stone", 123, shape)], analytic=true))
  guard d.surface() is Some(e) else { fail("Missing editable input") }
  assert_true(e.body is None)
  round_trip_volume(d, 32)
  revision(d, "action=point&px=5.1&py=4.1&pz=2.1&weight=0.98")
  assert_true(
    d.model.parts[0].shape
    is [
      "Freeform",
      ["SheetSkin", ["Trim", ["Net", _], 0.1, 0.9, 0.25, 0.75], 1, 0.001],
    ],
  )
  assert_false(d.page(None).contains("Apply thickness"))
  round_trip_volume(d, d.model.parts[0].volume)
}
