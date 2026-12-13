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
  then_value,
  default_value,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let reject : Ref[V] = Ref(undef())

///|
let cross : Ref[V] = Ref(undef())

///|
let opposite : Ref[V] = Ref(undef())

///|
let on_segment : Ref[V] = Ref(undef())

///|
fn intersects(a : V, b : V, c : V, d : V, epsilon : V) -> V {
  let ac : V = invoke(cross.val, [a, b, c])
  let ad : V = invoke(cross.val, [a, b, d])
  let ca : V = invoke(cross.val, [c, d, a])
  let cb : V = invoke(cross.val, [c, d, b])
  return fallback(
    fallback(
      fallback(
        fallback(
          then_value(invoke(opposite.val, [ac, ad]), () => {
            invoke(opposite.val, [ca, cb])
          }),
          () => {
            then_value(
              v(
                number(call(global_value("Math"), "abs", [ac])) <=
                number(epsilon),
              ),
              () => invoke(on_segment.val, [a, b, c]),
            )
          },
        ),
        () => {
          then_value(
            v(
              number(call(global_value("Math"), "abs", [ad])) <= number(epsilon),
            ),
            () => invoke(on_segment.val, [a, b, d]),
          )
        },
      ),
      () => {
        then_value(
          v(number(call(global_value("Math"), "abs", [ca])) <= number(epsilon)),
          () => invoke(on_segment.val, [c, d, a]),
        )
      },
    ),
    () => {
      then_value(
        v(number(call(global_value("Math"), "abs", [cb])) <= number(epsilon)),
        () => invoke(on_segment.val, [c, d, b]),
      )
    },
  )
}

///|
fn signed_double_area(points : V, ring : V) -> V {
  let mut area : V = v(0)
  for i = v(1)
      truthy(v(number(i) < scalar(ring, "length") - 1.0))
      i = v(number(i) + 1.0) {
    ({
      area = combine(
        area,
        invoke(cross.val, [
          lookup(points, lookup(ring, v(0))),
          lookup(points, lookup(ring, i)),
          lookup(points, lookup(ring, combine(i, v(1)))),
        ]),
      )
      area
    })
    |> ignore
  }
  return area
}

///|
fn validate_ring(points : V, ring : V, epsilon : V, label : V) -> V {
  if truthy(
      v(
        !same(
          prop(
            make(global_value("Set"), [
              call(ring, "map", [
                v(fn(i : V) -> V {
                  return call(lookup(points, i), "join", [v(",")])
                }),
              ]),
            ]),
            "size",
          ),
          prop(ring, "length"),
        ),
      ),
    ) {
    invoke(reject.val, [
      v(
        "Repeated " +
        string(label) +
        " profile vertices are unsupported; omit the repeated closing point",
      ),
    ])
    |> ignore
  }
  if truthy(
      call(ring, "some", [
        v(fn(p : V, i : V) -> V {
          return v(
            number(
              call(global_value("Math"), "abs", [
                invoke(cross.val, [
                  lookup(
                    points,
                    lookup(
                      ring,
                      v(
                        (number(combine(i, prop(ring, "length"))) - 1.0).mod(
                          scalar(ring, "length"),
                        ),
                      ),
                    ),
                  ),
                  lookup(points, p),
                  lookup(
                    points,
                    lookup(
                      ring,
                      v(number(combine(i, v(1))).mod(scalar(ring, "length"))),
                    ),
                  ),
                ]),
              ]),
            ) <=
            number(epsilon),
          )
        }),
      ]),
    ) {
    invoke(reject.val, [
      v(
        "Collinear or numerically ambiguous " +
        string(label) +
        " corners are unsupported; simplify the outline",
      ),
    ])
    |> ignore
  }
  for i = v(0)
      truthy(v(number(i) < scalar(ring, "length")))
      i = v(number(i) + 1.0) {
    for j = combine(i, v(1))
        truthy(v(number(j) < scalar(ring, "length")))
        j = v(number(j) + 1.0) {
      if truthy(
          fallback(v(same(j, combine(i, v(1)))), () => {
            then_value(v(same(i, v(0))), () => {
              v(same(j, v(scalar(ring, "length") - 1.0)))
            })
          }),
        ) {
        continue
      }
      if truthy(
          intersects(
            lookup(points, lookup(ring, i)),
            lookup(
              points,
              lookup(
                ring,
                v(number(combine(i, v(1))).mod(scalar(ring, "length"))),
              ),
            ),
            lookup(points, lookup(ring, j)),
            lookup(
              points,
              lookup(
                ring,
                v(number(combine(j, v(1))).mod(scalar(ring, "length"))),
              ),
            ),
            epsilon,
          ),
        ) {
        invoke(reject.val, [
          v(
            string(label) +
            " profile must be simple: non-adjacent edges intersect, touch or are numerically ambiguous",
          ),
        ])
        |> ignore
      }
    }
  }
  let area : V = signed_double_area(points, ring)
  if truthy(
      v(number(call(global_value("Math"), "abs", [area])) <= number(epsilon)),
    ) {
    invoke(reject.val, [
      v(string(label) + " profile area is zero or numerically ambiguous"),
    ])
    |> ignore
  }
  return area
}

