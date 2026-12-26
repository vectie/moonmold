///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  exists,
  opt,
  call,
  invoke,
  make,
  put,
  lookup,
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
  wait,
  promise,
  scalar,
  wrap_async,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
let previous_policy : Ref[V] = Ref(undef())

///|
let same_value : Ref[V] = Ref(undef())

///|
let entry_for : Ref[V] = Ref(undef())

///|
fn reverse_goal(state : V, c : V) -> V {
  return then_value(
    invoke(prop(prop(api_bindings, "dependency_5"), "surface"), [c]),
    () => {
      call(prop(state, "checks"), "find", [
        v(fn(x : V) -> V {
          return then_value(
            then_value(
              invoke(prop(prop(api_bindings, "dependency_5"), "surface"), [x]),
              () => v(same(prop(x, "id"), prop(c, "other"))),
            ),
            () => v(same(prop(x, "other"), prop(c, "id"))),
          )
        }),
      ])
    },
  )
}

///|
fn detail_missing(view : V, check : V) -> V {
  return call(sequence([prop(check, "id"), prop(check, "other")]), "some", [
    v(fn(id : V) -> V {
      return prop(
        prop(call(prop(view, "world"), "get", [id]), "local"),
        "overview",
      )
    }),
  ])
}

///|
fn valid_result(view : V, check : V, r : V) -> V {
  if truthy(
      fallback(
        v(
          !truthy(
            call(global_value("Number"), "isFinite", [opt(r, "distance_mm")]),
          ),
        ),
        () => v(number(prop(r, "distance_mm")) < 0.0),
      ),
    ) {
    return v(false)
  }
  return call(
    sequence([
      sequence([prop(r, "a"), prop(check, "id")]),
      sequence([prop(r, "b"), prop(check, "other")]),
    ]),
    "every",
    [
      v(fn(arg_0 : V) -> V {
        let group_1392 : V = arg_0
        let p : V = opt(group_1392, "0")
        let id : V = opt(group_1392, "1")
        return then_value(
          then_value(
            then_value(
              then_value(
                then_value(
                  call(global_value("Number"), "isInteger", [opt(p, "triangle")]),
                  () => v(number(prop(p, "triangle")) >= 0.0),
                ),
                () => {
                  v(
                    number(prop(p, "triangle")) <
                    scalar(
                      prop(call(prop(view, "world"), "get", [id]), "triangles"),
                      "length",
                    ),
                  )
                },
              ),
              () => call(global_value("Array"), "isArray", [prop(p, "point")]),
            ),
            () => v(same(prop(prop(p, "point"), "length"), v(3))),
          ),
          () => {
            call(prop(p, "point"), "every", [
              prop(global_value("Number"), "isFinite"),
            ])
          },
        )
      }),
    ],
  )
}

///|
fn scope(state : V, c : V) -> V {
  return call(sequence([prop(c, "id"), prop(c, "other")]), "map", [
    v(fn(id : V) -> V {
      return invoke(prop(prop(api_bindings, "dependency_4"), "role"), [
        state, id,
      ])
    }),
  ])
}

