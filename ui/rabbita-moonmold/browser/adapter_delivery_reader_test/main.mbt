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
  then_value,
  default_value,
  type_name,
  wait,
  promise,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let fixture : Ref[V] = Ref(undef())

///|
let root : Ref[V] = Ref(undef())

///|
let id : Ref[V] = Ref(undef())

///|
let sha : Ref[V] = Ref(undef())

///|
fn hashes(directory : V, arg_1 : V, arg_2 : V) -> V {
  promise(() => {
    let prefix : V = default_value(arg_1, () => v(""))
    let result_value : V = default_value(arg_2, () => obj([]))
    for
      item in entries(
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_3"), "readdir"), [
            directory,
            obj([("withFileTypes", v(true))]),
          ])
        }),
      ) {
      let name : V = @host.checked(() => {
        call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
          prefix,
          prop(item, "name"),
        ])
      })
      if truthy(@host.checked(() => call(item, "isDirectory", []))) {
        wait(() => {
          hashes(
            call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
              directory,
              prop(item, "name"),
            ]),
            name,
            result_value,
          )
        })
        |> ignore
      } else {
        put(
          result_value,
          string(name),
          invoke(sha.val, [
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [directory, prop(item, "name")],
                ),
              ])
            }),
          ]),
        )
        |> ignore
      }
    }
    return result_value
  })
}

///|
fn serve(t : V, workspace : V) -> V {
  promise(() => {
    let server : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_7"), "createOperatorServer"), [
        obj([("workspaceRoot", workspace)]),
      ])
    })
    wait(() => {
      make(global_value("Promise"), [
        v(fn(resolve : V) -> V {
          return call(server, "listen", [v(0), v("127.0.0.1"), resolve])
        }),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(t, "after", [
        v(fn() -> V {
          return make(global_value("Promise"), [
            v(fn(resolve : V) -> V {
              call(server, "close", [resolve]) |> ignore
              call(server, "closeAllConnections", []) |> ignore
              undef()
            }),
          ])
        }),
      ])
    })
    |> ignore
    return v(fn(route : V, body : V) -> V {
      promise(() => {
        let response : V = wait(() => {
          invoke(global_value("fetch"), [
            v(
              "http://127.0.0.1:" +
              string(prop(call(server, "address", []), "port")) +
              string(route),
            ),
            if truthy(v(same(body, undef()))) {
              obj([])
            } else {
              obj([
                ("method", v("POST")),
                ("headers", obj([("Content-Type", v("application/json"))])),
                ("body", call(global_value("JSON"), "stringify", [body])),
              ])
            },
          ])
        })
        let text : V = wait(() => call(response, "text", []))
        return @host.checked(() => {
          obj([
            ("status", prop(response, "status")),
            ("text", text),
            (
              "json",
              v(fn() -> V { return call(global_value("JSON"), "parse", [text]) }),
            ),
          ])
        })
      })
    })
  })
}

///|
fn copy(t : V) -> V {
  promise(() => {
    let workspace : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_3"), "mkdtemp"), [
        call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
          call(prop(prop(api_bindings, "dependency_5"), "default"), "tmpdir", []),
          v("mold-reader-"),
        ]),
      ])
    })
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_3"), "cp"), [
        fixture.val,
        workspace,
        obj([("recursive", v(true))]),
      ])
    })
    |> ignore
    @host.checked(() => {
      call(t, "after", [
        v(fn() -> V {
          return invoke(prop(prop(api_bindings, "dependency_3"), "rm"), [
            workspace,
            obj([("recursive", v(true)), ("force", v(true))]),
          ])
        }),
      ])
    })
    |> ignore
    return workspace
  })
}

