///|
#derive(FromJson, ToJson)
priv enum Brief {
  Manual
  Local(String, String, Bool)
}

///|
#derive(FromJson, ToJson)
priv struct AssemblyChange {
  kind : String
  id : String
  mode : String
  spec : Assembly
  brief : Brief
}

///|
fn assembly_change(raw : Json) -> AssemblyChange raise {
  let a : AssemblyChange = @json.from_json(raw)
  guard Json(a) == raw &&
    a.kind == "assembly" &&
    a.mode is ("create" | "edit" | "unlink") else {
    fail("Invalid assembly change")
  }
  if a.brief is Local(request, model, _) {
    guard a.mode != "unlink" &&
      model == "qwen3:4b-instruct" &&
      request.length() <= 1500 &&
      string(call(v(request), "trim", [])) != "" else {
      fail("Invalid assembly brief")
    }
  }
  a
}

///|
fn Member::stock_action(component : Member, id : String) -> V {
  let origin = native(component.origin)
  match component.tree.base {
    Box(w, d, h) =>
      obj([
        ("kind", v("addBox")),
        ("id", v(id)),
        ("origin", origin),
        ("width", v(w)),
        ("depth", v(d)),
        ("height", v(h)),
      ])
    Cylinder(od, _, h, _) =>
      obj([
        ("kind", v("addCylinder")),
        ("id", v(id)),
        ("origin", origin),
        ("diameter", v(od)),
        ("height", v(h)),
      ])
  }
}

///|
// The journal records inputs. Ids come from the scene allocator. Neither the
// model nor a saved file supplies an arbitrary set of target occurrences.
fn replay_assembly(state : V, raw : V, add : V, locate : V) -> Unit raise {
  let a = assembly_change(parsed(raw))
  let members = a.spec.members()
  let creating = a.mode == "create"
  let serial = if creating {
    scalar(state, "serial").to_int() + 1
  } else {
    let root = invoke(locate, [v(a.id)])
    let link = get(root, "def.assemblyLink")
    guard exists(link) && text(link, "id") == a.id else {
      fail("Missing assembly")
    }
    let old : Assembly = @json.from_json(parsed(prop(link, "spec")))
    guard old.family == a.spec.family &&
      old.mounts.length() == a.spec.mounts.length() else {
      fail("Assembly membership changed")
    }
    guard (Json(old) == Json(a.spec)) == (a.mode == "unlink") else {
      fail("Check assembly changes")
    }
    scalar(link, "serial").to_int()
  }
  guard a.id == "i" + serial.to_string() else {
    fail("Stale assembly identity")
  }
  let trees : Array[Tree] = []
  let names : Array[String] = []
  for i, component in members {
    let id = "i" + (serial + i).to_string()
    if creating {
      let role = match (a.spec.family, i) {
        ("plates", 0) => "lower-plate"
        ("plates", 1) => "upper-plate"
        ("plates", _) => "spacer"
        (_, 0) => "case"
        (_, 1) => "lid"
        _ => "post"
      }
      invoke(add, [component.stock_action(id), v(role)]) |> ignore
    }
    let target = invoke(locate, [v(id)])
    let def = prop(target, "def")
    if !creating {
      guard text(prop(def, "assemblyLink"), "id") == a.id else {
        fail("Missing assembly component")
      }
    }
    names.push(text(def, "part"))
    trees.push(
      if creating {
        component.tree
      } else {
        rebase_local(decode(parsed(prop(def, "featureTree"))), component.tree)
      },
    )
  }
  let c : Context = { serial, index: 0, members, trees, names, }
  if a.mode == "unlink" {
    for i, t in trees {
      let def = prop(invoke(locate, [v(c.id(i))]), "def")
      set(def, "featureTree", native(Json(independent(t))))
      call_void(global_value("Reflect"), "deleteProperty", [
        def,
        v("assemblyLink"),
      ])
    }
    return
  }
  let solved = resolve_group(c, trees[0])
  install_group(c, solved, native(Json(a.spec)), locate, state)
}

