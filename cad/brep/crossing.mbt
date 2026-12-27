///|
// A circular passage or a standalone cylinder, before intersection.
priv struct Tube {
  axis : Vec
  start : Vec
  end : Vec
  radius : Double
  names : Array[String]
}

///|
fn tube(patches : Array[Patch], inner : Bool) -> Tube raise {
  let walls = patches.filter(p => p.surface is Cylinder(_, _))
  guard walls is [a, b] &&
    a.positive != inner &&
    b.positive != inner &&
    a.surface is Cylinder(f, r) &&
    b.surface is Cylinder(g, s) &&
    near(f.z, g.z) &&
    (r - s).abs() < EPS else {
    fail("Expected one circular passage")
  }
  guard a.loops is [[Arc(p, _, _, _), _, Arc(q, _, _, _), _]] &&
    q.sub(p).dot(f.z) > EPS &&
    q.sub(p).cross(f.z).length() <= EPS else {
    fail("Expected parallel passage ends")
  }
  for w in walls {
    guard w.loops is [[Arc(o, u, v, t), _, Arc(h, x, y, a), _]] &&
      near(p, o) &&
      near(q, h) &&
      [u, v, x, y].all(d => {
        (d.length() - r).abs() < EPS && d.dot(f.z).abs() < EPS
      }) &&
      (t - @math.PI).abs() < EPS &&
      (a - @math.PI).abs() < EPS else {
      fail("Partial passage")
    }
  }
  {
    axis: f.z,
    start: p,
    end: q,
    radius: r,
    names: unique(a.sources + b.sources),
  }
}

///|
fn Tube::rim(t : Tube, o : Vec, x : Vec) -> Array[Curve] {
  [t.radius, -t.radius].map(r => {
    Arc(o, x.scale(r), t.axis.cross(x).scale(r), @math.PI)
  })
}

///|
// For intersecting axes of equal-radius cylinders the common traces
// are two ellipses. Split at their shared extrema. This leaves two
// bounded arcs per inner face, with no zero-length generator at a pole.
fn crossing(a : Body, b : Body, op : Boolean, holes : Bool) -> Part raise {
  let lhs = a.patches()
  let rhs = b.patches()
  let u = tube(lhs, holes)
  let v = tube(rhs, holes)
  let cross = u.axis.cross(v.axis)
  let sin = cross.length()
  guard sin > 1.0e-8 && (u.radius - v.radius).abs() <= EPS else {
    fail("Expected crossing cylinders of equal radius")
  }
  // Both cylinder walls inherit the same two meridians in either
  // operand order. Assign each half of each axial interval a descendant
  // name, retaining both producer paths for the split history.
  let x = if u.names.join("|").compare(v.names.join("|")) < 0 {
    cross.unit()
  } else {
    cross.unit().scale(-1)
  }
  let offset = v.start.sub(u.start)
  guard offset.dot(x).abs() <= EPS else { fail("Skew cylinders") }
  let o = u.start.add(
    u.axis.scale(offset.cross(v.axis).dot(cross) / (sin * sin)),
  )
  let cos = u.axis.dot(v.axis)
  let r = u.radius
  let patches = []
  fn wall(t : Tube, other : Tube, inside : Bool, flip : Bool) -> Unit raise {
    let first = t.rim(t.start, x)
    let last = t.rim(t.end, x)
    let support = Surface::Cylinder(axis(o, x, t.axis), r)
    fn face(low : Curve, high : Curve, interval : String, half : Int32) {
      let c = if flip { low.reverse() } else { low }
      let d = if flip { high.reverse() } else { high }
      let wire = if inside {
        [c, d.reverse()]
      } else {
        [c, Line(c.at(1), d.at(1)), d.reverse(), Line(d.at(0), c.at(0))]
      }
      patches.push(Patch::{
        surface: support,
        loops: [wire],
        positive: !flip,
        sources: t.names.map(name => {
          name +
          "#" +
          other.names.join("+") +
          "/" +
          interval +
          "/" +
          half.to_string()
        }),
      })
    }
    for i, scale in [r, -r] {
      let radial = x.scale(scale)
      let y = t.axis.cross(radial)
      let mid = cos * y.dot(other.axis) / (sin * sin)
      let lo = mid - r / sin
      let hi = mid + r / sin
      guard t.start.sub(o).dot(t.axis) < lo - EPS &&
        t.end.sub(o).dot(t.axis) > hi + EPS else {
        fail("Intersection reaches cylinder end")
      }
      let lower = Curve::Arc(o, radial, y.add(t.axis.scale(lo)), @math.PI)
      let upper = Curve::Arc(o, radial, y.add(t.axis.scale(hi)), @math.PI)
      if inside {
        face(lower, upper, "middle", i)
      } else {
        face(first[i], lower, "start", i)
        face(upper, last[i], "end", i)
      }
    }
  }
  wall(u, v, op == Common, holes)
  wall(v, u, op != Join, holes || op == Cut)
  // Recut the cap loops at the same meridian as the new wall seams.
  fn add_caps(base : Array[Patch], t : Tube, merge : Bool) -> Unit raise {
    for p in base {
      guard p.surface is Plane(o, n) else { continue }
      let loops = []
      for w in p.loops {
        if w is [Arc(center, _, _, _), Arc(_, _, _, _)] &&
          (near(center, t.start) || near(center, t.end)) {
          let ring = t.rim(center, x)
          let top = n.dot(t.axis) > 0
          loops.push(
            if top != holes {
              ring
            } else {
              ring.rev().map(c => c.reverse())
            },
          )
        } else {
          guard holes && w.all(c => c is Line(_, _)) else {
            fail("Expected a straight stock perimeter")
          }
          loops.push(w)
        }
      }
      if merge {
        if loops.length() == 1 {
          continue
        }
        let mut found = false
        for q in patches {
          if q.surface is Plane(d, z) &&
            near(n, z) &&
            d.sub(o).dot(n).abs() < EPS {
            q.loops.push(loops[1])
            found = true
            break
          }
        }
        guard found else { fail("Missing stock plane") }
      } else {
        patches.push({ ..p, loops, })
      }
    }
  }
  if op != Common {
    add_caps(lhs, u, false)
  }
  if op == Join {
    add_caps(rhs, v, holes)
  }
  { form: Boundary(stitch(patches)), }
}

///|
fn cross_drill(stock : Body, tool : Stack, r : Double) -> Part raise {
  let blank = []
  for patch in stock.patches() {
    if patch.surface is Plane(_, _) {
      blank.push(Patch::{ ..patch, loops: [patch.loops[0]], })
    } else {
      guard patch.surface is Cylinder(_, _) && !patch.positive else {
        fail("Expected a planar exterior")
      }
    }
  }
  let second = cylinder_boolean(stitch(blank), tool, r, Cut)
  crossing(stock, second.body(), Join, true)
}
