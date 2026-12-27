///|
// Review projections show actual trim edges. All annotations refer to
// world coordinates, including translated components.
fn drawing(
  b : @brep.Body,
  id : String,
  annotations~ : Array[String] = [],
) -> String {
  let (low, high) = b.bounds()
  let span = high.sub(low)
  let scale = (480.0 / span.x).min(440.0 / (span.y + span.z))
  let rows = [
    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 920 680'>",
    "<rect width='100%' height='100%' fill='white'/>",
    "<g font-family='monospace' font-size='15' fill='#182832'>",
    "<text x='32' y='38'>\{id} · mm · WORLD XY / XZ · ALL TRIMS</text>",
    "<text x='60' y='76'>X \{span.x} × Y \{span.y} × Z \{span.z}</text>",
    "<g fill='none' stroke='#182832' stroke-width='1.25'>",
  ]
  let notes = annotations.copy()
  for edge in b.edges {
    let c = edge.curve
    let n = match c {
      Line(_, _) => 1
      _ => 64
    }
    for top in [true, false] {
      let points = []
      for i in 0..<=n {
        let p = c.at(i.to_double() / n.to_double())
        let x = 60.0 + (p.x - low.x) * scale
        let y = if top {
          104.0 + (high.y - p.y) * scale
        } else {
          170.0 + (span.y + high.z - p.z) * scale
        }
        points.push("\{x},\{y}")
      }
      rows.push("<polyline points='\{points.join(" ")}'/>")
    }
    if c is Arc(o, x, y, a) &&
      (a - @math.PI).abs() < 1.0e-8 &&
      (x.length() - y.length()).abs() < 1.0e-9 &&
      x.dot(y).abs() < 1.0e-9 &&
      x.z.abs() < 1.0e-8 &&
      y.z.abs() < 1.0e-8 {
      let text = "Ø\{2.0*x.length()}   X \{o.x}   Y \{o.y}"
      if !notes.contains(text) {
        notes.push(text)
      }
    }
  }
  rows.push("</g>")
  for i, note in notes {
    rows.push("<text x='36' y='\{650+i*24}'>\{note}</text>")
  }
  rows[0] = "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 920 \{680+notes.length()*24}'>"
  rows.push("</g></svg>")
  rows.join("\n")
}

///|
fn topology_file(body : @brep.Body, id : String) -> Json {
  {
    "schema": "vectie.moonmold.brep.v1",
    "occurrence": id,
    "units": "mm",
    "boundary": Json(body),
    "references": Json(body.catalog(id)),
  }
}

///|
// Store measured witnesses separately from the editable model. The
// complete p-curves are evaluated from the shared edge on demand.
fn trim_report(body : @brep.Body, id : String) -> Json? raise {
  let rows : Array[Json] = []
  for i, e in body.edges {
    if !e.faces.any(j => body.faces[j].surface is Spline(_)) {
      continue
    }
    let n = match e.curve {
      Trace(p) => p.length() / 3 * 4
      _ => 8
    }
    let mut peak = body.trim_sample(i, 0)
    for k in 1..<=n {
      let sample = body.trim_sample(i, k.to_double() / n.to_double())
      if sample.residual_mm > peak.residual_mm {
        peak = sample
      }
    }
    rows.push({
      "edge": i,
      "faces": Json(e.faces),
      "samples": n + 1,
      "midpoint": Json(body.trim_sample(i, 0.5)),
      "worst_sample": Json(peak),
    })
  }
  if rows.is_empty() {
    return None
  }
  Some({
    "schema": "vectie.moonmold.trim-evidence.v1",
    "occurrence": id,
    "units": "mm",
    "edges": Json::array(rows),
  })
}

///|
/// Compile eligible engineering occurrences to analytic STEP and local views.
///
/// ```mbt check
/// test {
///   let exchange : (String, String) -> Unit raise = @scene.export_exchange
///   ignore(exchange)
/// }
/// ```
pub fn export_exchange(input : String, output : String) -> Unit raise {
  let text = @fs.read_file_to_string(input)
  let scene = decode_scene(text)
  let (parts, bodies) = exchange_geometry(scene)
  let properties = bodies.map(b => b.properties())
  let step = encode_step(parts, bodies)
  let details = workshop(parts, bodies)
  prepare_directory(output)
  if details.report is Some(report) {
    @fs.write_string_to_file(
      output + "/workshop.json",
      report.stringify(indent=2),
    )
    for (name, pattern) in details.patterns {
      @fs.write_string_to_file(output + "/" + name, pattern)
    }
  }
  @fs.write_string_to_file(output + "/model.scene.json", text)
  @fs.write_string_to_file(output + "/model.step", step)
  let objects : Array[Json] = []
  for i, part in parts {
    let name = "part-\{i}.svg"
    let body = bodies[i]
    @fs.write_string_to_file(
      output + "/" + name,
      drawing(body, part.id, annotations=details.labels[i]),
    )
    let file = "part-" + i.to_string() + ".brep.json"
    @fs.write_string_to_file(
      output + "/" + file,
      topology_file(body, part.id).stringify(),
    )
    if trim_report(body, part.id) is Some(report) {
      @fs.write_string_to_file(
        output + "/part-" + i.to_string() + ".trims.json",
        report.stringify(),
      )
    }
    objects.push({
      "id": part.id,
      "drawing": name,
      "material": part.material,
      "boundary": file,
      "volume_mm3": properties[i].volume_mm3,
      "properties": Json(properties[i]),
    })
  }
  let report : Json = {
    "schema": "vectie.moonmold.exchange.v2",
    "source": "model.scene.json",
    "step": "model.step",
    "units": "mm",
    "coordinate_frame": scene.coordinate_frame,
    "objects": Json::array(objects),
    "simulation_evidence": false,
    "construction_release": false,
  }
  @fs.write_string_to_file(
    output + "/exchange.json",
    report.stringify(indent=2),
  )
}

///|
fn exchange_geometry(
  scene : Scene,
) -> (Array[Component], Array[@brep.Body]) raise {
  let parts = scene.objects.filter(o => !o.presentation_only)
  let p = Program::new()
  let roots = parts.map(o => p.lower(o.shape, o.id, 0))
  (parts, p.boundaries(roots))
}

///|
/// Generate a Part 21 file from the same analytic bodies as export_exchange.
pub fn step_text(text : String) -> String raise {
  let scene = decode_scene(text)
  let (parts, bodies) = exchange_geometry(scene)
  for b in bodies {
    ignore(b.properties())
  }
  encode_step(parts, bodies)
}
