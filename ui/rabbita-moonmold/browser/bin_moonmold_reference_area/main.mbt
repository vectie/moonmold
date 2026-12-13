///|
using @host {
  type V,
  v,
  prop,
  global_value,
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
  fallback,
  coalesce,
  optional_method,
  wait,
  promise,
  scalar,
  wrap_async,
  fallthrough,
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
        "usage: moonmold-reference-area --input saved.layout.json [--measure area|volume] [--instances id1,id2] [--format json|csv] [--output new-file]",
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
                          v("--measure"),
                          v("--instances"),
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
      if truthy(v(!truthy(lookup(options, v("--input"))))) {
        return @host.reject(invoke(global_value("Error"), [usage]))
      }
      let format : V = coalesce(lookup(options, v("--format")), () => v("json"))
      let mode : V = coalesce(lookup(options, v("--measure")), () => v("area"))
      if truthy(
          @host.checked(() => {
            v(
              !truthy(
                call(sequence([v("area"), v("volume")]), "includes", [mode]),
              ),
            )
          }),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [v("measure must be area or volume")]),
        )
      }
      if truthy(
          @host.checked(() => {
            v(
              !truthy(
                call(sequence([v("json"), v("csv")]), "includes", [format]),
              ),
            )
          }),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [v("format must be json or csv")]),
        )
      }
      let info : V = wait(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "lstat"), [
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
                    prop(api_bindings, "dependency_3"),
                    "LAYOUT_MAX_FILE_BYTES",
                  ),
                ),
              )
            })
          }),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [
            v("Layout must be a regular local file within 3000000 bytes"),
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
              prop(prop(api_bindings, "dependency_3"), "LAYOUT_MAX_FILE_BYTES"),
            ),
          ),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [v("Layout exceeds 3000000 bytes")]),
        )
      }
      let layout : V = @host.checked(() => {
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
      let instance_ids : V = coalesce(
        optional_method(lookup(options, v("--instances")), "split", [v(",")]),
        () => {
          optional_method(opt(layout, "instances"), "map", [
            v(fn(item : V) -> V { return opt(item, "id") }),
          ])
        },
      )
      let result_value : V = @host.checked(() => {
        invoke(
          if truthy(v(same(mode, v("volume")))) {
            prop(prop(api_bindings, "dependency_2"), "measureReferenceVolume")
          } else {
            prop(
              prop(api_bindings, "dependency_1"),
              "measureReferenceSurfaceArea",
            )
          },
          [obj([("layout", layout), ("instance_ids", instance_ids)])],
        )
      })
      if truthy(lookup(options, v("--output"))) {
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_0"), "writeFile"), [
            lookup(options, v("--output")),
            lookup(prop(result_value, "exports"), format),
            obj([("flag", v("wx"))]),
          ])
        })
        |> ignore
      } else {
        @host.checked(() => {
          call(prop(global_value("process"), "stdout"), "write", [
            lookup(prop(result_value, "exports"), format),
          ])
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
                      v("reference-surface-area-error")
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
