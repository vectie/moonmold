///|
/// Orientation is recovered from the two half-edges each time the
/// feature rebuilds. Nothing depends on the STEP edge numbering.
#derive(ToJson)
pub struct Seam {
  follower : @nurbs.Side
  reference : @nurbs.Side
  reversed : Bool
  residual : @nurbs.Continuity
}

///|
priv struct TensorFace {
  net : @nurbs.Surface
  side : @nurbs.Side
  // Natural wire index and orientation for each topological use.
  indices : Array[(Int32, Bool)]
}

///|
fn Body::tensor_face(b : Body, index : Int32, seam : Int32) -> TensorFace raise {
  let f = b.faces[index]
  guard f.surface is Spline(s) && f.loops is [ring] && ring.length() == 4 else {
    fail("Choose a four-sided spline face without holes")
  }
  let patch = b.patch(f)
  let net = try {
    check_spline_wire(s, patch)
    s
  } catch {
    _ => {
      let corners = patch.loops[0].map(c => pullback(s, c.at(0)))
      let mut a = 1.0
      let mut x = 1.0
      let mut d = 0.0
      let mut y = 0.0
      for (u, w) in corners {
        a = a.min(u)
        d = d.max(u)
        x = x.min(w)
        y = y.max(w)
      }
      let crop = s.trim(a, d, x, y)
      check_spline_wire(crop, patch)
      crop
    }
  }
  let wire = spline_wire(net)
  let indices = []
  let sides : Array[@nurbs.Side] = [V0, U1, V1, U0]
  let mut side = None
  for u in ring {
    let c = b.trim(u)
    let t = if f.positive { c } else { c.reverse() }
    guard wire.search_by(c => c.same(t)) is Some(k) else {
      fail("Expected an isoparametric trim")
    }
    indices.push((k, f.positive))
    if u.edge == seam {
      side = Some(sides[k])
    }
  }
  guard side is Some(edge) else { fail("Seam is not on this face") }
  { net, side: edge, indices, }
}

///|
fn Body::shared_boundary(
  b : Body,
  i : Int32,
  j : Int32,
) -> (TensorFace, TensorFace, Bool) raise {
  let common = []
  for ring in b.faces[i].loops {
    for u in ring {
      if b.edges[u.edge].faces.contains(j) {
        common.push(u.edge)
      }
    }
  }
  guard common is [edge] else { fail("Select two faces sharing a single edge") }
  let a = b.tensor_face(i, edge)
  let r = b.tensor_face(j, edge)
  let x = a.net.oriented(a.side, true, false)
  let y = r.net.oriented(r.side, false, false)
  let flip = near(x.at(0, 0).point, y.at(1, 1).point)
  let aligned = if flip { r.net.oriented(r.side, false, true) } else { y }
  guard same_rail(x.iso(0), aligned.iso(1)) else {
    fail("The shared edge needs matching boundary parameters")
  }
  (a, r, flip)
}

///|
/// Inspect the actual shared seam before or after a direct edit.
/// ```mbt check
/// test {
///   let f : (@brep.Body, @brep.Reference, @brep.Reference) -> @brep.Seam raise = @brep.Body::seam_report
///   ignore(f)
/// }
/// ```
pub fn Body::seam_report(
  b : Body,
  key : Reference,
  target : Reference,
) -> Seam raise {
  guard key.kind is Face else { fail("Select a spline face") }
  let (a, r, flip) = b.shared_boundary(
    b.locate(key.occurrence, key),
    b.target(key, target),
  )
  {
    follower: a.side,
    reference: r.side,
    reversed: flip,
    residual: a.net.continuity(a.side, r.net, r.side, flip),
  }
}

///|
// Bound all derivative directions, including multi-span rational charts.
// A B-spline derivative is a positive combination of adjacent row
// differences after homogeneous subdivision in the transverse variable.
fn chart_directions(s : @nurbs.Surface) -> Directions raise {
  if s.net[0].length() == s.v.degree + 1 {
    return directions(s.net)
  }
  let rows = s.net.map(row => @nurbs.curve(s.v, row).spans(0, 1))
  let rays = []
  let mut mean = v(0, 0, 0)
  for k in 0..<rows[0].length() {
    let dir = directions(rows.map(row => row[k].2))
    rays.append(dir.rays)
    mean = mean.add(dir.mean)
  }
  { rays, mean: mean.scale(1 / rows[0].length().to_double()), span: 0, }
}

