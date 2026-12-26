///|
using @host {lookup, number}

///|
priv struct Vec {
  x : Double
  y : Double
  z : Double
}

///|
fn vec(p : V) -> Vec {
  {
    x: number(lookup(p, v(0))),
    y: number(lookup(p, v(1))),
    z: number(lookup(p, v(2))),
  }
}

///|
fn length(p : Vec) -> Double {
  (p.x * p.x + p.y * p.y + p.z * p.z).sqrt()
}

///|
fn plus(p : Vec, d : Vec, scale : Double) -> Vec {
  { x: p.x + d.x * scale, y: p.y + d.y * scale, z: p.z + d.z * scale, }
}

///|
fn dot(p : Vec, q : Vec) -> Double {
  p.x * q.x + p.y * q.y + p.z * q.z
}

///|
priv struct Tile {
  points : Array[Vec]
  face : String
  shade : Double
}

///|
priv struct View {
  canvas : V
  size : Vec
  circle : Bool
  mut yaw : Double
  mut pitch : Double
  mut right : Vec
  mut up : Vec
  mut tip : Vec
  mut dragging_load : Bool
  mut arrow_scale : Double
  mut faces : Array[Tile]
}

///|
fn axis(name : String) -> Int32 {
  match name {
    "+X" | "-X" => 0
    "+Y" | "-Y" => 1
    _ => 2
  }
}

///|
fn end_point(size : Vec, name : String) -> Vec {
  let s = if name.has_prefix("-") { -0.5 } else { 0.5 }
  match axis(name) {
    0 => { x: s * size.x, y: 0, z: 0, }
    1 => { x: 0, y: s * size.y, z: 0, }
    _ => { x: 0, y: 0, z: s * size.z, }
  }
}

///|
fn outlines(view : View) -> Array[Tile] {
  let n = if view.circle { 32 } else { 4 }
  let tiles : Array[Tile] = []
  let rings = Array::makei(2, z => {
    Array::makei(n, i => {
      let theta = i.to_double() * 6.283185307179586 / n.to_double()
      let x = if view.circle {
        @math.cos(theta)
      } else if i == 0 || i == 3 {
        -1.0
      } else {
        1.0
      }
      let y = if view.circle {
        @math.sin(theta)
      } else if i < 2 {
        -1.0
      } else {
        1.0
      }
      {
        x: x * view.size.x / 2,
        y: y * view.size.y / 2,
        z: (z.to_double() - 0.5) * view.size.z,
      }
    })
  })
  for i in 0..<n {
    let j = (i + 1) % n
    let face = if view.circle { "" } else { ["-Y", "+X", "+Y", "-X"][i] }
    tiles.push({
      points: [rings[0][i], rings[0][j], rings[1][j], rings[1][i]],
      face,
      shade: 0.0,
    })
  }
  for i in 0..<2 {
    tiles.push({
      points: rings[i],
      face: if i == 0 {
        "-Z"
      } else {
        "+Z"
      },
      shade: 0.0,
    })
  }
  tiles
}

///|
// The solver returns section-major bricks. Draw only exterior quads. Use
// the actual FE displacements and keep the undeformed edges separate.
fn surface(result : V, scale : Double, stress : Bool) -> Array[Tile] {
  let study = prop(result, "case")
  let fine = text(study, "resolution") == "fine"
  let n = if fine { 6 } else { 4 }
  let layers = if fine { 24 } else { 12 }
  let k = axis(text(study, "fixed_face"))
  let names = ["X", "Y", "Z"]
  let points : Array[Vec] = []
  let motion : Array[Double] = []
  for i, p in entries(prop(result, "points_mm")) {
    let d = vec(lookup(prop(result, "displacement_mm"), v(i)))
    points.push(plus(vec(p), d, scale))
    motion.push(length(d))
  }
  let tiles : Array[Tile] = []
  let indices = [
    [0, 2, 6, 4],
    [1, 3, 7, 5],
    [0, 1, 5, 4],
    [2, 3, 7, 6],
    [0, 1, 3, 2],
    [4, 5, 7, 6],
  ]
  for i, c in entries(prop(result, "cells")) {
    let outside = [
      i % n == 0,
      i % n == n - 1,
      i / n % n == 0,
      i / n % n == n - 1,
      i / (n * n) == 0,
      i / (n * n) == layers - 1,
    ]
    for j, on in outside {
      if !on {
        continue
      }
      let ids = indices[j].map(r => number(lookup(c, v(r))).to_int())
      let label = if j < 4 && text(study, "shape") == "cylinder" {
        ""
      } else {
        (if j % 2 == 0 { "-" } else { "+" }) + names[(k + 1 + j / 2) % 3]
      }
      let shade = if stress {
        number(lookup(prop(result, "von_mises_mpa"), v(i))) /
        scalar(result, "peak_mpa")
      } else {
        ids.fold(init=0.0, fn(sum, id) { sum + motion[id] }) /
        (4.0 * scalar(result, "max_mm"))
      }
      tiles.push({ points: ids.map(r => points[r]), face: label, shade, })
    }
  }
  tiles
}

