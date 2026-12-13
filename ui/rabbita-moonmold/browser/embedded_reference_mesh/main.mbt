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
  without,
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
  wait,
  promise,
  wrap_async,
  fallthrough,
  absent,
}

///|
let query_node : Ref[V] = Ref(undef())

///|
let status : Ref[V] = Ref(undef())

///|
let canvas : Ref[V] = Ref(undef())

///|
let ctx : Ref[V] = Ref(undef())

///|
let source : Ref[V] = Ref(undef())

///|
let whole_source : Ref[V] = Ref(undef())

///|
let mesh : Ref[V] = Ref(undef())

///|
let obj_parts : Ref[V] = Ref(undef())

///|
let urls : Ref[V] = Ref(undef())

///|
let source_urls : Ref[V] = Ref(undef())

///|
let section_urls : Ref[V] = Ref(undef())

///|
let busy : Ref[V] = Ref(undef())

///|
let part_choice : Ref[V] = Ref(undef())

///|
fn clear_downloads() -> V {
  call(urls.val, "forEach", [prop(global_value("URL"), "revokeObjectURL")])
  |> ignore
  ({
    urls.val = sequence([])
    urls.val
  })
  |> ignore
  call(invoke(query_node.val, [v("downloads")]), "replaceChildren", [])
  |> ignore
  undef()
}

///|
fn show_source_download() -> V {
  call(source_urls.val, "forEach", [
    prop(global_value("URL"), "revokeObjectURL"),
  ])
  |> ignore
  ({
    source_urls.val = sequence([])
    source_urls.val
  })
  |> ignore
  call(invoke(query_node.val, [v("source-downloads")]), "replaceChildren", [])
  |> ignore
  put(
    invoke(query_node.val, [v("source-help")]),
    "hidden",
    v(!same(opt(source.val, "input_format"), v("obj"))),
  )
  |> ignore
  if truthy(v(!same(opt(source.val, "input_format"), v("obj")))) {
    return undef()
  }
  let url : V = call(global_value("URL"), "createObjectURL", [
    make(global_value("Blob"), [
      sequence([
        call(global_value("JSON"), "stringify", [source.val, absent, v(2)]),
      ]),
      obj([("type", v("application/json"))]),
    ]),
  ])
  call(source_urls.val, "push", [url]) |> ignore
  let a : V = call(global_value("document"), "createElement", [v("a")])
  put(a, "href", url) |> ignore
  put(a, "download", v("reference-source.json")) |> ignore
  put(
    a,
    "textContent",
    if truthy(prop(source.val, "part_ids")) {
      v("Download selected source JSON")
    } else {
      v("Download whole source JSON")
    },
  )
  |> ignore
  call(invoke(query_node.val, [v("source-downloads")]), "append", [a]) |> ignore
  undef()
}

///|
fn selected_parts() -> V {
  return call(
    call(
      call(global_value("Array"), "from", [
        prop(invoke(query_node.val, [v("part-list")]), "children"),
      ]),
      "filter",
      [v(fn(option : V) -> V { return prop(option, "selected") })],
    ),
    "map",
    [v(fn(option : V) -> V { return prop(option, "value") })],
  )
}

///|
fn describe_parts() -> V {
  let chosen : V = make(global_value("Set"), [part_choice.val])
  let faces : V = make(global_value("Set"), [])
  for part in entries(obj_parts.val) {
    if truthy(call(chosen, "has", [prop(part, "id")])) {
      for index in entries(prop(part, "source_face_indices")) {
        call(faces, "add", [index]) |> ignore
      }
    }
  }
  let active : V = if truthy(opt(source.val, "part_ids")) {
    v(
      string(prop(prop(source.val, "part_ids"), "length")) +
      " extracted occurrence(s)",
    )
  } else {
    v("whole source")
  }
  put(
    invoke(query_node.val, [v("parts-status")]),
    "textContent",
    v(
      string(prop(part_choice.val, "length")) +
      " occurrence(s) selected · " +
      string(prop(faces, "size")) +
      " unique source face(s). Current geometry: " +
      string(active) +
      ". " +
      string(
        if truthy(prop(faces, "size")) {
          v("Click Extract selected to apply this choice.")
        } else {
          v("Choose at least one occurrence containing faces.")
        },
      ),
    ),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("extract-parts")]),
    "disabled",
    fallback(busy.val, () => v(same(prop(faces, "size"), v(0)))),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("restore-source")]),
    "disabled",
    fallback(busy.val, () => v(!truthy(opt(source.val, "part_ids")))),
  )
  |> ignore
  undef()
}

