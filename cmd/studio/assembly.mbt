///|
#derive(FromJson, ToJson)
priv struct Mate {
  base : @brep.Reference
  follower : @brep.Reference
  kind : @motion.Joint
  channels : Array[@motion.Channel]
  oppose : Bool
  gap : Double
}

///|
fn Timeline::joints(t : Timeline) -> Array[Mate] {
  t.mates.unwrap_or([])
}

///|
fn Design::datum(d : Design, k : @brep.Reference) -> @solid.Frame raise {
  let (b, _) = d.resolve(k)
  b.datum(k.occurrence, k).frame
}

///|
fn Mate::link(m : Mate, d : Design) -> @motion.Link raise {
  {
    base: m.base.occurrence,
    moving: m.follower.occurrence,
    axis: d.datum(m.base),
    plug: d.datum(m.follower),
    joint: m.kind,
    channels: m.channels,
    opposed: m.oppose,
    gap: m.gap,
  }
}

///|
fn Design::assemble(d : Design, previous : Design?) -> Design raise {
  let rig = @motion.solve(d.timeline.joints().map(m => m.link(d)))
  guard d.source is Object(doc) && doc.get("objects") is Some(Array(items)) else {
    fail("Missing scene")
  }
  let rows = items.mapi((i, obj) => {
    guard obj is Object(o) && o.get("shape") is Some(shape) else {
      fail("Missing body")
    }
    let id = d.parts[i].id
    if rig.poses.get(id) is Some(f) && f != @solid.identity() {
      let placed = o.copy()
      placed["shape"] = ["Transform", Json(f), shape]
      Json::object(placed)
    } else {
      obj
    }
  })
  let result = doc.copy()
  result["objects"] = Json::array(rows)
  let posed = evaluate(
    d.timeline,
    Json::object(result),
    if previous is None {
      Some(d)
    } else {
      previous
    },
  )
  { ..posed, rest: Some(d), rig: Some(rig), }
}

///|
fn Timeline::drive(
  t : Timeline,
  j : Int32,
  k : Int32,
  input : @motion.Input,
) -> Timeline raise {
  let mates = t.joints().copy()
  guard mates.get(j) is Some(m) && m.channels.get(k) is Some(c) else {
    fail("Select a valid joint input")
  }
  let channels = m.channels.copy()
  channels[k] = { ..c, input, }
  mates[j] = { ..m, channels, }
  { ..t, mates: Some(mates), }
}

///|
fn Timeline::attach(t : Timeline, m : Mate) -> Timeline {
  { ..t, mates: Some(t.joints() + [m]), }
}

///|
fn Timeline::detach(t : Timeline, j : Int32) -> Timeline raise {
  let mates = t.joints().copy()
  guard mates.get(j) is Some(_) else { fail("Unknown joint") }
  ignore(mates.remove(j))
  for i, m in mates {
    let channels = m.channels.map(c => {
      if c.input is (Ratio(index, k, a, b) | Cam(index, k, a, b)) {
        guard index != j else { fail("Remove the coupling first") }
        if index > j {
          return {
            ..c,
            input: if c.input is Cam(_, _, _, _) {
              Cam(index - 1, k, a, b)
            } else {
              Ratio(index - 1, k, a, b)
            },
          }
        }
      }
      c
    })
    mates[i] = { ..m, channels, }
  }
  let checks = t.gauges
    .unwrap_or([])
    .map(g => {
      if g is TravelLimit(study) {
        guard study.joint != j else { fail("Remove the travel study first") }
        if study.joint > j {
          return Gauge::TravelLimit({ ..study, joint: study.joint - 1, })
        }
      }
      g
    })
  {
    ..t,
    mates: Some(mates),
    gauges: if t.gauges is Some(_) {
      Some(checks)
    } else {
      None
    },
  }
}