///|
fn recover(doc : V, view : V, check : V, entries_value : V) -> V {
  promise(() => {
    let options : V = @host.checked(() => {
      call(entries_value, "filter", [
        v(fn(arg_0 : V) -> V {
          let group_1808 : V = arg_0
          let o : V = prop(group_1808, "observation")
          return then_value(
            then_value(
              then_value(
                then_value(
                  fallback(
                    v(
                      same(
                        prop(o, "policy"),
                        prop(prop(api_bindings, "dependency_8"), "POLICY"),
                      ),
                    ),
                    () => v(same(prop(o, "policy"), previous_policy.val)),
                  ),
                  () => {
                    v(
                      same(
                        prop(o, "source_sha256"),
                        prop(prop(doc, "log"), "source_sha256"),
                      ),
                    )
                  },
                ),
                () => prop(o, "check"),
              ),
              () => {
                v(
                  same(
                    invoke(
                      prop(prop(api_bindings, "dependency_5"), "checkKey"),
                      [prop(o, "check")],
                    ),
                    invoke(
                      prop(prop(api_bindings, "dependency_5"), "checkKey"),
                      [check],
                    ),
                  ),
                )
              },
            ),
            () => {
              invoke(same_value.val, [
                prop(o, "roles"),
                scope(prop(doc, "state"), check),
              ])
            },
          )
        }),
      ])
    })
    if truthy(v(!truthy(prop(options, "length")))) {
      return undef()
    }
    let inputs : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_6"), "inputIdentities"), [
        view, check,
      ])
    })
    for element_2156 in entries(call(options, "reverse", [])) {
      let group_2156 : V = element_2156
      let o : V = prop(group_2156, "observation")
      let sha256 : V = prop(group_2156, "sha256")
      if truthy(
          @host.checked(() => {
            v(!truthy(invoke(same_value.val, [inputs, prop(o, "inputs")])))
          }),
        ) {
        continue
      }
      if truthy(
          then_value(
            v(
              !same(
                prop(o, "policy"),
                prop(prop(api_bindings, "dependency_8"), "POLICY"),
              ),
            ),
            () => v(same(prop(check, "kind"), v("axisGap"))),
          ),
        ) {
        return undef()
      }
      if truthy(v(same(prop(check, "kind"), v("axisGap")))) {
        if truthy(
            @host.checked(() => {
              fallback(
                v(!truthy(invoke(same_value.val, [prop(o, "check"), check]))),
                () => {
                  v(
                    !truthy(
                      invoke(same_value.val, [
                        prop(o, "result"),
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_4"),
                            "directional",
                          ),
                          [prop(doc, "state"), view, check],
                        ),
                      ]),
                    ),
                  )
                },
              )
            }),
          ) {
          continue
        }
      } else if truthy(v(!truthy(valid_result(view, check, prop(o, "result"))))) {
        continue
      }
      let report : V = @host.checked(() => {
        merge([
          obj([]),
          o,
          obj([("policy", prop(prop(api_bindings, "dependency_8"), "POLICY"))]),
          if truthy(
              v(
                !same(
                  prop(o, "policy"),
                  prop(prop(api_bindings, "dependency_8"), "POLICY"),
                ),
              ),
            ) {
            obj([
              (
                "reinterpreted_from",
                obj([
                  ("policy", prop(o, "policy")),
                  ("finding", prop(prop(o, "result"), "finding")),
                  ("sha256", sha256),
                ]),
              ),
            ])
          } else {
            obj([])
          },
          obj([
            ("check", check),
            ("revision", prop(prop(doc, "log"), "head")),
            (
              "result",
              if truthy(v(same(prop(check, "kind"), v("axisGap")))) {
                prop(o, "result")
              } else {
                invoke(prop(prop(api_bindings, "dependency_7"), "interpret"), [
                  prop(o, "result"),
                  check,
                ])
              },
            ),
          ]),
        ])
      })
      if truthy(
          @host.checked(() => {
            fallback(
              fallback(
                v(
                  !same(
                    prop(o, "policy"),
                    prop(prop(api_bindings, "dependency_8"), "POLICY"),
                  ),
                ),
                () => v(!same(prop(o, "revision"), prop(report, "revision"))),
              ),
              () => {
                v(!truthy(invoke(same_value.val, [prop(o, "check"), check])))
              },
            )
          }),
        ) {
        @host.checked(() => {
          put(
            report,
            "reused_from",
            obj([("revision", prop(o, "revision")), ("sha256", sha256)]),
          )
        })
        |> ignore
      }
      return report
    }
    undef()
  })
}

