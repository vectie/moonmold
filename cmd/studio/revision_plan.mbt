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
  Set(String, Double)
  Modify(@brep.Reference, @brep.Edit)
  RepairSupport(Int32, Int32, Int32)
  AddSketch(Profile)
  DragPoint(Int32, Int32, Vec)
  DropRule(Int32, Int32)
  Activate(String)
  DimensionSheet(String)
  RepairMark(Int32, Int32, Int32, @brep.Reference)
  Rigid(String, Array[String])
  Ungroup(Int32)
  Refold(String, String, Double)
  FoldRun(String, Run)
  ChangeBend(String, Int32, Bend)
  ChangeLeg(String, Int32, Double)
  Configure(Array[Variant])
  Require(Array[Requirement])
  Enable(String, String, Bool)
  MoveStep(String, String, Int32)
  RemoveStep(String, String)
  Sheet(SheetEdit)
  ReplaceSheetEdit(Int32, SheetEdit)
  Thicken(String, Int32, Double)
  StitchSheets(String, Array[(String, Int32, Bool)])
}

///|
fn RevisionEdit::plan(edit : RevisionEdit, d : Design) -> Timeline raise {
  let t = d.timeline
  match edit {
    Modify(k, action) => t.add(k.occurrence, Direct(k, action))
    RepairSupport(i, j, k) => t.repair_pick(i - 1, j - 1, k - 1)
    AddSketch(profile) => t.sketch(t.sketches().length(), profile)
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
    Set(name, n) => {
      let table = t.table()
      guard table.rows.search_by(p => p.name == name && p.source is Fixed(_))
        is Some(i) else {
        fail("Select an independent parameter")
      }
      {
        ..t,
        parameters: Some(table.assign({ ..table.rows[i], source: Fixed(n), })),
      }
    }
    Require(r) => { ..t, requirements: Some(r), }
    Configure(sizes) => { ..t, family: Some(sizes), }
    Activate(name) => t.select_size(name)
    DimensionSheet(id) => d.dimension_sheet(id)
    RepairMark(page, index, slot, key) =>
      d.repair_mark(page - 1, index - 1, slot - 1, key)
    Rigid(base, ids) => d.rigid(base, ids)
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
fn Studio::propose(s : Studio, input : Json, apply : Bool) -> Json raise {
  guard input
    is { "schema": "vectie.moonmold.revision.v1", "edits": Array(rows), .. } &&
    input is Object(fields) &&
    fields.length() == 2 &&
    !rows.is_empty() else {
    fail("Expected revision edits")
  }
  let before = s.design
  let mut d = before
  for row in rows {
    let edit : RevisionEdit = @json.from_json(row)
    d = rebuild(edit.plan(d), Some(d))
  }
  if apply {
    s.accept(d)
    s.journal()
  } else {
    rebuild(d.timeline, Some(before)).changes(before)
  }
}
