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
  same,
  combine,
  obj,
  sequence,
  entries,
  fallback,
  default_value,
  type_name,
  absent,
}

///|
let local_value : Ref[V] = Ref(undef())

///|
let terms : Ref[V] = Ref(undef())

///|
let english : Ref[V] = Ref(undef())

///|
fn field_name(name : V) -> V {
  if truthy(
      v(
        !truthy(
          call(prop(global_value("navigator"), "language"), "startsWith", [
            v("zh"),
          ]),
        ),
      ),
    ) {
    return if truthy(
        call(global_value("Object"), "hasOwn", [english.val, name]),
      ) {
      lookup(english.val, name)
    } else {
      name
    }
  }
  if truthy(call(global_value("Object"), "hasOwn", [terms.val, name])) {
    return lookup(terms.val, name)
  }
  return call(name, "replace", [
    make(global_value("RegExp"), [
      v("Base diameter|Top diameter|[A-Za-z_0-9]+"),
      v("g"),
    ]),
    v(fn(word : V) -> V {
      return if truthy(
          call(global_value("Object"), "hasOwn", [terms.val, word]),
        ) {
        lookup(terms.val, word)
      } else {
        word
      }
    }),
  ])
}

///|
fn element(parent : V, tag : V, text : V, cls : V) -> V {
  let el : V = call(global_value("document"), "createElement", [tag])
  if truthy(v(!same(text, undef()))) {
    put(el, "textContent", text) |> ignore
  }
  if truthy(cls) {
    put(el, "className", cls) |> ignore
  }
  call(parent, "append", [el]) |> ignore
  return el
}

///|
fn button(parent : V, label : V, click : V, arg_3 : V) -> V {
  let primary : V = default_value(arg_3, () => v(false))
  let el : V = element(
    parent,
    v("button"),
    label,
    if truthy(primary) {
      v("primary")
    } else {
      v("")
    },
  )
  put(el, "type", v("button")) |> ignore
  put(el, "onclick", click) |> ignore
  return el
}

///|
fn field(parent : V, label : V, value : V, arg_3 : V) -> V {
  let type_value : V = default_value(arg_3, () => v("number"))
  let input : V = element(
    element(parent, v("label"), label, undef()),
    v("input"),
    undef(),
    undef(),
  )
  put(input, "type", type_value) |> ignore
  if truthy(v(same(type_value, v("number")))) {
    put(input, "required", v(true)) |> ignore
    put(input, "step", v("any")) |> ignore
  }
  put(input, "value", value) |> ignore
  return input
}

///|
fn select_value(parent : V, label : V, options : V) -> V {
  let el : V = element(
    element(parent, v("label"), label, undef()),
    v("select"),
    undef(),
    undef(),
  )
  call(el, "setAttribute", [v("aria-label"), label]) |> ignore
  for element_2253 in entries(options) {
    let group_2253 : V = element_2253
    let value : V = opt(group_2253, "0")
    let text : V = opt(group_2253, "1")
    call(el, "add", [make(@host.global_value("Option"), [text, value])])
    |> ignore
  }
  return el
}

///|
let section : Ref[V] = Ref(undef())

///|
let row : Ref[V] = Ref(undef())

///|
let number_value : Ref[V] = Ref(undef())

///|
fn download(name : V, data : V) -> V {
  let url : V = call(global_value("URL"), "createObjectURL", [
    make(global_value("Blob"), [
      sequence([
        if truthy(
            fallback(v(same(v(type_name(data)), v("string"))), () => {
              call(
                prop(global_value("Uint8Array"), "prototype"),
                "isPrototypeOf",
                [data],
              )
            }),
          ) {
          data
        } else {
          call(global_value("JSON"), "stringify", [data, absent, v(2)])
        },
      ]),
      obj([
        (
          "type",
          if truthy(
              call(
                prop(global_value("Uint8Array"), "prototype"),
                "isPrototypeOf",
                [data],
              ),
            ) {
            v("application/octet-stream")
          } else {
            v("application/json")
          },
        ),
      ]),
    ]),
  ])
  let a : V = call(global_value("document"), "createElement", [v("a")])
  put(a, "download", name) |> ignore
  put(a, "href", url) |> ignore
  call(a, "click", []) |> ignore
  invoke(global_value("setTimeout"), [
    v(fn() -> V { return call(global_value("URL"), "revokeObjectURL", [url]) }),
    v(10000),
  ])
  |> ignore
  undef()
}

