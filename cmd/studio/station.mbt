///|
#derive(Eq)
priv enum Command {
  Replicate
  Construct
  SurveyModel
  Components
  Surfaces
  Routes
  Solid
  Drill
  Rows
  Hollow
  RoundEdges
  FaceChange
  Attach
  Actuate
  Travel
  Weight
  Measure
  Surface
  Interference
  Tolerances
  Results
  Drawings
  Flange
  Library
  Member
  Plastic
}

///|
priv struct Station {
  op : Command
  picks : Array[Pick]
  values : Array[String]
  choices : Array[Int32]
  mut input : Int32
  mut typing : Bool
  mut samples : Array[SamplePose]
  mut playing : Bool
  mut frame : Int32
  mut pose : Design?
  mut editing : Int32?
  mut support : @brep.Reference?
  mut flat : Bool
  mut board : Board?
  mut result : String
}

///|
fn Station::new(s : Studio, op : Command) -> Station {
  let picks = if s.selected is Some(hit) { [hit] } else { [] }
  let sketch = s.design.timeline.sketches().length().max(1).to_string()
  let values = match op {
    Replicate => ["1", "0", "1", "2", "1", "100", "20", "0"]
    Construct => ["0", "0", "0", "0", "0.5", "0"]
    SurveyModel => ["1", "4"]
    Components => [(s.tree + 1).to_string(), "0", "100", "0", "0", "6", "20"]
    Surfaces => ["1", "2", "1", "0", "1", "0", "0", "0"]
    Routes => ["1", "1", "1", "2", "0.01", "0", "0"]
    Solid => [sketch, "1", "12", "2"]
    Drill => ["8", "0", "0", "0", "14", "2"]
    Rows => ["8", "48", "2", "0", "3", "0.4"]
    Hollow | RoundEdges => ["2"]
    FaceChange => ["2", "0", "0"]
    Attach => ["0", "0", "0", "-180", "180", "0"]
    Actuate => ["1", "1", "0", "1", "1", "1"]
    Travel => ["1", "1", "20", "8"]
    Weight => ["7.85"]
    Measure | Interference => []
    Surface => ["1", "2"]
    Tolerances => ["0", "0.1"]
    Flange => ["56", "18", "26", "2", "90", "3", "0.4"]
    Member => ["180", "20", "30", "2", "45", "-30"]
    Library => ["40", "18", "30", "2", "90", "3", "0", "0.4"]
    Plastic => ["18", "7", "1.5", "0", "0"]
    Drawings => []
    Results => ["1"]
  }
  {
    op,
    picks,
    values,
    choices: [0, 0, 0],
    input: 0,
    typing: false,
    samples: [],
    playing: false,
    frame: -1,
    pose: None,
    editing: None,
    support: None,
    flat: false,
    board: None,
    result: "",
  }
}

///|
fn Station::number(a : Station, index : Int32) -> Double raise {
  let n = @string.parse_double(a.values[index])
  guard n.is_finite() else { fail("Enter a finite value") }
  n
}

///|
fn Station::index(a : Station, i : Int32) -> Int32 raise {
  let n = @string.parse_int(a.values[i])
  guard n > 0 else { fail("Use a positive index") }
  n - 1
}

///|
fn Station::key_at(a : Station, s : Studio, i : Int32) -> @brep.Reference raise {
  guard a.picks.get(i) is Some(hit) else {
    fail(s.l("Pick the target in the view", "请在视口选择目标"))
  }
  s.design.reference(hit)
}

///|
fn Station::key_list(
  a : Station,
  s : Studio,
) -> (@brep.Reference, Array[@brep.Reference]) raise {
  let first = a.key_at(s, 0)
  let rest = []
  for i in 1..<a.picks.length() {
    let k = a.key_at(s, i)
    guard k.kind == first.kind && k.occurrence == first.occurrence else {
      fail("Select matching targets on the same part")
    }
    rest.push(k)
  }
  (first, rest)
}

