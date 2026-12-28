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
  lookup,
  truthy,
  number,
  same,
  combine,
  obj,
  without,
  merge,
  sequence,
  entries,
  fallback,
  coalesce,
  then_value,
  default_value,
  optional_method,
  wait,
  promise,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let coordinates : Ref[V] = Ref(undef())

///|
let reflected : Ref[V] = Ref(undef())

///|
fn vertex_message(detail : String, zh : Bool) -> String? {
  if detail.split_once("Nonmanifold vertex at saddle contact ")
    is Some((_, point)) {
    return Some(
      if zh {
        "\{point} mm 处厚度为零，请调整位置或尺寸。"
      } else {
        "Zero thickness at \{point} mm. Move or resize the feature."
      },
    )
  }
  if detail.has_suffix(": Nonmanifold vertex") {
    return Some(
      if zh {
        "实体仅在一点相接，请调整位置或尺寸。"
      } else {
        "The regions meet at a single point. Move or resize the feature."
      },
    )
  }
  None
}

///|
fn post(path : V, input : V, signal : V) -> V {
  promise(() => {
    let response : V = wait(() => {
      invoke(global_value("fetch"), [
        path,
        obj([
          ("signal", signal),
          ("method", v("POST")),
          ("headers", obj([("content-type", v("application/json"))])),
          ("body", call(global_value("JSON"), "stringify", [input])),
        ]),
      ])
    })
    let result_value : V = wait(() => call(response, "json", []))
    if truthy(
        then_value(v(!truthy(prop(response, "ok"))), () => {
          v(same(path, v("/api/design/native")))
        }),
      ) {
      let zh : V = optional_method(
        opt(prop(global_value("globalThis"), "navigator"), "language"),
        "startsWith",
        [v("zh")],
      )
      if same(prop(result_value, "code"), v("native-cad-failed")) &&
        vertex_message(@host.text(result_value, "message"), truthy(zh))
        is Some(msg) {
        return @host.reject(invoke(global_value("Error"), [v(msg)]))
      }
      let messages : V = obj([
        (
          "invalid-plan",
          sequence([
            v("Check the dimensions, positions and reference metadata."),
            v("请核对尺寸、位置和参考资料。"),
          ]),
        ),
        (
          "native-cad-failed",
          sequence([
            v("Check the dimensions, solid geometry and camera settings."),
            v("请核对尺寸、实体几何和相机设置。"),
          ]),
        ),
        (
          "unavailable-input",
          sequence([
            v("Check the workspace and referenced files."),
            v("请核对工作区和引用的文件。"),
          ]),
        ),
        (
          "review-limit",
          sequence([
            v(
              "Review exceeds 32 MiB. Use a smaller assembly or the native CLI.",
            ),
            v(
              "审查文件超过 32 MiB。请缩小装配规模或使用原生命令行。",
            ),
          ]),
        ),
      ])
      if truthy(
          @host.checked(() => {
            call(global_value("Object"), "hasOwn", [
              messages,
              prop(result_value, "code"),
            ])
          }),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [
            lookup(
              lookup(messages, prop(result_value, "code")),
              if truthy(zh) {
                v(1)
              } else {
                v(0)
              },
            ),
          ]),
        )
      }
    }
    if truthy(v(!truthy(prop(response, "ok")))) {
      return @host.reject(
        invoke(global_value("Error"), [
          fallback(prop(result_value, "message"), () => {
            v("Geometry unavailable")
          }),
        ]),
      )
    }
    return result_value
  })
}

///|
fn place(local_value : V, frame : V) -> V {
  let vertices : V = call(prop(local_value, "vertices"), "map", [
    v(fn(v_value : V) -> V {
      return invoke(prop(prop(api_bindings, "dependency_2"), "transform"), [
        v_value, frame,
      ])
    }),
  ])
  let triangles : V = if truthy(invoke(reflected.val, [frame])) {
    call(prop(local_value, "triangles"), "map", [
      v(fn(arg_0 : V) -> V {
        let group_1698 : V = arg_0
        let i : V = opt(group_1698, "0")
        let j : V = opt(group_1698, "1")
        let k : V = opt(group_1698, "2")
        return sequence([i, k, j])
      }),
    ])
  } else {
    prop(local_value, "triangles")
  }
  return obj([("vertices", vertices), ("triangles", triangles)])
}

