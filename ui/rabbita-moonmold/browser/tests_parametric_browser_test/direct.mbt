///|
async fn check_direct(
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
  wait(() => {
    call(locate(picker, "canvas"), if small { "tap" } else { "click" }, [])
  })
  |> ignore
  click(picker, if small { "编辑面" } else { "Edit face" })
  ready(locate(edit, ".direct-volume:has-text('6000')"))
  if small {
    fill(edit, "偏移 mm", "-6")
    ready(locate(edit, "button.primary:disabled"))
    shot(page, root + "/direct-rejected")
    fill(edit, "偏移 mm", "3")
    ready(locate(edit, ".direct-volume:has-text('18000')"))
    shot(page, root + "/direct-touch")
    click(edit, "预览实体")
    click(studio, "应用修订")
    let log = download(
      page,
      studio,
      "保存设计",
      root + "/direct-touch.design.json",
    )
    assert_true(text(log, "schema") == "moonmold.editable-design.v22")
    return
  }
  let canvas = locate(edit, "canvas")
  let bounds = wait(() => call(canvas, "boundingBox", []))
  let x = scalar(bounds, "x") + scalar(bounds, "width") / 2
  let y = scalar(bounds, "y") + scalar(bounds, "height") / 2
  let mouse = prop(page, "mouse")
  wait(() => call(mouse, "move", [v(x), v(y)])) |> ignore
  wait(() => call(mouse, "down", [])) |> ignore
  wait(() => call(mouse, "move", [v(x), v(y - 20)])) |> ignore
  wait(() => call(mouse, "up", [])) |> ignore
  let value = wait(() => {
    call(locate(edit, ".direct-panel input"), "inputValue", [])
  })
  assert_true(@host.number(value) > 1)
  shot(page, root + "/direct-drag")
  fill(edit, "Offset mm", "5")
  ready(locate(edit, ".direct-volume:has-text('30000')"))
  shot(page, root + "/direct-plane")
  click(edit, "Preview solid")
  click(studio, "Apply revision")
  let file = root + "/direct.design.json"
  let doc = download(page, studio, "Save design", file)
  assert_true(text(doc, "schema") == "moonmold.editable-design.v22")
  assert_true(text(doc, "changes.1.actions.0.layers.0.form.1.1") == "5")
  let scene = download(
    page,
    studio,
    "Download file",
    root + "/direct.scene.json",
  )
  click(studio, "Undo")
  click(studio, "Redo")
  let again = download(
    page,
    studio,
    "Save design",
    root + "/direct-redo.design.json",
  )
  call_void(prop(api, "dependency_1"), "deepEqual", [again, doc])
  click(studio, "Back")
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(file)]))
  |> ignore
  click(studio, "Model")
  let replay = download(
    page,
    studio,
    "Download file",
    root + "/direct-replay.scene.json",
  )
  call_void(prop(api, "dependency_1"), "deepEqual", [scene, replay])
  click(studio, "Edit profile")
  choose(edit, "Face operation", "4")
  ready(locate(edit, ".direct-volume:has-text('0 mm')"))
  shot(page, root + "/direct-split")
  choose(edit, "Face operation", "9")
  fill(edit, "Wall thickness mm", "2")
  ready(locate(edit, "button.primary:enabled"))
  shot(page, root + "/direct-shell")
  choose(edit, "Face operation", "10")
  choose(edit, "Entry", "1")
  ready(locate(edit, ".direct-volume:has-text('-138.23')"))
  choose(edit, "Entry", "2")
  ready(locate(edit, ".direct-volume:has-text('-96.34')"))
  shot(page, root + "/direct-sink")
  choose(edit, "Entry", "3")
  ready(locate(edit, "button.primary:enabled"))
  shot(page, root + "/direct-thread")
  click(edit, "Cancel")
  if text(global_value("process"), "env.MOONMOLD_FACE_AI") == "1" {
    click(studio, "Pick geometry")
    wait(() => call(locate(picker, "canvas"), "click", [])) |> ignore
    click(picker, "Edit face")
    wait(() => call(locate(edit, "summary:has-text('Ask AI')"), "click", []))
    |> ignore
    fill(edit, "Describe one change", "Push the selected face out by 2 mm.")
    click(edit, "Suggest edit")
    wait(() => {
      call(locate(edit, ".direct-note"), "waitFor", [
        obj([("timeout", v(70000))]),
      ])
    })
    |> ignore
    ready(locate(edit, ".direct-volume:has-text('12000')"))
    shot(page, root + "/direct-ai")
    click(edit, "Preview solid")
    click(studio, "Apply revision")
    let ai = download(
      page,
      studio,
      "Save design",
      root + "/direct-ai.design.json",
    )
    assert_true(
      text(ai, "changes.2.actions.0.layers.1.suggestion.step.op") == "offset",
    )
  }
  for file in ["link", "topology"] {
    wait(() => call(page, "goto", [v(url)])) |> ignore
    wait(() => {
      call(locate(page, "#layout-file"), "setInputFiles", [
        v("fixtures/geometry/" + file + ".design.json"),
      ])
    })
    |> ignore
    click(studio, "Model")
    click(studio, "Pick geometry")
    let label = if file == "link" {
      "g1.e5p0s0n1/side/e5p0s0n1"
    } else {
      "g1/top"
    }
    let item = locate(picker, "option:has-text('" + label + "')")
    choose(
      picker,
      "Entity",
      string(wait(() => call(item, "getAttribute", [v("value")]))),
    )
    click(picker, "Edit face")
    if file == "link" {
      fill(edit, "Diameter mm", "12")
      ready(locate(edit, ".direct-volume:has-text('-207.345')"))
      shot(page, root + "/direct-bore")
      click(edit, "Preview solid")
      click(studio, "Apply revision")
      click(studio, "Pick geometry")
      choose(
        picker,
        "Entity",
        string(wait(() => call(item, "getAttribute", [v("value")]))),
      )
      click(picker, "Edit face")
      choose(edit, "Face operation", "1")
      fill(edit, "U mm", "2")
      fill(edit, "V mm", "1")
      ready(locate(edit, ".direct-volume:has-text('0 mm')"))
    } else {
      choose(edit, "Face operation", "8")
      ready(locate(edit, ".direct-volume:has-text('-639.2')"))
    }
    shot(page, root + "/direct-" + file)
    click(edit, "Preview solid")
    click(studio, "Apply revision")
    let changed = download(
      page,
      studio,
      "Save design",
      root + "/direct-" + file + ".design.json",
    )
    assert_true(text(changed, "schema") == "moonmold.editable-design.v22")
    ignore(
      download(
        page,
        studio,
        "Download file",
        root + "/direct-" + file + ".scene.json",
      ),
    )
  }
}
