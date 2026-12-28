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
  merge,
  sequence,
  entries,
  fallback,
  coalesce,
  then_value,
  default_value,
  type_name,
  wait,
  promise,
  scalar,
  throw_value,
  wrap_exception,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_repo : Ref[V] = Ref(undef())

///|
let k_adapter_id : Ref[V] = Ref(undef())

///|
let k_max_body : Ref[V] = Ref(undef())

///|
fn safe_identity(value : V, field : V) -> V {
  if truthy(
      fallback(v(!same(v(type_name(value)), v("string"))), () => {
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [
                v("^[a-zA-Z0-9][a-zA-Z0-9._:-]{0,127}$"),
                v(""),
              ]),
              "test",
              [value],
            ),
          ),
        )
      }),
    ) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
        v("invalid-identity"),
        v(string(field) + " is malformed"),
      ]),
    )
  }
  return value
}

///|
fn safe_ref(value : V) -> V {
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              fallback(v(!same(v(type_name(value)), v("string"))), () => {
                v(same(prop(value, "length"), v(0)))
              }),
              () => call(value, "includes", [v("\u0000")]),
            ),
            () => call(value, "includes", [v("://")]),
          ),
          () => {
            call(
              prop(prop(api_bindings, "dependency_26"), "default"),
              "isAbsolute",
              [value],
            )
          },
        ),
        () => {
          call(
            call(call(value, "replaceAll", [v("\\"), v("/")]), "split", [v("/")]),
            "some",
            [
              v(fn(part : V) -> V {
                return fallback(
                  fallback(v(same(part, v(""))), () => v(same(part, v(".")))),
                  () => v(same(part, v(".."))),
                )
              }),
            ],
          )
        },
      ),
    ) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
        v("workspace-boundary"),
        v(
          "operator references must be workspace-relative without traversal or URL syntax",
        ),
      ]),
    )
  }
  return value
}

///|
fn resolve_ref(workspace_root : V, reference : V) -> V {
  let resolved : V = call(
    prop(prop(api_bindings, "dependency_26"), "default"),
    "resolve",
    [workspace_root, safe_ref(reference)],
  )
  if truthy(
      v(
        !truthy(
          call(resolved, "startsWith", [
            v(
              string(workspace_root) +
              string(
                prop(
                  prop(prop(api_bindings, "dependency_26"), "default"),
                  "sep",
                ),
              ),
            ),
          ]),
        ),
      ),
    ) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
        v("workspace-boundary"),
        v("operator reference escapes workspace"),
      ]),
    )
  }
  return resolved
}

///|
fn exact_keys(value : V, allowed : V, label : V) -> V {
  if truthy(
      fallback(
        fallback(v(!truthy(value)), () => {
          v(!same(v(type_name(value)), v("object")))
        }),
        () => call(global_value("Array"), "isArray", [value]),
      ),
    ) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
        v("invalid-request"),
        v(string(label) + " must be an object"),
      ]),
    )
  }
  let extras : V = call(
    call(global_value("Object"), "keys", [value]),
    "filter",
    [
      v(fn(key : V) -> V { return v(!truthy(call(allowed, "includes", [key]))) }),
    ],
  )
  if truthy(v(scalar(extras, "length") > 0.0)) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
        v("unexpected-field"),
        v(string(label) + " contains undeclared fields"),
        obj([("extras", call(extras, "sort", []))]),
      ]),
    )
  }
  undef()
}

///|
fn semantic_envelope(workspace_root : V, spatial : V) -> V {
  exact_keys(
    spatial,
    sequence([
      v("contract_id"),
      v("request_id"),
      v("idempotency_key"),
      v("project_id"),
      v("model_id"),
      v("expected_parent_digest"),
      v("authority"),
      v("operation"),
      v("intent"),
      v("reference_artifacts"),
      v("constraints"),
      v("backend_preference"),
    ]),
    v("spatial request"),
  )
  |> ignore
  if truthy(
      v(
        !same(
          prop(spatial, "contract_id"),
          v("moonmold.spatial-operation-request.v1"),
        ),
      ),
    ) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
        v("invalid-contract"),
        v("unsupported spatial request contract"),
      ]),
    )
  }
  if truthy(
      then_value(v(!same(prop(spatial, "backend_preference"), undef())), () => {
        v(!same(prop(spatial, "backend_preference"), v("mock-reference")))
      }),
    ) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
        v("backend-unavailable"),
        v("The semantic operator supports only mock-reference."),
      ]),
    )
  }
  exact_keys(
    prop(spatial, "operation"),
    sequence([v("method"), v("params")]),
    v("semantic operation"),
  )
  |> ignore
  let authority : V = lookup(
    obj([
      ("Observe", v("observe")),
      ("CognitiveMaintenance", v("cognitive-maintenance")),
      ("SandboxExecution", v("sandbox-execution")),
      ("WorkspaceMutation", v("workspace-mutation")),
    ]),
    prop(spatial, "authority"),
  )
  if truthy(v(!truthy(authority))) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
        v("authority-exceeded"),
        v("unsupported spatial authority"),
      ]),
    )
  }
  if truthy(
      v(
        !truthy(
          call(global_value("Array"), "isArray", [
            coalesce(prop(spatial, "reference_artifacts"), () => sequence([])),
          ]),
        ),
      ),
    ) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
        v("invalid-reference-set"),
        v("reference_artifacts must be an array"),
      ]),
    )
  }
  for
    reference in entries(
      coalesce(prop(spatial, "reference_artifacts"), () => sequence([])),
    ) {
    safe_ref(reference) |> ignore
  }
  let params : V = invoke(global_value("structuredClone"), [
    prop(prop(spatial, "operation"), "params"),
  ])
  if truthy(
      v(
        same(
          prop(prop(spatial, "operation"), "method"),
          v("representation.export"),
        ),
      ),
    ) {
    let group_6583 : V = output_reference(
      workspace_root,
      prop(params, "outputPath"),
    )
    let reference : V = opt(group_6583, "0")
    let output_path : V = opt(group_6583, "1")
    put(params, "outputPath", output_path) |> ignore
    ({
      reference |> ignore
      undef()
    })
    |> ignore
  }
  return invoke(prop(prop(api_bindings, "dependency_46"), "validateEnvelope"), [
    obj([
      ("projectId", safe_identity(prop(spatial, "project_id"), v("project_id"))),
      ("sessionId", v("moonmold-operator")),
      ("modelId", safe_identity(prop(spatial, "model_id"), v("model_id"))),
      ("requestId", safe_identity(prop(spatial, "request_id"), v("request_id"))),
      (
        "idempotencyKey",
        safe_identity(prop(spatial, "idempotency_key"), v("idempotency_key")),
      ),
      ("expectedParentDigest", prop(spatial, "expected_parent_digest")),
      ("workspaceRoot", workspace_root),
      ("deadlineMs", v(120000)),
      ("authority", authority),
      ("method", prop(prop(spatial, "operation"), "method")),
      ("params", params),
    ]),
  ])
}

///|
fn output_reference(workspace_root : V, value : V) -> V {
  if truthy(v(!same(v(type_name(value)), v("string")))) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
        v("workspace-boundary"),
        v("outputPath is required"),
      ]),
    )
  }
  if truthy(
      call(prop(prop(api_bindings, "dependency_26"), "default"), "isAbsolute", [
        value,
      ]),
    ) {
    let resolved : V = call(
      prop(prop(api_bindings, "dependency_26"), "default"),
      "resolve",
      [value],
    )
    if truthy(
        v(
          !truthy(
            call(resolved, "startsWith", [
              v(
                string(workspace_root) +
                string(
                  prop(
                    prop(prop(api_bindings, "dependency_26"), "default"),
                    "sep",
                  ),
                ),
              ),
            ]),
          ),
        ),
      ) {
      return throw_value(
        make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
          v("workspace-boundary"),
          v("outputPath escapes workspace"),
        ]),
      )
    }
    return sequence([
      call(prop(prop(api_bindings, "dependency_26"), "default"), "relative", [
        workspace_root, resolved,
      ]),
      resolved,
    ])
  }
  let reference : V = safe_ref(value)
  return sequence([reference, resolve_ref(workspace_root, reference)])
}

///|
fn operation_policy(mode : V) -> V {
  if truthy(v(same(mode, v("validate")))) {
    return obj([
      ("operation", v("spatial.operation.validate")),
      ("authority", v("sandbox-execution")),
      ("requiredClaim", v("observation")),
    ])
  }
  if truthy(v(same(mode, v("execute")))) {
    return obj([
      ("operation", v("spatial.operation.execute")),
      ("authority", v("workspace-mutation")),
      ("requiredClaim", v("digital-artifact")),
    ])
  }
  return throw_value(
    make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
      v("invalid-operation"),
      v("mode must be validate or execute"),
    ]),
  )
}

///|
fn input_artifact_set_digest(artifacts : V) -> V {
  let identities : V = sequence([])
  for element_8344 in entries(artifacts) {
    let group_8344 : V = element_8344
    let reference : V = opt(group_8344, "0")
    let bytes : V = opt(group_8344, "1")
    let identity : V = v(
      "sha256:" +
      string(
        call(
          call(
            invoke(prop(prop(api_bindings, "dependency_21"), "createHash"), [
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
    call(identities, "push", [v(string(reference) + "|" + string(identity))])
    |> ignore
  }
  return v(
    "sha256:" +
    string(
      call(
        call(
          invoke(prop(prop(api_bindings, "dependency_21"), "createHash"), [
            v("sha256"),
          ]),
          "update",
          [call(identities, "join", [v("\n")])],
        ),
        "digest",
        [v("hex")],
      ),
    ),
  )
}

///|
fn generic_request(spatial : V, mode : V, input_ref : V, input_digest : V) -> V {
  let policy : V = operation_policy(mode)
  let suffix : V = if truthy(v(same(mode, v("execute")))) {
    v("exec")
  } else {
    v("validation")
  }
  return obj([
    (
      "request_id",
      v("flow-" + string(prop(spatial, "request_id")) + "-" + string(suffix)),
    ),
    ("run_id", v("operator-" + string(prop(spatial, "project_id")))),
    ("book_id", v("moonmold-" + string(prop(spatial, "project_id")))),
    (
      "work_item_id",
      v(string(prop(spatial, "model_id")) + "-" + string(suffix)),
    ),
    (
      "declaration_id",
      v(string(k_adapter_id.val) + "/" + string(prop(policy, "operation"))),
    ),
    (
      "attempt_id",
      v("attempt-" + string(prop(spatial, "request_id")) + "-" + string(suffix)),
    ),
    (
      "idempotency_key",
      v(string(prop(spatial, "idempotency_key")) + "/" + string(suffix)),
    ),
    ("product_id", v("moonmold")),
    ("operation", prop(policy, "operation")),
    ("requested_authority", prop(policy, "authority")),
    (
      "acceptance_criteria",
      sequence([
        v("physical_authority=false"),
        v("representation lineage and declared losses remain inspectable"),
      ]),
    ),
    (
      "input_contracts",
      sequence([v("moonmold/spatial-operation-request@1.0.0")]),
    ),
    (
      "output_contracts",
      sequence([v("moonmold/spatial-operation-receipt@1.0.0")]),
    ),
    ("required_claim", prop(policy, "requiredClaim")),
    ("input_digest", input_digest),
    ("input_artifacts", sequence([input_ref])),
    ("timeout_ms", v(120000)),
    ("created_at", call(make(global_value("Date"), []), "toISOString", [])),
  ])
}

///|
fn immutable_json(target : V, value : V) -> V {
  promise(() => {
    let bytes : V = @host.checked(() => {
      v(
        string(
          invoke(prop(prop(api_bindings, "dependency_46"), "canonicalJson"), [
            value,
          ]),
        ) +
        "\n",
      )
    })
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_24"), "mkdir"), [
        call(prop(prop(api_bindings, "dependency_26"), "default"), "dirname", [
          target,
        ]),
        obj([("recursive", v(true))]),
      ])
    })
    |> ignore
    let attempted = wrap_async(() => {
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_24"), "writeFile"), [
          target,
          bytes,
          obj([("encoding", v("utf8")), ("flag", v("wx"))]),
        ])
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        if truthy(
            {
              let condition = v(!same(prop(error_value, "code"), v("EEXIST")))
              if truthy(condition) {
                condition
              } else {
                v(
                  !same(
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_24"), "readFile"),
                        [target, v("utf8")],
                      )
                    }),
                    bytes,
                  ),
                )
              }
            },
          ) {
          return @host.reject(
            make(
              prop(prop(api_bindings, "dependency_46"), "AdapterRejection"),
              [
                v("immutable-output-conflict"),
                v("durable operator evidence conflicts"),
              ],
            ),
          )
        }
      }
    }
    undef()
  })
}

