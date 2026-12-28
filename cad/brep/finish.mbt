///|
#derive(Eq, Hash, FromJson, ToJson)
pub(all) enum Finish {
  Shell(Double)
  ThroughShell(Reference, Double, Double)
  Openings(Array[Reference], Double)
  VariableRound(Double, Double)
  RadiusLaw(Array[(Double, Double)])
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
  guard d.is_finite() && d.abs() > EPS else {
    fail("Nonzero shell thickness required")
  }
  if b.faces.any(f => f.surface is Spline(_)) || d < 0 {
    let inner = b.offset_cell(open, d)
    let original = b.patches()
    let rim = original.remove(open)
    original.insert(0, rim)
    let shifted = inner.mapi((i, p) => {
      if i == 0 {
        p
      } else {
        {
          ..p,
          sources: p.sources.map(k => {
            id + (if d < 0 { "/outer/" } else { "/inner/" }) + k
          }),
        }
      }
    })
    let (out, inside) = if d > 0 {
      (original, shifted)
    } else {
      (shifted, original)
    }
    for i, p in inside {
      let loops = p.loops.map(w => w.rev().map(c => c.reverse()))
      if i == 0 {
        out[0].loops.append(loops)
      } else {
        out.push({ ..p, loops, positive: !p.positive, })
      }
    }
    let result = stitch(out)
    return { form: Boundary(result), }
  }
  b.convex_stock()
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
/// Reference-driven finishes consume the sharp body each time. Endpoint
/// radii follow the oriented selected edge, never its display samples.
pub fn Part::finish(
  p : Part,
  id : String,
  key : Reference,
  op : Finish,
) -> Part raise {
  let body = p.body()
  let (i, anchor) = try {
    let i = body.locate("part", key)
    (i, key.witness.map(w => w.point))
  } catch {
    err => {
      guard op is (VariableRound(_, _) | RadiusLaw(_)) &&
        key.occurrence == "part" else {
        raise err
      }
      let (i, point) = body.rolling_station(key)
      (i, Some(point))
    }
  }
  let result : Part = match op {
    Openings(others, d) => {
      guard key.kind == Face && others.all(q => q.kind == Face) else {
        fail("Select shell openings")
      }
      let ends = [i] + others.map(q => body.locate("part", q))
      body.planar_shell(id, ends, d)
    }
    ThroughShell(second, d, tol) => {
      guard key.kind == Face && second.kind == Face else {
        fail("Select two end faces")
      }
      let last = body.locate("part", second)
      if body.faces.filter(f => f.surface is Spline(_)).length() <= 1 &&
        body.faces.all(f => f.surface is (Plane(_, _) | Spline(_))) {
        body.planar_shell(id, [i, last], d)
      } else if body.straight_supports() is Some(planar) {
        planar.planar_shell(id, [i, last], d)
      } else {
        body.sleeve(id, i, last, d, tol)
      }
    }
    Shell(d) => {
      guard key.kind == Face else { fail("Select a shell opening") }
      body.hollow(id, i, d)
    }
    VariableRound(_, _) | RadiusLaw(_) => {
      guard key.kind == Edge else { fail("Select an edge and positive radii") }
      let edge = body.edges[i]
      if edge.faces.all(j => body.faces[j].surface is Spline(_)) {
        let point = match anchor {
          Some(q) => q
          None => edge.curve.at(0.5)
        }
        { form: Boundary(body.profiled_rim(i, id, op, point)), }
      } else {
        { form: Boundary(p.round_chain([{ name: id + "/edge/0", key, op, }])), }
      }
    }
  }
  let out = result.body()
  out.validate()
  { form: Applied(out, p, id, key, op), }
}
