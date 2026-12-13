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
  scalar,
}

///|
let api_bindings : V = obj([])

///|
fn compare(a : V, b : V) -> V {
  let group_336 : V = invoke(
    prop(prop(api_bindings, "dependency_4"), "nearest"),
    [a, b],
  )
  let best : V = prop(group_336, "best")
  let index_a : V = prop(group_336, "indexA")
  let index_b : V = prop(group_336, "indexB")
  let examined : V = prop(group_336, "examined")
  let mut min : V = global_value("Infinity")
  let mut pair : V = sequence([])
  let mut finished = false
  let mut i = v(0)
  while truthy(v(number(i) < scalar(a, "length"))) {
    defer {
      i = v(number(i) + 1.0)
    }
    for j = v(0)
        truthy(v(number(j) < scalar(b, "length")))
        j = v(number(j) + 1.0) {
      let d : V = prop(
        invoke(prop(prop(api_bindings, "dependency_5"), "trianglePair"), [
          lookup(a, i),
          lookup(b, j),
        ]),
        "distance",
      )
      if truthy(v(number(d) < number(min))) {
        ({
          min = d
          min
        })
        |> ignore
        ({
          pair = sequence([i, j])
          pair
        })
        |> ignore
      }
      if truthy(v(same(d, v(0)))) {
        finished = true
        break
      }
    }
    if finished {
      break
    }
  }
  call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
    sequence([prop(best, "distance"), index_a, index_b]),
    sequence(
      spread([sequence([min]), v(call(global_value("Array"), "from", [pair]))]).cast(),
    ),
  ])
  |> ignore
  return examined
}

