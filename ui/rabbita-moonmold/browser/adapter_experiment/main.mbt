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
  default_value,
  type_name,
  wait,
  promise,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
fn validate_building_plan(plan : V) -> V {
  if truthy(v(!same(opt(plan, "schema"), v("moonmold-building-plan-v1")))) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_4"), "AdapterRejection"), [
        v("invalid-plan"),
        v("building plan schema is missing"),
      ]),
    )
  }
  if truthy(
      fallback(v(!truthy(prop(plan, "scaleEvidence"))), () => {
        v(
          !same(
            v(type_name(prop(prop(plan, "scaleEvidence"), "source"))),
            v("string"),
          ),
        )
      }),
    ) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_4"), "AdapterRejection"), [
        v("missing-scale-evidence"),
        v("scale evidence is required"),
      ]),
    )
  }
  if truthy(
      v(
        !truthy(
          call(global_value("Array"), "isArray", [prop(plan, "unknowns")]),
        ),
      ),
    ) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_4"), "AdapterRejection"), [
        v("implicit-unknowns"),
        v("unknowns must be explicitly listed"),
      ]),
    )
  }
  if truthy(
      fallback(v(!same(v(type_name(prop(plan, "recordedAt"))), v("string"))), () => {
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [
                v("^\\d{4}-\\d{2}-\\d{2}T\\d{2}:\\d{2}:\\d{2}Z$"),
                v(""),
              ]),
              "test",
              [prop(plan, "recordedAt")],
            ),
          ),
        )
      }),
    ) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_4"), "AdapterRejection"), [
        v("missing-recorded-at"),
        v("recordedAt must be canonical UTC"),
      ]),
    )
  }
  if truthy(
      fallback(
        v(
          !truthy(
            call(global_value("Array"), "isArray", [prop(plan, "components")]),
          ),
        ),
        () => v(scalar(prop(plan, "components"), "length") < 2.0),
      ),
    ) {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_4"), "AdapterRejection"), [
        v("weak-spatial-intent"),
        v("at least two components are required"),
      ]),
    )
  }
  if truthy(v(!same(prop(plan, "referenceBundle"), undef()))) {
    let bundle : V = prop(plan, "referenceBundle")
    if truthy(
        fallback(
          fallback(
            fallback(
              fallback(
                fallback(
                  fallback(
                    fallback(
                      fallback(
                        fallback(
                          fallback(
                            fallback(
                              v(
                                !same(
                                  v(type_name(prop(bundle, "imageRef"))),
                                  v("string"),
                                ),
                              ),
                              () => {
                                v(
                                  !truthy(
                                    call(
                                      prop(bundle, "imageRef"),
                                      "startsWith",
                                      [v("moonsuite-input://")],
                                    ),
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
                                    [
                                      coalesce(prop(bundle, "sourceDigest"), () => {
                                        v("")
                                      }),
                                    ],
                                  ),
                                ),
                              )
                            },
                          ),
                          () => {
                            v(
                              !truthy(
                                call(global_value("Array"), "isArray", [
                                  prop(bundle, "observedCues"),
                                ]),
                              ),
                            )
                          },
                        ),
                        () => {
                          v(
                            same(
                              prop(prop(bundle, "observedCues"), "length"),
                              v(0),
                            ),
                          )
                        },
                      ),
                      () => {
                        v(
                          !truthy(
                            call(global_value("Array"), "isArray", [
                              prop(bundle, "estimates"),
                            ]),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !truthy(
                          call(global_value("Array"), "isArray", [
                            prop(bundle, "occlusions"),
                          ]),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(same(prop(prop(bundle, "occlusions"), "length"), v(0)))
                  },
                ),
                () => {
                  v(
                    !truthy(
                      call(global_value("Array"), "isArray", [
                        prop(bundle, "unknowns"),
                      ]),
                    ),
                  )
                },
              ),
              () => v(same(prop(prop(bundle, "unknowns"), "length"), v(0))),
            ),
            () => {
              v(
                !truthy(
                  call(global_value("Array"), "isArray", [
                    prop(bundle, "intendedConsumers"),
                  ]),
                ),
              )
            },
          ),
          () => v(same(prop(prop(bundle, "intendedConsumers"), "length"), v(0))),
        ),
      ) {
      return throw_value(
        make(prop(prop(api_bindings, "dependency_4"), "AdapterRejection"), [
          v("incomplete-reference-bundle"),
          v(
            "reference intake must separate cues, estimates, occlusions, unknowns, and consumers",
          ),
        ]),
      )
    }
    if truthy(
        fallback(
          fallback(
            fallback(
              fallback(
                fallback(v(!truthy(prop(bundle, "suppliedScale"))), () => {
                  v(
                    !truthy(
                      call(global_value("Number"), "isFinite", [
                        prop(prop(bundle, "suppliedScale"), "valueMm"),
                      ]),
                    ),
                  )
                }),
                () => {
                  v(
                    number(prop(prop(bundle, "suppliedScale"), "valueMm")) <=
                    0.0,
                  )
                },
              ),
              () => {
                v(
                  !same(
                    prop(prop(bundle, "suppliedScale"), "derivedFromPixels"),
                    v(false),
                  ),
                )
              },
            ),
            () => {
              v(
                !same(
                  opt(prop(plan, "scaleEvidence"), "derivedFromPixels"),
                  v(false),
                ),
              )
            },
          ),
          () => {
            v(
              !same(
                opt(prop(plan, "scaleEvidence"), "valueMm"),
                prop(prop(bundle, "suppliedScale"), "valueMm"),
              ),
            )
          },
        ),
      ) {
      return throw_value(
        make(prop(prop(api_bindings, "dependency_4"), "AdapterRejection"), [
          v("unqualified-image-scale"),
          v(
            "pixels cannot supply dimensions; explicit matching scale evidence is required",
          ),
        ]),
      )
    }
    let provenance : V = call(prop(plan, "referenceProvenance"), "find", [
      v(fn(item : V) -> V {
        return v(same(prop(item, "source"), prop(bundle, "imageRef")))
      }),
    ])
    if truthy(
        fallback(v(!truthy(provenance)), () => {
          v(!same(prop(provenance, "digest"), prop(bundle, "sourceDigest")))
        }),
      ) {
      return throw_value(
        make(prop(prop(api_bindings, "dependency_4"), "AdapterRejection"), [
          v("reference-provenance-mismatch"),
          v("reference bundle digest must match tracked provenance"),
        ]),
      )
    }
  }
  let ids : V = make(global_value("Set"), [])
  for component in entries(prop(plan, "components")) {
    if truthy(call(ids, "has", [prop(component, "id")])) {
      return throw_value(
        make(prop(prop(api_bindings, "dependency_4"), "AdapterRejection"), [
          v("duplicate-object"),
          v("component identities must be unique"),
        ]),
      )
    }
    call(ids, "add", [prop(component, "id")]) |> ignore
    if truthy(
        v(
          !truthy(
            call(sequence([v("box"), v("cylinder")]), "includes", [
              prop(component, "kind"),
            ]),
          ),
        ),
      ) {
      return throw_value(
        make(prop(prop(api_bindings, "dependency_4"), "AdapterRejection"), [
          v("unsupported-primitive"),
          v("only box and cylinder primitives are supported"),
        ]),
      )
    }
    if truthy(
        fallback(v(!truthy(prop(component, "position"))), () => {
          v(!truthy(prop(component, "materialId")))
        }),
      ) {
      return throw_value(
        make(prop(prop(api_bindings, "dependency_4"), "AdapterRejection"), [
          v("incomplete-component"),
          v("position and material are required"),
        ]),
      )
    }
  }
  return invoke(global_value("structuredClone"), [plan])
}

///|
fn verify_reference_inputs(plan : V, arg_1 : V) -> V {
  promise(() => {
    let workspace_root : V = default_value(arg_1, () => {
      prop(prop(api_bindings, "dependency_4"), "MOONSUITE_ROOT")
    })
    let bundle : V = prop(plan, "referenceBundle")
    if truthy(v(!truthy(bundle))) {
      return sequence([])
    }
    let relative : V = @host.checked(() => {
      call(prop(bundle, "imageRef"), "slice", [
        prop(v("moonsuite-input://"), "length"),
      ])
    })
    let input_root : V = @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_2"), "default"), "join", [
        workspace_root,
        v("inputs"),
      ])
    })
    let source_path : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_4"), "resolveScopedPath"), [
        input_root,
        call(prop(prop(api_bindings, "dependency_2"), "default"), "join", [
          input_root, relative,
        ]),
      ])
    })
    let bytes : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_0"), "readFile"), [source_path])
    })
    let actual : V = @host.checked(() => {
      v(
        "sha256:" +
        string(
          call(
            call(
              invoke(prop(prop(api_bindings, "dependency_1"), "createHash"), [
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
    if truthy(v(!same(actual, prop(bundle, "sourceDigest")))) {
      return @host.reject(
        make(prop(prop(api_bindings, "dependency_4"), "AdapterRejection"), [
          v("reference-byte-mismatch"),
          v("reference image digest changed"),
        ]),
      )
    }
    return sequence([
      obj([
        ("imageRef", prop(bundle, "imageRef")),
        ("sourceDigest", actual),
        ("byteLength", prop(bytes, "length")),
        ("observedCues", prop(bundle, "observedCues")),
        ("suppliedScale", prop(bundle, "suppliedScale")),
        ("estimates", prop(bundle, "estimates")),
        ("occlusions", prop(bundle, "occlusions")),
        ("unknowns", prop(bundle, "unknowns")),
        ("intendedConsumers", prop(bundle, "intendedConsumers")),
      ]),
    ])
  })
}

///|
fn operation_sequence(plan : V, output_root : V) -> V {
  let operations : V = sequence([
    obj([
      ("method", v("scene.create-model")),
      (
        "params",
        obj([
          ("name", prop(plan, "id")),
          ("units", prop(plan, "units")),
          ("coordinateFrame", prop(plan, "coordinateFrame")),
        ]),
      ),
    ]),
  ])
  for component in entries(prop(plan, "components")) {
    call(operations, "push", [
      obj([
        (
          "method",
          if truthy(v(same(prop(component, "kind"), v("box")))) {
            v("scene.create-box")
          } else {
            v("scene.create-cylinder")
          },
        ),
        (
          "params",
          if truthy(v(same(prop(component, "kind"), v("box")))) {
            obj([
              ("objectId", prop(component, "id")),
              ("widthMm", prop(prop(component, "dimensions"), "widthMm")),
              ("depthMm", prop(prop(component, "dimensions"), "depthMm")),
              ("heightMm", prop(prop(component, "dimensions"), "heightMm")),
            ])
          } else {
            obj([
              ("objectId", prop(component, "id")),
              ("radiusMm", prop(prop(component, "dimensions"), "radiusMm")),
              ("heightMm", prop(prop(component, "dimensions"), "heightMm")),
              ("sides", prop(prop(component, "dimensions"), "sides")),
            ])
          },
        ),
      ]),
    ])
    |> ignore
    call(operations, "push", [
      obj([
        ("method", v("scene.set-transform")),
        (
          "params",
          obj([
            ("objectId", prop(component, "id")),
            ("xMm", prop(prop(component, "position"), "xMm")),
            ("yMm", prop(prop(component, "position"), "yMm")),
            ("zMm", prop(prop(component, "position"), "zMm")),
          ]),
        ),
      ]),
    ])
    |> ignore
    call(operations, "push", [
      obj([
        ("method", v("scene.assign-material")),
        (
          "params",
          obj([
            ("objectId", prop(component, "id")),
            ("materialId", prop(component, "materialId")),
          ]),
        ),
      ]),
    ])
    |> ignore
  }
  call(operations, "push", [
    obj([("method", v("scene.validate")), ("params", obj([]))]),
  ])
  |> ignore
  for
    representation in entries(
      sequence([
        v("editable-source"),
        v("engineering"),
        v("presentation"),
        v("simulation"),
        v("manufacturing-candidate"),
      ]),
    ) {
    call(operations, "push", [
      obj([
        ("method", v("representation.export")),
        (
          "params",
          obj([
            ("representation", representation),
            (
              "outputPath",
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "join",
                [output_root, v(string(representation) + ".moonmold.json")],
              ),
            ),
          ]),
        ),
      ]),
    ])
    |> ignore
  }
  return operations
}

///|
fn report_identity(report : V) -> V {
  return obj([
    ("schema", prop(report, "schema")),
    ("procedureId", prop(report, "procedureId")),
    ("inputDigest", prop(prop(report, "input"), "digest")),
    ("finalSceneDigest", prop(prop(report, "output"), "finalSceneDigest")),
    ("accepted", prop(prop(report, "output"), "accepted")),
    ("representations", prop(prop(report, "output"), "representations")),
    ("portableContracts", prop(prop(report, "output"), "portableContracts")),
  ])
}

///|
let k_portable_representation : Ref[V] = Ref(undef())

///|
let k_portable_policy : Ref[V] = Ref(undef())

///|
fn write_exact_immutable(output_path : V, value : V) -> V {
  promise(() => {
    let bytes : V = @host.checked(() => {
      v(
        string(
          invoke(prop(prop(api_bindings, "dependency_4"), "canonicalJson"), [
            value,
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
                  invoke(prop(prop(api_bindings, "dependency_0"), "readFile"), [
                    output_path,
                    v("utf8"),
                  ]),
                  "catch",
                  [v(fn() -> V { return absent })],
                )
              })
              if truthy(v(!same(existing, bytes))) {
                return @host.reject(
                  make(
                    prop(prop(api_bindings, "dependency_4"), "AdapterRejection"),
                    [
                      v("immutable-portable-contract-conflict"),
                      v(
                        "existing portable contract differs from deterministic output",
                      ),
                    ],
                  ),
                )
              }
              undef()
            })
          }),
        ],
      )
      wait(() => pending_item)
    })
    |> ignore
    undef()
  })
}

