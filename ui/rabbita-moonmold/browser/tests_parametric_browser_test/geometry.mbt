///|
async fn check_geometry(
  page : V,
  root : String,
  url : String,
  small : Bool,
) -> Unit {
  check_live_trim(page, root, url, small)
  check_transition(page, root, url, small)
  check_sleeve(page, root, url, small)
  check_trimmed_panel(page, root, url, small)
  check_material_regions(page, root, url, small)
  check_sheet_regions(page, root, url, small)
  check_height_pick(page, root, url, small)
  check_recut(page, root, url, small, folded=true)
  check_recut(page, root, url, small)
  check_guided_loft(page, root, url, small, spatial=true)
  check_guided_loft(page, root, url, small, spatial=false)
  check_ridge(page, root, url, small)
  check_contact(page, root, url, small, saddle=true)
  check_contact(page, root, url, small, shifted=true)
  check_contact(page, root, url, small)
  wait(() => call(page, "goto", [v(url)])) |> ignore
  let studio = locate(page, "dialog.design:not(.ft)")
  let edit = locate(page, "dialog.geo")
  wait(() => {
    call(
      locate(page, "#wb-new-geometry"),
      if small {
        "tap"
      } else {
        "click"
      },
      [],
    )
  })
  |> ignore
  if small {
    choose(edit, "顶点", "1")
    wait(() => {
      call(locate(edit, "summary:has-text('草图约束')"), "click", [])
    })
    |> ignore
    choose(edit, "可调整 · P2", "1")
    ready(locate(edit, "span:has-text('自由度 1')"))
    shot(page, root + "/geometry-touch-constraints")
    click(edit, "清除约束")
    choose(edit, "操作", "6")
    fill(edit, "#2 X", "1.2")
    shot(page, root + "/geometry-touch-stations")
    choose(edit, "操作", "1")
    fill(edit, "角度 °", "270")
    shot(page, root + "/geometry-touch")
    click(edit, "预览实体")
    ready(locate(studio, "button:has-text('应用修订')"))
    shot(page, root + "/geometry-turn")
    click(studio, "应用修订")
    let d = download(
      page,
      studio,
      "保存设计",
      root + "/geometry-turn.design.json",
    )
    assert_true(text(d, "changes.0.actions.0.layers.0.form.0") == "Turn")
    return
  }
  let c = locate(edit, "canvas")
  let bounds = wait(() => call(c, "boundingBox", []))
  let w = scalar(bounds, "width")
  let h = scalar(bounds, "height")
  let k = ((w - 84) / 48).min((h - 84) / 30)
  let x = scalar(bounds, "x") + w / 2 + 24 * k
  let y = scalar(bounds, "y") + h / 2 + 15 * k
  let mouse = prop(page, "mouse")
  wait(() => call(mouse, "move", [v(x), v(y)])) |> ignore
  wait(() => call(mouse, "down", [])) |> ignore
  wait(() => call(mouse, "move", [v(x + 2 * k), v(y)])) |> ignore
  wait(() => call(mouse, "up", [])) |> ignore
  let u = call(edit, "getByLabel", [v("U"), obj([("exact", v(true))])])
  let dragged = wait(() => call(u, "inputValue", []))
  assert_true((@host.number(dragged) - 50).abs() < 0.2)
  fill(edit, "U", "60")
  choose(edit, "From U", "3")
  ready(locate(edit, "span:not(:empty)"))
  assert_true(
    @host.truthy(
      wait(() => call(locate(edit, "button.primary"), "isDisabled", [])),
    ),
  )
  choose(edit, "From U", "1")
  choose(edit, "Corner", "1")
  fill(edit, "Radius", "6")
  choose(edit, "Vertex", "2")
  choose(edit, "Outgoing edge", "1")
  fill(edit, "Arc rise", "-8")
  shot(page, root + "/geometry-outline")
  click(edit, "Cut")
  click(edit, "Preview solid")
  ready(locate(studio, "button:has-text('Revise solid')"))
  shot(page, root + "/geometry-review")
  click(studio, "Revise solid")
  click(edit, "g1 · Extrude")
  fill(edit, "Height", "12")
  assert_true(
    string(wait(() => call(c, "getAttribute", [v("data-sampled")]))) == "0",
  )
  click(edit, "Preview solid")
  ready(locate(studio, "small:has-text('12 mm')"))
  click(studio, "Apply revision")
  let file = root + "/geometry.design.json"
  let saved = download(page, studio, "Save design", file)
  assert_true(text(saved, "schema") == "moonmold.editable-design.v13")
  assert_true(text(saved, "changes.0.actions.0.layers.1.anchor") == "g1.end")
  let scene = download(
    page,
    studio,
    "Download file",
    root + "/geometry.scene.json",
  )
  assert_true(text(scene, "schema") == "vectie.moonmold.native-scene.v3")
  assert_true(text(scene, "objects.0.shape.2.0") == "Cut")
  assert_true(text(scene, "objects.0.shape.2.2.0.1.origin.z") == "8")
  click(studio, "Undo")
  ready(locate(studio, "button:has-text('Redo'):enabled"))
  click(studio, "Redo")
  let redone = download(
    page,
    studio,
    "Save design",
    root + "/geometry-redo.design.json",
  )
  assert_true(text(redone, "head") == text(saved, "head"))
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
    root + "/geometry-replay.scene.json",
  )
  call_void(prop(api, "dependency_1"), "deepEqual", [scene, again])
  wait(() => call(locate(studio, "[data-instance=i1]"), "click", [])) |> ignore
  click(studio, "Edit profile")
  click(edit, "g1 · Extrude")
  fill(edit, "Height", "14")
  click(edit, "Preview solid")
  click(studio, "Apply revision")
  let raised = download(
    page,
    studio,
    "Download file",
    root + "/geometry-raised.scene.json",
  )
  assert_true(text(raised, "objects.0.shape.2.2.0.1.origin.z") == "10")
  shot(page, root + "/geometry-reopened")
  ignore(
    download(page, studio, "Save design", root + "/geometry-raised.design.json"),
  )
  click(studio, "Back")
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore

  wait(() => {
    call(locate(page, "#layout-file"), "setInputFiles", [
      v(root + "/geometry.scene.json"),
    ])
  })
  |> ignore
  click(studio, "Model")
  let reopened = download(
    page,
    studio,
    "Download file",
    root + "/geometry-import.scene.json",
  )
  call_void(prop(api, "dependency_1"), "deepEqual", [scene, reopened])
  click(studio, "Back")
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  wait(() => call(locate(page, "#wb-new-box"), "click", [])) |> ignore
  click(studio, "Finish")
  click(studio, "Profile solid")
  click(edit, "Preview solid")
  click(studio, "Cancel")
  click(studio, "Profile solid")
  click(edit, "Preview solid")
  click(studio, "Apply revision")
  let stock = download(
    page,
    studio,
    "Save design",
    root + "/geometry-stock.design.json",
  )
  assert_true(text(stock, "changes.1.actions.0.layers.0.anchor") == "+Z")
  click(studio, "Back")
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  for
    name in [
      "solved", "rim", "hook", "rail", "blend", "rib", "boss", "intersection", "draft",
      "spine", "stations", "network",
    ] {
    wait(() => call(locate(page, "#wb-new-geometry"), "click", [])) |> ignore
    match name {
      "solved" => {
        choose(edit, "Vertex", "1")
        wait(() => {
          call(
            locate(edit, "summary:has-text('Sketch constraints')"),
            "click",
            [],
          )
        })
        |> ignore
        choose(edit, "Adjustable · P2", "1")
        choose(edit, "Reference point", "0")
        click(edit, "Add relation")
        fill(edit, "Distance #1", "60")
        ready(locate(edit, "span:has-text('DOF 0')"))
        shot(page, root + "/geometry-solver")
        choose(edit, "Reference point", "0")
        click(edit, "Add relation")
        ready(locate(edit, "span:has-text('Redundant #2')"))
        fill(edit, "Distance #2", "65")
        ready(locate(edit, "span:has-text('Cannot solve')"))
        ready(locate(edit, "button.primary:disabled"))
        shot(page, root + "/geometry-conflict")
        click(edit, "Remove #2")
        ready(locate(edit, "span:has-text('DOF 0')"))
      }
      "rim" => {
        choose(edit, "Extrusion edge", "1")
        fill(edit, "Edge radius", "3")
        choose(edit, "Vertex", "2")
        choose(edit, "Extrusion edge", "4")
      }
      "hook" => {
        click(edit, "Draw new path")
        let bounds = wait(() => call(locate(edit, "canvas"), "boundingBox", []))
        let w = scalar(bounds, "width")
        let h = scalar(bounds, "height")
        let k = ((w - 84) / 80).min((h - 84) / 60)
        let x = scalar(bounds, "x") + (w - 60 * k) / 2
        let y = scalar(bounds, "y") + (h + 40 * k) / 2
        let mouse = prop(page, "mouse")
        for
          (u, t) in [
            (0.0, 44.0),
            (32, 44),
            (32, 40),
            (5, 40),
            (5, 22),
            (32, 22),
            (32, 18),
            (5, 18),
            (5, 0),
            (46, 0),
            (46, 10),
            (51, 10),
            (51, -5),
            (0, -5),
          ] {
          wait(() => call(mouse, "click", [v(x + u * k), v(y - t * k)]))
          |> ignore
        }
        wait(() => call(mouse, "click", [v(x), v(y)])) |> ignore
        click(edit, "Undo point")
        click(edit, "Finish path")
        choose(edit, "Vertex", "0")
        choose(edit, "Corner", "1")
        fill(edit, "Height", "18")
        wait(() => {
          call(locate(edit, "summary:has-text('Workplane')"), "click", [])
        })
        |> ignore
        fill(edit, "Rotate ° X", "90")
        shot(page, root + "/geometry-hook-sketch")
      }
      "rail" => {
        choose(edit, "Operation", "2")
        wait(() => {
          call(locate(edit, "summary:has-text('Sweep path')"), "click", [])
        })
        |> ignore
        fill(edit, "#3 Y", "10")
      }
      "spine" => {
        choose(edit, "Operation", "5")
        fill(edit, "Twist °", "15")
        fill(edit, "End scale", "0.75")
        if text(global_value("process"), "env.MOONMOLD_FACE_AI") == "1" {
          wait(() => {
            call(locate(edit, "summary:has-text('Ask AI')"), "click", [])
          })
          |> ignore
          fill(
            edit, "Describe one change", "Set the sweep twist to 20 degrees.",
          )
          click(edit, "Suggest edit")
          wait(() => {
            call(locate(edit, ".direct-note"), "waitFor", [
              obj([("timeout", v(70000))]),
            ])
          })
          |> ignore
        }
        shot(page, root + "/geometry-spine-edit")
      }
      "stations" => {
        choose(edit, "Operation", "6")
        fill(edit, "#2 X", "1.4")
        fill(edit, "#3 Z", "64")
        shot(page, root + "/geometry-stations-edit")
      }
      "network" => {
        choose(edit, "Operation", "7")
        let bounds = wait(() => call(locate(edit, "canvas"), "boundingBox", []))
        let w = scalar(bounds, "width")
        let h = scalar(bounds, "height")
        let x = scalar(bounds, "x") + w / 2
        let y = scalar(bounds, "y") + h / 2
        let scale = ((w - 84) / 48).min((h - 84) / 30)
        let mouse = prop(page, "mouse")
        wait(() => call(mouse, "move", [v(x), v(y)])) |> ignore
        wait(() => call(mouse, "down", [])) |> ignore
        wait(() => call(mouse, "move", [v(x), v(y - 3 * scale)])) |> ignore
        wait(() => call(mouse, "up", [])) |> ignore
        let centre = call(edit, "getByLabel", [
          v("X2 Y2"),
          obj([("exact", v(true))]),
        ])
        let dragged = wait(() => call(centre, "inputValue", []))
        assert_true((@host.number(dragged) - 17).abs() < 0.2)
        fill(edit, "X2 Y2", "16")
        fill(edit, "Middle X ratio", "0.45")
        if text(global_value("process"), "env.MOONMOLD_FACE_AI") == "1" {
          wait(() => {
            call(
              locate(edit, "summary:has-text('Ask AI to edit a crossing')"),
              "click",
              [],
            )
          })
          |> ignore
          fill(edit, "Describe one change", "Set the height at X2 Y2 to 18 mm.")
          click(edit, "Suggest edit")
          wait(() => {
            call(locate(edit, ".direct-note"), "waitFor", [
              obj([("timeout", v(70000))]),
            ])
          })
          |> ignore
        }
        shot(page, root + "/geometry-network-edit")
      }
      "blend" => {
        choose(edit, "Operation", "3")
        choose(edit, "Edit section", "1")
        choose(edit, "Vertex", "1")
        fill(edit, "U", "30")
        choose(edit, "Vertex", "2")
        fill(edit, "U", "6")
      }
      "rib" => {
        choose(edit, "Operation", "4")
        fill(edit, "Thickness", "3")
      }
      "boss" => click(edit, "Union")
      "intersection" => {
        click(edit, "Intersect")
        wait(() => {
          call(locate(edit, "summary:has-text('Workplane')"), "click", [])
        })
        |> ignore
        fill(edit, "Move Z", "60")
        click(edit, "Preview solid")
        click(studio, "Revise solid")
        ready(locate(edit, "button:has-text('g2')"))
        wait(() => {
          call(locate(edit, "summary:has-text('Workplane')"), "click", [])
        })
        |> ignore
        fill(edit, "Move Z", "-4")
      }
      _ => {
        choose(edit, "Outgoing edge", "2")
        fill(edit, "Handle V1", "4")
        fill(edit, "Draft °", "5")
        fill(edit, "Outline offset", "1")
      }
    }
    click(edit, "Preview solid")
    ready(locate(studio, "button:has-text('Apply revision')"))
    shot(page, root + "/geometry-" + name)
    click(studio, "Apply revision")
    let prefix = root + "/geometry-" + name
    let saved = download(page, studio, "Save design", prefix + ".design.json")
    assert_true(
      text(saved, "schema") ==
      (if name == "solved" {
        "moonmold.editable-design.v14"
      } else {
        "moonmold.editable-design.v13"
      }),
    )
    choose(studio, "Review file", "scene-manifest.json")
    let report = download(
      page,
      studio,
      "Download file",
      prefix + ".report.json",
    )
    let vol = scalar(get(report, "objects.0"), "volume_mm3")
    assert_true(vol > 0)
    if name == "network" {
      let path = "changes.0.actions.0.layers.0.form"
      assert_true(text(saved, path + ".0") == "HeightGrid")
      let z = if text(global_value("process"), "env.MOONMOLD_FACE_AI") == "1" {
        18.0
      } else {
        16.0
      }
      assert_true(scalar(get(saved, path + ".1"), "4") == z)
      assert_true(scalar(get(saved, path), "2") == 0.45)
      assert_true(text(report, "objects.0.geometry.kind") == "brep")
    }
    if name == "stations" || name == "spine" {
      assert_true(
        text(saved, "changes.0.actions.0.layers.0.form.0") ==
        (if name == "stations" { "SmoothLoft" } else { "SmoothSweep" }),
      )
      assert_true(text(report, "objects.0.geometry.kind") == "brep")
      if name == "spine" &&
        text(global_value("process"), "env.MOONMOLD_FACE_AI") == "1" {
        assert_true(
          scalar(get(saved, "changes.0.actions.0.layers.0.form"), "2") == 20,
        )
      }
    }
    if name == "solved" {
      assert_true((vol - 14400).abs() < 0.01)
      choose(studio, "Review file", "model.scene.json")
      ignore(download(page, studio, "Download file", prefix + ".scene.json"))
    }
    if name == "hook" {
      assert_true(
        text(saved, "changes.0.actions.0.layers.0.nodes.1.from_v") == "5",
      )
      assert_true(text(saved, "changes.0.actions.0.layers.0.nodes.4.v") == "22")
    }
    if name == "rim" {
      assert_true(vol > 11324 && vol < 11332)
    }
    if name == "intersection" {
      assert_true((vol - 320).abs() < 0.01)
    }
    for key in ["boundary_edges", "nonmanifold_edges", "orientation_errors"] {
      assert_true(scalar(get(report, "objects.0.topology"), key) == 0)
    }
    click(studio, "Back")
    wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
    |> ignore
  }
}

