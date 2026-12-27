///|
async fn assembly_test(page : V, root : String, studio : V, ai : V) -> Unit {
  wait(() => call(locate(page, "#wb-new-assembly"), "click", [])) |> ignore
  fill(
    ai, "Describe an assembly", "做一个 100×60×30 mm 的带盖外壳，壁厚 2，盖厚 3，盖板间隙 0.5，四个安装柱外径 8，孔径 3，中心距边 8。",
  )
  click(ai, "Fill dimensions")
  ready(locate(ai, "output:has-text('Review the dimensions')"))
  shot(page, root + "/assembly")
  fill(ai, "Post diameter", "15")
  ready(locate(ai, "output:has-text('Posts overlap')"))
  fill(ai, "Post diameter", "8")
  click(ai, "Preview assembly")
  ready(locate(studio, "p.ft-evidence:has-text('84 × 44')"))
  shot(page, root + "/assembly-review")
  click(studio, "Inside")
  shot(page, root + "/assembly-inside")
  click(studio, "Candidate")
  click(studio, "Edit assembly")
  click(ai, "Preview assembly")
  click(studio, "Apply revision")
  let initial = download(
    page,
    studio,
    "Save design",
    root + "/assembly.design.json",
  )
  assert_true(text(initial, "schema") == "moonmold.editable-design.v9")
  let before = download(
    page,
    studio,
    "Download file",
    root + "/assembly.scene.json",
  )
  assert_true(scalar(prop(before, "objects"), "length") == 6)
  wait(() => call(locate(studio, "[data-instance=i2]"), "click", [])) |> ignore
  click(studio, "Assembly")
  fill(
    ai, "Describe a change", "将宽度改为 120 mm，盖板间隙改为 1 mm",
  )
  click(ai, "Fill dimensions")
  ready(locate(ai, "output:has-text('Review the dimensions')"))
  click(ai, "Preview assembly")
  ready(locate(studio, "p.ft-evidence:has-text('104 × 44')"))
  shot(page, root + "/assembly-wide")
  click(studio, "Apply revision")
  let file = root + "/assembly-wide.design.json"
  let updated = download(page, studio, "Save design", file)
  assert_true(text(updated, "changes.1.actions.0.spec.width") == "120")
  assert_true(text(updated, "changes.1.actions.0.spec.gap") == "1")
  let after = download(
    page,
    studio,
    "Download file",
    root + "/assembly-wide.scene.json",
  )
  for i in 0..<6 {
    let k = "objects." + i.to_string()
    assert_true(text(before, k + ".id") == text(after, k + ".id"))
    if i >= 2 {
      for axis in ["x", "y"] {
        let hole = "objects.1.shape.2.2." + (i - 2).to_string() + ".1." + axis
        assert_true(text(after, k + ".shape.1." + axis) == text(after, hole))
      }
    }
  }
  assert_true(text(before, "objects.3.shape.1.x") == "92")
  assert_true(text(after, "objects.3.shape.1.x") == "112")
  assert_true(text(after, "objects.2.shape.1.x") == "8")
  assert_true(text(after, "objects.1.shape.1.z") == "31")
  click(studio, "Undo")
  click(studio, "Redo")
  let restored = download(
    page,
    studio,
    "Save design",
    root + "/assembly-redo.design.json",
  )
  assert_true(text(updated, "head") == text(restored, "head"))
  choose(studio, "Review file", "scene-manifest.json")
  let manifest = download(
    page,
    studio,
    "Download file",
    root + "/assembly-manifest.json",
  )
  assert_true(
    (scalar(get(manifest, "objects.0"), "volume_mm3") - 34112).abs() < 0.001,
  )
  for part in @host.entries(prop(manifest, "objects")) {
    for key in ["boundary_edges", "nonmanifold_edges", "orientation_errors"] {
      assert_true(scalar(prop(part, "topology"), key) == 0)
    }
  }
  click(studio, "Back")
  wait(() => {
    call(page, "route", [
      v("**/api/design/assembly"),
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
    root + "/assembly-offline.scene.json",
  )
  call_void(prop(api, "dependency_1"), "deepEqual", [after, replay])
  click(studio, "Assembly")
  fill(ai, "Describe a change", "Set the width to 150")
  click(ai, "Fill dimensions")
  ready(locate(ai, "output:has-text('Ollama')"))
  fill(ai, "Describe a change", "")
  fill(ai, "Bore", "4")
  click(ai, "Preview assembly")
  click(studio, "Apply revision")
  let manual = download(
    page,
    studio,
    "Download file",
    root + "/assembly-manual.scene.json",
  )
  assert_true(text(manual, "objects.1.shape.2.2.0.2.2.1") == "4")
  assert_true(text(manual, "objects.5.shape.2.2.0.2.2.1") == "4")
  click(studio, "Resize +X")
  fill(studio, "Width", "140")
  click(studio, "Finish")
  ready(locate(studio, "p.ft-evidence:has-text('124 × 44')"))
  click(studio, "Apply revision")
  let resized = download(
    page,
    studio,
    "Download file",
    root + "/assembly-grip.scene.json",
  )
  assert_true(text(resized, "objects.1.shape.2.1.1") == "140")
  assert_true(text(resized, "objects.3.shape.1.x") == "132")
  click(studio, "Assembly")
  click(ai, "Unlink parts")
  click(studio, "Apply revision")
  click(studio, "Features")
  click(locate(page, "dialog.ft"), "Cancel")
  ignore(download(page, studio, "Save design", root + "/unlinked.design.json"))
  click(studio, "Back")
}
