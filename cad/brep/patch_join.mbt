///|
// A station can reverse direction, so sort neither by tool parameter
// nor by world position. Each interior tip must have exactly one mate
// on the product of the two parameter domains.
fn join_patches(
  arcs : Array[Array[RulingSpan]],
  periodic~ : Bool,
  wrap_sleeve~ : Bool = true,
  sleeve_closed~ : Bool = false,
  tool_closed~ : Bool = false,
) -> Array[Array[RulingSpan]] raise {
  let tips = []
  for arc in arcs {
    let a = arc[0]
    let b = arc[arc.length() - 1]
    tips.push((a.sleeve[0].point, a.blade[0].point))
    tips.push((b.sleeve[3].point, b.blade[3].point))
  }
  let other = Array::make(tips.length(), -1)
  for i, (x, y) in tips {
    for j in 0..<i {
      let (p, q) = tips[j]
      let left = if wrap_sleeve {
        align_turn(p, x, both=sleeve_closed)
      } else {
        p
      }
      if left.sub(x).length() < 1.0e-10 &&
        (if periodic { align_turn(q, y, both=tool_closed) } else { q })
        .sub(y)
        .length() <
        1.0e-10 {
        guard other[i] < 0 && other[j] < 0 else { fail("Ambiguous patch join") }
        other[i] = j
        other[j] = i
      }
    }
  }
  let used = Array::make(arcs.length(), false)
  let chains = []
  fn walk(start : Int32) -> Unit raise {
    let chain : Array[RulingSpan] = []
    let mut i = start
    let mut length = 0.0
    while i >= 0 && !used[i / 2] {
      used[i / 2] = true
      let arc = arcs[i / 2]
      let forward = i % 2 == 0
      for part in (if forward { arc } else { arc.rev() }) {
        fn orient(ps : Array[@nurbs.Pole], wrap : Bool, first : Bool) {
          let ps = if forward { ps } else { ps.rev() }
          guard chain.last() is Some(prev) else { return ps }
          let last = if first { prev.sleeve } else { prev.blade }
          let delta = last[3].point.sub(ps[0].point)
          let offset = v(
            if wrap {
              delta.x.round()
            } else {
              0
            },
            if (if first { sleeve_closed } else { tool_closed }) {
              delta.y.round()
            } else {
              0
            },
            0,
          )
          // The joining pole is shared. Translate its handle as well
          // so a stationary derivative stays zero at the next knot.
          let result = ps.map(p => { ..p, point: p.point.add(offset), })
          let start = last[3].point
          result[0] = last[3]
          result[1] = {
            ..ps[1],
            point: start.add(ps[1].point.sub(ps[0].point)),
          }
          result
        }
        let sleeve = orient(part.sleeve, wrap_sleeve, true)
        let blade = orient(part.blade, periodic, false)
        // One common, strictly increasing knot vector for both lifts.
        let hi = length +
          sleeve[3].point.sub(sleeve[0].point).length() +
          blade[3].point.sub(blade[0].point).length()
        guard hi > length else { fail("Collapsed patch span") }
        chain.push({ lo: length, hi, sleeve, blade, })
        length = hi
      }
      i = other[if forward { i + 1 } else { i - 1 }]
    }
    guard i < 0 || i == start else { fail("Broken patch chain") }
    if i == start {
      // Use two open edges for a closed contour, sharing both vertices.
      let mid = chain.length() / 2
      guard mid > 0 else { fail("Collapsed patch loop") }
      chains.push(chain[:mid].to_owned())
      chains.push(chain[mid:].to_owned())
    } else {
      chains.push(chain)
    }
  }
  for i, (x, y) in tips {
    if other[i] < 0 {
      guard (!wrap_sleeve && (x.x == 0 || x.x == 1)) ||
        (!sleeve_closed && (x.y == 0 || x.y == 1)) ||
        (!tool_closed && (y.y == 0 || y.y == 1)) ||
        (!periodic && (y.x == 0 || y.x == 1)) else {
        fail("Loose patch endpoint")
      }
      if !used[i / 2] {
        walk(i)
      }
    }
  }
  for i in 0..<arcs.length() {
    if !used[i] {
      walk(2 * i)
    }
  }
  chains
}

///|
// Every cubic belongs to one original tensor cell. Translate whole
// spans, never isolated poles, as either path passes its seam.
fn patch_lifts(
  s : @nurbs.Surface,
  path : @nurbs.Curve,
  periodic~ : Bool,
) -> Array[(Double, Array[@nurbs.Pole])] raise {
  let us = s.u.breaks()
  let vs = s.v.breaks()
  let both = periodic && double_period(s)
  let rows = []
  for (lo, hi, ps) in path.spans(0, 1) {
    let p = path.at((lo + hi) / 2).point
    let shift = if periodic { p.x.floor() } else { 0.0 }
    let rise = if both { p.y.floor() } else { 0.0 }
    let (a, b) = trim_cell(us, p.x - shift)
    let (c, d) = trim_cell(vs, p.y - rise)
    let uv = ps.map(h => {
      ..h,
      point: v(
        (h.point.x - shift - a) / (b - a),
        (h.point.y - rise - c) / (d - c),
        0,
      ),
    })
    guard uv.all(h => {
        h.point.x >= -1.0e-10 &&
        h.point.x <= 1 + 1.0e-10 &&
        h.point.y >= -1.0e-10 &&
        h.point.y <= 1 + 1.0e-10
      }) &&
      tensor_lift(s.trim(a, b, c, d).net, uv) is Some(row) else {
      fail("Cannot lift a joined patch span")
    }
    rows.push((hi, row))
  }
  rows
}

///|
// Recheck the actual curves after assembly, including any shared
// endpoint adjustment, curve reversal or clipping to a physical rim.
fn joined_trace(
  a : @nurbs.Surface,
  b : @nurbs.Surface,
  x : @nurbs.Curve,
  y : @nurbs.Curve,
  periodic~ : Bool,
  wrap_sleeve~ : Bool = true,
) -> @nurbs.Curve raise {
  let first = patch_lifts(a, x, periodic=wrap_sleeve)
  let second = patch_lifts(b, y, periodic~)
  guard first.length() == second.length() else {
    fail("Mismatched patch spans")
  }
  for i, (t, row) in second {
    if i > 0 {
      row[0] = { ..row[0], point: second[i - 1].1[row.length() - 1].point, }
    }
    guard t == first[i].0 && bounded_difference(first[i].1, row) else {
      fail("Unresolved joined patch residual")
    }
  }
  trim_rows_curve(second[0].1.length() - 1, second)
}
