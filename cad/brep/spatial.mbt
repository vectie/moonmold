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
  domains : Array[Domain]
  boxes : Array[Limits]
  cuts : Array[Array[Curve]]
  splits : Array[Vec]
}

///|
fn Arrangement::new(b : Body) -> Arrangement raise {
  let patches = b.patches()
  guard !patches.any(p => p.surface is Extrusion(_, _)) else {
    fail("Unsupported spline wall intersection")
  }
  {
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
fn Arrangement::imprint(
  a : Arrangement,
  b : Arrangement,
  op : Boolean,
) -> Unit raise {
  for i, left in a.domains {
    for j, right in b.domains {
      if !a.boxes[i].overlaps(b.boxes[j]) {
        continue
      }
      let pair = Pair::new(left, right)
      for section in pair.sections() {
        let p = section.at(0.5)
        let d = left.patch.outward(p).cross(right.patch.outward(p))
        guard d.length() > 1.0e-9 else { fail("Tangent intersection branch") }
        let same = section.derivative(0.5).dot(d) > 0
        let c = if same == (op == Common) { section } else { section.reverse() }
        let tangent = c.derivative(0.5)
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
) -> Array[Patch] raise {
  let outer : Array[Patch] = []
  let areas = []
  let holes = []
  for ring in rings(cuts.map(c => { curve: c, sources: [], })) {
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
  inside : Bool,
  flip : Bool,
) -> Array[Patch] raise {
  let patches = []
  for i, d in a.domains {
    let cuts = a.cuts[i]
    let edges = cuts.copy()
    for w in d.patch.loops {
      for c in w {
        let params = []
        for p in a.splits {
          if c.parameter(p) is Some(t) {
            params.push(t)
          }
        }
        for piece in c.pieces(params) {
          let p = piece.at(0.5)
          // The section itself carries surviving coincident seam uses.
          if b.domains.any(q => {
              q.patch.surface.on(p) && (q.contains(p) || q.border(p))
            }) {
            continue
          }
          if occupied(b.domains, p, span) == inside {
            edges.push(if flip { piece.reverse() } else { piece })
          }
        }
      }
    }
    if edges.is_empty() {
      continue
    }
    let positive = d.patch.positive != flip
    let islands = d.islands(edges, positive)
    for patch in islands {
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
fn spatial_boolean(left : Body, right : Body, op : Boolean) -> Part raise {
  let a = Arrangement::new(left)
  let b = Arrangement::new(right)
  let (p, q) = left.bounds()
  let (r, s) = right.bounds()
  let span = 1.0 + p.sub(q).length() + r.sub(s).length() + p.sub(r).length()
  a.imprint(b, op)
  let result = a.retain(b, span, op == Common, false) +
    b.retain(a, span, op != Join, op == Cut)
  { form: Boundary(stitch(result)), }
}
