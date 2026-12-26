///|
fn sample_job() -> String {
  (
    #|{"schema":"moonsuite.factory.job.v1","factory_id":"factory-01","note":"trial",
    #|"product_id":"t2-compute","revision":"rev-n","board_mm":[122,111.5,1.6],
    #|"payload_kg":1,"cases":[
    #|{"id":"t1-1","platform":"t1","layout":"standard","wrist_mm":110,"pick_mm":[260,300,800],"place_mm":[400,150,800],"yaw_deg":60,"extra":1},
    #|{"id":"arm","platform":"fixed-arm","layout":"standard","wrist_mm":0,"pick_mm":[260,300,800],"place_mm":[400,150,800],"yaw_deg":30},
    #|{"id":"arm-shift","platform":"fixed-arm","layout":"standard","wrist_mm":0,"pick_mm":[285,285,800],"place_mm":[400,150,800],"yaw_deg":30}]}
  )
}

///|
test "Factory 01 reuses identical stations, detects a shifted tray and binds inputs" {
  let (report, parameters, scenes) = plan_factory(sample_job())
  assert_eq(scenes.length(), 2)
  guard report
    is {
      "population": "bare",
      "released": false,
      "measured": false,
      "physical_effects": false,
      "cases": [a, b, d],
      ..
    } else {
    fail("unexpected report")
  }
  assert_true(
    a
    is {
      "scene": "cell-1/model.scene.json",
      "fits": true,
      "gap_mm": 2,
      "input": { "id": "t1-1", "yaw_deg": 60, "wrist_mm": 110, .. },
      ..
    },
  )
  assert_true(
    b
    is {
      "scene": "cell-1/model.scene.json",
      "fits": true,
      "supports_mm": [8.5, 8.5],
      ..
    },
  )
  assert_true(
    d
    is {
      "scene": "cell-2/model.scene.json",
      "fits": false,
      "reason": "station_interference",
      "gap_mm": -12,
      "limiting_pair": "tray:inspection",
      ..
    },
  )
  assert_eq(plan_factory(parameters.stringify()).0, report)
  for (_, source) in scenes {
    let scene = decode_scene(source)
    assert_true(
      scene.objects.any(o => o.id == "allocated-J5" && o.presentation_only),
    )
    assert_true(scene.objects.any(o => o.id == "tray" && !o.presentation_only))
    assert_eq(scene.objects.filter(o => o.id.has_prefix("bolt-")).length(), 4)
  }
}

///|
test "Factory 01 uses drilled substrates, explicit component blockers and R01 hole datum" {
  let base = decode_factory(sample_job())
  let r01 = FactoryJob::{
    ..base,
    product_id: "robot-console",
    revision: "r01",
    board_mm: (84, 63, 1.6),
  }
  for job in [base, r01] {
    let board = job.board()
    let cell = cell_for(board, job.cases[0])
    let bare = cell.geometry(job.cases[0], "cell-1", "bare")
    assert_true(bare is { "fits": true, .. })
    let trial = FactoryJob::{ ..job, population: "populated", }
    let (report, _, scenes) = plan_factory(@json.to_json(trial).stringify())
    assert_true(
      report
      is {
        "population": "populated",
        "cases": [
          { "fits": false, "reason": "populated_pickup_blocked", .. },
          ..,
        ],
        ..
      },
    )
    assert_true(accepts(scenes[0].1))
    let solid = board.substrate().evaluate({ remaining: 6000, }, 0)
    let mesh = solid.compact_mesh().seal_numerical_gaps().0
    assert_eq(mesh.topology().boundary_edges, 0)
    // Four polygonal 3.2 mm through holes. T2 has four additional 2.2 mm holes.
    let removed = board.width * board.depth - solid.volume() / board.thickness
    if board.console {
      assert_true((removed - 31.35).abs() < 0.1)
      assert_eq(board.blocker().cup_gap(), -23.5)
      assert_eq(cell.fixture.y, cell.place.y + 19.5)
      for p in board.mounts() {
        let dy = cell.place.y + p.y - cell.fixture.y
        assert_true(dy == -44 || dy == 6)
      }
    } else {
      assert_true((removed - 46.17).abs() < 0.1)
      assert_true((board.blocker().cup_gap() + 10.0201).abs() < 0.001)
    }
  }
}

///|
test "Factory 01 rejects invalid identities, dimensions, duplicate keys, and unbounded inputs" {
  let job = sample_job()
  for
    (old, replacement) in [
      ("arm-shift", "arm"),
      ("arm-shift", "../skip"),
      ("rev-n", "rev-x"),
      ("111.5", "113"),
      ("110", "65"),
      ("800", "760"),
      ("fixed-arm", "unknown"),
      ("\"payload_kg\":1", "\"payload_kg\":1,\"payload_kg\":1"),
      ("\"note\"", "\"population\""),
    ] {
    let rejected = try {
      ignore(plan_factory(job.replace_all(old~, new=replacement)))
      false
    } catch {
      _ => true
    }
    assert_true(rejected, msg=old)
  }
}
