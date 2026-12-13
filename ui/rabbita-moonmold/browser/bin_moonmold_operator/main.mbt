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
  lookup,
  truthy,
  string,
  number,
  combine,
  obj,
  merge,
  fallback,
  then_value,
  default_value,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
fn argument(name : V, arg_1 : V) -> V {
  let fallback_value : V = default_value(arg_1, () => absent)
  let index : V = call(prop(global_value("process"), "argv"), "indexOf", [name])
  return if truthy(
      then_value(v(number(index) >= 0.0), () => {
        lookup(prop(global_value("process"), "argv"), combine(index, v(1)))
      }),
    ) {
    lookup(prop(global_value("process"), "argv"), combine(index, v(1)))
  } else {
    fallback_value
  }
}

///|
let workspace_root : Ref[V] = Ref(undef())

///|
let port : Ref[V] = Ref(undef())

///|
let server : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  workspace_root.val = call(
    prop(prop(api_bindings, "dependency_0"), "default"),
    "resolve",
    [argument(v("--workspace"), call(global_value("process"), "cwd", []))],
  )
  port.val = invoke(global_value("Number"), [argument(v("--port"), v("4193"))])
  if truthy(
      fallback(
        fallback(
          v(!truthy(call(global_value("Number"), "isSafeInteger", [port.val]))),
          () => v(number(port.val) < 1.0),
        ),
        () => v(number(port.val) > 65535.0),
      ),
    ) {
    return throw_value(
      make(global_value("Error"), [
        v("--port must be an integer from 1 through 65535"),
      ]),
    )
  }
  server.val = invoke(
    prop(prop(api_bindings, "dependency_1"), "createOperatorServer"),
    [obj([("workspaceRoot", workspace_root.val)])],
  )
  call(server.val, "listen", [
    port.val,
    v("127.0.0.1"),
    v(fn() -> V {
      call(prop(global_value("process"), "stdout"), "write", [
        v(
          string(
            call(global_value("JSON"), "stringify", [
              obj([
                ("contract_id", v("moonmold.operator-listener.v1")),
                ("url", v("http://127.0.0.1:" + string(port.val))),
                ("workspace_root", workspace_root.val),
                ("physical_authority", v(false)),
              ]),
            ]),
          ) +
          "\n",
        ),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  obj([])
}
