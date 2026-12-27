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
  spread,
  fallback,
  then_value,
  default_value,
  optional_method,
  wait,
  promise,
  scalar,
  throw_value,
  wrap_async,
  fallthrough,
}

///|
let api_bindings : V = obj([])

///|
let run : Ref[V] = Ref(undef())

///|
let root : Ref[V] = Ref(undef())

///|
let binary : Ref[V] = Ref(undef())

///|
let equal : Ref[V] = Ref(undef())

///|
let relative : Ref[V] = Ref(undef())

///|
fn material_color(name : V) -> V {
  let bytes : V = call(
    call(
      invoke(prop(prop(api_bindings, "dependency_1"), "createHash"), [
        v("sha256"),
      ]),
      "update",
      [name],
    ),
    "digest",
    [],
  )
  return call(sequence([v(0), v(1), v(2)]), "reduce", [
    v(fn(rgb : V, i : V) -> V {
      return combine(
        combine(v(number(rgb) * 256.0), v(64)),
        call(global_value("Math"), "floor", [v(number(lookup(bytes, i)) * 0.64)]),
      )
    }),
    v(0),
  ])
}

///|
fn compile_native_scene(input : V) -> V {
  invoke(prop(prop(api_bindings, "dependency_7"), "validateNativeMetadata"), [
    input,
  ])
  |> ignore
  let plan : V = invoke(
    prop(prop(api_bindings, "dependency_6"), "validateBuildingPlan"),
    [input],
  )
  let group_1493 : V = plan
  let _reference_bundle : V = prop(group_1493, "referenceBundle")
  let scale_evidence : V = prop(group_1493, "scaleEvidence")
  let body : V = without(group_1493, ["referenceBundle", "scaleEvidence"])
  let group_1551 : V = scale_evidence
  let derived_from_pixels : V = prop(group_1551, "derivedFromPixels")
  let scale : V = without(group_1551, ["derivedFromPixels"])
  if truthy(
      then_value(v(!same(derived_from_pixels, undef())), () => {
        v(!same(derived_from_pixels, v(false)))
      }),
    ) {
    invoke(prop(prop(api_bindings, "dependency_7"), "reject"), [
      v("invalid-plan"),
      v("Declared units and provenance required"),
    ])
    |> ignore
  }
  invoke(prop(prop(api_bindings, "dependency_7"), "validatePrimitivePlan"), [
    merge([
      obj([]),
      body,
      obj([("scaleEvidence", scale), ("referenceProvenance", sequence([]))]),
    ]),
  ])
  |> ignore
  return obj([
    ("schema", v("vectie.moonmold.native-scene.v1")),
    ("units", v("mm")),
    ("coordinate_frame", v("z-up-right-handed")),
    (
      "objects",
      call(prop(plan, "components"), "map", [
        v(fn(c : V) -> V {
          let group_1983 : V = prop(c, "dimensions")
          let width_mm : V = prop(group_1983, "widthMm")
          let depth_mm : V = prop(group_1983, "depthMm")
          let height_mm : V = prop(group_1983, "heightMm")
          let radius_mm : V = prop(group_1983, "radiusMm")
          let sides : V = prop(group_1983, "sides")
          let group_2053 : V = prop(c, "position")
          let x_mm : V = prop(group_2053, "xMm")
          let y_mm : V = prop(group_2053, "yMm")
          let z_mm : V = prop(group_2053, "zMm")
          let box : V = v(same(prop(c, "kind"), v("box")))
          return obj([
            ("id", prop(c, "id")),
            ("material", prop(c, "materialId")),
            ("rgb", material_color(prop(c, "materialId"))),
            ("presentation_only", v(false)),
            (
              "shape",
              sequence([
                v("Move"),
                obj([
                  (
                    "x",
                    v(
                      number(x_mm) -
                      number(
                        if truthy(box) {
                          v(number(width_mm) / 2.0)
                        } else {
                          v(0)
                        },
                      ),
                    ),
                  ),
                  (
                    "y",
                    v(
                      number(y_mm) -
                      number(
                        if truthy(box) {
                          v(number(depth_mm) / 2.0)
                        } else {
                          v(0)
                        },
                      ),
                    ),
                  ),
                  ("z", v(number(z_mm) - number(height_mm) / 2.0)),
                ]),
                if truthy(box) {
                  sequence([v("Box"), width_mm, depth_mm, height_mm])
                } else {
                  sequence([
                    v("Cylinder"),
                    v(number(radius_mm) * 2.0),
                    v(number(radius_mm) * 2.0),
                    height_mm,
                    sides,
                  ])
                },
              ]),
            ),
          ])
        }),
      ]),
    ),
    (
      "views",
      sequence([
        obj([
          ("name", v("render")),
          ("width", v(640)),
          ("height", v(480)),
          ("eye", obj([("x", v(1.2)), ("y", v(-1.5)), ("z", v(0.9))])),
          ("up", obj([("x", v(0)), ("y", v(0)), ("z", v(1))])),
          ("hide", sequence([])),
        ]),
      ]),
    ),
  ])
}

