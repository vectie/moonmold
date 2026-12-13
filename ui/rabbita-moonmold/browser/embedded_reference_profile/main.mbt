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
let result_value : Ref[V] = Ref(undef())

///|
let busy : Ref[V] = Ref(undef())

///|
let revision : Ref[V] = Ref(undef())

///|
let top : Ref[V] = Ref(undef())

///|
let urls : Ref[V] = Ref(undef())

///|
let dxf_text : Ref[V] = Ref(undef())

///|
let dxf_inventory : Ref[V] = Ref(undef())

///|
let svg_text : Ref[V] = Ref(undef())

///|
let svg_inventory : Ref[V] = Ref(undef())

///|
let profile_contract : Ref[V] = Ref(undef())

///|
let transform_preview : Ref[V] = Ref(undef())

///|
let transform_pending : Ref[V] = Ref(undef())

///|
let presentation_dirty : Ref[V] = Ref(undef())

///|
fn publish_profile_preview(arg_0 : V) -> V {
  let scene : V = default_value(arg_0, () => result_value.val)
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
              ("scene", scene),
              ("name", prop(invoke(el.val, [v("profile-name")]), "value")),
              ("selected", v("")),
              ("busy", busy.val),
              ("dirty", presentation_dirty.val),
            ]),
          ),
        ]),
      ]),
    ])
    |> ignore
  }
  undef()
}

///|
let fields : Ref[V] = Ref(undef())

///|
let transform_fields : Ref[V] = Ref(undef())

///|
fn controls() -> V {
  put(invoke(el.val, [v("profile-controls")]), "disabled", busy.val) |> ignore
  put(invoke(el.val, [v("open-controls")]), "disabled", busy.val) |> ignore
  put(invoke(el.val, [v("dxf-controls")]), "disabled", busy.val) |> ignore
  put(invoke(el.val, [v("svg-controls")]), "disabled", busy.val) |> ignore
  put(
    invoke(el.val, [v("svg-import")]),
    "disabled",
    fallback(fallback(busy.val, () => v(same(svg_text.val, absent))), () => {
      v(!truthy(prop(invoke(el.val, [v("svg-element")]), "value")))
    }),
  )
  |> ignore
  put(
    invoke(el.val, [v("dxf-import")]),
    "disabled",
    fallback(fallback(busy.val, () => v(same(dxf_text.val, absent))), () => {
      v(!truthy(prop(invoke(el.val, [v("dxf-entity")]), "value")))
    }),
  )
  |> ignore
  put(
    invoke(el.val, [v("restore")]),
    "disabled",
    fallback(busy.val, () => v(!truthy(result_value.val))),
  )
  |> ignore
  put(invoke(el.val, [v("transform-controls")]), "disabled", busy.val) |> ignore
  put(
    invoke(el.val, [v("transform-apply")]),
    "disabled",
    fallback(busy.val, () => v(!truthy(transform_preview.val))),
  )
  |> ignore
  put(
    invoke(el.val, [v("transform-cancel")]),
    "disabled",
    then_value(v(!truthy(transform_preview.val)), () => {
      v(!truthy(transform_pending.val))
    }),
  )
  |> ignore
  undef()
}

///|
fn fill(recipe : V) -> V {
  ({
    profile_contract.val = prop(recipe, "contract_id")
    profile_contract.val
  })
  |> ignore
  put(invoke(el.val, [v("profile-name")]), "value", prop(recipe, "name"))
  |> ignore
  put(invoke(el.val, [v("units")]), "value", prop(recipe, "units")) |> ignore
  put(
    invoke(el.val, [v("points")]),
    "value",
    call(global_value("JSON"), "stringify", [
      prop(recipe, "vertices"),
      absent,
      v(2),
    ]),
  )
  |> ignore
  put(
    invoke(el.val, [v("cutout")]),
    "value",
    if truthy(v(!@host.exists(prop(recipe, "cutout")))) {
      v("")
    } else {
      call(global_value("JSON"), "stringify", [
        prop(recipe, "cutout"),
        absent,
        v(2),
      ])
    },
  )
  |> ignore
  put(
    invoke(el.val, [v("height")]),
    "value",
    invoke(global_value("String"), [prop(recipe, "height")]),
  )
  |> ignore
  undef()
}

///|
fn draft() -> V {
  if truthy(
      v(!truthy(call(prop(invoke(el.val, [v("height")]), "value"), "trim", []))),
    ) {
    return throw_value(
      invoke(global_value("Error"), [
        v("Enter a positive height in source units"),
      ]),
    )
  }
  let cutout : V = if truthy(
      call(prop(invoke(el.val, [v("cutout")]), "value"), "trim", []),
    ) {
    call(global_value("JSON"), "parse", [
      prop(invoke(el.val, [v("cutout")]), "value"),
    ])
  } else {
    absent
  }
  let v2 : V = fallback(v(!same(cutout, absent)), () => {
    v(same(profile_contract.val, v("moonmold.reference-profile-extrusion.v2")))
  })
  return merge([
    obj([
      (
        "contract_id",
        if truthy(v2) {
          v("moonmold.reference-profile-extrusion.v2")
        } else {
          v("moonmold.reference-profile-extrusion.v1")
        },
      ),
      ("name", prop(invoke(el.val, [v("profile-name")]), "value")),
      ("units", prop(invoke(el.val, [v("units")]), "value")),
      ("coordinate_frame", v("xy-z-up")),
      (
        "vertices",
        call(global_value("JSON"), "parse", [
          prop(invoke(el.val, [v("points")]), "value"),
        ]),
      ),
      (
        "height",
        invoke(global_value("Number"), [
          prop(invoke(el.val, [v("height")]), "value"),
        ]),
      ),
    ]),
    if truthy(v2) {
      obj([("cutout", cutout)])
    } else {
      obj([])
    },
    obj([]),
  ])
}

