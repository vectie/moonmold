///|
// For a plane or matching positive rational bases the numerator
// is a scalar spline. Subdivision preserves its convex hull and
// coefficient sign variations bound the number of edge roots.
fn SectionField::numerator(g : SectionField) -> @nurbs.Surface? raise {
  if !g.common && !(g.other is Plane(_, _)) {
    return g.quadric_net()
  }
  let rows = g.net.net.mapi((i, row) => {
    row.mapi((j, p) => {
      let h = match g.other {
        Plane(o, n) => p.point.sub(o).dot(n)
        Spline(b) if g.common => p.point.sub(b.net[i][j].point).dot(g.axis)
        _ => 0.0
      }
      @nurbs.Pole::{ point: v(0, 0, h * p.weight), weight: 1, }
    })
  })
  Some(@nurbs.surface(g.net.u, g.net.v, rows))
}

///|
// Multiply Bernstein basis functions in homogeneous coordinates.
// This isolates small closed bores even when every corner misses.
fn SectionField::quadric_net(g : SectionField) -> @nurbs.Surface? raise {
  let s = g.net
  let m = s.u.degree
  let n = s.v.degree
  let (frame, r) = match g.other {
    Sphere(f, r) | Cylinder(f, r) | Cone(f, r, _) => (f, r)
    _ => return None
  }
  if s.net.length() != m + 1 || s.net[0].length() != n + 1 {
    return g.quadric_spans()
  }
  let data = s.net.map(row => {
    row.map(p => {
      let d = p.point.sub(frame.origin)
      let z = d.dot(frame.z)
      let radial = if g.other is Sphere(_, _) {
        d
      } else {
        d.sub(frame.z.scale(z))
      }
      let radius = match g.other {
        Cone(_, _, k) => r + k * z
        _ => r
      }
      (radial.scale(p.weight), radius * p.weight)
    })
  })
  guard data.all(row => row.all(p => p.1 > 0)) else { return None }
  fn factor(n : Int32, i : Int32, j : Int32) -> Double {
    choose(n, i) * choose(n, j) / choose(2 * n, i + j)
  }
  let grid = Array::makei(2 * m + 1, _ => Array::make(2 * n + 1, 0.0))
  for i, row in data {
    for j, (p, a) in row {
      for k, col in data {
        for l, (q, b) in col {
          grid[i + k][j + l] += (p.dot(q) - a * b) *
            factor(m, i, k) *
            factor(n, j, l)
        }
      }
    }
  }
  Some(
    @nurbs.surface(
      @nurbs.bezier(2 * m),
      @nurbs.bezier(2 * n),
      grid.map(row => row.map(z => { point: v(0, 0, z), weight: 1, })),
    ),
  )
}

///|
// Form the homogeneous product on each knot rectangle. Join the
// Bernstein blocks with one shared row or column and retain each
// original parameter break. Chord samples can miss a whole branch.
fn SectionField::quadric_spans(g : SectionField) -> @nurbs.Surface? raise {
  section_blocks(g.net, 2, net => {
    guard SectionField::{ ..g, net, }.quadric_net() is Some(cell) else {
      return None
    }
    Some(cell.net)
  })
}

///|
fn section_blocks(
  support : @nurbs.Surface,
  factor : Int32,
  build : (@nurbs.Surface) -> Array[Array[@nurbs.Pole]]? raise,
) -> @nurbs.Surface? raise {
  let xs = support.u.breaks()
  let ys = support.v.breaks()
  let m = factor * support.u.degree
  let n = factor * support.v.degree
  fn basis(ts : Array[Double], degree : Int32) -> @nurbs.Basis raise {
    let knots = [0.0]
    for t in ts {
      knots.append(Array::make(degree, t))
    }
    knots.push(1)
    @nurbs.basis(degree, knots)
  }
  let rows = Array::makei((xs.length() - 1) * m + 1, _ => [])
  for i in 1..<xs.length() {
    for j in 1..<ys.length() {
      let net = support.trim(xs[i - 1], xs[i], ys[j - 1], ys[j])
      guard net.net.length() == net.u.degree + 1 &&
        net.net[0].length() == net.v.degree + 1 &&
        build(net) is Some(cell) else {
        return None
      }
      for k, row in cell {
        if k == 0 && i > 1 {
          continue
        }
        let start = if j == 1 { 0 } else { 1 }
        rows[(i - 1) * m + k].append(row[start:].to_owned())
      }
    }
  }
  Some(@nurbs.surface(basis(xs, m), basis(ys, n), rows))
}

