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
  truthy,
  number,
  same,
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
  scalar,
}

///|
let api_bindings : V = obj([])

///|
let encoder : Ref[V] = Ref(undef())

///|
let next_hash : Ref[V] = Ref(undef())

///|
fn apply_group(state : V, actions : V, parent : V) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "expect"), [
        then_value(
          then_value(call(global_value("Array"), "isArray", [actions]), () => {
            v(scalar(actions, "length") > 0.0)
          }),
          () => v(scalar(actions, "length") <= 24.0),
        ),
        v("Select a bounded set of changes"),
      ])
    })
    |> ignore
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "validateChoice"), [
        state, parent, actions,
      ])
    })
    |> ignore
    if contains_action(actions, "designPlan") && scalar(actions, "length") != 1 {
      fail("Preview one complete design at a time")
    }
    for action in entries(actions) {
      if truthy(
          @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_1"), "isChoice"), [
              action,
            ])
          }),
        ) {
        @host.checked(() => {
          call(prop(state, "decisions"), "push", [
            invoke(prop(prop(api_bindings, "dependency_1"), "choiceLabel"), [
              action,
            ]),
          ])
        })
        |> ignore
      } else {
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "apply"), [
            state, action,
          ])
        })
        |> ignore
      }
    }
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "regenerate"), [state])
    })
    |> ignore
    undef()
  })
}

///|
fn contains_action(actions : V, kind : String) -> Bool {
  truthy(
    call(actions, "some", [
      v(fn(a : V) -> Bool { same(opt(a, "kind"), v(kind)) }),
    ]),
  )
}

///|
fn has_constraints(actions : V) -> Bool {
  truthy(
    call(actions, "some", [
      v(fn(a : V) -> Bool {
        truthy(@host.get(a, "tree.rules")) ||
        same(@host.get(a, "intent.focus"), v(-2))
      }),
    ]),
  )
}

