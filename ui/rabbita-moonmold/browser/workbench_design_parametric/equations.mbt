///|
// Adjustable values are the signed offsets the user explicitly released.
// All other dimensions and the directed reference graph remain hard inputs.
#derive(Eq, FromJson, ToJson)
priv enum Adjustable {
  U(Int32)
  V(Int32)
}

///|
#derive(Eq, FromJson, ToJson)
priv enum Equation {
  Spacing(Int32, Int32, Double)
  Horizontal(Int32, Int32)
  Vertical(Int32, Int32)
  Equal(Int32, Int32, Int32, Int32)
  ParallelChords(Int32, Int32, Int32, Int32)
  NormalChords(Int32, Int32, Int32, Int32)
}

///|
#derive(Eq, FromJson, ToJson)
priv struct System {
  free : Array[Adjustable]
  rules : Array[Equation]
}

///|
priv struct Solution {
  points : Array[V3]
  freedom : Int32
  redundant : Array[Int32]
}

///|
fn System::empty() -> System {
  { free: [], rules: [], }
}

///|
fn System::copy(s : System) -> System {
  { free: s.free.copy(), rules: s.rules.copy(), }
}

///|
// Dot and cross residuals use unit directions. Scale angular constraints to a
// length at the current sketch size to balance them with distance residuals.
fn Equation::residual(
  rule : Equation,
  index : Map[Int32, Int32],
  points : Array[V3],
) -> Double raise {
  fn chord(i : Int32, j : Int32) -> V3 raise {
    guard i != j && index.get(i) is Some(a) && index.get(j) is Some(b) else {
      fail("Choose two existing sketch points")
    }
    points[b].minus(points[a])
  }
  match rule {
    Spacing(i, j, d) => {
      guard size_ok(d) else { fail("Check distance") }
      chord(i, j).norm() - d
    }
    Horizontal(i, j) => chord(i, j).y
    Vertical(i, j) => chord(i, j).x
    Equal(i, j, k, m) => chord(i, j).norm() - chord(k, m).norm()
    ParallelChords(i, j, k, m) | NormalChords(i, j, k, m) => {
      let a = chord(i, j)
      let b = chord(k, m)
      let scale = a.norm().max(b.norm())
      guard a.norm() > 0.00001 && b.norm() > 0.00001 else {
        fail("Coincident sketch points")
      }
      if rule is ParallelChords(_, _, _, _) {
        a.cross(b).z / scale
      } else {
        a.dot(b) / scale
      }
    }
  }
}

///|
fn dot_row(x : Array[Double], y : Array[Double]) -> Double {
  let mut total = 0.0
  for i, v in x {
    total += v * y[i]
  }
  total
}

///|
// Orthogonalize rows and their right sides together. The minimum-length
// update leaves unconstrained directions alone. A dependent row is only
// redundant at convergence, never a reason to accept a residual.
fn project_rows(
  rows : Array[Array[Double]],
  errors : Array[Double],
  width : Int32,
) -> (Array[Double], Array[Int32], Int32) {
  let basis : Array[Array[Double]] = []
  let redundant = []
  let delta = Array::make(width, 0.0)
  for i, row in rows {
    let rhs = -errors[i] - dot_row(delta, row)
    for _ in 0..<2 {
      for b in basis {
        let coeff = dot_row(row, b)
        for j, x in b {
          row[j] -= coeff * x
        }
      }
    }
    let norm = dot_row(row, row).sqrt()
    if norm <= 0.0000001 {
      redundant.push(i + 1)
      continue
    }
    for j in 0..<width {
      row[j] /= norm
      delta[j] += row[j] * rhs / norm
    }
    basis.push(row)
  }
  (delta, redundant, width - basis.length())
}

///|
fn Section::solve_profile(s : Section) -> Solution raise {
  let points = resolve_knots(s.nodes)
  guard s.system is Some(sys) else {
    return { points, freedom: 0, redundant: [], }
  }
  guard sys.free.length() <= 64 && sys.rules.length() <= 64 else {
    fail("Too many sketch constraints")
  }
  let index : Map[Int32, Int32] = Map([])
  for i, node in s.nodes {
    index[node.id] = i
  }
  // Constant derivatives of the directed dimensions. A free offset affects
  // exactly its descendants on one axis. Resolve the graph once per solve.
  let directions = sys.free.mapi((col, v) => {
    let (target, u) = match v {
      U(i) => (i, true)
      V(i) => (i, false)
    }
    guard index.contains(target) && sys.free.search_by(x => x == v) == Some(col) else {
      fail("Check adjustable sketch dimensions")
    }
    s.nodes.map(p => {
      let mut key = p.id
      while key != 0 && key != target {
        let q = s.nodes[index[key]]
        key = if u { q.from_u } else { q.from_v }
      }
      if key == 0 {
        vec(0, 0, 0)
      } else if u {
        vec(1, 0, 0)
      } else {
        vec(0, 1, 0)
      }
    })
  })
  fn residual(q : Array[V3]) -> Array[Double] raise {
    sys.rules.mapi((i, r) => {
      r.residual(index, q) catch {
        err =>
          fail("Constraint · #" + (i + 1).to_string() + " · " + message(err))
      }
    })
  }
  let mut current = points
  let mut worst = 0
  for _ in 0..<32 {
    let errors = residual(current)
    let rows = Array::makei(errors.length(), _ => {
      Array::make(directions.length(), 0.0)
    })
    for j, d in directions {
      let step = 0.000001
      let hi = residual(current.mapi((k, p) => p.plus(d[k].times(step))))
      let lo = residual(current.mapi((k, p) => p.minus(d[k].times(step))))
      for i in 0..<errors.length() {
        rows[i][j] = (hi[i] - lo[i]) / (2.0 * step)
      }
    }
    let (delta, redundant, freedom) = project_rows(
      rows,
      errors,
      directions.length(),
    )
    let cost = dot_row(errors, errors)
    if cost <= 1.0e-16 {
      return { points: current, freedom, redundant, }
    }
    for i, e in errors {
      if e.abs() > errors[worst].abs() {
        worst = i
      }
    }
    let mut scale = 1.0
    let mut improved = false
    for _ in 0..<14 {
      let trial = current.mapi((i, p) => {
        let mut pt = p
        for j, d in directions {
          pt = pt.plus(d[i].times(delta[j] * scale))
        }
        pt
      })
      let next = residual(trial) catch {
        _ => {
          scale *= 0.5
          continue
        }
      }
      if dot_row(next, next) < cost {
        current = trial
        improved = true
        break
      }
      scale *= 0.5
    }
    if !improved {
      break
    }
  }
  fail(
    "Constraint · #" +
    (worst + 1).to_string() +
    " · " +
    l(
      "Cannot solve. Release a dimension or revise the rule.", "无法求解，请放开一个尺寸或修改约束。",
    ),
  )
}