///|
fn serialized_json(value : V) -> V {
  return v(
    string(call(global_value("JSON"), "stringify", [value, absent, v(2)])) +
    "\n",
  )
}

///|
fn replaceable_json(target : V, value : V) -> V {
  promise(() => {
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_24"), "mkdir"), [
        call(prop(prop(api_bindings, "dependency_26"), "default"), "dirname", [
          target,
        ]),
        obj([("recursive", v(true))]),
      ])
    })
    |> ignore
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_24"), "writeFile"), [
        target,
        serialized_json(value),
        v("utf8"),
      ])
    })
    |> ignore
    undef()
  })
}

///|
fn adapter_command_args(command : V, workspace_root : V, request_path : V) -> V {
  if truthy(
      v(
        !truthy(
          call(sequence([v("invoke"), v("reconcile-report")]), "includes", [
            command,
          ]),
        ),
      ),
    ) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
        v("invalid-operation"),
        v("unsupported operator adapter command"),
      ]),
    )
  }
  return sequence([
    v("run"),
    v("--strip"),
    v("-j1"),
    v("cmd/moonflow_adapter"),
    v("--"),
    command,
    workspace_root,
    request_path,
  ])
}

///|
fn run_adapter(command : V, workspace_root : V, request_path : V) -> V {
  return make(global_value("Promise"), [
    v(fn(resolve : V, reject : V) -> V {
      let child : V = invoke(
        prop(prop(api_bindings, "dependency_22"), "spawn"),
        [
          v("moon"),
          adapter_command_args(command, workspace_root, request_path),
          obj([
            ("cwd", k_repo.val),
            ("stdio", sequence([v("ignore"), v("pipe"), v("pipe")])),
          ]),
        ],
      )
      let mut stdout : V = v("")
      let mut stderr : V = v("")
      call(prop(child, "stdout"), "on", [
        v("data"),
        v(fn(chunk : V) -> V {
          ({
            stdout = combine(stdout, chunk)
            stdout
          })
          |> ignore
          undef()
        }),
      ])
      |> ignore
      call(prop(child, "stderr"), "on", [
        v("data"),
        v(fn(chunk : V) -> V {
          ({
            stderr = combine(stderr, chunk)
            stderr
          })
          |> ignore
          undef()
        }),
      ])
      |> ignore
      call(child, "on", [v("error"), reject]) |> ignore
      call(child, "on", [
        v("close"),
        v(fn(code : V) -> V {
          let mut payload : V = undef()
          let attempted = wrap_exception(() => {
            ({
              payload = call(global_value("JSON"), "parse", [stdout])
              payload
            })
            |> ignore
            fallthrough
          })
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => {
              ignore(thrown)
              invoke(reject, [
                make(
                  prop(prop(api_bindings, "dependency_46"), "AdapterRejection"),
                  [
                    v("adapter-process-failed"),
                    v("MoonBit adapter returned an invalid response"),
                    obj([
                      ("code", code),
                      ("stderr", call(stderr, "slice", [v(0), v(1200)])),
                    ]),
                  ],
                ),
              ])
              |> ignore
              return undef()
            }
          }
          if truthy(v(!same(code, v(0)))) {
            invoke(reject, [
              make(
                prop(prop(api_bindings, "dependency_46"), "AdapterRejection"),
                [
                  coalesce(opt(prop(payload, "error"), "code"), () => {
                    v("adapter-process-failed")
                  }),
                  coalesce(opt(prop(payload, "error"), "message"), () => {
                    v("MoonBit adapter failed")
                  }),
                  obj([
                    ("code", code),
                    (
                      "path",
                      coalesce(opt(prop(payload, "error"), "path"), () => v("")),
                    ),
                    ("stderr", call(stderr, "slice", [v(0), v(1200)])),
                  ]),
                ],
              ),
            ])
            |> ignore
            return undef()
          }
          invoke(resolve, [payload]) |> ignore
          undef()
        }),
      ])
      |> ignore
      undef()
    }),
  ])
}

///|
fn read_json_if_present(target : V) -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      return call(global_value("JSON"), "parse", [
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_24"), "readFile"), [
            target,
            v("utf8"),
          ])
        }),
      ])
    })
    match attempted {
      Ok(value) => return value
      Err(thrown) => {
        let error_value = thrown
        if truthy(v(same(prop(error_value, "code"), v("ENOENT")))) {
          return absent
        }
        return @host.reject(error_value)
      }
    }
  })
}

///|
fn recovery_integrity(condition : V, message : V) -> V {
  if truthy(v(!truthy(condition))) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
        v("recovery-integrity"),
        message,
      ]),
    )
  }
  undef()
}

///|
fn bound_reviews(
  workspace_root : V,
  attempt_id : V,
  receipt_ref : V,
  receipt_bytes : V,
) -> V {
  promise(() => {
    let review_root : V = @host.checked(() => {
      resolve_ref(workspace_root, v(".moonsuite/products/moonmold/reviews"))
    })
    let expected_digest : V = @host.checked(() => {
      v(
        "sha256:" +
        string(
          call(
            call(
              invoke(prop(prop(api_bindings, "dependency_21"), "createHash"), [
                v("sha256"),
              ]),
              "update",
              [receipt_bytes],
            ),
            "digest",
            [v("hex")],
          ),
        ),
      )
    })
    let reviews : V = sequence([])
    let attempted = wrap_async(() => {
      for
        entry in entries(
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_24"), "readdir"), [
              review_root,
              obj([("withFileTypes", v(true))]),
            ])
          }),
        ) {
        if truthy(
            @host.checked(() => {
              fallback(
                v(
                  !truthy(
                    call(prop(entry, "name"), "startsWith", [
                      v(string(attempt_id) + "-"),
                    ]),
                  ),
                ),
                () => {
                  v(
                    !truthy(call(prop(entry, "name"), "endsWith", [v(".json")])),
                  )
                },
              )
            }),
          ) {
          continue
        }
        let review_identity : V = @host.checked(() => {
          call(prop(entry, "name"), "slice", [
            combine(prop(attempt_id, "length"), v(1)),
            v(-scalar(v(".json"), "length")),
          ])
        })
        @host.checked(() => {
          recovery_integrity(
            then_value(call(entry, "isFile", []), () => {
              call(
                make(global_value("RegExp"), [v("^[0-9a-f]{16}$"), v("")]),
                "test",
                [review_identity],
              )
            }),
            v("review record name is invalid for " + string(attempt_id)),
          )
        })
        |> ignore
        let review : V = wait(() => {
          read_json_if_present(
            call(prop(prop(api_bindings, "dependency_26"), "default"), "join", [
              review_root,
              prop(entry, "name"),
            ]),
          )
        })
        @host.checked(() => {
          exact_keys(
            review,
            sequence([
              v("contract_id"),
              v("attempt_id"),
              v("reviewer"),
              v("decision"),
              v("notes"),
              v("receipt_ref"),
              v("receipt_digest"),
              v("reviewed_at"),
              v("self_approved"),
              v("physical_authority"),
              v("delivery_id"),
              v("delivery_digest"),
            ]),
            v("durable named review"),
          )
        })
        |> ignore
        @host.checked(() => {
          recovery_integrity(
            then_value(
              then_value(
                then_value(
                  then_value(
                    then_value(
                      then_value(
                        then_value(
                          then_value(
                            then_value(
                              then_value(
                                v(
                                  same(
                                    prop(review, "contract_id"),
                                    v("moonmold.named-review.v1"),
                                  ),
                                ),
                                () => {
                                  v(
                                    same(prop(review, "attempt_id"), attempt_id),
                                  )
                                },
                              ),
                              () => {
                                v(
                                  same(
                                    v(type_name(prop(review, "reviewer"))),
                                    v("string"),
                                  ),
                                )
                              },
                            ),
                            () => {
                              v(
                                scalar(
                                  call(prop(review, "reviewer"), "trim", []),
                                  "length",
                                ) >=
                                2.0,
                              )
                            },
                          ),
                          () => {
                            call(
                              sequence([
                                v("approve"),
                                v("request-changes"),
                                v("reject"),
                              ]),
                              "includes",
                              [prop(review, "decision")],
                            )
                          },
                        ),
                        () => v(same(prop(review, "receipt_ref"), receipt_ref)),
                      ),
                      () => {
                        v(same(prop(review, "receipt_digest"), expected_digest))
                      },
                    ),
                    () => {
                      v(
                        same(
                          v(type_name(prop(review, "reviewed_at"))),
                          v("string"),
                        ),
                      )
                    },
                  ),
                  () => {
                    call(global_value("Number"), "isFinite", [
                      call(global_value("Date"), "parse", [
                        prop(review, "reviewed_at"),
                      ]),
                    ])
                  },
                ),
                () => v(same(prop(review, "self_approved"), v(false))),
              ),
              () => v(same(prop(review, "physical_authority"), v(false))),
            ),
            v(
              "review record is not bound to the exact receipt for " +
              string(attempt_id),
            ),
          )
        })
        |> ignore
        if truthy(
            fallback(v(!same(prop(review, "delivery_id"), undef())), () => {
              v(!same(prop(review, "delivery_digest"), undef()))
            }),
          ) {
          let delivery : V = wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_45"), "verifiedDelivery"),
              [workspace_root, prop(review, "delivery_id")],
            )
          })
          @host.checked(() => {
            recovery_integrity(
              then_value(
                then_value(
                  v(
                    same(
                      prop(prop(delivery, "manifest"), "attempt_id"),
                      attempt_id,
                    ),
                  ),
                  () => {
                    v(
                      same(
                        prop(prop(delivery, "manifest"), "receipt_digest"),
                        expected_digest,
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    same(
                      prop(delivery, "manifest_digest"),
                      prop(review, "delivery_digest"),
                    ),
                  )
                },
              ),
              v(
                "package review is not bound to the exact delivery for " +
                string(attempt_id),
              ),
            )
          })
          |> ignore
        }
        @host.checked(() => call(reviews, "push", [review])) |> ignore
      }
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        if truthy(v(!same(prop(error_value, "code"), v("ENOENT")))) {
          return @host.reject(error_value)
        }
      }
    }
    @host.checked(() => {
      call(reviews, "sort", [
        v(fn(left : V, right : V) -> V {
          return fallback(
            call(prop(left, "reviewed_at"), "localeCompare", [
              prop(right, "reviewed_at"),
            ]),
            () => {
              call(
                invoke(
                  prop(prop(api_bindings, "dependency_46"), "canonicalJson"),
                  [left],
                ),
                "localeCompare",
                [
                  invoke(
                    prop(prop(api_bindings, "dependency_46"), "canonicalJson"),
                    [right],
                  ),
                ],
              )
            },
          )
        }),
      ])
    })
    |> ignore
    return reviews
  })
}

