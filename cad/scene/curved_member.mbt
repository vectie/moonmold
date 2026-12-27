///|
// Local XY is the bend plane. Angle starts at +X toward +Y and
// setbacks are measured along the centreline, in mm.
#derive(ToJson, FromJson)
priv struct CurvedMember {
  radius : Double
  degrees : Double
  width : Double
  depth : Double
  wall : Double
  trim_start : Double
  trim_end : Double
}

///|
fn CurvedMember::length(m : CurvedMember) -> Double {
  m.radius * m.degrees * @math.PI / 180 - m.trim_start - m.trim_end
}

///|
fn CurvedMember::lower(m : CurvedMember) -> Form raise {
  let t = m.wall
  let r = m.radius
  guard [m.width, m.depth, r, m.length()].all(size) &&
    r > m.width / 2 &&
    m.degrees > 0 &&
    m.degrees <= 350 &&
    m.trim_start >= 0 &&
    m.trim_end >= 0 &&
    t >= 0 &&
    2.0 * t < m.width.min(m.depth) else {
    fail("Invalid curved stock or end trim")
  }
  fn sector(w : Double, d : Double, margin : Double) -> Form {
    let angle = m.length() / r + 2.0 * margin
    let start = m.trim_start / r - margin
    let x = v(@math.cos(start), @math.sin(start), 0)
    let y = v(-x.y, x.x, 0)
    fn arc(rad : Double) -> @brep.Curve {
      Arc(v(0, 0, 0), x.scale(rad), y.scale(rad), angle)
    }
    let outer = arc(r + w / 2)
    let inner = arc(r - w / 2)
    let profile = [
      ("outer", outer),
      ("end", Line(outer.at(1), inner.at(1))),
      ("inner", inner.reverse()),
      ("start", Line(inner.at(0), outer.at(0))),
    ]
    Move(v(0, 0, -d / 2), Extrude(profile, d))
  }
  let solid = sector(m.width, m.depth, 0)
  if t == 0 {
    solid
  } else {
    Cut(solid, [sector(m.width - 2.0 * t, m.depth - 2.0 * t, 0.01)])
  }
}

///|
// A right triangular gusset uses the same through-hole contract as
// planar stock. The two legs meet at the local origin.
#derive(ToJson, FromJson)
priv struct Gusset {
  width : Double
  height : Double
  thickness : Double
  holes : Array[(String, Double, Double, Double)]
}

///|
fn Gusset::lower(g : Gusset) -> Form raise {
  let w = g.width
  let h = g.height
  let t = g.thickness
  guard [w, h, t].all(size) else { fail("Invalid gusset dimensions") }
  let a = v(0, 0, 0)
  let b = v(w, 0, 0)
  let c = v(0, h, 0)
  let plate = Form::Extrude(
    [("base", Line(a, b)), ("brace", Line(b, c)), ("upright", Line(c, a))],
    t,
  )
  let tools = []
  for i, (key, x, y, d) in g.holes {
    guard size(d) &&
      x > d / 2 &&
      y > d / 2 &&
      w * h - h * x - w * y > d / 2.0 * b.sub(c).length() else {
      fail("Gusset hole crosses an edge")
    }
    for j in 0..<i {
      let (_, u, z, r) = g.holes[j]
      guard v(u - x, z - y, 0).length() > (d + r) / 2 else {
        fail("Overlapping gusset holes")
      }
    }
    tools.push(Form::Move(v(x, y, -t), Feature(key, Cylinder(d, d, t * 3, 48))))
  }
  if tools.is_empty() {
    plate
  } else {
    Cut(plate, tools)
  }
}
