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
  lookup,
  truthy,
  number,
  same,
  combine,
  obj,
  merge,
  sequence,
  spread,
  fallback,
  then_value,
  default_value,
  throw_value,
  absent,
}

///|
let k_policy : Ref[V] = Ref(undef())

///|
let scale : Ref[V] = Ref(undef())

///|
fn ticks(value : V, arg_1 : V) -> V {
  let translation : V = default_value(arg_1, () => v(false))
  if truthy(v(!truthy(call(global_value("Number"), "isFinite", [value])))) {
    return throw_value(
      invoke(global_value("Error"), [v("Invalid nominal coordinate")]),
    )
  }
  let rounded : V = invoke(global_value("Number"), [
    call(value, "toFixed", [v(9)]),
  ])
  let n : V = call(global_value("Math"), "round", [
    v(number(rounded) * number(scale.val)),
  ])
  if truthy(
      fallback(
        fallback(
          v(!truthy(call(global_value("Number"), "isSafeInteger", [n]))),
          () => {
            then_value(v(!truthy(translation)), () => v(!same(rounded, value)))
          },
        ),
        () => v(!same(v(number(n) / number(scale.val)), rounded)),
      ),
    ) {
    return throw_value(
      invoke(global_value("Error"), [
        v(
          "Nominal dimensions require 0.000000001 mm resolution within the model range.",
        ),
      ]),
    )
  }
  return n
}

///|
fn mm(units : V) -> V {
  if truthy(v(!truthy(call(global_value("Number"), "isSafeInteger", [units])))) {
    return throw_value(
      invoke(global_value("Error"), [v("Nominal coordinate out of range")]),
    )
  }
  return v(number(units) / number(scale.val))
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
fn criterion(c : V, value : V, arg_2 : V) -> V {
  let uncertainty : V = default_value(arg_2, () => v(0))
  let assessment : V = limits(c, value)
  let group_1189 : V = assessment
  let margin : V = prop(group_1189, "margin")
  let above : V = prop(group_1189, "above")
  let status : V = if truthy(
      then_value(v(number(uncertainty) > 0.0), () => {
        v(
          number(call(global_value("Math"), "abs", [margin])) <=
          number(uncertainty),
        )
      }),
    ) {
    v("uncertain")
  } else if truthy(above) {
    v("above")
  } else if truthy(v(number(margin) < 0.0)) {
    v("below")
  } else {
    v("within")
  }
  return merge([
    obj([]),
    assessment,
    obj([("status", status), ("uncertainty_mm", uncertainty)]),
  ])
}

///|
fn mesh_precision(distance : V, a : V, b : V, box : V) -> V {
  let terms : V = call(a, "flatMap", [
    v(fn(x : V, i : V) -> V {
      return if truthy(v(same(x, lookup(b, i)))) {
        sequence([])
      } else {
        sequence([
          sequence([
            call(global_value("Math"), "max", [x, lookup(b, i)]),
            call(global_value("Math"), "min", [x, lookup(b, i)]),
          ]),
        ])
      }
    }),
  ])
  if truthy(then_value(box, () => v(same(prop(terms, "length"), v(1))))) {
    let group_1830 : V = terms
    let group_1831 : V = opt(group_1830, "0")
    let hi : V = opt(group_1831, "0")
    let lo : V = opt(group_1831, "1")
    let d : V = v(number(hi) - number(lo))
    let v_value : V = v(number(hi) - number(d))
    if truthy(
        then_value(v(same(d, distance)), () => {
          v(
            same(
              combine(
                v(number(hi) - number(combine(d, v_value))),
                v(number(v_value) - number(lo)),
              ),
              v(0),
            ),
          )
        }),
      ) {
      return v(0)
    }
  }
  return v(
    16.0 *
    number(prop(global_value("Number"), "EPSILON")) *
    number(
      call(
        global_value("Math"),
        "max",
        spread([
          sequence([v(1)]),
          sequence([call(global_value("Math"), "abs", [distance])]),
          v(
            call(global_value("Array"), "from", [
              call(a, "map", [prop(global_value("Math"), "abs")]),
            ]),
          ),
          v(
            call(global_value("Array"), "from", [
              call(b, "map", [prop(global_value("Math"), "abs")]),
            ]),
          ),
        ]).cast(),
      ),
    ),
  )
}

///|
fn verdict(c : V, value : V, arg_2 : V) -> V {
  let error_value : V = default_value(arg_2, () => v(0))
  let assessment : V = criterion(c, value, error_value)
  let finding : V = lookup(
    obj([
      ("uncertain", v("numeric boundary unresolved")),
      ("above", v("above maximum")),
      ("below", v("below minimum")),
      ("within", v("meets minimum")),
    ]),
    prop(assessment, "status"),
  )
  return obj([("assessment", assessment), ("finding", finding)])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  @host.set_thrower(prop(bindings, "throwValue"))
  k_policy.val = v("placed-bvh-decimal-datums-v2")
  scale.val = v(1000000000.0)
  obj([
    ("POLICY", k_policy.val),
    ("ticks", v(ticks)),
    ("mm", v(mm)),
    ("limits", v(limits)),
    ("criterion", v(criterion)),
    ("meshPrecision", v(mesh_precision)),
    ("verdict", v(verdict)),
  ])
}
