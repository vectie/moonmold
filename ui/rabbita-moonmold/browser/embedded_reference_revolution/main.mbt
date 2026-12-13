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
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  default_value,
  optional_method,
  type_name,
  wait,
  promise,
  throw_value,
  wrap_async,
  fallthrough,
  absent,
}

///|
let el : Ref[V] = Ref(undef())

///|
let fields : Ref[V] = Ref(undef())

///|
let result_value : Ref[V] = Ref(undef())

///|
let busy : Ref[V] = Ref(undef())

///|
let revision : Ref[V] = Ref(undef())

///|
let urls : Ref[V] = Ref(undef())

///|
fn controls() -> V {
  put(invoke(el.val, [v("controls")]), "disabled", busy.val) |> ignore
  put(invoke(el.val, [v("open-controls")]), "disabled", busy.val) |> ignore
  put(
    invoke(el.val, [v("restore")]),
    "disabled",
    fallback(busy.val, () => v(!truthy(result_value.val))),
  )
  |> ignore
  undef()
}

///|
let collar_fields : Ref[V] = Ref(undef())

///|
fn collar_profile(outside : V, seat : V, bore : V, length : V, lip : V) -> V {
  return sequence([
    sequence([v(number(bore) / 2.0), v(0)]),
    sequence([v(number(outside) / 2.0), v(0)]),
    sequence([v(number(outside) / 2.0), length]),
    sequence([v(number(seat) / 2.0), length]),
    sequence([v(number(seat) / 2.0), lip]),
    sequence([v(number(bore) / 2.0), lip]),
  ])
}

///|
fn fill(r : V) -> V {
  put(invoke(el.val, [v("name")]), "value", prop(r, "name")) |> ignore
  put(invoke(el.val, [v("units")]), "value", prop(r, "units")) |> ignore
  put(
    invoke(el.val, [v("points")]),
    "value",
    call(global_value("JSON"), "stringify", [prop(r, "vertices"), absent, v(2)]),
  )
  |> ignore
  put(
    invoke(el.val, [v("segments")]),
    "value",
    invoke(global_value("String"), [prop(r, "segments")]),
  )
  |> ignore
  if truthy(v(same(prop(prop(r, "vertices"), "length"), v(6)))) {
    let group_801 : V = prop(r, "vertices")
    let base : V = opt(group_801, "0")
    let outer : V = opt(group_801, "1")
    let top : V = opt(group_801, "2")
    let seat : V = opt(group_801, "3")
    let lip : V = opt(group_801, "4")
    let dimensions : V = sequence([
      v(number(lookup(outer, v(0))) * 2.0),
      v(number(lookup(seat, v(0))) * 2.0),
      v(number(lookup(base, v(0))) * 2.0),
      lookup(top, v(1)),
      lookup(lip, v(1)),
    ])
    if truthy(
        v(
          same(
            call(global_value("JSON"), "stringify", [
              invoke(
                v(collar_profile),
                spread([v(call(global_value("Array"), "from", [dimensions]))]).cast(),
              ),
            ]),
            call(global_value("JSON"), "stringify", [prop(r, "vertices")]),
          ),
        ),
      ) {
      call(collar_fields.val, "forEach", [
        v(fn(id : V, i : V) -> V {
          put(
            invoke(el.val, [id]),
            "value",
            invoke(global_value("String"), [lookup(dimensions, i)]),
          )
          |> ignore
          undef()
        }),
      ])
      |> ignore
    }
  }
  undef()
}

///|
fn draft() -> V {
  if truthy(
      v(
        !truthy(
          call(prop(invoke(el.val, [v("segments")]), "value"), "trim", []),
        ),
      ),
    ) {
    return throw_value(
      invoke(global_value("Error"), [v("Enter explicit angular segments")]),
    )
  }
  return obj([
    ("contract_id", v("moonmold.reference-revolution.v1")),
    ("name", prop(invoke(el.val, [v("name")]), "value")),
    ("units", prop(invoke(el.val, [v("units")]), "value")),
    ("coordinate_frame", v("radius-z")),
    (
      "vertices",
      call(global_value("JSON"), "parse", [
        prop(invoke(el.val, [v("points")]), "value"),
      ]),
    ),
    (
      "segments",
      invoke(global_value("Number"), [
        prop(invoke(el.val, [v("segments")]), "value"),
      ]),
    ),
  ])
}