///|
fn identities(base : V, plan : V, scene : V) -> V {
  promise(() => {
    let report : V = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_8"), "bytesAt"), [
          base,
          v("scene-manifest.json"),
        ])
      }),
    ])
    if truthy(
        {
          let condition = {
            let condition = fallback(
              fallback(
                fallback(
                  fallback(
                    fallback(
                      fallback(
                        fallback(
                          v(
                            !same(
                              prop(report, "schema"),
                              v("vectie.moonmold.native-scene.report.v1"),
                            ),
                          ),
                          () => {
                            v(!same(prop(report, "physical_effects"), v(false)))
                          },
                        ),
                        () => {
                          v(
                            !same(
                              prop(report, "construction_release"),
                              v(false),
                            ),
                          )
                        },
                      ),
                      () => {
                        v(!same(prop(report, "simulation_evidence"), v(false)))
                      },
                    ),
                    () => v(!same(prop(report, "units"), v("mm"))),
                  ),
                  () => {
                    v(
                      !same(
                        prop(report, "coordinate_frame"),
                        v("z-up-right-handed"),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !truthy(
                      invoke(equal.val, [
                        optional_method(prop(report, "objects"), "map", [
                          v(fn(o : V) -> V { return prop(o, "id") }),
                        ]),
                        call(prop(plan, "components"), "map", [
                          v(fn(c : V) -> V { return prop(c, "id") }),
                        ]),
                      ]),
                    ),
                  )
                },
              ),
              () => {
                call(prop(report, "objects"), "some", [
                  v(fn(o : V) -> V {
                    return fallback(
                      fallback(
                        fallback(
                          fallback(
                            v(!same(prop(o, "presentation_only"), v(false))),
                            () => {
                              v(!truthy(v(number(prop(o, "volume_mm3")) > 0.0)))
                            },
                          ),
                          () => {
                            v(
                              !same(
                                opt(prop(o, "topology"), "boundary_edges"),
                                v(0),
                              ),
                            )
                          },
                        ),
                        () => {
                          v(
                            !same(
                              prop(prop(o, "topology"), "nonmanifold_edges"),
                              v(0),
                            ),
                          )
                        },
                      ),
                      () => {
                        v(
                          !same(
                            prop(prop(o, "topology"), "orientation_errors"),
                            v(0),
                          ),
                        )
                      },
                    )
                  }),
                ])
              },
            )
            if truthy(condition) {
              condition
            } else {
              v(
                !truthy(
                  invoke(equal.val, [
                    call(global_value("JSON"), "parse", [
                      wait(() => {
                        invoke(
                          prop(prop(api_bindings, "dependency_8"), "bytesAt"),
                          [base, v("model.scene.json")],
                        )
                      }),
                    ]),
                    scene,
                  ]),
                ),
              )
            }
          }
          if truthy(condition) {
            condition
          } else {
            v(
              !truthy(
                invoke(equal.val, [
                  call(global_value("JSON"), "parse", [
                    wait(() => {
                      invoke(
                        prop(prop(api_bindings, "dependency_8"), "bytesAt"),
                        [base, v("input-plan.json")],
                      )
                    }),
                  ]),
                  plan,
                ]),
              ),
            )
          }
        },
      ) {
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_7"), "reject"), [
          v("invalid-native-evidence"),
          v("Native scene does not match its building plan"),
        ])
      })
      |> ignore
    }
    let names : V = @host.checked(() => {
      sequence(
        spread([
          sequence([v("model.3mf")]),
          sequence([v("model.glb")]),
          sequence([v("model.stl")]),
          sequence([v("render.png")]),
          v(
            call(global_value("Array"), "from", [
              call(prop(plan, "components"), "map", [
                v(fn(__value : V, i : V) -> V {
                  return combine(combine(v("part-"), i), v(".stl"))
                }),
              ]),
            ]),
          ),
        ]).cast(),
      )
    })
    if truthy(
        @host.checked(() => {
          v(
            !truthy(
              invoke(equal.val, [
                call(
                  call(prop(report, "files"), "map", [
                    v(fn(f : V) -> V { return prop(f, "name") }),
                  ]),
                  "sort",
                  [],
                ),
                call(call(names, "slice", []), "sort", []),
              ]),
            ),
          )
        }),
      ) {
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_7"), "reject"), [
          v("invalid-native-evidence"),
          v("Incomplete native output inventory"),
        ])
      })
      |> ignore
    }
    let outputs : V = obj([])
    for
      name in entries(
        sequence(
          spread([
            v(call(global_value("Array"), "from", [names])),
            sequence([v("model.scene.json")]),
            sequence([v("scene-manifest.json")]),
            sequence([v("input-plan.json")]),
          ]).cast(),
        ),
      ) {
      let bytes : V = wait(() => {
        invoke(prop(prop(api_bindings, "dependency_8"), "bytesAt"), [base, name])
      })
      let row : V = @host.checked(() => {
        call(prop(report, "files"), "find", [
          v(fn(f : V) -> V { return v(same(prop(f, "name"), name)) }),
        ])
      })
      if truthy(
          @host.checked(() => {
            fallback(
              fallback(
                fallback(
                  fallback(
                    fallback(v(scalar(bytes, "length") < 64.0), () => {
                      then_value(row, () => {
                        v(!same(prop(row, "bytes"), prop(bytes, "length")))
                      })
                    }),
                    () => {
                      then_value(call(name, "endsWith", [v(".stl")]), () => {
                        fallback(v(scalar(bytes, "length") < 134.0), () => {
                          v(
                            !same(
                              combine(
                                v(
                                  number(call(bytes, "readUInt32LE", [v(80)])) *
                                  50.0,
                                ),
                                v(84),
                              ),
                              prop(bytes, "length"),
                            ),
                          )
                        })
                      })
                    },
                  ),
                  () => {
                    then_value(v(same(name, v("model.glb"))), () => {
                      fallback(
                        fallback(
                          v(
                            !same(
                              call(bytes, "readUInt32LE", [v(0)]),
                              v(1179937895.0),
                            ),
                          ),
                          () => {
                            v(!same(call(bytes, "readUInt32LE", [v(4)]), v(2)))
                          },
                        ),
                        () => {
                          v(
                            !same(
                              call(bytes, "readUInt32LE", [v(8)]),
                              prop(bytes, "length"),
                            ),
                          )
                        },
                      )
                    })
                  },
                ),
                () => {
                  then_value(v(same(name, v("model.3mf"))), () => {
                    v(!same(call(bytes, "readUInt32LE", [v(0)]), v(67324752)))
                  })
                },
              ),
              () => {
                then_value(v(same(name, v("render.png"))), () => {
                  fallback(
                    fallback(
                      v(
                        !same(
                          call(bytes, "readUInt32BE", [v(0)]),
                          v(2303741511.0),
                        ),
                      ),
                      () => {
                        v(!same(call(bytes, "readUInt32BE", [v(16)]), v(640)))
                      },
                    ),
                    () => v(!same(call(bytes, "readUInt32BE", [v(20)]), v(480))),
                  )
                })
              },
            )
          }),
        ) {
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "reject"), [
            v("invalid-native-evidence"),
            combine(v("Invalid native output "), name),
          ])
        })
        |> ignore
      }
      @host.checked(() => {
        put(
          outputs,
          string(name),
          obj([
            ("size", prop(bytes, "length")),
            (
              "digest",
              invoke(prop(prop(api_bindings, "dependency_8"), "hash"), [bytes]),
            ),
          ]),
        )
      })
      |> ignore
    }
    return @host.checked(() => {
      obj([
        (
          "boundsMeters",
          call(global_value("Object"), "fromEntries", [
            call(sequence([v("min"), v("max")]), "map", [
              v(fn(k : V) -> V {
                return sequence([
                  k,
                  call(lookup(prop(report, "bounds_mm"), k), "map", [
                    v(fn(n : V) -> V { return v(number(n) / 1000.0) }),
                  ]),
                ])
              }),
            ]),
          ]),
        ),
        ("outputs", outputs),
      ])
    })
  })
}

