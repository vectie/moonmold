///|
#derive(FromJson, ToJson)
priv struct Bend {
  degrees : Double
  radius : Double
  k : Double
}

///|
#derive(FromJson)
priv struct Run {
  legs : Array[Double]
  bends : Array[Bend]
  width : Double
  thickness : Double
}

///|
// Recognize an unperforated extruded single bend. A returned STEP does
// not encode neutral-axis location, so the caller supplies K explicitly.
fn Part::recognize(p : Part, k : Double) -> Stock raise {
  let body = p.body
  let cylinders = body.faces.filter(f => f.surface is Cylinder(_, _))
  guard cylinders is [first, second] &&
    first.surface is Cylinder(f, r) &&
    second.surface is Cylinder(g, s) &&
    f.z.cross(g.z).length() < 1.0e-7 &&
    f.origin.sub(g.origin).cross(f.z).length() < 1.0e-6 &&
    k >= 0 &&
    k <= 1 else {
    fail("Choose a constant single bend and K from zero to one")
  }
  let thickness = (r - s).abs()
  let mut low = 1.0e100
  let mut high = -1.0e100
  for point in body.vertices {
    low = low.min(point.dot(f.z))
    high = high.max(point.dot(f.z))
  }
  let width = high - low
  guard thickness > 0 &&
    width > 0 &&
    body.vertices.all(a => {
      (a.dot(f.z) - low).abs() < 1.0e-6 || (a.dot(f.z) - high).abs() < 1.0e-6
    }) &&
    body.section(f.z, (low + high) / 2) is [profile] &&
    profile.edges.length() == 8 else {
    fail("Use a prismatic single bend")
  }
  let edges = profile.edges.map(e => e.curve)
  guard edges.search_by(c => {
      c is Arc(_, x, _, _) && (x.length() - r.min(s)).abs() < 1.0e-6
    })
    is Some(i) else {
    fail("No inner radius")
  }
  fn leg(j : Int32) -> Double raise {
    guard edges[(i + j) % 8] is Line(a, b) else {
      fail("Expected straight leg")
    }
    a.sub(b).length()
  }
  let a = leg(7)
  let b = leg(1)
  guard edges[i] is Arc(_, _, _, angle) &&
    edges[(i + 4) % 8] is Arc(_, _, _, other) &&
    (angle.abs() - other.abs()).abs() < 1.0e-7 &&
    (leg(2) - thickness).abs() < 1.0e-6 &&
    (leg(6) - thickness).abs() < 1.0e-6 &&
    (a - leg(5)).abs() < 1.0e-6 &&
    (b - leg(3)).abs() < 1.0e-6 else {
    fail("Check the sheet wall and end caps")
  }
  let expected = (a + b + (r + s) * 0.5 * angle.abs()) * width * thickness
  guard (p.volume - expected).abs() < expected * 1.0e-7 else {
    fail("Sheet has extra cuts or varying thickness")
  }
  Fold(
    a,
    b,
    width,
    thickness,
    angle.abs() * 180 / @math.PI,
    r.min(s),
    k,
    false,
    false,
  )
}

///|
fn Design::flat_review(
  d : Design,
  id : String,
  k : Double,
) -> (@scene.Paper, Json) raise {
  guard d.parts.search_by(q => q.id == id && !q.presentation) is Some(i) else {
    fail("Select a sheet part")
  }
  let steps = d.timeline.steps[:d.timeline.cursor]
    .to_owned()
    .filter(f => f.enabled && f.part == id)
  let authored = steps is [{ op: Formed(_), .. }]
  let recipe = if steps is [{ op: Formed(r), .. }] {
    r
  } else {
    d.parts[i].recognize(k)
  }
  let shape = recipe.compile(true, timeline=d.timeline).0
  let base = if shape is ["Cut", stock, _] { stock } else { shape }
  guard base is ["FoldedSheet", data, true] else {
    fail("Choose a folded sheet")
  }
  let run : Run = @json.from_json(data)
  let flat = compile(stock(shape, "blank"), None)
  let (lo, hi) = flat.bounds()
  let length = hi.x - lo.x
  let scale = (365.0 / length).min(164.0 / run.width)
  let paper = @scene.Paper::new()
  let lines = @scene.Linework::new([flat.parts[0].view], p => v(p.x, p.z, -p.y))
  paper.label(
    15,
    18,
    "DEVELOPMENT   " + id + "   /   REVIEW ONLY   x" + distance_text(scale),
    5,
  )
  let origin = v((lo.x + hi.x) / 2, (lo.z + hi.z) / 2, 0)
  paper.place(lines, v(210, 116, 0), origin, scale)
  let mut x = 0.0
  let rows : Array[Json] = []
  for j, bend in run.bends {
    x += run.legs[j]
    let allowance = (bend.radius + bend.k * run.thickness) *
      bend.degrees.abs() *
      @math.PI /
      180
    let station = x + allowance / 2
    let u = 210.0 + (station - origin.x) * scale
    let h = run.width * scale / 2
    for l in 0..<12 {
      let y = 116.0 - h + h * l.to_double() / 6
      paper.line(u, y, u, y + h / 12)
    }
    let name = "B" + (j + 1).to_string()
    paper.label(u, 111 - h, name, 3)
    paper.label(
      16,
      229 + j.to_double() * 11,
      name +
      "   X " +
      distance_text(station) +
      "   ANGLE " +
      distance_text(bend.degrees) +
      "   R " +
      distance_text(bend.radius) +
      "   K " +
      distance_text(bend.k) +
      "   BA " +
      distance_text(allowance),
      4,
    )
    rows.push({
      "bend": Json(bend),
      "centre_mm": station,
      "allowance_mm": allowance,
    })
    x += allowance
  }
  guard (x + run.legs.last().unwrap() - length).abs() < 1.0e-6 else {
    fail("Development does not match tangent lengths")
  }
  paper.label(
    16,
    214,
    "L " +
    distance_text(length) +
    "   W " +
    distance_text(run.width) +
    "   T " +
    distance_text(run.thickness),
    4,
  )
  if !authored {
    paper.label(
      16, 287, "INFERRED   /   LOCAL POSITIVE TURN   /   VERIFY HAND AND K", 4,
    )
  }
  (
    paper,
    {
      "part": id,
      "authority": "review-only",
      "authored": authored,
      "length_mm": length,
      "width_mm": run.width,
      "thickness_mm": run.thickness,
      "bends": Json(rows),
    },
  )
}

///|
fn Design::flat_files(
  d : Design,
  id : String,
  k : Double,
  dir : String,
) -> Unit raise {
  let (p, report) = d.flat_review(id, k)
  let files = [
    ("bends.json", report.stringify(indent=2)),
    ("flat.svg", p.svg()),
    ("flat.dxf", p.dxf()),
    ("flat.pdf", @scene.paper_pdf([p])),
  ]
  guard !@fs.path_exists(dir) else { fail("Choose a new folder") }
  @fs.create_dir(dir)
  for (name, data) in files {
    @fs.write_file(
      dir + "/" + name,
      @utf8.encode(data)[:],
      create_mode=CreateNew,
    )
  }
}
