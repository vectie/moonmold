///|
using @host {
  type V,
  v,
  call,
  call_void,
  prop,
  global_value,
  create,
  obj,
  sequence,
  invoke,
  undef,
  get,
  promise,
  wait,
  text,
  scalar,
  string,
  wrap_async,
}

///|
let api : V = obj([])

///|
fn locate(root : V, s : String) -> V {
  call(root, "locator", [v(s)])
}

///|
async fn click(root : V, name : String) -> Unit {
  let b = call(root, "getByRole", [
    v("button"),
    obj([("name", v(name)), ("exact", v(true))]),
  ])
  wait(() => call(b, "click", [])) |> ignore
}

///|
async fn fill(root : V, name : String, value : String) -> Unit {
  let field = call(root, "getByLabel", [v(name), obj([("exact", v(true))])])
  wait(() => call(field, "fill", [v(value)])) |> ignore
}

///|
async fn ready(el : V) -> Unit {
  wait(() => call(el, "waitFor", [])) |> ignore
}

///|
async fn shot(page : V, path : String) -> Unit {
  wait(() => call(page, "screenshot", [obj([("path", v(path + ".png"))])]))
  |> ignore
}

///|
async fn download(page : V, root : V, name : String, file : String) -> V {
  let event = call(page, "waitForEvent", [v("download")])
  click(root, name)
  let file_obj = wait(() => event)
  wait(() => call(file_obj, "saveAs", [v(file)])) |> ignore
  let raw = wait(() => {
    call(prop(api, "dependency_3"), "readFile", [v(file), v("utf8")])
  })
  call(global_value("JSON"), "parse", [raw])
}

///|
async fn choose(root : V, label : String, option : String) -> Unit {
  let field = call(root, "getByLabel", [v(label), obj([("exact", v(true))])])
  wait(() => call(field, "selectOption", [v(option)])) |> ignore
}

