///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  opt,
  call,
  call_void,
  invoke,
  put,
  truthy,
  same,
  obj,
  merge,
  sequence,
  entries,
  exists,
  text,
  scalar,
  string,
  wait,
  promise,
  get,
  create,
}

///|
let api : V = obj([])

///|
fn l(en : String, zh : String) -> String {
  if text(global_value("navigator"), "language").has_prefix("zh") {
    zh
  } else {
    en
  }
}

///|
fn dom(key : String, args : FixedArray[V]) -> V {
  invoke(get(api, "dependency_0." + key), args)
}

///|
fn encode(item : V) -> String {
  string(call(global_value("JSON"), "stringify", [item]))
}

///|
fn list(items : Array[V]) -> V {
  sequence(FixedArray::makei(items.length(), i => items[i]))
}

///|
fn part_of(doc : V, id : V) -> V {
  let state = prop(doc, "state")
  if text(state, "type") != "scene" ||
    !truthy(call(prop(state, "ids"), "includes", [id])) ||
    string(invoke(get(api, "dependency_2.role"), [state, id])) != "model" {
    return undef()
  }
  let part = invoke(get(api, "dependency_3.occurrence"), [state, id])
  let def = call(invoke(get(api, "dependency_3.definitions"), [state]), "get", [
    prop(part, "part"),
  ])
  // Resize grips follow stock. A study must follow the actual resulting solid.
  let solid = string(@host.lookup(prop(def, "shape"), v(0)))
  if solid != "Box" && solid != "Cylinder" {
    return undef()
  }
  let body = invoke(get(api, "dependency_1.body"), [state, id])
  let shape = text(body, "kind")
  if shape != "box" && shape != "cylinder" {
    return undef()
  }
  let dims = if shape == "box" {
    ["width", "depth", "height"]
  } else {
    ["diameter", "diameter", "height"]
  }
  obj([
    ("schema", v("moonsuite.force-case.v1")),
    ("source_sha256", get(doc, "log.source_sha256")),
    ("revision", get(doc, "log.head")),
    ("occurrence", id),
    ("part", prop(part, "part")),
    ("units", v("mm,N,MPa")),
    ("shape", v(shape)),
    ("size_mm", list(dims.map(k => prop(body, k)))),
  ])
}

///|
fn with_geometry(study : V, geom : V) -> V {
  merge([obj([]), study, geom])
}

///|
priv struct Book {
  mut cases : Array[V]
  mut stamp : Int32
  mut worker : V
  mut latest : V
  mut key : String
}

///|
fn Book::stop(self : Book) -> Unit {
  if exists(self.worker) {
    call_void(self.worker, "terminate", [])
    self.worker = undef()
  }
}

///|
fn Book::compute(self : Book, input : V, done : (V) -> Unit) -> Unit {
  self.stop()
  let key = encode(input)
  if self.key == key && exists(self.latest) {
    done(self.latest)
    return
  }
  let path = create("URL", [v("./force-worker.mjs"), get(api, "meta.url")])
  let worker = create("Worker", [path, obj([("type", v("module"))])])
  self.worker = worker
  fn finish(result : V) {
    if !same(self.worker, worker) {
      return
    }
    self.stop()
    if text(result, "schema") == "moonmoon.force-result.v1" {
      self.key = key
      self.latest = result
      done(result)
    } else {
      done(undef())
    }
  }
  put(worker, "onerror", v(fn(_ : V) { finish(undef()) })) |> ignore
  put(worker, "onmessage", v(fn(e : V) { finish(prop(e, "data")) })) |> ignore
  call_void(worker, "postMessage", [v(key)])
}

///|
fn chapters(log : V) -> Array[V] {
  let items : Array[V] = []
  if exists(opt(log, "chapters")) {
    for c in entries(prop(log, "chapters")) {
      items.push(c)
    }
  }
  items.push(log)
  items
}

///|
// A study belongs only to the current ancestry. Undo can still recover
// later records with Redo until the user takes another branch.
fn active_cases(book : Book, log : V) -> Array[V] {
  if book.cases.is_empty() {
    return []
  }
  let heads : Map[String, Bool] = Map([])
  heads[text(log, "source_sha256")] = true
  for chapter in chapters(log) {
    heads[text(chapter, "digest")] = true
    for row in entries(prop(chapter, "changes")) {
      heads[text(row, "digest")] = true
    }
  }
  book.cases.filter(c => heads.contains(text(c, "revision")))
}