///|
fn write_portable_contracts(arg_0 : V) -> V {
  promise(() => {
    let group_8584 : V = arg_0
    let plan : V = prop(group_8584, "plan")
    let operations : V = prop(group_8584, "operations")
    let receipts : V = prop(group_8584, "receipts")
    let output_root : V = prop(group_8584, "outputRoot")
    let workspace_root : V = prop(group_8584, "workspaceRoot")
    let exports : V = @host.checked(() => make(global_value("Map"), []))
    for element_8698 in entries(call(operations, "entries", [])) {
      let group_8698 : V = element_8698
      let index : V = opt(group_8698, "0")
      let operation : V = opt(group_8698, "1")
      let representation : V = opt(prop(operation, "params"), "representation")
      if truthy(representation) {
        @host.checked(() => {
          call(exports, "set", [
            representation,
            obj([
              (
                "digest",
                prop(
                  lookup(prop(lookup(receipts, index), "outputHashes"), v(0)),
                  "digest",
                ),
              ),
              (
                "payloadRef",
                call(
                  prop(
                    lookup(prop(lookup(receipts, index), "outputHashes"), v(0)),
                    "uri",
                  ),
                  "replace",
                  [v("moonsuite://"), v("")],
                ),
              ),
            ]),
          ])
        })
        |> ignore
      }
    }
    let summaries : V = sequence([])
    for
      representation in entries(
        sequence([
          v("editable-source"),
          v("engineering"),
          v("presentation"),
          v("simulation"),
          v("manufacturing-candidate"),
        ]),
      ) {
      let child : V = @host.checked(() => call(exports, "get", [representation]))
      let parent_representation : V = if truthy(
          v(same(representation, v("editable-source"))),
        ) {
        v("spatial-intent")
      } else if truthy(v(same(representation, v("engineering")))) {
        v("editable-source")
      } else {
        v("engineering")
      }
      let parent : V = @host.checked(() => {
        if truthy(v(same(representation, v("editable-source")))) {
          obj([
            (
              "digest",
              invoke(prop(prop(api_bindings, "dependency_4"), "digest"), [plan]),
            ),
          ])
        } else {
          call(exports, "get", [parent_representation])
        }
      })
      let policy : V = lookup(k_portable_policy.val, representation)
      let artifact_id : V = v(
        string(prop(plan, "id")) +
        ":" +
        string(lookup(k_portable_representation.val, representation)),
      )
      let parent_artifact_id : V = if truthy(
          v(same(representation, v("editable-source"))),
        ) {
        v(string(prop(plan, "id")) + ":spatial-intent")
      } else {
        v(
          string(prop(plan, "id")) +
          ":" +
          string(lookup(k_portable_representation.val, parent_representation)),
        )
      }
      let assumptions : V = @host.checked(() => {
        call(prop(plan, "unknowns"), "map", [
          v(fn(gap : V) -> V { return v("unverified: " + string(gap)) }),
        ])
      })
      let manifest : V = @host.checked(() => {
        obj([
          ("contract_id", v("moonmold.spatial-artifact.v1")),
          ("artifact_id", artifact_id),
          ("project_id", v("moonbook-" + string(prop(plan, "id")))),
          (
            "representation",
            lookup(k_portable_representation.val, representation),
          ),
          ("parent_artifact_ids", sequence([parent_artifact_id])),
          ("digest", prop(child, "digest")),
          ("payload_ref", prop(child, "payloadRef")),
          ("units", prop(plan, "units")),
          ("coordinate_system", v("cartesian")),
          (
            "up_axis",
            if truthy(
                call(prop(plan, "coordinateFrame"), "startsWith", [v("z-up")]),
              ) {
              v("z")
            } else {
              v("y")
            },
          ),
          (
            "handedness",
            if truthy(
                call(prop(plan, "coordinateFrame"), "endsWith", [
                  v("right-handed"),
                ]),
              ) {
              v("right")
            } else {
              v("unknown")
            },
          ),
          (
            "source_refs",
            call(prop(plan, "referenceProvenance"), "map", [
              v(fn(source : V) -> V {
                return v(
                  "books/" +
                  string(prop(plan, "id")) +
                  "/references/" +
                  string(prop(source, "referenceId")) +
                  ".json",
                )
              }),
            ]),
          ),
          ("backend_id", v("moonmold-mock-reference")),
          ("backend_version", v("0.1.0")),
          (
            "procedure_ref",
            v(
              "books/" +
              string(prop(plan, "id")) +
              "/procedures/parametric-building-from-explicit-spatial-intent-v1.json",
            ),
          ),
          (
            "authority_envelope_id",
            v("authority-moonmold-" + string(prop(plan, "id"))),
          ),
          ("assumptions", assumptions),
          ("unresolved_gaps", prop(plan, "unknowns")),
          (
            "validation_refs",
            sequence([
              v(
                "books/" +
                string(prop(plan, "id")) +
                "/evidence/" +
                string(representation) +
                "-validation.json",
              ),
            ]),
          ),
          ("intended_consumers", prop(policy, "consumers")),
          ("forbidden_consumers", prop(policy, "forbidden")),
          ("claim_ceiling", prop(policy, "claim")),
          ("recorded_at", prop(plan, "recordedAt")),
        ])
      })
      let transform : V = @host.checked(() => {
        obj([
          ("contract_id", v("moonmold.representation-transform.v1")),
          (
            "transform_id",
            v(
              "transform-" +
              string(prop(plan, "id")) +
              "-" +
              string(representation) +
              "-v1",
            ),
          ),
          ("parent_artifact_id", parent_artifact_id),
          ("parent_digest", prop(parent, "digest")),
          (
            "parent_representation",
            lookup(k_portable_representation.val, parent_representation),
          ),
          ("child_artifact_id", artifact_id),
          ("child_digest", prop(child, "digest")),
          (
            "child_representation",
            lookup(k_portable_representation.val, representation),
          ),
          ("lineage_relation", prop(policy, "lineage")),
          ("operation", prop(policy, "operation")),
          (
            "parameters_digest",
            invoke(prop(prop(api_bindings, "dependency_4"), "digest"), [
              obj([
                ("plan", prop(plan, "id")),
                ("representation", representation),
                (
                  "procedure",
                  v("parametric-building-from-explicit-spatial-intent-v1"),
                ),
              ]),
            ]),
          ),
          ("tool_id", v("moonmold-semantic-adapter")),
          ("tool_version", v("0.1.0")),
          ("authority_ref", v("authority-moonmold-" + string(prop(plan, "id")))),
          (
            "declared_losses",
            if truthy(v(same(representation, v("engineering")))) {
              sequence([])
            } else {
              representation_policy_losses(representation)
            },
          ),
          ("validation_refs", prop(manifest, "validation_refs")),
          ("recorded_at", prop(plan, "recordedAt")),
        ])
      })
      let envelope : V = obj([
        ("schema", v("moonmold-portable-ingestion-v1")),
        ("manifest", manifest),
        ("transform", transform),
      ])
      let portable_path : V = @host.checked(() => {
        call(prop(prop(api_bindings, "dependency_2"), "default"), "join", [
          output_root,
          v(string(representation) + ".portable.json"),
        ])
      })
      wait(() => write_exact_immutable(portable_path, envelope)) |> ignore
      @host.checked(() => {
        call(summaries, "push", [
          obj([
            ("representation", representation),
            ("artifact_id", artifact_id),
            ("digest", prop(child, "digest")),
            ("parent_digest", prop(parent, "digest")),
            ("lineage_relation", prop(policy, "lineage")),
            ("claim_ceiling", prop(policy, "claim")),
            (
              "path",
              v(
                "moonsuite://" +
                string(
                  call(
                    prop(prop(api_bindings, "dependency_2"), "default"),
                    "relative",
                    [workspace_root, portable_path],
                  ),
                ),
              ),
            ),
          ]),
        ])
      })
      |> ignore
    }
    return summaries
  })
}

