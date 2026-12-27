///|
async fn check_timeline(
  page : V,
  root : String,
  url : String,
  small : Bool,
) -> Unit {
  wait(() => call(page, "goto", [v(url)])) |> ignore
  let studio = locate(page, "dialog.design:not(.ft)")
  let edit = locate(page, "dialog.geo")
  let path = "fixtures/geometry/shared-link.design.json"
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(path)]))
  |> ignore
  click(studio, if small { "变更" } else { "Changes" })
  let rail = locate(studio, ".d-timeline")
  ready(locate(rail, "[data-revision='3'][aria-current]"))
  ready(locate(rail, "small:has-text('g2'):has-text('g3')"))
  shot(page, root + (if small { "/timeline-touch" } else { "/timeline" }))
  wait(() => call(locate(rail, "[data-revision='1']"), "click", [])) |> ignore
  ready(locate(rail, "[data-revision='1'][aria-current]"))
  wait(() => call(locate(rail, "[data-revision='2']"), "click", [])) |> ignore
  ready(locate(rail, "[data-revision='2'][aria-current]"))
  if small {
    wait(() => call(locate(rail, "[data-step='g1']"), "click", [])) |> ignore
    ready(edit)
    return
  }
  shot(page, root + "/timeline-redo")
  click(studio, "Redo")
  ready(locate(rail, "[data-revision='3'][aria-current]"))
  let restored = download(
    page,
    studio,
    "Save design",
    root + "/restored.design.json",
  )
  let original = wait(() => {
    call(prop(api, "dependency_3"), "readFile", [v(path), v("utf8")])
  })
  call_void(prop(api, "dependency_1"), "deepEqual", [
    restored,
    call(global_value("JSON"), "parse", [original]),
  ])
  click(studio, "Undo")
  ready(locate(rail, "[data-revision='2'][aria-current]"))
  wait(() => call(locate(rail, "[data-step='g1']"), "click", [])) |> ignore
  click(edit, "Constraints")
  fill(edit, "#1 · Distance · P5 / P6 mm", "84")
  click(edit, "Preview solid")
  click(studio, "Apply revision")
  let branch = download(
    page,
    studio,
    "Save design",
    root + "/branch.design.json",
  )
  assert_true(
    text(branch, "changes.2.parent") == text(restored, "changes.1.digest"),
  )
  assert_true(text(branch, "head") != text(restored, "head"))
  ready(locate(studio, "button:disabled:has-text('Redo')"))
  click(studio, "Changes")
  wait(() => {
    call(
      locate(studio, "summary:has-text('Continue in a new chapter')"),
      "click",
      [],
    )
  })
  |> ignore
  click(studio, "Start chapter")
  ready(locate(rail, "[data-revision='0'][aria-current]"))
  wait(() => call(locate(rail, "summary:has-text('Chapter 1')"), "click", []))
  |> ignore
  ready(locate(rail, "details p:has-text('r3')"))
  ready(locate(rail, "[data-step='g1']"))
  shot(page, root + "/timeline-archive")
}
