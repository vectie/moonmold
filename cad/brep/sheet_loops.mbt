///|
/// Directed rational curves in the support's normalized UV chart.
/// Poles use (u, v, 0). The name survives reordering and edits.
#derive(Eq, Hash, FromJson, ToJson)
pub(all) struct SheetLoop {
  name : String
  outer : Bool
  edges : Array[@nurbs.Curve]
}

///|
/// The first wire bounds the face. An empty name identifies the
/// natural perimeter of the support. A sheet has area and no volume.
#derive(ToJson)
pub struct SheetFace {
  support : @nurbs.Surface
  loops : Array[SheetLoop]
  wires : Array[Array[Curve]]
  area_mm2 : Double
}

///|
fn natural_perimeter() -> SheetLoop raise {
  let corners = [v(0, 0, 0), v(1, 0, 0), v(1, 1, 0), v(0, 1, 0)]
  let edges = corners.mapi((i, p) => {
    @nurbs.curve(@nurbs.bezier(1), [
      { point: p, weight: 1, },
      { point: corners[(i + 1) % 4], weight: 1, },
    ])
  })
  { name: "", outer: true, edges, }
}

///|
fn reversed_uv(curve : @nurbs.Curve) -> @nurbs.Curve raise {
  @nurbs.curve(
    @nurbs.basis(curve.basis.degree, curve.basis.knots.rev().map(t => 1 - t)),
    curve.poles.rev(),
  )
}

///|
// Split into monotone pieces for intersection tests only. Otherwise
// even a single Bezier can cross itself between its endpoints.
fn SheetLoop::checked_parts(
  loop_ : SheetLoop,
  wrap~ : Bool = false,
  planar~ : Bool = false,
) -> (Array[@nurbs.Curve], TrimIndex) raise {
  let parts = []
  let edges = []
  let name = loop_.name
  let owners = []
  for id, uv in loop_.edges {
    uv.validate()
    guard uv.poles.all(p => p.point.z == 0) else {
      fail("Expected UV poles for " + name)
    }
    let c = Curve::Rational(uv, 0, 1)
    if near(c.at(0), c.at(1)) {
      let (a, b) = uv.split(0.5)
      edges.append([a, b])
    } else {
      edges.push(uv)
    }
    // A fitted extremum can have the same ordinate to rounding as the
    // neighbouring knot, with both points inside one model vertex.
    // Coalesce that event for the index only. Keep every actual knot
    // and leave the rational edge used for the lift unchanged.
    fn events(axis : Vec) -> Array[Double] {
      let ts = c.extrema(axis)
      let knots = uv.basis.breaks()
      let mut i = 0
      ts.filter(t => {
        while i + 1 < knots.length() && knots[i + 1] <= t {
          i += 1
        }
        if t == knots[i] || i + 1 >= knots.length() {
          return true
        }
        let p = c.at(t)
        ![knots[i], knots[i + 1]].any(s => {
          let q = c.at(s)
          // Open charts also see a stationary point rounded onto a
          // knot. Require agreement at the loop closure tolerance in
          // both UV coordinates before merging that index event.
          (if planar { near(q, p) } else { q.sub(p).length() <= 1.0e-11 }) &&
          (q.dot(axis) - p.dot(axis)).abs() <=
          2.0e-15 * p.dot(axis).abs().max(1)
        })
      })
    }
    let ts = events(v(1, 0, 0)) + events(v(0, 1, 0))
    ts.sort()
    let mut a = 0.0
    for b in ts {
      if b <= a + 1.0e-12 {
        continue
      }
      let p = c.at(a)
      let q = c.at(b)
      guard !near(p, q) else { fail("Collapsed trim in " + name) }
      for point in [p, q] {
        if planar {
          continue
        }
        let margin = if loop_.outer { -1.0e-12 } else { EPS }
        guard (wrap || (point.x >= margin && point.x <= 1 - margin)) &&
          point.y >= margin &&
          point.y <= 1 - margin else {
          fail("Trim leaves or touches the support rim in " + name)
        }
      }
      let curve = if uv.basis.degree == 1 {
        Curve::Line(p, q)
        // Keep the global stations (including near-knot extrema), but
        // isolate each exact Bezier span for the pairwise tests.
      } else if uv.spans(a, b) is [(_, _, row)] {
        Rational(@nurbs.curve(@nurbs.bezier(uv.basis.degree), row), 0, 1)
      } else {
        c.trim(a, b)
      }
      owners.push(id)
      parts.push(Side::{ curve, sources: [name], })
      a = b
    }
  }
  guard parts.length() >= 2 else { fail("Missing closed loop " + name) }
  let index = TrimIndex::monotone(parts)
  let hits = []
  // A single pair of nearly tangent edges can give many
  // overlapping boxes after splitting at knots. Carry a proven
  // separation across the whole pair, including non-tip spans.
  let count = loop_.edges.length()
  let separated = loop_.edges.mapi((i, path) => {
    separate_arms(path, loop_.edges[(i + count - 1) % count])
  })
  for i, part in parts {
    let c = part.curve
    guard c.at(1).sub(parts[(i + 1) % parts.length()].curve.at(0)).length() <=
      1.0e-11 else {
      fail("Open sheet trim " + name)
    }
    hits.clear()
    index.tree.candidates(index.boxes[i], 0, hits)
    for j in hits {
      if j >= i {
        break
      }
      let u_id = owners[i]
      let v_id = owners[j]
      if u_id != v_id &&
        (
          (separated[u_id] && u_id == (v_id + 1) % count) ||
          (separated[v_id] && v_id == (u_id + 1) % count)
        ) {
        continue
      }
      let other = parts[j].curve
      if (j + 1 == i && separate_returns(c, other)) ||
        (j == 0 && i == parts.length() - 1 && separate_returns(other, c)) {
        continue
      }
      let mut invalid = false
      crossings(c, other, p => {
        if !(j + 1 == i && near(p, c.at(0))) &&
          !(j == 0 && i == parts.length() - 1 && near(p, c.at(1))) {
          invalid = true
        }
      })
      guard !invalid else { fail("Self-intersecting sheet trim " + name) }
    }
  }
  (edges, index)
}