///|
fn rewritten(workspace : V, name : V, content : V) -> V {
  promise(() => {
    let prior : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_10"), "verifiedDelivery"), [
        workspace,
        id.val,
      ])
    })
    let group_2214 : V = prop(prior, "manifest")
    let _package_id : V = prop(group_2214, "package_id")
    let base : V = without(group_2214, ["package_id"])
    let files : V = @host.checked(() => {
      call(prop(prior, "files"), "map", [
        v(fn(file : V) -> V {
          return if truthy(v(same(prop(file, "name"), name))) {
            merge([
              obj([]),
              file,
              obj([
                ("text", content),
                ("bytes", call(global_value("Buffer"), "byteLength", [content])),
                ("sha256", invoke(sha.val, [content])),
              ]),
            ])
          } else {
            file
          }
        }),
      ])
    })
    @host.checked(() => {
      put(
        base,
        "files",
        call(files, "map", [
          v(fn(arg_0 : V) -> V {
            let group_2438 : V = arg_0
            let _text : V = prop(group_2438, "text")
            let file : V = without(group_2438, ["text"])
            return file
          }),
        ]),
      )
    })
    |> ignore
    let next : V = @host.checked(() => {
      v(
        "delivery-" +
        string(
          call(
            invoke(sha.val, [
              invoke(
                prop(prop(api_bindings, "dependency_8"), "canonicalJson"),
                [base],
              ),
            ]),
            "slice",
            [v(7)],
          ),
        ),
      )
    })
    let directory : V = @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
        workspace,
        root.val,
        v("deliveries"),
        next,
      ])
    })
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_3"), "mkdir"), [
        directory,
        obj([("recursive", v(true))]),
      ])
    })
    |> ignore
    for file in entries(files) {
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_3"), "writeFile"), [
          call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
            directory,
            prop(file, "name"),
          ]),
          prop(file, "text"),
        ])
      })
      |> ignore
    }
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_3"), "writeFile"), [
        call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
          directory,
          v("manifest.json"),
        ]),
        call(global_value("JSON"), "stringify", [
          merge([obj([]), base, obj([("package_id", next)])]),
        ]),
      ])
    })
    |> ignore
    return next
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  fixture.val = invoke(
    prop(prop(api_bindings, "dependency_6"), "fileURLToPath"),
    [
      make(global_value("URL"), [
        v("../fixtures/reader-workspace"),
        prop(prop(api_bindings, "meta"), "url"),
      ]),
    ],
  )
  root.val = v(".moonsuite/products/moonmold")
  id.val = v(
    "delivery-0fdcfc3d7688f03bbea847145c9480f6a33d886a7aa9b5200a3b7fda715d80a5",
  )
  sha.val = v(fn(v_value : V) -> V {
    return v(
      "sha256:" +
      string(
        call(
          call(
            invoke(prop(prop(api_bindings, "dependency_2"), "createHash"), [
              v("sha256"),
            ]),
            "update",
            [v_value],
          ),
          "digest",
          [v("hex")],
        ),
      ),
    )
  })
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "real HTTP retained reader verifies exact member downloads and never changes package, scene, reviews or journal",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let workspace : V = wait(() => copy(t))
        let get_value : V = wait(() => serve(t, workspace))
        let retained : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_10"), "verifiedDelivery"),
            [workspace, id.val],
          )
        })
        let review : V = wait(() => {
          invoke(get_value, [
            v("/api/review"),
            obj([
              ("attempt_id", prop(prop(retained, "manifest"), "attempt_id")),
              ("delivery_id", id.val),
              ("delivery_digest", prop(retained, "manifest_digest")),
              ("reviewer", v("Synthetic reader-test reviewer")),
              ("decision", v("request-changes")),
              (
                "notes",
                v("Automated fixture, not customer or human acceptance"),
              ),
            ]),
          ])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(review, "status"),
            v(200),
            prop(review, "text"),
          ])
        })
        |> ignore
        let before : V = wait(() => hashes(workspace, undef(), undef()))
        let response : V = wait(() => {
          invoke(get_value, [v("/api/delivery/" + string(id.val))])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(response, "status"),
            v(200),
            prop(response, "text"),
          ])
        })
        |> ignore
        let projection : V = @host.checked(() => call(response, "json", []))
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(projection, "stale"),
            v(true),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(projection, "reports"), "length"),
            v(3),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(projection, "review_status"),
            v("request-changes"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(prop(projection, "reviews"), "length"),
            v(1),
          ])
        })
        |> ignore
        let snapshots : V = sequence([projection])
        for report in entries(prop(projection, "reports")) {
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(report, "status"),
              v("available"),
              prop(report, "name"),
            ])
          })
          |> ignore
          let member_value : V = wait(() => {
            invoke(get_value, [
              v(
                "/api/delivery/" +
                string(id.val) +
                "/file/" +
                string(prop(report, "name")),
              ),
            ])
          })
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(member_value, "status"),
              v(200),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              invoke(sha.val, [prop(member_value, "text")]),
              prop(report, "sha256"),
            ])
          })
          |> ignore
          let expected : V = call(
            invoke(
              prop(
                prop(api_bindings, "dependency_9"),
                "readableDeliveryReports",
              ),
              [
                wait(() => {
                  invoke(
                    prop(
                      prop(api_bindings, "dependency_10"),
                      "verifiedDelivery",
                    ),
                    [workspace, id.val],
                  )
                }),
              ],
            ),
            "find",
            [
              v(fn(x : V) -> V {
                return v(same(prop(x, "name"), prop(report, "name")))
              }),
            ],
          )
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [prop(report, "rows"), prop(expected, "rows")],
            )
          })
          |> ignore
        }
        let bundle : V = wait(() => {
          invoke(get_value, [prop(projection, "download_url")])
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(bundle, "status"),
            v(200),
          ])
        })
        |> ignore
        call(prop(prop(api_bindings, "dependency_0"), "default"), "deepEqual", [
          wait(() => hashes(workspace, undef(), undef())),
          before,
        ])
        |> ignore
        if truthy(
            prop(
              prop(global_value("process"), "env"),
              "MOONMOLD_READER_EVIDENCE_DIR",
            ),
          ) {
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "mkdir"), [
              prop(
                prop(global_value("process"), "env"),
                "MOONMOLD_READER_EVIDENCE_DIR",
              ),
              obj([("recursive", v(true))]),
            ])
          })
          |> ignore
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "writeFile"), [
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [
                  prop(
                    prop(global_value("process"), "env"),
                    "MOONMOLD_READER_EVIDENCE_DIR",
                  ),
                  v("http-snapshots.json"),
                ],
              ),
              call(global_value("JSON"), "stringify", [snapshots]),
            ])
          })
          |> ignore
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "writeFile"), [
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [
                  prop(
                    prop(global_value("process"), "env"),
                    "MOONMOLD_READER_EVIDENCE_DIR",
                  ),
                  v("workspace-before.json"),
                ],
              ),
              call(global_value("JSON"), "stringify", [before, absent, v(2)]),
            ])
          })
          |> ignore
          ({
            let pending_item = invoke(
              prop(prop(api_bindings, "dependency_3"), "writeFile"),
              [
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [
                    prop(
                      prop(global_value("process"), "env"),
                      "MOONMOLD_READER_EVIDENCE_DIR",
                    ),
                    v("workspace-after.json"),
                  ],
                ),
                call(global_value("JSON"), "stringify", [
                  wait(() => hashes(workspace, undef(), undef())),
                  absent,
                  v(2),
                ]),
              ],
            )
            wait(() => pending_item)
          })
          |> ignore
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "writeFile"), [
              call(
                prop(prop(api_bindings, "dependency_4"), "default"),
                "join",
                [
                  prop(
                    prop(global_value("process"), "env"),
                    "MOONMOLD_READER_EVIDENCE_DIR",
                  ),
                  v("exact-bundle.json"),
                ],
              ),
              prop(bundle, "text"),
            ])
          })
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "changed dimension, material, position, removed object and mixed primitive fields stay complete",
    ),
    v(fn() -> V {
      promise(() => {
        let delivery : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_10"), "verifiedDelivery"),
            [fixture.val, id.val],
          )
        })
        let source : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [
            prop(
              call(prop(delivery, "files"), "find", [
                v(fn(x : V) -> V {
                  return v(same(prop(x, "name"), v("editable-source.json")))
                }),
              ]),
              "text",
            ),
          ])
        })
        let before : V = @host.checked(() => {
          call(prop(prop(source, "model"), "objects"), "find", [
            v(fn(x : V) -> V { return v(same(prop(x, "kind"), v("box"))) }),
          ])
        })
        let after : V = merge([
          obj([]),
          before,
          obj([
            (
              "dimensions_mm",
              merge([
                obj([]),
                prop(before, "dimensions_mm"),
                obj([("width", v(1234))]),
              ]),
            ),
            (
              "translation_mm",
              obj([("x", v(-999.0)), ("y", v(2)), ("z", v(3))]),
            ),
            ("material_id", v("revised-material")),
          ]),
        ])
        let report : V = @host.checked(() => {
          merge([
            obj([]),
            call(global_value("JSON"), "parse", [
              prop(
                call(prop(delivery, "files"), "find", [
                  v(fn(x : V) -> V {
                    return v(same(prop(x, "name"), v("change-report.json")))
                  }),
                ]),
                "text",
              ),
            ]),
            obj([
              ("removed", sequence([v("cylinder-b")])),
              (
                "changed",
                sequence([
                  obj([
                    ("object_id", prop(before, "object_id")),
                    ("before", before),
                    ("after", after),
                  ]),
                ]),
              ),
            ]),
          ])
        })
        let files : V = @host.checked(() => {
          call(prop(delivery, "files"), "map", [
            v(fn(file : V) -> V {
              return if truthy(
                  v(same(prop(file, "name"), v("change-report.json"))),
                ) {
                merge([
                  obj([]),
                  file,
                  obj([
                    ("text", call(global_value("JSON"), "stringify", [report])),
                  ]),
                ])
              } else {
                file
              }
            }),
          ])
        })
        let result_value : V = @host.checked(() => {
          lookup(
            invoke(
              prop(
                prop(api_bindings, "dependency_9"),
                "readableDeliveryReports",
              ),
              [merge([obj([]), delivery, obj([("files", files)])])],
            ),
            v(0),
          )
        })
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(result_value, "status"),
            v("available"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              call(prop(result_value, "rows"), "find", [
                v(fn(x : V) -> V {
                  return v(
                    same(
                      prop(x, "label"),
                      v("changed.0.after.dimensions_mm.width"),
                    ),
                  )
                }),
              ]),
              "value",
            ),
            v("1234"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              call(prop(result_value, "rows"), "find", [
                v(fn(x : V) -> V {
                  return v(
                    same(prop(x, "label"), v("changed.0.after.material_id")),
                  )
                }),
              ]),
              "value",
            ),
            prop(after, "material_id"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              call(prop(result_value, "rows"), "find", [
                v(fn(x : V) -> V {
                  return v(same(prop(x, "label"), v("removed.0")))
                }),
              ]),
              "value",
            ),
            v("cylinder-b"),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "malformed unsupported hostile and overbound retained reports fail interpretation but keep exact HTTP downloads",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let workspace : V = wait(() => copy(t))
        let get_value : V = wait(() => serve(t, workspace))
        let delivery : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_10"), "verifiedDelivery"),
            [workspace, id.val],
          )
        })
        let loss : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [
            prop(
              call(prop(delivery, "files"), "find", [
                v(fn(x : V) -> V {
                  return v(same(prop(x, "name"), v("loss-report.json")))
                }),
              ]),
              "text",
            ),
          ])
        })
        for
          content in entries(
            sequence([
              v("{"),
              call(global_value("JSON"), "stringify", [
                merge([obj([]), loss, obj([("contract_id", v("future.v2"))])]),
              ]),
              call(global_value("JSON"), "stringify", [
                merge([
                  obj([]),
                  loss,
                  obj([("known_losses", sequence([v(false)]))]),
                ]),
              ]),
              call(global_value("JSON"), "stringify", [
                merge([
                  obj([]),
                  loss,
                  obj([
                    (
                      "known_losses",
                      sequence([call(v("x"), "repeat", [v(16385)])]),
                    ),
                  ]),
                ]),
              ]),
              call(global_value("JSON"), "stringify", [
                merge([
                  obj([]),
                  loss,
                  obj([
                    (
                      "known_losses",
                      call(invoke(global_value("Array"), [v(2100)]), "fill", [
                        v("bounded"),
                      ]),
                    ),
                  ]),
                ]),
              ]),
              call(v(" "), "repeat", [v(262145)]),
            ]),
          ) {
          let selected : V = wait(() => {
            rewritten(workspace, v("loss-report.json"), content)
          })
          let projection : V = call(
            wait(() => {
              invoke(get_value, [v("/api/delivery/" + string(selected))])
            }),
            "json",
            [],
          )
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(lookup(prop(projection, "reports"), v(1)), "status"),
              v("unavailable"),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(
              prop(prop(api_bindings, "dependency_0"), "default"),
              "deepEqual",
              [
                prop(lookup(prop(projection, "reports"), v(1)), "rows"),
                sequence([]),
              ],
            )
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              wait(() => {
                invoke(get_value, [
                  v(
                    "/api/delivery/" +
                    string(selected) +
                    "/file/loss-report.json",
                  ),
                ])
              }),
              "text",
            ),
            content,
          ])
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "missing, altered members and altered manifest reject the entire HTTP response",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        for
          kind in entries(sequence([v("missing"), v("changed"), v("manifest")])) {
          let workspace : V = wait(() => copy(t))
          let get_value : V = wait(() => serve(t, workspace))
          let directory : V = @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
              workspace,
              root.val,
              v("deliveries"),
              id.val,
            ])
          })
          if truthy(v(same(kind, v("missing")))) {
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "rm"), [
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [directory, v("validation.json")],
                ),
              ])
            })
            |> ignore
          }
          if truthy(v(same(kind, v("changed")))) {
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "writeFile"), [
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [directory, v("validation.json")],
                ),
                v("{}"),
              ])
            })
            |> ignore
          }
          if truthy(v(same(kind, v("manifest")))) {
            let manifest : V = call(global_value("JSON"), "parse", [
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
                  call(
                    prop(prop(api_bindings, "dependency_4"), "default"),
                    "join",
                    [directory, v("manifest.json")],
                  ),
                  v("utf8"),
                ])
              }),
            ])
            ({
              let prior = prop(manifest, "brief_revision")
              put(
                manifest,
                "brief_revision",
                combine(prop(manifest, "brief_revision"), v(1)),
              )
              |> ignore
              prior
            })
            |> ignore
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "writeFile"), [
                call(
                  prop(prop(api_bindings, "dependency_4"), "default"),
                  "join",
                  [directory, v("manifest.json")],
                ),
                call(global_value("JSON"), "stringify", [manifest]),
              ])
            })
            |> ignore
          }
          let response : V = wait(() => {
            invoke(get_value, [v("/api/delivery/" + string(id.val))])
          })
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
              prop(call(response, "json", []), "reports"),
              undef(),
            ])
          })
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(prop(prop(api_bindings, "dependency_1"), "default"), [
    v(
      "closed historical nested schemas reject each wrong-shaped field over real HTTP and preserve exact downloads",
    ),
    v(fn(t : V) -> V {
      promise(() => {
        let workspace : V = wait(() => copy(t))
        let get_value : V = wait(() => serve(t, workspace))
        let delivery : V = wait(() => {
          invoke(
            prop(prop(api_bindings, "dependency_10"), "verifiedDelivery"),
            [workspace, id.val],
          )
        })
        let member_value : V = v(fn(name : V) -> V {
          return call(global_value("JSON"), "parse", [
            prop(
              call(prop(delivery, "files"), "find", [
                v(fn(x : V) -> V { return v(same(prop(x, "name"), name)) }),
              ]),
              "text",
            ),
          ])
        })
        let validation : V = @host.checked(() => {
          invoke(member_value, [v("validation.json")])
        })
        @host.checked(() => {
          put(
            prop(prop(validation, "adapter_receipt"), "validation_evidence"),
            "findings",
            call(sequence([v("Info"), v("Warning"), v("Error")]), "map", [
              v(fn(severity : V) -> V {
                return obj([
                  ("code", v("synthetic-finding")),
                  ("severity", severity),
                  ("message", v("<script>hostile()</script> & 中文")),
                  ("criterion", v("Recorded fixture criterion")),
                ])
              }),
            ]),
          )
        })
        |> ignore
        @host.checked(() => {
          put(
            prop(validation, "adapter_receipt"),
            "changed_objects",
            sequence([v("primary-mass")]),
          )
        })
        |> ignore
        let source : V = @host.checked(() => {
          invoke(member_value, [v("editable-source.json")])
        })
        let group_9285 : V = @host.checked(() => {
          sequence([
            call(prop(prop(source, "model"), "objects"), "find", [
              v(fn(x : V) -> V {
                return v(same(prop(x, "kind"), v("cylinder")))
              }),
            ]),
            call(prop(prop(source, "model"), "objects"), "find", [
              v(fn(x : V) -> V { return v(same(prop(x, "kind"), v("box"))) }),
            ]),
          ])
        })
        let cylinder : V = opt(group_9285, "0")
        let box : V = opt(group_9285, "1")
        let changes : V = @host.checked(() => {
          merge([
            obj([]),
            invoke(member_value, [v("change-report.json")]),
            obj([
              ("previous_package_id", id.val),
              (
                "previous_source_digest",
                prop(prop(delivery, "manifest"), "source_digest"),
              ),
              ("added", sequence([v("new-object")])),
              ("removed", sequence([v("removed-object")])),
              (
                "changed",
                sequence([
                  obj([
                    ("object_id", prop(box, "object_id")),
                    ("before", box),
                    (
                      "after",
                      merge([
                        obj([]),
                        box,
                        obj([
                          ("material_id", absent),
                          (
                            "dimensions_mm",
                            obj([
                              ("width", v(11)),
                              ("depth", v(22)),
                              ("height", v(33)),
                            ]),
                          ),
                        ]),
                      ]),
                    ),
                  ]),
                  obj([
                    ("object_id", prop(cylinder, "object_id")),
                    ("before", cylinder),
                    (
                      "after",
                      merge([obj([]), cylinder, obj([("sides", v(32))])]),
                    ),
                  ]),
                ]),
              ),
            ]),
          ])
        })
        let loss : V = @host.checked(() => {
          invoke(member_value, [v("loss-report.json")])
        })
        @host.checked(() => {
          call(prop(loss, "known_losses"), "push", [
            v("<img src=x onerror=\"hostile()\"> complete retained text"),
          ])
        })
        |> ignore
        let legacy : V = @host.checked(() => {
          invoke(global_value("structuredClone"), [validation])
        })
        @host.checked(() => {
          call(global_value("Reflect"), "deleteProperty", [
            legacy,
            v("cylinder_count"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(global_value("Reflect"), "deleteProperty", [
            legacy,
            v("object_count"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(global_value("Reflect"), "deleteProperty", [
            legacy,
            v("bounds_scope"),
          ])
        })
        |> ignore
        let legacy_loss : V = @host.checked(() => {
          invoke(global_value("structuredClone"), [loss])
        })
        @host.checked(() => {
          call(global_value("Reflect"), "deleteProperty", [
            legacy_loss,
            v("cylinder_tessellation"),
          ])
        })
        |> ignore
        let supported : V = sequence([
          sequence([v("validation.json"), validation]),
          sequence([v("validation.json"), legacy]),
          sequence([v("change-report.json"), changes]),
          sequence([v("loss-report.json"), loss]),
          sequence([v("loss-report.json"), legacy_loss]),
        ])
        let bridge_snapshots : V = sequence([])
        for element_10427 in entries(supported) {
          let group_10427 : V = element_10427
          let name : V = opt(group_10427, "0")
          let value : V = opt(group_10427, "1")
          let text : V = @host.checked(() => {
            call(global_value("JSON"), "stringify", [value])
          })
          let selected : V = wait(() => rewritten(workspace, name, text))
          let projection : V = call(
            wait(() => {
              invoke(get_value, [v("/api/delivery/" + string(selected))])
            }),
            "json",
            [],
          )
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              prop(
                call(prop(projection, "reports"), "find", [
                  v(fn(x : V) -> V { return v(same(prop(x, "name"), name)) }),
                ]),
                "status",
              ),
              v("available"),
              name,
            ])
          })
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              wait(() => {
                invoke(get_value, [
                  v(
                    "/api/delivery/" +
                    string(selected) +
                    "/file/" +
                    string(name),
                  ),
                ])
              }),
              "text",
            ),
            text,
          ])
          |> ignore
          if truthy(v(!same(name, v("loss-report.json")))) {
            @host.checked(() => call(bridge_snapshots, "push", [projection]))
            |> ignore
          }
        }
        let mut cases : V = v(0)
        let wrong_values : V = v(fn(value : V) -> V {
          if truthy(v(same(value, absent))) {
            return sequence([sequence([]), v(1)])
          }
          if truthy(call(global_value("Array"), "isArray", [value])) {
            return sequence([obj([("wrong", v("not an array"))])])
          }
          if truthy(v(same(v(type_name(value)), v("object")))) {
            return sequence([sequence([])])
          }
          if truthy(v(same(v(type_name(value)), v("string")))) {
            return sequence([sequence([value]), v(false)])
          }
          if truthy(v(same(v(type_name(value)), v("number")))) {
            return sequence([invoke(global_value("String"), [value]), absent])
          }
          return sequence([invoke(global_value("String"), [value]), v(1)])
        })
        let mut paths : V = undef()
        paths = v(fn(value : V, arg_1 : V) -> V {
          let path : V = default_value(arg_1, () => sequence([]))
          return sequence(
            spread([
              v(
                call(global_value("Array"), "from", [
                  if truthy(prop(path, "length")) {
                    sequence([sequence([path, value])])
                  } else {
                    sequence([])
                  },
                ]),
              ),
              v(
                call(global_value("Array"), "from", [
                  if truthy(
                      then_value(v(!same(value, absent)), () => {
                        v(same(v(type_name(value)), v("object")))
                      }),
                    ) {
                    call(
                      call(global_value("Object"), "entries", [value]),
                      "flatMap",
                      [
                        v(fn(arg_0 : V) -> V {
                          let group_11416 : V = arg_0
                          let key : V = opt(group_11416, "0")
                          let child : V = opt(group_11416, "1")
                          return invoke(paths, [
                            child,
                            sequence(
                              spread([
                                v(call(global_value("Array"), "from", [path])),
                                sequence([key]),
                              ]).cast(),
                            ),
                          ])
                        }),
                      ],
                    )
                  } else {
                    sequence([])
                  },
                ]),
              ),
            ]).cast(),
          )
        })
        for element_11487 in entries(supported) {
          let group_11487 : V = element_11487
          let name : V = opt(group_11487, "0")
          let valid : V = opt(group_11487, "1")
          for element_11532 in entries(invoke(paths, [valid])) {
            let group_11532 : V = element_11532
            let path : V = opt(group_11532, "0")
            let value : V = opt(group_11532, "1")
            for wrong in entries(invoke(wrong_values, [value])) {
              let malformed : V = @host.checked(() => {
                invoke(global_value("structuredClone"), [valid])
              })
              let mut target : V = malformed
              for key in entries(call(path, "slice", [v(0), v(-1.0)])) {
                @host.checked(() => {
                  target = lookup(target, key)
                  target
                })
                |> ignore
              }
              @host.checked(() => {
                put(target, string(call(path, "at", [v(-1.0)])), wrong)
              })
              |> ignore
              let text : V = @host.checked(() => {
                call(global_value("JSON"), "stringify", [malformed])
              })
              let selected : V = wait(() => rewritten(workspace, name, text))
              let response : V = wait(() => {
                invoke(get_value, [v("/api/delivery/" + string(selected))])
              })
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [prop(response, "status"), v(200), prop(response, "text")],
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  prop(prop(api_bindings, "dependency_0"), "default"),
                  "equal",
                  [
                    prop(
                      call(
                        prop(call(response, "json", []), "reports"),
                        "find",
                        [
                          v(fn(x : V) -> V {
                            return v(same(prop(x, "name"), name))
                          }),
                        ],
                      ),
                      "status",
                    ),
                    v("unavailable"),
                    v(string(name) + ":" + string(call(path, "join", [v(".")]))),
                  ],
                )
              })
              |> ignore
              call(
                prop(prop(api_bindings, "dependency_0"), "default"),
                "equal",
                [
                  prop(
                    wait(() => {
                      invoke(get_value, [
                        v(
                          "/api/delivery/" +
                          string(selected) +
                          "/file/" +
                          string(name),
                        ),
                      ])
                    }),
                    "text",
                  ),
                  text,
                ],
              )
              |> ignore
              ({
                let prior = cases
                ({
                  cases = combine(cases, v(1))
                  cases
                })
                |> ignore
                prior
              })
              |> ignore
            }
          }
        }
        for
          malformed in entries(
            sequence([
              merge([
                obj([]),
                legacy,
                obj([("object_count", v("bad")), ("bounds_scope", v(false))]),
              ]),
              merge([obj([]), legacy, obj([("cylinder_count", v(1))])]),
              merge([
                obj([]),
                legacy,
                obj([("bounds_scope", v("unsupported partial variant"))]),
              ]),
              merge([obj([]), validation, obj([("future_extension", v(true))])]),
              merge([
                obj([]),
                validation,
                obj([
                  (
                    "adapter_result",
                    merge([
                      obj([]),
                      prop(validation, "adapter_result"),
                      obj([("future_extension", v(true))]),
                    ]),
                  ),
                ]),
              ]),
              merge([
                obj([]),
                validation,
                obj([
                  (
                    "adapter_receipt",
                    merge([
                      obj([]),
                      prop(validation, "adapter_receipt"),
                      obj([
                        (
                          "validation_evidence",
                          merge([
                            obj([]),
                            prop(
                              prop(validation, "adapter_receipt"),
                              "validation_evidence",
                            ),
                            obj([
                              (
                                "findings",
                                sequence([
                                  obj([
                                    ("code", v("bad")),
                                    ("severity", v("PASSED")),
                                    ("message", v("bad")),
                                    ("criterion", v("bad")),
                                  ]),
                                ]),
                              ),
                            ]),
                          ]),
                        ),
                      ]),
                    ]),
                  ),
                ]),
              ]),
            ]),
          ) {
          let text : V = @host.checked(() => {
            call(global_value("JSON"), "stringify", [malformed])
          })
          let selected : V = wait(() => {
            rewritten(workspace, v("validation.json"), text)
          })
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              lookup(
                prop(
                  call(
                    wait(() => {
                      invoke(get_value, [v("/api/delivery/" + string(selected))])
                    }),
                    "json",
                    [],
                  ),
                  "reports",
                ),
                v(2),
              ),
              "status",
            ),
            v("unavailable"),
          ])
          |> ignore
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(
              wait(() => {
                invoke(get_value, [
                  v(
                    "/api/delivery/" +
                    string(selected) +
                    "/file/validation.json",
                  ),
                ])
              }),
              "text",
            ),
            text,
          ])
          |> ignore
          ({
            let prior = cases
            ({
              cases = combine(cases, v(1))
              cases
            })
            |> ignore
            prior
          })
          |> ignore
        }
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(number(cases) > 300.0),
          ])
        })
        |> ignore
        if truthy(
            prop(
              prop(global_value("process"), "env"),
              "MOONMOLD_READER_EVIDENCE_DIR",
            ),
          ) {
          let filename : V = @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_4"), "default"), "join", [
              prop(
                prop(global_value("process"), "env"),
                "MOONMOLD_READER_EVIDENCE_DIR",
              ),
              v("http-snapshots.json"),
            ])
          })
          let initial : V = call(global_value("JSON"), "parse", [
            wait(() => {
              invoke(prop(prop(api_bindings, "dependency_3"), "readFile"), [
                filename,
                v("utf8"),
              ])
            }),
          ])
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "writeFile"), [
              filename,
              call(global_value("JSON"), "stringify", [
                sequence(
                  spread([
                    v(call(global_value("Array"), "from", [initial])),
                    v(call(global_value("Array"), "from", [bridge_snapshots])),
                  ]).cast(),
                ),
              ]),
            ])
          })
          |> ignore
        }
        @host.checked(() => {
          call(global_value("console"), "log", [
            v(
              "MOONMOLD_READER_NESTED_HTTP_MUTATIONS=" +
              string(cases) +
              "; supported variants=" +
              string(prop(supported, "length")),
            ),
          ])
        })
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  obj([])
}
