///|
test "normal thickness is measured orthogonal to inclined and doubly curved sheets" {
  let b = @nurbs.bezier(1)
  let ramp = @nurbs.surface(
    b,
    b,
    [0.0, 10].map(x => {
      [0.0, 8].map(y => { point: @solid.v(x, y, 2 + x * 0.75), weight: 1, })
    }),
  )
  guard roof(4, 1) is Feature(_, SplinePad(s)) else { fail("Missing crown") }
  assert_true(
    (boundary_for(Thicken(ramp, 2)).properties().volume_mm3 - 160).abs() <
    1.0e-8,
  )
  for (net, d) in [(ramp, 2.0), (ramp, -2), (s, 0.5), (s, -0.5)] {
    let form = Form::Feature("cover", Freeform(NormalSkin(net, d, 0.001)))
    let body = boundary_for(form)
    body.validate()
    let props = body.properties()
    if net == ramp {
      assert_true((props.volume_mm3 - 200).abs() < 1.0e-8)
    }
    guard body.faces[if d > 0 { 1 } else { 0 }].surface is Spline(q) else {
      fail("Missing offset")
    }
    for i in 0..<=17 {
      for j in 0..<=15 {
        let u = i.to_double() / 17
        let t = j.to_double() / 15
        let f = net.at(u, t)
        assert_true(
          q.at(u, t).point.sub(f.point).sub(f.normal().scale(d)).length() <
          0.001,
        )
      }
    }
    let mesh = body.mesh(density=12).topology()
    assert_eq(
      mesh.boundary_edges + mesh.orientation_errors + mesh.nonmanifold_edges,
      0,
    )
    let restored = decode_scene(import_step(exported([form])).stringify())
    let vol = boundary_for(restored.objects[0].shape).properties().volume_mm3
    assert_true((vol - props.volume_mm3).abs() < 1.0e-7)
  }
}

///|
test "parallel shell retrims a clipped crown and preserves planar opening" {
  let crown = roof(9, 1)
  for
    stock in [
      Common(crown, Feature("clip", Box(10, 8, 3))),
      crown,
      Feature("crown", Box(10, 8, 3)),
    ] {
    let b = boundary_for(stock)
    let pick = b.catalog("part").faces[b.faces
      .search_by(f => f.sources.contains("crown/bottom"))
      .unwrap()]
    let d = if stock is Feature(_, Box(_, _, _)) { -0.5 } else { 0.5 }
    let shape = Form::Finish("skin", pick, Shell(d), stock)
    let wall = boundary_for(shape)
    wall.validate()
    let volume = wall.properties().volume_mm3
    assert_true(volume > 0 && volume < b.properties().volume_mm3)
    if d < 0 {
      assert_true((volume - (11 * 9 * 3.5 - 240)).abs() < 1.0e-7)
    }
    let mesh = wall.mesh(density=14).topology()
    assert_eq(
      mesh.boundary_edges + mesh.orientation_errors + mesh.nonmanifold_edges,
      0,
    )
    let back = decode_scene(import_step(exported([shape])).stringify())
    let after = boundary_for(back.objects[0].shape)
    assert_true((after.properties().volume_mm3 - volume).abs() < 1.0e-6)
  }
}

///|
test "parallel sleeve reuses two named ends and preserves the bore on edit" {
  let mut old = None
  for r in [3.0, 4] {
    let stock = Form::Feature(
      "grip",
      Freeform(
        Through(
          [0, 0.5, 1],
          [oval_section(0, r), oval_section(5, r), oval_section(10, r)],
          [],
        ),
      ),
    )
    let b = boundary_for(stock)
    let names = b.catalog("part")
    fn cap(id : String) -> @brep.Reference {
      names.faces[b.faces
      .search_by(f => f.sources.contains("grip/" + id))
      .unwrap()]
    }
    let wall = Form::Finish(
      "wall",
      cap("start"),
      ThroughShell(cap("end"), 0.5, 0.0001),
      stock,
    )
    let live = compiled([wall], old)
    let result = check_construction(wall)
    assert_true(
      (result.properties().volume_mm3 - 10 * @math.PI * (r - 0.25)).abs() < 0.01,
    )
    assert_eq(Json(live.exact.boundary(0)), Json(result))
    old = Some(live)
  }
}

