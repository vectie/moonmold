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
  coalesce,
  then_value,
  default_value,
  optional_method,
  type_name,
  wait,
  promise,
  scalar,
  throw_value,
  wrap_exception,
  wrap_async,
  fallthrough,
  absent,
}

///|
let query_node : Ref[V] = Ref(undef())

///|
let canvas : Ref[V] = Ref(undef())

///|
let ctx : Ref[V] = Ref(undef())

///|
let layout : Ref[V] = Ref(undef())

///|
let result_value : Ref[V] = Ref(undef())

///|
let selected : Ref[V] = Ref(undef())

///|
let busy : Ref[V] = Ref(undef())

///|
let urls : Ref[V] = Ref(undef())

///|
let cut_recipe : Ref[V] = Ref(undef())

///|
let section_urls : Ref[V] = Ref(undef())

///|
let island_recipe : Ref[V] = Ref(undef())

///|
let islands_catalog : Ref[V] = Ref(undef())

///|
let islands_url : Ref[V] = Ref(undef())

///|
let islands_generation : Ref[V] = Ref(undef())

///|
let revision_urls : Ref[V] = Ref(undef())

///|
let revision_generation : Ref[V] = Ref(undef())

///|
let surface_area_urls : Ref[V] = Ref(undef())

///|
let surface_area_generation : Ref[V] = Ref(undef())

///|
let separation_report : Ref[V] = Ref(undef())

///|
let separation_url : Ref[V] = Ref(undef())

///|
let separation_generation : Ref[V] = Ref(undef())

///|
let separation_pending : Ref[V] = Ref(undef())

///|
let envelope_preview : Ref[V] = Ref(undef())

///|
let envelope_generation : Ref[V] = Ref(undef())

///|
let registration_preview : Ref[V] = Ref(undef())

///|
let registration_generation : Ref[V] = Ref(undef())

///|
let registration_pending : Ref[V] = Ref(undef())

///|
let registration_abort : Ref[V] = Ref(undef())

///|
let face_preview : Ref[V] = Ref(undef())

///|
let face_generation : Ref[V] = Ref(undef())

///|
let face_pending : Ref[V] = Ref(undef())

///|
let face_abort : Ref[V] = Ref(undef())

///|
let placements_preview : Ref[V] = Ref(undef())

///|
let placements_url : Ref[V] = Ref(undef())

///|
let placements_revision : Ref[V] = Ref(undef())

///|
let dimension_set : Ref[V] = Ref(undef())

///|
let dimension_revision : Ref[V] = Ref(undef())

///|
let dimension_urls : Ref[V] = Ref(undef())

///|
let dimension_set_url : Ref[V] = Ref(undef())

///|
let k_path_max_observation_bytes : Ref[V] = Ref(undef())

///|
let path_choices : Ref[V] = Ref(undef())

///|
let path_report : Ref[V] = Ref(undef())

///|
let path_url : Ref[V] = Ref(undef())

///|
let path_revision : Ref[V] = Ref(undef())

///|
let path_pending : Ref[V] = Ref(undef())

///|
let angle_report : Ref[V] = Ref(undef())

///|
let angle_url : Ref[V] = Ref(undef())

///|
let angle_revision : Ref[V] = Ref(undef())

///|
let measurement : Ref[V] = Ref(undef())

///|
let measurement_url : Ref[V] = Ref(undef())

///|
let measurement_revision : Ref[V] = Ref(undef())

///|
let placement_dirty : Ref[V] = Ref(undef())

///|
let glb_url : Ref[V] = Ref(undef())

///|
let drawing_urls : Ref[V] = Ref(undef())

///|
let copy : Ref[V] = Ref(undef())

///|
let k_history_states : Ref[V] = Ref(undef())

///|
let k_history_text_bytes : Ref[V] = Ref(undef())

///|
let undo_states : Ref[V] = Ref(undef())

///|
let redo_states : Ref[V] = Ref(undef())

///|
let history_trimmed : Ref[V] = Ref(undef())

///|
let defect_report : Ref[V] = Ref(undef())

///|
let defect_urls : Ref[V] = Ref(undef())

///|
let defect_generation : Ref[V] = Ref(undef())

///|
let defect_pending : Ref[V] = Ref(undef())

///|
fn clear_defects() -> V {
  ({
    let prior = defect_generation.val
    ({
      defect_generation.val = combine(defect_generation.val, v(1))
      defect_generation.val
    })
    |> ignore
    prior
  })
  |> ignore
  ({
    defect_report.val = absent
    defect_report.val
  })
  |> ignore
  call(defect_urls.val, "forEach", [
    prop(global_value("URL"), "revokeObjectURL"),
  ])
  |> ignore
  ({
    defect_urls.val = sequence([])
    defect_urls.val
  })
  |> ignore
  call(invoke(query_node.val, [v("defect-edge")]), "replaceChildren", [])
  |> ignore
  call(invoke(query_node.val, [v("defect-download")]), "replaceChildren", [])
  |> ignore
  put(invoke(query_node.val, [v("defect-detail")]), "textContent", v(""))
  |> ignore
  put(
    invoke(query_node.val, [v("defect-status")]),
    "textContent",
    v("Select an instance, then locate edges for the current applied layout."),
  )
  |> ignore
  undef()
}

///|
fn show_defect_detail() -> V {
  let edge : V = optional_method(opt(defect_report.val, "defects"), "find", [
    v(fn(e : V) -> V {
      return v(
        same(
          prop(e, "id"),
          prop(invoke(query_node.val, [v("defect-edge")]), "value"),
        ),
      )
    }),
  ])
  put(
    invoke(query_node.val, [v("defect-detail")]),
    "textContent",
    if truthy(edge) {
      call(global_value("JSON"), "stringify", [
        merge([
          obj([
            ("instance_id", prop(defect_report.val, "instance_id")),
            ("source_sha256", prop(defect_report.val, "source_sha256")),
            ("locator_policy", prop(defect_report.val, "locator_policy")),
          ]),
          edge,
          obj([]),
        ]),
        absent,
        v(2),
      ])
    } else {
      v(
        "No observed defect edges. This is not a watertightness or solid qualification.",
      )
    },
  )
  |> ignore
  render() |> ignore
  undef()
}

///|
fn snapshot() -> V {
  return obj([
    ("layout", call(global_value("JSON"), "stringify", [layout.val])),
    ("selected", selected.val),
    (
      "recipe",
      if truthy(cut_recipe.val) {
        call(global_value("JSON"), "stringify", [cut_recipe.val])
      } else {
        absent
      },
    ),
    (
      "island_recipe",
      if truthy(island_recipe.val) {
        call(global_value("JSON"), "stringify", [island_recipe.val])
      } else {
        absent
      },
    ),
    (
      "layout_sha256",
      coalesce(opt(result_value.val, "layout_sha256"), () => absent),
    ),
    (
      "geometry_sha256",
      coalesce(opt(result_value.val, "geometry_sha256"), () => absent),
    ),
  ])
}

///|
fn same_state(a : V, b : V) -> V {
  return then_value(
    then_value(v(same(prop(a, "layout"), prop(b, "layout"))), () => {
      v(same(prop(a, "recipe"), prop(b, "recipe")))
    }),
    () => v(same(prop(a, "island_recipe"), prop(b, "island_recipe"))),
  )
}

///|
fn snapshot_bytes(state : V) -> V {
  return v(
    2.0 *
    number(
      combine(
        combine(
          combine(
            combine(
              combine(
                prop(prop(state, "layout"), "length"),
                prop(prop(state, "selected"), "length"),
              ),
              coalesce(opt(prop(state, "recipe"), "length"), () => v(0)),
            ),
            coalesce(opt(prop(state, "island_recipe"), "length"), () => v(0)),
          ),
          coalesce(opt(prop(state, "layout_sha256"), "length"), () => v(0)),
        ),
        coalesce(opt(prop(state, "geometry_sha256"), "length"), () => v(0)),
      ),
    ),
  )
}

///|
fn trim_history() -> V {
  while truthy(
          fallback(
            v(
              number(
                combine(
                  prop(undo_states.val, "length"),
                  prop(redo_states.val, "length"),
                ),
              ) >
              number(k_history_states.val),
            ),
            () => {
              v(
                number(
                  call(
                    sequence(
                      spread([
                        v(
                          call(global_value("Array"), "from", [undo_states.val]),
                        ),
                        v(
                          call(global_value("Array"), "from", [redo_states.val]),
                        ),
                      ]).cast(),
                    ),
                    "reduce",
                    [
                      v(fn(sum : V, state : V) -> V {
                        return combine(sum, snapshot_bytes(state))
                      }),
                      v(0),
                    ],
                  ),
                ) >
                number(k_history_text_bytes.val),
              )
            },
          ),
        ) {
    call(
      if truthy(
          v(
            scalar(undo_states.val, "length") >=
            scalar(redo_states.val, "length"),
          ),
        ) {
        undo_states.val
      } else {
        redo_states.val
      },
      "shift",
      [],
    )
    |> ignore
    ({
      history_trimmed.val = v(true)
      history_trimmed.val
    })
    |> ignore
  }
  undef()
}

///|
fn update_history_controls() -> V {
  put(
    invoke(query_node.val, [v("layout-undo")]),
    "disabled",
    fallback(fallback(busy.val, () => placement_dirty.val), () => {
      v(!truthy(prop(undo_states.val, "length")))
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("layout-redo")]),
    "disabled",
    fallback(fallback(busy.val, () => placement_dirty.val), () => {
      v(!truthy(prop(redo_states.val, "length")))
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("discard-placement")]),
    "disabled",
    fallback(busy.val, () => v(!truthy(placement_dirty.val))),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("history-status")]),
    "textContent",
    combine(
      combine(
        v(
          string(prop(undo_states.val, "length")) +
          " undo · " +
          string(prop(redo_states.val, "length")) +
          " redo. Session only.",
        ),
        if truthy(history_trimmed.val) {
          v(" History limit reached; distant states were dropped.")
        } else {
          v("")
        },
      ),
      if truthy(placement_dirty.val) {
        v(" Apply or discard placement fields first.")
      } else {
        v("")
      },
    ),
  )
  |> ignore
  undef()
}

///|
fn remember_change(before : V) -> V {
  if truthy(same_state(before, snapshot())) {
    return undef()
  }
  call(undo_states.val, "push", [before]) |> ignore
  ({
    redo_states.val = sequence([])
    redo_states.val
  })
  |> ignore
  trim_history() |> ignore
  update_history_controls() |> ignore
  undef()
}

///|
fn reset_history() -> V {
  ({
    undo_states.val = sequence([])
    undo_states.val
  })
  |> ignore
  ({
    redo_states.val = sequence([])
    redo_states.val
  })
  |> ignore
  ({
    history_trimmed.val = v(false)
    history_trimmed.val
  })
  |> ignore
  update_history_controls() |> ignore
  undef()
}

///|
let number_value : Ref[V] = Ref(undef())

///|
let display : Ref[V] = Ref(undef())

///|
fn calibration_ready() -> V {
  return then_value(
    then_value(
      then_value(
        then_value(
          then_value(
            then_value(v(!truthy(v(!truthy(result_value.val)))), () => {
              v(!truthy(placement_dirty.val))
            }),
            () => v(!truthy(v(!truthy(measurement.val)))),
          ),
          () => v(number(prop(measurement.val, "distance_mm")) > 0.0),
        ),
        () => {
          v(
            same(
              prop(prop(measurement.val, "endpoint_a"), "instance_id"),
              prop(prop(measurement.val, "endpoint_b"), "instance_id"),
            ),
          )
        },
      ),
      () => {
        v(
          same(
            prop(measurement.val, "layout_sha256"),
            prop(result_value.val, "layout_sha256"),
          ),
        )
      },
    ),
    () => {
      v(
        same(
          prop(measurement.val, "geometry_sha256"),
          prop(result_value.val, "geometry_sha256"),
        ),
      )
    },
  )
}

///|
fn lock(value : V) -> V {
  ({
    busy.val = value
    busy.val
  })
  |> ignore
  put(
    invoke(query_node.val, [v("path-array-controls")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(result_value.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("defect-controls")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(result_value.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("path-controls")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(result_value.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("registration-controls")]),
    "disabled",
    fallback(
      fallback(fallback(value, () => v(!truthy(result_value.val))), () => {
        v(scalar(prop(layout.val, "instances"), "length") < 2.0)
      }),
      () => placement_dirty.val,
    ),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("registration-apply")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(registration_preview.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("registration-cancel")]),
    "disabled",
    then_value(v(!truthy(registration_preview.val)), () => {
      v(!truthy(registration_pending.val))
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("face-placement-controls")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(result_value.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("face-placement-apply")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(face_preview.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("face-placement-cancel")]),
    "disabled",
    then_value(v(!truthy(face_preview.val)), () => v(!truthy(face_pending.val))),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("angle-controls")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(result_value.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("fit-envelope-controls")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(result_value.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("fit-envelope-apply")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(envelope_preview.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("fit-envelope-cancel")]),
    "disabled",
    fallback(value, () => v(!truthy(envelope_preview.val))),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("islands-controls")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(result_value.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("islands-split")]),
    "disabled",
    fallback(
      fallback(
        fallback(fallback(value, () => placement_dirty.val), () => {
          v(!truthy(islands_catalog.val))
        }),
        () => v(number(prop(islands_catalog.val, "component_count")) < 2.0),
      ),
      () => {
        v(number(prop(islands_catalog.val, "resulting_instance_count")) > 16.0)
      },
    ),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("islands-restore")]),
    "disabled",
    fallback(fallback(value, () => placement_dirty.val), () => {
      v(!truthy(island_recipe.val))
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("surface-area-controls")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(result_value.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("revision-controls")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(result_value.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("placements-controls")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(result_value.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("placements-apply")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(placements_preview.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("placements-cancel")]),
    "disabled",
    fallback(value, () => v(!truthy(placements_preview.val))),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("calibrate-controls")]),
    "disabled",
    fallback(value, () => v(!truthy(calibration_ready()))),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("section-controls")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(result_value.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("cut-controls")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(result_value.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("cut-restore")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(cut_recipe.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("arrange-controls")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(result_value.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("merge-controls")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(result_value.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("replace-controls")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(result_value.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("drawing-export")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(result_value.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(invoke(query_node.val, [v("glb-import-controls")]), "disabled", value)
  |> ignore
  put(
    invoke(query_node.val, [v("glb-export")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(result_value.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  put(invoke(query_node.val, [v("load-controls")]), "disabled", value) |> ignore
  put(invoke(query_node.val, [v("add-controls")]), "disabled", value) |> ignore
  put(
    invoke(query_node.val, [v("edit-controls")]),
    "disabled",
    fallback(value, () => {
      v(!truthy(prop(prop(layout.val, "instances"), "length")))
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("array-controls")]),
    "disabled",
    fallback(value, () => {
      v(!truthy(prop(prop(layout.val, "instances"), "length")))
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("align-controls")]),
    "disabled",
    fallback(value, () => {
      v(scalar(prop(layout.val, "instances"), "length") < 2.0)
    }),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("measure-controls")]),
    "disabled",
    fallback(fallback(value, () => v(!truthy(result_value.val))), () => {
      placement_dirty.val
    }),
  )
  |> ignore
  update_dimension_controls() |> ignore
  update_history_controls() |> ignore
  undef()
}

///|
fn clear_measurement(message : V) -> V {
  ({
    measurement.val = absent
    measurement.val
  })
  |> ignore
  ({
    let prior = measurement_revision.val
    ({
      measurement_revision.val = combine(measurement_revision.val, v(1))
      measurement_revision.val
    })
    |> ignore
    prior
  })
  |> ignore
  put(invoke(query_node.val, [v("calibrate-controls")]), "disabled", v(true))
  |> ignore
  if truthy(measurement_url.val) {
    call(global_value("URL"), "revokeObjectURL", [measurement_url.val])
    |> ignore
  }
  ({
    measurement_url.val = absent
    measurement_url.val
  })
  |> ignore
  call(invoke(query_node.val, [v("measure-download")]), "replaceChildren", [])
  |> ignore
  put(invoke(query_node.val, [v("measure-status")]), "textContent", message)
  |> ignore
  update_dimension_controls() |> ignore
  render() |> ignore
  undef()
}

///|
fn reset_endpoints() -> V {
  reset_separation() |> ignore
  for side in entries(sequence([v("a"), v("b")])) {
    let menu : V = invoke(query_node.val, [
      combine(combine(v("measure-"), side), v("-instance")),
    ])
    call(menu, "replaceChildren", []) |> ignore
    let placeholder : V = call(global_value("document"), "createElement", [
      v("option"),
    ])
    put(placeholder, "value", v("")) |> ignore
    put(placeholder, "textContent", v("Choose instance")) |> ignore
    call(menu, "append", [placeholder]) |> ignore
    for
      part in entries(
        coalesce(opt(result_value.val, "parts"), () => sequence([])),
      ) {
      let option : V = call(global_value("document"), "createElement", [
        v("option"),
      ])
      put(option, "value", prop(part, "id")) |> ignore
      put(
        option,
        "textContent",
        v(
          string(prop(part, "id")) +
          " (vertices 0–" +
          string(v(scalar(prop(part, "vertex_range"), "count") - 1.0)) +
          ")",
        ),
      )
      |> ignore
      call(menu, "append", [option]) |> ignore
    }
    put(menu, "value", v("")) |> ignore
    put(
      invoke(query_node.val, [
        combine(combine(v("measure-"), side), v("-vertex")),
      ]),
      "value",
      v(""),
    )
    |> ignore
    optional_method(
      invoke(query_node.val, [
        combine(combine(v("measure-"), side), v("-vertex")),
      ]),
      "removeAttribute",
      [v("max")],
    )
    |> ignore
  }
  undef()
}

///|
fn clear_separation() -> V {
  ({
    let prior = separation_generation.val
    ({
      separation_generation.val = combine(separation_generation.val, v(1))
      separation_generation.val
    })
    |> ignore
    prior
  })
  |> ignore
  ({
    separation_report.val = absent
    separation_report.val
  })
  |> ignore
  if truthy(separation_url.val) {
    call(global_value("URL"), "revokeObjectURL", [separation_url.val]) |> ignore
  }
  ({
    separation_url.val = absent
    separation_url.val
  })
  |> ignore
  call(invoke(query_node.val, [v("separation-download")]), "replaceChildren", [])
  |> ignore
  put(
    invoke(query_node.val, [v("separation-status")]),
    "textContent",
    v("Choose two different references and measure the current applied layout."),
  )
  |> ignore
  render() |> ignore
  undef()
}

///|
fn reset_separation() -> V {
  clear_separation() |> ignore
  for side in entries(sequence([v("a"), v("b")])) {
    let menu : V = invoke(query_node.val, [combine(v("separation-"), side)])
    call(menu, "replaceChildren", []) |> ignore
    let placeholder : V = call(global_value("document"), "createElement", [
      v("option"),
    ])
    put(placeholder, "value", v("")) |> ignore
    put(placeholder, "textContent", v("Choose surface")) |> ignore
    call(menu, "append", [placeholder]) |> ignore
    for
      part in entries(
        coalesce(opt(result_value.val, "parts"), () => sequence([])),
      ) {
      let option : V = call(global_value("document"), "createElement", [
        v("option"),
      ])
      put(option, "value", prop(part, "id")) |> ignore
      put(
        option,
        "textContent",
        v(
          string(prop(part, "id")) +
          " (" +
          string(prop(prop(part, "triangle_range"), "count")) +
          " triangles)",
        ),
      )
      |> ignore
      call(menu, "append", [option]) |> ignore
    }
    put(menu, "value", v("")) |> ignore
  }
  undef()
}

///|
fn clear_path(message : V, arg_1 : V) -> V {
  let reset : V = default_value(arg_1, () => v(false))
  ({
    path_report.val = absent
    path_report.val
  })
  |> ignore
  ({
    let prior = path_revision.val
    ({
      path_revision.val = combine(path_revision.val, v(1))
      path_revision.val
    })
    |> ignore
    prior
  })
  |> ignore
  if truthy(path_url.val) {
    call(global_value("URL"), "revokeObjectURL", [path_url.val]) |> ignore
  }
  ({
    path_url.val = absent
    path_url.val
  })
  |> ignore
  call(invoke(query_node.val, [v("path-download")]), "replaceChildren", [])
  |> ignore
  put(invoke(query_node.val, [v("path-status")]), "textContent", message)
  |> ignore
  if truthy(reset) {
    ({
      path_choices.val = sequence([])
      path_choices.val
    })
    |> ignore
    put(invoke(query_node.val, [v("path-closed")]), "checked", v(false))
    |> ignore
    let menu : V = invoke(query_node.val, [v("path-instance")])
    call(menu, "replaceChildren", []) |> ignore
    let placeholder : V = call(global_value("document"), "createElement", [
      v("option"),
    ])
    put(placeholder, "value", v("")) |> ignore
    put(placeholder, "textContent", v("Choose instance")) |> ignore
    call(menu, "append", [placeholder]) |> ignore
    for
      part in entries(
        coalesce(opt(result_value.val, "parts"), () => sequence([])),
      ) {
      let option : V = call(global_value("document"), "createElement", [
        v("option"),
      ])
      put(option, "value", prop(part, "id")) |> ignore
      put(
        option,
        "textContent",
        v(
          string(prop(part, "id")) +
          " (vertices 0–" +
          string(v(scalar(prop(part, "vertex_range"), "count") - 1.0)) +
          ")",
        ),
      )
      |> ignore
      call(menu, "append", [option]) |> ignore
    }
    put(menu, "value", v("")) |> ignore
    put(invoke(query_node.val, [v("path-vertex")]), "value", v("")) |> ignore
    optional_method(
      invoke(query_node.val, [v("path-vertex")]),
      "removeAttribute",
      [v("max")],
    )
    |> ignore
  }
  render() |> ignore
  undef()
}

///|
fn path_endpoint(choice : V, arg_1 : V) -> V {
  let applied : V = default_value(arg_1, () => result_value.val)
  if truthy(
      fallback(v(!truthy(choice)), () => {
        call(call(global_value("Object"), "keys", [choice]), "some", [
          v(fn(key : V) -> V {
            return v(
              !truthy(
                call(
                  sequence([v("instance_id"), v("vertex_index")]),
                  "includes",
                  [key],
                ),
              ),
            )
          }),
        ])
      }),
    ) {
    return absent
  }
  let part : V = optional_method(opt(applied, "parts"), "find", [
    v(fn(part : V) -> V {
      return v(same(prop(part, "id"), prop(choice, "instance_id")))
    }),
  ])
  let index : V = prop(choice, "vertex_index")
  if truthy(
      fallback(
        fallback(
          fallback(v(!truthy(part)), () => {
            v(!truthy(call(global_value("Number"), "isSafeInteger", [index])))
          }),
          () => v(number(index) < 0.0),
        ),
        () => v(number(index) >= scalar(prop(part, "vertex_range"), "count")),
      ),
    ) {
    return absent
  }
  return merge([
    obj([
      ("instance_id", prop(part, "id")),
      ("vertex_index", index),
      (
        "layout_vertex_index",
        combine(prop(prop(part, "vertex_range"), "start"), index),
      ),
      (
        "coordinates_mm",
        lookup(
          prop(applied, "vertices"),
          combine(prop(prop(part, "vertex_range"), "start"), index),
        ),
      ),
      ("vertex_range", prop(part, "vertex_range")),
      ("source_name", prop(part, "source_name")),
      ("source_format", prop(part, "source_format")),
    ]),
    if truthy(prop(part, "source_encoding")) {
      obj([("source_encoding", prop(part, "source_encoding"))])
    } else {
      obj([])
    },
    obj([
      ("source_units", prop(part, "source_units")),
      ("source_sha256", prop(part, "source_sha256")),
    ]),
    if truthy(prop(part, "selection")) {
      obj([
        ("selection", prop(part, "selection")),
        (
          "source_vertex_index",
          lookup(prop(part, "source_vertex_indices"), index),
        ),
      ])
    } else {
      obj([])
    },
    obj([
      ("transform", prop(part, "transform")),
      ("losses", prop(part, "losses")),
    ]),
  ])
}

///|
fn matches_path_report(report : V, applied : V, choices : V, closed : V) -> V {
  let same_value : V = v(fn(a : V, b : V) -> V {
    return v(
      same(
        call(global_value("JSON"), "stringify", [a]),
        call(global_value("JSON"), "stringify", [b]),
      ),
    )
  })
  let ends : V = call(choices, "map", [
    v(fn(choice : V) -> V { return path_endpoint(choice, applied) }),
  ])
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
                            fallback(
                              fallback(
                                fallback(
                                  fallback(
                                    fallback(
                                      fallback(
                                        fallback(
                                          call(ends, "some", [
                                            v(fn(endpoint : V) -> V {
                                              return v(!truthy(endpoint))
                                            }),
                                          ]),
                                          () => {
                                            v(
                                              !same(
                                                opt(report, "contract_id"),
                                                v(
                                                  "moonmold.reference-vertex-path.v1",
                                                ),
                                              ),
                                            )
                                          },
                                        ),
                                        () => {
                                          v(
                                            !same(
                                              prop(report, "layout_name"),
                                              prop(
                                                prop(applied, "layout"),
                                                "name",
                                              ),
                                            ),
                                          )
                                        },
                                      ),
                                      () => {
                                        v(
                                          !same(
                                            prop(report, "layout_sha256"),
                                            prop(applied, "layout_sha256"),
                                          ),
                                        )
                                      },
                                    ),
                                    () => {
                                      v(
                                        !same(
                                          prop(report, "geometry_sha256"),
                                          prop(applied, "geometry_sha256"),
                                        ),
                                      )
                                    },
                                  ),
                                  () => {
                                    v(
                                      !same(
                                        prop(report, "measurement_kind"),
                                        v("ordered-straight-segment-path"),
                                      ),
                                    )
                                  },
                                ),
                                () => v(!same(prop(report, "units"), v("mm"))),
                              ),
                              () => {
                                v(
                                  !same(
                                    prop(report, "frame"),
                                    v(
                                      "placed layout XYZ; Z is the grounding axis",
                                    ),
                                  ),
                                )
                              },
                            ),
                            () => {
                              v(
                                !same(
                                  prop(report, "physical_authority"),
                                  v(false),
                                ),
                              )
                            },
                          ),
                          () => v(!same(prop(report, "closed"), closed)),
                        ),
                        () => {
                          v(
                            !same(
                              prop(report, "endpoint_count"),
                              prop(choices, "length"),
                            ),
                          )
                        },
                      ),
                      () => {
                        v(
                          !same(
                            prop(report, "segment_count"),
                            combine(
                              v(scalar(choices, "length") - 1.0),
                              invoke(global_value("Number"), [closed]),
                            ),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !truthy(
                          call(global_value("Array"), "isArray", [
                            prop(report, "endpoints"),
                          ]),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      !same(
                        prop(prop(report, "endpoints"), "length"),
                        prop(choices, "length"),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !truthy(
                      call(global_value("Array"), "isArray", [
                        prop(report, "segments"),
                      ]),
                    ),
                  )
                },
              ),
              () => {
                v(
                  !same(
                    prop(prop(report, "segments"), "length"),
                    prop(report, "segment_count"),
                  ),
                )
              },
            ),
            () => {
              v(
                !same(
                  prop(report, "transform_order"),
                  prop(applied, "transform_order"),
                ),
              )
            },
          ),
          () => {
            v(!same(v(type_name(prop(report, "qualification"))), v("string")))
          },
        ),
        () => {
          v(
            !truthy(
              call(global_value("Array"), "isArray", [
                prop(report, "limitations"),
              ]),
            ),
          )
        },
      ),
    ) {
    return v(false)
  }
  if truthy(
      call(ends, "some", [
        v(fn(endpoint : V, index : V) -> V {
          return v(
            !truthy(
              invoke(same_value, [
                lookup(prop(report, "endpoints"), index),
                endpoint,
              ]),
            ),
          )
        }),
      ]),
    ) {
    return v(false)
  }
  let mut total : V = v(0)
  for i = v(0)
      truthy(v(number(i) < number(prop(report, "segment_count"))))
      i = v(number(i) + 1.0) {
    let next : V = v(number(combine(i, v(1))).mod(scalar(ends, "length")))
    let delta : V = call(prop(lookup(ends, next), "coordinates_mm"), "map", [
      v(fn(value : V, axis : V) -> V {
        return v(
          number(value) -
          number(lookup(prop(lookup(ends, i), "coordinates_mm"), axis)),
        )
      }),
    ])
    let length : V = call(
      global_value("Math"),
      "hypot",
      spread([v(call(global_value("Array"), "from", [delta]))]).cast(),
    )
    ({
      total = combine(total, length)
      total
    })
    |> ignore
    if truthy(
        fallback(
          v(!truthy(call(global_value("Number"), "isFinite", [total]))),
          () => {
            v(
              !truthy(
                invoke(same_value, [
                  lookup(prop(report, "segments"), i),
                  obj([
                    ("index", i),
                    ("from_endpoint_index", i),
                    ("to_endpoint_index", next),
                    ("closing", v(same(next, v(0)))),
                    ("delta_mm", delta),
                    ("length_mm", length),
                    ("cumulative_length_mm", total),
                  ]),
                ]),
              ),
            )
          },
        ),
      ) {
      return v(false)
    }
  }
  return v(same(prop(report, "total_length_mm"), total))
}

///|
fn clear_angle(message : V, arg_1 : V) -> V {
  let reset : V = default_value(arg_1, () => v(false))
  ({
    angle_report.val = absent
    angle_report.val
  })
  |> ignore
  ({
    let prior = angle_revision.val
    ({
      angle_revision.val = combine(angle_revision.val, v(1))
      angle_revision.val
    })
    |> ignore
    prior
  })
  |> ignore
  if truthy(angle_url.val) {
    call(global_value("URL"), "revokeObjectURL", [angle_url.val]) |> ignore
  }
  ({
    angle_url.val = absent
    angle_url.val
  })
  |> ignore
  call(invoke(query_node.val, [v("angle-download")]), "replaceChildren", [])
  |> ignore
  put(invoke(query_node.val, [v("angle-status")]), "textContent", message)
  |> ignore
  if truthy(reset) {
    for side in entries(sequence([v("a"), v("b"), v("c")])) {
      let menu : V = invoke(query_node.val, [
        combine(combine(v("angle-"), side), v("-instance")),
      ])
      call(menu, "replaceChildren", []) |> ignore
      let placeholder : V = call(global_value("document"), "createElement", [
        v("option"),
      ])
      put(placeholder, "value", v("")) |> ignore
      put(placeholder, "textContent", v("Choose instance")) |> ignore
      call(menu, "append", [placeholder]) |> ignore
      for
        part in entries(
          coalesce(opt(result_value.val, "parts"), () => sequence([])),
        ) {
        let option : V = call(global_value("document"), "createElement", [
          v("option"),
        ])
        put(option, "value", prop(part, "id")) |> ignore
        put(
          option,
          "textContent",
          v(
            string(prop(part, "id")) +
            " (vertices 0–" +
            string(v(scalar(prop(part, "vertex_range"), "count") - 1.0)) +
            ")",
          ),
        )
        |> ignore
        call(menu, "append", [option]) |> ignore
      }
      put(menu, "value", v("")) |> ignore
      put(
        invoke(query_node.val, [
          combine(combine(v("angle-"), side), v("-vertex")),
        ]),
        "value",
        v(""),
      )
      |> ignore
      optional_method(
        invoke(query_node.val, [
          combine(combine(v("angle-"), side), v("-vertex")),
        ]),
        "removeAttribute",
        [v("max")],
      )
      |> ignore
    }
  }
  render() |> ignore
  undef()
}

///|
fn angle_endpoint(side : V) -> V {
  let part : V = optional_method(opt(result_value.val, "parts"), "find", [
    v(fn(part : V) -> V {
      return v(
        same(
          prop(part, "id"),
          prop(
            invoke(query_node.val, [
              combine(combine(v("angle-"), side), v("-instance")),
            ]),
            "value",
          ),
        ),
      )
    }),
  ])
  let value : V = prop(
    invoke(query_node.val, [combine(combine(v("angle-"), side), v("-vertex"))]),
    "value",
  )
  if truthy(
      fallback(v(!truthy(part)), () => {
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [v("^(0|[1-9][0-9]*)$"), v("")]),
              "test",
              [value],
            ),
          ),
        )
      }),
    ) {
    return absent
  }
  let index : V = invoke(global_value("Number"), [value])
  if truthy(
      fallback(
        v(!truthy(call(global_value("Number"), "isSafeInteger", [index]))),
        () => v(number(index) >= scalar(prop(part, "vertex_range"), "count")),
      ),
    ) {
    return absent
  }
  return obj([
    ("instance_id", prop(part, "id")),
    ("vertex_index", index),
    (
      "layout_vertex_index",
      combine(prop(prop(part, "vertex_range"), "start"), index),
    ),
    (
      "coordinates_mm",
      lookup(
        prop(result_value.val, "vertices"),
        combine(prop(prop(part, "vertex_range"), "start"), index),
      ),
    ),
  ])
}

///|
fn clear_section() -> V {
  call(section_urls.val, "forEach", [
    prop(global_value("URL"), "revokeObjectURL"),
  ])
  |> ignore
  ({
    section_urls.val = sequence([])
    section_urls.val
  })
  |> ignore
  call(invoke(query_node.val, [v("section-downloads")]), "replaceChildren", [])
  |> ignore
  put(invoke(query_node.val, [v("section-preview")]), "hidden", v(true))
  |> ignore
  optional_method(
    invoke(query_node.val, [v("section-preview")]),
    "removeAttribute",
    [v("src")],
  )
  |> ignore
  put(
    invoke(query_node.val, [v("section-status")]),
    "textContent",
    v(
      "Layout or placement changed. Calculate a section of the current applied layout.",
    ),
  )
  |> ignore
  undef()
}

///|
fn clear_drawing() -> V {
  call(drawing_urls.val, "forEach", [
    prop(global_value("URL"), "revokeObjectURL"),
  ])
  |> ignore
  ({
    drawing_urls.val = sequence([])
    drawing_urls.val
  })
  |> ignore
  call(invoke(query_node.val, [v("drawing-download")]), "replaceChildren", [])
  |> ignore
  undef()
}

///|
fn clear_revision() -> V {
  ({
    let prior = revision_generation.val
    ({
      revision_generation.val = combine(revision_generation.val, v(1))
      revision_generation.val
    })
    |> ignore
    prior
  })
  |> ignore
  call(revision_urls.val, "forEach", [
    prop(global_value("URL"), "revokeObjectURL"),
  ])
  |> ignore
  ({
    revision_urls.val = sequence([])
    revision_urls.val
  })
  |> ignore
  call(invoke(query_node.val, [v("revision-download")]), "replaceChildren", [])
  |> ignore
  put(invoke(query_node.val, [v("revision-preview")]), "hidden", v(true))
  |> ignore
  optional_method(
    invoke(query_node.val, [v("revision-preview")]),
    "removeAttribute",
    [v("src")],
  )
  |> ignore
  put(
    invoke(query_node.val, [v("revision-status")]),
    "textContent",
    v("Choose a saved revision and compare it with the current applied layout."),
  )
  |> ignore
  undef()
}

///|
fn clear_downloads() -> V {
  clear_defects() |> ignore
  clear_registration_preview() |> ignore
  clear_face_preview() |> ignore
  clear_envelope_preview() |> ignore
  clear_islands() |> ignore
  clear_surface_area() |> ignore
  clear_revision() |> ignore
  clear_placements() |> ignore
  clear_section() |> ignore
  clear_drawing() |> ignore
  clear_dimension_drawing() |> ignore
  if truthy(glb_url.val) {
    call(global_value("URL"), "revokeObjectURL", [glb_url.val]) |> ignore
  }
  ({
    glb_url.val = absent
    glb_url.val
  })
  |> ignore
  call(invoke(query_node.val, [v("glb-download")]), "replaceChildren", [])
  |> ignore
  call(urls.val, "forEach", [prop(global_value("URL"), "revokeObjectURL")])
  |> ignore
  ({
    urls.val = sequence([])
    urls.val
  })
  |> ignore
  call(invoke(query_node.val, [v("downloads")]), "replaceChildren", [])
  |> ignore
  undef()
}

///|
fn current_dimension_set() -> V {
  return then_value(
    then_value(
      then_value(v(!truthy(v(!truthy(dimension_set.val)))), () => {
        v(!truthy(v(!truthy(result_value.val))))
      }),
      () => {
        v(
          same(
            prop(dimension_set.val, "expected_layout_sha256"),
            prop(result_value.val, "layout_sha256"),
          ),
        )
      },
    ),
    () => {
      v(
        same(
          prop(dimension_set.val, "expected_geometry_sha256"),
          prop(result_value.val, "geometry_sha256"),
        ),
      )
    },
  )
}

///|
fn update_dimension_controls() -> V {
  put(
    invoke(query_node.val, [v("separation-controls")]),
    "disabled",
    fallback(
      fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
        placement_dirty.val
      }),
      () => v(scalar(prop(layout.val, "instances"), "length") < 2.0),
    ),
  )
  |> ignore
  let ready : V = then_value(
    then_value(v(!truthy(busy.val)), () => {
      v(!truthy(v(!truthy(result_value.val))))
    }),
    () => v(!truthy(placement_dirty.val)),
  )
  let count : V = if truthy(current_dimension_set()) {
    prop(prop(dimension_set.val, "dimensions"), "length")
  } else {
    v(0)
  }
  put(
    invoke(query_node.val, [v("dimension-controls")]),
    "disabled",
    v(!truthy(ready)),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("dimension-add")]),
    "disabled",
    fallback(
      fallback(
        fallback(fallback(v(!truthy(ready)), () => v(number(count) >= 12.0)), () => {
          v(!truthy(measurement.val))
        }),
        () => {
          v(
            !same(
              prop(measurement.val, "layout_sha256"),
              opt(result_value.val, "layout_sha256"),
            ),
          )
        },
      ),
      () => {
        v(
          !same(
            prop(measurement.val, "geometry_sha256"),
            opt(result_value.val, "geometry_sha256"),
          ),
        )
      },
    ),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("dimension-remove")]),
    "disabled",
    fallback(v(!truthy(ready)), () => v(!truthy(count))),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("dimension-clear")]),
    "disabled",
    fallback(v(!truthy(ready)), () => v(!truthy(count))),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("dimension-export")]),
    "disabled",
    fallback(v(!truthy(ready)), () => v(!truthy(count))),
  )
  |> ignore
  undef()
}

