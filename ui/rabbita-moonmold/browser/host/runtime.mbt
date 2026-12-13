///|
/// Keep class-private state inaccessible to consumers of semantic adapters.
let slots : V = create("WeakMap", [])

///|
pub fn private_fields(receiver : V) -> V {
  let fields = call(slots, "get", [receiver])
  if exists(fields) {
    return fields
  }
  let fields = obj([])
  call_void(slots, "set", [receiver, fields])
  fields
}

///|
/// Preserve method receivers and variadic argument lists for event handlers.
pub fn wrap_method(handler : (V, V) -> V) -> V {
  create("Proxy", [
    v(() => ()),
    obj([
      ("apply", v((_ : V, receiver : V, args : V) => handler(receiver, args))),
    ]),
  ])
}

///|
pub fn async_iterator(stream : V) -> V {
  let key = prop(global_value("Symbol"), "asyncIterator")
  let iterator = call(global_value("Reflect"), "get", [stream, key])
  call(iterator, "call", [stream])
}
