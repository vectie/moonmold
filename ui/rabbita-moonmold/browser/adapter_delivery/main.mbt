///|
using @host {
  type V,
  v,
  prop,
  global_value,
  undef,
  opt,
  call,
  invoke,
  make,
  put,
  lookup,
  truthy,
  string,
  number,
  same,
  combine,
  obj,
  without,
  merge,
  sequence,
  entries,
  spread,
  fallback,
  coalesce,
  then_value,
  default_value,
  type_name,
  wait,
  promise,
  scalar,
  throw_value,
  wrap_async,
  fallthrough,
  absent,
}

///|
let api_bindings : V = obj([])

///|
let k_root : Ref[V] = Ref(undef())

///|
let k_journal : Ref[V] = Ref(undef())

///|
let k_required_files : Ref[V] = Ref(undef())

///|
let sha : Ref[V] = Ref(undef())

///|
let json_text : Ref[V] = Ref(undef())

///|
let reject : Ref[V] = Ref(undef())

///|
fn exact(value : V, keys : V, label : V) -> V {
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(v(!truthy(value)), () => {
              call(global_value("Array"), "isArray", [value])
            }),
            () => v(!same(v(type_name(value)), v("object"))),
          ),
          () => {
            call(call(global_value("Object"), "keys", [value]), "some", [
              v(fn(key : V) -> V {
                return v(!truthy(call(keys, "includes", [key])))
              }),
            ])
          },
        ),
        () => {
          call(keys, "some", [
            v(fn(key : V) -> V {
              return v(
                !truthy(call(global_value("Reflect"), "has", [value, key])),
              )
            }),
          ])
        },
      ),
    ) {
    invoke(reject.val, [
      v("invalid-delivery-request"),
      v(
        string(label) +
        " must have exactly: " +
        string(call(keys, "join", [v(", ")])),
      ),
    ])
    |> ignore
  }
  undef()
}

///|
fn identity(value : V) -> V {
  return then_value(v(same(v(type_name(value)), v("string"))), () => {
    call(
      make(global_value("RegExp"), [
        v("^[a-zA-Z0-9][a-zA-Z0-9._:-]{0,127}$"),
        v(""),
      ]),
      "test",
      [value],
    )
  })
}

///|
fn text(value : V) -> V {
  return then_value(v(same(v(type_name(value)), v("string"))), () => {
    v(scalar(call(value, "trim", []), "length") > 0.0)
  })
}

///|
fn read_json(workspace : V, reference : V, arg_2 : V) -> V {
  promise(() => {
    let absent_value : V = default_value(arg_2, () => v(false))
    let attempted = wrap_async(() => {
      return call(global_value("JSON"), "parse", [
        wait(() => {
          invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
            call(prop(prop(api_bindings, "dependency_2"), "default"), "join", [
              workspace, reference,
            ]),
            v("utf8"),
          ])
        }),
      ])
    })
    match attempted {
      Ok(value) => return value
      Err(thrown) => {
        let error_value = thrown
        if truthy(
            then_value(absent_value, () => {
              v(same(prop(error_value, "code"), v("ENOENT")))
            }),
          ) {
          return absent
        }
        return @host.reject(error_value)
      }
    }
  })
}

