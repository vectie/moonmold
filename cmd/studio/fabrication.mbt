///|
#derive(Eq, FromJson, ToJson)
priv enum ShopForm {
  Channel
  Jog
  Bead
  ArcStock
  Plate
  PathStock
}

///|
// The first three dimensions are editable through History and Parameters.
#derive(FromJson, ToJson)
priv struct ShopStock {
  form : ShopForm
  a : Double
  b : Double
  c : Double
  t : Double
  angle : Double
  radius : Double
  notch : Double
  k : Double
}

///|
fn ShopStock::develops(r : ShopStock) -> Bool {
  r.form is (Channel | Jog | Bead)
}

///|
fn ShopStock::compile(
  r : ShopStock,
  flat : Bool,
  t : Timeline?,
) -> (Json, Json) raise {
  guard r.a > 0 && r.b > 0 && r.c > 0 && r.t >= 0 else {
    fail("Check stock dimensions")
  }
  if r.develops() {
    let bends = match r.form {
      Channel => [r.angle, r.angle]
      Jog => [r.angle, -r.angle]
      _ => [r.angle, -r.angle, -r.angle, r.angle]
    }
    let legs = if r.form == Bead {
      [r.a, r.b, r.b, r.b, r.a]
    } else {
      [r.b, r.a, r.b]
    }
    let allowance = (r.radius + r.k * r.t) * r.angle.abs() * @math.PI / 180
    let length = legs.fold(init=0.0, fn(x, y) { x + y }) +
      allowance * bends.length().to_double()
    let reliefs : Array[Json] = []
    guard r.notch >= 0 else { fail("Check edge relief") }
    if r.notch > 0 {
      for far in [false, true] {
        reliefs.push({
          "leg": 1,
          "along": legs[0] - r.notch,
          "width": r.notch,
          "depth": r.notch,
          "far": far,
        })
      }
    }
    let data : Array[Json] = bends.map(degrees => {
      "degrees": degrees,
      "radius": r.radius,
      "k": r.k,
    })
    let run : Json = {
      "legs": Json(legs),
      "bends": Json(data),
      "width": r.c,
      "thickness": r.t,
      "holes": [],
      "reliefs": Json(reliefs),
    }
    return (
      ["FoldedSheet", run, Json(flat)],
      {
        "kind": Json(r.form),
        "developed_mm": length,
        "allowance_per_bend_mm": allowance,
        "run": run,
      },
    )
  }
  guard !flat else { fail("Select sheet stock for development") }
  match r.form {
    ArcStock => {
      let arc : Json = {
        "radius": r.a,
        "degrees": r.angle,
        "width": r.b,
        "depth": r.c,
        "wall": r.t,
        "trim_start": r.radius,
        "trim_end": r.notch,
      }
      (
        ["ArcMember", arc],
        {
          "kind": "arc",
          "center_mm": r.a * r.angle * @math.PI / 180 - r.radius - r.notch,
          "section": arc,
        },
      )
    }
    Plate => {
      let holes : Array[Json] = []
      if r.t > 0 {
        holes.push(["left", Json(r.a / 4), Json(r.b / 4), Json(r.t)])
        holes.push(["right", Json(r.a / 2), Json(r.b / 4), Json(r.t)])
      }
      let plate : Json = {
        "width": r.a,
        "height": r.b,
        "thickness": r.c,
        "holes": Json(holes),
      }
      (["JointPlate", plate], { "kind": "gusset", "blank": plate })
    }
    PathStock => {
      guard t is Some(doc) &&
        r.radius == r.radius.round() &&
        r.angle == r.angle.round() &&
        r.angle >= 1 &&
        doc.sketches().get(r.radius.to_int() - 1) is Some(q) &&
        q.rail is Some(rail) else {
        fail("Select a path and segment")
      }
      let points = rail.solve()
      let i = r.angle.to_int() - 1
      guard rail.points.get(i) is Some(a) && rail.points.get(i + 1) is Some(b) else {
        fail("Missing path segment")
      }
      let x = points.points[i].1
      let end = points.points[i + 1].1
      let dir = end.sub(x).unit()
      let up = if dir.z.abs() < 0.9 { v(0, 0, 1) } else { v(0, 1, 0) }
      let section : Json = {
        "start": Json(x),
        "end": Json(end),
        "up": Json(up),
        "width": r.a,
        "depth": r.b,
        "wall": r.c,
      }
      (
        ["FrameMember", section],
        {
          "kind": "path",
          "stations": [Json(a.0), Json(b.0)],
          "center_mm": end.sub(x).length(),
          "section": section,
        },
      )
    }
    _ => fail("Select a stock family")
  }
}

///|
fn Design::cut_list(d : Design) -> Json raise {
  let rows : Array[Json] = []
  let t = d.timeline
  for i, f in t.steps {
    if i < t.cursor && f.enabled && f.op is Formed(stock) {
      let (_, details) = stock.compile(false, timeline=t)
      let parts = d.parts.filter(p => d.definition_id(p.id) == f.part)
      rows.push({
        "feature": f.id,
        "definition": f.part,
        "quantity": parts.length(),
        "stock": details,
      })
    }
  }
  {
    "schema": "vectie.moonmold.cut-list.v1",
    "authority": "review-only",
    "items": Json(rows),
  }
}

///|
// A change of pull side at a shared edge is a candidate parting edge.
// Tangent faces follow the positive half. Silhouettes within faces are not inferred.
fn parting(
  body : @brep.Body,
  id : String,
  edge : @brep.Edge,
  axis : Vec,
) -> Bool? {
  guard edge.faces is [a, b] else { return None }
  fn side(i : Int32) -> Bool raise {
    let key = body.bind(id, Face, i, hint=edge.curve.at(0.5))
    body.probe(id, key, axis).normal.dot(axis.unit()) >= -1.0e-8
  }
  Some(side(a) != side(b)) catch {
    _ => None
  }
}
