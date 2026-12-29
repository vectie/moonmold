///|
// The analytical cache has its own value numbering. Segment counts affect
// display only. Distinct producer wrappers retain their identity even if
// the nested geometry is one shared instruction.
fn Instruction::geometry_key(op : Instruction) -> Instruction {
  match op {
    Frustum(a, b, h, _) => Frustum(a, b, h, 0)
    RoundBox(a, b, h, r, _) => RoundBox(a, b, h, r, 0)
    Lathe(p, a, _) => Lathe(p, a, 0)
    Turn(p, a, _) => Turn(p, a, 0)
    _ => op
  }
}

///|
fn Instruction::exact(
  op : Instruction,
  get : (Int32) -> @brep.Part raise,
) -> @brep.Part raise {
  match op {
    Sew(faces) => @brep.sew(faces)
    Roof(s) => @brep.spline_pad("~", s)
    Construct(spec, [], _, _) => @brep.construct("~", spec)
    Construct(outer, holes, shared, stops) =>
      @brep.passages("~", outer, holes, shared~, stops~)
    Skins(pairs) => @brep.sheet_solid("~", pairs)
    Thickness(s, h) => @brep.thicken("~", s, h)
    Producer(key, k) => get(k).scope(key)
    SheetVolume(expected, k) => {
      let stock = get(k)
      let volume = stock.body().properties().volume_mm3
      guard expected > 0 &&
        (volume - expected).abs() < 1.0e-7.max(1.0e-9 * expected) else {
        fail("Check overlapping cuts and adjacent flanges")
      }
      stock
    }
    Inspect(d, k) => {
      let part = get(k)
      ignore(measure_dimensions(part.body(), d))
      part
    }
    EditFace(key, face, op, k) => get(k).edit(key, face, op)
    FinishPart(key, target, op, k) => get(k).finish(key, target, op)
    Block(x, y, z) => @brep.block("~", x, y, z)
    Frustum(a, b, h, _) => @brep.frustum("~", a / 2, b / 2, h)
    RoundBox(x, y, z, r, _) =>
      @brep.rounded("~", x, y, z, r).transform(
        @solid.translation(@solid.v(-x / 2, -y / 2, 0)),
      )
    Lathe(profile, deg, _) => @brep.revolve("~", profile, deg)
    Profile(profile, h) => @brep.prism("~", profile, h)
    Ruled(a, b) => @brep.loft("~", a, b, blend=false)
    BlendRings(a, b) => @brep.loft("~", a, b, blend=true)
    Rail(profile, rail) => @brep.sweep("~", profile, rail)
    Turn(profile, deg, _) =>
      @brep.revolve(
        "~",
        profile.mapi((i, p) => {
          (i.to_string(), Line(p, profile[(i + 1) % profile.length()]))
        }),
        deg,
      )
    Place(f, a) => get(a).transform(f)
    Difference(a, b) => get(a).combine(get(b).scope("~tool"), Cut)
    Intersection(a, b) => get(a).combine(get(b).scope("~tool"), Common)
    TrimMaterial(a, b, choices) =>
      get(a).trim_material(get(b).scope("~tool"), choices)
    TrimRegions(a, b, picks) => get(a).mutual_trim(get(b).scope("~tool"), picks)
    FollowRegions(a, b, choices) =>
      get(a).follow_trim(get(b).scope("~tool"), choices)
    Union(ids) => {
      let mut part = get(ids[0])
      for i in 1..<ids.length() {
        part = part.combine(get(ids[i]).scope("~member"), Join)
      }
      part
    }
  }
}

///|
priv struct Exact {
  index : Map[Instruction, Int32]
  values : Array[Result[@brep.Part, String]]
  roots : Array[Int32]
  executed : Int32
  reused : Int32
}

///|
fn Program::evaluate(
  p : Program,
  roots : Array[Int32],
  previous : Exact?,
  retained? : Array[Bool],
) -> Exact {
  let index : Map[Instruction, Int32] = Map([])
  let values : Array[Result[@brep.Part, String]] = []
  let prior = []
  let mut executed = 0
  let mut reused = 0
  let live = p.use_counts(roots)
  let slots = Array::make(p.ops.length(), -1)
  fn get(k : Int32) -> @brep.Part raise {
    match values[k] {
      Ok(part) => part
      Err(why) => fail(why)
    }
  }
  for i, op in p.ops {
    if live[i] == 0 {
      continue
    }
    let key = op.geometry_key().map_inputs(k => slots[k])
    if index.get(key) is Some(k) {
      slots[i] = k
      continue
    }
    slots[i] = values.length()
    index[key] = slots[i]
    if previous is Some(old) &&
      old.index.get(key.map_inputs(k => prior[k])) is Some(slot) &&
      old.values[slot] is Ok(part) {
      prior.push(slot)
      values.push(Ok(part))
      reused += 1
      continue
    }
    prior.push(-1)
    let result = Ok(key.exact(get)) catch {
      err => Err(diagnostic(p.sites[i], err))
    }
    values.push(result)
    executed += 1
  }
  if retained is Some(flags) {
    for i, root in roots {
      flags.push(
        previous is Some(old) && old.roots.get(i) == Some(prior[slots[root]]),
      )
    }
  }
  { index, values, executed, reused, roots: roots.map(i => slots[i]), }
}