///|
fn show_parts(result_value : V) -> V {
  ({
    obj_parts.val = if truthy(
        v(same(prop(result_value, "source_format"), v("obj"))),
      ) {
      coalesce(prop(result_value, "obj_parts"), () => sequence([]))
    } else {
      sequence([])
    }
    obj_parts.val
  })
  |> ignore
  ({
    part_choice.val = sequence(
      spread([
        v(
          call(global_value("Array"), "from", [
            coalesce(opt(source.val, "part_ids"), () => sequence([])),
          ]),
        ),
      ]).cast(),
    )
    part_choice.val
  })
  |> ignore
  put(
    invoke(query_node.val, [v("parts-controls")]),
    "hidden",
    v(!truthy(prop(obj_parts.val, "length"))),
  )
  |> ignore
  call(invoke(query_node.val, [v("part-list")]), "replaceChildren", [])
  |> ignore
  for part in entries(obj_parts.val) {
    let option : V = call(global_value("document"), "createElement", [
      v("option"),
    ])
    put(option, "value", prop(part, "id")) |> ignore
    put(
      option,
      "selected",
      call(part_choice.val, "includes", [prop(part, "id")]),
    )
    |> ignore
    put(
      option,
      "textContent",
      v(
        string(prop(part, "kind")) +
        ": " +
        string(coalesce(prop(part, "name"), () => v("(unnamed)"))) +
        " · line " +
        string(prop(part, "source_line")) +
        " · " +
        string(prop(prop(part, "source_face_indices"), "length")) +
        " face(s), " +
        string(prop(part, "triangle_count")) +
        " triangle(s)",
      ),
    )
    |> ignore
    call(invoke(query_node.val, [v("part-list")]), "append", [option]) |> ignore
  }
  describe_parts() |> ignore
  undef()
}

///|
fn clear_section() -> V {
  call(section_urls.val, "forEach", [
    prop(global_value("URL"), "revokeObjectURL"),
  ])
  |> ignore
  ({
    section_urls.val = sequence([])
    section_urls.val
  })
  |> ignore
  call(invoke(query_node.val, [v("section-downloads")]), "replaceChildren", [])
  |> ignore
  put(invoke(query_node.val, [v("section-preview")]), "hidden", v(true))
  |> ignore
  call(invoke(query_node.val, [v("section-preview")]), "removeAttribute", [
    v("src"),
  ])
  |> ignore
  put(
    invoke(query_node.val, [v("section-status")]),
    "textContent",
    v("Mesh changed. Calculate a section of the current placement."),
  )
  |> ignore
  undef()
}

///|
fn render() -> V {
  if truthy(
      then_value(
        v(
          same(
            v(type_name(prop(global_value("globalThis"), "dispatchEvent"))),
            v("function"),
          ),
        ),
        () => v(same(v(type_name(global_value("CustomEvent"))), v("function"))),
      ),
    ) {
    call(global_value("globalThis"), "dispatchEvent", [
      make(global_value("CustomEvent"), [
        v("moonmold:preview"),
        obj([
          (
            "detail",
            obj([
              ("scene", mesh.val),
              (
                "name",
                coalesce(opt(source.val, "name"), () => v("Reference mesh")),
              ),
              ("selected", v("")),
              ("busy", busy.val),
            ]),
          ),
        ]),
      ]),
    ])
    |> ignore
  }
  call(ctx.val, "clearRect", [
    v(0),
    v(0),
    prop(canvas.val, "width"),
    prop(canvas.val, "height"),
  ])
  |> ignore
  if truthy(v(!truthy(mesh.val))) {
    return undef()
  }
  let yaw : V = v(
    number(
      invoke(global_value("Number"), [
        prop(invoke(query_node.val, [v("yaw")]), "value"),
      ]),
    ) *
    number(prop(global_value("Math"), "PI")) /
    180.0,
  )
  let pitch : V = v(
    number(
      invoke(global_value("Number"), [
        prop(invoke(query_node.val, [v("pitch")]), "value"),
      ]),
    ) *
    number(prop(global_value("Math"), "PI")) /
    180.0,
  )
  let center : V = call(prop(prop(mesh.val, "bounds"), "min"), "map", [
    v(fn(n : V, i : V) -> V {
      return v(
        number(combine(n, lookup(prop(prop(mesh.val, "bounds"), "max"), i))) /
        2.0,
      )
    }),
  ])
  let points : V = call(prop(mesh.val, "vertices"), "map", [
    v(fn(p : V) -> V {
      let group_3017 : V = call(p, "map", [
        v(fn(n : V, i : V) -> V {
          return v(number(n) - number(lookup(center, i)))
        }),
      ])
      let x : V = opt(group_3017, "0")
      let y : V = opt(group_3017, "1")
      let z : V = opt(group_3017, "2")
      let u : V = v(
        number(x) * number(call(global_value("Math"), "cos", [yaw])) -
        number(y) * number(call(global_value("Math"), "sin", [yaw])),
      )
      let v_value : V = combine(
        v(number(x) * number(call(global_value("Math"), "sin", [yaw]))),
        v(number(y) * number(call(global_value("Math"), "cos", [yaw]))),
      )
      return sequence([
        u,
        v(
          number(v_value) * number(call(global_value("Math"), "sin", [pitch])) -
          number(z) * number(call(global_value("Math"), "cos", [pitch])),
        ),
      ])
    }),
  ])
  let extent : V = call(
    global_value("Math"),
    "max",
    spread([
      v(
        call(global_value("Array"), "from", [
          call(call(points, "flat", []), "map", [
            prop(global_value("Math"), "abs"),
          ]),
        ]),
      ),
      sequence([v(1.0e-12)]),
    ]).cast(),
  )
  let zoom : V = v(170.0 / number(extent))
  put(ctx.val, "strokeStyle", v("#91e1cf")) |> ignore
  put(ctx.val, "lineWidth", v(1)) |> ignore
  call(ctx.val, "beginPath", []) |> ignore
  for t in entries(prop(mesh.val, "triangles")) {
    for i = v(0); truthy(v(number(i) < 3.0)); i = v(number(i) + 1.0) {
      let a : V = lookup(points, lookup(t, i))
      let b : V = lookup(
        points,
        lookup(t, v(number(combine(i, v(1))).mod(3.0))),
      )
      call(ctx.val, "moveTo", [
        combine(v(500), v(number(lookup(a, v(0))) * number(zoom))),
        combine(v(200), v(number(lookup(a, v(1))) * number(zoom))),
      ])
      |> ignore
      call(ctx.val, "lineTo", [
        combine(v(500), v(number(lookup(b, v(0))) * number(zoom))),
        combine(v(200), v(number(lookup(b, v(1))) * number(zoom))),
      ])
      |> ignore
    }
  }
  call(ctx.val, "stroke", []) |> ignore
  put(ctx.val, "fillStyle", v("#b2c7d2")) |> ignore
  put(ctx.val, "font", v("15px system-ui")) |> ignore
  call(ctx.val, "fillText", [
    v(
      string(prop(mesh.val, "triangle_count")) +
      " triangles · orthographic wireframe",
    ),
    v(15),
    v(25),
  ])
  |> ignore
  undef()
}

