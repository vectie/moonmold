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
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  default_value,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let xyz : Ref[V] = Ref(undef())

///|
let svg_n_s : Ref[V] = Ref(undef())

///|
fn frame_for(viewer : V, canvas : V) -> V {
  return invoke(prop(prop(api_bindings, "dependency_1"), "coordinates"), [
    prop(viewer, "camera"),
    prop(viewer, "prepared"),
    prop(canvas, "clientWidth"),
    prop(canvas, "clientHeight"),
  ])
}

///|
fn limits(b : V) -> V {
  let c : V = v(same(prop(b, "kind"), v("cylinder")))
  let o : V = invoke(xyz.val, [prop(b, "origin")])
  let r : V = if truthy(c) {
    v(number(prop(b, "diameter")) / 2.0)
  } else {
    v(0)
  }
  return sequence([
    call(o, "map", [
      v(fn(n : V, i : V) -> V {
        return v(
          number(n) - number(if truthy(v(same(i, v(2)))) { v(0) } else { r }),
        )
      }),
    ]),
    sequence([
      combine(lookup(o, v(0)), fallback(r, () => prop(b, "width"))),
      combine(lookup(o, v(1)), fallback(r, () => prop(b, "depth"))),
      combine(lookup(o, v(2)), prop(b, "height")),
    ]),
  ])
}

///|
fn bounds_shape(p : V) -> V {
  let group_701 : V = invoke(
    prop(prop(api_bindings, "dependency_0"), "bounds"),
    [p],
  )
  let lo : V = prop(group_701, "lo")
  let hi : V = prop(group_701, "hi")
  return obj([
    ("kind", v("box")),
    (
      "origin",
      obj([
        ("x", lookup(lo, v(0))),
        ("y", lookup(lo, v(1))),
        ("z", lookup(lo, v(2))),
      ]),
    ),
    ("width", v(number(lookup(hi, v(0))) - number(lookup(lo, v(0))))),
    ("depth", v(number(lookup(hi, v(1))) - number(lookup(lo, v(1))))),
    ("height", v(number(lookup(hi, v(2))) - number(lookup(lo, v(2))))),
  ])
}

///|
fn outline(b : V) -> V {
  let group_922 : V = limits(b)
  let lo : V = opt(group_922, "0")
  let hi : V = opt(group_922, "1")
  let ring : V = v(fn(z : V) -> V {
    return if truthy(v(same(prop(b, "kind"), v("box")))) {
      sequence([
        sequence([lookup(lo, v(0)), lookup(lo, v(1)), z]),
        sequence([lookup(hi, v(0)), lookup(lo, v(1)), z]),
        sequence([lookup(hi, v(0)), lookup(hi, v(1)), z]),
        sequence([lookup(lo, v(0)), lookup(hi, v(1)), z]),
      ])
    } else {
      call(global_value("Array"), "from", [
        obj([("length", v(48))]),
        v(fn(__value : V, i : V) -> V {
          return sequence([
            combine(
              prop(prop(b, "origin"), "x"),
              v(
                number(
                  call(global_value("Math"), "cos", [
                    v(
                      number(i) *
                      number(prop(global_value("Math"), "PI")) /
                      24.0,
                    ),
                  ]),
                ) *
                number(prop(b, "diameter")) /
                2.0,
              ),
            ),
            combine(
              prop(prop(b, "origin"), "y"),
              v(
                number(
                  call(global_value("Math"), "sin", [
                    v(
                      number(i) *
                      number(prop(global_value("Math"), "PI")) /
                      24.0,
                    ),
                  ]),
                ) *
                number(prop(b, "diameter")) /
                2.0,
              ),
            ),
            z,
          ])
        }),
      ])
    }
  })
  let bottom : V = invoke(ring, [lookup(lo, v(2))])
  let top : V = invoke(ring, [lookup(hi, v(2))])
  return sequence(
    spread([
      sequence([
        sequence(
          spread([
            v(call(global_value("Array"), "from", [bottom])),
            sequence([lookup(bottom, v(0))]),
          ]).cast(),
        ),
      ]),
      sequence([
        sequence(
          spread([
            v(call(global_value("Array"), "from", [top])),
            sequence([lookup(top, v(0))]),
          ]).cast(),
        ),
      ]),
      v(
        call(global_value("Array"), "from", [
          call(bottom, "flatMap", [
            v(fn(p : V, i : V) -> V {
              return if truthy(
                  v(
                    same(v(number(i).mod(scalar(bottom, "length") / 4.0)), v(0)),
                  ),
                ) {
                sequence([sequence([p, lookup(top, i)])])
              } else {
                sequence([])
              }
            }),
          ]),
        ]),
      ),
    ]).cast(),
  )
}

