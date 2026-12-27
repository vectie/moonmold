///|
// A and B share a footprint and datum. Split the wall and its floor
// at the very same events, including non-corner section endpoints.
fn trim_roofs(a : Roof, b : Roof, op : Boolean, common : Bool) -> Part raise {
  let x = spline_wire(a.net)
  let y = spline_wire(b.net)
  let left = a.cap(x, true).domain()
  let right = b.cap(y, true).domain()
  let field = if common {
    SectionField::new(a.net, Spline(b.net), common=true)
  } else if shared_chart(a.net, b.net, v(0, 0, 1)) is Some(chart) {
    chart
  } else {
    SectionField::new(a.net, Spline(b.net))
  }
  let touches = []
  let sections = field.traces(touches~)
  if op == Cut && touches.any(t => t.normal.z > 0) {
    fail("Point contact would pinch the cut to zero thickness")
  }
  let events = []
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
  fn pieces(c : Curve) -> Array[Curve] {
    let ts = []
    for p in events {
      if c.parameter(p) is Some(t) {
        ts.push(t)
      }
    }
    c.pieces(ts)
  }
  for i, edge in x {
    let upper = pieces(edge)
    let lower = pieces(y[i])
    guard upper.length() == lower.length() else {
      fail("Inconsistent spline wall events")
    }
    for j, c in upper {
      let d = lower[j]
      let delta = transverse(b.net, v(0, 0, 1), c.at(0.5)).0
      guard delta.abs() > EPS else { fail("Unresolved spline wall order") }
      let keep = (op == Common) == (delta < 0)
      if keep {
        first.push(c)
      }
      if op == Cut {
        if keep {
          second.push(d.reverse())
          patches.push(curtain(d, c, a.sides[i]))
        }
      } else {
        if !keep {
          second.push(d)
        }
        let wall = if keep { c } else { d }
        let floor = Curve::Line({ ..wall.at(0), z: 0, }, { ..wall.at(1), z: 0, })
        base.push(floor)
        patches.push(curtain(floor, wall, a.sides[i] + b.sides[i]))
      }
    }
  }
  if !base.is_empty() {
    patches.push({
      surface: Plane(base[0].at(0), v(0, 0, -1)),
      positive: true,
      sources: a.base + b.base,
      loops: [base.rev().map(c => c.reverse())],
    })
  }
  patches.append(left.islands(first, true))
  patches.append(right.islands(second, op != Cut))
  { form: Boundary(stitch(patches)), }
}
