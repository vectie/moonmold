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
  then_value,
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
        "usage: moonmold-reference-dxf --input drawing.dxf [--format inventory|recipe|layout|json|obj|stl] [--entity INDEX --units mm|cm|m|in --height NUMBER --name NAME] [--output new-file]",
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
                          v("--format"),
                          v("--output"),
                          v("--entity"),
                          v("--units"),
                          v("--height"),
                          v("--name"),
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
      let format : V = coalesce(lookup(options, v("--format")), () => {
        v("inventory")
      })
      if truthy(
          @host.checked(() => {
            fallback(v(!truthy(lookup(options, v("--input")))), () => {
              v(
                !truthy(
                  call(
                    sequence([
                      v("inventory"),
                      v("recipe"),
                      v("layout"),
                      v("json"),
                      v("obj"),
                      v("stl"),
                    ]),
                    "includes",
                    [format],
                  ),
                ),
              )
            })
          }),
        ) {
        return @host.reject(invoke(global_value("Error"), [usage]))
      }
      if truthy(
          @host.checked(() => {
            then_value(v(same(format, v("inventory"))), () => {
              call(
                sequence([
                  v("--entity"),
                  v("--units"),
                  v("--height"),
                  v("--name"),
                ]),
                "some",
                [
                  v(fn(key : V) -> V {
                    return call(global_value("Reflect"), "has", [options, key])
                  }),
                ],
              )
            })
          }),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [
            v("Inventory takes no selection/build options"),
          ]),
        )
      }
      let info : V = wait(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "stat"), [
          lookup(options, v("--input")),
        ])
      })
      if truthy(
          @host.checked(() => {
            fallback(v(!truthy(call(info, "isFile", []))), () => {
              v(
                number(prop(info, "size")) >
                number(
                  prop(
                    prop(api_bindings, "dependency_1"),
                    "DXF_PROFILE_MAX_BYTES",
                  ),
                ),
              )
            })
          }),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [
            v("Choose a regular DXF file no larger than 400000 bytes"),
          ]),
        )
      }
      let bytes : V = wait(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "readFile"), [
          lookup(options, v("--input")),
        ])
      })
      if truthy(
          v(
            scalar(bytes, "length") >
            number(
              prop(prop(api_bindings, "dependency_1"), "DXF_PROFILE_MAX_BYTES"),
            ),
          ),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [v("DXF exceeds 400000 bytes")]),
        )
      }
      let text : V = @host.checked(() => {
        call(
          make(global_value("TextDecoder"), [
            v("utf-8"),
            obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
          ]),
          "decode",
          [bytes],
        )
      })
      let mut result_value : V = undef()
      if truthy(v(same(format, v("inventory")))) {
        @host.checked(() => {
          result_value = invoke(
            prop(prop(api_bindings, "dependency_1"), "inspectReferenceDxf"),
            [obj([("text", text)])],
          )
          result_value
        })
        |> ignore
      } else {
        if truthy(
            @host.checked(() => {
              fallback(
                v(
                  !truthy(
                    call(
                      make(global_value("RegExp"), [v("^[1-9]\\d*$"), v("")]),
                      "test",
                      [coalesce(lookup(options, v("--entity")), () => v(""))],
                    ),
                  ),
                ),
                () => {
                  v(
                    !truthy(
                      call(
                        make(global_value("RegExp"), [
                          v(
                            "^[+]?(?:\\d+(?:\\.\\d*)?|\\.\\d+)(?:[eE][+-]?\\d+)?$",
                          ),
                          v(""),
                        ]),
                        "test",
                        [coalesce(lookup(options, v("--height")), () => v(""))],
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
          result_value = invoke(
            prop(
              prop(api_bindings, "dependency_1"),
              "importReferenceDxfProfile",
            ),
            [
              obj([
                ("text", text),
                (
                  "entity",
                  invoke(global_value("Number"), [
                    lookup(options, v("--entity")),
                  ]),
                ),
                ("units", lookup(options, v("--units"))),
                (
                  "height",
                  invoke(global_value("Number"), [
                    lookup(options, v("--height")),
                  ]),
                ),
                ("name", lookup(options, v("--name"))),
              ]),
            ],
          )
          result_value
        })
        |> ignore
      }
      let output : V = @host.checked(() => {
        if truthy(
            call(sequence([v("inventory"), v("json")]), "includes", [format]),
          ) {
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
                      v("reference-dxf-error")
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
