///|
// Keep zero-, one- and two-dimensional contacts out of the material
// partition. The same pair can have genuine crossings as well.
priv struct SheetContacts {
  points : Array[SheetTouch]
  lines : Array[SheetSeam]
  patches : Array[SheetOverlap]
}

///|
fn SheetFace::shared_edge(
  a : SheetFace,
  b : SheetFace,
  edge : Curve,
) -> SheetSeam raise {
  { edge, first: a.pull_section(edge), second: b.pull_section(edge), }
}

///|
fn SheetFace::common_patch(
  a : SheetFace,
  b : SheetFace,
  patch : SheetFace,
) -> SheetOverlap raise {
  {
    face: patch,
    area_mm2: patch.area_mm2,
    loops: patch.wires.map(w => w.map(c => a.shared_edge(b, c))),
  }
}

///|
// Orient first, then compare the complete aligned homogeneous nets.
// Equal corner positions alone say nothing about the patch interior.
fn aligned_patch(a : @nurbs.Surface, b : @nurbs.Surface) -> Bool raise {
  for u in [0.0, 1] {
    for t in [0.0, 1] {
      if a.at(u, t).point.sub(b.at(u, t).point).length() > 1.0e-12 {
        return false
      }
    }
  }
  let (x, y) = a.aligned(b)
  let scale = x.net[0][0].weight / y.net[0][0].weight
  for i, row in x.net {
    for j, p in row {
      let q = y.net[i][j]
      if (p.weight - scale * q.weight).abs() > 1.0e-13 * p.weight ||
        p.point.sub(q.point).length() > 1.0e-12 {
        return false
      }
    }
  }
  true
}

///|
// A trim overlay needs stronger evidence than entity recovery from
// a fitted STEP file. A nearby skin must still be allowed to cross.
// Check corners cheaply before attempting whole-cell substitutions.
fn recharted_patch(a : @nurbs.Surface, b : @nurbs.Surface) -> Bool {
  let tol = 1.0e-11
  for u in [0.0, 1] {
    for t in [0.0, 1] {
      if a.at(u, t).point.sub(b.at(u, t).point).length() > tol {
        return false
      }
    }
  }
  equivalent_patch(a, b, tolerance=tol) catch {
    _ => false
  }
}

///|
fn SheetFace::overlap_support(
  a : SheetFace,
  b : SheetFace,
  hit : SheetContacts,
) -> Bool raise {
  let s = a.support
  let t = b.support
  let natural_a = a.loops is [{ name: "", .. }]
  let natural_b = b.loops is [{ name: "", .. }]
  let origin = s.net[0][0].point
  for side in [@nurbs.U0, U1, V0, V1] {
    for flip in [false, true] {
      let (i, j) = match side {
        U0 => (0.0, if flip { 1.0 } else { 0.0 })
        U1 => (1.0, if flip { 1.0 } else { 0.0 })
        V0 => (if flip { 1.0 } else { 0.0 }, 0.0)
        V1 => (if flip { 1.0 } else { 0.0 }, 1.0)
      }
      guard near(origin, t.at(i, j).point) else { continue }
      let other = t.oriented(side, true, flip)
      let aligned = aligned_patch(s, other)
      if aligned || recharted_patch(s, other) {
        if natural_a || natural_b {
          hit.patches.push(a.common_patch(b, if natural_a { b } else { a }))
        } else if aligned {
          hit.patches.append(a.overlap_regions(b, s))
        } else {
          hit.patches.append(a.overlap_regions(b, s, transfer=other))
        }
        return true
      }
    }
  }
  false
}

///|
// Rows of a scalar tensor net have positive basis functions in the
// other direction. Isolate every polynomial zero on each knot span.
// On each resulting interval the signs of every coefficient are fixed.
// A mixed sign hull needs the general tracer.
priv struct GapIntervals {
  contacts : Array[(Double, Bool)]
  flat : Array[(Double, Double)]
}

