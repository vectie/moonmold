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
        "usage: moonmold-reference-svg --input drawing.svg [--format inventory|recipe|layout|json|import|obj|stl] [--element OUTER_INDEX [--opening-element DISTINCT_INDEX_FOR_STRAIGHT_EDGES] --units mm|cm|m|in --units-per-svg-unit NUMBER --coordinate-convention svg-y-down-to-xy-y-up --max-error NUMBER_FOR_PATH_CIRCLE_ELLIPSE_IN_SELECTED_UNITS --height NUMBER --name NAME] [--output new-file]",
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
                          v("--element"),
                          v("--opening-element"),
                          v("--units"),
                          v("--units-per-svg-unit"),
                          v("--coordinate-convention"),
                          v("--max-error"),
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
                      v("import"),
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
                  v("--element"),
                  v("--opening-element"),
                  v("--units"),
                  v("--units-per-svg-unit"),
                  v("--coordinate-convention"),
                  v("--max-error"),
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
                    "SVG_PROFILE_MAX_BYTES",
                  ),
                ),
              )
            })
          }),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [
            v("Choose a regular SVG file no larger than 400000 bytes"),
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
              prop(prop(api_bindings, "dependency_1"), "SVG_PROFILE_MAX_BYTES"),
            ),
          ),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [v("SVG exceeds 400000 bytes")]),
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
            prop(prop(api_bindings, "dependency_1"), "inspectReferenceSvg"),
            [obj([("text", text)])],
          )
          result_value
        })
        |> ignore
      } else {
        let positive : V = make(global_value("RegExp"), [
          v("^[+]?(?:\\d+(?:\\.\\d*)?|\\.\\d+)(?:[eE][+-]?\\d+)?$"),
          v(""),
        ])
        if truthy(
            @host.checked(() => {
              fallback(
                fallback(
                  v(
                    !truthy(
                      call(
                        make(global_value("RegExp"), [v("^[1-9]\\d*$"), v("")]),
                        "test",
                        [coalesce(lookup(options, v("--element")), () => v(""))],
                      ),
                    ),
                  ),
                  () => {
                    v(
                      !truthy(
                        call(positive, "test", [
                          coalesce(lookup(options, v("--height")), () => v("")),
                        ]),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !truthy(
                      call(positive, "test", [
                        coalesce(lookup(options, v("--units-per-svg-unit")), () => {
                          v("")
                        }),
                      ]),
                    ),
                  )
                },
              )
            }),
          ) {
          return @host.reject(invoke(global_value("Error"), [usage]))
        }
        if truthy(
            @host.checked(() => {
              then_value(v(!same(lookup(options, v("--max-error")), undef())), () => {
                v(
                  !truthy(
                    call(positive, "test", [lookup(options, v("--max-error"))]),
                  ),
                )
              })
            }),
          ) {
          return @host.reject(invoke(global_value("Error"), [usage]))
        }
        if truthy(
            @host.checked(() => {
              then_value(
                v(!same(lookup(options, v("--opening-element")), undef())),
                () => {
                  v(
                    !truthy(
                      call(
                        make(global_value("RegExp"), [v("^[1-9]\\d*$"), v("")]),
                        "test",
                        [lookup(options, v("--opening-element"))],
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
              "importReferenceSvgProfile",
            ),
            [
              merge([
                obj([
                  ("text", text),
                  (
                    "element",
                    invoke(global_value("Number"), [
                      lookup(options, v("--element")),
                    ]),
                  ),
                  ("units", lookup(options, v("--units"))),
                  (
                    "units_per_svg_unit",
                    invoke(global_value("Number"), [
                      lookup(options, v("--units-per-svg-unit")),
                    ]),
                  ),
                  (
                    "coordinate_convention",
                    lookup(options, v("--coordinate-convention")),
                  ),
                  (
                    "height",
                    invoke(global_value("Number"), [
                      lookup(options, v("--height")),
                    ]),
                  ),
                  ("name", lookup(options, v("--name"))),
                ]),
                if truthy(
                    v(same(lookup(options, v("--opening-element")), undef())),
                  ) {
                  obj([])
                } else {
                  obj([
                    (
                      "opening_element",
                      invoke(global_value("Number"), [
                        lookup(options, v("--opening-element")),
                      ]),
                    ),
                  ])
                },
                obj([]),
                if truthy(v(same(lookup(options, v("--max-error")), undef()))) {
                  obj([])
                } else {
                  obj([
                    (
                      "max_error",
                      invoke(global_value("Number"), [
                        lookup(options, v("--max-error")),
                      ]),
                    ),
                  ])
                },
                obj([]),
              ]),
            ],
          )
          result_value
        })
        |> ignore
      }
      let output : V = @host.checked(() => {
        if truthy(
            call(
              sequence([v("inventory"), v("json"), v("import")]),
              "includes",
              [format],
            ),
          ) {
          combine(
            call(global_value("JSON"), "stringify", [
              if truthy(v(same(format, v("import")))) {
                prop(result_value, "svg_import")
              } else {
                result_value
              },
              absent,
              v(2),
            ]),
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
                      v("reference-svg-error")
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
