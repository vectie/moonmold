///|
fn flip_wire(path : Array[@brep.Curve]) -> Array[@brep.Curve] {
  path.rev().map(c => c.reverse())
}

///|
fn Exchange::wire(
  db : Exchange,
  link : Field,
  anchored : Map[Int32, Bool],
  chart? : StepChart,
) -> Array[@brep.Curve] raise {
  match db.record(link) {
    ("POLY_LOOP", [_, Group(points)]) if points.length() >= 3 => {
      let ps = points.map(p => db.point(p))
      ps.mapi((i, p) => Line(p, ps[(i + 1) % ps.length()]))
    }
    ("EDGE_LOOP", [_, Group(edges)]) => {
      let out : Array[@brep.Curve] = []
      for e in edges {
        guard db.args(e, "ORIENTED_EDGE") is [_, _, _, edge, orientation] &&
          db.args(edge, "EDGE_CURVE") is [_, start, end, curve, same] else {
          fail("Invalid STEP edge")
        }
        let a = db.vertex(start)
        let b = db.vertex(end)
        let forward = same.yes()
        let c = if forward {
          db.curve(curve, a, b)
        } else {
          db.curve(curve, b, a)
        }
        db.check_pcurves(curve, c, chart)
        let directed = if orientation.yes() == forward {
          c
        } else {
          c.reverse()
        }
        if directed is Rational(net, u, v) &&
          start.id() == end.id() &&
          ((u == 0 && v == 1) || (u == 1 && v == 0)) {
          // Both uses split the original basis in its forward direction.
          let (left, right) = net.split(0.5)
          if u == 0 {
            out.push(Rational(left, 0, 1))
            out.push(Rational(right, 0, 1))
          } else {
            out.push(Rational(right, 1, 0))
            out.push(Rational(left, 1, 0))
          }
        } else if directed is Arc(o, x, y, t) && t == 2 * @math.PI {
          // Independently closed circular rims can start at arbitrary
          // angles. Give both uses a common meridian, unless another
          // edge of either wire already fixes the seam vertex.
          let (x, y) = if !anchored.contains(edge.id()) &&
            (x.length() - y.length()).abs() < 1.0e-10 {
            let n = x.unit().cross(y.unit()).unit()
            let hint = if n.x.abs() < 0.8 { v(1, 0, 0) } else { v(0, 1, 0) }
            let u = n.cross(hint).unit().scale(x.length())
            (u, n.cross(u))
          } else {
            (x, y)
          }
          out.push(Arc(o, x, y, @math.PI))
          out.push(Arc(o, x.scale(-1), y.scale(-1), @math.PI))
        } else {
          out.push(directed)
        }
      }
      out
    }
    (kind, _) => fail("Unsupported STEP loop " + kind)
  }
}

///|
fn Exchange::face(
  db : Exchange,
  link : Field,
  flip : Bool,
  anchored : Map[Int32, Bool],
) -> @brep.InputFace raise {
  let (name, args) = db.record(link)
  guard name is ("ADVANCED_FACE" | "FACE_SURFACE" | "FACE") &&
    args is [_, Group(bounds), ..] &&
    !bounds.is_empty() else {
    fail("Unsupported STEP face " + name)
  }
  let support = match args {
    [_, _, s, _] => Some(db.support(s))
    _ => None
  }
  let chart = if args is [_, _, s, _] && support is Some(Spline(net)) {
    Some(db.chart(s, net))
  } else {
    None
  }
  let loops = []
  let mut outer = false
  for b in bounds {
    let (kind, fields) = db.record(b)
    guard kind is ("FACE_OUTER_BOUND" | "FACE_BOUND") && fields is [_, w, sense] else {
      fail("Invalid STEP face bound")
    }
    let wire = db.wire(w, anchored, chart?)
    let path = if sense.yes() != flip { wire } else { flip_wire(wire) }
    if kind == "FACE_OUTER_BOUND" {
      guard !outer else { fail("Duplicate outer bound") }
      outer = true
      loops.insert(0, path)
    } else {
      loops.push(path)
    }
  }
  let (surface, positive) = match args {
    [_, _, _, sign] if support is Some(net) => (net, sign.yes() != flip)
    [_, _] if name == "FACE" => {
      guard loops[0] is [Line(a, b), Line(_, c), ..] else {
        fail("Invalid STEP polygon")
      }
      (Plane(a, b.sub(a).cross(c.sub(a)).unit()), true)
    }
    _ => fail("Invalid STEP face")
  }
  { entity: link.id(), surface, loops, positive, }
}

///|
fn Exchange::shell(
  db : Exchange,
  link : Field,
  flip : Bool,
) -> Array[@brep.InputFace] raise {
  guard db.args(link, "CLOSED_SHELL") is [_, Group(faces)] &&
    faces.length() <= 4096 else {
    fail("Expected a closed STEP shell")
  }
  let anchored = Map([])
  for f in faces {
    if db.record(f).1 is [_, Group(bounds), ..] {
      for b in bounds {
        if db.record(b).1 is [_, w, _] &&
          db.record(w) is ("EDGE_LOOP", [_, Group(edges)]) &&
          edges.length() > 1 {
          for e in edges {
            if db.args(e, "ORIENTED_EDGE") is [_, _, _, edge, _] {
              anchored[edge.id()] = true
            }
          }
        }
      }
    }
  }
  faces.map(f => db.face(f, flip, anchored))
}

