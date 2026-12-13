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
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    let attempted = wrap_async(() => {
      let options : V = obj([])
      let usage : V = v(
        "usage: moonmold-reference-mirror (--input saved.layout.json --instances id,id --axis x|y|z --position-mm number --suffix -mirror | --recipe saved.mirror.json) [--format layout|recipe|json|obj|stl] [--output new-file]",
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
                          v("--recipe"),
                          v("--instances"),
                          v("--axis"),
                          v("--position-mm"),
                          v("--suffix"),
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
            v(
              same(
                invoke(global_value("Boolean"), [lookup(options, v("--input"))]),
                invoke(global_value("Boolean"), [lookup(options, v("--recipe"))]),
              ),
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
                  sequence([
                    v("layout"),
                    v("recipe"),
                    v("json"),
                    v("obj"),
                    v("stl"),
                  ]),
                  "includes",
                  [format],
                ),
              ),
            )
          }),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [
            v("format must be layout, recipe, json, obj or stl"),
          ]),
        )
      }
      let file : V = coalesce(lookup(options, v("--input")), () => {
        lookup(options, v("--recipe"))
      })
      if truthy(
          v(
            number(
              prop(
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_0"), "stat"), [
                    file,
                  ])
                }),
                "size",
              ),
            ) >
            number(
              prop(prop(api_bindings, "dependency_1"), "MIRROR_MAX_FILE_BYTES"),
            ),
          ),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [v("Input exceeds 3100000 bytes")]),
        )
      }
      let bytes : V = wait(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "readFile"), [file])
      })
      if truthy(
          v(
            scalar(bytes, "length") >
            number(
              prop(prop(api_bindings, "dependency_1"), "MIRROR_MAX_FILE_BYTES"),
            ),
          ),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [v("Input exceeds 3100000 bytes")]),
        )
      }
      let document : V = @host.checked(() => {
        call(global_value("JSON"), "parse", [
          call(
            make(global_value("TextDecoder"), [
              v("utf-8"),
              obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
            ]),
            "decode",
            [bytes],
          ),
        ])
      })
      let mut request : V = undef()
      if truthy(lookup(options, v("--recipe"))) {
        if truthy(
            @host.checked(() => {
              call(
                sequence([
                  v("--instances"),
                  v("--axis"),
                  v("--position-mm"),
                  v("--suffix"),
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
              v(
                "Saved recipe cannot be combined with mirror overrides; edit a copy of the recipe or start from --input",
              ),
            ]),
          )
        }
        if truthy(
            v(
              !same(
                prop(document, "contract_id"),
                prop(prop(api_bindings, "dependency_1"), "MIRROR_CONTRACT"),
              ),
            ),
          ) {
          return @host.reject(
            invoke(global_value("Error"), [
              v(
                "Saved recipe must use " +
                string(
                  prop(prop(api_bindings, "dependency_1"), "MIRROR_CONTRACT"),
                ),
              ),
            ]),
          )
        }
        @host.checked(() => {
          request = document
          request
        })
        |> ignore
      } else {
        if truthy(
            @host.checked(() => {
              fallback(
                fallback(
                  fallback(v(!truthy(lookup(options, v("--instances")))), () => {
                    v(!truthy(lookup(options, v("--axis"))))
                  }),
                  () => v(!truthy(lookup(options, v("--suffix")))),
                ),
                () => {
                  v(
                    !truthy(
                      call(
                        make(global_value("RegExp"), [
                          v(
                            "^[+-]?(?:[0-9]+(?:\\.[0-9]*)?|\\.[0-9]+)(?:[eE][+-]?[0-9]+)?$",
                          ),
                          v(""),
                        ]),
                        "test",
                        [
                          coalesce(lookup(options, v("--position-mm")), () => {
                            v("")
                          }),
                        ],
                      ),
                    ),
                  )
                },
              )
            }),
          ) {
          return @host.reject(invoke(global_value("Error"), [usage]))
        }
        @host.checked(() => {
          request = obj([
            ("layout", document),
            (
              "instance_ids",
              call(lookup(options, v("--instances")), "split", [v(",")]),
            ),
            (
              "plane",
              obj([
                ("axis", lookup(options, v("--axis"))),
                (
                  "position_mm",
                  invoke(global_value("Number"), [
                    lookup(options, v("--position-mm")),
                  ]),
                ),
              ]),
            ),
            ("suffix", lookup(options, v("--suffix"))),
          ])
          request
        })
        |> ignore
      }
      let result_value : V = @host.checked(() => {
        invoke(
          prop(prop(api_bindings, "dependency_1"), "mirrorReferenceLayout"),
          [request],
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
                      v("reference-mirror-error")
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