///|
fn open_design(text : V) -> V {
  promise(() => {
    let raw_value : V = @host.checked(() => {
      call(global_value("JSON"), "parse", [
        call(text, "replace", [
          make(global_value("RegExp"), [v("^\\uFEFF"), v("")]),
          v(""),
        ]),
      ])
    })
    let wrapped : V = @host.checked(() => {
      v(
        same(
          invoke(prop(prop(api_bindings, "dependency_2"), "kind"), [raw_value]),
          v("design"),
        ),
      )
    })
    let v13 = same(
      opt(raw_value, "schema"),
      prop(prop(api_bindings, "dependency_0"), "GEOMETRIC"),
    )
    let v12 = v13 ||
      same(
        opt(raw_value, "schema"),
        prop(prop(api_bindings, "dependency_0"), "PLANNED"),
      )
    let v11 = v12 ||
      same(
        opt(raw_value, "schema"),
        prop(prop(api_bindings, "dependency_0"), "MATED"),
      )
    let v10 = v11 ||
      same(
        opt(raw_value, "schema"),
        prop(prop(api_bindings, "dependency_0"), "CONTEXTUAL"),
      )
    let v9 = v10 ||
      same(
        opt(raw_value, "schema"),
        prop(prop(api_bindings, "dependency_0"), "LINKED"),
      )
    let v8 = v9 ||
      same(
        opt(raw_value, "schema"),
        prop(prop(api_bindings, "dependency_0"), "CONSTRAINED"),
      )
    let v7 = v8 ||
      same(
        opt(raw_value, "schema"),
        prop(prop(api_bindings, "dependency_0"), "ASSISTED"),
      )
    let v6 = v7 ||
      same(
        opt(raw_value, "schema"),
        prop(prop(api_bindings, "dependency_0"), "PARAMETRIC"),
      )
    let v5 : V = v(
      v6 ||
      same(
        opt(raw_value, "schema"),
        prop(prop(api_bindings, "dependency_0"), "STUDIO"),
      ),
    )
    let v4 : V = fallback(v5, () => {
      v(
        same(
          opt(raw_value, "schema"),
          prop(prop(api_bindings, "dependency_2"), "RELATIONS"),
        ),
      )
    })
    let v3 : V = fallback(v4, () => {
      v(
        same(
          opt(raw_value, "schema"),
          prop(prop(api_bindings, "dependency_2"), "INTENT"),
        ),
      )
    })
    let v2 : V = fallback(v3, () => {
      v(
        same(
          opt(raw_value, "schema"),
          prop(prop(api_bindings, "dependency_2"), "REVIEW"),
        ),
      )
    })
    if truthy(wrapped) {
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "keys"), [
          raw_value,
          sequence(
            spread([
              sequence([v("schema")]),
              sequence([v("source")]),
              sequence([v("source_sha256")]),
              sequence([v("changes")]),
              sequence([v("head")]),
              sequence([v("construction_release")]),
              v(
                call(global_value("Array"), "from", [
                  if truthy(v2) {
                    sequence([v("observations")])
                  } else {
                    sequence([])
                  },
                ]),
              ),
              v(
                call(global_value("Array"), "from", [
                  if truthy(v3) {
                    sequence([v("chapters")])
                  } else {
                    sequence([])
                  },
                ]),
              ),
            ]).cast(),
          ),
        ])
      })
      |> ignore
    }
    if truthy(v3) {
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "expect"), [
          then_value(
            call(global_value("Array"), "isArray", [prop(raw_value, "chapters")]),
            () => v(scalar(prop(raw_value, "chapters"), "length") <= 32.0),
          ),
          v("Invalid design chapters"),
        ])
      })
      |> ignore
    }
    if truthy(v2) {
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "expect"), [
          then_value(
            call(global_value("Array"), "isArray", [
              prop(raw_value, "observations"),
            ]),
            () => v(scalar(prop(raw_value, "observations"), "length") <= 256.0),
          ),
          v("Invalid observation list"),
        ])
      })
      |> ignore
    }
    let source : V = if truthy(wrapped) {
      prop(raw_value, "source")
    } else {
      text
    }
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "expect"), [
        then_value(v(same(v(type_name(source)), v("string"))), () => {
          v(
            scalar(call(encoder.val, "encode", [source]), "length") <=
            20000000.0,
          )
        }),
        v("Invalid source size"),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "expect"), [
        fallback(
          fallback(v(!truthy(wrapped)), () => {
            v(!same(source, prop(prop(api_bindings, "dependency_0"), "EMPTY")))
          }),
          () => v5,
        ),
        v("Blank designs require v5"),
      ])
    })
    |> ignore
    let hash : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "digest"), [source])
    })
    let log : V = if truthy(wrapped) {
      raw_value
    } else {
      merge([
        obj([]),
        if truthy(
            v(same(source, prop(prop(api_bindings, "dependency_0"), "EMPTY"))),
          ) {
          obj([
            ("schema", prop(prop(api_bindings, "dependency_0"), "STUDIO")),
            ("observations", sequence([])),
            ("chapters", sequence([])),
          ])
        } else {
          obj([("schema", prop(prop(api_bindings, "dependency_2"), "DESIGN"))])
        },
        obj([
          ("source", source),
          ("source_sha256", hash),
          ("changes", sequence([])),
          ("head", hash),
          ("construction_release", v(false)),
        ]),
      ])
    }
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "expect"), [
        then_value(v(same(prop(log, "construction_release"), v(false))), () => {
          v(same(prop(log, "source_sha256"), hash))
        }),
        v("Source digest or authority mismatch"),
      ])
    })
    |> ignore
    let state : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "initial"), [source, hash])
    })
    let heads : V = @host.checked(() => make(global_value("Set"), []))
    let mut head : V = hash
    for
      chapter in entries(
        sequence(
          spread([
            v(
              call(global_value("Array"), "from", [
                coalesce(prop(log, "chapters"), () => sequence([])),
              ]),
            ),
            sequence([log]),
          ]).cast(),
        ),
      ) {
      let archived : V = v(!same(chapter, log))
      if truthy(archived) {
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "keys"), [
            chapter,
            sequence([v("changes"), v("ids"), v("digest"), v("previous")]),
          ])
        })
        |> ignore
      }
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "expect"), [
          then_value(
            then_value(
              call(global_value("Array"), "isArray", [prop(chapter, "changes")]),
              () => v(scalar(prop(chapter, "changes"), "length") <= 128.0),
            ),
            () => {
              fallback(v(!truthy(archived)), () => {
                v(scalar(prop(chapter, "changes"), "length") > 0.0)
              })
            },
          ),
          v("Invalid revision count"),
        ])
      })
      |> ignore
      for row in entries(prop(chapter, "changes")) {
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "keys"), [
            row,
            sequence([v("parent"), v("actions"), v("digest")]),
          ])
        })
        |> ignore
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "expect"), [
            v(same(prop(row, "parent"), head)),
            v("Revision parent mismatch"),
          ])
        })
        |> ignore
        ({
          head = wait(() => invoke(next_hash.val, [head, prop(row, "actions")]))
          head
        })
        |> ignore
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "expect"), [
            v(same(prop(row, "digest"), head)),
            v("Change digest mismatch"),
          ])
        })
        |> ignore
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "expect"), [
            fallback(v2, () => {
              call(prop(row, "actions"), "every", [
                prop(prop(api_bindings, "dependency_2"), "legacy"),
              ])
            }),
            v("New operations require editable design v2"),
          ])
        })
        |> ignore
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "expect"), [
            fallback(v3, () => {
              v(!truthy(call(prop(row, "actions"), "some", [needs_intent.val])))
            }),
            v("New operations require editable design v3"),
          ])
        })
        |> ignore
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "expect"), [
            fallback(v4, () => {
              v(
                !truthy(
                  call(prop(row, "actions"), "some", [needs_relations.val]),
                ),
              )
            }),
            v("Relationship actions require editable design v4"),
          ])
        })
        |> ignore
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "expect"), [
            fallback(v5, () => {
              v(
                !truthy(
                  call(prop(row, "actions"), "some", [
                    prop(prop(api_bindings, "dependency_0"), "structural"),
                  ]),
                ),
              )
            }),
            v("Object changes require v5"),
          ])
        })
        |> ignore
        if !v13 && contains_action(prop(row, "actions"), "geometry") {
          fail("Profile solids require editable design v13")
        }
        if !v12 && contains_action(prop(row, "actions"), "designPlan") {
          fail("Design plans require editable design v12")
        }
        if !v11 && contains_action(prop(row, "actions"), "mate") {
          fail("Mates require editable design v11")
        }
        if !v10 && contains_action(prop(row, "actions"), "memberFeatures") {
          fail("Member features require editable design v10")
        }
        if !v9 && contains_action(prop(row, "actions"), "assembly") {
          fail("Assembly changes require editable design v9")
        }
        if !v8 && has_constraints(prop(row, "actions")) {
          fail("Dimensional constraints require editable design v8")
        }
        if !v7 && contains_action(prop(row, "actions"), "assistedFeatures") {
          fail("Assisted features require editable design v7")
        }
        if !v6 && contains_action(prop(row, "actions"), "featureTree") {
          fail("Feature history requires editable design v6")
        }
        wait(() => apply_group(state, prop(row, "actions"), prop(row, "parent")))
        |> ignore
        @host.checked(() => call(heads, "add", [head])) |> ignore
      }
      if truthy(archived) {
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "expect"), [
            then_value(
              then_value(
                v(
                  same(
                    call(global_value("JSON"), "stringify", [prop(state, "ids")]),
                    call(global_value("JSON"), "stringify", [
                      prop(chapter, "ids"),
                    ]),
                  ),
                ),
                () => {
                  v(same(v(type_name(prop(chapter, "previous"))), v("string")))
                },
              ),
              () => {
                call(
                  make(global_value("RegExp"), [v("^[a-f0-9]{64}$"), v("")]),
                  "test",
                  [prop(chapter, "previous")],
                )
              },
            ),
            v("Continuation mapping mismatch"),
          ])
        })
        |> ignore
        ({
          head = wait(() => {
            invoke(chapter_head.val, [
              head,
              prop(chapter, "ids"),
              prop(chapter, "previous"),
            ])
          })
          head
        })
        |> ignore
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "expect"), [
            v(same(head, prop(chapter, "digest"))),
            v("Continuation digest mismatch"),
          ])
        })
        |> ignore
        @host.checked(() => call(heads, "add", [head])) |> ignore
      }
    }
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "expect"), [
        v(same(head, prop(log, "head"))),
        v("Revision head mismatch"),
      ])
    })
    |> ignore
    if truthy(v2) {
      let valid : V = sequence([])
      for entry in entries(prop(log, "observations")) {
        let o : V = opt(entry, "observation")
        if truthy(
            {
              let condition = fallback(
                fallback(v(!same(opt(o, "source_sha256"), hash)), () => {
                  v(!truthy(call(heads, "has", [prop(o, "revision")])))
                }),
                () => v(!same(prop(o, "physical_authority"), v(false))),
              )
              if truthy(condition) {
                condition
              } else {
                v(
                  !same(
                    prop(entry, "sha256"),
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_2"), "digest"),
                        [call(global_value("JSON"), "stringify", [o])],
                      )
                    }),
                  ),
                )
              }
            },
          ) {
          continue
        }
        @host.checked(() => {
          call(valid, "push", [
            obj([("observation", o), ("sha256", prop(entry, "sha256"))]),
          ])
        })
        |> ignore
      }
      @host.checked(() => put(log, "observations", valid)) |> ignore
    }
    return obj([("state", state), ("log", log)])
  })
}

