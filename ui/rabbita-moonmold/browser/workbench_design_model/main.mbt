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
  optional_lookup,
  type_name,
  wait,
  promise,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_design : Ref[V] = Ref(undef())

///|
let k_relations : Ref[V] = Ref(undef())

///|
let k_intent : Ref[V] = Ref(undef())

///|
let k_review : Ref[V] = Ref(undef())

///|
let k_batch : Ref[V] = Ref(undef())

///|
let k_assembly : Ref[V] = Ref(undef())

///|
let k_recipe : Ref[V] = Ref(undef())

///|
let k_scene : Ref[V] = Ref(undef())

///|
let k_building : Ref[V] = Ref(undef())

///|
let profiles : Ref[V] = Ref(undef())

///|
let encoder : Ref[V] = Ref(undef())

///|
fn digest(text : V) -> V {
  promise(() => {
    let bytes : V = wait(() => {
      call(prop(global_value("crypto"), "subtle"), "digest", [
        v("SHA-256"),
        call(encoder.val, "encode", [text]),
      ])
    })
    return @host.checked(() => {
      call(
        call(global_value("Array"), "from", [
          make(global_value("Uint8Array"), [bytes]),
          v(fn(b : V) -> V {
            return call(call(b, "toString", [v(16)]), "padStart", [v(2), v("0")])
          }),
        ]),
        "join",
        [v("")],
      )
    })
  })
}

///|
fn expect(ok : V, arg_1 : V) -> V {
  let message : V = default_value(arg_1, () => v("Invalid editable design"))
  if truthy(v(!truthy(ok))) {
    return throw_value(invoke(global_value("Error"), [message]))
  }
  undef()
}

///|
fn keys(value : V, names : V) -> V {
  expect(
    then_value(
      then_value(
        then_value(
          then_value(value, () => v(same(v(type_name(value)), v("object")))),
          () => v(!truthy(call(global_value("Array"), "isArray", [value]))),
        ),
        () => {
          v(
            same(
              prop(call(global_value("Object"), "keys", [value]), "length"),
              prop(names, "length"),
            ),
          )
        },
      ),
      () => {
        call(names, "every", [
          v(fn(n : V) -> V {
            return call(global_value("Object"), "hasOwn", [value, n])
          }),
        ])
      },
    ),
    v("Unexpected or missing revision field"),
  )
  |> ignore
  undef()
}

///|
fn linked_document(doc : V) -> Bool {
  @host.text(doc, "schema")
  is ("vectie.moonmold.guided-assembly.v1"
  | "vectie.moonmold.configurations.v1"
  | "vectie.moonmold.configurations.v2")
}

///|
fn kind(doc : V) -> V {
  if linked_document(doc) {
    return v("scene")
  }
  if truthy(v(same(opt(doc, "contract_id"), v("moonmold.reference-layout.v1")))) {
    return v("reference")
  }
  if truthy(
      invoke(prop(prop(api_bindings, "dependency_0"), "designVersion"), [
        opt(doc, "schema"),
      ]),
    ) {
    return v("design")
  }
  if truthy(v(same(opt(doc, "schema"), k_assembly.val))) {
    return v("snapshot")
  }
  if truthy(v(same(opt(doc, "schema"), k_batch.val))) {
    return v("batch")
  }
  if truthy(
      v(
        same(opt(doc, "schema"), k_scene.val) ||
        same(opt(doc, "schema"), v("vectie.moonmold.native-scene.v2")) ||
        same(opt(doc, "schema"), v("vectie.moonmold.native-scene.v3")),
      ),
    ) {
    return v("scene")
  }
  if truthy(v(same(opt(doc, "schema"), k_building.val))) {
    return v("building")
  }
  if truthy(
      fallback(v(same(opt(doc, "schema"), k_recipe.val)), () => {
        v(same(opt(doc, "schema"), v("vectie.moonlink.shape.v1")))
      }),
    ) {
    return v("recipe")
  }
  if truthy(call(profiles.val, "has", [opt(doc, "contract_id")])) {
    return v("profile")
  }
  return absent
}

///|
let frame : Ref[V] = Ref(undef())

///|
fn initial(text : V, source_hash : V) -> V {
  let raw_value : V = if truthy(
      v(same(text, prop(prop(api_bindings, "dependency_0"), "EMPTY"))),
    ) {
    invoke(prop(prop(api_bindings, "dependency_0"), "emptyScene"), [])
  } else if @host.step_file(text) {
    invoke(prop(prop(api_bindings, "dependency_2"), "importStep"), [text])
  } else {
    call(global_value("JSON"), "parse", [
      call(text, "replace", [
        make(global_value("RegExp"), [v("^\\uFEFF"), v("")]),
        v(""),
      ]),
    ])
  }
  if linked_document(raw_value) {
    let session = invoke(
      prop(prop(api_bindings, "dependency_2"), "guideView"),
      [raw_value, v(""), v("Inspect")],
    )
    let state = from_source(prop(session, "scene"), source_hash, text)
    put(state, "guided", session) |> ignore
    return state
  }
  from_source(raw_value, source_hash, text)
}

