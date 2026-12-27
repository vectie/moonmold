///|
fn edit_name(op : @brep.Edit) -> String {
  match op {
    Drill(_) => l("Hole", "孔")
    Hollow(_, None) => l("Shell", "抽壳")
    Hollow(_, Some(_)) => l("Open both ends", "两端开口")
    Fillet(_, _) => l("Fillet", "圆角")
    VaryRadius(_, _, _) => l("Variable fillet", "变半径圆角")
    Chamfer(_, _) => l("Chamfer", "倒角")
    Offset(_) => l("Offset face", "偏移面")
    Diameter(_) => l("Change diameter", "修改直径")
    Move(_) => l("Move feature", "移动特征")
    Rotate(_, _) => l("Rotate face", "旋转面")
    Draft(_, _, _) => l("Draft face", "拔模")
    Replace(_, _) => l("Replace face", "替换面")
    MatchFace(_, _, _) => l("Match surfaces", "曲面匹配")
    Divide(_, _) => l("Split face", "分割面")
    Merge(_) => l("Merge faces", "合并面")
    Slice(_, _) => l("Split body", "分割实体")
    Heal => l("Delete and heal", "删除并修复")
  }
}

///|
fn edit_detail(op : @brep.Edit) -> String {
  fn mm(x : Double) -> String {
    snap(x).to_string() + " mm"
  }
  fn uv(p : @solid.Vec) -> String {
    "U " + snap(p.x).to_string() + " · V " + snap(p.y).to_string()
  }
  match op {
    Drill(h) =>
      "Ø " +
      mm(h.diameter) +
      " · " +
      (if h.depth is Some(n) { mm(n) } else { l("Through", "贯穿") })
    Chamfer(d, keys) | Fillet(d, keys) =>
      mm(d) +
      " · " +
      (keys.length() + 1).to_string() +
      l(" selected", " 条已选边")
    Offset(h) | Hollow(h, None) => mm(h)
    VaryRadius(a, m, b) => mm(a) + " → " + mm(m) + " → " + mm(b)
    Hollow(h, Some(other)) => owner_label(other) + " · " + mm(h)
    Diameter(d) => "Ø " + mm(d)
    Move(p) => uv(p) + " mm"
    Rotate(u, a) => uv(u) + " · " + a.to_string() + "°"
    Draft(u, a, h) => uv(u) + " · " + a.to_string() + "° · " + mm(h)
    Replace(target, h) => owner_label(target) + " · " + mm(h)
    MatchFace(target, k, r) =>
      owner_label(target) +
      " · G" +
      k.to_string() +
      (if k == 0 { "" } else { " × " + r.to_string() })
    Divide(u, h) => uv(u) + " · " + mm(h)
    Merge(target) => owner_label(target)
    Slice(h, above) =>
      mm(h) +
      (if above {
        l(" · positive side", " · 正侧")
      } else {
        l(" · negative side", " · 负侧")
      })
    Heal =>
      l(
        "Remove the enclosed feature and close the opening.", "移除封闭特征并封合开口。",
      )
  }
}

