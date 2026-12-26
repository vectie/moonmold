///|
#derive(FromJson, ToJson)
priv enum Stock {
  Box(Double, Double, Double)
  Cylinder(Double, Double, Double, Int32)
}

///|
#derive(FromJson, ToJson)
priv enum Profile {
  Circle(Double)
  Rectangle(Double, Double)
  Slot(Double, Double)
}

///|
#derive(FromJson, ToJson)
priv enum Pattern {
  Single
  MirrorU
  MirrorV
  Four
  Linear(Int32, Double, Double)
  Circular(Int32)
}

///|
#derive(FromJson, ToJson)
priv struct Sketch {
  face : String
  profile : Profile
  anchor_u : String
  anchor_v : String
  u : Double
  v : Double
  pattern : Pattern
}

///|
#derive(FromJson, ToJson)
priv enum Operation {
  Round(Double)
  Chamfer(Double)
  Shell(Double)
  Through(Sketch)
  Pocket(Sketch, Double)
  Extrude(Sketch, Double)
}

///|
#derive(FromJson, ToJson)
priv struct Feature {
  id : Int32
  enabled : Bool
  operation : Operation
}

///|
#derive(FromJson)
priv struct Tree {
  base : Stock
  steps : Array[Feature]
  next_id : Int32
  rules : Array[Rule]
}

///|
// Keep v6 and v7 serialized trees byte-compatible in the absence of rules.
impl ToJson for Tree with fn to_json(t) {
  let fields : Map[String, Json] = {
    "base": Json(t.base),
    "steps": Json(t.steps),
    "next_id": Json(t.next_id),
  }
  if !t.rules.is_empty() {
    fields["rules"] = Json(t.rules)
  }
  Json::object(fields)
}

///|
fn decode(raw : Json) -> Tree raise {
  let data = match raw {
    Object(o) if !o.contains("rules") => {
      let copy = o.copy()
      copy["rules"] = []
      Json::object(copy)
    }
    _ => raw
  }
  let tree : Tree = @json.from_json(data)
  guard raw == Json(tree) && tree.steps.length() <= 32 && tree.next_id > 0 else {
    fail("Invalid feature history")
  }
  let ids : Map[Int32, Bool] = Map([])
  for step in tree.steps {
    guard step.id > 0 && step.id < tree.next_id && !ids.contains(step.id) else {
      fail("Invalid feature identity")
    }
    ids[step.id] = true
  }
  tree
}

///|
priv struct Plane {
  width : Double
  height : Double
  span : Double
  axis : Int32
  positive : Bool
  circular : Bool
}

///|
fn plane(base : Stock, face : String) -> Plane raise {
  let axis = match face {
    "+X" | "-X" => 0
    "+Y" | "-Y" => 1
    "+Z" | "-Z" => 2
    _ => fail("Choose a stock plane")
  }
  let (sizes, circular) = match base {
    Box(w, d, h) => ([w, d, h], false)
    Cylinder(d, top, h, n) => {
      guard d == top && axis == 2 && n >= 3 && n <= 256 else {
        fail("Use a straight cylinder end")
      }
      ([d, d, h], true)
    }
  }
  guard sizes.iter().all(size_ok) else { fail("Check stock dimensions") }
  {
    width: sizes[(axis + 1) % 3],
    height: sizes[(axis + 2) % 3],
    span: sizes[axis],
    axis,
    positive: face.has_prefix("+"),
    circular,
  }
}

///|
fn size_ok(d : Double) -> Bool {
  d >= 0.001 && d <= 2000000
}

///|
fn anchor(kind : String, extent : Double, offset : Double) -> Double raise {
  match kind {
    "min" => offset
    "mid" => extent / 2 + offset
    "max" => extent - offset
    _ => fail("Unknown anchor")
  }
}

///|
fn Profile::size(self : Profile) -> (Double, Double) {
  match self {
    Circle(d) => (d, d)
    Rectangle(w, h) | Slot(w, h) => (w, h)
  }
}

///|
priv struct Centre {
  u : Double
  v : Double
  angle : Double
}

///|
fn Sketch::footprint(s : Sketch, pos : Centre) -> (Double, Double) {
  let (w, h) = s.profile.size()
  if s.profile is Circle(_) {
    (w, h)
  } else if s.profile is Slot(_, _) {
    (
      h + (w - h) * @math.cos(pos.angle).abs(),
      h + (w - h) * @math.sin(pos.angle).abs(),
    )
  } else {
    (
      w * @math.cos(pos.angle).abs() + h * @math.sin(pos.angle).abs(),
      h * @math.cos(pos.angle).abs() + w * @math.sin(pos.angle).abs(),
    )
  }
}

///|
fn placements(p : Plane, s : Sketch) -> Array[Centre] raise {
  let u = anchor(s.anchor_u, p.width, s.u)
  let v = anchor(s.anchor_v, p.height, s.v)
  let a : Centre = { u, v, angle: 0, }
  let b = { ..a, u: p.width - u, }
  let c = { ..a, v: p.height - v, }
  let items = match s.pattern {
    Single => [a]
    MirrorU => [a, b]
    MirrorV => [a, c]
    Four => [a, b, c, { ..b, v: c.v, }]
    Linear(n, du, dv) => {
      guard n >= 2 && n <= 32 else { fail("Use 2–32 copies") }
      Array::makei(n, i => {
        ..a,
        u: u + i.to_double() * du,
        v: v + i.to_double() * dv,
      })
    }
    Circular(n) => {
      guard n >= 2 && n <= 32 else { fail("Use 2–32 copies") }
      let x = u - p.width / 2
      let y = v - p.height / 2
      Array::makei(n, i => {
        let angle = 2.0 * @math.PI * i.to_double() / n.to_double()
        {
          angle,
          u: p.width / 2 + x * @math.cos(angle) - y * @math.sin(angle),
          v: p.height / 2 + y * @math.cos(angle) + x * @math.sin(angle),
        }
      })
    }
  }
  let (w, h) = s.profile.size()
  guard size_ok(w) && size_ok(h) else { fail("Check sketch dimensions") }
  if s.profile is Slot(_, _) && w <= h {
    fail("Slot length must exceed diameter")
  }
  for i, pos in items {
    let (du, dv) = s.footprint(pos)
    guard pos.u >= du / 2 &&
      pos.u <= p.width - du / 2 &&
      pos.v >= dv / 2 &&
      pos.v <= p.height - dv / 2 else {
      fail("Profile outside the stock face")
    }
    if p.circular {
      let x = pos.u - p.width / 2
      let y = pos.v - p.height / 2
      let radius = if s.profile is Circle(_) {
        w / 2
      } else if s.profile is Slot(_, _) {
        w / 2
      } else {
        (w * w + h * h).sqrt() / 2
      }
      guard (x * x + y * y).sqrt() + radius <= p.width / 2 else {
        fail("Profile outside the cylinder")
      }
    }
    for j in 0..<i {
      let x = pos.u - items[j].u
      let y = pos.v - items[j].v
      guard x * x + y * y >= 0.000001 else { fail("Pattern copies coincide") }
    }
  }
  items
}