///|
fn from_source(raw_value : V, source_hash : V, text : V) -> V {
  let type_value : V = kind(raw_value)
  if truthy(v(same(type_value, v("snapshot")))) {
    let names : V = sequence(
      spread([
        v(
          call(global_value("Array"), "from", [
            make(global_value("Set"), [
              optional_method(prop(raw_value, "instances"), "map", [
                v(fn(p : V) -> V { return prop(p, "part") }),
              ]),
            ]),
          ]),
        ),
      ]).cast(),
    )
    return throw_value(
      invoke(global_value("Error"), [
        combine(
          combine(
            combine(
              combine(
                combine(v("Assembly snapshot · "), prop(names, "length")),
                v(" unresolved definitions ("),
              ),
              call(call(names, "slice", [v(0), v(6)]), "join", [v(", ")]),
            ),
            if truthy(v(scalar(names, "length") > 6.0)) {
              v("…")
            } else {
              v("")
            },
          ),
          v(
            "). Open the original batch request to recover parts and envelopes.",
          ),
        ),
      ]),
    )
  }
  expect(
    call(
      sequence([
        v("batch"),
        v("recipe"),
        v("profile"),
        v("reference"),
        v("scene"),
        v("building"),
      ]),
      "includes",
      [type_value],
    ),
    v(
      "Open a native scene, building plan, batch, part recipe, profile or design.",
    ),
  )
  |> ignore
  let mut request : V = raw_value
  if truthy(
      fallback(v(same(type_value, v("building"))), () => {
        v(same(type_value, v("scene")))
      }),
    ) {
    let building : V = v(same(type_value, v("building")))
    let records : V = if truthy(building) {
      prop(raw_value, "components")
    } else {
      prop(raw_value, "objects")
    }
    expect(
      then_value(
        then_value(
          then_value(v(same(prop(raw_value, "units"), v("mm"))), () => {
            call(global_value("Array"), "isArray", [records])
          }),
          () => {
            v(
              scalar(records, "length") <=
              number(if truthy(building) { v(32) } else { v(128) }),
            )
          },
        ),
        () => {
          v(
            same(
              prop(
                make(global_value("Set"), [
                  call(records, "map", [
                    v(fn(o : V) -> V { return prop(o, "id") }),
                  ]),
                ]),
                "size",
              ),
              prop(records, "length"),
            ),
          )
        },
      ),
      v("Expected a bounded millimetre model with unique object IDs."),
    )
    |> ignore
    let parts : V = sequence([])
    let instances : V = sequence([])
    for record in entries(records) {
      if truthy(
          then_value(v(!truthy(building)), () => {
            v(same(prop(record, "presentation_only"), v(true)))
          }),
        ) {
        continue
      }
      let part : V = prop(record, "id")
      let moved : V = then_value(v(!truthy(building)), () => {
        v(same(optional_lookup(prop(record, "shape"), v(0)), v("Move")))
      })
      if truthy(moved) {
        expect(
          v(same(prop(prop(record, "shape"), "length"), v(3))),
          v("Invalid scene offset"),
        )
        |> ignore
      }
      let pose : V = invoke(frame.val, [])
      if truthy(building) {
        let group_3936 : V = prop(record, "position")
        let x_mm : V = prop(group_3936, "xMm")
        let y_mm : V = prop(group_3936, "yMm")
        let z_mm : V = prop(group_3936, "zMm")
        put(pose, "origin", obj([("x", x_mm), ("y", y_mm), ("z", z_mm)]))
        |> ignore
      } else if truthy(moved) {
        put(pose, "origin", lookup(prop(record, "shape"), v(1))) |> ignore
      }
      let shape : V = if truthy(building) {
        prop(record, "dimensions")
      } else if truthy(moved) {
        lookup(prop(record, "shape"), v(2))
      } else {
        prop(record, "shape")
      }
      call(parts, "push", [
        obj([
          ("part", part),
          ("shape", shape),
          ("record", record),
          ("moved", moved),
        ]),
      ])
      |> ignore
      call(instances, "push", [obj([("part", part), ("frame", pose)])])
      |> ignore
    }
    ({
      request = obj([
        ("units", prop(raw_value, "units")),
        (
          "project",
          if truthy(building) {
            prop(raw_value, "id")
          } else {
            v("model")
          },
        ),
        ("parts", parts),
        ("envelopes", sequence([])),
        (
          "assembly",
          obj([
            ("schema", k_assembly.val),
            ("construction_release", v(false)),
            ("instances", instances),
          ]),
        ),
      ])
      request
    })
    |> ignore
  } else if truthy(v(same(type_value, v("reference")))) {
    expect(
      then_value(
        call(global_value("Array"), "isArray", [prop(raw_value, "instances")]),
        () => v(scalar(prop(raw_value, "instances"), "length") <= 16.0),
      ),
      v("Expected a reference layout"),
    )
    |> ignore
    let parts : V = call(prop(raw_value, "instances"), "map", [
      v(fn(item : V) -> V {
        return obj([("part", prop(item, "id")), ("reference", item)])
      }),
    ])
    let instances : V = call(prop(raw_value, "instances"), "map", [
      v(fn(item : V) -> V {
        let group_4834 : V = coalesce(
          opt(prop(item, "transform"), "translation_mm"),
          () => sequence([v(0), v(0), v(0)]),
        )
        let x : V = opt(group_4834, "0")
        let y : V = opt(group_4834, "1")
        let z : V = opt(group_4834, "2")
        return obj([
          ("part", prop(item, "id")),
          (
            "frame",
            merge([
              obj([]),
              invoke(frame.val, []),
              obj([("origin", obj([("x", x), ("y", y), ("z", z)]))]),
            ]),
          ),
        ])
      }),
    ])
    ({
      request = obj([
        ("project", prop(raw_value, "name")),
        ("units", v("mm")),
        ("parts", parts),
        ("envelopes", sequence([])),
        (
          "assembly",
          obj([
            ("schema", k_assembly.val),
            ("construction_release", v(false)),
            ("instances", instances),
          ]),
        ),
      ])
      request
    })
    |> ignore
  } else if truthy(v(!same(type_value, v("batch")))) {
    let part : V = if truthy(v(same(type_value, v("profile")))) {
      prop(raw_value, "name")
    } else {
      prop(raw_value, "part")
    }
    if truthy(v(same(type_value, v("recipe")))) {
      expect(
        v(same(prop(raw_value, "units"), v("mm"))),
        v("Native recipes require millimetres."),
      )
      |> ignore
    }
    ({
      request = obj([
        ("schema", k_batch.val),
        ("project", part),
        ("units", v("mm")),
        (
          "parts",
          sequence([
            obj([
              ("part", part),
              ("shape", prop(raw_value, "shape")),
              ("quantity", v(1)),
              ("density_kg_per_mm3", v(1)),
            ]),
          ]),
        ),
        ("envelopes", sequence([])),
        (
          "assembly",
          obj([
            ("schema", k_assembly.val),
            ("construction_release", v(false)),
            (
              "instances",
              sequence([obj([("part", part), ("frame", invoke(frame.val, []))])]),
            ),
          ]),
        ),
      ])
      request
    })
    |> ignore
  }
  expect(
    then_value(
      then_value(
        then_value(
          then_value(
            then_value(
              then_value(
                then_value(v(same(prop(request, "units"), v("mm"))), () => {
                  v(
                    same(
                      opt(prop(request, "assembly"), "schema"),
                      k_assembly.val,
                    ),
                  )
                }),
                () => {
                  v(
                    same(
                      prop(prop(request, "assembly"), "construction_release"),
                      v(false),
                    ),
                  )
                },
              ),
              () => {
                call(global_value("Array"), "isArray", [prop(request, "parts")])
              },
            ),
            () => {
              call(global_value("Array"), "isArray", [
                prop(request, "envelopes"),
              ])
            },
          ),
          () => {
            call(global_value("Array"), "isArray", [
              prop(prop(request, "assembly"), "instances"),
            ])
          },
        ),
        () => {
          fallback(
            v(same(text, prop(prop(api_bindings, "dependency_0"), "EMPTY"))),
            () => {
              v(
                scalar(prop(prop(request, "assembly"), "instances"), "length") >
                0.0,
              )
            },
          )
        },
      ),
      () => {
        v(
          scalar(prop(prop(request, "assembly"), "instances"), "length") <=
          4096.0,
        )
      },
    ),
    v("Invalid digital assembly or units"),
  )
  |> ignore
  let ids : V = call(prop(prop(request, "assembly"), "instances"), "map", [
    v(fn(__value : V, i : V) -> V { return combine(v("i"), combine(i, v(1))) }),
  ])
  return merge([
    obj([("type", type_value), ("request", request)]),
    if truthy(
        fallback(v(same(type_value, v("building"))), () => {
          v(same(type_value, v("scene")))
        }),
      ) {
      obj([("nativeSource", raw_value)])
    } else {
      obj([])
    },
    obj([
      (
        "profile",
        if truthy(v(same(type_value, v("profile")))) {
          raw_value
        } else {
          absent
        },
      ),
      ("ids", ids),
    ]),
    if truthy(v(same(type_value, v("scene")))) {
      obj([("serial", prop(ids, "length")), ("detached", sequence([]))])
    } else {
      obj([])
    },
    obj([
      ("sourceHash", source_hash),
      ("checks", sequence([])),
      ("roles", obj([])),
      ("datums", obj([])),
      ("features", sequence([])),
      ("decisions", sequence([])),
      ("balances", sequence([])),
    ]),
  ])
}

