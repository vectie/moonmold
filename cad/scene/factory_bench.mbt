///|
fn Cell::add_bench(c : Cell, out : Array[Component]) -> Unit {
  let s = c.deck
  out.push(
    piece(
      "deck",
      "tabletop",
      0xc2ced4,
      s.base(),
      Rounded(s.w, s.d, s.z1 - s.z0, 9, 24),
    ),
  )
  for i, x in [30.0, 640.0] {
    for j, y in [-20.0, 420.0] {
      out.push(
        piece(
          "foot-\{i}-\{j}",
          "isolation-pad",
          0x42536c,
          @solid.v(x, y, 743),
          Cylinder(36, 36, 17, 24),
        ),
      )
    }
  }
  let mount = c.mount
  let cutters : Array[Form] = [
    Move(@solid.v(0, 0, -1), Cylinder(32, 32, 16, 32)),
  ]
  for x in [-42.0, 42.0] {
    for y in [-42.0, 42.0] {
      cutters.push(Move(@solid.v(x, y, -1), Cylinder(9, 9, 16, 16)))
    }
  }
  out.push(
    piece(
      "mount",
      "fixture-allocation",
      0x526379,
      mount.base(),
      Cut(Rounded(mount.w, mount.d, mount.z1 - mount.z0, 9, 24), cutters),
    ),
  )
  let feeder = c.feeder
  let pockets : Array[Form] = []
  for i, x in [-18.0, 18.0] {
    for j, y in [-27.0, 0.0, 27.0] {
      pockets.push(Move(@solid.v(x, y, 17.5), Cylinder(3.6, 3.6, 9, 16)))
      pockets.push(Move(@solid.v(x, y, 22.5), Cylinder(8, 8, 4, 16)))
      out.push(
        piece(
          "stock-bolt-\{i}-\{j}",
          "fastener-allocation",
          0xeacc75,
          feeder.base().add(@solid.v(x, y, 22.5)),
          screw(),
        ),
      )
    }
  }
  out.push(
    piece(
      "feeder",
      "feeder-allocation",
      0x435161,
      feeder.base(),
      Cut(Rounded(feeder.w, feeder.d, feeder.z1 - feeder.z0, 6, 24), pockets),
    ),
  )
  let plate = c.inspection
  out.push(
    piece(
      "inspection",
      "inspection-pad",
      0x3e586a,
      plate.base(),
      Rounded(plate.w, plate.d, plate.z1 - plate.z0, 6, 24),
    ),
  )
  for i, x in [-110.0, 110.0] {
    for j, y in [-62.0, 62.0] {
      out.push(
        piece(
          "fiducial-\{i}-\{j}",
          "fiducial",
          0xffdb6e,
          @solid.v(plate.x + x, plate.y + y, plate.z1),
          Cylinder(9, 9, 0.25, 16),
          guide=true,
        ),
      )
    }
  }
  let post = c.post
  out.push(
    piece(
      "post",
      "camera-support",
      0x60788d,
      post.base(),
      Rounded(post.w, post.d, post.z1 - post.z0, 3, 16),
    ),
  )
  let boom = c.boom
  out.push(
    piece(
      "boom",
      "camera-support",
      0x60788d,
      boom.base(),
      Rounded(boom.w, boom.d, boom.z1 - boom.z0, 3, 16),
    ),
  )
  let camera = c.camera
  out.push(
    piece(
      "camera",
      "sensor-allocation",
      0x394659,
      camera.base().add(@solid.v(0, 0, 16)),
      Rounded(camera.w, camera.d, camera.z1 - camera.z0 - 16, 4, 16),
    ),
  )
  out.push(
    piece(
      "lens",
      "optics-allocation",
      0x263947,
      camera.base(),
      Cylinder(28, 28, 16, 24),
    ),
  )
  out.push(
    piece(
      "lens-ring",
      "optics-allocation",
      0x20b5ac,
      camera.base().add(@solid.v(0, 0, 4)),
      Cut(Cylinder(31, 31, 3, 24), [
        Move(@solid.v(0, 0, -1), Cylinder(28, 28, 5, 24)),
      ]),
    ),
  )
}

///|
fn Cell::scene(c : Cell) -> Scene {
  let objects = []
  c.add_bench(objects)
  c.add_workpieces(objects)
  c.add_guides(objects)
  let access = objects.filter(o => o.material == "access-guide").map(o => o.id)
  let overhead = ["post", "boom", "camera", "lens", "lens-ring"]
  let detail = objects
    .filter(o => {
      !["enclosure", "fixture", "seated-pcb"].contains(o.id) &&
      !o.id.has_prefix("seat-") &&
      !o.id.has_prefix("bolt-")
    })
    .map(o => o.id)
  {
    schema: PROTOCOL,
    units: "mm",
    coordinate_frame: "z-up-right-handed",
    objects,
    views: [
      {
        name: "workcell",
        width: 960,
        height: 720,
        eye: @solid.v(0.8, -1.45, 1.7),
        up: @solid.v(0, 0, 1),
        hide: access,
      },
      {
        name: "clearance",
        width: 864,
        height: 648,
        eye: @solid.v(0, 0, 1),
        up: @solid.v(0, 1, 0),
        hide: overhead,
      },
      {
        name: "seat",
        width: 640,
        height: 480,
        eye: @solid.v(0.6, -1.1, 2.5),
        up: @solid.v(0, 0, 1),
        hide: detail,
      },
    ],
  }
}
