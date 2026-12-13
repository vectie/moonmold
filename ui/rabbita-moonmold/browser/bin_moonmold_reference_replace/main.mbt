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
  truthy,
  string,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  fallback,
  coalesce,
  wait,
  promise,
  scalar,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let decode : Ref[V] = Ref(undef())

///|
fn bounded_read(file : V, limit : V, label : V) -> V {
  promise(() => {
    if truthy(
        v(
          number(
            prop(
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_0"), "stat"), [file])
              }),
              "size",
            ),
          ) >
          number(limit),
        ),
      ) {
      return @host.reject(
        invoke(global_value("Error"), [
          v(string(label) + " exceeds " + string(limit) + " bytes"),
        ]),
      )
    }
    let bytes : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_0"), "readFile"), [file])
    })
    if truthy(v(scalar(bytes, "length") > number(limit))) {
      return @host.reject(
        invoke(global_value("Error"), [
          v(string(label) + " exceeds " + string(limit) + " bytes"),
        ]),
      )
    }
    return bytes
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    decode.val = v(fn(bytes : V) -> V {
      return call(
        make(global_value("TextDecoder"), [
          v("utf-8"),
          obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
        ]),
        "decode",
        [bytes],
      )
    })
    let attempted = wrap_async(() => {
      let options : V = obj([])
      let usage : V = v(
        "usage: moonmold-reference-replace --input layout.json --instances id[,id] (--mesh revised.obj|stl|ply|glb --units mm|cm|m|in [--parts object-1,group-2] [--nodes 0,2] | --source saved.source.json) [--input-format obj|stl|ply|glb] [--format layout|json|obj|stl] [--output new-file]",
      )
      for i = v(2)
          truthy(
           v(
             number(i) < scalar(prop(global_value("process"), "argv"), "length"),
           ),
         )
          i = combine(i, v(2)) {
        let key : V = lookup(prop(global_value("process"), "argv"), i)
        if truthy(
            @host.checked(() => {
              fallback(
                fallback(
                  v(
                    !truthy(
                      call(
                        sequence([
                          v("--input"),
                          v("--instances"),
                          v("--mesh"),
                          v("--units"),
                          v("--parts"),
                          v("--nodes"),
                          v("--source"),
                          v("--input-format"),
                          v("--format"),
                          v("--output"),
                        ]),
                        "includes",
                        [key],
                      ),
                    ),
                  ),
                  () => {
                    v(
                      !truthy(
                        lookup(
                          prop(global_value("process"), "argv"),
                          combine(i, v(1)),
                        ),
                      ),
                    )
                  },
                ),
                () => call(global_value("Reflect"), "has", [options, key]),
              )
            }),
          ) {
          return @host.reject(invoke(global_value("Error"), [usage]))
        }
        @host.checked(() => {
          put(
            options,
            string(key),
            lookup(prop(global_value("process"), "argv"), combine(i, v(1))),
          )
        })
        |> ignore
      }
      if truthy(
          @host.checked(() => {
            fallback(
              fallback(v(!truthy(lookup(options, v("--input")))), () => {
                v(!truthy(lookup(options, v("--instances"))))
              }),
              () => {
                v(
                  same(
                    invoke(global_value("Boolean"), [
                      lookup(options, v("--mesh")),
                    ]),
                    invoke(global_value("Boolean"), [
                      lookup(options, v("--source")),
                    ]),
                  ),
                )
              },
            )
          }),
        ) {
        return @host.reject(invoke(global_value("Error"), [usage]))
      }
      let format : V = coalesce(lookup(options, v("--format")), () => {
        v("layout")
      })
      if truthy(
          @host.checked(() => {
            v(
              !truthy(
                call(
                  sequence([v("layout"), v("json"), v("obj"), v("stl")]),
                  "includes",
                  [format],
                ),
              ),
            )
          }),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [
            v("format must be layout, json, obj or stl"),
          ]),
        )
      }
      let layout : V = call(global_value("JSON"), "parse", [
        invoke(decode.val, [
          wait(() => {
            bounded_read(
              lookup(options, v("--input")),
              prop(prop(api_bindings, "dependency_3"), "LAYOUT_MAX_FILE_BYTES"),
              v("Layout"),
            )
          }),
        ]),
      ])
      let mut source : V = undef()
      if truthy(lookup(options, v("--source"))) {
        if truthy(
            @host.checked(() => {
              call(
                sequence([
                  v("--units"),
                  v("--parts"),
                  v("--nodes"),
                  v("--input-format"),
                ]),
                "some",
                [
                  v(fn(key : V) -> V {
                    return call(global_value("Reflect"), "has", [options, key])
                  }),
                ],
              )
            }),
          ) {
          return @host.reject(
            invoke(global_value("Error"), [
              v("--source cannot be combined with source overrides"),
            ]),
          )
        }
        ({
          source = call(global_value("JSON"), "parse", [
            invoke(decode.val, [
              wait(() => {
                bounded_read(
                  lookup(options, v("--source")),
                  v(2000000),
                  v("Source JSON"),
                )
              }),
            ]),
          ])
          source
        })
        |> ignore
      } else {
        let input_format : V = @host.checked(() => {
          coalesce(lookup(options, v("--input-format")), () => {
            call(
              call(
                invoke(prop(prop(api_bindings, "dependency_1"), "extname"), [
                  lookup(options, v("--mesh")),
                ]),
                "slice",
                [v(1)],
              ),
              "toLowerCase",
              [],
            )
          })
        })
        if truthy(
            @host.checked(() => {
              v(
                !truthy(
                  call(
                    sequence([v("obj"), v("stl"), v("ply"), v("glb")]),
                    "includes",
                    [input_format],
                  ),
                ),
              )
            }),
          ) {
          return @host.reject(
            invoke(global_value("Error"), [
              v("Replacement format must be obj, stl, ply or glb"),
            ]),
          )
        }
        let bytes : V = wait(() => {
          bounded_read(
            lookup(options, v("--mesh")),
            v(400000),
            v("Replacement mesh"),
          )
        })
        let name : V = @host.checked(() => {
          fallback(
            call(
              call(
                call(
                  invoke(prop(prop(api_bindings, "dependency_1"), "basename"), [
                    lookup(options, v("--mesh")),
                  ]),
                  "replace",
                  [
                    make(global_value("RegExp"), [v("[^a-zA-Z0-9._-]"), v("g")]),
                    v("_"),
                  ],
                ),
                "replace",
                [
                  make(global_value("RegExp"), [v("^[^a-zA-Z0-9]+"), v("")]),
                  v(""),
                ],
              ),
              "slice",
              [v(0), v(80)],
            ),
            () => v("reference"),
          )
        })
        @host.checked(() => {
          source = merge([
            obj([
              ("input_format", input_format),
              ("units", lookup(options, v("--units"))),
              ("name", name),
            ]),
            if truthy(v(same(input_format, v("obj")))) {
              obj([("text", invoke(decode.val, [bytes]))])
            } else {
              obj([("data_base64", call(bytes, "toString", [v("base64")]))])
            },
            obj([]),
          ])
          source
        })
        |> ignore
        if truthy(v(!same(lookup(options, v("--parts")), undef()))) {
          @host.checked(() => {
            put(
              source,
              "part_ids",
              call(lookup(options, v("--parts")), "split", [v(",")]),
            )
          })
          |> ignore
        }
        if truthy(v(!same(lookup(options, v("--nodes")), undef()))) {
          if truthy(
              @host.checked(() => {
                v(
                  !truthy(
                    call(
                      make(global_value("RegExp"), [
                        v("^(0|[1-9][0-9]*)(,(0|[1-9][0-9]*))*$"),
                        v(""),
                      ]),
                      "test",
                      [lookup(options, v("--nodes"))],
                    ),
                  ),
                )
              }),
            ) {
            return @host.reject(
              invoke(global_value("Error"), [
                v("--nodes requires comma-separated zero-based node indices"),
              ]),
            )
          }
          @host.checked(() => {
            put(
              source,
              "node_ids",
              call(
                call(lookup(options, v("--nodes")), "split", [v(",")]),
                "map",
                [global_value("Number")],
              ),
            )
          })
          |> ignore
        }
      }
      let result_value : V = @host.checked(() => {
        invoke(
          prop(prop(api_bindings, "dependency_2"), "replaceReferenceSources"),
          [
            obj([
              ("layout", layout),
              (
                "instance_ids",
                call(lookup(options, v("--instances")), "split", [v(",")]),
              ),
              ("source", source),
            ]),
          ],
        )
      })
      let output : V = @host.checked(() => {
        if truthy(v(same(format, v("json")))) {
          combine(
            call(global_value("JSON"), "stringify", [result_value, absent, v(2)]),
            v("\n"),
          )
        } else {
          lookup(prop(result_value, "exports"), format)
        }
      })
      if truthy(lookup(options, v("--output"))) {
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_0"), "writeFile"), [
            lookup(options, v("--output")),
            output,
            obj([("flag", v("wx"))]),
          ])
        })
        |> ignore
      } else {
        @host.checked(() => {
          call(prop(global_value("process"), "stdout"), "write", [output])
        })
        |> ignore
      }
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        @host.checked(() => {
          call(prop(global_value("process"), "stderr"), "write", [
            combine(
              call(global_value("JSON"), "stringify", [
                obj([
                  (
                    "code",
                    coalesce(prop(error_value, "code"), () => {
                      v("reference-replacement-error")
                    }),
                  ),
                  ("message", prop(error_value, "message")),
                ]),
              ]),
              v("\n"),
            ),
          ])
        })
        |> ignore
        @host.checked(() => put(global_value("process"), "exitCode", v(1)))
        |> ignore
      }
    }
    obj([])
  })
}
