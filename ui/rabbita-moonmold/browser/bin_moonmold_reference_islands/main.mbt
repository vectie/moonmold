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
        "usage: moonmold-reference-islands (--input saved.layout.json --instance id | --recipe saved.islands.json) [--format catalog|layout|recipe|json|obj|stl] [--output new-file]",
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
                          v("--instance"),
                          v("--recipe"),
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
              fallback(
                v(
                  same(
                    invoke(global_value("Boolean"), [
                      lookup(options, v("--input")),
                    ]),
                    invoke(global_value("Boolean"), [
                      lookup(options, v("--recipe")),
                    ]),
                  ),
                ),
                () => {
                  then_value(lookup(options, v("--input")), () => {
                    v(!truthy(lookup(options, v("--instance"))))
                  })
                },
              ),
              () => {
                then_value(lookup(options, v("--recipe")), () => {
                  lookup(options, v("--instance"))
                })
              },
            )
          }),
        ) {
        return @host.reject(invoke(global_value("Error"), [usage]))
      }
      let format : V = coalesce(lookup(options, v("--format")), () => {
        v("catalog")
      })
      if truthy(
          @host.checked(() => {
            v(
              !truthy(
                call(
                  sequence([
                    v("catalog"),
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
        return @host.reject(invoke(global_value("Error"), [usage]))
      }
      let file : V = coalesce(lookup(options, v("--input")), () => {
        lookup(options, v("--recipe"))
      })
      let info : V = wait(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "stat"), [file])
      })
      if truthy(
          @host.checked(() => {
            fallback(v(!truthy(call(info, "isFile", []))), () => {
              v(
                number(prop(info, "size")) >
                number(
                  prop(
                    prop(api_bindings, "dependency_1"),
                    "ISLAND_MAX_FILE_BYTES",
                  ),
                ),
              )
            })
          }),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [
            v("Input must be a regular file no larger than 3100000 bytes"),
          ]),
        )
      }
      let bytes : V = wait(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "readFile"), [file])
      })
      if truthy(
          v(
            scalar(bytes, "length") >
            number(
              prop(prop(api_bindings, "dependency_1"), "ISLAND_MAX_FILE_BYTES"),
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
      if truthy(
          then_value(lookup(options, v("--recipe")), () => {
            v(
              !same(
                prop(document, "contract_id"),
                prop(
                  prop(api_bindings, "dependency_1"),
                  "ISLAND_SPLIT_CONTRACT",
                ),
              ),
            )
          }),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [
            v(
              "Saved recipe must use " +
              string(
                prop(
                  prop(api_bindings, "dependency_1"),
                  "ISLAND_SPLIT_CONTRACT",
                ),
              ),
            ),
          ]),
        )
      }
      let request : V = if truthy(lookup(options, v("--recipe"))) {
        document
      } else {
        obj([
          ("layout", document),
          ("instance_id", lookup(options, v("--instance"))),
        ])
      }
      let result_value : V = @host.checked(() => {
        if truthy(v(same(format, v("catalog")))) {
          invoke(
            prop(prop(api_bindings, "dependency_1"), "inspectReferenceIslands"),
            [request],
          )
        } else {
          invoke(
            prop(prop(api_bindings, "dependency_1"), "splitReferenceIslands"),
            [request],
          )
        }
      })
      let output : V = @host.checked(() => {
        if truthy(
            call(sequence([v("catalog"), v("json")]), "includes", [format]),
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
                      v("reference-islands-error")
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
