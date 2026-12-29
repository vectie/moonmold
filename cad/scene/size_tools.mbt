///|
/// Choices are valid only for this revision. Save persistent topology
/// references in the table, never option numbers or generated edge slots.
pub struct SizeTools {
  priv defaults : Array[Override]
  features : Array[(String, String)]
  guides : Array[(String, String, Int32)]
  edges : Array[(@brep.Reference, @brep.Reference)]
  links : Array[(String, String, Int32, @brep.Reference, @brep.Reference)]
}

///|
fn SizeTools::new() -> SizeTools {
  { defaults: [], features: [], guides: [], edges: [], links: [], }
}

///|
fn SizeTools::collect(
  tools : SizeTools,
  source : Scene,
  baseline : Generation,
  assembly : GuidedAssembly?,
) -> Unit raise {
  for item in source.objects {
    if item.presentation_only {
      continue
    }
    ignore(
      item.shape.configured([], inspect=fn(id, form, world) {
        for setting in form.size_defaults() {
          tools.defaults.push({ object: item.id, feature: id, setting, })
        }
        match form {
          Direct(_, _, _, _) | Finish(_, _, _, _) =>
            tools.features.push((item.id, id))
          _ =>
            if world && form.through_guides() is Some(rails) {
              for i in 0..<rails.length() {
                tools.guides.push((item.id, id, i + 1))
              }
            }
        }
      }),
    )
  }
  if assembly is Some(plan) {
    for r in plan.links {
      tools.links.push((r.target, r.feature, r.guide, r.edge, r.start))
    }
  }
  for i, item in source.objects {
    if item.presentation_only || !tools.guides.any(t => t.0 != item.id) {
      continue
    }
    let body = baseline.exact.boundary(i)
    let names = body.catalog(item.id)
    for j, edge in body.edges {
      if edge.start == edge.end {
        continue
      }
      let key = names.edges[j]
      guard (Some(names.resolve(key)) catch { _ => None }) is Some(_) else {
        continue
      }
      for k in [edge.start, edge.end] {
        let start = names.vertices[k]
        guard (Some(names.resolve(start)) catch { _ => None }) is Some(_) else {
          continue
        }
        tools.edges.push((key, start))
      }
    }
  }
}

///|
/// A row change or a shared guide change, combined with pending cell edits.
pub(all) enum SizeChange {
  CopySize(String)
  AddParameter(Int32)
  ResetParameter(Int32)
  EditRadiusStations(Int32, RadiusEdit)
  SuppressFeature(Int32)
  RestoreFeature(Int32)
  BindGuide(Int32, Int32)
  ReleaseGuide(Int32)
}

///|
pub fn SizeGrid::revise(
  g : SizeGrid,
  index : Int32,
  edits : Map[Int32, Double],
  change : SizeChange,
) -> SizeGrid raise {
  let (rows, _) = size_values(g.rows, edits)
  guard rows.get(index) is Some(row) else { fail("Unknown size") }
  let d = GuideSource::read(g.source)
  let d = { ..d, rows: Some(rows), }
  let next = match change {
    CopySize(id) => d.update(row.id, CopyTo(id)).0
    AddParameter(k) => {
      guard g.tools.defaults.get(k) is Some(change) &&
        !row.changes.any(c => c.blocks(change)) else {
        fail("Choose an unused parameter")
      }
      d.update(row.id, Set(change)).0
    }
    EditRadiusStations(k, edit) => {
      guard row.changes.get(k) is Some(c) && c.setting is RadiusProfile(points) else {
        fail("Select a radius profile")
      }
      let changes = row.changes.copy()
      changes[k] = { ..c, setting: RadiusProfile(edit.apply(points)), }
      rows[index] = { ..row, changes, }
      d
    }
    ResetParameter(k) => {
      guard row.changes.get(k) is Some(c) && !(c.setting is Suppress) else {
        fail("Unknown parameter")
      }
      let changes = row.changes.copy()
      ignore(changes.remove(k))
      rows[index] = { ..row, changes, }
      d
    }
    SuppressFeature(i) | RestoreFeature(i) => {
      guard g.tools.features.get(i) is Some((object, feature)) else {
        fail("Unknown feature")
      }
      let matches = row.changes.filter(c => {
        c.object == object && c.feature == feature
      })
      if change is SuppressFeature(_) {
        guard matches.is_empty() else { fail("Feature already has overrides") }
        d.update(row.id, Set({ object, feature, setting: Suppress, })).0
      } else {
        guard matches.any(c => c.setting is Suppress) else {
          fail("Feature is not suppressed")
        }
        rows[index] = {
          ..row,
          changes: row.changes.filter(c => {
            !(c.object == object &&
            c.feature == feature &&
            c.setting is Suppress)
          }),
        }
        d
      }
    }
    BindGuide(i, j) => {
      guard g.tools.guides.get(i) is Some((target, feature, guide)) &&
        g.tools.edges.get(j) is Some((edge, start)) else {
        fail("Choose a guide and a directed edge")
      }
      d.update(row.id, Bind({ target, feature, guide, edge, start, })).0
    }
    ReleaseGuide(i) => {
      guard g.tools.links.get(i) is Some((target, feature, guide, _, _)) else {
        fail("Missing guide binding")
      }
      d.update(row.id, Release(target, feature, guide)).0
    }
  }
  size_grid(next.table_document(next.document(next.scene)))
}

