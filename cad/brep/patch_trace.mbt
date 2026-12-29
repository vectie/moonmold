///|
// Follow the intersection in the first coordinate s of the tool.
// p holds (u, v, r) such that A(u,v) = B(s,r). All coordinates are
// local to a single pair of Bezier rectangles.
priv struct PatchStation {
  s : Double
  p : Vec
  slope : Vec
}

///|
fn patch_station(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  s : Double,
  p : Vec,
) -> PatchStation raise {
  let left = a.at(p.x, p.y)
  let right = b.at(s, p.z)
  guard crossing_step(left, right.dv, right.du) is Some(slope) &&
    left.point.sub(right.point).length() < 1.0e-10 else {
    fail("Unresolved transverse patch station")
  }
  { s, p, slope, }
}

///|
// With s fixed, the other three coordinates have independent cones.
// Each component is therefore a graph over s. It cannot start or stop
// inside the cell. Check every face, including the tool's two rails.
fn patch_intervals(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  corner : (PatchStation) -> Unit,
  source_span~ : Double = 0,
) -> Array[(PatchStation, PatchStation)] raise {
  let events : Array[PatchStation] = []
  let turns = []
  fn present(s : Double, p : Vec) {
    events.any(e => {
      if (e.s - s).abs() < 1.0e-12 && e.p.sub(p).length() < 1.0e-12 {
        return true
      }
      // A rail and an end face may independently find the same
      // corner. The cone test proves at most one root at fixed s.
      // Compare both lifted points in physical units. An absolute
      // threshold in a subdivided chart shrinks with each split.
      e.s == s &&
      (s == 0 || s == 1) &&
      a.at(e.p.x, e.p.y).point.sub(a.at(p.x, p.y).point).length() < 1.0e-11 &&
      b.at(s, e.p.z).point.sub(b.at(s, p.z).point).length() < 1.0e-11
    })
  }
  fn add(s : Double, p : Vec, turn : (Int32, PatchOrder?)?) -> Unit raise {
    fn snap(x : Double) {
      if x < 1.0e-12 {
        0.0
      } else if x > 1 - 1.0e-12 {
        1.0
      } else {
        x
      }
    }
    let s = snap(s)
    let p = v(snap(p.x), snap(p.y), snap(p.z))
    if turn is Some((i, order)) {
      turns.push((s, p, i, order))
    }
    if !present(s, p) {
      events.push(patch_station(a, b, s, p))
    }
  }
  // First solve the transverse ends. At a corner these give the
  // parameter on the adjacent rail without inverting a multiple root.
  for k in [0.0, 1] {
    patch_crossings(a, b.iso(k), p => add(k, p, None))
  }
  let ends = events.copy()
  // Preserve the original face traversal order when two faces
  // both supply the same vertex at slightly different precision.
  events.clear()
  for k in [0.0, 1] {
    for e in ends {
      if e.s == k && !present(k, e.p) {
        events.push(e)
      }
    }
    patch_crossings(
      a,
      b.transpose().iso(k),
      p => add(p.z, v(p.x, p.y, k), None),
      source_span~,
      endpoints=ends
        .filter(e => e.p.z == k && e.slope.z.abs() <= 1.0e-11)
        .map(e => v(e.p.x, e.p.y, e.s)),
      touch=(p, order) => add(p.z, v(p.x, p.y, k), Some((2, order))),
    )
    patch_crossings(
      b,
      a.iso(k),
      p => add(p.x, v(k, p.z, p.y), None),
      source_span~,
      endpoints=ends
        .filter(e => e.p.x == k && e.slope.x.abs() <= 1.0e-11)
        .map(e => v(e.s, e.p.z, e.p.y)),
      touch=(p, order) => add(p.x, v(k, p.z, p.y), Some((0, order))),
    )
    patch_crossings(
      b,
      a.transpose().iso(k),
      p => add(p.x, v(p.z, k, p.y), None),
      source_span~,
      endpoints=ends
        .filter(e => e.p.y == k && e.slope.y.abs() <= 1.0e-11)
        .map(e => v(e.s, e.p.z, e.p.x)),
      touch=(p, order) => add(p.x, v(p.z, k, p.y), Some((1, order))),
    )
  }
  events.sort_by((a, b) => a.s.compare(b.s))
  let mut start : PatchStation? = None
  let intervals = []
  for event in events {
    // Only a certified repeated root can set a derivative to zero.
    // Another face of the box can report this same point first.
    let turning = [false, false, false]
    let orders = Array::make(3, None)
    let slope = [event.slope.x, event.slope.y, event.slope.z]
    for (s, p, i, order) in turns {
      if (s - event.s).abs() < 1.0e-12 && p.sub(event.p).length() < 1.0e-12 {
        guard slope[i].abs() <= 1.0e-11 else { fail("Inconsistent patch turn") }
        slope[i] = 0
        turning[i] = true
        orders[i] = order
      }
    }
    let j = { ..event, slope: v(slope[0], slope[1], slope[2]), }
    let mut entering = j.s == 0
    let mut leaving = j.s == 1
    for
      i, (x, dx) in [(j.p.x, j.slope.x), (j.p.y, j.slope.y), (j.p.z, j.slope.z)] {
      if x == 0 || x == 1 {
        if turning[i] {
          if orders[i] is Some(root) {
            let (across, speed) = if i == 2 {
              (b.at(j.s, j.p.z).dv, 1.0)
            } else {
              let f = a.at(j.p.x, j.p.y)
              if i == 0 {
                (f.du, j.slope.y)
              } else {
                (f.dv, j.slope.x)
              }
            }
            let lead = root.residual[root.order]
            let rate = lead.dot(across)
            guard rate.abs() > 1.0e-11 * lead.length() * across.length() &&
              speed.abs() > 1.0e-11 else {
              fail("Ambiguous higher patch contact")
            }
            if root.order % 2 == 1 {
              if (x == 0) == (rate * speed > 0) {
                entering = true
              } else {
                leaving = true
              }
            } else if (x == 0) != (rate > 0) {
              entering = true
              leaving = true
            }
            continue
          }
          let dd = j.acceleration(a, b)
          let d = [dd.x, dd.y, dd.z][i]
          guard d.abs() > 1.0e-11 else { fail("Grazing a patch boundary") }
          if (x == 0) != (d > 0) {
            entering = true
            leaving = true
          }
          continue
        }
        guard dx.abs() > 1.0e-11 else { fail("Grazing a patch boundary") }
        if (x == 0) == (dx > 0) {
          entering = true
        } else {
          leaving = true
        }
      }
    }
    // A corner with opposite inequalities meets this box only at the
    // corner. The continuation belongs to its neighbouring rectangles.
    if entering && leaving {
      corner(j)
      continue
    }
    if !entering && !leaving {
      // The arc stays on this side. End a span exactly at the
      // extremum so its two tangent handles stay in the cell.
      guard start is Some(first) && first.s < j.s else {
        fail("Unpaired interior patch turn")
      }
      intervals.push((first, j))
      start = Some(j)
    } else if entering {
      guard start is None else { fail("Ambiguous patch entry") }
      start = Some(j)
    } else {
      guard leaving && start is Some(first) && first.s < j.s else {
        fail("Unpaired patch exit")
      }
      intervals.push((first, j))
      start = None
    }
  }
  guard start is None else { fail("Unpaired patch entry") }
  intervals
}

