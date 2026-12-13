///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  make,
  put,
  truthy,
  string,
  same,
  obj,
  merge,
  sequence,
  entries,
  spread,
  default_value,
  wait,
  promise,
  throw_value,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
fn clone_receipt(receipt : V, request_id : V, arg_2 : V) -> V {
  let outcome : V = default_value(arg_2, () => prop(receipt, "outcome"))
  return invoke(global_value("structuredClone"), [
    merge([
      obj([]),
      receipt,
      obj([("requestId", request_id), ("outcome", outcome)]),
    ]),
  ])
}

///|
fn representation_policy(
  representation : V,
  scene_digest : V,
  exports : V,
) -> V {
  let engineering : V = call(exports, "get", [v("engineering")])
  let variant_code = representation
  if same(variant_code, v("editable-source")) {
    return obj([
      ("parentDigest", scene_digest),
      ("lineageRelation", v("modeled-from")),
      ("knownLosses", sequence([])),
      ("claimCeiling", v("editable-digital-source")),
    ])
  } else if same(variant_code, v("engineering")) {
    return obj([
      ("parentDigest", scene_digest),
      ("lineageRelation", v("modeled-from")),
      ("knownLosses", sequence([])),
      ("claimCeiling", v("digital-engineering-candidate")),
    ])
  } else if same(variant_code, v("presentation")) {
    if truthy(v(!truthy(engineering))) {
      return throw_value(
        make(prop(prop(api_bindings, "dependency_2"), "AdapterRejection"), [
          v("missing-engineering-parent"),
          v("presentation export requires engineering parent"),
        ]),
      )
    }
    return obj([
      ("parentDigest", engineering),
      ("lineageRelation", v("styled-from")),
      (
        "knownLosses",
        sequence([v("engineering material fidelity"), v("collision fidelity")]),
      ),
      ("claimCeiling", v("presentation-only")),
    ])
  } else if same(variant_code, v("simulation")) {
    if truthy(v(!truthy(engineering))) {
      return throw_value(
        make(prop(prop(api_bindings, "dependency_2"), "AdapterRejection"), [
          v("missing-engineering-parent"),
          v("simulation export requires engineering parent"),
        ]),
      )
    }
    return obj([
      ("parentDigest", engineering),
      ("lineageRelation", v("physics-derived-from")),
      (
        "knownLosses",
        sequence([
          v("measured mass properties absent"),
          v("environment calibration absent"),
        ]),
      ),
      ("claimCeiling", v("simulation-input-candidate")),
    ])
  } else if same(variant_code, v("manufacturing-candidate")) {
    if truthy(v(!truthy(engineering))) {
      return throw_value(
        make(prop(prop(api_bindings, "dependency_2"), "AdapterRejection"), [
          v("missing-engineering-parent"),
          v("manufacturing export requires engineering parent"),
        ]),
      )
    }
    return obj([
      ("parentDigest", engineering),
      ("lineageRelation", v("manufacturing-derived-from")),
      (
        "knownLosses",
        sequence([
          v("watertightness not independently measured"),
          v("fabrication tolerance unqualified"),
          v("material and process assumptions unresolved"),
        ]),
      ),
      ("claimCeiling", v("analysis-only-no-machine-authority")),
    ])
  } else {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_2"), "AdapterRejection"), [
        v("invalid-representation"),
        v("representation policy is absent"),
      ]),
    )
  }
  undef()
}

