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
async fn pick_and_drag(page : V, study : V) -> Unit {
  let canvas = locate(study, "canvas")
  let fixed = call(study, "getByLabel", [v("Fixed face")])
  wait(() => call(canvas, "click", [])) |> ignore
  assert_true(string(wait(() => call(fixed, "inputValue", []))) == "-Y")
  wait(() => call(fixed, "selectOption", [v("-X")])) |> ignore
  // Project the loaded end of this 100 x 10 x 10 beam at the default view.
  let box = wait(() => call(canvas, "boundingBox", []))
  let w = scalar(box, "width")
  let h = scalar(box, "height")
  let x = scalar(box, "x") + w * 0.821
  let y = scalar(box, "y") + h * 0.5 + w * 0.0766 + h.min(w).min(562.5) * 0.1461
  let mouse = prop(page, "mouse")
  wait(() => call(mouse, "move", [v(x), v(y)])) |> ignore
  wait(() => call(mouse, "down", [])) |> ignore
  wait(() => call(mouse, "move", [v(x - 50), v(y), obj([("steps", v(6))])]))
  |> ignore
  wait(() => call(mouse, "up", [])) |> ignore
  let fx = call(study, "getByLabel", [v("X"), obj([("exact", v(true))])])
  assert_true(@host.number(wait(() => call(fx, "inputValue", []))) < -4)
  fill(study, "X", "0")
  fill(study, "Y", "0")
}

///|
async fn run(page : V, root : String, url : String) -> Unit {
  wait(() => call(page, "goto", [v(url)])) |> ignore
  let studio = locate(page, "dialog.design:not(.force-study)")
  let study = locate(page, "dialog.force-study")
  let result = locate(study, ".fa-metric")
  let done = call(result, "first", [])
  wait(() => call(locate(page, "#wb-new-box"), "click", [])) |> ignore
  fill(studio, "Depth", "10")
  fill(studio, "Height", "10")
  click(studio, "Finish")
  click(studio, "Force analysis")
  pick_and_drag(page, study)
  fill(study, "Young’s E · MPa", "100000")
  fill(study, "Poisson’s ν", "0.3")
  click(study, "Solve")
  ready(done)
  shot(page, root + "/stress")
  click(study, "Displacement")
  shot(page, root + "/displacement")
  wait(() => call(locate(study, "summary"), "click", [])) |> ignore
  let input = download(page, study, "Export case", root + "/case.json")
  let res = download(page, study, "Export result", root + "/result.json")
  assert_true((scalar(res, "max_mm") - 0.04).abs() < 0.001)
  assert_true(text(res, "case.revision") == text(input, "revision"))
  assert_true(!@host.truthy(prop(res, "physical_readiness")))
  click(study, "Record study")
  click(studio, "Resize +Z")
  fill(studio, "Height", "20")
  click(studio, "Finish")
  ready(locate(studio, "[data-force]:has-text('mm')"))
  click(studio, "Force analysis")
  ready(done)
  let summary = string(wait(() => call(study, "innerText", [])))
  assert_true(summary.contains("Recorded → current"))
  shot(page, root + "/thicker")
  click(study, "Record study")
  let file = root + "/review.design.json"
  let saved = download(page, studio, "Save design", file)
  assert_true(text(saved, "schema") == "moonmold.force-design.v1")
  assert_true(scalar(prop(saved, "studies"), "length") == 2.0)
  click(studio, "Back")
  wait(() => call(locate(page, "#layout-file"), "setInputFiles", [v(file)]))
  |> ignore
  click(studio, "Force analysis")
  ready(done)
  wait(() => call(locate(study, "summary"), "click", [])) |> ignore
  let latest = download(page, study, "Export result", root + "/thicker.json")
  assert_true(scalar(latest, "max_mm") < scalar(res, "max_mm") / 6)
  assert_true(text(res, "case.revision") != text(latest, "case.revision"))
  let mesh = call(study, "getByLabel", [v("Mesh")])
  wait(() => call(mesh, "selectOption", [v("fine")])) |> ignore
  assert_true(@host.number(wait(() => call(result, "count", []))) == 0.0)
  click(study, "Solve")
  ready(done)
  wait(() => call(locate(study, "summary"), "click", [])) |> ignore
  assert_true(
    string(wait(() => call(study, "innerText", []))).contains(
      "Mesh change only",
    ),
  )
  shot(page, root + "/fine")
  let fine = download(page, study, "Export result", root + "/fine.json")
  assert_true(scalar(prop(fine, "cells"), "length") == 864.0)
  assert_true(
    (scalar(fine, "max_mm") / scalar(latest, "max_mm") - 1.0).abs() < 0.03,
  )
  fill(study, "Z", "0")
  click(study, "Solve")
  assert_true(
    string(wait(() => call(study, "innerText", []))).contains("nonzero load"),
  )
  click(study, "Back to model")
  click(studio, "Undo")
  let undo = download(page, studio, "Save design", root + "/undo.design.json")
  assert_true(scalar(prop(undo, "studies"), "length") == 1.0)
  assert_true(text(undo, "studies.0.revision") == text(input, "revision"))
  click(studio, "Redo")
  let redo = download(page, studio, "Save design", root + "/redo.design.json")
  assert_true(scalar(prop(redo, "studies"), "length") == 2.0)
}

///|
async fn mobile(page : V, root : String, url : String) -> Unit {
  wait(() => call(page, "goto", [v(url)])) |> ignore
  wait(() => call(locate(page, "#wb-new-cylinder"), "tap", [])) |> ignore
  click(page, "完成")
  click(page, "受力分析")
  let study = locate(page, "dialog.force-study")
  click(study, "求解")
  ready(call(locate(study, ".fa-metric"), "first", []))
  let c = wait(() => call(locate(study, "canvas"), "boundingBox", []))
  assert_true(scalar(c, "height") >= 180)
  shot(page, root + "/touch")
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
    v("solve, record, edit, compare and reopen static studies in Chrome"),
    v(fn(t : V) -> V {
      promise(() => {
        let fs = prop(api, "dependency_3")
        wait(() => call(fs, "mkdir", [v(".tmp"), obj([("recursive", v(true))])]))
        |> ignore
        let root = string(
          wait(() => {
            call(fs, "mkdtemp", [
              call(prop(api, "dependency_4"), "resolve", [v(".tmp/force-")]),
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
