///|
pub fn three_mf(mesh : @solid.Mesh) -> Bytes {
  scene_three_mf([("part", mesh)], [("part", @solid.identity())])
}

///|
fn escape(s : String) -> String {
  s
  .replace_all(old="&", new="&amp;")
  .replace_all(old="<", new="&lt;")
  .replace_all(old="\"", new="&quot;")
}

///|
pub fn scene_three_mf(
  meshes : Array[(String, @solid.Mesh)],
  instances : Array[(String, @solid.Frame)],
) -> Bytes {
  let xml = StringBuilder()
  xml.write_string(
    "<?xml version=\"1.0\" encoding=\"UTF-8\"?><model unit=\"millimeter\" xml:lang=\"en-US\" xmlns=\"http://schemas.microsoft.com/3dmanufacturing/core/2015/02\"><metadata name=\"Application\">MoonMold native MoonBit CAD</metadata><metadata name=\"Description\">Engineering review; not fabrication authority</metadata><resources>",
  )
  let ids : Map[String, Int32] = Map([])
  for i, (name, mesh) in meshes {
    let id = i + 1
    ids[name] = id
    xml.write_string(
      "<object id=\"\{id}\" name=\"\{escape(name)}\" type=\"model\"><mesh><vertices>",
    )
    for p in mesh.vertices {
      xml.write_string("<vertex x=\"\{p.x}\" y=\"\{p.y}\" z=\"\{p.z}\"/>")
    }
    xml.write_string("</vertices><triangles>")
    for (a, b, c) in mesh.triangles {
      xml.write_string("<triangle v1=\"\{a}\" v2=\"\{b}\" v3=\"\{c}\"/>")
    }
    xml.write_string("</triangles></mesh></object>")
  }
  xml.write_string("</resources><build>")
  for (name, f) in instances {
    xml.write_string(
      "<item objectid=\"\{ids[name]}\" transform=\"\{f.x.x} \{f.x.y} \{f.x.z} \{f.y.x} \{f.y.y} \{f.y.z} \{f.z.x} \{f.z.y} \{f.z.z} \{f.origin.x} \{f.origin.y} \{f.origin.z}\"/>",
    )
  }
  xml.write_string("</build></model>")
  let types = "<?xml version=\"1.0\" encoding=\"UTF-8\"?><Types xmlns=\"http://schemas.openxmlformats.org/package/2006/content-types\"><Default Extension=\"rels\" ContentType=\"application/vnd.openxmlformats-package.relationships+xml\"/><Default Extension=\"model\" ContentType=\"application/vnd.ms-package.3dmanufacturing-3dmodel+xml\"/></Types>"
  let rels = "<?xml version=\"1.0\" encoding=\"UTF-8\"?><Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\"><Relationship Target=\"/3D/3dmodel.model\" Id=\"rel0\" Type=\"http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel\"/></Relationships>"
  zip([
    ("[Content_Types].xml", @utf8.encode(types)),
    ("_rels/.rels", @utf8.encode(rels)),
    ("3D/3dmodel.model", @utf8.encode(xml.to_string())),
  ])
}
