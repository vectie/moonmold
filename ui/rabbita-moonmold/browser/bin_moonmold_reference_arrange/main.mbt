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
      let usage : V = v(
        "usage: moonmold-reference-arrange --input saved.layout.json --instances id,id --pivot-mm x,y,z --rotation-deg x,y,z [--translation-mm x,y,z] [--format layout|json|obj|stl] [--output new-file]",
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
                          v("--pivot-mm"),
                          v("--rotation-deg"),
                          v("--translation-mm"),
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
          fallback(
            fallback(
              fallback(v(!truthy(lookup(options, v("--input")))), () => {
                v(!truthy(lookup(options, v("--instances"))))
              }),
              () => v(!truthy(lookup(options, v("--pivot-mm")))),
            ),
            () => v(!truthy(lookup(options, v("--rotation-deg")))),
          ),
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
      let vector : V = v(fn(text : V, label : V) -> V {
        let values : V = call(text, "split", [v(",")])
        if truthy(
            fallback(v(!same(prop(values, "length"), v(3))), () => {
              call(values, "some", [
                v(fn(n : V) -> V {
                  return v(
                    !truthy(
                      call(
                        make(global_value("RegExp"), [
                          v(
                            "^[+-]?(?:[0-9]+(?:\\.[0-9]*)?|\\.[0-9]+)(?:[eE][+-]?[0-9]+)?$",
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
              v(string(label) + " needs three comma-separated decimal numbers"),
            ]),
          )
        }
        return call(values, "map", [global_value("Number")])
      })
      let file : V = lookup(options, v("--input"))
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
              prop(prop(api_bindings, "dependency_2"), "LAYOUT_MAX_FILE_BYTES"),
            ),
          ),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [v("Layout exceeds 3000000 bytes")]),
        )
      }
      let bytes : V = wait(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "readFile"), [file])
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
          invoke(global_value("Error"), [v("Layout exceeds 3000000 bytes")]),
        )
      }
      let layout : V = @host.checked(() => {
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
      let result_value : V = @host.checked(() => {
        invoke(
          prop(prop(api_bindings, "dependency_1"), "moveReferenceArrangement"),
          [
            obj([
              ("layout", layout),
              (
                "instance_ids",
                call(lookup(options, v("--instances")), "split", [v(",")]),
              ),
              (
                "pivot_mm",
                invoke(vector, [
                  lookup(options, v("--pivot-mm")),
                  v("--pivot-mm"),
                ]),
              ),
              (
                "rotation_deg",
                invoke(vector, [
                  lookup(options, v("--rotation-deg")),
                  v("--rotation-deg"),
                ]),
              ),
              (
                "translation_mm",
                invoke(vector, [
                  coalesce(lookup(options, v("--translation-mm")), () => {
                    v("0,0,0")
                  }),
                  v("--translation-mm"),
                ]),
              ),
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
                      v("reference-arrangement-error")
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
