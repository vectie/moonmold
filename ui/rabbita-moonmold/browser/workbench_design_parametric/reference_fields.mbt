///|
fn SectionEditor::drive_fields(e : SectionEditor, form : V) -> Unit {
  let r = e.links()
  for i, d in r.drives {
    let row = el(form, "div", "", "geo-stack geo-driver")
    let text = el(row, "small", d.label(), "")
    fn edit(next : Drive, redraw : Bool) {
      let links = e.links()
      let drives = links.drives.copy()
      drives[i] = next
      set(text, "textContent", v(next.label()))
      e.change_links({ ..links, drives, }, redraw~)
    }
    let pair = el(row, "div", "", "ft-pair")
    section_num(pair, l("Scale", "倍率"), d.ratio, fn(n) {
      edit({ ..e.links().drives[i], ratio: n, }, false)
    })
    section_num(pair, l("Allowance", "余量"), d.extra, fn(n) {
      edit({ ..e.links().drives[i], extra: n, }, false)
    })
    let buttons = el(row, "div", "", "geo-buttons")
    button(buttons, l("Replace source", "替换来源"), fn() {
      e.pick_reference(Some(d.source), fn(a) {
        edit({ ..e.links().drives[i], source: a, }, true)
      })
    })
    |> ignore
    if d.measure is Separation(b) {
      button(buttons, l("Second face", "第二个面"), fn() {
        e.pick_reference(Some(b), fn(a) {
          edit({ ..e.links().drives[i], measure: Separation(a), }, true)
        })
      })
      |> ignore
    }
    button(buttons, l("Unlink", "解除关联"), fn() {
      let links = e.links()
      let drives = links.drives.copy()
      ignore(drives.remove(i))
      e.change_links({ ..links, drives, })
    })
    |> ignore
  }
  let targets : Array[Destination] = []
  if r.profile is Hole(_, _) {
    targets.push(Bore)
  }
  if r.end is Blind {
    targets.push(Depth)
  }
  if !(r.profile is Hole(_, Some(_))) {
    targets.append([OffsetX, OffsetY])
  }
  targets.push(OffsetZ)
  if r.profile is Sketch {
    for p in e.current().nodes {
      targets.append([PointU(p.id), PointV(p.id)])
    }
  }
  let available = targets.filter(t => !r.drives.any(d => d.target == t))
  if available.is_empty() {
    return
  }
  let box = el(form, "details", "", "geo-driver")
  el(box, "summary", l("Link dimension", "关联尺寸"), "") |> ignore
  let fields = el(box, "div", "", "geo-stack")
  let target = choice(
    fields,
    l("Drive", "驱动尺寸"),
    available.mapi((i, t) => (i.to_string(), t.label())),
    "0",
  )
  let measures : Array[Measure] = [Diameter, Radius, Length, ProjectU, ProjectV]
  let choices = measures.mapi((i, m) => (i.to_string(), m.label()))
  choices.push(("5", l("Face separation", "面间距")))
  let source = choice(fields, l("Measure", "测量方式"), choices, "0")
  button(fields, l("Pick reference", "选择引用"), fn() {
    let dst = available[scalar(target, "selectedIndex").to_int()]
    let k = scalar(source, "selectedIndex").to_int()
    e.pick_reference(None, fn(a) {
      fn add(m : Measure) {
        let links = e.links()
        let d : Drive = {
          target: dst,
          source: a,
          measure: m,
          ratio: 1,
          extra: 0,
        }
        e.change_links({ ..links, drives: links.drives + [d], })
      }
      if k == 5 {
        e.pick_reference(None, fn(b) { add(Separation(b)) })
      } else {
        add(measures[k])
      }
    })
  })
  |> ignore
}

///|
fn Support::uses(a : Support, id : String, tag : String) -> Bool {
  a.reference.occurrence == id &&
  a.reference.owners.any(row => {
    row.any(k => k.has_prefix(tag + "/") || k.has_prefix(tag + "."))
  })
}

///|
fn uses_key(key : String, id : String, tag : String) -> Bool {
  if key.has_prefix("topo:") {
    let item = support(key) catch { _ => return false }
    return item.uses(id, tag)
  }
  key == tag || key.has_prefix(tag + ".")
}

///|
fn Geometry::consumers(
  g : Geometry,
  id : String,
  tag : String,
) -> Array[String] {
  let out = []
  for s in g.layers {
    if (g.id == id && uses_key(s.anchor, id, tag)) ||
      s.form
      .trim_links()
      .any(link => {
        Support::{ reference: link.face, role: Swept, }.uses(id, tag) ||
        (
          link.edge is Some(edge) &&
          Support::{ reference: edge, role: Tangent, }.uses(id, tag)
        )
      }) ||
      (g.id == id && s.reuse is Some(r) && tag == "g" + r.sketch.to_string()) ||
      (
        g.id == id &&
        s.form.loft_data() is Some((rows, _)) &&
        rows.any(r => r.sketch is Some(k) && tag == "g" + k.to_string())
      ) ||
      (
        s.form is Direct(Chamfer(_, more) | Fillet(_, more)) &&
        more.any(k => Support::{ reference: k, role: Tangent, }.uses(id, tag))
      ) ||
      (
        s.form
        is Direct(Replace(second, _) | Merge(second) | Hollow(_, Some(second))) &&
        Support::{ reference: second, role: Planar, }.uses(id, tag)
      ) ||
      (s.links is Some(r) && r.references().any(a => a.uses(id, tag))) {
      out.push(g.id + " · g" + s.id.to_string())
    }
  }
  out
}

///|
fn Geometry::dependents(
  owner : Geometry,
  state : V,
  tag : String,
) -> Array[String] {
  let id = owner.id
  let out = owner.consumers(id, tag)
  if exists(state) {
    for def in @host.entries(get(state, "request.parts")) {
      if exists(prop(def, "geometry")) && text(def, "geometry.id") != id {
        let g = geometry_record(prop(def, "geometry")) catch { _ => continue }
        out.append(g.consumers(id, tag))
      }
    }
    let mates = placements_of(state) catch { _ => [] }
    for mate in mates {
      if mate.placement is Attach(m) &&
        (
          (m.parent == id && uses_key(m.source, id, tag)) ||
          (mate.id == id && uses_key(m.target, id, tag))
        ) {
        out.push(mate.id + " · " + l("Mate", "配合"))
      }
    }
  }
  out
}
