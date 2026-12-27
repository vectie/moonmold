///|
// Only idle workers can be borrowed. Concurrent candidates never share a
// response channel. A worker owns one workspace and one executable revision.
priv struct Session {
  cwd : V
  digest : V
  child : V
  mut idle : V
  mut failed : V
}

///|
let available : Ref[Session?] = Ref(None)

///|
fn Session::refs(self : Session, op : String) -> Unit {
  for
    handle in [
      self.child,
      prop(self.child, "stdin"),
      prop(self.child, "stdout"),
    ] {
    @host.call_void(handle, op, [])
  }
}

///|
fn Session::close(self : Session) -> Unit {
  invoke(global_value("clearTimeout"), [self.idle]) |> ignore
  if available.val is Some(prev) && same(prev.child, self.child) {
    available.val = None
  }
  @host.call_void(self.child, "kill", [])
}

///|
fn Session::release(self : Session) -> Unit {
  if available.val is Some(prev) {
    prev.close()
  }
  self.failed = undef()
  self.refs("unref")
  self.idle = invoke(global_value("setTimeout"), [
    v(fn() { self.close() }),
    v(30000),
  ])
  @host.call_void(self.idle, "unref", [])
  available.val = Some(self)
}

///|
fn borrow(cwd : V, digest : V) -> Session {
  if available.val is Some(prev) {
    available.val = None
    if same(prev.cwd, cwd) &&
      same(prev.digest, digest) &&
      !truthy(prop(prev.child, "killed")) {
      invoke(global_value("clearTimeout"), [prev.idle]) |> ignore
      prev.refs("ref")
      return prev
    }
    prev.close()
  }
  let child = invoke(prop(prop(api_bindings, "dependency_0"), "spawn"), [
    binary.val,
    sequence([v("scene-worker")]),
    obj([("cwd", cwd), ("stdio", sequence([v("pipe"), v("pipe"), v("ignore")]))]),
  ])
  let s : Session = { cwd, digest, child, idle: undef(), failed: undef(), }
  let disconnect = v(fn() {
    if truthy(s.failed) {
      invoke(s.failed, []) |> ignore
    } else if available.val is Some(prev) && same(prev.child, child) {
      available.val = None
    }
  })
  @host.call_void(child, "once", [v("close"), disconnect])
  for stream in [child, prop(child, "stdin"), prop(child, "stdout")] {
    @host.call_void(stream, "on", [v("error"), disconnect])
  }
  @host.call_void(prop(child, "stdout"), "setEncoding", [v("utf8")])
  s
}

///|
fn Session::request(self : Session, name : V, signal : V, timeout_ms : V) -> V {
  make(global_value("Promise"), [
    v(fn(resolve : V, reject : V) {
      let mut done = false
      let mut timer = undef()
      let mut data = undef()
      let mut cancel = undef()
      let output = prop(self.child, "stdout")
      fn settle(reply : V, timed : Bool) {
        if done {
          return
        }
        done = true
        invoke(global_value("clearTimeout"), [timer]) |> ignore
        @host.call_void(output, "off", [v("data"), data])
        if truthy(signal) {
          @host.call_void(signal, "removeEventListener", [v("abort"), cancel])
        }
        if !truthy(reply) {
          self.close()
          invoke(reject, [obj([("killed", v(timed))])]) |> ignore
        } else {
          self.release()
          if truthy(prop(reply, "ok")) {
            invoke(resolve, [prop(reply, "stats")]) |> ignore
          } else {
            invoke(reject, [obj([("diagnostic", prop(reply, "error"))])])
            |> ignore
          }
        }
      }
      self.failed = v(fn() { settle(undef(), false) })
      cancel = self.failed
      let mut line = ""
      data = v(fn(chunk : V) {
        line += string(chunk)
        if line.has_suffix("\n") {
          let parsed = @host.wrap_exception(() => {
            call(global_value("JSON"), "parse", [v(line)])
          })
          match parsed {
            Ok(reply) => settle(reply, false)
            Err(_) => settle(undef(), false)
          }
        }
      })
      @host.call_void(output, "on", [v("data"), data])
      timer = invoke(global_value("setTimeout"), [
        v(fn() { settle(undef(), true) }),
        timeout_ms,
      ])
      if truthy(signal) {
        if truthy(prop(signal, "aborted")) {
          settle(undef(), false)
          return
        }
        @host.call_void(signal, "addEventListener", [v("abort"), cancel])
      }
      @host.call_void(prop(self.child, "stdin"), "write", [
        combine(name, v("\n")),
      ])
    }),
  ])
}

///|
fn executable_digest() -> V {
  promise(() => {
    let bytes = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_2"), "readFile"), [binary.val])
    })
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_8"), "hash"), [bytes])
    })
  })
}

///|
fn build_revision(job : V, timeout_ms : V, signal : V) -> V {
  promise(() => {
    wait(() => {
      invoke(run.val, [
        v("moon"),
        sequence([
          v("build"),
          v("--target"),
          v("native"),
          v("--release"),
          v("cmd/native_cad"),
        ]),
        obj([
          ("cwd", root.val),
          ("timeout", timeout_ms),
          ("signal", signal),
          ("maxBuffer", v(65536)),
        ]),
      ])
    })
    |> ignore
    let digest = wait(() => executable_digest())
    let path = prop(prop(api_bindings, "dependency_3"), "default")
    let counts = wait(() => {
      borrow(call(path, "dirname", [job]), digest).request(
        call(path, "basename", [job]),
        signal,
        timeout_ms,
      )
    })
    obj([("digest", digest), ("counts", counts)])
  })
}