///|
fn assert_no_symlink_ancestors(root : V, output_path : V) -> V {
  promise(() => {
    let relative : V = @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_1"), "default"), "relative", [
        root, output_path,
      ])
    })
    let mut cursor : V = root
    for
      segment in entries(
        call(
          call(relative, "split", [
            prop(prop(prop(api_bindings, "dependency_1"), "default"), "sep"),
          ]),
          "slice",
          [v(0), v(-1.0)],
        ),
      ) {
      @host.checked(() => {
        cursor = call(
          prop(prop(api_bindings, "dependency_1"), "default"),
          "join",
          [cursor, segment],
        )
        cursor
      })
      |> ignore
      let attempted = wrap_async(() => {
        let stat : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_0"), "lstat"), [cursor])
        })
        if truthy(@host.checked(() => call(stat, "isSymbolicLink", []))) {
          return @host.reject(
            make(prop(prop(api_bindings, "dependency_2"), "AdapterRejection"), [
              v("workspace-boundary"),
              v("output path contains a symbolic-link ancestor"),
              obj([("cursor", cursor)]),
            ]),
          )
        }
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          if truthy(
              @host.checked(() => {
                call(
                  prop(
                    prop(prop(api_bindings, "dependency_2"), "AdapterRejection"),
                    "prototype",
                  ),
                  "isPrototypeOf",
                  [error_value],
                )
              }),
            ) {
            return @host.reject(error_value)
          }
          if truthy(v(same(prop(error_value, "code"), v("ENOENT")))) {
            break
          }
          return @host.reject(error_value)
        }
      }
    }
    undef()
  })
}

///|
#export_name("ctor__SemanticAdapterRuntime__Object__1")
pub fn semantic_adapter_runtime_init(receiver : V, input_0 : V) -> V {
  let group_3147 : V = default_value(input_0, () => obj([]))
  let backend : V = default_value(prop(group_3147, "backend"), () => v("mock"))
  let initial_digest : V = default_value(prop(group_3147, "initialDigest"), () => {
    invoke(prop(prop(api_bindings, "dependency_2"), "digest"), [
      obj([("scene", v("empty"))]),
    ])
  })
  put(receiver, "backend", backend) |> ignore
  put(receiver, "sceneDigest", initial_digest) |> ignore
  put(receiver, "model", absent) |> ignore
  put(receiver, "objects", make(global_value("Map"), [])) |> ignore
  put(receiver, "exports", make(global_value("Map"), [])) |> ignore
  put(receiver, "completed", make(global_value("Map"), [])) |> ignore
  undef()
}

///|
#export_name("method__SemanticAdapterRuntime__capabilities__0")
pub fn semantic_adapter_runtime_capabilities(receiver : V) -> V {
  return obj([
    ("protocol", prop(prop(api_bindings, "dependency_2"), "PROTOCOL_VERSION")),
    ("backend", prop(receiver, "backend")),
    (
      "semanticOperations",
      sequence([
        v("scene.create-model"),
        v("scene.create-box"),
        v("scene.create-cylinder"),
        v("scene.set-transform"),
        v("scene.assign-material"),
        v("scene.boolean-subtract"),
        v("scene.validate"),
        v("representation.export"),
      ]),
    ),
    ("unrestrictedScripts", v(false)),
    ("physicalControl", v(false)),
  ])
}