///|
fn triangles(model : V) -> V {
  return call(prop(model, "parts"), "map", [
    v(fn(arg_0 : V) -> V {
      let group_812 : V = arg_0
      let r : V = prop(group_812, "triangle_range")
      return call(
        call(prop(model, "triangles"), "slice", [
          prop(r, "start"),
          combine(prop(r, "start"), prop(r, "count")),
        ]),
        "map",
        [
          v(fn(t : V) -> V {
            return call(t, "map", [
              v(fn(i : V) -> V { return lookup(prop(model, "vertices"), i) }),
            ])
          }),
        ],
      )
    }),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "indexed ties, small gaps at large offsets, near-coplanar and sparse over-budget inputs",
    ),
    v(fn() -> V {
      let strip : V = v(fn(z : V, n : V) -> V {
        return call(global_value("Array"), "from", [
          obj([("length", n)]),
          v(fn(__value : V, i : V) -> V {
            return sequence([
              sequence([combine(v(number(i) * 4.0), v(1000000)), v(0), z]),
              sequence([combine(v(number(i) * 4.0), v(1000000)), v(1), z]),
              sequence([
                combine(combine(v(number(i) * 4.0), v(1)), v(1000000)),
                v(1),
                combine(z, v(1.0e-14)),
              ]),
            ])
          }),
        ])
      })
      compare(
        invoke(strip, [v(0), v(75)]),
        call(invoke(strip, [v(1.0e-9), v(75)]), "reverse", []),
      )
      |> ignore
      let a : V = invoke(strip, [v(0), v(501)])
      let b : V = call(invoke(strip, [v(0), v(501)]), "reverse", [])
      let result_value : V = invoke(
        prop(prop(api_bindings, "dependency_4"), "nearest"),
        [a, b],
      )
      call(prop(prop(api_bindings, "dependency_1"), "default"), "deepEqual", [
        sequence([
          prop(result_value, "indexA"),
          prop(result_value, "indexB"),
          prop(prop(result_value, "best"), "distance"),
        ]),
        sequence([v(0), v(500), v(0)]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_1"), "default"), "ok", [
        v(number(prop(result_value, "examined")) < 250000.0),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
    v(
      "box relation is separate from the distance and open surfaces stay unknown",
    ),
    v(fn() -> V {
      let source : V = obj([
        ("input_format", v("obj")),
        ("units", v("mm")),
        ("name", v("cube")),
        (
          "text",
          invoke(prop(prop(api_bindings, "dependency_2"), "readFileSync"), [
            v("fixtures/reference-section-cube.obj"),
            v("utf8"),
          ]),
        ),
      ])
      for
        element_1775 in entries(
          sequence([
            sequence([v(25), v(5), v("separated")]),
            sequence([v(5), v(5), v("a-contains-b")]),
            sequence([v(20), v(0), v("contact")]),
            sequence([v(15), v(0), v("overlap")]),
          ]),
        ) {
        let group_1775 : V = element_1775
        let x : V = opt(group_1775, "0")
        let d : V = opt(group_1775, "1")
        let relation : V = opt(group_1775, "2")
        let group_1916 : V = triangles(
          invoke(
            prop(prop(api_bindings, "dependency_3"), "composeReferenceLayout"),
            [
              obj([
                ("contract_id", v("moonmold.reference-layout.v1")),
                ("name", v("pair")),
                (
                  "instances",
                  sequence([
                    obj([("id", v("a")), ("source", source)]),
                    obj([
                      ("id", v("b")),
                      ("source", source),
                      (
                        "transform",
                        obj([
                          ("scale", v(0.5)),
                          ("translation_mm", sequence([x, v(5), v(5)])),
                        ]),
                      ),
                    ]),
                  ]),
                ),
              ]),
            ],
          ),
        )
        let a : V = opt(group_1916, "0")
        let b : V = opt(group_1916, "1")
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          prop(
            prop(
              invoke(prop(prop(api_bindings, "dependency_4"), "nearest"), [a, b]),
              "best",
            ),
            "distance",
          ),
          d,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(prop(prop(api_bindings, "dependency_4"), "solidRelation"), [
            a, b,
          ]),
          relation,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          invoke(prop(prop(api_bindings, "dependency_4"), "solidRelation"), [
            call(a, "slice", [v(1)]),
            b,
          ]),
          v("unknown"),
        ])
        |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  if truthy(
      v(
        same(
          prop(prop(global_value("process"), "env"), "MOONMOLD_CONSOLE_TRIAL"),
          v("1"),
        ),
      ),
    ) {
    invoke(prop(prop(api_bindings, "dependency_0"), "default"), [
      v("local R01 differential across the entire assembly"),
      v(fn() -> V {
        let parts : V = triangles(
          invoke(
            prop(prop(api_bindings, "dependency_3"), "composeReferenceLayout"),
            [
              call(global_value("JSON"), "parse", [
                invoke(
                  prop(prop(api_bindings, "dependency_2"), "readFileSync"),
                  [v(".tmp/console.json")],
                ),
              ]),
            ],
          ),
        )
        let mut tested : V = v(0)
        let mut total : V = v(0)
        let mut peak : V = v(0)
        let mut i = v(0)
        while truthy(v(number(i) < scalar(parts, "length"))) {
          defer {
            i = v(number(i) + 1.0)
          }
          for j = combine(i, v(1))
              truthy(v(number(j) < scalar(parts, "length")))
              j = v(number(j) + 1.0) {
            let count : V = compare(lookup(parts, i), lookup(parts, j))
            ({
              let prior = tested
              ({
                tested = combine(tested, v(1))
                tested
              })
              |> ignore
              prior
            })
            |> ignore
            ({
              total = combine(total, count)
              total
            })
            |> ignore
            ({
              peak = call(global_value("Math"), "max", [peak, count])
              peak
            })
            |> ignore
          }
        }
        call(prop(prop(api_bindings, "dependency_1"), "default"), "equal", [
          tested,
          v(120),
        ])
        |> ignore
        call(global_value("console"), "log", [
          obj([("tested", tested), ("total", total), ("peak", peak)]),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  obj([])
}
