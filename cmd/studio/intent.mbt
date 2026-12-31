///|
#derive(FromJson, ToJson)
priv enum Requirement {
  PinFit(Passage)
  Fasten(Fastening)
  EndMargin(String, Double)
  BoreSpacing(String, Double)
  Gap(String, String, Double)
  InBox(String, Vec, Vec)
  Linked(Destination, Destination)
  CompleteBores(String, Array[String], Int32)
  VolumeChange(String, String, Double, Double)
  PlanarWall(String, String, Double)
  RoundRadius(String, String, Double)
  PatternBoundary(String, String, Int32)
}

///|
fn span_mm(body : @brep.Body, k : Int32) -> Double {
  let (lo, hi) = body.bounds()
  let size = hi.sub(lo)
  [size.x, size.y, size.z][k]
}

///|
// Strip placements only after resolving dimensions. A joint or copy can
// share a parameter with the definition even when it is not yet buildable.
fn Timeline::definition_space(t : Timeline) -> Timeline {
  { ..t, instances: None, mates: None, groups: None, gauges: None, }
}

///|
// Measure each producer at its final feature, before any consumer is lowered.
// A cached number is only a display hint in a saved file.
fn Timeline::measured(input : Timeline, previous : Design?) -> Timeline raise {
  guard input.parameters is Some(table) else { return input }
  let mut t = input
  if table.rows.any(p => p.source is Extent(_, _, _)) {
    let at = Map([])
    for i, step in t.steps {
      if step.enabled {
        at[step.part] = i + 1
      }
    }
    let mut updated = table
    for cursor in 0..<=t.cursor {
      for p in table.rows {
        guard p.source is Extent(id, k, _) && at.get(id).unwrap_or(0) == cursor else {
          continue
        }
        let uses = table.downstream(p.name)
        for b in table.bindings {
          if !uses.contains(b.name) {
            continue
          }
          match b.target {
            FeatureField(part, key, _, _) | StockOffset(part, key, _) => {
              guard t.steps.search_by(f => f.id == key && f.part == part)
                is Some(j) &&
                j >= cursor else {
                fail(
                  p.name +
                  " · measured feature depends on its result or a later producer · " +
                  id +
                  " → " +
                  part +
                  " / " +
                  key +
                  " via " +
                  b.name,
                )
              }
            }
            SketchRule(_, _) =>
              fail(p.name + " · use an upstream sketch dimension")
            _ => ()
          }
        }
        let before = Timeline::{ ..input, parameters: Some(updated), cursor, }
          .resolve_parameters(None)
          .definition_space()
        let d = evaluate(before, before.source(), None)
        let n = span_mm(d.body(id), k)
        updated = updated.assign({ ..p, source: Extent(id, k, n), })
      }
    }
    t = { ..input, parameters: Some(updated), }
  }
  let result = t.resolve_parameters(previous)
  let values = result.table().values()
  for p in result.table().rows {
    if p.source is (AtLeast(a, b) | AtMost(a, b)) && values[p.name] < -1.0e-9 {
      fail(
        p.name +
        " · " +
        a +
        " " +
        values[a].to_string() +
        (if p.source is AtLeast(_, _) { " < " } else { " > " }) +
        b +
        " " +
        values[b].to_string() +
        " · adjust " +
        a +
        " or " +
        b,
      )
    }
  }
  result
}

