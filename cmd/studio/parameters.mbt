///|
#derive(Eq, ToJson, FromJson)
priv enum Measure {
  Millimetres
  Degrees
  Scalar
}

///|
#derive(Eq, ToJson, FromJson)
priv enum Relation {
  Fixed(Double)
  Sum(String, String)
  Difference(String, String)
  Scale(String, String)
  Divide(String, String)
  Shorter(String, String)
  Longer(String, String)
  Diagonal(String, String)
  Rise(String, String)
  Run(String, String)
  AtLeast(String, String)
  AtMost(String, String)
  Extent(String, Int32, Double)
}

///|
#derive(Eq, ToJson, FromJson)
priv struct Parameter {
  name : String
  unit : Measure
  source : Relation
}

///|
// Preserve the occurrence and producer identity across history reorder.
// A sketch target includes the rule's operands, independent of its value.
#derive(Eq, ToJson, FromJson)
priv enum Destination {
  FeatureField(String, String, String, Int32)
  SketchRule(Int32, @sketch.Rule)
  MateGap(String, String)
  SlideLimit(String, String, Bool)
  StockOffset(String, String, Int32)
  InstanceOffset(String, Int32)
}

///|
#derive(Eq, ToJson, FromJson)
priv struct Binding {
  target : Destination
  name : String
}

///|
#derive(Eq, ToJson, FromJson)
priv struct Parameters {
  rows : Array[Parameter]
  bindings : Array[Binding]
}

///|
fn Timeline::table(t : Timeline) -> Parameters {
  t.parameters.unwrap_or({ rows: [], bindings: [], })
}

///|
fn Relation::reads(r : Relation) -> Array[String] {
  match r {
    Fixed(_) | Extent(_, _, _) => []
    Sum(a, b)
    | Difference(a, b)
    | Scale(a, b)
    | Divide(a, b)
    | Shorter(a, b)
    | Longer(a, b)
    | Diagonal(a, b)
    | Rise(a, b)
    | Run(a, b)
    | AtLeast(a, b)
    | AtMost(a, b) => [a, b]
  }
}

///|
fn Parameters::values(t : Parameters) -> Map[String, Double] raise {
  let definitions = Map([])
  for p in t.rows {
    guard !p.name.trim().is_empty() && !definitions.contains(p.name) else {
      fail("Missing or duplicate parameter " + p.name)
    }
    definitions[p.name] = p
  }
  let results : Map[String, Double] = Map([])
  let active : Map[String, Bool] = Map([])
  let path = []
  fn visit(name : String) -> Double raise {
    if results.get(name) is Some(n) {
      return n
    }
    guard definitions.get(name) is Some(p) else {
      fail("Missing parameter " + name)
    }
    guard !active.contains(name) else {
      fail("Cycle " + (path + [name]).join(" → "))
    }
    active[name] = true
    path.push(name)
    fn read(id : String, unit : Measure) -> Double raise {
      let n = visit(id)
      guard definitions[id].unit == unit else {
        fail("Incompatible units " + id + " → " + name)
      }
      n
    }
    let n = match p.source {
      Fixed(n) => n
      Sum(a, b) => read(a, p.unit) + read(b, p.unit)
      Difference(a, b) => read(a, p.unit) - read(b, p.unit)
      Scale(a, b) => read(a, p.unit) * read(b, Scalar)
      Divide(a, b) => {
        let x = visit(a)
        let y = visit(b)
        guard y != 0 &&
          (
            (definitions[a].unit == p.unit && definitions[b].unit == Scalar) ||
            (definitions[a].unit == definitions[b].unit && p.unit == Scalar)
          ) else {
          fail(name + " · check dividend units and nonzero divisor")
        }
        x / y
      }
      Shorter(a, b) => read(a, p.unit).min(read(b, p.unit))
      Longer(a, b) => read(a, p.unit).max(read(b, p.unit))
      Diagonal(a, b) => {
        let x = read(a, p.unit)
        let y = read(b, p.unit)
        (x * x + y * y).sqrt()
      }
      Rise(a, b) =>
        read(a, p.unit) * @math.sin(read(b, Degrees) * @math.PI / 180)
      Run(a, b) =>
        read(a, p.unit) * @math.cos(read(b, Degrees) * @math.PI / 180)
      AtLeast(a, b) | AtMost(a, b) => {
        let x = read(a, p.unit)
        let y = read(b, p.unit)
        if p.source is AtLeast(_, _) {
          x - y
        } else {
          y - x
        }
      }
      Extent(_, axis, n) => {
        guard p.unit == Millimetres && axis >= 0 && axis < 3 else {
          fail(name + " · measure X, Y or Z in mm")
        }
        n
      }
    }
    guard n.is_finite() else { fail("Nonfinite parameter " + name) }
    ignore(path.pop())
    active.remove(name)
    results[name] = n
    n
  }
  for p in t.rows {
    ignore(visit(p.name))
  }
  results
}

