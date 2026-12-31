///|
/// Carry an exact shell through an orthogonal map. A reflection reverses
/// wire traversal and parametric surface orientation. Analytic axes remain
/// right handed. The resulting faces must pass the usual sewing checks.
pub fn Body::replica(b : Body, placement : Frame) -> Array[InputFace] raise {
  let f = placement
  let det = f.x.cross(f.y).dot(f.z)
  guard (det.abs() - 1).abs() < EPS &&
    [f.x, f.y, f.z].all(v => (v.length() - 1).abs() < EPS) &&
    f.x.dot(f.y).abs() < EPS &&
    f.y.dot(f.z).abs() < EPS &&
    f.z.dot(f.x).abs() < EPS else {
    fail("Choose an orthogonal placement")
  }
  fn right(g : Frame) -> Frame {
    { ..g, y: g.y.scale(-1), }
  }
  b
  .patches()
  .mapi((i, p) => {
    let raw = p.surface.placed(f)
    let surface = if det > 0 {
      raw
    } else {
      match raw {
        Cylinder(g, r) => Cylinder(right(g), r)
        Sphere(g, r) => Sphere(right(g), r)
        Cone(g, r, k) => Cone(right(g), r, k)
        Torus(g, r, t) => Torus(right(g), r, t)
        _ => raw
      }
    }
    let loops = p.loops.map(w => {
      let wire = w.map(c => c.placed(f))
      if det < 0 {
        wire.rev().map(c => c.reverse())
      } else {
        wire
      }
    })
    {
      entity: i + 1,
      surface,
      loops,
      positive: if det < 0 && surface is (Spline(_) | Extrusion(_, _)) {
        !p.positive
      } else {
        p.positive
      },
    }
  })
}