///|
// Each cubic shoulder has a horizontal tangent at the recess.
fn grip_section(
  z : Double,
  y : Double,
  lower? : Double,
) -> Array[@nurbs.Curve] raise {
  let arcs = oval_section(z, 8)
  fn side(i : Int32, x : Double) -> @nurbs.Curve raise {
    let c = arcs[i]
    @nurbs.curve(
      c.basis,
      c.poles.map(p => { ..p, point: p.point.add(v(x, 0, 0)), }),
    )
  }
  fn shoulder(x : Double, h : Double, mid : Double) -> @nurbs.Curve raise {
    let points = [
      v(x, h, z),
      v(2 * x / 3, h, z),
      v(x / 3, mid, z),
      v(0, mid, z),
    ]
    let row = if x * h < 0 { points.rev() } else { points }
    @nurbs.curve(@nurbs.bezier(3), row.map(point => { point, weight: 1, }))
  }
  [
    side(3, 20),
    side(0, 20),
    shoulder(20, 8, y),
    shoulder(-20, 8, y),
    side(1, -20),
    side(2, -20),
  ] +
  (if lower is Some(b) {
    [shoulder(-20, -8, b), shoulder(20, -8, b)]
  } else {
    [sheet_line(v(-20, -8, z), v(20, -8, z))]
  })
}

///|
fn open_grip(stock : Form, d : Double, tol : Double) -> Form raise {
  let body = boundary_for(stock)
  let names = body.catalog("part")
  fn cap(id : String) -> @brep.Reference {
    names.faces[body.faces
    .search_by(f => f.sources.contains("handle/" + id))
    .unwrap()]
  }
  Finish("hollow", cap("start"), ThroughShell(cap("end"), d, tol), stock)
}

///|
// The bottom stays at y=-8. At z=50 the facing normals meet at
// half the gap, away from the radius-eight end arcs.
test "guided sleeve detects first contact and recomputes after moving the guide" {
  fn handle(y : Double, d : Double) -> Form raise {
    let ts = [0.0, 0.5, 1]
    let rows = [grip_section(0, 8), grip_section(50, y), grip_section(100, 8)]
    let guides = rows[0].mapi((i, c) => {
      if i == 3 {
        @nurbs.spline(ts, rows.map(r => r[i].at(0).point))
      } else {
        sheet_line(c.at(0).point, rows[2][i].at(0).point)
      }
    })
    let stock = Form::Feature("handle", Freeform(Through(ts, rows, guides)))
    open_grip(stock, d, 0.005)
  }
  let prior = compiled([handle(2, 4.99)], None)
  for d in [5.0, 5.001, 5.01] {
    let message = try {
      ignore(boundary_for(handle(2, d)))
      "accepted touching inner walls"
    } catch {
      e => e.to_string()
    }
    assert_true(
      message.contains("hollow/inner/handle/wall/2") &&
      message.contains("hollow/inner/handle/wall/6"),
      msg=message,
    )
  }
  let repaired = handle(3, 5.01)
  let next = compiled([repaired], Some(prior))
  let fresh = boundary_for(repaired)
  fresh.validate()
  assert_eq(Json(next.exact.boundary(0)), Json(fresh))
  assert_eq(fresh.faces.length(), 28)
}

///|
// At x=0 let the top and bottom leave the narrow end with slopes
// p and -1. The lower inner edge is (y,z)=(-h/2+t,t), t=d/sqrt(2).
// The upper ribbon is y=h/2-z/p and reaches beyond z=t when p>1.
// Thus first contact is h=t(1+1/p), before the inner walls touch.
test "sleeve ribbons separate near misses from contact at either opening" {
  let d = 1.0
  let p = 1.1
  let limit = d / 2.0.sqrt() * (1 + 1 / p)
  fn shape(h : Double, flip : Bool, scaled : Bool) -> Form raise {
    let rows = [0.0, 6].map(z => {
      let t = if flip { 6.0 - z } else { z }
      let curves = grip_section(z, h / 2 + p * t, lower=-h / 2 - t)
      if scaled {
        // Unequal homogeneous scales retime only the radial seams.
        curves.mapi((i, c) => {
          let k = if i % 2 == 0 { 4.0 } else { 0.25 }
          @nurbs.curve(
            c.basis,
            c.poles.map(q => { ..q, weight: q.weight * k, }),
          )
        })
      } else {
        curves
      }
    })
    open_grip(Feature("handle", Freeform(Through([0, 1], rows, []))), d, 0.06)
  }
  let mut volume = None
  for (flip, scaled) in [(false, false), (true, true)] {
    let clear = boundary_for(shape(limit + 0.000001, flip, scaled))
    clear.validate()
    let actual = clear.properties().volume_mm3
    if volume is Some(v) {
      assert_true((actual - v).abs() < 1.0e-7)
    }
    volume = Some(actual)
    for h in [limit, limit - 0.001] {
      let message = try {
        ignore(boundary_for(shape(h, flip, scaled)))
        "accepted an intersecting rim"
      } catch {
        e => e.to_string()
      }
      let rim = if flip {
        "hollow/end/handle/wall/2"
      } else {
        "hollow/start/handle/wall/2"
      }
      assert_true(
        message.contains(rim) && message.contains("hollow/inner/handle/wall/6"),
        msg=message,
      )
    }
  }
}
