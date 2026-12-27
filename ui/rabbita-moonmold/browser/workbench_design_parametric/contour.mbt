///|
// A signed sagitta locates the midpoint relative to the left of a chord.
// Cubic handles are relative to the two endpoints.
#derive(Eq, FromJson, ToJson)
priv enum Segment {
  Line
  Arc(Double)
  Cubic(Double, Double, Double, Double)
}

///|
#derive(Eq, FromJson, ToJson)
priv enum Rim {
  Sharp
  Upper(Double)
  Lower(Double)
}

///|
#derive(Eq, FromJson, ToJson)
priv struct Knot {
  id : Int32
  u : Double
  v : Double
  from_u : Int32
  from_v : Int32
  edge : Segment
  corner : Double
  rim : Rim
}

///|
fn knot(id : Int32, u : Double, v : Double) -> Knot {
  { id, u, v, from_u: 0, from_v: 0, edge: Line, corner: 0, rim: Sharp, }
}

///|
fn V3::minus(a : V3, b : V3) -> V3 {
  a.plus(b.times(-1))
}

///|
fn V3::norm(a : V3) -> Double {
  a.dot(a).sqrt()
}

///|
fn V3::unit(a : V3) -> V3 raise {
  guard a.norm() > 0.00001 else { fail("Coincident sketch points") }
  a.times(1 / a.norm())
}

///|
fn V3::left(a : V3) -> V3 {
  vec(-a.y, a.x, 0)
}

///|
fn V3::spin(a : V3, t : Double) -> V3 {
  a.times(@math.cos(t)).plus(a.left().times(@math.sin(t)))
}

///|
// A zero delta is a horizontal/vertical alignment. Solve each coordinate
// separately so two axes can be driven by different points.
fn resolve_knots(nodes : Array[Knot]) -> Array[V3] raise {
  guard nodes.length() >= 2 && nodes.length() <= 96 else {
    fail("Use 2 to 96 sketch points")
  }
  let index : Map[Int32, Knot] = Map([])
  for p in nodes {
    guard p.id > 0 &&
      !index.contains(p.id) &&
      p.corner.abs() <= 10000 &&
      p.u.abs() <= 10000 &&
      p.v.abs() <= 10000 else {
      fail("Invalid sketch point")
    }
    index[p.id] = p
  }
  let values : Map[(Int32, Bool), Double] = Map([])
  let pending : Map[(Int32, Bool), Bool] = Map([])
  fn coordinate(p : Knot, u : Bool) -> Double raise {
    let key = (p.id, u)
    if values.get(key) is Some(x) {
      return x
    }
    let parent = if u { p.from_u } else { p.from_v }
    let d = if u { p.u } else { p.v }
    let x = if parent == 0 {
      d
    } else {
      guard !pending.contains(key) && index.get(parent) is Some(refpoint) else {
        let axis = if u { "U" } else { "V" }
        fail(
          "Constraint · P" +
          p.id.to_string() +
          "." +
          axis +
          " → P" +
          parent.to_string() +
          " · " +
          l(
            "Missing or cyclic sketch reference", "顶点引用缺失或循环，请重新选择相对基准。",
          ),
        )
      }
      pending[key] = true
      d + coordinate(refpoint, u)
    }
    values[key] = x
    x
  }
  nodes.map(p => vec(coordinate(p, true), coordinate(p, false), 0))
}

///|
#derive(Eq, ToJson)
priv enum Trim {
  Line(V3, V3)
  Arc(V3, V3, V3, Double)
  Bezier(V3, V3, V3, V3)
}

///|
fn circular(centre : V3, start : V3, angle : Double) -> Trim {
  Arc(
    centre,
    start,
    start.left().times(if angle < 0 { -1 } else { 1 }),
    angle.abs(),
  )
}

///|
fn corner_points(
  a : V3,
  p : V3,
  b : V3,
  r : Double,
  emit : (Trim) -> Unit,
) -> Array[V3] raise {
  if r == 0 {
    return [p]
  }
  let ab = a.minus(p)
  let bc = b.minus(p)
  let u = ab.unit()
  let v = bc.unit()
  let c = u.dot(v)
  guard c.abs() < 0.99999999 else {
    fail("Corner needs two non-collinear lines")
  }
  let trim = if r < 0 { -r } else { r * ((1.0 + c) / (1.0 - c)).sqrt() }
  guard trim < ab.norm() && trim < bc.norm() else {
    fail("Corner exceeds edge length")
  }
  let first = p.plus(u.times(trim))
  let last = p.plus(v.times(trim))
  if r < 0 {
    emit(Line(first, last))
    return [first, last]
  }
  let centre = p.plus(u.plus(v).unit().times((trim * trim + r * r).sqrt()))
  let start = first.minus(centre)
  let end = last.minus(centre)
  let turn = @math.atan2(start.cross(end).z, start.dot(end))
  emit(circular(centre, start, turn))
  Array::makei(9, i => centre.plus(start.spin(turn * i.to_double() / 8)))
}

