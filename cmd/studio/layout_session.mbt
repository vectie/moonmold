///|
#derive(FromJson)
priv enum LayoutEdit {
  Shift(String, Vec)
  Link(Mate)
  Drive(Int32, Int32, Double)
  EditDefinition(RevisionEdit)
  Branch(Int32)
  Window(Vec, Vec)
  InspectPair(String, String)
  Intersections
  Verify
}

///|
// Persist the ordered broad phase with a dictionary of source objects.
// Pages are derived views. Resolve geometry from the recorded shape on demand.
#derive(FromJson, ToJson)
priv struct LayoutCache {
  schema : String
  sources : Array[Json]
  items : Array[(String, Int32, @solid.Frame, Vec, Vec)]
}

///|
fn SpatialIndex::cache(idx : SpatialIndex) -> LayoutCache {
  let sources = []
  let keys = Map([])
  let items = idx.order.map(e => {
    let key = e.item.stringify()
    if !keys.contains(key) {
      keys[key] = sources.length()
      sources.push(e.item)
    }
    (e.name, keys[key], e.pose, e.low, e.high)
  })
  { schema: "vectie.moonmold.layout-index.v1", sources, items, }
}

///|
fn LayoutCache::page(
  cache : LayoutCache,
  a : Vec,
  b : Vec,
  page : Int32,
) -> (Json, Int32) raise {
  guard cache.schema == "vectie.moonmold.layout-index.v1" &&
    page >= 0 &&
    a.x <= b.x &&
    a.y <= b.y &&
    a.z <= b.z else {
    fail("Choose a layout index, ordered limits and a zero-based page")
  }
  let rows = []
  let mut n = 0
  for (id, slot, f, low, high) in cache.items {
    if low.x > b.x {
      break
    }
    if low.y > b.y ||
      low.z > b.z ||
      high.x < a.x ||
      high.y < a.y ||
      high.z < a.z {
      continue
    }
    if n / 128 == page {
      guard cache.sources.get(slot) is Some(item) else {
        fail("Missing layout definition")
      }
      rows.push(placed_item(item, id, f))
    }
    n += 1
  }
  guard !rows.is_empty() && stock(Json::null(), "root") is Object(fields) else {
    fail("Empty page")
  }
  fields["objects"] = Json(rows)
  (compile(Json::object(fields), None).source, n)
}

///|
fn SpatialIndex::world(idx : SpatialIndex, id : String) -> @brep.Body raise {
  guard idx.entries.get(id) is Some(e) else { fail("Missing occurrence " + id) }
  idx.definitions[e.root].body.transform(e.pose)
}

///|
// Only mate endpoints and rigid-group members participate in the solve.
// The layout always stores the rest frames, never a second baked-in drive.
fn SpatialIndex::posed(idx : SpatialIndex, t : Timeline) -> SpatialIndex raise {
  if t.joints().is_empty() && t.groups.unwrap_or([]).is_empty() {
    return idx
  }
  fn datum(k : @brep.Reference) -> @solid.Frame raise {
    idx.world(k.occurrence).datum(k.occurrence, k).frame
  }
  let links = t
    .joints()
    .map(m => @motion.Link::{
      base: m.base.occurrence,
      moving: m.follower.occurrence,
      axis: datum(m.base),
      plug: datum(m.follower),
      joint: m.kind,
      channels: m.channels,
      opposed: m.oppose,
      gap: m.gap,
    })
  for group in t.groups.unwrap_or([]) {
    for (moving, axis) in group.relatives {
      guard idx.entries.contains(group.base) && idx.entries.contains(moving) else {
        fail("Missing group occurrence")
      }
      links.push({
        base: group.base,
        moving,
        axis,
        plug: @solid.identity(),
        joint: Fixed,
        channels: [],
        opposed: false,
        gap: 0,
      })
    }
  }
  let rig = @motion.solve(links)
  let entries = idx.entries.copy()
  let order = idx.order.map(e => {
    if rig.poses.get(e.name) is Some(frame) && frame != @solid.identity() {
      let pose = frame.then(e.pose)
      let (low, high) = box_placed(idx.definitions[e.root].bounds, pose)
      let next = { ..e, pose, low, high, }
      entries[e.name] = next
      next
    } else {
      e
    }
  })
  order.sort_by((a, b) => {
    if a.low.x == b.low.x {
      a.name.compare(b.name)
    } else {
      a.low.x.compare(b.low.x)
    }
  })
  { ..idx, order, entries, }
}

