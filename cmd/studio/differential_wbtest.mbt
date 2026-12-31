///|
test "generated edits agree with analytic measures, references, replay and exchange" {
  for seed in [0, 1, 56, 67] {
    let c = generate_case(seed)
    let (phase, report) = c.compare()
    guard phase == "pass" else { fail(phase + " " + report.stringify()) }
  }
}

///|
test "minimizer retains the cause while dropping unrelated changes" {
  let c = generate_case(67)
  let result = c.reduce(p => p.holes.contains(0) && p.resized != p.diameter)
  assert_eq(result.holes, [0])
  assert_true(!result.reverse && result.resized != result.diameter)
}
