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
                          v("--instance"),
                          v("--a-vertex"),
                          v("--b-vertex"),
                          v("--length-mm"),
                          v("--expect-layout-sha256"),
                          v("--expect-geometry-sha256"),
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
                "usage: moonmold-reference-calibrate --input layout.json --instance id --a-vertex 0 --b-vertex 1 --length-mm number [--expect-layout-sha256 hash --expect-geometry-sha256 hash] [--format layout|json|obj|stl] [--output new-file]",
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
            v("--a-vertex"),
            v("--b-vertex"),
            v("--length-mm"),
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
      for key in entries(sequence([v("--a-vertex"), v("--b-vertex")])) {
        if truthy(
            @host.checked(() => {
              fallback(
                v(
                  !truthy(
                    call(
                      make(global_value("RegExp"), [
                        v("^(0|[1-9][0-9]*)$"),
                        v(""),
                      ]),
                      "test",
                      [lookup(options, key)],
                    ),
                  ),
                ),
                () => {
                  v(
                    !truthy(
                      call(global_value("Number"), "isSafeInteger", [
                        invoke(global_value("Number"), [lookup(options, key)]),
                      ]),
                    ),
                  )
                },
              )
            }),
          ) {
          return @host.reject(
            invoke(global_value("Error"), [
              v(string(key) + " requires a zero-based integer"),
            ]),
          )
        }
      }
      if truthy(
          @host.checked(() => {
            v(
              !truthy(
                call(
                  make(global_value("RegExp"), [
                    v("^[+]?(?:\\d+(?:\\.\\d*)?|\\.\\d+)(?:[eE][+-]?\\d+)?$"),
                    v(""),
                  ]),
                  "test",
                  [lookup(options, v("--length-mm"))],
                ),
              ),
            )
          }),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [
            v("--length-mm requires a positive decimal number"),
          ]),
        )
      }
      if truthy(
          @host.checked(() => {
            v(
              !same(
                call(global_value("Reflect"), "has", [
                  options,
                  v("--expect-layout-sha256"),
                ]),
                call(global_value("Reflect"), "has", [
                  options,
                  v("--expect-geometry-sha256"),
                ]),
              ),
            )
          }),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [
            v(
              "Supply both expected hashes, or neither to calibrate the supplied current file",
            ),
          ]),
        )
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
              prop(prop(api_bindings, "dependency_1"), "LAYOUT_MAX_FILE_BYTES"),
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
      let before : V = @host.checked(() => {
        invoke(
          prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
          [layout],
        )
      })
      let result_value : V = @host.checked(() => {
        invoke(
          prop(prop(api_bindings, "dependency_2"), "calibrateReferenceLayout"),
          [
            obj([
              ("layout", layout),
              (
                "endpoint_a",
                obj([
                  ("instance_id", lookup(options, v("--instance"))),
                  (
                    "vertex_index",
                    invoke(global_value("Number"), [
                      lookup(options, v("--a-vertex")),
                    ]),
                  ),
                ]),
              ),
              (
                "endpoint_b",
                obj([
                  ("instance_id", lookup(options, v("--instance"))),
                  (
                    "vertex_index",
                    invoke(global_value("Number"), [
                      lookup(options, v("--b-vertex")),
                    ]),
                  ),
                ]),
              ),
              (
                "target_distance_mm",
                invoke(global_value("Number"), [
                  lookup(options, v("--length-mm")),
                ]),
              ),
              (
                "expected_layout_sha256",
                coalesce(lookup(options, v("--expect-layout-sha256")), () => {
                  prop(before, "layout_sha256")
                }),
              ),
              (
                "expected_geometry_sha256",
                coalesce(lookup(options, v("--expect-geometry-sha256")), () => {
                  prop(before, "geometry_sha256")
                }),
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
                      v("reference-calibration-error")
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
