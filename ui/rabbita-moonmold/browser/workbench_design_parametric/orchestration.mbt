///|
#derive(FromJson, ToJson)
priv struct TaskRef {
  plan_request_id : String
  attempt_id : String
  request_digest : String
  task_id : String
  owner_id : String
}

///|
#derive(FromJson, ToJson)
priv struct DesignPlan {
  kind : String
  id : String
  request : String
  session : String
  model : String
  manual : Bool
  task : TaskRef?
  steps : Array[Instruction]
}

///|
fn matches_pattern(s : String, pattern : String) -> Bool {
  truthy(call(create("RegExp", [v(pattern)]), "test", [v(s)]))
}

///|
fn TaskRef::valid(t : TaskRef) -> Bool {
  [t.plan_request_id, t.attempt_id, t.task_id, t.owner_id]
  .iter()
  .all(s => s.length() > 0 && s.length() <= 512) &&
  matches_pattern(t.request_digest, "^sha256:[0-9a-f]{64}$")
}

///|
// Project files stay local. Read only the portable identity and task list.
fn project_tasks(raw : V) -> Array[(TaskRef, String)] raise {
  guard text(raw, "contract_id") == "moonproj.project-plan-artifact.v1" &&
    text(raw, "operation_ref") == "moonproj/project.plan.prepare@0.1.0" &&
    text(raw, "output_schema_ref") == "moonproj/project-plan-artifact@1.0.0" &&
    text(raw, "claim_ceiling") == "digital-artifact" &&
    truthy(call(global_value("Array"), "isArray", [prop(raw, "tasks")])) else {
    fail("Expected MoonProj plan")
  }
  let out = []
  let seen : Map[String, Bool] = Map([])
  fn required(row : V, key : String) -> String raise {
    guard @host.type_name(prop(row, key)) == "string" else {
      fail("Missing field")
    }
    text(row, key)
  }
  for row in @host.entries(prop(raw, "tasks")) {
    let t : TaskRef = {
      plan_request_id: required(raw, "plan_request_id"),
      attempt_id: required(raw, "attempt_id"),
      request_digest: required(raw, "request_digest"),
      task_id: required(row, "task_id"),
      owner_id: required(row, "owner_id"),
    }
    let name = required(row, "name")
    guard t.valid() &&
      !seen.contains(t.task_id) &&
      name.length() > 0 &&
      name.length() <= 1500 else {
      fail("Invalid task")
    }
    seen[t.task_id] = true
    out.push((t, name))
  }
  guard !out.is_empty() else { fail("No tasks") }
  out
}

///|
fn design_record(raw : Json) -> DesignPlan raise {
  let d : DesignPlan = @json.from_json(raw)
  guard raw == Json(d) &&
    d.kind == "designPlan" &&
    matches_pattern(d.id, "^i[1-9][0-9]{0,9}$") &&
    matches_pattern(
      d.session,
      "^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$",
    ) &&
    d.model == "qwen3:4b-instruct" &&
    string(call(v(d.request), "trim", [])) != "" &&
    d.request.length() <= 1500 &&
    !(d.task is Some(t) && !t.valid()) else {
    fail("Invalid design plan")
  }
  d
}

///|
priv struct Construction {
  actions : V
  count : Int32
  overlaps : Int32
}

///|
fn linked_design(
  steps : Array[Instruction],
  serial : Int32,
) -> Construction raise {
  let base = [steps[0]]
  if steps.length() > 1 && steps[1].op == "mounts" {
    base.push(steps[1])
  }
  let spec = compile_assembly(None, { steps: base, question: "", })
  let members = spec.members()
  let c : Context = {
    serial,
    index: 0,
    members,
    trees: members.map(m => m.tree),
    names: members.map(_ => ""),
  }
  let root = c.id(0)
  let change : AssemblyChange = {
    kind: "assembly",
    id: root,
    mode: "create",
    spec,
    brief: Manual,
  }
  let actions = sequence([native(Json(change))])
  for i in base.length()..<steps.length() {
    let step = steps[i]
    let (index, face) = match step.op {
      "wall_slot" if spec.family == "enclosure" => (0, "+X")
      "vent_row" => (1, "+Z")
      _ => fail("Place mounts before wall slots and lid vents")
    }
    let target = { ..c, index, }
    let tree = compile_plan(
      Some(c.trees[index]),
      face,
      -1,
      { steps: [step], question: "", },
      context=Some(target),
    )
    c.trees[index] = tree
    let edit = feature_actions(
      v(c.id(index)),
      tree,
      None,
      false,
      context=Some(target),
    )
    call_void(actions, "push", [prop(edit, "0")])
  }
  { actions, count: members.length(), overlaps: 0, }
}

