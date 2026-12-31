///|
test "local layout compilation and spatial queries at 1k, 5k and 10k" {
  let t = Timeline::read(stock(["Feature", "seed", ["Box", 10, 8, 4]], "tile"))
  let records : Array[Json] = []
  for n in [1000, 5000, 10000] {
    for varied in [false, true] {
      let pool = Array::makei(32, i => {
        scene_objects(
          stock(["Feature", "seed", ["Box", 10, 8, Json(i + 4)]], "tile"),
        )[0]
      })
      let copies = Array::makei(n - 1, i => {
        let j = i + 1
        Instance::{
          slot: "i" + j.to_string(),
          group: 0,
          source: if varied {
            Local(pool[j % 32])
          } else {
            Shared("tile")
          },
          pose: @solid.translation(
            v((j % 100).to_double() * 12, (j / 100).to_double() * 10, 0),
          ),
        }
      })
      let layout = { ..t, instances: Some(copies), }
      let start = @bench.monotonic_clock_start()
      let idx = layout.index_layout(None)
      let build = @bench.monotonic_clock_end(start)
      assert_eq(idx.compiled, if varied { 32 } else { 1 })
      let edit = copies.copy()
      edit[0] = { ..copies[0], pose: @solid.translation(v(9, 0, 0)), }
      let changed = { ..layout, instances: Some(edit), }
      let change = @bench.monotonic_clock_start()
      let next = changed.index_layout(Some(idx))
      let update = @bench.monotonic_clock_end(change)
      assert_eq(next.reused, n - 1)
      assert_eq(next.compiled, 0)
      let query = @bench.monotonic_clock_start()
      assert_eq(next.candidates(), [("tile", "i1")])
      let visible = next.window(v(0, 0, 0), v(35, 19, 10))
      let search = @bench.monotonic_clock_end(query)
      assert_eq(visible.length(), 6)
      let draw = @bench.monotonic_clock_start()
      let model = next.load(visible)
      let load = @bench.monotonic_clock_end(draw)
      assert_eq(model.parts.length(), 6)
      let baseline = changed.index_layout(None)
      assert_eq(
        baseline.load(baseline.window(v(0, 0, 0), v(35, 19, 10))).source,
        model.source,
      )
      records.push({
        "occurrences": n,
        "definitions": idx.compiled,
        "retained": next.reused,
        "index_us": build,
        "update_us": update,
        "query_pairs_us": search,
        "local_six_us": load,
      })
      if n == 10000 &&
        varied &&
        @env.get_env_var("MOONMOLD_SCALE_EVIDENCE") is Some(dir) {
        @fs.write_string_to_file(
          dir + "/layout.mold.json",
          vise_journal(changed).stringify(),
        )
      }
    }
  }
  if @env.get_env_var("MOONMOLD_SCALE_EVIDENCE") is Some(dir) {
    @fs.write_string_to_file(
      dir + "/layouts.json",
      Json(records).stringify(indent=2),
    )
  }
}

///|
test "a single local push on a 10000 part layout survives a clean parent reload" {
  let t = Timeline::read(stock(["Feature", "seed", ["Box", 10, 8, 4]], "tile"))
  let copies = Array::makei(9999, i => Instance::{
    slot: "i" + i.to_string(),
    group: 0,
    source: Shared("tile"),
    pose: @solid.translation(v(12.0 * (i + 1).to_double(), 0, 0)),
  })
  let layout = { ..t, instances: Some(copies), }
  let idx = layout.index_layout(None)
  let lo = v(12, 0, 0)
  let hi = v(34, 8, 10)
  let window = idx.load(idx.window(lo, hi))
  let edited = window.change(support(window, 0, "seed/top"), Offset(2))
  let (updated, next) = idx.merge_window(layout, window.source, edited, ["i0"])
  assert_eq(next.reused, 9999)
  assert_eq(next.compiled, 1)
  let clean = updated.index_layout(None)
  let loaded = clean.load(clean.window(lo, hi))
  assert_eq(loaded.source, next.load(next.window(lo, hi)).source)
  assert_eq(loaded.parts[0].volume, 480.0)
  assert_eq(loaded.parts[1].volume, 320.0)
  assert_true(
    try {
      ignore(next.merge_window(updated, window.source, edited, ["i0"]))
      false
    } catch {
      _ => true
    },
  )
}
