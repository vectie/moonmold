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
async fn check_constraints(page : V, root : String, url : String) -> Unit {
  wait(() => call(page, "goto", [v(url)])) |> ignore
  let studio = locate(page, "dialog.design:not(.ft)")
  let edit = locate(page, "dialog.ft")
  wait(() => call(locate(page, "#wb-new-fit"), "click", [])) |> ignore
  ready(locate(edit, "output:has-text('86 × 56 × 32')"))
  shot(page, root + "/fit")
  click(edit, "Preview features")
  ready(locate(studio, "p:has-text('82 × 52 × 30')"))
  click(studio, "Apply revision")
  let file = root + "/fit.design.json"
  let saved = download(page, studio, "Save design", file)
  assert_true(text(saved, "schema") == "moonmold.editable-design.v8")
  choose(studio, "Review file", "scene-manifest.json")
  let report = download(
    page,
    studio,
    "Download file",
    root + "/fit.report.json",
  )
  assert_true(
    (scalar(get(report, "objects.0"), "volume_mm3") - 26192).abs() < 0.01,
  )
  for key in ["boundary_edges", "nonmanifold_edges", "orientation_errors"] {
    assert_true(scalar(get(report, "objects.0.topology"), key) == 0)
  }
  click(studio, "Back")
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(file)]))
  |> ignore
  click(studio, "Model")
  click(studio, "Resize +X")
  fill(studio, "Width", "79")
  click(studio, "Finish")
  ready(locate(studio, "[data-notice]:has-text('is driven')"))
  shot(page, root + "/driven-resize")
  if @host.truthy(
      wait(() => {
        call(locate(studio, "button:has-text('Finish')"), "isVisible", [])
      }),
    ) {
    click(studio, "Cancel")
  }
  click(studio, "Changes")
  wait(() => call(locate(studio, "[data-step='~']"), "click", [])) |> ignore
  ready(call(edit, "getByLabel", [v("Width"), obj([("exact", v(true))])]))
  click(edit, "Cancel")
  wait(() => call(locate(studio, "[data-step='constraints']"), "click", []))
  |> ignore
  fill(edit, "Item width", "100")
  ready(locate(edit, "output:has-text('106 × 56 × 32')"))
  choose(edit, "New constraint", "range")
  click(edit, "Add")
  fill(edit, "Preferred", "96")
  fill(edit, "Maximum", "102")
  ready(locate(edit, "[role=status]:has-text('outside')"))
  ready(locate(edit, "button.primary:disabled"))
  shot(page, root + "/conflict")
  fill(edit, "Maximum", "110")
  ready(locate(edit, "output:has-text('Δ 10')"))
  click(edit, "Preview features")
  ready(locate(studio, "p:has-text('106 × 56 × 32'):has-text('Cavity')"))
  shot(page, root + "/fit-review")
  click(studio, "Apply revision")
  click(studio, "Undo")
  let undo = download(page, studio, "Save design", root + "/undo.design.json")
  assert_true(text(undo, "head") == text(saved, "head"))
  click(studio, "Redo")
  let wide = download(
    page,
    studio,
    "Save design",
    root + "/fit-wide.design.json",
  )
  assert_true(text(wide, "changes.1.actions.0.tree.base.1") == "106")
  click(studio, "Model")
  click(studio, "Duplicate")
  fill(studio, "X", "150")
  click(studio, "Finish")
  click(studio, "Features")
  fill(edit, "Item width", "90")
  click(edit, "Preview features")
  click(studio, "Apply revision")
  choose(studio, "Review file", "model.scene.json")
  let pair = download(
    page,
    studio,
    "Download file",
    root + "/fit-pair.scene.json",
  )
  assert_true(text(pair, "objects.0.shape.2.1.1") == "106")
  assert_true(text(pair, "objects.1.shape.2.1.1") == "96")
  ignore(download(page, studio, "Save design", root + "/pair-fit.design.json"))
  click(studio, "Back")
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  wait(() => call(locate(page, "#wb-new-box"), "click", [])) |> ignore
  fill(studio, "Width", "90")
  fill(studio, "Depth", "60")
  click(studio, "Finish")
  click(studio, "Features")
  click(edit, "Hole")
  click(edit, "Constraints")
  choose(edit, "New constraint", "range")
  click(edit, "Add")
  fill(edit, "Preferred", "100")
  click(edit, "Compare sizes")
  ready(locate(edit, "button:has-text('Try 100 mm')"))
  shot(page, root + "/alternatives")
  fill(edit, "Preferred", "110")
  assert_true(
    !@host.truthy(
      wait(() => {
        call(locate(edit, "button:has-text('Try 100 mm')"), "isVisible", [])
      }),
    ),
  )
  fill(edit, "Preferred", "100")
  click(edit, "Compare sizes")
  click(edit, "Try 100 mm")
  ready(locate(edit, "output:has-text('100')"))
  click(edit, "Remove Required range 1")
  click(edit, "Add")
  choose(edit, "Dimension", "1.diameter")
  fill(edit, "Ratio", "0.05")
  fill(edit, "Offset · mm", "0")
  ready(locate(edit, "output:has-text('→ 5 mm')"))
  shot(page, root + "/link")
  click(edit, "Preview features")
  click(studio, "Apply revision")
  click(studio, "Resize +X")
  fill(studio, "Width", "120")
  click(studio, "Finish")
  let linked = download(
    page,
    studio,
    "Download file",
    root + "/linked.scene.json",
  )
  assert_true(text(linked, "objects.0.shape.2.2.0.2.2.1") == "6")
  ignore(download(page, studio, "Save design", root + "/linked.design.json"))
  click(studio, "Features")
  choose(edit, "Driven by", "1.diameter")
  ready(locate(edit, "[role=status]:has-text('cycle')"))
  choose(edit, "Driven by", "width")
  choose(edit, "New constraint", "input")
  click(edit, "Add")
  fill(edit, "Variable name", "Drill")
  fill(edit, "Value", "8")
  click(edit, "Base dimensions")
  click(edit, "Constraints")
  choose(edit, "Driven by", "$Drill")
  fill(edit, "Ratio", "1")
  fill(edit, "Variable name", "Bore")
  ready(locate(edit, "output:has-text('$Bore'):has-text('→ 8 mm')"))
  choose(edit, "New constraint", "align")
  click(edit, "Add")
  choose(edit, "Face axis", "v")
  let align = locate(edit, ".ft-rule:has(.ft-result-2)")
  fill(align, "Offset · mm", "10")
  click(edit, "Preview features")
  click(studio, "Apply revision")
  let driven = download(
    page,
    studio,
    "Download file",
    root + "/driven.scene.json",
  )
  assert_true(text(driven, "objects.0.shape.2.2.0.2.2.1") == "8")
  assert_true(text(driven, "objects.0.shape.2.2.0.1.y") == "40")
  ignore(download(page, studio, "Save design", root + "/driven.design.json"))
  click(studio, "Back")
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
}

