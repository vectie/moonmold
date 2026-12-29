///|
// Keep the placement and surrounding operations on both sides of
// a cut. Tool numbers explain the location in this revision only.
priv struct RimStep {
  name : String
  key : Json
  radius : Double
  profile : (Double, Double)?
  law : Array[(Double, Double)]?
  stock : Json
  frame : @solid.Frame
  cuts : Int32
  tools : Array[Int32]
  wrap : (Json) -> Json
}

///|
fn rim_operation(radius : Double, profile : (Double, Double)?) -> Json {
  match profile {
    Some((mid, end)) => ["VaryRadius", radius, mid, end]
    None => ["Fillet", radius, []]
  }
}

///|
fn RimStep::operand(step : RimStep, key : Json?) -> Json {
  match key {
    Some(pick) if step.law is Some(rows) =>
      ["Finish", step.name, pick, ["RadiusLaw", Json(rows)], step.stock]
    Some(pick) =>
      [
        "Direct",
        step.name,
        pick,
        rim_operation(step.radius, step.profile),
        step.stock,
      ]
    None => step.stock
  }
}

///|
fn RimStep::replace(step : RimStep, key : Json?) -> Json {
  (step.wrap)(step.operand(key))
}

///|
fn rim_steps(shape : Json) -> Array[RimStep] raise {
  let steps = []
  fn walk(
    node : Json,
    frame : @solid.Frame,
    cuts : Int32,
    branch : Array[Int32],
    wrap : (Json) -> Json,
  ) -> Unit raise {
    guard node is Array(args) else { return }
    if placed_child(node, frame) is Some((i, next)) {
      return walk(args[i], next, cuts, branch, wrapped(wrap, args, i))
    }
    match node {
      ["Feature", _, _] =>
        walk(args[2], frame, cuts, branch, wrapped(wrap, args, 2))
      ["Cut", _, Array(tools)] => {
        walk(
          args[1],
          frame,
          cuts + tools.length(),
          branch,
          wrapped(wrap, args, 1),
        )
        let replace_tools = wrapped(wrap, args, 2)
        for i, tool in tools {
          walk(
            tool,
            frame,
            0,
            branch + [i + 1],
            wrapped(replace_tools, tools, i),
          )
        }
      }
      ["Direct" | "Finish" as kind, String(name), key, op, stock] => {
        walk(stock, frame, cuts, branch, wrapped(wrap, args, 4))
        let (radius, profile, law) = match (kind, op) {
          ("Direct", ["Fillet", Number(r, ..), []]) => (r, None, None)
          (
            "Direct",
            ["VaryRadius", Number(r, ..), Number(mid, ..), Number(end, ..)],
          ) => (r, Some((mid, end)), None)
          ("Finish", ["RadiusLaw", data]) => {
            let rows : Array[(Double, Double)] = @json.from_json(data)
            guard rows.get(0) is Some((_, r)) else {
              fail("Missing radius profile")
            }
            (r, None, Some(rows))
          }
          _ => return
        }
        steps.push(RimStep::{
          profile,
          law,
          name,
          key,
          radius,
          stock,
          frame,
          cuts,
          tools: branch,
          wrap,
        })
      }
      _ => ()
    }
  }
  walk(shape, @solid.identity(), 0, [], x => x)
  steps
}

///|
// Compare complete named wires before applying an edit. A remaining
// point on one child cannot establish that a formerly whole path survived.
priv struct RimReview {
  name : String
  radius : Double
  profile : (Double, Double)?
  law : Array[(Double, Double)]?
  frame : @solid.Frame
  cuts : Int32
  tools : Array[Int32]
  mut result : Bool
  mut detail : @solid.Mesh?
  previous : Array[@brep.Curve]
  previous_count : Int32
  was_closed : Bool
  candidates : Array[Rim]
  stock : @solid.Mesh
  build : (@brep.Reference?) -> (Json, Json)
  index : Int32
  back : RimReview?
  mut next : (Int32, RimReview)?
  mut preview : (Int32, Model)?
  mut angle : String
}

///|
fn Desk::review_rim(
  d : Desk,
  draft : Json,
  start~ : Int32 = 0,
  continuing~ : Bool = false,
) -> RimReview? raise {
  let old = d.model.parts[d.selected]
  guard draft is Object(root) &&
    root.get("objects") is Some(Array(rows)) &&
    rows.get(d.selected) is Some(Object(item)) &&
    item.get("id") == Some(Json(old.id)) &&
    item.get("shape") is Some(shape) else {
    return None
  }
  let index = d.selected
  let before = rim_steps(old.shape)
  let after = rim_steps(shape)
  for i in start..<after.length() {
    let step = after[i]
    guard before.search_by(p => p.name == step.name && p.key == step.key)
      is Some(j) &&
      before[j].stock != step.stock else {
      continue
    }
    fn build(choice : @brep.Reference?) -> (Json, Json) {
      let replacement = item.copy()
      let operand = step.operand(choice.map(p => Json(p)))
      replacement["shape"] = (step.wrap)(operand)
      let objects = rows.copy()
      objects[index] = Json::object(replacement)
      let doc = root.copy()
      doc["objects"] = Json::array(objects)
      (Json::object(doc), operand)
    }
    if review_step(before[j], step, i, build, continuing) is Some(r) {
      return Some(r)
    }
  }
  None
}

