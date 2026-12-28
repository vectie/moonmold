///|
/// The slots are valid only on the evaluated body. Save the face and
/// edge references, then resolve them again before choosing a UV interval.
pub struct TrimSource {
  sheet : Sheet
  loops : Array[SheetLoop]
  slots : Array[Array[Int32]]
}

///|
/// Locate a current topological edge in the positively oriented chart.
///
/// ```mbt check
/// test {
///   let select : (@brep.TrimSource, Int32) -> (String, Int32) raise = @brep.TrimSource::select
///   ignore(select)
/// }
/// ```
pub fn TrimSource::select(
  src : TrimSource,
  slot : Int32,
) -> (String, Int32) raise {
  let mut hit = None
  for i, row in src.slots {
    for j, k in row {
      if k == slot {
        guard hit is None else { fail("Ambiguous trim on this face") }
        hit = Some((src.loops[i].name, j))
      }
    }
  }
  guard hit is Some(pair) else {
    fail("The selected edge no longer borders this face")
  }
  pair
}

///|
// Preserve one chart interval per oriented edge. A conic can require
// multiple homogeneous spans, all part of the same selectable edge.
fn planar_edge(c : Curve) -> @nurbs.Curve raise {
  fn pole(p : Vec) -> @nurbs.Pole {
    { point: p, weight: 1, }
  }
  fn segmented(degree : Int32, ps : Array[@nurbs.Pole]) -> @nurbs.Curve raise {
    let spans = (ps.length() - 1) / degree
    let knots = Array::make(degree + 1, 0.0)
    for i in 1..<=spans {
      knots.append(Array::make(degree, i.to_double() / spans.to_double()))
    }
    knots.push(1)
    @nurbs.curve(@nurbs.basis(degree, knots), ps)
  }
  match c {
    Line(a, b) => segmented(1, [pole(a), pole(b)])
    Bezier(a, b, d, e) => segmented(3, [a, b, d, e].map(pole))
    Trace(ps) => segmented(3, ps.map(pole))
    Rational(curve, a, b) =>
      if a < b {
        subcurve_uv(curve, a, b)
      } else {
        reversed_uv(subcurve_uv(curve, b, a))
      }
    Arc(o, x, y, angle) => {
      let n = (angle * 2 / @math.PI).ceil().to_int().max(1)
      let step = angle / n.to_double()
      let w = @math.cos(step / 2)
      let ps = [pole(o.add(x))]
      for i in 1..<=n {
        let t = (i.to_double() - 0.5) * step
        ps.push({
          point: o.add(x.scale(@math.cos(t) / w)).add(y.scale(@math.sin(t) / w)),
          weight: w,
        })
        ps.push(pole(c.at(i.to_double() / n.to_double())))
      }
      segmented(2, ps)
    }
  }
}

///|
fn trim_source(
  net : @nurbs.Surface,
  place : Frame,
  loops : Array[SheetLoop],
  slots : Array[Array[Int32]],
) -> TrimSource {
  let named = loops.filter(w => !w.name.is_empty())
  let base = Sheet::Net(net.placed(place))
  {
    sheet: if named.is_empty() {
      base
    } else {
      Bound(base, named)
    },
    loops,
    slots,
  }
}

