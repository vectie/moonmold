///|
using @solid {type Vec, v}

///|
#derive(ToJson, FromJson)
priv struct Hole {
  id : String
  leg : Int32
  along : Double
  across : Double
  diameter : Double
}

///|
/// Both leg lengths terminate at the tangent of a single 90 degree bend.
/// Each hole is measured from the start of its own straight leg.
#derive(ToJson, FromJson)
priv struct Bracket {
  first : Double
  second : Double
  width : Double
  thickness : Double
  radius : Double
  k : Double
  holes : Array[Hole]
}

///|
fn Bracket::allowance(b : Bracket) -> Double {
  (b.radius + b.k * b.thickness) * @math.PI / 2
}

///|
fn Bracket::developed(b : Bracket) -> Double {
  b.first + b.allowance() + b.second
}

///|
fn Bracket::station(b : Bracket, h : Hole) -> Double {
  if h.leg == 1 {
    h.along
  } else {
    b.first + b.allowance() + h.along
  }
}

///|
fn Bracket::lower(b : Bracket, flat : Bool) -> Form raise {
  let r = b.radius
  let t = b.thickness
  let a = b.first
  let d = r + t
  guard [a, b.second, b.width, t, r, b.developed()].all(size) &&
    b.k >= 0 &&
    b.k <= 1 &&
    b.holes.length() <= 256 else {
    fail("Invalid bend dimensions")
  }
  let stock : Form = if flat {
    Box(b.developed(), t, b.width)
  } else {
    let o = v(a, d, 0)
    let h = d + b.second
    Extrude(
      [
        ("first-out", Line(v(0, 0, 0), v(a, 0, 0))),
        ("bend-out", Arc(o, v(0, -d, 0), v(d, 0, 0), @math.PI / 2)),
        ("second-out", Line(v(a + d, d, 0), v(a + d, h, 0))),
        ("end", Line(v(a + d, h, 0), v(a + r, h, 0))),
        ("second-in", Line(v(a + r, h, 0), v(a + r, d, 0))),
        ("bend-in", Arc(o, v(r, 0, 0), v(0, -r, 0), @math.PI / 2)),
        ("first-in", Line(v(a, t, 0), v(0, t, 0))),
        ("start", Line(v(0, t, 0), v(0, 0, 0))),
      ],
      b.width,
    )
  }
  let tools : Array[Form] = []
  for i, h in b.holes {
    let half = h.diameter / 2
    let length = if h.leg == 1 { a } else { b.second }
    guard valid_id(h.id) &&
      (h.leg == 1 || h.leg == 2) &&
      size(h.diameter) &&
      h.along > half &&
      h.along + half < length &&
      h.across > half &&
      h.across + half < b.width else {
      fail("Bore crosses edge or bend")
    }
    for j in 0..<i {
      let p = b.holes[j]
      let delta = v(h.along - p.along, h.across - p.across, 0)
      guard h.id != p.id &&
        (h.leg != p.leg || delta.length() > half + p.diameter / 2) else {
        fail("Duplicate or intersecting bore")
      }
    }
    let cutter = Feature(h.id, Cylinder(h.diameter, h.diameter, t * 3, 48))
    if flat || h.leg == 1 {
      tools.push(
        Move(v(b.station(h), -t, h.across), Transform(@solid.rx(-90), cutter)),
      )
    } else {
      tools.push(
        Move(
          v(a + r - t, d + h.along, h.across),
          Transform(@solid.ry(90), cutter),
        ),
      )
    }
  }
  if tools.is_empty() {
    stock
  } else {
    Cut(stock, tools)
  }
}

///|
#derive(ToJson, FromJson)
priv struct Member {
  start : Vec
  end : Vec
  up : Vec
  width : Double
  depth : Double
  wall : Double
}

///|
fn Member::length(m : Member) -> Double {
  m.end.sub(m.start).length()
}

///|
fn Member::lower(m : Member) -> Form raise {
  let h = m.length()
  let w = m.width
  let d = m.depth
  let t = m.wall
  guard [h, w, d].all(size) &&
    t >= 0 &&
    2.0 * t < w.min(d) &&
    bounded(m.start) &&
    bounded(m.end) else {
    fail("Invalid frame stock")
  }
  let z = m.end.sub(m.start).unit()
  let cross = m.up.cross(z)
  guard cross.length() > 1.0e-8 else {
    fail("Choose a transverse frame up vector")
  }
  let x = cross.unit()
  let frame : @solid.Frame = { origin: m.start, x, y: z.cross(x), z, }
  let stock = Box(w, d, h)
  let profile = if t == 0 {
    stock
  } else {
    Cut(stock, [Move(v(t, t, -1), Box(w - 2 * t, d - 2 * t, h + 2))])
  }
  Transform(frame, Move(v(-w / 2, -d / 2, 0), profile))
}