///|
fn immutable(workspace : V, reference : V, bytes : V) -> V {
  promise(() => {
    let filename : V = @host.checked(() => {
      call(prop(prop(api_bindings, "dependency_2"), "default"), "join", [
        workspace, reference,
      ])
    })
    wait(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "mkdir"), [
        call(prop(prop(api_bindings, "dependency_2"), "default"), "dirname", [
          filename,
        ]),
        obj([("recursive", v(true))]),
      ])
    })
    |> ignore
    let attempted = wrap_async(() => {
      wait(() => {
        invoke(prop(prop(api_bindings, "dependency_1"), "writeFile"), [
          filename,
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
        let error_value = thrown
        if truthy(
            {
              let condition = v(!same(prop(error_value, "code"), v("EEXIST")))
              if truthy(condition) {
                condition
              } else {
                v(
                  !truthy(
                    call(
                      call(global_value("Buffer"), "from", [
                        wait(() => {
                          invoke(
                            prop(prop(api_bindings, "dependency_1"), "readFile"),
                            [filename],
                          )
                        }),
                      ]),
                      "equals",
                      [call(global_value("Buffer"), "from", [bytes])],
                    ),
                  ),
                )
              }
            },
          ) {
          @host.checked(() => {
            invoke(reject.val, [
              v("immutable-output-conflict"),
              v(
                "The retained delivery file " +
                string(reference) +
                " differs; use a new revision",
              ),
            ])
          })
          |> ignore
        }
      }
    }
    undef()
  })
}

///|
fn assert_brief(brief : V) -> V {
  exact(
    brief,
    sequence([
      v("contract_id"),
      v("commitment_ref"),
      v("revision"),
      v("project_id"),
      v("model_id"),
      v("intended_use"),
      v("units"),
      v("coordinate_frame"),
      v("dimensions_mm"),
      v("constraints"),
      v("deliverables"),
      v("review_criteria"),
      v("physical_authority"),
    ]),
    v("digital brief"),
  )
  |> ignore
  exact(
    prop(brief, "dimensions_mm"),
    sequence([v("width"), v("depth"), v("height")]),
    v("dimensions_mm"),
  )
  |> ignore
  if truthy(
      fallback(
        fallback(
          fallback(
            fallback(
              fallback(
                fallback(
                  fallback(
                    fallback(
                      fallback(
                        fallback(
                          fallback(
                            fallback(
                              fallback(
                                fallback(
                                  fallback(
                                    fallback(
                                      v(
                                        !same(
                                          prop(brief, "contract_id"),
                                          v("moonmold.digital-brief.v1"),
                                        ),
                                      ),
                                      () => {
                                        v(
                                          !truthy(
                                            identity(
                                              prop(brief, "commitment_ref"),
                                            ),
                                          ),
                                        )
                                      },
                                    ),
                                    () => {
                                      v(
                                        !truthy(
                                          identity(prop(brief, "project_id")),
                                        ),
                                      )
                                    },
                                  ),
                                  () => {
                                    v(
                                      !truthy(identity(prop(brief, "model_id"))),
                                    )
                                  },
                                ),
                                () => {
                                  v(
                                    !truthy(
                                      call(
                                        global_value("Number"),
                                        "isSafeInteger",
                                        [prop(brief, "revision")],
                                      ),
                                    ),
                                  )
                                },
                              ),
                              () => v(number(prop(brief, "revision")) < 1.0),
                            ),
                            () => v(!truthy(text(prop(brief, "intended_use")))),
                          ),
                          () => {
                            v(
                              !truthy(
                                call(
                                  sequence([v("mm"), v("cm"), v("m")]),
                                  "includes",
                                  [prop(brief, "units")],
                                ),
                              ),
                            )
                          },
                        ),
                        () => {
                          v(
                            !same(
                              prop(brief, "coordinate_frame"),
                              v("z-up-right-handed"),
                            ),
                          )
                        },
                      ),
                      () => {
                        v(!same(prop(brief, "physical_authority"), v(false)))
                      },
                    ),
                    () => {
                      call(
                        call(global_value("Object"), "values", [
                          prop(brief, "dimensions_mm"),
                        ]),
                        "some",
                        [
                          v(fn(value : V) -> V {
                            return fallback(
                              v(
                                !truthy(
                                  call(
                                    global_value("Number"),
                                    "isSafeInteger",
                                    [value],
                                  ),
                                ),
                              ),
                              () => v(number(value) <= 0.0),
                            )
                          }),
                        ],
                      )
                    },
                  ),
                  () => {
                    v(
                      !truthy(
                        call(global_value("Array"), "isArray", [
                          prop(brief, "constraints"),
                        ]),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !truthy(
                      call(prop(brief, "constraints"), "every", [v(text)]),
                    ),
                  )
                },
              ),
              () => {
                v(
                  !truthy(
                    call(global_value("Array"), "isArray", [
                      prop(brief, "review_criteria"),
                    ]),
                  ),
                )
              },
            ),
            () => v(!truthy(prop(prop(brief, "review_criteria"), "length"))),
          ),
          () => {
            v(!truthy(call(prop(brief, "review_criteria"), "every", [v(text)])))
          },
        ),
        () => {
          v(
            !same(
              invoke(
                prop(prop(api_bindings, "dependency_3"), "canonicalJson"),
                [prop(brief, "deliverables")],
              ),
              invoke(
                prop(prop(api_bindings, "dependency_3"), "canonicalJson"),
                [sequence([v("editable-source"), v("presentation")])],
              ),
            ),
          )
        },
      ),
    ) {
    invoke(reject.val, [
      v("invalid-digital-brief"),
      v(
        "Use a digital-only brief with positive integer primary-mass dimensions in mm (cylinder width/depth = nominal diameter), declared units, z-up-right-handed frame, editable-source + presentation, and named review criteria",
      ),
    ])
    |> ignore
  }
  undef()
}

///|
fn brief_reference(brief : V) -> V {
  let key : V = call(
    invoke(sha.val, [
      v(
        string(prop(brief, "project_id")) +
        "|" +
        string(prop(brief, "model_id")) +
        "|" +
        string(prop(brief, "commitment_ref")),
      ),
    ]),
    "slice",
    [v(7)],
  )
  return v(
    string(k_root.val) +
    "/briefs/" +
    string(key) +
    "-r" +
    string(prop(brief, "revision")) +
    ".json",
  )
}

///|
fn load_brief(workspace : V, reference : V) -> V {
  promise(() => {
    if truthy(
        @host.checked(() => {
          fallback(v(!same(v(type_name(reference)), v("string"))), () => {
            v(
              !truthy(
                call(
                  make(global_value("RegExp"), [
                    v(
                      "^" +
                      string(call(k_root.val, "replaceAll", [v("."), v("\\.")])) +
                      "/briefs/[a-f0-9]{64}-r[1-9][0-9]*\\.json$",
                    ),
                  ]),
                  "test",
                  [reference],
                ),
              ),
            )
          })
        }),
      ) {
      @host.checked(() => {
        invoke(reject.val, [
          v("invalid-brief-reference"),
          v("Select an exact frozen delivery brief"),
        ])
      })
      |> ignore
    }
    let bytes : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
        call(prop(prop(api_bindings, "dependency_2"), "default"), "join", [
          workspace, reference,
        ]),
      ])
    })
    let record : V = @host.checked(() => {
      call(global_value("JSON"), "parse", [bytes])
    })
    @host.checked(() => assert_brief(prop(record, "brief"))) |> ignore
    if truthy(
        @host.checked(() => {
          fallback(
            fallback(
              fallback(
                fallback(
                  v(
                    !same(
                      prop(record, "contract_id"),
                      v("moonmold.frozen-digital-brief.v1"),
                    ),
                  ),
                  () => {
                    v(!same(reference, brief_reference(prop(record, "brief"))))
                  },
                ),
                () => {
                  v(
                    !truthy(
                      call(global_value("Number"), "isSafeInteger", [
                        prop(record, "journal_prefix_length"),
                      ]),
                    ),
                  )
                },
              ),
              () => v(number(prop(record, "journal_prefix_length")) < 0.0),
            ),
            () => {
              v(
                !same(
                  v(type_name(prop(record, "journal_prefix_digest"))),
                  v("string"),
                ),
              )
            },
          )
        }),
      ) {
      @host.checked(() => {
        invoke(reject.val, [
          v("invalid-brief-reference"),
          v("Frozen brief record is invalid"),
        ])
      })
      |> ignore
    }
    return @host.checked(() => {
      obj([
        ("record", record),
        ("digest", invoke(sha.val, [bytes])),
        ("reference", reference),
      ])
    })
  })
}

///|
fn freeze_delivery_brief(workspace : V, body : V) -> V {
  promise(() => {
    @host.checked(() => exact(body, sequence([v("brief")]), v("freeze brief")))
    |> ignore
    @host.checked(() => assert_brief(prop(body, "brief"))) |> ignore
    let reference : V = @host.checked(() => brief_reference(prop(body, "brief")))
    let existing : V = wait(() => read_json(workspace, reference, v(true)))
    if truthy(existing) {
      if truthy(
          @host.checked(() => {
            v(
              !same(
                invoke(
                  prop(prop(api_bindings, "dependency_3"), "canonicalJson"),
                  [prop(existing, "brief")],
                ),
                invoke(
                  prop(prop(api_bindings, "dependency_3"), "canonicalJson"),
                  [prop(body, "brief")],
                ),
              ),
            )
          }),
        ) {
        @host.checked(() => {
          invoke(reject.val, [
            v("immutable-output-conflict"),
            v(
              "This commitment revision is already frozen; increment revision for changed dimensions or criteria",
            ),
          ])
        })
        |> ignore
      }
    } else {
      let journal : V = coalesce(
        wait(() => read_json(workspace, k_journal.val, v(true))),
        () => sequence([]),
      )
      wait(() => {
        immutable(
          workspace,
          reference,
          invoke(json_text.val, [
            obj([
              ("contract_id", v("moonmold.frozen-digital-brief.v1")),
              ("brief", prop(body, "brief")),
              (
                "frozen_at",
                call(make(global_value("Date"), []), "toISOString", []),
              ),
              ("journal_prefix_length", prop(journal, "length")),
              (
                "journal_prefix_digest",
                invoke(sha.val, [
                  invoke(
                    prop(prop(api_bindings, "dependency_3"), "canonicalJson"),
                    [journal],
                  ),
                ]),
              ),
              ("physical_authority", v(false)),
            ]),
          ]),
        )
      })
      |> ignore
    }
    let loaded : V = wait(() => load_brief(workspace, reference))
    return obj([
      ("reference", reference),
      ("digest", prop(loaded, "digest")),
      ("brief", prop(prop(loaded, "record"), "brief")),
    ])
  })
}

///|
fn package_root(package_id : V) -> V {
  if truthy(
      fallback(v(!same(v(type_name(package_id)), v("string"))), () => {
        v(
          !truthy(
            call(
              make(global_value("RegExp"), [v("^delivery-[a-f0-9]{64}$"), v("")]),
              "test",
              [package_id],
            ),
          ),
        )
      }),
    ) {
    invoke(reject.val, [
      v("invalid-delivery-id"),
      v("Select an exact delivery package"),
    ])
    |> ignore
  }
  return v(string(k_root.val) + "/deliveries/" + string(package_id))
}

