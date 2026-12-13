///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  truthy,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  fallback,
  absent,
}

///|
fn limits(c : V, value : V) -> V {
  let lower : V = v(number(value) - number(prop(c, "minimum")))
  let upper : V = if truthy(v(same(prop(c, "kind"), v("range")))) {
    v(number(prop(c, "maximum")) - number(value))
  } else {
    global_value("Infinity")
  }
  return obj([
    ("margin", call(global_value("Math"), "min", [lower, upper])),
    ("above", v(number(upper) < 0.0)),
    (
      "offset",
      if truthy(v(!@host.exists(prop(c, "preferred")))) {
        absent
      } else {
        v(number(value) - number(prop(c, "preferred")))
      },
    ),
  ])
}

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
              limits(c, gap),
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
pub fn initialize(_bindings : V) -> V {
  obj([("limits", v(limits)), ("study", v(study))])
}
