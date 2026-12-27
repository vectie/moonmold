///|
fn design_version(schema : V) -> Int32 {
  for i in 1..<=22 {
    if same(schema, v("moonmold.editable-design.v" + i.to_string())) {
      return i
    }
  }
  0
}

///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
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
  then_value,
  scalar,
}

///|
let k_studio : Ref[V] = Ref(undef())

///|
let k_empty : Ref[V] = Ref(undef())

///|
fn empty_scene() -> V {
  return obj([
    ("schema", v("vectie.moonmold.native-scene.v1")),
    ("units", v("mm")),
    ("coordinate_frame", v("z-up-right-handed")),
    ("objects", sequence([])),
    (
      "views",
      sequence([
        obj([
          ("name", v("render")),
          ("width", v(640)),
          ("height", v(480)),
          ("eye", obj([("x", v(1.2)), ("y", v(-1.5)), ("z", v(0.9))])),
          ("up", obj([("x", v(0)), ("y", v(0)), ("z", v(1))])),
          ("hide", sequence([])),
        ]),
      ]),
    ),
  ])
}

///|
let structural : Ref[V] = Ref(undef())

///|
let next_id_value : Ref[V] = Ref(undef())

///|
fn related(state : V, id : V) -> V {
  return call(
    sequence(
      spread([
        v(call(global_value("Array"), "from", [prop(state, "checks")])),
        v(call(global_value("Array"), "from", [prop(state, "balances")])),
      ]).cast(),
    ),
    "filter",
    [
      v(fn(c : V) -> V {
        return call(
          sequence([prop(c, "id"), prop(c, "middle"), prop(c, "other")]),
          "includes",
          [id],
        )
      }),
    ],
  )
}

