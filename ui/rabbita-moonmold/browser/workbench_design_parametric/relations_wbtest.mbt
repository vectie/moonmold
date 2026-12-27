///|
fn plane_support(shape : Json, id : String, side : String) -> Support raise {
  let b = @scene.boundary(shape)
  let names = b.catalog(id).faces.filter(k => k.owners == [[side]])
  guard names is [r] else { fail("Missing test face " + side) }
  { reference: r, role: b.datum(id, r).role, }
}

///|
fn assert_volume(shape : Json, expected : Double) -> Unit raise {
  let v = @scene.boundary(shape).properties().volume_mm3
  assert_true(
    (v - expected).abs() < 1.0e-5,
    msg=v.to_string() + " vs " + expected.to_string(),
  )
}

///|
fn linked_cut(stock : Json, r : Links) -> Geometry raise {
  let s = {
    ..new_section(1, Remove),
    anchor: plane_support(stock, "i1", "~/top").key(),
    nodes: rectangle_nodes(-2, -2, 4, 4),
    links: Some(r),
  }
  { ..geom_fixture([s]), create: false, }
}

///|
test "associative ends rebuild from earlier faces, all material and next crossing" {
  let plate : Json = ["Box", 40, 30, 10]
  let bottom = plane_support(plate, "i1", "~/bottom")
  let r = { ..Links::new(), end: ToFace(bottom, -2), reverse: true, }
  let g = linked_cut(plate, r)
  let session = SectionCompiler::new()
  let decoded = geometry_record(native(Json(g)))
  assert_volume(
    compile_geometry(decoded, Some(plate), None, session~).0,
    12000 - 8 * 16,
  )
  let tall : Json = ["Box", 40, 30, 16]
  let (body, _) = compile_geometry(g, Some(tall), None, session~)
  assert_volume(body, 19200 - 14 * 16)
  assert_eq(compile_geometry(g, Some(tall), None).0, body)
  ignore(compile_geometry(g, Some(tall), None, session~))
  assert_eq(session.lowered, 0)
  let gap : Drive = {
    source: bottom,
    measure: Separation(plane_support(plate, "i1", "~/top")),
    ratio: 0.5,
    extra: 1,
    target: Depth,
  }
  let blind = { ..r, end: Blind, drives: [gap], }
  assert_volume(
    compile_geometry(linked_cut(plate, blind), Some(tall), None).0,
    19200 - 9 * 16,
  )
  let pocket : Json = [
    "Cut",
    plate,
    [["Feature", "recess", ["Move", xyz(10, 5, -1), ["Box", 20, 20, 5]]]],
  ]
  let next = { ..r, end: Next, }
  assert_volume(
    compile_geometry(linked_cut(pocket, next), Some(pocket), None).0,
    10400 - 6 * 16,
  )
  let all = { ..r, end: ThroughAll, }
  assert_volume(
    compile_geometry(linked_cut(tall, all), Some(tall), None).0,
    19200 - 16 * 16,
  )
  for
    bad in [
      { ..r, reverse: false, },
      { ..r, drives: [gap], },
      { ..blind, drives: [gap, gap], },
    ] {
    assert_true(
      try {
        ignore(compile_geometry(linked_cut(plate, bad), Some(plate), None))
        false
      } catch {
        _ => true
      },
    )
  }
}

