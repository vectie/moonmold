///|
// Author both rims in the support's UV coordinates. The periodic
// coordinate advances one turn from start to finish, possibly
// reversing in between. The other coordinate runs from low to high.
fn winding_boundary(
  support : @nurbs.Surface,
  low : Array[@nurbs.Curve],
  high : Array[@nurbs.Curve],
) -> SheetLoop raise {
  let axis = periodic_axis(support)
  guard axis != 0 else { fail("A band needs a periodic support") }
  fn exchange(c : @nurbs.Curve) -> @nurbs.Curve raise {
    if axis == 1 {
      return c
    }
    @nurbs.curve(
      c.basis,
      c.poles.map(p => { ..p, point: v(p.point.y, p.point.x, 0), }),
    )
  }
  fn walk(
    edges : Array[@nurbs.Curve],
    reverse : Bool,
  ) -> Array[SheetUse] raise {
    guard !edges.is_empty() else { fail("Provide two winding rims") }
    let path = edges.map(c => {
      c.validate()
      guard c.poles.all(p => p.point.z == 0) else {
        fail("Use UV coordinates for the band")
      }
      exchange(c)
    })
    let start = path[0].at(0).point
    let end = path[path.length() - 1].at(1).point
    guard end.sub(start).sub(v(1, 0, 0)).length() < 1.0e-11 else {
      fail("Each rim must advance one turn")
    }
    for i in 1..<path.length() {
      guard path[i].at(0).point.sub(path[i - 1].at(1).point).length() < 1.0e-11 else {
        fail("Open winding rim")
      }
    }
    let oriented = if reverse { path.rev().map(reversed_uv) } else { path }
    oriented.map(c => {
      curve: remap_u(c, -start.x.floor(), 1),
      seam: 0,
      rim: None,
      span: (0, 1),
    })
  }
  guard band_cycles([walk(low, false), walk(high, true)]) is [ring] else {
    fail("Expected one winding band")
  }
  let rim = SheetLoop::{
    name: "/band",
    outer: true,
    edges: ring.map(e => e.curve),
  }
  let (_, index) = rim.check(wrap=true)
  check_band_copies(rim, index.parts)
  { ..rim, edges: rim.edges.map(exchange), }
}

///|
// The planar wire check sees only one lift. Compare every overlapping
// translate as well. Only the two physical endpoints on the chosen
// cut may meet their neighbours on the next copy.
fn check_band_copies(band : SheetLoop, parts : Array[Side]) -> Unit raise {
  let phase = band.cut_start()
  let seam = band.edges.filter(c => band.connector(c))
  guard seam.length() == 2 else { fail("Ambiguous winding seam") }
  let physical = parts.filter(p => {
    let a = p.curve.at(0)
    let b = p.curve.at(1)
    !seam.any(e => near(e.at(0).point, a) && near(e.at(1).point, b))
  })
  for a in physical {
    let p = a.curve.at(0)
    let q = a.curve.at(1)
    for b in physical {
      let r = b.curve.at(0)
      let s = b.curve.at(1)
      if r.y.min(s.y) > p.y.max(q.y) + EPS || r.y.max(s.y) < p.y.min(q.y) - EPS {
        continue
      }
      for
        dx in turn_copies(
          r.x.min(s.x),
          r.x.max(s.x),
          p.x.min(q.x),
          p.x.max(q.x),
        ) {
        if dx <= 0 {
          continue
        }
        let next = b.curve.placed(@solid.translation(v(dx, 0, 0)))
        let mut invalid = false
        crossings(a.curve, next, x => {
          let join = dx == 1 &&
            (x.x - phase - 1).abs() < EPS &&
            (
              (near(x, p) && near(x, next.at(1))) ||
              (near(x, q) && near(x, next.at(0)))
            )
          if !join {
            invalid = true
          }
        })
        guard !invalid else { fail("Rims intersect across the periodic seam") }
      }
    }
  }
}
