///|
// Use the hit triangle only to identify a stock datum. Never persist its
// indices or infer a new sketch plane from tessellated geometry.
fn picked_face(base : Stock, hit : V) -> String {
  if !exists(hit) {
    return ""
  }
  let inverse_pose : Pose? = if exists(prop(hit, "frame")) {
    let frame : Pose = @json.from_json(parsed(prop(hit, "frame"))) catch {
      _ => return ""
    }
    Some(frame.inverse())
  } else {
    None
  }
  for face in ["+Z", "-Z", "+X", "-X", "+Y", "-Y"] {
    let p = plane(base, face) catch { _ => continue }
    let axis = ["x", "y", "z"][p.axis]
    let target = (if inverse_pose is Some(_) {
        0.0
      } else {
        scalar(prop(hit, "origin"), axis)
      }) +
      (if p.positive { p.span } else { 0 })
    let mut aligned = true
    for vertex in @host.entries(prop(hit, "vertices")) {
      let pos = if inverse_pose is Some(inverse) {
        let q = inverse.point(
          vec(scalar(vertex, "0"), scalar(vertex, "1"), scalar(vertex, "2")),
        )
        [q.x, q.y, q.z][p.axis]
      } else {
        @host.number(@host.lookup(vertex, v(p.axis)))
      }
      if (pos - target).abs() > 0.0001 {
        aligned = false
        break
      }
    }
    if aligned {
      return face
    }
  }
  ""
}

///|
fn revise_features(
  parent : V,
  action : V,
  part : V,
  submit : V,
  creating : Bool,
  link : V,
) -> Unit {
  let context = context_for(link, prop(action, "id"))
  let tree = decode(parsed(prop(action, "tree"))) catch { _ => return }
  button(parent, l("Edit features", "编辑特征"), fn() {
    panel(
      { ..tree, steps: tree.steps.copy(), },
      string(part),
      "",
      fn(updated) {
        if exists(prop(action, "intent")) {
          let r = receipt(parsed(prop(action, "intent"))) catch { _ => return }
          invoke(submit, [
            assisted(
              prop(action, "id"),
              updated,
              { ..r, manual: true, },
              creating,
              context~,
            ),
          ])
          |> ignore
          return
        }
        invoke(submit, [
          feature_actions(prop(action, "id"), updated, None, creating, context~),
        ])
        |> ignore
      },
      context~,
    )
  })
  |> ignore
}

///|
fn describe(f : Feature) -> String {
  let label = f.id.to_string() + " · " + name(f.operation)
  if !f.enabled {
    return label + l(" · suppressed", " · 已抑制")
  }
  match f.operation {
    Round(d) | Chamfer(d) | Shell(d) => label + " " + d.to_string() + " mm"
    Through(s) | Pocket(s, _) | Extrude(s, _) => {
      let size = match s.profile {
        Circle(d) => "Ø" + d.to_string()
        Rectangle(w, h) | Slot(w, h) => w.to_string() + " × " + h.to_string()
      }
      let depth = match f.operation {
        Pocket(_, h) | Extrude(_, h) => " × " + h.to_string()
        _ => ""
      }
      let pattern = match s.pattern {
        Single => ""
        MirrorU => l(" · mirror U", " · U 镜像")
        MirrorV => l(" · mirror V", " · V 镜像")
        Four => l(" · mirror ×4", " · 双轴镜像 ×4")
        Linear(n, x, y) =>
          l(" · linear ×", " · 线性 ×") +
          n.to_string() +
          " (" +
          x.to_string() +
          ", " +
          y.to_string() +
          ")"
        Circular(n) => l(" · circular ×", " · 圆周 ×") + n.to_string()
      }
      fn position(a : String, x : Double) -> String {
        (match a {
          "min" => l("min", "起边")
          "max" => l("max", "末边")
          _ => l("centre", "中心")
        }) +
        " " +
        x.to_string()
      }
      label +
      " · " +
      s.face +
      " · " +
      size +
      depth +
      " mm" +
      pattern +
      " · " +
      position(s.anchor_u, s.u) +
      " / " +
      position(s.anchor_v, s.v)
    }
  }
}

///|
fn dims(base : Stock) -> String {
  match base {
    Box(w, d, h) =>
      w.to_string() + " × " + d.to_string() + " × " + h.to_string()
    Cylinder(d, _, h, _) => "Ø" + d.to_string() + " × " + h.to_string()
  }
}

