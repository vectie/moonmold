import { isChoice } from "./proposals.mjs";
// Only live selections can reuse trial measurements. JSON imports can
// describe a historical comparison but cannot populate this in-memory map.
const comparisons = new WeakMap(),
  selections = new WeakMap();
export function retainTrial(row, observations, head) {
  comparisons.set(
    row,
    structuredClone(
      observations.filter((e) => e.observation.revision === head),
    ),
  );
}
export function selectTrial(row, action) {
  const entries = comparisons.get(row);
  if (entries) selections.set(action, entries);
  return action;
}
export function trialFor(actions) {
  const choice = actions.find(isChoice);
  const entries = selections.get(choice);
  if (entries?.length)
    return { entries, index: choice.index, proposal_sha256: choice.sha256 };
}

// Retain compact bytes, never whole projected assemblies. The active view
// owns its detailed meshes separately. A failed lookup leaves native
// validation and generation on their normal path.
export class MeshCache {
  #items = new Map();
  #bytes = 0;
  constructor(source, limit = 16 * 1024 * 1024) {
    this.source = source;
    this.limit = limit;
  }
  get bytes() {
    return this.#bytes;
  }
  #drop(name) {
    this.#bytes -= this.#items.get(name)?.byteLength ?? 0;
    this.#items.delete(name);
  }
  put(name, mesh) {
    this.#drop(name);
    if (mesh.overview || !mesh.triangles?.length) return;
    const data = new TextEncoder().encode(JSON.stringify(mesh));
    if (data.byteLength > this.limit) return;
    while (this.#bytes + data.byteLength > this.limit || this.#items.size >= 32)
      this.#drop(this.#items.keys().next().value);
    this.#items.set(name, data);
    this.#bytes += data.byteLength;
  }
  get(name, key) {
    const data = this.#items.get(name);
    if (!data) return;
    const item = JSON.parse(new TextDecoder().decode(data));
    if (item.key !== key) {
      this.#drop(name);
      return;
    }
    this.#items.delete(name);
    this.#items.set(name, data);
    return item;
  }
}
