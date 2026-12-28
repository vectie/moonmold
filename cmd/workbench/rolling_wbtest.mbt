///|
test "author, revise, replay and remove a rolling intersection without changing the source surfaces" {
  let source = read_source(
    @fs.read_file_to_string("fixtures/kernel/rolling.scene.json"),
  )
  let d = Desk::open(source)
  let page = d.page(None)
  assert_true(
    page.contains("Round loop") &&
    page.contains("bowl/top") &&
    !page.contains("<script"),
  )
  assert_eq(d.model.parts[0].rims.length(), 1)
  revision(d, "action=round&rim=0&radius=0.01")
  let first = d.model.source
  assert_true(d.page(None).contains("Update radius"))
  assert_true(d.model.parts[0].volume < 273.5189196)
  revision(d, "action=radius&radius=0.3")
  let edited = d.model.source
  let volume = d.model.parts[0].volume
  assert_true(volume < 273.5189)
  let version = d.version
  assert_true(
    try {
      revision(d, "action=radius&radius=100")
      false
    } catch {
      _ => true
    },
  )
  assert_eq(d.version, version)
  assert_eq(d.model.source, edited)
  revision(d, "action=undo")
  assert_eq(d.model.source, first)
  revision(d, "action=redo")
  assert_eq(d.model.source, edited)
  let copy = Desk::open(read_source(edited.stringify()))
  revision(copy, "action=language")
  assert_true(copy.page(None).contains("移除圆角"))
  round_trip_volume(copy, volume)
  revision(copy, "action=sharp")
  assert_eq(copy.model.source, source)
}
