///|
using @host {
  type V,
  v,
  prop,
  invoke,
  truthy,
  number,
  same,
  obj,
  merge,
  then_value,
}

///|
let api_bindings : V = obj([])

///|
fn inspect_surfaces(a : V, b : V, check : V) -> V {
  let group_114 : V = invoke(
    prop(prop(api_bindings, "dependency_0"), "nearest"),
    [a, b],
  )
  let best : V = prop(group_114, "best")
  let index_a : V = prop(group_114, "indexA")
  let index_b : V = prop(group_114, "indexB")
  let examined : V = prop(group_114, "examined")
  let relation : V = invoke(
    prop(prop(api_bindings, "dependency_0"), "solidRelation"),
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
  let group_467 : V = result_value
  let distance : V = prop(group_467, "distance_mm")
  let relation : V = prop(group_467, "relation")
  let mut finding : V = v("observed")
  if truthy(v(same(prop(check, "purpose"), v("clearance")))) {
    if truthy(v(number(distance) < number(prop(check, "minimum")))) {
      ({
        finding = v("below minimum")
        finding
      })
      |> ignore
    } else if truthy(
        then_value(v(same(prop(check, "kind"), v("range"))), () => {
          v(number(distance) > number(prop(check, "maximum")))
        }),
      ) {
      ({
        finding = v("above maximum")
        finding
      })
      |> ignore
    } else if truthy(v(same(relation, v("unknown")))) {
      ({
        finding = v("surface minimum met · solid relation unknown")
        finding
      })
      |> ignore
    } else {
      ({
        finding = if truthy(v(same(relation, v("separated")))) {
          v("meets minimum")
        } else {
          v("check solid overlap or contact")
        }
        finding
      })
      |> ignore
    }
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
  return merge([obj([]), result_value, obj([("finding", finding)])])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([("inspectSurfaces", v(inspect_surfaces)), ("interpret", v(interpret))])
}