///|
fn verified_delivery(workspace : V, package_id : V) -> V {
  promise(() => {
    let root : V = @host.checked(() => package_root(package_id))
    let bytes : V = wait(() => {
      invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
        call(prop(prop(api_bindings, "dependency_2"), "default"), "join", [
          workspace,
          v(string(root) + "/manifest.json"),
        ]),
      ])
    })
    let manifest : V = @host.checked(() => {
      call(global_value("JSON"), "parse", [bytes])
    })
    if truthy(
        @host.checked(() => {
          fallback(
            fallback(
              fallback(
                fallback(
                  fallback(
                    v(
                      !same(
                        prop(manifest, "contract_id"),
                        v("moonmold.digital-delivery.v1"),
                      ),
                    ),
                    () => v(!same(prop(manifest, "package_id"), package_id)),
                  ),
                  () => v(!same(prop(manifest, "physical_authority"), v(false))),
                ),
                () => {
                  v(
                    !truthy(
                      call(global_value("Array"), "isArray", [
                        prop(manifest, "files"),
                      ]),
                    ),
                  )
                },
              ),
              () => {
                v(
                  !same(
                    prop(prop(manifest, "files"), "length"),
                    prop(k_required_files.val, "length"),
                  ),
                )
              },
            ),
            () => {
              call(k_required_files.val, "some", [
                v(fn(name : V) -> V {
                  return v(
                    !same(
                      prop(
                        call(prop(manifest, "files"), "filter", [
                          v(fn(file : V) -> V {
                            return v(same(prop(file, "name"), name))
                          }),
                        ]),
                        "length",
                      ),
                      v(1),
                    ),
                  )
                }),
              ])
            },
          )
        }),
      ) {
      @host.checked(() => {
        invoke(reject.val, [
          v("incomplete-delivery"),
          v(
            "Delivery must retain editable source, presentation files, brief, validation, loss and change reports",
          ),
        ])
      })
      |> ignore
    }
    let files : V = sequence([])
    for file in entries(prop(manifest, "files")) {
      let mut content : V = undef()
      let attempted = wrap_async(() => {
        ({
          content = wait(() => {
            invoke(prop(prop(api_bindings, "dependency_1"), "readFile"), [
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "join",
                [workspace, root, prop(file, "name")],
              ),
            ])
          })
          content
        })
        |> ignore
        fallthrough
      })
      match attempted {
        Ok(value) => if !same(value, fallthrough) { return value }
        Err(thrown) => {
          let error_value = thrown
          if truthy(v(same(prop(error_value, "code"), v("ENOENT")))) {
            @host.checked(() => {
              invoke(reject.val, [
                v("incomplete-delivery"),
                v(
                  "Required delivery file is missing: " +
                  string(prop(file, "name")),
                ),
              ])
            })
            |> ignore
          }
          return @host.reject(error_value)
        }
      }
      if truthy(
          @host.checked(() => {
            fallback(
              v(!same(invoke(sha.val, [content]), prop(file, "sha256"))),
              () => v(!same(prop(content, "length"), prop(file, "bytes"))),
            )
          }),
        ) {
        @host.checked(() => {
          invoke(reject.val, [
            v("delivery-integrity"),
            v(
              "Delivery file no longer matches the manifest: " +
              string(prop(file, "name")),
            ),
          ])
        })
        |> ignore
      }
      @host.checked(() => {
        call(files, "push", [
          merge([
            obj([]),
            file,
            obj([("text", call(content, "toString", [v("utf8")]))]),
          ]),
        ])
      })
      |> ignore
    }
    let group_7019 : V = manifest
    let ignored_id : V = prop(group_7019, "package_id")
    let base : V = without(group_7019, ["package_id"])
    ({
      ignored_id |> ignore
      undef()
    })
    |> ignore
    if truthy(
        @host.checked(() => {
          fallback(
            fallback(
              v(
                !same(
                  prop(manifest, "source_digest"),
                  prop(
                    call(files, "find", [
                      v(fn(file : V) -> V {
                        return v(
                          same(prop(file, "name"), v("editable-source.json")),
                        )
                      }),
                    ]),
                    "sha256",
                  ),
                ),
              ),
              () => {
                v(
                  !same(
                    prop(manifest, "brief_digest"),
                    prop(
                      call(files, "find", [
                        v(fn(file : V) -> V {
                          return v(same(prop(file, "name"), v("brief.json")))
                        }),
                      ]),
                      "sha256",
                    ),
                  ),
                )
              },
            ),
            () => {
              v(
                !same(
                  package_id,
                  v(
                    "delivery-" +
                    string(
                      call(
                        invoke(sha.val, [
                          invoke(
                            prop(
                              prop(api_bindings, "dependency_3"),
                              "canonicalJson",
                            ),
                            [base],
                          ),
                        ]),
                        "slice",
                        [v(7)],
                      ),
                    ),
                  ),
                ),
              )
            },
          )
        }),
      ) {
      @host.checked(() => {
        invoke(reject.val, [
          v("delivery-integrity"),
          v("Delivery identity does not bind the exact source and manifest"),
        ])
      })
      |> ignore
    }
    return @host.checked(() => {
      obj([
        ("manifest", manifest),
        ("manifest_digest", invoke(sha.val, [bytes])),
        ("files", files),
      ])
    })
  })
}

///|
fn package_ids(workspace : V) -> V {
  promise(() => {
    let attempted = wrap_async(() => {
      return call(
        call(
          wait(() => {
            invoke(prop(prop(api_bindings, "dependency_1"), "readdir"), [
              call(
                prop(prop(api_bindings, "dependency_2"), "default"),
                "join",
                [workspace, k_root.val, v("deliveries")],
              ),
            ])
          }),
          "filter",
          [
            v(fn(id : V) -> V {
              return call(
                make(global_value("RegExp"), [
                  v("^delivery-[a-f0-9]{64}$"),
                  v(""),
                ]),
                "test",
                [id],
              )
            }),
          ],
        ),
        "sort",
        [],
      )
    })
    match attempted {
      Ok(value) => return value
      Err(thrown) => {
        let error_value = thrown
        if truthy(v(same(prop(error_value, "code"), v("ENOENT")))) {
          return sequence([])
        }
        return @host.reject(error_value)
      }
    }
  })
}