///|
fn draw(mesh : V) -> V {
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
              ("scene", mesh),
              ("name", prop(invoke(el.val, [v("name")]), "value")),
              ("selected", v("")),
              ("busy", busy.val),
            ]),
          ),
        ]),
      ]),
    ])
    |> ignore
  }
  let c : V = invoke(el.val, [v("preview")])
  let ctx : V = call(c, "getContext", [v("2d")])
  let p : V = call(prop(mesh, "vertices"), "map", [
    v(fn(arg_0 : V) -> V {
      let group_1737 : V = arg_0
      let x : V = opt(group_1737, "0")
      let y : V = opt(group_1737, "1")
      let z : V = opt(group_1737, "2")
      return sequence([
        v(
          (number(x) - number(y)) *
          number(prop(global_value("Math"), "SQRT1_2")),
        ),
        v(number(combine(x, y)) * 0.4 - number(z)),
      ])
    }),
  ])
  let lo : V = call(sequence([v(0), v(1)]), "map", [
    v(fn(a : V) -> V {
      return call(
        global_value("Math"),
        "min",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(p, "map", [v(fn(q : V) -> V { return lookup(q, a) })]),
            ]),
          ),
        ]).cast(),
      )
    }),
  ])
  let hi : V = call(sequence([v(0), v(1)]), "map", [
    v(fn(a : V) -> V {
      return call(
        global_value("Math"),
        "max",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(p, "map", [v(fn(q : V) -> V { return lookup(q, a) })]),
            ]),
          ),
        ]).cast(),
      )
    }),
  ])
  let scale : V = call(global_value("Math"), "min", [
    v(
      (number(prop(c, "width")) - 40.0) /
      (number(lookup(hi, v(0))) - number(lookup(lo, v(0)))),
    ),
    v(
      (number(prop(c, "height")) - 40.0) /
      (number(lookup(hi, v(1))) - number(lookup(lo, v(1)))),
    ),
  ])
  let pos : V = v(fn(q : V) -> V {
    return sequence([
      combine(
        v(number(prop(c, "width")) / 2.0),
        v(
          (
            number(lookup(q, v(0))) -
            number(combine(lookup(lo, v(0)), lookup(hi, v(0)))) / 2.0
          ) *
          number(scale),
        ),
      ),
      combine(
        v(number(prop(c, "height")) / 2.0),
        v(
          (
            number(lookup(q, v(1))) -
            number(combine(lookup(lo, v(1)), lookup(hi, v(1)))) / 2.0
          ) *
          number(scale),
        ),
      ),
    ])
  })
  call(ctx, "clearRect", [v(0), v(0), prop(c, "width"), prop(c, "height")])
  |> ignore
  put(ctx, "strokeStyle", v("#91e1cf")) |> ignore
  for t in entries(prop(mesh, "triangles")) {
    call(ctx, "beginPath", []) |> ignore
    call(
      ctx,
      "moveTo",
      spread([
        v(
          call(global_value("Array"), "from", [
            invoke(pos, [lookup(p, lookup(t, v(0)))]),
          ]),
        ),
      ]).cast(),
    )
    |> ignore
    for
      i in entries(
        sequence([lookup(t, v(1)), lookup(t, v(2)), lookup(t, v(0))]),
      ) {
      call(
        ctx,
        "lineTo",
        spread([
          v(call(global_value("Array"), "from", [invoke(pos, [lookup(p, i)])])),
        ]).cast(),
      )
      |> ignore
    }
    call(ctx, "stroke", []) |> ignore
  }
  undef()
}

