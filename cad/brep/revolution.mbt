///|
fn turned_surface(c : Curve) -> (Surface, Bool) raise {
  let p = c.at(0)
  let q = c.at(1)
  let z = v(0, 0, 1)
  match c {
    Line(_, _) => {
      let dz = q.y - p.y
      let dr = q.x - p.x
      if dz.abs() < EPS {
        (Plane(v(0, 0, p.y), if dr > 0 { z.scale(-1) } else { z }), true)
      } else if dr.abs() < EPS {
        (Cylinder(@solid.identity(), p.x), dz > 0)
      } else {
        let small = if dr > 0 { p } else { q }
        let f = axis(
          v(0, 0, small.y),
          v(1, 0, 0),
          if dr * dz > 0 {
            z
          } else {
            z.scale(-1)
          },
        )
        (Cone(f, small.x.max(0), (dr / dz).abs()), dz > 0)
      }
    }
    Arc(o, x, y, _) => {
      let r = x.length()
      let f = @solid.translation(v(0, 0, o.y))
      guard o.x.abs() < EPS || o.x > r + EPS else {
        fail("Unsupported spindle torus")
      }
      (
        if o.x.abs() < EPS {
          Sphere(f, r)
        } else {
          Torus(f, o.x, r)
        },
        x.cross(y).z > 0,
      )
    }
    _ => fail("Unsupported freeform revolution")
  }
}

///|
/// Revolve a closed radius/height sketch about Z. Split periodically at
/// fixed half turns, independent of display resolution.
pub fn revolve(
  id : String,
  profile : Array[(String, Curve)],
  degrees : Double,
) -> Part raise {
  guard degrees >= 0.01 && degrees <= 360 else { fail("Invalid turn") }
  let sides = profile_sides(id, profile)
  fn frame(deg : Double) -> Frame {
    let f = @solid.rz(-deg)
    return axis(f.origin, f.x, f.y.scale(-1))
  }
  let patches = []
  if degrees < 360 {
    let caps = []
    for side in sides {
      let c = side.curve
      if c.at(0).x < EPS && c.at(1).x < EPS && c is Arc(_, _, _, _) {
        for curve in c.pieces([0.5]) {
          caps.push(Side::{ ..side, curve, })
        }
      } else {
        caps.push(side)
      }
    }
    patches.append(plane_patches(caps, frame(0), false, [id + "/start"]))
    patches.append(plane_patches(caps, frame(degrees), true, [id + "/end"]))
  }
  for side in sides {
    let c = side.curve
    for t in c.extrema(v(1, 0, 0)) {
      guard c.at(t).x >= -EPS else { fail("Meridian crosses the turn axis") }
    }
    let split = c.at(0).x < EPS && c.at(1).x < EPS
    if split && c is Line(_, _) {
      continue
    }
    let (surface, positive) = turned_surface(c)
    // A horizontal meridian sweeps a single disk, annulus or sector.
    // Only its circular trims need splitting. There is no radial seam
    // and the turn axis is not a vertex on a full disk.
    if surface is Plane(_, _) {
      fn parallels(p : Vec) -> Array[Curve] {
        let rails = []
        if p.x >= EPS {
          for start in [0.0, 180.0] {
            if start >= degrees {
              break
            }
            let f = frame(start)
            rails.push(
              Curve::Arc(
                v(0, 0, p.y),
                f.x.scale(p.x),
                f.z.scale(p.x),
                (degrees - start).min(180) * @math.PI / 180,
              ),
            )
          }
        }
        rails
      }
      let p = c.at(0)
      let q = c.at(1)
      let a = parallels(p).rev().map(t => t.reverse())
      let b = parallels(q)
      let loops = if degrees == 360 {
        (if p.x > q.x { [a, b] } else { [b, a] }).filter(w => !w.is_empty())
      } else {
        [[c.placed(frame(0))] + b + [c.placed(frame(degrees)).reverse()] + a]
      }
      patches.push({ surface, positive, loops, sources: side.sources, })
      continue
    }
    let pieces = if split { c.pieces([0.5]) } else { [c] }
    for j, segment in pieces {
      let p = segment.at(0)
      let q = segment.at(1)
      for i in 0..<2 {
        let start = i.to_double() * 180
        if start >= degrees {
          break
        }
        let stop = (start + 180).min(degrees)
        let f = frame(start)
        let a = segment.placed(f)
        let b = segment.placed(frame(stop)).reverse()
        fn ring(t : Vec) -> Curve {
          Arc(
            v(0, 0, t.y),
            f.x.scale(t.x),
            f.z.scale(t.x),
            (stop - start) * @math.PI / 180,
          )
        }
        let wire = if p.x < EPS {
          [ring(q), b, a]
        } else if q.x < EPS {
          [ring(p).reverse(), a, b]
        } else {
          [ring(q), b, ring(p).reverse(), a]
        }
        let sources = side.sources.map(key => {
          key + "/turn/" + j.to_string() + "/" + i.to_string()
        })
        patches.push({ surface, positive, sources, loops: [wire], })
      }
    }
  }
  { form: Boundary(stitch(patches)), }
}

///|
// The first rail is a parallel. Carry the adjacent meridian around its
// axis to reach any interior point without passing through a UV seam.
fn spin(p : Vec, origin : Vec, z : Vec, a : Double) -> Vec {
  let d = p.sub(origin)
  let h = z.scale(d.dot(z))
  let r = d.sub(h)
  origin.add(h).add(r.scale(@math.cos(a))).add(z.cross(r).scale(@math.sin(a)))
}