///|
fn previous_delivery(workspace : V, brief : V) -> V {
  promise(() => {
    let candidates : V = sequence([])
    for id in entries(wait(() => package_ids(workspace))) {
      let delivery : V = wait(() => verified_delivery(workspace, id))
      if truthy(
          then_value(
            then_value(
              then_value(
                v(
                  same(
                    prop(prop(delivery, "manifest"), "project_id"),
                    prop(brief, "project_id"),
                  ),
                ),
                () => {
                  v(
                    same(
                      prop(prop(delivery, "manifest"), "model_id"),
                      prop(brief, "model_id"),
                    ),
                  )
                },
              ),
              () => {
                v(
                  same(
                    prop(prop(delivery, "manifest"), "commitment_ref"),
                    prop(brief, "commitment_ref"),
                  ),
                )
              },
            ),
            () => {
              v(
                number(prop(prop(delivery, "manifest"), "brief_revision")) <
                number(prop(brief, "revision")),
              )
            },
          ),
        ) {
        @host.checked(() => call(candidates, "push", [delivery])) |> ignore
      }
    }
    @host.checked(() => {
      call(candidates, "sort", [
        v(fn(a : V, b : V) -> V {
          return fallback(
            v(
              number(prop(prop(b, "manifest"), "brief_revision")) -
              number(prop(prop(a, "manifest"), "brief_revision")),
            ),
            () => {
              v(
                number(prop(prop(b, "manifest"), "journal_index")) -
                number(prop(prop(a, "manifest"), "journal_index")),
              )
            },
          )
        }),
      ])
    })
    |> ignore
    return coalesce(lookup(candidates, v(0)), () => absent)
  })
}

///|
fn change_report(previous : V, source : V) -> V {
  let prior_source : V = if truthy(previous) {
    call(global_value("JSON"), "parse", [
      prop(
        call(prop(previous, "files"), "find", [
          v(fn(file : V) -> V {
            return v(same(prop(file, "name"), v("editable-source.json")))
          }),
        ]),
        "text",
      ),
    ])
  } else {
    absent
  }
  let before : V = make(global_value("Map"), [
    call(
      coalesce(opt(opt(prior_source, "model"), "objects"), () => sequence([])),
      "map",
      [
        v(fn(object_value : V) -> V {
          return sequence([prop(object_value, "object_id"), object_value])
        }),
      ],
    ),
  ])
  let after : V = make(global_value("Map"), [
    call(prop(prop(source, "model"), "objects"), "map", [
      v(fn(object_value : V) -> V {
        return sequence([prop(object_value, "object_id"), object_value])
      }),
    ]),
  ])
  return obj([
    ("contract_id", v("moonmold.digital-change-report.v1")),
    (
      "previous_package_id",
      coalesce(opt(opt(previous, "manifest"), "package_id"), () => absent),
    ),
    (
      "previous_source_digest",
      coalesce(opt(opt(previous, "manifest"), "source_digest"), () => absent),
    ),
    (
      "added",
      call(
        sequence(
          spread([
            v(call(global_value("Array"), "from", [call(after, "keys", [])])),
          ]).cast(),
        ),
        "filter",
        [v(fn(id : V) -> V { return v(!truthy(call(before, "has", [id]))) })],
      ),
    ),
    (
      "removed",
      call(
        sequence(
          spread([
            v(call(global_value("Array"), "from", [call(before, "keys", [])])),
          ]).cast(),
        ),
        "filter",
        [v(fn(id : V) -> V { return v(!truthy(call(after, "has", [id]))) })],
      ),
    ),
    (
      "changed",
      call(
        call(
          sequence(
            spread([
              v(call(global_value("Array"), "from", [call(after, "keys", [])])),
            ]).cast(),
          ),
          "filter",
          [
            v(fn(id : V) -> V {
              return then_value(call(before, "has", [id]), () => {
                v(
                  !same(
                    invoke(
                      prop(prop(api_bindings, "dependency_3"), "canonicalJson"),
                      [call(before, "get", [id])],
                    ),
                    invoke(
                      prop(prop(api_bindings, "dependency_3"), "canonicalJson"),
                      [call(after, "get", [id])],
                    ),
                  ),
                )
              })
            }),
          ],
        ),
        "map",
        [
          v(fn(id : V) -> V {
            return obj([
              ("object_id", id),
              ("before", call(before, "get", [id])),
              ("after", call(after, "get", [id])),
            ])
          }),
        ],
      ),
    ),
    ("review_required_for_this_revision", v(true)),
    ("prior_files_and_reviews_preserved", v(true)),
    ("physical_authority", v(false)),
  ])
}