///|
fn gap_intervals(
  s : @nurbs.Surface,
  t : @nurbs.Surface,
  axis : Vec,
) -> GapIntervals? raise {
  let lines : Array[@nurbs.Curve] = []
  let stops = s.u.breaks()
  for j in 0..<s.net[0].length() {
    let line = @nurbs.curve(
      s.u,
      s.net.mapi((i, row) => {
        let p = row[j]
        let z = p.point.sub(t.net[i][j].point).dot(axis) * p.weight
        { point: v(0, 0, z), weight: 1, }
      }),
    )
    for (lo, hi, poles) in line.spans(0, 1) {
      let poly = homogeneous_span(poles).dot(v(0, 0, 1))
      for x in poly.roots() {
        let u = lo + x * (hi - lo)
        if !stops.any(k => (k - u).abs() < 1.0e-12) {
          stops.push(u)
        }
      }
    }
    lines.push(line)
  }
  stops.sort()
  let signs = []
  let flat : Array[(Double, Double)] = []
  for i in 1..<stops.length() {
    let lo = stops[i - 1]
    let hi = stops[i]
    let mut sign = 0
    for c in lines {
      let height = c.at((lo + hi) / 2).point.z
      if height == 0 {
        guard c.spans(lo, hi).all(span => span.2.all(p => p.point.z == 0)) else {
          return None
        }
        continue
      }
      let side = if height > 0 { 1 } else { -1 }
      if sign != 0 && side != sign {
        return None
      }
      sign = side
    }
    signs.push(sign)
    if sign == 0 {
      if flat.last() is Some((start, end)) && end == lo {
        flat[flat.length() - 1] = (start, hi)
      } else {
        flat.push((lo, hi))
      }
    }
  }
  let contacts = []
  for i in 1..<(stops.length() - 1) {
    let x = stops[i]
    if signs[i - 1] == 0 || signs[i] == 0 {
      continue
    }
    let crossing = signs[i - 1] != signs[i]
    let p = s.iso(x)
    let q = t.iso(x)
    if p.poles
      .mapi((j, a) => a.point.sub(q.poles[j].point).length())
      .all(d => d <= 1.0e-12) {
      contacts.push((x, crossing))
    } else if crossing {
      return None
    }
  }
  Some({ contacts, flat, })
}

///|
// Intersect the exact parameter line with active trims on each side.
// Pull back trim events in space since the p-curves need not have the
// same speed. No boundary/surface tangency search is required.
fn SheetFace::clip_contact(
  a : SheetFace,
  b : SheetFace,
  edge : Curve,
) -> Array[Curve] raise {
  let events = []
  let left = a.domain()
  let right = b.domain()
  for face in [a, b] {
    if face.loops is [{ name: "", .. }] {
      continue
    }
    let uv = face.pull_section(edge)
    for w in face.loops {
      for c in w.edges {
        let points = []
        crossings(Rational(uv, 0, 1), Rational(c, 0, 1), p => points.push(p))
        for p in points {
          let q = face.support.at(p.x, p.y).point
          guard edge.parameter(q) is Some(t) else {
            fail("Unresolved contact station")
          }
          events.push(t)
        }
      }
    }
  }
  edge
  .pieces(events)
  .filter(e => {
    let p = e.at(0.5)
    left.interior(p) && right.interior(p)
  })
}

///|
fn SheetFace::parallel_contacts(
  a : SheetFace,
  b : SheetFace,
  field : SectionField,
  hit : SheetContacts,
) -> Array[SheetSeam]? raise {
  guard field.other is Spline(other) else { return None }
  for flip in [false, true] {
    let s = if flip { field.net.transpose() } else { field.net }
    let t = if flip { other.transpose() } else { other }
    guard gap_intervals(s, t, field.axis) is Some(result) &&
      (!result.flat.is_empty() || result.contacts.any(c => !c.1)) else {
      continue
    }
    for (lo, hi) in result.flat {
      guard a.loops is [{ name: "", .. }] && b.loops is [{ name: "", .. }] else {
        fail("Cannot bound a coincident strip across active trims")
      }
      let strip = s.trim(lo, hi, 0, 1)
      guard aligned_patch(strip, t.trim(lo, hi, 0, 1)) else {
        fail("Unverified coincident strip")
      }
      hit.patches.push(a.common_patch(b, open_sheet_face(strip, [])))
    }
    let cuts = []
    for (u, crossing) in result.contacts {
      let edge = Curve::Rational(s.iso(u), 0, 1)
      for e in a.clip_contact(b, edge) {
        let p = e.at(0.5)
        let direction = a.domain().patch
          .outward(p)
          .cross(b.domain().patch.outward(p))
        if crossing {
          guard direction.length() > 1.0e-9 else {
            fail("Unresolved stationary crossing")
          }
          cuts.push(
            a.shared_edge(
              b,
              if direction.dot(e.derivative(0.5)) > 0 {
                e
              } else {
                e.reverse()
              },
            ),
          )
        } else {
          guard direction.length() <= 1.0e-9 else {
            fail("Unresolved tangent interval")
          }
          hit.lines.push(a.shared_edge(b, e))
        }
      }
    }
    return Some(cuts)
  }
  None
}
