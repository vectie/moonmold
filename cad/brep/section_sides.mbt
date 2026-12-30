///|
// A plane section takes the two-dimensional part of the intersection
// with the closed solid. A flat face contributes its material. A point
// or line shared only by two one-sided faces contributes no area.
priv enum CutSide {
  Above
  Below
  Flat(Bool)
  Crossing
}

///|
// Bound the height of a whole edge, not just its vertices. An arc with
// two endpoints on the plane can still be an entire semicircle away.
fn Curve::cut_range(c : Curve, o : Vec, n : Vec) -> (Double, Double) {
  let mut low = 1.0e100
  let mut high = -1.0e100
  for t in c.extrema(n) {
    let h = c.at(t).sub(o).dot(n)
    low = low.min(h)
    high = high.max(h)
  }
  (low, high)
}

///|
fn Body::cut_side(
  b : Body,
  f : Face,
  bounds : Array[(Double, Double)],
  o : Vec,
  n : Vec,
) -> CutSide {
  let mut low = 1.0e100
  let mut high = -1.0e100
  let tol = EPS / 8
  for w in f.loops {
    for u in w {
      let (a, c) = bounds[u.edge]
      low = low.min(a)
      high = high.max(c)
      // A high-order contact can bound a wide strip whose vertical
      // relief is smaller than the alignment tolerance. A single rim
      // with resolved samples on both sides certifies a crossing.
      if (low < -tol && high > tol) ||
        (
          a < -1.0e-12 &&
          c > 1.0e-12 &&
          (a < -tol || c > tol) &&
          b.edges[u.edge].curve is Rational(net, _, _) &&
          net.basis.degree >= 3
        ) {
        return Crossing
      }
    }
  }
  // On ruled supports the two ends of every bounded generator are on
  // trims. Spheres, tori and splines can also have interior extrema.
  match f.surface {
    Sphere(frame, r) | Torus(frame, r, _) => {
      let reach = match f.surface {
        Torus(_, _, t) => t + r * frame.z.cross(n).length()
        _ => r
      }
      let h = frame.origin.sub(o).dot(n)
      low = h - reach
      high = h + reach
    }
    Spline(net) => {
      let d = b.patch(f).domain()
      let k = o.dot(n)
      if high <= tol {
        high = d.upper(net, n, high + k) - k
      }
      if low >= -tol {
        low = -d.upper(net, n.scale(-1), -low - k) - k
      }
    }
    _ => ()
  }
  if low >= -tol && high <= tol {
    let face = b.patch(f)
    let p = face.loops[0][0].at(0.5)
    Flat(face.outward(p).dot(n) > 0)
  } else if low >= -tol {
    Above
  } else if high <= tol {
    Below
  } else {
    Crossing
  }
}

///|
// For the directed edge t the first face enters along outward × t.
// Its displacement along n is positive exactly when t agrees with
// n × outward. The second face uses -t. A one-sided bound also works
// when the first derivative vanishes along a rounded edge.
fn CutSide::forward(
  side : CutSide,
  b : Body,
  face : Int32,
  c : Curve,
  n : Vec,
  first : Bool,
) -> Bool raise {
  match side {
    Above => first
    Below => !first
    Flat(positive) => first == positive
    Crossing => {
      let patch = b.patch(b.faces[face])
      let mut direction = None
      for t in [0.25, 0.5, 0.75] {
        let d = n.cross(patch.outward(c.at(t))).dot(c.derivative(t).unit())
        guard d.abs() > 1.0e-11 &&
          (direction is None || direction == Some(d > 0)) else {
          fail("Unresolved branch along section edge")
        }
        direction = Some(d > 0)
      }
      direction.unwrap()
    }
  }
}

///|
// Along an edge lying in the cut, both incident faces must put
// material on the same side. Opposing senses are an internal step
// or an isolated contact. Neither belongs to the section outline.
fn Body::cut_edge(
  b : Body,
  e : Edge,
  sides : Array[CutSide],
  n : Vec,
) -> SectionEdge? raise {
  guard e.faces is [i, j] else { fail("Open boundary at cutting plane") }
  let a = sides[i]
  let d = sides[j]
  let forward = a.forward(b, i, e.curve, n, true)
  guard forward == d.forward(b, j, e.curve, n, false) else { return None }
  let face = if d is Flat(_) { j } else { i }
  Some({
    face,
    sources: b.faces[face].sources,
    curve: if forward {
      e.curve
    } else {
      e.curve.reverse()
    },
  })
}
