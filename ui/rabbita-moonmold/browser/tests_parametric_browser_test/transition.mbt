///|
async fn check_transition(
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
  let path = root + label("/transition", "/transition-touch")
  let studio = locate(page, "dialog.design:not(.ft)")
  let edit = locate(page, "dialog.geo")
  wait(() => call(locate(page, "#wb-new-geometry"), label("click", "tap"), []))
  |> ignore
  choose(edit, label("Operation", "操作"), "11")
  let first = locate(edit, ".bridge-join:has-text('1 G2')")
  let active = locate(edit, "button.primary:enabled")
  ready(active)
  let flip = label("Reverse interval", "反向区间")
  click(edit, flip)
  ready(locate(edit, ".bridge-repair"))
  ready(locate(edit, "button.primary:disabled"))
  shot(page, path + "-repair")
  click(edit, flip)
  choose(edit, label("Continuity", "连续性"), "1")
  ready(locate(edit, ".bridge-join:has-text('G1')"))
  choose(edit, label("Continuity", "连续性"), "2")
  ready(first)
  fill(edit, label("Trim bow %", "裁剪弯度 %"), "7")
  ready(active)
  let sources = label("Source sheets", "来源曲面")
  wait(() => {
    call(locate(edit, "summary:has-text('" + sources + "')"), "click", [])
  })
  |> ignore
  let file1 = path + ".parent.sheet.json"
  let parent = download(
    page,
    edit,
    label("Save selected parent", "保存选中父曲面"),
    file1,
  )
  assert_true(text(parent, "0") == "Shift")
  let input = locate(edit, ".bridge-input")
  wait(() => call(input, "setInputFiles", [v(path + "-repair.png")])) |> ignore
  ready(
    locate(
      edit,
      "small:has-text('" +
      label("previous sheet", "原曲面仍然有效") +
      "')",
    ),
  )
  ready(active)
  wait(() => call(input, "setInputFiles", [v(file1)])) |> ignore
  wait(() => {
    call(
      locate(
        edit,
        "button:has-text('" +
        label("Use sketch patch", "改用草图曲面") +
        "')",
      ),
      "waitFor",
      [obj([("state", v("attached"))])],
    )
  })
  |> ignore
  ready(first)
  let side = label("Parent", "父曲面")
  let canvas = locate(edit, "canvas")
  let box = wait(() => call(canvas, "boundingBox", []))
  let w = scalar(box, "width")
  let h = scalar(box, "height")
  let r = ((w - 44) / 55.86).min((h - 52) / 28.62)
  let x = scalar(box, "x") + w / 2 + 7.77 * r
  let y = scalar(box, "y") + h / 2 - 4.27 * r
  wait(() => {
    call(prop(page, label("mouse", "touchscreen")), label("click", "tap"), [
      v(x),
      v(y),
    ])
  })
  |> ignore
  let picker = call(edit, "getByLabel", [v(side), obj([("exact", v(true))])])
  assert_true(string(wait(() => call(picker, "inputValue", []))) == "1")
  ready(active)
  wait(() => {
    call(
      call(locate(edit, ".ft-form select"), "first", []),
      "scrollIntoViewIfNeeded",
      [],
    )
  })
  |> ignore
  shot(page, path)
  if !small && text(global_value("process"), "env.MOONMOLD_FACE_AI") == "1" {
    wait(() => call(locate(edit, "summary:has-text('Ask AI')"), "click", []))
    |> ignore
    fill(edit, "Describe one change", "Set end 2 to G2 with tangent scale 0.8")
    click(edit, "Suggest edit")
    wait(() => {
      call(locate(edit, ".direct-note"), "waitFor", [
        obj([("timeout", v(70000))]),
      ])
    })
    |> ignore
  } else {
    fill(edit, label("Tangent scale", "切向比例"), "0.8")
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
  assert_true(text(shape, "0") == "Transition")
  assert_true(scalar(get(shape, "1.last.join"), "scale") == 0.8)
  assert_true(text(shape, "1.first.parent.0") == "Shift")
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
  assert_true((scalar(obj0, "volume_mm3") - 576.19914618).abs() < 0.00001)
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
  ready(first)
  wait(() => {
    call(locate(edit, "summary:has-text('" + sources + "')"), "click", [])
  })
  |> ignore
  let result = download(
    page,
    edit,
    label("Save open sheet", "保存开放曲面"),
    path + ".sheet.json",
  )
  assert_true(text(result, "0") == "BlendTrims")
  assert_true(text(result, "1.0") == "Shift")
  assert_true(scalar(get(result, "4"), "scale") == 0.8)
  choose(edit, side, "1")
  fill(edit, label("Trim bow %", "裁剪弯度 %"), "-8")
  ready(active)
  ready(first)
  wait(() => {
    call(locate(edit, "summary:has-text('" + sources + "')"), "click", [])
  })
  |> ignore
  let revision = download(
    page,
    edit,
    label("Save open sheet", "保存开放曲面"),
    path + ".revised.sheet.json",
  )
  assert_true(text(revision, "1.0") == "Shift")
  let pole = get(revision, "3.1.2.0.edges.3.poles.1.point")
  assert_true((scalar(pole, "x") - 0.17).abs() < 0.000001)
}