///|
async fn check_guided_loft(
  spatial~ : Bool,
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
  wait(() => call(page, "goto", [v(url)])) |> ignore
  let studio = locate(page, "dialog.design:not(.ft)")
  let edit = locate(page, "dialog.geo")
  let prefix = root +
    (if spatial {
      label("/path-loft", "/path-loft-touch")
    } else {
      label("/guided", "/guided-touch")
    })
  wait(() => {
    call(
      locate(page, "#wb-new-geometry"),
      if small {
        "tap"
      } else {
        "click"
      },
      [],
    )
  })
  |> ignore
  choose(edit, label("Operation", "操作"), "8")
  choose(edit, label("Edit section", "编辑截面"), "1")
  choose(edit, label("Vertex", "顶点"), "1")
  fill(edit, "U", "36")
  if spatial {
    choose(edit, label("Guide from", "导线起点"), "1")
    fill(edit, label("Midpoint ΔX mm", "中点 ΔX mm"), "3")
    click(edit, label("Add spline path", "添加样条路径"))
    fill(edit, label("Axis X", "方向 X"), "0")
    ready(locate(edit, "button.primary:disabled"))
    fill(edit, label("Axis X", "方向 X"), "1")
    fill(edit, label("Path 3 Z", "路径 3 Z"), "120")
    fill(edit, label("Path 2 Z", "路径 2 Z"), "60")
    fill(edit, label("Path 2 X", "路径 2 X"), "4")
    fill(edit, label("Path 2 Y", "路径 2 Y"), "-2")
    fill(edit, label("Path 3 X", "路径 3 X"), "12")
    fill(edit, label("Path 3 Y", "路径 3 Y"), "6")
    ready(locate(edit, ".loft-reading:has-text('17')"))
    shot(page, prefix + "-editing")
    if !small && text(global_value("process"), "env.MOONMOLD_FACE_AI") == "1" {
      wait(() => call(locate(edit, "summary:has-text('Ask AI')"), "click", []))
      |> ignore
      fill(edit, "Describe one change", "Set total twist to 15 degrees.")
      click(edit, "Suggest edit")
      wait(() => {
        call(locate(edit, ".direct-note"), "waitFor", [
          obj([("timeout", v(70000))]),
        ])
      })
      |> ignore
      shot(page, prefix + "-suggested")
    } else {
      fill(edit, label("Twist °", "扭转 °"), "15")
    }
  } else {
    fill(edit, label("Height mm", "高度 mm"), "49")
    ready(locate(edit, "button.primary:disabled"))
    fill(edit, label("Height mm", "高度 mm"), "24")
    choose(edit, label("Guide from", "导线起点"), "1")
    if !small {
      let bounds = wait(() => call(locate(edit, "canvas"), "boundingBox", []))
      let w = scalar(bounds, "width")
      let h = scalar(bounds, "height")
      let k = ((w - 84) / 48).min((h - 84) / 30)
      let x = scalar(bounds, "x") + w / 2 + (39.75 - 24) * k
      let y = scalar(bounds, "y") + h / 2 + 15 * k
      let mouse = prop(page, "mouse")
      wait(() => call(mouse, "move", [v(x), v(y)])) |> ignore
      wait(() => call(mouse, "down", [])) |> ignore
      wait(() => call(mouse, "move", [v(x + 2 * k), v(y)])) |> ignore
      wait(() => call(mouse, "up", [])) |> ignore
      let dx = call(edit, "getByLabel", [
        v("Midpoint ΔX mm"),
        obj([("exact", v(true))]),
      ])
      assert_true(
        (@host.number(wait(() => call(dx, "inputValue", []))) - 2).abs() < 0.15,
      )
    }
    fill(edit, label("Midpoint ΔX mm", "中点 ΔX mm"), "3")
    ready(locate(edit, ".loft-reading:has-text('17')"))
    shot(page, prefix + "-editing")
    if !small && text(global_value("process"), "env.MOONMOLD_FACE_AI") == "1" {
      choose(edit, "Guide from", "0")
      let bounds = wait(() => call(locate(edit, "canvas"), "boundingBox", []))
      let w = scalar(bounds, "width")
      let h = scalar(bounds, "height")
      let k = ((w - 84) / 48).min((h - 84) / 30)
      wait(() => {
        call(prop(page, "mouse"), "click", [
          v(scalar(bounds, "x") + w / 2 - 24 * k),
          v(scalar(bounds, "y") + h / 2 + 15 * k),
        ])
      })
      |> ignore
      let vertex = call(edit, "getByLabel", [
        v("Vertex"),
        obj([("exact", v(true))]),
      ])
      assert_true(string(wait(() => call(vertex, "inputValue", []))) == "0")
      wait(() => call(locate(edit, "summary:has-text('Ask AI')"), "click", []))
      |> ignore
      fill(
        edit, "Describe one change", "Set guide P2, span 1, ΔX 4 mm, ΔY 0 mm.",
      )
      click(edit, "Suggest edit")
      wait(() => {
        call(locate(edit, ".direct-note"), "waitFor", [
          obj([("timeout", v(70000))]),
        ])
      })
      |> ignore
      let guide = call(edit, "getByLabel", [
        v("Guide from"),
        obj([("exact", v(true))]),
      ])
      assert_true(string(wait(() => call(guide, "inputValue", []))) == "1")
      shot(page, prefix + "-suggested")
    }
  }
  click(edit, label("Preview solid", "预览实体"))
  ready(
    locate(
      studio,
      "button:has-text('" + label("Apply revision", "应用修订") + "')",
    ),
  )
  shot(page, prefix + "-solid")
  click(studio, label("Apply revision", "应用修订"))
  let file = prefix + ".design.json"
  let saved = download(page, studio, label("Save design", "保存设计"), file)
  let layer = "changes.0.actions.0.layers.0"
  if spatial {
    assert_true(text(saved, layer + ".form.0") == "PathLoft")
    assert_true(text(saved, layer + ".form.3.twist") == "15")
    assert_true(text(saved, layer + ".form.3.points.1.y") == "-2")
  } else {
    assert_true(text(saved, layer + ".form.0") == "GuidedLoft")
  }
  assert_true(text(saved, layer + ".form.1.0.nodes.1.u") == "36")
  assert_true(text(saved, layer + ".form.1.1.nodes.1.u") == "48")
  assert_true(text(saved, layer + ".form.2.0.vertex") == "2")
  let dx = if !spatial &&
    !small &&
    text(global_value("process"), "env.MOONMOLD_FACE_AI") == "1" {
    "4"
  } else {
    "3"
  }
  assert_true(text(saved, layer + ".form.2.0.dx") == dx)
  if !small {
    choose(studio, "Review file", "model.scene.json")
    ignore(download(page, studio, "Download file", prefix + ".scene.json"))
    choose(studio, "Review file", "scene-manifest.json")
    let report = download(
      page,
      studio,
      "Download file",
      prefix + ".report.json",
    )
    assert_true(text(report, "objects.0.geometry.kind") == "brep")
    assert_true(scalar(get(report, "objects.0"), "volume_mm3") > 58320)
  }
  wait(() => call(page, "goto", [v(url)])) |> ignore
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(file)]))
  |> ignore
  wait(() => call(locate(studio, "[data-instance=i1]"), "click", [])) |> ignore
  click(studio, label("Edit profile", "编辑轮廓"))
  choose(edit, label("Edit section", "编辑截面"), "1")
  choose(edit, label("Guide from", "导线起点"), "1")
  if spatial {
    fill(edit, label("Position %", "位置 %"), "45")
    ready(locate(edit, ".loft-reading:has-text('17')"))
  } else {
    fill(edit, label("Height mm", "高度 mm"), "26")
  }
  click(edit, label("Preview solid", "预览实体"))
  click(studio, label("Apply revision", "应用修订"))
  let revised = download(
    page,
    studio,
    label("Save design", "保存设计"),
    prefix + "-revised.design.json",
  )
  if spatial {
    assert_true(
      text(revised, "changes.1.actions.0.layers.0.form.1.0.z") == "21.6",
    )
    assert_true(
      text(revised, "changes.1.actions.0.layers.0.form.3.twist") == "15",
    )
  } else {
    assert_true(
      text(revised, "changes.1.actions.0.layers.0.form.1.0.z") == "26",
    )
  }
  assert_true(text(revised, "changes.1.actions.0.layers.0.form.2.0.dx") == dx)
  if !small {
    click(studio, "Model")
    choose(studio, "Review file", "model.scene.json")
    ignore(
      download(page, studio, "Download file", prefix + "-revised.scene.json"),
    )
    if spatial {
      return
    }
    wait(() => call(page, "goto", [v(url)])) |> ignore
    wait(() => call(locate(page, "#wb-new-geometry"), "click", [])) |> ignore
    click(edit, "Cut")
    choose(edit, "Operation", "8")
    choose(edit, "Edit section", "1")
    choose(edit, "Section profile", "1")
    ready(locate(edit, ".loft-reading:has-text('17')"))
    shot(page, prefix + "-linked")
    click(edit, "Edit source sketch")
    choose(edit, "Vertex", "1")
    fill(edit, "U", "46")
    click(edit, "g2 · Guided loft")
    choose(edit, "Edit section", "1")
    ready(locate(edit, ".loft-reading:has-text('17')"))
    click(edit, "Preview solid")
    click(studio, "Apply revision")
    let linked = download(
      page,
      studio,
      "Save design",
      prefix + "-linked.design.json",
    )
    assert_true(
      text(linked, "changes.0.actions.0.layers.1.form.1.0.sketch") == "1",
    )
    choose(studio, "Review file", "model.scene.json")
    ignore(
      download(page, studio, "Download file", prefix + "-linked.scene.json"),
    )
  }
}

