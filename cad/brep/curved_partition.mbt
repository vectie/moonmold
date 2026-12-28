///|
// Smooth neighbours propose a partition. A point normal alone never
// accepts a face. The directed rim and every child support must agree.
fn partition_regions(body : Body, ids : Array[Int32]) -> Array[Array[Int32]] {
  let adjacent = Array::makei(body.faces.length(), _ => [])
  for edge in body.edges {
    if edge.faces is [i, j] && ids.contains(i) && ids.contains(j) {
      let p = edge.curve.at(0.5)
      let a = body.patch(body.faces[i]).outward(p)
      let b = body.patch(body.faces[j]).outward(p)
      if near(a, b) {
        adjacent[i].push(j)
        adjacent[j].push(i)
      }
    }
  }
  connected(ids, i => adjacent[i])
}

///|
// A writer may split the rail at an unrelated station on each side.
// The continued span only supplies a candidate. Every child, including
// children along the other spans, must pass the same fit.
fn partition_rail(
  loop_ : Array[@nurbs.Curve],
  a : Int32,
  b : Int32,
) -> @nurbs.Curve raise {
  let paths = []
  for i = a; i != b; i = (i + 1) % loop_.length() {
    let edge = loop_[i]
    let basis = @nurbs.bezier(edge.basis.degree)
    for (_, _, ps) in edge.spans(0, 1) {
      paths.push(@nurbs.curve(basis, ps))
    }
  }
  if paths is [one] {
    return one
  }
  let (k, lo, hi) = chart_span(chart_widths(paths))
  let path = paths[k - 1]
  @nurbs.curve(path.basis, path.spans(lo, hi)[0].2)
}

///|
// Recover a candidate from opposite rails or the four corners.
// Splitting a smooth side adds vertices, not corners. An inner loop
// may also have four corners, so verify every proposal on all faces.
fn partition_frame(
  rim : Array[@nurbs.Curve],
  fits : (@nurbs.Surface) -> Bool raise,
) -> Bool raise {
  let remaining = rim.copy()
  while remaining.pop() is Some(first) {
    let start = first.at(0).point
    let mut c = first
    let corners = []
    let loop_ = [first]
    while true {
      let end = c.at(1).point
      let next = if near(end, start) {
        first
      } else {
        guard remaining.search_by(q => near(q.at(0).point, end)) is Some(k) else {
          return false
        }
        remaining.remove(k)
      }
      if !near(c.at(1).tangent.unit(), next.at(0).tangent.unit()) {
        corners.push(if near(end, start) { 0 } else { loop_.length() })
      }
      if near(end, start) {
        break
      }
      loop_.push(next)
      c = next
    }
    if corners is [a, b, c, d] {
      for (l, x, r, y) in [(a, b, c, d), (b, c, d, a)] {
        let ruled = try {
          let u = partition_rail(loop_, l, x)
          let w = partition_rail(loop_, r, y)
          (!straight_portion(u) || !straight_portion(w)) &&
          fits(@nurbs.ruled(reversed_uv(u), w))
        } catch {
          _ => false
        }
        if ruled {
          return true
        }
      }
      let basis = @nurbs.bezier(1)
      let s = @nurbs.surface(
        basis,
        basis,
        [[a, d], [b, c]].map(row => {
          row.map(k => { point: loop_[k].at(0).point, weight: 1, })
        }),
      )
      if (fits(s) catch { _ => false }) {
        return true
      }
    }
  }
  false
}

///|
// On an injective support the oriented outer and inner wires fix
// coverage. Each partial chart must be orientation-preserving and
// stay on this same support, including between projection samples.
fn partition_support(
  left : Array[SheetTile],
  right : Array[SheetTile],
  rim : Array[@nurbs.Curve],
  other : Array[@nurbs.Curve],
) -> Bool raise {
  fn fits(s : @nurbs.Surface) -> Bool raise {
    let axis = s.at(0.5, 0.5).normal()
    guard injective_projection(s, axis) else { return false }
    for list in [left, right] {
      for tile in list {
        let t = tile.support
        guard t.at(0.5, 0.5).normal().dot(axis) > 0 &&
          injective_projection(t, axis) &&
          (t == s || transferred_cell(t, s, EPS / 2, whole=false)) else {
          return false
        }
      }
    }
    true
  }
  for list in [left, right] {
    if list is [one] && (fits(one.support) catch { _ => false }) {
      return true
    }
  }
  partition_frame(rim, fits) || partition_frame(other, fits)
}

///|
fn curved_partitions(
  before : Body,
  after : Body,
  left : Array[Int32],
  right : Array[Int32],
) -> Array[(Int32, Int32)] raise {
  let a = partition_regions(before, left)
  let b = partition_regions(after, right)
  guard a.length() == b.length() else { fail("Different sheet regions") }
  let targets = b.map(ids => sheet_perimeter(after, ids))
  let used = []
  let pairs = []
  for ids in a {
    let rim = sheet_perimeter(before, ids)
    let matches = []
    for j, other in targets {
      if sheet_boundaries_agree(rim.copy(), other.copy()) {
        matches.push(j)
      }
    }
    guard matches is [k] && !used.contains(k) else {
      fail("Unmatched or ambiguous partition rim")
    }
    used.push(k)
    let l = sheet_supports(before, ids, false, after)
    let r = sheet_supports(after, b[k], false, before)
    guard partition_support(l, r, rim, targets[k]) else {
      fail("Changed partition interior")
    }
    pairs.append(partition_owners(before, ids, after, b[k]))
  }
  pairs
}