///|
// Use a square in physical units, so the UV chord normal is also
// perpendicular in the plane. Include all poles, even on conics.
fn Body::plane_source(
  b : Body,
  f : Face,
  axes : Frame,
  place : Frame,
) -> TrimSource raise {
  let inverse = axes.inverse()
  let mut x = 1.0e90
  let mut y = 1.0e90
  let mut r = -1.0e90
  let mut t = -1.0e90
  let rows = f.loops.map(row => {
    row.map(u => {
      let c = planar_edge(b.trim(u).placed(inverse))
      for p in c.poles {
        guard p.point.z.abs() <= EPS else { fail("Trim leaves its plane") }
        x = x.min(p.point.x)
        y = y.min(p.point.y)
        r = r.max(p.point.x)
        t = t.max(p.point.y)
      }
      c
    })
  })
  let size = (r - x).max(t - y)
  guard size > EPS else { fail("Empty planar face") }
  let linear = @nurbs.bezier(1)
  let net = @nurbs.surface(
    linear,
    linear,
    [x, x + size].map(u => {
      [y, y + size].map(vv => { point: axes.point(v(u, vv, 0)), weight: 1, })
    }),
  )
  let loops = rows.mapi((i, row) => {
    let edges = row.map(c => {
      @nurbs.curve(
        c.basis,
        c.poles.map(p => {
          ..p,
          point: v((p.point.x - x) / size, (p.point.y - y) / size, 0),
        }),
      )
    })
    SheetLoop::{
      name: if i == 0 {
        "outline"
      } else {
        "opening" + i.to_string()
      },
      outer: i == 0,
      edges,
    }
  })
  let checked = verify_sheet_loops(loops)
  let slots = checked.mapi((i, w) => {
    guard w.edges.length() == rows[i].length() else {
      fail("Split a closed trim into physical edges")
    }
    let ids = f.loops[i].map(u => u.edge)
    if w.edges[0] == loops[i].edges[0] {
      ids
    } else {
      ids.rev()
    }
  })
  trim_source(net, place, checked, slots)
}

///|
// Use the evaluated surface including offset refinement and placement.
// A retained recipe only supplies UV candidates. Prove the complete
// oriented wire match before using any of its edge identities.
fn Body::spline_source(
  b : Body,
  f : Face,
  s : @nurbs.Surface,
  hint : Sheet,
  place : Frame,
) -> TrimSource raise {
  let (_, added) = hint.sheet_input()
  let loops = if added.is_empty() {
    [natural_perimeter()]
  } else {
    verify_sheet_loops(added)
  }
  guard loops.length() == f.loops.length() else {
    fail("Changed support loops")
  }
  let patch = sheet_patch(s, loops, true, [])
  let slots = []
  let used = []
  for wire in patch.loops {
    let candidates = []
    for i, row in f.loops {
      if used.contains(i) || row.length() != wire.length() {
        continue
      }
      let ordered = if f.positive { row } else { row.rev() }
      let curves = ordered.map(u => {
        if f.positive {
          b.trim(u)
        } else {
          b.trim(u).reverse()
        }
      })
      for start in 0..<row.length() {
        let mut ok = true
        for j, c in wire {
          if !same_trim(c, curves[(start + j) % row.length()]) {
            ok = false
            break
          }
        }
        if ok {
          candidates.push(
            (
              i,
              Array::makei(row.length(), k => {
                ordered[(start + k) % row.length()].edge
              }),
            ),
          )
        }
      }
    }
    guard candidates is [(i, ids)] else {
      fail("Missing or ambiguous spline trim")
    }
    used.push(i)
    slots.push(ids)
  }
  trim_source(s, place, loops, slots)
}

///|
/// Recover an editable support chart from a named face of a solid.
/// Optional p-curves must reproduce the live face boundaries.
///
/// ```mbt check
/// test {
///   let b = @brep.block("plate", 4, 2, 1).body()
///   let f = b.trim_source("p", b.catalog("p").faces[0])
///   assert_eq(f.slots[0].length(), 4)
/// }
/// ```
pub fn Body::trim_source(
  b : Body,
  occurrence : String,
  key : Reference,
  hint? : Sheet,
  place~ : Frame = @solid.identity(),
) -> TrimSource raise {
  guard key.kind is Face else { fail("Choose a supporting face") }
  let index = b.binding(occurrence, key).0
  let f = b.faces[index]
  match f.surface {
    Plane(o, n) =>
      b.plane_source(
        f,
        normal_frame(o, if f.positive { n } else { n.scale(-1) }),
        place,
      )
    Spline(s) => {
      if hint is Some(sheet) &&
        (Some(b.spline_source(f, s, sheet, place)) catch { _ => None })
        is Some(source) {
        return source
      }
      guard f.loops is [ring] && ring.length() == 4 else {
        fail("The face needs its current trim curves")
      }
      let t = b.tensor_face(index, ring[0].edge)
      let edges = Array::make(4, -1)
      for i, pair in t.indices {
        edges[pair.0] = ring[i].edge
      }
      guard edges.all(k => k >= 0) else { fail("Incomplete spline perimeter") }
      trim_source(t.net, place, [natural_perimeter()], [edges])
    }
    _ => fail("Choose a planar or spline support")
  }
}
