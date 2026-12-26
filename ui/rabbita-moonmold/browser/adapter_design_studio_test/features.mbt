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
