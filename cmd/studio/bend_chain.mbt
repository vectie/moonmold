///|
// Two end caps separate the same sequence of tangents and concentric
// turns, traversed in opposite directions. A STEP file does not carry K.
fn Part::recognize(p : Part, k : Double) -> Stock raise {
  let body = p.body
  let cylinders = body.faces.filter(f => f.surface is Cylinder(_, _))
  guard cylinders.get(0) is Some(first) &&
    first.surface is Cylinder(f, _) &&
    cylinders.all(face => {
      face.surface is Cylinder(g, _) && g.z.cross(f.z).length() < 1.0e-7
    }) &&
    k >= 0 &&
    k <= 1 else {
    fail("Choose parallel bends and K from zero to one")
  }
  let mut lo = 1.0e100
  let mut hi = -1.0e100
  for point in body.vertices {
    lo = lo.min(point.dot(f.z))
    hi = hi.max(point.dot(f.z))
  }
  let width = hi - lo
  guard width > 0 &&
    body.vertices.all(a => {
      (a.dot(f.z) - lo).abs() < 1.0e-6 || (a.dot(f.z) - hi).abs() < 1.0e-6
    }) &&
    body.section(f.z, (lo + hi) / 2) is [profile] else {
    fail("Choose unperforated prismatic sheet stock")
  }
  let edges = profile.edges.map(e => e.curve)
  let count = edges.length()
  guard count >= 8 && count % 4 == 0 else {
    fail("Expected matching straight legs and round bends")
  }
  let half = count / 2
  for i, c in edges {
    guard c is Line(from, to) &&
      edges[(i + half) % count] is Line(a, b) &&
      edges[(i + 1) % count] is Line(_, _) &&
      edges[(i + count - 1) % count] is Line(_, _) else {
      continue
    }
    let thickness = from.sub(to).length()
    guard thickness > 0 && (a.sub(b).length() - thickness).abs() < 1.0e-6 else {
      continue
    }
    let bends = []
    let legs = []
    let mut length = 0.0
    for j in 1..<half {
      let x = edges[(i + j) % count]
      let y = edges[(i + count - j) % count].reverse()
      guard (x.at(0).sub(y.at(0)).length() - thickness).abs() < 1.0e-6 &&
        (x.at(1).sub(y.at(1)).length() - thickness).abs() < 1.0e-6 &&
        x.derivative(0).unit().dot(y.derivative(0).unit()) > 1 - 1.0e-7 &&
        (
          j == 1 ||
          x
          .derivative(0)
          .unit()
          .dot(edges[(i + j - 1) % count].derivative(1).unit()) >
          1 - 1.0e-7
        ) else {
        fail("Check bend tangency and sheet thickness")
      }
      match (x, y) {
        (Line(p, q), Line(r, s)) if j % 2 == 1 => {
          let n = p.sub(q).length()
          guard (n - r.sub(s).length()).abs() < 1.0e-6 &&
            p.sub(q).unit().dot(p.sub(r)).abs() < 1.0e-6 else {
            fail("Check sheet legs")
          }
          legs.push(n)
          length += n
        }
        (Arc(o, u, _, sweep), Arc(other, v, _, angle)) if j % 2 == 0 => {
          let r = u.length()
          let s = v.length()
          guard o.sub(other).length() < 1.0e-6 &&
            ((r - s).abs() - thickness).abs() < 1.0e-6 &&
            (angle.abs() - sweep.abs()).abs() < 1.0e-7 else {
            fail("Check paired bend radii")
          }
          let degrees = sweep.abs() * 180 / @math.PI
          bends.push(Bend::{
            degrees: if r > s {
              degrees
            } else {
              -degrees
            },
            radius: r.min(s),
            k,
          })
          length += (r + s) * 0.5 * sweep.abs()
        }
        _ => fail("Check alternating legs and bends")
      }
    }
    let expected = length * width * thickness
    guard (p.volume - expected).abs() < expected * 1.0e-7 else {
      fail("Sheet has extra cuts or varying thickness")
    }
    return Bent({ legs, bends, width, thickness, holes: None, reliefs: None, })
  }
  fail("No matching sheet ends")
}

///|
fn Run::form(r : Run, flat : Bool) -> (Json, Json) raise {
  guard r.legs.length() == r.bends.length() + 1 && !r.bends.is_empty() else {
    fail("Choose a leg on each side of every bend")
  }
  let data : Json = {
    "legs": Json(r.legs),
    "bends": Json(r.bends),
    "width": r.width,
    "thickness": r.thickness,
    "holes": Json(r.holes.unwrap_or([])),
    "reliefs": Json(r.reliefs.unwrap_or([])),
  }
  (["FoldedSheet", data, Json(flat)], data)
}
