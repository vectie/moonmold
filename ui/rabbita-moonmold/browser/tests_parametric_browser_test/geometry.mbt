///|
async fn check_geometry(
  page : V,
  root : String,
  url : String,
  small : Bool,
) -> Unit {
  check_ridge(page, root, url, small)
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