///|
fn collect_project(workspace_root : V, spatial : V, flow_request : V) -> V {
  promise(() => {
    let attempt_root : V = @host.checked(() => {
      resolve_ref(
        workspace_root,
        v(
          ".moonsuite/products/moonmold/adapter-attempts/" +
          string(prop(flow_request, "attempt_id")),
        ),
      )
    })
    let receipt_path : V = @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_26"), "default"), "join", [
        attempt_root,
        v("operation-receipt.json"),
      ])
    })
    let receipt : V = wait(() => read_json_if_present(receipt_path))
    let representations : V = sequence([])
    let representation_root : V = @host.checked(() => {
      resolve_ref(
        workspace_root,
        v(
          ".moonsuite/products/moonmold/projects/" +
          string(safe_identity(prop(spatial, "project_id"), v("project_id"))) +
          "/" +
          string(safe_identity(prop(spatial, "model_id"), v("model_id"))) +
          "/representations",
        ),
      )
    })
    let attempted = wrap_async(() => {
      for
        name in entries(
          call(
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_24"), "readdir"), [
                representation_root,
              ])
            }),
            "sort",
            [],
          ),
        ) {
        if truthy(
            @host.checked(() => {
              v(
                !truthy(
                  call(
                    make(global_value("RegExp"), [
                      v("^[a-z0-9-]+\\.json$"),
                      v(""),
                    ]),
                    "test",
                    [name],
                  ),
                ),
              )
            }),
          ) {
          continue
        }
        let artifact : V = wait(() => {
          read_json_if_present(
            call(prop(prop(api_bindings, "dependency_26"), "default"), "join", [
              representation_root, name,
            ]),
          )
        })
        if truthy(
            v(
              same(
                opt(artifact, "contract_id"),
                v("moonmold.spatial-artifact.v1"),
              ),
            ),
          ) {
          @host.checked(() => call(representations, "push", [artifact]))
          |> ignore
        }
      }
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        if truthy(v(!same(prop(error_value, "code"), v("ENOENT")))) {
          return @host.reject(error_value)
        }
      }
    }
    let output : V = opt(
      opt(prop(spatial, "operation"), "params"),
      "outputPath",
    )
    if truthy(
        then_value(
          v(
            same(
              opt(prop(spatial, "operation"), "method"),
              v("representation.export"),
            ),
          ),
          () => v(same(v(type_name(output)), v("string"))),
        ),
      ) {
      let group_16065 : V = @host.checked(() => {
        output_reference(workspace_root, output)
      })
      let output_path : V = opt(group_16065, "1")
      let artifact : V = wait(() => read_json_if_present(output_path))
      if truthy(
          @host.checked(() => {
            then_value(artifact, () => {
              v(
                !truthy(
                  call(representations, "some", [
                    v(fn(candidate : V) -> V {
                      return v(
                        same(
                          prop(candidate, "digest"),
                          prop(artifact, "digest"),
                        ),
                      )
                    }),
                  ]),
                ),
              )
            })
          }),
        ) {
        @host.checked(() => call(representations, "push", [artifact])) |> ignore
      }
    }
    let receipt_ref : V = v(
      ".moonsuite/products/moonmold/adapter-attempts/" +
      string(prop(flow_request, "attempt_id")) +
      "/operation-receipt.json",
    )
    let reviews : V = if truthy(receipt) {
      let pending_item = bound_reviews(
        workspace_root,
        prop(flow_request, "attempt_id"),
        receipt_ref,
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_24"), "readFile"), [
            receipt_path,
          ])
        }),
      )
      wait(() => pending_item)
    } else {
      sequence([])
    }
    return obj([
      ("receipt", receipt),
      ("representations", representations),
      ("reviews", reviews),
    ])
  })
}

///|
fn next_operator_identity(workspace_root : V) -> V {
  promise(() => {
    let mut highest : V = v(0)
    for
      reference in entries(
        sequence([
          v(".moonsuite/products/moonmold/operator-inputs"),
          v(".moonsuite/products/moonmold/requests"),
        ]),
      ) {
      let root : V = @host.checked(() => resolve_ref(workspace_root, reference))
      let attempted = wrap_async(() => {
        for
          entry in entries(
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_24"), "readdir"), [
                root,
                obj([("withFileTypes", v(true))]),
              ])
            }),
          ) {
          let match_value : V = @host.checked(() => {
            call(
              make(global_value("RegExp"), [
                v("^spatial-request-([1-9][0-9]*)\\.json$"),
                v(""),
              ]),
              "exec",
              [prop(entry, "name")],
            )
          })
          if truthy(
              @host.checked(() => {
                fallback(v(!truthy(call(entry, "isFile", []))), () => {
                  v(!truthy(match_value))
                })
              }),
            ) {
            continue
          }
          let revision : V = @host.checked(() => {
            invoke(global_value("Number"), [lookup(match_value, v(1))])
          })
          if truthy(
              @host.checked(() => {
                call(global_value("Number"), "isSafeInteger", [revision])
              }),
            ) {
            @host.checked(() => {
              highest = call(global_value("Math"), "max", [highest, revision])
              highest
            })
            |> ignore
          }
        }
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          if truthy(v(!same(prop(error_value, "code"), v("ENOENT")))) {
            return @host.reject(error_value)
          }
        }
      }
    }
    let revision : V = combine(highest, v(1))
    @host.checked(() => {
      recovery_integrity(
        then_value(call(global_value("Number"), "isSafeInteger", [revision]), () => {
          v(number(revision) <= 1000000.0)
        }),
        v("next operator identity exceeds the supported range"),
      )
    })
    |> ignore
    return obj([
      ("revision", revision),
      ("request_id", v("spatial-request-" + string(revision))),
      ("idempotency_key", v("spatial-operation-" + string(revision))),
    ])
  })
}

