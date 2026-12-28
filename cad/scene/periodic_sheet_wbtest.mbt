///|
test "seam split and recovery retain both trim producers across STEP and replay" {
  let c = sheet_line(v(10, 0, 0), v(10, 0, 8))
  let base = @brep.Sheet::Turn(c, v(0, 0, 0), v(0, 0, 1), 360)
  let slot = named_apertures()[1]
  let mut cache = None
  let mut original = ""
  for index, x in [0.945, 1.0, 1.04, 0.945] {
    let hole = @brep.SheetLoop::{
      name: "vent",
      outer: false,
      edges: oval_section(0, 0.085).map(c => {
        c.placed(@solid.translation(v(x, 0.46, 0)))
      }),
    }
    let sheet = @brep.Sheet::Bound(base, [slot, hole])
    if index == 0 {
      guard inspect_charts(Json(sheet).stringify())
        is { "schema": "moonmold.sheet-charts.v1", "charts": [_, _], .. } else {
        fail("missing seam charts")
      }
    }
    let recipe = if index == 1 {
      @brep.Sheet::Restore(sheet, "drain")
    } else {
      sheet
    }
    let form = Form::Feature("pipe", Freeform(SheetSkin(recipe, 1.25, 0.001)))
    let live = compiled([form], cache)
    cache = Some(live)
    let body = live.exact.boundary(0)
    body.validate()
    for name in ["vent", "drain"] {
      for i in 0..<4 {
        let key = "pipe/loop/" + name + "/" + i.to_string()
        assert_eq(
          body.faces.any(f => f.sources.contains(key)),
          index != 1 || name != "drain",
        )
      }
    }
    let bytes = exported([form])
    if index == 0 {
      original = bytes
      let received = decode_scene(import_step(bytes).stringify())
      let source = Json(Scene::{
        ..received,
        objects: [{ ..received.objects[0], shape: form, }],
      }).stringify()
      guard recover_sheet(source, bytes, None)
        is { "faces": Array(matches), .. } &&
        matches.length() == body.faces.length() else {
        fail("missing STEP match")
      }
      let revision = decode_scene(
        recover_sheet(source, bytes, Some("vent")).stringify(),
      )
      let restored = boundary_for(revision.objects[0].shape)
      assert_true(
        restored.properties().volume_mm3 > body.properties().volume_mm3,
      )
      assert_true(
        restored.faces.any(f => f.sources.contains("pipe/loop/drain/1")),
      )
      assert_false(
        restored.faces.any(f => f.sources.contains("pipe/loop/vent/1")),
      )
      assert_true(
        (Some(recover_sheet(source, bytes, Some("retired"))) catch {
          _ => None
        })
        is None,
      )
      let stale = exported([Move(v(0, 0, 0.5), form)])
      assert_true(
        (Some(recover_sheet(source, stale, Some("vent"))) catch { _ => None })
        is None,
      )
    }
    if index == 3 {
      assert_eq(bytes, original)
    }
    if index == 0 || index == 1 {
      let decoded = decode_scene(import_step(bytes).stringify())
      let reopened = boundary_for(decoded.objects[0].shape)
      reopened.validate()
      let a = body.properties()
      let b = reopened.properties()
      assert_true((a.volume_mm3 - b.volume_mm3).abs() < 1.0e-6)
      assert_true((a.area_mm2 - b.area_mm2).abs() < 1.0e-6)
    }
  }
}
