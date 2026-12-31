///|
#derive(FromJson, ToJson)
priv struct MotionPlan {
  axes : Array[(Int32, Int32)]
  part : String
  point : Vec
  goal : Vec
  seconds : Double
  intervals : Int32
  tolerance : Double
  contacts : Array[(String, String)]
  stop : Bool
}

///|
fn Timeline::position(
  t : Timeline,
  axes : Array[(Int32, Int32)],
  values : Array[Double],
) -> Timeline raise {
  guard axes.length() == values.length() && !axes.is_empty() else {
    fail("Select drives and their values")
  }
  let mut next = t
  for i, (j, k) in axes {
    guard axes.search_by(pair => pair == (j, k)) == Some(i) &&
      t.joints().get(j) is Some(m) &&
      m.channels.get(k) is Some(c) &&
      c.input is Drive(_) &&
      values[i] >= c.low &&
      values[i] <= c.high else {
      fail("Choose independent drives inside travel")
    }
    next = next.drive(j, k, Drive(values[i]))
  }
  next
}

///|
fn MotionPlan::run(plan : MotionPlan, d : Design) -> Json raise {
  guard d.rest is Some(raw) &&
    plan.seconds > 0 &&
    plan.intervals >= 2 &&
    plan.intervals <= 2048 &&
    plan.tolerance > 0 else {
    fail("Set motion duration, tolerance and sample count")
  }
  let body = raw.body(plan.part)
  let links = raw.links()
  let ranges = plan.axes.map(pair => {
    guard links.get(pair.0) is Some(link) &&
      link.channels.get(pair.1) is Some(c) &&
      c.input is Drive(q) else {
      fail("Select a drive")
    }
    (c.low, q, c.high)
  })
  let start = ranges.map(r => r.1)
  ignore(d.timeline.position(plan.axes, start))
  fn pose(values : Array[Double]) -> @motion.Rig raise {
    for i, (j, k) in plan.axes {
      let link = links[j]
      let channels = link.channels.copy()
      channels[k] = { ..channels[k], input: Drive(values[i]), }
      links[j] = { ..link, channels, }
    }
    @motion.solve(links)
  }
  fn placed(rig : @motion.Rig, id : String) -> @solid.Frame {
    rig.poses.get(id).unwrap_or(@solid.identity())
  }
  let mut failed = 0
  fn cost(q : Array[Double]) -> Double {
    placed(pose(q), plan.part).point(plan.point).sub(plan.goal).length() catch {
      _ => {
        failed += 1
        1.0e100
      }
    }
  }
  let best = start.copy()
  let mut error = cost(best)
  let mut step = 0.25
  for _ in 0..<160 {
    if error <= plan.tolerance * 0.01 || step < 1.0e-10 {
      break
    }
    let prev = error
    for j, (lo, _, hi) in ranges {
      let q = best[j]
      for sign in [-1.0, 1.0] {
        let trial = best.copy()
        trial[j] = (q + sign * step * (hi - lo)).max(lo).min(hi)
        let loss = cost(trial)
        if loss < error {
          error = loss
          best[j] = trial[j]
        }
      }
    }
    if error == prev {
      step *= 0.5
    }
  }
  let samples : Array[Json] = []
  let mut last : Vec? = None
  let mut velocity : Vec? = None
  let dt = plan.seconds / plan.intervals.to_double()
  let mut stopped = false
  let mut final_values = start
  let mut low = body.transform(placed(pose(start), plan.part)).bounds().0
  let mut high = body.transform(placed(pose(start), plan.part)).bounds().1
  fn inputs(u : Double) {
    start.mapi((j, a) => a * (1 - u) + u * best[j])
  }
  // Compose bounds along the prescribed straight path in drive space.
  // Floating or closed mechanisms can still supply individual observations.
  let mut earliest = 2.0
  let sweeps : Array[Json] = plan.contacts.map(pair => {
    let lhs = raw.body(pair.0)
    let rhs = raw.body(pair.1)
    try {
      let mut rate = 0.0
      for i, (j, k) in plan.axes {
        let speed = @motion.rate_bound(links, pair.0, lhs, j, k) +
          @motion.rate_bound(links, pair.1, rhs, j, k)
        rate += speed * (best[i] - start[i]).abs()
      }
      let sweep = @motion.inspect_range(
        0,
        1,
        rate,
        u => {
          try {
            let rig = pose(inputs(u))
            let a = lhs.transform(placed(rig, pair.0))
            let b = rhs.transform(placed(rig, pair.1))
            Some({ first: pair.0, second: pair.1, clearance: a.clearance(b), })
          } catch {
            _ => None
          }
        },
        contact_only=true,
        limit=256,
        tolerance=0.001,
      )
      if sweep.contact is Some(c) {
        earliest = earliest.min(c.at)
      }
      { "pair": Json(pair), "fraction_of_travel": Json(sweep) }
    } catch {
      err => { "pair": Json(pair), "unknown": err.to_string() }
    }
  })
  let mut first : Double? = None
  let mut final_error = cost(start)
  for i in 0..<=plan.intervals {
    let u = i.to_double() / plan.intervals.to_double()
    if plan.stop && u > earliest {
      stopped = true
      break
    }
    let values = inputs(u)
    let rig = pose(values)
    let f = placed(rig, plan.part)
    let x = f.point(plan.point)
    let speed = last.map(y => x.sub(y).scale(1 / dt))
    let accel = velocity.bind(v0 => speed.map(v1 => v1.sub(v0).scale(1 / dt)))
    let (a, b) = body.transform(f).bounds()
    low = v(low.x.min(a.x), low.y.min(a.y), low.z.min(a.z))
    high = v(high.x.max(b.x), high.y.max(b.y), high.z.max(b.z))
    let mut hit = false
    let pairs : Array[Json] = plan.contacts.map(pair => {
      guard pair.0 != pair.1 else { fail("Choose two different bodies") }
      let lhs = raw.body(pair.0).transform(placed(rig, pair.0))
      let rhs = raw.body(pair.1).transform(placed(rig, pair.1))
      let contact = lhs.clearance(rhs)
      if !(contact.contact is Separated) {
        hit = true
      }
      let (p, q) = lhs.bounds()
      let (r, s) = rhs.bounds()
      // A separating axis displacement is an upper bound, exact on boxes.
      let depth = if contact.contact is Interference {
        Some(
          (q.x - r.x)
          .min(s.x - p.x)
          .min(q.y - r.y)
          .min(s.y - p.y)
          .min(q.z - r.z)
          .min(s.z - p.z),
        )
      } else {
        None
      }
      {
        "pair": Json(pair),
        "clearance": Json(contact),
        "translation_upper_mm": Json(depth),
        "convex_penetration_mm": if depth is Some(_) {
          Json(penetration(lhs, rhs))
        } else {
          Json::null()
        },
      }
    })
    if hit && first is None {
      first = Some(dt * i.to_double())
    }
    samples.push({
      "time_s": dt * i.to_double(),
      "inputs": Json(values),
      "point": Json(x),
      "velocity_mm_s": Json(speed),
      "acceleration_mm_s2": Json(accel),
      "contacts": Json(pairs),
    })
    if hit && plan.stop {
      stopped = true
      break
    }
    final_values = values
    final_error = x.sub(plan.goal).length()
    velocity = speed
    last = Some(x)
  }
  let proposal = RevisionEdit::Position(plan.axes, final_values)
  let check : Json = try {
    ignore(d.revise([proposal]))
    Json(proposal)
  } catch {
    err => { "rejected": err.to_string() }
  }
  {
    "target_found": error <= plan.tolerance,
    "target_inputs": Json(best),
    "distance_mm": error,
    "failed_trials": failed,
    "stopped": stopped,
    "final_distance_mm": final_error,
    "last_clear_or_requested": check,
    "first_contact_sample_s": Json(first),
    "sweeps": Json(sweeps),
    "sweep_contact_s": if earliest <= 1 {
      Json(earliest * plan.seconds)
    } else {
      Json::null()
    },
    "sampled_envelope": Json((low, high)),
    "samples": Json(samples),
    "collision_free_certified": false,
  }
}

///|
fn MotionPlan::compare(plan : MotionPlan, d : Design) -> Json raise {
  let sizes : Array[Json] = d.timeline.family
    .unwrap_or([])
    .map(row => {
      {
        "name": row.name,
        "trace": plan.run(rebuild(row.configure(d.timeline), Some(d))),
      } catch {
        err => { "name": row.name, "unknown": err.to_string() }
      }
    })
  {
    "schema": "vectie.moonmold.motion.v1",
    "plan": Json(plan),
    "active": plan.run(d),
    "configurations": Json(sizes),
  }
}
