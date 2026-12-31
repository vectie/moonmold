///|
#derive(FromJson, ToJson, Eq)
priv struct Study {
  first : String
  second : String
  joint : Int32
  channel : Int32
  start : Double
  stop : Double
  allow_touch : Bool
}

///|
fn Study::search(r : Study, d : Design) -> @motion.Sweep raise {
  guard d.rest is Some(raw) && r.first != r.second else {
    fail("Pick two parts and a driven joint")
  }
  let a = raw.body(r.first)
  let b = raw.body(r.second)
  let links = d.timeline.joints().map(m => m.link(raw))
  let speed = @motion.rate_bound(links, r.first, a, r.joint, r.channel) +
    @motion.rate_bound(links, r.second, b, r.joint, r.channel)
  let joint = links[r.joint]
  let c = joint.channels[r.channel]
  guard r.start >= c.low &&
    r.start <= c.high &&
    r.stop >= c.low &&
    r.stop <= c.high &&
    r.start != r.stop else {
    fail("Check study limits")
  }
  let direction = if r.stop >= r.start { 1.0 } else { -1.0 }
  // Report travel distance from the start even when the drive decreases.
  @motion.inspect_range(
    0,
    (r.stop - r.start).abs(),
    speed,
    dist => {
      try {
        let channels = joint.channels.copy()
        channels[r.channel] = { ..c, input: Drive(r.start + direction * dist), }
        links[r.joint] = { ..joint, channels, }
        let poses = @motion.solve(links).poses
        let left = if poses.get(r.first) is Some(f) {
          a.transform(f)
        } else {
          a
        }
        let right = if poses.get(r.second) is Some(f) {
          b.transform(f)
        } else {
          b
        }
        Some({
          first: r.first,
          second: r.second,
          clearance: left.clearance(right),
        })
      } catch {
        _ => None
      }
    },
    limit=512,
    tolerance=0.005,
    contact_only=true,
  )
}

///|
fn Study::review(r : Study, d : Design) -> (String, Json) {
  try {
    let sweep = r.search(d)
    let direction = if r.stop > r.start { 1.0 } else { -1.0 }
    let at = sweep.contact.map(c => r.start + direction * c.at)
    let state = if sweep.contact is Some(hit) {
      if hit.witness.clearance.contact is Interference {
        "interference"
      } else if r.allow_touch {
        "contact"
      } else {
        "review"
      }
    } else if sweep.unresolved.is_empty() && sweep.lower_mm > 0 {
      "separated"
    } else {
      "unresolved"
    }
    (
      state,
      {
        "study": Json(r),
        "outcome": state,
        "first_observed_input": if at is Some(input) {
          Json(input)
        } else {
          Json::null()
        },
        "distance_from_start": Json(sweep),
      },
    )
  } catch {
    err =>
      (
        "unresolved",
        { "study": Json(r), "outcome": "unresolved", "error": err.to_string() },
      )
  }
}

///|
fn Station::study(a : Station, s : Studio) -> Study raise {
  let j = a.index(0)
  let k = a.index(1)
  guard s.design.timeline.joints().get(j) is Some(m) &&
    m.channels.get(k) is Some({ input: Drive(start), .. }) else {
    fail("Choose a driven input")
  }
  let (first, second) = if a.picks.length() == 2 {
    (a.key_at(s, 0).occurrence, a.key_at(s, 1).occurrence)
  } else if a.picks.is_empty() {
    (m.base.occurrence, m.follower.occurrence)
  } else {
    fail("Select two parts or clear picks")
  }
  guard first != second else { fail("Select distinct parts") }
  {
    joint: j,
    channel: k,
    start,
    stop: a.number(2),
    first,
    second,
    allow_touch: a.choices[0] == 2,
  }
}