///|
async fn check_height_pick(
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
  let studio = locate(page, "dialog.design:not(.ft)")
  let picker = locate(page, "dialog.topo")
  let edit = locate(page, "dialog.geo")
  let path = root + label("/raise", "/raise-touch")
  async fn open(file : String) {
    wait(() => call(page, "goto", [v(url)])) |> ignore
    wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(file)]))
    |> ignore
    wait(() => call(locate(studio, "[data-instance=i1]"), "click", []))
    |> ignore
    click(studio, label("Edit profile", "编辑轮廓"))
  }
  open("fixtures/geometry/raise.design.json")
  click(edit, label("g1 · Network pad", "g1 · 曲线网格凸台"))
  fill(edit, "X3 Y2", "11.2")
  for accept in [false, true] {
    ready(locate(edit, "button.primary:disabled"))
    click(edit, label("Replace pick", "替换引用"))
    click(picker, label("Inspect at saved X, Y", "查看原 X、Y 处的面"))
    ready(locate(picker, ".repair-point:has-text('38, 20,')"))
    if accept {
      shot(page, path + "-pick")
      click(picker, label("Use datum", "使用基准"))
    } else {
      click(picker, label("Cancel", "取消"))
    }
  }
  click(edit, label("Preview solid", "预览实体"))
  click(studio, label("Apply revision", "应用修订"))
  let file = path + ".design.json"
  let saved = download(page, studio, label("Save design", "保存设计"), file)
  let key = "actions.0.layers.2.anchor"
  assert_true(
    text(saved, "changes.0." + key) != text(saved, "changes.1." + key),
  )
  open(file)
  ready(locate(edit, "button.primary:enabled"))
  click(edit, label("Cancel", "取消"))
}

