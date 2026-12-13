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
  fallback,
  coalesce,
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
fn exact_arguments(keys : V, offset : V) -> V {
  let values : V = make(global_value("Map"), [])
  let args : V = call(prop(global_value("process"), "argv"), "slice", [offset])
  for i = v(0)
      truthy(v(number(i) < scalar(args, "length")))
      i = combine(i, v(2)) {
    let key : V = lookup(args, i)
    let value : V = lookup(args, combine(i, v(1)))
    if truthy(
        fallback(
          fallback(
            fallback(v(!truthy(call(keys, "includes", [key]))), () => {
              call(values, "has", [key])
            }),
            () => v(!truthy(value)),
          ),
          () => call(value, "startsWith", [v("--")]),
        ),
      ) {
      return throw_value(
        make(global_value("Error"), [
          combine(
            v("Unexpected, duplicate or incomplete option. Expected "),
            call(keys, "join", [v(", ")]),
          ),
        ]),
      )
    }
    if truthy(v(!same(key, v("--attestor-id")))) {
      invoke(prop(prop(api_bindings, "dependency_2"), "requireSupportedPath"), [
        value,
      ])
      |> ignore
    }
    call(values, "set", [key, value]) |> ignore
  }
  for key in entries(keys) {
    if truthy(v(!truthy(call(values, "has", [key])))) {
      return throw_value(
        make(global_value("Error"), [combine(v("missing "), key)]),
      )
    }
  }
  return v(fn(key : V) -> V { return call(values, "get", [key]) })
}

///|
let command : Ref[V] = Ref(undef())

