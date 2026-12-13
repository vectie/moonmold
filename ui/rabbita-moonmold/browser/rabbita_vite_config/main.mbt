///|
using @host {type V, v, prop, invoke, obj, merge}

///|
let api_bindings : V = obj([])

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([
    (
      "default",
      invoke(prop(prop(api_bindings, "dependency_0"), "defineConfig"), [
        obj([
          ("appType", v("spa")),
          (
            "server",
            obj([
              ("port", v(4194)),
              ("proxy", obj([("/api", v("http://127.0.0.1:4193"))])),
            ]),
          ),
          ("build", obj([("outDir", v("dist")), ("emptyOutDir", v(true))])),
        ]),
      ]),
    ),
  ])
}
