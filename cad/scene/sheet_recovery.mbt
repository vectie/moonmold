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
    if p.point.sub(b[i].point).length() > 1.0e-7 ||
      (p.weight - ratio * b[i].weight).abs() > 1.0e-10 * p.weight {
      return false
    }
  }
  true
}

///|
fn same_support(a : @brep.Surface, b : @brep.Surface) -> Bool {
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
fn same_trim(a : @brep.Curve, b : @brep.Curve) -> Bool {
  fn equal(p : @solid.Vec, q : @solid.Vec) {
    p.sub(q).length() <= 1.0e-7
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
fn sheet_wire(body : @brep.Body, w : Array[@brep.Use]) -> Array[@brep.Curve] {
  w.map(e => {
    let c = body.edges[e.edge].curve
    if e.forward {
      c
    } else {
      c.reverse()
    }
  })
}

///|
fn same_wire(a : Array[@brep.Curve], b : Array[@brep.Curve]) -> Bool {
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
fn sheet_matches(
  before : @brep.Body,
  after : @brep.Body,
) -> Array[(Int32, Int32)] raise {
  let matched = []
  let used = Array::make(after.faces.length(), false)
  let missing = []
  for i, f in before.faces {
    let wires = f.loops.map(w => sheet_wire(before, w))
    let candidates = []
    for j, g in after.faces {
      if f.positive != g.positive ||
        f.loops.length() != g.loops.length() ||
        !same_support(f.surface, g.surface) {
        continue
      }
      let remaining = g.loops.map(w => sheet_wire(after, w))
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
      let grid = sheet_grid(before, after, left, right) catch {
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

///|
fn Form::recovered_sheet(f : Form, restore : String?) -> Form raise {
  match f {
    Feature(id, inner) => Feature(id, inner.recovered_sheet(restore))
    Move(delta, inner) => Move(delta, inner.recovered_sheet(restore))
    Transform(frame, inner) => Transform(frame, inner.recovered_sheet(restore))
    Freeform(SheetSkin(sheet, d, tol)) =>
      if restore is Some(name) {
        Freeform(SheetSkin(Restore(sheet, name), d, tol))
      } else {
        f
      }
    _ => fail("Choose one sheet with its original thickness recipe")
  }
}

///|
/// Check the original single-sheet scene against a STEP rewrite. A
/// requested restoration produces a new scene only after complete,
/// unique correspondence. Inspection alone returns the face mapping.
///
/// ```mbt check
/// test {
///   let inspect : (String, String, String?) -> Json raise = @scene.recover_sheet
///   ignore(inspect)
/// }
/// ```
pub fn recover_sheet(
  source : String,
  step : String,
  restore : String?,
) -> Json raise {
  let scene = decode_scene(source)
  guard scene.objects is [original] && !original.presentation_only else {
    fail("Select one sheet and one STEP body")
  }
  let report = match_sheet(Json(original.shape), step)
  let shape = original.shape.recovered_sheet(restore)
  if restore is Some(_) {
    boundary(Json(shape)).validate()
    return Json(Scene::{ ..scene, objects: [{ ..original, shape, }], })
  }
  report
}

///|
/// Match a compiled sheet in part coordinates to a single STEP copy.
/// One-to-one correspondence preserves v1. A v2 row describes one
/// overlap, so either face index can occur in more than one row.
///
/// ```mbt check
/// test {
///   let match_copy : (Json, String) -> Json raise = @scene.match_sheet
///   ignore(match_copy)
/// }
/// ```
pub fn match_sheet(shape : Json, step : String) -> Json raise {
  let original : Form = @json.from_json(shape)
  ignore(original.recovered_sheet(None))
  let imported = decode_scene(import_step(step).stringify())
  guard imported.objects is [received] else {
    fail("Select one sheet and one STEP body")
  }
  let a = boundary(shape)
  let b = boundary(Json(received.shape))
  let pairs = sheet_matches(a, b)
  let faces = pairs.map(pair => {
    let row : Json = {
      "source_face": pair.0,
      "step_face": pair.1,
      "sources": a.faces[pair.0].sources,
    }
    row
  })
  if pairs.length() == a.faces.length() && pairs.length() == b.faces.length() {
    { "schema": "moonmold.sheet-recovery.v1", "faces": faces }
  } else {
    {
      "schema": "moonmold.sheet-recovery.v2",
      "source_count": a.faces.length(),
      "step_count": b.faces.length(),
      "faces": faces,
    }
  }
}
