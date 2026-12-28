///|
async fn check_sleeve(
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
  wait(() => call(page, "goto", [v(url)])) |> ignore
  let path = root + label("/sleeve", "/sleeve-touch")
  let studio = locate(page, "dialog.design:not(.ft)")
  let edit = locate(page, "dialog.geo")
  wait(() => call(locate(page, "#wb-new-geometry"), label("click", "tap"), []))
  |> ignore
  choose(edit, label("Operation", "操作"), "10")
  click(edit, label("Add oval", "添加椭圆"))
  let l1 = label("Edit L1", "编辑 L1")
  wait(() => call(locate(edit, "summary:has-text('" + l1 + "')"), "click", []))
  |> ignore
  fill(edit, "L1 X %", "105")
  ready(locate(edit, "button.primary:enabled"))
  shot(page, path)
  let middle = label("Middle radius change (mm)", "中部半径增量（mm）")
  fill(edit, middle, "-10")
  ready(locate(edit, "button.primary:disabled"))
  fill(edit, middle, "0")
  if !small && text(global_value("process"), "env.MOONMOLD_FACE_AI") == "1" {
    wait(() => call(locate(edit, "summary:has-text('Ask AI')"), "click", []))
    |> ignore
    fill(edit, "Describe one change", "Set the middle radius change to 1 mm")
    click(edit, "Suggest edit")
    wait(() => {
      call(locate(edit, ".direct-note"), "waitFor", [
        obj([("timeout", v(70000))]),
      ])
    })
    |> ignore
  } else {
    fill(edit, middle, "1")
  }
  click(edit, label("Preview solid", "预览实体"))
  let apply = label("Apply revision", "应用修订")
  wait(() => {
    call(
      locate(studio, "button:has-text('" + apply + "'):enabled"),
      "waitFor",
      [obj([("timeout", v(45000))])],
    )
  })
  |> ignore
  click(studio, apply)
  let file = path + ".design.json"
  let saved = download(page, studio, label("Save design", "保存设计"), file)
  let shape = get(saved, "changes.0.actions.0.layers.0.form")
  assert_true(text(shape, "0") == "Sleeve" && scalar(shape, "1") == 1)
  assert_true(scalar(get(shape, "2.loops.0.curve"), "1") == 1.05)
  wait(() => call(page, "goto", [v(url)])) |> ignore
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(file)]))
  |> ignore
  let object = locate(studio, "[data-instance=i1]")
  wait(() => call(object, "waitFor", [obj([("timeout", v(45000))])])) |> ignore
  wait(() => call(object, "click", [])) |> ignore
  click(studio, label("Model", "建模"))
  choose(studio, label("Review file", "审查文件"), "scene-manifest.json")
  let report = download(
    page,
    studio,
    label("Download file", "下载文件"),
    path + ".report.json",
  )
  let obj0 = get(report, "objects.0")
  assert_true(scalar(obj0, "volume_mm3") > 1800)
  for key in ["boundary_edges", "nonmanifold_edges", "orientation_errors"] {
    assert_true(scalar(get(obj0, "topology"), key) == 0)
  }
  shot(page, path + "-solid")
  choose(studio, label("Review file", "审查文件"), "model.scene.json")
  ignore(
    download(
      page,
      studio,
      label("Download file", "下载文件"),
      path + ".scene.json",
    ),
  )
  choose(studio, label("Review file", "审查文件"), "model.step")
  let event = call(page, "waitForEvent", [v("download")])
  click(studio, label("Download file", "下载文件"))
  let step = wait(() => event)
  let file_name = path + ".step"
  wait(() => call(step, "saveAs", [v(file_name)])) |> ignore
  click(studio, label("Edit profile", "编辑轮廓"))
  let drawer = label("Check STEP copy", "核对 STEP 副本")
  wait(() => {
    call(locate(edit, "summary:has-text('" + drawer + "')"), "click", [])
  })
  |> ignore
  let picker = locate(edit, ".sheet-copy")
  wait(() => call(picker, "setInputFiles", [v(file_name)])) |> ignore
  let matched = locate(edit, ".sheet-matched")
  wait(() => call(matched, "waitFor", [obj([("timeout", v(30000))])])) |> ignore
  ready(locate(edit, ".sheet-result small:has-text('L1')"))
  wait(() => call(matched, "scrollIntoViewIfNeeded", [])) |> ignore
  shot(page, path + "-copy")
  let split = text(global_value("process"), "env.MOONMOLD_SPLIT_STEP")
  if !split.is_empty() {
    wait(() => call(picker, "setInputFiles", [v(split)])) |> ignore
    ready(locate(edit, ".sheet-matched:has-text('14 → 15')"))
    ready(locate(edit, ".sheet-result small:has-text('L1')"))
    shot(page, path + "-partition")
  }
  let rotated = text(global_value("process"), "env.MOONMOLD_ROTATED_STEP")
  if !rotated.is_empty() {
    wait(() => call(picker, "setInputFiles", [v(rotated)])) |> ignore
    ready(locate(edit, ".sheet-matched:has-text('14 → 12')"))
    let slots = locate(edit, ".sheet-result small:has-text('L1')")
    ready(slots)
    assert_true(
      string(wait(() => call(slots, "innerText", []))).has_suffix("7, 10, 9, 8"),
    )
    shot(page, path + "-meridian")
  }
  fill(edit, middle, "0")
  assert_true(@host.number(wait(() => call(matched, "count", []))) == 0)
  wait(() => call(picker, "setInputFiles", [v(file_name)])) |> ignore
  ready(locate(edit, ".sheet-mismatch"))
  click(edit, label("Restore L1", "恢复 L1"))
  ready(locate(edit, "button.primary:enabled"))
}
