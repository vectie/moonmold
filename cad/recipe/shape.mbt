///|
#derive(Debug, ToJson, FromJson)
pub(all) enum Shape {
  Box(Double, Double, Double)
  Cylinder(Double, Double, Double, Int32)
  Rounded(Double, Double, Double, Double)
  Capsule(@solid.Vec, @solid.Vec, Double, Double)
  Hull(Array[@solid.Vec], Double)
  Rod(@solid.Vec, @solid.Vec, Double)
  Join(Array[Shape])
  Cut(Shape, Array[Shape])
  Transform(@solid.Frame, Shape)
}

///|
pub fn Shape::mesh(s : Shape) -> @solid.Solid {
  match s {
    Box(x, y, z) => @solid.box(x, y, z)
    Cylinder(d1, d2, h, n) => @solid.frustum(d1, d2, h, segments=n)
    Rounded(w, d, h, r) => @solid.rounded_box(w, d, h, r, segments=80)
    Capsule(a, b, d, h) => @solid.capsule(a, b, d, h, segments=80)
    Hull(points, h) => @solid.convex_hull_prism(points, h)
    Rod(a, b, d) => @solid.rod(a, b, d, segments=80)
    Join(parts) => {
      let flat : Array[Shape] = []
      fn flatten(s : Shape) -> Unit {
        if s is Join(children) {
          for child in children {
            flatten(child)
          }
        } else {
          flat.push(s)
        }
      }
      for part in parts {
        flatten(part)
      }
      @solid.union_all(flat.map(p => p.mesh())).simplify()
    }
    Cut(base, tools) => {
      let mut result = base.mesh()
      for tool in tools {
        result = result.subtract(tool.mesh()).simplify()
      }
      result
    }
    Transform(f, child) => child.mesh().transform(f)
  }
}
