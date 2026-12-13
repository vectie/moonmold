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
  put,
  lookup,
  truthy,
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
  wait,
  promise,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let axes : Ref[V] = Ref(undef())

///|
fn selection_actions(choice : V, arg_1 : V) -> V {
  let reason : V = default_value(arg_1, () => v(""))
  let value : V = combine(
    prop(choice, "name"),
    if truthy(call(reason, "trim", [])) {
      combine(v(" · "), call(reason, "trim", []))
    } else {
      v("")
    },
  )
  let id : V = prop(lookup(prop(choice, "edits"), v(0)), "id")
  if truthy(v(!truthy(prop(choice, "record")))) {
    return sequence(
      spread([
        v(call(global_value("Array"), "from", [prop(choice, "edits")])),
        sequence([obj([("kind", v("decision")), ("id", id), ("value", value)])]),
      ]).cast(),
    )
  }
  return sequence(
    spread([
      v(call(global_value("Array"), "from", [prop(choice, "edits")])),
      sequence([
        invoke(prop(prop(api_bindings, "dependency_4"), "selectTrial"), [
          choice,
          merge([
            obj([
              (
                "kind",
                if truthy(prop(prop(choice, "record"), "trial")) {
                  v("trialChoice")
                } else {
                  v("choice")
                },
              ),
              ("id", id),
            ]),
            prop(choice, "record"),
            obj([("reason", call(reason, "trim", []))]),
          ]),
        ]),
      ]),
    ]).cast(),
  )
}

///|
fn box_span(doc : V, view : V, check : V) -> V {
  if truthy(
      fallback(
        v(
          !truthy(
            invoke(prop(prop(api_bindings, "dependency_2"), "surface"), [check]),
          ),
        ),
        () => v(!same(prop(check, "purpose"), v("clearance"))),
      ),
    ) {
    return undef()
  }
  let ids : V = sequence([prop(check, "id"), prop(check, "other")])
  let boxes : V = call(ids, "map", [
    v(fn(id : V) -> V {
      let item : V = call(prop(view, "world"), "get", [id])
      if truthy(
          fallback(prop(prop(item, "local"), "overview"), () => {
            v(
              !same(
                invoke(prop(prop(api_bindings, "dependency_6"), "role"), [
                  prop(doc, "state"),
                  id,
                ]),
                v("model"),
              ),
            )
          }),
        ) {
        return undef()
      }
      return invoke(prop(prop(api_bindings, "dependency_6"), "verifiedBox"), [
        item,
      ])
    }),
  ])
  if truthy(call(boxes, "some", [v(fn(b : V) -> V { return v(!truthy(b)) })])) {
    return undef()
  }
  let group_1411 : V = boxes
  let a : V = opt(group_1411, "0")
  let b : V = opt(group_1411, "1")
  let gaps : V = call(axes.val, "map", [
    v(fn(__value : V, i : V) -> V {
      return call(global_value("Math"), "max", [
        v(number(lookup(prop(b, "lo"), i)) - number(lookup(prop(a, "hi"), i))),
        v(number(lookup(prop(a, "lo"), i)) - number(lookup(prop(b, "hi"), i))),
      ])
    }),
  ])
  if truthy(
      v(
        !same(
          prop(
            call(gaps, "filter", [
              v(fn(x : V) -> V { return v(number(x) > 0.0) }),
            ]),
            "length",
          ),
          v(1),
        ),
      ),
    ) {
    return undef()
  }
  let k : V = call(gaps, "findIndex", [
    v(fn(x : V) -> V { return v(number(x) > 0.0) }),
  ])
  let field : V = lookup(axes.val, k)
  return obj([
    ("axis", field),
    ("gap", lookup(gaps, k)),
    (
      "sign",
      if truthy(
          v(number(lookup(prop(b, "lo"), k)) > number(lookup(prop(a, "hi"), k))),
        ) {
        v(1)
      } else {
        v(-1.0)
      },
    ),
  ])
}

///|
fn gap_options(doc : V, view : V, check : V, arg_3 : V) -> V {
  let names : V = default_value(arg_3, () => {
    sequence([v("Move A"), v("Move B"), v("Split equally")])
  })
  let span : V = box_span(doc, view, check)
  if truthy(v(!truthy(span))) {
    return undef()
  }
  let ids : V = sequence([prop(check, "id"), prop(check, "other")])
  let field : V = prop(span, "axis")
  let target : V = coalesce(prop(check, "preferred"), () => {
    if truthy(v(number(prop(span, "gap")) > number(prop(check, "maximum")))) {
      prop(check, "maximum")
    } else {
      prop(check, "minimum")
    }
  })
  let delta : V = v(
    (number(prop(span, "gap")) - number(target)) * number(prop(span, "sign")),
  )
  if truthy(v(!truthy(delta))) {
    return undef()
  }
  let alternatives : V = call(
    sequence([
      sequence([delta, v(0)]),
      sequence([v(0), v(-number(delta))]),
      sequence([v(number(delta) / 2.0), v(-number(delta) / 2.0)]),
    ]),
    "map",
    [
      v(fn(offsets : V, i : V) -> V {
        return obj([
          ("name", lookup(names, i)),
          (
            "actions",
            call(ids, "flatMap", [
              v(fn(id : V, j : V) -> V {
                let from_value : V = lookup(
                  prop(
                    prop(
                      invoke(
                        prop(prop(api_bindings, "dependency_2"), "occurrence"),
                        [prop(doc, "state"), id],
                      ),
                      "frame",
                    ),
                    "origin",
                  ),
                  field,
                )
                return if truthy(lookup(offsets, j)) {
                  sequence([
                    obj([
                      ("kind", v("move")),
                      ("id", id),
                      ("field", field),
                      ("from", from_value),
                      ("value", combine(from_value, lookup(offsets, j))),
                    ]),
                  ])
                } else {
                  sequence([])
                }
              }),
            ]),
          ),
        ])
      }),
    ],
  )
  return obj([
    ("schema", prop(prop(api_bindings, "dependency_3"), "GROUP")),
    ("parent", prop(prop(doc, "log"), "head")),
    ("alternatives", alternatives),
  ])
}

