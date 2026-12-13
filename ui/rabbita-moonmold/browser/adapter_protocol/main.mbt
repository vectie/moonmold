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
  obj,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  coalesce,
  then_value,
  default_value,
  type_name,
  scalar,
  throw_value,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_protocol_version : Ref[V] = Ref(undef())

///|
let k_moonsuite_root : Ref[V] = Ref(undef())

///|
let k_allowed_authorities : Ref[V] = Ref(undef())

///|
let k_methods : Ref[V] = Ref(undef())

///|
let k_forbidden_parameter_names : Ref[V] = Ref(undef())

///|
#export_name("ctor__AdapterRejection__Error__3")
pub fn adapter_rejection_init(
  receiver : V,
  code : V,
  message : V,
  input_2 : V,
) -> V {
  let details : V = default_value(input_2, () => obj([]))
  put(receiver, "message", message) |> ignore
  put(receiver, "name", v("AdapterRejection")) |> ignore
  put(receiver, "code", code) |> ignore
  put(receiver, "details", details) |> ignore
  undef()
}

///|
fn canonical_json(value : V) -> V {
  if truthy(
      fallback(v(same(value, absent)), () => {
        v(!same(v(type_name(value)), v("object")))
      }),
    ) {
    return call(global_value("JSON"), "stringify", [value])
  }
  if truthy(call(global_value("Array"), "isArray", [value])) {
    return v(
      "[" +
      string(call(call(value, "map", [v(canonical_json)]), "join", [v(",")])) +
      "]",
    )
  }
  let keys : V = call(call(global_value("Object"), "keys", [value]), "sort", [])
  return v(
    "{" +
    string(
      call(
        call(keys, "map", [
          v(fn(key : V) -> V {
            return v(
              string(call(global_value("JSON"), "stringify", [key])) +
              ":" +
              string(canonical_json(lookup(value, key))),
            )
          }),
        ]),
        "join",
        [v(",")],
      ),
    ) +
    "}",
  )
}

///|
fn digest(value : V) -> V {
  return v(
    "sha256:" +
    string(
      call(
        call(
          invoke(prop(prop(api_bindings, "dependency_0"), "createHash"), [
            v("sha256"),
          ]),
          "update",
          [canonical_json(value)],
        ),
        "digest",
        [v("hex")],
      ),
    ),
  )
}

///|
fn assert_identifier(value : V, field : V) -> V {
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
      make(prop(api_bindings, "AdapterRejection"), [
        v("invalid-identity"),
        v(string(field) + " is missing or malformed"),
        obj([("field", field)]),
      ]),
    )
  }
  undef()
}

///|
fn inspect_parameter_names(value : V, arg_1 : V) -> V {
  let trail : V = default_value(arg_1, () => sequence([]))
  if truthy(
      fallback(v(same(value, absent)), () => {
        v(!same(v(type_name(value)), v("object")))
      }),
    ) {
    return undef()
  }
  if truthy(call(global_value("Array"), "isArray", [value])) {
    call(value, "forEach", [
      v(fn(item : V, index : V) -> V {
        return inspect_parameter_names(
          item,
          sequence(
            spread([
              v(call(global_value("Array"), "from", [trail])),
              sequence([index]),
            ]).cast(),
          ),
        )
      }),
    ])
    |> ignore
    return undef()
  }
  for element_2041 in entries(call(global_value("Object"), "entries", [value])) {
    let group_2041 : V = element_2041
    let key : V = opt(group_2041, "0")
    let child : V = opt(group_2041, "1")
    if truthy(call(k_forbidden_parameter_names.val, "test", [key])) {
      return throw_value(
        make(prop(api_bindings, "AdapterRejection"), [
          v("unrestricted-script-surface"),
          v(
            "parameter " +
            string(
              call(
                sequence(
                  spread([
                    v(call(global_value("Array"), "from", [trail])),
                    sequence([key]),
                  ]).cast(),
                ),
                "join",
                [v(".")],
              ),
            ) +
            " is forbidden",
          ),
        ]),
      )
    }
    inspect_parameter_names(
      child,
      sequence(
        spread([
          v(call(global_value("Array"), "from", [trail])),
          sequence([key]),
        ]).cast(),
      ),
    )
    |> ignore
  }
  undef()
}

