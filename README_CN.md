<img align="right" src="assets/moonmold.svg" width="80" height="80" alt="MoonMold" />

# MoonMold

[English](README.md) · [原生迁移记录](docs/project/NATIVE_WORKBENCH.md) · [产品边界](docs/PRODUCT_CONTRACT.md)

MoonMold 是用 MoonBit 开发的 CAD 内核、本地工作台和 MoonFlow 适配器。构建、测试和运行均使用原生目标。页面只显示 MoonBit 生成的表单和投影图，禁用脚本后仍可使用。

[可编辑的系列产品设计路线，v47 至 v56](docs/project/V47_TO_V56.md)

[从设计意图到差异验证，v57 至 v67](docs/project/V57_TO_V67.md)

[修改模型后的功能验证，v68 至 v78](docs/project/V68_TO_V78.md)

[从参数修改到设计复核，v79 至 v89](docs/project/V79_TO_V89.md) · [Studio 操作指南](docs/project/V89.md)

[从配合要求到方案选型，v90 至 v100](docs/project/V90_TO_V100.md) · [Studio v100 操作指南](docs/project/V100.md)

用[叠装布局](fixtures/studio/stack.layout.json)把两根导轨上下对齐，再用[定位销选型请求](fixtures/studio/stack.search.json)比较六组孔径与孔距。查看每个方案的淘汰原因，打开胜出方案的可编辑项目，或把修改请求拖回原装配预览、应用和撤销。

打开[双导轨](fixtures/studio/mounting-rails.mold.json)，把[孔距 27.99 mm 的请求](fixtures/studio/rails.near.json)拖入 Studio。最后一个孔到端面只剩 0.03 mm。取消预览，再拖入[最小边距 4 mm 的要求](fixtures/studio/rails.margin.json)并应用。在参数编辑器选中 Pitch，点击「探查范围」查看局部可行区间。

试着把双导轨的 Pitch 改成 32 mm。预览会指出两个实例上都缺少最后一个孔。应用[四孔要求](fixtures/studio/rails.require.json)后，这种修改会被拒绝。[原生编辑指南](docs/project/V78.md)包含配置、图纸修复、局部装配编辑和改模回放的用法。

打开[双安装导轨](fixtures/studio/mounting-rails.mold.json)，在项目参数里将 Diameter 从 8 改为 10 mm。检查两条导轨的八个孔是否同时更新。再把 Pitch 改为 12 mm，孔间净宽将只剩 2 mm，预览应提示低于 6 mm 的下限。用[可调夹具](fixtures/studio/vise.mold.json)检查多规格与滑块行程。

## 原生桌面窗口

在 Apple 芯片 Mac 上运行发布包里的 `bin/moonmold-studio new`。
已安装 SDL3 的开发环境可运行 `moon run --target native cmd/studio new`。
拖入本地 STEP 文件可打开模型。按 Z 撤销，按 Y 重做。

| 任务 | 入口 |
| --- | --- |
| 选择面、边、顶点并拖动尺寸 | [原生视口](docs/project/V38.md) |
| 修改参数、调整特征顺序或修复引用 | [特征历史](docs/project/V39.md) |
| 关联命名尺寸并查看影响 | [项目参数](docs/project/V47.md) · [变更报告](docs/project/V48.md) |
| 打开[可调夹具](fixtures/studio/vise.mold.json)，修改 Opening 并交付三种规格 | [产品族](docs/project/V49.md) · [夹具验收记录](docs/project/V56.md) |
| 拖动草图尺寸、修剪圆、添加圆角 | [草图细化](docs/project/V50.md) |
| 扫掠、放样、阵列切除、填充和加厚曲面 | [路径建模](docs/project/V51.md) · [曲面](docs/project/V52.md) |
| 复用、替换和更新零件，检查运动干涉 | [组件](docs/project/V53.md) · [全模型检查](docs/project/V54.md) |
| 展开多折弯板、创建连接板或检查分型边 | [备料库](docs/project/V55.md) |
| 约束轮廓并选取闭合区域 | [草图](docs/project/V40.md) |
| 从空白创建[带螺纹孔的安装支架](fixtures/studio/bracket.mold.json) | [工具 → 建模](docs/project/V41.md) |
| 配合[第二个零件](fixtures/studio/assembly.mold.json)并驱动关节 | [装配](docs/project/V42.md) |
| 核对基准、接触和公差叠加 | [检查](docs/project/V43.md) |
| 放置关联尺寸并发布图纸 | [工程图](docs/project/V44.md) |
| 对照[卷边](fixtures/studio/hem.mold.json)与展开件、斜切型材、添加模塑特征 | [制造](docs/project/V45.md) |
| 对比外部回写的 STEP，重新交付[修订后的支架装配](fixtures/studio/revised.mold.json) | [交付包](docs/project/V46.md) |

