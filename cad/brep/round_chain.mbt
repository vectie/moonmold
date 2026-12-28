///|
priv struct RoundProfile {
  start : Double
  end : Double
  constant : Bool
  law : @nurbs.Curve
}

///|
// Interpolate between the two end sections along the edge. Only the
// transverse part of a pole scales with radius. Its axial setback is
// independent, including at an oblique two-edge mitre.
fn RoundProfile::rail(
  row : RoundProfile,
  path : Curve,
  a : Vec,
  b : Vec,
) -> @nurbs.Curve raise {
  let dir = path.derivative(0).unit()
  let offset = a.sub(path.at(0))
  let shift = offset.sub(dir.scale(dir.dot(offset))).scale(1 / row.start)
  let poles = row.law.poles.map(q => {
    let t = q.point.x
    let dr = q.point.y - (row.start + t * (row.end - row.start))
    let point = a.add(b.sub(a).scale(t)).add(shift.scale(dr))
    { ..q, point, }
  })
  @nurbs.curve(row.law.basis, poles)
}

///|
fn RoundProfile::strip(
  profile : RoundProfile,
  a : Curve,
  b : Curve,
  path : Curve,
) -> Surface raise {
  fn controls(c : Curve) -> Array[@nurbs.Pole] raise {
    guard c is Arc(o, x, y, t) &&
      (t - @math.PI / 2).abs() < EPS &&
      x.unit().dot(y.unit()).abs() < EPS else {
      fail("Variable fillet requires square end sections")
    }
    [
      { point: o.add(x), weight: 1, },
      { point: o.add(x).add(y), weight: 0.5.sqrt(), },
      { point: o.add(y), weight: 1, },
    ]
  }
  let first = controls(a)
  let last = controls(b.reverse())
  let rows = first.mapi((i, p) => {
    profile.rail(path, p.point, last[i].point).poles.map(q => {
      ..q,
      weight: p.weight,
    })
  })
  Spline(@nurbs.surface(@nurbs.bezier(2), profile.law.basis, rows))
}

///|
fn round_stations(op : Finish) -> Array[(Double, Double)] raise {
  match op {
    VariableRound(a, b) => [(0, a), (1, b)]
    RadiusLaw(rows) => rows
    _ => fail("Select a radius profile")
  }
}

///|
// Each round lives inside this edge-local prism. The two incident
// planes and two end planes are the only permitted boundaries here.
// A remote hole or notch can therefore remain on the sharp stock.
priv struct RoundPrism {
  frame : Frame
  bounds : Limits
}

///|
fn RoundPrism::separated(a : RoundPrism, b : RoundPrism) -> Bool {
  let to_frame = a.frame.inverse()
  let points = []
  for x in [0.0, b.bounds.high.x] {
    for y in [0.0, b.bounds.high.y] {
      for z in [0.0, b.bounds.high.z] {
        points.push(to_frame.point(b.frame.point(v(x, y, z))))
      }
    }
  }
  [v(1, 0, 0), v(0, 1, 0), v(0, 0, 1)].any(d => {
    points.all(p => p.dot(d) < -EPS) ||
    points.all(p => p.dot(d) > a.bounds.high.dot(d) + EPS)
  })
}

///|
fn Body::round_prism(
  b : Body,
  k : Int32,
  row : RoundProfile,
  joined : Array[Bool],
  name : String,
) -> RoundPrism raise {
  let e = b.edges[k]
  let r = b.rail(e, row.start, true, name)
  guard r.first.dot(r.second).abs() < EPS && r.inside > 0 else {
    fail(name + " requires a convex right-angle edge")
  }
  let length = e.curve.at(1).sub(e.curve.at(0)).length()
  let frame = axis(e.curve.at(0), r.first.scale(-1), r.dir)
  let body = b.transform(frame.inverse())
  let a = if joined[0] { row.start } else { 0.0 }
  let c = if joined[1] { row.end } else { 0.0 }
  let run = length - a - c
  let mut peak = 0.0
  for pole in row.law.poles {
    let t = pole.point.x
    let radius = pole.point.y
    guard radius > EPS else {
      fail(name + " radius collapses between stations")
    }
    peak = peak.max(radius)
    // Adjacent cuts stay on their own side of the corner bisector.
    // Compare the entire Bernstein hull against each linear setback.
    guard run > EPS &&
      (!joined[0] || t == 0 || radius < a + t * run - EPS) &&
      (!joined[1] || t == 1 || radius < c + (1 - t) * run - EPS) else {
      fail(name + " radius enters the adjacent corner")
    }
  }
  let bounds : Limits = { low: v(0, 0, 0), high: v(peak, peak, length), }
  for i, f in body.faces {
    if e.faces.contains(i) {
      continue
    }
    if f.surface is Plane(o, _) {
      let n = body.plane_normal(i)
      if (near(n, v(0, 0, -1)) && o.z.abs() < EPS) ||
        (near(n, v(0, 0, 1)) && (o.z - length).abs() < EPS) {
        continue
      }
    }
    guard !body.patch(f).limits().overlaps(bounds) else {
      fail(name + " radius reaches " + f.sources.join("+"))
    }
  }
  { frame, bounds, }
}

