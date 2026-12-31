///|
// Merge a saved, locally edited window back into its parent. The user
// explicitly chooses which placements become independent definitions.
fn SpatialIndex::merge_window(
  idx : SpatialIndex,
  t : Timeline,
  original : Json,
  edited : Design,
  ids : Array[String],
) -> (Timeline, SpatialIndex) raise {
  guard t.joints().is_empty() && t.groups.unwrap_or([]).is_empty() else {
    fail("Edit mated definitions in the layout session")
  }
  let src = scene_objects(original)
  let rows = scene_objects(edited.source)
  guard !ids.is_empty() && src.length() == rows.length() && src.length() <= 128 else {
    fail("Keep the same window occurrences")
  }
  let copies = t.copies().copy()
  let entries = idx.entries.copy()
  let definitions = idx.definitions.copy()
  let changed = Map([])
  let mut compiled = 0
  for row in src {
    guard row is { "id": String(id), .. } &&
      idx.entries.get(id) is Some(old) &&
      placed_item(old.item, id, old.pose) == row else {
      fail("Stale window. Open it again.")
    }
    let replacement = local_item(rows, id)
    if row == replacement {
      continue
    }
    guard ids.contains(id) &&
      copies.search_by(c => c.name() == id) is Some(i) &&
      replacement is Object(o) &&
      replacement is { "shape": shape, .. } else {
      fail("Select changed instances only · " + id)
    }
    guard !t.family
      .unwrap_or([])
      .any(v => {
        v.settings.unwrap_or([]).any(s => s is Component(key, _) && key == id)
      }) else {
      fail("Edit configured component " + id + " in its family")
    }
    let definition : Json = if old.pose == @solid.identity() {
      shape
    } else {
      ["Transform", Json(old.pose.inverse()), shape]
    }
    let fields = o.copy()
    fields["shape"] = definition
    let item = Json::object(fields)
    let root = definition.stringify()
    if !definitions.contains(root) {
      let body = @scene.local_geometry(stock(definition, "root").stringify())
      definitions[root] = { body, bounds: body.bounds(), }
      compiled += 1
    }
    let g = definitions[root]
    let (low, high) = box_placed(g.bounds, old.pose)
    let current = Entry::{ ..old, root, item, low, high, }
    let check = compile(
      stock(["Transform", Json(old.pose), definition], id),
      None,
    )
    let expected = edited.body(id).properties().volume_mm3
    guard (check.parts[0].volume - expected).abs() < 1.0e-6 + expected * 1.0e-8 else {
      fail("Changed local volume")
    }
    copies[i] = { ..copies[i], source: Local(item), }
    entries[id] = current
    changed[id] = current
  }
  guard changed.length() == ids.length() && ids.all(id => changed.contains(id)) else {
    fail("Choose exactly the edited occurrences")
  }
  let order = idx.order.filter(e => !changed.contains(e.name))
  for _, e in changed {
    let mut left = 0
    let mut right = order.length()
    while left < right {
      let mid = (left + right) / 2
      let other = order[mid]
      if other.low.x < e.low.x ||
        (other.low.x == e.low.x && other.name < e.name) {
        left = mid + 1
      } else {
        right = mid
      }
    }
    order.insert(left, e)
  }
  let used = Map([])
  for e in order {
    used[e.root] = definitions[e.root]
  }
  (
    { ..t, instances: Some(copies), },
    {
      entries,
      order,
      definitions: used,
      compiled,
      reused: order.length() - changed.length(),
    },
  )
}

///|
fn apply_window(
  project : String,
  original : String,
  edited : String,
  dir : String,
  ids : Array[String],
) -> Unit raise {
  let j : Journal = @json.from_json(read_record(project))
  guard !@fs.path_exists(dir) && j.schema == BOOK else {
    fail("Choose a parent project and a new directory")
  }
  let idx = j.design.index_layout(None)
  let (t, next) = idx.merge_window(
    j.design,
    read_record(original),
    open_design(edited, 800, 600).design,
    ids,
  )
  let record = { ..j, design: t, undo: j.undo + [j.design], redo: [], }
  let pairs = next
    .candidates()
    .filter(pair => ids.contains(pair.0) || ids.contains(pair.1))
  @fs.create_dir(dir)
  save_record(dir + "/design.mold.json", Json(record))
  save_record(dir + "/changes.json", {
    "scope": "local-occurrence-edit",
    "edited": Json(ids),
    "compiled": next.compiled,
    "retained": next.reused,
    "broad_phase": Json(pairs),
    "global_fit_evaluated": false,
    "manufacturing_authority": false,
  })
}
