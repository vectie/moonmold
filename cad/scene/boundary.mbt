///|
// Oriented planar caps share these trimmed boundaries with their walls.
// Geometry is in the part frame. A circle is never inferred from mesh vertices.
priv struct Circle {
  x : Double
  y : Double
  r : Double
}

///|
priv enum Rim {
  Rectangle(Double, Double)
  Disk(Circle)
}

///|
priv struct Boundary {
  rim : Rim
  bores : Array[Circle]
  height : Double
  frame : @solid.Frame
}

///|
fn Circle::area(c : Circle) -> Double {
  @math.PI * c.r * c.r
}

///|
fn Boundary::volume(b : Boundary) -> Double {
  let area = match b.rim {
    Rectangle(w, d) => w * d
    Disk(c) => c.area()
  }
  (area - b.bores.fold(init=0.0, fn(a, c) { a + c.area() })) * b.height
}

///|
fn Boundary::drill(base : Boundary, tool : Boundary) -> Boundary raise {
  guard tool.rim is Disk(c) && tool.bores.is_empty() else {
    fail("expected a straight cylindrical cutter")
  }
  let relative = base.frame.inverse().then(tool.frame)
  let p = relative.origin
  guard relative.z == @solid.v(0, 0, 1) &&
    p.z <= 0 &&
    p.z + tool.height >= base.height else {
    fail("expected an axial through hole")
  }
  let gap = c.r + @solid.WELD_TOLERANCE_MM
  let inside = match base.rim {
    Rectangle(w, d) => p.x > gap && p.y > gap && w - p.x > gap && d - p.y > gap
    Disk(r) => (p.x * p.x + p.y * p.y).sqrt() + gap < r.r
  }
  guard inside &&
    base.bores.all(b => {
      let dx = p.x - b.x
      let dy = p.y - b.y
      (dx * dx + dy * dy).sqrt() > gap + b.r
    }) else {
    fail("through hole touches an edge or another hole")
  }
  { ..base, bores: [..base.bores, { x: p.x, y: p.y, r: c.r, }], }
}

///|
fn Instruction::boundary(
  op : Instruction,
  get : (Int32) -> Boundary,
) -> Boundary raise {
  fn part(rim : Rim, height : Double, frame : @solid.Frame) -> Boundary {
    { rim, bores: [], height, frame, }
  }
  match op {
    Block(x, y, h) => part(Rectangle(x, y), h, @solid.identity())
    Frustum(d, e, h, _) if d == e =>
      part(Disk({ x: 0, y: 0, r: d / 2, }), h, @solid.identity())
    Ruled([p, q, r, t], top) if top.length() == 4 => {
      let w = q.x - p.x
      let d = t.y - p.y
      let h = top[0].z - p.z
      guard size(w) &&
        size(d) &&
        size(h) &&
        bounded(p) &&
        bounded(top[2]) &&
        q == @solid.v(q.x, p.y, p.z) &&
        t == @solid.v(p.x, t.y, p.z) &&
        r == @solid.v(q.x, t.y, p.z) &&
        top == [p, q, r, t].map(v => @solid.v(v.x, v.y, top[0].z)) else {
        fail("expected an axis-aligned rectangular extrusion")
      }
      part(Rectangle(w, d), h, @solid.translation(p))
    }
    Place(f, k) => {
      let b = get(k)
      guard f.x.cross(f.y).dot(f.z) > 0 else {
        fail("expected a right-handed frame")
      }
      { ..b, frame: f.then(b.frame), }
    }
    Difference(a, b) => get(a).drill(get(b))
    _ => fail("unsupported analytic operation")
  }
}

///|
fn Program::boundaries(
  p : Program,
  roots : Array[Int32],
) -> Array[Boundary] raise {
  let values : Array[Boundary?] = Array::make(p.ops.length(), None)
  let uses = p.use_counts(roots)
  for i, op in p.ops {
    if uses[i] == 0 {
      continue
    }
    let result = op.boundary(k => values[k].unwrap()) catch {
      err => fail(p.sites[i] + ": " + err.to_string())
    }
    values[i] = Some(result)
    ignore(
      op.map_inputs(k => {
        uses[k] -= 1
        if uses[k] == 0 {
          values[k] = None
        }
        k
      }),
    )
  }
  roots.map(k => values[k].unwrap())
}
