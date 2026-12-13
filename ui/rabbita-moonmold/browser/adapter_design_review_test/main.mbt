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
  put,
  lookup,
  truthy,
  string,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  default_value,
  optional_method,
  wait,
  promise,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let send : Ref[V] = Ref(undef())

///|
let faces : Ref[V] = Ref(undef())

///|
let run : Ref[V] = Ref(undef())

///|
let options : Ref[V] = Ref(undef())

///|
let gap : Ref[V] = Ref(undef())

///|
let move_value : Ref[V] = Ref(undef())

///|
fn load(arg_0 : V) -> V {
  promise(() => {
    let file : V = default_value(arg_0, () => {
      v("ui/workbench/design/example.json")
    })
    let doc : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
        invoke(prop(prop(api_bindings, "dependency_2"), "readFileSync"), [
          file,
          v("utf8"),
        ]),
      ])
    })
    return obj([
      ("doc", doc),
      (
        "view",
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "project"), [
            prop(doc, "state"),
            absent,
            send.val,
          ])
        }),
      ),
    ])
  })
}

///|
fn desk() -> V {
  promise(() => {
    let group_1260 : V = wait(() => load(undef()))
    let doc : V = prop(group_1260, "doc")
    let view : V = prop(group_1260, "view")
    return @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "inspect"), [
        doc,
        view,
        gap.val,
        options.val,
      ])
    })
  })
}

///|
let axis_goal : Ref[V] = Ref(undef())

///|
let datum : Ref[V] = Ref(undef())

///|
let role : Ref[V] = Ref(undef())

///|
let alias_value : Ref[V] = Ref(undef())

///|
let variant : Ref[V] = Ref(undef())

