///|
async fn check_edges(
  page : V,
  root : String,
  url : String,
  small : Bool,
) -> Unit {
  wait(() => call(page, "goto", [v(url)])) |> ignore
  let studio = locate(page, "dialog.design:not(.ft)")
  let picker = locate(page, "dialog.topo")
  let edit = locate(page, "dialog.geo")
  wait(() => call(locate(page, "#wb-new-box"), "click", [])) |> ignore
  click(studio, if small { "完成" } else { "Finish" })
  click(studio, if small { "选择几何" } else { "Pick geometry" })
  click(picker, if small { "边" } else { "Edge" })
  let entity = if small { "几何元素" } else { "Entity" }
  let item = locate(picker, "option:has-text('~/front'):has-text('~/right')")
  choose(
    picker,
    entity,
    string(wait(() => call(item, "getAttribute", [v("value")]))),
  )
  click(picker, if small { "边处理" } else { "Finish edge" })
  if small {
    choose(edit, "边处理", "1")
    fill(edit, "退距 mm", "2")
    ready(locate(edit, ".direct-volume:has-text('-10 mm')"))
    shot(page, root + "/edge-touch")
    click(edit, "预览实体")
    click(studio, "应用修订")
    return
  }
  fill(edit, "Radius mm", "70")
  ready(locate(edit, "button.primary:disabled"))
  fill(edit, "Radius mm", "2")
  ready(locate(edit, ".direct-volume:has-text('-4.292')"))
  choose(edit, "Edge treatment", "2")
  fill(edit, "Start radius mm", "1")
  fill(edit, "Midpoint mm", "3")
  fill(edit, "End radius mm", "1")
  ready(locate(edit, ".direct-volume:has-text('-5.84')"))
  shot(page, root + "/edge-variable")
  choose(edit, "Edge treatment", "0")
  fill(edit, "Radius mm", "2")
  for face in ["~/right", "~/front"] {
    click(edit, "Add edge")
    let opt = locate(
      picker,
      "option:has-text('~/top'):has-text('" + face + "')",
    )
    choose(
      picker,
      entity,
      string(wait(() => call(opt, "getAttribute", [v("value")]))),
    )
    click(picker, "Use datum")
  }
  ready(locate(edit, "button.primary:enabled"))
  shot(page, root + "/edge-corner")
  click(edit, "Preview solid")
  click(studio, "Apply revision")
  let path = root + "/corner.design.json"
  let saved = download(page, studio, "Save design", path)
  assert_true(text(saved, "schema") == "moonmold.editable-design.v22")
  let scene = download(
    page,
    studio,
    "Download file",
    root + "/corner.scene.json",
  )
  click(studio, "Back")
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(path)]))
  |> ignore
  click(studio, "Model")
  let replay = download(
    page,
    studio,
    "Download file",
    root + "/corner-replay.scene.json",
  )
  call_void(prop(api, "dependency_1"), "deepEqual", [scene, replay])
  click(studio, "Edit profile")
  click(edit, "Remove edge 3")
  choose(edit, "Edge treatment", "1")
  fill(edit, "Setback mm", "1")
  click(edit, "Preview solid")
  click(studio, "Apply revision")
}

///|
async fn check_variable_corner(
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
  let path = root + label("/vary", "/vary-touch")
  wait(() => call(page, "goto", [v(url)])) |> ignore
  let studio = locate(page, "dialog.design:not(.ft)")
  let picker = locate(page, "dialog.topo")
  let edit = locate(page, "dialog.geo")
  wait(() => call(locate(page, "#wb-new-box"), label("click", "tap"), []))
  |> ignore
  for
    i, (a, b, mid) in [
      ("front", "right", "1.5"),
      ("right", "top", "1.75"),
      ("front", "top", "2"),
    ] {
    if i == 0 {
      click(studio, label("Finish", "完成"))
    }
    click(studio, label("Pick geometry", "选择几何"))
    click(picker, label("Edge", "边"))
    let item = locate(
      picker,
      "option:has-text('~/" + a + "'):has-text('~/" + b + "')",
    )
    choose(
      picker,
      label("Entity", "几何元素"),
      string(wait(() => call(item, "getAttribute", [v("value")]))),
    )
    click(picker, label("Finish edge", "边处理"))
    choose(edit, label("Edge treatment", "边处理"), "2")
    let first = label("Start radius mm", "起点半径 mm")
    let last = label("End radius mm", "终点半径 mm")
    if i == 1 {
      fill(edit, first, "2")
      fill(edit, last, "2")
      ready(locate(edit, "button.primary:disabled"))
      ready(
        locate(
          edit,
          "text=" +
          label("require equal radii", "请调整起点或终点半径"),
        ),
      )
      shot(page, path + "-repair")
    }
    fill(edit, first, "1")
    fill(edit, label("Midpoint mm", "中点半径 mm"), mid)
    fill(edit, last, "1")
    ready(locate(edit, "button.primary:enabled"))
    click(edit, label("Preview solid", "预览实体"))
    click(studio, label("Apply revision", "应用修订"))
  }
  let file = path + ".design.json"
  ignore(download(page, studio, label("Save design", "保存设计"), file))
  let take = label("Download file", "下载文件")
  let scene = download(page, studio, take, path + ".scene.json")
  wait(() => call(page, "goto", [v(url)])) |> ignore
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(file)]))
  |> ignore
  click(studio, label("Model", "建模"))
  let replay = download(page, studio, take, path + "-replay.scene.json")
  call_void(prop(api, "dependency_1"), "deepEqual", [scene, replay])
  shot(page, path + "-replay")
}
