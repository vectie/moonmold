///|
#derive(ToJson, FromJson)
priv struct Track {
  object : String
  drives : Array[@motion.Drive]
  markers : Array[Vec]
}

///|
#derive(ToJson, FromJson)
priv struct Travel {
  schema : String
  scene : Scene
  tracks : Array[Track]
  pairs : Array[(String, String)]
  start : Double
  stop : Double
  intervals : Int32
}

///|
fn Track::pose(track : Track, s : Double) -> @solid.Frame {
  let mut f = @solid.identity()
  for d in track.drives {
    f = d.pose(s).then(f)
  }
  f
}

///|
// For a spin applied to a moving point, bound its extra distance from
// the axis by the path length of all earlier drives from travel zero.
fn Track::speed(
  track : Track,
  body : @brep.Body,
  extent : Double,
) -> Double raise {
  let mut speed = 0.0
  for drive in track.drives {
    if drive is Spin(f, k) {
      guard @recipe.Shape::Transform(f, Box(1, 1, 1)).valid() else {
        fail("Invalid spin frame")
      }
      speed += speed * extent * k.abs() * @math.PI / 180
    }
    speed += drive.speed(body)
  }
  guard speed.is_finite() else { fail("Invalid travel speed") }
  speed
}

///|
/// Evaluate ordered world-space drives from one shared input. Traces
/// are display samples. Each named pair gets a separate interval check.
///
/// ```mbt check
/// test {
///   let run : (String) -> Json raise = @scene.motion
///   ignore(run)
/// }
/// ```
pub fn motion(text : String) -> Json raise {
  let raw = @json.parse(text, reject_duplicate_keys=true)
  let t : Travel = @json.from_json(raw)
  guard raw == Json(t) &&
    t.schema == "vectie.moonmold.travel.v1" &&
    t.scene.schema == "vectie.moonmold.native-scene.v3" &&
    t.stop > t.start &&
    t.intervals >= 1 &&
    t.intervals <= 1024 &&
    !t.tracks.is_empty() &&
    !t.pairs.is_empty() else {
    fail("Invalid travel plan")
  }
  let scene = decode_scene(Json(t.scene).stringify())
  let (parts, bodies) = exchange_geometry(scene)
  let tracks = Map([])
  let speeds = Map([])
  let solids = Map([])
  for i, p in parts {
    solids[p.id] = bodies[i]
    speeds[p.id] = 0.0
    tracks[p.id] = Track::{ object: p.id, drives: [], markers: [], }
  }
  let traces : Array[Json] = []
  for path in t.tracks {
    let key = path.object
    guard tracks.get(key) is Some(old) &&
      old.drives.is_empty() &&
      !path.drives.is_empty() &&
      path.markers.all(bounded) else {
      fail("Invalid or duplicate motion track " + key)
    }
    speeds[key] = path.speed(solids[key], t.start.abs().max(t.stop.abs()))
    tracks[key] = path
    let samples : Array[Json] = []
    for i in 0..<=t.intervals {
      let travel = t.start +
        (t.stop - t.start) * i.to_double() / t.intervals.to_double()
      let pose = path.pose(travel)
      samples.push({
        "at": travel,
        "pose": Json(pose),
        "markers_mm": path.markers.map(p => pose.point(p)),
      })
    }
    traces.push({ "object": key, "samples": samples })
  }
  let checks : Array[Json] = []
  let mut clear = true
  let mut contact = false
  for (first, second) in t.pairs {
    guard first != second && tracks.contains(first) && tracks.contains(second) else {
      fail("Invalid clearance pair")
    }
    let a = tracks[first]
    let b = tracks[second]
    let speed = if a.drives == b.drives {
      0.0
    } else {
      speeds[first] + speeds[second]
    }
    let check = @motion.inspect_range(t.start, t.stop, speed, s => {
      try {
        let left = solids[first].transform(a.pose(s))
        let right = solids[second].transform(b.pose(s))
        Some({ first, second, clearance: left.clearance(right), })
      } catch {
        _ => None
      }
    })
    if check.contact is Some(_) {
      contact = true
    }
    if !check.unresolved.is_empty() || check.lower_mm <= 0 {
      clear = false
    }
    checks.push({ "first": first, "second": second, "sweep": Json(check) })
  }
  let outcome = if contact {
    "contact"
  } else if clear {
    "separated"
  } else {
    "unresolved"
  }
  {
    "schema": "vectie.moonmold.travel-results.v1",
    "outcome": outcome,
    "traces": traces,
    "pairs": checks,
    "construction_release": false,
  }
}
