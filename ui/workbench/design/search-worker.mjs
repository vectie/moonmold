import { inspectSurfaces } from "/geometry/inspect.mjs";
// Cache only the selected two surfaces. A fresh worker drops the whole index.
const surfaces = new Map();
self.onmessage = ({ data: { updates, check } }) => {
  try {
    for (const key of surfaces.keys())
      if (key !== check.id && key !== check.other) surfaces.delete(key);
    for (const { id, vertices, triangles } of updates)
      surfaces.set(
        id,
        triangles.map((t) => t.map((k) => vertices[k])),
      );
    self.postMessage({
      result: inspectSurfaces(
        surfaces.get(check.id),
        surfaces.get(check.other),
        check,
      ),
    });
  } catch (e) {
    self.postMessage({ error: e.message });
  }
};