///|
fn build_delivery(workspace : V, body : V, load_run : V) -> V {
  promise(() => {
    @host.checked(() => {
      exact(
        body,
        sequence([v("attempt_id"), v("brief_ref")]),
        v("build delivery"),
      )
    })
    |> ignore
    if truthy(v(!truthy(identity(prop(body, "attempt_id"))))) {
      @host.checked(() => {
        invoke(reject.val, [
          v("invalid-delivery-request"),
          v("Select a durable execution attempt"),
        ])
      })
      |> ignore
    }
    let selected : V = wait(() => invoke(load_run, [prop(body, "attempt_id")]))
    if truthy(
        fallback(
          fallback(
            fallback(
              fallback(v(!truthy(selected)), () => {
                v(
                  !same(
                    prop(prop(prop(selected, "request"), "operation"), "method"),
                    v("representation.export"),
                  ),
                )
              }),
              () => {
                v(
                  !same(
                    prop(
                      prop(
                        prop(prop(selected, "request"), "operation"),
                        "params",
                      ),
                      "representation",
                    ),
                    v("presentation"),
                  ),
                )
              },
            ),
            () => {
              v(
                !same(
                  prop(prop(selected, "flow_request"), "operation"),
                  v("spatial.operation.execute"),
                ),
              )
            },
          ),
          () => {
            v(!same(prop(prop(selected, "receipt"), "outcome"), v("applied")))
          },
        ),
      ) {
      @host.checked(() => {
        invoke(reject.val, [
          v("delivery-export-required"),
          v(
            "Execute a fresh presentation export before preparing its downloadable model package; a replayed no-op export cannot bind later geometry",
          ),
        ])
      })
      |> ignore
    }
    let group_10166 : V = wait(() => {
      load_brief(workspace, prop(body, "brief_ref"))
    })
    let record : V = prop(group_10166, "record")
    let brief_digest : V = prop(group_10166, "digest")
    let brief : V = prop(record, "brief")
    if truthy(
        fallback(
          v(
            !same(
              prop(prop(selected, "request"), "project_id"),
              prop(brief, "project_id"),
            ),
          ),
          () => {
            v(
              !same(
                prop(prop(selected, "request"), "model_id"),
                prop(brief, "model_id"),
              ),
            )
          },
        ),
      ) {
      @host.checked(() => {
        invoke(reject.val, [
          v("brief-model-mismatch"),
          v("Selected export belongs to another brief model"),
        ])
      })
      |> ignore
    }
    let journal : V = wait(() => read_json(workspace, k_journal.val, undef()))
    let index : V = @host.checked(() => {
      call(journal, "findIndex", [
        v(fn(entry : V) -> V {
          return v(
            same(
              prop(prop(entry, "flow_request"), "attempt_id"),
              prop(body, "attempt_id"),
            ),
          )
        }),
      ])
    })
    if truthy(
        @host.checked(() => {
          fallback(
            fallback(v(number(index) < 0.0), () => {
              v(number(prop(record, "journal_prefix_length")) > number(index))
            }),
            () => {
              v(
                !same(
                  invoke(sha.val, [
                    invoke(
                      prop(prop(api_bindings, "dependency_3"), "canonicalJson"),
                      [
                        call(journal, "slice", [
                          v(0),
                          prop(record, "journal_prefix_length"),
                        ]),
                      ],
                    ),
                  ]),
                  prop(record, "journal_prefix_digest"),
                ),
              )
            },
          )
        }),
      ) {
      @host.checked(() => {
        invoke(reject.val, [
          v("brief-not-frozen-before-work"),
          v(
            "Freeze the brief before its design change and export; earlier outputs cannot be retrospectively bound",
          ),
        ])
      })
      |> ignore
    }
    let entries_value : V = @host.checked(() => {
      call(call(journal, "slice", [v(0), combine(index, v(1))]), "filter", [
        v(fn(entry : V) -> V {
          return then_value(
            v(
              same(
                prop(prop(entry, "spatial_request"), "project_id"),
                prop(brief, "project_id"),
              ),
            ),
            () => {
              v(
                same(
                  prop(prop(entry, "spatial_request"), "model_id"),
                  prop(brief, "model_id"),
                ),
              )
            },
          )
        }),
      ])
    })
    let new_entries : V = @host.checked(() => {
      call(
        call(journal, "slice", [
          prop(record, "journal_prefix_length"),
          combine(index, v(1)),
        ]),
        "filter",
        [
          v(fn(entry : V) -> V {
            return then_value(
              v(
                same(
                  prop(prop(entry, "spatial_request"), "project_id"),
                  prop(brief, "project_id"),
                ),
              ),
              () => {
                v(
                  same(
                    prop(prop(entry, "spatial_request"), "model_id"),
                    prop(brief, "model_id"),
                  ),
                )
              },
            )
          }),
        ],
      )
    })
    if truthy(
        @host.checked(() => {
          call(new_entries, "some", [
            v(fn(entry : V) -> V {
              return v(
                !truthy(
                  call(
                    prop(prop(entry, "spatial_request"), "reference_artifacts"),
                    "includes",
                    [prop(body, "brief_ref")],
                  ),
                ),
              )
            }),
          ])
        }),
      ) {
      @host.checked(() => {
        invoke(reject.val, [
          v("brief-not-bound"),
          v(
            "The revised design operations and export must reference the frozen brief; create a new bound design revision",
          ),
        ])
      })
      |> ignore
    }
    let provenance : V = sequence([])
    let operations : V = sequence([])
    let mut applied_design_change : V = v(false)
    for entry in entries(entries_value) {
      let run : V = wait(() => {
        invoke(load_run, [prop(prop(entry, "flow_request"), "attempt_id")])
      })
      if truthy(
          @host.checked(() => {
            fallback(
              fallback(
                fallback(
                  fallback(v(!truthy(run)), () => {
                    v(
                      !same(
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_3"),
                            "canonicalJson",
                          ),
                          [prop(run, "request")],
                        ),
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_3"),
                            "canonicalJson",
                          ),
                          [prop(entry, "spatial_request")],
                        ),
                      ),
                    )
                  }),
                  () => {
                    v(
                      !same(
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_3"),
                            "canonicalJson",
                          ),
                          [prop(run, "flow_request")],
                        ),
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_3"),
                            "canonicalJson",
                          ),
                          [prop(entry, "flow_request")],
                        ),
                      ),
                    )
                  },
                ),
                () => {
                  v(
                    !same(
                      opt(
                        prop(prop(run, "receipt"), "backend_qualification"),
                        "selected_backend",
                      ),
                      prop(
                        prop(
                          prop(api_bindings, "dependency_4"),
                          "DELIVERY_BACKEND",
                        ),
                        "mode",
                      ),
                    ),
                  )
                },
              ),
              () => {
                v(
                  !same(
                    opt(
                      prop(prop(run, "receipt"), "backend_qualification"),
                      "blender_evidence",
                    ),
                    v(false),
                  ),
                )
              },
            )
          }),
        ) {
        @host.checked(() => {
          invoke(reject.val, [
            v("delivery-lineage-mismatch"),
            v(
              "Journal source is not bound to its deterministic adapter receipt",
            ),
          ])
        })
        |> ignore
      }
      @host.checked(() => {
        call(provenance, "push", [
          obj([
            ("attempt_id", prop(prop(run, "flow_request"), "attempt_id")),
            ("receipt_digest", prop(prop(run, "result"), "output_digest")),
            ("outcome", prop(prop(run, "receipt"), "outcome")),
            ("before_digest", prop(prop(run, "receipt"), "before_digest")),
            ("after_digest", prop(prop(run, "receipt"), "after_digest")),
          ]),
        ])
      })
      |> ignore
      if truthy(v(same(prop(prop(run, "receipt"), "outcome"), v("applied")))) {
        @host.checked(() => {
          call(operations, "push", [
            prop(prop(entry, "spatial_request"), "operation"),
          ])
        })
        |> ignore
        if truthy(
            @host.checked(() => {
              then_value(call(new_entries, "includes", [entry]), () => {
                v(
                  !truthy(
                    call(
                      sequence([v("representation.export"), v("scene.validate")]),
                      "includes",
                      [
                        prop(
                          prop(prop(entry, "spatial_request"), "operation"),
                          "method",
                        ),
                      ],
                    ),
                  ),
                )
              })
            }),
          ) {
          @host.checked(() => {
            applied_design_change = v(true)
            applied_design_change
          })
          |> ignore
        }
      }
    }
    if truthy(v(!truthy(applied_design_change))) {
      @host.checked(() => {
        invoke(reject.val, [
          v("brief-not-bound"),
          v(
            "The frozen brief needs an actually applied design operation; replayed no-ops do not establish a new design revision",
          ),
        ])
      })
      |> ignore
    }
    let model : V = @host.checked(() => {
      invoke(prop(prop(api_bindings, "dependency_4"), "reconstructModel"), [
        operations,
      ])
    })
    let cylinders : V = @host.checked(() => {
      call(prop(model, "objects"), "filter", [
        v(fn(object_value : V) -> V {
          return v(same(prop(object_value, "kind"), v("cylinder")))
        }),
      ])
    })
    let has_cylinder_history : V = @host.checked(() => {
      call(operations, "some", [
        v(fn(operation : V) -> V {
          return v(same(prop(operation, "method"), v("scene.create-cylinder")))
        }),
      ])
    })
    let primary : V = @host.checked(() => {
      call(prop(model, "objects"), "find", [
        v(fn(object_value : V) -> V {
          return v(same(prop(object_value, "object_id"), v("primary-mass")))
        }),
      ])
    })
    if truthy(
        @host.checked(() => {
          fallback(
            fallback(
              fallback(v(!truthy(primary)), () => {
                v(
                  !same(
                    invoke(
                      prop(prop(api_bindings, "dependency_3"), "canonicalJson"),
                      [
                        invoke(
                          prop(
                            prop(api_bindings, "dependency_4"),
                            "primaryDimensions",
                          ),
                          [primary],
                        ),
                      ],
                    ),
                    invoke(
                      prop(prop(api_bindings, "dependency_3"), "canonicalJson"),
                      [prop(brief, "dimensions_mm")],
                    ),
                  ),
                )
              }),
              () => v(!same(prop(model, "units"), prop(brief, "units"))),
            ),
            () => {
              v(
                !same(
                  prop(model, "coordinate_frame"),
                  prop(brief, "coordinate_frame"),
                ),
              )
            },
          )
        }),
      ) {
      @host.checked(() => {
        invoke(reject.val, [
          v("brief-dimensions-mismatch"),
          v(
            "The primary-mass dimensions, units or frame differ from the frozen brief; correct the design or freeze a new brief revision",
          ),
        ])
      })
      |> ignore
    }
    let source : V = @host.checked(() => {
      obj([
        (
          "contract_id",
          if truthy(has_cylinder_history) {
            v("moonmold.editable-primitive-source.v1")
          } else {
            v("moonmold.editable-box-source.v1")
          },
        ),
        ("project_id", prop(brief, "project_id")),
        ("model_id", prop(brief, "model_id")),
        ("brief_ref", prop(body, "brief_ref")),
        ("brief_digest", brief_digest),
        (
          "backend",
          prop(prop(api_bindings, "dependency_4"), "DELIVERY_BACKEND"),
        ),
        ("dimension_units", v("mm")),
        ("translation_units", v("mm")),
        ("model", model),
        (
          "operations",
          call(operations, "filter", [
            v(fn(op : V) -> V {
              return v(
                !truthy(
                  call(
                    sequence([v("representation.export"), v("scene.validate")]),
                    "includes",
                    [prop(op, "method")],
                  ),
                ),
              )
            }),
          ]),
        ),
        ("provenance", provenance),
        ("physical_authority", v(false)),
        (
          "editing_notes",
          if truthy(has_cylinder_history) {
            v(
              "Edit semantic operation parameters as a new brief/request revision in the operator. Re-declaring a box or cylinder replaces its kind/dimensions/sides and resets translation/material. Cylinder radius/height are mm; sides explicitly controls tessellation (8–256). The primary-mass brief width/depth is nominal diameter, not the faceted mesh bounds. OBJ is a derived sibling, not this semantic source.",
            )
          } else {
            v(
              "Edit semantic operation parameters as a new brief/request revision in the operator. Re-declaring a box replaces dimensions and resets its translation/material. OBJ can also be edited in a mesh editor; it is a derived sibling, not this semantic source.",
            )
          },
        ),
      ])
    })
    let source_text : V = @host.checked(() => invoke(json_text.val, [source]))
    let source_digest : V = @host.checked(() => invoke(sha.val, [source_text]))
    let previous : V = wait(() => previous_delivery(workspace, brief))
    let losses : V = @host.checked(() => {
      obj([
        ("contract_id", v("moonmold.representation-loss-report.v1")),
        ("source_digest", source_digest),
        (
          "backend",
          prop(prop(api_bindings, "dependency_4"), "DELIVERY_BACKEND"),
        ),
        ("physical_authority", v(false)),
        ("representation", v("presentation")),
        ("lineage_relation", v("styled-from")),
        ("units", prop(model, "units")),
        ("coordinate_frame", prop(model, "coordinate_frame")),
        (
          "conversion",
          v(
            "Semantic dimensions/translations remain in mm. OBJ coordinates divide mm by " +
            string(
              lookup(
                obj([("mm", v(1)), ("cm", v(10)), ("m", v(1000))]),
                prop(model, "units"),
              ),
            ) +
            " to use declared " +
            string(prop(model, "units")) +
            "; no frame conversion.",
          ),
        ),
        (
          "known_losses",
          sequence(
            spread([
              sequence([
                v(
                  "OBJ does not retain semantic operation history or enforce dimensions/constraints; configure importer units explicitly",
                ),
              ]),
              sequence([
                v(
                  "Material identifiers are retained in source only; no engineering material properties, textures or measured appearance are exported",
                ),
              ]),
              sequence([
                if truthy(has_cylinder_history) {
                  v(
                    "SVG is an illustrative projection of the same faceted geometry with no depth/collision analysis; overlapping primitives may occlude incorrectly",
                  )
                } else {
                  v(
                    "SVG is an illustrative projection with no depth/collision analysis; overlapping boxes may occlude incorrectly",
                  )
                },
              ]),
              sequence([
                if truthy(has_cylinder_history) {
                  v(
                    "Cylinders are inscribed regular polygons with planar side facets and two ngon caps; no smooth surface or smooth normals. Odd side counts need not span the nominal diameter on each axis",
                  )
                } else {
                  v(
                    "No Boolean CSG, cylinders, assemblies, topology/manifold qualification or tolerance solving in this box renderer",
                  )
                },
              ]),
              v(
                call(global_value("Array"), "from", [
                  if truthy(has_cylinder_history) {
                    sequence([
                      v(
                        "No Boolean CSG, assemblies, topology/manifold qualification or tolerance solving in this box/cylinder renderer",
                      ),
                    ])
                  } else {
                    sequence([])
                  },
                ]),
              ),
              sequence([
                v(
                  "Human brief constraints and review criteria are recorded, not automatically proven",
                ),
              ]),
              sequence([
                v(
                  "No Blender qualification, engineering fitness, fabrication readiness, machine authority or client acceptance",
                ),
              ]),
            ]).cast(),
          ),
        ),
      ])
    })
    if truthy(has_cylinder_history) {
      @host.checked(() => {
        put(
          losses,
          "cylinder_tessellation",
          call(cylinders, "map", [
            v(fn(object_value : V) -> V {
              return obj([
                ("object_id", prop(object_value, "object_id")),
                (
                  "radius_mm",
                  prop(prop(object_value, "dimensions_mm"), "radius"),
                ),
                (
                  "height_mm",
                  prop(prop(object_value, "dimensions_mm"), "height"),
                ),
                ("sides", prop(object_value, "sides")),
                ("vertex_count", v(2.0 * number(prop(object_value, "sides")))),
                ("face_count", combine(prop(object_value, "sides"), v(2))),
                ("cap_topology", v("two-ngons")),
                ("side_topology", v("quads")),
                ("axis", v("+Z")),
                ("phase", v("+X, counterclockwise viewed from +Z")),
                (
                  "max_radial_deviation_mm",
                  v(
                    scalar(prop(object_value, "dimensions_mm"), "radius") *
                    (
                      1.0 -
                      number(
                        call(global_value("Math"), "cos", [
                          v(
                            number(prop(global_value("Math"), "PI")) /
                            number(prop(object_value, "sides")),
                          ),
                        ]),
                      )
                    ),
                  ),
                ),
                ("physical_tolerance_qualified", v(false)),
              ])
            }),
          ]),
        )
      })
      |> ignore
    }
    let validation : V = @host.checked(() => {
      obj([
        ("contract_id", v("moonmold.digital-delivery-validation.v1")),
        ("source_digest", source_digest),
        (
          "checked",
          sequence([
            v("Exact native attempt/input/receipt lineage"),
            if truthy(has_cylinder_history) {
              v(
                "Primary-mass nominal dimensions match frozen brief; cylinder width/depth = twice radius",
              )
            } else {
              v("Primary-mass dimensions match frozen brief")
            },
            v("Declared units and coordinate frame match brief"),
            if truthy(has_cylinder_history) {
              v("All model operations supported by box/cylinder renderer")
            } else {
              v("All model operations supported by box renderer")
            },
          ]),
        ),
        (
          "bounds_mm",
          invoke(prop(prop(api_bindings, "dependency_4"), "modelBounds"), [
            model,
          ]),
        ),
        (
          "box_count",
          v(
            scalar(prop(model, "objects"), "length") -
            scalar(cylinders, "length"),
          ),
        ),
        ("constraints_pending_human_review", prop(brief, "constraints")),
        ("review_criteria_pending_human_review", prop(brief, "review_criteria")),
        ("adapter_receipt", prop(selected, "receipt")),
        ("adapter_result", prop(selected, "result")),
        (
          "backend",
          prop(prop(api_bindings, "dependency_4"), "DELIVERY_BACKEND"),
        ),
        ("physical_authority", v(false)),
      ])
    })
    if truthy(has_cylinder_history) {
      @host.checked(() => {
        put(validation, "cylinder_count", prop(cylinders, "length"))
      })
      |> ignore
      @host.checked(() => {
        put(validation, "object_count", prop(prop(model, "objects"), "length"))
      })
      |> ignore
      @host.checked(() => {
        put(
          validation,
          "bounds_scope",
          v(
            "Actual tessellated mesh vertices in mm; primary-mass brief dimensions remain nominal",
          ),
        )
      })
      |> ignore
    }
    let readme : V = if truthy(has_cylinder_history) {
      v(
        "MoonMold digital box/cylinder package\n\nDETERMINISTIC MOCK / FIXTURE-REFERENCE-ONLY. NOT BLENDER EVIDENCE. NO PHYSICAL AUTHORITY.\n\nOpen editable-source.json to inspect exact semantic operations, radius/height/sides, translations and material tags. Increment the brief revision and freeze before changed operations, then execute Presentation export and build a new package. Re-declaring a primitive replaces its kind/dimensions/sides and resets translation/material. Old package files and exact reviews remain readable.\n\nOpen presentation.obj in a mesh editor with units set to " +
        string(prop(model, "units")) +
        " and z-up-right-handed. Each box has 8 vertices and 6 outward quad faces. An N-sided cylinder has 2N vertices, N outward side quads and 2 outward ngon caps, centered on translation with axis +Z and its first vertex at +X. Sides must be an explicit integer 8–256. Cylinders are faceted inscribed polygons with no smooth normals. See per-cylinder approximation losses. Nominal primary-mass width/depth is twice radius; actual mesh bounds can be smaller, especially for odd side counts. All input dimensions/translations remain mm; OBJ values convert to declared units.\n\nSVG is an illustrative projection, not a dimensioned drawing or reliable occlusion analysis. Read brief.json, loss-report.json, change-report.json and validation.json. Human constraints are not automatically proven; generated topology is not engineering/manifold qualification. Review binds the exact manifest digest separately. Package generation is not human approval, client acceptance, payment, Blender evidence or physical certification.\n",
      )
    } else {
      v(
        "MoonMold digital box package\n\nDETERMINISTIC MOCK / FIXTURE-REFERENCE-ONLY. NOT BLENDER EVIDENCE. NO PHYSICAL AUTHORITY.\n\nOpen editable-source.json in a text editor to inspect dimensions, translations and exact semantic operation history. To revise in MoonMold, increment the brief revision, freeze it, execute changed box/transform parameters with that brief reference, then export Presentation and prepare a new package. Re-declaring a box replaces it and resets translation/material. Old packages remain readable.\n\nOpen presentation.obj in a mesh editor with units set to " +
        string(prop(model, "units")) +
        " and z-up-right-handed. Each box has eight vertices and six outward-oriented quad faces. Geometry operations retain millimeter dimensions; OBJ coordinates are converted to declared units. The file is editable derived geometry, not a parametric CAD certification.\n\nOpen preview.svg in a browser for an illustrative preview. Read loss-report.json, change-report.json, validation.json and brief.json before reviewing. Review is recorded separately against the exact manifest digest. Package generation is not named review, client acceptance, payment or physical certification.\n",
      )
    }
    let contents : V = @host.checked(() => {
      sequence([
        sequence([v("brief.json"), invoke(json_text.val, [record])]),
        sequence([v("editable-source.json"), source_text]),
        sequence([
          v("presentation.obj"),
          invoke(prop(prop(api_bindings, "dependency_4"), "renderObj"), [
            model, source_digest,
          ]),
        ]),
        sequence([
          v("preview.svg"),
          invoke(prop(prop(api_bindings, "dependency_4"), "renderSvg"), [
            model, source_digest,
          ]),
        ]),
        sequence([v("loss-report.json"), invoke(json_text.val, [losses])]),
        sequence([
          v("change-report.json"),
          invoke(json_text.val, [change_report(previous, source)]),
        ]),
        sequence([v("validation.json"), invoke(json_text.val, [validation])]),
        sequence([v("README.txt"), readme]),
      ])
    })
    let files : V = @host.checked(() => {
      call(contents, "map", [
        v(fn(arg_0 : V) -> V {
          let group_21867 : V = arg_0
          let name : V = opt(group_21867, "0")
          let bytes : V = opt(group_21867, "1")
          return obj([
            ("name", name),
            ("sha256", invoke(sha.val, [bytes])),
            ("bytes", call(global_value("Buffer"), "byteLength", [bytes])),
            (
              "media_type",
              if truthy(call(name, "endsWith", [v(".json")])) {
                v("application/json")
              } else if truthy(call(name, "endsWith", [v(".svg")])) {
                v("image/svg+xml")
              } else {
                v("text/plain")
              },
            ),
          ])
        }),
      ])
    })
    let base : V = obj([
      ("contract_id", v("moonmold.digital-delivery.v1")),
      ("project_id", prop(brief, "project_id")),
      ("model_id", prop(brief, "model_id")),
      ("commitment_ref", prop(brief, "commitment_ref")),
      ("brief_revision", prop(brief, "revision")),
      ("brief_ref", prop(body, "brief_ref")),
      ("brief_digest", brief_digest),
      ("attempt_id", prop(body, "attempt_id")),
      ("receipt_digest", prop(prop(selected, "result"), "output_digest")),
      ("source_digest", source_digest),
      ("journal_index", index),
      ("scene_digest", prop(prop(selected, "receipt"), "after_digest")),
      ("backend", prop(prop(api_bindings, "dependency_4"), "DELIVERY_BACKEND")),
      ("files", files),
      ("physical_authority", v(false)),
    ])
    let package_id : V = @host.checked(() => {
      v(
        "delivery-" +
        string(
          call(
            invoke(sha.val, [
              invoke(
                prop(prop(api_bindings, "dependency_3"), "canonicalJson"),
                [base],
              ),
            ]),
            "slice",
            [v(7)],
          ),
        ),
      )
    })
    let root : V = @host.checked(() => package_root(package_id))
    for element_22763 in entries(contents) {
      let group_22763 : V = element_22763
      let name : V = opt(group_22763, "0")
      let bytes : V = opt(group_22763, "1")
      wait(() => {
        immutable(workspace, v(string(root) + "/" + string(name)), bytes)
      })
      |> ignore
    }
    wait(() => {
      immutable(
        workspace,
        v(string(root) + "/manifest.json"),
        invoke(json_text.val, [
          merge([obj([]), base, obj([("package_id", package_id)])]),
        ]),
      )
    })
    |> ignore
    return package_id
  })
}