///|
fn witness_lines(r : V) -> V {
  if truthy(
      then_value(opt(opt(r, "a"), "point"), () => opt(opt(r, "b"), "point")),
    ) {
    return sequence([
      sequence([prop(prop(r, "a"), "point"), prop(prop(r, "b"), "point")]),
    ])
  }
  if truthy(v(!truthy(opt(r, "planes")))) {
    return sequence([])
  }
  let group_1778 : V = prop(r, "footprint")
  let u : V = opt(group_1778, "0")
  let v_value : V = opt(group_1778, "1")
  let s : V = opt(group_1778, "2")
  let t : V = opt(group_1778, "3")
  let k : V = call(
    prop(prop(api_bindings, "dependency_1"), "axes"),
    "indexOf",
    [prop(r, "axis")],
  )
  let at : V = v(fn(plane : V, x : V, y : V) -> V {
    let point : V = sequence([x, y])
    call(point, "splice", [k, v(0), prop(plane, "level")]) |> ignore
    return point
  })
  return sequence(
    spread([
      v(
        call(global_value("Array"), "from", [
          call(prop(r, "planes"), "map", [
            v(fn(p : V) -> V {
              return call(
                sequence([
                  sequence([u, v_value]),
                  sequence([s, v_value]),
                  sequence([s, t]),
                  sequence([u, t]),
                  sequence([u, v_value]),
                ]),
                "map",
                [
                  v(fn(arg_0 : V) -> V {
                    let group_2093 : V = arg_0
                    let x : V = opt(group_2093, "0")
                    let y : V = opt(group_2093, "1")
                    return invoke(at, [p, x, y])
                  }),
                ],
              )
            }),
          ]),
        ]),
      ),
      sequence([
        call(prop(r, "planes"), "map", [
          v(fn(p : V) -> V {
            return invoke(at, [
              p,
              v(number(combine(u, s)) / 2.0),
              v(number(combine(v_value, t)) / 2.0),
            ])
          }),
        ]),
      ]),
    ]).cast(),
  )
}

