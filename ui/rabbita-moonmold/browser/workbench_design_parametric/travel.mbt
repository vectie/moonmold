///|
// All downstream rigid occurrences share the input joint transform.
// A context-driven shape may itself change across the range and has no
// rigid speed bound. Keep that interval unresolved.
fn travel_report(
  parts : Array[Component],
  moving : Map[String, Bool],
  m : Coupling,
  query : SolidQuery,
  lo : Double,
  hi : Double,
) -> String raise {
  guard parts.search_by(p => p.id == m.parent) is Some(k) &&
    !parts.any(p => {
      p.geometry is Some(g) && g.layers.any(s => s.links is Some(_))
    }) else {
    fail("No rigid bound")
  }
  let parent = parts[k]
  let axis = parent.pose.compose(parent.mount_point(m.source)).native_frame()
  let rotary = m.joint is Revolute(_, _, _)
  let drive : @motion.Drive = if rotary {
    Spin(axis, 1)
  } else {
    Slide(axis.z, 1)
  }
  let active = []
  let fixed = []
  let invariant = []
  let mut speed = 0.0
  for p in parts {
    let body = query.world(p)
    if moving.contains(p.id) {
      speed = speed.max(drive.speed(body))
      active.push((p.name, body))
    } else if rotary &&
      p.geometry is None &&
      p.tree is Some({ base: Cylinder(_, _, _, _), steps: [], .. }) &&
      axis.z.cross(p.pose.z.native_vec()).length() < 1.0e-12 &&
      p.pose.origin.native_vec().sub(axis.origin).cross(axis.z).length() <
      1.0e-9 {
      invariant.push((p.name, body))
    } else {
      fixed.push((p.name, body))
    }
  }
  // A body of revolution on the joint axis is invariant in the
  // moving frame. Its small running clearance need not consume the
  // refinement budget for distant collision pairs.
  let mut stable : @motion.Witness? = None
  for (first, a) in active {
    for (second, b) in invariant {
      let clearance = a.clearance(b)
      if stable is Some(w) && w.clearance.gap_mm <= clearance.gap_mm {
        continue
      }
      stable = Some({ first, second, clearance, })
    }
  }
  let result = @motion.inspect_range(
    lo,
    hi,
    if fixed.is_empty() {
      0
    } else {
      speed
    },
    t => {
      if fixed.is_empty() {
        return stable
      }
      let mut best : @motion.Witness? = None
      let mut gap = 1.0e100
      let transform = drive.pose(t - lo)
      for (first, a) in active {
        let world = a.transform(transform) catch { _ => return None }
        for (second, b) in fixed {
          let clearance = world.clearance(b) catch { _ => return None }
          if clearance.gap_mm < gap {
            gap = clearance.gap_mm
            best = Some({ first, second, clearance, })
            if clearance.contact != Separated {
              return best
            }
          }
        }
      }
      best
    },
    invariant?=stable,
    limit=96,
    tolerance=0.001,
  )
  fn position(t : Double) -> String {
    snap(t).to_string() + (if rotary { "°" } else { " mm" })
  }
  let lines = []
  if result.contact is Some(hit) {
    let w = hit.witness
    lines.push(
      l("Contact at ", "检测到接触 ") +
      position(hit.at) +
      " · " +
      w.first +
      " ↔ " +
      w.second,
    )
  } else if result.nearest is Some(sample) {
    let w = sample.witness
    let low = (result.lower_mm * 1000).floor() / 1000
    let high = (w.clearance.gap_mm * 1000).ceil() / 1000
    lines.push(
      l("Minimum gap bounds · ", "最小间隙范围 · ") +
      low.to_string() +
      " – " +
      high.to_string() +
      " mm · " +
      w.first +
      " ↔ " +
      w.second,
    )
  }
  if result.unresolved is [(a, b), ..] {
    lines.push(
      l("Unresolved intervals · ", "未判定区间 · ") +
      result.unresolved.length().to_string() +
      " · " +
      position(a) +
      " – " +
      position(b),
    )
  } else if result.contact is None {
    lines.push(l("Separated throughout travel", "全行程分离"))
  }
  lines.join("\n")
}
