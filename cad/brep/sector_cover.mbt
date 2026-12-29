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
  wire : Array[Side],
  others : Array[Array[Side]],
  boundary : Array[Side]?,
) -> Unit raise {
  let (low, high) = cover_limits(wire)
  guard (high - low) * EPS < 1 else { fail("Cannot separate winding stations") }
  fn compare(other : Array[Side], self : Bool, enclosing : Bool) -> Unit raise {
    let (lo, hi) = cover_limits(other)
    let mut contained = false
    for dx in turn_copies(low, high, lo, hi) {
      if self && dx <= 0 {
        continue
      }
      let shift = v(dx, 0, 0)
      let transform = @solid.translation(shift)
      for a in wire {
        let c = a.curve.placed(transform)
        for b in other {
          let mut contact = false
          crossings(c, b.curve, _ => contact = true)
          guard !contact else { fail("Crossing trims on a periodic support") }
        }
      }
      if self {
        continue
      }
      let within = inside(other, wire[0].curve.at(0).add(shift))
      if enclosing {
        if within {
          contained = true
        }
      } else if within || inside(wire, other[0].curve.at(0).sub(shift)) {
        fail("Nested openings on a periodic support")
      }
    }
    guard !enclosing || contained else {
      fail("Opening lies outside the selected sector")
    }
  }
  if high - low >= 1 - EPS {
    compare(wire, true, false)
  }
  if boundary is Some(outer) {
    compare(outer, false, true)
  }
  for prev in others {
    compare(prev, false, false)
  }
}
