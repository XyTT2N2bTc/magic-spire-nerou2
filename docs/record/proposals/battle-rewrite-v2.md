# 战斗界面第二版方案：信息减量、左侧大立绘、坞打散、统一详情入口、环形行动树

状态：**未落地**（规划者契约：方案、切片、Gherkin、验收流程与依赖草案；不代表当前界面契约）。
日期：2026-12-10。标记：`needs-human-review`（新增 `ui/battle/` 模块与依赖边；人看过第一版后判定「问题没有解决」，
本方案改动面大，且有第 9 节待裁项未定）。
域：`spire-godot/ui/` 战斗页表现层（`ui/main.gd` 战斗相关节、`ui/battle/`、`ui/shell/`、`ui/mana_flask.gd`、
`ui/quick_release_bar.gd`、`ui/keyboard_input.gd`、`ui/drag_targets.gd`、`ui/touch_input.gd`）。
现行界面契约仍以 `docs/spec/release-interface.md`、`docs/spec/response-pipeline.md`、`docs/spec/battle-ui-dependencies.md` 为准；
每个切片落地时由实现者同批改写第 8.3 节点名的契约段落。

路径约定：不带 `spire-godot/` 前缀的 `ui/`、`tests/`、`tools/`、`core/`、`data/` 路径均相对 `spire-godot/`。
示意图在 [battle-rewrite-v2/](battle-rewrite-v2/) 目录（第 10 节）。

## 0. 依据与范围

- 人的要求（2026-12-10）：第一版落地后「问题没有解决，信息没有减少」。本版要求：
  1. 左侧立绘放大；
  2. 左下坞的能力打散，放到各处；
  3. 活用悬停（桌面）与点按（移动端）显示信息；
  4. 行动改为圆形图标。点击后图标移到战斗区中央，展开两圈环形树：里圈是「类」，外圈是具体行动，连线样式按参考图（中心圆连到里圈节点，里圈节点再连到外圈节点，直线，空心圆；有的里圈节点没有子节点）；
  5. 移动与两级展开分段动画，速度要快，用人工动态模糊保持可见；
  6. 点具体节点后：不做动画，战场加滤镜，隐藏树；选中节点瞬移到不挡视野但显眼的位置供选目标；菜单键回到原位；选目标后回到常态。
- 仍然有效的早先要求：处理排布过密；改善手感；安卓兼容；按现有接口重写战斗内——规则内核、`data/`、存档、指令路由不改，
  只消费现有查询与提交入口（`ui/command_router.gd::emit`、`ui/target_queries.gd`、`ui/main.gd::_submit`）。
- 第一版方案 `docs/record/proposals/battle-rewrite.md` 已落地区划令牌、身体折叠与详情层、行动菜单、手牌扇形；
  其中「舞台、顶栏与坞」一片未实现，由本方案取代。第一版的待人裁定第 1、2 项（行动快捷键、宽屏 expand）仍待裁，本方案不依赖它们。
- 不在授权内（列入第 9 节或第 6 节假设）：改 `core/`、`content/`、`data/` 语义；新运行时依赖；存档或设置文件新键；
  玩家可见文案的意思；数值与玩法。

## 1. 目标与非目标

目标（按优先级）：

1. **常驻信息可量化地减少**：第 2 节口径下，常驻文字字数降到改前的 40% 以下，常驻控件数降到 60% 以下，界面框面积占比降到 15% 以下。
2. **行动入口一处、两圈可见**：全部行动从一个圆形行动键展开；选行动与选目标分两步，选目标期间战场只突出合法目标。
3. **信息一个入口**：悬停（桌面）与点按或长按（触屏）都只经 `ui/main.gd::_show_term` 显示详情，不再混用原生 `tooltip_text`。
4. **安卓可用**：所有可点控件命中区不小于令牌 `hit`；动画在 gl_compatibility 渲染器下不依赖着色器。

非目标：

- 不改规则判定、候选资格、费用、数值、随机与存档；不新增 `GameView` 字段。
- 不切换 `stretch/aspect`（保持 1600×900＋`keep`）；宽屏仍是第一版待裁项。
- 不改手牌卡面内容（卡名、费用、正文照旧）。手牌卡面字数单列为参考口径，不计入减量目标；是否压缩卡面列为待裁第 13 项。
- 不改非战斗页（地图、事件、商店、宝箱、监狱检视）的布局；整备、休息、监狱探索三个相位与战斗共用行动键与坞元素。

## 2. 信息清点与减量口径

### 2.1 视口与画布

`project.godot` 为 `viewport 1600×900`、`stretch/mode=canvas_items`、`aspect=keep`，所以三种视口的**逻辑内容完全相同**，差别只在缩放与令牌：

| 视口 | 缩放 | 留边 | 令牌（`ui/battle/battle_metrics.gd::tokens`） | 常驻文字 14 逻辑像素的物理高 |
| --- | --- | --- | --- | --- |
| 1920×1080（桌面约 92 ppi） | 1.20 | 无 | 桌面：`hit` 56、`font_min` 14、`bar_h` 60 | 16.8 px |
| 1280×720（桌面） | 0.80 | 无 | 桌面（按屏幕物理高换算，同上） | 11.2 px |
| 2400×1080（手机约 405 ppi） | 1.20 | 左右各 240 | 粗粒度：`hit` 102、`font_min` 24、`bar_h` 96 | — |

结论：1280×720 与 1920×1080 的常驻项清单逐项相同，1280×720 下每项的物理尺寸只有 1920×1080 的三分之二，所以 1280×720 下「密」的感受最强；
减量只能靠减少项数与字数，不能靠视口。下表按桌面令牌清点，粗粒度只改尺寸不改项数。

### 2.2 常驻项清点（改前，基线 `5c0f79f`）

「常驻」定义：战斗相位，空闲态（无选中牌、无拖动、行动菜单收起、详情层与抽屉关闭、无悬停、敌方行动演出结束、无对白气泡）。
基准局面：原角色、2 名敌人各 1 个意图与 1 个状态、手牌 5 张、遗物 3 个、我方状态 2 个、无捕缚、魔瓶可用、中文。
字数＝去掉空白后的字符数；下表为**读源码的静态估计**，切片一（第 7.2 节）实测后以实测为准。

