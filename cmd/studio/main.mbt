///|
extern "c" fn sdl_version() -> Int32 = "SDL_GetVersion"

///|
fn main {
  let args = @env.args()
  if args is [_, "version"] {
    println("vectie.moonmold.studio.v1")
    return
  }
  guard sdl_version() >= 3002000 else { fail("SDL 3.2 or newer is required") }
  let source = match args {
    [_, "open", path] | [_, "snapshot", path, _] =>
      @json.parse(@fs.read_file_to_string(path))
    [_] | [_, "smoke"] | [_, "snapshot", _] => plate()
    [_, "new"] => blank()
    _ =>
      fail(
        "moonmold-studio [new | open PROJECT | snapshot [PROJECT] PNG | smoke | version]",
      )
  }
  let s = Studio::new(source, 1200 - LEFT - RIGHT, 760 - TOP - FOOT)
  if args is ([_, "snapshot", path] | [_, "snapshot", _, path]) {
    let pixels = Paint::open(1200, 760)
    defer pixels.close()
    ignore(s.panel(pixels))
    @fs.write_bytes_to_file(path, pixels.canvas.png())
    return
  }
  s.start = args is [_, "new"]
  if !(args is [_, "smoke"]) {
    s.recovery = Some(
      fresh_file("MoonMold-Recovery-" + process_id().to_string(), ".mold.json"),
    )
  }
  if args is [_, "smoke"] {
    s.smoke()
  }
  run(s, args is [_, "smoke"])
}
