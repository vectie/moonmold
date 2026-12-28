///|
// Conservative face boxes. Linear and ruled supports attain each
// coordinate extreme on the boundary. Closed meridians need a full bound.
priv struct Limits {
  low : Vec
  high : Vec
}

///|
fn Patch::limits(p : Patch) -> Limits {
  match p.surface {
    Spline(net) => spline_limits(net)
    Sphere(f, r) | Torus(f, r, _) => {
      let n = match p.surface {
        Torus(_, _, t) => r + t
        _ => r
      }
      let d = v(n, n, n)
      { low: f.origin.sub(d), high: f.origin.add(d), }
    }
    _ => {
      let lo = []
      let hi = []
      for d in [v(1, 0, 0), v(0, 1, 0), v(0, 0, 1)] {
        let mut a = 1.0e50
        let mut b = -1.0e50
        for c in p.loops[0] {
          for t in c.extrema(d) {
            let x = c.at(t).dot(d)
            a = a.min(x)
            b = b.max(x)
          }
        }
        lo.push(a)
        hi.push(b)
      }
      { low: v(lo[0], lo[1], lo[2]), high: v(hi[0], hi[1], hi[2]), }
    }
  }
}

///|
fn Limits::overlaps(a : Limits, b : Limits) -> Bool {
  a.high.x + EPS >= b.low.x &&
  a.low.x <= b.high.x + EPS &&
  a.high.y + EPS >= b.low.y &&
  a.low.y <= b.high.y + EPS &&
  a.high.z + EPS >= b.low.z &&
  a.low.z <= b.high.z + EPS
}

///|
// A ray through a seam or tangent is inconclusive. Retry in an
// independent direction instead of counting both adjacent patches.
fn occupied(domains : Array[Domain], p : Vec, span : Double) -> Bool raise {
  for d in [v(0.723, 0.458, 1), v(-1, 0.315, -0.477), v(0.183, -1, 0.626)] {
    let ray = Curve::Line(p, p.add(d.scale(span)))
    let mut odd = false
    let mut uncertain = false
    for face in domains {
      let s = face.patch.surface
      for t in ray.pierce(s) {
        let q = ray.at(t)
        if !s.on(q) {
          continue
        }
        if face.border(q) {
          uncertain = true
          break
        }
        if face.contains(q) {
          if s.normal(q).dot(d).abs() < 1.0e-8 || t * span < EPS {
            uncertain = true
            break
          }
          odd = !odd
        }
      }
      if uncertain {
        break
      }
    }
    if !uncertain {
      return odd
    }
  }
  fail("Indeterminate material at spatial trim")
}

///|
priv struct Arrangement {
  body : Body
  shared : Array[SharedPlane?]
  domains : Array[Domain]
  boxes : Array[Limits]
  cuts : Array[Array[Curve]]
  splits : Array[Vec]
}

///|
fn Arrangement::new(b : Body) -> Arrangement {
  let patches = b.patches()
  {
    body: b,
    shared: patches.map(_ => None),
    domains: patches.map(p => p.domain()),
    boxes: patches.map(p => p.limits()),
    cuts: patches.map(_ => []),
    splits: [],
  }
}

///|
fn Arrangement::add(a : Arrangement, i : Int32, c : Curve) -> Unit {
  a.cuts[i].push(c)
  for p in [c.at(0), c.at(1)] {
    if !a.splits.any(q => near(p, q)) {
      a.splits.push(p)
    }
  }
}

///|
// On a transverse section nA × nB leaves the interior of B to the left
// on A. On B its reverse leaves A to the left. A difference reverses
// the retained tool surfaces. A trace along a pre-existing seam belongs
// only to the patch on the retained side.
fn Domain::accepts(d : Domain, p : Vec, t : Vec, flip : Bool) -> Bool {
  if !d.border(p) {
    return true
  }
  let step = d.patch
    .outward(p)
    .cross(t)
    .unit()
    .scale(if flip { -16.0 * EPS } else { 16.0 * EPS })
  d.contains(d.point(d.uv(p.add(step))))
}

///|
// Supporting faces with a common outward normal enclose material on
// the same side. Their trims form a planar overlay. Intersecting the
// other face pairs supplies its crossings, including through holes.
priv struct SharedPlane {
  domain : Domain
  edges : Array[Curve]
  producers : Array[Domain]
}