| # | 信息项（节点名） | 来源函数 | 区划 | 字数／元素 | 去向 | 理由 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 层数 `HeaderFloor`「第2层」 | `ui/shell/header.gd::configure` | 顶栏左 | 3 | 保留常驻 | 定位信息，短 |
| 2 | 回合 `HeaderRound`「第3回合」 | 同上 | 顶栏左 | 4 | 保留常驻 | 同上 |
| 3 | 先后手 `HeaderOrder` | 同上 | 顶栏左 | 2 | 保留常驻 | 规则信息（后手红色） |
| 4 | 距墙 `WallPosition`「距墙2格」 | 同上 | 顶栏左 | 4 | 改为图标＋数字 | 墙图标＋「2」；全称进详情 |
| 5 | 警戒 `HeaderSecurity`「警戒度2级」 | 同上 | 顶栏左 | 5 | 改为图标＋数字 | 同上 |
| 6 | 教程书 `OpenTutorial` | 同上 | 顶栏中 | 3 | 并入菜单抽屉 | 低频入口（待裁 9） |
| 7 | 状态 `OpenStatus` | 同上 | 顶栏右 | 2 | 改为图标 | 名称进详情；过载时图标变红保留 |
| 8 | 道具 `OpenItems`「道具 1 / 5」 | 同上 | 顶栏右 | 5 | 改为图标＋数字 | 图标＋「1/5」 |
| 9 | 卡组 `OpenDeck`「卡组 15」 | 同上 | 顶栏右 | 4 | 改为图标＋数字 | 图标＋「15」 |
| 10 | 塔路 `OpenMap` | 同上 | 顶栏右 | 2 | 改为图标 | 名称进详情 |
| 11 | 菜单 `OpenMenu`「菜单 ≡」 | 同上 | 顶栏右 | 3 | 改为图标 | 存档失败时红色保留 |
| 12 | 遗物 `RelicShortcut_*` | `ui/main.gd::_relic_row` | 舞台左上 | 3 图标 | 保留常驻（移入顶栏中段） | 已是图标；详情走悬停／点按 |
| 13 | 问题与建议 `OpenFeedback` | `ui/main.gd::_feedback_entry` | 舞台右上 | 5 | 并入菜单抽屉 | 非战斗信息（待裁 9） |
| 14 | 立绘坞底框与立绘 `PortraitEntry` | `ui/shell/body_sidebar.gd::configure` | 左栏上 | 1 图 | 合并（见 15） | 与舞台人物是同一人物的第二幅图 |
| 15 | 舞台人物 `HeroArt`（`HERO_STAGE_RECT`） | `ui/main.gd::_battle_scene` | 舞台左 | 1 图 | 保留，放大进左栏 | 第 3 节；与 14 合并为一幅（待裁 8） |
| 16 | 四区角标 `BodyBadge_*`「手胸 1 · 1.5/4」 | `ui/shell/body_sidebar.gd::configure` | 左栏 | 4 个，约 24 字 | 改为图标＋数字 | 角标只留件数，严密度进详情（详情层页签仍显示） |
| 17 | 左栏资源框 `MainResourcePanel`：快感／魔力两行（标签＋条＋「35/100」） | `ui/main.gd::_build_resource_bar` | 左栏中 | 2 条，约 16 字 | 删除 | 与舞台 `HeroOverload`／`HeroMana` 重复，提示文本并入唯一一套 |
| 18 | 舞台资源条 `HeroOverload`／`HeroMana`（「35/100」） | `ui/main.gd::_sync_hero_stage_meters` | 舞台 | 2 条，12 字 | 保留常驻（移到立绘列底） | 唯一一套；数字只留当前值，上限进详情 |
| 19 | 施法率 `HeroCastingChance`「嘴部施法成功率 75%」 | 同上 | 舞台 | 10 | 改为悬停或点按显示 | 并入魔力条详情；火球叶节点详情也显示 |
| 20 | 我方状态 `StatusIcon_*` | `ui/main.gd::_status_strip` | 舞台人物旁 | 2 图标 | 保留常驻（立绘列左缘） | 已是图标＋层数 |
| 21 | 魔瓶 `ManaFlask`：图标、余额、存／取次数点阵、存入／取出按钮 | `ui/mana_flask.gd::build` | 左下坞 | 6 控件，约 13 字 | 改为图标＋数字 | 一个瓶形圆章＋余额；点按打开弹出面板（存入、取出、点阵照旧） |
| 22 | 能量 `EnergyMedallion`＋`EnergyValue` | `ui/main.gd::_build_resource_bar` | 左下坞 | 1 字 | 保留常驻（手牌左端） | 出牌即付能量 |
| 23 | 能力区 `OpenPowers`「能力区 · 2」 | 同上 | 左下坞 | 5 | 改为图标＋数字 | 移到立绘列状态条首位 |
| 24 | 抽牌堆 `DrawPileButton`「抽牌堆 12」 | 同上 | 左下坞 | 5 | 改为图标＋数字 | 手牌左端 |
| 25 | 弃牌堆 `DiscardPileButton`「弃牌堆 4」 | 同上 | 右下 | 4 | 改为图标＋数字 | 手牌右端 |
| 26 | 结束回合 `EndTurnButton` | 同上 | 右下 | 4 | 保留常驻 | 主操作 |
| 27 | 投降 `SurrenderButton` | 同上 | 右下 | 2 | 并入菜单抽屉 | 低频、误触风险（待裁 9） |
| 28 | 行动入口 `ActionMenuButton`「行动」 | `ui/main.gd::_build_action_rail` | 右下 | 2 | 改为圆形行动键 | 图标＋「行动」二字（主入口保留二字） |
| 29 | 敌名条 `EnemySelect_*`「◇ 绳缚师」 | `ui/main.gd::_sync_enemy_select` | 敌人脚下 | 2×约 4 字 | 改为悬停或点按显示 | 选中改为脚下选中环；名称进详情（待裁 12） |
| 30 | 敌人生命 `EnemyHp_*`＋`EnemyHpValue_*`「32 / 40」 | `ui/main.gd::_sync_enemy_stage` | 敌人脚下 | 2×5 字 | 保留常驻 | 规则信息 |
| 31 | 敌人意图 `IntentIcon_*`（含数字角标） | `ui/main.gd::_sync_enemy_intent_icons` | 敌人头顶 | 2 图标 | 保留常驻 | 已是图标＋数字 |
| 32 | 敌人状态 `StatusIcon_*` | `ui/main.gd::_status_strip` | 敌人脚下 | 2 图标 | 保留常驻 | 同上 |
| 33 | 即时记录末条图标 | `ui/battle_feed.gd` | 舞台右上 | 1 图标 | 保留常驻 | 日志入口 |
| 34 | 键盘角标 `KeyboardHint`（A、D、C、P、I、S、M、E 与手牌 1–5） | `ui/keyboard_input.gd::refresh_hints` | 各按钮 | 约 13 字（仅桌面） | 只保留手牌与结束回合 | 其余按键进该控件详情；单列口径 |

改前合计（静态估计，不含手牌卡面与第 34 项）：常驻文字约 160 字、常驻可交互控件约 44 个、界面框面积约 29%。
改后估计：常驻文字约 50 字、控件约 26 个、界面框面积约 10%。

### 2.3 可量化口径（headless 测量）

三个口径在既有 `display` 界面套件内由一个测试方法测量（切片一），只读场景树、不渲染，所以 headless 可跑：

| 口径 | 定义 | 测量方法 | 验收线 |
| --- | --- | --- | --- |
| 常驻文字字数 | 空闲态下战斗页可见的 `Label`／`Button`／`RichTextLabel` 文本去空白后的字符数之和 | 从 `layout` 递归，取 `is_visible_in_tree()` 为真者；排除 `ui/card_face.gd` 子树、`ui/battle_feed.gd` 子树、`TermExplanation`、抽屉、对白、`KeyboardHint` | 改后 ≤ 改前 × 0.40 |
| 常驻控件数 | 可见且 `mouse_filter=STOP` 的 `BaseButton`、`Range` 与 `TextureRect` 个数 | 同上遍历；排除手牌卡面 | 改后 ≤ 改前 × 0.60 |
| 界面框面积占比 | 可见且绘制内容的控件（带非空样式的 `Panel`／`PanelContainer`／`Button`、有文本的 `Label`、`ProgressBar`、有纹理的 `TextureRect`）全局矩形之并，占 1600×900 的比例 | 把矩形落到 8×8 逻辑像素网格（200×113 格）求并后计数；排除人物立绘、敌人立绘、手牌卡面、背景 | 改后 ≤ 15%，且 ≤ 改前 × 0.5 |
| 参考：手牌卡面字数 | 手牌 `CardFace` 内可见文本字数 | 同上，只取卡面子树 | 只报告，不设线 |
| 参考：键盘角标字数 | 第 34 项 | 同上，只取 `KeyboardHint` | 只报告，不设线 |

- 局面由 `tests/` 既有夹具构造（上节基准局面），分别以桌面令牌与粗粒度令牌各测一次；两次的字数与控件数必须相等（项数不随令牌变化），面积分别报告。
- 改前数字由切片一在基线上实测，写入 `docs/record/verification.md`；切片八在终版上实测并以上表验收线判定。中间切片只报告、不判线。

## 3. 区划 v2 与左侧大立绘

### 3.1 立绘尺寸与合并

- 立绘列 `portrait_column` 占左侧 400 宽、从顶栏下沿到画布底（桌面 400×840，粗粒度 400×804）。
  立绘区 `portrait_art` 是其上部（桌面 400×740，粗粒度 400×684），底部留给资源块与魔瓶。
- 原角色站立图宽高比 789:2208，在 400×740 中高度受限，显示约 264×740，是现立绘坞（约 148×413）的 1.8 倍、现舞台人物（约 118×331）的 2.2 倍。
- **推荐合并**（待裁 8）：立绘列显示的就是战场人物——`ui/shell/game_layout.gd::hero_portrait` 的实例移入立绘列，仍由 `ui/arena.gd::configure_hero` 按姿势、驷马缚专图与装备差分切换；
  删除立绘坞中第二幅 `EquipmentPortrait`。整幅人物同时是：详情层入口（点按打开浏览模式）、人物拖放目标（原 `hero` 接收器）、新拘束提示的承载处。
- 立绘列与其它区划：舞台只剩敌人（x 400—1600），树与选目标都在舞台内进行；详情层 `overlay` 改为只覆盖舞台（x 400—W），立绘列不被遮住，详情层不再放第二幅大图；
  手牌带在立绘列右侧，与立绘列不重叠；悬停放大的手牌在最上层，可以越过立绘列右缘。

### 3.2 区划表（逻辑画布 1600×900；桌面令牌／粗粒度令牌）

