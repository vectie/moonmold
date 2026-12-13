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
  merge,
  sequence,
  entries,
  fallback,
  coalesce,
  wait,
  promise,
  scalar,
  throw_value,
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
  @host.set_thrower(prop(bindings, "throwValue"))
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
                          v("--instance"),
                          v("--counts"),
                          v("--pitch-mm"),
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
                "usage: moonmold-reference-array --input layout.json --instance id --counts 3,2,1 --pitch-mm 40,50,0 [--format layout|json|obj|stl] [--output new-file]",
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
      for
        key in entries(
          sequence([
            v("--input"),
            v("--instance"),
            v("--counts"),
            v("--pitch-mm"),
          ]),
        ) {
        if truthy(
            @host.checked(() => {
              v(!truthy(call(global_value("Reflect"), "has", [options, key])))
            }),
          ) {
          return @host.reject(
            invoke(global_value("Error"), [v(string(key) + " is required")]),
          )
        }
      }
      let vector : V = v(fn(key : V) -> V {
        let values : V = call(lookup(options, key), "split", [v(",")])
        if truthy(
            fallback(v(!same(prop(values, "length"), v(3))), () => {
              call(values, "some", [
                v(fn(n : V) -> V {
                  return v(
                    !truthy(
                      call(
                        make(global_value("RegExp"), [
                          v(
                            "^[+-]?(?:\\d+(?:\\.\\d*)?|\\.\\d+)(?:[eE][+-]?\\d+)?$",
                          ),
                          v(""),
                        ]),
                        "test",
                        [n],
                      ),
                    ),
                  )
                }),
              ])
            }),
          ) {
          return throw_value(
            invoke(global_value("Error"), [
              v(string(key) + " requires three comma-separated decimal numbers"),
            ]),
          )
        }
        return call(values, "map", [global_value("Number")])
      })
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
      if truthy(
          v(
            number(
              prop(
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_0"), "stat"), [
                    lookup(options, v("--input")),
                  ])
                }),
                "size",
              ),
            ) >
            number(
              prop(prop(api_bindings, "dependency_2"), "LAYOUT_MAX_FILE_BYTES"),
            ),
          ),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [v("Layout file exceeds 3000000 bytes")]),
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
              prop(prop(api_bindings, "dependency_2"), "LAYOUT_MAX_FILE_BYTES"),
            ),
          ),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [v("Layout file exceeds 3000000 bytes")]),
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
      let result_value : V = @host.checked(() => {
        invoke(
          prop(prop(api_bindings, "dependency_1"), "arrayReferenceLayout"),
          [
            obj([
              ("layout", layout),
              ("instance_id", lookup(options, v("--instance"))),
              ("counts", invoke(vector, [v("--counts")])),
              ("pitch_mm", invoke(vector, [v("--pitch-mm")])),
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
                      v("reference-array-error")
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
