///|
// One continuous quartic wall, extruded and bowed along Y.
// X = 2 - (Z² - 1)²/4 + k(3Z - Z³)/2 - 0.15t² + 0.025t³,
// t = |Y - 2| from the natural cubic through the three stations.
// Both crowns project to (2, 2) when k = 0.
fn twin_crowns(k : Double) -> Form raise {
  let rows = [0.0, 2, 4].map(y => {
    let squares = [9.0, -15, 59.0 / 3, -15, 9]
    let lift = [-1.0, 3.5, 0, -3.5, 1]
    let poles = squares.mapi((i, r) => {
      let x = 2.0 - r / 4 + k * lift[i] - (y - 2) * (y - 2) / 10
      @nurbs.Pole::{ point: v(x, y, 2 - i.to_double()), weight: 1, }
    })
    let curve = @nurbs.curve(@nurbs.bezier(4), poles)
    let l = v(-1, y, -2)
    let h = v(-1, y, 2)
    [
      curve,
      sheet_line(poles[4].point, l),
      sheet_line(l, h),
      sheet_line(h, poles[0].point),
    ]
  })
  Feature("crowns", Freeform(Through([0, 0.5, 1], rows, [])))
}

///|
fn crown_tool(x : Double) -> Form {
  Move(v(x, -1, -3), Feature("blade", Box(2, 6, 6)))
}

///|
// Integrate the height between the blade and each half of the wall.
// At fixed z integrate the two symmetric cubic spans up to contact.
fn crown_loss(k : Double, height : Double, side : Double) -> Double {
  let mut volume = 0.0
  for i in 0..<50000 {
    let z = side * (i.to_double() + 0.5) / 25000
    let d = 2.0 -
      (z * z - 1) * (z * z - 1) / 4 +
      k * (3 * z - z * z * z) / 2 -
      height
    if d > 0 {
      let mut a = 0.0
      let mut b = 2.0
      for _ in 0..<40 {
        let t = (a + b) / 2
        if t * t * (0.15 - 0.025 * t) < d {
          a = t
        } else {
          b = t
        }
      }
      volume += 2 * a * (d - a * a * (0.05 - 0.00625 * a))
    }
  }
  volume / 25000
}

///|
test "one crown crosses tangency while the other retains its dual chart choice" {
  let tool = crown_tool(1.92)
  let first = material_regions(
    Json(Form::TrimMaterial(twin_crowns(0), tool, [])),
  )
  let picks = first.map(r => @brep.MaterialChoice::{
    faces: r.faces,
    remove: r.body.properties().centroid_mm.z > 0,
  })
  assert_eq(picks.length(), 2)
  let mut previous = None
  let mut original = ""
  for k in [0.0, 0.04, 0.08, 0.1, 0.0] {
    let stock = twin_crowns(k)
    let draft = Form::TrimMaterial(stock, tool, picks.rev())
    let cells = material_regions(Json(draft))
    assert_eq(cells.length(), if k < 0.08 { 2 } else { 1 })
    let confirmed = cells.map(r => {
      guard r.previous is Some(choice) else { fail("Lost branch") }
      let m = r.body.properties()
      assert_eq(choice.remove, m.centroid_mm.z > 0)
      let loss = crown_loss(k, 1.92, if choice.remove { 1 } else { -1 })
      assert_true((m.volume_mm3 - loss).abs() < 1.0e-7)
      choice
    })
    if cells.length() == 1 {
      let stale = compiled([draft], previous)
      guard stale.exact.values[stale.exact.roots[0]] is Err(why) else {
        fail("Expected a lost region")
      }
      assert_true(why.contains("Material regions changed"), msg=why)
      previous = Some(stale)
    }
    let form : Form = @json.from_json(
      Json(Form::TrimMaterial(stock, tool, confirmed)),
    )
    let live = compiled([form], previous)
    previous = Some(live)
    let body = live.exact.boundary(0)
    let volume = 592.0 / 15 - crown_loss(k, 1.92, 1)
    recut_volume(body, volume)
    let mut moment = 6.4 * k
    for cell in cells {
      let q = cell.body.properties()
      if q.centroid_mm.z > 0 {
        moment -= q.centroid_mm.z * q.volume_mm3
      }
    }
    assert_true(
      (body.properties().centroid_mm.z * volume - moment).abs() < 1.0e-7,
    )
    if k == 0 {
      let bytes = exported([form])
      if original == "" {
        original = bytes
      } else {
        assert_eq(bytes, original)
      }
    }
    if k == 0.08 {
      let read = decode_scene(import_step(exported([form])).stringify())
      recut_volume(boundary_for(read.objects[0].shape), volume)
    }
  }
}

