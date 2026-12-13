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
  type_name,
  scalar,
  throw_value,
}

///|
let api_bindings : V = obj([])

///|
let reject : Ref[V] = Ref(undef())

///|
fn distribute_reference_layout(input : V) -> V {
  let fields : V = sequence([v("layout"), v("instance_ids"), v("axis")])
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(v(!truthy(input)), () => {
              v(!same(v(type_name(input)), v("object")))
            }),
            () => call(global_value("Array"), "isArray", [input]),
          ),
          () => {
            v(
              !same(
                prop(call(global_value("Object"), "keys", [input]), "length"),
                prop(fields, "length"),
              ),
            )
          },
        ),
        () => {
          v(
            !truthy(
              call(fields, "every", [
                v(fn(key : V) -> V {
                  return call(global_value("Object"), "hasOwn", [input, key])
                }),
              ]),
            ),
          )
        },
      ),
    ) {
    invoke(reject.val, [v("Expected exactly layout, instance_ids and axis")])
    |> ignore
  }
  let axis : V = call(sequence([v("x"), v("y"), v("z")]), "indexOf", [
    prop(input, "axis"),
  ])
  if truthy(v(number(axis) < 0.0)) {
    invoke(reject.val, [v("axis must be x, y or z")]) |> ignore
  }
  let ids : V = prop(input, "instance_ids")
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              v(!truthy(call(global_value("Array"), "isArray", [ids]))),
              () => v(scalar(ids, "length") < 3.0),
            ),
            () => v(scalar(ids, "length") > 16.0),
          ),
          () => {
            call(ids, "some", [
              v(fn(id : V) -> V {
                return fallback(v(!same(v(type_name(id)), v("string"))), () => {
                  v(!truthy(id))
                })
              }),
            ])
          },
        ),
        () => {
          v(
            !same(
              prop(make(global_value("Set"), [ids]), "size"),
              prop(ids, "length"),
            ),
          )
        },
      ),
    ) {
    invoke(reject.val, [
      v(
        "instance_ids needs 3–16 unique existing IDs in the intended increasing-axis order",
      ),
    ])
    |> ignore
  }
  let before : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [prop(input, "layout")],
  )
  let parts : V = call(ids, "map", [
    v(fn(id : V) -> V {
      return call(prop(before, "parts"), "find", [
        v(fn(part : V) -> V { return v(same(prop(part, "id"), id)) }),
      ])
    }),
  ])
  if truthy(
      call(parts, "some", [v(fn(part : V) -> V { return v(!truthy(part)) })]),
    ) {
    invoke(reject.val, [v("Every chosen instance must exist in the layout")])
    |> ignore
  }
  let first : V = lookup(parts, v(0))
  let last : V = call(parts, "at", [v(-1.0)])
  let span : V = v(
    number(lookup(prop(prop(last, "bounds"), "min"), axis)) -
    number(lookup(prop(prop(first, "bounds"), "max"), axis)),
  )
  let interior : V = call(parts, "slice", [v(1), v(-1.0)])
  let total_width : V = call(interior, "reduce", [
    v(fn(sum : V, part : V) -> V {
      return combine(sum, lookup(prop(prop(part, "bounds"), "size"), axis))
    }),
    v(0),
  ])
  let gap : V = v(
    (number(span) - number(total_width)) / (scalar(parts, "length") - 1.0),
  )
  if truthy(
      fallback(v(!truthy(call(global_value("Number"), "isFinite", [gap]))), () => {
        v(number(gap) < 0.0)
      }),
    ) {
    invoke(reject.val, [
      v(
        "Fixed endpoint bounds leave insufficient space for nonnegative equal gaps in the declared order",
      ),
    ])
    |> ignore
  }
  let layout : V = invoke(global_value("structuredClone"), [
    prop(before, "layout"),
  ])
  let mut cursor : V = combine(
    lookup(prop(prop(first, "bounds"), "max"), axis),
    gap,
  )
  let desired : V = make(global_value("Map"), [
    sequence([
      sequence([
        prop(first, "id"),
        lookup(prop(prop(first, "bounds"), "min"), axis),
      ]),
      sequence([
        prop(last, "id"),
        lookup(prop(prop(last, "bounds"), "min"), axis),
      ]),
    ]),
  ])
  for part in entries(interior) {
    let item : V = call(prop(layout, "instances"), "find", [
      v(fn(instance : V) -> V {
        return v(same(prop(instance, "id"), prop(part, "id")))
      }),
    ])
    let delta : V = v(
      number(cursor) - number(lookup(prop(prop(part, "bounds"), "min"), axis)),
    )
    put(
      prop(prop(item, "transform"), "translation_mm"),
      string(axis),
      combine(
        lookup(prop(prop(item, "transform"), "translation_mm"), axis),
        delta,
      ),
    )
    |> ignore
    call(desired, "set", [prop(part, "id"), cursor]) |> ignore
    ({
      cursor = combine(
        cursor,
        combine(lookup(prop(prop(part, "bounds"), "size"), axis), gap),
      )
      cursor
    })
    |> ignore
  }
  let result_value : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "composeReferenceLayout"),
    [layout],
  )
  let after : V = call(ids, "map", [
    v(fn(id : V) -> V {
      return call(prop(result_value, "parts"), "find", [
        v(fn(part : V) -> V { return v(same(prop(part, "id"), id)) }),
      ])
    }),
  ])
  put(
    result_value,
    "distribution",
    obj([
      ("contract_id", v("moonmold.reference-distribution-operation.v1")),
      ("parent_layout_sha256", prop(before, "layout_sha256")),
      ("parent_geometry_sha256", prop(before, "geometry_sha256")),
      ("layout_sha256", prop(result_value, "layout_sha256")),
      ("geometry_sha256", prop(result_value, "geometry_sha256")),
      ("axis", prop(input, "axis")),
      (
        "instance_ids",
        sequence(spread([v(call(global_value("Array"), "from", [ids]))]).cast()),
      ),
      ("fixed_endpoint_ids", sequence([prop(first, "id"), prop(last, "id")])),
      ("frame", v("right-handed world XYZ in millimetres, Z-up")),
      ("endpoint_span_mm", span),
      ("interior_total_width_mm", total_width),
      ("target_gap_mm", gap),
      (
        "instances",
        call(parts, "map", [
          v(fn(part : V, index : V) -> V {
            return obj([
              ("instance_id", prop(part, "id")),
              (
                "fixed",
                fallback(v(same(index, v(0))), () => {
                  v(same(index, v(scalar(parts, "length") - 1.0)))
                }),
              ),
              ("source_sha256", prop(part, "source_sha256")),
              (
                "before_transform",
                invoke(global_value("structuredClone"), [
                  prop(part, "transform"),
                ]),
              ),
              (
                "after_transform",
                invoke(global_value("structuredClone"), [
                  prop(lookup(after, index), "transform"),
                ]),
              ),
              (
                "before_bounds",
                invoke(global_value("structuredClone"), [prop(part, "bounds")]),
              ),
              (
                "after_bounds",
                invoke(global_value("structuredClone"), [
                  prop(lookup(after, index), "bounds"),
                ]),
              ),
              ("desired_min_mm", call(desired, "get", [prop(part, "id")])),
              (
                "translation_delta_mm",
                v(
                  number(
                    lookup(
                      prop(
                        prop(lookup(after, index), "transform"),
                        "translation_mm",
                      ),
                      axis,
                    ),
                  ) -
                  number(
                    lookup(
                      prop(prop(part, "transform"), "translation_mm"),
                      axis,
                    ),
                  ),
                ),
              ),
              (
                "min_residual_mm",
                v(
                  number(
                    lookup(
                      prop(prop(lookup(after, index), "bounds"), "min"),
                      axis,
                    ),
                  ) -
                  number(call(desired, "get", [prop(part, "id")])),
                ),
              ),
            ])
          }),
        ]),
      ),
      (
        "gaps",
        call(call(after, "slice", [v(1)]), "map", [
          v(fn(part : V, index : V) -> V {
            return obj([
              ("from_instance_id", prop(lookup(after, index), "id")),
              ("to_instance_id", prop(part, "id")),
              (
                "actual_gap_mm",
                v(
                  number(lookup(prop(prop(part, "bounds"), "min"), axis)) -
                  number(
                    lookup(
                      prop(prop(lookup(after, index), "bounds"), "max"),
                      axis,
                    ),
                  ),
                ),
              ),
              (
                "residual_mm",
                v(
                  number(lookup(prop(prop(part, "bounds"), "min"), axis)) -
                  number(
                    lookup(
                      prop(prop(lookup(after, index), "bounds"), "max"),
                      axis,
                    ),
                  ) -
                  number(gap),
                ),
              ),
            ])
          }),
        ]),
      ),
      (
        "semantics",
        v(
          "One-time equal spacing of projected world-axis bounds in caller-supplied order, including retained unreferenced vertices. First and last placements stay fixed. Unchosen placements stay fixed and are not obstacles.",
        ),
      ),
      (
        "limits",
        sequence([
          v(
            "Bounds gaps are not surface distances, contact, collision or physical-clearance assessments",
          ),
          v(
            "IEEE double-precision placement may leave rounding residuals; actual gaps and residuals are reported",
          ),
          v(
            "No persistent distribution constraint, geometry repair, engineering certification or physical authority",
          ),
          v(
            "Save this report for operation lineage; the editable layout stores current placements only",
          ),
        ]),
      ),
      ("physical_authority", v(false)),
    ]),
  )
  |> ignore
  return result_value
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  reject.val = v(fn(message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_0"), "AdapterRejection"), [
        v("invalid-reference-distribution"),
        message,
      ]),
    )
  })
  obj([("distributeReferenceLayout", v(distribute_reference_layout))])
}
