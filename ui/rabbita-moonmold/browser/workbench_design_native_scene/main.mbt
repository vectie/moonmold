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
  fallback,
  then_value,
  type_name,
  wait,
  promise,
  throw_value,
}

///|
fn current_native(state : V) -> V {
  let group_202 : V = state
  let native_source : V = prop(group_202, "nativeSource")
  let request : V = prop(group_202, "request")
  let defs : V = make(global_value("Map"), [
    call(prop(request, "parts"), "map", [
      v(fn(d : V) -> V { return sequence([prop(d, "part"), d]) }),
    ]),
  ])
  let building : V = v(same(prop(state, "type"), v("building")))
  let placed : V = call(prop(prop(request, "assembly"), "instances"), "map", [
    v(fn(arg_0 : V) -> V {
      let group_393 : V = arg_0
      let part : V = prop(group_393, "part")
      let frame : V = prop(group_393, "frame")
      let group_425 : V = call(defs, "get", [part])
      let record : V = prop(group_425, "record")
      let shape : V = prop(group_425, "shape")
      let moved : V = prop(group_425, "moved")
      let group_478 : V = prop(frame, "origin")
      let x : V = prop(group_478, "x")
      let y : V = prop(group_478, "y")
      let z : V = prop(group_478, "z")
      if truthy(building) {
        return merge([
          obj([]),
          record,
          obj([
            ("dimensions", shape),
            (
              "position",
              merge([
                obj([]),
                prop(record, "position"),
                obj([("xMm", x), ("yMm", y), ("zMm", z)]),
              ]),
            ),
          ]),
        ])
      }
      return merge([
        obj([]),
        record,
        obj([
          (
            "shape",
            if ["x", "y", "z"].any(k => {
                ["x", "y", "z"].any(j => {
                  @host.scalar(prop(frame, k), j) !=
                  (if k == j { 1.0 } else { 0.0 })
                })
              }) {
              sequence([v("Transform"), frame, shape])
            } else if truthy(
                fallback(fallback(fallback(moved, () => x), () => y), () => z),
              ) {
              sequence([v("Move"), prop(frame, "origin"), shape])
            } else {
              shape
            },
          ),
        ]),
      ])
    }),
  ])
  if truthy(building) {
    return merge([obj([]), native_source, obj([("components", placed)])])
  }
  let mut index : V = v(0)
  let schema = if truthy(
      call(prop(request, "parts"), "some", [
        v(fn(d : V) -> Bool {
          truthy(prop(d, "geometry")) || truthy(prop(d, "featureTree"))
        }),
      ]),
    ) {
    v("vectie.moonmold.native-scene.v3")
  } else {
    prop(native_source, "schema")
  }
  return merge([
    obj([]),
    native_source,
    obj([
      ("schema", schema),
      (
        "objects",
        call(prop(native_source, "objects"), "map", [
          v(fn(o : V) -> V {
            return if truthy(v(same(prop(o, "presentation_only"), v(true)))) {
              o
            } else {
              lookup(
                placed,
                {
                  let prior = index
                  ({
                    index = combine(index, v(1))
                    index
                  })
                  |> ignore
                  prior
                },
              )
            }
          }),
        ]),
      ),
    ]),
  ])
}

///|
let decode : Ref[V] = Ref(undef())

///|
let canonical : Ref[V] = Ref(undef())

///|
fn hash(bytes : V) -> V {
  promise(() => {
    let digest : V = make(global_value("Uint8Array"), [
      wait(() => {
        call(prop(global_value("crypto"), "subtle"), "digest", [
          v("SHA-256"),
          bytes,
        ])
      }),
    ])
    return @host.checked(() => {
      combine(
        v("sha256:"),
        call(
          call(global_value("Array"), "from", [
            digest,
            v(fn(n : V) -> V {
              return call(call(n, "toString", [v(16)]), "padStart", [
                v(2),
                v("0"),
              ])
            }),
          ]),
          "join",
          [v("")],
        ),
      )
    })
  })
}

