///|
/// First transverse exit or entry along a positive ray. The supporting
/// surface alone is insufficient for a cap that contains a hole.
///
/// ```mbt check
/// test {
///   let body = @brep.block("base", 20, 30, 4).body()
///   let (_, distance) = body.next_boundary(@solid.v(3, 4, 0), @solid.v(0, 0, 1))
///   assert_true((distance - 4).abs() < 1.0e-7)
/// }
/// ```
pub fn Body::next_boundary(
  b : Body,
  origin : Vec,
  direction : Vec,
) -> (Int32, Double) raise {
  guard b.forward_hit(origin, direction) is Some(hit) else {
    fail("No boundary ahead of the profile")
  }
  hit
}

///|
fn Body::forward_hit(
  b : Body,
  origin : Vec,
  direction : Vec,
) -> (Int32, Double)? raise {
  guard direction.length() > EPS else { fail("Missing direction") }
  let axis = direction.unit()
  let (lo, hi) = b.bounds()
  let span = origin.sub(lo).length() + hi.sub(lo).length() + 1
  let line = Curve::Line(origin, origin.add(axis.scale(span)))
  let mut best = span
  let mut index = -1
  let mut ambiguous = false
  for i, f in b.faces {
    let domain = b.patch(f).domain()
    for t in line.pierce(f.surface) {
      let d = t * span
      if d <= EPS || d > best + EPS {
        continue
      }
      let q = line.at(t)
      if !f.surface.on(q) || !(domain.contains(q) || domain.border(q)) {
        continue
      }
      let n = f.surface.normal(q)
      if !(n.dot(axis).abs() > EPS) {
        continue
      }
      if (best - d).abs() <= EPS && index >= 0 {
        let prior = b.faces[index].surface.normal(q)
        if n.cross(prior).length() > EPS {
          ambiguous = true
        }
      } else {
        best = d
        index = i
        ambiguous = false
      }
    }
  }
  guard index >= 0 else { return None }
  guard !ambiguous else { fail("Next boundary meets a corner") }
  Some((index, best))
}

///|
/// Project every wire of a named planar face into the target sketch.
/// Edges keep their producer references through reversal and placement.
/// The first loop is outside, subsequent loops describe voids.
pub fn Body::project_face(
  b : Body,
  occurrence : String,
  name : Reference,
  plane : Frame,
) -> Array[Array[(Reference, Curve)]] raise {
  let catalog = b.catalog(occurrence)
  guard name.kind is Face else { fail("Choose a planar face") }
  let f = b.faces[b.locate(occurrence, name)]
  guard f.surface is Plane(_, n) && n.dot(plane.z).abs() > EPS else {
    fail("Choose a face with a nonzero projected area")
  }
  let inverse = plane.inverse()
  fn flat(p : Vec) -> Vec {
    v(p.x, p.y, 0)
  }
  let loops = []
  for wire in f.loops {
    let row = []
    for u in wire {
      let edge = if name.witness is Some(_) {
        b.bind(occurrence, Edge, u.edge)
      } else {
        let key = catalog.edges[u.edge]
        ignore(catalog.resolve(key))
        key
      }
      let curve : Curve = match b.trim(u).placed(inverse) {
        Line(a, z) => Line(flat(a), flat(z))
        Arc(o, x, y, a) => {
          guard x.z.abs() <= EPS && y.z.abs() <= EPS else {
            fail("Project circular edges onto a parallel plane")
          }
          Arc(flat(o), flat(x), flat(y), a)
        }
        Bezier(a, p, q, z) => Bezier(flat(a), flat(p), flat(q), flat(z))
        Trace(_) => fail("Fitted intersection traces cannot drive an extrusion")
        Rational(_, _, _) => fail("Project a planar sketch profile")
      }
      row.push((edge, curve))
    }
    loops.push(row)
  }
  loops
}