///|
test "external shaft drives coaxial clearance, follows translation and resize and rejects cycles" {
  let plate = fixture_part("i1", Box(40, 30, 10))
  let pin = fixture_part("pin", Cylinder(8, 8, 30, 32))
  let b = @scene.boundary(pin.shape())
  let i = b.faces.search_by(f => f.surface is Cylinder(_, _)).unwrap()
  let axis : Support = {
    reference: b.catalog("pin").faces[i],
    role: Cylindrical,
  }
  let d : Drive = {
    source: axis,
    measure: Diameter,
    target: Bore,
    ratio: 1,
    extra: 0.2,
  }
  let g = linked_cut(plate.shape(), {
    ..Links::new(),
    profile: Hole(6, Some(axis)),
    end: ThroughAll,
    drives: [d],
  })
  let child = { ..plate, geometry: Some(g), }
  for (x, diameter) in [(10.0, 8.0), (24.0, 10.0)] {
    let source = {
      ..fixture_part("pin", Cylinder(diameter, diameter, 30, 32)),
      pose: { ..identity(), origin: vec(x, 12, -3), },
    }
    let solved = resolve_mates([child, source], [])
    let solid = solved[0].shape()
    let radius = (diameter + 0.2) / 2
    assert_volume(solid, 12000.0 - 10.0 * @math.PI * radius * radius)
    let origin = solved[0].mount_point("g1").origin
    assert_true(origin == vec(x, 12, 10))
    assert_eq(resolve_mates([source, child], [])[1].shape(), solid)
  }
  assert_true(
    try {
      ignore(resolve_mates([child], []))
      false
    } catch {
      _ => true
    },
  )
  let feedback = mate("pin", {
    ..fixture_link(Fixed),
    parent: "i1",
    source: "origin",
    target: "origin",
  })
  assert_true(
    try {
      ignore(resolve_mates([child, pin], [feedback]))
      false
    } catch {
      _ => true
    },
  )
}

///|
test "projected outline keeps a circular void and local placement as the source changes" {
  let raw : Json = ["Box", 50, 40, 5]
  fn source(width : Double) -> Json {
    [
      "Cut",
      ["Box", Json(width), 14, 6],
      [["Feature", "drill", ["Move", xyz(5, 7, -1), ["Cylinder", 4, 4, 8, 32]]]],
    ]
  }
  let face = plane_support(source(12), "tool", "~/top")
  let g = linked_cut(raw, {
    ..Links::new(),
    profile: Outline(face),
    end: ThroughAll,
  })
  let peers = Map([])
  let session = SectionCompiler::new(peers~)
  for width in [12.0, 21.0] {
    peers["tool"] = {
      shape: source(width),
      pose: { ..identity(), origin: vec(8, 10, 20), },
    }
    let result = compile_geometry(g, Some(raw), None, session~).0
    assert_volume(result, 10000.0 - 5.0 * (14.0 * width - 4.0 * @math.PI))
    assert_eq(session.values[1].voids.length(), 1)
  }
}

///|
test "inclined limit trims the whole section and preserves the end plane" {
  let plate : Json = ["Box", 40, 30, 10]
  let a = plane_support(plate, "cap", "~/top")
  let rot = placement_frame(vec(20, 15, 5), vec(15, 0, 0))
  let pose = rot.compose({ ..identity(), origin: vec(-20, -15, -10), })
  let session = SectionCompiler::new(
    peers=Map([("cap", { shape: plate, pose, })]),
  )
  let g = linked_cut(plate, {
    ..Links::new(),
    reverse: true,
    end: ToFace(a, 0),
  })
  let shape = compile_geometry(g, Some(plate), None, session~).0
  assert_volume(shape, 12000 - 80)
  let end = session.values[1].datums[1].frame
  assert_true(end.z.dot(rot.z) > 0.999999 && (end.origin.z - 5).abs() < 1.0e-6)
}

///|
test "blind bore opens the top and leaves one millimetre on the floor" {
  let plate : Json = ["Box", 100, 60, 5]
  let a = plane_support(plate, "i1", "~/bottom")
  let g = linked_cut(plate, {
    ..Links::new(),
    reverse: true,
    profile: Hole(6, None),
    end: ToFace(a, -1),
  })
  let shape = compile_geometry(g, Some(plate), None).0
  assert_volume(shape, 30000 - 36 * @math.PI)
  let (_, d) = @scene.boundary(shape).next_boundary(
    @solid.v(50, 30, 6),
    @solid.v(0, 0, -1),
  )
  assert_true((d - 5).abs() < 1.0e-7)
}

