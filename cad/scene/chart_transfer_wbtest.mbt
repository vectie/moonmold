///|
// Substitute U=u+h u(1-u)v(1-v), V=v-0.4 u(1-u)v(1-v) on both
// planar caps. Leave every 3D trim and all wall surfaces intact.
fn warped_apertures(parent : Form, h : Double) -> Form raise {
  let raw = decode_scene(import_step(exported([parent])).stringify())
  guard raw.objects[0].shape is Imported(faces) else { fail("missing cover") }
  let basis = @nurbs.bezier(2)
  let mut caps = 0
  let revised = faces.map(f => {
    guard f.surface is Spline(s) && f.loops.length() == 3 else { return f }
    caps += 1
    let net = Array::makei(3, i => {
      Array::makei(3, j => {
        let r = if i == 1 && j == 1 { 0.25 } else { 0.0 }
        let point = s.at(i.to_double() / 2 + h * r, j.to_double() / 2 - 0.4 * r).point
        @nurbs.Pole::{ point, weight: 1, }
      })
    })
    let cap = @nurbs.surface(basis, basis, net)
    { ..f, surface: Spline(cap), }
  })
  guard caps == 2 else { fail("missing both caps") }
  Imported(revised.rev())
}

///|
test "restore either opening after nonlinear UV transfer, wall splits and a change of face order" {
  let original = partition_sheet([])
  let revised = warped_apertures(partition_sheet([0.27, 0.68]), 0.6)
  let step = exported([revised])
  let db = read_exchange(step)
  let count = db.rows.values().filter(rows => rows is [("PCURVE", _)]).count()
  assert_eq(count, 2 * boundary_for(revised).edges.length())
  let imported = decode_scene(import_step(step).stringify())
  let source = Json(Scene::{
    ..imported,
    objects: [{ ..imported.objects[0], shape: original, }],
  }).stringify()
  guard recover_sheet(source, step, None)
    is { "schema": "moonmold.sheet-recovery.v2", "faces": Array(pairs), .. } else {
    fail("missing split")
  }
  assert_eq(pairs.length(), 18)
  guard match_sheet(Json(revised), exported([original]))
    is { "schema": "moonmold.sheet-recovery.v2", "faces": Array(back), .. } else {
    fail("missing merge")
  }
  assert_eq(back.length(), 18)
  // Fractions of the 10 by 8 cap, from the circle and signed polygon area.
  let vent = 3.141592653589793 * 0.11 * 0.11
  let drain = 0.0568
  for shape in [original, imported.objects[0].shape] {
    assert_true(
      (boundary_for(shape).properties().volume_mm3 - 120 * (1 - vent - drain)).abs() <
      1.0e-6,
    )
  }
  for
    (name, other, remaining) in [
      ("vent", "drain", drain),
      ("drain", "vent", vent),
    ] {
    let changed = decode_scene(
      recover_sheet(source, step, Some(name)).stringify(),
    )
    let part = boundary_for(changed.objects[0].shape)
    part.validate()
    assert_true(
      (part.properties().volume_mm3 - 120 * (1 - remaining)).abs() < 1.0e-6,
    )
    assert_true(
      part.faces.any(f => f.sources.contains("panel/loop/" + other + "/0")),
    )
    assert_false(
      part.faces.any(f => f.sources.contains("panel/loop/" + name + "/0")),
    )
  }
  let moved = warped_apertures(partition_sheet([0.27, 0.68], delta=0.005), 0.6)
  for stale in [exported([moved]), exported([revised, revised])] {
    assert_true(
      (Some(recover_sheet(source, stale, Some("drain"))) catch { _ => None })
      is None,
    )
  }
}
