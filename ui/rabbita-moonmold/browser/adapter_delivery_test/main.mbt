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
  spread,
  coalesce,
  then_value,
  default_value,
  wait,
  promise,
  scalar,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let sha : Ref[V] = Ref(undef())

///|
let op : Ref[V] = Ref(undef())

///|
let create : Ref[V] = Ref(undef())

///|
let box : Ref[V] = Ref(undef())

///|
let transform : Ref[V] = Ref(undef())

///|
let brief : Ref[V] = Ref(undef())

///|
fn parse_obj(bytes : V) -> V {
  let vertices : V = sequence([])
  let faces : V = sequence([])
  for line in entries(call(bytes, "split", [v("\n")])) {
    let group_1660 : V = call(line, "split", [v(" ")])
    let kind : V = opt(group_1660, "0")
    let values : V = call(group_1660, "slice", [v(1)])
    if truthy(v(same(kind, v("v")))) {
      call(vertices, "push", [call(values, "map", [global_value("Number")])])
      |> ignore
    }
    if truthy(v(same(kind, v("f")))) {
      call(faces, "push", [call(values, "map", [global_value("Number")])])
      |> ignore
    }
  }
  for vertex in entries(vertices) {
    call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
      then_value(v(same(prop(vertex, "length"), v(3))), () => {
        call(vertex, "every", [prop(global_value("Number"), "isFinite")])
      }),
    ])
    |> ignore
  }
  for face in entries(faces) {
    call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
      then_value(v(scalar(face, "length") >= 3.0), () => {
        call(face, "every", [
          v(fn(n : V) -> V {
            return then_value(
              then_value(call(global_value("Number"), "isInteger", [n]), () => {
                v(number(n) >= 1.0)
              }),
              () => v(number(n) <= scalar(vertices, "length")),
            )
          }),
        ])
      }),
    ])
    |> ignore
  }
  return obj([("vertices", vertices), ("faces", faces)])
}

///|
fn call_value(workspace : V, method_value : V, url : V, body : V) -> V {
  promise(() => {
    let server : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "createOperatorServer"), [
        obj([("workspaceRoot", workspace)]),
      ])
    })
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(server, "listening"),
        v(false),
      ])
    })
    |> ignore
    let request : V = @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_5"), "Readable"), "from", [
        if truthy(v(same(body, undef()))) {
          sequence([])
        } else {
          sequence([
            call(global_value("Buffer"), "from", [
              call(global_value("JSON"), "stringify", [body]),
            ]),
          ])
        },
      ])
    })
    @host.checked(() => put(request, "method", method_value)) |> ignore
    @host.checked(() => put(request, "url", url)) |> ignore
    let mut status : V = undef()
    let mut headers : V = undef()
    let mut bytes : V = undef()
    let response : V = @host.checked(() => {
      obj([
        (
          "writeHead",
          v(fn(code : V, value : V) -> V {
            ({
              status = code
              status
            })
            |> ignore
            ({
              headers = value
              headers
            })
            |> ignore
            undef()
          }),
        ),
        (
          "end",
          v(fn(value : V) -> V {
            ({
              bytes = invoke(global_value("String"), [value])
              bytes
            })
            |> ignore
            undef()
          }),
        ),
      ])
    })
    wait(() => {
      call(call(server, "listeners", [v("request")]), string(v(0)), [
        request, response,
      ])
    })
    |> ignore
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        call(server, "address", []),
        absent,
      ])
    })
    |> ignore
    return @host.checked(() => {
      obj([
        ("status", status),
        ("headers", headers),
        ("text", bytes),
        (
          "json",
          v(fn() -> V { return call(global_value("JSON"), "parse", [bytes]) }),
        ),
      ])
    })
  })
}

///|
fn ok(args : V) -> V {
  promise(() => {
    let response : V = wait(() => {
      invoke(
        v(call_value),
        spread([v(call(global_value("Array"), "from", [args]))]).cast(),
      )
    })
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(response, "status"),
        v(200),
        prop(response, "text"),
      ])
    })
    |> ignore
    return @host.checked(() => call(response, "json", []))
  })
}

///|
fn rejected(workspace : V, method_value : V, url : V, body : V, code : V) -> V {
  promise(() => {
    let response : V = wait(() => call_value(workspace, method_value, url, body))
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(response, "status"),
        v(400),
        prop(response, "text"),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(call(response, "json", []), "code"),
        code,
        prop(response, "text"),
      ])
    })
    |> ignore
    undef()
  })
}

