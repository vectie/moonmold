///|
fn Design::review_notice(d : Design, zh : Bool) -> String {
  let issues = d.effects().filter(e => e.review())
  guard issues.get(0) is Some(e) else { return "" }
  let label = if zh {
    match e.status {
      "missing" => "切削未生效"
      "breakout" => "孔破边"
      "closed-exit" => "出口封闭"
      _ => "请复核特征"
    }
  } else {
    e.status
  }
  "   " + e.copy_key + " · " + label + " (" + issues.length().to_string() + ")"
}

///|
fn Design::downstream(d : Design, old : Design) -> Json raise {
  let t = d.timeline
  let changed = []
  let rows = scene_objects(d.source)
  let previous = scene_objects(old.source)
  let original = Map([])
  let revised = Map([])
  for row in previous {
    if row is { "id": String(id), .. } {
      original[id] = row
    }
  }
  for row in rows {
    if row is { "id": String(id), .. } {
      revised[id] = row
    }
  }
  for row in rows + previous {
    if row is { "id": String(id), .. } &&
      original.get(id) != revised.get(id) &&
      !changed.contains(id) {
      changed.push(id)
    }
  }
  let history : Array[Json] = []
  for i, f in t.steps {
    let key = (f.part, f.id)
    if d.lowered
      .get(key)
      .map(q => q.reused)
      .unwrap_or(!old.lowered.contains(key)) {
      continue
    }
    let users = t.dependents(i).map(j => (t.steps[j].part, t.steps[j].id))
    history.push({
      "producer": Json(key),
      "consumers": Json(users),
      "supports": Json(t.supports(i)),
    })
  }
  let removed = []
  for f in old.timeline.steps {
    if !t.steps.any(other => other.id == f.id && other.part == f.part) {
      removed.push((f.part, f.id))
    }
  }
  let sheets = []
  for j, sheet in t.book.map(b => b.sheets).unwrap_or([]) {
    if sheet.part.map(id => changed.contains(id)).unwrap_or(!changed.is_empty()) ||
      sheet.marks.any(m => {
        (m.item is ListParts && old.bom() != d.bom()) ||
        m.item.references().any(k => changed.contains(k.occurrence))
      }) {
      sheets.push(j + 1)
    }
  }
  let links = t
    .joints()
    .filter(m => {
      changed.contains(m.base.occurrence) ||
      changed.contains(m.follower.occurrence)
    })
  let checks = d.findings.filter(f => !f.reused)
  let before = old.effects()
  let after = d.effects()
  let lost = before.filter(x => {
    !after.any(e => e.part == x.part && e.copy_key == x.copy_key)
  })
  {
    "occurrences": Json(changed),
    "features": Json(history),
    "removed": Json(removed),
    "lost_members": Json(lost),
    "mates": Json(links),
    "checks": Json(checks),
    "drawing_sheets": Json(sheets),
    "drawing_links": d.drawing_links(),
    "bom_before": old.bom(),
    "bom_after": d.bom(),
    "configurations": Json(t.family.unwrap_or([]).map(s => s.name)),
    "changed_sketches": Json(
      t
      .sketches()
      .mapi((i, p) => {
        if old.timeline.sketches().get(i).map(v => Json(v)) != Some(Json(p)) ||
          p.links.any(l => changed.contains(l.source.occurrence)) {
          i + 1
        } else {
          0
        }
      })
      .filter(i => i > 0),
    ),
  }
}

///|
#derive(ToJson, FromJson)
priv enum RevisionEdit {
  Assign(Array[(String, Double)])
  Connect(Array[Parameter], Array[Binding])
  Disconnect(Destination)
  ConfigureInputs(String, Array[(String, Double)])
  SaveInputs
  DetachSize
  Set(String, Double)
  Modify(@brep.Reference, @brep.Edit)
  Model(String, Op)
  Across(Array[String], Feature)
  RepairSupport(Int32, Int32, Int32)
  AddSketch(Profile)
  Infer(Int32, Int32, Bool)
  Constrain(Int32, @sketch.Rule)
  Outline(Int32, @brep.Reference)
  SpatialPath(Int32, @sketch.Spatial)
  SplitCubic(Int32, Int32, Double, Bool)
  DragPoint(Int32, Int32, Vec)
  DropRule(Int32, Int32)
  Activate(String)
  DimensionSheet(String)
  DrawingSet(String)
  RepairMark(Int32, Int32, Int32, @brep.Reference)
  Rigid(String, Array[String])
  Position(Array[(Int32, Int32)], Array[Double])
  Ungroup(Int32)
  Refold(String, String, Double)
  FoldRun(String, Run)
  ChangeBend(String, Int32, Bend)
  ChangeLeg(String, Int32, Double)
  Configure(Array[Variant])
  Require(Array[Requirement])
  Expect(Requirement)
  Enable(String, String, Bool)
  MoveStep(String, String, Int32)
  RemoveStep(String, String)
  Sheet(SheetEdit)
  ReplaceSheetEdit(Int32, SheetEdit)
  Thicken(String, Int32, Double)
  StitchSheets(String, Array[(String, Int32, Bool)])
}

