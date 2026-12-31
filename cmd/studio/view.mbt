///|
const INK : Int32 = 0x203447

///|
const SUB : Int32 = 0x536878

///|
const RULE : Int32 = 0xD9E2E8

///|
const ACCENT : Int32 = 0x006D68

///|
const WASH : Int32 = 0xD8F1ED

///|
const PAGE : Int32 = 0xF5F8FA

///|
fn Studio::draw_model(s : Studio, p : Paint) -> Unit raise {
  let frame = s.frame()
  let w = p.canvas.width
  let view = frame.raster
  let c = s.camera
  // The adaptive grid is anchored to the view target. Units on the
  // ruler and the model always use the same orthographic scale.
  let mut mm = 1.0
  while mm * c.scale < 36 {
    mm *= 10
  }
  while mm * c.scale > 360 {
    mm /= 10
  }
  if mm * c.scale > 180 {
    mm /= 5
  } else if mm * c.scale > 90 {
    mm /= 2
  }
  let step = mm * c.scale
  let width = view.width
  let height = view.height
  let out = p.canvas.colors
  for j in 0..<height {
    let b = (j + TOP) * w + LEFT
    let a = j * width
    for i in 0..<width {
      out[b + i] = view.colors[a + i]
    }
  }
  let mut y = c.y - (c.y / step).floor() * step
  while y < height.to_double() {
    let mut x = c.x - (c.x / step).floor() * step
    while x < width.to_double() {
      if view.owners[y.to_int() * width + x.to_int()] < 0 {
        out[(y.to_int() + TOP) * w + LEFT + x.to_int()] = 0xB7C8D2
      }
      x += step
    }
    y += step
  }
  let active = if s.draft is Some(_) {
    None
  } else if s.hover is Some(_) {
    s.hover
  } else {
    s.selected
  }
  for i, part in s.show().parts {
    for j, path in part.view.paths {
      let pick = Pick::{ part: i, kind: Edge, index: j, }
      let highlight = active == Some(pick) ||
        (s.draft is None && s.station is Some(a) && a.picks.contains(pick)) ||
        (s.draft is None && s.selected == Some(pick))
      let face = active is Some({ part: k, kind: Face, index: t, }) &&
        k == i &&
        part.body.edges[j].faces.contains(t)
      let color = if highlight {
        0xDF632A
      } else if face {
        ACCENT
      } else {
        0x395468
      }
      for k in 1..<path.length() {
        let a = frame.points[i][path[k - 1]]
        let b = frame.points[i][path[k]]
        let d = b.sub(a)
        let n = d.x.abs().max(d.y.abs()).ceil().to_int().max(1)
        // Clip the parameter range before walking pixels when zoomed.
        let mut lo = 0.0
        let mut hi = 1.0
        for (o, delta, bound) in [(a.x, d.x, width), (a.y, d.y, height)] {
          if delta.abs() > 1.0e-9 {
            let u = -o / delta
            let z = (bound.to_double() - o) / delta
            lo = lo.max(u.min(z))
            hi = hi.min(u.max(z))
          } else if o < 0 || o >= bound.to_double() {
            hi = -1
          }
        }
        if lo > hi {
          continue
        }
        let r = if highlight { 2 } else if face { 1 } else { 0 }
        for
          q in (lo * n.to_double()).floor().to_int()..<=(hi * n.to_double())
          .ceil()
          .to_int() {
          let hit = a.add(d.scale(q.to_double() / n.to_double()))
          if frame.visible(hit) {
            p.rect(
              LEFT + hit.x.to_int() - r,
              TOP + hit.y.to_int() - r,
              2 * r + 1,
              2 * r + 1,
              color,
            )
          }
        }
      }
    }
    if active is Some({ part: k, kind: Vertex, index: t, }) && k == i {
      let point = frame.points[i][t]
      if frame.visible(point) {
        p.rect(
          LEFT + point.x.to_int() - 6,
          TOP + point.y.to_int() - 6,
          13,
          13,
          0xDB5826,
          r=6,
        )
      }
    }
  }
  let x0 = LEFT + 28
  let basis = c.basis()
  for lines in [s.show().grid, s.overlay().map(o => o.strokes).unwrap_or([])] {
    for (a, b) in lines {
      let u = basis.project(a)
      let v1 = basis.project(b)
      if u.x >= 0 &&
        u.x < width.to_double() &&
        v1.x >= 0 &&
        v1.x < width.to_double() &&
        u.y >= 0 &&
        u.y < height.to_double() &&
        v1.y >= 0 &&
        v1.y < height.to_double() {
        p.line(
          LEFT + u.x.to_int(),
          TOP + u.y.to_int(),
          LEFT + v1.x.to_int(),
          TOP + v1.y.to_int(),
          0xE55629,
          thickness=2,
        )
      }
    }
  }
  let y0 = TOP + height - 30
  p.line(x0, y0, x0 + step.to_int(), y0, SUB)
  for x in [x0, x0 + step.to_int()] {
    p.line(x, y0 - 4, x, y0 + 4, SUB)
  }
  p.text(x0, y0 - 11, mm.to_string() + " mm", SUB, size=12)
  let basis = c.basis()
  let ox = LEFT + width - 60
  let oy = TOP + height - 58
  for
    (dir, name, color) in [
      (v(1, 0, 0), "X", 0xB44437),
      (v(0, 1, 0), "Y", 0x147662),
      (v(0, 0, 1), "Z", 0x2D60A1),
    ] {
    let dx = dir.dot(basis.right)
    let dy = dir.dot(basis.down)
    if dx * dx + dy * dy < 0.02 {
      continue
    }
    p.line(
      ox,
      oy,
      ox + (dx * 30).to_int(),
      oy + (dy * 30).to_int(),
      color,
      thickness=2,
    )
    p.text(
      ox + (dx * 42).to_int(),
      oy + (dy * 42).to_int() + 4,
      name,
      color,
      size=12,
      strong=true,
      center=true,
    )
  }
}
