///|
fn support_tree(def : V) -> Tree? raise {
  if !exists(def) {
    return None
  }
  if exists(prop(def, "featureTree")) {
    return Some(decode(parsed(prop(def, "featureTree"))))
  }
  if exists(prop(def, "geometry")) {
    return None
  }
  let stock : Stock = @json.from_json(parsed(prop(def, "shape"))) catch {
    _ => return None
  }
  ignore(plane(stock, "+Z")) catch {
    _ => return None
  }
  Some({ base: stock, steps: [], next_id: 1, rules: [], })
}

///|
fn geometry_seed(def : V, tree : Tree?) -> Json? raise {
  if !exists(def) {
    return None
  }
  if tree is Some(t) {
    return Some(build(t))
  }
  if exists(prop(def, "geometry")) {
    if !exists(prop(def, "geometryBase")) {
      return None
    }
    return Some(parsed(prop(def, "geometryBase")))
  }
  Some(parsed(prop(def, "shape")))
}

///|
// All stock producers use this boundary. A stock result is a seed when the
// part also owns a section history. Unchanged parts need no second sweep.
fn finish_stock(def : V, t : Tree) -> Json raise {
  let seed = build(t)
  if exists(prop(def, "geometry")) {
    let g = geometry_record(prop(def, "geometry"))
    return compile_geometry(g, Some(seed), Some(t)).0
  }
  seed
}

///|
fn apply_geometry(state : V, raw : V, add : V, locate : V) -> Unit {
  try {
    let g = geometry_record(raw)
    let id = v(g.id)
    let old = if g.create { undef() } else { prop(invoke(locate, [id]), "def") }
    if exists(old) && exists(prop(old, "geometry")) {
      let prior = geometry_record(prop(old, "geometry"))
      guard g.next >= prior.next else { fail("Retired section identity") }
      for s in g.layers {
        if s.id >= prior.next {
          continue
        }
        guard prior.layers.search_by(p => p.id == s.id) is Some(i) else {
          fail("Retired section identity")
        }
        let old = prior.layers[i]
        guard s.cursor >= old.cursor &&
          s.nodes
          .iter()
          .all(p => p.id >= old.cursor || old.nodes.any(q => p.id == q.id)) else {
          fail("Retired vertex identity")
        }
      }
    }
    let tree = support_tree(old)
    let seed = geometry_seed(old, tree)
    let (body, _) = compile_geometry(g, seed, tree)
    let shape = native(body)
    if g.create {
      invoke(add, [
        obj([
          ("id", id),
          ("kind", v("addProfile")),
          ("origin", native(xyz(0, 0, 0))),
          ("shape", shape),
        ]),
        v("profile"),
      ])
      |> ignore
    }
    let def = prop(invoke(locate, [id]), "def")
    if tree is Some(t) {
      set(def, "featureTree", native(Json(t)))
    } else if seed is Some(base) {
      set(def, "geometryBase", native(base))
    }
    set(def, "geometry", native(Json({ ..g, create: false, })))
    set(def, "shape", shape)
    call_void(global_value("Reflect"), "deleteProperty", [
      prop(state, "datums"),
      id,
    ])
  } catch {
    e => @host.throw_value(create("Error", [v(message(e))])) |> ignore
  }
}
