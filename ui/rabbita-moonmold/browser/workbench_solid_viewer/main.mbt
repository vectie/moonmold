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
  string,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  coalesce,
  then_value,
  default_value,
  optional_method,
  type_name,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let clamp : Ref[V] = Ref(undef())

///|
let unit : Ref[V] = Ref(undef())

///|
let cross : Ref[V] = Ref(undef())

///|
let dot : Ref[V] = Ref(undef())

///|
let part_palette : Ref[V] = Ref(undef())

///|
fn color_rgb(hex : V) -> V {
  return call(sequence([v(1), v(3), v(5)]), "map", [
    v(fn(i : V) -> V {
      return v(
        number(
          invoke(global_value("parseInt"), [
            call(hex, "slice", [i, combine(i, v(2))]),
            v(16),
          ]),
        ) /
        255.0,
      )
    }),
  ])
}

///|
fn prepare_scene(scene : V, frame : V) -> V {
  if truthy(
      fallback(v(!truthy(opt(opt(scene, "vertices"), "length"))), () => {
        v(!truthy(opt(prop(scene, "triangles"), "length")))
      }),
    ) {
    return absent
  }
  let min : V = sequence([
    global_value("Infinity"),
    global_value("Infinity"),
    global_value("Infinity"),
  ])
  let max : V = sequence([
    v(-number(global_value("Infinity"))),
    v(-number(global_value("Infinity"))),
    v(-number(global_value("Infinity"))),
  ])
  for p in entries(prop(scene, "vertices")) {
    if truthy(
        fallback(v(!same(prop(p, "length"), v(3))), () => {
          v(
            !truthy(
              call(p, "every", [prop(global_value("Number"), "isFinite")]),
            ),
          )
        }),
      ) {
      return throw_value(
        invoke(global_value("Error"), [v("Invalid preview coordinates")]),
      )
    }
    call(p, "forEach", [
      v(fn(n : V, i : V) -> V {
        put(
          min,
          string(i),
          call(global_value("Math"), "min", [lookup(min, i), n]),
        )
        |> ignore
        put(
          max,
          string(i),
          call(global_value("Math"), "max", [lookup(max, i), n]),
        )
        |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  let center : V = coalesce(opt(frame, "center"), () => {
    call(min, "map", [
      v(fn(n : V, i : V) -> V {
        return v(number(combine(n, lookup(max, i))) / 2.0)
      }),
    ])
  })
  let span : V = coalesce(opt(frame, "span"), () => {
    fallback(
      call(
        global_value("Math"),
        "max",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(min, "map", [
                v(fn(n : V, i : V) -> V {
                  return v(number(lookup(max, i)) - number(n))
                }),
              ]),
            ]),
          ),
        ]).cast(),
      ),
      () => v(1),
    )
  })
  let point : V = v(fn(p : V) -> V {
    return sequence([
      v(
        (number(lookup(p, v(0))) - number(lookup(center, v(0)))) /
        number(span) *
        2.0,
      ),
      v(
        (number(lookup(p, v(2))) - number(lookup(center, v(2)))) /
        number(span) *
        2.0,
      ),
      v(
        -(number(lookup(p, v(1))) - number(lookup(center, v(1)))) /
        number(span) *
        2.0,
      ),
    ])
  })
  let parts : V = if truthy(opt(prop(scene, "parts"), "length")) {
    prop(scene, "parts")
  } else {
    sequence([
      obj([
        ("id", v("reference")),
        ("source_name", v("reference")),
        (
          "triangle_range",
          obj([
            ("start", v(0)),
            ("count", prop(prop(scene, "triangles"), "length")),
          ]),
        ),
      ]),
    ])
  }
  let groups : V = make(global_value("Map"), [])
  let meshes : V = call(parts, "map", [
    v(fn(part : V) -> V {
      let name : V = fallback(prop(part, "source_name"), () => prop(part, "id"))
      if truthy(v(!truthy(call(groups, "has", [name])))) {
        call(groups, "set", [name, prop(groups, "size")]) |> ignore
      }
      let positions : V = sequence([])
      let normals : V = sequence([])
      let group_1843 : V = prop(part, "triangle_range")
      let start : V = prop(group_1843, "start")
      let count : V = prop(group_1843, "count")
      if truthy(
          fallback(
            fallback(
              fallback(
                fallback(
                  v(!truthy(call(global_value("Number"), "isInteger", [start]))),
                  () => {
                    v(
                      !truthy(
                        call(global_value("Number"), "isInteger", [count]),
                      ),
                    )
                  },
                ),
                () => v(number(start) < 0.0),
              ),
              () => v(number(count) < 0.0),
            ),
            () => {
              v(
                number(combine(start, count)) >
                scalar(prop(scene, "triangles"), "length"),
              )
            },
          ),
        ) {
        return throw_value(
          invoke(global_value("Error"), [v("Invalid preview triangle range")]),
        )
      }
      for i = start
          truthy(v(number(i) < number(combine(start, count))))
          i = v(number(i) + 1.0) {
        let face : V = lookup(prop(scene, "triangles"), i)
        if truthy(
            fallback(v(!same(prop(face, "length"), v(3))), () => {
              v(
                !truthy(
                  call(face, "every", [
                    v(fn(v_value : V) -> V {
                      return then_value(
                        then_value(
                          call(global_value("Number"), "isInteger", [v_value]),
                          () => v(number(v_value) >= 0.0),
                        ),
                        () => {
                          v(
                            number(v_value) <
                            scalar(prop(scene, "vertices"), "length"),
                          )
                        },
                      )
                    }),
                  ]),
                ),
              )
            }),
          ) {
          return throw_value(
            invoke(global_value("Error"), [v("Invalid preview triangle")]),
          )
        }
        let p : V = call(face, "map", [
          v(fn(v_value : V) -> V {
            return invoke(point, [lookup(prop(scene, "vertices"), v_value)])
          }),
        ])
        let n : V = invoke(unit.val, [
          invoke(cross.val, [
            call(lookup(p, v(1)), "map", [
              v(fn(x : V, j : V) -> V {
                return v(number(x) - number(lookup(lookup(p, v(0)), j)))
              }),
            ]),
            call(lookup(p, v(2)), "map", [
              v(fn(x : V, j : V) -> V {
                return v(number(x) - number(lookup(lookup(p, v(0)), j)))
              }),
            ]),
          ]),
        ])
        call(p, "forEach", [
          v(fn(q : V) -> V {
            call(
              positions,
              "push",
              spread([v(call(global_value("Array"), "from", [q]))]).cast(),
            )
            |> ignore
            call(
              normals,
              "push",
              spread([v(call(global_value("Array"), "from", [n]))]).cast(),
            )
            |> ignore
            undef()
          }),
        ])
        |> ignore
      }
      return obj([
        ("id", prop(part, "id")),
        ("name", name),
        ("positions", make(global_value("Float32Array"), [positions])),
        ("normals", make(global_value("Float32Array"), [normals])),
        (
          "color",
          lookup(
            part_palette.val,
            v(
              number(call(groups, "get", [name])).mod(
                scalar(part_palette.val, "length"),
              ),
            ),
          ),
        ),
      ])
    }),
  ])
  let group_bounds : V = make(global_value("Map"), [])
  for m in entries(meshes) {
    if truthy(v(!truthy(call(group_bounds, "has", [prop(m, "name")])))) {
      call(group_bounds, "set", [
        prop(m, "name"),
        obj([
          (
            "min",
            sequence([
              global_value("Infinity"),
              global_value("Infinity"),
              global_value("Infinity"),
            ]),
          ),
          (
            "max",
            sequence([
              v(-number(global_value("Infinity"))),
              v(-number(global_value("Infinity"))),
              v(-number(global_value("Infinity"))),
            ]),
          ),
        ]),
      ])
      |> ignore
    }
    let b : V = call(group_bounds, "get", [prop(m, "name")])
    for i = v(0)
        truthy(v(number(i) < scalar(prop(m, "positions"), "length")))
        i = v(number(i) + 1.0) {
      let axis : V = v(number(i).mod(3.0))
      put(
        prop(b, "min"),
        string(axis),
        call(global_value("Math"), "min", [
          lookup(prop(b, "min"), axis),
          lookup(prop(m, "positions"), i),
        ]),
      )
      |> ignore
      put(
        prop(b, "max"),
        string(axis),
        call(global_value("Math"), "max", [
          lookup(prop(b, "max"), axis),
          lookup(prop(m, "positions"), i),
        ]),
      )
      |> ignore
    }
  }
  for m in entries(meshes) {
    let b : V = call(group_bounds, "get", [prop(m, "name")])
    put(
      m,
      "groupCenter",
      call(prop(b, "min"), "map", [
        v(fn(n : V, i : V) -> V {
          return v(number(combine(n, lookup(prop(b, "max"), i))) / 2.0)
        }),
      ]),
    )
    |> ignore
  }
  return obj([
    ("meshes", meshes),
    ("center", center),
    ("span", span),
    ("bounds", obj([("min", min), ("max", max)])),
    ("triangleCount", prop(prop(scene, "triangles"), "length")),
  ])
}

