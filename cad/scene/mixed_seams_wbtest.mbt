///|
// Two opposite crease signs meet at (0,0,8). All three supports
// have slope one. Their normal offsets move the common vertex by
// sqrt(2) d vertically without changing its plan coordinates.
fn mixed_stock(sign : Double, flip : Bool) -> Form raise {
  let faces : Array[@brep.InputFace] = []
  fn add(s : @brep.Surface, ps : Array[Vec], positive : Bool) {
    let ring = ps.mapi((i, p) => @brep.Curve::Line(p, ps[(i + 1) % ps.length()]))
    faces.push({
      entity: faces.length() + 1,
      surface: s,
      positive,
      loops: [ring],
    })
  }
  let floor = [
    v(-4, -2, 0),
    v(2, -2, 0),
    v(4, -2, 0),
    v(4, 0, 0),
    v(4, 2, 0),
    v(2, 2, 0),
    v(-4, 2, 0),
  ]
  let top = floor.map(p => v(p.x, p.y, 8 + sign * p.x.min(p.y.abs())))
  add(Plane(floor[0], v(0, 0, -1)), floor.rev(), true)
  for i, p in floor {
    let j = (i + 1) % floor.length()
    let q = floor[j]
    add(
      Plane(p, q.sub(p).cross(v(0, 0, 1)).unit()),
      [p, q, top[j], top[i]],
      true,
    )
  }
  let m = v(0, 0, 8)
  let basis = @nurbs.bezier(1)
  let roofs = [
    (1.0, 0.0, [top[0], top[1], m, top[5], top[6]]),
    (0, -1, [top[1], top[2], top[3], m]),
    (0, 1, [m, top[3], top[4], top[5]]),
  ]
  for (a, b, loop_) in (if flip { roofs.rev() } else { roofs }) {
    let grid = [-6.0, 6].map(x => {
      [-6.0, 6].map(y => @nurbs.Pole::{
        point: v(x, y, 8 + sign * (a * x + b * y)),
        weight: 1,
      })
    })
    let net = @nurbs.surface(basis, basis, grid)
    if flip && a == 1 {
      add(Spline(net.transpose()), loop_, false)
    } else {
      add(Spline(net), loop_, true)
    }
  }
  Imported(faces)
}

///|
test "mixed seams retain both valley and ridge at one shell junction" {
  for sign in [1.0, -1] {
    fn volume(d : Double) -> Double {
      let a = 4.0 - d
      let b = 2.0 - d
      4 * a * b * (8 - 2.0.sqrt() * d) +
      sign * (a * b * b - b * b * b / 3 - a * a * b)
    }
    for flip in [false, true] {
      let stock = mixed_stock(sign, flip)
      let base = boundary_for(stock)
      assert_true((base.properties().volume_mm3 - volume(0)).abs() < 1.0e-7)
      let key = base.catalog("part").faces[0]
      for d in [0.25, -0.25] {
        let form = Form::Finish("skin", key, Shell(d), stock)
        let wall = boundary_for(form)
        wall.validate()
        let target = (volume(0) - volume(d)).abs()
        assert_true((wall.properties().volume_mm3 - target).abs() < 1.0e-6)
        assert_eq(
          wall.vertices
          .filter(p => p.sub(v(0, 0, 8 - 2.0.sqrt() * d)).length() < 1.0e-7)
          .length(),
          1,
        )
        let back = decode_scene(import_step(exported([form])).stringify())
        assert_true(
          (boundary_for(back.objects[0].shape).properties().volume_mm3 - target).abs() <
          1.0e-6,
        )
      }
    }
  }
}

///|
// On the negative Y wing add 0.003(x+y)(x-4)y(y+2). This is zero on
// all four trims. Its Bezier support spans [-5,5] x [-3,3], less
// than the domains of the two planar neighbours.
test "mixed seams use the curved chart even when it comes second" {
  guard mixed_stock(1, false) is Imported(faces) else { fail("Missing faces") }
  let zs : Array[Array[Double]] = [
    [11.648, 7.758, 7.756, 5.81],
    [10.883, 9.123, 7.471, 3.335],
    [11.018, 8.988, 6.886, 5.36],
  ]
  let poles = zs.mapi((i, row) => {
    row.mapi((j, z) => @nurbs.Pole::{
      point: v(i.to_double() * 5 - 5, j.to_double() * 2 - 3, z),
      weight: 1,
    })
  })
  let net = @nurbs.surface(@nurbs.bezier(2), @nurbs.bezier(3), poles)
  faces[9] = { ..faces[9], surface: Spline(net), }
  let mut first = None
  for pass in 0..<2 {
    if pass == 1 {
      let a = faces[8]
      faces[8] = faces[9]
      faces[9] = a
    }
    let stock = Form::Imported(faces)
    let key = boundary_for(stock).catalog("part").faces[0]
    let wall = boundary_for(Finish("skin", key, Shell(0.25), stock))
    wall.validate()
    let vol = wall.properties().volume_mm3
    assert_true((vol - 51.52814).abs() < 0.0001)
    if first is Some(x) {
      assert_true((x - vol).abs() < 1.0e-7)
    }
    first = Some(vol)
  }
}

///|
// The two wings use different relief coefficients (0.003, 0.006).
// Extend the support to [-7,7]². Each of the existing trim lines is
// unchanged. The intersection outside the side planes need not fit.
test "mixed seams with unequal curved wings restrict traces to the stock" {
  guard mixed_stock(1, false) is Imported(faces) else { fail("Missing faces") }
  // Bernstein coefficients of x(x-4), y(y+2) and y²(y+2).
  let xx = [77.0, -49, 21]
  let yy = [35.0, -21, -35.0 / 3, 63]
  let yyy = [-245.0, 931.0 / 3, -1127.0 / 3, 441]
  for i in [9, 10] {
    let k = if i == 9 { 0.003 } else { 0.006 }
    let poles = xx.mapi((a, u) => {
      let x = a.to_double() * 7 - 7
      yy.mapi((b, _) => {
        let j = if i == 9 { b } else { 3 - b }
        let y = b.to_double() * 14 / 3 - 7
        let z = 8.0 -
          (if i == 9 { y } else { -y }) +
          k * (u * yy[j] + (x - 4) * yyy[j])
        @nurbs.Pole::{ point: v(x, y, z), weight: 1, }
      })
    })
    faces[i] = {
      ..faces[i],
      surface: Spline(@nurbs.surface(@nurbs.bezier(2), @nurbs.bezier(3), poles)),
    }
  }
  let stock = Form::Imported(faces)
  let key = boundary_for(stock).catalog("part").faces[0]
  for (d, expected) in [(0.25, 51.5333842287), (-0.25, 59.2625923972)] {
    let wall = boundary_for(Finish("skin", key, Shell(d), stock))
    wall.validate()
    assert_true((wall.properties().volume_mm3 - expected).abs() < 0.00001)
  }
}
