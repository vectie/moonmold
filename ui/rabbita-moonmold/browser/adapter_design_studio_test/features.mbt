///|
fn register_feature_test() -> Unit {
  let doc = prop(api_bindings, "dependency_3")
  let objects = prop(api_bindings, "dependency_4")
  let check = @host.get(api_bindings, "dependency_1.default")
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
