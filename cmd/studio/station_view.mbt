///|
fn Command::caption(c : Command, s : Studio) -> String {
  match c {
    Replicate => s.l("Pattern", "阵列")
    Construct => s.l("Work plane", "构造平面")
    Attach => s.l("Mate", "配合")
    Actuate => s.l("Joint input", "关节输入")
    Travel => s.l("Trace motion", "运动轨迹")
    Weight => s.l("Mass properties", "质量属性")
    Measure => s.l("Datum distance", "基准间距")
    Surface => s.l("Face probe", "面检查")
    Interference => s.l("Interference", "干涉")
    Tolerances => s.l("Tolerance stack", "公差叠加")
    Flange => s.l("Sheet metal", "钣金")
    Library => s.l("Stock library", "备料库")
    Member => s.l("Frame cuts", "框架切割")
    Plastic => s.l("Molded detail", "模塑特征")
    Drawings => s.l("Drawings", "工程图")
    Results => s.l("Saved checks", "已存检查")
    Components => s.l("Components", "组件")
    Surfaces => s.l("Surfaces", "曲面")
    SurveyModel => s.l("Whole model", "全模型")
    Routes => s.l("Profile tools", "截面工具")
    Solid => s.l("Sketch to solid", "草图生成实体")
    Drill => s.l("Hole", "孔")
    Rows => s.l("Hole pattern", "孔阵列")
    Hollow => s.l("Shell", "抽壳")
    RoundEdges => s.l("Edge treatment", "边处理")
    FaceChange => s.l("Edit face", "编辑面")
  }
}

