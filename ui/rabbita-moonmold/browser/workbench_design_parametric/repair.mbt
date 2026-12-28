///|
// The diagnostic pass and the explicit replacement must enumerate
// exactly the same slots. A drive can use one face twice.
fn Section::operands(
  s : Section,
  visit : (@brep.Reference, @brep.Role?) -> @brep.Reference raise,
) -> Section raise {
  fn visit_support(a : Support) -> Support raise {
    { ..a, reference: visit(a.reference, Some(a.role)), }
  }
  let anchor = if s.anchor.has_prefix("topo:") {
    visit_support(support(s.anchor)).key()
  } else {
    s.anchor
  }
  let form = match s.form {
    Direct(Replace(r, h)) => Direct(Replace(visit(r, Some(Planar)), h))
    Direct(Merge(r)) => Direct(Merge(visit(r, Some(Planar))))
    Direct(Hollow(d, Some(r))) =>
      Direct(Hollow(d, Some(visit(r, Some(Planar)))))
    Direct(Chamfer(h, more)) =>
      Direct(Chamfer(h, more.map(r => visit(r, None))))
    Direct(Fillet(h, more)) => Direct(Fillet(h, more.map(r => visit(r, None))))
    other => other
  }
  let links = s.links.map(r => {
    let profile = match r.profile {
      Hole(d, Some(a)) => Hole(d, Some(visit_support(a)))
      Outline(a) => Outline(visit_support(a))
      other => other
    }
    let end = match r.end {
      ToFace(a, d) => ToFace(visit_support(a), d)
      other => other
    }
    let drives = r.drives.map(d => {
      let source = visit_support(d.source)
      let measure = match d.measure {
        Separation(a) => Separation(visit_support(a))
        other => other
      }
      { ..d, source, measure, }
    })
    { ..r, profile, end, drives, }
  })
  { ..s, anchor, form, links, }
}

///|
priv struct RepairPick {
  who : String
  key : @brep.Reference
  role : @brep.Role?
  shape : Json
  recovered : Bool
  replace : (@brep.Reference) -> Unit raise
}

///|
// Only explicit re-picks generate new actions. A successful automatic
// resolution always leaves the authored key intact.
priv struct RepairDraft {
  trims : SectionCompiler
  mut first : RepairPick?
  mates : Array[MateEdit]
  peers : Array[Geometry]
  changed : Array[String]
  bodies : Map[(String, Int32), (Json, @brep.Body)]
}

///|
fn RepairDraft::new(state : V, id : String) -> RepairDraft {
  let peers = []
  let mates = []
  if exists(state) {
    mates.append(placements_of(state) catch { _ => [] })
    for def in @host.entries(get(state, "request.parts")) {
      if exists(prop(def, "geometry")) && text(def, "geometry.id") != id {
        let g = geometry_record(prop(def, "geometry")) catch { _ => continue }
        if g.dependencies().contains(id) {
          peers.push(g)
        }
      }
    }
  }
  {
    first: None,
    mates,
    peers,
    changed: [],
    bodies: Map([]),
    trims: SectionCompiler::new(),
  }
}

///|
fn RepairDraft::trim_face(
  d : RepairDraft,
  face : @brep.Reference,
  shape : Json,
) -> LiveFace raise {
  d.trims.peers[face.occurrence] = { shape, pose: identity(), }
  let hit = d.trims.trim_face(face, identity())
  d.bodies[(face.occurrence, 0)] = (shape, hit.body)
  hit
}

///|
fn RepairDraft::actions(d : RepairDraft, g : Geometry) -> V {
  let actions = [Json(g)]
  for peer in d.peers {
    if d.changed.contains("g:" + peer.id) {
      actions.push(Json(peer))
    }
  }
  for mate in d.mates {
    if d.changed.contains("m:" + mate.id) {
      actions.push(Json(mate))
    }
  }
  if actions.length() == 1 {
    native(actions[0])
  } else {
    native(Json(actions))
  }
}