///|
fn project(state : V, previous : V, arg_2 : V, arg_3 : V) -> V {
  let mut previous = previous
  promise(() => {
    let send : V = default_value(arg_2, () => v(post))
    let focus : V = default_value(arg_3, () => sequence([]))
    let group_1865 : V = state
    let request : V = prop(group_1865, "request")
    let ids : V = prop(group_1865, "ids")
    let profile : V = prop(group_1865, "profile")
    if truthy(v(!same(opt(previous, "sourceHash"), prop(state, "sourceHash")))) {
      @host.checked(() => {
        previous = absent
        previous
      })
      |> ignore
    }
    if truthy(
        then_value(v(same(prop(state, "type"), v("scene"))), () => {
          v(!truthy(prop(ids, "length")))
        }),
      ) {
      return @host.checked(() => {
        obj([
          ("world", make(global_value("Map"), [])),
          ("scene", absent),
          ("requested", sequence([])),
          ("large", v(false)),
          ("sourceHash", prop(state, "sourceHash")),
        ])
      })
    }
    if truthy(prop(state, "nativeSource")) {
      let review : V = wait(() => {
        invoke(prop(prop(api_bindings, "dependency_3"), "reviewNative"), [
          state, send,
        ])
      })
      return @host.checked(() => {
        merge([
          obj([]),
          review,
          obj([
            ("sourceHash", prop(state, "sourceHash")),
            ("scene", placed_scene(prop(review, "world"), ids)),
            (
              "requested",
              call(prop(prop(request, "assembly"), "instances"), "map", [
                v(fn(i : V) -> V { return prop(i, "part") }),
              ]),
            ),
            ("large", v(false)),
          ]),
        ])
      })
    }
    if truthy(v(same(prop(state, "type"), v("reference")))) {
      return @host.checked(() => project_reference(state, previous, send))
    }
    let defs : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "definitions"), [state])
    })
    let local_value : V = @host.checked(() => make(global_value("Map"), []))
    let requested : V = sequence([])
    let keys : V = @host.checked(() => make(global_value("Map"), []))
    let large : V = @host.checked(() => {
      then_value(v(!truthy(profile)), () => {
        fallback(
          fallback(v(scalar(ids, "length") > 32.0), () => {
            v(number(prop(defs, "size")) > 32.0)
          }),
          () => {
            v(
              scalar(
                call(global_value("JSON"), "stringify", [request]),
                "length",
              ) >
              350000.0,
            )
          },
        )
      })
    })
    let cache : V = @host.checked(() => {
      if truthy(large) {
        coalesce(opt(previous, "cache"), () => {
          make(prop(prop(api_bindings, "dependency_0"), "MeshCache"), [
            prop(state, "sourceHash"),
          ])
        })
      } else {
        undef()
      }
    })
    let detail : V = @host.checked(() => {
      make(global_value("Set"), [
        call(focus, "map", [
          v(fn(id : V) -> V {
            return opt(
              lookup(
                prop(prop(request, "assembly"), "instances"),
                call(ids, "indexOf", [id]),
              ),
              "part",
            )
          }),
        ]),
      ])
    })
    let lightweight : V = @host.checked(() => make(global_value("Map"), []))
    for element_3004 in entries(defs) {
      let group_3004 : V = element_3004
      let name : V = opt(group_3004, "0")
      let d : V = opt(group_3004, "1")
      let key : V = @host.checked(() => {
        call(global_value("JSON"), "stringify", [
          sequence([
            prop(state, "type"),
            fallback(profile, () => prop(d, "shape")),
            call(prop(request, "parts"), "includes", [d]),
          ]),
        ])
      })
      @host.checked(() => call(keys, "set", [name, key])) |> ignore
      if truthy(
          v(
            same(
              opt(optional_method(opt(previous, "local"), "get", [name]), "key"),
              key,
            ),
          ),
        ) {
        @host.checked(() => {
          call(local_value, "set", [
            name,
            call(prop(previous, "local"), "get", [name]),
          ])
        })
        |> ignore
      } else if truthy(
          @host.checked(() => {
            fallback(v(!truthy(large)), () => call(detail, "has", [name]))
          }),
        ) {
        let cached : V = optional_method(cache, "get", [name, key])
        if truthy(cached) {
          @host.checked(() => call(local_value, "set", [name, cached]))
          |> ignore
        } else {
          @host.checked(() => call(requested, "push", [name])) |> ignore
        }
      }
    }
    if truthy(profile) {
      if truthy(prop(requested, "length")) {
        let mesh : V = wait(() => {
          invoke(send, [v("/api/reference-profile/extrude"), profile])
        })
        @host.checked(() => {
          call(local_value, "set", [
            prop(profile, "name"),
            obj([
              ("key", call(keys, "get", [prop(profile, "name")])),
              ("vertices", prop(mesh, "vertices")),
              ("triangles", prop(mesh, "triangles")),
            ]),
          ])
        })
        |> ignore
      }
    } else {
      let rows : V = wait(() => {
        invoke(send, [
          v("/api/design/preview"),
          obj([("request", request), ("names", requested)]),
        ])
      })
      for name in entries(requested) {
        if truthy(
            @host.checked(() => {
              v(!truthy(call(global_value("Object"), "hasOwn", [rows, name])))
            }),
          ) {
          return @host.reject(
            invoke(global_value("Error"), [
              combine(v("Missing mesh for "), name),
            ]),
          )
        }
        let group_4020 : V = lookup(rows, name)
        let mesh : V = prop(group_4020, "mesh")
        let facts : V = without(group_4020, ["mesh"])
        @host.checked(() => {
          call(local_value, "set", [
            name,
            merge([
              obj([("key", call(keys, "get", [name]))]),
              facts,
              obj([
                (
                  "vertices",
                  call(prop(mesh, "vertices"), "map", [coordinates.val]),
                ),
                ("triangles", prop(mesh, "triangles")),
              ]),
            ]),
          ])
        })
        |> ignore
      }
    }
    let world : V = @host.checked(() => make(global_value("Map"), []))
    if truthy(large) {
      for element_4284 in entries(defs) {
        let group_4284 : V = element_4284
        let name : V = opt(group_4284, "0")
        let def : V = opt(group_4284, "1")
        let prior : V = optional_method(opt(previous, "lightweight"), "get", [
          name,
        ])
        @host.checked(() => {
          call(lightweight, "set", [
            name,
            if truthy(v(same(opt(prior, "key"), call(keys, "get", [name])))) {
              prior
            } else {
              merge([
                obj([]),
                invoke(prop(prop(api_bindings, "dependency_2"), "overview"), [
                  prop(def, "shape"),
                ]),
                obj([("key", call(keys, "get", [name]))]),
              ])
            },
          ])
        })
        |> ignore
        if truthy(@host.checked(() => v(!truthy(call(detail, "has", [name]))))) {
          if truthy(@host.checked(() => call(local_value, "has", [name]))) {
            @host.checked(() => {
              call(cache, "put", [name, call(local_value, "get", [name])])
            })
            |> ignore
          }
          @host.checked(() => call(local_value, "delete", [name])) |> ignore
        }
      }
    }
    let mut total : V = v(0)
    for
      element_4689 in entries(
        call(prop(prop(request, "assembly"), "instances"), "entries", []),
      ) {
      let group_4689 : V = element_4689
      let i : V = opt(group_4689, "0")
      let instance : V = opt(group_4689, "1")
      let group_4756 : V = instance
      let part : V = prop(group_4756, "part")
      let frame : V = prop(group_4756, "frame")
      let id : V = lookup(ids, i)
      let shape : V = @host.checked(() => {
        if truthy(
            then_value(large, () => v(!truthy(call(focus, "includes", [id])))),
          ) {
          call(lightweight, "get", [part])
        } else {
          call(local_value, "get", [part])
        }
      })
      if truthy(v(!truthy(opt(opt(shape, "triangles"), "length")))) {
        return @host.reject(
          invoke(global_value("Error"), [combine(v("No geometry for "), part)]),
        )
      }
      @host.checked(() => {
        total = combine(total, prop(prop(shape, "triangles"), "length"))
        total
      })
      |> ignore
      if truthy(v(number(total) > 750000.0)) {
        return @host.reject(
          invoke(global_value("Error"), [
            v(
              "Preview exceeds 750,000 placed triangles. Open a smaller assembly.",
            ),
          ]),
        )
      }
      let prior : V = optional_method(opt(previous, "world"), "get", [id])
      let pose : V = @host.checked(() => {
        call(global_value("JSON"), "stringify", [frame])
      })
      let same_value : V = then_value(v(same(opt(prior, "local"), shape)), () => {
        v(same(prop(prior, "pose"), pose))
      })
      @host.checked(() => {
        call(world, "set", [
          id,
          if truthy(same_value) {
            prior
          } else {
            merge([
              obj([]),
              place(shape, frame),
              obj([("local", shape), ("pose", pose), ("part", part)]),
            ])
          },
        ])
      })
      |> ignore
    }
    if truthy(
        @host.checked(() => {
          then_value(previous, () => {
            call(ids, "every", [
              v(fn(id : V, i : V) -> V {
                return then_value(
                  v(
                    same(
                      opt(
                        lookup(prop(prop(previous, "scene"), "parts"), i),
                        "id",
                      ),
                      id,
                    ),
                  ),
                  () => {
                    v(
                      same(
                        call(prop(previous, "world"), "get", [id]),
                        call(world, "get", [id]),
                      ),
                    )
                  },
                )
              }),
            ])
          })
        }),
      ) {
      return merge([
        obj([]),
        previous,
        obj([
          ("local", local_value),
          ("lightweight", lightweight),
          ("requested", requested),
          ("cache", cache),
        ]),
      ])
    }
    return obj([
      ("scene", placed_scene(world, ids)),
      ("sourceHash", prop(state, "sourceHash")),
      ("cache", cache),
      ("local", local_value),
      ("world", world),
      ("requested", requested),
      ("lightweight", lightweight),
      ("large", large),
    ])
  })
}

