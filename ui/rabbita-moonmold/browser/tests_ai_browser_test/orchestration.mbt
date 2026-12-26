///|
async fn design_test(page : V, root : String, studio : V, ai : V) -> Unit {
  wait(() => call(locate(page, "#wb-new-plan"), "click", [])) |> ignore
  let path = root + "/intake.json"
  let plan =
    #|{"contract_id":"moonproj.project-plan-artifact.v1","operation_ref":"moonproj/project.plan.prepare@0.1.0","output_schema_ref":"moonproj/project-plan-artifact@1.0.0","plan_request_id":"case-plan","attempt_id":"run-1","request_digest":"sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa","claim_ceiling":"digital-artifact","tasks":[{"task_id":"part-1","owner_id":"design","name":"Create a case with outer dimensions 100 x 60 x 30 mm, wall thickness 2 mm, lid thickness 3 mm, gap 0 mm. Four hollow posts with outer diameter 8 mm, bore diameter 3 mm, inset 10 mm. A centred right wall slot 12 x 5 mm. One row of 7 lid vents, diameter 4 mm, end margin 15 mm, centred at y=0."},{"task_id":"part-2","owner_id":"review","name":"Unrelated task"}]}
  wait(() => call(prop(api, "dependency_3"), "writeFile", [v(path), v(plan)]))
  |> ignore
  wait(() => call(locate(ai, "input[type=file]"), "setInputFiles", [v(path)]))
  |> ignore
  choose(ai, "Use task as brief", "part-1")
  click(ai, "Plan design")
  ready(locate(ai, ".plan-intake:not([inert])"))
  assert_true(
    @host.truthy(
      wait(() => call(locate(ai, "output:has-text('6 parts')"), "isVisible", [])),
    ),
  )
  shot(page, root + "/orchestration-plan")
  fill(ai, "Bore Ø", "9")
  ready(locate(ai, "output:has-text('Bore must')"))
  assert_true(
    @host.truthy(
      wait(() => call(locate(ai, "button.primary"), "isDisabled", [])),
    ),
  )
  shot(page, root + "/orchestration-error")
  click(ai, "Repair plan")
  ready(locate(ai, ".plan-intake:not([inert])"))
  assert_true(
    string(
      wait(() => call(call(ai, "getByLabel", [v("Bore Ø")]), "inputValue", [])),
    ) ==
    "3",
  )
  click(ai, "Lid vents")
  shot(page, root + "/orchestration-repaired")
  click(ai, "Preview design")
  ready(locate(studio, "button:has-text('Revise plan')"))
  shot(page, root + "/orchestration-review")
  click(studio, "Revise plan")
  fill(ai, "Wall", "2.5")
  click(ai, "Preview design")
  ready(locate(studio, "p:has-text('Wall 2.5')"))
  click(studio, "Apply revision")
  let file = root + "/orchestration.design.json"
  let saved = download(page, studio, "Save design", file)
  assert_true(text(saved, "schema") == "moonmold.editable-design.v12")
  assert_true(scalar(prop(saved, "changes"), "length") == 1)
  let record = get(saved, "changes.0.actions.0")
  assert_true(text(record, "task.task_id") == "part-1")
  assert_true(text(record, "steps.0.args.3") == "2.5")
  assert_true(text(record, "steps.2.op") == "wall_slot")
  assert_true(text(record, "steps.3.op") == "vent_row")
  assert_true(@host.truthy(prop(record, "manual")))
  assert_false(
    string(call(global_value("JSON"), "stringify", [saved])).contains(
      "Unrelated task",
    ),
  )
  let scene = download(
    page,
    studio,
    "Download file",
    root + "/orchestration.scene.json",
  )
  assert_true(scalar(prop(scene, "objects"), "length") == 6)
  assert_true(text(scene, "objects.0.shape.2.2.0.1.origin.x") == "97.5")
  assert_true(scalar(get(scene, "objects.1.shape.2.2"), "length") == 7)
  click(studio, "Undo")
  click(studio, "Redo")
  let redo = download(
    page,
    studio,
    "Save design",
    root + "/orchestration-redo.design.json",
  )
  assert_true(text(redo, "head") == text(saved, "head"))
  click(studio, "Back")
  wait(() => {
    call(page, "route", [
      v("**/api/design/orchestrate"),
      v(fn(route : V) -> V { call(route, "abort", []) }),
    ])
  })
  |> ignore
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(file)]))
  |> ignore
  click(studio, "Model")
  let reopened = download(
    page,
    studio,
    "Download file",
    root + "/orchestration-offline.scene.json",
  )
  call_void(prop(api, "dependency_1"), "deepEqual", [scene, reopened])
  shot(page, root + "/orchestration-reopened")
  wait(() => call(locate(studio, "[data-instance=i2]"), "click", [])) |> ignore
  click(studio, "Assembly")
  fill(ai, "Width", "130")
  click(ai, "Preview assembly")
  click(studio, "Apply revision")
  let wide = download(
    page,
    studio,
    "Save design",
    root + "/orchestration-wide.design.json",
  )
  assert_true(text(wide, "schema") == "moonmold.editable-design.v12")
  assert_true(text(wide, "changes.1.actions.0.spec.width") == "130")
  let updated = download(
    page,
    studio,
    "Download file",
    root + "/orchestration-wide.scene.json",
  )
  assert_true(
    (scalar(get(updated, "objects.1.shape.2.2.6.1"), "x") - 115).abs() < 0.00001,
  )
  click(studio, "Back")
  wait(() => call(page, "unroute", [v("**/api/design/orchestrate")])) |> ignore
}
