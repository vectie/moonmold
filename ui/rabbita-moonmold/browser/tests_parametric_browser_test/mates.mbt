///|
async fn check_stand(
  page : V,
  root : String,
  url : String,
  small : Bool,
) -> Unit {
  let start = "fixtures/adjustable-stand.design.json"
  wait(() => call(page, "goto", [v(url)])) |> ignore
  let studio = locate(page, "dialog.design:not(.ft):not(.ai-model)")
  let panel = locate(page, "dialog.mate-editor")
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(start)]))
  |> ignore
  click(studio, if small { "建模" } else { "Model" })
  wait(() => call(locate(studio, "[data-instance=i5]"), "click", [])) |> ignore
  click(studio, if small { "配合" } else { "Mates" })
  if small {
    fill(panel, "位置 · °", "48")
    click(panel, "实体检查")
    ready(locate(panel, "output:has-text('世界坐标')"))
    shot(page, root + "/solid-touch")
    click(panel, "检查行程")
    ready(locate(panel, "output:has-text('13 个姿态')"))
    ready(locate(panel, "output:has-text('最小间隙范围')"))
    shot(page, root + "/stand-touch")
    click(panel, "预览配合")
    click(studio, "应用修订")
    return
  }
  fill(panel, "Position · °", "80")
  ready(locate(panel, "output:has-text('Check limits')"))
  fill(panel, "Position · °", "20")
  let box = wait(() => call(locate(panel, "canvas"), "boundingBox", []))
  let x = scalar(box, "x") + scalar(box, "width") * 0.12
  let y = scalar(box, "y") + scalar(box, "height") / 2
  let mouse = prop(page, "mouse")
  wait(() => call(mouse, "move", [v(x), v(y)])) |> ignore
  wait(() => call(mouse, "down", [])) |> ignore
  wait(() => call(mouse, "move", [v(x + scalar(box, "width") * 0.76), v(y)]))
  |> ignore
  wait(() => call(mouse, "up", [])) |> ignore
  ready(locate(panel, "output:has-text('75°')"))
  click(panel, "Check solids")
  ready(locate(panel, "output:has-text('world coordinates')"))
  shot(page, root + "/solid-stand")
  click(panel, "Check range")
  ready(locate(panel, "output:has-text('Minimum gap bounds')"))
  ready(
    locate(
      panel, "output:has-text('13 poses · interference 0 · touch 0 · unresolved 0'):has-text('104 pair checks'):has-text('Gap 0.5 mm')",
    ),
  )
  shot(page, root + "/stand-mate")
  click(panel, "Preview mate")
  ready(locate(studio, "p.ft-evidence:has-text('75°')"))
  shot(page, root + "/stand-preview")
  click(studio, "Apply revision")
  wait(() => call(locate(studio, "[data-instance=i1]"), "click", [])) |> ignore
  click(studio, "Resize +X")
  fill(studio, "Width", "114")
  click(studio, "Finish")
  click(studio, "Apply revision")
  let file = root + "/stand.design.json"
  let saved = download(page, studio, "Save design", file)
  assert_true(text(saved, "schema") == "moonmold.editable-design.v11")
  let scene = download(
    page,
    studio,
    "Download file",
    root + "/stand.scene.json",
  )
  assert_true(text(scene, "objects.3.shape.0") == "Transform")
  assert_true(text(scene, "objects.3.shape.2.3") == "120")
  assert_true(text(scene, "objects.4.shape.2.1.1") == "90")
  assert_true(text(scene, "objects.5.shape.2.1.1") == "90")
  assert_true(
    (scalar(get(scene, "objects.4.shape.1.y"), "z") - 0.965925826).abs() <
    0.000001,
  )
  shot(page, root + "/stand-wide")
  choose(studio, "Review file", "scene-manifest.json")
  let manifest = download(
    page,
    studio,
    "Download file",
    root + "/stand-manifest.json",
  )
  assert_true(scalar(prop(manifest, "objects"), "length") == 6)
  for part in @host.entries(prop(manifest, "objects")) {
    for field in ["boundary_edges", "nonmanifold_edges", "orientation_errors"] {
      assert_true(scalar(prop(part, "topology"), field) == 0)
    }
  }
  click(studio, "Undo")
  click(studio, "Redo")
  let redo = download(
    page,
    studio,
    "Save design",
    root + "/stand-redo.design.json",
  )
  assert_true(text(saved, "head") == text(redo, "head"))
  wait(() => call(page, "goto", [v(url)])) |> ignore
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(file)]))
  |> ignore
  click(studio, "Model")
  let replay = download(
    page,
    studio,
    "Download file",
    root + "/stand-offline.scene.json",
  )
  call_void(prop(api, "dependency_1"), "deepEqual", [scene, replay])
  wait(() => call(locate(studio, "[data-instance=i5]"), "click", [])) |> ignore
  click(studio, "Changes")
  click(locate(studio, ".d-steps"), "Mates")
  click(panel, "Release mate")
  click(studio, "Apply revision")
  click(studio, "Model")
  let released = download(
    page,
    studio,
    "Download file",
    root + "/stand-released.scene.json",
  )
  call_void(prop(api, "dependency_1"), "deepEqual", [scene, released])
  click(studio, "Mates")
  choose(panel, "Mate type", "slider")
  choose(panel, "Parent part", "i6")
  ready(locate(panel, "output:has-text('Mate cycle')"))
  choose(panel, "Parent part", "i4")
  choose(panel, "Parent datum", "Z")
  choose(panel, "Part datum", "1:0:mid")
  fill(panel, "Position · mm", "12")
  click(panel, "Preview mate")
  click(studio, "Apply revision")
  let slider = download(
    page,
    studio,
    "Download file",
    root + "/stand-slide.scene.json",
  )
  assert_true(text(slider, "objects.4.shape.0") == "Move")
  assert_true(text(slider, "objects.4.shape.1.x") == "24")
  click(studio, "Undo")
  wait(() => call(page, "goto", [v(url)])) |> ignore
  wait(() => call(locate(page, "#wb-new-box"), "click", [])) |> ignore
  click(studio, "Finish")
  click(studio, "Mates")
  click(panel, "Preview mate")
  click(studio, "Apply revision")
  click(studio, "Box")
  click(studio, "Finish")
  click(studio, "Apply revision")
  wait(() => call(locate(studio, "[data-instance=i2]"), "click", [])) |> ignore
  click(studio, "Mates")
  choose(panel, "Mate type", "distance")
  choose(panel, "Parent datum", "+Z")
  choose(panel, "Part datum", "-Z")
  choose(panel, "Driven size", "width")
  fill(panel, "Ratio", "0.5")
  fill(panel, "Distance · mm", "-1")
  click(panel, "Check solids")
  ready(locate(panel, ".mate-check:has-text('Interference')"))
  shot(page, root + "/solid-interference")
  fill(panel, "Distance · mm", "0")
  assert_true(
    @host.number(
      wait(() => call(locate(panel, ".mate-check:empty"), "count", [])),
    ) ==
    1,
  )
  click(panel, "Check solids")
  ready(locate(panel, ".mate-check:has-text('Touching')"))
  fill(panel, "Distance · mm", "8")
  click(panel, "Check solids")
  ready(locate(panel, ".mate-check:has-text('Gap 8 mm')"))
  shot(page, root + "/solid-gap")
  click(panel, "Preview mate")
  click(studio, "Apply revision")
  let stacked = download(
    page,
    studio,
    "Download file",
    root + "/stand-plates.scene.json",
  )
  let top = get(stacked, "objects.1.shape")
  let base = get(stacked, "objects.0.shape.2")
  assert_true(scalar(prop(top, "2"), "1") == scalar(base, "1") / 2)
  assert_true(scalar(prop(top, "1"), "z") == scalar(base, "3") + 8)
  click(studio, "Back")
}