///|
fn recover_attempt(workspace_root : V, entry : V, arg_2 : V) -> V {
  promise(() => {
    let allow_no_op : V = default_value(arg_2, () => v(true))
    @host.checked(() => {
      recovery_integrity(
        then_value(call(entry, "isDirectory", []), () => {
          call(
            make(global_value("RegExp"), [
              v("^attempt-[a-zA-Z0-9][a-zA-Z0-9._:-]{0,127}$"),
              v(""),
            ]),
            "test",
            [prop(entry, "name")],
          )
        }),
        v("adapter attempt directory is malformed"),
      )
    })
    |> ignore
    let attempt_id : V = prop(entry, "name")
    let attempt_root_ref : V = v(
      ".moonsuite/products/moonmold/adapter-attempts/" + string(attempt_id),
    )
    let attempt_root : V = @host.checked(() => {
      resolve_ref(workspace_root, attempt_root_ref)
    })
    let attempt : V = wait(() => {
      read_json_if_present(
        call(prop(prop(api_bindings, "dependency_26"), "default"), "join", [
          attempt_root,
          v("attempt.json"),
        ]),
      )
    })
    @host.checked(() => {
      recovery_integrity(
        then_value(
          then_value(
            then_value(
              then_value(
                then_value(attempt, () => {
                  v(
                    same(
                      prop(attempt, "contract_id"),
                      v("moonmold.adapter-attempt.v1"),
                    ),
                  )
                }),
                () => v(same(prop(attempt, "adapter_id"), k_adapter_id.val)),
              ),
              () => v(same(prop(attempt, "attempt_id"), attempt_id)),
            ),
            () => {
              v(same(v(type_name(prop(attempt, "updated_at"))), v("string")))
            },
          ),
          () => {
            call(global_value("Number"), "isFinite", [
              call(global_value("Date"), "parse", [prop(attempt, "updated_at")]),
            ])
          },
        ),
        v("adapter attempt metadata is invalid for " + string(attempt_id)),
      )
    })
    |> ignore
    if truthy(v(!same(prop(attempt, "status"), v("succeeded")))) {
      return absent
    }
    let expected : V = obj([
      ("request_ref", v(string(attempt_root_ref) + "/request.json")),
      ("input_ref", v(string(attempt_root_ref) + "/input.json")),
      ("receipt_ref", v(string(attempt_root_ref) + "/operation-receipt.json")),
      ("result_ref", v(string(attempt_root_ref) + "/adapter-result.json")),
    ])
    @host.checked(() => {
      recovery_integrity(
        then_value(
          then_value(
            then_value(
              v(
                same(
                  prop(attempt, "request_ref"),
                  prop(expected, "request_ref"),
                ),
              ),
              () => {
                v(same(prop(attempt, "input_ref"), prop(expected, "input_ref")))
              },
            ),
            () => {
              v(
                same(
                  prop(attempt, "receipt_ref"),
                  prop(expected, "receipt_ref"),
                ),
              )
            },
          ),
          () => {
            v(same(prop(attempt, "result_ref"), prop(expected, "result_ref")))
          },
        ),
        v("adapter attempt references are invalid for " + string(attempt_id)),
      )
    })
    |> ignore
    let flow_ref : V = v(
      ".moonsuite/products/moonmold/operator-requests/" +
      string(attempt_id) +
      ".json",
    )
    let group_19239 : V = wait(() => {
      call(global_value("Promise"), "all", [
        sequence([
          read_json_if_present(resolve_ref(workspace_root, flow_ref)),
          read_json_if_present(
            call(prop(prop(api_bindings, "dependency_26"), "default"), "join", [
              attempt_root,
              v("input.json"),
            ]),
          ),
          read_json_if_present(
            call(prop(prop(api_bindings, "dependency_26"), "default"), "join", [
              attempt_root,
              v("adapter-result.json"),
            ]),
          ),
          read_json_if_present(
            call(prop(prop(api_bindings, "dependency_26"), "default"), "join", [
              attempt_root,
              v("operation-receipt.json"),
            ]),
          ),
        ]),
      ])
    })
    let flow : V = opt(group_19239, "0")
    let spatial : V = opt(group_19239, "1")
    let result_value : V = opt(group_19239, "2")
    let receipt : V = opt(group_19239, "3")
    @host.checked(() => {
      recovery_integrity(
        then_value(
          then_value(
            then_value(
              then_value(flow, () => {
                v(same(prop(flow, "attempt_id"), attempt_id))
              }),
              () => {
                v(same(prop(flow, "request_id"), prop(attempt, "request_id")))
              },
            ),
            () => {
              v(
                same(
                  prop(flow, "idempotency_key"),
                  prop(attempt, "idempotency_key"),
                ),
              )
            },
          ),
          () => v(same(prop(flow, "operation"), prop(attempt, "operation_id"))),
        ),
        v("MoonFlow request binding is invalid for " + string(attempt_id)),
      )
    })
    |> ignore
    @host.checked(() => semantic_envelope(workspace_root, spatial)) |> ignore
    let operator_input_ref : V = v(
      ".moonsuite/products/moonmold/operator-inputs/" +
      string(safe_identity(prop(spatial, "request_id"), v("request_id"))) +
      ".json",
    )
    @host.checked(() => {
      recovery_integrity(
        then_value(
          then_value(
            call(global_value("Array"), "isArray", [
              prop(flow, "input_artifacts"),
            ]),
            () => v(same(prop(prop(flow, "input_artifacts"), "length"), v(1))),
          ),
          () => {
            v(
              same(
                lookup(prop(flow, "input_artifacts"), v(0)),
                operator_input_ref,
              ),
            )
          },
        ),
        v("MoonFlow input reference is invalid for " + string(attempt_id)),
      )
    })
    |> ignore
    let operator_input_bytes : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_24"), "readFile"), [
        resolve_ref(workspace_root, operator_input_ref),
      ])
    })
    let operator_input : V = @host.checked(() => {
      call(global_value("JSON"), "parse", [
        call(operator_input_bytes, "toString", [v("utf8")]),
      ])
    })
    @host.checked(() => semantic_envelope(workspace_root, operator_input))
    |> ignore
    @host.checked(() => {
      recovery_integrity(
        then_value(
          v(
            same(
              invoke(
                prop(prop(api_bindings, "dependency_46"), "canonicalJson"),
                [operator_input],
              ),
              invoke(
                prop(prop(api_bindings, "dependency_46"), "canonicalJson"),
                [spatial],
              ),
            ),
          ),
          () => {
            v(
              same(
                prop(flow, "input_digest"),
                input_artifact_set_digest(
                  sequence([
                    sequence([operator_input_ref, operator_input_bytes]),
                  ]),
                ),
              ),
            )
          },
        ),
        v("MoonFlow input digest is invalid for " + string(attempt_id)),
      )
    })
    |> ignore
    let validates_input : V = v(
      same(prop(flow, "operation"), v("spatial.operation.validate")),
    )
    @host.checked(() => {
      recovery_integrity(
        fallback(validates_input, () => {
          v(same(prop(flow, "operation"), v("spatial.operation.execute")))
        }),
        v("MoonFlow operation is invalid for " + string(attempt_id)),
      )
    })
    |> ignore
    let receipt_subject_digest : V = @host.checked(() => {
      if truthy(validates_input) {
        v(
          "sha256:" +
          string(
            call(
              call(
                invoke(
                  prop(prop(api_bindings, "dependency_21"), "createHash"),
                  [v("sha256")],
                ),
                "update",
                [operator_input_bytes],
              ),
              "digest",
              [v("hex")],
            ),
          ),
        )
      } else {
        prop(spatial, "expected_parent_digest")
      }
    })
    let no_op : V = then_value(v(!truthy(validates_input)), () => {
      v(same(opt(receipt, "outcome"), v("idempotent-no-op")))
    })
    if truthy(no_op) {
      @host.checked(() => {
        recovery_integrity(
          allow_no_op,
          v(
            "replay origin is not an applied operation for " +
            string(attempt_id),
          ),
        )
      })
      |> ignore
      let journal : V = wait(() => {
        read_json_if_present(
          resolve_ref(
            workspace_root,
            v(".moonsuite/products/moonmold/runtime/semantic-journal.json"),
          ),
        )
      })
      @host.checked(() => {
        recovery_integrity(
          call(global_value("Array"), "isArray", [journal]),
          v("replay needs its retained semantic journal"),
        )
      })
      |> ignore
      let index : V = @host.checked(() => {
        call(journal, "findIndex", [
          v(fn(item : V) -> V {
            return v(
              same(opt(prop(item, "flow_request"), "attempt_id"), attempt_id),
            )
          }),
        ])
      })
      let origin : V = @host.checked(() => {
        call(
          call(journal, "slice", [
            v(0),
            call(global_value("Math"), "max", [v(0), index]),
          ]),
          "find",
          [
            v(fn(item : V) -> V {
              return v(
                same(
                  opt(prop(item, "spatial_request"), "idempotency_key"),
                  prop(spatial, "idempotency_key"),
                ),
              )
            }),
          ],
        )
      })
      @host.checked(() => {
        recovery_integrity(
          then_value(origin, () => {
            v(
              same(
                invoke(
                  prop(prop(api_bindings, "dependency_46"), "canonicalJson"),
                  [prop(prop(origin, "spatial_request"), "operation")],
                ),
                invoke(
                  prop(prop(api_bindings, "dependency_46"), "canonicalJson"),
                  [prop(spatial, "operation")],
                ),
              ),
            )
          }),
          v(
            "replay operation has no matching applied origin for " +
            string(attempt_id),
          ),
        )
      })
      |> ignore
      @host.checked(() => {
        safe_identity(
          prop(prop(origin, "flow_request"), "attempt_id"),
          v("attempt_id"),
        )
      })
      |> ignore
      let origin_info : V = wait(() => {
        invoke(prop(prop(api_bindings, "dependency_24"), "stat"), [
          resolve_ref(
            workspace_root,
            v(
              ".moonsuite/products/moonmold/adapter-attempts/" +
              string(prop(prop(origin, "flow_request"), "attempt_id")),
            ),
          ),
        ])
      })
      let original : V = wait(() => {
        recover_attempt(
          workspace_root,
          obj([
            ("name", prop(prop(origin, "flow_request"), "attempt_id")),
            (
              "isDirectory",
              v(fn() -> V { return call(origin_info, "isDirectory", []) }),
            ),
          ]),
          v(false),
        )
      })
      @host.checked(() => {
        recovery_integrity(
          then_value(
            then_value(
              then_value(
                then_value(
                  then_value(original, () => {
                    v(
                      same(
                        prop(prop(prop(original, "run"), "receipt"), "outcome"),
                        v("applied"),
                      ),
                    )
                  }),
                  () => {
                    v(
                      same(
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_46"),
                            "canonicalJson",
                          ),
                          [prop(prop(original, "run"), "request")],
                        ),
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_46"),
                            "canonicalJson",
                          ),
                          [prop(origin, "spatial_request")],
                        ),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    same(
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_46"),
                          "canonicalJson",
                        ),
                        [prop(prop(original, "run"), "flow_request")],
                      ),
                      invoke(
                        prop(
                          prop(api_bindings, "dependency_46"),
                          "canonicalJson",
                        ),
                        [prop(origin, "flow_request")],
                      ),
                    ),
                  )
                },
              ),
              () => {
                v(
                  same(
                    prop(prop(prop(original, "run"), "receipt"), "after_digest"),
                    prop(receipt, "before_digest"),
                  ),
                )
              },
            ),
            () => {
              v(
                same(
                  prop(receipt, "before_digest"),
                  prop(receipt, "after_digest"),
                ),
              )
            },
          ),
          v(
            "replay digest is not bound to its verified applied origin for " +
            string(attempt_id),
          ),
        )
      })
      |> ignore
    }
    @host.checked(() => {
      recovery_integrity(
        then_value(
          then_value(
            then_value(
              then_value(
                then_value(
                  then_value(
                    then_value(
                      then_value(
                        then_value(receipt, () => {
                          v(
                            same(
                              prop(receipt, "contract_id"),
                              v("moonmold.spatial-operation-receipt.v1"),
                            ),
                          )
                        }),
                        () => {
                          v(
                            same(
                              prop(receipt, "operation_ref"),
                              v(
                                "moonmold/" +
                                string(prop(flow, "operation")) +
                                "@0.2.0",
                              ),
                            ),
                          )
                        },
                      ),
                      () => v(same(prop(receipt, "attempt_id"), attempt_id)),
                    ),
                    () => {
                      v(
                        same(
                          prop(receipt, "request_id"),
                          prop(flow, "request_id"),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      same(
                        prop(receipt, "source_request_id"),
                        prop(spatial, "request_id"),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    same(
                      prop(receipt, "idempotency_key"),
                      prop(flow, "idempotency_key"),
                    ),
                  )
                },
              ),
              () => {
                fallback(no_op, () => {
                  v(
                    same(prop(receipt, "before_digest"), receipt_subject_digest),
                  )
                })
              },
            ),
            () => {
              fallback(v(!truthy(validates_input)), () => {
                then_value(
                  v(same(prop(receipt, "after_digest"), receipt_subject_digest)),
                  () => {
                    v(
                      same(
                        opt(
                          prop(receipt, "validation_evidence"),
                          "subject_digest",
                        ),
                        receipt_subject_digest,
                      ),
                    )
                  },
                )
              })
            },
          ),
          () => v(same(prop(receipt, "physical_authority"), v(false))),
        ),
        v("operation receipt binding is invalid for " + string(attempt_id)),
      )
    })
    |> ignore
    let receipt_bytes : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_24"), "readFile"), [
        call(prop(prop(api_bindings, "dependency_26"), "default"), "join", [
          attempt_root,
          v("operation-receipt.json"),
        ]),
      ])
    })
    let receipt_digest : V = @host.checked(() => {
      v(
        "sha256:" +
        string(
          call(
            call(
              invoke(prop(prop(api_bindings, "dependency_21"), "createHash"), [
                v("sha256"),
              ]),
              "update",
              [receipt_bytes],
            ),
            "digest",
            [v("hex")],
          ),
        ),
      )
    })
    @host.checked(() => {
      recovery_integrity(
        then_value(
          then_value(
            then_value(
              then_value(
                then_value(
                  then_value(
                    then_value(
                      then_value(result_value, () => {
                        v(same(prop(result_value, "status"), v("succeeded")))
                      }),
                      () => {
                        v(same(prop(result_value, "attempt_id"), attempt_id))
                      },
                    ),
                    () => {
                      v(
                        same(
                          prop(result_value, "request_id"),
                          prop(flow, "request_id"),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      same(
                        prop(result_value, "idempotency_key"),
                        prop(flow, "idempotency_key"),
                      ),
                    )
                  },
                ),
                () => v(same(prop(result_value, "product_id"), v("moonmold"))),
              ),
              () => {
                call(global_value("Array"), "isArray", [
                  prop(result_value, "output_artifacts"),
                ])
              },
            ),
            () => {
              call(prop(result_value, "output_artifacts"), "includes", [
                prop(expected, "receipt_ref"),
              ])
            },
          ),
          () => v(same(prop(result_value, "output_digest"), receipt_digest)),
        ),
        v("adapter result binding is invalid for " + string(attempt_id)),
      )
    })
    |> ignore
    let project : V = wait(() => collect_project(workspace_root, spatial, flow))
    return obj([
      ("updated_at", prop(attempt, "updated_at")),
      ("attempt_id", attempt_id),
      (
        "run",
        merge([
          obj([
            ("request", spatial),
            ("flow_request", flow),
            ("result", result_value),
          ]),
          project,
          obj([]),
        ]),
      ),
    ])
  })
}