///|
fn membership(p : V, points : V, ring : V, epsilon : V) -> V {
  let mut winding : V = v(0)
  for i = v(0)
      truthy(v(number(i) < scalar(ring, "length")))
      i = v(number(i) + 1.0) {
    let a : V = lookup(points, lookup(ring, i))
    let b : V = lookup(
      points,
      lookup(ring, v(number(combine(i, v(1))).mod(scalar(ring, "length")))),
    )
    let orientation : V = invoke(cross.val, [a, b, p])
    if truthy(
        then_value(
          v(
            number(call(global_value("Math"), "abs", [orientation])) <=
            number(epsilon),
          ),
          () => invoke(on_segment.val, [a, b, p]),
        ),
      ) {
      return v("boundary")
    }
    if truthy(
        then_value(
          then_value(v(number(lookup(a, v(1))) <= number(lookup(p, v(1)))), () => {
            v(number(lookup(b, v(1))) > number(lookup(p, v(1))))
          }),
          () => v(number(orientation) > 0.0),
        ),
      ) {
      ({
        let prior = winding
        ({
          winding = combine(winding, v(1))
          winding
        })
        |> ignore
        prior
      })
      |> ignore
    }
    if truthy(
        then_value(
          then_value(v(number(lookup(a, v(1))) > number(lookup(p, v(1)))), () => {
            v(number(lookup(b, v(1))) <= number(lookup(p, v(1))))
          }),
          () => v(number(orientation) < 0.0),
        ),
      ) {
      ({
        let prior = winding
        ({
          winding = v(number(winding) - number(v(1)))
          winding
        })
        |> ignore
        prior
      })
      |> ignore
    }
  }
  return if truthy(winding) { v("inside") } else { v("outside") }
}

