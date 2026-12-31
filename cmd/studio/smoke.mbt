///|
// Exercise the installed executable's event path and actual depth buffer.
fn Studio::smoke(s : Studio) -> Unit raise {
  s.action(View(1))
  let source = s.design.source
  let frame = s.frame()
  let b = s.camera.basis().project(v(18, 28, 12))
  guard frame.pick(s.design, b.x.to_int(), b.y.to_int(), None) is None else {
    fail("Through hole was occluded")
  }
  s.begin(s.width / 2, s.height / 2, 1)
  guard s.selected is Some(top) &&
    s.design.reference(top).owners.contains(["plate/top"]) else {
    fail("Picking did not select the visible face")
  }
  s.preview("3")
  guard s.draft is Some(d) && d.parts[0].volume > s.design.parts[0].volume else {
    fail("Invalid positive offset")
  }
  s.preview("-50")
  s.action(Apply)
  guard s.problem && s.draft is None && s.design.source == source else {
    fail("Rejected offset changed the part")
  }
  s.select(None)
  s.action(View(0))
}