///|
fn Station::fields(
  a : Station,
  s : Studio,
) -> (Array[Array[String]], Array[String]) {
  fn l(en : String, zh : String) {
    s.l(en, zh)
  }
  let diameter = l("Diameter", "直径")
  let pitch = l("Pitch", "螺距")
  let groove = l("Groove", "牙深")
  let plain = l("Plain", "直孔")
  let rh = l("Round thread RH", "右旋圆牙")
  let lh = l("Round thread LH", "左旋圆牙")
  match a.op {
    Replicate =>
      (
        [
          [
            l("Grid", "矩形"),
            l("Polar", "环形"),
            l("Mirror", "镜像"),
            l("Along path", "沿路径"),
            l("Translate", "平移"),
            l("Follow tangent", "沿切线"),
          ],
          [
            l("New body", "新实体"),
            l("Join", "合并"),
            l("Cut", "切除"),
            l("Common", "相交"),
          ],
        ],
        [
          l("Source part", "来源零件"),
          l("Step · 0 body", "起始特征 · 0 实体"),
          l("Steps", "特征数"),
          l("Copies", "数量"),
          l("Rows", "行数"),
          l("Pitch / °", "间距 / °"),
          l("Y pitch", "行距"),
          l("Plane / path", "平面 / 路径"),
        ],
      )
    Construct =>
      (
        [
          [
            l("Local frame", "局部坐标系"),
            l("Offset datum", "偏移基准"),
            l("Midplane", "中间平面"),
            l("Tilt plane", "倾斜平面"),
            l("Three points", "三点定面"),
            l("Two point axis", "两点定轴"),
            l("Round axis", "回转轴线"),
            l("Planes to axis", "两面交轴"),
            l("Tangent", "相切平面"),
            l("Point on edge", "边上点"),
            l("Three planes", "三面交点"),
            l("Edge × plane", "边面交点"),
          ],
        ],
        [
          "X",
          "Y",
          "Z",
          l("Angle °", "角度"),
          l("Edge 0–1", "边参数"),
          l("Sketch · 0 new", "草图 · 0 新建"),
        ],
      )
    Components =>
      (
        [
          [
            l("Share", "共享实例"),
            l("Copy", "独立副本"),
            l("Fastener", "紧固件"),
            l("Break link", "断开关联"),
            l("Replace", "替换定义"),
            l("Place", "调整位置"),
            l("Nest module", "嵌套模块"),
            l("Use size", "指定规格"),
          ],
        ],
        [
          if a.choices[0] == 6 {
            l("Module", "模块")
          } else {
            l("Source", "来源零件")
          },
          if a.choices[0] == 6 {
            l("Parent / 0", "父模块 / 0")
          } else if a.choices[0] < 3 {
            l("Module / 0", "模块或 0")
          } else {
            l("Copy", "实例编号")
          },
          if a.choices[0] == 7 {
            l("Size #", "规格编号")
          } else {
            "X"
          },
          "Y",
          "Z",
          if a.choices[0] == 6 {
            "Z °"
          } else {
            l("Diameter", "直径")
          },
          l("Length", "长度"),
        ],
      )
    Surfaces => {
      let options = [
        [
          l("Surface loft", "曲面放样"),
          l("Fill boundary", "边界填充"),
          l("Blend", "过渡曲面"),
          l("Stitch shell", "缝合壳体"),
          l("Open loft", "开放放样"),
          l("Open fill", "开放填充"),
          l("Trim UV", "参数修剪"),
          l("Split sheet", "分割曲面"),
          l("Move poles", "移动控制点"),
          l("Match edge", "匹配边界"),
          l("Unstitch", "拆分壳体"),
          l("Thicken", "加厚"),
        ],
      ]
      if a.choices[0] == 2 || a.choices[0] == 9 {
        options.push(["G0", "G1", "G2"])
      }
      let k = a.choices[0]
      let sheet = l("Sheet #", "曲面编号")
      if k >= 6 {
        return (
          options,
          match k {
            6 => [sheet, "U min", "U max", "V min", "V max"]
            7 => [sheet, "U"]
            8 =>
              [
                sheet,
                l("First pole", "首个控制点"),
                l("Count", "数量"),
                "",
                "",
                "ΔX",
                "ΔY",
                "ΔZ",
              ]
            9 =>
              [
                sheet,
                l("Reference #", "参考曲面"),
                "1–4 U− U+ V− V+ ",
                l("Ref. edge", "参考边"),
              ]
            10 => [l("Stitch step", "缝合特征")]
            _ => [sheet, "", l("Thickness", "厚度")]
          },
        )
      }
      (
        options,
        [
          l("First path", "起始路径"),
          l("Paths", "路径数"),
          l("Thickness", "厚度"),
          l("Extend", "延伸比例"),
          l("Pole", "控制点"),
          "ΔX",
          "ΔY",
          "ΔZ",
        ],
      )
    }
    Routes => {
      let k = a.choices[0]
      let options = [
        [
          l("Sweep", "扫掠"),
          l("Loft", "放样"),
          l("Grid cut", "网格切除"),
          l("Circular cut", "环形切除"),
          l("Path cut", "路径切除"),
        ],
      ]
      if k == 0 {
        options.push([
          l("Axis X", "X 方向"),
          l("Axis Y", "Y 方向"),
          l("Axis Z", "Z 方向"),
        ])
      }
      (
        options,
        [
          l("First sketch", "起始草图"),
          l("Region", "区域"),
          if k < 2 {
            l("Sections", "截面数")
          } else {
            l("Count", "数量")
          },
          if k == 1 {
            l("Guides / 0", "导轨或 0")
          } else {
            l("Path", "路径")
          },
          if k == 0 {
            l("Tolerance", "公差")
          } else if k == 1 {
            l("Height", "高度")
          } else {
            l("Depth", "深度")
          },
          if k == 2 {
            l("Pitch", "间距")
          } else {
            l("Angle °", "角度")
          },
          if k == 2 {
            l("Rows", "行数")
          } else {
            l("Seam shift", "接缝偏移")
          },
        ],
      )
    }
    Library =>
      (
        [
          [
            l("Channel", "槽形折弯"),
            l("Jog", "错位折弯"),
            l("Bead", "折弯加强筋"),
            l("Curved member", "弧形型材"),
            l("Joint plate", "连接板"),
            l("Path member", "路径型材"),
          ],
        ],
        match a.choices[0] {
          3 =>
            [
              l("Radius", "半径"),
              l("Width", "宽度"),
              l("Depth", "深度"),
              l("Wall", "壁厚"),
              l("Arc °", "圆心角"),
              l("Trim A", "端部 A"),
              l("Trim B", "端部 B"),
            ]
          4 =>
            [
              l("Width", "宽度"),
              l("Height", "高度"),
              l("Thickness", "厚度"),
              l("Hole D", "孔径"),
            ]
          5 =>
            [
              l("Width", "宽度"),
              l("Depth", "深度"),
              l("Wall", "壁厚"),
              "",
              l("Segment", "线段序号"),
              l("Path sketch", "路径草图"),
            ]
          _ =>
            [
              l("Run", "主板长"),
              l("Leg", "折边长"),
              l("Width", "宽度"),
              l("Thickness", "厚度"),
              l("Bend °", "弯角"),
              l("Inside R", "内半径"),
              l("Relief", "避让槽"),
              l("K factor", "K 因子"),
            ]
        },
      )
    Flange =>
      (
        [
          [
            l("Plain", "直边"),
            l("Edge relief", "边缘开槽"),
            l("Trim corners", "切角"),
            l("Relief + trim", "开槽与切角"),
          ],
        ],
        [
          l("Leg A", "板段 A"),
          l("Leg B", "板段 B"),
          l("Width", "宽度"),
          l("Thickness", "厚度"),
          l("Bend °", "弯角（度）"),
          l("Inside R", "内半径"),
          l("K factor", "K 因子"),
        ],
      )
    Member =>
      (
        [],
        [
          l("Center", "中心长"),
          l("Width", "宽度"),
          l("Height", "高度"),
          l("Wall", "壁厚"),
          l("Start °", "起点（度）"),
          l("End °", "终点（度）"),
        ],
      )
    Plastic =>
      (
        [
          [
            l("Rib", "加强筋"),
            l("Boss", "凸台"),
            l("Clip", "卡扣"),
            l("Lip", "止口"),
            l("Groove", "环槽"),
          ],
        ],
        [
          l("Span", "跨距"),
          l("Height", "高度"),
          l("Wall", "壁厚"),
          "U",
          "V",
        ],
      )
    Weight => ([], [l("g/cm³", "克/立方厘米")])
    Drawings | Measure | Interference => ([], [])
    Results => ([], [l("Check", "检查编号")])
    SurveyModel =>
      (
        [
          ["+Z", "+X", "+Y", "-Z", "-X", "-Y"],
          [
            l("Wall", "壁厚"),
            l("Draft", "拔模"),
            l("Pull access", "脱模方向"),
            l("Curvature", "曲率"),
            l("Zebra", "斑马纹"),
            l("Section", "截面"),
            l("Closest pair", "最近零件对"),
            l("Parting edges", "分型边"),
          ],
        ],
        [
          match a.choices[1] {
            1 => l("Min angle °", "最小角度")
            3 => l("Max /mm", "最大 /mm")
            5 => l("Plane mm", "截面位置")
            _ => l("Min mm", "最小值 mm")
          },
          l("Per face", "每面采样"),
        ],
      )
    Surface | Tolerances =>
      (
        [["+Z", "+X", "+Y", "-Z", "-X", "-Y"]],
        if a.op == Surface {
          [l("Min wall", "最小壁厚"), l("Draft °", "最小拔模角")]
        } else {
          [l("Min gap", "最小间隙"), l("± mm", "公差 mm")]
        },
      )
    Attach =>
      (
        [
          [
            l("Rigid", "固定"),
            l("Revolute", "旋转"),
            l("Slider", "滑动"),
            l("Planar", "平面"),
            l("Spherical", "球面"),
          ],
          [l("Opposed", "反向"), l("Aligned", "同向")],
          [l("Driven", "驱动"), l("Free", "自由")],
        ],
        if a.choices[0] == 4 {
          [
            "Rx",
            "Ry",
            "Rz",
            l("Min", "下限"),
            l("Max", "上限"),
            l("Gap", "间隙"),
          ]
        } else {
          [
            "U / Z",
            "V",
            l("Turn °", "转角（度）"),
            l("Min", "下限"),
            l("Max", "上限"),
            l("Gap", "间隙"),
          ]
        },
      )
    Actuate =>
      (
        [
          [
            l("Drive · drag part", "驱动 · 拖动零件"),
            l("Release", "释放"),
            l("Couple", "耦合"),
            l("Remove", "移除"),
            l("Cam", "凸轮"),
            l("Gear", "齿轮"),
            l("Rack", "齿条"),
            l("Lead screw", "丝杠"),
          ],
        ],
        [
          l("Joint", "关节"),
          l("Axis", "轴"),
          if a.choices[0] >= 2 {
            l("Offset", "偏移")
          } else {
            l("Value", "数值")
          },
          l("Source", "源关节"),
          l("Source axis", "源轴"),
          match a.choices[0] {
            4 => l("Lift", "升程")
            6 => l("Pitch R", "节圆半径")
            7 => l("Lead", "导程")
            _ => l("Ratio", "倍率")
          },
        ],
      )
    Travel =>
      (
        [
          [
            l("Sample report", "采样报告"),
            l("Find first contact", "首次接触"),
            l("Allow touch", "允许贴合"),
          ],
        ],
        [
          l("Joint", "关节"),
          l("Axis", "轴"),
          l("End", "终止"),
          l("Intervals", "分段数"),
        ],
      )
    Solid =>
      (
        [
          [
            l("Extrude", "拉伸"),
            l("Symmetric", "对称"),
            l("Reverse", "反向"),
            l("Thin wall", "薄壁"),
            l("Draft", "拔模"),
            l("Revolve", "旋转"),
            l("To face", "到面"),
            l("Two depths", "双向拉伸"),
            l("Through all", "贯穿全部"),
            l("Face offset", "到面偏距"),
          ],
          [
            l("New part", "新零件"),
            l("Join", "合并"),
            l("Cut", "切除"),
            l("Common", "交集"),
          ],
        ],
        [
          l("Sketch", "草图"),
          l("Region", "区域"),
          if a.choices[0] == 5 {
            l("Angle °", "角度（度）")
          } else if a.choices[0] == 9 {
            l("Stop short", "距终止面")
          } else {
            l("Depth", "深度")
          },
          if a.choices[0] == 7 {
            l("Back depth", "反向深度")
          } else if a.choices[0] == 4 {
            l("Draft °", "拔模角（度）")
          } else {
            l("Wall", "壁厚")
          },
        ],
      )
    Drill => {
      let k = a.choices[0]
      (
        [
          [
            plain,
            l("Counterbore", "沉孔"),
            l("Countersink", "锥形沉孔"),
            rh,
            lh,
          ],
          ..if k == 0 {
            [[l("Custom", "自定义"), "M3", "M4", "M5", "M6", "M8"]]
          } else {
            []
          },
        ],
        [
          diameter,
          "U",
          "V",
          l("0 through", "0 贯通"),
          if k >= 3 {
            pitch
          } else {
            l("Entry D", "入口直径")
          },
          if k >= 3 {
            groove
          } else if k == 2 {
            l("Angle °", "角度（度）")
          } else {
            l("Seat", "沉孔深度")
          },
        ],
      )
    }
    Rows =>
      (
        [
          [
            l("Linear U", "沿 U 线性"),
            l("Linear V", "沿 V 线性"),
            l("Circular", "圆周"),
            l("Mirror U", "U 镜像"),
          ],
          [plain, rh, lh],
        ],
        [
          diameter,
          if a.choices[0] == 2 {
            l("Radius", "半径")
          } else {
            l("Spacing", "间距")
          },
          l("Count", "数量"),
          l("Offset", "偏移"),
          pitch,
          groove,
        ],
      )
    Hollow => ([], [l("Wall", "壁厚")])
    RoundEdges =>
      ([[l("Fillet", "圆角"), l("Chamfer", "倒角")]], [l("Size", "尺寸")])
    FaceChange =>
      (
        [
          [
            l("Offset", "偏移"),
            l("Move XYZ", "移动 XYZ"),
            diameter,
            l("Heal", "修补"),
            l("Match face", "匹配面"),
            l("Slice", "剖切"),
            l("Replace face", "替换面"),
          ],
        ],
        [l("Value / X", "数值 / X"), "Y", "Z"],
      )
  }
}

