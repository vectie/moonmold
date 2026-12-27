///|
async fn check_step(
  page : V,
  root : String,
  url : String,
  small : Bool,
) -> Unit {
  wait(() => call(page, "goto", [v(url)])) |> ignore
  let input = locate(page, "#layout-file")
  let studio = locate(page, "dialog.design:not(.ft)")
  wait(() => {
    call(input, "setInputFiles", [v("fixtures/geometry/plate-pair.stp")])
  })
  |> ignore
  wait(() => call(locate(studio, "[data-instance=i2]"), "click", [])) |> ignore
  click(studio, if small { "配合" } else { "Mates" })
  let panel = locate(page, "dialog.mate-editor")
  let check = if small { "实体检查" } else { "Check solids" }
  let kind = if small { "配合类型" } else { "Mate type" }
  click(panel, check)
  ready(locate(panel, ".mate-check:has-text('8 mm')"))
  shot(page, root + (if small { "/step-pair-touch" } else { "/step-pair" }))
  choose(panel, kind, "fixed")
  assert_true(
    @host.number(
      wait(() => call(locate(panel, ".mate-check:empty"), "count", [])),
    ) ==
    1,
  )
  click(panel, check)
  ready(locate(panel, ".mate-check:has-text('6898.407')"))
  choose(panel, kind, "current")
  click(panel, check)
  ready(locate(panel, ".mate-check:has-text('8 mm')"))
  click(panel, if small { "取消" } else { "Cancel" })
  click(studio, if small { "返回" } else { "Back" })
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  let picker = locate(page, "dialog.topo")
  let edit = locate(page, "dialog.geo")
  let path = "fixtures/geometry/plate.step"
  wait(() => call(input, "setInputFiles", [v(path)])) |> ignore
  click(studio, if small { "选择几何" } else { "Pick geometry" })
  let item = locate(picker, "option:has-text('step/402/0')")
  choose(
    picker,
    if small {
      "几何元素"
    } else {
      "Entity"
    },
    string(wait(() => call(item, "getAttribute", [v("value")]))),
  )
  shot(page, root + (if small { "/step-picker-touch" } else { "/step-picker" }))
  click(picker, if small { "编辑面" } else { "Edit face" })
  fill(edit, if small { "直径 mm" } else { "Diameter mm" }, "10")
  ready(locate(edit, ".direct-volume:has-text('-169.646')"))
  shot(page, root + (if small { "/step-touch" } else { "/step-edit" }))
  click(edit, if small { "预览实体" } else { "Preview solid" })
  click(studio, if small { "应用修订" } else { "Apply revision" })
  if small {
    return
  }
  let saved = root + "/plate-step.design.json"
  let doc = download(page, studio, "Save design", saved)
  let original = wait(() => {
    call(prop(api, "dependency_3"), "readFile", [v(path), v("utf8")])
  })
  assert_true(
    text(doc, "schema") == "moonmold.editable-design.v21" &&
    text(doc, "source") == string(original),
  )
  let scene = download(
    page,
    studio,
    "Download file",
    root + "/plate-step.scene.json",
  )
  click(studio, "Back")
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  wait(() => call(input, "setInputFiles", [v(saved)])) |> ignore
  click(studio, "Model")
  let replay = download(
    page,
    studio,
    "Download file",
    root + "/plate-step-replay.scene.json",
  )
  call_void(prop(api, "dependency_1"), "deepEqual", [scene, replay])
  choose(studio, "Review file", "model.step")
  let event = call(page, "waitForEvent", [v("download")])
  click(studio, "Download file")
  let file = wait(() => event)
  let output = root + "/edited.stp"
  wait(() => call(file, "saveAs", [v(output)])) |> ignore
  click(studio, "Back")
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  wait(() => call(input, "setInputFiles", [v(output)])) |> ignore
  choose(studio, "Review file", "scene-manifest.json")
  let report = download(
    page,
    studio,
    "Download file",
    root + "/plate-step.report.json",
  )
  assert_true(
    (scalar(get(report, "objects.0"), "volume_mm3") - 6728.76110196).abs() <
    0.00001,
  )
}
