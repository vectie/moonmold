///|
// The charts need not have the same knots, degrees, parameters or
// weights. Keep the target cells whose hulls can meet each source cell.
// Siblings share target subdivisions only for this intersection.
priv struct SectionTile {
  net : @nurbs.Surface
  bounds : Limits
  points : Array[Vec]
  normal : Vec
  children : Array[SectionTile]
}

///|
fn section_tile(s : @nurbs.Surface) -> SectionTile {
  let f = s.at(0.5, 0.5)
  let points = []
  for row in s.net {
    for p in row {
      points.push(p.point)
    }
  }
  {
    net: s,
    bounds: spline_limits(s),
    points,
    normal: f.du.cross(f.dv),
    children: [],
  }
}

///|
fn section_strips(s : @nurbs.Surface, n : Int32) -> Array[@nurbs.Surface] raise {
  let pieces = []
  let mut rest = s
  for i in 1..<n {
    let (a, b) = rest.split(1.0 / (n + 1 - i).to_double())
    pieces.push(a)
    rest = b
  }
  pieces.push(rest)
  pieces
}

///|
fn section_tiles(s : @nurbs.Surface, n : Int32) -> Array[SectionTile] raise {
  let tiles = []
  for col in section_strips(s, n) {
    for row in section_strips(col.transpose(), n) {
      tiles.push(section_tile(row.transpose()))
    }
  }
  tiles
}

///|
priv struct SectionWindow {
  source : SectionTile
  targets : Array[SectionTile]
}

///|
fn SectionWindow::divide(
  w : SectionWindow,
  n : Int32,
) -> Array[SectionWindow] raise {
  let children = section_tiles(w.source.net, n).map(source => SectionWindow::{
    source,
    targets: [],
  })
  let size = w.source.bounds.high.sub(w.source.bounds.low).length()
  for b in w.targets {
    // A small target inside a large source cell may survive intact
    // for several levels. Refine it only when the source catches up.
    let tiles = if b.bounds.high.sub(b.bounds.low).length() < size * 0.5 {
      [b]
    } else {
      if b.children.is_empty() {
        b.children.append(section_tiles(b.net, 2))
      }
      b.children
    }
    for t in tiles {
      for cell in children {
        let s = cell.source
        if s.bounds.overlaps(t.bounds) &&
          !hulls_apart(s.points, t.points, [
            s.normal,
            s.normal.scale(-1),
            t.normal,
            t.normal.scale(-1),
          ]) {
          cell.targets.push(t)
        }
      }
    }
  }
  children
}

///|
// Signs of n_target dot source tangent at possible intersections.
// A common strict sign excludes a reversal, even between knot spans.
// A closed component would have an extremum in both chart directions.
fn SectionWindow::simple(w : SectionWindow) -> Bool raise {
  if w.targets.is_empty() {
    return true
  }
  let cones = w.targets.map(t => {
    (chart_directions(t.net).rays, chart_directions(t.net.transpose()).rays)
  })
  fn monotone(rays : Array[Vec]) -> Bool {
    let (a, b) = cones[0]
    let sign = if a[0].cross(b[0]).dot(rays[0]) > 0 { 1.0 } else { -1.0 }
    for (us, vs) in cones {
      for u in us {
        for t in vs {
          let n = u.cross(t)
          if rays.any(d => n.dot(d) * sign <= 1.0e-11) {
            return false
          }
        }
      }
    }
    true
  }
  let s = w.source.net
  let u = monotone(chart_directions(s).rays)
  let v = monotone(chart_directions(s.transpose()).rays)
  if !u && !v {
    return false
  }
  if u && v {
    return true
  }
  // On the two remaining edges we must also exclude an even number
  // of crossings. Bound the boundary curve separately from the patch.
  let net = if u { s } else { s.transpose() }
  for edge in [net.net[0], net.net[net.net.length() - 1]] {
    let pts = edge.map(p => p.point)
    let rays = []
    for i in 1..<pts.length() {
      let d = pts[i].sub(pts[i - 1])
      rays.push(
        if d.length() > 1.0e-13 {
          d.scale(1 / d.length())
        } else {
          @solid.v(0, 0, 0)
        },
      )
    }
    if !monotone(rays) &&
      !w.targets.all(t => {
        hulls_apart(pts, t.points, [
          w.source.normal,
          w.source.normal.scale(-1),
          t.normal,
          t.normal.scale(-1),
        ])
      }) {
      return false
    }
  }
  true
}