///|
async fn check_recut(
  page : V,
  root : String,
  url : String,
  small : Bool,
  folded~ : Bool = false,
) -> Unit {
  let name = if folded { "fold" } else { "recut" }
  let tool = if folded { "g2" } else { "g3" }
  let position = match (folded, small) {
    (true, true) => "-9.012"
    (true, false) => "-8.988"
    (false, true) => "26"
    (false, false) => "19.5"
  }
  wait(() => call(page, "goto", [v(url)])) |> ignore
  let studio = locate(page, "dialog.design:not(.ft)")
  let edit = locate(page, "dialog.geo")
  wait(() => {
    call(locate(page, "#layout-file"), "setInputFiles", [
      v("fixtures/geometry/" + name + ".design.json"),
    ])
  })
  |> ignore
  wait(() => call(locate(studio, "[data-instance=i1]"), "click", [])) |> ignore
  click(studio, if small { "编辑轮廓" } else { "Edit profile" })
  click(edit, tool + (if small { " · 拉伸" } else { " · Extrude" }))
  let plane = if small { "工作平面" } else { "Workplane" }
  wait(() => {
    call(
      locate(edit, ".geo-datum summary:has-text('" + plane + "')"),
      "click",
      [],
    )
  })
  |> ignore
  let shift = if small { "平移 X" } else { "Move X" }
  let path = root + "/" + name + (if small { "-touch" } else { "" })
  if folded {
    fill(edit, shift, "-10.2")
    ready(locate(edit, "button.primary:enabled"))
    click(edit, if small { "预览实体" } else { "Preview solid" })
    let diagnostic = if small {
      "(-12, 30, 0) mm 处厚度为零"
    } else {
      "Zero thickness at (-12, 30, 0) mm"
    }
    ready(call(studio, "getByText", [v(diagnostic)]))
    let revise = if small { "修改实体" } else { "Revise solid" }
    ready(locate(studio, "button:has-text('" + revise + "')"))
    shot(page, path + "-pinch")
    click(studio, revise)
    click(edit, tool + (if small { " · 拉伸" } else { " · Extrude" }))
    wait(() => {
      call(
        locate(edit, ".geo-datum summary:has-text('" + plane + "')"),
        "click",
        [],
      )
    })
    |> ignore
    let field = call(edit, "getByLabel", [v(shift), obj([("exact", v(true))])])
    assert_true(string(wait(() => call(field, "inputValue", []))) == "-10.2")
  }
  if !folded && !small {
    fill(edit, shift, "26")
    ready(locate(edit, "button.primary:enabled"))
  }
  fill(edit, shift, position)
  ready(locate(edit, "button.primary:enabled"))
  shot(page, path)
  click(edit, if small { "预览实体" } else { "Preview solid" })
  let apply = if small { "应用修订" } else { "Apply revision" }
  ready(locate(studio, "button:has-text('" + apply + "')"))
  if folded {
    click(studio, if small { "俯视" } else { "Top" })
  }
  shot(page, path + "-solid")
  click(studio, apply)
  let file = path + ".design.json"
  let saved = download(
    page,
    studio,
    if small {
      "保存设计"
    } else {
      "Save design"
    },
    file,
  )
  let layers = "changes.1.actions.0.layers."
  assert_true(
    text(saved, layers + "1.shift.x") == (if folded { position } else { "4" }),
  )
  assert_true(
    text(saved, layers + "2.shift.x") ==
    (if folded { "-14.4" } else { position }),
  )
  wait(() => call(page, "goto", [v(url)])) |> ignore
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(file)]))
  |> ignore
  wait(() => call(locate(studio, "[data-instance=i1]"), "click", [])) |> ignore
  click(studio, if small { "建模" } else { "Model" })
  choose(
    studio,
    if small {
      "审查文件"
    } else {
      "Review file"
    },
    "scene-manifest.json",
  )
  let result = download(
    page,
    studio,
    if small {
      "下载文件"
    } else {
      "Download file"
    },
    path + ".report.json",
  )
  // Compare with the independent lens integral at 12x scale, or the
  // lower roof height on either side of x = 21 excluding both holes.
  let expected = match (folded, small) {
    (true, true) => 3160.1053527263903
    (true, false) => 3159.564874786166
    (false, true) => 14659.29671574712
    (false, false) => 14646.760714266735
  }
  let tolerance = if folded { 0.0002 } else { 1.0e-6 }
  assert_true(text(result, "objects.0.geometry.kind") == "brep")
  assert_true(text(result, "objects.0.geometry.shells") == "1")
  assert_true(
    (scalar(get(result, "objects.0"), "volume_mm3") - expected).abs() <
    tolerance,
  )
}