///|
fn delivery_projection(workspace : V, package_id : V, arg_2 : V) -> V {
  promise(() => {
    let reviews : V = default_value(arg_2, () => sequence([]))
    let delivery : V = wait(() => verified_delivery(workspace, package_id))
    let group_23120 : V = delivery
    let manifest : V = prop(group_23120, "manifest")
    let manifest_digest : V = prop(group_23120, "manifest_digest")
    let journal : V = coalesce(
      wait(() => read_json(workspace, k_journal.val, v(true))),
      () => sequence([]),
    )
    let mut stale : V = v(false)
    for
      entry in entries(
        call(journal, "slice", [combine(prop(manifest, "journal_index"), v(1))]),
      ) {
      if truthy(
          @host.checked(() => {
            fallback(
              fallback(
                v(
                  !same(
                    prop(prop(entry, "spatial_request"), "project_id"),
                    prop(manifest, "project_id"),
                  ),
                ),
                () => {
                  v(
                    !same(
                      prop(prop(entry, "spatial_request"), "model_id"),
                      prop(manifest, "model_id"),
                    ),
                  )
                },
              ),
              () => {
                call(
                  sequence([v("representation.export"), v("scene.validate")]),
                  "includes",
                  [
                    prop(
                      prop(prop(entry, "spatial_request"), "operation"),
                      "method",
                    ),
                  ],
                )
              },
            )
          }),
        ) {
        continue
      }
      let attempt_id : V = prop(prop(entry, "flow_request"), "attempt_id")
      if truthy(v(!truthy(identity(attempt_id)))) {
        @host.checked(() => {
          invoke(reject.val, [
            v("delivery-lineage-mismatch"),
            v("A later journal attempt has an invalid identity"),
          ])
        })
        |> ignore
      }
      let receipt : V = wait(() => {
        read_json(
          workspace,
          v(
            string(k_root.val) +
            "/adapter-attempts/" +
            string(attempt_id) +
            "/operation-receipt.json",
          ),
          v(true),
        )
      })
      if truthy(v(!same(opt(receipt, "outcome"), v("idempotent-no-op")))) {
        @host.checked(() => {
          stale = v(true)
          stale
        })
        |> ignore
      }
    }
    let bound : V = @host.checked(() => {
      call(reviews, "filter", [
        v(fn(review : V) -> V {
          return then_value(
            then_value(v(same(prop(review, "delivery_id"), package_id)), () => {
              v(same(prop(review, "delivery_digest"), manifest_digest))
            }),
            () => {
              v(
                same(
                  prop(review, "receipt_digest"),
                  prop(manifest, "receipt_digest"),
                ),
              )
            },
          )
        }),
      ])
    })
    let latest : V = @host.checked(() => call(bound, "at", [v(-1.0)]))
    let latest_time : V = opt(latest, "reviewed_at")
    let decisions : V = @host.checked(() => {
      make(global_value("Set"), [
        call(
          call(bound, "filter", [
            v(fn(review : V) -> V {
              return v(same(prop(review, "reviewed_at"), latest_time))
            }),
          ]),
          "map",
          [v(fn(review : V) -> V { return prop(review, "decision") })],
        ),
      ])
    })
    return @host.checked(() => {
      obj([
        ("contract_id", v("moonmold.operator-delivery.v1")),
        ("manifest", manifest),
        ("manifest_digest", manifest_digest),
        (
          "reports",
          invoke(
            prop(prop(api_bindings, "dependency_5"), "readableDeliveryReports"),
            [delivery],
          ),
        ),
        (
          "download_url",
          if truthy(
              then_value(latest, () => v(same(prop(decisions, "size"), v(1)))),
            ) {
            v(
              "/api/delivery/" +
              string(package_id) +
              "/reviewed/" +
              string(
                call(
                  invoke(sha.val, [
                    invoke(
                      prop(prop(api_bindings, "dependency_3"), "canonicalJson"),
                      [latest],
                    ),
                  ]),
                  "slice",
                  [v(7)],
                ),
              ),
            )
          } else {
            v("/api/delivery/" + string(package_id) + "/bundle")
          },
        ),
        (
          "files",
          call(prop(manifest, "files"), "map", [
            v(fn(file : V) -> V {
              return obj([
                ("name", prop(file, "name")),
                (
                  "url",
                  v(
                    "/api/delivery/" +
                    string(package_id) +
                    "/file/" +
                    string(prop(file, "name")),
                  ),
                ),
              ])
            }),
          ]),
        ),
        (
          "review_status",
          if truthy(v(number(prop(decisions, "size")) > 1.0)) {
            v("unverified")
          } else {
            coalesce(opt(latest, "decision"), () => v("pending"))
          },
        ),
        ("reviews", bound),
        ("stale", stale),
      ])
    })
  })
}