///|
fn placed_scene(world : V, ids : V) -> V {
  let scene : V = obj([
    ("vertices", sequence([])),
    ("triangles", sequence([])),
    ("parts", sequence([])),
  ])
  for id in entries(ids) {
    let item : V = call(world, "get", [id])
    let offset : V = prop(prop(scene, "vertices"), "length")
    call(prop(scene, "parts"), "push", [
      obj([
        ("id", id),
        ("source_name", id),
        (
          "triangle_range",
          obj([
            ("start", prop(prop(scene, "triangles"), "length")),
            ("count", prop(prop(item, "triangles"), "length")),
          ]),
        ),
      ]),
    ])
    |> ignore
    for v_value in entries(prop(item, "vertices")) {
      call(prop(scene, "vertices"), "push", [v_value]) |> ignore
    }
    for face in entries(prop(item, "triangles")) {
      call(prop(scene, "triangles"), "push", [
        call(face, "map", [v(fn(k : V) -> V { return combine(offset, k) })]),
      ])
      |> ignore
    }
  }
  return scene
}

///|
fn project_reference(state : V, previous : V, send : V) -> V {
  promise(() => {
    let layout : V = @host.checked(() => active_source(state))
    let projection : V = wait(() => {
      invoke(send, [v("/api/reference-layout/compose"), layout])
    })
    let world : V = @host.checked(() => make(global_value("Map"), []))
    let scene : V = obj([
      ("vertices", prop(projection, "vertices")),
      ("triangles", prop(projection, "triangles")),
      ("parts", sequence([])),
    ])
    for element_6661 in entries(call(prop(projection, "parts"), "entries", [])) {
      let group_6661 : V = element_6661
      let i : V = opt(group_6661, "0")
      let p : V = opt(group_6661, "1")
      let id : V = lookup(prop(state, "ids"), i)
      let pose : V = @host.checked(() => {
        call(global_value("JSON"), "stringify", [prop(p, "transform")])
      })
      let prior : V = optional_method(opt(previous, "world"), "get", [id])
      @host.checked(() => {
        call(prop(scene, "parts"), "push", [
          obj([
            ("id", id),
            ("source_name", id),
            ("triangle_range", prop(p, "triangle_range")),
          ]),
        ])
      })
      |> ignore
      let a : V = prop(p, "vertex_range")
      let b : V = prop(p, "triangle_range")
      if truthy(
          then_value(v(same(opt(prior, "pose"), pose)), () => {
            v(same(prop(prop(prior, "local"), "key"), prop(p, "source_sha256")))
          }),
        ) {
        @host.checked(() => call(world, "set", [id, prior])) |> ignore
        continue
      }
      @host.checked(() => {
        call(world, "set", [
          id,
          obj([
            ("part", prop(p, "id")),
            ("pose", pose),
            (
              "local",
              obj([
                ("key", prop(p, "source_sha256")),
                ("losses", prop(p, "losses")),
                ("source_sha256", prop(p, "source_sha256")),
              ]),
            ),
            (
              "vertices",
              call(prop(scene, "vertices"), "slice", [
                prop(a, "start"),
                combine(prop(a, "start"), prop(a, "count")),
              ]),
            ),
            (
              "triangles",
              call(
                call(prop(scene, "triangles"), "slice", [
                  prop(b, "start"),
                  combine(prop(b, "start"), prop(b, "count")),
                ]),
                "map",
                [
                  v(fn(face : V) -> V {
                    return call(face, "map", [
                      v(fn(k : V) -> V {
                        return v(number(k) - number(prop(a, "start")))
                      }),
                    ])
                  }),
                ],
              ),
            ),
          ]),
        ])
      })
      |> ignore
    }
    return obj([
      ("scene", scene),
      ("world", world),
      ("requested", sequence([])),
      ("large", v(false)),
      ("sourceHash", prop(state, "sourceHash")),
    ])
  })
}