| 区划键 | 桌面（`hit` 56） | 粗粒度（`hit` 102） | 内容 |
| --- | --- | --- | --- |
| `top_bar` | (0, 0, 1600, 60) | (0, 0, 1600, 96) | 层数、回合、先后手、警戒、距墙；遗物行；五个导航图标 |
| `portrait_column` | (0, 60, 400, 840) | (0, 96, 400, 804) | 立绘、四区角标、状态条、资源块、魔瓶 |
| `portrait_art` | (0, 60, 400, 740) | (0, 96, 400, 684) | 战场人物 |
| `region_chips` | x=340，中心 y 按立绘高的 0.14／0.34／0.52／0.74 | x=292，同比例 | 头颈、手胸、性器、臀腿四个圆章，贴在立绘右缘对应身体高度 |
| `status_strip` | (4, 68, 56, 700) | (6, 104, 102, 640) | 能力区圆章在首位，其后我方状态；超出时纵向滚动 |
| `vitals` | (8, 808, 320, 84) | (6, 792, 280, 102) | 快感、魔力、捕缚三条；整块是一个信息件 |
| `flask` | (336, 822, 56, 56) | (292, 792, 102, 102) | 魔瓶圆章 |
| `stage` | (400, 60, 1200, 570) | (400, 96, 1200, 534) | 敌人、敌方行动标题、即时记录 |
| `overlay` | 同 `stage` | 同 `stage` | 身体详情层 |
| `hand_band` | (512, 630, 868, 270) | 同左 | 十张牌时每张露出不少于半张（卡宽 157.5，需带宽 ≥ 866） |
| `energy` | (407, 650, 96, 96) | (404, 669, 102, 102) | 能量圆章（手牌左端） |
| `draw_pile` | (427, 770, 56, 56) | (404, 783, 102, 102) | 抽牌堆圆章 |
| `action_orb` | (1392, 646, 70, 70) | (1384, 636, 102, 102) | 圆形行动键原位（手牌右端上） |
| `discard_pile` | (1482, 653, 56, 56) | (1498, 636, 102, 102) | 弃牌堆圆章 |
| `end_turn` | (1392, 744, 200, 84) | (1384, 750, 216, 102) | 结束回合 |
| `tree_bounds` | 同 `stage` | (400, 96, 1200, 804) | 行动树可占范围 |
| `tree_center` | (1000, 345) | (1000, 498) | 树中心 |
| `tree_radii` | 里圈 120，外圈 230 | 里圈 153，外圈 306 | 第 5.3 节 |
| `park` | 中心 (444, 240) | 中心 (475, 260) | 选中节点停放处（待裁 4） |

三视口对照：1920×1080 与 1280×720 用桌面列（物理坐标＝逻辑坐标 × 1.20 或 × 0.80）；2400×1080 用粗粒度列，物理坐标＝逻辑坐标 × 1.20＋左侧 240。
粗粒度时树向下越过手牌带上沿（树层在手牌之上，见第 6.1 节），其它组合与桌面相同，不另建第二套界面。

## 4. 左下坞打散与统一详情入口

### 4.1 各元素去向（待裁 7）

| 元素 | 新位置 | 理由 | 常态显示 | 详情（悬停／点按或长按） |
| --- | --- | --- | --- | --- |
| 能量 `EnergyMedallion` | 手牌左端 `energy` | 出牌付能量，视线从牌到费用最短 | 圆章＋当前值 | 上限、每回合恢复规则（原 `tooltip_text` 文案） |
| 抽牌堆 `DrawPileButton` | 手牌左端 `draw_pile` | 牌从左侧抽入 | 图标＋张数 | 点按打开抽牌堆抽屉（操作件）；长按或悬停显示名称与快捷键 |
| 弃牌堆 `DiscardPileButton` | 手牌右端 `discard_pile` | 牌向右侧归堆 | 图标＋张数 | 同上 |
| 能力区 `OpenPowers` | 立绘列状态条首位 | 已打出的能力作用在人物身上，和状态同类 | 图标＋数量 | 点按打开能力区抽屉 |
| 魔瓶 `ManaFlask` | 立绘列 `flask`，紧挨魔力条 | 魔瓶存取的就是魔力 | 瓶形圆章＋余额 | 点按打开弹出面板：`FlaskDeposit`、`FlaskWithdraw`、次数点阵沿用 `ui/mana_flask.gd` 的控件与候选；点面板外只收起面板 |
| 快感／魔力／捕缚条 | 立绘列 `vitals` | 人物的资源贴着人物 | 图标＋条＋当前值 | 上限、临时魔力、施法成功率、捕缚说明 |
| 捕缚接收 | `vitals` 的捕缚行（`GuardBindTarget`）＋详情层捕缚行 `OverlayGuardBindTarget` | 删除 `SidebarGuardBindTarget` 后仍是两个接收入口，复用 `ui/main.gd::_guard_bind_drop_target` | — | — |
| 结束回合、投降 | 结束回合在手牌右端；投降移入菜单抽屉（待裁 9） | — | — | — |

### 4.2 一个详情入口

现状有两条显示详情的路：`ui/main.gd::_show_term`（状态、遗物、意图、卡牌词条）与 Godot 原生 `tooltip_text`（能量、牌堆、魔瓶、资源条等）。
触屏长按由 `ui/touch_input.gd::show_details` 合成 `mouse_entered`，再用 `tooltip_text` 兜底调用 `_show_term`。本方案收成一条：

- 战斗页常驻控件的详情只经 `ui/main.gd::_show_term(anchor, entry)`；不再给这些控件设 `tooltip_text`。
- 新增 `ui/battle/detail_hint.gd`（纯连线助手）`attach(control, entry_fn, kind)`：把 `mouse_entered`／`focus_entered` 接到 `_show_term`，
  `mouse_exited`／`focus_exited` 接到 `_hide_term`，并在控件上写元数据 `detail_kind`＝`info` 或 `action`。entry 由 `entry_fn` 在显示时现取，不缓存旧 View。
- **信息件**（`info`：能量、资源块、状态、意图、遗物、敌人生命、角标、不可用的树节点）：没有执行语义，**点按即显示详情**，桌面单击也一样（固定显示，点别处收起）。
- **操作件**（`action`：手牌、可用的树节点、牌堆、魔瓶、结束回合、导航图标）：点按执行；桌面悬停显示详情；触屏**长按 0.4 秒**显示详情（沿用 `ui/touch_input.gd::HOLD_SECONDS`），长按不执行。
- `_show_term` 现有守卫「手指按下且未长按时不显示」改为「……且锚点不是信息件」，这是触屏点按信息件得以显示的唯一改动；`ui/touch_input.gd` 不改。
- 与现有手势的关系：拖牌期间不显示信息件详情（拖动中的悬停只给落点高亮）；立绘坞停留 0.35 秒打开详情层的规则改为在立绘列的四区圆章上停留 0.35 秒，计时入口 `ui/main.gd::_dwell_body_overlay` 不变；
  手牌长按 0.4 秒说明、下滑翻面、轻点描述区展开都不变（卡面不走信息件规则）。
- 触屏点按时机的区分方式列为待裁 6，上面是推荐项。

## 5. 环形行动树

### 5.1 常态

- 圆形行动键 `ActionOrb`（沿用节点名 `ActionMenuButton`，测试与键位角标不改定位）在 `action_orb`（手牌右端上方）。
  图标取 `ui/battle/action_icons.gd::TEXTURES` 的 `menu`，下方保留「行动」二字。命中区为圆的外接正方形，不小于 `hit`。

### 5.2 类与叶的清点（依据现有候选）

| 里圈类 | 外圈叶（节点名） | 候选来源 | 选中后 |
| --- | --- | --- | --- |
| 攻击（原角色） | 肘击 `BasicAttack_strike`、近身短打 `BasicAttack_heavy`、腿部动作 `BasicAttack_kick` | `TargetQueries.facts(view,"attack")` 中 `kind=attack` 且类型为 strike／heavy／kick | 停放，选敌人 |
| 施法 | 原角色：火球术 `BasicAttack_fireball`（只有一叶，里圈节点即叶）；小魔女：手、嘴、心、腿四叶 `BasicAttack_witch_<部位>` | 同上，类型 fireball 或 `witch_action` | 停放，选敌人；探索相位的火球术进入详情层选装备（原 `ui/keyboard_input.gd::select_attack` 路径） |
| 姿态 | 相邻姿态 `Posture_<姿势>[_wall]`、向墙移动 `WallMove_toward` | `facts(view,"posture")` 中 `adjacent`；`facts(view,"wall_move")` 中 `direction=toward` | 自身目标，点按即提交（待裁 5） |
| 挣脱 | 头颈、手胸、性器、臀腿 `QuickRelease_<区域>` | `ui/quick_release_bar.gd::ORDER` 与其现有候选 | 停放该区域，再点牌（见 5.5） |
| 调息 | 深呼吸 `DeepBreath`（里圈节点即叶） | `facts(view,"pressure")` 中 `kind=calm` | 自身目标，点按即提交 |

