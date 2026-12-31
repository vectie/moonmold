///|
// Pinning one coordinate reveals whether a null direction moves it.
// Called on demand, never in the paint loop.
fn Profile::mobile(p : Profile, d : Design) -> Array[@sketch.Variable] raise {
  let q = p.settle(d)
  let n = q.solve(d).freedom
  if n == 0 {
    return []
  }
  q.plan.free.filter(x => {
    let plan = { ..q.plan, free: q.plan.free.filter(y => x != y), }
    plan.solve(q.points).freedom < n
  })
}

///|
fn Profile::infer_rules(
  original : Profile,
  d : Design,
  datum : Int32,
  dimensions : Bool,
) -> Profile raise {
  let seed = original.settle(d)
  let mut result = seed
  if datum > 0 {
    ignore(seed.point(datum))
    result = {
      ..seed,
      plan: {
        ..seed.plan,
        free: seed.plan.free.filter(x => x != X(datum) && x != Y(datum)),
      },
    }
  }
  let mut layout = result.solve(d)
  fn propose(kind : @sketch.Kind, a : Int32, b : Int32, n : Double) {
    let rule = @sketch.Rule::{ kind, a, b, axis: 0, value: n, }
    let plan = result.plan
    guard layout.freedom > 0 && !plan.rules.contains(rule) else { return }
    let next = Profile::{
      ..result,
      plan: { ..plan, rules: plan.rules + [rule], },
    }
    let trial = next.solve(d) catch { _ => return }
    if trial.freedom < layout.freedom &&
      trial.redundant.length() <= layout.redundant.length() &&
      trial.points
      .mapi((i, p) => p.sub(seed.points[i].1).length())
      .all(x => x <= 1.0e-7) {
      result = next
      layout = trial
    }
  }
  let lines : Array[(Int32, Vec)] = []
  for e in seed.plan.entities {
    if e.shape is Line(a, b) {
      let delta = seed.point(b).sub(seed.point(a))
      if delta.y.abs() < 1.0e-8 {
        propose(Horizontal, a, b, 0)
      }
      if delta.x.abs() < 1.0e-8 {
        propose(Vertical, a, b, 0)
      }
      for (id, other) in lines {
        if other.unit().cross(delta.unit()).length() < 1.0e-9 {
          propose(Parallel, id, e.id, 0)
        }
        if other.unit().dot(delta.unit()).abs() < 1.0e-9 {
          propose(Perpendicular, id, e.id, 0)
        }
        if (other.length() - delta.length()).abs() < 1.0e-8 {
          propose(Equal, id, e.id, 0)
        }
      }
      lines.push((e.id, delta))
    }
  }
  if dimensions {
    for (id, delta) in lines {
      propose(Length, id, 0, delta.length())
    }
    for e in seed.plan.entities {
      if e.shape is Circle(_, r) {
        propose(Diameter, e.id, 0, 2 * r)
      }
    }
    if datum > 0 {
      let anchor = seed.point(datum)
      for (id, pt) in seed.points {
        if id != datum {
          propose(Distance, datum, id, pt.sub(anchor).length())
        }
      }
    }
  }
  result.settle(d)
}

///|
fn Profile::add_rule(
  p : Profile,
  rule : @sketch.Rule,
  d : Design,
) -> Profile raise {
  let plan = p.plan
  let next = Profile::{ ..p, plan: { ..plan, rules: plan.rules + [rule], }, }
  next.settle(d) catch {
    err => {
      let remove = []
      for i in 0..<plan.rules.length() {
        let rules = next.plan.rules.copy()
        ignore(rules.remove(i))
        if (try {
            ignore(Profile::{ ..p, plan: { ..plan, rules, }, }.solve(d))
            true
          } catch {
            _ => false
          }) {
          remove.push(i)
        }
      }
      fail(
        err.to_string() +
        " · conflicting rule candidates " +
        Json(remove).stringify(),
      )
    }
  }
}

///|
fn Profile::outline(
  p : Profile,
  d : Design,
  key : @brep.Reference,
) -> Profile raise {
  let (b, i) = d.resolve(key)
  guard key.kind is Face &&
    b.faces[i].surface is Plane(_, n) &&
    n.cross(p.plane.frame(d).z).length() < 1.0e-7 else {
    fail("Choose a parallel planar face")
  }
  let mut next = p
  for loop_ in b.faces[i].loops {
    for edge in loop_ {
      next = next.project(d, b.bind(key.occurrence, Edge, edge.edge))
    }
  }
  next
}