///|
let parameter : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  send.val = v(fn(__value : V, body : V) -> V {
    promise(() => {
      return call(global_value("JSON"), "parse", [
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "nativePreview"), [
            call(global_value("process"), "cwd", []),
            body,
          ])
        }),
      ])
    })
  })
  faces.val = v(fn(p : V) -> V {
    return call(prop(p, "triangles"), "map", [
      v(fn(t : V) -> V {
        return call(t, "map", [
          v(fn(i : V) -> V { return lookup(prop(p, "vertices"), i) }),
        ])
      }),
    ])
  })
  run.val = v(fn(view : V, c : V) -> V {
    return invoke(prop(prop(api_bindings, "dependency_6"), "inspectSurfaces"), [
      invoke(faces.val, [call(prop(view, "world"), "get", [prop(c, "id")])]),
      invoke(faces.val, [call(prop(view, "world"), "get", [prop(c, "other")])]),
      c,
    ])
  })
  options.val = obj([("run", run.val), ("send", send.val)])
  gap.val = obj([
    ("kind", v("measure")),
    ("id", v("i2")),
    ("other", v("i3")),
    ("purpose", v("clearance")),
    ("minimum", v(70)),
  ])
  move_value.val = v(fn(id : V, value : V) -> V {
    return obj([
      ("kind", v("move")),
      ("field", v("x")),
      ("id", id),
      ("value", value),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("candidate checks have isolated witnesses, margins and verified replay"),
    v(fn() -> V {
      promise(() => {
        let group_1435 : V = wait(() => desk())
        let doc : V = prop(group_1435, "doc")
        let view : V = prop(group_1435, "view")
        let row : V = prop(group_1435, "row")
        let group_1478 : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "candidate"), [
            doc,
            view,
            sequence([invoke(move_value.val, [v("i2"), v(10)])]),
            options.val,
          ])
        })
        let next : V = prop(group_1478, "next")
        let p : V = prop(group_1478, "p")
        let after : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "entryFor"), [
            next,
            gap.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(after, "report"), "result"), "distance_mm"),
            v(68),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(after, "report"), "result"), "finding"),
            v("below minimum"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(row, "report"), "result"), "distance_mm"),
            v(72),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(doc, "log"), "observations"), "length"),
            v(1),
          ])
        })
        |> ignore
        let copy : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
            call(global_value("JSON"), "stringify", [prop(next, "log")]),
          ])
        })
        let fresh : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "project"), [
            prop(copy, "state"),
            absent,
            send.val,
          ])
        })
        let resumed : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "review"), [
            copy, fresh,
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(
                invoke(prop(prop(api_bindings, "dependency_5"), "entryFor"), [
                  prop(resumed, "doc"),
                  gap.val,
                ]),
                "report",
              ),
              prop(after, "report"),
            ],
          )
        })
        |> ignore
        let original : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "restore"), [
            next,
            v(1),
          ])
        })
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            prop(
              prop(
                invoke(prop(prop(api_bindings, "dependency_5"), "entryFor"), [
                  prop(
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_5"), "review"),
                        [original, view],
                      )
                    }),
                    "doc",
                  ),
                  gap.val,
                ]),
                "report",
              ),
              "result",
            ),
            "distance_mm",
          ),
          v(72),
        ])
        |> ignore
        let broken : V = @host.checked(() => {
          invoke(global_value("structuredClone"), [prop(next, "log")])
        })
        @host.checked(() => {
          put(
            prop(
              prop(
                call(prop(broken, "observations"), "at", [v(-1.0)]),
                "observation",
              ),
              "result",
            ),
            "distance_mm",
            v(99),
          )
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          v(
            !truthy(
              prop(
                invoke(prop(prop(api_bindings, "dependency_5"), "entryFor"), [
                  prop(
                    {
                      let pending_item = invoke(
                        prop(prop(api_bindings, "dependency_5"), "review"),
                        [
                          wait(() => {
                            invoke(
                              prop(
                                prop(api_bindings, "dependency_3"),
                                "openDesign",
                              ),
                              [
                                call(global_value("JSON"), "stringify", [broken]),
                              ],
                            )
                          }),
                          p,
                        ],
                      )
                      wait(() => pending_item)
                    },
                    "doc",
                  ),
                  gap.val,
                ]),
                "report",
              ),
            ),
          ),
        ])
        |> ignore
        let swapped : V = @host.checked(() => {
          invoke(global_value("structuredClone"), [p])
        })
        @host.checked(() => {
          let prior = lookup(
            lookup(
              prop(call(prop(swapped, "world"), "get", [v("i2")]), "vertices"),
              v(0),
            ),
            v(0),
          )
          put(
            lookup(
              prop(call(prop(swapped, "world"), "get", [v("i2")]), "vertices"),
              v(0),
            ),
            string(v(0)),
            combine(
              lookup(
                lookup(
                  prop(
                    call(prop(swapped, "world"), "get", [v("i2")]),
                    "vertices",
                  ),
                  v(0),
                ),
                v(0),
              ),
              v(1),
            ),
          )
          |> ignore
          prior
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
          v(
            !truthy(
              prop(
                invoke(prop(prop(api_bindings, "dependency_5"), "entryFor"), [
                  prop(
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_5"), "review"),
                        [next, swapped],
                      )
                    }),
                    "doc",
                  ),
                  gap.val,
                ]),
                "report",
              ),
            ),
          ),
        ])
        |> ignore
        let timeout : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "candidate"), [
            doc,
            view,
            sequence([invoke(move_value.val, [v("i2"), v(10)])]),
            obj([
              ("send", send.val),
              (
                "run",
                v(fn() -> V {
                  return throw_value(
                    invoke(global_value("Error"), [v("incomplete")]),
                  )
                }),
              ),
            ]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              invoke(prop(prop(api_bindings, "dependency_5"), "entryFor"), [
                prop(timeout, "next"),
                gap.val,
              ]),
              "error",
            ),
            v("incomplete"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              invoke(prop(prop(api_bindings, "dependency_5"), "entryFor"), [
                prop(timeout, "next"),
                gap.val,
              ]),
              "report",
            ),
            undef(),
          ])
        })
        |> ignore
        let abort : V = @host.checked(() => {
          make(global_value("AbortController"), [])
        })
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_5"), "candidate"), [
              doc,
              view,
              sequence([invoke(move_value.val, [v("i2"), v(10)])]),
              obj([
                ("send", send.val),
                ("signal", prop(abort, "signal")),
                (
                  "run",
                  v(fn() -> V {
                    call(abort, "abort", []) |> ignore
                    undef()
                  }),
                ),
              ]),
            ]),
            make(global_value("RegExp"), [v("abort"), v("i")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "quantity, threshold and reversing the selected pair have different consequences",
    ),
    v(fn() -> V {
      promise(() => {
        let group_3167 : V = wait(() => desk())
        let doc : V = prop(group_3167, "doc")
        let view : V = prop(group_3167, "view")
        let no_run : V = @host.checked(() => {
          obj([
            ("send", send.val),
            (
              "run",
              v(fn() -> V {
                return throw_value(
                  invoke(global_value("Error"), [v("Unexpected search")]),
                )
              }),
            ),
          ])
        })
        let q : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "candidate"), [
            doc,
            view,
            sequence([
              obj([
                ("kind", v("inventory")),
                ("id", v("i2")),
                ("field", v("quantity")),
                ("value", v(3)),
              ]),
            ]),
            no_run,
          ])
        })
        let reused : V = @host.checked(() => {
          prop(
            invoke(prop(prop(api_bindings, "dependency_5"), "entryFor"), [
              prop(q, "next"),
              gap.val,
            ]),
            "report",
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(reused, "reused_from"), "revision"),
            prop(prop(doc, "log"), "head"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(reused, "reused_from"), "sha256"),
            prop(lookup(prop(prop(doc, "log"), "observations"), v(0)), "sha256"),
          ])
        })
        |> ignore
        let stricter : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "inspect"), [
            doc,
            view,
            merge([obj([]), gap.val, obj([("minimum", v(75))])]),
            no_run,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(stricter, "row"), "report"), "result"),
              "finding",
            ),
            v("below minimum"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(stricter, "row"), "report"), "result"),
              "examined",
            ),
            prop(prop(reused, "result"), "examined"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            invoke(prop(prop(api_bindings, "dependency_5"), "reverseGoal"), [
              prop(doc, "state"),
              merge([
                obj([]),
                gap.val,
                obj([("id", v("i3")), ("other", v("i2"))]),
              ]),
            ]),
            lookup(prop(prop(doc, "state"), "checks"), v(0)),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  axis_goal.val = v(fn(
    id : V,
    other : V,
    basis : V,
    axis : V,
    footprint : V,
  ) -> V {
    return obj([
      ("kind", v("axisGap")),
      ("name", v("Clear span")),
      ("id", id),
      ("other", other),
      ("basis", basis),
      ("axis", axis),
      ("footprint", footprint),
      ("purpose", v("clearance")),
      ("minimum", v(3.3)),
    ])
  })
  datum.val = v(fn(id : V, name : V, level : V, extent : V) -> V {
    return obj([
      ("kind", v("datum")),
      ("id", id),
      ("name", name),
      ("axis", v("z")),
      ("level", level),
      ("extent", extent),
    ])
  })
  role.val = v(fn(id : V, value : V) -> V {
    return obj([("kind", v("role")), ("id", id), ("value", value)])
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("ordered gaps require two supported faces over the entire footprint"),
    v(fn() -> V {
      promise(() => {
        let group_4396 : V = wait(() => desk())
        let doc : V = prop(group_4396, "doc")
        let view : V = prop(group_4396, "view")
        let c : V = @host.checked(() => {
          invoke(axis_goal.val, [
            v("i2"),
            v("i3"),
            v("boxes"),
            v("x"),
            sequence([v(6), v(1), v(53), v(23)]),
          ])
        })
        let measured : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "inspect"), [
            doc,
            view,
            c,
            options.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(measured, "row"), "report"), "result"),
              "distance_mm",
            ),
            v(72),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(prop(measured, "doc"), "state"), "checks"), "length"),
            v(2),
          ])
        })
        |> ignore
        let cropped : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "candidate"), [
            prop(measured, "doc"),
            view,
            sequence([invoke(role.val, [v("i3"), v("section")])]),
            options.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(
              invoke(prop(prop(api_bindings, "dependency_5"), "entryFor"), [
                prop(cropped, "next"),
                c,
              ]),
              "error",
            ),
            make(global_value("RegExp"), [v("Full model"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(
                prop(
                  invoke(prop(prop(api_bindings, "dependency_5"), "entryFor"), [
                    prop(cropped, "next"),
                    gap.val,
                  ]),
                  "report",
                ),
                "result",
              ),
              "distance_mm",
            ),
            v(72),
          ])
        })
        |> ignore
        let outside : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "inspect"), [
            doc,
            view,
            merge([
              obj([]),
              c,
              obj([("footprint", sequence([v(6), v(1), v(57), v(23)]))]),
            ]),
            options.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(prop(outside, "row"), "error"),
            make(global_value("RegExp"), [v("coverage"), v("")]),
          ])
        })
        |> ignore
        let flip : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "inspect"), [
            doc,
            view,
            merge([
              obj([]),
              gap.val,
              obj([("id", v("i3")), ("other", v("i2")), ("minimum", v(74))]),
            ]),
            merge([obj([]), options.val, obj([("replaceReverse", v(true))])]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(prop(flip, "doc"), "state"), "checks"), "length"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(prop(flip, "row"), "report"), "result"), "finding"),
            v("below minimum"),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("explicit nominal planes follow translation and expire on shape edits"),
    v(fn() -> V {
      promise(() => {
        let group_5431 : V = wait(() => load(undef()))
        let doc : V = prop(group_5431, "doc")
        let view : V = prop(group_5431, "view")
        let rect : V = sequence([v(10), v(10), v(15), v(30)])
        let bound : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "candidate"), [
            doc,
            view,
            sequence([
              invoke(role.val, [v("i3"), v("outline")]),
              invoke(datum.val, [v("i2"), v("A"), v(11.5), rect]),
              invoke(datum.val, [v("i3"), v("B"), v(14.6), rect]),
            ]),
            options.val,
          ])
        })
        let c : V = @host.checked(() => {
          invoke(axis_goal.val, [v("i2"), v("i3"), v("nominal"), v("z"), rect])
        })
        let result_value : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "inspect"), [
            prop(bound, "next"),
            prop(bound, "p"),
            c,
            options.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            v(
              number(
                call(global_value("Math"), "abs", [
                  v(
                    number(
                      prop(
                        prop(
                          prop(prop(result_value, "row"), "report"),
                          "result",
                        ),
                        "distance_mm",
                      ),
                    ) -
                    3.1,
                  ),
                ]),
              ) <
              1.0e-10,
            ),
          ])
        })
        |> ignore
        let moved : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "candidate"), [
            prop(result_value, "doc"),
            prop(bound, "p"),
            sequence([
              merge([
                obj([]),
                invoke(move_value.val, [v("i3"), v(1)]),
                obj([("field", v("z"))]),
              ]),
            ]),
            options.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            v(
              number(
                call(global_value("Math"), "abs", [
                  v(
                    number(
                      prop(
                        prop(
                          prop(
                            invoke(
                              prop(
                                prop(api_bindings, "dependency_5"),
                                "entryFor",
                              ),
                              [prop(moved, "next"), c],
                            ),
                            "report",
                          ),
                          "result",
                        ),
                        "distance_mm",
                      ),
                    ) -
                    4.1,
                  ),
                ]),
              ) <
              1.0e-10,
            ),
          ])
        })
        |> ignore
        let shape : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "candidate"), [
            prop(result_value, "doc"),
            prop(bound, "p"),
            sequence([
              obj([
                ("id", v("i2")),
                ("kind", v("parameter")),
                ("field", v(0)),
                ("value", v(9)),
              ]),
            ]),
            options.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            prop(
              invoke(prop(prop(api_bindings, "dependency_5"), "entryFor"), [
                prop(shape, "next"),
                c,
              ]),
              "error",
            ),
            make(global_value("RegExp"), [v("Missing nominal"), v("")]),
          ])
        })
        |> ignore
        let copy : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
            call(global_value("JSON"), "stringify", [
              prop(prop(moved, "next"), "log"),
            ]),
          ])
        })
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(
            prop(
              invoke(prop(prop(api_bindings, "dependency_5"), "entryFor"), [
                prop(
                  wait(() => {
                    invoke(prop(prop(api_bindings, "dependency_5"), "review"), [
                      copy,
                      prop(moved, "p"),
                    ])
                  }),
                  "doc",
                ),
                c,
              ]),
              "report",
            ),
            "result",
          ),
          prop(
            prop(
              invoke(prop(prop(api_bindings, "dependency_5"), "entryFor"), [
                prop(moved, "next"),
                c,
              ]),
              "report",
            ),
            "result",
          ),
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  if truthy(
      v(
        same(
          prop(prop(global_value("process"), "env"), "MOONMOLD_ASSEMBLY_TRIAL"),
          v("1"),
        ),
      ),
    ) {
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("Aqua outline, section and declared planes answer different questions"),
      v(fn() -> V {
        promise(() => {
          for
            element_6656 in entries(
              sequence([
                sequence([
                  v("aqua"),
                  v("i5"),
                  v("i15"),
                  v("outline"),
                  v(3.6100554012),
                ]),
                sequence([
                  v("aqua-section"),
                  v("i4"),
                  v("i5"),
                  v("section"),
                  v(3.1),
                ]),
              ]),
            ) {
            let group_6656 : V = element_6656
            let file : V = opt(group_6656, "0")
            let id : V = opt(group_6656, "1")
            let other : V = opt(group_6656, "2")
            let use_value : V = opt(group_6656, "3")
            let d : V = opt(group_6656, "4")
            let group_6814 : V = wait(() => {
              load(combine(combine(v(".tmp/"), file), v(".json")))
            })
            let doc : V = prop(group_6814, "doc")
            let view : V = prop(group_6814, "view")
            let footprint : V = sequence([v(-10.0), v(-10.0), v(10), v(10)])
            let bound : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_5"), "candidate"), [
                doc,
                view,
                sequence([invoke(role.val, [other, use_value])]),
                options.val,
              ])
            })
            let surface : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_5"), "inspect"), [
                prop(bound, "next"),
                prop(bound, "p"),
                merge([
                  obj([]),
                  gap.val,
                  obj([("id", id), ("other", other), ("minimum", v(3.3))]),
                ]),
                options.val,
              ])
            })
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
                v(
                  number(
                    call(global_value("Math"), "abs", [
                      v(
                        number(
                          prop(
                            prop(prop(prop(surface, "row"), "report"), "result"),
                            "distance_mm",
                          ),
                        ) -
                        number(d),
                      ),
                    ]),
                  ) <
                  1.0e-8,
                ),
              ])
            })
            |> ignore
            let c : V = @host.checked(() => {
              invoke(axis_goal.val, [id, other, v("boxes"), v("z"), footprint])
            })
            call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
              prop(
                prop(
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_5"), "inspect"),
                      [prop(bound, "next"), prop(bound, "p"), c, options.val],
                    )
                  }),
                  "row",
                ),
                "error",
              ),
            ])
            |> ignore
            if truthy(v(same(use_value, v("outline")))) {
              let declared : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_5"), "candidate"), [
                  prop(bound, "next"),
                  prop(bound, "p"),
                  sequence([
                    invoke(datum.val, [
                      id,
                      v("LCD top"),
                      v(11.5),
                      sequence([v(-12.5), v(-22.5), v(12.5), v(22.5)]),
                    ]),
                    invoke(datum.val, [
                      other,
                      v("Seat"),
                      v(14.6),
                      sequence([v(-25.0), v(-25.0), v(25), v(25)]),
                    ]),
                  ]),
                  options.val,
                ])
              })
              let nominal : V = wait(() => {
                invoke(prop(prop(api_bindings, "dependency_5"), "inspect"), [
                  prop(declared, "next"),
                  prop(declared, "p"),
                  merge([obj([]), c, obj([("basis", v("nominal"))])]),
                  options.val,
                ])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "equal",
                  [
                    prop(
                      prop(prop(prop(nominal, "row"), "report"), "result"),
                      "finding",
                    ),
                    v("below minimum"),
                  ],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_1"), "default"),
                  "ok",
                  [
                    v(
                      number(
                        call(global_value("Math"), "abs", [
                          v(
                            number(
                              prop(
                                prop(
                                  prop(prop(nominal, "row"), "report"),
                                  "result",
                                ),
                                "distance_mm",
                              ),
                            ) -
                            3.1,
                          ),
                        ]),
                      ) <
                      1.0e-8,
                    ),
                  ],
                )
              })
              |> ignore
            }
          }
          undef()
        })
      }),
    ])
    |> ignore
  }
  alias_value.val = v(fn(id : V, field : V, value : V) -> V {
    return obj([
      ("kind", v("feature")),
      ("id", id),
      ("field", field),
      ("value", value),
    ])
  })
  variant.val = v(fn(id : V, value : V) -> V {
    return obj([("kind", v("variant")), ("id", id), ("value", value)])
  })
  parameter.val = v(fn(id : V, field : V, value : V) -> V {
    return obj([
      ("kind", v("parameter")),
      ("id", id),
      ("field", field),
      ("value", value),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "author labels stay bound to the source and a variant splits inventory once",
    ),
    v(fn() -> V {
      promise(() => {
        let group_8315 : V = wait(() => desk())
        let doc : V = prop(group_8315, "doc")
        let view : V = prop(group_8315, "view")
        let local_value : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "candidate"), [
            doc,
            view,
            sequence([
              invoke(alias_value.val, [v("i2"), v(0), v("Leg width")]),
              invoke(variant.val, [v("i2"), v("left-leg")]),
              invoke(parameter.val, [v("i2"), v(0), v(9)]),
            ]),
            options.val,
          ])
        })
        let copy : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
            call(global_value("JSON"), "stringify", [
              prop(prop(local_value, "next"), "log"),
            ]),
          ])
        })
        let defs : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "definitions"), [
            prop(copy, "state"),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(defs, "get", [v("leg")]), "quantity"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            lookup(prop(call(defs, "get", [v("leg")]), "shape"), v(1)),
            v(8),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(defs, "get", [v("left-leg")]), "quantity"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            lookup(prop(call(defs, "get", [v("left-leg")]), "shape"), v(1)),
            v(9),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              invoke(prop(prop(api_bindings, "dependency_3"), "occurrence"), [
                prop(copy, "state"),
                v("i2"),
              ]),
              "part",
            ),
            v("left-leg"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(copy, "state"), "features"), "length"),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(prop(copy, "state"), "features"), v(1)), "name"),
            v("Leg width"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(
                prop(
                  invoke(prop(prop(api_bindings, "dependency_5"), "entryFor"), [
                    prop(local_value, "next"),
                    gap.val,
                  ]),
                  "report",
                ),
                "result",
              ),
              "distance_mm",
            ),
            v(71),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            prop(
              prop(prop(wait(() => load(undef())), "doc"), "state"),
              "features",
            ),
            "length",
          ),
          v(0),
        ])
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_3"), "revise"), [
              doc,
              sequence([invoke(variant.val, [v("i2"), v("leg")])]),
              prop(prop(doc, "log"), "head"),
            ]),
            make(global_value("RegExp"), [v("identifier"), v("")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  if truthy(
      v(
        same(
          prop(prop(global_value("process"), "env"), "MOONMOLD_ASSEMBLY_TRIAL"),
          v("1"),
        ),
      ),
    ) {
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("T1 shared W-SUPPORT and an isolated local branch"),
      v(fn() -> V {
        promise(() => {
          let group_9360 : V = wait(() => load(v(".tmp/t1.request.json")))
          let doc : V = prop(group_9360, "doc")
          let view : V = prop(group_9360, "view")
          let ids : V = @host.checked(() => {
            call(prop(prop(doc, "state"), "ids"), "filter", [
              v(fn(id : V) -> V {
                return v(
                  same(
                    prop(
                      invoke(
                        prop(prop(api_bindings, "dependency_3"), "occurrence"),
                        [prop(doc, "state"), id],
                      ),
                      "part",
                    ),
                    v("W-SUPPORT"),
                  ),
                )
              }),
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(ids, "length"),
              v(4),
            ])
          })
          |> ignore
          let group_9562 : V = ids
          let id : V = opt(group_9562, "0")
          let fields : V = @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "parameters"), [
              prop(doc, "state"),
              call(
                invoke(
                  prop(prop(api_bindings, "dependency_3"), "definitions"),
                  [prop(doc, "state")],
                ),
                "get",
                [v("W-SUPPORT")],
              ),
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(fields, "length"),
              v(1024),
            ])
          })
          |> ignore
          let shared : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_5"), "candidate"), [
              doc,
              view,
              sequence([
                invoke(alias_value.val, [id, v(2), v("Cylinder height")]),
                invoke(parameter.val, [id, v(2), v(4.01)]),
              ]),
              options.val,
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                lookup(
                  prop(prop(prop(shared, "next"), "state"), "features"),
                  v(0),
                ),
                "unit",
              ),
              v("mm"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [prop(prop(shared, "p"), "requested"), sequence([v("W-SUPPORT")])],
            )
          })
          |> ignore
          let local_value : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_5"), "candidate"), [
              prop(shared, "next"),
              prop(shared, "p"),
              sequence([
                invoke(variant.val, [id, v("W-local")]),
                invoke(parameter.val, [id, v(2), v(4)]),
              ]),
              options.val,
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                call(
                  invoke(
                    prop(prop(api_bindings, "dependency_3"), "definitions"),
                    [prop(prop(local_value, "next"), "state")],
                  ),
                  "get",
                  [v("W-SUPPORT")],
                ),
                "quantity",
              ),
              v(3),
            ])
          })
          |> ignore
          for other in entries(call(ids, "slice", [v(1)])) {
            let def : V = @host.checked(() => {
              call(
                invoke(
                  prop(prop(api_bindings, "dependency_3"), "definitions"),
                  [prop(prop(local_value, "next"), "state")],
                ),
                "get",
                [
                  prop(
                    invoke(
                      prop(prop(api_bindings, "dependency_3"), "occurrence"),
                      [prop(prop(local_value, "next"), "state"), other],
                    ),
                    "part",
                  ),
                ],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(
                    lookup(
                      invoke(
                        prop(prop(api_bindings, "dependency_3"), "parameters"),
                        [prop(prop(local_value, "next"), "state"), def],
                      ),
                      v(2),
                    ),
                    "value",
                  ),
                  v(4.01),
                ],
              )
            })
            |> ignore
          }
          undef()
        })
      }),
    ])
    |> ignore
  }
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "group comparison preserves the parent and offers an atomic balanced edit",
    ),
    v(fn() -> V {
      promise(() => {
        let group_10634 : V = wait(() => desk())
        let mut doc : V = prop(group_10634, "doc")
        let view : V = prop(group_10634, "view")
        for id in entries(sequence([v("i2"), v("i3")])) {
          let result_value : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_5"), "inspect"), [
              doc,
              view,
              merge([
                obj([]),
                gap.val,
                obj([
                  ("id", id),
                  ("other", v("i4")),
                  ("purpose", v("observe")),
                  ("minimum", v(0)),
                ]),
              ]),
              options.val,
            ])
          })
          @host.checked(() => {
            doc = prop(result_value, "doc")
            doc
          })
          |> ignore
        }
        let input : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "gapOptions"), [
            doc,
            view,
            gap.val,
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(
                prop(lookup(prop(input, "alternatives"), v(2)), "actions"),
                "map",
                [v(fn(a : V) -> V { return prop(a, "value") })],
              ),
              sequence([v(7), v(85)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            prop(input, "alternatives"),
            string(v(1)),
            obj([
              ("name", v("Overshoot")),
              (
                "actions",
                sequence([
                  merge([
                    obj([]),
                    lookup(
                      prop(lookup(prop(input, "alternatives"), v(0)), "actions"),
                      v(0),
                    ),
                    obj([("value", v(10))]),
                  ]),
                ]),
              ),
            ]),
          )
        })
        |> ignore
        let rows : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "compare"), [
            doc,
            view,
            input,
            options.val,
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(rows, "map", [
                v(fn(r : V) -> V {
                  return call(prop(r, "reviews"), "map", [
                    v(fn(x : V) -> V {
                      return prop(
                        prop(prop(x, "report"), "result"),
                        "distance_mm",
                      )
                    }),
                  ])
                }),
              ]),
              sequence([
                sequence([v(70), v(4), v(6)]),
                sequence([v(68), v(2), v(6)]),
                sequence([v(70), v(5), v(5)]),
              ]),
            ],
          )
        })
        |> ignore
        let chosen : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "candidate"), [
            doc,
            view,
            invoke(
              prop(prop(api_bindings, "dependency_8"), "selectionActions"),
              [lookup(rows, v(2)), v("Equal side clearance")],
            ),
            options.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(prop(chosen, "next"), "log"), "changes"), "length"),
            combine(prop(prop(prop(doc, "log"), "changes"), "length"), v(1)),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "match", [
            lookup(prop(prop(prop(chosen, "next"), "state"), "decisions"), v(0)),
            make(global_value("RegExp"), [v("Equal side"), v("")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(
                prop(
                  invoke(
                    prop(prop(api_bindings, "dependency_3"), "occurrence"),
                    [prop(doc, "state"), v("i2")],
                  ),
                  "frame",
                ),
                "origin",
              ),
              "x",
            ),
            v(6),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "restore"), [
                prop(chosen, "next"),
                prop(prop(prop(doc, "log"), "changes"), "length"),
              ])
            }),
            "state",
          ),
          prop(doc, "state"),
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_8"), "alternatives"),
                [input, prop(chosen, "next")],
              )
            }),
            make(global_value("RegExp"), [v("Stale"), v("")]),
          ])
        })
        |> ignore
        let stale : V = @host.checked(() => {
          invoke(global_value("structuredClone"), [input])
        })
        @host.checked(() => {
          put(
            lookup(
              prop(lookup(prop(stale, "alternatives"), v(0)), "actions"),
              v(0),
            ),
            "from",
            v(3),
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_8"), "alternatives"),
                [stale, doc],
              )
            }),
            make(global_value("RegExp"), [v("starting value"), v("")]),
          ])
        })
        |> ignore
        let duplicate : V = @host.checked(() => {
          invoke(global_value("structuredClone"), [input])
        })
        @host.checked(() => {
          put(
            lookup(prop(duplicate, "alternatives"), v(0)),
            "actions",
            call(sequence([v("i2"), v("i3")]), "map", [
              v(fn(id : V) -> V {
                return merge([
                  obj([]),
                  invoke(parameter.val, [id, v(0), v(9)]),
                  obj([("from", v(8))]),
                ])
              }),
            ]),
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_8"), "alternatives"),
                [duplicate, doc],
              )
            }),
            make(global_value("RegExp"), [v("Duplicate"), v("")]),
          ])
        })
        |> ignore
        let old : V = obj([
          ("schema", v("moonmold.design-proposal.v1")),
          ("parent", prop(prop(doc, "log"), "head")),
          ("actions", prop(lookup(rows, v(2)), "edits")),
        ])
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_3"), "proposal"),
                [call(global_value("JSON"), "stringify", [old]), doc, v("i2")],
              )
            }),
            make(global_value("RegExp"), [v("instance"), v("")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "metadata renames skip tessellation and large previews disclose the pair cap",
    ),
    v(fn() -> V {
      promise(() => {
        let group_12531 : V = wait(() => desk())
        let doc : V = prop(group_12531, "doc")
        let view : V = prop(group_12531, "view")
        let named : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "candidate"), [
            doc,
            view,
            sequence([
              invoke(alias_value.val, [v("i2"), v(0), v("Support width")]),
            ]),
            obj([
              (
                "send",
                v(fn() -> V {
                  return throw_value(
                    invoke(global_value("Error"), [v("Unexpected mesh request")]),
                  )
                }),
              ),
            ]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(named, "p"), "scene"),
            prop(view, "scene"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(
                prop(
                  invoke(prop(prop(api_bindings, "dependency_5"), "entryFor"), [
                    prop(named, "next"),
                    gap.val,
                  ]),
                  "report",
                ),
                "reused_from",
              ),
              "revision",
            ),
            prop(prop(doc, "log"), "head"),
          ])
        })
        |> ignore
        let source : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [prop(prop(doc, "log"), "source")])
        })
        let instances : V = prop(prop(source, "assembly"), "instances")
        while truthy(v(scalar(instances, "length") < 16.0)) {
          @host.checked(() => call(instances, "push", [lookup(instances, v(2))]))
          |> ignore
        }
        let original : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
            call(global_value("JSON"), "stringify", [source]),
          ])
        })
        let checks : V = @host.checked(() => {
          call(
            call(prop(prop(original, "state"), "ids"), "slice", [v(2)]),
            "map",
            [
              v(fn(other : V) -> V {
                return merge([obj([]), gap.val, obj([("other", other)])])
              }),
            ],
          )
        })
        let many : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "revise"), [
            original,
            checks,
            prop(prop(original, "log"), "head"),
          ])
        })
        let scene : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "project"), [
            prop(many, "state"),
            absent,
            send.val,
          ])
        })
        let change : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "candidate"), [
            many,
            scene,
            sequence([invoke(move_value.val, [v("i2"), v(8)])]),
            options.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              call(prop(prop(change, "next"), "reviews"), "filter", [
                v(fn(r : V) -> V { return prop(r, "report") }),
              ]),
              "length",
            ),
            v(12),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              call(prop(prop(change, "next"), "reviews"), "filter", [
                v(fn(r : V) -> V {
                  return optional_method(prop(r, "error"), "includes", [
                    v("limit"),
                  ])
                }),
              ]),
              "length",
            ),
            v(2),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