///|
fn Parameters::assign(t : Parameters, p : Parameter) -> Parameters {
  let rows = t.rows.copy()
  if rows.search_by(r => r.name == p.name) is Some(i) {
    rows[i] = p
  } else {
    rows.push(p)
  }
  { ..t, rows, }
}

///|
fn Parameters::bind(
  t : Parameters,
  target : Destination,
  name : String?,
) -> Parameters {
  let bindings = t.bindings.filter(b => b.target != target)
  if name is Some(key) {
    bindings.push({ target, name: key, })
  }
  { ..t, bindings, }
}

///|
fn Op::category(op : Op) -> String {
  match op {
    BevelPair(_, _, _, _) => "BevelPair"
    Perimeter(_, _, _) => "Perimeter"
    Repeat(r) => "Repeat" + r.kind.to_string()
    Thicken(_, _) => "Thicken"
    SewSheets(_) => "StitchSheets"
    Skin(_) => "Skin"
    Routed(r) => if Json(r.kind) is String(k) { k } else { "" }
    Formed(Fold(_, _, _, _, _, _, _, _, _)) => "Fold"
    Formed(Beam(_, _, _, _, _, _)) => "Beam"
    Formed(Bent(_)) => "Bends"
    Formed(Catalog(q)) => if Json(q.form) is String(k) { k } else { "" }
    Mold(_, _) => "Mold"
    Row(_, _) => "Row"
    Build(r) => if Json(r.tool) is String(name) { name } else { "" }
    Direct(_, Drill(_)) => "Drill"
    Direct(_, Offset(_)) => "Offset"
    Direct(_, Diameter(_)) => "Diameter"
    Direct(_, Hollow(_, _)) => "Hollow"
    Direct(_, Fillet(_, _)) => "Fillet"
    Direct(_, Chamfer(_, _)) => "Chamfer"
    Finish(_, Shell(_)) => "Shell"
    _ => ""
  }
}

///|
priv struct Site {
  target : Destination
  index : Int32
  unit : Measure
  value : Double
  label : String
}

