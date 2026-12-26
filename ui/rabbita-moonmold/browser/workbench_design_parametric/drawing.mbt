///|
fn Editor::paint(self : Editor) -> Unit {
  let c = self.canvas
  let w = scalar(c, "clientWidth")
  let h = scalar(c, "clientHeight")
  if w < 50 || h < 50 {
    return
  }
  let ctx = call(c, "getContext", [v("2d")])
  let ratio = @host.number(global_value("devicePixelRatio")).min(2.0)
  if scalar(c, "width") != (w * ratio).floor() ||
    scalar(c, "height") != (h * ratio).floor() {
    set(c, "width", v(w * ratio))
    set(c, "height", v(h * ratio))
  }
  call_void(ctx, "setTransform", [v(ratio), v(0), v(0), v(ratio), v(0), v(0)])
  call_void(ctx, "clearRect", [v(0), v(0), v(w), v(h)])
  let p = plane(self.tree.base, self.face) catch { _ => return }
  let scale = ((w - 78).max(10) / p.width).min((h - 88).max(10) / p.height)
  self.scale = scale
  let a = p.width * scale
  let b = p.height * scale
  let x = (w - a) / 2
  let y = (h - b) / 2
  fn path() {
    call_void(ctx, "beginPath", [])
  }
  fn line(x1 : Double, y1 : Double, x2 : Double, y2 : Double) {
    path()
    call_void(ctx, "moveTo", [v(x1), v(y1)])
    call_void(ctx, "lineTo", [v(x2), v(y2)])
    call_void(ctx, "stroke", [])
  }
  fn fill(color : String, edge : String) {
    set(ctx, "fillStyle", v(color))
    set(ctx, "strokeStyle", v(edge))
    call_void(ctx, "fill", [])
    call_void(ctx, "stroke", [])
  }
  fn outline(inset : Double) {
    path()
    let mut r = 0.0
    let mut bevel = false
    if p.axis == 2 {
      for f in self.tree.steps {
        if !f.enabled {
          continue
        }
        match f.operation {
          Round(d) => r = d * scale
          Chamfer(d) => {
            r = d * scale
            bevel = true
          }
          _ => ()
        }
      }
    }
    let i = inset * scale
    if 2.0 * i >= a.min(b) {
      return
    }
    if bevel {
      let radius = (r - (2.0 - 2.0.sqrt()) * i).max(0.0)
      let u = x + i
      let z = y + i
      for
        (dx, dy) in [
          (radius, 0.0),
          (a - 2.0 * i - radius, 0.0),
          (a - 2.0 * i, radius),
          (a - 2.0 * i, b - 2.0 * i - radius),
          (a - 2.0 * i - radius, b - 2.0 * i),
          (radius, b - 2.0 * i),
          (0.0, b - 2.0 * i - radius),
          (0.0, radius),
        ] {
        call_void(ctx, "lineTo", [v(u + dx), v(z + dy)])
      }
      call_void(ctx, "closePath", [])
    } else {
      call_void(ctx, "roundRect", [
        v(x + i),
        v(y + i),
        v(a - 2.0 * i),
        v(b - 2.0 * i),
        v(if p.circular { a / 2 - i } else { (r - i).max(0.0) }),
      ])
    }
  }
  set(ctx, "strokeStyle", v("#1c2c39"))
  for i in 0..<=(w / 28).to_int() {
    let u = i.to_double() * 28
    line(u, 0, u, h)
  }
  for i in 0..<=(h / 28).to_int() {
    let z = i.to_double() * 28
    line(0, z, w, z)
  }
  outline(0)
  fill("#233f50", "#9cc6d8")
  for step in self.tree.steps {
    if step.enabled &&
      p.axis == 2 &&
      step.operation is Shell(t) &&
      t.is_finite() &&
      t > 0 {
      outline(t)
      fill("#142532", "#7092a4")
    }
  }
  if self.active == -2 {
    for rule in self.tree.rules {
      if rule is Fit(_, width, depth, _, _) && size_ok(width) && size_ok(depth) {
        path()
        call_void(ctx, "rect", [
          v((w - width * scale) / 2),
          v((h - depth * scale) / 2),
          v(width * scale),
          v(depth * scale),
        ])
        fill("#254540", "#9af2d2")
        if width * scale > 100 && depth * scale > 24 {
          set(ctx, "fillStyle", v("#c2f4e1"))
          set(ctx, "font", v("13px system-ui"))
          set(ctx, "textAlign", v("center"))
          call_void(ctx, "fillText", [
            v(
              l("Item", "物品") +
              " · " +
              width.to_string() +
              " × " +
              depth.to_string(),
            ),
            v(w / 2),
            v(h / 2 - 10),
          ])
        }
      }
    }
  }
  set(ctx, "strokeStyle", v("#5e8091"))
  call_void(ctx, "setLineDash", [sequence([v(5), v(5)])])
  line(x - 9, h / 2, x + a + 9, h / 2)
  line(w / 2, y - 9, w / 2, y + b + 9)
  call_void(ctx, "setLineDash", [sequence([])])
  for i, f in self.tree.steps {
    guard f.enabled && sketch(f.operation) is Some(s) && s.face == self.face else {
      continue
    }
    let pts = placements(p, s) catch { _ => continue }
    let (du, dv) = s.profile.size()
    for k, pos in pts {
      let u = x + pos.u * scale
      let z = y + b - pos.v * scale
      call_void(ctx, "save", [])
      call_void(ctx, "translate", [v(u), v(z)])
      call_void(ctx, "rotate", [v(-pos.angle)])
      path()
      call_void(ctx, "roundRect", [
        v(-du * scale / 2),
        v(-dv * scale / 2),
        v(du * scale),
        v(dv * scale),
        v(if s.profile is Rectangle(_, _) { 0.0 } else { dv * scale / 2 }),
      ])
      let edge = if i == self.active { "#9af2d2" } else { "#9fb8ca" }
      set(ctx, "lineWidth", v(if i == self.active { 2 } else { 1 }))
      fill(
        match f.operation {
          Extrude(_, _) => "#387763"
          Pocket(_, _) => "#18303e"
          _ => "#0c1015"
        },
        edge,
      )
      call_void(ctx, "restore", [])
      if i == self.active && k == 0 {
        set(ctx, "strokeStyle", v("#ffce80"))
        line(u - 6, z, u + 6, z)
        line(u, z - 6, u, z + 6)
      }
    }
  }
  if self.active == -2 && self.context is Some(group) {
    self.draw_datum(ctx, group, p, x, y, scale)
  }
  set(ctx, "fillStyle", v("#d7e7ef"))
  set(ctx, "font", v("13px system-ui"))
  set(ctx, "textAlign", v("center"))
  let axes = ["X", "Y", "Z"]
  call_void(ctx, "fillText", [
    v(
      self.face +
      "  ·  " +
      axes[(p.axis + 1) % 3] +
      " " +
      p.width.to_string() +
      " × " +
      axes[(p.axis + 2) % 3] +
      " " +
      p.height.to_string() +
      " mm",
    ),
    v(w / 2),
    v(y - 18),
  ])
  if self.selected() is Some(s) {
    let u = anchor(s.anchor_u, p.width, s.u) catch { _ => return }
    let z = anchor(s.anchor_v, p.height, s.v) catch { _ => return }
    call_void(ctx, "fillText", [
      v(
        axes[(p.axis + 1) % 3] +
        " " +
        snap(u).to_string() +
        "   " +
        axes[(p.axis + 2) % 3] +
        " " +
        snap(z).to_string() +
        " mm",
      ),
      v(w / 2),
      v(y + b + 27),
    ])
  }
}

