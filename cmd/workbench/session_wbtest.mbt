///|
test "native form edits a bore, regenerates STEP and preserves history" {
  let d = Desk::open(sample())
  let original = d.model.parts[0].volume
  let edit = fields(b"version=0&action=apply&bore-0=10&bore-1=14&x=-5&y=10&z=3")
  d.edit(edit)
  let changed = d.model.parts[0].volume
  assert_true((changed - original - 288.0 * 3.141592653589793).abs() < 1.0e-6)
  let step = @scene.step_text(d.model.source.stringify())
  let reopened = compile_model(read_source(step))
  assert_true((reopened.parts[0].volume - changed).abs() < 1.0e-6)
  assert_true(
    try {
      d.edit(edit)
      false
    } catch {
      _ => true
    },
  )
  assert_eq(d.version, 1)
  d.edit({ "action": "undo", "version": "1" })
  assert_eq(d.model.parts[0].volume, original)
  d.edit({ "action": "redo", "version": "2" })
  assert_eq(d.model.parts[0].volume, changed)
}

///|
test "apply no invalid draft and keep the previous undo point" {
  let d = Desk::open(sample())
  d.edit({ "action": "newbox", "version": "0" })
  let saved = d.model.source.stringify()
  for
    payload in [
      b"action=apply&width=50&height=-1&depth=3&x=0&y=0&z=0&version=1", b"action=source&text=%7B%7D&version=1",
      b"action=delete&version=1", b"action=pick&index=2&version=1", b"action=source&action=box&version=1",
    ] {
    assert_true(
      try {
        d.edit(fields(payload))
        false
      } catch {
        _ => true
      },
    )
    assert_eq(d.model.source.stringify(), saved)
    assert_eq(d.version, 1)
  }
  d.edit(
    fields(b"action=apply&width=50&height=10&depth=3&x=-1&y=0&z=0&version=1"),
  )
  assert_true((d.model.parts[0].volume - 1500).abs() < 1.0e-7)
  d.edit({ "action": "cylinder", "version": "2" })
  assert_eq(d.selected, 1)
  assert_eq(d.model.parts.length(), 2)
  d.edit({ "action": "delete", "version": "3" })
  assert_eq(d.model.parts.length(), 1)
  d.edit({ "action": "undo", "version": "4" })
  d.edit({ "action": "pick", "index": "0", "version": "5" })
  assert_eq(d.selected, 0)
  d.edit({ "action": "newcylinder", "version": "6" })
  assert_true(d.redo.is_empty())
}

///|
test "static page and projected views use the accepted model" {
  let d = Desk::open(sample())
  let en = d.page(None)
  assert_false(en.contains("<script"))
  assert_true(en.contains("Export STEP"))
  d.edit({ "action": "language", "version": "0" })
  let zh = d.page(Some("<test>"))
  assert_true(zh.contains("导出 STEP") && zh.contains("&lt;test&gt;"))
  assert_eq(fields(b"text=%E6%9B%B2%E9%9D%A2+%2B")["text"], "曲面 +")
  let mesh_preview = d.viewport().png()
  assert_eq(mesh_preview[0], b'\x89')
  d.angle = "top"
  assert_true(mesh_preview != d.viewport().png())
}

///|
test "typed building dimensions retain centred placement and colour" {
  let model = compile_model(
    plan_scene({
      "schema": "moonmold-building-plan-v1",
      "units": "mm",
      "coordinateFrame": "z-up-right-handed",
      "components": [
        {
          "id": "slab",
          "materialId": "regolith-composite-unknown",
          "kind": "box",
          "dimensions": { "widthMm": 8000, "depthMm": 12000, "heightMm": 300 },
          "position": { "xMm": 0, "yMm": 0, "zMm": 150 },
        },
        {
          "id": "tube",
          "materialId": "pressure-shell-unknown",
          "kind": "cylinder",
          "dimensions": { "radiusMm": 4000, "heightMm": 12000, "sides": 64 },
          "position": { "xMm": 0, "yMm": 0, "zMm": 4000 },
        },
      ],
    }),
  )
  assert_eq(model.parts[0].color, 9990590)
  assert_eq(model.parts[1].color, 9922758)
  assert_eq(
    model.parts[0].shape,
    moved(-4000, -6000, 0, ["Box", 8000, 12000, 300]),
  )
  assert_eq(
    model.parts[1].shape,
    moved(0, 0, -2000, ["Cylinder", 8000, 8000, 12000, 64]),
  )
}