///|
async fn run(page : V, root : String, url : String) -> Unit {
  check_stand(page, root, url, false)
  check_context(page, root, url)
  check_constraints(page, root, url)
  wait(() => call(page, "goto", [v(url)])) |> ignore
  let studio = locate(page, "dialog.design:not(.ft)")
  let edit = locate(page, "dialog.ft")
  wait(() => call(locate(page, "#wb-new-box"), "click", [])) |> ignore
  fill(studio, "Depth", "60")
  fill(studio, "Height", "5")
  click(studio, "Finish")
  click(studio, "Features")
  click(edit, "Round corners")
  click(edit, "Hole")
  let sketch = locate(edit, "canvas")
  let bounds = wait(() => call(sketch, "boundingBox", []))
  let x = scalar(bounds, "x") + scalar(bounds, "width") / 2
  let y = scalar(bounds, "y") + scalar(bounds, "height") / 2
  let mouse = prop(page, "mouse")
  wait(() => call(mouse, "move", [v(x), v(y)])) |> ignore
  wait(() => call(mouse, "down", [])) |> ignore
  wait(() => call(mouse, "move", [v(x + 32), v(y)])) |> ignore
  wait(() => call(mouse, "up", [])) |> ignore
  let diam = call(edit, "getByLabel", [v("Diameter · mm")])
  assert_true(@host.number(wait(() => call(diam, "inputValue", []))) > 6)
  fill(edit, "Diameter · mm", "3.2")
  choose(edit, "X reference", "min")
  choose(edit, "Y reference", "min")
  fill(edit, "X offset · mm", "5")
  fill(edit, "Y offset · mm", "5")
  choose(edit, "Pattern", "four")
  shot(page, root + "/sketch")
  click(edit, "Preview features")
  ready(locate(studio, "button:has-text('Apply revision')"))
  shot(page, root + "/review")
  click(studio, "Edit features")
  fill(edit, "Diameter · mm", "4")
  click(edit, "Preview features")
  ready(locate(studio, "p:has-text('Ø4')"))
  click(studio, "Edit features")
  fill(edit, "Diameter · mm", "3.2")
  click(edit, "Preview features")
  ready(locate(studio, "p:has-text('Ø3.2')"))
  click(studio, "Apply revision")
  let file = root + "/plate.design.json"
  let saved = download(page, studio, "Save design", file)
  assert_true(text(saved, "schema") == "moonmold.editable-design.v6")
  let before = download(
    page,
    studio,
    "Download file",
    root + "/plate.scene.json",
  )
  choose(studio, "Review file", "scene-manifest.json")
  let report = download(page, studio, "Download file", root + "/report.json")
  let pi = 3.141592653589793
  let expected = (6000.0 - 16.0 * (4.0 - pi) - 4.0 * pi * 1.6 * 1.6) * 5
  assert_true(
    (scalar(get(report, "objects.0"), "volume_mm3") - expected).abs() < 1.0e-6,
  )
  for key in ["boundary_edges", "nonmanifold_edges", "orientation_errors"] {
    assert_true(scalar(get(report, "objects.0.topology"), key) == 0)
  }
  shot(page, root + "/plate")
  click(studio, "Undo")
  click(studio, "Redo")
  let redone = download(page, studio, "Save design", root + "/redo.design.json")
  assert_true(text(redone, "head") == text(saved, "head"))
  click(studio, "Back")
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(file)]))
  |> ignore
  click(studio, "Model")
  click(studio, "Resize +X")
  fill(studio, "Width", "120")
  click(studio, "Finish")
  let after = download(page, studio, "Download file", root + "/wide.scene.json")
  assert_true(text(before, "objects.0.shape.2.2.1.1.x") == "95")
  assert_true(text(after, "objects.0.shape.2.2.1.1.x") == "115")
  click(studio, "Features")
  click(edit, "Suppress")
  click(edit, "Resume")
  fill(edit, "Diameter · mm", "")
  ready(locate(edit, "button.primary:disabled"))
  fill(edit, "Diameter · mm", "16")
  ready(locate(edit, "[role=status]:not(:empty)"))
  click(edit, "Cancel")
  click(studio, "Force analysis")
  ready(locate(studio, "[data-notice]:has-text('straight circular cylinder')"))
  let wide = download(page, studio, "Save design", root + "/wide.design.json")
  assert_true(text(wide, "head") != text(saved, "head"))
  click(studio, "Duplicate")
  fill(studio, "X", "150")
  click(studio, "Finish")
  click(studio, "Features")
  fill(edit, "Diameter · mm", "4")
  click(edit, "Preview features")
  click(studio, "Apply revision")
  choose(studio, "Review file", "model.scene.json")
  let pair = download(page, studio, "Download file", root + "/pair.scene.json")
  assert_true(text(pair, "objects.0.shape.2.2.0.2.2.1") == "3.2")
  assert_true(text(pair, "objects.1.shape.2.2.0.2.2.1") == "4")
  click(studio, "Features")
  click(edit, "Slot")
  click(edit, "Preview features")
  click(studio, "Apply revision")
  let slot = download(page, studio, "Save design", root + "/slot.design.json")
  assert_true(text(slot, "head") != text(wide, "head"))
  click(studio, "Back")
  wait(() => call(studio, "waitFor", [obj([("state", v("detached"))])]))
  |> ignore
  wait(() => call(locate(page, "#wb-new-box"), "click", [])) |> ignore
  fill(studio, "Height", "30")
  click(studio, "Finish")
  ready(locate(studio, "[data-force]"))
  click(studio, "Front")
  let view = locate(studio, "canvas")
  let box = wait(() => call(view, "boundingBox", []))
  let at = obj([
    ("x", v(scalar(box, "width") / 2 + 65)),
    ("y", v(scalar(box, "height") / 2 + 18)),
  ])
  wait(() => call(view, "click", [obj([("position", at)])])) |> ignore
  click(studio, "Features")
  click(edit, "Hole")
  let face = call(edit, "getByLabel", [v("Base face")])
  let picked = string(wait(() => call(face, "inputValue", [])))
  assert_true(picked == "+Y" || picked == "-Y")
  choose(edit, "Pattern", "line")
  fill(edit, "Count", "3")
  click(edit, "Remove")
  click(edit, "Chamfer")
  click(edit, "Shell")
  click(edit, "Preview features")
  click(studio, "Apply revision")
  choose(studio, "Review file", "scene-manifest.json")
  let hollow = download(page, studio, "Download file", root + "/shell.json")
  assert_true(scalar(get(hollow, "objects.0"), "volume_mm3") < 40000)
  click(studio, "Isometric")
  click(studio, "Features")
  click(edit, "Extrude")
  choose(edit, "Base face", "+X")
  fill(edit, "Length · mm", "12")
  fill(edit, "Width · mm", "8")
  click(edit, "Preview features")
  click(studio, "Apply revision")
  choose(studio, "Review file", "scene-manifest.json")
  let boss = download(page, studio, "Download file", root + "/boss.json")
  assert_true(
    (scalar(get(boss, "objects.0"), "volume_mm3") -
    scalar(get(hollow, "objects.0"), "volume_mm3") -
    480).abs() <
    0.1,
  )
  click(studio, "Features")
  click(edit, "Pocket")
  choose(edit, "Base face", "-Z")
  fill(edit, "Length · mm", "25")
  fill(edit, "Width · mm", "15")
  fill(edit, "Distance · mm", "1")
  click(edit, "Preview features")
  click(studio, "Apply revision")
  choose(studio, "Review file", "scene-manifest.json")
  let pocket = download(page, studio, "Download file", root + "/pocket.json")
  assert_true(
    (scalar(get(boss, "objects.0"), "volume_mm3") -
    scalar(get(pocket, "objects.0"), "volume_mm3") -
    375).abs() <
    0.1,
  )
  let enclosure = download(
    page,
    studio,
    "Save design",
    root + "/enclosure.design.json",
  )
  assert_true(text(enclosure, "schema") == "moonmold.editable-design.v6")
  shot(page, root + "/enclosure")
}

