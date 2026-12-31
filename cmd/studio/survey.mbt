///|
#derive(ToJson)
priv struct PairCheck {
  first : String
  second : String
  distance : @brep.Clearance
}

///|
fn Design::pairs(
  d : Design,
  poses : Map[String, @solid.Frame],
) -> Array[PairCheck] raise {
  let parts = d.parts.filter(p => !p.presentation)
  let bodies = parts.map(p => {
    if poses.get(p.id) is Some(f) {
      p.body.transform(f)
    } else {
      p.body
    }
  })
  let result = []
  for i, a in parts {
    for j in 0..<i {
      result.push(PairCheck::{
        first: parts[j].id,
        second: a.id,
        distance: bodies[j].clearance(bodies[i]),
      })
    }
  }
  result
}

///|
#derive(FromJson, ToJson)
priv struct Overlay {
  colors : Array[Int32]
  strokes : Array[(Vec, Vec)]
  zebra : Bool
}

///|
fn Design::survey(d : Design, request : Gauge) -> Finding raise {
  guard request is Survey(mode, axis, limit, samples) &&
    axis.length() > 0 &&
    limit.is_finite() &&
    mode >= 0 &&
    mode <= 7 &&
    samples > 0 &&
    samples <= 64 else {
    fail("Check the direction and sample count (1–64)")
  }
  let overlay : Overlay = { colors: [], strokes: [], zebra: mode == 4, }
  let mut unknown = 0
  let mut hits = 0
  let mut count = 0
  let mut low : Double? = None
  let data : Array[Json] = []
  let rows = []
  if mode == 6 {
    let pairs = d.pairs(Map([]))
    guard !pairs.is_empty() else { fail("Add a second part") }
    for pair in pairs {
      let result = pair.distance
      data.push(Json(pair))
      count += 1
      if result.gap_mm < low.unwrap_or(1.0e300) {
        low = Some(result.gap_mm)
        overlay.strokes.clear()
        overlay.strokes.push((result.first, result.second))
      }
      if result.gap_mm < limit || !(result.contact is Separated) {
        hits += 1
      }
    }
  } else {
    for part in d.parts {
      if mode == 5 && !part.presentation {
        let loops = part.body.section(axis.unit(), limit)
        data.push({ "part": part.id, "loops": Json(loops) })
        for contour in loops {
          count += 1
          for edge in contour.edges {
            let n = if edge.curve is Line(_, _) { 1 } else { 32 }
            for i in 0..<n {
              overlay.strokes.push(
                (
                  edge.curve.at(i.to_double() / n.to_double()),
                  edge.curve.at((i + 1).to_double() / n.to_double()),
                ),
              )
            }
          }
        }
      }
      if mode == 7 && !part.presentation {
        for i, edge in part.body.edges {
          count += 1
          let candidate = parting(part.body, part.id, edge, axis)
          data.push({ "part": part.id, "edge": i, "candidate": Json(candidate) })
          match candidate {
            None => unknown += 1
            Some(true) => {
              hits += 1
              let n = if edge.curve is Line(_, _) { 1 } else { 32 }
              for j in 0..<n {
                overlay.strokes.push(
                  (
                    edge.curve.at(j.to_double() / n.to_double()),
                    edge.curve.at((j + 1).to_double() / n.to_double()),
                  ),
                )
              }
            }
            _ => ()
          }
        }
      }
      if mode == 3 && !part.presentation {
        for edge in part.body.edges {
          let c = edge.curve
          for j in 0..<samples {
            let u = (j.to_double() + 0.5) / samples.to_double()
            let speed = c.derivative(u).length()
            if speed < 1.0e-8 {
              continue
            }
            let delta = c
              .derivative(u + 0.00001)
              .unit()
              .sub(c.derivative(u - 0.00001).unit())
              .scale(1.0 / (0.00002 * speed))
            let start = c.at(u)
            overlay.strokes.push((start, start.add(delta.scale(10))))
          }
        }
      }
      for i, _ in part.body.faces {
        if part.presentation || mode >= 4 {
          overlay.colors.push(part.rgb)
          continue
        }
        let m = part.view.mesh
        let start = part.view.starts[i]
        let n = part.view.starts[i + 1] - start
        let mut color = 0x67C3B0
        let probes : Array[Json] = []
        for k in 0..<n.min(samples).max(1) {
          count += 1
          let probe = try {
            let hint = if n == 0 {
              None
            } else {
              let (a, b, c) = m.triangles[start + k * n / n.min(samples)]
              Some(
                m.vertices[a]
                .add(m.vertices[b])
                .add(m.vertices[c])
                .scale(1.0 / 3),
              )
            }
            let key = part.body.bind(part.id, Face, i, hint?)
            Some(part.body.probe(part.id, key, axis))
          } catch {
            _ => None
          }
          probes.push(if probe is Some(row) { Json(row) } else { Json::null() })
          let reading = probe.bind(r => {
            match mode {
              0 => r.thickness_mm
              1 => Some(r.draft_degrees)
              2 =>
                match r.access {
                  ClearRay => Some(1.0)
                  Unknown => None
                  _ => Some(0.0)
                }
              _ => r.principal_abs_per_mm.map(x => x.1)
            }
          })
          if reading is Some(v) {
            low = Some(v.min(low.unwrap_or(v)))
            let review = match mode {
              2 => v == 0
              3 => v > limit
              _ => v < limit
            }
            if review {
              hits += 1
              color = 0xDE663C
            }
          } else {
            unknown += 1
            if color != 0xDE663C {
              color = 0x9DA8B6
            }
          }
        }
        overlay.colors.push(color)
        data.push({ "part": part.id, "face": i, "probes": Json(probes) })
      }
    }
  }
  if mode == 4 {
    rows.push(("Zebra", "斑马纹", ""))
  } else if mode == 5 {
    rows.push(("Loops", "截面环", count.to_string()))
  } else {
    rows.push(
      (
        if mode == 6 {
          "Pairs"
        } else {
          "Samples"
        },
        if mode == 6 {
          "零件对"
        } else {
          "采样"
        },
        count.to_string(),
      ),
    )
    rows.push(("Review", "复核", hits.to_string()))
    rows.push(("Unknown", "未知", unknown.to_string()))
    if mode != 2 && mode != 7 {
      let unit = match mode {
        1 => "°"
        3 => " /mm"
        _ => " mm"
      }
      rows.push(
        (
          "Minimum",
          "最小值",
          low.map(n => distance_text(n) + unit).unwrap_or("?"),
        ),
      )
    }
  }
  let evidence : Json = {
    "data": Json(data),
    "overlay": Json(overlay),
    "scope": if mode == 7 {
      "edge-midpoints"
    } else if mode == 6 {
      "all-pairs"
    } else if mode == 5 {
      "section"
    } else if mode == 4 {
      "display-only"
    } else {
      "face-samples"
    },
  }
  {
    request,
    rows,
    evidence,
    disposition: if hits > 0 {
      "review"
    } else if unknown > 0 {
      "unresolved"
    } else {
      "sample"
    },
    reused: false,
  }
}

///|
fn Studio::overlay(s : Studio) -> Overlay? {
  if s.review is Some(r) &&
    r.rims.get(r.index) is Some(m) &&
    m.witness is Some(q) {
    let colors = []
    for p in s.show().parts {
      for i, _ in p.body.faces {
        colors.push(
          if p.id == r.id && i + 1 == m.face {
            0xE37B36
          } else {
            p.rgb
          },
        )
      }
    }
    return Some({ colors, strokes: [(m.centre, q)], zebra: false, })
  }
  guard s.station is Some(a) else { return None }
  if a.op == Construct && s.draft is Some(d) {
    return a.work_preview(d) catch { _ => None }
  }
  let f = if a.op == SurveyModel && s.draft is Some(d) {
    d.findings.last()
  } else if a.op == Results {
    s.design.findings.get(a.index(0) catch { _ => -1 })
  } else {
    None
  }
  guard f is Some({ evidence: { "overlay": raw, .. }, .. }) else { return None }
  Some(@json.from_json(raw)) catch {
    _ => None
  }
}
