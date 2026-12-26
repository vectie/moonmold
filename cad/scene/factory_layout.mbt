///|
/// Footprint on the worktop. z0 and z1 are absolute world heights in mm.
priv struct Station {
  id : String
  x : Double
  y : Double
  w : Double
  d : Double
  z0 : Double
  z1 : Double
}

///|
fn Station::bounds(s : Station) -> Json {
  {
    "id": s.id,
    "min_mm": [s.x - s.w / 2, s.y - s.d / 2, s.z0],
    "max_mm": [s.x + s.w / 2, s.y + s.d / 2, s.z1],
  }
}

///|
/// Horizontal separation along the least obstructed axis. Negative means
/// overlapping footprints on both axes. Diagonal distances are conservative.
fn Station::gap(a : Station, b : Station) -> Double {
  Double::max(
    (a.x - b.x).abs() - (a.w + b.w) / 2,
    (a.y - b.y).abs() - (a.d + b.d) / 2,
  )
}

///|
fn Station::edge(a : Station, deck : Station) -> Double {
  Double::min(
    (deck.w - a.w) / 2 - (a.x - deck.x).abs(),
    (deck.d - a.d) / 2 - (a.y - deck.y).abs(),
  )
}

///|
priv struct Cell {
  board : Board
  deck : Station
  mount : Station
  feeder : Station
  inspection : Station
  post : Station
  boom : Station
  camera : Station
  tray : Station
  fixture : Station
  pick : @solid.Vec
  place : @solid.Vec
}

///|
fn cell_for(board : Board, c : FactoryCase) -> Cell {
  let (px, py, pz) = c.pick_mm
  let (x, y, z) = c.place_mm
  let tray = Station::{
    id: "tray",
    x: px,
    y: py,
    w: board.width + 12,
    d: board.depth + 12,
    z0: 780,
    z1: pz + 4,
  }
  // R01 rear shell bores are centred at -19. The carrier pattern is
  // +0.5 above its outline centre. Locate using the holes.
  let fixture = if board.console {
    Station::{
      id: "enclosure",
      x,
      y: y + 19.5,
      w: 232.3,
      d: 115.69,
      z0: 780,
      z1: z + 23.4,
    }
  } else {
    {
      id: "enclosure",
      x,
      y,
      w: board.width + 8,
      d: board.depth + 8,
      z0: 780,
      z1: z + 4,
    }
  }
  {
    board,
    deck: { id: "deck", x: 335, y: 200, w: 670, d: 500, z0: 760, z1: 780, },
    mount: { id: "mount", x: 70, y: 21, w: 112, d: 112, z0: 780, z1: 794, },
    feeder: { id: "feeder", x: 610, y: 122.5, w: 80, d: 105, z0: 780, z1: 805, },
    inspection: {
      id: "inspection",
      x: 464,
      y: 355,
      w: 248,
      d: 144,
      z0: 780,
      z1: 787,
    },
    post: { id: "post", x: 615, y: 355, w: 30, d: 30, z0: 780, z1: 1040, },
    boom: { id: "boom", x: 537, y: 355, w: 186, d: 30, z0: 1040, z1: 1070, },
    camera: { id: "camera", x: 464, y: 355, w: 40, d: 40, z0: 990, z1: 1040, },
    tray,
    fixture,
    pick: @solid.v(px, py, pz),
    place: @solid.v(x, y, z),
  }
}

///|
fn Cell::geometry(
  c : Cell,
  row : FactoryCase,
  dir : String,
  population : String,
) -> Json {
  let parts = [c.tray, c.fixture]
  let fixed = [c.mount, c.feeder, c.inspection, c.post]
  let checks : Array[Json] = []
  let mut gap = 1.0e9
  let mut witness = ""
  fn check(id : String, margin : Double) -> Unit {
    checks.push({ "pair": id, "gap_mm": margin })
    if margin < gap {
      gap = margin
      witness = id
    }
  }
  check(
    "tray:board",
    Double::min(c.tray.w - c.board.width, c.tray.d - c.board.depth) / 2 - 4,
  )
  check(
    "enclosure:board",
    Double::min(
      (c.fixture.w - c.board.width) / 2 - (c.fixture.x - c.place.x).abs(),
      (c.fixture.d - c.board.depth) / 2 - (c.fixture.y - c.place.y).abs(),
    ) -
    2,
  )
  check("tray:enclosure", c.tray.gap(c.fixture))
  for a in parts {
    check(a.id + ":deck", a.edge(c.deck))
    for b in fixed {
      check(a.id + ":" + b.id, a.gap(b))
    }
  }
  let populated = population == "populated"
  if populated {
    let pkg = c.board.blocker()
    check("pickup:" + pkg.id, pkg.cup_gap())
  }
  let fits = gap > 0
  {
    "id": row.id,
    "input": @json.to_json(row),
    "fits": fits,
    "reason": if fits {
      "envelope_fit"
    } else if witness.has_prefix("pickup:") {
      "populated_pickup_blocked"
    } else {
      "station_interference"
    },
    "gap_mm": gap,
    "limiting_pair": witness,
    "checks": Json::array(checks),
    "pick_mm": @json.to_json(row.pick_mm),
    "place_mm": @json.to_json(row.place_mm),
    "supports_mm": [c.board.support(c.pick), c.board.support(c.place)],
    "envelopes": Json::array(
      ([c.deck] + parts + fixed + [c.boom, c.camera]).map(s => s.bounds()),
    ),
    "scene": dir + "/model.scene.json",
    "manifest": dir + "/scene-manifest.json",
  }
}
