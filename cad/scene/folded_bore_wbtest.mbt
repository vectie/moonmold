///|
// Cubic profile X = -1 + 5t²/4, Z = t + t³/4 on [-1,1].
// Mirror it through the YZ plane and reverse the section direction.
fn cubic_fold(right : Bool) -> Form raise {
  let k = if right { -1.0 } else { 1.0 }
  let rows = [0.0, 4].map(y => {
    let controls = [
      (0.25, -1.25),
      (-17.0 / 12, -1.0 / 12),
      (-17.0 / 12, 1.0 / 12),
      (0.25, 1.25),
    ]
    let points = controls.map(p => @nurbs.Pole::{
      point: v(k * p.0, y, k * p.1),
      weight: 1,
    })
    [
      @nurbs.curve(@nurbs.bezier(3), points),
      sheet_line(points[3].point, points[0].point),
    ]
  })
  Feature(
    if right {
      "west"
    } else {
      "east"
    },
    Freeform(Through([0, 1], rows, [])),
  )
}

///|
fn folded_bore(x : Double) -> Form {
  Transform(
    {
      origin: v(x, 1.94, -1.92),
      x: v(1, 0, 0),
      y: v(0, 0.96, -0.28),
      z: v(0, 0.28, 0.96),
    },
    Feature("cross", Cylinder(0.3, 0.3, 4, 32)),
  )
}

///|
test "an inclined bore touches both branches of a cubic fold before or after common" {
  let a = cubic_fold(false)
  let b = Form::Move(v(-1.2, 1, 0), cubic_fold(true))
  let tool = folded_bore(-0.75)
  let drilled = Form::Cut(a, [tool])
  let common = Form::Common(drilled, b)
  let expected = 1.8286081259120335
  let h = 0.32.sqrt() * 1.08
  for form in [common, Common(b, drilled), Cut(Common(a, b), [tool])] {
    let body = boundary_for(form)
    recut_volume(body, expected)
    for z in [h, -h] {
      let p = v(-0.6, 2.5 + z * 0.28 / 0.96, z)
      assert_eq(
        body.vertices.filter(q => q.sub(p).length() < 1.0e-7).length(),
        1,
      )
    }
  }
  let read = decode_scene(import_step(exported([common])).stringify())
  recut_volume(boundary_for(read.objects[0].shape), expected)
}

///|
test "two isolated contacts on a rational wall separate islands and expose a pinched cut" {
  let a = Form::Cut(folded_stock(false), [folded_bore(-0.45)])
  let b = Form::Move(v(-1.2, 1, 0), folded_stock(true))
  recut_volume(boundary_for(Common(a, b)), 2.5878756734168107)
  recut_volume(boundary_for(Join([a, b])), 20.130757254097027)
  let live = compiled([Cut(a, [b])], None)
  guard live.exact.values[live.exact.roots[0]] is Err(reason) else {
    fail("Pinched solid")
  }
  assert_true(reason.contains("Nonmanifold vertex"), msg=reason)
}

///|
test "move a bore through two folded branches and restore a selected face" {
  let a = folded_stock(false)
  let b = Form::Move(v(-1.2, 1, 0), folded_stock(true))
  fn form(x : Double) -> Form {
    Common(Cut(a, [folded_bore(x)]), b)
  }
  let first = compiled([form(-0.75)], None)
  let original = first.exact.boundary(0)
  let p = v(-0.8, 1.6, 0.6)
  let mut saved = None
  for i, f in original.faces {
    if f.sources.any(s => s.has_prefix("east/wall/0")) {
      let key = original.bind("lens", Face, i, hint=p)
      if key.witness is Some(w) && w.point.sub(p).length() < 1.0e-7 {
        saved = Some(key)
      }
    }
  }
  guard saved is Some(key) else { fail("Missing original pick") }
  let pick : @brep.Reference = @json.from_json(Json(key))
  let mut model = first
  for
    (x, expected) in [
      (-0.749, 2.587700492809813),
      (-0.751, 2.5880514879830976),
      (-0.75, 2.5878756734168107),
    ] {
    model = compiled([form(x)], Some(model))
    let body = model.exact.boundary(0)
    recut_volume(body, expected)
    let i = body.locate("lens", pick)
    assert_true(body.faces[i].sources.any(s => s.has_prefix("east/wall/0")))
  }
  assert_eq(Json(original), Json(model.exact.boundary(0)))
  let read = decode_scene(import_step(exported([form(-0.75)])).stringify())
  let reopened = boundary_for(read.objects[0].shape)
  let m = reopened.mesh(density=48).topology()
  assert_eq(m.boundary_edges + m.nonmanifold_edges + m.orientation_errors, 0)
}
