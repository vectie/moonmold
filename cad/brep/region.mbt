///|
fn rings(sides : Array[Side]) -> Array[Array[Side]] raise {
  let remaining = sides.copy()
  let result = []
  while remaining.pop() is Some(seed) {
    let wire = [seed]
    let start = seed.curve.at(0)
    let mut p = seed.curve.at(1)
    while !near(start, p) {
      let mut next = -1
      for i, s in remaining {
        if near(p, s.curve.at(0)) {
          guard next < 0 else { fail("Ambiguous touching trims") }
          next = i
        }
      }
      guard next >= 0 else { fail("Open profile at " + Json(p).stringify()) }
      let edge = remaining[next]
      ignore(remaining.remove(next))
      wire.push(edge)
      p = edge.curve.at(1)
    }
    result.push(wire)
  }
  result
}

///|
fn winding(wire : Array[Side]) -> Double {
  let base = wire[0].curve.at(0)
  let mut sum = 0.0
  for s in wire {
    for node in gl8 {
      let c = s.curve
      sum += node.1 * c.at(node.0).sub(base).cross(c.derivative(node.0)).z
    }
  }
  sum / 2
}

///|
// Assign every inner loop to the smallest enclosing outer loop.
fn regions(sides : Array[Side]) -> Array[Array[Array[Side]]] raise {
  let islands = []
  let holes = []
  let areas = []
  for w in rings(sides) {
    let a = winding(w)
    guard a.abs() > 1.0e-14 else { fail("Collapsed profile") }
    if a > 0 {
      islands.push([w])
      areas.push(a)
    } else {
      holes.push(w)
    }
  }
  for w in holes {
    let probe = w[0].curve.at(0.5)
    let mut best = -1
    for i, island in islands {
      if (best < 0 || areas[i] < areas[best]) && inside(island[0], probe) {
        best = i
      }
    }
    guard best >= 0 else { fail("Inner loop without an outer boundary") }
    islands[best].push(w)
  }
  islands
}

///|
fn plane_patches(
  sides : Array[Side],
  f : Frame,
  top : Bool,
  owners : Array[String],
) -> Array[Patch] raise {
  regions(sides).map(region => {
    let loops = region.map(w => {
      let oriented = if top { w } else { w.rev().map(e => e.reverse()) }
      oriented.map(s => s.curve.placed(f))
    })
    let n = if top { f.z } else { f.z.scale(-1) }
    { surface: Plane(f.origin, n), loops, sources: owners, positive: true, }
  })
}

///|
fn axis(o : Vec, x : Vec, z : Vec) -> Frame {
  { origin: o, x, y: z.cross(x), z, }
}

///|
fn vertical(side : Side, lo : Double, hi : Double) -> Patch {
  let low = side.curve.placed(@solid.translation(v(0, 0, lo)))
  let high = side.curve.placed(@solid.translation(v(0, 0, hi)))
  let z = v(0, 0, 1)
  let (surface, positive) = match low {
    Line(a, b) => (Surface::Plane(a, b.sub(a).cross(z).unit()), true)
    Arc(o, x, y, _) =>
      (Cylinder(axis(o, x.unit(), z), x.length()), x.cross(y).z > 0)
    Bezier(_, _, _, _) | Trace(_) | Rational(_, _, _) =>
      (Extrusion(low, z), true)
  }
  {
    sources: side.sources,
    surface,
    positive,
    loops: [
      [
        low,
        Line(low.at(1), high.at(1)),
        high.reverse(),
        Line(high.at(0), low.at(0)),
      ],
    ],
  }
}

///|
// A horizontal event carries the source faces at that height, and the
// material cross-section immediately above it. Empty intervals are legal.
priv struct Cap {
  sides : Array[Side]
  top : Bool
  sources : Array[String]
}

///|
priv struct Level {
  height : Double
  caps : Array[Cap]
  above : Array[Side]
}

///|
priv struct Stack {
  frame : Frame
  levels : Array[Level]
}

///|
pub struct Part {
  priv form : Form
}

///|
priv enum Form {
  Layers(Stack)
  Boundary(Body)
  Finished(Body, Part, Array[EdgeSet])
  Applied(Body, Part, String, Reference, Finish)
}

