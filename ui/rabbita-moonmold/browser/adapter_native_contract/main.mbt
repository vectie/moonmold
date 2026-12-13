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
  number,
  same,
  obj,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  then_value,
  default_value,
  type_name,
  scalar,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let reject : Ref[V] = Ref(undef())

///|
fn identifier(value : V, field : V) -> V {
  if truthy(
      fallback(v(!same(v(type_name(value)), v("string"))), () => {
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [
                v("^[A-Za-z0-9][A-Za-z0-9._:-]{0,127}$"),
                v(""),
              ]),
              "test",
              [value],
            ),
          ),
        )
      }),
    ) {
    invoke(reject.val, [v("invalid-identity"), field]) |> ignore
  }
  undef()
}

///|
let exact : Ref[V] = Ref(undef())

///|
let finite : Ref[V] = Ref(undef())

///|
let texts : Ref[V] = Ref(undef())

///|
let utc : Ref[V] = Ref(undef())

///|
fn validate_native_request(r : V) -> V {
  return validate_bounded_request(
    r,
    v("native-building"),
    v("moonmold-building-plan-v1"),
    v("moonmold.native-building-result.v1"),
  )
}

///|
fn validate_native_metadata(plan : V) -> V {
  let local_value : V = v(fn(value : V) -> V {
    return then_value(
      then_value(
        then_value(v(same(v(type_name(value)), v("string"))), () => {
          v(scalar(value, "length") <= 2048.0)
        }),
        () => {
          call(
            make(global_value("RegExp"), [
              v(
                "^moonsuite-input:\\/\\/[A-Za-z0-9._-]+(?:\\/[A-Za-z0-9._-]+)*$",
              ),
              v(""),
            ]),
            "test",
            [value],
          )
        },
      ),
      () => {
        v(
          !truthy(
            call(call(value, "split", [v("/")]), "some", [
              v(fn(part : V) -> V {
                return fallback(v(same(part, v(".."))), () => {
                  v(same(part, v(".")))
                })
              }),
            ]),
          ),
        )
      },
    )
  })
  if truthy(
      fallback(
        v(
          !truthy(
            call(global_value("Array"), "isArray", [
              opt(plan, "referenceProvenance"),
            ]),
          ),
        ),
        () => v(scalar(prop(plan, "referenceProvenance"), "length") > 64.0),
      ),
    ) {
    invoke(reject.val, [
      v("invalid-plan"),
      v("bounded provenance array required"),
    ])
    |> ignore
  }
  for record in entries(prop(plan, "referenceProvenance")) {
    invoke(exact.val, [
      record,
      sequence([v("referenceId"), v("source"), v("license"), v("confidence")]),
      sequence([v("digest")]),
    ])
    |> ignore
    identifier(prop(record, "referenceId"), v("referenceId")) |> ignore
    if truthy(
        fallback(
          fallback(v(!truthy(invoke(local_value, [prop(record, "source")]))), () => {
            v(
              !truthy(
                invoke(texts.val, [
                  sequence([prop(record, "license"), prop(record, "confidence")]),
                  v(2),
                ]),
              ),
            )
          }),
          () => {
            then_value(v(!same(prop(record, "digest"), undef())), () => {
              v(
                !truthy(
                  call(
                    make(global_value("RegExp"), [
                      v("^sha256:[a-f0-9]{64}$"),
                      v(""),
                    ]),
                    "test",
                    [prop(record, "digest")],
                  ),
                ),
              )
            })
          },
        ),
      ) {
      invoke(reject.val, [v("invalid-plan"), v("invalid provenance record")])
      |> ignore
    }
  }
  let b : V = prop(plan, "referenceBundle")
  if truthy(v(same(b, undef()))) {
    return undef()
  }
  invoke(exact.val, [
    b,
    sequence([
      v("imageRef"),
      v("sourceDigest"),
      v("suppliedScale"),
      v("observedCues"),
      v("estimates"),
      v("occlusions"),
      v("unknowns"),
      v("intendedConsumers"),
    ]),
    sequence([v("artifactRef")]),
  ])
  |> ignore
  invoke(exact.val, [
    prop(b, "suppliedScale"),
    sequence([v("dimension"), v("valueMm"), v("source"), v("derivedFromPixels")]),
  ])
  |> ignore
  if truthy(
      fallback(
        fallback(
          fallback(v(!truthy(invoke(local_value, [prop(b, "imageRef")]))), () => {
            then_value(v(!same(prop(b, "artifactRef"), undef())), () => {
              v(!truthy(invoke(local_value, [prop(b, "artifactRef")])))
            })
          }),
          () => {
            v(
              !truthy(
                invoke(texts.val, [
                  sequence([
                    prop(prop(b, "suppliedScale"), "dimension"),
                    prop(prop(b, "suppliedScale"), "source"),
                  ]),
                  v(2),
                ]),
              ),
            )
          },
        ),
        () => {
          v(
            !truthy(
              call(
                sequence([
                  v("observedCues"),
                  v("estimates"),
                  v("occlusions"),
                  v("unknowns"),
                  v("intendedConsumers"),
                ]),
                "every",
                [
                  v(fn(k : V) -> V {
                    return invoke(texts.val, [lookup(b, k), v(0)])
                  }),
                ],
              ),
            ),
          )
        },
      ),
    ) {
    invoke(reject.val, [v("invalid-plan"), v("invalid reference bundle")])
    |> ignore
  }
  undef()
}

