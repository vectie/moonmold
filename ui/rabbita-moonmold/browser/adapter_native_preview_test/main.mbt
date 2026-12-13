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
  combine,
  obj,
  merge,
  sequence,
  wait,
  promise,
  scalar,
}

///|
let api_bindings : V = obj([])

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "native preview selects local definitions and editable verification requires every companion",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let root : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
            call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
              call(
                prop(prop(api_bindings, "dependency_3"), "default"),
                "tmpdir",
                [],
              ),
              v("design-"),
            ]),
          ])
        })
        @host.checked(() => {
          call(t, "after", [
            v(fn() -> V {
              return invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
                root,
                obj([("recursive", v(true)), ("force", v(true))]),
              ])
            }),
          ])
        })
        |> ignore
        let source : V = @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_4"), "default"), "resolve", [
            v("ui/workbench/design/example.json"),
          ])
        })
        let request : V = call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
              source,
            ])
          }),
        ])
        let preview : V = call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_6"), "nativePreview"), [
              root,
              obj([
                ("request", request),
                ("names", sequence([v("leg"), v("space")])),
              ]),
            ])
          }),
        ])
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            v(
              scalar(
                prop(prop(prop(preview, "leg"), "mesh"), "triangles"),
                "length",
              ) >=
              12.0,
            ),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(preview, "leg"), "volume_mm3"),
            v(9600),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(preview, "deck"),
            undef(),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(preview, "space"), "volume_mm3"),
            undef(),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "readdir"), [root])
          }),
          sequence([]),
        ])
        |> ignore
        let bin : V = @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_4"), "default"), "resolve", [
            v("_build/native/release/build/cmd/native_cad/native_cad.exe"),
          ])
        })
        let run : V = v(fn(verb : V) -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_5"), "execFileSync"),
            [bin, sequence([verb, source, root]), obj([("stdio", v("pipe"))])],
          )
        })
        @host.checked(() => invoke(run, [v("batch")])) |> ignore
        @host.checked(() => invoke(run, [v("verify-editable")])) |> ignore
        let assembly : V = @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
            root,
            v("assembly.json"),
          ])
        })
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [assembly])
        })
        |> ignore
        @host.checked(() => invoke(run, [v("verify")])) |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V { return invoke(run, [v("verify-editable")]) }),
            make(global_value("RegExp"), [v("assembly.json"), v("")]),
          ])
        })
        |> ignore
        let changed : V = @host.checked(() => {
          invoke(global_value("structuredClone"), [prop(request, "assembly")])
        })
        ({
          let prior = prop(
            prop(
              prop(lookup(prop(changed, "instances"), v(0)), "frame"),
              "origin",
            ),
            "z",
          )
          put(
            prop(
              prop(lookup(prop(changed, "instances"), v(0)), "frame"),
              "origin",
            ),
            "z",
            combine(
              prop(
                prop(
                  prop(lookup(prop(changed, "instances"), v(0)), "frame"),
                  "origin",
                ),
                "z",
              ),
              v(1),
            ),
          )
          |> ignore
          prior
        })
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
            assembly,
            call(global_value("JSON"), "stringify", [changed]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V { return invoke(run, [v("verify-editable")]) }),
            make(global_value("RegExp"), [v("assembly.json"), v("")]),
          ])
        })
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
            assembly,
            call(global_value("JSON"), "stringify", [prop(request, "assembly")]),
          ])
        })
        |> ignore
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
            call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
              root,
              v("leg.recipe.json"),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V { return invoke(run, [v("verify-editable")]) }),
            make(global_value("RegExp"), [v("leg.recipe.json"), v("")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