///|
fn assert_workspace_root(root : V) -> V {
  if truthy(
      fallback(
        fallback(v(!same(v(type_name(root)), v("string"))), () => {
          call(root, "includes", [v("\u0000")])
        }),
        () => {
          v(
            !truthy(
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "isAbsolute",
                [root],
              ),
            ),
          )
        },
      ),
    ) {
    return throw_value(
      make(prop(api_bindings, "AdapterRejection"), [
        v("workspace-boundary"),
        v("workspace root must be an absolute canonical path"),
        obj([("root", root)]),
      ]),
    )
  }
  let resolved : V = call(
    prop(prop(api_bindings, "dependency_2"), "default"),
    "resolve",
    [root],
  )
  if truthy(
      fallback(
        fallback(v(!same(resolved, root)), () => {
          v(
            same(
              resolved,
              prop(
                call(
                  prop(prop(api_bindings, "dependency_2"), "default"),
                  "parse",
                  [resolved],
                ),
                "root",
              ),
            ),
          )
        }),
        () => {
          call(root, "endsWith", [
            prop(prop(prop(api_bindings, "dependency_2"), "default"), "sep"),
          ])
        },
      ),
    ) {
    return throw_value(
      make(prop(api_bindings, "AdapterRejection"), [
        v("workspace-boundary"),
        v("workspace root must be non-root and canonical"),
        obj([("root", root)]),
      ]),
    )
  }
  return resolved
}

///|
fn require_supported_path(candidate : V) -> V {
  if truthy(
      then_value(v(same(v(type_name(candidate)), v("string"))), () => {
        call(
          make(global_value("RegExp"), [v("\\.blend\\d*(?:\\/|$)"), v("i")]),
          "test",
          [candidate],
        )
      }),
    ) {
    return throw_value(
      make(prop(api_bindings, "AdapterRejection"), [
        v("unsupported-format"),
        v(
          ".blend projects are unsupported. Use a building plan or native scene JSON.",
        ),
      ]),
    )
  }
  undef()
}

///|
fn resolve_scoped_path(root : V, candidate : V) -> V {
  require_supported_path(candidate) |> ignore
  let resolved_root : V = assert_workspace_root(root)
  if truthy(
      fallback(v(!same(v(type_name(candidate)), v("string"))), () => {
        call(candidate, "includes", [v("\u0000")])
      }),
    ) {
    return throw_value(
      make(prop(api_bindings, "AdapterRejection"), [
        v("workspace-boundary"),
        v("output path is malformed"),
      ]),
    )
  }
  let resolved : V = call(
    prop(prop(api_bindings, "dependency_2"), "default"),
    "resolve",
    [candidate],
  )
  if truthy(
      v(
        !truthy(
          call(resolved, "startsWith", [
            v(
              string(resolved_root) +
              string(
                prop(prop(prop(api_bindings, "dependency_2"), "default"), "sep"),
              ),
            ),
          ]),
        ),
      ),
    ) {
    return throw_value(
      make(prop(api_bindings, "AdapterRejection"), [
        v("workspace-boundary"),
        v("output path escapes the declared workspace"),
        obj([("root", resolved_root), ("candidate", candidate)]),
      ]),
    )
  }
  return resolved
}

