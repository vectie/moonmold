///|
#derive(Eq, Hash, FromJson, ToJson)
pub(all) enum Finish {
  Shell(Double)
  VariableRound(Double, Double)
}

///|
fn Body::convex_stock(b : Body) -> Unit raise {
  guard b.shells.length() == 1 && b.edges.all(e => e.curve is Line(_, _)) else {
    fail("Expected one straight-sided convex body")
  }
  for i, f in b.faces {
    let n = b.plane_normal(i)
    guard f.loops is [_] &&
      f.surface is Plane(o, _) &&
      b.vertices.all(p => p.sub(o).dot(n) <= EPS) else {
      fail("Expected convex planar stock")
    }
  }
}

///|
// Offset the retained supports simultaneously. A three-plane vertex
// moves by the reciprocal basis of its outward support normals.
fn Body::hollow(b : Body, id : String, open : Int32, d : Double) -> Part raise {
  guard d > EPS else { fail("Positive shell thickness required") }
  let normals = b.faces.mapi((i, _) => b.plane_normal(i))
  let delta = normals.mapi((i, _) => if i == open { 0.0 } else { -d })
  let links : Array[Array[Int32]] = Array::makei(b.vertices.length(), _ => [])
  for i, f in b.faces {
    for u in f.loops[0] {
      let e = b.edges[u.edge]
      links[if u.forward { e.start } else { e.end }].push(i)
    }
  }
  let t = Trims::new(b)
  for k, point in b.vertices {
    guard links[k] is [i, j, m] else { fail("Shell needs trihedral corners") }
    let a = normals[i]
    let c = normals[j]
    let e = normals[m]
    let det = a.dot(c.cross(e))
    guard det.abs() > EPS else { fail("Singular shell corner") }
    let displacement = c
      .cross(e)
      .scale(delta[i])
      .add(e.cross(a).scale(delta[j]))
      .add(a.cross(c).scale(delta[m]))
      .scale(1 / det)
    let p = point.add(displacement)
    for l, f in b.faces {
      guard f.surface is Plane(o, _) &&
        p.sub(o).dot(normals[l]) <= delta[l] + EPS else {
        fail("Shell thickness collapses a wall")
      }
    }
    t.put(k, p)
  }
  for i, f in b.faces {
    guard f.surface is Plane(o, n) else { fail("Expected planar stock") }
    t.surfaces[i] = Plane(o.add(normals[i].scale(delta[i])), n)
  }
  let inner = t.finish().patches()
  let out = b.patches()
  for i, p in inner {
    let loops = p.loops.map(w => w.rev().map(c => c.reverse()))
    if i == open {
      out[i].loops.append(loops)
    } else {
      out.push({
        ..p,
        loops,
        positive: !p.positive,
        sources: p.sources.map(k => id + "/inner/" + k),
      })
    }
  }
  { form: Boundary(checked_patches(out)), }
}

///|
fn tapered_patch(a : Curve, b : Curve) -> Surface raise {
  fn controls(c : Curve) -> Array[@nurbs.Pole] raise {
    guard c is Arc(o, x, y, t) &&
      (t - @math.PI / 2).abs() < EPS &&
      x.unit().dot(y.unit()).abs() < EPS &&
      (x.length() - y.length()).abs() < EPS else {
      fail("Variable fillet requires square end sections")
    }
    [
      { point: o.add(x), weight: 1, },
      { point: o.add(x).add(y), weight: 0.5.sqrt(), },
      { point: o.add(y), weight: 1, },
    ]
  }
  let first = controls(a)
  let last = controls(b.reverse())
  let net = first.mapi((i, p) => [p, last[i]])
  Spline(@nurbs.surface(@nurbs.bezier(2), @nurbs.bezier(1), net))
}

///|
/// Reference-driven finishes consume the sharp body each time. Endpoint
/// radii follow the oriented selected edge, never its display samples.
pub fn Part::finish(
  p : Part,
  id : String,
  key : Reference,
  op : Finish,
) -> Part raise {
  let body = p.body()
  body.convex_stock()
  let i = body.locate("part", key)
  let result : Part = match op {
    Shell(d) => {
      guard key.kind == Face else { fail("Select a shell opening") }
      body.hollow(id, i, d)
    }
    VariableRound(r, s) => {
      guard key.kind == Edge && r > EPS && s > EPS else {
        fail("Select an edge and positive radii")
      }
      let e = body.edges[i]
      guard body
        .plane_normal(e.faces[0])
        .dot(body.plane_normal(e.faces[1]))
        .abs() <
        EPS else {
        fail("Expected a right-angle edge")
      }
      // The variable strip lies within the largest constant-radius cut.
      let full = body.blend_lines([i], id, r.max(s), true)
      if r == s {
        { form: Boundary(full), }
      } else {
        { form: Boundary(body.blend_lines([i], id, r, true, ending=s)), }
      }
    }
  }
  let out = result.body()
  out.validate()
  { form: Applied(out, p, id, key, op), }
}
