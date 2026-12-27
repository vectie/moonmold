///|
// A regular intersection can graze a trim even though the surface
// normals differ. The inward derivative and edge curvature say which
// side of the trim contains the two incident branches.
priv struct RimContact {
  point : Vec
  along_x : Bool
  parameter : Double
  interior : Bool
}

///|
fn SectionField::rim_contact(g : SectionField) -> RimContact? raise {
  guard g.common && g.numerator() is Some(s) else { return None }
  for along_x in [false, true] {
    let net = if along_x { s.transpose() } else { s }
    for end in [0.0, 1] {
      let edge = net.iso(end)
      for (lo, hi, span) in edge.spans(0, 1) {
        let h = homogeneous_span(span).dot(v(0, 0, 1))
        let derivative = Poly(
          Array::makei(h.0.length() - 1, k => (k + 1).to_double() * h.0[k + 1]),
        )
        for root in derivative.roots() {
          let t = lo + (hi - lo) * root
          if t < 1.0e-10 || t > 1 - 1.0e-10 {
            continue
          }
          let jet = edge.at(t)
          if jet.point.z.abs() > 1.0e-12 {
            continue
          }
          let inward = net.at(end, t).du.z * (1 - 2 * end)
          if inward.abs() < 1.0e-10 {
            continue
          }
          let uv = if along_x { v(t, end, 0) } else { v(end, t, 0) }
          guard g.value(uv).0.abs() <= 1.0e-14 &&
            jet.tangent.z.abs() < 1.0e-10 &&
            jet.acceleration.z.abs() > 1.0e-10 else {
            fail("Unresolved contact with graph trim")
          }
          return Some({
            point: g.net.at(uv.x, uv.y).point,
            along_x,
            parameter: t,
            interior: inward * jet.acceleration.z < 0,
          })
        }
      }
    }
  }
  None
}

///|
// Cut at the stationary coordinate so that both cells see a corner,
// even for a non-dyadic parameter. Both charts share this coordinate.
fn SectionField::window_sections(
  g : SectionField,
  touches : Array[SheetTouch],
  contacts : Array[RimContact],
) -> Array[Curve] raise {
  guard g.other is Spline(other) && g.rim_contact() is Some(hit) else {
    return g.traces(touches~, rim=true)
  }
  guard !contacts.any(h => near(h.point, hit.point)) else {
    fail("Unresolved neighbouring graph trims")
  }
  contacts.push(hit)
  fn halves(s : @nurbs.Surface) -> (@nurbs.Surface, @nurbs.Surface) raise {
    if hit.along_x {
      s.split(hit.parameter)
    } else {
      let (a, b) = s.transpose().split(hit.parameter)
      (a.transpose(), b.transpose())
    }
  }
  let (a, b) = halves(g.net)
  let (c, d) = halves(other)
  let sections = []
  for (x, y) in [(a, c), (b, d)] {
    let child = { ..g, net: x, other: Spline(y), }
    sections.append(child.window_sections(touches, contacts))
  }
  sections
}

///|
// At a kissing trim a face can consist of two separate islands, or
// of a ring with a hole touching its outer wire. Start both walks at
// the known contact to avoid an arbitrary continuation there.
fn Domain::trimmed_caps(
  domain : Domain,
  net : @nurbs.Surface,
  cuts : Array[Curve],
  positive : Bool,
  contacts : Array[RimContact],
  posts : Array[Vec],
) -> Array[Patch] raise {
  for hit in contacts {
    if !hit.interior {
      continue
    }
    let starts = cuts.filter(c => near(c.at(0), hit.point))
    if starts.length() < 2 {
      continue
    }
    return domain.rim_islands(
      cuts,
      positive,
      hit.point,
      hit.along_x,
      posts,
      roof=net,
    )
  }
  domain.islands(cuts, positive)
}

///|
fn Domain::rim_islands(
  domain : Domain,
  cuts : Array[Curve],
  positive : Bool,
  point : Vec,
  along_x : Bool,
  posts : Array[Vec],
  roof? : @nurbs.Surface,
) -> Array[Patch] raise {
  let starts = cuts.filter(c => near(c.at(0), point))
  guard starts.length() == 2 else { fail("Branched surface rim") }
  let ordered = cuts.filter(c => !near(c.at(0), point)) + starts
  let islands = domain.islands(ordered, positive)
  if islands.all(p => {
      p.loops.filter(w => w.any(c => near(c.at(0), point))).length() < 2
    }) {
    return islands
  }
  guard roof is Some(net) else { fail("Touching interior trim loops") }
  // Separate the two sides of the hole along an exact isocurve.
  // Each half supplies the endpoints of its missing edge intervals.
  let axis = if along_x { v(1, 0, 0) } else { v(0, 1, 0) }
  let plane = Surface::Plane(point, axis)
  let (u, t) = pullback(net, point)
  let line = spline_edge(
    if along_x {
      net.iso(u)
    } else {
      net.transpose().iso(t)
    },
  )
  let sides = [[], []]
  for c in cuts {
    for piece in c.pieces(c.pierce(plane)) {
      let dist = piece.at(0.5).sub(point).dot(axis)
      guard dist.abs() > EPS else { fail("Ambiguous split at a tangent trim") }
      sides[if dist < 0 { 0 } else { 1 }].push(piece)
    }
  }
  let result = []
  for side in sides {
    let gaps : Array[(Double, Bool)] = []
    for c in side {
      for start in [true, false] {
        let p = c.at(if start { 0 } else { 1 })
        if side.any(q => near(q.at(if start { 1 } else { 0 }), p)) {
          continue
        }
        guard line.parameter(p) is Some(k) else {
          fail("Missing tangent split station")
        }
        gaps.push((k, start))
        posts.push(p)
      }
    }
    gaps.sort_by((a, b) => a.0.compare(b.0))
    guard gaps.length() % 2 == 0 else { fail("Odd tangent split parity") }
    for j in 0..<(gaps.length() / 2) {
      let (a, x) = gaps[2 * j]
      let (b, y) = gaps[2 * j + 1]
      guard x != y else { fail("Invalid tangent split orientation") }
      side.push(if x { line.trim(b, a) } else { line.trim(a, b) })
    }
    result.append(domain.islands(side, positive))
  }
  result
}