///|
fn export_scene(
  job : V,
  scene : V,
  timeout_ms : V,
  signal : V,
  review? : V,
) -> V {
  promise(() => {
    let target : V = @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
        job,
        v("delivery"),
      ])
    })
    let file : V = @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
        job,
        v("scene.json"),
      ])
    })
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
        file,
        combine(
          invoke(prop(prop(api_bindings, "dependency_9"), "canonicalJson"), [
            scene,
          ]),
          v("\n"),
        ),
        obj([("flag", v("wx"))]),
      ])
    })
    |> ignore
    let attempted = wrap_async(() => {
      if review is Some(meta) {
        let info = wait(() => build_revision(job, timeout_ms, signal))
        @host.checked(() => merge([meta, info])) |> ignore
        return target
      }
      wait(() => {
        invoke(run.val, [
          v("moon"),
          sequence([
            v("run"),
            v("--target"),
            v("native"),
            v("--release"),
            v("cmd/native_cad"),
            v("--"),
            v("scene"),
            file,
            target,
          ]),
          obj([
            ("cwd", root.val),
            ("timeout", timeout_ms),
            ("signal", signal),
            ("maxBuffer", v(65536)),
          ]),
        ])
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let error_value = thrown
        if truthy(opt(signal, "aborted")) {
          @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_7"), "reject"), [
              v("cancelled"),
              v("Native CAD cancelled"),
            ])
          })
          |> ignore
        }
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "reject"), [
            if truthy(prop(error_value, "killed")) {
              v("deadline-exceeded")
            } else {
              v("native-cad-failed")
            },
            fallback(opt(error_value, "diagnostic"), () => {
              v("Check scene fields, solid geometry and camera limits.")
            }),
          ])
        })
        |> ignore
      }
    }
    return target
  })
}

