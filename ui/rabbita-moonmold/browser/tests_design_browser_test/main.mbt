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
  lookup,
  truthy,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  default_value,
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
      "local assembly workbench across edit, inspection, recovery and small screens",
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
              v(".tmp/design-browser-"),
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
        let mut keep_edits : V = v(false)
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
        let idle : V = v(fn(arg_0 : V) -> V {
          let timeout : V = default_value(arg_0, () => v(30000))
          return call(
            call(studio, "locator", [v(".wb-app[aria-busy=\"false\"]")]),
            "waitFor",
            [obj([("timeout", timeout)])],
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
            let panel = wait(() => call(studio, "elementHandle", []))
            let scroll_property = wait(() => {
              call(panel, "getProperty", [v("scrollWidth")])
            })
            let width_property = wait(() => {
              call(panel, "getProperty", [v("clientWidth")])
            })
            let scroll = wait(() => call(scroll_property, "jsonValue", []))
            let width = wait(() => call(width_property, "jsonValue", []))
            wait(() => call(panel, "dispose", [])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [v(number(scroll) <= number(width)), v(true)],
              )
            })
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
            call(call(page, "locator", [v("#wb-building")]), "click", [])
          })
          |> ignore
          wait(() => invoke(idle, [v(125000)])) |> ignore
          wait(() => {
            call(
              call(studio, "getByLabel", [v("X"), obj([("exact", v(true))])]),
              "fill",
              [v("8")],
            )
          })
          |> ignore
          wait(() => call(invoke(btn, [v("Preview change")]), "click", []))
          |> ignore
          wait(() => invoke(idle, [v(125000)])) |> ignore
          wait(() => call(invoke(btn, [v("Apply revision")]), "click", []))
          |> ignore
          wait(() => {
            call(
              call(studio, "getByLabel", [v("Review file")]),
              "selectOption",
              [v("input-plan.json")],
            )
          })
          |> ignore
          let plan_download : V = @host.checked(() => {
            call(page, "waitForEvent", [v("download")])
          })
          wait(() => call(invoke(btn, [v("Download file")]), "click", []))
          |> ignore
          let plan : V = wait(() => plan_download)
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              call(plan, "suggestedFilename", []),
              v("input-plan.json"),
            ])
          })
          |> ignore
          let source : V = call(global_value("JSON"), "parse", [
            {
              let pending_item = invoke(
                prop(prop(api_bindings, "dependency_3"), "readFile"),
                [wait(() => call(plan, "path", [])), v("utf8")],
              )
              wait(() => pending_item)
            },
          ])
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(lookup(prop(source, "components"), v(0)), "position"),
                "xMm",
              ),
              v(8),
            ])
          })
          |> ignore
          wait(() => invoke(capture, [v("building")])) |> ignore
          wait(() => invoke(back, [])) |> ignore
          wait(() => {
            call(call(page, "locator", [v("#wb-example")]), "click", [])
          })
          |> ignore
          wait(() => invoke(idle, [])) |> ignore
          wait(() => invoke(capture, [v("example")])) |> ignore
          wait(() => {
            call(call(studio, "locator", [v("[data-instance=i4]")]), "click", [])
          })
          |> ignore
          wait(() => {
            call(call(studio, "getByLabel", [v("Show envelopes")]), "uncheck", [])
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              call(call(studio, "locator", [v("[data-instance]")]), "count", [])
            }),
            v(3),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              call(
                call(studio, "locator", [v("[data-instance=i1]")]),
                "getAttribute",
                [v("aria-pressed")],
              )
            }),
            v("true"),
          ])
          |> ignore
          wait(() => {
            call(call(studio, "getByLabel", [v("Show envelopes")]), "check", [])
          })
          |> ignore
          wait(() => {
            call(call(studio, "locator", [v("[data-instance=i2]")]), "click", [])
          })
          |> ignore
          wait(() => {
            call(
              call(studio, "getByLabel", [v("X"), obj([("exact", v(true))])]),
              "fill",
              [v("10")],
            )
          })
          |> ignore
          @host.checked(() => {
            keep_edits = v(true)
            keep_edits
          })
          |> ignore
          wait(() => call(invoke(btn, [v("Changes")]), "click", [])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              call(
                call(studio, "getByLabel", [v("X"), obj([("exact", v(true))])]),
                "inputValue",
                [],
              )
            }),
            v("10"),
          ])
          |> ignore
          @host.checked(() => {
            keep_edits = v(false)
            keep_edits
          })
          |> ignore
          wait(() => {
            call(call(studio, "getByLabel", [v("New value")]), "fill", [v("9")])
          })
          |> ignore
          wait(() => {
            call(
              call(studio, "getByRole", [
                v("combobox"),
                obj([("name", v("Parameter"))]),
              ]),
              "selectOption",
              [v("2")],
            )
          })
          |> ignore
          wait(() => {
            call(call(studio, "getByLabel", [v("New value")]), "fill", [v("26")])
          })
          |> ignore
          wait(() => {
            call(
              call(call(studio, "locator", [v("summary")]), "filter", [
                obj([("hasText", v("Review a proposed edit"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          let proposal : V = @host.checked(() => {
            call(page, "waitForEvent", [v("download")])
          })
          wait(() => {
            call(invoke(btn, [v("Download proposed changes")]), "click", [])
          })
          |> ignore
          let proposed : V = combine(root, v("/proposal.json"))
          ({
            let pending_item = call(wait(() => proposal), "saveAs", [proposed])
            wait(() => pending_item)
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(
                call(global_value("JSON"), "parse", [
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_3"), "readFile"),
                      [proposed],
                    )
                  }),
                ]),
                "actions",
              ),
              "length",
            ),
            v(3),
          ])
          |> ignore
          wait(() => call(invoke(btn, [v("Preview change")]), "click", []))
          |> ignore
          wait(() => call(invoke(btn, [v("Cancel")]), "click", [])) |> ignore
          wait(() => {
            call(
              call(call(studio, "locator", [v("summary")]), "filter", [
                obj([("hasText", v("Review a proposed edit"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => {
            call(
              call(studio, "getByLabel", [v("Proposal JSON")]),
              "setInputFiles",
              [proposed],
            )
          })
          |> ignore
          wait(() => call(invoke(btn, [v("Apply revision")]), "waitFor", []))
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("24 → 26"), v("")]),
          ])
          |> ignore
          wait(() => call(invoke(btn, [v("Cancel")]), "click", [])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              call(
                call(studio, "getByLabel", [v("X"), obj([("exact", v(true))])]),
                "inputValue",
                [],
              )
            }),
            v("6"),
          ])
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
          wait(() => call(invoke(btn, [v("Measure & remember")]), "click", []))
          |> ignore
          wait(() => {
            call(invoke(btn, [v("Download observation")]), "waitFor", [])
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("72 mm"), v("")]),
          ])
          |> ignore
          wait(() => invoke(capture, [v("inspection")])) |> ignore
          for key in entries(sequence([v("i2"), v("i3")])) {
            wait(() => {
              call(
                call(studio, "locator", [
                  combine(combine(v("[data-instance="), key), v("]")),
                ]),
                "click",
                [],
              )
            })
            |> ignore
            wait(() => {
              call(
                call(studio, "getByLabel", [v("Second instance")]),
                "selectOption",
                [v("i4")],
              )
            })
            |> ignore
            wait(() => call(invoke(btn, [v("Measure & remember")]), "click", []))
            |> ignore
            wait(() => invoke(idle, [])) |> ignore
          }
          wait(() => {
            call(call(studio, "locator", [v("[data-instance=i2]")]), "click", [])
          })
          |> ignore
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
              [v("clearance")],
            )
          })
          |> ignore
          wait(() => {
            call(call(studio, "getByLabel", [v("Minimum · mm")]), "fill", [
              v("70"),
            ])
          })
          |> ignore
          wait(() => call(invoke(btn, [v("Measure & remember")]), "click", []))
          |> ignore
          wait(() => {
            call(invoke(btn, [v("Compare moves to target")]), "click", [])
          })
          |> ignore
          wait(() => {
            call(invoke(btn, [v("Preview · Split equally")]), "waitFor", [])
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              call(
                call(studio, "locator", [
                  v(".d-comparison strong"),
                  obj([
                    (
                      "hasText",
                      make(global_value("RegExp"), [v("^5 mm$"), v("")]),
                    ),
                  ]),
                ]),
                "count",
                [],
              )
            }),
            v(2),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("Current design"), v("")]),
          ])
          |> ignore
          wait(() => invoke(capture, [v("compare")])) |> ignore
          wait(() => {
            call(
              call(call(studio, "locator", [v("summary")]), "filter", [
                obj([("hasText", v("Test independent offsets"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => {
            call(call(studio, "getByLabel", [v("Offset per part")]), "fill", [
              v("0.25"),
            ])
          })
          |> ignore
          wait(() => call(invoke(btn, [v("Run trials")]), "click", []))
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("71.5 mm"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("69.5 mm · outside"), v("")]),
          ])
          |> ignore
          wait(() => invoke(capture, [v("trials")])) |> ignore
          wait(() => call(invoke(btn, [v("Keep current design")]), "click", []))
          |> ignore
          wait(() => {
            call(invoke(btn, [v("Compare moves to target")]), "click", [])
          })
          |> ignore
          wait(() => {
            call(invoke(btn, [v("Preview · Split equally")]), "waitFor", [])
          })
          |> ignore
          let group_file : V = combine(root, v("/alternatives.json"))
          let group_download : V = @host.checked(() => {
            call(page, "waitForEvent", [v("download")])
          })
          wait(() => {
            call(invoke(btn, [v("Download alternatives")]), "click", [])
          })
          |> ignore
          ({
            let pending_item = call(wait(() => group_download), "saveAs", [
              group_file,
            ])
            wait(() => pending_item)
          })
          |> ignore
          wait(() => call(invoke(btn, [v("Cancel")]), "click", [])) |> ignore
          wait(() => call(invoke(btn, [v("Edit")]), "click", [])) |> ignore
          wait(() => {
            call(
              call(call(studio, "locator", [v("summary")]), "filter", [
                obj([("hasText", v("Review a proposed edit"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => {
            call(
              call(studio, "getByLabel", [v("Proposal JSON")]),
              "setInputFiles",
              [group_file],
            )
          })
          |> ignore
          wait(() => {
            call(call(studio, "getByLabel", [v("Reason for choice")]), "fill", [
              v("Preserve symmetry"),
            ])
          })
          |> ignore
          wait(() => {
            call(invoke(btn, [v("Preview · Split equally")]), "click", [])
          })
          |> ignore
          wait(() => call(invoke(btn, [v("Apply revision")]), "waitFor", []))
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("86 → 85"), v("")]),
          ])
          |> ignore
          wait(() => call(invoke(btn, [v("Apply revision")]), "click", []))
          |> ignore
          wait(() => call(invoke(btn, [v("Changes")]), "click", [])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("Preserve symmetry"), v("")]),
          ])
          |> ignore
          wait(() => {
            call(
              call(call(studio, "locator", [v("summary")]), "filter", [
                obj([("hasText", v("Preserve symmetry"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => {
            call(invoke(btn, [v("Download compared proposals")]), "waitFor", [])
          })
          |> ignore
          wait(() => invoke(capture, [v("choice")])) |> ignore
          wait(() => call(invoke(btn, [v("Undo")]), "click", [])) |> ignore
          wait(() => invoke(idle, [])) |> ignore
          wait(() => call(invoke(btn, [v("Edit")]), "click", [])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              call(
                call(studio, "getByLabel", [v("X"), obj([("exact", v(true))])]),
                "inputValue",
                [],
              )
            }),
            v("6"),
          ])
          |> ignore
          wait(() => {
            call(
              call(studio, "getByLabel", [v("X"), obj([("exact", v(true))])]),
              "fill",
              [v("10")],
            )
          })
          |> ignore
          wait(() => call(invoke(btn, [v("Preview change")]), "click", []))
          |> ignore
          wait(() => call(invoke(btn, [v("Apply revision")]), "waitFor", []))
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("72 → 68 mm"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("short by 2 mm"), v("")]),
          ])
          |> ignore
          wait(() => invoke(capture, [v("consequence")])) |> ignore
          wait(() => call(invoke(btn, [v("Apply revision")]), "click", []))
          |> ignore
          wait(() => call(invoke(btn, [v("Inspect")]), "click", [])) |> ignore
          wait(() => call(invoke(btn, [v("Measure & remember")]), "click", []))
          |> ignore
          wait(() => invoke(idle, [])) |> ignore
          wait(() => call(invoke(btn, [v("Changes")]), "click", [])) |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "doesNotMatch",
            [
              wait(() => call(studio, "innerText", [])),
              make(global_value("RegExp"), [
                v("Measurement needed|Measure again"),
                v(""),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("68 mm"), v("")]),
          ])
          |> ignore
          let reviewed : V = combine(root, v("/reviewed.json"))
          let verified_download : V = @host.checked(() => {
            call(page, "waitForEvent", [v("download")])
          })
          wait(() => call(invoke(btn, [v("Save design")]), "click", []))
          |> ignore
          ({
            let pending_item = call(wait(() => verified_download), "saveAs", [
              reviewed,
            ])
            wait(() => pending_item)
          })
          |> ignore
          wait(() => invoke(back, [])) |> ignore
          wait(() => call(page, "reload", [])) |> ignore
          wait(() => invoke(open_value, [reviewed])) |> ignore
          wait(() => {
            call(call(studio, "locator", [v("[data-instance=i2]")]), "click", [])
          })
          |> ignore
          wait(() => call(invoke(btn, [v("Inspect")]), "click", [])) |> ignore
          wait(() => {
            call(invoke(btn, [v("Download observation")]), "waitFor", [])
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("68 mm"), v("")]),
          ])
          |> ignore
          wait(() => invoke(capture, [v("recovered")])) |> ignore
          wait(() => {
            call(
              call(studio, "getByLabel", [
                v("Purpose"),
                obj([("exact", v(true))]),
              ]),
              "selectOption",
              [v("observe")],
            )
          })
          |> ignore
          wait(() => call(invoke(btn, [v("Measure & remember")]), "click", []))
          |> ignore
          wait(() => invoke(idle, [])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              call(
                call(studio, "getByLabel", [
                  v("Purpose"),
                  obj([("exact", v(true))]),
                ]),
                "inputValue",
                [],
              )
            }),
            v("clearance"),
          ])
          |> ignore
          wait(() => call(invoke(btn, [v("Changes")]), "click", [])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("short by 2 mm"), v("")]),
          ])
          |> ignore
          wait(() => call(invoke(btn, [v("Inspect")]), "click", [])) |> ignore
          wait(() => {
            call(
              call(studio, "getByLabel", [
                v("Purpose"),
                obj([("exact", v(true))]),
              ]),
              "selectOption",
              [v("axisGap")],
            )
          })
          |> ignore
          wait(() => {
            call(call(studio, "getByLabel", [v("Goal name")]), "fill", [
              v("Leg span"),
            ])
          })
          |> ignore
          wait(() => {
            call(call(studio, "getByLabel", [v("Gap axis")]), "selectOption", [
              v("x"),
            ])
          })
          |> ignore
          wait(() => {
            call(
              call(studio, "getByLabel", [v("Required footprint")]),
              "fill",
              [v("6, 1, 53, 23")],
            )
          })
          |> ignore
          wait(() => call(invoke(btn, [v("Measure & remember")]), "click", []))
          |> ignore
          wait(() => invoke(idle, [])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("X gap · 68 mm"), v("")]),
          ])
          |> ignore
          wait(() => call(invoke(btn, [v("Edit")]), "click", [])) |> ignore
          wait(() => {
            call(
              call(call(studio, "locator", [v("summary")]), "filter", [
                obj([("hasText", v("Make a local variant"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => {
            call(
              call(studio, "getByLabel", [v("New part identifier")]),
              "fill",
              [v("left-leg")],
            )
          })
          |> ignore
          wait(() => {
            call(
              call(call(studio, "locator", [v("summary")]), "filter", [
                obj([("hasText", v("Name this dimension"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => {
            call(call(studio, "getByLabel", [v("Dimension name")]), "fill", [
              v("Left leg width"),
            ])
          })
          |> ignore
          wait(() => {
            call(call(studio, "getByLabel", [v("New value")]), "fill", [v("9")])
          })
          |> ignore
          wait(() => call(invoke(btn, [v("Preview change")]), "click", []))
          |> ignore
          wait(() => call(invoke(btn, [v("Apply revision")]), "click", []))
          |> ignore
          wait(() => {
            call(invoke(btn, [v("Left leg width · mm")]), "waitFor", [])
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("left-leg"), v("")]),
          ])
          |> ignore
          wait(() => invoke(capture, [v("variant")])) |> ignore
          wait(() => invoke(back, [])) |> ignore
          wait(() => {
            invoke(open_value, [v("fixtures/reference-extrusion.profile.json")])
          })
          |> ignore
          wait(() => {
            call(call(studio, "getByLabel", [v("New value")]), "fill", [v("12")])
          })
          |> ignore
          wait(() => {
            call(
              call(studio, "getByLabel", [v("Z"), obj([("exact", v(true))])]),
              "fill",
              [v("5")],
            )
          })
          |> ignore
          wait(() => call(invoke(btn, [v("Preview change")]), "click", []))
          |> ignore
          wait(() => call(invoke(btn, [v("Apply revision")]), "click", []))
          |> ignore
          wait(() => call(invoke(btn, [v("Undo")]), "click", [])) |> ignore
          wait(() => invoke(idle, [])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              call(call(studio, "getByLabel", [v("New value")]), "inputValue", [])
            }),
            v("8"),
          ])
          |> ignore
          wait(() => call(invoke(btn, [v("Redo")]), "click", [])) |> ignore
          wait(() => invoke(idle, [])) |> ignore
          let download : V = @host.checked(() => {
            call(page, "waitForEvent", [v("download")])
          })
          wait(() => call(invoke(btn, [v("Save design")]), "click", []))
          |> ignore
          let file : V = combine(root, v("/saved.design.json"))
          ({
            let pending_item = call(wait(() => download), "saveAs", [file])
            wait(() => pending_item)
          })
          |> ignore
          let data : V = call(global_value("JSON"), "parse", [
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
                file,
              ])
            }),
          ])
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(lookup(prop(data, "changes"), v(0)), "actions"),
                "length",
              ),
              v(2),
            ])
          })
          |> ignore
          wait(() => invoke(back, [])) |> ignore
          wait(() => call(page, "reload", [])) |> ignore
          wait(() => invoke(open_value, [file])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              call(call(studio, "getByLabel", [v("New value")]), "inputValue", [])
            }),
            v("12"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              call(
                call(studio, "getByLabel", [v("Z"), obj([("exact", v(true))])]),
                "inputValue",
                [],
              )
            }),
            v("5"),
          ])
          |> ignore
          wait(() => call(invoke(btn, [v("Changes")]), "click", [])) |> ignore
          wait(() => call(invoke(btn, [v("Original")]), "click", [])) |> ignore
          wait(() => invoke(idle, [])) |> ignore
          wait(() => call(invoke(btn, [v("Edit")]), "click", [])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            wait(() => {
              call(call(studio, "getByLabel", [v("New value")]), "inputValue", [])
            }),
            v("8"),
          ])
          |> ignore
          wait(() => invoke(back, [])) |> ignore
          wait(() => {
            call(call(page, "locator", [v("#layout-file")]), "setInputFiles", [
              obj([
                ("name", v("snapshot.json")),
                ("mimeType", v("application/json")),
                (
                  "buffer",
                  call(global_value("Buffer"), "from", [
                    call(global_value("JSON"), "stringify", [
                      obj([
                        ("schema", v("vectie.moonmold.assembly.v1")),
                        ("instances", sequence([obj([("part", v("stand"))])])),
                      ]),
                    ]),
                  ]),
                ),
              ]),
            ])
          })
          |> ignore
          wait(() => {
            call(
              call(call(page, "locator", [v("#wb-error")]), "filter", [
                obj([("hasText", v("unresolved definitions"))]),
              ]),
              "waitFor",
              [],
            )
          })
          |> ignore
          wait(() => {
            call(call(page, "locator", [v("#layout-file")]), "setInputFiles", [
              v("fixtures/reference-separation.layout.json"),
            ])
          })
          |> ignore
          wait(() => call(call(page, "locator", [v("#wb-export")]), "click", []))
          |> ignore
          wait(() => {
            call(
              call(page, "getByRole", [
                v("button"),
                obj([("name", v("Continue in design"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => invoke(idle, [])) |> ignore
          wait(() => call(invoke(btn, [v("Inspect")]), "click", [])) |> ignore
          wait(() => call(invoke(btn, [v("Measure & remember")]), "click", []))
          |> ignore
          wait(() => {
            call(invoke(btn, [v("Download observation")]), "waitFor", [])
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("5 mm"), v("")]),
          ])
          |> ignore
          wait(() => invoke(back, [])) |> ignore
          wait(() => {
            call(page, "setViewportSize", [
              obj([("width", v(390)), ("height", v(844))]),
            ])
          })
          |> ignore
          wait(() => invoke(open_value, [v("ui/workbench/design/example.json")]))
          |> ignore
          wait(() => invoke(capture, [v("mobile")])) |> ignore
          wait(() => {
            call(
              call(studio, "getByLabel", [v("Z"), obj([("exact", v(true))])]),
              "fill",
              [v("29")],
            )
          })
          |> ignore
          wait(() => call(invoke(btn, [v("Preview change")]), "click", []))
          |> ignore
          wait(() => {
            call(
              call(call(studio, "locator", [v("summary")]), "filter", [
                obj([("hasText", v("Unchecked neighbours"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => invoke(capture, [v("coverage")])) |> ignore
          wait(() => {
            call(
              invoke(btn, [v("Track intended contact · i1 ↔ i2")]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => invoke(idle, [])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(studio, "innerText", [])),
            make(global_value("RegExp"), [v("0 → 5 mm"), v("")]),
          ])
          |> ignore
          wait(() => {
            call(
              call(call(studio, "locator", [v("summary")]), "filter", [
                obj([("hasText", v("Unchecked neighbours"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => {
            call(
              invoke(btn, [v("Track intended contact · i1 ↔ i3")]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => invoke(idle, [])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            opt(
              call(wait(() => call(studio, "innerText", [])), "match", [
                make(global_value("RegExp"), [v("0 → 5 mm"), v("g")]),
              ]),
              "length",
            ),
            v(2),
          ])
          |> ignore
          wait(() => invoke(capture, [v("contacts")])) |> ignore
          wait(() => call(invoke(btn, [v("Cancel")]), "click", [])) |> ignore
          wait(() => {
            call(call(studio, "locator", [v("[data-instance=i3]")]), "click", [])
          })
          |> ignore
          wait(() => {
            call(
              call(studio, "getByLabel", [v("Z"), obj([("exact", v(true))])]),
              "fill",
              [v("1")],
            )
          })
          |> ignore
          wait(() => call(invoke(btn, [v("Preview change")]), "click", []))
          |> ignore
          wait(() => call(invoke(btn, [v("Apply revision")]), "click", []))
          |> ignore
          wait(() => invoke(back, [])) |> ignore
          if truthy(
              v(
                same(
                  prop(
                    prop(global_value("process"), "env"),
                    "MOONMOLD_ASSEMBLY_TRIAL",
                  ),
                  v("1"),
                ),
              ),
            ) {
            wait(() => {
              call(page, "setViewportSize", [
                obj([("width", v(1440)), ("height", v(900))]),
              ])
            })
            |> ignore
            wait(() => {
              call(
                call(page, "locator", [v("#layout-file")]),
                "setInputFiles",
                [v(".tmp/console.json")],
              )
            })
            |> ignore
            wait(() => {
              call(call(page, "locator", [v("#wb-export")]), "click", [])
            })
            |> ignore
            wait(() => {
              call(
                call(page, "getByRole", [
                  v("button"),
                  obj([("name", v("Continue in design"))]),
                ]),
                "click",
                [],
              )
            })
            |> ignore
            wait(() => invoke(idle, [])) |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              wait(() => {
                call(call(studio, "locator", [v("[data-instance]")]), "count", [])
              }),
              v(16),
            ])
            |> ignore
            wait(() => call(invoke(btn, [v("Inspect")]), "click", [])) |> ignore
            wait(() => call(invoke(btn, [v("Measure & remember")]), "click", []))
            |> ignore
            wait(() => {
              call(invoke(btn, [v("Download observation")]), "waitFor", [])
            })
            |> ignore
            wait(() => invoke(capture, [v("console")])) |> ignore
            wait(() => invoke(back, [])) |> ignore
            wait(() => invoke(open_value, [v(".tmp/aqua.json")])) |> ignore
            wait(() => invoke(capture, [v("aqua")])) |> ignore
            wait(() => {
              call(
                call(studio, "locator", [v("[data-instance=i2]")]),
                "click",
                [],
              )
            })
            |> ignore
            let recipe : V = @host.checked(() => {
              call(page, "waitForEvent", [v("download")])
            })
            wait(() => call(invoke(btn, [v("Part recipe")]), "click", []))
            |> ignore
            let part_file : V = combine(root, v("/aqua-part.json"))
            ({
              let pending_item = call(wait(() => recipe), "saveAs", [part_file])
              wait(() => pending_item)
            })
            |> ignore
            wait(() => {
              call(
                call(studio, "getByLabel", [v("Z"), obj([("exact", v(true))])]),
                "fill",
                [v("15.6")],
              )
            })
            |> ignore
            wait(() => call(invoke(btn, [v("Preview change")]), "click", []))
            |> ignore
            wait(() => call(invoke(btn, [v("Apply revision")]), "click", []))
            |> ignore
            wait(() => call(invoke(btn, [v("Changes")]), "click", [])) |> ignore
            wait(() => invoke(capture, [v("changes")])) |> ignore
            wait(() => invoke(back, [])) |> ignore
            wait(() => invoke(open_value, [part_file])) |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              wait(() => {
                call(call(studio, "locator", [v("[data-instance]")]), "count", [])
              }),
              v(1),
            ])
            |> ignore
            wait(() => invoke(back, [])) |> ignore
            wait(() => invoke(open_value, [v(".tmp/t1.request.json")]))
            |> ignore
            wait(() => invoke(capture, [v("large")])) |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              wait(() => {
                call(call(studio, "locator", [v("[data-instance]")]), "count", [])
              }),
              v(171),
            ])
            |> ignore
            let started : V = @host.checked(() => {
              call(global_value("performance"), "now", [])
            })
            wait(() => {
              call(invoke(btn, [v("Load detailed geometry")]), "click", [])
            })
            |> ignore
            wait(() => {
              call(
                call(studio, "locator", [v(".wb-app[aria-busy=\"false\"]")]),
                "waitFor",
                [obj([("timeout", v(95000))])],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              wait(() => {
                call(invoke(btn, [v("Load detailed geometry")]), "count", [])
              }),
              v(0),
            ])
            |> ignore
            @host.checked(() => {
              call(global_value("console"), "log", [
                v("T1 detailed geometry in Chrome (ms)"),
                call(global_value("Math"), "round", [
                  v(
                    number(call(global_value("performance"), "now", [])) -
                    number(started),
                  ),
                ]),
              ])
            })
            |> ignore
            wait(() => call(invoke(btn, [v("Isolate")]), "click", [])) |> ignore
            wait(() => invoke(capture, [v("detail")])) |> ignore
            wait(() => {
              call(
                call(studio, "locator", [v("[data-instance=i58]")]),
                "click",
                [],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
              wait(() => call(studio, "innerText", [])),
              make(global_value("RegExp"), [v("i58, i70, i123, i135"), v("")]),
            ])
            |> ignore
            wait(() => {
              call(
                call(studio, "getByLabel", [v("Find a parameter")]),
                "fill",
                [v("Join 1 · Cylinder · Height")],
              )
            })
            |> ignore
            wait(() => {
              call(
                call(call(studio, "locator", [v("summary")]), "filter", [
                  obj([("hasText", v("Name this dimension"))]),
                ]),
                "click",
                [],
              )
            })
            |> ignore
            wait(() => {
              call(call(studio, "getByLabel", [v("Dimension name")]), "fill", [
                v("Cylinder height"),
              ])
            })
            |> ignore
            wait(() => call(invoke(btn, [v("Preview change")]), "click", []))
            |> ignore
            wait(() => call(invoke(btn, [v("Apply revision")]), "click", []))
            |> ignore
            wait(() => {
              call(invoke(btn, [v("Cylinder height · mm")]), "waitFor", [])
            })
            |> ignore
            wait(() => invoke(capture, [v("shared")])) |> ignore
          }
          let chinese : V = wait(() => {
            call(browser, "newPage", [
              obj([
                ("locale", v("zh-CN")),
                ("viewport", obj([("width", v(390)), ("height", v(844))])),
              ]),
            ])
          })
          wait(() => call(chinese, "goto", [call(page, "url", [])])) |> ignore
          wait(() => {
            call(
              call(chinese, "getByRole", [
                v("button"),
                obj([("name", v("试用装配示例"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          let zh : V = @host.checked(() => {
            call(chinese, "locator", [v("dialog.design")])
          })
          wait(() => {
            call(
              call(zh, "getByRole", [
                v("button"),
                obj([("name", v("预览修改"))]),
              ]),
              "waitFor",
              [],
            )
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(zh, "innerText", [])),
            make(global_value("RegExp"), [v("宽度"), v("")]),
          ])
          |> ignore
          wait(() => {
            call(chinese, "screenshot", [
              obj([("path", combine(root, v("/zh-mobile.png")))]),
            ])
          })
          |> ignore
          wait(() => {
            call(call(zh, "locator", [v("[data-instance=i2]")]), "click", [])
          })
          |> ignore
          let click_zh : V = v(fn(name : V) -> V {
            return call(
              call(zh, "getByRole", [
                v("button"),
                obj([("name", name), ("exact", v(true))]),
              ]),
              "click",
              [],
            )
          })
          wait(() => invoke(click_zh, [v("检查")])) |> ignore
          wait(() => {
            call(
              call(zh, "getByLabel", [v("第二个实例")]),
              "selectOption",
              [v("i3")],
            )
          })
          |> ignore
          wait(() => {
            call(
              call(zh, "getByLabel", [v("目标"), obj([("exact", v(true))])]),
              "selectOption",
              [v("clearance")],
            )
          })
          |> ignore
          wait(() => {
            call(call(zh, "getByLabel", [v("最小值 · mm")]), "fill", [
              v("70"),
            ])
          })
          |> ignore
          wait(() => invoke(click_zh, [v("测量并记录")])) |> ignore
          wait(() => invoke(click_zh, [v("比较达到目标的位移")]))
          |> ignore
          wait(() => invoke(click_zh, [v("预览 · 两侧平分")])) |> ignore
          wait(() => {
            call(
              call(zh, "getByRole", [
                v("button"),
                obj([("name", v("应用修订"))]),
              ]),
              "waitFor",
              [],
            )
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(zh, "innerText", [])),
            make(global_value("RegExp"), [v("72 → 70 mm"), v("")]),
          ])
          |> ignore
          wait(() => {
            call(chinese, "screenshot", [
              obj([("path", combine(root, v("/zh-compare.png")))]),
            ])
          })
          |> ignore
          wait(() => invoke(click_zh, [v("应用修订")])) |> ignore
          wait(() => invoke(click_zh, [v("变更")])) |> ignore
          wait(() => {
            call(
              call(call(zh, "locator", [v("summary")]), "filter", [
                obj([("hasText", v("在新章节继续"))]),
              ]),
              "click",
              [],
            )
          })
          |> ignore
          wait(() => invoke(click_zh, [v("开启新章节")])) |> ignore
          wait(() => {
            call(
              call(zh, "getByRole", [
                v("button"),
                obj([("name", v("章节起点"))]),
              ]),
              "waitFor",
              [],
            )
          })
          |> ignore
          wait(() => {
            call(chinese, "screenshot", [
              obj([("path", combine(root, v("/zh-chapter.png")))]),
            ])
          })
          |> ignore
          let chapter_file : V = combine(root, v("/chapter.design.json"))
          let chapter_download : V = @host.checked(() => {
            call(chinese, "waitForEvent", [v("download")])
          })
          wait(() => invoke(click_zh, [v("保存设计")])) |> ignore
          ({
            let pending_item = call(wait(() => chapter_download), "saveAs", [
              chapter_file,
            ])
            wait(() => pending_item)
          })
          |> ignore
          wait(() => call(chinese, "reload", [])) |> ignore
          wait(() => {
            call(
              call(chinese, "locator", [v("#layout-file")]),
              "setInputFiles",
              [chapter_file],
            )
          })
          |> ignore
          wait(() => {
            call(call(zh, "locator", [v("[data-instance=i2]")]), "click", [])
          })
          |> ignore
          wait(() => invoke(click_zh, [v("检查")])) |> ignore
          @host.checked(() => {
            call(chinese, "on", [
              v("dialog"),
              v(fn(d : V) -> V { return call(d, "accept", []) }),
            ])
          })
          |> ignore
          wait(() => {
            call(
              call(zh, "getByLabel", [v("目标"), obj([("exact", v(true))])]),
              "selectOption",
              [v("range")],
            )
          })
          |> ignore
          wait(() => {
            call(call(zh, "getByLabel", [v("最小值 · mm")]), "fill", [
              v("69"),
            ])
          })
          |> ignore
          wait(() => {
            call(call(zh, "getByLabel", [v("最大值 · mm")]), "fill", [
              v("72"),
            ])
          })
          |> ignore
          wait(() => {
            call(call(zh, "getByLabel", [v("偏好值")]), "fill", [v("71")])
          })
          |> ignore
          wait(() => invoke(click_zh, [v("测量并记录")])) |> ignore
          wait(() => {
            call(
              call(zh, "locator", [v(".wb-app[aria-busy=\"false\"]")]),
              "waitFor",
              [],
            )
          })
          |> ignore
          wait(() => invoke(click_zh, [v("变更")])) |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(zh, "innerText", [])),
            make(global_value("RegExp"), [v("偏离偏好值 · -1 mm"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            wait(() => call(zh, "innerText", [])),
            make(global_value("RegExp"), [v("两侧平分"), v("")]),
          ])
          |> ignore
          wait(() => {
            call(chinese, "screenshot", [
              obj([("path", combine(root, v("/zh-range.png")))]),
            ])
          })
          |> ignore
          wait(() => call(chinese, "close", [])) |> ignore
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
            let error_value = thrown
            call(global_value("console"), "log", [
              call(
                wait(() => {
                  call(call(page, "locator", [v("body")]), "innerText", [])
                }),
                "slice",
                [v(-1300.0)],
              ),
            ])
            |> ignore
            wait(() => {
              call(page, "screenshot", [
                obj([("path", combine(root, v("/error.png")))]),
              ])
            })
            |> ignore
            return @host.reject(error_value)
          }
        }
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