///|
fn snap(n : Double) -> Double {
  (n * 1000 + 0.5).floor() / 1000
}

///|
fn offset(kind : String, extent : Double, position : Double) -> Double {
  snap(
    match kind {
      "min" => position
      "max" => extent - position
      _ => position - extent / 2
    },
  )
}

///|
fn Editor::bind_sketch(self : Editor) -> Unit {
  let c = self.canvas
  let mut down = undef()
  fn change(event : V) {
    guard self.selected() is Some(s) && self.scale > 0 else { return }
    let p = plane(self.tree.base, self.face) catch { _ => return }
    let dx = scalar(event, "clientX") - scalar(down, "clientX")
    let dy = scalar(event, "clientY") - scalar(down, "clientY")
    fn delta(axis : String, dimension : String) -> Double {
      let dist = scalar(down, axis) - scalar(c, dimension) / 2
      if dist.abs() <= 3 {
        0.0
      } else {
        dist / self.scale
      }
    }
    let x = p.width / 2 + delta("offsetX", "clientWidth")
    let y = p.height / 2 - delta("offsetY", "clientHeight")
    let profile = if dx.abs() + dy.abs() < 5 {
      s.profile
    } else {
      let w = snap(2.0 * dx.abs() / self.scale)
      let h = snap(2.0 * dy.abs() / self.scale)
      match s.profile {
        Circle(_) => Circle(snap(2.0 * (dx * dx + dy * dy).sqrt() / self.scale))
        Slot(_, _) => Slot(w, h)
        Rectangle(_, _) => Rectangle(w, h)
      }
    }
    let next = {
      ..s,
      profile,
      u: offset(s.anchor_u, p.width, x),
      v: offset(s.anchor_v, p.height, y),
    }
    let f = self.tree.steps[self.active]
    self.tree.steps[self.active] = {
      ..f,
      operation: replace_sketch(f.operation, next),
    }
    self.refresh()
  }
  set(
    c,
    "onpointerdown",
    v(fn(event : V) {
      if exists(down) || scalar(event, "button") != 0 || self.selected() is None {
        return
      }
      down = event
      call_void(c, "setPointerCapture", [prop(event, "pointerId")])
      change(event)
    }),
  )
  set(
    c,
    "onpointermove",
    v(fn(event : V) {
      if exists(down) && scalar(event, "pointerId") == scalar(down, "pointerId") {
        change(event)
      }
    }),
  )
  fn finish(event : V) {
    if exists(down) && scalar(event, "pointerId") == scalar(down, "pointerId") {
      down = undef()
      self.render()
    }
  }
  set(c, "onpointerup", v(finish))
  set(c, "onpointercancel", v(finish))
}