///|
let subcommand : Ref[V] = Ref(undef())

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  promise(() => {
    command.val = lookup(prop(global_value("process"), "argv"), v(2))
    subcommand.val = lookup(prop(global_value("process"), "argv"), v(3))
    if truthy(
        @host.checked(() => {
          v(
            !truthy(
              call(
                sequence([
                  v("build"),
                  v("native-build"),
                  v("reference-build"),
                  v("flow-adapter"),
                ]),
                "includes",
                [command.val],
              ),
            ),
          )
        }),
      ) {
      @host.checked(() => {
        call(prop(global_value("process"), "stderr"), "write", [
          v(
            "usage: moonmold <build|native-build|reference-build|flow-adapter execute|flow-adapter attest> [options]\n",
          ),
        ])
      })
      |> ignore
      @host.checked(() => put(global_value("process"), "exitCode", v(2)))
      |> ignore
    } else {
      let attempted = wrap_async(() => {
        let argument : V = @host.checked(() => {
          if truthy(v(!same(command.val, v("flow-adapter")))) {
            exact_arguments(
              sequence([v("--input"), v("--output"), v("--workspace-root")]),
              v(3),
            )
          } else {
            exact_arguments(
              sequence(
                spread([
                  sequence([v("--workspace")]),
                  sequence([v("--request")]),
                  sequence([v("--result")]),
                  v(
                    call(global_value("Array"), "from", [
                      if truthy(v(same(subcommand.val, v("execute")))) {
                        sequence([v("--artifact")])
                      } else {
                        sequence([
                          v("--attestation"),
                          v("--attestor-id"),
                          v("--draft"),
                          v("--final"),
                        ])
                      },
                    ]),
                  ),
                ]).cast(),
              ),
              v(4),
            )
          }
        })
        if truthy(v(same(command.val, v("reference-build")))) {
          let report : V = wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_0"), "runBuildingExperiment"),
              [
                obj([
                  ("inputPath", invoke(argument, [v("--input")])),
                  ("outputRoot", invoke(argument, [v("--output")])),
                  ("workspaceRoot", invoke(argument, [v("--workspace-root")])),
                ]),
              ],
            )
          })
          @host.checked(() => {
            call(prop(global_value("process"), "stdout"), "write", [
              v(
                string(
                  call(global_value("JSON"), "stringify", [
                    obj([
                      ("accepted", prop(prop(report, "output"), "accepted")),
                      ("planId", prop(prop(report, "input"), "planId")),
                      (
                        "finalSceneDigest",
                        prop(prop(report, "output"), "finalSceneDigest"),
                      ),
                      (
                        "operationCount",
                        prop(prop(report, "output"), "operationCount"),
                      ),
                      ("procedureId", prop(report, "procedureId")),
                    ]),
                    absent,
                    v(2),
                  ]),
                ) +
                "\n",
              ),
            ])
          })
          |> ignore
          if truthy(v(!truthy(prop(prop(report, "output"), "accepted")))) {
            @host.checked(() => put(global_value("process"), "exitCode", v(1)))
            |> ignore
          }
        } else if truthy(
            fallback(v(same(command.val, v("build"))), () => {
              v(same(command.val, v("native-build")))
            }),
          ) {
          let evidence : V = wait(() => {
            invoke(
              prop(prop(api_bindings, "dependency_1"), "runNativeBuilding"),
              [
                obj([
                  ("inputPath", invoke(argument, [v("--input")])),
                  ("outputRoot", invoke(argument, [v("--output")])),
                  ("workspaceRoot", invoke(argument, [v("--workspace-root")])),
                ]),
              ],
            )
          })
          @host.checked(() => {
            call(prop(global_value("process"), "stdout"), "write", [
              v(
                string(
                  call(global_value("JSON"), "stringify", [
                    obj([
                      ("accepted", prop(evidence, "accepted")),
                      ("outcome", prop(evidence, "outcome")),
                      ("evidenceClass", prop(evidence, "evidenceClass")),
                      ("planId", prop(evidence, "planId")),
                      ("objectCount", prop(evidence, "objectCount")),
                      (
                        "outputs",
                        call(global_value("Object"), "keys", [
                          prop(evidence, "outputs"),
                        ]),
                      ),
                      ("physicalEffects", prop(evidence, "physicalEffects")),
                    ]),
                    absent,
                    v(2),
                  ]),
                ) +
                "\n",
              ),
            ])
          })
          |> ignore
          if truthy(v(!truthy(prop(evidence, "accepted")))) {
            @host.checked(() => put(global_value("process"), "exitCode", v(1)))
            |> ignore
          }
        } else if truthy(v(same(subcommand.val, v("execute")))) {
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "executeFlow"), [
              obj([
                ("workspace", invoke(argument, [v("--workspace")])),
                ("requestRef", invoke(argument, [v("--request")])),
                ("resultRef", invoke(argument, [v("--result")])),
                ("draftRef", invoke(argument, [v("--artifact")])),
              ]),
            ])
          })
          |> ignore
        } else if truthy(v(same(subcommand.val, v("attest")))) {
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_3"), "attestFlow"), [
              obj([
                ("workspace", invoke(argument, [v("--workspace")])),
                ("requestRef", invoke(argument, [v("--request")])),
                ("resultRef", invoke(argument, [v("--result")])),
                ("attestationRef", invoke(argument, [v("--attestation")])),
                ("attestorId", invoke(argument, [v("--attestor-id")])),
                ("draftRef", invoke(argument, [v("--draft")])),
                ("finalRef", invoke(argument, [v("--final")])),
              ]),
            ])
          })
          |> ignore
        } else {
          return @host.reject(
            make(global_value("Error"), [
              v("flow-adapter requires execute or attest"),
            ]),
          )
        }
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          @host.checked(() => {
            call(prop(global_value("process"), "stderr"), "write", [
              v(
                string(
                  call(global_value("JSON"), "stringify", [
                    obj([
                      ("accepted", v(false)),
                      (
                        "code",
                        coalesce(prop(error_value, "code"), () => {
                          v("unexpected-error")
                        }),
                      ),
                      ("message", prop(error_value, "message")),
                    ]),
                  ]),
                ) +
                "\n",
              ),
            ])
          })
          |> ignore
          @host.checked(() => put(global_value("process"), "exitCode", v(1)))
          |> ignore
        }
      }
    }
    obj([])
  })
}
