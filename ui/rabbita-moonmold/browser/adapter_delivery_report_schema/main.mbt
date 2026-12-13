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
  lookup,
  truthy,
  number,
  same,
  combine,
  obj,
  merge,
  fallback,
  then_value,
  type_name,
  absent,
}

///|
let string_value : Ref[V] = Ref(undef())

///|
let boolean : Ref[V] = Ref(undef())

///|
let finite : Ref[V] = Ref(undef())

///|
let integer : Ref[V] = Ref(undef())

///|
let count : Ref[V] = Ref(undef())

///|
let positive : Ref[V] = Ref(undef())

///|
let literal : Ref[V] = Ref(undef())

///|
let pattern : Ref[V] = Ref(undef())

///|
let id : Ref[V] = Ref(undef())

///|
let digest : Ref[V] = Ref(undef())

///|
let package_id : Ref[V] = Ref(undef())

///|
let nullable : Ref[V] = Ref(undef())

///|
let array : Ref[V] = Ref(undef())

///|
let record : Ref[V] = Ref(undef())

///|
let backend : Ref[V] = Ref(undef())

///|
let qualification : Ref[V] = Ref(undef())

///|
let finding : Ref[V] = Ref(undef())

///|
let evidence : Ref[V] = Ref(undef())

///|
let receipt : Ref[V] = Ref(undef())

///|
let result_value : Ref[V] = Ref(undef())

///|
let primitive_fields : Ref[V] = Ref(undef())

///|
let box : Ref[V] = Ref(undef())

///|
let sides : Ref[V] = Ref(undef())

///|
let cylinder : Ref[V] = Ref(undef())

///|
let primitive : Ref[V] = Ref(undef())

///|
let changed : Ref[V] = Ref(undef())

///|
let change : Ref[V] = Ref(undef())

///|
let tessellation : Ref[V] = Ref(undef())

///|
let loss_fields : Ref[V] = Ref(undef())

///|
let loss : Ref[V] = Ref(undef())

///|
let triple : Ref[V] = Ref(undef())

///|
let bounds : Ref[V] = Ref(undef())

///|
let validation_fields : Ref[V] = Ref(undef())

///|
let validation : Ref[V] = Ref(undef())