///|
fn active_source(state : V) -> V {
  if truthy(prop(state, "nativeSource")) {
    return invoke(prop(prop(api_bindings, "dependency_3"), "currentNative"), [
      state,
    ])
  }
  if truthy(v(same(prop(state, "type"), v("reference")))) {
    let defs : V = invoke(
      prop(prop(api_bindings, "dependency_1"), "definitions"),
      [state],
    )
    return obj([
      ("contract_id", v("moonmold.reference-layout.v1")),
      ("name", prop(prop(state, "request"), "project")),
      (
        "instances",
        call(
          prop(prop(prop(state, "request"), "assembly"), "instances"),
          "map",
          [
            v(fn(arg_0 : V) -> V {
              let group_7881 : V = arg_0
              let part : V = prop(group_7881, "part")
              let frame : V = prop(group_7881, "frame")
              let item : V = prop(call(defs, "get", [part]), "reference")
              return merge([
                obj([]),
                item,
                obj([
                  (
                    "transform",
                    merge([
                      obj([]),
                      prop(item, "transform"),
                      obj([
                        (
                          "translation_mm",
                          invoke(coordinates.val, [prop(frame, "origin")]),
                        ),
                      ]),
                    ]),
                  ),
                ]),
              ])
            }),
          ],
        ),
      ),
    ])
  }
  if truthy(prop(state, "profile")) {
    return prop(state, "profile")
  }
  if truthy(v(same(prop(state, "type"), v("recipe")))) {
    return recipe(lookup(prop(prop(state, "request"), "parts"), v(0)))
  }
  return prop(state, "request")
}