///|
let needs_relations : Ref[V] = Ref(undef())

///|
fn envelope(log : V, actions : V) -> V {
  let assisted = prop(prop(api_bindings, "dependency_0"), "ASSISTED")
  let constrained = prop(prop(api_bindings, "dependency_0"), "CONSTRAINED")
  let linked = prop(prop(api_bindings, "dependency_0"), "LINKED")
  let contextual = prop(prop(api_bindings, "dependency_0"), "CONTEXTUAL")
  let mated = prop(prop(api_bindings, "dependency_0"), "MATED")
  let planned = prop(prop(api_bindings, "dependency_0"), "PLANNED")
  let geometric = prop(prop(api_bindings, "dependency_0"), "GEOMETRIC")
  let version = if same(prop(log, "schema"), geometric) ||
    contains_action(actions, "geometry") {
    geometric
  } else if same(prop(log, "schema"), planned) ||
    contains_action(actions, "designPlan") {
    planned
  } else if same(prop(log, "schema"), mated) || contains_action(actions, "mate") {
    mated
  } else if same(prop(log, "schema"), contextual) ||
    contains_action(actions, "memberFeatures") {
    contextual
  } else if same(prop(log, "schema"), linked) ||
    contains_action(actions, "assembly") {
    linked
  } else if same(prop(log, "schema"), constrained) || has_constraints(actions) {
    constrained
  } else if same(prop(log, "schema"), assisted) ||
    contains_action(actions, "assistedFeatures") {
    assisted
  } else {
    prop(prop(api_bindings, "dependency_0"), "PARAMETRIC")
  }
  if same(prop(log, "schema"), version) ||
    same(version, geometric) ||
    same(version, planned) ||
    same(version, mated) ||
    same(version, contextual) ||
    same(version, linked) ||
    same(version, constrained) ||
    same(version, assisted) ||
    contains_action(actions, "featureTree") {
    return obj([
      ("schema", version),
      ("observations", coalesce(prop(log, "observations"), () => sequence([]))),
      ("chapters", coalesce(prop(log, "chapters"), () => sequence([]))),
    ])
  }
  if truthy(
      fallback(
        fallback(
          fallback(
            v(
              same(
                prop(log, "schema"),
                prop(prop(api_bindings, "dependency_0"), "STUDIO"),
              ),
            ),
            () => {
              call(actions, "some", [
                prop(prop(api_bindings, "dependency_0"), "structural"),
              ])
            },
          ),
          () => {
            v(
              same(
                prop(log, "schema"),
                prop(prop(api_bindings, "dependency_2"), "RELATIONS"),
              ),
            )
          },
        ),
        () => call(actions, "some", [needs_relations.val]),
      ),
    ) {
    return obj([
      (
        "schema",
        if truthy(
            fallback(
              v(
                same(
                  prop(log, "schema"),
                  prop(prop(api_bindings, "dependency_0"), "STUDIO"),
                ),
              ),
              () => {
                call(actions, "some", [
                  prop(prop(api_bindings, "dependency_0"), "structural"),
                ])
              },
            ),
          ) {
          prop(prop(api_bindings, "dependency_0"), "STUDIO")
        } else {
          prop(prop(api_bindings, "dependency_2"), "RELATIONS")
        },
      ),
      ("observations", coalesce(prop(log, "observations"), () => sequence([]))),
      ("chapters", coalesce(prop(log, "chapters"), () => sequence([]))),
    ])
  }
  if truthy(
      fallback(
        v(
          same(
            prop(log, "schema"),
            prop(prop(api_bindings, "dependency_2"), "INTENT"),
          ),
        ),
        () => call(actions, "some", [needs_intent.val]),
      ),
    ) {
    return obj([
      ("schema", prop(prop(api_bindings, "dependency_2"), "INTENT")),
      ("observations", coalesce(prop(log, "observations"), () => sequence([]))),
      ("chapters", coalesce(prop(log, "chapters"), () => sequence([]))),
    ])
  }
  return if truthy(
      call(actions, "every", [
        prop(prop(api_bindings, "dependency_2"), "legacy"),
      ]),
    ) {
    obj([])
  } else {
    obj([
      ("schema", prop(prop(api_bindings, "dependency_2"), "REVIEW")),
      ("observations", coalesce(prop(log, "observations"), () => sequence([]))),
    ])
  }
}