///|
async fn check_material_regions(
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
  let studio = locate(page, "dialog.design:not(.ft)")
  let edit = locate(page, "dialog.geo")
  let input = locate(page, "#layout-file")
  let path = root + label("/clip", "/clip-touch")
  wait(() => {
    call(input, "setInputFiles", [v("fixtures/geometry/clip.design.json")])
  })
  |> ignore
  wait(() => call(locate(studio, "[data-instance=i1]"), "click", [])) |> ignore
  click(studio, label("Edit profile", "编辑轮廓"))
  choose(edit, label("Result", "结果"), "3")
  let rows = locate(edit, ".sheet-regions select")
  let first = call(rows, "nth", [v(0)])
  let second = call(rows, "nth", [v(1)])
  ready(second)
  ready(locate(edit, ".sheet-regions button:disabled"))
  wait(() => call(first, "selectOption", [v("0")])) |> ignore
  ready(locate(edit, "button.primary:disabled"))
  wait(() => call(second, "selectOption", [v("0")])) |> ignore
  click(edit, label("Confirm regions", "确认区域"))
  ready(locate(edit, "button.primary:enabled"))
  let depth = label("Height", "高度")
  fill(edit, depth, "15")
  ready(locate(edit, "button.primary:disabled"))
  ready(locate(edit, ".sheet-regions button:enabled"))
  assert_true(@host.number(wait(() => call(rows, "count", []))) == 1)
  assert_true(string(wait(() => call(first, "inputValue", []))) == "0")
  click(edit, label("Confirm regions", "确认区域"))
  fill(edit, depth, "34")
  ready(locate(edit, ".sheet-regions button:disabled"))
  assert_true(string(wait(() => call(second, "inputValue", []))) == "2")
  wait(() => call(second, "scrollIntoViewIfNeeded", [])) |> ignore
  shot(page, path + "-repair")
  wait(() => call(second, "selectOption", [v("0")])) |> ignore
  click(edit, label("Confirm regions", "确认区域"))
  ready(locate(edit, "button.primary:enabled"))
  let ai = !small &&
    text(global_value("process"), "env.MOONMOLD_FACE_AI") == "1"
  if ai {
    wait(() => call(locate(edit, "summary:has-text('Ask AI')"), "click", []))
    |> ignore
    fill(edit, "Describe one change", "Cut region 1")
    click(edit, "Suggest edit")
    wait(() => {
      call(locate(edit, ".direct-note"), "waitFor", [
        obj([("timeout", v(70000))]),
      ])
    })
    |> ignore
  } else {
    let canvas = locate(edit, "canvas")
    let bounds = wait(() => call(canvas, "boundingBox", []))
    let w = scalar(bounds, "width")
    let h = scalar(bounds, "height")
    let k = ((w - 84) / 20).min((h - 84) / 34)
    let pos = obj([("x", v(w / 2 - 2 * k)), ("y", v(h / 2))])
    wait(() => call(canvas, label("click", "tap"), [obj([("position", pos)])]))
    |> ignore
  }
  assert_true(string(wait(() => call(first, "inputValue", []))) == "1")
  assert_true(string(wait(() => call(second, "inputValue", []))) == "0")
  wait(() => call(first, "scrollIntoViewIfNeeded", [])) |> ignore
  shot(page, path)
  click(edit, label("Preview solid", "预览实体"))
  click(studio, label("Apply revision", "应用修订"))
  let file = path + ".design.json"
  let saved = download(page, studio, label("Save design", "保存设计"), file)
  assert_true(
    text(saved, "changes.1.actions.0.layers.1.combine.0") == "Selective",
  )
  if ai {
    assert_true(
      text(saved, "changes.1.actions.0.layers.1.suggestion.step.op") ==
      "cut_region",
    )
  }
  click(studio, label("Undo", "撤销"))
  let redo = label("Redo", "重做")
  ready(locate(studio, "button:has-text('" + redo + "'):enabled"))
  click(studio, redo)
  let redone = download(
    page,
    studio,
    label("Save design", "保存设计"),
    path + ".redo.json",
  )
  assert_true(text(redone, "head") == text(saved, "head"))
  wait(() => call(page, "goto", [v(url)])) |> ignore
  wait(() => call(input, "setInputFiles", [v(file)])) |> ignore
  wait(() => call(locate(studio, "[data-instance=i1]"), "click", [])) |> ignore
  click(studio, label("Model", "建模"))
  choose(studio, label("Review file", "审查文件"), "scene-manifest.json")
  let report = download(
    page,
    studio,
    label("Download file", "下载文件"),
    path + ".report.json",
  )
  assert_true(
    (scalar(get(report, "objects.0"), "volume_mm3") - 18720).abs() < 1.0e-6,
  )
  // A pair of lofts uses the same controls. Change the tool placement
  // while the saved choices remain bound on both original charts.
  wait(() => call(page, "goto", [v(url)])) |> ignore
  wait(() => {
    call(input, "setInputFiles", [v("fixtures/geometry/spring.design.json")])
  })
  |> ignore
  wait(() => call(locate(studio, "[data-instance=i1]"), "click", [])) |> ignore
  click(studio, label("Edit profile", "编辑轮廓"))
  let plane = label("Workplane", "工作平面")
  wait(() => {
    call(locate(edit, "summary:has-text('" + plane + "')"), "click", [])
  })
  |> ignore
  fill(edit, label("Move X", "平移 X"), "0.5")
  ready(locate(edit, "button.primary:enabled"))
  assert_true(string(wait(() => call(first, "inputValue", []))) == "1")
  assert_true(string(wait(() => call(second, "inputValue", []))) == "0")
  wait(() => call(first, "scrollIntoViewIfNeeded", [])) |> ignore
  shot(page, path + "-spring")
  click(edit, label("Preview solid", "预览实体"))
  click(studio, label("Apply revision", "应用修订"))
  let spring = path + "-spring.design.json"
  ignore(download(page, studio, label("Save design", "保存设计"), spring))
  wait(() => call(page, "goto", [v(url)])) |> ignore
  wait(() => call(input, "setInputFiles", [v(spring)])) |> ignore
  wait(() => call(locate(studio, "[data-instance=i1]"), "click", [])) |> ignore
  shot(page, path + "-solid")
  click(studio, label("Model", "建模"))
  choose(studio, label("Review file", "审查文件"), "scene-manifest.json")
  let revised = download(
    page,
    studio,
    label("Download file", "下载文件"),
    path + "-spring.report.json",
  )
  assert_true(
    (scalar(get(revised, "objects.0"), "volume_mm3") - 18847.18880).abs() <
    1.0e-4,
  )
}