///|
fn clip_ears(points : V, ring : V, epsilon : V) -> V {
  let remaining : V = sequence(
    spread([v(call(global_value("Array"), "from", [ring]))]).cast(),
  )
  let caps : V = sequence([])
  while truthy(v(scalar(remaining, "length") > 3.0)) {
    let mut clipped : V = v(false)
    for i = v(0)
        truthy(v(number(i) < scalar(remaining, "length")))
        i = v(number(i) + 1.0) {
      let a : V = lookup(
        remaining,
        v(
          (number(combine(i, prop(remaining, "length"))) - 1.0).mod(
            scalar(remaining, "length"),
          ),
        ),
      )
      let b : V = lookup(remaining, i)
      let c : V = lookup(
        remaining,
        v(number(combine(i, v(1))).mod(scalar(remaining, "length"))),
      )
      if truthy(
          v(
            number(
              invoke(cross.val, [
                lookup(points, a),
                lookup(points, b),
                lookup(points, c),
              ]),
            ) <=
            number(epsilon),
          ),
        ) {
        continue
      }
      if truthy(
          call(remaining, "some", [
            v(fn(p : V) -> V {
              return then_value(
                then_value(
                  then_value(
                    then_value(
                      then_value(v(!same(p, a)), () => v(!same(p, b))),
                      () => v(!same(p, c)),
                    ),
                    () => {
                      v(
                        number(
                          invoke(cross.val, [
                            lookup(points, a),
                            lookup(points, b),
                            lookup(points, p),
                          ]),
                        ) >=
                        -number(epsilon),
                      )
                    },
                  ),
                  () => {
                    v(
                      number(
                        invoke(cross.val, [
                          lookup(points, b),
                          lookup(points, c),
                          lookup(points, p),
                        ]),
                      ) >=
                      -number(epsilon),
                    )
                  },
                ),
                () => {
                  v(
                    number(
                      invoke(cross.val, [
                        lookup(points, c),
                        lookup(points, a),
                        lookup(points, p),
                      ]),
                    ) >=
                    -number(epsilon),
                  )
                },
              )
            }),
          ]),
        ) {
        continue
      }
      call(caps, "push", [sequence([a, b, c])]) |> ignore
      call(remaining, "splice", [i, v(1)]) |> ignore
      ({
        clipped = v(true)
        clipped
      })
      |> ignore
      break
    }
    if truthy(v(!truthy(clipped))) {
      return absent
    }
  }
  if truthy(
      v(
        number(
          invoke(
            cross.val,
            spread([
              v(
                call(global_value("Array"), "from", [
                  call(remaining, "map", [
                    v(fn(i : V) -> V { return lookup(points, i) }),
                  ]),
                ]),
              ),
            ]).cast(),
          ),
        ) <=
        number(epsilon),
      ),
    ) {
    return absent
  }
  call(caps, "push", [
    sequence(
      spread([v(call(global_value("Array"), "from", [remaining]))]).cast(),
    ),
  ])
  |> ignore
  return caps
}

///|
fn clear_diagonal(a : V, b : V, points : V, edges : V, epsilon : V) -> V {
  for element_3738 in entries(edges) {
    let group_3738 : V = element_3738
    let c : V = opt(group_3738, "0")
    let d : V = opt(group_3738, "1")
    if truthy(
        fallback(then_value(v(same(a, c)), () => v(same(b, d))), () => {
          then_value(v(same(a, d)), () => v(same(b, c)))
        }),
      ) {
      continue
    }
    let shared : V = if truthy(fallback(v(same(a, c)), () => v(same(a, d)))) {
      a
    } else if truthy(fallback(v(same(b, c)), () => v(same(b, d)))) {
      b
    } else {
      absent
    }
    if truthy(v(!same(shared, absent))) {
      let other : V = if truthy(v(same(shared, c))) { d } else { c }
      if truthy(
          then_value(
            v(
              number(
                call(global_value("Math"), "abs", [
                  invoke(cross.val, [
                    lookup(points, a),
                    lookup(points, b),
                    lookup(points, other),
                  ]),
                ]),
              ) <=
              number(epsilon),
            ),
            () => {
              fallback(
                invoke(on_segment.val, [
                  lookup(points, a),
                  lookup(points, b),
                  lookup(points, other),
                ]),
                () => {
                  invoke(on_segment.val, [
                    lookup(points, c),
                    lookup(points, d),
                    lookup(
                      points,
                      if truthy(v(same(shared, a))) {
                        b
                      } else {
                        a
                      },
                    ),
                  ])
                },
              )
            },
          ),
        ) {
        return v(false)
      }
    } else if truthy(
        intersects(
          lookup(points, a),
          lookup(points, b),
          lookup(points, c),
          lookup(points, d),
          epsilon,
        ),
      ) {
      return v(false)
    }
  }
  return v(true)
}

