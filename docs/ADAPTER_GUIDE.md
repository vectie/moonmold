# MoonMold MCP adapter

## Surface

`adapter/mcp-server.mjs` is a JSON-RPC stdio server. It exposes two MCP tools.

| Tool | Scope |
| --- | --- |
| `moonmold_native_building` | [Native CAD](NATIVE_SCENE.md) from a building plan, with editable scene, review files and native evidence |
| `moonmold_semantic_operation` | Bounded semantic requests and deterministic reference receipts |

The building tool accepts seven required arguments. Use a fresh
output directory for each evidence class. For example, send this message
with the local workspace root set to the directory containing the fixture.

```json
{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"moonmold_native_building","arguments":{"requestId":"habitat-1","idempotencyKey":"habitat-1","workspaceRoot":"/Users/kq/moonsuite/development/integration/cad/moonmold","inputPath":"fixtures/habitat-a.json","outputRoot":"evidence/generated/native-habitat","authority":"workspace-mutation","timeoutMs":120000}}}
```

No tool exposes shell, arbitrary Python, eval, external URLs or device
control.

The semantic methods are capability discovery, model creation, box/cylinder
creation, transform, material assignment, boolean subtraction, validation, and
declared representation export. Parameter objects reject unknown fields as
well as script-like names.

Each semantic operation request includes

- project, session, model, request, and idempotency identities.
- expected scene-parent digest.
- an explicitly declared canonical absolute workspace root.
- a bounded duration no greater than 120 seconds.
- digital authority class.
- semantic method and exact typed parameters.

Receipts carry before/after digest, changed object identities, warnings, output
hashes with `moonsuite://` logical URIs, validation, outcome, and recovery
lineage. Identical completed duplicates are no-ops. A conflicting duplicate or
stale parent fails before mutation.

## Running the adapter

```sh
npm run mcp
```

Send newline-delimited JSON-RPC 2.0 messages over stdin. `initialize`,
`tools/list`, and `tools/call` are the only MCP methods.

## Native CAD outputs

The building adapter emits editable `model.scene.json`, a 3MF assembly,
a GLB preview, a PNG rendering and analysis STL meshes. See
[native evidence and lineage](NATIVE_SCENE.md). External project requests
and .blend paths fail before export. Capability discovery reads no external
tool manifest. The operation protocol identifier is `moonmold.semantic.v1`.

## Cancellation and bounded work

Semantic requests outside the declared deadline range fail at validation. The
native CAD child process has a bounded deadline and is terminated on timeout or
MCP cancellation. `notifications/cancelled` is accepted while other requests
remain serviceable. Cancelled work cannot produce an accepted receipt.
