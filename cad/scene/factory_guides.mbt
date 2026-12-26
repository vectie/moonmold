///|
/// Nominal package in local board coordinates. These guides illustrate
/// why an otherwise valid bare-board result cannot clear a populated unit.
fn Board::blocker(b : Board) -> Station {
  if b.console {
    { id: "Feather", x: 0, y: -1.5, w: 23, d: 51, z0: 0, z1: 12, }
  } else {
    {
      id: "J5",
      x: 71.2 - b.width / 2,
      y: b.depth / 2 - 60.4,
      w: 17.6,
      d: 6.5,
      z0: 0,
      z1: 8,
    }
  }
}

///|
/// Signed distance from a centred Ø24 mm cup to the rectangle.
fn Station::cup_gap(pkg : Station) -> Double {
  let x = pkg.x.abs() - pkg.w / 2
  let y = pkg.y.abs() - pkg.d / 2
  let dx = Double::max(0, x)
  let dy = Double::max(0, y)
  (dx * dx + dy * dy).sqrt() + Double::min(0, Double::max(x, y)) - 12
}

///|
fn Cell::add_guides(c : Cell, out : Array[Component]) -> Unit {
  let b = c.board
  let obstacle = b.blocker()
  fn allocation(
    id : String,
    color : Int32,
    offset : @solid.Vec,
    w : Double,
    d : Double,
    h : Double,
  ) -> Unit {
    out.push(
      piece(
        "allocated-" + id,
        "component-guide",
        color,
        c.place.add(offset),
        Rounded(w, d, h, 0.35, 12),
        guide=true,
      ),
    )
  }
  allocation(
    obstacle.id,
    0xfbb333,
    obstacle.base(),
    obstacle.w,
    obstacle.d,
    obstacle.z1,
  )
  if b.console {
    allocation("video-host", 0x75bb87, @solid.v(0, 53.5, -1.6), 65, 30, 11)
    allocation(
      "left-stick",
      0x344964,
      @solid.v(-84, 28.5, 9.4),
      30.54,
      41.67,
      17,
    )
    allocation(
      "right-stick",
      0x344964,
      @solid.v(84, -0.5, 9.4),
      30.54,
      41.67,
      17,
    )
    return
  }
  // T2 Rev N top-side selections, top-left coordinates in mm.
  for
    (id, x, y, w, d, h) in [
      ("P1", 15.0, 46.0, 4.1, 22.7, 1.5),
      ("P2", 58, 46, 4.1, 22.7, 1.5),
      ("P3", 14.5, 80, 4.1, 22.7, 1.5),
      ("P4", 58.5, 80, 4.1, 22.7, 1.5),
      ("J1", 14.3, 106.5, 11.66, 9.2, 13.3),
      ("J2", 96, 82.7, 11.66, 9.2, 13.3),
      ("J3", 37, 8.25, 14.8, 16.9, 7.9),
      ("J30", 111.25, 48.1, 21.1, 17.95, 14),
      ("J31", 17.55, 10.6, 17.95, 21.1, 14),
      ("J32", 59, 8.45, 16.34, 16.9, 7.9),
      ("U1", 81.5, 47.8, 10.5, 8.2, 14.5),
      ("U2", 109, 82, 10.5, 8.2, 14.5),
      ("U22", 83, 16.7, 17.4, 17.4, 2.1),
      ("C21", 48, 24.5, 6.9, 6.9, 12.5),
    ] {
    let color = if id.has_prefix("J") { 0xb2c3d2 } else { 0x293c50 }
    allocation(
      id,
      color,
      @solid.v(x - b.width / 2, b.depth / 2 - y, 0),
      w,
      d,
      h,
    )
  }
  for
    i, (id, x) in [
      ("J10", 26.8),
      ("J11", 38.5),
      ("J12", 50.2),
      ("J22", 61.9),
      ("J13", 73.6),
      ("J14", 85.3),
      ("J15", 97),
      ("J25", 108.7),
    ] {
    let y = if i < 2 { 107.7 } else { 106.1 }
    allocation(
      id,
      0xe8ce89,
      @solid.v(x - b.width / 2, b.depth / 2 - y, 0),
      10.1,
      6.5,
      8,
    )
  }
}