///|
fn recipe(def : V) -> V {
  return obj([
    ("schema", v("vectie.moonmold.shape.v1")),
    ("units", v("mm")),
    ("part", prop(def, "part")),
    ("shape", prop(def, "shape")),
  ])
}

///|
let identities : Ref[V] = Ref(undef())

///|
fn input_identities(projection : V, check : V) -> V {
  promise(() => {
    return call(global_value("Promise"), "all", [
      call(sequence([prop(check, "id"), prop(check, "other")]), "map", [
        v(fn(id : V) -> V {
          promise(() => {
            let surface : V = @host.checked(() => {
              call(prop(projection, "world"), "get", [id])
            })
            let group_8649 : V = surface
            let part : V = prop(group_8649, "part")
            let pose : V = prop(group_8649, "pose")
            let local_value : V = prop(group_8649, "local")
            if truthy(
                @host.checked(() => call(identities.val, "has", [surface])),
              ) {
              return @host.checked(() => {
                merge([
                  obj([("id", id)]),
                  call(identities.val, "get", [surface]),
                  obj([]),
                ])
              })
            }
            if truthy(prop(local_value, "overview")) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Load original geometry before measuring."),
                ]),
              )
            }
            let identity : V = if truthy(prop(local_value, "source_sha256")) {
              obj([
                ("reference_sha256", prop(local_value, "source_sha256")),
                ("losses", prop(local_value, "losses")),
              ])
            } else {
              obj([
                (
                  "definition_sha256",
                  wait(() => {
                    invoke(prop(prop(api_bindings, "dependency_1"), "digest"), [
                      prop(local_value, "key"),
                    ])
                  }),
                ),
              ])
            }
            let mesh_sha256 : V = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_1"), "digest"), [
                call(global_value("JSON"), "stringify", [
                  sequence([
                    prop(
                      call(prop(projection, "world"), "get", [id]),
                      "vertices",
                    ),
                    prop(
                      call(prop(projection, "world"), "get", [id]),
                      "triangles",
                    ),
                  ]),
                ]),
              ])
            })
            let facts : V = @host.checked(() => {
              merge([
                obj([
                  ("part", part),
                  ("pose", call(global_value("JSON"), "parse", [pose])),
                ]),
                identity,
                obj([
                  ("mesh_sha256", mesh_sha256),
                  (
                    "sealed_numerical_loops",
                    prop(local_value, "sealed_numerical_loops"),
                  ),
                ]),
              ])
            })
            @host.checked(() => call(identities.val, "set", [surface, facts]))
            |> ignore
            return merge([obj([("id", id)]), facts, obj([])])
          })
        }),
      ]),
    ])
  })
}