///|
fn overlay(layer : V, viewer : V, canvas : V, handle : V) -> V {
  let svg : V = call(global_value("document"), "createElementNS", [
    svg_n_s.val,
    v("svg"),
  ])
  call(layer, "append", [svg]) |> ignore
  let buttons : V = make(global_value("Map"), [])
  return v(fn(arg_0 : V) -> V {
    let group_2374 : V = arg_0
    let b : V = prop(group_2374, "b")
    let tool : V = prop(group_2374, "tool")
    let active : V = prop(group_2374, "active")
    let ghost : V = default_value(prop(group_2374, "ghost"), () => sequence([]))
    let face : V = prop(group_2374, "face")
    let handles : V = default_value(prop(group_2374, "handles"), () => v(true))
    let f : V = frame_for(viewer, canvas)
    let w : V = prop(canvas, "clientWidth")
    let h : V = prop(canvas, "clientHeight")
    call(svg, "replaceChildren", []) |> ignore
    fn path(points : V, style : V) -> V {
      let line : V = call(global_value("document"), "createElementNS", [
        svg_n_s.val,
        v("path"),
      ])
      let coords : V = call(points, "map", [prop(f, "screen")])
      if truthy(
          call(coords, "some", [v(fn(p : V) -> V { return v(!truthy(p)) })]),
        ) {
        return undef()
      }
      call(line, "setAttribute", [
        v("d"),
        combine(v("M"), call(coords, "join", [v("L")])),
      ])
      |> ignore
      call(line, "setAttribute", [v("class"), style]) |> ignore
      call(svg, "append", [line]) |> ignore
      undef()
    }
    if truthy(
        fallback(
          fallback(v(same(tool, v("box"))), () => v(same(tool, v("cylinder")))),
          () => v(!truthy(prop(viewer, "scene"))),
        ),
      ) {
      let scale : V = call(global_value("Math"), "pow", [
        v(10),
        call(global_value("Math"), "floor", [
          call(global_value("Math"), "log10", [v(number(prop(f, "span")) / 6.0)]),
        ]),
      ])
      let extent : V = v(number(scale) * 16.0)
      for i = v(-16.0); truthy(v(number(i) <= 16.0)); i = v(number(i) + 1.0) {
        path(
          sequence([
            sequence([v(-number(extent)), v(number(i) * number(scale)), v(0)]),
            sequence([extent, v(number(i) * number(scale)), v(0)]),
          ]),
          if truthy(i) {
            v("grid")
          } else {
            v("axis-x")
          },
        )
        |> ignore
        path(
          sequence([
            sequence([v(number(i) * number(scale)), v(-number(extent)), v(0)]),
            sequence([v(number(i) * number(scale)), extent, v(0)]),
          ]),
          if truthy(i) {
            v("grid")
          } else {
            v("axis-y")
          },
        )
        |> ignore
      }
      let p : V = call(f, "screen", [sequence([v(0), v(0), v(0)])])
      if truthy(p) {
        let label : V = call(global_value("document"), "createElementNS", [
          svg_n_s.val,
          v("text"),
        ])
        put(label, "textContent", v("0 · XY")) |> ignore
        call(label, "setAttribute", [v("x"), v(number(lookup(p, v(0))) - 18.0)])
        |> ignore
        call(label, "setAttribute", [v("y"), combine(lookup(p, v(1)), v(18))])
        |> ignore
        call(svg, "append", [label]) |> ignore
      }
    }
    for shape in entries(ghost) {
      for line in entries(shape) {
        path(line, v("ghost")) |> ignore
      }
    }
    if truthy(face) {
      path(
        sequence(
          spread([
            v(call(global_value("Array"), "from", [face])),
            sequence([lookup(face, v(0))]),
          ]).cast(),
        ),
        v("marked"),
      )
      |> ignore
    }
    let keys : V = make(global_value("Set"), [])
    let taken : V = sequence([])
    fn pin(label : V, text : V, point : V, k : V, sign : V, name : V) -> V {
      let p : V = call(f, "screen", [point])
      if truthy(
          fallback(
            fallback(
              fallback(
                fallback(v(!truthy(p)), () => v(number(lookup(p, v(0))) < 0.0)),
                () => v(number(lookup(p, v(1))) < 0.0),
              ),
              () => v(number(lookup(p, v(0))) > number(w)),
            ),
            () => v(number(lookup(p, v(1))) > number(h)),
          ),
        ) {
        return undef()
      }
      let x : V = call(global_value("Math"), "max", [
        v(31),
        call(global_value("Math"), "min", [v(number(w) - 31.0), lookup(p, v(0))]),
      ])
      let mut y : V = call(global_value("Math"), "max", [
        v(19),
        call(global_value("Math"), "min", [v(number(h) - 19.0), lookup(p, v(1))]),
      ])
      let crowded : V = v(fn() -> V {
        return call(taken, "some", [
          v(fn(arg_0 : V) -> V {
            let group_4144 : V = arg_0
            let u : V = opt(group_4144, "0")
            let v_value : V = opt(group_4144, "1")
            return then_value(
              v(
                number(
                  call(global_value("Math"), "abs", [v(number(u) - number(x))]),
                ) <
                56.0,
              ),
              () => {
                v(
                  number(
                    call(global_value("Math"), "abs", [
                      v(number(v_value) - number(y)),
                    ]),
                  ) <
                  36.0,
                )
              },
            )
          }),
        ])
      })
      if truthy(invoke(crowded, [])) {
        let initial : V = y
        for
          offset in entries(
            sequence([v(-40.0), v(40), v(-80.0), v(80), v(-120.0), v(120)]),
          ) {
          ({
            y = combine(initial, offset)
            y
          })
          |> ignore
          if truthy(
              then_value(
                then_value(v(!truthy(invoke(crowded, []))), () => {
                  v(number(y) > 20.0)
                }),
                () => v(number(y) < number(h) - 20.0),
              ),
            ) {
            break
          }
        }
        if truthy(
            fallback(
              fallback(invoke(crowded, []), () => v(number(y) <= 20.0)),
              () => v(number(y) > number(h) - 20.0),
            ),
          ) {
          return undef()
        }
        let leader : V = call(global_value("document"), "createElementNS", [
          svg_n_s.val,
          v("path"),
        ])
        call(leader, "setAttribute", [
          v("d"),
          combine(combine(combine(v("M"), p), v("L")), sequence([x, y])),
        ])
        |> ignore
        call(leader, "setAttribute", [v("class"), v("leader")]) |> ignore
        call(svg, "append", [leader]) |> ignore
      }
      call(taken, "push", [sequence([x, y])]) |> ignore
      call(keys, "add", [label]) |> ignore
      let mut el : V = call(buttons, "get", [label])
      if truthy(v(!truthy(el))) {
        ({
          el = invoke(prop(prop(api_bindings, "dependency_2"), "button"), [
            layer,
            v(""),
            v(fn() -> V { undef() }),
          ])
          el
        })
        |> ignore
        call(el, "setAttribute", [v("aria-label"), label]) |> ignore
        put(el, "title", label) |> ignore
        put(prop(el, "dataset"), "grip", label) |> ignore
        put(
          el,
          "onpointerdown",
          v(fn(e : V) -> V { return invoke(handle, [e, prop(el, "spec")]) }),
        )
        |> ignore
        put(
          el,
          "onclick",
          v(fn(e : V) -> V {
            if truthy(v(!truthy(prop(e, "detail")))) {
              invoke(handle, [absent, prop(el, "spec")]) |> ignore
            }
            undef()
          }),
        )
        |> ignore
        call(buttons, "set", [label, el]) |> ignore
      }
      put(
        el,
        "spec",
        obj([("k", k), ("sign", sign), ("point", point), ("name", name)]),
      )
      |> ignore
      put(prop(el, "style"), "left", combine(x, v("px"))) |> ignore
      put(prop(el, "style"), "top", combine(y, v("px"))) |> ignore
      put(el, "textContent", text) |> ignore
      undef()
    }
    if truthy(b) {
      let origin : V = invoke(xyz.val, [prop(b, "origin")])
      let move_value : V = call(
        sequence([v("move"), v("duplicate")]),
        "includes",
        [tool],
      )
      if truthy(
          prop(
            invoke(prop(prop(api_bindings, "dependency_1"), "dimensions"), [
              prop(b, "kind"),
            ]),
            "length",
          ),
        ) {
        for line in entries(outline(b)) {
          path(line, if truthy(active) { v("sketch") } else { v("selected") })
          |> ignore
        }
      }
      if truthy(then_value(handles, () => move_value)) {
        for
          element_5530 in entries(
            call(prop(prop(api_bindings, "dependency_1"), "axes"), "entries", []),
          ) {
          let group_5530 : V = element_5530
          let i : V = opt(group_5530, "0")
          let k : V = opt(group_5530, "1")
          let end : V = call(origin, "map", [
            v(fn(n : V, j : V) -> V {
              return combine(
                n,
                if truthy(v(same(j, i))) {
                  v(number(prop(f, "span")) * 0.32)
                } else {
                  v(0)
                },
              )
            }),
          ])
          path(sequence([origin, end]), combine(v("axis-"), k)) |> ignore
          pin(
            combine(
              invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
                v("Move "),
                v("移动 "),
              ]),
              call(k, "toUpperCase", []),
            ),
            call(k, "toUpperCase", []),
            end,
            i,
            v(1),
            k,
          )
          |> ignore
        }
      } else if truthy(
          then_value(handles, () => {
            prop(
              invoke(prop(prop(api_bindings, "dependency_1"), "dimensions"), [
                prop(b, "kind"),
              ]),
              "length",
            )
          }),
        ) {
        let group_5930 : V = limits(b)
        let lo : V = opt(group_5930, "0")
        let hi : V = opt(group_5930, "1")
        let middle : V = call(lo, "map", [
          v(fn(n : V, i : V) -> V {
            return v(number(combine(n, lookup(hi, i))) / 2.0)
          }),
        ])
        for sign in entries(sequence([v(1), v(-1.0)])) {
          for k in entries(sequence([v(2), v(0), v(1)])) {
            if truthy(
                fallback(
                  then_value(v(!truthy(active)), () => v(number(sign) < 0.0)),
                  () => {
                    then_value(v(same(prop(b, "kind"), v("cylinder"))), () => {
                      fallback(v(same(k, v(1))), () => v(number(sign) < 0.0))
                    })
                  },
                ),
              ) {
              continue
            }
            let point : V = call(middle, "map", [
              v(fn(n : V, i : V) -> V {
                return if truthy(v(same(i, k))) {
                  if truthy(v(same(sign, v(1)))) {
                    lookup(hi, i)
                  } else {
                    lookup(lo, i)
                  }
                } else {
                  n
                }
              }),
            ])
            let key : V = if truthy(
                then_value(v(same(prop(b, "kind"), v("cylinder"))), () => {
                  v(same(k, v(0)))
                }),
              ) {
              v("diameter")
            } else {
              lookup(sequence([v("width"), v("depth"), v("height")]), k)
            }
            let axis : V = combine(
              if truthy(v(number(sign) > 0.0)) {
                v("+")
              } else {
                v("−")
              },
              call(
                lookup(prop(prop(api_bindings, "dependency_1"), "axes"), k),
                "toUpperCase",
                [],
              ),
            )
            pin(
              combine(
                invoke(prop(prop(api_bindings, "dependency_2"), "local"), [
                  v("Resize "),
                  v("调整 "),
                ]),
                axis,
              ),
              if truthy(v(number(sign) > 0.0)) {
                combine(
                  if truthy(v(same(key, v("diameter")))) {
                    v("Ø")
                  } else {
                    v("")
                  },
                  invoke(prop(prop(api_bindings, "dependency_2"), "number"), [
                    lookup(b, key),
                  ]),
                )
              } else {
                axis
              },
              point,
              k,
              sign,
              key,
            )
            |> ignore
          }
        }
      }
    }
    for element_6892 in entries(buttons) {
      let group_6892 : V = element_6892
      let label : V = opt(group_6892, "0")
      let el : V = opt(group_6892, "1")
      if truthy(v(!truthy(call(keys, "has", [label])))) {
        call(el, "remove", []) |> ignore
        call(buttons, "delete", [label]) |> ignore
      }
    }
    undef()
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  xyz.val = v(fn(p : V) -> V {
    return call(prop(prop(api_bindings, "dependency_1"), "axes"), "map", [
      v(fn(k : V) -> V { return lookup(p, k) }),
    ])
  })
  svg_n_s.val = v("http://www.w3.org/2000/svg")
  obj([
    ("xyz", xyz.val),
    ("frameFor", v(frame_for)),
    ("boundsShape", v(bounds_shape)),
    ("outline", v(outline)),
    ("witnessLines", v(witness_lines)),
    ("overlay", v(overlay)),
  ])
}