///|
fn run_native_building(arg_0 : V) -> V {
  promise(() => {
    let group_5486 : V = arg_0
    let workspace_root : V = default_value(prop(group_5486, "workspaceRoot"), () => {
      prop(prop(api_bindings, "dependency_9"), "MOONSUITE_ROOT")
    })
    let input_path : V = prop(group_5486, "inputPath")
    let output_root : V = prop(group_5486, "outputRoot")
    let timeout_ms : V = default_value(prop(group_5486, "timeoutMs"), () => {
      v(120000)
    })
    let signal : V = prop(group_5486, "signal")
    let verify_only : V = default_value(prop(group_5486, "verifyOnly"), () => {
      v(false)
    })
    if truthy(
        @host.checked(() => {
          fallback(
            fallback(
              v(
                !truthy(
                  call(global_value("Number"), "isSafeInteger", [timeout_ms]),
                ),
              ),
              () => v(number(timeout_ms) < 1.0),
            ),
            () => v(number(timeout_ms) > 300000.0),
          )
        }),
      ) {
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_7"), "reject"), [
          v("invalid-deadline"),
          v("Native CAD deadline must be 1..300000ms"),
        ])
      })
      |> ignore
    }
    let input : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_8"), "scoped"), [
        workspace_root,
        invoke(relative.val, [workspace_root, input_path]),
      ])
    })
    let out_value : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_8"), "scoped"), [
        workspace_root,
        invoke(relative.val, [workspace_root, output_root]),
      ])
    })
    if truthy(
        v(
          number(
            prop(
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_2"), "stat"), [input])
              }),
              "size",
            ),
          ) >
          4000000.0,
        ),
      ) {
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_7"), "reject"), [
          v("invalid-plan"),
          v("Oversize building plan"),
        ])
      })
      |> ignore
    }
    let plan : V = call(global_value("JSON"), "parse", [
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
          input,
          v("utf8"),
        ])
      }),
    ])
    let scene : V = @host.checked(() => compile_native_scene(plan))
    if truthy(prop(plan, "referenceBundle")) {
      let ref_value : V = @host.checked(() => {
        call(prop(prop(plan, "referenceBundle"), "imageRef"), "slice", [
          prop(v("moonsuite-input://"), "length"),
        ])
      })
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_8"), "scoped"), [
          workspace_root,
          combine(v("inputs/"), ref_value),
        ])
      })
      |> ignore
    }
    let verified_references : V = wait(() => {
      invoke(
        prop(prop(api_bindings, "dependency_6"), "verifyReferenceInputs"),
        [plan, workspace_root],
      )
    })
    let input_digest : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_9"), "digest"), [plan])
    })
    let base : V = obj([
      ("schema", v("moonmold-native-building-evidence-v1")),
      ("evidenceClass", v("native-cad")),
      ("planId", prop(plan, "id")),
      ("inputDigest", input_digest),
      ("objectCount", prop(prop(plan, "components"), "length")),
      ("accepted", v(true)),
      ("outcome", v("applied")),
      ("authority", v("workspace-digital-modeling-only")),
      ("unrestrictedScripts", v(false)),
      ("physicalEffects", v(false)),
      ("manufacturingAuthority", v(false)),
      ("simulationEvidence", v(false)),
      ("blenderEvidence", v(false)),
      ("verifiedReferences", verified_references),
    ])
    let prior : V = wait(() => {
      call(
        invoke(prop(prop(api_bindings, "dependency_2"), "readdir"), [out_value]),
        "catch",
        [
          v(fn(e : V) -> V {
            if truthy(v(same(prop(e, "code"), v("ENOENT")))) {
              return sequence([])
            }
            return throw_value(e)
          }),
        ],
      )
    })
    if truthy(prop(prior, "length")) {
      if truthy(
          @host.checked(() => {
            v(!truthy(call(prior, "includes", [v("native-evidence.json")])))
          }),
        ) {
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "reject"), [
            v("immutable-output-conflict"),
            v("Output directory is occupied"),
          ])
        })
        |> ignore
      }
      let evidence : V = call(global_value("JSON"), "parse", [
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "bytesAt"), [
            out_value,
            v("native-evidence.json"),
          ])
        }),
      ])
      if truthy(v(!same(prop(evidence, "inputDigest"), input_digest))) {
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "reject"), [
            v("immutable-output-conflict"),
            v("Building plan changed"),
          ])
        })
        |> ignore
      }
      let verified : V = wait(() => identities(out_value, plan, scene))
      if truthy(
          @host.checked(() => {
            fallback(
              v(
                !truthy(
                  invoke(equal.val, [
                    evidence,
                    merge([
                      obj([]),
                      base,
                      obj([]),
                      verified,
                      obj([
                        ("executableDigest", prop(evidence, "executableDigest")),
                      ]),
                    ]),
                  ]),
                ),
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
                      [prop(evidence, "executableDigest")],
                    ),
                  ),
                )
              },
            )
          }),
        ) {
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "reject"), [
            v("artifact-conflict"),
            v("A retained native artifact changed"),
          ])
        })
        |> ignore
      }
      return merge([
        obj([]),
        evidence,
        obj([("outcome", v("idempotent-no-op"))]),
      ])
    }
    if truthy(verify_only) {
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_7"), "reject"), [
          v("artifact-conflict"),
          v("Missing native evidence"),
        ])
      })
      |> ignore
    }
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
        call(prop(prop(api_bindings, "dependency_3"), "default"), "dirname", [
          out_value,
        ]),
        obj([("recursive", v(true))]),
      ])
    })
    |> ignore
    let job : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
          call(prop(prop(api_bindings, "dependency_3"), "default"), "dirname", [
            out_value,
          ]),
          v(".moonmold-scene-"),
        ]),
      ])
    })
    let attempted = wrap_async(() => {
      let target : V = wait(() => export_scene(job, scene, timeout_ms, signal))
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_8"), "immutable"), [
          target,
          v("input-plan.json"),
          plan,
          v(true),
        ])
      })
      |> ignore
      let evidence : V = merge([
        obj([]),
        base,
        obj([]),
        wait(() => identities(target, plan, scene)),
        obj([
          (
            "executableDigest",
            {
              let arguments : FixedArray[V] = [
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [
                    binary.val,
                  ])
                }),
              ]
              @host.checked(() => {
                invoke(
                  prop(prop(api_bindings, "dependency_8"), "hash"),
                  arguments,
                )
              })
            },
          ),
        ]),
      ])
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_8"), "immutable"), [
          target,
          v("native-evidence.json"),
          evidence,
          v(true),
        ])
      })
      |> ignore
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "rename"), [
          target, out_value,
        ])
      })
      |> ignore
      return evidence
    })
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
        job,
        obj([("recursive", v(true)), ("force", v(true))]),
      ])
    })
    |> ignore
    match attempted {
      Ok(value) => return value
      Err(thrown) => return @host.reject(thrown)
    }
  })
}

