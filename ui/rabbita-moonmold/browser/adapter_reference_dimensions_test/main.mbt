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
  without,
  merge,
  sequence,
  entries,
  spread,
  coalesce,
  then_value,
  default_value,
  wait,
  promise,
  wrap_async,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let fixture : Ref[V] = Ref(undef())

///|
let seed : Ref[V] = Ref(undef())

///|
let example : Ref[V] = Ref(undef())

///|
let example_set : Ref[V] = Ref(undef())

///|
let copy : Ref[V] = Ref(undef())

///|
let endpoint : Ref[V] = Ref(undef())

///|
let pair : Ref[V] = Ref(undef())

///|
fn request(arg_0 : V, arg_1 : V) -> V {
  let layout : V = default_value(arg_0, () => seed.val)
  let dimensions : V = default_value(arg_1, () => {
    sequence([invoke(pair.val, [v("Diagonal")])])
  })
  let c : V = invoke(
    prop(prop(api_bindings, "dependency_9"), "composeReferenceLayout"),
    [layout],
  )
  return obj([
    ("layout", invoke(copy.val, [layout])),
    (
      "dimensions",
      obj([
        (
          "contract_id",
          prop(prop(api_bindings, "dependency_8"), "DIMENSIONS_CONTRACT"),
        ),
        ("expected_layout_sha256", prop(c, "layout_sha256")),
        ("expected_geometry_sha256", prop(c, "geometry_sha256")),
        ("dimensions", dimensions),
      ]),
    ),
  ])
}

///|
let unxml : Ref[V] = Ref(undef())

///|
let metadata : Ref[V] = Ref(undef())

///|
let sha : Ref[V] = Ref(undef())

///|
let close : Ref[V] = Ref(undef())

