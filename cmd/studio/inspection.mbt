///|
#derive(Eq, FromJson, ToJson)
priv enum Gauge {
  TravelLimit(Study)
  Survey(Int32, Vec, Double, Int32)
  Mass(String, Double)
  Distance(@brep.Reference, @brep.Reference)
  Local(@brep.Reference, Vec, Double, Double)
  Clearance(String, String)
  Stack(Array[@brep.Reference], Vec, Double, Double)
}

///|
fn Gauge::parts(g : Gauge) -> Array[String] {
  match g {
    TravelLimit(r) => [r.first, r.second]
    Survey(_, _, _, _) => []
    Mass(id, _) => [id]
    Clearance(a, b) => [a, b]
    Local(k, _, _, _) => [k.occurrence]
    Distance(a, b) => [a.occurrence, b.occurrence]
    Stack(keys, _, _, _) => keys.map(k => k.occurrence)
  }
}

///|
#derive(ToJson)
priv struct Finding {
  request : Gauge
  evidence : Json
  rows : Array[(String, String, String)]
  disposition : String
  reused : Bool
}

///|
fn Design::body(d : Design, id : String) -> @brep.Body raise {
  guard d.parts.search_by(p => p.id == id && !p.presentation) is Some(i) else {
    fail("Missing engineering part " + id)
  }
  d.parts[i].body
}