///|
#export_name("ctor__OrbitCamera__Object__0")
pub fn orbit_camera_init(receiver : V) -> V {
  call(receiver, "reset", []) |> ignore
  undef()
}

///|
#export_name("method__OrbitCamera__reset__0")
pub fn orbit_camera_reset(receiver : V) -> V {
  put(receiver, "yaw", v(0.7)) |> ignore
  put(receiver, "pitch", v(0.32)) |> ignore
  put(receiver, "distance", v(4.2)) |> ignore
  put(receiver, "pan", sequence([v(0), v(0)])) |> ignore
  undef()
}

///|
#export_name("method__OrbitCamera__orbit__2")
pub fn orbit_camera_orbit(receiver : V, dx : V, dy : V) -> V {
  put(
    receiver,
    "yaw",
    v(number(prop(receiver, "yaw")) - number(v(number(dx) * 0.008))),
  )
  |> ignore
  put(
    receiver,
    "pitch",
    invoke(clamp.val, [
      combine(prop(receiver, "pitch"), v(number(dy) * 0.008)),
      combine(v(-number(prop(global_value("Math"), "PI")) / 2.0), v(0.001)),
      v(number(prop(global_value("Math"), "PI")) / 2.0 - 0.001),
    ]),
  )
  |> ignore
  undef()
}

///|
#export_name("method__OrbitCamera__zoom__1")
pub fn orbit_camera_zoom(receiver : V, delta : V) -> V {
  put(
    receiver,
    "distance",
    invoke(clamp.val, [
      v(
        number(prop(receiver, "distance")) *
        number(call(global_value("Math"), "exp", [v(number(delta) * 0.001)])),
      ),
      v(0.25),
      v(40),
    ]),
  )
  |> ignore
  undef()
}

