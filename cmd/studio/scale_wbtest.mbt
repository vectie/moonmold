///|
test "128 occurrences retain 127 displays after one parameter change" {
  let t = Timeline::read(stock(["Feature", "seed", ["Box", 10, 8, 4]], "tile"))
  let instances = Array::makei(127, i => {
    let j = i + 1
    Instance::{
      slot: "tile-" + j.to_string(),
      group: 0,
      source: Shared("tile"),
      pose: @solid.translation(
        v((j % 16).to_double() * 12, (j / 16).to_double() * 10, 0),
      ),
    }
  })
  let table = t
    .table()
    .assign({ name: "Lift", unit: Millimetres, source: Fixed(0), })
    .bind(InstanceOffset("tile-127", 2), Some("Lift"))
  let layout = { ..t, instances: Some(instances), parameters: Some(table), }
  let cold = @bench.monotonic_clock_start()
  let original = rebuild(layout, None)
  let open_us = @bench.monotonic_clock_end(cold)
  let target = {
    ..layout,
    parameters: Some(
      table.assign({ name: "Lift", unit: Millimetres, source: Fixed(8), }),
    ),
  }
  let edit = @bench.monotonic_clock_start()
  let d = rebuild(target, Some(original))
  let edit_us = @bench.monotonic_clock_end(edit)
  let clean = @bench.monotonic_clock_start()
  let baseline = rebuild(target, None)
  let full_us = @bench.monotonic_clock_end(clean)
  assert_eq(d.source, baseline.source)
  assert_eq(d.revision.unwrap().step, baseline.revision.unwrap().step)
  assert_eq(d.parts.length(), 128)
  for i in 0..<128 {
    assert_eq(d.revision.unwrap().part(i).2, i != 127)
  }
  assert_eq(d.parts[127].body.bounds().0.z, 8.0)
  let s = Studio::new(vise_journal(target), 900, 600)
  let paint = Paint::open(900 + LEFT + RIGHT, 600 + TOP + FOOT)
  defer paint.close()
  let draw = @bench.monotonic_clock_start()
  ignore(s.panel(paint))
  let draw_us = @bench.monotonic_clock_end(draw)
  if @env.get_env_var("MOONMOLD_SCALE_EVIDENCE") is Some(dir) {
    let stats : Json = {
      "occurrences": 128,
      "retained": 127,
      "initial_us": open_us,
      "edit_us": edit_us,
      "clean_us": full_us,
      "paint_us": draw_us,
    }
    @fs.write_string_to_file(
      dir + "/scale.json",
      stats.stringify(indent=2) + "\n",
    )
    @fs.write_bytes_to_file(dir + "/scale.png", paint.canvas.png())
  }
}