///|
#derive(Eq, Hash, FromJson, ToJson)
priv enum Dimension {
  Length(String, @brep.Reference)
  Diameter(String, @brep.Reference)
  Distance(String, @brep.Reference, @brep.Reference, Vec)
}

///|
#derive(ToJson)
priv struct Reading {
  name : String
  mm : Double
  source : Dimension
}

///|
fn measure_dimensions(
  body : @brep.Body,
  dims : Array[Dimension],
) -> Array[Reading] raise {
  let names = Map([])
  dims.map(source => {
    let (name, mm) = match source {
      Length(name, key) => {
        guard key.kind == Edge && body.datum("part", key).length_mm is Some(x) else {
          fail("Expected a live edge")
        }
        (name, x)
      }
      Diameter(name, key) => {
        guard body.datum("part", key).radius_mm is Some(r) else {
          fail("Expected a live circular support")
        }
        (name, 2.0 * r)
      }
      Distance(name, a, b, axis) => {
        guard axis.length() > 1.0e-9 && bounded(axis) else {
          fail("Invalid measurement axis")
        }
        let p = body.datum("part", a).frame.origin
        let q = body.datum("part", b).frame.origin
        (name, p.sub(q).dot(axis.unit()).abs())
      }
    }
    guard valid_id(name) && !names.contains(name) else {
      fail("Missing or duplicate dimension name")
    }
    names[name] = true
    { name, mm, source, }
  })
}

///|
#derive(ToJson)
priv struct CutGroup {
  material : String
  width_mm : Double
  depth_mm : Double
  wall_mm : Double
  length_mm : Double
  parts : Array[String]
  mut quantity : Int32
}

///|
priv struct Detail {
  labels : Array[Array[String]]
  report : Json?
  patterns : Array[(String, String)]
}

///|
fn Form::detail_source(f : Form) -> Form {
  match f {
    Dimensioned(_, child)
    | Feature(_, child)
    | Transform(_, child)
    | Move(_, child) => child.detail_source()
    _ => f
  }
}

///|
fn dimension_text(x : Double) -> String {
  ((x * 1000).round() / 1000).to_string()
}

