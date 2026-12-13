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
  truthy,
  string,
  same,
  obj,
  merge,
  sequence,
  spread,
  then_value,
  wait,
  promise,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let handle : Ref[V] = Ref(undef())

///|
let lines : Ref[V] = Ref(undef())

///|
let pending : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  promise(() => {
    handle.val = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "createMcpHandler"), [])
    })
    lines.val = @host.checked(() => {
      call(
        prop(prop(api_bindings, "dependency_0"), "default"),
        "createInterface",
        [
          obj([
            ("input", prop(global_value("process"), "stdin")),
            ("crlfDelay", global_value("Infinity")),
          ]),
        ],
      )
    })
    pending.val = @host.checked(() => make(global_value("Set"), []))
    let stream = @host.async_iterator(lines.val)
    while true {
      let next_entry = wait(() => call(stream, "next", []))
      if truthy(prop(next_entry, "done")) {
        break
      }
      let line = prop(next_entry, "value")
      if truthy(@host.checked(() => v(!truthy(call(line, "trim", []))))) {
        continue
      }
      let mut message : V = undef()
      let attempted = wrap_async(() => {
        @host.checked(() => {
          message = call(global_value("JSON"), "parse", [line])
          message
        })
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          ignore(thrown)
          @host.checked(() => {
            call(prop(global_value("process"), "stdout"), "write", [
              v(
                string(
                  call(global_value("JSON"), "stringify", [
                    obj([
                      ("jsonrpc", v("2.0")),
                      ("id", absent),
                      (
                        "error",
                        obj([
                          ("code", v(-32700.0)),
                          ("message", v("Parse error")),
                        ]),
                      ),
                    ]),
                  ]),
                ) +
                "\n",
              ),
            ])
          })
          |> ignore
          continue
        }
      }
      let task : V = @host.checked(() => {
        call(invoke(handle.val, [message]), "then", [
          v(fn(response : V) -> V {
            if truthy(
                then_value(v(!same(response, absent)), () => {
                  v(!same(response, undef()))
                }),
              ) {
              call(prop(global_value("process"), "stdout"), "write", [
                v(
                  string(call(global_value("JSON"), "stringify", [response])) +
                  "\n",
                ),
              ])
              |> ignore
            }
            undef()
          }),
        ])
      })
      @host.checked(() => call(pending.val, "add", [task])) |> ignore
      @host.checked(() => {
        call(task, "finally", [
          v(fn() -> V { return call(pending.val, "delete", [task]) }),
        ])
      })
      |> ignore
    }
    wait(() => {
      call(global_value("Promise"), "allSettled", [
        sequence(
          spread([v(call(global_value("Array"), "from", [pending.val]))]).cast(),
        ),
      ])
    })
    |> ignore
    obj([])
  })
}