///|
#export_name("method__OrbitCamera__move__3")
pub fn orbit_camera_move_value(receiver : V, dx : V, dy : V, height : V) -> V {
  let unit : V = v(
    number(prop(receiver, "distance")) *
    0.8 /
    number(call(global_value("Math"), "max", [height, v(1)])),
  )
  put(
    prop(receiver, "pan"),
    string(v(0)),
    v(
      number(lookup(prop(receiver, "pan"), v(0))) -
      number(v(number(dx) * number(unit))),
    ),
  )
  |> ignore
  put(
    prop(receiver, "pan"),
    string(v(1)),
    combine(lookup(prop(receiver, "pan"), v(1)), v(number(dy) * number(unit))),
  )
  |> ignore
  undef()
}

///|
#export_name("method__OrbitCamera__view__1")
pub fn orbit_camera_view(receiver : V, name : V) -> V {
  let views : V = obj([
    ("iso", sequence([v(0.7), v(0.32)])),
    ("front", sequence([v(0), v(0)])),
    ("back", sequence([prop(global_value("Math"), "PI"), v(0)])),
    (
      "right",
      sequence([v(number(prop(global_value("Math"), "PI")) / 2.0), v(0)]),
    ),
    (
      "left",
      sequence([v(-number(prop(global_value("Math"), "PI")) / 2.0), v(0)]),
    ),
    (
      "top",
      sequence([v(0), v(number(prop(global_value("Math"), "PI")) / 2.0 - 0.001)]),
    ),
    (
      "bottom",
      sequence([
        v(0),
        combine(v(-number(prop(global_value("Math"), "PI")) / 2.0), v(0.001)),
      ]),
    ),
  ])
  if truthy(lookup(views, name)) {
    ({
      let assigned = lookup(views, name)
      put(receiver, "yaw", prop(assigned, "0")) |> ignore
      put(receiver, "pitch", prop(assigned, "1")) |> ignore
      assigned
    })
    |> ignore
  }
  put(receiver, "pan", sequence([v(0), v(0)])) |> ignore
  undef()
}

///|
#export_name("method__OrbitCamera__matrices__1")
pub fn orbit_camera_matrices(receiver : V, aspect : V) -> V {
  let cp : V = call(global_value("Math"), "cos", [prop(receiver, "pitch")])
  let eye : V = sequence([
    v(
      number(prop(receiver, "distance")) *
      number(cp) *
      number(call(global_value("Math"), "sin", [prop(receiver, "yaw")])),
    ),
    v(
      number(prop(receiver, "distance")) *
      number(call(global_value("Math"), "sin", [prop(receiver, "pitch")])),
    ),
    v(
      number(prop(receiver, "distance")) *
      number(cp) *
      number(call(global_value("Math"), "cos", [prop(receiver, "yaw")])),
    ),
  ])
  let z : V = invoke(unit.val, [eye])
  let x : V = invoke(unit.val, [
    invoke(cross.val, [sequence([v(0), v(1), v(0)]), z]),
  ])
  let y : V = invoke(cross.val, [z, x])
  let target : V = call(x, "map", [
    v(fn(n : V, i : V) -> V {
      return combine(
        v(number(n) * number(lookup(prop(receiver, "pan"), v(0)))),
        v(number(lookup(y, i)) * number(lookup(prop(receiver, "pan"), v(1)))),
      )
    }),
  ])
  let pos : V = call(eye, "map", [
    v(fn(n : V, i : V) -> V { return combine(n, lookup(target, i)) }),
  ])
  let view : V = make(global_value("Float32Array"), [
    sequence([
      lookup(x, v(0)),
      lookup(y, v(0)),
      lookup(z, v(0)),
      v(0),
      lookup(x, v(1)),
      lookup(y, v(1)),
      lookup(z, v(1)),
      v(0),
      lookup(x, v(2)),
      lookup(y, v(2)),
      lookup(z, v(2)),
      v(0),
      v(-number(invoke(dot.val, [x, pos]))),
      v(-number(invoke(dot.val, [y, pos]))),
      v(-number(invoke(dot.val, [z, pos]))),
      v(1),
    ]),
  ])
  let f : V = v(
    1.0 /
    number(
      call(global_value("Math"), "tan", [
        v(number(prop(global_value("Math"), "PI")) / 8.0),
      ]),
    ),
  )
  let near : V = v(0.005)
  let far : V = v(100)
  let projection : V = make(global_value("Float32Array"), [
    sequence([
      v(number(f) / number(aspect)),
      v(0),
      v(0),
      v(0),
      v(0),
      f,
      v(0),
      v(0),
      v(0),
      v(0),
      v(number(combine(far, near)) / (number(near) - number(far))),
      v(-1.0),
      v(0),
      v(0),
      v(2.0 * number(far) * number(near) / (number(near) - number(far))),
      v(0),
    ]),
  ])
  return obj([("view", view), ("projection", projection)])
}

///|
let vertex_shader : Ref[V] = Ref(undef())

///|
let fragment_shader : Ref[V] = Ref(undef())

