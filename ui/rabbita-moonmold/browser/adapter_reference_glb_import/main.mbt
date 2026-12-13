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
  type_name,
  scalar,
  throw_value,
  wrap_exception,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let reject : Ref[V] = Ref(undef())

///|
let object_value : Ref[V] = Ref(undef())

///|
let integer : Ref[V] = Ref(undef())

///|
let vector : Ref[V] = Ref(undef())

///|
let identity : Ref[V] = Ref(undef())

///|
let multiply : Ref[V] = Ref(undef())

///|
let determinant : Ref[V] = Ref(undef())

///|
let k_glb_coordinate_mapping : Ref[V] = Ref(undef())

///|
fn local_matrix(node : V, label : V) -> V {
  if truthy(v(!same(prop(node, "matrix"), undef()))) {
    if truthy(
        call(sequence([v("translation"), v("rotation"), v("scale")]), "some", [
          v(fn(key : V) -> V { return v(!same(lookup(node, key), undef())) }),
        ]),
      ) {
      invoke(reject.val, [
        v(string(label) + ": matrix and TRS cannot be combined"),
      ])
      |> ignore
    }
    let m : V = invoke(vector.val, [
      prop(node, "matrix"),
      v(16),
      v(string(label) + " matrix"),
    ])
    if truthy(
        fallback(
          fallback(
            fallback(v(!same(lookup(m, v(3)), v(0))), () => {
              v(!same(lookup(m, v(7)), v(0)))
            }),
            () => v(!same(lookup(m, v(11)), v(0))),
          ),
          () => v(!same(lookup(m, v(15)), v(1))),
        ),
      ) {
      invoke(reject.val, [v(string(label) + ": matrix must be affine")])
      |> ignore
    }
    let columns : V = call(sequence([v(0), v(4), v(8)]), "map", [
      v(fn(i : V) -> V { return call(m, "slice", [i, combine(i, v(3))]) }),
    ])
    let lengths : V = call(columns, "map", [
      v(fn(v_value : V) -> V {
        return call(
          global_value("Math"),
          "hypot",
          spread([v(call(global_value("Array"), "from", [v_value]))]).cast(),
        )
      }),
    ])
    if truthy(
        call(lengths, "some", [v(fn(n : V) -> V { return v(same(n, v(0))) })]),
      ) {
      invoke(reject.val, [v(string(label) + ": singular matrix")]) |> ignore
    }
    for a = v(0); truthy(v(number(a) < 3.0)); a = v(number(a) + 1.0) {
      for b = combine(a, v(1))
          truthy(v(number(b) < 3.0))
          b = v(number(b) + 1.0) {
        if truthy(
            v(
              number(
                call(global_value("Math"), "abs", [
                  call(lookup(columns, a), "reduce", [
                    v(fn(s : V, n : V, i : V) -> V {
                      return combine(
                        s,
                        v(number(n) * number(lookup(lookup(columns, b), i))),
                      )
                    }),
                    v(0),
                  ]),
                ]),
              ) >
              number(lookup(lengths, a)) * number(lookup(lengths, b)) * 1.0e-7,
            ),
          ) {
          invoke(reject.val, [
            v(
              string(label) +
              ": local matrix must be decomposable into TRS without shear",
            ),
          ])
          |> ignore
        }
      }
    }
    return m
  }
  let t : V = invoke(vector.val, [
    coalesce(prop(node, "translation"), () => sequence([v(0), v(0), v(0)])),
    v(3),
    v(string(label) + " translation"),
  ])
  let s : V = invoke(vector.val, [
    coalesce(prop(node, "scale"), () => sequence([v(1), v(1), v(1)])),
    v(3),
    v(string(label) + " scale"),
  ])
  let group_2057 : V = invoke(vector.val, [
    coalesce(prop(node, "rotation"), () => sequence([v(0), v(0), v(0), v(1)])),
    v(4),
    v(string(label) + " rotation"),
  ])
  let x : V = opt(group_2057, "0")
  let y : V = opt(group_2057, "1")
  let z : V = opt(group_2057, "2")
  let w : V = opt(group_2057, "3")
  if truthy(call(s, "some", [v(fn(n : V) -> V { return v(same(n, v(0))) })])) {
    invoke(reject.val, [v(string(label) + ": zero scale is unsupported")])
    |> ignore
  }
  if truthy(
      v(
        number(
          call(global_value("Math"), "abs", [
            v(number(call(global_value("Math"), "hypot", [x, y, z, w])) - 1.0),
          ]),
        ) >
        0.000001,
      ),
    ) {
    invoke(reject.val, [
      v(string(label) + ": rotation must be a unit quaternion"),
    ])
    |> ignore
  }
  return sequence(
    spread([
      sequence([
        v(
          (
            1.0 -
            2.0 *
            number(combine(v(number(y) * number(y)), v(number(z) * number(z))))
          ) *
          number(lookup(s, v(0))),
        ),
      ]),
      sequence([
        v(
          2.0 *
          number(combine(v(number(x) * number(y)), v(number(z) * number(w)))) *
          number(lookup(s, v(0))),
        ),
      ]),
      sequence([
        v(
          2.0 *
          (number(x) * number(z) - number(y) * number(w)) *
          number(lookup(s, v(0))),
        ),
      ]),
      sequence([v(0)]),
      sequence([
        v(
          2.0 *
          (number(x) * number(y) - number(z) * number(w)) *
          number(lookup(s, v(1))),
        ),
      ]),
      sequence([
        v(
          (
            1.0 -
            2.0 *
            number(combine(v(number(x) * number(x)), v(number(z) * number(z))))
          ) *
          number(lookup(s, v(1))),
        ),
      ]),
      sequence([
        v(
          2.0 *
          number(combine(v(number(y) * number(z)), v(number(x) * number(w)))) *
          number(lookup(s, v(1))),
        ),
      ]),
      sequence([v(0)]),
      sequence([
        v(
          2.0 *
          number(combine(v(number(x) * number(z)), v(number(y) * number(w)))) *
          number(lookup(s, v(2))),
        ),
      ]),
      sequence([
        v(
          2.0 *
          (number(y) * number(z) - number(x) * number(w)) *
          number(lookup(s, v(2))),
        ),
      ]),
      sequence([
        v(
          (
            1.0 -
            2.0 *
            number(combine(v(number(x) * number(x)), v(number(y) * number(y))))
          ) *
          number(lookup(s, v(2))),
        ),
      ]),
      sequence([v(0)]),
      v(call(global_value("Array"), "from", [t])),
      sequence([v(1)]),
    ]).cast(),
  )
}

