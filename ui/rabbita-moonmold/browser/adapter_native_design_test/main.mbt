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
  put,
  lookup,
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
fn fixture(t : V) -> V {
  promise(() => {
    let workspace : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "mkdtemp"), [
        invoke(prop(prop(api_bindings, "dependency_2"), "join"), [
          invoke(prop(prop(api_bindings, "dependency_3"), "tmpdir"), []),
          v("native-design-"),
        ]),
      ])
    })
    @host.checked(() => {
      call(t, "after", [
        v(fn() -> V {
          return invoke(prop(prop(api_bindings, "dependency_1"), "rm"), [
            workspace,
            obj([("recursive", v(true)), ("force", v(true))]),
          ])
        }),
      ])
    })
    |> ignore
    let text : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
        v("fixtures/primitive-pair.json"),
        v("utf8"),
      ])
    })
    return obj([("text", text), ("workspace", workspace)])
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  invoke(prop(prop(api_bindings, "dependency_4"), "default"), [
    v(
      "native session reuses only complete same-workspace results and produces cold-identical files",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let first = wait(() => fixture(t))
        let other = wait(() => fixture(t))
        let native = prop(api_bindings, "dependency_6")
        let scene = invoke(prop(native, "compileNativeScene"), [
          call(global_value("JSON"), "parse", [prop(first, "text")]),
        ])
        let item = lookup(prop(scene, "objects"), v(0))
        let work = prop(first, "workspace")
        fn submit(dir : V) -> V {
          invoke(prop(native, "nativeDesignReview"), [dir, scene])
        }
        let cold = wait(() => submit(work))
        let start = @host.scalar(prop(cold, "compiler"), "executed")
        assert_true(start > 0)
        let warm = wait(() => submit(work))
        assert_true(@host.scalar(prop(warm, "compiler"), "executed") == 0)
        assert_true(@host.scalar(prop(warm, "compiler"), "reused") == start)
        let check = prop(prop(api_bindings, "dependency_0"), "default")
        call(check, "deepEqual", [prop(warm, "files"), prop(cold, "files")])
        |> ignore
        let old = prop(item, "shape")
        put(item, "shape", sequence([v("Box"), v(1), v(-2), v(4)])) |> ignore
        wait(() => call(check, "rejects", [submit(work)])) |> ignore
        put(item, "shape", old) |> ignore
        let restored = wait(() => submit(work))
        assert_true(@host.scalar(prop(restored, "compiler"), "executed") == 0)
        put(item, "shape", sequence([v("Box"), v(11), v(22), v(7)])) |> ignore
        let changed = wait(() => submit(work))
        assert_true(@host.scalar(prop(changed, "compiler"), "executed") == 1)
        assert_true(@host.scalar(prop(changed, "compiler"), "reused") > 0)
        let fresh = wait(() => submit(prop(other, "workspace")))
        assert_true(@host.scalar(prop(fresh, "compiler"), "reused") == 0)
        call(check, "deepEqual", [prop(changed, "files"), prop(fresh, "files")])
        |> ignore
        let abort = @host.create("AbortController", [])
        call(abort, "abort", []) |> ignore
        wait(() => {
          call(check, "rejects", [
            invoke(prop(native, "nativeDesignReview"), [
              work,
              scene,
              prop(abort, "signal"),
            ]),
          ])
        })
        |> ignore
        let outputs = wait(() => {
          call(global_value("Promise"), "all", [
            sequence([submit(work), submit(work)]),
          ])
        })
        for result in entries(outputs) {
          call(check, "deepEqual", [prop(result, "files"), prop(fresh, "files")])
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_4"), "default"), [
    v(
      "workbench native route checks the exact envelope and only emits temporary review files",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let group_902 : V = wait(() => fixture(t))
        let text : V = prop(group_902, "text")
        let workspace : V = prop(group_902, "workspace")
        let server : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_5"), "createOperatorServer"),
            [obj([("workspaceRoot", workspace)])],
          )
        })
        wait(() => {
          make(global_value("Promise"), [
            v(fn(resolve : V) -> V {
              return call(server, "listen", [v(0), v("127.0.0.1"), resolve])
            }),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(t, "after", [
            v(fn() -> V {
              return make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  return call(server, "close", [resolve])
                }),
              ])
            }),
          ])
        })
        |> ignore
        let url : V = @host.checked(() => {
          combine(
            combine(
              v("http://127.0.0.1:"),
              prop(call(server, "address", []), "port"),
            ),
            v("/api/design/native"),
          )
        })
        let intent_url = call(url, "replace", [v("/native"), v("/intent")])
        for
          body in [
            "{\"request\":\"plate\",\"base\":null,\"feature\":null,\"face\":\"+Z\",\"focus\":-1,\"endpoint\":\"external\"}",
            "{\"request\":\"plate\",\"base\":null,\"feature\":null,\"face\":\"+Z\",\"focus\":2}",
            "{\"request\":\"plate\",\"base\":[\"Box\",30,40,10],\"feature\":null,\"face\":\"unknown\",\"focus\":-1}",
          ] {
          let res = wait(() => {
            invoke(global_value("fetch"), [
              intent_url,
              obj([
                ("method", v("POST")),
                ("headers", obj([("content-type", v("application/json"))])),
                ("body", v(body)),
              ]),
            ])
          })
          assert_true(@host.scalar(res, "status") == 400)
        }
        let send : V = v(fn(input : V) -> V {
          promise(() => {
            return @host.checked(() => {
              invoke(global_value("fetch"), [
                url,
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("content-type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [input])),
                ]),
              ])
            })
          })
        })
        let source : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [text])
        })
        for
          body in entries(
            sequence([
              obj([]),
              obj([("source", source), ("outputRoot", v("external"))]),
              obj([
                (
                  "source",
                  merge([obj([]), source, obj([("script", v("extra"))])]),
                ),
              ]),
            ]),
          ) {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(wait(() => invoke(send, [body])), "status"),
            v(400),
          ])
          |> ignore
        }
        let response : V = wait(() => invoke(send, [obj([("source", source)])]))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(response, "status"),
            v(200),
          ])
        })
        |> ignore
        let pack : V = wait(() => call(response, "json", []))
        let proof : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [
            call(global_value("Buffer"), "from", [
              prop(
                lookup(prop(pack, "files"), v("native-evidence.json")),
                "data",
              ),
              v("base64"),
            ]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(proof, "evidenceClass"),
            v("native-cad"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(proof, "blenderEvidence"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(proof, "inputDigest"),
            prop(pack, "input_digest"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(pack, "physical_authority"),
            v(false),
          ])
        })
        |> ignore
        let doc : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "openDesign"), [text])
        })
        @host.checked(() => {
          put(lookup(prop(pack, "files"), v("model.stl")), "data", v("QQ=="))
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_8"), "project"), [
              prop(doc, "state"),
              absent,
              v(fn() -> V { promise(() => { return pack }) }),
            ]),
            make(global_value("RegExp"), [v("digest mismatch"), v("")]),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_1"), "readdir"), [
              workspace,
            ])
          }),
          sequence([]),
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_4"), "default"), [
    v(
      "building edits retain exact source and change radius and placement without inventing mass",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let group_2291 : V = wait(() => fixture(t))
        let text : V = prop(group_2291, "text")
        let workspace : V = prop(group_2291, "workspace")
        let doc : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "openDesign"), [
            combine(v("﻿"), text),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(prop(prop(api_bindings, "dependency_8"), "activeSource"), [
                prop(doc, "state"),
              ]),
              call(global_value("JSON"), "parse", [text]),
            ],
          )
        })
        |> ignore
        let next : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "revise"), [
            doc,
            sequence([
              obj([
                ("kind", v("move")),
                ("id", v("i1")),
                ("field", v("x")),
                ("value", v(1200)),
              ]),
              obj([
                ("kind", v("parameter")),
                ("id", v("i2")),
                ("field", v(0)),
                ("value", v(320)),
              ]),
            ]),
            prop(prop(doc, "log"), "head"),
          ])
        })
        let updated : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "activeSource"), [
            prop(next, "state"),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(lookup(prop(updated, "components"), v(0)), "position"),
              "xMm",
            ),
            v(1200),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(lookup(prop(updated, "components"), v(1)), "dimensions"),
              "radiusMm",
            ),
            v(320),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(updated, "unknowns"),
              prop(call(global_value("JSON"), "parse", [text]), "unknowns"),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(prop(prop(prop(next, "state"), "request"), "parts"), v(0)),
              "density_kg_per_mm3",
            ),
            undef(),
          ])
        })
        |> ignore
        let send : V = v(fn(_path : V, input : V) -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_6"), "nativeDesignReview"),
            [workspace, prop(input, "source")],
          )
        })
        let p : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "project"), [
            prop(next, "state"),
            absent,
            send,
          ])
        })
        let vertices : V = @host.checked(() => {
          prop(call(prop(p, "world"), "get", [v("i1")]), "vertices")
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(
              global_value("Math"),
              "min",
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(vertices, "map", [
                      v(fn(v_value : V) -> V { return lookup(v_value, v(0)) }),
                    ]),
                  ]),
                ),
              ]).cast(),
            ),
            v(200),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(
              global_value("Math"),
              "max",
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(vertices, "map", [
                      v(fn(v_value : V) -> V { return lookup(v_value, v(0)) }),
                    ]),
                  ]),
                ),
              ]).cast(),
            ),
            v(2200),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_7"), "restore"), [next])
          }),
          doc,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_7"), "openDesign"), [
              call(global_value("JSON"), "stringify", [prop(next, "log")]),
            ])
          }),
          next,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_1"), "readdir"), [
              workspace,
            ])
          }),
          sequence([]),
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_4"), "default"), [
    v(
      "scene reorders and moves keep artwork out of interactive geometry and preserve the scene source",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let group_3498 : V = wait(() => fixture(t))
        let text : V = prop(group_3498, "text")
        let workspace : V = prop(group_3498, "workspace")
        let scene : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_6"), "compileNativeScene"),
            [call(global_value("JSON"), "parse", [text])],
          )
        })
        @host.checked(() => {
          call(prop(scene, "objects"), "splice", [
            v(1),
            v(0),
            merge([
              obj([]),
              lookup(prop(scene, "objects"), v(0)),
              obj([("id", v("mark")), ("presentation_only", v(true))]),
            ]),
          ])
        })
        |> ignore
        let original : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "openDesign"), [
            call(global_value("JSON"), "stringify", [scene]),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(prop(prop(api_bindings, "dependency_8"), "activeSource"), [
                prop(original, "state"),
              ]),
              scene,
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(original, "state"), "ids"), "length"),
            v(2),
          ])
        })
        |> ignore
        let first : V = lookup(
          prop(prop(prop(original, "state"), "request"), "parts"),
          v(0),
        )
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(
                invoke(prop(prop(api_bindings, "dependency_7"), "parameters"), [
                  prop(original, "state"),
                  first,
                ]),
                v(0),
              ),
              "label",
            ),
            v("Box · Width"),
          ])
        })
        |> ignore
        let next : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "revise"), [
            original,
            sequence([
              obj([
                ("kind", v("move")),
                ("id", v("i1")),
                ("field", v("z")),
                ("value", v(100)),
              ]),
              obj([
                ("kind", v("parameter")),
                ("id", v("i1")),
                ("field", v(0)),
                ("value", v(1250)),
              ]),
              obj([
                ("kind", v("reorder")),
                ("id", v("i1")),
                ("field", v("position")),
                ("value", v(1)),
              ]),
            ]),
            prop(prop(original, "log"), "head"),
          ])
        })
        let current_value : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "activeSource"), [
            prop(next, "state"),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(prop(current_value, "objects"), v(1)),
              lookup(prop(scene, "objects"), v(1)),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(
                prop(lookup(prop(current_value, "objects"), v(2)), "shape"),
                v(1),
              ),
              "z",
            ),
            v(100),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            lookup(
              lookup(
                prop(lookup(prop(current_value, "objects"), v(2)), "shape"),
                v(2),
              ),
              v(1),
            ),
            v(1250),
          ])
        })
        |> ignore
        let p : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "project"), [
            prop(next, "state"),
            absent,
            v(fn(__value : V, input : V) -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_6"), "nativeDesignReview"),
                [workspace, prop(input, "source")],
              )
            }),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(call(prop(p, "world"), "get", [v("i1")]), "local"),
              "file",
            ),
            v("part-2.stl"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(prop(p, "files"), "has", [v("part-1.stl")]),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(prop(p, "files"), "has", [v("render.png")]),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(prop(p, "files"), "has", [v("native-evidence.json")]),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(p, "scene"), "parts"), "length"),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(
              global_value("Math"),
              "min",
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(
                      prop(call(prop(p, "world"), "get", [v("i1")]), "vertices"),
                      "map",
                      [v(fn(v_value : V) -> V { return lookup(v_value, v(2)) })],
                    ),
                  ]),
                ),
              ]).cast(),
            ),
            v(100),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_7"), "restore"), [next])
          }),
          original,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_1"), "readdir"), [
              workspace,
            ])
          }),
          sequence([]),
        ])
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