///|
fn validate_bounded_request(r : V, operation : V, input : V, output : V) -> V {
  invoke(exact.val, [
    r,
    sequence([
      v("request_id"),
      v("run_id"),
      v("book_id"),
      v("work_item_id"),
      v("declaration_id"),
      v("attempt_id"),
      v("idempotency_key"),
      v("product_id"),
      v("operation"),
      v("requested_authority"),
      v("acceptance_criteria"),
      v("input_contracts"),
      v("output_contracts"),
      v("required_claim"),
      v("input_digest"),
      v("input_artifacts"),
      v("timeout_ms"),
      v("created_at"),
    ]),
  ])
  |> ignore
  for
    k in entries(
      sequence([
        v("request_id"),
        v("run_id"),
        v("book_id"),
        v("work_item_id"),
        v("declaration_id"),
        v("attempt_id"),
      ]),
    ) {
    identifier(lookup(r, k), k) |> ignore
  }
  if truthy(
      fallback(
        fallback(
          v(!same(v(type_name(prop(r, "idempotency_key"))), v("string"))),
          () => v(scalar(prop(r, "idempotency_key"), "length") > 1024.0),
        ),
        () => {
          v(
            !truthy(
              call(
                make(global_value("RegExp"), [v("^[\\x21-\\x7e]+$"), v("")]),
                "test",
                [prop(r, "idempotency_key")],
              ),
            ),
          )
        },
      ),
    ) {
    invoke(reject.val, [v("invalid-identity"), v("idempotency_key")]) |> ignore
  }
  if truthy(
      fallback(
        fallback(
          fallback(v(!same(prop(r, "product_id"), v("moonmold"))), () => {
            v(!same(prop(r, "operation"), operation))
          }),
          () => {
            v(!same(prop(r, "requested_authority"), v("workspace-mutation")))
          },
        ),
        () => v(!same(prop(r, "required_claim"), v("digital-artifact"))),
      ),
    ) {
    invoke(reject.val, [
      v("invalid-flow-contract"),
      v("operation, authority or claim mismatch"),
    ])
    |> ignore
  }
  if truthy(
      fallback(
        v(
          !same(
            call(global_value("JSON"), "stringify", [prop(r, "input_contracts")]),
            call(global_value("JSON"), "stringify", [sequence([input])]),
          ),
        ),
        () => {
          v(
            !same(
              call(global_value("JSON"), "stringify", [
                prop(r, "output_contracts"),
              ]),
              call(global_value("JSON"), "stringify", [sequence([output])]),
            ),
          )
        },
      ),
    ) {
    invoke(reject.val, [v("invalid-flow-contract"), v("schema mismatch")])
    |> ignore
  }
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              fallback(
                fallback(
                  v(
                    !truthy(
                      invoke(texts.val, [prop(r, "acceptance_criteria"), v(1)]),
                    ),
                  ),
                  () => {
                    v(
                      !truthy(
                        invoke(texts.val, [
                          prop(r, "input_artifacts"),
                          v(1),
                          v(1),
                        ]),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !truthy(
                      call(
                        make(global_value("RegExp"), [
                          v("^sha256:[a-f0-9]{64}$"),
                          v(""),
                        ]),
                        "test",
                        [prop(r, "input_digest")],
                      ),
                    ),
                  )
                },
              ),
              () => {
                v(
                  !truthy(
                    call(global_value("Number"), "isSafeInteger", [
                      prop(r, "timeout_ms"),
                    ]),
                  ),
                )
              },
            ),
            () => v(number(prop(r, "timeout_ms")) < 1.0),
          ),
          () => v(number(prop(r, "timeout_ms")) > 120000.0),
        ),
        () => v(!truthy(invoke(utc.val, [prop(r, "created_at")]))),
      ),
    ) {
    invoke(reject.val, [
      v("invalid-flow-request"),
      v("invalid inputs, deadline or timestamp"),
    ])
    |> ignore
  }
  return r
}