///|
fn Editor::focus_reference(e : Editor) -> Unit {
  if e.focus_rule >= 0 && e.focus_rule < e.tree.rules.length() {
    for target in drivers(e.tree.rules[e.focus_rule]) {
      for f in e.tree.steps {
        if target.has_prefix(f.id.to_string() + ".") &&
          sketch(f.operation) is Some(s) {
          e.face = s.face
          return
        }
      }
    }
  }
}

///|
// The line is a projection of the selected source, never a model edge.
fn Editor::draw_datum(
  e : Editor,
  ctx : V,
  c : Context,
  p : Plane,
  x : Double,
  y : Double,
  scale : Double,
) -> Unit {
  guard e.focus_rule >= 0 &&
    e.focus_rule < e.tree.rules.length() &&
    e.tree.rules[e.focus_rule] is Reference(target, id, key, _, delta) &&
    coordinates(e.tree, target) is Some((axis, _, _)) &&
    geometric_key(key) else {
    return
  }
  let (origin, extent) = stock_frame(c.members[c.index]) catch { _ => return }
  for j, t in c.trees {
    if c.id(j) != id {
      continue
    }
    let rows = datums(c.members[j], t) catch { _ => return }
    guard rows.search_by(d => d.key == key && d.axis == axis) is Some(k) else {
      return
    }
    let value = rows[k].value - origin[axis]
    let vertical = (p.axis + 1) % 3 == axis
    call_void(ctx, "save", [])
    for i, amount in [value, value + delta] {
      if amount < -0.001 || amount > extent[axis] + 0.001 {
        continue
      }
      let pos = if vertical {
        x + amount * scale
      } else {
        y + (p.height - amount) * scale
      }
      let color = if i == 0 { "#ffce80" } else { "#9af2d2" }
      set(ctx, "strokeStyle", v(color))
      call_void(ctx, "setLineDash", [sequence([v(6), v(4)])])
      call_void(ctx, "beginPath", [])
      if vertical {
        call_void(ctx, "moveTo", [v(pos), v(y - 4)])
        call_void(ctx, "lineTo", [v(pos), v(y + p.height * scale + 4)])
      } else {
        call_void(ctx, "moveTo", [v(x - 4), v(pos)])
        call_void(ctx, "lineTo", [v(x + p.width * scale + 4), v(pos)])
      }
      call_void(ctx, "stroke", [])
    }
    set(ctx, "fillStyle", v("#ffce80"))
    set(ctx, "font", v("12px system-ui"))
    set(ctx, "textAlign", v("center"))
    call_void(ctx, "fillText", [
      v(
        c.names[j] +
        " · " +
        rows[k].label +
        " · Δ " +
        snap(delta).to_string() +
        " mm",
      ),
      v(x + p.width * scale / 2),
      v(y + p.height * scale + 24),
      v(p.width * scale + 52),
    ])
    call_void(ctx, "restore", [])
  }
}