///|
fn Station::visible(a : Station, i : Int32) -> Bool {
  let k = a.choices[0]
  match a.op {
    Replicate =>
      match i {
        2 => a.values[1] != "0"
        3 => k < 2 || k == 3 || k == 5
        4 => k == 0
        5 => k < 2 || k == 4
        6 => k == 0 || k == 4
        _ => true
      }
    Construct => i != 4 || k == 9
    SurveyModel =>
      match a.choices[1] {
        2 => i == 1
        4 | 7 => false
        5 | 6 => i == 0
        _ => true
      }
    Components =>
      match k {
        0 | 1 => i < 5
        2 => i > 0
        3 => i == 1
        4 => i < 2
        6 => i < 6
        7 => i < 3
        _ => i >= 1 && i <= 4
      }
    Surfaces =>
      match k {
        0 => true
        1 => i != 1
        2 | 11 => i == 0 || i == 2
        5 | 10 => i == 0
        6 => i < 5
        8 => i < 3 || i > 4
        9 => i < 4
        _ => i < 2
      }
    Routes =>
      match k {
        0 => i < 6
        1 => true
        2 => i != 3
        3 => i != 3 && i != 6
        _ => i < 5
      }
    Attach => i == 5 || (k != 0 && (i == 0 || i >= 3 || k >= 3))
    Actuate => i == 0 || (k != 3 && (i < 3 || k >= 2))
    Travel => k == 0 || i != 3
    Solid =>
      i < 2 ||
      (i == 2 && k != 6 && k != 8) ||
      (i == 3 && (k == 3 || k == 4 || k == 7))
    Drill => i < 4 || k != 0
    Library => k != 5 || i != 3
    Rows => (i != 2 || k != 3) && (i < 4 || a.choices[1] != 0)
    FaceChange => k != 3 && (i == 0 || k == 1)
    _ => true
  }
}