///|
fn simple_edges(s : @nurbs.Surface, x : Double, y : Double, w : Double) -> Bool {
  let mut regular = false
  for dim, axis in [s, s.transpose()] {
    let mut lo = 1.0e50
    let mut hi = -lo
    for i, row in axis.net {
      let mut flips = 0
      let mut prev = 0.0
      for j, p in row {
        let z = p.point.z
        if j > 0 {
          let d = z - row[j - 1].point.z
          lo = lo.min(d)
          hi = hi.max(d)
        }
        if z.abs() > 1.0e-12 {
          if prev * z < 0 {
            flips += 1
          }
          prev = z
        } else if j == 0 || j == row.length() - 1 {
          flips += 1
        }
      }
      if (i == 0 || i == axis.net.length() - 1) && flips > 1 && prev != 0 {
        // A regular section can touch an internal grid line without
        // crossing it. Quadric pullbacks can double the edge degree.
        let start = if dim == 0 { x } else { y }
        let boundary = if i == 0 { start } else { start + w }
        if boundary > 0 &&
          boundary < 1 &&
          row.length() == axis.v.degree + 1 &&
          one_sided_edge(row) {
          continue
        }
        return false
      }
    }
    if lo > 0 || hi < 0 {
      regular = true
    }
  }
  regular
}

///|
fn one_sided_edge(row : Array[@nurbs.Pole]) -> Bool {
  let sign = if row[0].point.z > 0 { 1.0 } else { -1.0 }
  let n = row.length() - 1
  guard row[0].point.z * sign > 1.0e-12 && row[n].point.z * sign > 1.0e-12 else {
    return false
  }
  // Bound both halves at once. A negative midpoint certifies two
  // crossings. Otherwise recurse only where the hull straddles zero.
  fn bounded(values : Array[Double], depth : Int32) -> Bool {
    if values.all(z => z >= -1.0e-14) {
      return true
    }
    guard depth < 32 else { return false }
    let left = [values[0]]
    let right = [values[n]]
    for i in 0..<n {
      for j in 0..<(n - i) {
        values[j] = (values[j] + values[j + 1]) / 2
      }
      left.push(values[0])
      right.push(values[n - i - 1])
    }
    values[0] >= -1.0e-14 &&
    bounded(left, depth + 1) &&
    bounded(right, depth + 1)
  }
  bounded(row.map(p => p.point.z * sign), 0)
}