///|
fn validate_envelope(envelope : V) -> V {
  if truthy(
      fallback(
        fallback(v(!truthy(envelope)), () => {
          v(!same(v(type_name(envelope)), v("object")))
        }),
        () => call(global_value("Array"), "isArray", [envelope]),
      ),
    ) {
    return throw_value(
      make(prop(api_bindings, "AdapterRejection"), [
        v("invalid-request"),
        v("request envelope must be an object"),
      ]),
    )
  }
  for
    field in entries(
      sequence([
        v("projectId"),
        v("sessionId"),
        v("modelId"),
        v("requestId"),
        v("idempotencyKey"),
      ]),
    ) {
    assert_identifier(lookup(envelope, field), field) |> ignore
  }
  if truthy(
      fallback(
        v(
          !same(
            v(type_name(prop(envelope, "expectedParentDigest"))),
            v("string"),
          ),
        ),
        () => v(!truthy(prop(envelope, "expectedParentDigest"))),
      ),
    ) {
    return throw_value(
      make(prop(api_bindings, "AdapterRejection"), [
        v("invalid-parent"),
        v("expectedParentDigest is required"),
      ]),
    )
  }
  assert_workspace_root(prop(envelope, "workspaceRoot")) |> ignore
  if truthy(
      fallback(
        fallback(
          v(
            !truthy(
              call(global_value("Number"), "isSafeInteger", [
                prop(envelope, "deadlineMs"),
              ]),
            ),
          ),
          () => v(number(prop(envelope, "deadlineMs")) <= 0.0),
        ),
        () => v(number(prop(envelope, "deadlineMs")) > 120000.0),
      ),
    ) {
    return throw_value(
      make(prop(api_bindings, "AdapterRejection"), [
        v("invalid-deadline"),
        v("deadlineMs must be between 1 and 120000"),
      ]),
    )
  }
  if truthy(
      v(
        !truthy(
          call(k_allowed_authorities.val, "has", [prop(envelope, "authority")]),
        ),
      ),
    ) {
    return throw_value(
      make(prop(api_bindings, "AdapterRejection"), [
        v("authority-exceeded"),
        v("MoonMold does not accept external or physical authority"),
        obj([("authority", prop(envelope, "authority"))]),
      ]),
    )
  }
  if truthy(v(!truthy(call(k_methods.val, "has", [prop(envelope, "method")])))) {
    return throw_value(
      make(prop(api_bindings, "AdapterRejection"), [
        v("unsupported-method"),
        v("operation is not in the semantic allowlist"),
        obj([("method", prop(envelope, "method"))]),
      ]),
    )
  }
  if truthy(
      fallback(
        fallback(v(!truthy(prop(envelope, "params"))), () => {
          v(!same(v(type_name(prop(envelope, "params"))), v("object")))
        }),
        () => call(global_value("Array"), "isArray", [prop(envelope, "params")]),
      ),
    ) {
    return throw_value(
      make(prop(api_bindings, "AdapterRejection"), [
        v("invalid-parameters"),
        v("params must be an object"),
      ]),
    )
  }
  inspect_parameter_names(prop(envelope, "params"), undef()) |> ignore
  validate_method_parameters(
    prop(envelope, "method"),
    prop(envelope, "params"),
    prop(envelope, "workspaceRoot"),
  )
  |> ignore
  return invoke(global_value("structuredClone"), [envelope])
}

///|
fn positive(value : V, field : V) -> V {
  if truthy(
      fallback(v(!truthy(call(global_value("Number"), "isFinite", [value]))), () => {
        v(number(value) <= 0.0)
      }),
    ) {
    return throw_value(
      make(prop(api_bindings, "AdapterRejection"), [
        v("invalid-geometry"),
        v(string(field) + " must be positive"),
        obj([("field", field), ("value", value)]),
      ]),
    )
  }
  undef()
}

///|
fn object_id(value : V, arg_1 : V) -> V {
  let field : V = default_value(arg_1, () => v("objectId"))
  assert_identifier(value, field) |> ignore
  undef()
}

///|
fn assert_exact_keys(params : V, allowed : V) -> V {
  let extras : V = call(
    call(global_value("Object"), "keys", [params]),
    "filter",
    [
      v(fn(key : V) -> V { return v(!truthy(call(allowed, "includes", [key]))) }),
    ],
  )
  if truthy(v(scalar(extras, "length") > 0.0)) {
    return throw_value(
      make(prop(api_bindings, "AdapterRejection"), [
        v("unexpected-parameter"),
        v("semantic operations reject undeclared parameters"),
        obj([("extras", call(extras, "sort", []))]),
      ]),
    )
  }
  undef()
}

