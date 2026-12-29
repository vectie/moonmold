///|
// A table operates on named producers. No source paths, expressions
// or runtime selectors are part of this contract.
#derive(ToJson, FromJson)
priv enum Setting {
  Width(Double)
  Depth(Double)
  Height(Double)
  Diameter(Double)
  Thickness(Double)
  Floor(Double)
  Twist(Double)
  PathConstraint(Int32, Double)
  SectionConstraint(Double, Int32, Double)
  LinkScale(Int32, Double)
  LinkOffset(Int32, Double)
  LinkAngle(Int32, Double)
  RadiusProfile(Array[(Double, Double)])
  Suppress
}

///|
#derive(ToJson, FromJson)
priv struct Override {
  object : String
  feature : String
  setting : Setting
}

///|
#derive(ToJson, FromJson)
priv struct Configuration {
  id : String
  changes : Array[Override]
}

///|
#derive(ToJson, FromJson)
priv struct Table[T] {
  schema : String
  source : T
  variants : Array[Configuration]
}

///|
fn Form::configured(
  form : Form,
  changes : Array[Override],
  inspect? : (String, Form, Bool) -> Unit,
) -> Form raise {
  let used = Array::make(changes.length(), false)
  fn apply(id : String, original : Form, world : Bool) -> Form raise {
    if original is Stations(samples, child) {
      return Stations(samples, apply(id, child, world))
    }
    if original is (Passages(outer, holes) | IndependentPassages(outer, holes)) {
      guard !(outer is (Passages(_, _) | IndependentPassages(_, _))) &&
        !holes.any(h => h.1 is (Passages(_, _) | IndependentPassages(_, _))) else {
        fail("Use one material region")
      }
      let world = outer.through_guides() is Some(_)
      let shell = apply(id, outer, true)
      let inner = holes.map(h => (h.0, apply(id + ":" + h.0, h.1, world)))
      return if original is Passages(_, _) {
        Passages(shell, inner)
      } else {
        IndependentPassages(shell, inner)
      }
    }
    if inspect is Some(f) {
      f(id, original, world)
    }
    let mut stop = None
    let mut next = match original {
      Blind(limit, child) => {
        stop = Some(limit)
        child
      }
      _ => original
    }
    for i, c in changes {
      if c.feature != id {
        continue
      }
      guard !used[i] else { fail("Ambiguous producer " + id) }
      used[i] = true
      if c.setting is Floor(t) && stop is Some(limit) {
        stop = Some({ ..limit, station: t, })
        continue
      }
      if next is Coupled(plans, links, child) {
        match c.setting {
          LinkScale(n, d) | LinkOffset(n, d) | LinkAngle(n, d) => {
            guard n > 0 &&
              links.get(n - 1) is Some(link) &&
              (link.metric is Turn) == (c.setting is LinkAngle(_, _)) else {
              fail("Unknown section link dimension")
            }
            let edited = links.copy()
            edited[n - 1] = if c.setting is LinkScale(_, _) {
              { ..link, scale: d, }
            } else {
              { ..link, offset: d, }
            }
            next = Coupled(plans, edited, child)
            continue
          }
          _ => ()
        }
      }
      let (plans, target) = match next {
        Sectioned(p, f) | Coupled(p, _, f) => (p, f)
        f => ([], f)
      }
      if c.setting is SectionConstraint(t, n, d) {
        guard plans.search_by(p => p.station == t) is Some(k) &&
          n > 0 &&
          plans[k].rules.get(n - 1) is Some(r) &&
          r.dimension() else {
          fail("Unknown section dimension")
        }
        let edited = plans.copy()
        let rules = plans[k].rules.copy()
        rules[n - 1] = { ..r, value: d, }
        edited[k] = { ..plans[k], rules, }
        next = if next is Coupled(_, links, _) {
          Coupled(edited, links, target)
        } else {
          Sectioned(edited, target)
        }
        continue
      }
      let result : Form = match (target, c.setting) {
        (Box(_, y, z), Width(x)) => Box(x, y, z)
        (Box(x, _, z), Depth(y)) => Box(x, y, z)
        (Box(x, y, _), Height(z)) => Box(x, y, z)
        (Rounded(_, y, z, r, n), Width(x)) => Rounded(x, y, z, r, n)
        (Rounded(x, _, z, r, n), Depth(y)) => Rounded(x, y, z, r, n)
        (Rounded(x, y, _, r, n), Height(z)) => Rounded(x, y, z, r, n)
        (Cylinder(a, b, _, n), Height(z)) => Cylinder(a, b, z, n)
        (Cylinder(a, b, h, n), Diameter(d)) if a == b => Cylinder(d, d, h, n)
        (Extrude(edges, _), Height(z)) => Extrude(edges, z)
        (Thicken(s, _), Thickness(d)) => Thicken(s, d)
        (FoldedSheet(b, flat), Thickness(t)) =>
          FoldedSheet({ ..b, thickness: t, }, flat)
        (Freeform(NormalSkin(s, _, tol)), Thickness(d)) =>
          Freeform(NormalSkin(s, d, tol))
        (Freeform(SheetSkin(s, _, tol)), Thickness(d)) =>
          Freeform(SheetSkin(s, d, tol))
        (Freeform(Spine(ts, r, p, x, _, tol)), Twist(a)) =>
          Freeform(Spine(ts, r, p, x, a, tol))
        (Freeform(GuidedSpine(ts, r, guides, p, x, _, tol)), Twist(a)) =>
          Freeform(GuidedSpine(ts, r, guides, p, x, a, tol))
        (SpatialSweep(plan, ts, r, x, _, tol), Twist(a)) =>
          SpatialSweep(plan, ts, r, x, a, tol)
        (SpatialSweep(plan, ts, r, x, angle, tol), PathConstraint(n, d)) => {
          let rules = plan.rules.copy()
          guard n >= 1 && n <= rules.length() else {
            fail("Unknown path constraint")
          }
          rules[n - 1] = rules[n - 1].with_value(d)
          SpatialSweep({ ..plan, rules, }, ts, r, x, angle, tol)
        }
        (Finish(k, r, Shell(_), stock), Thickness(d)) =>
          Finish(k, r, Shell(d), stock)
        (Finish(k, r, Openings(picks, _), stock), Thickness(d)) =>
          Finish(k, r, Openings(picks, d), stock)
        (Finish(k, r, ThroughShell(q, _, tol), stock), Thickness(d)) =>
          Finish(k, r, ThroughShell(q, d, tol), stock)
        (
          Finish(k, r, VariableRound(_, _) | RadiusLaw(_), stock),
          RadiusProfile(rows),
        ) => Finish(k, r, RadiusLaw(rows), stock)
        (
          Direct(k, r, VaryRadius(_, _, _), stock),
          RadiusProfile([(a, x), (b, y), (c, z)]),
        ) if a == 0 && b == 0.5 && c == 1 =>
          Direct(k, r, VaryRadius(x, y, z), stock)
        (Direct(k, r, op, stock), RadiusProfile(rows)) if op
          is VaryRadius(_, _, _) => {
          // A direct triple cannot represent other stations. Use the
          // same part-local operand as Part::edit, retaining the witness.
          let (edge, _) = op.for_part(r)
          Finish(k, edge, RadiusLaw(rows), stock)
        }
        (Direct(k, r, Hollow(_, q), stock), Thickness(d)) =>
          Direct(k, r, Hollow(d, q), stock)
        (Direct(k, r, Drill(h), stock), Diameter(d)) =>
          Direct(k, r, Drill({ ..h, diameter: d, }), stock)
        (Direct(k, r, Drill(h), stock), Depth(d)) =>
          Direct(k, r, Drill({ ..h, depth: Some(d), }), stock)
        (Direct(_, _, _, stock) | Finish(_, _, _, stock), Suppress) => stock
        _ => fail("Wrong setting for " + id)
      }
      next = match next {
        Sectioned(_, _) => Sectioned(plans, result)
        Coupled(_, links, _) => Coupled(plans, links, result)
        _ => result
      }
    }
    if stop is Some(limit) {
      Blind(limit, next)
    } else {
      next
    }
  }
  fn visit(f : Form) -> Form raise {
    match f {
      Feature(id, child) => Feature(id, apply(id, visit(child), true))
      Direct(id, key, op, child) =>
        apply(id, Direct(id, key, op, visit(child)), true)
      Finish(id, key, op, child) =>
        apply(id, Finish(id, key, op, visit(child)), true)
      Dimensioned(d, c) => Dimensioned(d, visit(c))
      Transform(x, c) => Transform(x, visit(c))
      Move(x, c) => Move(x, visit(c))
      Cut(c, tools) => Cut(visit(c), tools.map(visit))
      Common(a, b) => Common(visit(a), visit(b))
      MutualTrim(a, b, picks) => MutualTrim(visit(a), visit(b), picks)
      FollowTrim(a, b, choices) => FollowTrim(visit(a), visit(b), choices)
      TrimMaterial(a, b, choices) => TrimMaterial(visit(a), visit(b), choices)
      Join(items) => Join(items.map(visit))
      other => other
    }
  }
  let out = visit(form)
  for i, hit in used {
    if !hit {
      fail("Unknown producer " + changes[i].feature)
    }
  }
  out
}

