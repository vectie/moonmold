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
  then_value,
  default_value,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let send : Ref[V] = Ref(undef())

///|
let faces : Ref[V] = Ref(undef())

///|
let run : Ref[V] = Ref(undef())

///|
let options : Ref[V] = Ref(undef())

///|
let move_value : Ref[V] = Ref(undef())

///|
fn open_value(arg_0 : V) -> V {
  promise(() => {
    let file : V = default_value(arg_0, () => {
      v("ui/workbench/design/example.json")
    })
    let doc : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
        invoke(prop(prop(api_bindings, "dependency_2"), "readFileSync"), [
          file,
          v("utf8"),
        ]),
      ])
    })
    return obj([
      ("doc", doc),
      (
        "view",
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "project"), [
            prop(doc, "state"),
            absent,
            send.val,
          ])
        }),
      ),
    ])
  })
}

///|
let datum : Ref[V] = Ref(undef())

///|
fn verify_planes(arg_0 : V, id : V, other : V) -> V {
  promise(() => {
    let group_1300 : V = arg_0
    let doc : V = prop(group_1300, "doc")
    let view : V = prop(group_1300, "view")
    let base : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
        doc,
        view,
        sequence([
          invoke(datum.val, [id, v(11.5)]),
          invoke(datum.val, [other, v(14.6)]),
          obj([("kind", v("role")), ("id", other), ("value", v("outline"))]),
        ]),
        options.val,
      ])
    })
    let check : V = obj([
      ("kind", v("axisGap")),
      ("id", id),
      ("other", other),
      ("basis", v("nominal")),
      ("axis", v("z")),
      ("footprint", sequence([v(-10.0), v(-10.0), v(10), v(10)])),
      ("name", v("LCD")),
      ("purpose", v("clearance")),
      ("minimum", v(3.1)),
    ])
    let initial : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
        prop(base, "next"),
        prop(base, "p"),
        check,
        options.val,
      ])
    })
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          prop(prop(prop(initial, "row"), "report"), "result"),
          "distance_mm",
        ),
        v(3.1),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(prop(prop(initial, "row"), "report"), "result"), "finding"),
        v("meets minimum"),
      ])
    })
    |> ignore
    let both : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
        prop(initial, "doc"),
        prop(initial, "view"),
        call(sequence([id, other]), "map", [
          v(fn(key : V) -> V {
            return invoke(move_value.val, [
              key,
              combine(
                prop(
                  prop(
                    prop(
                      invoke(
                        prop(prop(api_bindings, "dependency_3"), "occurrence"),
                        [prop(doc, "state"), key],
                      ),
                      "frame",
                    ),
                    "origin",
                  ),
                  "z",
                ),
                v(1.5),
              ),
              v("z"),
            ])
          }),
        ]),
        options.val,
      ])
    })
    let copy : V = {
      let pending_item = invoke(
        prop(prop(api_bindings, "dependency_4"), "review"),
        [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
              call(global_value("JSON"), "stringify", [
                prop(prop(both, "next"), "log"),
              ]),
            ])
          }),
          prop(both, "p"),
        ],
      )
      wait(() => pending_item)
    }
    let result_value : V = @host.checked(() => {
      prop(
        invoke(prop(prop(api_bindings, "dependency_4"), "entryFor"), [
          prop(copy, "doc"),
          check,
        ]),
        "report",
      )
    })
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(result_value, "policy"),
        prop(prop(api_bindings, "dependency_8"), "POLICY"),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        call(prop(prop(result_value, "result"), "planes"), "map", [
          v(fn(x : V) -> V { return prop(x, "level") }),
        ]),
        sequence([v(13), v(16.1)]),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(result_value, "result"), "distance_mm"),
        v(3.1),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(prop(prop(result_value, "result"), "assessment"), "margin"),
        v(0),
      ])
    })
    |> ignore
    for minimum in entries(sequence([v(3.0999), v(3.1001), v(3.3)])) {
      let group_2531 : V = wait(() => {
        invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
          prop(copy, "doc"),
          prop(both, "p"),
          merge([obj([]), check, obj([("minimum", minimum)])]),
          options.val,
        ])
      })
      let row : V = prop(group_2531, "row")
      @host.checked(() => {
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(prop(prop(row, "report"), "result"), "finding"),
          if truthy(v(number(minimum) > 3.1)) {
            v("below minimum")
          } else {
            v("meets minimum")
          },
        ])
      })
      |> ignore
    }
    let old : V = @host.checked(() => {
      invoke(global_value("structuredClone"), [
        prop(prop(initial, "doc"), "log"),
      ])
    })
    let entry : V = lookup(prop(old, "observations"), v(0))
    @host.checked(() => {
      put(prop(entry, "observation"), "policy", v("placed-binary64-bvh-v1"))
    })
    |> ignore
    @host.checked(() => {
      put(
        prop(prop(entry, "observation"), "result"),
        "finding",
        v("below minimum"),
      )
    })
    |> ignore
    put(
      entry,
      "sha256",
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_3"), "digest"), [
          call(global_value("JSON"), "stringify", [prop(entry, "observation")]),
        ])
      }),
    )
    |> ignore
    let historic : V = {
      let pending_item = invoke(
        prop(prop(api_bindings, "dependency_4"), "review"),
        [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
              call(global_value("JSON"), "stringify", [old]),
            ])
          }),
          prop(base, "p"),
        ],
      )
      wait(() => pending_item)
    }
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          prop(
            prop(
              lookup(
                prop(prop(prop(historic, "doc"), "log"), "observations"),
                v(0),
              ),
              "observation",
            ),
            "result",
          ),
          "finding",
        ),
        v("below minimum"),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          invoke(prop(prop(api_bindings, "dependency_4"), "entryFor"), [
            prop(historic, "doc"),
            check,
          ]),
          "report",
        ),
        undef(),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          invoke(prop(prop(api_bindings, "dependency_4"), "entryFor"), [
            prop(historic, "doc"),
            check,
          ]),
          "legacyAxis",
        ),
        v(true),
      ])
    })
    |> ignore
    undef()
  })
}