///|
fn compare(doc : V, view : V, input : V, options : V) -> V {
  promise(() => {
    let rows : V = sequence([])
    let choices : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_3"), "alternatives"), [
        input, doc,
      ])
    })
    if truthy(prop(input, "scope")) {
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "activeBalance"), [
          doc,
          prop(input, "scope"),
        ])
      })
      |> ignore
    }
    for choice in entries(choices) {
      @host.checked(() => {
        optional_method(prop(options, "signal"), "throwIfAborted", [])
      })
      |> ignore
      let attempted = wrap_async(() => {
        let result_value : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "candidate"), [
            doc,
            view,
            selection_actions(choice, undef()),
            merge([obj([]), options, obj([("scope", prop(input, "scope"))])]),
          ])
        })
        @host.checked(() => {
          call(rows, "push", [
            merge([
              obj([]),
              choice,
              obj([]),
              if truthy(prop(input, "scope")) {
                obj([
                  (
                    "trial",
                    invoke(
                      prop(prop(api_bindings, "dependency_0"), "trialRecord"),
                      [
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_1"),
                            "activeBalance",
                          ),
                          [prop(result_value, "next"), prop(input, "scope")],
                        ),
                        prop(input, "scope"),
                      ],
                    ),
                  ),
                ])
              } else {
                obj([])
              },
              obj([
                (
                  "reviews",
                  call(prop(prop(result_value, "next"), "reviews"), "map", [
                    v(fn(row : V) -> V {
                      return merge([
                        obj([]),
                        row,
                        obj([
                          (
                            "span",
                            then_value(prop(row, "report"), () => {
                              box_span(
                                prop(result_value, "next"),
                                prop(result_value, "p"),
                                prop(row, "check"),
                              )
                            }),
                          ),
                        ]),
                      ])
                    }),
                  ]),
                ),
                ("targets", prop(result_value, "targets")),
                ("balances", prop(prop(result_value, "next"), "balances")),
              ]),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "retainTrial"), [
            call(rows, "at", [v(-1.0)]),
            coalesce(
              prop(prop(prop(result_value, "next"), "log"), "observations"),
              () => sequence([]),
            ),
            prop(prop(prop(result_value, "next"), "log"), "head"),
          ])
        })
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          @host.checked(() => {
            optional_method(prop(options, "signal"), "throwIfAborted", [])
          })
          |> ignore
          @host.checked(() => {
            call(rows, "push", [
              merge([
                obj([]),
                choice,
                obj([("error", prop(error_value, "message"))]),
              ]),
            ])
          })
          |> ignore
        }
      }
    }
    let distances : V = v(fn(reviews : V) -> V {
      return call(prop(prop(doc, "state"), "checks"), "map", [
        v(fn(__value : V, i : V) -> V {
          return coalesce(
            opt(
              opt(opt(optional_lookup(reviews, i), "report"), "result"),
              "distance_mm",
            ),
            () => absent,
          )
        }),
      ])
    })
    let values : V = @host.checked(() => {
      sequence(
        spread([
          sequence([invoke(distances, [prop(doc, "reviews")])]),
          v(
            call(global_value("Array"), "from", [
              call(rows, "map", [
                v(fn(r : V) -> V {
                  return invoke(distances, [prop(r, "reviews")])
                }),
              ]),
            ]),
          ),
        ]).cast(),
      )
    })
    let sha256 : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "digest"), [
        call(global_value("JSON"), "stringify", [input]),
      ])
    })
    @host.checked(() => {
      call(rows, "forEach", [
        v(fn(row : V, index : V) -> V {
          if truthy(v(!truthy(prop(row, "error")))) {
            put(
              row,
              "record",
              merge([
                obj([]),
                if truthy(prop(row, "trial")) {
                  obj([("trial", prop(row, "trial"))])
                } else {
                  obj([])
                },
                obj([
                  ("proposal", input),
                  ("sha256", sha256),
                  ("index", index),
                  ("checks", prop(prop(doc, "state"), "checks")),
                  ("values", values),
                ]),
              ]),
            )
            |> ignore
          }
          undef()
        }),
      ])
    })
    |> ignore
    return rows
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  axes.val = sequence([v("x"), v("y"), v("z")])
  obj([
    ("GROUP", prop(prop(api_bindings, "dependency_3"), "GROUP")),
    ("alternatives", prop(prop(api_bindings, "dependency_3"), "alternatives")),
    ("selectionActions", v(selection_actions)),
    ("boxSpan", v(box_span)),
    ("gapOptions", v(gap_options)),
    ("compare", v(compare)),
  ])
}
