///|
async fn check_context(page : V, root : String, url : String) -> Unit {
  wait(() => call(page, "goto", [v(url)])) |> ignore
  let studio = locate(page, "dialog.design:not(.ft):not(.ai-model)")
  let edit = locate(page, "dialog.ft")
  let shared = locate(page, "dialog.assembly-editor")
  wait(() => call(locate(page, "#wb-new-assembly"), "click", [])) |> ignore
  click(shared, "Preview assembly")
  click(studio, "Apply revision")
  wait(() => call(locate(studio, "[data-instance=i2]"), "click", [])) |> ignore
  click(studio, "Features")
  click(edit, "Hole")
  click(edit, "Constraints")
  choose(edit, "New constraint", "reference")
  click(edit, "Add")
  choose(edit, "Dimension", "2.u")
  choose(edit, "Source part", "i4")
  choose(edit, "Source dimension or datum", "X.mid")
  fill(edit, "Offset · mm", "-10")
  ready(locate(edit, "output:has-text('→ 32 mm')"))
  shot(page, root + "/context-axis")
  click(edit, "Preview features")
  click(studio, "Apply revision")
  click(studio, "Resize +X")
  fill(studio, "Width", "140")
  click(studio, "Finish")
  ready(locate(studio, "p.ft-evidence:has-text('32 → 52 mm')"))
  shot(page, root + "/context-axis-wide")
  click(studio, "Apply revision")
  let scene = download(
    page,
    studio,
    "Download file",
    root + "/context-axis.scene.json",
  )
  assert_true(text(scene, "objects.1.shape.2.2.0.1.x") == "122")
  assert_true(text(scene, "objects.3.shape.1.x") == "132")
  wait(() => call(locate(studio, "[data-instance=i2]"), "click", [])) |> ignore
  click(studio, "Features")
  click(edit, "Remove Part reference 1")
  click(edit, "2 Hole")
  click(edit, "Remove")
  click(edit, "Preview features")
  click(studio, "Apply revision")
  let saved = download(
    page,
    studio,
    "Save design",
    root + "/context-remove.design.json",
  )
  assert_true(text(saved, "schema") == "moonmold.editable-design.v10")
  assert_true(
    scalar(get(saved, "changes.3.actions.0.tree.steps"), "length") == 1,
  )
  click(studio, "Back")
}