///|
async fn check_sheet_regions(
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
  let studio = locate(page, "dialog.design:not(.ft)")
  let edit = locate(page, "dialog.geo")
  let input = locate(page, "#layout-file")
  let path = root + label("/regions-pad", "/regions-pad-touch")
  wait(() => {
    call(input, "setInputFiles", [v("fixtures/geometry/saddle.design.json")])
  })
  |> ignore
  wait(() => call(locate(studio, "[data-instance=i1]"), "click", [])) |> ignore
  click(studio, label("Edit profile", "编辑轮廓"))
  let mode = label("Result", "结果")
  choose(edit, mode, "4")
  let controls = locate(edit, ".sheet-regions select")
  ready(call(controls, "nth", [v(3)]))
  fill(edit, "X2 Y2", "9.5")
  ready(locate(edit, "button.primary:disabled"))
  let retry = label("Reselect regions", "重新选择区域")
  click(edit, retry)
  assert_true(@host.number(wait(() => call(controls, "count", []))) == 3)
  fill(edit, "X2 Y2", "10")
  click(edit, retry)
  ready(call(controls, "nth", [v(3)]))
  let region = label("Region 1 · 360 mm²", "区域 1 · 360 mm²")
  choose(edit, region, "1")
  choose(edit, mode, "3")
  let missing = locate(
    edit, ".sheet-regions select:has(option[value='2']:checked)",
  )
  let confirm = label("Confirm regions", "确认区域")
  for (height, count) in [("9.5", 1), ("10", 2)] {
    fill(edit, "X2 Y2", height)
    ready(locate(edit, "button.primary:disabled"))
    ready(locate(edit, ".sheet-regions button:disabled"))
    assert_true(
      @host.number(wait(() => call(missing, "count", []))) == count.to_double(),
    )
    assert_true(
      string(wait(() => call(call(controls, "first", []), "inputValue", []))) ==
      "1",
    )
    if count == 1 {
      wait(() => call(call(missing, "first", []), "scrollIntoViewIfNeeded", []))
      |> ignore
      shot(page, path + "-repair")
    }
    for _ in 0..<count {
      wait(() => call(call(missing, "first", []), "selectOption", [v("1")]))
      |> ignore
    }
    click(edit, confirm)
    ready(locate(edit, "button.primary:enabled"))
  }
  choose(edit, mode, "4")
  assert_true(
    string(wait(() => call(call(controls, "first", []), "inputValue", []))) ==
    "1",
  )
  choose(edit, mode, "3")
  choose(edit, region, "0")
  let canvas = locate(edit, "canvas")
  let bounds = wait(() => call(canvas, "boundingBox", []))
  let w = scalar(bounds, "width")
  let h = scalar(bounds, "height")
  let k = ((w - 84) / 48).min((h - 84) / 30)
  let pos = obj([("x", v(w / 2 - 12 * k)), ("y", v(h / 2 - 7.5 * k))])
  let action = label("click", "tap")
  wait(() => call(canvas, action, [obj([("position", pos)])])) |> ignore
  let chosen = locate(edit, ".sheet-regions option[value='1']:checked")
  assert_true(@host.number(wait(() => call(chosen, "count", []))) == 3)
  wait(() => call(canvas, action, [obj([("position", pos)])])) |> ignore
  if text(global_value("process"), "env.MOONMOLD_FACE_AI") == "1" {
    let summary = label(
      "Ask AI to edit a region or height", "让 AI 修改区域或高度",
    )
    wait(() => {
      call(locate(edit, "summary:has-text('" + summary + "')"), "click", [])
    })
    |> ignore
    fill(
      edit,
      label("Describe one change", "描述一项修改"),
      label("Keep region 1 on g2", "区域 1 保留 g2"),
    )
    click(edit, label("Suggest edit", "生成修改建议"))
    wait(() => {
      call(locate(edit, ".direct-note"), "waitFor", [
        obj([("timeout", v(70000))]),
      ])
    })
    |> ignore
  } else {
    choose(edit, label("Region 1 · 360 mm²", "区域 1 · 360 mm²"), "1")
  }
  assert_true(
    string(wait(() => call(call(controls, "first", []), "inputValue", []))) ==
    "1",
  )
  wait(() => call(call(controls, "first", []), "scrollIntoViewIfNeeded", []))
  |> ignore
  shot(page, path)
  click(edit, label("Preview solid", "预览实体"))
  click(studio, label("Apply revision", "应用修订"))
  let file = path + ".design.json"
  let saved = download(page, studio, label("Save design", "保存设计"), file)
  assert_true(text(saved, "changes.1.actions.0.layers.1.combine.0") == "Follow")
  if text(global_value("process"), "env.MOONMOLD_FACE_AI") == "1" {
    assert_true(
      text(saved, "changes.1.actions.0.layers.1.suggestion.step.op") == "region",
    )
  }
  click(studio, label("Undo", "撤销"))
  let redo = label("Redo", "重做")
  ready(locate(studio, "button:has-text('" + redo + "'):enabled"))
  click(studio, redo)
  let redone = download(
    page,
    studio,
    label("Save design", "保存设计"),
    path + ".redo.json",
  )
  assert_true(text(redone, "head") == text(saved, "head"))
  wait(() => call(page, "goto", [v(url)])) |> ignore
  wait(() => call(input, "setInputFiles", [v(file)])) |> ignore
  wait(() => call(locate(studio, "[data-instance=i1]"), "click", [])) |> ignore
  click(studio, label("Model", "建模"))
  choose(studio, label("Review file", "审查文件"), "scene-manifest.json")
  let report = download(
    page,
    studio,
    label("Download file", "下载文件"),
    path + ".report.json",
  )
  assert_true(
    (scalar(get(report, "objects.0"), "volume_mm3") - 14040).abs() < 1.0e-6,
  )
}

