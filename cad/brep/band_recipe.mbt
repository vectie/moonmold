///|
// Change the integer basis of the parameter lattice. In this frame a
// primitive (p,q) winding is one horizontal turn and the transverse
// coordinate is -q*u + p*v. The inverse preserves every lattice copy.
priv struct TurnBasis {
  p : Double
  q : Double
  a : Double
  b : Double
}

///|
fn turn_basis(low : Array[@nurbs.Curve]) -> TurnBasis raise {
  guard !low.is_empty() else { fail("Provide two winding rims") }
  for c in low {
    c.validate()
  }
  let d = low[low.length() - 1].at(1).point.sub(low[0].at(0).point)
  winding_basis(d)
}

///|
fn winding_basis(d : Vec) -> TurnBasis raise {
  let p = d.x.round()
  let q = d.y.round()
  guard d.sub(v(p, q, 0)).length() < 1.0e-11 && (p.abs() + q.abs()) * EPS < 1 else {
    fail("Close the band rim at an integer winding")
  }
  let mut x = (p.abs(), if p < 0 { -1.0 } else { 1.0 }, 0.0)
  let mut y = (q.abs(), 0.0, if q < 0 { -1.0 } else { 1.0 })
  while y.0 > 0 {
    let k = (x.0 / y.0).floor()
    let r = (x.0 - k * y.0, x.1 - k * y.1, x.2 - k * y.2)
    x = y
    y = r
  }
  guard x.0 == 1 else { fail("Use a primitive winding for both rims") }
  { p, q, a: x.1, b: x.2, }
}

///|
fn TurnBasis::map_curve(
  f : TurnBasis,
  c : @nurbs.Curve,
  inverse : Bool,
) -> @nurbs.Curve raise {
  @nurbs.curve(
    c.basis,
    c.poles.map(t => {
      let x = t.point.x
      let y = t.point.y
      let point = if inverse {
        v(f.p * x - f.b * y, f.q * x + f.a * y, 0)
      } else {
        v(f.a * x + f.b * y, f.p * y - f.q * x, 0)
      }
      { ..t, point, }
    }),
  )
}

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
  let basis = if double_period(support) { Some(turn_basis(low)) } else { None }
  fn exchange(c : @nurbs.Curve, inverse : Bool) -> @nurbs.Curve raise {
    if basis is Some(f) {
      return f.map_curve(c, inverse)
    }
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
      exchange(c, false)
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
  let (_, index) = rim.check(wrap=true, planar=basis is Some(_))
  check_band_copies(rim, index.parts)
  if basis is Some(_) {
    let box = index.tree.bounds()
    guard (box.y1 - box.y0) * EPS < 1 else {
      fail("Cannot separate transverse copies")
    }
    for dy in turn_copies(box.y0, box.y1, box.y0, box.y1) {
      if dy <= 0 {
        continue
      }
      for dx in turn_copies(box.x0, box.x1, box.x0, box.x1) {
        guard !index.touches(index, dx, dy~) else {
          fail("Winding band overlaps a transverse copy")
        }
      }
    }
  }
  { ..rim, edges: rim.edges.map(e => exchange(e, true)), }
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