///|
fn supported_delivery_report(name : V, value : V, manifest : V) -> V {
  if truthy(v(same(name, v("change-report.json")))) {
    return invoke(change.val, [value])
  }
  if truthy(v(same(name, v("loss-report.json")))) {
    return then_value(invoke(loss.val, [value]), () => {
      v(same(prop(value, "source_digest"), prop(manifest, "source_digest")))
    })
  }
  if truthy(
      fallback(v(!same(name, v("validation.json"))), () => {
        v(!truthy(invoke(validation.val, [value])))
      }),
    ) {
    return v(false)
  }
  let r : V = prop(value, "adapter_receipt")
  let output : V = prop(value, "adapter_result")
  return then_value(
    then_value(
      then_value(
        then_value(
          then_value(
            v(
              same(
                prop(value, "source_digest"),
                prop(manifest, "source_digest"),
              ),
            ),
            () => v(same(prop(r, "attempt_id"), prop(manifest, "attempt_id"))),
          ),
          () => {
            v(same(prop(output, "attempt_id"), prop(manifest, "attempt_id")))
          },
        ),
        () => {
          v(
            same(
              prop(output, "output_digest"),
              prop(manifest, "receipt_digest"),
            ),
          )
        },
      ),
      () => v(same(prop(output, "request_id"), prop(r, "request_id"))),
    ),
    () => v(same(prop(output, "idempotency_key"), prop(r, "idempotency_key"))),
  )
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  string_value.val = v(fn(v_value : V) -> V {
    return v(same(v(type_name(v_value)), v("string")))
  })
  boolean.val = v(fn(v_value : V) -> V {
    return v(same(v(type_name(v_value)), v("boolean")))
  })
  finite.val = v(fn(v_value : V) -> V {
    return then_value(v(same(v(type_name(v_value)), v("number"))), () => {
      call(global_value("Number"), "isFinite", [v_value])
    })
  })
  integer.val = v(fn(v_value : V) -> V {
    return then_value(
      then_value(call(global_value("Number"), "isInteger", [v_value]), () => {
        v(number(v_value) >= -2147483648.0)
      }),
      () => v(number(v_value) <= 2147483647.0),
    )
  })
  count.val = v(fn(v_value : V) -> V {
    return then_value(invoke(integer.val, [v_value]), () => {
      v(number(v_value) >= 0.0)
    })
  })
  positive.val = v(fn(v_value : V) -> V {
    return then_value(invoke(integer.val, [v_value]), () => {
      v(number(v_value) > 0.0)
    })
  })
  literal.val = @host.wrap_method(fn(_receiver : V, args_list : V) -> V {
    let values : V = @host.call(args_list, "slice", [@host.v(0)])
    return v(fn(v_value : V) -> V { return call(values, "includes", [v_value]) })
  })
  pattern.val = v(fn(re : V) -> V {
    return v(fn(v_value : V) -> V {
      return then_value(invoke(string_value.val, [v_value]), () => {
        call(re, "test", [v_value])
      })
    })
  })
  id.val = invoke(pattern.val, [
    make(global_value("RegExp"), [
      v("^[a-zA-Z0-9][a-zA-Z0-9._:-]{0,127}$"),
      v(""),
    ]),
  ])
  digest.val = invoke(pattern.val, [
    make(global_value("RegExp"), [v("^sha256:[a-f0-9]{64}$"), v("")]),
  ])
  package_id.val = invoke(pattern.val, [
    make(global_value("RegExp"), [v("^delivery-[a-f0-9]{64}$"), v("")]),
  ])
  nullable.val = v(fn(check : V) -> V {
    return v(fn(v_value : V) -> V {
      return fallback(v(same(v_value, absent)), () => invoke(check, [v_value]))
    })
  })
  array.val = v(fn(check : V) -> V {
    return v(fn(v_value : V) -> V {
      return then_value(call(global_value("Array"), "isArray", [v_value]), () => {
        call(v_value, "every", [check])
      })
    })
  })
  record.val = v(fn(fields : V) -> V {
    return v(fn(v_value : V) -> V {
      return then_value(
        then_value(
          then_value(
            then_value(v(!same(v_value, absent)), () => {
              v(same(v(type_name(v_value)), v("object")))
            }),
            () => v(!truthy(call(global_value("Array"), "isArray", [v_value]))),
          ),
          () => {
            v(
              same(
                prop(call(global_value("Object"), "keys", [v_value]), "length"),
                prop(call(global_value("Object"), "keys", [fields]), "length"),
              ),
            )
          },
        ),
        () => {
          call(call(global_value("Object"), "entries", [fields]), "every", [
            v(fn(arg_0 : V) -> V {
              let group_1230 : V = arg_0
              let key : V = opt(group_1230, "0")
              let check : V = opt(group_1230, "1")
              return then_value(
                call(global_value("Object"), "hasOwn", [v_value, key]),
                () => invoke(check, [lookup(v_value, key)]),
              )
            }),
          ])
        },
      )
    })
  })
  backend.val = invoke(record.val, [
    obj([
      ("mode", invoke(literal.val, [v("deterministic-mock-reference")])),
      ("evidence_class", invoke(literal.val, [v("fixture-reference-only")])),
      ("blender_evidence", invoke(literal.val, [v(false)])),
      ("production_qualified", invoke(literal.val, [v(false)])),
    ]),
  ])
  qualification.val = invoke(record.val, [
    obj([
      (
        "selected_backend",
        invoke(literal.val, [v("deterministic-mock-reference")]),
      ),
      ("evidence_class", invoke(literal.val, [v("fixture-reference-only")])),
      ("production_qualified", invoke(literal.val, [v(false)])),
      ("blender_evidence", invoke(literal.val, [v(false)])),
      ("physical_authority", invoke(literal.val, [v(false)])),
    ]),
  ])
  finding.val = invoke(record.val, [
    obj([
      ("code", string_value.val),
      ("severity", invoke(literal.val, [v("Info"), v("Warning"), v("Error")])),
      ("message", string_value.val),
      ("criterion", string_value.val),
    ]),
  ])
  evidence.val = invoke(record.val, [
    obj([
      ("validator", string_value.val),
      ("validator_version", string_value.val),
      ("subject_digest", string_value.val),
      ("accepted", boolean.val),
      ("findings", invoke(array.val, [finding.val])),
    ]),
  ])
  receipt.val = invoke(record.val, [
    obj([
      (
        "contract_id",
        invoke(literal.val, [v("moonmold.spatial-operation-receipt.v1")]),
      ),
      (
        "operation_ref",
        invoke(literal.val, [v("moonmold/spatial.operation.execute@0.2.0")]),
      ),
      ("request_id", string_value.val),
      ("source_request_id", string_value.val),
      ("attempt_id", id.val),
      ("idempotency_key", string_value.val),
      ("outcome", invoke(literal.val, [v("applied")])),
      ("before_digest", string_value.val),
      ("after_digest", string_value.val),
      ("claim_ceiling", invoke(literal.val, [v("digital-artifact")])),
      ("physical_authority", invoke(literal.val, [v(false)])),
      ("artifacts", invoke(array.val, [string_value.val])),
      ("changed_objects", invoke(array.val, [string_value.val])),
      ("warnings", invoke(array.val, [string_value.val])),
      ("validation_evidence", evidence.val),
      ("backend_qualification", qualification.val),
      ("review_required", boolean.val),
      (
        "reconciliation",
        invoke(record.val, [
          obj([
            ("supported", invoke(literal.val, [v(true)])),
            ("state", invoke(literal.val, [v("terminal")])),
          ]),
        ]),
      ),
    ]),
  ])
  result_value.val = invoke(record.val, [
    obj([
      ("result_id", string_value.val),
      ("request_id", string_value.val),
      ("attempt_id", id.val),
      ("idempotency_key", string_value.val),
      ("product_id", invoke(literal.val, [v("moonmold")])),
      ("external_job_id", string_value.val),
      ("status", invoke(literal.val, [v("succeeded")])),
      ("output_digest", digest.val),
      ("output_artifacts", invoke(array.val, [string_value.val])),
      ("error_kind", string_value.val),
      ("compensable", boolean.val),
      ("recorded_at", string_value.val),
    ]),
  ])
  primitive_fields.val = obj([
    ("object_id", id.val),
    (
      "translation_mm",
      invoke(record.val, [
        obj([("x", integer.val), ("y", integer.val), ("z", integer.val)]),
      ]),
    ),
    ("material_id", invoke(nullable.val, [id.val])),
  ])
  box.val = invoke(record.val, [
    merge([
      obj([]),
      primitive_fields.val,
      obj([
        ("kind", invoke(literal.val, [v("box")])),
        (
          "dimensions_mm",
          invoke(record.val, [
            obj([
              ("width", positive.val),
              ("depth", positive.val),
              ("height", positive.val),
            ]),
          ]),
        ),
      ]),
    ]),
  ])
  sides.val = v(fn(v_value : V) -> V {
    return then_value(
      then_value(invoke(integer.val, [v_value]), () => v(number(v_value) >= 8.0)),
      () => v(number(v_value) <= 256.0),
    )
  })
  cylinder.val = invoke(record.val, [
    merge([
      obj([]),
      primitive_fields.val,
      obj([
        ("kind", invoke(literal.val, [v("cylinder")])),
        (
          "dimensions_mm",
          invoke(record.val, [
            obj([("radius", positive.val), ("height", positive.val)]),
          ]),
        ),
        ("sides", sides.val),
      ]),
    ]),
  ])
  primitive.val = v(fn(v_value : V) -> V {
    return fallback(invoke(box.val, [v_value]), () => {
      invoke(cylinder.val, [v_value])
    })
  })
  changed.val = v(fn(v_value : V) -> V {
    return then_value(
      then_value(
        invoke(
          invoke(record.val, [
            obj([
              ("object_id", id.val),
              ("before", primitive.val),
              ("after", primitive.val),
            ]),
          ]),
          [v_value],
        ),
        () => {
          v(
            same(
              prop(prop(v_value, "before"), "object_id"),
              prop(v_value, "object_id"),
            ),
          )
        },
      ),
      () => {
        v(
          same(
            prop(prop(v_value, "after"), "object_id"),
            prop(v_value, "object_id"),
          ),
        )
      },
    )
  })
  change.val = v(fn(v_value : V) -> V {
    return then_value(
      invoke(
        invoke(record.val, [
          obj([
            (
              "contract_id",
              invoke(literal.val, [v("moonmold.digital-change-report.v1")]),
            ),
            ("previous_package_id", invoke(nullable.val, [package_id.val])),
            ("previous_source_digest", invoke(nullable.val, [digest.val])),
            ("added", invoke(array.val, [id.val])),
            ("removed", invoke(array.val, [id.val])),
            ("changed", invoke(array.val, [changed.val])),
            (
              "review_required_for_this_revision",
              invoke(literal.val, [v(true)]),
            ),
            (
              "prior_files_and_reviews_preserved",
              invoke(literal.val, [v(true)]),
            ),
            ("physical_authority", invoke(literal.val, [v(false)])),
          ]),
        ]),
        [v_value],
      ),
      () => {
        v(
          same(
            v(same(prop(v_value, "previous_package_id"), absent)),
            v(same(prop(v_value, "previous_source_digest"), absent)),
          ),
        )
      },
    )
  })
  tessellation.val = v(fn(v_value : V) -> V {
    return then_value(
      then_value(
        invoke(
          invoke(record.val, [
            obj([
              ("object_id", id.val),
              ("radius_mm", positive.val),
              ("height_mm", positive.val),
              ("sides", sides.val),
              ("vertex_count", positive.val),
              ("face_count", positive.val),
              ("cap_topology", invoke(literal.val, [v("two-ngons")])),
              ("side_topology", invoke(literal.val, [v("quads")])),
              ("axis", invoke(literal.val, [v("+Z")])),
              (
                "phase",
                invoke(literal.val, [v("+X, counterclockwise viewed from +Z")]),
              ),
              (
                "max_radial_deviation_mm",
                v(fn(n : V) -> V {
                  return then_value(invoke(finite.val, [n]), () => {
                    v(number(n) >= 0.0)
                  })
                }),
              ),
              ("physical_tolerance_qualified", invoke(literal.val, [v(false)])),
            ]),
          ]),
          [v_value],
        ),
        () => {
          v(
            same(
              prop(v_value, "vertex_count"),
              v(number(prop(v_value, "sides")) * 2.0),
            ),
          )
        },
      ),
      () => {
        v(
          same(
            prop(v_value, "face_count"),
            combine(prop(v_value, "sides"), v(2)),
          ),
        )
      },
    )
  })
  loss_fields.val = obj([
    (
      "contract_id",
      invoke(literal.val, [v("moonmold.representation-loss-report.v1")]),
    ),
    ("source_digest", digest.val),
    ("backend", backend.val),
    ("physical_authority", invoke(literal.val, [v(false)])),
    ("representation", invoke(literal.val, [v("presentation")])),
    ("lineage_relation", invoke(literal.val, [v("styled-from")])),
    ("units", invoke(literal.val, [v("mm"), v("cm"), v("m")])),
    ("coordinate_frame", invoke(literal.val, [v("z-up-right-handed")])),
    ("conversion", string_value.val),
    ("known_losses", invoke(array.val, [string_value.val])),
  ])
  loss.val = v(fn(v_value : V) -> V {
    return fallback(invoke(invoke(record.val, [loss_fields.val]), [v_value]), () => {
      invoke(
        invoke(record.val, [
          merge([
            obj([]),
            loss_fields.val,
            obj([
              ("cylinder_tessellation", invoke(array.val, [tessellation.val])),
            ]),
          ]),
        ]),
        [v_value],
      )
    })
  })
  triple.val = v(fn(v_value : V) -> V {
    return then_value(invoke(invoke(array.val, [finite.val]), [v_value]), () => {
      v(same(prop(v_value, "length"), v(3)))
    })
  })
  bounds.val = v(fn(v_value : V) -> V {
    return then_value(
      invoke(
        invoke(record.val, [
          obj([
            ("min", triple.val),
            ("max", triple.val),
            ("units", invoke(literal.val, [v("mm")])),
            ("coordinate_frame", invoke(literal.val, [v("z-up-right-handed")])),
          ]),
        ]),
        [v_value],
      ),
      () => {
        call(prop(v_value, "min"), "every", [
          v(fn(n : V, i : V) -> V {
            return v(number(n) <= number(lookup(prop(v_value, "max"), i)))
          }),
        ])
      },
    )
  })
  validation_fields.val = obj([
    (
      "contract_id",
      invoke(literal.val, [v("moonmold.digital-delivery-validation.v1")]),
    ),
    ("source_digest", digest.val),
    ("checked", invoke(array.val, [string_value.val])),
    ("bounds_mm", bounds.val),
    ("box_count", count.val),
    ("constraints_pending_human_review", invoke(array.val, [string_value.val])),
    (
      "review_criteria_pending_human_review",
      invoke(array.val, [string_value.val]),
    ),
    ("adapter_receipt", receipt.val),
    ("adapter_result", result_value.val),
    ("backend", backend.val),
    ("physical_authority", invoke(literal.val, [v(false)])),
  ])
  validation.val = v(fn(v_value : V) -> V {
    return fallback(
      invoke(invoke(record.val, [validation_fields.val]), [v_value]),
      () => {
        then_value(
          invoke(
            invoke(record.val, [
              merge([
                obj([]),
                validation_fields.val,
                obj([
                  ("cylinder_count", count.val),
                  ("object_count", count.val),
                  ("bounds_scope", string_value.val),
                ]),
              ]),
            ]),
            [v_value],
          ),
          () => {
            v(
              same(
                prop(v_value, "object_count"),
                combine(
                  prop(v_value, "box_count"),
                  prop(v_value, "cylinder_count"),
                ),
              ),
            )
          },
        )
      },
    )
  })
  obj([("supportedDeliveryReport", v(supported_delivery_report))])
}