///|
fn check_seam_pair(
  net : @nurbs.Surface,
  pair : (TensorFace, TensorFace, Bool),
) -> Unit raise {
  let (a, r, flip) = pair
  let x = net.oriented(a.side, true, false)
  let y = r.net.oriented(r.side, false, flip)
  guard same_rail(x.iso(0), y.iso(1)) else {
    fail("Matching would detach a neighbouring spline face")
  }
  guard common_projection(
    chart_directions(x),
    chart_directions(x.transpose()),
    chart_directions(y),
    chart_directions(y.transpose()),
  ) else {
    fail("Seam may fold. Reduce the tangent scale")
  }
}

///|
fn Body::match_face(
  b : Body,
  i : Int32,
  j : Int32,
  order : Int32,
  ratio : Double,
  opposite? : (Int32, Int32, Double),
) -> Body raise {
  let pair = b.shared_boundary(i, j)
  let (a, r, flip) = pair
  let net = if opposite is Some((h, k, t)) {
    let (f, q, rev) = b.shared_boundary(i, h)
    guard (a.side, f.side) is ((U0, U1) | (U1, U0) | (V0, V1) | (V1, V0)) else {
      fail("Select two opposite edges of the same face")
    }
    r.net
    .bridge({ side: r.side, reversed: flip, order, scale: ratio, }, q.net, {
      side: q.side,
      reversed: rev,
      order: k,
      scale: t,
    })
    .from_start(a.side)
  } else {
    a.net.match_boundary(a.side, r.net, r.side, flip, order, ratio)
  }
  check_seam_pair(net, pair)
  let patches = b.patches()
  let wire = spline_wire(net)
  let sides : Array[@nurbs.Side] = [V0, U1, V1, U0]
  let ring = b.faces[i].loops[0]
  patches[i] = { ..patches[i], surface: Spline(net), }
  // Change both uses of a reshaped side. Keep the seam, far edge,
  // orientation, vertex locations and face sources intact.
  for k, u in ring {
    let (index, forward) = a.indices[k]
    let c = if forward { wire[index] } else { wire[index].reverse() }
    let prior = b.trim(u)
    guard near(c.at(0), prior.at(0)) && near(c.at(1), prior.at(1)) else {
      fail("Matching moved a corner")
    }
    let other = b.edges[u.edge].faces
    let h = if other[0] == i { other[1] } else { other[0] }
    if h == j ||
      b.faces[h].surface is Spline(_) ||
      sides[(index + 2) % 4] == a.side {
      continue
    }
    let support = b.faces[h].surface
    let side = net.oriented(sides[index], true, false)
    guard support is Plane(_, _) && side.net[0].all(p => support.on(p.point)) else {
      fail("The new side must stay on its supporting plane")
    }
    patches[i].loops[0][k] = c
    for l, loop_ in b.faces[h].loops {
      for m, v in loop_ {
        if v.edge == u.edge {
          patches[h].loops[l][m] = c.reverse()
        }
      }
    }
  }
  for h, f in b.faces {
    if h == i || h == j {
      continue
    }
    if f.surface is Spline(other) {
      if ring.any(u => b.edges[u.edge].faces.contains(h)) {
        check_seam_pair(net, b.shared_boundary(i, h))
      } else if spline_limits(net).overlaps(spline_limits(other)) &&
        !hulls_apart(
          net.net.flatten().map(p => p.point),
          other.net.flatten().map(p => p.point),
          [],
        ) {
        fail("Check clearance to the other curved faces")
      }
      continue
    }
    guard f.surface is Plane(o, n) else {
      fail("Check clearance to the other curved faces")
    }
    let normal = if f.positive { n } else { n.scale(-1) }
    guard net.net.all(row => row.all(p => p.point.sub(o).dot(normal) <= EPS)) &&
      net.at(0.5, 0.5).point.sub(o).dot(normal) < -EPS else {
      fail("Matching would reach another wall. Reduce the tangent scale")
    }
  }
  check_spline_wire(net, patches[i])
  stitch(patches)
}
