///|
// One row per contour, one column per directed seam. Keep whole
// rational edges so selecting a corner never polygonizes a profile.
priv struct Loft {
  ts : Array[Double]
  rows : Array[Array[@nurbs.Curve]]
  rails : Array[@nurbs.Curve]
}

///|
fn Loft::source(s : Loft) -> @brep.Construction {
  Through(s.ts, s.rows, s.rails)
}

///|
fn new_loft(
  profile : String,
  count : Int32,
  width : Double,
  depth : Double,
  height : Double,
  top : Double,
  shift : Double,
) -> Json raise {
  guard count >= 2 && count <= 8 else { fail("Use 2–8 sections") }
  guard profile == "rectangle" || profile == "ellipse" else {
    fail("Choose a closed profile")
  }
  let ts = Array::makei(count, i => i.to_double() / (count - 1).to_double())
  let rows = ts.map(t => {
    let scale = 1.0 + t * (top / 100 - 1)
    fn vertex(x : Double, y : Double) {
      @solid.v(
        width * (1 + scale * x) / 2 + shift * t,
        depth * (1 + scale * y) / 2,
        height * t,
      )
    }
    if profile == "rectangle" {
      let corners = [vertex(-1, -1), vertex(1, -1), vertex(1, 1), vertex(-1, 1)]
      corners.mapi((j, p) => {
        @nurbs.curve(@nurbs.bezier(1), [
          { point: p, weight: 1, },
          { point: corners[(j + 1) % 4], weight: 1, },
        ])
      })
    } else {
      let ends = [vertex(1, 0), vertex(0, 1), vertex(-1, 0), vertex(0, -1)]
      let corners = [vertex(1, 1), vertex(-1, 1), vertex(-1, -1), vertex(1, -1)]
      ends.mapi((j, p) => {
        @nurbs.curve(@nurbs.bezier(2), [
          { point: p, weight: 1, },
          { point: corners[j], weight: 0.5.sqrt(), },
          { point: ends[(j + 1) % 4], weight: 1, },
        ])
      })
    }
  })
  let rails = Array::makei(4, j => {
    @nurbs.spline(ts, rows.map(row => row[j].poles[0].point))
  })
  let loft = Loft::{ ts, rows, rails, }
  ["Feature", "loft", ["Freeform", Json(loft.source())]]
}

///|
// The guide and both incident section edges share the corner.
// Preserve all other stations, the rational weights and the seam.
fn Loft::with_row(s : Loft, i : Int32, row : Array[@nurbs.Curve]) -> Loft raise {
  let rows = s.rows.copy()
  rows[i] = row
  let rails = s.rails.mapi((j, c) => {
    let delta = row[j].poles[0].point.sub(s.rows[i][j].poles[0].point)
    c.move_station(s.ts, i, delta)
  })
  { ..s, rows, rails, }
}

///|
fn Loft::corner(s : Loft, i : Int32, j : Int32, p : @solid.Vec) -> Loft raise {
  let row = s.rows[i].copy()
  let delta = p.sub(row[j].poles[0].point)
  for index in [j, (j + row.length() - 1) % row.length()] {
    let c = row[index]
    let last = c.poles.length() - 1
    let poles = c.poles.mapi((k, q) => {
      let step = if index == j { last - k } else { k }
      let point = if step == last {
        p
      } else {
        q.point.add(delta.scale(step.to_double() / last.to_double()))
      }
      { ..q, point, }
    })
    row[index] = @nurbs.curve(c.basis, poles)
  }
  s.with_row(i, row)
}

///|
fn Loft::centre(s : Loft, i : Int32) -> @solid.Vec {
  let row = s.rows[i]
  row
  .fold(init=@solid.v(0, 0, 0), (a, c) => a.add(c.poles[0].point))
  .scale(1.0 / row.length().to_double())
}

///|
fn Loft::transform(
  s : Loft,
  i : Int32,
  at : @solid.Vec,
  sx : Double,
  sy : Double,
  angle : Double,
) -> Loft raise {
  let origin = s.centre(i)
  let frame = @solid.rz(angle)
  let row = s.rows[i].map(c => {
    let poles = c.poles.map(q => {
      let d = q.point.sub(origin)
      let point = at.add(
        frame.direction(@solid.v(d.x * sx / 100, d.y * sy / 100, d.z)),
      )
      { ..q, point, }
    })
    @nurbs.curve(c.basis, poles)
  })
  s.with_row(i, row)
}

///|
// A between-section handle deforms just one guide, with zero
// displacement and unchanged derivatives at each adjacent station.
fn Loft::midpoint(s : Loft, i : Int32) -> (Int32, Double) {
  let next = (i + 1).min(s.ts.length() - 1)
  (next, (s.ts[next - 1] + s.ts[next]) / 2)
}

///|
fn Loft::bend(s : Loft, i : Int32, j : Int32, p : @solid.Vec) -> Loft raise {
  guard s.rails.get(j) is Some(c) else { fail("Missing guide") }
  let (k, t) = s.midpoint(i)
  let ts = s.ts.copy()
  ts.insert(k, t)
  let rails = s.rails.copy()
  rails[j] = c.move_station(ts, k, p.sub(c.at(t).point))
  { ..s, rails, }
}