///|
let needs_intent : Ref[V] = Ref(undef())

///|
let chapter_head : Ref[V] = Ref(undef())

///|
fn continue_design(doc : V) -> V {
  promise(() => {
    let group_5666 : V = doc
    let log : V = prop(group_5666, "log")
    let state : V = prop(group_5666, "state")
    let chapters : V = coalesce(prop(log, "chapters"), () => sequence([]))
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "expect"), [
        then_value(v(scalar(prop(log, "changes"), "length") > 0.0), () => {
          v(scalar(chapters, "length") < 32.0)
        }),
        v("Cannot start another chapter"),
      ])
    })
    |> ignore
    let previous : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "digest"), [
        call(global_value("JSON"), "stringify", [log]),
      ])
    })
    let ids : V = @host.checked(() => call(prop(state, "ids"), "slice", []))
    let head : V = wait(() => {
      invoke(chapter_head.val, [prop(log, "head"), ids, previous])
    })
    return @host.checked(() => {
      open_design(
        call(global_value("JSON"), "stringify", [
          merge([
            obj([]),
            log,
            obj([
              (
                "schema",
                if truthy(
                    call(
                      sequence([
                        prop(prop(api_bindings, "dependency_0"), "STUDIO"),
                        prop(prop(api_bindings, "dependency_0"), "PARAMETRIC"),
                        prop(prop(api_bindings, "dependency_0"), "ASSISTED"),
                        prop(prop(api_bindings, "dependency_0"), "CONSTRAINED"),
                        prop(prop(api_bindings, "dependency_0"), "LINKED"),
                        prop(prop(api_bindings, "dependency_0"), "CONTEXTUAL"),
                        prop(prop(api_bindings, "dependency_0"), "MATED"),
                        prop(prop(api_bindings, "dependency_0"), "PLANNED"),
                        prop(prop(api_bindings, "dependency_0"), "GEOMETRIC"),
                        prop(prop(api_bindings, "dependency_2"), "RELATIONS"),
                      ]),
                      "includes",
                      [prop(log, "schema")],
                    ),
                  ) {
                  prop(log, "schema")
                } else {
                  prop(prop(api_bindings, "dependency_2"), "INTENT")
                },
              ),
              ("head", head),
              ("changes", sequence([])),
              (
                "chapters",
                sequence(
                  spread([
                    v(call(global_value("Array"), "from", [chapters])),
                    sequence([
                      obj([
                        ("changes", prop(log, "changes")),
                        ("ids", ids),
                        ("previous", previous),
                        ("digest", head),
                      ]),
                    ]),
                  ]).cast(),
                ),
              ),
              (
                "observations",
                coalesce(prop(log, "observations"), () => sequence([])),
              ),
            ]),
          ]),
        ]),
      )
    })
  })
}