///|
fn install_group(
  c : Context,
  trees : Array[Tree],
  spec : V,
  locate : V,
  state : V,
) -> Unit raise {
  let link = obj([
    ("id", v(c.id(0))),
    ("serial", v(c.serial)),
    ("spec", spec),
    ("trees", native(Json(trees))),
    ("names", native(Json(c.names))),
  ])
  for i, t in trees {
    let id = v(c.id(i))
    let target = invoke(locate, [id])
    let def = prop(target, "def")
    set(def, "assemblyLink", link)
    set(prop(target, "frame"), "origin", native(c.members[i].origin))
    if !exists(prop(def, "featureTree")) ||
      parsed(prop(def, "featureTree")) != Json(t) {
      let shape = finish_stock(def, t)
      if parsed(prop(def, "shape")) != shape {
        call_void(global_value("Reflect"), "deleteProperty", [
          prop(state, "datums"),
          id,
        ])
      }
      set(def, "featureTree", native(Json(t)))
      set(def, "shape", native(shape))
    }
  }
}

///|
fn replay_member(state : V, raw : V, locate : V) -> Unit raise {
  let target = invoke(locate, [prop(raw, "id")])
  let link = get(target, "def.assemblyLink")
  guard context_for(link, prop(raw, "id")) is Some(c) &&
    @host.same(prop(raw, "root"), prop(link, "id")) else {
    fail(
      "Constraint · " +
      l(
        "Select a linked assembly member.", "请选择已联动的装配成员。",
      ),
    )
  }
  let t = decode(parsed(prop(raw, "tree")))
  let trees = resolve_group(c, t, strict=true)
  install_group(c, trees, prop(link, "spec"), locate, state)
}

///|
fn apply_assembly(state : V, raw : V, add : V, locate : V) -> Unit {
  try {
    if text(raw, "kind") == "memberFeatures" {
      replay_member(state, raw, locate)
    } else {
      replay_assembly(state, raw, add, locate)
    }
  } catch {
    e => @host.throw_value(create("Error", [v(message(e))])) |> ignore
  }
}

///|
// Only canvas gestures use this translation. Saved numeric actions cannot
// bypass ownership. An accepted gesture persists as a shared edit.
fn grip_change(link : V, id : V, actions : V) -> V {
  let spec : Assembly = @json.from_json(parsed(prop(link, "spec"))) catch {
    _ => return actions
  }
  let index = @host.number(call(id, "slice", [v(1)])).to_int() -
    scalar(link, "serial").to_int()
  let components = spec.members() catch { _ => return actions }
  guard index >= 0 && index < components.length() else { return actions }
  let start = native(components[index].origin)
  let mut a = spec
  for op in @host.entries(actions) {
    guard @host.same(prop(op, "id"), id) &&
      truthy(call(global_value("Number"), "isFinite", [prop(op, "value")])) else {
      return actions
    }
    let n = scalar(op, "value")
    match (text(op, "kind"), string(prop(op, "field"))) {
      ("move", key) if key is ("x" | "y" | "z") => {
        let k = match key {
          "x" => 0
          "y" => 1
          _ => 2
        }
        a.origin[k] += n - scalar(start, key)
      }
      ("parameter", "0") if index < 2 => a = { ..a, width: n, }
      ("parameter", "1") if index < 2 => a = { ..a, depth: n, }
      ("parameter", "0" | "1") => a.mounts[0] = n
      ("parameter", "2") if index == 1 => a = { ..a, lid: n, }
      ("parameter", "2") if index == 0 && a.family == "plates" =>
        a = { ..a, base: n, }
      ("parameter", "2") =>
        a = {
          ..a,
          height: if index >= 2 && a.family == "enclosure" {
            n + a.base
          } else {
            n
          },
        }
      _ => return actions
    }
  }
  let change : AssemblyChange = {
    kind: "assembly",
    mode: "edit",
    id: text(link, "id"),
    spec: a,
    brief: Manual,
  }
  sequence([native(Json(change))])
}
