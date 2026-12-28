///|
// A circular edge is a trim of both a plane and a cylinder. Follow the
// complete planar wire so choosing either periodic half has the same result.
fn Body::finish_edges(
  b : Body,
  indices : Array[Int32],
  tag : String,
  size : Double,
  round : Bool,
) -> Body raise {
  if round &&
    indices.all(i => {
      b.edges[i].curve is (Trace(_) | Rational(_, _, _) | Bezier(_, _, _, _)) ||
      b.roll_path(i) is Some(_)
    }) {
    return b.rolling_rim(indices, tag, size)
  }
  let lines = indices.filter(i => b.edges[i].curve is Line(_, _))
  if lines.length() == indices.length() {
    return b.blend_lines(indices, tag, size, round)
  }
  let changes = Trims::new(b)
  let caps = Map([])
  let additions = []
  for index, k in indices {
    let e = b.edges[k]
    if e.curve is Line(_, _) || changes.curves.contains(k) {
      continue
    }
    guard e.curve is Arc(o, x, _, _) &&
      e.faces.search_by(i => b.faces[i].surface is Plane(_, _)) is Some(which) else {
      fail("Choose a straight edge or a round rim")
    }
    let cap = e.faces[which]
    let n = b.plane_normal(cap)
    let radius = x.length()
    let wires = b.faces[cap].loops
    guard wires.search_by(w => w.any(u => u.edge == k)) is Some(i) else {
      fail("Missing rim")
    }
    for u in wires[i] {
      let edge = b.edges[u.edge]
      let wall = if edge.faces[0] == cap {
        edge.faces[1]
      } else {
        edge.faces[0]
      }
      guard b.trim(u) is Arc(centre, a, c, angle) &&
        near(centre, o) &&
        b.faces[wall].surface is Cylinder(f, r) &&
        (r - radius).abs() < EPS &&
        f.z.cross(n).length() < EPS else {
        fail("Choose a complete round wall")
      }
      let side = if b.faces[wall].positive { 1.0 } else { -1.0 }
      let forward = b.faces[wall].loops
        .flatten()
        .any(w => b.trim(w).at(0).sub(o).dot(n) > EPS)
      let turn = if forward { -1.0 } else { 1.0 }
      let major = radius - turn * side * size
      guard major > EPS && (!round || major > size + EPS) else {
        fail("Reduce the edge size")
      }
      let shift = n.scale(-size * turn)
      let center = o.add(shift)
      let ratio = major / radius
      let lip = Curve::Arc(o, a.scale(ratio), c.scale(ratio), angle)
      let rim = Curve::Arc(center, a, c, angle)
      changes.rim(u.edge, if u.forward { rim } else { rim.reverse() })
      caps[(cap, u.edge)] = if u.forward { lip } else { lip.reverse() }
      fn cross_section(t : Double) -> Curve {
        let p = lip.at(t)
        let m = p.add(shift)
        if round {
          Arc(m, p.sub(m), rim.at(t).sub(m), @math.PI / 2)
        } else {
          Line(p, rim.at(t))
        }
      }
      let basis = axis(center, a.unit(), n)
      let surface = if round {
        Torus(basis, major, size)
      } else {
        Cone(basis, radius, -side)
      }
      additions.push(Patch::{
        sources: [
          tag +
          "/rim/" +
          index.to_string() +
          "/" +
          b.faces[wall].sources.join("+"),
        ],
        surface,
        positive: if round {
          turn > 0
        } else {
          side > 0
        },
        loops: [
          [lip.reverse(), cross_section(0), rim, cross_section(1).reverse()],
        ],
      })
    }
  }
  let body = changes.finish(overrides=caps, additions~)
  if lines.is_empty() {
    return body
  }
  let old = b.catalog("part").edges
  let catalog = body.catalog("part")
  body.blend_lines(lines.map(i => catalog.resolve(old[i])), tag, size, round)
}