///|
fn Arrangement::supports(a : Arrangement, p : Vec, n : Vec) -> Bool {
  for i, box in a.boxes {
    let size = box.high.sub(box.low)
    let high = box.low.sub(p).dot(n) +
      size.x * n.x.max(0) +
      size.y * n.y.max(0) +
      size.z * n.z.max(0)
    if high <= EPS {
      continue
    }
    let patch = a.domains[i].patch
    match patch.surface {
      Spline(s) =>
        if s.net.any(row => row.any(x => x.point.sub(p).dot(n) > EPS)) {
          return false
        }
      Plane(_, _) | Extrusion(_, _) | Cylinder(_, _) | Cone(_, _, _) =>
        for c in patch.loops[0] {
          if c.extrema(n).any(t => c.at(t).sub(p).dot(n) > EPS) {
            return false
          }
        }
      _ => return false
    }
  }
  true
}

///|
fn Arrangement::common_planes(
  a : Arrangement,
  b : Arrangement,
  op : Boolean,
) -> Array[SharedPlane] {
  let shared : Array[SharedPlane] = []
  for i, left in a.domains {
    for j, right in b.domains {
      if !a.boxes[i].overlaps(b.boxes[j]) {
        continue
      }
      if left.patch.surface is Plane(p, n) &&
        right.patch.surface is Plane(q, m) &&
        n.cross(m).length() < 1.0e-11 &&
        p.sub(q).dot(n).abs() < 1.0e-10 &&
        near(left.patch.outward(p), right.patch.outward(q)) &&
        a.supports(p, left.patch.outward(p)) &&
        b.supports(p, left.patch.outward(p)) {
        let group = if shared.search_by(g => {
            g.domain.patch.surface is Plane(o, l) &&
            n.cross(l).length() < 1.0e-11 &&
            o.sub(p).dot(n).abs() < 1.0e-10
          })
          is Some(k) {
          shared[k]
        } else {
          let g : SharedPlane = { domain: left, edges: [], producers: [], }
          shared.push(g)
          g
        }
        a.shared[i] = Some(group)
        b.shared[j] = Some(group)
        group.producers.push(left)
        if op != Cut {
          group.producers.push(right)
        }
        for patch in [left.patch, right.patch] {
          for w in patch.loops {
            for c in w {
              a.splits.push(c.at(0))
              b.splits.push(c.at(0))
            }
          }
        }
      }
    }
  }
  shared
}

///|
fn Arrangement::imprint(
  a : Arrangement,
  b : Arrangement,
  op : Boolean,
  stations : Array[Vec],
) -> Unit raise {
  for i, left in a.domains {
    for j, right in b.domains {
      if !a.boxes[i].overlaps(b.boxes[j]) ||
        a.shared[i] is Some(_) ||
        b.shared[j] is Some(_) {
        continue
      }
      let attempt = try {
        let pair = Pair::new(
          left,
          right,
          first=(a.body, i),
          second=(b.body, j),
          stations~,
        )
        Ok((pair, pair.sections(external_contacts=op != Join)))
      } catch {
        err => Err(err)
      }
      let (pair, sections) = match attempt {
        Ok(value) => value
        Err(original) => {
          let point = try {
            if left.patch.surface is Spline(_) {
              a.pinch(i, b, j, op)
            } else {
              b.pinch(j, a, i, op)
            }
          } catch {
            _ => None
          }
          if point is Some(p) {
            fail(
              "Nonmanifold vertex at saddle contact (\{p.x}, \{p.y}, \{p.z})",
            )
          }
          raise original
        }
      }
      for section in sections {
        let station = pair.station(section)
        let p = section.at(station)
        let d = left.patch.outward(p).cross(right.patch.outward(p))
        guard d.length() > 1.0e-9 else { fail("Tangent intersection branch") }
        let same = section.derivative(station).dot(d) > 0
        let c = if same == (op == Common) { section } else { section.reverse() }
        let tangent = c.derivative(
          if same == (op == Common) {
            station
          } else {
            1 - station
          },
        )
        if left.accepts(p, tangent, false) &&
          right.accepts(p, tangent.scale(-1), op == Cut) {
          a.add(i, c)
          b.add(j, c.reverse())
        }
      }
    }
  }
}

