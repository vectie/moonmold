///|
// A file may encode a join as an interior knot instead of a face edge.
// Indices on this temporary subdivision never enter the recovery map.
priv struct SheetSubdivision {
  body : Body
  active : Array[Int32]
  owners : Array[Int32]
}

///|
// Only a new vertex on a shared edge has to reach the next face.
// Keep all existing edge uses and re-stitch the temporary solid so
// a missing piece, reversed edge or open seam rejects the proposal.
fn subdivide_knots(body : Body, ids : Array[Int32]) -> SheetSubdivision raise {
  let changes : Map[Int32, Array[Patch]] = Map([])
  let events : Map[Int32, Array[Vec]] = Map([])
  for i in ids {
    let f = body.faces[i]
    guard f.surface is Spline(support) &&
      (
        support.net.length() > support.u.degree + 1 ||
        support.net[0].length() > support.v.degree + 1
      ) else {
      continue
    }
    let s = if f.positive { support } else { support.transpose() }
    guard partition_regular(s, s.at(0.5, 0.5).normal()) else {
      fail("Ambiguous spline subdivision")
    }
    let patch = { ..body.patch(f), surface: Spline(s), positive: true, }
    changes[i] = knot_cells(s, patch, (w, c, p) => {
      let e = body.edges[f.loops[w][c].edge]
      for other in e.faces {
        if other != i {
          match events.get(other) {
            Some(ps) => ps.push(p)
            None => events[other] = [p]
          }
        }
      }
    })
  }
  if changes.is_empty() {
    return {
      body,
      active: ids,
      owners: Array::makei(body.faces.length(), i => i),
    }
  }
  let patches = []
  let active = []
  let owners = []
  for i, f in body.faces {
    let parts = match changes.get(i) {
      Some(xs) => xs
      None => [body.patch(f)]
    }
    for part in parts {
      if ids.contains(i) {
        active.push(patches.length())
      }
      owners.push(i)
      if events.get(i) is Some(points) {
        let loops = part.loops.map(w => {
          let result = []
          for c in w {
            result.append(split_curve_at(c, points))
          }
          result
        })
        patches.push({ ..part, loops, })
      } else {
        patches.push(part)
      }
    }
  }
  { body: stitch(patches), active, owners, }
}

///|
// Different partitions can give different conservative boxes. Only
// an actual point of the trimmed body outside the opposite enclosure
// disproves correspondence. A point inside it proves nothing.
fn trim_outside_body(a : Body, b : Body) -> Bool {
  let (lo, hi) = b.bounds()
  fn outside(p : Vec) {
    // Allow incidence and correspondence error on both bodies.
    let margin = 4.0 * EPS
    p.x < lo.x - margin ||
    p.y < lo.y - margin ||
    p.z < lo.z - margin ||
    p.x > hi.x + margin ||
    p.y > hi.y + margin ||
    p.z > hi.z + margin
  }
  a.vertices.any(outside) || a.edges.any(e => outside(e.curve.at(0.5)))
}

///|
// Use the normal grid and curved-partition checks unchanged. Try a
// knot refinement only on failure and collapse duplicate owners only
// after every temporary cell has a verified partner.
fn recover_sheet_grid(
  before : Body,
  after : Body,
  left : Array[Int32],
  right : Array[Int32],
) -> Array[(Int32, Int32)] raise {
  let direct = Some(sheet_grid(before, after, left, right)) catch { _ => None }
  if direct is Some(pairs) {
    return pairs
  }
  guard !trim_outside_body(before, after) && !trim_outside_body(after, before) else {
    fail("Trim outside the other sheet")
  }
  let a = subdivide_knots(before, left)
  let b = subdivide_knots(after, right)
  guard a.active.length() > left.length() || b.active.length() > right.length() else {
    fail("No internal spline joins")
  }
  let pairs = []
  for (i, j) in sheet_grid(a.body, b.body, a.active, b.active) {
    let owner = (a.owners[i], b.owners[j])
    if !pairs.contains(owner) {
      pairs.push(owner)
    }
  }
  pairs
}

///|
// Split the actual directed wires, preserving their spatial curves.
// A p-curve locates crossings but can have a different speed, so
// convert every station back onto the original bounded edge.
fn knot_cells(
  s : @nurbs.Surface,
  patch : Patch,
  split : (Int32, Int32, Vec) -> Unit,
) -> Array[Patch] raise {
  let domain = patch.domain()
  let us = s.u.breaks()
  let vs = s.v.breaks()
  let cuts : Array[Array[Array[Curve]]] = Array::makei(us.length() - 1, _ => {
    Array::makei(vs.length() - 1, _ => [])
  })
  let vertices = []
  // A trim can run along the knot itself. In the outward chart
  // the retained material is to the left of the directed tangent.
  fn span(knots : Array[Double], x : Double, inward : Double) {
    for i in 1..<(knots.length() - 1) {
      if (x - knots[i]).abs() < 1.0e-12 {
        return if inward > 0 { i } else { i - 1 }
      }
      if x < knots[i] {
        return i - 1
      }
    }
    knots.length() - 2
  }
  for wi, w in patch.loops {
    for ci, c in w {
      guard c.sheet_pcurve(s) is Some(path) else { fail("Missing knot trim") }
      let uv = Curve::Rational(path, 0, 1)
      let stops = trim_stations(uv, v(1, 0, 0), us) +
        trim_stations(uv, v(0, 1, 0), vs)
      let ts = stops.map(t => {
        let q = uv.at(t)
        let p = s.at(q.x, q.y).point
        guard c.parameter(p) is Some(u) else {
          fail("Unresolved knot crossing")
        }
        if !near(p, c.at(0)) && !near(p, c.at(1)) {
          split(wi, ci, p)
        }
        u
      })
      for part in c.pieces(ts) {
        vertices.push(part.at(0))
        let q = domain.uv(part.at(0.5))
        let tangent = chart_delta(s.at(q.x, q.y), part.derivative(0.5))
        let i = span(us, q.x, -tangent.y)
        let j = span(vs, q.y, tangent.x)
        cuts[i][j].push(part)
      }
    }
  }
  // Add both uses of each interior interval. A hole removes
  // intervals from the knot just as it does from a real face seam.
  for vertical in [true, false] {
    let (net, xs, ys) = if vertical {
      (s, us, vs)
    } else {
      (s.transpose(), vs, us)
    }
    for i in 1..<(xs.length() - 1) {
      let path = net.iso(xs[i])
      for j in 1..<ys.length() {
        let seam = spline_edge(subcurve_uv(path, ys[j - 1], ys[j]))
        for c in split_curve_at(seam, vertices) {
          let p = c.at(0.5)
          if domain.border(p) || !domain.contains(p) {
            continue
          }
          if vertical {
            cuts[i - 1][j - 1].push(c)
            cuts[i][j - 1].push(c.reverse())
          } else {
            cuts[j - 1][i - 1].push(c.reverse())
            cuts[j - 1][i].push(c)
          }
        }
      }
    }
  }
  let result = []
  for i, row in cuts {
    for j, edges in row {
      if edges.is_empty() {
        continue
      }
      let cell = s.trim(us[i], us[i + 1], vs[j], vs[j + 1])
      for face in domain.islands(edges, true) {
        result.push({ ..face, surface: Spline(cell), })
      }
    }
  }
  guard !result.is_empty() else { fail("Empty knot partition") }
  result
}