///|
fn native_design_review(workspace : V, source : V, signal : V) -> V {
  promise(() => {
    let building : V = v(
      same(opt(source, "schema"), v("moonmold-building-plan-v1")),
    )
    if truthy(
        then_value(v(!truthy(building)), () => {
          v(
            !same(opt(source, "schema"), v("vectie.moonmold.native-scene.v1")) &&
            !same(opt(source, "schema"), v("vectie.moonmold.native-scene.v2")) &&
            !same(opt(source, "schema"), v("vectie.moonmold.native-scene.v3")),
          )
        }),
      ) {
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_7"), "reject"), [
          v("invalid-design"),
          v("Open a building plan or native scene."),
        ])
      })
      |> ignore
    }
    let meta = obj([])
    let job : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
          workspace,
          v(".moonmold-design-"),
        ]),
      ])
    })
    let target : V = @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
        job,
        v("delivery"),
      ])
    })
    let attempted = wrap_async(() => {
      if truthy(building) {
        let input_path : V = @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_3"), "default"), "join", [
            job,
            v("plan.json"),
          ])
        })
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
            input_path,
            call(global_value("JSON"), "stringify", [source]),
            obj([("flag", v("wx"))]),
          ])
        })
        |> ignore
        wait(() => {
          run_native_building(
            obj([
              ("workspaceRoot", workspace),
              ("inputPath", input_path),
              ("outputRoot", target),
              ("signal", signal),
            ]),
          )
        })
        |> ignore
      } else {
        wait(() => export_scene(job, source, v(120000), signal, review=meta))
        |> ignore
      }
      let report : V = call(global_value("JSON"), "parse", [
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "bytesAt"), [
            target,
            v("scene-manifest.json"),
          ])
        }),
      ])
      if truthy(
          fallback(
            fallback(
              fallback(
                fallback(
                  v(
                    !same(
                      prop(report, "schema"),
                      v("vectie.moonmold.native-scene.report.v1"),
                    ),
                  ),
                  () => v(!same(prop(report, "physical_effects"), v(false))),
                ),
                () => v(!same(prop(report, "construction_release"), v(false))),
              ),
              () => v(!same(prop(report, "simulation_evidence"), v(false))),
            ),
            () => v(!same(prop(report, "units"), v("mm"))),
          ),
        ) {
        @host.checked(() => {
          invoke(prop(prop(api_bindings, "dependency_7"), "reject"), [
            v("invalid-native-evidence"),
            v("Invalid digital review manifest."),
          ])
        })
        |> ignore
      }
      let names : V = @host.checked(() => {
        sequence(
          spread([
            sequence([v("model.scene.json")]),
            sequence([v("scene-manifest.json")]),
            v(
              call(global_value("Array"), "from", [
                call(prop(report, "files"), "map", [
                  v(fn(row : V) -> V { return prop(row, "name") }),
                ]),
              ]),
            ),
            v(
              call(global_value("Array"), "from", [
                if truthy(building) {
                  sequence([v("input-plan.json"), v("native-evidence.json")])
                } else {
                  sequence([])
                },
              ]),
            ),
          ]).cast(),
        )
      })
      let files : V = obj([])
      let mut remaining : V = v(32.0 * 1024.0 * 1024.0)
      for name in entries(names) {
        let file : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_8"), "scoped"), [
            target, name,
          ])
        })
        ({
          remaining = v(
            number(remaining) -
            number(
              prop(
                wait(() => {
                  invoke(prop(prop(api_bindings, "dependency_2"), "stat"), [
                    file,
                  ])
                }),
                "size",
              ),
            ),
          )
          remaining
        })
        |> ignore
        if truthy(v(number(remaining) < 0.0)) {
          @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_7"), "reject"), [
              v("review-limit"),
              v(
                "Native review exceeds 32 MiB. Use a smaller assembly or the native CLI.",
              ),
            ])
          })
          |> ignore
        }
        let bytes : V = wait(() => {
          invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [file])
        })
        @host.checked(() => {
          put(
            files,
            string(name),
            obj([
              (
                "digest",
                invoke(prop(prop(api_bindings, "dependency_8"), "hash"), [bytes]),
              ),
              ("data", call(bytes, "toString", [v("base64")])),
            ]),
          )
        })
        |> ignore
      }
      return obj([
        ("schema", v("moonmold.native-design-review.v1")),
        (
          "executable_digest",
          if truthy(building) {
            wait(() => executable_digest())
          } else {
            prop(meta, "digest")
          },
        ),
        ("compiler", prop(meta, "counts")),
        (
          "input_digest",
          @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_9"), "digest"), [source])
          }),
        ),
        ("files", files),
        ("physical_authority", v(false)),
      ])
    })
    let recovered = wrap_async(() => {
      match attempted {
        Ok(value) => return value
        Err(thrown) => {
          let error_value = thrown
          if truthy(
              fallback(v(same(opt(error_value, "code"), v("ENOENT"))), () => {
                v(same(opt(error_value, "code"), v("EACCES")))
              }),
            ) {
            @host.checked(() => {
              invoke(prop(prop(api_bindings, "dependency_7"), "reject"), [
                v("unavailable-input"),
                v("Check the local workspace and referenced inputs."),
              ])
            })
            |> ignore
          }
          return @host.reject(error_value)
        }
      }
    })
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
        job,
        obj([("recursive", v(true)), ("force", v(true))]),
      ])
    })
    |> ignore
    match recovered {
      Ok(value) => return value
      Err(reason) => return @host.reject(reason)
    }
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  run.val = invoke(prop(prop(api_bindings, "dependency_5"), "promisify"), [
    prop(prop(api_bindings, "dependency_0"), "execFile"),
  ])
  root.val = invoke(prop(prop(api_bindings, "dependency_4"), "fileURLToPath"), [
    make(global_value("URL"), [
      v("../"),
      prop(prop(api_bindings, "meta"), "url"),
    ]),
  ])
  binary.val = call(
    prop(prop(api_bindings, "dependency_3"), "default"),
    "join",
    [root.val, v("_build/native/release/build/cmd/native_cad/native_cad.exe")],
  )
  equal.val = v(fn(a : V, b : V) -> V {
    return v(
      same(
        invoke(prop(prop(api_bindings, "dependency_9"), "canonicalJson"), [a]),
        invoke(prop(prop(api_bindings, "dependency_9"), "canonicalJson"), [b]),
      ),
    )
  })
  relative.val = v(fn(workspace : V, file : V) -> V {
    return call(
      prop(prop(api_bindings, "dependency_3"), "default"),
      "relative",
      [
        workspace,
        call(prop(prop(api_bindings, "dependency_3"), "default"), "resolve", [
          workspace, file,
        ]),
      ],
    )
  })
  obj([
    ("compileNativeScene", v(compile_native_scene)),
    ("runNativeBuilding", v(run_native_building)),
    ("nativeDesignReview", v(native_design_review)),
  ])
}
