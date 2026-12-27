///|
test "motion composes two drives and detects transient interference off the trace grid" {
  let part : Component = {
    id: "slide",
    shape: Box(0.2, 2, 2),
    rgb: 0,
    material: "steel",
    presentation_only: false,
  }
  let scene = step_scene([
    part,
    { ..part, id: "fixed", shape: Move(v(5, 0, 0), part.shape), },
    { ..part, id: "remote", shape: Move(v(0, 10, 0), part.shape), },
  ])
  let x = v(1, 0, 0)
  let track : Track = {
    object: "slide",
    drives: [Slide(x, 1), Slide(x, -0.5)],
    markers: [v(0, 0, 0)],
  }
  let t : Travel = {
    schema: "vectie.moonmold.travel.v1",
    scene,
    tracks: [track],
    pairs: [("slide", "fixed")],
    start: 0,
    stop: 24,
    intervals: 2,
  }
  let result = motion(Json(t).stringify())
  guard result
    is {
      "outcome": "contact",
      "pairs": [
        {
          "sweep": {
            "contact": {
              "at": Number(hit, ..),
              "witness": { "first": "slide", "second": "fixed", .. },
              ..
            },
            ..
          },
          ..
        },
      ],
      ..
    } else {
    fail(result.stringify())
  }
  assert_true((hit - 9.6).abs() < 0.001)
  assert_true(
    result
    is {
      "traces": [
        { "samples": [_, { "markers_mm": [{ "x": 6, .. }], .. }, _], .. },
      ],
      ..
    },
  )
  let screw = {
    ..track,
    drives: [Slide(v(0, 0, 1), 0.5), Spin(@solid.identity(), 90)],
    markers: [x],
  }
  let frame = screw.pose(1)
  assert_true(frame.point(x).sub(v(0, 1, 0.5)).length() < 1.0e-9)
  let same = {
    ..t,
    tracks: [screw, { ..screw, object: "remote", }],
    pairs: [("slide", "remote")],
  }
  let answer = motion(Json(same).stringify())
  assert_true(
    answer
    is {
      "outcome": "separated",
      "pairs": [{ "sweep": { "evaluations": 2, .. }, .. }],
      ..
    },
  )
  let bad = { ..t, pairs: [("slide", "missing")], }
  assert_true(
    try {
      ignore(motion(Json(bad).stringify()))
      false
    } catch {
      _ => true
    },
  )
}