///|
fn RepairDraft::inspect(
  d : RepairDraft,
  pick : RepairPick,
  prefix~ : Int32 = 0,
  trim? : LiveTrim,
) -> Unit raise {
  let k = pick.key
  // A drag can revisit the same support many times. All consumers
  // of the finished part share slot zero. Only the full input shape
  // can authorize a hit, and no cache survives closing this editor.
  let slot = (k.occurrence, prefix)
  let result = try {
    if trim is Some(link) {
      let hit = d.trim_face(link.face, pick.shape)
      if k.kind is Edge {
        let selection = hit.follow(link)
        if selection.recovered && d.first is None {
          d.first = Some({
            ..pick,
            recovered: true,
            key: hit.body.bind(k.occurrence, Edge, selection.first),
          })
        }
        return
      }
    }
    let b = match d.bodies.get(slot) {
      Some((source, body)) if source == pick.shape => body
      _ => {
        let body = @scene.boundary(pick.shape)
        d.bodies[slot] = (pick.shape, body)
        body
      }
    }
    let binding = b.binding(k.occurrence, k)
    if pick.role is Some(role) &&
      (match k.witness {
        Some(w) => w.role
        None => b.datum(k.occurrence, k).role
      }) !=
      role {
      fail("Support type changed")
    }
    binding
  } catch {
    _ => {
      d.first = Some(pick)
      fail(
        pick.who +
        " · " +
        l("Choose a replacement", "请重新选择") +
        " · " +
        owner_label(k),
      )
    }
  }
  if result.1 && d.first is None {
    d.first = Some({ ..pick, recovered: true, })
  }
}

///|
fn RepairDraft::layer(
  d : RepairDraft,
  g : Geometry,
  s : Section,
  source : (String) -> Json?,
  external~ : Bool = false,
) -> Unit raise {
  if s.form is Transition(spec) {
    for end in [false, true] {
      let p = spec.port(end)
      guard p.live is Some(link) && source(link.face.occurrence) is Some(shape) else {
        continue
      }
      for key in [Some(link.face), link.edge] {
        guard key is Some(k) else { continue }
        let edge = k.kind is Edge
        let pick = RepairPick::{
          who: g.id +
          " · g" +
          s.id.to_string() +
          l(" · End ", " · 端 ") +
          (if end { "2" } else { "1" }),
          key: k,
          role: None,
          shape,
          recovered: false,
          replace: fn(next) raise {
            let selected = if edge {
              let hit = d.trim_face(link.face, shape)
              let (name, index) = hit.source.select(
                hit.body.binding(link.face.occurrence, next).0,
              )
              hit.edge_key(link.face, name, index)
            } else {
              { ..link, face: next, path: None, edge_count: 0, }
            }
            let i = g.layers.search_by(layer => layer.id == s.id).unwrap()
            g.layers[i] = {
              ..s,
              form: Transition(
                spec.replace(end, { ..p, live: Some(selected), }),
              ),
              suggestion: None,
            }
            if external {
              d.changed.push("g:" + g.id)
            }
          },
        }
        d.inspect(pick, trim=link)
      }
    }
  }
  if !s.anchor.has_prefix("topo:") && s.links is None {
    return
  }
  let mut slot = 0
  ignore(
    s.operands(fn(key, role) raise {
      let index = slot
      slot += 1
      guard source(key.occurrence) is Some(shape) else { return key }
      d.inspect(
        {
          who: g.id + " · g" + s.id.to_string(),
          key,
          role,
          shape,
          recovered: false,
          replace: fn(next) raise {
            let i = g.layers.search_by(t => t.id == s.id).unwrap()
            let mut at = 0
            let revised = s.operands(fn(old, _) {
              at += 1
              if at - 1 == index {
                next
              } else {
                old
              }
            })
            g.layers[i] = { ..revised, suggestion: None, }
            if external {
              d.changed.push("g:" + g.id)
            }
          },
        },
        prefix=if key.occurrence == g.id { s.id } else { 0 },
      )
      key
    }),
  )
}

