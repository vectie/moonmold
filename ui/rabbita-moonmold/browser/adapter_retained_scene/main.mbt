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
  truthy,
  string,
  number,
  same,
  obj,
  merge,
  sequence,
  entries,
  fallback,
  then_value,
  type_name,
  wait,
  promise,
  scalar,
  throw_value,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_journal : Ref[V] = Ref(undef())

///|
let k_retained_limits : Ref[V] = Ref(undef())

///|
let sha : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

///|
fn journal_bytes(workspace : V) -> V {
  promise(() => {
    let file : V = @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_2"), "default"), "join", [
        workspace,
        k_journal.val,
      ])
    })
    let attempted = wrap_async(() => {
      if truthy(
          v(
            number(
              prop(
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_1"), "stat"), [
                    file,
                  ])
                }),
                "size",
              ),
            ) >
            number(prop(k_retained_limits.val, "journal_bytes")),
          ),
        ) {
        @host.checked(() => {
          invoke(reject.val, [
            v("retained-scene-limit"),
            v(
              "Retained scene exceeds the bounded journal size; no partial inventory was produced",
            ),
          ])
        })
        |> ignore
      }
      let bytes : V = wait(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [file])
      })
      if truthy(
          v(
            scalar(bytes, "length") >
            number(prop(k_retained_limits.val, "journal_bytes")),
          ),
        ) {
        @host.checked(() => {
          invoke(reject.val, [
            v("retained-scene-limit"),
            v("Retained scene exceeds the bounded journal size"),
          ])
        })
        |> ignore
      }
      return bytes
    })
    match attempted {
      Ok(value) => return value
      Err(thrown) => {
        let error_value = thrown
        if truthy(v(same(prop(error_value, "code"), v("ENOENT")))) {
          return @host.checked(() => {
            call(global_value("Buffer"), "from", [v("[]")])
          })
        }
        return @host.reject(error_value)
      }
    }
  })
}