///|
fn surface(bytes : V, count : V) -> V {
  if truthy(
      fallback(
        fallback(fallback(v(!truthy(bytes)), () => v(number(count) < 1.0)), () => {
          v(number(count) > 500000.0)
        }),
        () => {
          v(
            !same(
              prop(bytes, "length"),
              combine(v(84), v(50.0 * number(count))),
            ),
          )
        },
      ),
    ) {
    return throw_value(
      invoke(global_value("Error"), [v("Incomplete native review mesh")]),
    )
  }
  let data : V = make(global_value("DataView"), [
    prop(bytes, "buffer"),
    prop(bytes, "byteOffset"),
    prop(bytes, "length"),
  ])
  if truthy(v(!same(call(data, "getUint32", [v(80), v(true)]), count))) {
    return throw_value(
      invoke(global_value("Error"), [v("Inconsistent triangle count")]),
    )
  }
  let ids : V = make(global_value("Map"), [])
  let vertices : V = sequence([])
  let triangles : V = sequence([])
  for i = v(0); truthy(v(number(i) < number(count))); i = v(number(i) + 1.0) {
    let face : V = sequence([])
    for j = v(0); truthy(v(number(j) < 3.0)); j = v(number(j) + 1.0) {
      let start : V = combine(
        combine(v(96), v(50.0 * number(i))),
        v(12.0 * number(j)),
      )
      let p : V = call(sequence([v(0), v(4), v(8)]), "map", [
        v(fn(k : V) -> V {
          return call(data, "getFloat32", [combine(start, k), v(true)])
        }),
      ])
      if truthy(
          v(
            !truthy(
              call(p, "every", [prop(global_value("Number"), "isFinite")]),
            ),
          ),
        ) {
        return throw_value(
          invoke(global_value("Error"), [v("Invalid surface coordinate")]),
        )
      }
      let key : V = call(p, "join", [v(",")])
      if truthy(v(!truthy(call(ids, "has", [key])))) {
        call(ids, "set", [key, prop(vertices, "length")]) |> ignore
        call(vertices, "push", [p]) |> ignore
      }
      call(face, "push", [call(ids, "get", [key])]) |> ignore
    }
    call(triangles, "push", [face]) |> ignore
  }
  return obj([("vertices", vertices), ("triangles", triangles)])
}

