///|
#cfg(target="native")
test "quartic loops merge through an interior saddle without a nonmanifold cut" {
  let scene = decode_scene(
    @fs.read_file_to_string("fixtures/kernel/saddle.scene.json"),
  )
  guard scene.objects[0].shape is Common(a, b) else {
    fail("Expected two pads")
  }
  for
    (form, volume) in [
      (Form::Common(a, b), 539.5932316369658),
      (Common(b, a), 539.5932316369658),
      (Join([a, b]), 580.4067683630342),
    ] {
    recut_volume(boundary_for(form), volume)
    let read = decode_scene(import_step(exported([form])).stringify())
    recut_volume(boundary_for(read.objects[0].shape), volume)
  }
  let live = compiled([Cut(b, [a])], None)
  guard live.exact.values[live.exact.roots[0]] is Err(reason) else {
    fail("Pinched neck")
  }
  assert_true(reason.contains("Nonmanifold vertex"), msg=reason)
}

///|
test "inclined bore tangent to the outside of the stock pinches both regular and knot spans" {
  let c = (1.0 - 0.36 * 0.36).sqrt()
  for spin in [0.0, 37] {
    let tool = Form::Transform(
      {
        origin: v(-0.85, 3.22, -2 * c),
        x: v(1, 0, 0),
        y: v(0, c, 0.36),
        z: v(0, -0.36, c),
      },
      Transform(@solid.rz(spin), Feature("drill", Cylinder(0.3, 0.3, 4, 32))),
    )
    for stock in [folded_stock(false), cubic_fold(false)] {
      let live = compiled([Cut(stock, [tool])], None)
      guard live.exact.values[live.exact.roots[0]] is Err(reason) else {
        fail("Pinched stock")
      }
      assert_true(
        reason.contains("Nonmanifold vertex at saddle contact"),
        msg=reason,
      )
      let message = try {
        ignore(live.surface(0, "lens"))
        "Unexpected display fallback"
      } catch {
        err => detail(err)
      }
      assert_eq(message, reason)
    }
  }
}

///|
fn crossed_pad(cx : Double, cy : Double, k : Double) -> Form raise {
  let b = @nurbs.bezier(2)
  let points = [0.0, 5, 10].map(x => {
    [0.0, 4, 8].map(y => @nurbs.Pole::{
      point: v(x, y, 6 + k * (x - cx) * (y - cy)),
      weight: 1,
    })
  })
  Feature(
    if k > 0 {
      "north"
    } else {
      "south"
    },
    SplinePad(@nurbs.surface(b, b, points)),
  )
}

///|
test "four-way roof junction stays closed on a move and distinguishes a pinched difference" {
  let mut previous = None
  for (x, y) in [(5.0, 4.0), (3.75, 4.9), (5, 4)] {
    let a = crossed_pad(x, y, 0.04)
    let b = crossed_pad(x, y, -0.04)
    let common = Form::Common(a, b)
    let forms = [common, Common(b, a), Join([a, b]), Cut(a, [b])]
    let live = compiled(forms, previous)
    previous = Some(live)
    let delta = 0.01 *
      (x * x + (10 - x) * (10 - x)) *
      (y * y + (8 - y) * (8 - y))
    for i in 0..<3 {
      let body = live.exact.boundary(i)
      let expected = if i == 2 { 480.0 + delta } else { 480.0 - delta }
      recut_volume(body, expected)
      assert_eq(
        body.vertices.filter(p => p.sub(v(x, y, 6)).length() < 1.0e-8).length(),
        1,
      )
    }
    guard live.exact.values[live.exact.roots[3]] is Err(reason) else {
      fail("Pinched difference")
    }
    assert_true(reason.contains("Nonmanifold vertex"), msg=reason)
    let read = decode_scene(import_step(exported([common])).stringify())
    recut_volume(boundary_for(read.objects[0].shape), 480.0 - delta)
  }
}
