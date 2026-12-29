///|
// The endpoint displacement of a lifted cycle is its pair of winding
// numbers. A contractible loop and its exterior remain separate walks.
fn cycle_turn(ring : Array[SheetUse]) -> Vec {
  ring[ring.length() - 1].curve.at(1).point.sub(ring[0].curve.at(0).point)
}

///|
// A single essential cut opens a handle but does not split it. The
// two incident walks are distinct, unlike a dangling cut on a disk.
fn winding_imprints(rings : Array[Array[SheetUse]]) -> Array[Int32] {
  let rims = rings.filter(r => cycle_turn(r).length() > EPS)
  guard rims is [a, b] &&
    a.length() == b.length() &&
    a.all(e => e.seam != 0 && b.any(t => t.seam == -e.seam)) else {
    return []
  }
  a.map(e => e.seam.abs() - 1)
}

///|
// All disjoint essential curves on the torus share a primitive
// winding up to sign. In that integer basis each rim traverses one
// horizontal period. Its bottommost hit orders all its translates
// on a regular meridian, including when it folds back over the seam.
// Pair an ascending rim with the next descending lift above it.
// The last band may cross the transverse seam as well.
fn closed_cycles(
  rings : Array[Array[SheetUse]],
) -> Array[Array[SheetUse]] raise {
  let disks = []
  let rims = []
  for ring in rings {
    if cycle_turn(ring).length() < EPS {
      disks.push(ring)
    } else {
      rims.push(ring)
    }
  }
  if rims.is_empty() {
    return disks
  }
  let d = cycle_turn(rims[0])
  let f = winding_basis(
    if d.x.round() < 0 || (d.x.round() == 0 && d.y < 0) {
      d.scale(-1)
    } else {
      d
    },
  )
  fn transform(r : Array[SheetUse], inverse : Bool) -> Array[SheetUse] raise {
    r.map(e => { ..e, curve: f.map_curve(e.curve, inverse), })
  }
  let aligned = rims.map(r => transform(r, false))
  let phase = meridian(aligned)
  let up : Array[TurnRim] = []
  let down : Array[TurnRim] = []
  for ring in aligned {
    let t = cycle_turn(ring)
    guard (t.x.abs() - 1).abs() < EPS && t.y.abs() < EPS else {
      fail("Incompatible closed sheet windings")
    }
    let item = turn_rim(ring, phase)
    if t.x > 0 {
      up.push(item)
    } else {
      down.push(item)
    }
  }
  guard up.length() == down.length() else { fail("Unpaired winding rim") }
  let paired = Array::make(down.length(), false)
  for low in up {
    let y = low.hits[0].0
    let mut index = -1
    let mut offset = 0.0
    let mut gap = 1.0
    for i, high in down {
      let z = high.hits[0].0
      let shift = (y - z + EPS).ceil()
      let dy = z + shift - y
      if dy < gap {
        index = i
        offset = shift
        gap = dy
      }
    }
    guard index >= 0 && !paired[index] && gap < 1 - EPS else {
      fail("Ambiguous closed band adjacency")
    }
    paired[index] = true
    let high = down[index]
    let next = TurnRim::{
      pieces: high.pieces.map(e => e.translate_uv(v(0, offset, 0))),
      hits: high.hits.map(h => (h.0 + offset, h.1, h.2)),
    }
    let band = connect_rims(low, next, phase)
    disks.push(transform(band, true))
  }
  disks
}

///|
// A band has no distinguished starting meridian. Test a point
// away from either connector and search in both lattice directions.
fn closed_hole_offset(ring : Array[SheetUse], outer : Array[SheetUse]) -> Vec? {
  let boundary = outer.map(e => e.side())
  let (lo, hi) = cover_limits(boundary)
  let mut bottom = 1.0e30
  let mut top = -1.0e30
  let ties = []
  for edge in outer {
    let c = edge.side().curve
    let (a, b) = c.cut_range(v(0, 0, 0), v(0, 1, 0))
    bottom = bottom.min(a)
    top = top.max(b)
    if edge.seam == 0 && edge.rim is None {
      ties.push(c)
    }
  }
  for edge in ring {
    let p = edge.curve.at(0.5).point
    let mut on_cut = false
    for x in turn_copies(p.x, p.x, lo, hi) {
      for y in turn_copies(p.y, p.y, bottom, top) {
        let delta = v(x, y, 0)
        let q = p.add(delta)
        if ties.any(c => c.parameter(q) is Some(_)) {
          on_cut = true
        } else if inside(boundary, q) {
          return Some(delta)
        }
      }
    }
    if !on_cut {
      break
    }
  }
  None
}

///|
// A supporting plane can meet entire knot curves. Nonnegative basis
// functions and positive weights certify separation throughout an open
// span if at least one active row is strictly off the plane. At a knot
// check the active rows and both one-sided derivative stencils.
fn SheetDomain::supporting_rings(
  f : SheetDomain,
  tool : SheetDomain,
  reverse : Bool,
) -> Array[SheetSeam]? raise {
  guard f.axis == 3 &&
    f.loops.is_empty() &&
    tool.axis == 0 &&
    tool.loops is [w] &&
    w.name == "" &&
    spline_plane(tool.support) is Some(Plane(origin, normal)) else {
    return None
  }
  fn height(p : @nurbs.Pole) {
    p.point.sub(origin).dot(normal)
  }
  let pos = f.support.net.all(row => row.all(p => height(p) >= -1.0e-11))
  guard pos || f.support.net.all(row => row.all(p => height(p) <= 1.0e-11)) else {
    return None
  }
  for swap in [false, true] {
    let s = if swap { f.support.transpose() } else { f.support }
    let on = s.net.map(row => row.all(p => height(p).abs() <= 1.0e-11))
    if !on.contains(true) ||
      s.net.any(row => {
        !row.all(p => height(p).abs() <= 1.0e-11) &&
        !row.all(p => height(p).abs() > EPS)
      }) {
      continue
    }
    guard !on[0] && !on[on.length() - 1] else { return None }
    let lines = []
    let breaks = s.u.breaks()
    let knots = s.u.knots
    for k in 1..<breaks.length() {
      let t = breaks[k]
      let mut clear = false
      let mut occupied = false
      for i, zero in on {
        if !zero && knots[i] < t {
          let end = knots[i + s.u.degree + 1]
          if end >= t {
            clear = true
          }
          if end > t {
            occupied = true
          }
        }
      }
      guard clear else { return None }
      if occupied || t == 1 {
        continue
      }
      // A crease touches the plane too, but is not a smooth tangency.
      for i, zero in on {
        if !zero && knots[i] <= t && knots[i + s.u.degree + 1] >= t {
          let mult = knots[i:i + s.u.degree + 2].filter(x => x == t).length()
          guard mult < s.u.degree else { return None }
        }
      }
      let edge = Curve::Rational(s.iso(t), 0, 1)
      guard edge.exchange_pcurve(tool.support) is Some(image) &&
        image.poles.all(p => {
          p.point.x > EPS &&
          p.point.x < 1 - EPS &&
          p.point.y > EPS &&
          p.point.y < 1 - EPS
        }) else {
        return None
      }
      let uv = if swap {
        sheet_link(v(0, t, 0), v(1, t, 0)).curve
      } else {
        sheet_link(v(t, 0, 0), v(t, 1, 0)).curve
      }
      let (first, second) = if reverse { (image, uv) } else { (uv, image) }
      lines.push(SheetSeam::{ edge, first, second, })
    }
    if !lines.is_empty() {
      return Some(lines)
    }
  }
  None
}