///|
fn review(doc : V, view : V, arg_2 : V) -> V {
  promise(() => {
    let group_3315 : V = default_value(arg_2, () => obj([]))
    let run : V = prop(group_3315, "run")
    let send : V = prop(group_3315, "send")
    let targets : V = default_value(prop(group_3315, "targets"), () => {
      sequence([])
    })
    let force : V = default_value(prop(group_3315, "force"), () => v(false))
    let signal : V = prop(group_3315, "signal")
    let trial : V = prop(group_3315, "trial")
    let observations : V = @host.checked(() => {
      sequence(
        spread([
          v(
            call(global_value("Array"), "from", [
              coalesce(prop(prop(doc, "log"), "observations"), () => {
                sequence([])
              }),
            ]),
          ),
        ]).cast(),
      )
    })
    let reviews : V = sequence([])
    let requested : V = @host.checked(() => {
      make(global_value("Set"), [
        call(targets, "map", [
          prop(prop(api_bindings, "dependency_5"), "checkKey"),
        ]),
      ])
    })
    let mut selected : V = view
    let mut remaining : V = v(12)
    for check in entries(prop(prop(doc, "state"), "checks")) {
      @host.checked(() => optional_method(signal, "throwIfAborted", []))
      |> ignore
      let row : V = obj([("check", check)])
      @host.checked(() => call(reviews, "push", [row])) |> ignore
      let wanted : V = @host.checked(() => {
        call(requested, "has", [
          invoke(prop(prop(api_bindings, "dependency_5"), "checkKey"), [check]),
        ])
      })
      let attempted = wrap_async(() => {
        let mut detailed : V = view
        if truthy(@host.checked(() => detail_missing(detailed, check))) {
          if truthy(v(!truthy(wanted))) {
            @host.checked(() => put(row, "deferred", v(true))) |> ignore
            return @host.fallthrough
          }
          if truthy(v(number(remaining) <= 0.0)) {
            return @host.reject(
              invoke(global_value("Error"), [
                v("Preview limit reached. Inspect this pair separately."),
              ]),
            )
          }
          ({
            detailed = wait(() => {
              invoke(prop(prop(api_bindings, "dependency_6"), "project"), [
                prop(doc, "state"),
                selected,
                send,
                sequence([prop(check, "id"), prop(check, "other")]),
              ])
            })
            detailed
          })
          |> ignore
          @host.checked(() => {
            selected = detailed
            selected
          })
          |> ignore
        }
        if truthy(fallback(v(!truthy(wanted)), () => v(!truthy(force)))) {
          put(
            row,
            "report",
            wait(() => recover(doc, detailed, check, observations)),
          )
          |> ignore
        }
        if truthy(
            @host.checked(() => {
              then_value(
                then_value(v(!truthy(prop(row, "report"))), () => {
                  v(same(prop(check, "kind"), v("axisGap")))
                }),
                () => {
                  call(observations, "some", [
                    v(fn(arg_0 : V) -> V {
                      let group_4362 : V = arg_0
                      let o : V = prop(group_4362, "observation")
                      return then_value(
                        then_value(
                          v(same(prop(o, "policy"), previous_policy.val)),
                          () => prop(o, "check"),
                        ),
                        () => {
                          v(
                            same(
                              invoke(
                                prop(
                                  prop(api_bindings, "dependency_5"),
                                  "checkKey",
                                ),
                                [prop(o, "check")],
                              ),
                              invoke(
                                prop(
                                  prop(api_bindings, "dependency_5"),
                                  "checkKey",
                                ),
                                [check],
                              ),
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
          @host.checked(() => put(row, "legacyAxis", v(true))) |> ignore
        }
        if truthy(fallback(v(!truthy(wanted)), () => prop(row, "report"))) {
          return @host.fallthrough
        }
        let matched : V = {
          let condition = then_value(trial, () => v(!truthy(force)))
          if truthy(condition) {
            wait(() => recover(doc, detailed, check, prop(trial, "entries")))
          } else {
            condition
          }
        }
        if truthy(
            then_value(v(!truthy(matched)), () => {
              v(
                number(
                  {
                    let prior = remaining
                    ({
                      remaining = v(number(remaining) - number(v(1)))
                      remaining
                    })
                    |> ignore
                    prior
                  },
                ) <=
                0.0,
              )
            }),
          ) {
          return @host.reject(
            invoke(global_value("Error"), [
              v("Preview limit reached. Inspect this pair separately."),
            ]),
          )
        }
        @host.checked(() => optional_method(signal, "throwIfAborted", []))
        |> ignore
        let result_value : V = {
          let condition = opt(matched, "result")
          if exists(condition) {
            condition
          } else if truthy(v(same(prop(check, "kind"), v("axisGap")))) {
            @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_4"), "directional"), [
                prop(doc, "state"),
                detailed,
                check,
              ])
            })
          } else {
            wait(() => invoke(run, [detailed, check]))
          }
        }
        @host.checked(() => optional_method(signal, "throwIfAborted", []))
        |> ignore

        let report : V = merge([
          obj([]),
          if truthy(matched) {
            obj([
              (
                "compared_at",
                merge([
                  obj([]),
                  prop(matched, "reused_from"),
                  obj([
                    ("index", prop(trial, "index")),
                    ("proposal_sha256", prop(trial, "proposal_sha256")),
                  ]),
                ]),
              ),
            ])
          } else {
            obj([])
          },
          obj([]),
          wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_6"), "inspectionReport"),
              [doc, detailed, check, result_value],
            )
          }),
          obj([]),
          if truthy(v(same(prop(check, "kind"), v("axisGap")))) {
            obj([
              ("schema", v("moonmold.axis-observation.v1")),
              (
                "scope",
                if truthy(v(same(prop(check, "basis"), v("nominal")))) {
                  v("Declared nominal planes only")
                } else {
                  v("Verified box faces over the stated rectangle")
                },
              ),
            ])
          } else {
            obj([])
          },
          obj([
            ("policy", prop(prop(api_bindings, "dependency_8"), "POLICY")),
            ("roles", @host.checked(() => scope(prop(doc, "state"), check))),
          ]),
        ])

        let sha256 : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "digest"), [
            call(global_value("JSON"), "stringify", [report]),
          ])
        })
        if truthy(
            @host.checked(() => {
              v(
                !truthy(
                  call(observations, "some", [
                    v(fn(e : V) -> V {
                      return v(same(prop(e, "sha256"), sha256))
                    }),
                  ]),
                ),
              )
            }),
          ) {
          @host.checked(() => {
            call(observations, "push", [
              obj([("observation", report), ("sha256", sha256)]),
            ])
          })
          |> ignore
        }
        @host.checked(() => put(row, "report", report)) |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let e = thrown
          @host.checked(() => optional_method(signal, "throwIfAborted", []))
          |> ignore
          @host.checked(() => put(row, "error", prop(e, "message"))) |> ignore
        }
      }
    }
    @host.checked(() => optional_method(signal, "throwIfAborted", [])) |> ignore
    let log : V = @host.checked(() => {
      if truthy(prop(observations, "length")) {
        merge([
          obj([]),
          prop(doc, "log"),
          obj([
            (
              "schema",
              if truthy(
                  call(
                    sequence([
                      prop(prop(api_bindings, "dependency_5"), "INTENT"),
                      prop(prop(api_bindings, "dependency_5"), "RELATIONS"),
                      prop(prop(api_bindings, "dependency_0"), "STUDIO"),
                      prop(prop(api_bindings, "dependency_0"), "PARAMETRIC"),
                      prop(prop(api_bindings, "dependency_0"), "ASSISTED"),
                      prop(prop(api_bindings, "dependency_0"), "CONSTRAINED"),
                      prop(prop(api_bindings, "dependency_0"), "LINKED"),
                      prop(prop(api_bindings, "dependency_0"), "CONTEXTUAL"),
                      prop(prop(api_bindings, "dependency_0"), "MATED"),
                      prop(prop(api_bindings, "dependency_0"), "PLANNED"),
                      prop(prop(api_bindings, "dependency_0"), "GEOMETRIC"),
                    ]),
                    "includes",
                    [prop(prop(doc, "log"), "schema")],
                  ),
                ) {
                prop(prop(doc, "log"), "schema")
              } else {
                prop(prop(api_bindings, "dependency_5"), "REVIEW")
              },
            ),
            ("observations", call(observations, "slice", [v(-256.0)])),
          ]),
        ])
      } else {
        prop(doc, "log")
      }
    })
    return obj([
      (
        "doc",
        merge([
          obj([]),
          doc,
          obj([
            ("log", log),
            ("reviews", reviews),
            (
              "balances",
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "balances"), [
                  prop(doc, "state"),
                  view,
                  reviews,
                ])
              }),
            ),
          ]),
        ]),
      ),
      ("view", selected),
    ])
  })
}

