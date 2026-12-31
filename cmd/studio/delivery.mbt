///|
fn open_design(path : String, w : Int32, h : Int32) -> Studio raise {
  let text = @fs.read_file_to_string(path)
  let name = path.to_lower()
  if name.has_suffix(".step") || name.has_suffix(".stp") {
    from_step(text, w, h)
  } else {
    Studio::new(@json.parse(text, reject_duplicate_keys=true), w, h)
  }
}

///|
fn Studio::deliver(s : Studio, dir : String) -> Unit raise {
  guard !@fs.path_exists(dir) else { fail("Choose a new delivery folder") }
  s.write_delivery(dir, s.checked_delivery())
}

///|
fn Studio::checked_delivery(s : Studio) -> (String, Studio, Json) raise {
  let d = s.design
  d.validate_fit()
  if d.timeline.book is Some(book) {
    for i, leaf in book.sheets {
      let layout = leaf.layout(d, i + 1, book.sheets.length(), book.revision)
      guard layout.conflicts.is_empty() else {
        fail(
          "Sheet " + (i + 1).to_string() + " · " + layout.conflicts.join(", "),
        )
      }
    }
  }
  let text = d.exchange_step()
  let replay = from_step(text, s.width, s.height)
  let (ok, comparison, _) = d.compare_exchange(replay.design)
  guard ok else {
    fail(
      "STEP replay differs. Review the measurements, topology and placements. " +
      comparison.stringify(),
    )
  }
  (text, replay, comparison)
}

///|
fn Studio::write_delivery(
  s : Studio,
  dir : String,
  checked : (String, Studio, Json),
) -> Unit raise {
  let d = s.design
  let intent = d.intent_report()
  let (text, replay, comparison) = checked
  @fs.create_dir(dir)
  fn write(name : String, data : String) -> Unit raise {
    @fs.write_file(
      dir + "/" + name,
      @utf8.encode(data)[:],
      create_mode=CreateNew,
    )
  }
  write("model.step", text)
  write("intent.json", intent.stringify(indent=2) + "\n")
  write("bom.json", d.bom().stringify(indent=2) + "\n")
  write("cut-list.json", d.cut_list().stringify(indent=2) + "\n")
  write("source.mold.json", s.journal().stringify(indent=2) + "\n")
  write("comparison.json", comparison.stringify(indent=2) + "\n")
  let origin = d.origin()
  if origin.tree is Some(_) && replay.design.origin().tree is Some(tree) {
    write("product-tree.json", tree.stringify(indent=2) + "\n")
  }
  let target = dir + "/derived"
  write("model.scene.json", d.source.stringify(indent=2) + "\n")
  @scene.export_scene(dir + "/model.scene.json", target)
  let mesh = @json.parse(
    @fs.read_file_to_string(target + "/scene-manifest.json"),
  )
  let drawing : Json = if d.timeline.book is Some(book) {
    write("associations.json", d.drawing_review().stringify(indent=2) + "\n")
    let full = book.issue(d, dir + "/sheets")
    {
      "sheet_count": book.sheets.length(),
      "revision": book.revision,
      "pdf_and_dxf": Json(full),
      "record": "sheets/issue.json",
    }
  } else {
    Json::null()
  }
  let output : Json = {
    "schema": "vectie.moonmold.transfer.v1",
    "engineering": "model.step",
    "intent": "intent.json",
    "editable": "source.mold.json",
    "roundtrip": "comparison.json",
    "mm_per_unit": origin.millimetres,
    "radians_per_unit": origin.radians,
    "drawings": drawing,
    "derived_meshes": mesh,
    "manufacturing_authority": false,
  }
  write("delivery.json", output.stringify(indent=2) + "\n")
}

///|
// Commit only the fully parsed, sewn and evaluated model. Undo returns
// to the previous design; project recovery remains local to this session.
fn Studio::drop_step(s : Studio, path : String) -> Unit raise {
  guard s.station is None &&
    s.pad is None &&
    s.draft is None &&
    s.field is None &&
    !s.rebind else {
    fail(
      s.l(
        "Finish or cancel the current tool", "请先完成或取消当前工具",
      ),
    )
  }
  let name = path.to_lower()
  if name.has_suffix(".json") {
    let (next, count) = s.prepare_revision(read_record(path))
    guard next.parts.get(s.tree) is Some(p) && !p.presentation else {
      fail(
        s.l("Preview needs the selected solid", "预览需要选定的实体"),
      )
    }
    s.select(None)
    s.start = false
    s.draft = Some(next)
    s.review_part(count.to_string() + s.l(" edits", " 项修改"))
    s.message(
      s.l("Enter to apply · Esc to cancel", "回车应用 · Esc 取消"),
    )
    return
  }
  guard name.has_suffix(".step") || name.has_suffix(".stp") else {
    fail(s.l("Drop a STEP file", "请拖放 STEP 文件"))
  }
  let incoming = from_step(@fs.read_file_to_string(path), s.width, s.height)
  s.accept(incoming.design)
  s.camera = incoming.camera
  if !s.problem {
    s.message(
      s.l(
        "Opened STEP. Undo restores the previous design.", "已打开 STEP。可撤销返回之前的设计。",
      ),
    )
  }
}

///|
fn Studio::restore_names(
  s : Studio,
  incoming : Studio,
  path : String,
) -> Unit raise {
  let (_, _, candidate) = s.design.compare_exchange(incoming.design)
  guard candidate is Some(tree) else {
    fail(
      "Expected unique measured occurrences, matching units, sharing and relative poses with renamed identifiers",
    )
  }
  let origin = incoming.design.origin()
  let scene = @scene.assembly_scene(tree.stringify())
  let text = @scene.write_transfer(
    scene,
    Some(tree),
    origin.millimetres,
    origin.radians,
  )
  let reopened = from_step(text, s.width, s.height)
  guard s.design.compare_exchange(reopened.design).0 else {
    fail("Relabeled STEP did not reproduce the source product graph")
  }
  @fs.write_file(path, @utf8.encode(text)[:], create_mode=CreateNew)
}