///|
fn validate_method_parameters(method_value : V, params : V, root : V) -> V {
  let variant_code = method_value
  if same(variant_code, v("capability.discover")) ||
    same(variant_code, v("scene.validate")) {
    assert_exact_keys(params, sequence([])) |> ignore
  } else if same(variant_code, v("scene.create-model")) {
    assert_exact_keys(
      params,
      sequence([v("name"), v("units"), v("coordinateFrame")]),
    )
    |> ignore
    assert_identifier(prop(params, "name"), v("name")) |> ignore
    if truthy(
        v(
          !truthy(
            call(sequence([v("mm"), v("cm"), v("m")]), "includes", [
              prop(params, "units"),
            ]),
          ),
        ),
      ) {
      return throw_value(
        make(prop(api_bindings, "AdapterRejection"), [
          v("missing-scale"),
          v("units must be mm, cm, or m"),
        ]),
      )
    }
    if truthy(
        v(
          !truthy(
            call(
              sequence([v("z-up-right-handed"), v("y-up-right-handed")]),
              "includes",
              [prop(params, "coordinateFrame")],
            ),
          ),
        ),
      ) {
      return throw_value(
        make(prop(api_bindings, "AdapterRejection"), [
          v("invalid-coordinate-frame"),
          v("coordinateFrame is unsupported"),
        ]),
      )
    }
  } else if same(variant_code, v("scene.create-box")) {
    assert_exact_keys(
      params,
      sequence([v("objectId"), v("widthMm"), v("depthMm"), v("heightMm")]),
    )
    |> ignore
    object_id(prop(params, "objectId"), undef()) |> ignore
    positive(prop(params, "widthMm"), v("widthMm")) |> ignore
    positive(prop(params, "depthMm"), v("depthMm")) |> ignore
    positive(prop(params, "heightMm"), v("heightMm")) |> ignore
  } else if same(variant_code, v("scene.create-cylinder")) {
    assert_exact_keys(
      params,
      sequence([v("objectId"), v("radiusMm"), v("heightMm"), v("sides")]),
    )
    |> ignore
    object_id(prop(params, "objectId"), undef()) |> ignore
    positive(prop(params, "radiusMm"), v("radiusMm")) |> ignore
    positive(prop(params, "heightMm"), v("heightMm")) |> ignore
    if truthy(
        fallback(
          fallback(
            v(
              !truthy(
                call(global_value("Number"), "isSafeInteger", [
                  prop(params, "sides"),
                ]),
              ),
            ),
            () => v(number(prop(params, "sides")) < 8.0),
          ),
          () => v(number(prop(params, "sides")) > 256.0),
        ),
      ) {
      return throw_value(
        make(prop(api_bindings, "AdapterRejection"), [
          v("invalid-geometry"),
          v("sides must be an integer from 8 through 256"),
        ]),
      )
    }
  } else if same(variant_code, v("scene.set-transform")) {
    assert_exact_keys(
      params,
      sequence([v("objectId"), v("xMm"), v("yMm"), v("zMm")]),
    )
    |> ignore
    object_id(prop(params, "objectId"), undef()) |> ignore
    for field in entries(sequence([v("xMm"), v("yMm"), v("zMm")])) {
      if truthy(
          v(
            !truthy(
              call(global_value("Number"), "isFinite", [lookup(params, field)]),
            ),
          ),
        ) {
        return throw_value(
          make(prop(api_bindings, "AdapterRejection"), [
            v("invalid-transform"),
            v(string(field) + " must be finite"),
          ]),
        )
      }
    }
  } else if same(variant_code, v("scene.assign-material")) {
    assert_exact_keys(params, sequence([v("objectId"), v("materialId")]))
    |> ignore
    object_id(prop(params, "objectId"), undef()) |> ignore
    assert_identifier(prop(params, "materialId"), v("materialId")) |> ignore
  } else if same(variant_code, v("scene.boolean-subtract")) {
    assert_exact_keys(params, sequence([v("targetId"), v("cutterId")]))
    |> ignore
    object_id(prop(params, "targetId"), v("targetId")) |> ignore
    object_id(prop(params, "cutterId"), v("cutterId")) |> ignore
    if truthy(v(same(prop(params, "targetId"), prop(params, "cutterId")))) {
      return throw_value(
        make(prop(api_bindings, "AdapterRejection"), [
          v("invalid-geometry"),
          v("boolean operands must be distinct"),
        ]),
      )
    }
  } else if same(variant_code, v("representation.export")) {
    assert_exact_keys(params, sequence([v("representation"), v("outputPath")]))
    |> ignore
    if truthy(
        v(
          !truthy(
            call(
              sequence([
                v("editable-source"),
                v("engineering"),
                v("presentation"),
                v("simulation"),
                v("manufacturing-candidate"),
              ]),
              "includes",
              [prop(params, "representation")],
            ),
          ),
        ),
      ) {
      return throw_value(
        make(prop(api_bindings, "AdapterRejection"), [
          v("invalid-representation"),
          v("representation is unsupported"),
        ]),
      )
    }
    resolve_scoped_path(root, prop(params, "outputPath")) |> ignore
  } else {
    return throw_value(
      make(prop(api_bindings, "AdapterRejection"), [
        v("unsupported-method"),
        v("operation is not in the semantic allowlist"),
      ]),
    )
  }
  undef()
}