///|
fn definitions(state : V) -> V {
  return make(global_value("Map"), [
    call(
      sequence(
        spread([
          v(
            call(global_value("Array"), "from", [
              prop(prop(state, "request"), "parts"),
            ]),
          ),
          v(
            call(global_value("Array"), "from", [
              prop(prop(state, "request"), "envelopes"),
            ]),
          ),
        ]).cast(),
      ),
      "map",
      [v(fn(p : V) -> V { return sequence([prop(p, "part"), p]) })],
    ),
  ])
}

///|
fn occurrence(state : V, id : V) -> V {
  let i : V = call(prop(state, "ids"), "indexOf", [id])
  expect(v(number(i) >= 0.0), v("Missing occurrence. Select it again."))
  |> ignore
  return lookup(prop(prop(prop(state, "request"), "assembly"), "instances"), i)
}

///|
let fields : Ref[V] = Ref(undef())

///|
fn parameters(state : V, definition : V) -> V {
  if truthy(prop(definition, "geometry")) &&
    !truthy(prop(definition, "featureTree")) {
    return sequence([])
  }
  if truthy(v(same(prop(state, "type"), v("reference")))) {
    return sequence([])
  }
  let out_value : V = sequence([])
  fn add(object_value : V, key : V, label : V) -> V {
    if truthy(
        call(global_value("Number"), "isFinite", [lookup(object_value, key)]),
      ) {
      call(out_value, "push", [
        obj([
          ("label", label),
          ("value", lookup(object_value, key)),
          (
            "set",
            v(fn(v_value : V) -> V {
              put(object_value, string(key), v_value) |> ignore
              undef()
            }),
          ),
        ]),
      ])
      |> ignore
    }
    undef()
  }
  fn vector(v_value : V, label : V) -> V {
    for k in entries(sequence([v("x"), v("y"), v("z")])) {
      add(
        v_value,
        k,
        combine(combine(label, v(" ")), call(k, "toUpperCase", [])),
      )
      |> ignore
    }
    undef()
  }
  fn shape(s : V, label : V, arg_2 : V) -> V {
    let depth : V = default_value(arg_2, () => v(0))
    expect(
      then_value(v(number(depth) <= 64.0), () => {
        call(global_value("Array"), "isArray", [s])
      }),
      v("Invalid shape"),
    )
    |> ignore
    let op : V = lookup(s, v(0))
    if truthy(v(same(op, v("Cut")))) {
      shape(
        lookup(s, v(1)),
        combine(label, v("Base · ")),
        combine(depth, v(1)),
      )
      |> ignore
      call(lookup(s, v(2)), "forEach", [
        v(fn(child : V, i : V) -> V {
          return shape(
            child,
            combine(
              combine(combine(label, v("Cut ")), combine(i, v(1))),
              v(" · "),
            ),
            combine(depth, v(1)),
          )
        }),
      ])
      |> ignore
    } else if truthy(v(same(op, v("Join")))) {
      call(lookup(s, v(1)), "forEach", [
        v(fn(child : V, i : V) -> V {
          return shape(
            child,
            combine(
              combine(combine(label, v("Join ")), combine(i, v(1))),
              v(" · "),
            ),
            combine(depth, v(1)),
          )
        }),
      ])
      |> ignore
    } else if truthy(
        then_value(v(same(prop(state, "type"), v("scene"))), () => {
          v(same(op, v("Move")))
        }),
      ) {
      vector(lookup(s, v(1)), combine(label, v("Local"))) |> ignore
      shape(lookup(s, v(2)), label, combine(depth, v(1))) |> ignore
    } else if truthy(
        then_value(v(same(prop(state, "type"), v("scene"))), () => {
          v(same(op, v("Loft")))
        }),
      ) {
      for i in entries(sequence([v(1), v(2)])) {
        call(lookup(s, i), "forEach", [
          v(fn(p : V, k : V) -> V {
            return vector(
              p,
              combine(
                combine(
                  combine(
                    label,
                    if truthy(v(same(i, v(1)))) {
                      v("Lower")
                    } else {
                      v("Upper")
                    },
                  ),
                  v(" "),
                ),
                combine(k, v(1)),
              ),
            )
          }),
        ])
        |> ignore
      }
    } else if truthy(v(same(op, v("Transform")))) {
      vector(prop(lookup(s, v(1)), "origin"), combine(label, v("Local")))
      |> ignore
      shape(lookup(s, v(2)), label, combine(depth, v(1))) |> ignore
    } else if truthy(call(global_value("Object"), "hasOwn", [fields.val, op])) {
      call(lookup(fields.val, op), "forEach", [
        v(fn(field : V, i : V) -> V {
          let value : V = lookup(s, combine(i, v(1)))
          let name : V = combine(combine(combine(label, op), v(" · ")), field)
          if truthy(v(same(field, v("Points")))) {
            call(value, "forEach", [
              v(fn(p : V, k : V) -> V {
                return vector(
                  p,
                  combine(combine(name, v(" ")), combine(k, v(1))),
                )
              }),
            ])
            |> ignore
          } else if truthy(v(same(v(type_name(value)), v("object")))) {
            vector(value, name) |> ignore
          } else {
            add(s, combine(i, v(1)), name) |> ignore
          }
          undef()
        }),
      ])
      |> ignore
    }
    undef()
  }
  if truthy(v(same(prop(state, "type"), v("building")))) {
    for
      element_9211 in entries(
        sequence([
          sequence([v("widthMm"), v("Width")]),
          sequence([v("depthMm"), v("Depth")]),
          sequence([v("radiusMm"), v("Radius")]),
          sequence([v("heightMm"), v("Height")]),
          sequence([v("sides"), v("Facets")]),
        ]),
      ) {
      let group_9211 : V = element_9211
      let key : V = opt(group_9211, "0")
      let label : V = opt(group_9211, "1")
      add(prop(definition, "shape"), key, label) |> ignore
    }
  } else if truthy(prop(state, "profile")) {
    add(
      prop(state, "profile"),
      v("height"),
      combine(
        combine(v("Height ("), prop(prop(state, "profile"), "units")),
        v(")"),
      ),
    )
    |> ignore
    for key in entries(sequence([v("vertices"), v("cutout")])) {
      optional_method(lookup(prop(state, "profile"), key), "forEach", [
        v(fn(v_value : V, i : V) -> V {
          for k = v(0); truthy(v(number(k) < 2.0)); k = v(number(k) + 1.0) {
            add(
              v_value,
              k,
              combine(
                combine(combine(combine(key, v(" ")), combine(i, v(1))), v(" ")),
                lookup(v("XY"), k),
              ),
            )
            |> ignore
          }
          undef()
        }),
      ])
      |> ignore
    }
  } else {
    let root = if same(prop(state, "type"), v("scene")) &&
      truthy(prop(definition, "featureTree")) {
      prop(prop(definition, "featureTree"), "base")
    } else {
      prop(definition, "shape")
    }
    shape(root, v(""), undef()) |> ignore
  }
  return out_value
}

///|
let valid_label : Ref[V] = Ref(undef())

///|
let legacy : Ref[V] = Ref(undef())