///|
fn recover_latest(workspace_root : V) -> V {
  promise(() => {
    let identity : V = wait(() => next_operator_identity(workspace_root))
    let attempt_root : V = @host.checked(() => {
      resolve_ref(
        workspace_root,
        v(".moonsuite/products/moonmold/adapter-attempts"),
      )
    })
    let candidates : V = sequence([])
    let attempted = wrap_async(() => {
      for
        entry in entries(
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_24"), "readdir"), [
              attempt_root,
              obj([("withFileTypes", v(true))]),
            ])
          }),
        ) {
        let candidate : V = wait(() => {
          recover_attempt(workspace_root, entry, undef())
        })
        if truthy(candidate) {
          @host.checked(() => call(candidates, "push", [candidate])) |> ignore
        }
      }
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        if truthy(v(!same(prop(error_value, "code"), v("ENOENT")))) {
          return @host.reject(error_value)
        }
      }
    }
    @host.checked(() => {
      call(candidates, "sort", [
        v(fn(left : V, right : V) -> V {
          return fallback(
            call(prop(right, "updated_at"), "localeCompare", [
              prop(left, "updated_at"),
            ]),
            () => {
              call(prop(right, "attempt_id"), "localeCompare", [
                prop(left, "attempt_id"),
              ])
            },
          )
        }),
      ])
    })
    |> ignore
    let latest : V = coalesce(lookup(candidates, v(0)), () => absent)
    let delivery_id : V = if truthy(latest) {
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_45"), "latestDeliveryId"), [
          workspace_root,
          prop(prop(prop(latest, "run"), "request"), "project_id"),
          prop(prop(prop(latest, "run"), "request"), "model_id"),
        ])
      })
    } else {
      absent
    }
    return obj([
      ("contract_id", v("moonmold.operator-recovery.v1")),
      ("recovered", v(!same(latest, absent))),
      ("attempt_id", coalesce(opt(latest, "attempt_id"), () => absent)),
      ("next_revision", prop(identity, "revision")),
      ("next_request_id", prop(identity, "request_id")),
      ("next_idempotency_key", prop(identity, "idempotency_key")),
      ("run", coalesce(opt(latest, "run"), () => absent)),
      ("physical_authority", v(false)),
      (
        "delivery",
        if truthy(delivery_id) {
          wait(() => delivery_view(workspace_root, delivery_id))
        } else {
          absent
        },
      ),
    ])
  })
}

///|
fn load_verified_run(workspace_root : V, attempt_id : V) -> V {
  promise(() => {
    @host.checked(() => safe_identity(attempt_id, v("attempt_id"))) |> ignore
    let root : V = @host.checked(() => {
      resolve_ref(
        workspace_root,
        v(".moonsuite/products/moonmold/adapter-attempts/" + string(attempt_id)),
      )
    })
    let info : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_24"), "stat"), [root])
    })
    let recovered : V = wait(() => {
      recover_attempt(
        workspace_root,
        obj([
          ("name", attempt_id),
          ("isDirectory", v(fn() -> V { return call(info, "isDirectory", []) })),
        ]),
        undef(),
      )
    })
    return coalesce(opt(recovered, "run"), () => absent)
  })
}

///|
fn delivery_view(workspace_root : V, package_id : V) -> V {
  promise(() => {
    let delivery : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_45"), "verifiedDelivery"), [
        workspace_root, package_id,
      ])
    })
    let attempt_id : V = prop(prop(delivery, "manifest"), "attempt_id")
    @host.checked(() => safe_identity(attempt_id, v("attempt_id"))) |> ignore
    let receipt_ref : V = v(
      ".moonsuite/products/moonmold/adapter-attempts/" +
      string(attempt_id) +
      "/operation-receipt.json",
    )
    let receipt_bytes : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_24"), "readFile"), [
        resolve_ref(workspace_root, receipt_ref),
      ])
    })
    @host.checked(() => {
      recovery_integrity(
        v(
          same(
            prop(prop(delivery, "manifest"), "receipt_digest"),
            v(
              "sha256:" +
              string(
                call(
                  call(
                    invoke(
                      prop(prop(api_bindings, "dependency_21"), "createHash"),
                      [v("sha256")],
                    ),
                    "update",
                    [receipt_bytes],
                  ),
                  "digest",
                  [v("hex")],
                ),
              ),
            ),
          ),
        ),
        v("delivery does not match its exact adapter receipt"),
      )
    })
    |> ignore
    let reviews : V = wait(() => {
      bound_reviews(workspace_root, attempt_id, receipt_ref, receipt_bytes)
    })
    return @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_45"), "deliveryProjection"), [
        workspace_root, package_id, reviews,
      ])
    })
  })
}

///|
fn run_spatial(workspace_root : V, body : V) -> V {
  promise(() => {
    @host.checked(() => {
      exact_keys(body, sequence([v("mode"), v("request")]), v("operator run"))
    })
    |> ignore
    let spatial : V = @host.checked(() => {
      invoke(global_value("structuredClone"), [prop(body, "request")])
    })
    @host.checked(() => semantic_envelope(workspace_root, spatial)) |> ignore
    if truthy(
        then_value(v(same(prop(body, "mode"), v("execute"))), () => {
          v(!same(prop(spatial, "authority"), v("WorkspaceMutation")))
        }),
      ) {
      return @host.reject(
        make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
          v("authority-mismatch"),
          v(
            "execute requires WorkspaceMutation in the governed spatial request",
          ),
        ]),
      )
    }
    if truthy(v(same(prop(body, "mode"), v("validate")))) {

    }
    if truthy(
        v(
          same(
            prop(prop(spatial, "operation"), "method"),
            v("scene.assign-material"),
          ),
        ),
      ) {
      let scene : V = wait(() => {
        invoke(prop(prop(api_bindings, "dependency_28"), "retainedScene"), [
          workspace_root,
          prop(spatial, "project_id"),
          prop(spatial, "model_id"),
          v(fn(attempt_id : V) -> V {
            return load_verified_run(workspace_root, attempt_id)
          }),
        ])
      })
      if truthy(
          @host.checked(() => {
            fallback(v(!same(prop(scene, "status"), v("ready"))), () => {
              v(
                !truthy(
                  call(prop(scene, "objects"), "some", [
                    v(fn(object_value : V) -> V {
                      return v(
                        same(
                          prop(object_value, "object_id"),
                          prop(
                            prop(prop(spatial, "operation"), "params"),
                            "objectId",
                          ),
                        ),
                      )
                    }),
                  ]),
                ),
              )
            })
          }),
        ) {
        return @host.reject(
          make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
            v("unknown-material-object"),
            v(
              "Refresh this project/model and select an existing supported retained object before assigning a material ID",
            ),
          ]),
        )
      }
    }
    let input_ref : V = v(
      ".moonsuite/products/moonmold/operator-inputs/" +
      string(safe_identity(prop(spatial, "request_id"), v("request_id"))) +
      ".json",
    )
    let input_bytes : V = @host.checked(() => serialized_json(spatial))
    let input_digest : V = @host.checked(() => {
      input_artifact_set_digest(sequence([sequence([input_ref, input_bytes])]))
    })
    let mut flow : V = @host.checked(() => {
      generic_request(spatial, prop(body, "mode"), input_ref, input_digest)
    })
    let flow_ref : V = v(
      ".moonsuite/products/moonmold/operator-requests/" +
      string(prop(flow, "attempt_id")) +
      ".json",
    )
    let flow_path : V = @host.checked(() => {
      resolve_ref(workspace_root, flow_ref)
    })
    let existing_flow : V = wait(() => read_json_if_present(flow_path))
    if truthy(existing_flow) {
      let replay_candidate : V = merge([
        obj([]),
        flow,
        obj([("created_at", prop(existing_flow, "created_at"))]),
      ])
      if truthy(
          @host.checked(() => {
            v(
              !same(
                invoke(
                  prop(prop(api_bindings, "dependency_46"), "canonicalJson"),
                  [existing_flow],
                ),
                invoke(
                  prop(prop(api_bindings, "dependency_46"), "canonicalJson"),
                  [replay_candidate],
                ),
              ),
            )
          }),
        ) {
        return @host.reject(
          make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
            v("immutable-output-conflict"),
            v(
              "the durable MoonFlow request identity is already bound to different input",
            ),
          ]),
        )
      }
      @host.checked(() => {
        flow = existing_flow
        flow
      })
      |> ignore
    }
    wait(() => replaceable_json(resolve_ref(workspace_root, input_ref), spatial))
    |> ignore
    wait(() => immutable_json(flow_path, flow)) |> ignore
    let result_value : V = wait(() => {
      run_adapter(
        v("invoke"),
        workspace_root,
        resolve_ref(workspace_root, flow_ref),
      )
    })
    return merge([
      obj([
        ("contract_id", v("moonmold.operator-run.v1")),
        ("request", spatial),
        ("flow_request", flow),
        ("flow_request_ref", flow_ref),
        ("result", result_value),
      ]),
      wait(() => collect_project(workspace_root, spatial, flow)),
      obj([]),
    ])
  })
}

///|
fn reconcile_spatial(workspace_root : V, body : V) -> V {
  promise(() => {
    @host.checked(() => {
      exact_keys(
        body,
        sequence([v("flow_request"), v("request")]),
        v("operator reconciliation"),
      )
    })
    |> ignore
    let flow : V = prop(body, "flow_request")
    let spatial : V = prop(body, "request")
    @host.checked(() => semantic_envelope(workspace_root, spatial)) |> ignore
    let flow_ref : V = v(
      ".moonsuite/products/moonmold/operator-requests/" +
      string(safe_identity(prop(flow, "attempt_id"), v("attempt_id"))) +
      ".json",
    )
    wait(() => immutable_json(resolve_ref(workspace_root, flow_ref), flow))
    |> ignore
    let report : V = wait(() => {
      run_adapter(
        v("reconcile-report"),
        workspace_root,
        resolve_ref(workspace_root, flow_ref),
      )
    })
    return merge([
      obj([
        ("contract_id", v("moonmold.operator-reconciliation.v1")),
        ("request", spatial),
        ("flow_request", flow),
        ("reconciliation", report),
        ("result", prop(report, "result")),
      ]),
      wait(() => collect_project(workspace_root, spatial, flow)),
      obj([]),
    ])
  })
}

///|
fn save_spatial(workspace_root : V, body : V) -> V {
  promise(() => {
    @host.checked(() => {
      exact_keys(body, sequence([v("request")]), v("operator save"))
    })
    |> ignore
    let spatial : V = @host.checked(() => {
      invoke(global_value("structuredClone"), [prop(body, "request")])
    })
    @host.checked(() => semantic_envelope(workspace_root, spatial)) |> ignore
    let reference : V = v(
      ".moonsuite/products/moonmold/requests/" +
      string(safe_identity(prop(spatial, "request_id"), v("request_id"))) +
      ".json",
    )
    wait(() => replaceable_json(resolve_ref(workspace_root, reference), spatial))
    |> ignore
    return obj([
      ("contract_id", v("moonmold.operator-request-save.v1")),
      ("reference", reference),
      ("request", spatial),
    ])
  })
}

///|
fn load_spatial(workspace_root : V, body : V) -> V {
  promise(() => {
    @host.checked(() => {
      exact_keys(body, sequence([v("reference")]), v("operator load"))
    })
    |> ignore
    let reference : V = @host.checked(() => safe_ref(prop(body, "reference")))
    let request : V = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_24"), "readFile"), [
          resolve_ref(workspace_root, reference),
          v("utf8"),
        ])
      }),
    ])
    @host.checked(() => semantic_envelope(workspace_root, request)) |> ignore
    return obj([
      ("contract_id", v("moonmold.operator-request-load.v1")),
      ("reference", reference),
      ("request", request),
    ])
  })
}