- 叶的粒度：推荐**每个行动类型一叶**，多形态（肘击·连击、近身短打·连击、正义飞踢／横扫／站着踢／坐着踢／连续踢、魔女预备／释放）在停放节点两侧的切换箭头上切换（待裁 2）。
  形态切换零费用、不推进随机，只写 `attack_forms`；当前姿势不允许的形态不出现（沿用 `posture_available` 过滤）。
- 类为空（例如小魔女没有「攻击」）时不出现该里圈节点；类里的行动全都不可用时里圈节点仍出现并变暗，外圈叶逐个显示原因。
- 叶数上限（推荐粒度）：原角色战斗时外圈最多 3＋3＋4＝10 叶、里圈 5 个；小魔女外圈最多 4＋3＋4＝11 叶、里圈 4 个。
  姿态类最多 3 叶：坐姿时站起、躺下各一，再加贴墙站起（在墙边）或向墙移动（不在墙边）二者之一。按形态拆叶时外圈最多 14（原角色）／15（小魔女）。

### 5.3 布局（`ui/battle/radial_layout.gd`，纯函数）

`layout(center, categories, tokens, bounds) -> {inner, outer, links, center, overflow}`：

1. 各类权重＝`max(1, 叶数)`，按固定顺序（攻击、施法、姿态、挣脱、调息）顺时针分 360°，首类扇区中线朝正上（同参考图：上方的类先读到）。
2. 里圈节点在各扇区中线、半径 `r1`；外圈叶在本扇区内以步距 `min(扇区角 ÷ 叶数, 30°)`（粗粒度 26°）对称排开、半径 `r2`。
3. 不重叠约束：同圈相邻中心距 ≥ `hit + gap_m`。里圈不满足时先把权重向均分收拢，仍不满足则加大 `r1`；外圈同理加大 `r2`。
4. 整树外接圆超出 `tree_bounds` 时平移中心到界内；仍放不下时外圈改为两层交错（第二层半径 `r2 + 0.9·hit`），并返回 `overflow=true`。
   按当前清点，桌面外圈容量 22 格、粗粒度 16 格，均大于 15，交错层只作边界保护。
5. 连线是直线，从圆边到圆边（中心→里圈、里圈→其叶）；线宽桌面 3、粗粒度 5，金色。节点是空心圆，视觉直径 0.8·`hit`，命中区直径 `hit`。

### 5.4 展开流程与动画

推荐（待裁 1 的 A）：点行动键后自动三段，全部 ≤ 120 ms，总计约 280 ms。

| 段 | 内容 | 时长 | 缓动 |
| --- | --- | --- | --- |
| 一：移动 | 行动键从 `action_orb` 移到 `tree_center`；原位留空圈 | 100 ms | ease-out cubic |
| 二：里圈 | 里圈节点从中心沿径向飞到 `r1`，中心到里圈的连线随之伸长 | 90 ms | ease-out quad |
| 三：外圈 | 外圈叶从各自的里圈节点飞到 `r2`，里圈到叶的连线伸长 | 90 ms | ease-out quad |

- 每段结束时，本段节点才开始接收点击，避免飞行中误点；段间不等待。动画中再点行动键或按 Esc 立即收起；动画中按 Z／X／V／F 直接进入选目标态（第 5.5 节），跳过余下动画。
- 收起（Esc、返回键、点树外空白、再点行动键）不做动画：树当帧隐藏，行动键当帧回到原位。
- **人工动态模糊**（`ui/battle/motion_trail.gd`）：
  - 残影：每个运动节点带 3 个预建残影（同一图标纹理，透明度 0.35／0.20／0.10），位置按缓动函数在 t−8、t−16、t−24 ms 处解析求出，不依赖帧历史，帧率掉到 30 也有拖尾。
  - 拉伸：沿速度方向拉伸 `1 + 0.35·|v|/v_max`（垂直方向按面积守恒收缩），节点按速度方向旋转，内部图标反向旋转保持正立；到位时恢复。
  - 不用着色器：每节点的 `ShaderMaterial` 会打断 gl_compatibility 的画布批处理，屏幕纹理方向模糊每帧多一次后台缓冲拷贝，安卓中低端机填充率吃紧。
  - 开销上限：（1＋5＋11）个节点 ×（1＋3 残影）＝68 个画布项＋16 条 `Line2D`，展开时一次性建好放进节点池；动画用一个 `Tween` 驱动，空闲时无 `_process`。
  - 降低动态效果：沿用设置「减弱卡牌动效」（`ui/display_settings.gd::reduced_card_motion`）时，三段当帧到位、无残影无拉伸（设置项是否改名列为待裁 11）。

### 5.5 点叶之后：选目标态

- **无动画**：当帧隐藏树；行动键当帧回到 `action_orb`；选中的叶当帧出现在停放处 `park`（金色双圈，视觉直径＝`hit`）。
- **滤镜**（推荐，待裁 3 的 A）：舞台、立绘列、手牌带、坞元素与顶栏上加 55% 黑色半透明层；合法目标抬到滤镜之上并加青色描边；停放节点也在滤镜之上。
  合法目标与高亮沿用 `ui/drag_targets.gd::begin`／`highlight` 的事实与控件，滤镜只负责压暗与抬层，不重新判定目标。
- **停放处**（推荐，待裁 4 的 A）：立绘列右缘、胸口高度——桌面中心 (444, 240)，粗粒度 (475, 260)。理由：不在敌人与意图图标上；紧挨大立绘，读作「由人物发出」；
  三视口位置一致（1920×1080 物理 (533, 288)，1280×720 物理 (355, 192)，2400×1080 物理 (810, 312)）。
- 停放节点两侧：攻击与施法叶显示形态切换箭头（零费用，键盘 R 同效）；挣脱叶显示上一件／下一件箭头（沿用 `ui/quick_release_bar.gd::cycle`，键盘 ←／→ 同效）。
  停放节点本身是操作件：悬停或长按显示该行动的完整说明（原行动格说明文本）。
- 选目标的输入沿用现有选择通道，不新建第二条：
  - 攻击与施法叶 ＝ `ui/keyboard_input.gd::select_attack(type)`；点敌人经 `ui/keyboard_input.gd::mouse_target`，确认键经 `ui/keyboard_input.gd::confirm`，拖叶到敌人也可，最后都经 `command_router.emit` 提交。横扫等全体攻击点任一合法敌人即提交。
  - 挣脱叶 ＝ `ui/quick_release_bar.gd::select(ui, region, false)`（只选区域，不打开详情层）；滤镜下高亮能对该区当前装备使用的手牌，点牌经 `ui/command_routes.gd::assemble` 的既有挣脱改道提交。
  - 自身目标叶（深呼吸、姿态、向墙移动）点按即经 `command_router.emit` 提交，不进入选目标态（待裁 5）。
- **选目标之后**：提交成功即回到常态——滤镜撤去、停放节点消失、`keyboard_input.selection` 与挣脱选区被既有提交清理清空。
- **取消路径**（都只改显示态，快照不变）：

| 输入 | 效果 |
| --- | --- |
| Esc | `ui/keyboard_input.gd::cancel` 先清选择（既有首分支）→ 回到常态 |
| 安卓返回键 | `ui/main.gd::_notification` → `ui/main.gd::_dismiss_top_layer`，新层序中「选目标态」在「详情层」之后、「行动树」之前 → 回到常态 |
| 点空白（舞台上无按钮处） | 回到常态 |
| 再点停放节点 | 回到常态 |
| 点行动键（原位） | 取消选择并重新展开树（三段动画） |
| 点一张手牌 | 取消行动选择、改为选中该牌（既有 `select_card` 清理） |
| 开始拖牌、视图版本变化、打开抽屉或详情层 | 回到常态（版本变化由 `ui/keyboard_input.gd::_process` 既有清理触发） |

### 5.6 键盘

- Z／X／V／F（肘击、腿部动作、近身短打、火球术的当前绑定）：任何时候直接进入对应叶的选目标态，不展开树；行动类型不存在时无效。
  原「挣脱页展开时选区域」随挣脱页删除（待裁 10）。
- 树展开时：←／→ 在同一圈内按顺时针或逆时针移动焦点；↓ 从里圈进入该类第一个叶，↑ 回到里圈；Tab／Shift+Tab 按角度顺序遍历全部节点；Enter／Space 等同点按；Esc 收起。
  ←／→ 的优先级：树展开时归树；选目标态停放挣脱叶或详情层浏览时归 `ui/keyboard_input.gd::cycle_region`（与现状一致）。
