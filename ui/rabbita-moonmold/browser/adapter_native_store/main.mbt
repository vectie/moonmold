///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  call,
  invoke,
  truthy,
  string,
  same,
  obj,
  merge,
  sequence,
  entries,
  fallback,
  default_value,
  type_name,
  wait,
  promise,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let hash : Ref[V] = Ref(undef())

///|
fn scoped(root : V, ref_value : V) -> V {
  promise(() => {
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_3"), "requireSupportedPath"), [
        ref_value,
      ])
    })
    |> ignore
    @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_3"), "assertWorkspaceRoot"), [
        root,
      ])
    })
    |> ignore
    if truthy(
        fallback(
          fallback(
            fallback(
              fallback(
                fallback(
                  fallback(
                    v(
                      !same(
                        wait(() => {
                          invoke(
                            prop(prop(api_bindings, "dependency_1"), "realpath"),
                            [root],
                          )
                        }),
                        root,
                      ),
                    ),
                    () => v(!same(v(type_name(ref_value)), v("string"))),
                  ),
                  () => v(!truthy(ref_value)),
                ),
                () => {
                  call(
                    prop(prop(api_bindings, "dependency_2"), "default"),
                    "isAbsolute",
                    [ref_value],
                  )
                },
              ),
              () => call(ref_value, "includes", [v("\\")]),
            ),
            () => call(ref_value, "includes", [v("\u0000")]),
          ),
          () => {
            call(call(ref_value, "split", [v("/")]), "some", [
              v(fn(x : V) -> V {
                return call(sequence([v(""), v("."), v("..")]), "includes", [x])
              }),
            ])
          },
        ),
      ) {
      @host.checked(() => {
        invoke(prop(prop(api_bindings, "dependency_4"), "reject"), [
          v("workspace-boundary"),
          v("canonical relative path required"),
        ])
      })
      |> ignore
    }
    let mut cursor : V = root
    for part in entries(call(ref_value, "split", [v("/")])) {
      @host.checked(() => {
        cursor = call(
          prop(prop(api_bindings, "dependency_2"), "default"),
          "join",
          [cursor, part],
        )
        cursor
      })
      |> ignore
      let attempted = wrap_async(() => {
        if truthy(
            call(
              wait(() => {
                invoke(prop(prop(api_bindings, "dependency_1"), "lstat"), [
                  cursor,
                ])
              }),
              "isSymbolicLink",
              [],
            ),
          ) {
          @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "reject"), [
              v("workspace-boundary"),
              v("symlinks are not accepted"),
            ])
          })
          |> ignore
        }
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let e = thrown
          if truthy(v(!same(prop(e, "code"), v("ENOENT")))) {
            return @host.reject(e)
          }
        }
      }
    }
    return cursor
  })
}

///|
let bytes_at : Ref[V] = Ref(undef())

///|
let json_at : Ref[V] = Ref(undef())

///|
fn maybe_json(w : V, r : V) -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      return wait(() => invoke(json_at.val, [w, r]))
    })
    match attempted {
      Ok(value) => return value
      Err(thrown) => {
        let e = thrown
        if truthy(v(same(prop(e, "code"), v("ENOENT")))) {
          return absent
        }
        return @host.reject(e)
      }
    }
  })
}

///|
fn immutable(w : V, r : V, value : V, arg_3 : V) -> V {
  promise(() => {
    let exclusive : V = default_value(arg_3, () => v(false))
    let file : V = wait(() => scoped(w, r))
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "mkdir"), [
        call(prop(prop(api_bindings, "dependency_2"), "default"), "dirname", [
          file,
        ]),
        obj([("recursive", v(true))]),
      ])
    })
    |> ignore
    let bytes : V = @host.checked(() => {
      v(
        string(
          invoke(prop(prop(api_bindings, "dependency_3"), "canonicalJson"), [
            value,
          ]),
        ) +
        "\n",
      )
    })
    let attempted = wrap_async(() => {
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "writeFile"), [
          file,
          bytes,
          obj([("flag", v("wx"))]),
        ])
      })
      |> ignore
      fallthrough
    })
    match attempted {
      Ok(value) => if !same(value, fallthrough) { return value }
      Err(thrown) => {
        let e = thrown
        if truthy(v(!same(prop(e, "code"), v("EEXIST")))) {
          return @host.reject(e)
        }
        if truthy(
            {
              let condition = exclusive
              if truthy(condition) {
                condition
              } else {
                v(
                  !same(
                    call(wait(() => invoke(bytes_at.val, [w, r])), "toString", []),
                    bytes,
                  ),
                )
              }
            },
          ) {
          @host.checked(() => {
            invoke(prop(prop(api_bindings, "dependency_4"), "reject"), [
              v("immutable-output-conflict"),
              r,
            ])
          })
          |> ignore
        }
      }
    }
    return bytes
  })
}

///|
fn artifact_digest(w : V, refs : V) -> V {
  promise(() => {
    let ids : V = sequence([])
    for r in entries(refs) {
      call(ids, "push", [
        v(
          string(r) +
          "|" +
          string(invoke(hash.val, [wait(() => invoke(bytes_at.val, [w, r]))])),
        ),
      ])
      |> ignore
    }
    return @host.checked(() => invoke(hash.val, [call(ids, "join", [v("\n")])]))
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  hash.val = v(fn(bytes : V) -> V {
    return v(
      "sha256:" +
      string(
        call(
          call(
            invoke(prop(prop(api_bindings, "dependency_0"), "createHash"), [
              v("sha256"),
            ]),
            "update",
            [bytes],
          ),
          "digest",
          [v("hex")],
        ),
      ),
    )
  })
  bytes_at.val = v(fn(w : V, r : V) -> V {
    promise(() => {
      return {
        let arguments : FixedArray[V] = [wait(() => scoped(w, r))]
        @host.checked(() => {
          invoke(
            prop(prop(api_bindings, "dependency_1"), "readFile"),
            arguments,
          )
        })
      }
    })
  })
  json_at.val = v(fn(w : V, r : V) -> V {
    promise(() => {
      return call(global_value("JSON"), "parse", [
        wait(() => invoke(bytes_at.val, [w, r])),
      ])
    })
  })
  obj([
    ("hash", hash.val),
    ("scoped", v(scoped)),
    ("bytesAt", bytes_at.val),
    ("jsonAt", json_at.val),
    ("maybeJson", v(maybe_json)),
    ("immutable", v(immutable)),
    ("artifactDigest", v(artifact_digest)),
  ])
}