///|
fn record_review(workspace_root : V, body : V) -> V {
  promise(() => {
    @host.checked(() => {
      exact_keys(
        body,
        sequence([
          v("attempt_id"),
          v("reviewer"),
          v("decision"),
          v("notes"),
          v("delivery_id"),
          v("delivery_digest"),
        ]),
        v("named review"),
      )
    })
    |> ignore
    let attempt_id : V = @host.checked(() => {
      safe_identity(prop(body, "attempt_id"), v("attempt_id"))
    })
    if truthy(
        @host.checked(() => {
          fallback(
            v(!same(v(type_name(prop(body, "reviewer"))), v("string"))),
            () => {
              v(
                scalar(call(prop(body, "reviewer"), "trim", []), "length") < 2.0,
              )
            },
          )
        }),
      ) {
      return @host.reject(
        make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
          v("named-review-required"),
          v("a named human reviewer is required"),
        ]),
      )
    }
    if truthy(
        @host.checked(() => {
          call(
            call(call(prop(body, "reviewer"), "trim", []), "toLowerCase", []),
            "includes",
            [v("moonmold")],
          )
        }),
      ) {
      return @host.reject(
        make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
          v("self-review-forbidden"),
          v("MoonMold cannot name itself as reviewer"),
        ]),
      )
    }
    if truthy(
        @host.checked(() => {
          v(
            !truthy(
              call(
                sequence([v("approve"), v("request-changes"), v("reject")]),
                "includes",
                [prop(body, "decision")],
              ),
            ),
          )
        }),
      ) {
      return @host.reject(
        make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
          v("invalid-review-decision"),
          v("review decision is unsupported"),
        ]),
      )
    }
    let receipt_ref : V = v(
      ".moonsuite/products/moonmold/adapter-attempts/" +
      string(attempt_id) +
      "/operation-receipt.json",
    )
    let receipt_path : V = @host.checked(() => {
      resolve_ref(workspace_root, receipt_ref)
    })
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_24"), "access"), [receipt_path])
    })
    |> ignore
    let review : V = obj([
      ("contract_id", v("moonmold.named-review.v1")),
      ("attempt_id", attempt_id),
      (
        "reviewer",
        @host.checked(() => call(prop(body, "reviewer"), "trim", [])),
      ),
      ("decision", prop(body, "decision")),
      (
        "notes",
        if truthy(v(same(v(type_name(prop(body, "notes"))), v("string")))) {
          prop(body, "notes")
        } else {
          v("")
        },
      ),
      ("receipt_ref", receipt_ref),
      (
        "receipt_digest",
        v(
          "sha256:" +
          string(
            call(
              call(
                invoke(
                  prop(prop(api_bindings, "dependency_21"), "createHash"),
                  [v("sha256")],
                ),
                "update",
                [
                  wait(() => {
                    invoke(
                      prop(prop(api_bindings, "dependency_24"), "readFile"),
                      [receipt_path],
                    )
                  }),
                ],
              ),
              "digest",
              [v("hex")],
            ),
          ),
        ),
      ),
      (
        "reviewed_at",
        @host.checked(() => {
          call(make(global_value("Date"), []), "toISOString", [])
        }),
      ),
      ("self_approved", v(false)),
      ("physical_authority", v(false)),
    ])
    if truthy(
        fallback(v(!same(prop(body, "delivery_id"), undef())), () => {
          v(!same(prop(body, "delivery_digest"), undef()))
        }),
      ) {
      let delivery : V = wait(() => {
        invoke(prop(prop(api_bindings, "dependency_45"), "verifiedDelivery"), [
          workspace_root,
          prop(body, "delivery_id"),
        ])
      })
      if truthy(
          fallback(
            fallback(
              v(
                !same(
                  prop(prop(delivery, "manifest"), "attempt_id"),
                  attempt_id,
                ),
              ),
              () => {
                v(
                  !same(
                    prop(prop(delivery, "manifest"), "receipt_digest"),
                    prop(review, "receipt_digest"),
                  ),
                )
              },
            ),
            () => {
              v(
                !same(
                  prop(delivery, "manifest_digest"),
                  prop(body, "delivery_digest"),
                ),
              )
            },
          ),
        ) {
        return @host.reject(
          make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
            v("stale-delivery-review"),
            v(
              "Refresh the selected package before reviewing its exact manifest and receipt",
            ),
          ]),
        )
      }
      @host.checked(() => put(review, "delivery_id", prop(body, "delivery_id")))
      |> ignore
      @host.checked(() => {
        put(review, "delivery_digest", prop(body, "delivery_digest"))
      })
      |> ignore
    }
    let identity : V = @host.checked(() => {
      call(
        call(
          call(
            invoke(prop(prop(api_bindings, "dependency_21"), "createHash"), [
              v("sha256"),
            ]),
            "update",
            [
              invoke(
                prop(prop(api_bindings, "dependency_46"), "canonicalJson"),
                [review],
              ),
            ],
          ),
          "digest",
          [v("hex")],
        ),
        "slice",
        [v(0), v(16)],
      )
    })
    let reference : V = v(
      ".moonsuite/products/moonmold/reviews/" +
      string(attempt_id) +
      "-" +
      string(identity) +
      ".json",
    )
    wait(() => immutable_json(resolve_ref(workspace_root, reference), review))
    |> ignore
    return obj([("reference", reference), ("review", review)])
  })
}

///|
fn body_json(request : V, arg_1 : V) -> V {
  promise(() => {
    let limit : V = default_value(arg_1, () => k_max_body.val)
    let chunks : V = sequence([])
    let mut size : V = v(0)
    let stream = @host.async_iterator(request)
    while true {
      let next_entry = wait(() => call(stream, "next", []))
      if truthy(prop(next_entry, "done")) {
        break
      }
      let chunk = prop(next_entry, "value")
      @host.checked(() => {
        size = combine(size, prop(chunk, "length"))
        size
      })
      |> ignore
      if truthy(v(number(size) > number(limit))) {
        return @host.reject(
          make(prop(prop(api_bindings, "dependency_46"), "AdapterRejection"), [
            v("request-too-large"),
            v("request body is too large"),
          ]),
        )
      }
      @host.checked(() => call(chunks, "push", [chunk])) |> ignore
    }
    return @host.checked(() => {
      call(global_value("JSON"), "parse", [
        fallback(
          call(call(global_value("Buffer"), "concat", [chunks]), "toString", [
            v("utf8"),
          ]),
          () => v("{}"),
        ),
      ])
    })
  })
}

///|
fn send_json(response : V, status : V, value : V) -> V {
  let bytes : V = v(
    string(call(global_value("JSON"), "stringify", [value, absent, v(2)])) +
    "\n",
  )
  call(response, "writeHead", [
    status,
    obj([
      ("Content-Type", v("application/json; charset=utf-8")),
      ("Content-Length", call(global_value("Buffer"), "byteLength", [bytes])),
      ("Cache-Control", v("no-store")),
    ]),
  ])
  |> ignore
  call(response, "end", [bytes]) |> ignore
  undef()
}

///|
fn content_type(target : V) -> V {
  if truthy(call(target, "endsWith", [v(".html")])) {
    return v("text/html; charset=utf-8")
  }
  if truthy(
      fallback(call(target, "endsWith", [v(".js")]), () => {
        call(target, "endsWith", [v(".mjs")])
      }),
    ) {
    return v("text/javascript; charset=utf-8")
  }
  if truthy(call(target, "endsWith", [v(".svg")])) {
    return v("image/svg+xml")
  }
  if truthy(call(target, "endsWith", [v(".css")])) {
    return v("text/css; charset=utf-8")
  }
  return v("application/octet-stream")
}

///|
fn serve_static(response : V, ui_root : V, pathname : V) -> V {
  promise(() => {
    let relative : V = @host.checked(() => {
      if truthy(v(same(pathname, v("/")))) {
        v("index.html")
      } else {
        call(pathname, "slice", [v(1)])
      }
    })
    @host.checked(() => safe_ref(relative)) |> ignore
    let mut target : V = @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_26"), "default"), "resolve", [
        ui_root, relative,
      ])
    })
    if truthy(
        @host.checked(() => {
          v(
            !truthy(
              call(target, "startsWith", [
                v(
                  string(ui_root) +
                  string(
                    prop(
                      prop(prop(api_bindings, "dependency_26"), "default"),
                      "sep",
                    ),
                  ),
                ),
              ]),
            ),
          )
        }),
      ) {
      return v(false)
    }
    let attempted = wrap_async(() => {
      if truthy(
          v(
            !truthy(
              call(
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_24"), "stat"), [
                    target,
                  ])
                }),
                "isFile",
                [],
              ),
            ),
          ),
        ) {
        return v(false)
      }
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        ignore(thrown)
        @host.checked(() => {
          target = call(
            prop(prop(api_bindings, "dependency_26"), "default"),
            "join",
            [ui_root, v("index.html")],
          )
          target
        })
        |> ignore
      }
    }
    let info : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_24"), "stat"), [target])
    })
    @host.checked(() => {
      call(response, "writeHead", [
        v(200),
        obj([
          ("Content-Type", content_type(target)),
          ("Content-Length", prop(info, "size")),
        ]),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(
        invoke(prop(prop(api_bindings, "dependency_23"), "createReadStream"), [
          target,
        ]),
        "pipe",
        [response],
      )
    })
    |> ignore
    return v(true)
  })
}