///|
fn Domain::islands(
  d : Domain,
  cuts : Array[Curve],
  positive : Bool,
  separate~ : Bool = false,
) -> Array[Patch] raise {
  let outer : Array[Patch] = []
  let areas = []
  let holes = []
  let sides = cuts.map(c => Side::{ curve: c, sources: [], })
  for ring in (if separate { contact_rings(sides) } else { rings(sides) }) {
    let w = ring.map(s => s.curve)
    let area = d.area(w) * (if positive { 1.0 } else { -1.0 })
    guard area.abs() > 1.0e-13 else { fail("Collapsed parameter loop") }
    if area > 0 {
      outer.push({ ..d.patch, positive, loops: [w], })
      areas.push(area)
    } else {
      holes.push(w)
    }
  }
  for hole in holes {
    let p = hole[0].at(0.5)
    let mut best = -1
    for j, q in outer {
      if (best < 0 || areas[j] < areas[best]) && d.encloses(q.loops[0], p) {
        best = j
      }
    }
    guard best >= 0 else { fail("Unowned parameter loop") }
    outer[best].loops.push(hole)
  }
  outer
}

///|
fn Arrangement::retain(
  a : Arrangement,
  b : Arrangement,
  span : Double,
  op : Boolean,
  right : Bool,
  posts : Array[Vec],
  origins? : Array[Int32],
) -> Array[Patch] raise {
  let inside = if right { op != Join } else { op == Common }
  let flip = right && op == Cut
  let patches = []
  for i, d in a.domains {
    let cuts = a.cuts[i]
    let edges = cuts.copy()
    for wi, w in d.patch.loops {
      for ci, c in w {
        let edge = a.body.edges[a.body.faces[i].loops[wi][ci].edge]
        let common = edge.faces.any(k => a.shared[k] is Some(_))
        for piece in split_curve_at(c, a.splits) {
          let p = piece.at(0.5)
          if common {
            // A shared ridge contributes only once to a union or
            // intersection and disappears from the difference.
            let mut keep = !inside
            for j, g in b.shared {
              guard g is Some(_) else { continue }
              let face = b.domains[j]
              guard face.patch.surface.on(p) else { continue }
              if face.border(p) {
                keep = !right && op != Cut
                break
              }
              if face.contains(p) {
                keep = inside
                break
              }
            }
            if keep {
              edges.push(if flip { piece.reverse() } else { piece })
            }
            continue
          }
          // Near a tangent point the midpoint of a short rim can
          // lie within the opposite face tolerance. Try stations
          // on either side before treating the whole rim as a seam.
          fn on_boundary(point : Vec) {
            b.domains.any(q => {
              q.patch.surface.on(point) &&
              (q.contains(point) || q.border(point))
            })
          }
          let probe = if !on_boundary(p) {
            p
          } else if piece is Trace(_) && !on_boundary(piece.at(0.75)) {
            piece.at(0.75)
          } else if piece is Trace(_) && !on_boundary(piece.at(0.25)) {
            piece.at(0.25)
          } else {
            continue
          }
          if occupied(b.domains, probe, span) == inside {
            edges.push(if flip { piece.reverse() } else { piece })
          }
        }
      }
    }
    if edges.is_empty() {
      continue
    }
    if a.shared[i] is Some(g) {
      g.edges.append(edges)
      continue
    }
    let positive = d.patch.positive != flip
    let islands = d.spatial_islands(edges, positive, posts)
    for patch in islands {
      if origins is Some(ids) {
        ids.push(i)
      }
      if islands.length() == 1 {
        patches.push(patch)
        continue
      }
      // Name a descendant by the surviving boundary producers, never
      // by the order of the loops or their tessellation.
      let names = []
      for c in patch.loops[0] {
        let mid = c.at(0.5)
        for j, adj in a.domains + b.domains {
          if i != j &&
            adj.patch.surface.on(mid) &&
            (adj.contains(mid) || adj.border(mid)) {
            names.append(adj.patch.sources)
          }
        }
      }
      let label = unique(names).join("+")
      patches.push({
        ..patch,
        sources: patch.sources.map(s => s + "#" + label),
      })
    }
  }
  patches
}