///|
fn show(result_value : V) -> V {
  ({
    mesh.val = result_value
    mesh.val
  })
  |> ignore
  render() |> ignore
  clear_downloads() |> ignore
  clear_section() |> ignore
  show_source_download() |> ignore
  put(
    status.val,
    "textContent",
    v(
      string(call(prop(mesh.val, "source_format"), "toUpperCase", [])) +
      string(
        if truthy(prop(mesh.val, "source_encoding")) {
          combine(combine(v(" ("), prop(mesh.val, "source_encoding")), v(")"))
        } else {
          v("")
        },
      ) +
      " · source units " +
      string(prop(mesh.val, "source_units")) +
      "\n" +
      string(prop(mesh.val, "vertex_count")) +
      " vertices · " +
      string(prop(mesh.val, "triangle_count")) +
      " triangles\nDimensions (mm): " +
      string(
        call(
          call(prop(prop(mesh.val, "bounds"), "size"), "map", [
            v(fn(n : V) -> V {
              return invoke(global_value("Number"), [
                call(n, "toPrecision", [v(8)]),
              ])
            }),
          ]),
          "join",
          [v(" × ")],
        ),
      ) +
      "\nBounds: " +
      string(call(prop(prop(mesh.val, "bounds"), "min"), "join", [v(", ")])) +
      " to " +
      string(call(prop(prop(mesh.val, "bounds"), "max"), "join", [v(", ")])) +
      "\nOmitted: " +
      string(
        fallback(call(prop(mesh.val, "losses"), "join", [v(", ")]), () => {
          v("none")
        }),
      ) +
      "\n" +
      string(prop(mesh.val, "qualification")) +
      "\nOriginal SHA-256: " +
      string(prop(mesh.val, "source_sha256")),
    ),
  )
  |> ignore
  for format in entries(sequence([v("json"), v("obj"), v("stl")])) {
    let text : V = if truthy(v(same(format, v("json")))) {
      call(global_value("JSON"), "stringify", [mesh.val, absent, v(2)])
    } else {
      lookup(prop(mesh.val, "exports"), format)
    }
    let url : V = call(global_value("URL"), "createObjectURL", [
      make(global_value("Blob"), [
        sequence([text]),
        obj([("type", v("text/plain"))]),
      ]),
    ])
    call(urls.val, "push", [url]) |> ignore
    let a : V = call(global_value("document"), "createElement", [v("a")])
    put(a, "href", url) |> ignore
    put(a, "download", v("reference-edited." + string(format))) |> ignore
    put(
      a,
      "textContent",
      v("Download " + string(call(format, "toUpperCase", []))),
    )
    |> ignore
    call(invoke(query_node.val, [v("downloads")]), "append", [a]) |> ignore
  }
  undef()
}

///|
fn request(payload : V) -> V {
  promise(() => {
    let response : V = wait(() => {
      invoke(global_value("fetch"), [
        v("/api/reference-mesh/transform"),
        obj([
          ("method", v("POST")),
          ("headers", obj([("Content-Type", v("application/json"))])),
          ("body", call(global_value("JSON"), "stringify", [payload])),
        ]),
      ])
    })
    let result_value : V = wait(() => call(response, "json", []))
    if truthy(v(!truthy(prop(response, "ok")))) {
      return @host.reject(
        make(global_value("Error"), [prop(result_value, "message")]),
      )
    }
    return result_value
  })
}

