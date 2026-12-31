///|
fn mechanism(
  a : String,
  b : String,
  kind : @motion.Joint,
  inputs : Array[@motion.Input],
) -> @motion.Link {
  {
    base: a,
    moving: b,
    joint: kind,
    axis: @solid.identity(),
    plug: @solid.identity(),
    opposed: false,
    gap: 0,
    channels: inputs.map(input => { input, low: -180, high: 180, }),
  }
}

///|
test "planar and spherical stages compose independent inputs on a rigid base" {
  let s = @motion.solve([
    mechanism("table", "base", Fixed, []),
    mechanism("base", "plate", Planar, [Drive(10), Drive(20), Drive(90)]),
    mechanism("plate", "ball", Ball, [Floating(0), Drive(90), Drive(0)]),
    mechanism("ball", "slide", Slider, [Drive(12)]),
  ])
  assert_eq(s.mobility, 7)
  assert_eq(s.remaining, 1)
  assert_true(
    s.poses["slide"].origin.sub(@solid.v(10, 32, 0)).length() < 1.0e-6,
  )
}

///|
test "a gear ratio and one free joint close a driven loop" {
  let chain = [
    mechanism("ground", "gear", Pivot, [Drive(35)]),
    mechanism("gear", "pin", Pivot, [Ratio(0, 0, -2, 0)]),
    mechanism("pin", "ground", Pivot, [Floating(0)]),
  ]
  let s = @motion.solve(chain)
  assert_true((s.positions[2][0] - 35).abs() < 1.0e-5)
  assert_eq(s.mobility, 1)
  assert_eq(s.remaining, 0)
  assert_true(s.residual < 1.0e-7)
  chain[2] = mechanism("pin", "ground", Pivot, [Drive(12)])
  let rejected = try {
    ignore(@motion.solve(chain))
    false
  } catch {
    _ => true
  }
  assert_true(rejected)
}

///|
test "reversed limits, cyclic input references and excess travel are rejected" {
  let slide = mechanism("base", "slider", Slider, [Drive(0)])
  for
    c in [
      @motion.Channel::{ low: 8, high: 3, input: Drive(5), },
      { low: 0, high: 4, input: Drive(6), },
      { low: 0, high: 4, input: Ratio(0, 0, 1, 0), },
    ] {
    let invalid = try {
      ignore(@motion.solve([{ ..slide, channels: [c], }]))
      false
    } catch {
      _ => true
    }
    assert_true(invalid)
  }
}

///|
test "a separate component can be grounded and a moving child solved in reverse" {
  let s = @motion.solve([
    mechanism("base", "rail", Slider, [Drive(20)]),
    mechanism("anchor", "rail", Slider, [Drive(15)]),
    mechanism("bracket", "pin", Fixed, []),
  ])
  assert_true((s.poses["anchor"].origin.z - 5).abs() < 1.0e-6)
  assert_eq(s.poses["pin"].origin.z, 0.0)
}

///|
test "harmonic cam lifts its follower and bounds a coupled motion" {
  let links = [
    mechanism("table", "cam", Pivot, [Drive(90)]),
    mechanism("cam", "rod", Slider, [Cam(0, 0, 12, 2)]),
  ]
  let rig = @motion.solve(links)
  assert_true((rig.positions[1][0] - 8).abs() < 1.0e-8)
}