///|
fn clear_dimension_drawing() -> V {
  call(dimension_urls.val, "forEach", [
    prop(global_value("URL"), "revokeObjectURL"),
  ])
  |> ignore
  ({
    dimension_urls.val = sequence([])
    dimension_urls.val
  })
  |> ignore
  call(invoke(query_node.val, [v("dimension-download")]), "replaceChildren", [])
  |> ignore
  undef()
}

///|
fn clear_dimensions(arg_0 : V) -> V {
  let message : V = default_value(arg_0, () => {
    v("No named pairs in this revision.")
  })
  ({
    dimension_set.val = absent
    dimension_set.val
  })
  |> ignore
  ({
    let prior = dimension_revision.val
    ({
      dimension_revision.val = combine(dimension_revision.val, v(1))
      dimension_revision.val
    })
    |> ignore
    prior
  })
  |> ignore
  clear_dimension_drawing() |> ignore
  if truthy(dimension_set_url.val) {
    call(global_value("URL"), "revokeObjectURL", [dimension_set_url.val])
    |> ignore
  }
  ({
    dimension_set_url.val = absent
    dimension_set_url.val
  })
  |> ignore
  call(invoke(query_node.val, [v("dimension-save")]), "replaceChildren", [])
  |> ignore
  call(invoke(query_node.val, [v("dimension-list")]), "replaceChildren", [])
  |> ignore
  put(invoke(query_node.val, [v("dimension-status")]), "textContent", message)
  |> ignore
  update_dimension_controls() |> ignore
  undef()
}

///|
fn show_dimension_set(set : V) -> V {
  clear_dimensions(undef()) |> ignore
  ({
    dimension_set.val = invoke(copy.val, [set])
    dimension_set.val
  })
  |> ignore
  for element_21546 in entries(call(prop(set, "dimensions"), "entries", [])) {
    let group_21546 : V = element_21546
    let i : V = opt(group_21546, "0")
    let item : V = opt(group_21546, "1")
    let option : V = call(global_value("document"), "createElement", [
      v("option"),
    ])
    put(option, "value", invoke(global_value("String"), [i])) |> ignore
    put(
      option,
      "textContent",
      v(
        "D" +
        string(combine(i, v(1))) +
        ": " +
        string(prop(item, "name")) +
        " (" +
        string(prop(prop(item, "endpoint_a"), "instance_id")) +
        "[" +
        string(prop(prop(item, "endpoint_a"), "vertex_index")) +
        "] → " +
        string(prop(prop(item, "endpoint_b"), "instance_id")) +
        "[" +
        string(prop(prop(item, "endpoint_b"), "vertex_index")) +
        "])",
      ),
    )
    |> ignore
    call(invoke(query_node.val, [v("dimension-list")]), "append", [option])
    |> ignore
  }
  put(invoke(query_node.val, [v("dimension-list")]), "value", v("0")) |> ignore
  ({
    dimension_set_url.val = call(global_value("URL"), "createObjectURL", [
      make(global_value("Blob"), [
        sequence([
          combine(
            call(global_value("JSON"), "stringify", [set, absent, v(2)]),
            v("\n"),
          ),
        ]),
        obj([("type", v("application/json"))]),
      ]),
    ])
    dimension_set_url.val
  })
  |> ignore
  let link : V = call(global_value("document"), "createElement", [v("a")])
  put(link, "href", dimension_set_url.val) |> ignore
  put(
    link,
    "download",
    v(string(prop(layout.val, "name")) + ".dimensions.json"),
  )
  |> ignore
  put(link, "textContent", v("Save named dimension set")) |> ignore
  call(invoke(query_node.val, [v("dimension-save")]), "append", [link])
  |> ignore
  put(
    invoke(query_node.val, [v("dimension-status")]),
    "textContent",
    v(
      string(prop(prop(set, "dimensions"), "length")) +
      " named pairs bound to layout " +
      string(prop(set, "expected_layout_sha256")) +
      ". Save the companion JSON and editable layout.",
    ),
  )
  |> ignore
  update_dimension_controls() |> ignore
  undef()
}

///|
fn dimension_request_matches(sheet : V, applied : V, set : V) -> V {
  let canonical : V = v(fn(value : V) -> V {
    return call(global_value("JSON"), "stringify", [
      obj([
        ("contract_id", opt(value, "contract_id")),
        ("expected_layout_sha256", opt(value, "expected_layout_sha256")),
        ("expected_geometry_sha256", opt(value, "expected_geometry_sha256")),
        (
          "dimensions",
          optional_method(opt(value, "dimensions"), "map", [
            v(fn(item : V) -> V {
              return obj([
                ("name", prop(item, "name")),
                (
                  "endpoint_a",
                  obj([
                    (
                      "instance_id",
                      opt(prop(item, "endpoint_a"), "instance_id"),
                    ),
                    (
                      "vertex_index",
                      opt(prop(item, "endpoint_a"), "vertex_index"),
                    ),
                  ]),
                ),
                (
                  "endpoint_b",
                  obj([
                    (
                      "instance_id",
                      opt(prop(item, "endpoint_b"), "instance_id"),
                    ),
                    (
                      "vertex_index",
                      opt(prop(item, "endpoint_b"), "vertex_index"),
                    ),
                  ]),
                ),
              ])
            }),
          ]),
        ),
      ]),
    ])
  })
  return then_value(
    then_value(
      then_value(
        then_value(
          v(
            same(
              prop(sheet, "contract_id"),
              v("moonmold.reference-dimension-drawing.v1"),
            ),
          ),
          () => {
            v(
              same(prop(sheet, "layout_sha256"), prop(applied, "layout_sha256")),
            )
          },
        ),
        () => {
          v(
            same(
              prop(sheet, "geometry_sha256"),
              prop(applied, "geometry_sha256"),
            ),
          )
        },
      ),
      () => {
        v(
          same(
            prop(sheet, "dimension_count"),
            prop(prop(set, "dimensions"), "length"),
          ),
        )
      },
    ),
    () => {
      v(
        same(
          invoke(canonical, [
            call(global_value("JSON"), "parse", [
              coalesce(opt(prop(sheet, "exports"), "dimensions"), () => {
                v("null")
              }),
            ]),
          ]),
          invoke(canonical, [set]),
        ),
      )
    },
  )
}

///|
fn next_id_value() -> V {
  let mut n : V = v(1)
  while truthy(
          call(prop(layout.val, "instances"), "some", [
            v(fn(item : V) -> V {
              return v(same(prop(item, "id"), v("reference-" + string(n))))
            }),
          ]),
        ) {
    ({
      let prior = n
      ({
        n = combine(n, v(1))
        n
      })
      |> ignore
      prior
    })
    |> ignore
  }
  return v("reference-" + string(n))
}

///|
fn publish_preview(arg_0 : V) -> V {
  let error_value : V = default_value(arg_0, () => absent)
  if truthy(
      fallback(
        v(
          !same(
            v(type_name(prop(global_value("globalThis"), "dispatchEvent"))),
            v("function"),
          ),
        ),
        () => v(!same(v(type_name(global_value("CustomEvent"))), v("function"))),
      ),
    ) {
    return undef()
  }
  call(global_value("globalThis"), "dispatchEvent", [
    make(global_value("CustomEvent"), [
      v("moonmold:preview"),
      obj([
        (
          "detail",
          obj([
            (
              "scene",
              coalesce(
                coalesce(
                  coalesce(opt(registration_preview.val, "next"), () => {
                    opt(face_preview.val, "next")
                  }),
                  () => opt(envelope_preview.val, "next"),
                ),
                () => result_value.val,
              ),
            ),
            ("selected", selected.val),
            ("name", prop(layout.val, "name")),
            ("busy", busy.val),
            ("dirty", placement_dirty.val),
            ("error", error_value),
          ]),
        ),
      ]),
    ]),
  ])
  |> ignore
  undef()
}