///|
pub fn Part::body(self : Part) -> Body raise {
  let stack = match self.form {
    Layers(s) => s
    Boundary(b) | Finished(b, _, _) | Applied(b, _, _, _, _) => return b
  }
  let patches = []
  // Carry entire unchanged loops across unrelated depth events. A blind
  // pocket changes the inside of a case without splitting its outer walls.
  // Only extend a complete ring so all generator endpoints stay paired.
  let mut active : Array[(Double, Array[Side])] = []
  for i, event in stack.levels {
    let at = @solid.translation(v(0, 0, event.height))
    let above = event.above
    for cap in event.caps {
      patches.append(plane_patches(cap.sides, at, cap.top, cap.sources))
    }
    if stack.levels.length() == 2 {
      for side in above {
        patches.push(vertical(side, event.height, stack.levels[i + 1].height))
      }
      continue
    }
    let next = rings(above).map(w => {
      for j, entry in active {
        let (start, old) = entry
        if old.length() == w.length() &&
          old.all(s => {
            w.any(t => s.sources == t.sources && s.curve.same(t.curve))
          }) {
          ignore(active.remove(j))
          return (start, old)
        }
      }
      (event.height, w)
    })
    for (start, wire) in active {
      for side in wire {
        patches.push(vertical(side, start, event.height))
      }
    }
    active = next
  }
  let body = stitch(patches)
  if stack.frame == @solid.identity() {
    body
  } else {
    body.transform(stack.frame)
  }
}

///|
pub fn Part::transform(self : Part, f : Frame) -> Part raise {
  match self.form {
    Layers(a) => { form: Layers({ ..a, frame: f.then(a.frame), }), }
    Boundary(b) => { form: Boundary(b.transform(f)), }
    Finished(b, base, edits) =>
      { form: Finished(b.transform(f), base.transform(f), edits), }
    Applied(b, base, id, key, op) =>
      { form: Applied(b.transform(f), base.transform(f), id, key, op), }
  }
}

///|
fn Stack::reframe(self : Stack, f : Frame) -> Stack raise {
  let delta = f.inverse().then(self.frame)
  guard delta.z.x.abs() < 1.0e-11 && delta.z.y.abs() < 1.0e-11 else {
    fail("Nonparallel profiles")
  }
  let reverse = delta.z.z < 0
  let flat = { ..delta, origin: v(delta.origin.x, delta.origin.y, 0), }
  let levels = self.levels.mapi((i, event) => {
    let sides = if reverse {
      if i == 0 {
        []
      } else {
        self.levels[i - 1].above.map(e => e.reverse())
      }
    } else {
      event.above
    }
    let above = sides.map(s => { ..s, curve: s.curve.placed(flat), })
    let caps = event.caps.map(c => {
      let sides = c.sides.map(s => {
        let transformed = { ..s, curve: s.curve.placed(flat), }
        if reverse {
          transformed.reverse()
        } else {
          transformed
        }
      })
      { ..c, sides, top: c.top != reverse, }
    })
    { caps, above, height: delta.origin.z + event.height * delta.z.z, }
  })
  { frame: f, levels: if reverse { levels.rev() } else { levels }, }
}

///|
fn Stack::at(self : Stack, h : Double) -> Array[Side] {
  let mut profile = []
  for level in self.levels {
    if level.height > h + EPS {
      break
    }
    profile = level.above
  }
  profile
}

