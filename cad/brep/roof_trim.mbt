///|
// Keep the authored supports. The overlap is a tracing domain only.
fn trim_roofs(
  a : Roof,
  b : Roof,
  op : Boolean,
  common : Bool,
  windows? : (RoofWindow, RoofWindow),
) -> Part raise {
  let all = [true, true, true, true]
  let (u, w) = windows.unwrap_or(
    ({ net: a.net, walls: all, }, { net: b.net, walls: all, }),
  )
  let x = spline_wire(u.net)
  let y = spline_wire(w.net)
  let left = a.cap(x, true).domain()
  let right = b.cap(y, true).domain()
  let field = if common {
    SectionField::new(a.net, Spline(b.net), common=true)
  } else if shared_chart(u.net, w.net, v(0, 0, 1)) is Some(chart) {
    chart
  } else {
    SectionField::new(u.net, Spline(w.net))
  }
  let touches = []
  let contacts = []
  let sections = if windows is Some(_) {
    field.window_sections(touches, contacts)
  } else {
    field.traces(touches~)
  }
  if op == Cut && touches.any(t => t.normal.z > 0) {
    fail("Point contact would pinch the cut to zero thickness")
  }
  let events = touches.map(t => t.point) + contacts.map(t => t.point)
  let first = []
  let second = []
  for c in sections {
    events.append([c.at(0), c.at(1)])
    let p = c.at(0.5)
    let tangent = left.patch.outward(p).cross(right.patch.outward(p))
    guard tangent.length() > 1.0e-9 else { fail("Tangent spline roofs") }
    let forward = tangent.dot(c.derivative(0.5)) > 0
    let seam = if forward == (op == Common) { c } else { c.reverse() }
    first.push(seam)
    second.push(seam.reverse())
  }
  let base = []
  let patches = []
  if op != Common {
    a.outer_rim(u, x, first, base, patches)
  }
  if op == Join {
    b.outer_rim(w, y, second, base, patches)
  }
  for i, edge in x {
    let upper = split_curve_at(edge, events)
    let lower = split_curve_at(y[i], events)
    guard upper.length() == lower.length() else {
      fail("Inconsistent spline wall events")
    }
    let outside_a = !u.walls[i] && op != Common
    let outside_b = !w.walls[i] && op == Join
    let owners = if !u.walls[i] {
      b.sides[i]
    } else if !w.walls[i] || op == Cut {
      a.sides[i]
    } else {
      a.sides[i] + b.sides[i]
    }
    for j, c in upper {
      let d = lower[j]
      let delta = transverse(w.net, v(0, 0, 1), c.at(0.5)).0
      guard delta.abs() > EPS else { fail("Unresolved spline wall order") }
      let keep = (op == Common) == (delta < 0)
      // A CCW boundary contributes positively on an upper cap.
      // Subtract the exterior contribution to cancel artificial seams.
      // A surviving pair bounds exactly one exposed vertical interval.
      fn bit(active : Bool) -> Int32 {
        if active {
          1
        } else {
          0
        }
      }
      let ca = bit(keep) - bit(outside_a)
      let cb = (if op == Cut { -bit(keep) } else { bit(!keep) }) -
        bit(outside_b)
      let floor = ca + cb
      if ca == 0 && cb == 0 {
        continue
      }
      if ca != 0 {
        first.push(if ca > 0 { c } else { c.reverse() })
      }
      if cb != 0 {
        second.push(if cb > 0 { d } else { d.reverse() })
      }
      if floor != 0 {
        let top = if ca != 0 { c } else { d }
        let rim = if floor > 0 { top } else { top.reverse() }
        let foot = floor_edge(rim)
        base.push(foot)
        patches.push(curtain(foot, rim, owners))
      } else {
        let (bottom, top, dir) = if delta > 0 { (d, c, ca) } else { (c, d, cb) }
        patches.push(
          if dir > 0 {
            curtain(bottom, top, owners)
          } else {
            curtain(bottom.reverse(), top.reverse(), owners)
          },
        )
      }
    }
  }
  if windows is Some(_) {
    split_wall_posts(patches)
    let owners = if op == Cut { a.base } else { a.base + b.base }
    patches.append(
      plane_patches(
        base.map(curve => { curve, sources: owners, }),
        @solid.identity(),
        false,
        owners,
      ),
    )
  } else if !base.is_empty() {
    patches.push({
      surface: Plane(base[0].at(0), v(0, 0, -1)),
      positive: true,
      sources: a.base + b.base,
      loops: [base.rev().map(c => c.reverse())],
    })
  }
  sew_roof_caps(
    patches,
    left,
    right,
    a.net,
    b.net,
    first,
    second,
    op != Cut,
    contacts,
  )
}

///|
fn sew_roof_caps(
  patches : Array[Patch],
  left : Domain,
  right : Domain,
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  first : Array[Curve],
  second : Array[Curve],
  positive : Bool,
  contacts : Array[RimContact],
) -> Part raise {
  let posts = []
  patches.append(left.trimmed_caps(a, first, true, contacts, posts))
  patches.append(right.trimmed_caps(b, second, positive, contacts, posts))
  // An isocurve separating two touching holes can also cross the
  // opposite cap. Split both uses of each affected edge at that post.
  if !posts.is_empty() {
    for patch in patches {
      for i, wire in patch.loops {
        let pieces = []
        for c in wire {
          pieces.append(split_curve_at(c, posts))
        }
        patch.loops[i] = pieces
      }
    }
  }
  { form: Boundary(stitch(patches)), }
}
