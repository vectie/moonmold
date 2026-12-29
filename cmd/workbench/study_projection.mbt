///|
// Curves stay continuous on the cover. Translate every copy meeting
// the visible unit chart, including traces that lie on a seam.
fn chart_copies(w : @brep.SheetLoop, axis : Int32) -> Array[(Double, Double)] {
  if axis == 0 {
    return [(0, 0)]
  }
  let xs = w.display_turns()
  if axis != 3 {
    return xs.map(x => (x, 0.0))
  }
  let mut lo = 1.0e30
  let mut hi = -1.0e30
  for edge in w.edges {
    for pole in edge.poles {
      lo = lo.min(pole.point.y)
      hi = hi.max(pole.point.y)
    }
  }
  let copies = []
  for x in xs {
    for
      y in (-hi - 1.0e-7).ceil().to_int()..<=(1.0 - lo + 1.0e-7)
      .floor()
      .to_int() {
      copies.push((x, y.to_double()))
    }
  }
  copies
}

///|
// The projected end rings of an open sleeve can look like filled caps.
// Fill the projection of the material between them. This UV scan is
// display-only and uses the same source as the two chart outlines.
fn wrapped_projection(
  piece : @brep.SheetPiece,
  project : (@solid.Vec) -> (Double, Double),
  rows : Int32,
  swap~ : Bool = false,
  both~ : Bool = false,
) -> String {
  // On a ruled sheet scan along the motion of the two rails.
  fn chart(p : @solid.Vec) {
    if swap {
      @solid.v(p.y, p.x, 0)
    } else {
      p
    }
  }
  let xs = []
  let edges : Array[(@solid.Vec, @solid.Vec)] = []
  let band = !both && piece.loops[0].name == "/band"
  let mut start = piece.loops[0].edges[0].at(0).point.x
  for edge in piece.loops[0].edges {
    start = start.min(edge.at(0).point.x)
  }
  for loop_ in piece.loops {
    for (dx, dy) in chart_copies(loop_, if both { 3 } else { 0 }) {
      let delta = @solid.v(dx, dy, 0)
      for curve in loop_.edges {
        let count = (curve.poles.length() * 3).clamp(min=24, max=512)
        let mut p = chart(curve.at(0).point).add(delta)
        xs.push(p.x)
        for i in 1..<=count {
          let q = chart(curve.at(i.to_double() / count.to_double()).point).add(
            delta,
          )
          if p.x != q.x {
            let (a, b) = if p.x < q.x { (p, q) } else { (q, p) }
            if band {
              let shift = (start - a.x).ceil()
              for dx in [shift - 1, shift] {
                if b.x + dx <= start || a.x + dx >= start + 1 {
                  continue
                }
                let delta = @solid.v(dx, 0, 0)
                edges.push((a.add(delta), b.add(delta)))
                xs.append([a.x + dx, b.x + dx])
              }
            } else {
              edges.push((a, b))
            }
          }
          xs.push(q.x)
          p = q
        }
      }
    }
  }
  if both {
    xs.append([0, 1])
  }
  if band {
    xs.append([start, start + 1])
  }
  xs.sort()
  let path = StringBuilder()
  fn point(p : (Double, Double)) {
    diagram_number(p.0) + " " + diagram_number(p.1)
  }
  fn triangle(
    a : (Double, Double),
    b : (Double, Double),
    c : (Double, Double),
  ) {
    let cross = (b.0 - a.0) * (c.1 - a.1) - (b.1 - a.1) * (c.0 - a.0)
    if cross.abs() < 1.0e-9 {
      return
    }
    let (p, q) = if cross > 0 { (b, c) } else { (c, b) }
    path.write_string("M" + point(a) + "L" + point(p) + "L" + point(q) + "Z")
  }
  let mut lo = xs[0]
  for hi in xs {
    if hi - lo < 1.0e-9 {
      continue
    }
    let u = (lo + hi) / 2
    if (band && (u < start || u > start + 1)) || (both && (u < 0 || u > 1)) {
      lo = hi
      continue
    }
    let stops : Array[(Double, Double)] = []
    for (a, b) in edges {
      if u < a.x || u >= b.x {
        continue
      }
      let slope = (b.y - a.y) / (b.x - a.x)
      stops.push((a.y + slope * (lo - a.x), a.y + slope * (hi - a.x)))
    }
    stops.sort_by((a, b) => (a.0 + a.1).compare(b.0 + b.1))
    let steps = ((hi - lo) * 96).ceil().to_int().max(1)
    for j in 0..<(stops.length() / 2) {
      let a = stops[2 * j]
      let b = stops[2 * j + 1]
      fn station(i : Int32) {
        let t = i.to_double() / steps.to_double()
        let x = lo + (hi - lo) * t
        let y = a.0 + (a.1 - a.0) * t
        let z = b.0 + (b.1 - b.0) * t
        Array::makei(rows + 1, k => {
          project(
            chart(
              @solid.v(
                x,
                (y + (z - y) * k.to_double() / rows.to_double()).clamp(
                  min=0,
                  max=1,
                ),
                0,
              ),
            ),
          )
        })
      }
      let mut prev = station(0)
      for i in 1..<=steps {
        let next = station(i)
        for k in 0..<rows {
          triangle(prev[k], next[k], next[k + 1])
          triangle(prev[k], next[k + 1], prev[k + 1])
        }
        prev = next
      }
    }
    lo = hi
  }
  path.to_string()
}