///|
fn parse_reference_glb(bytes : V, node_ids : V) -> V {
  if truthy(
      fallback(
        fallback(
          v(!truthy(call(global_value("Buffer"), "isBuffer", [bytes]))),
          () => v(scalar(bytes, "length") > 400000.0),
        ),
        () => v(scalar(bytes, "length") < 28.0),
      ),
    ) {
    invoke(reject.val, [v("GLB requires 28 through 400000 bytes")]) |> ignore
  }
  if truthy(
      fallback(
        fallback(
          v(!same(call(bytes, "readUInt32LE", [v(0)]), v(1179937895.0))),
          () => v(!same(call(bytes, "readUInt32LE", [v(4)]), v(2))),
        ),
        () => {
          v(!same(call(bytes, "readUInt32LE", [v(8)]), prop(bytes, "length")))
        },
      ),
    ) {
    invoke(reject.val, [v("GLB 2.0 header or exact byte length is invalid")])
    |> ignore
  }
  let mut cursor : V = v(12)
  let chunks : V = sequence([])
  while truthy(v(number(cursor) < scalar(bytes, "length"))) {
    if truthy(v(number(combine(cursor, v(8))) > scalar(bytes, "length"))) {
      invoke(reject.val, [v("Truncated GLB chunk header")]) |> ignore
    }
    let length : V = call(bytes, "readUInt32LE", [cursor])
    let type_value : V = call(bytes, "readUInt32LE", [combine(cursor, v(4))])
    if truthy(
        fallback(v(number(length).mod(4.0)), () => {
          v(
            number(combine(combine(cursor, v(8)), length)) >
            scalar(bytes, "length"),
          )
        }),
      ) {
      invoke(reject.val, [v("GLB chunk length or alignment is invalid")])
      |> ignore
    }
    call(chunks, "push", [
      obj([
        ("type", type_value),
        (
          "data",
          call(bytes, "subarray", [
            combine(cursor, v(8)),
            combine(combine(cursor, v(8)), length),
          ]),
        ),
      ]),
    ])
    |> ignore
    ({
      cursor = combine(cursor, combine(v(8), length))
      cursor
    })
    |> ignore
  }
  if truthy(
      fallback(
        fallback(v(!same(prop(chunks, "length"), v(2))), () => {
          v(!same(prop(lookup(chunks, v(0)), "type"), v(1313821514.0)))
        }),
        () => v(!same(prop(lookup(chunks, v(1)), "type"), v(5130562))),
      ),
    ) {
    invoke(reject.val, [
      v(
        "Use a GLB with exactly one JSON chunk followed by one embedded BIN chunk",
      ),
    ])
    |> ignore
  }
  let mut gltf : V = undef()
  let attempted = wrap_exception(() => {
    ({
      gltf = call(global_value("JSON"), "parse", [
        call(
          make(global_value("TextDecoder"), [
            v("utf-8"),
            obj([("fatal", v(true))]),
          ]),
          "decode",
          [prop(lookup(chunks, v(0)), "data")],
        ),
      ])
      gltf
    })
    |> ignore
    fallthrough
  })
  match attempted {
    Ok(value) => if !same(value, fallthrough) { return value }
    Err(thrown) => {
      ignore(thrown)
      invoke(reject.val, [v("GLB JSON must be valid UTF-8 JSON")]) |> ignore
    }
  }
  invoke(object_value.val, [gltf, v("glTF")]) |> ignore
  invoke(object_value.val, [prop(gltf, "asset"), v("asset")]) |> ignore
  if truthy(
      fallback(v(!same(prop(prop(gltf, "asset"), "version"), v("2.0"))), () => {
        then_value(v(!same(prop(prop(gltf, "asset"), "minVersion"), undef())), () => {
          v(!same(prop(prop(gltf, "asset"), "minVersion"), v("2.0")))
        })
      }),
    ) {
    invoke(reject.val, [v("Only glTF 2.0 assets are supported")]) |> ignore
  }
  let pending : V = sequence([gltf])
  let mut visited : V = v(0)
  while truthy(prop(pending, "length")) {
    let item : V = call(pending, "pop", [])
    if truthy(
        fallback(v(!truthy(item)), () => {
          v(!same(v(type_name(item)), v("object")))
        }),
      ) {
      continue
    }
    if truthy(
        v(
          number(
            {
              visited = combine(visited, v(1))
              visited
            },
          ) >
          50000.0,
        ),
      ) {
      invoke(reject.val, [v("GLB JSON structure exceeds supported complexity")])
      |> ignore
    }
    if truthy(
        then_value(
          then_value(
            v(!truthy(call(global_value("Array"), "isArray", [item]))),
            () => v(!same(prop(item, "extensions"), undef())),
          ),
          () => {
            prop(
              call(global_value("Object"), "keys", [
                invoke(object_value.val, [
                  prop(item, "extensions"),
                  v("extensions"),
                ]),
              ]),
              "length",
            )
          },
        ),
      ) {
      invoke(reject.val, [
        v("GLB extensions are unsupported; export uncompressed core glTF 2.0"),
      ])
      |> ignore
    }
    for element_4595 in entries(call(global_value("Object"), "entries", [item])) {
      let group_4595 : V = element_4595
      let key : V = opt(group_4595, "0")
      let value : V = opt(group_4595, "1")
      if truthy(v(!same(key, v("extras")))) {
        call(pending, "push", [value]) |> ignore
      }
    }
  }
  for
    key in entries(
      sequence([
        v("extensionsUsed"),
        v("extensionsRequired"),
        v("animations"),
        v("skins"),
      ]),
    ) {
    if truthy(
        then_value(v(!same(lookup(gltf, key), undef())), () => {
          fallback(
            v(
              !truthy(
                call(global_value("Array"), "isArray", [lookup(gltf, key)]),
              ),
            ),
            () => prop(lookup(gltf, key), "length"),
          )
        }),
      ) {
      invoke(reject.val, [
        v(string(key) + " are unsupported; export a static unskinned core GLB"),
      ])
      |> ignore
    }
  }
  if truthy(
      fallback(
        v(
          !truthy(
            call(global_value("Array"), "isArray", [prop(gltf, "buffers")]),
          ),
        ),
        () => v(!same(prop(prop(gltf, "buffers"), "length"), v(1))),
      ),
    ) {
    invoke(reject.val, [v("GLB requires exactly one embedded buffer")])
    |> ignore
  }
  let buffer : V = invoke(object_value.val, [
    lookup(prop(gltf, "buffers"), v(0)),
    v("buffer"),
  ])
  let binary : V = prop(lookup(chunks, v(1)), "data")
  if truthy(v(!same(prop(buffer, "uri"), undef()))) {
    invoke(reject.val, [v("External and data-URI buffers are unsupported")])
    |> ignore
  }
  let buffer_length : V = invoke(integer.val, [
    prop(buffer, "byteLength"),
    v(1),
    prop(binary, "length"),
    v("buffer byteLength"),
  ])
  if truthy(
      fallback(v(scalar(binary, "length") - number(buffer_length) > 3.0), () => {
        call(call(binary, "subarray", [buffer_length]), "some", [
          v(fn(n : V) -> V { return v(!same(n, v(0))) }),
        ])
      }),
    ) {
    invoke(reject.val, [v("BIN may have at most three zero padding bytes")])
    |> ignore
  }
  for
    key in entries(
      sequence([
        v("bufferViews"),
        v("accessors"),
        v("meshes"),
        v("nodes"),
        v("scenes"),
      ]),
    ) {
    if truthy(
        fallback(
          fallback(
            v(
              !truthy(
                call(global_value("Array"), "isArray", [lookup(gltf, key)]),
              ),
            ),
            () => v(!truthy(prop(lookup(gltf, key), "length"))),
          ),
          () => {
            v(
              scalar(lookup(gltf, key), "length") >
              number(
                if truthy(v(same(key, v("nodes")))) {
                  v(256)
                } else {
                  v(4096)
                },
              ),
            )
          },
        ),
      ) {
      invoke(reject.val, [v(string(key) + " requires a nonempty bounded array")])
      |> ignore
    }
  }
  let losses : V = make(global_value("Set"), [
    sequence([
      v(
        "Node hierarchy and transforms are baked into source geometry; layout placements remain independently editable",
      ),
      v(
        "No welding, topology repair, engineering assessment or physical authority",
      ),
    ]),
  ])
  if truthy(
      fallback(
        fallback(opt(prop(gltf, "materials"), "length"), () => {
          opt(prop(gltf, "images"), "length")
        }),
        () => opt(prop(gltf, "textures"), "length"),
      ),
    ) {
    call(losses, "add", [
      v(
        "Materials, images and textures are omitted; external image URIs are never fetched",
      ),
    ])
    |> ignore
  }
  if truthy(opt(prop(gltf, "cameras"), "length")) {
    call(losses, "add", [v("Cameras are omitted")]) |> ignore
  }
  if truthy(v(scalar(prop(gltf, "scenes"), "length") > 1.0)) {
    call(losses, "add", [
      v("Only the explicit default scene is imported; other scenes are omitted"),
    ])
    |> ignore
  }
  let scene_index : V = if truthy(v(same(prop(gltf, "scene"), undef()))) {
    if truthy(v(same(prop(prop(gltf, "scenes"), "length"), v(1)))) {
      v(0)
    } else {
      invoke(reject.val, [
        v("Multiple scenes require an explicit default scene"),
      ])
    }
  } else {
    invoke(integer.val, [
      prop(gltf, "scene"),
      v(0),
      v(scalar(prop(gltf, "scenes"), "length") - 1.0),
      v("default scene"),
    ])
  }
  fn index(value : V, array : V, label : V) -> V {
    return invoke(integer.val, [
      value,
      v(0),
      v(scalar(array, "length") - 1.0),
      label,
    ])
  }
  let views : V = call(prop(gltf, "bufferViews"), "map", [
    v(fn(value : V, i : V) -> V {
      let view : V = invoke(object_value.val, [
        value,
        v("bufferView " + string(i)),
      ])
      if truthy(v(!same(prop(view, "buffer"), v(0)))) {
        invoke(reject.val, [
          v("bufferView " + string(i) + " must use embedded buffer 0"),
        ])
        |> ignore
      }
      let offset : V = invoke(integer.val, [
        coalesce(prop(view, "byteOffset"), () => v(0)),
        v(0),
        buffer_length,
        v("bufferView offset"),
      ])
      let length : V = invoke(integer.val, [
        prop(view, "byteLength"),
        v(1),
        buffer_length,
        v("bufferView length"),
      ])
      if truthy(v(number(combine(offset, length)) > number(buffer_length))) {
        invoke(reject.val, [
          v("bufferView " + string(i) + " exceeds embedded buffer"),
        ])
        |> ignore
      }
      if truthy(v(!same(prop(view, "byteStride"), undef()))) {
        invoke(integer.val, [
          prop(view, "byteStride"),
          v(4),
          v(252),
          v("byteStride"),
        ])
        |> ignore
        if truthy(v(number(prop(view, "byteStride")).mod(4.0))) {
          invoke(reject.val, [v("byteStride must be a multiple of four")])
          |> ignore
        }
      }
      return merge([
        obj([]),
        view,
        obj([("byteOffset", offset), ("byteLength", length)]),
      ])
    }),
  ])
  let cache : V = make(global_value("Map"), [])
  fn accessor_value(id : V, position : V) -> V {
    index(id, prop(gltf, "accessors"), v("accessor index")) |> ignore
    let key : V = v(string(id) + "/" + string(position))
    if truthy(call(cache, "has", [key])) {
      return call(cache, "get", [key])
    }
    let a : V = invoke(object_value.val, [
      lookup(prop(gltf, "accessors"), id),
      v("accessor " + string(id)),
    ])
    if truthy(
        fallback(v(!same(prop(a, "sparse"), undef())), () => {
          then_value(v(!same(prop(a, "normalized"), undef())), () => {
            v(!same(prop(a, "normalized"), v(false)))
          })
        }),
      ) {
      invoke(reject.val, [
        v(
          "accessor " +
          string(id) +
          ": sparse or normalized data is unsupported",
        ),
      ])
      |> ignore
    }
    let size : V = lookup(
      obj([("5121", v(1)), ("5123", v(2)), ("5125", v(4)), ("5126", v(4))]),
      prop(a, "componentType"),
    )
    if truthy(
        if truthy(position) {
          fallback(v(!same(prop(a, "type"), v("VEC3"))), () => {
            v(!same(prop(a, "componentType"), v(5126)))
          })
        } else {
          fallback(v(!same(prop(a, "type"), v("SCALAR"))), () => {
            v(
              !truthy(
                call(sequence([v(5121), v(5123), v(5125)]), "includes", [
                  prop(a, "componentType"),
                ]),
              ),
            )
          })
        },
      ) {
      invoke(reject.val, [
        v(
          "accessor " +
          string(id) +
          ": use FLOAT VEC3 positions and unsigned integer SCALAR indices",
        ),
      ])
      |> ignore
    }
    let count : V = invoke(integer.val, [
      prop(a, "count"),
      v(1),
      if truthy(position) {
        v(40000)
      } else {
        v(120000)
      },
      v("accessor " + string(id) + " count"),
    ])
    let width : V = if truthy(position) { v(3) } else { v(1) }
    let view : V = lookup(
      views,
      index(prop(a, "bufferView"), views, v("accessor bufferView")),
    )
    let offset : V = invoke(integer.val, [
      coalesce(prop(a, "byteOffset"), () => v(0)),
      v(0),
      prop(view, "byteLength"),
      v("accessor offset"),
    ])
    let stride : V = coalesce(prop(view, "byteStride"), () => {
      v(number(size) * number(width))
    })
    if truthy(
        fallback(
          fallback(v(number(offset).mod(number(size))), () => {
            v(
              number(combine(offset, prop(view, "byteOffset"))).mod(
                number(size),
              ),
            )
          }),
          () => {
            then_value(position, () => {
              fallback(v(number(offset).mod(4.0)), () => {
                v(number(combine(offset, prop(view, "byteOffset"))).mod(4.0))
              })
            })
          },
        ),
      ) {
      invoke(reject.val, [
        v("accessor " + string(id) + ": invalid component alignment"),
      ])
      |> ignore
    }
    if truthy(
        fallback(v(number(stride) < number(size) * number(width)), () => {
          then_value(v(!truthy(position)), () => {
            v(!same(prop(view, "byteStride"), undef()))
          })
        }),
      ) {
      invoke(reject.val, [
        v("accessor " + string(id) + ": unsupported byte stride"),
      ])
      |> ignore
    }
    if truthy(
        v(
          number(
            combine(
              combine(offset, v((number(count) - 1.0) * number(stride))),
              v(number(size) * number(width)),
            ),
          ) >
          number(prop(view, "byteLength")),
        ),
      ) {
      invoke(reject.val, [
        v("accessor " + string(id) + ": data exceeds bufferView"),
      ])
      |> ignore
    }
    let values : V = sequence([])
    for i = v(0); truthy(v(number(i) < number(count))); i = v(number(i) + 1.0) {
      let base : V = combine(
        combine(prop(view, "byteOffset"), offset),
        v(number(i) * number(stride)),
      )
      let value : V = if truthy(position) {
        call(sequence([v(0), v(1), v(2)]), "map", [
          v(fn(axis : V) -> V {
            return call(binary, "readFloatLE", [
              combine(base, v(number(axis) * 4.0)),
            ])
          }),
        ])
      } else if truthy(v(same(size, v(1)))) {
        call(binary, "readUInt8", [base])
      } else if truthy(v(same(size, v(2)))) {
        call(binary, "readUInt16LE", [base])
      } else {
        call(binary, "readUInt32LE", [base])
      }
      if truthy(
          then_value(position, () => {
            call(value, "some", [
              v(fn(n : V) -> V {
                return v(!truthy(call(global_value("Number"), "isFinite", [n])))
              }),
            ])
          }),
        ) {
        invoke(reject.val, [
          v("accessor " + string(id) + ": non-finite position"),
        ])
        |> ignore
      }
      call(values, "push", [value]) |> ignore
    }
    call(cache, "set", [key, values]) |> ignore
    return values
  }
  let mesh_cache : V = make(global_value("Map"), [])
  fn mesh_data(id : V) -> V {
    index(id, prop(gltf, "meshes"), v("mesh index")) |> ignore
    if truthy(call(mesh_cache, "has", [id])) {
      return call(mesh_cache, "get", [id])
    }
    let mesh : V = invoke(object_value.val, [
      lookup(prop(gltf, "meshes"), id),
      v("mesh " + string(id)),
    ])
    let vertices : V = sequence([])
    let triangles : V = sequence([])
    if truthy(
        fallback(
          fallback(
            fallback(v(!same(prop(mesh, "weights"), undef())), () => {
              v(
                !truthy(
                  call(global_value("Array"), "isArray", [
                    prop(mesh, "primitives"),
                  ]),
                ),
              )
            }),
            () => v(!truthy(prop(prop(mesh, "primitives"), "length"))),
          ),
          () => v(scalar(prop(mesh, "primitives"), "length") > 256.0),
        ),
      ) {
      invoke(reject.val, [
        v(
          "mesh " +
          string(id) +
          ": use 1–256 static primitives without morph weights",
        ),
      ])
      |> ignore
    }
    for element_9414 in entries(call(prop(mesh, "primitives"), "entries", [])) {
      let group_9414 : V = element_9414
      let p : V = opt(group_9414, "0")
      let primitive : V = opt(group_9414, "1")
      invoke(object_value.val, [
        primitive,
        v("mesh " + string(id) + " primitive " + string(p)),
      ])
      |> ignore
      let attrs : V = invoke(object_value.val, [
        prop(primitive, "attributes"),
        v("primitive attributes"),
      ])
      if truthy(
          fallback(
            v(!same(coalesce(prop(primitive, "mode"), () => v(4)), v(4))),
            () => v(!same(prop(primitive, "targets"), undef())),
          ),
        ) {
        invoke(reject.val, [
          v(
            "mesh " +
            string(id) +
            " primitive " +
            string(p) +
            ": only static TRIANGLES are supported",
          ),
        ])
        |> ignore
      }
      if truthy(
          call(call(global_value("Object"), "keys", [attrs]), "some", [
            v(fn(key : V) -> V {
              return call(
                make(global_value("RegExp"), [v("^(JOINTS|WEIGHTS)_"), v("")]),
                "test",
                [key],
              )
            }),
          ]),
        ) {
        invoke(reject.val, [v("Skinned attributes are unsupported")]) |> ignore
      }
      let positions : V = accessor_value(prop(attrs, "POSITION"), v(true))
      let indices : V = if truthy(v(same(prop(primitive, "indices"), undef()))) {
        call(positions, "map", [v(fn(__value : V, i : V) -> V { return i })])
      } else {
        accessor_value(prop(primitive, "indices"), v(false))
      }
      if truthy(
          fallback(v(scalar(indices, "length").mod(3.0)), () => {
            call(indices, "some", [
              v(fn(i : V) -> V {
                return fallback(
                  fallback(v(number(i) >= scalar(positions, "length")), () => {
                    v(same(i, v(4294967295.0)))
                  }),
                  () => {
                    then_value(v(!same(prop(primitive, "indices"), undef())), () => {
                      v(
                        same(
                          i,
                          lookup(
                            obj([("5121", v(255)), ("5123", v(65535))]),
                            prop(
                              lookup(
                                prop(gltf, "accessors"),
                                prop(primitive, "indices"),
                              ),
                              "componentType",
                            ),
                          ),
                        ),
                      )
                    })
                  },
                )
              }),
            ])
          }),
        ) {
        invoke(reject.val, [
          v(
            "mesh " +
            string(id) +
            " primitive " +
            string(p) +
            ": invalid triangle indices",
          ),
        ])
        |> ignore
      }
      if truthy(
          fallback(
            v(
              number(
                combine(prop(vertices, "length"), prop(positions, "length")),
              ) >
              40000.0,
            ),
            () => {
              v(
                number(
                  combine(
                    prop(triangles, "length"),
                    v(scalar(indices, "length") / 3.0),
                  ),
                ) >
                40000.0,
              )
            },
          ),
        ) {
        invoke(reject.val, [v("Mesh exceeds 40000 vertices or triangles")])
        |> ignore
      }
      for key in entries(call(global_value("Object"), "keys", [attrs])) {
        if truthy(v(!same(key, v("POSITION")))) {
          call(losses, "add", [
            v("Vertex attribute " + string(key) + " is omitted"),
          ])
          |> ignore
        }
      }
      let start : V = prop(vertices, "length")
      call(
        vertices,
        "push",
        spread([v(call(global_value("Array"), "from", [positions]))]).cast(),
      )
      |> ignore
      for i = v(0)
          truthy(v(number(i) < scalar(indices, "length")))
          i = combine(i, v(3)) {
        call(triangles, "push", [
          call(call(indices, "slice", [i, combine(i, v(3))]), "map", [
            v(fn(n : V) -> V { return combine(n, start) }),
          ]),
        ])
        |> ignore
      }
    }
    let result_value : V = obj([
      ("vertices", vertices),
      ("triangles", triangles),
    ])
    call(mesh_cache, "set", [id, result_value]) |> ignore
    return result_value
  }
  let nodes : V = call(prop(gltf, "nodes"), "map", [
    v(fn(node : V, i : V) -> V {
      invoke(object_value.val, [node, v("node " + string(i))]) |> ignore
      if truthy(
          fallback(v(!same(prop(node, "skin"), undef())), () => {
            v(!same(prop(node, "weights"), undef()))
          }),
        ) {
        invoke(reject.val, [
          v(
            "node " + string(i) + ": skinning and morph weights are unsupported",
          ),
        ])
        |> ignore
      }
      if truthy(v(!same(prop(node, "mesh"), undef()))) {
        index(prop(node, "mesh"), prop(gltf, "meshes"), v("node mesh"))
        |> ignore
      }
      if truthy(
          then_value(v(!same(prop(node, "name"), undef())), () => {
            fallback(v(!same(v(type_name(prop(node, "name"))), v("string"))), () => {
              v(scalar(prop(node, "name"), "length") > 200.0)
            })
          }),
        ) {
        invoke(reject.val, [
          v("node " + string(i) + ": name must be at most 200 characters"),
        ])
        |> ignore
      }
      if truthy(
          then_value(v(!same(prop(node, "children"), undef())), () => {
            fallback(
              v(
                !truthy(
                  call(global_value("Array"), "isArray", [
                    prop(node, "children"),
                  ]),
                ),
              ),
              () => v(scalar(prop(node, "children"), "length") > 256.0),
            )
          }),
        ) {
        invoke(reject.val, [v("node " + string(i) + ": invalid children")])
        |> ignore
      }
      return merge([
        obj([]),
        node,
        obj([
          ("local", local_matrix(node, v("node " + string(i)))),
          ("children", coalesce(prop(node, "children"), () => sequence([]))),
        ]),
      ])
    }),
  ])
  let parent : V = make(global_value("Map"), [])
  call(nodes, "forEach", [
    v(fn(node : V, i : V) -> V {
      return call(prop(node, "children"), "forEach", [
        v(fn(child : V) -> V {
          index(child, nodes, v("child node")) |> ignore
          if truthy(call(parent, "has", [child])) {
            invoke(reject.val, [
              v(
                "Scene nodes must have exactly one parent; repeated children are unsupported",
              ),
            ])
            |> ignore
          }
          call(parent, "set", [child, i]) |> ignore
          undef()
        }),
      ])
    }),
  ])
  |> ignore
  for i = v(0)
      truthy(v(number(i) < scalar(nodes, "length")))
      i = v(number(i) + 1.0) {
    let mut id : V = i
    let mut depth : V = v(0)
    let path : V = make(global_value("Set"), [])
    while truthy(v(!same(id, undef()))) {
      if truthy(call(path, "has", [id])) {
        invoke(reject.val, [v("Node hierarchy contains a cycle")]) |> ignore
      }
      call(path, "add", [id]) |> ignore
      if truthy(
          v(
            number(
              {
                depth = combine(depth, v(1))
                depth
              },
            ) >
            64.0,
          ),
        ) {
        invoke(reject.val, [v("Node hierarchy exceeds 64 levels")]) |> ignore
      }
      ({
        id = call(parent, "get", [id])
        id
      })
      |> ignore
    }
  }
  for element_11959 in entries(call(prop(gltf, "scenes"), "entries", [])) {
    let group_11959 : V = element_11959
    let i : V = opt(group_11959, "0")
    let scene : V = opt(group_11959, "1")
    invoke(object_value.val, [scene, v("scene " + string(i))]) |> ignore
    if truthy(
        fallback(
          fallback(
            v(
              !truthy(
                call(global_value("Array"), "isArray", [prop(scene, "nodes")]),
              ),
            ),
            () => v(!truthy(prop(prop(scene, "nodes"), "length"))),
          ),
          () => v(scalar(prop(scene, "nodes"), "length") > 256.0),
        ),
      ) {
      invoke(reject.val, [v("scene " + string(i) + ": needs root nodes")])
      |> ignore
    }
    let seen : V = make(global_value("Set"), [])
    for id in entries(prop(scene, "nodes")) {
      index(id, nodes, v("scene node")) |> ignore
      if truthy(
          fallback(call(parent, "has", [id]), () => call(seen, "has", [id])),
        ) {
        invoke(reject.val, [v("Scene roots must be unique parentless nodes")])
        |> ignore
      }
      call(seen, "add", [id]) |> ignore
    }
  }
  let reachable : V = sequence([])
  fn walk(id : V, world : V) -> V {
    let node : V = lookup(nodes, id)
    let matrix : V = invoke(multiply.val, [world, prop(node, "local")])
    if truthy(
        fallback(
          fallback(
            call(matrix, "some", [
              v(fn(n : V) -> V {
                return v(!truthy(call(global_value("Number"), "isFinite", [n])))
              }),
            ]),
            () => {
              v(
                !truthy(
                  call(global_value("Number"), "isFinite", [
                    invoke(determinant.val, [matrix]),
                  ]),
                ),
              )
            },
          ),
          () => v(same(invoke(determinant.val, [matrix]), v(0))),
        ),
      ) {
      invoke(reject.val, [
        v("node " + string(id) + ": world transform is singular or non-finite"),
      ])
      |> ignore
    }
    if truthy(v(!same(prop(node, "mesh"), undef()))) {
      call(reachable, "push", [
        obj([("id", id), ("node", node), ("matrix", matrix)]),
      ])
      |> ignore
    }
    for child in entries(prop(node, "children")) {
      walk(child, matrix) |> ignore
    }
    undef()
  }
  for id in entries(prop(lookup(prop(gltf, "scenes"), scene_index), "nodes")) {
    walk(id, invoke(identity.val, [])) |> ignore
  }
  if truthy(v(!truthy(prop(reachable, "length")))) {
    invoke(reject.val, [v("The default scene has no mesh nodes")]) |> ignore
  }
  if truthy(
      then_value(v(!same(node_ids, undef())), () => {
        fallback(
          fallback(
            fallback(
              fallback(
                v(!truthy(call(global_value("Array"), "isArray", [node_ids]))),
                () => v(!truthy(prop(node_ids, "length"))),
              ),
              () => v(scalar(node_ids, "length") > 256.0),
            ),
            () => {
              v(
                !same(
                  prop(make(global_value("Set"), [node_ids]), "size"),
                  prop(node_ids, "length"),
                ),
              )
            },
          ),
          () => {
            call(node_ids, "some", [
              v(fn(id : V) -> V {
                return fallback(
                  v(!truthy(call(global_value("Number"), "isInteger", [id]))),
                  () => {
                    v(
                      !truthy(
                        call(reachable, "some", [
                          v(fn(n : V) -> V { return v(same(prop(n, "id"), id)) }),
                        ]),
                      ),
                    )
                  },
                )
              }),
            ])
          },
        )
      }),
    ) {
    invoke(reject.val, [
      v("node_ids must select unique mesh-node indices in the default scene"),
    ])
    |> ignore
  }
  let vertices : V = sequence([])
  let triangles : V = sequence([])
  let parts : V = sequence([])
  for element_13238 in entries(reachable) {
    let group_13238 : V = element_13238
    let id : V = prop(group_13238, "id")
    let node : V = prop(group_13238, "node")
    let matrix : V = prop(group_13238, "matrix")
    if truthy(
        then_value(v(!same(node_ids, undef())), () => {
          v(!truthy(call(node_ids, "includes", [id])))
        }),
      ) {
      continue
    }
    let mesh : V = mesh_data(prop(node, "mesh"))
    let start : V = prop(vertices, "length")
    let triangle_start : V = prop(triangles, "length")
    let reflected : V = v(number(invoke(determinant.val, [matrix])) < 0.0)
    if truthy(
        fallback(
          v(
            number(combine(start, prop(prop(mesh, "vertices"), "length"))) >
            40000.0,
          ),
          () => {
            v(
              number(
                combine(triangle_start, prop(prop(mesh, "triangles"), "length")),
              ) >
              40000.0,
            )
          },
        ),
      ) {
      invoke(reject.val, [
        v("Selected scene exceeds 40000 vertices or triangles"),
      ])
      |> ignore
    }
    for p in entries(prop(mesh, "vertices")) {
      let group_13657 : V = call(sequence([v(0), v(1), v(2)]), "map", [
        v(fn(axis : V) -> V {
          return combine(
            combine(
              combine(
                v(number(lookup(matrix, axis)) * number(lookup(p, v(0)))),
                v(
                  number(lookup(matrix, combine(axis, v(4)))) *
                  number(lookup(p, v(1))),
                ),
              ),
              v(
                number(lookup(matrix, combine(axis, v(8)))) *
                number(lookup(p, v(2))),
              ),
            ),
            lookup(matrix, combine(axis, v(12))),
          )
        }),
      ])
      let x : V = opt(group_13657, "0")
      let y : V = opt(group_13657, "1")
      let z : V = opt(group_13657, "2")
      let point : V = call(
        sequence([
          v(number(x) * 1000.0),
          v(-number(z) * 1000.0),
          v(number(y) * 1000.0),
        ]),
        "map",
        [
          v(fn(n : V) -> V {
            return if truthy(call(global_value("Object"), "is", [n, v(-0.0)])) {
              v(0)
            } else {
              n
            }
          }),
        ],
      )
      if truthy(
          call(point, "some", [
            v(fn(n : V) -> V {
              return fallback(
                v(!truthy(call(global_value("Number"), "isFinite", [n]))),
                () => {
                  v(
                    number(call(global_value("Math"), "abs", [n])) >
                    1000000000.0,
                  )
                },
              )
            }),
          ]),
        ) {
        invoke(reject.val, [
          v("node " + string(id) + ": coordinate exceeds ±1e9 mm"),
        ])
        |> ignore
      }
      call(vertices, "push", [point]) |> ignore
    }
    for face in entries(prop(mesh, "triangles")) {
      let indices : V = call(
        if truthy(reflected) {
          sequence([lookup(face, v(0)), lookup(face, v(2)), lookup(face, v(1))])
        } else {
          face
        },
        "map",
        [v(fn(n : V) -> V { return combine(n, start) })],
      )
      let group_14097 : V = call(indices, "map", [
        v(fn(i : V) -> V { return lookup(vertices, i) }),
      ])
      let a : V = opt(group_14097, "0")
      let b : V = opt(group_14097, "1")
      let c : V = opt(group_14097, "2")
      let u : V = call(b, "map", [
        v(fn(n : V, i : V) -> V { return v(number(n) - number(lookup(a, i))) }),
      ])
      let v_value : V = call(c, "map", [
        v(fn(n : V, i : V) -> V { return v(number(n) - number(lookup(a, i))) }),
      ])
      if truthy(
          v(
            same(
              call(global_value("Math"), "hypot", [
                v(
                  number(lookup(u, v(1))) * number(lookup(v_value, v(2))) -
                  number(lookup(u, v(2))) * number(lookup(v_value, v(1))),
                ),
                v(
                  number(lookup(u, v(2))) * number(lookup(v_value, v(0))) -
                  number(lookup(u, v(0))) * number(lookup(v_value, v(2))),
                ),
                v(
                  number(lookup(u, v(0))) * number(lookup(v_value, v(1))) -
                  number(lookup(u, v(1))) * number(lookup(v_value, v(0))),
                ),
              ]),
              v(0),
            ),
          ),
        ) {
        invoke(reject.val, [
          v(
            "node " +
            string(id) +
            ": degenerate or precision-collapsed triangle",
          ),
        ])
        |> ignore
      }
      call(triangles, "push", [indices]) |> ignore
    }
    if truthy(reflected) {
      call(losses, "add", [
        v(
          "Triangle winding reversed for negative-determinant node world transforms, following glTF front-face semantics",
        ),
      ])
      |> ignore
    }
    call(parts, "push", [
      obj([
        ("node_index", id),
        ("node_name", coalesce(prop(node, "name"), () => absent)),
        ("mesh_index", prop(node, "mesh")),
        ("world_matrix", matrix),
        ("winding_reversed", reflected),
        (
          "vertex_range",
          obj([
            ("start", start),
            ("count", prop(prop(mesh, "vertices"), "length")),
          ]),
        ),
        (
          "triangle_range",
          obj([
            ("start", triangle_start),
            ("count", prop(prop(mesh, "triangles"), "length")),
          ]),
        ),
      ]),
    ])
    |> ignore
  }
  return obj([
    ("vertices", vertices),
    ("triangles", triangles),
    ("encoding", v("glb-2.0")),
    (
      "losses",
      call(
        sequence(
          spread([v(call(global_value("Array"), "from", [losses]))]).cast(),
        ),
        "sort",
        [],
      ),
    ),
    ("glb_scene_index", scene_index),
    ("glb_nodes", parts),
    (
      "glb_node_ids",
      call(parts, "map", [v(fn(p : V) -> V { return prop(p, "node_index") })]),
    ),
    ("coordinate_mapping", k_glb_coordinate_mapping.val),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-reference-glb-import"),
        message,
      ]),
    )
  })
  object_value.val = v(fn(value : V, label : V) -> V {
    if truthy(
        fallback(
          fallback(v(!truthy(value)), () => {
            v(!same(v(type_name(value)), v("object")))
          }),
          () => call(global_value("Array"), "isArray", [value]),
        ),
      ) {
      invoke(reject.val, [v(string(label) + " must be an object")]) |> ignore
    }
    return value
  })
  integer.val = v(fn(value : V, min : V, max : V, label : V) -> V {
    if truthy(
        fallback(
          fallback(
            v(!truthy(call(global_value("Number"), "isSafeInteger", [value]))),
            () => v(number(value) < number(min)),
          ),
          () => v(number(value) > number(max)),
        ),
      ) {
      invoke(reject.val, [v(string(label) + " is outside its supported range")])
      |> ignore
    }
    return value
  })
  vector.val = v(fn(value : V, size : V, label : V) -> V {
    if truthy(
        fallback(
          fallback(
            v(!truthy(call(global_value("Array"), "isArray", [value]))),
            () => v(!same(prop(value, "length"), size)),
          ),
          () => {
            call(value, "some", [
              v(fn(n : V) -> V {
                return fallback(v(!same(v(type_name(n)), v("number"))), () => {
                  v(!truthy(call(global_value("Number"), "isFinite", [n])))
                })
              }),
            ])
          },
        ),
      ) {
      invoke(reject.val, [
        v(string(label) + " requires " + string(size) + " finite numbers"),
      ])
      |> ignore
    }
    return value
  })
  identity.val = v(fn() -> V {
    return sequence([
      v(1),
      v(0),
      v(0),
      v(0),
      v(0),
      v(1),
      v(0),
      v(0),
      v(0),
      v(0),
      v(1),
      v(0),
      v(0),
      v(0),
      v(0),
      v(1),
    ])
  })
  multiply.val = v(fn(a : V, b : V) -> V {
    return call(global_value("Array"), "from", [
      obj([("length", v(16))]),
      v(fn(__value : V, i : V) -> V {
        return call(sequence([v(0), v(1), v(2), v(3)]), "reduce", [
          v(fn(sum : V, k : V) -> V {
            return combine(
              sum,
              v(
                number(
                  lookup(a, combine(v(number(i).mod(4.0)), v(number(k) * 4.0))),
                ) *
                number(
                  lookup(
                    b,
                    combine(
                      k,
                      v(
                        number(
                          call(global_value("Math"), "floor", [
                            v(number(i) / 4.0),
                          ]),
                        ) *
                        4.0,
                      ),
                    ),
                  ),
                ),
              ),
            )
          }),
          v(0),
        ])
      }),
    ])
  })
  determinant.val = v(fn(m : V) -> V {
    return combine(
      v(
        number(lookup(m, v(0))) *
        (
          number(lookup(m, v(5))) * number(lookup(m, v(10))) -
          number(lookup(m, v(9))) * number(lookup(m, v(6)))
        ) -
        number(lookup(m, v(4))) *
        (
          number(lookup(m, v(1))) * number(lookup(m, v(10))) -
          number(lookup(m, v(9))) * number(lookup(m, v(2)))
        ),
      ),
      v(
        number(lookup(m, v(8))) *
        (
          number(lookup(m, v(1))) * number(lookup(m, v(6))) -
          number(lookup(m, v(5))) * number(lookup(m, v(2)))
        ),
      ),
    )
  })
  k_glb_coordinate_mapping.val = v(
    "[x,y,z] metres/Y-up -> [x,-z,y]*1000 millimetres/Z-up after node world transforms",
  )
  obj([
    ("GLB_COORDINATE_MAPPING", k_glb_coordinate_mapping.val),
    ("parseReferenceGlb", v(parse_reference_glb)),
  ])
}
