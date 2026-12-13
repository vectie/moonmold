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
  spread,
  then_value,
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
let source : Ref[V] = Ref(undef())

///|
let goal : Ref[V] = Ref(undef())

///|
let move_value : Ref[V] = Ref(undef())

///|
fn desk() -> V {
  promise(() => {
    let doc : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
        source.val,
      ])
    })
    return {
      let arguments : FixedArray[V] = [
        doc,
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "project"), [
            prop(doc, "state"),
            absent,
            send.val,
          ])
        }),
        goal.val,
        options.val,
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), arguments)
      })
    }
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  send.val = v(fn(__value : V, body : V) -> V {
    promise(() => {
      return call(global_value("JSON"), "parse", [
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_6"), "nativePreview"), [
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
  run.val = v(fn(v_value : V, c : V) -> V {
    return invoke(prop(prop(api_bindings, "dependency_7"), "inspectSurfaces"), [
      invoke(faces.val, [call(prop(v_value, "world"), "get", [prop(c, "id")])]),
      invoke(faces.val, [
        call(prop(v_value, "world"), "get", [prop(c, "other")]),
      ]),
      c,
    ])
  })
  options.val = obj([("send", send.val), ("run", run.val)])
  source.val = invoke(
    prop(prop(api_bindings, "dependency_2"), "readFileSync"),
    [v("ui/workbench/design/example.json"), v("utf8")],
  )
  goal.val = obj([
    ("kind", v("measure")),
    ("id", v("i2")),
    ("other", v("i3")),
    ("purpose", v("clearance")),
    ("minimum", v(70)),
  ])
  move_value.val = obj([
    ("kind", v("move")),
    ("id", v("i2")),
    ("field", v("x")),
    ("value", v(10)),
  ])
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "ad hoc observations keep either orientation of a saved goal, explicit retirement is reversible",
    ),
    v(fn() -> V {
      promise(() => {
        let group_1277 : V = wait(() => desk())
        let doc : V = prop(group_1277, "doc")
        let view : V = prop(group_1277, "view")
        let observe : V = merge([
          obj([]),
          goal.val,
          obj([("purpose", v("observe")), ("minimum", v(0))]),
        ])
        for
          check in entries(
            sequence([
              observe,
              merge([
                obj([]),
                observe,
                obj([("id", v("i3")), ("other", v("i2"))]),
              ]),
            ]),
          ) {
          let measured : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
              doc,
              view,
              check,
              options.val,
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(prop(measured, "doc"), "log"), "head"),
              prop(prop(doc, "log"), "head"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [prop(prop(measured, "row"), "check"), goal.val],
            )
          })
          |> ignore
          let group_1620 : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
              prop(measured, "doc"),
              view,
              sequence([move_value.val]),
              options.val,
            ])
          })
          let next : V = prop(group_1620, "next")
          let p : V = prop(group_1620, "p")
          let saved : V = prop(
            {
              let pending_item = invoke(
                prop(prop(api_bindings, "dependency_4"), "review"),
                [
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_3"), "openDesign"),
                      [
                        call(global_value("JSON"), "stringify", [
                          prop(next, "log"),
                        ]),
                      ],
                    )
                  }),
                  p,
                ],
              )
              wait(() => pending_item)
            },
            "doc",
          )
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(
                  prop(
                    invoke(
                      prop(prop(api_bindings, "dependency_4"), "entryFor"),
                      [saved, goal.val],
                    ),
                    "report",
                  ),
                  "result",
                ),
                "finding",
              ),
              v("below minimum"),
            ])
          })
          |> ignore
          let retired : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
              saved,
              p,
              obj([("kind", v("retire")), ("id", v("i2")), ("other", v("i3"))]),
              options.val,
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                prop(prop(prop(retired, "doc"), "state"), "checks"),
                "length",
              ),
              v(0),
            ])
          })
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(
                prop(
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_3"), "restore"),
                      [prop(retired, "doc"), v(2)],
                    )
                  }),
                  "state",
                ),
                "checks",
              ),
              sequence([goal.val]),
            ],
          )
          |> ignore
        }
        let old : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "revise"), [
            doc,
            sequence([observe]),
            prop(prop(doc, "log"), "head"),
          ])
        })
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(
            prop(
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
                  call(global_value("JSON"), "stringify", [prop(old, "log")]),
                ])
              }),
              "state",
            ),
            "checks",
          ),
          sequence([observe]),
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "old and new bounds suggest the deck neighbours, tracking is opt-in and uses detailed surfaces",
    ),
    v(fn() -> V {
      promise(() => {
        let group_2491 : V = wait(() => desk())
        let doc : V = prop(group_2491, "doc")
        let view : V = prop(group_2491, "view")
        let lift : V = obj([
          ("kind", v("move")),
          ("id", v("i1")),
          ("field", v("z")),
          ("value", v(29)),
        ])
        let result_value : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
            doc,
            view,
            sequence([lift]),
            options.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(result_value, "targets"), "length"),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(prop(result_value, "coverage"), "uncovered"),
              sequence([v("i1")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(prop(result_value, "coverage"), "hints"), "map", [
                v(fn(h : V) -> V {
                  return sequence([
                    prop(h, "other"),
                    prop(h, "was"),
                    prop(h, "now"),
                  ])
                }),
              ]),
              sequence([
                sequence([v("i2"), v(true), v(false)]),
                sequence([v("i3"), v(true), v(false)]),
              ]),
            ],
          )
        })
        |> ignore
        let tracked : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
            doc,
            view,
            sequence(
              spread([
                sequence([lift]),
                v(
                  call(global_value("Array"), "from", [
                    call(prop(prop(result_value, "coverage"), "hints"), "map", [
                      v(fn(arg_0 : V) -> V {
                        let group_3009 : V = arg_0
                        let id : V = prop(group_3009, "id")
                        let other : V = prop(group_3009, "other")
                        return obj([
                          ("kind", v("measure")),
                          ("id", id),
                          ("other", other),
                          ("purpose", v("contact")),
                          ("minimum", v(0)),
                        ])
                      }),
                    ]),
                  ]),
                ),
              ]).cast(),
            ),
            options.val,
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(tracked, "before"), "map", [
                v(fn(r : V) -> V {
                  return prop(prop(prop(r, "report"), "result"), "distance_mm")
                }),
              ]),
              sequence([v(0), v(0)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(tracked, "targets"), "map", [
                v(fn(c : V) -> V {
                  return prop(
                    prop(
                      prop(
                        invoke(
                          prop(prop(api_bindings, "dependency_4"), "entryFor"),
                          [prop(tracked, "next"), c],
                        ),
                        "report",
                      ),
                      "result",
                    ),
                    "distance_mm",
                  )
                }),
              ]),
              sequence([v(5), v(5)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(tracked, "coverage"), "hints"), "length"),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(doc, "state"), "checks"), "length"),
            v(1),
          ])
        })
        |> ignore
        let lowered : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
            prop(result_value, "next"),
            prop(result_value, "p"),
            sequence([merge([obj([]), lift, obj([("value", v(24))])])]),
            options.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            call(prop(prop(lowered, "coverage"), "hints"), "every", [
              v(fn(h : V) -> V {
                return then_value(v(!truthy(prop(h, "was"))), () => {
                  prop(h, "now")
                })
              }),
            ]),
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
      "a preferred value guides the move without changing the inclusive interval or the minimum",
    ),
    v(fn() -> V {
      promise(() => {
        let group_3979 : V = wait(() => desk())
        let doc : V = prop(group_3979, "doc")
        let view : V = prop(group_3979, "view")
        let interval : V = merge([
          obj([]),
          goal.val,
          obj([("kind", v("range")), ("maximum", v(73)), ("preferred", v(71))]),
        ])
        let change : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
            doc,
            view,
            interval,
            obj([
              ("send", send.val),
              (
                "run",
                v(fn() -> V {
                  return throw_value(
                    invoke(global_value("Error"), [v("unneeded search")]),
                  )
                }),
              ),
            ]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(change, "doc"), "log"), "schema"),
            v("moonmold.editable-design.v3"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(prop(change, "row"), "report"), "result"), "finding"),
            v("meets minimum"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              invoke(prop(prop(api_bindings, "dependency_8"), "limits"), [
                interval,
                v(72),
              ]),
              obj([("margin", v(1)), ("above", v(false)), ("offset", v(1))]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              lookup(
                prop(
                  lookup(
                    prop(
                      invoke(
                        prop(prop(api_bindings, "dependency_9"), "gapOptions"),
                        [prop(change, "doc"), view, interval],
                      ),
                      "alternatives",
                    ),
                    v(0),
                  ),
                  "actions",
                ),
                v(0),
              ),
              "value",
            ),
            v(7),
          ])
        })
        |> ignore
        let exact : V = merge([
          obj([]),
          interval,
          obj([("maximum", v(70)), ("preferred", absent)]),
        ])
        let group_4621 : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
            prop(change, "doc"),
            view,
            exact,
            options.val,
          ])
        })
        let fixed : V = prop(group_4621, "doc")
        let row : V = prop(group_4621, "row")
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(row, "report"), "result"), "finding"),
            v("above maximum"),
          ])
        })
        |> ignore
        let saved : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
            call(global_value("JSON"), "stringify", [prop(fixed, "log")]),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(prop(saved, "state"), "checks"), sequence([exact])],
          )
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
              call(global_value("JSON"), "stringify", [
                merge([
                  obj([]),
                  prop(fixed, "log"),
                  obj([
                    ("chapters", undef()),
                    ("schema", v("moonmold.editable-design.v2")),
                  ]),
                ]),
              ]),
            ]),
            make(global_value("RegExp"), [v("v3"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_3"), "revise"), [
              doc,
              sequence([merge([obj([]), interval, obj([("preferred", v(80))])])]),
              prop(prop(doc, "log"), "head"),
            ]),
            make(global_value("RegExp"), [v("interval"), v("")]),
          ])
        })
        |> ignore
        let initial : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_9"), "boxSpan"), [
            doc,
            view,
            goal.val,
          ])
        })
        let choices : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_9"), "compare"), [
            doc,
            view,
            invoke(prop(prop(api_bindings, "dependency_9"), "gapOptions"), [
              doc,
              view,
              goal.val,
            ]),
            options.val,
          ])
        })
        let c : V = prop(
          lookup(prop(lookup(choices, v(2)), "reviews"), v(0)),
          "span",
        )
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            call(
              global_value("Math"),
              "min",
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(
                      invoke(
                        prop(prop(api_bindings, "dependency_8"), "study"),
                        [initial, goal.val, v(0.25)],
                      ),
                      "map",
                      [v(fn(r : V) -> V { return prop(r, "gap") })],
                    ),
                  ]),
                ),
              ]).cast(),
            ),
            v(71.5),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(
                invoke(prop(prop(api_bindings, "dependency_8"), "study"), [
                  c,
                  goal.val,
                  v(0.25),
                ]),
                "filter",
                [
                  v(fn(t : V) -> V { return v(number(prop(t, "margin")) < 0.0) }),
                ],
              ),
              sequence([
                obj([
                  ("a", v(0.25)),
                  ("b", v(-0.25)),
                  ("gap", v(69.5)),
                  ("margin", v(-0.5)),
                  ("above", v(false)),
                  ("offset", absent),
                ]),
              ]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            call(
              invoke(prop(prop(api_bindings, "dependency_8"), "study"), [
                c,
                goal.val,
                v(50),
              ]),
              "some",
              [v(fn(x : V) -> V { return v(same(prop(x, "gap"), absent)) })],
            ),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            invoke(prop(prop(api_bindings, "dependency_8"), "study"), [
              undef(),
              goal.val,
              v(1),
            ]),
            undef(),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(doc, "log"), "changes"), "length"),
            v(1),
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
      "revision 128 continues with the original identity, scoped evidence and compared alternatives",
    ),
    v(fn() -> V {
      promise(() => {
        let group_6026 : V = wait(() => desk())
        let doc : V = prop(group_6026, "doc")
        let view : V = prop(group_6026, "view")
        let input : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_9"), "gapOptions"), [
            doc,
            view,
            goal.val,
          ])
        })
        let rows : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_9"), "compare"), [
            doc,
            view,
            input,
            options.val,
          ])
        })
        let actions : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_9"), "selectionActions"), [
            lookup(rows, v(2)),
            v("Nominal 70 and equal sides"),
          ])
        })
        let chosen : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
            doc,
            view,
            actions,
            options.val,
          ])
        })
        let bad : V = @host.checked(() => {
          invoke(global_value("structuredClone"), [actions])
        })
        @host.checked(() => {
          put(
            lookup(bad, v(0)),
            "value",
            combine(prop(lookup(bad, v(0)), "value"), v(1)),
          )
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_3"), "revise"), [
              doc,
              bad,
              prop(prop(doc, "log"), "head"),
            ]),
            make(global_value("RegExp"), [v("match"), v("")]),
          ])
        })
        |> ignore
        let altered : V = @host.checked(() => {
          invoke(global_value("structuredClone"), [actions])
        })
        @host.checked(() => {
          put(
            lookup(
              prop(
                prop(call(altered, "at", [v(-1.0)]), "proposal"),
                "alternatives",
              ),
              v(0),
            ),
            "name",
            v("Other"),
          )
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_3"), "revise"), [
              doc,
              altered,
              prop(prop(doc, "log"), "head"),
            ]),
            make(global_value("RegExp"), [v("digest"), v("")]),
          ])
        })
        |> ignore
        let labels : V = sequence([
          obj([
            ("kind", v("feature")),
            ("id", v("i2")),
            ("field", v(0)),
            ("value", v("Leg width")),
          ]),
          obj([("kind", v("role")), ("id", v("i4")), ("value", v("outline"))]),
          obj([
            ("kind", v("datum")),
            ("id", v("i2")),
            ("axis", v("z")),
            ("level", v(24)),
            ("name", v("Top")),
            ("extent", sequence([v(7), v(5), v(15), v(55)])),
          ]),
          obj([
            ("kind", v("reorder")),
            ("id", v("i2")),
            ("field", v("position")),
            ("value", v(0)),
          ]),
        ])
        let mut last : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "revise"), [
            prop(chosen, "next"),
            labels,
            prop(prop(prop(chosen, "next"), "log"), "head"),
          ])
        })
        while truthy(
                v(scalar(prop(prop(last, "log"), "changes"), "length") < 128.0),
              ) {
          ({
            last = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "revise"), [
                last,
                sequence([
                  obj([
                    ("kind", v("inventory")),
                    ("id", v("i2")),
                    ("field", v("quantity")),
                    (
                      "value",
                      combine(
                        v(2),
                        v(
                          scalar(prop(prop(last, "log"), "changes"), "length").mod(
                            2.0,
                          ),
                        ),
                      ),
                    ),
                  ]),
                ]),
                prop(prop(last, "log"), "head"),
              ])
            })
            last
          })
          |> ignore
        }
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_3"), "revise"), [
              last,
              sequence([move_value.val]),
              prop(prop(last, "log"), "head"),
            ]),
            make(global_value("RegExp"), [v("chapter"), v("")]),
          ])
        })
        |> ignore
        let resumed : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_10"), "continueDesign"), [
            last,
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(resumed, "state"), prop(last, "state")],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(resumed, "log"), "changes"), "length"),
            v(0),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(lookup(prop(prop(resumed, "log"), "chapters"), v(0)), "previous"),
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_10"), "digest"), [
              call(global_value("JSON"), "stringify", [prop(last, "log")]),
            ])
          }),
        ])
        |> ignore
        let choice : V = @host.checked(() => {
          call(
            prop(
              lookup(
                prop(
                  lookup(prop(prop(resumed, "log"), "chapters"), v(0)),
                  "changes",
                ),
                v(1),
              ),
              "actions",
            ),
            "at",
            [v(-1.0)],
          )
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(choice, "proposal"), input],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(choice, "values"),
              sequence([
                sequence([v(72)]),
                sequence([v(70)]),
                sequence([v(70)]),
                sequence([v(70)]),
              ]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(choice, "index"),
            v(2),
          ])
        })
        |> ignore
        let current_value : V = {
          let pending_item = invoke(
            prop(prop(api_bindings, "dependency_4"), "review"),
            [
              resumed,
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_5"), "project"), [
                  prop(resumed, "state"),
                  absent,
                  send.val,
                ])
              }),
            ],
          )
          wait(() => pending_item)
        }
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(
                prop(
                  invoke(prop(prop(api_bindings, "dependency_4"), "entryFor"), [
                    prop(current_value, "doc"),
                    goal.val,
                  ]),
                  "report",
                ),
                "result",
              ),
              "distance_mm",
            ),
            v(70),
          ])
        })
        |> ignore
        let edited : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
            prop(current_value, "doc"),
            prop(current_value, "view"),
            sequence([move_value.val]),
            options.val,
          ])
        })
        let reopened : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
            call(global_value("JSON"), "stringify", [
              prop(prop(edited, "next"), "log"),
            ]),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(prop(reopened, "state"), "decisions"),
              sequence([v("Split equally · Nominal 70 and equal sides")]),
            ],
          )
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "restore"), [
                reopened,
              ])
            }),
            "state",
          ),
          prop(last, "state"),
        ])
        |> ignore
        let broken : V = @host.checked(() => {
          invoke(global_value("structuredClone"), [
            prop(prop(edited, "next"), "log"),
          ])
        })
        @host.checked(() => {
          call(prop(lookup(prop(broken, "chapters"), v(0)), "ids"), "reverse", [])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
              call(global_value("JSON"), "stringify", [broken]),
            ]),
            make(global_value("RegExp"), [v("mapping"), v("")]),
          ])
        })
        |> ignore
        let changed : V = @host.checked(() => {
          invoke(global_value("structuredClone"), [
            prop(prop(edited, "next"), "log"),
          ])
        })
        @host.checked(() => {
          put(
            lookup(prop(changed, "chapters"), v(0)),
            "previous",
            call(v("0"), "repeat", [v(64)]),
          )
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
              call(global_value("JSON"), "stringify", [changed]),
            ]),
            make(global_value("RegExp"), [v("digest"), v("")]),
          ])
        })
        |> ignore
        let other : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
            call(global_value("JSON"), "stringify", [
              prop(prop(resumed, "state"), "request"),
            ]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(other, "state"), "checks"), "length"),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(other, "state"), "features"), "length"),
            v(0),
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
      "choosing a compared edit revalidates the batch without repeating searches, serialized rows cannot inject measurements",
    ),
    v(fn() -> V {
      promise(() => {
        let group_8991 : V = wait(() => desk())
        let mut doc : V = prop(group_8991, "doc")
        let view : V = prop(group_8991, "view")
        for id in entries(sequence([v("i2"), v("i3")])) {
          ({
            doc = prop(
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
                  doc,
                  view,
                  merge([
                    obj([]),
                    goal.val,
                    obj([
                      ("id", id),
                      ("other", v("i4")),
                      ("purpose", v("observe")),
                      ("minimum", v(0)),
                    ]),
                  ]),
                  options.val,
                ])
              }),
              "doc",
            )
            doc
          })
          |> ignore
        }
        let mut searches : V = v(0)
        let mut validations : V = v(0)
        let counted : V = @host.checked(() => {
          obj([
            (
              "send",
              @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
                let args : V = @host.call(args_list, "slice", [@host.v(0)])
                ({
                  let prior = validations
                  ({
                    validations = combine(validations, v(1))
                    validations
                  })
                  |> ignore
                  prior
                })
                |> ignore
                return invoke(
                  send.val,
                  spread([v(call(global_value("Array"), "from", [args]))]).cast(),
                )
              }),
            ),
            (
              "run",
              @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
                let args : V = @host.call(args_list, "slice", [@host.v(0)])
                ({
                  let prior = searches
                  ({
                    searches = combine(searches, v(1))
                    searches
                  })
                  |> ignore
                  prior
                })
                |> ignore
                return invoke(
                  run.val,
                  spread([v(call(global_value("Array"), "from", [args]))]).cast(),
                )
              }),
            ),
          ])
        })
        let rows : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_9"), "compare"), [
            doc,
            view,
            invoke(prop(prop(api_bindings, "dependency_9"), "gapOptions"), [
              doc,
              view,
              goal.val,
            ]),
            counted,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            searches,
            v(7),
          ])
        })
        |> ignore
        let next : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
            doc,
            view,
            invoke(
              prop(prop(api_bindings, "dependency_9"), "selectionActions"),
              [lookup(rows, v(2)), v("Nominal")],
            ),
            counted,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            searches,
            v(7),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            validations,
            v(4),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            call(prop(prop(next, "next"), "reviews"), "every", [
              v(fn(r : V) -> V {
                return v(
                  same(
                    opt(
                      prop(prop(r, "report"), "compared_at"),
                      "proposal_sha256",
                    ),
                    prop(prop(lookup(rows, v(2)), "record"), "sha256"),
                  ),
                )
              }),
            ]),
          ])
        })
        |> ignore
        let saved : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
            call(global_value("JSON"), "stringify", [
              prop(prop(next, "next"), "log"),
            ]),
          ])
        })
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            prop(
              prop(
                invoke(prop(prop(api_bindings, "dependency_4"), "entryFor"), [
                  prop(
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_4"), "review"),
                        [saved, prop(next, "p")],
                      )
                    }),
                    "doc",
                  ),
                  goal.val,
                ]),
                "report",
              ),
              "result",
            ),
            "distance_mm",
          ),
          v(70),
        ])
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
            doc,
            view,
            invoke(
              prop(prop(api_bindings, "dependency_9"), "selectionActions"),
              [invoke(global_value("structuredClone"), [lookup(rows, v(2))])],
            ),
            counted,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            searches,
            v(10),
          ])
        })
        |> ignore
        let changed : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "project"), [
            prop(doc, "state"),
            absent,
            send.val,
          ])
        })
        @host.checked(() => {
          put(
            lookup(
              prop(
                prop(call(prop(changed, "world"), "get", [v("i2")]), "local"),
                "vertices",
              ),
              v(0),
            ),
            string(v(0)),
            combine(
              lookup(
                lookup(
                  prop(
                    prop(
                      call(prop(changed, "world"), "get", [v("i2")]),
                      "local",
                    ),
                    "vertices",
                  ),
                  v(0),
                ),
                v(0),
              ),
              v(0.1),
            ),
          )
        })
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
            doc,
            changed,
            invoke(
              prop(prop(api_bindings, "dependency_9"), "selectionActions"),
              [lookup(rows, v(2))],
            ),
            counted,
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(call(prop(changed, "world"), "get", [v("i2")]), "local"),
            prop(call(prop(changed, "world"), "get", [v("i3")]), "local"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            searches,
            v(13),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("mesh retention obeys byte limits, recency and shape identity"),
    v(fn() -> V {
      let item : V = obj([
        ("key", v("a")),
        ("vertices", sequence([sequence([v(1), v(2), v(3)])])),
        ("triangles", sequence([sequence([v(0), v(0), v(0)])])),
      ])
      let bytes : V = prop(
        call(make(global_value("TextEncoder"), []), "encode", [
          call(global_value("JSON"), "stringify", [item]),
        ]),
        "length",
      )
      let cache : V = make(
        prop(prop(api_bindings, "dependency_11"), "MeshCache"),
        [v("source"), v(number(bytes) * 2.0)],
      )
      for key in entries(sequence([v("a"), v("b")])) {
        call(cache, "put", [key, item]) |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(cache, "get", [v("a"), v("a")]),
        item,
      ])
      |> ignore
      call(cache, "put", [v("c"), item]) |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(cache, "bytes"),
        v(number(bytes) * 2.0),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        call(cache, "get", [v("b"), v("a")]),
        undef(),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        call(cache, "get", [v("a"), v("different")]),
        undef(),
      ])
      |> ignore
      call(cache, "put", [
        v("d"),
        merge([obj([]), item, obj([("key", call(v("a"), "repeat", [v(512)]))])]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        call(cache, "get", [v("d"), prop(item, "key")]),
        undef(),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(cache, "bytes"),
        bytes,
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "switching focus retains exact detail, changing a definition or replacing the source requires projection",
    ),
    v(fn() -> V {
      promise(() => {
        let batch : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [source.val])
        })
        while truthy(
                v(
                  scalar(prop(prop(batch, "assembly"), "instances"), "length") <
                  33.0,
                ),
              ) {
          @host.checked(() => {
            call(prop(prop(batch, "assembly"), "instances"), "push", [
              lookup(prop(prop(batch, "assembly"), "instances"), v(3)),
            ])
          })
          |> ignore
        }
        let group_11495 : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
            call(global_value("JSON"), "stringify", [batch]),
          ])
        })
        let state : V = prop(group_11495, "state")
        let a : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "project"), [
            state,
            absent,
            send.val,
            sequence([v("i1")]),
          ])
        })
        let b : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "project"), [
            state,
            a,
            send.val,
            sequence([v("i2")]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            prop(
              prop(call(prop(b, "world"), "get", [v("i1")]), "local"),
              "overview",
            ),
          ])
        })
        |> ignore
        let again : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "project"), [
            state,
            b,
            send.val,
            sequence([v("i1")]),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(again, "requested"), sequence([])],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(call(prop(again, "world"), "get", [v("i1")]), "vertices"),
              prop(call(prop(a, "world"), "get", [v("i1")]), "vertices"),
            ],
          )
        })
        |> ignore
        let edited : V = @host.checked(() => {
          invoke(global_value("structuredClone"), [state])
        })
        ({
          let prior = lookup(
            prop(lookup(prop(prop(edited, "request"), "parts"), v(0)), "shape"),
            v(1),
          )
          put(
            prop(lookup(prop(prop(edited, "request"), "parts"), v(0)), "shape"),
            string(v(1)),
            combine(
              lookup(
                prop(
                  lookup(prop(prop(edited, "request"), "parts"), v(0)),
                  "shape",
                ),
                v(1),
              ),
              v(1),
            ),
          )
          |> ignore
          prior
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_5"), "project"), [
                edited,
                b,
                send.val,
                sequence([v("i1")]),
              ])
            }),
            "requested",
          ),
          sequence([v("deck")]),
        ])
        |> ignore
        let other : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
            call(global_value("JSON"), "stringify", [batch, absent, v(2)]),
          ])
        })
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          prop(
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_5"), "project"), [
                prop(other, "state"),
                again,
                send.val,
                sequence([v("i1")]),
              ])
            }),
            "requested",
          ),
          sequence([v("deck")]),
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