///|
// Recover geometry from the verified revision chain before using an imported
// study. Historical stresses are always recomputed, never read from disk.
async fn prior(doc : V, head : String) -> V {
  if text(doc, "log.head") == head {
    return doc
  }
  let log = prop(doc, "log")
  let archived : Array[V] = []
  let mut start = text(log, "source_sha256")
  for chapter in chapters(log) {
    let changes : Array[V] = []
    for row in entries(prop(chapter, "changes")) {
      if start == head {
        break
      }
      changes.push(row)
      start = text(row, "digest")
    }
    if start == head {
      let prefix = merge([
        obj([]),
        log,
        obj([("changes", list(changes)), ("head", v(head))]),
      ])
      if exists(opt(log, "chapters")) {
        put(prefix, "chapters", list(archived)) |> ignore
      }
      if exists(opt(log, "observations")) {
        put(prefix, "observations", sequence([])) |> ignore
      }
      return wait(() => {
        invoke(get(api, "dependency_3.openDesign"), [v(encode(prefix))])
      })
    }
    start = text(chapter, "digest")
    archived.push(chapter)
  }
  fail("Missing force revision")
}

///|
fn session(dialog : V) -> V {
  let book : Book = {
    cases: [],
    stamp: 0,
    worker: undef(),
    latest: undef(),
    key: "",
  }
  call_void(dialog, "addEventListener", [v("close"), v(fn() { book.stop() })])
  let schema = "moonmold.force-design.v1"
  fn read(raw : V) -> V {
    promise(() => {
      let envelope = if !@host.step_file(raw) && string(raw).contains(schema) {
        @host.checked(() => {
          call(global_value("JSON"), "parse", [call(raw, "trim", [])])
        })
      } else {
        undef()
      }
      if text(envelope, "schema") != schema {
        return wait(() => invoke(get(api, "dependency_3.openDesign"), [raw]))
      }
      let studies = opt(envelope, "studies")
      let error = l(
        "Invalid study. Open the original design.", "分析记录无效，请打开原始设计。",
      )
      guard truthy(call(global_value("Array"), "isArray", [studies])) &&
        scalar(studies, "length") <= 32 else {
        fail(error)
      }
      let doc = wait(() => {
        invoke(get(api, "dependency_3.openDesign"), [
          v(encode(prop(envelope, "design"))),
        ])
      })
      for c in entries(studies) {
        guard text(c, "schema") == "moonsuite.force-case.v1" &&
          truthy(call(global_value("Array"), "isArray", [opt(c, "force_n")])) &&
          scalar(prop(c, "force_n"), "length") == 3.0 else {
          fail(error)
        }
        let original = prior(doc, text(c, "revision"))
        let geom = part_of(original, prop(c, "occurrence"))
        guard exists(geom) && encode(with_geometry(c, geom)) == encode(c) else {
          fail(error)
        }
        book.cases.push(c)
      }
      doc
    })
  }
  fn save(log : V) -> V {
    let cases = active_cases(book, log)
    if cases.is_empty() {
      log
    } else {
      obj([("schema", v(schema)), ("design", log), ("studies", list(cases))])
    }
  }
  fn mount(rail : V, doc : V, id : V, allowed : V, refresh : V) {
    let geom = part_of(doc, id)
    let records = active_cases(book, prop(doc, "log")).filter(c => {
      same(prop(c, "occurrence"), id)
    })
    let name = l("Force analysis", "受力分析")
    fn open() {
      if !truthy(invoke(allowed, [])) {
        return
      }
      if !exists(geom) {
        let note = call(dialog, "querySelector", [v("[data-notice]")])
        put(note, "hidden", v(false)) |> ignore
        put(
          note,
          "textContent",
          v(
            l(
              "Select a native solid box or straight circular cylinder in Model.",
              "请在建模中选择原生实体长方体或直圆柱。",
            ),
          ),
        )
        |> ignore
        return
      }
      panel(book, geom, records, prop(doc, "log"), refresh)
    }
    let btn = dom("button", [rail, v(name), v(open)])
    put(prop(btn, "dataset"), "force", v("")) |> ignore
    let before = call(rail, "querySelector", [v("[data-tool=duplicate]")])
    call_void(rail, "insertBefore", [btn, before])
    if !exists(geom) {
      put(
        btn,
        "title",
        v(
          l(
            "Requires a native box or circular cylinder", "需要原生长方体或直圆柱",
          ),
        ),
      )
      |> ignore
      return
    }
    if records.last() is Some(last) {
      let input = with_geometry(last, geom)
      put(btn, "textContent", v(name + " …")) |> ignore
      book.compute(input, fn(result) {
        let suffix = if exists(result) {
          " · " + fmt(scalar(result, "max_mm")) + " mm"
        } else {
          l(" · Review", " · 待核对")
        }
        put(btn, "textContent", v(name + suffix)) |> ignore
      })
    }
    put(btn, "ariaLabel", v(name)) |> ignore
  }
  obj([
    ("read", v(read)),
    ("save", v(save)),
    ("mount", v(mount)),
    ("stamp", v(fn() { "|" + book.stamp.to_string() + "|" })),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api, bindings]))
  obj([("session", v(session))])
}
