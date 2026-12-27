///|
test "reject a returning sweep but keep a separated overpass with the same plan" {
  // x=120(t-1/4)(t-3/4), y=4(t-1/2)x. The planar branches meet
  // at 1/4 and 3/4. Their heights differ by half the total rise.
  fn path(h : Double) -> Form raise {
    let c = @nurbs.curve(
      @nurbs.bezier(3),
      [
        v(22.5, -45, 0),
        v(-17.5, 65, h / 3),
        v(-17.5, -65, 2 * h / 3),
        v(22.5, 45, h),
      ].map(point => { point, weight: 1, }),
    )
    let p = oval_section(0, 0.75)
    Freeform(Spine([0, 1], [p, p], c, v(0, 0, 1), 0, 0.02))
  }
  for h in [0.0, 2.8] {
    let failure = try {
      ignore(boundary_for(path(h)))
      ""
    } catch {
      e => e.to_string()
    }
    assert_true(failure.contains("Sweep clearance unresolved"))
  }
  let b = boundary_for(path(3.4))
  assert_true(b.properties().volume_mm3 > 0)
}
