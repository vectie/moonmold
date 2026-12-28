<img align="right" src="assets/moonmold.svg" width="88" height="88" alt="MoonMold" />

# MoonMold

[English](README.md)

打开[曲边嵌件](fixtures/geometry/curved-insert.design.json)。选择第一个零件，进入「建模 → 编辑轮廓 → 编辑 L1」。将「L1 P5 X %」从 17 改为 18，预览并应用修订。再编辑第二个零件，查看两端的 G2 接缝。第一端会跟随经过第五个点的两段三次曲线。[查看恢复原理与验证结果](docs/project/FREEFORM_TO_DELIVERY.md#changing-the-bend-and-the-partition-together)。

打开[分段嵌件](fixtures/geometry/split-insert.design.json)，选择第二个零件，进入「建模 → 编辑轮廓」。第一端的 G2 接缝跨过 L1 上的两条边。回到第一个零件，编辑 L1，点「移除末点」并应用修订。两边合并后，[关联区间](docs/project/FREEFORM_TO_DELIVERY.md#following-a-trim-through-a-split)依然覆盖原来的整段。用「添加点」可以再次分段。

打开[关联嵌件](fixtures/geometry/linked-insert.design.json)，选第一个零件，进入「建模 → 编辑轮廓 → 编辑 L1」。把「L1 P1 X %」和「L1 P4 X %」都改成 12，预览并应用修订。第二个零件会随开口变宽。试试「恢复 L1」，查看哪条边需要修复，再点「重新裁剪 L1」恢复关联。[查看重建过程和测量结果](docs/project/FREEFORM_TO_DELIVERY.md#following-a-cut-on-a-solid)。

打开[裁剪边过渡](fixtures/geometry/transition.design.json)，选择「编辑轮廓」，点选父曲面 2 的接缝。把「裁剪弯度 %」从 −12 改为 −8，检查两端间隙、夹角和曲率差。点一次「反向区间」查看交错的起点，再点一次恢复。「来源曲面」可以载入从其他设计保存的开放曲面。只有[过渡面](docs/project/FREEFORM_TO_DELIVERY.md#blend-independent-trim-edges)会加厚。

打开[回转套筒](fixtures/geometry/sleeve.design.json)，下载 `model.step`。在「编辑轮廓」中选择「核对 STEP 副本」，查看 L1 对应的各个面。将 L1 的 X 从 105% 改为 95%，孔会移过接缝。再次核对旧文件时，工作台会提示不匹配。

保持孔的位置不变，试试[把 14 张面拆成 15 张](docs/project/FREEFORM_TO_DELIVERY.md#recovering-an-opening-after-a-face-split)，或[转动接缝，让 14 张面变成 12 张](docs/project/FREEFORM_TO_DELIVERY.md#changing-the-partition-on-both-sides)。后一份副本中有四张面属于 L1，恢复一次就能填回整个孔。

如果另一份设计在裁剪线外[延长了底层曲面](docs/project/FREEFORM_TO_DELIVERY.md#changing-the-support-beyond-the-trim)，核对时会检查保留区域的曲面和完整边界。可以用[原曲板](fixtures/kernel/trimmed-sheet.scene.json)和[延长后的副本](fixtures/kernel/extended-sheet.scene.json)双向验证。

再试试[斜裁曲面](fixtures/kernel/slanted-crown.scene.json)和[改变四侧余量后的副本](fixtures/kernel/recropped-crown.scene.json)。两份文件的底层曲面范围不同，双向核对都能找回[全部六个面](docs/project/FREEFORM_TO_DELIVERY.md#recovering-a-curved-trim-on-a-coupled-surface)。
如果其他软件[重新拟合了空间边线](docs/project/FREEFORM_TO_DELIVERY.md#recovering-independently-fitted-edges)，恢复引用时会核对整段曲线和保留下来的曲面。遇到多个可能的面，仍需手动修复引用。
即使没有原始设计，也可以[只读比较两份分别拟合的 STEP 曲面实体](docs/project/FREEFORM_TO_DELIVERY.md#comparing-two-fitted-step-bodies)。恢复开孔仍需原始加厚操作和开孔记录。

打开[双开口曲面](fixtures/geometry/panel.design.json)，选择「编辑轮廓」→「恢复 L1」。椭圆孔消失，平滑轮廓 L2 仍然保留。把 X2 Y2 改为 10 mm，再点「重新裁剪 L1」，拖动椭圆中心调整孔位。法向厚度填负值即可反向加厚。从零开始时，在矩形轮廓的「操作」中选择「裁剪曲面」。[查看构造步骤与实测误差](docs/project/FREEFORM_TO_DELIVERY.md#restoring-a-single-sheet-loop)。

打开[弹簧夹](fixtures/geometry/spring.design.json)，编辑 g2 的「分区切除」。在「工作平面」中把「平移 X」改为 0.5 mm。两端的选择都应保留，修改后体积约为 18,847.1888 mm³。

打开 [U 形夹](fixtures/geometry/clip.design.json)，编辑 g2，在「结果」中选「分区切除」。两处材料在俯视图中重合。按列表中的 Z 值区分，切除 5 mm 处、保留 29 mm 处，点「确认区域」。把切除高度从 34 mm 降至 15 mm，确认后恢复 34 mm，只需补选重新出现的区域。[查看分阶段实现与验证](docs/project/FREEFORM_TO_DELIVERY.md#selecting-material-on-a-folded-wall)。

打开[鞍点示例](fixtures/geometry/saddle.design.json)，编辑轮廓并选择「检查曲面接触」。把 X2 Y2 从 10 改为 9.5 mm，再次检查，观察两条交线分开。恢复到 10 mm 后，可在 (24, 15, 10) 看到四支交点。参见[实体验证和交换结果](docs/project/FREEFORM_TO_DELIVERY.md#four-branches-at-a-saddle)。

选中 g2，在「结果」中选「按区域保留」。点击左上角标签，或将区域 1 改为「g2 · 上方」。四个区域的投影面积各为 360 mm²，只切换这一区域，体积就从 13,680 增至 14,040 mm³。预览、应用修订并重新打开设计。

将 X2 Y2 改为 9.5 mm 后，两个区域合并。其余两处保留原选择。为标有 **?** 的合并区域选一张曲面，再点「确认区域」。恢复到 10 mm 后，分别选择拆开的两个区域。若要把选择留在原 XY 坐标，可改用「按固定点保留」。[查看边界跟随和回读验证](docs/project/FREEFORM_TO_DELIVERY.md#following-a-moving-boundary)。

在轮廓编辑器打开[样条扫掠](fixtures/geometry/spine.design.json)或[多截面放样](fixtures/geometry/stations.design.json)，修改路径点、扭转角或截面比例。打开[曲线网格凸台](fixtures/geometry/network.design.json)，上下拖动中心交点，同时修改两条曲线。

打开[折返曲面透镜](fixtures/geometry/fold.design.json)，第二步的斜孔同时与两片三次放样曲面的上、下两条交线相切。编辑「g2 · 拉伸」的工作平面，将「平移 X」改到 −8.988 或 −9.012 mm，在预览中选「俯视」观察孔口，再恢复到 −9 mm。[原生示例](fixtures/kernel/folded-bore.scene.json)使用有理圆弧。参见[体积核对与适用范围](docs/project/FREEFORM_TO_DELIVERY.md#one-bore-touching-two-branches)。

打开[部分重叠的凸台](fixtures/geometry/overlap.design.json)，编辑第二个曲线网格，选择「检查曲面接触」。将 X1 Y2 从 10 改为 9.5 mm，再次检查，观察边界上的接触点如何变成一段弧线。

打开[带斜槽的零件](fixtures/geometry/recut.design.json)，选择「编辑轮廓」→「g3 · 拉伸」→「工作平面」。将「平移 X」从 19 改为 26 mm，预览实体并应用修订。斜槽移出两片曲面的交线，方孔保持原位。

打开[分成两片的凸台](fixtures/geometry/raise.design.json)，编辑「g1 · 曲线网格凸台」，将 X3 Y2 从 11 改为 11.2 mm。选择「替换引用」→「查看原 X、Y 处的面」，检查右侧曲面移动后的位置。选择「使用基准」确认，或取消并保留待修复状态。[斜孔原生示例](fixtures/kernel/tilted-bore.scene.json)展示了孔壁与两片样条曲面交线相切的情况。

原生示例包括沿空间曲线生成的[五截面手柄](fixtures/kernel/grip.scene.json)、由六片曲面缝合的[弯环段](fixtures/kernel/sector.scene.json)，以及保留裁剪前母面的[加厚面片](fixtures/kernel/sheet-skin.scene.json)。详见[构造路线与验证记录](docs/project/FREEFORM_TO_DELIVERY.md)。

[带拇指凹槽的空心握把](docs/project/FREEFORM_TO_DELIVERY.md#first-contact-inside-a-hollow-handle)展示了内壁首次接触时的两个面名。抬高导轨 1 mm 后，可以重新生成实体、剖面图和材料表。

在[加权曲面裁剪样例](fixtures/kernel/trimmed-crown.scene.json)里修改盒子的高度，观察封闭交线和保留体积的变化。[双曲面相减样例](fixtures/kernel/trimmed-pair.scene.json)展示同一条交线在两侧不同的 UV 坐标。参阅[求交、裁剪与 STEP 验证](docs/project/FREEFORM_TRIMMING.md)。

原生内核示例包括[加权曲面实体](fixtures/kernel/weighted-pad.scene.json)和[折弯支架与框架](fixtures/kernel/workshop.scene.json)。按[精确几何编译指南](docs/project/EXACT_GEOMETRY.md)修改板厚、展开并核对孔位、下料表和关联尺寸。装配中的 **检查行程** 同时给出连续行程的间隙范围和采样结果，无法判定的区间会单独显示。

打开[共享草图连杆](fixtures/geometry/shared-link.design.json)，在 **变更 → g1** 修改孔距，观察两个下游特征一起重建。打开[三边圆角](fixtures/geometry/corner.design.json)，在 **编辑轮廓** 修改半径或改为倒角。

**打开设计** 支持 [STEP 带孔板](fixtures/geometry/plate.step)。选择孔壁，将孔径从 8 mm 改为 10 mm，保存设计即可保留原始 STEP 和修改记录。打开[双板装配](fixtures/geometry/plate-pair.stp)，通过 **配合 → 实体检查** 测量两板之间的 8 mm 间隙。详见[建模路线与验证记录](docs/project/MODELING_ROADMAP.md)。

> **领域包 · 数字模型早期 Alpha 版本。** 完整的能力边界、表达真实性、原生 CAD 证据、权限上限及发布门禁，请先阅读 [产品契约](docs/PRODUCT_CONTRACT.md)。

MoonMold 是可独立安装的 MoonSuite 领域包，将受控的空间意图、参考几何及约束条件转化为可编辑的数字模型，同时附上针对特定表达形态的校验证据。它可以产出制造候选件，但绝不宣称结构安全或物理可用，也不具备触发任何物理动作的权限。

用[轮廓实体](docs/EDITABLE_DESIGN.md#draw-a-profile-solid)从空白画出截面，拖动顶点或输入尺寸，在工作平面上拉伸、旋转、扫掠或放样。也可以直接打开[桌边挂钩](fixtures/geometry/hook.design.json)、[扫掠件](fixtures/geometry/rail.design.json)和[放样件](fixtures/geometry/blend.design.json)，离线修改并预览。

从 [AI 设计](docs/EDITABLE_DESIGN.md#plan-a-design-with-moonclaw) 开始，输入需求或选择一条 MoonProj 任务。MoonClaw 在本机提出步骤，MoonMold 校验尺寸与连接。核对零件、修正尺寸并预览后，再应用为一次修订。可离线打开[带通风孔的外壳](fixtures/vented-case.design.json)和[宽度联动的双板](fixtures/linked-plates.design.json)。

用[配合](docs/EDITABLE_DESIGN.md#connect-parts-with-mates)连接独立零件。打开[可调支架](fixtures/adjustable-stand.design.json)，选中托架 `box-5`，打开 **配合**，拖动示意图或输入角度，预览整组零件的变化。

从 [AI 装配](docs/EDITABLE_DESIGN.md#create-a-linked-assembly) 开始，用描述或尺寸创建带盖外壳或双层板。用 **查看内部** 检查支柱和孔位。选中任一零件，打开 **装配** 修改共享尺寸。在[装配中编辑零件](docs/EDITABLE_DESIGN.md#edit-a-part-in-context)，为侧壁开接口、给盖板排散热孔。加宽外壳时，孔距随宽度更新，安装孔仍与支柱同轴。手工建模和重开设计无需本机模型。

选择[容纳盒](docs/EDITABLE_DESIGN.md#drive-a-part-with-constraints)，输入物品尺寸、单侧间隙和壁厚，即可查看内腔与外部尺寸。在 **特征 → 约束** 中可以命名变量、锁定尺寸、关联孔径、对齐草图或设置硬性范围和偏好值。修改驱动尺寸后，相关特征会重新计算，冲突会阻止应用。

通过[AI 建模](docs/EDITABLE_DESIGN.md#describe-a-part-or-a-change)，可以描述一个零件，或选中已有特征修改尺寸。生成提议需要本机 Ollama 和 `qwen3:4b-instruct`。核对原生预览后，可以手动调整参数、应用或取消。设计文件会保存已采纳的描述和特征树，重开和手工编辑无需模型。

在本地工作台中，你可以直接[打开并修改装配设计](docs/EDITABLE_DESIGN.md)，将当前方案与候选改动做对比，追踪缺失的几何关系，区分硬性限制与偏好设置，并测试小幅偏移。重新打开设计文件时，原始输入、测量记录和历史决策都会完整保留。详细决策路线与验收记录见 [决策计划](docs/project/DECISION_PLAN.md)。

[设计编译器](docs/project/DESIGN_COMPILER.md) 会复用未改变的几何。可以打开
[联立约束草图](fixtures/geometry/solved.design.json) 修改距离，在特征编辑器中
[比较尺寸方案](docs/EDITABLE_DESIGN.md#compare-sizes)，或通过命令行将符合条件的零件
[导出为 STEP 和正投影视图](docs/NATIVE_SCENE.md#analytic-exchange)。
[曲面求交与布尔运算](docs/project/SURFACE_BOOLEAN.md) 记录了不等径交叉孔、球面、
圆环面和三次曲线拉伸壁的连续编辑及独立回读结果。
在零件上使用[选择几何](docs/EDITABLE_DESIGN.md#pick-geometry)，可以查看面、边和
顶点的几何信息，并将其设为工作平面或配合基准。打开[顶面凸台示例](fixtures/geometry/topology.design.json)
修改底板宽度，可以看到凸台随顶面中心移动。

打开[轴与底板](fixtures/geometry/shaft.design.json)，把轴径从 8 改到 10 mm，
孔径会跟着变成 10.2 mm。移动轴时，孔中心也会移动。在轮廓实体的
[关联](docs/EDITABLE_DESIGN.md#link-a-feature-to-geometry)中还可以投影面轮廓、
用几何测量值驱动尺寸，或让拉伸停在指定面。

打开[双孔连杆](fixtures/geometry/link.design.json)，在轮廓编辑器的**约束**中把中心距
从 100 改为 80 mm。两侧直线保持相切，两个通孔仍然贯通。也可以从
**轮廓实体 → 草图区域 → 空白草图**开始，[绘制曲线并选择要保留的材料](docs/EDITABLE_DESIGN.md#select-sketch-regions)。

只想移动一个孔时，打开**选择几何**，选中孔壁后点击**编辑面**。
[修改后的连杆](fixtures/geometry/direct-link.design.json)保留了原草图，
将孔径改成 12 mm 和移动孔位是两次[可独立修改的操作](docs/EDITABLE_DESIGN.md#edit-a-face)。

## 定位与边界

MoonMold 负责语义化空间操作、可编辑模型产物、表达形态转换、校验发现记录以及制造候选件准备。以下内容明确落在范围之外：

- 任意脚本、Shell、Python 或 URL 执行（公共 API 仅接受有类型的语义操作）
- 通用参数化 CAD 声明或实体碰撞求解
- 结构认证、设备控制、机器人控制或物理制造授权

所有产物遵循严格的**表达真实性**原则：可编辑源模型、展示副本、仿真模型与制造候选件属于关联的兄弟产物，每次派生都会显式记录已知损失。渲染结果或可打印文件不能静默替代工程几何，参考夹具与原生 CAD 构建也保留独立的证据等级。

## 核心能力

### 原生 CAD 与场景构建

- **原生 MoonBit CAD 组件**（[原生 CAD 指南](docs/NATIVE_CAD.md)）：承担可复用实体运算、有界配方求值、网格剖分，支持 3MF 导出及 CPU 渲染。MoonLink 负责传递带版本的集成数据，CAD 产物始终留在 MoonMold 内部。
- **原生建筑场景**（[原生场景指南](docs/NATIVE_SCENE.md)）：`build` 命令与两组标准演示均运行原生 MoonBit 实体引擎与 CPU 渲染器，可编辑源文件采用 `model.scene.json` 格式，不支持 `.blend` 项目文件。
- **可编辑本地工作台**（[可编辑设计指南](docs/EDITABLE_DESIGN.md)）：支持命名尺寸、局部变体、方向间隙、显式范围、有序盒体平衡、局部平移与可重放数字试验。

### 2D 轮廓导入与拉伸

以下有界纯数字工作流除特别注明外，仅需 Node 环境即可运行：

| 工作流 | 说明 | 文档 |
| --- | --- | --- |
| 轮廓拉伸 | 从可编辑凹多边形 XY 轮廓生成封口 3D 参考体，修改顶点与高度后导出派生布局、OBJ 或 STL | [轮廓拉伸指南](docs/REFERENCE_PROFILE_EXTRUSION.md) |
| 轮廓开孔 | 为板件或支架参考体添加单个可编辑多边形内孔，支持 v2 配方保存以及面积/体积观测，不含通用 CAD 布尔运算 | [轮廓开孔指南](docs/REFERENCE_PROFILE_CUTOUTS.md) |
| 轮廓环变换 | 对外环、内孔或全部轮廓环应用显式平移、旋转、XY 等比缩放及枢轴设置，支持预览、应用或取消 | [轮廓环变换指南](docs/REFERENCE_PROFILE_TRANSFORMS.md) |
| SVG 轮廓与闭合曲线 | 选取多边形、闭合折线/路径、直角矩形、圆或椭圆，支持带显式逼近误差的 `M/L/Q/C/Z` 贝塞尔细分，也可调用 `moonmold-reference-svg --max-error` | [SVG 轮廓指南](docs/REFERENCE_SVG_PROFILE.md) |
| DXF 轮廓导入 | 检查已保存 CAD 图纸中的命名闭合多段线，选定显式单位后导入为可编辑 3D 轮廓 | [DXF 轮廓指南](docs/REFERENCE_DXF_PROFILE.md) |

### 网格、场景与布局编排

你可以在线框工作台中打开本地 OBJ 或 ASCII/二进制 STL，缩放、旋转、居中或贴地移动后再导出参考 JSON、OBJ 或 STL（见 [参考网格指南](docs/REFERENCE_MESH.md)）。如果需要组合多个参考体，[参考布局工作台](docs/REFERENCE_LAYOUT.md)可以分别保存它们的原始文件与变换矩阵，并导出合并后的网格。

针对多部件与多格式输入，工作台支持提取单个 OBJ 内的命名对象或分组（[命名部件指南](docs/REFERENCE_PARTS.md)），导入保留原始字节与单位转换的静态 GLB 场景（[GLB 导入指南](docs/REFERENCE_GLB_IMPORT.md)），以及读取 ASCII 与大小端二进制 PLY 1.0 索引三角网格（[PLY 工作流](docs/REFERENCE_PLY.md)，配套夹具为 `fixtures/reference-binary-ply.layout.json`）。已保存的完整方案可以并入当前布局（[布局合并指南](docs/REFERENCE_LAYOUT_MERGE.md)），也可以在保留既有位姿的前提下替换选定实例的内嵌网格（[源替换指南](docs/REFERENCE_REPLACEMENT.md)）。

### 定位、剖切、阵列与测量

布局中的实例可以按世界包围盒的最小点、中心或最大点对齐并附带毫米偏移（[参考对齐指南](docs/REFERENCE_ALIGNMENT.md)），也可以在固定端点间做等间隙排布（[等距分布指南](docs/REFERENCE_DISTRIBUTION.md)）。重复排布时，既能生成行列堆叠阵列（[参考阵列指南](docs/REFERENCE_ARRAYS.md)），也能按角度步长绕世界轴生成环形阵列（[环形阵列指南](docs/REFERENCE_CIRCULAR_ARRAY.md)），每个副本在保存重开后依然独立可编辑。

针对日常核验，工作台还集成了几类编辑与检查工具：按显式世界平面生成可重切的开放剖切视图（[表面剖切指南](docs/REFERENCE_CUT.md)），导出绑定源标识的 CSV 批量编辑缩放、角度和毫米偏移并在单次可撤销批次中应用（[位姿表格工作流](docs/REFERENCE_PLACEMENTS_CSV.md)），测量两处已放置顶点的有符号 XYZ 差值（[参考测量指南](docs/REFERENCE_MEASUREMENTS.md)），核算逐实例代数体积与质心（[闭合壳体积指南](docs/REFERENCE_VOLUME.md)），以及在不改动原文件的前提下对比两份已保存布局的差异（[版本对比指南](docs/REFERENCE_REVISION_COMPARISON.md)）。

### 图纸与 3D 查看器导出

参考布局工作台支持导出包含总尺寸（毫米）与源标识的顶/前/右三视图 SVG（[三视图指南](docs/REFERENCE_DRAWING.md)），也支持导出自包含 glTF 2.0 GLB 文件（[GLB 导出指南](docs/REFERENCE_GLB.md)），保留独立命名实例节点、米/Y-up 坐标系及源损失元数据。在命令行传入 `--format glb`，或在工作台点击 **Prepare GLB for 3D viewers** 即可生成。

## 架构与目录结构

MoonMold 核心是后端无关的 MoonBit 包，根包直接导出公共具体类型，调用方无需依赖内部模块即可构造并检查空间产物与血缘关系。跨产品交换只经由可序列化数据，不需要跨仓库源码导入：MoonTown 接收展示副本，MoonRobo 接收工程与碰撞表达，MoonMoon 接收仿真表达，MoonBook 维护参考出处与复盘记录。

| 路径 | 职责说明 |
| --- | --- |
| `types.mbt` / `operations.mbt` / `policy.mbt` / `manifest.mbt` | 根包公共类型、有界语义操作校验、策略门禁及清单声明 |
| `mock_backend.mbt` | 内存参考状态机，验证过期父摘要拒绝、幂等重放、冲突拒绝及权限上限 |
| `cad/` / `geometry/` | 原生 MoonBit 实体内核、网格剖分与几何运算 |
| `suite_adapter/` | `moonflow.adapter.v2` 清单声明与可移植请求/结果记录 |
| `adapter_runtime/` | MoonBit 持久化执行、日志重放、对账、健康证据及 SHA-256 绑定层 |
| `ui/rabbita-moonmold/` | Rabbita 空间操作台，负责加载请求、展示血缘、触发有界适配器并记录实名评审 |
| `adapter/` / `bin/` | Node 本地操作台服务、MCP 适配入口与参考工作流 CLI |
| `pack.json` / `product-registry-entry.json` | 可安装领域包边界与 MoonDesk 套件注册条目 |
| `docs/` | 契约、架构、原生 CAD、操作台及各项参考工作流文档 |

在套件编排边界上，MoonFlow 负责跨产品工作流调度，MoonClaw 保留为唯一的 Agent 运行时，MoonMold 的 Rabbita 操作台本身不内置额外的 Agent 规划循环。更多细节见 [系统架构](docs/ARCHITECTURE.md)、[职责与可测性](docs/RESPONSIBILITY_AND_TESTABILITY.md)、[包适配器说明](docs/PACK_ADAPTER.md) 与 [空间操作台指南](docs/OPERATOR_APP.md)。

## 快速开始

启动本地原生工作台：

```sh
npm run operator
```

在浏览器打开 `http://127.0.0.1:4193/`，选择 **Try a building** 或点击 **Open design** 加载建筑计划或 `model.scene.json`。修改尺寸或位姿，预览并应用改动后，通过 **Review file** 导出场景、3MF、GLB、STL 或 PNG，点击 **Save design** 即可保留原始输入与修订历史。

启动有界 stdio MCP 适配器（原生 CAD 工具名为 `moonmold_native_building`）：

```sh
npm run mcp
```

无人值守执行与见证边界由 `moonmold flow-adapter execute` 与 `moonmold flow-adapter attest` 承接：前者产出原生建筑证据，后者重新哈希全部声明输出、保留具体未知项并发布不可变的纯数字最终产物。

## 验证命令

Node 入口、工作台模块和内联参考页面由 MoonBit 生成。修改
[MoonBit 源码](ui/rabbita-moonmold/browser) 后，在仓库根目录运行
`npm ci --prefix ui/rabbita-moonmold`、`npm run generate` 和
`npm run check:generated`。[构建说明](README.mbt.md#rebuild-the-adapters-and-workbenches)
也列出了单模块构建和浏览器测试所需的工具。

```sh
moon check --target all --warn-list +unnecessary_annotation
moon test --target all
npm test
npm run demo
npm run demo:transfer
```

两条演示命令只在当前仓库的 `evidence/generated`（已被 git 忽略）下写入证据文件，两组夹具共用同一套通用流程但采用不同的拓扑与尺寸参数。

## 核心文档索引

- [产品契约](docs/PRODUCT_CONTRACT.md)：能力成熟度、表达真实性、权限上限及发布门禁
- [产品宪章](docs/CONSTITUTION.md)：权限边界与声明红线
- [系统架构](docs/ARCHITECTURE.md)：包划分、跨产品数据契约及编排边界
- [实验报告](docs/EXPERIMENT_REPORT.md)：当前开发历程、质量验证证据及已知局限
- [职责与可测性](docs/RESPONSIBILITY_AND_TESTABILITY.md)：平台与领域包的可执行归属规则
- [包适配器说明](docs/PACK_ADAPTER.md)：`moonflow.adapter.v2` 三项清单工具、持久化执行及对账
- [空间操作台指南](docs/OPERATOR_APP.md)：Rabbita 界面流程与实名评审
- [完整文档目录](docs/README.md)：全部设计计划、复盘与参考工作流文档清单