///|
async fn check_contact(
  page : V,
  root : String,
  url : String,
  small : Bool,
  shifted~ : Bool = false,
  saddle~ : Bool = false,
) -> Unit {
  wait(() => call(page, "goto", [v(url)])) |> ignore
  let studio = locate(page, "dialog.design:not(.ft)")
  let edit = locate(page, "dialog.geo")
  let input = locate(page, "#layout-file")
  wait(() => {
    call(input, "setInputFiles", [
      v(
        if shifted {
          "fixtures/geometry/overlap.design.json"
        } else if saddle {
          "fixtures/geometry/saddle.design.json"
        } else {
          "fixtures/geometry/contact.design.json"
        },
      ),
    ])
  })
  |> ignore
  wait(() => call(locate(studio, "[data-instance=i1]"), "click", [])) |> ignore
  click(studio, if small { "编辑轮廓" } else { "Edit profile" })
  let check = if small {
    "检查曲面接触"
  } else {
    "Inspect surface contact"
  }
  let path = root +
    (if shifted { "/overlap" } else if saddle { "/saddle" } else { "/contact" }) +
    (if small { "-touch" } else { "" })
  click(edit, check)
  if saddle {
    let label = if small { "四支交点" } else { "Four-way junction" }
    let selector = ".grid-contact:has-text('" + label + " (24, 15, 10)')"
    ready(locate(edit, selector))
    shot(page, path + "-junction")
    fill(edit, "X2 Y2", "9.5")
    click(edit, check)
    let arcs = if small { "交线边数 2" } else { "Intersection edges 2" }
    ready(locate(edit, ".grid-contact:has-text('" + arcs + "')"))
    shot(page, path + "-apart")
    fill(edit, "X2 Y2", "10")
    click(edit, check)
    ready(locate(edit, selector))
  } else if shifted {
    let label = if small { "边界接触" } else { "Boundary contact" }
    ready(
      locate(
        edit,
        ".grid-contact:has-text('" +
        label +
        " (24, 15, 10)'):has-text('24 × 30 mm')",
      ),
    )
    shot(page, path + "-boundary")
    fill(edit, "X1 Y2", "9.5")
    click(edit, check)
    ready(
      locate(
        edit,
        if small {
          ".grid-contact:has-text('交线边数 1')"
        } else {
          ".grid-contact:has-text('Intersection edges 1')"
        },
      ),
    )
    shot(page, path + "-arc")
    fill(edit, "X1 Y2", "10")
    let plane = if small { "工作平面" } else { "Workplane" }
    wait(() => {
      call(
        locate(edit, ".geo-datum summary:has-text('" + plane + "')"),
        "click",
        [],
      )
    })
    |> ignore
    let shift_label = if small { "平移 X" } else { "Move X" }
    fill(edit, shift_label, "12")
    click(edit, check)
    ready(
      locate(
        edit,
        if small {
          ".grid-contact:has-text('曲面未接触'):has-text('36 × 30 mm')"
        } else {
          ".grid-contact:has-text('No surface contact'):has-text('36 × 30 mm')"
        },
      ),
    )
    fill(edit, shift_label, "24")
    click(edit, check)
    ready(locate(edit, ".grid-contact:has-text('" + label + " (24, 15, 10)')"))
  } else {
    ready(locate(edit, ".grid-contact:has-text('24, 15, 10')"))
    shot(page, path + "-point")
    fill(edit, "X2 Y2", "0")
    click(edit, check)
    ready(
      locate(
        edit,
        if small {
          ".grid-contact:has-text('请先修复曲线网格')"
        } else {
          ".grid-contact:has-text('Refresh the network')"
        },
      ),
    )
    fill(edit, "X2 Y2", "9.5")
    assert_true(
      @host.number(
        wait(() => call(locate(edit, ".grid-contact:empty"), "count", [])),
      ) ==
      1,
    )
    click(edit, check)
    ready(
      locate(
        edit,
        if small {
          ".grid-contact:has-text('交线边数 2')"
        } else {
          ".grid-contact:has-text('Intersection edges 2')"
        },
      ),
    )
    shot(page, path + "-loop")
    fill(edit, "X2 Y2", "10.5")
    click(edit, check)
    ready(
      locate(
        edit,
        if small {
          ".grid-contact:has-text('曲面未接触')"
        } else {
          ".grid-contact:has-text('No surface contact')"
        },
      ),
    )
    fill(edit, "X2 Y2", "10")
    click(edit, check)
    ready(locate(edit, ".grid-contact:has-text('24, 15, 10')"))
  }
  click(edit, if small { "预览实体" } else { "Preview solid" })
  click(studio, if small { "应用修订" } else { "Apply revision" })
  if !small {
    click(studio, "Model")
    choose(studio, "Review file", "scene-manifest.json")
    let result = download(page, studio, "Download file", path + ".report.json")
    assert_true(
      (scalar(get(result, "objects.0"), "volume_mm3") -
      (if shifted { 6660.0 } else if saddle { 13680.0 } else { 13320.0 })).abs() <
      1.0e-6,
    )
  }
}

