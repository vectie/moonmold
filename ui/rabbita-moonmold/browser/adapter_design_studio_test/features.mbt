///|
fn register_feature_test() -> Unit {
  let doc = prop(api_bindings, "dependency_3")
  let objects = prop(api_bindings, "dependency_4")
  let check = @host.get(api_bindings, "dependency_1.default")
  invoke(@host.get(api_bindings, "dependency_0.default"), [
    v(
      "an intersected roof shell keeps its opening through an offline thickness revision",
    ),
    v(fn() -> V {
      promise(() => {
        let file = wait(() => {
          call(prop(api_bindings, "dependency_2"), "readFile", [
            v("fixtures/geometry/ridge.design.json"),
            v("utf8"),
          ])
        })
        let initial = wait(() => invoke(prop(doc, "openDesign"), [file]))
        let action = invoke(global_value("structuredClone"), [
          @host.get(initial, "log.changes.0.actions.0"),
        ])
        let before = @host.text(action, "layers.2.anchor")
        put(action, "create", v(false)) |> ignore
        put(@host.get(action, "layers.2.form.1"), "1", v(0.75)) |> ignore
        let next = wait(() => invoke(step.val, [initial, action]))
        let raw = call(global_value("JSON"), "stringify", [prop(next, "log")])
        let replay = wait(() => invoke(prop(doc, "openDesign"), [raw]))
        let last = @host.get(replay, "log.changes.1.actions.0.layers.2")
        assert_true(
          @host.text(last, "anchor") == before &&
          before.contains("g1/bottom") &&
          before.contains("g2/bottom"),
        )
        assert_true(@host.scalar(@host.get(last, "form.1"), "1") == 0.75)
        undef()
      })
    }),
  ])
  |> ignore
  fn open(log : V) -> V {
    invoke(prop(doc, "openDesign"), [
      call(global_value("JSON"), "stringify", [log]),
    ])
  }
  fn width(x : Int32) -> V {
    obj([
      ("kind", v("parameter")),
      ("id", v("i1")),
      ("field", v(0)),
      ("value", v(x)),
    ])
  }

  invoke(@host.get(api_bindings, "dependency_0.default"), [
    v("repair witnesses require v22 and stay local on a copied part"),
    v(fn() -> V {
      promise(() => {
        let source = wait(() => {
          call(prop(api_bindings, "dependency_2"), "readFile", [
            v("fixtures/geometry/repair.design.json"),
            v("utf8"),
          ])
        })
        let opened = wait(() => invoke(prop(doc, "openDesign"), [source]))
        let old = merge([
          obj([]),
          prop(opened, "log"),
          obj([("schema", v("moonmold.editable-design.v21"))]),
        ])
        wait(() => call(check, "rejects", [open(old)])) |> ignore
        let copied = wait(() => {
          invoke(step.val, [
            opened,
            obj([
              ("kind", v("duplicate")),
              ("source", v("i1")),
              ("id", v("i3")),
              ("origin", origin.val),
            ]),
          ])
        })
        let replay = wait(() => open(prop(copied, "log")))
        let key = @host.text(
          replay, "state.request.parts.2.geometry.layers.1.anchor",
        )
        assert_true(key.contains("i3") && key.contains("witness"))
        let edit = invoke(global_value("structuredClone"), [
          @host.get(replay, "state.request.parts.2.geometry"),
        ])
        put(@host.get(edit, "layers.0.shift"), "x", v(42)) |> ignore
        let changed = wait(() => invoke(step.val, [replay, edit]))
        let after = wait(() => open(prop(changed, "log")))
        assert_true(
          @host.scalar(
            @host.get(after, "state.request.parts.0.geometry.layers.0.shift"),
            "x",
          ) ==
          -4.0,
        )
        assert_true(
          @host.text(after, "state.request.parts.2.geometry.layers.1.anchor") ==
          key,
        )
        // Two children lose their parent picks together. Resolving
        // either one in isolation would still see a stale sibling.
        let extra = wait(() => {
          invoke(step.val, [
            opened,
            obj([
              ("kind", v("duplicate")),
              ("source", v("i2")),
              ("id", v("i3")),
              ("origin", origin.val),
            ]),
          ])
        })
        fn clone_action(path : String) -> V {
          invoke(global_value("structuredClone"), [
            @host.get(opened, "log.changes." + path + ".actions.0"),
          ])
        }
        let child = clone_action("3")
        put(child, "id", v("i3")) |> ignore
        let attached = wait(() => invoke(step.val, [extra, child]))
        let cut = clone_action("1")
        put(@host.get(cut, "layers.0.shift"), "x", v(18)) |> ignore
        let json = global_value("JSON")
        let support = call(json, "parse", [
          v(@host.text(cut, "layers.1.anchor")[5:].to_owned()),
        ])
        put(@host.get(support, "reference.witness.point"), "x", v(55)) |> ignore
        let anchor = "topo:" + @host.string(call(json, "stringify", [support]))
        put(@host.get(cut, "layers.1"), "anchor", v(anchor)) |> ignore
        let first = clone_action("3")
        for a in [first, child] {
          put(@host.get(a, "placement.1"), "source", v("+Z")) |> ignore
        }
        wait(() => {
          call(check, "rejects", [invoke(step.val, [attached, cut, first])])
        })
        |> ignore
        let restored = wait(() => {
          invoke(step.val, [attached, cut, first, child])
        })
        let valid = wait(() => open(prop(restored, "log")))
        assert_true(
          @host.text(valid, "state.mates.1.placement.1.source") == "+Z",
        )
        undef()
      })
    }),
  ])
  |> ignore
  invoke(@host.get(api_bindings, "dependency_0.default"), [
    v("STEP source is preserved in v21 and replay isolates copied bodies"),
    v(fn() -> V {
      promise(() => {
        let source = wait(() => {
          call(prop(api_bindings, "dependency_2"), "readFile", [
            v("fixtures/geometry/plate.step"),
            v("utf8"),
          ])
        })
        let opened = wait(() => invoke(prop(doc, "openDesign"), [source]))
        let log = prop(opened, "log")
        assert_true(@host.text(log, "schema") == "moonmold.editable-design.v21")
        assert_true(@host.same(prop(log, "source"), source))
        let old = merge([
          obj([]),
          log,
          obj([("schema", v("moonmold.editable-design.v20"))]),
        ])
        wait(() => call(check, "rejects", [open(old)])) |> ignore
        let copy = wait(() => {
          invoke(step.val, [
            opened,
            obj([
              ("kind", v("duplicate")),
              ("source", v("i1")),
              ("id", v("i2")),
              ("origin", origin.val),
            ]),
          ])
        })
        let replay = wait(() => open(prop(copy, "log")))
        for i in ["0", "1"] {
          let part = @host.get(replay, "state.request.parts." + i)
          assert_true(@host.text(part, "shape.0") == "Imported")
          assert_true(@host.scalar(@host.get(part, "shape.1"), "length") == 7)
        }
        let invalid = call(source, "replaceAll", [
          v("CYLINDRICAL_SURFACE("),
          v("UNKNOWN_SURFACE("),
        ])
        wait(() => {
          call(check, "rejects", [invoke(prop(doc, "openDesign"), [invalid])])
        })
        |> ignore
        let fresh = wait(() => open(log))
        assert_true(
          @host.scalar(@host.get(fresh, "state.request.parts"), "length") == 1,
        )
        undef()
      })
    }),
  ])
  |> ignore
  invoke(@host.get(api_bindings, "dependency_0.default"), [
    v("selected edge blends rebind every rail on duplicate and require v20"),
    v(fn() -> V {
      promise(() => {
        let source = wait(() => {
          call(prop(api_bindings, "dependency_2"), "readFile", [
            v("fixtures/geometry/corner.design.json"),
            v("utf8"),
          ])
        })
        let opened = wait(() => invoke(prop(doc, "openDesign"), [source]))
        let old = merge([
          obj([]),
          prop(opened, "log"),
          obj([("schema", v("moonmold.editable-design.v19"))]),
        ])
        wait(() => call(check, "rejects", [open(old)])) |> ignore
        let chapter = wait(() => invoke(prop(doc, "continueDesign"), [opened]))
        let copied = wait(() => {
          invoke(step.val, [
            chapter,
            obj([
              ("kind", v("duplicate")),
              ("source", v("i1")),
              ("id", v("i2")),
              ("origin", origin.val),
            ]),
          ])
        })
        let replay = wait(() => open(prop(copied, "log")))
        let base = "state.request.parts.1."
        let action = invoke(global_value("structuredClone"), [
          @host.get(replay, base + "geometry"),
        ])
        assert_true(@host.text(action, "layers.0.anchor").contains("i2"))
        for n in ["0", "1"] {
          assert_true(
            @host.text(action, "layers.0.form.1.2." + n + ".occurrence") == "i2",
          )
          assert_true(
            @host.text(replay, base + "shape.3.2." + n + ".occurrence") ==
            "part",
          )
        }
        put(@host.get(action, "layers.0.form.1.2.0"), "occurrence", v("i1"))
        |> ignore
        wait(() => call(check, "rejects", [invoke(step.val, [copied, action])]))
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(@host.get(api_bindings, "dependency_0.default"), [
    v("shared sketch references stay local across copies and require v19"),
    v(fn() -> V {
      promise(() => {
        let source = wait(() => {
          call(prop(api_bindings, "dependency_2"), "readFile", [
            v("fixtures/geometry/shared-link.design.json"),
            v("utf8"),
          ])
        })
        let opened = wait(() => invoke(prop(doc, "openDesign"), [source]))
        let old = merge([
          obj([]),
          prop(opened, "log"),
          obj([("schema", v("moonmold.editable-design.v18"))]),
        ])
        wait(() => call(check, "rejects", [open(old)])) |> ignore
        let chapter = wait(() => invoke(prop(doc, "continueDesign"), [opened]))
        let copied = wait(() => {
          invoke(step.val, [
            chapter,
            obj([
              ("kind", v("duplicate")),
              ("source", v("i1")),
              ("id", v("i2")),
              ("origin", origin.val),
            ]),
          ])
        })
        let base = "state.request.parts."
        let action = invoke(global_value("structuredClone"), [
          @host.get(copied, base + "1.geometry"),
        ])
        put(@host.get(action, "layers.0.drawing.plan.rules.0"), "value", v(76))
        |> ignore
        let edited = wait(() => invoke(step.val, [copied, action]))
        let replay = wait(() => open(prop(edited, "log")))
        for (id, span) in [("0", "90"), ("1", "76")] {
          let layers = base + id + ".geometry.layers."
          assert_true(
            @host.text(replay, layers + "0.drawing.plan.rules.0.value") == span,
          )
          for n in ["1", "2"] {
            assert_true(@host.text(replay, layers + n + ".reuse.sketch") == "1")
            assert_true(
              @host.same(@host.get(replay, layers + n + ".nodes.length"), v(0)),
            )
          }
        }
        put(@host.get(action, "layers.1.reuse"), "sketch", v(3)) |> ignore
        wait(() => call(check, "rejects", [invoke(step.val, [copied, action])]))
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(@host.get(api_bindings, "dependency_0.default"), [
    v("direct edits require v18, survive a copy and follow the link sketch"),
    v(fn() -> V {
      promise(() => {
        let source = wait(() => {
          call(prop(api_bindings, "dependency_2"), "readFile", [
            v("fixtures/geometry/direct-link.design.json"),
            v("utf8"),
          ])
        })
        let opened = wait(() => invoke(prop(doc, "openDesign"), [source]))
        let old = merge([
          obj([]),
          prop(opened, "log"),
          obj([("schema", v("moonmold.editable-design.v17"))]),
        ])
        wait(() => call(check, "rejects", [open(old)])) |> ignore
        let chapter = wait(() => invoke(prop(doc, "continueDesign"), [opened]))
        let copied = wait(() => {
          invoke(step.val, [
            chapter,
            obj([
              ("kind", v("duplicate")),
              ("source", v("i1")),
              ("id", v("i2")),
              ("origin", origin.val),
            ]),
          ])
        })
        let base = "state.request.parts."
        let target = base + "1.geometry"
        let action = invoke(global_value("structuredClone"), [
          @host.get(copied, target),
        ])
        let layers = "layers."
        for k in ["1", "2"] {
          assert_true(@host.text(action, layers + k + ".anchor").contains("i2"))
        }
        put(@host.get(action, "layers.0.drawing.plan.rules.0"), "value", v(80))
        |> ignore
        let changed = wait(() => invoke(step.val, [copied, action]))
        let replay = wait(() => open(prop(changed, "log")))
        assert_true(
          @host.text(replay, target + ".layers.0.drawing.plan.rules.0.value") ==
          "80",
        )
        assert_true(
          @host.text(
            replay,
            base + "0.geometry.layers.0.drawing.plan.rules.0.value",
          ) ==
          "100",
        )
        for index in ["0", "1"] {
          let shape = base + index + ".shape."
          assert_true(@host.text(replay, shape + "0") == "Direct")
          assert_true(@host.text(replay, shape + "2.occurrence") == "part")
          assert_true(@host.text(replay, shape + "3.1.x") == "2")
          assert_true(@host.text(replay, shape + "4.3.1") == "12")
        }
        for invalid in ["anchor", "unknown", "collapse"] {
          let bad = invoke(global_value("structuredClone"), [action])
          let last = @host.get(bad, "layers.2")
          if invalid == "anchor" {
            put(
              last,
              "anchor",
              @host.get(replay, base + "0.geometry.layers.2.anchor"),
            )
            |> ignore
          } else if invalid == "unknown" {
            put(last, "unknown", v(1)) |> ignore
          } else {
            put(@host.get(last, "form.1.1"), "x", v(100)) |> ignore
          }
          wait(() => call(check, "rejects", [invoke(step.val, [copied, bad])]))
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(@host.get(api_bindings, "dependency_0.default"), [
    v(
      "region sketches require v17, replay dimension edits and reject stale material",
    ),
    v(fn() -> V {
      promise(() => {
        let source = wait(() => {
          call(prop(api_bindings, "dependency_2"), "readFile", [
            v("fixtures/geometry/link.design.json"),
            v("utf8"),
          ])
        })
        let opened = wait(() => invoke(prop(doc, "openDesign"), [source]))
        let old = merge([
          obj([]),
          prop(opened, "log"),
          obj([("schema", v("moonmold.editable-design.v16"))]),
        ])
        wait(() => call(check, "rejects", [open(old)])) |> ignore
        let chapter = wait(() => invoke(prop(doc, "continueDesign"), [opened]))
        let path = "state.request.parts.0.geometry"
        let rule = "layers.0.drawing.plan.rules.0"
        fn copy_action() -> V {
          invoke(global_value("structuredClone"), [@host.get(chapter, path)])
        }
        let malformed = copy_action()
        put(@host.get(malformed, rule), "unknown", v(1)) |> ignore
        let lost = copy_action()
        put(@host.get(lost, "layers.0.drawing"), "selected", v(["missing"]))
        |> ignore
        for action in [malformed, lost] {
          wait(() => {
            call(check, "rejects", [invoke(step.val, [chapter, action])])
          })
          |> ignore
        }
        let edit = copy_action()
        put(@host.get(edit, rule), "value", v(80)) |> ignore
        let changed = wait(() => invoke(step.val, [chapter, edit]))
        let replay = wait(() => open(prop(changed, "log")))
        let dim = path + "." + rule + ".value"
        assert_true(@host.text(replay, dim) == "80")
        assert_true(@host.text(chapter, dim) == "100")
        undef()
      })
    }),
  ])
  |> ignore
  invoke(@host.get(api_bindings, "dependency_0.default"), [
    v(
      "associative references rebind local copies, retain peers and require v16",
    ),
    v(fn() -> V {
      promise(() => {
        for file in ["blind", "shaft"] {
          let source = wait(() => {
            call(prop(api_bindings, "dependency_2"), "readFile", [
              v("fixtures/geometry/" + file + ".design.json"),
              v("utf8"),
            ])
          })
          let opened = wait(() => invoke(prop(doc, "openDesign"), [source]))
          let old = merge([
            obj([]),
            prop(opened, "log"),
            obj([("schema", v("moonmold.editable-design.v15"))]),
          ])
          wait(() => call(check, "rejects", [open(old)])) |> ignore
          let chapter = wait(() => invoke(prop(doc, "continueDesign"), [opened]))
          let id = if file == "blind" { "i2" } else { "i3" }
          let duplicate = obj([
            ("kind", v("duplicate")),
            ("id", v(id)),
            ("source", v("i1")),
            ("origin", origin.val),
          ])
          let copied = wait(() => invoke(step.val, [chapter, duplicate]))
          let result = wait(() => open(prop(copied, "log")))
          let parts = "state.request.parts."
          let path = parts +
            (if file == "blind" { "1" } else { "2" }) +
            ".geometry"
          let layer = path + ".layers.0"
          assert_true(@host.text(result, layer + ".anchor").contains(id))
          if file == "blind" {
            assert_true(
              @host.text(result, layer + ".links.end.1.reference.occurrence") ==
              id,
            )
          } else {
            assert_true(
              @host.text(
                result,
                layer + ".links.profile.2.0.reference.occurrence",
              ) ==
              "i2",
            )
            assert_true(
              @host.text(
                result,
                layer + ".links.drives.0.source.reference.occurrence",
              ) ==
              "i2",
            )
            let bad = invoke(global_value("structuredClone"), [
              @host.get(result, path),
            ])
            put(@host.get(bad, "layers.0.links.drives.0"), "unknown", v(1))
            |> ignore
            let remove = obj([("kind", v("removeObject")), ("id", v("i2"))])
            for action in [bad, remove] {
              wait(() => {
                call(check, "rejects", [invoke(step.val, [result, action])])
              })
              |> ignore
            }
            let translate = obj([
              ("kind", v("move")),
              ("id", v("i2")),
              ("field", v("x")),
              ("value", v(36)),
            ])
            let moved = wait(() => invoke(step.val, [result, translate]))
            let again = wait(() => open(prop(moved, "log")))
            for i in ["0", "2"] {
              assert_true(
                @host.text(again, parts + i + ".shape.2.0.1.origin.x") == "36",
              )
              assert_true(
                @host.text(result, parts + i + ".shape.2.0.1.origin.x") == "40",
              )
            }
          }
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(@host.get(api_bindings, "dependency_0.default"), [
    v(
      "topology references are scoped to the copy, survive resizing and require v15",
    ),
    v(fn() -> V {
      promise(() => {
        let source = wait(() => {
          call(prop(api_bindings, "dependency_2"), "readFile", [
            v("fixtures/geometry/topology.design.json"),
            v("utf8"),
          ])
        })
        let opened = wait(() => invoke(prop(doc, "openDesign"), [source]))
        let log = prop(opened, "log")
        let old = merge([
          obj([]),
          log,
          obj([("schema", v("moonmold.editable-design.v14"))]),
        ])
        wait(() => call(check, "rejects", [open(old)])) |> ignore
        let chapter = wait(() => invoke(prop(doc, "continueDesign"), [opened]))
        let resized = wait(() => invoke(step.val, [chapter, width(120)]))
        assert_true(
          @host.text(resized, "state.request.parts.0.shape.1.1.1.origin.x") ==
          "60",
        )
        let duplicate = obj([
          ("kind", v("duplicate")),
          ("source", v("i1")),
          ("id", v("i2")),
          ("origin", origin.val),
        ])
        let copied = wait(() => invoke(step.val, [resized, duplicate]))
        let copy = @host.get(copied, "state.request.parts.1.geometry")
        let key = @host.text(copy, "layers.0.anchor")
        assert_true(key.contains("i2"))
        let original = @host.text(
          copied, "state.request.parts.0.geometry.layers.0.anchor",
        )
        assert_true(original.contains("i1"))
        let update = invoke(global_value("structuredClone"), [copy])
        put(@host.get(update, "layers.0.form"), "1", v(12)) |> ignore
        let updated = wait(() => invoke(step.val, [copied, update]))
        let result = wait(() => open(prop(updated, "log")))
        assert_true(
          @host.text(result, "state.request.parts.1.geometry.layers.0.anchor") ==
          key,
        )
        put(@host.get(update, "layers.0"), "anchor", v(original)) |> ignore
        wait(() => call(check, "rejects", [invoke(step.val, [copied, update])]))
        |> ignore
        let blank = wait(() => {
          invoke(prop(doc, "openDesign"), [prop(objects, "EMPTY")])
        })
        let pair = wait(() => invoke(step.val, [blank, box.val, cylinder.val]))
        let raw =
          #|{"kind":"mate","id":"i2","placement":["Attach",{"parent":"i1","source":"origin","target":"origin","joint":"Fixed","offset":{"x":0,"y":0,"z":0},"clocking":0,"size":"Independent"}]}
        let mate = call(global_value("JSON"), "parse", [v(raw)])
        put(@host.get(mate, "placement.1"), "source", v(original)) |> ignore
        let linked = wait(() => invoke(step.val, [pair, mate]))
        assert_true(
          @host.text(linked, "log.schema") == "moonmold.editable-design.v15",
        )
        let wider = wait(() => invoke(step.val, [linked, width(130)]))
        let again = wait(() => open(prop(wider, "log")))
        assert_true(
          @host.text(again, "state.request.assembly.instances.1.frame.origin.x") ==
          "65",
        )
        undef()
      })
    }),
  ])
  |> ignore
  fn assembly(mode : String, w : Int32) -> V {
    let raw =
      #|{"kind":"assembly","id":"i1","mode":"create","brief":"Manual","spec":{"family":"enclosure","width":100,"depth":60,"height":30,"base":2,"lid":3,"gap":0,"mounts":[8,3,8],"origin":[0,0,0]}}
    let a = call(global_value("JSON"), "parse", [v(raw)])
    put(a, "mode", v(mode)) |> ignore
    put(prop(a, "spec"), "width", v(w)) |> ignore
    a
  }
  invoke(@host.get(api_bindings, "dependency_0.default"), [
    v(
      "profile journals reopen offline, follow mate datums and preserve independent copy targets",
    ),
    v(fn() -> V {
      promise(() => {
        let mut arch = undef()
        for
          name in [
            "arch", "hook", "turn", "rim", "rail", "rib", "draft", "intersection",
            "boss", "blend", "solved", "spine", "stations", "network", "guided",
            "guided-linked", "path-loft",
          ] {
          let source = wait(() => {
            call(prop(api_bindings, "dependency_2"), "readFile", [
              v("fixtures/geometry/" + name + ".design.json"),
              v("utf8"),
            ])
          })
          let reopened = wait(() => invoke(prop(doc, "openDesign"), [source]))
          if name == "guided-linked" {
            let layer = @host.get(reopened, "log.changes.0.actions.0.layers.1")
            assert_true(@host.text(layer, "form.1.0.sketch") == "1")
            assert_true(@host.text(layer, "combine") == "Remove")
          }
          if name == "guided" {
            let action = invoke(global_value("structuredClone"), [
              @host.get(reopened, "log.changes.0.actions.0"),
            ])
            put(action, "create", v(false)) |> ignore
            let layer = @host.get(action, "layers.0")
            assert_true(@host.text(layer, "suggestion.step.op") == "guide")
            put(@host.get(layer, "form.1.0"), "z", v(26)) |> ignore
            let next = wait(() => invoke(step.val, [reopened, action]))
            let back = wait(() => open(prop(next, "log")))
            let shape = @host.get(back, "log.changes.1.actions.0.layers.0.form")
            assert_true(
              @host.text(shape, "2.0.dx") == "4" &&
              @host.text(shape, "1.0.z") == "26",
            )
            put(@host.get(layer, "form.2.0"), "vertex", v(99)) |> ignore
            wait(() => {
              call(check, "rejects", [invoke(step.val, [reopened, action])])
            })
            |> ignore
          }
          if name == "solved" {
            let saved = prop(reopened, "log")
            assert_true(
              @host.text(saved, "schema") == "moonmold.editable-design.v14",
            )
            let next = wait(() => {
              invoke(prop(doc, "continueDesign"), [reopened])
            })
            assert_true(
              @host.text(next, "log.schema") == "moonmold.editable-design.v14",
            )
            let old = merge([
              obj([]),
              saved,
              obj([("schema", prop(objects, "GEOMETRIC"))]),
            ])
            wait(() => call(check, "rejects", [open(old)])) |> ignore
            continue
          }
          assert_true(
            @host.text(reopened, "log.schema") == "moonmold.editable-design.v13",
          )
          if name == "arch" {
            arch = reopened
          }
        }
        let log = prop(arch, "log")
        let old = merge([
          obj([]),
          log,
          obj([("schema", prop(objects, "PLANNED"))]),
        ])
        wait(() => call(check, "rejects", [open(old)])) |> ignore
        fn action() -> V {
          let a = invoke(global_value("structuredClone"), [
            @host.get(log, "changes.0.actions.0"),
          ])
          put(a, "create", v(false)) |> ignore
          put(@host.get(a, "layers.0.form"), "1", v(16)) |> ignore
          a
        }
        let chapter = wait(() => invoke(prop(doc, "continueDesign"), [arch]))
        let pair = wait(() => invoke(step.val, [chapter, cylinder.val]))
        let raw =
          #|{"kind":"mate","id":"i2","placement":["Attach",{"parent":"i1","source":"g1.end","target":"origin","joint":"Fixed","offset":{"x":0,"y":0,"z":0},"clocking":0,"size":"Independent"}]}
        let mate = call(global_value("JSON"), "parse", [v(raw)])
        let linked = wait(() => invoke(step.val, [pair, mate]))
        let z = "state.request.assembly.instances.1.frame.origin.z"
        assert_true(@host.text(linked, z) == "12")
        let taller = wait(() => invoke(step.val, [linked, action()]))
        let again = wait(() => open(prop(taller, "log")))
        assert_true(@host.text(again, z) == "16")
        let duplicate = obj([
          ("kind", v("duplicate")),
          ("source", v("i1")),
          ("id", v("i3")),
          ("origin", origin.val),
        ])
        let copied = wait(() => invoke(step.val, [again, duplicate]))
        let copy = @host.get(copied, "state.request.parts.2.geometry")
        assert_true(@host.text(copy, "id") == "i3")
        let update = invoke(global_value("structuredClone"), [copy])
        put(@host.get(update, "layers.0.form"), "1", v(19)) |> ignore
        let changed = wait(() => invoke(step.val, [copied, update]))
        assert_true(@host.text(changed, z) == "16")
        assert_true(
          @host.text(changed, "state.request.parts.2.geometry.layers.0.form.1") ==
          "19",
        )
        let extra = action()
        put(@host.get(extra, "layers.0.nodes.1"), "unknown", v(1)) |> ignore
        let stale = action()
        put(@host.get(stale, "layers.1"), "anchor", v("g1.p99")) |> ignore
        let missing = action()
        put(@host.get(missing, "layers.1"), "anchor", v("origin")) |> ignore
        put(
          @host.get(missing, "layers.0"),
          "form",
          sequence([v("Turn"), v(270), v(48)]),
        )
        |> ignore
        for bad in [extra, stale, missing] {
          wait(() => call(check, "rejects", [invoke(step.val, [again, bad])]))
          |> ignore
        }
        let blank = wait(() => {
          invoke(prop(doc, "openDesign"), [prop(objects, "EMPTY")])
        })
        let stock = wait(() => invoke(step.val, [blank, box.val]))
        let boss = action()
        put(@host.get(boss, "layers.0"), "combine", v("Add")) |> ignore
        put(@host.get(boss, "layers.0"), "anchor", v("+X")) |> ignore
        let extended = wait(() => invoke(step.val, [stock, boss]))
        let wide = wait(() => invoke(step.val, [extended, width(130)]))
        let after = wait(() => open(prop(wide, "log")))
        assert_true(
          @host.text(after, "state.request.parts.0.shape.1.1.1.1.origin.x") ==
          "130",
        )
        undef()
      })
    }),
  ])
  |> ignore
  invoke(@host.get(api_bindings, "dependency_0.default"), [
    v(
      "a product is one atomic change with offline driven geometry and exact replay",
    ),
    v(fn() -> V {
      promise(() => {
        let blank = wait(() => {
          invoke(prop(doc, "openDesign"), [prop(objects, "EMPTY")])
        })
        let raw =
          #|{"kind":"designPlan","id":"i1","request":"Two plates","session":"ee10a203-1aa9-44db-bff5-3c97870a7525","model":"qwen3:4b-instruct","manual":false,"steps":[{"op":"box","args":[90,50,6]},{"op":"corner_holes","args":[4,8]},{"op":"box","args":[45,30,3]},{"op":"stack","args":[1,8]},{"op":"follow_width","args":[0.5,0]}]}
        fn action() -> V {
          call(global_value("JSON"), "parse", [v(raw)])
        }
        let applied = wait(() => invoke(step.val, [blank, action()]))
        let log = prop(applied, "log")
        assert_true(@host.text(log, "schema") == "moonmold.editable-design.v12")
        assert_true(
          @host.text(
            applied, "state.request.assembly.instances.1.frame.origin.z",
          ) ==
          "14",
        )
        let reopened = wait(() => open(log))
        let chapter = wait(() => invoke(prop(doc, "continueDesign"), [reopened]))
        let wide = wait(() => invoke(step.val, [chapter, width(130)]))
        let again = wait(() => open(prop(wide, "log")))
        assert_true(
          @host.text(again, "state.request.parts.1.featureTree.base.1") == "65",
        )
        let old = merge([
          obj([]),
          log,
          obj([("schema", prop(objects, "MATED"))]),
        ])
        wait(() => call(check, "rejects", [open(old)])) |> ignore
        let extra = action()
        put(@host.get(extra, "steps.0"), "target", v("i9")) |> ignore
        let invalid = action()
        put(@host.get(invalid, "steps.3.args"), "0", v(2)) |> ignore
        for
          changes in [
            [blank, extra],
            [blank, invalid],
            [blank, action(), width(125)],
            [reopened, action()],
          ] {
          wait(() => {
            call(check, "rejects", [
              invoke(
                step.val,
                FixedArray::makei(changes.length(), i => changes[i]),
              ),
            ])
          })
          |> ignore
        }
        undef()
      })
    }),
  ])
  |> ignore
  invoke(@host.get(api_bindings, "dependency_0.default"), [
    v("mate ownership, exact actions, release and offline chapter replay"),
    v(fn() -> V {
      promise(() => {
        let blank = wait(() => {
          invoke(prop(doc, "openDesign"), [prop(objects, "EMPTY")])
        })
        let pair = wait(() => invoke(step.val, [blank, box.val, cylinder.val]))
        let raw =
          #|{"kind":"mate","id":"i2","placement":["Attach",{"parent":"i1","source":"X","target":"Z","joint":["Revolute",0,90,30],"offset":{"x":0,"y":0,"z":0},"clocking":0,"size":["Follow","width","height",0.5,2]}]}
        fn change() -> V {
          call(global_value("JSON"), "parse", [v(raw)])
        }
        let ground = obj([
          ("kind", v("mate")),
          ("id", v("i1")),
          ("placement", v("Ground")),
        ])
        let fixed = wait(() => invoke(step.val, [pair, ground]))
        let built = wait(() => invoke(step.val, [fixed, change()]))
        let chapter = wait(() => invoke(prop(doc, "continueDesign"), [built]))
        let wide = wait(() => invoke(step.val, [chapter, width(140)]))
        let log = prop(wide, "log")
        assert_true(@host.text(log, "schema") == "moonmold.editable-design.v11")
        let again = wait(() => open(log))
        assert_true(@host.text(again, "state.request.parts.1.shape.3") == "72")
        let frames = "state.request.assembly.instances"
        assert_true(@host.text(again, frames + ".1.frame.z.x") == "1")
        let old = merge([
          obj([]),
          log,
          obj([("schema", prop(objects, "CONTEXTUAL"))]),
        ])
        wait(() => call(check, "rejects", [open(old)])) |> ignore
        let extra = change()
        put(@host.get(extra, "placement.1"), "unknown", v(0)) |> ignore
        let translate = obj([
          ("kind", v("move")),
          ("id", v("i1")),
          ("field", v("x")),
          ("value", v(10)),
        ])
        let size = obj([
          ("kind", v("parameter")),
          ("id", v("i2")),
          ("field", v(2)),
          ("value", v(10)),
        ])
        let remove = obj([("kind", v("removeObject")), ("id", v("i1"))])
        let broken = change()
        put(@host.get(broken, "placement.1"), "parent", v("i9")) |> ignore
        for bad in [extra, translate, size, remove, broken] {
          wait(() => call(check, "rejects", [invoke(step.val, [again, bad])]))
          |> ignore
        }
        let duplicate = obj([
          ("kind", v("duplicate")),
          ("id", v("i3")),
          ("source", v("i2")),
          ("origin", origin.val),
        ])
        let copied = wait(() => invoke(step.val, [again, duplicate]))
        assert_true(@host.text(copied, frames + ".2.frame.z.x") == "1")
        let release = obj([
          ("kind", v("mate")),
          ("id", v("i2")),
          ("placement", v("Release")),
        ])
        let free = wait(() => invoke(step.val, [copied, release]))
        let resized = wait(() => invoke(step.val, [free, width(160)]))
        assert_true(
          @host.text(resized, "state.request.parts.1.shape.3") == "72",
        )
        assert_true(@host.text(resized, frames + ".1.frame.z.x") == "1")
        undef()
      })
    }),
  ])
  |> ignore
  invoke(@host.get(api_bindings, "dependency_0.default"), [
    v(
      "member feature journals protect ownership, rebuild references and freeze independent copies",
    ),
    v(fn() -> V {
      promise(() => {
        let blank = wait(() => {
          invoke(prop(doc, "openDesign"), [prop(objects, "EMPTY")])
        })
        let group = wait(() => {
          invoke(step.val, [blank, assembly("create", 100)])
        })
        let raw =
          #|{"kind":"memberFeatures","root":"i1","id":"i2","tree":{"base":["Box",100,60,3],"steps":[{"id":1,"enabled":true,"operation":["Through",{"face":"+Z","profile":["Circle",3],"anchor_u":"min","anchor_v":"min","u":8,"v":8,"pattern":"Four"}]},{"id":2,"enabled":true,"operation":["Through",{"face":"+Z","profile":["Circle",5],"anchor_u":"mid","anchor_v":"mid","u":0,"v":0,"pattern":"Single"}]}],"next_id":3,"rules":[["Reference","2.diameter","i1","width",0.05,0]]}}
        fn change() -> V {
          call(global_value("JSON"), "parse", [v(raw)])
        }
        let altered = change()
        put(@host.get(altered, "tree.steps.0.operation.1.profile"), "1", v(4))
        |> ignore
        let stale = change()
        put(@host.get(stale, "tree.steps.1.operation.1.profile"), "1", v(8))
        |> ignore
        let foreign = change()
        put(foreign, "root", v("i3")) |> ignore
        let extra = change()
        put(extra, "source", v("i3")) |> ignore
        for bad in [altered, stale, foreign, extra] {
          wait(() => call(check, "rejects", [invoke(step.val, [group, bad])]))
          |> ignore
        }
        let linked = wait(() => invoke(step.val, [group, change()]))
        let copy = obj([
          ("kind", v("duplicate")),
          ("id", v("i7")),
          ("source", v("i2")),
          ("origin", obj([("x", v(200)), ("y", v(0)), ("z", v(0))])),
        ])
        let pair = wait(() => invoke(step.val, [linked, copy]))
        let chapter = wait(() => invoke(prop(doc, "continueDesign"), [pair]))
        let wide = wait(() => invoke(step.val, [chapter, assembly("edit", 140)]))
        let log = prop(wide, "log")
        let reopened = wait(() => open(log))
        assert_true(@host.text(log, "schema") == "moonmold.editable-design.v10")
        let old = merge([
          obj([]),
          log,
          obj([("schema", prop(objects, "LINKED"))]),
        ])
        wait(() => call(check, "rejects", [open(old)])) |> ignore
        let path = ".featureTree.steps.1.operation.1.profile.1"
        assert_true(@host.text(reopened, "state.request.parts.1" + path) == "7")
        assert_true(@host.text(reopened, "state.request.parts.6" + path) == "5")
        assert_true(
          !truthy(
            @host.get(reopened, "state.request.parts.6.featureTree.rules"),
          ),
        )
        let free = wait(() => {
          invoke(step.val, [reopened, assembly("unlink", 140)])
        })
        assert_true(
          !truthy(@host.get(free, "state.request.parts.1.featureTree.rules")),
        )
        call(check, "deepEqual", [
          @host.get(free, "state.request.parts.1.shape"),
          @host.get(reopened, "state.request.parts.1.shape"),
        ])
        |> ignore
        wait(() => call(check, "rejects", [invoke(step.val, [free, change()])]))
        |> ignore
        undef()
      })
    }),
  ])
  |> ignore
  invoke(@host.get(api_bindings, "dependency_0.default"), [
    v(
      "linked assemblies replay after reordering, preserve membership and release editable parts",
    ),
    v(fn() -> V {
      promise(() => {
        let blank = wait(() => {
          invoke(prop(doc, "openDesign"), [prop(objects, "EMPTY")])
        })
        let built = wait(() => {
          invoke(step.val, [blank, assembly("create", 100)])
        })
        let shifted = obj([
          ("kind", v("move")),
          ("id", v("i2")),
          ("field", v("x")),
          ("value", v(10)),
        ])
        let extra = assembly("edit", 125)
        put(prop(extra, "spec"), "unknown", v(1)) |> ignore
        let bad_id = assembly("edit", 120)
        put(bad_id, "id", v("i2")) |> ignore
        for
          bad in [
            width(120),
            shifted,
            assembly("create", 100),
            assembly("edit", 12),
            assembly("unlink", 122),
            extra,
            bad_id,
            obj([("kind", v("removeObject")), ("id", v("i3"))]),
          ] {
          wait(() => call(check, "rejects", [invoke(step.val, [built, bad])]))
          |> ignore
        }
        let reorder = obj([
          ("kind", v("reorder")),
          ("id", v("i4")),
          ("field", v("position")),
          ("value", v(0)),
        ])
        let sorted = wait(() => invoke(step.val, [built, reorder]))
        let chapter = wait(() => invoke(prop(doc, "continueDesign"), [sorted]))
        let wide = wait(() => invoke(step.val, [chapter, assembly("edit", 120)]))
        let saved = prop(wide, "log")
        let reopened = wait(() => open(saved))
        assert_true(@host.text(reopened, "state.ids.0") == "i4")
        assert_true(
          @host.text(
            reopened, "state.request.assembly.instances.0.frame.origin.x",
          ) ==
          "112",
        )
        assert_true(
          @host.text(built, "state.request.assembly.instances.3.frame.origin.x") ==
          "92",
        )
        let old = merge([
          obj([]),
          saved,
          obj([("schema", prop(objects, "CONSTRAINED"))]),
        ])
        wait(() => call(check, "rejects", [open(old)])) |> ignore
        let free = wait(() => {
          invoke(step.val, [reopened, assembly("unlink", 120)])
        })
        let changed = wait(() => invoke(step.val, [free, width(140)]))
        let final_doc = wait(() => open(prop(changed, "log")))
        assert_true(
          @host.text(final_doc, "state.request.parts.0.featureTree.base.1") ==
          "140",
        )
        assert_true(
          @host.text(final_doc, "state.request.parts.1.featureTree.base.1") ==
          "120",
        )
        assert_true(
          @host.text(final_doc, "log.schema") == "moonmold.editable-design.v9",
        )
        undef()
      })
    }),
  ])
  |> ignore
  invoke(@host.get(api_bindings, "dependency_0.default"), [
    v(
      "dimension links follow direct input, survive chapters and reject conflicts, stale values and downgrade",
    ),
    v(fn() -> V {
      promise(() => {
        let blank = wait(() => {
          invoke(prop(doc, "openDesign"), [prop(objects, "EMPTY")])
        })
        let raw =
          #|{"kind":"featureTree","id":"i1","tree":{"base":["Box",100,60,5],"steps":[{"id":1,"enabled":true,"operation":["Through",{"face":"+Z","profile":["Circle",5],"anchor_u":"mid","anchor_v":"mid","u":0,"v":0,"pattern":"Single"}]}],"next_id":2,"rules":[["Link","1.diameter","width",0.05,0],["Range","1.diameter",4,7,5],["Lock","height",5]]}}
        let action = call(global_value("JSON"), "parse", [v(raw)])
        let base = wait(() => invoke(step.val, [blank, box.val, action]))
        let chapter = wait(() => invoke(prop(doc, "continueDesign"), [base]))
        let wide = wait(() => invoke(step.val, [chapter, width(120)]))
        let log = prop(wide, "log")
        let restored = wait(() => open(log))
        assert_true(
          @host.text(restored, "log.schema") == "moonmold.editable-design.v8",
        )
        let path = "state.request.parts.0.featureTree.steps.0.operation.1.profile.1"
        assert_true(@host.text(base, path) == "5")
        assert_true(@host.text(restored, path) == "6")
        assert_true(
          @host.text(restored, "log.chapters.0.changes.0.actions.1.tree.base.1") ==
          "100",
        )
        let older = merge([
          obj([]),
          log,
          obj([("schema", prop(objects, "ASSISTED"))]),
        ])
        wait(() => call(check, "rejects", [open(older)])) |> ignore
        let locked = width(6)
        put(locked, "field", v(2)) |> ignore
        for invalid in [locked, width(200)] {
          wait(() => {
            call(check, "rejects", [invoke(step.val, [restored, invalid])])
          })
          |> ignore
        }
        let stale = call(global_value("JSON"), "parse", [v(raw)])
        put(@host.get(stale, "tree.base"), "1", v(120)) |> ignore
        wait(() => call(check, "rejects", [invoke(step.val, [restored, stale])]))
        |> ignore
        put(prop(action, "tree"), "extra", v(true)) |> ignore
        wait(() => {
          call(check, "rejects", [invoke(step.val, [restored, action])])
        })
        |> ignore
        assert_true(@host.text(restored, path) == "6")
        undef()
      })
    }),
  ])
  |> ignore
  invoke(@host.get(api_bindings, "dependency_0.default"), [
    v(
      "feature stock edits survive chapters, reject a downgraded journal and retain the original sketch",
    ),
    v(fn() -> V {
      promise(() => {
        let blank = wait(() => {
          invoke(prop(doc, "openDesign"), [prop(objects, "EMPTY")])
        })
        let base = wait(() => invoke(step.val, [blank, box.val]))
        let raw =
          #|{"kind":"featureTree","id":"i1","tree":{"base":["Box",100,60,5],"steps":[{"id":1,"enabled":true,"operation":["Through",{"face":"+Z","profile":["Circle",3.2],"anchor_u":"max","anchor_v":"min","u":5,"v":5,"pattern":"MirrorV"}]}],"next_id":2}}
        let action = call(global_value("JSON"), "parse", [v(raw)])
        let plate = wait(() => invoke(step.val, [base, action]))
        let chapter = wait(() => invoke(prop(doc, "continueDesign"), [plate]))
        let wide = wait(() => invoke(step.val, [chapter, width(120)]))
        let saved = prop(wide, "log")
        let reopened = wait(() => open(saved))
        let path = "state.request.parts.0.shape.2.0.1.x"
        assert_true(@host.text(plate, path) == "95")
        assert_true(@host.text(reopened, path) == "115")
        assert_true(
          @host.text(reopened, "log.chapters.0.changes.1.actions.0.tree.base.1") ==
          "100",
        )
        assert_true(
          @host.text(reopened, "log.schema") == "moonmold.editable-design.v6",
        )
        let downgrade = merge([
          obj([]),
          saved,
          obj([("schema", prop(objects, "STUDIO"))]),
        ])
        wait(() => call(check, "rejects", [open(downgrade)])) |> ignore
        wait(() => {
          call(check, "rejects", [invoke(step.val, [reopened, width(4)])])
        })
        |> ignore
        let intent = obj([
          ("request", v("Drill two holes")),
          ("model", v("qwen3:4b-instruct")),
          ("face", v("+Z")),
          ("focus", v(-1)),
          ("manual", v(false)),
        ])
        let assisted = merge([
          obj([]),
          action,
          obj([("kind", v("assistedFeatures")), ("intent", intent)]),
        ])
        let proposed = wait(() => invoke(step.val, [blank, box.val, assisted]))
        let continued = wait(() => {
          invoke(prop(doc, "continueDesign"), [proposed])
        })
        let resized = wait(() => invoke(step.val, [continued, width(120)]))
        let journal = prop(resized, "log")
        let restored = wait(() => open(journal))
        assert_true(
          @host.text(restored, "log.schema") == "moonmold.editable-design.v7",
        )
        assert_true(
          @host.text(
            restored, "log.chapters.0.changes.0.actions.1.intent.request",
          ) ==
          "Drill two holes",
        )
        assert_true(@host.text(restored, path) == "115")
        let older = merge([
          obj([]),
          journal,
          obj([("schema", prop(objects, "PARAMETRIC"))]),
        ])
        wait(() => call(check, "rejects", [open(older)])) |> ignore
        put(intent, "unknown", v(true)) |> ignore
        wait(() => call(check, "rejects", [invoke(step.val, [base, assisted])]))
        |> ignore
        put(prop(action, "tree"), "unknown", v(true)) |> ignore
        wait(() => call(check, "rejects", [invoke(step.val, [base, action])]))
        |> ignore
        assert_true(@host.text(reopened, path) == "115")
        undef()
      })
    }),
  ])
  |> ignore
}