///|
// Expose only dimensions with an authored value. An unbounded drill
// has no source depth to copy. A radius law is one override.
fn Form::size_defaults(form : Form) -> Array[Setting] {
  match form {
    Blind(stop, source) => [Floor(stop.station)] + source.size_defaults()
    Box(x, y, z) | Rounded(x, y, z, _, _) => [Width(x), Depth(y), Height(z)]
    Cylinder(a, b, z, _) if a == b => [Diameter(a), Height(z)]
    Cylinder(_, _, z, _) | Extrude(_, z) => [Height(z)]
    FoldedSheet(b, _) => [Thickness(b.thickness)]
    Thicken(_, d)
    | Freeform(NormalSkin(_, d, _))
    | Freeform(SheetSkin(_, d, _))
    | Finish(_, _, Shell(d), _)
    | Finish(_, _, Openings(_, d), _)
    | Finish(_, _, ThroughShell(_, d, _), _)
    | Direct(_, _, Hollow(d, _), _) => [Thickness(d)]
    Freeform(Spine(_, _, _, _, a, _))
    | Freeform(GuidedSpine(_, _, _, _, _, a, _)) => [Twist(a)]
    Coupled(plans, links, child) => {
      let values = Sectioned(plans, child).size_defaults()
      for i, link in links {
        if link.metric is Turn {
          values.push(LinkAngle(i + 1, link.offset))
        } else {
          values.push(LinkScale(i + 1, link.scale))
          values.push(LinkOffset(i + 1, link.offset))
        }
      }
      values
    }
    Sectioned(plans, child) => {
      let values = child.size_defaults()
      for p in plans {
        for i, rule in p.rules {
          if rule.dimension() {
            values.push(SectionConstraint(p.station, i + 1, rule.value))
          }
        }
      }
      values
    }
    SpatialSweep(plan, _, _, _, a, _) => {
      let values : Array[Setting] = [Twist(a)]
      for i, rule in plan.rules {
        match rule {
          Length(_, _, d) | Offset(_, _, _, d) | Angle(_, _, _, d) =>
            values.push(PathConstraint(i + 1, d))
          _ => ()
        }
      }
      values
    }
    Finish(_, _, VariableRound(a, b), _) => [RadiusProfile([(0, a), (1, b)])]
    Finish(_, _, RadiusLaw(rows), _) => [RadiusProfile(rows)]
    Direct(_, _, VaryRadius(a, b, c), _) =>
      [RadiusProfile([(0, a), (0.5, b), (1, c)])]
    Direct(_, _, Drill(h), _) =>
      match h.depth {
        Some(d) => [Diameter(h.diameter), Depth(d)]
        None => [Diameter(h.diameter)]
      }
    _ => []
  }
}

///|
fn Override::blocks(c : Override, next : Override) -> Bool {
  c.object == next.object &&
  c.feature == next.feature &&
  (c.setting is Suppress || setting_key(c.setting) == setting_key(next.setting))
}

///|
/// Offer either source values to add or explicit overrides to remove.
pub fn SizeGrid::parameters(
  g : SizeGrid,
  index : Int32,
  reset~ : Bool,
) -> Array[(Int32, String, String, String)] {
  guard g.rows.get(index) is Some(row) else { return [] }
  let choices = if reset { row.changes } else { g.tools.defaults }
  let out = []
  for i, c in choices {
    if c.setting is Suppress ||
      (!reset && row.changes.any(other => other.blocks(c))) {
      continue
    }
    out.push((i, c.object, c.feature, setting_key(c.setting)))
  }
  out
}
