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
  type_name,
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
                          v("--input-format"),
                          v("--units"),
                          v("--name"),
                          v("--format"),
                          v("--output"),
                          v("--transform"),
                          v("--section-axis"),
                          v("--section-position-mm"),
                          v("--parts"),
                          v("--source"),
                          v("--nodes"),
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
                "usage: moonmold-reference-mesh (--input mesh.obj|mesh.stl|mesh.ply|scene.glb --units mm|cm|m|in [--parts object-1,group-2] | --source saved.source.json) [--input-format obj|stl|ply|glb] [--nodes 0,2] [--name reference] [--transform recipe.json] [--section-axis x|y|z --section-position-mm number] [--format json|obj|stl|source|parts (mesh) or json|svg|csv|dxf (section)] [--output new-file]",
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
      let mut input : V = undef()
      let mut decode : V = undef()
      decode = v(fn(bytes : V) -> V {
        return call(
          make(global_value("TextDecoder"), [
            v("utf-8"),
            obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
          ]),
          "decode",
          [bytes],
        )
      })
      if truthy(lookup(options, v("--source"))) {
        if truthy(
            @host.checked(() => {
              call(
                sequence([
                  v("--input"),
                  v("--input-format"),
                  v("--units"),
                  v("--name"),
                  v("--parts"),
                  v("--nodes"),
                ]),
                "some",
                [
                  v(fn(key : V) -> V {
                    return v(!same(lookup(options, key), undef()))
                  }),
                ],
              )
            }),
          ) {
          return @host.reject(
            make(global_value("Error"), [
              v(
                "--source cannot be combined with source overrides; edit the saved source explicitly",
              ),
            ]),
          )
        }
        if truthy(
            v(
              number(
                prop(
                  wait(() => {
                    invoke(prop(prop(api_bindings, "dependency_0"), "stat"), [
                      lookup(options, v("--source")),
                    ])
                  }),
                  "size",
                ),
              ) >
              2500000.0,
            ),
          ) {
          return @host.reject(
            make(global_value("Error"), [
              v("Saved source exceeds 2500000 bytes"),
            ]),
          )
        }
        ({
          input = call(global_value("JSON"), "parse", [
            invoke(decode, [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_0"), "readFile"), [
                  lookup(options, v("--source")),
                ])
              }),
            ]),
          ])
          input
        })
        |> ignore
        if truthy(
            @host.checked(() => {
              fallback(
                fallback(
                  fallback(
                    fallback(v(!truthy(input)), () => {
                      v(!same(v(type_name(input)), v("object")))
                    }),
                    () => call(global_value("Array"), "isArray", [input]),
                  ),
                  () => {
                    v(
                      !truthy(
                        call(sequence([v("obj"), v("glb")]), "includes", [
                          prop(input, "input_format"),
                        ]),
                      ),
                    )
                  },
                ),
                () => {
                  call(call(global_value("Object"), "keys", [input]), "some", [
                    v(fn(key : V) -> V {
                      return v(
                        !truthy(
                          call(
                            sequence([
                              v("input_format"),
                              v("units"),
                              v("name"),
                              v("text"),
                              v("part_ids"),
                              v("data_base64"),
                              v("node_ids"),
                            ]),
                            "includes",
                            [key],
                          ),
                        ),
                      )
                    }),
                  ])
                },
              )
            }),
          ) {
          return @host.reject(
            make(global_value("Error"), [
              v(
                "Saved source must be an OBJ or GLB source object with original data and units",
              ),
            ]),
          )
        }
      } else {
        if truthy(v(!truthy(lookup(options, v("--input"))))) {
          return @host.reject(
            make(global_value("Error"), [v("--input or --source is required")]),
          )
        }
        let extension_value : V = @host.checked(() => {
          call(
            call(
              invoke(prop(prop(api_bindings, "dependency_1"), "extname"), [
                lookup(options, v("--input")),
              ]),
              "toLowerCase",
              [],
            ),
            "slice",
            [v(1)],
          )
        })
        let input_format : V = @host.checked(() => {
          coalesce(lookup(options, v("--input-format")), () => {
            if truthy(
                call(sequence([v("stl"), v("ply"), v("glb")]), "includes", [
                  extension_value,
                ]),
              ) {
              extension_value
            } else {
              v("obj")
            }
          })
        })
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
              400000.0,
            ),
          ) {
          return @host.reject(
            make(global_value("Error"), [
              v("Reference input exceeds 400000 bytes"),
            ]),
          )
        }
        let bytes : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_0"), "readFile"), [
            lookup(options, v("--input")),
          ])
        })
        @host.checked(() => {
          input = merge([
            obj([]),
            if truthy(
                call(sequence([v("stl"), v("ply"), v("glb")]), "includes", [
                  input_format,
                ]),
              ) {
              obj([("data_base64", call(bytes, "toString", [v("base64")]))])
            } else {
              obj([("text", invoke(decode, [bytes]))])
            },
            obj([
              ("input_format", input_format),
              ("units", lookup(options, v("--units"))),
              ("name", lookup(options, v("--name"))),
            ]),
          ])
          input
        })
        |> ignore
        if truthy(v(!same(lookup(options, v("--nodes")), undef()))) {
          if truthy(
              @host.checked(() => {
                v(
                  !truthy(
                    call(
                      make(global_value("RegExp"), [
                        v("^(0|[1-9][0-9]*)(,(0|[1-9][0-9]*))*$"),
                        v(""),
                      ]),
                      "test",
                      [lookup(options, v("--nodes"))],
                    ),
                  ),
                )
              }),
            ) {
            return @host.reject(
              make(global_value("Error"), [
                v("--nodes requires comma-separated zero-based node indices"),
              ]),
            )
          }
          @host.checked(() => {
            put(
              input,
              "node_ids",
              call(
                call(lookup(options, v("--nodes")), "split", [v(",")]),
                "map",
                [global_value("Number")],
              ),
            )
          })
          |> ignore
        }
        if truthy(v(!same(lookup(options, v("--parts")), undef()))) {
          @host.checked(() => {
            put(
              input,
              "part_ids",
              call(lookup(options, v("--parts")), "split", [v(",")]),
            )
          })
          |> ignore
        }
      }
      if truthy(lookup(options, v("--transform"))) {
        put(
          input,
          "transform",
          call(global_value("JSON"), "parse", [
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_0"), "readFile"), [
                lookup(options, v("--transform")),
                v("utf8"),
              ])
            }),
          ]),
        )
        |> ignore
      }
      let slicing : V = fallback(
        v(!same(lookup(options, v("--section-axis")), undef())),
        () => v(!same(lookup(options, v("--section-position-mm")), undef())),
      )
      if truthy(slicing) {
        let position : V = lookup(options, v("--section-position-mm"))
        if truthy(
            @host.checked(() => {
              fallback(v(!truthy(position)), () => {
                v(
                  !truthy(
                    call(
                      make(global_value("RegExp"), [
                        v("^[+-]?(?:\\d+\\.?\\d*|\\.\\d+)(?:[eE][+-]?\\d+)?$"),
                        v(""),
                      ]),
                      "test",
                      [position],
                    ),
                  ),
                )
              })
            }),
          ) {
          return @host.reject(
            make(global_value("Error"), [
              v(
                "--section-position-mm requires a finite decimal number and --section-axis",
              ),
            ]),
          )
        }
        @host.checked(() => {
          put(
            input,
            "section",
            obj([
              ("axis", lookup(options, v("--section-axis"))),
              ("position_mm", invoke(global_value("Number"), [position])),
            ]),
          )
        })
        |> ignore
      }
      let mesh : V = @host.checked(() => {
        if truthy(slicing) {
          invoke(
            prop(prop(api_bindings, "dependency_4"), "sectionReferenceMesh"),
            [input],
          )
        } else if truthy(prop(input, "transform")) {
          invoke(
            prop(prop(api_bindings, "dependency_3"), "transformReferenceMesh"),
            [input],
          )
        } else {
          invoke(
            prop(prop(api_bindings, "dependency_2"), "importReferenceMesh"),
            [input],
          )
        }
      })
      let format : V = coalesce(lookup(options, v("--format")), () => v("json"))
      let formats : V = if truthy(slicing) {
        sequence([v("json"), v("svg"), v("csv"), v("dxf")])
      } else {
        sequence([v("json"), v("obj"), v("stl"), v("source"), v("parts")])
      }
      if truthy(
          @host.checked(() => v(!truthy(call(formats, "includes", [format])))),
        ) {
        return @host.reject(
          make(global_value("Error"), [
            v(
              "--format must be " +
              string(call(formats, "join", [v(", ")])) +
              " for this operation",
            ),
          ]),
        )
      }
      if truthy(
          then_value(v(same(format, v("parts"))), () => {
            v(!truthy(prop(mesh, "obj_parts")))
          }),
        ) {
        return @host.reject(
          make(global_value("Error"), [v("--format parts requires OBJ input")]),
        )
      }
      if truthy(
          then_value(v(same(format, v("source"))), () => {
            v(!truthy(prop(mesh, "source")))
          }),
        ) {
        return @host.reject(
          make(global_value("Error"), [
            v("--format source requires OBJ or GLB input"),
          ]),
        )
      }
      let data : V = if truthy(v(same(format, v("source")))) {
        prop(mesh, "source")
      } else if truthy(v(same(format, v("parts")))) {
        obj([
          ("source_sha256", prop(mesh, "source_sha256")),
          ("source_units", prop(mesh, "source_units")),
          ("catalog_units", v("mm")),
          ("obj_parts", prop(mesh, "obj_parts")),
        ])
      } else {
        mesh
      }
      let output : V = @host.checked(() => {
        if truthy(
            call(sequence([v("json"), v("source"), v("parts")]), "includes", [
              format,
            ]),
          ) {
          combine(
            call(global_value("JSON"), "stringify", [data, absent, v(2)]),
            v("\n"),
          )
        } else {
          lookup(prop(mesh, "exports"), format)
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
            v(
              string(
                call(global_value("JSON"), "stringify", [
                  obj([
                    (
                      "code",
                      coalesce(prop(error_value, "code"), () => {
                        v("reference-mesh-error")
                      }),
                    ),
                    ("message", prop(error_value, "message")),
                  ]),
                ]),
              ) +
              "\n",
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