///|
// Collect all dimensions before opening an output directory. One stale
// reference fails this revision without publishing partial annotations.
fn workshop(
  parts : Array[Component],
  bodies : Array[@brep.Body],
) -> Detail raise {
  let cuts : Array[CutGroup] = []
  let curved : Array[(String, CurvedMember, Array[String])] = []
  let plates : Array[Json] = []
  let bends : Array[Json] = []
  let dims : Array[Json] = []
  let patterns = []
  let labels = parts.mapi((i, p) => {
    let notes = []
    if p.shape.polygon_sections() {
      notes.push(
        "Polygon sections · retain the editable source for original curves.",
      )
    }
    if p.shape is Dimensioned(annotations, _) {
      let readings = measure_dimensions(bodies[i], annotations)
      for r in readings {
        notes.push(r.name + "   " + dimension_text(r.mm) + " mm")
      }
      dims.push({ "id": p.id, "readings": Json(readings) })
    }
    match p.shape.detail_source() {
      ArcMember(m) => {
        notes.push(
          "ARC   R" +
          dimension_text(m.radius) +
          "   CUT " +
          dimension_text(m.length()) +
          " mm",
        )
        let group = curved.search_by(item => {
          let (material, k, _) = item
          material == p.material &&
          k.width == m.width &&
          k.depth == m.depth &&
          k.wall == m.wall &&
          k.radius == m.radius &&
          k.length() == m.length()
        })
        if group is Some(j) {
          curved[j].2.push(p.id)
        } else {
          curved.push((p.material, m, [p.id]))
        }
      }
      JointPlate(g) => {
        notes.push(
          "GUSSET   " +
          dimension_text(g.width) +
          " x " +
          dimension_text(g.height) +
          "   T" +
          dimension_text(g.thickness),
        )
        plates.push({ "id": p.id, "material": p.material, "profile": Json(g) })
      }
      FrameMember(m) => {
        let length = m.length()
        notes.push(
          "CUT   " +
          dimension_text(length) +
          " mm   /   " +
          dimension_text(m.width) +
          " x " +
          dimension_text(m.depth) +
          "   WALL " +
          dimension_text(m.wall),
        )
        let group = cuts.search_by(r => {
          r.material == p.material &&
          r.width_mm == m.width &&
          r.depth_mm == m.depth &&
          r.wall_mm == m.wall &&
          r.length_mm == length
        })
        if group is Some(j) {
          cuts[j].parts.push(p.id)
          cuts[j].quantity += 1
        } else {
          cuts.push({
            material: p.material,
            width_mm: m.width,
            depth_mm: m.depth,
            wall_mm: m.wall,
            length_mm: length,
            parts: [p.id],
            quantity: 1,
          })
        }
      }
      FoldedSheet(run, flat) => {
        let layout = run.layout()
        let name = "part-" + i.to_string() + "-flat.step"
        let form_ = FoldedSheet(run, true)
        let part = { ..p, shape: form_, }
        let program = Program::new()
        let root = program.lower(form_, p.id, 0)
        let solid = program.boundaries([root])
        ignore(solid[0].properties())
        patterns.push((name, encode_step([part], solid)))
        let turns = run.bends.mapi((j, bend) => {
          let start = layout.stations[j] + run.legs[j]
          let allowance = layout.allowances[j]
          notes.push(
            "B" +
            (j + 1).to_string() +
            "   " +
            dimension_text(bend.degrees) +
            "°   R" +
            dimension_text(bend.radius) +
            "   FLAT X " +
            dimension_text(start),
          )
          (
            {
              "degrees": bend.degrees,
              "radius_mm": bend.radius,
              "k": bend.k,
              "bend_start_mm": start,
              "allowance_mm": allowance,
            } : Json)
        })
        let holes = run.holes.map(h => {
          (
            {
              "id": h.id,
              "x_mm": layout.stations[h.leg - 1] + h.along,
              "z_mm": h.across,
              "diameter_mm": h.diameter,
            } : Json)
        })
        let reliefs = run.reliefs.map(h => {
          (
            {
              "x_mm": layout.stations[h.leg - 1] + h.along,
              "width_mm": h.width,
              "depth_mm": h.depth,
              "far": h.far,
            } : Json)
        })
        bends.push({
          "id": p.id,
          "flat": flat,
          "pattern": name,
          "length_mm": layout.length,
          "width_mm": run.width,
          "thickness_mm": run.thickness,
          "bends": turns,
          "holes": holes,
          "reliefs": reliefs,
        })
      }
      BentSheet(b, flat) => {
        let name = "part-" + i.to_string() + "-flat.step"
        let form_ = BentSheet(b, true)
        let part = { ..p, shape: form_, }
        let program = Program::new()
        let root = program.lower(form_, p.id, 0)
        let solid = program.boundaries([root])
        ignore(solid[0].properties())
        patterns.push((name, encode_step([part], solid)))
        notes.push(
          "90°   R" +
          dimension_text(b.radius) +
          "   T" +
          dimension_text(b.thickness) +
          "   K" +
          dimension_text(b.k) +
          "   FLAT " +
          dimension_text(b.developed()) +
          " x " +
          dimension_text(b.width),
        )
        let stations : Array[Json] = b.holes.map(h => {
          let x = b.station(h)
          notes.push(
            h.id +
            "   Ø" +
            dimension_text(h.diameter) +
            "   FLAT X " +
            dimension_text(x) +
            "   Z " +
            dimension_text(h.across),
          )
          { "id": h.id, "x_mm": x, "z_mm": h.across, "diameter_mm": h.diameter }
        })
        bends.push({
          "id": p.id,
          "flat": flat,
          "pattern": name,
          "length_mm": b.developed(),
          "width_mm": b.width,
          "bend_start_mm": b.first,
          "allowance_mm": b.allowance(),
          "holes": Json::array(stations),
        })
      }
      _ => ()
    }
    notes
  })
  let report : Json? = if dims.is_empty() &&
    cuts.is_empty() &&
    bends.is_empty() &&
    curved.is_empty() &&
    plates.is_empty() {
    None
  } else {
    let result : Json = {
      "schema": "vectie.moonmold.workshop.v1",
      "source": "model.scene.json",
      "cut_list": Json(cuts),
      "developments": Json::array(bends),
      "dimensions": Json::array(dims),
      "construction_release": false,
    }
    if result is Object(fields) {
      if !curved.is_empty() {
        fields["curved_stock"] = Json::array(
          curved.map(item => {
            let (material, m, ids) = item
            {
              "material": material,
              "width_mm": m.width,
              "depth_mm": m.depth,
              "wall_mm": m.wall,
              "radius_mm": m.radius,
              "length_mm": m.length(),
              "parts": ids,
              "quantity": ids.length(),
            }
          }),
        )
      }
      if !plates.is_empty() {
        fields["joint_plates"] = Json::array(plates)
      }
    }
    Some(result)
  }
  { labels, report, patterns, }
}