- 选目标态：Tab／Shift+Tab 循环合法目标，Enter 确认，R 切形态（既有 `ui/keyboard_input.gd::flip` 对基础动作的切换收口到同一个形态写入函数）。
- 行动树本身仍无独立快捷键（新增键位属于设置文件新键，沿用第一版待裁第 1 项）。

## 6. 层级、状态与写入面

### 6.1 层级（自下而上；改写第一版第 4.1 节）

1. 背景 `MoonlitGallery`
2. 舞台（敌人、敌方行动标题）、立绘列（人物、角标、状态、资源块、魔瓶）、顶栏、手牌两端的坞元素
3. 手牌（静止）
4. 即时记录（不拦截输入）
5. 详情层 `overlay`（只覆盖舞台）
6. 战场滤镜（选目标态）；合法目标与停放节点抬到其上
7. 行动树层（展开态；全画布透明输入层，点空白收起；不压暗）
8. 悬停放大的手牌、拖牌幽灵
9. 详情气泡 `TermExplanation`
10. 抽屉与模态（仍按兄弟顺序置顶，不只靠 `z_index`）

详情层、行动树、选目标态三者互斥：打开其中一个时先收起另外两个。

### 6.2 状态字段与唯一写入函数（全部是显示态，不进 GameState、不入存档，`ui/main.gd::_reset_interface` 清零）

| 字段 | 含义 | 唯一写入 | 说明 |
| --- | --- | --- | --- |
| `ui/main.gd::action_menu_open` | 行动树开合 | `ui/main.gd::_set_action_menu`（复位例外 `_reset_interface`） | 沿用名与写入函数，语义从「面板展开」改为「树展开」 |
| `ui/battle/action_tree.gd::phase` | 动画段（`moving`／`inner`／`outer`／`open`） | `ui/battle/action_tree.gd::_advance` | 呈现者内部，不进任何节键 |
| `ui/keyboard_input.gd::selection` | 停放的攻击或施法 | `select_attack`／`clear`（既有） | 选目标态由它派生 |
| `ui/main.gd::quick_release_open`、`quick_release_region` | 停放的挣脱区域 | `ui/quick_release_bar.gd::toggle`（开关）、`ui/quick_release_bar.gd::select`（区域） | `ui/command_routes.gd::assemble` 读的 host 成员名不变；语义从「挣脱页」改为「挣脱选区」 |
| `ui/main.gd::attack_forms` | 各类型当前形态 | 新 `ui/main.gd::_cycle_attack_form` | 收口现有的两处写入（`_build_action_rail` 内右键切换与 `keyboard_input.flip`）；`_build_action_rail` 的形态回落仍在该函数内 |
| 滤镜与停放节点 | 选目标态的显示 | 只由 `ui/main.gd::_battle_filter_sync` 按派生条件（`selection` 为攻击，或挣脱选区非空）开合 | 不另存字段 |

### 6.3 与现有入口的关系

| 现有入口 | 处理 |
| --- | --- |
| `ui/main.gd::_dismiss_top_layer` | 保留为唯一收起入口；层序改为 抽屉／模态 → 详情层 → 选目标态 → 展开的行动树 |
| `ui/main.gd::_set_action_menu` | 保留；改为开合树并触发三段动画 |
| `ui/main.gd::_open_body_overlay`／`_close_body_overlay`／`_body_overlay_sync` | 保留；打开时先收起树与选目标态；`overlay` 区划改为只盖舞台 |
| `ui/main.gd::_build_action_rail` | 保留节构建器之名（`actions` 节），改为构建行动键与树的行数据交给 `ui/battle/action_tree.gd` |
| `ui/main.gd::_refresh_posture_section`、`_posture_controls`、`_wall_controls` | 保留 `posture` 节与例程名（`PRESENT_ADJACENCY` 与符号下限不降），改为产出「姿态」类的叶行交给树 |
| 手牌扇形 `ui/battle/hand_fan.gd::slots`、`ui/card_face.gd::_hover` | 不变；只改 `hand_band` 区划 |
| `ui/main.gd::_show_term` | 唯一详情入口；守卫按 `detail_kind` 放行信息件点按 |

## 7. 删除表、模块切分与依赖

### 7.1 删除表

| 第一版控件或函数 | 替代入口 |
| --- | --- |
| `ui/battle/action_menu.gd`（面板、行、格、页签几何与收起手势） | `ui/battle/action_tree.gd`＋`ui/battle/radial_layout.gd` |
| 面板 `BasicActionRail`、切页键 `ActionRailToggle` | 树的五个类（无页） |
| `ui/main.gd::_basic_action_tile` 及行动格三行文字（`_fit_action_line`、`_action_line`、`_attack_tile_labels`） | 树节点：图标＋能量角标＋锁形角标；说明走 `_show_term` |
| 右键切形态（行动格上） | 停放节点两侧箭头与 R 键，经 `_cycle_attack_form` |
| 挣脱页四格的格内文字（装备名、耐久、紧度） | 停放挣脱叶的详情（悬停／长按）与详情层 |
| 区划键 `action_panel`、`action_menu_button`、`side_dock` | `tree_bounds`／`tree_center`／`tree_radii`、`action_orb`、`portrait_column` |
| 立绘坞内第二幅 `EquipmentPortrait`（若待裁 8 选合并） | 立绘列的战场人物 |
| 左栏 `MainResourcePanel`、`MainOverload`、`MainMana`、`MainGuardBind`、`SidebarGuardBindTarget`、`ResourceToolsPanel`、`ResourceTurnDivider` | 立绘列 `vitals`（唯一一套）与捕缚两入口 |
| `HeroCastingChance` 文字 | 魔力条详情与施法叶详情 |
| 顶栏文字按钮、`OpenTutorial`、`OpenFeedback`、`SurrenderButton`（若待裁 9 选移入） | 顶栏图标（节点名不变）；菜单抽屉 `ui/main.gd::_menu_drawer` 内的教程、问题与建议、投降行（两次确认不变） |
| 敌名条文字（若待裁 12 选改） | 选中环＋详情 |
| 战斗页常驻控件上的 `tooltip_text` | `ui/battle/detail_hint.gd::attach` → `_show_term` |

### 7.2 切片

共同约定沿用第一版第 6.0 节（每片合入后可玩、同一区域只有一种实现、测试助手唯一适配点 `tests/ui_smoke.gd`、生成物只经生成器、判据表冲突按并集合并后跑 `-Suite architecture`）。
门禁在 `spire-godot/` 下执行；改 `docs/spec`／`docs/design` 的切片加跑 `tools/check-docs.ps1`。

```mermaid
flowchart LR
  S1[片一 测量口径] --> S8[片八 收尾与验收线]
  S2[片二 区划 v2] --> S4[片四 立绘列]
  S2 --> S5[片五 坞打散与顶栏]
  S2 --> S6[片六 环形行动树]
  S3[片三 详情入口] --> S4
  S3 --> S5
  S6 --> S7[片七 选目标态]
  S4 --> S8
  S5 --> S8
  S7 --> S8
```

片一、二、三互不相交可并行；片四、五、六文件面不相交（`ui/main.gd` 内函数不同）可并行；片七在片六之后（同改 `ui/keyboard_input.gd`）。

#### 片一：测量口径（只改测试，约 40 分钟）

- 域：`tests/display_ui_cases.gd` 新增一个测试方法 `battle_info_budget`（第 2.3 节口径；只报告不判线，改前数字写验证记录）。
- 依赖表：`tests/display_ui_cases.gd`；`tests/check_index.json` 只经 `tools/check-index.ps1 -Write`。
- 门禁：`& tools/check.ps1 -UIOnly -UISuite display`。

```gherkin
功能: 常驻信息测量
  场景: 基准局面（正例）
    假如 基准局面空闲态、桌面令牌
    那么 输出常驻文字字数、常驻控件数、界面框面积占比与两项参考口径
  场景: 令牌不改项数（边界）
    假如 同一局面换为粗粒度令牌
    那么 文字字数与控件数相等，面积可以不同
  场景: 排除项（最近反例）
    假如 悬停一张手牌使详情气泡出现
    那么 三个主口径与空闲态相同
```

#### 片二：区划 v2（行为不变，约 40 分钟）

- 域：`ui/battle/battle_metrics.gd::regions` 新增第 3.2 节各键（旧键保留到片八），粗粒度取值按 `tokens.coarse`。
- 依赖表：`ui/battle/battle_metrics.gd`；`tests/display_ui_cases.gd`（并入既有 `battle_metrics_geometry`）。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite display`。

```gherkin
功能: 区划 v2
  场景: 桌面（正例）
    那么 portrait_column、stage、hand_band、坞元素两两不重叠，均在 1600×900 内
  场景: 粗粒度（边界）
    假如 hit 为 102
    那么 坞元素命中区不小于 102，相邻间距不小于 gap_m，hand_band 宽不小于 866
  场景: 旧键（最近反例）
    那么 side_dock、action_panel、action_menu_button 取值与片二前相等
