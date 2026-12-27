///|
/// Roles describe how the support frame is constructed. Retain the role
/// with a reference to detect a producer that changed geometric type.
#derive(Eq, Hash, FromJson, ToJson)
pub(all) enum Role {
  Planar
  Cylindrical
  Conical
  Spherical
  Toroidal
  Swept
  Tangent
  ArcAxis
  Point
}

///|
pub struct Datum {
  role : Role
  frame : Frame
  area_mm2 : Double?
  length_mm : Double?
  radius_mm : Double?
}

///|
fn normal_frame(origin : Vec, n : Vec) -> Frame raise {
  guard n.length() > EPS else { fail("Undefined datum direction") }
  let z = n.unit()
  let u = if z.x.abs() > 0.99 { v(0, 1, 0) } else { v(1, 0, 0) }
  let y = z.cross(u).unit()
  { origin, x: y.cross(z), y, z, }
}

///|
fn Body::mid_extent(b : Body, face : Face, d : Vec) -> Double {
  let mut lo = 1.0e40
  let mut hi = -1.0e40
  for wire in face.loops {
    for u in wire {
      let curve = b.edges[u.edge].curve
      for t in curve.extrema(d) {
        let p = curve.at(t).dot(d)
        lo = lo.min(p)
        hi = hi.max(p)
      }
    }
  }
  (lo + hi) / 2
}

///|
fn Curve::arc_length(c : Curve) -> Double {
  let n = c.intervals()
  let mut length = 0.0
  for i in 0..<n {
    for (t, w) in gl8 {
      length += w * c.derivative((i.to_double() + t) / n.to_double()).length()
    }
  }
  length / n.to_double()
}

///|
/// Resolve in part coordinates. Use trim extrema for a plane, a generating
/// axis for a surface of revolution and a local origin for a vertex.
/// A planar centre may lie in a hole. It defines a plane, not material.
///
/// ```mbt check
/// test {
///   let body = @brep.block("stock", 10, 20, 5).body()
///   let face = body.catalog("left").faces[0]
///   assert_true(body.datum("left", face).area_mm2.unwrap() > 0)
/// }
/// ```
pub fn Body::datum(
  b : Body,
  occurrence : String,
  key : Reference,
) -> Datum raise {
  let i = b.locate(occurrence, key)
  b.datum_at(key.kind, i, source=key)
}

///|
fn Body::datum_at(
  b : Body,
  kind : Kind,
  i : Int32,
  source? : Reference,
  pick? : Vec,
) -> Datum raise {
  match kind {
    Vertex =>
      {
        role: Point,
        frame: { ..@solid.identity(), origin: b.vertices[i], },
        length_mm: None,
        area_mm2: None,
        radius_mm: None,
      }
    Edge => {
      let edge = b.edges[i]
      // Orient tangent by use on the lexically first producer, never by
      // allocation order of the two half-edges.
      // A subdivision suffix can change the ordering of two strings.
      // Recover the original ordering when orienting a descendant.
      fn label(j : Int32) {
        let row = b.faces[j].sources
        if source is Some(key) && key.witness is Some(_) {
          for names in key.owners {
            if names.any(k => {
                row.any(s => {
                  k == s || s.has_prefix(k + "#") || k.has_prefix(s + "#")
                })
              }) {
              return names.join("|")
            }
          }
        }
        row.join("|")
      }
      let face = if label(edge.faces[0]) < label(edge.faces[1]) {
        edge.faces[0]
      } else {
        edge.faces[1]
      }
      let forward = b.faces[face].loops.any(w => {
        w.any(u => u.edge == i && u.forward)
      })
      let sign = if forward { 1.0 } else { -1.0 }
      let c = edge.curve
      let (role, frame, radius) : (Role, Frame, Double?) = match c {
        Arc(o, x, y, _) => {
          let r = if (x.length() - y.length()).abs() < EPS &&
            x.unit().dot(y.unit()).abs() < EPS {
            Some(x.length())
          } else {
            None
          }
          (ArcAxis, normal_frame(o, x.unit().cross(y.unit()).scale(sign)), r)
        }
        Trace(_) if pick is Some(p) => {
          // A trim edit can move the trace midpoint while keeping the
          // picked point. Use the support tangent there, oriented by
          // the producer, independent of the fitted cubic spans.
          guard c.parameter(p) is Some(t) else { fail("Pick outside trim") }
          let dir = c.derivative(t).scale(sign)
          let a = b.patch(b.faces[edge.faces[0]]).outward(p)
          let n = a.cross(b.patch(b.faces[edge.faces[1]]).outward(p))
          let axis = if n.length() <= EPS {
            dir
          } else if n.dot(dir) < 0 {
            n.scale(-1)
          } else {
            n
          }
          (Tangent, normal_frame(p, axis), None)
        }
        _ =>
          (
            Tangent,
            normal_frame(c.at(0.5), c.derivative(0.5).scale(sign)),
            None,
          )
      }
      {
        role,
        frame,
        radius_mm: radius,
        length_mm: Some(c.arc_length()),
        area_mm2: None,
      }
    }
    Face => {
      let face = b.faces[i]
      fn axial(f : Frame) -> Frame {
        let h = b.mid_extent(face, f.z) - f.origin.dot(f.z)
        { ..f, origin: f.origin.add(f.z.scale(h)), }
      }
      let (role, frame, radius) : (Role, Frame, Double?) = match face.surface {
        Plane(p, n) => {
          let f = normal_frame(p, if face.positive { n } else { n.scale(-1) })
          let o = f.x
            .scale(b.mid_extent(face, f.x))
            .add(f.y.scale(b.mid_extent(face, f.y)))
            .add(f.z.scale(p.dot(f.z)))
          (Planar, { ..f, origin: o, }, None)
        }
        Cylinder(f, r) => (Cylindrical, axial(f), Some(r))
        Spline(net) => {
          let j = net.at(0.5, 0.5)
          let n = j.normal()
          (
            Swept,
            axis(
              j.point,
              j.du.unit(),
              if face.positive {
                n
              } else {
                n.scale(-1)
              },
            ),
            None,
          )
        }
        Cone(f, _, _) => (Conical, axial(f), None)
        Sphere(f, r) => (Spherical, f, Some(r))
        Torus(f, _, r) => (Toroidal, f, Some(r))
        Extrusion(c, z) => {
          let p = c.at(0.5)
          let q = p.add(z.scale(b.mid_extent(face, z) - p.dot(z)))
          (Swept, normal_frame(q, b.patch(face).outward(q)), None)
        }
      }
      {
        role,
        frame,
        radius_mm: radius,
        length_mm: None,
        area_mm2: Some(b.integrate([i], frame.origin).0),
      }
    }
  }
}

///|
/// Suggest a unique face for a local display triangle. Float32 coordinates
/// are hints only. Require the three samples on one surface and the lifted
/// centre inside its trims, then require explicit confirmation in the UI.
pub fn Body::face_hint(b : Body, samples : Array[Vec]) -> Int32? {
  guard samples is [a, c, d] else { return None }
  let mid = a.add(c).add(d).scale(1.0 / 3)
  let mut hit = None
  for i, face in b.faces {
    let domain = b.patch(face).domain()
    if samples.all(p => {
        domain.point(domain.uv(p)).sub(p).length() <=
        1.0e-5 + p.length() * 2.0e-7
      }) &&
      domain.contains(domain.point(domain.uv(mid))) &&
      !domain.border(domain.point(domain.uv(mid))) {
      if hit is Some(_) {
        return None
      }
      hit = Some(i)
    }
  }
  hit
}