///|
fn RevisionEdit::on_definition(
  edit : RevisionEdit,
  t : Timeline,
) -> Timeline raise {
  match edit {
    Modify(k, action) => t.add(k.occurrence, Direct(k, action))
    Model(id, op) => {
      guard !id.trim().is_empty() &&
        (
          !(op is BevelPair(_, _, _, _)) ||
          (op is BevelPair(key, _, _, _) && key.occurrence == id)
        ) else {
        fail("Choose the feature owner")
      }
      t.add(id, op)
    }
    Set(name, n) => t.assigned([(name, n)])
    Assign(values) => t.assigned(values)
    Enable(part, key, _) | MoveStep(part, key, _) | RemoveStep(part, key) => {
      guard t.steps.search_by(f => f.part == part && f.id == key) is Some(i) else {
        fail("Missing step " + part + " / " + key)
      }
      match edit {
        Enable(_, _, on) =>
          if t.steps[i].enabled == on {
            t
          } else {
            t.change(i, Toggle)
          }
        MoveStep(_, _, pos) => t.change(i, Reorder(pos - 1))
        _ => t.change(i, Remove)
      }
    }
    _ => fail("Select an edit on shared stock")
  }
}

///|
fn RevisionEdit::plan(edit : RevisionEdit, d : Design) -> Timeline raise {
  let t = d.timeline
  match edit {
    Across(ids, f) => {
      guard f.mode != Create && !ids.is_empty() else {
        fail("Choose existing solids")
      }
      let mut next = t
      for i, id in ids {
        guard ids.search_by(x => x == id) == Some(i) &&
          d.definition_id(id) == id else {
          fail("Choose unique definitions")
        }
        ignore(d.body(id))
        next = next.add(id, Build(f))
      }
      next
    }
    RepairSupport(i, j, k) => t.repair_pick(i - 1, j - 1, k - 1)
    AddSketch(profile) => t.sketch(t.sketches().length(), profile)
    Infer(i, _, _)
    | Constrain(i, _)
    | Outline(i, _)
    | SpatialPath(i, _)
    | SplitCubic(i, _, _, _) => {
      guard t.sketches().get(i) is Some(p) else { fail("Select a sketch") }
      let q = match edit {
        Infer(_, k, dim) => p.infer_rules(d, k, dim)
        Constrain(_, rule) => p.add_rule(rule, d)
        Outline(_, key) => p.outline(d, key)
        SpatialPath(_, rail) => {
          ignore(rail.solve())
          { ..p, rail: Some(rail), }
        }
        SplitCubic(_, index, u, both) => p.trim_cubic(index, u, both)
        _ => fail("Select a sketch operation")
      }
      t.commit_sketch(i, q)
    }
    DragPoint(index, id, point) => {
      guard t.sketches().get(index) is Some(p) &&
        p.points.any(row => row.0 == id) else {
        fail("Select a sketch point")
      }
      t.commit_sketch(index, p.drag(d, id, point))
    }
    DropRule(index, i) => {
      guard t.sketches().get(index) is Some(p) && p.plan.rules.get(i) is Some(_) else {
        fail("Choose a sketch constraint")
      }
      let rules = p.plan.rules.copy()
      ignore(rules.remove(i))
      t.sketch(index, { ..p, plan: { ..p.plan, rules, }, })
    }
    Sheet(op) => { ..t, sheets: Some(t.sheets.unwrap_or([]) + [op]), }
    ReplaceSheetEdit(index, op) => {
      let edits = t.sheets.unwrap_or([]).copy()
      guard edits.get(index) is Some(_) else { fail("Choose a sheet edit") }
      edits[index] = op
      { ..t, sheets: Some(edits), }
    }
    Thicken(id, i, wall) => t.add(id, Thicken(i, wall))
    StitchSheets(id, rows) => t.add(id, SewSheets(rows))
    Connect(rows, links) => t.connect(rows, links)
    Disconnect(k) => { ..t, parameters: Some(t.table().bind(k, None)), }
    DetachSize => { ..t, active_size: None, }
    SaveInputs => t.save_inputs()
    ConfigureInputs(name, values) => {
      guard t.family is Some(sizes) &&
        sizes.search_by(v => v.name == name) is Some(i) else {
        fail("Unknown configuration " + name)
      }
      let row = sizes[i]
      let inputs = Timeline::{
          ..t,
          active_size: None,
          parameters: Some(row.apply(t.table())),
        }
        .assigned(values)
        .table()
      row.configure(t, inputs~)
    }
    Require(r) => { ..t, requirements: Some(r), }
    Expect(r) =>
      { ..t, requirements: Some(t.requirements.unwrap_or([]) + [r]), }
    Configure(sizes) => { ..t, family: Some(sizes), active_size: None, }
    Activate(name) => t.select_size(name)
    DimensionSheet(id) => d.dimension_sheet(id)
    DrawingSet(id) => {
      let t = d.dimension_sheet(id)
      let page = t.book.unwrap().sheets.last().unwrap()
      page.marks.push({ view: 0, x: 301, y: 216, item: BoreViews, })
      t
    }
    RepairMark(page, index, slot, key) =>
      d.repair_mark(page - 1, index - 1, slot - 1, key)
    Rigid(base, ids) => d.rigid(base, ids)
    Position(axes, values) => t.position(axes, values)
    Refold(id, output, k) => {
      guard d.parts.search_by(p => p.id == id && !p.presentation) is Some(i) else {
        fail("Select sheet stock")
      }
      t.add(output, Formed(d.parts[i].recognize(k)))
    }
    FoldRun(id, run) => t.add(id, Formed(Bent(run)))
    ChangeBend(id, index, _) | ChangeLeg(id, index, _) => {
      guard t.steps.search_by(f => f.part == id && f.op is Formed(Bent(_)))
        is Some(i) &&
        t.steps[i].op is Formed(Bent(run)) else {
        fail("Choose an editable bend run")
      }
      let bends = run.bends.copy()
      let legs = run.legs.copy()
      match edit {
        ChangeBend(_, _, bend) => {
          guard bends.get(index) is Some(_) else { fail("Unknown bend") }
          bends[index] = bend
        }
        ChangeLeg(_, _, length) => {
          guard legs.get(index) is Some(_) else { fail("Unknown leg") }
          legs[index] = length
        }
        _ => fail("Expected bend edit")
      }
      t.change(i, Redefine(Formed(Bent({ ..run, bends, legs, }))))
    }
    Ungroup(i) => {
      let groups = t.groups.unwrap_or([]).copy()
      guard groups.get(i) is Some(_) else { fail("Unknown rigid group") }
      ignore(groups.remove(i))
      { ..t, groups: Some(groups), }
    }
    Modify(_, _)
    | Model(_, _)
    | Assign(_)
    | Set(_, _)
    | Enable(_, _, _)
    | MoveStep(_, _, _)
    | RemoveStep(_, _) => edit.on_definition(t)
  }
}

///|
fn read_record(path : String) -> Json raise {
  @json.parse(@fs.read_file_to_string(path), reject_duplicate_keys=true)
}

///|
fn save_record(path : String, value : Json) -> Unit raise {
  @fs.write_file(
    path,
    @utf8.encode(value.stringify(indent=2) + "\n")[:],
    create_mode=CreateNew,
  )
}

///|
fn Studio::prepare_revision(s : Studio, input : Json) -> (Design, Int32) raise {
  guard input
    is { "schema": "vectie.moonmold.revision.v1", "edits": Array(rows), .. } &&
    input is Object(fields) &&
    fields.length() == 2 &&
    !rows.is_empty() else {
    fail(s.l("Expected revision edits", "请选择修改请求"))
  }
  (s.design.revise(group_assignments(rows)), rows.length())
}

///|
fn Studio::propose(s : Studio, input : Json, apply : Bool) -> Json raise {
  let before = s.design
  let (d, _) = s.prepare_revision(input)
  if apply {
    s.accept(d)
    s.journal()
  } else {
    rebuild(d.timeline, Some(before)).changes(before)
  }
}
