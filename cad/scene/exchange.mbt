///|
// Orthographic part views, dimensioned in local coordinates. Only validated
// component ids and numeric values are interpolated into the drawing.
fn Boundary::drawing(b : Boundary, id : String) -> String {
  let (w, d, x, y, label) = match b.rim {
    Rectangle(w, d) => (w, d, 0.0, 0.0, "\{w} × \{d}")
    Disk(c) => (2 * c.r, 2 * c.r, c.r, c.r, "Ø\{2.0*c.r}")
  }
  let h = b.height
  let scale = (480.0 / w).min(440.0 / (d + h))
  let left = 60.0 + (480.0 - w * scale) / 2
  let base = 90.0 + d * scale
  let front = base + 76
  let width = w * scale
  let rows = [
    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 900 \{640+b.bores.length()*26}'>",
    "<rect width='100%' height='100%' fill='white'/>",
    "<g font-family='monospace' font-size='15' fill='#182832'>",
    "<text x='36' y='36'>\{id} · mm · LOCAL XY / XZ</text>",
    "<text x='60' y='72'>\{label}</text>",
    "<text x='60' y='\{front-16}'>HEIGHT \{h}</text>",
    "<g fill='none' stroke='#182832' stroke-width='1.6'>",
    "<rect x='\{left}' y='\{front}' width='\{width}' height='\{h*scale}'/>",
  ]
  fn circle(c : Circle) {
    rows.push(
      "<circle cx='\{left+(x+c.x)*scale}' cy='\{base-(y+c.y)*scale}' r='\{c.r*scale}'/>",
    )
  }
  match b.rim {
    Disk(c) => circle(c)
    Rectangle(_, _) =>
      rows.push(
        "<rect x='\{left}' y='90' width='\{width}' height='\{d*scale}'/>",
      )
  }
  for c in b.bores {
    circle(c)
    for pos in [c.x - c.r, c.x + c.r] {
      rows.push(
        "<path d='M\{left+(x+pos)*scale} \{front}v\{h*scale}' stroke-dasharray='5 4'/>",
      )
    }
  }
  rows.push("</g>")
  if !b.bores.is_empty() {
    rows.push("<text x='36' y='628'>THRU · X / Y FROM LOCAL ORIGIN</text>")
    for i, c in b.bores {
      rows.push(
        "<text x='36' y='\{654+i*26}'>\{i+1}   Ø\{2.0*c.r}   X \{c.x}   Y \{c.y}</text>",
      )
    }
  }
  rows.push("</g></svg>")
  rows.join("\n")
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
  let parts = scene.objects.filter(o => !o.presentation_only)
  let p = Program::new()
  let roots = parts.map(o => p.lower(o.shape, o.id, 0))
  let bodies = p.boundaries(roots)
  let step = encode_step(parts, bodies)
  prepare_directory(output)
  @fs.write_string_to_file(output + "/model.scene.json", text)
  @fs.write_string_to_file(output + "/model.step", step)
  let objects : Array[Json] = []
  for i, part in parts {
    let name = "part-\{i}.svg"
    let body = bodies[i]
    @fs.write_string_to_file(output + "/" + name, body.drawing(part.id))
    objects.push({
      "id": part.id,
      "drawing": name,
      "material": part.material,
      "part_frame": Json(body.frame),
      "volume_mm3": body.volume(),
      "through_holes": body.bores.length(),
    })
  }
  let report : Json = {
    "schema": "vectie.moonmold.exchange.v1",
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
