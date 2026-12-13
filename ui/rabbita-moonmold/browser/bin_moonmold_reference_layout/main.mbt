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
                          v("--section-axis"),
                          v("--section-position"),
                          v("--placements"),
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
            make(global_value("Error"), [
              v(
                "usage: moonmold-reference-layout --input layout.json [--placements edited.csv] [--section-axis x|y|z --section-position mm] [--format json|layout|obj|stl|glb|placements-csv|svg|csv|dxf] [--output new-file]",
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
      if truthy(v(!truthy(lookup(options, v("--input"))))) {
        return @host.reject(
          make(global_value("Error"), [v("--input is required")]),
        )
      }
      let format : V = coalesce(lookup(options, v("--format")), () => v("json"))
      let is_section : V = @host.checked(() => {
        fallback(
          call(global_value("Reflect"), "has", [options, v("--section-axis")]),
          () => {
            call(global_value("Reflect"), "has", [
              options,
              v("--section-position"),
            ])
          },
        )
      })
      if truthy(
          then_value(lookup(options, v("--placements")), () => {
            fallback(is_section, () => v(same(format, v("placements-csv"))))
          }),
        ) {
        return @host.reject(
          make(global_value("Error"), [
            v(
              "Apply --placements with json, layout, obj, stl or glb output; section and table export must be separate",
            ),
          ]),
        )
      }
      if truthy(
          @host.checked(() => {
            then_value(is_section, () => {
              fallback(
                v(
                  !truthy(
                    call(global_value("Reflect"), "has", [
                      options,
                      v("--section-axis"),
                    ]),
                  ),
                ),
                () => {
                  v(
                    !truthy(
                      call(global_value("Reflect"), "has", [
                        options,
                        v("--section-position"),
                      ]),
                    ),
                  )
                },
              )
            })
          }),
        ) {
        return @host.reject(
          make(global_value("Error"), [
            v("Both --section-axis and --section-position are required"),
          ]),
        )
      }
      if truthy(
          @host.checked(() => {
            v(
              !truthy(
                call(
                  if truthy(is_section) {
                    sequence([v("json"), v("svg"), v("csv"), v("dxf")])
                  } else {
                    sequence([
                      v("json"),
                      v("layout"),
                      v("obj"),
                      v("stl"),
                      v("glb"),
                      v("placements-csv"),
                    ])
                  },
                  "includes",
                  [format],
                ),
              ),
            )
          }),
        ) {
        return @host.reject(
          make(global_value("Error"), [
            if truthy(is_section) {
              v("Section format must be json, svg, csv or dxf")
            } else {
              v(
                "Layout format must be json, layout, obj, stl, glb or placements-csv",
              )
            },
          ]),
        )
      }
      if truthy(
          @host.checked(() => {
            then_value(is_section, () => {
              v(
                !truthy(
                  call(
                    make(global_value("RegExp"), [
                      v("^[+-]?(?:\\d+(?:\\.\\d*)?|\\.\\d+)(?:[eE][+-]?\\d+)?$"),
                      v(""),
                    ]),
                    "test",
                    [lookup(options, v("--section-position"))],
                  ),
                ),
              )
            })
          }),
        ) {
        return @host.reject(
          make(global_value("Error"), [
            v("--section-position must be a decimal number in mm"),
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
              prop(prop(api_bindings, "dependency_1"), "LAYOUT_MAX_FILE_BYTES"),
            ),
          ),
        ) {
        return @host.reject(
          make(global_value("Error"), [v("Layout file exceeds 3000000 bytes")]),
        )
      }
      let text : V = wait(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "readFile"), [
          lookup(options, v("--input")),
          v("utf8"),
        ])
      })
      if truthy(
          @host.checked(() => {
            v(
              number(call(global_value("Buffer"), "byteLength", [text])) >
              number(
                prop(
                  prop(api_bindings, "dependency_1"),
                  "LAYOUT_MAX_FILE_BYTES",
                ),
              ),
            )
          }),
        ) {
        return @host.reject(
          make(global_value("Error"), [v("Layout file exceeds 3000000 bytes")]),
        )
      }
      let mut input : V = @host.checked(() => {
        call(global_value("JSON"), "parse", [text])
      })
      let mut edited : V = undef()
      if truthy(lookup(options, v("--placements"))) {
        if truthy(
            v(
              number(
                prop(
                  wait(() => {
                    invoke(prop(prop(api_bindings, "dependency_0"), "stat"), [
                      lookup(options, v("--placements")),
                    ])
                  }),
                  "size",
                ),
              ) >
              number(
                prop(prop(api_bindings, "dependency_3"), "PLACEMENTS_MAX_BYTES"),
              ),
            ),
          ) {
          return @host.reject(
            make(global_value("Error"), [v("Placement CSV exceeds 16000 bytes")]),
          )
        }
        let csv : V = call(
          make(global_value("TextDecoder"), [
            v("utf-8"),
            obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
          ]),
          "decode",
          [
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_0"), "readFile"), [
                lookup(options, v("--placements")),
              ])
            }),
          ],
        )
        @host.checked(() => {
          edited = invoke(
            prop(prop(api_bindings, "dependency_3"), "applyReferencePlacements"),
            [obj([("layout", input), ("csv", csv)])],
          )
          edited
        })
        |> ignore
        @host.checked(() => {
          input = prop(edited, "layout")
          input
        })
        |> ignore
      }
      let result_value : V = @host.checked(() => {
        if truthy(v(same(format, v("placements-csv")))) {
          invoke(
            prop(
              prop(api_bindings, "dependency_3"),
              "exportReferencePlacements",
            ),
            [input],
          )
        } else if truthy(v(same(format, v("glb")))) {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "exportReferenceLayoutGlb"),
            [input],
          )
        } else if truthy(is_section) {
          invoke(
            prop(prop(api_bindings, "dependency_4"), "sectionReferenceLayout"),
            [
              input,
              obj([
                ("axis", lookup(options, v("--section-axis"))),
                (
                  "position_mm",
                  invoke(global_value("Number"), [
                    lookup(options, v("--section-position")),
                  ]),
                ),
              ]),
            ],
          )
        } else {
          coalesce(edited, () => {
            invoke(
              prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
              [input],
            )
          })
        }
      })
      let output : V = @host.checked(() => {
        if truthy(v(same(format, v("placements-csv")))) {
          prop(result_value, "csv")
        } else if truthy(v(same(format, v("glb")))) {
          result_value
        } else if truthy(v(same(format, v("json")))) {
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
                      v("reference-layout-error")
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
