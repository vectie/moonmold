///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  same,
  obj,
  merge,
  sequence,
  entries,
  spread,
  wait,
  promise,
  scalar,
}

///|
let api_bindings : V = obj([])

///|
let k_repo : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  k_repo.val = call(
    prop(prop(api_bindings, "dependency_2"), "default"),
    "resolve",
    [
      call(prop(prop(api_bindings, "dependency_2"), "default"), "dirname", [
        invoke(prop(prop(api_bindings, "dependency_4"), "fileURLToPath"), [
          prop(prop(api_bindings, "meta"), "url"),
        ]),
      ]),
      v(".."),
    ],
  )
  invoke(prop(prop(api_bindings, "dependency_3"), "default"), [
    v("MoonMold is a self-contained domain pack with its own operator app"),
    v(fn() -> V {
      promise(() => {
        let manifest : V = call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "join",
                [k_repo.val, v("pack.json")],
              ),
              v("utf8"),
            ])
          }),
        ])
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(manifest, "id"),
            v("moonmold"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(manifest, "product_id"),
            v("moonmold"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(manifest, "kind"),
            v("DomainPack"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              prop(manifest, "app_entrypoints"),
              sequence([
                obj([
                  ("id", v("spatial-operator")),
                  ("path", v("ui/rabbita-moonmold")),
                  ("audience", v("spatial-model-operator")),
                ]),
              ]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(scalar(prop(manifest, "tools"), "length") >= 3.0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "ok", [
            v(scalar(prop(manifest, "workflows"), "length") >= 1.0),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(prop(manifest, "tools"), "some", [
              v(fn(tool : V) -> V {
                return v(same(prop(tool, "authority"), v("PhysicalEffect")))
              }),
            ]),
            v(false),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(prop(manifest, "tools"), "every", [
              v(fn(tool : V) -> V {
                return v(same(prop(tool, "owner_product"), v("moonmold")))
              }),
            ]),
            v(true),
          ])
        })
        |> ignore
        let refs : V = @host.checked(() => {
          sequence(
            spread([
              v(
                call(global_value("Array"), "from", [
                  prop(manifest, "book_templates"),
                ]),
              ),
              v(
                call(global_value("Array"), "from", [prop(manifest, "schemas")]),
              ),
              v(
                call(global_value("Array"), "from", [
                  prop(manifest, "workflows"),
                ]),
              ),
              v(call(global_value("Array"), "from", [prop(manifest, "skills")])),
              v(
                call(global_value("Array"), "from", [prop(manifest, "policies")]),
              ),
              v(
                call(global_value("Array"), "from", [
                  prop(manifest, "provider_ports"),
                ]),
              ),
              v(
                call(global_value("Array"), "from", [
                  prop(manifest, "migrations"),
                ]),
              ),
              v(
                call(global_value("Array"), "from", [
                  prop(manifest, "evaluations"),
                ]),
              ),
              sequence([prop(manifest, "uninstall_contract")]),
            ]).cast(),
          )
        })
        for ref_value in entries(refs) {
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "isAbsolute",
                [prop(ref_value, "path")],
              ),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              call(prop(ref_value, "path"), "includes", [v("..")]),
              v(false),
            ])
          })
          |> ignore
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_1"), "access"), [
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "join",
                [k_repo.val, prop(ref_value, "path")],
              ),
            ])
          })
          |> ignore
        }
        for app in entries(prop(manifest, "app_entrypoints")) {
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "isAbsolute",
                [prop(app, "path")],
              ),
              v(false),
            ])
          })
          |> ignore
          @host.checked(() => {
            call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
              call(prop(app, "path"), "includes", [v("..")]),
              v(false),
            ])
          })
          |> ignore
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_1"), "access"), [
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "join",
                [k_repo.val, prop(app, "path")],
              ),
            ])
          })
          |> ignore
        }
        let declaration : V = call(global_value("JSON"), "parse", [
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "join",
                [
                  k_repo.val,
                  v("adapters/moonmold-pack-local-v1.declaration.json"),
                ],
              ),
              v("utf8"),
            ])
          }),
        ])
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            prop(declaration, "protocol"),
            v("moonflow.adapter.v2"),
          ])
        })
        |> ignore
        @host.checked(() => {
          call(
            prop(prop(api_bindings, "dependency_0"), "default"),
            "deepEqual",
            [
              call(prop(declaration, "operations"), "map", [
                v(fn(operation : V) -> V {
                  return prop(operation, "operation_id")
                }),
              ]),
              call(prop(manifest, "tools"), "map", [
                v(fn(tool : V) -> V { return prop(tool, "id") }),
              ]),
            ],
          )
        })
        |> ignore
        @host.checked(() => {
          call(prop(prop(api_bindings, "dependency_0"), "default"), "equal", [
            call(prop(declaration, "operations"), "every", [
              v(fn(operation : V) -> V {
                return prop(operation, "supports_reconcile")
              }),
            ]),
            v(true),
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