///|
#export_name("method__SemanticAdapterRuntime__execute__1")
pub fn semantic_adapter_runtime_execute(
  receiver : V,
  untrusted_envelope : V,
) -> V {
  promise(() => {
    if truthy(v(!same(prop(receiver, "backend"), v("mock")))) {
      return @host.reject(
        make(prop(prop(api_bindings, "dependency_2"), "AdapterRejection"), [
          v("backend-unavailable"),
          v("The semantic operation engine accepts the reference backend only"),
          obj([("requestedBackend", prop(receiver, "backend"))]),
        ]),
      )
    }
    let envelope : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "validateEnvelope"), [
        untrusted_envelope,
      ])
    })
    let fingerprint : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "requestFingerprint"), [
        envelope,
      ])
    })
    let prior : V = @host.checked(() => {
      call(prop(receiver, "completed"), "get", [
        prop(envelope, "idempotencyKey"),
      ])
    })
    if truthy(prior) {
      if truthy(v(!same(prop(prior, "fingerprint"), fingerprint))) {
        return @host.reject(
          make(prop(prop(api_bindings, "dependency_2"), "AdapterRejection"), [
            v("conflicting-idempotency-key"),
            v("idempotency key was already used for different semantic work"),
          ]),
        )
      }
      return @host.checked(() => {
        clone_receipt(
          prop(prior, "receipt"),
          prop(envelope, "requestId"),
          v("idempotent-no-op"),
        )
      })
    }
    if truthy(
        v(
          !same(
            prop(envelope, "expectedParentDigest"),
            prop(receiver, "sceneDigest"),
          ),
        ),
      ) {
      return @host.reject(
        make(prop(prop(api_bindings, "dependency_2"), "AdapterRejection"), [
          v("stale-parent"),
          v("expected parent does not match current scene"),
          obj([
            ("expected", prop(envelope, "expectedParentDigest")),
            ("actual", prop(receiver, "sceneDigest")),
          ]),
        ]),
      )
    }
    let before_digest : V = prop(receiver, "sceneDigest")
    let result_value : V = wait(() => {
      semantic_adapter_runtime_apply_value(receiver, envelope)
    })
    let mutates_scene : V = @host.checked(() => {
      v(
        !truthy(
          call(
            sequence([
              v("capability.discover"),
              v("scene.validate"),
              v("representation.export"),
            ]),
            "includes",
            [prop(envelope, "method")],
          ),
        ),
      )
    })
    let after_digest : V = @host.checked(() => {
      if truthy(mutates_scene) {
        invoke(prop(prop(api_bindings, "dependency_2"), "digest"), [
          obj([
            ("parent", before_digest),
            ("request", fingerprint),
            ("scene", semantic_adapter_runtime_scene_manifest(receiver)),
          ]),
        ])
      } else {
        before_digest
      }
    })
    @host.checked(() => put(receiver, "sceneDigest", after_digest)) |> ignore
    let validation : V = @host.checked(() => {
      semantic_adapter_runtime_validate_scene(receiver, after_digest)
    })
    let receipt : V = obj([
      ("protocol", prop(prop(api_bindings, "dependency_2"), "PROTOCOL_VERSION")),
      ("requestId", prop(envelope, "requestId")),
      ("idempotencyKey", prop(envelope, "idempotencyKey")),
      (
        "outcome",
        if truthy(prop(result_value, "idempotentNoOp")) {
          v("idempotent-no-op")
        } else {
          v("applied")
        },
      ),
      ("beforeDigest", before_digest),
      ("afterDigest", after_digest),
      ("changedObjects", prop(result_value, "changedObjects")),
      ("warnings", prop(result_value, "warnings")),
      ("outputHashes", prop(result_value, "outputHashes")),
      ("result", prop(result_value, "result")),
      ("validation", validation),
      ("durationClass", v("bounded")),
      ("recoveryLineage", sequence([])),
    ])
    @host.checked(() => {
      call(prop(receiver, "completed"), "set", [
        prop(envelope, "idempotencyKey"),
        obj([
          ("fingerprint", fingerprint),
          ("receipt", invoke(global_value("structuredClone"), [receipt])),
        ]),
      ])
    })
    |> ignore
    return receipt
  })
}

///|
fn semantic_adapter_runtime_scene_manifest(receiver : V) -> V {
  return obj([
    ("model", prop(receiver, "model")),
    (
      "objects",
      call(
        sequence(
          spread([
            v(
              call(global_value("Array"), "from", [
                call(prop(receiver, "objects"), "values", []),
              ]),
            ),
          ]).cast(),
        ),
        "sort",
        [
          v(fn(a : V, b : V) -> V {
            return call(prop(a, "objectId"), "localeCompare", [
              prop(b, "objectId"),
            ])
          }),
        ],
      ),
    ),
  ])
}

