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
  same,
  combine,
  obj,
  merge,
  sequence,
  entries,
  fallback,
  then_value,
  default_value,
  wait,
  promise,
}

///|
let api_bindings : V = obj([])

///|
let equal : Ref[V] = Ref(undef())

///|
fn native_flow(arg_0 : V) -> V {
  promise(() => {
    let group_481 : V = arg_0
    let workspace : V = prop(group_481, "workspace")
    let request_ref : V = prop(group_481, "requestRef")
    let result_ref : V = prop(group_481, "resultRef")
    let draft_ref : V = prop(group_481, "draftRef")
    let attest : V = default_value(prop(group_481, "attest"), () => v(false))
    let attestation_ref : V = prop(group_481, "attestationRef")
    let attestor_id : V = prop(group_481, "attestorId")
    let final_ref : V = prop(group_481, "finalRef")
    let bytes : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "bytesAt"), [
        workspace, request_ref,
      ])
    })
    let r : V = @host.checked(() => {
      invoke(
        prop(prop(api_bindings, "dependency_1"), "validateNativeRequest"),
        [call(global_value("JSON"), "parse", [bytes])],
      )
    })
    let group_689 : V = prop(r, "input_artifacts")
    let input_path : V = opt(group_689, "0")
    let base : V = v(".moonsuite/products/moonmold/native-scenes-v1/")
    let run : V = combine(
      combine(
        combine(
          combine(combine(base, prop(r, "run_id")), v("/")),
          prop(r, "work_item_id"),
        ),
        v("/"),
      ),
      prop(r, "attempt_id"),
    )
    let dir : V = combine(run, v("/artifacts"))
    let refs : V = sequence([request_ref, result_ref, draft_ref, input_path])
    if truthy(attest) {
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "identifier"), [
          attestor_id,
          v("attestor_id"),
        ])
      })
      |> ignore
      @host.checked(() => call(refs, "push", [attestation_ref, final_ref]))
      |> ignore
    }
    if truthy(
        @host.checked(() => {
          v(
            !same(
              prop(make(global_value("Set"), [refs]), "size"),
              prop(refs, "length"),
            ),
          )
        }),
      ) {
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "reject"), [
          v("invalid-flow-request"),
          v("Overlapping artifact paths"),
        ])
      })
      |> ignore
    }
    for ref_value in entries(refs) {
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "scoped"), [
          workspace, ref_value,
        ])
      })
      |> ignore
      if truthy(@host.checked(() => call(ref_value, "startsWith", [base]))) {
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_1"), "reject"), [
            v("invalid-flow-request"),
            v("Reserved runtime path"),
          ])
        })
        |> ignore
      }
    }
    if truthy(
        v(
          !same(
            wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_2"), "artifactDigest"),
                [workspace, prop(r, "input_artifacts")],
              )
            }),
            prop(r, "input_digest"),
          ),
        ),
      ) {
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "reject"), [
          v("input-digest-mismatch"),
          v("Plan bytes changed"),
        ])
      })
      |> ignore
    }
    let plan : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "jsonAt"), [
        workspace, input_path,
      ])
    })
    let binding : V = @host.checked(() => {
      obj([
        ("requestRef", request_ref),
        ("resultRef", result_ref),
        ("draftRef", draft_ref),
        (
          "request_digest",
          invoke(prop(prop(api_bindings, "dependency_2"), "hash"), [bytes]),
        ),
      ])
    })
    let key : V = @host.checked(() => {
      combine(
        combine(
          combine(base, v("keys/")),
          call(
            invoke(prop(prop(api_bindings, "dependency_2"), "hash"), [
              prop(r, "idempotency_key"),
            ]),
            "slice",
            [v(7)],
          ),
        ),
        v(".json"),
      )
    })
    let start : V = combine(run, v("/binding.json"))
    let prior : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "maybeJson"), [
        workspace, result_ref,
      ])
    })
    if truthy(fallback(attest, () => prior)) {
      if truthy(
          {
            let condition = v(
              !truthy(
                invoke(equal.val, [
                  wait(() => {
                    invoke(prop(prop(api_bindings, "dependency_2"), "jsonAt"), [
                      workspace, start,
                    ])
                  }),
                  binding,
                ]),
              ),
            )
            if truthy(condition) {
              condition
            } else {
              v(
                !truthy(
                  invoke(equal.val, [
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_2"), "jsonAt"),
                        [workspace, key],
                      )
                    }),
                    binding,
                  ]),
                ),
              )
            }
          },
        ) {
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_1"), "reject"), [
            v("request-conflict"),
            v("Native attempt or key changed"),
          ])
        })
        |> ignore
      }
    } else {
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "immutable"), [
          workspace, key, binding,
        ])
      })
      |> ignore
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "immutable"), [
          workspace, start, binding,
        ])
      })
      |> ignore
    }
    let evidence : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_3"), "runNativeBuilding"), [
        obj([
          ("workspaceRoot", workspace),
          ("inputPath", input_path),
          ("outputRoot", dir),
          ("timeoutMs", prop(r, "timeout_ms")),
          ("verifyOnly", fallback(attest, () => v(!truthy(v(!truthy(prior)))))),
        ]),
      ])
    })
    if truthy(
        {
          let condition = v(
            !same(
              prop(evidence, "inputDigest"),
              invoke(prop(prop(api_bindings, "dependency_0"), "digest"), [plan]),
            ),
          )
          if truthy(condition) {
            condition
          } else {
            v(
              !same(
                wait(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_2"), "artifactDigest"),
                    [workspace, prop(r, "input_artifacts")],
                  )
                }),
                prop(r, "input_digest"),
              ),
            )
          }
        },
      ) {
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "reject"), [
          v("input-digest-mismatch"),
          v("Plan changed during evaluation"),
        ])
      })
      |> ignore
    }
    let draft : V = obj([
      ("contract_id", v("moonmold.native-building-result.v1")),
      ("operation", prop(r, "operation")),
      ("product_id", v("moonmold")),
      ("request_digest", prop(binding, "request_digest")),
      ("plan_id", prop(plan, "id")),
      ("plan_ref", input_path),
      ("input_digest", prop(evidence, "inputDigest")),
      ("editable_model_ref", combine(dir, v("/model.scene.json"))),
      ("engineering_model_ref", combine(dir, v("/model.3mf"))),
      ("presentation_ref", combine(dir, v("/render.png"))),
      ("presentation_mesh_ref", combine(dir, v("/model.glb"))),
      ("manufacturing_candidate_ref", combine(dir, v("/model.stl"))),
      ("preserved_unknowns", prop(plan, "unknowns")),
      ("evidence_ref", combine(dir, v("/native-evidence.json"))),
      (
        "evidence_digest",
        {
          let arguments : FixedArray[V] = [
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_2"), "bytesAt"), [
                workspace,
                combine(dir, v("/native-evidence.json")),
              ])
            }),
          ]
          @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "hash"), arguments)
          })
        },
      ),
      ("verified_outputs", prop(evidence, "outputs")),
      ("evidence_class", v("native-cad")),
      ("object_count", prop(evidence, "objectCount")),
      ("bounds_meters", prop(evidence, "boundsMeters")),
      ("claim_ceiling", v("digital-artifact")),
      ("physical_effects", v(false)),
      ("blender_evidence", v(false)),
      ("simulation_evidence", v(false)),
      ("manufacturing_authority", v(false)),
    ])
    if truthy(then_value(v(!truthy(prior)), () => v(!truthy(attest)))) {
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "immutable"), [
          workspace, draft_ref, draft,
        ])
      })
      |> ignore
    }
    if truthy(
        v(
          !truthy(
            invoke(equal.val, [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "jsonAt"), [
                  workspace, draft_ref,
                ])
              }),
              draft,
            ]),
          ),
        ),
      ) {
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "reject"), [
          v("invalid-flow-result"),
          v("Draft does not match verified native scene"),
        ])
      })
      |> ignore
    }
    let result_value : V = obj([
      (
        "result_id",
        combine(combine(v("result-"), prop(r, "attempt_id")), v("-succeeded")),
      ),
      ("request_id", prop(r, "request_id")),
      ("attempt_id", prop(r, "attempt_id")),
      ("idempotency_key", prop(r, "idempotency_key")),
      ("product_id", v("moonmold")),
      ("external_job_id", combine(v("moonmold-native-"), prop(r, "attempt_id"))),
      ("status", v("succeeded")),
      (
        "output_digest",
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "artifactDigest"), [
            workspace,
            sequence([draft_ref]),
          ])
        }),
      ),
      ("output_artifacts", sequence([draft_ref])),
      ("error_kind", v("")),
      ("compensable", v(false)),
      ("recorded_at", prop(r, "created_at")),
      ("trial_count", v(1)),
    ])
    if truthy(fallback(prior, () => attest)) {
      if truthy(
          @host.checked(() => {
            v(!truthy(invoke(equal.val, [prior, result_value])))
          }),
        ) {
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_1"), "reject"), [
            v("invalid-flow-result"),
            v("Result no longer binds draft"),
          ])
        })
        |> ignore
      }
    } else {
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "immutable"), [
          workspace, result_ref, result_value,
        ])
      })
      |> ignore
    }
    if truthy(v(!truthy(attest))) {
      return result_value
    }
    let receipt : V = obj([
      ("contract_id", v("moonflow.product-attestation.v1")),
      ("attestor_id", attestor_id),
      ("product_id", v("moonmold")),
      ("request_id", prop(r, "request_id")),
      ("result_id", prop(result_value, "result_id")),
      ("output_digest", prop(result_value, "output_digest")),
      ("accepted", v(true)),
      ("native_final_artifact", final_ref),
      ("operation", prop(r, "operation")),
    ])
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "immutable"), [
        workspace, final_ref, draft,
      ])
    })
    |> ignore
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "immutable"), [
        workspace, attestation_ref, receipt,
      ])
    })
    |> ignore
    return receipt
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  equal.val = v(fn(a : V, b : V) -> V {
    return v(
      same(
        invoke(prop(prop(api_bindings, "dependency_0"), "canonicalJson"), [a]),
        invoke(prop(prop(api_bindings, "dependency_0"), "canonicalJson"), [b]),
      ),
    )
  })
  obj([("nativeFlow", v(native_flow))])
}