///|
fn patch_span(
  a : WallCell,
  b : WallCell,
  left : PatchStation,
  right : PatchStation,
  out : Array[RulingSpan],
  depth : Int32,
  tol : Double,
) -> Unit raise {
  let gap = right.s - left.s
  let third = gap / 3
  // For t^m, m > 3, a cubic Hermite handle overshoots the
  // stationary endpoint at every subdivision depth. Shorten the
  // tangent in all four coordinates together. Leave room for
  // roundoff when moving the poles back into the source UVs.
  // The whole-span lift test below still decides acceptance.
  fn handle(a : PatchStation, b : PatchStation, step : Double) {
    let mut scale = 1.0
    let mut stationary = 0
    for
      i, (p, d, q, e) in [
        (a.p.x, a.slope.x, b.p.x, b.slope.x),
        (a.p.y, a.slope.y, b.p.y, b.slope.y),
        (a.p.z, a.slope.z, b.p.z, b.slope.z),
      ] {
      if e.abs() < 1.0e-12 && (p + step * d - q) * (p - q) < 0 {
        scale = scale.min(0.99 * (q - p) / (step * d))
        stationary = stationary.lor(1 << i)
      }
    }
    (step * scale, stationary)
  }
  let (l, at_right) = handle(left, right, third)
  let (r, at_left) = handle(right, left, -third)
  // Preserve the zero slope on exactly the coordinates responsible
  // for limiting the opposite handle, even at a periodic seam.
  fn pole(a : PatchStation, step : Double, stationary : Int32) {
    let p = a.p.add(a.slope.scale(step))
    v(
      if stationary.land(1) != 0 {
        a.p.x
      } else {
        p.x
      },
      if stationary.land(2) != 0 {
        a.p.y
      } else {
        p.y
      },
      if stationary.land(4) != 0 {
        a.p.z
      } else {
        p.z
      },
    )
  }
  let ps = [left.p, pole(left, l, at_left), pole(right, r, at_right), right.p]
  let x = ps.map(p => @nurbs.Pole::{ point: v(p.x, p.y, 0), weight: 1, })
  let stations = if l == third && r == -third {
    Array::makei(4, i => left.s + third * i.to_double())
  } else {
    [left.s, left.s + l, right.s + r, right.s]
  }
  let y = ps.mapi((i, p) => @nurbs.Pole::{
    point: v(stations[i], p.z, 0),
    weight: 1,
  })
  fn within(t : Double) {
    t >= -1.0e-12 && t <= 1 + 1.0e-12
  }
  if ps.all(p => within(p.x) && within(p.y) && within(p.z)) &&
    tensor_lift(a.net.net, x) is Some(first) &&
    tensor_lift(b.net.net, y) is Some(second) &&
    bounded_difference(first, second, tol~) {
    fn original(cell : WallCell, row : Array[@nurbs.Pole]) {
      row.map(p => {
        ..p,
        point: v(
          cell.u0 + (cell.u1 - cell.u0) * p.point.x,
          cell.v0 + (cell.v1 - cell.v0) * p.point.y,
          0,
        ),
      })
    }
    out.push({
      lo: b.u0 + (b.u1 - b.u0) * left.s,
      hi: b.u0 + (b.u1 - b.u0) * right.s,
      sleeve: original(a, x),
      blade: original(b, y),
    })
    return
  }
  let s = (left.s + right.s) / 2
  let initial = left.p.add(right.p).scale(0.5)
  guard depth < 16 && patch_root(a.net, b.net.iso(s), initial) is Some(p) else {
    fail("Cannot bound transverse patch intersection")
  }
  let mid = patch_station(a.net, b.net, s, p)
  patch_span(a, b, left, mid, out, depth + 1, tol)
  patch_span(a, b, mid, right, out, depth + 1, tol)
}