///|
fn build(read : V, arg_1 : V) -> V {
  promise(() => {
    let opened : V = default_value(arg_1, () => v(false))
    if truthy(busy.val) {
      return undef()
    }
    @host.checked(() => {
      busy.val = v(true)
      busy.val
    })
    |> ignore
    let ticket : V = {
      revision.val = combine(revision.val, v(1))
      revision.val
    }
    @host.checked(() => controls()) |> ignore
    let attempted = wrap_async(() => {
      let recipe : V = wait(() => invoke(read, []))
      if truthy(v(!same(ticket, revision.val))) {
        return undef()
      }
      let response : V = wait(() => {
        invoke(global_value("fetch"), [
          v("/api/reference-profile/revolve"),
          obj([
            ("method", v("POST")),
            ("headers", obj([("content-type", v("application/json"))])),
            ("body", call(global_value("JSON"), "stringify", [recipe])),
          ]),
        ])
      })
      let next : V = wait(() => call(response, "json", []))
      if truthy(v(!same(ticket, revision.val))) {
        return undef()
      }
      if truthy(v(!truthy(prop(response, "ok")))) {
        return @host.reject(
          invoke(global_value("Error"), [
            fallback(prop(next, "message"), () => v("Revolution failed")),
          ]),
        )
      }
      if truthy(
          @host.checked(() => {
            fallback(
              fallback(
                v(
                  !same(
                    opt(prop(next, "revolution"), "contract_id"),
                    v("moonmold.reference-revolution-report.v1"),
                  ),
                ),
                () => {
                  v(
                    !same(
                      prop(prop(next, "revolution"), "geometry_sha256"),
                      prop(next, "geometry_sha256"),
                    ),
                  )
                },
              ),
              () => {
                call(
                  sequence([
                    v("contract_id"),
                    v("name"),
                    v("units"),
                    v("coordinate_frame"),
                    v("vertices"),
                    v("segments"),
                  ]),
                  "some",
                  [
                    v(fn(k : V) -> V {
                      return v(
                        !same(
                          call(global_value("JSON"), "stringify", [
                            lookup(prop(prop(next, "revolution"), "recipe"), k),
                          ]),
                          call(global_value("JSON"), "stringify", [
                            lookup(recipe, k),
                          ]),
                        ),
                      )
                    }),
                  ],
                )
              },
            )
          }),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [
            v("Returned build does not match the submitted recipe"),
          ]),
        )
      }
      @host.checked(() => draw(next)) |> ignore
      @host.checked(() => {
        result_value.val = next
        result_value.val
      })
      |> ignore
      if truthy(opened) {
        @host.checked(() => fill(prop(prop(next, "revolution"), "recipe")))
        |> ignore
      }
      for url in entries(urls.val) {
        @host.checked(() => call(global_value("URL"), "revokeObjectURL", [url]))
        |> ignore
      }
      @host.checked(() => {
        urls.val = sequence([])
        urls.val
      })
      |> ignore
      @host.checked(() => {
        call(invoke(el.val, [v("downloads")]), "replaceChildren", [])
      })
      |> ignore
      for
        element_3350 in entries(
          sequence([
            sequence([
              v("revolution.json"),
              prop(prop(next, "exports"), "recipe"),
              v("Save editable recipe"),
            ]),
            sequence([
              v("layout.json"),
              prop(prop(next, "exports"), "layout"),
              v("Save derived layout"),
            ]),
            sequence([
              v("obj"),
              prop(prop(next, "exports"), "obj"),
              v("Download OBJ"),
            ]),
            sequence([
              v("stl"),
              prop(prop(next, "exports"), "stl"),
              v("Download STL"),
            ]),
            sequence([
              v("report.json"),
              call(global_value("JSON"), "stringify", [
                prop(next, "revolution"),
                absent,
                v(2),
              ]),
              v("Save lineage and losses"),
            ]),
          ]),
        ) {
        let group_3350 : V = element_3350
        let suffix : V = opt(group_3350, "0")
        let text : V = opt(group_3350, "1")
        let label : V = opt(group_3350, "2")
        let a : V = @host.checked(() => {
          call(global_value("document"), "createElement", [v("a")])
        })
        @host.checked(() => {
          put(
            a,
            "href",
            call(global_value("URL"), "createObjectURL", [
              make(global_value("Blob"), [
                sequence([text]),
                obj([("type", v("text/plain"))]),
              ]),
            ]),
          )
        })
        |> ignore
        @host.checked(() => call(urls.val, "push", [prop(a, "href")])) |> ignore
        @host.checked(() => {
          put(
            a,
            "download",
            combine(combine(prop(next, "name"), v(".")), suffix),
          )
        })
        |> ignore
        @host.checked(() => put(a, "textContent", label)) |> ignore
        @host.checked(() => {
          call(invoke(el.val, [v("downloads")]), "append", [a])
        })
        |> ignore
      }
      @host.checked(() => {
        put(
          invoke(el.val, [v("summary")]),
          "textContent",
          v(
            string(prop(prop(next, "vertices"), "length")) +
            " vertices · " +
            string(prop(prop(next, "triangles"), "length")) +
            " triangles · bounds " +
            string(
              call(prop(prop(next, "bounds"), "size"), "join", [v(" × ")]),
            ) +
            " mm\n" +
            string(prop(prop(next, "revolution"), "segments")) +
            " angular facets · maximum radial chord deviation " +
            string(
              prop(
                prop(next, "revolution"),
                "maximum_radial_chord_deviation_mm",
              ),
            ) +
            " mm (approximation, not certified tolerance)\n" +
            string(prop(next, "qualification")),
          ),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el.val, [v("status")]),
          "textContent",
          v(
            "Built digital reference. Save the editable recipe and derived files.",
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
          if truthy(v(same(ticket, revision.val))) {
            @host.checked(() => {
              put(
                invoke(el.val, [v("status")]),
                "textContent",
                combine(
                  prop(error_value, "message"),
                  v(". Last successful build and downloads are unchanged."),
                ),
              )
            })
            |> ignore
          }
        }
      }
      @host.fallthrough
    })
    @host.checked(() => {
      busy.val = v(false)
      busy.val
    })
    |> ignore
    @host.checked(() => controls()) |> ignore
    match recovered {
      Ok(value) => if !@host.same(value, @host.fallthrough) { return value }
      Err(reason) => return @host.reject(reason)
    }

    undef()
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  @host.set_thrower(prop(bindings, "throwValue"))
  el.val = v(fn(id : V) -> V {
    return call(global_value("document"), "getElementById", [id])
  })
  fields.val = sequence([v("name"), v("units"), v("points"), v("segments")])
  result_value.val = absent
  busy.val = v(false)
  revision.val = v(0)
  urls.val = sequence([])
  collar_fields.val = sequence([
    v("collar-outside"),
    v("collar-seat"),
    v("collar-bore"),
    v("collar-length"),
    v("collar-lip"),
  ])
  call(invoke(el.val, [v("build-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      return build(v(draft), undef())
    }),
  ])
  |> ignore
  call(invoke(el.val, [v("collar-build")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(busy.val) {
        return undef()
      }
      let dimensions : V = call(collar_fields.val, "map", [
        v(fn(id : V) -> V {
          return invoke(global_value("Number"), [
            prop(invoke(el.val, [id]), "value"),
          ])
        }),
      ])
      let group_4729 : V = dimensions
      let outside : V = opt(group_4729, "0")
      let seat : V = opt(group_4729, "1")
      let bore : V = opt(group_4729, "2")
      let length : V = opt(group_4729, "3")
      let lip : V = opt(group_4729, "4")
      if truthy(
          fallback(
            v(
              !truthy(
                call(dimensions, "every", [
                  prop(global_value("Number"), "isFinite"),
                ]),
              ),
            ),
            () => {
              v(
                !truthy(
                  then_value(
                    then_value(
                      then_value(
                        then_value(v(number(outside) > number(seat)), () => {
                          v(number(seat) > number(bore))
                        }),
                        () => v(number(bore) > 0.0),
                      ),
                      () => v(number(length) > number(lip)),
                    ),
                    () => v(number(lip) > 0.0),
                  ),
                ),
              )
            },
          ),
        ) {
        put(
          invoke(el.val, [v("collar-status")]),
          "textContent",
          v("Use outside diameter > seat > bore > 0, and length > lip > 0."),
        )
        |> ignore
        return undef()
      }
      if truthy(
          fallback(
            v(!truthy(call(invoke(el.val, [v("name")]), "reportValidity", []))),
            () => {
              v(
                !truthy(
                  call(invoke(el.val, [v("segments")]), "reportValidity", []),
                ),
              )
            },
          ),
        ) {
        return undef()
      }
      put(invoke(el.val, [v("collar-status")]), "textContent", v("")) |> ignore
      put(
        invoke(el.val, [v("points")]),
        "value",
        call(global_value("JSON"), "stringify", [
          invoke(
            v(collar_profile),
            spread([v(call(global_value("Array"), "from", [dimensions]))]).cast(),
          ),
          absent,
          v(2),
        ]),
      )
      |> ignore
      return build(v(draft), undef())
    }),
  ])
  |> ignore
  for id in entries(collar_fields.val) {
    call(invoke(el.val, [id]), "addEventListener", [
      v("input"),
      v(fn() -> V {
        put(invoke(el.val, [v("collar-status")]), "textContent", v(""))
        |> ignore
        ({
          let prior = revision.val
          ({
            revision.val = combine(revision.val, v(1))
            revision.val
          })
          |> ignore
          prior
        })
        |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  call(invoke(el.val, [v("open-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      return build(
        v(fn() -> V {
          promise(() => {
            let f : V = @host.checked(() => {
              lookup(prop(invoke(el.val, [v("recipe-file")]), "files"), v(0))
            })
            if truthy(
                fallback(v(!truthy(f)), () => {
                  v(number(prop(f, "size")) > 16000.0)
                }),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Choose a recipe up to 16000 bytes"),
                ]),
              )
            }
            let bytes : V = wait(() => call(f, "arrayBuffer", []))
            if truthy(v(number(prop(bytes, "byteLength")) > 16000.0)) {
              return @host.reject(
                invoke(global_value("Error"), [v("Recipe exceeds 16000 bytes")]),
              )
            }
            return @host.checked(() => {
              call(global_value("JSON"), "parse", [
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
          })
        }),
        v(true),
      )
    }),
  ])
  |> ignore
  for id in entries(fields.val) {
    call(invoke(el.val, [id]), "addEventListener", [
      if truthy(v(same(id, v("units")))) {
        v("change")
      } else {
        v("input")
      },
      v(fn() -> V {
        ({
          let prior = revision.val
          ({
            revision.val = combine(revision.val, v(1))
            revision.val
          })
          |> ignore
          prior
        })
        |> ignore
        put(
          invoke(el.val, [v("status")]),
          "textContent",
          v(
            "Unbuilt edits. Preview and downloads still show the last successful build.",
          ),
        )
        |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  call(invoke(el.val, [v("recipe-file")]), "addEventListener", [
    v("change"),
    v(fn() -> V {
      ({
        let prior = revision.val
        ({
          revision.val = combine(revision.val, v(1))
          revision.val
        })
        |> ignore
        prior
      })
      |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(el.val, [v("restore")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(fallback(busy.val, () => v(!truthy(result_value.val)))) {
        return undef()
      }
      ({
        let prior = revision.val
        ({
          revision.val = combine(revision.val, v(1))
          revision.val
        })
        |> ignore
        prior
      })
      |> ignore
      fill(prop(prop(result_value.val, "revolution"), "recipe")) |> ignore
      put(
        invoke(el.val, [v("status")]),
        "textContent",
        v("Restored last built fields."),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  controls() |> ignore
  optional_method(global_value("globalThis"), "addEventListener", [
    v("moonmold:request-preview"),
    v(fn() -> V {
      if truthy(
          then_value(
            v(
              same(
                v(type_name(prop(global_value("globalThis"), "dispatchEvent"))),
                v("function"),
              ),
            ),
            () => {
              v(same(v(type_name(global_value("CustomEvent"))), v("function")))
            },
          ),
        ) {
        call(global_value("globalThis"), "dispatchEvent", [
          make(global_value("CustomEvent"), [
            v("moonmold:preview"),
            obj([
              (
                "detail",
                obj([
                  ("scene", result_value.val),
                  ("name", prop(invoke(el.val, [v("name")]), "value")),
                  ("selected", v("")),
                  ("busy", busy.val),
                ]),
              ),
            ]),
          ]),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  obj([])
}
