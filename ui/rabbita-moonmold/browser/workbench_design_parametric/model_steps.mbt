///|
// Both entry points open the producer in the current definition. In
// particular a revision label never supplies an obsolete copy of a sketch.
fn model_steps(
  g : Geometry,
  def : V,
  id : V,
  allowed : V,
  submit : V,
  state : V,
) -> Array[(String, String, () -> Unit)] {
  let context = context_for(prop(def, "assemblyLink"), id)
  let edits = []
  for i, layer in g.layers {
    edits.push(
      (
        "g" + layer.id.to_string(),
        layer.title(),
        fn() {
          if truthy(invoke(allowed, [])) {
            section_editor(g, def, submit, state, focus=i)
          }
        },
      ),
    )
  }
  let tree = support_tree(def) catch { _ => None }
  if tree is Some(t) &&
    (!exists(prop(def, "assemblyLink")) || context is Some(_)) {
    fn open_feature(i : Int32) -> Unit {
      if !truthy(invoke(allowed, [])) {
        return
      }
      panel(
        { ..t, steps: t.steps.copy(), },
        text(def, "part"),
        "",
        fn(updated) {
          invoke(submit, [feature_actions(id, updated, None, false, context~)])
          |> ignore
        },
        focus=i,
        context~,
      )
    }
    if !t.rules.is_empty() {
      edits.push(
        ("constraints", l("Constraints", "约束"), fn() { open_feature(-2) }),
      )
    }
    edits.push(("~", l("Stock", "基体"), fn() { open_feature(-1) }))
    for i, step in t.steps {
      let tag = "f" + step.id.to_string()
      edits.push((tag, "f" + describe(step), fn() { open_feature(i) }))
    }
  }

  edits
}

///|
fn mount_steps(
  rail : V,
  def : V,
  id : V,
  allowed : V,
  submit : V,
  state : V,
) -> Unit {
  let g : Geometry = if exists(prop(def, "geometry")) {
    let prior = geometry_record(prop(def, "geometry")) catch { _ => return }
    { ..prior, id: string(id), }
  } else {
    { kind: "geometry", id: string(id), create: false, next: 1, layers: [], }
  }
  if exists(prop(def, "assemblyLink")) {
    mount_assembly(rail, prop(def, "assemblyLink"), id, allowed, submit)
  }
  let steps = model_steps(g, def, id, allowed, submit, state)
  for layer in [false, true] {
    for (tag, label, open) in steps {
      if tag.has_prefix("g") != layer {
        continue
      }
      let b = button(rail, label, open)
      call_void(b, "setAttribute", [v("data-step"), v(tag)])
      let consumers = g.dependents(state, tag)
      if !consumers.is_empty() {
        el(rail, "small", l("Used by ", "用于 ") + consumers.join(", "), "")
        |> ignore
      }
    }
  }
  let mates = placements_of(state) catch { _ => [] }
  for m in mates {
    if m.id == string(id) {
      mount_mate(rail, state, id, allowed, submit)
      el(rail, "small", mate_summary(m), "") |> ignore
    }
  }
}

///|
fn action_label(a : V, prev : V) -> String {
  action_description(a, prev) catch {
    _ => ""
  }
}

///|
fn action_description(a : V, prev : V) -> String raise {
  match text(a, "kind") {
    "guideEdit" => guide_label(prop(a, "edit"))
    "geometry" => {
      let g = geometry_record(a) catch { _ => return "" }
      let old = if exists(prev) {
        @host.entries(prop(prev, "layers"))
      } else {
        []
      }
      let labels = []
      for i, s in g.layers {
        if i < old.length() &&
          parsed(old[i]) == parsed(@host.lookup(prop(a, "layers"), v(i))) {
          continue
        }
        labels.push(s.title())
      }
      if old.length() > g.layers.length() {
        labels.push(l("Remove operation", "移除操作"))
      }
      if labels.is_empty() {
        l("Profile solid", "轮廓实体")
      } else {
        labels.join(", ")
      }
    }
    "memberFeatures" | "featureTree" | "assistedFeatures" => {
      let tree = decode(parsed(prop(a, "tree"))) catch { _ => return "" }
      let labels = []
      let old = if exists(prev) {
        @host.entries(get(prev, "tree.steps"))
      } else {
        []
      }
      for i, f in tree.steps {
        if i < old.length() &&
          parsed(old[i]) == parsed(@host.lookup(get(a, "tree.steps"), v(i))) {
          continue
        }
        labels.push("f" + describe(f))
      }
      if old.length() > tree.steps.length() {
        labels.push(l("Remove feature", "移除特征"))
      }
      if labels.is_empty() {
        l("Stock or constraints", "基体或约束")
      } else {
        labels.join(", ")
      }
    }
    "mate" => {
      let m : MateEdit = @json.from_json(parsed(a)) catch { _ => return "" }
      mate_summary(m)
    }
    "assembly" => l("Assembly", "装配")
    "designPlan" => l("Design plan", "设计方案")
    _ => ""
  }
}