///|
test "project a vertex and drive the adjacent width by edge length" {
  let plate : Json = ["Box", 40, 30, 10]
  let block : Json = ["Box", 4, 4, 4]
  let b = @scene.boundary(block)
  let cat = b.catalog("guide")
  let p = cat.vertices[0]
  let k = cat.edges[0]
  let a : Support = { reference: p, role: b.datum("guide", p).role, }
  let e : Support = { reference: k, role: b.datum("guide", k).role, }
  let drive : Drive = {
    source: a,
    target: PointU(1),
    measure: ProjectU,
    ratio: 1,
    extra: 0,
  }
  let drives = [
    drive,
    { ..drive, target: PointV(1), measure: ProjectV, },
    { ..drive, source: e, target: PointU(2), measure: Length, ratio: 2, },
  ]
  let g = linked_cut(plate, { ..Links::new(), drives, end: ThroughAll, })
  let peers = Map([])
  let session = SectionCompiler::new(peers~)
  for x in [10.0, 16.0] {
    let pose = placement_frame(vec(x, 8, 5), vec(0, 0, 90))
    peers["guide"] = { shape: block, pose, }
    assert_volume(
      compile_geometry(g, Some(plate), None, session~).0,
      12000 - 320,
    )
    let hit = session.values[1]
    let start = hit.frame.point(hit.solution.points[0])
    let expect = pose.point(local_vec(b.datum("guide", p).frame.origin))
    assert_true(start.x == expect.x && start.y == expect.y)
  }
}

///|
test "rib height follows the gap between the housing faces" {
  let plate : Json = ["Box", 40, 30, 10]
  let bottom = plane_support(plate, "case", "~/bottom")
  let top = plane_support(plate, "case", "~/top")
  let gap : Drive = {
    source: bottom,
    measure: Separation(top),
    ratio: 1,
    extra: -1,
    target: Depth,
  }
  let r = { ..Links::new(), drives: [gap], }
  let s = {
    ..new_section(1, New),
    form: Rib(4, 2),
    nodes: [knot(1, 0, 0), knot(2, 10, 0)],
    links: Some(r),
  }
  let g = geom_fixture([s])
  let peers = Map([])
  let session = SectionCompiler::new(peers~)
  for height in [10.0, 18.0] {
    peers["case"] = { shape: ["Box", 40, 30, Json(height)], pose: identity(), }
    let (shape, _) = compile_geometry(g, None, None, session~)
    assert_volume(shape, (height - 1) * 20)
    assert_eq(session.values[1].datums[1].frame.origin.z, height - 1)
  }
}

///|
test "a named earlier extrusion drives a blind cut and downstream mate through regeneration" {
  let base = new_section(1, New)
  let b = @scene.boundary(compile_geometry(geom_fixture([base]), None, None).0)
  let i = b.faces
    .search_by(f => f.surface is Plane(_, n) && n.z < -0.99)
    .unwrap()
  let floor : Support = { reference: b.catalog("i1").faces[i], role: Planar, }
  let links = {
    ..Links::new(),
    end: ToFace(floor, -2),
    reverse: true,
    profile: Hole(4, None),
  }
  let cut = { ..new_section(2, Remove), anchor: "g1.end", links: Some(links), }
  let g = geom_fixture([base, cut])
  assert_eq(g.consumers("i1", "g1"), ["i1 · g2"])
  let session = SectionCompiler::new()
  let post = fixture_part("post", Cylinder(3, 3, 12, 24))
  let joint = mate("post", {
    ..fixture_link(Fixed),
    parent: "i1",
    source: "g2.end",
    target: "origin",
  })
  for height in [8.0, 15.0] {
    g.layers[0] = { ..base, form: Prism(height, 0), }
    g.layers[1] = { ..cut, shift: vec(height, 10, 0), }
    let result = compile_geometry(g, None, None, session~).0
    assert_volume(result, 48 * 30 * height - 4 * @math.PI * (height - 2))
    let plate = {
      ..fixture_part("i1", Box(1, 1, 1)),
      tree: None,
      geometry: Some(g),
    }
    let solved = resolve_mates([post, plate], [joint])
    assert_true(solved[0].pose.origin == vec(height, 10, 2))
  }
  let last = session.values[2].shape
  g.layers[0] = { ..base, id: 3, }
  g.layers[1] = { ..cut, anchor: "g3.end", }
  assert_true(
    try {
      ignore(compile_geometry(g, None, None, session~))
      false
    } catch {
      _ => true
    },
  )
  assert_eq(session.values[2].shape, last)
}