///|
fn render() -> V {
  publish_preview(undef()) |> ignore
  call(ctx.val, "clearRect", [
    v(0),
    v(0),
    prop(canvas.val, "width"),
    prop(canvas.val, "height"),
  ])
  |> ignore
  put(invoke(query_node.val, [v("angle-selection")]), "textContent", v(""))
  |> ignore
  put(
    invoke(query_node.val, [v("path-selection")]),
    "textContent",
    fallback(
      call(
        call(path_choices.val, "map", [
          v(fn(choice : V, i : V) -> V {
            let endpoint : V = path_endpoint(choice, undef())
            return v(
              string(combine(i, v(1))) +
              ". " +
              string(prop(choice, "instance_id")) +
              "[" +
              string(prop(choice, "vertex_index")) +
              "]" +
              string(
                if truthy(endpoint) {
                  combine(
                    combine(
                      v(": "),
                      call(prop(endpoint, "coordinates_mm"), "join", [v(", ")]),
                    ),
                    v(" mm"),
                  )
                } else {
                  v("")
                },
              ),
            )
          }),
        ]),
        "join",
        [v("\n")],
      ),
      () => v("Append 2 through 64 vertices in traversal order."),
    ),
  )
  |> ignore
  if truthy(v(!truthy(result_value.val))) {
    return undef()
  }
  let shown : V = coalesce(
    coalesce(
      coalesce(opt(registration_preview.val, "next"), () => {
        opt(face_preview.val, "next")
      }),
      () => opt(envelope_preview.val, "next"),
    ),
    () => result_value.val,
  )
  let yaw : V = v(
    number(
      invoke(global_value("Number"), [
        prop(invoke(query_node.val, [v("yaw")]), "value"),
      ]),
    ) *
    number(prop(global_value("Math"), "PI")) /
    180.0,
  )
  let pitch : V = v(
    number(
      invoke(global_value("Number"), [
        prop(invoke(query_node.val, [v("pitch")]), "value"),
      ]),
    ) *
    number(prop(global_value("Math"), "PI")) /
    180.0,
  )
  let center : V = call(prop(prop(shown, "bounds"), "min"), "map", [
    v(fn(n : V, i : V) -> V {
      return v(
        number(combine(n, lookup(prop(prop(shown, "bounds"), "max"), i))) / 2.0,
      )
    }),
  ])
  let mut extent : V = v(1.0e-12)
  let project : V = v(fn(point : V) -> V {
    let group_29046 : V = call(point, "map", [
      v(fn(n : V, i : V) -> V {
        return v(number(n) - number(lookup(center, i)))
      }),
    ])
    let x : V = opt(group_29046, "0")
    let y : V = opt(group_29046, "1")
    let z : V = opt(group_29046, "2")
    let u : V = v(
      number(x) * number(call(global_value("Math"), "cos", [yaw])) -
      number(y) * number(call(global_value("Math"), "sin", [yaw])),
    )
    let v_value : V = v(
      number(
        combine(
          v(number(x) * number(call(global_value("Math"), "sin", [yaw]))),
          v(number(y) * number(call(global_value("Math"), "cos", [yaw]))),
        ),
      ) *
      number(call(global_value("Math"), "sin", [pitch])) -
      number(z) * number(call(global_value("Math"), "cos", [pitch])),
    )
    ({
      extent = call(global_value("Math"), "max", [
        extent,
        call(global_value("Math"), "abs", [u]),
        call(global_value("Math"), "abs", [v_value]),
      ])
      extent
    })
    |> ignore
    return sequence([u, v_value])
  })
  let points : V = call(prop(shown, "vertices"), "map", [project])
  let envelope_points : V = if truthy(envelope_preview.val) {
    call(global_value("Array"), "from", [
      obj([("length", v(8))]),
      v(fn(__value : V, corner : V) -> V {
        return invoke(project, [
          call(
            prop(
              prop(prop(envelope_preview.val, "next"), "envelope_fit"),
              "center_mm",
            ),
            "map",
            [
              v(fn(n : V, i : V) -> V {
                return combine(
                  n,
                  v(
                    number(
                      if truthy(
                          v(
                            number(
                              v(number(corner).to_int() >> number(i).to_int()),
                            ).to_int() &
                            number(v(1)).to_int(),
                          ),
                        ) {
                        v(0.5)
                      } else {
                        v(-0.5)
                      },
                    ) *
                    number(
                      lookup(
                        prop(
                          prop(
                            prop(envelope_preview.val, "next"),
                            "envelope_fit",
                          ),
                          "size_mm",
                        ),
                        i,
                      ),
                    ),
                  ),
                )
              }),
            ],
          ),
        ])
      }),
    ])
  } else {
    sequence([])
  }
  let zoom : V = v(170.0 / number(extent))
  for part in entries(prop(shown, "parts")) {
    put(
      ctx.val,
      "strokeStyle",
      if truthy(v(same(prop(part, "id"), selected.val))) {
        v("#ffe6a6")
      } else {
        v("#63aaa5")
      },
    )
    |> ignore
    put(
      ctx.val,
      "lineWidth",
      if truthy(v(same(prop(part, "id"), selected.val))) {
        v(1.5)
      } else {
        v(1)
      },
    )
    |> ignore
    call(ctx.val, "beginPath", []) |> ignore
    let end : V = combine(
      prop(prop(part, "triangle_range"), "start"),
      prop(prop(part, "triangle_range"), "count"),
    )
    for n = prop(prop(part, "triangle_range"), "start")
        truthy(v(number(n) < number(end)))
        n = v(number(n) + 1.0) {
      let face : V = lookup(prop(shown, "triangles"), n)
      for i = v(0); truthy(v(number(i) < 3.0)); i = v(number(i) + 1.0) {
        let a : V = lookup(points, lookup(face, i))
        let b : V = lookup(
          points,
          lookup(face, v(number(combine(i, v(1))).mod(3.0))),
        )
        call(ctx.val, "moveTo", [
          combine(v(500), v(number(lookup(a, v(0))) * number(zoom))),
          combine(v(200), v(number(lookup(a, v(1))) * number(zoom))),
        ])
        |> ignore
        call(ctx.val, "lineTo", [
          combine(v(500), v(number(lookup(b, v(0))) * number(zoom))),
          combine(v(200), v(number(lookup(b, v(1))) * number(zoom))),
        ])
        |> ignore
      }
    }
    call(ctx.val, "stroke", []) |> ignore
  }
  if truthy(
      then_value(
        then_value(
          then_value(
            then_value(
              then_value(
                then_value(defect_report.val, () => {
                  v(!truthy(placement_dirty.val))
                }),
                () => v(!truthy(registration_preview.val)),
              ),
              () => v(!truthy(face_preview.val)),
            ),
            () => v(!truthy(envelope_preview.val)),
          ),
          () => v(same(prop(defect_report.val, "instance_id"), selected.val)),
        ),
        () => {
          v(
            same(
              prop(defect_report.val, "layout_sha256"),
              prop(result_value.val, "layout_sha256"),
            ),
          )
        },
      ),
    ) {
    for edge in entries(prop(defect_report.val, "defects")) {
      let part : V = call(prop(result_value.val, "parts"), "find", [
        v(fn(p : V) -> V { return v(same(prop(p, "id"), selected.val)) }),
      ])
      let use_value : V = lookup(prop(edge, "uses"), v(0))
      let group_30431 : V = call(
        prop(use_value, "local_vertex_indices"),
        "map",
        [
          v(fn(v_value : V) -> V {
            return lookup(
              points,
              combine(prop(prop(part, "vertex_range"), "start"), v_value),
            )
          }),
        ],
      )
      let a : V = opt(group_30431, "0")
      let b : V = opt(group_30431, "1")
      put(
        ctx.val,
        "strokeStyle",
        if truthy(
            v(
              same(
                prop(edge, "id"),
                prop(invoke(query_node.val, [v("defect-edge")]), "value"),
              ),
            ),
          ) {
          v("#ffffff")
        } else {
          lookup(
            obj([
              ("boundary", v("#ff8833")),
              ("nonmanifold", v("#ec66ff")),
              ("inconsistent", v("#5599ff")),
            ]),
            prop(edge, "kind"),
          )
        },
      )
      |> ignore
      put(
        ctx.val,
        "lineWidth",
        if truthy(
            v(
              same(
                prop(edge, "id"),
                prop(invoke(query_node.val, [v("defect-edge")]), "value"),
              ),
            ),
          ) {
          v(5)
        } else {
          v(3)
        },
      )
      |> ignore
      call(ctx.val, "beginPath", []) |> ignore
      call(ctx.val, "moveTo", [
        combine(v(500), v(number(lookup(a, v(0))) * number(zoom))),
        combine(v(200), v(number(lookup(a, v(1))) * number(zoom))),
      ])
      |> ignore
      call(ctx.val, "lineTo", [
        combine(v(500), v(number(lookup(b, v(0))) * number(zoom))),
        combine(v(200), v(number(lookup(b, v(1))) * number(zoom))),
      ])
      |> ignore
      call(ctx.val, "stroke", []) |> ignore
      if truthy(
          v(
            same(
              prop(edge, "id"),
              prop(invoke(query_node.val, [v("defect-edge")]), "value"),
            ),
          ),
        ) {
        put(ctx.val, "fillStyle", v("#ffffff")) |> ignore
        call(ctx.val, "fillText", [
          prop(edge, "id"),
          combine(
            v(505),
            v(
              number(combine(lookup(a, v(0)), lookup(b, v(0)))) /
              2.0 *
              number(zoom),
            ),
          ),
          combine(
            v(195),
            v(
              number(combine(lookup(a, v(1)), lookup(b, v(1)))) /
              2.0 *
              number(zoom),
            ),
          ),
        ])
        |> ignore
      }
    }
  }
  if truthy(prop(envelope_points, "length")) {
    put(ctx.val, "strokeStyle", v("#9bb8ff")) |> ignore
    put(ctx.val, "lineWidth", v(1)) |> ignore
    call(ctx.val, "beginPath", []) |> ignore
    for corner = v(0)
        truthy(v(number(corner) < 8.0))
        corner = v(number(corner) + 1.0) {
      for axis = v(0)
          truthy(v(number(axis) < 3.0))
          axis = v(number(axis) + 1.0) {
        let other : V = v(
          number(corner).to_int() ^
          number(v(number(v(1)).to_int() << number(axis).to_int())).to_int(),
        )
        if truthy(v(number(other) < number(corner))) {
          continue
        }
        let a : V = lookup(envelope_points, corner)
        let b : V = lookup(envelope_points, other)
        call(ctx.val, "moveTo", [
          combine(v(500), v(number(lookup(a, v(0))) * number(zoom))),
          combine(v(200), v(number(lookup(a, v(1))) * number(zoom))),
        ])
        |> ignore
        call(ctx.val, "lineTo", [
          combine(v(500), v(number(lookup(b, v(0))) * number(zoom))),
          combine(v(200), v(number(lookup(b, v(1))) * number(zoom))),
        ])
        |> ignore
      }
    }
    call(ctx.val, "stroke", []) |> ignore
  }
  put(ctx.val, "fillStyle", v("#b2c7d2")) |> ignore
  put(ctx.val, "font", v("15px system-ui")) |> ignore
  call(ctx.val, "fillText", [
    v(
      string(prop(shown, "instance_count")) +
      " instances · selected: " +
      string(selected.val) +
      string(
        if truthy(registration_preview.val) {
          v(" · REGISTRATION PREVIEW (not applied)")
        } else if truthy(face_preview.val) {
          v(" · FACE PREVIEW (not applied)")
        } else if truthy(envelope_preview.val) {
          v(" · FIT PREVIEW (not applied)")
        } else {
          v("")
        },
      ),
    ),
    v(15),
    v(25),
  ])
  |> ignore
  let registration_choice : V = registration_selection()
  put(
    invoke(query_node.val, [v("registration-selection")]),
    "textContent",
    if truthy(registration_choice) {
      call(
        call(sequence([v("moving"), v("fixed")]), "map", [
          v(fn(side : V) -> V {
            return combine(
              v(
                string(
                  if truthy(v(same(side, v("moving")))) {
                    v("Moving")
                  } else {
                    v("Fixed")
                  },
                ) +
                " " +
                string(prop(lookup(registration_choice, side), "instance_id")) +
                ": vertices 0–" +
                string(
                  v(
                    scalar(
                      prop(
                        prop(lookup(registration_choice, side), "part"),
                        "vertex_range",
                      ),
                      "count",
                    ) -
                    1.0,
                  ),
                ) +
                "\n",
              ),
              call(
                call(
                  prop(lookup(registration_choice, side), "indices"),
                  "map",
                  [
                    v(fn(vertex : V, i : V) -> V {
                      return v(
                        string(
                          if truthy(v(same(side, v("moving")))) {
                            v("M")
                          } else {
                            v("F")
                          },
                        ) +
                        string(combine(i, v(1))) +
                        " [" +
                        string(
                          lookup(
                            prop(
                              lookup(registration_choice, side),
                              "vertex_indices",
                            ),
                            i,
                          ),
                        ) +
                        "]: " +
                        string(
                          call(
                            lookup(prop(shown, "vertices"), vertex),
                            "join",
                            [v(", ")],
                          ),
                        ) +
                        " mm",
                      )
                    }),
                  ],
                ),
                "join",
                [v("\n")],
              ),
            )
          }),
        ]),
        "join",
        [v("\n")],
      )
    } else {
      call(
        call(sequence([v("moving"), v("fixed")]), "map", [
          v(fn(side : V) -> V {
            let id : V = if truthy(v(same(side, v("moving")))) {
              selected.val
            } else {
              prop(invoke(query_node.val, [v("registration-fixed")]), "value")
            }
            let part : V = call(prop(result_value.val, "parts"), "find", [
              v(fn(part : V) -> V { return v(same(prop(part, "id"), id)) }),
            ])
            return if truthy(part) {
              v(
                string(
                  if truthy(v(same(side, v("moving")))) {
                    v("Moving")
                  } else {
                    v("Fixed")
                  },
                ) +
                " " +
                string(id) +
                ": choose three ordered local vertices from 0–" +
                string(v(scalar(prop(part, "vertex_range"), "count") - 1.0)) +
                ".",
              )
            } else {
              v("Choose a different fixed reference.")
            }
          }),
        ]),
        "join",
        [v("\n")],
      )
    },
  )
  |> ignore
  if truthy(
      then_value(
        then_value(
          then_value(registration_choice, () => v(!truthy(placement_dirty.val))),
          () => v(!truthy(face_preview.val)),
        ),
        () => v(!truthy(envelope_preview.val)),
      ),
    ) {
    for side in entries(sequence([v("moving"), v("fixed")])) {
      put(
        ctx.val,
        "strokeStyle",
        if truthy(v(same(side, v("moving")))) {
          v("#ffc277")
        } else {
          v("#73dcff")
        },
      )
      |> ignore
      put(ctx.val, "fillStyle", prop(ctx.val, "strokeStyle")) |> ignore
      call(ctx.val, "beginPath", []) |> ignore
      call(prop(lookup(registration_choice, side), "indices"), "forEach", [
        v(fn(vertex : V, i : V) -> V {
          let p : V = lookup(points, vertex)
          let x : V = combine(v(500), v(number(lookup(p, v(0))) * number(zoom)))
          let y : V = combine(v(200), v(number(lookup(p, v(1))) * number(zoom)))
          call(ctx.val, "moveTo", [v(number(x) - 6.0), y]) |> ignore
          call(ctx.val, "lineTo", [combine(x, v(6)), y]) |> ignore
          call(ctx.val, "moveTo", [x, v(number(y) - 6.0)]) |> ignore
          call(ctx.val, "lineTo", [x, combine(y, v(6))]) |> ignore
          call(ctx.val, "fillText", [
            v(
              string(
                if truthy(v(same(side, v("moving")))) {
                  v("M")
                } else {
                  v("F")
                },
              ) +
              string(combine(i, v(1))),
            ),
            combine(x, v(8)),
            combine(
              y,
              if truthy(v(same(side, v("moving")))) {
                v(-10.0)
              } else {
                v(18)
              },
            ),
          ])
          |> ignore
          undef()
        }),
      ])
      |> ignore
      call(ctx.val, "stroke", []) |> ignore
    }
    if truthy(registration_preview.val) {
      put(ctx.val, "strokeStyle", v("#ff88d6")) |> ignore
      call(ctx.val, "beginPath", []) |> ignore
      call(prop(prop(registration_choice, "moving"), "indices"), "forEach", [
        v(fn(vertex : V, i : V) -> V {
          let a : V = lookup(points, vertex)
          let b : V = lookup(
            points,
            lookup(prop(prop(registration_choice, "fixed"), "indices"), i),
          )
          call(ctx.val, "moveTo", [
            combine(v(500), v(number(lookup(a, v(0))) * number(zoom))),
            combine(v(200), v(number(lookup(a, v(1))) * number(zoom))),
          ])
          |> ignore
          call(ctx.val, "lineTo", [
            combine(v(500), v(number(lookup(b, v(0))) * number(zoom))),
            combine(v(200), v(number(lookup(b, v(1))) * number(zoom))),
          ])
          |> ignore
          undef()
        }),
      ])
      |> ignore
      call(ctx.val, "stroke", []) |> ignore
    }
  }
  let face_choice : V = face_selection()
  put(
    invoke(query_node.val, [v("face-placement-selection")]),
    "textContent",
    if truthy(face_choice) {
      combine(
        v(
          string(selected.val) +
          ": triangles 0–" +
          string(
            v(
              scalar(prop(prop(face_choice, "part"), "triangle_range"), "count") -
              1.0,
            ),
          ) +
          "; picked " +
          string(prop(face_choice, "index")) +
          ". Local vertices " +
          string(call(prop(face_choice, "local"), "join", [v(", ")])) +
          ".\n",
        ),
        call(
          call(prop(face_choice, "indices"), "map", [
            v(fn(vertex : V, i : V) -> V {
              return v(
                string(lookup(sequence([v("A"), v("B"), v("C")]), i)) +
                ": " +
                string(
                  call(lookup(prop(shown, "vertices"), vertex), "join", [
                    v(", "),
                  ]),
                ) +
                " mm",
              )
            }),
          ]),
          "join",
          [v("\n")],
        ),
      )
    } else {
      v("Choose a valid current local triangle.")
    },
  )
  |> ignore
  if truthy(
      then_value(
        then_value(
          then_value(face_choice, () => v(!truthy(placement_dirty.val))),
          () => v(!truthy(envelope_preview.val)),
        ),
        () => v(!truthy(registration_preview.val)),
      ),
    ) {
    put(ctx.val, "strokeStyle", v("#ff88d6")) |> ignore
    put(ctx.val, "lineWidth", v(3)) |> ignore
    call(ctx.val, "beginPath", []) |> ignore
    call(prop(face_choice, "indices"), "forEach", [
      v(fn(vertex : V, i : V) -> V {
        let a : V = lookup(points, vertex)
        let b : V = lookup(
          points,
          lookup(
            prop(face_choice, "indices"),
            v(number(combine(i, v(1))).mod(3.0)),
          ),
        )
        call(ctx.val, "moveTo", [
          combine(v(500), v(number(lookup(a, v(0))) * number(zoom))),
          combine(v(200), v(number(lookup(a, v(1))) * number(zoom))),
        ])
        |> ignore
        call(ctx.val, "lineTo", [
          combine(v(500), v(number(lookup(b, v(0))) * number(zoom))),
          combine(v(200), v(number(lookup(b, v(1))) * number(zoom))),
        ])
        |> ignore
        put(ctx.val, "fillStyle", v("#ff88d6")) |> ignore
        call(ctx.val, "fillText", [
          v("Face " + string(lookup(sequence([v("A"), v("B"), v("C")]), i))),
          combine(v(510), v(number(lookup(a, v(0))) * number(zoom))),
          combine(v(190), v(number(lookup(a, v(1))) * number(zoom))),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    call(ctx.val, "stroke", []) |> ignore
  }
  if truthy(
      then_value(
        then_value(
          then_value(
            then_value(v(!truthy(registration_preview.val)), () => {
              v(!truthy(face_preview.val))
            }),
            () => v(!truthy(envelope_preview.val)),
          ),
          () => v(!truthy(placement_dirty.val)),
        ),
        () => prop(path_choices.val, "length"),
      ),
    ) {
    let ends : V = call(
      call(
        call(path_choices.val, "map", [
          v(fn(choice : V) -> V { return path_endpoint(choice, undef()) }),
        ]),
        "filter",
        [global_value("Boolean")],
      ),
      "map",
      [
        v(fn(endpoint : V) -> V {
          let p : V = lookup(points, prop(endpoint, "layout_vertex_index"))
          return sequence([
            combine(v(500), v(number(lookup(p, v(0))) * number(zoom))),
            combine(v(200), v(number(lookup(p, v(1))) * number(zoom))),
          ])
        }),
      ],
    )
    put(ctx.val, "strokeStyle", v("#ffb668")) |> ignore
    put(ctx.val, "fillStyle", v("#ffb668")) |> ignore
    put(ctx.val, "lineWidth", v(3)) |> ignore
    call(ctx.val, "beginPath", []) |> ignore
    for i = v(1)
        truthy(v(number(i) < scalar(ends, "length")))
        i = v(number(i) + 1.0) {
      call(
        ctx.val,
        "moveTo",
        spread([
          v(
            call(global_value("Array"), "from", [
              lookup(ends, v(number(i) - 1.0)),
            ]),
          ),
        ]).cast(),
      )
      |> ignore
      call(
        ctx.val,
        "lineTo",
        spread([v(call(global_value("Array"), "from", [lookup(ends, i)]))]).cast(),
      )
      |> ignore
    }
    if truthy(
        then_value(
          prop(invoke(query_node.val, [v("path-closed")]), "checked"),
          () => v(scalar(ends, "length") > 1.0),
        ),
      ) {
      call(
        ctx.val,
        "moveTo",
        spread([
          v(call(global_value("Array"), "from", [call(ends, "at", [v(-1.0)])])),
        ]).cast(),
      )
      |> ignore
      call(
        ctx.val,
        "lineTo",
        spread([v(call(global_value("Array"), "from", [lookup(ends, v(0))]))]).cast(),
      )
      |> ignore
    }
    call(ctx.val, "stroke", []) |> ignore
    call(ends, "forEach", [
      v(fn(arg_0 : V, i : V) -> V {
        let group_34865 : V = arg_0
        let x : V = opt(group_34865, "0")
        let y : V = opt(group_34865, "1")
        return call(ctx.val, "fillText", [
          v("Path " + string(combine(i, v(1)))),
          combine(x, v(10)),
          combine(y, v(20)),
        ])
      }),
    ])
    |> ignore
    if truthy(path_report.val) {
      call(ctx.val, "fillText", [
        v(
          "Path: " +
          string(
            invoke(global_value("Number"), [
              call(prop(path_report.val, "total_length_mm"), "toPrecision", [
                v(8),
              ]),
            ]),
          ) +
          " mm (3D)",
        ),
        v(15),
        v(67),
      ])
      |> ignore
    }
  }
  if truthy(
      then_value(
        then_value(
          then_value(v(!truthy(registration_preview.val)), () => {
            v(!truthy(face_preview.val))
          }),
          () => v(!truthy(envelope_preview.val)),
        ),
        () => v(!truthy(placement_dirty.val)),
      ),
    ) {
    let chosen : V = call(sequence([v("a"), v("b"), v("c")]), "map", [
      v(angle_endpoint),
    ])
    put(
      invoke(query_node.val, [v("angle-selection")]),
      "textContent",
      call(
        call(chosen, "map", [
          v(fn(endpoint : V, i : V) -> V {
            return if truthy(endpoint) {
              v(
                string(
                  lookup(sequence([v("A"), v("B (angle vertex)"), v("C")]), i),
                ) +
                " " +
                string(prop(endpoint, "instance_id")) +
                "[" +
                string(prop(endpoint, "vertex_index")) +
                "]: " +
                string(
                  call(prop(endpoint, "coordinates_mm"), "join", [v(", ")]),
                ) +
                " mm",
              )
            } else {
              v(
                string(
                  lookup(sequence([v("A"), v("B (angle vertex)"), v("C")]), i),
                ) +
                ": choose a valid local vertex",
              )
            }
          }),
        ]),
        "join",
        [v("\n")],
      ),
    )
    |> ignore
    let ends : V = call(chosen, "map", [
      v(fn(endpoint : V) -> V {
        return if truthy(endpoint) {
          sequence([
            combine(
              v(500),
              v(
                number(
                  lookup(
                    lookup(points, prop(endpoint, "layout_vertex_index")),
                    v(0),
                  ),
                ) *
                number(zoom),
              ),
            ),
            combine(
              v(200),
              v(
                number(
                  lookup(
                    lookup(points, prop(endpoint, "layout_vertex_index")),
                    v(1),
                  ),
                ) *
                number(zoom),
              ),
            ),
          ])
        } else {
          absent
        }
      }),
    ])
    put(ctx.val, "strokeStyle", v("#a5ed90")) |> ignore
    put(ctx.val, "lineWidth", v(3)) |> ignore
    call(ctx.val, "beginPath", []) |> ignore
    for side in entries(sequence([v(0), v(2)])) {
      if truthy(then_value(lookup(ends, v(1)), () => lookup(ends, side))) {
        call(
          ctx.val,
          "moveTo",
          spread([v(call(global_value("Array"), "from", [lookup(ends, v(1))]))]).cast(),
        )
        |> ignore
        call(
          ctx.val,
          "lineTo",
          spread([v(call(global_value("Array"), "from", [lookup(ends, side)]))]).cast(),
        )
        |> ignore
      }
    }
    call(ctx.val, "stroke", []) |> ignore
    call(ends, "forEach", [
      v(fn(point : V, i : V) -> V {
        if truthy(v(!truthy(point))) {
          return undef()
        }
        let group_35855 : V = point
        let x : V = opt(group_35855, "0")
        let y : V = opt(group_35855, "1")
        put(
          ctx.val,
          "strokeStyle",
          if truthy(v(same(i, v(1)))) {
            v("#ffd46e")
          } else {
            v("#a5ed90")
          },
        )
        |> ignore
        call(ctx.val, "beginPath", []) |> ignore
        call(ctx.val, "moveTo", [v(number(x) - 6.0), v(number(y) - 6.0)])
        |> ignore
        call(ctx.val, "lineTo", [combine(x, v(6)), combine(y, v(6))]) |> ignore
        call(ctx.val, "moveTo", [v(number(x) - 6.0), combine(y, v(6))])
        |> ignore
        call(ctx.val, "lineTo", [combine(x, v(6)), v(number(y) - 6.0)])
        |> ignore
        call(ctx.val, "stroke", []) |> ignore
        put(ctx.val, "fillStyle", prop(ctx.val, "strokeStyle")) |> ignore
        call(ctx.val, "fillText", [
          lookup(
            sequence([v("Angle A"), v("Angle B (vertex)"), v("Angle C")]),
            i,
          ),
          combine(x, v(10)),
          v(number(y) - 10.0),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    if truthy(angle_report.val) {
      call(ctx.val, "fillText", [
        v(
          "ABC at B: " +
          string(
            invoke(global_value("Number"), [
              call(prop(angle_report.val, "angle_abc_degrees"), "toPrecision", [
                v(8),
              ]),
            ]),
          ) +
          "° (3D)",
        ),
        v(15),
        v(47),
      ])
      |> ignore
    }
  }
  if truthy(
      then_value(
        then_value(
          then_value(
            then_value(
              then_value(v(!truthy(registration_preview.val)), () => {
                v(!truthy(face_preview.val))
              }),
              () => v(!truthy(envelope_preview.val)),
            ),
            () => measurement.val,
          ),
          () => {
            v(
              same(
                prop(measurement.val, "layout_sha256"),
                prop(result_value.val, "layout_sha256"),
              ),
            )
          },
        ),
        () => {
          v(
            same(
              prop(measurement.val, "geometry_sha256"),
              prop(result_value.val, "geometry_sha256"),
            ),
          )
        },
      ),
    ) {
    let ends : V = call(
      sequence([
        prop(measurement.val, "endpoint_a"),
        prop(measurement.val, "endpoint_b"),
      ]),
      "map",
      [
        v(fn(endpoint : V) -> V {
          let p : V = lookup(points, prop(endpoint, "layout_vertex_index"))
          return sequence([
            combine(v(500), v(number(lookup(p, v(0))) * number(zoom))),
            combine(v(200), v(number(lookup(p, v(1))) * number(zoom))),
          ])
        }),
      ],
    )
    put(ctx.val, "strokeStyle", v("#ff80d5")) |> ignore
    put(ctx.val, "lineWidth", v(3)) |> ignore
    call(ctx.val, "beginPath", []) |> ignore
    call(
      ctx.val,
      "moveTo",
      spread([v(call(global_value("Array"), "from", [lookup(ends, v(0))]))]).cast(),
    )
    |> ignore
    call(
      ctx.val,
      "lineTo",
      spread([v(call(global_value("Array"), "from", [lookup(ends, v(1))]))]).cast(),
    )
    |> ignore
    call(ctx.val, "stroke", []) |> ignore
    call(ends, "forEach", [
      v(fn(arg_0 : V, i : V) -> V {
        let group_36768 : V = arg_0
        let x : V = opt(group_36768, "0")
        let y : V = opt(group_36768, "1")
        put(
          ctx.val,
          "strokeStyle",
          if truthy(i) {
            v("#ff80d5")
          } else {
            v("#73dcff")
          },
        )
        |> ignore
        call(ctx.val, "beginPath", []) |> ignore
        call(ctx.val, "moveTo", [v(number(x) - 7.0), y]) |> ignore
        call(ctx.val, "lineTo", [combine(x, v(7)), y]) |> ignore
        call(ctx.val, "moveTo", [x, v(number(y) - 7.0)]) |> ignore
        call(ctx.val, "lineTo", [x, combine(y, v(7))]) |> ignore
        call(ctx.val, "stroke", []) |> ignore
        put(ctx.val, "fillStyle", prop(ctx.val, "strokeStyle")) |> ignore
        call(ctx.val, "fillText", [
          if truthy(i) {
            v("B")
          } else {
            v("A")
          },
          combine(x, v(10)),
          combine(y, if truthy(i) { v(18) } else { v(-10.0) }),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  if truthy(
      then_value(
        then_value(
          then_value(
            then_value(
              then_value(
                then_value(v(!truthy(registration_preview.val)), () => {
                  v(!truthy(face_preview.val))
                }),
                () => v(!truthy(envelope_preview.val)),
              ),
              () => v(!truthy(placement_dirty.val)),
            ),
            () => separation_report.val,
          ),
          () => {
            v(
              same(
                prop(separation_report.val, "layout_sha256"),
                prop(result_value.val, "layout_sha256"),
              ),
            )
          },
        ),
        () => {
          v(
            same(
              prop(separation_report.val, "geometry_sha256"),
              prop(result_value.val, "geometry_sha256"),
            ),
          )
        },
      ),
    ) {
    let witnesses : V = sequence([
      prop(separation_report.val, "witness_a"),
      prop(separation_report.val, "witness_b"),
    ])
    let ends : V = call(witnesses, "map", [
      v(fn(w : V) -> V {
        let p : V = invoke(project, [prop(w, "coordinates_mm")])
        return sequence([
          combine(v(500), v(number(lookup(p, v(0))) * number(zoom))),
          combine(v(200), v(number(lookup(p, v(1))) * number(zoom))),
        ])
      }),
    ])
    put(ctx.val, "strokeStyle", v("#ff80d5")) |> ignore
    put(ctx.val, "lineWidth", v(3)) |> ignore
    call(ctx.val, "beginPath", []) |> ignore
    call(
      ctx.val,
      "moveTo",
      spread([v(call(global_value("Array"), "from", [lookup(ends, v(0))]))]).cast(),
    )
    |> ignore
    call(
      ctx.val,
      "lineTo",
      spread([v(call(global_value("Array"), "from", [lookup(ends, v(1))]))]).cast(),
    )
    |> ignore
    call(ctx.val, "stroke", []) |> ignore
    call(witnesses, "forEach", [
      v(fn(w : V, i : V) -> V {
        put(
          ctx.val,
          "strokeStyle",
          if truthy(i) {
            v("#ff80d5")
          } else {
            v("#73dcff")
          },
        )
        |> ignore
        put(ctx.val, "fillStyle", prop(ctx.val, "strokeStyle")) |> ignore
        call(ctx.val, "beginPath", []) |> ignore
        let part : V = call(prop(result_value.val, "parts"), "find", [
          v(fn(p : V) -> V {
            return v(same(prop(p, "id"), prop(w, "instance_id")))
          }),
        ])
        let face : V = lookup(
          prop(result_value.val, "triangles"),
          combine(
            prop(prop(part, "triangle_range"), "start"),
            prop(w, "triangle_index"),
          ),
        )
        for j = v(0); truthy(v(number(j) < 3.0)); j = v(number(j) + 1.0) {
          let a : V = lookup(points, lookup(face, j))
          let b : V = lookup(
            points,
            lookup(face, v(number(combine(j, v(1))).mod(3.0))),
          )
          call(ctx.val, "moveTo", [
            combine(v(500), v(number(lookup(a, v(0))) * number(zoom))),
            combine(v(200), v(number(lookup(a, v(1))) * number(zoom))),
          ])
          |> ignore
          call(ctx.val, "lineTo", [
            combine(v(500), v(number(lookup(b, v(0))) * number(zoom))),
            combine(v(200), v(number(lookup(b, v(1))) * number(zoom))),
          ])
          |> ignore
        }
        let group_38004 : V = lookup(ends, i)
        let x : V = opt(group_38004, "0")
        let y : V = opt(group_38004, "1")
        call(ctx.val, "moveTo", [v(number(x) - 7.0), y]) |> ignore
        call(ctx.val, "lineTo", [combine(x, v(7)), y]) |> ignore
        call(ctx.val, "moveTo", [x, v(number(y) - 7.0)]) |> ignore
        call(ctx.val, "lineTo", [x, combine(y, v(7))]) |> ignore
        call(ctx.val, "stroke", []) |> ignore
        call(ctx.val, "fillText", [
          if truthy(i) {
            v("Gap B")
          } else {
            v("Gap A")
          },
          combine(x, v(10)),
          combine(y, if truthy(i) { v(18) } else { v(-10.0) }),
        ])
        |> ignore
        undef()
      }),
    ])
    |> ignore
    put(ctx.val, "fillStyle", v("#ffbce8")) |> ignore
    call(ctx.val, "fillText", [
      v(
        "Surface gap: " +
        string(
          invoke(global_value("Number"), [
            call(prop(separation_report.val, "distance_mm"), "toPrecision", [
              v(8),
            ]),
          ]),
        ) +
        " mm (3D)",
      ),
      v(15),
      v(87),
    ])
    |> ignore
  }
  undef()
}

///|
fn select_part() -> V {
  clear_defects() |> ignore
  clear_registration_preview() |> ignore
  let previous_fixed : V = prop(
    invoke(query_node.val, [v("registration-fixed")]),
    "value",
  )
  let fixed_references : V = call(prop(layout.val, "instances"), "filter", [
    v(fn(item : V) -> V { return v(!same(prop(item, "id"), selected.val)) }),
  ])
  call(invoke(query_node.val, [v("registration-fixed")]), "replaceChildren", [])
  |> ignore
  for item in entries(fixed_references) {
    let option : V = call(global_value("document"), "createElement", [
      v("option"),
    ])
    put(option, "value", prop(item, "id")) |> ignore
    put(option, "textContent", prop(item, "id")) |> ignore
    call(invoke(query_node.val, [v("registration-fixed")]), "append", [option])
    |> ignore
  }
  put(
    invoke(query_node.val, [v("registration-fixed")]),
    "value",
    if truthy(
        call(fixed_references, "some", [
          v(fn(item : V) -> V {
            return v(same(prop(item, "id"), previous_fixed))
          }),
        ]),
      ) {
      previous_fixed
    } else {
      coalesce(opt(lookup(fixed_references, v(0)), "id"), () => v(""))
    },
  )
  |> ignore
  for side in entries(sequence([v("moving"), v("fixed")])) {
    for i = v(1); truthy(v(number(i) <= 3.0)); i = v(number(i) + 1.0) {
      put(
        invoke(query_node.val, [
          combine(combine(combine(v("registration-"), side), v("-")), i),
        ]),
        "value",
        v(""),
      )
      |> ignore
    }
  }
  update_registration_ranges() |> ignore
  clear_face_preview() |> ignore
  put(invoke(query_node.val, [v("face-placement-triangle")]), "value", v("0"))
  |> ignore
  let face_part : V = optional_method(opt(result_value.val, "parts"), "find", [
    v(fn(part : V) -> V { return v(same(prop(part, "id"), selected.val)) }),
  ])
  if truthy(face_part) {
    put(
      invoke(query_node.val, [v("face-placement-triangle")]),
      "max",
      invoke(global_value("String"), [
        v(scalar(prop(face_part, "triangle_range"), "count") - 1.0),
      ]),
    )
    |> ignore
  }
  clear_envelope_preview() |> ignore
  clear_islands() |> ignore
  ({
    placement_dirty.val = v(false)
    placement_dirty.val
  })
  |> ignore
  call(invoke(query_node.val, [v("cut-targets")]), "replaceChildren", [])
  |> ignore
  for instance in entries(prop(layout.val, "instances")) {
    let option : V = call(global_value("document"), "createElement", [
      v("option"),
    ])
    put(option, "value", prop(instance, "id")) |> ignore
    put(option, "textContent", prop(instance, "id")) |> ignore
    put(option, "selected", v(same(prop(instance, "id"), selected.val)))
    |> ignore
    call(invoke(query_node.val, [v("cut-targets")]), "append", [option])
    |> ignore
  }
  call(invoke(query_node.val, [v("arrange-targets")]), "replaceChildren", [])
  |> ignore
  for instance in entries(prop(layout.val, "instances")) {
    let option : V = call(global_value("document"), "createElement", [
      v("option"),
    ])
    put(option, "value", prop(instance, "id")) |> ignore
    put(option, "textContent", prop(instance, "id")) |> ignore
    put(option, "selected", v(same(prop(instance, "id"), selected.val)))
    |> ignore
    call(invoke(query_node.val, [v("arrange-targets")]), "append", [option])
    |> ignore
  }
  call(invoke(query_node.val, [v("replace-targets")]), "replaceChildren", [])
  |> ignore
  for instance in entries(prop(layout.val, "instances")) {
    let option : V = call(global_value("document"), "createElement", [
      v("option"),
    ])
    put(option, "value", prop(instance, "id")) |> ignore
    put(option, "textContent", prop(instance, "id")) |> ignore
    put(option, "selected", v(same(prop(instance, "id"), selected.val)))
    |> ignore
    call(invoke(query_node.val, [v("replace-targets")]), "append", [option])
    |> ignore
  }
  let previous_reference : V = prop(
    invoke(query_node.val, [v("align-reference")]),
    "value",
  )
  let references : V = call(prop(layout.val, "instances"), "filter", [
    v(fn(item : V) -> V { return v(!same(prop(item, "id"), selected.val)) }),
  ])
  call(invoke(query_node.val, [v("align-reference")]), "replaceChildren", [])
  |> ignore
  for reference in entries(references) {
    let option : V = call(global_value("document"), "createElement", [
      v("option"),
    ])
    put(option, "value", prop(reference, "id")) |> ignore
    put(option, "textContent", prop(reference, "id")) |> ignore
    call(invoke(query_node.val, [v("align-reference")]), "append", [option])
    |> ignore
  }
  put(
    invoke(query_node.val, [v("align-reference")]),
    "value",
    if truthy(
        call(references, "some", [
          v(fn(item : V) -> V {
            return v(same(prop(item, "id"), previous_reference))
          }),
        ]),
      ) {
      previous_reference
    } else {
      coalesce(opt(lookup(references, v(0)), "id"), () => v(""))
    },
  )
  |> ignore
  let item : V = call(prop(layout.val, "instances"), "find", [
    v(fn(item : V) -> V { return v(same(prop(item, "id"), selected.val)) }),
  ])
  if truthy(v(!truthy(item))) {
    put(invoke(query_node.val, [v("part-status")]), "textContent", v(""))
    |> ignore
    return undef()
  }
  put(invoke(query_node.val, [v("selected")]), "value", selected.val) |> ignore
  put(invoke(query_node.val, [v("instance-id")]), "value", prop(item, "id"))
  |> ignore
  put(
    invoke(query_node.val, [v("layout-name")]),
    "value",
    prop(layout.val, "name"),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("scale")]),
    "value",
    invoke(global_value("String"), [prop(prop(item, "transform"), "scale")]),
  )
  |> ignore
  put(
    invoke(query_node.val, [v("ground")]),
    "checked",
    prop(prop(item, "transform"), "center_and_ground"),
  )
  |> ignore
  call(sequence([v("rx"), v("ry"), v("rz")]), "forEach", [
    v(fn(id : V, i : V) -> V {
      return put(
        invoke(query_node.val, [id]),
        "value",
        invoke(global_value("String"), [
          lookup(prop(prop(item, "transform"), "rotation_deg"), i),
        ]),
      )
    }),
  ])
  |> ignore
  call(sequence([v("tx"), v("ty"), v("tz")]), "forEach", [
    v(fn(id : V, i : V) -> V {
      return put(
        invoke(query_node.val, [id]),
        "value",
        invoke(global_value("String"), [
          lookup(prop(prop(item, "transform"), "translation_mm"), i),
        ]),
      )
    }),
  ])
  |> ignore
  let part : V = call(prop(result_value.val, "parts"), "find", [
    v(fn(part : V) -> V { return v(same(prop(part, "id"), selected.val)) }),
  ])
  put(
    invoke(query_node.val, [v("part-status")]),
    "textContent",
    v(
      string(prop(part, "id")) +
      ": " +
      string(call(prop(part, "source_format"), "toUpperCase", [])) +
      string(
        if truthy(prop(part, "source_encoding")) {
          combine(combine(v(" ("), prop(part, "source_encoding")), v(")"))
        } else {
          v("")
        },
      ) +
      " · original units " +
      string(prop(part, "source_units")) +
      "\nPlaced dimensions (mm): " +
      string(invoke(display.val, [prop(prop(part, "bounds"), "size")])) +
      "\nBounds: " +
      string(call(prop(prop(part, "bounds"), "min"), "join", [v(", ")])) +
      " to " +
      string(call(prop(prop(part, "bounds"), "max"), "join", [v(", ")])) +
      "\nSource SHA-256: " +
      string(prop(part, "source_sha256")) +
      "\nSource fields omitted from geometry: " +
      string(
        fallback(call(prop(part, "losses"), "join", [v(", ")]), () => v("none")),
      ),
    ),
  )
  |> ignore
  render() |> ignore
  undef()
}

///|
fn show(next : V, wanted : V, arg_2 : V) -> V {
  let record : V = default_value(arg_2, () => v(true))
  let before : V = if truthy(record) { snapshot() } else { absent }
  ({
    cut_recipe.val = if truthy(prop(next, "cut")) {
      call(global_value("JSON"), "parse", [
        prop(prop(next, "exports"), "recipe"),
      ])
    } else {
      absent
    }
    cut_recipe.val
  })
  |> ignore
  ({
    island_recipe.val = if truthy(prop(next, "island_split")) {
      call(global_value("JSON"), "parse", [
        prop(prop(next, "exports"), "recipe"),
      ])
    } else {
      absent
    }
    island_recipe.val
  })
  |> ignore
  if truthy(
      then_value(dimension_set.val, () => {
        fallback(
          v(
            !same(
              prop(dimension_set.val, "expected_layout_sha256"),
              prop(next, "layout_sha256"),
            ),
          ),
          () => {
            v(
              !same(
                prop(dimension_set.val, "expected_geometry_sha256"),
                prop(next, "geometry_sha256"),
              ),
            )
          },
        )
      }),
    ) {
    clear_dimensions(
      v(
        "Applied layout changed. Inspect and add named pairs for this revision.",
      ),
    )
    |> ignore
  }
  ({
    result_value.val = next
    result_value.val
  })
  |> ignore
  ({
    layout.val = prop(next, "layout")
    layout.val
  })
  |> ignore
  ({
    selected.val = if truthy(
        call(prop(layout.val, "instances"), "some", [
          v(fn(item : V) -> V { return v(same(prop(item, "id"), wanted)) }),
        ]),
      ) {
      wanted
    } else {
      prop(lookup(prop(layout.val, "instances"), v(0)), "id")
    }
    selected.val
  })
  |> ignore
  clear_path(v("Layout composed. Append vertices for this revision."), v(true))
  |> ignore
  clear_angle(
    v("Layout composed. Select A, B and C for this revision."),
    v(true),
  )
  |> ignore
  clear_measurement(
    v("Layout composed. Choose endpoints and measure this revision."),
  )
  |> ignore
  reset_endpoints() |> ignore
  call(invoke(query_node.val, [v("selected")]), "replaceChildren", []) |> ignore
  for item in entries(prop(layout.val, "instances")) {
    let option : V = call(global_value("document"), "createElement", [
      v("option"),
    ])
    put(option, "value", prop(item, "id")) |> ignore
    put(option, "textContent", prop(item, "id")) |> ignore
    call(invoke(query_node.val, [v("selected")]), "append", [option]) |> ignore
  }
  select_part() |> ignore
  clear_downloads() |> ignore
  call(invoke(query_node.val, [v("surface-area-targets")]), "replaceChildren", [])
  |> ignore
  for instance in entries(prop(layout.val, "instances")) {
    let option : V = call(global_value("document"), "createElement", [
      v("option"),
    ])
    put(option, "value", prop(instance, "id")) |> ignore
    put(option, "textContent", prop(instance, "id")) |> ignore
    put(option, "selected", v(true)) |> ignore
    call(invoke(query_node.val, [v("surface-area-targets")]), "append", [option])
    |> ignore
  }
  put(
    invoke(query_node.val, [v("status")]),
    "textContent",
    v(
      string(prop(next, "instance_count")) +
      " instances · " +
      string(prop(next, "vertex_count")) +
      " vertices · " +
      string(prop(next, "triangle_count")) +
      " triangles\nCombined dimensions (mm): " +
      string(invoke(display.val, [prop(prop(next, "bounds"), "size")])) +
      "\nBounds: " +
      string(call(prop(prop(next, "bounds"), "min"), "join", [v(", ")])) +
      " to " +
      string(call(prop(prop(next, "bounds"), "max"), "join", [v(", ")])) +
      "\n" +
      string(prop(next, "qualification")) +
      "\nLayout SHA-256: " +
      string(prop(next, "layout_sha256")) +
      "\nGeometry SHA-256: " +
      string(prop(next, "geometry_sha256")),
    ),
  )
  |> ignore
  let download_formats : V = sequence([
    sequence([v("layout"), v("Save editable layout"), v("layout.json")]),
    sequence([v("obj"), v("Combined OBJ"), v("obj")]),
    sequence([v("stl"), v("Combined STL"), v("stl")]),
    sequence([v("json"), v("Inspection report"), v("report.json")]),
  ])
  if truthy(cut_recipe.val) {
    call(download_formats, "push", [
      sequence([v("recipe"), v("Save cut recipe with originals"), v("cut.json")]),
    ])
    |> ignore
  }
  if truthy(island_recipe.val) {
    call(download_formats, "push", [
      sequence([
        v("recipe"),
        v("Save island recipe with originals"),
        v("islands.json"),
      ]),
    ])
    |> ignore
  }
  for element_43736 in entries(download_formats) {
    let group_43736 : V = element_43736
    let format : V = opt(group_43736, "0")
    let label : V = opt(group_43736, "1")
    let suffix : V = opt(group_43736, "2")
    let text : V = if truthy(v(same(format, v("json")))) {
      call(global_value("JSON"), "stringify", [next, absent, v(2)])
    } else {
      lookup(prop(next, "exports"), format)
    }
    let url : V = call(global_value("URL"), "createObjectURL", [
      make(global_value("Blob"), [
        sequence([text]),
        obj([
          (
            "type",
            if truthy(
                fallback(v(same(format, v("obj"))), () => {
                  v(same(format, v("stl")))
                }),
              ) {
              v("text/plain")
            } else {
              v("application/json")
            },
          ),
        ]),
      ]),
    ])
    call(urls.val, "push", [url]) |> ignore
    let a : V = call(global_value("document"), "createElement", [v("a")])
    put(a, "href", url) |> ignore
    put(
      a,
      "download",
      v(string(prop(layout.val, "name")) + "." + string(suffix)),
    )
    |> ignore
    put(a, "textContent", label) |> ignore
    call(invoke(query_node.val, [v("downloads")]), "append", [a]) |> ignore
  }
  if truthy(record) {
    remember_change(before) |> ignore
  }
  undef()
}

///|
fn commit(candidate : V, wanted : V, arg_2 : V) -> V {
  promise(() => {
    let record : V = default_value(arg_2, () => v(true))
    let response : V = wait(() => {
      invoke(global_value("fetch"), [
        v("/api/reference-layout/compose"),
        obj([
          ("method", v("POST")),
          ("headers", obj([("Content-Type", v("application/json"))])),
          ("body", call(global_value("JSON"), "stringify", [candidate])),
        ]),
      ])
    })
    let next : V = wait(() => call(response, "json", []))
    if truthy(v(!truthy(prop(response, "ok")))) {
      return @host.reject(
        invoke(global_value("Error"), [prop(next, "message")]),
      )
    }
    @host.checked(() => show(next, wanted, record)) |> ignore
    undef()
  })
}

///|
fn action(operation : V) -> V {
  promise(() => {
    if truthy(busy.val) {
      return undef()
    }
    @host.checked(() => clear_registration_preview()) |> ignore
    @host.checked(() => clear_face_preview()) |> ignore
    @host.checked(() => lock(v(true))) |> ignore
    let attempted = wrap_async(() => {
      @host.checked(() => publish_preview(undef())) |> ignore
      wait(() => invoke(operation, [])) |> ignore
      fallthrough
    })
    let recovered = wrap_async(() => {
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          @host.checked(() => {
            put(
              invoke(query_node.val, [v("status")]),
              "textContent",
              if truthy(
                  optional_method(
                    opt(
                      prop(global_value("globalThis"), "navigator"),
                      "language",
                    ),
                    "startsWith",
                    [v("zh")],
                  ),
                ) {
                combine(
                  prop(error_value, "message"),
                  v(" 上次成功的布局、预览和下载保持不变。"),
                )
              } else {
                combine(
                  call(prop(error_value, "message"), "replace", [
                    make(global_value("RegExp"), [v("[.]?$"), v("")]),
                    v("."),
                  ]),
                  v(
                    " Last successful layout, preview and downloads are unchanged.",
                  ),
                )
              },
            )
          })
          |> ignore
          @host.checked(() => publish_preview(prop(error_value, "message")))
          |> ignore
        }
      }
      @host.fallthrough
    })
    @host.checked(() => lock(v(false))) |> ignore
    @host.checked(() => publish_preview(undef())) |> ignore
    match recovered {
      Ok(value) => if !@host.same(value, @host.fallthrough) { return value }
      Err(reason) => return @host.reject(reason)
    }

    undef()
  })
}

///|
fn source_from_file(file : V) -> V {
  promise(() => {
    if truthy(
        fallback(v(!truthy(file)), () => {
          v(number(prop(file, "size")) > 400000.0)
        }),
      ) {
      return @host.reject(
        invoke(global_value("Error"), [
          v("Choose an OBJ, STL or PLY no larger than 400000 bytes"),
        ]),
      )
    }
    let input_format : V = @host.checked(() => {
      call(
        call(call(prop(file, "name"), "split", [v(".")]), "at", [v(-1.0)]),
        "toLowerCase",
        [],
      )
    })
    let name : V = @host.checked(() => {
      fallback(
        call(
          call(
            call(prop(file, "name"), "replace", [
              make(global_value("RegExp"), [v("[^a-zA-Z0-9._-]"), v("g")]),
              v("_"),
            ]),
            "replace",
            [make(global_value("RegExp"), [v("^[^a-zA-Z0-9]+"), v("")]), v("")],
          ),
          "slice",
          [v(0), v(80)],
        ),
        () => v("reference"),
      )
    })
    let source : V = @host.checked(() => {
      obj([
        ("name", name),
        ("input_format", input_format),
        ("units", prop(invoke(query_node.val, [v("source-units")]), "value")),
      ])
    })
    if truthy(v(same(input_format, v("obj")))) {
      put(source, "text", wait(() => call(file, "text", []))) |> ignore
    } else if truthy(
        @host.checked(() => {
          call(sequence([v("stl"), v("ply")]), "includes", [input_format])
        }),
      ) {
      let mut binary : V = v("")
      for
        byte in entries(
          make(global_value("Uint8Array"), [
            wait(() => call(file, "arrayBuffer", [])),
          ]),
        ) {
        @host.checked(() => {
          binary = combine(
            binary,
            call(global_value("String"), "fromCharCode", [byte]),
          )
          binary
        })
        |> ignore
      }
      @host.checked(() => {
        put(source, "data_base64", invoke(global_value("btoa"), [binary]))
      })
      |> ignore
    } else {
      return @host.reject(
        invoke(global_value("Error"), [v("Choose an .obj, .stl or .ply file")]),
      )
    }
    return source
  })
}

///|
fn update_registration_ranges() -> V {
  for side in entries(sequence([v("moving"), v("fixed")])) {
    let id : V = if truthy(v(same(side, v("moving")))) {
      selected.val
    } else {
      prop(invoke(query_node.val, [v("registration-fixed")]), "value")
    }
    let part : V = optional_method(opt(result_value.val, "parts"), "find", [
      v(fn(part : V) -> V { return v(same(prop(part, "id"), id)) }),
    ])
    for i = v(1); truthy(v(number(i) <= 3.0)); i = v(number(i) + 1.0) {
      let field : V = invoke(query_node.val, [
        combine(combine(combine(v("registration-"), side), v("-")), i),
      ])
      if truthy(part) {
        put(
          field,
          "max",
          invoke(global_value("String"), [
            v(scalar(prop(part, "vertex_range"), "count") - 1.0),
          ]),
        )
        |> ignore
      } else {
        optional_method(field, "removeAttribute", [v("max")]) |> ignore
      }
    }
  }
  undef()
}

///|
fn registration_selection() -> V {
  if truthy(
      fallback(
        fallback(v(!truthy(result_value.val)), () => v(!truthy(selected.val))),
        () => {
          v(
            same(
              selected.val,
              prop(invoke(query_node.val, [v("registration-fixed")]), "value"),
            ),
          )
        },
      ),
    ) {
    return absent
  }
  let choice : V = obj([])
  for side in entries(sequence([v("moving"), v("fixed")])) {
    let instance_id : V = if truthy(v(same(side, v("moving")))) {
      selected.val
    } else {
      prop(invoke(query_node.val, [v("registration-fixed")]), "value")
    }
    let part : V = call(prop(result_value.val, "parts"), "find", [
      v(fn(part : V) -> V { return v(same(prop(part, "id"), instance_id)) }),
    ])
    if truthy(v(!truthy(part))) {
      return absent
    }
    let raw_value : V = call(sequence([v(1), v(2), v(3)]), "map", [
      v(fn(i : V) -> V {
        return prop(
          invoke(query_node.val, [
            combine(combine(combine(v("registration-"), side), v("-")), i),
          ]),
          "value",
        )
      }),
    ])
    if truthy(
        call(raw_value, "some", [
          v(fn(value : V) -> V {
            return v(
              !truthy(
                call(
                  make(global_value("RegExp"), [v("^(0|[1-9][0-9]*)$"), v("")]),
                  "test",
                  [value],
                ),
              ),
            )
          }),
        ]),
      ) {
      return absent
    }
    let vertex_indices : V = call(raw_value, "map", [global_value("Number")])
    if truthy(
        fallback(
          call(vertex_indices, "some", [
            v(fn(index : V) -> V {
              return fallback(
                v(
                  !truthy(
                    call(global_value("Number"), "isSafeInteger", [index]),
                  ),
                ),
                () => {
                  v(
                    number(index) >= scalar(prop(part, "vertex_range"), "count"),
                  )
                },
              )
            }),
          ]),
          () => {
            v(
              !same(
                prop(make(global_value("Set"), [vertex_indices]), "size"),
                v(3),
              ),
            )
          },
        ),
      ) {
      return absent
    }
    put(
      choice,
      string(side),
      obj([
        ("instance_id", instance_id),
        ("vertex_indices", vertex_indices),
        ("part", part),
        (
          "indices",
          call(vertex_indices, "map", [
            v(fn(i : V) -> V {
              return combine(prop(prop(part, "vertex_range"), "start"), i)
            }),
          ]),
        ),
      ]),
    )
    |> ignore
  }
  return choice
}

///|
fn clear_registration_preview() -> V {
  optional_method(registration_abort.val, "abort", []) |> ignore
  ({
    registration_abort.val = absent
    registration_abort.val
  })
  |> ignore
  ({
    registration_preview.val = absent
    registration_preview.val
  })
  |> ignore
  ({
    registration_pending.val = v(false)
    registration_pending.val
  })
  |> ignore
  ({
    let prior = registration_generation.val
    ({
      registration_generation.val = combine(registration_generation.val, v(1))
      registration_generation.val
    })
    |> ignore
    prior
  })
  |> ignore
  put(invoke(query_node.val, [v("registration-apply")]), "disabled", v(true))
  |> ignore
  put(invoke(query_node.val, [v("registration-cancel")]), "disabled", v(true))
  |> ignore
  put(
    invoke(query_node.val, [v("registration-status")]),
    "textContent",
    v(
      "Choose three ordered pairs, then preview. Downloads show the applied layout.",
    ),
  )
  |> ignore
  render() |> ignore
  undef()
}

///|
fn registration_response_matches(applied : V, next : V, choice : V) -> V {
  let r : V = prop(next, "registration")
  let same_value : V = v(fn(a : V, b : V) -> V {
    return v(
      same(
        call(global_value("JSON"), "stringify", [a]),
        call(global_value("JSON"), "stringify", [b]),
      ),
    )
  })
  let finite_vector : V = v(fn(p : V) -> V {
    return then_value(
      then_value(call(global_value("Array"), "isArray", [p]), () => {
        v(same(prop(p, "length"), v(3)))
      }),
      () => call(p, "every", [prop(global_value("Number"), "isFinite")]),
    )
  })
  let selector : V = v(fn(side : V) -> V {
    return obj([
      ("instance_id", prop(lookup(choice, side), "instance_id")),
      ("vertex_indices", prop(lookup(choice, side), "vertex_indices")),
    ])
  })
  let wanted : V = prop(prop(choice, "moving"), "instance_id")
  let old_item : V = call(prop(prop(applied, "layout"), "instances"), "find", [
    v(fn(item : V) -> V { return v(same(prop(item, "id"), wanted)) }),
  ])
  let new_item : V = optional_method(
    opt(prop(next, "layout"), "instances"),
    "find",
    [v(fn(item : V) -> V { return v(same(prop(item, "id"), wanted)) })],
  )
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
                                                  fallback(
                                                    fallback(
                                                      fallback(
                                                        v(
                                                          !same(
                                                            opt(
                                                              r, "contract_id",
                                                            ),
                                                            v(
                                                              "moonmold.reference-registration.v1",
                                                            ),
                                                          ),
                                                        ),
                                                        () => {
                                                          v(
                                                            !same(
                                                              prop(r, "method"),
                                                              v(
                                                                "three-pair-proper-rigid-least-squares",
                                                              ),
                                                            ),
                                                          )
                                                        },
                                                      ),
                                                      () => {
                                                        v(
                                                          !same(
                                                            prop(
                                                              next, "contract_id",
                                                            ),
                                                            prop(
                                                              applied, "contract_id",
                                                            ),
                                                          ),
                                                        )
                                                      },
                                                    ),
                                                    () => {
                                                      v(
                                                        !same(
                                                          prop(
                                                            r, "parent_layout_sha256",
                                                          ),
                                                          prop(
                                                            applied, "layout_sha256",
                                                          ),
                                                        ),
                                                      )
                                                    },
                                                  ),
                                                  () => {
                                                    v(
                                                      !same(
                                                        prop(
                                                          r, "parent_geometry_sha256",
                                                        ),
                                                        prop(
                                                          applied, "geometry_sha256",
                                                        ),
                                                      ),
                                                    )
                                                  },
                                                ),
                                                () => {
                                                  v(
                                                    !same(
                                                      prop(r, "layout_sha256"),
                                                      prop(
                                                        next, "layout_sha256",
                                                      ),
                                                    ),
                                                  )
                                                },
                                              ),
                                              () => {
                                                v(
                                                  !same(
                                                    prop(r, "geometry_sha256"),
                                                    prop(
                                                      next, "geometry_sha256",
                                                    ),
                                                  ),
                                                )
                                              },
                                            ),
                                            () => {
                                              v(
                                                !same(
                                                  prop(r, "frame"),
                                                  v("placed-world-xyz-mm"),
                                                ),
                                              )
                                            },
                                          ),
                                          () => {
                                            v(
                                              !same(
                                                prop(r, "physical_authority"),
                                                v(false),
                                              ),
                                            )
                                          },
                                        ),
                                        () => {
                                          v(
                                            !truthy(
                                              invoke(same_value, [
                                                prop(r, "moving"),
                                                invoke(selector, [v("moving")]),
                                              ]),
                                            ),
                                          )
                                        },
                                      ),
                                      () => {
                                        v(
                                          !truthy(
                                            invoke(same_value, [
                                              prop(r, "fixed"),
                                              invoke(selector, [v("fixed")]),
                                            ]),
                                          ),
                                        )
                                      },
                                    ),
                                    () => {
                                      v(
                                        !truthy(
                                          invoke(same_value, [
                                            prop(r, "before_transform"),
                                            prop(old_item, "transform"),
                                          ]),
                                        ),
                                      )
                                    },
                                  ),
                                  () => {
                                    v(
                                      !truthy(
                                        invoke(same_value, [
                                          prop(r, "after_transform"),
                                          opt(new_item, "transform"),
                                        ]),
                                      ),
                                    )
                                  },
                                ),
                                () => {
                                  v(
                                    !truthy(
                                      invoke(same_value, [
                                        opt(new_item, "source"),
                                        prop(old_item, "source"),
                                      ]),
                                    ),
                                  )
                                },
                              ),
                              () => {
                                v(
                                  !same(
                                    opt(opt(new_item, "transform"), "scale"),
                                    prop(prop(old_item, "transform"), "scale"),
                                  ),
                                )
                              },
                            ),
                            () => {
                              v(
                                !same(
                                  opt(
                                    opt(new_item, "transform"),
                                    "center_and_ground",
                                  ),
                                  prop(
                                    prop(old_item, "transform"),
                                    "center_and_ground",
                                  ),
                                ),
                              )
                            },
                          ),
                          () => {
                            v(
                              !same(
                                prop(prop(next, "layout"), "name"),
                                prop(prop(applied, "layout"), "name"),
                              ),
                            )
                          },
                        ),
                        () => {
                          v(
                            !truthy(
                              invoke(same_value, [
                                call(
                                  prop(prop(next, "layout"), "instances"),
                                  "map",
                                  [
                                    v(fn(item : V) -> V {
                                      return prop(item, "id")
                                    }),
                                  ],
                                ),
                                call(
                                  prop(prop(applied, "layout"), "instances"),
                                  "map",
                                  [
                                    v(fn(item : V) -> V {
                                      return prop(item, "id")
                                    }),
                                  ],
                                ),
                              ]),
                            ),
                          )
                        },
                      ),
                      () => {
                        v(
                          !truthy(
                            invoke(same_value, [
                              call(
                                prop(prop(next, "layout"), "instances"),
                                "filter",
                                [
                                  v(fn(item : V) -> V {
                                    return v(!same(prop(item, "id"), wanted))
                                  }),
                                ],
                              ),
                              call(
                                prop(prop(applied, "layout"), "instances"),
                                "filter",
                                [
                                  v(fn(item : V) -> V {
                                    return v(!same(prop(item, "id"), wanted))
                                  }),
                                ],
                              ),
                            ]),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !truthy(
                          invoke(same_value, [
                            prop(next, "triangles"),
                            prop(applied, "triangles"),
                          ]),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      !truthy(
                        invoke(same_value, [
                          call(global_value("JSON"), "parse", [
                            prop(prop(next, "exports"), "layout"),
                          ]),
                          prop(next, "layout"),
                        ]),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !truthy(
                      call(global_value("Array"), "isArray", [
                        prop(next, "vertices"),
                      ]),
                    ),
                  )
                },
              ),
              () => {
                v(
                  !same(
                    prop(prop(next, "vertices"), "length"),
                    prop(prop(applied, "vertices"), "length"),
                  ),
                )
              },
            ),
            () => {
              v(!truthy(call(prop(next, "vertices"), "every", [finite_vector])))
            },
          ),
          () => {
            v(
              !truthy(
                call(global_value("Array"), "isArray", [prop(r, "residuals")]),
              ),
            )
          },
        ),
        () => v(!same(prop(prop(r, "residuals"), "length"), v(3))),
      ),
    ) {
    return v(false)
  }
  let matrix : V = prop(r, "world_rotation")
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              v(!truthy(call(global_value("Array"), "isArray", [matrix]))),
              () => v(!same(prop(matrix, "length"), v(3))),
            ),
            () => v(!truthy(call(matrix, "every", [finite_vector]))),
          ),
          () => {
            v(!truthy(invoke(finite_vector, [prop(r, "source_centroid_mm")])))
          },
        ),
        () => v(!truthy(invoke(finite_vector, [prop(r, "target_centroid_mm")]))),
      ),
    ) {
    return v(false)
  }
  let dot : V = v(fn(a : V, b : V) -> V {
    return call(a, "reduce", [
      v(fn(sum : V, n : V, i : V) -> V {
        return combine(sum, v(number(n) * number(lookup(b, i))))
      }),
      v(0),
    ])
  })
  let cross : V = v(fn(a : V, b : V) -> V {
    return sequence([
      v(
        number(lookup(a, v(1))) * number(lookup(b, v(2))) -
        number(lookup(a, v(2))) * number(lookup(b, v(1))),
      ),
      v(
        number(lookup(a, v(2))) * number(lookup(b, v(0))) -
        number(lookup(a, v(0))) * number(lookup(b, v(2))),
      ),
      v(
        number(lookup(a, v(0))) * number(lookup(b, v(1))) -
        number(lookup(a, v(1))) * number(lookup(b, v(0))),
      ),
    ])
  })
  for i = v(0); truthy(v(number(i) < 3.0)); i = v(number(i) + 1.0) {
    for j = v(0); truthy(v(number(j) < 3.0)); j = v(number(j) + 1.0) {
      if truthy(
          v(
            number(
              call(global_value("Math"), "abs", [
                v(
                  number(invoke(dot, [lookup(matrix, i), lookup(matrix, j)])) -
                  number(if truthy(v(same(i, j))) { v(1) } else { v(0) }),
                ),
              ]),
            ) >
            1.0e-10,
          ),
        ) {
        return v(false)
      }
    }
  }
  if truthy(
      v(
        number(
          call(global_value("Math"), "abs", [
            v(
              number(
                invoke(dot, [
                  lookup(matrix, v(0)),
                  invoke(cross, [lookup(matrix, v(1)), lookup(matrix, v(2))]),
                ]),
              ) -
              1.0,
            ),
          ]),
        ) >
        1.0e-10,
      ),
    ) {
    return v(false)
  }
  let points : V = v(fn(side : V) -> V {
    return call(prop(lookup(choice, side), "indices"), "map", [
      v(fn(i : V) -> V { return lookup(prop(applied, "vertices"), i) }),
    ])
  })
  let center : V = v(fn(points : V) -> V {
    return call(lookup(points, v(0)), "map", [
      v(fn(n : V, i : V) -> V {
        return combine(
          combine(
            n,
            v((number(lookup(lookup(points, v(1)), i)) - number(n)) / 3.0),
          ),
          v((number(lookup(lookup(points, v(2)), i)) - number(n)) / 3.0),
        )
      }),
    ])
  })
  if truthy(
      fallback(
        v(
          !truthy(
            invoke(same_value, [
              prop(r, "source_centroid_mm"),
              invoke(center, [invoke(points, [v("moving")])]),
            ]),
          ),
        ),
        () => {
          v(
            !truthy(
              invoke(same_value, [
                prop(r, "target_centroid_mm"),
                invoke(center, [invoke(points, [v("fixed")])]),
              ]),
            ),
          )
        },
      ),
    ) {
    return v(false)
  }
  let magnitude : V = call(
    global_value("Math"),
    "max",
    spread([
      sequence([v(1)]),
      v(
        call(global_value("Array"), "from", [
          call(prop(prop(applied, "bounds"), "min"), "map", [
            prop(global_value("Math"), "abs"),
          ]),
        ]),
      ),
      v(
        call(global_value("Array"), "from", [
          call(prop(prop(applied, "bounds"), "max"), "map", [
            prop(global_value("Math"), "abs"),
          ]),
        ]),
      ),
      v(
        call(global_value("Array"), "from", [
          call(prop(next, "vertices"), "reduce", [
            v(fn(a : V, p : V) -> V {
              return call(a, "map", [
                v(fn(n : V, i : V) -> V {
                  return call(global_value("Math"), "max", [
                    n,
                    call(global_value("Math"), "abs", [lookup(p, i)]),
                  ])
                }),
              ])
            }),
            sequence([v(0), v(0), v(0)]),
          ]),
        ]),
      ),
    ]).cast(),
  )
  let tolerance : V = v(
    number(magnitude) * number(prop(global_value("Number"), "EPSILON")) * 512.0,
  )
  let range : V = prop(prop(prop(choice, "moving"), "part"), "vertex_range")
  for i = v(0)
      truthy(v(number(i) < scalar(prop(next, "vertices"), "length")))
      i = v(number(i) + 1.0) {
    if truthy(
        fallback(v(number(i) < number(prop(range, "start"))), () => {
          v(
            number(i) >=
            number(combine(prop(range, "start"), prop(range, "count"))),
          )
        }),
      ) {
      if truthy(
          v(
            !truthy(
              invoke(same_value, [
                lookup(prop(next, "vertices"), i),
                lookup(prop(applied, "vertices"), i),
              ]),
            ),
          ),
        ) {
        return v(false)
      }
    } else {
      let local_value : V = call(lookup(prop(applied, "vertices"), i), "map", [
        v(fn(n : V, k : V) -> V {
          return v(number(n) - number(lookup(prop(r, "source_centroid_mm"), k)))
        }),
      ])
      if truthy(
          call(lookup(prop(next, "vertices"), i), "some", [
            v(fn(n : V, k : V) -> V {
              return v(
                number(
                  call(global_value("Math"), "abs", [
                    v(
                      number(n) -
                      number(lookup(prop(r, "target_centroid_mm"), k)) -
                      number(invoke(dot, [lookup(matrix, k), local_value])),
                    ),
                  ]),
                ) >
                number(tolerance),
              )
            }),
          ]),
        ) {
        return v(false)
      }
    }
  }
  for i = v(0); truthy(v(number(i) < 3.0)); i = v(number(i) + 1.0) {
    let residual : V = lookup(prop(r, "residuals"), i)
    let after : V = lookup(
      prop(next, "vertices"),
      lookup(prop(prop(choice, "moving"), "indices"), i),
    )
    let target : V = lookup(
      prop(applied, "vertices"),
      lookup(prop(prop(choice, "fixed"), "indices"), i),
    )
    let delta : V = call(after, "map", [
      v(fn(n : V, k : V) -> V {
        return v(number(n) - number(lookup(target, k)))
      }),
    ])
    if truthy(
        fallback(
          fallback(
            fallback(
              fallback(
                fallback(
                  fallback(
                    fallback(
                      v(!same(prop(residual, "pair"), combine(i, v(1)))),
                      () => {
                        v(
                          !same(
                            prop(residual, "moving_vertex_index"),
                            lookup(
                              prop(prop(choice, "moving"), "vertex_indices"),
                              i,
                            ),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !same(
                          prop(residual, "fixed_vertex_index"),
                          lookup(
                            prop(prop(choice, "fixed"), "vertex_indices"),
                            i,
                          ),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      !truthy(
                        invoke(same_value, [
                          prop(residual, "before_mm"),
                          lookup(
                            prop(applied, "vertices"),
                            lookup(prop(prop(choice, "moving"), "indices"), i),
                          ),
                        ]),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !truthy(
                      invoke(same_value, [prop(residual, "target_mm"), target]),
                    ),
                  )
                },
              ),
              () => {
                v(
                  !truthy(
                    invoke(same_value, [prop(residual, "after_mm"), after]),
                  ),
                )
              },
            ),
            () => {
              v(
                !truthy(invoke(same_value, [prop(residual, "delta_mm"), delta])),
              )
            },
          ),
          () => {
            v(
              !same(
                prop(residual, "distance_mm"),
                call(
                  global_value("Math"),
                  "hypot",
                  spread([v(call(global_value("Array"), "from", [delta]))]).cast(),
                ),
              ),
            )
          },
        ),
      ) {
      return v(false)
    }
  }
  return then_value(
    v(
      same(
        prop(r, "rms_residual_mm"),
        v(
          number(
            call(
              global_value("Math"),
              "hypot",
              spread([
                v(
                  call(global_value("Array"), "from", [
                    call(prop(r, "residuals"), "map", [
                      v(fn(r : V) -> V { return prop(r, "distance_mm") }),
                    ]),
                  ]),
                ),
              ]).cast(),
            ),
          ) /
          number(call(global_value("Math"), "sqrt", [v(3)])),
        ),
      ),
    ),
    () => {
      v(
        same(
          prop(r, "max_residual_mm"),
          call(
            global_value("Math"),
            "max",
            spread([
              v(
                call(global_value("Array"), "from", [
                  call(prop(r, "residuals"), "map", [
                    v(fn(r : V) -> V { return prop(r, "distance_mm") }),
                  ]),
                ]),
              ),
            ]).cast(),
          ),
        ),
      )
    },
  )
}

///|
fn face_selection() -> V {
  let part : V = optional_method(opt(result_value.val, "parts"), "find", [
    v(fn(part : V) -> V { return v(same(prop(part, "id"), selected.val)) }),
  ])
  let value : V = prop(
    invoke(query_node.val, [v("face-placement-triangle")]),
    "value",
  )
  if truthy(
      fallback(v(!truthy(part)), () => {
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [v("^(0|[1-9][0-9]*)$"), v("")]),
              "test",
              [value],
            ),
          ),
        )
      }),
    ) {
    return absent
  }
  let index : V = invoke(global_value("Number"), [value])
  if truthy(
      fallback(
        v(!truthy(call(global_value("Number"), "isSafeInteger", [index]))),
        () => v(number(index) >= scalar(prop(part, "triangle_range"), "count")),
      ),
    ) {
    return absent
  }
  let indices : V = lookup(
    prop(result_value.val, "triangles"),
    combine(prop(prop(part, "triangle_range"), "start"), index),
  )
  return obj([
    ("part", part),
    ("index", index),
    ("indices", indices),
    (
      "local",
      call(indices, "map", [
        v(fn(i : V) -> V {
          return v(
            number(i) - number(prop(prop(part, "vertex_range"), "start")),
          )
        }),
      ]),
    ),
  ])
}

///|
fn clear_face_preview() -> V {
  optional_method(face_abort.val, "abort", []) |> ignore
  ({
    face_abort.val = absent
    face_abort.val
  })
  |> ignore
  ({
    face_preview.val = absent
    face_preview.val
  })
  |> ignore
  ({
    face_pending.val = v(false)
    face_pending.val
  })
  |> ignore
  ({
    let prior = face_generation.val
    ({
      face_generation.val = combine(face_generation.val, v(1))
      face_generation.val
    })
    |> ignore
    prior
  })
  |> ignore
  put(invoke(query_node.val, [v("face-placement-apply")]), "disabled", v(true))
  |> ignore
  put(invoke(query_node.val, [v("face-placement-cancel")]), "disabled", v(true))
  |> ignore
  put(
    invoke(query_node.val, [v("face-placement-status")]),
    "textContent",
    v(
      "Choose a triangle and height, then preview. Downloads show the applied layout.",
    ),
  )
  |> ignore
  render() |> ignore
  undef()
}

///|
fn clear_envelope_preview() -> V {
  ({
    envelope_preview.val = absent
    envelope_preview.val
  })
  |> ignore
  ({
    let prior = envelope_generation.val
    ({
      envelope_generation.val = combine(envelope_generation.val, v(1))
      envelope_generation.val
    })
    |> ignore
    prior
  })
  |> ignore
  put(invoke(query_node.val, [v("fit-envelope-apply")]), "disabled", v(true))
  |> ignore
  put(invoke(query_node.val, [v("fit-envelope-cancel")]), "disabled", v(true))
  |> ignore
  put(
    invoke(query_node.val, [v("fit-envelope-status")]),
    "textContent",
    v(
      "Enter three positive dimensions, then preview. Downloads show the applied layout.",
    ),
  )
  |> ignore
  render() |> ignore
  undef()
}

///|
fn clear_islands() -> V {
  ({
    let prior = islands_generation.val
    ({
      islands_generation.val = combine(islands_generation.val, v(1))
      islands_generation.val
    })
    |> ignore
    prior
  })
  |> ignore
  ({
    islands_catalog.val = absent
    islands_catalog.val
  })
  |> ignore
  if truthy(islands_url.val) {
    call(global_value("URL"), "revokeObjectURL", [islands_url.val]) |> ignore
  }
  ({
    islands_url.val = absent
    islands_url.val
  })
  |> ignore
  call(invoke(query_node.val, [v("islands-download")]), "replaceChildren", [])
  |> ignore
  put(invoke(query_node.val, [v("islands-split")]), "disabled", v(true))
  |> ignore
  put(
    invoke(query_node.val, [v("islands-status")]),
    "textContent",
    v("Select a placement and inspect its islands."),
  )
  |> ignore
  undef()
}

///|
fn clear_surface_area() -> V {
  ({
    let prior = surface_area_generation.val
    ({
      surface_area_generation.val = combine(surface_area_generation.val, v(1))
      surface_area_generation.val
    })
    |> ignore
    prior
  })
  |> ignore
  call(surface_area_urls.val, "forEach", [
    prop(global_value("URL"), "revokeObjectURL"),
  ])
  |> ignore
  ({
    surface_area_urls.val = sequence([])
    surface_area_urls.val
  })
  |> ignore
  call(
    invoke(query_node.val, [v("surface-area-downloads")]),
    "replaceChildren",
    [],
  )
  |> ignore
  put(
    invoke(query_node.val, [v("surface-area-status")]),
    "textContent",
    v("Choose references and calculate area for the current applied layout."),
  )
  |> ignore
  undef()
}

///|
fn clear_placements_preview() -> V {
  ({
    placements_preview.val = absent
    placements_preview.val
  })
  |> ignore
  ({
    let prior = placements_revision.val
    ({
      placements_revision.val = combine(placements_revision.val, v(1))
      placements_revision.val
    })
    |> ignore
    prior
  })
  |> ignore
  put(invoke(query_node.val, [v("placements-apply")]), "disabled", v(true))
  |> ignore
  put(invoke(query_node.val, [v("placements-cancel")]), "disabled", v(true))
  |> ignore
  put(
    invoke(query_node.val, [v("placements-status")]),
    "textContent",
    v(
      "No CSV changes are applied. Export from the current layout, or preview an edited table for this exact revision.",
    ),
  )
  |> ignore
  undef()
}

///|
fn clear_placements() -> V {
  clear_placements_preview() |> ignore
  if truthy(placements_url.val) {
    call(global_value("URL"), "revokeObjectURL", [placements_url.val]) |> ignore
  }
  ({
    placements_url.val = absent
    placements_url.val
  })
  |> ignore
  call(invoke(query_node.val, [v("placements-download")]), "replaceChildren", [])
  |> ignore
  undef()
}

///|
fn show_empty(candidate : V, arg_1 : V) -> V {
  let record : V = default_value(arg_1, () => v(true))
  let before : V = if truthy(record) { snapshot() } else { absent }
  clear_dimensions(v("Layout is empty.")) |> ignore
  ({
    layout.val = candidate
    layout.val
  })
  |> ignore
  ({
    result_value.val = absent
    result_value.val
  })
  |> ignore
  ({
    selected.val = v("")
    selected.val
  })
  |> ignore
  ({
    cut_recipe.val = absent
    cut_recipe.val
  })
  |> ignore
  ({
    island_recipe.val = absent
    island_recipe.val
  })
  |> ignore
  ({
    placement_dirty.val = v(false)
    placement_dirty.val
  })
  |> ignore
  for
    id in entries(
      sequence([
        v("surface-area-targets"),
        v("cut-targets"),
        v("arrange-targets"),
        v("replace-targets"),
        v("selected"),
        v("align-reference"),
      ]),
    ) {
    call(invoke(query_node.val, [id]), "replaceChildren", []) |> ignore
  }
  clear_downloads() |> ignore
  clear_path(v("Layout is empty."), v(true)) |> ignore
  clear_angle(v("Layout is empty."), v(true)) |> ignore
  clear_measurement(v("Layout is empty.")) |> ignore
  reset_endpoints() |> ignore
  put(invoke(query_node.val, [v("part-status")]), "textContent", v(""))
  |> ignore
  put(
    invoke(query_node.val, [v("status")]),
    "textContent",
    v(
      "Layout is empty. Add a reference, undo removal, or reopen a saved layout.",
    ),
  )
  |> ignore
  render() |> ignore
  if truthy(record) {
    remember_change(before) |> ignore
  }
  undef()
}

///|
fn restore_history(direction : V) -> V {
  if truthy(fallback(busy.val, () => placement_dirty.val)) {
    return undef()
  }
  let from_value : V = if truthy(v(same(direction, v("undo")))) {
    undo_states.val
  } else {
    redo_states.val
  }
  let to : V = if truthy(v(same(direction, v("undo")))) {
    redo_states.val
  } else {
    undo_states.val
  }
  if truthy(v(!truthy(prop(from_value, "length")))) {
    return undef()
  }
  return action(
    v(fn() -> V {
      promise(() => {
        let target : V = @host.checked(() => call(from_value, "at", [v(-1.0)]))
        let current_value : V = @host.checked(() => snapshot())
        let restored_layout : V = @host.checked(() => {
          call(global_value("JSON"), "parse", [prop(target, "layout")])
        })
        if truthy(prop(prop(restored_layout, "instances"), "length")) {
          let response : V = wait(() => {
            invoke(global_value("fetch"), [
              if truthy(prop(target, "island_recipe")) {
                v("/api/reference-layout/split-islands")
              } else if truthy(prop(target, "recipe")) {
                v("/api/reference-layout/cut")
              } else {
                v("/api/reference-layout/compose")
              },
              obj([
                ("method", v("POST")),
                ("headers", obj([("Content-Type", v("application/json"))])),
                (
                  "body",
                  fallback(
                    fallback(prop(target, "island_recipe"), () => {
                      prop(target, "recipe")
                    }),
                    () => prop(target, "layout"),
                  ),
                ),
              ]),
            ])
          })
          let next : V = wait(() => call(response, "json", []))
          if truthy(v(!truthy(prop(response, "ok")))) {
            return @host.reject(
              invoke(global_value("Error"), [prop(next, "message")]),
            )
          }
          if truthy(
              @host.checked(() => {
                fallback(
                  fallback(
                    fallback(
                      fallback(
                        v(
                          !same(
                            prop(next, "layout_sha256"),
                            prop(target, "layout_sha256"),
                          ),
                        ),
                        () => {
                          v(
                            !same(
                              prop(next, "geometry_sha256"),
                              prop(target, "geometry_sha256"),
                            ),
                          )
                        },
                      ),
                      () => {
                        v(
                          !same(
                            call(global_value("JSON"), "stringify", [
                              prop(next, "layout"),
                            ]),
                            prop(target, "layout"),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !same(
                          call(global_value("JSON"), "stringify", [
                            if truthy(prop(next, "cut")) {
                              call(global_value("JSON"), "parse", [
                                prop(prop(next, "exports"), "recipe"),
                              ])
                            } else {
                              absent
                            },
                          ]),
                          coalesce(prop(target, "recipe"), () => v("null")),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      !same(
                        call(global_value("JSON"), "stringify", [
                          if truthy(prop(next, "island_split")) {
                            call(global_value("JSON"), "parse", [
                              prop(prop(next, "exports"), "recipe"),
                            ])
                          } else {
                            absent
                          },
                        ]),
                        coalesce(prop(target, "island_recipe"), () => v("null")),
                      ),
                    )
                  },
                )
              }),
            ) {
            return @host.reject(
              invoke(global_value("Error"), [
                v("Restored result does not match the saved history state"),
              ]),
            )
          }
          @host.checked(() => {
            clear_dimensions(
              v(
                "Layout history restored. Reopen a matching companion or prepare named dimensions again.",
              ),
            )
          })
          |> ignore
          @host.checked(() => show(next, prop(target, "selected"), v(false)))
          |> ignore
        } else {
          @host.checked(() => show_empty(restored_layout, v(false))) |> ignore
        }
        @host.checked(() => call(from_value, "pop", [])) |> ignore
        @host.checked(() => call(to, "push", [current_value])) |> ignore
        @host.checked(() => trim_history()) |> ignore
        @host.checked(() => {
          put(
            invoke(query_node.val, [v("status")]),
            "textContent",
            combine(
              prop(invoke(query_node.val, [v("status")]), "textContent"),
              v(
                "\n" +
                string(
                  if truthy(v(same(direction, v("undo")))) {
                    v("Undo")
                  } else {
                    v("Redo")
                  },
                ) +
                " restored the applied layout. Derived observations were cleared; save editable layout to retain this state.",
              ),
            ),
          )
        })
        |> ignore
        undef()
      })
    }),
  )
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  @host.set_thrower(prop(bindings, "throwValue"))
  query_node.val = v(fn(id : V) -> V {
    return call(global_value("document"), "getElementById", [id])
  })
  canvas.val = invoke(query_node.val, [v("preview")])
  ctx.val = call(canvas.val, "getContext", [v("2d")])
  layout.val = obj([
    ("contract_id", v("moonmold.reference-layout.v1")),
    ("name", v("reference-layout")),
    ("instances", sequence([])),
  ])
  result_value.val = absent
  selected.val = v("")
  busy.val = v(false)
  urls.val = sequence([])
  cut_recipe.val = absent
  section_urls.val = sequence([])
  island_recipe.val = absent
  islands_catalog.val = absent
  islands_url.val = absent
  islands_generation.val = v(0)
  revision_urls.val = sequence([])
  revision_generation.val = v(0)
  surface_area_urls.val = sequence([])
  surface_area_generation.val = v(0)
  separation_report.val = absent
  separation_url.val = absent
  separation_generation.val = v(0)
  separation_pending.val = v(false)
  envelope_preview.val = absent
  envelope_generation.val = v(0)
  registration_preview.val = absent
  registration_generation.val = v(0)
  registration_pending.val = v(false)
  registration_abort.val = absent
  face_preview.val = absent
  face_generation.val = v(0)
  face_pending.val = v(false)
  face_abort.val = absent
  placements_preview.val = absent
  placements_url.val = absent
  placements_revision.val = v(0)
  dimension_set.val = absent
  dimension_revision.val = v(0)
  dimension_urls.val = sequence([])
  dimension_set_url.val = absent
  k_path_max_observation_bytes.val = v(1000000)
  path_choices.val = sequence([])
  path_report.val = absent
  path_url.val = absent
  path_revision.val = v(0)
  path_pending.val = v(false)
  angle_report.val = absent
  angle_url.val = absent
  angle_revision.val = v(0)
  measurement.val = absent
  measurement_url.val = absent
  measurement_revision.val = v(0)
  placement_dirty.val = v(false)
  glb_url.val = absent
  drawing_urls.val = sequence([])
  copy.val = v(fn(value : V) -> V {
    return call(global_value("JSON"), "parse", [
      call(global_value("JSON"), "stringify", [value]),
    ])
  })
  k_history_states.val = v(20)
  k_history_text_bytes.val = v(16.0 * 1024.0 * 1024.0)
  undo_states.val = sequence([])
  redo_states.val = sequence([])
  history_trimmed.val = v(false)
  defect_report.val = absent
  defect_urls.val = sequence([])
  defect_generation.val = v(0)
  defect_pending.val = v(false)
  call(invoke(query_node.val, [v("defect-edge")]), "addEventListener", [
    v("change"),
    v(show_defect_detail),
  ])
  |> ignore
  call(invoke(query_node.val, [v("defect-inspect")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      ({
        defect_pending.val = v(true)
        defect_pending.val
      })
      |> ignore
      return call(
        action(
          v(fn() -> V {
            promise(() => {
              let applied : V = result_value.val
              let wanted : V = selected.val
              let generation : V = defect_generation.val
              let response : V = wait(() => {
                invoke(global_value("fetch"), [
                  v("/api/reference-layout/defects"),
                  obj([
                    ("method", v("POST")),
                    ("headers", obj([("Content-Type", v("application/json"))])),
                    (
                      "body",
                      call(global_value("JSON"), "stringify", [
                        obj([
                          ("layout", invoke(copy.val, [layout.val])),
                          ("instance_id", wanted),
                        ]),
                      ]),
                    ),
                  ]),
                ])
              })
              let next : V = wait(() => call(response, "json", []))
              if truthy(v(!truthy(prop(response, "ok")))) {
                return @host.reject(
                  invoke(global_value("Error"), [prop(next, "message")]),
                )
              }
              if truthy(
                  fallback(
                    fallback(
                      fallback(v(!same(result_value.val, applied)), () => {
                        v(!same(selected.val, wanted))
                      }),
                      () => placement_dirty.val,
                    ),
                    () => v(!same(generation, defect_generation.val)),
                  ),
                ) {
                return undef()
              }
              let part : V = @host.checked(() => {
                call(prop(applied, "parts"), "find", [
                  v(fn(p : V) -> V { return v(same(prop(p, "id"), wanted)) }),
                ])
              })
              if truthy(
                  fallback(
                    fallback(
                      fallback(
                        fallback(
                          fallback(
                            v(
                              !same(
                                prop(next, "contract_id"),
                                v("moonmold.reference-defect-navigation.v1"),
                              ),
                            ),
                            () => {
                              v(
                                !same(
                                  prop(next, "layout_sha256"),
                                  prop(applied, "layout_sha256"),
                                ),
                              )
                            },
                          ),
                          () => {
                            v(
                              !same(
                                prop(next, "geometry_sha256"),
                                prop(applied, "geometry_sha256"),
                              ),
                            )
                          },
                        ),
                        () => v(!same(prop(next, "instance_id"), wanted)),
                      ),
                      () => {
                        v(
                          !same(
                            prop(next, "source_sha256"),
                            prop(part, "source_sha256"),
                          ),
                        )
                      },
                    ),
                    () => v(!same(prop(next, "physical_authority"), v(false))),
                  ),
                ) {
                return @host.reject(
                  invoke(global_value("Error"), [
                    v(
                      "Defect response does not match current source and selection",
                    ),
                  ]),
                )
              }
              @host.checked(() => clear_defects()) |> ignore
              @host.checked(() => {
                defect_report.val = next
                defect_report.val
              })
              |> ignore
              for edge in entries(prop(next, "defects")) {
                let option : V = @host.checked(() => {
                  call(global_value("document"), "createElement", [v("option")])
                })
                @host.checked(() => put(option, "value", prop(edge, "id")))
                |> ignore
                @host.checked(() => {
                  put(
                    option,
                    "textContent",
                    v(
                      string(prop(edge, "id")) +
                      ": " +
                      string(prop(edge, "kind")) +
                      " (" +
                      string(prop(prop(edge, "uses"), "length")) +
                      " triangle uses)",
                    ),
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(invoke(query_node.val, [v("defect-edge")]), "append", [
                    option,
                  ])
                })
                |> ignore
              }
              @host.checked(() => {
                put(
                  invoke(query_node.val, [v("defect-edge")]),
                  "value",
                  coalesce(opt(lookup(prop(next, "defects"), v(0)), "id"), () => {
                    v("")
                  }),
                )
              })
              |> ignore
              @host.checked(() => {
                put(
                  invoke(query_node.val, [v("defect-status")]),
                  "textContent",
                  v(
                    string(prop(next, "defect_count")) +
                    " defect edges in " +
                    string(wanted) +
                    ". " +
                    string(prop(next, "qualification")) +
                    " " +
                    string(prop(next, "locator_policy")),
                  ),
                )
              })
              |> ignore
              for
                element_3994 in entries(
                  sequence([
                    sequence([v("svg"), v("image/svg+xml")]),
                    sequence([v("json"), v("application/json")]),
                  ]),
                ) {
                let group_3994 : V = element_3994
                let format : V = opt(group_3994, "0")
                let type_value : V = opt(group_3994, "1")
                let url : V = @host.checked(() => {
                  call(global_value("URL"), "createObjectURL", [
                    make(global_value("Blob"), [
                      sequence([lookup(prop(next, "exports"), format)]),
                      obj([("type", type_value)]),
                    ]),
                  ])
                })
                @host.checked(() => call(defect_urls.val, "push", [url]))
                |> ignore
                let a : V = @host.checked(() => {
                  call(global_value("document"), "createElement", [v("a")])
                })
                @host.checked(() => put(a, "href", url)) |> ignore
                @host.checked(() => {
                  put(
                    a,
                    "download",
                    v(
                      string(prop(layout.val, "name")) +
                      "." +
                      string(wanted) +
                      ".defects." +
                      string(format),
                    ),
                  )
                })
                |> ignore
                @host.checked(() => {
                  put(
                    a,
                    "textContent",
                    v(
                      "Download annotated " +
                      string(call(format, "toUpperCase", [])),
                    ),
                  )
                })
                |> ignore
                @host.checked(() => {
                  call(
                    invoke(query_node.val, [v("defect-download")]),
                    "append",
                    [a],
                  )
                })
                |> ignore
              }
              @host.checked(() => show_defect_detail()) |> ignore
              undef()
            })
          }),
        ),
        "finally",
        [
          v(fn() -> V {
            ({
              defect_pending.val = v(false)
              defect_pending.val
            })
            |> ignore
            undef()
          }),
        ],
      )
    }),
  ])
  |> ignore
  number_value.val = v(fn(id : V) -> V {
    if truthy(
        v(
          same(
            call(prop(invoke(query_node.val, [id]), "value"), "trim", []),
            v(""),
          ),
        ),
      ) {
      return throw_value(
        invoke(global_value("Error"), [v("Enter all placement numbers")]),
      )
    }
    return invoke(global_value("Number"), [
      prop(invoke(query_node.val, [id]), "value"),
    ])
  })
  display.val = v(fn(values : V) -> V {
    return call(
      call(values, "map", [
        v(fn(n : V) -> V {
          return invoke(global_value("Number"), [call(n, "toPrecision", [v(8)])])
        }),
      ]),
      "join",
      [v(" × ")],
    )
  })
  for side in entries(sequence([v("a"), v("b")])) {
    call(
      invoke(query_node.val, [combine(v("separation-"), side)]),
      "addEventListener",
      [v("change"), v(clear_separation)],
    )
    |> ignore
  }
  call(invoke(query_node.val, [v("separation-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            let applied : V = result_value.val
            let generation : V = separation_generation.val
            let request : V = @host.checked(() => {
              obj([
                ("layout", invoke(copy.val, [layout.val])),
                (
                  "instance_a",
                  prop(invoke(query_node.val, [v("separation-a")]), "value"),
                ),
                (
                  "instance_b",
                  prop(invoke(query_node.val, [v("separation-b")]), "value"),
                ),
                ("expected_layout_sha256", prop(applied, "layout_sha256")),
                ("expected_geometry_sha256", prop(applied, "geometry_sha256")),
              ])
            })
            if truthy(
                fallback(
                  fallback(v(!truthy(prop(request, "instance_a"))), () => {
                    v(!truthy(prop(request, "instance_b")))
                  }),
                  () => {
                    v(
                      same(
                        prop(request, "instance_a"),
                        prop(request, "instance_b"),
                      ),
                    )
                  },
                ),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Choose two different surfaces"),
                ]),
              )
            }
            @host.checked(() => {
              separation_pending.val = v(true)
              separation_pending.val
            })
            |> ignore
            let attempted = wrap_async(() => {
              let response : V = wait(() => {
                invoke(global_value("fetch"), [
                  v("/api/reference-layout/separation"),
                  obj([
                    ("method", v("POST")),
                    ("headers", obj([("Content-Type", v("application/json"))])),
                    ("body", call(global_value("JSON"), "stringify", [request])),
                  ]),
                ])
              })
              let report : V = wait(() => call(response, "json", []))
              if truthy(
                  fallback(
                    fallback(v(!same(generation, separation_generation.val)), () => {
                      v(!same(result_value.val, applied))
                    }),
                    () => placement_dirty.val,
                  ),
                ) {
                return undef()
              }
              if truthy(v(!truthy(prop(response, "ok")))) {
                return @host.reject(
                  invoke(global_value("Error"), [prop(report, "message")]),
                )
              }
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
                                      v(
                                        !same(
                                          prop(report, "contract_id"),
                                          v(
                                            "moonmold.reference-surface-separation.v1",
                                          ),
                                        ),
                                      ),
                                      () => {
                                        v(
                                          !same(
                                            prop(report, "layout_sha256"),
                                            prop(applied, "layout_sha256"),
                                          ),
                                        )
                                      },
                                    ),
                                    () => {
                                      v(
                                        !same(
                                          prop(report, "geometry_sha256"),
                                          prop(applied, "geometry_sha256"),
                                        ),
                                      )
                                    },
                                  ),
                                  () => {
                                    v(
                                      !same(
                                        prop(report, "instance_a"),
                                        prop(request, "instance_a"),
                                      ),
                                    )
                                  },
                                ),
                                () => {
                                  v(
                                    !same(
                                      prop(report, "instance_b"),
                                      prop(request, "instance_b"),
                                    ),
                                  )
                                },
                              ),
                              () => {
                                v(
                                  !same(
                                    opt(
                                      prop(report, "witness_a"),
                                      "instance_id",
                                    ),
                                    prop(request, "instance_a"),
                                  ),
                                )
                              },
                            ),
                            () => {
                              v(
                                !same(
                                  opt(prop(report, "witness_b"), "instance_id"),
                                  prop(request, "instance_b"),
                                ),
                              )
                            },
                          ),
                          () => {
                            v(
                              !truthy(
                                call(global_value("Number"), "isFinite", [
                                  prop(report, "distance_mm"),
                                ]),
                              ),
                            )
                          },
                        ),
                        () => v(number(prop(report, "distance_mm")) < 0.0),
                      ),
                      () => {
                        v(
                          !truthy(
                            call(
                              sequence([
                                prop(report, "witness_a"),
                                prop(report, "witness_b"),
                              ]),
                              "every",
                              [
                                v(fn(w : V) -> V {
                                  return then_value(
                                    then_value(
                                      then_value(
                                        then_value(
                                          then_value(
                                            call(
                                              global_value("Array"),
                                              "isArray",
                                              [prop(w, "coordinates_mm")],
                                            ),
                                            () => {
                                              v(
                                                same(
                                                  prop(
                                                    prop(w, "coordinates_mm"),
                                                    "length",
                                                  ),
                                                  v(3),
                                                ),
                                              )
                                            },
                                          ),
                                          () => {
                                            call(
                                              prop(w, "coordinates_mm"),
                                              "every",
                                              [
                                                prop(
                                                  global_value("Number"),
                                                  "isFinite",
                                                ),
                                              ],
                                            )
                                          },
                                        ),
                                        () => {
                                          call(
                                            global_value("Number"),
                                            "isSafeInteger",
                                            [prop(w, "triangle_index")],
                                          )
                                        },
                                      ),
                                      () => {
                                        v(
                                          number(prop(w, "triangle_index")) >=
                                          0.0,
                                        )
                                      },
                                    ),
                                    () => {
                                      v(
                                        number(prop(w, "triangle_index")) <
                                        scalar(
                                          prop(
                                            call(
                                              prop(applied, "parts"),
                                              "find",
                                              [
                                                v(fn(p : V) -> V {
                                                  return v(
                                                    same(
                                                      prop(p, "id"),
                                                      prop(w, "instance_id"),
                                                    ),
                                                  )
                                                }),
                                              ],
                                            ),
                                            "triangle_range",
                                          ),
                                          "count",
                                        ),
                                      )
                                    },
                                  )
                                }),
                              ],
                            ),
                          ),
                        )
                      },
                    )
                  }),
                ) {
                return @host.reject(
                  invoke(global_value("Error"), [
                    v(
                      "Separation report does not match the inspected layout and chosen surfaces",
                    ),
                  ]),
                )
              }
              @host.checked(() => clear_separation()) |> ignore
              @host.checked(() => {
                separation_report.val = report
                separation_report.val
              })
              |> ignore
              @host.checked(() => {
                put(
                  invoke(query_node.val, [v("separation-status")]),
                  "textContent",
                  v(
                    "Nearest triangle-surface gap: " +
                    string(prop(report, "distance_mm")) +
                    " mm\nA " +
                    string(prop(report, "instance_a")) +
                    ", triangle " +
                    string(prop(prop(report, "witness_a"), "triangle_index")) +
                    ": " +
                    string(
                      call(
                        prop(prop(report, "witness_a"), "coordinates_mm"),
                        "join",
                        [v(", ")],
                      ),
                    ) +
                    " mm\nB " +
                    string(prop(report, "instance_b")) +
                    ", triangle " +
                    string(prop(prop(report, "witness_b"), "triangle_index")) +
                    ": " +
                    string(
                      call(
                        prop(prop(report, "witness_b"), "coordinates_mm"),
                        "join",
                        [v(", ")],
                      ),
                    ) +
                    " mm\n" +
                    string(prop(report, "qualification")) +
                    "\nLayout SHA-256: " +
                    string(prop(report, "layout_sha256")) +
                    "\nGeometry SHA-256: " +
                    string(prop(report, "geometry_sha256")),
                  ),
                )
              })
              |> ignore
              @host.checked(() => {
                separation_url.val = call(
                  global_value("URL"),
                  "createObjectURL",
                  [
                    make(global_value("Blob"), [
                      sequence([
                        combine(
                          call(global_value("JSON"), "stringify", [
                            report,
                            absent,
                            v(2),
                          ]),
                          v("\n"),
                        ),
                      ]),
                      obj([("type", v("application/json"))]),
                    ]),
                  ],
                )
                separation_url.val
              })
              |> ignore
              let link : V = @host.checked(() => {
                call(global_value("document"), "createElement", [v("a")])
              })
              @host.checked(() => put(link, "href", separation_url.val))
              |> ignore
              @host.checked(() => {
                put(
                  link,
                  "download",
                  v(
                    string(prop(layout.val, "name")) +
                    ".surface-separation.json",
                  ),
                )
              })
              |> ignore
              @host.checked(() => {
                put(link, "textContent", v("Download nearest-surface report"))
              })
              |> ignore
              @host.checked(() => {
                call(
                  invoke(query_node.val, [v("separation-download")]),
                  "append",
                  [link],
                )
              })
              |> ignore
              @host.checked(() => render()) |> ignore
              fallthrough
            })
            @host.checked(() => {
              separation_pending.val = v(false)
              separation_pending.val
            })
            |> ignore
            match attempted {
              Ok(value) => if !same(value, fallthrough) { return value }
              Err(thrown) => return @host.reject(thrown)
            }
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("dimension-add")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          fallback(
            fallback(
              fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
                placement_dirty.val
              }),
              () => v(!truthy(measurement.val)),
            ),
            () => prop(invoke(query_node.val, [v("dimension-add")]), "disabled"),
          ),
        ) {
        return undef()
      }
      let attempted = wrap_exception(() => {
        let name : V = prop(
          invoke(query_node.val, [v("dimension-name")]),
          "value",
        )
        if truthy(
            fallback(
              fallback(
                fallback(v(!truthy(call(name, "trim", []))), () => {
                  v(!same(name, call(name, "trim", [])))
                }),
                () => v(scalar(name, "length") > 60.0),
              ),
              () => {
                call(
                  make(global_value("RegExp"), [
                    v("[\\x00-\\x1f\\x7f\\uD800-\\uDFFF\\uFFFE\\uFFFF]"),
                    v("u"),
                  ]),
                  "test",
                  [name],
                )
              },
            ),
          ) {
          return throw_value(
            invoke(global_value("Error"), [
              v(
                "Enter a 1–60 character name of XML-compatible text without outer whitespace or ASCII control characters",
              ),
            ]),
          )
        }
        let set : V = if truthy(current_dimension_set()) {
          invoke(copy.val, [dimension_set.val])
        } else {
          obj([
            ("contract_id", v("moonmold.reference-dimensions.v1")),
            ("expected_layout_sha256", prop(result_value.val, "layout_sha256")),
            (
              "expected_geometry_sha256",
              prop(result_value.val, "geometry_sha256"),
            ),
            ("dimensions", sequence([])),
          ])
        }
        if truthy(
            call(prop(set, "dimensions"), "some", [
              v(fn(item : V) -> V { return v(same(prop(item, "name"), name)) }),
            ]),
          ) {
          return throw_value(
            invoke(global_value("Error"), [v("Choose a unique dimension name")]),
          )
        }
        if truthy(v(scalar(prop(set, "dimensions"), "length") >= 12.0)) {
          return throw_value(
            invoke(global_value("Error"), [
              v("At most 12 named pairs are supported"),
            ]),
          )
        }
        let endpoint : V = v(fn(value : V) -> V {
          return obj([
            ("instance_id", prop(value, "instance_id")),
            ("vertex_index", prop(value, "vertex_index")),
          ])
        })
        call(prop(set, "dimensions"), "push", [
          obj([
            ("name", name),
            (
              "endpoint_a",
              invoke(endpoint, [prop(measurement.val, "endpoint_a")]),
            ),
            (
              "endpoint_b",
              invoke(endpoint, [prop(measurement.val, "endpoint_b")]),
            ),
          ]),
        ])
        |> ignore
        show_dimension_set(set) |> ignore
        put(invoke(query_node.val, [v("dimension-name")]), "value", v(""))
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          put(
            invoke(query_node.val, [v("dimension-status")]),
            "textContent",
            prop(error_value, "message"),
          )
          |> ignore
        }
      }
      undef()
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("dimension-remove")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          fallback(fallback(busy.val, () => placement_dirty.val), () => {
            v(!truthy(current_dimension_set()))
          }),
        ) {
        return undef()
      }
      let index : V = invoke(global_value("Number"), [
        prop(invoke(query_node.val, [v("dimension-list")]), "value"),
      ])
      if truthy(
          fallback(
            fallback(
              v(!truthy(call(global_value("Number"), "isInteger", [index]))),
              () => v(number(index) < 0.0),
            ),
            () => {
              v(
                number(index) >=
                scalar(prop(dimension_set.val, "dimensions"), "length"),
              )
            },
          ),
        ) {
        return undef()
      }
      let set : V = invoke(copy.val, [dimension_set.val])
      call(prop(set, "dimensions"), "splice", [index, v(1)]) |> ignore
      if truthy(prop(prop(set, "dimensions"), "length")) {
        show_dimension_set(set) |> ignore
      } else {
        clear_dimensions(undef()) |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("dimension-clear")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          then_value(v(!truthy(busy.val)), () => v(!truthy(placement_dirty.val))),
        ) {
        clear_dimensions(undef()) |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("dimension-open")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            let applied : V = result_value.val
            let revision : V = dimension_revision.val
            let snapshot : V = @host.checked(() => {
              invoke(copy.val, [layout.val])
            })
            let file : V = @host.checked(() => {
              lookup(
                prop(invoke(query_node.val, [v("dimension-file")]), "files"),
                v(0),
              )
            })
            if truthy(
                fallback(v(!truthy(file)), () => {
                  v(number(prop(file, "size")) > 32000.0)
                }),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Choose a dimension JSON file no larger than 32000 bytes"),
                ]),
              )
            }
            let contents : V = if truthy(prop(file, "arrayBuffer")) {
              let bytes = wait(() => call(file, "arrayBuffer", []))
              @host.checked(() => {
                call(
                  make(global_value("TextDecoder"), [
                    v("utf-8"),
                    obj([("fatal", v(true))]),
                  ]),
                  "decode",
                  [bytes],
                )
              })
            } else {
              wait(() => call(file, "text", []))
            }
            let set : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [contents])
            })
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/dimension-drawing"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      obj([("layout", v(snapshot)), ("dimensions", set)]),
                    ]),
                  ),
                ]),
              ])
            })
            let sheet : V = wait(() => call(response, "json", []))
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(sheet, "message")]),
              )
            }
            if truthy(
                fallback(
                  fallback(v(!same(result_value.val, applied)), () => {
                    placement_dirty.val
                  }),
                  () => v(!same(dimension_revision.val, revision)),
                ),
              ) {
              return undef()
            }
            let normalized : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [
                coalesce(opt(prop(sheet, "exports"), "dimensions"), () => {
                  v("null")
                }),
              ])
            })
            if truthy(
                v(!truthy(dimension_request_matches(sheet, applied, set))),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Dimension response does not match the requested set"),
                ]),
              )
            }
            @host.checked(() => show_dimension_set(normalized)) |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("dimension-export")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          fallback(fallback(busy.val, () => placement_dirty.val), () => {
            v(!truthy(current_dimension_set()))
          }),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            let applied : V = result_value.val
            let revision : V = dimension_revision.val
            let set : V = @host.checked(() => {
              invoke(copy.val, [dimension_set.val])
            })
            let snapshot : V = @host.checked(() => {
              invoke(copy.val, [layout.val])
            })
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/dimension-drawing"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      obj([("layout", v(snapshot)), ("dimensions", set)]),
                    ]),
                  ),
                ]),
              ])
            })
            let sheet : V = wait(() => call(response, "json", []))
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(sheet, "message")]),
              )
            }
            if truthy(
                fallback(
                  fallback(v(!same(result_value.val, applied)), () => {
                    placement_dirty.val
                  }),
                  () => v(!same(dimension_revision.val, revision)),
                ),
              ) {
              return undef()
            }
            if truthy(
                v(!truthy(dimension_request_matches(sheet, applied, set))),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Dimension response does not match the requested set"),
                ]),
              )
            }
            @host.checked(() => clear_dimension_drawing()) |> ignore
            let group_26909 : V = sheet
            let exports : V = prop(group_26909, "exports")
            let report : V = without(group_26909, ["exports"])
            for
              element_26954 in entries(
                sequence([
                  sequence([
                    prop(exports, "svg"),
                    v("image/svg+xml"),
                    v("dimensions.svg"),
                    v("Download named dimension SVG"),
                  ]),
                  sequence([
                    combine(
                      call(global_value("JSON"), "stringify", [
                        report,
                        absent,
                        v(2),
                      ]),
                      v("\n"),
                    ),
                    v("application/json"),
                    v("dimensions-report.json"),
                    v("Dimension drawing report"),
                  ]),
                ]),
              ) {
              let group_26954 : V = element_26954
              let contents : V = opt(group_26954, "0")
              let type_value : V = opt(group_26954, "1")
              let suffix : V = opt(group_26954, "2")
              let label : V = opt(group_26954, "3")
              let url : V = @host.checked(() => {
                call(global_value("URL"), "createObjectURL", [
                  make(global_value("Blob"), [
                    sequence([contents]),
                    obj([("type", type_value)]),
                  ]),
                ])
              })
              @host.checked(() => call(dimension_urls.val, "push", [url]))
              |> ignore
              let link : V = @host.checked(() => {
                call(global_value("document"), "createElement", [v("a")])
              })
              @host.checked(() => put(link, "href", url)) |> ignore
              @host.checked(() => {
                put(
                  link,
                  "download",
                  v(string(prop(v(snapshot), "name")) + "." + string(suffix)),
                )
              })
              |> ignore
              @host.checked(() => put(link, "textContent", label)) |> ignore
              @host.checked(() => {
                call(
                  invoke(query_node.val, [v("dimension-download")]),
                  "append",
                  [link],
                )
              })
              |> ignore
            }
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("dimension-status")]),
                "textContent",
                v(
                  string(prop(sheet, "dimension_count")) +
                  " named pairs prepared. True 3D distances and signed XYZ deltas are in the SVG ledger; dashed lines are projections. Set SHA-256: " +
                  string(prop(sheet, "dimension_set_sha256")),
                ),
              )
            })
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  optional_method(global_value("globalThis"), "addEventListener", [
    v("moonmold:request-preview"),
    v(fn() -> V { return publish_preview(undef()) }),
  ])
  |> ignore
  for side in entries(sequence([v("moving"), v("fixed")])) {
    for i = v(1); truthy(v(number(i) <= 3.0)); i = v(number(i) + 1.0) {
      call(
        invoke(query_node.val, [
          combine(combine(combine(v("registration-"), side), v("-")), i),
        ]),
        "addEventListener",
        [v("input"), v(clear_registration_preview)],
      )
      |> ignore
    }
  }
  call(invoke(query_node.val, [v("registration-fixed")]), "addEventListener", [
    v("change"),
    v(fn() -> V {
      for i = v(1); truthy(v(number(i) <= 3.0)); i = v(number(i) + 1.0) {
        put(
          invoke(query_node.val, [combine(v("registration-fixed-"), i)]),
          "value",
          v(""),
        )
        |> ignore
      }
      update_registration_ranges() |> ignore
      clear_registration_preview() |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("registration-cancel")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      clear_registration_preview() |> ignore
      lock(busy.val) |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("registration-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      clear_envelope_preview() |> ignore
      clear_placements_preview() |> ignore
      return action(
        v(fn() -> V {
          promise(() => {
            let applied : V = result_value.val
            let wanted : V = selected.val
            let generation : V = registration_generation.val
            let choice : V = @host.checked(() => registration_selection())
            if truthy(v(!truthy(choice))) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v(
                    "Choose three distinct current local vertices on each of two different references",
                  ),
                ]),
              )
            }
            let controller : V = @host.checked(() => {
              make(global_value("AbortController"), [])
            })
            @host.checked(() => {
              registration_abort.val = controller
              registration_abort.val
            })
            |> ignore
            @host.checked(() => {
              registration_pending.val = v(true)
              registration_pending.val
            })
            |> ignore
            @host.checked(() => lock(v(true))) |> ignore
            let selector : V = v(fn(side : V) -> V {
              return obj([
                ("instance_id", prop(lookup(choice, side), "instance_id")),
                ("vertex_indices", prop(lookup(choice, side), "vertex_indices")),
              ])
            })
            let attempted = wrap_async(() => {
              let response : V = wait(() => {
                invoke(global_value("fetch"), [
                  v("/api/reference-layout/register-vertices"),
                  obj([
                    ("signal", prop(controller, "signal")),
                    ("method", v("POST")),
                    ("headers", obj([("Content-Type", v("application/json"))])),
                    (
                      "body",
                      call(global_value("JSON"), "stringify", [
                        obj([
                          ("layout", layout.val),
                          ("moving", invoke(selector, [v("moving")])),
                          ("fixed", invoke(selector, [v("fixed")])),
                          (
                            "expected_layout_sha256",
                            prop(applied, "layout_sha256"),
                          ),
                          (
                            "expected_geometry_sha256",
                            prop(applied, "geometry_sha256"),
                          ),
                        ]),
                      ]),
                    ),
                  ]),
                ])
              })
              let next : V = wait(() => call(response, "json", []))
              if truthy(
                  fallback(
                    fallback(
                      fallback(v(!same(result_value.val, applied)), () => {
                        v(!same(selected.val, wanted))
                      }),
                      () => placement_dirty.val,
                    ),
                    () => v(!same(generation, registration_generation.val)),
                  ),
                ) {
                return undef()
              }
              if truthy(v(!truthy(prop(response, "ok")))) {
                return @host.reject(
                  invoke(global_value("Error"), [prop(next, "message")]),
                )
              }
              if truthy(
                  v(
                    !truthy(
                      registration_response_matches(applied, next, choice),
                    ),
                  ),
                ) {
                return @host.reject(
                  invoke(global_value("Error"), [
                    v("Registration preview does not match this request"),
                  ]),
                )
              }
              @host.checked(() => {
                registration_preview.val = obj([
                  ("applied", applied),
                  ("wanted", wanted),
                  ("next", next),
                ])
                registration_preview.val
              })
              |> ignore
              let r : V = prop(next, "registration")
              @host.checked(() => {
                put(
                  invoke(query_node.val, [v("registration-status")]),
                  "textContent",
                  combine(
                    combine(
                      v(
                        "PREVIEW ONLY · moving " +
                        string(wanted) +
                        " to " +
                        string(prop(prop(choice, "fixed"), "instance_id")) +
                        "\n",
                      ),
                      call(
                        call(prop(r, "residuals"), "map", [
                          v(fn(pair : V) -> V {
                            return v(
                              "Pair " +
                              string(prop(pair, "pair")) +
                              ": " +
                              string(prop(pair, "distance_mm")) +
                              " mm; XYZ residual [" +
                              string(
                                call(prop(pair, "delta_mm"), "join", [v(", ")]),
                              ) +
                              "]",
                            )
                          }),
                        ]),
                        "join",
                        [v("\n")],
                      ),
                    ),
                    v(
                      "\nRMS: " +
                      string(prop(r, "rms_residual_mm")) +
                      " mm · maximum: " +
                      string(prop(r, "max_residual_mm")) +
                      " mm\n" +
                      string(prop(r, "qualification")) +
                      "\nApply to update editable layout, or cancel.",
                    ),
                  ),
                )
              })
              |> ignore
              @host.checked(() => render()) |> ignore
              fallthrough
            })
            let recovered = wrap_async(() => {
              match attempted {
                Ok(value) => if !same(value, fallthrough) { return value }
                Err(thrown) => {
                  let error_value = thrown
                  if truthy(v(same(generation, registration_generation.val))) {
                    return @host.reject(error_value)
                  }
                }
              }
              @host.fallthrough
            })
            if truthy(v(same(registration_abort.val, controller))) {
              @host.checked(() => {
                registration_abort.val = absent
                registration_abort.val
              })
              |> ignore
            }
            @host.checked(() => {
              registration_pending.val = v(false)
              registration_pending.val
            })
            |> ignore
            match recovered {
              Ok(value) =>
                if !@host.same(value, @host.fallthrough) {
                  return value
                }
              Err(reason) => return @host.reject(reason)
            }

            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("registration-apply")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          fallback(fallback(busy.val, () => placement_dirty.val), () => {
            v(!truthy(registration_preview.val))
          }),
        ) {
        return undef()
      }
      let preview : V = registration_preview.val
      if truthy(
          fallback(v(!same(prop(preview, "applied"), result_value.val)), () => {
            v(!same(prop(preview, "wanted"), selected.val))
          }),
        ) {
        clear_registration_preview() |> ignore
        return undef()
      }
      show(prop(preview, "next"), selected.val, undef()) |> ignore
      lock(v(false)) |> ignore
      put(
        invoke(query_node.val, [v("status")]),
        "textContent",
        combine(
          prop(invoke(query_node.val, [v("status")]), "textContent"),
          v(
            "\nRigid registration applied. Original sources and scales retained. Save editable layout and inspection report; Undo restores the previous placement.",
          ),
        ),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  for
    id in entries(
      sequence([v("face-placement-triangle"), v("face-placement-height")]),
    ) {
    call(invoke(query_node.val, [id]), "addEventListener", [
      v("input"),
      v(clear_face_preview),
    ])
    |> ignore
  }
  call(
    invoke(query_node.val, [v("face-placement-cancel")]),
    "addEventListener",
    [
      v("click"),
      v(fn() -> V {
        clear_face_preview() |> ignore
        lock(busy.val) |> ignore
        undef()
      }),
    ],
  )
  |> ignore
  call(invoke(query_node.val, [v("face-placement-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      clear_envelope_preview() |> ignore
      clear_placements_preview() |> ignore
      return action(
        v(fn() -> V {
          promise(() => {
            let applied : V = result_value.val
            let wanted : V = selected.val
            let generation : V = face_generation.val
            let choice : V = @host.checked(() => face_selection())
            let height : V = @host.checked(() => {
              invoke(number_value.val, [v("face-placement-height")])
            })
            if truthy(v(!truthy(choice))) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Choose a current zero-based local triangle"),
                ]),
              )
            }
            if truthy(
                @host.checked(() => {
                  fallback(
                    v(
                      !truthy(
                        call(global_value("Number"), "isFinite", [height]),
                      ),
                    ),
                    () => {
                      v(
                        number(call(global_value("Math"), "abs", [height])) >
                        1000000000.0,
                      )
                    },
                  )
                }),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Enter a finite height within ±1000000000 mm"),
                ]),
              )
            }
            let controller : V = @host.checked(() => {
              make(global_value("AbortController"), [])
            })
            @host.checked(() => {
              face_abort.val = controller
              face_abort.val
            })
            |> ignore
            @host.checked(() => {
              face_pending.val = v(true)
              face_pending.val
            })
            |> ignore
            @host.checked(() => lock(v(true))) |> ignore
            let attempted = wrap_async(() => {
              let response : V = wait(() => {
                invoke(global_value("fetch"), [
                  v("/api/reference-layout/place-face"),
                  obj([
                    ("signal", prop(controller, "signal")),
                    ("method", v("POST")),
                    ("headers", obj([("Content-Type", v("application/json"))])),
                    (
                      "body",
                      call(global_value("JSON"), "stringify", [
                        obj([
                          ("layout", layout.val),
                          ("instance_id", wanted),
                          ("triangle_index", prop(choice, "index")),
                          ("height_mm", height),
                          (
                            "expected_layout_sha256",
                            prop(applied, "layout_sha256"),
                          ),
                          (
                            "expected_geometry_sha256",
                            prop(applied, "geometry_sha256"),
                          ),
                        ]),
                      ]),
                    ),
                  ]),
                ])
              })
              let next : V = wait(() => call(response, "json", []))
              if truthy(
                  fallback(
                    fallback(
                      fallback(v(!same(result_value.val, applied)), () => {
                        v(!same(selected.val, wanted))
                      }),
                      () => placement_dirty.val,
                    ),
                    () => v(!same(generation, face_generation.val)),
                  ),
                ) {
                return undef()
              }
              if truthy(v(!truthy(prop(response, "ok")))) {
                return @host.reject(
                  invoke(global_value("Error"), [prop(next, "message")]),
                )
              }
              let report : V = prop(next, "face_placement")
              let same_value : V = v(fn(a : V, b : V) -> V {
                return v(
                  same(
                    call(global_value("JSON"), "stringify", [a]),
                    call(global_value("JSON"), "stringify", [b]),
                  ),
                )
              })
              let old_item : V = @host.checked(() => {
                call(prop(prop(applied, "layout"), "instances"), "find", [
                  v(fn(item : V) -> V {
                    return v(same(prop(item, "id"), wanted))
                  }),
                ])
              })
              let new_item : V = optional_method(
                opt(prop(next, "layout"), "instances"),
                "find",
                [
                  v(fn(item : V) -> V {
                    return v(same(prop(item, "id"), wanted))
                  }),
                ],
              )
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
                                                              fallback(
                                                                fallback(
                                                                  v(
                                                                    !same(
                                                                      opt(
                                                                        report, "contract_id",
                                                                      ),
                                                                      v(
                                                                        "moonmold.reference-face-placement.v1",
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  () => {
                                                                    v(
                                                                      !same(
                                                                        prop(
                                                                          next, "contract_id",
                                                                        ),
                                                                        prop(
                                                                          applied,
                                                                          "contract_id",
                                                                        ),
                                                                      ),
                                                                    )
                                                                  },
                                                                ),
                                                                () => {
                                                                  v(
                                                                    !same(
                                                                      prop(
                                                                        report, "parent_layout_sha256",
                                                                      ),
                                                                      prop(
                                                                        applied,
                                                                        "layout_sha256",
                                                                      ),
                                                                    ),
                                                                  )
                                                                },
                                                              ),
                                                              () => {
                                                                v(
                                                                  !same(
                                                                    prop(
                                                                      report, "parent_geometry_sha256",
                                                                    ),
                                                                    prop(
                                                                      applied, "geometry_sha256",
                                                                    ),
                                                                  ),
                                                                )
                                                              },
                                                            ),
                                                            () => {
                                                              v(
                                                                !same(
                                                                  prop(
                                                                    report, "layout_sha256",
                                                                  ),
                                                                  prop(
                                                                    next, "layout_sha256",
                                                                  ),
                                                                ),
                                                              )
                                                            },
                                                          ),
                                                          () => {
                                                            v(
                                                              !same(
                                                                prop(
                                                                  report, "geometry_sha256",
                                                                ),
                                                                prop(
                                                                  next, "geometry_sha256",
                                                                ),
                                                              ),
                                                            )
                                                          },
                                                        ),
                                                        () => {
                                                          v(
                                                            !same(
                                                              prop(
                                                                report, "instance_id",
                                                              ),
                                                              wanted,
                                                            ),
                                                          )
                                                        },
                                                      ),
                                                      () => {
                                                        v(
                                                          !same(
                                                            prop(
                                                              report, "triangle_index",
                                                            ),
                                                            prop(
                                                              choice, "index",
                                                            ),
                                                          ),
                                                        )
                                                      },
                                                    ),
                                                    () => {
                                                      v(
                                                        !same(
                                                          prop(
                                                            report, "height_mm",
                                                          ),
                                                          height,
                                                        ),
                                                      )
                                                    },
                                                  ),
                                                  () => {
                                                    v(
                                                      !same(
                                                        prop(report, "frame"),
                                                        v(
                                                          "world-xy-mm-first-edge-positive-x-normal-positive-z",
                                                        ),
                                                      ),
                                                    )
                                                  },
                                                ),
                                                () => {
                                                  v(
                                                    !same(
                                                      prop(
                                                        report, "physical_authority",
                                                      ),
                                                      v(false),
                                                    ),
                                                  )
                                                },
                                              ),
                                              () => {
                                                v(
                                                  !truthy(
                                                    invoke(same_value, [
                                                      prop(
                                                        report, "vertex_indices",
                                                      ),
                                                      prop(choice, "local"),
                                                    ]),
                                                  ),
                                                )
                                              },
                                            ),
                                            () => {
                                              v(
                                                !truthy(
                                                  invoke(same_value, [
                                                    prop(
                                                      report, "before_vertices_mm",
                                                    ),
                                                    call(
                                                      prop(choice, "indices"),
                                                      "map",
                                                      [
                                                        v(fn(i : V) -> V {
                                                          return lookup(
                                                            prop(
                                                              applied, "vertices",
                                                            ),
                                                            i,
                                                          )
                                                        }),
                                                      ],
                                                    ),
                                                  ]),
                                                ),
                                              )
                                            },
                                          ),
                                          () => {
                                            v(
                                              !truthy(
                                                invoke(same_value, [
                                                  prop(
                                                    report, "before_transform",
                                                  ),
                                                  prop(old_item, "transform"),
                                                ]),
                                              ),
                                            )
                                          },
                                        ),
                                        () => {
                                          v(
                                            !truthy(
                                              invoke(same_value, [
                                                prop(report, "after_transform"),
                                                opt(new_item, "transform"),
                                              ]),
                                            ),
                                          )
                                        },
                                      ),
                                      () => {
                                        v(
                                          !truthy(
                                            invoke(same_value, [
                                              opt(new_item, "source"),
                                              prop(old_item, "source"),
                                            ]),
                                          ),
                                        )
                                      },
                                    ),
                                    () => {
                                      v(
                                        !same(
                                          opt(
                                            opt(new_item, "transform"),
                                            "scale",
                                          ),
                                          prop(
                                            prop(old_item, "transform"),
                                            "scale",
                                          ),
                                        ),
                                      )
                                    },
                                  ),
                                  () => {
                                    v(
                                      !same(
                                        opt(
                                          opt(new_item, "transform"),
                                          "center_and_ground",
                                        ),
                                        prop(
                                          prop(old_item, "transform"),
                                          "center_and_ground",
                                        ),
                                      ),
                                    )
                                  },
                                ),
                                () => {
                                  v(
                                    !truthy(
                                      invoke(same_value, [
                                        call(
                                          prop(
                                            prop(next, "layout"),
                                            "instances",
                                          ),
                                          "map",
                                          [
                                            v(fn(item : V) -> V {
                                              return prop(item, "id")
                                            }),
                                          ],
                                        ),
                                        call(
                                          prop(
                                            prop(applied, "layout"),
                                            "instances",
                                          ),
                                          "map",
                                          [
                                            v(fn(item : V) -> V {
                                              return prop(item, "id")
                                            }),
                                          ],
                                        ),
                                      ]),
                                    ),
                                  )
                                },
                              ),
                              () => {
                                v(
                                  !same(
                                    prop(prop(next, "layout"), "name"),
                                    prop(prop(applied, "layout"), "name"),
                                  ),
                                )
                              },
                            ),
                            () => {
                              v(
                                !truthy(
                                  invoke(same_value, [
                                    call(
                                      prop(prop(next, "layout"), "instances"),
                                      "filter",
                                      [
                                        v(fn(item : V) -> V {
                                          return v(
                                            !same(prop(item, "id"), wanted),
                                          )
                                        }),
                                      ],
                                    ),
                                    call(
                                      prop(prop(applied, "layout"), "instances"),
                                      "filter",
                                      [
                                        v(fn(item : V) -> V {
                                          return v(
                                            !same(prop(item, "id"), wanted),
                                          )
                                        }),
                                      ],
                                    ),
                                  ]),
                                ),
                              )
                            },
                          ),
                          () => {
                            v(
                              !truthy(
                                invoke(same_value, [
                                  prop(next, "triangles"),
                                  prop(applied, "triangles"),
                                ]),
                              ),
                            )
                          },
                        ),
                        () => {
                          v(
                            !truthy(
                              invoke(same_value, [
                                prop(report, "after_vertices_mm"),
                                call(prop(choice, "indices"), "map", [
                                  v(fn(i : V) -> V {
                                    return lookup(prop(next, "vertices"), i)
                                  }),
                                ]),
                              ]),
                            ),
                          )
                        },
                      ),
                      () => {
                        v(
                          !truthy(
                            invoke(same_value, [
                              call(global_value("JSON"), "parse", [
                                prop(prop(next, "exports"), "layout"),
                              ]),
                              prop(next, "layout"),
                            ]),
                          ),
                        )
                      },
                    )
                  }),
                ) {
                return @host.reject(
                  invoke(global_value("Error"), [
                    v("Face preview does not match this request"),
                  ]),
                )
              }
              @host.checked(() => {
                face_preview.val = obj([
                  ("applied", applied),
                  ("wanted", wanted),
                  ("next", next),
                ])
                face_preview.val
              })
              |> ignore
              @host.checked(() => {
                put(
                  invoke(query_node.val, [v("face-placement-status")]),
                  "textContent",
                  v(
                    "PREVIEW ONLY · " +
                    string(wanted) +
                    " triangle " +
                    string(prop(choice, "index")) +
                    " at Z=" +
                    string(height) +
                    " mm\nMaximum height residual: " +
                    string(prop(report, "max_height_residual_mm")) +
                    " mm\n" +
                    string(prop(report, "qualification")) +
                    "\nApply to update editable layout, or cancel.",
                  ),
                )
              })
              |> ignore
              @host.checked(() => render()) |> ignore
              fallthrough
            })
            let recovered = wrap_async(() => {
              match attempted {
                Ok(value) => if !same(value, fallthrough) { return value }
                Err(thrown) => {
                  let error_value = thrown
                  if truthy(v(same(generation, face_generation.val))) {
                    return @host.reject(error_value)
                  }
                }
              }
              @host.fallthrough
            })
            if truthy(v(same(face_abort.val, controller))) {
              @host.checked(() => {
                face_abort.val = absent
                face_abort.val
              })
              |> ignore
            }
            @host.checked(() => {
              face_pending.val = v(false)
              face_pending.val
            })
            |> ignore
            match recovered {
              Ok(value) =>
                if !@host.same(value, @host.fallthrough) {
                  return value
                }
              Err(reason) => return @host.reject(reason)
            }

            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(
    invoke(query_node.val, [v("face-placement-apply")]),
    "addEventListener",
    [
      v("click"),
      v(fn() -> V {
        if truthy(
            fallback(fallback(busy.val, () => placement_dirty.val), () => {
              v(!truthy(face_preview.val))
            }),
          ) {
          return undef()
        }
        let preview : V = face_preview.val
        if truthy(
            fallback(v(!same(prop(preview, "applied"), result_value.val)), () => {
              v(!same(prop(preview, "wanted"), selected.val))
            }),
          ) {
          clear_face_preview() |> ignore
          return undef()
        }
        show(prop(preview, "next"), selected.val, undef()) |> ignore
        lock(v(false)) |> ignore
        put(
          invoke(query_node.val, [v("status")]),
          "textContent",
          combine(
            prop(invoke(query_node.val, [v("status")]), "textContent"),
            v(
              "\nFace placement applied. Original source and scale retained. Save editable layout; Undo restores the previous placement.",
            ),
          ),
        )
        |> ignore
        undef()
      }),
    ],
  )
  |> ignore
  for
    id in entries(
      sequence([
        v("fit-envelope-x"),
        v("fit-envelope-y"),
        v("fit-envelope-z"),
        v("fit-envelope-enlarge"),
      ]),
    ) {
    call(invoke(query_node.val, [id]), "addEventListener", [
      v("input"),
      v(clear_envelope_preview),
    ])
    |> ignore
  }
  call(invoke(query_node.val, [v("fit-envelope-cancel")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(v(!truthy(busy.val))) {
        clear_envelope_preview() |> ignore
        lock(v(false)) |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("fit-envelope-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      clear_envelope_preview() |> ignore
      return action(
        v(fn() -> V {
          promise(() => {
            let applied : V = result_value.val
            let wanted : V = selected.val
            let generation : V = envelope_generation.val
            let size : V = @host.checked(() => {
              call(sequence([v("x"), v("y"), v("z")]), "map", [
                v(fn(axis : V) -> V {
                  return invoke(number_value.val, [
                    combine(v("fit-envelope-"), axis),
                  ])
                }),
              ])
            })
            if truthy(
                @host.checked(() => {
                  call(size, "some", [
                    v(fn(n : V) -> V {
                      return fallback(
                        fallback(
                          v(
                            !truthy(
                              call(global_value("Number"), "isFinite", [n]),
                            ),
                          ),
                          () => v(number(n) <= 0.0),
                        ),
                        () => v(number(n) > 1000000000.0),
                      )
                    }),
                  ])
                }),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Enter three finite positive envelope dimensions"),
                ]),
              )
            }
            let enlarge : V = @host.checked(() => {
              prop(
                invoke(query_node.val, [v("fit-envelope-enlarge")]),
                "checked",
              )
            })
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/fit-envelope"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      obj([
                        ("layout", layout.val),
                        ("instance_id", wanted),
                        ("size_mm", size),
                        ("allow_enlarge", enlarge),
                        (
                          "expected_layout_sha256",
                          prop(applied, "layout_sha256"),
                        ),
                        (
                          "expected_geometry_sha256",
                          prop(applied, "geometry_sha256"),
                        ),
                      ]),
                    ]),
                  ),
                ]),
              ])
            })
            let next : V = wait(() => call(response, "json", []))
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(next, "message")]),
              )
            }
            if truthy(
                fallback(
                  fallback(
                    fallback(v(!same(result_value.val, applied)), () => {
                      v(!same(selected.val, wanted))
                    }),
                    () => placement_dirty.val,
                  ),
                  () => v(!same(generation, envelope_generation.val)),
                ),
              ) {
              return undef()
            }
            let report : V = prop(next, "envelope_fit")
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
                                  v(
                                    !same(
                                      opt(report, "contract_id"),
                                      v("moonmold.reference-envelope-fit.v1"),
                                    ),
                                  ),
                                  () => {
                                    v(
                                      !same(
                                        prop(report, "parent_layout_sha256"),
                                        prop(applied, "layout_sha256"),
                                      ),
                                    )
                                  },
                                ),
                                () => {
                                  v(
                                    !same(
                                      prop(report, "parent_geometry_sha256"),
                                      prop(applied, "geometry_sha256"),
                                    ),
                                  )
                                },
                              ),
                              () => {
                                v(
                                  !same(
                                    prop(report, "layout_sha256"),
                                    prop(next, "layout_sha256"),
                                  ),
                                )
                              },
                            ),
                            () => {
                              v(
                                !same(
                                  prop(report, "geometry_sha256"),
                                  prop(next, "geometry_sha256"),
                                ),
                              )
                            },
                          ),
                          () => v(!same(prop(report, "instance_id"), wanted)),
                        ),
                        () => v(!same(prop(report, "frame"), v("world-xyz-mm"))),
                      ),
                      () => {
                        v(
                          !same(
                            call(global_value("JSON"), "stringify", [
                              prop(report, "size_mm"),
                            ]),
                            call(global_value("JSON"), "stringify", [size]),
                          ),
                        )
                      },
                    ),
                    () => v(!same(prop(report, "allow_enlarge"), enlarge)),
                  )
                }),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Envelope preview does not match this request"),
                ]),
              )
            }
            @host.checked(() => {
              envelope_preview.val = obj([
                ("applied", applied),
                ("wanted", wanted),
                ("next", next),
              ])
              envelope_preview.val
            })
            |> ignore
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("fit-envelope-status")]),
                "textContent",
                v(
                  "PREVIEW ONLY · " +
                  string(wanted) +
                  " · uniform factor " +
                  string(prop(report, "scale_factor")) +
                  "\nBefore (mm): " +
                  string(invoke(display.val, [prop(report, "before_size_mm")])) +
                  "\nAfter (mm): " +
                  string(invoke(display.val, [prop(report, "after_size_mm")])) +
                  "\nUnused envelope space (mm): " +
                  string(
                    invoke(display.val, [prop(report, "remaining_space_mm")]),
                  ) +
                  "\n" +
                  string(prop(report, "qualification")) +
                  "\nApply to update editable layout, or cancel.",
                ),
              )
            })
            |> ignore
            @host.checked(() => render()) |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("fit-envelope-apply")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          fallback(fallback(busy.val, () => placement_dirty.val), () => {
            v(!truthy(envelope_preview.val))
          }),
        ) {
        return undef()
      }
      let preview : V = envelope_preview.val
      if truthy(
          fallback(v(!same(prop(preview, "applied"), result_value.val)), () => {
            v(!same(prop(preview, "wanted"), selected.val))
          }),
        ) {
        clear_envelope_preview() |> ignore
        return undef()
      }
      show(prop(preview, "next"), selected.val, undef()) |> ignore
      lock(v(false)) |> ignore
      put(
        invoke(query_node.val, [v("status")]),
        "textContent",
        combine(
          prop(invoke(query_node.val, [v("status")]), "textContent"),
          v(
            "\nEnvelope fit applied. Original source bytes and units retained. Save editable layout; Undo restores the previous placement.",
          ),
        ),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("islands-inspect")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            let applied : V = result_value.val
            let wanted : V = selected.val
            let generation : V = islands_generation.val
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/islands"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      obj([("layout", layout.val), ("instance_id", wanted)]),
                    ]),
                  ),
                ]),
              ])
            })
            let report : V = wait(() => call(response, "json", []))
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(report, "message")]),
              )
            }
            if truthy(
                fallback(
                  fallback(
                    fallback(v(!same(result_value.val, applied)), () => {
                      v(!same(selected.val, wanted))
                    }),
                    () => placement_dirty.val,
                  ),
                  () => v(!same(generation, islands_generation.val)),
                ),
              ) {
              return undef()
            }
            if truthy(
                @host.checked(() => {
                  fallback(
                    fallback(
                      fallback(
                        fallback(
                          fallback(
                            v(
                              !same(
                                prop(report, "contract_id"),
                                v("moonmold.reference-islands.v1"),
                              ),
                            ),
                            () => {
                              v(
                                !same(
                                  prop(report, "layout_sha256"),
                                  prop(applied, "layout_sha256"),
                                ),
                              )
                            },
                          ),
                          () => {
                            v(
                              !same(
                                prop(report, "geometry_sha256"),
                                prop(applied, "geometry_sha256"),
                              ),
                            )
                          },
                        ),
                        () => v(!same(prop(report, "instance_id"), wanted)),
                      ),
                      () => {
                        v(
                          !truthy(
                            call(global_value("Array"), "isArray", [
                              prop(report, "components"),
                            ]),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !same(
                          prop(report, "component_count"),
                          prop(prop(report, "components"), "length"),
                        ),
                      )
                    },
                  )
                }),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v(
                    "Island catalog does not match the selected applied reference",
                  ),
                ]),
              )
            }
            @host.checked(() => clear_islands()) |> ignore
            @host.checked(() => {
              islands_catalog.val = report
              islands_catalog.val
            })
            |> ignore
            @host.checked(() => {
              islands_url.val = call(global_value("URL"), "createObjectURL", [
                make(global_value("Blob"), [
                  sequence([
                    combine(
                      call(global_value("JSON"), "stringify", [
                        report,
                        absent,
                        v(2),
                      ]),
                      v("\n"),
                    ),
                  ]),
                  obj([("type", v("application/json"))]),
                ]),
              ])
              islands_url.val
            })
            |> ignore
            let link : V = @host.checked(() => {
              call(global_value("document"), "createElement", [v("a")])
            })
            @host.checked(() => put(link, "href", islands_url.val)) |> ignore
            @host.checked(() => {
              put(
                link,
                "download",
                v(
                  string(prop(layout.val, "name")) +
                  "." +
                  string(wanted) +
                  ".island-catalog.json",
                ),
              )
            })
            |> ignore
            @host.checked(() => {
              put(link, "textContent", v("Download island catalog"))
            })
            |> ignore
            @host.checked(() => {
              call(invoke(query_node.val, [v("islands-download")]), "append", [
                link,
              ])
            })
            |> ignore
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("islands-status")]),
                "textContent",
                combine(
                  combine(
                    combine(
                      v(
                        string(wanted) +
                        ": " +
                        string(prop(report, "component_count")) +
                        " edge-connected islands; " +
                        string(prop(report, "unused_vertex_count")) +
                        " unused vertices will be omitted.\n",
                      ),
                      call(
                        call(prop(report, "components"), "map", [
                          v(fn(component : V) -> V {
                            return v(
                              string(prop(component, "id")) +
                              ": " +
                              string(prop(component, "triangle_count")) +
                              " triangles; bounds [" +
                              string(
                                call(
                                  prop(prop(component, "bounds"), "min"),
                                  "join",
                                  [v(", ")],
                                ),
                              ) +
                              "] to [" +
                              string(
                                call(
                                  prop(prop(component, "bounds"), "max"),
                                  "join",
                                  [v(", ")],
                                ),
                              ) +
                              "] mm",
                            )
                          }),
                        ]),
                        "join",
                        [v("\n")],
                      ),
                    ),
                    v(
                      "\n" +
                      string(prop(report, "connectivity")) +
                      "\n" +
                      string(prop(report, "qualification")) +
                      "\n",
                    ),
                  ),
                  if truthy(v(number(prop(report, "component_count")) < 2.0)) {
                    v("Nothing to separate.")
                  } else if truthy(
                      v(number(prop(report, "resulting_instance_count")) > 16.0),
                    ) {
                    v(
                      "Cannot split: " +
                      string(prop(report, "resulting_instance_count")) +
                      " resulting placements exceeds 16. Use a smaller reference or layout.",
                    )
                  } else {
                    v(
                      "Ready to replace " +
                      string(wanted) +
                      " with " +
                      string(prop(report, "component_count")) +
                      " independently editable placements. Current layout is unchanged until you separate.",
                    )
                  },
                ),
              )
            })
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("islands-split")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          fallback(
            fallback(
              fallback(
                fallback(
                  fallback(busy.val, () => v(!truthy(result_value.val))),
                  () => placement_dirty.val,
                ),
                () => v(!truthy(islands_catalog.val)),
              ),
              () => {
                v(number(prop(islands_catalog.val, "component_count")) < 2.0)
              },
            ),
            () => {
              v(
                number(prop(islands_catalog.val, "resulting_instance_count")) >
                16.0,
              )
            },
          ),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            let applied : V = result_value.val
            let catalog : V = islands_catalog.val
            let generation : V = islands_generation.val
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/split-islands"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      obj([
                        ("layout", layout.val),
                        ("instance_id", prop(catalog, "instance_id")),
                      ]),
                    ]),
                  ),
                ]),
              ])
            })
            let next : V = wait(() => call(response, "json", []))
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(next, "message")]),
              )
            }
            if truthy(
                fallback(
                  fallback(
                    fallback(v(!same(result_value.val, applied)), () => {
                      v(!same(islands_catalog.val, catalog))
                    }),
                    () => placement_dirty.val,
                  ),
                  () => v(!same(generation, islands_generation.val)),
                ),
              ) {
              return undef()
            }
            let report : V = prop(next, "island_split")
            if truthy(
                @host.checked(() => {
                  fallback(
                    fallback(
                      fallback(
                        fallback(
                          fallback(
                            fallback(
                              v(
                                !same(
                                  opt(report, "contract_id"),
                                  v("moonmold.reference-island-split-report.v1"),
                                ),
                              ),
                              () => {
                                v(
                                  !same(
                                    prop(report, "parent_layout_sha256"),
                                    prop(applied, "layout_sha256"),
                                  ),
                                )
                              },
                            ),
                            () => {
                              v(
                                !same(
                                  prop(report, "parent_geometry_sha256"),
                                  prop(applied, "geometry_sha256"),
                                ),
                              )
                            },
                          ),
                          () => {
                            v(
                              !same(
                                prop(report, "layout_sha256"),
                                prop(next, "layout_sha256"),
                              ),
                            )
                          },
                        ),
                        () => {
                          v(
                            !same(
                              prop(report, "geometry_sha256"),
                              prop(next, "geometry_sha256"),
                            ),
                          )
                        },
                      ),
                      () => {
                        v(
                          !same(
                            opt(prop(report, "inspection"), "instance_id"),
                            prop(catalog, "instance_id"),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !same(
                          call(global_value("JSON"), "stringify", [
                            prop(prop(report, "inspection"), "components"),
                          ]),
                          call(global_value("JSON"), "stringify", [
                            prop(catalog, "components"),
                          ]),
                        ),
                      )
                    },
                  )
                }),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v(
                    "Island split does not match the inspected applied reference",
                  ),
                ]),
              )
            }
            @host.checked(() => {
              show(
                next,
                prop(lookup(prop(report, "components"), v(0)), "instance_id"),
                undef(),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("status")]),
                "textContent",
                combine(
                  prop(invoke(query_node.val, [v("status")]), "textContent"),
                  v(
                    "\nSeparated " +
                    string(prop(catalog, "instance_id")) +
                    " into " +
                    string(prop(catalog, "component_count")) +
                    " placements. Choose any island above and apply an independent move. Save the island recipe with originals and the editable derivative; Undo restores the original layout.",
                  ),
                ),
              )
            })
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("islands-restore")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(island_recipe.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            let recipe : V = @host.checked(() => {
              invoke(copy.val, [island_recipe.val])
            })
            wait(() => {
              commit(
                prop(recipe, "layout"),
                prop(recipe, "instance_id"),
                undef(),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("status")]),
                "textContent",
                combine(
                  prop(invoke(query_node.val, [v("status")]), "textContent"),
                  v(
                    "\nOriginal sources and placements restored from the island recipe.",
                  ),
                ),
              )
            })
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(
    invoke(query_node.val, [v("surface-area-targets")]),
    "addEventListener",
    [v("change"), v(clear_surface_area)],
  )
  |> ignore
  call(invoke(query_node.val, [v("measurement-mode")]), "addEventListener", [
    v("change"),
    v(clear_surface_area),
  ])
  |> ignore
  call(invoke(query_node.val, [v("surface-area-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            let applied : V = result_value.val
            let generation : V = surface_area_generation.val
            let snapshot : V = @host.checked(() => {
              invoke(copy.val, [layout.val])
            })
            let instance_ids : V = @host.checked(() => {
              call(global_value("Array"), "from", [
                prop(
                  invoke(query_node.val, [v("surface-area-targets")]),
                  "selectedOptions",
                ),
                v(fn(option : V) -> V { return prop(option, "value") }),
              ])
            })
            let volume : V = @host.checked(() => {
              v(
                same(
                  prop(invoke(query_node.val, [v("measurement-mode")]), "value"),
                  v("volume"),
                ),
              )
            })
            let endpoint : V = if truthy(volume) {
              v("volume")
            } else {
              v("surface-area")
            }
            if truthy(v(!truthy(prop(instance_ids, "length")))) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Choose at least one instance to measure"),
                ]),
              )
            }
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                combine(v("/api/reference-layout/"), endpoint),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      obj([
                        ("layout", v(snapshot)),
                        ("instance_ids", instance_ids),
                      ]),
                    ]),
                  ),
                ]),
              ])
            })
            let report : V = wait(() => call(response, "json", []))
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(report, "message")]),
              )
            }
            if truthy(
                fallback(
                  fallback(v(!same(result_value.val, applied)), () => {
                    placement_dirty.val
                  }),
                  () => v(!same(surface_area_generation.val, generation)),
                ),
              ) {
              return undef()
            }
            let expected_ids : V = @host.checked(() => {
              call(
                call(prop(v(snapshot), "instances"), "filter", [
                  v(fn(item : V) -> V {
                    return call(instance_ids, "includes", [prop(item, "id")])
                  }),
                ]),
                "map",
                [v(fn(item : V) -> V { return prop(item, "id") })],
              )
            })
            if truthy(
                @host.checked(() => {
                  fallback(
                    fallback(
                      fallback(
                        fallback(
                          fallback(
                            v(
                              !same(
                                prop(report, "contract_id"),
                                if truthy(volume) {
                                  v("moonmold.reference-shell-volume.v1")
                                } else {
                                  v("moonmold.reference-surface-area.v1")
                                },
                              ),
                            ),
                            () => {
                              v(
                                !same(
                                  prop(report, "layout_sha256"),
                                  prop(applied, "layout_sha256"),
                                ),
                              )
                            },
                          ),
                          () => {
                            v(
                              !same(
                                prop(report, "geometry_sha256"),
                                prop(applied, "geometry_sha256"),
                              ),
                            )
                          },
                        ),
                        () => {
                          v(
                            !same(
                              call(global_value("JSON"), "stringify", [
                                prop(report, "instance_ids"),
                              ]),
                              call(global_value("JSON"), "stringify", [
                                expected_ids,
                              ]),
                            ),
                          )
                        },
                      ),
                      () => {
                        v(
                          !same(
                            v(type_name(opt(prop(report, "exports"), "csv"))),
                            v("string"),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !same(
                          v(type_name(opt(prop(report, "exports"), "json"))),
                          v("string"),
                        ),
                      )
                    },
                  )
                }),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v(
                    "Measurement report does not match the requested layout and selection",
                  ),
                ]),
              )
            }
            @host.checked(() => clear_surface_area()) |> ignore
            for
              element_68078 in entries(
                sequence([
                  sequence([
                    v("json"),
                    v("Download measurement report JSON"),
                    v("application/json"),
                  ]),
                  sequence([
                    v("csv"),
                    v("Download measurement schedule CSV"),
                    v("text/csv;charset=utf-8"),
                  ]),
                ]),
              ) {
              let group_68078 : V = element_68078
              let format : V = opt(group_68078, "0")
              let label : V = opt(group_68078, "1")
              let type_value : V = opt(group_68078, "2")
              let url : V = @host.checked(() => {
                call(global_value("URL"), "createObjectURL", [
                  make(global_value("Blob"), [
                    sequence([lookup(prop(report, "exports"), format)]),
                    obj([("type", type_value)]),
                  ]),
                ])
              })
              @host.checked(() => call(surface_area_urls.val, "push", [url]))
              |> ignore
              let link : V = @host.checked(() => {
                call(global_value("document"), "createElement", [v("a")])
              })
              @host.checked(() => put(link, "href", url)) |> ignore
              @host.checked(() => {
                put(
                  link,
                  "download",
                  v(
                    string(prop(layout.val, "name")) +
                    "." +
                    string(
                      if truthy(volume) {
                        v("shell-volume")
                      } else {
                        v("surface-area")
                      },
                    ) +
                    "." +
                    string(format),
                  ),
                )
              })
              |> ignore
              @host.checked(() => put(link, "textContent", label)) |> ignore
              @host.checked(() => {
                call(
                  invoke(query_node.val, [v("surface-area-downloads")]),
                  "append",
                  [link],
                )
              })
              |> ignore
            }
            let describe : V = v(fn(item : V) -> V {
              return if truthy(volume) {
                if truthy(v(same(prop(item, "shell_sum_volume_mm3"), absent))) {
                  v(
                    string(prop(item, "status")) +
                    "; boundary " +
                    string(prop(prop(item, "topology"), "boundary_edges")) +
                    ", nonmanifold " +
                    string(prop(prop(item, "topology"), "nonmanifold_edges")) +
                    ", inconsistent " +
                    string(prop(prop(item, "topology"), "inconsistent_edges")) +
                    " edges",
                  )
                } else {
                  v(
                    string(prop(item, "shell_sum_volume_mm3")) +
                    " mm³; " +
                    string(prop(prop(item, "components"), "length")) +
                    " shells. Volume centroid XYZ mm: " +
                    string(
                      call(prop(item, "volume_centroid_mm"), "join", [v(", ")]),
                    ),
                  )
                }
              } else {
                v(
                  string(prop(item, "triangle_sum_area_mm2")) +
                  " mm² (" +
                  string(prop(item, "triangle_sum_area_m2")) +
                  " m²); " +
                  string(prop(item, "triangle_count")) +
                  " triangles. Surface centroid XYZ mm: " +
                  string(
                    call(prop(item, "surface_centroid_mm"), "join", [v(", ")]),
                  ),
                )
              }
            })
            let heading : V = @host.checked(() => {
              if truthy(volume) {
                v(
                  "Algebraic shell volume, " +
                  string(prop(report, "instance_count")) +
                  " chosen instances\nShell sum: " +
                  string(
                    if truthy(
                        v(same(prop(report, "shell_sum_volume_mm3"), absent)),
                      ) {
                      v("Unavailable: inspect individual parts")
                    } else {
                      combine(prop(report, "shell_sum_volume_mm3"), v(" mm³"))
                    },
                  ) +
                  "\n",
                )
              } else {
                v(
                  "Triangle-sum area, " +
                  string(prop(report, "instance_count")) +
                  " chosen instances\nTotal: " +
                  string(invoke(describe, [prop(report, "total")])) +
                  "\n",
                )
              }
            })
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("surface-area-status")]),
                "textContent",
                combine(
                  combine(
                    heading,
                    call(
                      call(prop(report, "parts"), "map", [
                        v(fn(part : V) -> V {
                          return v(
                            string(prop(part, "instance_id")) +
                            ": " +
                            string(invoke(describe, [part])),
                          )
                        }),
                      ]),
                      "join",
                      [v("\n")],
                    ),
                  ),
                  v(
                    "\n" +
                    string(prop(report, "qualification")) +
                    "\nLayout SHA-256: " +
                    string(prop(report, "layout_sha256")) +
                    "\nGeometry SHA-256: " +
                    string(prop(report, "geometry_sha256")),
                  ),
                ),
              )
            })
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("placements-file")]), "addEventListener", [
    v("change"),
    v(clear_placements_preview),
  ])
  |> ignore
  call(invoke(query_node.val, [v("placements-cancel")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(v(!truthy(busy.val))) {
        clear_placements_preview() |> ignore
      }
      undef()
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("placements-export")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            let applied : V = result_value.val
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/placements/export"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [layout.val]),
                  ),
                ]),
              ])
            })
            let table : V = wait(() => call(response, "json", []))
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(table, "message")]),
              )
            }
            if truthy(
                fallback(v(!same(result_value.val, applied)), () => {
                  placement_dirty.val
                }),
              ) {
              return undef()
            }
            if truthy(
                fallback(
                  fallback(
                    fallback(
                      v(
                        !same(
                          prop(table, "contract_id"),
                          v("moonmold.reference-placements.v1"),
                        ),
                      ),
                      () => {
                        v(
                          !same(
                            prop(table, "layout_sha256"),
                            prop(applied, "layout_sha256"),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !same(
                          prop(table, "geometry_sha256"),
                          prop(applied, "geometry_sha256"),
                        ),
                      )
                    },
                  ),
                  () => v(!same(v(type_name(prop(table, "csv"))), v("string"))),
                ),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Placement CSV does not match this applied layout"),
                ]),
              )
            }
            if truthy(placements_url.val) {
              @host.checked(() => {
                call(global_value("URL"), "revokeObjectURL", [
                  placements_url.val,
                ])
              })
              |> ignore
            }
            @host.checked(() => {
              placements_url.val = call(
                global_value("URL"),
                "createObjectURL",
                [
                  make(global_value("Blob"), [
                    sequence([prop(table, "csv")]),
                    obj([("type", v("text/csv;charset=utf-8"))]),
                  ]),
                ],
              )
              placements_url.val
            })
            |> ignore
            let link : V = @host.checked(() => {
              call(global_value("document"), "createElement", [v("a")])
            })
            @host.checked(() => put(link, "href", placements_url.val)) |> ignore
            @host.checked(() => {
              put(
                link,
                "download",
                v(string(prop(layout.val, "name")) + ".placements.csv"),
              )
            })
            |> ignore
            @host.checked(() => {
              put(link, "textContent", v("Download editable placement CSV"))
            })
            |> ignore
            @host.checked(() => {
              call(
                invoke(query_node.val, [v("placements-download")]),
                "replaceChildren",
                [],
              )
            })
            |> ignore
            @host.checked(() => {
              call(
                invoke(query_node.val, [v("placements-download")]),
                "append",
                [link],
              )
            })
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("placements-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      clear_placements_preview() |> ignore
      return action(
        v(fn() -> V {
          promise(() => {
            let applied : V = result_value.val
            let revision : V = placements_revision.val
            let file : V = @host.checked(() => {
              lookup(
                prop(invoke(query_node.val, [v("placements-file")]), "files"),
                v(0),
              )
            })
            if truthy(
                fallback(v(!truthy(file)), () => {
                  v(number(prop(file, "size")) > 16000.0)
                }),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Choose a placement CSV no larger than 16000 bytes"),
                ]),
              )
            }
            let csv : V = {
              let bytes = wait(() => call(file, "arrayBuffer", []))
              @host.checked(() => {
                call(
                  make(global_value("TextDecoder"), [
                    v("utf-8"),
                    obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
                  ]),
                  "decode",
                  [bytes],
                )
              })
            }
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/placements/apply"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      obj([("layout", layout.val), ("csv", csv)]),
                    ]),
                  ),
                ]),
              ])
            })
            let next : V = wait(() => call(response, "json", []))
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(next, "message")]),
              )
            }
            if truthy(
                fallback(
                  fallback(v(!same(result_value.val, applied)), () => {
                    placement_dirty.val
                  }),
                  () => v(!same(revision, placements_revision.val)),
                ),
              ) {
              return undef()
            }
            let report : V = prop(next, "placement_table")
            if truthy(
                @host.checked(() => {
                  fallback(
                    fallback(
                      fallback(
                        fallback(
                          fallback(
                            v(
                              !same(
                                opt(report, "contract_id"),
                                v("moonmold.reference-placements.v1"),
                              ),
                            ),
                            () => {
                              v(
                                !same(
                                  prop(report, "parent_layout_sha256"),
                                  prop(applied, "layout_sha256"),
                                ),
                              )
                            },
                          ),
                          () => {
                            v(
                              !same(
                                prop(report, "parent_geometry_sha256"),
                                prop(applied, "geometry_sha256"),
                              ),
                            )
                          },
                        ),
                        () => {
                          v(
                            !same(
                              prop(report, "layout_sha256"),
                              prop(next, "layout_sha256"),
                            ),
                          )
                        },
                      ),
                      () => {
                        v(
                          !same(
                            prop(report, "geometry_sha256"),
                            prop(next, "geometry_sha256"),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !truthy(
                          call(global_value("Array"), "isArray", [
                            prop(report, "changed_instances"),
                          ]),
                        ),
                      )
                    },
                  )
                }),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("CSV preview does not match the applied layout"),
                ]),
              )
            }
            @host.checked(() => {
              placements_preview.val = obj([
                ("applied", applied),
                ("next", next),
              ])
              placements_preview.val
            })
            |> ignore
            let describe : V = v(fn(t : V) -> V {
              return v(
                "scale " +
                string(prop(t, "scale")) +
                "; XYZ degrees [" +
                string(call(prop(t, "rotation_deg"), "join", [v(", ")])) +
                "]; center/ground " +
                string(prop(t, "center_and_ground")) +
                "; XYZ mm [" +
                string(call(prop(t, "translation_mm"), "join", [v(", ")])) +
                "]",
              )
            })
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("placements-status")]),
                "textContent",
                combine(
                  combine(
                    v(
                      string(prop(prop(report, "changed_instances"), "length")) +
                      " changed placements. Preview only; current geometry and downloads are unchanged.\n",
                    ),
                    call(
                      call(prop(report, "changed_instances"), "map", [
                        v(fn(item : V) -> V {
                          return v(
                            string(prop(item, "instance_id")) +
                            " (source " +
                            string(prop(item, "source_units")) +
                            ")\n  Before: " +
                            string(
                              invoke(describe, [prop(item, "before_transform")]),
                            ) +
                            "\n  After:  " +
                            string(
                              invoke(describe, [prop(item, "after_transform")]),
                            ),
                          )
                        }),
                      ]),
                      "join",
                      [v("\n")],
                    ),
                  ),
                  v("\nApply the preview to update the layout, or discard it."),
                ),
              )
            })
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("placements-apply")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          fallback(
            fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
              placement_dirty.val
            }),
            () => v(!truthy(placements_preview.val)),
          ),
        ) {
        return undef()
      }
      let preview : V = placements_preview.val
      if truthy(v(!same(prop(preview, "applied"), result_value.val))) {
        clear_placements_preview() |> ignore
        return undef()
      }
      let count : V = prop(
        prop(
          prop(prop(preview, "next"), "placement_table"),
          "changed_instances",
        ),
        "length",
      )
      show(prop(preview, "next"), selected.val, undef()) |> ignore
      lock(v(false)) |> ignore
      put(
        invoke(query_node.val, [v("status")]),
        "textContent",
        combine(
          prop(invoke(query_node.val, [v("status")]), "textContent"),
          v(
            "\nApplied " +
            string(count) +
            " changed placements from CSV. Original sources and units retained. Save editable layout and inspection report; Undo reverses this batch.",
          ),
        ),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("merge-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            let applied : V = result_value.val
            let snapshot : V = @host.checked(() => {
              invoke(copy.val, [layout.val])
            })
            let id_prefix : V = @host.checked(() => {
              prop(invoke(query_node.val, [v("merge-prefix")]), "value")
            })
            let translation_mm : V = @host.checked(() => {
              call(
                sequence([v("merge-x"), v("merge-y"), v("merge-z")]),
                "map",
                [number_value.val],
              )
            })
            let file : V = @host.checked(() => {
              lookup(
                prop(invoke(query_node.val, [v("merge-file")]), "files"),
                v(0),
              )
            })
            if truthy(
                fallback(v(!truthy(file)), () => {
                  v(number(prop(file, "size")) > 3000000.0)
                }),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Choose a saved layout no larger than 3000000 bytes"),
                ]),
              )
            }
            let bytes : V = make(global_value("Uint8Array"), [
              wait(() => call(file, "arrayBuffer", [])),
            ])
            if truthy(v(scalar(bytes, "length") > 3000000.0)) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Incoming layout exceeds 3000000 bytes"),
                ]),
              )
            }
            let incoming_layout : V = @host.checked(() => {
              call(global_value("JSON"), "parse", [
                call(
                  make(global_value("TextDecoder"), [
                    v("utf-8"),
                    obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
                  ]),
                  "decode",
                  [bytes],
                ),
              ])
            })
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/merge"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      obj([
                        ("layout", v(snapshot)),
                        ("incoming_layout", incoming_layout),
                        ("id_prefix", id_prefix),
                        ("translation_mm", translation_mm),
                      ]),
                    ]),
                  ),
                ]),
              ])
            })
            let next : V = wait(() => call(response, "json", []))
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(next, "message")]),
              )
            }
            if truthy(
                fallback(v(!same(result_value.val, applied)), () => {
                  placement_dirty.val
                }),
              ) {
              return undef()
            }
            if truthy(
                fallback(
                  v(
                    !same(
                      opt(prop(next, "merge"), "parent_layout_sha256"),
                      prop(applied, "layout_sha256"),
                    ),
                  ),
                  () => {
                    v(
                      !same(
                        opt(prop(next, "merge"), "parent_geometry_sha256"),
                        prop(applied, "geometry_sha256"),
                      ),
                    )
                  },
                ),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Merge does not match the applied layout"),
                ]),
              )
            }
            @host.checked(() => {
              show(
                next,
                prop(
                  lookup(prop(prop(next, "merge"), "instances"), v(0)),
                  "instance_id",
                ),
                undef(),
              )
            })
            |> ignore
            @host.checked(() => {
              put(invoke(query_node.val, [v("merge-file")]), "value", v(""))
            })
            |> ignore
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("status")]),
                "textContent",
                combine(
                  prop(invoke(query_node.val, [v("status")]), "textContent"),
                  v(
                    "\nMerged " +
                    string(prop(prop(next, "merge"), "added_instance_count")) +
                    " instances from " +
                    string(prop(prop(next, "merge"), "incoming_name")) +
                    ": " +
                    string(
                      call(
                        call(prop(prop(next, "merge"), "instances"), "map", [
                          v(fn(item : V) -> V {
                            return prop(item, "instance_id")
                          }),
                        ]),
                        "join",
                        [v(", ")],
                      ),
                    ) +
                    ". Shared world offset: " +
                    string(
                      call(
                        prop(prop(next, "merge"), "translation_mm"),
                        "join",
                        [v(", ")],
                      ),
                    ) +
                    " mm. Save the editable layout and inspection report; imported placements can now be edited independently.",
                  ),
                ),
              )
            })
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("cut-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            let applied : V = result_value.val
            let snapshot : V = @host.checked(() => {
              invoke(copy.val, [layout.val])
            })
            let wanted : V = selected.val
            let instance_ids : V = @host.checked(() => {
              call(global_value("Array"), "from", [
                prop(
                  invoke(query_node.val, [v("cut-targets")]),
                  "selectedOptions",
                ),
                v(fn(option : V) -> V { return prop(option, "value") }),
              ])
            })
            if truthy(v(!truthy(prop(instance_ids, "length")))) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Choose at least one instance to cut"),
                ]),
              )
            }
            let plane : V = @host.checked(() => {
              obj([
                ("axis", prop(invoke(query_node.val, [v("cut-axis")]), "value")),
                ("position_mm", invoke(number_value.val, [v("cut-position")])),
                ("keep", prop(invoke(query_node.val, [v("cut-keep")]), "value")),
              ])
            })
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/cut"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      obj([
                        ("layout", v(snapshot)),
                        ("instance_ids", instance_ids),
                        ("plane", plane),
                      ]),
                    ]),
                  ),
                ]),
              ])
            })
            let next : V = wait(() => call(response, "json", []))
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(next, "message")]),
              )
            }
            if truthy(
                fallback(v(!same(result_value.val, applied)), () => {
                  placement_dirty.val
                }),
              ) {
              return undef()
            }
            if truthy(
                fallback(
                  v(
                    !same(
                      opt(prop(next, "cut"), "parent_layout_sha256"),
                      prop(applied, "layout_sha256"),
                    ),
                  ),
                  () => {
                    v(
                      !same(
                        opt(prop(next, "cut"), "parent_geometry_sha256"),
                        prop(applied, "geometry_sha256"),
                      ),
                    )
                  },
                ),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Surface cut does not match the applied layout"),
                ]),
              )
            }
            @host.checked(() => show(next, wanted, undef())) |> ignore
            for
              option in entries(
                prop(invoke(query_node.val, [v("cut-targets")]), "children"),
              ) {
              @host.checked(() => {
                put(
                  option,
                  "selected",
                  call(instance_ids, "includes", [prop(option, "value")]),
                )
              })
              |> ignore
            }
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("status")]),
                "textContent",
                combine(
                  prop(invoke(query_node.val, [v("status")]), "textContent"),
                  v(
                    "\nCut surfaces at " +
                    string(call(prop(plane, "axis"), "toUpperCase", [])) +
                    "=" +
                    string(prop(plane, "position_mm")) +
                    " mm, keep " +
                    string(prop(plane, "keep")) +
                    ". Removed empty instances: " +
                    string(
                      fallback(
                        call(
                          call(
                            call(prop(prop(next, "cut"), "parts"), "filter", [
                              v(fn(part : V) -> V {
                                return v(
                                  same(prop(part, "status"), v("removed-empty")),
                                )
                              }),
                            ]),
                            "map",
                            [
                              v(fn(part : V) -> V {
                                return prop(part, "instance_id")
                              }),
                            ],
                          ),
                          "join",
                          [v(", ")],
                        ),
                        () => v("none"),
                      ),
                    ) +
                    ". No caps added. Save the cut recipe with originals before making further edits, and save the editable derived layout.",
                  ),
                ),
              )
            })
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("cut-restore")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(cut_recipe.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            let recipe : V = @host.checked(() => {
              invoke(copy.val, [cut_recipe.val])
            })
            wait(() => {
              commit(
                prop(recipe, "layout"),
                lookup(prop(recipe, "instance_ids"), v(0)),
                undef(),
              )
            })
            |> ignore
            for
              option in entries(
                prop(invoke(query_node.val, [v("cut-targets")]), "children"),
              ) {
              @host.checked(() => {
                put(
                  option,
                  "selected",
                  call(prop(recipe, "instance_ids"), "includes", [
                    prop(option, "value"),
                  ]),
                )
              })
              |> ignore
            }
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("cut-axis")]),
                "value",
                prop(prop(recipe, "plane"), "axis"),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("cut-position")]),
                "value",
                invoke(global_value("String"), [
                  prop(prop(recipe, "plane"), "position_mm"),
                ]),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("cut-keep")]),
                "value",
                prop(prop(recipe, "plane"), "keep"),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("status")]),
                "textContent",
                combine(
                  prop(invoke(query_node.val, [v("status")]), "textContent"),
                  v(
                    "\nOriginal sources and placements restored. Change the plane or side, then cut again. No previous source file was changed.",
                  ),
                ),
              )
            })
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("arrange-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            let applied : V = result_value.val
            let snapshot : V = @host.checked(() => {
              invoke(copy.val, [layout.val])
            })
            let wanted : V = selected.val
            let instance_ids : V = @host.checked(() => {
              call(global_value("Array"), "from", [
                prop(
                  invoke(query_node.val, [v("arrange-targets")]),
                  "selectedOptions",
                ),
                v(fn(option : V) -> V { return prop(option, "value") }),
              ])
            })
            if truthy(v(!truthy(prop(instance_ids, "length")))) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Choose at least one instance to move"),
                ]),
              )
            }
            let pivot_mm : V = @host.checked(() => {
              call(
                sequence([v("pivot-x"), v("pivot-y"), v("pivot-z")]),
                "map",
                [number_value.val],
              )
            })
            let rotation_deg : V = @host.checked(() => {
              call(
                sequence([v("arrange-rx"), v("arrange-ry"), v("arrange-rz")]),
                "map",
                [number_value.val],
              )
            })
            let translation_mm : V = @host.checked(() => {
              call(
                sequence([v("arrange-tx"), v("arrange-ty"), v("arrange-tz")]),
                "map",
                [number_value.val],
              )
            })
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/arrange"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      obj([
                        ("layout", v(snapshot)),
                        ("instance_ids", instance_ids),
                        ("pivot_mm", pivot_mm),
                        ("rotation_deg", rotation_deg),
                        ("translation_mm", translation_mm),
                      ]),
                    ]),
                  ),
                ]),
              ])
            })
            let next : V = wait(() => call(response, "json", []))
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(next, "message")]),
              )
            }
            if truthy(
                fallback(v(!same(result_value.val, applied)), () => {
                  placement_dirty.val
                }),
              ) {
              return undef()
            }
            if truthy(
                fallback(
                  v(
                    !same(
                      opt(prop(next, "arrangement"), "parent_layout_sha256"),
                      prop(applied, "layout_sha256"),
                    ),
                  ),
                  () => {
                    v(
                      !same(
                        opt(prop(next, "arrangement"), "parent_geometry_sha256"),
                        prop(applied, "geometry_sha256"),
                      ),
                    )
                  },
                ),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Arrangement move does not match the applied layout"),
                ]),
              )
            }
            @host.checked(() => show(next, wanted, undef())) |> ignore
            for
              option in entries(
                prop(invoke(query_node.val, [v("arrange-targets")]), "children"),
              ) {
              @host.checked(() => {
                put(
                  option,
                  "selected",
                  call(instance_ids, "includes", [prop(option, "value")]),
                )
              })
              |> ignore
            }
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("status")]),
                "textContent",
                combine(
                  prop(invoke(query_node.val, [v("status")]), "textContent"),
                  v(
                    "\nMoved together: " +
                    string(
                      call(
                        prop(prop(next, "arrangement"), "instance_ids"),
                        "join",
                        [v(", ")],
                      ),
                    ) +
                    ". Pivot: " +
                    string(call(pivot_mm, "join", [v(", ")])) +
                    " mm. World X/Y/Z turn: " +
                    string(call(rotation_deg, "join", [v(", ")])) +
                    " degrees; then translation: " +
                    string(call(translation_mm, "join", [v(", ")])) +
                    " mm. Save editable layout and inspection report. Each placement remains independently editable.",
                  ),
                ),
              )
            })
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("replace-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            let applied : V = result_value.val
            let snapshot : V = @host.checked(() => {
              invoke(copy.val, [layout.val])
            })
            let wanted : V = selected.val
            let instance_ids : V = @host.checked(() => {
              call(global_value("Array"), "from", [
                prop(
                  invoke(query_node.val, [v("replace-targets")]),
                  "selectedOptions",
                ),
                v(fn(option : V) -> V { return prop(option, "value") }),
              ])
            })
            if truthy(v(!truthy(prop(instance_ids, "length")))) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Choose at least one instance to replace"),
                ]),
              )
            }
            let file : V = @host.checked(() => {
              lookup(
                prop(invoke(query_node.val, [v("replace-file")]), "files"),
                v(0),
              )
            })
            if truthy(
                fallback(v(!truthy(file)), () => {
                  v(number(prop(file, "size")) > 400000.0)
                }),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v(
                    "Choose a revised OBJ, STL or PLY no larger than 400000 bytes",
                  ),
                ]),
              )
            }
            let input_format : V = @host.checked(() => {
              call(
                call(call(prop(file, "name"), "split", [v(".")]), "at", [
                  v(-1.0),
                ]),
                "toLowerCase",
                [],
              )
            })
            if truthy(
                @host.checked(() => {
                  v(
                    !truthy(
                      call(
                        sequence([v("obj"), v("stl"), v("ply")]),
                        "includes",
                        [input_format],
                      ),
                    ),
                  )
                }),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Choose an .obj, .stl or .ply replacement"),
                ]),
              )
            }
            let units : V = @host.checked(() => {
              prop(invoke(query_node.val, [v("replace-units")]), "value")
            })
            if truthy(
                @host.checked(() => {
                  v(
                    !truthy(
                      call(
                        sequence([v("mm"), v("cm"), v("m"), v("in")]),
                        "includes",
                        [units],
                      ),
                    ),
                  )
                }),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Choose the revised file source units"),
                ]),
              )
            }
            let bytes : V = make(global_value("Uint8Array"), [
              wait(() => call(file, "arrayBuffer", [])),
            ])
            if truthy(v(scalar(bytes, "length") > 400000.0)) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Replacement exceeds 400000 bytes"),
                ]),
              )
            }
            let name : V = @host.checked(() => {
              fallback(
                call(
                  call(
                    call(prop(file, "name"), "replace", [
                      make(global_value("RegExp"), [
                        v("[^a-zA-Z0-9._-]"),
                        v("g"),
                      ]),
                      v("_"),
                    ]),
                    "replace",
                    [
                      make(global_value("RegExp"), [v("^[^a-zA-Z0-9]+"), v("")]),
                      v(""),
                    ],
                  ),
                  "slice",
                  [v(0), v(80)],
                ),
                () => v("reference"),
              )
            })
            let source : V = obj([
              ("name", name),
              ("input_format", input_format),
              ("units", units),
            ])
            if truthy(v(same(input_format, v("obj")))) {
              @host.checked(() => {
                put(
                  source,
                  "text",
                  call(
                    make(global_value("TextDecoder"), [
                      v("utf-8"),
                      obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
                    ]),
                    "decode",
                    [bytes],
                  ),
                )
              })
              |> ignore
            } else {
              let mut binary : V = v("")
              for byte in entries(bytes) {
                @host.checked(() => {
                  binary = combine(
                    binary,
                    call(global_value("String"), "fromCharCode", [byte]),
                  )
                  binary
                })
                |> ignore
              }
              @host.checked(() => {
                put(
                  source,
                  "data_base64",
                  invoke(global_value("btoa"), [binary]),
                )
              })
              |> ignore
            }
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/replace-source"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      obj([
                        ("layout", v(snapshot)),
                        ("instance_ids", instance_ids),
                        ("source", source),
                      ]),
                    ]),
                  ),
                ]),
              ])
            })
            let next : V = wait(() => call(response, "json", []))
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(next, "message")]),
              )
            }
            if truthy(
                fallback(v(!same(result_value.val, applied)), () => {
                  placement_dirty.val
                }),
              ) {
              return undef()
            }
            if truthy(
                v(
                  !same(
                    opt(prop(next, "replacement"), "parent_layout_sha256"),
                    prop(applied, "layout_sha256"),
                  ),
                ),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Replacement does not match the applied layout"),
                ]),
              )
            }
            @host.checked(() => show(next, wanted, undef())) |> ignore
            @host.checked(() => {
              put(invoke(query_node.val, [v("replace-file")]), "value", v(""))
            })
            |> ignore
            @host.checked(() => {
              put(invoke(query_node.val, [v("replace-units")]), "value", v(""))
            })
            |> ignore
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("status")]),
                "textContent",
                combine(
                  prop(invoke(query_node.val, [v("status")]), "textContent"),
                  v(
                    "\nReplaced sources: " +
                    string(
                      call(
                        prop(prop(next, "replacement"), "instance_ids"),
                        "join",
                        [v(", ")],
                      ),
                    ) +
                    ". Placement recipes retained; center/ground recomputed. Save the editable layout and inspection report. Prepare new drawings/GLB and reselect measurement endpoints for this revision.",
                  ),
                ),
              )
            })
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("section-middle")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      let axis : V = call(sequence([v("x"), v("y"), v("z")]), "indexOf", [
        prop(invoke(query_node.val, [v("section-axis")]), "value"),
      ])
      put(
        invoke(query_node.val, [v("section-position")]),
        "value",
        invoke(global_value("String"), [
          v(
            number(
              combine(
                lookup(prop(prop(result_value.val, "bounds"), "min"), axis),
                lookup(prop(prop(result_value.val, "bounds"), "max"), axis),
              ),
            ) /
            2.0,
          ),
        ]),
      )
      |> ignore
      put(
        invoke(query_node.val, [v("section-status")]),
        "textContent",
        v(
          "Midpoint selected. Downloads still show the last calculated section; calculate to update.",
        ),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  for id in entries(sequence([v("section-axis"), v("section-position")])) {
    call(invoke(query_node.val, [id]), "addEventListener", [
      v("input"),
      v(fn() -> V {
        put(
          invoke(query_node.val, [v("section-status")]),
          "textContent",
          v(
            "Plane changed. Preview and downloads still show the last calculated section; calculate to update.",
          ),
        )
        |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  call(invoke(query_node.val, [v("section-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            let applied : V = result_value.val
            let snapshot : V = @host.checked(() => {
              invoke(copy.val, [layout.val])
            })
            let plane : V = @host.checked(() => {
              obj([
                (
                  "axis",
                  prop(invoke(query_node.val, [v("section-axis")]), "value"),
                ),
                (
                  "position_mm",
                  invoke(number_value.val, [v("section-position")]),
                ),
              ])
            })
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/section"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      obj([("layout", v(snapshot)), ("plane", plane)]),
                    ]),
                  ),
                ]),
              ])
            })
            let section : V = wait(() => call(response, "json", []))
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(section, "message")]),
              )
            }
            if truthy(
                fallback(v(!same(result_value.val, applied)), () => {
                  placement_dirty.val
                }),
              ) {
              return undef()
            }
            if truthy(
                fallback(
                  fallback(
                    fallback(
                      v(
                        !same(
                          prop(section, "layout_sha256"),
                          prop(applied, "layout_sha256"),
                        ),
                      ),
                      () => {
                        v(
                          !same(
                            prop(section, "geometry_sha256"),
                            prop(applied, "geometry_sha256"),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !same(
                          opt(prop(section, "plane"), "axis"),
                          prop(plane, "axis"),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      !same(
                        opt(prop(section, "plane"), "position_mm"),
                        prop(plane, "position_mm"),
                      ),
                    )
                  },
                ),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v(
                    "Section does not match the applied layout and requested plane",
                  ),
                ]),
              )
            }
            @host.checked(() => clear_section()) |> ignore
            for
              element_83299 in entries(
                sequence([
                  sequence([v("dxf"), v("application/dxf")]),
                  sequence([v("json"), v("application/json")]),
                  sequence([v("svg"), v("image/svg+xml")]),
                  sequence([v("csv"), v("text/csv")]),
                ]),
              ) {
              let group_83299 : V = element_83299
              let format : V = opt(group_83299, "0")
              let type_value : V = opt(group_83299, "1")
              let text : V = @host.checked(() => {
                if truthy(v(same(format, v("json")))) {
                  combine(
                    call(global_value("JSON"), "stringify", [
                      section,
                      absent,
                      v(2),
                    ]),
                    v("\n"),
                  )
                } else {
                  lookup(prop(section, "exports"), format)
                }
              })
              let url : V = @host.checked(() => {
                call(global_value("URL"), "createObjectURL", [
                  make(global_value("Blob"), [
                    sequence([text]),
                    obj([("type", type_value)]),
                  ]),
                ])
              })
              @host.checked(() => call(section_urls.val, "push", [url]))
              |> ignore
              let a : V = @host.checked(() => {
                call(global_value("document"), "createElement", [v("a")])
              })
              @host.checked(() => put(a, "href", url)) |> ignore
              @host.checked(() => {
                put(
                  a,
                  "download",
                  v(
                    string(prop(v(snapshot), "name")) +
                    ".section-" +
                    string(prop(plane, "axis")) +
                    "-" +
                    string(prop(plane, "position_mm")) +
                    "mm." +
                    string(format),
                  ),
                )
              })
              |> ignore
              @host.checked(() => {
                put(
                  a,
                  "textContent",
                  v(
                    "Download section " +
                    string(call(format, "toUpperCase", [])),
                  ),
                )
              })
              |> ignore
              @host.checked(() => {
                call(
                  invoke(query_node.val, [v("section-downloads")]),
                  "append",
                  [a],
                )
              })
              |> ignore
              if truthy(v(same(format, v("svg")))) {
                @host.checked(() => {
                  put(
                    invoke(query_node.val, [v("section-preview")]),
                    "src",
                    url,
                  )
                })
                |> ignore
                @host.checked(() => {
                  put(
                    invoke(query_node.val, [v("section-preview")]),
                    "hidden",
                    v(false),
                  )
                })
                |> ignore
              }
            }
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("section-status")]),
                "textContent",
                v(
                  "Calculated " +
                  string(call(prop(plane, "axis"), "toUpperCase", [])) +
                  "=" +
                  string(prop(plane, "position_mm")) +
                  " mm: " +
                  string(prop(section, "segment_count")) +
                  " segments, " +
                  string(prop(section, "point_contact_count")) +
                  " point contacts; " +
                  string(
                    prop(prop(section, "diagnostics"), "coplanar_triangles"),
                  ) +
                  " coplanar triangles omitted.\nDXF X/Y = " +
                  string(
                    call(
                      call(
                        prop(prop(section, "plane"), "projected_axes"),
                        "join",
                        [v("/")],
                      ),
                      "toUpperCase",
                      [],
                    ),
                  ) +
                  ", Z=0, units mm, original projected origin retained. " +
                  string(prop(section, "instance_count")) +
                  " instance layers.\n" +
                  string(prop(section, "qualification")) +
                  "\nSection SHA-256: " +
                  string(prop(section, "section_sha256")) +
                  "\nLayout SHA-256: " +
                  string(prop(section, "layout_sha256")),
                ),
              )
            })
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("revision-file")]), "addEventListener", [
    v("change"),
    v(clear_revision),
  ])
  |> ignore
  call(invoke(query_node.val, [v("revision-frame")]), "addEventListener", [
    v("change"),
    v(clear_revision),
  ])
  |> ignore
  call(invoke(query_node.val, [v("revision-compare")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            if truthy(
                @host.checked(() => {
                  v(
                    !truthy(
                      prop(
                        invoke(query_node.val, [v("revision-frame")]),
                        "checked",
                      ),
                    ),
                  )
                }),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v(
                    "Check that both layouts use the same intended world origin and axes",
                  ),
                ]),
              )
            }
            let file : V = @host.checked(() => {
              lookup(
                prop(invoke(query_node.val, [v("revision-file")]), "files"),
                v(0),
              )
            })
            if truthy(
                fallback(v(!truthy(file)), () => {
                  v(number(prop(file, "size")) > 3000000.0)
                }),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v(
                    "Choose a saved editable layout no larger than 3000000 bytes",
                  ),
                ]),
              )
            }
            let applied : V = result_value.val
            let after : V = @host.checked(() => invoke(copy.val, [layout.val]))
            let generation : V = revision_generation.val
            let before : V = {
              let contents = wait(() => call(file, "text", []))
              @host.checked(() => {
                call(global_value("JSON"), "parse", [contents])
              })
            }
            let original_response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/compose"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [before])),
                ]),
              ])
            })
            let original : V = wait(() => call(original_response, "json", []))
            if truthy(v(!truthy(prop(original_response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(original, "message")]),
              )
            }
            if truthy(
                fallback(
                  fallback(v(!same(result_value.val, applied)), () => {
                    placement_dirty.val
                  }),
                  () => v(!same(revision_generation.val, generation)),
                ),
              ) {
              return undef()
            }
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/compare-revisions"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      obj([
                        ("before", before),
                        ("after", after),
                        ("same_world_frame", v(true)),
                      ]),
                    ]),
                  ),
                ]),
              ])
            })
            let comparison : V = wait(() => call(response, "json", []))
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(comparison, "message")]),
              )
            }
            if truthy(
                fallback(
                  fallback(v(!same(result_value.val, applied)), () => {
                    placement_dirty.val
                  }),
                  () => v(!same(revision_generation.val, generation)),
                ),
              ) {
              return undef()
            }
            if truthy(
                fallback(
                  fallback(
                    fallback(
                      fallback(
                        fallback(
                          v(
                            !same(
                              prop(comparison, "contract_id"),
                              v("moonmold.reference-revision-comparison.v1"),
                            ),
                          ),
                          () => {
                            v(
                              !same(
                                prop(comparison, "same_world_frame_declared"),
                                v(true),
                              ),
                            )
                          },
                        ),
                        () => {
                          v(
                            !same(
                              opt(prop(comparison, "before"), "layout_sha256"),
                              prop(original, "layout_sha256"),
                            ),
                          )
                        },
                      ),
                      () => {
                        v(
                          !same(
                            opt(prop(comparison, "before"), "geometry_sha256"),
                            prop(original, "geometry_sha256"),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !same(
                          opt(prop(comparison, "after"), "layout_sha256"),
                          prop(applied, "layout_sha256"),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      !same(
                        opt(prop(comparison, "after"), "geometry_sha256"),
                        prop(applied, "geometry_sha256"),
                      ),
                    )
                  },
                ),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Comparison does not match the requested layout revisions"),
                ]),
              )
            }
            let group_86388 : V = comparison
            let exports : V = prop(group_86388, "exports")
            let report : V = without(group_86388, ["exports"])
            @host.checked(() => clear_revision()) |> ignore
            for
              element_86457 in entries(
                sequence([
                  sequence([
                    prop(exports, "svg"),
                    v("image/svg+xml"),
                    v("revision.svg"),
                    v("Download revision overlay"),
                  ]),
                  sequence([
                    combine(
                      call(global_value("JSON"), "stringify", [
                        report,
                        absent,
                        v(2),
                      ]),
                      v("\n"),
                    ),
                    v("application/json"),
                    v("revision.json"),
                    v("Download exact revision report"),
                  ]),
                ]),
              ) {
              let group_86457 : V = element_86457
              let contents : V = opt(group_86457, "0")
              let type_value : V = opt(group_86457, "1")
              let suffix : V = opt(group_86457, "2")
              let label : V = opt(group_86457, "3")
              let url : V = @host.checked(() => {
                call(global_value("URL"), "createObjectURL", [
                  make(global_value("Blob"), [
                    sequence([contents]),
                    obj([("type", type_value)]),
                  ]),
                ])
              })
              @host.checked(() => call(revision_urls.val, "push", [url]))
              |> ignore
              let a : V = @host.checked(() => {
                call(global_value("document"), "createElement", [v("a")])
              })
              @host.checked(() => put(a, "href", url)) |> ignore
              @host.checked(() => {
                put(
                  a,
                  "download",
                  v(string(prop(after, "name")) + "." + string(suffix)),
                )
              })
              |> ignore
              @host.checked(() => put(a, "textContent", label)) |> ignore
              @host.checked(() => {
                call(
                  invoke(query_node.val, [v("revision-download")]),
                  "append",
                  [
                    a,
                    call(global_value("document"), "createTextNode", [v(" ")]),
                  ],
                )
              })
              |> ignore
              if truthy(v(same(type_value, v("image/svg+xml")))) {
                @host.checked(() => {
                  put(
                    invoke(query_node.val, [v("revision-preview")]),
                    "src",
                    url,
                  )
                })
                |> ignore
                @host.checked(() => {
                  put(
                    invoke(query_node.val, [v("revision-preview")]),
                    "hidden",
                    v(false),
                  )
                })
                |> ignore
              }
            }
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("revision-status")]),
                "textContent",
                combine(
                  combine(
                    v(
                      "Added " +
                      string(prop(prop(report, "summary"), "added")) +
                      "; removed " +
                      string(prop(prop(report, "summary"), "removed")) +
                      "; changed " +
                      string(prop(prop(report, "summary"), "changed")) +
                      "; unchanged " +
                      string(prop(prop(report, "summary"), "unchanged")) +
                      ".\n",
                    ),
                    call(
                      call(prop(report, "changes"), "map", [
                        v(fn(item : V) -> V {
                          return v(
                            string(prop(item, "id")) +
                            ": " +
                            string(prop(item, "status")) +
                            string(
                              if truthy(
                                  prop(prop(item, "changed_fields"), "length"),
                                ) {
                                combine(
                                  combine(
                                    v(" ("),
                                    call(prop(item, "changed_fields"), "join", [
                                      v(", "),
                                    ]),
                                  ),
                                  v(")"),
                                )
                              } else {
                                v("")
                              },
                            ),
                          )
                        }),
                      ]),
                      "join",
                      [v("\n")],
                    ),
                  ),
                  v(
                    "\nName changed: " +
                    string(prop(report, "name_changed")) +
                    "; list/order changed: " +
                    string(prop(report, "instance_order_changed")) +
                    ".\nComparison SHA-256: " +
                    string(prop(report, "comparison_sha256")) +
                    "\nSave both editable layouts with this observation.",
                  ),
                ),
              )
            })
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("drawing-export")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            let applied : V = result_value.val
            let snapshot : V = @host.checked(() => {
              invoke(copy.val, [layout.val])
            })
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/drawing"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [v(snapshot)]),
                  ),
                ]),
              ])
            })
            let drawing : V = wait(() => call(response, "json", []))
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(drawing, "message")]),
              )
            }
            if truthy(
                fallback(v(!same(result_value.val, applied)), () => {
                  placement_dirty.val
                }),
              ) {
              return undef()
            }
            if truthy(
                fallback(
                  v(
                    !same(
                      prop(drawing, "layout_sha256"),
                      prop(applied, "layout_sha256"),
                    ),
                  ),
                  () => {
                    v(
                      !same(
                        prop(drawing, "geometry_sha256"),
                        prop(applied, "geometry_sha256"),
                      ),
                    )
                  },
                ),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Drawing does not match the applied layout"),
                ]),
              )
            }
            let group_88271 : V = drawing
            let exports : V = prop(group_88271, "exports")
            let report : V = without(group_88271, ["exports"])
            @host.checked(() => clear_drawing()) |> ignore
            for
              element_88336 in entries(
                sequence([
                  sequence([
                    prop(exports, "svg"),
                    v("image/svg+xml"),
                    v("drawing.svg"),
                    v("Download SVG drawing"),
                  ]),
                  sequence([
                    combine(
                      call(global_value("JSON"), "stringify", [
                        report,
                        absent,
                        v(2),
                      ]),
                      v("\n"),
                    ),
                    v("application/json"),
                    v("drawing.json"),
                    v("Drawing report"),
                  ]),
                ]),
              ) {
              let group_88336 : V = element_88336
              let contents : V = opt(group_88336, "0")
              let type_value : V = opt(group_88336, "1")
              let suffix : V = opt(group_88336, "2")
              let label : V = opt(group_88336, "3")
              let url : V = @host.checked(() => {
                call(global_value("URL"), "createObjectURL", [
                  make(global_value("Blob"), [
                    sequence([contents]),
                    obj([("type", type_value)]),
                  ]),
                ])
              })
              @host.checked(() => call(drawing_urls.val, "push", [url]))
              |> ignore
              let a : V = @host.checked(() => {
                call(global_value("document"), "createElement", [v("a")])
              })
              @host.checked(() => put(a, "href", url)) |> ignore
              @host.checked(() => {
                put(
                  a,
                  "download",
                  v(string(prop(v(snapshot), "name")) + "." + string(suffix)),
                )
              })
              |> ignore
              @host.checked(() => put(a, "textContent", label)) |> ignore
              @host.checked(() => {
                call(
                  invoke(query_node.val, [v("drawing-download")]),
                  "append",
                  [
                    a,
                    call(global_value("document"), "createTextNode", [v(" ")]),
                  ],
                )
              })
              |> ignore
            }
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("glb-export")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            let applied : V = result_value.val
            let snapshot : V = @host.checked(() => {
              invoke(copy.val, [layout.val])
            })
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/glb"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [v(snapshot)]),
                  ),
                ]),
              ])
            })
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [
                  prop(wait(() => call(response, "json", [])), "message"),
                ]),
              )
            }
            let bytes : V = wait(() => call(response, "arrayBuffer", []))
            if truthy(v(!same(result_value.val, applied))) {
              return undef()
            }
            if truthy(glb_url.val) {
              @host.checked(() => {
                call(global_value("URL"), "revokeObjectURL", [glb_url.val])
              })
              |> ignore
            }
            @host.checked(() => {
              glb_url.val = call(global_value("URL"), "createObjectURL", [
                make(global_value("Blob"), [
                  sequence([bytes]),
                  obj([("type", v("model/gltf-binary"))]),
                ]),
              ])
              glb_url.val
            })
            |> ignore
            let a : V = @host.checked(() => {
              call(global_value("document"), "createElement", [v("a")])
            })
            @host.checked(() => put(a, "href", glb_url.val)) |> ignore
            @host.checked(() => {
              put(a, "download", v(string(prop(v(snapshot), "name")) + ".glb"))
            })
            |> ignore
            @host.checked(() => put(a, "textContent", v("Download GLB")))
            |> ignore
            @host.checked(() => {
              call(
                invoke(query_node.val, [v("glb-download")]),
                "replaceChildren",
                [],
              )
            })
            |> ignore
            @host.checked(() => {
              call(invoke(query_node.val, [v("glb-download")]), "append", [a])
            })
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("glb-import-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      return action(
        v(fn() -> V {
          promise(() => {
            let file : V = @host.checked(() => {
              lookup(
                prop(invoke(query_node.val, [v("glb-file")]), "files"),
                v(0),
              )
            })
            if truthy(
                @host.checked(() => {
                  fallback(
                    fallback(v(!truthy(file)), () => {
                      v(number(prop(file, "size")) > 400000.0)
                    }),
                    () => {
                      v(
                        !truthy(
                          call(
                            call(prop(file, "name"), "toLowerCase", []),
                            "endsWith",
                            [v(".glb")],
                          ),
                        ),
                      )
                    },
                  )
                }),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Choose a GLB file no larger than 400000 bytes"),
                ]),
              )
            }
            let mut binary : V = v("")
            for
              byte in entries(
                make(global_value("Uint8Array"), [
                  wait(() => call(file, "arrayBuffer", [])),
                ]),
              ) {
              @host.checked(() => {
                binary = combine(
                  binary,
                  call(global_value("String"), "fromCharCode", [byte]),
                )
                binary
              })
              |> ignore
            }
            let name : V = @host.checked(() => {
              fallback(
                call(
                  call(
                    call(prop(file, "name"), "replace", [
                      make(global_value("RegExp"), [
                        v("[^a-zA-Z0-9._-]"),
                        v("g"),
                      ]),
                      v("_"),
                    ]),
                    "replace",
                    [
                      make(global_value("RegExp"), [v("^[^a-zA-Z0-9]+"), v("")]),
                      v(""),
                    ],
                  ),
                  "slice",
                  [v(0), v(80)],
                ),
                () => v("glb-scene"),
              )
            })
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/import-glb"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  (
                    "body",
                    call(global_value("JSON"), "stringify", [
                      obj([
                        ("name", name),
                        ("data_base64", invoke(global_value("btoa"), [binary])),
                      ]),
                    ]),
                  ),
                ]),
              ])
            })
            let imported : V = wait(() => call(response, "json", []))
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(imported, "message")]),
              )
            }
            let candidate : V = @host.checked(() => {
              invoke(copy.val, [layout.val])
            })
            let ids : V = @host.checked(() => {
              make(global_value("Set"), [
                call(prop(candidate, "instances"), "map", [
                  v(fn(item : V) -> V { return prop(item, "id") }),
                ]),
              ])
            })
            for item in entries(prop(prop(imported, "layout"), "instances")) {
              let base : V = prop(item, "id")
              let mut id : V = base
              let mut suffix : V = v(2)
              while truthy(call(ids, "has", [id])) {
                @host.checked(() => {
                  id = combine(
                    combine(call(base, "slice", [v(0), v(70)]), v("-")),
                    {
                      let prior = suffix
                      ({
                        suffix = combine(suffix, v(1))
                        suffix
                      })
                      |> ignore
                      prior
                    },
                  )
                  id
                })
                |> ignore
              }
              @host.checked(() => call(ids, "add", [id])) |> ignore
              @host.checked(() => {
                call(prop(candidate, "instances"), "push", [
                  merge([obj([]), item, obj([("id", id)])]),
                ])
              })
              |> ignore
            }
            wait(() => {
              commit(
                candidate,
                prop(call(prop(candidate, "instances"), "at", [v(-1.0)]), "id"),
                undef(),
              )
            })
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("add-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      return action(
        v(fn() -> V {
          promise(() => {
            let id : V = @host.checked(() => next_id_value())
            let source : V = wait(() => {
              source_from_file(
                lookup(
                  prop(invoke(query_node.val, [v("mesh-file")]), "files"),
                  v(0),
                ),
              )
            })
            let candidate : V = @host.checked(() => {
              invoke(copy.val, [layout.val])
            })
            @host.checked(() => {
              call(prop(candidate, "instances"), "push", [
                obj([("id", id), ("source", source), ("transform", obj([]))]),
              ])
            })
            |> ignore
            wait(() => commit(candidate, id, undef())) |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("load-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      return action(
        v(fn() -> V {
          promise(() => {
            let input : V = @host.checked(() => {
              invoke(query_node.val, [v("layout-file")])
            })
            let file : V = lookup(prop(input, "files"), v(0))
            if truthy(
                @host.checked(() => {
                  call(
                    make(global_value("RegExp"), [v("\\.blend\\d*$"), v("i")]),
                    "test",
                    [coalesce(opt(file, "name"), () => v(""))],
                  )
                }),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  if truthy(
                      optional_method(
                        opt(
                          prop(global_value("globalThis"), "navigator"),
                          "language",
                        ),
                        "startsWith",
                        [v("zh")],
                      ),
                    ) {
                    v(
                      "不支持 .blend 文件。请选择原生场景或建筑方案 JSON。",
                    )
                  } else {
                    v(
                      ".blend projects are unsupported. Choose a native scene or building plan JSON",
                    )
                  },
                ]),
              )
            }
            if truthy(
                fallback(v(!truthy(file)), () => {
                  v(number(prop(file, "size")) > 48000000.0)
                }),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Choose a design JSON or STEP file up to 48 MB"),
                ]),
              )
            }
            let text : V = if truthy(prop(input, "openDesign")) {
              let bytes = wait(() => call(file, "arrayBuffer", []))
              @host.checked(() => {
                call(
                  make(global_value("TextDecoder"), [
                    v("utf-8"),
                    obj([("fatal", v(true)), ("ignoreBOM", v(true))]),
                  ]),
                  "decode",
                  [bytes],
                )
              })
            } else {
              wait(() => call(file, "text", []))
            }
            let document : V = @host.checked(() => {
              if truthy(prop(input, "openDesign")) && @host.step_file(text) {
                return obj([])
              }
              call(global_value("JSON"), "parse", [
                call(text, "replace", [
                  make(global_value("RegExp"), [v("^\\uFEFF"), v("")]),
                  v(""),
                ]),
              ])
            })
            if truthy(
                {
                  let condition = prop(input, "openDesign")
                  if truthy(condition) {
                    wait(() => call(input, "openDesign", [document, text]))
                  } else {
                    condition
                  }
                },
              ) {
              @host.checked(() => put(input, "value", v(""))) |> ignore
              return undef()
            }
            if truthy(v(number(prop(file, "size")) > 3100000.0)) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Choose layout or recipe JSON no larger than 3100000 bytes"),
                ]),
              )
            }
            if truthy(
                v(
                  same(
                    prop(document, "contract_id"),
                    v("moonmold.reference-layout-cut.v1"),
                  ),
                ),
              ) {
              let response : V = wait(() => {
                invoke(global_value("fetch"), [
                  v("/api/reference-layout/cut"),
                  obj([
                    ("method", v("POST")),
                    ("headers", obj([("Content-Type", v("application/json"))])),
                    (
                      "body",
                      call(global_value("JSON"), "stringify", [document]),
                    ),
                  ]),
                ])
              })
              let next : V = wait(() => call(response, "json", []))
              if truthy(v(!truthy(prop(response, "ok")))) {
                return @host.reject(
                  invoke(global_value("Error"), [prop(next, "message")]),
                )
              }
              @host.checked(() => show(next, v(""), v(false))) |> ignore
              @host.checked(() => {
                put(
                  invoke(query_node.val, [v("cut-axis")]),
                  "value",
                  prop(prop(prop(next, "cut"), "plane"), "axis"),
                )
              })
              |> ignore
              @host.checked(() => {
                put(
                  invoke(query_node.val, [v("cut-position")]),
                  "value",
                  invoke(global_value("String"), [
                    prop(prop(prop(next, "cut"), "plane"), "position_mm"),
                  ]),
                )
              })
              |> ignore
              @host.checked(() => {
                put(
                  invoke(query_node.val, [v("cut-keep")]),
                  "value",
                  prop(prop(prop(next, "cut"), "plane"), "keep"),
                )
              })
              |> ignore
              @host.checked(() => {
                put(
                  invoke(query_node.val, [v("status")]),
                  "textContent",
                  combine(
                    prop(invoke(query_node.val, [v("status")]), "textContent"),
                    v(
                      "\nCut recipe reopened from its embedded originals. Restore originals to revise the plane, or save the derived layout for placement edits. No caps added.",
                    ),
                  ),
                )
              })
              |> ignore
            } else if truthy(
                v(
                  same(
                    prop(document, "contract_id"),
                    v("moonmold.reference-island-split.v1"),
                  ),
                ),
              ) {
              let response : V = wait(() => {
                invoke(global_value("fetch"), [
                  v("/api/reference-layout/split-islands"),
                  obj([
                    ("method", v("POST")),
                    ("headers", obj([("Content-Type", v("application/json"))])),
                    (
                      "body",
                      call(global_value("JSON"), "stringify", [document]),
                    ),
                  ]),
                ])
              })
              let next : V = wait(() => call(response, "json", []))
              if truthy(v(!truthy(prop(response, "ok")))) {
                return @host.reject(
                  invoke(global_value("Error"), [prop(next, "message")]),
                )
              }
              @host.checked(() => {
                show(
                  next,
                  prop(
                    lookup(prop(prop(next, "island_split"), "components"), v(0)),
                    "instance_id",
                  ),
                  v(false),
                )
              })
              |> ignore
              @host.checked(() => {
                put(
                  invoke(query_node.val, [v("status")]),
                  "textContent",
                  combine(
                    prop(invoke(query_node.val, [v("status")]), "textContent"),
                    v(
                      "\nIsland recipe reopened from its embedded originals. Save the editable derivative for placement edits, or restore the pre-split layout.",
                    ),
                  ),
                )
              })
              |> ignore
            } else {
              wait(() => commit(document, v(""), v(false))) |> ignore
            }
            @host.checked(() => reset_history()) |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("edit-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      return action(
        v(fn() -> V {
          promise(() => {
            let candidate : V = @host.checked(() => {
              invoke(copy.val, [layout.val])
            })
            let item : V = @host.checked(() => {
              call(prop(candidate, "instances"), "find", [
                v(fn(item : V) -> V {
                  return v(same(prop(item, "id"), selected.val))
                }),
              ])
            })
            if truthy(v(!truthy(item))) {
              return undef()
            }
            @host.checked(() => {
              put(
                candidate,
                "name",
                prop(invoke(query_node.val, [v("layout-name")]), "value"),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                item,
                "id",
                prop(invoke(query_node.val, [v("instance-id")]), "value"),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                item,
                "transform",
                obj([
                  ("scale", invoke(number_value.val, [v("scale")])),
                  (
                    "rotation_deg",
                    call(sequence([v("rx"), v("ry"), v("rz")]), "map", [
                      number_value.val,
                    ]),
                  ),
                  (
                    "translation_mm",
                    call(sequence([v("tx"), v("ty"), v("tz")]), "map", [
                      number_value.val,
                    ]),
                  ),
                  (
                    "center_and_ground",
                    prop(invoke(query_node.val, [v("ground")]), "checked"),
                  ),
                ]),
              )
            })
            |> ignore
            wait(() => commit(candidate, prop(item, "id"), undef())) |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("selected")]), "addEventListener", [
    v("change"),
    v(fn() -> V {
      if truthy(busy.val) {
        return undef()
      }
      ({
        selected.val = prop(invoke(query_node.val, [v("selected")]), "value")
        selected.val
      })
      |> ignore
      select_part() |> ignore
      lock(v(false)) |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("path-instance")]), "addEventListener", [
    v("change"),
    v(fn() -> V {
      let part : V = optional_method(opt(result_value.val, "parts"), "find", [
        v(fn(part : V) -> V {
          return v(
            same(
              prop(part, "id"),
              prop(invoke(query_node.val, [v("path-instance")]), "value"),
            ),
          )
        }),
      ])
      put(invoke(query_node.val, [v("path-vertex")]), "value", v("")) |> ignore
      if truthy(part) {
        put(
          invoke(query_node.val, [v("path-vertex")]),
          "max",
          invoke(global_value("String"), [
            v(scalar(prop(part, "vertex_range"), "count") - 1.0),
          ]),
        )
        |> ignore
      }
      clear_path(
        v(
          "Next vertex changed. Append it to change the ordered path, then measure.",
        ),
        undef(),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("path-vertex")]), "addEventListener", [
    v("input"),
    v(fn() -> V {
      return clear_path(
        v(
          "Next vertex changed. Append it to change the ordered path, then measure.",
        ),
        undef(),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("path-closed")]), "addEventListener", [
    v("change"),
    v(fn() -> V {
      return clear_path(
        v("Closure changed. Measure the ordered path again."),
        undef(),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("path-add")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      let value : V = prop(invoke(query_node.val, [v("path-vertex")]), "value")
      let choice : V = obj([
        (
          "instance_id",
          prop(invoke(query_node.val, [v("path-instance")]), "value"),
        ),
        ("vertex_index", invoke(global_value("Number"), [value])),
      ])
      if truthy(
          fallback(
            v(
              !truthy(
                call(
                  make(global_value("RegExp"), [v("^(0|[1-9][0-9]*)$"), v("")]),
                  "test",
                  [value],
                ),
              ),
            ),
            () => v(!truthy(path_endpoint(choice, undef()))),
          ),
        ) {
        clear_path(
          v("Choose an existing instance and valid zero-based local vertex."),
          undef(),
        )
        |> ignore
        return undef()
      }
      if truthy(v(scalar(path_choices.val, "length") >= 64.0)) {
        clear_path(v("The ordered path is limited to 64 vertices."), undef())
        |> ignore
        return undef()
      }
      call(path_choices.val, "push", [choice]) |> ignore
      clear_path(
        v("Vertex appended in order. Measure when the path is ready."),
        undef(),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("path-remove")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      call(path_choices.val, "pop", []) |> ignore
      clear_path(v("Last vertex removed. Measure the revised path."), undef())
      |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("path-clear")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(busy.val) {
        return undef()
      }
      clear_path(v("Ordered path cleared."), v(true)) |> ignore
      undef()
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("path-open")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            @host.checked(() => {
              clear_path(v("Reading saved path choices…"), undef())
            })
            |> ignore
            let revision : V = path_revision.val
            let applied : V = result_value.val
            let attempted = wrap_async(() => {
              let file : V = @host.checked(() => {
                lookup(
                  prop(invoke(query_node.val, [v("path-file")]), "files"),
                  v(0),
                )
              })
              if truthy(
                  fallback(v(!truthy(file)), () => {
                    v(
                      number(prop(file, "size")) >
                      number(k_path_max_observation_bytes.val),
                    )
                  }),
                ) {
                return @host.reject(
                  invoke(global_value("Error"), [
                    v(
                      "Choose a path observation JSON no larger than 1000000 bytes",
                    ),
                  ]),
                )
              }
              let report : V = {
                let contents = wait(() => call(file, "text", []))
                @host.checked(() => {
                  call(global_value("JSON"), "parse", [contents])
                })
              }
              if truthy(
                  fallback(
                    fallback(v(!same(revision, path_revision.val)), () => {
                      v(!same(result_value.val, applied))
                    }),
                    () => placement_dirty.val,
                  ),
                ) {
                return undef()
              }
              if truthy(
                  @host.checked(() => {
                    fallback(
                      fallback(
                        fallback(
                          v(
                            !truthy(
                              call(global_value("Array"), "isArray", [
                                opt(report, "endpoints"),
                              ]),
                            ),
                          ),
                          () => {
                            v(scalar(prop(report, "endpoints"), "length") < 2.0)
                          },
                        ),
                        () => {
                          v(scalar(prop(report, "endpoints"), "length") > 64.0)
                        },
                      ),
                      () => {
                        v(
                          !same(
                            v(type_name(prop(report, "closed"))),
                            v("boolean"),
                          ),
                        )
                      },
                    )
                  }),
                ) {
                return @host.reject(
                  invoke(global_value("Error"), [
                    v("Invalid saved path observation"),
                  ]),
                )
              }
              let choices : V = @host.checked(() => {
                call(prop(report, "endpoints"), "map", [
                  v(fn(endpoint : V) -> V {
                    return obj([
                      ("instance_id", opt(endpoint, "instance_id")),
                      ("vertex_index", opt(endpoint, "vertex_index")),
                    ])
                  }),
                ])
              })
              if truthy(
                  v(
                    !truthy(
                      matches_path_report(
                        report,
                        applied,
                        choices,
                        prop(report, "closed"),
                      ),
                    ),
                  ),
                ) {
                return @host.reject(
                  invoke(global_value("Error"), [
                    v(
                      "Saved path does not match the current exact layout and geometry",
                    ),
                  ]),
                )
              }
              @host.checked(() => {
                path_choices.val = choices
                path_choices.val
              })
              |> ignore
              @host.checked(() => {
                put(
                  invoke(query_node.val, [v("path-closed")]),
                  "checked",
                  prop(report, "closed"),
                )
              })
              |> ignore
              @host.checked(() => {
                clear_path(
                  v(
                    "Matching ordered choices reopened. Measure again to produce a fresh observation.",
                  ),
                  undef(),
                )
              })
              |> ignore
              fallthrough
            })
            match attempted {
              Ok(value) => if !same(value, fallthrough) { return value }
              Err(thrown) => {
                let error_value = thrown
                if truthy(v(same(revision, path_revision.val))) {
                  @host.checked(() => {
                    clear_path(
                      v(
                        "Path reopen unavailable: " +
                        string(prop(error_value, "message")),
                      ),
                      undef(),
                    )
                  })
                  |> ignore
                }
              }
            }
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("path-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            @host.checked(() => {
              clear_path(
                v(
                  "Measuring ordered straight segments in the applied layout…",
                ),
                undef(),
              )
            })
            |> ignore
            let revision : V = path_revision.val
            let applied : V = result_value.val
            let choices : V = @host.checked(() => {
              invoke(copy.val, [path_choices.val])
            })
            let closed : V = @host.checked(() => {
              prop(invoke(query_node.val, [v("path-closed")]), "checked")
            })
            @host.checked(() => {
              path_pending.val = v(true)
              path_pending.val
            })
            |> ignore
            let attempted = wrap_async(() => {
              if truthy(
                  fallback(v(scalar(choices, "length") < 2.0), () => {
                    v(scalar(choices, "length") > 64.0)
                  }),
                ) {
                return @host.reject(
                  invoke(global_value("Error"), [
                    v("Append 2 through 64 ordered vertices"),
                  ]),
                )
              }
              let request : V = @host.checked(() => {
                obj([
                  ("layout", invoke(copy.val, [layout.val])),
                  ("endpoints", choices),
                  ("closed", closed),
                  ("expected_layout_sha256", prop(applied, "layout_sha256")),
                  ("expected_geometry_sha256", prop(applied, "geometry_sha256")),
                ])
              })
              let response : V = wait(() => {
                invoke(global_value("fetch"), [
                  v("/api/reference-layout/path"),
                  obj([
                    ("method", v("POST")),
                    ("headers", obj([("Content-Type", v("application/json"))])),
                    ("body", call(global_value("JSON"), "stringify", [request])),
                  ]),
                ])
              })
              let report : V = wait(() => call(response, "json", []))
              if truthy(
                  fallback(
                    fallback(v(!same(revision, path_revision.val)), () => {
                      v(!same(result_value.val, applied))
                    }),
                    () => placement_dirty.val,
                  ),
                ) {
                return undef()
              }
              if truthy(v(!truthy(prop(response, "ok")))) {
                return @host.reject(
                  invoke(global_value("Error"), [prop(report, "message")]),
                )
              }
              if truthy(
                  v(
                    !truthy(
                      matches_path_report(report, applied, choices, closed),
                    ),
                  ),
                ) {
                return @host.reject(
                  invoke(global_value("Error"), [
                    v(
                      "Path result does not match the current ordered choices and exact layout",
                    ),
                  ]),
                )
              }
              let observation : V = @host.checked(() => {
                make(global_value("Blob"), [
                  sequence([
                    combine(
                      call(global_value("JSON"), "stringify", [
                        report,
                        absent,
                        v(2),
                      ]),
                      v("\n"),
                    ),
                  ]),
                  obj([("type", v("application/json"))]),
                ])
              })
              if truthy(
                  v(
                    number(prop(observation, "size")) >
                    number(k_path_max_observation_bytes.val),
                  ),
                ) {
                return @host.reject(
                  invoke(global_value("Error"), [
                    v(
                      "Path observation exceeds 1000000 bytes; reduce ordered endpoints or selected parts",
                    ),
                  ]),
                )
              }
              @host.checked(() => {
                path_report.val = report
                path_report.val
              })
              |> ignore
              @host.checked(() => {
                put(
                  invoke(query_node.val, [v("path-status")]),
                  "textContent",
                  combine(
                    combine(
                      v(
                        string(
                          if truthy(prop(report, "closed")) {
                            v("Closed")
                          } else {
                            v("Open")
                          },
                        ) +
                        " ordered path: " +
                        string(prop(report, "segment_count")) +
                        " segments; total " +
                        string(prop(report, "total_length_mm")) +
                        " mm\n",
                      ),
                      call(
                        call(prop(report, "segments"), "map", [
                          v(fn(segment : V) -> V {
                            return v(
                              string(combine(prop(segment, "index"), v(1))) +
                              ". Point " +
                              string(
                                combine(
                                  prop(segment, "from_endpoint_index"),
                                  v(1),
                                ),
                              ) +
                              " → " +
                              string(
                                combine(
                                  prop(segment, "to_endpoint_index"),
                                  v(1),
                                ),
                              ) +
                              string(
                                if truthy(prop(segment, "closing")) {
                                  v(" (closing)")
                                } else {
                                  v("")
                                },
                              ) +
                              ": " +
                              string(prop(segment, "length_mm")) +
                              " mm; cumulative " +
                              string(prop(segment, "cumulative_length_mm")) +
                              " mm",
                            )
                          }),
                        ]),
                        "join",
                        [v("\n")],
                      ),
                    ),
                    v(
                      "\n" +
                      string(prop(report, "qualification")) +
                      "\nLayout SHA-256: " +
                      string(prop(report, "layout_sha256")) +
                      "\nGeometry SHA-256: " +
                      string(prop(report, "geometry_sha256")),
                    ),
                  ),
                )
              })
              |> ignore
              @host.checked(() => {
                path_url.val = call(global_value("URL"), "createObjectURL", [
                  observation,
                ])
                path_url.val
              })
              |> ignore
              let link : V = @host.checked(() => {
                call(global_value("document"), "createElement", [v("a")])
              })
              @host.checked(() => put(link, "href", path_url.val)) |> ignore
              @host.checked(() => {
                put(
                  link,
                  "download",
                  v(string(prop(layout.val, "name")) + ".path.json"),
                )
              })
              |> ignore
              @host.checked(() => {
                put(link, "textContent", v("Download ordered path observation"))
              })
              |> ignore
              @host.checked(() => {
                call(invoke(query_node.val, [v("path-download")]), "append", [
                  link,
                ])
              })
              |> ignore
              @host.checked(() => render()) |> ignore
              fallthrough
            })
            let recovered = wrap_async(() => {
              match attempted {
                Ok(value) => if !same(value, fallthrough) { return value }
                Err(thrown) => {
                  let error_value = thrown
                  if truthy(v(same(revision, path_revision.val))) {
                    @host.checked(() => {
                      clear_path(
                        v(
                          "Path unavailable: " +
                          string(prop(error_value, "message")),
                        ),
                        undef(),
                      )
                    })
                    |> ignore
                  }
                }
              }
              @host.fallthrough
            })
            @host.checked(() => {
              path_pending.val = v(false)
              path_pending.val
            })
            |> ignore
            match recovered {
              Ok(value) =>
                if !@host.same(value, @host.fallthrough) {
                  return value
                }
              Err(reason) => return @host.reject(reason)
            }

            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("angle-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            @host.checked(() => {
              clear_angle(
                v("Measuring angle at B in the current applied layout…"),
                undef(),
              )
            })
            |> ignore
            let revision : V = angle_revision.val
            let applied : V = result_value.val
            let attempted = wrap_async(() => {
              let choices : V = @host.checked(() => {
                call(sequence([v("a"), v("b"), v("c")]), "map", [
                  v(angle_endpoint),
                ])
              })
              if truthy(
                  @host.checked(() => {
                    call(choices, "some", [
                      v(fn(choice : V) -> V { return v(!truthy(choice)) }),
                    ])
                  }),
                ) {
                return @host.reject(
                  invoke(global_value("Error"), [
                    v(
                      "Choose an existing instance and zero-based local vertex for A, B and C",
                    ),
                  ]),
                )
              }
              let endpoint : V = v(fn(choice : V) -> V {
                return obj([
                  ("instance_id", prop(choice, "instance_id")),
                  ("vertex_index", prop(choice, "vertex_index")),
                ])
              })
              let request : V = @host.checked(() => {
                obj([
                  ("layout", invoke(copy.val, [layout.val])),
                  ("endpoint_a", invoke(endpoint, [lookup(choices, v(0))])),
                  ("vertex_b", invoke(endpoint, [lookup(choices, v(1))])),
                  ("endpoint_c", invoke(endpoint, [lookup(choices, v(2))])),
                  ("expected_layout_sha256", prop(applied, "layout_sha256")),
                  ("expected_geometry_sha256", prop(applied, "geometry_sha256")),
                ])
              })
              let response : V = wait(() => {
                invoke(global_value("fetch"), [
                  v("/api/reference-layout/angle"),
                  obj([
                    ("method", v("POST")),
                    ("headers", obj([("Content-Type", v("application/json"))])),
                    ("body", call(global_value("JSON"), "stringify", [request])),
                  ]),
                ])
              })
              let report : V = wait(() => call(response, "json", []))
              if truthy(
                  fallback(
                    fallback(v(!same(revision, angle_revision.val)), () => {
                      v(!same(result_value.val, applied))
                    }),
                    () => placement_dirty.val,
                  ),
                ) {
                return undef()
              }
              if truthy(v(!truthy(prop(response, "ok")))) {
                return @host.reject(
                  invoke(global_value("Error"), [prop(report, "message")]),
                )
              }
              if truthy(
                  @host.checked(() => {
                    fallback(
                      fallback(
                        fallback(
                          fallback(
                            fallback(
                              fallback(
                                v(
                                  !same(
                                    prop(report, "contract_id"),
                                    v("moonmold.reference-vertex-angle.v1"),
                                  ),
                                ),
                                () => {
                                  v(
                                    !same(
                                      prop(report, "layout_sha256"),
                                      prop(applied, "layout_sha256"),
                                    ),
                                  )
                                },
                              ),
                              () => {
                                v(
                                  !same(
                                    prop(report, "geometry_sha256"),
                                    prop(applied, "geometry_sha256"),
                                  ),
                                )
                              },
                            ),
                            () => {
                              v(
                                !truthy(
                                  call(global_value("Number"), "isFinite", [
                                    prop(report, "angle_abc_degrees"),
                                  ]),
                                ),
                              )
                            },
                          ),
                          () => {
                            v(number(prop(report, "angle_abc_degrees")) < 0.0)
                          },
                        ),
                        () => {
                          v(number(prop(report, "angle_abc_degrees")) > 180.0)
                        },
                      ),
                      () => {
                        call(
                          sequence([
                            v("endpoint_a"),
                            v("vertex_b"),
                            v("endpoint_c"),
                          ]),
                          "some",
                          [
                            v(fn(key : V, i : V) -> V {
                              return fallback(
                                fallback(
                                  v(
                                    !same(
                                      opt(lookup(report, key), "instance_id"),
                                      prop(lookup(choices, i), "instance_id"),
                                    ),
                                  ),
                                  () => {
                                    v(
                                      !same(
                                        opt(lookup(report, key), "vertex_index"),
                                        prop(lookup(choices, i), "vertex_index"),
                                      ),
                                    )
                                  },
                                ),
                                () => {
                                  v(
                                    !same(
                                      call(global_value("JSON"), "stringify", [
                                        opt(
                                          lookup(report, key),
                                          "coordinates_mm",
                                        ),
                                      ]),
                                      call(global_value("JSON"), "stringify", [
                                        prop(
                                          lookup(choices, i),
                                          "coordinates_mm",
                                        ),
                                      ]),
                                    ),
                                  )
                                },
                              )
                            }),
                          ],
                        )
                      },
                    )
                  }),
                ) {
                return @host.reject(
                  invoke(global_value("Error"), [
                    v(
                      "Angle result does not match the current three selected vertices",
                    ),
                  ]),
                )
              }
              @host.checked(() => {
                angle_report.val = report
                angle_report.val
              })
              |> ignore
              @host.checked(() => {
                put(
                  invoke(query_node.val, [v("angle-status")]),
                  "textContent",
                  v(
                    "Angle ABC at B: " +
                    string(prop(report, "angle_abc_degrees")) +
                    " degrees\nArm B–A: " +
                    string(prop(report, "arm_ba_length_mm")) +
                    " mm; B–C: " +
                    string(prop(report, "arm_bc_length_mm")) +
                    " mm\n" +
                    string(prop(report, "qualification")) +
                    "\nLayout SHA-256: " +
                    string(prop(report, "layout_sha256")) +
                    "\nGeometry SHA-256: " +
                    string(prop(report, "geometry_sha256")),
                  ),
                )
              })
              |> ignore
              @host.checked(() => {
                angle_url.val = call(global_value("URL"), "createObjectURL", [
                  make(global_value("Blob"), [
                    sequence([
                      combine(
                        call(global_value("JSON"), "stringify", [
                          report,
                          absent,
                          v(2),
                        ]),
                        v("\n"),
                      ),
                    ]),
                    obj([("type", v("application/json"))]),
                  ]),
                ])
                angle_url.val
              })
              |> ignore
              let link : V = @host.checked(() => {
                call(global_value("document"), "createElement", [v("a")])
              })
              @host.checked(() => put(link, "href", angle_url.val)) |> ignore
              @host.checked(() => {
                put(
                  link,
                  "download",
                  v(string(prop(layout.val, "name")) + ".angle.json"),
                )
              })
              |> ignore
              @host.checked(() => {
                put(link, "textContent", v("Download angle observation"))
              })
              |> ignore
              @host.checked(() => {
                call(invoke(query_node.val, [v("angle-download")]), "append", [
                  link,
                ])
              })
              |> ignore
              @host.checked(() => render()) |> ignore
              fallthrough
            })
            match attempted {
              Ok(value) => if !same(value, fallthrough) { return value }
              Err(thrown) => {
                let error_value = thrown
                if truthy(v(same(revision, angle_revision.val))) {
                  @host.checked(() => {
                    clear_angle(
                      v(
                        "Angle unavailable: " +
                        string(prop(error_value, "message")),
                      ),
                      undef(),
                    )
                  })
                  |> ignore
                }
              }
            }
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  for side in entries(sequence([v("a"), v("b"), v("c")])) {
    call(
      invoke(query_node.val, [
        combine(combine(v("angle-"), side), v("-instance")),
      ]),
      "addEventListener",
      [
        v("change"),
        v(fn() -> V {
          let part : V = optional_method(
            opt(result_value.val, "parts"),
            "find",
            [
              v(fn(part : V) -> V {
                return v(
                  same(
                    prop(part, "id"),
                    prop(
                      invoke(query_node.val, [
                        combine(combine(v("angle-"), side), v("-instance")),
                      ]),
                      "value",
                    ),
                  ),
                )
              }),
            ],
          )
          put(
            invoke(query_node.val, [
              combine(combine(v("angle-"), side), v("-vertex")),
            ]),
            "value",
            v(""),
          )
          |> ignore
          if truthy(part) {
            put(
              invoke(query_node.val, [
                combine(combine(v("angle-"), side), v("-vertex")),
              ]),
              "max",
              invoke(global_value("String"), [
                v(scalar(prop(part, "vertex_range"), "count") - 1.0),
              ]),
            )
            |> ignore
          }
          clear_angle(
            v(
              "Angle selection changed. Choose its local vertex and measure again.",
            ),
            undef(),
          )
          |> ignore
          undef()
        }),
      ],
    )
    |> ignore
    call(
      invoke(query_node.val, [combine(combine(v("angle-"), side), v("-vertex"))]),
      "addEventListener",
      [
        v("input"),
        v(fn() -> V {
          return clear_angle(
            v(
              "Angle selection changed. Inspect the highlighted arms and measure again.",
            ),
            undef(),
          )
        }),
      ],
    )
    |> ignore
  }
  call(invoke(query_node.val, [v("measure-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      if truthy(
          fallback(fallback(busy.val, () => v(!truthy(result_value.val))), () => {
            placement_dirty.val
          }),
        ) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            @host.checked(() => {
              clear_measurement(v("Measuring the current applied layout…"))
            })
            |> ignore
            let revision : V = measurement_revision.val
            let endpoint : V = v(fn(side : V) -> V {
              let id : V = combine(combine(v("measure-"), side), v("-vertex"))
              let value : V = prop(invoke(query_node.val, [id]), "value")
              if truthy(
                  v(
                    !truthy(
                      call(
                        make(global_value("RegExp"), [
                          v("^(0|[1-9][0-9]*)$"),
                          v(""),
                        ]),
                        "test",
                        [value],
                      ),
                    ),
                  ),
                ) {
                return throw_value(
                  invoke(global_value("Error"), [
                    v(
                      "Enter a zero-based integer vertex index for both endpoints",
                    ),
                  ]),
                )
              }
              return obj([
                (
                  "instance_id",
                  prop(
                    invoke(query_node.val, [
                      combine(combine(v("measure-"), side), v("-instance")),
                    ]),
                    "value",
                  ),
                ),
                ("vertex_index", invoke(global_value("Number"), [value])),
              ])
            })
            let attempted = wrap_async(() => {
              let request : V = @host.checked(() => {
                obj([
                  ("layout", invoke(copy.val, [layout.val])),
                  ("endpoint_a", invoke(endpoint, [v("a")])),
                  ("endpoint_b", invoke(endpoint, [v("b")])),
                  (
                    "expected_layout_sha256",
                    prop(result_value.val, "layout_sha256"),
                  ),
                  (
                    "expected_geometry_sha256",
                    prop(result_value.val, "geometry_sha256"),
                  ),
                ])
              })
              let response : V = wait(() => {
                invoke(global_value("fetch"), [
                  v("/api/reference-layout/measure"),
                  obj([
                    ("method", v("POST")),
                    ("headers", obj([("Content-Type", v("application/json"))])),
                    ("body", call(global_value("JSON"), "stringify", [request])),
                  ]),
                ])
              })
              let report : V = wait(() => call(response, "json", []))
              if truthy(v(!truthy(prop(response, "ok")))) {
                return @host.reject(
                  invoke(global_value("Error"), [prop(report, "message")]),
                )
              }
              if truthy(
                  fallback(
                    fallback(
                      fallback(v(!same(revision, measurement_revision.val)), () => {
                        placement_dirty.val
                      }),
                      () => {
                        v(
                          !same(
                            prop(report, "layout_sha256"),
                            prop(result_value.val, "layout_sha256"),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !same(
                          prop(report, "geometry_sha256"),
                          prop(result_value.val, "geometry_sha256"),
                        ),
                      )
                    },
                  ),
                ) {
                return undef()
              }
              @host.checked(() => {
                measurement.val = report
                measurement.val
              })
              |> ignore
              let delta : V = prop(report, "delta_b_minus_a_mm")
              @host.checked(() => {
                put(
                  invoke(query_node.val, [v("measure-status")]),
                  "textContent",
                  v(
                    "A " +
                    string(prop(prop(report, "endpoint_a"), "instance_id")) +
                    "[" +
                    string(prop(prop(report, "endpoint_a"), "vertex_index")) +
                    "]: " +
                    string(
                      call(
                        prop(prop(report, "endpoint_a"), "coordinates_mm"),
                        "join",
                        [v(", ")],
                      ),
                    ) +
                    " mm\nB " +
                    string(prop(prop(report, "endpoint_b"), "instance_id")) +
                    "[" +
                    string(prop(prop(report, "endpoint_b"), "vertex_index")) +
                    "]: " +
                    string(
                      call(
                        prop(prop(report, "endpoint_b"), "coordinates_mm"),
                        "join",
                        [v(", ")],
                      ),
                    ) +
                    " mm\nSigned B − A: X " +
                    string(prop(delta, "x")) +
                    ", Y " +
                    string(prop(delta, "y")) +
                    ", Z " +
                    string(prop(delta, "z")) +
                    " mm\nEuclidean distance: " +
                    string(prop(report, "distance_mm")) +
                    " mm\n" +
                    string(prop(report, "qualification")) +
                    "\nLayout SHA-256: " +
                    string(prop(report, "layout_sha256")) +
                    "\nGeometry SHA-256: " +
                    string(prop(report, "geometry_sha256")),
                  ),
                )
              })
              |> ignore
              @host.checked(() => {
                measurement_url.val = call(
                  global_value("URL"),
                  "createObjectURL",
                  [
                    make(global_value("Blob"), [
                      sequence([
                        combine(
                          call(global_value("JSON"), "stringify", [
                            report,
                            absent,
                            v(2),
                          ]),
                          v("\n"),
                        ),
                      ]),
                      obj([("type", v("application/json"))]),
                    ]),
                  ],
                )
                measurement_url.val
              })
              |> ignore
              let a : V = @host.checked(() => {
                call(global_value("document"), "createElement", [v("a")])
              })
              @host.checked(() => put(a, "href", measurement_url.val)) |> ignore
              @host.checked(() => {
                put(
                  a,
                  "download",
                  v(string(prop(layout.val, "name")) + ".measurement.json"),
                )
              })
              |> ignore
              @host.checked(() => {
                put(a, "textContent", v("Download vertex measurement report"))
              })
              |> ignore
              @host.checked(() => {
                call(
                  invoke(query_node.val, [v("measure-download")]),
                  "append",
                  [a],
                )
              })
              |> ignore
              @host.checked(() => render()) |> ignore
              fallthrough
            })
            match attempted {
              Ok(value) => if !same(value, fallthrough) { return value }
              Err(thrown) => {
                let error_value = thrown
                @host.checked(() => {
                  clear_measurement(
                    v(
                      "Measurement unavailable: " +
                      string(prop(error_value, "message")),
                    ),
                  )
                })
                |> ignore
              }
            }
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("calibrate-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      if truthy(fallback(busy.val, () => v(!truthy(calibration_ready())))) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            let applied : V = result_value.val
            let chosen : V = measurement.val
            let revision : V = measurement_revision.val
            let endpoint : V = v(fn(value : V) -> V {
              return obj([
                ("instance_id", prop(value, "instance_id")),
                ("vertex_index", prop(value, "vertex_index")),
              ])
            })
            let request : V = @host.checked(() => {
              obj([
                ("layout", invoke(copy.val, [layout.val])),
                ("endpoint_a", invoke(endpoint, [prop(chosen, "endpoint_a")])),
                ("endpoint_b", invoke(endpoint, [prop(chosen, "endpoint_b")])),
                (
                  "target_distance_mm",
                  invoke(number_value.val, [v("calibrate-length")]),
                ),
                ("expected_layout_sha256", prop(applied, "layout_sha256")),
                ("expected_geometry_sha256", prop(applied, "geometry_sha256")),
              ])
            })
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/calibrate"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [request])),
                ]),
              ])
            })
            let next : V = wait(() => call(response, "json", []))
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(next, "message")]),
              )
            }
            if truthy(
                fallback(
                  fallback(v(!same(result_value.val, applied)), () => {
                    v(!same(revision, measurement_revision.val))
                  }),
                  () => placement_dirty.val,
                ),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v(
                    "Endpoint selection changed while calibrating; measure again",
                  ),
                ]),
              )
            }
            let op : V = prop(next, "calibration")
            if truthy(
                fallback(
                  fallback(
                    fallback(
                      fallback(
                        fallback(
                          fallback(
                            fallback(
                              fallback(v(!truthy(op)), () => {
                                v(
                                  !same(
                                    prop(op, "parent_layout_sha256"),
                                    prop(applied, "layout_sha256"),
                                  ),
                                )
                              }),
                              () => {
                                v(
                                  !same(
                                    prop(op, "parent_geometry_sha256"),
                                    prop(applied, "geometry_sha256"),
                                  ),
                                )
                              },
                            ),
                            () => {
                              v(
                                !same(
                                  prop(op, "layout_sha256"),
                                  prop(next, "layout_sha256"),
                                ),
                              )
                            },
                          ),
                          () => {
                            v(
                              !same(
                                prop(op, "geometry_sha256"),
                                prop(next, "geometry_sha256"),
                              ),
                            )
                          },
                        ),
                        () => {
                          v(
                            !same(
                              prop(op, "instance_id"),
                              prop(prop(chosen, "endpoint_a"), "instance_id"),
                            ),
                          )
                        },
                      ),
                      () => {
                        v(
                          !same(
                            prop(prop(op, "endpoint_a"), "vertex_index"),
                            prop(prop(chosen, "endpoint_a"), "vertex_index"),
                          ),
                        )
                      },
                    ),
                    () => {
                      v(
                        !same(
                          prop(prop(op, "endpoint_b"), "vertex_index"),
                          prop(prop(chosen, "endpoint_b"), "vertex_index"),
                        ),
                      )
                    },
                  ),
                  () => {
                    v(
                      !same(
                        prop(op, "target_distance_mm"),
                        prop(request, "target_distance_mm"),
                      ),
                    )
                  },
                ),
              ) {
              return @host.reject(
                invoke(global_value("Error"), [
                  v("Calibration result does not match the measured selection"),
                ]),
              )
            }
            @host.checked(() => show(next, prop(op, "instance_id"), undef()))
            |> ignore
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("status")]),
                "textContent",
                combine(
                  prop(invoke(query_node.val, [v("status")]), "textContent"),
                  v(
                    "\nCalibrated " +
                    string(prop(op, "instance_id")) +
                    ": " +
                    string(prop(op, "before_distance_mm")) +
                    " → " +
                    string(prop(op, "after_distance_mm")) +
                    " mm (requested " +
                    string(prop(op, "target_distance_mm")) +
                    " mm; residual " +
                    string(prop(op, "residual_mm")) +
                    " mm). Scale " +
                    string(prop(prop(op, "before_transform"), "scale")) +
                    " → " +
                    string(prop(prop(op, "after_transform"), "scale")) +
                    ". A anchor residual: " +
                    string(
                      call(prop(op, "anchor_residual_mm"), "join", [v(", ")]),
                    ) +
                    " mm. Save editable layout and inspection report. Measure again for another edit.",
                  ),
                ),
              )
            })
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  for side in entries(sequence([v("a"), v("b")])) {
    call(
      invoke(query_node.val, [
        combine(combine(v("measure-"), side), v("-instance")),
      ]),
      "addEventListener",
      [
        v("change"),
        v(fn() -> V {
          let part : V = optional_method(
            opt(result_value.val, "parts"),
            "find",
            [
              v(fn(part : V) -> V {
                return v(
                  same(
                    prop(part, "id"),
                    prop(
                      invoke(query_node.val, [
                        combine(combine(v("measure-"), side), v("-instance")),
                      ]),
                      "value",
                    ),
                  ),
                )
              }),
            ],
          )
          put(
            invoke(query_node.val, [
              combine(combine(v("measure-"), side), v("-vertex")),
            ]),
            "value",
            v(""),
          )
          |> ignore
          if truthy(part) {
            put(
              invoke(query_node.val, [
                combine(combine(v("measure-"), side), v("-vertex")),
              ]),
              "max",
              invoke(global_value("String"), [
                v(scalar(prop(part, "vertex_range"), "count") - 1.0),
              ]),
            )
            |> ignore
          }
          clear_measurement(
            v(
              "Endpoint changed. Enter its local vertex index and measure again.",
            ),
          )
          |> ignore
          undef()
        }),
      ],
    )
    |> ignore
    call(
      invoke(query_node.val, [
        combine(combine(v("measure-"), side), v("-vertex")),
      ]),
      "addEventListener",
      [
        v("input"),
        v(fn() -> V {
          return clear_measurement(
            v("Endpoint changed. Measure again to inspect this pair."),
          )
        }),
      ],
    )
    |> ignore
  }
  call(invoke(query_node.val, [v("align-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      return action(
        v(fn() -> V {
          promise(() => {
            let candidate : V = @host.checked(() => {
              obj([
                ("layout", invoke(copy.val, [layout.val])),
                ("instance_id", selected.val),
                (
                  "reference_id",
                  prop(invoke(query_node.val, [v("align-reference")]), "value"),
                ),
                (
                  "axis",
                  prop(invoke(query_node.val, [v("align-axis")]), "value"),
                ),
                (
                  "moving_anchor",
                  prop(invoke(query_node.val, [v("moving-anchor")]), "value"),
                ),
                (
                  "reference_anchor",
                  prop(invoke(query_node.val, [v("reference-anchor")]), "value"),
                ),
                ("offset_mm", invoke(number_value.val, [v("align-offset")])),
              ])
            })
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/align"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [candidate])),
                ]),
              ])
            })
            let next : V = wait(() => call(response, "json", []))
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(next, "message")]),
              )
            }
            @host.checked(() => {
              show(next, prop(candidate, "instance_id"), undef())
            })
            |> ignore
            let operation : V = prop(next, "alignment")
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("status")]),
                "textContent",
                combine(
                  prop(invoke(query_node.val, [v("status")]), "textContent"),
                  v(
                    "\nAligned " +
                    string(prop(operation, "instance_id")) +
                    " " +
                    string(prop(operation, "moving_anchor")) +
                    " to " +
                    string(prop(operation, "reference_id")) +
                    " " +
                    string(prop(operation, "reference_anchor")) +
                    " on " +
                    string(call(prop(operation, "axis"), "toUpperCase", [])) +
                    ". Requested signed offset: " +
                    string(prop(operation, "offset_mm")) +
                    " mm; actual: " +
                    string(prop(operation, "actual_offset_mm")) +
                    " mm; residual: " +
                    string(prop(operation, "residual_mm")) +
                    " mm. Save the editable layout to keep this placement.",
                  ),
                ),
              )
            })
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("path-array-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      if truthy(placement_dirty.val) {
        return undef()
      }
      return action(
        v(fn() -> V {
          promise(() => {
            let candidate : V = @host.checked(() => {
              obj([
                ("layout", invoke(copy.val, [layout.val])),
                ("instance_id", selected.val),
                ("count", invoke(number_value.val, [v("path-array-count")])),
                (
                  "points_mm",
                  call(global_value("JSON"), "parse", [
                    prop(
                      invoke(query_node.val, [v("path-array-points")]),
                      "value",
                    ),
                  ]),
                ),
              ])
            })
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/path-array"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [candidate])),
                ]),
              ])
            })
            let next : V = wait(() => call(response, "json", []))
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(next, "message")]),
              )
            }
            @host.checked(() => {
              show(
                next,
                prop(
                  call(prop(prop(next, "path_array"), "samples"), "at", [
                    v(-1.0),
                  ]),
                  "instance_id",
                ),
                undef(),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("status")]),
                "textContent",
                combine(
                  prop(invoke(query_node.val, [v("status")]), "textContent"),
                  v(
                    "\nPlaced " +
                    string(prop(prop(next, "path_array"), "count")) +
                    " instances at " +
                    string(prop(prop(next, "path_array"), "spacing_mm")) +
                    " mm arc-length intervals. Save the editable layout to keep them.",
                  ),
                ),
              )
            })
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("array-form")]), "addEventListener", [
    v("submit"),
    v(fn(e : V) -> V {
      call(e, "preventDefault", []) |> ignore
      return action(
        v(fn() -> V {
          promise(() => {
            let candidate : V = @host.checked(() => {
              obj([
                ("layout", invoke(copy.val, [layout.val])),
                ("instance_id", selected.val),
                (
                  "counts",
                  call(
                    sequence([v("count-x"), v("count-y"), v("count-z")]),
                    "map",
                    [number_value.val],
                  ),
                ),
                (
                  "pitch_mm",
                  call(
                    sequence([v("array-x"), v("array-y"), v("array-z")]),
                    "map",
                    [number_value.val],
                  ),
                ),
              ])
            })
            let response : V = wait(() => {
              invoke(global_value("fetch"), [
                v("/api/reference-layout/array"),
                obj([
                  ("method", v("POST")),
                  ("headers", obj([("Content-Type", v("application/json"))])),
                  ("body", call(global_value("JSON"), "stringify", [candidate])),
                ]),
              ])
            })
            let next : V = wait(() => call(response, "json", []))
            if truthy(v(!truthy(prop(response, "ok")))) {
              return @host.reject(
                invoke(global_value("Error"), [prop(next, "message")]),
              )
            }
            @host.checked(() => {
              show(
                next,
                prop(
                  call(prop(prop(next, "array"), "cells"), "at", [v(-1.0)]),
                  "instance_id",
                ),
                undef(),
              )
            })
            |> ignore
            @host.checked(() => {
              put(
                invoke(query_node.val, [v("status")]),
                "textContent",
                combine(
                  prop(invoke(query_node.val, [v("status")]), "textContent"),
                  v(
                    "\nAdded " +
                    string(prop(prop(next, "array"), "added_instance_count")) +
                    " independently editable copies. Save the editable layout to keep them.",
                  ),
                ),
              )
            })
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("duplicate")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      return action(
        v(fn() -> V {
          promise(() => {
            let item : V = @host.checked(() => {
              call(prop(layout.val, "instances"), "find", [
                v(fn(item : V) -> V {
                  return v(same(prop(item, "id"), selected.val))
                }),
              ])
            })
            if truthy(v(!truthy(item))) {
              return undef()
            }
            let candidate : V = @host.checked(() => {
              invoke(copy.val, [layout.val])
            })
            let duplicate : V = @host.checked(() => invoke(copy.val, [item]))
            @host.checked(() => put(duplicate, "id", next_id_value())) |> ignore
            @host.checked(() => {
              call(prop(candidate, "instances"), "push", [duplicate])
            })
            |> ignore
            wait(() => commit(candidate, prop(duplicate, "id"), undef()))
            |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("reset")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      return action(
        v(fn() -> V {
          promise(() => {
            let candidate : V = @host.checked(() => {
              invoke(copy.val, [layout.val])
            })
            let item : V = @host.checked(() => {
              call(prop(candidate, "instances"), "find", [
                v(fn(item : V) -> V {
                  return v(same(prop(item, "id"), selected.val))
                }),
              ])
            })
            if truthy(v(!truthy(item))) {
              return undef()
            }
            @host.checked(() => put(item, "transform", obj([]))) |> ignore
            wait(() => commit(candidate, selected.val, undef())) |> ignore
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("remove")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      return action(
        v(fn() -> V {
          promise(() => {
            let candidate : V = @host.checked(() => {
              invoke(copy.val, [layout.val])
            })
            @host.checked(() => {
              put(
                candidate,
                "instances",
                call(prop(candidate, "instances"), "filter", [
                  v(fn(item : V) -> V {
                    return v(!same(prop(item, "id"), selected.val))
                  }),
                ]),
              )
            })
            |> ignore
            if truthy(prop(prop(candidate, "instances"), "length")) {
              wait(() => commit(candidate, v(""), undef())) |> ignore
            } else {
              @host.checked(() => show_empty(candidate, undef())) |> ignore
            }
            undef()
          })
        }),
      )
    }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("layout-undo")]), "addEventListener", [
    v("click"),
    v(fn() -> V { return restore_history(v("undo")) }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("layout-redo")]), "addEventListener", [
    v("click"),
    v(fn() -> V { return restore_history(v("redo")) }),
  ])
  |> ignore
  call(invoke(query_node.val, [v("discard-placement")]), "addEventListener", [
    v("click"),
    v(fn() -> V {
      if truthy(fallback(busy.val, () => v(!truthy(placement_dirty.val)))) {
        return undef()
      }
      select_part() |> ignore
      lock(v(false)) |> ignore
      put(
        invoke(query_node.val, [v("status")]),
        "textContent",
        v(
          "Unapplied placement fields discarded. Applied layout and history are unchanged.",
        ),
      )
      |> ignore
      undef()
    }),
  ])
  |> ignore
  for
    id in entries(
      sequence([
        v("layout-name"),
        v("instance-id"),
        v("scale"),
        v("rx"),
        v("ry"),
        v("rz"),
        v("tx"),
        v("ty"),
        v("tz"),
        v("ground"),
      ]),
    ) {
    call(invoke(query_node.val, [id]), "addEventListener", [
      v("input"),
      v(fn() -> V {
        if truthy(defect_pending.val) {
          ({
            placement_dirty.val = v(true)
            placement_dirty.val
          })
          |> ignore
          clear_defects() |> ignore
        }
        if truthy(separation_pending.val) {
          ({
            placement_dirty.val = v(true)
            placement_dirty.val
          })
          |> ignore
          clear_defects() |> ignore
          clear_separation() |> ignore
        }
        if truthy(path_pending.val) {
          ({
            placement_dirty.val = v(true)
            placement_dirty.val
          })
          |> ignore
          clear_defects() |> ignore
          clear_path(
            v(
              "Placement fields changed during measurement. Apply or discard them, then select the path again.",
            ),
            v(true),
          )
          |> ignore
        }
        if truthy(v(!truthy(busy.val))) {
          ({
            placement_dirty.val = v(true)
            placement_dirty.val
          })
          |> ignore
          clear_defects() |> ignore
          clear_separation() |> ignore
          clear_path(
            v(
              "Placement fields changed. Apply or discard them, then select the path again.",
            ),
            v(true),
          )
          |> ignore
          clear_registration_preview() |> ignore
          clear_face_preview() |> ignore
          clear_angle(
            v(
              "Placement fields changed. Apply or discard them, then select three vertices again.",
            ),
            v(true),
          )
          |> ignore
          clear_envelope_preview() |> ignore
          clear_islands() |> ignore
          clear_surface_area() |> ignore
          clear_revision() |> ignore
          clear_placements() |> ignore
          clear_section() |> ignore
          clear_drawing() |> ignore
          clear_dimension_drawing() |> ignore
          clear_measurement(
            v(
              "Placement fields changed. Apply placement before selecting endpoints and measuring again.",
            ),
          )
          |> ignore
          lock(v(false)) |> ignore
          put(
            invoke(query_node.val, [v("status")]),
            "textContent",
            v(
              "Placement fields changed. Preview and downloads show the last applied layout. Click Apply placement to update.",
            ),
          )
          |> ignore
        }
        undef()
      }),
    ])
    |> ignore
  }
  for id in entries(sequence([v("yaw"), v("pitch")])) {
    call(invoke(query_node.val, [id]), "addEventListener", [
      v("input"),
      v(render),
    ])
    |> ignore
  }
  for
    element_114156 in entries(
      sequence([
        sequence([v("top"), v(0), v(90)]),
        sequence([v("iso"), v(35), v(25)]),
      ]),
    ) {
    let group_114156 : V = element_114156
    let id : V = opt(group_114156, "0")
    let yaw : V = opt(group_114156, "1")
    let pitch : V = opt(group_114156, "2")
    call(invoke(query_node.val, [id]), "addEventListener", [
      v("click"),
      v(fn() -> V {
        put(
          invoke(query_node.val, [v("yaw")]),
          "value",
          invoke(global_value("String"), [yaw]),
        )
        |> ignore
        put(
          invoke(query_node.val, [v("pitch")]),
          "value",
          invoke(global_value("String"), [pitch]),
        )
        |> ignore
        render() |> ignore
        undef()
      }),
    ])
    |> ignore
  }
  obj([("clearDimensions", v(clear_dimensions))])
}
