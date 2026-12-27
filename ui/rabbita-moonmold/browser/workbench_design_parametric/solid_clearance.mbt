///|
// Cache a local analytic boundary by the regenerated shape, never by
// occurrence id alone. Placement and driven shapes can both change.
priv struct SolidQuery {
  shapes : Map[String, (Json, @brep.Body)]
}

///|
fn SolidQuery::new() -> SolidQuery {
  { shapes: Map([]), }
}

///|
fn SolidQuery::world(cache : SolidQuery, c : Component) -> @brep.Body raise {
  let shape = c.shape()
  let body = match cache.shapes.get(c.id) {
    Some((prior, b)) if prior == shape => b
    _ => {
      let b = @scene.boundary(shape)
      cache.shapes[c.id] = (shape, b)
      b
    }
  }
  body.transform(c.pose.native_frame())
}

///|
priv struct SolidPair {
  a : Component
  b : Component
  result : @brep.Clearance?
}

///|
fn SolidQuery::pairs(
  cache : SolidQuery,
  parts : Array[Component],
  moving : Map[String, Bool]?,
) -> Array[SolidPair] {
  let bodies = parts.map(c => Some(cache.world(c)) catch { _ => None })
  let pairs = []
  for i, a in parts {
    for j in 0..<i {
      let b = parts[j]
      if moving is Some(group) && group.contains(a.id) == group.contains(b.id) {
        continue
      }
      let result = if bodies[i] is Some(x) && bodies[j] is Some(y) {
        Some(x.clearance(y)) catch {
          _ => None
        }
      } else {
        None
      }
      pairs.push(SolidPair::{ a, b, result, })
    }
  }
  pairs
}

///|
fn SolidPair::label(pair : SolidPair) -> String {
  pair.a.name + " ↔ " + pair.b.name
}

///|
fn mm_value(n : Double) -> String {
  if n > 0 && n < 0.0005 {
    "<0.001"
  } else {
    snap(n).to_string()
  }
}

///|
fn SolidPair::summary(pair : SolidPair) -> String {
  guard pair.result is Some(r) else { return l("Unresolved", "未能判定") }
  match r.contact {
    Separated => l("Gap ", "间隙 ") + mm_value(r.gap_mm) + " mm"
    Touching => l("Touching", "接触")
    Interference =>
      l("Interference ", "干涉 ") + mm_value(r.common_mm3) + " mm³"
  }
}

///|
fn SolidPair::detail(pair : SolidPair) -> String {
  fn point(p : @solid.Vec) -> String {
    "(" + [p.x, p.y, p.z].map(n => snap(n).to_string()).join(", ") + ")"
  }
  let header = pair.label() + " · " + pair.summary()
  guard pair.result is Some(r) else { return header }
  header +
  "\n" +
  point(r.first) +
  (if r.contact is Separated { " → " + point(r.second) } else { "" }) +
  " mm"
}

///|
fn SolidQuery::solid_report(
  query : SolidQuery,
  parts : Array[Component],
  preview~ : Bool,
) -> String {
  let pairs = query.pairs(parts, None)
  if pairs.is_empty() {
    return l(
      "Add another part to measure clearance.", "请添加另一个零件以测量间隙。",
    )
  }
  pairs.sort_by(fn(a, b) {
    fn rank(pair : SolidPair) -> Double {
      guard pair.result is Some(r) else { return -1 }
      if r.contact is Interference {
        -2 - r.common_mm3
      } else {
        r.gap_mm
      }
    }
    rank(a).compare(rank(b))
  })
  (if preview {
    l("Mate preview · world coordinates", "配合预览 · 世界坐标")
  } else {
    l("Current pose · world coordinates", "当前姿态 · 世界坐标")
  }) +
  "\n" +
  pairs.map(p => p.detail()).join("\n")
}