///|
fn draw_mesh(canvas : V, mesh : V) -> V {
  if truthy(v(same(prop(canvas, "id"), v("preview")))) {
    publish_profile_preview(mesh) |> ignore
  }
  let ctx : V = call(canvas, "getContext", [v("2d")])
  call(ctx, "clearRect", [
    v(0),
    v(0),
    prop(canvas, "width"),
    prop(canvas, "height"),
  ])
  |> ignore
  if truthy(v(!truthy(mesh))) {
    return undef()
  }
  let points : V = call(prop(mesh, "vertices"), "map", [
    v(fn(arg_0 : V) -> V {
      let group_2573 : V = arg_0
      let x : V = opt(group_2573, "0")
      let y : V = opt(group_2573, "1")
      let z : V = opt(group_2573, "2")
      return if truthy(top.val) {
        sequence([x, v(-number(y))])
      } else {
        sequence([
          v(
            (number(x) - number(y)) *
            number(call(global_value("Math"), "sqrt", [v(0.5)])),
          ),
          v(number(combine(x, y)) * 0.4 - number(z)),
        ])
      }
    }),
  ])
  let min : V = call(sequence([v(0), v(1)]), "map", [
    v(fn(a : V) -> V {
      return call(
        global_value("Math"),
        "min",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(points, "map", [v(fn(p : V) -> V { return lookup(p, a) })]),
            ]),
          ),
        ]).cast(),
      )
    }),
  ])
  let max : V = call(sequence([v(0), v(1)]), "map", [
    v(fn(a : V) -> V {
      return call(
        global_value("Math"),
        "max",
        spread([
          v(
            call(global_value("Array"), "from", [
              call(points, "map", [v(fn(p : V) -> V { return lookup(p, a) })]),
            ]),
          ),
        ]).cast(),
      )
    }),
  ])
  let scale : V = call(global_value("Math"), "min", [
    v(
      (number(prop(canvas, "width")) - 48.0) /
      number(
        call(global_value("Math"), "max", [
          v(number(lookup(max, v(0))) - number(lookup(min, v(0)))),
          v(1.0e-12),
        ]),
      ),
    ),
    v(
      (number(prop(canvas, "height")) - 48.0) /
      number(
        call(global_value("Math"), "max", [
          v(number(lookup(max, v(1))) - number(lookup(min, v(1)))),
          v(1.0e-12),
        ]),
      ),
    ),
  ])
  let project : V = v(fn(p : V) -> V {
    return sequence([
      combine(
        v(number(prop(canvas, "width")) / 2.0),
        v(
          (
            number(lookup(p, v(0))) -
            number(combine(lookup(min, v(0)), lookup(max, v(0)))) / 2.0
          ) *
          number(scale),
        ),
      ),
      combine(
        v(number(prop(canvas, "height")) / 2.0),
        v(
          (
            number(lookup(p, v(1))) -
            number(combine(lookup(min, v(1)), lookup(max, v(1)))) / 2.0
          ) *
          number(scale),
        ),
      ),
    ])
  })
  put(ctx, "strokeStyle", v("#91e1cf")) |> ignore
  put(ctx, "lineWidth", v(1)) |> ignore
  for face in entries(prop(mesh, "triangles")) {
    call(ctx, "beginPath", []) |> ignore
    let first : V = invoke(project, [lookup(points, lookup(face, v(0)))])
    call(
      ctx,
      "moveTo",
      spread([v(call(global_value("Array"), "from", [first]))]).cast(),
    )
    |> ignore
    call(
      ctx,
      "lineTo",
      spread([
        v(
          call(global_value("Array"), "from", [
            invoke(project, [lookup(points, lookup(face, v(1)))]),
          ]),
        ),
      ]).cast(),
    )
    |> ignore
    call(
      ctx,
      "lineTo",
      spread([
        v(
          call(global_value("Array"), "from", [
            invoke(project, [lookup(points, lookup(face, v(2)))]),
          ]),
        ),
      ]).cast(),
    )
    |> ignore
    call(
      ctx,
      "lineTo",
      spread([v(call(global_value("Array"), "from", [first]))]).cast(),
    )
    |> ignore
    call(ctx, "stroke", []) |> ignore
  }
  undef()
}

///|
fn draw() -> V {
  draw_mesh(invoke(el.val, [v("preview")]), result_value.val) |> ignore
  if truthy(transform_preview.val) {
    draw_mesh(invoke(el.val, [v("transform-preview")]), transform_preview.val)
    |> ignore
  }
  undef()
}

///|
fn clear_transform(arg_0 : V) -> V {
  let message : V = default_value(arg_0, () => {
    v(
      "Preview a transform before applying it. Current fields and saved build stay unchanged until Apply.",
    )
  })
  if truthy(transform_preview.val) {
    draw_mesh(invoke(el.val, [v("transform-preview")]), absent) |> ignore
  }
  ({
    transform_preview.val = absent
    transform_preview.val
  })
  |> ignore
  put(invoke(el.val, [v("transform-status")]), "textContent", message) |> ignore
  controls() |> ignore
  undef()
}

///|
fn downloads() -> V {
  for url in entries(urls.val) {
    call(global_value("URL"), "revokeObjectURL", [url]) |> ignore
  }
  ({
    urls.val = sequence([])
    urls.val
  })
  |> ignore
  call(invoke(el.val, [v("downloads")]), "replaceChildren", []) |> ignore
  let files : V = sequence([
    sequence([
      v("profile.json"),
      prop(prop(result_value.val, "exports"), "recipe"),
      v("Save editable profile"),
    ]),
    sequence([
      v("layout.json"),
      prop(prop(result_value.val, "exports"), "layout"),
      v("Save derived layout"),
    ]),
    sequence([
      v("obj"),
      prop(prop(result_value.val, "exports"), "obj"),
      v("Download OBJ"),
    ]),
    sequence([
      v("stl"),
      prop(prop(result_value.val, "exports"), "stl"),
      v("Download STL"),
    ]),
    sequence([
      v("extrusion-report.json"),
      combine(
        call(global_value("JSON"), "stringify", [
          prop(result_value.val, "extrusion"),
          absent,
          v(2),
        ]),
        v("\n"),
      ),
      v("Save lineage report"),
    ]),
  ])
  if truthy(prop(result_value.val, "dxf_import")) {
    call(files, "push", [
      sequence([
        v("dxf-import-report.json"),
        combine(
          call(global_value("JSON"), "stringify", [
            prop(result_value.val, "dxf_import"),
            absent,
            v(2),
          ]),
          v("\n"),
        ),
        v("Save DXF import report"),
      ]),
    ])
    |> ignore
  }
  if truthy(prop(result_value.val, "profile_transform")) {
    call(files, "push", [
      sequence([
        v("profile-transform-report.json"),
        combine(
          call(global_value("JSON"), "stringify", [
            prop(result_value.val, "profile_transform"),
            absent,
            v(2),
          ]),
          v("\n"),
        ),
        v("Save profile transform lineage"),
      ]),
    ])
    |> ignore
  }
  if truthy(prop(result_value.val, "svg_import")) {
    call(files, "push", [
      sequence([
        v("svg-import-record.json"),
        combine(
          call(global_value("JSON"), "stringify", [
            prop(result_value.val, "svg_import"),
            absent,
            v(2),
          ]),
          v("\n"),
        ),
        v("Save SVG source and import record"),
      ]),
      sequence([v("original.svg"), svg_text.val, v("Save original SVG")]),
    ])
    |> ignore
  }
  for element_4757 in entries(files) {
    let group_4757 : V = element_4757
    let suffix : V = opt(group_4757, "0")
    let text : V = opt(group_4757, "1")
    let label : V = opt(group_4757, "2")
    let link : V = call(global_value("document"), "createElement", [v("a")])
    put(
      link,
      "href",
      call(global_value("URL"), "createObjectURL", [
        make(global_value("Blob"), [
          sequence([text]),
          obj([("type", v("text/plain;charset=utf-8"))]),
        ]),
      ]),
    )
    |> ignore
    call(urls.val, "push", [prop(link, "href")]) |> ignore
    put(
      link,
      "download",
      combine(combine(prop(result_value.val, "name"), v(".")), suffix),
    )
    |> ignore
    put(link, "textContent", label) |> ignore
    call(invoke(el.val, [v("downloads")]), "append", [link]) |> ignore
  }
  undef()
}

