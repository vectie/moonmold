///|
fn named_apertures() -> Array[@brep.SheetLoop] raise {
  let oval = oval_section(0, 0.11).map(c => {
    c.placed(@solid.translation(v(0.31, 0.5, 0)))
  })
  let a = [v(0.58, 0.33, 0), v(0.8, 0.4, 0), v(0.76, 0.7, 0), v(0.6, 0.62, 0)]
  [
    { name: "vent", outer: false, edges: oval, },
    {
      name: "drain",
      outer: false,
      edges: a.mapi((i, p) => sheet_line(p, a[(i + 1) % 4])),
    },
  ]
}

///|
test "trim a bicubic network across knot lines and retain its named walls through STEP" {
  let knots = [0.0, 0.5, 1]
  fn roof(h : Double) -> @brep.Sheet raise {
    fn p(i : Int32, j : Int32) -> Vec {
      v(
        knots[i] * 48,
        knots[j] * 30,
        if i == 1 {
          if j == 1 {
            h
          } else {
            8
          }
        } else {
          6
        },
      )
    }
    let rows = knots.mapi((i, _) => {
      @nurbs.spline(knots, knots.mapi((j, _) => p(i, j)))
    })
    let guides = knots.mapi((j, _) => {
      @nurbs.spline(knots, knots.mapi((i, _) => p(i, j)))
    })
    Bound(Network(knots, rows, knots, guides), named_apertures())
  }
  let selected = roof(9)
  let source = Json(selected).stringify()
  guard inspect_sheet(source)
    is {
      "schema": "moonmold.sheet-face.v1",
      "face": { "loops": [_, _, _], .. },
      ..
    } else {
    fail("Missing open boundary")
  }
  let mut bytes = ""
  let mut cache = None
  for sheet in [selected, Restore(roof(8), "vent"), selected] {
    let form = Form::Feature("cover", Freeform(SheetSkin(sheet, 1.2, 0.005)))
    let body = check_construction(form)
    let volume = body.properties().volume_mm3
    let live = compiled([form], cache)
    recut_volume(live.exact.boundary(0), volume)
    cache = Some(live)
    assert_true(body.faces.any(f => f.sources.contains("cover/loop/drain/0")))
    if sheet == selected {
      assert_true(body.faces.any(f => f.sources.contains("cover/loop/vent/0")))
      let next = exported([form])
      if bytes == "" {
        bytes = next
      } else {
        assert_eq(next, bytes)
      }
    } else {
      assert_false(body.faces.any(f => f.sources.contains("cover/loop/vent/0")))
    }
  }
}

///|
test "sew two perforated sheet caps to the same four named inner walls" {
  let points = [
    v(0.25, 0.25, 0),
    v(0.75, 0.25, 0),
    v(0.75, 0.75, 0),
    v(0.25, 0.75, 0),
  ]
  let hole = @brep.SheetLoop::{
    name: "window",
    outer: false,
    edges: points.mapi((i, p) => sheet_line(p, points[(i + 1) % 4])),
  }
  fn cap(z : Double) -> @brep.Sheet raise {
    Bound(Extrude(sheet_line(v(0, 0, z), v(0, 8, z)), v(10, 0, 0)), [hole])
  }
  let sheets : Array[(String, @brep.Sheet, Bool)] = [
    ("bottom", cap(0), false),
    ("top", cap(2), true),
  ]
  for
    (tag, path, positive) in [
      ("inner", points, true),
      ("outer", [v(0, 0, 0), v(1, 0, 0), v(1, 1, 0), v(0, 1, 0)], false),
    ] {
    let corners = path.map(p => v(p.x * 10, p.y * 8, 0))
    for i, p in corners {
      let line = sheet_line(p, corners[(i + 1) % 4])
      sheets.push((tag + i.to_string(), Extrude(line, v(0, 0, 2)), positive))
    }
  }
  let body = check_construction(Freeform(Sewn(sheets)))
  recut_volume(body, 120)
}
