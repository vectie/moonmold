///|
test "network through six live paths, fair, trim, match the seam and regenerate" {
  let xs = [0.0, 5.0, 10.0]
  let model = path_session(
      xs.map(x => (v(x, 0, 0), v(x, 10, 0))) +
      xs.map(y => (v(0, y, 0), v(10, y, 0))),
    ).design
  let d = model.revise([
    Sheet(Network([(0, 0), (1, 0.5), (2, 1)], [(3, 0), (4, 0.5), (5, 1)])),
  ])
  let net = d.timeline.nets()[0]
  let middle = net.net.length() / 2 * net.net[0].length() +
    net.net[0].length() / 2
  let revised = d.revise([
    Sheet(MovePoles(0, middle, 1, v(0, 0, 2))),
    Sheet(Fair(0, 4, 0.5, 0.75, false)),
  ])
  let smooth = revised.timeline.nets()[0]
  let u = net.net.length() / 2
  let w = net.net[0].length() / 2
  assert_true((smooth.net[u][w].point.z - 1.25).abs() < 1.0e-7)
  assert_true(smooth.net[0] == net.net[0])
  let split = revised.revise([
    Sheet(Crop(0, 0.1, 0.9, 0, 1)),
    Sheet(Divide(0, 0.5)),
  ])
  let result = rebuild(@json.from_json(Json(split.timeline)), None)
  let nets = result.timeline.nets()
  assert_true(nets[0].continuity(U1, nets[1], U0, false).gap_mm < 1.0e-7)
  assert_true(result.timeline.quality() is { "surfaces": [_, _], .. })
}
