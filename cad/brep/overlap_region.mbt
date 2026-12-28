///|
// Map each trim into a verified common parameter rectangle. Its axes
// can be swapped or reversed on either input. Preserve rational weights
// and restore the material-left orientation after a reflection.
fn SheetFace::contact_bounds(
  face : SheetFace,
  window : @nurbs.Surface,
) -> Array[Side] raise {
  fn coordinate(u : Double, v : Double) -> Vec raise {
    trim_coordinates(face.support, window.at(u, v).point)
  }
  let origin = coordinate(0, 0)
  let x = coordinate(1, 0).sub(origin)
  let y = coordinate(0, 1).sub(origin)
  let det = x.cross(y).z
  guard det.abs() > 1.0e-12 && near(origin.add(x).add(y), coordinate(1, 1)) else {
    fail("Unresolved coincident parameter window")
  }
  let sides = []
  for loop_ in face.loops {
    for edge in loop_.edges {
      let path = @nurbs.curve(
        edge.basis,
        edge.poles.map(p => {
          let d = p.point.sub(origin)
          { ..p, point: v(d.cross(y).z / det, x.cross(d).z / det, 0), }
        }),
      )
      let curve = if path.poles.length() == 2 {
        Curve::Line(path.at(0).point, path.at(1).point)
      } else {
        Rational(path, 0, 1)
      }
      sides.push(Side::{
        curve: if det < 0 {
          curve.reverse()
        } else {
          curve
        },
        sources: [],
      })
    }
  }
  sides
}

///|
fn overlap_uv(c : Curve) -> @nurbs.Curve raise {
  match c {
    Line(p, q) => sheet_link(p, q).curve
    Rational(path, a, b) =>
      if a < b {
        subcurve_uv(path, a, b)
      } else {
        reversed_uv(subcurve_uv(path, b, a))
      }
    _ => fail("Expected a rational overlap edge")
  }
}

///|
// Clip in the source chart first. The outside part of a trim may
// have no preimage at all on the other sheet. Map only the retained
// curves via their spatial images, checking each complete lift.
fn transferred_bounds(
  face : SheetFace,
  source : @nurbs.Surface,
  target : @nurbs.Surface,
) -> Array[Side] raise {
  let box = natural_perimeter().edges.map(c => Side::{
    curve: Line(c.at(0).point, c.at(1).point),
    sources: [],
  })
  if face.loops is [{ name: "", .. }] {
    return box
  }
  let bounded = section_boolean(face.contact_bounds(source), box, Common)
  bounded.map(edge => {
    let path = overlap_uv(edge.curve)
    let space = Curve::Rational(lift_trim(source, path), 0, 1)
    guard space.exchange_pcurve(target) is Some(uv) else {
      fail("Cannot verify a trim in the common chart")
    }
    // Normalize a straight image before overlay. Coincident edges may
    // traverse the same interval at unrelated rational speeds.
    let curve = if uv.poles.length() == 2 {
      Curve::Line(uv.at(0).point, uv.at(1).point)
    } else {
      Rational(uv, 0, 1)
    }
    { ..edge, curve, }
  })
}

///|
// Use the same split, material-side classification and island recovery
// as planar sections. Integrate each retained region on the curved
// support and lift every new edge back into both original charts.
fn SheetFace::overlap_regions(
  a : SheetFace,
  b : SheetFace,
  window : @nurbs.Surface,
  transfer? : @nurbs.Surface,
) -> Array[SheetOverlap] raise {
  if a.loops is [{ name: "", .. }] && b.loops is [{ name: "", .. }] {
    return [a.common_patch(b, open_sheet_face(window, []))]
  }
  let sides = section_boolean(
    a.contact_bounds(window),
    match transfer {
      Some(other) => transferred_bounds(b, other, window)
      None => b.contact_bounds(window)
    },
    Common,
  )
  regions(sides).map(cell => {
    let loops = cell.mapi((i, w) => SheetLoop::{
      name: "shared-" + i.to_string(),
      outer: i == 0,
      edges: w.map(e => overlap_uv(e.curve)),
    })
    let patch = open_sheet_face(window, verify_sheet_loops(loops))
    a.common_patch(b, patch)
  })
}