///|
fn Exchange::components(
  db : Exchange,
  graph~ : StepGraph = StepGraph::new(),
  seeds? : Array[Exact],
) -> Array[Component] raise {
  db.units()
  let placed = db.placements(graph)
  let objects = []
  let names = Map([])
  for id, parts in db.rows {
    for (kind, fields) in parts {
      match kind {
        "BREP_WITH_VOIDS" | "MANIFOLD_SOLID_BREP" | "FACETED_BREP" => {
          guard parts.length() == 1 &&
            fields is [Text(label), shell, ..] &&
            objects.length() < 128 else {
            fail("Invalid or excessive STEP solids")
          }
          let faces = db.shell(shell, false)
          if kind == "BREP_WITH_VOIDS" {
            guard fields is [_, _, Group(voids)] else {
              fail("Invalid STEP cavities")
            }
            for hole in voids {
              guard db.args(hole, "ORIENTED_CLOSED_SHELL") is [_, _, c, sense] else {
                fail("Expected oriented STEP shell")
              }
              faces.append(db.shell(c, !sense.yes()))
            }
          }
          let part = @brep.sew(faces)
          ignore(part.body().mesh())
          // Seed the normal compiler by geometry, before placement.
          // This cache never outlives the current STEP transaction.
          if seeds is Some(cache) {
            cache.push({
              index: Map([(Sew(faces), 0)]),
              roots: [0],
              values: [Ok(part)],
              executed: 1,
              reused: 0,
            })
          }
          guard placed.is_empty() || placed.contains(id) else {
            fail("Unplaced STEP solid")
          }
          if !placed.is_empty() {
            let local_parts = graph.product(graph.owners[id]).parts
            let part_id = if valid_id(label) &&
              !local_parts.any(o => o.id == label) {
              label
            } else {
              "part" + id.to_string()
            }
            local_parts.push({
              id: part_id,
              material: "unspecified",
              rgb: 0x79a5ad,
              presentation_only: false,
              shape: Imported(faces),
            })
          }
          for pose in placed.get(id).unwrap_or([@solid.identity()]) {
            let mut key = if valid_id(label) {
              label
            } else {
              "body-" + id.to_string()
            }
            if names.contains(key) {
              key = "step-" +
                id.to_string() +
                "-" +
                objects.length().to_string()
            }
            while names.contains(key) {
              key += "_"
            }
            names[key] = true
            let seed = Imported(faces)
            let shape = if pose == @solid.identity() {
              seed
            } else if pose == @solid.translation(pose.origin) {
              Move(pose.origin, seed)
            } else {
              guard @recipe.Shape::Transform(pose, Box(1, 1, 1)).valid() else {
                fail("Invalid STEP orientation")
              }
              Transform(pose, seed)
            }
            objects.push(Component::{
              id: key,
              material: "unspecified",
              rgb: 0x79a5ad,
              presentation_only: false,
              shape,
            })
          }
        }
        "MAPPED_ITEM"
        | "SHELL_BASED_SURFACE_MODEL"
        | "TESSELLATED_SOLID"
        | "OPEN_SHELL"
        | "CSG_SOLID"
        | "GEOMETRICALLY_BOUNDED_SURFACE_SHAPE_REPRESENTATION" =>
          fail("Unsupported STEP geometry #" + id.to_string() + " " + kind)
        _ => ()
      }
    }
  }
  guard !objects.is_empty() else { fail("No supported closed STEP solid") }
  objects
}

///|
fn step_scene(objects : Array[Component]) -> Scene {
  {
    schema: "vectie.moonmold.native-scene.v3",
    units: "mm",
    coordinate_frame: "z-up-right-handed",
    objects,
    views: [
      {
        name: "iso",
        width: 960,
        height: 720,
        eye: @solid.v(1, -1, 1),
        up: @solid.v(0, 0, 1),
        hide: [],
      },
    ],
  }
}

///|
/// Parse a Part 21 exchange into editable analytic scene operands in mm.
pub fn import_step(text : String) -> Json raise {
  let value = Json(step_scene(read_exchange(text).components()))
  ignore(decode_scene(value.stringify()))
  value
}

///|
/// Load STEP into a native scene directory, preserving the original text.
pub fn import_step_file(input : String, output : String) -> Unit raise {
  let source = @fs.read_file_to_string(input)
  let graph = StepGraph::new()
  let parts = read_exchange(source).components(graph~)
  let tree = if graph.products.is_empty() { None } else { Some(graph.tree()) }
  write_scene(Json(step_scene(parts)).stringify(), output)
  if tree is Some(t) {
    @fs.write_string_to_file(output + "/assembly.json", Json(t).stringify())
  }
  @fs.write_string_to_file(output + "/source.step", source)
}
