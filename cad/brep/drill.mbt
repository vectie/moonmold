///|
/// A hole is located in the selected planar face's U,V coordinates.
/// All linear dimensions are millimetres. None stops at the next
/// boundary. Counterbore and countersink use the larger entry diameter.
#derive(Eq, Hash, ToJson, FromJson)
pub(all) struct Hole {
  u : Double
  v : Double
  diameter : Double
  depth : Double?
  entry : HoleEntry
}

///|
#derive(Eq, Hash, ToJson, FromJson)
pub(all) enum HoleEntry {
  Plain
  Counterbore(Double, Double)
  Countersink(Double, Double)
  RoundThread(Double, Double, Bool)
}

///|
fn Part::drill(
  part : Part,
  id : String,
  opening : Int32,
  frame : Frame,
  h : Hole,
) -> Part raise {
  let b = part.body()
  let centre = frame.point(v(edit_distance(h.u), edit_distance(h.v), 0))
  guard b.patch(b.faces[opening]).domain().contains(centre) else {
    fail("Move the hole centre onto the selected face")
  }
  let f = axis(centre, frame.x, frame.z.scale(-1))
  let (exit, distance) = b.next_boundary(centre, f.z)
  let r = h.diameter / 2
  guard r > EPS && r <= 10000 else { fail("Check the hole diameter") }
  let depth = match h.depth {
    Some(d) => {
      guard d > EPS && d < distance - EPS else {
        fail("Blind depth must stop inside the solid")
      }
      d
    }
    None => {
      guard b.plane_normal(exit).dot(f.z) > 1 - 1.0e-10 else {
        fail("Through hole needs a parallel exit plane")
      }
      distance
    }
  }
  if h.entry is RoundThread(pitch, groove, left) {
    guard groove > EPS && groove < r else { fail("Check radial thread depth") }
    // The complete thread must fit inside the major diameter envelope.
    ignore(
      part.drill(id, opening, frame, {
        ..h,
        diameter: h.diameter + 2 * groove,
        entry: Plain,
      }),
    )
    return b.thread(
      id,
      opening,
      if h.depth is None {
        Some(exit)
      } else {
        None
      },
      f,
      r,
      depth,
      pitch,
      groove,
      left,
    )
  }
  let (outer, step) = match h.entry {
    RoundThread(_, _, _) => fail("Invalid thread")
    Plain => (r, 0.0)
    Counterbore(dia, seat) => (dia / 2, seat)
    Countersink(dia, degrees) => {
      guard degrees > 0 && degrees < 180 else {
        fail("Check included sink angle")
      }
      (dia / 2, (dia / 2 - r) / @math.tan(degrees * @math.PI / 360))
    }
  }
  guard h.entry is Plain ||
    (outer > r + EPS && outer <= 10000 && step > EPS && step < depth - EPS) else {
    fail("Check the seat diameter and depth")
  }
  // Overrun both open rims. The counterseat belongs to the same
  // meridian as the shank, so no coplanar boolean is needed.
  let thru = h.depth is None
  let end = depth + (if thru { 0.001 } else { 0.0 })
  let lead = if h.entry is Countersink(_, _) {
    outer + 0.001 * (outer - r) / step
  } else {
    outer
  }
  let pts = [("entry", v(0, -0.001, 0)), ("lead", v(lead, -0.001, 0))]
  match h.entry {
    Plain | RoundThread(_, _, _) => ()
    Counterbore(_, _) => pts.push(("seat", v(outer, step, 0)))
    Countersink(_, _) => ()
  }
  if !(h.entry is Plain) {
    pts.push(("bore", v(r, step, 0)))
  }
  pts.append([("floor", v(r, end, 0)), ("axis", v(0, end, 0))])
  let tool = if h.entry is Plain {
    frustum(id, r, r, end + 0.001).transform(
      f.then(@solid.translation(v(0, 0, -0.001))),
    )
  } else {
    let path = pts.mapi((i, p) => {
      (p.0, Curve::Line(p.1, pts[(i + 1) % pts.length()].1))
    })
    revolve(id, path, 360).transform(f)
  }
  let result = part.combine(tool, Cut)
  let removed = b.properties().volume_mm3 -
    result.body().properties().volume_mm3
  let extra = match h.entry {
    Plain | RoundThread(_, _, _) => 0.0
    Counterbore(_, _) => step * (outer * outer - r * r)
    Countersink(_, _) => step * (outer - r) * (outer + 2 * r) / 3
  }
  let expected = @math.PI * (depth * r * r + extra)
  guard (removed - expected).abs() < 1.0e-7 * expected.max(1) else {
    fail("Hole breaks through a side or meets another feature")
  }
  result
}
