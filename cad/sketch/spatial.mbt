///|
#derive(Eq, ToJson, FromJson)
pub(all) enum Axis {
  X
  Y
  Z
}

///|
#derive(ToJson, FromJson)
pub(all) enum Relation {
  Offset(Int32, Int32, Axis, Double)
  Length(Int32, Int32, Double)
  Angle(Int32, Int32, Int32, Double)
  Coincident(Int32, Int32)
  Midpoint(Int32, Int32, Int32)
  OnPlane(Int32, Int32, Int32, Int32)
  OnLine(Int32, Int32, Int32)
}

///|
/// Ordered ids exclude construction points and retain the authored direction.
#derive(ToJson, FromJson)
pub(all) enum Rail {
  Interpolate(Array[Int32])
  Rational(Array[Int32], Int32, Array[Double], Array[Double])
}

///|
#derive(ToJson, FromJson)
pub(all) struct Spatial {
  points : Array[(Int32, Vec)]
  free : Array[(Int32, Axis)]
  rules : Array[Relation]
  rail : Rail
}

///|
pub struct Path {
  points : Array[(Int32, Vec)]
  curve : @nurbs.Curve
  freedom : Int32
  redundant : Array[Int32]
}

///|
fn coordinate(p : Vec, axis : Axis) -> Double {
  match axis {
    X => p.x
    Y => p.y
    Z => p.z
  }
}

///|
fn valid_spatial(p : Vec) -> Bool {
  p.x.abs() <= 10000 && p.y.abs() <= 10000 && p.z.abs() <= 10000
}

///|
/// Solve point relations in space and only then build the directed rail.
/// Angle(a,b,c,deg) uses the unsigned interior angle at b.
///
/// ```mbt check
/// test {
///   let plan : @sketch.Spatial = {
///     points: [(1, @solid.v(0, 0, 0)), (2, @solid.v(0, 0, 3))],
///     free: [(2, Z)],
///     rules: [Length(1, 2, 5)],
///     rail: Interpolate([1, 2]),
///   }
///   assert_eq(plan.solve().freedom, 0)
/// }
/// ```
pub fn Spatial::solve(plan : Spatial) -> Path raise {
  guard plan.points.length() <= 96 &&
    plan.free.length() <= 96 &&
    plan.rules.length() <= 96 else {
    fail("Spatial sketch is too large")
  }
  let pts = Map([])
  for (id, p) in plan.points {
    guard id > 0 && !pts.contains(id) && valid_spatial(p) else {
      fail("Invalid spatial point")
    }
    pts[id] = p
  }
  fn point(i : Int32) -> Vec raise {
    guard pts.get(i) is Some(p) else {
      fail("Missing spatial point " + i.to_string())
    }
    p
  }
  fn vector(p : Vec) -> Array[Double] {
    [p.x, p.y, p.z]
  }
  fn direction(p : Vec) -> Vec raise {
    guard p.length() > 1.0e-9 else { fail("Undefined direction") }
    p.unit()
  }
  fn residual(rule : Relation) -> Array[Double] raise {
    match rule {
      Offset(a, b, axis, d) => [coordinate(point(b).sub(point(a)), axis) - d]
      Length(a, b, d) => {
        guard d > 0 else { fail("Use a positive length") }
        [point(b).sub(point(a)).length() - d]
      }
      Angle(a, b, c, d) => {
        guard d > 0 && d < 180 else { fail("Use an interior angle") }
        let u = direction(point(a).sub(point(b)))
        let v = direction(point(c).sub(point(b)))
        [@math.atan2(u.cross(v).length(), u.dot(v)) - d * @math.PI / 180]
      }
      Coincident(a, b) => vector(point(a).sub(point(b)))
      Midpoint(p, a, b) =>
        vector(point(p).sub(point(a).add(point(b)).scale(0.5)))
      OnPlane(p, a, b, c) => {
        let o = point(a)
        let normal = direction(point(b).sub(o).cross(point(c).sub(o)))
        [normal.dot(point(p).sub(o))]
      }
      OnLine(p, a, b) =>
        vector(point(p).sub(point(a)).cross(direction(point(b).sub(point(a)))))
    }
  }
  let values = plan.free.mapi((i, k) => {
    guard plan.free.search_by(x => x == k) == Some(i) else {
      fail("Duplicate spatial variable")
    }
    coordinate(point(k.0), k.1)
  })
  let (freedom, redundant) = solve_rows(
    values,
    (j, n) => {
      let (id, axis) = plan.free[j]
      let p = pts[id]
      pts[id] = match axis {
        X => { ..p, x: n, }
        Y => { ..p, y: n, }
        Z => { ..p, z: n, }
      }
    },
    owners => {
      let out = []
      for i, rule in plan.rules {
        let row = residual(rule) catch {
          err => fail("#" + (i + 1).to_string() + " · " + err.to_string())
        }
        if owners is Some(ids) {
          for _ in row {
            ids.push(i + 1)
          }
        }
        out.append(row)
      }
      out
    },
    _ => false,
    i => plan.rules[i - 1] is Angle(_, _, _, _),
  )
  let points = plan.points.map(k => (k.0, pts[k.0]))
  guard points.all(k => valid_spatial(k.1)) else {
    fail("Invalid spatial solution")
  }
  let curve = match plan.rail {
    Interpolate(ids) => @nurbs.interpolate(ids.map(point)).0
    Rational(ids, degree, knots, weights) => {
      guard weights.length() == ids.length() else {
        fail("Provide a weight per pole")
      }
      @nurbs.curve(
        @nurbs.basis(degree, knots),
        ids.mapi((i, id) => { point: point(id), weight: weights[i], }),
      )
    }
  }
  { points, curve, freedom, redundant, }
}

///|
/// Change only the dimensional argument, retaining point IDs and direction.
///
/// ```mbt check
/// test {
///   let change : (@sketch.Relation, Double) -> @sketch.Relation raise = @sketch.Relation::with_value
///   ignore(change)
/// }
/// ```
pub fn Relation::with_value(rule : Relation, d : Double) -> Relation raise {
  match rule {
    Length(a, b, _) => Length(a, b, d)
    Offset(a, b, dir, _) => Offset(a, b, dir, d)
    Angle(a, b, c, _) => Angle(a, b, c, d)
    _ => fail("Select a dimensional path constraint")
  }
}
