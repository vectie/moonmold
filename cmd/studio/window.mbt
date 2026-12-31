///|
// SDL3's 64-bit desktop ABI. The event union is 128 bytes. Borrowed
// buffers outlive each call. Window and renderer are owned by run().
extern "c" fn init_video(flags : UInt32) -> Byte = "SDL_Init"

///|
extern "c" fn quit_video() -> Unit = "SDL_Quit"

///|
extern "c" fn modifiers() -> UInt16 = "SDL_GetModState"

///|
#borrow(name)
extern "c" fn create_window(
  name : Bytes,
  w : Int32,
  h : Int32,
  flags : UInt64,
) -> UInt64 = "SDL_CreateWindow"

///|
extern "c" fn min_size(window : UInt64, w : Int32, h : Int32) -> Byte = "SDL_SetWindowMinimumSize"

///|
extern "c" fn destroy_window(window : UInt64) -> Unit = "SDL_DestroyWindow"

///|
extern "c" fn renderer(window : UInt64, name : UInt64) -> UInt64 = "SDL_CreateRenderer"

///|
extern "c" fn destroy_renderer(r : UInt64) -> Unit = "SDL_DestroyRenderer"

///|
extern "c" fn texture(
  r : UInt64,
  format : UInt32,
  mode : Int32,
  w : Int32,
  h : Int32,
) -> UInt64 = "SDL_CreateTexture"

///|
extern "c" fn destroy_texture(t : UInt64) -> Unit = "SDL_DestroyTexture"

///|
#borrow(pixels)
extern "c" fn upload(
  t : UInt64,
  rect : UInt64,
  pixels : FixedArray[Int32],
  pitch : Int32,
) -> Byte = "SDL_UpdateTexture"

///|
extern "c" fn draw(r : UInt64, t : UInt64, src : UInt64, dst : UInt64) -> Byte = "SDL_RenderTexture"

///|
extern "c" fn present(r : UInt64) -> Byte = "SDL_RenderPresent"

///|
#borrow(event)
extern "c" fn wait_event(event : FixedArray[Int32]) -> Byte = "SDL_WaitEvent"

///|
#borrow(event)
extern "c" fn wait_frame(event : FixedArray[Int32], ms : Int32) -> Byte = "SDL_WaitEventTimeout"

///|
#borrow(event)
extern "c" fn poll_event(event : FixedArray[Int32]) -> Byte = "SDL_PollEvent"

///|
fn Studio::event(
  s : Studio,
  e : FixedArray[Int32],
  controls : Array[Button],
) -> Bool raise {
  fn number(i : Int32) {
    Float::reinterpret_from_int(e[i]).to_double()
  }
  if s.editor is Some(_) &&
    (e[0] == 0x400 || e[0] == 0x402 || e[0] == 0x403 || e[0] == 0x1000) {
    return false
  }
  match e[0] {
    0x204 => true
    0x20f => {
      s.gesture = Idle
      false
    }
    0x206 => {
      if e[5] >= 900 && e[6] >= 600 {
        s.resize(e[5], e[6])
      }
      true
    }
    0x1000 => {
      // SDL_DropEvent.data on the same 64-bit native host as SDL_TextInputEvent.
      let ptr = e[10]
        .reinterpret_as_uint()
        .to_uint64()
        .lor(e[11].reinterpret_as_uint().to_uint64() << 32)
      guard ptr != 0 else { return false }
      let count = text_len(ptr).to_int()
      guard count > 0 else { return false }
      let buf = Bytes::make(count, 0)
      ignore(copy_text(buf, ptr, count.to_uint64()))
      s.drop_step(@utf8.decode(buf[:]))
      true
    }
    0x303 => {
      guard s.field is Some(n) else { return false }
      let ptr = e[6]
        .reinterpret_as_uint()
        .to_uint64()
        .lor(e[7].reinterpret_as_uint().to_uint64() << 32)
      if ptr != 0 {
        let count = text_len(ptr).to_int()
        if count > 0 && count <= 384 {
          let buf = Bytes::make(count, 0)
          ignore(copy_text(buf, ptr, count.to_uint64()))
          let text = @utf8.decode(buf[:])
          if s.typed.length() + text.length() <= 96 &&
            (
              n < 0 ||
              text
              .to_array()
              .every(c => (c >= '0' && c <= '9') || c == '-' || c == '.')
            ) {
            s.typed += text
          }
        }
      }
      true
    }
    0x300 => {
      s.key(e[7], e[8].land(3) != 0)
      true
    }
    0x400 =>
      !s.start && s.motion(number(7).to_int() - LEFT, number(8).to_int() - TOP)
    0x401 => {
      let x = number(7).to_int()
      let y = number(8).to_int()
      let button = e[6].land(255)
      if button == 1 {
        for item in controls {
          if x >= item.x &&
            y >= item.y &&
            x < item.x + item.width &&
            y < item.y + item.height {
            s.action(item.action)
            return true
          }
        }
      }
      if !s.start &&
        s.editor is None &&
        x >= LEFT &&
        y >= TOP &&
        x < LEFT + s.width &&
        y < TOP + s.height {
        let mod = modifiers().to_int()
        let mode = if button == 1 && mod.land(3) != 0 {
          2
        } else if button == 1 && mod.land(0x300) != 0 {
          3
        } else {
          button
        }
        s.begin(x - LEFT, y - TOP, mode)
      }
      true
    }
    0x402 => {
      if s.station is Some(a) && a.board is Some(b) {
        b.drag = None
      }
      if s.pad is Some(pad) {
        pad.release(s)
        return true
      }
      s.gesture = Idle
      false
    }
    0x403 => {
      if s.station is Some(a) && a.board is Some(b) && !b.picking {
        return false
      }
      let x = number(9) - LEFT.to_double()
      let y = number(10) - TOP.to_double()
      guard !s.start &&
        x >= 0 &&
        y >= 0 &&
        x < s.width.to_double() &&
        y < s.height.to_double() else {
        return false
      }
      let steps = if e[8] == 1 { -number(7) } else { number(7) }
      if s.pad is Some(pad) && !pad.project {
        pad.zoom(x, y, steps)
        return true
      }
      s.camera = s.camera.zoom(x, y, steps)
      s.drawing = None
      true
    }
    _ => false
  }
}

