///|
priv struct Viewport {
  x : Double
  y : Double
  u : Double
  w : Double
  scale : Double
}

///|
fn Viewport::map(f : Viewport, p : Vec) -> Vec {
  v(f.x + (p.x - f.u) * f.scale, f.y - (p.y - f.w) * f.scale, 0)
}

///|
fn Viewport::paint(
  f : Viewport,
  s : Sheet,
  lines : Array[ViewLine],
  half? : Double,
  dashed~ : Bool = false,
) -> Unit {
  let mut tip : Vec? = None
  let mut phase = 0.0
  for hidden in [true, false] {
    for l in lines {
      if l.hidden != hidden {
        continue
      }
      let a = f.map(l.a)
      let b = f.map(l.b)
      let mut lo = 0.0
      let mut hi = 1.0
      if half is Some(d) {
        fn limit(p : Double, q : Double) {
          if p < 0 && q < 0 {
            hi = -1
          } else if p < 0 {
            lo = lo.max(p / (p - q))
          } else if q < 0 {
            hi = hi.min(p / (p - q))
          }
        }
        limit(a.x - f.x + d, b.x - f.x + d)
        limit(f.x + d - a.x, f.x + d - b.x)
        limit(a.y - f.y + d, b.y - f.y + d)
        limit(f.y + d - a.y, f.y + d - b.y)
      }
      if hi <= lo {
        continue
      }
      let p = a.add(b.sub(a).scale(lo))
      let q = a.add(b.sub(a).scale(hi))
      if hidden && dashed {
        // Keep dash phase in paper millimetres. Otherwise each short
        // chord of a hidden arc restarts a dash and appears solid.
        if !(tip is Some(last) && last.sub(p).length() < 1.0e-7) {
          phase = 0
        }
        let length = q.sub(p).length()
        let mut at = 0.0
        while at < length - 1.0e-9 {
          let on = phase < 2
          let stop = if on { 2.0 } else { 3.2 }
          let step = (stop - phase).min(length - at)
          if on && step > 0.001 {
            let a = p.add(q.sub(p).scale(at / length))
            let b = p.add(q.sub(p).scale((at + step) / length))
            s.line(a.x, a.y, b.x, b.y, Hidden)
          }
          at += step
          phase = if phase + step >= stop - 1.0e-10 {
            if on {
              2.0
            } else {
              0.0
            }
          } else {
            phase + step
          }
        }
        tip = Some(q)
      } else if p.sub(q).length() > 0.001 {
        s.line(p.x, p.y, q.x, q.y, if hidden { Hidden } else { Object })
      }
    }
  }
}

///|
// Half-open intervals assign a vertex to only one of its two sides.
fn cut_view(mesh : @solid.Mesh, cut : DrawingSection) -> Array[(Vec, Vec)] {
  let at = cut.offset
  let points = if cut.auxiliary {
    mesh.vertices.map(p => cut.project(p))
  } else {
    mesh.vertices
  }
  let lines = []
  for (i, j, k) in mesh.triangles {
    let hits = []
    for (a, b) in [(i, j), (j, k), (k, i)] {
      let p = points[a]
      let q = points[b]
      if (p.y < at) != (q.y < at) {
        let x = p.add(q.sub(p).scale((at - p.y) / (q.y - p.y)))
        hits.push(v(x.x, x.z, 0))
      }
    }
    if hits is [p, q] && p.sub(q).length() > 1.0e-10 {
      lines.push((p, q))
    }
  }
  lines
}

///|
fn Viewport::hatch(
  f : Viewport,
  s : Sheet,
  path : SectionPath,
  reverse~ : Bool = false,
  radius~ : Int32 = 44,
) -> Unit raise {
  let rows = path.lines.map(e => (f.map(e.0), f.map(e.1)))
  if rows.is_empty() {
    s.label(f.x - 26, f.y, "NO MATERIAL AT CUT", 3, Measure)
    return
  }
  // Parity along each diagonal leaves holes empty.
  let sign = if reverse { -1.0 } else { 1.0 }
  for i in -radius..<=radius {
    let k = f.x + sign * f.y + 3 * i.to_double()
    let hits = []
    if path.loops is Some(loops) {
      // x + sign*y = k in paper coordinates, with paper Y inverted.
      let axis = path.cut.right.sub(path.cut.up.scale(sign))
      let offset = f.u - sign * f.w + 3 * i.to_double() / f.scale
      for w in loops {
        for p in w.crossings(axis, offset) {
          hits.push(f.x + (p.dot(path.cut.right) - f.u) * f.scale)
        }
      }
    } else {
      for (a, b) in rows {
        let u = a.x + sign * a.y - k
        let w = b.x + sign * b.y - k
        if (u < 0) != (w < 0) {
          hits.push(a.x + (b.x - a.x) * u / (u - w))
        }
      }
    }
    hits.sort()
    guard hits.length() % 2 == 0 else { fail("Open section at hatch line") }
    for j in 0..<(hits.length() / 2) {
      let x = hits[2 * j]
      let y = hits[2 * j + 1]
      if y - x > 0.001 {
        s.line(x, sign * (k - x), y, sign * (k - y), Hatch)
      }
    }
  }
  for (a, b) in rows {
    s.line(a.x, a.y, b.x, b.y, CutLine)
  }
}

///|
fn Sheet::dimension(
  s : Sheet,
  a : Vec,
  b : Vec,
  offset : Vec,
  value : Double,
  suffix~ : String = "",
) -> Unit {
  let p = a.add(offset)
  let q = b.add(offset)
  let n = offset.unit()
  let d = q.sub(p).unit()
  for k in [a, b] {
    let tip = k.add(offset)
    s.line(k.x + n.x, k.y + n.y, tip.x + n.x * 2, tip.y + n.y * 2, Measure)
    let slash = d.add(n).scale(1.1)
    s.line(
      tip.x - slash.x,
      tip.y - slash.y,
      tip.x + slash.x,
      tip.y + slash.y,
      Measure,
    )
  }
  s.line(p.x, p.y, q.x, q.y, Measure)
  let label = dimension_text(value) + suffix
  let width = label.length().to_double() * 1.92
  if offset.x == 0 {
    s.label((p.x + q.x - width) / 2, p.y + 5, label, 3.2, Measure)
  } else {
    s.label(p.x + 2, (p.y + q.y) / 2 + 1, label, 3.2, Measure)
  }
}

///|
fn top_view(p : Vec) -> Vec {
  p
}

///|
fn front_view(p : Vec) -> Vec {
  v(p.x, p.z, -p.y)
}

///|
fn iso_view(p : Vec) -> Vec {
  v(
    (p.x + p.y) / 2.0.sqrt(),
    (-p.x + p.y + 2 * p.z) / 6.0.sqrt(),
    (p.x - p.y + p.z) / 3.0.sqrt(),
  )
}
