///|
#derive(Eq)
priv enum Pencil {
  Select
  Segment
  Rectangle
  Arc
  Circle
  Ellipse
  Cubic
  Path
}

///|
fn Pencil::count(tool : Pencil) -> Int32 {
  match tool {
    Cubic => 4
    Arc => 3
    Select | Path => 1
    _ => 2
  }
}

///|
fn Profile::draw(p : Profile, tool : Pencil, pts : Array[Vec]) -> Profile raise {
  guard pts.length() == tool.count() else { fail("Pick more points") }
  let a = pts[0]
  if tool == Path {
    let rows = p.rail.map(r => r.points).unwrap_or([])
    let points = rows + [(rows.length() + 1, a)]
    return {
      ..p,
      rail: Some({
        points,
        free: [],
        rules: [],
        rail: Interpolate(points.map(q => q.0)),
      }),
    }
  }
  let (q, i) = p.add_point(a)
  guard pts.get(1) is Some(b) else { fail("Select a drawing tool") }
  let delta = b.sub(a)
  guard delta.length() > 1.0e-7 else { fail("Pick distinct points") }
  match tool {
    Segment => {
      let (r, j) = q.add_point(b)
      r.entity(Line(i, j))
    }
    Rectangle => {
      let (r, j) = q.add_point(v(b.x, a.y, 0))
      let (s, k) = r.add_point(b)
      let (t, l) = s.add_point(v(a.x, b.y, 0))
      let u = t
        .entity(Line(i, j))
        .entity(Line(j, k))
        .entity(Line(k, l))
        .entity(Line(l, i))
      let rules : Array[@sketch.Rule] = []
      for
        (x, y, kind) in [
          (i, j, @sketch.Kind::Horizontal),
          (j, k, Vertical),
          (k, l, Horizontal),
          (l, i, Vertical),
        ] {
        rules.push({ kind, a: x, b: y, axis: 0, value: 0, })
      }
      { ..u, plan: { ..u.plan, rules: u.plan.rules + rules, }, }
    }
    Arc => {
      let (r, j) = q.add_point(b)
      let h = delta.unit().cross(pts[2].sub(a)).z
      r.entity(Arc(i, j, h))
    }
    Circle => q.entity(Circle(i, delta.length()))
    Ellipse => q.entity(Ellipse(i, delta.x.abs(), delta.y.abs()))
    Cubic => {
      let (r, j) = q.add_point(b)
      let (s, k) = r.add_point(pts[2])
      let (t, l) = s.add_point(pts[3])
      t.entity(Cubic(i, j, k, l))
    }
    _ => fail("Select a drawing tool")
  }
}

///|
fn Profile::shape(p : Profile, index : Int32) -> @sketch.Shape raise {
  guard p.plan.entities.get(index) is Some(e) else { fail("Select an entity") }
  e.shape
}

///|
fn Profile::meet(
  p : Profile,
  d : Design,
  i : Int32,
  j : Int32,
  longer : Bool,
) -> Profile raise {
  guard p.shape(i) is Line(a, b) && p.shape(j) is Line(c, e) && i != j else {
    fail("Select two lines in order")
  }
  let origin = p.point(a)
  let other = p.point(c)
  let u = p.point(b).sub(origin)
  let v2 = p.point(e).sub(other)
  let denom = u.cross(v2).z
  guard denom.abs() > 1.0e-9 else { fail("Lines do not meet") }
  let t = other.sub(origin).cross(v2).z / denom
  let s = other.sub(origin).cross(u).z / denom
  guard s >= 0 &&
    s <= 1 &&
    (if longer { t < 0 || t > 1 } else { t > 0 && t < 1 }) else {
    fail("Pick a boundary that crosses the requested interval")
  }
  p.drag(d, if t < 0.5 { a } else { b }, origin.add(u.scale(t)))
}

///|
priv enum CopySketch {
  Mirror
  Reflect(Vec, Vec)
  Pattern(Int32, Double)
  Offset(Double)
}

///|
fn Profile::copy_entity(
  p : Profile,
  i : Int32,
  op : CopySketch,
) -> Profile raise {
  let shape = p.shape(i)
  let count = if op is Pattern(n, _) { n } else { 1 }
  guard count > 0 && count <= 96 else { fail("Check pattern count") }
  let mut result = p
  for index in 1..<=count {
    let shift = match op {
      Pattern(_, dx) => v(dx * index.to_double(), 0, 0)
      Mirror | Reflect(_, _) => v(0, 0, 0)
      Offset(delta) =>
        match shape {
          Line(a, b) =>
            v(0, 0, 1).cross(p.point(b).sub(p.point(a)).unit()).scale(delta)
          Circle(_, _) => v(0, 0, 0)
          _ => fail("Select a line or circle to offset")
        }
    }
    fn clone(id : Int32) -> Int32 raise {
      let a = p.point(id)
      let (q, k) = result.add_point(
        if op is Mirror {
          v(-a.x, a.y, 0)
        } else if op is Reflect(origin, axis) {
          origin.add(axis.scale(2 * axis.dot(a.sub(origin)))).sub(a.sub(origin))
        } else {
          a.add(shift)
        },
      )
      result = q
      k
    }
    let next : @sketch.Shape = match shape {
      Line(a, b) => Line(clone(a), clone(b))
      Circle(a, r) =>
        Circle(clone(a), if op is Offset(delta) { r + delta } else { r })
      Arc(a, b, h) =>
        Arc(
          clone(a),
          clone(b),
          if op is (Mirror | Reflect(_, _)) {
            -h
          } else {
            h
          },
        )
      Cubic(a, b, c, e) => Cubic(clone(a), clone(b), clone(c), clone(e))
      Ellipse(a, x, y) => Ellipse(clone(a), x, y)
      Oval(a, x, y) => Oval(clone(a), x, y)
    }
    result = result.entity(next)
  }
  result
}