///|
fn SectionField::segments(
  g : SectionField,
  nodes : Array[Saddle],
  touches? : Array[SheetTouch],
  rim~ : Bool = false,
) -> Array[(Vec, Vec)] raise {
  let out : Array[(Vec, Vec)] = []
  let isolated_contacts = touches is Some(_) &&
    (g.common || g.other is Plane(_, _))
  fn visit(
    x : Double,
    y : Double,
    w : Double,
    cell : @nurbs.Surface?,
    depth : Int32,
    window : SectionWindow?,
  ) -> Unit raise {
    if cell is Some(net) {
      let bounds = spline_limits(net)
      if bounds.low.z > 1.0e-12 || bounds.high.z < -1.0e-12 {
        return
      }
      if touches is Some(points) &&
        isolated_contacts &&
        g.isolated(net, x, y, w, rim) is Some(touch) {
        if points.any(p => near(p.point, touch.point)) {
          guard points.any(p => {
            p.point.sub(touch.point).length() < 1.0e-10 &&
            p.normal.dot(touch.normal) > 1 - 1.0e-10
          }) else {
            fail("Ambiguous neighbouring sheet contacts")
          }
        } else {
          points.push(touch)
        }
        return
      }
      guard bounds.high.z - bounds.low.z > 1.0e-13 else {
        fail("Coincident or singular spline cell")
      }
    }
    let corners = [
      v(x, y, 0),
      v(x + w, y, 0),
      v(x + w, y + w, 0),
      v(x, y + w, 0),
    ]
    let mid = v(x + w / 2, y + w / 2, 0)
    let values = corners.map(p => g.value(p))
    let (h, grad) = g.value(mid)
    let roots = []
    let mut ambiguous = false
    let mut stationary = false
    for i, p in corners {
      let j = (i + 1) % 4
      let a = values[i].0
      let b = values[j].0
      if a.abs() < 1.0e-12 {
        if values[i].1.length() <= 1.0e-9 {
          guard isolated_contacts else { fail("Singular spline intersection") }
          // A stationary corner may belong to several child cells.
          // Prove each incident neighbourhood before merging witnesses.
          stationary = true
        }
        roots.push(p)
      } else if a * b < 0 && b.abs() >= 1.0e-12 {
        roots.push(g.root(p, corners[j], a))
      }
      if cell is None {
        let m = g.value(p.add(corners[j]).scale(0.5)).0
        if a * b > 0 && m * a <= 0 {
          ambiguous = true
        }
      }
    }
    let simple = match cell {
      Some(net) =>
        simple_edges(net, x, y, w) ||
        (
          (
            spline_limits(net).low.z >= -1.0e-12 ||
            spline_limits(net).high.z <= 1.0e-12
          ) &&
          // Equal signs allow a zero at an interior multiple knot.
          // A stationary corner is handled separately below.
          roots.length() <= 1 &&
          (
            !isolated_contacts ||
            (
              roots.length() == 1 &&
              net.net.length() == net.u.degree + 1 &&
              net.net[0].length() == net.v.degree + 1
            )
          )
        )
      None => {
        let stable = values.all(r => r.1.dot(grad) > 0)
        let distant = values.all(r => {
          r.0 * h > 0 && h.abs() > w * r.1.length() * 2
        })
        depth >= 3 &&
        !ambiguous &&
        (stable || (distant && roots.is_empty())) &&
        (window is None || (window is Some(pair) && pair.simple()))
      }
    }
    if g.common &&
      !simple &&
      cell is Some(net) &&
      g.crossing(net, x, y, w, nodes, out) {
      return
    }
    if !stationary &&
      simple &&
      roots.length() < 2 &&
      values.all(r => r.0 * h >= -1.0e-12 * h.abs()) {
      return
    }
    if !stationary &&
      simple &&
      roots is [a, b] &&
      depth >= 2 &&
      g.follows_chord(a, b) {
      // Assign a seam on a subdivision line to just one child.
      if (a.x == x && b.x == x && x > 0) || (a.y == y && b.y == y && y > 0) {
        return
      }
      if !out.any(pair => {
          (near(pair.0, a) && near(pair.1, b)) ||
          (near(pair.1, a) && near(pair.0, b))
        }) {
        out.push((a, b))
      }
      return
    }
    guard depth < 18 else { fail("Unresolved spline cell or tangency") }
    // Do not place a known saddle on a subdivision edge. Keep all four
    // sectors in one child until the derivative bounds isolate them.
    if g.common && cell is Some(net) && !simple && on_saddle_divider(net, 0.5) {
      for n in [3, 5, 7] {
        let mut clear = true
        for i in 1..<n {
          if on_saddle_divider(net, i.to_double() / n.to_double()) {
            clear = false
            break
          }
        }
        if !clear {
          continue
        }
        let h = w / n.to_double()
        for i, col in section_strips(net, n) {
          for j, row in section_strips(col.transpose(), n) {
            visit(
              x + i.to_double() * h,
              y + j.to_double() * h,
              h,
              Some(row.transpose()),
              depth + 1,
              None,
            )
          }
        }
        return
      }
      fail("Unresolved spline cell or tangency")
    }
    let d = w / 2
    if cell is Some(net) {
      let (left, right) = net.split(0.5)
      for i, side in [left, right] {
        let (low, high) = side.transpose().split(0.5)
        visit(
          x + i.to_double() * d,
          y,
          d,
          Some(low.transpose()),
          depth + 1,
          None,
        )
        visit(
          x + i.to_double() * d,
          y + d,
          d,
          Some(high.transpose()),
          depth + 1,
          None,
        )
      }
    } else if window is Some(pair) && !pair.targets.is_empty() {
      let mut n = 2
      for count in [2, 3, 5, 7] {
        n = count
        if !g.grazes_divider(mid, w, count) {
          break
        }
      }
      let step = w / n.to_double()
      for i, child in pair.divide(n) {
        visit(
          x + (i / n).to_double() * step,
          y + (i % n).to_double() * step,
          step,
          None,
          depth + 1,
          Some(child),
        )
      }
    } else {
      for u in [x, x + d] {
        for t in [y, y + d] {
          visit(u, t, d, None, depth + 1, None)
        }
      }
    }
  }
  let window = if !g.common && g.other is Spline(b) {
    Some(SectionWindow::{
      source: section_tile(g.net),
      targets: [section_tile(b)],
    })
  } else {
    None
  }
  visit(0, 0, 1, g.numerator(), 0, window)
  out
}