///|
// Compare complete directed rims in a projection normal to axis.
// The adjacent rim chord is transverse to this side on both grids
// by the signed direction test. Use it to define a common station.
fn matching_rims(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  axis : Vec,
) -> Bool raise {
  let transverse = a.net[a.net.length() - 1][0].point.sub(a.net[0][0].point)
  let station = transverse.cross(axis)
  guard station.length() > 1.0e-12 else { return false }
  for last in [false, true] {
    let first = a.net[if last { a.net.length() - 1 } else { 0 }]
    let second = b.net[if last { b.net.length() - 1 } else { 0 }]
    let origin = first[0].point
    let chord = first[first.length() - 1].point.sub(origin)
    let normal = chord.cross(axis)
    guard normal.length() > 1.0e-12 else { return false }
    fn straight(row : Array[@nurbs.Pole]) {
      row.all(p => {
        p.point.sub(origin).dot(normal).abs() <= 1.0e-12 * normal.length()
      })
    }
    if straight(first) && straight(second) {
      continue
    }
    let x = if chord.dot(station) > 0 {
      station.unit()
    } else {
      station.unit().scale(-1)
    }
    let y = axis.cross(x)
    fn profiles(basis : @nurbs.Basis, row : Array[@nurbs.Pole]) raise {
      @nurbs.curve(basis, row)
      .spans(0, 1)
      .map(span => {
        Profile(
          span.2.map(p => {
            let q = p.point.sub(origin)
            { ..p, point: v(q.dot(x), q.dot(y), 0), }
          }),
        )
      })
    }
    let left = profiles(a.v, first)
    let right = profiles(b.v, second)
    if !same_projected_path(left, right) {
      return false
    }
  }
  true
}

///|
// Consume both partitions in physical order. Never skip a short
// knot interval or infer equality from shared endpoints alone.
fn same_projected_path(left : Array[Profile], right : Array[Profile]) -> Bool {
  for p in left + right {
    for k in 1..<p.0.length() {
      guard p.0[k].point.x > p.0[k - 1].point.x else { return false }
    }
  }
  let mut i = 0
  let mut j = 0
  while i < left.length() && j < right.length() {
    let a = left[i]
    let b = right[j]
    let (p, q) = if a.last().sub(b.last()).length() <= 1.0e-12 {
      i += 1
      j += 1
      (a, b)
    } else if a.last().x < b.last().x {
      guard a.last().x > b.first().x else { return false }
      let (head, tail) = b.cut(a.last().x)
      right[j] = tail
      i += 1
      (a, head)
    } else {
      guard b.last().x > a.first().x && b.last().x < a.last().x else {
        return false
      }
      let (head, tail) = a.cut(b.last().x)
      left[i] = tail
      j += 1
      (head, b)
    }
    if p.timed_gap(q) is Some(gap) &&
      gap.all(d => d.x * d.x + d.y * d.y <= 1.0e-24) {
      continue
    }
    guard p.same_graph(q, 0) else { return false }
  }
  i == left.length() && j == right.length()
}

///|
// Two injective projections with matching rims cover the same
// domain, even when the inverse charts differ inside.
fn independent_chart(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  delta : Vec,
) -> SectionField? raise {
  let origin = a.at(0, 0).point
  let d = if delta.length() > 1.0e-12 {
    delta
  } else {
    a.at(1, 0).point.sub(origin).cross(a.at(0, 1).point.sub(origin))
  }
  guard d.length() > 1.0e-12 else { return None }
  let axis = d.unit()
  for u in [0.0, 1] {
    for t in [0.0, 1] {
      if a.at(u, t).point.sub(b.at(u, t).point).cross(axis).length() > 1.0e-12 {
        return None
      }
    }
  }
  guard injective_projection(a, axis) &&
    injective_projection(b, axis) &&
    matching_rims(a, b, axis) &&
    matching_rims(a.transpose(), b.transpose(), axis) else {
    return None
  }
  let direction = if b.at(0.5, 0.5).normal().dot(axis) > 0 {
    axis
  } else {
    axis.scale(-1)
  }
  Some({ net: a, other: Spline(b), axis: direction, common: false, })
}

///|
// Move a proposed divider away from an extremum of a regular branch.
// This search only chooses where to split. It cannot discard a cell.
// A missed extremum still has to pass the directional bounds above.
fn SectionField::grazes_divider(
  g : SectionField,
  mid : Vec,
  width : Double,
  n : Int32,
) -> Bool raise {
  for axis in [v(1, 0, 0), v(0, 1, 0)] {
    for i in 1..<n {
      let p = mid.add(
        v(axis.y, axis.x, 0).scale(
          (i.to_double() / n.to_double() - 0.5) * width,
        ),
      )
      let mut a = p.sub(axis.scale(width / 2))
      let mut b = p.add(axis.scale(width / 2))
      let (ha, da) = g.value(a)
      let (hb, db) = g.value(b)
      let slope = da.dot(axis)
      if (ha.abs() < 1.0e-11 && slope.abs() < 1.0e-8) ||
        (hb.abs() < 1.0e-11 && db.dot(axis).abs() < 1.0e-8) {
        return true
      }
      if slope * db.dot(axis) >= 0 || ha * hb < 0 {
        continue
      }
      for _ in 0..<24 {
        let p = a.add(b).scale(0.5)
        let (height, d) = g.value(p)
        if height.abs() < 1.0e-10 {
          return true
        }
        if d.dot(axis) * slope > 0 {
          a = p
        } else {
          b = p
        }
      }
    }
  }
  false
}
