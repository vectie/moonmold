///|
/// Coordinates and directions are in each section's own sketch frame.
/// Chord includes spline edges. Turn compares directed straight edges.
#derive(Eq, FromJson, ToJson)
pub(all) enum Metric {
  X
  Y
  Length
  Chord
  Radius
  Turn
}

///|
/// For a scalar measure, second = scale * first + offset. The same
/// residual can move either or both rows according to released axes.
#derive(Eq, FromJson, ToJson)
pub(all) struct Coupling {
  first : Double
  second : Double
  a : Int32
  b : Int32
  metric : Metric
  scale : Double
  offset : Double
}

///|
pub struct SectionSolution {
  construction : @brep.Construction
  freedom : Int32
  redundant : Array[Int32]
}

///|
priv struct Slice {
  i : Int32
  t : Double
  plane : @solid.Frame
  flat : FlatProfile
  state : State
}

///|
fn Slice::measure(row : Slice, metric : Metric, id : Int32) -> Double raise {
  let s = row.state
  match metric {
    X => s.point(id).x
    Y => s.point(id).y
    Length => s.line(id).1.length()
    Radius => {
      let r = s.round(id).1
      guard s.shape(id) is Arc(_, _, h) &&
        row.flat.rises[id - 1] is Some(original) &&
        original * h > 0 else {
        fail("Preserve the arc direction")
      }
      r
    }
    Chord => s.point(id).sub(s.point(id % row.flat.edges.length() + 1)).length()
    Turn => fail("Select two lines")
  }
}

///|
priv struct Joint {
  left : Slice
  right : Slice
  rule : Coupling
}

///|
fn Joint::residual(j : Joint) -> Double raise {
  let { left, right, rule, } = j
  let { metric, a, b, scale, offset, .. } = rule
  if metric is Turn {
    let u = left.state.line(a).1
    let v = right.state.line(b).1
    let theta = offset * @math.PI / 180
    let c = u.dot(v)
    let s = u.cross(v).z
    return u.length().min(v.length()) *
      @math.atan2(
        s * @math.cos(theta) - c * @math.sin(theta),
        c * @math.cos(theta) + s * @math.sin(theta),
      )
  }
  right.measure(metric, b) - scale * left.measure(metric, a) - offset
}

///|
// A measured radius can have a near-zero residual at the wrong rise
// near a semicircle. Carry exact driving values along radius links,
// in either order. These are starting points, never extra equations.
fn Slice::fixed_radius(row : Slice, id : Int32) -> Double? raise {
  let p = row.flat.plan
  let radius = row.measure(Radius, id)
  for r in p.rules {
    if r.a == id && r.kind is (Radius | Diameter) {
      return Some(if r.kind is Diameter { r.value / 2 } else { r.value })
    }
  }
  guard row.state.shape(id) is Arc(a, b, _) else { return None }
  if p.free.any(x => {
      match x {
        Size(k) => k == id
        X(k) | Y(k) => k == a || k == b
      }
    }) {
    None
  } else {
    Some(radius)
  }
}

///|
fn Slice::start_radius(row : Slice, id : Int32, target : Double) -> Unit raise {
  guard row.flat.plan.free.contains(Size(id)) && target.is_finite() else {
    return
  }
  let s = row.state
  guard s.shape(id) is Arc(a, b, h) else { return }
  let half = s.point(a).sub(s.point(b)).length() / 2
  s.write(Size(id), rise_for_radius(h, half, target))
}