///|
fn verify_caps(
  points : V,
  outer : V,
  holes : V,
  caps : V,
  epsilon : V,
  area : V,
) -> V {
  if truthy(
      v(
        !same(
          prop(caps, "length"),
          v(
            number(
              combine(prop(points, "length"), v(2.0 * scalar(holes, "length"))),
            ) -
            2.0,
          ),
        ),
      ),
    ) {
    return v(false)
  }
  let edges : V = make(global_value("Map"), [])
  let key : V = v(fn(a : V, b : V) -> V {
    return v(
      string(call(global_value("Math"), "min", [a, b])) +
      "," +
      string(call(global_value("Math"), "max", [a, b])),
    )
  })
  let mut actual_area : V = v(0)
  for element_4551 in entries(caps) {
    let group_4551 : V = element_4551
    let a : V = opt(group_4551, "0")
    let b : V = opt(group_4551, "1")
    let c : V = opt(group_4551, "2")
    ({
      actual_area = combine(
        actual_area,
        v(
          number(
            invoke(cross.val, [
              lookup(points, a),
              lookup(points, b),
              lookup(points, c),
            ]),
          ) /
          2.0,
        ),
      )
      actual_area
    })
    |> ignore
    let center : V = call(sequence([v(0), v(1)]), "map", [
      v(fn(axis : V) -> V {
        return v(
          number(
            combine(
              combine(
                lookup(lookup(points, a), axis),
                lookup(lookup(points, b), axis),
              ),
              lookup(lookup(points, c), axis),
            ),
          ) /
          3.0,
        )
      }),
    ])
    if truthy(
        fallback(
          v(!same(membership(center, points, outer, epsilon), v("inside"))),
          () => {
            call(holes, "some", [
              v(fn(hole : V) -> V {
                return v(
                  !same(membership(center, points, hole, epsilon), v("outside")),
                )
              }),
            ])
          },
        ),
      ) {
      return v(false)
    }
    for
      edge in entries(
        sequence([sequence([a, b]), sequence([b, c]), sequence([c, a])]),
      ) {
      let id : V = invoke(
        key,
        spread([v(call(global_value("Array"), "from", [edge]))]).cast(),
      )
      if truthy(v(!truthy(call(edges, "has", [id])))) {
        call(edges, "set", [id, sequence([])]) |> ignore
      }
      call(call(edges, "get", [id]), "push", [edge]) |> ignore
    }
  }
  let boundary : V = make(global_value("Map"), [])
  for
    ring in entries(
      sequence(
        spread([
          sequence([outer]),
          v(call(global_value("Array"), "from", [holes])),
        ]).cast(),
      ),
    ) {
    for i = v(0)
        truthy(v(number(i) < scalar(ring, "length")))
        i = v(number(i) + 1.0) {
      let edge : V = sequence([
        lookup(ring, i),
        lookup(ring, v(number(combine(i, v(1))).mod(scalar(ring, "length")))),
      ])
      call(boundary, "set", [
        invoke(
          key,
          spread([v(call(global_value("Array"), "from", [edge]))]).cast(),
        ),
        edge,
      ])
      |> ignore
    }
  }
  for element_5271 in entries(edges) {
    let group_5271 : V = element_5271
    let id : V = opt(group_5271, "0")
    let uses : V = opt(group_5271, "1")
    let edge : V = call(boundary, "get", [id])
    if truthy(
        if truthy(edge) {
          fallback(
            fallback(v(!same(prop(uses, "length"), v(1))), () => {
              v(!same(lookup(lookup(uses, v(0)), v(0)), lookup(edge, v(0))))
            }),
            () => v(!same(lookup(lookup(uses, v(0)), v(1)), lookup(edge, v(1)))),
          )
        } else {
          fallback(
            fallback(v(!same(prop(uses, "length"), v(2))), () => {
              v(
                !same(
                  lookup(lookup(uses, v(0)), v(0)),
                  lookup(lookup(uses, v(1)), v(1)),
                ),
              )
            }),
            () => {
              v(
                !same(
                  lookup(lookup(uses, v(0)), v(1)),
                  lookup(lookup(uses, v(1)), v(0)),
                ),
              )
            },
          )
        },
      ) {
      return v(false)
    }
  }
  if truthy(
      call(
        sequence(
          spread([
            v(call(global_value("Array"), "from", [call(boundary, "keys", [])])),
          ]).cast(),
        ),
        "some",
        [v(fn(id : V) -> V { return v(!truthy(call(edges, "has", [id]))) })],
      ),
    ) {
    return v(false)
  }
  let unique_edges : V = call(
    sequence(
      spread([
        v(call(global_value("Array"), "from", [call(edges, "values", [])])),
      ]).cast(),
    ),
    "map",
    [v(fn(uses : V) -> V { return lookup(uses, v(0)) })],
  )
  if truthy(
      call(unique_edges, "some", [
        v(fn(arg_0 : V, i : V) -> V {
          let group_5668 : V = arg_0
          let a : V = opt(group_5668, "0")
          let b : V = opt(group_5668, "1")
          return v(
            !truthy(
              clear_diagonal(
                a,
                b,
                points,
                call(unique_edges, "slice", [combine(i, v(1))]),
                epsilon,
              ),
            ),
          )
        }),
      ]),
    ) {
    return v(false)
  }
  return v(
    number(
      call(global_value("Math"), "abs", [v(number(actual_area) - number(area))]),
    ) <=
    number(epsilon) * scalar(points, "length"),
  )
}

