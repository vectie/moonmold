///|
fn linear_channel(channel : Int32) -> Double {
  let s = channel.land(255).to_double() / 255
  if s <= 0.04045 {
    s / 12.92
  } else {
    @math.pow((s + 0.055) / 1.055, 2.4)
  }
}

///|
/// Write glTF 2.0 with one static indexed mesh per object. Source space
/// is Z-up in mm. Accessor extrema use the encoded float32 values.
///
/// ```mbt check
/// test {
///   let model = @format.scene_glb([
///     ("box", "steel", 0xaabbcc, @solid.box(1, 2, 3).mesh()),
///   ])
///   assert_eq(model[:4].to_owned(), b"glTF")
/// }
/// ```
pub fn scene_glb(
  objects : Array[(String, String, Int32, @solid.Mesh)],
) -> Bytes raise {
  guard !objects.is_empty() else { fail("empty GLB scene") }
  let data = @buffer.Buffer()
  let views : Array[Json] = []
  let accessors : Array[Json] = []
  let materials : Array[Json] = []
  let meshes : Array[Json] = []
  let nodes : Array[Json] = []
  let roots : Array[Int32] = []
  for i, (name, material, rgb, mesh) in objects {
    guard !mesh.triangles.is_empty() else { fail("empty GLB object") }
    let start = data.length()
    let lo = [1.0e30, 1.0e30, 1.0e30]
    let hi = [-1.0e30, -1.0e30, -1.0e30]
    for p in mesh.vertices {
      for axis, value in [p.x, p.z, -p.y] {
        let f = Float::from_double(value / 1000)
        data.write_float_le(f)
        lo[axis] = Double::min(lo[axis], f.to_double())
        hi[axis] = Double::max(hi[axis], f.to_double())
      }
    }
    let middle = data.length()
    for (a, b, c) in mesh.triangles {
      data.write_int_le(a)
      data.write_int_le(b)
      data.write_int_le(c)
    }
    views.push({
      "buffer": 0,
      "byteOffset": start,
      "byteLength": middle - start,
      "target": 34962,
    })
    views.push({
      "buffer": 0,
      "byteOffset": middle,
      "byteLength": data.length() - middle,
      "target": 34963,
    })
    accessors.push({
      "bufferView": 2 * i,
      "componentType": 5126,
      "type": "VEC3",
      "count": mesh.vertices.length(),
      "min": @json.ToJson::to_json(lo),
      "max": @json.ToJson::to_json(hi),
    })
    accessors.push({
      "bufferView": 2 * i + 1,
      "componentType": 5125,
      "type": "SCALAR",
      "count": 3 * mesh.triangles.length(),
    })
    materials.push({
      "name": material,
      "pbrMetallicRoughness": {
        "baseColorFactor": [
          linear_channel(rgb >> 16),
          linear_channel(rgb >> 8),
          linear_channel(rgb),
          1,
        ],
        "metallicFactor": 0,
        "roughnessFactor": 0.65,
      },
    })
    meshes.push({
      "name": name,
      "primitives": [
        {
          "attributes": { "POSITION": 2 * i },
          "indices": 2 * i + 1,
          "material": i,
          "mode": 4,
        },
      ],
    })
    nodes.push({ "name": name, "mesh": i })
    roots.push(i)
  }
  let body : Json = {
    "asset": { "version": "2.0", "generator": "MoonMold native CAD" },
    "scene": 0,
    "scenes": [{ "nodes": @json.ToJson::to_json(roots) }],
    "nodes": Json::array(nodes),
    "meshes": Json::array(meshes),
    "materials": Json::array(materials),
    "accessors": Json::array(accessors),
    "bufferViews": Json::array(views),
    "buffers": [{ "byteLength": data.length() }],
  }
  let text = @utf8.encode(body.stringify())
  let padding = (4 - text.length() % 4) % 4
  let out = @buffer.Buffer()
  out.write_bytesview(b"glTF"[:])
  out.write_int_le(2)
  out.write_int_le(28 + text.length() + padding + data.length())
  out.write_int_le(text.length() + padding)
  out.write_bytesview(b"JSON"[:])
  out.write_bytesview(text[:])
  for _ in 0..<padding {
    out.write_byte(b' ')
  }
  out.write_int_le(data.length())
  out.write_bytesview(b"BIN\x00"[:])
  out.write_bytesview(data.to_bytes()[:])
  out.to_bytes()
}