///|
fn SpatialIndex::pair_report(
  idx : SpatialIndex,
  a : String,
  b : String,
) -> Json {
  try {
    guard a != b else { fail("Pick two occurrences") }
    { "pair": [a, b], "result": Json(idx.world(a).clearance(idx.world(b))) }
  } catch {
    err => { "pair": [a, b], "unknown": err.to_string() }
  }
}

///|
fn Timeline::layout_edit(t : Timeline, op : LayoutEdit) -> Timeline raise {
  match op {
    Shift(id, delta) => {
      let copies = t.copies().copy()
      guard copies.search_by(p => p.name() == id) is Some(i) &&
        !t.table().bindings.any(b => {
          b.target is InstanceOffset(key, _) && key == id
        }) else {
        fail("Choose an independent instance")
      }
      let old = copies[i]
      let f = t.placement(old.group)
      let change = f.inverse().direction(delta)
      copies[i] = {
        ..old,
        pose: { ..old.pose, origin: old.pose.origin.add(change), },
      }
      { ..t, instances: Some(copies), }
    }
    Link(m) => t.attach(m)
    Drive(j, k, n) => t.position([(j, k)], [n])
    EditDefinition(edit) => edit.on_definition(t)
    _ => fail("Choose a layout edit")
  }
}

///|
fn layout_session(
  j : Journal,
  edits : Array[LayoutEdit],
  dir : String,
) -> Unit raise {
  guard j.schema == BOOK && !@fs.path_exists(dir) else {
    fail("Choose a journal and a new directory")
  }
  let mut t = j.design
  let mut idx = t.index_layout(None)
  let mut changed = false
  let memo = Map([])
  let mut verified = None
  let events : Array[Json] = []
  for op in edits {
    let result : Json = match op {
      Verify => {
        let (ok, report) = idx.verify_layout(t, memo)
        verified = Some(ok)
        report
      }
      Window(lo, hi) => { "visible": Json(idx.window(lo, hi).map(e => e.name)) }
      Branch(id) => {
        let names = []
        for item in t.copies() {
          if id == 0 || t.path(item.group).contains(id) {
            names.push(item.name())
          }
        }
        { "module": id, "occurrences": Json(names) }
      }
      InspectPair(a, b) => idx.pair_report(a, b)
      Intersections =>
        {
          "candidates": Json(
            idx.candidates().map(pair => idx.pair_report(pair.0, pair.1)),
          ),
        }
      _ => {
        t = t.layout_edit(op)
        let next = t.index_layout(Some(idx))
        let dirty = next.order.filter(e => {
          idx.entries.get(e.name) is None ||
          idx.entries[e.name].pose != e.pose ||
          idx.entries[e.name].item != e.item
        })
        let ids = Map([])
        for e in dirty {
          ids[e.name] = true
        }
        let affected = if dirty.length() <= 4 {
          let pairs = []
          for e in dirty {
            for q in next.window(e.low, e.high) {
              if e.name != q.name && (e.name < q.name || !ids.contains(q.name)) {
                pairs.push((e.name, q.name))
              }
            }
          }
          pairs
        } else {
          next
          .candidates()
          .filter(pair => ids.contains(pair.0) || ids.contains(pair.1))
        }
        changed = true
        verified = None
        idx = next
        {
          "compiled": idx.compiled,
          "retained": idx.order.length() - dirty.length(),
          "changed": Json(dirty.map(e => e.name)),
          "overlap_candidates": Json(affected),
        }
      }
    }
    events.push(result)
  }
  let record = if changed {
    Journal::{ ..j, design: t, undo: j.undo + [j.design], redo: [], }
  } else {
    j
  }
  @fs.create_dir(dir)
  save_record(dir + "/design.mold.json", Json(record))
  save_record(dir + "/layout.index.json", Json(idx.cache()))
  save_record(dir + "/review.json", {
    "scope": if verified is Some(_) {
      "layout and requirements"
    } else {
      "layout-only"
    },
    "global_fit_evaluated": verified is Some(_),
    "passed": if verified is Some(ok) {
      Json(ok)
    } else {
      Json::null()
    },
    "events": Json(events),
    "occurrences": idx.order.length(),
    "manufacturing_authority": false,
  })
}