///|
fn build(read_recipe : V, arg_1 : V, arg_2 : V, arg_3 : V, arg_4 : V) -> V {
  promise(() => {
    let opened : V = default_value(arg_1, () => v(false))
    let from_dxf : V = default_value(arg_2, () => v(false))
    let from_svg : V = default_value(arg_3, () => v(false))
    let transform_record : V = default_value(arg_4, () => absent)
    if truthy(busy.val) {
      return undef()
    }
    @host.checked(() => clear_transform(undef())) |> ignore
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
    @host.checked(() => {
      put(
        invoke(el.val, [v("status")]),
        "textContent",
        v("Building digital reference…"),
      )
    })
    |> ignore
    let attempted = wrap_async(() => {
      let recipe : V = wait(() => invoke(read_recipe, []))
      if truthy(v(!same(ticket, revision.val))) {
        return undef()
      }
      let response : V = wait(() => {
        invoke(global_value("fetch"), [
          if truthy(from_svg) {
            v("/api/reference-profile/svg-import")
          } else if truthy(from_dxf) {
            v("/api/reference-profile/dxf-import")
          } else {
            v("/api/reference-profile/extrude")
          },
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
            coalesce(prop(next, "message"), () => v("Profile build failed")),
          ]),
        )
      }
      if truthy(from_svg) {
        if truthy(
            @host.checked(() => {
              fallback(
                fallback(
                  fallback(
                    fallback(
                      fallback(
                        fallback(
                          fallback(
                            fallback(
                              fallback(
                                fallback(v(!truthy(prop(next, "extrusion"))), () => {
                                  v(!truthy(prop(next, "svg_import")))
                                }),
                                () => {
                                  v(
                                    !same(
                                      prop(
                                        prop(prop(next, "svg_import"), "source"),
                                        "sha256",
                                      ),
                                      opt(svg_inventory.val, "source_sha256"),
                                    ),
                                  )
                                },
                              ),
                              () => {
                                v(
                                  !same(
                                    prop(
                                      prop(next, "svg_import"),
                                      "element_index",
                                    ),
                                    prop(recipe, "element"),
                                  ),
                                )
                              },
                            ),
                            () => {
                              v(
                                !same(
                                  prop(
                                    prop(next, "svg_import"),
                                    "units_per_svg_unit",
                                  ),
                                  prop(recipe, "units_per_svg_unit"),
                                ),
                              )
                            },
                          ),
                          () => {
                            v(
                              !same(
                                prop(
                                  prop(next, "svg_import"),
                                  "coordinate_convention",
                                ),
                                prop(recipe, "coordinate_convention"),
                              ),
                            )
                          },
                        ),
                        () => {
                          v(
                            !same(
                              opt(
                                prop(prop(next, "svg_import"), "approximation"),
                                "max_error",
                              ),
                              prop(recipe, "max_error"),
                            ),
                          )
                        },
                      ),
                      () => {
                        then_value(
                          v(!same(prop(recipe, "max_error"), undef())),
                          () => {
                            fallback(
                              v(
                                !truthy(
                                  call(
                                    sequence([
                                      v(
                                        "moonmold.reference-svg-profile-import.v2",
                                      ),
                                      v(
                                        "moonmold.reference-svg-profile-import.v3",
                                      ),
                                    ]),
                                    "includes",
                                    [
                                      prop(
                                        prop(next, "svg_import"),
                                        "contract_id",
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              () => {
                                v(
                                  !same(
                                    prop(
                                      prop(
                                        prop(next, "svg_import"),
                                        "approximation",
                                      ),
                                      "units",
                                    ),
                                    prop(recipe, "units"),
                                  ),
                                )
                              },
                            )
                          },
                        )
                      },
                    ),
                    () => {
                      v(
                        !same(
                          prop(prop(prop(next, "extrusion"), "recipe"), "name"),
                          prop(recipe, "name"),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      !same(
                        prop(prop(prop(next, "extrusion"), "recipe"), "units"),
                        prop(recipe, "units"),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !same(
                      prop(prop(prop(next, "extrusion"), "recipe"), "height"),
                      prop(recipe, "height"),
                    ),
                  )
                },
              )
            }),
          ) {
          return @host.reject(
            invoke(global_value("Error"), [
              v("Returned SVG profile does not match this request"),
            ]),
          )
        }
        let record : V = prop(next, "svg_import")
        let opening : V = prop(record, "opening")
        if truthy(
            @host.checked(() => {
              fallback(
                fallback(
                  fallback(
                    fallback(
                      v(
                        !same(
                          opt(opening, "element_index"),
                          prop(recipe, "opening_element"),
                        ),
                      ),
                      () => {
                        v(
                          !same(
                            call(global_value("JSON"), "stringify", [
                              prop(record, "recipe"),
                            ]),
                            call(global_value("JSON"), "stringify", [
                              prop(prop(next, "extrusion"), "recipe"),
                            ]),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !same(
                          prop(record, "recipe_sha256"),
                          prop(prop(next, "extrusion"), "recipe_sha256"),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      !same(
                        prop(record, "geometry_sha256"),
                        prop(next, "geometry_sha256"),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !same(
                      prop(record, "layout_sha256"),
                      prop(next, "layout_sha256"),
                    ),
                  )
                },
              )
            }),
          ) {
          return @host.reject(
            invoke(global_value("Error"), [
              v("Returned SVG profile does not match this request"),
            ]),
          )
        }
        if truthy(v(!same(prop(recipe, "opening_element"), undef()))) {
          let outer_choice : V = @host.checked(() => {
            call(prop(svg_inventory.val, "candidates"), "find", [
              v(fn(candidate : V) -> V {
                return v(
                  same(
                    prop(candidate, "element_index"),
                    prop(recipe, "element"),
                  ),
                )
              }),
            ])
          })
          let opening_choice : V = @host.checked(() => {
            call(prop(svg_inventory.val, "candidates"), "find", [
              v(fn(candidate : V) -> V {
                return v(
                  same(
                    prop(candidate, "element_index"),
                    prop(recipe, "opening_element"),
                  ),
                )
              }),
            ])
          })
          let transform : V = v(fn(points : V) -> V {
            return call(points, "map", [
              v(fn(arg_0 : V) -> V {
                let group_7372 : V = arg_0
                let x : V = opt(group_7372, "0")
                let y : V = opt(group_7372, "1")
                return sequence([
                  v(number(x) * number(prop(recipe, "units_per_svg_unit"))),
                  v(-number(y) * number(prop(recipe, "units_per_svg_unit"))),
                ])
              }),
            ])
          })
          if truthy(
              @host.checked(() => {
                fallback(
                  fallback(
                    fallback(
                      fallback(
                        fallback(
                          fallback(
                            fallback(
                              fallback(
                                fallback(
                                  v(
                                    !same(
                                      prop(record, "contract_id"),
                                      v(
                                        "moonmold.reference-svg-profile-import.v4",
                                      ),
                                    ),
                                  ),
                                  () => {
                                    v(
                                      !same(
                                        prop(
                                          prop(
                                            prop(next, "extrusion"),
                                            "recipe",
                                          ),
                                          "contract_id",
                                        ),
                                        v(
                                          "moonmold.reference-profile-extrusion.v2",
                                        ),
                                      ),
                                    )
                                  },
                                ),
                                () => {
                                  v(
                                    !same(
                                      prop(record, "element_id"),
                                      opt(outer_choice, "element_id"),
                                    ),
                                  )
                                },
                              ),
                              () => {
                                v(
                                  !same(
                                    prop(record, "element_type"),
                                    opt(outer_choice, "element_type"),
                                  ),
                                )
                              },
                            ),
                            () => {
                              v(
                                !same(
                                  prop(opening, "element_id"),
                                  opt(opening_choice, "element_id"),
                                ),
                              )
                            },
                          ),
                          () => {
                            v(
                              !same(
                                prop(opening, "element_type"),
                                opt(opening_choice, "element_type"),
                              ),
                            )
                          },
                        ),
                        () => {
                          v(
                            !truthy(
                              call(global_value("Array"), "isArray", [
                                prop(record, "source_points"),
                              ]),
                            ),
                          )
                        },
                      ),
                      () => {
                        v(
                          !truthy(
                            call(global_value("Array"), "isArray", [
                              prop(opening, "source_points"),
                            ]),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !same(
                          call(global_value("JSON"), "stringify", [
                            invoke(transform, [prop(record, "source_points")]),
                          ]),
                          call(global_value("JSON"), "stringify", [
                            prop(
                              prop(prop(next, "extrusion"), "recipe"),
                              "vertices",
                            ),
                          ]),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      !same(
                        call(global_value("JSON"), "stringify", [
                          invoke(transform, [prop(opening, "source_points")]),
                        ]),
                        call(global_value("JSON"), "stringify", [
                          prop(
                            prop(prop(next, "extrusion"), "recipe"),
                            "cutout",
                          ),
                        ]),
                      ),
                    )
                  },
                )
              }),
            ) {
            return @host.reject(
              invoke(global_value("Error"), [
                v("Returned SVG opening does not match this request"),
              ]),
            )
          }
        } else if truthy(
            v(
              !same(
                prop(prop(prop(next, "extrusion"), "recipe"), "contract_id"),
                v("moonmold.reference-profile-extrusion.v1"),
              ),
            ),
          ) {
          return @host.reject(
            invoke(global_value("Error"), [
              v("Returned SVG profile unexpectedly contains an opening"),
            ]),
          )
        }
      } else if truthy(from_dxf) {
        if truthy(
            fallback(
              fallback(
                fallback(
                  fallback(
                    fallback(
                      fallback(v(!truthy(prop(next, "extrusion"))), () => {
                        v(!truthy(prop(next, "dxf_import")))
                      }),
                      () => {
                        v(
                          !same(
                            prop(prop(next, "dxf_import"), "source_sha256"),
                            opt(dxf_inventory.val, "source_sha256"),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !same(
                          prop(prop(next, "dxf_import"), "entity_index"),
                          prop(recipe, "entity"),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      !same(
                        prop(prop(prop(next, "extrusion"), "recipe"), "name"),
                        prop(recipe, "name"),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !same(
                      prop(prop(prop(next, "extrusion"), "recipe"), "units"),
                      prop(recipe, "units"),
                    ),
                  )
                },
              ),
              () => {
                v(
                  !same(
                    prop(prop(prop(next, "extrusion"), "recipe"), "height"),
                    prop(recipe, "height"),
                  ),
                )
              },
            ),
          ) {
          return @host.reject(
            invoke(global_value("Error"), [
              v("Returned DXF profile does not match this request"),
            ]),
          )
        }
      } else if truthy(
          @host.checked(() => {
            fallback(v(!truthy(prop(next, "extrusion"))), () => {
              v(
                !same(
                  call(global_value("JSON"), "stringify", [
                    prop(prop(next, "extrusion"), "recipe"),
                  ]),
                  call(global_value("JSON"), "stringify", [
                    merge([
                      obj([
                        ("contract_id", prop(recipe, "contract_id")),
                        ("name", prop(recipe, "name")),
                        ("units", prop(recipe, "units")),
                        ("coordinate_frame", prop(recipe, "coordinate_frame")),
                        ("vertices", prop(recipe, "vertices")),
                        ("height", prop(recipe, "height")),
                      ]),
                      if truthy(
                          v(
                            same(
                              prop(recipe, "contract_id"),
                              v("moonmold.reference-profile-extrusion.v2"),
                            ),
                          ),
                        ) {
                        obj([("cutout", prop(recipe, "cutout"))])
                      } else {
                        obj([])
                      },
                      obj([]),
                    ]),
                  ]),
                ),
              )
            })
          }),
        ) {
        return @host.reject(
          invoke(global_value("Error"), [
            v("Returned profile does not match this request"),
          ]),
        )
      }
      if truthy(transform_record) {
        if truthy(
            fallback(
              v(
                !same(
                  prop(transform_record, "recipe_sha256"),
                  prop(prop(next, "extrusion"), "recipe_sha256"),
                ),
              ),
              () => {
                v(
                  !same(
                    prop(transform_record, "geometry_sha256"),
                    prop(next, "geometry_sha256"),
                  ),
                )
              },
            ),
          ) {
          return @host.reject(
            invoke(global_value("Error"), [
              v("Rebuilt transform does not match the preview"),
            ]),
          )
        }
        @host.checked(() => put(next, "profile_transform", transform_record))
        |> ignore
      }
      @host.checked(() => {
        result_value.val = next
        result_value.val
      })
      |> ignore
      @host.checked(() => {
        presentation_dirty.val = v(false)
        presentation_dirty.val
      })
      |> ignore
      @host.checked(() => fill(prop(prop(next, "extrusion"), "recipe")))
      |> ignore
      @host.checked(() => downloads()) |> ignore
      @host.checked(() => draw()) |> ignore
      @host.checked(() => {
        put(
          invoke(el.val, [v("summary")]),
          "textContent",
          v(
            string(prop(next, "vertex_count")) +
            " vertices · " +
            string(prop(next, "triangle_count")) +
            " triangles\nBounds " +
            string(
              call(prop(prop(next, "bounds"), "size"), "join", [v(" × ")]),
            ) +
            " mm\nNet profile area " +
            string(prop(prop(next, "extrusion"), "profile_area_mm2")) +
            " mm² · Height " +
            string(prop(prop(next, "extrusion"), "height_mm")) +
            " mm" +
            string(
              if truthy(
                  call(
                    prop(prop(prop(next, "extrusion"), "recipe"), "contract_id"),
                    "endsWith",
                    [v(".v2")],
                  ),
                ) {
                combine(
                  combine(
                    combine(
                      combine(
                        v("\nOuter area "),
                        prop(prop(next, "extrusion"), "outer_area_mm2"),
                      ),
                      v(" mm² · Cutout area "),
                    ),
                    prop(prop(next, "extrusion"), "cutout_area_mm2"),
                  ),
                  v(" mm²"),
                )
              } else {
                v("")
              },
            ) +
            "\nRecipe SHA256 " +
            string(prop(prop(next, "extrusion"), "recipe_sha256")),
          ),
        )
      })
      |> ignore
      @host.checked(() => {
        put(
          invoke(el.val, [v("status")]),
          "textContent",
          combine(
            if truthy(transform_record) {
              v("Profile ring transform applied and rebuilt. ")
            } else if truthy(from_svg) {
              v(
                "SVG element " +
                string(prop(prop(next, "svg_import"), "element_index")) +
                string(
                  if truthy(prop(prop(next, "svg_import"), "opening")) {
                    combine(
                      v(" with opening element "),
                      prop(
                        prop(prop(next, "svg_import"), "opening"),
                        "element_index",
                      ),
                    )
                  } else {
                    v("")
                  },
                ) +
                " imported; " +
                string(
                  prop(
                    prop(next, "svg_import"),
                    "omitted_drawing_element_count",
                  ),
                ) +
                " other drawing elements omitted." +
                string(
                  if truthy(prop(prop(next, "svg_import"), "approximation")) {
                    combine(
                      combine(
                        combine(
                          combine(
                            combine(
                              combine(
                                v(" Curves approximated by "),
                                prop(
                                  prop(
                                    prop(next, "svg_import"),
                                    "approximation",
                                  ),
                                  "vertex_count",
                                ),
                              ),
                              v(" points at maximum error "),
                            ),
                            prop(
                              prop(prop(next, "svg_import"), "approximation"),
                              "max_error",
                            ),
                          ),
                          v(" "),
                        ),
                        prop(
                          prop(prop(next, "svg_import"), "approximation"),
                          "units",
                        ),
                      ),
                      v("; retain the source for curve edits."),
                    )
                  } else {
                    v("")
                  },
                ) +
                " Save the SVG import record before editing. ",
              )
            } else if truthy(from_dxf) {
              v(
                "DXF entity " +
                string(prop(prop(next, "dxf_import"), "entity_index")) +
                " imported; " +
                string(prop(prop(next, "dxf_import"), "omitted_entity_count")) +
                " other entities omitted. ",
              )
            } else if truthy(opened) {
              v("Profile reopened and rebuilt. ")
            } else {
              v("Reference built. ")
            },
            v(
              "Downloads match the displayed geometry. Save the editable profile to revise it later.",
            ),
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
                v(
                  string(prop(error_value, "message")) +
                  ". " +
                  string(
                    if truthy(result_value.val) {
                      v(
                        "Last successful build and downloads are unchanged; draft fields have not been applied.",
                      )
                    } else {
                      v("No geometry has been applied.")
                    },
                  ),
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
  result_value.val = absent
  busy.val = v(false)
  revision.val = v(0)
  top.val = v(false)
  urls.val = sequence([])
  dxf_text.val = absent
  dxf_inventory.val = absent
  svg_text.val = absent
  svg_inventory.val = absent
  profile_contract.val = v("moonmold.reference-profile-extrusion.v1")
  transform_preview.val = absent
  transform_pending.val = v(false)
  presentation_dirty.val = v(true)
  fields.val = sequence([
    v("profile-name"),
    v("units"),
    v("points"),
    v("cutout"),
    v("height"),
  ])
  transform_fields.val = sequence([
    v("transform-selection"),
    v("transform-x"),
    v("transform-y"),
    v("transform-angle"),
    v("transform-scale"),
    v("transform-pivot-x"),
    v("transform-pivot-y"),
  ])
  call(invoke(el.val, [v("transform-form")]), "addEventListener", [
    v("submit"),
    v(fn(event : V) -> V {
      promise(() => {
        @host.checked(() => call(event, "preventDefault", [])) |> ignore
        if truthy(busy.val) {
          return undef()
        }
        @host.checked(() => clear_transform(undef())) |> ignore
        @host.checked(() => {
          busy.val = v(true)
          busy.val
        })
        |> ignore
        @host.checked(() => {
          transform_pending.val = v(true)
          transform_pending.val
        })
        |> ignore
        let ticket : V = {
          revision.val = combine(revision.val, v(1))
          revision.val
        }
        @host.checked(() => controls()) |> ignore
        @host.checked(() => {
          put(
            invoke(el.val, [v("transform-status")]),
            "textContent",
            v("Building a candidate from the editable profile…"),
          )
        })
        |> ignore
        let attempted = wrap_async(() => {
          let number_value : V = v(fn(id : V) -> V {
            let value : V = prop(invoke(el.val, [id]), "value")
            if truthy(
                fallback(v(!truthy(call(value, "trim", []))), () => {
                  v(
                    !truthy(
                      call(global_value("Number"), "isFinite", [
                        invoke(global_value("Number"), [value]),
                      ]),
                    ),
                  )
                }),
              ) {
              return throw_value(
                invoke(global_value("Error"), [
                  v("Enter every transform value explicitly as a finite number"),
                ]),
              )
            }
            return invoke(global_value("Number"), [value])
          })
          let request : V = @host.checked(() => {
            obj([
              ("contract_id", v("moonmold.reference-profile-transform.v1")),
              ("recipe", draft()),
              (
                "selection",
                prop(invoke(el.val, [v("transform-selection")]), "value"),
              ),
              (
                "translation",
                sequence([
                  invoke(number_value, [v("transform-x")]),
                  invoke(number_value, [v("transform-y")]),
                ]),
              ),
              ("rotation_degrees", invoke(number_value, [v("transform-angle")])),
              ("scale", invoke(number_value, [v("transform-scale")])),
              (
                "pivot",
                sequence([
                  invoke(number_value, [v("transform-pivot-x")]),
                  invoke(number_value, [v("transform-pivot-y")]),
                ]),
              ),
            ])
          })
          let response : V = wait(() => {
            invoke(global_value("fetch"), [
              v("/api/reference-profile/transform"),
              obj([
                ("method", v("POST")),
                ("headers", obj([("content-type", v("application/json"))])),
                ("body", call(global_value("JSON"), "stringify", [request])),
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
                coalesce(prop(next, "message"), () => {
                  v("Profile transform failed")
                }),
              ]),
            )
          }
          let report : V = prop(next, "profile_transform")
          if truthy(
              @host.checked(() => {
                fallback(
                  fallback(
                    fallback(
                      fallback(v(!truthy(prop(next, "extrusion"))), () => {
                        v(
                          !same(
                            opt(report, "contract_id"),
                            v("moonmold.reference-profile-transform-report.v1"),
                          ),
                        )
                      }),
                      () => {
                        v(
                          !same(
                            prop(report, "recipe_sha256"),
                            prop(prop(next, "extrusion"), "recipe_sha256"),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !same(
                          prop(report, "geometry_sha256"),
                          prop(next, "geometry_sha256"),
                        ),
                      )
                    },
                  ),
                  () => {
                    call(
                      sequence([
                        v("selection"),
                        v("translation"),
                        v("rotation_degrees"),
                        v("scale"),
                        v("pivot"),
                      ]),
                      "some",
                      [
                        v(fn(key : V) -> V {
                          return v(
                            !same(
                              call(global_value("JSON"), "stringify", [
                                lookup(report, key),
                              ]),
                              call(global_value("JSON"), "stringify", [
                                lookup(request, key),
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
                v("Returned transform does not match this preview"),
              ]),
            )
          }
          @host.checked(() => {
            transform_preview.val = next
            transform_preview.val
          })
          |> ignore
          @host.checked(() => {
            draw_mesh(invoke(el.val, [v("transform-preview")]), next)
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(el.val, [v("transform-status")]),
              "textContent",
              v(
                "Candidate only: " +
                string(prop(report, "selection")) +
                " · Bounds " +
                string(
                  call(prop(prop(next, "bounds"), "size"), "join", [v(" × ")]),
                ) +
                " mm · Net profile area " +
                string(prop(prop(next, "extrusion"), "profile_area_mm2")) +
                " mm². Apply to rebuild and update editable fields, or Cancel. Current downloads still describe the last applied build.",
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
                    invoke(el.val, [v("transform-status")]),
                    "textContent",
                    v(
                      string(prop(error_value, "message")) +
                      ". Current draft, built geometry and downloads are unchanged.",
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
        @host.checked(() => {
          transform_pending.val = v(false)
          transform_pending.val
        })
        |> ignore
        @host.checked(() => controls()) |> ignore
        match recovered {
          Ok(value) => if !@host.same(value, @host.fallthrough) { return value }
          Err(reason) => return @host.reject(reason)
        }

        undef()
      })
    }),
  ])
  |> ignore
  call(invoke(el.val, [v("transform-apply")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(fallback(busy.val, () => v(!truthy(transform_preview.val)))) {
        return undef()
      }
      let candidate : V = transform_preview.val
      return build(
        v(fn() -> V { return prop(prop(candidate, "extrusion"), "recipe") }),
        v(false),
        v(false),
        v(false),
        prop(candidate, "profile_transform"),
      )
    }),
  ])
  |> ignore
  call(invoke(el.val, [v("transform-cancel")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          then_value(v(!truthy(transform_preview.val)), () => {
            v(!truthy(transform_pending.val))
          }),
        ) {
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
      ({
        transform_pending.val = v(false)
        transform_pending.val
      })
      |> ignore
      clear_transform(
        v(
          "Transform preview cancelled. Current draft and last successful build are unchanged.",
        ),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  for id in entries(transform_fields.val) {
    call(invoke(el.val, [id]), "addEventListener", [
      if truthy(v(same(id, v("transform-selection")))) {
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
        clear_transform(
          v("Transform choices changed. Preview again before applying."),
        )
        |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  call(invoke(el.val, [v("profile-form")]), "addEventListener", [
    v("submit"),
    v(fn(event : V) -> V {
      call(event, "preventDefault", []) |> ignore
      return build(
        v(fn() -> V { return draft() }),
        undef(),
        undef(),
        undef(),
        undef(),
      )
    }),
  ])
  |> ignore
  call(invoke(el.val, [v("open-form")]), "addEventListener", [
    v("submit"),
    v(fn(event : V) -> V {
      call(event, "preventDefault", []) |> ignore
      return build(
        v(fn() -> V {
          promise(() => {
            let file : V = @host.checked(() => {
              lookup(prop(invoke(el.val, [v("profile-file")]), "files"), v(0))
            })
            if truthy(
                fallback(v(!truthy(file)), () => {
                  v(number(prop(file, "size")) > 32000.0)
                }),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Choose a profile JSON no larger than 32000 bytes"),
                ]),
              )
            }
            let bytes : V = wait(() => call(file, "arrayBuffer", []))
            if truthy(v(number(prop(bytes, "byteLength")) > 32000.0)) {
              return @host.reject(
                invoke(global_value("Error"), [v("Profile exceeds 32000 bytes")]),
              )
            }
            return @host.checked(() => {
              call(global_value("JSON"), "parse", [
                call(
                  make(global_value("TextDecoder"), [
                    v("utf-8"),
                    obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
                  ]),
                  "decode",
                  [bytes],
                ),
              ])
            })
          })
        }),
        v(true),
        undef(),
        undef(),
        undef(),
      )
    }),
  ])
  |> ignore
  call(invoke(el.val, [v("dxf-form")]), "addEventListener", [
    v("submit"),
    v(fn(event : V) -> V {
      promise(() => {
        @host.checked(() => call(event, "preventDefault", [])) |> ignore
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
        @host.checked(() => {
          put(
            invoke(el.val, [v("status")]),
            "textContent",
            v("Inspecting drawing outlines…"),
          )
        })
        |> ignore
        let attempted = wrap_async(() => {
          let file : V = @host.checked(() => {
            lookup(prop(invoke(el.val, [v("dxf-file")]), "files"), v(0))
          })
          if truthy(
              fallback(v(!truthy(file)), () => {
                v(number(prop(file, "size")) > 400000.0)
              }),
            ) {
            return @host.reject(
              invoke(global_value("Error"), [
                v("Choose a DXF no larger than 400000 bytes"),
              ]),
            )
          }
          let bytes : V = wait(() => call(file, "arrayBuffer", []))
          if truthy(v(number(prop(bytes, "byteLength")) > 400000.0)) {
            return @host.reject(
              invoke(global_value("Error"), [v("DXF exceeds 400000 bytes")]),
            )
          }
          let text : V = @host.checked(() => {
            call(
              make(global_value("TextDecoder"), [
                v("utf-8"),
                obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
              ]),
              "decode",
              [bytes],
            )
          })
          if truthy(v(!same(ticket, revision.val))) {
            return undef()
          }
          let response : V = wait(() => {
            invoke(global_value("fetch"), [
              v("/api/reference-profile/dxf-inspect"),
              obj([
                ("method", v("POST")),
                ("headers", obj([("content-type", v("application/json"))])),
                (
                  "body",
                  call(global_value("JSON"), "stringify", [
                    obj([("text", text)]),
                  ]),
                ),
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
                coalesce(prop(next, "message"), () => {
                  v("Drawing inspection failed")
                }),
              ]),
            )
          }
          if truthy(
              @host.checked(() => {
                fallback(
                  v(
                    !same(
                      prop(next, "contract_id"),
                      v("moonmold.reference-dxf-inventory.v1"),
                    ),
                  ),
                  () => {
                    v(
                      !truthy(
                        call(global_value("Array"), "isArray", [
                          prop(next, "candidates"),
                        ]),
                      ),
                    )
                  },
                )
              }),
            ) {
            return @host.reject(
              invoke(global_value("Error"), [v("Invalid drawing inventory")]),
            )
          }
          @host.checked(() => {
            dxf_text.val = text
            dxf_text.val
          })
          |> ignore
          @host.checked(() => {
            dxf_inventory.val = next
            dxf_inventory.val
          })
          |> ignore
          @host.checked(() => {
            call(invoke(el.val, [v("dxf-entity")]), "replaceChildren", [])
          })
          |> ignore
          for candidate in entries(prop(next, "candidates")) {
            let option : V = @host.checked(() => {
              call(global_value("document"), "createElement", [v("option")])
            })
            @host.checked(() => {
              put(
                option,
                "value",
                invoke(global_value("String"), [prop(candidate, "entity_index")]),
              )
            })
            |> ignore
            @host.checked(() => {
              put(option, "disabled", v(!truthy(prop(candidate, "supported"))))
            })
            |> ignore
            @host.checked(() => {
              put(
                option,
                "textContent",
                v(
                  "Entity " +
                  string(prop(candidate, "entity_index")) +
                  " · layer " +
                  string(prop(candidate, "layer")) +
                  " · " +
                  string(
                    if truthy(prop(candidate, "supported")) {
                      combine(prop(candidate, "vertex_count"), v(" points"))
                    } else {
                      prop(candidate, "reason")
                    },
                  ),
                ),
              )
            })
            |> ignore
            @host.checked(() => {
              call(invoke(el.val, [v("dxf-entity")]), "append", [option])
            })
            |> ignore
          }
          @host.checked(() => {
            put(
              invoke(el.val, [v("dxf-entity")]),
              "value",
              invoke(global_value("String"), [
                coalesce(
                  opt(
                    call(prop(next, "candidates"), "find", [
                      v(fn(candidate : V) -> V {
                        return prop(candidate, "supported")
                      }),
                    ]),
                    "entity_index",
                  ),
                  () => v(""),
                ),
              ]),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(el.val, [v("dxf-summary")]),
              "textContent",
              v(
                string(prop(next, "entity_count")) +
                " drawing entities · " +
                string(prop(prop(next, "candidates"), "length")) +
                " LWPOLYLINE outlines. Choose one supported outline; simple-ring geometry is checked on build. Source SHA256 " +
                string(prop(next, "source_sha256")),
              ),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(el.val, [v("status")]),
              "textContent",
              v(
                "Drawing inspected. Current fields, preview and downloads are unchanged. Choose units and height, then import an outline.",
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
                    v(
                      string(prop(error_value, "message")) +
                      ". Last successful build and fields are unchanged.",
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
    }),
  ])
  |> ignore
  call(invoke(el.val, [v("dxf-import")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      return build(
        v(fn() -> V {
          if truthy(
              fallback(
                fallback(v(same(dxf_text.val, absent)), () => {
                  v(!truthy(prop(invoke(el.val, [v("dxf-entity")]), "value")))
                }),
                () => {
                  v(
                    !truthy(
                      call(
                        prop(invoke(el.val, [v("height")]), "value"),
                        "trim",
                        [],
                      ),
                    ),
                  )
                },
              ),
            ) {
            return throw_value(
              invoke(global_value("Error"), [
                v("Inspect and select a drawing outline and enter height first"),
              ]),
            )
          }
          return obj([
            ("text", dxf_text.val),
            (
              "entity",
              invoke(global_value("Number"), [
                prop(invoke(el.val, [v("dxf-entity")]), "value"),
              ]),
            ),
            ("units", prop(invoke(el.val, [v("units")]), "value")),
            (
              "height",
              invoke(global_value("Number"), [
                prop(invoke(el.val, [v("height")]), "value"),
              ]),
            ),
            ("name", prop(invoke(el.val, [v("profile-name")]), "value")),
          ])
        }),
        v(false),
        v(true),
        undef(),
        undef(),
      )
    }),
  ])
  |> ignore
  call(invoke(el.val, [v("dxf-file")]), "addEventListener", [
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
      ({
        dxf_text.val = absent
        dxf_text.val
      })
      |> ignore
      ({
        dxf_inventory.val = absent
        dxf_inventory.val
      })
      |> ignore
      call(invoke(el.val, [v("dxf-entity")]), "replaceChildren", []) |> ignore
      put(invoke(el.val, [v("dxf-entity")]), "value", v("")) |> ignore
      put(
        invoke(el.val, [v("dxf-summary")]),
        "textContent",
        v("Drawing changed. Inspect this file before importing."),
      )
      |> ignore
      put(
        invoke(el.val, [v("status")]),
        "textContent",
        v(
          "Drawing changed. Inspect it before importing; current profile, preview and downloads are unchanged.",
        ),
      )
      |> ignore
      controls() |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(el.val, [v("dxf-entity")]), "addEventListener", [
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
      controls() |> ignore
      put(
        invoke(el.val, [v("status")]),
        "textContent",
        v(
          "Outline selection changed; current profile and downloads are unchanged until import.",
        ),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(el.val, [v("svg-form")]), "addEventListener", [
    v("submit"),
    v(fn(event : V) -> V {
      promise(() => {
        @host.checked(() => call(event, "preventDefault", [])) |> ignore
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
        @host.checked(() => {
          put(
            invoke(el.val, [v("status")]),
            "textContent",
            v("Inspecting SVG outlines…"),
          )
        })
        |> ignore
        let attempted = wrap_async(() => {
          let file : V = @host.checked(() => {
            lookup(prop(invoke(el.val, [v("svg-file")]), "files"), v(0))
          })
          if truthy(
              fallback(v(!truthy(file)), () => {
                v(number(prop(file, "size")) > 400000.0)
              }),
            ) {
            return @host.reject(
              invoke(global_value("Error"), [
                v("Choose an SVG no larger than 400000 bytes"),
              ]),
            )
          }
          let bytes : V = wait(() => call(file, "arrayBuffer", []))
          if truthy(v(number(prop(bytes, "byteLength")) > 400000.0)) {
            return @host.reject(
              invoke(global_value("Error"), [v("SVG exceeds 400000 bytes")]),
            )
          }
          let text : V = @host.checked(() => {
            call(
              make(global_value("TextDecoder"), [
                v("utf-8"),
                obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
              ]),
              "decode",
              [bytes],
            )
          })
          if truthy(v(!same(ticket, revision.val))) {
            return undef()
          }
          let response : V = wait(() => {
            invoke(global_value("fetch"), [
              v("/api/reference-profile/svg-inspect"),
              obj([
                ("method", v("POST")),
                ("headers", obj([("content-type", v("application/json"))])),
                (
                  "body",
                  call(global_value("JSON"), "stringify", [
                    obj([("text", text)]),
                  ]),
                ),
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
                coalesce(prop(next, "message"), () => v("SVG inspection failed")),
              ]),
            )
          }
          if truthy(
              @host.checked(() => {
                fallback(
                  v(
                    !same(
                      prop(next, "contract_id"),
                      v("moonmold.reference-svg-inventory.v2"),
                    ),
                  ),
                  () => {
                    v(
                      !truthy(
                        call(global_value("Array"), "isArray", [
                          prop(next, "candidates"),
                        ]),
                      ),
                    )
                  },
                )
              }),
            ) {
            return @host.reject(
              invoke(global_value("Error"), [v("Invalid SVG inventory")]),
            )
          }
          @host.checked(() => {
            svg_text.val = text
            svg_text.val
          })
          |> ignore
          @host.checked(() => {
            svg_inventory.val = next
            svg_inventory.val
          })
          |> ignore
          @host.checked(() => {
            call(invoke(el.val, [v("svg-element")]), "replaceChildren", [])
          })
          |> ignore
          @host.checked(() => {
            call(invoke(el.val, [v("svg-opening")]), "replaceChildren", [])
          })
          |> ignore
          let none : V = @host.checked(() => {
            call(global_value("document"), "createElement", [v("option")])
          })
          @host.checked(() => put(none, "value", v(""))) |> ignore
          @host.checked(() => put(none, "textContent", v("No opening")))
          |> ignore
          @host.checked(() => {
            call(invoke(el.val, [v("svg-opening")]), "append", [none])
          })
          |> ignore
          @host.checked(() => {
            put(invoke(el.val, [v("svg-opening")]), "value", v(""))
          })
          |> ignore
          for candidate in entries(prop(next, "candidates")) {
            let option : V = @host.checked(() => {
              call(global_value("document"), "createElement", [v("option")])
            })
            @host.checked(() => {
              put(
                option,
                "value",
                invoke(global_value("String"), [
                  prop(candidate, "element_index"),
                ]),
              )
            })
            |> ignore
            @host.checked(() => {
              put(option, "disabled", v(!truthy(prop(candidate, "supported"))))
            })
            |> ignore
            @host.checked(() => {
              put(
                option,
                "textContent",
                v(
                  "Element " +
                  string(prop(candidate, "element_index")) +
                  " · " +
                  string(prop(candidate, "element_type")) +
                  " · " +
                  string(
                    coalesce(prop(candidate, "element_id"), () => v("(no id)")),
                  ) +
                  " · " +
                  string(
                    if truthy(prop(candidate, "supported")) {
                      if truthy(prop(candidate, "requires_tolerance")) {
                        combine(
                          prop(candidate, "source_segment_count"),
                          v(" segments; explicit error limit required"),
                        )
                      } else {
                        combine(prop(candidate, "vertex_count"), v(" points"))
                      }
                    } else {
                      prop(candidate, "reason")
                    },
                  ),
                ),
              )
            })
            |> ignore
            @host.checked(() => {
              call(invoke(el.val, [v("svg-element")]), "append", [option])
            })
            |> ignore
            if truthy(
                @host.checked(() => {
                  then_value(prop(candidate, "supported"), () => {
                    call(
                      sequence([v("polygon"), v("polyline"), v("rect")]),
                      "includes",
                      [prop(candidate, "element_type")],
                    )
                  })
                }),
              ) {
              let opening : V = @host.checked(() => {
                call(global_value("document"), "createElement", [v("option")])
              })
              @host.checked(() => put(opening, "value", prop(option, "value")))
              |> ignore
              @host.checked(() => {
                put(opening, "textContent", prop(option, "textContent"))
              })
              |> ignore
              @host.checked(() => {
                call(invoke(el.val, [v("svg-opening")]), "append", [opening])
              })
              |> ignore
            }
          }
          @host.checked(() => {
            put(
              invoke(el.val, [v("svg-element")]),
              "value",
              invoke(global_value("String"), [
                coalesce(
                  opt(
                    call(prop(next, "candidates"), "find", [
                      v(fn(candidate : V) -> V {
                        return prop(candidate, "supported")
                      }),
                    ]),
                    "element_index",
                  ),
                  () => v(""),
                ),
              ]),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(el.val, [v("svg-summary")]),
              "textContent",
              v(
                string(prop(next, "drawing_element_count")) +
                " drawing elements · " +
                string(prop(prop(next, "candidates"), "length")) +
                " outline/basic-shape candidates. Viewport hints (not applied): " +
                string(
                  call(global_value("JSON"), "stringify", [
                    prop(next, "viewport_hints"),
                  ]),
                ) +
                ". Source SHA256 " +
                string(prop(next, "source_sha256")),
              ),
            )
          })
          |> ignore
          @host.checked(() => {
            put(
              invoke(el.val, [v("status")]),
              "textContent",
              v(
                "SVG inspected. Current profile and downloads are unchanged. Choose scale, convention, units and height, then import.",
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
                    v(
                      string(prop(error_value, "message")) +
                      ". Last successful build and fields are unchanged.",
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
    }),
  ])
  |> ignore
  call(invoke(el.val, [v("svg-import")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      return build(
        v(fn() -> V {
          if truthy(
              fallback(
                fallback(
                  fallback(
                    fallback(v(same(svg_text.val, absent)), () => {
                      v(
                        !truthy(
                          prop(invoke(el.val, [v("svg-element")]), "value"),
                        ),
                      )
                    }),
                    () => {
                      v(
                        !truthy(
                          call(
                            prop(invoke(el.val, [v("svg-scale")]), "value"),
                            "trim",
                            [],
                          ),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      !truthy(
                        prop(invoke(el.val, [v("svg-convention")]), "value"),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !truthy(
                      call(
                        prop(invoke(el.val, [v("height")]), "value"),
                        "trim",
                        [],
                      ),
                    ),
                  )
                },
              ),
            ) {
            return throw_value(
              invoke(global_value("Error"), [
                v(
                  "Inspect and select an SVG outline; enter explicit scale, convention and height first",
                ),
              ]),
            )
          }
          let path : V = opt(
            optional_method(opt(svg_inventory.val, "candidates"), "find", [
              v(fn(candidate : V) -> V {
                return v(
                  same(
                    prop(candidate, "element_index"),
                    invoke(global_value("Number"), [
                      prop(invoke(el.val, [v("svg-element")]), "value"),
                    ]),
                  ),
                )
              }),
            ]),
            "requires_tolerance",
          )
          let opening : V = prop(invoke(el.val, [v("svg-opening")]), "value")
          if truthy(
              then_value(opening, () => {
                fallback(
                  v(
                    same(
                      opening,
                      prop(invoke(el.val, [v("svg-element")]), "value"),
                    ),
                  ),
                  () => path,
                )
              }),
            ) {
            return throw_value(
              invoke(global_value("Error"), [
                v(
                  "Choose distinct straight-edged outer and opening elements; curves cannot be paired with an opening",
                ),
              ]),
            )
          }
          if truthy(
              then_value(path, () => {
                v(
                  !truthy(
                    call(
                      prop(invoke(el.val, [v("svg-max-error")]), "value"),
                      "trim",
                      [],
                    ),
                  ),
                )
              }),
            ) {
            return throw_value(
              invoke(global_value("Error"), [
                v(
                  "Enter an explicit curve maximum approximation error in the selected source units",
                ),
              ]),
            )
          }
          return merge([
            obj([
              ("text", svg_text.val),
              (
                "element",
                invoke(global_value("Number"), [
                  prop(invoke(el.val, [v("svg-element")]), "value"),
                ]),
              ),
            ]),
            if truthy(opening) {
              obj([
                ("opening_element", invoke(global_value("Number"), [opening])),
              ])
            } else {
              obj([])
            },
            obj([
              ("units", prop(invoke(el.val, [v("units")]), "value")),
              (
                "units_per_svg_unit",
                invoke(global_value("Number"), [
                  prop(invoke(el.val, [v("svg-scale")]), "value"),
                ]),
              ),
              (
                "coordinate_convention",
                prop(invoke(el.val, [v("svg-convention")]), "value"),
              ),
              (
                "height",
                invoke(global_value("Number"), [
                  prop(invoke(el.val, [v("height")]), "value"),
                ]),
              ),
              ("name", prop(invoke(el.val, [v("profile-name")]), "value")),
            ]),
            if truthy(path) {
              obj([
                (
                  "max_error",
                  invoke(global_value("Number"), [
                    prop(invoke(el.val, [v("svg-max-error")]), "value"),
                  ]),
                ),
              ])
            } else {
              obj([])
            },
            obj([]),
          ])
        }),
        v(false),
        v(false),
        v(true),
        undef(),
      )
    }),
  ])
  |> ignore
  call(invoke(el.val, [v("svg-file")]), "addEventListener", [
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
      ({
        svg_text.val = absent
        svg_text.val
      })
      |> ignore
      ({
        svg_inventory.val = absent
        svg_inventory.val
      })
      |> ignore
      call(invoke(el.val, [v("svg-element")]), "replaceChildren", []) |> ignore
      put(invoke(el.val, [v("svg-element")]), "value", v("")) |> ignore
      call(invoke(el.val, [v("svg-opening")]), "replaceChildren", []) |> ignore
      put(invoke(el.val, [v("svg-opening")]), "value", v("")) |> ignore
      put(
        invoke(el.val, [v("svg-summary")]),
        "textContent",
        v("SVG changed. Inspect this file before importing."),
      )
      |> ignore
      put(
        invoke(el.val, [v("status")]),
        "textContent",
        v(
          "SVG changed. Inspect it before importing; current profile and downloads are unchanged.",
        ),
      )
      |> ignore
      controls() |> ignore
      undef()
    }),
  ])
  |> ignore
  for
    id in entries(
      sequence([
        v("svg-element"),
        v("svg-opening"),
        v("svg-convention"),
        v("svg-scale"),
        v("svg-max-error"),
      ]),
    ) {
    call(invoke(el.val, [id]), "addEventListener", [
      if truthy(
          call(sequence([v("svg-scale"), v("svg-max-error")]), "includes", [id]),
        ) {
        v("input")
      } else {
        v("change")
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
        controls() |> ignore
        put(
          invoke(el.val, [v("status")]),
          "textContent",
          v(
            "SVG import choices changed; current profile and downloads are unchanged until import.",
          ),
        )
        |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  for id in entries(fields.val) {
    call(invoke(el.val, [id]), "addEventListener", [
      v("input"),
      v(fn() -> V {
        ({
          presentation_dirty.val = v(true)
          presentation_dirty.val
        })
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
        clear_transform(
          v(
            "Profile draft changed. Preview the transform again before applying.",
          ),
        )
        |> ignore
        put(
          invoke(el.val, [v("status")]),
          "textContent",
          if truthy(result_value.val) {
            v(
              "Unbuilt edits. Preview and downloads still show the last successful build.",
            )
          } else {
            v("Unbuilt edits. Build to inspect the reference.")
          },
        )
        |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  call(invoke(el.val, [v("sample-plate")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(busy.val) {
        return undef()
      }
      ({
        presentation_dirty.val = v(true)
        presentation_dirty.val
      })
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
      clear_transform(undef()) |> ignore
      fill(
        obj([
          ("contract_id", v("moonmold.reference-profile-extrusion.v2")),
          ("name", v("plate-with-opening")),
          ("units", v("mm")),
          ("coordinate_frame", v("xy-z-up")),
          (
            "vertices",
            sequence([
              sequence([v(0), v(0)]),
              sequence([v(40), v(0)]),
              sequence([v(40), v(30)]),
              sequence([v(0), v(30)]),
            ]),
          ),
          (
            "cutout",
            sequence([
              sequence([v(10), v(10)]),
              sequence([v(30), v(10)]),
              sequence([v(30), v(20)]),
              sequence([v(10), v(20)]),
            ]),
          ),
          ("height", v(8)),
        ]),
      )
      |> ignore
      put(
        invoke(el.val, [v("status")]),
        "textContent",
        v(
          "Plate example loaded as unbuilt edits. Build to apply it; any previous preview and downloads are unchanged.",
        ),
      )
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
        presentation_dirty.val = v(false)
        presentation_dirty.val
      })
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
      clear_transform(undef()) |> ignore
      fill(prop(prop(result_value.val, "extrusion"), "recipe")) |> ignore
      put(
        invoke(el.val, [v("status")]),
        "textContent",
        v("Fields restored to the last successful build."),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(el.val, [v("view-top")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      ({
        top.val = v(true)
        top.val
      })
      |> ignore
      draw() |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(el.val, [v("view-iso")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      ({
        top.val = v(false)
        top.val
      })
      |> ignore
      draw() |> ignore
      undef()
    }),
  ])
  |> ignore
  controls() |> ignore
  optional_method(global_value("globalThis"), "addEventListener", [
    v("moonmold:request-preview"),
    v(fn() -> V { return publish_profile_preview(undef()) }),
  ])
  |> ignore
  obj([])
}
