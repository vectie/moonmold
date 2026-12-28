///|
// Compare complete named wires before applying an edit. A remaining
// point on one child cannot establish that a formerly whole path survived.
priv struct RimReview {
  name : String
  radius : Double
  previous : Array[@brep.Curve]
  previous_count : Int32
  candidates : Array[(@brep.Reference, Array[@brep.Curve])]
  stock : @solid.Mesh
  build : (@brep.Reference?) -> Json
  mut preview : (Int32, Model)?
  mut angle : String
}

///|
fn Desk::review_rim(d : Desk, draft : Json) -> RimReview? raise {
  let old = d.model.parts[d.selected]
  guard old.rolling is Some(f) &&
    draft is Object(root) &&
    root.get("objects") is Some(Array(rows)) &&
    rows.get(d.selected) is Some(Object(item)) &&
    item.get("id") == Some(Json(old.id)) &&
    item.get("shape") is Some(["Direct", String(tag), saved, op, stock]) &&
    tag == f.name &&
    saved == f.key &&
    stock != f.stock &&
    op is ["Fillet", Number(radius, ..), []] else {
    return None
  }
  let key : @brep.Reference = @json.from_json(saved)
  let body = @scene.boundary(stock)
  let candidates = body
    .rolling_loops(key.occurrence)
    .filter(pair => pair.0.owners == key.owners)
  let previous_count = 1 +
    old.rims.filter(pair => pair.0.owners == key.owners).length()
  if candidates.length() == previous_count {
    let same = try {
      ignore(body.locate(key.occurrence, key))
      true
    } catch {
      _ =>
        try {
          ignore(body.rolling_station(key))
          true
        } catch {
          _ => false
        }
    }
    if same {
      return None
    }
  }
  let index = d.selected
  fn build(choice : @brep.Reference?) -> Json {
    let replacement = item.copy()
    replacement["shape"] = match choice {
      Some(next) => ["Direct", tag, Json(next), op, stock]
      None => stock
    }
    let objects = rows.copy()
    objects[index] = Json::object(replacement)
    let doc = root.copy()
    doc["objects"] = Json::array(objects)
    Json::object(doc)
  }
  // Recover the original sharp edge, even when a previous height edit
  // moved the saved witness. Use the old band only as a display fallback.
  let original = @scene.boundary(f.stock)
  let previous = try {
    let k = original.locate(key.occurrence, key) catch {
      _ => original.rolling_station(key).0
    }
    let i = original.edges[k].faces[0]
    let loops = original.faces[i].loops
    guard loops.search_by(w => w.any(u => u.edge == k)) is Some(j) else {
      fail("Missing original loop")
    }
    loops[j].map(u => original.edges[u.edge].curve)
  } catch {
    _ => f.paths
  }
  Some({
    name: tag,
    radius,
    previous,
    previous_count,
    candidates,
    stock: body.mesh(density=48),
    build,
    preview: None,
    angle: "top",
  })
}

///|
fn Desk::rim_edit(
  d : Desk,
  r : RimReview,
  action : String,
  fields : Map[String, String],
) -> Unit raise {
  match action {
    "cancel" => d.pending = None
    "language" => d.zh = !d.zh
    "top" | "iso" | "front" | "right" => r.angle = action
    "preview-rim" | "preview-sharp" => {
      let (index, key) = if action == "preview-sharp" {
        (-1, None)
      } else {
        guard fields.get("rim") is Some(raw) else { fail("Choose a path") }
        let n = @string.parse_int(raw)
        guard r.candidates.get(n) is Some((key, _)) else {
          fail("Choose a path")
        }
        (n, Some(key))
      }
      let next = compile_model((r.build)(key))
      r.preview = Some((index, next))
    }
    "accept-rim" => {
      guard r.preview is Some((_, model)) else { fail("Preview a path first") }
      d.accept(model, d.selected)
      d.pending = None
    }
    _ => fail("Apply or discard the draft first")
  }
}

///|
fn RimReview::view(r : RimReview, index : Int32) -> @format.Viewport raise {
  let (eye, up) = camera_at(r.angle)
  let mesh = match r.preview {
    None => r.stock
    Some((_, model)) => model.parts[index].mesh
  }
  let fit = []
  for curves in [r.previous] + r.candidates.map(c => c.1) {
    for c in curves {
      for j in 0..<=32 {
        fit.push(c.at(j.to_double() / 32))
      }
    }
  }
  @format.viewport([(mesh, 0x477d87)], 896, 672, eye, up, handles=fit)
}
