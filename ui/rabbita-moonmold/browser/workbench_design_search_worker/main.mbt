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
  same,
  obj,
  merge,
  entries,
  then_value,
  wrap_exception,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
let surfaces : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  surfaces.val = make(global_value("Map"), [])
  put(
    global_value("self"),
    "onmessage",
    v(fn(arg_0 : V) -> V {
      let group_182 : V = arg_0
      let group_190 : V = prop(group_182, "data")
      let updates : V = prop(group_190, "updates")
      let check : V = prop(group_190, "check")
      let attempted = wrap_exception(() => {
        for key in entries(call(surfaces.val, "keys", [])) {
          if truthy(
              then_value(v(!same(key, prop(check, "id"))), () => {
                v(!same(key, prop(check, "other")))
              }),
            ) {
            call(surfaces.val, "delete", [key]) |> ignore
          }
        }
        for element_352 in entries(updates) {
          let group_352 : V = element_352
          let id : V = prop(group_352, "id")
          let vertices : V = prop(group_352, "vertices")
          let triangles : V = prop(group_352, "triangles")
          call(surfaces.val, "set", [
            id,
            call(triangles, "map", [
              v(fn(t : V) -> V {
                return call(t, "map", [
                  v(fn(k : V) -> V { return lookup(vertices, k) }),
                ])
              }),
            ]),
          ])
          |> ignore
        }
        call(global_value("self"), "postMessage", [
          obj([
            (
              "result",
              invoke(
                prop(prop(api_bindings, "dependency_0"), "inspectSurfaces"),
                [
                  call(surfaces.val, "get", [prop(check, "id")]),
                  call(surfaces.val, "get", [prop(check, "other")]),
                  check,
                ],
              ),
            ),
          ]),
        ])
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let e = thrown
          call(global_value("self"), "postMessage", [
            obj([("error", prop(e, "message"))]),
          ])
          |> ignore
        }
      }
      undef()
    }),
  )
  |> ignore
  obj([])
}
