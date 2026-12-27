///|
// A cylindrical tool in its own local frame. Each plane cuts a generator
// at z = h + u*cos(t) + v*sin(t). The extrema of differences give an
// exact ordering test over the whole disk, including oblique sections.
priv struct Limit {
  h : Double
  u : Double
  v : Double
  index : Int32
  support : Surface
  sources : Array[String]
}

///|
fn Limit::gap(a : Limit, b : Limit) -> Double {
  let x = a.u - b.u
  let y = a.v - b.v
  a.h - b.h - (x * x + y * y).sqrt()
}

///|
fn Limit::rim(l : Limit, r : Double, f : Frame) -> Array[Curve] {
  [1.0, -1].map(k => {
    Arc(
      f.point(v(0, 0, l.h)),
      f.direction(v(k * r, 0, k * l.u)),
      f.direction(v(0, k * r, k * l.v)),
      @math.PI,
    )
  })
}

///|
fn Stack::cylinder(s : Stack) -> Double? {
  guard s.levels is [lo, hi] &&
    lo.above is [a, b] &&
    a.curve is Arc(o, x, y, angle) &&
    near(o, v(0, 0, 0)) &&
    (angle - @math.PI).abs() < 1.0e-12 &&
    x.x > 0 &&
    near(x, v(x.x, 0, 0)) &&
    near(y, v(0, x.x, 0)) &&
    b.curve.same(Arc(o, x.scale(-1), y.scale(-1), angle)) &&
    lo.caps.length() == 1 &&
    hi.caps.length() == 1 else {
    return None
  }
  Some(x.x)
}

///|
fn cylinder_boolean(
  body : Body,
  tool : Stack,
  r : Double,
  op : Boolean,
) -> Part raise {
  let f = tool.frame
  let base = tool.levels[0]
  let end = tool.levels[1]
  let start : Limit = {
    h: base.height,
    u: 0,
    v: 0,
    index: -1,
    support: Plane(f.point(v(0, 0, base.height)), f.z.scale(-1)),
    sources: base.caps[0].sources,
  }
  let stop : Limit = {
    h: end.height,
    u: 0,
    v: 0,
    index: -1,
    support: Plane(f.point(v(0, 0, end.height)), f.z),
    sources: end.caps[0].sources,
  }
  let mut lo = start
  let mut hi = stop
  let bounds = []
  guard body.edges.all(e => e.curve is Line(_, _)) else {
    fail("Expected straight stock edges")
  }
  for i, face in body.faces {
    guard face.surface is Plane(o, n) &&
      face.positive &&
      body.vertices.all(p => p.sub(o).dot(n) <= EPS) else {
      fail("Cylinder requires convex planar stock")
    }
    let d = o.sub(f.origin).dot(n)
    let k = n.dot(f.z)
    if k.abs() < 1.0e-11 {
      guard d > r + EPS else { fail("Cylinder touches a stock edge") }
      continue
    }
    let l : Limit = {
      h: d / k,
      u: -r * n.dot(f.x) / k,
      v: -r * n.dot(f.y) / k,
      index: i,
      support: face.surface,
      sources: face.sources,
    }
    bounds.push((l, k > 0))
    if k > 0 && l.h <= hi.h {
      hi = l
    }
    if k < 0 && l.h >= lo.h {
      lo = l
    }
  }
  guard hi.gap(lo) > EPS &&
    lo.gap(start) >= -EPS &&
    stop.gap(hi) >= -EPS &&
    bounds.all(e => if e.1 { e.0.gap(hi) >= -EPS } else { lo.gap(e.0) >= -EPS }) else {
    fail("Partial cylindrical intersection at an edge or cap")
  }
  let patches = if op == Common { [] } else { body.patches() }
  fn cap(l : Limit, top : Bool, flip : Bool) {
    let rim = l.rim(r, f)
    patches.push({
      surface: l.support,
      sources: l.sources,
      positive: !flip,
      loops: [if top != flip { rim } else { rim.rev().map(c => c.reverse()) }],
    })
  }
  fn barrel(a : Limit, b : Limit, inner : Bool) {
    let first = a.rim(r, f)
    let last = b.rim(r, f)
    for i, c in first {
      let low = if inner { c.reverse() } else { c }
      let high = if inner { last[i].reverse() } else { last[i] }
      patches.push({
        surface: Cylinder(f, r),
        sources: base.above[i].sources,
        positive: !inner,
        loops: [
          [
            low,
            Line(low.at(1), high.at(1)),
            high.reverse(),
            Line(high.at(0), low.at(0)),
          ],
        ],
      })
    }
  }
  if op != Join {
    barrel(lo, hi, op == Cut)
  }
  for (l, top) in [(lo, false), (hi, true)] {
    if op == Common {
      cap(l, top, false)
      continue
    }
    if l.index < 0 {
      if op == Cut {
        cap(l, top, true)
      }
      continue
    }
    if op == Join {
      let gap = if top { stop.gap(l) } else { l.gap(start) }
      if gap <= EPS {
        guard (l.h - (if top { stop.h } else { start.h })).abs() <= EPS else {
          fail("Tangent cylinder cap")
        }
        continue
      }
      if top {
        barrel(l, stop, false)
        cap(stop, true, false)
      } else {
        barrel(start, l, false)
        cap(start, false, false)
      }
    }
    let rim = l.rim(r, f)
    patches[l.index].loops.push(
      if top {
        rim.rev().map(c => c.reverse())
      } else {
        rim
      },
    )
  }
  { form: Boundary(stitch(patches)), }
}