///|
fn validate_primitive_plan(p : V) -> V {
  invoke(exact.val, [
    p,
    sequence([
      v("schema"),
      v("id"),
      v("units"),
      v("coordinateFrame"),
      v("recordedAt"),
      v("scaleEvidence"),
      v("referenceProvenance"),
      v("unknowns"),
      v("components"),
    ]),
  ])
  |> ignore
  identifier(prop(p, "id"), v("plan.id")) |> ignore
  if truthy(
      fallback(
        fallback(
          fallback(
            v(!same(prop(p, "schema"), v("moonmold-building-plan-v1"))),
            () => v(!same(prop(p, "units"), v("mm"))),
          ),
          () => v(!same(prop(p, "coordinateFrame"), v("z-up-right-handed"))),
        ),
        () => v(!truthy(invoke(utc.val, [prop(p, "recordedAt")]))),
      ),
    ) {
    invoke(reject.val, [v("invalid-plan"), v("explicit mm/z-up plan required")])
    |> ignore
  }
  invoke(exact.val, [
    prop(p, "scaleEvidence"),
    sequence([v("source"), v("valueMm"), v("confidence")]),
  ])
  |> ignore
  if truthy(
      fallback(
        v(
          !truthy(
            invoke(texts.val, [
              sequence([
                prop(prop(p, "scaleEvidence"), "source"),
                prop(prop(p, "scaleEvidence"), "confidence"),
              ]),
              v(2),
            ]),
          ),
        ),
        () => {
          v(
            !truthy(
              invoke(finite.val, [
                prop(prop(p, "scaleEvidence"), "valueMm"),
                v(0.001),
                v(1000000),
              ]),
            ),
          )
        },
      ),
    ) {
    invoke(reject.val, [v("invalid-plan"), v("bounded explicit scale required")])
    |> ignore
  }
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              fallback(
                v(
                  !truthy(
                    call(global_value("Array"), "isArray", [
                      prop(p, "referenceProvenance"),
                    ]),
                  ),
                ),
                () => {
                  v(!same(prop(prop(p, "referenceProvenance"), "length"), v(0)))
                },
              ),
              () => v(!truthy(invoke(texts.val, [prop(p, "unknowns"), v(1)]))),
            ),
            () => {
              v(
                !truthy(
                  call(global_value("Array"), "isArray", [prop(p, "components")]),
                ),
              )
            },
          ),
          () => v(scalar(prop(p, "components"), "length") < 2.0),
        ),
        () => v(scalar(prop(p, "components"), "length") > 32.0),
      ),
    ) {
    invoke(reject.val, [
      v("invalid-plan"),
      v(
        "2..32 primitives, explicit unknowns and no external reference intake required",
      ),
    ])
    |> ignore
  }
  let ids : V = make(global_value("Set"), [])
  for c in entries(prop(p, "components")) {
    invoke(exact.val, [
      c,
      sequence([
        v("id"),
        v("kind"),
        v("dimensions"),
        v("position"),
        v("materialId"),
      ]),
    ])
    |> ignore
    identifier(prop(c, "id"), v("component.id")) |> ignore
    identifier(prop(c, "materialId"), v("materialId")) |> ignore
    if truthy(call(ids, "has", [prop(c, "id")])) {
      invoke(reject.val, [v("invalid-plan"), v("duplicate component id")])
      |> ignore
    }
    call(ids, "add", [prop(c, "id")]) |> ignore
    if truthy(
        v(
          !truthy(
            call(sequence([v("box"), v("cylinder")]), "includes", [
              prop(c, "kind"),
            ]),
          ),
        ),
      ) {
      invoke(reject.val, [
        v("unsupported-primitive"),
        v("boxes and cylinders only"),
      ])
      |> ignore
    }
    invoke(exact.val, [
      prop(c, "position"),
      sequence([v("xMm"), v("yMm"), v("zMm")]),
    ])
    |> ignore
    if truthy(
        v(
          !truthy(
            call(
              call(global_value("Object"), "values", [prop(c, "position")]),
              "every",
              [
                v(fn(x : V) -> V {
                  return invoke(finite.val, [x, v(-1000000.0), v(1000000)])
                }),
              ],
            ),
          ),
        ),
      ) {
      invoke(reject.val, [v("invalid-plan"), v("bounded position required")])
      |> ignore
    }
    invoke(exact.val, [
      prop(c, "dimensions"),
      if truthy(v(same(prop(c, "kind"), v("box")))) {
        sequence([v("widthMm"), v("depthMm"), v("heightMm")])
      } else {
        sequence([v("radiusMm"), v("heightMm"), v("sides")])
      },
    ])
    |> ignore
    for
      element_5872 in entries(
        call(global_value("Object"), "entries", [prop(c, "dimensions")]),
      ) {
      let group_5872 : V = element_5872
      let key : V = opt(group_5872, "0")
      let v_value : V = opt(group_5872, "1")
      if truthy(
          if truthy(v(same(key, v("sides")))) {
            fallback(
              fallback(
                v(!truthy(call(global_value("Number"), "isInteger", [v_value]))),
                () => v(number(v_value) < 8.0),
              ),
              () => v(number(v_value) > 256.0),
            )
          } else {
            v(!truthy(invoke(finite.val, [v_value, v(0.001), v(1000000)])))
          },
        ) {
        invoke(reject.val, [v("invalid-plan"), v("bounded dimensions required")])
        |> ignore
      }
    }
  }
  return p
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  reject.val = v(fn(code : V, message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        code, message,
      ]),
    )
  })
  exact.val = v(fn(obj_value : V, required : V, arg_2 : V) -> V {
    let optional : V = default_value(arg_2, () => sequence([]))
    if truthy(
        fallback(
          fallback(
            fallback(
              fallback(v(!truthy(obj_value)), () => {
                v(!same(v(type_name(obj_value)), v("object")))
              }),
              () => call(global_value("Array"), "isArray", [obj_value]),
            ),
            () => {
              call(required, "some", [
                v(fn(k : V) -> V {
                  return v(
                    !truthy(
                      call(global_value("Reflect"), "has", [obj_value, k]),
                    ),
                  )
                }),
              ])
            },
          ),
          () => {
            call(call(global_value("Object"), "keys", [obj_value]), "some", [
              v(fn(k : V) -> V {
                return v(
                  !truthy(
                    call(
                      sequence(
                        spread([
                          v(call(global_value("Array"), "from", [required])),
                          v(call(global_value("Array"), "from", [optional])),
                        ]).cast(),
                      ),
                      "includes",
                      [k],
                    ),
                  ),
                )
              }),
            ])
          },
        ),
      ) {
      invoke(reject.val, [
        v("invalid-schema"),
        v("missing or unsupported properties"),
      ])
      |> ignore
    }
    undef()
  })
  finite.val = v(fn(v_value : V, min : V, max : V) -> V {
    return then_value(
      then_value(
        then_value(v(same(v(type_name(v_value)), v("number"))), () => {
          call(global_value("Number"), "isFinite", [v_value])
        }),
        () => v(number(v_value) >= number(min)),
      ),
      () => v(number(v_value) <= number(max)),
    )
  })
  texts.val = v(fn(v_value : V, min : V, arg_2 : V) -> V {
    let max : V = default_value(arg_2, () => v(64))
    return then_value(
      then_value(
        then_value(call(global_value("Array"), "isArray", [v_value]), () => {
          v(scalar(v_value, "length") >= number(min))
        }),
        () => v(scalar(v_value, "length") <= number(max)),
      ),
      () => {
        call(v_value, "every", [
          v(fn(x : V) -> V {
            return then_value(
              then_value(v(same(v(type_name(x)), v("string"))), () => {
                v(scalar(x, "length") > 0.0)
              }),
              () => v(scalar(x, "length") <= 2048.0),
            )
          }),
        ])
      },
    )
  })
  utc.val = v(fn(v_value : V) -> V {
    return then_value(
      then_value(
        then_value(v(same(v(type_name(v_value)), v("string"))), () => {
          call(
            make(global_value("RegExp"), [
              v("^\\d{4}-\\d\\d-\\d\\dT\\d\\d:\\d\\d:\\d\\dZ$"),
              v(""),
            ]),
            "test",
            [v_value],
          )
        }),
        () => {
          call(global_value("Number"), "isFinite", [
            call(global_value("Date"), "parse", [v_value]),
          ])
        },
      ),
      () => {
        v(
          same(
            call(
              call(make(global_value("Date"), [v_value]), "toISOString", []),
              "replace",
              [v(".000Z"), v("Z")],
            ),
            v_value,
          ),
        )
      },
    )
  })
  obj([
    ("reject", reject.val),
    ("identifier", v(identifier)),
    ("validateNativeRequest", v(validate_native_request)),
    ("validateNativeMetadata", v(validate_native_metadata)),
    ("validatePrimitivePlan", v(validate_primitive_plan)),
  ])
}
