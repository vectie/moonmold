///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  opt,
  call,
  invoke,
  make,
  truthy,
  number,
  same,
  obj,
  merge,
  sequence,
  fallback,
  then_value,
  optional_method,
  optional_lookup,
  type_name,
  wait,
  promise,
  scalar,
  wrap_async,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
let run : Ref[V] = Ref(undef())

///|
let root : Ref[V] = Ref(undef())

///|
fn native_preview(workspace : V, input : V) -> V {
  promise(() => {
    if truthy(
        @host.checked(() => {
          fallback(
            fallback(
              fallback(
                v(
                  !truthy(
                    call(global_value("Array"), "isArray", [opt(input, "names")]),
                  ),
                ),
                () => v(scalar(prop(input, "names"), "length") > 640.0),
              ),
              () => {
                v(
                  !truthy(
                    call(prop(input, "names"), "every", [
                      v(fn(name : V) -> V {
                        return then_value(
                          v(same(v(type_name(name)), v("string"))),
                          () => {
                            call(
                              make(global_value("RegExp"), [
                                v("^[a-zA-Z0-9_-]{1,64}$"),
                                v(""),
                              ]),
                              "test",
                              [name],
                            )
                          },
                        )
                      }),
                    ]),
                  ),
                )
              },
            ),
            () => {
              v(
                !same(
                  opt(prop(input, "request"), "schema"),
                  v("vectie.moonmold.native-cad.batch.v1"),
                ),
              )
            },
          )
        }),
      ) {
      return @host.reject(
        make(prop(prop(api_bindings, "dependency_5"), "AdapterRejection"), [
          v("invalid-preview"),
          v("Select a native batch and its definition names."),
        ]),
      )
    }
    let dir : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
        invoke(prop(prop(api_bindings, "dependency_3"), "join"), [
          workspace,
          v(".moonmold-preview-"),
        ]),
      ])
    })
    let attempted = wrap_async(() => {
      let source : V = @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_3"), "join"), [
          dir,
          v("input.json"),
        ])
      })
      let target : V = @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_3"), "join"), [
          dir,
          v("mesh.json"),
        ])
      })
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
          source,
          call(global_value("JSON"), "stringify", [input]),
          obj([("flag", v("wx"))]),
        ])
      })
      |> ignore
      let attempted = wrap_async(() => {
        wait(() => {
          invoke(run.val, [
            v("moon"),
            sequence([
              v("run"),
              v("--target"),
              v("native"),
              v("--release"),
              v("cmd/native_cad"),
              v("--"),
              v("preview"),
              source,
              target,
            ]),
            obj([
              ("cwd", root.val),
              ("timeout", v(90000)),
              ("maxBuffer", v(65536)),
            ]),
          ])
        })
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          let reason : V = @host.checked(() => {
            optional_lookup(
              optional_method(prop(error_value, "stderr"), "match", [
                make(global_value("RegExp"), [
                  v(
                    "(?:invalid (?:part|envelope|assembly|native CAD)[^\"\\n]*|unknown preview definition|open mesh: [\\w-]+|select fewer definitions for preview)",
                  ),
                  v(""),
                ]),
              ]),
              v(0),
            )
          })
          return @host.reject(
            make(prop(prop(api_bindings, "dependency_5"), "AdapterRejection"), [
              v("preview-failed"),
              fallback(reason, () => {
                v(
                  "Native CAD preview failed. Check the recipe, dimensions and local MoonBit installation.",
                )
              }),
            ]),
          )
        }
      }
      if truthy(
          v(
            number(
              prop(
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_2"), "stat"), [
                    target,
                  ])
                }),
                "size",
              ),
            ) >
            64000000.0,
          ),
        ) {
        return @host.reject(
          make(prop(prop(api_bindings, "dependency_5"), "AdapterRejection"), [
            v("preview-limit"),
            v("Preview exceeds the mesh budget."),
          ]),
        )
      }
      return wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [target])
      })
    })
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
        dir,
        obj([("recursive", v(true)), ("force", v(true))]),
      ])
    })
    |> ignore
    match attempted {
      Ok(value) => return value
      Err(thrown) => return @host.reject(thrown)
    }
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  run.val = invoke(prop(prop(api_bindings, "dependency_1"), "promisify"), [
    prop(prop(api_bindings, "dependency_0"), "execFile"),
  ])
  root.val = invoke(prop(prop(api_bindings, "dependency_4"), "fileURLToPath"), [
    make(global_value("URL"), [
      v("../"),
      prop(prop(api_bindings, "meta"), "url"),
    ]),
  ])
  obj([("nativePreview", v(native_preview))])
}
