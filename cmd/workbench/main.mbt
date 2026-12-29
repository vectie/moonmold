///|
fn decoded(s : StringView) -> String raise {
  let out = Buffer()
  let mut i = 0
  while i < s.length() {
    match s[i] {
      '%' => {
        guard i + 2 < s.length() else { fail("Missing encoded byte") }
        let n = @string.parse_int(s[i + 1:i + 3], radix=16)
        guard n >= 0 && n <= 255 else { fail("Bad byte") }
        out.write_byte(n.to_byte())
        i += 3
      }
      '+' => {
        out.write_byte(b' ')
        i += 1
      }
      c => {
        guard c.to_int() < 128 else { fail("Expected encoded form") }
        out.write_byte(c.to_int().to_byte())
        i += 1
      }
    }
  }
  @utf8.decode(out.to_bytes())
}

///|
fn fields(body : Bytes) -> Map[String, String] raise {
  let form : Map[String, String] = Map([])
  for pair in @utf8.decode(body).split("&") {
    guard pair.split_once("=") is Some((key, value)) else {
      fail("Invalid form")
    }
    let k = decoded(key)
    guard !form.contains(k) else { fail("Repeated field") }
    form[k] = decoded(value)
  }
  form
}

///|
async fn serve(d : Desk, port : String) -> Unit {
  let server = @http.Server(@socket.Addr::parse("127.0.0.1:" + port), headers={
    "Content-Security-Policy": "default-src 'none'; script-src 'none'; img-src 'self'; style-src 'unsafe-inline'; form-action 'self'; frame-ancestors 'none'; base-uri 'none'",
    "Cache-Control": "no-store",
    "X-Content-Type-Options": "nosniff",
  })
  let host = "127.0.0.1:" + server.local_addr().port.to_string()
  println("http://" + host + "/")
  server.run_forever(allow_failure=true, max_connections=8) <| ((req, conn) => {
    async fn send(code : Int32, kind : String, bytes : Bytes) -> Unit {
      conn.send_response(code, if code == 200 { "OK" } else { "Error" }, extra_headers={
        "Content-Type": kind,
      })
      conn.write(bytes)
      conn.end_response()
    }
    let html = "text/html; charset=utf-8"
    if req.headers.get("Host") != Some(host) {
      send(403, "text/plain", b"Loopback only")
      return
    }
    match (req.meth, req.path) {
      (Get, "/") => send(200, html, @utf8.encode(d.page(None)))
      (Get, path) if d.book is Some(book) && book.active => {
        let review = book.view()
        if path == "/drawings.zip" && book.current.report is Some(_) {
          send(200, "application/zip", book.bundle())
        } else if path == "/detail.png?v=\{d.version}" &&
          review.report is None &&
          review.objects.search_by(id => id == book.part) is Some(i) {
          let (eye, up) = camera_at("top")
          let mesh = review.bodies[i].mesh(density=48)
          send(
            200,
            "image/png",
            @format.viewport([(mesh, 0x3c9688)], 896, 672, eye, up).png(),
          )
        } else if book.file(path, d.version) is Some((kind, value)) {
          send(200, kind, @utf8.encode(value))
        } else {
          send(404, "text/plain", b"No such drawing in the applied revision")
        }
      }
      (Get, path) if path == "/pair.json" ||
        path == "/a.sheets.json" ||
        path == "/b.sheets.json" ||
        path == "/shared.sheet.json" ||
        path == "/a.sheet.json" ||
        path == "/b.sheet.json" => {
        guard d.study is Some(s) else {
          send(404, "text/plain", b"No open sheet pair")
          return
        }
        let value = if path == "/pair.json" {
          Json(s.source)
        } else if path == "/shared.sheet.json" {
          guard s.source.shared(s.division) is Some(patch) else {
            send(404, "text/plain", b"No single open shared region")
            return
          }
          Json(patch)
        } else {
          let second = path.has_prefix("/b.")
          let recipes = s.selection(second).recipes
          if path.has_suffix(".sheets.json") && recipes.length() > 1 {
            s.source.sheet_set(second)
          } else if path.has_suffix(".sheet.json") && recipes is [recipe] {
            Json(recipe)
          } else {
            send(404, "text/plain", b"Check the sheet selection")
            return
          }
        }
        send(200, "application/json", @utf8.encode(value.stringify(indent=2)))
      }
      (Get, path) if path == "/sizes.json" || path == "/results.json" => {
        guard d.sizes is Some(s) else {
          send(404, "text/plain", b"No size table")
          return
        }
        let data = if path == "/sizes.json" {
          s.grid.source
        } else {
          s.grid.report
        }
        send(200, "application/json", @utf8.encode(data.stringify(indent=2)))
      }
      (Get, path) if path == "/sheet.zip?v=\{d.version}" &&
        d.study is None &&
        d.sizes is None &&
        d.model.revision.needs_sheet_copy() => {
        let files = d.model.revision.sheet_bundle() catch {
          _ => {
            send(
              422,
              html,
              @utf8.encode(d.page(Some("Sheet copy unavailable"))),
            )
            return
          }
        }
        let bytes = @format.zip(
          files.map(pair => (pair.0, @utf8.encode(pair.1))),
        )
        conn.send_response(200, "OK", extra_headers={
          "Content-Type": "application/zip",
          "Content-Disposition": "attachment; filename=sheet.zip",
        })
        conn.write(bytes)
        conn.end_response()
      }
      (Get, path) if path == "/model.step" || path == "/model.scene.json" => {
        let source = if d.sizes is Some(s) {
          guard s.selected() is Some(source) else {
            send(404, "text/plain", b"No valid size selected")
            return
          }
          source
        } else {
          d.model.source
        }
        if path == "/model.step" {
          send(
            200,
            "application/step",
            @utf8.encode(
              if d.sizes is Some(_) {
                @scene.step_text(source.stringify())
              } else {
                d.model.revision.step
              },
            ),
          )
        } else {
          send(
            200,
            "application/json",
            @utf8.encode(source.stringify(indent=2)),
          )
        }
      }
      (Get, path) if path.has_prefix("/view.png") &&
        d.sizes is Some(s) &&
        s.selected() is None =>
        send(404, "text/plain", b"No valid size selected")
      (Get, path) if path == "/rim.png?v=" + d.version.to_string() &&
        d.pending is Some(Rims(r)) =>
        send(200, "image/png", r.view(d.selected).png())
      (Get, path) if path == "/outline.svg?v=" + d.version.to_string() &&
        d.pending is Some(Profile(board)) =>
        send(200, "image/svg+xml", @utf8.encode(board.svg()))
      (Get, path) if path == "/view.png?v=" + d.version.to_string() =>
        send(200, "image/png", d.viewport().png())
      (Post, "/edit") => {
        guard req.headers.get("Origin") == Some("http://" + host) &&
          req.headers.get("Content-Type") ==
          Some("application/x-www-form-urlencoded") &&
          req.headers.get("Content-Length") is Some(length) &&
          (@string.parse_int(length) catch { _ => 99999999 }) <= 16000000 else {
          send(403, "text/plain", b"Invalid local form")
          return
        }
        let body = conn.read_all()
        d.edit(fields(body)) catch {
          e => {
            let note = e
              .to_string()
              .split(" FAILED: ")
              .to_array()
              .last()
              .unwrap()
              .to_owned()
            send(422, html, @utf8.encode(d.page(Some(note))))
            return
          }
        }
        conn.send_response(303, "See Other", extra_headers={ "Location": "/" })
        conn.end_response()
      }
      _ => send(404, "text/plain", b"Not found")
    }
  })
}

///|
async fn main {
  match @env.args() {
    [_, "version"] => println("vectie.moonmold.workbench.v1")
    [_, "build", input, output] => {
      guard !@fs.path_exists(output) else {
        fail("Choose a new output directory")
      }
      let text = @fs.read_file_to_string(input)
      let source = read_source(text).stringify()
      let step = @scene.step_text(source)
      ignore(@scene.Compiler::new().build(source, output))
      @fs.write_string_to_file(output + "/model.scene.json", source)
      @fs.write_string_to_file(output + "/model.step", step)
      @fs.write_string_to_file(output + "/source.txt", text)
      println(output)
    }
    [_, "serve", port, input] =>
      serve(Desk::open(read_source(@fs.read_file_to_string(input))), port)
    [_, "serve", port] => serve(Desk::open(sample()), port)
    [_] => serve(Desk::open(sample()), "0")
    _ => fail("moonmold [serve PORT [INPUT] | build INPUT NEW_DIRECTORY]")
  }
}