///|
fn SectionEditor::face_fields(e : SectionEditor, op : @brep.Edit) -> Unit {
  if op is VaryRadius(a, _, _) {
    e.edge_fields(op, a, [])
    return
  }
  if op is (Chamfer(d, keys) | Fillet(d, keys)) {
    e.edge_fields(op, d, keys)
    return
  }
  let s = e.current()
  let panel = el(e.fields, "div", "", "geo-stack direct-panel")
  el(panel, "strong", anchor_label(s.anchor), "") |> ignore
  button(panel, l("Pick another face", "重新选择面"), fn() {
    pick_support(
      e.g.id,
      fn() -> Json raise {
        guard e.prefix().0 is Some(shape) else {
          fail("Choose an earlier solid")
        }
        shape
      },
      s.anchor,
      fn(key) {
        let picked = support(key) catch { _ => return }
        if picked.role is (Planar | Cylindrical | Swept) &&
          picked.reference.kind is Face {
          let prior = support(s.anchor) catch { _ => return }
          e.g.layers[e.index] = direct_layer(
            s.id,
            key,
            if picked.role is Swept {
              let prefix = e.prefix() catch { _ => return }
              guard prefix.0 is Some(shape) else { return }
              let b = @scene.boundary(shape) catch { _ => return }
              guard seam_targets(b, picked.reference) is [target, ..] else {
                return
              }
              if op is MatchFace(_, k, r) {
                MatchFace(target, k, r)
              } else {
                MatchFace(target, 1, 1)
              }
            } else if prior.role == picked.role {
              op
            } else {
              Offset(1)
            },
          )
          e.render()
        }
      },
      faces_only=true,
    )
  })
  |> ignore
  let key = support(s.anchor) catch { _ => return }
  let source = e.prefix() catch { _ => return }
  guard source.0 is Some(shape) else { return }
  let body = @scene.boundary(shape) catch { _ => return }
  let datum = body.datum(e.g.id, key.reference) catch { _ => return }
  let view = face_view(e, key, body) catch { _ => return }
  e.surgery = Some(view)
  let u = @solid.v(1, 0, 0)
  let y = @solid.v(0, 1, 0)
  let options : Array[@brep.Edit] = [Offset(1), Move(u), Rotate(u, 5)]
  let primary = body.locate(e.g.id, key.reference) catch { _ => return }
  let catalog = body.catalog(e.g.id)
  let targets = []
  for i, face in body.faces {
    if i != primary && face.surface is Plane(_, _) {
      targets.push(i)
    }
  }
  if datum.role is Planar {
    options.append([Draft(u, 5, 0), Divide(u, 0), Slice(-1, false)])
    if targets is [index, ..] &&
      (Some(body.bind(e.g.id, Face, index)) catch { _ => None }) is Some(first) {
      options.append([Replace(first, 0), Merge(first)])
    }
  } else if datum.radius_mm is Some(r) {
    options.push(Diameter(2 * r + 1))
  }
  options.push(Heal)
  if datum.role is Planar {
    if targets is [idx] && body.faces.any(f => f.surface is Spline(_)) {
      if (Some(body.bind(e.g.id, Face, idx)) catch { _ => None }) is Some(other) {
        options.push(Hollow(1, Some(other)))
      }
    } else {
      options.push(Hollow(1, None))
    }
  }
  if datum.role is Planar {
    options.push(Drill({ u: 0, v: 0, diameter: 4, depth: None, entry: Plain, }))
  }
  e.face_assistant(key, op)
  let names = options.map(edit_name)
  fn change(edit : @brep.Edit, refresh : Bool) {
    e.g.layers[e.index] = direct_layer(s.id, s.anchor, edit)
    if refresh {
      e.render()
    } else {
      e.refresh()
    }
  }
  if op is MatchFace(target, order, ratio) {
    el(panel, "strong", edit_name(op), "") |> ignore
    let refs = seam_targets(body, key.reference)
    let selected = refs.search_by(r => r == target)
    if selected is None {
      refs.insert(0, target)
    }
    section_choices(
      panel,
      l("Reference face", "参考面"),
      refs.map(owner_label),
      selected.unwrap_or(0),
      i => change(MatchFace(refs[i], order, ratio), true),
    )
    section_choices(
      panel,
      l("Continuity", "连续性"),
      [
        l("G0 · Position", "G0 · 位置"),
        l("G1 · Tangent", "G1 · 相切"),
        l("G2 · Curvature", "G2 · 曲率"),
      ],
      order,
      k => change(MatchFace(target, k, if k == 0 { 1 } else { ratio }), true),
    )
    if order > 0 {
      let amount = field(panel, l("Tangent scale", "切向比例"), ratio)
      view.inputs.push(amount)
      set(
        amount,
        "oninput",
        v(fn() { change(MatchFace(target, order, num(amount)), false) }),
      )
    }
    el(
      panel,
      "small",
      l(
        "Sampled maxima along the shared edge", "共享边上的采样最大值",
      ),
      "",
    )
    |> ignore
    seam_reading(
      body,
      key.reference,
      target,
      el(panel, "div", "", "seam-before"),
      l("Before", "修改前"),
    )
    let output = el(panel, "div", "", "seam-after")
    set(output, "ariaLive", v("polite"))
    view.measure = Some(output)
    return
  }
  section_choices(
    panel,
    l("Face operation", "面操作"),
    names,
    names.search_by(n => n == edit_name(op)).unwrap_or(0),
    fn(i) { change(options[i], true) },
  )
  fn numeric(
    box : V,
    label : String,
    initial : Double,
    make : (Double) -> @brep.Edit,
  ) {
    let f = field(box, label, initial)
    view.inputs.push(f)
    set(f, "oninput", v(fn() { change(make(num(f)), false) }))
  }
  fn direction(axis : @solid.Vec, apply : (@solid.Vec) -> @brep.Edit) {
    section_choices(
      panel,
      l("Axis", "轴向"),
      ["U", "V"],
      if axis == y {
        1
      } else {
        0
      },
      fn(i) { change(apply(if i == 0 { u } else { y }), true) },
    )
  }
  let pair = el(panel, "div", "", "ft-pair")
  let ang = l("Angle °", "角度 °")
  let gap = l("Offset mm", "偏移 mm")
  match op {
    Chamfer(_, _) | Fillet(_, _) | VaryRadius(_, _, _) | MatchFace(_, _, _) =>
      return
    Offset(h) => numeric(panel, gap, h, x => Offset(x))
    Drill(spec) => {
      let mut h = spec
      fn update(next : @brep.Hole) -> @brep.Edit {
        h = next
        Drill(next)
      }
      numeric(pair, "U mm", h.u, n => update({ ..h, u: n, }))
      numeric(pair, "V mm", h.v, n => update({ ..h, v: n, }))
      numeric(panel, l("Hole diameter mm", "孔径 mm"), h.diameter, n => {
        update({ ..h, diameter: n, })
      })
      section_choices(
        panel,
        l("Extent", "深度方式"),
        [l("Through", "贯穿"), l("Blind", "盲孔")],
        if h.depth is None {
          0
        } else {
          1
        },
        i => {
          change(
            Drill({ ..h, depth: if i == 0 { None } else { Some(h.diameter) }, }),
            true,
          )
        },
      )
      if h.depth is Some(d) {
        numeric(panel, l("Depth mm", "孔深 mm"), d, n => {
          update({ ..h, depth: Some(n), })
        })
      }
      section_choices(
        panel,
        l("Entry", "孔口"),
        [
          l("Plain", "直孔"),
          l("Counterbore", "柱形沉孔"),
          l("Countersink", "锥形沉孔"),
          l("Round thread", "圆牙螺纹"),
        ],
        match h.entry {
          Plain => 0
          Counterbore(_, _) => 1
          Countersink(_, _) => 2
          RoundThread(_, _, _) => 3
        },
        i => {
          change(
            Drill({
              ..h,
              entry: match i {
                1 => Counterbore(h.diameter * 2, h.diameter / 2)
                2 => Countersink(h.diameter * 2, 90)
                3 => RoundThread(h.diameter / 2, h.diameter / 10, false)
                _ => Plain
              },
            }),
            true,
          )
        },
      )
      if h.entry is (Counterbore(d, x) | Countersink(d, x)) {
        let seat = el(panel, "div", "", "ft-pair")
        let flat = h.entry is Counterbore(_, _)
        let mut width = d
        let mut dim = x
        fn resize() -> @brep.Edit {
          update({
            ..h,
            entry: if flat {
              Counterbore(width, dim)
            } else {
              Countersink(width, dim)
            },
          })
        }
        numeric(seat, l("Entry Ø mm", "孔口直径 mm"), d, fn(n) {
          width = n
          resize()
        })
        numeric(
          seat,
          if flat {
            l("Seat depth mm", "沉孔深度 mm")
          } else {
            l("Angle °", "夹角 °")
          },
          x,
          fn(n) {
            dim = n
            resize()
          },
        )
      }
      if h.entry is RoundThread(p, g, left) {
        let controls = el(panel, "div", "", "ft-pair")
        let mut pitch = p
        let mut groove = g
        numeric(controls, l("Pitch mm", "螺距 mm"), p, fn(n) {
          pitch = n
          update({ ..h, entry: RoundThread(pitch, groove, left), })
        })
        numeric(controls, l("Radial depth mm", "牙深 mm"), g, fn(n) {
          groove = n
          update({ ..h, entry: RoundThread(pitch, groove, left), })
        })
        section_choices(
          panel,
          l("Hand", "旋向"),
          [l("Right", "右旋"), l("Left", "左旋")],
          if left {
            1
          } else {
            0
          },
          i => {
            change(
              Drill({ ..h, entry: RoundThread(pitch, groove, i == 1), }),
              true,
            )
          },
        )
        el(
          panel,
          "small",
          l(
            "Custom sinusoidal profile · 2–24 turns. Hole diameter sets the minor diameter.",
            "自定义正弦牙型 · 2–24 圈。孔径指定内螺纹小径。",
          ),
          "",
        )
        |> ignore
      }
    }
    Hollow(h, other) => {
      if other is Some(r) {
        el(
          panel,
          "small",
          l("Second opening · ", "第二个开口 · ") + owner_label(r),
          "",
        )
        |> ignore
      }
      numeric(panel, l("Wall thickness mm", "壁厚 mm"), h, x => {
        Hollow(x, other)
      })
      el(
        panel,
        "small",
        l(
          "Positive grows inward. Negative grows outward.", "正值向内，负值向外。",
        ),
        "",
      )
      |> ignore
    }
    Diameter(d) =>
      numeric(panel, l("Diameter mm", "直径 mm"), d, x => Diameter(x))
    Move(p) =>
      for (name, a) in [("U", p.x), ("V", p.y)] {
        numeric(pair, name + " mm", a, fn(n) {
          guard e.current().form is Direct(Move(q)) else { return op }
          Move(if name == "U" { { ..q, x: n, } } else { { ..q, y: n, } })
        })
      }
    Rotate(axis, a) => {
      direction(axis, axis => {
        Rotate(
          axis,
          if e.current().form is Direct(Rotate(_, angle)) {
            angle
          } else {
            a
          },
        )
      })
      numeric(panel, ang, a, x => Rotate(axis, x))
    }
    Draft(axis, a, h) => {
      let mut angle = a
      let mut height = h
      direction(axis, x => Draft(x, angle, height))
      numeric(pair, ang, a, fn(n) {
        angle = n
        Draft(axis, angle, height)
      })
      numeric(pair, l("Pivot mm", "枢轴偏移 mm"), h, fn(n) {
        height = n
        Draft(axis, angle, height)
      })
    }
    Divide(axis, h) => {
      let mut height = h
      direction(axis, x => Divide(x, height))
      numeric(panel, gap, h, fn(n) {
        height = n
        Divide(axis, height)
      })
    }
    Slice(h, above) => {
      let mut height = h
      numeric(panel, gap, h, fn(n) {
        height = n
        Slice(height, above)
      })
      section_choices(
        panel,
        l("Keep side", "保留侧"),
        [l("Negative", "负侧"), l("Positive", "正侧")],
        if above {
          1
        } else {
          0
        },
        i => change(Slice(height, i == 1), true),
      )
    }
    Replace(target, _) | Merge(target) => {
      let mut gap_value = if op is Replace(_, h) { h } else { 0.0 }
      let selected = body.locate(e.g.id, target) catch { _ => -1 }
      section_choices(
        panel,
        l("Second face", "第二个面"),
        targets.map(i => owner_label(catalog.faces[i])),
        targets.search_by(k => k == selected).unwrap_or(-1),
        fn(i) {
          let next = body.bind(e.g.id, Face, targets[i]) catch {
            err => {
              set(e.status, "textContent", v(message(err)))
              return
            }
          }
          change(
            if op is Merge(_) {
              Merge(next)
            } else {
              Replace(next, gap_value)
            },
            true,
          )
        },
      )
      if op is Replace(_, h) {
        numeric(panel, gap, h, fn(n) {
          gap_value = n
          Replace(target, n)
        })
      }
    }
    Heal => el(panel, "small", edit_detail(op), "") |> ignore
  }
}