///|
let range : Ref[V] = Ref(undef())

///|
let rule : Ref[V] = Ref(undef())

///|
fn desk(arg_0 : V) -> V {
  promise(() => {
    let tolerance : V = default_value(arg_0, () => absent)
    let group_4705 : V = wait(() => open_value(undef()))
    let doc : V = prop(group_4705, "doc")
    let view : V = prop(group_4705, "view")
    let base : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
        doc,
        view,
        sequence([
          invoke(move_value.val, [v("i2"), v(7)]),
          invoke(move_value.val, [v("i3"), v(85)]),
        ]),
        options.val,
      ])
    })
    let saved : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
        prop(base, "next"),
        prop(base, "p"),
        range.val,
        options.val,
      ])
    })
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        prop(prop(saved, "doc"), "balances"),
        sequence([]),
      ])
    })
    |> ignore
    return @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
        prop(saved, "doc"),
        prop(saved, "view"),
        merge([obj([]), rule.val, obj([("tolerance", tolerance)])]),
        options.val,
      ])
    })
  })
}

///|
let fixed : Ref[V] = Ref(undef())

///|
fn shifted_desk(arg_0 : V) -> V {
  promise(() => {
    let tolerance : V = default_value(arg_0, () => absent)
    let group_7857 : V = wait(() => desk(tolerance))
    let doc : V = prop(group_7857, "doc")
    let view : V = prop(group_7857, "view")
    let group_7904 : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
        doc,
        view,
        sequence([invoke(move_value.val, [v("i4"), v(22)])]),
        options.val,
      ])
    })
    let next : V = prop(group_7904, "next")
    let p : V = prop(group_7904, "p")
    return obj([("doc", next), ("view", p)])
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  send.val = v(fn(__value : V, body : V) -> V {
    promise(() => {
      return call(global_value("JSON"), "parse", [
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_6"), "nativePreview"), [
            call(global_value("process"), "cwd", []),
            body,
          ])
        }),
      ])
    })
  })
  faces.val = v(fn(p : V) -> V {
    return call(prop(p, "triangles"), "map", [
      v(fn(t : V) -> V {
        return call(t, "map", [
          v(fn(i : V) -> V { return lookup(prop(p, "vertices"), i) }),
        ])
      }),
    ])
  })
  run.val = v(fn(v_value : V, c : V) -> V {
    return invoke(prop(prop(api_bindings, "dependency_7"), "inspectSurfaces"), [
      invoke(faces.val, [call(prop(v_value, "world"), "get", [prop(c, "id")])]),
      invoke(faces.val, [
        call(prop(v_value, "world"), "get", [prop(c, "other")]),
      ]),
      c,
    ])
  })
  options.val = obj([("send", send.val), ("run", run.val)])
  move_value.val = v(fn(id : V, value : V, arg_2 : V) -> V {
    let field : V = default_value(arg_2, () => v("x"))
    return obj([
      ("kind", v("move")),
      ("id", id),
      ("field", field),
      ("value", value),
    ])
  })
  datum.val = v(fn(id : V, level : V) -> V {
    return obj([
      ("kind", v("datum")),
      ("id", id),
      ("level", level),
      ("axis", v("z")),
      ("name", id),
      ("extent", sequence([v(-12.0), v(-12.0), v(12), v(12)])),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "declared decimal comparisons survive translation, source recovery and explicit remeasurement",
    ),
    v(fn() -> V {
      promise(() => {
        return verify_planes(wait(() => open_value(undef())), v("i2"), v("i3"))
      })
    }),
  ])
  |> ignore
  if truthy(
      v(
        same(
          prop(prop(global_value("process"), "env"), "MOONMOLD_ASSEMBLY_TRIAL"),
          v("1"),
        ),
      ),
    ) {
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("Aqua R03 translation leaves the illustrative nominal gap at 3.10 mm"),
      v(fn() -> V {
        promise(() => {
          return verify_planes(
            wait(() => open_value(v(".tmp/aqua.json"))),
            v("i5"),
            v("i15"),
          )
        })
      }),
    ])
    |> ignore
  }
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v("numeric ambiguity is separate from lower, upper and preferred limits"),
    v(fn() -> V {
      let c : V = obj([
        ("kind", v("range")),
        ("purpose", v("clearance")),
        ("minimum", v(3.1)),
        ("maximum", v(4.1)),
        ("preferred", v(4)),
      ])
      call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
        v(fn() -> V {
          return invoke(prop(prop(api_bindings, "dependency_8"), "ticks"), [
            v(1.00000000001),
          ])
        }),
      ])
      |> ignore
      for bound in entries(sequence([v(3.1), v(4.1)])) {
        let r : V = invoke(
          prop(prop(api_bindings, "dependency_7"), "interpret"),
          [
            obj([
              ("distance_mm", bound),
              ("relation", v("unknown")),
              ("a", obj([("point", sequence([v(1), v(2), v(3)]))])),
              (
                "b",
                obj([("point", sequence([v(1), v(2), combine(v(3), bound)]))]),
              ),
            ]),
            c,
          ],
        )
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(prop(r, "assessment"), "status"),
          v("uncertain"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            invoke(prop(prop(api_bindings, "dependency_8"), "criterion"), [
              c, bound,
            ]),
            "status",
          ),
          v("within"),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          invoke(prop(prop(api_bindings, "dependency_8"), "criterion"), [
            c,
            v(4.10000001),
            v(1.0e-13),
          ]),
          "status",
        ),
        v("above"),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
        prop(
          invoke(prop(prop(api_bindings, "dependency_8"), "criterion"), [
            c,
            v(3.09999999),
            v(1.0e-13),
          ]),
          "status",
        ),
        v("below"),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  range.val = obj([
    ("kind", v("range")),
    ("id", v("i2")),
    ("other", v("i3")),
    ("purpose", v("clearance")),
    ("minimum", v(70)),
    ("maximum", v(73)),
    ("preferred", v(70)),
  ])
  rule.val = obj([
    ("kind", v("balance")),
    ("id", v("i2")),
    ("other", v("i3")),
    ("middle", v("i4")),
    ("axis", v("x")),
    ("tolerance", absent),
  ])
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "ordered balance needs all three measurements and survives common translation",
    ),
    v(fn() -> V {
      promise(() => {
        let group_5134 : V = wait(() => desk(v(0)))
        let doc : V = prop(group_5134, "doc")
        let view : V = prop(group_5134, "view")
        let group_5173 : V = prop(doc, "balances")
        let b : V = opt(group_5173, "0")
        let duplicate : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "revise"), [
            doc,
            sequence([
              merge([
                obj([]),
                range.val,
                obj([("id", v("i3")), ("other", v("i2"))]),
              ]),
            ]),
            prop(prop(doc, "log"), "head"),
          ])
        })
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            lookup(
              prop(
                prop(
                  wait(() => {
                    invoke(prop(prop(api_bindings, "dependency_4"), "review"), [
                      duplicate, view,
                    ])
                  }),
                  "doc",
                ),
                "balances",
              ),
              v(0),
            ),
            "problem",
          ),
          v("ambiguous"),
        ])
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(b, "status"),
            v("within"),
            call(global_value("JSON"), "stringify", [b]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              sequence([prop(b, "left"), prop(b, "right")]),
              sequence([v(5), v(5)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
            call(prop(b, "bindings"), "every", [
              v(fn(x : V) -> V {
                return then_value(prop(x, "mesh"), () => prop(x, "definition"))
              }),
            ]),
          ])
        })
        |> ignore
        let group_5573 : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
            doc,
            view,
            sequence([invoke(move_value.val, [v("i4"), v(22)])]),
            options.val,
          ])
        })
        let next : V = prop(group_5573, "next")
        let p : V = prop(group_5573, "p")
        let copy : V = prop(
          {
            let pending_item = invoke(
              prop(prop(api_bindings, "dependency_4"), "review"),
              [
                wait(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_3"), "openDesign"),
                    [
                      call(global_value("JSON"), "stringify", [
                        prop(next, "log"),
                      ]),
                    ],
                  )
                }),
                p,
              ],
            )
            wait(() => pending_item)
          },
          "doc",
        )
        let group_5737 : V = prop(copy, "balances")
        let c : V = opt(group_5737, "0")
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              sequence([
                prop(c, "status"),
                prop(c, "left"),
                prop(c, "right"),
                prop(c, "difference"),
                prop(c, "offset"),
              ]),
              sequence([v("outside"), v(7), v(3), v(4), v(2)]),
            ],
          )
        })
        |> ignore
        let shifted : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
            copy,
            p,
            sequence([
              invoke(move_value.val, [v("i2"), v(9)]),
              invoke(move_value.val, [v("i3"), v(87)]),
              invoke(move_value.val, [v("i4"), v(24)]),
            ]),
            options.val,
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              merge([
                obj([]),
                lookup(prop(prop(shifted, "next"), "balances"), v(0)),
                obj([("bindings", prop(c, "bindings"))]),
              ]),
              c,
            ],
          )
        })
        |> ignore
        let changed : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
            copy,
            p,
            merge([obj([]), range.val, obj([("minimum", v(69))])]),
            merge([
              obj([]),
              options.val,
              obj([
                (
                  "run",
                  v(fn() -> V {
                    return call(
                      prop(prop(api_bindings, "dependency_1"), "default"),
                      "fail",
                      [v("unexpected search")],
                    )
                  }),
                ),
              ]),
            ]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(lookup(prop(prop(changed, "doc"), "balances"), v(0)), "goal"),
              "minimum",
            ),
            v(69),
          ])
        })
        |> ignore
        let lost : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
            copy,
            p,
            obj([("kind", v("retire")), ("id", v("i2")), ("other", v("i4"))]),
            options.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(prop(lost, "doc"), "balances"), v(0)), "problem"),
            v("missing"),
          ])
        })
        |> ignore
        let restored : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
            prop(lost, "doc"),
            p,
            merge([obj([]), rule.val, obj([("tolerance", v(4))])]),
            options.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              lookup(prop(prop(restored, "doc"), "balances"), v(0)),
              "status",
            ),
            v("within"),
          ])
        })
        |> ignore
        let free : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
            copy,
            p,
            rule.val,
            options.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(prop(free, "doc"), "balances"), v(0)), "status"),
            v("preference"),
          ])
        })
        |> ignore
        let group_6732 : V = rule.val
        let _tolerance : V = prop(group_6732, "tolerance")
        let identity : V = without(group_6732, ["tolerance"])
        let removed : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
            prop(free, "doc"),
            p,
            merge([obj([]), identity, obj([("kind", v("removeBalance"))])]),
            options.val,
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(prop(removed, "doc"), "balances"), sequence([])],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(prop(removed, "doc"), "state"), "checks"), "length"),
            v(3),
          ])
        })
        |> ignore
        wait(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "rejects", [
            invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
              call(global_value("JSON"), "stringify", [
                merge([
                  obj([]),
                  prop(doc, "log"),
                  obj([("schema", v("moonmold.editable-design.v3"))]),
                ]),
              ]),
            ]),
            make(global_value("RegExp"), [v("v4"), v("")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "incompatible roles, crossed supports and absent common coverage stay unresolved",
    ),
    v(fn() -> V {
      promise(() => {
        let group_7234 : V = wait(() => desk(undef()))
        let doc : V = prop(group_7234, "doc")
        let view : V = prop(group_7234, "view")
        for
          element_7277 in entries(
            sequence([
              sequence([
                obj([
                  ("kind", v("role")),
                  ("id", v("i4")),
                  ("value", v("outline")),
                ]),
                v("roles"),
              ]),
              sequence([invoke(move_value.val, [v("i4"), v(110)]), v("order")]),
              sequence([
                invoke(move_value.val, [v("i4"), v(110), v("y")]),
                v("coverage"),
              ]),
            ]),
          ) {
          let group_7277 : V = element_7277
          let action : V = opt(group_7277, "0")
          let problem : V = opt(group_7277, "1")
          let result_value : V = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
              doc,
              view,
              sequence([action]),
              options.val,
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(
                lookup(prop(prop(result_value, "next"), "balances"), v(0)),
                "problem",
              ),
              problem,
            ])
          })
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  fixed.val = invoke(prop(prop(api_bindings, "dependency_10"), "movement"), [
    rule.val,
    sequence([v("i2"), v("i3")]),
    v(0.25),
    v("independent"),
  ])
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "movement scope filters legacy groups before projection and rejects out-of-scope edits on reimport",
    ),
    v(fn() -> V {
      promise(() => {
        let group_8136 : V = wait(() => shifted_desk(undef()))
        let doc : V = prop(group_8136, "doc")
        let restore : V = @host.checked(() => {
          obj([
            ("name", v("Restore")),
            (
              "actions",
              sequence([
                merge([
                  obj([]),
                  invoke(move_value.val, [v("i4"), v(20)]),
                  obj([("from", v(22))]),
                ]),
              ]),
            ),
          ])
        })
        let legs : V = @host.checked(() => {
          obj([
            ("name", v("Legs")),
            (
              "actions",
              sequence([
                merge([
                  obj([]),
                  invoke(move_value.val, [v("i2"), v(9)]),
                  obj([("from", v(7))]),
                ]),
                merge([
                  obj([]),
                  invoke(move_value.val, [v("i3"), v(87)]),
                  obj([("from", v(85))]),
                ]),
              ]),
            ),
          ])
        })
        let old : V = obj([
          ("schema", prop(prop(api_bindings, "dependency_9"), "GROUP")),
          ("parent", prop(prop(doc, "log"), "head")),
          ("alternatives", sequence([restore, legs])),
        ])
        let group_8508 : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_9"), "restrictGroup"), [
            doc,
            old,
            fixed.val,
          ])
        })
        let proposal : V = prop(group_8508, "proposal")
        let excluded : V = prop(group_8508, "excluded")
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [excluded, sequence([v("Restore")])],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              invoke(prop(prop(api_bindings, "dependency_9"), "alternatives"), [
                proposal, doc,
              ]),
              "length",
            ),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              invoke(prop(prop(api_bindings, "dependency_9"), "alternatives"), [
                old, doc,
              ]),
              "length",
            ),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(
                invoke(
                  prop(prop(api_bindings, "dependency_9"), "restrictGroup"),
                  [
                    doc,
                    old,
                    merge([
                      obj([]),
                      fixed.val,
                      obj([("movable", sequence([v("i4")]))]),
                    ]),
                  ],
                ),
                "excluded",
              ),
              sequence([v("Legs")]),
            ],
          )
        })
        |> ignore
        for
          action in entries(
            sequence([
              lookup(prop(restore, "actions"), v(0)),
              merge([
                obj([]),
                invoke(move_value.val, [v("i2"), v(9), v("y")]),
                obj([("from", v(5))]),
              ]),
              obj([
                ("kind", v("parameter")),
                ("id", v("i2")),
                ("field", v(0)),
                ("from", v(8)),
                ("value", v(9)),
              ]),
            ]),
          ) {
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(prop(api_bindings, "dependency_9"), "alternatives"),
                    [
                      merge([
                        obj([]),
                        proposal,
                        obj([
                          (
                            "alternatives",
                            sequence([
                              obj([
                                ("name", v("illegal")),
                                ("actions", sequence([action])),
                              ]),
                            ]),
                          ),
                        ]),
                      ]),
                      doc,
                    ],
                  )
                }),
                make(global_value("RegExp"), [v("Fixed"), v("")]),
              ],
            )
          })
          |> ignore
        }
        for
          scope in entries(
            sequence([
              merge([obj([]), fixed.val, obj([("shift", v(-1.0))])]),
              merge([obj([]), fixed.val, obj([("mode", v("script"))])]),
              merge([
                obj([]),
                fixed.val,
                obj([("movable", sequence([v("i2"), v("i4")]))]),
              ]),
              merge([obj([]), fixed.val, obj([("extra", v(true))])]),
            ]),
          ) {
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "throws",
              [
                v(fn() -> V {
                  return invoke(
                    prop(prop(api_bindings, "dependency_9"), "alternatives"),
                    [merge([obj([]), proposal, obj([("scope", scope)])]), doc],
                  )
                }),
              ],
            )
          })
          |> ignore
        }
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "throws", [
            v(fn() -> V {
              return invoke(
                prop(prop(api_bindings, "dependency_9"), "restrictGroup"),
                [
                  doc,
                  merge([obj([]), old, obj([("parent", v("stale"))])]),
                  fixed.val,
                ],
              )
            }),
            make(global_value("RegExp"), [v("Stale"), v("")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "intersect permitted moves with range, fit, preference and worst-case balance",
    ),
    v(fn() -> V {
      promise(() => {
        let group_9817 : V = wait(() => shifted_desk(undef()))
        let doc : V = prop(group_9817, "doc")
        let view : V = prop(group_9817, "view")
        let group_9862 : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_11"), "plan"), [
            doc,
            fixed.val,
          ])
        })
        let interval : V = prop(group_9862, "interval")
        let proposal : V = prop(group_9862, "proposal")
        let current_value : V = prop(group_9862, "current")
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [interval, sequence([v(70.5), v(72.5)])],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(current_value, "span"), "margin"),
            v(-0.5),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(prop(current_value, "span"), "shifts"),
              sequence([v(0.25), v(-0.25)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(prop(proposal, "alternatives"), "map", [
                v(fn(x : V) -> V {
                  return call(prop(x, "actions"), "map", [
                    v(fn(a : V) -> V { return prop(a, "value") }),
                  ])
                }),
              ]),
              sequence([
                sequence([v(8.75), v(87.25)]),
                sequence([v(8.25), v(87.75)]),
              ]),
            ],
          )
        })
        |> ignore
        let rows : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_12"), "compare"), [
            doc,
            view,
            proposal,
            options.val,
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              call(rows, "map", [
                v(fn(row : V) -> V {
                  return prop(lookup(prop(row, "balances"), v(0)), "gap")
                }),
              ]),
              sequence([v(70.5), v(71.5)]),
            ],
          )
        })
        |> ignore
        for element_10366 in entries(call(rows, "entries", [])) {
          let group_10366 : V = element_10366
          let i : V = opt(group_10366, "0")
          let row : V = opt(group_10366, "1")
          let trial : V = @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_11"), "evaluate"), [
              lookup(prop(row, "balances"), v(0)),
              fixed.val,
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(trial, "span"), "margin"),
              i,
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(prop(trial, "balance"), "difference"),
              v(0.5),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(trial, "passes"),
              v(true),
            ])
          })
          |> ignore
        }
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(
                prop(
                  invoke(
                    prop(prop(api_bindings, "dependency_3"), "occurrence"),
                    [prop(doc, "state"), v("i4")],
                  ),
                  "frame",
                ),
                "origin",
              ),
              "x",
            ),
            v(22),
          ])
        })
        |> ignore
        let linked : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_11"), "plan"), [
            doc,
            merge([obj([]), fixed.val, obj([("mode", v("linked"))])]),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [prop(linked, "interval"), sequence([v(70), v(73)])],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(linked, "current"), "span"), "margin"),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(linked, "current"), "balance"), "difference"),
            v(4.5),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              invoke(prop(prop(api_bindings, "dependency_11"), "plan"), [
                doc,
                merge([
                  obj([]),
                  fixed.val,
                  obj([("movable", sequence([v("i4")]))]),
                ]),
              ]),
              "conflict",
            ),
            v("fixed"),
          ])
        })
        |> ignore
        let center : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_11"), "plan"), [
            doc,
            merge([
              obj([]),
              fixed.val,
              obj([("mode", v("linked")), ("movable", sequence([v("i4")]))]),
            ]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(center, "proposal"), "alternatives"), "length"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              lookup(
                prop(
                  lookup(prop(prop(center, "proposal"), "alternatives"), v(0)),
                  "actions",
                ),
                v(0),
              ),
              "value",
            ),
            v(20),
          ])
        })
        |> ignore
        for id in entries(sequence([v("i2"), v("i3")])) {
          let single : V = @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_11"), "plan"), [
              doc,
              merge([obj([]), fixed.val, obj([("movable", sequence([id]))])]),
            ])
          })
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "deepEqual",
              [
                call(prop(prop(single, "proposal"), "alternatives"), "map", [
                  v(fn(a : V) -> V {
                    return call(prop(a, "actions"), "map", [
                      v(fn(x : V) -> V { return prop(x, "id") }),
                    ])
                  }),
                ]),
                sequence([sequence([id]), sequence([id])]),
              ],
            )
          })
          |> ignore
        }
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              invoke(prop(prop(api_bindings, "dependency_11"), "plan"), [
                doc,
                merge([obj([]), fixed.val, obj([("shift", v(1))])]),
              ]),
              "conflict",
            ),
            v("span"),
          ])
        })
        |> ignore
        let exact : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
            doc,
            view,
            merge([obj([]), rule.val, obj([("tolerance", v(0))])]),
            options.val,
          ])
        })
        for mode in entries(sequence([v("independent"), v("linked")])) {
          let impossible : V = @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_11"), "plan"), [
              prop(exact, "doc"),
              merge([obj([]), fixed.val, obj([("mode", mode)])]),
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(impossible, "conflict"),
              v("difference"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
              prop(impossible, "required"),
              v(0.5),
            ])
          })
          |> ignore
        }
        let bound : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
            doc,
            view,
            merge([obj([]), rule.val, obj([("tolerance", v(0.5))])]),
            options.val,
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(
                invoke(prop(prop(api_bindings, "dependency_11"), "plan"), [
                  prop(bound, "doc"),
                  fixed.val,
                ]),
                "interval",
              ),
              sequence([v(70.5), v(72.5)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              invoke(prop(prop(api_bindings, "dependency_11"), "plan"), [
                prop(bound, "doc"),
                merge([
                  obj([]),
                  fixed.val,
                  obj([("movable", sequence([v("i2")]))]),
                ]),
              ]),
              "conflict",
            ),
            v("fixed"),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "scoped choice binds evidence to the selected revision, keeps live reuse and reruns on changed positions",
    ),
    v(fn() -> V {
      promise(() => {
        let group_12154 : V = wait(() => shifted_desk(undef()))
        let doc : V = prop(group_12154, "doc")
        let view : V = prop(group_12154, "view")
        let group_12199 : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_11"), "plan"), [
            doc,
            fixed.val,
          ])
        })
        let proposal : V = prop(group_12199, "proposal")
        let group_12240 : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_12"), "compare"), [
            doc,
            view,
            proposal,
            options.val,
          ])
        })
        let first : V = opt(group_12240, "0")
        let actions : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_12"), "selectionActions"),
            [first, v("Nearest preference with no negative margin")],
          )
        })
        let choice : V = @host.checked(() => call(actions, "at", [v(-1.0)]))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(choice, "kind"),
            v("trialChoice"),
          ])
        })
        |> ignore
        let result_value : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
            doc,
            view,
            actions,
            merge([
              obj([]),
              options.val,
              obj([
                (
                  "run",
                  v(fn() -> V {
                    return call(
                      prop(prop(api_bindings, "dependency_1"), "default"),
                      "fail",
                      [v("must reuse")],
                    )
                  }),
                ),
              ]),
            ]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            call(prop(prop(result_value, "next"), "reviews"), "every", [
              v(fn(x : V) -> V { return v(!same(prop(x, "report"), absent)) }),
            ]),
            v(true),
          ])
        })
        |> ignore
        let chapter : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "continueDesign"), [
            prop(result_value, "next"),
          ])
        })
        let saved : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
            call(global_value("JSON"), "stringify", [prop(chapter, "log")]),
          ])
        })
        let recovered : V = prop(
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "review"), [
              saved,
              prop(result_value, "p"),
            ])
          }),
          "doc",
        )
        let recorded : V = @host.checked(() => {
          call(
            prop(
              call(
                prop(
                  call(prop(prop(saved, "log"), "chapters"), "at", [v(-1.0)]),
                  "changes",
                ),
                "at",
                [v(-1.0)],
              ),
              "actions",
            ),
            "at",
            [v(-1.0)],
          )
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [recorded, choice],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              prop(
                invoke(prop(prop(api_bindings, "dependency_13"), "rerun"), [
                  recovered, recorded,
                ]),
                "current",
              ),
              prop(recorded, "trial"),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(
                prop(
                  prop(
                    invoke(prop(prop(api_bindings, "dependency_13"), "rerun"), [
                      recovered,
                      recorded,
                      v("linked"),
                    ]),
                    "current",
                  ),
                  "outcome",
                ),
                "span",
              ),
              "margin",
            ),
            v(0.5),
          ])
        })
        |> ignore
        let moved : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
            recovered,
            prop(result_value, "p"),
            sequence([invoke(move_value.val, [v("i4"), v(23)])]),
            options.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(
                prop(
                  prop(
                    invoke(prop(prop(api_bindings, "dependency_13"), "rerun"), [
                      prop(moved, "next"),
                      recorded,
                    ]),
                    "current",
                  ),
                  "outcome",
                ),
                "balance",
              ),
              "difference",
            ),
            v(2.5),
          ])
        })
        |> ignore
        let updated : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
            prop(moved, "next"),
            prop(moved, "p"),
            merge([obj([]), range.val, obj([("minimum", v(69))])]),
            options.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              invoke(prop(prop(api_bindings, "dependency_13"), "rerun"), [
                prop(updated, "doc"),
                recorded,
              ]),
              "changed",
            ),
            v(true),
          ])
        })
        |> ignore
        let replaced : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
            recovered,
            prop(result_value, "p"),
            sequence([
              obj([
                ("kind", v("parameter")),
                ("id", v("i4")),
                ("field", v(0)),
                ("value", v(59)),
              ]),
            ]),
            options.val,
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "deepEqual",
            [
              invoke(prop(prop(api_bindings, "dependency_13"), "rerun"), [
                prop(replaced, "next"),
                recorded,
              ]),
              obj([("rebind", v(true))]),
            ],
          )
        })
        |> ignore
        for
          mutate in entries(
            sequence([
              v(fn(a : V) -> V {
                return put(
                  prop(prop(prop(a, "trial"), "outcome"), "span"),
                  "margin",
                  v(2),
                )
              }),
              v(fn(a : V) -> V { return put(prop(a, "trial"), "left", v(6)) }),
              v(fn(a : V) -> V { return put(a, "kind", v("choice")) }),
              v(fn(a : V) -> V {
                return put(lookup(prop(a, "values"), v(1)), string(v(0)), v(72))
              }),
              v(fn(a : V) -> V {
                return put(prop(a, "trial"), "script", v("invalid"))
              }),
            ]),
          ) {
          let edits : V = @host.checked(() => {
            invoke(global_value("structuredClone"), [actions])
          })
          @host.checked(() => invoke(mutate, [call(edits, "at", [v(-1.0)])]))
          |> ignore
          wait(() => {
            call(
              prop(prop(api_bindings, "dependency_1"), "default"),
              "rejects",
              [
                invoke(prop(prop(api_bindings, "dependency_3"), "revise"), [
                  doc,
                  edits,
                  prop(prop(doc, "log"), "head"),
                ]),
              ],
            )
          })
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "boundary policy reinterprets legacy surface witnesses without overwriting their receipt",
    ),
    v(fn() -> V {
      promise(() => {
        let group_14175 : V = wait(() => desk(undef()))
        let doc : V = prop(group_14175, "doc")
        let view : V = prop(group_14175, "view")
        let log : V = @host.checked(() => {
          invoke(global_value("structuredClone"), [prop(doc, "log")])
        })
        let entry : V = @host.checked(() => {
          call(prop(log, "observations"), "find", [
            v(fn(e : V) -> V {
              return v(
                same(
                  prop(prop(prop(e, "observation"), "check"), "kind"),
                  v("range"),
                ),
              )
            }),
          ])
        })
        let o : V = prop(entry, "observation")
        @host.checked(() => put(o, "policy", v("placed-binary64-bvh-v1")))
        |> ignore
        @host.checked(() => {
          call(global_value("Reflect"), "deleteProperty", [
            prop(o, "result"),
            v("assessment"),
          ])
        })
        |> ignore
        @host.checked(() => {
          put(prop(o, "result"), "finding", v("below minimum"))
        })
        |> ignore
        put(
          entry,
          "sha256",
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "digest"), [
              call(global_value("JSON"), "stringify", [o]),
            ])
          }),
        )
        |> ignore
        let reopened : V = prop(
          {
            let pending_item = invoke(
              prop(prop(api_bindings, "dependency_4"), "review"),
              [
                wait(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_3"), "openDesign"),
                    [call(global_value("JSON"), "stringify", [log])],
                  )
                }),
                view,
              ],
            )
            wait(() => pending_item)
          },
          "doc",
        )
        let result_value : V = @host.checked(() => {
          prop(
            invoke(prop(prop(api_bindings, "dependency_4"), "entryFor"), [
              reopened,
              range.val,
            ]),
            "report",
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(result_value, "reinterpreted_from"), "sha256"),
            prop(entry, "sha256"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(result_value, "reinterpreted_from"), "finding"),
            v("below minimum"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(result_value, "result"), "assessment"), "status"),
            v("within"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(result_value, "result"), "assessment"), "margin"),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            call(global_value("JSON"), "stringify", [
              prop(prop(reopened, "log"), "observations"),
            ]),
            call(global_value("JSON"), "stringify", [prop(log, "observations")]),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "decimal translations and exact parity survive trial selection and replay",
    ),
    v(fn() -> V {
      promise(() => {
        let group_15122 : V = wait(() => shifted_desk(undef()))
        let doc : V = prop(group_15122, "doc")
        let view : V = prop(group_15122, "view")
        let decimal : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
            doc,
            view,
            merge([obj([]), range.val, obj([("preferred", v(70.8))])]),
            options.val,
          ])
        })
        let group_15272 : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_11"), "plan"), [
            prop(decimal, "doc"),
            fixed.val,
          ])
        })
        let proposal : V = prop(group_15272, "proposal")
        let group_15321 : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_12"), "compare"), [
            prop(decimal, "doc"),
            view,
            proposal,
            options.val,
          ])
        })
        let first : V = opt(group_15321, "0")
        let saved : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "revise"), [
            prop(decimal, "doc"),
            invoke(
              prop(prop(api_bindings, "dependency_12"), "selectionActions"),
              [first],
            ),
            prop(prop(prop(decimal, "doc"), "log"), "head"),
          ])
        })
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
            call(global_value("JSON"), "stringify", [prop(saved, "log")]),
          ])
        })
        |> ignore
        let odd : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
            doc,
            view,
            merge([
              obj([]),
              range.val,
              obj([
                ("minimum", v(70.000000001)),
                ("maximum", v(70.000000001)),
                ("preferred", absent),
              ]),
            ]),
            options.val,
          ])
        })
        let exact : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
            prop(odd, "doc"),
            view,
            merge([obj([]), rule.val, obj([("tolerance", v(0))])]),
            options.val,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              invoke(prop(prop(api_bindings, "dependency_11"), "plan"), [
                prop(exact, "doc"),
                merge([obj([]), fixed.val, obj([("shift", v(0))])]),
              ]),
              "conflict",
            ),
            v("grid"),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "native CAD scene trials preserve placed evidence while reusing local definitions across translations",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let group_15999 : V = wait(() => {
          invoke(prop(api_bindings, "load_0"), [])
        })
        let compile_native_scene : V = prop(group_15999, "compileNativeScene")
        let native_design_review : V = prop(group_15999, "nativeDesignReview")
        let group_16099 : V = wait(() => {
          invoke(prop(api_bindings, "load_1"), [])
        })
        let mkdtemp : V = prop(group_16099, "mkdtemp")
        let rm : V = prop(group_16099, "rm")
        let root : V = wait(() => {
          invoke(mkdtemp, [
            combine(
              call(global_value("process"), "cwd", []),
              v("/.moonmold-preview-"),
            ),
          ])
        })
        @host.checked(() => {
          call(t, "after", [
            v(fn() -> V {
              return invoke(rm, [
                root,
                obj([("recursive", v(true)), ("force", v(true))]),
              ])
            }),
          ])
        })
        |> ignore
        let source : V = @host.checked(() => {
          invoke(compile_native_scene, [
            call(global_value("JSON"), "parse", [
              invoke(prop(prop(api_bindings, "dependency_2"), "readFileSync"), [
                v("fixtures/primitive-pair.json"),
                v("utf8"),
              ]),
            ]),
          ])
        })
        let box : V = v(fn(id : V, x : V, width : V) -> V {
          return merge([
            obj([]),
            lookup(prop(source, "objects"), v(0)),
            obj([
              ("id", id),
              (
                "shape",
                sequence([
                  v("Move"),
                  obj([("x", x), ("y", v(0)), ("z", v(0))]),
                  sequence([v("Box"), width, v(50), v(24)]),
                ]),
              ),
            ]),
          ])
        })
        @host.checked(() => {
          put(
            source,
            "objects",
            sequence([
              invoke(box, [v("left"), v(7), v(8)]),
              merge([
                obj([]),
                invoke(box, [v("art"), v(5), v(1)]),
                obj([("presentation_only", v(true))]),
              ]),
              invoke(box, [v("right"), v(85), v(8)]),
              invoke(box, [v("middle"), v(22), v(60)]),
            ]),
          )
        })
        |> ignore
        let doc : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "openDesign"), [
            call(global_value("JSON"), "stringify", [source]),
          ])
        })
        let native : V = @host.checked(() => {
          obj([
            ("run", run.val),
            (
              "send",
              v(fn(__value : V, input : V) -> V {
                return invoke(native_design_review, [
                  root,
                  prop(input, "source"),
                ])
              }),
            ),
          ])
        })
        let view : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_5"), "project"), [
            prop(doc, "state"),
            absent,
            prop(native, "send"),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(view, "world"), "size"),
            v(3),
          ])
        })
        |> ignore
        let setup : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
            doc,
            view,
            merge([
              obj([]),
              range.val,
              obj([("id", v("i1")), ("other", v("i2"))]),
            ]),
            native,
          ])
        })
        let b : V = merge([
          obj([]),
          rule.val,
          obj([("id", v("i1")), ("middle", v("i3")), ("other", v("i2"))]),
        ])
        let tracked : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "inspect"), [
            prop(setup, "doc"),
            view,
            b,
            native,
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(lookup(prop(prop(tracked, "doc"), "balances"), v(0)), "offset"),
            v(2),
          ])
        })
        |> ignore
        let scope : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_10"), "movement"), [
            b,
            sequence([v("i1"), v("i2")]),
            v(0.25),
            v("independent"),
          ])
        })
        let group_17290 : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_11"), "plan"), [
            prop(tracked, "doc"),
            scope,
          ])
        })
        let proposal : V = prop(group_17290, "proposal")
        let group_17339 : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_12"), "compare"), [
            prop(tracked, "doc"),
            view,
            proposal,
            native,
          ])
        })
        let row : V = opt(group_17339, "0")
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(prop(row, "trial"), "outcome"), "span"), "margin"),
            v(0),
          ])
        })
        |> ignore
        let actions : V = @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_12"), "selectionActions"),
            [row],
          )
        })
        let selected : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
            prop(tracked, "doc"),
            view,
            actions,
            native,
          ])
        })
        let moved : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_4"), "candidate"), [
            prop(selected, "next"),
            prop(selected, "p"),
            sequence([invoke(move_value.val, [v("i3"), v(23)])]),
            native,
          ])
        })
        let rerun_trial : V = @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_13"), "rerun"), [
            prop(moved, "next"),
            call(actions, "at", [v(-1.0)]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(
              prop(prop(prop(rerun_trial, "current"), "outcome"), "balance"),
              "difference",
            ),
            v(2.5),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_1"), "default"),
            "notEqual",
            [
              prop(
                lookup(prop(prop(rerun_trial, "current"), "bindings"), v(1)),
                "mesh",
              ),
              prop(lookup(prop(prop(row, "trial"), "bindings"), v(1)), "mesh"),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
            prop(prop(prop(moved, "next"), "log"), "construction_release"),
            v(false),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
