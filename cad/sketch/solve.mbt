///|
fn State::read(s : State, x : Variable) -> Double raise {
  match x {
    X(i) => s.point(i).x
    Y(i) => s.point(i).y
    Size(i) =>
      match s.shape(i) {
        Circle(_, r) | Arc(_, _, r) => r
        _ => fail("Release a radius or arc rise")
      }
  }
}

///|
fn State::write(s : State, x : Variable, n : Double) -> Unit {
  match x {
    X(i) => s.points[i] = { ..s.points[i], x: n, }
    Y(i) => s.points[i] = { ..s.points[i], y: n, }
    Size(i) => {
      let e = s.entities[i]
      let shape = match e.shape {
        Circle(p, _) => Circle(p, n)
        Arc(a, b, _) => Arc(a, b, n)
        other => other
      }
      s.entities[i] = { ..e, shape, }
    }
  }
}

///|
fn State::evaluate(
  s : State,
  rules : Array[Rule],
  owners : Array[Int32]?,
) -> Array[Double] raise {
  let out = []
  for i, r in rules {
    let row = s.errors(r) catch {
      err => fail("#" + (i + 1).to_string() + " · " + err.to_string())
    }
    if owners is Some(ids) {
      for _ in row {
        ids.push(i + 1)
      }
    }
    out.append(row)
  }
  out
}

///|
/// Solve released coordinates and radii. Retain the authored seed and
/// branch on failure. Redundancy is reported by 1-based rule number.
///
/// ```mbt check
/// test {
///   let sk : @sketch.Plan = {
///     next: 2,
///     entities: [{ id: 1, shape: Circle(1, 3), construction: false, }],
///     free: [Size(1)],
///     rules: [{ kind: Diameter, a: 1, b: 0, axis: 0, value: 10, }],
///   }
///   let layout = sk.solve([(1, @solid.v(0, 0, 0))])
///   assert_eq(layout.freedom, 0)
///   assert_true((layout.cells()[0].area_mm2 - 78.53981634).abs() < 1.0e-6)
/// }
/// ```
pub fn Plan::solve(plan : Plan, input : Array[(Int32, Vec)]) -> Layout raise {
  guard input.length() <= 96 &&
    plan.next > 0 &&
    plan.entities.length() <= 96 &&
    plan.free.length() <= 96 &&
    plan.rules.length() <= 96 else {
    fail("Sketch is too large")
  }
  let s : State = { points: Map([]), entities: Map([]), }
  for (id, p) in input {
    guard id > 0 &&
      !s.points.contains(id) &&
      p.z == 0 &&
      p.x.abs() <= 10000 &&
      p.y.abs() <= 10000 else {
      fail("Invalid sketch point")
    }
    s.points[id] = p
  }
  for e in plan.entities {
    guard e.id > 0 && e.id < plan.next && !s.entities.contains(e.id) else {
      fail("Invalid sketch entity")
    }
    s.entities[e.id] = e
    ignore(s.curves(e.id))
  }
  let values = plan.free.mapi((j, x) => {
    guard plan.free.search_by(y => x == y) == Some(j) else {
      fail("Duplicate free variable")
    }
    s.read(x)
  })
  let mut worst = 0
  for _ in 0..<48 {
    let owners = []
    let errors = s.evaluate(plan.rules, Some(owners))
    let cost = dot_row(errors, errors)
    let rows = Array::makei(errors.length(), _ => {
      Array::make(values.length(), 0.0)
    })
    // Differentiate only local sketch equations. Neither topology nor
    // Boolean construction runs in the nonlinear iteration.
    for j, x in plan.free {
      let n = values[j]
      let mut h = 1.0e-6 * n.abs().max(1.0)
      if x is Size(_) {
        h = h.min(n.abs() * 0.25)
      }
      s.write(x, n + h)
      let plus = s.evaluate(plan.rules, None)
      s.write(x, n - h)
      let minus = s.evaluate(plan.rules, None)
      s.write(x, n)
      for k, r in rows {
        let kind = plan.rules[owners[k] - 1].kind
        let jump = plus[k] - minus[k]
        // At exactly 90° (or 180°) both rotations can be equally
        // short. Pick a single branch for the linearization.
        let slope = if kind is (Parallel | Collinear | Perpendicular | Angle) &&
          (
            (
              jump.abs() < h * 1.0e-5 &&
              (plus[k] - errors[k]).abs() > h * 1.0e-6
            ) ||
            (jump.abs() > 1.0e-3 && plus[k] * minus[k] < 0)
          ) {
          if (plus[k] - errors[k]).abs() < (minus[k] - errors[k]).abs() {
            (plus[k] - errors[k]) / h
          } else {
            (errors[k] - minus[k]) / h
          }
        } else {
          jump / (h * 2)
        }
        r[j] = slope
      }
    }
    let (delta, redundant, freedom) = project_rows(
      rows,
      errors,
      values.length(),
    )
    if cost <= 1.0e-20 {
      let curves = []
      let solved = plan.entities.map(e => s.entities[e.id])
      for e in solved {
        for c in s.curves(e.id) {
          curves.push((e.id, c))
        }
      }
      let extra = []
      for k in redundant {
        let id = owners[k - 1]
        if !extra.contains(id) {
          let mut full = true
          for j, v in owners {
            if v == id && !redundant.contains(j + 1) {
              full = false
            }
          }
          if full {
            extra.push(id)
          }
        }
      }
      let points = input.map(pair => s.points[pair.0])
      guard points.all(p => p.x.abs() <= 10000 && p.y.abs() <= 10000) else {
        fail("Invalid sketch point")
      }
      return { points, entities: solved, curves, freedom, redundant: extra, }
    }
    let mut largest = 0.0
    for i, v in errors {
      if v.abs() > largest {
        largest = v.abs()
        worst = owners[i]
      }
    }
    let mut scale = 1.0
    let mut changed = false
    for _ in 0..<16 {
      for j, x in plan.free {
        s.write(x, values[j] + scale * delta[j])
      }
      let trial = s.evaluate(plan.rules, None) catch {
        _ => {
          scale *= 0.5
          continue
        }
      }
      if dot_row(trial, trial) < cost {
        for j, d in delta {
          values[j] += scale * d
        }
        changed = true
        break
      }
      scale *= 0.5
    }
    if !changed {
      break
    }
  }
  fail("Cannot solve constraint #" + worst.to_string())
}
