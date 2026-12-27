///|
async fn check_repair(
  page : V,
  root : String,
  url : String,
  small : Bool,
) -> Unit {
  wait(() => call(page, "goto", [v(url)])) |> ignore
  let input = locate(page, "#layout-file")
  let studio = locate(page, "dialog.design:not(.ft)")
  let picker = locate(page, "dialog.topo")
  let edit = locate(page, "dialog.geo")
  wait(() => {
    call(input, "setInputFiles", [v("fixtures/geometry/repair.design.json")])
  })
  |> ignore
  wait(() => call(locate(studio, "[data-instance=i1]"), "click", [])) |> ignore
  click(studio, if small { "编辑轮廓" } else { "Edit profile" })
  click(edit, if small { "g1 · 拉伸" } else { "g1 · Extrude" })
  wait(() => {
    call(locate(edit, ".geo-datum > summary:has-text('origin')"), "click", [])
  })
  |> ignore
  let shift_name = if small { "平移 X" } else { "Move X" }
  fill(edit, shift_name, "42")
  ready(locate(edit, ".geo-repair:has-text('i2')"))
  ready(locate(edit, "button.primary:enabled"))
  shot(page, root + (if small { "/repair-touch" } else { "/repair-ok" }))
  click(edit, if small { "查看修复" } else { "Inspect repair" })
  ready(locate(picker, ".topo-z"))
  click(picker, if small { "取消" } else { "Cancel" })
  if !small {
    click(edit, "Preview solid")
    click(studio, "Apply revision")
    click(studio, "Model")
    let auto = download(
      page,
      studio,
      "Save design",
      root + "/repair-auto.design.json",
    )
    assert_true(scalar(get(auto, "changes.4.actions"), "length") == 1)
    assert_true(
      text(auto, "changes.4.actions.0.layers.1.anchor") ==
      text(auto, "changes.1.actions.0.layers.1.anchor"),
    )
    click(studio, "Edit profile")
    click(edit, "g1 · Extrude")
    wait(() => {
      call(locate(edit, ".geo-datum > summary:has-text('origin')"), "click", [])
    })
    |> ignore
  }
  fill(edit, shift_name, "18")
  ready(locate(edit, "button.primary:disabled"))
  shot(page, root + (if small { "/lost-touch" } else { "/repair-lost" }))
  if small {
    click(edit, "取消")
    return
  }
  for
    option in [
      "option:has-text('~/top'):has-text('~/front')", "option:has-text('~/top')",
    ] {
    click(edit, "Replace pick")
    let item = call(locate(picker, option), "first", [])
    choose(
      picker,
      "Entity",
      string(wait(() => call(item, "getAttribute", [v("value")]))),
    )
    ready(locate(picker, ".topo-z"))
    click(picker, "Use datum")
  }
  ready(locate(edit, "button.primary:enabled"))
  click(edit, "Preview solid")
  click(studio, "Apply revision")
  click(studio, "Model")
  let file = root + "/repair.design.json"
  let log = download(page, studio, "Save design", file)
  assert_true(text(log, "changes.5.actions.1.kind") == "mate")
  let scene = download(
    page,
    studio,
    "Download file",
    root + "/repair.scene.json",
  )
  click(studio, "Undo")
  ready(locate(studio, "button:has-text('Redo'):enabled"))
  click(studio, "Redo")
  let redone = download(
    page,
    studio,
    "Save design",
    root + "/repair-redo.design.json",
  )
  call_void(prop(api, "dependency_1"), "deepEqual", [log, redone])
  click(studio, "Back")
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  wait(() => call(input, "setInputFiles", [v(file)])) |> ignore
  click(studio, "Model")
  let replay = download(
    page,
    studio,
    "Download file",
    root + "/repair-replay.scene.json",
  )
  call_void(prop(api, "dependency_1"), "deepEqual", [scene, replay])
}
