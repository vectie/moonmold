///|
// The source is the sole editable representation. No tessellation or
// display state crosses the boundary into the exported scene.
priv struct Model {
  revision : @scene.Revision
  source : Json
  parts : Array[Item]
}

///|
priv struct Item {
  id : String
  shape : Json
  surfaces : Array[Editor]
  rims : Array[Rim]
  rounds : Array[Rolling]
  sleeve : Sleeve?
  mesh : @solid.Mesh
  bounds : (@solid.Vec, @solid.Vec)
  max_x : Double
  volume : Double
  faces : Int32
  edges : Int32
  color : Int32
  display : Bool
}

///|
fn scene_of(items : Array[Json], analytic~ : Bool = false) -> Json {
  {
    "schema": if analytic {
      "vectie.moonmold.native-scene.v3"
    } else {
      @scene.PROTOCOL
    },
    "units": "mm",
    "coordinate_frame": "z-up-right-handed",
    "objects": Json::array(items),
    "views": [
      {
        "name": "render",
        "width": 640,
        "height": 480,
        "eye": { "x": 1.2, "y": -1.5, "z": 0.9 },
        "up": { "x": 0, "y": 0, "z": 1 },
        "hide": [],
      },
    ],
  }
}

///|
fn part(id : String, material : String, color : Int32, shape : Json) -> Json {
  {
    "id": id,
    "material": material,
    "rgb": color,
    "presentation_only": false,
    "shape": shape,
  }
}

///|
fn moved(x : Double, y : Double, z : Double, shape : Json) -> Json {
  ["Move", { "x": x, "y": y, "z": z }, shape]
}

///|
// Building plans specify centres. Boxes in a native scene start at the
// lower corner and cylinders start on their lower end plane.
fn plan_scene(plan : Json) -> Json raise {
  guard plan
    is {
      "schema": "moonmold-building-plan-v1",
      "units": "mm",
      "coordinateFrame": "z-up-right-handed",
      "components": Array(rows),
      ..
    } else {
    fail("Expected a building plan in millimetres")
  }
  scene_of(
    rows.map(row => {
      guard row
        is {
          "id": String(id),
          "materialId": String(material),
          "kind": String(kind),
          "dimensions": dims,
          "position": {
            "xMm": Number(x, ..),
            "yMm": Number(y, ..),
            "zMm": Number(z, ..),
            ..
          },
          ..
        } &&
        x.abs() <= 1000000 &&
        y.abs() <= 1000000 &&
        z.abs() <= 1000000 else {
        fail("Invalid component")
      }
      fn size(d : Double) {
        d >= 0.001 && d <= 1000000
      }
      let form = match (kind, dims) {
        (
          "box",
          {
            "widthMm": Number(w, ..),
            "depthMm": Number(d, ..),
            "heightMm": Number(h, ..),
            ..
          },
        ) if size(w) && size(d) && size(h) =>
          moved(x - w / 2, y - d / 2, z - h / 2, ["Box", w, d, h])
        (
          "cylinder",
          {
            "radiusMm": Number(r, ..),
            "heightMm": Number(h, ..),
            "sides": Number(n, ..),
            ..
          },
        ) if size(r) && size(h) && n >= 8 && n <= 256 && n.floor() == n =>
          moved(x, y, z - h / 2, ["Cylinder", r * 2, r * 2, h, n.to_int()])
        _ => fail("Invalid dimensions for " + id)
      }
      let bytes = @crypto.sha256(@utf8.encode(material))
      let mut color = 0
      for i in 0..<3 {
        color = color * 256 + 64 + bytes[i].to_int() * 64 / 100
      }
      part(id, material, color, form)
    }),
  )
}

///|
fn read_source(text : String) -> Json raise {
  if text.trim().has_prefix("ISO-10303-21") {
    return @scene.import_step(text)
  }
  let input = @json.parse(text, reject_duplicate_keys=true)
  if input is { "schema": "moonmold-building-plan-v1", .. } {
    plan_scene(input)
  } else {
    input
  }
}

///|
fn compile_model(source : Json, previous? : Model) -> Model raise {
  guard source is { "objects": Array(rows), .. } else {
    fail("Expected a native scene")
  }
  let revision = @scene.revision(
    source.stringify(),
    previous.map(m => m.revision),
  )
  let parts = rows.mapi((i, row) => {
    guard row
      is {
        "id": String(id),
        "shape": shape,
        "presentation_only": flag,
        "rgb": Number(rgb, ..),
        ..
      } else {
      fail("Invalid part")
    }
    let (body, volume, retained) = revision.part(i)
    // A source-only edit still needs new editor lenses. Only the
    // tessellation can be reused across distinct source trees.
    let mesh = if retained && previous is Some(old) {
      old.parts[i].mesh
    } else {
      body.mesh(density=48)
    }
    let bounds = body.bounds()
    Item::{
      id,
      shape,
      surfaces: editors(shape),
      rims: rims(body, id),
      rounds: rolling_features(shape, body),
      sleeve: sleeve_target(shape, body, x => x),
      display: flag is True,
      color: rgb.to_int(),
      mesh,
      bounds,
      max_x: bounds.1.x,
      volume,
      faces: body.faces.length(),
      edges: body.edges.length(),
    }
  })
  { source, parts, revision, }
}

///|
// Alternating high-degree poles can lie metres from a millimetre
// trim. Fit the part first when the net would dominate the view.
// An explicit toggle always shows the whole editable net.
fn Desk::frame_poles(d : Desk) -> Unit {
  guard d.surface() is Some(e) && e.grid is Net(_) else { return }
  let (lo, hi) = d.model.parts[d.selected].bounds
  let center = lo.add(hi).scale(0.5)
  let limit = 2.0 * hi.sub(lo).length()
  if d.points().any(p => p.sub(center).length() > limit) {
    d.show = false
  }
}

///|
fn Desk::points(d : Desk) -> Array[@solid.Vec] {
  guard d.show && d.surface() is Some(e) else { return [] }
  let (m, n) = e.grid.size()
  guard m * n <= 400 else { return [] }
  Array::makei(m * n, k => {
    let p = if e.grid is Sections(s) && e.walls.get(k % n) is Some(wall) {
      wall.at(s.ts[k / n], 0).point
    } else {
      e.grid.point(k / n, k % n)
    }
    e.frame.point(p)
  })
}

///|
fn Desk::camera(d : Desk) -> (@solid.Vec, @solid.Vec) {
  camera_at(d.angle)
}

///|
fn camera_at(angle : String) -> (@solid.Vec, @solid.Vec) {
  let z = @solid.v(0, 0, 1)
  match angle {
    "top" => (z, @solid.v(0, 1, 0))
    "front" => (@solid.v(0, -1, 0), z)
    "right" => (@solid.v(1, 0, 0), z)
    _ => (@solid.v(1.2, -1.5, 0.9), z)
  }
}

///|
fn Desk::viewport(d : Desk) -> @format.Viewport raise {
  let (eye, up) = d.camera()
  if d.sizes is Some(s) {
    guard s.selected() is Some(source) else { fail("No valid size selected") }
    return @format.viewport(@scene.variant_meshes(source), 896, 672, eye, up)
  }
  let meshes = d.model.parts.mapi((i, p) => {
    (p.mesh, if i == d.selected { 0x3c9688 } else { p.color })
  })
  @format.viewport(meshes, 896, 672, eye, up, handles=d.points())
}
