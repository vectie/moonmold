///|
// Bore the first roof before intersecting the second. At distances 0.4
// and 1.6 the moving bore touches the unit intersection internally and
// externally. The fixed bore never meets it.
fn drilled_roofs(
  d : Double,
  slant~ : Bool = false,
  slot~ : Bool = false,
  same~ : Bool = false,
) -> (Form, Form) raise {
  let (a, b) = window_pair(3, 0.08)
  let second = if same {
    @nurbs.surface(
      a.u,
      a.v,
      a.net.map(row => {
        row.map(p => {
          let q = p.point
          {
            ..p,
            point: { ..q, z: 11.92 + 0.03 * (q.x - 5) * (q.y - 4) - q.z, },
          }
        })
      }),
    )
  } else {
    b
  }
  fn bore(name : String, x : Double, y : Double, r : Double) -> Form {
    Move(@solid.v(x, y, -1), Feature(name, Cylinder(2 * r, 2 * r, 12, 32)))
  }
  let tool = if slot {
    Form::Move(
      @solid.v(5, 4, -1),
      Transform(
        @solid.rz(31),
        Move(@solid.v(d, -1.1, 0), Feature("thumb", Box(0.73, 2.2, 12))),
      ),
    )
  } else if slant {
    bore("thumb", 5 + 0.8 * d, 4 + 0.6 * d, 0.6)
  } else {
    bore("thumb", 5 + d, 4, 0.6)
  }
  let a = Form::Feature("dome", SplinePad(a))
  (Cut(a, [bore("fixed", 8, 6, 0.5), tool]), Feature("bowl", SplinePad(second)))
}

///|
fn recut_volume(body : @brep.Body, expected : Double) -> Unit raise {
  body.validate()
  assert_true((body.properties().volume_mm3 - expected).abs() < 1.0e-7)
  let m = body.mesh(density=24).topology()
  assert_eq(m.boundary_edges + m.nonmanifold_edges + m.orientation_errors, 0)
}

///|
test "recut split recovers the remaining face and both holes, rejects a lost pick" {
  let (a, b) = drilled_roofs(0.7)
  let original = Form::Common(a, b)
  let warm = compiled([original], None)
  let body = warm.exact.boundary(0)
  recut_volume(body, 262.42867580619685)
  let id = "part-0"
  let i = body.faces.search_by(f => f.sources.contains("dome/top")).unwrap()
  fn point(x : Double, y : Double) -> @solid.Vec {
    @solid.v(x + 5, y + 4, 6 + 0.015 * x * y - 0.04 * (x * x + y * y))
  }
  let saved = body.bind(id, Face, i, hint=point(4, -2))
  let lost = body.bind(id, Face, i, hint=point(1.55, 0.2))
  let (c, d) = drilled_roofs(1.6)
  let revised = Form::Common(c, d)
  let moved = compiled([revised], Some(warm))
  let split = moved.exact.boundary(0)
  recut_volume(split, 262.48629339586904)
  assert_true(split.faces.any(f => f.loops.length() == 3))
  assert_true(
    body
    .history(split, id)
    .any(e => e.change is Split && e.reference == saved.plain()),
  )
  let pick : @brep.Reference = @json.from_json(Json(saved))
  assert_true(split.binding(id, pick).1)
  assert_true(
    try {
      ignore(split.locate(id, lost))
      false
    } catch {
      _ => true
    },
  )
  let restored = compiled([original], Some(moved)).exact.boundary(0)
  assert_eq(Json(body), Json(restored))
  assert_eq(restored.locate(id, lost), i)
}

///|
test "recut off-axis tangent on a cylindrical wall closes in both charts and STEP" {
  let (a, b) = drilled_roofs(0.4, slant=true)
  let form = Form::Common(a, b)
  let read = decode_scene(import_step(exported([form])).stringify())
  recut_volume(boundary_for(read.objects[0].shape), 262.4361324656151)
  recut_volume(boundary_for(Join([a, b])), 583.5946983129843)
  for form in [Form::Cut(a, [b]), Cut(b, [a])] {
    let live = compiled([form], None)
    guard live.exact.values[live.exact.roots[0]] is Err(reason) else {
      fail("Pinched solid")
    }
    assert_true(reason.contains("Nonmanifold vertex"), msg=reason)
  }
}

///|
test "recut oblique slot and fully shared stock walls" {
  let (a, b) = drilled_roofs(0.7, slot=true)
  let d = 0.7
  let loss = 0.08 *
    (3 * @math.acos(d) - d * (5 - 2 * d * d) * (1.0 - d * d).sqrt()) /
    6
  let complement = 162.74774703947693 - loss
  recut_volume(boundary_for(Cut(a, [b])), complement)
  let (stock, tool) = drilled_roofs(1, slot=true)
  let touch = boundary_for(Common(stock, tool))
  let angle = 31.0 * @math.PI / 180
  let p = @solid.v(
    5 + @math.cos(angle),
    4 + @math.sin(angle),
    5.96 + 0.015 * @math.cos(angle) * @math.sin(angle),
  )
  assert_eq(touch.vertices.filter(q => q.sub(p).length() < 1.0e-7).length(), 1)
  recut_volume(touch, 259.6446369599695)
  let (c, e) = drilled_roofs(0.7, same=true)
  recut_volume(boundary_for(Common(e, c)), 425.05075913953016)
  recut_volume(boundary_for(Join([c, e])), 517.422970035331)
}
