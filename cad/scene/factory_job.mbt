///|
/// Version of the native Factory 01 generator. The exchange files carry
/// separate job and geometry schemas shared with the rest of MoonSuite.
pub const FACTORY_PROTOCOL : String = "vectie.moonmold.factory.v1"

///|
#derive(FromJson, ToJson)
priv struct FactoryCase {
  id : String
  platform : String
  layout : String
  wrist_mm : Double
  pick_mm : (Double, Double, Double)
  place_mm : (Double, Double, Double)
  yaw_deg : Double
}

///|
#derive(FromJson, ToJson)
priv struct FactoryJob {
  schema : String
  factory_id : String
  product_id : String
  revision : String
  population : String
  board_mm : (Double, Double, Double)
  payload_kg : Double
  cases : Array[FactoryCase]
}

///|
priv struct Board {
  width : Double
  depth : Double
  thickness : Double
  pitch_x : Double
  pitch_y : Double
  console : Bool
}

///|
/// These are nominal bare substrates. A revision fixes its own datum and
/// hole pattern. Changing the dimensions alone cannot establish a new fit.
fn FactoryJob::board(job : FactoryJob) -> Board raise {
  let console = match (job.product_id, job.revision) {
    ("t2-compute", "rev-n") => false
    ("robot-console", "r01") => true
    _ => fail("unknown Factory 01 product revision")
  }
  let (width, depth, thickness) = job.board_mm
  let expected = if console { (84.0, 63.0, 1.6) } else { (122.0, 111.5, 1.6) }
  guard job.board_mm == expected else {
    fail("board_mm differs from the product revision")
  }
  {
    width,
    depth,
    thickness,
    console,
    pitch_x: if console {
      76
    } else {
      113
    },
    pitch_y: if console {
      50
    } else {
      102.5
    },
  }
}

///|
fn decode_factory(text : String) -> FactoryJob raise {
  guard text.length() <= 1000000 else { fail("oversize factory job") }
  let value = @json.parse(text, reject_duplicate_keys=true)
  guard value is Object(obj) else { fail("expected factory job") }
  if !obj.contains("population") {
    obj["population"] = "bare"
  }
  let job : FactoryJob = @json.from_json(value)
  guard job.schema == "moonsuite.factory.job.v1" &&
    job.factory_id == "factory-01" &&
    job.population is ("bare" | "populated") &&
    job.payload_kg > 0 &&
    job.payload_kg <= 50 &&
    job.cases.length() is (1..<=64) else {
    fail("invalid Factory 01 job")
  }
  let ids : Set[String] = Set([])
  for c in job.cases {
    guard valid_id(c.id) &&
      !ids.contains(c.id) &&
      c.layout is ("standard" | "near") &&
      c.yaw_deg.abs() <= 180 &&
      (if c.platform == "t1" {
        c.wrist_mm == 66 || c.wrist_mm == 110
      } else {
        c.platform is ("manual" | "dedicated" | "fixed-arm") && c.wrist_mm == 0
      }) else {
      fail("invalid or duplicate Factory 01 case")
    }
    ids.insert(c.id)
    for (x, y, z) in [c.pick_mm, c.place_mm] {
      guard x.abs() <= 2000 && y.abs() <= 2000 && z >= 790 && z <= 920 else {
        fail("invalid station datum")
      }
    }
  }
  job
}