///|
// Split each trace at the complete event set before clipping. Consecutive
// levels then agree on trim vertices, even at the bottom of a blind cut.
fn Stack::combine(a : Stack, other : Stack, op : Boolean) -> Stack raise {
  let b = other.reframe(a.frame)
  let events = a.levels + b.levels
  events.sort_by((x, y) => x.height.compare(y.height))
  let points = []
  for x in a.levels {
    for s in x.above {
      for y in b.levels {
        for t in y.above {
          crossings(s.curve, t.curve, p => points.push(p))
        }
      }
    }
  }
  let levels : Array[Level] = []
  let mut i = 0
  while i < events.length() {
    let h = events[i].height
    let owners = []
    while i < events.length() && events[i].height <= h + EPS {
      owners.append(events[i].caps)
      i += 1
    }
    let left = split_at(a.at(h), points)
    let right = split_at(b.at(h), points)
    let above = overlay(left, right, op)
    let below = if levels.is_empty() {
      []
    } else {
      levels[levels.length() - 1].above
    }
    if above.length() == below.length() &&
      above.all(s => {
        below.any(t => s.sources == t.sources && s.curve.same(t.curve))
      }) {
      continue
    }
    let caps = []
    for top in [true, false] {
      let delta = if top {
        overlay(below, above, Cut)
      } else {
        overlay(above, below, Cut)
      }
      for island in regions(delta) {
        let sides = []
        for wire in island {
          sides.append(wire)
        }
        let sources = []
        for owner in owners {
          if overlaps(sides, owner.sides) {
            sources.append(owner.sources)
          }
        }
        guard !sources.is_empty() else { fail("Missing cap provenance") }
        caps.push(Cap::{ sides, top, sources: unique(sources), })
      }
    }
    levels.push({ height: h, caps, above, })
  }
  { frame: a.frame, levels, }
}

///|
pub fn Part::combine(a : Part, b : Part, op : Boolean) -> Part raise {
  fn graph(p : Part) -> Bool {
    p.form
    is (Boundary(body) | Applied(body, _, _, _, _) | Finished(body, _, _)) &&
    body.faces.any(f => f.surface is Spline(_))
  }
  if graph(a) || graph(b) {
    return graph_boolean(a.body(), b.body(), op)
  }
  match (a.form, b.form) {
    (Layers(x), Layers(y)) if x.frame.z.cross(y.frame.z).length() < 1.0e-11 =>
      { form: Layers(x.combine(y, op)), }
    (_, Layers(y)) if a.body().slices(y.frame) is Some(stack) =>
      { form: Layers(stack.combine(y, op)), }
    (Layers(x), Layers(y)) if x.cylinder() is Some(r) &&
      y.cylinder() is Some(s) &&
      (r - s).abs() <= EPS &&
      x.frame.origin
      .sub(y.frame.origin)
      .dot(x.frame.z.cross(y.frame.z).unit())
      .abs() <=
      EPS => crossing(a.body(), b.body(), op, false)
    (_, Layers(y)) if y.cylinder() is Some(r) => {
      let stock = a.body()
      if stock.faces.all(f => f.surface is Plane(_, _)) {
        try {
          return cylinder_boolean(stock, y, r, op)
        } catch {
          _ => ()
        }
      } else if op == Cut &&
        stock.faces.filter(f => f.surface is Cylinder(_, _)) is [wall, _] &&
        !wall.positive &&
        wall.surface is Cylinder(f, s) &&
        (r - s).abs() <= EPS &&
        f.z.cross(y.frame.z).length() > EPS &&
        f.origin.sub(y.frame.origin).dot(f.z.cross(y.frame.z).unit()).abs() <=
        EPS {
        try {
          return cross_drill(stock, y, r)
        } catch {
          _ => ()
        }
      }
      spatial_boolean(stock, b.body(), op)
    }
    (Layers(x), _) if op != Cut && x.cylinder() is Some(_) => b.combine(a, op)
    _ => {
      let left = a.body()
      let right = b.body()
      if left.edges.all(e => e.curve is Line(_, _)) &&
        right.edges.all(e => e.curve is Line(_, _)) {
        planar_boolean(left, right, op)
      } else {
        spatial_boolean(left, right, op)
      }
    }
  }
}

///|
pub fn Part::split(a : Part, tool : Part) -> (Part, Part) raise {
  (a.combine(tool, Cut), a.combine(tool, Common))
}

///|
// A support plane can host unrelated islands. Attribute a surviving cap
// only to faces whose material side overlaps the actual output region.
fn overlaps(a : Array[Side], b : Array[Side]) -> Bool {
  fn boundary_in(left : Array[Side], right : Array[Side]) -> Bool {
    for side in left {
      let p = side.curve.at(0.5)
      let mut shared = false
      for t in right {
        if t.curve.parameter(p) is Some(u) {
          shared = true
          if t.curve.derivative(u).dot(side.curve.derivative(0.5)) > 0 {
            return true
          }
        }
      }
      if !shared && inside(right, p) {
        return true
      }
    }
    false
  }
  boundary_in(a, b) || boundary_in(b, a)
}
