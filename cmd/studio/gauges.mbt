///|
fn Command::checking(op : Command) -> Bool {
  op
  is (Weight
  | Measure
  | Surface
  | Interference
  | Tolerances
  | Results
  | SurveyModel)
}

///|
fn Station::inspect(a : Station, s : Studio) -> Design raise {
  let d = s.design
  let t = d.timeline
  let checks = t.gauges.unwrap_or([]).copy()
  if a.op == Results {
    let i = a.index(0)
    guard checks.get(i) is Some(_) else { fail("Select an inspection") }
    ignore(checks.remove(i))
  } else {
    let direction = [
        v(0, 0, 1),
        v(1, 0, 0),
        v(0, 1, 0),
        v(0, 0, -1),
        v(-1, 0, 0),
        v(0, -1, 0),
      ][a.choices[0]]
    let g : Gauge = match a.op {
      SurveyModel =>
        Survey(a.choices[1], direction, a.number(0), a.index(1) + 1)
      Weight =>
        Mass(
          d.parts[a.picks.get(0).map(p => p.part).unwrap_or(s.tree)].id,
          a.number(0),
        )
      Measure => Distance(a.key_at(s, 0), a.key_at(s, 1))
      Surface => Local(a.key_at(s, 0), direction, a.number(0), a.number(1))
      Interference =>
        Clearance(a.key_at(s, 0).occurrence, a.key_at(s, 1).occurrence)
      Tolerances =>
        Stack(
          a.picks.map(p => d.reference(p)),
          direction,
          a.number(0),
          a.number(1),
        )
      _ => fail("Select an inspection")
    }
    guard !checks.contains(g) else {
      fail(
        s.l(
          "Already saved. See Results.", "已保存，请查看检查结果。",
        ),
      )
    }
    checks.push(g)
  }
  let next = Design::{ ..d, timeline: { ..t, gauges: Some(checks), }, }
  let findings = d.findings.copy()
  if a.op == Results {
    ignore(findings.remove(a.index(0)))
  } else {
    findings.push(checks.last().unwrap().inspect(d))
  }
  { ..next, findings, }
}

///|
fn Finding::label(f : Finding, s : Studio) -> String {
  match f.disposition {
    "sample" => s.l("Local sample", "局部采样")
    "review" => s.l("Review required", "需要复核")
    "unresolved" => s.l("Unresolved", "未解析")
    "interference" => s.l("Interference", "干涉")
    "contact" => s.l("Touching", "接触")
    "within" => s.l("Within limit", "符合限值")
    "separated" => s.l("Separated", "分离")
    _ => s.l("Measured", "已测量")
  }
}