///|
priv struct RoundJob {
  name : String
  key : Reference
  op : Finish
}

///|
fn EdgeSet::rounds(step : EdgeSet) -> Array[RoundJob] {
  step.refs.mapi((i, key) => {
    name: step.tag + "/edge/" + i.to_string(),
    key,
    op: VariableRound(step.size, step.size),
  })
}

///|
fn Part::has_profile(p : Part) -> Bool {
  match p.form {
    Applied(_, _, _, _, VariableRound(_, _) | RadiusLaw(_)) => true
    Finished(_, base, jobs) =>
      jobs.all(step => step.round) && base.has_profile()
    _ => false
  }
}

///|
// Rebuild consecutive round finishes from their common sharp body.
// Keep the original references and feature names in the edit history.
fn Part::round_chain(p : Part, additions : Array[RoundJob]) -> Body raise {
  let jobs = additions.rev()
  let mut parent = p
  while true {
    match parent.form {
      Applied(_, base, tag, key, op) if op
        is (VariableRound(_, _) | RadiusLaw(_)) => {
        jobs.push({ name: tag + "/edge/0", key, op, })
        parent = base
      }
      Finished(_, base, steps) if steps.all(step => step.round) => {
        for step in steps.rev() {
          jobs.append(step.rounds().rev())
        }
        parent = base
      }
      _ => break
    }
  }
  let stock = parent.body()
  let indices = []
  let names = []
  let sizes = []
  let ordered = jobs.rev()
  let hits = Array::makei(stock.vertices.length(), _ => [])
  for job in ordered {
    let tag = job.name
    let k = stock.locate(job.key.occurrence, job.key)
    guard !indices.contains(k) else { fail(tag + " repeats a rounded edge") }
    let ts = round_stations(job.op)
    guard ts.length() >= 2 && ts.all(q => q.1.is_finite() && q.1 > EPS) else {
      fail(tag + " requires positive radii")
    }
    let e = stock.edges[k]
    for (vertex, radius) in [(e.start, ts[0].1), (e.end, ts[ts.length() - 1].1)] {
      for (other, d) in hits[vertex] {
        guard d == radius else {
          fail(
            tag +
            " and " +
            other +
            " require equal radii at their shared corner",
          )
        }
      }
      hits[vertex].push((tag, radius))
    }
    indices.push(k)
    names.push(tag)
    sizes.push(ts[0].1)
  }
  let profiles = Map([])
  let prisms : Map[Int32, RoundPrism] = Map([])
  for i, k in indices {
    let e = stock.edges[k]
    let rows = round_stations(ordered[i].op)
    let start = rows[0].1
    let end = rows[rows.length() - 1].1
    let joined = [hits[e.start].length() > 1, hits[e.end].length() > 1]
    let constant = ordered[i].op is VariableRound(_, _) && start == end
    if constant &&
      jobs.length() == 1 &&
      (try {
        stock.convex_stock()
        true
      } catch {
        _ => false
      }) {
      guard stock
        .plane_normal(e.faces[0])
        .dot(stock.plane_normal(e.faces[1]))
        .abs() <
        EPS else {
        fail("Expected a right-angle edge")
      }
      return stock.blend_lines(indices, names[0], start, true, names~)
    }
    let law = if constant ||
      (ordered[i].op is VariableRound(_, _) && !joined[0] && !joined[1]) {
      @nurbs.curve(@nurbs.bezier(1), [
        { point: v(0, start, 0), weight: 1, },
        { point: v(1, end, 0), weight: 1, },
      ])
    } else {
      let flat = Some(v(1, 0, 0))
      let start = if joined[0] { flat } else { None }
      let end = if joined[1] { flat } else { None }
      @nurbs.spline_with_tangents(
        rows.map(q => q.0),
        rows.map(q => v(q.0, q.1, 0)),
        start?,
        end?,
      )
    }
    let row : RoundProfile = { start, end, law, constant, }
    profiles[k] = row
    let box = stock.round_prism(k, row, joined, names[i])
    for j, prev in prisms {
      let other = stock.edges[j]
      if [e.start, e.end].any(v => v == other.start || v == other.end) {
        continue
      }
      guard box.separated(prev) || prev.separated(box) else {
        fail(names[i] + " overlaps another round")
      }
    }
    prisms[k] = box
  }
  stock.blend_lines(
    indices,
    names[0],
    sizes[0],
    true,
    names~,
    sizes~,
    profiles~,
  )
}
