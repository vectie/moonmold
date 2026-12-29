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

///|
test "author two rails, configure the plate, reopen the selected row and release" {
  let plate = link_item("plate", Feature("base", Box(4, 2, 12)))
  let grip = link_item("part", guided_block())
  let source = Json(step_scene([plate, grip]))
  let links = block_links()
  fn edit(session : Json, cmd : GuideCommand) -> Json raise {
    guard session is { "document": doc, "selected": String(id), .. } else {
      fail("Missing source")
    }
    edit_guides(doc, id, Json(cmd))
  }
  let first = edit_guides(source, "", Json(GuideCommand::Bind(links[0])))
  let both = edit(first, Bind(links[1]))
  let copy = edit(both, CopyTo("long"))
  let change : Override = {
    object: "plate",
    feature: "base",
    setting: Height(20),
  }
  let long = edit(copy, Set(change))
  let longer = edit(long, Set({ ..change, setting: Height(24), }))
  guard longer is { "document": table, "active": active, "scene": resolved, .. } &&
    table
    is {
      "schema": "vectie.moonmold.configurations.v2",
      "variants": [{ "changes": [_], .. }],
      ..
    } &&
    configure(table.stringify())
    is { "rows": [{ "ok": true, "scene": selected, .. }], .. } else {
    fail("Expected editable row")
  }
  assert_eq(active, selected)
  let live = decode_scene(resolved.stringify()).compile(None)
  assert_true(
    (live.exact.boundary(1).properties().volume_mm3 - 288).abs() < 1.0e-6,
  )
  assert_eq(edit_guides(table, "long", "Inspect"), longer)
  let base = edit(longer, Select(""))
  guard base is { "active": original, .. } && both is { "active": saved, .. } else {
    fail("Missing original")
  }
  assert_eq(original, saved)
  let single = edit(base, Release("part", "loft", 1))
  let free = edit(single, Release("part", "loft", 2))
  guard free
    is {
      "document": { "schema": "vectie.moonmold.configurations.v1", .. },
      "active": plain,
      ..
    } else {
    fail("Expected unlinked scene")
  }
  assert_eq(plain, source)
  // Both links fit a 4 mm row but disagree on a 5 mm original.
  let wider = edit(free, Set({ ..change, setting: Width(5), }))
  let narrow = edit(
    edit(wider, Select("long")),
    Set({ ..change, setting: Width(4), }),
  )
  let one = edit(narrow, Bind(links[0]))
  let conflict = try {
    ignore(edit(one, Bind(links[1])))
    false
  } catch {
    e => e.to_string().contains("Conflicting")
  }
  assert_true(conflict)
  guard edit(single, Bind(links[0])) is { "scene": fixed, .. } &&
    base is { "scene": original_scene, .. } else {
    fail("Missing repair")
  }
  assert_eq(fixed, original_scene)
  for
    bad in [
      GuideCommand::Select("unknown"),
      CopyTo("long"),
      Set({ ..change, setting: Width(10), }),
      Release("part", "loft", 3),
    ] {
    let accepted = try {
      ignore(edit(longer, bad))
      true
    } catch {
      _ => false
    }
    assert_false(accepted)
  }
  assert_eq(edit_guides(table, "long", "Inspect"), longer)
}

///|
test "assembly drives the constrained inner guides in occurrence space" {
  guard guided_block() is Feature(_, child) else { fail("Missing profile") }
  let rules : Array[@sketch.Rule] = [
    { kind: Vertical, a: 2, b: 3, axis: 0, value: 0, },
    { kind: Length, a: 1, b: 0, axis: 0, value: 4, },
  ]
  let hole = Sectioned([{ station: 1, free: [X(2), X(3)], rules, }], child)
  let rows = [0.0, 6, 12].map(z => {
    closed_polygon([v(-1, 0, z), v(6, 0, z), v(6, 8, z), v(-1, 8, z)])
  })
  let wall = Freeform(Through([0, 0.5, 1], rows, []))
  let part = link_item(
    "part",
    Feature("loft", Passages(wall, [("slot", hole)])),
  )
  let links = block_links().map(link => { ..link, feature: "loft:slot", })
  for height in [1.0, 2, 3] {
    let base = link_item("plate", Feature("base", Box(4, height, 12)))
    let scene = linked_block([base, part], links)
    let body = scene.compile(None).exact.boundary(1)
    assert_true((body.properties().volume_mm3 - 528).abs() < 1.0e-7)
    assert_true(
      body.vertices.any(p => p.sub(v(4, height, 12)).length() < 1.0e-7),
    )
  }
  let base = link_item("plate", Feature("base", Box(4, 2, 12)))
  let wrong = link_item(
    "part",
    Feature(
      "loft",
      Sectioned([{ station: 1, free: [X(2), X(3)], rules, }], child),
    ),
  )
  let scene = linked_block([base, wrong], block_links())
  assert_true(
    (scene.compile(None).exact.boundary(1).properties().volume_mm3 - 144).abs() <
    1.0e-7,
  )
}
