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
  continued_section(paths)
}

///|
fn continued_section(paths : Array[@nurbs.Curve]) -> @nurbs.Curve raise {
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
  tiles : Array[SheetTile],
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
      let rails = []
      for (l, x, r, y) in [(a, b, c, d), (b, c, d, a)] {
        let ruled = try {
          let u = reversed_uv(partition_rail(loop_, l, x))
          let w = partition_rail(loop_, r, y)
          rails.push((u, w))
          (!straight_portion(u) || !straight_portion(w)) &&
          fits(@nurbs.ruled(u, w))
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
      for (l, r) in rails {
        if (partition_sections(tiles, l, r, fits) catch { _ => false }) {
          return true
        }
      }
    }
  }
  false
}

///|
// A returning surface need not have a single injective projection.
// Reuse the loft proof on the open net. Neighbouring cells need a
// common projection. Distant cells must be separated in space.
fn partition_regular(s : @nurbs.Surface, axis : Vec) -> Bool raise {
  if injective_projection(s, axis) {
    return true
  }
  check_surface_cells([s], false, false, []) catch {
    _ => return false
  }
  true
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
  // A child's regularity does not depend on which parent we try.
  let children = (left + right).map(tile => {
    let t = tile.support
    let middle = t.at(0.5, 0.5)
    (t, middle)
  })
  for (t, middle) in children {
    guard partition_regular(t, middle.normal()) else { return false }
  }
  fn fits(s : @nurbs.Surface) -> Bool raise {
    // Reject misplaced sections before composing any high-degree nets.
    for (t, middle) in children {
      if t == s {
        continue
      }
      let (u, v) = s.project(middle.point)
      let target = s.at(u, v)
      guard near(middle.point, target.point) &&
        middle.normal().dot(target.normal()) > 0 else {
        return false
      }
    }
    guard partition_regular(s, s.at(0.5, 0.5).normal()) else { return false }
    children.all(child => {
      child.0 == s || transferred_cell(child.0, s, EPS / 2, whole=false)
    })
  }
  for list in [left, right] {
    if list is [one] && (fits(one.support) catch { _ => false }) {
      return true
    }
  }
  partition_frame(rim, left, fits) || partition_frame(other, right, fits)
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
    if partition_support(l, r, rim, targets[k]) {
      pairs.append(partition_owners(before, ids, after, b[k]))
    } else {
      // A curvature break can separate two patches with a common
      // tangent. Positive-area overlaps propose the two sides of the
      // join even if the writers split it at different vertices.
      // Verify each new directed rim and all its child supports.
      let proposed = partition_owners(before, ids, after, b[k])
      pairs.append(
        verify_regions(before, after, ids, b[k], proposed, check_support=true),
      )
    }
  }
  pairs
}
