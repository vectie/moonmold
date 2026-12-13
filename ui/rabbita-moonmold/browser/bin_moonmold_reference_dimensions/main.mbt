///|
using @host {
  type V,
  v,
  prop,
  global_value,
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
                          v("--dimensions"),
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
          return @host.reject(
            invoke(global_value("Error"), [
              v(
                "usage: moonmold-reference-dimensions --input layout.json --dimensions named.dimensions.json [--format svg|json] [--output new-file]",
              ),
            ]),
          )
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
          fallback(v(!truthy(lookup(options, v("--input")))), () => {
            v(!truthy(lookup(options, v("--dimensions"))))
          }),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [
            v("--input and --dimensions are required"),
          ]),
        )
      }
      let format : V = coalesce(lookup(options, v("--format")), () => v("svg"))
      if truthy(
          @host.checked(() => {
            v(
              !truthy(
                call(sequence([v("svg"), v("json")]), "includes", [format]),
              ),
            )
          }),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [v("--format must be svg or json")]),
        )
      }
      fn json(file : V, maximum : V) -> V {
        promise(() => {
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
                number(maximum),
              ),
            ) {
            return @host.reject(
              invoke(global_value("Error"), [
                v("Input exceeds " + string(maximum) + " bytes"),
              ]),
            )
          }
          let bytes : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_0"), "readFile"), [file])
          })
          if truthy(v(scalar(bytes, "length") > number(maximum))) {
            return @host.reject(
              invoke(global_value("Error"), [
                v("Input exceeds " + string(maximum) + " bytes"),
              ]),
            )
          }
          return @host.checked(() => {
            call(global_value("JSON"), "parse", [
              call(
                make(global_value("TextDecoder"), [
                  v("utf-8"),
                  obj([("fatal", v(true))]),
                ]),
                "decode",
                [bytes],
              ),
            ])
          })
        })
      }
      let group_1267 : V = {
        let arguments : FixedArray[V] = [
          obj([
            (
              "layout",
              wait(() => {
                json(
                  lookup(options, v("--input")),
                  prop(
                    prop(api_bindings, "dependency_1"),
                    "LAYOUT_MAX_FILE_BYTES",
                  ),
                )
              }),
            ),
            (
              "dimensions",
              wait(() => {
                json(
                  lookup(options, v("--dimensions")),
                  prop(
                    prop(api_bindings, "dependency_2"),
                    "DIMENSIONS_MAX_FILE_BYTES",
                  ),
                )
              }),
            ),
          ]),
        ]
        @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "drawReferenceDimensions"),
            arguments,
          )
        })
      }
      let exports : V = prop(group_1267, "exports")
      let report : V = without(group_1267, ["exports"])
      let output : V = @host.checked(() => {
        if truthy(v(same(format, v("svg")))) {
          prop(exports, "svg")
        } else {
          combine(
            call(global_value("JSON"), "stringify", [report, absent, v(2)]),
            v("\n"),
          )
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
                      v("reference-dimensions-error")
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