///|
fn apply_value(state : V, action : V) -> V {
  let op = string(prop(action, "kind"))
  let guided = prop(state, "guided")
  if op == "guideEdit" {
    keys(action, sequence([v("kind"), v("edit")])) |> ignore
    let ops = prop(api_bindings, "dependency_2")
    let (source, selected) = if truthy(guided) {
      (prop(guided, "document"), prop(guided, "selected"))
    } else {
      expect(
        invoke(prop(ops, "canGuide"), [state]),
        v("Open the native through loft to attach a guide"),
      )
      |> ignore
      (prop(state, "nativeSource"), v(""))
    }
    let next = invoke(prop(ops, "guideView"), [
      source,
      selected,
      prop(action, "edit"),
    ])
    let updated = from_source(
      prop(next, "scene"),
      prop(state, "sourceHash"),
      undef(),
    )
    for name in ["request", "nativeSource"] {
      put(state, name, prop(updated, name)) |> ignore
    }
    put(state, "guided", next) |> ignore
    return undef()
  }
  if truthy(guided) &&
    !(op is ("measure" | "retire" | "role" | "decision" | "datum" | "feature")) {
    return @host.throw_value(
      invoke(global_value("Error"), [
        invoke(prop(prop(api_bindings, "dependency_2"), "guideHint"), []),
      ]),
    )
  }
  if op == "designPlan" {
    let changes = invoke(
      prop(prop(api_bindings, "dependency_2"), "expandDesign"),
      [state, action],
    )
    for change in entries(changes) {
      apply_value(state, change) |> ignore
    }
    return undef()
  }
  if op == "mate" {
    return invoke(prop(prop(api_bindings, "dependency_2"), "applyMate"), [
      state, action,
    ])
  }
  if op == "geometry" || op == "assembly" || op == "memberFeatures" {
    if op == "memberFeatures" {
      let fields = sequence([v("kind"), v("id"), v("tree"), v("root")])
      if truthy(prop(action, "intent")) {
        call(fields, "push", [v("intent")]) |> ignore
        invoke(prop(prop(api_bindings, "dependency_2"), "validateIntent"), [
          prop(action, "intent"),
        ])
        |> ignore
      }
      keys(action, fields) |> ignore
    }
    expect(v(same(prop(state, "type"), v("scene"))), v("Native scenes only"))
    |> ignore
    return invoke(
      prop(
        prop(api_bindings, "dependency_2"),
        if op == "geometry" {
          "applyGeometry"
        } else {
          "applyAssembly"
        },
      ),
      [
        state,
        action,
        v(fn(stock : V, role : V) -> V {
          invoke(prop(prop(api_bindings, "dependency_0"), "mutateObjects"), [
            state,
            stock,
            obj([
              ("expect", v(expect)),
              ("keys", v(keys)),
              ("frame", frame.val),
              ("role", role),
            ]),
          ])
        }),
        v(fn(id : V) -> V {
          let item = occurrence(state, id)
          let def = call(definitions(state), "get", [prop(item, "part")])
          obj([("def", def), ("frame", prop(item, "frame"))])
        }),
      ],
    )
  }
  if op
    is ("removeObject"
    | "parameter"
    | "move"
    | "featureTree"
    | "assistedFeatures") {
    if truthy(@host.get(state, "mates.length")) {
      invoke(prop(prop(api_bindings, "dependency_2"), "checkMateEdit"), [
        state, action,
      ])
      |> ignore
    }
    let item = occurrence(state, prop(action, "id"))
    let def = call(definitions(state), "get", [prop(item, "part")])
    if truthy(opt(def, "assemblyLink")) {
      return throw_value(
        invoke(global_value("Error"), [
          if @host.text(global_value("navigator"), "language").has_prefix("zh") {
            v("请用“装配”修改共享尺寸或解除联动。")
          } else {
            v("Use Assembly to change shared dimensions or unlink the parts.")
          },
        ]),
      )
    }
  }
  if truthy(
      invoke(prop(prop(api_bindings, "dependency_0"), "structural"), [action]),
    ) {
    return invoke(prop(prop(api_bindings, "dependency_0"), "mutateObjects"), [
      state,
      action,
      obj([("expect", v(expect)), ("keys", v(keys)), ("frame", frame.val)]),
    ])
  }
  let id : V = opt(action, "id")
  let item : V = occurrence(state, id)
  let def : V = call(definitions(state), "get", [prop(item, "part")])
  expect(def, v("Missing definition")) |> ignore
  let value : V = prop(action, "value")
  let assisted = same(prop(action, "kind"), v("assistedFeatures"))
  if assisted || same(prop(action, "kind"), v("featureTree")) {
    if assisted {
      keys(action, sequence([v("kind"), v("id"), v("tree"), v("intent")]))
      |> ignore
      invoke(prop(prop(api_bindings, "dependency_2"), "validateIntent"), [
        prop(action, "intent"),
      ])
      |> ignore
    } else {
      keys(action, sequence([v("kind"), v("id"), v("tree")])) |> ignore
    }
    expect(
      v(same(prop(state, "type"), v("scene"))),
      v("Select a native scene part"),
    )
    |> ignore
    let root = coalesce(opt(prop(def, "featureTree"), "base"), () => {
      prop(def, "shape")
    })
    let tree = invoke(global_value("structuredClone"), [prop(action, "tree")])
    expect(
      v(same(lookup(root, v(0)), lookup(prop(tree, "base"), v(0)))),
      v("Stock type changed"),
    )
    |> ignore
    let solid = invoke(prop(prop(api_bindings, "dependency_2"), "rebuild"), [
      def, tree,
    ])
    if truthy(prop(def, "needsRebuild")) {
      put(def, "needsRebuild", v(false)) |> ignore
      call(global_value("Reflect"), "deleteProperty", [def, v("beforeResize")])
      |> ignore
    }
    put(def, "featureTree", tree) |> ignore
    put(def, "shape", solid) |> ignore
    call(global_value("Reflect"), "deleteProperty", [prop(state, "datums"), id])
    |> ignore
    return undef()
  }
  if truthy(
      fallback(v(same(prop(action, "kind"), v("balance"))), () => {
        v(same(prop(action, "kind"), v("removeBalance")))
      }),
    ) {
    let remove : V = v(same(prop(action, "kind"), v("removeBalance")))
    keys(
      action,
      sequence(
        spread([
          sequence([v("kind")]),
          sequence([v("id")]),
          sequence([v("other")]),
          sequence([v("middle")]),
          sequence([v("axis")]),
          v(
            call(global_value("Array"), "from", [
              if truthy(remove) {
                sequence([])
              } else {
                sequence([v("tolerance")])
              },
            ]),
          ),
        ]).cast(),
      ),
    )
    |> ignore
    let group_10549 : V = action
    let middle : V = prop(group_10549, "middle")
    let other : V = prop(group_10549, "other")
    let axis : V = prop(group_10549, "axis")
    let tolerance : V = prop(group_10549, "tolerance")
    occurrence(state, middle) |> ignore
    occurrence(state, other) |> ignore
    expect(
      then_value(
        v(
          same(
            prop(
              make(global_value("Set"), [sequence([id, middle, other])]),
              "size",
            ),
            v(3),
          ),
        ),
        () => call(sequence([v("x"), v("y"), v("z")]), "includes", [axis]),
      ),
      v("Select three distinct occurrences on a world axis"),
    )
    |> ignore
    let index : V = call(prop(state, "balances"), "findIndex", [
      v(fn(b : V) -> V {
        return v(
          same(invoke(balance_key.val, [b]), invoke(balance_key.val, [action])),
        )
      }),
    ])
    if truthy(remove) {
      expect(v(!same(index, v(-1.0))), v("Unknown balance")) |> ignore
    }
    if truthy(v(!same(index, v(-1.0)))) {
      call(prop(state, "balances"), "splice", [index, v(1)]) |> ignore
    }
    if truthy(v(!truthy(remove))) {
      expect(
        fallback(v(same(tolerance, absent)), () => {
          then_value(call(global_value("Number"), "isFinite", [tolerance]), () => {
            v(number(tolerance) >= 0.0)
          })
        }),
        v("Invalid gap difference"),
      )
      |> ignore
      call(prop(state, "balances"), "push", [action]) |> ignore
    }
    return undef()
  }
  if truthy(v(same(prop(action, "kind"), v("decision")))) {
    keys(action, sequence([v("kind"), v("id"), v("value")])) |> ignore
    expect(
      then_value(
        then_value(v(same(v(type_name(value)), v("string"))), () => {
          prop(call(value, "trim", []), "length")
        }),
        () => v(scalar(value, "length") <= 320.0),
      ),
      v("Give a short reason for this choice"),
    )
    |> ignore
    call(prop(state, "decisions"), "push", [value]) |> ignore
    return undef()
  }
  if truthy(v(same(prop(action, "kind"), v("feature")))) {
    keys(action, sequence([v("kind"), v("id"), v("field"), v("value")]))
    |> ignore
    let p : V = lookup(parameters(state, def), prop(action, "field"))
    expect(
      then_value(
        then_value(
          call(global_value("Number"), "isInteger", [prop(action, "field")]),
          () => p,
        ),
        () => {
          fallback(v(same(value, v(""))), () => invoke(valid_label.val, [value]))
        },
      ),
      v("Select a scalar and supply a short name"),
    )
    |> ignore
    put(
      state,
      "features",
      call(prop(state, "features"), "filter", [
        v(fn(f : V) -> V {
          return fallback(v(!same(prop(f, "part"), prop(def, "part"))), () => {
            v(!same(prop(f, "field"), prop(action, "field")))
          })
        }),
      ]),
    )
    |> ignore
    if truthy(value) {
      expect(
        v(
          !truthy(
            call(prop(state, "features"), "some", [
              v(fn(f : V) -> V {
                return then_value(v(same(prop(f, "part"), prop(def, "part"))), () => {
                  v(same(prop(f, "name"), value))
                })
              }),
            ]),
          ),
        ),
        v("Choose a unique name for this definition"),
      )
      |> ignore
      call(prop(state, "features"), "push", [
        obj([
          ("part", prop(def, "part")),
          ("field", prop(action, "field")),
          ("label", prop(p, "label")),
          ("name", value),
          (
            "unit",
            if truthy(call(prop(p, "label"), "endsWith", [v("Facets")])) {
              v("count")
            } else {
              coalesce(opt(prop(state, "profile"), "units"), () => v("mm"))
            },
          ),
        ]),
      ])
      |> ignore
    }
    return undef()
  }
  if truthy(v(same(prop(action, "kind"), v("variant")))) {
    keys(action, sequence([v("kind"), v("id"), v("value")])) |> ignore
    let parts : V = prop(prop(state, "request"), "parts")
    expect(
      then_value(
        then_value(
          then_value(
            then_value(v(same(prop(state, "type"), v("batch"))), () => {
              call(parts, "includes", [def])
            }),
            () => v(scalar(parts, "length") < 512.0),
          ),
          () => v(number(prop(def, "quantity")) > 1.0),
        ),
        () => {
          v(
            scalar(
              call(
                prop(prop(prop(state, "request"), "assembly"), "instances"),
                "filter",
                [
                  v(fn(i : V) -> V {
                    return v(same(prop(i, "part"), prop(def, "part")))
                  }),
                ],
              ),
              "length",
            ) >
            1.0,
          )
        },
      ),
      v("A local variant needs a repeated part with spare inventory"),
    )
    |> ignore
    expect(
      then_value(
        then_value(v(same(v(type_name(value)), v("string"))), () => {
          call(
            make(global_value("RegExp"), [v("^[a-zA-Z0-9_-]{1,64}$"), v("")]),
            "test",
            [value],
          )
        }),
        () => v(!truthy(call(definitions(state), "has", [value]))),
      ),
      v("Choose a new part identifier"),
    )
    |> ignore
    call(parts, "push", [
      merge([
        obj([]),
        invoke(global_value("structuredClone"), [def]),
        obj([("part", value), ("quantity", v(1))]),
      ]),
    ])
    |> ignore
    ({
      let prior = prop(def, "quantity")
      put(def, "quantity", v(number(prop(def, "quantity")) - number(v(1))))
      |> ignore
      prior
    })
    |> ignore
    put(item, "part", value) |> ignore
    call(
      prop(state, "features"),
      "push",
      spread([
        v(
          call(global_value("Array"), "from", [
            call(
              call(prop(state, "features"), "filter", [
                v(fn(f : V) -> V {
                  return v(same(prop(f, "part"), prop(def, "part")))
                }),
              ]),
              "map",
              [
                v(fn(f : V) -> V {
                  return merge([obj([]), f, obj([("part", value)])])
                }),
              ],
            ),
          ]),
        ),
      ]).cast(),
    )
    |> ignore
    return undef()
  }
  if truthy(v(same(prop(action, "kind"), v("role")))) {
    keys(action, sequence([v("kind"), v("id"), v("value")])) |> ignore
    expect(
      call(
        sequence([
          v("model"),
          v("outline"),
          v("section"),
          v("envelope"),
          v("unspecified"),
        ]),
        "includes",
        [value],
      ),
      v("Invalid representation role"),
    )
    |> ignore
    put(prop(state, "roles"), string(id), value) |> ignore
    return undef()
  }
  if truthy(
      fallback(v(same(prop(action, "kind"), v("datum"))), () => {
        v(same(prop(action, "kind"), v("axisGap")))
      }),
    ) {
    let group_13587 : V = action
    let axis : V = prop(group_13587, "axis")
    let name : V = prop(group_13587, "name")
    expect(
      then_value(call(sequence([v("x"), v("y"), v("z")]), "includes", [axis]), () => {
        invoke(valid_label.val, [name])
      }),
      v("Name the datum or gap and select an axis"),
    )
    |> ignore
    if truthy(v(same(prop(action, "kind"), v("datum")))) {
      keys(
        action,
        sequence([
          v("kind"),
          v("id"),
          v("name"),
          v("axis"),
          v("level"),
          v("extent"),
        ]),
      )
      |> ignore
      expect(
        then_value(
          invoke(prop(prop(api_bindings, "dependency_1"), "rectangle"), [
            prop(action, "extent"),
          ]),
          () => {
            call(global_value("Number"), "isFinite", [prop(action, "level")])
          },
        ),
        v("Enter a valid plane and coverage rectangle"),
      )
      |> ignore
      put(
        prop(state, "datums"),
        string(id),
        coalesce(lookup(prop(state, "datums"), id), () => obj([])),
      )
      |> ignore
      put(
        lookup(prop(state, "datums"), id),
        string(axis),
        obj([
          ("name", name),
          ("level", prop(action, "level")),
          ("extent", prop(action, "extent")),
          (
            "origin",
            merge([obj([]), prop(prop(item, "frame"), "origin"), obj([])]),
          ),
        ]),
      )
      |> ignore
    } else {
      keys(
        action,
        sequence([
          v("kind"),
          v("id"),
          v("other"),
          v("name"),
          v("basis"),
          v("axis"),
          v("footprint"),
          v("purpose"),
          v("minimum"),
        ]),
      )
      |> ignore
      occurrence(state, prop(action, "other")) |> ignore
      expect(
        then_value(
          then_value(
            then_value(
              then_value(
                then_value(v(!same(id, prop(action, "other"))), () => {
                  call(sequence([v("boxes"), v("nominal")]), "includes", [
                    prop(action, "basis"),
                  ])
                }),
                () => v(same(prop(action, "purpose"), v("clearance"))),
              ),
              () => {
                invoke(prop(prop(api_bindings, "dependency_1"), "rectangle"), [
                  prop(action, "footprint"),
                ])
              },
            ),
            () => {
              call(global_value("Number"), "isFinite", [prop(action, "minimum")])
            },
          ),
          () => v(number(prop(action, "minimum")) >= 0.0),
        ),
        v("Invalid directional goal or footprint"),
      )
      |> ignore
      put(
        state,
        "checks",
        call(prop(state, "checks"), "filter", [
          v(fn(c : V) -> V { return v(!same(check_key(c), check_key(action))) }),
        ]),
      )
      |> ignore
      call(prop(state, "checks"), "push", [action]) |> ignore
    }
    return undef()
  }
  if truthy(v(same(prop(action, "kind"), v("retire")))) {
    keys(action, sequence([v("kind"), v("id"), v("other")])) |> ignore
    let i : V = call(prop(state, "checks"), "findIndex", [
      v(fn(c : V) -> V {
        return then_value(
          then_value(invoke(surface.val, [c]), () => v(same(prop(c, "id"), id))),
          () => v(same(prop(c, "other"), prop(action, "other"))),
        )
      }),
    ])
    expect(v(number(i) >= 0.0), v("Unknown goal")) |> ignore
    call(prop(state, "checks"), "splice", [i, v(1)]) |> ignore
    return undef()
  }
  if truthy(invoke(surface.val, [action])) {
    let range : V = v(same(prop(action, "kind"), v("range")))
    keys(
      action,
      sequence(
        spread([
          sequence([v("kind")]),
          sequence([v("id")]),
          sequence([v("other")]),
          sequence([v("purpose")]),
          sequence([v("minimum")]),
          v(
            call(global_value("Array"), "from", [
              if truthy(range) {
                sequence([v("maximum"), v("preferred")])
              } else {
                sequence([])
              },
            ]),
          ),
        ]).cast(),
      ),
    )
    |> ignore
    if truthy(range) {
      expect(
        then_value(
          then_value(
            then_value(v(same(prop(action, "purpose"), v("clearance"))), () => {
              call(global_value("Number"), "isFinite", [prop(action, "maximum")])
            }),
            () => {
              v(
                number(prop(action, "maximum")) >=
                number(prop(action, "minimum")),
              )
            },
          ),
          () => {
            fallback(v(same(prop(action, "preferred"), absent)), () => {
              then_value(
                then_value(
                  call(global_value("Number"), "isFinite", [
                    prop(action, "preferred"),
                  ]),
                  () => {
                    v(
                      number(prop(action, "preferred")) >=
                      number(prop(action, "minimum")),
                    )
                  },
                ),
                () => {
                  v(
                    number(prop(action, "preferred")) <=
                    number(prop(action, "maximum")),
                  )
                },
              )
            })
          },
        ),
        v("Expected a valid interval and a preference within it"),
      )
      |> ignore
    }
    occurrence(state, prop(action, "other")) |> ignore
    expect(
      then_value(
        then_value(
          then_value(v(!same(id, prop(action, "other"))), () => {
            call(
              sequence([v("observe"), v("clearance"), v("contact")]),
              "includes",
              [prop(action, "purpose")],
            )
          }),
          () => {
            call(global_value("Number"), "isFinite", [prop(action, "minimum")])
          },
        ),
        () => v(number(prop(action, "minimum")) >= 0.0),
      ),
      v("Invalid inspection intent"),
    )
    |> ignore
    put(
      state,
      "checks",
      call(prop(state, "checks"), "filter", [
        v(fn(c : V) -> V {
          return fallback(
            fallback(v(!truthy(invoke(surface.val, [c]))), () => {
              v(!same(prop(c, "id"), id))
            }),
            () => v(!same(prop(c, "other"), prop(action, "other"))),
          )
        }),
      ]),
    )
    |> ignore
    call(prop(state, "checks"), "push", [action]) |> ignore
    return undef()
  }
  keys(action, sequence([v("kind"), v("id"), v("value"), v("field")])) |> ignore
  let field : V = prop(action, "field")
  if truthy(v(same(prop(action, "kind"), v("reorder")))) {
    expect(
      then_value(
        then_value(
          then_value(v(same(field, v("position"))), () => {
            call(global_value("Number"), "isInteger", [value])
          }),
          () => v(number(value) >= 0.0),
        ),
        () => v(number(value) < scalar(prop(state, "ids"), "length")),
      ),
      undef(),
    )
    |> ignore
    let index : V = call(prop(state, "ids"), "indexOf", [id])
    for
      list in entries(
        sequence([
          prop(prop(prop(state, "request"), "assembly"), "instances"),
          prop(state, "ids"),
        ]),
      ) {
      call(list, "splice", [
        value,
        v(0),
        lookup(call(list, "splice", [index, v(1)]), v(0)),
      ])
      |> ignore
    }
    return undef()
  }
  expect(
    call(global_value("Number"), "isFinite", [value]),
    v("Expected a finite number"),
  )
  |> ignore
  let variant_code = prop(action, "kind")
  if same(variant_code, v("move")) {
    expect(
      then_value(
        call(sequence([v("x"), v("y"), v("z")]), "includes", [field]),
        () => {
          v(
            number(call(global_value("Math"), "abs", [value])) <=
            number(
              if truthy(v(same(prop(state, "type"), v("reference")))) {
                v(1000000000.0)
              } else if truthy(v(same(prop(state, "type"), v("building")))) {
                v(1000000)
              } else if truthy(v(same(prop(state, "type"), v("scene")))) {
                v(2000000)
              } else {
                v(10000)
              },
            ),
          )
        },
      ),
      v("Offset outside the model range"),
    )
    |> ignore
    put(prop(prop(item, "frame"), "origin"), string(field), value) |> ignore
  } else if same(variant_code, v("parameter")) {
    let p : V = parameters(state, def)
    expect(
      then_value(
        then_value(call(global_value("Number"), "isInteger", [field]), () => {
          v(number(field) >= 0.0)
        }),
        () => v(number(field) < scalar(p, "length")),
      ),
      v("Unknown parameter"),
    )
    |> ignore
    if truthy(v(!same(value, prop(lookup(p, field), "value")))) {
      for key in entries(prop(state, "ids")) {
        if truthy(
            v(same(prop(occurrence(state, key), "part"), prop(item, "part"))),
          ) {
          call(global_value("Reflect"), "deleteProperty", [
            prop(state, "datums"),
            v(string(key)),
          ])
          |> ignore
        }
      }
    }
    if truthy(@host.get(def, "featureTree.rules")) &&
      !truthy(prop(def, "needsRebuild")) {
      put(
        def,
        "beforeResize",
        invoke(global_value("structuredClone"), [prop(def, "featureTree")]),
      )
      |> ignore
    }
    call(lookup(p, field), "set", [value]) |> ignore
    if same(prop(state, "type"), v("scene")) && truthy(prop(def, "featureTree")) {
      put(def, "needsRebuild", v(true)) |> ignore
    }
  } else if same(variant_code, v("inventory")) {
    expect(
      then_value(v(same(prop(state, "type"), v("batch"))), () => {
        call(prop(prop(state, "request"), "parts"), "includes", [def])
      }),
      undef(),
    )
    |> ignore
    expect(
      fallback(
        then_value(
          then_value(
            then_value(v(same(field, v("quantity"))), () => {
              call(global_value("Number"), "isInteger", [value])
            }),
            () => v(number(value) > 0.0),
          ),
          () => v(number(value) <= 100000.0),
        ),
        () => {
          then_value(
            then_value(v(same(field, v("density_kg_per_mm3"))), () => {
              v(number(value) > 0.0)
            }),
            () => v(number(value) <= 1.0),
          )
        },
      ),
      v("Invalid quantity or density"),
    )
    |> ignore
    put(def, string(field), value) |> ignore
  } else {
    return throw_value(
      invoke(global_value("Error"), [v("Unsupported design change")]),
    )
  }
  undef()
}

