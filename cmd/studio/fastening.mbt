///|
#derive(FromJson, ToJson)
priv struct ThreadSpec {
  diameter : Double
  pitch : Double
  left : Bool
  length : Double
}

///|
// A declared bolt and nut on the two outside planes of a measured stack.
// Thread engagement is axial overlap of the specified threaded intervals.
#derive(FromJson, ToJson)
priv struct Fastening {
  path : Passage
  bolt : ThreadSpec
  nut : ThreadSpec
  length : Double
  axial_allowance : Double
  minimum_turns : Double
  tool_radius : Double
  tool_length : Double
}

///|
fn Design::fastening(d : Design, joint : Fastening) -> (Bool, Json) raise {
  let bolt = joint.bolt
  let nut = joint.nut
  let length = joint.length
  guard bolt.pitch > 0 &&
    nut.pitch > 0 &&
    bolt.length > 0 &&
    bolt.length <= length &&
    nut.length > 0 &&
    joint.axial_allowance >= 0 &&
    joint.minimum_turns > 0 &&
    joint.tool_radius > 0 &&
    joint.tool_length > 0 &&
    bolt.diameter == joint.path.diameter else {
    fail("Check fastener dimensions")
  }
  let fit = d.passage(joint.path)
  guard joint.axial_allowance < fit.grip_mm else {
    fail("Check stack tolerance")
  }
  let compatible = nut.pitch == bolt.pitch &&
    nut.left == bolt.left &&
    bolt.diameter == nut.diameter
  fn overlap(g : Double) {
    (length.min(g + nut.length) - g.max(length - bolt.length)).max(0)
  }
  let grip = fit.grip_mm
  let engaged = overlap(grip - joint.axial_allowance).min(
    overlap(grip + joint.axial_allowance),
  )
  let turns = engaged / bolt.pitch
  let z = fit.end.sub(fit.start).unit()
  let tools : Array[Json] = []
  let mut accessible = true
  for (origin, dir) in [(fit.start, z.scale(-1)), (fit.end, z)] {
    let result = d.envelope(
      origin.add(dir.scale(1.0e-5)),
      origin.add(dir.scale(joint.tool_length + 1.0e-5)),
      joint.tool_radius,
    )
    if !(result is { "state": "separated", .. }) {
      accessible = false
    }
    tools.push(result)
  }
  let shaft = d.envelope(
    fit.start,
    fit.start.add(z.scale(length)),
    joint.path.diameter / 2,
  )
  let ok = fit.residual_mm >= -1.0e-8 &&
    compatible &&
    turns + 1.0e-8 >= joint.minimum_turns &&
    accessible &&
    shaft is { "state": "separated", .. }
  (
    ok,
    {
      "pass": ok,
      "fit": Json(fit),
      "thread_compatible": compatible,
      "worst_overlap_mm": engaged,
      "worst_turns": turns,
      "access": Json(tools),
      "shank": shaft,
      "scope": "declared thread dimensions, external nut and cylindrical tools",
      "manufacturing_authority": false,
    },
  )
}

///|
fn Design::hole_stacks(d : Design, tolerance : Double) -> Json raise {
  guard tolerance >= 0 else { fail("Check offset tolerance") }
  let axes : Array[Barrel] = []
  let groups : Array[Array[Json]] = []
  let issues : Array[Json] = []
  for e in d.effects() {
    if e.status == "present" {
      continue
    }
    try {
      let b = barrel(d.body(e.part), e.copy_key)
      let index = axes
        .search_by(a => {
          a.axis.cross(b.axis).length() < 1.0e-8 &&
          b.start.sub(a.start).cross(a.axis).length() <= tolerance + 1.0e-8
        })
        .unwrap_or(axes.length())
      if index == axes.length() {
        axes.push(b)
        groups.push([])
      }
      groups[index].push({
        "part": e.part,
        "key": e.copy_key,
        "diameter_mm": 2.0 * b.radius,
        "offset_mm": b.start.sub(axes[index].start).cross(b.axis).length(),
      })
    } catch {
      err =>
        issues.push({
          "part": e.part,
          "key": e.copy_key,
          "issue": err.to_string(),
        })
    }
  }
  {
    "stacks": Json(groups.filter(q => q.length() > 1)),
    "single": Json(groups.filter(q => q.length() == 1).flatten()),
    "other": Json(issues),
    "scope": "named drilled features, first bore axis per group",
  }
}