///|
fn SheetLoop::check(
  loop_ : SheetLoop,
  wrap~ : Bool = false,
  planar~ : Bool = false,
) -> (SheetLoop, TrimIndex) raise {
  let (edges, index) = loop_.checked_parts(wrap~, planar~)
  let name = loop_.name
  let area = winding(index.parts)
  guard area.abs() > 1.0e-14 else { fail("Empty sheet trim " + name) }
  let oriented = if (area > 0) == loop_.outer {
    edges
  } else {
    edges.rev().map(reversed_uv)
  }
  ({ ..loop_, edges: oriented, }, index)
}

///|
/// Check a horizontal rational section in model units. Return the
/// signed area in mm². Keep the original seam and direction available
/// to editors that must preserve existing guide correspondence.
pub fn profile_area(edges : Array[@nurbs.Curve]) -> Double raise {
  guard edges.length() >= 2 else { fail("Close the section first") }
  for c in edges {
    c.validate()
  }
  let z = edges[0].poles[0].point.z
  let flat = edges.map(c => {
    @nurbs.curve(
      c.basis,
      c.poles.map(q => {
        guard (q.point.z - z).abs() <= EPS else {
          fail("Select a horizontal section")
        }
        { ..q, point: v(q.point.x, q.point.y, 0), }
      }),
    )
  })
  let loop_ = SheetLoop::{ name: "profile", outer: true, edges: flat, }
  ignore(loop_.checked_parts(planar=true))
  let origin = flat[0].poles[0].point
  let mut area = 0.0
  for c in flat {
    area += Curve::Rational(c, 0, 1).section_area(origin, v(0, 0, 1))
  }
  guard area.abs() > 1.0e-14 else { fail("Empty sheet trim profile") }
  area
}

