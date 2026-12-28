///|
async fn check_trimmed_panel(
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
  let path = root + label("/panel", "/panel-touch")
  let studio = locate(page, "dialog.design:not(.ft)")
  let edit = locate(page, "dialog.geo")
  wait(() => call(locate(page, "#wb-new-geometry"), label("click", "tap"), []))
  |> ignore
  choose(edit, label("Operation", "操作"), "9")
  click(edit, label("Add oval", "添加椭圆"))
  click(edit, label("Add outline", "添加轮廓"))
  let l1 = label("Edit L1", "编辑 L1")
  let l2 = label("Edit L2", "编辑 L2")
  wait(() => call(locate(edit, "summary:has-text('" + l2 + "')"), "click", []))
  |> ignore
  choose(edit, label("L2 edges", "L2 边线"), "1")
  wait(() => call(locate(edit, "summary:has-text('" + l1 + "')"), "click", []))
  |> ignore
  fill(edit, "L1 X %", "72")
  ready(locate(edit, "button.primary:disabled"))
  shot(page, path + "-repair")
  fill(edit, "L1 X %", "28")
  ready(locate(edit, "button.primary:enabled"))
  if !small {
    let canvas = locate(edit, "canvas")
    wait(() => call(canvas, "scrollIntoViewIfNeeded", [])) |> ignore
    let bounds = wait(() => call(canvas, "boundingBox", []))
    let w = scalar(bounds, "width")
    let h = scalar(bounds, "height")
    let k = ((w - 84) / 48).min((h - 84) / 30)
    let x = scalar(bounds, "x") + w / 2 - 0.22 * 48 * k
    let y = scalar(bounds, "y") + h / 2
    let mouse = prop(page, "mouse")
    wait(() => call(mouse, "move", [v(x), v(y)])) |> ignore
    wait(() => call(mouse, "down", [])) |> ignore
    wait(() => call(mouse, "move", [v(x + 0.04 * 48 * k), v(y)])) |> ignore
    wait(() => call(mouse, "up", [])) |> ignore
    wait(() => call(locate(edit, "summary:has-text('" + l1 + "')"), "click", []))
    |> ignore
    let field = call(edit, "getByLabel", [
      v("L1 X %"),
      obj([("exact", v(true))]),
    ])
    assert_true(
      (@host.number(wait(() => call(field, "inputValue", []))) - 32).abs() < 0.4,
    )
  }
  let ai = !small &&
    text(global_value("process"), "env.MOONMOLD_FACE_AI") == "1"
  if ai {
    wait(() => call(locate(edit, "summary:has-text('Ask AI')"), "click", []))
    |> ignore
    fill(edit, "Describe one change", "Restore L1")
    click(edit, "Suggest edit")
    wait(() => {
      call(locate(edit, ".direct-note"), "waitFor", [
        obj([("timeout", v(70000))]),
      ])
    })
    |> ignore
  } else {
    click(edit, label("Restore L1", "恢复 L1"))
  }
  let again = label("Trim again L1", "重新裁剪 L1")
  let restored = locate(edit, "button:has-text('" + again + "')")
  wait(() => call(restored, "scrollIntoViewIfNeeded", [])) |> ignore
  shot(page, path + "-restored")
  click(edit, again)
  let target = locate(
    edit,
    "button:has-text('" + label("Restore L2", "恢复 L2") + "')",
  )
  wait(() => call(target, "scrollIntoViewIfNeeded", [])) |> ignore
  shot(page, path)
  click(edit, label("Preview solid", "预览实体"))
  click(studio, label("Apply revision", "应用修订"))
  let file = path + ".design.json"
  let saved = download(page, studio, label("Save design", "保存设计"), file)
  let key = "changes.0.actions.0.layers.0.form"
  assert_true(text(saved, key + ".0") == "Panel")
  assert_true(text(saved, key + ".4.loops.1.curve.0") == "Outline")
  wait(() => call(page, "goto", [v(url)])) |> ignore
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(file)]))
  |> ignore
  wait(() => call(locate(studio, "[data-instance=i1]"), "click", [])) |> ignore
  click(studio, label("Model", "建模"))
  choose(studio, label("Review file", "审查文件"), "scene-manifest.json")
  let report = download(
    page,
    studio,
    label("Download file", "下载文件"),
    path + ".report.json",
  )
  let volume = scalar(get(report, "objects.0"), "volume_mm3")
  assert_true(volume > 1500 && volume < 1640)
  let topology = get(report, "objects.0.topology")
  for field in ["boundary_edges", "nonmanifold_edges", "orientation_errors"] {
    assert_true(scalar(topology, field) == 0)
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
  click(studio, label("Edit profile", "编辑轮廓"))
  click(edit, label("Restore L2", "恢复 L2"))
  fill(edit, "X2 Y2", "10")
  fill(edit, label("Normal thickness (mm)", "法向厚度（mm）"), "-1.2")
  click(edit, label("Preview solid", "预览实体"))
  click(studio, label("Apply revision", "应用修订"))
  let revised = download(
    page,
    studio,
    label("Save design", "保存设计"),
    path + "-revised.design.json",
  )
  let op = get(revised, "changes.1.actions.0.layers.0.form")
  assert_true(
    scalar(get(op, "1"), "4") == 10 && scalar(get(op, "4"), "thickness") == -1.2,
  )
  assert_true(
    @host.truthy(get(op, "4.loops.1.restored")) &&
    !@host.truthy(get(op, "4.loops.0.restored")),
  )
  click(studio, label("Undo", "撤销"))
  let redo = label("Redo", "重做")
  ready(locate(studio, "button:has-text('" + redo + "'):enabled"))
  click(studio, redo)
  let redone = download(
    page,
    studio,
    label("Save design", "保存设计"),
    path + "-redo.design.json",
  )
  assert_true(text(redone, "head") == text(revised, "head"))
}
