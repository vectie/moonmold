///|
fn piece(
  id : String,
  material : String,
  rgb : Int32,
  centre : @solid.Vec,
  form : Form,
  guide~ : Bool = false,
) -> Component {
  { id, material, rgb, shape: Move(centre, form), presentation_only: guide, }
}

///|
fn Station::base(s : Station) -> @solid.Vec {
  @solid.v(s.x, s.y, s.z0)
}

///|
fn Board::mounts(b : Board) -> Array[@solid.Vec] {
  let pts = []
  for x in [-b.pitch_x / 2, b.pitch_x / 2] {
    for y in [-b.pitch_y / 2, b.pitch_y / 2] {
      pts.push(@solid.v(x, if b.console { y + 0.5 } else { y }, 0))
    }
  }
  pts
}

///|
/// Substrate only. Preserve H5–8 on T2 as pass-through holes for the
/// module. PCB coordinates are top-left, with Y increasing downwards.
fn Board::substrate(b : Board) -> Form {
  let holes : Array[Form] = b
    .mounts()
    .map(p => {
      Move(@solid.v(p.x, p.y, -1), Cylinder(3.2, 3.2, b.thickness + 2, 16))
    })
  if !b.console {
    for x in [13.5, 59.5] {
      for y in [31.0, 95.0] {
        holes.push(
          Move(
            @solid.v(x - b.width / 2, b.depth / 2 - y, -1),
            Cylinder(2.2, 2.2, b.thickness + 2, 16),
          ),
        )
      }
    }
  }
  // Rectangular stock is conservative around unmodelled edge relief.
  Move(
    @solid.v(0, 0, -b.thickness),
    Cut(
      Move(
        @solid.v(-b.width / 2, -b.depth / 2, 0),
        Box(b.width, b.depth, b.thickness),
      ),
      holes,
    ),
  )
}

///|
fn shell(s : Station, wall : Double, base : Double) -> Form {
  let h = s.z1 - s.z0
  Cut(Rounded(s.w, s.d, h, 3, 16), [
    Move(
      @solid.v(0, 0, base),
      Rounded(s.w - 2 * wall, s.d - 2 * wall, h, 1, 16),
    ),
  ])
}

///|
/// Nominal head, hex recess and plain shaft. No thread engagement claim.
fn screw() -> Form {
  Join([
    Move(@solid.v(0, 0, -5), Cylinder(3, 3, 5.25, 16)),
    Cut(Cylinder(5.5, 5.5, 2.5, 16), [
      Move(@solid.v(0, 0, 1.3), Cylinder(2.9, 2.9, 2, 6)),
    ]),
  ])
}

///|
/// Preserve the 6 mm console mounting datum over a 2 mm floor.
/// Reserve 6.5 mm for the T2 J35 rear envelope plus 2 mm at z = 800.
fn Board::support(b : Board, p : @solid.Vec) -> Double {
  if b.console {
    4
  } else {
    Double::min(8.5, p.z - 780 - b.thickness - 3)
  }
}

///|
fn support_post(h : Double) -> Form {
  Cut(Cylinder(6, 6, h, 16), [
    Move(@solid.v(0, 0, -1), Cylinder(3.2, 3.2, h + 2, 16)),
  ])
}

///|
fn Cell::add_workpieces(c : Cell, out : Array[Component]) -> Unit {
  let tray = c.tray
  let nest = c.fixture
  let b = c.board
  let stock_h = b.support(c.pick)
  let seat_h = b.support(c.place)
  let stock_z = c.pick.z - b.thickness - stock_h
  out.push(
    piece(
      "tray",
      "tray-polymer",
      0x167c87,
      tray.base(),
      shell(tray, 4, stock_z - tray.z0),
    ),
  )
  let board = b.substrate()
  out.push(piece("stock-pcb", "fr4", 0x22886a, c.pick, board))
  let z = c.place.z - b.thickness - seat_h - 2
  out.push(
    piece(
      "fixture",
      "fixture-allocation",
      0x415266,
      nest.base(),
      Rounded(nest.w, nest.d, z - nest.z0, 4, 16),
    ),
  )
  let housing = Station::{ ..nest, z0: z, }
  out.push(
    piece(
      "enclosure",
      "housing-allocation",
      0x4a8ead,
      housing.base(),
      shell(housing, 2, 2),
    ),
  )
  out.push(piece("seated-pcb", "fr4", 0x22886a, c.place, board))
  for i, p in b.mounts() {
    let a = c.place.add(p)
    out.push(
      piece(
        "stock-post-\{i}",
        "tray-support",
        0x99bec3,
        @solid.v(c.pick.x + p.x, c.pick.y + p.y, stock_z),
        support_post(stock_h),
      ),
    )
    out.push(
      piece(
        "seat-\{i}",
        "seat-allocation",
        0xdaa94a,
        @solid.v(a.x, a.y, z + 2),
        support_post(seat_h),
      ),
    )
    out.push(piece("bolt-\{i}", "fastener-allocation", 0xeacc75, a, screw()))
  }
  // Reserve the vertical access above each board as an open rectangular
  // frame. The actual swept tool and links are evaluated in MoonRobo.
  for (id, p) in [("pick-access", c.pick), ("place-access", c.place)] {
    let w = b.width + 2
    let d = b.depth + 2
    for (level, h) in [("low", 0.0), ("high", 40.0)] {
      out.push(
        piece(
          id + "-" + level,
          "access-guide",
          0xfb8530,
          p.add(@solid.v(0, 0, h)),
          Cut(Rounded(w, d, 1.5, 2, 16), [
            Move(@solid.v(0, 0, -1), Rounded(w - 3, d - 3, 5, 1, 16)),
          ]),
          guide=true,
        ),
      )
    }
  }
}