///|
fn Timeline::sites(t : Timeline) -> Array[Site] {
  let sites : Array[Site] = []
  for i, p in t.sketches() {
    for j, rule in p.plan.rules {
      if rule.dimension() {
        sites.push({
          target: SketchRule(i, { ..rule, value: 0, }),
          index: j,
          value: rule.value,
          label: "S" +
          (i + 1).to_string() +
          " · " +
          (if Json(rule.kind) is String(name) { name } else { "" }) +
          " " +
          rule.a.to_string(),
          unit: if rule.kind is Angle {
            Degrees
          } else {
            Millimetres
          },
        })
      }
    }
  }
  for i, f in t.steps {
    if f.op is Formed(_) {
      let point = f.offset.unwrap_or(v(0, 0, 0))
      for k, n in [point.x, point.y, point.z] {
        sites.push({
          target: StockOffset(f.part, f.id, k),
          index: i,
          value: n,
          label: f.part + " · " + ["X", "Y", "Z"][k],
          unit: Millimetres,
        })
      }
    }
    for k, n in f.op.numbers() {
      let slot = match f.op {
        Routed(r) =>
          if k == 0 {
            if r.kind == Sweep {
              "Tol"
            } else {
              "H"
            }
          } else if r.kind == GridCut {
            "P"
          } else {
            "°"
          }
        Row(_, _) => ["D", "P", "V"][k]
        Direct(_, Drill(_)) => ["D", "U", "V"][k]
        Build(_) => if k == 0 { "H" } else { "2" }
        _ => (k + 1).to_string()
      }
      sites.push({
        target: FeatureField(f.part, f.id, f.op.category(), k),
        index: i,
        value: n,
        label: f.part + " / " + f.label + " · " + slot,
        unit: if f.op is Repeat({ kind: 1, .. }) ||
          (f.op is Build({ tool: Turn, .. }) && k == 0) ||
          (f.op is Build({ tool: Taper, .. }) && k == 1) ||
          (f.op is Routed({ kind: Sweep | Loft | PolarCut, .. }) && k == 1) {
          Degrees
        } else {
          Millimetres
        },
      })
    }
  }
  for i, c in t.copies() {
    let point = c.pose.origin
    for k, n in [point.x, point.y, point.z] {
      sites.push({
        target: InstanceOffset(c.name(), k),
        index: i,
        value: n,
        label: c.name() + " · " + ["X", "Y", "Z"][k],
        unit: Millimetres,
      })
    }
  }
  for i, m in t.joints() {
    if m.kind is Slider && m.channels is [channel] {
      for high in [false, true] {
        sites.push({
          target: SlideLimit(m.base.occurrence, m.follower.occurrence, high),
          index: i,
          unit: Millimetres,
          value: if high {
            channel.high
          } else {
            channel.low
          },
          label: m.follower.occurrence + (if high { " ↑" } else { " ↓" }),
        })
      }
    }
    sites.push({
      target: MateGap(m.base.occurrence, m.follower.occurrence),
      index: i,
      unit: Millimetres,
      value: m.gap,
      label: m.base.occurrence + " / " + m.follower.occurrence,
    })
  }
  sites
}

///|
fn Timeline::resolve_parameters(
  t : Timeline,
  previous : Design?,
) -> Timeline raise {
  guard t.parameters is Some(table) else { return t }
  let values = table.values()
  let sites = t.sites()
  let steps = t.steps.copy()
  let profiles = t.sketches().copy()
  let mates = t.joints().copy()
  let copies = t.copies().copy()
  let seen = []
  for b in table.bindings {
    let found = sites.filter(v => v.target == b.target)
    guard found is [site] && !seen.contains(b.target) else {
      fail("Missing or ambiguous dimension for " + b.name)
    }
    seen.push(b.target)
    guard table.rows.any(p => p.name == b.name && p.unit == site.unit) else {
      fail("Check units and parameter for " + site.label)
    }
    let n = values[b.name]
    if n == site.value {
      continue
    }
    if previous is Some(old) && old.timeline.parameters == t.parameters {
      fail("Edit " + b.name + " or unlink " + site.label)
    }
    let j = site.index
    fn coordinate(point : Vec, k : Int32) -> Vec {
      match k {
        0 => { ..point, x: n, }
        1 => { ..point, y: n, }
        _ => { ..point, z: n, }
      }
    }
    match site.target {
      StockOffset(_, _, k) => {
        let f = steps[j]
        steps[j] = {
          ..f,
          offset: Some(coordinate(f.offset.unwrap_or(v(0, 0, 0)), k)),
        }
      }
      InstanceOffset(_, k) => {
        let c = copies[j]
        copies[j] = {
          ..c,
          pose: { ..c.pose, origin: coordinate(c.pose.origin, k), },
        }
      }
      SlideLimit(_, _, high) => {
        let m = mates[j]
        let c = m.channels[0]
        mates[j] = {
          ..m,
          channels: [if high { { ..c, high: n, } } else { { ..c, low: n, } }],
        }
      }
      FeatureField(_, _, _, k) => {
        let f = steps[j]
        steps[j] = { ..f, op: f.op.replace(k, n), }
      }
      SketchRule(i, _) => {
        let p = profiles[i]
        let rules = p.plan.rules.copy()
        rules[j] = { ..rules[j], value: n, }
        profiles[i] = { ..p, plan: { ..p.plan, rules, }, }
      }
      MateGap(_, _) => mates[j] = { ..mates[j], gap: n, }
    }
  }
  {
    ..t,
    steps,
    profiles: t.profiles.map(_ => profiles),
    mates: t.mates.map(_ => mates),
    instances: t.instances.map(_ => copies),
  }
}