///|
fn triangulate_reference_profile(outer_points : V, arg_1 : V, arg_2 : V) -> V {
  let hole_points : V = default_value(arg_1, () => absent)
  let additional_holes : V = default_value(arg_2, () => sequence([]))
  let input_holes : V = if truthy(hole_points) {
    sequence(
      spread([
        sequence([hole_points]),
        v(call(global_value("Array"), "from", [additional_holes])),
      ]).cast(),
    )
  } else {
    additional_holes
  }
  let points : V = sequence(
    spread([
      v(call(global_value("Array"), "from", [outer_points])),
      v(call(global_value("Array"), "from", [call(input_holes, "flat", [])])),
    ]).cast(),
  )
  let span : V = call(
    global_value("Math"),
    "max",
    spread([
      v(
        call(global_value("Array"), "from", [
          call(sequence([v(0), v(1)]), "map", [
            v(fn(axis : V) -> V {
              return v(
                number(
                  call(
                    global_value("Math"),
                    "max",
                    spread([
                      v(
                        call(global_value("Array"), "from", [
                          call(points, "map", [
                            v(fn(p : V) -> V { return lookup(p, axis) }),
                          ]),
                        ]),
                      ),
                    ]).cast(),
                  ),
                ) -
                number(
                  call(
                    global_value("Math"),
                    "min",
                    spread([
                      v(
                        call(global_value("Array"), "from", [
                          call(points, "map", [
                            v(fn(p : V) -> V { return lookup(p, axis) }),
                          ]),
                        ]),
                      ),
                    ]).cast(),
                  ),
                ),
              )
            }),
          ]),
        ]),
      ),
    ]).cast(),
  )
  let epsilon : V = v(number(span) * number(span) * 1.0e-12)
  if truthy(v(!truthy(span))) {
    invoke(reject.val, [
      v(
        "Collinear or numerically ambiguous corners are unsupported; simplify the outline",
      ),
    ])
    |> ignore
  }
  let outer : V = call(outer_points, "map", [
    v(fn(__value : V, i : V) -> V { return i }),
  ])
  let mut next_index : V = prop(outer, "length")
  let holes : V = call(input_holes, "map", [
    v(fn(ring : V) -> V {
      return call(ring, "map", [
        v(fn() -> V {
          return {
            let prior = next_index
            ({
              next_index = combine(next_index, v(1))
              next_index
            })
            |> ignore
            prior
          }
        }),
      ])
    }),
  ])
  let outer_area : V = validate_ring(points, outer, epsilon, v("Outer"))
  if truthy(v(number(outer_area) < 0.0)) {
    call(outer, "reverse", []) |> ignore
  }
  if truthy(v(!truthy(prop(holes, "length")))) {
    let caps : V = clip_ears(points, outer, epsilon)
    if truthy(v(!truthy(caps))) {
      invoke(reject.val, [
        v(
          "Profile cannot be triangulated reliably at this precision; simplify the outline",
        ),
      ])
      |> ignore
    }
    return obj([
      ("points", points),
      ("rings", sequence([outer])),
      ("caps", caps),
      ("outerArea", outer_area),
      ("holeArea", v(0)),
      ("holeAreas", sequence([])),
      ("area", v(number(call(global_value("Math"), "abs", [outer_area])) / 2.0)),
    ])
  }
  let hole_areas : V = call(holes, "map", [
    v(fn(hole : V) -> V {
      let signed : V = validate_ring(points, hole, epsilon, v("Cutout"))
      if truthy(v(number(signed) > 0.0)) {
        call(hole, "reverse", []) |> ignore
      }
      return signed
    }),
  ])
  let rings : V = sequence(
    spread([sequence([outer]), v(call(global_value("Array"), "from", [holes]))]).cast(),
  )
  let edges : V = call(rings, "map", [
    v(fn(ring : V) -> V {
      return call(ring, "map", [
        v(fn(a : V, i : V) -> V {
          return sequence([
            a,
            lookup(
              ring,
              v(number(combine(i, v(1))).mod(scalar(ring, "length"))),
            ),
          ])
        }),
      ])
    }),
  ])
  for element_7352 in entries(call(holes, "entries", [])) {
    let group_7352 : V = element_7352
    let i : V = opt(group_7352, "0")
    let hole : V = opt(group_7352, "1")
    if truthy(
        call(hole, "some", [
          v(fn(j : V) -> V {
            return v(
              !same(
                membership(lookup(points, j), points, outer, epsilon),
                v("inside"),
              ),
            )
          }),
        ]),
      ) {
      invoke(reject.val, [v("Cutout must be strictly inside the outer profile")])
      |> ignore
    }
    for j = v(0); truthy(v(number(j) <= number(i))); j = v(number(j) + 1.0) {
      if truthy(
          call(lookup(edges, combine(i, v(1))), "some", [
            v(fn(arg_0 : V) -> V {
              let group_7592 : V = arg_0
              let a : V = opt(group_7592, "0")
              let b : V = opt(group_7592, "1")
              return call(lookup(edges, j), "some", [
                v(fn(arg_0 : V) -> V {
                  let group_7618 : V = arg_0
                  let c : V = opt(group_7618, "0")
                  let d : V = opt(group_7618, "1")
                  return intersects(
                    lookup(points, a),
                    lookup(points, b),
                    lookup(points, c),
                    lookup(points, d),
                    epsilon,
                  )
                }),
              ])
            }),
          ]),
        ) {
        invoke(reject.val, [
          v(
            "Cutout must be strictly inside the outer profile and disjoint: rings intersect, touch or are numerically ambiguous",
          ),
        ])
        |> ignore
      }
      if truthy(
          then_value(v(number(j) > 0.0), () => {
            fallback(
              v(
                !same(
                  membership(
                    lookup(points, lookup(hole, v(0))),
                    points,
                    lookup(rings, j),
                    epsilon,
                  ),
                  v("outside"),
                ),
              ),
              () => {
                v(
                  !same(
                    membership(
                      lookup(points, lookup(lookup(rings, j), v(0))),
                      points,
                      hole,
                      epsilon,
                    ),
                    v("outside"),
                  ),
                )
              },
            )
          }),
        ) {
        invoke(reject.val, [v("Nested cutouts are unsupported")]) |> ignore
      }
    }
  }
  let area : V = v(
    (
      number(call(global_value("Math"), "abs", [outer_area])) -
      number(
        call(hole_areas, "reduce", [
          v(fn(total : V, value : V) -> V {
            return combine(total, call(global_value("Math"), "abs", [value]))
          }),
          v(0),
        ]),
      )
    ) /
    2.0,
  )
  if truthy(v(number(area) <= number(epsilon))) {
    invoke(reject.val, [
      v("Remaining profile area is zero or numerically ambiguous"),
    ])
    |> ignore
  }
  let boundary : V = call(edges, "flat", [])
  let mut budget : V = if truthy(v(same(prop(holes, "length"), v(1)))) {
    v(8)
  } else {
    v(96)
  }
  fn bridge(index : V, traversal : V, used : V, bridges : V) -> V {
    if truthy(v(same(index, prop(holes, "length")))) {
      let caps : V = clip_ears(points, traversal, epsilon)
      return if truthy(
          then_value(caps, () => {
            verify_caps(points, outer, holes, caps, epsilon, area)
          }),
        ) {
        caps
      } else {
        absent
      }
    }
    let hole : V = lookup(holes, index)
    let barriers : V = sequence(
      spread([
        v(call(global_value("Array"), "from", [boundary])),
        v(call(global_value("Array"), "from", [bridges])),
      ]).cast(),
    )
    let candidates : V = call(traversal, "flatMap", [
      v(fn(a : V, oi : V) -> V {
        return if truthy(call(used, "has", [a])) {
          sequence([])
        } else {
          call(hole, "map", [
            v(fn(b : V, hi : V) -> V {
              return obj([
                ("a", a),
                ("b", b),
                ("oi", oi),
                ("hi", hi),
                (
                  "distance",
                  call(global_value("Math"), "hypot", [
                    v(
                      number(lookup(lookup(points, a), v(0))) -
                      number(lookup(lookup(points, b), v(0))),
                    ),
                    v(
                      number(lookup(lookup(points, a), v(1))) -
                      number(lookup(lookup(points, b), v(1))),
                    ),
                  ]),
                ),
              ])
            }),
          ])
        }
      }),
    ])
    call(candidates, "sort", [
      v(fn(a : V, b : V) -> V {
        return fallback(
          fallback(
            v(number(prop(a, "distance")) - number(prop(b, "distance"))),
            () => v(scalar(a, "a") - scalar(b, "a")),
          ),
          () => v(scalar(a, "b") - scalar(b, "b")),
        )
      }),
    ])
    |> ignore
    for element_8947 in entries(candidates) {
      let group_8947 : V = element_8947
      let a : V = prop(group_8947, "a")
      let b : V = prop(group_8947, "b")
      let oi : V = prop(group_8947, "oi")
      let hi : V = prop(group_8947, "hi")
      if truthy(v(number(budget) <= 0.0)) {
        return absent
      }
      if truthy(v(!truthy(clear_diagonal(a, b, points, barriers, epsilon)))) {
        continue
      }
      let middle : V = call(sequence([v(0), v(1)]), "map", [
        v(fn(axis : V) -> V {
          return v(
            number(
              combine(
                lookup(lookup(points, a), axis),
                lookup(lookup(points, b), axis),
              ),
            ) /
            2.0,
          )
        }),
      ])
      if truthy(
          fallback(
            v(!same(membership(middle, points, outer, epsilon), v("inside"))),
            () => {
              call(holes, "some", [
                v(fn(ring : V) -> V {
                  return v(
                    !same(
                      membership(middle, points, ring, epsilon),
                      v("outside"),
                    ),
                  )
                }),
              ])
            },
          ),
        ) {
        continue
      }
      ({
        let prior = budget
        ({
          budget = v(number(budget) - number(v(1)))
          budget
        })
        |> ignore
        prior
      })
      |> ignore
      let bridged : V = sequence(
        spread([
          v(
            call(global_value("Array"), "from", [
              call(traversal, "slice", [v(0), combine(oi, v(1))]),
            ]),
          ),
          v(call(global_value("Array"), "from", [call(hole, "slice", [hi])])),
          v(
            call(global_value("Array"), "from", [
              call(hole, "slice", [v(0), combine(hi, v(1))]),
            ]),
          ),
          sequence([a]),
          v(
            call(global_value("Array"), "from", [
              call(traversal, "slice", [combine(oi, v(1))]),
            ]),
          ),
        ]).cast(),
      )
      let caps : V = bridge(
        combine(index, v(1)),
        bridged,
        make(global_value("Set"), [
          sequence(
            spread([
              v(call(global_value("Array"), "from", [used])),
              sequence([a]),
              sequence([b]),
            ]).cast(),
          ),
        ]),
        sequence(
          spread([
            v(call(global_value("Array"), "from", [bridges])),
            sequence([sequence([a, b])]),
          ]).cast(),
        ),
      )
      if truthy(caps) {
        return caps
      }
    }
    return absent
  }
  let caps : V = bridge(
    v(0),
    outer,
    make(global_value("Set"), []),
    sequence([]),
  )
  if truthy(caps) {
    return obj([
      ("points", points),
      ("rings", rings),
      ("caps", caps),
      ("outerArea", outer_area),
      ("holeArea", lookup(hole_areas, v(0))),
      ("holeAreas", hole_areas),
      ("area", area),
    ])
  }
  invoke(reject.val, [
    v(
      "Cutout profile cannot be triangulated reliably at this precision; simplify or separate ambiguous corners",
    ),
  ])
  |> ignore
  undef()
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-reference-extrusion"),
        message,
      ]),
    )
  })
  cross.val = v(fn(a : V, b : V, c : V) -> V {
    return v(
      (number(lookup(b, v(0))) - number(lookup(a, v(0)))) *
      (number(lookup(c, v(1))) - number(lookup(a, v(1)))) -
      (number(lookup(b, v(1))) - number(lookup(a, v(1)))) *
      (number(lookup(c, v(0))) - number(lookup(a, v(0)))),
    )
  })
  opposite.val = v(fn(a : V, b : V) -> V {
    return fallback(then_value(v(number(a) > 0.0), () => v(number(b) < 0.0)), () => {
      then_value(v(number(a) < 0.0), () => v(number(b) > 0.0))
    })
  })
  on_segment.val = v(fn(a : V, b : V, p : V) -> V {
    return then_value(
      then_value(
        then_value(
          v(
            number(lookup(p, v(0))) >=
            number(
              call(global_value("Math"), "min", [
                lookup(a, v(0)),
                lookup(b, v(0)),
              ]),
            ),
          ),
          () => {
            v(
              number(lookup(p, v(0))) <=
              number(
                call(global_value("Math"), "max", [
                  lookup(a, v(0)),
                  lookup(b, v(0)),
                ]),
              ),
            )
          },
        ),
        () => {
          v(
            number(lookup(p, v(1))) >=
            number(
              call(global_value("Math"), "min", [
                lookup(a, v(1)),
                lookup(b, v(1)),
              ]),
            ),
          )
        },
      ),
      () => {
        v(
          number(lookup(p, v(1))) <=
          number(
            call(global_value("Math"), "max", [lookup(a, v(1)), lookup(b, v(1))]),
          ),
        )
      },
    )
  })
  obj([("triangulateReferenceProfile", v(triangulate_reference_profile))])
}
