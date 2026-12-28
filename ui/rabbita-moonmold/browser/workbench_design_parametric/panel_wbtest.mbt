///|
test "trimmed panel edits use stable loop ids through replay, height changes and reversal" {
  let oval = PanelLoop::{
    id: 1,
    outer: false,
    restored: false,
    curve: Oval(0.28, 0.5, 0.2, 0.24),
  }
  let slot = PanelLoop::{
    ..oval,
    id: 3,
    curve: Outline(
      [vec(0.6, 0.4, 0), vec(0.8, 0.4, 0), vec(0.8, 0.6, 0), vec(0.6, 0.6, 0)],
      false,
    ),
  }
  let spec = PanelSpec::{ thickness: 1.2, next: 4, loops: [slot, oval], }
  let base = {
    ..new_section(1, New),
    form: Panel(Array::make(9, 6.0), 0.5, 0.5, spec),
  }
  let cache = SectionCompiler::new()
  fn volume(layer : Section) -> Double raise {
    let g = geometry_record(native(Json(geom_fixture([layer]))))
    let shape = compile_geometry(g, None, None, session=cache).0
    assert_eq(shape, compile_geometry(g, None, None).0)
    let body = @scene.boundary(shape)
    body.validate()
    body.properties().volume_mm3
  }
  fn propose(s : Section, op : String, n : Double) -> Section raise {
    freeform_suggestion(s, op, {
      "schema": "moonmold.freeform-plan.v1",
      "model": "qwen3:4b-instruct",
      "plan": { "steps": [{ "op": op, "args": [n] }], "question": "" },
    })
  }
  let restored = propose(base, "restore_loop", 1)
  let reversed = propose(restored, "thickness", -2)
  let again = propose(reversed, "trim_loop", 1)
  let full = 48.0 * 30
  let area = full * (0.96 - @math.PI * 0.012)
  for
    (layer, expected) in [
      (base, area * 1.2),
      (restored, full * 0.96 * 1.2),
      (reversed, full * 0.96 * 2),
      (again, area * 2),
    ] {
    assert_true((volume(layer) - expected).abs() < 1.0e-6)
  }
  let bent = base.with_freeform_step({ op: "height", args: [2, 2, 9], })
  assert_true((volume(bent) - area * 1.2).abs() > 1)
  assert_true((volume(base) - area * 1.2).abs() < 1.0e-6)
  for (op, n) in [("restore_loop", 2.0), ("thickness", 0), ("trim_loop", 1.5)] {
    assert_true((Some(propose(base, op, n)) catch { _ => None }) is None)
  }
}

///|
test "normal fitting on the edited cover agrees with independent graph integration" {
  let loops : Array[PanelLoop] = [
    { id: 1, outer: false, restored: false, curve: Oval(0.32, 0.5, 0.2, 0.24), },
    {
      id: 2,
      outer: false,
      restored: false,
      curve: Outline(
        [
          vec(0.62, 0.38, 0),
          vec(0.82, 0.4, 0),
          vec(0.80, 0.62, 0),
          vec(0.62, 0.6, 0),
        ],
        true,
      ),
    },
  ]
  let form = ShapeOp::Panel([6, 8, 6, 6, 9, 6, 6, 8, 6], 0.5, 0.5, {
    thickness: 1.2,
    next: 3,
    loops,
  })
  let g = geom_fixture([{ ..new_section(1, New), form, }])
  let cover = @scene.boundary(compile_geometry(g, None, None).0)
  // Integrate the parallel-surface Jacobian of z=6+f(u)(2+f(v))
  // over the rectangle less the oval and cubic wire. See the sheet trial.
  assert_true((cover.properties().volume_mm3 - 1586.768132).abs() < 0.1)
}
