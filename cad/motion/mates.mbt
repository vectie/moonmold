///|
#derive(Eq, FromJson, ToJson)
pub(all) enum Joint {
  Fixed
  Pivot
  Slider
  Planar
  Ball
}

///|
#derive(Eq, FromJson, ToJson)
pub(all) enum Input {
  Drive(Double)
  Floating(Double)
  Ratio(Int32, Int32, Double, Double)
  Cam(Int32, Int32, Double, Double)
}

///|
#derive(Eq, FromJson, ToJson)
pub(all) struct Channel {
  low : Double
  high : Double
  input : Input
}

///|
#derive(FromJson, ToJson)
pub(all) struct Link {
  base : String
  moving : String
  axis : @solid.Frame
  plug : @solid.Frame
  joint : Joint
  channels : Array[Channel]
  opposed : Bool
  gap : Double
}

///|
#derive(ToJson)
pub struct Rig {
  poses : Map[String, @solid.Frame]
  positions : Array[Array[Double]]
  mobility : Int32
  remaining : Int32
  residual : Double
}

///|
pub fn Joint::arity(k : Joint) -> Int32 {
  match k {
    Fixed => 0
    Pivot | Slider => 1
    Planar | Ball => 3
  }
}

///|
fn rotation(k : Int32, angle : Double) -> @solid.Frame {
  let a = angle * @math.PI / 180
  let c = @math.cos(a)
  let s = @math.sin(a)
  let f = @solid.identity()
  match k {
    0 => { ..f, y: v(0, c, s), z: v(0, -s, c), }
    1 => { ..f, x: v(c, 0, -s), z: v(s, 0, c), }
    _ => { ..f, x: v(c, s, 0), y: v(-s, c, 0), }
  }
}

///|
fn Link::placement(link : Link, q : Array[Double]) -> @solid.Frame {
  let offset = @solid.translation(v(0, 0, link.gap))
  let local_pose = match link.joint {
    Fixed => @solid.identity()
    Pivot => rotation(2, q[0])
    Slider => @solid.translation(v(0, 0, q[0]))
    Planar => @solid.translation(v(q[0], q[1], 0)).then(rotation(2, q[2]))
    Ball => rotation(2, q[2]).then(rotation(1, q[1])).then(rotation(0, q[0]))
  }
  let facing = if link.opposed { rotation(0, 180) } else { @solid.identity() }
  link.axis.then(offset).then(local_pose).then(facing).then(link.plug.inverse())
}

///|
priv struct Closure {
  positions : Array[Array[Double]]
  poses : Map[String, @solid.Frame]
  errors : Array[Double]
}

///|
// A spanning forest propagates poses exactly. Only non-tree edges
// contribute closure residuals. Each component grounds its first base.
fn close_links(links : Array[Link], values : Array[Double]) -> Closure {
  let mut cursor = 0
  let positions : Array[Array[Double]] = []
  for link in links {
    positions.push(
      link.channels.map(c => {
        match c.input {
          Ratio(i, j, k, b) => positions[i][j] * k + b
          Cam(i, j, lift, base) =>
            base +
            0.5 * lift * (1 - @math.cos(positions[i][j] * @math.PI / 180))
          _ => {
            let n = values[cursor]
            cursor += 1
            n
          }
        }
      }),
    )
  }
  let poses : Map[String, @solid.Frame] = Map([])
  let errors = []
  let done = Array::make(links.length(), false)
  let mut count = 0
  while count < links.length() {
    let mut progress = false
    let mut seed = None
    for i, l in links {
      if done[i] {
        continue
      }
      let a = poses.get(l.base)
      let b = poses.get(l.moving)
      if a is None && b is None {
        if seed is None {
          seed = Some(l.base)
        }
        continue
      }
      let relative = l.placement(positions[i])
      match (a, b) {
        (Some(f), None) => poses[l.moving] = f.then(relative)
        (None, Some(g)) => poses[l.base] = g.then(relative.inverse())
        (Some(f), Some(g)) => {
          let h = f.then(relative)
          for
            vec in [
              h.origin.sub(g.origin),
              h.x.sub(g.x),
              h.y.sub(g.y),
              h.z.sub(g.z),
            ] {
            errors.append([vec.x, vec.y, vec.z])
          }
        }
        _ => ()
      }
      done[i] = true
      count += 1
      progress = true
    }
    if !progress && seed is Some(key) {
      poses[key] = @solid.identity()
    }
  }
  { positions, poses, errors, }
}