///|
fn latest_delivery_id(workspace : V, project_id : V, model_id : V) -> V {
  promise(() => {
    let candidates : V = sequence([])
    for id in entries(wait(() => package_ids(workspace))) {
      let record : V = wait(() => verified_delivery(workspace, id))
      if truthy(
          then_value(
            v(same(prop(prop(record, "manifest"), "project_id"), project_id)),
            () => v(same(prop(prop(record, "manifest"), "model_id"), model_id)),
          ),
        ) {
        @host.checked(() => call(candidates, "push", [prop(record, "manifest")]))
        |> ignore
      }
    }
    @host.checked(() => {
      call(candidates, "sort", [
        v(fn(a : V, b : V) -> V {
          return fallback(
            v(
              number(prop(b, "journal_index")) -
              number(prop(a, "journal_index")),
            ),
            () => {
              v(
                number(prop(b, "brief_revision")) -
                number(prop(a, "brief_revision")),
              )
            },
          )
        }),
      ])
    })
    |> ignore
    return coalesce(opt(lookup(candidates, v(0)), "package_id"), () => absent)
  })
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  ignore(merge([api_bindings, bindings]))
  @host.set_thrower(prop(bindings, "throwValue"))
  k_root.val = v(".moonsuite/products/moonmold")
  k_journal.val = v(string(k_root.val) + "/runtime/semantic-journal.json")
  k_required_files.val = sequence([
    v("brief.json"),
    v("editable-source.json"),
    v("presentation.obj"),
    v("preview.svg"),
    v("loss-report.json"),
    v("change-report.json"),
    v("validation.json"),
    v("README.txt"),
  ])
  sha.val = v(fn(bytes : V) -> V {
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
  json_text.val = v(fn(value : V) -> V {
    return v(
      string(call(global_value("JSON"), "stringify", [value, absent, v(2)])) +
      "\n",
    )
  })
  reject.val = v(fn(code : V, message : V) -> V {
    return throw_value(
      make(prop(prop(api_bindings, "dependency_3"), "AdapterRejection"), [
        code, message,
      ]),
    )
  })
  obj([
    ("freezeDeliveryBrief", v(freeze_delivery_brief)),
    ("verifiedDelivery", v(verified_delivery)),
    ("buildDelivery", v(build_delivery)),
    ("deliveryProjection", v(delivery_projection)),
    ("latestDeliveryId", v(latest_delivery_id)),
  ])
}