///|
fn verify_sheet_loops(loops : Array[SheetLoop]) -> Array[SheetLoop] raise {
  if loops.is_empty() {
    return []
  }
  let outer = loops.filter(w => w.outer)
  guard outer.length() <= 1 else { fail("Select one outer sheet boundary") }
  if outer.is_empty() {
    outer.push(natural_perimeter())
  }
  let checked : Array[SheetLoop] = []
  let sides : Array[TrimIndex] = []
  for w in outer + loops.filter(w => !w.outer) {
    let (oriented, index) = w.check()
    for j, prev in sides {
      guard !index.touches(prev, 0) &&
        inside(prev.parts, index.parts[0].curve.at(0)) == (j == 0) &&
        !inside(index.parts, prev.parts[0].curve.at(0)) else {
        fail(
          "Check crossing or nested trims " + checked[j].name + " and " + w.name,
        )
      }
    }
    checked.push(oriented)
    sides.push(index)
  }
  checked
}

///|
// Resolve names before evaluating active wires. Restoring an opening
// also works after an edit puts that former opening outside the sheet.
fn Sheet::sheet_input(
  recipe : Sheet,
) -> (@nurbs.Surface, Array[SheetLoop]) raise {
  let loops : Array[SheetLoop] = []
  let names = []
  fn adopt(
    support : @nurbs.Surface,
    active : Array[SheetLoop],
  ) -> @nurbs.Surface {
    for w in active {
      if w.name == "" {
        continue
      }
      names.push(w.name)
      loops.push(w)
    }
    support
  }
  fn resolve(sheet : Sheet) -> @nurbs.Surface raise {
    match sheet {
      Divide(first, second, use_second, key) =>
        resolve(Keep(first, second, use_second, [key]))
      Keep(first, second, use_second, keys) => {
        let division = first.divide(second)
        guard division.retain(use_second, keys) is [piece] else {
          fail("A sheet recipe needs one connected component")
        }
        let chart = if use_second { division.right } else { division.left }
        let (support, active) = chart.original.localize(piece.loops)
        adopt(support, active)
      }
      Shared(first, second, holes) => {
        let division = first.divide(second)
        guard division.shared_holes() == Some(holes) else {
          fail("Review the shared region and its openings")
        }
        let patch = division.overlaps[0].face
        adopt(patch.support, patch.loops)
      }
      Band(base, low, high) => {
        let s = base.build()
        adopt(s, [winding_boundary(s, low, high)])
      }
      Bound(base, added) => {
        let s = resolve(base)
        guard !added.is_empty() else { fail("Provide a sheet boundary") }
        for w in added {
          guard !w.name.is_empty() &&
            !w.name.contains("/") &&
            !names.contains(w.name) else {
            fail("Use distinct sheet loop names")
          }
          names.push(w.name)
          loops.push(w)
        }
        s
      }
      Restore(base, key) => {
        let s = resolve(base)
        guard loops.search_by(w => w.name == key) is Some(i) else {
          fail("Missing active sheet loop " + key)
        }
        ignore(loops.remove(i))
        s
      }
      Offset(base, d, tol) => resolve(base).normal_offset(d, tol)
      Shift(base, delta) => resolve(base).placed(@solid.translation(delta))
      Swap(base) => {
        let s = resolve(base)
        for i, w in loops {
          let edges = w.edges.map(c => {
            @nurbs.curve(
              c.basis,
              c.poles.map(p => {
                ..p,
                point: v(p.point.y, p.point.x, p.point.z),
              }),
            )
          })
          loops[i] = { ..w, edges, }
        }
        s.transpose()
      }
      _ => sheet.build()
    }
  }
  let s = resolve(recipe)
  (s, loops)
}

///|
fn sheet_patch(
  s : @nurbs.Surface,
  loops : Array[SheetLoop],
  positive : Bool,
  sources : Array[String],
) -> Patch raise {
  if loops.is_empty() {
    return skin(s, spline_wire(s), positive, sources)
  }
  let wires = loops.map(w => {
    let wire = if w.name.is_empty() {
      spline_wire(s)
    } else {
      w.edges.map(uv => spline_edge(lift_trim(s, uv)))
    }
    if positive {
      wire
    } else {
      wire.rev().map(c => c.reverse())
    }
  })
  { surface: Spline(s), loops: wires, positive, sources, }
}