///|
fn mutate_objects(s : V, a : V, arg_2 : V) -> V {
  let group_928 : V = arg_2
  let keys : V = prop(group_928, "keys")
  let expect : V = prop(group_928, "expect")
  let frame : V = prop(group_928, "frame")
  invoke(expect, [v(same(prop(s, "type"), v("scene"))), v("Native scenes only")])
  |> ignore
  let group_1015 : V = s
  let ids : V = prop(group_1015, "ids")
  let request : V = prop(group_1015, "request")
  let native_source : V = prop(group_1015, "nativeSource")
  let instances : V = prop(prop(request, "assembly"), "instances")
  let group_1107 : V = native_source
  let objects : V = prop(group_1107, "objects")
  let views : V = prop(group_1107, "views")
  if truthy(v(same(prop(a, "kind"), v("removeObject")))) {
    invoke(keys, [a, sequence([v("kind"), v("id")])]) |> ignore
    let index : V = call(ids, "indexOf", [prop(a, "id")])
    invoke(expect, [v(number(index) >= 0.0), v("Missing occurrence")]) |> ignore
    let group_1299 : V = lookup(instances, index)
    let part : V = prop(group_1299, "part")
    let mut slot : V = v(-1.0)
    call(objects, "splice", [
      call(objects, "findIndex", [
        v(fn(o : V) -> V {
          return then_value(v(!truthy(prop(o, "presentation_only"))), () => {
            v(
              same(
                {
                  slot = combine(slot, v(1))
                  slot
                },
                index,
              ),
            )
          })
        }),
      ]),
      v(1),
    ])
    |> ignore
    for view in entries(views) {
      put(
        view,
        "hide",
        call(prop(view, "hide"), "filter", [
          v(fn(name : V) -> V { return v(!same(name, part)) }),
        ]),
      )
      |> ignore
    }
    call(ids, "splice", [index, v(1)]) |> ignore
    call(instances, "splice", [index, v(1)]) |> ignore
    put(
      request,
      "parts",
      call(prop(request, "parts"), "filter", [
        v(fn(d : V) -> V { return v(!same(prop(d, "part"), part)) }),
      ]),
    )
    |> ignore
    put(
      s,
      "features",
      call(prop(s, "features"), "filter", [
        v(fn(f : V) -> V { return v(!same(prop(f, "part"), part)) }),
      ]),
    )
    |> ignore
    let lost : V = related(s, prop(a, "id"))
    call(
      prop(s, "detached"),
      "push",
      spread([
        v(
          call(global_value("Array"), "from", [
            call(lost, "map", [
              v(fn(rule : V) -> V {
                return obj([
                  ("id", prop(a, "id")),
                  ("part", part),
                  ("rule", rule),
                ])
              }),
            ]),
          ]),
        ),
      ]).cast(),
    )
    |> ignore
    put(
      s,
      "checks",
      call(prop(s, "checks"), "filter", [
        v(fn(c : V) -> V { return v(!truthy(call(lost, "includes", [c]))) }),
      ]),
    )
    |> ignore
    put(
      s,
      "balances",
      call(prop(s, "balances"), "filter", [
        v(fn(c : V) -> V { return v(!truthy(call(lost, "includes", [c]))) }),
      ]),
    )
    |> ignore
    call(global_value("Reflect"), "deleteProperty", [
      prop(s, "datums"),
      v(string(prop(a, "id"))),
    ])
    |> ignore
    call(global_value("Reflect"), "deleteProperty", [
      prop(s, "roles"),
      v(string(prop(a, "id"))),
    ])
    |> ignore
    return undef()
  }
  let profile = same(prop(a, "kind"), v("addProfile")) &&
    same(prop(arg_2, "role"), v("profile"))
  let copy : V = v(same(prop(a, "kind"), v("duplicate")))
  let box : V = v(same(prop(a, "kind"), v("addBox")))
  invoke(keys, [
    a,
    sequence(
      spread([
        sequence([v("kind")]),
        sequence([v("id")]),
        sequence([v("origin")]),
        v(
          call(global_value("Array"), "from", [
            if profile {
              sequence([v("shape")])
            } else if truthy(copy) {
              sequence([v("source")])
            } else if truthy(box) {
              sequence([v("width"), v("depth"), v("height")])
            } else {
              sequence([v("diameter"), v("height")])
            },
          ]),
        ),
      ]).cast(),
    ),
  ])
  |> ignore
  invoke(expect, [
    then_value(v(scalar(objects, "length") < 128.0), () => {
      v(same(prop(a, "id"), invoke(next_id_value.val, [s])))
    }),
    v("Scene limit or stale object identity"),
  ])
  |> ignore
  invoke(keys, [prop(a, "origin"), sequence([v("x"), v("y"), v("z")])])
  |> ignore
  invoke(expect, [
    call(call(global_value("Object"), "values", [prop(a, "origin")]), "every", [
      v(fn(n : V) -> V {
        return then_value(call(global_value("Number"), "isFinite", [n]), () => {
          v(number(call(global_value("Math"), "abs", [n])) <= 2000000.0)
        })
      }),
    ]),
    v("Invalid placement"),
  ])
  |> ignore
  let mut shape : V = undef()
  let mut tree : V = undef()
  let mut material : V = v("porcelain")
  let mut rgb : V = v(9157061)
  let extra = obj([])
  if profile {
    shape = prop(a, "shape")
  } else if truthy(copy) {
    let instance : V = lookup(
      instances,
      call(ids, "indexOf", [prop(a, "source")]),
    )
    invoke(expect, [instance, v("Missing duplicate source")]) |> ignore
    let d : V = call(prop(request, "parts"), "find", [
      v(fn(p : V) -> V {
        return v(same(prop(p, "part"), prop(instance, "part")))
      }),
    ])
    ({
      for k in ["geometry", "geometryBase"] {
        if truthy(prop(d, k)) {
          let value = invoke(global_value("structuredClone"), [prop(d, k)])
          if k == "geometry" {
            // Copy the verified local bindings with their new occurrence.
            // Producer names and references in the source remain unchanged.
            for layer in entries(prop(value, "layers")) {
              if @host.text(layer, "form.0") == "Direct" &&
                @host.text(layer, "form.1.0") is ("Chamfer" | "Fillet") {
                for edge in entries(@host.get(layer, "form.1.2")) {
                  put(edge, "occurrence", prop(a, "id")) |> ignore
                }
              }
              if @host.text(layer, "form.0") == "Direct" &&
                @host.text(layer, "form.1.0") is ("Replace" | "Merge") {
                put(@host.get(layer, "form.1.1"), "occurrence", prop(a, "id"))
                |> ignore
              }
              let links = prop(layer, "links")
              if truthy(links) {
                fn remap(r : V) {
                  if same(
                      @host.get(r, "reference.occurrence"),
                      prop(value, "id"),
                    ) {
                    put(prop(r, "reference"), "occurrence", prop(a, "id"))
                    |> ignore
                  }
                }
                remap(@host.get(links, "profile.1"))
                remap(@host.get(links, "profile.2.0"))
                remap(@host.get(links, "end.1"))
                for drive in entries(prop(links, "drives")) {
                  remap(prop(drive, "source"))
                  remap(@host.get(drive, "measure.1"))
                }
              }
              let key = @host.text(layer, "anchor")
              if key.has_prefix("topo:") {
                let json = global_value("JSON")
                let binding = call(json, "parse", [v(key[5:].to_owned())])
                put(prop(binding, "reference"), "occurrence", prop(a, "id"))
                |> ignore
                put(
                  layer,
                  "anchor",
                  v("topo:" + string(call(json, "stringify", [binding]))),
                )
                |> ignore
              }
            }
            put(value, "id", prop(a, "id")) |> ignore
          }
          put(extra, k, value) |> ignore
        }
      }
      tree = invoke(global_value("structuredClone"), [prop(d, "featureTree")])
      if truthy(prop(d, "assemblyLink")) && truthy(prop(tree, "rules")) {
        let retained = call(prop(tree, "rules"), "filter", [
          v(fn(r : V) -> Bool { !same(lookup(r, v(0)), v("Reference")) }),
        ])
        if scalar(retained, "length") == 0 {
          call(global_value("Reflect"), "deleteProperty", [tree, v("rules")])
          |> ignore
        } else {
          put(tree, "rules", retained) |> ignore
        }
      }
      shape = invoke(global_value("structuredClone"), [prop(d, "shape")])
      shape
    })
    |> ignore
    ({
      let assigned = prop(d, "record")
      ({
        material = prop(assigned, "material")
        material
      })
      |> ignore
      ({
        rgb = prop(assigned, "rgb")
        rgb
      })
      |> ignore
      assigned
    })
    |> ignore
  } else {
    let size : V = if truthy(box) {
      sequence([prop(a, "width"), prop(a, "depth"), prop(a, "height")])
    } else {
      sequence([prop(a, "diameter"), prop(a, "height")])
    }
    invoke(expect, [
      call(size, "every", [
        v(fn(n : V) -> V {
          return then_value(
            then_value(call(global_value("Number"), "isFinite", [n]), () => {
              v(number(n) > 0.0)
            }),
            () => v(number(n) <= 2000000.0),
          )
        }),
      ]),
      v("Positive dimensions required"),
    ])
    |> ignore
    ({
      shape = if truthy(box) {
        sequence(
          spread([
            sequence([v("Box")]),
            v(call(global_value("Array"), "from", [size])),
          ]).cast(),
        )
      } else {
        sequence([
          v("Cylinder"),
          prop(a, "diameter"),
          prop(a, "diameter"),
          prop(a, "height"),
          v(48),
        ])
      }
      shape
    })
    |> ignore
  }
  let base : V = combine(
    combine(
      if truthy(prop(arg_2, "role")) {
        prop(arg_2, "role")
      } else if truthy(copy) {
        v("copy")
      } else if truthy(box) {
        v("box")
      } else {
        v("cylinder")
      },
      v("-"),
    ),
    put(s, "serial", combine(prop(s, "serial"), v(1))),
  )
  let mut part : V = base
  let mut n : V = v(0)
  while truthy(
          call(objects, "some", [
            v(fn(o : V) -> V { return v(same(prop(o, "id"), part)) }),
          ]),
        ) {
    ({
      part = combine(
        combine(base, v("-")),
        {
          n = combine(n, v(1))
          n
        },
      )
      part
    })
    |> ignore
  }
  let record : V = obj([
    ("id", part),
    ("material", material),
    ("rgb", rgb),
    ("presentation_only", v(false)),
    ("shape", shape),
  ])
  call(objects, "push", [record]) |> ignore
  call(prop(request, "parts"), "push", [
    obj([
      ("record", record),
      ("shape", shape),
      ("part", part),
      ("moved", v(true)),
    ]),
  ])
  |> ignore
  merge([call(prop(request, "parts"), "at", [v(-1)]), extra]) |> ignore
  if truthy(tree) {
    put(call(prop(request, "parts"), "at", [v(-1)]), "featureTree", tree)
    |> ignore
  }
  call(ids, "push", [prop(a, "id")]) |> ignore
  call(instances, "push", [
    obj([
      ("part", part),
      (
        "frame",
        merge([
          obj([]),
          if truthy(copy) {
            prop(
              lookup(instances, call(ids, "indexOf", [prop(a, "source")])),
              "frame",
            )
          } else {
            invoke(frame, [])
          },
          obj([("origin", merge([obj([]), prop(a, "origin"), obj([])]))]),
        ]),
      ),
    ]),
  ])
  |> ignore
  if truthy(then_value(copy, () => lookup(prop(s, "roles"), prop(a, "source")))) {
    put(
      prop(s, "roles"),
      string(prop(a, "id")),
      lookup(prop(s, "roles"), prop(a, "source")),
    )
    |> ignore
  }
  undef()
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  k_studio.val = v("moonmold.editable-design.v5")
  k_empty.val = v("{\"schema\":\"moonmold.blank.v1\",\"units\":\"mm\"}")
  structural.val = v(fn(a : V) -> V {
    return call(
      sequence([
        v("addBox"),
        v("addCylinder"),
        v("duplicate"),
        v("removeObject"),
      ]),
      "includes",
      [prop(a, "kind")],
    )
  })
  next_id_value.val = v(fn(state : V) -> V {
    return combine(v("i"), combine(prop(state, "serial"), v(1)))
  })
  obj([
    ("STUDIO", k_studio.val),
    ("designVersion", v(design_version)),
    ("GEOMETRIC", v("moonmold.editable-design.v13")),
    ("PLANNED", v("moonmold.editable-design.v12")),
    ("MATED", v("moonmold.editable-design.v11")),
    ("CONTEXTUAL", v("moonmold.editable-design.v10")),
    ("LINKED", v("moonmold.editable-design.v9")),
    ("CONSTRAINED", v("moonmold.editable-design.v8")),
    ("ASSISTED", v("moonmold.editable-design.v7")),
    ("PARAMETRIC", v("moonmold.editable-design.v6")),
    ("EMPTY", k_empty.val),
    ("emptyScene", v(empty_scene)),
    ("structural", structural.val),
    ("nextId", next_id_value.val),
    ("related", v(related)),
    ("mutateObjects", v(mutate_objects)),
  ])
}
