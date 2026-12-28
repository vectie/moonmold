///|
// A STEP face number only identifies an entity in that particular file.
// Match unchanged faces directly. Only the remaining faces need
// partition comparison and cancellation of internal seams.
fn same_basis(a : @nurbs.Basis, b : @nurbs.Basis, flip~ : Bool = false) -> Bool {
  guard a.degree == b.degree && a.knots.length() == b.knots.length() else {
    return false
  }
  for i, t in a.knots {
    let k = if flip {
      1.0 - b.knots[b.knots.length() - 1 - i]
    } else {
      b.knots[i]
    }
    if (t - k).abs() > 1.0e-12 {
      return false
    }
  }
  true
}

///|
fn same_poles(
  a : Array[@nurbs.Pole],
  b : Array[@nurbs.Pole],
  ratio : Double,
) -> Bool {
  guard a.length() == b.length() else { return false }
  for i, p in a {
    if p.point.sub(b[i].point).length() > EPS ||
      (p.weight - ratio * b[i].weight).abs() > 1.0e-10 * p.weight {
      return false
    }
  }
  true
}

///|
fn same_support(a : Surface, b : Surface) -> Bool {
  guard a is Spline(s) &&
    b is Spline(t) &&
    same_basis(s.u, t.u) &&
    same_basis(s.v, t.v) else {
    return false
  }
  let ratio = s.net[0][0].weight / t.net[0][0].weight
  for i, row in s.net {
    if !same_poles(row, t.net[i], ratio) {
      return false
    }
  }
  true
}

///|
fn same_trim(a : Curve, b : Curve) -> Bool {
  fn equal(p : Vec, q : Vec) {
    p.sub(q).length() <= EPS
  }
  match (a, b) {
    (Line(p, q), Line(x, y)) => equal(p, x) && equal(q, y)
    (Bezier(p, q, r, s), Bezier(x, y, z, w)) =>
      equal(p, x) && equal(q, y) && equal(r, z) && equal(s, w)
    (Arc(p, q, r, t), Arc(x, y, z, w)) =>
      equal(p, x) && equal(q, y) && equal(r, z) && (t - w).abs() <= 1.0e-10
    (Trace(ps), Trace(qs)) => {
      guard ps.length() == qs.length() else { return false }
      for i, p in ps {
        if !equal(p, qs[i]) {
          return false
        }
      }
      true
    }
    (Rational(c, u, v), Rational(d, x, y)) => {
      let flip = (u < v) != (x < y)
      let ps = if flip { d.poles.rev() } else { d.poles }
      let start = if flip { 1.0 - x } else { x }
      let end = if flip { 1.0 - y } else { y }
      (u - start).abs() < 1.0e-12 &&
      (v - end).abs() < 1.0e-12 &&
      same_basis(c.basis, d.basis, flip~) &&
      same_poles(c.poles, ps, c.poles[0].weight / ps[0].weight)
    }
    _ => false
  }
}

///|
fn same_wire(a : Array[Curve], b : Array[Curve]) -> Bool {
  if a.length() != b.length() {
    return false
  }
  for start in 0..<b.length() {
    let mut agrees = true
    for i, c in a {
      if !same_trim(c, b[(start + i) % b.length()]) {
        agrees = false
        break
      }
    }
    if agrees {
      return true
    }
  }
  false
}

///|
/// Match the oriented spline faces of two closed sheet bodies in the
/// same coordinates. A face can have several positive-area partners.
/// Fails if any material or boundary cannot be accounted for.
///
/// ```mbt check
/// test {
///   let compare : (@brep.Body, @brep.Body) -> Array[(Int32, Int32)] raise = @brep.Body::sheet_correspondence
///   ignore(compare)
/// }
/// ```
pub fn Body::sheet_correspondence(
  before : Body,
  after : Body,
) -> Array[(Int32, Int32)] raise {
  let matched = []
  let used = Array::make(after.faces.length(), false)
  let missing = []
  for i, f in before.faces {
    let wires = before.patch(f).loops
    let candidates = []
    for j, g in after.faces {
      if f.positive != g.positive ||
        f.loops.length() != g.loops.length() ||
        !same_support(f.surface, g.surface) {
        continue
      }
      let remaining = after.patch(g).loops
      for k, wire in wires {
        if remaining.search_by(other => same_wire(wire, other)) is Some(p) &&
          (k != 0 || p == 0) {
          ignore(remaining.remove(p))
        } else {
          break
        }
      }
      if remaining.is_empty() {
        candidates.push(j)
      }
    }
    if candidates is [j] && !used[j] {
      matched.push((i, j))
      used[j] = true
    } else {
      missing.push(i)
    }
  }
  if !missing.is_empty() {
    let free = []
    for j, taken in used {
      if !taken {
        free.push(j)
      }
    }
    let splits = sheet_covers(before, after, missing, free)
    let merges = sheet_covers(after, before, free, missing)
    let assigned = []
    fn assign(left : Array[Int32], right : Array[Int32]) -> Unit raise {
      guard !left.any(i => assigned.contains(i)) && !right.any(j => used[j]) else {
        fail("Repair ambiguous sheet partition")
      }
      for i in left {
        assigned.push(i)
        for j in right {
          matched.push((i, j))
          used[j] = true
        }
      }
    }
    for (i, ids) in splits {
      assign([i], ids)
    }
    for (j, ids) in merges {
      if ids is [i] && splits.contains((i, [j])) {
        continue
      }
      assign(ids, [j])
    }
    let left = missing.filter(i => !assigned.contains(i))
    if !left.is_empty() {
      let right = free.filter(j => !used[j])
      let grid = recover_sheet_grid(before, after, left, right) catch {
        _ => {
          let labels = []
          for i in left {
            labels.append(before.faces[i].sources)
          }
          fail(
            "Repair unmatched or ambiguous sheet faces · " + labels.join(", "),
          )
        }
      }
      for (i, j) in grid {
        matched.push((i, j))
        used[j] = true
      }
    }
    matched.sort_by((l, r) => {
      if l.0 == r.0 {
        l.1.compare(r.1)
      } else {
        l.0.compare(r.0)
      }
    })
  }
  guard used.all(x => x) else {
    fail("Repair additional STEP faces before restoring a loop")
  }
  matched
}
