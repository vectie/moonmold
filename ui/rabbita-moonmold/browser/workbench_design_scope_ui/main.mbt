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
  lookup,
  truthy,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  coalesce,
  wrap_exception,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
let axes : Ref[V] = Ref(undef())

///|
fn read_rect(input : V) -> V {
  if truthy(v(!truthy(call(prop(input, "value"), "trim", [])))) {
    return sequence([])
  }
  return call(
    call(call(prop(input, "value"), "trim", []), "split", [
      make(global_value("RegExp"), [v("[,，\\s]+"), v("")]),
    ]),
    "map",
    [global_value("Number")],
  )
}

///|
fn extent(parent : V, axis : V, label : V) -> V {
  let input : V = invoke(prop(prop(api_bindings, "dependency_0"), "field"), [
    parent,
    label,
    v(""),
    v("text"),
  ])
  let hint : V = invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    parent,
    v("small"),
  ])
  let update : V = v(fn() -> V {
    let group_530 : V = call(
      invoke(prop(prop(api_bindings, "dependency_1"), "planeAxes"), [
        prop(axis, "value"),
      ]),
      "map",
      [v(fn(x : V) -> V { return call(x, "toUpperCase", []) })],
    )
    let u : V = opt(group_530, "0")
    let v_value : V = opt(group_530, "1")
    put(
      hint,
      "textContent",
      combine(
        call(
          sequence([
            combine(u, v(" min")),
            combine(v_value, v(" min")),
            combine(u, v(" max")),
            combine(v_value, v(" max")),
          ]),
          "join",
          [v(", ")],
        ),
        v(" · mm"),
      ),
    )
    |> ignore
    undef()
  })
  call(axis, "addEventListener", [v("change"), update]) |> ignore
  invoke(update, []) |> ignore
  return input
}

///|
fn scope_fields(group_value : V, state : V, id : V) -> V {
  let details : V = invoke(
    prop(prop(api_bindings, "dependency_0"), "element"),
    [group_value, v("details")],
  )
  invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    details,
    v("summary"),
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("Representation and datums"),
      v("几何用途与基准面"),
    ]),
  ])
  |> ignore
  let roles : V = sequence([
    v("model"),
    v("envelope"),
    v("outline"),
    v("section"),
    v("unspecified"),
  ])
  let names : V = invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
    sequence([
      v("Full model"),
      v("Envelope"),
      v("Outline"),
      v("Cropped section"),
      v("Unspecified"),
    ]),
    sequence([
      v("完整模型"),
      v("占位体"),
      v("轮廓示意"),
      v("局部剖面"),
      v("未指定"),
    ]),
  ])
  let pick : V = invoke(prop(prop(api_bindings, "dependency_0"), "select"), [
    details,
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("Use as"),
      v("几何用途"),
    ]),
    call(roles, "map", [
      v(fn(k : V, i : V) -> V { return sequence([k, lookup(names, i)]) }),
    ]),
  ])
  put(
    pick,
    "value",
    invoke(prop(prop(api_bindings, "dependency_1"), "role"), [state, id]),
  )
  |> ignore
  for
    element_1325 in entries(
      call(global_value("Object"), "entries", [
        coalesce(lookup(prop(state, "datums"), id), () => obj([])),
      ]),
    ) {
    let group_1325 : V = element_1325
    let axis : V = opt(group_1325, "0")
    let d : V = opt(group_1325, "1")
    let origin : V = prop(
      prop(
        lookup(
          prop(prop(prop(state, "request"), "assembly"), "instances"),
          call(prop(state, "ids"), "indexOf", [id]),
        ),
        "frame",
      ),
      "origin",
    )
    let mut coordinate : V = undef()
    let attempted = wrap_exception(() => {
      ({
        coordinate = combine(
          prop(
            invoke(prop(prop(api_bindings, "dependency_1"), "placedDatum"), [
              d, origin, axis,
            ]),
            "level",
          ),
          v(" mm"),
        )
        coordinate
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        ignore(thrown)
        ({
          coordinate = invoke(
            prop(prop(api_bindings, "dependency_0"), "local"),
            [v("Redefine datum"), v("请重新定义基准面")],
          )
          coordinate
        })
        |> ignore
      }
    }
    invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
      details,
      v("p"),
      combine(
        combine(
          combine(
            combine(prop(d, "name"), v(" · ")),
            call(axis, "toUpperCase", []),
          ),
          v(" = "),
        ),
        coordinate,
      ),
    ])
    |> ignore
  }
  let add : V = invoke(prop(prop(api_bindings, "dependency_0"), "field"), [
    details,
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("Define nominal plane"),
      v("定义名义基准面"),
    ]),
    v(""),
    v("checkbox"),
  ])
  let plane : V = invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    details,
    v("div"),
  ])
  put(plane, "hidden", v(true)) |> ignore
  put(
    add,
    "onchange",
    v(fn() -> V {
      return put(plane, "hidden", v(!truthy(prop(add, "checked"))))
    }),
  )
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "element"), [
    plane,
    v("p"),
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v(
        "Use declared world dimensions. The plane follows translation. Editing its shape clears it.",
      ),
      v(
        "按世界坐标输入设计值。基准面跟随平移，形状改变后需重新定义。",
      ),
    ]),
  ])
  |> ignore
  let name : V = invoke(prop(prop(api_bindings, "dependency_0"), "field"), [
    plane,
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("Datum name"),
      v("基准名称"),
    ]),
    v(""),
    v("text"),
  ])
  let axis : V = invoke(prop(prop(api_bindings, "dependency_0"), "select"), [
    plane,
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("Normal axis"),
      v("法向轴"),
    ]),
    axes.val,
  ])
  put(axis, "value", v("z")) |> ignore
  call(axis, "dispatchEvent", [make(global_value("Event"), [v("change")])])
  |> ignore
  let level : V = invoke(prop(prop(api_bindings, "dependency_0"), "field"), [
    plane,
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("Plane coordinate · mm"),
      v("平面坐标 · mm"),
    ]),
    v(0),
  ])
  put(level, "required", v(false)) |> ignore
  let rect : V = extent(
    plane,
    axis,
    invoke(prop(prop(api_bindings, "dependency_0"), "local"), [
      v("Coverage"),
      v("覆盖矩形"),
    ]),
  )
  return v(fn() -> V {
    let list : V = sequence([])
    if truthy(
        v(
          !same(
            prop(pick, "value"),
            invoke(prop(prop(api_bindings, "dependency_1"), "role"), [state, id]),
          ),
        ),
      ) {
      call(list, "push", [
        obj([("kind", v("role")), ("id", id), ("value", prop(pick, "value"))]),
      ])
      |> ignore
    }
    if truthy(prop(add, "checked")) {
      call(list, "push", [
        obj([
          ("kind", v("datum")),
          ("id", id),
          ("axis", prop(axis, "value")),
          ("name", call(prop(name, "value"), "trim", [])),
          ("level", prop(level, "valueAsNumber")),
          ("extent", read_rect(rect)),
        ]),
      ])
      |> ignore
    }
    return list
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  axes.val = call(sequence([v("x"), v("y"), v("z")]), "map", [
    v(fn(k : V) -> V { return sequence([k, call(k, "toUpperCase", [])]) }),
  ])
  obj([
    ("axes", axes.val),
    ("readRect", v(read_rect)),
    ("extent", v(extent)),
    ("scopeFields", v(scope_fields)),
  ])
}
