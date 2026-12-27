///|
async fn check_topology(
  page : V,
  root : String,
  url : String,
  small : Bool,
) -> Unit {
  wait(() => call(page, "goto", [v(url)])) |> ignore
  let studio = locate(page, "dialog.design:not(.ft)")
  let picker = locate(page, "dialog.topo")
  let editor = locate(page, "dialog.geo")
  wait(() => call(locate(page, "#wb-new-box"), "click", [])) |> ignore
  click(studio, if small { "完成" } else { "Finish" })
  click(studio, if small { "选择几何" } else { "Pick geometry" })
  let canvas = locate(picker, "canvas")
  if small {
    wait(() => call(canvas, "tap", [])) |> ignore
    ready(locate(picker, ".topo-z"))
    shot(page, root + "/topology-touch")
    click(picker, "使用基准")
    ready(locate(editor, "summary:has-text('平面')"))
    click(editor, "取消")
    return
  }
  click(picker, "Edge")
  choose(picker, "Entity", "0")
  ready(
    locate(
      picker, "div:text-is('Edge tangent') , strong:text-is('Edge tangent')",
    ),
  )
  shot(page, root + "/topology-edge")
  click(picker, "Vertex")
  choose(picker, "Entity", "1")
  ready(locate(picker, "strong:text-is('Vertex')"))
  click(picker, "Face")
  wait(() => call(canvas, "click", [])) |> ignore
  ready(locate(picker, ".topo-z"))
  shot(page, root + "/topology-face")
  click(picker, "Use datum")
  let summary = locate(editor, "summary:has-text('Workplane')")
  wait(() => call(summary, "click", [])) |> ignore
  click(editor, "Pick geometry")
  ready(locate(picker, ".topo-z"))
  click(picker, "Cancel")
  click(editor, "Preview solid")
  click(studio, "Apply revision")
  let file = root + "/topology.design.json"
  let doc = download(page, studio, "Save design", file)
  assert_true(text(doc, "schema") == "moonmold.editable-design.v22")
  assert_true(
    text(doc, "changes.1.actions.0.layers.0.anchor").has_prefix("topo:"),
  )
  let scene = download(
    page,
    studio,
    "Download file",
    root + "/topology.scene.json",
  )
  click(studio, "Undo")
  ready(locate(studio, "button:has-text('Redo'):enabled"))
  click(studio, "Redo")
  let redone = download(
    page,
    studio,
    "Save design",
    root + "/topology-redo.design.json",
  )
  assert_true(text(redone, "head") == text(doc, "head"))
  click(studio, "Back")
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(file)]))
  |> ignore
  click(studio, "Model")
  let again = download(
    page,
    studio,
    "Download file",
    root + "/topology-replay.scene.json",
  )
  call_void(prop(api, "dependency_1"), "deepEqual", [scene, again])
  wait(() => call(locate(studio, "[data-instance=i1]"), "click", [])) |> ignore
  click(studio, "Pick geometry")
  let producer = locate(picker, "option:has-text('g1/top')")
  let option = wait(() => call(producer, "getAttribute", [v("value")]))
  choose(picker, "Entity", string(option))
  shot(page, root + "/topology-producer")
  click(picker, "Edit g1 · Extrude")
  fill(editor, "Height", "12")
  click(editor, "Preview solid")
  click(studio, "Apply revision")
  let changed = download(
    page,
    studio,
    "Save design",
    root + "/topology-edited.design.json",
  )
  assert_true(text(changed, "changes.2.actions.0.layers.0.form.1") == "12")
  assert_true(
    text(changed, "changes.2.actions.0.layers.0.anchor") ==
    text(doc, "changes.1.actions.0.layers.0.anchor"),
  )
  wait(() => call(page, "goto", [v(url)])) |> ignore
  wait(() => {
    call(locate(page, "#layout-file"), "setInputFiles", [
      v("fixtures/adjustable-stand.design.json"),
    ])
  })
  |> ignore
  click(studio, "Model")
  wait(() => call(locate(studio, "[data-instance=i5]"), "click", [])) |> ignore
  click(studio, "Mates")
  let panel = locate(page, "dialog.mate-editor")
  click(panel, "Pick geometry · Parent datum")
  choose(picker, "Entity", "1")
  ready(locate(picker, "strong:text-is('Cylinder axis')"))
  shot(page, root + "/topology-axis")
  click(picker, "Use datum")
  shot(page, root + "/topology-mate")
  click(panel, "Preview mate")
  click(studio, "Apply revision")
  let m = download(
    page,
    studio,
    "Save design",
    root + "/topology-mate.design.json",
  )
  assert_true(text(m, "schema") == "moonmold.editable-design.v22")
}