///|
async fn mobile(page : V, root : String, url : String) -> Unit {
  check_stand(page, root, url, true)
  wait(() => call(page, "goto", [v(url)])) |> ignore
  wait(() => call(locate(page, "#wb-new-assembly"), "tap", [])) |> ignore
  click(page, "预览装配")
  click(page, "应用修订")
  click(page, "特征")
  let part = locate(page, "dialog.ft")
  click(part, "凹槽")
  choose(part, "基准面", "-X")
  click(part, "约束")
  choose(part, "新约束", "reference")
  click(part, "添加")
  choose(part, "尺寸", "2.v")
  choose(part, "来源尺寸或基准", "-Z")
  fill(part, "偏移 · mm", "-15")
  ready(locate(part, "button.primary:enabled"))
  shot(page, root + "/context-touch")
  click(part, "预览特征")
  click(page, "应用修订")
  let linked = download(
    page,
    page,
    "保存设计",
    root + "/context-touch.design.json",
  )
  assert_true(text(linked, "changes.1.actions.0.kind") == "memberFeatures")
  click(page, "返回")
  wait(() => call(locate(page, "#wb-new-cylinder"), "tap", [])) |> ignore
  click(page, "完成")
  click(page, "特征")
  let edit = locate(page, "dialog.ft")
  click(edit, "通孔")
  let canvas = locate(edit, "canvas")
  wait(() => call(canvas, "tap", [])) |> ignore
  fill(edit, "直径 · mm", "4")
  fill(edit, "X 偏移 · mm", "10")
  choose(edit, "阵列", "circle")
  fill(edit, "数量", "6")
  shot(page, root + "/touch")
  click(edit, "预览特征")
  ready(locate(page, "button:has-text('应用修订')"))
  shot(page, root + "/touch-review")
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
      if text(global_value("process"), "env.MOONMOLD_CORNER_TRIAL") == "1" {
        "match three variable fillets and reopen on desktop and touch"
      } else if text(global_value("process"), "env.MOONMOLD_GUIDE_TRIAL") == "1" {
        "bind a loft to a plate, change size and reopen on desktop and touch"
      } else if text(global_value("process"), "env.MOONMOLD_GEOMETRY_TRIAL") ==
        "1" {
        "edit curve sections, combine and replay native solids on desktop and touch"
      } else {
        "fit a box, solve linked dimensions, replay a plate and pattern a cylinder in Chrome"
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
              call(prop(api, "dependency_4"), "resolve", [v(".tmp/feature-")]),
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
          call_void(page, "setDefaultTimeout", [v(8500)])
          call_void(page, "on", [
            v("pageerror"),
            v(fn(e : V) { call_void(errors, "push", [prop(e, "message")]) }),
          ])
          let attempt = wrap_async(() => {
            if text(global_value("process"), "env.MOONMOLD_CORNER_TRIAL") == "1" {
              check_variable_corner(page, root, url, small)
              return undef()
            }
            if text(global_value("process"), "env.MOONMOLD_GUIDE_TRIAL") == "1" {
              check_guide_assembly(page, root, url, small)
              return undef()
            }
            check_step(page, root, url, small)
            check_timeline(page, root, url, small)
            if text(global_value("process"), "env.MOONMOLD_GEOMETRY_TRIAL") ==
              "1" {
              check_guide_assembly(page, root, url, small)
              check_repair(page, root, url, small)
              check_edges(page, root, url, small)
              check_variable_corner(page, root, url, small)
              check_direct(page, root, url, small)
              check_regions(page, root, url, small)
              check_associative(page, root, url, small)
              check_topology(page, root, url, small)
              check_geometry(page, root, url, small)
            } else if small {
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
