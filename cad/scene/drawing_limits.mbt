///|
// Names describe both the measurement and its owner. A diameter cannot
// silently inherit the allowance of a length with the same label.
#derive(FromJson, ToJson)
priv struct DrawingTolerance {
  object : String
  dimension : String
  lower_mm : Double
  upper_mm : Double
}

///|
pub struct DrawingMeasure {
  dimension : String
  nominal_mm : Double
}

///|
fn dimension_key(r : Reading) -> String {
  let kind = match r.source {
    Diameter(_, _) => "Diameter"
    Length(_, _) => "Length"
    Distance(_, _, _, _) => "Distance"
  }
  kind + ":" + r.name
}

///|
fn drawing_measures(
  body : @brep.Body,
  dims : Array[Reading],
) -> Array[DrawingMeasure] {
  let (lo, hi) = body.bounds()
  let span = hi.sub(lo)
  let rows : Array[DrawingMeasure] = [
    { dimension: "X", nominal_mm: span.x, },
    { dimension: "Y", nominal_mm: span.y, },
    { dimension: "Z", nominal_mm: span.z, },
  ]
  for r in dims {
    rows.push({ dimension: dimension_key(r), nominal_mm: r.mm, })
  }
  rows
}

///|
fn read_deviations(value : Json) -> Array[DrawingTolerance] raise {
  let rows : Array[DrawingTolerance] = @json.from_json(value)
  guard Json(rows) == value else { fail("Unexpected tolerance fields") }
  let seen = Map([])
  for t in rows {
    let key = (t.object, t.dimension)
    let valid = match t.dimension {
      "X" | "Y" | "Z" => true
      _ =>
        t.dimension.split_once(":")
        is Some(("Diameter" | "Length" | "Distance", name)) &&
        valid_id(name.to_owned())
    }
    guard valid_id(t.object) &&
      valid &&
      !seen.contains(key) &&
      t.lower_mm.is_finite() &&
      t.upper_mm.is_finite() &&
      t.lower_mm < t.upper_mm else {
      fail("Invalid drawing tolerance")
    }
    seen[key] = true
  }
  rows
}

///|
fn DrawingTolerance::resolve(
  t : DrawingTolerance,
  measures : Array[DrawingMeasure],
) -> DrawingMeasure? {
  measures.search_by(m => m.dimension == t.dimension).map(i => measures[i])
}

///|
/// Format a model reading in millimetres, preserving small deviations.
pub fn limit_text(x : Double) -> String {
  // Drop round-off from additions without rounding a fine allowance to zero.
  let rounded = (x * 1000000).round() / 1000000
  if (x - rounded).abs() <= x.abs() * 1.0e-14 {
    rounded.to_string()
  } else {
    x.to_string()
  }
}

///|
fn deviation_text(x : Double) -> String {
  (if x > 0 { "+" } else { "" }) + limit_text(x)
}

///|
fn DrawingPlan::limit_tables(
  plan : DrawingPlan,
  part : Component,
  measures : Array[DrawingMeasure],
  limits : Array[DrawingTolerance],
  sheets : Array[Sheet],
) -> Array[Json] raise {
  let rows : Array[Json] = []
  for page in 0..<((limits.length() + 9) / 10) {
    let sheet = plan.sheet(
      "Dimension limits   /   " + short_label(part.id, 50),
      short_label(part.material, 40),
    )
    for
      (x, title) in [
        (18.0, "REF"),
        (48, "NOMINAL"),
        (118, "LOWER DEV."),
        (188, "UPPER DEV."),
        (258, "MINIMUM"),
        (328, "MAXIMUM"),
      ] {
      sheet.label(x, 42, title, 3.6, Measure)
    }
    sheet.line(18, 46, 402, 46, Border)
    for i in (page * 10)..<((page + 1) * 10).min(limits.length()) {
      let t = limits[i]
      guard t.resolve(measures) is Some(m) else { fail("Unresolved tolerance") }
      let nominal = m.nominal_mm
      let low = nominal + t.lower_mm
      let high = nominal + t.upper_mm
      guard low >= 0 && high.is_finite() && low < high else {
        fail("Invalid dimension limits")
      }
      let y = 54.0 + (i % 10).to_double() * 18
      let tag = "T" + (i + 1).to_string()
      sheet.label(18, y, tag, 3.6, Measure)
      let caption = if t.dimension.length() == 1 {
        "OVERALL " + t.dimension
      } else {
        t.dimension
      }
      sheet.label(48, y, caption, 3.2, Border)
      for
        (x, value) in [
          (48.0, limit_text(nominal)),
          (118, deviation_text(t.lower_mm)),
          (188, deviation_text(t.upper_mm)),
          (258, limit_text(low)),
          (328, limit_text(high)),
        ] {
        sheet.label(x, y + 7, value, 3.5, Object)
      }
      sheet.line(18, y + 10, 402, y + 10, Guide)
      rows.push({
        "dimension": t.dimension,
        "ref": tag,
        "page": sheets.length() + 1,
        "nominal_mm": nominal,
        "lower_mm": t.lower_mm,
        "upper_mm": t.upper_mm,
        "minimum_mm": low,
        "maximum_mm": high,
      })
    }
    sheet.label(
      18,
      243,
      "REVIEW ONLY   /   Signed deviations in mm from the current model",
      3.2,
      Border,
    )
    sheets.push(sheet)
  }
  rows
}