///|
fn Station::build(a : Station, s : Studio) -> Design raise {
  let d = s.design
  let t = d.timeline
  if a.op == Replicate {
    return a.replicate(s)
  }
  if a.op == Construct {
    return a.work(s)
  }
  if a.op == Components {
    return a.component(s)
  }
  if a.op == Surfaces {
    return a.patch_build(s)
  }
  if a.op == Routes {
    return a.route_build(s)
  }
  if a.op.shop() {
    return a.shop_build(s)
  }
  if a.op.checking() {
    return a.inspect(s)
  }
  if a.op is (Attach | Actuate) {
    return a.joint(s)
  }
  if a.op == Solid {
    let sk = a.index(0)
    guard t.sketches().get(sk) is Some(p) else {
      fail(s.l("Finish a sketch first", "请先完成草图"))
    }
    let cells = p.solve(d).cells()
    let index = a.index(1)
    guard cells.get(index) is Some(region) else {
      fail(s.l("Choose a closed region", "选择封闭区域"))
    }
    let tool = [
        FormTool::OneSide,
        Symmetric,
        Reverse,
        Thin,
        Taper,
        Turn,
        ToFace,
        Both,
        Through,
        StopShort,
      ][a.choices[0]]
    let mode = [Combine::Create, Union, Subtract, Intersect][a.choices[1]]
    let stop = if tool is (ToFace | StopShort) {
      Some(a.key_at(s, 0))
    } else {
      None
    }
    return s.solid_preview({
      sketch: sk,
      region: region.key,
      amount: a.number(2),
      second: a.number(3),
      tool,
      mode,
      stop,
    })
  }
  let k = a.key_at(s, 0)
  let id = k.occurrence
  let op : Op = match a.op {
    Replicate | Routes | Surfaces | Components => fail("Choose a profile tool")
    Solid
    | Attach
    | Actuate
    | Travel
    | Weight
    | Measure
    | Surface
    | SurveyModel
    | Construct
    | Interference
    | Tolerances
    | Flange
    | Library
    | Member
    | Plastic
    | Drawings
    | Results => fail("Select a solid operation")
    Drill => {
      let depth = a.number(3)
      let entry : @brep.HoleEntry = match a.choices[0] {
        0 => Plain
        1 => Counterbore(a.number(4), a.number(5))
        2 => Countersink(a.number(4), a.number(5))
        n => RoundThread(a.number(4), a.number(5), n == 4)
      }
      Direct(
        k,
        Drill({
          u: a.number(1),
          v: a.number(2),
          diameter: a.number(0),
          depth: if depth == 0 {
            None
          } else {
            Some(depth)
          },
          entry,
        }),
      )
    }
    Rows => {
      let n = a.index(2) + 1
      guard n >= 2 && n <= 64 else { fail("Use 2 to 64 holes") }
      let entry : @brep.HoleEntry = if a.choices[1] == 0 {
        Plain
      } else {
        RoundThread(a.number(4), a.number(5), a.choices[1] == 2)
      }
      Row(k, {
        diameter: a.number(0),
        pitch: a.number(1),
        count: n,
        shift: a.number(3),
        entry,
        style: a.choices[0],
      })
    }
    Hollow => {
      let (_, rest) = a.key_list(s)
      if rest.is_empty() {
        Direct(k, Hollow(a.number(0), None))
      } else {
        Finish(k, Openings(rest, a.number(0)))
      }
    }
    RoundEdges => {
      let (_, rest) = a.key_list(s)
      Direct(
        k,
        if a.choices[0] == 0 {
          Fillet(a.number(0), rest)
        } else {
          Chamfer(a.number(0), rest)
        },
      )
    }
    FaceChange =>
      Direct(
        k,
        match a.choices[0] {
          0 => Offset(a.number(0))
          1 => Move(v(a.number(0), a.number(1), a.number(2)))
          2 => Diameter(a.number(0))
          3 => Heal
          4 => MatchFace(a.key_at(s, 1), 0, a.number(0))
          6 => Replace(a.key_at(s, 1), a.number(0))
          _ => Slice(a.number(0), true)
        },
      )
  }
  rebuild(t.add(id, op), Some(d))
}

///|
#derive(FromJson, ToJson)
priv struct Row {
  diameter : Double
  pitch : Double
  count : Int32
  shift : Double
  entry : @brep.HoleEntry
  style : Int32
}

///|
fn Row::lower(
  r : Row,
  key : @brep.Reference,
  id : String,
  body : Json,
) -> Json raise {
  guard r.pitch > 0 &&
    r.count >= 2 &&
    r.count <= 64 &&
    r.style >= 0 &&
    r.style <= 3 else {
    fail("Invalid hole pattern")
  }
  let n = if r.style == 3 { 2 } else { r.count }
  let mut result = body
  for i in 0..<n {
    let u = (i.to_double() - (n - 1).to_double() / 2) * r.pitch
    let angle = 2.0 * @math.PI * i.to_double() / n.to_double()
    let (x, y) = match r.style {
      1 => (r.shift, u)
      2 => (r.pitch * @math.cos(angle), r.pitch * @math.sin(angle) + r.shift)
      _ => (u, r.shift)
    }
    let e = @brep.Edit::Drill({
      u: x,
      v: y,
      diameter: r.diameter,
      depth: None,
      entry: r.entry,
    })
    result = [
      "Direct",
      Json(id + "-hole-" + i.to_string()),
      Json(key),
      Json(e),
      result,
    ]
  }
  result
}