///|
fn run(s : Studio, once : Bool) -> Unit raise {
  guard init_video(0x20) != 0 else { fail("Unable to start the window system") }
  defer quit_video()
  let w = s.width + LEFT + RIGHT
  let h = s.height + TOP + FOOT
  let window = create_window(b"MoonMold", w, h, 0x20)
  guard window != 0 else { fail("Unable to open the design window") }
  defer destroy_window(window)
  ignore(min_size(window, 900, 600))
  let renderer = renderer(window, 0)
  guard renderer != 0 else { fail("Cannot start the renderer") }
  defer destroy_renderer(renderer)
  let e : FixedArray[Int32] = FixedArray::make(32, 0)
  let mut controls = []
  let mut redraw = true
  let mut editing = false
  while true {
    let width = s.width + LEFT + RIGHT
    let height = s.height + TOP + FOOT
    let pixels = Paint::open(width, height)
    defer pixels.close()
    let t = texture(renderer, 0x16161804, 1, width, height)
    guard t != 0 else { fail("Cannot allocate the window texture") }
    defer destroy_texture(t)
    while s.width + LEFT + RIGHT == width && s.height + TOP + FOOT == height {
      if editing != (s.field is Some(_)) {
        editing = s.field is Some(_)
        if editing {
          ignore(start_text(window))
        } else {
          ignore(stop_text(window))
        }
      }
      if redraw {
        controls = s.panel(pixels)
        guard upload(t, 0, pixels.canvas.colors, 4 * width) != 0 &&
          draw(renderer, t, 0, 0) != 0 &&
          present(renderer) != 0 else {
          fail("Cannot present the design window")
        }
        if once {
          return
        }
      }
      redraw = false
      if s.editor is Some(editor) &&
        editor.scan is Some(scan) &&
        scan.direction < 2 {
        scan.advance()
        redraw = true
        if scan.direction == 2 {
          s.message(scan.reason.filter(x => !x.is_empty()).join("   /   "))
        }
        if poll_event(e) == 0 {
          continue
        }
      } else if s.station is Some(a) && a.playing {
        if wait_frame(e, 90) == 0 {
          a.seek(s, a.frame + 1) catch {
            err => {
              a.playing = false
              s.message(err.to_string(), problem=true)
            }
          }
          redraw = true
          continue
        }
      } else if wait_event(e) == 0 {
        return
      }
      for i in 0..<64 {
        if e[0] == 0x100 || e[0] == 0x210 {
          return
        }
        let changed = s.event(e, controls) catch {
          err => {
            s.message(err.to_string(), problem=true)
            true
          }
        }
        redraw = redraw || changed
        if i == 63 || e[0] == 0x1000 || e[0] == 0x206 || poll_event(e) == 0 {
          break
        }
      }
    }
  }
}

///|
extern "c" fn start_text(w : UInt64) -> Byte = "SDL_StartTextInput"

///|
extern "c" fn stop_text(w : UInt64) -> Byte = "SDL_StopTextInput"

///|
extern "c" fn text_len(p : UInt64) -> UInt64 = "SDL_strlen"

///|
#borrow(b)
extern "c" fn copy_text(b : Bytes, p : UInt64, n : UInt64) -> UInt64 = "SDL_memmove"