```

#### 片三：统一详情入口（约 60 分钟）

- 域：新增 `ui/battle/detail_hint.gd`；`ui/main.gd::_show_term` 守卫；迁移 `_status_control`、`_relic_row`、`_sync_enemy_intent_icons` 的悬停连线到 `attach`。
- 依赖表：`ui/battle/detail_hint.gd`（新增，只连信号与写元数据）、`ui/main.gd`（上列函数）、`tests/touch_ui_cases.gd`、`tests/display_ui_cases.gd`。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite touch,display,status,keyboard`。

```gherkin
功能: 信息件与操作件
  场景: 触屏点按状态图标（正例）
    当 手指轻点我方状态图标并松开
    那么 显示该状态详情，游戏快照不变
  场景: 触屏点按手牌（最近反例）
    当 手指轻点手牌
    那么 不显示信息件详情，按原规则选牌
  场景: 长按操作件（边界）
    当 手指在结束回合上按住 0.4 秒
    那么 显示详情，不结束回合
  场景: 拖动中
    当 拖牌经过敌人意图图标
    那么 不显示意图详情
```

#### 片四：立绘列（约 110 分钟；依赖片二、三）

- 域：`ui/shell/body_sidebar.gd`／`.tscn`（四区圆章贴立绘右缘、角标只留件数）、`ui/shell/game_layout.gd::hero_portrait` 的放置矩形、
  `ui/main.gd::_battle_scene`、`_sync_hero_stage_meters`、`_sync_stage_meter`、`_hero_casting_text`、`_place_enemy_row`、`_status_strip`（我方放立绘列左缘）、
  `ui/main.gd::_dwell_body_overlay` 的停留目标、`ui/battle/body_overlay.gd` 的 `detail_rect`／`card_rect`（不再放第二幅大图）。
- 依赖表：上列文件；`tests/body_layout_ui_cases.gd`、`tests/guard_ui_cases.gd`、`tests/hero_art_ui_cases.gd`、`tests/enemy_ui_cases.gd`、`tests/ui_smoke.gd`（`inspect_body`、`reveal_body`）；
  `docs/spec/release-interface.md`（第 8.3 节点名段落）、`docs/spec/battle-ui-dependencies.md`（区划与依赖边）。
- 不得：在界面重算外层或可触及；改 `ui/arena.gd::configure_hero` 的姿势与差分规则。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite body_layout,guard,hero_art,enemies,display,interface,touch,keyboard,equipment_complete,special_equipment`；`& tools/check-docs.ps1`。

```gherkin
功能: 左侧大立绘
  场景: 开局（正例）
    那么 战场人物位于 portrait_art 内，高度不小于 700（桌面），只存在一幅主角立绘
    并且 四区圆章贴立绘右缘，显示件数
  场景: 坐下与驷马缚（边界）
    当 提交坐下；或施加驷马缚
    那么 立绘列人物切换为坐姿或驷马缚专图，圆章位置不变
  场景: 拖牌到人物（正例）
    当 把自身目标牌拖到立绘列人物上松手
    那么 按原 hero 接收器提交一次
  场景: 点人物（最近反例）
    当 点按人物
    那么 打开详情层浏览模式，详情层不覆盖立绘列，快照不变
  场景: 资源只有一套
    那么 不存在 MainResourcePanel、MainOverload、MainMana、SidebarGuardBindTarget；存在捕缚时 vitals 捕缚行与详情层捕缚行都能接收拖牌
```

#### 片五：坞打散与顶栏（约 100 分钟；依赖片二、三）

- 域：`ui/main.gd::_build_resource_bar`、`_refresh_resource_section`、`_resource_presentation_key`、`_feedback_entry`、`_relic_row`（宿主移到顶栏中段）、`_menu_drawer`（教程、问题与建议、投降行）；
  `ui/mana_flask.gd::build`（圆章＋弹出面板，控件名保留）；`ui/shell/header.gd`／`.tscn`（图标导航，节点名保留）；`ui/keyboard_input.gd::refresh_hints`（角标只留手牌与结束回合）。
- 依赖表：上列文件；`tests/mana_flask_ui_cases.gd`、`tests/interface_ui_cases.gd`、`tests/keyboard_ui_cases.gd`、`tests/service_ui_cases.gd`（魔瓶断言）、`tests/display_ui_cases.gd`；`docs/design/input-controls.md`（键位角标与投降入口）。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite consumables,interface,keyboard,display,services,wall,items,status,pressure,card_power`；`& tools/check-docs.ps1`。

```gherkin
功能: 坞元素就近
  场景: 位置（正例）
    那么 EnergyMedallion 与 DrawPileButton 在 hand_band 左侧，DiscardPileButton 与 EndTurnButton 在右侧，OpenPowers 在 status_strip 首位
  场景: 魔瓶（正例）
    当 点魔瓶圆章，再点存入
    那么 余额与魔力条即时更新，次数点阵减一
  场景: 点面板外（最近反例）
    当 魔瓶面板打开时点舞台空白
    那么 只收起面板，不触发背后行动
  场景: 投降移入菜单（边界）
    当 打开菜单抽屉点投降两次
    那么 第一次只改为确认文案，第二次提交投降
```

#### 片六：环形行动树（约 150 分钟；依赖片二）

- 域：新增 `ui/battle/action_tree.gd`（呈现者：行动键、两圈节点、连线、三段动画、节点池、焦点导航）、`ui/battle/radial_layout.gd`（纯函数）、`ui/battle/motion_trail.gd`（残影与拉伸）；
  删除 `ui/battle/action_menu.gd`；`ui/main.gd::_build_action_rail`、`_set_action_menu`、`_action_presentation_key`、`_action_key_hit`、`_basic_action_tile` 及其文字助手、`_posture_controls`、`_wall_controls`、`_posture_layout`、`_posture_presentation_key`、`_posture_key_hit`、新 `_cycle_attack_form`；
  `ui/battle/action_icons.gd::TEXTURES`（类图标与魔女四部位）；`ui/quick_release_bar.gd::build`（改为产出挣脱叶行）；`ui/keyboard_input.gd::handle` 的行动键分支与树焦点导航。
- 依赖表：上列文件；`tests/basic_attack_ui_cases.gd`、`tests/keyboard_ui_cases.gd`、`tests/wall_ui_cases.gd`、`tests/action_copy_ui_cases.gd`、`tests/display_ui_cases.gd`、`tests/ui_smoke.gd`（`action_button`、`drag_control_to` 先经真实输入展开树）、`tests/architecture_cases.gd`（`ui/battle/` 方向判据纳入新文件）；
  `docs/spec/release-interface.md`、`docs/spec/response-pipeline.md`（节键表 `actions`／`posture`）、`docs/design/input-controls.md`。
- 不得：新增或删除候选；隐藏不可用的行动；让树开合改变快照；新增持久化键位。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite basic_attacks,action_copy,keyboard,display,interface,wall,status,pressure,touch,card_power,exploration,casting,guard,slip_motion,witch_character`；`& tools/check-docs.ps1`。

```gherkin
功能: 布局
  场景: 原角色最多叶（正例）
    假如 坐姿、不在墙边、原角色战斗
    那么 里圈 5 个、外圈 10 个节点，同圈中心距不小于 hit+gap_m，全在 tree_bounds 内
  场景: 粗粒度（边界）
    假如 hit 为 102，小魔女 11 叶
    那么 不重叠、不越界，overflow 为假
  场景: 交错保护（边界）
    假如 radial_layout 收到 16 叶的人工输入与桌面令牌
    那么 返回 overflow 为真且节点仍不重叠
  场景: 单叶类（正例）
    那么 原角色的施法与调息只有里圈节点，没有外圈叶

功能: 展开
  场景: 三段（正例）
    当 真实点击行动键
    那么 依次经过 moving、inner、outer 到 open，三段时长分别不超过 120 毫秒，快照不变
  场景: 飞行中点击（最近反例）
    当 第二段进行中点击尚未到位的外圈位置
    那么 不触发任何叶
  场景: 减弱动效（边界）
    假如 开启减弱卡牌动效
    那么 点击后当帧为 open，无残影节点可见
  场景: 收起
    当 按 Esc、点树外空白或再点行动键
    那么 树当帧隐藏，行动键回到 action_orb

功能: 不可用与键盘
  场景: 不可用叶
    假如 本回合已用近身短打
    当 触屏点按该叶
    那么 显示正式原因，不提交
  场景: 方向键导航
    当 树展开后按 ↓、→、Enter
    那么 焦点进入攻击类第一个叶、移到下一个叶并选中它
