///|
using @host {
  type V,
  v,
  call,
  call_void,
  create,
  put,
  invoke,
  prop,
  global_value,
  undef,
  get,
  scalar,
  text,
  truthy,
  exists,
  merge,
  obj,
  sequence,
  string,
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
fn native(j : Json) -> V {
  call(global_value("JSON"), "parse", [v(j.stringify())])
}

///|
// A journal replay needs an isolated copy. Only cache serialized data,
// since editing a definition can mutate the workbench scene.
let last_import : Ref[(String, String)?] = Ref(None)

///|
fn import_step(input : V) -> V {
  let raw = string(input)
  let scene = if last_import.val is Some((key, data)) && key == raw {
    data
  } else {
    let data = @scene.import_step(raw) catch {
      e =>
        return @host.throw_value(
          create("Error", [
            v(
              l(
                "Cannot open STEP. Export closed solids in one coordinate system. ",
                "无法打开 STEP。请将闭合实体导出到同一坐标系。",
              ) +
              message(e),
            ),
          ]),
        )
    }
    let encoded = data.stringify()
    last_import.val = Some((raw, encoded))
    encoded
  }
  call(global_value("JSON"), "parse", [v(scene)])
}

///|
fn parsed(item : V) -> Json raise {
  @json.parse(string(call(global_value("JSON"), "stringify", [item])))
}

///|
fn rebuild(def : V, tree : V) -> V {
  native(finish_stock(def, verified(decode(parsed(tree))))) catch {
    e => @host.throw_value(create("Error", [v(message(e))]))
  }
}

///|
fn sweep_recovery(s : String) -> String? {
  guard s.split_once("Sweep clearance unresolved ") is Some((_, why)) &&
    why.split_once(". ") is Some((where_, _)) else {
    return None
  }
  if where_.strip_prefix("at station ") is Some(index) {
    return Some(
      "扫掠在站位 " +
      index.to_owned() +
      " 附近无法确认间隙。请缩小截面或增大弯曲半径。",
    )
  }
  if where_.strip_prefix("between spans ") is Some(pair) &&
    pair.split_once(" and ") is Some((a, b)) {
    return Some(
      "无法确认扫掠第 " +
      a.to_owned() +
      " 段与第 " +
      b.to_owned() +
      " 段的间隙。请拉开两段路径或缩小截面。",
    )
  }
  None
}

///|
fn wall_recovery(s : String) -> String? {
  if s.contains("Offset collapses the opening") {
    return Some("当前壁厚会封住开口。请减小壁厚。")
  }
  if s.contains("Offset meets another roof.") ||
    s.contains("Offset meets a roof edge.") {
    return Some("偏移面与相邻曲面或边相碰。请减小壁厚。")
  }
  if s.contains("Inconsistent roof seam") {
    return Some(
      "同一对曲面的接缝转向不一致。请检查接缝处的切向。",
    )
  }
  if s.contains("Ambiguous mixed roof seams") ||
    s.contains("Unresolved mixed roof junction") ||
    s.contains("Mixed inside and outside roof seams") {
    return Some(
      "无法确定凹凸接缝的裁剪顺序。请检查曲面交线或分开抽壳。",
    )
  }
  if s.contains("Choose an opening opposite the freeform face") {
    return Some("请选择与曲面相对的平面作为开口。")
  }
  if s.contains("Extend the offset surfaces to their common ridge") ||
    s.contains("Offset surface misses the retained walls") {
    return Some(
      "偏移面没有覆盖所需的交线。请减小壁厚或扩大曲面范围。",
    )
  }
  if s.contains("Expected a transverse roof seam") ||
    s.contains("Tangent offset surfaces") {
    return Some(
      "两张曲面在接缝处相切。请调整曲面或壁厚，使两面相交。",
    )
  }
  if s.contains("Expected adjacent freeform roofs") ||
    s.contains("Expected transverse freeform supports and bounding planes") {
    return Some("请选择由相邻曲面和平面侧壁围成的实体。")
  }
  if s.contains("Wall rails disagree.") {
    return Some(
      "相邻侧壁的接缝参数不一致。请统一截面权重或指定共用导线。",
    )
  }
  guard s.split_once("clearance unresolved ") is Some((_, why)) &&
    why.split_once(". ") is Some((where_, _)) else {
    return None
  }
  if where_.strip_prefix("on profile edge ") is Some(edge) {
    return Some(
      "无法确认轮廓第 " +
      edge.to_owned() +
      " 条边生成的侧壁是否折叠。请检查截面对齐和曲线控制点。",
    )
  }
  if where_.strip_prefix("between profile edges ") is Some(pair) &&
    pair.split_once(" and ") is Some((a, b)) {
    return Some(
      "无法确认轮廓第 " +
      a.to_owned() +
      "、" +
      b.to_owned() +
      " 条边生成的侧壁间隙。请移动截面或调整导线。",
    )
  }
  if where_.split_once(" on profile edge ") is Some((cap, edge)) &&
    (cap == "at start" || cap == "at end") {
    let name = if cap == "at start" { "起始" } else { "结束" }
    return Some(
      "无法确认轮廓第 " +
      edge.to_owned() +
      " 条边生成的侧壁与" +
      name +
      "端盖的间隙。请将中间截面移离该端盖。",
    )
  }
  None
}

///|
fn message(e : Error) -> String {
  let value = match e.to_string().split_once(" FAILED: ") {
    Some((_, reason)) => reason.to_owned()
    None => e.to_string()
  }
  let s = match value.strip_prefix("Failure: ") {
    Some(m) => m.to_owned()
    None => value
  }
  if s.strip_prefix("Constraint · ") is Some(rest) {
    return rest.to_owned()
  }
  if sweep_recovery(s) is Some(zh) {
    return l(s, zh)
  }
  for
    (prefix, translation) in [
      (
        "Repair unmatched or ambiguous sheet faces · ", "请核对无法唯一匹配的曲面 · ",
      ),
      ("Trim spans a full period in ", "开口宽度必须小于一周 · "),
      ("Collapsed trim in ", "请移开重合的顶点 · "),
      (
        "Trim leaves or touches the support rim in ", "请把裁剪环移到曲面边界以内 · ",
      ),
      ("Self-intersecting sheet trim ", "请移开相交的边 · "),
      ("Empty sheet trim ", "裁剪环面积为零 · "),
      ("Missing active sheet loop ", "找不到启用的裁剪环 · "),
      (
        "Check crossing or nested trims ", "请检查裁剪环的相交或包含关系 · ",
      ),
    ] {
    if s.strip_prefix(prefix) is Some(rest) {
      return l(
        s,
        translation + rest.to_owned().replace_all(old=" and ", new="、"),
      )
    }
  }
  if wall_recovery(s) is Some(zh) {
    return l(s, zh)
  }
  if s.strip_suffix(" require equal radii at their shared corner") is Some(pair) {
    return l(
      s,
      pair.to_owned().replace_all(old=" and ", new=" 与 ") +
      " 在共用端点的半径须一致。请调整起点或终点半径。",
    )
  }
  if s.split_once(" radius reaches ") is Some((edge, face)) {
    return l(
      s,
      edge.to_owned() +
      " 的圆角碰到 " +
      face.to_owned() +
      "，请减小半径。",
    )
  }
  for
    (suffix, hint) in [
      (
        " requires a convex right-angle edge", "请选择两垂直平面之间的凸边。",
      ),
      (
        " radius collapses between stations", "请调整各处的半径，确保全程大于零。",
      ),
      (
        " radius enters the adjacent corner", "圆角进入相邻拐角，请减小半径。",
      ),
      (" overlaps another round", "圆角重叠，请减小半径。"),
      (
        " repeats a rounded edge", "这条边已有圆角，请改选其他边。",
      ),
      (" requires positive radii", "各处的半径须大于零。"),
    ] {
    if s.strip_suffix(suffix) is Some(id) {
      return l(s, id.to_owned() + " · " + hint)
    }
  }
  if s.strip_prefix("Cannot solve constraint #") is Some(n) {
    return l(
      "Conflict #" + n.to_owned() + ". Release a coordinate or change the rule.",
      "约束 #" + n.to_owned() + " 无解，请释放坐标或修改约束。",
    )
  }
  if s.has_prefix("#") && s.split_once(" · ") is Some((id, _)) {
    return l(
        "Check inputs for constraint ", "请检查约束的几何类型与数值 ",
      ) +
      id.to_owned()
  }
  let s = if s.has_prefix("support/") && s.split_once(": ") is Some((_, why)) {
    why.to_owned()
  } else {
    s
  }
  let zh = match s {
    "Check this revision again" => "请核对当前修订"
    "Choose a STEP file up to 48 MB" =>
      "请选择不超过 48 MB 的 STEP 文件"
    "Select one sheet and one STEP body" =>
      "请选择一个面片和一个 STEP 实体"
    "Repair additional STEP faces before restoring a loop" =>
      "请先检查 STEP 中多出的面"
    "Keep the middle radius positive" => "中部半径须大于零"
    "Variable fillet requires square end sections" =>
      "请选择两端截面都垂直于边的直边。"
    "Restore the outer boundary before wrapping" =>
      "请先恢复外边界，再生成套筒"
    "Use positive oval dimensions" => "椭圆宽高须大于零"
    "Use 3–96 points in the sheet plane" =>
      "请在曲面参数平面上指定 3–96 个点"
    "Check the panel thickness" => "法向厚度的绝对值须大于 0.001 mm"
    "Check sheet loop numbers" | "Use distinct sheet loop names" =>
      "请检查裁剪环编号，编号须唯一"
    "Check the loop number or panel thickness" =>
      "请检查裁剪环编号或法向厚度"
    "Select one outer sheet boundary" => "只可指定一个外边界"
    "Trim leaves the sheet parameter domain" =>
      "请将裁剪环移回曲面范围内"
    "Sheets need a shared regular projection and distinct supports" =>
      "请选择投影一致、互不重合的曲面"
    "Point contact would pinch the cut to zero thickness" =>
      "点接触使切除后的厚度为零，请调整交点高度"
    "Graph overlap has no resolved area" =>
      "曲面重叠区太窄，请移动工作平面"
    "Unresolved contact with graph trim"
    | "Unresolved graph overlap"
    | "Unresolved neighbouring graph trims"
    | "Ambiguous split at a tangent trim"
    | "Branched surface rim"
    | "Missing tangent split station"
    | "Odd tangent split parity"
    | "Invalid tangent split orientation" =>
      "无法分离边界接触，请调整工作平面或网格高度"
    "Refresh the network before inspection" =>
      "请先修复曲线网格，再检查接触"
    "Select two untrimmed network pads" =>
      "请选择两个未裁剪的曲线网格凸台"
    "Unresolved separation at a stationary point"
    | "Ambiguous neighbouring sheet contacts"
    | "Unresolved spline cell or tangency"
    | "Singular spline intersection"
    | "Ambiguous crossing tangent"
    | "Coincident or singular spline cell" =>
      "无法确定曲面接触类型，请调整交点高度"
    "Select two opposite edges of the same face" =>
      "请选择同一曲面的两条对边"
    "Matching would detach a neighbouring spline face" =>
      "匹配会使相邻样条面分离，请更换参考面"
    "Choose G0, G1 or G2 and a positive tangent scale" =>
      "请选择 G0、G1 或 G2，并输入正的切向比例"
    "Seam may fold. Reduce the tangent scale" =>
      "接缝可能折叠，请减小切向比例"
    "Matching would reach another wall. Reduce the tangent scale" =>
      "曲面将触及其他壁面，请减小切向比例"
    "Choose a four-sided spline face without holes" =>
      "请选择不带孔的四边样条面"
    "Select two faces sharing a single edge" =>
      "请选择仅有一条公共边的两个面"
    "The shared edge needs matching boundary parameters" =>
      "请选择边界参数一致的相邻曲面"
    "The new side must stay on its supporting plane" =>
      "新轮廓必须保留在相邻平面上"
    "Check clearance to the other curved faces" =>
      "无法确认与其他曲面的间隙，请选择侧壁为平面的零件"
    "Guide vertex removed. Reset the guide" =>
      "导线起点已删除，请移除缺失的导线。"
    "Choose a valid guide span and offsets" =>
      "请选择有效的导线区间并检查偏移量。"
    "Choose one bend per guide and span" =>
      "每条导线在同一区间只能设置一处偏移。"
    "Use 2–64 closed profiles without outline offsets or edge finishes" =>
      "请使用 2–64 个闭合轮廓，并移除轮廓偏移和边缘处理。"
    "Check loft profile vertices" => "请检查放样截面的顶点。"
    "Orient each profile counterclockwise along the path" =>
      "请沿放样路径逆时针绘制每个轮廓。"
    "Draw an axis-aligned rectangle with four straight edges" =>
      "请画一个与草图轴对齐的矩形，保留四条直边。"
    "Keep each crossing above the datum and both middle stations between 0 and 1" =>
      "请将每个交点设在基准面上方，两个中间站位均须在 0 与 1 之间。"
    "Roof crosses datum" =>
      "曲面穿过基准面，请减小相邻高度差。"
    "Sheet regions changed. Select the regions again" =>
      "曲面区域已改变，请重新选择区域。"
    "Ambiguous sheet boundaries. Select fixed points" =>
      "边界无法区分这些区域，请选择「按固定点保留」。"
    "Select sheet regions" => "请选择曲面区域。"
    "Choose material regions" => "请选择需要保留或切除的材料。"
    "Material regions changed. Review the selected branches" =>
      "材料区域已变化，请核对分支选择。"
    "No shared material to select" =>
      "两个实体没有重叠的材料，请调整位置。"
    "Separate coincident support planes before selecting material" =>
      "请先错开重合的支撑平面，再选择材料。"
    "Cannot locate an interior point on the shared material" =>
      "无法定位相交区域的内部点，请调整切除位置。"
    "Unresolved material at tangent contact" =>
      "相切处的材料归属不确定，请调整切除位置。"
    "Select two network pads" => "请选择两个曲线网格凸台。"
    "Sheet footprints do not overlap" =>
      "两张曲面的投影没有重叠区域。"
    "Unresolved sheet region interior"
    | "Incomplete sheet partition"
    | "Invalid sheet region" => "无法确定区域边界，请调整曲面。"
    "Expected ordered XY grid and separable weights" =>
      "请将网格与 X、Y 轴对齐。"
    "Specify both guide endpoints in millimetres" =>
      "请用毫米指定导轨的两个端点。"
    "Several edges match. Pick an edge in the view" =>
      "找到多条边，请在视图中选择。"
    "No matching edge. Check the two XYZ points" =>
      "找不到对应的边，请检查两个端点的 XYZ 坐标。"
    "Invalid freeform suggestion" =>
      "建议与当前曲面操作不符，请检查序号和尺寸。"
    "Set outline offset to zero for a spline feature" =>
      "请先将轮廓偏移设为零。"
    "Separate adjacent path points" => "请分开相邻路径点。"
    "Check section scale and height" => "请检查截面比例和高度。"
    "Start the loft at height zero" => "首个截面高度应为零。"
    "Increase the height at each section" =>
      "每个截面的高度必须大于上一层。"
    "Increase the position at each section" =>
      "截面位置必须逐层递增，并在 0% 和 100% 之间。"
    "Use 2–64 path points" => "请设置 2–64 个有效路径点。"
    "Check the starting direction and limit twist to one turn" =>
      "请检查起始方向，扭转不超过一圈。"
    "Choose a section axis transverse to the path" =>
      "起始 X 方向不能为零或与路径起始切线平行。"
    "Stationary sweep path" =>
      "路径切线长度为零，请调整路径点。"
    "Sweep doubles back" =>
      "路径在折返点反向，请调整相邻路径点。"
    "Use 2–64 path points, positive scale and at most one turn" =>
      "请使用 2–64 个路径点、正比例，扭转不超过一圈。"
    "Check face distance" | "Check face displacement" =>
      "请检查面的移动距离。"
    "Invalid face suggestion" =>
      "建议与所选面不符，请改写描述或手动设置。"
    "Choose a local face" | "Invalid face edit" =>
      "请重新选择本零件上的面。"
    "Choose a regular extrusion" | "Choose a complete round wall" =>
      "请选择未被切开的完整拉伸面。"
    "Choose an isolated boss or pocket"
    | "Feature does not have a closed rim" =>
      "请选择底部轮廓封闭的独立凸台或凹槽。"
    "Move the feature along its base" | "Move the feature in its plane" =>
      "请沿底面平移特征。"
    "Choose a plane or cylinder" => "请选择平面或圆柱面。"
    "Face would collapse"
    | "Face would cross an adjacent edge"
    | "Edited boundaries intersect"
    | "Opening leaves the face"
    | "Openings overlap"
    | "Empty boundary" => "边界相交或实体消失，请减小修改量。"
    "Adjacent faces disagree at a vertex"
    | "Unresolved face junction"
    | "Cannot extend this neighbouring surface"
    | "Cannot extend this neighbouring curve" =>
      "无法延伸相邻面，请调整尺寸或改选其他面。"
    "Check cylinder radius" | "Choose a cylinder and a positive diameter" =>
      "请检查圆柱直径，半径必须大于零。"
    "Check face angle" => "请输入 −90° 与 90° 之间的非零角度。"
    "Enter a nonzero face offset" => "请输入非零偏移量。"
    "Choose coplanar faces" | "Faces do not share an edge" =>
      "请选择共用边的相邻共面面片。"
    "Replacement plane is perpendicular" =>
      "请选择与原面不垂直的替换面。"
    "Split must cross two boundary edges"
    | "Move the split away from a vertex or tangent" =>
      "请让分割线穿过两条边，并避开顶点和切点。"
    "Plane misses the solid" => "请将分割平面移到实体内部。"
    "Cylinder has an intersecting feature" =>
      "所选圆柱面与其他特征相交，请先修改相邻特征。"
    "Select material in the sketch" => "请在封闭区域内点选材料。"
    "Region changed. Select material again" =>
      "区域已改变，请清空选择并重新选取。"
    "Overlapping sketch curves" => "曲线重叠，请删除重复元素。"
    "Degenerate sketch tangent" =>
      "曲线端点方向不明确，请调整控制点。"
    "Choose edges on the same part" => "请选择同一零件上的边。"
    "Select a sharp edge" => "请选择两面相交的锐边。"
    "Choose edges between planes" | "Choose a straight edge or a round rim" =>
      "请选择两个平面之间的直边或完整圆周。"
    "Check edge selection and size" | "Reduce the edge size" =>
      "请检查选边并减小半径或退距。"
    "Incompatible corner"
    | "Incompatible edge setbacks"
    | "Interrupted edge chain" =>
      "无法连接转角，请检查相邻边或更改选边。"
    "Edge already selected" => "已选择此边。"
    "Choose an earlier region sketch" => "请选择前面的区域草图。"
    "A shared profile can only select regions" =>
      "复用草图时只能选择区域，请在源草图中编辑几何。"
    "Missing sketch point" => "草图点已丢失，请检查引用。"
    "Zero length line" => "直线长度为零，请移开端点。"
    "Check sketch radius" => "请检查圆的半径。"
    "Check circular arc" => "请检查圆弧端点和弧高。"
    "Check oval radii" => "请检查椭圆的两个半径。"
    "Sketch is too large" => "草图过大，请将其拆为多个特征。"
    "Choose a different trim or extension" =>
      "交点不在所选操作范围内，请改选边界或操作。"
    "The lines are parallel" => "两条直线平行，请改选边界。"
    "Use a fraction between 0 and 1" =>
      "请使用大于 0 且小于 1 的分割比例。"
    "Too many sketch intersections" => "交点过多，请拆分草图。"
    "Invalid sketch curve" => "曲线无效，请检查端点与控制点。"
    "Collapsed sketch region" => "草图区域面积过小，请调整边界。"
    "Missing driven sketch point" =>
      "找不到受驱动的草图点，请解除或更换引用。"
    "Choose a round source" => "请选择圆柱面或圆弧。"
    "Choose an edge" => "请选择一条边。"
    "Choose two parallel faces" => "请选择两个平行的平面。"
    "The axis already locates the hole" =>
      "孔的位置已由轴线确定，请移除平移关联。"
    "Choose an axis normal to the workplane" =>
      "请选择与工作平面垂直的轴。"
    "A dimension has two drivers" =>
      "同一尺寸只能设置一个驱动来源。"
    "Check dimension scale and offset" => "请检查倍率和余量。"
    "A projection cannot drive its own plane" =>
      "投影不能驱动自身的平面。"
    "Project onto an absolute sketch coordinate" =>
      "请先将草图坐标改为绝对坐标。"
    "Depth already follows a boundary" =>
      "高度已由终止条件确定，请解除高度驱动。"
    "A solved coordinate cannot also follow geometry" =>
      "已参与求解的坐标不能同时关联几何。"
    "Choose a hole for a diameter" => "直径关联只能用于圆孔。"
    "Target is behind the profile. Reverse direction" =>
      "目标位于轮廓后方，请反转方向。"
    "Target plane is parallel to the extrusion direction" =>
      "目标平面与拉伸方向平行，请重新选择。"
    "Target cuts across the starting profile" =>
      "目标面与起始轮廓相交，请调整起点。"
    "Choose a planar end face and check its offset" =>
      "请选择平面并检查法向偏移。"
    "Choose a planar face" => "请选择平面。"
    "Through all requires Cut" => "贯穿全部需要选择切除。"
    "No boundary ahead of the profile" =>
      "前方没有边界，请反转方向或调整起点。"
    "Next boundary meets a corner" =>
      "射线经过棱角，请指定终止面。"
    "Next surface is curved. Choose a planar limit" =>
      "下一面为曲面，请指定平面。"
    "Use a positive diameter and Cut for a hole" =>
      "圆孔需要正直径并使用切除。"
    "Clear sketch constraints, offset and rim finishes first" =>
      "请先清除约束、偏移和边处理。"
    "Relations require a straight extrusion or rib" =>
      "关联需要无拔模的拉伸或加强筋。"
    "Choose a face with a nonzero projected area" =>
      "请选择投影面积非零的平面。"
    "Project circular edges onto a parallel plane" =>
      "请将圆弧投影到平行平面。"
    "Fitted intersection traces cannot drive an extrusion" =>
      "拟合交线不能用于驱动拉伸。"
    "The mate drives its own datum. Choose a stock datum" =>
      "配合会改变自身的基准，请改选基体基准。"
    "Choose an earlier solid" => "请选择已有实体。"
    "Deleted or missing topology reference" =>
      "引用的几何已删除或丢失。"
    "Changed or merged topology reference. Rebind explicitly" =>
      "几何已变化或合并，请重新选择。"
    "Split or ambiguous topology reference. Rebind explicitly" =>
      "几何已分裂或无法唯一识别，请重新选择。"
    "Anonymous operand. Assign a producer before binding" =>
      "该几何缺少稳定来源，请改选有名称的特征。"
    "Support type changed" => "基准类型已改变。"
    "A topology workplane needs an earlier solid" =>
      "拓扑工作平面需要已有实体。"
    "Place mounts before wall slots and lid vents" =>
      "请按支柱、侧孔和盖板通风孔的顺序添加装配特征。"
    "Part width conflicts with its width link" =>
      "请核对零件宽度与联动比例、余量。"
    "Choose an earlier parent part" => "请选择前面已创建的父零件。"
    "Check the connection and gap" => "请核对连接和间距。"
    "Link width once after a connection" =>
      "请在连接之后设置一次宽度联动。"
    "Use one connection per child part" =>
      "每个子零件只能有一个连接。"
    "Connect each additional part to an earlier part" =>
      "请将后续零件连接到前面的零件。"
    "Check the design steps and dimensions" =>
      "请检查设计步骤和尺寸。"
    "Check assembly dimensions and gap" =>
      "请检查尺寸和盖板间隙，间隙不能为负。"
    "Check assembly origin" => "装配原点超出范围，请调整位置。"
    "Reduce the wall or increase the case size" =>
      "请减小壁厚或增大外壳。"
    "Bore must be smaller than post diameter" =>
      "孔径必须为正且小于柱外径。"
    "Posts overlap or cross the wall. Adjust inset or diameter" =>
      "支柱相互重叠或超出边界，请调整边距或外径。"
    "Specify four posts with diameter, bore and edge inset" =>
      "请指定四根支柱的外径、孔径和中心到边缘的距离。"
    "Specify assembly dimensions in mm" =>
      "请补充装配尺寸（毫米）。"
    "Check assembly changes" => "请修改共享尺寸后再预览。"
    "Pattern copies coincide" =>
      "阵列位置重合，请调整间距或定位。"
    "Use 2–32 copies" => "阵列数量应为 2 至 32。"
    "Slot length must exceed diameter" => "槽长应大于槽宽。"
    "Check wall or corner size" | "Check cylinder wall" | "Chamfer too large" =>
      "请缩小壁厚或角部尺寸。"
    "Place one corner treatment before shell and sketches" =>
      "圆角或倒角只能选一项，且要放在抽壳和草图之前。"
    "Place one shell before sketches" =>
      "抽壳只能使用一次，且要放在草图之前。"
    "Use Through for a full-depth cut" =>
      "切除深度超出基体，请改用贯穿。"
    "Profile outside the stock face" | "Profile outside the cylinder" =>
      "轮廓超出基准面，请调整位置或尺寸。"
    "Check stock dimensions" => "请检查基体尺寸。"
    "Check sketch dimensions" => "请检查草图尺寸。"
    "Check extrusion depth" => "请检查拉伸深度。"
    "Check the selected face, operation and dimensions" =>
      "请核对基准面、操作与尺寸。"
    "Check the selected target and dimensions" =>
      "请核对编辑对象和尺寸。"
    "Start with a box or cylinder" =>
      "请指定长方体、圆柱或支架的完整尺寸。"
    "No dimension changed" => "参数没有变化，请调整描述。"
    "Specify the part and its dimensions in mm" =>
      "请补充零件类型和尺寸（毫米）。"
    "Check adjustable sketch dimensions" =>
      "请检查可调整的顶点与坐标。"
    "Choose two existing sketch points" =>
      "请选择两个不同的现有顶点。"
    "Check distance" => "请输入正距离。"
    "Too many sketch constraints" =>
      "可调整的尺寸与约束分别不能超过 64 项。"
    "Check workplane and angles" =>
      "请检查工作平面的位置和旋转角度。"
    "Check section offset" => "请检查轮廓偏移量。"
    "Check rib width and open path" =>
      "请检查筋厚度和开放路径的末点。"
    "Edge finishes need an extrusion without draft or offset" =>
      "拉伸边处理需要将拔模和偏移量设为零。"
    "Check height and draft angle" => "请检查高度和拔模角。"
    "Use nonnegative radii and a valid turn" =>
      "半径不能为负，请检查旋转角和分段数。"
    "Check rail length" =>
      "扫掠路径需要 2 至 64 个点，请检查截面采样数。"
    "Check rail coordinates" => "请检查扫掠路径点坐标。"
    "Check upper section points" =>
      "请检查上截面顶点，移除拉伸边处理。"
    "Match the two section counts and set height" =>
      "上下截面的采样点数须相同，高度须为正。"
    "Missing or forward workplane reference" =>
      "工作平面基准已缺失，请选择前序操作的基准。"
    "Create one body before combining sections" =>
      "合并截面前需要先创建实体。"
    "Choose a straight edge with sharp ends and a smaller finish" =>
      "请选择两端为尖角的直边，边处理尺寸须小于高度。"
    "Edge finish needs clear space along the whole edge" =>
      "请减小尺寸或选择整条边都有余量的外边。"
    "Coincident sketch points" => "请分开重合的点。"
    "Use 2 to 96 sketch points" => "草图需有 2 至 96 个点。"
    "Invalid sketch point" => "请检查草图顶点坐标。"
    "Missing or cyclic sketch reference" =>
      "顶点引用缺失或循环，请重新选择相对基准。"
    "Corner needs two non-collinear lines" =>
      "转角需要两条不共线的直边。"
    "Corner exceeds edge length" => "转角过大，请减小半径或退距。"
    "Check arc rise" => "请检查弧高，弧高不能为零。"
    "Check spline handles" => "请检查曲线控制柄。"
    "Use 3 to 256 section samples" =>
      "闭合截面需要 3 至 256 个采样点。"
    "Check point spacing and straight corners" =>
      "请移除重合点和共线的中间点。"
    "Outline crosses itself" => "轮廓自交，请移动顶点。"
    "Section has no area" => "截面面积为零，请调整顶点。"
    "Corner needs two straight edges" =>
      "转角处理需要两条相邻直边。"
    "Adjacent corners overlap" => "相邻转角重叠，请减小尺寸。"
    "Offset reverses direction" | "Offset collapses an edge" =>
      "偏移使边反向或消失，请减小偏移或拔模角。"
    _ => "无法重建特征，请检查参数与顺序。"
  }
  l(
    if s == "Pattern copies coincide" {
      "Copies coincide. Move the sketch off the mirror axis or change the pitch."
    } else {
      s
    },
    zh,
  )
}

///|
fn dom(name : String, args : FixedArray[V]) -> V {
  invoke(get(api, "dependency_0." + name), args)
}

///|
fn el(parent : V, tag : String, label : String, cls : String) -> V {
  dom("element", [parent, v(tag), v(label), v(cls)])
}

///|
fn button(parent : V, label : String, click : () -> Unit) -> V {
  dom("button", [parent, v(label), v(click)])
}

///|
fn set(node : V, key : String, value : V) -> Unit {
  put(node, key, value) |> ignore
}

///|
fn mount(
  rail : V,
  def : V,
  id : V,
  allowed : V,
  submit : V,
  hit : V,
  state : V,
  next : V,
) -> Unit {
  mount_geometry(rail, def, id, allowed, submit, hit, state)
  if exists(def) && exists(next) {
    button(rail, l("New profile part", "新建轮廓零件"), fn() {
      if truthy(invoke(allowed, [])) {
        section_editor(
          {
            kind: "geometry",
            id: string(next),
            create: true,
            next: 2,
            layers: [new_section(1, New)],
          },
          undef(),
          submit,
          state,
        )
      }
    })
    |> ignore
  }
  if !exists(def) {
    let plan = button(rail, l("AI design", "AI 设计"), fn() {
      if truthy(invoke(allowed, [])) {
        design_editor(string(id), None, fn(a) {
          if truthy(invoke(allowed, [])) {
            invoke(submit, [a]) |> ignore
          }
        })
      }
    })
    call_void(plan, "setAttribute", [v("data-design-plan"), v("")])
    mount_assembly(rail, undef(), id, allowed, submit)
    mount_intent(rail, None, "", id, allowed, submit, hit)
    let fit = button(rail, l("Fit box", "容纳盒"), fn() {
      if !truthy(invoke(allowed, [])) {
        return
      }
      let tree = fit_box(80, 50, 30, 1, 2) catch { _ => return }
      panel(
        tree,
        l("Fit box", "容纳盒"),
        "",
        fn(updated) {
          if truthy(invoke(allowed, [])) {
            invoke(submit, [feature_actions(id, updated, None, true)]) |> ignore
          }
        },
        fresh=true,
      )
    })
    call_void(fit, "setAttribute", [v("data-fit"), v("")])
    return
  }
  let context = context_for(prop(def, "assemblyLink"), id)
  if exists(prop(def, "assemblyLink")) {
    mount_assembly(rail, prop(def, "assemblyLink"), id, allowed, submit)
    if context is None {
      return
    }
  }
  let tree = if exists(prop(def, "featureTree")) {
    decode(parsed(prop(def, "featureTree"))) catch {
      _ => return
    }
  } else {
    let base : Stock = @json.from_json(parsed(prop(def, "shape"))) catch {
      _ => return
    }
    ignore(plane(base, "+Z")) catch {
      _ => return
    }
    { base, steps: [], next_id: 1, rules: [], }
  }
  mount_intent(
    rail,
    Some(tree),
    text(def, "part"),
    id,
    allowed,
    submit,
    hit,
    context~,
  )
  let label = l("Features", "特征")
  let b = button(rail, label, fn() {
    if truthy(invoke(allowed, [])) {
      panel(
        { ..tree, steps: tree.steps.copy(), },
        text(def, "part"),
        picked_face(tree.base, invoke(hit, [])),
        fn(updated) {
          invoke(submit, [feature_actions(id, updated, None, false, context~)])
          |> ignore
        },
        context~,
      )
    }
  })
  set(b, "ariaLabel", v(label))
  if !tree.steps.is_empty() {
    set(b, "textContent", v(label + " · " + tree.steps.length().to_string()))
  }
  call_void(rail, "insertBefore", [
    b,
    call(rail, "querySelector", [v("[data-force], [data-tool=duplicate]")]),
  ])
}

///|
#export_name("initialize")
pub fn initialize(bindings : V) -> V {
  @host.set_thrower(prop(bindings, "throwValue"))
  ignore(merge([api, bindings]))
  obj([
    ("reviseGeometry", v(revise_geometry)),
    ("mountSteps", v(mount_steps)),
    ("guideView", v(guide_view)),
    ("guidePanel", v(guide_panel)),
    ("canGuide", v(can_guide)),
    (
      "guideHint",
      v(fn() {
        l(
          "Edit the linked dimensions or the guide in Changes.", "请在修改面板编辑关联尺寸或导轨。",
        )
      }),
    ),
    ("importStep", v(import_step)),
    (
      "exportStep",
      v(fn(scene : V, alert : V) -> V {
        let file = @scene.step_text(string(scene)) catch {
          e => {
            invoke(alert, [
              v(
                l("STEP needs analytic solids. ", "STEP 需要解析实体。") +
                message(e),
              ),
            ])
            |> ignore
            return undef()
          }
        }
        call(create("TextEncoder", []), "encode", [v(file)])
      }),
    ),
    ("actionLabel", v(action_label)),
    ("describeGeometry", v(describe_geometry)),
    ("applyGeometry", v(apply_geometry)),
    ("expandDesign", v(expand_design)),
    ("describeDesign", v(describe_design)),
    ("reviseDesign", v(revise_design)),
    ("mountMate", v(mount_mate)),
    ("describeMate", v(describe_mate)),
    ("applyMate", v(apply_mate)),
    ("applyPlacements", v(apply_placements)),
    ("regenerateMates", v(regenerate_mates)),
    ("checkMateEdit", v(check_mate_edit)),
    ("mount", v(mount)),
    ("contextChanges", v(context_changes)),
    ("describeAssembly", v(describe_assembly)),
    ("gripChange", v(grip_change)),
    ("applyAssembly", v(apply_assembly)),
    ("validateIntent", v(validate_intent)),
    ("rebuild", v(rebuild)),
    ("propagate", v(propagate)),
    ("reviseFeatures", v(revise_features)),
    ("describeFeatures", v(describe_features)),
  ])
}
