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
  let dense = text(global_value("process"), "env.MOONMOLD_DENSE_STEP")
  if dense != "" {
    let path = root + (if small { "/dense-touch" } else { "/dense" })
    let save = if small { "保存设计" } else { "Save design" }
    let files = if small { "审查文件" } else { "Review file" }
    let take = if small { "下载文件" } else { "Download file" }
    let model = if small { "建模" } else { "Model" }
    let saved = path + ".design.json"
    let mut volume = 0.0
    for reopen in [false, true] {
      wait(() => {
        call(input, "setInputFiles", [v(if reopen { saved } else { dense })])
      })
      |> ignore
      wait(() => {
        call(locate(studio, "[data-instance=i1]"), "waitFor", [
          obj([("timeout", v(60000))]),
        ])
      })
      |> ignore
      click(studio, model)
      if !reopen {
        let doc = download(page, studio, save, saved)
        let source = wait(() => {
          call(prop(api, "dependency_3"), "readFile", [v(dense), v("utf8")])
        })
        assert_true(text(doc, "source") == string(source))
      }
      choose(studio, files, "scene-manifest.json")
      let result = download(
        page,
        studio,
        take,
        path + (if reopen { ".replay.json" } else { ".report.json" }),
      )
      let actual = scalar(get(result, "objects.0"), "volume_mm3")
      if reopen {
        assert_true((actual - volume).abs() < 1.0e-7)
      } else {
        assert_true(actual > 0)
        volume = actual
      }
      shot(page, path + (if reopen { "-reopened" } else { "" }))
      wait(() => call(page, "goto", [v(url)])) |> ignore
    }
  }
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
  wait(() => call(input, "setInputFiles", [v("fixtures/geometry/roof.step")]))
  |> ignore
  click(studio, if small { "选择几何" } else { "Pick geometry" })
  let roof = locate(picker, "option:has-text('step/242')")
  choose(
    picker,
    if small {
      "几何元素"
    } else {
      "Entity"
    },
    string(wait(() => call(roof, "getAttribute", [v("value")]))),
  )
  click(picker, if small { "编辑面" } else { "Edit face" })
  ready(locate(edit, ".seam-before:has-text('45°')"))
  ready(locate(edit, ".seam-after:has-text('0.5 mm⁻¹')"))
  let continuity = if small { "连续性" } else { "Continuity" }
  choose(edit, continuity, "0")
  ready(locate(edit, ".seam-after:has-text('45°')"))
  choose(edit, continuity, "2")
  let scale = if small { "切向比例" } else { "Tangent scale" }
  fill(edit, scale, "3")
  ready(locate(edit, "button.primary:disabled"))
  assert_true(
    @host.number(
      wait(() => call(locate(edit, ".seam-after:empty"), "count", [])),
    ) ==
    1,
  )
  fill(edit, scale, "1")
  ready(locate(edit, ".direct-volume:has-text('-16')"))
  let name = root + (if small { "/match-touch" } else { "/match" })
  shot(page, name + "-manual")
  if !small && text(global_value("process"), "env.MOONMOLD_FACE_AI") == "1" {
    wait(() => call(locate(edit, "summary:has-text('Ask AI')"), "click", []))
    |> ignore
    fill(edit, "Describe one change", "Match G2 with tangent scale 0.8")
    click(edit, "Suggest edit")
    wait(() => {
      call(locate(edit, ".direct-note"), "waitFor", [
        obj([("timeout", v(70000))]),
      ])
    })
    |> ignore
  } else {
    fill(edit, scale, "0.8")
  }
  ready(locate(edit, ".direct-volume:has-text('-12.8')"))
  wait(() => call(locate(edit, ".seam-after"), "scrollIntoViewIfNeeded", []))
  |> ignore
  shot(page, name + "-scale")
  click(edit, if small { "预览实体" } else { "Preview solid" })
  click(studio, if small { "应用修订" } else { "Apply revision" })
  ignore(
    download(
      page,
      studio,
      if small {
        "保存设计"
      } else {
        "Save design"
      },
      name + ".design.json",
    ),
  )
  if !small {
    ignore(download(page, studio, "Download file", name + ".scene.json"))
  }
  click(studio, if small { "返回" } else { "Back" })
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  wait(() => call(input, "setInputFiles", [v(name + ".design.json")])) |> ignore
  ready(locate(studio, "[data-instance=i1]"))
  if !small {
    click(studio, "Model")
    choose(studio, "Review file", "scene-manifest.json")
    let result = download(page, studio, "Download file", name + ".report.json")
    assert_true(
      (scalar(get(result, "objects.0"), "volume_mm3") - 179.2).abs() < 1.0e-6,
    )
  }
  click(studio, if small { "返回" } else { "Back" })
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  wait(() => call(input, "setInputFiles", [v("fixtures/geometry/band.step")]))
  |> ignore
  click(studio, if small { "选择几何" } else { "Pick geometry" })
  let middle = locate(picker, "option:has-text('step/316')")
  choose(
    picker,
    if small {
      "几何元素"
    } else {
      "Entity"
    },
    string(wait(() => call(middle, "getAttribute", [v("value")]))),
  )
  click(picker, if small { "编辑面" } else { "Edit face" })
  click(
    edit,
    if small {
      "双边过渡 · step/323"
    } else {
      "Blend both edges · step/323"
    },
  )
  if !small && text(global_value("process"), "env.MOONMOLD_FACE_AI") == "1" {
    wait(() => call(locate(edit, "summary:has-text('Ask AI')"), "click", []))
    |> ignore
    fill(edit, "Describe one change", "Blend G2 to G2 with scales 0.8 and 1")
    click(edit, "Suggest edit")
    wait(() => {
      call(locate(edit, ".direct-note"), "waitFor", [
        obj([("timeout", v(70000))]),
      ])
    })
    |> ignore
  } else {
    choose(edit, continuity, "2")
    choose(edit, if small { "末端连续性" } else { "End continuity" }, "2")
    fill(edit, scale, "0.8")
  }
  ready(locate(edit, ".direct-volume:has-text('1.676')"))
  assert_true(
    @host.number(
      wait(() => {
        call(locate(edit, ".seam-after:has-text('0 mm⁻¹')"), "count", [])
      }),
    ) ==
    2,
  )
  let band = root + (if small { "/band-touch" } else { "/band" })
  wait(() => call(locate(edit, ".direct-volume"), "scrollIntoViewIfNeeded", []))
  |> ignore
  shot(page, band + "-matched")
  click(edit, if small { "预览实体" } else { "Preview solid" })
  click(studio, if small { "应用修订" } else { "Apply revision" })
  ignore(
    download(
      page,
      studio,
      if small {
        "保存设计"
      } else {
        "Save design"
      },
      band + ".design.json",
    ),
  )
  if !small {
    ignore(download(page, studio, "Download file", band + ".scene.json"))
  }
  click(studio, if small { "返回" } else { "Back" })
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  wait(() => call(input, "setInputFiles", [v(band + ".design.json")])) |> ignore
  ready(locate(studio, "[data-instance=i1]"))
  if !small {
    click(studio, "Model")
    choose(studio, "Review file", "scene-manifest.json")
    let result = download(page, studio, "Download file", band + ".report.json")
    assert_true(
      (scalar(get(result, "objects.0"), "volume_mm3") - 337.67619047619).abs() <
      1.0e-6,
    )
  }
  click(studio, if small { "返回" } else { "Back" })
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  wait(() => call(input, "setInputFiles", [v("fixtures/geometry/mixed.step")]))
  |> ignore
  click(studio, if small { "选择几何" } else { "Pick geometry" })
  let floor = locate(picker, "option:has-text('step/228')")
  choose(
    picker,
    if small {
      "几何元素"
    } else {
      "Entity"
    },
    string(wait(() => call(floor, "getAttribute", [v("value")]))),
  )
  click(picker, if small { "编辑面" } else { "Edit face" })
  choose(edit, if small { "面操作" } else { "Face operation" }, "9")
  let wall = if small { "壁厚 mm" } else { "Wall thickness mm" }
  fill(edit, wall, "2")
  ready(locate(edit, "button.primary:disabled"))
  fill(edit, wall, "0.25")
  ready(locate(edit, "button.primary:enabled"))
  let prefix = root + (if small { "/mixed-touch" } else { "/mixed" })
  shot(page, prefix + "-shell")
  click(edit, if small { "预览实体" } else { "Preview solid" })
  click(studio, if small { "应用修订" } else { "Apply revision" })
  if !small {
    choose(studio, "Review file", "scene-manifest.json")
    let report = download(
      page,
      studio,
      "Download file",
      prefix + ".report.json",
    )
    assert_true(
      (scalar(get(report, "objects.0"), "volume_mm3") - 51.52556817).abs() <
      1.0e-6,
    )
  }
  let save = if small { "保存设计" } else { "Save design" }
  let saved_shell = prefix + ".design.json"
  ignore(download(page, studio, save, saved_shell))
  click(studio, if small { "返回" } else { "Back" })
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  wait(() => call(input, "setInputFiles", [v(saved_shell)])) |> ignore
  ready(locate(studio, "[data-instance=i1]"))
  click(studio, if small { "返回" } else { "Back" })
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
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
    text(doc, "schema") == "moonmold.editable-design.v22" &&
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