///|
fn RepairDraft::downstream(
  d : RepairDraft,
  id : String,
  shape : Json,
) -> Unit raise {
  for g in d.peers {
    for s in g.layers {
      d.layer(
        g,
        s,
        other => if other == id { Some(shape) } else { None },
        external=true,
      )
    }
  }
  for i, edit in d.mates {
    guard edit.placement is Attach(m) && (id == m.parent || id == edit.id) else {
      continue
    }
    let parent = m.parent == id
    let key = if parent { m.source } else { m.target }
    guard key.has_prefix("topo:") else { continue }
    let a = support(key)
    d.inspect({
      who: edit.id + " · " + l("Mate", "配合"),
      key: a.reference,
      role: Some(a.role),
      shape,
      recovered: false,
      replace: fn(next) {
        let k = Support::{ ..a, reference: next, }.key()
        let updated = if parent {
          { ..m, source: k, }
        } else {
          { ..m, target: k, }
        }
        d.mates[i] = { ..edit, placement: Attach(updated), }
        d.changed.push("m:" + edit.id)
      },
    })
  }
}

///|
fn SectionEditor::review_geometry(e : SectionEditor) -> Unit raise {
  let (shape, _) = compile_geometry(
    e.g,
    e.seed,
    e.tree,
    session=e.compiler,
    review=fn(s, prefix) raise {
      e.draft.layer(e.g, s, fn(id) {
        if id == e.g.id {
          prefix
        } else {
          e.compiler.peers.get(id).map(p => p.shape)
        }
      })
    },
    review_pair=(first, second) => e.review_regions(first, second),
    review_material=(value, draft) => e.review_material(value, draft),
  )
  e.draft.downstream(e.g.id, shape)
}

///|
fn SectionEditor::repair_notice(e : SectionEditor) -> Unit {
  let footer = prop(e.status, "parentElement")
  let prior = call(footer, "querySelector", [v(".geo-repair")])
  if exists(prior) {
    call_void(prior, "remove", [])
  }
  guard e.draft.first is Some(issue) else { return }
  let panel = el(footer, "div", "", "geo-repair")
  set(panel, "role", v("status"))
  call_void(footer, "prepend", [panel])
  let title = if issue.recovered {
    l("Recovered", "已自动修复")
  } else {
    l("Pick lost", "引用已失效")
  }
  let info = el(panel, "div", "", "")
  el(
    info,
    "strong",
    title + " · " + issue.who + " · " + owner_label(issue.key),
    "",
  )
  |> ignore
  let used = []
  for row in issue.key.owners {
    for name in row {
      let tag = name.split("/").next().unwrap().to_owned()
      for item in e.g.dependents(e.state, tag) {
        if !used.contains(item) {
          used.push(item)
        }
      }
    }
  }
  if !used.is_empty() {
    el(
      info,
      "small",
      l("Used by ", "使用此特征的对象 ") + used.join(", "),
      "geo-uses",
    )
    |> ignore
  }
  button(
    panel,
    if issue.recovered {
      l("Inspect repair", "查看修复")
    } else {
      l("Replace pick", "替换引用")
    },
    fn() {
      let role = issue.role.unwrap_or(
        issue.key.witness.map(w => w.role).unwrap_or(Tangent),
      )
      pick_support(
        issue.key.occurrence,
        () => issue.shape,
        Support::{ reference: issue.key, role, }.key(),
        fn(k) {
          let a = support(k) catch { _ => return }
          if a.reference.kind != issue.key.kind ||
            (issue.role is Some(expected) && a.role != expected) {
            set(
              e.status,
              "textContent",
              v(
                l(
                  "Choose the same type of support", "请选择相同类型的基准",
                ),
              ),
            )
            return
          }
          if a.reference != issue.key || !issue.recovered {
            (issue.replace)(a.reference) catch {
              err => {
                set(e.status, "textContent", v(message(err)))
                return
              }
            }
            e.render()
          }
        },
        edges_only=issue.key.kind is Edge,
      )
    },
  )
  |> ignore
}
