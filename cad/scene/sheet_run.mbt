///|
#derive(ToJson, FromJson)
priv struct Bend {
  degrees : Double
  radius : Double
  k : Double
}

///|
#derive(ToJson, FromJson)
priv struct Relief {
  leg : Int32
  along : Double
  width : Double
  depth : Double
  far : Bool
}

///|
#derive(ToJson, FromJson)
priv struct SheetRun {
  legs : Array[Double]
  bends : Array[Bend]
  width : Double
  thickness : Double
  holes : Array[Hole]
  reliefs : Array[Relief]
}

///|
fn SheetRun::volume(b : SheetRun, flat : Bool) -> Double {
  let mut length = 0.0
  for leg in b.legs {
    length += leg
  }
  for bend in b.bends {
    let k = if flat { bend.k } else { 0.5 }
    length += (bend.radius + k * b.thickness) *
      bend.degrees.abs() *
      @math.PI /
      180
  }
  let mut area = length * b.width
  for h in b.holes {
    area -= @math.PI * h.diameter * h.diameter / 4
  }
  for h in b.reliefs {
    area -= h.width * h.depth
  }
  area * b.thickness
}

///|
priv struct Layout {
  frames : Array[@solid.Frame]
  stations : Array[Double]
  allowances : Array[Double]
  outer : Array[(String, @brep.Curve)]
  inner : Array[(String, @brep.Curve)]
  length : Double
}

///|
// Local x follows the tangent. Local y always points into the material.
// A negative turn exchanges the inner and outer radii.
fn SheetRun::layout(b : SheetRun) -> Layout raise {
  let t = b.thickness
  guard b.legs.length() == b.bends.length() + 1 &&
    b.legs.length() <= 64 &&
    b.legs.all(size) &&
    size(t) &&
    size(b.width) else {
    fail("Invalid sheet run")
  }
  let outer = []
  let inner = []
  let mut f = @solid.identity()
  let frames = []
  let stations = []
  let allowances = []
  let mut length = 0.0
  for i, d in b.legs {
    let id = (i + 1).to_string()
    frames.push(f)
    stations.push(length)
    length += d
    let p = f.point(v(d, 0, 0))
    outer.push(("run-out" + id, @brep.Curve::Line(f.origin, p)))
    inner.push(
      (
        "run-in" + id,
        @brep.Curve::Line(f.point(v(0, t, 0)), f.point(v(d, t, 0))),
      ),
    )
    if i == b.bends.length() {
      break
    }
    let bend = b.bends[i]
    let r = bend.radius
    let angle = bend.degrees.abs() * @math.PI / 180
    guard size(r) &&
      angle > 0 &&
      angle <= @math.PI &&
      bend.k >= 0 &&
      bend.k <= 1 else {
      fail("Invalid bend " + id)
    }
    let a = (r + bend.k * t) * angle
    allowances.push(a)
    length += a
    let positive = bend.degrees > 0
    let radius = if positive { r + t } else { r }
    let offset = f.y.scale(if positive { radius } else { -radius })
    let center = p.add(offset)
    fn arc(h : Double) -> @brep.Curve {
      Arc(
        center,
        f.y.scale(h).sub(offset),
        f.x.scale(if positive { radius - h } else { radius + h }),
        angle,
      )
    }
    let outside = arc(0)
    outer.push(("bend-out" + id, outside))
    inner.push(("bend-in" + id, arc(t)))
    f = { ..f.then(@solid.rz(bend.degrees)), origin: outside.at(1), }
  }
  guard size(length) else { fail("Invalid developed length") }
  { frames, stations, allowances, outer, inner, length, }
}

///|
fn SheetRun::lower(b : SheetRun, flat : Bool) -> Form raise {
  let path = b.layout()
  let t = b.thickness
  let base : Form = if flat {
    Box(path.length, t, b.width)
  } else {
    let last = path.outer.length() - 1
    let contour = path.outer.copy()
    contour.push(
      ("end", Line(path.outer[last].1.at(1), path.inner[last].1.at(1))),
    )
    for (id, c) in path.inner.rev() {
      contour.push((id, c.reverse()))
    }
    contour.push(("start", Line(v(0, t, 0), v(0, 0, 0))))
    Extrude(contour, b.width)
  }
  let tools = []
  fn locate(leg : Int32, x : Double, span : Double) -> @solid.Frame raise {
    guard leg >= 1 &&
      leg <= b.legs.length() &&
      x > span / 2 &&
      x + span / 2 < b.legs[leg - 1] else {
      fail("Cut crosses a bend or sheet end")
    }
    if flat {
      @solid.translation(v(path.stations[leg - 1], 0, 0))
    } else {
      path.frames[leg - 1]
    }
  }
  for i, h in b.holes {
    let f = locate(h.leg, h.along, h.diameter)
    guard valid_id(h.id) &&
      size(h.diameter) &&
      h.across > h.diameter / 2 &&
      h.across + h.diameter / 2 < b.width else {
      fail("Hole crosses sheet edge")
    }
    for j in 0..<i {
      let k = b.holes[j]
      guard h.id != k.id &&
        (
          h.leg != k.leg ||
          v(h.along - k.along, h.across - k.across, 0).length() >
          (h.diameter + k.diameter) / 2
        ) else {
        fail("Intersecting sheet bores")
      }
    }
    let cutter = Feature(h.id, Cylinder(h.diameter, h.diameter, 3 * t, 48))
    tools.push(
      Form::Transform(
        f,
        Move(v(h.along, -t, h.across), Transform(@solid.rx(-90), cutter)),
      ),
    )
  }
  for notch in b.reliefs {
    let f = locate(notch.leg, notch.along, notch.width)
    guard size(notch.width) && size(notch.depth) && notch.depth < b.width else {
      fail("Invalid edge relief")
    }
    let z = if notch.far { b.width - notch.depth } else { -t }
    tools.push(
      Transform(
        f,
        Move(
          v(notch.along - notch.width / 2, -t, z),
          Box(notch.width, t * 3, notch.depth + t),
        ),
      ),
    )
  }
  if tools.is_empty() {
    base
  } else {
    Cut(base, tools)
  }
}
