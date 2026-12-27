///|
priv struct Junction {
  small : Int32
  shared : Int32
  side : Int32
  tip : Vec
  end_point : Vec
  trace : Curve
  arc : Curve
}

///|
// Two unequal cylindrical strips at a convex right angle meet along
// a non-planar curve. Measure depth z from the common support. At
// z = s the smaller strip runs out. The larger strip continues as a
// circular trim on the side plane, up to the original third edge.
fn Body::junction(
  b : Body,
  vertex : Int32,
  small : Int32,
  large : Int32,
  selected : Map[Int32, Blend],
) -> Junction raise {
  let a = b.edges[small]
  let c = b.edges[large]
  guard a.faces.search_by(f => c.faces.contains(f)) is Some(i) else {
    fail("Missing common plane")
  }
  let shared = a.faces[i]
  let side = a.faces[1 - i]
  let x = a.away(vertex)
  let y = c.away(vertex)
  let z = b.plane_normal(shared).scale(-1)
  let s = selected[small].size
  let r = selected[large].size
  guard selected[small].inside > 0 &&
    selected[large].inside > 0 &&
    x.dot(y).abs() < EPS &&
    near(b.plane_normal(side), y.scale(-1)) &&
    c.faces.any(f => f != shared && near(b.plane_normal(f), x.scale(-1))) &&
    r - s > EPS else {
    fail("Unequal rounds need a convex square corner")
  }
  let p = b.vertices[vertex]
  let o = p.add(x.scale(r)).add(z.scale(r))
  let first = Cylinder(axis(o, x, y), r)
  let second = Cylinder(axis(p.add(y.scale(s)).add(z.scale(s)), y, x), s)
  let trace = fit_shared_curve(first, second, fn(t) {
    let angle = t * @math.PI / 2
    let depth = s * (1 - @math.cos(angle))
    p
    .add(x.scale(r - (depth * (2 * r - depth)).sqrt()))
    .add(y.scale(s * (1 - @math.sin(angle))))
    .add(z.scale(depth))
  })
  let tip = trace.at(1)
  let arc = Curve::Arc(o, x.scale(-r), z.scale(-r), @math.asin((r - s) / r)).reverse()
  { small, shared, side, tip, end_point: arc.at(1), trace, arc, }
}

///|
// Only a complete circular through hole between stock extremes may
// commute with a convex finish. Reuse each chart and its producer.
fn Body::through_tool(
  b : Body,
  cap : Int32,
  wire : Array[Use],
) -> (Body, Body) raise {
  let z = b.plane_normal(cap)
  guard b.trim(wire[0]) is Arc(o, x, _, _) else {
    fail("Interrupted edge chain")
  }
  let frame = axis(o, x.unit(), z)
  let inv = frame.inverse()
  let (lo, hi) = b.transform(inv).bounds()
  guard hi.z.abs() < EPS && lo.z < -EPS else {
    fail("Opening is not through stock")
  }
  let sides = []
  let walls = []
  for u in wire.rev() {
    let pair = b.edges[u.edge].faces
    let i = if pair[0] == cap { pair[1] } else { pair[0] }
    let wall = b.faces[i]
    guard !wall.positive &&
      wall.surface is Cylinder(f, r) &&
      (r - x.length()).abs() < EPS &&
      f.z.cross(z).length() < EPS &&
      b.trim(u) is Arc(a, _, _, _) &&
      near(a, o) &&
      wall.loops is [loop_edges] &&
      loop_edges.length() == 4 &&
      loop_edges.any(e => {
        b.trim(e) is Arc(c, _, _, _) && near(c, o.add(z.scale(lo.z)))
      }) else {
      fail("Choose a complete through bore")
    }
    sides.push(Side::{
      sources: wall.sources,
      curve: b.trim(u).reverse().placed(inv),
    })
    walls.push(i)
  }
  let filled = b.remove_island(walls[0], None)
  guard filled.faces.length() + walls.length() == b.faces.length() else {
    fail("Opening is not isolated")
  }
  let tool = extruded("through", sides, 2 - lo.z).transform({
    ..frame,
    origin: o.add(z.scale(lo.z - 1)),
  })
  (filled, tool.body())
}