///|
// A rational 270-degree return. Every vertical ray near the open
// ends meets both branches of the very same two spline walls.
fn return_band() -> Form raise {
  let basis = @nurbs.basis(2, [
    0,
    0,
    0,
    1.0 / 3,
    1.0 / 3,
    2.0 / 3,
    2.0 / 3,
    1,
    1,
    1,
  ])
  let path = [(1.0, -1.0), (0, -2), (-1, -1), (-2, 0), (-1, 1), (0, 2), (1, 1)]
  let rows = [0.0, 4].map(y => {
    fn arc(r : Double) {
      path.mapi((i, p) => @nurbs.Pole::{
        point: v(p.0 * r * 0.5.sqrt(), y, p.1 * r * 0.5.sqrt()),
        weight: if i % 2 == 0 {
          1.0
        } else {
          0.5.sqrt()
        },
      })
    }
    let a = arc(2)
    let b = arc(1).rev()
    [
      @nurbs.curve(basis, a),
      sheet_line(a[6].point, b[0].point),
      @nurbs.curve(basis, b),
      sheet_line(b[6].point, a[0].point),
    ]
  })
  Feature("spring", Freeform(Through([0, 1], rows, [])))
}

///|
fn end_area(x : Double, r : Double) -> Double {
  r * r * @math.PI / 8 -
  (x * (r * r - x * x).sqrt() + r * r * @math.asin(x / r) - x * x) / 2
}

///|
test "trim either end of the same folded wall without changing the opposite end" {
  let shape = return_band()
  let stock = boundary_for(shape)
  let original = 9.0 * @math.PI
  recut_volume(stock, original)
  let cells = stock.material_regions(boundary_for(crown_tool(0.3)))
  assert_eq(cells.length(), 2)
  let choices = cells.map(c => @brep.MaterialChoice::{
    faces: c.faces,
    remove: c.body.properties().centroid_mm.z > 0,
  })
  for x in [0.3, 0.25, 0.35] {
    let tool = crown_tool(x)
    let lost = 4.0 * (end_area(x, 2) - end_area(x, 1))
    for i in 0..<4 {
      let selected = choices.mapi((j, c) => {
        ..c,
        remove: (i & (1 << j)) != 0,
      })
      let form = Form::TrimMaterial(shape, tool, selected)
      let body = boundary_for(form)
      let expected = original -
        selected.filter(c => c.remove).length().to_double() * lost
      recut_volume(body, expected)
      if i == 1 || i == 2 {
        let j = i - 1
        assert_true((body.properties().centroid_mm.z < 0) == choices[j].remove)
      }
      if i == 1 && x == 0.3 {
        let read = decode_scene(import_step(exported([form])).stringify())
        recut_volume(boundary_for(read.objects[0].shape), expected)
      }
    }
  }
}