///|
#export_name("ctor__SolidViewer__Object__2")
pub fn solid_viewer_init(receiver : V, canvas : V, input_1 : V) -> V {
  let group_6228 : V = default_value(input_1, () => obj([]))
  let on_error : V = default_value(prop(group_6228, "onError"), () => {
    v(fn() -> V { undef() })
  })
  let on_change : V = default_value(prop(group_6228, "onChange"), () => {
    v(fn() -> V { undef() })
  })
  put(receiver, "canvas", canvas) |> ignore
  put(receiver, "onError", on_error) |> ignore
  put(receiver, "onChange", on_change) |> ignore
  put(receiver, "camera", make(prop(api_bindings, "OrbitCamera"), [])) |> ignore
  put(receiver, "hidden", make(global_value("Set"), [])) |> ignore
  put(receiver, "colors", make(global_value("Map"), [])) |> ignore
  put(receiver, "explode", v(0)) |> ignore
  put(receiver, "selected", v("")) |> ignore
  put(receiver, "scene", absent) |> ignore
  put(receiver, "meshes", sequence([])) |> ignore
  put(receiver, "pending", v(0)) |> ignore
  put(receiver, "disposed", v(false)) |> ignore
  put(receiver, "listeners", sequence([])) |> ignore
  let gl : V = call(canvas, "getContext", [
    v("webgl"),
    obj([
      ("antialias", v(true)),
      ("alpha", v(false)),
      ("preserveDrawingBuffer", v(false)),
    ]),
  ])
  if truthy(v(!truthy(gl))) {
    return throw_value(
      invoke(global_value("Error"), [
        v("Solid preview is unavailable in this browser. Use wireframe view."),
      ]),
    )
  }
  put(receiver, "gl", gl) |> ignore
  let shader : V = v(fn(type_value : V, text : V) -> V {
    let s : V = call(gl, "createShader", [type_value])
    call(gl, "shaderSource", [s, text]) |> ignore
    call(gl, "compileShader", [s]) |> ignore
    if truthy(
        v(
          !truthy(
            call(gl, "getShaderParameter", [s, prop(gl, "COMPILE_STATUS")]),
          ),
        ),
      ) {
      let message : V = call(gl, "getShaderInfoLog", [s])
      call(gl, "deleteShader", [s]) |> ignore
      return throw_value(invoke(global_value("Error"), [message]))
    }
    return s
  })
  let vs : V = invoke(shader, [prop(gl, "VERTEX_SHADER"), vertex_shader.val])
  let fs : V = invoke(shader, [prop(gl, "FRAGMENT_SHADER"), fragment_shader.val])
  let p : V = call(gl, "createProgram", [])
  call(gl, "attachShader", [p, vs]) |> ignore
  call(gl, "attachShader", [p, fs]) |> ignore
  call(gl, "linkProgram", [p]) |> ignore
  call(gl, "deleteShader", [vs]) |> ignore
  call(gl, "deleteShader", [fs]) |> ignore
  if truthy(
      v(!truthy(call(gl, "getProgramParameter", [p, prop(gl, "LINK_STATUS")]))),
    ) {
    return throw_value(
      invoke(global_value("Error"), [call(gl, "getProgramInfoLog", [p])]),
    )
  }
  put(receiver, "program", p) |> ignore
  put(
    receiver,
    "attributes",
    obj([
      ("position", call(gl, "getAttribLocation", [p, v("aPosition")])),
      ("normal", call(gl, "getAttribLocation", [p, v("aNormal")])),
    ]),
  )
  |> ignore
  put(
    receiver,
    "uniforms",
    call(global_value("Object"), "fromEntries", [
      call(
        sequence([v("uView"), v("uProjection"), v("uOffset"), v("uColor")]),
        "map",
        [
          v(fn(k : V) -> V {
            return sequence([k, call(gl, "getUniformLocation", [p, k])])
          }),
        ],
      ),
    ]),
  )
  |> ignore
  let listen : V = v(fn(el : V, type_value : V, fn_value : V, opts : V) -> V {
    call(el, "addEventListener", [type_value, fn_value, opts]) |> ignore
    call(prop(receiver, "listeners"), "push", [
      v(fn() -> V {
        return call(el, "removeEventListener", [type_value, fn_value, opts])
      }),
    ])
    |> ignore
    undef()
  })
  let pointers : V = make(global_value("Map"), [])
  let mut pinch : V = absent
  put(
    receiver,
    "trackPointer",
    v(fn(e : V) -> V {
      call(canvas, "focus", [obj([("preventScroll", v(true))])]) |> ignore
      call(pointers, "set", [
        prop(e, "pointerId"),
        obj([
          ("x", prop(e, "clientX")),
          ("y", prop(e, "clientY")),
          (
            "pan",
            fallback(
              fallback(prop(e, "shiftKey"), () => {
                v(same(prop(e, "button"), v(1)))
              }),
              () => v(same(prop(e, "button"), v(2))),
            ),
          ),
        ]),
      ])
      |> ignore
      optional_method(canvas, "setPointerCapture", [prop(e, "pointerId")])
      |> ignore
      if truthy(v(same(prop(pointers, "size"), v(2)))) {
        ({
          pinch = sequence(
            spread([
              v(
                call(global_value("Array"), "from", [
                  call(pointers, "values", []),
                ]),
              ),
            ]).cast(),
          )
          pinch
        })
        |> ignore
      }
      call(e, "preventDefault", []) |> ignore
      undef()
    }),
  )
  |> ignore
  invoke(listen, [canvas, v("pointerdown"), prop(receiver, "trackPointer")])
  |> ignore
  invoke(listen, [
    canvas,
    v("pointermove"),
    v(fn(e : V) -> V {
      let previous : V = call(pointers, "get", [prop(e, "pointerId")])
      if truthy(v(!truthy(previous))) {
        return undef()
      }
      call(pointers, "set", [
        prop(e, "pointerId"),
        merge([
          obj([]),
          previous,
          obj([("x", prop(e, "clientX")), ("y", prop(e, "clientY"))]),
        ]),
      ])
      |> ignore
      if truthy(v(same(prop(pointers, "size"), v(2)))) {
        let next : V = sequence(
          spread([
            v(
              call(global_value("Array"), "from", [call(pointers, "values", [])]),
            ),
          ]).cast(),
        )
        if truthy(pinch) {
          let before : V = call(global_value("Math"), "hypot", [
            v(
              scalar(lookup(pinch, v(0)), "x") -
              scalar(lookup(pinch, v(1)), "x"),
            ),
            v(
              scalar(lookup(pinch, v(0)), "y") -
              scalar(lookup(pinch, v(1)), "y"),
            ),
          ])
          let after : V = call(global_value("Math"), "hypot", [
            v(scalar(lookup(next, v(0)), "x") - scalar(lookup(next, v(1)), "x")),
            v(scalar(lookup(next, v(0)), "y") - scalar(lookup(next, v(1)), "y")),
          ])
          if truthy(
              then_value(v(number(before) > 0.0), () => v(number(after) > 0.0)),
            ) {
            call(prop(receiver, "camera"), "zoom", [
              v(
                number(
                  call(global_value("Math"), "log", [
                    v(number(before) / number(after)),
                  ]),
                ) *
                1000.0,
              ),
            ])
            |> ignore
          }
          call(prop(receiver, "camera"), "move", [
            v(
              (
                number(
                  combine(
                    prop(lookup(next, v(0)), "x"),
                    prop(lookup(next, v(1)), "x"),
                  ),
                ) -
                scalar(lookup(pinch, v(0)), "x") -
                scalar(lookup(pinch, v(1)), "x")
              ) /
              2.0,
            ),
            v(
              (
                number(
                  combine(
                    prop(lookup(next, v(0)), "y"),
                    prop(lookup(next, v(1)), "y"),
                  ),
                ) -
                scalar(lookup(pinch, v(0)), "y") -
                scalar(lookup(pinch, v(1)), "y")
              ) /
              2.0,
            ),
            prop(canvas, "clientHeight"),
          ])
          |> ignore
        }
        ({
          pinch = next
          pinch
        })
        |> ignore
      } else if truthy(
          fallback(prop(previous, "pan"), () => prop(e, "shiftKey")),
        ) {
        call(prop(receiver, "camera"), "move", [
          v(number(prop(e, "clientX")) - scalar(previous, "x")),
          v(number(prop(e, "clientY")) - scalar(previous, "y")),
          prop(canvas, "clientHeight"),
        ])
        |> ignore
      } else {
        call(prop(receiver, "camera"), "orbit", [
          v(number(prop(e, "clientX")) - scalar(previous, "x")),
          v(number(prop(e, "clientY")) - scalar(previous, "y")),
        ])
        |> ignore
      }
      call(receiver, "invalidate", []) |> ignore
      call(e, "preventDefault", []) |> ignore
      undef()
    }),
  ])
  |> ignore
  let release : V = v(fn(e : V) -> V {
    call(pointers, "delete", [prop(e, "pointerId")]) |> ignore
    ({
      pinch = absent
      pinch
    })
    |> ignore
    undef()
  })
  for
    type_value in entries(
      sequence([v("pointerup"), v("pointercancel"), v("lostpointercapture")]),
    ) {
    invoke(listen, [canvas, type_value, release]) |> ignore
  }
  invoke(listen, [
    canvas,
    v("contextmenu"),
    v(fn(e : V) -> V { return call(e, "preventDefault", []) }),
  ])
  |> ignore
  invoke(listen, [
    canvas,
    v("wheel"),
    v(fn(e : V) -> V {
      call(prop(receiver, "camera"), "zoom", [
        v(
          number(prop(e, "deltaY")) *
          number(
            if truthy(v(same(prop(e, "deltaMode"), v(1)))) {
              v(16)
            } else if truthy(v(same(prop(e, "deltaMode"), v(2)))) {
              prop(canvas, "clientHeight")
            } else {
              v(1)
            },
          ),
        ),
      ])
      |> ignore
      call(receiver, "invalidate", []) |> ignore
      call(e, "preventDefault", []) |> ignore
      undef()
    }),
    obj([("passive", v(false))]),
  ])
  |> ignore
  invoke(listen, [
    canvas,
    v("keydown"),
    v(fn(e : V) -> V {
      let mut handled : V = v(true)
      let variant_code = prop(e, "key")
      if same(variant_code, v("ArrowLeft")) {
        call(prop(receiver, "camera"), "orbit", [v(-18.0), v(0)]) |> ignore
      } else if same(variant_code, v("ArrowRight")) {
        call(prop(receiver, "camera"), "orbit", [v(18), v(0)]) |> ignore
      } else if same(variant_code, v("ArrowUp")) {
        call(prop(receiver, "camera"), "orbit", [v(0), v(-18.0)]) |> ignore
      } else if same(variant_code, v("ArrowDown")) {
        call(prop(receiver, "camera"), "orbit", [v(0), v(18)]) |> ignore
      } else if same(variant_code, v("+")) || same(variant_code, v("=")) {
        call(prop(receiver, "camera"), "zoom", [v(-120.0)]) |> ignore
      } else if same(variant_code, v("-")) {
        call(prop(receiver, "camera"), "zoom", [v(120)]) |> ignore
      } else if same(variant_code, v("Home")) || same(variant_code, v("0")) {
        call(prop(receiver, "camera"), "reset", []) |> ignore
      } else if same(variant_code, v("1")) {
        call(prop(receiver, "camera"), "view", [v("iso")]) |> ignore
      } else if same(variant_code, v("2")) {
        call(prop(receiver, "camera"), "view", [v("front")]) |> ignore
      } else if same(variant_code, v("3")) {
        call(prop(receiver, "camera"), "view", [v("right")]) |> ignore
      } else if same(variant_code, v("4")) {
        call(prop(receiver, "camera"), "view", [v("top")]) |> ignore
      } else if same(variant_code, v("5")) {
        call(prop(receiver, "camera"), "view", [v("bottom")]) |> ignore
      } else {
        ({
          handled = v(false)
          handled
        })
        |> ignore
      }
      if truthy(handled) {
        call(receiver, "invalidate", []) |> ignore
        call(e, "preventDefault", []) |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [
    canvas,
    v("webglcontextlost"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      invoke(global_value("cancelAnimationFrame"), [prop(receiver, "pending")])
      |> ignore
      put(receiver, "pending", v(0)) |> ignore
      call(receiver, "onError", [
        v("Graphics context lost. Use wireframe view or retry solid preview."),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(listen, [
    canvas,
    v("webglcontextrestored"),
    v(fn() -> V {
      return call(receiver, "onError", [
        v("Graphics recovered. Retry solid preview to rebuild the view."),
      ])
    }),
  ])
  |> ignore
  put(
    receiver,
    "resize",
    if truthy(
        v(same(v(type_name(global_value("ResizeObserver"))), v("function"))),
      ) {
      make(global_value("ResizeObserver"), [
        v(fn() -> V { return call(receiver, "invalidate", []) }),
      ])
    } else {
      absent
    },
  )
  |> ignore
  optional_method(prop(receiver, "resize"), "observe", [canvas]) |> ignore
  call(receiver, "invalidate", []) |> ignore
  undef()
}

///|
#export_name("method__SolidViewer__setScene__3")
pub fn solid_viewer_set_scene(
  receiver : V,
  scene : V,
  input_1 : V,
  frame : V,
) -> V {
  let selected : V = default_value(input_1, () => v(""))
  put(receiver, "selected", selected) |> ignore
  if truthy(
      then_value(v(same(scene, prop(receiver, "scene"))), () => {
        v(same(frame, prop(receiver, "fixedFrame")))
      }),
    ) {
    call(receiver, "invalidate", []) |> ignore
    return undef()
  }
  put(receiver, "scene", scene) |> ignore
  call(receiver, "deleteMeshes", []) |> ignore
  put(receiver, "fixedFrame", frame) |> ignore
  put(receiver, "prepared", prepare_scene(scene, frame)) |> ignore
  call(prop(receiver, "hidden"), "clear", []) |> ignore
  if truthy(prop(receiver, "prepared")) {
    let gl : V = prop(receiver, "gl")
    put(
      receiver,
      "meshes",
      call(prop(prop(receiver, "prepared"), "meshes"), "map", [
        v(fn(m : V) -> V {
          let buffer : V = v(fn(data : V) -> V {
            let b : V = call(gl, "createBuffer", [])
            call(gl, "bindBuffer", [prop(gl, "ARRAY_BUFFER"), b]) |> ignore
            call(gl, "bufferData", [
              prop(gl, "ARRAY_BUFFER"),
              data,
              prop(gl, "STATIC_DRAW"),
            ])
            |> ignore
            return b
          })
          return merge([
            obj([]),
            m,
            obj([
              ("positionBuffer", invoke(buffer, [prop(m, "positions")])),
              ("normalBuffer", invoke(buffer, [prop(m, "normals")])),
            ]),
          ])
        }),
      ]),
    )
    |> ignore
  }
  call(prop(receiver, "camera"), "reset", []) |> ignore
  call(receiver, "invalidate", []) |> ignore
  undef()
}

///|
#export_name("method__SolidViewer__deleteMeshes__0")
pub fn solid_viewer_delete_meshes(receiver : V) -> V {
  for m in entries(prop(receiver, "meshes")) {
    call(prop(receiver, "gl"), "deleteBuffer", [prop(m, "positionBuffer")])
    |> ignore
    call(prop(receiver, "gl"), "deleteBuffer", [prop(m, "normalBuffer")])
    |> ignore
  }
  put(receiver, "meshes", sequence([])) |> ignore
  undef()
}

///|
#export_name("method__SolidViewer__setVisibility__2")
pub fn solid_viewer_set_visibility(receiver : V, ids : V, visible : V) -> V {
  for id in entries(ids) {
    if truthy(visible) {
      call(prop(receiver, "hidden"), "delete", [id]) |> ignore
    } else {
      call(prop(receiver, "hidden"), "add", [id]) |> ignore
    }
  }
  call(receiver, "invalidate", []) |> ignore
  undef()
}

///|
#export_name("method__SolidViewer__setColor__2")
pub fn solid_viewer_set_color(receiver : V, name : V, color : V) -> V {
  if truthy(
      call(
        make(global_value("RegExp"), [v("^#[0-9a-f]{6}$"), v("i")]),
        "test",
        [color],
      ),
    ) {
    call(prop(receiver, "colors"), "set", [name, color]) |> ignore
  }
  call(receiver, "invalidate", []) |> ignore
  undef()
}

///|
#export_name("method__SolidViewer__setExplode__1")
pub fn solid_viewer_set_explode(receiver : V, value : V) -> V {
  put(
    receiver,
    "explode",
    invoke(clamp.val, [
      fallback(invoke(global_value("Number"), [value]), () => v(0)),
      v(0),
      v(1),
    ]),
  )
  |> ignore
  call(receiver, "invalidate", []) |> ignore
  undef()
}

///|
#export_name("method__SolidViewer__view__1")
pub fn solid_viewer_view(receiver : V, name : V) -> V {
  if truthy(v(same(name, v("fit")))) {
    call(prop(receiver, "camera"), "reset", []) |> ignore
  } else {
    call(prop(receiver, "camera"), "view", [name]) |> ignore
  }
  call(receiver, "invalidate", []) |> ignore
  undef()
}

///|
#export_name("method__SolidViewer__invalidate__0")
pub fn solid_viewer_invalidate(receiver : V) -> V {
  if truthy(
      fallback(prop(receiver, "disposed"), () => prop(receiver, "pending")),
    ) {
    return undef()
  }
  put(
    receiver,
    "pending",
    invoke(global_value("requestAnimationFrame"), [
      v(fn() -> V {
        put(receiver, "pending", v(0)) |> ignore
        call(receiver, "draw", []) |> ignore
        call(receiver, "onChange", []) |> ignore
        undef()
      }),
    ]),
  )
  |> ignore
  undef()
}

///|
#export_name("method__SolidViewer__draw__0")
pub fn solid_viewer_draw(receiver : V) -> V {
  let gl : V = prop(receiver, "gl")
  let c : V = prop(receiver, "canvas")
  let dpr : V = call(global_value("Math"), "min", [
    fallback(prop(global_value("globalThis"), "devicePixelRatio"), () => v(1)),
    v(2),
  ])
  let w : V = call(global_value("Math"), "max", [
    v(1),
    call(global_value("Math"), "round", [
      v(number(prop(c, "clientWidth")) * number(dpr)),
    ]),
  ])
  let h : V = call(global_value("Math"), "max", [
    v(1),
    call(global_value("Math"), "round", [
      v(number(prop(c, "clientHeight")) * number(dpr)),
    ]),
  ])
  if truthy(
      fallback(v(!same(prop(c, "width"), w)), () => {
        v(!same(prop(c, "height"), h))
      }),
    ) {
    put(c, "width", w) |> ignore
    put(c, "height", h) |> ignore
  }
  call(gl, "viewport", [v(0), v(0), w, h]) |> ignore
  call(gl, "clearColor", [v(0.046), v(0.063), v(0.083), v(1)]) |> ignore
  call(gl, "clear", [
    v(
      number(prop(gl, "COLOR_BUFFER_BIT")).to_int() |
      number(prop(gl, "DEPTH_BUFFER_BIT")).to_int(),
    ),
  ])
  |> ignore
  if truthy(v(!truthy(prop(receiver, "prepared")))) {
    return undef()
  }
  call(gl, "enable", [prop(gl, "DEPTH_TEST")]) |> ignore
  call(gl, "disable", [prop(gl, "CULL_FACE")]) |> ignore
  call(gl, "useProgram", [prop(receiver, "program")]) |> ignore
  let group_14410 : V = call(prop(receiver, "camera"), "matrices", [
    v(number(w) / number(h)),
  ])
  let view : V = prop(group_14410, "view")
  let projection : V = prop(group_14410, "projection")
  call(gl, "uniformMatrix4fv", [
    prop(prop(receiver, "uniforms"), "uView"),
    v(false),
    view,
  ])
  |> ignore
  call(gl, "uniformMatrix4fv", [
    prop(prop(receiver, "uniforms"), "uProjection"),
    v(false),
    projection,
  ])
  |> ignore
  let selected_name : V = opt(
    call(prop(receiver, "meshes"), "find", [
      v(fn(m : V) -> V {
        return v(same(prop(m, "id"), prop(receiver, "selected")))
      }),
    ]),
    "name",
  )
  for m in entries(prop(receiver, "meshes")) {
    if truthy(call(prop(receiver, "hidden"), "has", [prop(m, "id")])) {
      continue
    }
    for
      element_14767 in entries(
        sequence([
          sequence([
            prop(prop(receiver, "attributes"), "position"),
            prop(m, "positionBuffer"),
          ]),
          sequence([
            prop(prop(receiver, "attributes"), "normal"),
            prop(m, "normalBuffer"),
          ]),
        ]),
      ) {
      let group_14767 : V = element_14767
      let attribute : V = opt(group_14767, "0")
      let buffer : V = opt(group_14767, "1")
      call(gl, "bindBuffer", [prop(gl, "ARRAY_BUFFER"), buffer]) |> ignore
      call(gl, "enableVertexAttribArray", [attribute]) |> ignore
      call(gl, "vertexAttribPointer", [
        attribute,
        v(3),
        prop(gl, "FLOAT"),
        v(false),
        v(0),
        v(0),
      ])
      |> ignore
    }
    let offset : V = call(prop(m, "groupCenter"), "map", [
      v(fn(n : V) -> V {
        return v(number(n) * number(prop(receiver, "explode")) * 0.8)
      }),
    ])
    call(gl, "uniform3fv", [prop(prop(receiver, "uniforms"), "uOffset"), offset])
    |> ignore
    let color : V = fallback(
      call(prop(receiver, "colors"), "get", [prop(m, "name")]),
      () => prop(m, "color"),
    )
    let mut rgb : V = color_rgb(color)
    if truthy(v(same(prop(m, "name"), selected_name))) {
      ({
        rgb = call(rgb, "map", [
          v(fn(n : V) -> V {
            return call(global_value("Math"), "min", [
              v(1),
              combine(v(number(n) * 1.12), v(0.05)),
            ])
          }),
        ])
        rgb
      })
      |> ignore
    }
    call(gl, "uniform3fv", [prop(prop(receiver, "uniforms"), "uColor"), rgb])
    |> ignore
    call(gl, "drawArrays", [
      prop(gl, "TRIANGLES"),
      v(0),
      v(scalar(prop(m, "positions"), "length") / 3.0),
    ])
    |> ignore
  }
  if truthy(opt(prop(receiver, "witnesses"), "length")) {
    call(gl, "disable", [prop(gl, "DEPTH_TEST")]) |> ignore
    for element_15743 in entries(prop(receiver, "witnesses")) {
      let group_15743 : V = element_15743
      let id : V = prop(group_15743, "id")
      let triangle : V = prop(group_15743, "triangle")
      let color : V = prop(group_15743, "color")
      let m : V = call(prop(receiver, "meshes"), "find", [
        v(fn(part : V) -> V { return v(same(prop(part, "id"), id)) }),
      ])
      if truthy(
          fallback(
            fallback(v(!truthy(m)), () => {
              call(prop(receiver, "hidden"), "has", [id])
            }),
            () => {
              v(
                number(triangle) * 9.0 >= scalar(prop(m, "positions"), "length"),
              )
            },
          ),
        ) {
        continue
      }
      for
        element_15966 in entries(
          sequence([
            sequence([
              prop(prop(receiver, "attributes"), "position"),
              prop(m, "positionBuffer"),
            ]),
            sequence([
              prop(prop(receiver, "attributes"), "normal"),
              prop(m, "normalBuffer"),
            ]),
          ]),
        ) {
        let group_15966 : V = element_15966
        let attr : V = opt(group_15966, "0")
        let buffer : V = opt(group_15966, "1")
        call(gl, "bindBuffer", [prop(gl, "ARRAY_BUFFER"), buffer]) |> ignore
        call(gl, "vertexAttribPointer", [
          attr,
          v(3),
          prop(gl, "FLOAT"),
          v(false),
          v(0),
          v(0),
        ])
        |> ignore
      }
      call(gl, "uniform3fv", [
        prop(prop(receiver, "uniforms"), "uOffset"),
        sequence([v(0), v(0), v(0)]),
      ])
      |> ignore
      call(gl, "uniform3fv", [
        prop(prop(receiver, "uniforms"), "uColor"),
        color_rgb(color),
      ])
      |> ignore
      call(gl, "drawArrays", [
        prop(gl, "TRIANGLES"),
        v(number(triangle) * 3.0),
        v(3),
      ])
      |> ignore
    }
    call(gl, "enable", [prop(gl, "DEPTH_TEST")]) |> ignore
  }
  put(
    prop(c, "dataset"),
    "yaw",
    call(prop(prop(receiver, "camera"), "yaw"), "toFixed", [v(4)]),
  )
  |> ignore
  put(
    prop(c, "dataset"),
    "pitch",
    call(prop(prop(receiver, "camera"), "pitch"), "toFixed", [v(4)]),
  )
  |> ignore
  put(
    prop(c, "dataset"),
    "distance",
    call(prop(prop(receiver, "camera"), "distance"), "toFixed", [v(4)]),
  )
  |> ignore
  undef()
}

///|
#export_name("method__SolidViewer__dispose__0")
pub fn solid_viewer_dispose(receiver : V) -> V {
  put(receiver, "disposed", v(true)) |> ignore
  invoke(global_value("cancelAnimationFrame"), [prop(receiver, "pending")])
  |> ignore
  optional_method(prop(receiver, "resize"), "disconnect", []) |> ignore
  call(prop(receiver, "listeners"), "forEach", [
    v(fn(fn_value : V) -> V { return invoke(fn_value, []) }),
  ])
  |> ignore
  call(receiver, "deleteMeshes", []) |> ignore
  call(prop(receiver, "gl"), "deleteProgram", [prop(receiver, "program")])
  |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  clamp.val = v(fn(x : V, a : V, b : V) -> V {
    return call(global_value("Math"), "max", [
      a,
      call(global_value("Math"), "min", [b, x]),
    ])
  })
  unit.val = v(fn(v_value : V) -> V {
    let n : V = fallback(
      call(
        global_value("Math"),
        "hypot",
        spread([v(call(global_value("Array"), "from", [v_value]))]).cast(),
      ),
      () => v(1),
    )
    return call(v_value, "map", [
      v(fn(x : V) -> V { return v(number(x) / number(n)) }),
    ])
  })
  cross.val = v(fn(a : V, b : V) -> V {
    return sequence([
      v(
        number(lookup(a, v(1))) * number(lookup(b, v(2))) -
        number(lookup(a, v(2))) * number(lookup(b, v(1))),
      ),
      v(
        number(lookup(a, v(2))) * number(lookup(b, v(0))) -
        number(lookup(a, v(0))) * number(lookup(b, v(2))),
      ),
      v(
        number(lookup(a, v(0))) * number(lookup(b, v(1))) -
        number(lookup(a, v(1))) * number(lookup(b, v(0))),
      ),
    ])
  })
  dot.val = v(fn(a : V, b : V) -> V {
    return call(a, "reduce", [
      v(fn(n : V, x : V, i : V) -> V {
        return combine(n, v(number(x) * number(lookup(b, i))))
      }),
      v(0),
    ])
  })
  part_palette.val = sequence([
    v("#d66a5e"),
    v("#cc8071"),
    v("#8a99a6"),
    v("#5ba4b6"),
    v("#84949f"),
    v("#6a9dad"),
    v("#97a2ac"),
    v("#b3a17c"),
  ])
  vertex_shader.val = v(
    "\nattribute vec3 aPosition; attribute vec3 aNormal;\nuniform mat4 uView; uniform mat4 uProjection; uniform vec3 uOffset;\nvarying vec3 vNormal;\nvoid main(){vNormal=aNormal;gl_Position=uProjection*uView*vec4(aPosition+uOffset,1.0);}",
  )
  fragment_shader.val = v(
    "\nprecision mediump float; varying vec3 vNormal; uniform vec3 uColor;\nvoid main(){vec3 n=normalize(vNormal);if(!gl_FrontFacing)n=-n;\nfloat light=.44+.40*max(dot(n,normalize(vec3(.4,.8,1.))),0.)+.16*max(dot(n,normalize(vec3(-.7,.2,-.6))),0.);\ngl_FragColor=vec4(uColor*light,1.0);}",
  )
  obj([
    ("partPalette", part_palette.val),
    ("colorRgb", v(color_rgb)),
    ("prepareScene", v(prepare_scene)),
  ])
}