///|
fn setting_key(setting : Setting) -> String {
  match setting {
    Width(_) => "Width"
    Height(_) => "Height"
    Diameter(_) => "Diameter"
    Depth(_) => "Depth"
    Floor(_) => "Floor"
    Twist(_) => "Twist"
    Thickness(_) => "Thickness"
    LinkScale(i, _) => "Link scale #" + i.to_string()
    LinkOffset(i, _) => "Link offset #" + i.to_string()
    LinkAngle(i, _) => "Link angle #" + i.to_string()
    SectionConstraint(t, i, _) =>
      "Section " + t.to_string() + " #" + i.to_string()
    PathConstraint(i, _) => "Path" + i.to_string()
    RadiusProfile(_) => "RadiusProfile"
    Suppress => "Suppress"
  }
}

///|
fn Configuration::instantiate(
  row : Configuration,
  source : Scene,
) -> Scene raise {
  let keys = Map([])
  for c in row.changes {
    guard source.objects.any(o => o.id == c.object && !o.presentation_only) &&
      valid_id(c.feature) else {
      fail("Missing engineering occurrence or producer")
    }
    let key = (c.object, c.feature)
    let tags = keys.get(key).unwrap_or([])
    let tag = setting_key(c.setting)
    guard !tags.contains(tag) &&
      !tags.contains("Suppress") &&
      (tags.is_empty() || tag != "Suppress") else {
      fail("Conflicting overrides for " + c.feature)
    }
    tags.push(tag)
    keys[key] = tags
  }
  let objects = source.objects.map(o => {
    let changes = row.changes.filter(c => c.object == o.id)
    if changes.is_empty() {
      o
    } else {
      { ..o, shape: o.shape.configured(changes), }
    }
  })
  { ..source, objects, }
}

