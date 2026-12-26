///|
using @host {type V, v, prop, call, invoke, global_value, put, undef}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  let worker = global_value("self")
  let solve = prop(prop(bindings, "dependency_0"), "solve")
  put(
    worker,
    "onmessage",
    v(fn(e : V) {
      let result = invoke(solve, [prop(e, "data")])
      call(worker, "postMessage", [
        call(global_value("JSON"), "parse", [result]),
      ])
      |> ignore
    }),
  )
  |> ignore
  undef()
}