///|
fn review_step(
  prior : RimStep,
  step : RimStep,
  index : Int32,
  build : (@brep.Reference?) -> (Json, Json),
  continuing : Bool,
) -> RimReview? raise {
  let key : @brep.Reference = @json.from_json(step.key)
  let original = @scene.boundary(prior.stock)
  fn matching(b : @brep.Body) {
    rims(b, key.occurrence).filter(p => key.same_supports(p.key))
  }
  let prior_paths = matching(original)
  let previous_count = prior_paths.length()
  guard previous_count > 0 else { return None }
  let body = @scene.boundary(step.stock)
  let candidates = matching(body)
  // A merged loop can retain the second witness and still extend
  // beyond the old path. After a repair, show every later round on
  // the changed stock, even when picks used different occurrence names.
  if !continuing &&
    candidates.length() == previous_count &&
    candidates.any(c => c.key.owners == key.owners) &&
    candidates.filter(c => c.closed).length() ==
    prior_paths.filter(c => c.closed).length() {
    let same = try {
      ignore(body.locate(key.occurrence, key))
      true
    } catch {
      _ =>
        try {
          ignore(body.rolling_station(key))
          true
        } catch {
          _ => false
        }
    }
    if same {
      return None
    }
  }
  // Recover the original sharp edge even when a height edit moved it.
  let k = original.locate(key.occurrence, key) catch {
    _ => original.rolling_station(key).0
  }
  let edge = original.edges[k].curve
  guard prior_paths.search_by(p => {
      p.paths.any(c => c == edge || c == edge.reverse())
    })
    is Some(which) else {
    fail("Missing original path")
  }
  let previous = prior_paths[which].paths
  Some({
    was_closed: prior_paths[which].closed,
    name: step.name,
    index,
    back: None,
    next: None,
    frame: step.frame,
    cuts: step.cuts,
    tools: step.tools,
    result: false,
    detail: None,
    radius: step.radius,
    profile: step.profile,
    law: step.law,
    previous,
    previous_count,
    candidates,
    stock: body.mesh(density=48),
    build,
    preview: None,
    angle: "top",
  })
}

///|
fn Desk::rim_edit(
  d : Desk,
  r : RimReview,
  action : String,
  fields : Map[String, String],
) -> Unit raise {
  match action {
    "cancel" => d.pending = None
    "language" => d.zh = !d.zh
    "top" | "iso" | "front" | "right" => r.angle = action
    "show-cutter" | "show-result" => {
      guard !r.tools.is_empty() && r.preview is Some(_) else {
        fail("Preview the complete cut first")
      }
      r.result = action == "show-result"
    }
    "preview-rim" | "preview-sharp" => {
      let (index, key) = if action == "preview-sharp" {
        (-1, None)
      } else {
        guard fields.get("rim") is Some(raw) else { fail("Choose a path") }
        let n = @string.parse_int(raw)
        guard r.candidates.get(n) is Some(path) else { fail("Choose a path") }
        (n, Some(path.key))
      }
      let (draft, operand) = (r.build)(key)
      // Removing a round shifts the next step into this slot. Only
      // expose a committable model after all descendants have replayed.
      let start = if key is None { r.index } else { r.index + 1 }
      let later = d.review_rim(draft, start~, continuing=true)
      // A sibling cutter lives in an independent operand. Its stock
      // cannot stand in for this operation's intermediate preview.
      let detail = if !r.tools.is_empty() ||
        (later is Some(other) && !other.tools.is_empty()) {
        if key is None {
          Some(r.stock)
        } else {
          Some(@scene.boundary(operand).mesh(density=48))
        }
      } else {
        None
      }
      if later is Some(next) {
        r.result = false
        r.next = Some((index, next))
        r.preview = None
      } else {
        let model = compile_model(draft)
        r.preview = Some((index, model))
        r.next = None
      }
      r.detail = detail
    }
    "next-rim" => {
      guard r.next is Some((_, next)) else { fail("Preview a path first") }
      d.pending = Some(Rims({ ..next, back: Some(r), angle: r.angle, }))
    }
    "back-rim" => {
      guard r.back is Some(previous) else { fail("No earlier choice") }
      previous.angle = r.angle
      d.pending = Some(Rims(previous))
    }
    "accept-rim" => {
      guard r.preview is Some((_, model)) else { fail("Preview a path first") }
      d.accept(model, d.selected)
      d.pending = None
    }
    _ => fail("Apply or discard the draft first")
  }
}

///|
fn RimReview::view(r : RimReview, index : Int32) -> @format.Viewport raise {
  let (eye, up) = camera_at(r.angle)
  if r.result && r.preview is Some((_, model)) {
    let part = model.parts[index]
    return @format.viewport([(part.mesh, part.color)], 896, 672, eye, up)
  }
  let mesh = match (r.next, r.preview) {
    _ if r.detail is Some(mesh) => mesh
    (Some((_, next)), _) =>
      next.stock.transform(r.frame.inverse().then(next.frame))
    (_, Some((_, model))) =>
      model.parts[index].mesh.transform(r.frame.inverse())
    _ => r.stock
  }
  // A later cut can remove a whole side. Keep the uncut footprint in
  // view so a path stays under the same button as previews change.
  let fit = if r.cuts > 0 && (r.preview is Some(_) || r.next is Some(_)) {
    r.stock.vertices.copy()
  } else {
    []
  }
  for curves in [r.previous] + r.candidates.map(c => c.paths) {
    for c in curves {
      for j in 0..<=32 {
        fit.push(c.at(j.to_double() / 32))
      }
    }
  }
  @format.viewport([(mesh, 0x477d87)], 896, 672, eye, up, handles=fit)
}
