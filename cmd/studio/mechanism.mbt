///|
#derive(ToJson, FromJson)
priv struct RigidSet {
  base : String
  relatives : Array[(String, @solid.Frame)]
}

///|
fn Design::links(d : Design) -> Array[@motion.Link] raise {
  let links = d.timeline.joints().map(m => m.link(d))
  for group in d.timeline.groups.unwrap_or([]) {
    ignore(d.body(group.base))
    for (moving, axis) in group.relatives {
      ignore(d.body(moving))
      ignore(box_placed(d.body(moving).bounds(), axis))
      links.push({
        base: group.base,
        moving,
        axis,
        plug: @solid.identity(),
        joint: Fixed,
        channels: [],
        opposed: false,
        gap: 0,
      })
    }
  }
  links
}

///|
fn Design::rigid(
  d : Design,
  base : String,
  others : Array[String],
) -> Timeline raise {
  guard !others.is_empty() else { fail("Pick the grouped parts") }
  fn pose(id : String) -> @solid.Frame raise {
    ignore(d.body(id))
    d.rig.bind(r => r.poses.get(id)).unwrap_or(@solid.identity())
  }
  let inv = pose(base).inverse()
  let seen = Map([(base, true)])
  let relatives = others.map(id => {
    guard !seen.contains(id) else { fail("Repeated rigid group part") }
    seen[id] = true
    (id, inv.then(pose(id)))
  })
  let t = d.timeline
  { ..t, groups: Some(t.groups.unwrap_or([]) + [{ base, relatives, }]), }
}

///|
#derive(FromJson)
priv struct Reach {
  joint : Int32
  channel : Int32
  part : String
  marker : Vec
  target : Vec
  tolerance : Double
  contacts : Array[(String, String)]
}

///|
// Search every sampled local minimum, including endpoints. A witness
// establishes reachability. No witness cannot establish impossibility.
fn Reach::study(r : Reach, d : Design) -> Json raise {
  guard d.rest is Some(raw) &&
    d.timeline.joints().get(r.joint) is Some(j) &&
    j.channels.get(r.channel) is Some(c) &&
    c.input is Drive(current) &&
    c.high > c.low &&
    r.tolerance > 0 else {
    fail("Select a driven range and a positive point tolerance")
  }
  ignore(raw.body(r.part))
  let links = raw.links()
  let mut best = 1.0e100
  let mut input = current
  let mut point = r.marker
  let mut failed = 0
  fn error(x : Double) -> Double {
    let channels = j.channels.copy()
    channels[r.channel] = { ..c, input: Drive(x), }
    links[r.joint] = { ..links[r.joint], channels, }
    let q = @motion.solve(links).poses
      .get(r.part)
      .unwrap_or(@solid.identity())
      .point(r.marker) catch {
        _ => {
          failed += 1
          return 1.0e100
        }
      }
    let e = q.sub(r.target).length()
    if e < best {
      best = e
      input = x
      point = q
    }
    e
  }
  let step = (c.high - c.low) / 64
  let xs = Array::makei(65, i => {
    if i == 64 {
      c.high
    } else {
      c.low + i.to_double() * step
    }
  })
  let values = xs.map(x => error(x))
  for i, value in values {
    if (i > 0 && values[i - 1] < value) ||
      (i < 64 && values[i + 1] < value) ||
      (i > 0 && i < 64 && values[i - 1] == value && values[i + 1] == value) {
      continue
    }
    let mut lo = xs[(i - 1).max(0)]
    let mut hi = xs[(i + 1).min(64)]
    for _ in 0..<52 {
      let delta = (hi - lo) / 3
      if error(lo + delta) < error(hi - delta) {
        hi -= delta
      } else {
        lo += delta
      }
    }
  }
  guard best < 1.0e100 else { fail("No solved poses") }
  let mut unresolved = false
  let limits : Array[Json] = []
  for bound in [c.low, c.high] {
    if bound == current {
      continue
    }
    let mut nearest = bound
    let mut witnessed = false
    let pairs = r.contacts.map(pair => {
      let study = Study::{
        first: pair.0,
        second: pair.1,
        joint: r.joint,
        channel: r.channel,
        start: current,
        stop: bound,
        allow_touch: true,
      }
      let (status, data) = study.review(d)
      if status == "unresolved" ||
        (
          data
          is { "distance_from_start": { "unresolved": Array(gaps), .. }, .. } &&
          !gaps.is_empty()
        ) {
        unresolved = true
      }
      if data is { "first_observed_input": Number(n, ..), .. } &&
        (n - current).abs() <= (nearest - current).abs() {
        nearest = n
        witnessed = true
      }
      data
    })
    limits.push({
      "bound": bound,
      "first_observed": if witnessed {
        Json(nearest)
      } else {
        Json::null()
      },
      "pairs": Json(pairs),
    })
  }
  {
    "schema": "vectie.moonmold.reach.v1",
    "reached": best <= r.tolerance,
    "input": input,
    "distance_mm": best,
    "point": Json(point),
    "failed_poses": failed,
    "limits": Json(limits),
    "interval_review": unresolved,
    "collision_free_certified": false,
  }
}
