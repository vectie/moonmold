///|
// A disk on a periodic support can extend across many turns. The
// transverse coordinate stays bounded. Only the periodic coordinate
// is lifted. Keep ordinary single-chart trims on their original path.
fn covered_sheet(
  s : @nurbs.Surface,
  input : Array[SheetLoop],
  cutting~ : Bool = false,
) -> Int32 raise {
  let axis = periodic_axis(s)
  guard axis != 0 else { return 0 }
  let outer = input.filter(w => w.outer)
  guard outer.length() <= 1 else { fail("Select one outer sheet boundary") }
  // An intersector traces the support before clipping the trims.
  // A section around a closed support has coincident endpoints,
  // even when the eventual clipped piece fits inside a single chart.
  if !cutting && outer is [rim] && rim.name != "/band" {
    let dir = if axis == 1 { v(1, 0, 0) } else { v(0, 1, 0) }
    let mut lo = 1.0
    let mut hi = 0.0
    // Openings can be supplied on a different turn from the rim.
    for loop_ in input {
      for c in loop_.edges {
        c.validate()
        let (a, b) = Curve::Rational(c, 0, 1).cut_range(v(0, 0, 0), dir)
        lo = lo.min(a)
        hi = hi.max(b)
      }
    }
    if lo >= -1.0e-12 && hi <= 1 + 1.0e-12 && hi - lo < 1 - EPS {
      return 0
    }
  }
  axis
}

///|
// Each boundary is simple in the plane before this check. Its
// projection is simple iff it misses every distinct translated copy.
// Two translated copies of the same bounded disk cannot be nested.
fn check_periodic_loop(
  wire : TrimIndex,
  others : Array[TrimIndex],
  boundary : TrimIndex?,
  both~ : Bool = false,
  rims? : TrimIndex,
) -> Unit raise {
  let { x0: low, x1: high, y0: bottom, y1: top, } = wire.tree.bounds()
  guard (high - low) * EPS < 1 && (!both || (top - bottom) * EPS < 1) else {
    fail("Cannot separate winding stations")
  }
  fn compare(other : TrimIndex, self : Bool, enclosing : Bool) -> Unit raise {
    let { x0: lo, x1: hi, y0, y1, } = other.tree.bounds()
    let ys = if both { turn_copies(bottom, top, y0, y1) } else { [0.0] }
    let mut contained = false
    for dx in turn_copies(low, high, lo, hi) {
      for dy in ys {
        if self && (dx < 0 || (dx == 0 && dy <= 0)) {
          continue
        }
        let shift = v(dx, dy, 0)
        let physical = if enclosing { rims.unwrap_or(other) } else { other }
        guard !wire.touches(physical, dx, dy~) else {
          fail("Crossing trims on a periodic support")
        }
        if self {
          continue
        }
        let within = inside(other.parts, wire.parts[0].curve.at(0).add(shift))
        if enclosing {
          if within {
            contained = true
          }
        } else if within ||
          inside(wire.parts, other.parts[0].curve.at(0).sub(shift)) {
          fail("Nested openings on a periodic support")
        }
      }
    }
    guard !enclosing || contained else {
      fail("Opening lies outside the selected sector")
    }
  }
  if high - low >= 1 - EPS || (both && top - bottom >= 1 - EPS) {
    compare(wire, true, false)
  }
  if boundary is Some(outer) {
    compare(outer, false, true)
  }
  for prev in others {
    compare(prev, false, false)
  }
}
