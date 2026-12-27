///|
fn Section::derived(s : Section) -> Bool {
  s.form is Direct(_) || (s.links is Some(r) && !(r.profile is Sketch))
}

///|
fn Destination::label(d : Destination) -> String {
  match d {
    Depth => l("Height", "高度")
    Bore => l("Diameter", "直径")
    OffsetX => l("Move X", "平移 X")
    OffsetY => l("Move Y", "平移 Y")
    OffsetZ => l("Move Z", "平移 Z")
    PointU(i) => "P" + i.to_string() + ".U"
    PointV(i) => "P" + i.to_string() + ".V"
  }
}

///|
fn Measure::label(m : Measure) -> String {
  match m {
    Length => l("Edge length", "边长")
    Radius => l("Radius", "半径")
    Diameter => l("Diameter", "直径")
    Separation(_) => l("Face separation", "面间距")
    ProjectU => l("Projected U", "投影 U")
    ProjectV => l("Projected V", "投影 V")
  }
}

///|
fn Support::label(a : Support) -> String {
  a.reference.occurrence + " · " + anchor_label(a.key())
}

///|
fn EndCondition::label(end : EndCondition) -> String {
  match end {
    Blind => l("Distance", "给定距离")
    ThroughAll => l("Through all", "贯穿全部")
    Next => l("Up to next", "到下一面")
    ToFace(_, _) => l("Up to face", "到指定面")
  }
}

///|
fn Drive::label(d : Drive) -> String {
  let second = match d.measure {
    Separation(b) => " ↔ " + b.label()
    _ => ""
  }
  d.target.label() +
  " ← " +
  d.measure.label() +
  " · " +
  d.source.label() +
  second +
  " × " +
  d.ratio.to_string() +
  (if d.extra < 0 { " − " } else { " + " }) +
  d.extra.abs().to_string() +
  " mm"
}

///|
fn Links::description(r : Links) -> String {
  let rows = [
    r.end.label() +
    (if r.end is ThroughAll {
      " · ±Z"
    } else if r.reverse {
      " · −Z"
    } else {
      " · +Z"
    }),
  ]
  if r.end is ToFace(a, x) {
    rows.push(a.label() + " · " + x.to_string() + " mm")
  }
  match r.profile {
    Hole(d, a) => {
      rows.push(
        if r.drives.any(m => m.target is Bore) {
          l("Hole", "孔")
        } else {
          "Ø" + d.to_string() + " mm"
        },
      )
      if a is Some(axis) {
        rows.push(l("Coaxial", "同轴") + " · " + axis.label())
      }
    }
    Outline(a) => rows.push(l("Projection", "投影") + " · " + a.label())
    Sketch => ()
  }
  for d in r.drives {
    rows.push(d.label())
  }
  rows.join(" · ")
}

///|
fn SectionEditor::links(e : SectionEditor) -> Links {
  e.current().links.unwrap_or(Links::new())
}

///|
fn SectionEditor::change_links(
  e : SectionEditor,
  r : Links,
  redraw~ : Bool = true,
) -> Unit {
  let s = e.current()
  e.g.layers[e.index] = {
    ..s,
    links: if r == Links::new() {
      None
    } else {
      Some(r)
    },
  }
  if redraw {
    e.active = 0
    e.render()
    let panel = call(e.fields, "querySelector", [v(".geo-relations")])
    if exists(panel) {
      set(panel, "open", v(true))
    }
  } else {
    e.refresh()
  }
}

///|
fn SectionEditor::pick_reference(
  e : SectionEditor,
  prior : Support?,
  accept : (Support) -> Unit,
) -> Unit {
  let id = e.source_id
  let selected = match prior {
    Some(a) if a.reference.occurrence == id => a.key()
    _ => ""
  }
  pick_support(
    id,
    () => {
      if id == e.g.id {
        guard e.prefix().0 is Some(shape) else {
          fail("Choose an earlier solid")
        }
        shape
      } else {
        guard e.compiler.peers.get(id) is Some(peer) else {
          fail("Choose an available part")
        }
        peer.shape
      }
    },
    selected,
    fn(key) {
      let a = support(key) catch { _ => return }
      accept(a)
    },
  )
}