///|
fn Station::panel(a : Station, s : Studio, p : Paint) -> Array[Button] raise {
  fn l(en : String, zh : String) {
    s.l(en, zh)
  }
  let w = p.canvas.width
  let h = p.canvas.height
  let x = w - RIGHT + 18
  let buttons = []
  p.rect(0, 0, w, h, 0xffffff)
  p.rect(0, 0, w, 51, 0x142937)
  p.text(18, 32, "MoonMold", 0xFFFFFF, strong=true, size=17)
  let assembly = a.op is (Attach | Actuate | Travel | Components)
  let checking = a.op.checking()
  let shop = a.op.shop()
  let group = if shop {
    4
  } else if a.op == Drawings {
    3
  } else if assembly {
    1
  } else if checking {
    2
  } else {
    0
  }
  for
    i, (label, op) in [
      (l("Model", "建模"), Command::Solid),
      (l("Assembly", "装配"), Attach),
      (l("Inspect", "检查"), Weight),
      (l("Drawings", "工程图"), Drawings),
      (l("Shop", "制造"), Flange),
    ] {
    control(
      p,
      buttons,
      LEFT + i * 94,
      10,
      88,
      label,
      OpenTool(op),
      primary=i == group,
      enabled=i == 0 || i == 4 || !s.design.parts.is_empty(),
    )
  }
  control(p, buttons, w - 125, 10, 108, l("Close", "关闭"), CommandAction(0))
  if a.board is Some(b) {
    b.paint(a, s, p, buttons)
    return buttons
  }
  if !s.show().parts.is_empty() || !s.show().grid.is_empty() {
    s.draw_model(p)
  } else if s.design.timeline.sketches().last() is Some(q) {
    let pad = Pad::new(s.design, 0, q, s.width, s.height)
    pad.plot(p, s)
  }
  for
    i, name in [
      l("Iso", "轴测"),
      l("Top", "俯视"),
      l("Front", "前视"),
      l("Right", "右视"),
      l("Fit", "适配"),
    ] {
    control(p, buttons, LEFT + 12 + 70 * i, 59, 65, name, View(i))
  }
  if !(a.op is (Flange | Member | Library)) {
    control(
      p,
      buttons,
      w - 223,
      59,
      203,
      l("Clear picks   ", "清空选择   ") + a.picks.length().to_string(),
      CommandAction(3),
    )
  }
  p.rect(0, TOP - 1, w, 1, RULE)
  let ops = if shop {
    [Command::Flange, Member, Plastic, Library]
  } else if assembly {
    [Attach, Actuate, Travel, Components]
  } else if checking {
    [Weight, Measure, Surface, Interference, Tolerances, Results, SurveyModel]
  } else {
    [
      Solid,
      Drill,
      Rows,
      Hollow,
      RoundEdges,
      FaceChange,
      Routes,
      Surfaces,
      Construct,
      Replicate,
    ]
  }
  p.text(17, TOP + 27, a.op.caption(s), SUB, strong=true, limit=160)
  for i, op in ops {
    control(
      p,
      buttons,
      13,
      TOP + 42 + 37 * i,
      162,
      op.caption(s),
      OpenTool(op),
      on=op == a.op,
      enabled=op
        is (Solid | Flange | Member | Library | Routes | Surfaces | Construct) ||
        !s.design.parts.is_empty(),
    )
  }
  if shop {
    p.text(
      16,
      TOP + 204,
      if a.editing is Some(i) {
        l("Edit   ", "编辑   ") + s.design.timeline.steps[i].label
      } else {
        l("New feature", "新建特征")
      },
      SUB,
      limit=158,
    )
    if a.op == Flange || (a.op == Library && a.choices[0] < 3) {
      control(
        p,
        buttons,
        13,
        TOP + 220,
        162,
        l("Unfold", "展开检查"),
        CommandAction(6),
        on=a.flat,
      )
      p.text(
        16,
        TOP + 270,
        if a.op == Flange {
          l("Open hem  180°", "开口卷边  180 度")
        } else {
          l("Review only", "仅供审查")
        },
        SUB,
        limit=160,
      )
    }
    if a.op != Plastic {
      control(
        p,
        buttons,
        13,
        TOP + 280,
        162,
        l("Save stock review", "保存备料审查"),
        CommandAction(7),
      )
    }
  }
  if a.op == Components {
    for i, item in s.show().parts {
      if TOP + 226 + i * 22 > h - FOOT - 10 {
        break
      }
      p.text(
        16,
        TOP + 226 + i * 22,
        (i + 1).to_string() + "   " + item.id,
        SUB,
        limit=160,
      )
    }
  } else if assembly {
    let mates = s.show().timeline.joints()
    p.text(
      18,
      TOP + 187,
      l("JOINTS    ", "关节    ") + mates.length().to_string(),
      SUB,
      strong=true,
      size=12,
    )
    for i, m in mates {
      if TOP + 213 + i * 27 > h - 50 {
        break
      }
      p.text(
        18,
        TOP + 213 + i * 27,
        (i + 1).to_string() +
        "   " +
        m.base.occurrence +
        " > " +
        m.follower.occurrence,
        INK,
        limit=154,
      )
    }
    if !a.samples.is_empty() {
      a.trace_view(s, p, x, h)
      control(
        p,
        buttons,
        x + 110,
        h - 199,
        98,
        if a.playing {
          l("Pause", "暂停")
        } else {
          l("Play", "播放")
        },
        CommandAction(80),
      )
    }
  }
  if a.op == Solid {
    let idx = a.index(0) catch { _ => -1 }
    if s.design.timeline.sketches().get(idx) is Some(q) {
      let cells = q.solve(s.design).cells() catch { _ => [] }
      p.text(18, TOP + 354, l("REGIONS", "区域"), SUB, strong=true, size=12)
      for i, cell in cells {
        if TOP + 380 + i * 24 > h - FOOT - 10 {
          break
        }
        p.text(
          18,
          TOP + 380 + i * 24,
          (i + 1).to_string() + "    " + distance_text(cell.area_mm2) + " mm²",
          INK,
          limit=159,
        )
      }
    }
  }
  if checking {
    p.text(
      17,
      TOP + 322,
      l("Saved   ", "已存   ") + s.design.findings.length().to_string(),
      INK,
    )
    control(
      p,
      buttons,
      14,
      TOP + 332,
      161,
      l("Save report", "保存报告"),
      CommandAction(5),
      enabled=!s.design.findings.is_empty() && s.draft is None,
    )
  }
  let (options, labels) = a.fields(s)
  let mut y = TOP + 15
  for i, values in options {
    control(
      p,
      buttons,
      x,
      y,
      208,
      values[a.choices[i]] + "   >",
      Cycle(i, values.length()),
      on=true,
    )
    y += 36
  }
  for i, label in labels {
    if !a.visible(i) {
      continue
    }
    p.text(x, y + 21, label, INK, limit=100)
    control(
      p,
      buttons,
      x + 101,
      y,
      107,
      a.values[i] + (if i == a.input && a.typing { "|" } else { "" }),
      SetValue(i),
      on=i == a.input,
    )
    y += 36
  }
  if checking {
    let selected = if s.draft is Some(d) && a.op != Results {
      d.findings.last()
    } else if a.op == Results {
      s.design.findings.get(a.index(0) catch { _ => -1 })
    } else {
      None
    }
    if selected is Some(f) {
      p.text(x, y + 24, f.label(s), ACCENT, strong=true)
      for i, (en, zh, value) in f.rows {
        p.text(x, y + 52 + 25 * i, l(en, zh), SUB, limit=90)
        p.text(x + 97, y + 52 + 25 * i, value, INK, limit=116)
      }
    }
  }
  if !checking && (s.draft is Some(_) || !a.samples.is_empty()) {
    p.text(x, h - 131, l("PREVIEW", "预览"), SUB, size=12, strong=true)
    p.text(x, h - 107, a.result, INK, strong=true, limit=208)
  }
  control(
    p,
    buttons,
    x,
    h - 86,
    99,
    if a.op == Results {
      l("Remove", "移除")
    } else if a.op == Flange {
      l("Fold", "折弯")
    } else {
      l("Preview", "预览")
    },
    CommandAction(1),
  )
  control(
    p,
    buttons,
    x + 108,
    h - 86,
    100,
    if a.op == Travel && a.choices[0] == 0 {
      l("Report", "报告")
    } else {
      l("Apply", "应用")
    },
    CommandAction(if a.op == Travel && a.choices[0] == 0 { 4 } else { 2 }),
    primary=true,
    enabled=(s.draft is Some(_) && !a.flat) || !a.samples.is_empty(),
  )
  let prompt = if !s.notice.is_empty() {
    s.notice
  } else if a.op == Travel && !a.samples.is_empty() {
    l(
      "Space to play or pause · Left / Right to step · Stops on sampled pair contact",
      "空格播放或暂停 · 左右键逐帧 · 选定零件采样接触时暂停",
    )
  } else if a.flat {
    l(
      "Development for review. Fold to preview the solid.", "展开仅供审查。折弯后预览成形实体。",
    )
  } else if s.draft is Some(_) {
    l(
      "Enter applies the preview. Esc cancels.", "回车应用预览，Esc 取消。",
    )
  } else if a.op == Flange {
    l(
      "Enter tangent lengths. Unfold for review or fold to apply.", "输入板段切线长度。展开仅供审查，折弯后可应用。",
    )
  } else if a.op == Construct {
    l(
      "Pick supports in order. Apply to sketch on this plane.", "依次点选支撑对象，应用后进入草图。",
    )
  } else if a.op == Library {
    l(
      "Choose stock and set its dimensions. Preview before applying.", "选择备料类型并输入尺寸，预览后应用。",
    )
  } else if a.op == Member {
    l(
      "Enter center length and end angles. Use zero wall for a solid bar.", "输入中心长和两端角度。实心型材的壁厚填 0。",
    )
  } else if checking {
    match a.op {
      SurveyModel =>
        l(
          "Orange needs review. Gray is unknown. Section moves with ↑ and ↓.",
          "橙色需复核，灰色未解析。上下键移动截面。",
        )
      Tolerances =>
        l(
          "Select ordered pairs of datums. Each pair contributes one tolerance.",
          "成对选择基准。每对计入一项公差。",
        )
      Interference =>
        l(
          "Pick one entity from each part.", "在两个零件上分别选择一个对象。",
        )
      Surface =>
        l(
          "Local sample only. Ray access excludes cutter size.", "仅检查局部采样。射线不包含刀具尺寸。",
        )
      Measure =>
        l(
          "Pick two entities. Distance is between datum origins.", "选择两个对象，测量基准原点间距。",
        )
      Results =>
        l(
          "Select a check by number. Save report includes all checks.", "按编号查看。保存报告包含全部检查。",
        )
      _ =>
        l(
          "Select a part. Verify the density before applying.", "选择零件，应用前核对材料密度。",
        )
    }
  } else if a.op == Attach {
    l(
      "Pick a base and a follower. Face normals define the joint axis.", "依次选择基座与从动件。面法向确定关节轴。",
    )
  } else if a.op == Travel && a.choices[0] > 0 {
    l(
      "Pick a pair or clear for joint parts. Apply saves the search in Results.",
      "选取两零件，清空则用配合双方。应用后可在检查结果中查看。",
    )
  } else if a.op == Travel {
    l(
      "Motion checks are sampled. Contact between samples is unknown.", "仅检查采样位置，采样点之间的接触未知。",
    )
  } else if a.op == Solid {
    l(
      "Choose a sketch and region. Select a limit for To face or Face offset.", "输入草图与区域编号。到面拉伸和到面偏距需选择终止面。",
    )
  } else if a.op == RoundEdges {
    l(
      "Select edges. Pick again to remove.", "选择一条或多条边，再次点选可移除。",
    )
  } else {
    l(
      "Select a face. Type a dimension and press Enter to preview.", "选择面。输入尺寸，按回车预览。",
    )
  }
  p.rect(0, h - FOOT, w, FOOT, if s.problem { 0xFAE9DF } else { 0xE3ECF1 })
  p.text(18, h - 12, prompt, INK, limit=w - 32)
  flush(p.ctx)
  buttons
}

