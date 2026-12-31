///|
// A through depth comes from ray intersection. Its last few bits
// must not add a whole axial span when a hole moves on a plane.
fn thread_spans(depth : Double, pitch : Double) -> Int32 raise {
  let count = depth / pitch * 16
  let nearest = count.round()
  let spans = if (count - nearest).abs() <= 1.0e-12 { nearest } else { count }
  guard spans >= 32 && spans <= 384 else {
    fail("Use two to twenty-four thread turns")
  }
  spans.ceil().to_int()
}

///|
// Smooth single-start internal thread. The radial excursion is
// g(z) (1 + cos(theta - lead*z)), with a C1 one-turn runout at
// each end. Use the rational quarter circle twice, once for the
// radial law and once for the Cartesian coordinates.
fn Body::thread(
  b : Body,
  id : String,
  entry : Int32,
  exit : Int32?,
  frame : Frame,
  radius : Double,
  depth : Double,
  pitch : Double,
  groove : Double,
  left : Bool,
) -> Part raise {
  let n = thread_spans(depth, pitch)
  let lead = 2.0 * @math.PI / pitch * (if left { -1.0 } else { 1.0 })
  let step = depth / n.to_double()
  let knots = Array::make(4, 0.0)
  for i in 1..<=n {
    knots.append(Array::make(3, i.to_double() / n.to_double()))
  }
  knots.push(1)
  let axial = @nurbs.basis(3, knots)
  // Columns store the constant, cosine and sine coefficients of
  // the radial function, then the axial coordinate.
  let columns = []
  for j in 0..<=n {
    let z = j.to_double() * step
    let t = z.min(depth - z).max(0).min(pitch) / pitch
    let g = groove * 0.5 * t * t * (3 - 2 * t)
    let slope = 3.0 *
      groove *
      t *
      (1 - t) /
      pitch *
      (if z < depth / 2 { 1.0 } else { -1.0 })
    let c = @math.cos(lead * z)
    let s = @math.sin(lead * z)
    for k in -1..<=1 {
      if j + k < 0 || j + k > n {
        continue
      }
      let h = step * k.to_double() / 3
      columns.push(
        (
          radius + g + slope * h,
          g * c + h * (slope * c - g * s * lead),
          g * s + h * (slope * s + g * c * lead),
          z + h,
        ),
      )
    }
  }
  let patches = b.patches()
  let start = []
  let end = []
  let weights = [1.0, 0.5.sqrt(), 1]
  for q, x in [frame.x, frame.y, frame.x.scale(-1), frame.y.scale(-1)] {
    let y = frame.z.cross(x)
    let dirs = [x, x.add(y), y]
    let grid = Array::makei(5, k => {
      let mut base = v(0, 0, 0)
      let mut cos = v(0, 0, 0)
      let mut sin = v(0, 0, 0)
      let mut w = 0.0
      for i in 0..<=2 {
        let j = k - i
        if j < 0 || j > 2 {
          continue
        }
        let a = choose(2, i) *
          choose(2, j) *
          weights[i] *
          weights[j] /
          choose(4, k)
        w += a
        let u = dirs[i].scale(a)
        base = base.add(u)
        cos = cos.add(u.scale(dirs[j].dot(frame.x)))
        sin = sin.add(u.scale(dirs[j].dot(frame.y)))
      }
      columns.map(col => {
        let radial = base
          .scale(col.0)
          .add(cos.scale(col.1))
          .add(sin.scale(col.2))
          .scale(1 / w)
        @nurbs.Pole::{
          point: frame.origin.add(frame.z.scale(col.3)).add(radial),
          weight: w,
        }
      })
    })
    let net = @nurbs.surface(@nurbs.bezier(4), axial, grid)
    let wire = spline_wire(net)
    start.push(wire[0])
    end.push(wire[2])
    patches.push(skin(net, wire, false, [id + "/thread/" + q.to_string()]))
  }
  patches[entry].loops.push(start)
  match exit {
    Some(i) => patches[i].loops.push(end.rev())
    None =>
      patches.push({
        surface: Plane(
          frame.origin.add(frame.z.scale(depth)),
          frame.z.scale(-1),
        ),
        positive: true,
        sources: [id + "/floor"],
        loops: [end.rev()],
      })
  }
  let body = stitch(patches)
  body.validate()
  { form: Boundary(body), }
}