///|
fn lock(value : V) -> V {
  ({
    busy.val = value
    busy.val
  })
  |> ignore
  put(
    invoke(query_node.val, [v("edits")]),
    "disabled",
    fallback(value, () => v(!truthy(source.val))),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("section-controls")]),
    "disabled",
    fallback(value, () => v(!truthy(source.val))),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("parts-controls")]),
    "disabled",
    fallback(value, () => v(!truthy(prop(obj_parts.val, "length")))),
  )
  |> ignore
  for
    id in entries(
      sequence([v("file"), v("units"), v("source-file"), v("open-source")]),
    ) {
    put(invoke(query_node.val, [id]), "disabled", value) |> ignore
  }
  put(
    call(global_value("document"), "querySelector", [v("#import-form button")]),
    "disabled",
    value,
  )
  |> ignore
  describe_parts() |> ignore
  undef()
}

///|
fn reset_fields() -> V {
  for
    id in entries(
      sequence([v("rx"), v("ry"), v("rz"), v("tx"), v("ty"), v("tz")]),
    ) {
    put(invoke(query_node.val, [id]), "value", v("0")) |> ignore
  }
  put(invoke(query_node.val, [v("scale")]), "value", v("1")) |> ignore
  put(invoke(query_node.val, [v("ground")]), "checked", v(false)) |> ignore
  put(invoke(query_node.val, [v("fit-size")]), "value", v("")) |> ignore
  undef()
}

///|
fn file_payload(file : V) -> V {
  promise(() => {
    let extension_value : V = optional_method(
      optional_method(
        optional_method(prop(file, "name"), "split", [v(".")]),
        "at",
        [v(-1.0)],
      ),
      "toLowerCase",
      [],
    )
    if truthy(
        @host.checked(() => {
          call(sequence([v("stl"), v("ply")]), "includes", [extension_value])
        }),
      ) {
      let bytes : V = make(global_value("Uint8Array"), [
        wait(() => call(file, "arrayBuffer", [])),
      ])
      let mut binary : V = v("")
      for byte in entries(bytes) {
        @host.checked(() => {
          binary = combine(
            binary,
            call(global_value("String"), "fromCharCode", [byte]),
          )
          binary
        })
        |> ignore
      }
      return @host.checked(() => {
        obj([
          ("input_format", extension_value),
          ("data_base64", invoke(global_value("btoa"), [binary])),
        ])
      })
    }
    if truthy(v(!same(extension_value, v("obj")))) {
      return @host.reject(
        invoke(global_value("Error"), [
          v("Choose a file with an .obj, .stl or .ply extension."),
        ]),
      )
    }
    let text : V = if truthy(
        then_value(v(same(extension_value, v("obj"))), () => {
          v(same(v(type_name(prop(file, "arrayBuffer"))), v("function")))
        }),
      ) {
      let bytes = wait(() => call(file, "arrayBuffer", []))
      @host.checked(() => {
        call(
          make(global_value("TextDecoder"), [
            v("utf-8"),
            obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
          ]),
          "decode",
          [bytes],
        )
      })
    } else {
      wait(() => call(file, "text", []))
    }
    return obj([("input_format", extension_value), ("text", text)])
  })
}

///|
fn import_succeeded(result_value : V, next : V) -> V {
  ({
    source.val = coalesce(prop(result_value, "source"), () => next)
    source.val
  })
  |> ignore
  let group_6034 : V = source.val
  let _part_ids : V = prop(group_6034, "part_ids")
  let original : V = without(group_6034, ["part_ids"])
  ({
    whole_source.val = original
    whole_source.val
  })
  |> ignore
  reset_fields() |> ignore
  show_parts(result_value) |> ignore
  show(result_value) |> ignore
  undef()
}

///|
fn change_parts(arg_0 : V) -> V {
  promise(() => {
    let restore : V = default_value(arg_0, () => v(false))
    if truthy(
        fallback(fallback(busy.val, () => v(!truthy(whole_source.val))), () => {
          v(!same(prop(whole_source.val, "input_format"), v("obj")))
        }),
      ) {
      return undef()
    }
    let ids : V = @host.checked(() => {
      sequence(
        spread([v(call(global_value("Array"), "from", [part_choice.val]))]).cast(),
      )
    })
    if truthy(
        then_value(v(!truthy(restore)), () => v(!truthy(prop(ids, "length")))),
      ) {
      @host.checked(() => {
        put(
          status.val,
          "textContent",
          v(
            "Choose at least one OBJ part. Previous successful geometry, downloads and source are unchanged.",
          ),
        )
      })
      |> ignore
      return undef()
    }
    @host.checked(() => lock(v(true))) |> ignore
    let attempted = wrap_async(() => {
      let next : V = if truthy(restore) {
        merge([obj([]), whole_source.val, obj([])])
      } else {
        merge([obj([]), whole_source.val, obj([("part_ids", ids)])])
      }
      let result_value : V = wait(() => request(next))
      @host.checked(() => {
        source.val = coalesce(prop(result_value, "source"), () => next)
        source.val
      })
      |> ignore
      @host.checked(() => reset_fields()) |> ignore
      @host.checked(() => show_parts(result_value)) |> ignore
      @host.checked(() => show(result_value)) |> ignore
      fallthrough
    })
    let recovered = wrap_async(() => {
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          @host.checked(() => {
            put(
              status.val,
              "textContent",
              v(
                string(prop(error_value, "message")) +
                ". Previous successful geometry, downloads and source are unchanged.",
              ),
            )
          })
          |> ignore
        }
      }
      @host.fallthrough
    })
    @host.checked(() => lock(v(false))) |> ignore
    match recovered {
      Ok(value) => if !@host.same(value, @host.fallthrough) { return value }
      Err(reason) => return @host.reject(reason)
    }

    undef()
  })
}

