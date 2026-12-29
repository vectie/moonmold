///|
// Each fitted interval is a tensor span with positive weights. The
// convex hull of its control rows on all walls also contains the enclosed
// sections. A separating axis therefore clears the entire pair.
priv struct SweepSpan {
  bounds : Limits
  points : Array[Vec]
  start : Frame
  end : Frame
}

///|
fn SweepSpan::apart(a : SweepSpan, b : SweepSpan) -> Bool {
  if !a.bounds.overlaps(b.bounds) {
    return true
  }
  let delta = b.start.origin.sub(a.end.origin)
  let u = a.end.z
  let w = b.start.z
  hulls_apart(a.points, b.points, [
    u,
    w,
    delta,
    u.cross(w),
    u.cross(w).scale(-1),
  ])
}

///|
fn hulls_apart(
  left : Array[Vec],
  right : Array[Vec],
  axes : Array[Vec],
) -> Bool {
  fn support(points : Array[Vec], axis : Vec) -> Vec {
    let mut p = points[0]
    let mut high = p.dot(axis)
    for q in points {
      let d = q.dot(axis)
      if d > high {
        high = d
        p = q
      }
    }
    p
  }
  fn gap(d : Vec) -> Vec {
    support(right, d.scale(-1)).sub(support(left, d))
  }
  for d in axes {
    if d.length() > EPS && gap(d).dot(d) > EPS * d.length() {
      return true
    }
  }
  // Refine the separating direction toward the closest point in B-A.
  // Only a strict projection gap is evidence of clearance.
  let mut d = right[0].sub(left[0])
  for _ in 0..<32 {
    let s = gap(d)
    if s.dot(d) > EPS * d.length() {
      return true
    }
    let step = s.sub(d)
    if step.length() <= EPS {
      break
    }
    let t = (-step.dot(d) / step.dot(step)).clamp(min=0, max=1)
    d = d.add(step.scale(t))
    if d.length() <= EPS {
      break
    }
  }
  false
}

///|
fn check_sweep_spans(
  sheets : Array[@nurbs.Surface],
  frames : Array[Frame],
) -> Unit raise {
  let previous : Array[SweepSpan] = []
  // A rational quarter circle has a corner of its square as a pole.
  // Tighten only inconclusive spans, preserving the exact section.
  fn tighter(span : SweepSpan, index : Int32) -> SweepSpan raise {
    let points = []
    for s in sheets {
      for j in 0..<=s.u.degree {
        let c = @nurbs.curve(s.v, s.net[s.u.degree * index + j])
        for k in 0..<4 {
          for (_, _, row) in c.spans(k.to_double() / 4, (k + 1).to_double() / 4) {
            for pole in row {
              points.push(pole.point)
            }
          }
        }
      }
    }
    { ..span, points, }
  }
  for i in 1..<frames.length() {
    let start = frames[i - 1]
    let end = frames[i]
    let points = []
    let mut low = sheets[0].net[sheets[0].u.degree * (i - 1)][0].point
    let mut high = low
    for s in sheets {
      for j in 0..<=s.u.degree {
        for pole in s.net[s.u.degree * (i - 1) + j] {
          let p = pole.point
          // Adjacent hulls can meet only in their common station plane.
          let a = p.sub(start.origin).dot(start.z)
          let b = p.sub(end.origin).dot(end.z)
          guard (if j == 0 { a.abs() <= EPS } else { a > EPS }) &&
            (if j == s.u.degree { b.abs() <= EPS } else { b < -EPS }) else {
            fail(
              "Sweep clearance unresolved at station " +
              i.to_string() +
              ". Reduce the profile or increase the bend radius",
            )
          }
          low = v(low.x.min(p.x), low.y.min(p.y), low.z.min(p.z))
          high = v(high.x.max(p.x), high.y.max(p.y), high.z.max(p.z))
          points.push(p)
        }
      }
    }
    let span : SweepSpan = { bounds: { low, high, }, points, start, end, }
    for j in 0..<(i - 2) {
      guard previous[j].apart(span) ||
        tighter(previous[j], j).apart(tighter(span, i - 1)) else {
        fail(
          "Sweep clearance unresolved between spans " +
          (j + 1).to_string() +
          " and " +
          i.to_string() +
          ". Separate the path or reduce the profile",
        )
      }
    }
    previous.push(span)
  }
}