///|
fn semantic_adapter_runtime_validate_scene(receiver : V, input_0 : V) -> V {
  let subject_digest : V = default_value(input_0, () => {
    prop(receiver, "sceneDigest")
  })
  let findings : V = sequence([])
  if truthy(v(!truthy(prop(receiver, "model")))) {
    call(findings, "push", [
      obj([
        ("code", v("missing-model-metadata")),
        ("severity", v("error")),
        ("message", v("model units and coordinate frame are absent")),
      ]),
    ])
    |> ignore
  }
  if truthy(v(same(prop(prop(receiver, "objects"), "size"), v(0)))) {
    call(findings, "push", [
      obj([
        ("code", v("empty-scene")),
        ("severity", v("warning")),
        ("message", v("scene has no spatial objects")),
      ]),
    ])
    |> ignore
  }
  for object_value in entries(call(prop(receiver, "objects"), "values", [])) {
    if truthy(v(!truthy(prop(object_value, "materialId")))) {
      call(findings, "push", [
        obj([
          ("code", v("unknown-material")),
          ("severity", v("warning")),
          ("objectId", prop(object_value, "objectId")),
          ("message", v("material remains an explicit unknown")),
        ]),
      ])
      |> ignore
    }
  }
  return obj([
    ("validator", v("moonmold-semantic-validator")),
    ("validatorVersion", v("1")),
    ("subjectDigest", subject_digest),
    (
      "accepted",
      v(
        !truthy(
          call(findings, "some", [
            v(fn(finding : V) -> V {
              return v(same(prop(finding, "severity"), v("error")))
            }),
          ]),
        ),
      ),
    ),
    ("findings", findings),
  ])
}

