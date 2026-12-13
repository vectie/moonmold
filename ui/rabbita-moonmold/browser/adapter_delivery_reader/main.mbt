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
  string,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  fallback,
  then_value,
  type_name,
  scalar,
  throw_value,
  wrap_exception,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let names : Ref[V] = Ref(undef())

///|
let object_value : Ref[V] = Ref(undef())

///|
fn rows(value : V) -> V {
  let result_value : V = sequence([])
  let mut walk : V = undef()
  walk = v(fn(v_value : V, label : V, depth : V) -> V {
    if truthy(
        fallback(
          fallback(v(number(depth) > 16.0), () => {
            v(scalar(result_value, "length") >= 2048.0)
          }),
          () => v(scalar(label, "length") > 4096.0),
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [v("Report exceeds display bounds")]),
      )
    }
    if truthy(
        then_value(v(same(v(type_name(v_value)), v("string"))), () => {
          v(scalar(v_value, "length") > 16384.0)
        }),
      ) {
      return throw_value(
        make(global_value("Error"), [v("Report value exceeds display bounds")]),
      )
    }
    let entries_value : V = if truthy(
        fallback(invoke(object_value.val, [v_value]), () => {
          call(global_value("Array"), "isArray", [v_value])
        }),
      ) {
      call(global_value("Object"), "entries", [v_value])
    } else {
      sequence([])
    }
    if truthy(prop(entries_value, "length")) {
      for element_794 in entries(entries_value) {
        let group_794 : V = element_794
        let key : V = opt(group_794, "0")
        let child : V = opt(group_794, "1")
        invoke(walk, [
          child,
          if truthy(label) {
            v(string(label) + "." + string(key))
          } else {
            key
          },
          combine(depth, v(1)),
        ])
        |> ignore
      }
    } else {
      call(result_value, "push", [
        obj([
          ("label", label),
          (
            "value",
            if truthy(v(same(v(type_name(v_value)), v("string")))) {
              v_value
            } else {
              call(global_value("JSON"), "stringify", [v_value])
            },
          ),
        ]),
      ])
      |> ignore
    }
    undef()
  })
  invoke(walk, [value, v(""), v(0)]) |> ignore
  return result_value
}

///|
fn readable_delivery_reports(delivery : V) -> V {
  return call(names.val, "map", [
    v(fn(name : V) -> V {
      let file : V = call(prop(delivery, "files"), "find", [
        v(fn(item : V) -> V { return v(same(prop(item, "name"), name)) }),
      ])
      let result_value : V = obj([
        ("name", name),
        ("sha256", prop(file, "sha256")),
        ("status", v("unavailable")),
        (
          "message",
          v(
            "Interpretation unavailable: malformed, unsupported, or over display bounds. Download the exact retained member.",
          ),
        ),
        ("rows", sequence([])),
      ])
      let attempted = wrap_exception(() => {
        if truthy(v(number(prop(file, "bytes")) > 262144.0)) {
          return result_value
        }
        let value : V = call(global_value("JSON"), "parse", [prop(file, "text")])
        if truthy(
            v(
              !truthy(
                invoke(
                  prop(
                    prop(api_bindings, "dependency_0"),
                    "supportedDeliveryReport",
                  ),
                  [name, value, prop(delivery, "manifest")],
                ),
              ),
            ),
          ) {
          return result_value
        }
        return merge([
          obj([]),
          result_value,
          obj([
            ("status", v("available")),
            (
              "message",
              v(
                "Exact retained report fields. These findings do not establish human approval or physical qualification.",
              ),
            ),
            ("rows", rows(value)),
          ]),
        ])
      })
      match attempted {
        Ok(value) => return value
        Err(thrown) => {
          ignore(thrown)
          return result_value
        }
      }
    }),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  names.val = sequence([
    v("change-report.json"),
    v("loss-report.json"),
    v("validation.json"),
  ])
  object_value.val = v(fn(v_value : V) -> V {
    return then_value(
      then_value(v(!same(v_value, absent)), () => {
        v(same(v(type_name(v_value)), v("object")))
      }),
      () => v(!truthy(call(global_value("Array"), "isArray", [v_value]))),
    )
  })
  obj([("readableDeliveryReports", v(readable_delivery_reports))])
}