///|
fn inspection_report(doc : V, projection : V, check : V, result_value : V) -> V {
  promise(() => {
    let inputs : V = wait(() => input_identities(projection, check))
    return obj([
      ("schema", v("moonmold.design-observation.v1")),
      ("revision", prop(prop(doc, "log"), "head")),
      ("source_sha256", prop(prop(doc, "log"), "source_sha256")),
      ("inputs", inputs),
      ("check", check),
      ("result", result_value),
      ("units", v("mm")),
      (
        "scope",
        v(
          "Digital surfaces. Solid relation available for verified axis-aligned boxes only.",
        ),
      ),
      ("physical_authority", v(false)),
    ])
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  coordinates.val = v(fn(v_value : V) -> V {
    return sequence([prop(v_value, "x"), prop(v_value, "y"), prop(v_value, "z")])
  })
  reflected.val = v(fn(arg_0 : V) -> V {
    let group_278 : V = arg_0
    let x : V = prop(group_278, "x")
    let y : V = prop(group_278, "y")
    let z : V = prop(group_278, "z")
    return v(
      number(
        combine(
          v(
            scalar(x, "x") *
            (scalar(y, "y") * scalar(z, "z") - scalar(y, "z") * scalar(z, "y")) -
            scalar(x, "y") *
            (scalar(y, "x") * scalar(z, "z") - scalar(y, "z") * scalar(z, "x")),
          ),
          v(
            scalar(x, "z") *
            (scalar(y, "x") * scalar(z, "y") - scalar(y, "y") * scalar(z, "x")),
          ),
        ),
      ) <
      0.0,
    )
  })
  identities.val = make(global_value("WeakMap"), [])
  obj([
    ("post", v(post)),
    ("project", v(project)),
    ("placedScene", v(placed_scene)),
    ("activeSource", v(active_source)),
    ("recipe", v(recipe)),
    ("inputIdentities", v(input_identities)),
    ("inspectionReport", v(inspection_report)),
  ])
}