///|
fn create_operator_server(arg_0 : V) -> V {
  let group_35472 : V = default_value(arg_0, () => obj([]))
  let workspace_root : V = prop(group_35472, "workspaceRoot")
  let ui_root : V = default_value(prop(group_35472, "uiRoot"), () => {
    call(prop(prop(api_bindings, "dependency_26"), "default"), "join", [
      k_repo.val,
      v("ui/rabbita-moonmold/dist"),
    ])
  })
  let workspace : V = invoke(
    prop(prop(api_bindings, "dependency_46"), "assertWorkspaceRoot"),
    [
      call(prop(prop(api_bindings, "dependency_26"), "default"), "resolve", [
        workspace_root,
      ]),
    ],
  )
  let built_ui : V = call(
    prop(prop(api_bindings, "dependency_26"), "default"),
    "resolve",
    [ui_root],
  )
  return call(
    prop(prop(api_bindings, "dependency_25"), "default"),
    "createServer",
    [
      v(fn(request : V, response : V) -> V {
        promise(() => {
          let attempted = wrap_async(() => {
            let url : V = @host.checked(() => {
              make(global_value("URL"), [
                prop(request, "url"),
                v("http://127.0.0.1"),
              ])
            })
            if truthy(
                then_value(v(same(prop(request, "method"), v("GET"))), () => {
                  v(same(prop(url, "pathname"), v("/api/status")))
                }),
              ) {
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  obj([
                    ("contract_id", v("moonmold.operator-status.v1")),
                    ("workspace_root", workspace),
                    ("adapter_id", k_adapter_id.val),
                    ("protocol", v("moonflow.adapter.v2")),
                    (
                      "mock_reference",
                      obj([
                        ("available", v(true)),
                        ("evidence_class", v("fixture-reference-only")),
                        ("production_qualified", v(false)),
                      ]),
                    ),
                    (
                      "native_cad",
                      obj([
                        ("operation", v("native-building")),
                        ("editable_format", v("model.scene.json")),
                      ]),
                    ),
                    ("physical_authority", v(false)),
                  ]),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("GET"))), () => {
                  v(same(prop(url, "pathname"), v("/api/recovery/latest")))
                }),
              ) {
              send_json(response, v(200), wait(() => recover_latest(workspace)))
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("GET"))), () => {
                  v(same(prop(url, "pathname"), v("/api/scene/retained")))
                }),
              ) {
              let project : V = @host.checked(() => {
                safe_identity(
                  call(prop(url, "searchParams"), "get", [v("project_id")]),
                  v("project_id"),
                )
              })
              let model : V = @host.checked(() => {
                safe_identity(
                  call(prop(url, "searchParams"), "get", [v("model_id")]),
                  v("model_id"),
                )
              })
              send_json(
                response,
                v(200),
                wait(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_28"), "retainedScene"),
                    [
                      workspace,
                      project,
                      model,
                      v(fn(id : V) -> V {
                        return load_verified_run(workspace, id)
                      }),
                    ],
                  )
                }),
              )
              |> ignore
            } else if same(prop(request, "method"), v("POST")) &&
              (
                same(prop(url, "pathname"), v("/api/design/orchestrate")) ||
                same(prop(url, "pathname"), v("/api/design/face")) ||
                same(prop(url, "pathname"), v("/api/design/freeform")) ||
                same(prop(url, "pathname"), v("/api/design/intent")) ||
                same(prop(url, "pathname"), v("/api/design/assembly"))
              ) {
              let input = wait(() => body_json(request, v(32000)))
              let controller = make(global_value("AbortController"), [])
              call(response, "once", [
                v("close"),
                v(fn() -> V { call(controller, "abort", []) }),
              ])
              |> ignore
              let result = if same(
                  prop(url, "pathname"),
                  v("/api/design/orchestrate"),
                ) {
                orchestrate(workspace, input, prop(controller, "signal"))
              } else if same(prop(url, "pathname"), v("/api/design/freeform")) {
                plan_freeform(input, prop(controller, "signal"))
              } else if same(prop(url, "pathname"), v("/api/design/face")) {
                plan_face(input, prop(controller, "signal"))
              } else if same(prop(url, "pathname"), v("/api/design/assembly")) {
                plan_assembly(input, prop(controller, "signal"))
              } else {
                plan_intent(input, prop(controller, "signal"))
              }
              send_json(response, v(200), result) |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(same(prop(url, "pathname"), v("/api/design/native")))
                }),
              ) {
              // Match the preview envelope. The native reader accounts
              // for imported faces separately from the scene itself.
              let input : V = wait(() => body_json(request, v(20100000)))
              @host.checked(() => {
                exact_keys(input, sequence([v("source")]), v("native design"))
              })
              |> ignore
              let controller : V = @host.checked(() => {
                make(global_value("AbortController"), [])
              })
              @host.checked(() => {
                call(response, "once", [
                  v("close"),
                  v(fn() -> V { return call(controller, "abort", []) }),
                ])
              })
              |> ignore
              send_json(
                response,
                v(200),
                wait(() => {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_1"),
                      "nativeDesignReview",
                    ),
                    [
                      workspace,
                      prop(input, "source"),
                      prop(controller, "signal"),
                    ],
                  )
                }),
              )
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(same(prop(url, "pathname"), v("/api/design/preview")))
                }),
              ) {
              let input : V = wait(() => body_json(request, v(20100000)))
              @host.checked(() => {
                exact_keys(
                  input,
                  sequence([v("request"), v("names")]),
                  v("preview"),
                )
              })
              |> ignore
              let data : V = wait(() => {
                invoke(
                  prop(prop(api_bindings, "dependency_0"), "nativePreview"),
                  [workspace, input],
                )
              })
              @host.checked(() => {
                call(response, "writeHead", [
                  v(200),
                  obj([
                    ("Content-Type", v("application/json")),
                    ("Cache-Control", v("no-store")),
                    ("Content-Length", prop(data, "length")),
                  ]),
                ])
              })
              |> ignore
              @host.checked(() => call(response, "end", [data])) |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("GET"))), () => {
                  v(same(prop(url, "pathname"), v("/reference-revolution")))
                }),
              ) {
              wait(() => {
                serve_static(
                  response,
                  call(
                    prop(prop(api_bindings, "dependency_26"), "default"),
                    "join",
                    [k_repo.val, v("ui/reference-revolution")],
                  ),
                  v("/"),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-profile/revolve"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_6"),
                    "REVOLUTION_MAX_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_6"),
                      "revolveReferenceProfile",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-profile/extrude"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_5"),
                    "EXTRUSION_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_5"),
                      "extrudeReferenceProfile",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-profile/transform"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_7"),
                    "PROFILE_TRANSFORM_MAX_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_7"),
                      "transformReferenceProfile",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-profile/dxf-inspect"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => body_json(request, v(850000)))
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "inspectReferenceDxf",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-profile/dxf-import"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => body_json(request, v(850000)))
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_8"),
                      "importReferenceDxfProfile",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-profile/svg-inspect"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => body_json(request, v(850000)))
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "inspectReferenceSvg",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-profile/svg-import"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => body_json(request, v(850000)))
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_9"),
                      "importReferenceSvgProfile",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("GET"))), () => {
                  v(same(prop(url, "pathname"), v("/reference-profile")))
                }),
              ) {
              wait(() => {
                serve_static(
                  response,
                  call(
                    prop(prop(api_bindings, "dependency_26"), "default"),
                    "join",
                    [k_repo.val, v("ui/reference-profile")],
                  ),
                  v("/"),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(prop(url, "pathname"), v("/api/reference-mesh/import")),
                  )
                }),
              ) {
              let request_body = wait(() => body_json(request, v(600000)))
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_29"),
                      "importReferenceMesh",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-mesh/transform"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => body_json(request, v(600000)))
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_30"),
                      "transformReferenceMesh",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-mesh/section"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => body_json(request, v(600000)))
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_31"),
                      "sectionReferenceMesh",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/import-glb"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => body_json(request, v(600000)))
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_32"),
                      "importReferenceGlbLayout",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(same(prop(url, "pathname"), v("/api/reference-layout/glb")))
                }),
              ) {
              let bytes : V = {
                let arguments : FixedArray[V] = [
                  wait(() => {
                    body_json(
                      request,
                      prop(
                        prop(api_bindings, "dependency_33"),
                        "LAYOUT_MAX_FILE_BYTES",
                      ),
                    )
                  }),
                ]
                @host.checked(() => {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_36"),
                      "exportReferenceLayoutGlb",
                    ),
                    arguments,
                  )
                })
              }
              @host.checked(() => {
                call(response, "writeHead", [
                  v(200),
                  obj([
                    ("Content-Type", v("model/gltf-binary")),
                    ("Content-Length", prop(bytes, "length")),
                    (
                      "Content-Disposition",
                      v("attachment; filename=\"reference-layout.glb\""),
                    ),
                    ("Cache-Control", v("no-store")),
                  ]),
                ])
              })
              |> ignore
              @host.checked(() => call(response, "end", [bytes])) |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/section"),
                    ),
                  )
                }),
              ) {
              let input : V = wait(() => body_json(request, v(3100000)))
              if truthy(
                  @host.checked(() => {
                    fallback(
                      fallback(
                        fallback(v(!truthy(input)), () => {
                          v(!same(v(type_name(input)), v("object")))
                        }),
                        () => call(global_value("Array"), "isArray", [input]),
                      ),
                      () => {
                        call(
                          call(global_value("Object"), "keys", [input]),
                          "some",
                          [
                            v(fn(key : V) -> V {
                              return v(
                                !truthy(
                                  call(
                                    sequence([v("layout"), v("plane")]),
                                    "includes",
                                    [key],
                                  ),
                                ),
                              )
                            }),
                          ],
                        )
                      },
                    )
                  }),
                ) {
                return @host.reject(
                  make(
                    prop(
                      prop(api_bindings, "dependency_46"),
                      "AdapterRejection",
                    ),
                    [
                      v("invalid-reference-section"),
                      v("Expected layout and plane only"),
                    ],
                  ),
                )
              }
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_20"),
                      "sectionReferenceLayout",
                    ),
                    [prop(input, "layout"), prop(input, "plane")],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/dimension-drawing"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_18"),
                    "DIMENSIONS_MAX_REQUEST_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_18"),
                      "drawReferenceDimensions",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/compare-revisions"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_16"),
                    "REVISION_MAX_REQUEST_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_16"),
                      "compareReferenceRevisions",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/drawing"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_33"),
                    "LAYOUT_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_41"),
                      "drawReferenceLayout",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/register-vertices"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_33"),
                    "LAYOUT_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_4"),
                      "registerReferenceVertices",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/place-face"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_33"),
                    "LAYOUT_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_10"),
                      "placeReferenceFace",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/fit-envelope"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_33"),
                    "LAYOUT_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_11"),
                      "fitReferenceEnvelope",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/calibrate"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_33"),
                    "LAYOUT_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_19"),
                      "calibrateReferenceLayout",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/separation"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_33"),
                    "LAYOUT_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_15"),
                      "measureReferenceSeparation",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/defects"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_3"),
                    "DEFECT_MAX_REQUEST_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_3"),
                      "locateReferenceDefects",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/volume"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_14"),
                    "VOLUME_MAX_REQUEST_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_14"),
                      "measureReferenceVolume",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/surface-area"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_13"),
                    "SURFACE_AREA_MAX_REQUEST_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_13"),
                      "measureReferenceSurfaceArea",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(prop(url, "pathname"), v("/api/reference-layout/path")),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_33"),
                    "LAYOUT_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_42"),
                      "measureReferencePath",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/angle"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_33"),
                    "LAYOUT_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_43"),
                      "measureReferenceAngle",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/measure"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_33"),
                    "LAYOUT_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_44"),
                      "measureReferenceLayout",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/align"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_33"),
                    "LAYOUT_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_35"),
                      "alignReferenceLayout",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/path-array"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_33"),
                    "LAYOUT_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_2"),
                      "arrayReferencePath",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/array"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_33"),
                    "LAYOUT_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_34"),
                      "arrayReferenceLayout",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/islands"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_12"),
                    "ISLAND_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_12"),
                      "inspectReferenceIslands",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/split-islands"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_12"),
                    "ISLAND_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_12"),
                      "splitReferenceIslands",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(same(prop(url, "pathname"), v("/api/reference-layout/cut")))
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_38"),
                    "CUT_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_38"),
                      "cutReferenceLayout",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/arrange"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_33"),
                    "LAYOUT_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_39"),
                      "moveReferenceArrangement",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/merge"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_33"),
                    "LAYOUT_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_37"),
                      "mergeReferenceLayouts",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/replace-source"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_33"),
                    "LAYOUT_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_40"),
                      "replaceReferenceSources",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/placements/export"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_33"),
                    "LAYOUT_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_17"),
                      "exportReferencePlacements",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/placements/apply"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  combine(
                    prop(
                      prop(api_bindings, "dependency_33"),
                      "LAYOUT_MAX_FILE_BYTES",
                    ),
                    v(32000),
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_17"),
                      "applyReferencePlacements",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/api/reference-layout/compose"),
                    ),
                  )
                }),
              ) {
              let request_body = wait(() => {
                body_json(
                  request,
                  prop(
                    prop(api_bindings, "dependency_33"),
                    "LAYOUT_MAX_FILE_BYTES",
                  ),
                )
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(200),
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_33"),
                      "composeReferenceLayout",
                    ),
                    [request_body],
                  ),
                )
              })
              |> ignore
            } else if truthy(
                @host.checked(() => {
                  then_value(v(same(prop(request, "method"), v("GET"))), () => {
                    call(
                      sequence([v("/"), v("/reference-layout")]),
                      "includes",
                      [prop(url, "pathname")],
                    )
                  })
                }),
              ) {
              wait(() => {
                serve_static(
                  response,
                  call(
                    prop(prop(api_bindings, "dependency_26"), "default"),
                    "join",
                    [k_repo.val, v("ui/reference-layout")],
                  ),
                  v("/"),
                )
              })
              |> ignore
            } else if truthy(
                @host.checked(() => {
                  then_value(v(same(prop(request, "method"), v("GET"))), () => {
                    call(
                      sequence([
                        v("/geometry/criteria.mjs"),
                        v("/geometry/inspect.mjs"),
                        v("/geometry/triangles.mjs"),
                        v("/geometry/proximity.mjs"),
                      ]),
                      "includes",
                      [prop(url, "pathname")],
                    )
                  })
                }),
              ) {
              wait(() => {
                serve_static(response, k_repo.val, prop(url, "pathname"))
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("GET"))), () => {
                  v(
                    same(
                      prop(url, "pathname"),
                      v("/workbench/design/habitat-a.json"),
                    ),
                  )
                }),
              ) {
              wait(() => {
                serve_static(
                  response,
                  call(
                    prop(prop(api_bindings, "dependency_26"), "default"),
                    "join",
                    [k_repo.val, v("fixtures")],
                  ),
                  v("/habitat-a.json"),
                )
              })
              |> ignore
            } else if truthy(
                @host.checked(() => {
                  then_value(v(same(prop(request, "method"), v("GET"))), () => {
                    call(prop(url, "pathname"), "startsWith", [v("/workbench/")])
                  })
                }),
              ) {
              wait(() => {
                serve_static(
                  response,
                  call(
                    prop(prop(api_bindings, "dependency_26"), "default"),
                    "join",
                    [k_repo.val, v("ui/workbench")],
                  ),
                  call(prop(url, "pathname"), "slice", [
                    prop(v("/workbench"), "length"),
                  ]),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("GET"))), () => {
                  v(same(prop(url, "pathname"), v("/reference-mesh")))
                }),
              ) {
              wait(() => {
                serve_static(
                  response,
                  call(
                    prop(prop(api_bindings, "dependency_26"), "default"),
                    "join",
                    [k_repo.val, v("ui/reference-mesh")],
                  ),
                  v("/"),
                )
              })
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(same(prop(url, "pathname"), v("/api/request/save")))
                }),
              ) {
              send_json(
                response,
                v(200),
                {
                  let pending_item = save_spatial(
                    workspace,
                    wait(() => body_json(request, undef())),
                  )
                  wait(() => pending_item)
                },
              )
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(same(prop(url, "pathname"), v("/api/request/load")))
                }),
              ) {
              send_json(
                response,
                v(200),
                {
                  let pending_item = load_spatial(
                    workspace,
                    wait(() => body_json(request, undef())),
                  )
                  wait(() => pending_item)
                },
              )
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(same(prop(url, "pathname"), v("/api/run")))
                }),
              ) {
              send_json(
                response,
                v(200),
                {
                  let pending_item = run_spatial(
                    workspace,
                    wait(() => body_json(request, undef())),
                  )
                  wait(() => pending_item)
                },
              )
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(same(prop(url, "pathname"), v("/api/reconcile")))
                }),
              ) {
              send_json(
                response,
                v(200),
                {
                  let pending_item = reconcile_spatial(
                    workspace,
                    wait(() => body_json(request, undef())),
                  )
                  wait(() => pending_item)
                },
              )
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(same(prop(url, "pathname"), v("/api/review")))
                }),
              ) {
              send_json(
                response,
                v(200),
                {
                  let pending_item = record_review(
                    workspace,
                    wait(() => body_json(request, undef())),
                  )
                  wait(() => pending_item)
                },
              )
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(same(prop(url, "pathname"), v("/api/delivery/brief")))
                }),
              ) {
              send_json(
                response,
                v(200),
                {
                  let pending_item = invoke(
                    prop(
                      prop(api_bindings, "dependency_45"),
                      "freezeDeliveryBrief",
                    ),
                    [workspace, wait(() => body_json(request, undef()))],
                  )
                  wait(() => pending_item)
                },
              )
              |> ignore
            } else if truthy(
                then_value(v(same(prop(request, "method"), v("POST"))), () => {
                  v(same(prop(url, "pathname"), v("/api/delivery/build")))
                }),
              ) {
              let package_id : V = {
                let pending_item = invoke(
                  prop(prop(api_bindings, "dependency_45"), "buildDelivery"),
                  [
                    workspace,
                    wait(() => body_json(request, undef())),
                    v(fn(id : V) -> V {
                      return load_verified_run(workspace, id)
                    }),
                  ],
                )
                wait(() => pending_item)
              }
              send_json(
                response,
                v(200),
                wait(() => delivery_view(workspace, package_id)),
              )
              |> ignore
            } else if truthy(
                @host.checked(() => {
                  then_value(v(same(prop(request, "method"), v("GET"))), () => {
                    call(prop(url, "pathname"), "startsWith", [
                      v("/api/delivery/"),
                    ])
                  })
                }),
              ) {
              let match_value : V = @host.checked(() => {
                call(
                  make(global_value("RegExp"), [
                    v(
                      "^\\/api\\/delivery\\/(delivery-[a-f0-9]{64})(?:\\/(bundle|reviewed\\/([a-f0-9]{64})|file\\/([a-zA-Z0-9.-]+)))?$",
                    ),
                    v(""),
                  ]),
                  "exec",
                  [prop(url, "pathname")],
                )
              })
              if truthy(v(!truthy(match_value))) {
                return @host.reject(
                  make(
                    prop(
                      prop(api_bindings, "dependency_46"),
                      "AdapterRejection",
                    ),
                    [
                      v("invalid-delivery-id"),
                      v("Select an exact package or file download"),
                    ],
                  ),
                )
              }
              let group_49171 : V = match_value
              let package_id : V = opt(group_49171, "1")
              let download : V = opt(group_49171, "2")
              let review_digest : V = opt(group_49171, "3")
              let filename : V = opt(group_49171, "4")
              let projection : V = wait(() => {
                delivery_view(workspace, package_id)
              })
              if truthy(v(!truthy(download))) {
                @host.checked(() => send_json(response, v(200), projection))
                |> ignore
              } else {
                let delivery : V = wait(() => {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_45"),
                      "verifiedDelivery",
                    ),
                    [workspace, package_id],
                  )
                })
                let file : V = @host.checked(() => {
                  if truthy(filename) {
                    call(prop(delivery, "files"), "find", [
                      v(fn(item : V) -> V {
                        return v(same(prop(item, "name"), filename))
                      }),
                    ])
                  } else {
                    absent
                  }
                })
                if truthy(then_value(filename, () => v(!truthy(file)))) {
                  return @host.reject(
                    make(
                      prop(
                        prop(api_bindings, "dependency_46"),
                        "AdapterRejection",
                      ),
                      [
                        v("invalid-delivery-file"),
                        v("File is not a member of the selected delivery"),
                      ],
                    ),
                  )
                }
                let review : V = @host.checked(() => {
                  if truthy(review_digest) {
                    call(prop(projection, "reviews"), "find", [
                      v(fn(item : V) -> V {
                        return v(
                          same(
                            call(
                              call(
                                invoke(
                                  prop(
                                    prop(api_bindings, "dependency_21"),
                                    "createHash",
                                  ),
                                  [v("sha256")],
                                ),
                                "update",
                                [
                                  invoke(
                                    prop(
                                      prop(api_bindings, "dependency_46"),
                                      "canonicalJson",
                                    ),
                                    [item],
                                  ),
                                ],
                              ),
                              "digest",
                              [v("hex")],
                            ),
                            review_digest,
                          ),
                        )
                      }),
                    ])
                  } else {
                    absent
                  }
                })
                if truthy(then_value(review_digest, () => v(!truthy(review)))) {
                  return @host.reject(
                    make(
                      prop(
                        prop(api_bindings, "dependency_46"),
                        "AdapterRejection",
                      ),
                      [
                        v("invalid-delivery-review"),
                        v("Select a retained exact package review"),
                      ],
                    ),
                  )
                }
                let bytes : V = if truthy(file) {
                  prop(file, "text")
                } else {
                  serialized_json(
                    obj([
                      ("contract_id", v("moonmold.digital-delivery-bundle.v1")),
                      ("manifest", prop(delivery, "manifest")),
                      ("manifest_digest", prop(delivery, "manifest_digest")),
                      (
                        "review_status",
                        coalesce(opt(review, "decision"), () => v("pending")),
                      ),
                      (
                        "reviews",
                        if truthy(review) {
                          sequence([review])
                        } else {
                          sequence([])
                        },
                      ),
                      ("file_contents", prop(delivery, "files")),
                    ]),
                  )
                }
                @host.checked(() => {
                  call(response, "writeHead", [
                    v(200),
                    obj([
                      (
                        "Content-Type",
                        coalesce(opt(file, "media_type"), () => {
                          v("application/json; charset=utf-8")
                        }),
                      ),
                      (
                        "Content-Length",
                        call(global_value("Buffer"), "byteLength", [bytes]),
                      ),
                      (
                        "Content-Disposition",
                        v(
                          "attachment; filename=\"" +
                          string(
                            coalesce(filename, () => {
                              v(
                                string(package_id) +
                                string(
                                  if truthy(review_digest) {
                                    v("-" + string(review_digest))
                                  } else {
                                    v("")
                                  },
                                ) +
                                ".json",
                              )
                            }),
                          ) +
                          "\"",
                        ),
                      ),
                      ("Cache-Control", v("no-store")),
                    ]),
                  ])
                })
                |> ignore
                @host.checked(() => call(response, "end", [bytes])) |> ignore
              }
            } else if truthy(v(same(prop(request, "method"), v("GET")))) {
              if truthy(
                  v(
                    !truthy(
                      wait(() => {
                        serve_static(response, built_ui, prop(url, "pathname"))
                      }),
                    ),
                  ),
                ) {
                @host.checked(() => {
                  send_json(response, v(404), obj([("error", v("not-found"))]))
                })
                |> ignore
              }
            } else {
              @host.checked(() => {
                send_json(response, v(404), obj([("error", v("not-found"))]))
              })
              |> ignore
            }
            fallthrough
          })
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => {
              let error_value = thrown
              let rejection : V = @host.checked(() => {
                if truthy(
                    call(
                      prop(
                        prop(
                          prop(api_bindings, "dependency_46"),
                          "AdapterRejection",
                        ),
                        "prototype",
                      ),
                      "isPrototypeOf",
                      [error_value],
                    ),
                  ) {
                  error_value
                } else {
                  make(
                    prop(
                      prop(api_bindings, "dependency_46"),
                      "AdapterRejection",
                    ),
                    [v("operator-error"), prop(error_value, "message")],
                  )
                }
              })
              @host.checked(() => {
                send_json(
                  response,
                  v(400),
                  obj([
                    ("contract_id", v("moonmold.operator-error.v1")),
                    ("code", prop(rejection, "code")),
                    ("message", prop(rejection, "message")),
                    ("details", prop(rejection, "details")),
                  ]),
                )
              })
              |> ignore
            }
          }
          undef()
        })
      }),
    ],
  )
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  k_repo.val = call(
    prop(prop(api_bindings, "dependency_26"), "default"),
    "resolve",
    [
      call(prop(prop(api_bindings, "dependency_26"), "default"), "dirname", [
        invoke(prop(prop(api_bindings, "dependency_27"), "fileURLToPath"), [
          prop(prop(api_bindings, "meta"), "url"),
        ]),
      ]),
      v(".."),
    ],
  )
  k_adapter_id.val = v("moonmold-pack-local-v1")
  k_max_body.val = v(512.0 * 1024.0)
  obj([
    ("adapterCommandArgs", v(adapter_command_args)),
    ("createOperatorServer", v(create_operator_server)),
  ])
}