///|
/// Evaluate the support and its active boundaries without adding caps.
///
/// ```mbt check
/// test {
///   let inspect : (@brep.Sheet) -> @brep.SheetFace raise = @brep.Sheet::face
///   ignore(inspect)
/// }
/// ```
pub fn Sheet::face(recipe : Sheet) -> SheetFace raise {
  let (support, input) = recipe.sheet_input()
  if covered_sheet(support, input) != 0 {
    fail("Inspect a closed sheet with Sheet::charts")
  }
  let active = verify_sheet_loops(input)
  open_sheet_face(support, active)
}

///|
fn open_sheet_face(
  support : @nurbs.Surface,
  active : Array[SheetLoop],
) -> SheetFace raise {
  let loops = if active.is_empty() { [natural_perimeter()] } else { active }
  // A line or circular arc may have a different parameter speed.
  // Expose paired curves at identical t even when the solid can
  // simplify their geometric images to analytic edges.
  let wires = loops.map(w => {
    if w.name.is_empty() {
      let t = support.transpose()
      [
        Curve::Rational(t.iso(0), 0, 1),
        Rational(support.iso(1), 0, 1),
        Rational(t.iso(1), 1, 0),
        Rational(support.iso(0), 1, 0),
      ]
    } else {
      w.edges.map(uv => Rational(lift_trim(support, uv), 0, 1))
    }
  })
  let patch = Patch::{
    surface: Spline(support),
    loops: wires,
    positive: true,
    sources: [],
  }
  let acc : Integral = {
    origin: support.net[0][0].point,
    moments: Array::make(10, 0.0),
  }
  let centre = support.at(0.5, 0.5)
  let area_mm2 = if !active.is_empty() &&
    !projectable(support, centre.du.cross(centre.dv)) {
    uv_wire_area(support, loops.map(w => w.edges))
  } else {
    acc.spline(support, patch)
  }
  { support, loops, wires, area_mm2, }
}

///|
/// Validate active UV loops for interactive edits without fitting an
/// offset or integrating the sheet on every input event.
///
/// ```mbt check
/// test {
///   let check : (@brep.Sheet) -> Unit raise = @brep.Sheet::check_trims
///   ignore(check)
/// }
/// ```
pub fn Sheet::check_trims(sheet : Sheet) -> Unit raise {
  let (s, loops) = sheet.sheet_input()
  if closed_layout(s, loops) is None && periodic_layout(s, loops) is None {
    ignore(verify_sheet_loops(loops))
  }
}

///|
// Near a tangential join, two distinct arms may be within EPS of
// one another long after leaving the vertex. Separate their positive
// weight hulls along the common tangent. Only omit a prefix whose
// complete hull is inside the already accepted vertex ball.
fn separate_returns(a : Curve, b : Curve) -> Bool raise {
  guard a is Rational(p, 0, 1) && b is Rational(q, 0, 1) else { return false }
  let tip = p.poles[0].point
  let n = q.poles.length()
  let end = q.poles[n - 1].point
  guard near(tip, end) else { return false }
  // A single Bezier lies strictly inside either open half-plane if
  // its controls lie in the closed half-plane with at least one strict
  // control. Test both coordinates before the tangential return case.
  if p.poles.length() == p.basis.degree + 1 && n == q.basis.degree + 1 {
    for axis in [v(1, 0, 0), v(0, 1, 0)] {
      let d = p.poles[p.basis.degree].point.sub(tip).dot(axis)
      if d.abs() <= EPS {
        continue
      }
      let dir = if d > 0 { axis } else { axis.scale(-1) }
      if tip.sub(end).dot(dir) >= 0 &&
        q.poles[0].point.sub(end).dot(dir) < -EPS &&
        p.poles.all(pt => pt.point.sub(tip).dot(dir) >= 0) &&
        q.poles.all(pt => pt.point.sub(end).dot(dir) <= 0) {
        return true
      }
    }
  }
  guard p.basis.degree >= 3 && q.basis.degree >= 3 else { return false }
  let first = p.poles[1].point.sub(tip)
  let last = q.poles[n - 2].point.sub(tip)
  let d = if first.length() <= EPS && last.length() <= EPS {
    p.poles[2].point.sub(tip)
  } else {
    guard first.length() > EPS &&
      last.length() > EPS &&
      first.unit().dot(last.unit()) > 1 - 1.0e-10 else {
      return false
    }
    first
  }
  guard d.length() > EPS else { return false }
  let normal = v(-d.y, d.x, 0).unit()
  fn side(
    path : @nurbs.Curve,
    start : Double,
    end : Double,
  ) -> (Double, Double) {
    let mut t = start + (end - start) * 0.125
    while !path
          .spans(start, t)
          .all(span => span.2.all(p => p.point.sub(tip).length() < EPS * 0.5)) {
      t = 0.5 * (start + t)
      if (t - start).abs() < 1.0e-8 {
        return (0, 0)
      }
    }
    // A curved centreline can bring an arm back across the tangent.
    // Shorten the separated portion and check the tail normally.
    let mut stop = end
    while (stop - start).abs() > 2 * (t - start).abs() {
      let sign = if path.at(stop).point.sub(tip).dot(normal) > 0 {
        1.0
      } else {
        -1.0
      }
      if path
        .spans(t, stop)
        .all(span => span.2.all(p => sign * p.point.sub(tip).dot(normal) > 0)) {
        return (sign, stop)
      }
      stop = 0.5 * (stop + start)
    }
    (0, 0)
  }
  let (u, s) = side(p, 0, 1)
  let (w, t) = side(q, 1, 0)
  guard u * w < 0 else { return false }
  let mut clear = true
  if s < 1 {
    crossings(a.trim(s, 1), b, _ => clear = false)
  }
  if t > 0 {
    crossings(a, b.trim(0, t), _ => clear = false)
  }
  clear
}