///|
fn workspace_for(t : V, source : V) -> V {
  promise(() => {
    let root : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
          call(prop(prop(api_bindings, "dependency_3"), "default"), "tmpdir", []),
          v("moonmold-delivery-"),
        ]),
      ])
    })
    @host.checked(() => {
      call(t, "after", [
        v(fn() -> V {
          return invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
            root,
            obj([("recursive", v(true)), ("force", v(true))]),
          ])
        }),
      ])
    })
    |> ignore
    if truthy(source) {
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_2"), "cp"), [
          source,
          root,
          obj([("recursive", v(true))]),
        ])
      })
      |> ignore
    }
    return root
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  sha.val = v(fn(bytes : V) -> V {
    return v(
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
  op.val = v(fn(method_value : V, params : V) -> V {
    return obj([("method", method_value), ("params", params)])
  })
  create.val = invoke(op.val, [
    v("scene.create-model"),
    obj([
      ("name", v("delivery-model")),
      ("units", v("cm")),
      ("coordinateFrame", v("z-up-right-handed")),
    ]),
  ])
  box.val = invoke(op.val, [
    v("scene.create-box"),
    obj([
      ("objectId", v("primary-mass")),
      ("widthMm", v(1200)),
      ("depthMm", v(800)),
      ("heightMm", v(600)),
    ]),
  ])
  transform.val = invoke(op.val, [
    v("scene.set-transform"),
    obj([
      ("objectId", v("primary-mass")),
      ("xMm", v(200)),
      ("yMm", v(-100.0)),
      ("zMm", v(300)),
    ]),
  ])
  brief.val = v(fn(arg_0 : V, arg_1 : V) -> V {
    let revision : V = default_value(arg_0, () => v(1))
    let width : V = default_value(arg_1, () => v(1200))
    return obj([
      ("contract_id", v("moonmold.digital-brief.v1")),
      ("commitment_ref", v("fixture-client-brief")),
      ("revision", revision),
      ("project_id", v("delivery-project")),
      ("model_id", v("delivery-model")),
      ("intended_use", v("Fixture-only digital box visualization")),
      ("units", v("cm")),
      ("coordinate_frame", v("z-up-right-handed")),
      (
        "dimensions_mm",
        obj([("width", width), ("depth", v(800)), ("height", v(600))]),
      ),
      (
        "constraints",
        sequence([
          v("Digital-only; tolerance and physical use are not qualified"),
        ]),
      ),
      ("deliverables", sequence([v("editable-source"), v("presentation")])),
      (
        "review_criteria",
        sequence([
          v("Check exact box dimensions, translations, source and losses"),
        ]),
      ),
      ("physical_authority", v(false)),
    ])
  })
  invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
    v(
      "box renderer preserves dimensions, translations, units and outward OBJ faces",
    ),
    v(fn() -> V {
      let model : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "reconstructBoxes"),
        [sequence([create.val, box.val, transform.val])],
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        invoke(prop(prop(api_bindings, "dependency_8"), "modelBounds"), [model]),
        obj([
          ("min", sequence([v(-400.0), v(-500.0), v(0)])),
          ("max", sequence([v(800), v(300), v(600)])),
          ("units", v("mm")),
          ("coordinate_frame", v("z-up-right-handed")),
        ]),
      ])
      |> ignore
      let obj_value : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "renderObj"),
        [model, v("sha256:fixture")],
      )
      let parsed : V = parse_obj(obj_value)
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(prop(parsed, "vertices"), "length"),
        v(8),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(prop(parsed, "faces"), "length"),
        v(6),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        prop(parsed, "vertices"),
        call(
          invoke(prop(prop(api_bindings, "dependency_8"), "boxVertices"), [
            lookup(prop(model, "objects"), v(0)),
          ]),
          "map",
          [
            v(fn(vertex : V) -> V {
              return call(vertex, "map", [
                v(fn(n : V) -> V { return v(number(n) / 10.0) }),
              ])
            }),
          ],
        ),
      ])
      |> ignore
      let center : V = sequence([v(20), v(-10.0), v(30)])
      for face in entries(prop(parsed, "faces")) {
        let group_2724 : V = call(face, "map", [
          v(fn(i : V) -> V {
            return lookup(prop(parsed, "vertices"), v(number(i) - 1.0))
          }),
        ])
        let a : V = opt(group_2724, "0")
        let b : V = opt(group_2724, "1")
        let c : V = opt(group_2724, "2")
        let u : V = call(b, "map", [
          v(fn(x : V, i : V) -> V { return v(number(x) - number(lookup(a, i))) }),
        ])
        let v_value : V = call(c, "map", [
          v(fn(x : V, i : V) -> V { return v(number(x) - number(lookup(a, i))) }),
        ])
        let normal : V = sequence([
          v(
            number(lookup(u, v(1))) * number(lookup(v_value, v(2))) -
            number(lookup(u, v(2))) * number(lookup(v_value, v(1))),
          ),
          v(
            number(lookup(u, v(2))) * number(lookup(v_value, v(0))) -
            number(lookup(u, v(0))) * number(lookup(v_value, v(2))),
          ),
          v(
            number(lookup(u, v(0))) * number(lookup(v_value, v(1))) -
            number(lookup(u, v(1))) * number(lookup(v_value, v(0))),
          ),
        ])
        call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
          v(
            number(
              call(normal, "reduce", [
                v(fn(sum : V, n : V, i : V) -> V {
                  return combine(
                    sum,
                    v(
                      number(n) *
                      (number(lookup(a, i)) - number(lookup(center, i))),
                    ),
                  )
                }),
                v(0),
              ]),
            ) >
            0.0,
          ),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
        obj_value,
        make(global_value("RegExp"), [
          v("units cm; coordinate_frame z-up-right-handed"),
          v(""),
        ]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
        obj_value,
        make(global_value("RegExp"), [v("fixture-reference-only"), v("")]),
      ])
      |> ignore
      let meters : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "reconstructBoxes"),
        [
          sequence([
            merge([
              obj([]),
              create.val,
              obj([
                (
                  "params",
                  merge([
                    obj([]),
                    prop(create.val, "params"),
                    obj([("units", v("m"))]),
                  ]),
                ),
              ]),
            ]),
            box.val,
          ]),
        ],
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
        lookup(
          prop(
            parse_obj(
              invoke(prop(prop(api_bindings, "dependency_8"), "renderObj"), [
                meters,
                v("sha256:fixture"),
              ]),
            ),
            "vertices",
          ),
          v(0),
        ),
        sequence([v(-0.6), v(-0.4), v(-0.3)]),
      ])
      |> ignore
      let svg : V = invoke(
        prop(prop(api_bindings, "dependency_8"), "renderSvg"),
        [model, v("sha256:fixture")],
      )
      call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
        prop(
          coalesce(
            call(svg, "match", [
              make(global_value("RegExp"), [v("<polygon "), v("g")]),
            ]),
            () => sequence([]),
          ),
          "length",
        ),
        v(3),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
        svg,
        make(global_value("RegExp"), [
          v("FIXTURE ONLY · NOT BLENDER · NO PHYSICAL AUTHORITY"),
          v(""),
        ]),
      ])
      |> ignore
      call(
        prop(prop(api_bindings, "dependency_0"), "default"),
        "doesNotMatch",
        [svg, make(global_value("RegExp"), [v("NaN|Infinity|<script"), v("")])],
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
    v("unsupported modeling stays explicit instead of inventing geometry"),
    v(fn() -> V {
      for
        method_value in entries(
          sequence([v("scene.boolean-subtract"), v("printer.start")]),
        ) {
        call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
          v(fn() -> V {
            return invoke(
              prop(prop(api_bindings, "dependency_8"), "reconstructBoxes"),
              [
                sequence([
                  create.val,
                  box.val,
                  invoke(op.val, [method_value, obj([])]),
                ]),
              ],
            )
          }),
          obj([("code", v("unsupported-delivery-operation"))]),
        ])
        |> ignore
      }
      call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_8"), "reconstructBoxes"),
            [
              sequence([
                merge([
                  obj([]),
                  create.val,
                  obj([
                    (
                      "params",
                      merge([
                        obj([]),
                        prop(create.val, "params"),
                        obj([("coordinateFrame", v("y-up-right-handed"))]),
                      ]),
                    ),
                  ]),
                ]),
                box.val,
              ]),
            ],
          )
        }),
        obj([("code", v("unsupported-delivery-frame"))]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_8"), "reconstructBoxes"),
            [sequence([create.val])],
          )
        }),
        obj([("code", v("missing-editable-source"))]),
      ])
      |> ignore
      call(prop(prop(api_bindings, "dependency_0"), "default"), "throws", [
        v(fn() -> V {
          return invoke(
            prop(prop(api_bindings, "dependency_8"), "reconstructBoxes"),
            [sequence([create.val, transform.val])],
          )
        }),
        obj([("code", v("unknown-delivery-object"))]),
      ])
      |> ignore
      undef()
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_6"), "default"), [
    v(
      "actual native adapter produces two reusable, exact-reviewed digital package revisions",
    ),
    obj([("timeout", v(180000))]),
    v(fn(t : V) -> V {
      promise(() => {
        let workspace : V = wait(() => workspace_for(t, undef()))
        let mut revision : V = v(0)
        let mut parent : V = v("mm1-empty-scene")
        let frozen : V = wait(() => {
          ok(
            sequence([
              workspace,
              v("POST"),
              v("/api/delivery/brief"),
              obj([("brief", invoke(brief.val, []))]),
            ]),
          )
        })
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => {
            ok(
              sequence([
                workspace,
                v("POST"),
                v("/api/delivery/brief"),
                obj([("brief", invoke(brief.val, []))]),
              ]),
            )
          }),
          frozen,
        ])
        |> ignore
        wait(() => {
          rejected(
            workspace,
            v("POST"),
            v("/api/delivery/brief"),
            obj([("brief", invoke(brief.val, [v(1), v(1000)]))]),
            v("immutable-output-conflict"),
          )
        })
        |> ignore
        let mut active_brief : V = prop(frozen, "reference")
        let execute : V = v(fn(operation : V) -> V {
          promise(() => {
            ({
              let prior = revision
              ({
                revision = combine(revision, v(1))
                revision
              })
              |> ignore
              prior
            })
            |> ignore
            let request : V = obj([
              ("contract_id", v("moonmold.spatial-operation-request.v1")),
              ("request_id", v("spatial-request-" + string(revision))),
              ("idempotency_key", v("spatial-operation-" + string(revision))),
              ("project_id", v("delivery-project")),
              ("model_id", v("delivery-model")),
              ("expected_parent_digest", parent),
              ("authority", v("WorkspaceMutation")),
              ("intent", v("Fixture-only box delivery")),
              ("reference_artifacts", sequence([active_brief])),
              ("constraints", sequence([v("No physical authority")])),
              ("backend_preference", v("mock-reference")),
              ("operation", operation),
            ])
            let validation : V = wait(() => {
              ok(
                sequence([
                  workspace,
                  v("POST"),
                  v("/api/run"),
                  obj([("mode", v("validate")), ("request", request)]),
                ]),
              )
            })
            @host.checked(() => {
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    prop(prop(validation, "receipt"), "validation_evidence"),
                    "accepted",
                  ),
                  v(true),
                ],
              )
            })
            |> ignore
            let run : V = wait(() => {
              ok(
                sequence([
                  workspace,
                  v("POST"),
                  v("/api/run"),
                  obj([("mode", v("execute")), ("request", request)]),
                ]),
              )
            })
            @host.checked(() => {
              parent = prop(prop(run, "receipt"), "after_digest")
              parent
            })
            |> ignore
            return run
          })
        })
        wait(() => invoke(execute, [create.val])) |> ignore
        let shape : V = wait(() => invoke(execute, [box.val]))
        wait(() => {
          rejected(
            workspace,
            v("POST"),
            v("/api/delivery/build"),
            obj([
              ("attempt_id", prop(prop(shape, "flow_request"), "attempt_id")),
              ("brief_ref", active_brief),
            ]),
            v("delivery-export-required"),
          )
        })
        |> ignore
        wait(() => invoke(execute, [transform.val])) |> ignore
        let no_op : V = wait(() => {
          ok(
            sequence([
              workspace,
              v("POST"),
              v("/api/run"),
              obj([
                ("mode", v("execute")),
                (
                  "request",
                  merge([
                    obj([]),
                    prop(shape, "request"),
                    obj([
                      ("request_id", v("spatial-request-replayed-box")),
                      (
                        "expected_parent_digest",
                        prop(prop(shape, "receipt"), "after_digest"),
                      ),
                    ]),
                  ]),
                ),
              ]),
            ]),
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(no_op, "receipt"), "outcome"),
            v("idempotent-no-op"),
          ])
        })
        |> ignore
        let export_run : V = wait(() => {
          invoke(execute, [
            invoke(op.val, [
              v("representation.export"),
              obj([
                ("representation", v("presentation")),
                (
                  "outputPath",
                  v(
                    ".moonsuite/products/moonmold/projects/delivery-project/delivery-model/representations/presentation-1.json",
                  ),
                ),
              ]),
            ]),
          ])
        })
        let first : V = wait(() => {
          ok(
            sequence([
              workspace,
              v("POST"),
              v("/api/delivery/build"),
              obj([
                (
                  "attempt_id",
                  prop(prop(export_run, "flow_request"), "attempt_id"),
                ),
                ("brief_ref", active_brief),
              ]),
            ]),
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(first, "review_status"),
            v("pending"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(first, "stale"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(first, "manifest"), "backend"), "blender_evidence"),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(first, "manifest"), "files"), "length"),
            v(8),
          ])
        })
        |> ignore
        let download : V = wait(() => {
          call_value(workspace, v("GET"), prop(first, "download_url"), undef())
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            lookup(prop(download, "headers"), v("Content-Disposition")),
            make(global_value("RegExp"), [v("attachment"), v("")]),
          ])
        })
        |> ignore
        let bundle : V = @host.checked(() => call(download, "json", []))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(bundle, "contract_id"),
            v("moonmold.digital-delivery-bundle.v1"),
          ])
        })
        |> ignore
        for file in entries(prop(bundle, "file_contents")) {
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              invoke(sha.val, [prop(file, "text")]),
              prop(file, "sha256"),
            ])
          })
          |> ignore
          let individual : V = wait(() => {
            call_value(
              workspace,
              v("GET"),
              prop(
                call(prop(first, "files"), "find", [
                  v(fn(item : V) -> V {
                    return v(same(prop(item, "name"), prop(file, "name")))
                  }),
                ]),
                "url",
              ),
              undef(),
            )
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(individual, "status"),
              v(200),
              prop(individual, "text"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(individual, "text"),
              prop(file, "text"),
            ])
          })
          |> ignore
        }
        let source : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [
            prop(
              call(prop(bundle, "file_contents"), "find", [
                v(fn(file : V) -> V {
                  return v(same(prop(file, "name"), v("editable-source.json")))
                }),
              ]),
              "text",
            ),
          ])
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                lookup(prop(prop(source, "model"), "objects"), v(0)),
                "translation_mm",
              ),
              obj([("x", v(200)), ("y", v(-100.0)), ("z", v(300))]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(source, "operations"), "length"),
            v(3),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              call(prop(source, "provenance"), "filter", [
                v(fn(item : V) -> V {
                  return v(same(prop(item, "outcome"), v("idempotent-no-op")))
                }),
              ]),
              "length",
            ),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              lookup(
                prop(
                  parse_obj(
                    prop(
                      call(prop(bundle, "file_contents"), "find", [
                        v(fn(file : V) -> V {
                          return v(
                            same(prop(file, "name"), v("presentation.obj")),
                          )
                        }),
                      ]),
                      "text",
                    ),
                  ),
                  "vertices",
                ),
                v(0),
              ),
              sequence([v(-40.0), v(-50.0), v(0)]),
            ],
          )
        })
        |> ignore
        let loss : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [
            prop(
              call(prop(bundle, "file_contents"), "find", [
                v(fn(file : V) -> V {
                  return v(same(prop(file, "name"), v("loss-report.json")))
                }),
              ]),
              "text",
            ),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(loss, "known_losses"), "some", [
              v(fn(value : V) -> V {
                return call(value, "includes", [v("No Blender")])
              }),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(loss, "source_digest"),
            prop(prop(first, "manifest"), "source_digest"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(first, "manifest"), "receipt_digest"),
            prop(prop(export_run, "result"), "output_digest"),
          ])
        })
        |> ignore
        let review_body : V = obj([
          ("attempt_id", prop(prop(export_run, "flow_request"), "attempt_id")),
          ("reviewer", v("Fixture Test Reviewer")),
          ("decision", v("approve")),
          (
            "notes",
            v("Automated test fixture only; not an actual person's acceptance"),
          ),
          ("delivery_id", prop(prop(first, "manifest"), "package_id")),
          ("delivery_digest", prop(first, "manifest_digest")),
        ])
        wait(() => {
          rejected(
            workspace,
            v("POST"),
            v("/api/review"),
            merge([
              obj([]),
              review_body,
              obj([("delivery_digest", v("sha256:stale"))]),
            ]),
            v("stale-delivery-review"),
          )
        })
        |> ignore
        let reviewed : V = wait(() => {
          ok(sequence([workspace, v("POST"), v("/api/review"), review_body]))
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(reviewed, "review"), "delivery_digest"),
            prop(first, "manifest_digest"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(reviewed, "review"), "receipt_digest"),
            prop(prop(first, "manifest"), "receipt_digest"),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              ok(
                sequence([
                  workspace,
                  v("GET"),
                  v(
                    "/api/delivery/" +
                    string(prop(prop(first, "manifest"), "package_id")),
                  ),
                ]),
              )
            }),
            "review_status",
          ),
          v("approve"),
        ])
        |> ignore
        let recovered_first : V = wait(() => {
          ok(sequence([workspace, v("GET"), v("/api/recovery/latest")]))
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(recovered_first, "delivery"), "manifest_digest"),
            prop(first, "manifest_digest"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(recovered_first, "delivery"), "review_status"),
            v("approve"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "match", [
            prop(prop(recovered_first, "delivery"), "download_url"),
            make(global_value("RegExp"), [
              v("\\/reviewed\\/[a-f0-9]{64}$"),
              v(""),
            ]),
          ])
        })
        |> ignore
        let reviewed_download : V = wait(() => {
          call_value(
            workspace,
            v("GET"),
            prop(prop(recovered_first, "delivery"), "download_url"),
            undef(),
          )
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(call(reviewed_download, "json", []), "reviews"),
              sequence([prop(reviewed, "review")]),
            ],
          )
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              call_value(
                workspace,
                v("GET"),
                prop(first, "download_url"),
                undef(),
              )
            }),
            "text",
          ),
          prop(download, "text"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => {
            ok(
              sequence([
                workspace,
                v("POST"),
                v("/api/delivery/build"),
                obj([
                  (
                    "attempt_id",
                    prop(prop(export_run, "flow_request"), "attempt_id"),
                  ),
                  ("brief_ref", active_brief),
                ]),
              ]),
            )
          }),
          prop(recovered_first, "delivery"),
        ])
        |> ignore
        wait(() => {
          ok(
            sequence([
              workspace,
              v("POST"),
              v("/api/run"),
              obj([
                ("mode", v("execute")),
                (
                  "request",
                  merge([
                    obj([]),
                    prop(shape, "request"),
                    obj([
                      (
                        "request_id",
                        v("spatial-request-replayed-after-package"),
                      ),
                      (
                        "expected_parent_digest",
                        prop(prop(shape, "receipt"), "after_digest"),
                      ),
                    ]),
                  ]),
                ),
              ]),
            ]),
          )
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              ok(
                sequence([
                  workspace,
                  v("GET"),
                  v(
                    "/api/delivery/" +
                    string(prop(prop(first, "manifest"), "package_id")),
                  ),
                ]),
              )
            }),
            "stale",
          ),
          v(false),
        ])
        |> ignore
        wait(() => {
          invoke(execute, [
            invoke(op.val, [
              v("scene.set-transform"),
              merge([
                obj([]),
                prop(transform.val, "params"),
                obj([("xMm", v(300))]),
              ]),
            ]),
          ])
        })
        |> ignore
        let replayed_export : V = wait(() => {
          ok(
            sequence([
              workspace,
              v("POST"),
              v("/api/run"),
              obj([
                ("mode", v("execute")),
                (
                  "request",
                  merge([
                    obj([]),
                    prop(export_run, "request"),
                    obj([
                      ("request_id", v("spatial-request-replayed-export")),
                      (
                        "expected_parent_digest",
                        prop(prop(export_run, "receipt"), "after_digest"),
                      ),
                    ]),
                  ]),
                ),
              ]),
            ]),
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(replayed_export, "receipt"), "outcome"),
            v("idempotent-no-op"),
          ])
        })
        |> ignore
        wait(() => {
          rejected(
            workspace,
            v("POST"),
            v("/api/delivery/build"),
            obj([
              (
                "attempt_id",
                prop(prop(replayed_export, "flow_request"), "attempt_id"),
              ),
              ("brief_ref", active_brief),
            ]),
            v("delivery-export-required"),
          )
        })
        |> ignore
        for
          filename in entries(
            sequence([v("editable-source.json"), v("loss-report.json")]),
          ) {
          ({
            let pending_item = call(t, "test", [
              v(
                "missing " +
                string(filename) +
                " blocks incomplete package download and review",
              ),
              v(fn(t : V) -> V {
                promise(() => {
                  let copy : V = wait(() => workspace_for(t, workspace))
                  wait(() => {
                    invoke(prop(prop(api_bindings, "dependency_2"), "rm"), [
                      call(
                        prop(prop(api_bindings, "dependency_4"), "default"),
                        "join",
                        [
                          copy,
                          v(".moonsuite/products/moonmold/deliveries"),
                          prop(prop(first, "manifest"), "package_id"),
                          filename,
                        ],
                      ),
                    ])
                  })
                  |> ignore
                  wait(() => {
                    rejected(
                      copy,
                      v("GET"),
                      prop(first, "download_url"),
                      undef(),
                      v("incomplete-delivery"),
                    )
                  })
                  |> ignore
                  wait(() => {
                    rejected(
                      copy,
                      v("POST"),
                      v("/api/review"),
                      review_body,
                      v("incomplete-delivery"),
                    )
                  })
                  |> ignore
                  undef()
                })
              }),
            ])
            wait(() => pending_item)
          })
          |> ignore
        }
        ({
          let pending_item = call(t, "test", [
            v("changed derived bytes are not served under the old digest"),
            v(fn(t : V) -> V {
              promise(() => {
                let copy : V = wait(() => workspace_for(t, workspace))
                wait(() => {
                  invoke(
                    prop(prop(api_bindings, "dependency_2"), "writeFile"),
                    [
                      call(
                        prop(prop(api_bindings, "dependency_4"), "default"),
                        "join",
                        [
                          copy,
                          v(".moonsuite/products/moonmold/deliveries"),
                          prop(prop(first, "manifest"), "package_id"),
                          v("presentation.obj"),
                        ],
                      ),
                      v("v 0 0 0\n"),
                    ],
                  )
                })
                |> ignore
                wait(() => {
                  rejected(
                    copy,
                    v("GET"),
                    prop(first, "download_url"),
                    undef(),
                    v("delivery-integrity"),
                  )
                })
                |> ignore
                undef()
              })
            }),
          ])
          wait(() => pending_item)
        })
        |> ignore
        let frozen2 : V = wait(() => {
          ok(
            sequence([
              workspace,
              v("POST"),
              v("/api/delivery/brief"),
              obj([("brief", invoke(brief.val, [v(2), v(1500)]))]),
            ]),
          )
        })
        @host.checked(() => {
          active_brief = prop(frozen2, "reference")
          active_brief
        })
        |> ignore
        wait(() => {
          invoke(execute, [
            invoke(op.val, [
              v("scene.create-box"),
              merge([
                obj([]),
                prop(box.val, "params"),
                obj([("widthMm", v(1500))]),
              ]),
            ]),
          ])
        })
        |> ignore
        let old_projection : V = wait(() => {
          ok(
            sequence([
              workspace,
              v("GET"),
              v(
                "/api/delivery/" +
                string(prop(prop(first, "manifest"), "package_id")),
              ),
            ]),
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(old_projection, "stale"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(old_projection, "review_status"),
            v("approve"),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            prop(
              wait(() => {
                ok(sequence([workspace, v("GET"), v("/api/recovery/latest")]))
              }),
              "delivery",
            ),
            "stale",
          ),
          v(true),
        ])
        |> ignore
        let second_export : V = wait(() => {
          invoke(execute, [
            invoke(op.val, [
              v("representation.export"),
              obj([
                ("representation", v("presentation")),
                (
                  "outputPath",
                  v(
                    ".moonsuite/products/moonmold/projects/delivery-project/delivery-model/representations/presentation-2.json",
                  ),
                ),
              ]),
            ]),
          ])
        })
        let second : V = wait(() => {
          ok(
            sequence([
              workspace,
              v("POST"),
              v("/api/delivery/build"),
              obj([
                (
                  "attempt_id",
                  prop(prop(second_export, "flow_request"), "attempt_id"),
                ),
                ("brief_ref", active_brief),
              ]),
            ]),
          )
        })
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "notEqual",
            [prop(second, "manifest_digest"), prop(first, "manifest_digest")],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(second, "review_status"),
            v("pending"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(second, "reviews"), "length"),
            v(0),
          ])
        })
        |> ignore
        let second_bundle : V = wait(() => {
          ok(sequence([workspace, v("GET"), prop(second, "download_url")]))
        })
        let changes : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [
            prop(
              call(prop(second_bundle, "file_contents"), "find", [
                v(fn(file : V) -> V {
                  return v(same(prop(file, "name"), v("change-report.json")))
                }),
              ]),
              "text",
            ),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(changes, "previous_package_id"),
            prop(prop(first, "manifest"), "package_id"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                prop(lookup(prop(changes, "changed"), v(0)), "before"),
                "dimensions_mm",
              ),
              "width",
            ),
            v(1200),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                prop(lookup(prop(changes, "changed"), v(0)), "after"),
                "dimensions_mm",
              ),
              "width",
            ),
            v(1500),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                prop(lookup(prop(changes, "changed"), v(0)), "after"),
                "translation_mm",
              ),
              obj([("x", v(0)), ("y", v(0)), ("z", v(0))]),
            ],
          )
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          prop(
            wait(() => {
              ok(sequence([workspace, v("GET"), prop(first, "download_url")]))
            }),
            "file_contents",
          ),
          prop(bundle, "file_contents"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              call_value(
                workspace,
                v("GET"),
                prop(first, "download_url"),
                undef(),
              )
            }),
            "text",
          ),
          prop(download, "text"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              call_value(
                workspace,
                v("GET"),
                prop(prop(recovered_first, "delivery"), "download_url"),
                undef(),
              )
            }),
            "text",
          ),
          prop(reviewed_download, "text"),
        ])
        |> ignore
        wait(() => {
          rejected(
            workspace,
            v("POST"),
            v("/api/review"),
            merge([
              obj([]),
              review_body,
              obj([
                (
                  "attempt_id",
                  prop(prop(second_export, "flow_request"), "attempt_id"),
                ),
                ("delivery_id", prop(prop(second, "manifest"), "package_id")),
              ]),
            ]),
            v("stale-delivery-review"),
          )
        })
        |> ignore
        wait(() => {
          ok(
            sequence([
              workspace,
              v("POST"),
              v("/api/review"),
              merge([
                obj([]),
                review_body,
                obj([
                  (
                    "attempt_id",
                    prop(prop(second_export, "flow_request"), "attempt_id"),
                  ),
                  ("delivery_id", prop(prop(second, "manifest"), "package_id")),
                  ("delivery_digest", prop(second, "manifest_digest")),
                  ("decision", v("request-changes")),
                ]),
              ]),
            ]),
          )
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              ok(
                sequence([
                  workspace,
                  v("GET"),
                  v(
                    "/api/delivery/" +
                    string(prop(prop(second, "manifest"), "package_id")),
                  ),
                ]),
              )
            }),
            "review_status",
          ),
          v("request-changes"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              ok(
                sequence([
                  workspace,
                  v("GET"),
                  v(
                    "/api/delivery/" +
                    string(prop(prop(first, "manifest"), "package_id")),
                  ),
                ]),
              )
            }),
            "review_status",
          ),
          v("approve"),
        ])
        |> ignore
        ({
          active_brief = prop(
            wait(() => {
              ok(
                sequence([
                  workspace,
                  v("POST"),
                  v("/api/delivery/brief"),
                  obj([("brief", invoke(brief.val, [v(3), v(1500)]))]),
                ]),
              )
            }),
            "reference",
          )
          active_brief
        })
        |> ignore
        let cylinder_shape : V = wait(() => {
          invoke(execute, [
            invoke(op.val, [
              v("scene.create-cylinder"),
              obj([
                ("objectId", v("support-cylinder")),
                ("radiusMm", v(200)),
                ("heightMm", v(900)),
                ("sides", v(9)),
              ]),
            ]),
          ])
        })
        wait(() => {
          invoke(execute, [
            invoke(op.val, [
              v("scene.set-transform"),
              obj([
                ("objectId", v("support-cylinder")),
                ("xMm", v(1200)),
                ("yMm", v(-200.0)),
                ("zMm", v(450)),
              ]),
            ]),
          ])
        })
        |> ignore
        let cylinder_no_op : V = wait(() => {
          ok(
            sequence([
              workspace,
              v("POST"),
              v("/api/run"),
              obj([
                ("mode", v("execute")),
                (
                  "request",
                  merge([
                    obj([]),
                    prop(cylinder_shape, "request"),
                    obj([
                      ("request_id", v("spatial-request-replayed-cylinder")),
                      (
                        "expected_parent_digest",
                        prop(prop(cylinder_shape, "receipt"), "after_digest"),
                      ),
                    ]),
                  ]),
                ),
              ]),
            ]),
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(cylinder_no_op, "receipt"), "outcome"),
            v("idempotent-no-op"),
          ])
        })
        |> ignore
        let mixed_export : V = wait(() => {
          invoke(execute, [
            invoke(op.val, [
              v("representation.export"),
              obj([
                ("representation", v("presentation")),
                (
                  "outputPath",
                  v(
                    ".moonsuite/products/moonmold/projects/delivery-project/delivery-model/representations/presentation-3.json",
                  ),
                ),
              ]),
            ]),
          ])
        })
        let third : V = wait(() => {
          ok(
            sequence([
              workspace,
              v("POST"),
              v("/api/delivery/build"),
              obj([
                (
                  "attempt_id",
                  prop(prop(mixed_export, "flow_request"), "attempt_id"),
                ),
                ("brief_ref", active_brief),
              ]),
            ]),
          )
        })
        let third_bundle : V = wait(() => {
          ok(sequence([workspace, v("GET"), prop(third, "download_url")]))
        })
        let third_file : V = v(fn(name : V) -> V {
          return prop(
            call(prop(third_bundle, "file_contents"), "find", [
              v(fn(file : V) -> V { return v(same(prop(file, "name"), name)) }),
            ]),
            "text",
          )
        })
        let mixed_source : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [
            invoke(third_file, [v("editable-source.json")]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mixed_source, "contract_id"),
            v("moonmold.editable-primitive-source.v1"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(prop(mixed_source, "model"), "objects"), "length"),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                lookup(prop(prop(mixed_source, "model"), "objects"), v(1)),
                "translation_mm",
              ),
              obj([("x", v(1200)), ("y", v(-200.0)), ("z", v(450))]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(
                prop(
                  parse_obj(invoke(third_file, [v("presentation.obj")])),
                  "faces",
                ),
                "map",
                [v(fn(face : V) -> V { return prop(face, "length") })],
              ),
              sequence(
                spread([
                  sequence([v(4)]),
                  sequence([v(4)]),
                  sequence([v(4)]),
                  sequence([v(4)]),
                  sequence([v(4)]),
                  sequence([v(4)]),
                  sequence([v(9)]),
                  sequence([v(9)]),
                  v(
                    call(global_value("Array"), "from", [
                      call(invoke(global_value("Array"), [v(9)]), "fill", [v(4)]),
                    ]),
                  ),
                ]).cast(),
              ),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                parse_obj(invoke(third_file, [v("presentation.obj")])),
                "vertices",
              ),
              "length",
            ),
            v(26),
          ])
        })
        |> ignore
        let mixed_loss : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [
            invoke(third_file, [v("loss-report.json")]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(prop(mixed_loss, "cylinder_tessellation"), v(0)),
              "sides",
            ),
            v(9),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(prop(mixed_loss, "cylinder_tessellation"), v(0)),
              "physical_tolerance_qualified",
            ),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(prop(mixed_loss, "cylinder_tessellation"), v(0)),
              "max_radial_deviation_mm",
            ),
            v(
              200.0 *
              (
                1.0 -
                number(
                  call(global_value("Math"), "cos", [
                    v(number(prop(global_value("Math"), "PI")) / 9.0),
                  ]),
                )
              ),
            ),
          ])
        })
        |> ignore
        let mixed_validation : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [
            invoke(third_file, [v("validation.json")]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mixed_validation, "box_count"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mixed_validation, "cylinder_count"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(mixed_validation, "object_count"),
            v(2),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                call(global_value("JSON"), "parse", [
                  invoke(third_file, [v("change-report.json")]),
                ]),
                "added",
              ),
              sequence([v("support-cylinder")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              call(global_value("JSON"), "parse", [
                invoke(third_file, [v("change-report.json")]),
              ]),
              "previous_package_id",
            ),
            prop(prop(second, "manifest"), "package_id"),
          ])
        })
        |> ignore
        for file in entries(prop(third_bundle, "file_contents")) {
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              invoke(sha.val, [prop(file, "text")]),
              prop(file, "sha256"),
            ])
          })
          |> ignore
        }
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(third, "review_status"),
            v("pending"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(third, "reviews"), "length"),
            v(0),
          ])
        })
        |> ignore
        wait(() => {
          rejected(
            workspace,
            v("POST"),
            v("/api/review"),
            merge([
              obj([]),
              review_body,
              obj([
                (
                  "attempt_id",
                  prop(prop(mixed_export, "flow_request"), "attempt_id"),
                ),
                ("delivery_id", prop(prop(third, "manifest"), "package_id")),
              ]),
            ]),
            v("stale-delivery-review"),
          )
        })
        |> ignore
        wait(() => {
          ok(
            sequence([
              workspace,
              v("POST"),
              v("/api/review"),
              merge([
                obj([]),
                review_body,
                obj([
                  (
                    "attempt_id",
                    prop(prop(mixed_export, "flow_request"), "attempt_id"),
                  ),
                  ("delivery_id", prop(prop(third, "manifest"), "package_id")),
                  ("delivery_digest", prop(third, "manifest_digest")),
                ]),
              ]),
            ]),
          )
        })
        |> ignore
        let reviewed_third : V = wait(() => {
          ok(
            sequence([
              workspace,
              v("GET"),
              v(
                "/api/delivery/" +
                string(prop(prop(third, "manifest"), "package_id")),
              ),
            ]),
          )
        })
        let reviewed_third_bytes : V = prop(
          wait(() => {
            call_value(
              workspace,
              v("GET"),
              prop(reviewed_third, "download_url"),
              undef(),
            )
          }),
          "text",
        )
        let primary_brief : V = @host.checked(() => {
          merge([
            obj([]),
            invoke(brief.val, [v(4), v(400)]),
            obj([
              (
                "dimensions_mm",
                obj([("width", v(400)), ("depth", v(400)), ("height", v(900))]),
              ),
            ]),
          ])
        })
        ({
          active_brief = prop(
            wait(() => {
              ok(
                sequence([
                  workspace,
                  v("POST"),
                  v("/api/delivery/brief"),
                  obj([("brief", primary_brief)]),
                ]),
              )
            }),
            "reference",
          )
          active_brief
        })
        |> ignore
        wait(() => invoke(execute, [create.val])) |> ignore
        wait(() => {
          invoke(execute, [
            invoke(op.val, [
              v("scene.create-cylinder"),
              obj([
                ("objectId", v("primary-mass")),
                ("radiusMm", v(200)),
                ("heightMm", v(900)),
                ("sides", v(16)),
              ]),
            ]),
          ])
        })
        |> ignore
        let primary_export : V = wait(() => {
          invoke(execute, [
            invoke(op.val, [
              v("representation.export"),
              obj([
                ("representation", v("presentation")),
                (
                  "outputPath",
                  v(
                    ".moonsuite/products/moonmold/projects/delivery-project/delivery-model/representations/presentation-4.json",
                  ),
                ),
              ]),
            ]),
          ])
        })
        let fourth : V = wait(() => {
          ok(
            sequence([
              workspace,
              v("POST"),
              v("/api/delivery/build"),
              obj([
                (
                  "attempt_id",
                  prop(prop(primary_export, "flow_request"), "attempt_id"),
                ),
                ("brief_ref", active_brief),
              ]),
            ]),
          )
        })
        let fourth_bundle : V = wait(() => {
          ok(sequence([workspace, v("GET"), prop(fourth, "download_url")]))
        })
        let fourth_file : V = v(fn(name : V) -> V {
          return prop(
            call(prop(fourth_bundle, "file_contents"), "find", [
              v(fn(file : V) -> V { return v(same(prop(file, "name"), name)) }),
            ]),
            "text",
          )
        })
        let primary_validation : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [
            invoke(fourth_file, [v("validation.json")]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(primary_validation, "box_count"),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(primary_validation, "cylinder_count"),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(primary_validation, "bounds_mm"), "min"),
              sequence([v(-200.0), v(-200.0), v(-450.0)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(prop(primary_validation, "bounds_mm"), "max"),
              sequence([v(200), v(200), v(450)]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                parse_obj(invoke(fourth_file, [v("presentation.obj")])),
                "vertices",
              ),
              "length",
            ),
            v(32),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                lookup(
                  prop(
                    call(global_value("JSON"), "parse", [
                      invoke(fourth_file, [v("change-report.json")]),
                    ]),
                    "changed",
                  ),
                  v(0),
                ),
                "before",
              ),
              "kind",
            ),
            v("box"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              prop(
                lookup(
                  prop(
                    call(global_value("JSON"), "parse", [
                      invoke(fourth_file, [v("change-report.json")]),
                    ]),
                    "changed",
                  ),
                  v(0),
                ),
                "after",
              ),
              "kind",
            ),
            v("cylinder"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(fourth, "review_status"),
            v("pending"),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              ok(
                sequence([
                  workspace,
                  v("GET"),
                  v(
                    "/api/delivery/" +
                    string(prop(prop(third, "manifest"), "package_id")),
                  ),
                ]),
              )
            }),
            "stale",
          ),
          v(true),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              call_value(
                workspace,
                v("GET"),
                prop(reviewed_third, "download_url"),
                undef(),
              )
            }),
            "text",
          ),
          reviewed_third_bytes,
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              call_value(
                workspace,
                v("GET"),
                prop(first, "download_url"),
                undef(),
              )
            }),
            "text",
          ),
          prop(download, "text"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              call_value(
                workspace,
                v("GET"),
                prop(prop(recovered_first, "delivery"), "download_url"),
                undef(),
              )
            }),
            "text",
          ),
          prop(reviewed_download, "text"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              ok(
                sequence([
                  workspace,
                  v("GET"),
                  v(
                    "/api/delivery/" +
                    string(prop(prop(second, "manifest"), "package_id")),
                  ),
                ]),
              )
            }),
            "review_status",
          ),
          v("request-changes"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            prop(
              wait(() => {
                ok(sequence([workspace, v("GET"), v("/api/recovery/latest")]))
              }),
              "delivery",
            ),
            "manifest_digest",
          ),
          prop(fourth, "manifest_digest"),
        ])
        |> ignore
        ({
          active_brief = prop(
            wait(() => {
              ok(
                sequence([
                  workspace,
                  v("POST"),
                  v("/api/delivery/brief"),
                  obj([
                    (
                      "brief",
                      merge([obj([]), primary_brief, obj([("revision", v(5))])]),
                    ),
                  ]),
                ]),
              )
            }),
            "reference",
          )
          active_brief
        })
        |> ignore
        wait(() => {
          invoke(execute, [
            invoke(op.val, [
              v("scene.create-box"),
              obj([
                ("objectId", v("primary-mass")),
                ("widthMm", v(400)),
                ("depthMm", v(400)),
                ("heightMm", v(900)),
              ]),
            ]),
          ])
        })
        |> ignore
        let box_again_export : V = wait(() => {
          invoke(execute, [
            invoke(op.val, [
              v("representation.export"),
              obj([
                ("representation", v("presentation")),
                (
                  "outputPath",
                  v(
                    ".moonsuite/products/moonmold/projects/delivery-project/delivery-model/representations/presentation-5.json",
                  ),
                ),
              ]),
            ]),
          ])
        })
        let fifth : V = wait(() => {
          ok(
            sequence([
              workspace,
              v("POST"),
              v("/api/delivery/build"),
              obj([
                (
                  "attempt_id",
                  prop(prop(box_again_export, "flow_request"), "attempt_id"),
                ),
                ("brief_ref", active_brief),
              ]),
            ]),
          )
        })
        let fifth_bundle : V = wait(() => {
          ok(sequence([workspace, v("GET"), prop(fifth, "download_url")]))
        })
        let fifth_file : V = v(fn(name : V) -> V {
          return prop(
            call(prop(fifth_bundle, "file_contents"), "find", [
              v(fn(file : V) -> V { return v(same(prop(file, "name"), name)) }),
            ]),
            "text",
          )
        })
        let box_again_source : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [
            invoke(fifth_file, [v("editable-source.json")]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(box_again_source, "contract_id"),
            v("moonmold.editable-primitive-source.v1"),
            v(
              "Retained cylinder operation history must not masquerade as a legacy box-only source",
            ),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(prop(api_bindings, "dependency_8"), "reconstructBoxes"),
                [prop(box_again_source, "operations")],
              ),
              prop(box_again_source, "model"),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(prop(box_again_source, "model"), "objects"), "map", [
                v(fn(object_value : V) -> V {
                  return prop(object_value, "kind")
                }),
              ]),
              sequence([v("box")]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            call(prop(box_again_source, "operations"), "some", [
              v(fn(operation : V) -> V {
                return v(
                  same(prop(operation, "method"), v("scene.create-cylinder")),
                )
              }),
            ]),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              call(global_value("JSON"), "parse", [
                invoke(fifth_file, [v("validation.json")]),
              ]),
              "cylinder_count",
            ),
            v(0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              call(global_value("JSON"), "parse", [
                invoke(fifth_file, [v("validation.json")]),
              ]),
              "box_count",
            ),
            v(1),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(
                call(global_value("JSON"), "parse", [
                  invoke(fifth_file, [v("loss-report.json")]),
                ]),
                "cylinder_tessellation",
              ),
              sequence([]),
            ],
          )
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              call_value(
                workspace,
                v("GET"),
                prop(prop(recovered_first, "delivery"), "download_url"),
                undef(),
              )
            }),
            "text",
          ),
          prop(reviewed_download, "text"),
        ])
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              call_value(
                workspace,
                v("GET"),
                prop(reviewed_third, "download_url"),
                undef(),
              )
            }),
            "text",
          ),
          reviewed_third_bytes,
        ])
        |> ignore
        ({
          active_brief = prop(
            wait(() => {
              ok(
                sequence([
                  workspace,
                  v("POST"),
                  v("/api/delivery/brief"),
                  obj([
                    (
                      "brief",
                      merge([obj([]), primary_brief, obj([("revision", v(6))])]),
                    ),
                  ]),
                ]),
              )
            }),
            "reference",
          )
          active_brief
        })
        |> ignore
        wait(() => invoke(execute, [create.val])) |> ignore
        wait(() => {
          invoke(execute, [
            invoke(op.val, [
              v("scene.create-box"),
              obj([
                ("objectId", v("primary-mass")),
                ("widthMm", v(400)),
                ("depthMm", v(400)),
                ("heightMm", v(900)),
              ]),
            ]),
          ])
        })
        |> ignore
        let reset_export : V = wait(() => {
          invoke(execute, [
            invoke(op.val, [
              v("representation.export"),
              obj([
                ("representation", v("presentation")),
                (
                  "outputPath",
                  v(
                    ".moonsuite/products/moonmold/projects/delivery-project/delivery-model/representations/presentation-6.json",
                  ),
                ),
              ]),
            ]),
          ])
        })
        let sixth : V = wait(() => {
          ok(
            sequence([
              workspace,
              v("POST"),
              v("/api/delivery/build"),
              obj([
                (
                  "attempt_id",
                  prop(prop(reset_export, "flow_request"), "attempt_id"),
                ),
                ("brief_ref", active_brief),
              ]),
            ]),
          )
        })
        let sixth_bundle : V = wait(() => {
          ok(sequence([workspace, v("GET"), prop(sixth, "download_url")]))
        })
        let reset_source : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [
            prop(
              call(prop(sixth_bundle, "file_contents"), "find", [
                v(fn(file : V) -> V {
                  return v(same(prop(file, "name"), v("editable-source.json")))
                }),
              ]),
              "text",
            ),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(reset_source, "contract_id"),
            v("moonmold.editable-primitive-source.v1"),
            v("Scene resets do not erase retained cylinder replay history"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              invoke(
                prop(prop(api_bindings, "dependency_8"), "reconstructBoxes"),
                [prop(reset_source, "operations")],
              ),
              prop(reset_source, "model"),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(prop(reset_source, "model"), "objects"), "map", [
                v(fn(object_value : V) -> V {
                  return prop(object_value, "kind")
                }),
              ]),
              sequence([v("box")]),
            ],
          )
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            prop(
              wait(() => {
                ok(sequence([workspace, v("GET"), v("/api/recovery/latest")]))
              }),
              "delivery",
            ),
            "manifest_digest",
          ),
          prop(sixth, "manifest_digest"),
        ])
        |> ignore
        let frozen_late : V = wait(() => {
          ok(
            sequence([
              workspace,
              v("POST"),
              v("/api/delivery/brief"),
              obj([("brief", invoke(brief.val, [v(7), v(1500)]))]),
            ]),
          )
        })
        wait(() => {
          rejected(
            workspace,
            v("POST"),
            v("/api/delivery/build"),
            obj([
              (
                "attempt_id",
                prop(prop(second_export, "flow_request"), "attempt_id"),
              ),
              ("brief_ref", prop(frozen_late, "reference")),
            ]),
            v("brief-not-frozen-before-work"),
          )
        })
        |> ignore
        wait(() => {
          rejected(
            workspace,
            v("POST"),
            v("/api/run"),
            obj([
              ("mode", v("execute")),
              (
                "request",
                merge([
                  obj([]),
                  prop(second_export, "request"),
                  obj([
                    ("request_id", v("physical-attempt")),
                    ("operation", invoke(op.val, [v("printer.start"), obj([])])),
                  ]),
                ]),
              ),
            ]),
            v("unsupported-method"),
          )
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
          prop(
            wait(() => {
              call_value(
                workspace,
                v("GET"),
                prop(first, "download_url"),
                undef(),
              )
            }),
            "status",
          ),
          v(200),
        ])
        |> ignore
        if truthy(
            prop(
              prop(global_value("process"), "env"),
              "MOONMOLD_DELIVERY_EVIDENCE_DIR",
            ),
          ) {
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "mkdir"), [
              prop(
                prop(global_value("process"), "env"),
                "MOONMOLD_DELIVERY_EVIDENCE_DIR",
              ),
              obj([("recursive", v(true))]),
            ])
          })
          |> ignore
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "cp"), [
              workspace,
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [
                  prop(
                    prop(global_value("process"), "env"),
                    "MOONMOLD_DELIVERY_EVIDENCE_DIR",
                  ),
                  v("workspace"),
                ],
              ),
              obj([("recursive", v(true))]),
            ])
          })
          |> ignore
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [
                  prop(
                    prop(global_value("process"), "env"),
                    "MOONMOLD_DELIVERY_EVIDENCE_DIR",
                  ),
                  v("first-bundle.json"),
                ],
              ),
              prop(reviewed_download, "text"),
            ])
          })
          |> ignore
          let latest_second : V = wait(() => {
            ok(
              sequence([
                workspace,
                v("GET"),
                v(
                  "/api/delivery/" +
                  string(prop(prop(second, "manifest"), "package_id")),
                ),
              ]),
            )
          })
          let latest_download : V = wait(() => {
            call_value(
              workspace,
              v("GET"),
              prop(latest_second, "download_url"),
              undef(),
            )
          })
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [
                  prop(
                    prop(global_value("process"), "env"),
                    "MOONMOLD_DELIVERY_EVIDENCE_DIR",
                  ),
                  v("second-bundle.json"),
                ],
              ),
              prop(latest_download, "text"),
            ])
          })
          |> ignore
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [
                  prop(
                    prop(global_value("process"), "env"),
                    "MOONMOLD_DELIVERY_EVIDENCE_DIR",
                  ),
                  v("preview.svg"),
                ],
              ),
              prop(
                call(prop(bundle, "file_contents"), "find", [
                  v(fn(file : V) -> V {
                    return v(same(prop(file, "name"), v("preview.svg")))
                  }),
                ]),
                "text",
              ),
            ])
          })
          |> ignore
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [
                  prop(
                    prop(global_value("process"), "env"),
                    "MOONMOLD_DELIVERY_EVIDENCE_DIR",
                  ),
                  v("mixed-bundle.json"),
                ],
              ),
              reviewed_third_bytes,
            ])
          })
          |> ignore
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [
                  prop(
                    prop(global_value("process"), "env"),
                    "MOONMOLD_DELIVERY_EVIDENCE_DIR",
                  ),
                  v("cylinder-bundle.json"),
                ],
              ),
              combine(
                call(global_value("JSON"), "stringify", [
                  fourth_bundle,
                  absent,
                  v(2),
                ]),
                v("\n"),
              ),
            ])
          })
          |> ignore
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [
                  prop(
                    prop(global_value("process"), "env"),
                    "MOONMOLD_DELIVERY_EVIDENCE_DIR",
                  ),
                  v("mixed-preview.svg"),
                ],
              ),
              invoke(third_file, [v("preview.svg")]),
            ])
          })
          |> ignore
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [
                  prop(
                    prop(global_value("process"), "env"),
                    "MOONMOLD_DELIVERY_EVIDENCE_DIR",
                  ),
                  v("cylinder-preview.svg"),
                ],
              ),
              invoke(fourth_file, [v("preview.svg")]),
            ])
          })
          |> ignore
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [
                  prop(
                    prop(global_value("process"), "env"),
                    "MOONMOLD_DELIVERY_EVIDENCE_DIR",
                  ),
                  v("replaced-cylinder-bundle.json"),
                ],
              ),
              combine(
                call(global_value("JSON"), "stringify", [
                  fifth_bundle,
                  absent,
                  v(2),
                ]),
                v("\n"),
              ),
            ])
          })
          |> ignore
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_2"), "writeFile"), [
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [
                  prop(
                    prop(global_value("process"), "env"),
                    "MOONMOLD_DELIVERY_EVIDENCE_DIR",
                  ),
                  v("reset-cylinder-bundle.json"),
                ],
              ),
              combine(
                call(global_value("JSON"), "stringify", [
                  sixth_bundle,
                  absent,
                  v(2),
                ]),
                v("\n"),
              ),
            ])
          })
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