///|
fn connection(step : Instruction, parts : Array[Component]) -> Coupling raise {
  let (source, target, joint) = match (step.op, step.args) {
    ("stack", [_, gap]) if gap >= 0 => ("+Z", "-Z", Distance(gap))
    ("hinge_x", [_, a, b, x]) => ("X", "X", Revolute(a, b, x))
    ("slide_z", [_, a, b, x]) => ("Z", "Z", Slider(a, b, x))
    _ => fail("Check the connection and gap")
  }
  let p = step.args[0]
  guard p >= 1 && p <= parts.length().to_double() && p.to_int().to_double() == p else {
    fail("Choose an earlier parent part")
  }
  {
    parent: parts[p.to_int() - 1].id,
    source,
    target,
    joint,
    offset: vec(0, 0, 0),
    clocking: 0,
    size: Independent,
  }
}

///|
// Each new stock starts a part scope. Only backwards parent references
// are expressible. Targets, occurrence ids and local frames are compiler owned.
fn construct(steps : Array[Instruction], serial : Int32) -> Construction raise {
  guard !steps.is_empty() &&
    steps.length() <= 12 &&
    steps
    .iter()
    .all(s => s.args.length() <= 6 && s.args.iter().all(x => x.abs() <= 2000000)) else {
    fail("Check the design steps and dimensions")
  }
  if steps[0].op is ("plates" | "enclosure") {
    return linked_design(steps, serial)
  }
  let parts : Array[Component] = []
  let mates : Array[MateEdit] = []
  let mut i = 0
  while i < steps.length() {
    let stock = steps[i]
    guard stock.op is ("box" | "cylinder" | "bracket") else {
      fail("Start with a box or cylinder")
    }
    let features = [stock]
    let mut link : Coupling? = None
    i += 1
    while i < steps.length() &&
          !(steps[i].op is ("box" | "cylinder" | "bracket")) {
      let step = steps[i]
      match step.op {
        "stack" | "hinge_x" | "slide_z" => {
          guard link is None else { fail("Use one connection per child part") }
          link = Some(connection(step, parts))
        }
        "follow_width" => {
          guard link is Some(m) &&
            m.size is Independent &&
            step.args is [scale, extra] else {
            fail("Link width once after a connection")
          }
          link = Some({ ..m, size: Follow("width", "width", scale, extra), })
        }
        _ => features.push(step)
      }
      i += 1
    }
    let tree = compile_plan(None, "+Z", -1, { steps: features, question: "", })
    let id = "i" + (serial + parts.length()).to_string()
    let placement = match link {
      Some(m) => Attach(m)
      None if parts.is_empty() => Ground
      _ => fail("Connect each additional part to an earlier part")
    }
    parts.push({
      geometry: None,
      seed: None,
      peers: Map([]),
      grouped: false,
      id,
      name: id,
      tree: Some(tree),
      pose: identity(),
    })
    mates.push({ kind: "mate", id, placement, })
  }
  let solved = resolve_mates(parts, mates)
  let actions = sequence([])
  let mut overlaps = 0
  for index, part in solved {
    guard part.tree is Some(tree) else { fail("Missing stock") }
    if (part.extent().x - parts[index].extent().x).abs() > 0.000001 {
      fail("Part width conflicts with its width link")
    }
    for j in 0..<index {
      let other = solved[j]
      if stock_overlap(part, other) &&
        !nominal_bore(part, other) &&
        !nominal_bore(other, part) {
        overlaps += 1
      }
    }
    for a in @host.entries(feature_actions(v(part.id), tree, None, true)) {
      call_void(actions, "push", [a])
    }
    if parts.length() > 1 {
      call_void(actions, "push", [native(Json(mates[index]))])
    }
  }
  { actions, count: parts.length(), overlaps, }
}

///|
fn expand_design(state : V, raw : V) -> V {
  try {
    let plan = design_record(parsed(raw))
    let serial = scalar(state, "serial").to_int() + 1
    guard text(state, "type") == "scene" && plan.id == "i" + serial.to_string() else {
      fail("Stale design target")
    }
    construct(plan.steps, serial).actions
  } catch {
    e => @host.throw_value(create("Error", [v(message(e))]))
  }
}