///|
fn describe_features(
  block : V,
  def : V,
  action : V,
  existing : Bool,
  preview : V,
) -> Unit {
  let t = decode(parsed(prop(action, "tree"))) catch { _ => return }
  let old = if exists(prop(def, "featureTree")) {
    decode(parsed(prop(def, "featureTree"))) catch {
      _ => return
    }
  } else {
    let base : Stock = @json.from_json(parsed(prop(def, "shape"))) catch {
      _ => return
    }
    Tree::{ base, steps: [], next_id: 1, rules: [], }
  }
  let context = context_for(prop(def, "assemblyLink"), prop(action, "id"))
  if context is Some(c) {
    el(block, "strong", l("Linked to ", "联动装配 ") + c.names[0], "")
    |> ignore
  }
  if exists(prop(action, "intent")) {
    let r = receipt(parsed(prop(action, "intent"))) catch { _ => return }
    el(block, "p", r.request, "ai-request") |> ignore
    el(
      block,
      "small",
      r.model +
      (if r.manual {
        l(" · edited by hand", " · 已手动修改")
      } else {
        l(" · local proposal", " · 本机提议")
      }),
      "",
    )
    |> ignore
    let title = l("Edit request", "修改描述")
    button(block, title, fn() {
      intent_dialog(
        title,
        if existing {
          Some(old)
        } else {
          None
        },
        if existing {
          text(def, "part")
        } else {
          ""
        },
        r.face,
        Some(r),
        fn(updated, intent) {
          invoke(preview, [
            assisted(prop(action, "id"), updated, intent, !existing, context~),
            undef(),
            v(false),
          ])
          |> ignore
        },
        assembly=context,
      )
    })
    |> ignore
  }
  let size = if Json(t.base) == Json(old.base) {
    dims(t.base)
  } else {
    dims(old.base) + " → " + dims(t.base)
  }
  el(block, "p", text(def, "part") + " · " + size + " mm", "") |> ignore
  if Json(t.rules) != Json(old.rules) || !t.rules.is_empty() {
    el(block, "h3", l("Constraints", "约束"), "") |> ignore
    for rule in old.rules {
      if !t.rules.any(r => Json(rule) == Json(r)) {
        el(block, "p", "− " + rule_summary(old, rule), "") |> ignore
      }
    }
    for rule in t.rules {
      let prefix = if old.rules.any(r => Json(r) == Json(rule)) {
        ""
      } else {
        "+ "
      }
      el(block, "p", prefix + rule_summary(t, rule), "ft-evidence") |> ignore
    }
  }
  for i, step in t.steps {
    let mut previous : Feature? = None
    for f in old.steps {
      if f.id == step.id {
        previous = Some(f)
        break
      }
    }
    let before = match previous {
      Some(f) if Json(f) != Json(step) => describe(f) + " → "
      Some(_) if i < old.steps.length() && step.id == old.steps[i].id =>
        continue
      Some(_) => l("Reordered · ", "已调整顺序 · ")
      None => "+ "
    }
    el(block, "p", before + describe(step), "") |> ignore
  }
  for step in old.steps {
    if !t.steps.any(f => f.id == step.id) {
      el(block, "p", "− " + describe(step), "") |> ignore
    }
  }
}

///|
// Show only changed local dimensions outside the part being edited.
// The normal impact list remains authoritative for rechecks.
fn context_changes(block : V, action : V, before : V, after : V) -> Unit {
  guard context_for(before, prop(action, "id")) is Some(old) else { return }
  if text(action, "mode") == "unlink" {
    if old.trees.any(t => t.rules.any(r => r is Reference(_, _, _, _, _))) {
      el(
        block,
        "p",
        l(
          "Part references will be removed. Current sizes and local rules stay.",
          "将移除跨零件引用，保留当前尺寸和局部约束。",
        ),
        "",
      )
      |> ignore
    }
    return
  }
  guard context_for(after, prop(action, "id")) is Some(next) else { return }
  for i, t in next.trees {
    if i == next.index && text(action, "kind") == "memberFeatures" {
      continue
    }
    let rows = dimensions(old.trees[i])
    let base = dimensions(next.members[i].tree)
    for d in dimensions(t) {
      if base.any(r => r.key == d.key) {
        continue
      }
      if rows.search_by(r => r.key == d.key) is Some(j) &&
        rows[j].value != d.value {
        el(
          block,
          "p",
          next.names[i] +
          " · " +
          d.label +
          " · " +
          snap(rows[j].value).to_string() +
          " → " +
          snap(d.value).to_string() +
          " mm",
          "ft-evidence",
        )
        |> ignore
      }
    }
  }
}
