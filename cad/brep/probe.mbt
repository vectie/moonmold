///|
/// Local, trim-aware evidence. Access describes one ray from the
/// material side to the proposed tool side. No cutter envelope is used.
#derive(ToJson)
pub struct Probe {
  point : Vec
  normal : Vec
  principal_abs_per_mm : (Double, Double)?
  thickness_mm : Double?
  opposite_face : Int32?
  draft_degrees : Double
  access : RayResult
}

///|
#derive(ToJson)
pub(all) enum RayResult {
  FacingAway
  ClearRay
  Blocked(Int32, Double)
  Unknown
}

///|
fn curvature_pair(s : Surface, p : Vec) -> (Double, Double)? raise {
  let (x, y) = match s {
    Plane(_, _) => (0.0, 0.0)
    Cylinder(_, r) => (0.0, 1.0 / r)
    Cone(f, _, slope) => {
      let q = f.inverse().point(p)
      let r = (q.x * q.x + q.y * q.y).sqrt()
      guard r > EPS else { return None }
      (0.0, 1.0 / (r * (1.0 + slope * slope).sqrt()))
    }
    Sphere(_, r) => (1.0 / r, 1.0 / r)
    Torus(f, r, t) => {
      let q = f.inverse().point(p)
      let rho = (q.x * q.x + q.y * q.y).sqrt()
      guard rho > EPS else { return None }
      (1.0 / t, (rho - r) / (rho * t))
    }
    Spline(net) => {
      let (u, v) = pullback(net, p)
      let frame = net.at(u, v)
      guard near(frame.point, p) else { return None }
      let (gaussian, mean) = frame.curvature()
      let d = (mean * mean - gaussian).max(0).sqrt()
      (mean - d, mean + d)
    }
    Extrusion(_, _) => return None
  }
  Some((x.abs().min(y.abs()), x.abs().max(y.abs())))
}

///|
pub fn Body::probe(
  b : Body,
  occurrence : String,
  key : Reference,
  pull : Vec,
) -> Probe raise {
  guard key.kind is Face && pull.length() > EPS else {
    fail("Select a face and a pull direction")
  }
  let index = b.locate(occurrence, key)
  let patch = b.patch(b.faces[index])
  let domain = patch.domain()
  guard domain.sample(key.witness.map(w => w.point)) is Some(p) else {
    fail("No interior sample on the selected face")
  }
  let n = patch.outward(p).unit()
  let into = b.forward_hit(p, n.scale(-1)) catch { _ => None }
  let facing = n.dot(pull.unit()).max(-1).min(1)
  let access : RayResult = if facing <= EPS {
    FacingAway
  } else {
    try {
      match b.forward_hit(p, pull) {
        None => ClearRay
        Some((i, d)) => Blocked(i, d)
      }
    } catch {
      _ => Unknown
    }
  }
  let curvature = curvature_pair(patch.surface, p) catch { _ => None }
  {
    point: p,
    normal: n,
    principal_abs_per_mm: curvature,
    thickness_mm: into.map(x => x.1),
    opposite_face: into.map(x => x.0),
    draft_degrees: @math.asin(facing) * 180 / @math.PI,
    access,
  }
}