///|
fn request_fingerprint(envelope : V) -> V {
  return digest(
    obj([
      ("protocol", k_protocol_version.val),
      ("projectId", prop(envelope, "projectId")),
      ("sessionId", prop(envelope, "sessionId")),
      ("modelId", prop(envelope, "modelId")),
      ("expectedParentDigest", prop(envelope, "expectedParentDigest")),
      ("workspaceRoot", prop(envelope, "workspaceRoot")),
      ("method", prop(envelope, "method")),
      ("params", prop(envelope, "params")),
      ("authority", prop(envelope, "authority")),
    ]),
  )
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  k_protocol_version.val = v("moonmold.semantic.v1")
  k_moonsuite_root.val = coalesce(
    prop(prop(global_value("process"), "env"), "MOONSUITE_ROOT"),
    () => {
      call(prop(prop(api_bindings, "dependency_2"), "default"), "join", [
        call(prop(prop(api_bindings, "dependency_1"), "default"), "homedir", []),
        v("moonsuite"),
      ])
    },
  )
  k_allowed_authorities.val = make(global_value("Set"), [
    sequence([
      v("observe"),
      v("cognitive-maintenance"),
      v("sandbox-execution"),
      v("workspace-mutation"),
    ]),
  ])
  k_methods.val = make(global_value("Set"), [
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
  ])
  k_forbidden_parameter_names.val = make(global_value("RegExp"), [
    v("(script|python|shell|eval|expression|command|code)"),
    v("i"),
  ])
  obj([
    ("PROTOCOL_VERSION", k_protocol_version.val),
    ("MOONSUITE_ROOT", k_moonsuite_root.val),
    ("ALLOWED_AUTHORITIES", k_allowed_authorities.val),
    ("METHODS", k_methods.val),
    ("canonicalJson", v(canonical_json)),
    ("digest", v(digest)),
    ("assertWorkspaceRoot", v(assert_workspace_root)),
    ("requireSupportedPath", v(require_supported_path)),
    ("resolveScopedPath", v(resolve_scoped_path)),
    ("validateEnvelope", v(validate_envelope)),
    ("validateMethodParameters", v(validate_method_parameters)),
    ("requestFingerprint", v(request_fingerprint)),
  ])
}
