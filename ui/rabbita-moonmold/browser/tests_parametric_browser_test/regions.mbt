///|
async fn check_regions(
  page : V,
  root : String,
  url : String,
  small : Bool,
) -> Unit {
  wait(() => call(page, "goto", [v(url)])) |> ignore
  let edit = locate(page, "dialog.geo")
  let studio = locate(page, "dialog.design:not(.ft)")
  wait(() => call(locate(page, "#wb-new-geometry"), "click", [])) |> ignore
  let entry = if small { "草图区域" } else { "Sketch regions" }
  wait(() => {
    call(locate(edit, "summary:has-text('" + entry + "')"), "click", [])
  })
  |> ignore
  if small {
    click(edit, "空白草图")
    choose(edit, "草图工具", "3")
    let canvas = locate(edit, "canvas")
    let rect = wait(() => call(canvas, "boundingBox", []))
    let x = scalar(rect, "width") / 2
    let y = scalar(rect, "height") / 2
    for u in [x, x + 36] {
      wait(() => {
        call(canvas, "tap", [
          obj([("position", obj([("x", v(u)), ("y", v(y))]))]),
        ])
      })
      |> ignore
    }
    click(edit, "区域")
    ready(locate(edit, ".sketch-report:has-text('0 / 1')"))
    wait(() => call(canvas, "tap", [])) |> ignore
    ready(locate(edit, ".sketch-report:has-text('1 / 1')"))
    click(edit, "几何")
    choose(edit, "尺寸控制", "1")
    click(edit, "约束")
    choose(edit, "约束类型", "6")
    fill(edit, "数值 mm", "24")
    click(edit, "应用约束")
    ready(locate(edit, ".sketch-report:has-text('452.389')"))
    fill(edit, "数值 mm", "30")
    click(edit, "应用约束")
    ready(locate(edit, ".ft-foot span:has-text('无解')"))
    shot(page, root + "/regions-conflict")
    click(edit, "移除 #2")
    click(edit, "区域")
    ready(locate(edit, ".sketch-report:has-text('452.389')"))
    shot(page, root + "/regions-touch")
    click(edit, "预览实体")
    click(studio, "应用修订")
    let doc = download(
      page,
      studio,
      "保存设计",
      root + "/circle.design.json",
    )
    assert_true(text(doc, "schema") == "moonmold.editable-design.v17")
    click(studio, "编辑轮廓")
    wait(() => {
      call(locate(edit, "summary:has-text('复用草图')"), "click", [])
    })
    |> ignore
    click(
      locate(edit, "details:has(summary:has-text('复用草图'))"),
      "并集",
    )
    ready(locate(edit, ".sketch-report:has-text('452.389')"))
    wait(() => {
      call(canvas, "tap", [
        obj([("position", obj([("x", v(x + 50)), ("y", v(y - 20))]))]),
      ])
    })
    |> ignore
    ready(locate(edit, "button.primary:disabled"))
    click(edit, "撤回草图")
    ready(locate(edit, ".sketch-report:has-text('452.389')"))
    shot(page, root + "/shared-touch")
    click(edit, "预览实体")
    click(studio, "应用修订")
    return
  }
  click(edit, "Two-hole link")
  ready(locate(edit, ".sketch-report:has-text('3 / 5')"))
  ready(locate(edit, ".ft-foot span:has-text('DOF 0')"))
  shot(page, root + "/regions-link")
  fill(edit, "#1 · Distance · P5 / P6 mm", "70")
  click(edit, "Undo sketch")
  ready(locate(edit, ".sketch-report:has-text('2385.611')"))
  fill(edit, "#1 · Distance · P5 / P6 mm", "100")
  click(edit, "Regions")
  click(edit, "Clear selection")
  assert_true(
    @host.truthy(
      wait(() => call(locate(edit, "button.primary"), "isDisabled", [])),
    ),
  )
  click(edit, "Undo sketch")
  ready(locate(edit, ".sketch-report:has-text('3 / 5')"))
  shot(page, root + "/regions-picked")
  click(edit, "Preview solid")
  ready(locate(studio, "button:has-text('Revise solid')"))
  shot(page, root + "/regions-preview")
  click(studio, "Apply revision")
  let file = root + "/link.design.json"
  let doc = download(page, studio, "Save design", file)
  assert_true(text(doc, "schema") == "moonmold.editable-design.v17")
  assert_true(
    text(doc, "changes.0.actions.0.layers.0.drawing.plan.rules.0.value") ==
    "100",
  )
  let scene = download(page, studio, "Download file", root + "/link.scene.json")
  click(studio, "Undo")
  click(studio, "Redo")
  let redo = download(
    page,
    studio,
    "Save design",
    root + "/link-redo.design.json",
  )
  assert_true(text(redo, "head") == text(doc, "head"))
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
    root + "/link-replay.scene.json",
  )
  call_void(prop(api, "dependency_1"), "deepEqual", [scene, replay])
  click(studio, "Edit profile")
  click(edit, "Constraints")
  fill(edit, "#1 · Distance · P5 / P6 mm", "80")
  click(edit, "Preview solid")
  click(studio, "Apply revision")
  click(studio, "Edit profile")
  for (name, area) in [("Union", "628.319"), ("Cut", "263.894")] {
    wait(() => {
      call(locate(edit, "summary:has-text('Reuse sketch')"), "click", [])
    })
    |> ignore
    click(locate(edit, "details:has(summary:has-text('Reuse sketch'))"), name)
    click(edit, "Clear selection")
    ready(locate(edit, "button.primary:disabled"))
    wait(() => {
      call(
        locate(edit, ".sketch-cells button:has-text('" + area + "')"),
        "click",
        [],
      )
    })
    |> ignore
    ready(locate(edit, ".sketch-report:has-text('1 / 5')"))
    shot(page, root + "/shared-" + name)
    click(edit, "Edit source sketch g1")
  }
  click(edit, "Constraints")
  fill(edit, "#1 · Distance · P5 / P6 mm", "90")
  click(edit, "Preview solid")
  click(studio, "Apply revision")
  let path = root + "/shared-link.design.json"
  let saved = download(page, studio, "Save design", path)
  assert_true(text(saved, "schema") == "moonmold.editable-design.v19")
  let solid = download(
    page,
    studio,
    "Download file",
    root + "/shared.scene.json",
  )
  click(studio, "Back")
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(path)]))
  |> ignore
  click(studio, "Model")
  let again = download(
    page,
    studio,
    "Download file",
    root + "/shared-replay.scene.json",
  )
  call_void(prop(api, "dependency_1"), "deepEqual", [solid, again])
}
