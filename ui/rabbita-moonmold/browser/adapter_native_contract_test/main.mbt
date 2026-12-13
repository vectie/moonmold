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
  same,
  obj,
  merge,
  sequence,
  entries,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
let root : Ref[V] = Ref(undef())

///|
let request : Ref[V] = Ref(undef())

///|
let plan : Ref[V] = Ref(undef())

///|
let mutate : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    root.val = @host.checked(() => {
      make(global_value("URL"), [
        v("../fixtures/"),
        prop(prop(api_bindings, "meta"), "url"),
      ])
    })
    request.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          make(global_value("URL"), [v("primitive-flow-request.json"), root.val]),
        ])
      }),
    ])
    plan.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          make(global_value("URL"), [v("primitive-pair.json"), root.val]),
        ])
      }),
    ])
    mutate.val = v(fn(base : V, fn_value : V) -> V {
      let value : V = invoke(global_value("structuredClone"), [base])
      invoke(fn_value, [value]) |> ignore
      return value
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v("exact version, schemas and least digital authority are required"),
        v(fn() -> V {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_3"),
                  "validateNativeRequest",
                ),
                [request.val],
              ),
              "operation",
            ),
            v("native-building"),
          ])
          |> ignore
          for
            fn_value in entries(
              sequence([
                v(fn(r : V) -> V {
                  return put(r, "operation", v("live-building"))
                }),
                v(fn(r : V) -> V {
                  return put(
                    r,
                    "operation",
                    v("moonmold/primitive.build@0.2.0"),
                  )
                }),
                v(fn(r : V) -> V {
                  return put(
                    r,
                    "operation",
                    v("moonmold/spatial.operation.execute@0.2.0"),
                  )
                }),
                v(fn(r : V) -> V {
                  return put(r, "requested_authority", v("physical-effect"))
                }),
                v(fn(r : V) -> V {
                  return put(r, "requested_authority", v("observe"))
                }),
                v(fn(r : V) -> V {
                  return put(r, "required_claim", v("physical-effect"))
                }),
                v(fn(r : V) -> V {
                  return call(prop(r, "output_contracts"), "push", [v("extra")])
                }),
                v(fn(r : V) -> V {
                  return put(
                    r,
                    "input_contracts",
                    sequence([v("wrong-input-contract")]),
                  )
                }),
                v(fn(r : V) -> V { return put(r, "run_id", v("../escape")) }),
                v(fn(r : V) -> V { return put(r, "attempt_id", v("bad/name")) }),
                v(fn(r : V) -> V {
                  return put(r, "input_digest", v("sha256:fake"))
                }),
                v(fn(r : V) -> V { return put(r, "timeout_ms", v(120001)) }),
                v(fn(r : V) -> V {
                  return put(r, "created_at", v("2026-02-31T00:00:00Z"))
                }),
                v(fn(r : V) -> V { return put(r, "python", v("print(1)")) }),
                v(fn(r : V) -> V {
                  return call(prop(r, "input_artifacts"), "push", [
                    v("inputs/other.json"),
                  ])
                }),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_3"),
                      "validateNativeRequest",
                    ),
                    [invoke(mutate.val, [request.val, fn_value])],
                  )
                }),
              ],
            )
            |> ignore
          }
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "bounded exact primitive plan preserves explicit unknowns and excludes richer intent",
        ),
        v(fn() -> V {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            invoke(
              prop(prop(api_bindings, "dependency_3"), "validatePrimitivePlan"),
              [plan.val],
            ),
            plan.val,
          ])
          |> ignore
          for
            fn_value in entries(
              sequence([
                v(fn(p : V) -> V { return put(p, "units", v("m")) }),
                v(fn(p : V) -> V { return put(p, "coordinateFrame", v("y-up")) }),
                v(fn(p : V) -> V { return put(p, "unknowns", sequence([])) }),
                v(fn(p : V) -> V {
                  return put(
                    lookup(prop(p, "components"), v(0)),
                    "kind",
                    v("arch"),
                  )
                }),
                v(fn(p : V) -> V {
                  return put(
                    prop(lookup(prop(p, "components"), v(0)), "dimensions"),
                    "widthMm",
                    v(-1.0),
                  )
                }),
                v(fn(p : V) -> V {
                  return put(
                    prop(lookup(prop(p, "components"), v(0)), "dimensions"),
                    "widthMm",
                    v(1000001),
                  )
                }),
                v(fn(p : V) -> V {
                  return put(
                    prop(lookup(prop(p, "components"), v(0)), "position"),
                    "xMm",
                    global_value("Infinity"),
                  )
                }),
                v(fn(p : V) -> V {
                  return put(
                    prop(lookup(prop(p, "components"), v(1)), "dimensions"),
                    "sides",
                    v(257),
                  )
                }),
                v(fn(p : V) -> V {
                  return put(
                    lookup(prop(p, "components"), v(1)),
                    "id",
                    prop(lookup(prop(p, "components"), v(0)), "id"),
                  )
                }),
                v(fn(p : V) -> V {
                  return put(
                    lookup(prop(p, "components"), v(0)),
                    "pythonScript",
                    v("malicious"),
                  )
                }),
                v(fn(p : V) -> V {
                  return put(
                    p,
                    "referenceBundle",
                    obj([("imageRef", v("https://example.invalid"))]),
                  )
                }),
                v(fn(p : V) -> V {
                  return put(
                    p,
                    "referenceProvenance",
                    sequence([obj([("source", v("https://example.invalid"))])]),
                  )
                }),
                v(fn(p : V) -> V {
                  return put(
                    p,
                    "components",
                    call(invoke(global_value("Array"), [v(33)]), "fill", [
                      lookup(prop(p, "components"), v(0)),
                    ]),
                  )
                }),
                v(fn(p : V) -> V {
                  return put(
                    p,
                    "components",
                    sequence([lookup(prop(p, "components"), v(0))]),
                  )
                }),
                v(fn(p : V) -> V { return put(p, "physical_effects", v(true)) }),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_3"),
                      "validatePrimitivePlan",
                    ),
                    [invoke(mutate.val, [plan.val, fn_value])],
                  )
                }),
              ],
            )
            |> ignore
          }
          undef()
        }),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v("semantic operations remain available through the governed pack"),
        v(fn() -> V {
          promise(() => {
            let original : V = call(global_value("JSON"), "parse", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  make(global_value("URL"), [
                    v("../pack.json"),
                    prop(prop(api_bindings, "meta"), "url"),
                  ]),
                ])
              }),
            ])
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(prop(original, "tools"), "some", [
                  v(fn(x : V) -> V {
                    return v(
                      same(prop(x, "id"), v("spatial.operation.execute")),
                    )
                  }),
                ]),
              ])
            })
            |> ignore
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    obj([])
  })
}
