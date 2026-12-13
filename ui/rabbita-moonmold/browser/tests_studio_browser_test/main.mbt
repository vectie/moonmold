///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  opt,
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
  entries,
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
      "blank scene, on-canvas grips, numeric dimensions, reversible edits and touch",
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
              v(".tmp/authoring-"),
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
        let requests : V = sequence([])
        @host.checked(() => {
          call(page, "on", [
            v("pageerror"),
            v(fn(e : V) -> V {
              return call(errors, "push", [prop(e, "message")])
            }),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(page, "on", [
            v("request"),
            v(fn(r : V) -> V {
              if truthy(
                  call(call(r, "url", []), "endsWith", [v("/api/design/native")]),
                ) {
                call(requests, "push", [call(r, "url", [])]) |> ignore
              }
              undef()
            }),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(page, "on", [
            v("dialog"),
            v(fn(d : V) -> V { return call(d, "accept", []) }),
          ])
        })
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
        let field : V = v(fn(name : V) -> V {
          return call(studio, "getByLabel", [name, obj([("exact", v(true))])])
        })
        let idle : V = v(fn() -> V {
          return call(
            call(studio, "locator", [v("[aria-busy=false]")]),
            "waitFor",
            [obj([("timeout", v(125000))])],
          )
        })
        let mut click : V = undef()
        click = v(fn(name : V) -> V {
          promise(() => {
            wait(() => call(invoke(btn, [name]), "click", [])) |> ignore
            wait(() => invoke(idle, [])) |> ignore
            undef()
          })
        })
        let shot : V = v(fn(name : V) -> V {
          promise(() => {
            wait(() => call(page, "waitForTimeout", [v(150)])) |> ignore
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
            undef()
          })
        })
        let canvas : V = @host.checked(() => {
          call(studio, "locator", [v("canvas")])
        })
        let drag : V = v(fn(x : V, y : V, x2 : V, y2 : V) -> V {
          promise(() => {
            wait(() => call(prop(page, "mouse"), "move", [x, y])) |> ignore
            wait(() => call(prop(page, "mouse"), "down", [])) |> ignore
            wait(() => {
              call(prop(page, "mouse"), "move", [
                x2,
                y2,
                obj([("steps", v(10))]),
              ])
            })
            |> ignore
            wait(() => call(prop(page, "mouse"), "up", [])) |> ignore
            undef()
          })
        })
        let grip : V = v(fn(label : V, dx : V, dy : V) -> V {
          promise(() => {
            let p : V = wait(() => call(invoke(btn, [label]), "boundingBox", []))
            let x : V = combine(prop(p, "x"), v(number(prop(p, "width")) / 2.0))
            let y : V = combine(
              prop(p, "y"),
              v(number(prop(p, "height")) / 2.0),
            )
            wait(() => invoke(drag, [x, y, combine(x, dx), combine(y, dy)]))
            |> ignore
            undef()
          })
        })
        let url : V = @host.checked(() => {
          combine(
            v("http://127.0.0.1:"),
            prop(call(server, "address", []), "port"),
          )
        })
        @host.checked(() => call(page, "setDefaultTimeout", [v(8500)]))
        |> ignore
        let attempted = wrap_async(() => {
          wait(() => call(page, "goto", [url])) |> ignore
          wait(() => {
            call(call(page, "locator", [v("#wb-new-box")]), "click", [])
          })
          |> ignore
          wait(() => invoke(idle, [])) |> ignore
          wait(() => invoke(shot, [v("workplane")])) |> ignore
          let r : V = wait(() => call(canvas, "boundingBox", []))
          wait(() => {
            invoke(drag, [
              combine(prop(r, "x"), v(135)),
              combine(prop(r, "y"), v(250)),
              combine(prop(r, "x"), v(460)),
              combine(prop(r, "y"), v(340)),
            ])
          })
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "notEqual",
            [
              wait(() => call(invoke(field, [v("Width")]), "inputValue", [])),
              v("100"),
            ],
          )
          |> ignore
          wait(() => call(invoke(field, [v("Width")]), "fill", [v("100")]))
          |> ignore
          wait(() => call(invoke(field, [v("Depth")]), "fill", [v("60")]))
          |> ignore
          wait(() => call(invoke(field, [v("Height")]), "fill", [v("5")]))
          |> ignore
          for k in entries(sequence([v("X"), v("Y"), v("Z")])) {
            wait(() => call(invoke(field, [k]), "fill", [v("0")])) |> ignore
          }
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(requests, "length"),
              v(0),
            ])
          })
          |> ignore
          wait(() => invoke(click, [v("Finish")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(requests, "length"),
              v(1),
            ])
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("30000 mm"), v("")]),
          ])
          |> ignore
          wait(() => call(invoke(btn, [v("Resize +Z")]), "click", [])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => call(invoke(field, [v("Height")]), "inputValue", [])),
            v("5"),
          ])
          |> ignore
          wait(() => call(invoke(field, [v("Height")]), "fill", [v("6")]))
          |> ignore
          wait(() => call(invoke(field, [v("Height")]), "press", [v("Enter")]))
          |> ignore
          wait(() => invoke(idle, [])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("36000 mm"), v("")]),
          ])
          |> ignore
          wait(() => invoke(click, [v("Undo")])) |> ignore
          wait(() => invoke(click, [v("Undo")])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              call(call(studio, "locator", [v("[data-instance]")]), "count", [])
            }),
            v(0),
          ])
          |> ignore
          wait(() => invoke(click, [v("Redo")])) |> ignore
          wait(() => invoke(click, [v("Redo")])) |> ignore
          let count : V = prop(requests, "length")
          wait(() => invoke(grip, [v("Resize +Z"), v(0), v(-50.0)])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            v(
              number(
                invoke(global_value("Number"), [
                  wait(() => {
                    call(invoke(field, [v("Height")]), "inputValue", [])
                  }),
                ]),
              ) >
              6.0,
            ),
          ])
          |> ignore
          wait(() => invoke(shot, [v("pull")])) |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(requests, "length"),
              count,
            ])
          })
          |> ignore
          wait(() => call(prop(page, "keyboard"), "press", [v("Escape")]))
          |> ignore
          wait(() => invoke(idle, [])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              call(call(studio, "locator", [v("[data-instance]")]), "count", [])
            }),
            v(1),
          ])
          |> ignore
          wait(() => invoke(click, [v("Resize")])) |> ignore
          wait(() => call(invoke(btn, [v("Resize −X")]), "click", []))
          |> ignore
          wait(() => call(invoke(field, [v("Width")]), "fill", [v("110")]))
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => call(invoke(field, [v("X")]), "inputValue", [])),
            v("-10"),
          ])
          |> ignore
          wait(() => invoke(click, [v("Cancel")])) |> ignore
          wait(() => invoke(click, [v("Duplicate")])) |> ignore
          wait(() => call(invoke(field, [v("X")]), "fill", [v("110")]))
          |> ignore
          wait(() => invoke(click, [v("Finish")])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              call(call(studio, "locator", [v("[data-instance]")]), "count", [])
            }),
            v(2),
          ])
          |> ignore
          wait(() => invoke(click, [v("Move")])) |> ignore
          wait(() => invoke(grip, [v("Move X"), v(20), v(5)])) |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "notEqual",
            [
              wait(() => call(invoke(field, [v("X")]), "inputValue", [])),
              v("110"),
            ],
          )
          |> ignore
          wait(() => invoke(click, [v("Cancel")])) |> ignore
          wait(() => invoke(click, [v("Top")])) |> ignore
          wait(() => call(page, "waitForTimeout", [v(150)])) |> ignore
          let area : V = wait(() => call(canvas, "boundingBox", []))
          wait(() => {
            call(prop(page, "mouse"), "click", [
              combine(prop(area, "x"), v(number(prop(area, "width")) * 0.39)),
              combine(prop(area, "y"), v(number(prop(area, "height")) * 0.5)),
            ])
          })
          |> ignore
          wait(() => {
            call(
              call(studio, "locator", [
                v("[data-instance=i1][aria-pressed=true]"),
              ]),
              "waitFor",
              [],
            )
          })
          |> ignore
          wait(() => invoke(click, [v("Measure")])) |> ignore
          wait(() => {
            call(prop(page, "mouse"), "click", [
              combine(prop(area, "x"), v(number(prop(area, "width")) * 0.39)),
              combine(prop(area, "y"), v(number(prop(area, "height")) * 0.5)),
            ])
          })
          |> ignore
          wait(() => {
            call(prop(page, "mouse"), "click", [
              combine(prop(area, "x"), v(number(prop(area, "width")) * 0.61)),
              combine(prop(area, "y"), v(number(prop(area, "height")) * 0.5)),
            ])
          })
          |> ignore
          wait(() => invoke(click, [v("Measure & remember")])) |> ignore
          wait(() => {
            call(invoke(btn, [v("Download observation")]), "waitFor", [])
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("10 mm"), v("")]),
          ])
          |> ignore
          wait(() => invoke(click, [v("Edit")])) |> ignore
          wait(() => invoke(click, [v("Delete")])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("unresolved"), v("")]),
          ])
          |> ignore
          wait(() => invoke(click, [v("Delete object")])) |> ignore
          wait(() => invoke(click, [v("Review")])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("Unresolved after deletion"), v("")]),
          ])
          |> ignore
          wait(() => invoke(click, [v("Undo")])) |> ignore
          wait(() => invoke(click, [v("Model")])) |> ignore
          wait(() => invoke(click, [v("Cylinder")])) |> ignore
          wait(() => call(invoke(field, [v("Diameter")]), "fill", [v("12")]))
          |> ignore
          wait(() => call(invoke(field, [v("Height")]), "fill", [v("30")]))
          |> ignore
          wait(() => call(invoke(field, [v("X")]), "fill", [v("105")]))
          |> ignore
          wait(() => invoke(click, [v("Finish")])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("Unchecked neighbours"), v("")]),
          ])
          |> ignore
          wait(() => {
            call(
              call(studio, "locator", [
                v("summary"),
                obj([("hasText", v("Unchecked neighbours"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => {
            call(
              call(
                call(studio, "getByRole", [
                  v("button"),
                  obj([
                    (
                      "name",
                      make(global_value("RegExp"), [
                        v("Track intended contact"),
                        v(""),
                      ]),
                    ),
                  ]),
                ]),
                "first",
                [],
              ),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => invoke(idle, [])) |> ignore
          wait(() => {
            call(
              call(call(studio, "locator", [v(".d-locate")]), "first", []),
              "waitFor",
              [],
            )
          })
          |> ignore
          wait(() => invoke(click, [v("Apply revision")])) |> ignore
          wait(() => invoke(click, [v("Isometric")])) |> ignore
          wait(() => invoke(shot, [v("objects")])) |> ignore
          let download : V = @host.checked(() => {
            call(page, "waitForEvent", [v("download")])
          })
          wait(() => call(invoke(btn, [v("Save design")]), "click", []))
          |> ignore
          let file : V = combine(root, v("/solid.design.json"))
          ({
            let pending_item = call(wait(() => download), "saveAs", [file])
            wait(() => pending_item)
          })
          |> ignore
          let log : V = call(global_value("JSON"), "parse", [
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
                file,
                v("utf8"),
              ])
            }),
          ])
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(log, "schema"),
              v("moonmold.editable-design.v5"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(log, "construction_release"),
              v(false),
            ])
          })
          |> ignore
          wait(() => call(invoke(btn, [v("Back")]), "click", [])) |> ignore
          wait(() => {
            call(call(page, "locator", [v("#layout-file")]), "setInputFiles", [
              file,
            ])
          })
          |> ignore
          wait(() => invoke(idle, [])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              call(call(studio, "locator", [v("[data-instance]")]), "count", [])
            }),
            v(3),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("Changes from original"), v("")]),
          ])
          |> ignore
          wait(() => invoke(click, [v("Model")])) |> ignore
          wait(() => call(invoke(btn, [v("Resize +Z")]), "waitFor", []))
          |> ignore
          let mobile : V = wait(() => {
            call(browser, "newPage", [
              obj([
                ("hasTouch", v(true)),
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
          wait(() => call(mobile, "goto", [url])) |> ignore
          wait(() => {
            call(call(mobile, "locator", [v("#wb-new-cylinder")]), "tap", [])
          })
          |> ignore
          let dialog : V = @host.checked(() => {
            call(mobile, "locator", [v("dialog.design")])
          })
          let rect : V = wait(() => {
            call(call(dialog, "locator", [v("canvas")]), "boundingBox", [])
          })
          let session : V = wait(() => {
            call(call(mobile, "context", []), "newCDPSession", [mobile])
          })
          let touch : V = v(fn(type_value : V, points : V) -> V {
            return call(session, "send", [
              v("Input.dispatchTouchEvent"),
              obj([
                ("type", type_value),
                (
                  "touchPoints",
                  call(points, "map", [
                    v(fn(arg_0 : V, id : V) -> V {
                      let group_7046 : V = arg_0
                      let x : V = opt(group_7046, "0")
                      let y : V = opt(group_7046, "1")
                      return obj([
                        ("x", combine(x, prop(rect, "x"))),
                        ("y", combine(y, prop(rect, "y"))),
                        ("id", id),
                      ])
                    }),
                  ]),
                ),
              ]),
            ])
          })
          wait(() => {
            invoke(touch, [
              v("touchStart"),
              sequence([sequence([v(100), v(100)]), sequence([v(200), v(100)])]),
            ])
          })
          |> ignore
          wait(() => {
            invoke(touch, [
              v("touchMove"),
              sequence([sequence([v(80), v(100)]), sequence([v(220), v(100)])]),
            ])
          })
          |> ignore
          wait(() => invoke(touch, [v("touchEnd"), sequence([])])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              call(
                call(dialog, "getByLabel", [
                  v("直径"),
                  obj([("exact", v(true))]),
                ]),
                "inputValue",
                [],
              )
            }),
            v("40"),
          ])
          |> ignore
          wait(() => {
            call(prop(mobile, "touchscreen"), "tap", [
              combine(prop(rect, "x"), v(100)),
              combine(prop(rect, "y"), v(110)),
            ])
          })
          |> ignore
          wait(() => {
            call(prop(mobile, "touchscreen"), "tap", [
              combine(prop(rect, "x"), v(160)),
              combine(prop(rect, "y"), v(142)),
            ])
          })
          |> ignore
          wait(() => {
            call(
              call(dialog, "getByLabel", [
                v("直径"),
                obj([("exact", v(true))]),
              ]),
              "fill",
              [v("25")],
            )
          })
          |> ignore
          wait(() => {
            call(mobile, "screenshot", [
              obj([("path", combine(root, v("/touch.png")))]),
            ])
          })
          |> ignore
          wait(() => {
            call(
              call(dialog, "getByRole", [
                v("button"),
                obj([("name", v("完成")), ("exact", v(true))]),
              ]),
              "tap",
              [],
            )
          })
          |> ignore
          wait(() => {
            call(
              call(dialog, "locator", [v("[data-instance=i1]")]),
              "waitFor",
              [],
            )
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            wait(() => fits_width(dialog)),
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
            let err = thrown
            call(global_value("console"), "log", [
              errors,
              call(wait(() => call(studio, "innerText", [])), "slice", [
                v(-650.0),
              ]),
            ])
            |> ignore
            wait(() => invoke(shot, [v("error")])) |> ignore
            return @host.reject(err)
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