///|
// A regular intersection in (u,v,s,r) has four possible local graph
// coordinates. Put the selected one first on the temporary second
// patch. Return all positions to the source UVs before joining.
fn WallCell::exchanged(c : WallCell) -> WallCell {
  {
    ..c,
    net: c.net.transpose(),
    along: c.across,
    across: c.along,
    u0: c.v0,
    u1: c.v1,
    v0: c.u0,
    v1: c.u1,
  }
}

///|
// In the absence of a graph coordinate, cut the largest parameter
// direction in physical space. A midpoint plane can be tangent to
// the trace. Prove isolated crossings on the proposed interface
// before either child claims a section endpoint.
fn regular_split(
  cell : WallCell,
  opposite : WallCell,
  stagger~ : Bool = false,
) -> (WallCell, WallCell) raise {
  let swap = cell.across.span > cell.along.span
  let c = if swap { cell.exchanged() } else { cell }
  // Stagger the two grids. On symmetric patches equal dyadic
  // subdivisions repeatedly force the trace through an artificial
  // corner, even where the intersection is transverse.
  let first = if stagger { 2.0.sqrt() - 1 } else { 0.5 }
  for t in [first, 1.0 / 3, 2.0 / 3] {
    patch_crossings(opposite.net, c.net.iso(t), _ => ()) catch {
      _ => continue
    }
    let (l, r) = c.net.split(t)
    let k = c.u0 + t * (c.u1 - c.u0)
    let left = wall_cell(c.ring, l, c.u0, k, c.v0, c.v1)
    let right = wall_cell(c.ring, r, k, c.u1, c.v0, c.v1)
    return if swap {
      (left.exchanged(), right.exchanged())
    } else {
      (left, right)
    }
  }
  fail("Cannot isolate a regular patch interface")
}

