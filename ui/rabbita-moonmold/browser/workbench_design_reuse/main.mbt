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
  put,
  truthy,
  number,
  same,
  combine,
  obj,
  merge,
  fallback,
  coalesce,
  default_value,
}

///|
let api_bindings : V = obj([])

///|
let comparisons : Ref[V] = Ref(undef())

///|
let selections : Ref[V] = Ref(undef())

///|
fn retain_trial(row : V, observations : V, head : V) -> V {
  call(comparisons.val, "set", [
    row,
    invoke(global_value("structuredClone"), [
      call(observations, "filter", [
        v(fn(e : V) -> V {
          return v(same(prop(prop(e, "observation"), "revision"), head))
        }),
      ]),
    ]),
  ])
  |> ignore
  undef()
}

///|
fn select_trial(row : V, action : V) -> V {
  let entries_value : V = call(comparisons.val, "get", [row])
  if truthy(entries_value) {
    call(selections.val, "set", [action, entries_value]) |> ignore
  }
  return action
}

///|
fn trial_for(actions : V) -> V {
  let choice : V = call(actions, "find", [
    prop(prop(api_bindings, "dependency_0"), "isChoice"),
  ])
  let entries_value : V = call(selections.val, "get", [choice])
  if truthy(opt(entries_value, "length")) {
    return obj([
      ("entries", entries_value),
      ("index", prop(choice, "index")),
      ("proposal_sha256", prop(choice, "sha256")),
    ])
  }
  undef()
}

///|
#export_name("ctor__MeshCache__Object__2")
pub fn mesh_cache_init(receiver : V, source : V, input_1 : V) -> V {
  let limit : V = default_value(input_1, () => v(16.0 * 1024.0 * 1024.0))
  ignore(
    put(@host.private_fields(receiver), "items", make(global_value("Map"), [])),
  )
  ignore(put(@host.private_fields(receiver), "bytes", v(0)))
  put(receiver, "source", source) |> ignore
  put(receiver, "limit", limit) |> ignore
  undef()
}

///|
#export_name("get__MeshCache__bytes__0")
pub fn mesh_cache_get_bytes(receiver : V) -> V {
  return prop(@host.private_fields(receiver), "bytes")
}

///|
fn mesh_cache_drop(receiver : V, name : V) -> V {
  put(
    @host.private_fields(receiver),
    "bytes",
    v(
      number(prop(@host.private_fields(receiver), "bytes")) -
      number(
        coalesce(
          opt(
            call(prop(@host.private_fields(receiver), "items"), "get", [name]),
            "byteLength",
          ),
          () => v(0),
        ),
      ),
    ),
  )
  |> ignore
  call(prop(@host.private_fields(receiver), "items"), "delete", [name])
  |> ignore
  undef()
}

///|
#export_name("method__MeshCache__put__2")
pub fn mesh_cache_put_value(receiver : V, name : V, mesh : V) -> V {
  mesh_cache_drop(receiver, name) |> ignore
  if truthy(
      fallback(prop(mesh, "overview"), () => {
        v(!truthy(opt(prop(mesh, "triangles"), "length")))
      }),
    ) {
    return undef()
  }
  let data : V = call(make(global_value("TextEncoder"), []), "encode", [
    call(global_value("JSON"), "stringify", [mesh]),
  ])
  if truthy(
      v(number(prop(data, "byteLength")) > number(prop(receiver, "limit"))),
    ) {
    return undef()
  }
  while truthy(
          fallback(
            v(
              number(
                combine(
                  prop(@host.private_fields(receiver), "bytes"),
                  prop(data, "byteLength"),
                ),
              ) >
              number(prop(receiver, "limit")),
            ),
            () => {
              v(
                number(
                  prop(prop(@host.private_fields(receiver), "items"), "size"),
                ) >=
                32.0,
              )
            },
          ),
        ) {
    mesh_cache_drop(
      receiver,
      prop(
        call(
          call(prop(@host.private_fields(receiver), "items"), "keys", []),
          "next",
          [],
        ),
        "value",
      ),
    )
    |> ignore
  }
  call(prop(@host.private_fields(receiver), "items"), "set", [name, data])
  |> ignore
  put(
    @host.private_fields(receiver),
    "bytes",
    combine(
      prop(@host.private_fields(receiver), "bytes"),
      prop(data, "byteLength"),
    ),
  )
  |> ignore
  undef()
}

///|
#export_name("method__MeshCache__get__2")
pub fn mesh_cache_get_value(receiver : V, name : V, key : V) -> V {
  let data : V = call(prop(@host.private_fields(receiver), "items"), "get", [
    name,
  ])
  if truthy(v(!truthy(data))) {
    return undef()
  }
  let item : V = call(global_value("JSON"), "parse", [
    call(make(global_value("TextDecoder"), []), "decode", [data]),
  ])
  if truthy(v(!same(prop(item, "key"), key))) {
    mesh_cache_drop(receiver, name) |> ignore
    return undef()
  }
  call(prop(@host.private_fields(receiver), "items"), "delete", [name])
  |> ignore
  call(prop(@host.private_fields(receiver), "items"), "set", [name, data])
  |> ignore
  return item
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  comparisons.val = make(global_value("WeakMap"), [])
  selections.val = make(global_value("WeakMap"), [])
  obj([
    ("retainTrial", v(retain_trial)),
    ("selectTrial", v(select_trial)),
    ("trialFor", v(trial_for)),
  ])
}