///|
fn Station::trace_view(
  a : Station,
  s : Studio,
  p : Paint,
  x : Int32,
  h : Int32,
) -> Unit {
  let basis = s.camera.basis()
  let mut last : Vec? = None
  let mut min_gap = a.samples[0].distance.gap_mm
  for sample in a.samples {
    min_gap = min_gap.min(sample.distance.gap_mm)
    let q = basis.project(sample.marker)
    if q.x < 4 ||
      q.y < 4 ||
      q.x >= s.width.to_double() - 4 ||
      q.y >= s.height.to_double() - 4 {
      last = None
      continue
    }
    let color = match sample.distance.contact {
      Separated => ACCENT
      Touching => 0xAF7800
      Interference => 0xB83C36
    }
    if last is Some(b) {
      p.line(
        LEFT + b.x.to_int(),
        TOP + b.y.to_int(),
        LEFT + q.x.to_int(),
        TOP + q.y.to_int(),
        color,
        thickness=2,
      )
    }
    p.rect(LEFT + q.x.to_int() - 3, TOP + q.y.to_int() - 3, 7, 7, color, r=3)
    last = Some(q)
  }
  p.text(
    x,
    h - 188,
    s.l("Sampled gap", "采样间隙"),
    SUB,
    size=12,
    strong=true,
  )
  p.text(x, h - 166, distance_text(min_gap) + " mm", INK)
}
