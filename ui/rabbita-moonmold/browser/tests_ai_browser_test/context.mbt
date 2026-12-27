///|
async fn context_test(page : V, root : String, studio : V, ai : V) -> Unit {
  wait(() => call(locate(page, "#wb-new-assembly"), "click", [])) |> ignore
  click(ai, "Preview assembly")
  click(studio, "Apply revision")
  click(studio, "AI edit")
  click(ai, "Side port")
  click(ai, "Generate preview")
  ready(locate(studio, "p:has-text('10 × 4 × 2')"))
  shot(page, root + "/context-port")
  click(studio, "Apply revision")
  wait(() => call(locate(studio, "[data-instance=i2]"), "click", [])) |> ignore
  click(studio, "AI edit")
  click(ai, "Vent row")
  click(ai, "Generate preview")
  ready(locate(studio, "p:has-text('linear ×5')"))
  shot(page, root + "/context-vents")
  click(studio, "Edit features")
  let edit = locate(page, "dialog.ft")
  ready(locate(edit, "output:has-text('15 mm')"))
  shot(page, root + "/context-rule")
  click(edit, "Cancel")
  click(studio, "Apply revision")
  click(studio, "Assembly")
  fill(ai, "Width", "140")
  click(ai, "Preview assembly")
  ready(locate(studio, "p.ft-evidence:has-text('15 → 25 mm')"))
  shot(page, root + "/context-pitch")
  click(studio, "Apply revision")
  click(studio, "Assembly")
  fill(ai, "Bore", "4")
  click(ai, "Preview assembly")
  ready(locate(studio, "p.ft-evidence:has-text('124 × 44')"))
  shot(page, root + "/context-shared")
  click(studio, "Apply revision")
  let file = root + "/context.design.json"
  let saved = download(page, studio, "Save design", file)
  assert_true(text(saved, "schema") == "moonmold.editable-design.v10")
  assert_true(scalar(prop(saved, "changes"), "length") == 5)
  assert_true(text(saved, "changes.1.actions.0.tree.rules.0.2") == "1.wall")
  assert_true(text(saved, "changes.2.actions.0.tree.rules.0.0") == "Reference")
  let scene = download(
    page,
    studio,
    "Download file",
    root + "/context.scene.json",
  )
  assert_true(text(scene, "objects.0.shape.2.1.1.1") == "140")
  assert_true(text(scene, "objects.1.shape.2.2.1.1.x") == "45")
  assert_true(text(scene, "objects.1.shape.2.2.4.1.x") == "120")
  for i in 0..<4 {
    let hole = "objects.1.shape.2.1.2." + i.to_string()
    let post = "objects." + (i + 2).to_string()
    assert_true(text(scene, hole + ".2.2.1") == "4")
    assert_true(text(scene, post + ".shape.2.2.0.2.2.1") == "4")
    for axis in ["x", "y"] {
      assert_true(
        text(scene, hole + ".1." + axis) ==
        text(scene, post + ".shape.1." + axis),
      )
    }
  }
  choose(studio, "Review file", "scene-manifest.json")
  let report = download(
    page,
    studio,
    "Download file",
    root + "/context-manifest.json",
  )
  // The 10 × 4 slot removes about 73 mm³ from exactly one 2 mm wall.
  let volume = scalar(get(report, "objects.0"), "volume_mm3")
  let expected = 38752.0 - 2.0 * (24.0 + 4.0 * 3.141592653589793)
  assert_true(text(report, "objects.0.geometry.kind") == "brep")
  assert_true((volume - expected).abs() < 1.0e-6)
  assert_true(text(scene, "objects.0.shape.2.2.0.1.origin.x") == "-0.001")
  assert_true(text(scene, "objects.0.shape.2.2.0.1.origin.y") == "30")
  assert_true(text(scene, "objects.0.shape.2.2.0.1.origin.z") == "15")
  for part in @host.entries(prop(report, "objects")) {
    for key in ["boundary_edges", "nonmanifold_edges", "orientation_errors"] {
      assert_true(scalar(prop(part, "topology"), key) == 0)
    }
  }
  click(studio, "Undo")
  click(studio, "Redo")
  let redo = download(
    page,
    studio,
    "Save design",
    root + "/context-redo.design.json",
  )
  assert_true(text(saved, "head") == text(redo, "head"))
  click(studio, "Back")
  wait(() => {
    call(page, "route", [
      v("**/api/design/{assembly,intent}"),
      v(fn(route : V) -> V { call(route, "abort", []) }),
    ])
  })
  |> ignore
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(file)]))
  |> ignore
  click(studio, "Model")
  let replay = download(
    page,
    studio,
    "Download file",
    root + "/context-offline.scene.json",
  )
  call_void(prop(api, "dependency_1"), "deepEqual", [scene, replay])
  shot(page, root + "/context-reopened")
  click(studio, "Back")
  wait(() => call(page, "unroute", [v("**/api/design/{assembly,intent}")]))
  |> ignore
}