///|
test "a rotated return keeps both support charts and rejects a mixed witness" {
  let a = return_band()
  let b = crown_tool(0.3)
  let rows = material_regions(Json(Form::TrimMaterial(a, b, [])))
  let picks = rows.mapi((i, r) => @brep.MaterialChoice::{
    faces: r.faces,
    remove: i == 0,
  })
  let frame = @solid.Frame::{
    origin: v(-2, 8, 6),
    x: v(0, 1, 0),
    y: v(-0.8, 0, 0.6),
    z: v(0.6, 0, 0.8),
  }
  let stock = Form::Transform(frame, a)
  let tool = Form::Transform(frame, b)
  let changed = Form::TrimMaterial(stock, tool, picks.rev())
  let m = boundary_for(changed).properties()
  let original = boundary_for(TrimMaterial(a, b, picks)).properties()
  assert_true((m.volume_mm3 - original.volume_mm3).abs() < 1.0e-8)
  assert_true(
    m.centroid_mm.sub(frame.point(original.centroid_mm)).length() < 1.0e-8,
  )
  let hybrid = picks[0].faces.filter(f => !f.tool) +
    picks[1].faces.filter(f => f.tool)
  let bad = @brep.MaterialChoice::{ faces: hybrid, remove: true, }
  for invalid in [[picks[0], picks[0]], [bad, picks[1]], [picks[0]]] {
    let op = Form::TrimMaterial(a, b, invalid)
    let live = compiled([op], None)
    guard live.exact.values[live.exact.roots[0]] is Err(why) else {
      fail("Wrong branch")
    }
    assert_true(why.contains("Material regions changed"), msg=why)
  }
}

///|
test "a moving drill seam changes the number of faces but preserves a notch" {
  let stock = return_band()
  fn drill(x : Double, angle : Double) -> Form {
    Transform(
      { ..@solid.rz(angle), origin: v(x, 2, -3), },
      Feature("drill", Cylinder(0.36, 0.36, 6, 48)),
    )
  }
  let cells = material_regions(
    Json(Form::TrimMaterial(stock, drill(1.4, 0), [])),
  )
  assert_eq(cells.length(), 2)
  let choices = cells.map(c => {
    assert_eq(c.faces.length(), 3)
    assert_true(
      c.faces.any(f => f.tool && f.sources.length() == 2 && f.wires == 1),
    )
    @brep.MaterialChoice::{
      faces: c.faces,
      remove: c.body.properties().centroid_mm.z > 0,
    }
  })
  for angle in [90.0, 155, 180, 270] {
    let form = Form::TrimMaterial(stock, drill(1.4, angle), choices.rev())
    let body = boundary_for(form)
    recut_volume(body, 28.26538493)
    assert_true(body.properties().centroid_mm.z < 0)
    if angle == 90 {
      let rows = material_regions(Json(form))
      assert_true(
        rows.all(r => r.previous is Some(_) && r.body.faces.length() == 5),
      )
    }
  }
  // A change to a closed bore is a real change of boundary.
  let bore = material_regions(
    Json(Form::TrimMaterial(stock, drill(1.1, 0), choices)),
  )
  assert_eq(bore.length(), 2)
  assert_true(
    bore.all(r => r.previous is None && r.faces.any(f => f.tool && f.wires == 2)),
  )
}

///|
test "a reopened cylinder keeps the cut on the same end in either operand" {
  fn reopen(shape : Form) -> Form raise {
    decode_scene(import_step(exported([shape])).stringify()).objects[0].shape
  }
  let band = reopen(return_band())
  let shaft = reopen(Cylinder(0.36, 0.36, 6, 48))
  for barrel_first in [true, false] {
    fn cut(angle : Double, choices : Array[@brep.MaterialChoice]) -> Form {
      let placed = Form::Transform(
        { ..@solid.rz(angle), origin: v(1.4, 2, -3), },
        shaft,
      )
      if barrel_first {
        TrimMaterial(placed, band, choices)
      } else {
        TrimMaterial(band, placed, choices)
      }
    }
    let choices = material_regions(Json(cut(0, []))).map(c => @brep.MaterialChoice::{
      faces: c.faces,
      remove: c.body.properties().centroid_mm.z > 0,
    })
    assert_eq(choices.length(), 2)
    let revised = cut(90, choices)
    let expected = if barrel_first { 0.60177664 } else { 28.26538493 }
    let body = boundary_for(revised)
    recut_volume(body, expected)
    assert_true(body.properties().centroid_mm.z < 0)
    recut_volume(boundary_for(reopen(revised)), expected)
  }
}