///|
fn apply_value(transform : V) -> V {
  promise(() => {
    if truthy(fallback(v(!truthy(source.val)), () => busy.val)) {
      return undef()
    }
    @host.checked(() => lock(v(true))) |> ignore
    let attempted = wrap_async(() => {
      show(
        wait(() => {
          request(merge([obj([]), source.val, obj([("transform", transform)])]))
        }),
      )
      |> ignore
      fallthrough
    })
    let recovered = wrap_async(() => {
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          @host.checked(() => {
            put(
              status.val,
              "textContent",
              v(
                string(prop(error_value, "message")) +
                ". Downloads still contain the last successful edit.",
              ),
            )
          })
          |> ignore
        }
      }
      @host.fallthrough
    })
    @host.checked(() => lock(v(false))) |> ignore
    match recovered {
      Ok(value) => if !@host.same(value, @host.fallthrough) { return value }
      Err(reason) => return @host.reject(reason)
    }

    undef()
  })
}

///|
let drag : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  query_node.val = v(fn(id : V) -> V {
    return call(global_value("document"), "getElementById", [id])
  })
  status.val = invoke(query_node.val, [v("status")])
  canvas.val = invoke(query_node.val, [v("preview")])
  ctx.val = call(canvas.val, "getContext", [v("2d")])
  source.val = absent
  whole_source.val = absent
  mesh.val = absent
  obj_parts.val = sequence([])
  urls.val = sequence([])
  source_urls.val = sequence([])
  section_urls.val = sequence([])
  busy.val = v(false)
  part_choice.val = sequence([])
  call(invoke(query_node.val, [v("import-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      promise(() => {
        @host.checked(() => call(e, "preventDefault", [])) |> ignore
        if truthy(busy.val) {
          return undef()
        }
        @host.checked(() => lock(v(true))) |> ignore
        let attempted = wrap_async(() => {
          let file : V = @host.checked(() => {
            lookup(prop(invoke(query_node.val, [v("file")]), "files"), v(0))
          })
          let units : V = @host.checked(() => {
            prop(invoke(query_node.val, [v("units")]), "value")
          })
          if truthy(
              fallback(v(!truthy(file)), () => {
                v(number(prop(file, "size")) > 400000.0)
              }),
            ) {
            return @host.reject(
              invoke(global_value("Error"), [
                v("Choose an OBJ, STL or PLY file no larger than 400000 bytes."),
              ]),
            )
          }
          let next : V = merge([
            obj([]),
            wait(() => file_payload(file)),
            obj([("units", units), ("name", v("reference"))]),
          ])
          let result_value : V = wait(() => request(next))
          @host.checked(() => import_succeeded(result_value, next)) |> ignore
          fallthrough
        })
        let recovered = wrap_async(() => {
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => {
              let error_value = thrown
              @host.checked(() => {
                put(
                  status.val,
                  "textContent",
                  v(
                    string(prop(error_value, "message")) +
                    ". Previous successful geometry, if any, is unchanged.",
                  ),
                )
              })
              |> ignore
            }
          }
          @host.fallthrough
        })
        @host.checked(() => lock(v(false))) |> ignore
        match recovered {
          Ok(value) => if !@host.same(value, @host.fallthrough) { return value }
          Err(reason) => return @host.reject(reason)
        }

        undef()
      })
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("source-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      promise(() => {
        @host.checked(() => call(e, "preventDefault", [])) |> ignore
        if truthy(busy.val) {
          return undef()
        }
        @host.checked(() => lock(v(true))) |> ignore
        let attempted = wrap_async(() => {
          let file : V = @host.checked(() => {
            lookup(
              prop(invoke(query_node.val, [v("source-file")]), "files"),
              v(0),
            )
          })
          if truthy(
              fallback(v(!truthy(file)), () => {
                v(number(prop(file, "size")) > 2500000.0)
              }),
            ) {
            return @host.reject(
              invoke(global_value("Error"), [
                v(
                  "Choose a saved source JSON file no larger than 2500000 bytes.",
                ),
              ]),
            )
          }
          let serialized : V = if truthy(
              v(same(v(type_name(prop(file, "arrayBuffer"))), v("function"))),
            ) {
            let bytes = wait(() => call(file, "arrayBuffer", []))
            @host.checked(() => {
              call(
                make(global_value("TextDecoder"), [
                  v("utf-8"),
                  obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
                ]),
                "decode",
                [bytes],
              )
            })
          } else {
            wait(() => call(file, "text", []))
          }
          let next : V = @host.checked(() => {
            call(global_value("JSON"), "parse", [serialized])
          })
          if truthy(
              @host.checked(() => {
                fallback(
                  fallback(
                    fallback(
                      fallback(v(!truthy(next)), () => {
                        call(global_value("Array"), "isArray", [next])
                      }),
                      () => v(!same(prop(next, "input_format"), v("obj"))),
                    ),
                    () => {
                      v(!same(v(type_name(prop(next, "text"))), v("string")))
                    },
                  ),
                  () => {
                    call(call(global_value("Object"), "keys", [next]), "some", [
                      v(fn(key : V) -> V {
                        return v(
                          !truthy(
                            call(
                              sequence([
                                v("input_format"),
                                v("text"),
                                v("units"),
                                v("name"),
                                v("part_ids"),
                              ]),
                              "includes",
                              [key],
                            ),
                          ),
                        )
                      }),
                    ])
                  },
                )
              }),
            ) {
            return @host.reject(
              invoke(global_value("Error"), [
                v(
                  "Open a reusable OBJ source JSON, rather than an edited mesh JSON.",
                ),
              ]),
            )
          }
          let result_value : V = wait(() => request(next))
          @host.checked(() => import_succeeded(result_value, next)) |> ignore
          fallthrough
        })
        let recovered = wrap_async(() => {
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => {
              let error_value = thrown
              @host.checked(() => {
                put(
                  status.val,
                  "textContent",
                  v(
                    string(prop(error_value, "message")) +
                    ". Previous successful geometry, downloads and source are unchanged.",
                  ),
                )
              })
              |> ignore
            }
          }
          @host.fallthrough
        })
        @host.checked(() => lock(v(false))) |> ignore
        match recovered {
          Ok(value) => if !@host.same(value, @host.fallthrough) { return value }
          Err(reason) => return @host.reject(reason)
        }

        undef()
      })
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("part-list")]), "addEventListener", [
    v("change"),
    v(fn() -> V {
      if truthy(busy.val) {
        for
          option in entries(
            prop(invoke(query_node.val, [v("part-list")]), "children"),
          ) {
          put(
            option,
            "selected",
            call(part_choice.val, "includes", [prop(option, "value")]),
          )
          |> ignore
        }
        return undef()
      }
      ({
        part_choice.val = selected_parts()
        part_choice.val
      })
      |> ignore
      describe_parts() |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("extract-parts")]), "addEventListener", [
    v("click"),
    v(fn() -> V { return change_parts(undef()) }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("restore-source")]), "addEventListener", [
    v("click"),
    v(fn() -> V { return change_parts(v(true)) }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("edit-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      return apply_value(
        obj([
          (
            "scale",
            invoke(global_value("Number"), [
              prop(invoke(query_node.val, [v("scale")]), "value"),
            ]),
          ),
          (
            "rotation_deg",
            call(sequence([v("rx"), v("ry"), v("rz")]), "map", [
              v(fn(id : V) -> V {
                return invoke(global_value("Number"), [
                  prop(invoke(query_node.val, [id]), "value"),
                ])
              }),
            ]),
          ),
          (
            "translation_mm",
            call(sequence([v("tx"), v("ty"), v("tz")]), "map", [
              v(fn(id : V) -> V {
                return invoke(global_value("Number"), [
                  prop(invoke(query_node.val, [id]), "value"),
                ])
              }),
            ]),
          ),
          (
            "center_and_ground",
            prop(invoke(query_node.val, [v("ground")]), "checked"),
          ),
        ]),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("reset")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(fallback(busy.val, () => v(!truthy(source.val)))) {
        return undef()
      }
      reset_fields() |> ignore
      return apply_value(obj([]))
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("fit")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(fallback(busy.val, () => v(!truthy(mesh.val)))) {
        return undef()
      }
      let size : V = invoke(global_value("Number"), [
        prop(invoke(query_node.val, [v("fit-size")]), "value"),
      ])
      if truthy(v(!truthy(v(number(size) > 0.0)))) {
        return undef()
      }
      let current_value : V = call(
        global_value("Math"),
        "max",
        spread([
          v(
            call(global_value("Array"), "from", [
              prop(prop(mesh.val, "bounds"), "size"),
            ]),
          ),
        ]).cast(),
      )
      let applied : V = coalesce(opt(prop(mesh.val, "transform"), "scale"), () => {
        v(1)
      })
      put(
        invoke(query_node.val, [v("scale")]),
        "value",
        v(number(size) / number(current_value) * number(applied)),
      )
      |> ignore
      put(
        status.val,
        "textContent",
        v(
          "Scale set using the last applied orientation. Click Apply edits to resize; keep rotation unchanged for an exact fit.",
        ),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("section-middle")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(fallback(v(!truthy(mesh.val)), () => busy.val)) {
        return undef()
      }
      let axis : V = call(sequence([v("x"), v("y"), v("z")]), "indexOf", [
        prop(invoke(query_node.val, [v("section-axis")]), "value"),
      ])
      put(
        invoke(query_node.val, [v("section-position")]),
        "value",
        v(
          number(
            combine(
              lookup(prop(prop(mesh.val, "bounds"), "min"), axis),
              lookup(prop(prop(mesh.val, "bounds"), "max"), axis),
            ),
          ) /
          2.0,
        ),
      )
      |> ignore
      put(
        invoke(query_node.val, [v("section-status")]),
        "textContent",
        v(
          "Midpoint selected. Click Calculate section to update the preview and downloads.",
        ),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  for id in entries(sequence([v("section-axis"), v("section-position")])) {
    call(invoke(query_node.val, [id]), "addEventListener", [
      v("input"),
      v(fn() -> V {
        put(
          invoke(query_node.val, [v("section-status")]),
          "textContent",
          v(
            "Plane selection changed. Preview and downloads still show the last calculated section. Click Calculate section to update.",
          ),
        )
        |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  call(invoke(query_node.val, [v("section-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      promise(() => {
        @host.checked(() => call(e, "preventDefault", [])) |> ignore
        if truthy(fallback(v(!truthy(source.val)), () => busy.val)) {
          return undef()
        }
        @host.checked(() => lock(v(true))) |> ignore
        let attempted = wrap_async(() => {
          if truthy(
              @host.checked(() => {
                v(
                  same(
                    call(
                      prop(
                        invoke(query_node.val, [v("section-position")]),
                        "value",
                      ),
                      "trim",
                      [],
                    ),
                    v(""),
                  ),
                )
              }),
            ) {
            return @host.reject(
              invoke(global_value("Error"), [v("Enter a position in mm")]),
            )
          }
          let response : V = wait(() => {
            invoke(global_value("fetch"), [
              v("/api/reference-mesh/section"),
              obj([
                ("method", v("POST")),
                ("headers", obj([("Content-Type", v("application/json"))])),
                (
                  "body",
                  call(global_value("JSON"), "stringify", [
                    merge([
                      obj([]),
                      source.val,
                      obj([
                        ("transform", prop(mesh.val, "transform")),
                        (
                          "section",
                          obj([
                            (
                              "axis",
                              prop(
                                invoke(query_node.val, [v("section-axis")]),
                                "value",
                              ),
                            ),
                            (
                              "position_mm",
                              invoke(global_value("Number"), [
                                prop(
                                  invoke(query_node.val, [v("section-position")]),
                                  "value",
                                ),
                              ]),
                            ),
                          ]),
                        ),
                      ]),
                    ]),
                  ]),
                ),
              ]),
            ])
          })
          let result_value : V = wait(() => call(response, "json", []))
          if truthy(v(!truthy(prop(response, "ok")))) {
            return @host.reject(
              invoke(global_value("Error"), [prop(result_value, "message")]),
            )
          }
          @host.checked(() => clear_section()) |> ignore
          for
            format in entries(
              sequence([v("json"), v("svg"), v("csv"), v("dxf")]),
            ) {
            let text : V = @host.checked(() => {
              if truthy(v(same(format, v("json")))) {
                call(global_value("JSON"), "stringify", [
                  result_value,
                  absent,
                  v(2),
                ])
              } else {
                lookup(prop(result_value, "exports"), format)
              }
            })
            let url : V = @host.checked(() => {
              call(global_value("URL"), "createObjectURL", [
                make(global_value("Blob"), [
                  sequence([text]),
                  obj([
                    (
                      "type",
                      lookup(
                        obj([
                          ("json", v("application/json")),
                          ("svg", v("image/svg+xml")),
                          ("csv", v("text/csv")),
                          ("dxf", v("application/dxf")),
                        ]),
                        format,
                      ),
                    ),
                  ]),
                ]),
              ])
            })
            @host.checked(() => call(section_urls.val, "push", [url])) |> ignore
            let a : V = @host.checked(() => {
              call(global_value("document"), "createElement", [v("a")])
            })
            @host.checked(() => put(a, "href", url)) |> ignore
            @host.checked(() => {
              put(
                a,
                "download",
                v(
                  "reference-section-" +
                  string(prop(prop(result_value, "plane"), "axis")) +
                  "-" +
                  string(prop(prop(result_value, "plane"), "position_mm")) +
                  "mm." +
                  string(format),
                ),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                a,
                "textContent",
                v("Download section " + string(call(format, "toUpperCase", []))),
              )
            })
            |> ignore
            @host.checked(() => {
              call(invoke(query_node.val, [v("section-downloads")]), "append", [
                a,
              ])
            })
            |> ignore
            if truthy(v(same(format, v("svg")))) {
              @host.checked(() => {
                put(invoke(query_node.val, [v("section-preview")]), "src", url)
              })
              |> ignore
              @host.checked(() => {
                put(
                  invoke(query_node.val, [v("section-preview")]),
                  "hidden",
                  v(false),
                )
              })
              |> ignore
            }
          }
          let bounds : V = prop(result_value, "bounds_uv_mm")
          @host.checked(() => {
            put(
              invoke(query_node.val, [v("section-status")]),
              "textContent",
              v(
                "Calculated " +
                string(
                  call(
                    prop(prop(result_value, "plane"), "axis"),
                    "toUpperCase",
                    [],
                  ),
                ) +
                " = " +
                string(prop(prop(result_value, "plane"), "position_mm")) +
                " mm · " +
                string(prop(result_value, "status")) +
                "\n" +
                string(prop(result_value, "segment_count")) +
                " segments · " +
                string(prop(result_value, "point_contact_count")) +
                " point contacts · " +
                string(
                  prop(prop(result_value, "diagnostics"), "coplanar_triangles"),
                ) +
                " coplanar triangles omitted\n" +
                string(
                  if truthy(bounds) {
                    combine(
                      combine(
                        combine(
                          v("Projected "),
                          call(
                            prop(prop(result_value, "plane"), "projected_axes"),
                            "join",
                            [v("/")],
                          ),
                        ),
                        v(" spans (mm): "),
                      ),
                      call(
                        call(prop(bounds, "size"), "map", [
                          v(fn(n : V) -> V {
                            return invoke(global_value("Number"), [
                              call(n, "toPrecision", [v(8)]),
                            ])
                          }),
                        ]),
                        "join",
                        [v(" × ")],
                      ),
                    )
                  } else {
                    v("No section bounds")
                  },
                ) +
                "\nSegment-length sum: " +
                string(
                  invoke(global_value("Number"), [
                    call(
                      prop(result_value, "segment_length_sum_mm"),
                      "toPrecision",
                      [v(8)],
                    ),
                  ]),
                ) +
                " mm\nTolerance: " +
                string(prop(result_value, "tolerance_mm")) +
                " mm\n" +
                string(prop(result_value, "qualification")) +
                "\nSection SHA-256: " +
                string(prop(result_value, "section_sha256")) +
                "\nSource SHA-256: " +
                string(prop(result_value, "source_sha256")) +
                "\nTransformed mesh SHA-256: " +
                string(prop(result_value, "transformed_mesh_sha256")),
              ),
            )
          })
          |> ignore
          fallthrough
        })
        let recovered = wrap_async(() => {
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => {
              let error_value = thrown
              @host.checked(() => {
                put(
                  invoke(query_node.val, [v("section-status")]),
                  "textContent",
                  v(
                    string(prop(error_value, "message")) +
                    ". Previous calculated section, if any, is unchanged.",
                  ),
                )
              })
              |> ignore
            }
          }
          @host.fallthrough
        })
        @host.checked(() => lock(v(false))) |> ignore
        match recovered {
          Ok(value) => if !@host.same(value, @host.fallthrough) { return value }
          Err(reason) => return @host.reject(reason)
        }

        undef()
      })
    }),
  ])
  |> ignore
  for id in entries(sequence([v("yaw"), v("pitch")])) {
    call(invoke(query_node.val, [id]), "addEventListener", [
      v("input"),
      v(render),
    ])
    |> ignore
  }
  for
    element_12231 in entries(
      sequence([
        sequence([v("front"), v(0), v(0)]),
        sequence([v("top"), v(0), v(90)]),
        sequence([v("iso"), v(35), v(25)]),
      ]),
    ) {
    let group_12231 : V = element_12231
    let id : V = opt(group_12231, "0")
    let yaw : V = opt(group_12231, "1")
    let pitch : V = opt(group_12231, "2")
    call(invoke(query_node.val, [id]), "addEventListener", [
      v("click"),
      v(fn() -> V {
        put(invoke(query_node.val, [v("yaw")]), "value", yaw) |> ignore
        put(invoke(query_node.val, [v("pitch")]), "value", pitch) |> ignore
        render() |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  drag.val = absent
  call(canvas.val, "addEventListener", [
    v("pointerdown"),
    v(fn(e : V) -> V {
      ({
        drag.val = sequence([
          prop(e, "clientX"),
          prop(e, "clientY"),
          invoke(global_value("Number"), [
            prop(invoke(query_node.val, [v("yaw")]), "value"),
          ]),
          invoke(global_value("Number"), [
            prop(invoke(query_node.val, [v("pitch")]), "value"),
          ]),
        ])
        drag.val
      })
      |> ignore
      call(canvas.val, "setPointerCapture", [prop(e, "pointerId")]) |> ignore
      undef()
    }),
  ])
  |> ignore
  call(canvas.val, "addEventListener", [
    v("pointermove"),
    v(fn(e : V) -> V {
      if truthy(v(!truthy(drag.val))) {
        return undef()
      }
      put(
        invoke(query_node.val, [v("yaw")]),
        "value",
        call(global_value("Math"), "max", [
          v(-180.0),
          call(global_value("Math"), "min", [
            v(180),
            combine(
              lookup(drag.val, v(2)),
              v(
                (number(prop(e, "clientX")) - number(lookup(drag.val, v(0)))) *
                0.5,
              ),
            ),
          ]),
        ]),
      )
      |> ignore
      put(
        invoke(query_node.val, [v("pitch")]),
        "value",
        call(global_value("Math"), "max", [
          v(-90.0),
          call(global_value("Math"), "min", [
            v(90),
            combine(
              lookup(drag.val, v(3)),
              v(
                (number(prop(e, "clientY")) - number(lookup(drag.val, v(1)))) *
                0.5,
              ),
            ),
          ]),
        ]),
      )
      |> ignore
      render() |> ignore
      undef()
    }),
  ])
  |> ignore
  for
    name in entries(
      sequence([v("pointerup"), v("pointercancel"), v("lostpointercapture")]),
    ) {
    call(canvas.val, "addEventListener", [
      name,
      v(fn() -> V {
        ({
          drag.val = absent
          drag.val
        })
        |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  optional_method(global_value("globalThis"), "addEventListener", [
    v("moonmold:request-preview"),
    v(render),
  ])
  |> ignore
  obj([])
}