///|
fn Design::validate_fit(d : Design) -> Unit raise {
  for req in d.timeline.requirements.unwrap_or([]) {
    match req {
      PinFit(p) => d.passage(p).check()
      Fasten(j) => {
        let (ok, report) = d.fastening(j)
        guard ok else { fail("Fastener review · " + report.stringify()) }
      }
      EndMargin(id, mm) | BoreSpacing(id, mm) => {
        let edge = req is EndMargin(_, _)
        let rows = d.rims(id)
        guard mm >= 0 && !rows.is_empty() else {
          fail("Select plain bores and a nonnegative margin")
        }
        for m in rows {
          let label = if edge { "end margin" } else { "bore spacing" }
          guard (if edge { m.edge_mm } else { m.web_mm }) is Some(n) else {
            fail(id + " / " + m.copy_key + " · unresolved " + label)
          }
          guard n + 1.0e-9 >= mm else {
            fail(
              id +
              " / " +
              m.copy_key +
              " · " +
              label +
              " " +
              n.to_string() +
              " < " +
              mm.to_string() +
              " mm",
            )
          }
        }
      }
      PlanarWall(id, key, mm) => check_planar_wall(d.body(id), key, mm)
      RoundRadius(id, key, mm) => check_round_radius(d.body(id), key, mm)
      PatternBoundary(id, key, n) => {
        let copies = d
          .effects()
          .filter(e => {
            e.part == id &&
            e.feature == key &&
            e.copy_key.has_prefix(key + "-copy-")
          })
        guard n > 0 &&
          copies.length() == n &&
          copies.all(e => !e.faces.is_empty()) else {
          fail(id + " / " + key + " · missing pattern boundary")
        }
      }
      CompleteBores(id, features, n) => {
        let rows = d
          .effects()
          .filter(e => e.part == id && features.contains(e.feature))
        guard n > 0 &&
          rows.length() == n &&
          features.all(k => rows.any(e => e.feature == k)) &&
          rows.all(e => e.status == "complete") else {
          let issues = rows
            .filter(e => e.review())
            .map(e => e.copy_key + " " + e.status)
          fail(
            id +
            " · expected " +
            n.to_string() +
            " complete bores · " +
            issues.join(", "),
          )
        }
      }
      VolumeChange(id, key, lo, hi) => {
        guard d.lowered.get((id, key)) is Some(entry) else {
          fail("Missing feature " + id + " / " + key)
        }
        fn volume(shape : Json) -> Double raise {
          if shape is Null {
            return 0
          }
          evaluate(d.timeline, stock(shape, id), None).parts[0].volume
        }
        let change = volume(entry.output) - volume(entry.input)
        guard change >= lo && change <= hi else {
          fail(
            id +
            " / " +
            key +
            " · material change " +
            change.to_string() +
            " mm³",
          )
        }
      }
      Gap(a, b, min) => {
        let result = d.body(a).clearance(d.body(b))
        guard a != b &&
          min >= 0 &&
          result.contact != Interference &&
          result.gap_mm + 1.0e-8 >= min else {
          fail(
            a +
            " / " +
            b +
            " · require " +
            min.to_string() +
            " mm clearance, measured " +
            distance_text(result.gap_mm) +
            " mm. Adjust placement or dimensions.",
          )
        }
      }
      InBox(id, lo, hi) => {
        let (a, b) = d.body(id).bounds()
        guard a.x >= lo.x &&
          a.y >= lo.y &&
          a.z >= lo.z &&
          b.x <= hi.x &&
          b.y <= hi.y &&
          b.z <= hi.z else {
          fail(id + " · outside design envelope")
        }
      }
      Linked(a, b) => {
        let bindings = d.timeline.table().bindings
        guard bindings.search_by(v => v.target == a) is Some(i) &&
          bindings.any(v => v.target == b && v.name == bindings[i].name) else {
          fail(
            "Link " +
            Json(a).stringify() +
            " and " +
            Json(b).stringify() +
            " to one parameter",
          )
        }
      }
    }
  }
}

///|
fn Design::intent_report(d : Design) -> Json raise {
  let t = d.timeline
  let table = t.table()
  let values = table.values()
  let unlinked = t
    .sites()
    .filter(s => !table.bindings.any(b => b.target == s.target))
    .map(s => s.label)
  let limits : Array[Json] = []
  for p in table.rows {
    if p.source is (AtLeast(_, _) | AtMost(_, _)) {
      limits.push({
        "name": p.name,
        "margin": values[p.name],
        "unit": Json(p.unit),
      })
    }
  }
  let blockers = d.findings.filter(f => {
    ["interference", "unresolved", "review"].contains(f.disposition)
  })
  let effects = d.effects()
  let review = effects.filter(e => e.review())
  {
    "schema": "vectie.moonmold.intent.v1",
    "configuration": t.scope_report(),
    "fasteners": Json(
      t.requirements
      .unwrap_or([])
      .filter_map(req => if req is Fasten(j) { Some(j) } else { None })
      .map(j => d.fastening(j).1),
    ),
    "built": true,
    "limits": Json(limits),
    "requirements": Json(t.requirements.unwrap_or([])),
    "passages": Json(
      t.requirements
      .unwrap_or([])
      .filter_map(req => if req is PinFit(p) { Some(p) } else { None })
      .map(p => d.passage(p)),
    ),
    "independent_sites": Json(unlinked),
    "effects": Json(effects),
    "bore_margins": Json(
      d.parts
      .filter(p => !p.presentation)
      .map(p => d.rims(p.id, all=effects))
      .flatten(),
    ),
    "checks_for_review": Json(
      blockers.map(f => Json(f.request)) + review.map(e => Json(e)),
    ),
    "status": if !blockers.is_empty() || !review.is_empty() {
      "review"
    } else if t.cursor < t.steps.length() {
      "partial"
    } else {
      "evaluated"
    },
    "manufacturing_authority": false,
  }
}