///|
fn layout() -> V {
  let l : V = local_value.val
  let dialog : V = element(
    prop(global_value("document"), "body"),
    v("dialog"),
    undef(),
    v("design"),
  )
  call(dialog, "setAttribute", [
    v("aria-label"),
    invoke(l, [v("Editable design"), v("可编辑设计")]),
  ])
  |> ignore
  put(
    dialog,
    "innerHTML",
    v(
      "<div class=\"wb-app\">\n <header class=\"wb-topbar\">\n   <button data-close>" +
      string(invoke(l, [v("Back"), v("返回")])) +
      "</button><strong class=\"d-identity\">MoonMold</strong>\n   <span class=\"wb-title\" data-title></span><nav data-modes aria-label=\"" +
      string(invoke(l, [v("Workspace"), v("工作区")])) +
      "\"></nav>\n   <div class=\"wb-command\"><button data-undo>" +
      string(invoke(l, [v("Undo"), v("撤销")])) +
      "</button><button data-redo>" +
      string(invoke(l, [v("Redo"), v("重做")])) +
      "</button>\n   <button data-save class=\"primary\">" +
      string(invoke(l, [v("Save design"), v("保存设计")])) +
      "</button></div>\n </header>\n <div class=\"wb-main\">\n  <aside class=\"wb-sources\"><div class=\"wb-pane-head\" data-count></div><div data-filter style=\"padding:10px 12px 0\"></div><div class=\"d-tree\" data-tree></div><div data-unused></div></aside>\n  <section class=\"wb-stage\">\n   <div data-tools></div>\n   <div class=\"wb-view-toolbar\"><button data-objects>" +
      string(invoke(l, [v("Objects"), v("对象")])) +
      "</button><button data-view=\"iso\">" +
      string(invoke(l, [v("Isometric"), v("等轴")])) +
      "</button><button data-view=\"front\">" +
      string(invoke(l, [v("Front"), v("前视")])) +
      "</button><button data-view=\"top\">" +
      string(invoke(l, [v("Top"), v("俯视")])) +
      "</button><button data-view=\"right\">" +
      string(invoke(l, [v("Side"), v("侧视")])) +
      "</button><span class=\"spacer\"></span><button data-focus aria-pressed=\"false\">" +
      string(invoke(l, [v("Isolate"), v("单独显示")])) +
      "</button><button data-fit>" +
      string(invoke(l, [v("Fit"), v("适应")])) +
      "</button></div>\n   <div class=\"wb-viewport\"><canvas tabindex=\"0\" aria-label=\"" +
      string(
        invoke(l, [
          v("Drag to orbit, scroll to zoom"),
          v("拖动旋转，滚动缩放"),
        ]),
      ) +
      "\"></canvas><div data-overlay></div><div data-picks></div></div>\n   <div class=\"d-foot\"><span data-scope></span><span data-size></span></div>\n   <div class=\"d-notice\" role=\"status\" data-notice hidden></div>\n   <div data-options hidden></div>\n  </section>\n  <aside class=\"wb-inspector\"><button data-expand aria-expanded=\"false\">" +
      string(invoke(l, [v("Expand details"), v("展开详情")])) +
      "</button><div class=\"d-modes\" data-tabs></div><div data-panel></div></aside>\n </div>\n <div data-actions></div>\n <footer class=\"wb-statusbar\"><span data-status></span><small class=\"d-revision\" data-revision></small></footer>\n </div>",
    ),
  )
  |> ignore
  let get_value : V = v(fn(k : V) -> V {
    return call(dialog, "querySelector", [
      combine(combine(v("[data-"), k), v("]")),
    ])
  })
  return obj([("dialog", dialog), ("get", get_value)])
}