///|
// A straight arm can lie on the tangent, or both arms can bend
// to the same side. If a strictly monotone coordinate agrees
// throughout, compare the other coordinate at equal parameters.
// Require strict separation at every internal knot too.
fn separated_graph_arms(p : @nurbs.Curve, q : @nurbs.Curve) -> Bool {
  let left = p.spans(0, 1)
  let right = q.spans(1, 0)
  guard left.length() == right.length() && !left.is_empty() else {
    return false
  }
  let gaps = left.mapi((i, row) => Profile(row.2).gap(Profile(right[i].2)))
  for swap in [false, true] {
    fn x(v : Vec) {
      if swap {
        v.y
      } else {
        v.x
      }
    }
    fn y(v : Vec) {
      if swap {
        v.x
      } else {
        v.y
      }
    }
    let dir = x(p.poles[p.poles.length() - 1].point) - x(p.poles[0].point)
    if dir.abs() <= EPS {
      continue
    }
    fn directed(row : Array[@nurbs.Pole]) {
      guard (x(row[row.length() - 1].point) - x(row[0].point)) * dir > 0 else {
        return false
      }
      for k in 1..<row.length() {
        if (x(row[k].point) - x(row[k - 1].point)) * dir < 0 {
          return false
        }
      }
      true
    }
    if !left.all(row => directed(row.2)) ||
      !right.all(row => directed(row.2)) ||
      !gaps.all(gap => gap.all(g => x(g).abs() <= 1.0e-13)) {
      continue
    }
    let gap = gaps[0]
    let tail = gaps[gaps.length() - 1]
    let end = y(tail[tail.length() - 1])
    // The first nonzero gap can occur after the curvature jet.
    // Only the common prefix can vanish. Every following pole
    // must separate the arms in the same direction.
    if end.abs() > EPS &&
      gap.search_by(g => y(g).abs() > 1.0e-13) is Some(k) &&
      k >= 2 &&
      gap[k:].all(g => y(g) * end > 0) &&
      gaps[1:].all(span => span.all(g => y(g) * end > 0)) {
      return true
    }
  }
  false
}