///|
/// Compile isolated variants of a native scene or guided assembly.
/// Only successful rows advance the incremental compiler.
///
/// ```mbt check
/// test {
///   let run : (String) -> Json raise = @scene.configure
///   ignore(run)
/// }
/// ```
pub fn configure(text : String) -> Json raise {
  let raw = @json.parse(text, reject_duplicate_keys=true)
  build_table(raw, None)
}

///|
fn build_table(raw : Json, tools : SizeTools?) -> Json raise {
  if raw is { "schema": "vectie.moonmold.configurations.v2", .. } {
    let table : Table[GuidedAssembly] = @json.from_json(raw)
    guard raw == Json(table) && !table.variants.is_empty() else {
      fail("Invalid guided configuration table")
    }
    return configure_rows(
      table.source.source,
      table.variants,
      Some(table.source),
      tools,
    )
  }
  let table : Table[Scene] = @json.from_json(raw)
  guard raw == Json(table) &&
    table.schema == "vectie.moonmold.configurations.v1" &&
    !table.variants.is_empty() &&
    table.source.schema == "vectie.moonmold.native-scene.v3" else {
    fail("Invalid configuration table")
  }
  let source = decode_scene(Json(table.source).stringify())
  configure_rows(source, table.variants, None, tools)
}

///|
fn configure_rows(
  source : Scene,
  variants : Array[Configuration],
  assembly : GuidedAssembly?,
  tools : SizeTools?,
) -> Json raise {
  fn resolve(authored : Scene) -> (Scene, Json) raise {
    match assembly {
      Some(plan) => {
        let document = Json({ ..plan, source: authored, })
        (decode_scene(document.stringify()), document)
      }
      None => (authored, Json(authored))
    }
  }
  let (initial, _) = resolve(source)
  let baseline = initial.compile(None)
  for i, item in initial.objects {
    if !item.presentation_only {
      baseline.exact.boundary(i).validate()
    }
  }
  if tools is Some(menu) {
    menu.collect(source, baseline, assembly)
  }
  let mut prior = Some(baseline)
  let ids = []
  let rows : Array[Json] = []
  for row in variants {
    guard valid_id(row.id) && !ids.contains(row.id) else {
      fail("Invalid or duplicate variant")
    }
    ids.push(row.id)
    try {
      let authored = row.instantiate(source)
      // Always edit the original drivers. A row carries the complete
      // editable model, while only the evaluated scene enters the cache.
      let (scene, document) = resolve(authored)
      let g = scene.compile(prior)
      let parts : Array[Json] = []
      for i, item in scene.objects {
        if item.presentation_only {
          continue
        }
        let body = g.exact.boundary(i)
        body.validate()
        let (lo, hi) = body.bounds()
        parts.push({
          "id": item.id,
          "properties": Json(body.properties()),
          "limits_mm": [lo, hi],
          "faces": body.faces.length(),
          "edges": body.edges.length(),
          "vertices": body.vertices.length(),
        })
      }
      rows.push({
        "id": row.id,
        "scene": document,
        "parts": parts,
        "stats": g.stats(),
        "ok": true,
      })
      prior = Some(g)
    } catch {
      err => rows.push({ "id": row.id, "ok": false, "error": detail(err) })
    }
  }
  let schema = if assembly is Some(_) {
    "vectie.moonmold.configuration-results.v2"
  } else {
    "vectie.moonmold.configuration-results.v1"
  }
  { "schema": schema, "rows": rows }
}