///|
fn impacts(before : V, after : V) -> V {
  let result_value : V = sequence([])
  let previous : V = definitions(before)
  for element_18156 in entries(definitions(after)) {
    let group_18156 : V = element_18156
    let name : V = opt(group_18156, "0")
    let d : V = opt(group_18156, "1")
    let old : V = call(previous, "get", [name])
    let ids : V = call(prop(after, "ids"), "filter", [
      v(fn(__value : V, i : V) -> V {
        return v(
          same(
            prop(
              lookup(
                prop(prop(prop(after, "request"), "assembly"), "instances"),
                i,
              ),
              "part",
            ),
            name,
          ),
        )
      }),
    ])
    if truthy(v(!truthy(old))) {
      call(result_value, "push", [
        obj([
          ("part", name),
          ("ids", ids),
          (
            "change",
            if truthy(v(same(prop(after, "type"), v("scene")))) {
              v("added")
            } else {
              v("variant")
            },
          ),
          (
            "recheck",
            sequence([v("inventory"), v("assembly"), v("surface checks")]),
          ),
        ]),
      ])
      |> ignore
      continue
    }
    if truthy(
        v(
          !same(
            call(global_value("JSON"), "stringify", [
              fallback(prop(before, "profile"), () => prop(old, "shape")),
            ]),
            call(global_value("JSON"), "stringify", [
              fallback(prop(after, "profile"), () => prop(d, "shape")),
            ]),
          ),
        ),
      ) {
      call(result_value, "push", [
        obj([
          ("part", name),
          ("ids", ids),
          ("change", v("shape")),
          (
            "recheck",
            sequence([
              v("geometry"),
              v("sections"),
              v("assembly"),
              v("surface checks"),
              v("mass"),
            ]),
          ),
        ]),
      ])
      |> ignore
    }
    if truthy(v(!same(prop(old, "quantity"), prop(d, "quantity")))) {
      call(result_value, "push", [
        obj([
          ("part", name),
          ("ids", ids),
          ("change", v("quantity")),
          (
            "recheck",
            sequence([v("inventory"), v("placed count"), v("mass totals")]),
          ),
        ]),
      ])
      |> ignore
    }
    if truthy(
        v(!same(prop(old, "density_kg_per_mm3"), prop(d, "density_kg_per_mm3"))),
      ) {
      call(result_value, "push", [
        obj([
          ("part", name),
          ("ids", ids),
          ("change", v("density")),
          ("recheck", sequence([v("mass"), v("mass totals")])),
        ]),
      ])
      |> ignore
    }
  }
  for element_19242 in entries(call(prop(before, "ids"), "entries", [])) {
    let group_19242 : V = element_19242
    let i : V = opt(group_19242, "0")
    let id : V = opt(group_19242, "1")
    if truthy(v(!truthy(call(prop(after, "ids"), "includes", [id])))) {
      call(result_value, "push", [
        obj([
          (
            "part",
            prop(
              lookup(
                prop(prop(prop(before, "request"), "assembly"), "instances"),
                i,
              ),
              "part",
            ),
          ),
          ("ids", sequence([id])),
          ("change", v("removed")),
          ("recheck", sequence([v("assembly")])),
        ]),
      ])
      |> ignore
    }
  }
  let prior : V = make(global_value("Map"), [
    call(prop(before, "ids"), "map", [
      v(fn(id : V, i : V) -> V {
        return sequence([
          id,
          lookup(
            prop(prop(prop(before, "request"), "assembly"), "instances"),
            i,
          ),
        ])
      }),
    ]),
  ])
  for element_19590 in entries(call(prop(after, "ids"), "entries", [])) {
    let group_19590 : V = element_19590
    let i : V = opt(group_19590, "0")
    let id : V = opt(group_19590, "1")
    let current_value : V = lookup(
      prop(prop(prop(after, "request"), "assembly"), "instances"),
      i,
    )
    if truthy(
        fallback(
          v(
            !same(
              lookup(prop(before, "roles"), id),
              lookup(prop(after, "roles"), id),
            ),
          ),
          () => {
            v(
              !same(
                call(global_value("JSON"), "stringify", [
                  lookup(prop(before, "datums"), id),
                ]),
                call(global_value("JSON"), "stringify", [
                  lookup(prop(after, "datums"), id),
                ]),
              ),
            )
          },
        ),
      ) {
      call(result_value, "push", [
        obj([
          ("part", prop(current_value, "part")),
          ("ids", sequence([id])),
          ("change", v("scope")),
          ("recheck", sequence([v("surface checks")])),
        ]),
      ])
      |> ignore
    }
    if truthy(v(!truthy(call(prior, "has", [id])))) {
      continue
    }
    if truthy(
        v(
          !same(
            call(global_value("JSON"), "stringify", [
              prop(call(prior, "get", [id]), "frame"),
            ]),
            call(global_value("JSON"), "stringify", [
              prop(current_value, "frame"),
            ]),
          ),
        ),
      ) {
      call(result_value, "push", [
        obj([
          ("part", prop(current_value, "part")),
          ("ids", sequence([id])),
          ("change", v("placement")),
          (
            "recheck",
            sequence([v("assembly"), v("sections"), v("surface checks")]),
          ),
        ]),
      ])
      |> ignore
    }
  }
  if truthy(
      v(
        !same(
          call(prop(before, "ids"), "join", []),
          call(prop(after, "ids"), "join", []),
        ),
      ),
    ) {
    call(result_value, "push", [
      obj([
        ("change", v("order")),
        ("ids", sequence([])),
        ("recheck", sequence([v("assembly order")])),
      ]),
    ])
    |> ignore
  }
  return result_value
}