///|
fn SectionEditor::relation_fields(e : SectionEditor) -> Unit {
  let s = e.current()
  if s.links is None &&
    (
      !(s.form is (Prism(_, 0) | Rib(_, _))) ||
      (e.index == 0 && e.seed is None && e.compiler.peers.is_empty())
    ) {
    return
  }
  let panel = el(e.fields, "details", "", "geo-datum geo-relations")
  let title = l("Relations", "关联") + " · " + e.links().end.label()
  el(panel, "summary", title, "") |> ignore
  set(panel, "open", v(s.links is Some(_)))
  let form = el(panel, "div", "", "geo-stack")
  let ids = e.compiler.peers.keys().to_array()
  ids.sort()
  let parts = ids.map(id => (id, id))
  if e.index > 0 || e.seed is Some(_) {
    parts.insert(0, (e.g.id, l("This part", "当前零件") + " · " + e.g.id))
  }
  if !parts.any(a => a.0 == e.source_id) && !parts.is_empty() {
    e.source_id = parts[0].0
  }
  if parts.length() > 1 || e.source_id != e.g.id {
    let source = choice(
      form,
      l("Source part", "来源零件"),
      parts,
      e.source_id,
    )
    set(source, "onchange", v(fn() { e.source_id = value(source) }))
  }
  let r = e.links()
  let end_names = [
    l("Distance", "给定距离"),
    l("Up to face", "到指定面"),
    l("Up to next", "到下一面"),
    l("Through all", "贯穿全部"),
  ]
  let mode = match r.end {
    Blind => 0
    ToFace(_, _) => 1
    Next => 2
    ThroughAll => 3
  }
  fn limit(prior : Support?, extra : Double) {
    e.pick_reference(prior, fn(a) {
      e.change_links({ ..e.links(), end: ToFace(a, extra), })
    })
  }
  let limits = choice(
    form,
    l("End condition", "终止条件"),
    end_names.mapi((i, n) => (i.to_string(), n)),
    mode.to_string(),
  )
  set(
    limits,
    "onchange",
    v(fn() {
      match value(limits) {
        "1" => {
          set(limits, "value", v(mode.to_string()))
          limit(None, 0)
        }
        "2" => e.change_links({ ..e.links(), end: Next, })
        "3" => {
          if !(s.combine is New) {
            e.g.layers[e.index] = { ..e.current(), combine: Remove, }
          }
          e.change_links({ ..e.links(), end: ThroughAll, })
        }
        _ => e.change_links({ ..e.links(), end: Blind, })
      }
    }),
  )
  if r.end is ToFace(a, extra) {
    button(form, l("End face", "终止面") + " · " + a.label(), fn() {
      if e.links().end is ToFace(_, n) {
        limit(Some(a), n)
      }
    })
    |> ignore
    section_num(form, l("Face normal offset", "沿面法向偏移"), extra, fn(
      n,
    ) {
      e.change_links({ ..e.links(), end: ToFace(a, n), }, redraw=false)
    })
  }
  if !(r.end is ThroughAll) {
    section_choices(
      form,
      l("Direction", "方向"),
      ["+Z", "−Z"],
      if r.reverse {
        1
      } else {
        0
      },
      fn(i) { e.change_links({ ..e.links(), reverse: i == 1, }) },
    )
  }
  if !(s.form is Rib(_, _)) && s.drawing is None {
    let kind = match r.profile {
      Sketch => 0
      Hole(_, _) => 1
      Outline(_) => 2
    }
    let profile = choice(
      form,
      l("Profile source", "轮廓来源"),
      [
        ("0", l("Sketch", "草图")),
        ("1", l("Hole", "圆孔")),
        ("2", l("Projected face", "投影面")),
      ],
      kind.to_string(),
    )
    fn outline(prior : Support?) {
      e.pick_reference(prior, fn(a) {
        e.change_links({ ..e.links(), profile: Outline(a), })
      })
    }
    set(
      profile,
      "onchange",
      v(fn() {
        match value(profile) {
          "1" => {
            let prior = e.current()
            // A picked boss overlaps its support by default. A blind cut
            // starting there would leave a thin skin over the opening.
            let face = prior.anchor.has_prefix("topo:") &&
              prior.shift.z == -0.01 &&
              prior.combine is Add
            if !(prior.combine is New) {
              e.g.layers[e.index] = {
                ..prior,
                combine: Remove,
                shift: if face {
                  { ..prior.shift, z: 0, }
                } else {
                  prior.shift
                },
              }
            }
            e.change_links({
              ..e.links(),
              profile: Hole(6, None),
              reverse: face || e.links().reverse,
            })
          }
          "2" => {
            set(profile, "value", v(kind.to_string()))
            outline(None)
          }
          _ => e.change_links({ ..e.links(), profile: Sketch, })
        }
      }),
    )
    match r.profile {
      Outline(a) =>
        button(form, l("Project", "投影") + " · " + a.label(), fn() {
          outline(Some(a))
        })
        |> ignore
      Hole(d, axis) => {
        if !r.drives.any(a => a.target is Bore) {
          section_num(form, l("Hole diameter", "孔径"), d, fn(n) {
            e.change_links(
              { ..e.links(), profile: Hole(n, axis), },
              redraw=false,
            )
          })
        }
        button(form, l("Pick coaxial axis", "选择同轴基准"), fn() {
          e.pick_reference(axis, fn(a) {
            if e.links().profile is Hole(n, _) {
              e.change_links({ ..e.links(), profile: Hole(n, Some(a)), })
            }
          })
        })
        |> ignore
        if axis is Some(a) {
          el(form, "small", a.label(), "") |> ignore
          button(form, l("Detach axis", "解除同轴"), fn() {
            if e.links().profile is Hole(n, _) {
              e.change_links({ ..e.links(), profile: Hole(n, None), })
            }
          })
          |> ignore
        }
      }
      Sketch => ()
    }
  }
  e.drive_fields(form)
  if s.links is Some(_) {
    el(form, "output", "", "geo-linked-output") |> ignore
    button(form, l("Remove relations", "移除关联"), fn() {
      e.change_links(Links::new())
    })
    |> ignore
  }
}