///|
fn patch_chains(
  sleeve : @nurbs.Surface,
  tool : @nurbs.Surface,
  adaptive~ : Bool,
  periodic~ : Bool,
  wrap_sleeve~ : Bool = true,
  contacts~ : Array[PairedTouch] = [],
) -> Array[Array[RulingSpan]] raise {
  let arcs : Array[Array[RulingSpan]] = []
  let corners = []
  fn span(s : @nurbs.Surface) {
    let box = spline_limits(s)
    box.high.sub(box.low).length()
  }
  let source_span = span(sleeve).max(span(tool))
  // Near a shallow crossing a small lift discrepancy can still move
  // a whole oval. Match the fit budget used by open spatial traces.
  let tol = if wrap_sleeve { EPS } else { 0.02 * EPS }
  fn trace(
    a : WallCell,
    b : WallCell,
    exchange : Bool,
    transpose : Bool,
  ) -> Unit raise {
    // A regular graph may still be too steep to fit. Only publish
    // its arcs and corner contacts after the whole chart succeeds.
    let staged = []
    let points = []
    let b = if transpose { b.exchanged() } else { b }
    fn uv(p : Vec) {
      if transpose {
        v(p.y, p.x, 0)
      } else {
        p
      }
    }
    for
      (left, right) in patch_intervals(
        a.net,
        b.net,
        j => {
          let x = v(
            a.u0 + (a.u1 - a.u0) * j.p.x,
            a.v0 + (a.v1 - a.v0) * j.p.y,
            0,
          )
          let y = uv(
            v(b.u0 + (b.u1 - b.u0) * j.s, b.v0 + (b.v1 - b.v0) * j.p.z, 0),
          )
          points.push(if exchange { (y, x) } else { (x, y) })
        },
        source_span~,
      ) {
      let arc = []
      patch_span(a, b, left, right, arc, 0, tol)
      if !exchange && !transpose {
        staged.push(arc)
      } else {
        staged.push(
          arc.map(part => {
            let mapped = part.blade.map(p => { ..p, point: uv(p.point), })
            if exchange {
              { ..part, sleeve: mapped, blade: part.sleeve, }
            } else {
              { ..part, blade: mapped, }
            }
          }),
        )
      }
    }
    arcs.append(staged)
    corners.append(points)
  }
  // Four independent parameters share this bisection depth. A small
  // closed oval can require more than five splits per direction to
  // isolate a usable graph. Bound total work across the open pair.
  let limit = if wrap_sleeve { 20 } else { 64 }
  let mut remaining = 32000
  fn pair(a : WallCell, b : WallCell, depth : Int32) -> Unit raise {
    if !a.bounds.overlaps(b.bounds) ||
      hulls_apart(a.points(), b.points(), [
        a.along.mean.cross(a.across.mean),
        b.along.mean.cross(b.across.mean),
      ]) {
      return
    }
    if !wrap_sleeve {
      remaining -= 1
      guard remaining >= 0 else { fail("Unresolved open patch intersection") }
    }
    fn attempt(
      x : WallCell,
      y : WallCell,
      swap : Bool,
      transpose : Bool,
    ) -> Bool raise {
      if !independent_cones(
          x.along,
          x.across,
          if transpose {
            y.along
          } else {
            y.across
          },
        ) {
        return false
      }
      trace(x, y, swap, transpose) catch {
        e => if adaptive { return false } else { raise e }
      }
      true
    }
    if attempt(a, b, false, false) ||
      (
        adaptive &&
        (
          attempt(a, b, false, true) ||
          attempt(b, a, true, false) ||
          attempt(b, a, true, true)
        )
      ) {
      return
    }
    if !wrap_sleeve && stationary_pair(a, b) is Some(t) {
      contacts.push(t)
      return
    }
    guard depth < limit else { fail("Non-transverse patch cell") }
    if adaptive {
      if a.along.span.max(a.across.span) >= b.along.span.max(b.across.span) {
        let (l, r) = regular_split(a, b)
        pair(l, b, depth + 1)
        pair(r, b, depth + 1)
      } else {
        let (l, r) = regular_split(b, a, stagger=!wrap_sleeve)
        pair(a, l, depth + 1)
        pair(a, r, depth + 1)
      }
      return
    }
    // Split in the station direction when the cutter's cross curves
    // rotate. Avoid slicing at a potentially constant trim parameter.
    if depth % 2 == 0 {
      let (l, r) = a.halve()
      pair(l, b, depth + 1)
      pair(r, b, depth + 1)
    } else if b.net.v.degree > 1 && depth % 4 == 3 {
      let (l, r) = b.halve()
      pair(a, l, depth + 1)
      pair(a, r, depth + 1)
    } else {
      let (l, r) = b.net.split(0.5)
      let m = (b.u0 + b.u1) / 2
      pair(a, wall_cell(b.ring, l, b.u0, m, b.v0, b.v1), depth + 1)
      pair(a, wall_cell(b.ring, r, m, b.u1, b.v0, b.v1), depth + 1)
    }
  }
  fn cells(s : @nurbs.Surface) -> Array[WallCell] raise {
    let us = s.u.breaks()
    let vs = s.v.breaks()
    let pieces = []
    for i in 1..<us.length() {
      for j in 1..<vs.length() {
        let net = s.trim(us[i - 1], us[i], vs[j - 1], vs[j])
        pieces.push(wall_cell((i, j), net, us[i - 1], us[i], vs[j - 1], vs[j]))
      }
    }
    pieces
  }
  let tools = cells(tool)
  for a in cells(sleeve) {
    for b in tools {
      pair(a, b, 0)
    }
  }
  let result = arcs.flatten()
  let sleeve_closed = wrap_sleeve && double_period(sleeve)
  let tool_closed = periodic && double_period(tool)
  for (p, q) in corners {
    guard result.any(part => {
      [0, 3].any(i => {
        let x = part.sleeve[i].point
        let y = part.blade[i].point
        near(
          x,
          if wrap_sleeve {
            align_turn(p, x, both=sleeve_closed)
          } else {
            p
          },
        ) &&
        near(y, if periodic { align_turn(q, y, both=tool_closed) } else { q })
      })
    }) else {
      fail("Isolated corner contact")
    }
  }
  if adaptive {
    join_patches(arcs, periodic~, wrap_sleeve~, sleeve_closed~, tool_closed~)
  } else {
    ruling_chains(result)
  }
}
