///|
test "crossing a sleeve seam with the same opening and changing the radius from a typed edit" {
  let cut = PanelLoop::{
    id: 1,
    outer: false,
    restored: false,
    curve: Oval(0.95, 0.5, 0.2, 0.24),
  }
  let spec = PanelSpec::{ thickness: 1.2, next: 2, loops: [cut], }
  let sleeve = { ..new_section(1, New), form: Sleeve(0, spec), }
  let drag = LoopDrag::{
    start: sleeve,
    index: 0,
    point: 0,
    scale: vec(480, 300, 0),
  }
  let moved = drag.shift(48, 0)
  let cache = SectionCompiler::new()
  fn measure(s : Section) -> Double raise {
    let g = geometry_record(native(Json(geom_fixture([s]))))
    let shape = compile_geometry(g, None, None, session=cache).0
    let b = @scene.boundary(shape)
    b.validate()
    b.properties().volume_mm3
  }
  let a = measure(sleeve)
  let b = measure(moved)
  assert_true((a - b).abs() < 1.0e-6)
  let c = freeform_suggestion(moved, "increase the middle radius by 1 mm", {
    "schema": "moonmold.freeform-plan.v1",
    "model": "qwen3:4b-instruct",
    "plan": { "steps": [{ "op": "bulge", "args": [1] }], "question": "" },
  })
  assert_true(measure(c) > b)
  let restored = moved.with_freeform_step({ op: "restore_loop", args: [1], })
  let full = measure(restored)
  assert_true(
    full > b && (full - 30.0 * (48.0 * 1.2 + @math.PI * 1.2 * 1.2)).abs() < 0.1,
  )
  assert_true(
    measure(restored.with_freeform_step({ op: "trim_loop", args: [1], })) == b,
  )
}
