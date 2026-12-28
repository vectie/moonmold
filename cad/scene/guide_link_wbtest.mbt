///|
fn guided_block(bow~ : Double = 0) -> Form raise {
  let rows = [0.0, 6, 12].map(z => {
    let x = if z == 6 { bow } else { 0.0 }
    closed_polygon([v(x, 0, z), v(x + 4, 0, z), v(x + 4, 3, z), v(x, 3, z)])
  })
  let guides = rows[0].mapi((i, c) => {
    if bow == 0 {
      sheet_line(c.at(0).point, rows[2][i].at(0).point)
    } else {
      @nurbs.spline([0, 0.5, 1], rows.map(row => row[i].at(0).point))
    }
  })
  Feature("loft", Freeform(Through([0, 0.5, 1], rows, guides)))
}

///|
fn link_item(id : String, shape : Form) -> Component {
  { id, shape, material: "steel", rgb: 4, presentation_only: false, }
}

///|
fn block_links() -> Array[GuideLink] raise {
  let b = boundary_for(Feature("base", Box(4, 2, 12)))
  let names = b.catalog("plate")
  [0.0, 4].mapi((i, x) => {
    let p = v(x, 2, 0)
    let q = v(x, 2, 12)
    let start = b.vertices.search_by(a => a == p).unwrap()
    let k = b.edges
      .search_by(e => {
        let a = b.vertices[e.start]
        let c = b.vertices[e.end]
        (a == p && c == q) || (a == q && c == p)
      })
      .unwrap()
    {
      target: "part",
      feature: "loft",
      guide: i + 1,
      edge: names.edges[k],
      start: names.vertices[start],
    }
  })
}

///|
fn linked_block(
  objects : Array[Component],
  links : Array[GuideLink],
) -> Scene raise {
  let plan : GuidedAssembly = {
    schema: "vectie.moonmold.guided-assembly.v1",
    source: step_scene(objects),
    links,
  }
  decode_scene(Json(plan).stringify())
}

///|
test "two live plate edges drive a placed loft in either occurrence order" {
  let links = block_links()
  let item = link_item("part", Move(v(5, 9, -3), guided_block()))
  let mut prior = None
  for h in [2.0, 5, 3] {
    let base = link_item(
      "plate",
      Move(v(1, 3, 4), Feature("base", Box(4, h, 12))),
    )
    let scene = linked_block([item, base], links)
    let live = scene.compile(prior)
    let body = live.exact.boundary(0)
    let (a, b) = body.bounds()
    assert_true(a.sub(v(1, 3.0 + h, 4)).length() < 1.0e-7)
    assert_true(b.sub(v(5, 6.0 + h, 16)).length() < 1.0e-7)
    assert_true((body.properties().volume_mm3 - 144).abs() < 1.0e-7)
    let reordered = linked_block([base, item], links.rev())
    assert_eq(Json(reordered.compile(None).exact.boundary(1)), Json(body))
    prior = Some(live)
  }
}

///|
test "a broken guide rejects the assembly instead of falling back to its authored rail" {
  let links = block_links()
  let item = link_item("part", guided_block())
  let reverse = boundary_for(guided_block()).catalog("part")
  let base = link_item("plate", Feature("base", Box(4, 2, 12)))
  for
    (driver, refs, reason) in [
      (link_item("plate", Feature("base", Box(5, 2, 12))), links, "Conflicting"),
      (link_item("plate", Feature("other", Box(4, 2, 12))), links, "missing"),
      (base, [links[0], links[0]], "duplicate"),
      (base, [{ ..links[0], guide: 0, }], "Missing"),
      (base, [{ ..links[0], feature: "stale", }], "Missing"),
      (base, [{ ..links[0], start: reverse.vertices[0], }], "one occurrence"),
      (
        base,
        [
          links[0],
          {
            ..links[0],
            target: "plate",
            edge: reverse.edges[0],
            start: reverse.vertices[0],
          },
        ],
        "Cyclic",
      ),
      (base, [{ ..links[0], start: links[1].start, }], "no longer belongs"),
      (base, [{ ..links[0], target: "plate", }], "Cyclic"),
      ({ ..base, presentation_only: true, }, links, "Missing engineering"),
    ] {
    let result = try {
      ignore(linked_block([driver, item], refs))
      "accepted"
    } catch {
      e => e.to_string()
    }
    assert_true(result.contains(reason), msg=result)
  }
}