///|
fn candidate(doc : V, view : V, actions : V, options : V) -> V {
  promise(() => {
    let next : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "revise"), [
        doc,
        actions,
        prop(prop(doc, "log"), "head"),
      ])
    })
    let affected : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "impacts"), [
        prop(doc, "state"),
        prop(next, "state"),
      ])
    })
    let targets : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_5"), "affectedChecks"), [
        prop(next, "state"),
        affected,
      ])
    })
    let scope : V = @host.checked(() => {
      coalesce(prop(options, "scope"), () => {
        opt(
          opt(
            call(actions, "find", [
              v(fn(a : V) -> V {
                return v(same(prop(a, "kind"), v("trialChoice")))
              }),
            ]),
            "proposal",
          ),
          "scope",
        )
      })
    })
    let focus : V = @host.checked(() => {
      sequence(
        spread([
          v(
            call(global_value("Array"), "from", [
              make(global_value("Set"), [
                sequence(
                  spread([
                    v(
                      call(global_value("Array"), "from", [
                        call(actions, "map", [
                          v(fn(a : V) -> V { return prop(a, "id") }),
                        ]),
                      ]),
                    ),
                    v(
                      call(global_value("Array"), "from", [
                        if truthy(v(scope)) {
                          invoke(
                            prop(
                              prop(api_bindings, "dependency_1"),
                              "participants",
                            ),
                            [v(scope)],
                          )
                        } else {
                          sequence([])
                        },
                      ]),
                    ),
                  ]).cast(),
                ),
              ]),
            ]),
          ),
        ]).cast(),
      )
    })
    let metadata_only : V = @host.checked(() => {
      call(actions, "every", [
        v(fn(a : V) -> V {
          return call(
            sequence([v("feature"), v("role"), v("datum"), v("decision")]),
            "includes",
            [prop(a, "kind")],
          )
        }),
      ])
    })
    let p : V = if truthy(metadata_only) {
      merge([obj([]), view, obj([("requested", sequence([]))])])
    } else {
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_6"), "project"), [
          prop(next, "state"),
          view,
          prop(options, "send"),
          focus,
        ])
      })
    }
    @host.checked(() => {
      optional_method(prop(options, "signal"), "throwIfAborted", [])
    })
    |> ignore
    let reviewed : V = wait(() => {
      review(
        next,
        p,
        merge([
          obj([]),
          options,
          obj([
            ("targets", targets),
            (
              "trial",
              invoke(prop(prop(api_bindings, "dependency_2"), "trialFor"), [
                actions,
              ]),
            ),
          ]),
        ]),
      )
    })
    let before : V = sequence([])
    for
      check in entries(
        call(actions, "filter", [
          v(fn(a : V) -> V { return v(same(prop(a, "kind"), v("measure"))) }),
        ]),
      ) {
      if truthy(
          @host.checked(() => {
            then_value(
              then_value(
                call(prop(view, "world"), "has", [prop(check, "id")]),
                () => call(prop(view, "world"), "has", [prop(check, "other")]),
              ),
              () => {
                v(
                  !truthy(
                    call(prop(prop(doc, "state"), "checks"), "some", [
                      v(fn(c : V) -> V {
                        return v(
                          same(
                            invoke(
                              prop(
                                prop(api_bindings, "dependency_5"),
                                "checkKey",
                              ),
                              [c],
                            ),
                            invoke(
                              prop(
                                prop(api_bindings, "dependency_5"),
                                "checkKey",
                              ),
                              [check],
                            ),
                          ),
                        )
                      }),
                    ]),
                  ),
                )
              },
            )
          }),
        ) {
        call(before, "push", [
          prop(wait(() => inspect(doc, view, check, options)), "row"),
        ])
        |> ignore
      }
    }
    return @host.checked(() => {
      obj([
        ("next", prop(reviewed, "doc")),
        ("p", p),
        ("targets", targets),
        ("before", before),
        (
          "coverage",
          invoke(prop(prop(api_bindings, "dependency_3"), "coverage"), [
            prop(next, "state"),
            affected,
            view,
            p,
          ]),
        ),
      ])
    })
  })
}

