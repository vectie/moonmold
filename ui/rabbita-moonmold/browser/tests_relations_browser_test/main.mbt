///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  make,
  truthy,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  wait,
  promise,
  wrap_async,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
let chromium : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  chromium.val = prop(
    invoke(
      invoke(prop(prop(api_bindings, "dependency_2"), "createRequire"), [
        prop(prop(api_bindings, "meta"), "url"),
      ]),
      [v("playwright")],
    ),
    "chromium",
  )
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "balance, constrained alternatives and historical reruns in desktop and mobile Chrome",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "mkdir"), [
            invoke(prop(prop(api_bindings, "dependency_4"), "resolve"), [
              v(".tmp"),
            ]),
            obj([("recursive", v(true))]),
          ])
        })
        |> ignore
        let root : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "mkdtemp"), [
            invoke(prop(prop(api_bindings, "dependency_4"), "resolve"), [
              v(".tmp/relations-browser-"),
            ]),
          ])
        })
        @host.checked(() => call(global_value("console"), "log", [root]))
        |> ignore
        let server : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_5"), "createOperatorServer"),
            [obj([("workspaceRoot", root)])],
          )
        })
        wait(() => {
          make(global_value("Promise"), [
            v(fn(r : V) -> V {
              return call(server, "listen", [v(0), v("127.0.0.1"), r])
            }),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(t, "after", [v(fn() -> V { return call(server, "close", []) })])
        })
        |> ignore
        let browser : V = wait(() => {
          call(chromium.val, "launch", [
            obj([
              ("channel", v("chrome")),
              ("headless", v(true)),
              ("args", sequence([v("--enable-unsafe-swiftshader")])),
            ]),
          ])
        })
        @host.checked(() => {
          call(t, "after", [v(fn() -> V { return call(browser, "close", []) })])
        })
        |> ignore
        let page : V = wait(() => {
          call(browser, "newPage", [
            obj([
              ("locale", v("en-US")),
              ("viewport", obj([("width", v(1340)), ("height", v(820))])),
            ]),
          ])
        })
        let errors : V = sequence([])
        @host.checked(() => {
          call(page, "on", [
            v("pageerror"),
            v(fn(e : V) -> V {
              call(global_value("console"), "log", [prop(e, "message")])
              |> ignore
              call(errors, "push", [prop(e, "message")]) |> ignore
              undef()
            }),
          ])
        })
        |> ignore
        let keep_edits : V = v(false)
        @host.checked(() => {
          call(page, "on", [
            v("dialog"),
            v(fn(d : V) -> V {
              return if truthy(keep_edits) {
                call(d, "dismiss", [])
              } else {
                call(d, "accept", [])
              }
            }),
          ])
        })
        |> ignore
        @host.checked(() => call(page, "setDefaultTimeout", [v(30000)]))
        |> ignore
        let studio : V = @host.checked(() => {
          call(page, "locator", [v("dialog.design")])
        })
        let btn : V = v(fn(name : V) -> V {
          return call(studio, "getByRole", [
            v("button"),
            obj([("name", name), ("exact", v(true))]),
          ])
        })
        let idle : V = v(fn() -> V {
          return call(
            call(studio, "locator", [v(".wb-app[aria-busy=\"false\"]")]),
            "waitFor",
            [],
          )
        })
        let back : V = v(fn() -> V {
          return call(invoke(btn, [v("Back")]), "click", [])
        })
        let open_value : V = v(fn(file : V) -> V {
          promise(() => {
            wait(() => {
              call(
                call(page, "locator", [v("#layout-file")]),
                "setInputFiles",
                [file],
              )
            })
            |> ignore
            wait(() => invoke(idle, [])) |> ignore
            undef()
          })
        })
        let capture : V = v(fn(name : V) -> V {
          promise(() => {
            wait(() => call(page, "waitForTimeout", [v(350)])) |> ignore
            wait(() => {
              call(page, "screenshot", [
                obj([
                  (
                    "path",
                    combine(combine(combine(root, v("/")), name), v(".png")),
                  ),
                ]),
              ])
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              wait(() => fits_width(studio)),
              v(true),
            ])
            |> ignore
            undef()
          })
        })
        let attempted = wrap_async(() => {
          wait(() => {
            call(page, "goto", [
              combine(
                v("http://127.0.0.1:"),
                prop(call(server, "address", []), "port"),
              ),
            ])
          })
          |> ignore
          wait(() => {
            call(call(page, "locator", [v("#wb-example")]), "click", [])
          })
          |> ignore
          wait(() => invoke(idle, [])) |> ignore
          let summary : V = v(fn(name : V) -> V {
            return call(
              call(studio, "locator", [v("summary"), obj([("hasText", name)])]),
              "click",
              [],
            )
          })
          wait(() => {
            call(call(studio, "locator", [v("[data-instance=i2]")]), "click", [])
          })
          |> ignore
          wait(() => call(invoke(btn, [v("Inspect")]), "click", [])) |> ignore
          wait(() => {
            call(
              call(studio, "getByLabel", [v("Second instance")]),
              "selectOption",
              [v("i3")],
            )
          })
          |> ignore
          wait(() => {
            call(
              call(studio, "getByLabel", [
                v("Purpose"),
                obj([("exact", v(true))]),
              ]),
              "selectOption",
              [v("range")],
            )
          })
          |> ignore
          wait(() => {
            call(call(studio, "getByLabel", [v("Minimum · mm")]), "fill", [
              v("70"),
            ])
          })
          |> ignore
          wait(() => {
            call(call(studio, "getByLabel", [v("Maximum · mm")]), "fill", [
              v("73"),
            ])
          })
          |> ignore
          wait(() => {
            call(call(studio, "getByLabel", [v("Preferred · mm")]), "fill", [
              v("70"),
            ])
          })
          |> ignore
          wait(() => call(invoke(btn, [v("Measure & remember")]), "click", []))
          |> ignore
          wait(() => invoke(summary, [v("Compare side gaps")])) |> ignore
          wait(() => {
            call(
              call(studio, "getByLabel", [v("Middle instance")]),
              "selectOption",
              [v("i4")],
            )
          })
          |> ignore
          wait(() => call(invoke(btn, [v("Track balance")]), "click", []))
          |> ignore
          wait(() => invoke(idle, [])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("6 \\/ 6 mm"), v("")]),
          ])
          |> ignore
          wait(() => invoke(summary, [v("Edit or recheck balance")])) |> ignore
          wait(() => {
            call(
              call(call(studio, "getByLabel", [v("Balance goal")]), "last", []),
              "selectOption",
              [v("exact")],
            )
          })
          |> ignore
          wait(() => {
            call(invoke(btn, [v("Save & check all three pairs")]), "click", [])
          })
          |> ignore
          wait(() => invoke(idle, [])) |> ignore
          let calculate : V = v(fn() -> V {
            promise(() => {
              wait(() => invoke(summary, [v("Find feasible spans")])) |> ignore
              wait(() => {
                call(call(studio, "getByLabel", [v("Support shift")]), "fill", [
                  v("0.25"),
                ])
              })
              |> ignore
              wait(() => call(invoke(btn, [v("Calculate spans")]), "click", []))
              |> ignore
              undef()
            })
          })
          wait(() => invoke(calculate, [])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("Even if centered"), v("")]),
          ])
          |> ignore
          wait(() => call(invoke(btn, [v("Undo")]), "click", [])) |> ignore
          wait(() => invoke(idle, [])) |> ignore
          wait(() => invoke(calculate, [])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("70.5 – 72.5 mm"), v("")]),
          ])
          |> ignore
          wait(() => invoke(capture, [v("interval")])) |> ignore
          wait(() => {
            call(invoke(btn, [v("Compare feasible moves")]), "click", [])
          })
          |> ignore
          let first : V = v("Preview · Nearest preference · 70.5 mm")
          wait(() => call(invoke(btn, [first]), "waitFor", [])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("Worst span margin 1 mm"), v("")]),
          ])
          |> ignore
          wait(() => {
            call(call(studio, "getByLabel", [v("Reason for choice")]), "fill", [
              v("Closest allowed span"),
            ])
          })
          |> ignore
          wait(() => invoke(capture, [v("comparison")])) |> ignore
          wait(() => call(invoke(btn, [first]), "click", [])) |> ignore
          wait(() => call(invoke(btn, [v("Original bounds")]), "click", []))
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [
              v("Nominal margin 0.5 mm · Worst trial 0 mm"),
              v(""),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            v(
              number(
                wait(() => {
                  call(call(studio, "locator", [v("path.ghost")]), "count", [])
                }),
              ) >
              0.0,
            ),
          ])
          |> ignore
          wait(() => call(prop(page, "keyboard"), "down", [v("b")])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              call(invoke(btn, [v("Before")]), "getAttribute", [
                v("aria-pressed"),
              ])
            }),
            v("true"),
          ])
          |> ignore
          wait(() => call(prop(page, "keyboard"), "up", [v("b")])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              call(invoke(btn, [v("Original bounds")]), "getAttribute", [
                v("aria-pressed"),
              ])
            }),
            v("true"),
          ])
          |> ignore
          let pair : V = @host.checked(() => {
            call(call(studio, "locator", [v(".d-locate")]), "first", [])
          })
          wait(() => call(pair, "click", [])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => call(pair, "getAttribute", [v("aria-pressed")])),
            v("true"),
          ])
          |> ignore
          wait(() => call(pair, "click", [])) |> ignore
          wait(() => call(invoke(btn, [v("Back to options")]), "click", []))
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              call(
                call(studio, "getByLabel", [v("Reason for choice")]),
                "inputValue",
                [],
              )
            }),
            v("Closest allowed span"),
          ])
          |> ignore
          wait(() => call(invoke(btn, [first]), "click", [])) |> ignore
          wait(() => call(invoke(btn, [v("Apply revision")]), "click", []))
          |> ignore
          wait(() => call(invoke(btn, [v("Changes")]), "click", [])) |> ignore
          wait(() => invoke(summary, [v("Continue in a new chapter")]))
          |> ignore
          wait(() => call(invoke(btn, [v("Start chapter")]), "click", []))
          |> ignore
          wait(() => invoke(idle, [])) |> ignore
          let file : V = combine(root, v("/continued.design.json"))
          let download : V = @host.checked(() => {
            call(page, "waitForEvent", [v("download")])
          })
          wait(() => call(invoke(btn, [v("Save design")]), "click", []))
          |> ignore
          ({
            let pending_item = call(wait(() => download), "saveAs", [file])
            wait(() => pending_item)
          })
          |> ignore
          wait(() => invoke(back, [])) |> ignore
          wait(() => call(page, "reload", [])) |> ignore
          wait(() => invoke(open_value, [file])) |> ignore
          wait(() => call(invoke(btn, [v("Changes")]), "click", [])) |> ignore
          wait(() => invoke(summary, [v("Closest allowed span")])) |> ignore
          wait(() => {
            call(
              call(studio, "getByLabel", [v("Rerun motion")]),
              "selectOption",
              [v("linked")],
            )
          })
          |> ignore
          wait(() => {
            call(invoke(btn, [v("Rerun on current design")]), "click", [])
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("Worst span margin 0.5 mm"), v("")]),
          ])
          |> ignore
          wait(() => invoke(capture, [v("rerun")])) |> ignore
          let mobile : V = wait(() => {
            call(browser, "newPage", [
              obj([
                ("locale", v("zh-CN")),
                ("viewport", obj([("width", v(390)), ("height", v(844))])),
              ]),
            ])
          })
          @host.checked(() => {
            call(mobile, "on", [
              v("pageerror"),
              v(fn(e : V) -> V {
                return call(errors, "push", [prop(e, "message")])
              }),
            ])
          })
          |> ignore
          wait(() => call(mobile, "goto", [call(page, "url", [])])) |> ignore
          wait(() => {
            call(
              call(mobile, "locator", [v("#layout-file")]),
              "setInputFiles",
              [file],
            )
          })
          |> ignore
          let zh : V = @host.checked(() => {
            call(mobile, "locator", [v("dialog.design")])
          })
          wait(() => {
            call(
              call(zh, "getByRole", [
                v("button"),
                obj([("name", v("检查")), ("exact", v(true))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => {
            call(
              call(zh, "locator", [
                v("summary"),
                obj([("hasText", v("查找可行跨度"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => {
            call(call(zh, "getByLabel", [v("支撑偏移")]), "fill", [
              v("0.25"),
            ])
          })
          |> ignore
          wait(() => {
            call(
              call(zh, "getByRole", [
                v("button"),
                obj([("name", v("计算跨度"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => {
            call(
              call(zh, "getByRole", [
                v("button"),
                obj([("name", v("比较可行位移"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => {
            call(
              call(zh, "getByRole", [
                v("button"),
                obj([
                  (
                    "name",
                    make(global_value("RegExp"), [
                      v("预览 · 最大跨度余量"),
                      v(""),
                    ]),
                  ),
                ]),
              ]),
              "waitFor",
              [],
            )
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(zh, "innerText", [])),
            make(global_value("RegExp"), [v("固定 i4"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            wait(() => fits_width(call(zh, "locator", [v(".wb-inspector")]))),
          ])
          |> ignore
          wait(() => {
            call(mobile, "screenshot", [
              obj([("path", combine(root, v("/zh-comparison.png")))]),
            ])
          })
          |> ignore
          wait(() => {
            call(
              call(zh, "getByRole", [
                v("button"),
                obj([
                  (
                    "name",
                    make(global_value("RegExp"), [
                      v("预览 · 最大跨度余量"),
                      v(""),
                    ]),
                  ),
                ]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          let apply_value : V = @host.checked(() => {
            call(zh, "getByRole", [
              v("button"),
              obj([("name", v("应用修订"))]),
            ])
          })
          wait(() => call(apply_value, "waitFor", [])) |> ignore
          let rect : V = wait(() => call(apply_value, "boundingBox", []))
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              v(number(combine(prop(rect, "y"), prop(rect, "height"))) <= 844.0),
            ])
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            v(
              number(
                prop(
                  wait(() => {
                    call(call(zh, "locator", [v("canvas")]), "boundingBox", [])
                  }),
                  "height",
                ),
              ) >=
              240.0,
            ),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            v(
              number(
                prop(
                  wait(() => {
                    call(
                      call(zh, "locator", [v(".wb-inspector")]),
                      "boundingBox",
                      [],
                    )
                  }),
                  "height",
                ),
              ) >=
              110.0,
            ),
          ])
          |> ignore
          wait(() => {
            call(
              call(zh, "getByRole", [
                v("button"),
                obj([("name", v("展开详情"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            v(
              number(
                prop(
                  wait(() => {
                    call(
                      call(zh, "locator", [v(".wb-inspector")]),
                      "boundingBox",
                      [],
                    )
                  }),
                  "height",
                ),
              ) >=
              600.0,
            ),
          ])
          |> ignore
          wait(() => {
            call(
              call(zh, "getByRole", [
                v("button"),
                obj([("name", v("返回画布"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => {
            call(
              call(zh, "getByRole", [
                v("button"),
                obj([("name", v("保留原版"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => call(apply_value, "count", [])),
            v(0),
          ])
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [errors, sequence([])],
            )
          })
          |> ignore
          fallthrough
        })
        match attempted {
          Ok(value) => if !same(value, fallthrough) { return value }
          Err(thrown) => {
            let e = thrown
            call(global_value("console"), "log", [
              call(wait(() => call(studio, "innerText", [])), "slice", [
                v(-1100.0),
              ]),
            ])
            |> ignore
            wait(() => {
              call(page, "screenshot", [
                obj([("path", combine(root, v("/failure.png")))]),
              ])
            })
            |> ignore
            return @host.reject(e)
          }
        }
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}

///|
fn fits_width(locator : V) -> V {
  promise(() => {
    let panel = wait(() => call(locator, "elementHandle", []))
    let scroll_property = wait(() => {
      call(panel, "getProperty", [v("scrollWidth")])
    })
    let width_property = wait(() => {
      call(panel, "getProperty", [v("clientWidth")])
    })
    let scroll = wait(() => call(scroll_property, "jsonValue", []))
    let width = wait(() => call(width_property, "jsonValue", []))
    wait(() => call(panel, "dispose", [])) |> ignore
    v(number(scroll) <= number(width))
  })
}
