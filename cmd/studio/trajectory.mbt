///|
#derive(ToJson)
priv struct SamplePose {
  pairs : Array[PairCheck]
  at : Double
  positions : Array[Array[Double]]
  marker : Vec
  distance : @brep.Clearance
  residual : Double
}

///|
fn Design::trajectory(
  d : Design,
  j : Int32,
  k : Int32,
  stop : Double,
  intervals : Int32,
  from? : Double,
) -> Array[SamplePose] raise {
  let t = d.timeline
  guard t.joints().get(j) is Some(m) &&
    m.channels.get(k) is Some(ch) &&
    ch.input is Drive(current) &&
    intervals >= 1 &&
    intervals <= 128 else {
    fail("Select a driven channel and 1 to 128 intervals")
  }
  guard d.rest is Some(raw) else { fail("Create a mate first") }
  let start = from.unwrap_or(current)
  let links = t.joints().map(item => item.link(raw))
  let (left, _) = raw.resolve(m.base)
  let (right, _) = raw.resolve(m.follower)
  let origin = raw.datum(m.follower)
  let marker = origin.point(v(10, 0, 0))
  let samples = []
  for i in 0..<=intervals {
    let at = start + (stop - start) * i.to_double() / intervals.to_double()
    let channels = m.channels.copy()
    channels[k] = { ..ch, input: Drive(at), }
    links[j] = { ..links[j], channels, }
    let rig = @motion.solve(links)
    let a = rig.poses[m.base.occurrence]
    let b = rig.poses[m.follower.occurrence]
    let distance = left.transform(a).clearance(right.transform(b))
    samples.push(SamplePose::{
      pairs: raw.pairs(rig.poses),
      at,
      positions: rig.positions,
      marker: b.point(marker),
      distance,
      residual: rig.residual,
    })
  }
  samples
}

///|
// Check one driven slider at a time while respecting any ratio followers.
// A missing separation result must remain visible in the issued review.
fn Design::slider_review(d : Design) -> Json? {
  let traces : Array[Json] = []
  let mut overlap = 0
  let mut unresolved = 0
  let mut warnings = 0
  for i, m in d.timeline.joints() {
    guard m.kind is Slider && m.channels is [{ input: Drive(_), .. } as c] else {
      continue
    }
    let result : Json = try {
      let poses = d.trajectory(i, 0, c.low, 5, from=c.high)
      for pose in poses {
        for pair in pose.pairs {
          if pair.distance.contact is Interference {
            overlap += 1
          }
        }
      }
      let checks : Array[Json] = []
      for g in d.timeline.gauges.unwrap_or([]) {
        if g is Clearance(first, second) && c.high > c.low {
          let request : Study = {
            first,
            second,
            joint: i,
            channel: 0,
            start: c.high,
            stop: c.low,
            allow_touch: true,
          }
          let (status, report) = request.review(d)
          if status == "unresolved" {
            unresolved += 1
          }
          if status == "interference" ||
            (
              status == "contact" &&
              report is { "first_observed_input": Number(at, ..), .. } &&
              at != c.low
            ) {
            warnings += 1
          }
          checks.push(report)
        }
      }
      {
        "joint": i,
        "follower": m.follower.occurrence,
        "samples": Json(poses),
        "intervals": Json(checks),
      }
    } catch {
      err => {
        unresolved += 1
        {
          "joint": i,
          "follower": m.follower.occurrence,
          "error": err.to_string(),
        }
      }
    }
    traces.push(result)
  }
  if traces.is_empty() {
    return None
  }
  Some({
    "schema": "vectie.moonmold.slider-review.v1",
    "coverage": "all-pair-samples-and-saved-clearance-intervals",
    "interval_reviews": warnings,
    "overlaps": overlap,
    "unresolved": unresolved,
    "traces": Json(traces),
  })
}

///|
fn Station::joint(a : Station, s : Studio) -> Design raise {
  let t = s.design.timeline
  let next = match a.op {
    Attach => {
      guard a.picks.length() == 2 else {
        fail(
          s.l(
            "Pick the base, then the follower", "先选择基座，再选择从动件",
          ),
        )
      }
      let kind = [@motion.Joint::Fixed, Pivot, Slider, Planar, Ball][a.choices[0]]
      let channels = Array::makei(kind.arity(), i => {
        let n = a.number(i)
        @motion.Channel::{
          input: if a.choices[2] == 0 {
            Drive(n)
          } else {
            Floating(n)
          },
          low: a.number(3),
          high: a.number(4),
        }
      })
      t.attach({
        base: a.key_at(s, 0),
        follower: a.key_at(s, 1),
        kind,
        channels,
        oppose: a.choices[1] == 0,
        gap: a.number(5),
      })
    }
    Actuate => {
      let j = a.index(0)
      if a.choices[0] == 3 {
        t.detach(j)
      } else {
        let k = a.index(1)
        let input : @motion.Input = match a.choices[0] {
          0 => Drive(a.number(2))
          1 => Floating(a.number(2))
          4 => Cam(a.index(3), a.index(4), a.number(5), a.number(2))
          5 | 6 | 7 => {
            let u = a.number(5)
            guard u > 0 else { fail("Enter a positive ratio, radius or lead") }
            let factor = match a.choices[0] {
              5 => -u
              6 => u * @math.PI / 180
              _ => u / 360
            }
            Ratio(a.index(3), a.index(4), factor, a.number(2))
          }
          _ => Ratio(a.index(3), a.index(4), a.number(5), a.number(2))
        }
        t.drive(j, k, input)
      }
    }
    _ => fail("Choose a joint tool")
  }
  rebuild(next, Some(s.design))
}

///|
fn Station::evidence(a : Station, s : Studio) -> Json raise {
  guard a.op == Travel && !a.samples.is_empty() else {
    fail("Preview the trace first")
  }
  {
    "schema": "vectie.moonmold.studio-trajectory.v1",
    "project": Json(s.design.timeline),
    "joint": Json(a.index(0)),
    "axis": Json(a.index(1)),
    "marker_from_follower_mm": [10, 0, 0],
    "coverage": "samples-only",
    "samples": Json(a.samples),
  }
}

///|
fn Studio::report(s : Studio, ext : String, data : String) -> Unit raise {
  let path = fresh_file("MoonMold", ext)
  @fs.write_file(path, @utf8.encode(data)[:], create_mode=CreateNew)
  s.message(s.l("Saved ", "已保存 ") + path)
}