///|
// A single arc can turn back inside its cell. Projecting both
// tangents onto a nearly perpendicular chord then sends a cubic
// handle into another branch. Split the bounded field before
// fitting, while the sign brackets are still available.
fn SectionField::follows_chord(
  g : SectionField,
  a : Vec,
  b : Vec,
) -> Bool raise {
  let d = b.sub(a)
  let x = g.value(a).1
  let y = g.value(b).1
  let u = x.cross(d).z
  let v = y.cross(d).z
  u * v > 0 &&
  u.abs() > x.length() * d.length() / 3 &&
  v.abs() > y.length() * d.length() / 3
}

///|
// Join in chart space before fitting. A closed section gets two
// vertices so each topological edge has distinct endpoints.
fn SectionField::traces(
  g : SectionField,
  touches? : Array[SheetTouch],
  rim~ : Bool = false,
) -> Array[Curve] raise {
  let nodes = []
  let segments = g.segments(nodes, touches?, rim~)
  let result = []
  fn emit(path : Array[Vec]) -> Unit raise {
    let a = path[0]
    let p = g.net.at(a.x, a.y).point
    let poles = [p]
    for i in 1..<path.length() {
      g.fit(path[i - 1], path[i], poles, 0, nodes)
    }
    let q = poles[poles.length() - 1]
    guard !near(p, q) else { fail("Collapsed freeform trace") }
    let axis = q.sub(p).unit()
    if poles.all(r => r.sub(p).cross(axis).length() < 1.0e-10) {
      result.push(Curve::Line(p, q))
    } else {
      result.push(Trace(poles))
    }
  }
  while segments.pop() is Some((a, b)) {
    let mut path = [a, b]
    for _ in 0..<2 {
      while true {
        let p = path[path.length() - 1]
        if nodes.any(n => near(n.uv, p)) {
          break
        }
        let mut next = -1
        for i, (u, t) in segments {
          if near(p, u) || near(p, t) {
            guard next < 0 else { fail("Branched spline intersection") }
            next = i
          }
        }
        if next < 0 {
          break
        }
        let (u, t) = segments.remove(next)
        path.push(if near(p, u) { t } else { u })
      }
      path = path.rev()
    }
    if near(path[0], path[path.length() - 1]) {
      let k = path.length() / 2
      emit(path[:k + 1].to_owned())
      emit(path[k:].to_owned())
    } else {
      for p in [path[0], path[path.length() - 1]] {
        guard p.x == 0 ||
          p.x == 1 ||
          p.y == 0 ||
          p.y == 1 ||
          nodes.any(n => near(n.uv, p)) else {
          fail("Open interior spline section")
        }
      }
      emit(path)
    }
  }
  result
}