///|
fn Gauge::inspect(g : Gauge, d : Design) -> Finding raise {
  let rows = []
  let mut disposition = "measured"
  fn line(en : String, zh : String, value : Double, unit : String) {
    rows.push((en, zh, distance_text(value) + " " + unit))
  }
  let evidence : Json = match g {
    TravelLimit(r) => {
      let (status, data) = r.review(d)
      disposition = status
      if data is { "first_observed_input": Number(n, ..), .. } {
        line("Contact at", "接触位置", n, "")
      } else if data
        is { "distance_from_start": { "lower_mm": Number(n, ..), .. }, .. } {
        line("Gap bound", "间距下界", n, "mm")
      } else {
        rows.push(("Unresolved", "未解析", "?"))
      }
      data
    }
    Survey(_, _, _, _) => return d.survey(g)
    Mass(id, rho) => {
      guard rho > 0 && rho.is_finite() else { fail("Enter density in g/cm³") }
      let m = d.body(id).properties()
      let mass = m.volume_mm3 * rho / 1000
      line("Mass", "质量", mass, "g")
      line("Volume", "体积", m.volume_mm3, "mm³")
      line("Area", "表面积", m.area_mm2, "mm²")
      line("Center X", "重心 X", m.centroid_mm.x, "mm")
      line("Center Y", "重心 Y", m.centroid_mm.y, "mm")
      line("Center Z", "重心 Z", m.centroid_mm.z, "mm")
      {
        "mass_g": Json(mass),
        "density_g_cm3": Json(rho),
        "properties": Json(m),
      }
    }
    Distance(a, b) => {
      let p = d.datum(a)
      let q = d.datum(b)
      let delta = q.origin.sub(p.origin)
      let turn = @math.acos(p.z.dot(q.z).max(-1).min(1)) * 180 / @math.PI
      line("Datum gap", "基准间距", delta.length(), "mm")
      line("X", "X", delta.x, "mm")
      line("Y", "Y", delta.y, "mm")
      line("Z", "Z", delta.z, "mm")
      line("Axis angle", "轴夹角", turn, "°")
      {
        "from": Json(p),
        "to": Json(q),
        "distance_mm": Json(delta.length()),
        "axis_angle_deg": Json(turn),
      }
    }
    Local(k, pull, min_wall, min_angle) => {
      guard min_wall >= 0 && min_angle >= -90 && min_angle <= 90 else {
        fail("Check wall and draft limits")
      }
      let result = d.body(k.occurrence).probe(k.occurrence, k, pull)
      disposition = "sample"
      if result.thickness_mm is Some(w) {
        line("Wall", "壁厚", w, "mm")
        if w < min_wall {
          disposition = "review"
        }
      } else {
        disposition = "unresolved"
        rows.push(("Wall", "壁厚", "?"))
      }
      line("Draft", "拔模角", result.draft_degrees, "°")
      if result.draft_degrees < min_angle {
        disposition = "review"
      }
      if result.principal_abs_per_mm is Some((u, v)) {
        line("Curvature 1", "主曲率 1", u, "/mm")
        line("Curvature 2", "主曲率 2", v, "/mm")
      } else {
        rows.push(("Curvature", "曲率", "?"))
        disposition = "unresolved"
      }
      match result.access {
        Blocked(_, dist) => {
          line("Blocked at", "遮挡距离", dist, "mm")
          disposition = "review"
        }
        ClearRay => rows.push(("Clear ray", "射线无遮挡", "1"))
        FacingAway => {
          rows.push(("Faces away", "背向", "1"))
          disposition = "review"
        }
        Unknown => {
          rows.push(("Ray", "射线", "?"))
          disposition = "unresolved"
        }
      }
      { "coverage": "one-interior-point-and-ray", "probe": Json(result) }
    }
    Clearance(left, right) => {
      guard left != right else { fail("Choose distinct parts") }
      let c = d.body(left).clearance(d.body(right))
      line("Gap", "间隙", c.gap_mm, "mm")
      line("Overlap", "干涉体积", c.common_mm3, "mm³")
      disposition = match c.contact {
        Separated => "separated"
        Touching => "contact"
        Interference => "interference"
      }
      Json(c)
    }
    Stack(keys, axis, limit, tolerance) => {
      guard keys.length() >= 2 &&
        keys.length() % 2 == 0 &&
        tolerance >= 0 &&
        axis.length() > 0 else {
        fail("Pick ordered pairs and set an absolute tolerance")
      }
      let terms = []
      let dir = axis.unit()
      let mut nominal = 0.0
      for i in 0..<(keys.length() / 2) {
        let a = d.datum(keys[2 * i])
        let b = d.datum(keys[2 * i + 1])
        let n = b.origin.sub(a.origin).dot(dir)
        nominal += n
        terms.push(n)
      }
      let worst = terms.length().to_double() * tolerance
      let rss = terms.length().to_double().sqrt() * tolerance
      line("Nominal", "名义值", nominal, "mm")
      line("Worst min", "最小值", nominal - worst, "mm")
      line("Worst max", "最大值", nominal + worst, "mm")
      line("RSS", "均方根合成", rss, "mm")
      disposition = if nominal - worst < limit { "review" } else { "within" }
      {
        "terms_mm": Json(terms),
        "min_mm": Json(nominal - worst),
        "max_mm": Json(nominal + worst),
        "rss_mm": Json(rss),
        "rss_assumption": "independent equal-scale contributions",
      }
    }
  }
  { request: g, evidence, rows, disposition, reused: false, }
}

///|
fn Design::refresh(d : Design, old : Design?) -> Design {
  let checks = d.timeline.gauges.unwrap_or([])
  let findings = checks.map(g => {
    if !(g is (Survey(_, _, _, _) | TravelLimit(_))) &&
      old is Some(prior) &&
      d.revision is Some(rev) &&
      prior.findings.search_by(f => f.request == g) is Some(k) &&
      g
      .parts()
      .all(id => {
        guard d.parts.search_by(p => p.id == id) is Some(i) &&
          prior.parts.get(i) is Some(p) &&
          p.id == id &&
          d.parts[i].presentation == p.presentation else {
          return false
        }
        rev.part(i).2 catch {
          _ => false
        }
      }) {
      { ..prior.findings[k], reused: true, }
    } else {
      g.inspect(d) catch {
        err =>
          {
            request: g,
            evidence: { "error": err.to_string() },
            rows: [("Unresolved", "未解析", "?")],
            disposition: "unresolved",
            reused: false,
          }
      }
    }
  })
  { ..d, findings, }
}

///|
fn Design::inspection(d : Design) -> Json {
  {
    "schema": "vectie.moonmold.inspection.v1",
    "scene": d.source,
    "findings": Json(d.findings),
    "authority": "review-only",
  }
}