///|
fn interpolate_edge(
  points : Array[V3],
  a : V3,
  b : V3,
  edge : Segment,
  emit : (Trim) -> Unit,
) -> Unit raise {
  let d = b.minus(a)
  let len = d.norm()
  guard len > 0.00001 else { fail("Coincident sketch points") }
  match edge {
    Line => emit(Line(a, b))
    Arc(h) => {
      guard h.abs() >= 0.001 && h.abs() <= 10000 else { fail("Check arc rise") }
      let centre = a
        .plus(d.times(0.5))
        .plus(d.left().times((h / 2 - len * len / (8 * h)) / len))
      let delta = -4.0 * @math.atan2(2 * h, len)
      emit(circular(centre, a.minus(centre), delta))
      let steps = (delta.abs() * 8).to_int() + 3
      for i in 1..<steps {
        points.push(
          centre.plus(
            a.minus(centre).spin(delta * i.to_double() / steps.to_double()),
          ),
        )
      }
    }
    Cubic(x, y, s, t) => {
      guard [x, y, s, t].iter().all(n => n.abs() <= 10000) else {
        fail("Check spline handles")
      }
      let c = a.plus(vec(x, y, 0))
      let e = b.plus(vec(s, t, 0))
      emit(Bezier(a, c, e, b))
      for i in 1..<24 {
        let f = i.to_double() / 24
        let g = 1.0 - f
        points.push(
          a
          .times(g * g * g)
          .plus(c.times(3 * g * g * f))
          .plus(e.times(3 * g * f * f))
          .plus(b.times(f * f * f)),
        )
      }
    }
  }
}

///|
fn crosses(a : V3, b : V3, c : V3, d : V3) -> Bool {
  if a.x.max(b.x) < c.x.min(d.x) ||
    c.x.max(d.x) < a.x.min(b.x) ||
    a.y.max(b.y) < c.y.min(d.y) ||
    c.y.max(d.y) < a.y.min(b.y) {
    return false
  }
  let x = b.minus(a)
  let y = d.minus(c)
  x.cross(c.minus(a)).z * x.cross(d.minus(a)).z <= 0 &&
  y.cross(a.minus(c)).z * y.cross(b.minus(c)).z <= 0
}

///|
fn winding(points : Array[V3]) -> Double {
  let mut sum = 0.0
  for i, p in points {
    sum += p.cross(points[(i + 1) % points.length()]).z
  }
  sum
}

///|
fn clean_ring(points : Array[V3]) -> Array[V3] raise {
  let n = points.length()
  guard n >= 3 && n <= 256 else { fail("Use 3 to 256 section samples") }
  for i, a in points {
    let b = points[(i + 1) % n]
    guard a.x.abs() <= 10000 &&
      a.y.abs() <= 10000 &&
      b.minus(a).norm() > 0.00001 &&
      b.minus(a).cross(points[(i + 2) % n].minus(b)).z.abs() > 1.0e-9 else {
      fail("Check point spacing and straight corners")
    }
    for j in (i + 2)..<n {
      if i == 0 && j == n - 1 {
        continue
      }
      guard !crosses(a, b, points[j], points[(j + 1) % n]) else {
        fail("Outline crosses itself")
      }
    }
  }
  let area = winding(points)
  guard area.abs() > 1.0e-8 else { fail("Section has no area") }
  if area > 0 {
    points
  } else {
    [points[0]] + points.rev()[:n - 1].to_owned()
  }
}

///|
fn contour(
  nodes : Array[Knot],
  open~ : Bool = false,
  resolved? : Array[V3],
  trims? : Array[(String, Trim)],
) -> Array[V3] raise {
  let raw = match resolved {
    Some(q) => q
    None => resolve_knots(nodes)
  }
  let n = raw.length()
  let spans : Array[Array[V3]] = []
  let corners = Array::make(n, None)
  for i, p in raw {
    let prev = (i + n - 1) % n
    if nodes[i].corner != 0 {
      guard nodes[prev].edge is Line &&
        nodes[i].edge is Line &&
        !(open && (i == 0 || i == n - 1)) else {
        fail("Corner needs two straight edges")
      }
    }
    spans.push(
      corner_points(raw[prev], p, raw[(i + 1) % n], nodes[i].corner, c => {
        corners[i] = Some(c)
      }),
    )
  }
  let out = []
  for i, span in spans {
    let key = nodes[i].id.to_string()
    if trims is Some(edges) && corners[i] is Some(c) {
      edges.push(("corner" + key, c))
    }
    out.append(span)
    if open && i == n - 1 {
      break
    }
    let j = (i + 1) % n
    let a = span[span.length() - 1]
    let b = spans[j][0]
    guard b.minus(a).dot(raw[j].minus(raw[i])) > 0 else {
      fail("Adjacent corners overlap")
    }
    interpolate_edge(out, a, b, nodes[i].edge, c => {
      if trims is Some(edges) {
        edges.push(("p" + key + "-p" + nodes[j].id.to_string(), c))
      }
    })
  }
  if open {
    out
  } else {
    clean_ring(out)
  }
}

///|
// Intersect adjacent shifted supporting lines. A reversed edge indicates
// that an offset crossed a corner and would require topology replacement.
fn parallel_curve(
  points : Array[V3],
  amount : Double,
  open~ : Bool = false,
) -> Array[V3] raise {
  if amount == 0 {
    return points
  }
  let n = points.length()
  let result = []
  for i, p in points {
    let a = if open && i == 0 {
      points[1].minus(p)
    } else {
      p.minus(points[(i + n - 1) % n])
    }
    let b = if open && i == n - 1 { a } else { points[(i + 1) % n].minus(p) }
    let left = a.unit().left()
    let right = b.unit().left()
    let div = 1.0 + left.dot(right)
    guard div > 1.0e-8 else { fail("Offset reverses direction") }
    result.push(p.plus(left.plus(right).times(-amount / div)))
  }
  for i, p in result {
    if open && i == n - 1 {
      break
    }
    let j = (i + 1) % n
    guard result[j].minus(p).dot(points[j].minus(points[i])) > 0 else {
      fail("Offset collapses an edge")
    }
  }
  if open {
    result
  } else {
    clean_ring(result)
  }
}
