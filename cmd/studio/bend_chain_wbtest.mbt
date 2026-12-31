///|
test "recover unperforated channel and jog chains from STEP then edit and refold" {
  for form in [ShopForm::Channel, Jog, Bead] {
    let recipe = Stock::Catalog({
      form,
      a: 40,
      b: 16,
      c: 28,
      t: 2,
      angle: 65,
      radius: 3,
      notch: 0,
      k: 0.4,
    })
    let d = rebuild(Timeline::read(blank()).add("panel", Formed(recipe)), None)
    let reopened = from_step(d.exchange_step(), 800, 600).design
    let id = reopened.parts[0].id
    let (_, a) = d.flat_review("panel", 0.4)
    let (_, b) = reopened.flat_review(id, 0.4)
    guard a is { "length_mm": Number(x, ..), .. } &&
      b is { "length_mm": Number(y, ..), "run": data, .. } else {
      fail("Flat data")
    }
    let run : Run = @json.from_json(data)
    assert_true((x - y).abs() < 1.0e-5)
    assert_eq(run.bends.length(), if form == Bead { 4 } else { 2 })
    assert_eq(run.bends[0].degrees * run.bends[1].degrees > 0, form == Channel)
    let part = rebuild(
      Timeline::read(blank()).add("recovered", Formed(Bent(run))),
      None,
    )
    assert_true((part.parts[0].volume - d.parts[0].volume).abs() < 1.0e-5)
    let next = rebuild(
      RevisionEdit::ChangeLeg("recovered", 1, run.legs[1] + 3).plan(part),
      Some(part),
    )
    assert_true(
      (next.parts[0].volume - part.parts[0].volume - 168).abs() < 1.0e-5,
    )
    let (_, out) = next.flat_review("recovered", 0.4)
    assert_true(
      out is { "length_mm": Number(z, ..), .. } && (z - x - 3).abs() < 1.0e-5,
    )
  }
}