///|
fn revise(doc : V, actions : V, parent : V) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "expect"), [
        v(same(prop(prop(doc, "log"), "head"), parent)),
        v("Stale design. Reopen the current revision."),
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "expect"), [
        v(scalar(prop(prop(doc, "log"), "changes"), "length") < 128.0),
        v("Revision limit reached. Start a chapter in Changes."),
      ])
    })
    |> ignore
    let state : V = @host.checked(() => {
      invoke(global_value("structuredClone"), [prop(doc, "state")])
    })
    let copy : V = @host.checked(() => {
      invoke(global_value("structuredClone"), [actions])
    })
    wait(() => apply_group(state, copy, parent)) |> ignore
    let head : V = wait(() => invoke(next_hash.val, [parent, copy]))
    return @host.checked(() => {
      obj([
        ("state", state),
        (
          "log",
          merge([
            obj([]),
            prop(doc, "log"),
            obj([]),
            envelope(prop(doc, "log"), copy),
            obj([
              ("head", head),
              (
                "changes",
                sequence(
                  spread([
                    v(
                      call(global_value("Array"), "from", [
                        prop(prop(doc, "log"), "changes"),
                      ]),
                    ),
                    sequence([
                      obj([
                        ("parent", parent),
                        ("actions", copy),
                        ("digest", head),
                      ]),
                    ]),
                  ]).cast(),
                ),
              ),
            ]),
          ]),
        ),
      ])
    })
  })
}

