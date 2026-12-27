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
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let origin : Ref[V] = Ref(undef())

///|
let box : Ref[V] = Ref(undef())

///|
let cylinder : Ref[V] = Ref(undef())

///|
let step : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  origin.val = obj([("x", v(0)), ("y", v(0)), ("z", v(0))])
  box.val = obj([
    ("kind", v("addBox")),
    ("id", v("i1")),
    ("width", v(100)),
    ("depth", v(60)),
    ("height", v(5)),
    ("origin", origin.val),
  ])
  cylinder.val = obj([
    ("kind", v("addCylinder")),
    ("id", v("i2")),
    ("diameter", v(12)),
    ("height", v(30)),
    ("origin", obj([("x", v(5)), ("y", v(5)), ("z", v(5))])),
  ])
  step.val = @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
    let d : V = @host.prop(args_list, "0")
    let actions : V = @host.call(args_list, "slice", [@host.v(1)])
    return invoke(prop(prop(api_bindings, "dependency_3"), "revise"), [
      d,
      actions,
      prop(prop(d, "log"), "head"),
    ])
  })
  register_feature_test()
  register_exchange_test()
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "a blank sheet has no native artifact and the first body can be undone, continued and recompiled",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let root : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
            combine(
              call(global_value("process"), "cwd", []),
              v("/.moonmold-preview-"),
            ),
          ])
        })
        @host.checked(() => {
          call(t, "after", [
            v(fn() -> V {
              return invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
                root,
                obj([("recursive", v(true)), ("force", v(true))]),
              ])
            }),
          ])
        })
        |> ignore
        let send : V = v(fn(__value : V, body : V) -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_6"), "nativeDesignReview"),
            [root, prop(body, "source")],
          )
        })
        let zero : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
            prop(prop(api_bindings, "dependency_4"), "EMPTY"),
          ])
        })
        let blank : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "project"), [
            prop(zero, "state"),
            absent,
            v(fn() -> V {
              return call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "fail",
                [],
              )
            }),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(blank, "scene"),
            absent,
          ])
        })
        |> ignore
        let group_1297 : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "candidate"), [
            zero,
            blank,
            sequence([box.val]),
            obj([("send", send)]),
          ])
        })
        let next : V = prop(group_1297, "next")
        let p : V = prop(group_1297, "p")
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(p, "world"), "size"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(call(prop(p, "world"), "get", [v("i1")]), "local"),
              "volume_mm3",
            ),
            v(30000),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "restore"), [next])
          }),
          zero,
        ])
        |> ignore
        let revised : V = wait(() => invoke(step.val, [next, cylinder.val]))
        let saved : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "continueDesign"), [
            revised,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(saved, "log"), "schema"),
            prop(prop(api_bindings, "dependency_4"), "STUDIO"),
          ])
        })
        |> ignore
        let copy : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
            call(global_value("JSON"), "stringify", [prop(saved, "log")]),
          ])
        })
        let built : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "project"), [
            prop(copy, "state"),
            absent,
            send,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(built, "world"), "size"),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(built, "lineage"), "physical_authority"),
            v(false),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
              call(global_value("JSON"), "stringify", [
                merge([
                  obj([]),
                  prop(copy, "log"),
                  obj([("schema", v("moonmold.editable-design.v4"))]),
                ]),
              ]),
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
      "duplicate and remove preserve identity, artwork, independent shapes and former dependencies",
    ),
    v(fn() -> V {
      promise(() => {
        let pair : V = {
          let pending_item = invoke(step.val, [
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
                prop(prop(api_bindings, "dependency_4"), "EMPTY"),
              ])
            }),
            box.val,
            cylinder.val,
          ])
          wait(() => pending_item)
        }
        let scene : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "activeSource"), [
            prop(pair, "state"),
          ])
        })
        @host.checked(() => {
          call(prop(scene, "objects"), "splice", [
            v(1),
            v(0),
            merge([
              obj([]),
              lookup(prop(scene, "objects"), v(0)),
              obj([("id", v("label")), ("presentation_only", v(true))]),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(
            lookup(prop(scene, "views"), v(0)),
            "hide",
            sequence([v("box-1")]),
          )
        })
        |> ignore
        let imported : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
            call(global_value("JSON"), "stringify", [scene]),
          ])
        })
        let more : V = wait(() => {
          invoke(step.val, [
            imported,
            obj([
              ("kind", v("duplicate")),
              ("source", v("i1")),
              ("id", v("i3")),
              ("origin", origin.val),
            ]),
            obj([
              ("kind", v("parameter")),
              ("id", v("i3")),
              ("field", v(0)),
              ("value", v(33)),
            ]),
            obj([
              ("kind", v("measure")),
              ("id", v("i1")),
              ("other", v("i3")),
              ("purpose", v("observe")),
              ("minimum", v(0)),
            ]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            lookup(
              lookup(
                prop(
                  lookup(
                    prop(
                      invoke(
                        prop(prop(api_bindings, "dependency_5"), "activeSource"),
                        [prop(more, "state")],
                      ),
                      "objects",
                    ),
                    v(0),
                  ),
                  "shape",
                ),
                v(2),
              ),
              v(1),
            ),
            v(100),
          ])
        })
        |> ignore
        let fewer : V = wait(() => {
          invoke(step.val, [
            more,
            obj([("kind", v("removeObject")), ("id", v("i1"))]),
          ])
        })
        let out_value : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "activeSource"), [
            prop(fewer, "state"),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              lookup(prop(out_value, "objects"), v(0)),
              lookup(prop(scene, "objects"), v(1)),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(lookup(prop(out_value, "views"), v(0)), "hide"), sequence([])],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(fewer, "state"), "detached"), "length"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(fewer, "state"), "checks"), "length"),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(prop(fewer, "state"), "ids"), sequence([v("i2"), v("i3")])],
          )
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "restore"), [
              fewer,
              v(1),
            ])
          }),
          more,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
              call(global_value("JSON"), "stringify", [prop(fewer, "log")]),
            ])
          }),
          fewer,
        ])
        |> ignore
        for
          action in entries(
            sequence([
              merge([obj([]), box.val, obj([("id", v("i4")), ("width", v(0))])]),
              merge([
                obj([]),
                box.val,
                obj([("id", v("i4")), ("script", v("x"))]),
              ]),
              merge([obj([]), box.val, obj([("id", v("i1"))])]),
              obj([
                ("kind", v("duplicate")),
                ("source", v("i1")),
                ("id", v("i4")),
                ("origin", origin.val),
              ]),
            ]),
          ) {
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [invoke(step.val, [fewer, action])],
            )
          })
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "dragging each box face anchors the opposite one and cylinder diameters remain paired",
    ),
    v(fn() -> V {
      promise(() => {
        let scene : V = {
          let pending_item = invoke(step.val, [
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
                prop(prop(api_bindings, "dependency_4"), "EMPTY"),
              ])
            }),
            box.val,
            cylinder.val,
          ])
          wait(() => pending_item)
        }
        let model : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "body"), [
            prop(scene, "state"),
            v("i1"),
          ])
        })
        for
          element_3839 in entries(
            call(sequence([v("width"), v("depth"), v("height")]), "entries", []),
          ) {
          let group_3839 : V = element_3839
          let k : V = opt(group_3839, "0")
          let name : V = opt(group_3839, "1")
          for sign in entries(sequence([v(-1.0), v(1)])) {
            let drag : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_8"), "resize"), [
                model,
                k,
                sign,
                v(number(sign) * 2.44),
                v(0.1),
              ])
            })
            let actions : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_8"), "edits"), [
                prop(scene, "state"),
                v("i1"),
                v("resize"),
                drag,
              ])
            })
            let after : V = wait(() => {
              invoke(
                step.val,
                spread([
                  sequence([scene]),
                  v(call(global_value("Array"), "from", [actions])),
                ]).cast(),
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  prop(actions, "length"),
                  if truthy(v(number(sign) < 0.0)) {
                    v(2)
                  } else {
                    v(1)
                  },
                ],
              )
            })
            |> ignore
            let result_value : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_8"), "body"), [
                prop(after, "state"),
                v("i1"),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  lookup(result_value, name),
                  combine(lookup(model, name), v(2.4)),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_1"), "default"),
                "equal",
                [
                  lookup(prop(result_value, "origin"), lookup(v("xyz"), k)),
                  if truthy(v(number(sign) < 0.0)) {
                    v(-2.4)
                  } else {
                    v(0)
                  },
                ],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_3"), "restore"), [
                    after,
                    v(1),
                  ])
                }),
                scene,
              ],
            )
            |> ignore
          }
        }
        let circle : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "body"), [
            prop(scene, "state"),
            v("i2"),
          ])
        })
        let adjusted : V = wait(() => {
          invoke(
            step.val,
            spread([
              sequence([scene]),
              v(
                call(global_value("Array"), "from", [
                  invoke(prop(prop(api_bindings, "dependency_8"), "edits"), [
                    prop(scene, "state"),
                    v("i2"),
                    v("resize"),
                    invoke(prop(prop(api_bindings, "dependency_8"), "resize"), [
                      circle,
                      v(0),
                      v(1),
                      v(3),
                      v(1),
                    ]),
                  ]),
                ]),
              ),
            ]).cast(),
          )
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              invoke(prop(prop(api_bindings, "dependency_8"), "body"), [
                prop(adjusted, "state"),
                v("i2"),
              ]),
              merge([obj([]), circle, obj([("diameter", v(18))])]),
            ],
          )
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "perspective projection and picking agree in the original frame, with pan, zoom and occlusion",
    ),
    v(fn() -> V {
      let camera : V = make(
        prop(prop(api_bindings, "dependency_9"), "OrbitCamera"),
        [],
      )
      call(camera, "orbit", [v(37), v(-22.0)]) |> ignore
      call(camera, "zoom", [v(-32.0)]) |> ignore
      call(camera, "move", [v(25), v(30), v(500)]) |> ignore
      let f : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "coordinates"),
        [
          camera,
          obj([("center", sequence([v(40), v(20), v(8)])), ("span", v(100))]),
          v(700),
          v(500),
        ],
      )
      let point : V = sequence([v(50), v(20), v(5)])
      let pixel : V = call(f, "screen", [point])
      let restored : V = call(f, "plane", [pixel, v(5)])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        call(restored, "every", [
          v(fn(v_value : V, i : V) -> V {
            return v(
              number(
                call(global_value("Math"), "abs", [
                  v(number(v_value) - number(lookup(point, i))),
                ]),
              ) <
              0.00001,
            )
          }),
        ]),
      ])
      |> ignore
      let end : V = call(f, "screen", [sequence([v(50), v(20), v(12)])])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        v(
          number(
            call(global_value("Math"), "abs", [
              v(number(call(f, "along", [end, point, v(2)])) - 7.0),
            ]),
          ) <
          0.00001,
        ),
      ])
      |> ignore
      let triangle : V = v(fn(depth : V) -> V {
        return obj([
          (
            "vertices",
            sequence([
              sequence([v(10), v(-30.0), depth]),
              sequence([v(90), v(-30.0), depth]),
              sequence([v(50), v(70), depth]),
            ]),
          ),
          ("triangles", sequence([sequence([v(0), v(1), v(2)])])),
        ])
      })
      let world : V = make(global_value("Map"), [
        sequence([
          sequence([v("i1"), invoke(triangle, [v(0)])]),
          sequence([v("i2"), invoke(triangle, [v(5)])]),
        ]),
      ])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(
          invoke(prop(prop(api_bindings, "dependency_8"), "hits"), [
            world,
            sequence([v("i1"), v("i2")]),
            f,
            pixel,
          ]),
          "map",
          [v(fn(h : V) -> V { return prop(h, "id") })],
        ),
        sequence([v("i2"), v("i1")]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          lookup(
            invoke(prop(prop(api_bindings, "dependency_8"), "hits"), [
              world,
              sequence([v("i1")]),
              f,
              pixel,
            ]),
            v(0),
          ),
          "id",
        ),
        v("i1"),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "face gaps only bind opposing detailed box faces in their actual common footprint",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let root : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
            combine(
              call(global_value("process"), "cwd", []),
              v("/.moonmold-preview-"),
            ),
          ])
        })
        @host.checked(() => {
          call(t, "after", [
            v(fn() -> V {
              return invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
                root,
                obj([("recursive", v(true)), ("force", v(true))]),
              ])
            }),
          ])
        })
        |> ignore
        let doc : V = {
          let pending_item = invoke(step.val, [
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
                prop(prop(api_bindings, "dependency_4"), "EMPTY"),
              ])
            }),
            box.val,
            merge([
              obj([]),
              box.val,
              obj([
                ("id", v("i2")),
                ("origin", obj([("x", v(105)), ("y", v(4)), ("z", v(0))])),
              ]),
            ]),
          ])
          wait(() => pending_item)
        }
        let group_5957 : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "project"), [
            prop(doc, "state"),
            absent,
            v(fn(__value : V, input : V) -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_6"), "nativeDesignReview"),
                [root, prop(input, "source")],
              )
            }),
          ])
        })
        let world : V = prop(group_5957, "world")
        let mut face : V = undef()
        face = v(fn(id : V, x : V) -> V {
          return obj([
            ("id", id),
            (
              "face",
              call(prop(call(world, "get", [id]), "triangles"), "find", [
                v(fn(t : V) -> V {
                  return call(t, "every", [
                    v(fn(i : V) -> V {
                      return v(
                        same(
                          lookup(
                            lookup(
                              prop(call(world, "get", [id]), "vertices"),
                              i,
                            ),
                            v(0),
                          ),
                          x,
                        ),
                      )
                    }),
                  ])
                }),
              ]),
            ),
          ])
        })
        let a : V = @host.checked(() => invoke(face, [v("i1"), v(100)]))
        let b : V = @host.checked(() => invoke(face, [v("i2"), v(105)]))
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(
                invoke(prop(prop(api_bindings, "dependency_8"), "faceGap"), [
                  prop(doc, "state"),
                  world,
                  b,
                  a,
                ]),
                "footprint",
              ),
              sequence([v(4), v(0), v(60), v(5)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            invoke(prop(prop(api_bindings, "dependency_8"), "faceGap"), [
              prop(doc, "state"),
              world,
              a,
              invoke(face, [v("i2"), v(205)]),
            ]),
            undef(),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(prop(prop(doc, "state"), "roles"), "i2", v("envelope"))
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            invoke(prop(prop(api_bindings, "dependency_8"), "faceGap"), [
              prop(doc, "state"),
              world,
              a,
              b,
            ]),
            undef(),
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