///|
fn review_native(state : V, send : V) -> V {
  promise(() => {
    let source : V = @host.checked(() => current_native(state))
    let payload : V = wait(() => {
      invoke(send, [v("/api/design/native"), obj([("source", source)])])
    })
    if truthy(
        {
          let condition = fallback(
            v(
              !same(
                prop(payload, "schema"),
                v("moonmold.native-design-review.v1"),
              ),
            ),
            () => v(!same(prop(payload, "physical_authority"), v(false))),
          )
          if truthy(condition) {
            condition
          } else {
            v(
              !same(
                prop(payload, "input_digest"),
                wait(() => {
                  hash(
                    call(make(global_value("TextEncoder"), []), "encode", [
                      invoke(canonical.val, [source]),
                    ]),
                  )
                }),
              ),
            )
          }
        },
      ) {
      return @host.reject(
        invoke(global_value("Error"), [
          v("Native review does not match this source."),
        ]),
      )
    }
    let files : V = @host.checked(() => make(global_value("Map"), []))
    let identities : V = obj([])
    for
      element_2958 in entries(
        call(global_value("Object"), "entries", [prop(payload, "files")]),
      ) {
      let group_2958 : V = element_2958
      let name : V = opt(group_2958, "0")
      let file : V = opt(group_2958, "1")
      let bytes : V = @host.checked(() => {
        call(global_value("Uint8Array"), "from", [
          invoke(global_value("atob"), [prop(file, "data")]),
          v(fn(c : V) -> V { return call(c, "charCodeAt", [v(0)]) }),
        ])
      })
      if truthy(
          {
            let condition = v(
              !truthy(
                call(
                  make(global_value("RegExp"), [v("^[A-Za-z0-9_.-]+$"), v("")]),
                  "test",
                  [name],
                ),
              ),
            )
            if truthy(condition) {
              condition
            } else {
              v(!same(prop(file, "digest"), wait(() => hash(bytes))))
            }
          },
        ) {
        return @host.reject(
          invoke(global_value("Error"), [v("Review file digest mismatch")]),
        )
      }
      @host.checked(() => call(files, "set", [name, bytes])) |> ignore
      @host.checked(() => put(identities, string(name), prop(file, "digest")))
      |> ignore
    }
    let report : V = @host.checked(() => {
      invoke(decode.val, [call(files, "get", [v("scene-manifest.json")])])
    })
    let scene : V = @host.checked(() => {
      invoke(decode.val, [call(files, "get", [v("model.scene.json")])])
    })
    let building : V = v(same(prop(state, "type"), v("building")))
    if truthy(
        @host.checked(() => {
          fallback(
            fallback(
              fallback(
                fallback(
                  fallback(
                    fallback(
                      fallback(
                        v(
                          !same(
                            prop(report, "schema"),
                            v("vectie.moonmold.native-scene.report.v1"),
                          ),
                        ),
                        () => {
                          v(
                            !same(
                              prop(report, "construction_release"),
                              v(false),
                            ),
                          )
                        },
                      ),
                      () => v(!same(prop(report, "physical_effects"), v(false))),
                    ),
                    () => {
                      v(!same(prop(report, "simulation_evidence"), v(false)))
                    },
                  ),
                  () => v(!same(prop(report, "units"), v("mm"))),
                ),
                () => {
                  v(
                    !same(
                      prop(report, "coordinate_frame"),
                      v("z-up-right-handed"),
                    ),
                  )
                },
              ),
              () => {
                v(
                  !same(
                    prop(prop(report, "objects"), "length"),
                    prop(prop(scene, "objects"), "length"),
                  ),
                )
              },
            ),
            () => {
              v(
                !same(
                  invoke(canonical.val, [
                    if truthy(building) {
                      invoke(decode.val, [
                        call(files, "get", [v("input-plan.json")]),
                      ])
                    } else {
                      scene
                    },
                  ]),
                  invoke(canonical.val, [source]),
                ),
              )
            },
          )
        }),
      ) {
      return @host.reject(
        invoke(global_value("Error"), [v("Invalid native review lineage")]),
      )
    }
    let world : V = @host.checked(() => make(global_value("Map"), []))
    for element_3959 in entries(call(prop(report, "objects"), "entries", [])) {
      let group_3959 : V = element_3959
      let i : V = opt(group_3959, "0")
      let facts : V = opt(group_3959, "1")
      if truthy(prop(facts, "presentation_only")) {
        continue
      }
      let item : V = lookup(prop(scene, "objects"), i)
      let placed : V = lookup(
        prop(prop(prop(state, "request"), "assembly"), "instances"),
        prop(world, "size"),
      )
      let name : V = combine(combine(v("part-"), i), v(".stl"))
      if truthy(
          fallback(
            fallback(v(!same(prop(facts, "id"), prop(item, "id"))), () => {
              v(!same(prop(facts, "id"), opt(placed, "part")))
            }),
            () => v(!same(prop(item, "presentation_only"), v(false))),
          ),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [
            v("Missing or reordered review component"),
          ]),
        )
      }
      @host.checked(() => {
        call(world, "set", [
          lookup(prop(state, "ids"), prop(world, "size")),
          merge([
            obj([
              ("part", prop(item, "id")),
              (
                "pose",
                call(global_value("JSON"), "stringify", [prop(placed, "frame")]),
              ),
              (
                "local",
                merge([
                  obj([]),
                  facts,
                  obj([
                    ("key", invoke(canonical.val, [item])),
                    (
                      "color",
                      combine(
                        v("#"),
                        call(
                          call(prop(item, "rgb"), "toString", [v(16)]),
                          "padStart",
                          [v(6), v("0")],
                        ),
                      ),
                    ),
                    ("file", name),
                  ]),
                ]),
              ),
            ]),
            surface(call(files, "get", [name]), prop(facts, "triangles")),
            obj([]),
          ]),
        ])
      })
      |> ignore
    }
    if truthy(v(!same(prop(world, "size"), prop(prop(state, "ids"), "length")))) {
      return @host.reject(
        invoke(global_value("Error"), [v("Missing native placements")]),
      )
    }
    let lineage : V = obj([
      ("schema", v("moonmold.native-design-files.v1")),
      ("input_digest", prop(payload, "input_digest")),
      ("executable_digest", prop(payload, "executable_digest")),
      ("files", identities),
      ("physical_authority", v(false)),
      ("simulation_evidence", v(false)),
      ("construction_release", v(false)),
    ])
    return obj([("world", world), ("files", files), ("lineage", lineage)])
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  @host.set_thrower(prop(bindings, "throwValue"))
  decode.val = v(fn(bytes : V) -> V {
    return call(global_value("JSON"), "parse", [
      call(
        make(global_value("TextDecoder"), [
          v("utf-8"),
          obj([("fatal", v(true))]),
        ]),
        "decode",
        [bytes],
      ),
    ])
  })
  canonical.val = v(fn(value : V) -> V {
    return call(global_value("JSON"), "stringify", [
      value,
      v(fn(__value : V, v_value : V) -> V {
        return if truthy(
            then_value(
              then_value(v_value, () => {
                v(same(v(type_name(v_value)), v("object")))
              }),
              () => {
                v(!truthy(call(global_value("Array"), "isArray", [v_value])))
              },
            ),
          ) {
          call(global_value("Object"), "fromEntries", [
            call(
              call(call(global_value("Object"), "keys", [v_value]), "sort", []),
              "map",
              [v(fn(k : V) -> V { return sequence([k, lookup(v_value, k)]) })],
            ),
          ])
        } else {
          v_value
        }
      }),
    ])
  })
  obj([("currentNative", v(current_native)), ("reviewNative", v(review_native))])
}
