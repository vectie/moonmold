///|
using @host {
  type V,
  v,
  prop,
  invoke,
  put,
  truthy,
  number,
  same,
  obj,
  without,
  merge,
}

///|
let api_bindings : V = obj([])

///|
fn inspect_surfaces(a : V, b : V, check : V) -> V {
  let group_171 : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "nearest"),
    [a, b],
  )
  let best : V = prop(group_171, "best")
  let index_a : V = prop(group_171, "indexA")
  let index_b : V = prop(group_171, "indexB")
  let examined : V = prop(group_171, "examined")
  let relation : V = invoke(
    prop(prop(api_bindings, "dependency_1"), "solidRelation"),
    [a, b],
  )
  return interpret(
    obj([
      ("distance_mm", prop(best, "distance")),
      ("relation", relation),
      ("examined", examined),
      ("a", obj([("triangle", index_a), ("point", prop(best, "a"))])),
      ("b", obj([("triangle", index_b), ("point", prop(best, "b"))])),
    ]),
    check,
  )
}

///|
fn interpret(result_value : V, check : V) -> V {
  let group_524 : V = result_value
  let distance : V = prop(group_524, "distance_mm")
  let relation : V = prop(group_524, "relation")
  let group_578 : V = result_value
  let _prior : V = prop(group_578, "assessment")
  let measurement : V = without(group_578, ["assessment"])
  let mut finding : V = v("observed")
  if truthy(v(same(prop(check, "purpose"), v("clearance")))) {
    let precision : V = invoke(
      prop(prop(api_bindings, "dependency_0"), "meshPrecision"),
      [
        distance,
        prop(prop(result_value, "a"), "point"),
        prop(prop(result_value, "b"), "point"),
        v(same(relation, v("separated"))),
      ],
    )
    let decision : V = invoke(
      prop(prop(api_bindings, "dependency_0"), "verdict"),
      [check, distance, precision],
    )
    if truthy(
        v(same(prop(prop(decision, "assessment"), "status"), v("within"))),
      ) {
      if truthy(v(same(relation, v("unknown")))) {
        put(
          decision,
          "finding",
          v("surface minimum met · solid relation unknown"),
        )
        |> ignore
      } else if truthy(v(!same(relation, v("separated")))) {
        put(decision, "finding", v("check solid overlap or contact")) |> ignore
      }
    }
    return merge([obj([]), measurement, obj([]), decision, obj([])])
  }
  if truthy(v(same(prop(check, "purpose"), v("contact")))) {
    ({
      finding = if truthy(v(number(distance) > 0.0)) {
        v("surfaces apart")
      } else if truthy(v(same(relation, v("contact")))) {
        v("touching")
      } else if truthy(v(same(relation, v("unknown")))) {
        v("contact or crossing unresolved")
      } else {
        v("overlap")
      }
      finding
    })
    |> ignore
  }
  return merge([obj([]), measurement, obj([("finding", finding)])])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("inspectSurfaces", v(inspect_surfaces)), ("interpret", v(interpret))])
}
