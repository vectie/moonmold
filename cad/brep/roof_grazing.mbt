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
  let islands = domain.islands(cuts, positive, separate=true)
  // Two holes touching at the saddle leave two material sectors in
  // this face. Split through the holes so each sector has its own wire.
  for patch in islands {
    for i in 2..<patch.loops.length() {
      let wire = patch.loops[i]
      for index, edge in wire {
        let p = edge.at(0)
        for j in 1..<i {
          if patch.loops[j].any(e => near(p, e.at(0))) {
            let prev = wire[(index + wire.length() - 1) % wire.length()]
            let d = edge.derivative(0).unit().sub(prev.derivative(1).unit())
            return domain.divide_roof(
              cuts,
              positive,
              p,
              d.x.abs() < d.y.abs(),
              posts,
              net,
            )
          }
        }
      }
    }
  }
  islands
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
  domain.divide_roof(cuts, positive, point, along_x, posts, net)
}

///|
fn Domain::divide_roof(
  domain : Domain,
  cuts : Array[Curve],
  positive : Bool,
  point : Vec,
  along_x : Bool,
  posts : Array[Vec],
  net : @nurbs.Surface,
) -> Array[Patch] raise {
  // Separate the two sides of the hole along an exact isocurve.
  // Each half supplies the endpoints of its missing edge intervals.
  let axis = if along_x { v(1, 0, 0) } else { v(0, 1, 0) }
  let (u, t) = pullback(net, point)
  let line = spline_edge(
    if along_x {
      net.iso(u)
    } else {
      net.transpose().iso(t)
    },
  )
  domain.divide_rim(cuts, positive, point, axis, line, posts)
}

///|
// Remove an articulation point before walking a touching boundary.
// A component must return to just one of its outgoing edges. Two
// components can be separate islands even when they share a vertex.
fn contact_rings(sides : Array[Side]) -> Array[Array[Side]] raise {
  let starts = sides.map(s => s.curve.at(0))
  let ends = sides.map(s => s.curve.at(1))
  for j, p in starts {
    if !starts[:j].any(q => near(p, q)) {
      continue
    }
    let ids = Array::makei(sides.length(), i => i)
    let groups = connected(ids, i => {
      ids.filter(k => {
        (!near(starts[i], p) && near(starts[i], ends[k])) ||
        (!near(ends[i], p) && near(ends[i], starts[k]))
      })
    })
    let result = []
    for group in groups {
      guard group.filter(i => near(p, starts[i])).length() <= 1 else {
        fail("Ambiguous touching trims")
      }
      result.append(contact_rings(group.map(i => sides[i])))
    }
    return result
  }
  rings(sides)
}

///|
// Find a transverse isocurve in the authored chart. Accept its
// plane as a divider only when every other row lies strictly on
// the assigned side. A fold elsewhere in space is immaterial.
fn rim_section(net : @nurbs.Surface, p : Vec, t : Vec) -> (Vec, Curve) raise {
  let (u, v) = pullback(net, p)
  let f = net.at(u, v)
  let delta = chart_delta(f, t)
  let choices = [(net, u), (net.transpose(), v)]
  for
    (s, k) in (if delta.x.abs() < delta.y.abs() {
      choices.rev()
    } else {
      choices
    }) {
    if k <= 1.0e-10 || k >= 1 - 1.0e-10 {
      continue
    }
    let iso = s.iso(k)
    let chord = iso.poles.last().unwrap().point.sub(iso.poles[0].point)
    let mut n = chord.cross(f.normal())
    for q in iso.poles {
      let a = chord.cross(q.point.sub(p))
      if a.length() > 1.0e-10 * chord.length() {
        n = a
        break
      }
    }
    if n.length() < 1.0e-14 {
      continue
    }
    n = n.unit()
    if n.dot(t).abs() < 1.0e-8 * t.length() ||
      !iso.poles.all(q => q.point.sub(p).dot(n).abs() < 1.0e-10) {
      continue
    }
    let (l, r) = s.split(k)
    if l.net[0][0].point.sub(p).dot(n) > 0 {
      n = n.scale(-1)
    }
    if l.net[:l.net.length() - 1].all(row => {
        row.all(q => q.point.sub(p).dot(n) < 0)
      }) &&
      r.net[1:].all(row => row.all(q => q.point.sub(p).dot(n) > 0)) {
      return (n, spline_edge(iso))
    }
  }
  fail("No separating isocurve at tangent trim")
}

///|
fn Domain::divide_rim(
  domain : Domain,
  cuts : Array[Curve],
  positive : Bool,
  point : Vec,
  axis : Vec,
  line : Curve,
  posts : Array[Vec],
) -> Array[Patch] raise {
  let plane = Surface::Plane(point, axis)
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
    guard side.filter(c => near(c.at(0), point)).length() <= 1 else {
      fail("Unseparated tangent trim")
    }
    result.append(domain.spatial_islands(side, positive, posts))
  }
  result
}