///|
#export_name("initialize")
pub fn initialize(_bindings : V) -> V {
  local_value.val = v(fn(en : V, zh : V) -> V {
    return if truthy(
        call(prop(global_value("navigator"), "language"), "startsWith", [
          v("zh"),
        ]),
      ) {
      zh
    } else {
      en
    }
  })
  terms.val = obj([
    ("mate", v("配合")),
    ("assistedFeatures", v("AI 建模")),
    ("featureTree", v("编辑特征")),
    ("addBox", v("创建长方体")),
    ("addCylinder", v("创建圆柱")),
    ("duplicate", v("复制")),
    ("removeObject", v("删除对象")),
    ("Box", v("长方体")),
    ("Base", v("基体")),
    ("Cut", v("切除")),
    ("Join", v("并集")),
    ("Local", v("局部")),
    ("Lower", v("下轮廓")),
    ("Upper", v("上轮廓")),
    ("Cylinder", v("圆柱体")),
    ("Rounded", v("圆角体")),
    ("Width", v("宽度")),
    ("Depth", v("深度")),
    ("Height", v("高度")),
    ("Radius", v("半径")),
    ("Facets", v("分段数")),
    ("Start", v("起点")),
    ("End", v("终点")),
    ("Diameter", v("直径")),
    ("Points", v("点")),
    ("vertices", v("顶点")),
    ("cutout", v("开孔")),
    ("Base diameter", v("底部直径")),
    ("Top diameter", v("顶部直径")),
    ("quantity", v("数量")),
    ("density_kg_per_mm3", v("密度 kg/mm³")),
    ("move", v("平移")),
    ("inventory", v("清单")),
    ("measure", v("测量")),
    ("parameter", v("参数")),
    ("reorder", v("排序")),
    ("observe", v("观察距离")),
    ("model", v("完整模型")),
    ("outline", v("轮廓示意")),
    ("envelope", v("占位体")),
    ("section", v("剖面")),
    ("unspecified", v("未指定")),
    ("feature", v("命名尺寸")),
    ("variant", v("单件变体")),
    ("range", v("允许区间")),
    ("balance", v("居中关系")),
    ("removeBalance", v("移除居中关系")),
    ("trialChoice", v("试验方案选择")),
    ("choice", v("方案选择")),
    ("decision", v("方案选择")),
    ("role", v("几何用途")),
    ("datum", v("基准面")),
    ("axisGap", v("定向间距")),
    ("retire", v("移除目标")),
    ("unknown", v("未判定")),
    ("coincident", v("重合")),
    ("touching", v("接触")),
    ("a-contains-b", v("A 包含 B")),
    ("b-contains-a", v("B 包含 A")),
    ("surfaces apart", v("表面分离")),
    ("contact or crossing unresolved", v("接触或相交未判定")),
    ("overlap", v("重叠")),
    ("clearance", v("最小间距")),
    ("contact", v("预期接触")),
  ])
  english.val = obj([
    ("mate", v("Mate")),
    ("assistedFeatures", v("AI modeling")),
    ("featureTree", v("Edit features")),
    ("addBox", v("Create box")),
    ("addCylinder", v("Create cylinder")),
    ("duplicate", v("Duplicate")),
    ("removeObject", v("Delete object")),
  ])
  section.val = v(fn(parent : V) -> V {
    return element(parent, v("div"), undef(), v("d-section"))
  })
  row.val = v(fn(parent : V) -> V {
    return element(parent, v("div"), undef(), v("d-row"))
  })
  number_value.val = v(fn(n : V) -> V {
    return call(
      invoke(global_value("Number"), [call(n, "toPrecision", [v(8)])]),
      "toString",
      [],
    )
  })
  obj([
    ("local", local_value.val),
    ("fieldName", v(field_name)),
    ("element", v(element)),
    ("button", v(button)),
    ("field", v(field)),
    ("select", v(select_value)),
    ("section", section.val),
    ("row", row.val),
    ("number", number_value.val),
    ("download", v(download)),
    ("layout", v(layout)),
  ])
}
