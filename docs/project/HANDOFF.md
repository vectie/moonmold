# Working notes

## Native MoonBit CAD boundary

- `cad/solid`, `cad/recipe`, `cad/format` and `cad/batch` own the reusable CAD
  implementation. `cmd/native_cad` uses the exact JSON contracts documented in
  `docs/NATIVE_CAD.md`. It has no T1 parameters or sibling source imports.
  MoonLink owns T1's declarative integration inputs and artifact links.
- T1 CAD exports and original R02/R03 snapshots belong under
  `evidence/native-cad/t1-r03`. Legacy source/script bytes preserve historical
  SHA-256 evidence; they are not a new OpenSCAD runtime dependency.
- Keep original polygon planes during splitting and rigid transforms. Fresh
  normals from tiny fragments amplified error at body datums. Welding is
  0.00001 mm; only isolated loops spanning at most 0.001 mm may be sealed.
  Expose repairs and reject residual topology defects. Geometry is tessellated.
- Consumers pin a Git revision, install the native CLI into a managed MoonSuite
  cache and exchange portable JSON. Keep CAD output out of MoonLink. This adds
  no robot execution, Blender claims or fabrication authority to old adapters.

## Model workspace and 3D preview

- The legacy reference-layout page exposed every specialist operation as a
  full-height form before the model. Keep source, viewport and selected-object
  controls connected; disclose occasional tools without removing their native
  handlers, validation or current-state messages.
- Reference wireframes include hidden edges. They are useful for measurements
  and defect overlays but do not provide a readable solid preview of dense CAD
  meshes. Keep both representations and distinguish presentation-only camera
  state from applied geometry and exports.
- The editable layout is the retained source. GLB-to-layout reimport can expand
  coordinates past the compact JSON limit even when the original layout and
  native GLB export fit; reopen the saved layout instead of routing it through
  GLB. Do not silently simplify the engineering/reference data.
- `/Users/kq/Workspace/moonmold` and the older MoonSuite source checkout are
  distinct repositories. This change is based on the newer workspace commit
  18e7686 in the MoonSuite worktree `moonmold-solid-preview`; preserve unrelated
  user files such as `adapter/operator-validation.test.mjs` in the original
  checkout.
- Reference forms may publish live results in following siblings, and native
  code can still use hidden help nodes by ID. Move each operation's result and
  downloads with it, and preserve identified nodes when removing legacy prose.
  In particular, removing `source-help` interrupts a successful mesh import
  before its downloads are regenerated.
- The model workspace is the operator server's default `/` route. The advanced
  semantic operator remains at `/operations`. Both use the same server and
  workspace; no new device or semantic execution endpoints were introduced.
- Local verification runs the updated source on port 4193 with the workspace
  `/Users/kq/moonsuite`. The old source checkout and its durable files remain
  intact. A temporary verification server may also be on port 4194.
