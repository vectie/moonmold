///|
// A periodic split in the wall is not a material boundary. At an
// actual edge or corner the two local sides alone are insufficient.
fn Arrangement::smooth_at(a : Arrangement, i : Int32, p : Vec) -> Bool {
  let face = a.body.faces[i]
  for wire in face.loops {
    for side in wire {
      let edge = a.body.edges[side.edge]
      if edge.curve.parameter(p) is Some(t) {
        return t > 1.0e-8 &&
          t < 1 - 1.0e-8 &&
          edge.faces.length() == 2 &&
          edge.faces.all(j => {
            let other = a.body.faces[j]
            other.positive == face.positive &&
            (match (other.surface, face.surface) {
              (Cylinder(f, r), Cylinder(g, s)) =>
                r == s && f.origin == g.origin && f.z == g.z
              (Sphere(f, r), Sphere(g, s)) => r == s && f.origin == g.origin
              (Cone(f, r, k), Cone(g, s, l)) =>
                r == s && k == l && f.origin == g.origin && f.z == g.z
              _ => other.surface == face.surface
            })
          })
      }
    }
  }
  a.domains[i].contains(p)
}

///|
// Look for stationary zeros in a single Bernstein span. At a double
// zero the positive homogeneous denominator does not change the signs
// of the principal terms. The candidate must also lie on the two
// original trimmed faces, with parallel normals.
fn span_saddles(
  s : @nurbs.Surface,
  wall : Surface,
) -> Array[(Vec, Array[Vec], Int32)] raise {
  let field = SectionField::new(s, wall)
  guard field.numerator() is Some(h) else { return [] }
  let result : Array[(Vec, Array[Vec], Int32)] = []
  fn visit(
    net : @nurbs.Surface,
    x : Double,
    y : Double,
    w : Double,
    depth : Int32,
  ) -> Unit raise {
    let box = spline_limits(net)
    guard box.low.z <= 1.0e-13 &&
      box.high.z >= -1.0e-13 &&
      second_bounds(net) is Some(_) &&
      second_bounds(net.transpose()) is Some(_) else {
      return
    }
    if saddle_cell(net) {
      if stationary_uv(net) is Some(q) {
        let p = v(x + w * q.x, y + w * q.y, 0)
        let (gap, gradient) = field.value(p)
        let f = s.at(p.x, p.y)
        if gap.abs() <= 1.0e-14 &&
          gradient.length() < 1.0e-10 &&
          f.normal().cross(wall.normal(f.point)).length() < 1.0e-10 &&
          !result.any(r => near(r.0, f.point)) {
          let rays = saddle_rays(net.at(q.x, q.y)).map(d => {
            f.du.scale(d.x).add(f.dv.scale(d.y)).unit()
          })
          let count = [p.x, p.y].fold(init=1, fn(n, k) {
            if k < 1.0e-10 || k > 1 - 1.0e-10 {
              2 * n
            } else {
              n
            }
          })
          result.push((f.point, rays, count))
        }
        return
      }
    }
    guard depth < 6 else { return }
    let (a, b) = net.split(0.5)
    let d = w / 2
    for i, col in [a, b] {
      let (l, r) = col.transpose().split(0.5)
      for j, child in [l, r] {
        visit(
          child.transpose(),
          x + i.to_double() * d,
          y + j.to_double() * d,
          d,
          depth + 1,
        )
      }
    }
  }
  visit(h, 0, 0, 1, 0)
  result
}

///|
// Two tangent boundaries with opposite retained normals and an
// indefinite gap leave two disconnected sectors in the vertex link.
// For a contact on a knot require the same tangent cone from every
// adjacent span. Do not classify a crease using only one side.
fn Arrangement::pinch(
  sheet : Arrangement,
  i : Int32,
  tool : Arrangement,
  j : Int32,
  op : Boolean,
) -> Vec? raise {
  let a = sheet.domains[i].patch
  let b = tool.domains[j].patch
  guard a.surface is Spline(s) &&
    b.surface is (Plane(_, _) | Cylinder(_, _) | Sphere(_, _) | Cone(_, _, _)) else {
    return None
  }
  let hits = []
  for span in grid_spans(s) {
    if spline_limits(span).overlaps(tool.boxes[j]) {
      hits.append(span_saddles(span, b.surface))
    }
  }
  for (p, rays, count) in hits {
    guard sheet.smooth_at(i, p) &&
      tool.smooth_at(j, p) &&
      (a.outward(p).dot(b.outward(p)) > 0) == (op == Cut) else {
      continue
    }
    let matches = hits.filter(h => {
      h.2 == count &&
      h.0.sub(p).length() < 1.0e-10 &&
      rays.all(r => h.1.any(t => r.sub(t).length() < 1.0e-7))
    })
    if matches.length() == count {
      return Some(p)
    }
  }
  None
}
