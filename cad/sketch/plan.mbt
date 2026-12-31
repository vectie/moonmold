///|
using @solid {type Vec, v}

///|
/// Arc by endpoints and signed rise. Cubic poles are ordinary sketch
/// points. Oval explicitly authors four cubic spans, not an exact conic.
#derive(Eq, FromJson, ToJson)
pub(all) enum Shape {
  Line(Int32, Int32)
  Circle(Int32, Double)
  Arc(Int32, Int32, Double)
  Cubic(Int32, Int32, Int32, Int32)
  Oval(Int32, Double, Double)
  Ellipse(Int32, Double, Double)
}

///|
#derive(Eq, FromJson, ToJson)
pub(all) struct Entity {
  id : Int32
  shape : Shape
  construction : Bool
}

///|
#derive(Eq, FromJson, ToJson)
pub(all) enum Variable {
  X(Int32)
  Y(Int32)
  Size(Int32)
}

///|
#derive(Eq, FromJson, ToJson)
pub(all) enum Kind {
  Curvature
  Distance
  Horizontal
  Vertical
  Coincident
  Length
  Radius
  Diameter
  Angle
  Equal
  Parallel
  Perpendicular
  Collinear
  Concentric
  TangentLeft
  TangentRight
  External
  Internal
  Midpoint
  On
  Offset
  Symmetry
}

///|
/// Unused operands must be zero. The explicit tangent side keeps edits
/// on one branch. Angle is signed in degrees. Other dimensions are mm.
#derive(Eq, FromJson, ToJson)
pub(all) struct Rule {
  kind : Kind
  a : Int32
  b : Int32
  axis : Int32
  value : Double
}

///|
#derive(Eq, FromJson, ToJson)
pub(all) struct Plan {
  next : Int32
  entities : Array[Entity]
  free : Array[Variable]
  rules : Array[Rule]
}

///|
pub struct Layout {
  points : Array[Vec]
  entities : Array[Entity]
  curves : Array[(Int32, @brep.Curve)]
  freedom : Int32
  redundant : Array[Int32]
}

///|
priv struct State {
  points : Map[Int32, Vec]
  entities : Map[Int32, Entity]
}

///|
fn State::point(s : State, id : Int32) -> Vec raise {
  guard s.points.get(id) is Some(p) else { fail("Missing sketch point") }
  p
}

///|
fn State::shape(s : State, id : Int32) -> Shape raise {
  guard s.entities.get(id) is Some(e) else { fail("Missing sketch entity") }
  e.shape
}

///|
fn State::line(s : State, id : Int32) -> (Vec, Vec) raise {
  guard s.shape(id) is Line(a, b) else { fail("Choose a line") }
  let p = s.point(a)
  let d = s.point(b).sub(p)
  guard d.length() > 1.0e-7 else { fail("Zero length line") }
  (p, d)
}

///|
fn left(d : Vec) -> Vec {
  v(-d.y, d.x, 0)
}

///|
fn State::round(s : State, id : Int32) -> (Vec, Double) raise {
  match s.shape(id) {
    Circle(p, r) => {
      guard r > 1.0e-6 && r <= 10000 else { fail("Check sketch radius") }
      (s.point(p), r)
    }
    Arc(a, b, h) => {
      let p = s.point(a)
      let q = s.point(b)
      let d = q.sub(p)
      let w = d.length()
      guard w > 1.0e-6 && h.abs() > 1.0e-6 && h.abs() <= 10000 else {
        fail("Check circular arc")
      }
      let mid = p.add(q).scale(0.5)
      let o = mid.add(left(d.unit()).scale(h / 2 - w * w / (8 * h)))
      (o, o.sub(p).length())
    }
    _ => fail("Choose a circle or arc")
  }
}

///|
fn State::curves(s : State, id : Int32) -> Array[@brep.Curve] raise {
  match s.shape(id) {
    Line(_, _) => {
      let (p, d) = s.line(id)
      [Line(p, p.add(d))]
    }
    Circle(_, _) => {
      let (o, r) = s.round(id)
      [
        Arc(o, v(r, 0, 0), v(0, r, 0), @math.PI),
        Arc(o, v(-r, 0, 0), v(0, -r, 0), @math.PI),
      ]
    }
    Arc(a, b, h) => {
      let (o, _) = s.round(id)
      let p = s.point(a)
      let x = p.sub(o)
      let y = left(x).scale(if h > 0 { -1 } else { 1 })
      let span = 4.0 * @math.atan2(2.0 * h.abs(), s.point(b).sub(p).length())
      [Arc(o, x, y, span)]
    }
    Cubic(a, b, c, d) =>
      [Bezier(s.point(a), s.point(b), s.point(c), s.point(d))]
    Ellipse(a, w, h) => {
      guard w > 0 && h > 0 && w <= 10000 && h <= 10000 else {
        fail("Check ellipse radii")
      }
      let o = s.point(a)
      let axes = [v(w, 0, 0), v(0, h, 0), v(-w, 0, 0), v(0, -h, 0)]
      let basis = @nurbs.bezier(2)
      Array::makei(4, i => {
        let x = axes[i]
        let y = axes[(i + 1) % 4]
        Rational(
          @nurbs.curve(basis, [
            { point: o.add(x), weight: 1, },
            { point: o.add(x).add(y), weight: 0.5.sqrt(), },
            { point: o.add(y), weight: 1, },
          ]),
          0,
          1,
        )
      })
    }
    Oval(a, w, h) => {
      guard w > 0 && h > 0 && w <= 10000 && h <= 10000 else {
        fail("Check oval radii")
      }
      let o = s.point(a)
      let axes = [v(w, 0, 0), v(0, h, 0), v(-w, 0, 0), v(0, -h, 0)]
      let k = 4.0 * (2.0.sqrt() - 1) / 3
      Array::makei(4, i => {
        let x = axes[i]
        let y = axes[(i + 1) % 4]
        let p = o.add(x)
        let q = o.add(y)
        Bezier(p, p.add(y.scale(k)), q.add(x.scale(k)), q)
      })
    }
  }
}

///|
/// Construction geometry takes part in the solve, never in the partition.
pub fn Layout::cells(self : Layout) -> Array[@brep.Cell] raise {
  let counts : Map[Int32, Int32] = Map([])
  let input = []
  for (id, c) in self.curves {
    if self.entities.any(e => e.id == id && e.construction) {
      continue
    }
    let n = counts.get(id).unwrap_or(0)
    counts[id] = n + 1
    input.push(("e" + id.to_string() + "p" + n.to_string(), c))
  }
  @brep.sketch_cells(input)
}