///|
fn semantic_adapter_runtime_apply_value(receiver : V, envelope : V) -> V {
  promise(() => {
    let group_7182 : V = envelope
    let method_value : V = prop(group_7182, "method")
    let params : V = prop(group_7182, "params")
    let changed_objects : V = sequence([])
    let warnings : V = sequence([])
    let output_hashes : V = sequence([])
    let mut result_value : V = absent
    let mut idempotent_no_op : V = v(false)
    let variant_code = method_value
    if same(variant_code, v("capability.discover")) {
      @host.checked(() => {
        call(warnings, "push", [
          v("capability discovery does not mutate geometry"),
        ])
      })
      |> ignore
      @host.checked(() => {
        result_value = call(receiver, "capabilities", [])
        result_value
      })
      |> ignore
    } else if same(variant_code, v("scene.create-model")) {
      if truthy(prop(receiver, "model")) {
        return @host.reject(
          make(prop(prop(api_bindings, "dependency_2"), "AdapterRejection"), [
            v("model-already-exists"),
            v("create-model cannot overwrite an existing model"),
          ]),
        )
      }
      @host.checked(() => {
        put(
          receiver,
          "model",
          obj([
            ("name", prop(params, "name")),
            ("units", prop(params, "units")),
            ("coordinateFrame", prop(params, "coordinateFrame")),
          ]),
        )
      })
      |> ignore
    } else if same(variant_code, v("scene.create-box")) ||
      same(variant_code, v("scene.create-cylinder")) {
      if truthy(v(!truthy(prop(receiver, "model")))) {
        return @host.reject(
          make(prop(prop(api_bindings, "dependency_2"), "AdapterRejection"), [
            v("missing-model"),
            v("create-model must run first"),
          ]),
        )
      }
      if truthy(
          @host.checked(() => {
            call(prop(receiver, "objects"), "has", [prop(params, "objectId")])
          }),
        ) {
        return @host.reject(
          make(prop(prop(api_bindings, "dependency_2"), "AdapterRejection"), [
            v("duplicate-object"),
            v("object identity already exists"),
            obj([("objectId", prop(params, "objectId"))]),
          ]),
        )
      }
      let object_value : V = @host.checked(() => {
        merge([
          obj([]),
          invoke(global_value("structuredClone"), [params]),
          obj([
            (
              "kind",
              if truthy(v(same(method_value, v("scene.create-box")))) {
                v("box")
              } else {
                v("cylinder")
              },
            ),
            ("transform", obj([("xMm", v(0)), ("yMm", v(0)), ("zMm", v(0))])),
            ("materialId", absent),
            ("booleanCuts", sequence([])),
          ]),
        ])
      })
      @host.checked(() => {
        call(prop(receiver, "objects"), "set", [
          prop(params, "objectId"),
          object_value,
        ])
      })
      |> ignore
      @host.checked(() => {
        call(changed_objects, "push", [prop(params, "objectId")])
      })
      |> ignore
    } else if same(variant_code, v("scene.set-transform")) {
      let object_value : V = @host.checked(() => {
        semantic_adapter_runtime_require_object(
          receiver,
          prop(params, "objectId"),
        )
      })
      @host.checked(() => {
        put(
          object_value,
          "transform",
          obj([
            ("xMm", prop(params, "xMm")),
            ("yMm", prop(params, "yMm")),
            ("zMm", prop(params, "zMm")),
          ]),
        )
      })
      |> ignore
      @host.checked(() => {
        call(changed_objects, "push", [prop(params, "objectId")])
      })
      |> ignore
    } else if same(variant_code, v("scene.assign-material")) {
      let object_value : V = @host.checked(() => {
        semantic_adapter_runtime_require_object(
          receiver,
          prop(params, "objectId"),
        )
      })
      @host.checked(() => {
        put(object_value, "materialId", prop(params, "materialId"))
      })
      |> ignore
      @host.checked(() => {
        call(changed_objects, "push", [prop(params, "objectId")])
      })
      |> ignore
    } else if same(variant_code, v("scene.boolean-subtract")) {
      let target : V = @host.checked(() => {
        semantic_adapter_runtime_require_object(
          receiver,
          prop(params, "targetId"),
        )
      })
      @host.checked(() => {
        semantic_adapter_runtime_require_object(
          receiver,
          prop(params, "cutterId"),
        )
      })
      |> ignore
      @host.checked(() => {
        call(prop(target, "booleanCuts"), "push", [prop(params, "cutterId")])
      })
      |> ignore
      @host.checked(() => {
        call(changed_objects, "push", [
          prop(params, "targetId"),
          prop(params, "cutterId"),
        ])
      })
      |> ignore
    } else if same(variant_code, v("scene.validate")) {

    } else if same(variant_code, v("representation.export")) {
      if truthy(v(!truthy(prop(receiver, "model")))) {
        return @host.reject(
          make(prop(prop(api_bindings, "dependency_2"), "AdapterRejection"), [
            v("missing-model"),
            v("cannot export before create-model"),
          ]),
        )
      }
      let output_path : V = @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "resolveScopedPath"), [
          prop(envelope, "workspaceRoot"),
          prop(params, "outputPath"),
        ])
      })
      let policy : V = @host.checked(() => {
        representation_policy(
          prop(params, "representation"),
          prop(receiver, "sceneDigest"),
          prop(receiver, "exports"),
        )
      })
      let artifact : V = merge([
        obj([
          ("schema", v("moonmold-spatial-artifact-v1")),
          (
            "artifactId",
            v(
              string(prop(envelope, "modelId")) +
              ":" +
              string(prop(params, "representation")),
            ),
          ),
          ("representation", prop(params, "representation")),
          ("sceneDigest", prop(receiver, "sceneDigest")),
        ]),
        policy,
        obj([
          ("units", prop(prop(receiver, "model"), "units")),
          ("coordinateFrame", prop(prop(receiver, "model"), "coordinateFrame")),
          (
            "objects",
            prop(semantic_adapter_runtime_scene_manifest(receiver), "objects"),
          ),
          ("backend", prop(receiver, "backend")),
          ("physicalAuthority", v(false)),
        ]),
      ])
      wait(() => {
        assert_no_symlink_ancestors(
          prop(envelope, "workspaceRoot"),
          output_path,
        )
      })
      |> ignore
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "mkdir"), [
          call(prop(prop(api_bindings, "dependency_1"), "default"), "dirname", [
            output_path,
          ]),
          obj([("recursive", v(true))]),
        ])
      })
      |> ignore
      let resolved_parent : V = wait(() => {
        invoke(prop(prop(api_bindings, "dependency_0"), "realpath"), [
          call(prop(prop(api_bindings, "dependency_1"), "default"), "dirname", [
            output_path,
          ]),
        ])
      })
      if truthy(
          @host.checked(() => {
            v(
              !truthy(
                call(resolved_parent, "startsWith", [
                  v(
                    string(
                      call(
                        prop(prop(api_bindings, "dependency_1"), "default"),
                        "resolve",
                        [prop(envelope, "workspaceRoot")],
                      ),
                    ) +
                    string(
                      prop(
                        prop(prop(api_bindings, "dependency_1"), "default"),
                        "sep",
                      ),
                    ),
                  ),
                ]),
              ),
            )
          }),
        ) {
        return @host.reject(
          make(prop(prop(api_bindings, "dependency_2"), "AdapterRejection"), [
            v("workspace-boundary"),
            v("resolved output parent escapes workspace"),
          ]),
        )
      }
      let bytes : V = @host.checked(() => {
        v(
          string(
            invoke(prop(prop(api_bindings, "dependency_2"), "canonicalJson"), [
              artifact,
            ]),
          ) +
          "\n",
        )
      })
      ({
        let pending_item = call(
          invoke(prop(prop(api_bindings, "dependency_0"), "writeFile"), [
            output_path,
            bytes,
            obj([("encoding", v("utf8")), ("flag", v("wx"))]),
          ]),
          "catch",
          [
            v(fn(error_value : V) -> V {
              promise(() => {
                if truthy(v(!same(prop(error_value, "code"), v("EEXIST")))) {
                  return @host.reject(error_value)
                }
                let existing : V = wait(() => {
                  call(
                    invoke(
                      prop(prop(api_bindings, "dependency_0"), "readFile"),
                      [output_path, v("utf8")],
                    ),
                    "catch",
                    [v(fn() -> V { return absent })],
                  )
                })
                if truthy(v(!same(existing, bytes))) {
                  return @host.reject(
                    make(
                      prop(
                        prop(api_bindings, "dependency_2"),
                        "AdapterRejection",
                      ),
                      [
                        v("immutable-output-conflict"),
                        v(
                          "existing artifact differs from the deterministic export",
                        ),
                      ],
                    ),
                  )
                }
                @host.checked(() => {
                  idempotent_no_op = v(true)
                  idempotent_no_op
                })
                |> ignore
                @host.checked(() => {
                  call(warnings, "push", [
                    v("byte-identical immutable artifact already exists"),
                  ])
                })
                |> ignore
                undef()
              })
            }),
          ],
        )
        wait(() => pending_item)
      })
      |> ignore
      let artifact_digest : V = @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "digest"), [artifact])
      })
      @host.checked(() => {
        call(output_hashes, "push", [
          obj([
            (
              "uri",
              v(
                "moonsuite://" +
                string(
                  call(
                    prop(prop(api_bindings, "dependency_1"), "default"),
                    "relative",
                    [prop(envelope, "workspaceRoot"), output_path],
                  ),
                ),
              ),
            ),
            ("digest", artifact_digest),
          ]),
        ])
      })
      |> ignore
      @host.checked(() => {
        call(prop(receiver, "exports"), "set", [
          prop(params, "representation"),
          artifact_digest,
        ])
      })
      |> ignore
    } else {
      return @host.reject(
        make(prop(prop(api_bindings, "dependency_2"), "AdapterRejection"), [
          v("unsupported-method"),
          v("semantic operation is not implemented"),
        ]),
      )
    }
    return obj([
      ("changedObjects", changed_objects),
      ("warnings", warnings),
      ("outputHashes", output_hashes),
      ("result", result_value),
      ("idempotentNoOp", idempotent_no_op),
    ])
  })
}

///|
fn semantic_adapter_runtime_require_object(receiver : V, object_id : V) -> V {
  let object_value : V = call(prop(receiver, "objects"), "get", [object_id])
  if truthy(v(!truthy(object_value))) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_2"), "AdapterRejection"), [
        v("unknown-object"),
        v("operation references an unknown object"),
        obj([("objectId", object_id)]),
      ]),
    )
  }
  return object_value
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  obj([])
}
