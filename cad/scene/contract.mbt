///|
pub const PROTOCOL : String = "vectie.moonmold.native-scene.v1"

///|
#derive(FromJson, ToJson)
priv enum Form {
  Imported(Array[@brep.InputFace])
  BentSheet(Bracket, Bool)
  FoldedSheet(SheetRun, Bool)
  FrameMember(Member)
  ArcMember(CurvedMember)
  JointPlate(Gusset)
  Dimensioned(Array[Dimension], Form)
  SplinePad(@nurbs.Surface)
  Freeform(@brep.Construction)
  Passages(Form, Array[(String, Form)])
  Blind(@brep.PassageStop, Form)
  IndependentPassages(Form, Array[(String, Form)])
  Stations(Array[Double], Form)
  Sectioned(Array[@sketch.SectionPlan], Form)
  Coupled(Array[@sketch.SectionPlan], Array[@sketch.Coupling], Form)
  SpatialSweep(
    @sketch.Spatial,
    Array[Double],
    Array[Array[@nurbs.Curve]],
    @solid.Vec,
    Double,
    Double,
  )
  Sheets(Array[(@nurbs.Surface, @nurbs.Surface)])
  Thicken(@nurbs.Surface, Double)
  Box(Double, Double, Double)
  Feature(String, Form)
  Direct(String, @brep.Reference, @brep.Edit, Form)
  Finish(String, @brep.Reference, @brep.Finish, Form)
  Revolved(Array[(String, @brep.Curve)], Double, Int32)
  Extrude(Array[(String, @brep.Curve)], Double)
  Cylinder(Double, Double, Double, Int32)
  Rounded(Double, Double, Double, Double, Int32)
  Loft(Array[@solid.Vec], Array[@solid.Vec])
  Blend(Array[@solid.Vec], Array[@solid.Vec])
  Revolve(Array[@solid.Vec], Double, Int32)
  Sweep(Array[@solid.Vec], Array[@solid.Vec])
  Common(Form, Form)
  MutualTrim(Form, Form, Array[@brep.RegionPick])
  FollowTrim(Form, Form, Array[@brep.RegionChoice])
  TrimMaterial(Form, Form, Array[@brep.MaterialChoice])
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
fn Form::advanced(f : Form) -> Bool {
  match f {
    Blend(_, _)
    | Revolve(_, _, _)
    | Sweep(_, _)
    | Common(_, _)
    | MutualTrim(_, _, _)
    | FollowTrim(_, _, _)
    | TrimMaterial(_, _, _) => true
    Transform(_, child) | Move(_, child) => child.advanced()
    Join(parts) => parts.any(p => p.advanced())
    Cut(base, tools) => base.advanced() || tools.any(p => p.advanced())
    _ => false
  }
}

///|
fn Form::analytic_form(f : Form) -> Bool {
  match f {
    ArcMember(_) | JointPlate(_) => true
    BentSheet(_, _) | FoldedSheet(_, _) | FrameMember(_) | Dimensioned(_, _) =>
      true
    Imported(_)
    | SplinePad(_)
    | Freeform(_)
    | Stations(_, _)
    | Passages(_, _)
    | Blind(_, _)
    | IndependentPassages(_, _)
    | Sectioned(_, _)
    | Coupled(_, _, _)
    | SpatialSweep(_, _, _, _, _, _)
    | Sheets(_)
    | Thicken(_, _)
    | Finish(_, _, _, _) => true
    Direct(_, _, _, _) | Feature(_, _) | Revolved(_, _, _) | Extrude(_, _) =>
      true
    Transform(_, child) | Move(_, child) => child.analytic_form()
    Join(parts) => parts.any(p => p.analytic_form())
    Cut(base, tools) =>
      base.analytic_form() || tools.any(t => t.analytic_form())
    Common(a, b) => a.analytic_form() || b.analytic_form()
    MutualTrim(_, _, _) | FollowTrim(_, _, _) | TrimMaterial(_, _, _) => true
    _ => false
  }
}

///|
// A STEP face may expand into several full rational pole arrays in a
// native document. Charge only those typed arrays to the exchange budget.
const EXCHANGE_LIMIT : Int32 = 20000000

///|
const SCENE_LIMIT : Int32 = 4000000

///|
fn Form::import_size(f : Form) -> Int32 {
  match f {
    Imported(faces) =>
      if faces.is_empty() {
        0
      } else {
        Json(faces).stringify().length()
      }
    Transform(_, child)
    | Move(_, child)
    | Dimensioned(_, child)
    | Feature(_, child)
    | Finish(_, _, _, child)
    | Direct(_, _, _, child) => child.import_size()
    Cut(base, tools) =>
      tools.fold(init=base.import_size(), fn(n, p) { n + p.import_size() })
    Join(parts) => parts.fold(init=0, fn(n, p) { n + p.import_size() })
    Common(a, b)
    | MutualTrim(a, b, _)
    | FollowTrim(a, b, _)
    | TrimMaterial(a, b, _) => a.import_size() + b.import_size()
    _ => 0
  }
}

///|
fn Scene::within_budget(scene : Scene, length : Int32) -> Bool {
  if length <= SCENE_LIMIT {
    return true
  }
  if length > EXCHANGE_LIMIT ||
    scene.schema != "vectie.moonmold.native-scene.v3" {
    return false
  }
  let extra = scene.objects.fold(init=0, fn(n, p) { n + p.shape.import_size() })
  length - extra <= SCENE_LIMIT
}

///|
fn decode_scene(text : String) -> Scene raise {
  guard text.length() <= EXCHANGE_LIMIT else { fail("oversize scene") }
  let value = @json.parse(text, reject_duplicate_keys=true)
  if value is { "schema": "vectie.moonmold.guided-assembly.v1", .. } {
    return resolve_guides(value, text.length())
  }
  let scene : Scene = @json.from_json(value)
  guard value == Json(scene) else { fail("invalid native scene contract") }
  scene.checked_scene(text.length())
}

///|
fn Scene::checked_scene(scene : Scene, size : Int32) -> Scene raise {
  guard (
      scene.schema == "vectie.moonmold.native-scene.v3" ||
      (
        (
          scene.schema == "vectie.moonmold.native-scene.v2" ||
          (
            scene.schema == PROTOCOL &&
            !scene.objects.any(o => o.shape.advanced())
          )
        ) &&
        !scene.objects.any(o => o.shape.analytic_form())
      )
    ) &&
    scene.units == "mm" &&
    scene.coordinate_frame == "z-up-right-handed" &&
    scene.objects.length() <= 128 &&
    scene.objects.any(o => !o.presentation_only) &&
    !scene.views.is_empty() &&
    scene.views.length() <= 4 else {
    fail("invalid native scene contract")
  }
  guard scene.within_budget(size) else { fail("oversize scene") }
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

///|
// A ring-based native construction is authoritative for its declared
// polygon. Its trims do not recover an upstream smooth sketch.
fn Form::polygon_sections(f : Form) -> Bool {
  match f {
    Loft(_, _) | Sweep(_, _) | Revolve(_, _, _) | Blend(_, _) => true
    Feature(_, c)
    | Transform(_, c)
    | Move(_, c)
    | Direct(_, _, _, c)
    | Finish(_, _, _, c)
    | Dimensioned(_, c) => c.polygon_sections()
    Cut(b, tools) =>
      b.polygon_sections() || tools.any(t => t.polygon_sections())
    Join(children) => children.any(c => c.polygon_sections())
    Common(a, b)
    | MutualTrim(a, b, _)
    | FollowTrim(a, b, _)
    | TrimMaterial(a, b, _) => a.polygon_sections() || b.polygon_sections()
    _ => false
  }
}