///|
fn paint_color(t : Double) -> String {
  let stops = [
    [40, 80, 148],
    [35, 151, 180],
    [95, 202, 177],
    [247, 207, 103],
    [241, 95, 70],
  ]
  let x = t.max(0.0).min(1.0) * 4.0
  let i = x.to_int().min(3)
  let rgb = Array::makei(3, j => {
    let d = stops[i + 1][j] - stops[i][j]
    (stops[i][j].to_double() + d.to_double() * (x - i.to_double()))
    .to_int()
    .to_string()
  })
  "rgb(" + rgb.join(",") + ")"
}

///|
fn trace(ctx : V, points : Array[Vec]) -> Unit {
  call_void(ctx, "beginPath", [])
  for i, p in points {
    call_void(ctx, if i == 0 { "moveTo" } else { "lineTo" }, [v(p.x), v(p.y)])
  }
  if points.length() > 2 {
    call_void(ctx, "closePath", [])
  }
}

///|
fn View::paint(
  self : View,
  tiles : Array[Tile],
  fixed : String,
  force : Vec,
  show : Bool,
) -> Unit {
  let c = self.canvas
  let w = scalar(c, "clientWidth")
  let h = scalar(c, "clientHeight")
  if w < 1 || h < 1 {
    return
  }
  let ratio = number(global_value("devicePixelRatio")).min(2.0)
  if scalar(c, "width") != (w * ratio).floor() ||
    scalar(c, "height") != (h * ratio).floor() {
    put(c, "width", v(w * ratio)) |> ignore
    put(c, "height", v(h * ratio)) |> ignore
  }
  let ctx = call(c, "getContext", [v("2d")])
  call_void(ctx, "setTransform", [v(ratio), v(0), v(0), v(ratio), v(0), v(0)])
  call_void(ctx, "clearRect", [v(0), v(0), v(w), v(h)])
  let a = self.yaw
  let b = self.pitch
  let right : Vec = { x: @math.cos(a), y: @math.sin(a), z: 0, }
  let up : Vec = {
    x: 0.0 - @math.sin(a) * @math.sin(b),
    y: @math.cos(a) * @math.sin(b),
    z: @math.cos(b),
  }
  let eye : Vec = {
    x: @math.sin(a) * @math.cos(b),
    y: 0.0 - @math.cos(a) * @math.cos(b),
    z: @math.sin(b),
  }
  self.right = right
  self.up = up
  let d = self.size
  fn span(q : Vec) -> Double {
    q.x.abs() * d.x + q.y.abs() * d.y + q.z.abs() * d.z
  }
  let scale = (w * 0.68 / span(right))
    .min(h * 0.60 / span(up))
    .min(w * 1.6 / length(d))
  fn project(p : Vec) -> Vec {
    {
      x: w / 2 + scale * dot(right, p),
      y: h / 2 - scale * dot(up, p),
      z: dot(eye, p),
    }
  }
  let faces = tiles.map(t => { ..t, points: t.points.map(project), })
  fn depth(t : Tile) -> Double {
    t.points.fold(init=0.0, fn(s, p) { s + p.z }) /
    t.points.length().to_double()
  }
  faces.sort_by(fn(x, y) { depth(x).compare(depth(y)) })
  self.faces = faces
  put(ctx, "lineWidth", v(1)) |> ignore
  for tile in faces {
    trace(ctx, tile.points)
    let color = if show {
      paint_color(tile.shade)
    } else if tile.face == fixed {
      "#328578"
    } else if tile.face == "+Z" {
      "#91b9cf"
    } else if tile.face.has_suffix("Y") {
      "#527794"
    } else {
      "#3d617c"
    }
    put(ctx, "fillStyle", v(color)) |> ignore
    call_void(ctx, "fill", [])
    put(ctx, "strokeStyle", v(if show { "#0b1a3238" } else { "#a0d1df70" }))
    |> ignore
    call_void(ctx, "stroke", [])
  }
  let base = outlines(self)
  for tile in base {
    if tile.face != fixed && !show {
      continue
    }
    if self.circle && tile.face == "" {
      continue
    }
    trace(ctx, tile.points.map(project))
    put(ctx, "lineWidth", v(if tile.face == fixed { 2.5 } else { 1.0 }))
    |> ignore
    put(
      ctx,
      "strokeStyle",
      v(if tile.face == fixed { "#adffdd" } else { "#e7f6ffb5" }),
    )
    |> ignore
    call_void(ctx, "setLineDash", [
      if tile.face == fixed {
        sequence([])
      } else {
        sequence([v(4), v(4)])
      },
    ])
    call_void(ctx, "stroke", [])
  }
  call_void(ctx, "setLineDash", [sequence([])])
  let start = project(end_point(d, fixed))
  let from = project(plus({ x: 0, y: 0, z: 0, }, end_point(d, fixed), -1.0))
  // Keep newtons per pixel constant throughout a drag.
  if !self.dragging_load {
    self.arrow_scale = (w.min(h) * 0.16).min(90.0) / length(force).max(0.001)
  }
  let factor = self.arrow_scale
  let tip : Vec = {
    x: from.x + dot(right, force) * factor,
    y: from.y - dot(up, force) * factor,
    z: 0,
  }
  self.tip = tip
  trace(ctx, [from, tip])
  put(ctx, "strokeStyle", v("#0c1015")) |> ignore
  put(ctx, "lineWidth", v(6)) |> ignore
  call_void(ctx, "stroke", [])
  put(ctx, "strokeStyle", v("#ffc463")) |> ignore
  put(ctx, "lineWidth", v(3)) |> ignore
  call_void(ctx, "stroke", [])
  let angle = @math.atan2(tip.y - from.y, tip.x - from.x)
  fn wing(theta : Double) -> Vec {
    {
      x: tip.x - 14.0 * @math.cos(theta),
      y: tip.y - 14.0 * @math.sin(theta),
      z: 0,
    }
  }
  trace(ctx, [tip, wing(angle + 0.5), wing(angle - 0.5)])
  put(ctx, "strokeStyle", v("#0c1015")) |> ignore
  call_void(ctx, "stroke", [])
  put(ctx, "fillStyle", v("#ffc463")) |> ignore
  call_void(ctx, "fill", [])
  call_void(ctx, "beginPath", [])
  call_void(ctx, "arc", [v(tip.x), v(tip.y), v(5), v(0), v(6.284)])
  call_void(ctx, "stroke", [])
  call_void(ctx, "fill", [])
  put(ctx, "font", v("600 13px system-ui")) |> ignore
  put(ctx, "textAlign", v("center")) |> ignore
  fn label(p : Vec, s : String, color : String, direction : Double) {
    put(ctx, "strokeStyle", v("#0c1015")) |> ignore
    put(ctx, "lineWidth", v(4)) |> ignore
    put(ctx, "fillStyle", v(color)) |> ignore
    let half = scalar(call(ctx, "measureText", [v(s)]), "width") / 2
    let x = p.x + direction * (half + 16)
    let fits = x >= half + 5 && x <= w - half - 5
    let y = if fits {
      p.y + 5
    } else if p.y > h / 2 {
      p.y + 22
    } else {
      p.y - 14
    }
    for op_name in ["strokeText", "fillText"] {
      call_void(ctx, op_name, [
        v(s),
        v(if fits { x } else { p.x.max(half + 5).min(w - half - 5) }),
        v(y.max(18.0).min(h - 8)),
      ])
    }
  }
  let side = if from.x >= start.x { 1.0 } else { -1.0 }
  label(start, l("Fixed ", "固定 ") + fixed, "#adffdd", -side)
  label(tip, fmt(length(force)) + " N", "#ffc463", side)
  // The part-local axes rotate with the body. Keep the numeric fields in
  // that same frame even when the load handle moves in the screen plane.
  let centre : Vec = { x: 44, y: h - 42, z: 0, }
  put(ctx, "font", v("11px system-ui")) |> ignore
  put(ctx, "lineWidth", v(1.5)) |> ignore
  for
    (name, dir, color) in [
      ("X", { x: 1.0, y: 0.0, z: 0.0, }, "#ff998e"),
      ("Y", { x: 0.0, y: 1.0, z: 0.0, }, "#8fdec6"),
      ("Z", { x: 0.0, y: 0.0, z: 1.0, }, "#92c8f6"),
    ] {
    let vector : Vec = { x: dot(right, dir), y: -dot(up, dir), z: 0, }
    trace(ctx, [centre, plus(centre, vector, 23)])
    put(ctx, "strokeStyle", v(color)) |> ignore
    call_void(ctx, "stroke", [])
    put(ctx, "fillStyle", v(color)) |> ignore
    let point = plus(centre, vector, 32)
    call_void(ctx, "fillText", [v(name), v(point.x), v(point.y + 4)])
  }
}

///|
fn View::hit(self : View, x : Double, y : Double) -> String {
  let ctx = call(self.canvas, "getContext", [v("2d")])
  let r = number(global_value("devicePixelRatio")).min(2.0)
  for i in 0..<self.faces.length() {
    let f = self.faces[self.faces.length() - i - 1]
    trace(ctx, f.points)
    if @host.truthy(call(ctx, "isPointInPath", [v(x * r), v(y * r)])) {
      return f.face
    }
  }
  ""
}
