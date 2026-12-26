///|
pub const PROTOCOL : String = "vectie.moonmold.native-scene.v1"

///|
#derive(FromJson, ToJson)
priv enum Form {
  Box(Double, Double, Double)
  Cylinder(Double, Double, Double, Int32)
  Rounded(Double, Double, Double, Double, Int32)
  Loft(Array[@solid.Vec], Array[@solid.Vec])
  Blend(Array[@solid.Vec], Array[@solid.Vec])
  Revolve(Array[@solid.Vec], Double, Int32)
  Sweep(Array[@solid.Vec], Array[@solid.Vec])
  Common(Form, Form)
  Move(@solid.Vec, Form)
  Transform(@solid.Frame, Form)
  Cut(Form, Array[Form])
  Join(Array[Form])
}

///|
#derive(FromJson, ToJson)
priv struct Component {
  id : String
  material : String
  rgb : Int32
  shape : Form
  presentation_only : Bool
}

///|
#derive(FromJson, ToJson)
priv struct Camera {
  name : String
  width : Int32
  height : Int32
  eye : @solid.Vec
  up : @solid.Vec
  hide : Array[String]
}

///|
#derive(FromJson, ToJson)
priv struct Scene {
  schema : String
  units : String
  coordinate_frame : String
  objects : Array[Component]
  views : Array[Camera]
}

///|
fn valid_id(s : String) -> Bool {
  if s.is_empty() || s.length() > 128 {
    return false
  }
  for i, c in s {
    if c is ('a'..<='z' | 'A'..<='Z' | '0'..<='9') {
      continue
    }
    if i == 0 || !(c is ('-' | '_' | '.' | ':')) {
      return false
    }
  }
  true
}

///|
fn bounded(p : @solid.Vec) -> Bool {
  p.x.abs() <= 2000000 && p.y.abs() <= 2000000 && p.z.abs() <= 2000000
}

///|
fn size(v : Double) -> Bool {
  v >= 0.001 && v <= 2000000
}

///|
priv struct Budget {
  mut remaining : Int32
}

///|
fn Form::evaluate(
  shape : Form,
  budget : Budget,
  depth : Int32,
) -> @solid.Solid raise {
  budget.remaining -= 1
  guard budget.remaining >= 0 && depth <= 48 else {
    fail("excessive scene complexity")
  }
  match shape {
    Box(w, d, h) => {
      guard size(w) && size(d) && size(h) else { fail("invalid box") }
      @solid.box(w, d, h)
    }
    Cylinder(a, b, h, n) => {
      guard size(a) && size(b) && size(h) && n >= 3 && n <= 256 else {
        fail("invalid cylinder")
      }
      @solid.frustum(a, b, h, segments=n)
    }
    Rounded(w, d, h, r, n) => {
      guard size(w) &&
        size(d) &&
        size(h) &&
        size(r) &&
        2.0 * r < w &&
        2.0 * r < d &&
        n >= 4 &&
        n <= 256 &&
        n % 4 == 0 else {
        fail("invalid rounded prism")
      }
      @solid.rounded_box(w, d, h, r, segments=n)
    }
    Loft(base, top) => @solid.loft(base, top)
    Blend(a, b) => @solid.blend(a, b)
    Revolve(p, angle, n) => @solid.revolve(p, angle, n)
    Sweep(p, rail) => @solid.sweep(p, rail)
    Common(a, b) =>
      a
      .evaluate(budget, depth + 1)
      .intersect(b.evaluate(budget, depth + 1))
      .simplify()
    Move(p, child) => {
      guard bounded(p) else { fail("invalid offset") }
      child.evaluate(budget, depth + 1).transform(@solid.translation(p))
    }
    Transform(frame, child) => {
      guard @recipe.Shape::Transform(frame, Box(1, 1, 1)).valid() else {
        fail("nonrigid frame")
      }
      child.evaluate(budget, depth + 1).transform(frame)
    }
    Cut(base, tools) => {
      guard !tools.is_empty() && tools.length() <= 256 else {
        fail("invalid tool set")
      }
      let mut result = base.evaluate(budget, depth + 1)
      for tool in tools {
        result = result.subtract(tool.evaluate(budget, depth + 1)).simplify()
      }
      result
    }
    Join(parts) => {
      guard !parts.is_empty() && parts.length() <= 512 else {
        fail("invalid union")
      }
      @solid.union_all(parts.map(p => p.evaluate(budget, depth + 1))).simplify()
    }
  }
}

///|
fn Form::advanced(f : Form) -> Bool {
  match f {
    Blend(_, _) | Revolve(_, _, _) | Sweep(_, _) | Common(_, _) => true
    Transform(_, child) | Move(_, child) => child.advanced()
    Join(parts) => parts.any(p => p.advanced())
    Cut(base, tools) => base.advanced() || tools.any(p => p.advanced())
    _ => false
  }
}

///|
fn decode_scene(text : String) -> Scene raise {
  guard text.length() <= 4000000 else { fail("oversize scene") }
  let value = @json.parse(text, reject_duplicate_keys=true)
  let scene : Scene = @json.from_json(value)
  guard value == @json.ToJson::to_json(scene) &&
    (
      scene.schema == "vectie.moonmold.native-scene.v2" ||
      (scene.schema == PROTOCOL && !scene.objects.any(o => o.shape.advanced()))
    ) &&
    scene.units == "mm" &&
    scene.coordinate_frame == "z-up-right-handed" &&
    scene.objects.length() <= 128 &&
    scene.objects.any(o => !o.presentation_only) &&
    !scene.views.is_empty() &&
    scene.views.length() <= 4 else {
    fail("invalid native scene contract")
  }
  let ids : Map[String, Bool] = Map([])
  for item in scene.objects {
    guard valid_id(item.id) &&
      valid_id(item.material) &&
      !ids.contains(item.id) &&
      item.rgb >= 0 &&
      item.rgb <= 0xffffff else {
      fail("invalid or duplicate scene object")
    }
    ids[item.id] = true
  }
  let names : Map[String, Bool] = Map([])
  for view in scene.views {
    guard @batch.valid_name(view.name) &&
      !names.contains(view.name.to_lower()) &&
      view.width >= 64 &&
      view.width <= 2048 &&
      view.height >= 64 &&
      view.height <= 2048 &&
      view.width * view.height <= 2000000 &&
      bounded(view.eye) &&
      bounded(view.up) &&
      view.eye.length() > 1.0e-8 &&
      view.up.length() > 1.0e-8 &&
      view.eye.unit().cross(view.up.unit()).length() > 1.0e-6 &&
      view.hide.length() < ids.length() &&
      view.hide.all(id => ids.contains(id)) else {
      fail("invalid camera")
    }
    names[view.name.to_lower()] = true
  }
  scene
}