///|
// A whole Bezier span lying on the tangent is not a departure.
// Require each span to have an interior strictly in its half-plane.
fn separate_arms(p : @nurbs.Curve, q : @nurbs.Curve) -> Bool {
  // A section can touch a straight rim to higher order. Strict
  // interior controls on each span exclude a second intersection
  // even when the first few poles coincide with the rim.
  fn off_wall(line : @nurbs.Curve, arm : @nurbs.Curve) {
    guard line.poles is [a, b] && arm.basis.degree >= 3 else { return false }
    let axis = if a.point.y == b.point.y {
      v(0, 1, 0)
    } else if a.point.x == b.point.x {
      v(1, 0, 0)
    } else {
      return false
    }
    let origin = a.point.dot(axis)
    guard origin == 0 || origin == 1 else { return false }
    let sign = if origin == 0 { 1.0 } else { -1.0 }
    fn distance(p : @nurbs.Pole) {
      sign * (p.point.dot(axis) - origin)
    }
    for p in [arm.poles[0], arm.poles[arm.poles.length() - 1]] {
      if distance(p) == 0 && !near(p.point, a.point) && !near(p.point, b.point) {
        return false
      }
    }
    for (t, _, row) in arm.spans(0, 1) {
      if !row.all(p => distance(p) >= 0) ||
        !row.any(p => distance(p) > 0) ||
        (t > 0 && distance(row[0]) <= 0) {
        return false
      }
    }
    true
  }
  if off_wall(p, q) || off_wall(q, p) {
    return true
  }
  let tip = p.at(0)
  let last = q.at(1)
  guard near(tip.point, last.point) &&
    tip.tangent.length() > EPS &&
    last.tangent.length() > EPS &&
    tip.tangent.unit().dot(last.tangent.unit()) < -1 + 1.0e-10 else {
    return false
  }
  let axis = v(-tip.tangent.y, tip.tangent.x, 0).unit()
  if separated_graph_arms(p, q) {
    return true
  }
  // Clipping can leave a quadratic arm beside a cubic fit.
  // Their homogeneous separator works at either degree.
  guard p.basis.degree >= 3 && q.basis.degree >= 3 else {
    return parabolic_separator(p, q)
  }
  fn side(c : @nurbs.Curve, start : Double) {
    let mut sign = 0
    for (_, _, row) in c.spans(start, 1 - start) {
      let s = departure_side(row, tip.point, axis)
      // Every interior join must be off the tangent as well.
      // Two spans could otherwise meet the other arm a second time.
      if s == 0 ||
        s * sign < 0 ||
        (
          sign != 0 &&
          row[0].point.sub(tip.point).dot(axis) * sign.to_double() <= 1.0e-13
        ) {
        return 0
      }
      sign = s
    }
    sign
  }
  side(p, 0) * side(q, 1) < 0 || parabolic_separator(p, q)
}

///|
// Two arms may bend to the same side of the tangent and run at
// unrelated speeds. Try the parabola midway between their curvatures.
// Test Y W - k X² on every Bezier span, including both sides of
// every join. Only the value and tangent at the common tip may vanish.
fn parabolic_separator(p : @nurbs.Curve, q : @nurbs.Curve) -> Bool {
  let a = p.at(0)
  let b = q.at(1)
  let x = a.tangent.unit()
  let y = v(-x.y, x.x, 0)
  fn curvature(f : @nurbs.Jet) {
    f.acceleration.dot(y) / f.tangent.dot(f.tangent)
  }
  let left = curvature(a)
  let right = curvature(b)
  let k = (left + right) / 4
  let sign = if left > right { 1.0 } else { -1.0 }
  fn apart(c : @nurbs.Curve, start : Double, dir : Double) {
    for index, span in c.spans(start, 1 - start) {
      let row = span.2
      fn component(axis : Vec) {
        row.map(r => r.point.sub(a.point).dot(axis) * r.weight)
      }
      let u = component(x)
      let w = row.map(r => r.weight)
      let xx = bernstein_product(u, u)
      let yw = bernstein_product(component(y), w)
      let ww = bernstein_product(w, w)
      for j, value in yw {
        let r = dir * (value - k * xx[j])
        if index == 0 && j < 2 {
          guard r.abs() <= 1.0e-13 * ww[j] else { return false }
        } else if !(r > 1.0e-13 * ww[j]) {
          return false
        }
      }
    }
    true
  }
  apart(p, 0, sign) && apart(q, 1, -sign)
}