```

#### 片七：选目标态（约 110 分钟；依赖片六）

- 域：新增 `ui/battle/battle_filter.gd`（压暗层与抬层，只吃 `ui/main.gd` 交来的目标控件列表）；`ui/main.gd::_battle_filter_sync`（新）、`_dismiss_top_layer`、`_notification` 的返回键层序；
  `ui/keyboard_input.gd::select_attack`、`mouse_target`、`cancel`、`flip`（形态切换改调 `_cycle_attack_form`）；`ui/quick_release_bar.gd::select`、`toggle`；`ui/drag_targets.gd::highlight`（抬层标记）。
- 依赖表：上列文件；`tests/keyboard_ui_cases.gd`、`tests/target_sidebar_ui_cases.gd`、`tests/basic_attack_ui_cases.gd`、`tests/touch_ui_cases.gd`、`tests/display_ui_cases.gd`；`docs/spec/release-interface.md`、`docs/spec/battle-ui-dependencies.md`、`docs/design/input-controls.md`。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite keyboard,targeting,basic_attacks,touch,display,interface,exploration,casting,body_layout`；`& tools/check-docs.ps1`。

```gherkin
功能: 选目标态
  场景: 点肘击叶（正例）
    当 展开树后点肘击
    那么 同一帧内树隐藏、行动键在 action_orb、停放节点在 park、滤镜可见、合法敌人在滤镜上方并描边
    当 点敌人 2
    那么 经 command_router 对敌人 2 提交一次，回到常态
  场景: 自身目标（正例）
    当 点深呼吸叶
    那么 提交一次，不出现滤镜
  场景: 取消（最近反例）
    当 停放后依次试 Esc、返回键、点空白、再点停放节点
    那么 每次都回到常态，快照不变，不发指令
  场景: 切形态（边界）
    当 停放腿部动作后点右箭头
    那么 形态切换，费用与随机不变，停放与滤镜保留
  场景: 版本变化
    假如 停放期间视图版本变化
    那么 回到常态
  场景: 挣脱
    当 点挣脱的手胸叶，再点一张挣扎牌
    那么 对手胸当前装备提交一次，回到常态
```

#### 片八：收尾与验收线（约 60 分钟；依赖片一、四、五、七）

- 域：删除 `battle_metrics` 旧键；`docs/spec/battle-ui-dependencies.md` 收为索引；`docs/spec/release-interface.md` 被取代段落改写或删除；
  `tests/display_ui_cases.gd::battle_info_budget` 改为按第 2.3 节验收线判定。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite display,interface,body_layout,basic_attacks,keyboard,touch,guard,consumables`；`& tools/check-docs.ps1`；
  合入后 `& tools/check.ps1 -Suite recipe -TimeoutSeconds 1800`。

```gherkin
功能: 信息减量
  场景: 改后（正例）
    那么 常驻文字字数 ≤ 改前 × 0.40，常驻控件数 ≤ 改前 × 0.60，界面框面积 ≤ 15% 且 ≤ 改前 × 0.5
  场景: 规则信息仍可达（最近反例）
    当 逐个悬停或点按 2.2 节中「改为悬停或点按」的项
    那么 每项详情含原常驻文字的全部规则数字