///|
fn Domain::spatial_islands(
  d : Domain,
  edges : Array[Curve],
  positive : Bool,
  posts : Array[Vec],
) -> Array[Patch] raise {
  for j, c in edges {
    if c is Trace(_) || d.patch.surface is Spline(_) {
      for k in 0..<j {
        if near(c.at(0), edges[k].at(0)) {
          let t = c.derivative(0)
          let roof = match d.patch.surface {
            Spline(s) =>
              // A separable, monotone grid has a straight XY
              // projection for each isocurve, including across knots.
              try {
                graph_grid(s)
                Some(s)
              } catch {
                _ => None
              }
            _ => None
          }
          if roof is None && d.patch.surface is Spline(net) {
            let islands = d.islands(edges, positive, separate=true)
            for island in islands {
              for i, wire in island.loops {
                for e in wire {
                  let p = e.at(0)
                  if island.loops[:i].any(w => w.any(q => near(q.at(0), p))) {
                    let (n, line) = rim_section(net, p, e.derivative(0))
                    return d.divide_rim(edges, positive, p, n, line, posts)
                  }
                }
              }
            }
            return islands
          }
          return d.rim_islands(
            edges,
            positive,
            c.at(0),
            t.x.abs() > t.y.abs(),
            posts,
            roof?,
          )
        }
      }
    }
  }
  d.islands(edges, positive)
}

///|
// Two independently fitted endpoints can differ by less than EPS
// while their first chords still cross at a cusp. Use the original
// three-surface station on every incident trace, preserving tangents.
fn Curve::at_stations(c : Curve, stations : Array[Vec]) -> Curve {
  guard c is Trace(ps) else { return c }
  let n = ps.length() - 1
  let start = stations.search_by(p => near(p, ps[0]))
  let end = stations.search_by(p => near(p, ps[n]))
  if start is None && end is None {
    return c
  }
  let points = ps.copy()
  for (i, j, index) in [(0, 1, start), (n, n - 1, end)] {
    if index is Some(k) {
      points[i] = stations[k]
      points[j] = ps[j].add(points[i].sub(ps[i]))
    }
  }
  Trace(points)
}

///|
fn spatial_boolean(left : Body, right : Body, op : Boolean) -> Part raise {
  let a = Arrangement::new(left)
  let b = Arrangement::new(right)
  let (p, q) = left.bounds()
  let (r, s) = right.bounds()
  let span = 1.0 + p.sub(q).length() + r.sub(s).length() + p.sub(r).length()
  let shared = a.common_planes(b, op)
  let stations = []
  a.imprint(b, op, stations)
  let posts = []
  let result = a.retain(b, span, op, false, posts) +
    b.retain(a, span, op, true, posts)
  for g in shared {
    let islands = g.domain.islands(g.edges, g.domain.patch.positive)
    for p in islands {
      let owners = []
      let region = p.domain()
      fn crosses_or_contains(a : Domain, b : Domain) -> Bool {
        a.patch.loops[0].any(c => {
          let q = c.at(0.5)
          b.contains(q) || b.border(q)
        })
      }
      for d in g.producers {
        if islands.length() == 1 ||
          crosses_or_contains(region, d) ||
          crosses_or_contains(d, region) {
          owners.append(d.patch.sources)
        }
      }
      guard !owners.is_empty() else { fail("Missing owner for shared plane") }
      result.push({ ..p, sources: unique(owners), })
    }
  }
  align_sections(result, posts, stations)
  { form: Boundary(stitch(result)), }
}

///|
fn align_sections(
  result : Array[Patch],
  posts : Array[Vec],
  stations : Array[Vec],
) -> Unit {
  if !posts.is_empty() {
    for patch in result {
      for i, wire in patch.loops {
        let parts = []
        for c in wire {
          parts.append(split_curve_at(c, posts))
        }
        patch.loops[i] = parts
      }
    }
  }
  if !stations.is_empty() {
    for patch in result {
      for i, wire in patch.loops {
        patch.loops[i] = wire.map(c => c.at_stations(stations))
      }
    }
  }
}
