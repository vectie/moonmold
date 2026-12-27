///|
fn components(state : V) -> Array[Component] raise {
  let defs : Map[String, V] = Map([])
  for d in @host.entries(get(state, "request.parts")) {
    defs[text(d, "part")] = d
  }
  let parts = []
  let ids = prop(state, "ids")
  for i, item in @host.entries(get(state, "request.assembly.instances")) {
    let name = text(item, "part")
    let def = defs[name]
    let tree = if exists(prop(def, "featureTree")) {
      Some(decode(parsed(prop(def, "featureTree"))))
    } else {
      let base : Stock? = Some(@json.from_json(parsed(prop(def, "shape")))) catch {
        _ => None
      }
      match base {
        Some(b) if (try {
            ignore(plane(b, "+Z"))
            true
          } catch {
            _ => false
          }) => Some({ base: b, steps: [], next_id: 1, rules: [], })
        _ => None
      }
    }
    parts.push(Component::{
      grouped: exists(prop(def, "assemblyLink")),
      peers: Map([]),
      seed: if tree is None {
        geometry_seed(def, tree)
      } else {
        None
      },
      geometry: if exists(prop(def, "geometry")) {
        Some(geometry_record(prop(def, "geometry")))
      } else {
        None
      },
      id: string(@host.lookup(ids, v(i))),
      name,
      pose: @json.from_json(parsed(prop(item, "frame"))),
      tree,
    })
  }
  for i, c in parts {
    if c.geometry is Some(g) && !g.dependencies().is_empty() {
      parts[i] = { ..c, peers: peer_table(state, c.id), }
    }
  }
  parts
}

///|
fn placements_of(state : V) -> Array[MateEdit] raise {
  if exists(prop(state, "mates")) {
    @json.from_json(parsed(prop(state, "mates")))
  } else {
    []
  }
}

///|
fn change_mate(mates : Array[MateEdit], a : MateEdit) -> Array[MateEdit] raise {
  let next = mates.filter(m => m.id != a.id)
  if a.placement is Release {
    guard next.length() != mates.length() else { fail("Missing mate") }
  } else {
    next.push(a)
  }
  next
}

///|
fn apply_mate(state : V, raw : V) -> Unit {
  apply_placements(state, @host.sequence([raw]))
}

///|
// All repaired locators must exist before solving the first child.
// Each input remains a checked mate action in the same journal row.
fn apply_placements(state : V, actions : V) -> Unit {
  try {
    let mut next = placements_of(state)
    let seen = []
    for raw in @host.entries(actions) {
      let data = parsed(raw)
      let a : MateEdit = @json.from_json(data)
      guard text(state, "type") == "scene" &&
        a.kind == "mate" &&
        data == Json(a) &&
        !seen.contains(a.id) else {
        fail("Invalid mate action")
      }
      next = change_mate(next, a)
      seen.push(a.id)
    }
    let before = components(state)
    let after = resolve_mates(before, next)
    install_poses(state, before, after)
    set(state, "mates", native(Json(next)))
  } catch {
    e => @host.throw_value(create("Error", [v(message(e))])) |> ignore
  }
}

///|
fn install_poses(
  state : V,
  before : Array[Component],
  solved : Array[Component],
) -> Unit raise {
  let defs : Map[String, V] = Map([])
  for d in @host.entries(get(state, "request.parts")) {
    defs[text(d, "part")] = d
  }
  for i, c in solved {
    let index = call(prop(state, "ids"), "indexOf", [v(c.id)])
    let item = @host.lookup(get(state, "request.assembly.instances"), index)
    if Json(c.pose) != Json(before[i].pose) {
      set(item, "frame", native(Json(c.pose)))
      call_void(global_value("Reflect"), "deleteProperty", [
        prop(state, "datums"),
        v(c.id),
      ])
    }
    let driven = c.tree is Some(t) &&
      before[i].tree is Some(old) &&
      Json(t) != Json(old)
    if driven || !c.peers.is_empty() {
      let d = defs[c.name]
      if driven && c.tree is Some(t) && exists(prop(d, "featureTree")) {
        set(d, "featureTree", native(Json(t)))
      }
      let shape = c.shape()
      if parsed(prop(d, "shape")) == shape {
        continue
      }
      set(d, "shape", native(shape))
      call_void(global_value("Reflect"), "deleteProperty", [
        prop(state, "datums"),
        v(c.id),
      ])
    }
  }
}

///|
fn regenerate_mates(state : V) -> Unit {
  if !truthy(get(state, "mates.length")) && !has_associations(state) {
    return
  }
  try {
    let parts = components(state)
    install_poses(state, parts, resolve_mates(parts, placements_of(state)))
  } catch {
    e => @host.throw_value(create("Error", [v(message(e))])) |> ignore
  }
}

///|
fn check_mate_edit(state : V, a : V) -> Unit {
  try {
    let id = text(a, "id")
    for edit in placements_of(state) {
      if edit.id != id {
        continue
      }
      if text(a, "kind") == "move" {
        fail(
          "Constraint · " +
          l(
            "Edit or release the mate before moving this part.", "请先编辑或解除配合，再移动零件。",
          ),
        )
      }
      if edit.placement is Attach({ size: Follow(_, target, _, _), .. }) {
        let op = text(a, "kind")
        if op == "parameter" || op == "featureTree" || op == "assistedFeatures" {
          for c in components(state) {
            guard c.id == id && c.tree is Some(t) else { continue }
            let blocked = if op == "parameter" {
              let i = match target {
                "width" | "diameter" => 0
                "depth" => 1
                _ => 2
              }
              scalar(a, "field") == i.to_double() ||
              (target == "diameter" && scalar(a, "field") == 1)
            } else {
              let fresh = decode(parsed(prop(a, "tree")))
              let dims = dimensions(t)
              let k = dims.search_by(d => d.key == target).unwrap()
              !dimensions(fresh).any(d => {
                d.key == target && d.value == dims[k].value
              })
            }
            if blocked {
              fail(
                "Constraint · " +
                l(
                  "Size follows a mate. Edit the parent or release the link.", "尺寸由配合驱动，请编辑父零件或解除联动。",
                ),
              )
            }
          }
        }
      }
    }
  } catch {
    e => @host.throw_value(create("Error", [v(message(e))])) |> ignore
  }
}