///|
fn restore(doc : V, arg_1 : V) -> V {
  let count : V = default_value(arg_1, () => v(0))
  invoke(prop(prop(api_bindings, "dependency_2"), "expect"), [
    then_value(
      then_value(call(global_value("Number"), "isInteger", [count]), () => {
        v(number(count) >= 0.0)
      }),
      () => {
        v(number(count) <= scalar(prop(prop(doc, "log"), "changes"), "length"))
      },
    ),
  ])
  |> ignore
  let changes : V = call(prop(prop(doc, "log"), "changes"), "slice", [
    v(0),
    count,
  ])
  return open_design(
    call(global_value("JSON"), "stringify", [
      merge([
        obj([]),
        prop(doc, "log"),
        obj([
          ("changes", changes),
          (
            "head",
            coalesce(
              coalesce(opt(call(changes, "at", [v(-1.0)]), "digest"), () => {
                opt(
                  optional_method(prop(prop(doc, "log"), "chapters"), "at", [
                    v(-1.0),
                  ]),
                  "digest",
                )
              }),
              () => prop(prop(doc, "log"), "source_sha256"),
            ),
          ),
        ]),
      ]),
    ]),
  )
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  encoder.val = make(global_value("TextEncoder"), [])
  next_hash.val = v(fn(parent : V, actions : V) -> V {
    return invoke(prop(prop(api_bindings, "dependency_2"), "digest"), [
      call(global_value("JSON"), "stringify", [sequence([parent, actions])]),
    ])
  })
  needs_relations.val = v(fn(a : V) -> V {
    return call(
      sequence([v("balance"), v("removeBalance"), v("trialChoice")]),
      "includes",
      [prop(a, "kind")],
    )
  })
  needs_intent.val = v(fn(a : V) -> V {
    return fallback(v(same(prop(a, "kind"), v("range"))), () => {
      v(same(prop(a, "kind"), v("choice")))
    })
  })
  chapter_head.val = v(fn(parent : V, ids : V, previous : V) -> V {
    return invoke(prop(prop(api_bindings, "dependency_2"), "digest"), [
      call(global_value("JSON"), "stringify", [
        sequence([v("continue-v1"), parent, ids, previous]),
      ]),
    ])
  })
  obj([
    ("BATCH", prop(prop(api_bindings, "dependency_3"), "BATCH")),
    ("ASSEMBLY", prop(prop(api_bindings, "dependency_3"), "ASSEMBLY")),
    ("RECIPE", prop(prop(api_bindings, "dependency_3"), "RECIPE")),
    ("SCENE", prop(prop(api_bindings, "dependency_3"), "SCENE")),
    ("BUILDING", prop(prop(api_bindings, "dependency_3"), "BUILDING")),
    ("DESIGN", prop(prop(api_bindings, "dependency_3"), "DESIGN")),
    ("REVIEW", prop(prop(api_bindings, "dependency_3"), "REVIEW")),
    ("INTENT", prop(prop(api_bindings, "dependency_3"), "INTENT")),
    ("RELATIONS", prop(prop(api_bindings, "dependency_3"), "RELATIONS")),
    ("definitions", prop(prop(api_bindings, "dependency_3"), "definitions")),
    ("occurrence", prop(prop(api_bindings, "dependency_3"), "occurrence")),
    ("parameters", prop(prop(api_bindings, "dependency_3"), "parameters")),
    ("proposal", prop(prop(api_bindings, "dependency_3"), "proposal")),
    ("impacts", prop(prop(api_bindings, "dependency_3"), "impacts")),
    (
      "affectedChecks",
      prop(prop(api_bindings, "dependency_3"), "affectedChecks"),
    ),
    ("checkKey", prop(prop(api_bindings, "dependency_3"), "checkKey")),
    ("surface", prop(prop(api_bindings, "dependency_3"), "surface")),
    ("kind", prop(prop(api_bindings, "dependency_3"), "kind")),
    ("keys", prop(prop(api_bindings, "dependency_3"), "keys")),
    ("digest", prop(prop(api_bindings, "dependency_3"), "digest")),
    ("openDesign", v(open_design)),
    ("continueDesign", v(continue_design)),
    ("revise", v(revise)),
    ("restore", v(restore)),
  ])
}
