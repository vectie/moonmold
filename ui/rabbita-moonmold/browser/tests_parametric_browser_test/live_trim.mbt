///|
async fn check_live_trim(
  page : V,
  root : String,
  url : String,
  small : Bool,
) -> Unit {
  fn label(en : String, zh : String) {
    if small {
      zh
    } else {
      en
    }
  }
  let path = root + label("/insert", "/insert-touch")
  let studio = locate(page, "dialog.design:not(.ft)")
  let edit = locate(page, "dialog.geo")
  let pick = locate(page, "dialog.topo")
  let save = label("Save design", "保存设计")
  let preview = label("Preview solid", "预览实体")
  let apply = label("Apply revision", "应用修订")
  let profile = label("Edit profile", "编辑轮廓")
  let active = locate(edit, "button.primary:enabled")
  let blocked = locate(edit, "button.primary:disabled")
  let operation = label("Operation", "操作")
  let change = label("Edit L1", "编辑 L1")
  let sources = label("Source sheets", "来源曲面")
  let scale = label("Tangent scale", "切向比例")
  let edge = label("Trim edge", "裁剪边")
  let seat = locate(studio, "[data-instance=i1]")
  wait(() => call(page, "goto", [v(url)])) |> ignore
  wait(() => call(locate(page, "#wb-new-geometry"), label("click", "tap"), []))
  |> ignore
  choose(edit, operation, "9")
  click(edit, label("Add outline", "添加轮廓"))
  click(edit, preview)
  click(studio, apply)
  click(studio, label("New profile part", "新建轮廓零件"))
  choose(edit, operation, "11")
  for end in [false, true] {
    if end {
      choose(edit, label("Parent", "父曲面"), "1")
    }
    fill(edit, scale, "0.08")
    wait(() => {
      call(locate(edit, "summary:has-text('" + sources + "')"), "click", [])
    })
    |> ignore
    click(edit, label("Link a face", "关联零件面"))
    choose(pick, label("Entity", "几何元素"), "0")
    click(pick, label("Use datum", "使用基准"))
    ready(locate(edit, ".bridge-live"))
    ready(blocked)
    if !end {
      choose(edit, edge, "4")
      continue
    }
    // Both outlines coincide. Pick the midpoint of side 3 on the
    // active second end at (17.76, 15.3) in the 48 x 30 panel.
    let box = wait(() => call(locate(edit, "canvas"), "boundingBox", []))
    let w = scalar(box, "width")
    let h = scalar(box, "height")
    let r = ((w - 44) / 55.86).min((h - 52) / 26.16)
    wait(() => {
      call(prop(page, label("mouse", "touchscreen")), label("click", "tap"), [
        v(scalar(box, "x") + w / 2 - 5.86 * r),
        v(scalar(box, "y") + h / 2 - 1.0 * r),
      ])
    })
    |> ignore
    let picker = call(edit, "getByLabel", [v(edge), obj([("exact", v(true))])])
    assert_true(string(wait(() => call(picker, "inputValue", []))) == "6")
  }
  ready(active)
  ready(locate(edit, ".bridge-join:has-text('2 G2')"))
  shot(page, path)
  click(edit, preview)
  click(studio, apply)
  let file = path + ".design.json"
  let saved = download(page, studio, save, file)
  let spec = get(saved, "changes.1.actions.0.layers.0.form.1")
  assert_true(
    text(spec, "first.live.edge.occurrence") == "i1" &&
    text(spec, "first.live.path.name") == "L1" &&
    text(spec, "last.live.path.edge") == "2" &&
    text(spec, "last.live.face.occurrence") == "i1",
  )
  let files = label("Review file", "审查文件")
  let take = label("Download file", "下载文件")
  choose(studio, files, "model.scene.json")
  let before = download(page, studio, take, path + ".scene.json")
  wait(() => call(page, "goto", [v(url)])) |> ignore
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(file)]))
  |> ignore
  ready(seat)
  wait(() => call(seat, "click", [])) |> ignore
  click(studio, label("Model", "建模"))
  choose(studio, files, "model.scene.json")
  let replay = download(page, studio, take, path + ".replay.scene.json")
  call_void(prop(api, "dependency_1"), "deepEqual", [before, replay])
  click(studio, profile)
  click(edit, label("Restore L1", "恢复 L1"))
  ready(blocked)
  ready(locate(edit, ".geo-repair"))
  shot(page, path + "-missing")
  click(edit, label("Trim again L1", "重新裁剪 L1"))
  ready(active)
  wait(() => {
    call(locate(edit, "summary:has-text('" + change + "')"), "click", [])
  })
  |> ignore
  fill(edit, "L1 P1 X %", "12")
  fill(edit, "L1 P4 X %", "12")
  ready(active)
  click(edit, preview)
  click(studio, apply)
  ignore(download(page, studio, save, path + ".wide.design.json"))
  choose(studio, files, "model.scene.json")
  let after = download(page, studio, take, path + ".wide.scene.json")
  assert_true(text(before, "objects.1.id") == text(after, "objects.1.id"))
  let blend = "objects.1.shape.2.2.2.1.1"
  assert_true(text(after, blend + ".0") == "BlendTrims")
  for support in [".1", ".3"] {
    let x = blend + support + ".2.0.edges.0.poles.0.point.x"
    assert_true((@host.number(get(before, x)) - 0.18).abs() < 1.0e-10)
    assert_true((@host.number(get(after, x)) - 0.12).abs() < 1.0e-10)
  }
  shot(page, path + "-wide")
  wait(() => call(page, "goto", [v(url)])) |> ignore
  wait(() => {
    call(locate(page, "#layout-file"), "setInputFiles", [
      v(path + ".wide.design.json"),
    ])
  })
  |> ignore
  ready(seat)
  click(studio, label("Model", "建模"))
  choose(studio, files, "model.scene.json")
  let reopened = download(page, studio, take, path + ".wide.replay.scene.json")
  call_void(prop(api, "dependency_1"), "deepEqual", [after, reopened])
  // Insert a point on the first linked side after the design has
  // been widened and reloaded. The other edge also changes ordinal.
  wait(() => call(seat, "click", [])) |> ignore
  click(studio, profile)
  wait(() => {
    call(locate(edit, "summary:has-text('" + change + "')"), "click", [])
  })
  |> ignore
  click(edit, label("Add point", "添加点"))
  ready(active)
  ready(
    locate(
      edit,
      ".geo-repair:has-text('" + label("Recovered", "已自动修复") + "')",
    ),
  )
  shot(page, path + "-split")
  click(edit, preview)
  click(studio, apply)
  let divided = path + ".split.design.json"
  let journal = download(page, studio, save, divided)
  call_void(prop(api, "dependency_1"), "deepEqual", [
    spec,
    get(journal, "changes.1.actions.0.layers.0.form.1"),
  ])
  choose(studio, files, "model.scene.json")
  let split = download(page, studio, take, path + ".split.scene.json")
  assert_true(@host.same(get(split, blend + ".4.edge"), v(3)))
  assert_true(@host.same(get(split, blend + ".2.edge"), v(0)))
  wait(() => call(page, "goto", [v(url)])) |> ignore
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(divided)]))
  |> ignore
  ready(seat)
  wait(() => call(locate(studio, "[data-instance=i2]"), "click", [])) |> ignore
  click(studio, label("Model", "建模"))
  choose(studio, files, "model.scene.json")
  let again = download(page, studio, take, path + ".split.replay.scene.json")
  call_void(prop(api, "dependency_1"), "deepEqual", [split, again])
  click(studio, profile)
  ready(active)
  ready(locate(edit, ".bridge-join:has-text('2 G2')"))
  let list = call(edit, "getByLabel", [v(edge), obj([("exact", v(true))])])
  assert_true(string(wait(() => call(list, "inputValue", []))) == "9")
  shot(page, path + "-interval")
  click(edit, label("Cancel", "取消"))
  wait(() => call(seat, "click", [])) |> ignore
  click(studio, profile)
  wait(() => {
    call(locate(edit, "summary:has-text('" + change + "')"), "click", [])
  })
  |> ignore
  click(edit, label("Remove last", "移除末点"))
  ready(active)
  click(edit, preview)
  click(studio, apply)
  choose(studio, files, "model.scene.json")
  let merged = download(page, studio, take, path + ".merged.scene.json")
  call_void(prop(api, "dependency_1"), "deepEqual", [after, merged])
  // Adding a smooth interpolation point also changes both adjacent
  // curves. Replay from the original four landmarks on each device.
  wait(() => call(page, "goto", [v(url)])) |> ignore
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(file)]))
  |> ignore
  ready(seat)
  wait(() => call(seat, "click", [])) |> ignore
  click(studio, label("Model", "建模"))
  click(studio, profile)
  let details = locate(edit, "summary:has-text('" + change + "')")
  wait(() => call(details, "click", [])) |> ignore
  choose(edit, label("L1 edges", "L1 边线"), "1")
  ready(active)
  click(edit, label("Add point", "添加点"))
  ready(active)
  wait(() => call(details, "click", [])) |> ignore
  fill(edit, "L1 P5 X %", "17")
  ready(active)
  shot(page, path + "-curved")
  click(edit, preview)
  click(studio, apply)
  let curved = path + ".curved.design.json"
  let note = download(page, studio, save, curved)
  call_void(prop(api, "dependency_1"), "deepEqual", [
    spec,
    get(note, "changes.1.actions.0.layers.0.form.1"),
  ])
  choose(studio, files, "model.scene.json")
  let revised = download(page, studio, take, path + ".curved.scene.json")
  let curve = blend + ".1.2.0.edges.0"
  assert_true(@host.same(get(revised, curve + ".basis.degree"), v(3)))
  assert_true(@host.same(get(revised, curve + ".poles.length"), v(7)))
  assert_true(
    (@host.number(get(revised, curve + ".poles.3.point.x")) - 0.17).abs() <
    1.0e-10,
  )
  wait(() => call(page, "goto", [v(url)])) |> ignore
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(curved)]))
  |> ignore
  ready(seat)
  wait(() => call(locate(studio, "[data-instance=i2]"), "click", [])) |> ignore
  click(studio, label("Model", "建模"))
  choose(studio, files, "model.scene.json")
  let restored = download(
    page,
    studio,
    take,
    path + ".curved.replay.scene.json",
  )
  call_void(prop(api, "dependency_1"), "deepEqual", [revised, restored])
  click(studio, profile)
  ready(active)
  ready(locate(edit, ".bridge-join:has-text('2 G2')"))
  shot(page, path + "-curved-reopened")
  click(edit, label("Cancel", "取消"))
}