///|
fn server_for(t : V) -> V {
  promise(() => {
    let dir : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_7"), "default"), "join", [
          invoke(prop(prop(api_bindings, "dependency_6"), "tmpdir"), []),
          v("dimensions-http-"),
        ]),
      ])
    })
    let server : V = @host.checked(() => {
      invoke(
        prop(prop(api_bindings, "dependency_12"), "createOperatorServer"),
        [obj([("workspaceRoot", dir)])],
      )
    })
    wait(() => {
      make(global_value("Promise"), [
        v(fn(resolve : V, reject : V) -> V {
          call(server, "once", [v("error"), reject]) |> ignore
          call(server, "listen", [v(0), v("127.0.0.1"), resolve]) |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(t, "after", [
        v(fn() -> V {
          return make(global_value("Promise"), [
            v(fn(resolve : V) -> V { return call(server, "close", [resolve]) }),
          ])
        }),
      ])
    })
    |> ignore
    return @host.checked(() => {
      v("http://127.0.0.1:" + string(prop(call(server, "address", []), "port")))
    })
  })
}

///|
fn ui_harness() -> V {
  promise(() => {
    let html : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
        make(global_value("URL"), [
          v("../ui/reference-layout/index.html"),
          prop(prop(api_bindings, "meta"), "url"),
        ]),
        v("utf8"),
      ])
    })
    let elements : V = @host.checked(() => make(global_value("Map"), []))
    let blobs : V = @host.checked(() => make(global_value("Map"), []))
    let revoked : V = sequence([])
    let calls : V = sequence([])
    let mut serial : V = v(0)
    let mut fail : V = v(false)
    let mut mismatch : V = v(false)
    let mut pending : V = absent
    fn el(id : V) -> V {
      if truthy(v(!truthy(call(elements, "has", [id])))) {
        call(elements, "set", [
          id,
          obj([
            ("value", v("0")),
            ("checked", v(false)),
            ("disabled", v(false)),
            ("children", sequence([])),
            ("textContent", v("")),
            ("handlers", obj([])),
            (
              "addEventListener",
              @host.wrap_method(fn(receiver : V, args_list : V) -> V {
                let type_value : V = @host.prop(args_list, "0")
                let fn_value : V = @host.prop(args_list, "1")
                put(prop(receiver, "handlers"), string(type_value), fn_value)
                |> ignore
                undef()
              }),
            ),
            (
              "replaceChildren",
              @host.wrap_method(fn(receiver : V, _args_list : V) -> V {
                put(receiver, "children", sequence([])) |> ignore
                undef()
              }),
            ),
            (
              "append",
              @host.wrap_method(fn(receiver : V, args_list : V) -> V {
                let children : V = @host.call(args_list, "slice", [@host.v(0)])
                call(
                  prop(receiver, "children"),
                  "push",
                  spread([v(call(global_value("Array"), "from", [children]))]).cast(),
                )
                |> ignore
                undef()
              }),
            ),
          ]),
        ])
        |> ignore
      }
      return call(elements, "get", [id])
    }
    @host.checked(() => {
      put(
        el(v("preview")),
        "getContext",
        v(fn() -> V {
          return obj([
            ("clearRect", v(fn() -> V { undef() })),
            ("beginPath", v(fn() -> V { undef() })),
            ("moveTo", v(fn() -> V { undef() })),
            ("lineTo", v(fn() -> V { undef() })),
            ("stroke", v(fn() -> V { undef() })),
            ("fillText", v(fn() -> V { undef() })),
          ])
        }),
      )
    })
    |> ignore
    @host.checked(() => put(el(v("preview")), "width", v(1000))) |> ignore
    @host.checked(() => put(el(v("preview")), "height", v(400))) |> ignore
    let context : V = obj([
      (
        "document",
        obj([
          ("getElementById", v(el)),
          ("createElement", v(fn() -> V { return obj([]) })),
          (
            "createTextNode",
            v(fn(text : V) -> V { return obj([("textContent", text)]) }),
          ),
        ]),
      ),
      ("Blob", global_value("Blob")),
      ("TextDecoder", global_value("TextDecoder")),
      (
        "URL",
        obj([
          (
            "createObjectURL",
            v(fn(blob : V) -> V {
              let url : V = v(
                "blob:" +
                string(
                  {
                    serial = combine(serial, v(1))
                    serial
                  },
                ),
              )
              call(blobs, "set", [url, blob]) |> ignore
              return url
            }),
          ),
          (
            "revokeObjectURL",
            v(fn(url : V) -> V {
              call(revoked, "push", [url]) |> ignore
              undef()
            }),
          ),
        ]),
      ),
      (
        "fetch",
        v(fn(url : V, options : V) -> V {
          promise(() => {
            let input : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [prop(options, "body")])
            })
            @host.checked(() => {
              call(calls, "push", [obj([("url", url), ("input", input)])])
            })
            |> ignore
            if truthy(pending) {
              wait(() => {
                make(global_value("Promise"), [
                  v(fn(resolve : V) -> V {
                    ({
                      pending = resolve
                      pending
                    })
                    |> ignore
                    undef()
                  }),
                ])
              })
              |> ignore
            }
            if truthy(fail) {
              return obj([
                ("ok", v(false)),
                (
                  "json",
                  v(fn() -> V {
                    promise(() => {
                      return obj([("message", v("Injected failure"))])
                    })
                  }),
                ),
              ])
            }
            let attempted = wrap_async(() => {
              let mut result_value : V = @host.checked(() => {
                if truthy(call(url, "endsWith", [v("/dimension-drawing")])) {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "drawReferenceDimensions",
                    ),
                    [input],
                  )
                } else if truthy(call(url, "endsWith", [v("/measure")])) {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_11"),
                      "measureReferenceLayout",
                    ),
                    [input],
                  )
                } else {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "composeReferenceLayout",
                    ),
                    [input],
                  )
                }
              })
              if truthy(
                  @host.checked(() => {
                    then_value(mismatch, () => {
                      call(url, "endsWith", [v("/dimension-drawing")])
                    })
                  }),
                ) {
                @host.checked(() => {
                  result_value = merge([
                    obj([]),
                    result_value,
                    obj([("layout_sha256", call(v("0"), "repeat", [v(64)]))]),
                  ])
                  result_value
                })
                |> ignore
              }
              return obj([
                ("ok", v(true)),
                (
                  "json",
                  v(fn() -> V { promise(() => { return result_value }) }),
                ),
              ])
            })
            match attempted {
              Ok(value) => return value
              Err(thrown) => {
                let error_value = thrown
                return obj([
                  ("ok", v(false)),
                  (
                    "json",
                    v(fn() -> V {
                      promise(() => {
                        return obj([("message", prop(error_value, "message"))])
                      })
                    }),
                  ),
                ])
              }
            }
          })
        }),
      ),
    ])
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "runInNewContext"), [
        lookup(
          call(html, "match", [
            make(global_value("RegExp"), [
              v("<script type=\"module\">([\\s\\S]*?)<\\/script>"),
              v(""),
            ]),
          ]),
          v(1),
        ),
        context,
      ])
    })
    |> ignore
    let fire : V = v(fn(id : V, arg_1 : V) -> V {
      let type_value : V = default_value(arg_1, () => v("click"))
      return call(prop(el(id), "handlers"), string(type_value), [
        obj([("preventDefault", v(fn() -> V { undef() }))]),
      ])
    })
    let load : V = v(fn(arg_0 : V) -> V {
      promise(() => {
        let layout : V = default_value(arg_0, () => seed.val)
        @host.checked(() => {
          put(
            el(v("layout-file")),
            "files",
            sequence([
              obj([
                ("size", v(1000)),
                (
                  "text",
                  v(fn() -> V {
                    promise(() => {
                      return @host.checked(() => {
                        call(global_value("JSON"), "stringify", [layout])
                      })
                    })
                  }),
                ),
              ]),
            ]),
          )
        })
        |> ignore
        wait(() => invoke(fire, [v("load-form"), v("submit")])) |> ignore
        undef()
      })
    })
    let measure : V = v(fn(arg_0 : V) -> V {
      promise(() => {
        let bi : V = default_value(arg_0, () => v("1"))
        for side in entries(sequence([v("a"), v("b")])) {
          @host.checked(() => {
            put(
              el(v("measure-" + string(side) + "-instance")),
              "value",
              v("triangle"),
            )
          })
          |> ignore
          wait(() => {
            invoke(fire, [
              v("measure-" + string(side) + "-instance"),
              v("change"),
            ])
          })
          |> ignore
          @host.checked(() => {
            put(
              el(v("measure-" + string(side) + "-vertex")),
              "value",
              if truthy(v(same(side, v("a")))) {
                v("0")
              } else {
                bi
              },
            )
          })
          |> ignore
          wait(() => {
            invoke(fire, [v("measure-" + string(side) + "-vertex"), v("input")])
          })
          |> ignore
        }
        wait(() => invoke(fire, [v("measure-form"), v("submit")])) |> ignore
        undef()
      })
    })
    let named : V = v(fn(name : V) -> V {
      promise(() => {
        @host.checked(() => put(el(v("dimension-name")), "value", name))
        |> ignore
        wait(() => invoke(fire, [v("dimension-add")])) |> ignore
        undef()
      })
    })
    let saved : V = v(fn() -> V {
      promise(() => {
        return call(global_value("JSON"), "parse", [
          wait(() => {
            call(
              call(blobs, "get", [
                prop(
                  lookup(prop(el(v("dimension-save")), "children"), v(0)),
                  "href",
                ),
              ]),
              "text",
              [],
            )
          }),
        ])
      })
    })
    return @host.checked(() => {
      obj([
        ("el", v(el)),
        ("blobs", blobs),
        ("revoked", revoked),
        ("calls", calls),
        ("fire", fire),
        ("load", load),
        ("measure", measure),
        ("named", named),
        ("saved", saved),
        ("context", context),
        (
          "fail",
          v(fn(value : V) -> V {
            ({
              fail = value
              fail
            })
            |> ignore
            undef()
          }),
        ),
        (
          "mismatch",
          v(fn(value : V) -> V {
            ({
              mismatch = value
              mismatch
            })
            |> ignore
            undef()
          }),
        ),
        (
          "hold",
          v(fn() -> V {
            ({
              pending = v(true)
              pending
            })
            |> ignore
            undef()
          }),
        ),
        (
          "release",
          v(fn() -> V {
            let resolve : V = pending
            ({
              pending = absent
              pending
            })
            |> ignore
            invoke(resolve, []) |> ignore
            undef()
          }),
        ),
      ])
    })
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    fixture.val = v(fn(name : V) -> V {
      return make(global_value("URL"), [
        v("../fixtures/" + string(name)),
        prop(prop(api_bindings, "meta"), "url"),
      ])
    })
    seed.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          invoke(fixture.val, [v("reference-measurement.layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    example.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          invoke(fixture.val, [v("reference-drawing.layout.json")]),
          v("utf8"),
        ])
      }),
    ])
    example_set.val = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          invoke(fixture.val, [v("reference-drawing.dimensions.json")]),
          v("utf8"),
        ])
      }),
    ])
    copy.val = v(fn(value : V) -> V {
      return invoke(global_value("structuredClone"), [value])
    })
    endpoint.val = v(fn(instance_id : V, vertex_index : V) -> V {
      return obj([("instance_id", instance_id), ("vertex_index", vertex_index)])
    })
    pair.val = v(fn(name : V, arg_1 : V, arg_2 : V) -> V {
      let a : V = default_value(arg_1, () => {
        invoke(endpoint.val, [v("triangle"), v(0)])
      })
      let b : V = default_value(arg_2, () => {
        invoke(endpoint.val, [v("triangle"), v(1)])
      })
      return obj([("name", name), ("endpoint_a", a), ("endpoint_b", b)])
    })
    unxml.val = v(fn(text : V) -> V {
      return call(
        call(
          call(
            call(
              call(text, "replaceAll", [v("&quot;"), v("\"")]),
              "replaceAll",
              [v("&apos;"), v("'")],
            ),
            "replaceAll",
            [v("&gt;"), v(">")],
          ),
          "replaceAll",
          [v("&lt;"), v("<")],
        ),
        "replaceAll",
        [v("&amp;"), v("&")],
      )
    })
    metadata.val = v(fn(svg : V) -> V {
      return call(global_value("JSON"), "parse", [
        invoke(unxml.val, [
          lookup(
            call(svg, "match", [
              make(global_value("RegExp"), [
                v("<metadata>([\\s\\S]*?)<\\/metadata>"),
                v(""),
              ]),
            ]),
            v(1),
          ),
        ]),
      ])
    })
    sha.val = v(fn(bytes : V) -> V {
      return call(
        call(
          invoke(prop(prop(api_bindings, "dependency_4"), "createHash"), [
            v("sha256"),
          ]),
          "update",
          [bytes],
        ),
        "digest",
        [v("hex")],
      )
    })
    close.val = v(fn(a : V, b : V) -> V {
      return call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
        v(
          number(call(global_value("Math"), "abs", [v(number(a) - number(b))])) <
          1.0e-8,
        ),
        v(string(a) + " != " + string(b)),
      ])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "named literal 3–4–5 and cross-instance 13 mm dimensions coexist with exact metadata and sources",
        ),
        v(fn() -> V {
          let input : V = request(
            seed.val,
            sequence([
              invoke(pair.val, [v("Diagonal")]),
              invoke(pair.val, [
                v("Lift"),
                invoke(endpoint.val, [v("triangle"), v(0)]),
                invoke(endpoint.val, [v("translated"), v(0)]),
              ]),
              invoke(pair.val, [
                v("Reverse"),
                invoke(endpoint.val, [v("triangle"), v(1)]),
                invoke(endpoint.val, [v("triangle"), v(0)]),
              ]),
              invoke(pair.val, [
                v("Same point"),
                invoke(endpoint.val, [v("triangle"), v(0)]),
                invoke(endpoint.val, [v("triangle"), v(0)]),
              ]),
            ]),
          )
          let before : V = invoke(copy.val, [input])
          let sheet : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "drawReferenceDimensions"),
            [input],
          )
          let group_2427 : V = sheet
          let exports : V = prop(group_2427, "exports")
          let report : V = without(group_2427, ["exports"])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [input, before],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(sheet, "dimensions"), "map", [
                v(fn(d : V) -> V { return prop(d, "distance_mm") }),
              ]),
              sequence([v(5), v(13), v(5), v(0)]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                lookup(prop(sheet, "dimensions"), v(2)),
                "delta_b_minus_a_mm",
              ),
              obj([("x", v(-3.0)), ("y", v(-4.0)), ("z", v(0))]),
            ],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [invoke(metadata.val, [prop(exports, "svg")]), report],
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(global_value("JSON"), "parse", [prop(exports, "dimensions")]),
              prop(input, "dimensions"),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(lookup(prop(sheet, "dimensions"), v(0)), "endpoint_a"),
              "source_sha256",
            ),
            invoke(sha.val, [
              prop(
                prop(lookup(prop(seed.val, "instances"), v(0)), "source"),
                "text",
              ),
            ]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(sheet, "physical_authority"),
            v(false),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(exports, "svg"),
            make(global_value("RegExp"), [v("true 3D distance"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(exports, "svg"),
            make(global_value("RegExp"), [v("no Blender execution"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              coalesce(
                call(prop(exports, "svg"), "match", [
                  make(global_value("RegExp"), [
                    v("data-named-dimension=\"D1\""),
                    v("g"),
                  ]),
                ]),
                () => sequence([]),
              ),
              "length",
            ),
            v(3),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              coalesce(
                call(prop(exports, "svg"), "match", [
                  make(global_value("RegExp"), [
                    v("data-dimension-row="),
                    v("g"),
                  ]),
                ]),
                () => sequence([]),
              ),
              "length",
            ),
            v(4),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(exports, "svg"),
            make(global_value("RegExp"), [
              v("D1. Diagonal · 3D distance 5 mm"),
              v(""),
            ]),
          ])
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "doesNotMatch",
            [
              prop(exports, "svg"),
              make(global_value("RegExp"), [v("NaN|Infinity"), v("")]),
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v("zero projected length stays distinct from nonzero true 3D distance"),
        v(fn() -> V {
          let layout : V = invoke(copy.val, [seed.val])
          put(
            lookup(prop(layout, "instances"), v(1)),
            "transform",
            obj([("translation_mm", sequence([v(0), v(0), v(12)]))]),
          )
          |> ignore
          let sheet : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "drawReferenceDimensions"),
            [
              request(
                layout,
                sequence([
                  invoke(pair.val, [
                    v("Vertical"),
                    invoke(endpoint.val, [v("triangle"), v(0)]),
                    invoke(endpoint.val, [v("translated"), v(0)]),
                  ]),
                ]),
              ),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(lookup(prop(sheet, "dimensions"), v(0)), "distance_mm"),
            v(12),
          ])
          |> ignore
          let top : V = lookup(
            call(
              lookup(
                call(prop(prop(sheet, "exports"), "svg"), "split", [
                  v("<g id=\"view-top\""),
                ]),
                v(1),
              ),
              "split",
              [v("<g id=\"view-front\"")],
            ),
            v(0),
          )
          let line : V = call(top, "match", [
            make(global_value("RegExp"), [
              v(
                "data-named-dimension=\"D1\"[\\s\\S]*?<path d=\"M([^L]+)L([^\"]+)\"",
              ),
              v(""),
            ]),
          ])
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            lookup(line, v(1)),
            lookup(line, v(2)),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(sheet, "named_dimension_policy"),
            make(global_value("RegExp"), [v("may collapse or overlap"), v("")]),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "mixed units, rotation, grounding, selected OBJ provenance and binary imports use placed source coordinates",
        ),
        v(fn() -> V {
          promise(() => {
            for
              element_4075 in entries(
                sequence([
                  sequence([v("mm"), v(1)]),
                  sequence([v("cm"), v(10)]),
                  sequence([v("m"), v(1000)]),
                  sequence([v("in"), v(25.4)]),
                ]),
              ) {
              let group_4075 : V = element_4075
              let units : V = opt(group_4075, "0")
              let multiplier : V = opt(group_4075, "1")
              let layout : V = @host.checked(() => invoke(copy.val, [seed.val]))
              @host.checked(() => {
                put(
                  layout,
                  "instances",
                  sequence([lookup(prop(layout, "instances"), v(0))]),
                )
              })
              |> ignore
              @host.checked(() => {
                put(
                  prop(lookup(prop(layout, "instances"), v(0)), "source"),
                  "units",
                  units,
                )
              })
              |> ignore
              @host.checked(() => {
                put(
                  lookup(prop(layout, "instances"), v(0)),
                  "transform",
                  obj([
                    ("scale", v(2)),
                    ("rotation_deg", sequence([v(30), v(60), v(90)])),
                    ("center_and_ground", v(true)),
                    ("translation_mm", sequence([v(10), v(-20.0), v(30)])),
                  ]),
                )
              })
              |> ignore
              let sheet : V = @host.checked(() => {
                invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "drawReferenceDimensions",
                  ),
                  [request(layout, undef())],
                )
              })
              @host.checked(() => {
                invoke(close.val, [
                  prop(lookup(prop(sheet, "dimensions"), v(0)), "distance_mm"),
                  v(10.0 * number(multiplier)),
                ])
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      prop(
                        lookup(prop(sheet, "dimensions"), v(0)),
                        "endpoint_a",
                      ),
                      "source_units",
                    ),
                    units,
                  ],
                )
              })
              |> ignore
            }
            let selected : V = call(global_value("JSON"), "parse", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  invoke(fixture.val, [v("reference-alignment.layout.json")]),
                  v("utf8"),
                ])
              }),
            ])
            let a : V = @host.checked(() => {
              invoke(endpoint.val, [v("panel"), v(0)])
            })
            let b : V = @host.checked(() => {
              invoke(endpoint.val, [v("panel"), v(2)])
            })
            let input : V = @host.checked(() => {
              request(
                selected,
                sequence([invoke(pair.val, [v("Panel"), a, b])]),
              )
            })
            let actual : V = @host.checked(() => {
              lookup(
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "drawReferenceDimensions",
                    ),
                    [input],
                  ),
                  "dimensions",
                ),
                v(0),
              )
            })
            let single : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_11"),
                  "measureReferenceLayout",
                ),
                [
                  obj([
                    ("layout", selected),
                    ("endpoint_a", a),
                    ("endpoint_b", b),
                    (
                      "expected_layout_sha256",
                      prop(prop(input, "dimensions"), "expected_layout_sha256"),
                    ),
                    (
                      "expected_geometry_sha256",
                      prop(
                        prop(input, "dimensions"),
                        "expected_geometry_sha256",
                      ),
                    ),
                  ]),
                ],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [prop(actual, "endpoint_a"), prop(single, "endpoint_a")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [prop(actual, "endpoint_b"), prop(single, "endpoint_b")],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  prop(
                    prop(prop(actual, "endpoint_a"), "selection"),
                    "part_ids",
                  ),
                  sequence([v("object-1")]),
                ],
              )
            })
            |> ignore
            let binary : V = @host.checked(() => invoke(copy.val, [seed.val]))
            put(
              binary,
              "instances",
              sequence([
                obj([
                  ("id", v("triangle")),
                  (
                    "source",
                    obj([
                      ("input_format", v("stl")),
                      ("units", v("in")),
                      (
                        "data_base64",
                        call(
                          wait(() => {
                            invoke(
                              prop(
                                prop(api_bindings, "dependency_2"),
                                "readFile",
                              ),
                              [
                                invoke(fixture.val, [
                                  v("reference-tetrahedron-binary.stl"),
                                ]),
                              ],
                            )
                          }),
                          "toString",
                          [v("base64")],
                        ),
                      ),
                    ]),
                  ),
                ]),
              ]),
            )
            |> ignore
            let measured : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "drawReferenceDimensions",
                ),
                [request(binary, undef())],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(
                      lookup(prop(measured, "dimensions"), v(0)),
                      "endpoint_a",
                    ),
                    "source_encoding",
                  ),
                  v("binary"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              invoke(close.val, [
                prop(lookup(prop(measured, "dimensions"), v(0)), "distance_mm"),
                v(76.2),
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
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "deterministic companion reopen, reordered keys and changed names preserve geometry but update set identity",
        ),
        v(fn() -> V {
          let first : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "drawReferenceDimensions"),
            [obj([("layout", example.val), ("dimensions", example_set.val)])],
          )
          let reopened : V = call(global_value("JSON"), "parse", [
            prop(
              prop(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_9"),
                    "composeReferenceLayout",
                  ),
                  [example.val],
                ),
                "exports",
              ),
              "layout",
            ),
          ])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "drawReferenceDimensions",
                ),
                [
                  obj([
                    ("layout", reopened),
                    (
                      "dimensions",
                      call(global_value("JSON"), "parse", [
                        prop(prop(first, "exports"), "dimensions"),
                      ]),
                    ),
                  ]),
                ],
              ),
              first,
            ],
          )
          |> ignore
          let input : V = obj([
            ("layout", reopened),
            ("dimensions", invoke(copy.val, [example_set.val])),
          ])
          put(
            lookup(prop(prop(input, "dimensions"), "dimensions"), v(0)),
            "name",
            v("Renamed base"),
          )
          |> ignore
          let next : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "drawReferenceDimensions"),
            [input],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [
              prop(next, "dimension_set_sha256"),
              prop(first, "dimension_set_sha256"),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(next, "layout_sha256"),
            prop(first, "layout_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(next, "geometry_sha256"),
            prop(first, "geometry_sha256"),
          ])
          |> ignore
          let reordered : V = obj([
            (
              "dimensions",
              sequence(
                spread([
                  v(
                    call(global_value("Array"), "from", [
                      prop(example_set.val, "dimensions"),
                    ]),
                  ),
                ]).cast(),
              ),
            ),
            (
              "expected_geometry_sha256",
              prop(example_set.val, "expected_geometry_sha256"),
            ),
            (
              "expected_layout_sha256",
              prop(example_set.val, "expected_layout_sha256"),
            ),
            ("contract_id", prop(example_set.val, "contract_id")),
          ])
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "drawReferenceDimensions",
                ),
                [obj([("layout", example.val), ("dimensions", reordered)])],
              ),
              first,
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            invoke(sha.val, [
              prop(
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_10"),
                      "drawReferenceLayout",
                    ),
                    [example.val],
                  ),
                  "exports",
                ),
                "svg",
              ),
            ]),
            v(
              "199c1ee8fc6251150cebe62521b938e0aaab90da932c342bdcc0dc9ddef34262",
            ),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "source-only comments, placement, order, selection and hash tampering all reject stale sets",
        ),
        v(fn() -> V {
          for
            mutate in entries(
              sequence([
                v(fn(input : V) -> V {
                  return put(
                    prop(
                      lookup(prop(prop(input, "layout"), "instances"), v(0)),
                      "source",
                    ),
                    "text",
                    combine(
                      prop(
                        prop(
                          lookup(prop(prop(input, "layout"), "instances"), v(0)),
                          "source",
                        ),
                        "text",
                      ),
                      v("# comment\n"),
                    ),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    prop(
                      lookup(prop(prop(input, "layout"), "instances"), v(0)),
                      "source",
                    ),
                    "units",
                    v("cm"),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    lookup(prop(prop(input, "layout"), "instances"), v(0)),
                    "transform",
                    obj([("scale", v(2))]),
                  )
                }),
                v(fn(input : V) -> V {
                  return call(
                    prop(prop(input, "layout"), "instances"),
                    "reverse",
                    [],
                  )
                }),
                v(fn(input : V) -> V {
                  return put(prop(input, "layout"), "name", v("renamed"))
                }),
                v(fn(input : V) -> V {
                  return put(
                    prop(input, "dimensions"),
                    "expected_layout_sha256",
                    call(v("0"), "repeat", [v(64)]),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    prop(input, "dimensions"),
                    "expected_geometry_sha256",
                    call(v("0"), "repeat", [v(64)]),
                  )
                }),
              ]),
            ) {
            let input : V = request(undef(), undef())
            invoke(mutate, [input]) |> ignore
            let before : V = invoke(copy.val, [input])
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "drawReferenceDimensions",
                    ),
                    [input],
                  )
                }),
                make(global_value("RegExp"), [v("Stale dimension set"), v("")]),
              ],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [input, before],
            )
            |> ignore
          }
          let input : V = request(undef(), undef())
          put(
            prop(
              lookup(prop(prop(input, "layout"), "instances"), v(0)),
              "source",
            ),
            "text",
            combine(
              prop(
                prop(
                  lookup(prop(prop(input, "layout"), "instances"), v(0)),
                  "source",
                ),
                "text",
              ),
              v("# comment\n"),
            ),
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              invoke(
                prop(
                  prop(api_bindings, "dependency_9"),
                  "composeReferenceLayout",
                ),
                [prop(input, "layout")],
              ),
              "geometry_sha256",
            ),
            prop(prop(input, "dimensions"), "expected_geometry_sha256"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "drawReferenceDimensions",
                ),
                [input],
              )
            }),
            make(global_value("RegExp"), [v("Stale dimension set"), v("")]),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "strict bounded companions reject stored values, unknown fields, names, endpoints and unsupported contracts",
        ),
        v(fn() -> V {
          for
            bad in entries(
              sequence([
                absent,
                sequence([]),
                obj([]),
                merge([
                  obj([]),
                  request(undef(), undef()),
                  obj([("extra", v(true))]),
                ]),
              ]),
            ) {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "drawReferenceDimensions",
                    ),
                    [bad],
                  )
                }),
                obj([("code", v("invalid-reference-dimensions"))]),
              ],
            )
            |> ignore
          }
          for
            mutate in entries(
              sequence([
                v(fn(input : V) -> V {
                  return put(
                    prop(input, "dimensions"),
                    "contract_id",
                    v("other"),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    prop(input, "dimensions"),
                    "dimensions",
                    sequence([]),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    prop(input, "dimensions"),
                    "dimensions",
                    call(global_value("Array"), "from", [
                      obj([("length", v(13))]),
                      v(fn(__value : V, i : V) -> V {
                        return invoke(pair.val, [v("Pair " + string(i))])
                      }),
                    ]),
                  )
                }),
                v(fn(input : V) -> V {
                  return call(
                    prop(prop(input, "dimensions"), "dimensions"),
                    "push",
                    [invoke(pair.val, [v("Diagonal")])],
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    lookup(prop(prop(input, "dimensions"), "dimensions"), v(0)),
                    "distance_mm",
                    v(777),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    prop(
                      lookup(
                        prop(prop(input, "dimensions"), "dimensions"),
                        v(0),
                      ),
                      "endpoint_a",
                    ),
                    "coordinates_mm",
                    sequence([v(0), v(0), v(0)]),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    prop(
                      lookup(
                        prop(prop(input, "dimensions"), "dimensions"),
                        v(0),
                      ),
                      "endpoint_b",
                    ),
                    "vertex_index",
                    v(99),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    prop(
                      lookup(
                        prop(prop(input, "dimensions"), "dimensions"),
                        v(0),
                      ),
                      "endpoint_b",
                    ),
                    "instance_id",
                    v("missing"),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    prop(input, "dimensions"),
                    "expected_layout_sha256",
                    v("abc"),
                  )
                }),
                v(fn(input : V) -> V {
                  return put(
                    prop(input, "dimensions"),
                    "file",
                    v("/tmp/secret"),
                  )
                }),
              ]),
            ) {
            let input : V = request(undef(), undef())
            invoke(mutate, [input]) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "drawReferenceDimensions",
                    ),
                    [input],
                  )
                }),
                obj([("code", v("invalid-reference-dimensions"))]),
              ],
            )
            |> ignore
          }
          for
            name in entries(
              sequence([
                v(""),
                v(" trailing "),
                call(v("x"), "repeat", [v(61)]),
                v("control\n"),
                v("￾"),
                v("￿"),
                @host.combine(
                  @host.v(""),
                  @host.call(@host.global_value("String"), "fromCharCode", [
                    @host.v(55296),
                  ]),
                ),
                @host.combine(
                  @host.v(""),
                  @host.call(@host.global_value("String"), "fromCharCode", [
                    @host.v(56320),
                  ]),
                ),
                absent,
                v(4),
              ]),
            ) {
            let input : V = request(
              seed.val,
              sequence([invoke(pair.val, [name])]),
            )
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "drawReferenceDimensions",
                    ),
                    [input],
                  )
                }),
                obj([("code", v("invalid-reference-dimensions"))]),
              ],
            )
            |> ignore
          }
          let maximum : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "drawReferenceDimensions"),
            [
              request(
                seed.val,
                call(global_value("Array"), "from", [
                  obj([("length", v(12))]),
                  v(fn(__value : V, i : V) -> V {
                    return invoke(pair.val, [
                      v("Pair " + string(combine(i, v(1)))),
                    ])
                  }),
                ]),
              ),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(maximum, "dimension_count"),
            v(12),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              coalesce(
                call(prop(prop(maximum, "exports"), "svg"), "match", [
                  make(global_value("RegExp"), [
                    v("data-dimension-row="),
                    v("g"),
                  ]),
                ]),
                () => sequence([]),
              ),
              "length",
            ),
            v(12),
          ])
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
        v(
          "names preserve valid supplementary Unicode but reject XML-forbidden characters before SVG generation",
        ),
        v(fn() -> V {
          let valid : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "drawReferenceDimensions"),
            [
              request(
                seed.val,
                sequence([invoke(pair.val, [v("Support 🚀")])]),
              ),
            ],
          )
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(
                prop(
                  invoke(metadata.val, [prop(prop(valid, "exports"), "svg")]),
                  "dimensions",
                ),
                v(0),
              ),
              "name",
            ),
            v("Support 🚀"),
          ])
          |> ignore
          for
            character in entries(
              sequence([
                v("￾"),
                v("￿"),
                @host.combine(
                  @host.v(""),
                  @host.call(@host.global_value("String"), "fromCharCode", [
                    @host.v(55296),
                  ]),
                ),
                @host.combine(
                  @host.v(""),
                  @host.call(@host.global_value("String"), "fromCharCode", [
                    @host.v(56320),
                  ]),
                ),
                v("\u0000"),
                v("\u001f"),
              ]),
            ) {
            let input : V = request(
              seed.val,
              sequence([
                invoke(pair.val, [v("Name " + string(character) + " end")]),
              ]),
            )
            let before : V = invoke(copy.val, [input])
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "drawReferenceDimensions",
                    ),
                    [input],
                  )
                }),
                make(global_value("RegExp"), [v("XML-compatible"), v("")]),
              ],
            )
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [input, before],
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
          "SVG escapes labels, omits source bytes and stays finite for tiny or coincident coordinates",
        ),
        v(fn() -> V {
          let input : V = request(
            seed.val,
            sequence([
              invoke(pair.val, [v("<script>alert(\"x\")</script> & test")]),
            ]),
          )
          let sheet : V = invoke(
            prop(prop(api_bindings, "dependency_8"), "drawReferenceDimensions"),
            [input],
          )
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "doesNotMatch",
            [
              prop(prop(sheet, "exports"), "svg"),
              make(global_value("RegExp"), [
                v(
                  "<script|<image|<foreignObject|\\bhref=|onload=|data_base64|\"text\":",
                ),
                v(""),
              ]),
            ],
          )
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(prop(sheet, "exports"), "svg"),
            make(global_value("RegExp"), [v("&lt;script&gt;"), v("")]),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(
                prop(
                  invoke(metadata.val, [prop(prop(sheet, "exports"), "svg")]),
                  "dimensions",
                ),
                v(0),
              ),
              "name",
            ),
            prop(
              lookup(prop(prop(input, "dimensions"), "dimensions"), v(0)),
              "name",
            ),
          ])
          |> ignore
          let layout : V = invoke(copy.val, [seed.val])
          put(
            lookup(prop(layout, "instances"), v(0)),
            "transform",
            obj([
              ("scale", v(0.000001)),
              (
                "translation_mm",
                sequence([v(999999000), v(-999999000.0), v(100)]),
              ),
            ]),
          )
          |> ignore
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "doesNotMatch",
            [
              prop(
                prop(
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "drawReferenceDimensions",
                    ),
                    [request(layout, undef())],
                  ),
                  "exports",
                ),
                "svg",
              ),
              make(global_value("RegExp"), [v("NaN|Infinity"), v("")]),
            ],
          )
          |> ignore
          undef()
        }),
      ])
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "CLI exports real SVG/report and rejects overwrite, stale companions, UTF-8, sizes and flags without output",
        ),
        v(fn() -> V {
          promise(() => {
            let dir : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
                call(
                  prop(prop(api_bindings, "dependency_7"), "default"),
                  "join",
                  [
                    invoke(prop(prop(api_bindings, "dependency_6"), "tmpdir"), []),
                    v("dimensions-cli-"),
                  ],
                ),
              ])
            })
            let cli : V = @host.checked(() => {
              prop(
                make(global_value("URL"), [
                  v("../bin/moonmold-reference-dimensions.mjs"),
                  prop(prop(api_bindings, "meta"), "url"),
                ]),
                "pathname",
              )
            })
            let layout_file : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_7"), "default"),
                "join",
                [dir, v("layout.json")],
              )
            })
            let set_file : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_7"), "default"),
                "join",
                [dir, v("set.json")],
              )
            })
            let output : V = @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_7"), "default"),
                "join",
                [dir, v("drawing.svg")],
              )
            })
            let input : V = @host.checked(() => request(undef(), undef()))
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                layout_file,
                call(global_value("JSON"), "stringify", [prop(input, "layout")]),
              ])
            })
            |> ignore
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                set_file,
                call(global_value("JSON"), "stringify", [
                  prop(input, "dimensions"),
                ]),
              ])
            })
            |> ignore
            let args : V = sequence([
              v("--input"),
              layout_file,
              v("--dimensions"),
              set_file,
            ])
            let run : V = v(fn(extra : V) -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_3"), "spawnSync"),
                [
                  prop(global_value("process"), "execPath"),
                  sequence(
                    spread([
                      sequence([cli]),
                      v(call(global_value("Array"), "from", [args])),
                      v(call(global_value("Array"), "from", [extra])),
                    ]).cast(),
                  ),
                  obj([("encoding", v("utf8"))]),
                ],
              )
            })
            let sheet : V = @host.checked(() => {
              invoke(
                prop(
                  prop(api_bindings, "dependency_8"),
                  "drawReferenceDimensions",
                ),
                [input],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(invoke(run, [sequence([])]), "stdout"),
                  prop(prop(sheet, "exports"), "svg"),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run, [sequence([v("--output"), output])]),
                    "status",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  output,
                  v("utf8"),
                ])
              }),
              prop(prop(sheet, "exports"), "svg"),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    invoke(run, [sequence([v("--output"), output])]),
                    "status",
                  ),
                  v(1),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                  output,
                  v("utf8"),
                ])
              }),
              prop(prop(sheet, "exports"), "svg"),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(global_value("JSON"), "parse", [
                    prop(
                      invoke(run, [sequence([v("--format"), v("json")])]),
                      "stdout",
                    ),
                  ]),
                  invoke(metadata.val, [prop(prop(sheet, "exports"), "svg")]),
                ],
              )
            })
            |> ignore
            for
              args in entries(
                sequence([
                  sequence([v("--format"), v("obj")]),
                  sequence([v("--input"), layout_file]),
                  sequence([v("--other"), v("value")]),
                  sequence([v("--output")]),
                ]),
              ) {
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(invoke(run, [args]), "status"), v(1)],
                )
              })
              |> ignore
            }
            for
              bad in entries(
                sequence([
                  call(global_value("Buffer"), "from", [sequence([v(255)])]),
                  v("{broken"),
                  call(v(" "), "repeat", [v(32001)]),
                  call(global_value("JSON"), "stringify", [
                    prop(
                      request(
                        seed.val,
                        sequence([invoke(pair.val, [v("Invalid ￾")])]),
                      ),
                      "dimensions",
                    ),
                  ]),
                  call(global_value("JSON"), "stringify", [
                    merge([
                      obj([]),
                      prop(input, "dimensions"),
                      obj([
                        (
                          "expected_layout_sha256",
                          call(v("0"), "repeat", [v(64)]),
                        ),
                      ]),
                    ]),
                  ]),
                ]),
              ) {
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
                  set_file, bad,
                ])
              })
              |> ignore
              let absent_value : V = @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_7"), "default"),
                  "join",
                  [dir, v("absent.svg")],
                )
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      invoke(run, [sequence([v("--output"), absent_value])]),
                      "status",
                    ),
                    v(1),
                  ],
                )
              })
              |> ignore
              wait(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "rejects",
                  [
                    invoke(prop(prop(api_bindings, "dependency_2"), "access"), [
                      absent_value,
                    ]),
                  ],
                )
              })
              |> ignore
            }
            undef()
          })
        }),
      ]
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "default"), arguments)
      })
    })
    |> ignore
    ({
      let arguments : FixedArray[V] = [
        v(
          "real HTTP returns bound SVG and companion; rejects malformed, stale and oversized requests",
        ),
        v(fn(t : V) -> V {
          promise(() => {
            let base : V = wait(() => server_for(t))
            let input : V = @host.checked(() => request(undef(), undef()))
            let post : V = v(fn(body : V) -> V {
              return invoke(global_value("fetch"), [
                combine(base, v("/api/reference-layout/dimension-drawing")),
                obj([("method", v("POST")), ("body", body)]),
              ])
            })
            let response : V = wait(() => {
              invoke(post, [call(global_value("JSON"), "stringify", [input])])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(response, "status"), v(200)],
              )
            })
            |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                wait(() => call(response, "json", [])),
                invoke(
                  prop(
                    prop(api_bindings, "dependency_8"),
                    "drawReferenceDimensions",
                  ),
                  [input],
                ),
              ],
            )
            |> ignore
            for
              body in entries(
                sequence([
                  v("{broken"),
                  call(global_value("JSON"), "stringify", [
                    request(
                      seed.val,
                      sequence([invoke(pair.val, [v("Invalid ￿")])]),
                    ),
                  ]),
                  call(global_value("JSON"), "stringify", [
                    merge([
                      obj([]),
                      input,
                      obj([
                        (
                          "dimensions",
                          merge([
                            obj([]),
                            prop(input, "dimensions"),
                            obj([
                              (
                                "expected_layout_sha256",
                                call(v("0"), "repeat", [v(64)]),
                              ),
                            ]),
                          ]),
                        ),
                      ]),
                    ]),
                  ]),
                  call(v(" "), "repeat", [v(3100001)]),
                ]),
              ) {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(wait(() => invoke(post, [body])), "status"), v(400)],
              )
              |> ignore
            }
            let html : V = {
              let pending_item = call(
                wait(() => {
                  invoke(global_value("fetch"), [
                    combine(base, v("/reference-layout")),
                  ])
                }),
                "text",
                [],
              )
              wait(() => pending_item)
            }
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  html,
                  make(global_value("RegExp"), [
                    v("Prepare named dimension sheet"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            let syntax : V = @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "spawnSync"), [
                prop(global_value("process"), "execPath"),
                sequence([v("--input-type=module"), v("--check")]),
                obj([
                  (
                    "input",
                    lookup(
                      call(html, "match", [
                        make(global_value("RegExp"), [
                          v("<script type=\"module\">([\\s\\S]*?)<\\/script>"),
                          v(""),
                        ]),
                      ]),
                      v(1),
                    ),
                  ),
                  ("encoding", v("utf8")),
                ]),
              ])
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(syntax, "status"), v(0), prop(syntax, "stderr")],
              )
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
    ({
      let arguments : FixedArray[V] = [
        v(
          "operator adds multiple pairs, preserves them while remeasuring, saves/reopens and removes with immutable layout",
        ),
        v(fn() -> V {
          promise(() => {
            let h : V = wait(() => ui_harness())
            wait(() => call(h, "load", [])) |> ignore
            wait(() => call(h, "measure", [])) |> ignore
            wait(() => call(h, "named", [v("Diagonal")])) |> ignore
            let first : V = wait(() => call(h, "saved", []))
            wait(() => call(h, "measure", [v("3")])) |> ignore
            wait(() => call(h, "named", [v("Long diagonal")])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(wait(() => call(h, "saved", [])), "dimensions"),
                "length",
              ),
              v(2),
            ])
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(h, "el", [v("dimension-list")]), "children"),
                    "length",
                  ),
                  v(2),
                ],
              )
            })
            |> ignore
            wait(() => call(h, "named", [v("Long diagonal")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("dimension-status")]), "textContent"),
                  make(global_value("RegExp"), [v("unique"), v("")]),
                ],
              )
            })
            |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                prop(wait(() => call(h, "saved", [])), "dimensions"),
                "length",
              ),
              v(2),
            ])
            |> ignore
            wait(() => call(h, "fire", [v("dimension-export")])) |> ignore
            let links : V = @host.checked(() => {
              prop(call(h, "el", [v("dimension-download")]), "children")
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(links, "length"), v(2)],
              )
            })
            |> ignore
            let svg : V = wait(() => {
              call(
                call(prop(h, "blobs"), "get", [
                  prop(lookup(links, v(0)), "href"),
                ]),
                "text",
                [],
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [
                  call(prop(invoke(metadata.val, [svg]), "dimensions"), "map", [
                    v(fn(d : V) -> V { return prop(d, "distance_mm") }),
                  ]),
                  sequence([v(5), v(13)]),
                ],
              )
            })
            |> ignore
            let set : V = wait(() => call(h, "saved", []))
            let editable : V = call(global_value("JSON"), "parse", [
              wait(() => {
                call(
                  call(prop(h, "blobs"), "get", [
                    prop(
                      lookup(
                        prop(call(h, "el", [v("downloads")]), "children"),
                        v(0),
                      ),
                      "href",
                    ),
                  ]),
                  "text",
                  [],
                )
              }),
            ])
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(editable, "dimensions"), undef()],
              )
            })
            |> ignore
            wait(() => call(h, "fire", [v("dimension-clear")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(h, "el", [v("dimension-save")]), "children"),
                    "length",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            let reordered : V = obj([
              ("dimensions", prop(set, "dimensions")),
              (
                "expected_geometry_sha256",
                prop(set, "expected_geometry_sha256"),
              ),
              ("expected_layout_sha256", prop(set, "expected_layout_sha256")),
              ("contract_id", prop(set, "contract_id")),
            ])
            @host.checked(() => {
              put(
                call(h, "el", [v("dimension-file")]),
                "files",
                sequence([
                  obj([
                    ("size", v(1000)),
                    (
                      "text",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            call(global_value("JSON"), "stringify", [reordered])
                          })
                        })
                      }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            wait(() => call(h, "fire", [v("dimension-open")])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(h, "saved", [])), set],
            )
            |> ignore
            @host.checked(() => {
              put(call(h, "el", [v("dimension-list")]), "value", v("1"))
            })
            |> ignore
            wait(() => call(h, "fire", [v("dimension-remove")])) |> ignore
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [wait(() => call(h, "saved", [])), first],
            )
            |> ignore
            wait(() => call(h, "fire", [v("dimension-remove")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(h, "el", [v("dimension-list")]), "children"),
                    "length",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("dimension-export")]), "disabled"),
                  v(true),
                ],
              )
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
    ({
      let arguments : FixedArray[V] = [
        v(
          "operator rejects XML-forbidden names without changing a valid collection and accepts emoji",
        ),
        v(fn() -> V {
          promise(() => {
            let h : V = wait(() => ui_harness())
            wait(() => call(h, "load", [])) |> ignore
            wait(() => call(h, "measure", [])) |> ignore
            wait(() => call(h, "named", [v("Support 🚀")])) |> ignore
            let original : V = wait(() => call(h, "saved", []))
            for
              character in entries(
                sequence([
                  v("￾"),
                  v("￿"),
                  @host.combine(
                    @host.v(""),
                    @host.call(@host.global_value("String"), "fromCharCode", [
                      @host.v(55296),
                    ]),
                  ),
                  @host.combine(
                    @host.v(""),
                    @host.call(@host.global_value("String"), "fromCharCode", [
                      @host.v(56320),
                    ]),
                  ),
                ]),
              ) {
              wait(() => {
                call(h, "named", [v("Name " + string(character) + " end")])
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "match",
                  [
                    prop(call(h, "el", [v("dimension-status")]), "textContent"),
                    make(global_value("RegExp"), [v("XML-compatible"), v("")]),
                  ],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [wait(() => call(h, "saved", [])), original],
              )
              |> ignore
            }
            wait(() => call(h, "fire", [v("dimension-export")])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                lookup(
                  prop(
                    invoke(metadata.val, [
                      wait(() => {
                        call(
                          call(prop(h, "blobs"), "get", [
                            prop(
                              lookup(
                                prop(
                                  call(h, "el", [v("dimension-download")]),
                                  "children",
                                ),
                                v(0),
                              ),
                              "href",
                            ),
                          ]),
                          "text",
                          [],
                        )
                      }),
                    ]),
                    "dimensions",
                  ),
                  v(0),
                ),
                "name",
              ),
              v("Support 🚀"),
            ])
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
    ({
      let arguments : FixedArray[V] = [
        v(
          "operator keeps valid exports on failure/mismatch, prevents repeats, and invalidates applied or pending changes",
        ),
        v(fn() -> V {
          promise(() => {
            let h : V = wait(() => ui_harness())
            wait(() => call(h, "load", [])) |> ignore
            wait(() => call(h, "measure", [])) |> ignore
            wait(() => call(h, "named", [v("Diagonal")])) |> ignore
            wait(() => call(h, "fire", [v("dimension-export")])) |> ignore
            let original : V = @host.checked(() => {
              prop(
                lookup(
                  prop(call(h, "el", [v("dimension-download")]), "children"),
                  v(0),
                ),
                "href",
              )
            })
            @host.checked(() => call(h, "fail", [v(true)])) |> ignore
            wait(() => call(h, "fire", [v("dimension-export")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    lookup(
                      prop(call(h, "el", [v("dimension-download")]), "children"),
                      v(0),
                    ),
                    "href",
                  ),
                  original,
                ],
              )
            })
            |> ignore
            @host.checked(() => call(h, "fail", [v(false)])) |> ignore
            @host.checked(() => call(h, "mismatch", [v(true)])) |> ignore
            wait(() => call(h, "fire", [v("dimension-export")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    lookup(
                      prop(call(h, "el", [v("dimension-download")]), "children"),
                      v(0),
                    ),
                    "href",
                  ),
                  original,
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("status")]), "textContent"),
                  make(global_value("RegExp"), [v("does not match"), v("")]),
                ],
              )
            })
            |> ignore
            @host.checked(() => call(h, "mismatch", [v(false)])) |> ignore
            @host.checked(() => call(h, "hold", [])) |> ignore
            let pending : V = @host.checked(() => {
              call(h, "fire", [v("dimension-export")])
            })
            let count : V = prop(prop(h, "calls"), "length")
            wait(() => call(h, "fire", [v("dimension-export")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [prop(prop(h, "calls"), "length"), count],
              )
            })
            |> ignore
            @host.checked(() => call(h, "release", [])) |> ignore
            wait(() => pending) |> ignore
            @host.checked(() => {
              call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
                call(prop(h, "revoked"), "includes", [original]),
              ])
            })
            |> ignore
            @host.checked(() => {
              put(call(h, "el", [v("scale")]), "value", v("2"))
            })
            |> ignore
            wait(() => call(h, "fire", [v("scale"), v("input")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("dimension-export")]), "disabled"),
                  v(true),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(h, "el", [v("dimension-download")]), "children"),
                    "length",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            wait(() => call(h, "fire", [v("edit-form"), v("submit")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(h, "el", [v("dimension-save")]), "children"),
                    "length",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "match",
                [
                  prop(call(h, "el", [v("dimension-status")]), "textContent"),
                  make(global_value("RegExp"), [
                    v("Applied layout changed"),
                    v(""),
                  ]),
                ],
              )
            })
            |> ignore
            wait(() => call(h, "measure", [])) |> ignore
            wait(() => call(h, "named", [v("New diagonal")])) |> ignore
            wait(() => call(h, "fire", [v("dimension-export")])) |> ignore
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                lookup(
                  prop(
                    invoke(metadata.val, [
                      wait(() => {
                        call(
                          call(prop(h, "blobs"), "get", [
                            prop(
                              lookup(
                                prop(
                                  call(h, "el", [v("dimension-download")]),
                                  "children",
                                ),
                                v(0),
                              ),
                              "href",
                            ),
                          ]),
                          "text",
                          [],
                        )
                      }),
                    ]),
                    "dimensions",
                  ),
                  v(0),
                ),
                "distance_mm",
              ),
              v(10),
            ])
            |> ignore
            wait(() => call(h, "fire", [v("remove")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(h, "el", [v("dimension-save")]), "children"),
                    "length",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            wait(() => call(h, "fire", [v("remove")])) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(call(h, "el", [v("dimension-controls")]), "disabled"),
                  v(true),
                ],
              )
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
    ({
      let arguments : FixedArray[V] = [
        v(
          "late sheet or reopen results cannot replace a newer collection; stale and malformed files retain it",
        ),
        v(fn() -> V {
          promise(() => {
            let h : V = wait(() => ui_harness())
            wait(() => call(h, "load", [])) |> ignore
            wait(() => call(h, "measure", [])) |> ignore
            wait(() => call(h, "named", [v("First")])) |> ignore
            let first : V = wait(() => call(h, "saved", []))
            @host.checked(() => call(h, "hold", [])) |> ignore
            let pending : V = @host.checked(() => {
              call(h, "fire", [v("dimension-export")])
            })
            @host.checked(() => {
              call(prop(prop(h, "context"), "layoutApi"), "clearDimensions", [
                v("Newer selection"),
              ])
            })
            |> ignore
            @host.checked(() => call(h, "release", [])) |> ignore
            wait(() => pending) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(h, "el", [v("dimension-download")]), "children"),
                    "length",
                  ),
                  v(0),
                ],
              )
            })
            |> ignore
            wait(() => call(h, "named", [v("Second")])) |> ignore
            let second : V = wait(() => call(h, "saved", []))
            for
              contents in entries(
                sequence([
                  v("{broken"),
                  call(global_value("JSON"), "stringify", [
                    merge([
                      obj([]),
                      first,
                      obj([
                        (
                          "expected_layout_sha256",
                          call(v("0"), "repeat", [v(64)]),
                        ),
                      ]),
                    ]),
                  ]),
                ]),
              ) {
              @host.checked(() => {
                put(
                  call(h, "el", [v("dimension-file")]),
                  "files",
                  sequence([
                    obj([
                      ("size", v(1000)),
                      (
                        "text",
                        v(fn() -> V { promise(() => { return contents }) }),
                      ),
                    ]),
                  ]),
                )
              })
              |> ignore
              wait(() => call(h, "fire", [v("dimension-open")])) |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "deepEqual",
                [wait(() => call(h, "saved", [])), second],
              )
              |> ignore
            }
            @host.checked(() => {
              put(
                call(h, "el", [v("dimension-file")]),
                "files",
                sequence([
                  obj([
                    ("size", v(1000)),
                    (
                      "text",
                      v(fn() -> V {
                        promise(() => {
                          return @host.checked(() => {
                            call(global_value("JSON"), "stringify", [first])
                          })
                        })
                      }),
                    ),
                  ]),
                ]),
              )
            })
            |> ignore
            @host.checked(() => call(h, "hold", [])) |> ignore
            let open_value : V = @host.checked(() => {
              call(h, "fire", [v("dimension-open")])
            })
            wait(() => {
              make(global_value("Promise"), [
                v(fn(resolve : V) -> V {
                  return invoke(global_value("setTimeout"), [resolve, v(0)])
                }),
              ])
            })
            |> ignore
            @host.checked(() => {
              call(prop(prop(h, "context"), "layoutApi"), "clearDimensions", [
                v("Newer selection"),
              ])
            })
            |> ignore
            @host.checked(() => call(h, "release", [])) |> ignore
            wait(() => open_value) |> ignore
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(call(h, "el", [v("dimension-save")]), "children"),
                    "length",
                  ),
                  v(0),
                ],
              )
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
