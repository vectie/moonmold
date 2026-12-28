///|
fn register_exchange_test() -> Unit {
  let fs = prop(api_bindings, "dependency_2")
  let open = @host.get(api_bindings, "dependency_3.openDesign")
  let native = @host.get(api_bindings, "dependency_10.currentNative")
  let folder = "fixtures/geometry/"
  invoke(@host.get(api_bindings, "dependency_0.default"), [
    v("every editable geometry journal compiles and survives STEP exchange"),
    v(fn() -> V {
      promise(() => {
        let files = wait(() => call(fs, "readdir", [v(folder)]))
        let mut checked = 0
        for item in entries(files) {
          let file = @host.string(item)
          if !file.has_suffix(".design.json") {
            continue
          }
          let text = wait(() => {
            call(fs, "readFile", [v(folder + file), v("utf8")])
          })
          let opened = wait(() => invoke(open, [text]))
          let model = invoke(native, [prop(opened, "state")])
          let source = @host.string(
            call(global_value("JSON"), "stringify", [model]),
          )
          let before = @json.parse(source)
          let after = @scene.import_step(@scene.step_text(source))
          ignore(@scene.step_text(after.stringify()))
          guard before is { "objects": Array(parts), .. } &&
            after is { "objects": Array(reopened), .. } else {
            fail(file)
          }
          let engineering = parts.filter(p => {
            !(p is { "presentation_only": true, .. })
          })
          assert_true(
            engineering.length() > 0 &&
            engineering.length() == reopened.length(),
            msg=file,
          )
          for i, p in engineering {
            guard p is { "shape": shape, .. } &&
              reopened[i] is { "shape": other, .. } else {
              fail(file)
            }
            let a = @scene.boundary(shape)
            let b = @scene.boundary(other)
            a.validate()
            b.validate()
            let x = a.properties()
            let y = b.properties()
            if file == "fold.design.json" {
              // The two cubic profiles and the inclined bore are 12 times
              // the size of the independent section integral in folded_bore.
              assert_true(
                engineering.length() == 1 &&
                (x.volume_mm3 - 1.8286081259120335 * 1728).abs() < 0.0002,
                msg="Folded lens volume disagrees with the section integral",
              )
            }
            assert_true(
              a.edges.length() == b.edges.length() &&
              a.faces.length() == b.faces.length() &&
              (x.volume_mm3 - y.volume_mm3).abs() < 1.0e-7 * x.volume_mm3.max(1) &&
              (x.area_mm2 - y.area_mm2).abs() < 1.0e-7 * x.area_mm2.max(1),
              msg=file,
            )
          }
          checked += 1
        }
        assert_true(checked >= 19)
        undef()
      })
    }),
  ])
  |> ignore
}