///|
async fn run(page : V, root : String, url : String) -> Unit {
  wait(() => call(page, "goto", [v(url)])) |> ignore
  let studio = locate(page, "dialog.design:not(.ft):not(.ai-model)")
  let ai = locate(page, "dialog.ai-model")
  let edit = locate(page, "dialog.ft")
  if text(global_value("process"), "env.MOONMOLD_CLAW_TRIAL") == "1" {
    return design_test(page, root, studio, ai)
  }
  context_test(page, root, studio, ai)
  assembly_test(page, root, studio, ai)
  wait(() => call(locate(page, "#wb-new-ai"), "click", [])) |> ignore
  click(ai, "Fit an item")
  click(ai, "Generate preview")
  ready(locate(edit, "output:has-text('86 × 56 × 32')"))
  shot(page, root + "/fit-ai")
  click(edit, "Preview features")
  click(studio, "Apply revision")
  let fit = download(page, studio, "Save design", root + "/ai-fit.design.json")
  assert_true(text(fit, "schema") == "moonmold.editable-design.v8")
  assert_true(text(fit, "changes.0.actions.1.tree.rules.0.0") == "Fit")
  click(studio, "AI edit")
  fill(
    ai, "Describe the part or change · mm", "Change the item width to 100 mm.",
  )
  click(ai, "Generate preview")
  ready(locate(studio, "p.ft-evidence:has-text('106 × 56 × 32')"))
  shot(page, root + "/fit-ai-review")
  click(studio, "Apply revision")
  let revised = download(
    page,
    studio,
    "Save design",
    root + "/ai-fit-wide.design.json",
  )
  assert_true(text(revised, "changes.1.actions.0.tree.base.1") == "106")
  assert_true(text(revised, "changes.0.actions.1.tree.base.1") == "86")
  click(studio, "Back")
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  wait(() => call(locate(page, "#wb-new-ai"), "click", [])) |> ignore
  click(ai, "Open box")
  click(ai, "Generate preview")
  click(ai, "Cancel")
  click(studio, "AI model")
  fill(ai, "Describe the part or change · mm", "Make a plate")
  click(ai, "Generate preview")
  ready(locate(ai, "output:not(:empty)"))
  shot(page, root + "/clarification")
  click(ai, "L bracket")
  click(ai, "Generate preview")
  ready(locate(studio, "p:has-text('Extrude'):has-text('41 mm')"))
  shot(page, root + "/bracket")
  click(studio, "Edit request")
  assert_true(
    string(wait(() => call(locate(ai, "textarea"), "inputValue", []))).contains(
      "L bracket",
    ),
  )
  click(ai, "Mounting plate")
  shot(page, root + "/brief")
  click(ai, "Generate preview")
  ready(locate(studio, "button:has-text('Apply revision')"))
  ready(locate(studio, "p:has-text('Ø5 mm'):has-text('mirror')"))
  shot(page, root + "/preview")
  click(studio, "Edit features")
  fill(edit, "Diameter · mm", "4.5")
  click(edit, "Preview features")
  ready(locate(studio, "p:has-text('Ø4.5')"))
  click(studio, "Apply revision")
  let initial = download(
    page,
    studio,
    "Save design",
    root + "/initial.design.json",
  )
  assert_true(text(initial, "schema") == "moonmold.editable-design.v7")
  assert_true(text(initial, "changes.0.actions.1.intent.manual") == "true")
  click(studio, "Undo")
  click(studio, "Redo")
  let redone = download(page, studio, "Save design", root + "/redo.design.json")
  assert_true(text(redone, "head") == text(initial, "head"))
  click(studio, "AI edit")
  choose(ai, "Target", "1")
  fill(
    ai, "Describe the part or change · mm", "Change the hole diameter to 4 mm.",
  )
  shot(page, root + "/target")
  click(ai, "Generate preview")
  ready(locate(studio, "p:has-text('Ø4.5'):has-text('Ø4 ')"))
  shot(page, root + "/local-edit")
  click(studio, "Apply revision")
  let file = root + "/plate.design.json"
  let saved = download(page, studio, "Save design", file)
  assert_true(text(saved, "changes.1.actions.0.intent.focus") == "1")
  let before = download(
    page,
    studio,
    "Download file",
    root + "/plate.scene.json",
  )
  assert_true(text(before, "objects.0.shape.2.2.0.2.2.1") == "4")
  choose(studio, "Review file", "scene-manifest.json")
  let report = download(page, studio, "Download file", root + "/report.json")
  for key in ["boundary_edges", "nonmanifold_edges", "orientation_errors"] {
    assert_true(scalar(get(report, "objects.0.topology"), key) == 0)
  }
  click(studio, "AI edit")
  choose(ai, "Base face", "-Z")
  fill(
    ai, "Describe the part or change · mm", "Add a centred through hole of diameter 8 mm.",
  )
  click(ai, "Generate preview")
  ready(locate(studio, "p:has-text('-Z'):has-text('Ø8')"))
  shot(page, root + "/datum")
  click(studio, "Cancel")
  let discarded = download(
    page,
    studio,
    "Save design",
    root + "/discarded.design.json",
  )
  assert_true(text(saved, "head") == text(discarded, "head"))
  click(studio, "Back")
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  wait(() => {
    call(page, "route", [
      v("**/api/design/intent"),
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
    root + "/replay.scene.json",
  )
  call_void(prop(api, "dependency_1"), "deepEqual", [before, replay])
  click(studio, "AI edit")
  fill(ai, "Describe the part or change · mm", "Add a centred 8 mm hole.")
  click(ai, "Generate preview")
  ready(locate(ai, "output:has-text('Ollama')"))
  click(ai, "Cancel")
  click(studio, "Resize +X")
  fill(studio, "Width", "120")
  click(studio, "Finish")
  let after = download(page, studio, "Download file", root + "/wide.scene.json")
  assert_true(text(after, "objects.0.shape.2.2.1.1.x") == "112")
  shot(page, root + "/reopened")
}

///|
async fn mobile(page : V, root : String, url : String) -> Unit {
  wait(() => call(page, "goto", [v(url)])) |> ignore
  if text(global_value("process"), "env.MOONMOLD_CLAW_TRIAL") == "1" {
    wait(() => call(locate(page, "#wb-new-plan"), "tap", [])) |> ignore
    let dialog = locate(page, "dialog.design-plan")
    fill(
      dialog, "描述零件与连接方式", "底板 90×50×6，四角孔直径 4，边距 8。上板 45×30×3，在底板上方 8，宽度跟随底板的 0.5 倍。",
    )
    click(dialog, "生成计划")
    ready(locate(dialog, ".plan-intake:not([inert])"))
    assert_true(
      @host.truthy(
        wait(() => {
          call(locate(dialog, "output:has-text('2 个零件')"), "isVisible", [])
        }),
      ),
    )
    shot(page, root + "/orchestration-touch")
    click(dialog, "预览设计")
    click(page, "应用修订")
    let pair = download(
      page,
      page,
      "保存设计",
      root + "/orchestration-pair.design.json",
    )
    assert_true(text(pair, "changes.0.actions.0.steps.4.op") == "follow_width")
    shot(page, root + "/orchestration-pair")
    click(page, "返回")
    return
  }
  wait(() => call(locate(page, "#wb-new-assembly"), "tap", [])) |> ignore
  let stack = locate(page, "dialog.assembly-editor")
  choose(stack, "结构", "plates")
  fill(stack, "隔柱高", "20")
  shot(page, root + "/assembly-touch")
  click(stack, "预览装配")
  ready(locate(page, "button:has-text('应用修订')"))
  shot(page, root + "/assembly-touch-review")
  click(page, "应用修订")
  let plates = download(
    page,
    page,
    "保存设计",
    root + "/plates.design.json",
  )
  assert_true(text(plates, "changes.0.actions.0.spec.family") == "plates")
  click(page, "返回")
  wait(() => call(locate(page, "#wb-new-ai"), "tap", [])) |> ignore
  let ai = locate(page, "dialog.ai-model")
  click(ai, "容纳物品")
  click(ai, "生成预览")
  let edit = locate(page, "dialog.ft")
  ready(locate(edit, "output:has-text('86 × 56 × 32')"))
  fill(edit, "物品宽度", "100")
  ready(locate(edit, "output:has-text('106 × 56 × 32')"))
  shot(page, root + "/touch-fit")
  click(edit, "预览特征")
  ready(locate(page, "button:has-text('应用修订')"))
  shot(page, root + "/touch-fit-review")
  click(page, "应用修订")
  let fit = download(page, page, "保存设计", root + "/zh-fit.design.json")
  assert_true(text(fit, "changes.0.actions.1.tree.base.1") == "106")
  assert_true(text(fit, "changes.0.actions.1.intent.manual") == "true")
  click(page, "返回")
  wait(() => call(locate(page, "#wb-new-ai"), "tap", [])) |> ignore
  click(ai, "开口盒")
  shot(page, root + "/touch")
  click(ai, "生成预览")
  ready(locate(page, "button:has-text('应用修订')"))
  shot(page, root + "/touch-review")
  click(page, "应用修订")
  let box = download(page, page, "保存设计", root + "/box.design.json")
  assert_true(
    text(box, "changes.0.actions.1.tree.steps.0.operation.0") == "Shell",
  )
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(@host.merge([api, bindings]))
  let chromium = prop(
    invoke(
      invoke(get(api, "dependency_2.createRequire"), [get(api, "meta.url")]),
      [v("playwright")],
    ),
    "chromium",
  )
  invoke(get(api, "dependency_0.default"), [
    v(
      if text(global_value("process"), "env.MOONMOLD_CLAW_TRIAL") == "1" {
        "plan, revise and reopen MoonClaw products on desktop and touch in Chrome"
      } else {
        "edit linked assemblies in context, revise parts and reopen offline with local Ollama in Chrome"
      },
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let fs = prop(api, "dependency_3")
        wait(() => call(fs, "mkdir", [v(".tmp"), obj([("recursive", v(true))])]))
        |> ignore
        let root = string(
          wait(() => {
            call(fs, "mkdtemp", [
              call(prop(api, "dependency_4"), "resolve", [v(".tmp/ai-")]),
            ])
          }),
        )
        call_void(global_value("console"), "log", [v(root)])
        let server = invoke(get(api, "dependency_5.createOperatorServer"), [
          obj([("workspaceRoot", v(root))]),
        ])
        wait(() => {
          create("Promise", [
            v(fn(r : V) {
              call_void(server, "listen", [v(0), v("127.0.0.1"), r])
            }),
          ])
        })
        |> ignore
        call_void(t, "after", [v(fn() { call_void(server, "close", []) })])
        let url = "http://127.0.0.1:" +
          text(call(server, "address", []), "port")
        let browser = wait(() => {
          call(chromium, "launch", [
            obj([
              ("channel", v("chrome")),
              ("headless", v(true)),
              ("args", sequence([v("--enable-unsafe-swiftshader")])),
            ]),
          ])
        })
        call_void(t, "after", [v(fn() { call(browser, "close", []) })])
        let errors = sequence([])
        for small in [false, true] {
          let page = wait(() => {
            call(browser, "newPage", [
              obj([
                ("locale", v(if small { "zh-CN" } else { "en-US" })),
                ("hasTouch", v(small)),
                (
                  "viewport",
                  if small {
                    obj([("width", v(390)), ("height", v(844))])
                  } else {
                    obj([("width", v(1340)), ("height", v(820))])
                  },
                ),
              ]),
            ])
          })
          call_void(page, "setDefaultTimeout", [v(65000)])
          call_void(page, "on", [
            v("pageerror"),
            v(fn(e : V) { call_void(errors, "push", [prop(e, "message")]) }),
          ])
          if text(global_value("process"), "env.MOONMOLD_CLAW_TRIAL") == "1" {
            call_void(page, "on", [
              v("response"),
              v(fn(response : V) -> V {
                if string(call(response, "url", [])).has_suffix(
                    "/api/design/orchestrate",
                  ) {
                  return promise(() => {
                    call_void(global_value("console"), "log", [
                      wait(() => call(response, "text", [])),
                    ])
                    undef()
                  })
                }
                undef()
              }),
            ])
          }
          let attempt = wrap_async(() => {
            if small {
              mobile(page, root, url)
            } else {
              run(page, root, url)
            }
            undef()
          })
          if attempt is Err(e) {
            shot(page, root + "/error")
            call_void(global_value("console"), "log", [
              errors,
              wait(() => call(locate(page, "body"), "innerText", [])),
            ])
            return @host.reject(e)
          }
        }
        assert_true(scalar(errors, "length") == 0.0)
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