///|
fn seed_radii(joints : Array[Joint]) -> Unit raise {
  let radii = joints.filter(j => j.rule.metric is Radius)
  let known : Map[(Int32, Int32), Double] = Map([])
  for j in radii {
    for (row, id) in [(j.left, j.rule.a), (j.right, j.rule.b)] {
      if row.fixed_radius(id) is Some(r) {
        known[(row.i, id)] = r
      }
    }
  }
  for _ in 0..<radii.length() {
    let before = known.length()
    for j in radii {
      let { a, b, scale, offset, .. } = j.rule
      let l = (j.left.i, a)
      let r = (j.right.i, b)
      match (known.get(l), known.get(r)) {
        (Some(x), None) => {
          known[r] = x * scale + offset
          j.right.start_radius(b, known[r])
        }
        (None, Some(y)) => {
          known[l] = (y - offset) / scale
          j.left.start_radius(a, known[l])
        }
        _ => ()
      }
    }
    if known.length() == before {
      break
    }
  }
  // With no driving end only move a singular seed. Otherwise let
  // the least-displacement step distribute motion between both ends.
  for j in radii {
    let { a, b, scale, offset, .. } = j.rule
    if known.contains((j.left.i, a)) {
      continue
    }
    let x = j.left.measure(Radius, a)
    let y = j.right.measure(Radius, b)
    if j.right.flat.rises[b - 1] is Some(h) &&
      (h.abs() - y).abs() < 1.0e-10 &&
      x * scale + offset > y {
      j.right.start_radius(b, x * scale + offset)
    } else if j.left.flat.rises[a - 1] is Some(h) &&
      (h.abs() - x).abs() < 1.0e-10 &&
      (y - offset) / scale > x {
      j.left.start_radius(a, (y - offset) / scale)
    }
  }
}

///|
// Give each local rule one owner regardless of its residual count.
// Joint equations come last so duplicate links point to their own IDs.
fn solve_together(
  rows : Array[Slice],
  links : Array[Coupling],
  out : Array[Array[@nurbs.Curve]],
) -> (Int32, Array[Int32]) raise {
  if links.is_empty() {
    return (0, [])
  }
  guard links.length() <= 96 else { fail("Too many section links") }
  fn find(t : Double) -> Slice raise {
    guard rows.search_by(s => s.t == t) is Some(i) else {
      fail("Unknown linked section")
    }
    rows[i]
  }
  let joints = links.mapi((k, r) => {
    guard r.first != r.second &&
      r.a > 0 &&
      r.b > 0 &&
      r.scale.is_finite() &&
      r.scale != 0 &&
      r.offset.is_finite() &&
      (!(r.metric is Turn) || (r.scale == 1 && r.offset.abs() <= 180)) else {
      fail("Check section link #" + (k + 1).to_string())
    }
    let left = find(r.first)
    let right = find(r.second)
    Joint::{ left, right, rule: r, }
  })
  seed_radii(joints)
  let vars = []
  let labels = []
  let wrapped = []
  for row in rows {
    for v in row.flat.plan.free {
      vars.push((row.state, v))
    }
    for k, r in row.flat.plan.rules {
      labels.push("section t=" + row.t.to_string() + " #" + (k + 1).to_string())
      wrapped.push(r.kind is (Parallel | Collinear | Perpendicular | Angle))
    }
  }
  let base = labels.length()
  for i, link in links {
    labels.push("section link #" + (i + 1).to_string())
    wrapped.push(link.metric is Turn)
  }
  fn evaluate(owners : Array[Int32]?) -> Array[Double] raise {
    let errors = []
    let mut n = 0
    for row in rows {
      for r in row.flat.plan.rules {
        let values = row.state.errors(r) catch {
          e => fail(labels[n] + " · " + e.to_string())
        }
        n += 1
        errors.append(values)
        if owners is Some(ids) {
          for _ in values {
            ids.push(n)
          }
        }
      }
    }
    for j in joints {
      let err = j.residual() catch {
        e => fail(labels[n] + " · " + e.to_string())
      }
      guard err.is_finite() else { fail("Check " + labels[n]) }
      errors.push(err)
      n += 1
      if owners is Some(ids) {
        ids.push(n)
      }
    }
    errors
  }
  let (freedom, extra) = solve_rows(
    vars.map(pair => pair.0.read(pair.1)),
    (i, x) => vars[i].0.write(vars[i].1, x),
    evaluate,
    i => vars[i].1 is Size(_),
    n => wrapped[n - 1],
    describe=n => labels[n - 1],
  )
  for row in rows {
    let flat = row.flat
    let layout = flat.plan.layout(row.state, flat.input, freedom, [])
    out[row.i] = restore_section(row.plane, flat.rebuild(layout), out[row.i])
  }
  (freedom, extra.filter(n => n > base).map(n => n - base))
}