```

完成定义（每片）：列出的门禁 `PASS`、`summary.json` 为 `status=passed` 且非 `source_changed`；每个 Gherkin 场景有断言，同一功能的正例、最近反例、边界在同一测试方法里；
清洁者报告写明域；加固按协调者选档完成或经批准跳过；第 8.3 节点名段落同批改写。未完成：任何门禁未跑或红、生成物手改、旧控件仍被调用、新控件绕过 `command_router`、
测试经隐藏控件 `pressed.emit()` 通过、树或选目标态开合改变快照。

加固输入域（供协调者选档后展开）：角色 {原角色, 小魔女}；相位 {battle, prepare, rest, prison}；姿势 {站, 坐, 躺, 墙边坐}；叶可用性 {全可用, 能量不足, 部位被缚, 次数用尽}；
令牌 {桌面, 粗粒度}；输入 {鼠标, 键盘, 触屏}；动效 {常规, 减弱}；敌人数 {1, 2, 3}；捕缚 {无, 有}；语言 {简体中文, English, 日本語}。

### 7.3 依赖边（`docs/spec/battle-ui-dependencies.md` 的待改条目；本方案不改该文件）

「已落地文件」表待改：

| 文件 | 改动 |
| --- | --- |
| `ui/battle/action_menu.gd` | 删除行（片六） |
| `ui/battle/action_tree.gd` | 新增：行动树呈现者；只调用 `ui/main.gd` 交来的 `on_leaf`、`on_inner`、`dismiss` 回调 |
| `ui/battle/radial_layout.gd` | 新增：纯静态布局函数 |
| `ui/battle/motion_trail.gd` | 新增：残影与拉伸，只绘制 |
| `ui/battle/battle_filter.gd` | 新增：压暗层与抬层 |
| `ui/battle/detail_hint.gd` | 新增：详情连线助手 |
| `ui/battle/battle_metrics.gd` | 区划键换为第 3.2 节 |

「允许的依赖边」新增：

| 从 | 到 | 说明 |
| --- | --- | --- |
| `ui/main.gd` | `ui/battle/action_tree.gd`、`ui/battle/battle_filter.gd`、`ui/battle/detail_hint.gd` | 节构建器调用呈现者（替换到 `ui/battle/action_menu.gd` 的边） |
| `ui/battle/action_tree.gd` | `ui/battle/radial_layout.gd`、`ui/battle/motion_trail.gd`、`ui/battle/action_icons.gd`、`ui/visual_theme.gd` | 布局、动画与图标 |
| `ui/shell/body_sidebar.gd`、`ui/shell/header.gd`、`ui/mana_flask.gd` | `ui/battle/detail_hint.gd` | 常驻控件挂详情 |
| `ui/battle/battle_filter.gd` | `ui/visual_theme.gd` | 配色 |

「禁止的边」新增：`ui/battle/radial_layout.gd` → 任何控件或 View（纯函数）；`ui/battle/action_tree.gd`、`ui/battle/battle_filter.gd`、`ui/battle/detail_hint.gd` → `ui/target_queries.gd`、`ui/command_router.gd`、core、data；
任何文件为战斗页常驻控件设 `tooltip_text`（判据：`tests/architecture_cases.gd` 方向判据加一条源文本检查，片三落地）。

「写入面」改写为第 6.2 节表；「Esc 与安卓返回键」层序改为第 6.3 节。

## 8. 验收流程与契约改写

### 8.1 验收流程（验收者，像人一样操作）

前置：独立 APPDATA；按锁协议启动窗口模式 Godot；不得用测试替身直接调函数。三种视口各走一遍：1920×1080、1280×720、2400×1080（2400×1080 另以触屏事件重走带 ★ 的步骤）。
每步截图 `<视口>-<步骤号>-<名称>.png`；结论逐视口逐步写通过、失败或未验证；桌面触屏模拟不得写成安卓真机验收。

1. 开局第一场战斗：截图确认立绘列大人物、敌人、手牌、能量、牌堆、行动键、结束回合同时可见，只有一幅主角立绘。
2. ★ 信息件：悬停（触屏轻点）能量、资源块、状态、意图、敌人生命，各出现详情；点别处收起；快照不变。
3. ★ 操作件：触屏在结束回合上按住 0.4 秒看到详情后松开，确认未结束回合。
4. ★ 行动树：点行动键，目视移动、里圈、外圈三段依次出现且有拖尾；数节点与连线，和第 5.2 节清点一致。
5. ★ 选目标：点肘击叶，确认无动画、滤镜出现、肘击停在立绘右缘、行动键已回原位；点敌人，核对能量与敌人生命变化后回到常态。
6. ★ 取消：再次进入选目标态，依次用 Esc（触屏用返回键）、点空白、再点停放节点取消，每次确认回到常态且无变化。
7. ★ 形态：停放腿部动作，点箭头切形态，确认费用显示变化而能量未扣。
8. ★ 自身目标：点深呼吸叶，确认直接提交、无滤镜。
9. ★ 挣脱：点挣脱的手胸叶，再点一张挣扎牌，确认对手胸装备生效。
10. ★ 魔瓶：点魔瓶圆章，存入、取出各一次，核对余额与魔力条；点面板外只收起面板。
11. ★ 身体：点人物打开详情层，确认详情层不遮立绘列；按 B 收起。
12. 减弱动效：开启「减弱卡牌动效」后点行动键，确认树当帧出现。
13. 结束回合：等待敌方行动展示完毕；若有新拘束，确认对应圆章提示点出现且详情层未自动打开。
14. 2400×1080：确认令牌为粗粒度（圆章与节点命中区 ≥ 96 逻辑像素），树不越出画布，两侧留边内无控件被裁切。

### 8.2 自动验收线

片八的 `battle_info_budget` 判第 2.3 节三条验收线；验收者在报告中引用该运行号，不另行目测计数。

### 8.3 契约改写清单

| 文件与段落 | 处理 | 切片 |
| --- | --- | --- |
| `docs/spec/release-interface.md`「场景结构」立绘坞与左栏三框几何 | 改为立绘列、坞元素与区划 v2 | 片四、片五 |
| 同上「界面状态」详情层打开方式（立绘入口、角标、停留 0.35 秒） | 改为点人物、四区圆章；停留目标改为圆章 | 片四 |
| 同上「身体入口、区域与详情卡」常态折叠与「立绘坞的立绘留在详情层左侧」 | 改为立绘列；详情层只盖舞台、不再放第二幅大图 | 片四 |
| 同上「耐久条与严密度显示」角标显示严密度 | 角标只留件数，严密度在页签、详情标题与角标详情 | 片四 |
| 同上「行动菜单（行动页／挣脱页）」整段 | 取代为行动键、环形树与选目标态 | 片六、片七 |
| 同上「捕缚条接收拖牌」左侧资源区捕缚整行 | 改为 `vitals` 捕缚行＋详情层捕缚行 | 片四 |
| 同上「快捷目标循环、详情联动与探索火球术」挣脱页四格 | 改为停放挣脱叶与箭头 | 片七 |
| 同上「输入域」行动键与挣脱页按键 | 改为第 5.6 节 | 片六、片七 |
| `docs/spec/response-pipeline.md` 节键表 `actions`、`posture`、`resources`、`body_bar` | 键内容随树与坞改写 | 片四、五、六 |
| `docs/spec/battle-ui-dependencies.md` | 第 7.3 节条目 | 片二至片八 |
| `docs/design/input-controls.md` 第 2、5 节 | 行动键、Z／X／V／F、长按与点按、角标 | 片三、五、六、七 |

## 9. 待人裁定

| # | 问题 | 选项 | 推荐与理由 | 影响 |
| --- | --- | --- | --- | --- |
| 1 | 里圈与外圈的出现方式 | A 点行动键后自动三段（移动→里圈→外圈）；B 移动→里圈，点类再出该类外圈；C 移动后里外圈同一段出现 | **A**：符合「移动和2级展开分别有过程」与参考图（两圈同时可见），选行动只要两次点按 | 片六 |
| 2 | 叶的粒度 | A 每个行动类型一叶，形态在停放节点切换；B 每个形态一叶 | **A**：外圈最多 11 叶（B 为 15），常驻节点少；去掉藏在右键里的切换，触屏也能切 | 片六、七 |
| 3 | 滤镜对象与效果 | A 全画面压暗 55%，合法目标与停放节点抬到上方并描边；B A＋桌面去饱和（屏幕纹理着色器，安卓退化为 A）；C 只描边不压暗 | **A**：无着色器、三端一致、对比足够 | 片七 |
| 4 | 选中节点停放位置 | A 立绘列右缘胸口高度；B 行动键原位正上方；C 舞台顶部中央 | **A**：不挡敌人与意图，挨着人物读作「由我发出」，三视口同位 | 片二、七 |
| 5 | 不需要选目标的叶 | A 自身目标叶（深呼吸、姿态、向墙移动）点按即提交；B 也进入停放态，再点人物确认 | **A**：没有可选的目标，多一步只增加操作；敌方目标即使只有一个仍要点目标，与原话流程一致 | 片六、七 |
| 6 | 触屏「看详情」与「执行」的区分 | A 信息件点按看详情，操作件点按执行、长按 0.4 秒看详情；B 所有件首次点按看详情、再点执行；C 一律长按看详情（现状） | **A**：沿用现有长按，不给每个操作加一步；信息件本来没有执行语义 | 片三 |
| 7 | 左下坞各元素去向 | A 第 4.1 节表（能量与抽牌堆在手牌左端、弃牌堆在右端、能力区进状态条、魔瓶贴魔力条）；B 全部放在手牌两端；C 保留左下坞，只改图标＋数字 | **A**：每项贴近语义对象，左下角腾给大立绘 | 片四、五 |
| 8 | 立绘合并 | A 左侧大立绘就是战场人物，删除第二幅；B 保留两幅（左侧大装备图＋舞台小人） | **A**：同一人物画两次是最大的重复信息；腾出舞台给敌人与行动树 | 片四 |
| 9 | 教程书、问题与建议、投降 | A 移入菜单抽屉；B 保留为顶栏或坞上图标 | **A**：低频，投降移走还减少误触；两次确认不变 | 片五 |
| 10 | Z／X／V／F 选挣脱区域的用法 | A 随挣脱页删除，区域经行动树挣脱类或详情层选择；B 保留：停放挣脱叶时 Z／X／V／F 切换区域 | **A**：键位只有一种意思；B 需要在选目标态里再分支 | 片六、七 |
| 11 | 「减弱卡牌动效」是否覆盖行动树 | A 覆盖，并把设置名改为「减弱动效」；B 覆盖但不改名；C 新增独立设置（新持久化键） | **A**：一个开关管全部动效；改名是玩家可见文案变化，须人裁 | 片六 |
| 12 | 敌名常驻条 | A 改为脚下选中环，名称进详情；B 保留名称条 | **A**：敌人有专属立绘可辨认；名称不是规则数字 | 片四 |
| 13 | 静止手牌是否压缩卡面 | A 不改（本方案非目标）；B 静止只露卡名、费用与插画，正文在悬停放大时显示 | **A**：卡面正文是出牌决策依据，扇形叠放已遮住大半；如仍觉得密再单独立片 | 后续 |

## 10. 示意图

逻辑画布 1600×900 绘制、按视口缩放；2400×1080 带左右留边与粗粒度令牌。树的节点位置由第 5.3 节算法按原角色最多叶的情形算出（坐姿、不在墙边：攻击 3 叶、施法单叶、姿态 3 叶、挣脱 4 叶、调息单叶）。

| 视口 | 常态 | 行动树展开态（含残影与连线） | 选目标态（滤镜与停放） |
| --- | --- | --- | --- |
| 1920×1080 | [常态](battle-rewrite-v2/1920x1080-idle.svg) | [展开](battle-rewrite-v2/1920x1080-open.svg) | [选目标](battle-rewrite-v2/1920x1080-target.svg) |
| 1280×720 | [常态](battle-rewrite-v2/1280x720-idle.svg) | [展开](battle-rewrite-v2/1280x720-open.svg) | [选目标](battle-rewrite-v2/1280x720-target.svg) |
| 2400×1080 | [常态](battle-rewrite-v2/2400x1080-idle.svg) | [展开](battle-rewrite-v2/2400x1080-open.svg) | [选目标](battle-rewrite-v2/2400x1080-target.svg) |

示意图只表达区划与树形，不是美术稿；文字标签是图注，不是界面文案。

## 11. 复杂度标记与假设（交协调者）

标记 `needs-human-review`：新增 `ui/battle/` 下五个文件与依赖边；手感（动画、滤镜、停放）无法只靠 Gherkin 覆盖；第 9 节有 13 个待裁项，其中 1、2、5、6、8 决定片六、七的接口。

假设（可能爆雷）：

- 第 2.2 节改前数字是静态估计；若片一实测的改前值远低于估计，验收线仍按比例判，不改比例。
- 把 `layout.hero_portrait` 移到立绘列不影响 `ui/arena.gd` 的姿势切换与驷马缚专图；若坐姿或躺姿图在 400 宽内过小，立绘列按姿势改用宽度受限的缩放，区划不变。
- 树层的全画布输入层不会吞掉拖牌（树展开时开始拖牌即收起树）；若 Godot 原生拖放在树层存在时取不到源控件，改为树展开时手牌不可拖。
- 残影解析位置与 `Tween` 时间同源，帧率下降时不闪烁；若安卓实机掉到 30 帧以下仍看不清，退化为只保留拉伸。
- `posture` 节保留例程名可以满足 `PRESENT_ADJACENCY` 与符号下限判据；若判据仍因形状变化变红，按 AGENTS「门禁口径未覆盖新的正确形态则改门禁」走审批，不迁就旧结构。
- `quick_release_open` 语义从「页」改为「选区」后，`ui/command_routes.gd::assemble` 的改道链行为不变；若有用例依赖「切页即清选区」，在片七内按选区语义修正测试。
