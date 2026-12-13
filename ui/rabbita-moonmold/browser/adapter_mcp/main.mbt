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
  number,
  same,
  obj,
  merge,
  sequence,
  fallback,
  coalesce,
  then_value,
  default_value,
  optional_method,
  type_name,
  wait,
  promise,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
fn create_mcp_handler(arg_0 : V) -> V {
  let runtime : V = default_value(arg_0, () => {
    make(prop(prop(api_bindings, "dependency_1"), "SemanticAdapterRuntime"), [])
  })
  let cancellations : V = make(global_value("Map"), [])
  return v(fn(message : V) -> V {
    promise(() => {
      let id : V = coalesce(opt(message, "id"), () => absent)
      let attempted = wrap_async(() => {
        if truthy(v(!same(opt(message, "jsonrpc"), v("2.0")))) {
          return @host.reject(
            make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
              v("invalid-jsonrpc"),
              v("jsonrpc must equal 2.0"),
            ]),
          )
        }
        if truthy(v(same(prop(message, "method"), v("initialize")))) {
          return @host.checked(() => {
            obj([
              ("jsonrpc", v("2.0")),
              ("id", id),
              (
                "result",
                obj([
                  ("protocolVersion", v("2025-06-18")),
                  (
                    "serverInfo",
                    obj([("name", v("moonmold")), ("version", v("0.1.0"))]),
                  ),
                  ("capabilities", obj([("tools", obj([]))])),
                  (
                    "moonmoldProtocol",
                    prop(prop(api_bindings, "dependency_0"), "PROTOCOL_VERSION"),
                  ),
                  ("runtimeCapabilities", call(runtime, "capabilities", [])),
                  ("initialSceneDigest", prop(runtime, "sceneDigest")),
                ]),
              ),
            ])
          })
        }
        if truthy(
            v(same(prop(message, "method"), v("notifications/cancelled"))),
          ) {
          @host.checked(() => {
            optional_method(
              call(cancellations, "get", [
                opt(prop(message, "params"), "requestId"),
              ]),
              "abort",
              [],
            )
          })
          |> ignore
          return absent
        }
        if truthy(v(same(prop(message, "method"), v("tools/list")))) {
          return obj([
            ("jsonrpc", v("2.0")),
            ("id", id),
            (
              "result",
              obj([
                (
                  "tools",
                  sequence([
                    obj([
                      ("name", v("moonmold_semantic_operation")),
                      (
                        "description",
                        v(
                          "Execute one governed, allowlisted MoonMold semantic operation",
                        ),
                      ),
                      (
                        "inputSchema",
                        obj([
                          ("type", v("object")),
                          (
                            "properties",
                            obj([
                              ("projectId", obj([("type", v("string"))])),
                              ("sessionId", obj([("type", v("string"))])),
                              ("modelId", obj([("type", v("string"))])),
                              ("requestId", obj([("type", v("string"))])),
                              ("idempotencyKey", obj([("type", v("string"))])),
                              (
                                "expectedParentDigest",
                                obj([("type", v("string"))]),
                              ),
                              ("workspaceRoot", obj([("type", v("string"))])),
                              (
                                "deadlineMs",
                                obj([
                                  ("type", v("integer")),
                                  ("minimum", v(1)),
                                  ("maximum", v(120000)),
                                ]),
                              ),
                              (
                                "authority",
                                obj([
                                  ("type", v("string")),
                                  (
                                    "enum",
                                    sequence([
                                      v("observe"),
                                      v("cognitive-maintenance"),
                                      v("sandbox-execution"),
                                      v("workspace-mutation"),
                                    ]),
                                  ),
                                ]),
                              ),
                              (
                                "method",
                                obj([
                                  ("type", v("string")),
                                  (
                                    "enum",
                                    sequence([
                                      v("capability.discover"),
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
                                ]),
                              ),
                              ("params", obj([("type", v("object"))])),
                            ]),
                          ),
                          (
                            "required",
                            sequence([
                              v("projectId"),
                              v("sessionId"),
                              v("modelId"),
                              v("requestId"),
                              v("idempotencyKey"),
                              v("expectedParentDigest"),
                              v("workspaceRoot"),
                              v("deadlineMs"),
                              v("authority"),
                              v("method"),
                              v("params"),
                            ]),
                          ),
                          ("additionalProperties", v(false)),
                        ]),
                      ),
                    ]),
                    obj([
                      ("name", v("moonmold_native_building")),
                      (
                        "description",
                        v(
                          "Build editable MoonMold CAD, 3MF, GLB, STL and a preview from a local building plan",
                        ),
                      ),
                      (
                        "inputSchema",
                        obj([
                          ("type", v("object")),
                          (
                            "properties",
                            obj([
                              ("requestId", obj([("type", v("string"))])),
                              ("idempotencyKey", obj([("type", v("string"))])),
                              ("workspaceRoot", obj([("type", v("string"))])),
                              ("inputPath", obj([("type", v("string"))])),
                              ("outputRoot", obj([("type", v("string"))])),
                              (
                                "timeoutMs",
                                obj([
                                  ("type", v("integer")),
                                  ("minimum", v(1)),
                                  ("maximum", v(300000)),
                                ]),
                              ),
                              (
                                "authority",
                                obj([
                                  ("type", v("string")),
                                  ("enum", sequence([v("workspace-mutation")])),
                                ]),
                              ),
                            ]),
                          ),
                          (
                            "required",
                            sequence([
                              v("requestId"),
                              v("idempotencyKey"),
                              v("workspaceRoot"),
                              v("inputPath"),
                              v("outputRoot"),
                              v("timeoutMs"),
                              v("authority"),
                            ]),
                          ),
                          ("additionalProperties", v(false)),
                        ]),
                      ),
                    ]),
                  ]),
                ),
              ]),
            ),
          ])
        }
        if truthy(v(!same(prop(message, "method"), v("tools/call")))) {
          return @host.reject(
            make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
              v("unsupported-mcp-method"),
              v("only initialize, tools/list, and tools/call are available"),
            ]),
          )
        }
        if truthy(
            then_value(
              v(
                !same(
                  opt(prop(message, "params"), "name"),
                  v("moonmold_semantic_operation"),
                ),
              ),
              () => {
                v(
                  !same(
                    opt(prop(message, "params"), "name"),
                    v("moonmold_native_building"),
                  ),
                )
              },
            ),
          ) {
          return @host.reject(
            make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
              v("unsupported-tool"),
              v("tool is not allowlisted"),
            ]),
          )
        }
        let mut receipt : V = undef()
        if truthy(
            v(
              same(
                prop(prop(message, "params"), "name"),
                v("moonmold_semantic_operation"),
              ),
            ),
          ) {
          ({
            receipt = wait(() => {
              call(runtime, "execute", [
                prop(prop(message, "params"), "arguments"),
              ])
            })
            receipt
          })
          |> ignore
        } else {
          let args : V = prop(prop(message, "params"), "arguments")
          if truthy(
              @host.checked(() => {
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
                                    fallback(v(!truthy(args)), () => {
                                      v(!same(v(type_name(args)), v("object")))
                                    }),
                                    () => {
                                      v(
                                        !same(
                                          v(type_name(prop(args, "requestId"))),
                                          v("string"),
                                        ),
                                      )
                                    },
                                  ),
                                  () => {
                                    v(
                                      !same(
                                        v(
                                          type_name(
                                            prop(args, "idempotencyKey"),
                                          ),
                                        ),
                                        v("string"),
                                      ),
                                    )
                                  },
                                ),
                                () => {
                                  v(
                                    !same(
                                      v(type_name(prop(args, "workspaceRoot"))),
                                      v("string"),
                                    ),
                                  )
                                },
                              ),
                              () => {
                                v(
                                  !same(
                                    v(type_name(prop(args, "inputPath"))),
                                    v("string"),
                                  ),
                                )
                              },
                            ),
                            () => {
                              v(
                                !same(
                                  v(type_name(prop(args, "outputRoot"))),
                                  v("string"),
                                ),
                              )
                            },
                          ),
                          () => {
                            v(
                              !truthy(
                                call(global_value("Number"), "isSafeInteger", [
                                  prop(args, "timeoutMs"),
                                ]),
                              ),
                            )
                          },
                        ),
                        () => v(number(prop(args, "timeoutMs")) < 1.0),
                      ),
                      () => v(number(prop(args, "timeoutMs")) > 300000.0),
                    ),
                    () => {
                      v(!same(prop(args, "authority"), v("workspace-mutation")))
                    },
                  ),
                  () => {
                    call(call(global_value("Object"), "keys", [args]), "some", [
                      v(fn(key : V) -> V {
                        return v(
                          !truthy(
                            call(
                              sequence([
                                v("requestId"),
                                v("idempotencyKey"),
                                v("workspaceRoot"),
                                v("inputPath"),
                                v("outputRoot"),
                                v("timeoutMs"),
                                v("authority"),
                              ]),
                              "includes",
                              [key],
                            ),
                          ),
                        )
                      }),
                    ])
                  },
                )
              }),
            ) {
            return @host.reject(
              make(
                prop(prop(api_bindings, "dependency_0"), "AdapterRejection"),
                [
                  v("invalid-native-request"),
                  v("native building request does not match its exact schema"),
                ],
              ),
            )
          }
          let controller : V = @host.checked(() => {
            make(global_value("AbortController"), [])
          })
          @host.checked(() => call(cancellations, "set", [id, controller]))
          |> ignore
          let attempted = wrap_async(() => {
            let evidence : V = wait(() => {
              invoke(
                prop(prop(api_bindings, "dependency_2"), "runNativeBuilding"),
                [
                  obj([
                    ("workspaceRoot", prop(args, "workspaceRoot")),
                    ("inputPath", prop(args, "inputPath")),
                    ("outputRoot", prop(args, "outputRoot")),
                    ("timeoutMs", prop(args, "timeoutMs")),
                    ("signal", prop(controller, "signal")),
                  ]),
                ],
              )
            })
            @host.checked(() => {
              receipt = obj([
                ("requestId", prop(args, "requestId")),
                ("idempotencyKey", prop(args, "idempotencyKey")),
                ("outcome", prop(evidence, "outcome")),
                ("evidence", evidence),
              ])
              receipt
            })
            |> ignore
            fallthrough
          })
          @host.checked(() => call(cancellations, "delete", [id])) |> ignore
          match attempted {
            Ok(value) => if !same(value, fallthrough) { return value }
            Err(thrown) => return @host.reject(thrown)
          }
        }
        return @host.checked(() => {
          obj([
            ("jsonrpc", v("2.0")),
            ("id", id),
            (
              "result",
              obj([
                (
                  "content",
                  sequence([
                    obj([
                      ("type", v("text")),
                      (
                        "text",
                        call(global_value("JSON"), "stringify", [receipt]),
                      ),
                    ]),
                  ]),
                ),
                ("structuredContent", receipt),
                ("isError", v(false)),
              ]),
            ),
          ])
        })
      })
      match attempted {
        Ok(value) => return value
        Err(thrown) => {
          let error_value = thrown
          let rejection : V = @host.checked(() => {
            if truthy(
                call(
                  prop(
                    prop(prop(api_bindings, "dependency_0"), "AdapterRejection"),
                    "prototype",
                  ),
                  "isPrototypeOf",
                  [error_value],
                ),
              ) {
              error_value
            } else {
              make(
                prop(prop(api_bindings, "dependency_0"), "AdapterRejection"),
                [
                  v("internal-error"),
                  v("adapter failed without exposing backend internals"),
                ],
              )
            }
          })
          return obj([
            ("jsonrpc", v("2.0")),
            ("id", id),
            (
              "error",
              obj([
                ("code", v(-32000.0)),
                ("message", prop(rejection, "message")),
                (
                  "data",
                  obj([
                    ("moonmoldCode", prop(rejection, "code")),
                    ("details", prop(rejection, "details")),
                  ]),
                ),
              ]),
            ),
          ])
        }
      }
    })
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("createMcpHandler", v(create_mcp_handler))])
}