保存项目可保留特征历史、配合、检查请求、图纸和撤销记录。交付包在新目录中分别保存工程几何、图纸与派生网格。制造候选仅供审查。

[从 v38 到 v46 的差距分析与分阶段验收](docs/project/V38_TO_V46.md)

## 启动工作台

安装支持原生编译的 MoonBit 工具链，在仓库根目录运行以下命令，打开终端打印的本地地址。

```sh
moon run --target native cmd/workbench
```

选择右上角的 **中文**。同一个进程的所有标签页共享一份模型。关闭前请点 **保存场景**，再在终端按 Ctrl+C 停止服务。

1. 从双孔板开始，把第一个孔的直径从 14 mm 改为 10 mm，点 **应用修改**。材料体积会增加约 904.779 mm³。
2. 切换俯视图，试用 **撤销** 和 **重做**。保存场景可继续编辑，导出 STEP 可交换工程几何。
3. 也可以从 **新建场景** 创建长方体或圆柱，再添加零件、调整尺寸和位置。底部可粘贴原生场景 JSON 或 STEP 文本。重建失败时保留上一次成功的模型。

4. 展开 **＋ 曲面**，选择 NURBS 控制网或 Gordon 曲线网。可新建曲面场景，也可添加到当前场景。点击控制点或交点，调整局部 Z 坐标。用 **厚度** 选择闭合方式，用 **保存场景** 保留可编辑的曲线。
   展开 **＋ 旋转圆环**，保留默认半径，点 **新建圆环场景**。把第 9 个路径控制点的 X 改为 18 mm，第 1 个点会同步移动，截面保持闭合。也可打开[跨双缝开孔的薄壁圆环](fixtures/kernel/double-port.scene.json)，查看孔壁和截面。
   要创建闭合实体，展开 **＋ 导轨放样**，选择矩形或椭圆。点选顶点后，橙线标出当前截面，蓝线标出对应导轨。可变换整圈截面、移动单个顶点或弯曲一段导轨。用 **插入截面** 在现有壁面上增加可编辑的轮廓。用 **创建配置表** 将导轨绑定到其他零件的有向边。返回原场景前单独保存配置表。
   展开 **＋ 路径扫掠**，可用加权控制点或空间草图驱动截面。打开[四分之一圆弯件](fixtures/kernel/quarter-bend.scene.json)，在「路径」修改权重，或在「截面」插入新轮廓。打开[直管](fixtures/kernel/straight-tube.scene.json)，在「空心壁」把壁厚从 1 改为 −1 mm，观察外径变化。改长路径后点「恢复实心」，长度会保留。
   在放样或扫掠中选 **绘制轮廓…**，在网格上点选顶点或填写坐标。闭合后可将边改为圆弧，或升阶、插节点和修改权重。打开[五截面握柄](fixtures/kernel/palm-grip.scene.json)，选第 3 截面、第 3 顶点，点「编辑轮廓」。将 P2 移到 (2, 6) mm，保持权重 1.25。应用后体积应为 7047.253 mm³。
   在[尺寸驱动的扫掠](fixtures/kernel/driven-sweep.scene.json)中，点「编辑轮廓」查看截面约束。创建配置表，将首尾截面的约束 2 都改为 12 mm，路径约束 2 改为 18 mm。体积应从 480 变为 864 mm³。
   在[关联截面](fixtures/kernel/linked-sections.scene.json)中选择截面 1，点「编辑轮廓」，将约束 2 改为 15 mm。应用后另一端宽度应为 18 mm，体积为 792 mm³。也可以在[弧端放样](fixtures/kernel/linked-radii.scene.json)上联动两个圆弧半径。
   用 **绘制贯通孔** 给放样或扫掠添加独立孔道。打开[双孔放样](fixtures/kernel/twin-passages.scene.json)，选择 bore1 的截面 2，把边长约束 2 从 6 改成 4 mm。体积应增加 72 mm³，另一个圆弧端孔保持原样。也可在[弯曲扫掠](fixtures/kernel/bent-passage.scene.json)中偏移中间截面的圆孔。
   打开[偏心孔扫掠](fixtures/kernel/offset-passage.scene.json)，在 **插入截面** 中填入 0.375，选择 **沿曲面插入**。保存的场景会保留参考截面，导出的 STEP 与插入前逐字节一致。只修改孔道在此处的轮廓，外壁保持原样，其他参考截面仍可移除。

   打开[盲孔扫掠](fixtures/kernel/blind-passage.scene.json)，选中 bore1，展开 **孔深**。可切换首端开口、末端开口或贯通。虚线表示孔底。位置 t 始终从首截面 0 向末截面 1 计量，沿曲线移动时，请在剖视图中核对实际距离。