///|
fn jacobian(
  links : Array[Link],
  x : Array[Double],
  indices : Array[Int32],
  residual : Array[Double],
) -> (Array[Double], Int32) {
  let rows = Array::makei(residual.length(), _ => {
    Array::make(indices.length(), 0.0)
  })
  for j, k in indices {
    let saved = x[k]
    let h = 1.0e-5
    x[k] = saved + h
    let a = close_links(links, x).errors
    x[k] = saved - h
    let b = close_links(links, x).errors
    x[k] = saved
    for i, row in rows {
      row[j] = (a[i] - b[i]) / (2 * h)
    }
  }
  let (delta, _, free) = @sketch.project_rows(rows, residual, indices.length())
  (delta, free)
}

///|
fn norm_max(errors : Array[Double]) -> Double {
  errors.fold(init=0.0, (n, e) => n.max(e.abs()))
}

///|
fn orthonormal(f : @solid.Frame) -> Bool {
  (f.x.length() - 1).abs() < 1.0e-7 &&
  (f.y.length() - 1).abs() < 1.0e-7 &&
  f.x.dot(f.y).abs() < 1.0e-7 &&
  f.x.cross(f.y).sub(f.z).length() < 1.0e-7 &&
  f.origin.length().is_finite()
}

///|
/// Angles use degrees and distances millimetres. Mobility includes
/// prescribed drivers, remaining counts free coordinates after driving.
/// Both are local ranks at the returned configuration.
pub fn solve(links : Array[Link]) -> Rig raise {
  let inputs = []
  let movable = []
  let free = []
  let limits = []
  for i, l in links {
    guard l.base != l.moving &&
      !l.base.is_empty() &&
      !l.moving.is_empty() &&
      l.channels.length() == l.joint.arity() &&
      l.gap.is_finite() &&
      orthonormal(l.axis) &&
      orthonormal(l.plug) else {
      fail("Invalid joint " + (i + 1).to_string())
    }
    for c in l.channels {
      guard c.low.is_finite() && c.high.is_finite() && c.low <= c.high else {
        fail("Reversed joint limits")
      }
      match c.input {
        Ratio(j, k, m, b) | Cam(j, k, m, b) => {
          guard j >= 0 &&
            j < i &&
            links[j].channels.get(k) is Some(_) &&
            m.is_finite() &&
            b.is_finite() else {
            fail("Coupling must reference an earlier input")
          }
        }
        Drive(n) | Floating(n) => {
          guard n >= c.low && n <= c.high else {
            fail("Input outside joint limits")
          }
          if c.low < c.high {
            movable.push(inputs.length())
            if c.input is Floating(_) {
              free.push(inputs.length())
            }
          }
          limits.push((c.low, c.high))
          inputs.push(n)
        }
      }
    }
  }
  for _ in 0..<36 {
    let closed = close_links(links, inputs)
    let error = norm_max(closed.errors)
    let (delta, remaining) = jacobian(links, inputs, free, closed.errors)
    if error <= 1.0e-7 {
      for i, row in closed.positions {
        for j, n in row {
          let c = links[i].channels[j]
          guard n >= c.low && n <= c.high else {
            fail("Coupled joint exceeds travel")
          }
        }
      }
      let (_, mobility) = jacobian(links, inputs, movable, closed.errors)
      return {
        poses: closed.poses,
        positions: closed.positions,
        mobility,
        remaining,
        residual: error,
      }
    }
    let mut improved = false
    let mut scale = 1.0
    for _ in 0..<12 {
      let trial = inputs.copy()
      for i, k in free {
        let (lo, hi) = limits[k]
        trial[k] = (inputs[k] + scale * delta[i]).max(lo).min(hi)
      }
      if norm_max(close_links(links, trial).errors) < error {
        for k in free {
          inputs[k] = trial[k]
        }
        improved = true
        break
      }
      scale *= 0.5
    }
    if !improved {
      break
    }
  }
  fail("Mechanism does not close at these inputs")
}