///|
fn proposal(text : V, doc : V, id : V) -> V {
  expect(v(scalar(text, "length") <= 16000.0), v("Proposal is too large"))
  |> ignore
  let input : V = call(global_value("JSON"), "parse", [text])
  keys(input, sequence([v("schema"), v("parent"), v("actions")])) |> ignore
  expect(
    then_value(
      v(same(prop(input, "schema"), v("moonmold.design-proposal.v1"))),
      () => v(same(prop(input, "parent"), prop(prop(doc, "log"), "head"))),
    ),
    v("Stale or unsupported proposal. Supply the current revision."),
  )
  |> ignore
  expect(
    then_value(
      then_value(
        call(global_value("Array"), "isArray", [prop(input, "actions")]),
        () => v(scalar(prop(input, "actions"), "length") > 0.0),
      ),
      () => v(scalar(prop(input, "actions"), "length") <= 24.0),
    ),
    v("Expected 1–24 changes"),
  )
  |> ignore
  let seen : V = make(global_value("Set"), [])
  for action in entries(prop(input, "actions")) {
    keys(action, sequence([v("kind"), v("id"), v("field"), v("value")]))
    |> ignore
    expect(
      then_value(v(same(prop(action, "id"), id)), () => {
        call(
          sequence([v("move"), v("parameter"), v("inventory")]),
          "includes",
          [prop(action, "kind")],
        )
      }),
      v("Select the proposed instance first. Only numeric edits are supported."),
    )
    |> ignore
    let key : V = combine(
      combine(prop(action, "kind"), v(" ")),
      prop(action, "field"),
    )
    expect(v(!truthy(call(seen, "has", [key]))), v("Duplicate parameter"))
    |> ignore
    call(seen, "add", [key]) |> ignore
  }
  return prop(input, "actions")
}