///|
fn retained_scene(
  workspace : V,
  project_id : V,
  model_id : V,
  load_run : V,
) -> V {
  promise(() => {
    let bytes : V = wait(() => journal_bytes(workspace))
    let journal : V = @host.checked(() => {
      call(global_value("JSON"), "parse", [bytes])
    })
    if truthy(
        @host.checked(() => {
          fallback(
            v(!truthy(call(global_value("Array"), "isArray", [journal]))),
            () => {
              v(
                scalar(journal, "length") >
                number(prop(k_retained_limits.val, "journal_entries")),
              )
            },
          )
        }),
      ) {
      @host.checked(() => {
        invoke(reject.val, [
          v("retained-scene-limit"),
          v(
            "Retained scene requires a bounded complete journal; no partial inventory was produced",
          ),
        ])
      })
      |> ignore
    }
    let operations : V = sequence([])
    let mut parent : V = v("mm1-empty-scene")
    for entry in entries(journal) {
      let run : V = wait(() => {
        invoke(load_run, [opt(opt(entry, "flow_request"), "attempt_id")])
      })
      if truthy(
          @host.checked(() => {
            fallback(
              fallback(
                fallback(
                  fallback(
                    fallback(
                      fallback(
                        fallback(
                          fallback(v(!truthy(run)), () => {
                            v(
                              !same(
                                invoke(
                                  prop(
                                    prop(api_bindings, "dependency_3"),
                                    "canonicalJson",
                                  ),
                                  [prop(run, "request")],
                                ),
                                invoke(
                                  prop(
                                    prop(api_bindings, "dependency_3"),
                                    "canonicalJson",
                                  ),
                                  [prop(entry, "spatial_request")],
                                ),
                              ),
                            )
                          }),
                          () => {
                            v(
                              !same(
                                invoke(
                                  prop(
                                    prop(api_bindings, "dependency_3"),
                                    "canonicalJson",
                                  ),
                                  [prop(run, "flow_request")],
                                ),
                                invoke(
                                  prop(
                                    prop(api_bindings, "dependency_3"),
                                    "canonicalJson",
                                  ),
                                  [prop(entry, "flow_request")],
                                ),
                              ),
                            )
                          },
                        ),
                        () => {
                          v(
                            !same(
                              prop(prop(run, "flow_request"), "operation"),
                              v("spatial.operation.execute"),
                            ),
                          )
                        },
                      ),
                      () => {
                        v(
                          !same(
                            prop(prop(run, "result"), "status"),
                            v("succeeded"),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !truthy(
                          call(
                            sequence([v("applied"), v("idempotent-no-op")]),
                            "includes",
                            [opt(prop(run, "receipt"), "outcome")],
                          ),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      !same(
                        opt(
                          prop(prop(run, "receipt"), "backend_qualification"),
                          "selected_backend",
                        ),
                        prop(
                          prop(
                            prop(api_bindings, "dependency_4"),
                            "DELIVERY_BACKEND",
                          ),
                          "mode",
                        ),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !same(
                      opt(
                        prop(prop(run, "receipt"), "backend_qualification"),
                        "blender_evidence",
                      ),
                      v(false),
                    ),
                  )
                },
              ),
              () => {
                v(
                  !same(
                    prop(prop(run, "receipt"), "physical_authority"),
                    v(false),
                  ),
                )
              },
            )
          }),
        ) {
        @host.checked(() => {
          invoke(reject.val, [
            v("retained-scene-integrity"),
            v(
              "Journal source is not bound to its verified deterministic execution receipt",
            ),
          ])
        })
        |> ignore
      }
      if truthy(v(same(prop(prop(run, "receipt"), "outcome"), v("applied")))) {
        if truthy(
            fallback(
              fallback(
                v(!same(prop(prop(run, "receipt"), "before_digest"), parent)),
                () => {
                  v(
                    !same(
                      v(type_name(prop(prop(run, "receipt"), "after_digest"))),
                      v("string"),
                    ),
                  )
                },
              ),
              () => v(!truthy(prop(prop(run, "receipt"), "after_digest"))),
            ),
          ) {
          @host.checked(() => {
            invoke(reject.val, [
              v("retained-scene-integrity"),
              v("Applied workspace scene lineage is discontinuous"),
            ])
          })
          |> ignore
        }
        @host.checked(() => {
          parent = prop(prop(run, "receipt"), "after_digest")
          parent
        })
        |> ignore
        if truthy(
            then_value(
              v(same(prop(prop(run, "request"), "project_id"), project_id)),
              () => v(same(prop(prop(run, "request"), "model_id"), model_id)),
            ),
          ) {
          @host.checked(() => {
            call(operations, "push", [prop(prop(run, "request"), "operation")])
          })
          |> ignore
        }
      }
    }
    if truthy(
        v(
          !truthy(call(bytes, "equals", [wait(() => journal_bytes(workspace))])),
        ),
      ) {
      @host.checked(() => {
        invoke(reject.val, [
          v("retained-scene-changed"),
          v(
            "Workspace changed while reading retained objects; refresh to obtain one complete snapshot",
          ),
        ])
      })
      |> ignore
    }
    let base : V = @host.checked(() => {
      obj([
        ("contract_id", v("moonmold.retained-scene.v1")),
        ("project_id", project_id),
        ("model_id", model_id),
        ("workspace_parent_digest", parent),
        ("journal_digest", invoke(sha.val, [bytes])),
        ("journal_entries", prop(journal, "length")),
        (
          "backend",
          prop(prop(api_bindings, "dependency_4"), "DELIVERY_BACKEND"),
        ),
        ("dimension_units", v("mm")),
        ("translation_units", v("mm")),
        ("physical_authority", v(false)),
        (
          "as_of",
          v(
            "verified journal snapshot; refresh after other workspace operations",
          ),
        ),
        ("limits", k_retained_limits.val),
      ])
    })
    if truthy(v(!truthy(prop(operations, "length")))) {
      return merge([
        obj([]),
        base,
        obj([
          ("status", v("empty")),
          ("message", v("No applied model operations in this project/model")),
          ("objects", sequence([])),
          ("preview_data_url", absent),
          ("model", absent),
        ]),
      ])
    }
    let mut model : V = undef()
    let attempted = wrap_async(() => {
      @host.checked(() => {
        model = invoke(
          prop(prop(api_bindings, "dependency_4"), "reconstructModel"),
          [operations, obj([("allowEmpty", v(true))])],
        )
        model
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        if truthy(
            @host.checked(() => {
              v(
                !truthy(
                  call(
                    prop(
                      prop(
                        prop(api_bindings, "dependency_3"),
                        "AdapterRejection",
                      ),
                      "prototype",
                    ),
                    "isPrototypeOf",
                    [error_value],
                  ),
                ),
              )
            }),
          ) {
          return @host.reject(error_value)
        }
        return merge([
          obj([]),
          base,
          obj([
            ("status", v("unsupported")),
            (
              "message",
              v(
                string(prop(error_value, "code")) +
                ": " +
                string(prop(error_value, "message")),
              ),
            ),
            ("objects", sequence([])),
            ("preview_data_url", absent),
            ("model", absent),
          ]),
        ])
      }
    }
    if truthy(
        v(
          scalar(prop(model, "objects"), "length") >
          number(prop(k_retained_limits.val, "objects")),
        ),
      ) {
      @host.checked(() => {
        invoke(reject.val, [
          v("retained-scene-limit"),
          v(
            "Model exceeds the 100-object inventory limit; no partial inventory was produced",
          ),
        ])
      })
      |> ignore
    }
    let source_digest : V = @host.checked(() => {
      invoke(sha.val, [
        invoke(prop(prop(api_bindings, "dependency_3"), "canonicalJson"), [
          model,
        ]),
      ])
    })
    return @host.checked(() => {
      merge([
        obj([]),
        base,
        obj([
          ("status", v("ready")),
          (
            "message",
            if truthy(prop(prop(model, "objects"), "length")) {
              v(
                "Verified retained primitives; selection only prepares a request",
              )
            } else {
              v("Model exists with no retained primitives")
            },
          ),
          ("model", model),
          ("objects", prop(model, "objects")),
          ("source_digest", source_digest),
          (
            "preview_data_url",
            if truthy(prop(prop(model, "objects"), "length")) {
              v(
                "data:image/svg+xml;base64," +
                string(
                  call(
                    call(global_value("Buffer"), "from", [
                      invoke(
                        prop(prop(api_bindings, "dependency_4"), "renderSvg"),
                        [model, source_digest],
                      ),
                    ]),
                    "toString",
                    [v("base64")],
                  ),
                ),
              )
            } else {
              absent
            },
          ),
        ]),
      ])
    })
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  k_journal.val = v(
    ".moonsuite/products/moonmold/runtime/semantic-journal.json",
  )
  k_retained_limits.val = call(global_value("Object"), "freeze", [
    obj([
      ("journal_bytes", v(4.0 * 1024.0 * 1024.0)),
      ("journal_entries", v(2000)),
      ("objects", v(100)),
    ]),
  ])
  sha.val = v(fn(bytes : V) -> V {
    return v(
      "sha256:" +
      string(
        call(
          call(
            invoke(prop(prop(api_bindings, "dependency_0"), "createHash"), [
              v("sha256"),
            ]),
            "update",
            [bytes],
          ),
          "digest",
          [v("hex")],
        ),
      ),
    )
  })
  reject.val = v(fn(code : V, message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_3"), "AdapterRejection"), [
        code, message,
      ]),
    )
  })
  obj([
    ("RETAINED_LIMITS", k_retained_limits.val),
    ("retainedScene", v(retained_scene)),
  ])
}
