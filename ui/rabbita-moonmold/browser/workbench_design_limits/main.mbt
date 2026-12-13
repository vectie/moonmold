///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  truthy,
  number,
  combine,
  obj,
  merge,
  sequence,
  fallback,
  absent,
}

///|
let api_bindings : V = obj([])

///|
fn study(span : V, c : V, shift : V) -> V {
  if truthy(
      fallback(
        fallback(
          fallback(v(!truthy(span)), () => {
            v(!truthy(call(global_value("Number"), "isFinite", [shift])))
          }),
          () => v(number(shift) <= 0.0),
        ),
        () => v(number(shift) > 10000.0),
      ),
    ) {
    return undef()
  }
  return call(sequence([v(-number(shift)), shift]), "flatMap", [
    v(fn(a : V) -> V {
      return call(sequence([v(-number(shift)), shift]), "map", [
        v(fn(b : V) -> V {
          let gap : V = combine(
            prop(span, "gap"),
            v(number(prop(span, "sign")) * (number(b) - number(a))),
          )
          return if truthy(v(number(gap) > 0.0)) {
            merge([
              obj([("a", a), ("b", b), ("gap", gap)]),
              invoke(prop(prop(api_bindings, "dependency_0"), "limits"), [
                c, gap,
              ]),
              obj([]),
            ])
          } else {
            obj([("a", a), ("b", b), ("gap", absent)])
          }
        }),
      ])
    }),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  obj([
    ("limits", prop(prop(api_bindings, "dependency_0"), "limits")),
    ("study", v(study)),
  ])
}