5. 展开 **曲面相交**，选择 **打开相交示例**。橙线是两张曲面的公共交线。在两侧分别选择区域，移动曲面或控制点后检查面积。**保存曲面对** 保留两张源曲面和选区。也可单独保存开放曲面，或把选区加厚成实体。

   打开[折返环带](fixtures/kernel/folded-band.sheet-pair.json)，在曲面 A 点 **全选**。在 **环带边界** 中把上沿每行的第二个数增加 0.05，点击 **应用环带**。面积应从 276.46 增到 301.593 平方毫米。撤销后可在折返处[开孔并加厚](docs/project/NATIVE_WORKBENCH.md#edit-a-folded-band)。
   在 **曲面相交 → 扭转切割套筒** 中分别设置上下沿半径和圈数，或单独移动导轨控制点。打开[鼓形套筒](fixtures/kernel/barrel.sheet-pair.json)，将中部鼓量改为 −2 mm 可收腰。调整切面弓高可弯曲两条导轨之间的切割面。软件从[两条导轨和套筒](fixtures/kernel/twisted-rule.sheet-pair.json)求出两条交线。保留 A1，可将切出的带状曲面加厚。
   打开[曲面开窗](fixtures/kernel/window.sheet-pair.json)，选 A1 保留窗芯。换用[短切面](fixtures/kernel/return.sheet-pair.json)，交线折回同一条边，在 A 上只留下印迹。[横管](fixtures/kernel/pipe.sheet-pair.json)的两张曲面都首尾相接，选 A3 保留带两个孔的筒壁，选 B2 保留穿入筒内的管段。
   也可打开[双圈螺旋带](fixtures/kernel/spiral.sheet-pair.json)，在曲面 A 点 **全选**。在 **绕面轮廓** 中修改四个点，观察带宽和面积变化，再[开孔、加厚并导出 STEP](docs/project/NATIVE_WORKBENCH.md#draw-a-spiral)。

6. 打开[交线分裂示例](fixtures/kernel/split-rim.scene.json)，在 `saddle` 上把中央控制点（U = 3、V = 2）的局部 Z 改为 1.7 mm，保持权重 1。橙色虚线标出原来的圆角路径。点两圈里的数字分别预览，选定一圈后再应用。撤销会一起恢复控制点和原路径。

7. 打开[联动配置表](fixtures/kernel/linked-handle.configurations.json)，勾选 `trial` 和 `tall` 的高度，统一改为 95 mm，点 **重建配置表**。两行的底板体积都应为 7,600 mm³。可保存整张表，也可以单独导出选中行的 STEP。

8. 打开[先切割再倒圆的示例](fixtures/kernel/open-rim.scene.json)，切到俯视并隐藏控制点。金色交线的两端停在同一切面。在 **开放交线** 下输入半径 0.3 mm，点 **倒圆至端面**。移除圆角时，原切口仍然保留。
   在[变半径配置表](fixtures/kernel/radius-stations.configurations.json)中选 `early`，展开「半径控制点」，将 0.18 mm 对应的位置从 0.25 移到 0.30。再插入 t = 0.75、R = 0.18 mm 的控制点。保存此配置后，重新打开零件仍可逐点编辑。

9. 打开[失效详图示例](fixtures/kernel/missing-detail.drawings.json)，把已消失的排水孔换成通风孔面 `panel/loop/vent/0`。点 **预览修改**，核对剖面与三倍详图后 **应用修订**。整套下载包含可重新打开的图纸计划、报告、PDF 和每页的 SVG、DXF。

10. 打开[曲面斜剖示例](fixtures/kernel/oblique.drawings.json)，查看第 2 页。将 **剖切法向量** 从 1、1、1 改成 0、0、1 并预览，观察水平截面。右侧辅助图显示切面和观察方向。

11. 打开[装配剖面与尺寸公差](fixtures/kernel/limits.drawings.json)。在第 2 页把共用平面的偏移从 15 mm 改为 35 mm，预览时只有两根导轨被切到。将支架孔 `mount-b` 的下偏差和上偏差分别改为 −0.01 和 +0.03 mm，检查第 5 页的极限尺寸 5.99 至 6.03 mm。
    在[盲孔扫掠图纸](fixtures/kernel/floor-controls.drawings.json)里查看第 4 至 6 页的曲面轮廓度、平面度和倾斜度。把孔底参数从 0.375 改为 0.625 后，用修订场景检查参考。若允许采用新的倾斜角度，清空 G3 的基本角度，预览并核对后再应用。在[双孔板](fixtures/kernel/plate-controls.drawings.json)上还可检查基准复用和跨接缝的圆柱度。

12. 打开[边界消隐示例](fixtures/kernel/boundary.drawings.json)，在第 3 页「装配三视图」查看钢板背后的导轨。孔内的可见段是实线。新图纸默认逐视图自动计算，页脚会列出边界消隐的视图数。选「仅边界」可拒绝需要显示网格的投影。剖面计算可单独设置。
13. 打开[倾斜圆环](fixtures/kernel/ring.drawings.json)，在第 3 页对比俯视图和主视图。圆环倾斜 60°，俯视图中导轨沿孔中心线露出 2 毫米。[计算记录](docs/project/FREEFORM_TO_DELIVERY.md#visibility-through-an-inclined-ring)说明了如何判断内圈自身的遮挡。
14. 打开[加权曲面](fixtures/kernel/fold.drawings.json)，对比第 1 页等轴图的后缘与第 2 页主视图。下载图纸包，查看 `drawings.json` 中每段轮廓的 `hidden` 标记。[验收记录](docs/project/FREEFORM_TO_DELIVERY.md#visibility-on-folded-spline-faces)说明了如何核对曲面自身的遮挡。
    当两片曲面的轮廓比纸面笔画还近时，可以用[高次轮廓示例](docs/project/FREEFORM_TO_DELIVERY.md#intersect-high-degree-profiles)核对正视图中后方轮廓的三个显隐切换点。
    打开[相切与穿越示例](fixtures/kernel/mixed.drawings.json)，查看高度 3 mm 处的[两条接触线为何只有一条分割板面](docs/project/FREEFORM_TO_DELIVERY.md#separate-mixed-stationary-branches)。
    再打开[两线相遇的示例](fixtures/kernel/meeting.drawings.json)，沿着正视图检查两条轮廓在 x = 5 mm 处[如何切换显隐](docs/project/FREEFORM_TO_DELIVERY.md#follow-a-cut-through-a-tangent-curve)。
    在[双穿越示例](fixtures/kernel/junction.drawings.json)中，两条曲线都切开板面。查看[四个分区如何组成两个闭环](docs/project/FREEFORM_TO_DELIVERY.md#split-two-crossing-cuts)。
    对照[三线交点](fixtures/kernel/triple.drawings.json)和[相切窄带](fixtures/kernel/pinch.drawings.json)的第 3 页，检查[只共用一个顶点的区域](docs/project/FREEFORM_TO_DELIVERY.md#separate-multiple-cuts-and-a-pinched-strip)能否分别选取。
    再比较[三次接触](fixtures/kernel/contact-cubic.drawings.json)和[四次接触](fixtures/kernel/contact-quartic.drawings.json)。两组曲线在 x = 5 mm 处的切线和曲率都相同，[为何只有一组交换上下位置](docs/project/FREEFORM_TO_DELIVERY.md#follow-a-higher-order-contact)？
    打开[局部重合的交线](fixtures/kernel/shared-arc.drawings.json)，在第 3 页查看两侧缺口。x 从 3 到 6.5 mm 时，曲面与平面相切，[中间的材料仍然连通](docs/project/FREEFORM_TO_DELIVERY.md#follow-a-shared-arc)。
    打开[鞍面与顶面](fixtures/kernel/saddle-arc.sheet-pair.json)，查看[两张参数网格不同的曲面如何保留同一段相切线](docs/project/FREEFORM_TO_DELIVERY.md#transfer-a-cut-between-curved-grids)。
    再打开[透视变换后的曲面对](fixtures/kernel/perspective-arc.sheet-pair.json)，检查[高度变为有理函数后](docs/project/FREEFORM_TO_DELIVERY.md#cut-a-rational-height-field)两端选区的形状和面积。
    打开[弯边曲面对](fixtures/kernel/bowed-arc.sheet-pair.json)，[缩短裁剪范围](docs/project/FREEFORM_TO_DELIVERY.md#compare-curved-projected-rims)，检查为什么只有屋面被分成三个区域，鞍面只留下印痕。
    换成[边界不同的两张曲面](fixtures/kernel/partial-arc.sheet-pair.json)，保留屋面右端和鞍面左端。[用同一个平面剖切两块薄片](docs/project/FREEFORM_TO_DELIVERY.md#cut-different-natural-footprints)，再转动剖切面，观察屋面截面如何分成两块。
    打开[两张都回弯的曲面](fixtures/kernel/turning-oval.sheet-pair.json)，每张曲面分成三个区域。保留闭环内的区域，将 A 面加厚 0.25 毫米。重新导入 STEP 后，[核对第 2 页的 A–A 剖面](docs/project/FREEFORM_TO_DELIVERY.md#follow-both-turning-surfaces)。
    打开[相切的两片曲壁](fixtures/kernel/turning-touch.sheet-pair.json)，将 B 沿 X 移动 −0.001 毫米，[观察相切点如何变成闭环](docs/project/FREEFORM_TO_DELIVERY.md#distinguish-an-isolated-touch-from-a-cut)。撤销可恢复两张完整曲面。在[同时相切和相交的样例](fixtures/kernel/turning-mixed.sheet-pair.json)中，只有贯通交线会分割曲面。
15. 打开[双孔曲顶](fixtures/kernel/port.drawings.json)，第 2 页主视图的顶部轮廓在直径 2 毫米的孔处断开。后方的小孔截断了第 1 页的斜向轮廓。可按[核对方法](docs/project/FREEFORM_TO_DELIVERY.md#clip-a-fold-at-an-opening)检查两个孔缘的交点。
16. 打开[双孔曲顶剖面](fixtures/kernel/section.drawings.json)，在第 2 页把共用平面的偏移从 2.5 改到 3 毫米。小孔向外缘敞开，剖面面积从 58.266 降为 43.644 平方毫米。新图纸默认从实体边界计算剖面，自动模式会列出需要采样的零件。

17. 打开[盲孔和凸台](fixtures/kernel/step-cut.drawings.json)，在第 2 页查看 4 毫米处的孔底。偏移改为 10 毫米后，剖面保留圆孔，凸台根部没有内部接缝。再看[鞍面剖切](fixtures/kernel/saddle-cut.drawings.json)，两个各占 20 平方毫米的区域只在中心点相接。

18. 打开[双三次曲顶](fixtures/kernel/cross-cut.drawings.json)，在第 2 页查看两条斜率为零的交叉线。偏移从 2 毫米升到 2.125 毫米后，相接的矩形分离，内缘变成曲线。撤销可以恢复原始图纸。
19. 打开[尖点剖面](fixtures/kernel/cusp-cut.drawings.json)，在第 2 页将偏移从 2 毫米改成 2.1 毫米。尖端变圆，面板的剖面面积从 13.064 减到 7.199 平方毫米。
20. 打开[变宽曲顶与平面](fixtures/kernel/flare.sheet-pair.json)，查看两侧共用的尖点交线。曲面 A2 的面积为 11.523 平方毫米，平面 B2 的面积为 11.242 平方毫米，与 [2 毫米处的实体剖面](fixtures/kernel/flare-cut.drawings.json)一致。

打开已有文件或批量构建两个示例时，分别运行下面的命令。构建输出目录必须尚不存在。

```sh
moon run --target native cmd/workbench -- serve 8080 fixtures/kernel/gordon-crown.scene.json
moon run --target native --release cmd/workbench -- serve 8080 fixtures/kernel/crossing.sheet-pair.json
moon run --target native --release cmd/workbench -- serve 8080 fixtures/kernel/split-rim.scene.json
moon run --target native --release cmd/workbench -- serve 8080 fixtures/kernel/open-rim.scene.json
moon run --target native --release cmd/workbench -- serve 8080 fixtures/kernel/linked-handle.configurations.json
moon run --target native --release cmd/workbench -- serve 8080 fixtures/kernel/missing-detail.drawings.json
moon run --target native --release cmd/workbench -- serve 8080 fixtures/kernel/oblique.drawings.json
moon run --target native --release cmd/workbench -- serve 8080 fixtures/kernel/limits.drawings.json
moon run --target native --release cmd/workbench -- serve 8080 fixtures/kernel/boundary.drawings.json
moon run --target native cmd/workbench -- build fixtures/habitat-a.json out-habitat
moon run --target native cmd/workbench -- build fixtures/tower-b.json out-tower
```

## 切换范围

当前版本暂时没有旧版的画布拖拽与通用面边拾取、完整特征树、AI 工作台、力分析、参考文件转换工具和 Node 适配器。原有工作台日志仍需旧版读取。旧版实现和相应测试保存在 [c108707](https://github.com/vectie/moonmold/tree/c108707) 的 Git 历史中。

原生几何、装配、配置、运动、工程图和 MoonFlow 命令仍然可用。部分内核能力还没有工作台控件。

```sh
moon run --target native cmd/native_cad -- exchange fixtures/kernel/weighted-pad.scene.json out-crown
moon run --target native cmd/moonflow_adapter -- capability
```

详见[原生场景](docs/NATIVE_SCENE.md)、[建模编译器](docs/project/DESIGN_COMPILER.md)、[边界表示内核](docs/project/BREP_KERNEL.md)和[自由曲面验收记录](docs/project/FREEFORM_TO_DELIVERY.md)。历史文档中的界面和测试结果对应当时的版本。投影、仿真和制造候选均为派生结果，不能替代工程几何或授权制造。