///|
test "curved edge deforms two successive lofts between stations in world space" {
  let reference = boundary_for(guided_block())
  fn corner(id : String, target : String) -> GuideLink {
    let names = reference.catalog(id)
    let a = reference.vertices.search_by(p => p == v(0, 3, 0)).unwrap()
    let b = reference.vertices.search_by(p => p == v(0, 3, 12)).unwrap()
    let k = reference.edges
      .search_by(e => {
        (e.start == a && e.end == b) || (e.start == b && e.end == a)
      })
      .unwrap()
    {
      target,
      feature: "loft",
      guide: 1,
      edge: names.edges[k],
      start: names.vertices[a],
    }
  }
  let links = [corner("part", "top"), corner("base", "part")]
  let m = @solid.rz(35)
  for bow in [1.0, -0.5] {
    let source = link_item("base", guided_block(bow~))
    let item = link_item("part", Transform(m, Move(v(1, 5, 3), guided_block())))
    let top = link_item("top", guided_block())
    let scene = linked_block([top, item, source], links)
    let live = scene.compile(None)
    let body = live.exact.boundary(0)
    let pick = corner("top", "other")
    let guide = body.guide_edge(pick.edge, pick.start)
    let base = live.exact.boundary(2).guide_edge(links[1].edge, links[1].start)
    for t in [0.0, 0.23, 0.5, 0.89, 1] {
      let expected = base.at(t).point
        .add(m.direction(v(0, 3, 0)))
        .add(v(0, 3, 0))
      assert_true(guide.at(t).point.sub(expected).length() < 1.0e-7)
    }
    assert_true(
      (guide.at(0.5).point.x - guide.at(0).point.x - bow).abs() < 1.0e-7,
    )
    assert_true((body.properties().volume_mm3 - 144).abs() < 1.0e-6)
  }
}

///|
test "live links use a closed envelope and never reinterpret ordinary scenes" {
  let plate = link_item("plate", Feature("base", Box(4, 2, 12)))
  let source = step_scene([plate, link_item("part", guided_block())])
  let links = block_links()
  let raw : Json = {
    "schema": "vectie.moonmold.guided-assembly.v1",
    "source": Json(source),
    "links": Json(links),
  }
  guard raw is Object(values) else { fail("expected an assembly") }
  assert_eq(Json(decode_scene(Json(source).stringify())), Json(source))
  for
    (key, value) in [
      ("unused", Json(1)),
      ("schema", Json(source.schema)),
      ("links", Json::array([])),
      ("source", Json({ ..source, schema: "vectie.moonmold.native-scene.v2", })),
      ("source", Json({ ..source, units: "cm", })),
    ] {
    let bad = values.copy()
    bad[key] = value
    let accepted = try {
      ignore(decode_scene(Json::object(bad).stringify()))
      true
    } catch {
      _ => false
    }
    assert_false(accepted)
  }
}

///|
test "configure the plate, preserve the live source and reuse after failed rows" {
  let plate = link_item("plate", Feature("base", Box(4, 2, 12)))
  let grip = link_item("part", guided_block())
  let original : GuidedAssembly = {
    schema: "vectie.moonmold.guided-assembly.v1",
    source: step_scene([plate, grip]),
    links: block_links(),
  }
  fn change(field : String, n : Double) -> Json {
    { "object": "plate", "feature": "base", "setting": [field, n] }
  }
  let table : Json = {
    "schema": "vectie.moonmold.configurations.v2",
    "source": Json(original),
    "variants": [
      { "id": "tall", "changes": [change("Height", 20)] },
      { "id": "wide", "changes": [change("Width", 8)] },
      { "id": "retry", "changes": [change("Height", 20)] },
      { "id": "restored", "changes": [] },
    ],
  }
  guard configure(table.stringify())
    is {
      "schema": "vectie.moonmold.configuration-results.v2",
      "rows": [
        {
          "ok": true,
          "scene": tall,
          "parts": [
            _,
            { "properties": { "volume_mm3": Number(volume, ..), .. }, .. },
          ],
          ..
        },
        bad,
        {
          "ok": true,
          "scene": retry,
          "stats": { "analytic_executed": 0, .. },
          ..
        },
        { "ok": true, "scene": restored, .. },
      ],
      ..
    } else {
    fail("Unexpected configuration results")
  }
  assert_true((volume - 240).abs() < 1.0e-7)
  guard bad is { "ok": false, "error": String(reason), .. } else {
    fail("Missing conflict")
  }
  assert_true(reason.contains("Conflicting") && !(bad is { "scene": _, .. }))
  assert_eq(tall, retry)
  assert_eq(restored, Json(original))
  let saved : GuidedAssembly = @json.from_json(tall)
  assert_eq(Json(saved.source.objects[1]), Json(grip))
  assert_eq(Json(saved.links), Json(original.links))
  let cold = decode_scene(tall.stringify()).compile(None)
  assert_true(
    (cold.exact.boundary(1).properties().volume_mm3 - volume).abs() < 1.0e-7,
  )
}