///|
fn inspect(doc : V, view : V, check : V, options : V) -> V {
  promise(() => {
    let mut check = check
    let mut options = options
    if truthy(
        @host.checked(() => {
          call(sequence([v("balance"), v("removeBalance")]), "includes", [
            prop(check, "kind"),
          ])
        }),
      ) {
      let actions : V = @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "trackActions"), [
          prop(doc, "state"),
          check,
        ])
      })
      let next : V = if truthy(prop(actions, "length")) {
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "revise"), [
            doc,
            actions,
            prop(prop(doc, "log"), "head"),
          ])
        })
      } else {
        doc
      }
      let targets : V = @host.checked(() => {
        if truthy(v(same(prop(check, "kind"), v("balance")))) {
          call(
            invoke(prop(prop(api_bindings, "dependency_1"), "dependencies"), [
              prop(next, "state"),
              check,
            ]),
            "filter",
            [global_value("Boolean")],
          )
        } else {
          sequence([])
        }
      })
      let p : V = if truthy(
          then_value(prop(targets, "length"), () => prop(view, "large")),
        ) {
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_6"), "project"), [
            prop(next, "state"),
            view,
            prop(options, "send"),
            invoke(prop(prop(api_bindings, "dependency_1"), "participants"), [
              check,
            ]),
          ])
        })
      } else {
        view
      }
      let result_value : V = wait(() => {
        review(next, p, merge([obj([]), options, obj([("targets", targets)])]))
      })
      return @host.checked(() => {
        merge([
          obj([]),
          result_value,
          obj([
            (
              "row",
              if truthy(prop(targets, "length")) {
                invoke(entry_for.val, [
                  prop(result_value, "doc"),
                  lookup(targets, v(0)),
                ])
              } else {
                obj([])
              },
            ),
          ]),
        ])
      })
    }
    if truthy(v(same(prop(check, "kind"), v("retire")))) {
      let next : V = wait(() => {
        invoke(prop(prop(api_bindings, "dependency_5"), "revise"), [
          doc,
          sequence([check]),
          prop(prop(doc, "log"), "head"),
        ])
      })
      return merge([
        obj([]),
        wait(() => review(next, view, undef())),
        obj([("row", obj([]))]),
      ])
    }
    if truthy(
        then_value(v(same(prop(check, "kind"), v("measure"))), () => {
          v(same(prop(check, "purpose"), v("observe")))
        }),
      ) {
      let saved : V = @host.checked(() => {
        coalesce(
          call(prop(prop(doc, "state"), "checks"), "find", [
            v(fn(c : V) -> V {
              return v(
                same(
                  invoke(prop(prop(api_bindings, "dependency_5"), "checkKey"), [
                    c,
                  ]),
                  invoke(prop(prop(api_bindings, "dependency_5"), "checkKey"), [
                    check,
                  ]),
                ),
              )
            }),
          ]),
          () => reverse_goal(prop(doc, "state"), check),
        )
      })
      if truthy(saved) {
        @host.checked(() => {
          check = saved
          check
        })
        |> ignore
      }
      @host.checked(() => {
        options = merge([obj([]), options, obj([("replaceReverse", v(false))])])
        options
      })
      |> ignore
    }
    let existing : V = @host.checked(() => {
      call(prop(prop(doc, "state"), "checks"), "some", [
        v(fn(c : V) -> V { return invoke(same_value.val, [c, check]) }),
      ])
    })
    let reverse : V = @host.checked(() => {
      reverse_goal(prop(doc, "state"), check)
    })
    let actions : V = if truthy(
        then_value(prop(options, "replaceReverse"), () => reverse),
      ) {
      sequence([
        obj([
          ("kind", v("retire")),
          ("id", prop(reverse, "id")),
          ("other", prop(reverse, "other")),
        ]),
        check,
      ])
    } else {
      sequence([check])
    }
    let next : V = if truthy(
        then_value(existing, () => v(same(prop(actions, "length"), v(1)))),
      ) {
      doc
    } else {
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_5"), "revise"), [
          doc,
          actions,
          prop(prop(doc, "log"), "head"),
        ])
      })
    }
    let result_value : V = wait(() => {
      review(
        next,
        view,
        merge([
          obj([]),
          options,
          obj([("targets", sequence([check])), ("force", existing)]),
        ]),
      )
    })
    return @host.checked(() => {
      merge([
        obj([]),
        result_value,
        obj([("row", invoke(entry_for.val, [prop(result_value, "doc"), check]))]),
      ])
    })
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  previous_policy.val = v("placed-binary64-bvh-v1")
  same_value.val = v(fn(a : V, b : V) -> V {
    return v(
      same(
        call(global_value("JSON"), "stringify", [a]),
        call(global_value("JSON"), "stringify", [b]),
      ),
    )
  })
  entry_for.val = v(fn(doc : V, c : V) -> V {
    return optional_method(prop(doc, "reviews"), "find", [
      v(fn(row : V) -> V {
        return v(
          same(
            invoke(prop(prop(api_bindings, "dependency_5"), "checkKey"), [
              prop(row, "check"),
            ]),
            invoke(prop(prop(api_bindings, "dependency_5"), "checkKey"), [c]),
          ),
        )
      }),
    ])
  })
  obj([
    ("entryFor", entry_for.val),
    ("reverseGoal", v(reverse_goal)),
    ("detailMissing", v(detail_missing)),
    ("review", v(review)),
    ("candidate", v(candidate)),
    ("inspect", v(inspect)),
  ])
}
