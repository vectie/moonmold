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
fn tapered_patch(
  a : Curve,
  b : Curve,
  path : Curve,
  law : @nurbs.Curve?,
) -> Surface raise {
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
  if law is Some(profile) {
    let o = path.at(0)
    let r = profile.at(0).point.y
    let rows = first.map(p => {
      profile.poles.map(q => {
        let point = path.at(q.point.x).add(p.point.sub(o).scale(q.point.y / r))
        { ..p, point, }
      })
    })
    return Spline(@nurbs.surface(@nurbs.bezier(2), profile.basis, rows))
  }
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
  let i = body.locate("part", key)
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
      body.convex_stock()
      let (r, s, peak, law) = match op {
        VariableRound(a, b) => (a, b, a.max(b), None)
        RadiusLaw(stations) => {
          let profile = @nurbs.spline(
            stations.map(x => x.0),
            stations.map(x => v(x.0, x.1, 0)),
          )
          let mut peak = 0.0
          for p in profile.poles {
            guard p.point.y > EPS else {
              fail("Radius profile collapses between stations")
            }
            peak = peak.max(p.point.y)
          }
          (
            stations[0].1,
            stations[stations.length() - 1].1,
            peak,
            Some(profile),
          )
        }
        _ => fail("Choose a radius profile")
      }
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
      let full = body.blend_lines([i], id, peak, true)
      if r == s && law is None {
        { form: Boundary(full), }
      } else {
        { form: Boundary(body.blend_lines([i], id, r, true, ending=s, law?)), }
      }
    }
  }
  let out = result.body()
  out.validate()
  { form: Applied(out, p, id, key, op), }
}
