///|
async fn check_guide_assembly(
  page : V,
  root : String,
  url : String,
  small : Bool,
) -> Unit {
  fn label(en : String, zh : String) -> String {
    if small {
      zh
    } else {
      en
    }
  }
  let path = root + label("/guides", "/guides-touch")
  let studio = locate(page, "dialog.design:not(.ft)")
  let picker = locate(page, "dialog.topo")
  let save = label("Save design", "保存设计")
  let model = label("Model", "建模")
  let release = label("Preview release", "预览解除关联")
  async fn open(file : String) {
    wait(() => call(page, "goto", [v(url)])) |> ignore
    wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(file)]))
    |> ignore
    wait(() => {
      call(locate(studio, "[data-instance=i1]"), "waitFor", [
        obj([("timeout", v(30000))]),
      ])
    })
    |> ignore
    click(studio, model)
  }
  open("fixtures/kernel/linked-handle.scene.json")
  let rebind = label("Rebind edge", "重新选择边")
  ready(locate(studio, "button:has-text('" + rebind + "')"))
  shot(page, path)
  click(studio, label("Loft guides", "放样导轨"))
  shot(page, path + "-controls")
  let initial = download(page, studio, save, path + "-initial.design.json")
  assert_true(text(initial, "schema") == "moonmold.editable-design.v23")
  click(studio, rebind)
  ready(
    locate(
      picker,
      "select[aria-label='" + label("Start vertex", "起点") + "']",
    ),
  )
  shot(page, path + "-edge")
  click(picker, label("Cancel", "取消"))
  click(studio, release)
  let apply = label("Apply revision", "应用修订")
  click(studio, apply)
  let file = path + ".design.json"
  let log = download(page, studio, save, file)
  assert_true(text(log, "schema") == "moonmold.editable-design.v23")
  assert_true(text(log, "changes.0.actions.0.edit.0") == "Release")
  open(file)
  ready(
    locate(
      studio,
      "button:has-text('" + label("Pick guide edge", "选择导轨边") + "')",
    ),
  )
  click(studio, label("Pick guide edge", "选择导轨边"))
  if text(global_value("process"), "env.MOONMOLD_FACE_AI") == "1" {
    let find = label("Ask AI to find an edge", "让 AI 查找边")
    wait(() => {
      call(locate(picker, "summary:has-text('" + find + "')"), "click", [])
    })
    |> ignore
    fill(
      picker,
      label("Describe one change", "描述一项修改"),
      label(
        "From (20, -8, 0) to (20, -8, 100) mm", "从 (20, -8, 0) 到 (20, -8, 100) mm",
      ),
    )
    click(picker, label("Suggest edit", "生成修改建议"))
    wait(() => {
      call(
        locate(
          picker,
          "text=" +
          label("Start at 20, -8, 0 mm", "从此处开始 20, -8, 0 mm"),
        ),
        "waitFor",
        [obj([("timeout", v(70000))])],
      )
    })
    |> ignore
    shot(page, path + "-suggested")
  } else {
    let option = locate(
      picker, "option:has-text('base/back'):has-text('base/right')",
    )
    choose(
      picker,
      label("Entity", "几何元素"),
      string(wait(() => call(option, "getAttribute", [v("value")]))),
    )
    let origin = locate(picker, "option:has-text('20, -8, 0 mm')")
    choose(
      picker,
      label("Start vertex", "起点"),
      string(wait(() => call(origin, "getAttribute", [v("value")]))),
    )
  }
  click(picker, label("Preview guide", "预览导轨"))
  click(studio, apply)
  ready(locate(studio, "button:has-text('" + rebind + "')"))
  let copy = label("Copy as new configuration", "复制为新配置")
  wait(() => {
    call(locate(studio, "summary:has-text('" + copy + "')"), "click", [])
  })
  |> ignore
  fill(studio, label("Configuration ID", "配置标识"), "long")
  click(studio, label("Preview copy", "预览副本"))
  click(studio, apply)
  let size = label("Dimension", "尺寸项")
  let mm = label("Value · mm", "数值 · mm")
  let resize = label("Preview size", "预览尺寸")
  choose(studio, size, "3")
  fill(studio, mm, "120")
  click(studio, resize)
  ready(locate(studio, "button:has-text('" + apply + "')"))
  shot(page, path + "-preview")
  click(studio, label("Original bounds", "原位轮廓"))
  shot(page, path + "-overlay")
  click(studio, apply)
  let choice = label("Review file", "审查文件")
  let get_file = label("Download file", "下载文件")
  choose(studio, choice, "active.scene.json")
  let active = download(page, studio, get_file, path + ".scene.json")
  assert_true(text(active, "schema") == "vectie.moonmold.guided-assembly.v1")
  assert_true(text(active, "source.objects.1.shape.2.2.3") == "120")
  assert_true(scalar(prop(active, "links"), "length") == 2)
  choose(studio, choice, "model.scene.json")
  let solved = download(page, studio, get_file, path + "-solved.scene.json")
  assert_true(text(solved, "schema") == "vectie.moonmold.native-scene.v3")
  choose(studio, choice, "sizes.configurations.json")
  let table = download(page, studio, get_file, path + ".configurations.json")
  assert_true(text(table, "schema") == "vectie.moonmold.configurations.v2")
  assert_true(text(table, "variants.0.changes.0.setting.1") == "120")
  click(studio, label("Drawing plan", "出图方案"))
  fill(studio, label("Drawing number", "图号"), "MM-GRIP")
  fill(studio, label("Drawing revision", "图纸修订号"), "K")
  let handoff = label("Download drawing plan", "下载出图方案")
  fill(
    studio,
    label("Section from minimum Y · %", "从最小 Y 起剖切 · %"),
    "100",
  )
  click(studio, handoff)
  ready(
    locate(
      studio,
      label("text=/Use a section strictly/", "text=/剖切位置须大于/"),
    ),
  )
  fill(
    studio,
    label("Section from minimum Y · %", "从最小 Y 起剖切 · %"),
    "34.375",
  )
  click(studio, label("Pick detail face", "选择详图面"))
  let face = locate(picker, "option:has-text('hollow/inner/handle/wall/2')")
  choose(
    picker,
    label("Entity", "几何元素"),
    string(wait(() => call(face, "getAttribute", [v("value")]))),
  )
  shot(page, path + "-detail")
  click(picker, label("Use detail face", "采用详图面"))
  let plan = download(page, studio, handoff, path + ".plan.json")
  assert_true(
    @host.same(
      wait(() => call(locate(studio, "[role=alert]:visible"), "count", [])),
      v(0),
    ),
  )
  assert_true(text(plan, "schema") == "vectie.moonmold.drawing-plan.v2")
  assert_true(text(plan, "scene.source.objects.1.shape.2.2.3") == "120")
  assert_true(text(plan, "details.0.object") == "grip")
  assert_true(
    text(plan, "details.0.reference.owners.0.0") == "hollow/inner/handle/wall/2",
  )
  shot(page, path + "-drawing")
  let edited = path + "-long.design.json"
  let history = download(page, studio, save, edited)
  assert_true(text(history, "changes.3.actions.0.edit.0") == "Set")
  open(edited)
  ready(
    locate(
      studio,
      "h3:has-text('" + label("Configuration · long", "配置 · long") + "')",
    ),
  )
  choose(studio, choice, "active.scene.json")
  let restored = download(page, studio, get_file, path + "-restored.scene.json")
  assert_true(
    @host.same(
      call(global_value("JSON"), "stringify", [active]),
      call(global_value("JSON"), "stringify", [restored]),
    ),
  )
  open(path + ".configurations.json")
  choose(studio, label("Select size", "选择规格"), "long")
  click(studio, label("Preview configuration", "预览配置"))
  click(studio, label("Cancel", "取消"))
  ready(
    locate(
      studio,
      "h3:has-text('" +
      label("Configuration · Original", "配置 · 原始") +
      "')",
    ),
  )
  choose(studio, size, "1")
  fill(studio, mm, "44")
  click(studio, resize)
  ready(
    locate(
      studio,
      label(
        "text=/Conflicting position for guide 7/", "text=/导轨位置冲突，导轨 7/",
      ),
    ),
  )
  shot(page, path + "-conflict")
  fill(studio, mm, "40")
  choose(studio, label("Select size", "选择规格"), "long")
  click(studio, label("Preview configuration", "预览配置"))
  click(studio, apply)
  click(studio, label("Undo", "撤销"))
  ready(
    locate(
      studio,
      "h3:has-text('" +
      label("Configuration · Original", "配置 · 原始") +
      "')",
    ),
  )
  click(studio, label("Redo", "重做"))
  ready(
    locate(
      studio,
      "h3:has-text('" + label("Configuration · long", "配置 · long") + "')",
    ),
  )
  if !small {
    let plain = path + "-plain.scene.json"
    wait(() => {
      call(prop(api, "dependency_3"), "writeFile", [
        v(plain),
        call(global_value("JSON"), "stringify", [prop(active, "source")]),
      ])
    })
    |> ignore
    open(plain)
    click(studio, "Pick guide edge")
    let top = locate(
      picker, "option:has-text('base/back'):has-text('base/right')",
    )
    choose(
      picker,
      "Entity",
      string(wait(() => call(top, "getAttribute", [v("value")]))),
    )
    let from = locate(picker, "option:has-text('20, -8, 0 mm')")
    choose(
      picker,
      "Start vertex",
      string(wait(() => call(from, "getAttribute", [v("value")]))),
    )
    click(picker, "Preview guide")
    click(studio, apply)
    choose(studio, choice, "active.scene.json")
    let attached = download(
      page,
      studio,
      get_file,
      path + "-attached.scene.json",
    )
    assert_true(scalar(prop(attached, "links"), "length") == 1)
    assert_true(text(attached, "links.0.edge.occurrence") == "plate")
  }
}