///|
let balance_key : Ref[V] = Ref(undef())

///|
let surface : Ref[V] = Ref(undef())

///|
fn check_key(c : V) -> V {
  return call(
    sequence([
      if truthy(invoke(surface.val, [c])) {
        v("measure")
      } else {
        prop(c, "kind")
      },
      prop(c, "id"),
      prop(c, "other"),
      coalesce(prop(c, "name"), () => v("")),
    ]),
    "join",
    [v("|")],
  )
}

///|
fn affected_checks(state : V, changes : V) -> V {
  let impacted : V = make(global_value("Set"), [
    call(
      call(changes, "filter", [
        v(fn(d : V) -> V {
          return call(prop(d, "recheck"), "includes", [v("surface checks")])
        }),
      ]),
      "flatMap",
      [v(fn(d : V) -> V { return prop(d, "ids") })],
    ),
  ])
  return call(prop(state, "checks"), "filter", [
    v(fn(c : V) -> V {
      return fallback(call(impacted, "has", [prop(c, "id")]), () => {
        call(impacted, "has", [prop(c, "other")])
      })
    }),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  k_design.val = v("moonmold.editable-design.v1")
  k_relations.val = v("moonmold.editable-design.v4")
  k_intent.val = v("moonmold.editable-design.v3")
  k_review.val = v("moonmold.editable-design.v2")
  k_batch.val = v("vectie.moonmold.native-cad.batch.v1")
  k_assembly.val = v("vectie.moonmold.assembly.v1")
  k_recipe.val = v("vectie.moonmold.shape.v1")
  k_scene.val = v("vectie.moonmold.native-scene.v1")
  k_building.val = v("moonmold-building-plan-v1")
  profiles.val = make(global_value("Set"), [
    sequence([
      v("moonmold.reference-profile-extrusion.v1"),
      v("moonmold.reference-profile-extrusion.v2"),
    ]),
  ])
  encoder.val = make(global_value("TextEncoder"), [])
  frame.val = v(fn() -> V {
    return obj([
      ("origin", obj([("x", v(0)), ("y", v(0)), ("z", v(0))])),
      ("x", obj([("x", v(1)), ("y", v(0)), ("z", v(0))])),
      ("y", obj([("x", v(0)), ("y", v(1)), ("z", v(0))])),
      ("z", obj([("x", v(0)), ("y", v(0)), ("z", v(1))])),
    ])
  })
  fields.val = obj([
    ("Box", sequence([v("Width"), v("Depth"), v("Height")])),
    ("Rounded", sequence([v("Width"), v("Depth"), v("Height"), v("Radius")])),
    (
      "Cylinder",
      sequence([v("Base diameter"), v("Top diameter"), v("Height"), v("Facets")]),
    ),
    ("Rod", sequence([v("Start"), v("End"), v("Diameter")])),
    ("Capsule", sequence([v("Start"), v("End"), v("Diameter"), v("Height")])),
    ("Hull", sequence([v("Points"), v("Height")])),
  ])
  valid_label.val = v(fn(v_value : V) -> V {
    return then_value(
      then_value(v(same(v(type_name(v_value)), v("string"))), () => {
        v(scalar(call(v_value, "trim", []), "length") > 0.0)
      }),
      () => v(scalar(v_value, "length") <= 80.0),
    )
  })
  legacy.val = v(fn(a : V) -> V {
    return call(
      sequence([
        v("measure"),
        v("move"),
        v("inventory"),
        v("parameter"),
        v("reorder"),
      ]),
      "includes",
      [prop(a, "kind")],
    )
  })
  balance_key.val = v(fn(c : V) -> V {
    return call(
      sequence([
        prop(c, "id"),
        prop(c, "middle"),
        prop(c, "other"),
        prop(c, "axis"),
      ]),
      "join",
      [v("|")],
    )
  })
  surface.val = v(fn(c : V) -> V {
    return fallback(v(same(prop(c, "kind"), v("measure"))), () => {
      v(same(prop(c, "kind"), v("range")))
    })
  })
  obj([
    ("DESIGN", k_design.val),
    ("RELATIONS", k_relations.val),
    ("INTENT", k_intent.val),
    ("REVIEW", k_review.val),
    ("BATCH", k_batch.val),
    ("ASSEMBLY", k_assembly.val),
    ("RECIPE", k_recipe.val),
    ("SCENE", k_scene.val),
    ("BUILDING", k_building.val),
    ("digest", v(digest)),
    ("expect", v(expect)),
    ("keys", v(keys)),
    ("kind", v(kind)),
    ("initial", v(initial)),
    ("definitions", v(definitions)),
    ("occurrence", v(occurrence)),
    ("parameters", v(parameters)),
    ("legacy", legacy.val),
    ("apply", v(apply_value)),
    (
      "applyPlacements",
      prop(prop(api_bindings, "dependency_2"), "applyPlacements"),
    ),
    (
      "regenerate",
      v(fn(state : V) {
        if same(prop(state, "type"), v("scene")) {
          for def in entries(prop(prop(state, "request"), "parts")) {
            if truthy(prop(def, "needsRebuild")) {
              if truthy(@host.get(def, "featureTree.rules")) {
                let solved = invoke(
                  prop(prop(api_bindings, "dependency_2"), "propagate"),
                  [prop(def, "featureTree"), prop(def, "beforeResize")],
                )
                put(def, "featureTree", solved) |> ignore
                call(global_value("Reflect"), "deleteProperty", [
                  def,
                  v("beforeResize"),
                ])
                |> ignore
              }
              let solid = invoke(
                prop(prop(api_bindings, "dependency_2"), "rebuild"),
                [def, prop(def, "featureTree")],
              )
              put(def, "shape", solid) |> ignore
              put(def, "needsRebuild", v(false)) |> ignore
            }
          }
          invoke(prop(prop(api_bindings, "dependency_2"), "regenerateMates"), [
            state,
          ])
          |> ignore
        }
      }),
    ),
    ("impacts", v(impacts)),
    ("proposal", v(proposal)),
    ("balanceKey", balance_key.val),
    ("surface", surface.val),
    ("checkKey", v(check_key)),
    ("affectedChecks", v(affected_checks)),
  ])
}