///|
fn representation_policy_losses(representation : V) -> V {
  let variant_code = representation
  if same(variant_code, v("presentation")) {
    return sequence([
      v("engineering material fidelity"),
      v("collision fidelity"),
    ])
  } else if same(variant_code, v("simulation")) {
    return sequence([
      v("measured mass properties absent"),
      v("environment calibration absent"),
    ])
  } else if same(variant_code, v("manufacturing-candidate")) {
    return sequence([
      v("watertightness not independently measured"),
      v("fabrication tolerance unqualified"),
      v("material and process assumptions unresolved"),
    ])
  } else {
    return sequence([])
  }
  undef()
}

///|
fn run_building_experiment(arg_0 : V) -> V {
  promise(() => {
    let group_13367 : V = arg_0
    let input_path : V = prop(group_13367, "inputPath")
    let output_root : V = prop(group_13367, "outputRoot")
    let workspace_root : V = default_value(prop(group_13367, "workspaceRoot"), () => {
      call(prop(prop(api_bindings, "dependency_2"), "default"), "dirname", [
        output_root,
      ])
    })
    let reference_workspace_root : V = default_value(
      prop(group_13367, "referenceWorkspaceRoot"),
      () => prop(prop(api_bindings, "dependency_4"), "MOONSUITE_ROOT"),
    )
    let resolved_output : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_4"), "resolveScopedPath"), [
        workspace_root, output_root,
      ])
    })
    let plan : V = validate_building_plan(
      call(global_value("JSON"), "parse", [
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_0"), "readFile"), [
            input_path,
            v("utf8"),
          ])
        }),
      ]),
    )
    let verified_references : V = wait(() => {
      verify_reference_inputs(plan, reference_workspace_root)
    })
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_0"), "mkdir"), [
        resolved_output,
        obj([("recursive", v(true))]),
      ])
    })
    |> ignore
    let runtime : V = @host.checked(() => {
      make(prop(prop(api_bindings, "dependency_3"), "SemanticAdapterRuntime"), [])
    })
    let receipts : V = sequence([])
    let operations : V = @host.checked(() => {
      operation_sequence(plan, resolved_output)
    })
    for element_13942 in entries(call(operations, "entries", [])) {
      let group_13942 : V = element_13942
      let index : V = opt(group_13942, "0")
      let operation : V = opt(group_13942, "1")
      let envelope : V = merge([
        obj([
          ("projectId", v("moonbook-" + string(prop(plan, "id")))),
          ("sessionId", v("experiment-" + string(prop(plan, "id")))),
          ("modelId", prop(plan, "id")),
          (
            "requestId",
            v(
              string(prop(plan, "id")) +
              "-request-" +
              string(combine(index, v(1))),
            ),
          ),
          (
            "idempotencyKey",
            v(
              string(prop(plan, "id")) +
              "-operation-" +
              string(combine(index, v(1))),
            ),
          ),
          ("expectedParentDigest", prop(runtime, "sceneDigest")),
          ("workspaceRoot", workspace_root),
          ("deadlineMs", v(30000)),
          ("authority", v("workspace-mutation")),
        ]),
        operation,
        obj([]),
      ])
      call(receipts, "push", [wait(() => call(runtime, "execute", [envelope]))])
      |> ignore
    }
    let representation_receipt : V = v(fn(name : V) -> V {
      return call(receipts, "find", [
        v(fn(_receipt : V, index : V) -> V {
          return v(
            same(
              opt(prop(lookup(operations, index), "params"), "representation"),
              name,
            ),
          )
        }),
      ])
    })
    let engineering : V = @host.checked(() => {
      invoke(representation_receipt, [v("engineering")])
    })
    let presentation : V = @host.checked(() => {
      invoke(representation_receipt, [v("presentation")])
    })
    let simulation : V = @host.checked(() => {
      invoke(representation_receipt, [v("simulation")])
    })
    let manufacturing : V = @host.checked(() => {
      invoke(representation_receipt, [v("manufacturing-candidate")])
    })
    let report : V = @host.checked(() => {
      obj([
        ("schema", v("moonmold-experiment-report-v1")),
        (
          "procedureId",
          v("parametric-building-from-explicit-spatial-intent-v1"),
        ),
        (
          "input",
          obj([
            ("planId", prop(plan, "id")),
            (
              "digest",
              invoke(prop(prop(api_bindings, "dependency_4"), "digest"), [plan]),
            ),
            ("scaleEvidence", prop(plan, "scaleEvidence")),
            ("referenceProvenance", prop(plan, "referenceProvenance")),
            ("unknowns", prop(plan, "unknowns")),
            (
              "referenceBundle",
              coalesce(prop(plan, "referenceBundle"), () => absent),
            ),
            ("verifiedReferences", verified_references),
          ]),
        ),
        (
          "output",
          obj([
            ("finalSceneDigest", prop(runtime, "sceneDigest")),
            ("operationCount", prop(operations, "length")),
            (
              "accepted",
              call(receipts, "every", [
                v(fn(receipt : V) -> V {
                  return prop(prop(receipt, "validation"), "accepted")
                }),
              ]),
            ),
            (
              "representations",
              sequence([
                obj([
                  ("class", v("engineering")),
                  (
                    "digest",
                    prop(
                      lookup(prop(engineering, "outputHashes"), v(0)),
                      "digest",
                    ),
                  ),
                  ("relation", v("modeled-from")),
                  ("knownLosses", sequence([])),
                  ("claimCeiling", v("digital-engineering-candidate")),
                ]),
                obj([
                  ("class", v("presentation")),
                  (
                    "digest",
                    prop(
                      lookup(prop(presentation, "outputHashes"), v(0)),
                      "digest",
                    ),
                  ),
                  (
                    "parentDigest",
                    prop(
                      lookup(prop(engineering, "outputHashes"), v(0)),
                      "digest",
                    ),
                  ),
                  ("relation", v("styled-from")),
                  (
                    "knownLosses",
                    sequence([
                      v("engineering material fidelity"),
                      v("collision fidelity"),
                    ]),
                  ),
                  ("claimCeiling", v("presentation-only")),
                ]),
                obj([
                  ("class", v("simulation")),
                  (
                    "digest",
                    prop(
                      lookup(prop(simulation, "outputHashes"), v(0)),
                      "digest",
                    ),
                  ),
                  (
                    "parentDigest",
                    prop(
                      lookup(prop(engineering, "outputHashes"), v(0)),
                      "digest",
                    ),
                  ),
                  ("relation", v("physics-derived-from")),
                  (
                    "knownLosses",
                    sequence([
                      v("measured mass properties absent"),
                      v("environment calibration absent"),
                    ]),
                  ),
                  ("claimCeiling", v("simulation-input-candidate")),
                ]),
                obj([
                  ("class", v("manufacturing-candidate")),
                  (
                    "digest",
                    prop(
                      lookup(prop(manufacturing, "outputHashes"), v(0)),
                      "digest",
                    ),
                  ),
                  (
                    "parentDigest",
                    prop(
                      lookup(prop(engineering, "outputHashes"), v(0)),
                      "digest",
                    ),
                  ),
                  ("relation", v("manufacturing-derived-from")),
                  (
                    "knownLosses",
                    sequence([
                      v("watertightness not independently measured"),
                      v("fabrication tolerance unqualified"),
                      v("material and process assumptions unresolved"),
                    ]),
                  ),
                  ("claimCeiling", v("analysis-only-no-machine-authority")),
                ]),
              ]),
            ),
          ]),
        ),
        (
          "quality",
          obj([
            ("explicitUnits", prop(plan, "units")),
            ("explicitCoordinateFrame", prop(plan, "coordinateFrame")),
            ("uniqueObjectIdentity", v(true)),
            ("deterministicProcedure", v(true)),
            ("visualAndEngineeringReviewSeparated", v(true)),
            ("physicalReadinessClaimed", v(false)),
            ("unresolvedUnknownCount", prop(prop(plan, "unknowns"), "length")),
          ]),
        ),
        ("receipts", receipts),
      ])
    })
    put(
      prop(report, "output"),
      "portableContracts",
      wait(() => {
        write_portable_contracts(
          obj([
            ("plan", plan),
            ("operations", operations),
            ("receipts", receipts),
            ("outputRoot", resolved_output),
            ("workspaceRoot", workspace_root),
          ]),
        )
      }),
    )
    |> ignore
    let report_path : V = @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_2"), "default"), "join", [
        resolved_output,
        v("experiment-report.json"),
      ])
    })
    let mut persisted : V = report
    ({
      let pending_item = call(
        invoke(prop(prop(api_bindings, "dependency_0"), "writeFile"), [
          report_path,
          v(
            string(
              invoke(
                prop(prop(api_bindings, "dependency_4"), "canonicalJson"),
                [report],
              ),
            ) +
            "\n",
          ),
          obj([("encoding", v("utf8")), ("flag", v("wx"))]),
        ]),
        "catch",
        [
          v(fn(error_value : V) -> V {
            promise(() => {
              if truthy(v(!same(prop(error_value, "code"), v("EEXIST")))) {
                return @host.reject(error_value)
              }
              let existing : V = call(global_value("JSON"), "parse", [
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_0"), "readFile"), [
                    report_path,
                    v("utf8"),
                  ])
                }),
              ])
              if truthy(
                  @host.checked(() => {
                    v(
                      !same(
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_4"),
                            "canonicalJson",
                          ),
                          [report_identity(existing)],
                        ),
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_4"),
                            "canonicalJson",
                          ),
                          [report_identity(report)],
                        ),
                      ),
                    )
                  }),
                ) {
                return @host.reject(
                  make(
                    prop(prop(api_bindings, "dependency_4"), "AdapterRejection"),
                    [
                      v("immutable-report-conflict"),
                      v(
                        "existing experiment report belongs to different semantic evidence",
                      ),
                    ],
                  ),
                )
              }
              @host.checked(() => {
                persisted = existing
                persisted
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
    return persisted
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  k_portable_representation.val = obj([
    ("spatial-intent", v("spatial-intent")),
    ("editable-source", v("editable-authoring-model")),
    ("engineering", v("engineering-model")),
    ("presentation", v("visual-styled-model")),
    ("simulation", v("simulation-model")),
    ("manufacturing-candidate", v("manufacturing-candidate")),
  ])
  k_portable_policy.val = obj([
    (
      "editable-source",
      obj([
        ("lineage", v("modeled-from")),
        ("operation", v("compile-editable-authoring-model")),
        ("consumers", sequence([v("moonmold"), v("moondesk")])),
        (
          "forbidden",
          sequence([v("moonrobo"), v("moonmoon"), v("fabrication")]),
        ),
        ("claim", v("digital-artifact")),
      ]),
    ),
    (
      "engineering",
      obj([
        ("lineage", v("modeled-from")),
        ("operation", v("derive-engineering-model")),
        ("consumers", sequence([v("moonrobo")])),
        ("forbidden", sequence([v("moontown-presentation"), v("fabrication")])),
        ("claim", v("digital-artifact")),
      ]),
    ),
    (
      "presentation",
      obj([
        ("lineage", v("styled-from")),
        ("operation", v("derive-presentation-model")),
        ("consumers", sequence([v("moontown"), v("moondesk")])),
        (
          "forbidden",
          sequence([v("moonrobo"), v("moonmoon"), v("fabrication")]),
        ),
        ("claim", v("digital-artifact")),
      ]),
    ),
    (
      "simulation",
      obj([
        ("lineage", v("physics-derived-from")),
        ("operation", v("derive-simulation-model")),
        ("consumers", sequence([v("moonmoon")])),
        ("forbidden", sequence([v("moonrobo-engineering"), v("fabrication")])),
        ("claim", v("digital-artifact")),
      ]),
    ),
    (
      "manufacturing-candidate",
      obj([
        ("lineage", v("manufacturing-derived-from")),
        ("operation", v("prepare-manufacturing-candidate")),
        ("consumers", sequence([v("manufacturing-review")])),
        (
          "forbidden",
          sequence([
            v("moontown"),
            v("moonrobo"),
            v("moonmoon"),
            v("fabrication-execution"),
          ]),
        ),
        ("claim", v("digital-artifact")),
      ]),
    ),
  ])
  obj([
    ("validateBuildingPlan", v(validate_building_plan)),
    ("verifyReferenceInputs", v(verify_reference_inputs)),
    ("runBuildingExperiment", v(run_building_experiment)),
  ])
}