///|
async fn check_ridge(
  page : V,
  root : String,
  url : String,
  small : Bool,
) -> Unit {
  wait(() => call(page, "goto", [v(url)])) |> ignore
  let studio = locate(page, "dialog.design:not(.ft)")
  let edit = locate(page, "dialog.geo")
  let input = locate(page, "#layout-file")
  wait(() => {
    call(input, "setInputFiles", [v("fixtures/geometry/ridge.design.json")])
  })
  |> ignore
  wait(() => call(locate(studio, "[data-instance=i1]"), "click", [])) |> ignore
  click(studio, if small { "编辑轮廓" } else { "Edit profile" })
  let label = if small { "壁厚 mm" } else { "Wall thickness mm" }
  let prefix = root + (if small { "/ridge-touch" } else { "/ridge" })
  fill(edit, label, "15")
  ready(locate(edit, "button.primary:disabled"))
  ready(
    locate(
      edit,
      if small {
        "[role=status]:has-text('减小壁厚')"
      } else {
        "[role=status]:has-text('Reduce wall thickness')"
      },
    ),
  )
  shot(page, prefix + "-collapsed")
  fill(edit, label, "0.75")
  ready(locate(edit, "button.primary:enabled"))
  shot(page, prefix + "-edit")
  click(edit, if small { "预览实体" } else { "Preview solid" })
  click(studio, if small { "应用修订" } else { "Apply revision" })
  let revised = download(
    page,
    studio,
    if small {
      "保存设计"
    } else {
      "Save design"
    },
    prefix + ".design.json",
  )
  assert_true(text(revised, "changes.1.actions.0.layers.2.form.1.1") == "0.75")
}
