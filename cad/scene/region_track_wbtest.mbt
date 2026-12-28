///|
test "off-centre quartic saddle on a divider follows the same left lobe inside a fixed frame" {
  let (a, b) = double_lobe(0.12, 1)
  let choices = @brep.sheet_tracks(a, b).map(t => @brep.RegionChoice::{
    key: t.0,
    use_second: t.1.pick.x < 5 && t.1.pick.first_above,
  })
  for shift in [-1.2, 1.2] {
    let (l, r) = double_lobe(0.125, 1.5, shift~)
    let actual = boundary_for(FollowTrim(SplinePad(l), SplinePad(r), choices))
    let points : Array[@brep.RegionPick] = [
      { x: 5, y: 1, first_above: false, use_second: false, },
      { x: 2.5 + shift, y: 4, first_above: true, use_second: true, },
      { x: 7.5 + shift, y: 4, first_above: true, use_second: false, },
    ]
    let manual = boundary_for(MutualTrim(SplinePad(l), SplinePad(r), points))
    assert_eq(Json(actual), Json(manual))
    actual.validate()
  }
}

///|
test "carry the left lobe through translation, a new chart and contact, refuse the merge and replay" {
  let (a, b) = double_lobe(0.12, 1)
  let tracks = @brep.sheet_tracks(a, b)
  let choices = tracks.map(t => {
    let p = t.1.pick
    @brep.RegionChoice::{ key: t.0, use_second: p.first_above && p.x < 5, }
  })
  assert_eq(choices.filter(c => c.use_second).length(), 1)
  let mut state = None
  let mut original = ""
  for
    (h, dx, k) in [
      (0.12, 0.0, 1.0),
      (0.12, 3.5, 0.875),
      (0.125, -2.0, 1.5),
      (0.2, 0.0, 1.0),
      (0.12, 0.0, 1.0),
    ] {
    let (l, r) = double_lobe(h, k)
    let delta = v(dx, -dx, 0)
    let op = FollowTrim(
      Move(delta, Feature("hill", SplinePad(l))),
      Move(delta, Feature("basin", SplinePad(r))),
      choices.rev(),
    )
    let restored : Form = @json.from_json(Json(op))
    let live = compiled([restored], state)
    state = Some(live)
    if h == 0.2 {
      guard live.exact.values[live.exact.roots[0]] is Err(reason) else {
        fail("Merged lobe")
      }
      assert_true(reason.contains("Sheet regions changed"), msg=reason)
      let current = @brep.sheet_tracks(l, r)
      assert_eq(current.filter(t => choices.any(c => c.key == t.0)).length(), 1)
      continue
    }
    let body = live.exact.boundary(0)
    let props = body.properties()
    let base = if h == 0.12 { 539.7584297110086 } else { 539.9299491194851 }
    assert_true((props.volume_mm3 - base).abs() < 1.0e-7)
    if h == 0.12 {
      assert_true((props.centroid_mm.x - 5.001309582783831 - dx).abs() < 1.0e-8)
    }
    assert_true((props.centroid_mm.y - 4 + dx).abs() < 1.0e-8)
    if dx == 0 {
      let bytes = exported([restored])
      if original == "" {
        original = bytes
      } else {
        assert_eq(bytes, original)
      }
    }
  }
}
