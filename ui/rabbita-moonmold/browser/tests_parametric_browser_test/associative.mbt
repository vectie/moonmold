///|
async fn check_associative(
  page : V,
  root : String,
  url : String,
  small : Bool,
) -> Unit {
  wait(() => call(page, "goto", [v(url)])) |> ignore
  let studio = locate(page, "dialog.design:not(.ft)")
  let editor = locate(page, "dialog.geo")
  let picker = locate(page, "dialog.topo")
  wait(() => call(locate(page, "#wb-new-box"), "click", [])) |> ignore
  click(studio, if small { "完成" } else { "Finish" })
  if !small {
    click(studio, "Cylinder")
    fill(studio, "Diameter", "8")
    fill(studio, "X", "40")
    fill(studio, "Y", "25")
    click(studio, "Finish")
    click(studio, "Apply revision")
    wait(() => call(locate(studio, "[data-instance=i1]"), "click", []))
    |> ignore
  }
  click(studio, if small { "选择几何" } else { "Pick geometry" })
  wait(() => {
    call(locate(picker, "canvas"), if small { "tap" } else { "click" }, [])
  })
  |> ignore
  click(picker, if small { "使用基准" } else { "Use datum" })
  wait(() => call(locate(editor, ".geo-relations > summary"), "click", []))
  |> ignore
  if small {
    choose(editor, "轮廓来源", "1")
    choose(editor, "终止条件", "1")
    choose(picker, "几何元素", "0")
    click(picker, "使用基准")
    fill(editor, "沿面法向偏移", "-1")
    let result = locate(editor, ".geo-linked-output:has-text('局部 Z  -4')")
    ready(result)
    wait(() => call(result, "scrollIntoViewIfNeeded", [])) |> ignore
    shot(page, root + "/link-touch")
    click(editor, "预览实体")
    click(studio, "应用修订")
    let doc = download(
      page,
      studio,
      "保存设计",
      root + "/blind.design.json",
    )
    assert_true(text(doc, "schema") == "moonmold.editable-design.v22")
    assert_true(
      @host.same(get(doc, "changes.1.actions.0.layers.0.shift.z"), v(0)),
    )
    return
  }
  choose(editor, "Profile source", "1")
  choose(editor, "End condition", "3")
  choose(editor, "Source part", "i2")
  click(editor, "Pick coaxial axis")
  choose(picker, "Entity", "1")
  click(picker, "Use datum")
  wait(() => {
    call(locate(editor, "summary:has-text('Link dimension')"), "click", [])
  })
  |> ignore
  click(editor, "Pick reference")
  choose(picker, "Entity", "1")
  click(picker, "Use datum")
  fill(editor, "Allowance", "0.2")
  ready(locate(editor, ".geo-linked-output:has-text('Diameter 8.2 mm')"))
  shot(page, root + "/link-drive")
  click(editor, "Preview solid")
  ready(locate(studio, "small:has-text('Through all')"))
  shot(page, root + "/link-review")
  click(studio, "Apply revision")
  let file = root + "/shaft.design.json"
  let doc = download(page, studio, "Save design", file)
  assert_true(text(doc, "schema") == "moonmold.editable-design.v22")
  let scene = download(
    page,
    studio,
    "Download file",
    root + "/shaft.scene.json",
  )
  click(studio, "Undo")
  ready(locate(studio, "button:has-text('Redo'):enabled"))
  click(studio, "Redo")
  let redo = download(
    page,
    studio,
    "Save design",
    root + "/shaft-redo.design.json",
  )
  assert_true(text(doc, "head") == text(redo, "head"))
  click(studio, "Back")
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(file)]))
  |> ignore
  click(studio, "Model")
  let reopened = download(
    page,
    studio,
    "Download file",
    root + "/shaft-replay.scene.json",
  )
  call_void(prop(api, "dependency_1"), "deepEqual", [scene, reopened])
  wait(() => call(locate(studio, "[data-instance=i2]"), "click", [])) |> ignore
  click(studio, "Pick geometry")
  choose(picker, "Entity", "1")
  ready(locate(picker, ".geo-uses:has-text('Used by i1 · g1')"))
  shot(page, root + "/link-consumers")
  click(picker, "Cancel")
  click(studio, "Features")
  let edit = locate(page, "dialog.ft:not(.geo)")
  fill(edit, "Diameter", "10")
  click(edit, "Preview features")
  click(studio, "Apply revision")
  let changed = download(
    page,
    studio,
    "Download file",
    root + "/shaft-wide.scene.json",
  )
  assert_true(text(changed, "objects.0.shape.2.2.0.2.2.2.1") == "10.2")
}