///|
fn detail(err : Error) -> String {
  match err.to_string().split_once(" FAILED: ") {
    Some((_, s)) => s.to_owned()
    None => err.to_string()
  }
}

///|
// A dependency can already identify the failing child. Preserve that
// path while adding a site to unscoped kernel diagnostics.
fn diagnostic(site : String, err : Error) -> String {
  let reason = detail(err)
  if reason.has_prefix(site + ": ") || reason.has_prefix(site + "/") {
    reason
  } else {
    site + ": " + reason
  }
}

///|
fn Exact::boundary(self : Exact, i : Int32) -> @brep.Body raise {
  self.part(i).body()
}

///|
fn Exact::part(self : Exact, i : Int32) -> @brep.Part raise {
  match self.values[self.roots[i]] {
    Ok(part) => part
    Err(why) => fail(why)
  }
}

///|
fn Program::boundaries(
  p : Program,
  roots : Array[Int32],
) -> Array[@brep.Body] raise {
  let exact = p.evaluate(roots, None)
  roots.mapi((i, k) => {
    exact.boundary(i) catch {
      err => fail(diagnostic(p.sites[k], err))
    }
  })
}

///|
/// Compile an editable shape in part coordinates through the same exact
/// instructions as the scene writer. No display fallback is allowed here.
pub fn boundary(shape : Json) -> @brep.Body raise {
  let form : Form = @json.from_json(shape)
  guard Json(form) == shape else { fail("Invalid shape fields") }
  let program = Program::new()
  let root = program.lower(form, "support", 0)
  program.boundaries([root])[0]
}

///|
/// Inspect a TrimMaterial draft. Its choices may still be incomplete.
/// Evaluate both operands under the same names as the final operation.
pub fn material_regions(shape : Json) -> Array[@brep.MaterialRegion] raise {
  let form : Form = @json.from_json(shape)
  guard Json(form) == shape && form is TrimMaterial(stock, tool, choices) else {
    fail("Expected a TrimMaterial draft")
  }
  let p = Program::new()
  let a = p.lower(stock, "stock", 1)
  let b = p.lower(tool, "tool", 1)
  let exact = p.evaluate([a, b], None)
  exact
  .boundary(0)
  .material_regions(exact.part(1).scope("~tool").body(), previous=choices)
}

///|
/// Return current face witnesses and independent material quantities.
/// No selection is committed by this inspection.
pub fn inspect_material(text : String) -> Json raise {
  let regions = material_regions(@json.parse(text)).map(r => {
    let m = r.body.properties()
    let row : Json = {
      "faces": r.faces,
      "previous": r.previous,
      "centroid_mm": m.centroid_mm,
      "volume_mm3": m.volume_mm3,
    }
    row
  })
  { "schema": "moonmold.material-regions.v1", "regions": regions }
}

///|
/// Inspect one open sheet before assigning thickness or sewing.
/// The report has a UV loop and a spatial wire for each boundary.
///
/// ```mbt check
/// test {
///   let inspect : (String) -> Json raise = @scene.inspect_sheet
///   ignore(inspect)
/// }
/// ```
pub fn inspect_sheet(text : String) -> Json raise {
  let source = @json.parse(text, reject_duplicate_keys=true)
  if source is { "schema": "moonmold.sheet-set.v1", .. } {
    return inspect_sheet_set(source)
  }
  let recipe : @brep.Sheet = @json.from_json(source)
  guard source == Json(recipe) else { fail("Expected a sheet recipe") }
  let faces = recipe.open_faces()
  if faces is [face] {
    { "schema": "moonmold.sheet-face.v1", "face": face }
  } else {
    sheet_faces_report(faces)
  }
}

///|
/// Inspect both joins of an open transition against its parents.
///
/// ```mbt check
/// test {
///   let f : (String) -> Json raise = @scene.inspect_joins
///   ignore(f)
/// }
/// ```
pub fn inspect_joins(text : String) -> Json raise {
  let source = @json.parse(text)
  let recipe : @brep.Sheet = @json.from_json(source)
  guard source == Json(recipe) else { fail("Expected a sheet recipe") }
  let ends = recipe.trim_joins()
  { "schema": "moonmold.sheet-joins.v1", "start": ends[0], "finish": ends[1] }
}

///|
/// Inspect every regular chart with segment-level lineage.
///
/// ```mbt check
/// test {
///   let inspect : (String) -> Json raise = @scene.inspect_charts
///   ignore(inspect)
/// }
/// ```
pub fn inspect_charts(text : String) -> Json raise {
  let source = @json.parse(text)
  let recipe : @brep.Sheet = @json.from_json(source)
  guard source == Json(recipe) else { fail("Expected a sheet recipe") }
  let charts = recipe.charts()
  let mut area = 0.0
  for chart in charts {
    area += chart.area_mm2
  }
  let schema = if charts.any(c => c.window is Some(_)) {
    "moonmold.sheet-charts.v2"
  } else {
    "moonmold.sheet-charts.v1"
  }
  { "schema": schema, "charts": charts, "area_mm2": area }
}
