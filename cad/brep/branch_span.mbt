///|
// Adjacent factors may meet at a strip boundary. Divide out the
// endpoint powers of u and 1-u before proving strict separation
// on the open strip. A small unresolved gap is not a shared arc.
fn ordered_interior(lo : RootGraph, hi : RootGraph) -> Bool {
  let a = bernstein_product(lo.a, hi.b)
  let b = bernstein_product(lo.b, hi.a)
  let w = bernstein_product(lo.a, hi.a)
  let d = a.mapi((i, x) => x - b[i])
  let n = d.length() - 1
  let mut l = 0
  let mut h = n
  while l <= h && d[l].abs() <= 5.0e-14 * w[l] {
    l += 1
  }
  while l <= h && d[h].abs() <= 5.0e-14 * w[h] {
    h -= 1
  }
  guard l <= h else { return false }
  positive_controls(
    Array::makei(h - l + 1, i => {
      let j = l + i
      (d[j] - 1.0e-12 * w[j]) * choose(n, j) / choose(h - l, i)
    }),
    8,
  )
}

///|
// Propose the orders from inside the strip. A slice along the
// boundary only gives their sums. The ordered product must account
// for the entire homogeneous field, including transverse knots.
fn strip_factors(
  base : @nurbs.Surface,
  s : @nurbs.Surface,
) -> (Array[RootGraph], Bool)? raise {
  let orders = branch_slice(s, 0.5).map(p => p.1)
  guard !orders.is_empty() &&
    orders.fold(init=0, (sum, m) => sum + m) <= s.v.degree else {
    return None
  }
  let origin = base.net[0][0].weight
  let ru = base.net[1][0].weight / origin
  let rv = 1.0 +
    (base.net[0][1].weight / origin - 1) / base.v.knots[base.v.degree + 1]
  let charts = [(1.0, 1.0)]
  if ru > 0 && rv > 0 && (ru != 1 || rv != 1) {
    charts.insert(0, (ru, rv))
  }
  for (r, q) in charts {
    let cache = Map([])
    if orders.length() == 2 &&
      propose_factors(
        s,
        orders,
        1,
        r,
        q,
        cache~,
        boundary=true,
        ends=branch_positions(branch_slice(s, 1), orders),
      )
      is Some(ends) {
      for i in 0..<2 {
        guard orders[i] == 1 &&
          contact_power(s, ends[1 - i], ends[i], r, q, at_end=true)
          is Some((power, line)) else {
          continue
        }
        let gs = if i == 0 { [power, line] } else { [line, power] }
        if ordered_interior(gs[0], gs[1]) &&
          verified_factors(s, gs, q, false) is Some(sign) {
          return Some((gs, sign))
        }
      }
    }
    for n in 1..<=s.u.degree.min(8) {
      guard propose_factors(s, orders, n, r, q, cache~) is Some(gs) else {
        continue
      }
      // A simple root becomes ill-conditioned as it approaches
      // a stationary one. Use the sum before testing separation.
      for i in 0..<=gs.length() {
        let candidate = if i == gs.length() {
          gs
        } else {
          guard gs[i].order == 1 && sum_branch(s, gs, i, n, r, q) is Some(g) else {
            continue
          }
          let trial = gs.copy()
          trial[i] = g
          trial
        }
        guard candidate
          .mapi((j, g) => j == 0 || ordered_interior(candidate[j - 1], g))
          .all(x => x) &&
          verified_factors(s, candidate, q, false) is Some(sign) else {
          continue
        }
        return Some((candidate, sign))
      }
    }
  }
  None
}

///|
priv struct GraphRun {
  spans : Array[@nurbs.Curve]
  order : Int32
  forward : Bool
}

///|
fn GraphRun::end(run : GraphRun) -> Vec {
  run.spans.last().unwrap().poles.last().unwrap().point
}

///|
// Across an ordinary knot, extend each graph in the original chart.
// At a split or merge, conserve the full root multiplicity before
// emitting independent arms. An even run contributes only a contact.
fn span_branches(
  base : @nurbs.Surface,
  s : @nurbs.Surface,
  flip : Bool,
) -> Array[SingularBranch]? raise {
  guard s.v.degree >= 2 else { return None }
  let us = s.u.breaks()
  // A clipped support may end exactly at the junction, leaving
  // a single strip with a merged root on its outer boundary.
  let tip = us.length() == 2 &&
    branch_slice(s, 0).length() != branch_slice(s, 1).length()
  guard us.length() > 2 || tip else { return None }
  let runs : Array[GraphRun] = []
  let mut previous : Array[GraphRun] = []
  let mut junction = tip
  for k in 1..<us.length() {
    let x = us[k - 1]
    let y = us[k]
    guard strip_factors(base.trim(x, y, 0, 1), s.trim(x, y, 0, 1))
      is Some((gs, initial)) else {
      return None
    }
    let current = []
    let mut positive = initial
    for g in gs {
      if g.order % 2 == 1 {
        positive = !positive
      }
      let path = remap_u(g.path(), x, y - x)
      current.push(GraphRun::{
        spans: [path],
        order: g.order,
        forward: positive != flip,
      })
    }
    if k == 1 {
      runs.append(current)
    } else {
      let mut j = 0
      let mut i = 0
      while i < previous.length() {
        let p = previous[i].end()
        let start = i
        let next = j
        let mut m = 0
        while i < previous.length() &&
              previous[i].end().sub(p).length() <= 1.0e-12 {
          m += previous[i].order
          i += 1
        }
        while j < current.length() &&
              current[j].spans[0].poles[0].point.sub(p).length() <= 1.0e-12 {
          m -= current[j].order
          j += 1
        }
        guard m == 0 else { return None }
        if i == start + 1 && j == next + 1 {
          let old = previous[start]
          guard current[next].forward == old.forward else { return None }
          old.spans.append(current[next].spans)
          current[next] = old
        } else {
          junction = true
          for index in next..<j {
            runs.push(current[index])
          }
        }
      }
      guard j == current.length() else { return None }
    }
    previous = current
  }
  guard junction else { return None }
  let result = []
  for run in runs {
    guard join_graph_spans(run.spans) is Some(path) else { return None }
    let edge = Curve::Rational(lift_trim(base, path), 0, 1)
    let crossing = run.order % 2 == 1
    result.push(SingularBranch::{
      edge: if !crossing || run.forward {
        edge
      } else {
        edge.reverse()
      },
      crossing,
    })
  }
  Some(result)
}
