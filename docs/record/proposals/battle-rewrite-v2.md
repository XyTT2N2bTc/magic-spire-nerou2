# 战斗界面第二版方案：按人的草图改版——立绘列与人像并存、顶栏图标、行动树、快捷键与逐角色换色

状态：**未落地**（规划者契约：方案、切片、Gherkin、验收流程与依赖草案；不代表当前界面契约）。
日期：2026-12-10（同日按人的草图与逐条裁定修订）。标记：`needs-human-review`（新增 `ui/battle/` 模块与依赖边；键位文件读取规则变化属持久化迁移；
第 4.6 节快捷键是「需人确认的理解」；第 12 节仍有待裁项）。
域：`spire-godot/ui/` 战斗页表现层（`ui/main.gd` 战斗相关节、`ui/battle/`、`ui/shell/`、`ui/mana_flask.gd`、`ui/quick_release_bar.gd`、
`ui/keyboard_input.gd`、`ui/key_bindings.gd`、`ui/display_settings.gd`、`ui/visual_theme.gd`、`ui/drag_targets.gd`、`ui/touch_input.gd`）。
现行界面契约仍以 `docs/spec/release-interface.md`、`docs/spec/response-pipeline.md`、`docs/spec/battle-ui-dependencies.md` 为准；
每个切片落地时由实现者同批改写第 11.3 节点名的契约段落。

路径约定：不带 `spire-godot/` 前缀的 `ui/`、`tests/`、`tools/`、`core/`、`data/` 路径均相对 `spire-godot/`。
示意图在 [battle-rewrite-v2/](battle-rewrite-v2/) 目录（第 13 节）。

## 0. 依据与范围

- **版面以人画的草图为准**（2026-12-10 最新版）。草图读出的版面：左列满高立绘（右上角「+」，底部「快感」「捕缚」两行）；
  立绘列右侧是顶栏（左「生命＋护甲」，中右「道具」图标，右端「地图」「卡组」「设置」三个图标）；遗物一排在顶栏下方左侧；
  战斗区左「人像」、右「敌人」，二者下方各一排状态；能力球散布在人像周围；手牌带上方居中是施法成功率缎带框（只在选中法术卡时出现）；
  底部左侧能量圆章，其下魔力数值与魔瓶；手牌带左下内嵌抽牌堆、右下内嵌弃牌堆；右侧自上而下是行动菜单圆钮、结束回合、投降。
- **人的逐条裁定**（2026-12-10）已全部写进正文；第 12 节只保留仍未定的项。被裁定推翻的旧推荐（立绘合并为一幅、自动三段展开两圈、
  每个行动类型一叶并在停放处切形态、停放在立绘列右缘、触屏长按看详情、能量与牌堆贴手牌两端、投降进菜单）已从正文删除。
- 仍然有效的早先要求：处理排布过密；改善手感；安卓兼容；按现有接口重写战斗内——规则内核、`data/`、存档、指令路由不改，
  只消费现有查询与提交入口（`ui/command_router.gd::emit`、`ui/target_queries.gd`、`ui/main.gd::_submit`）。
- 第一版方案 `docs/record/proposals/battle-rewrite.md` 已落地区划令牌、身体折叠与详情层、行动菜单、手牌扇形；其中「舞台、顶栏与坞」一片未实现，由本方案取代。
- 人已批准的新增持久化面：行动树「一次展开两圈」设置键；快捷键键位（钉组与逐叶键位）；「减弱卡牌动效」改名「减弱动效」（玩家可见文案变化）。
  其余仍不在授权内：改 `core/`、`content/`、`data/` 语义；新运行时依赖；新增 `GameView` 字段；数值与玩法。

## 1. 目标与非目标

目标（按优先级）：

1. **常驻信息可量化地减少**：第 2 节口径下，常驻文字字数降到改前的 40% 以下，常驻控件数降到 60% 以下，界面框面积占比降到 15% 以下。
2. **版面与草图一致**：三视口区划（第 3 节）与草图的相对位置一致；示意图与草图并排对照。
3. **行动入口一处**：全部行动从一个圆钮展开；默认只展开里圈，点类再出外圈；不需要选目标的行动点叶即执行。
4. **信息一个入口**：桌面悬停与触屏单击都只经 `ui/main.gd::_show_term` 显示详情；触屏双击执行。
5. **辨识度**：界面整体调亮，每个角色一套从主题色派生的配色，关键文字对比度有数值下限（第 10 节）。
6. **安卓可用**：所有可点控件命中区不小于令牌 `hit`；动画在 gl_compatibility 渲染器下不依赖着色器。

非目标：

- 不改规则判定、候选资格、费用、数值、随机与存档；不新增 `GameView` 字段（因此「生命＋护甲」槽暂不显示内容，见第 12 节第 1 项）。
- 不切换 `stretch/aspect`；宽屏仍是第一版待裁项。
- 不改手牌卡面内容（卡名、费用、正文照旧）；是否压缩静止卡面见第 12 节第 7 项。
- 不改非战斗页（地图、事件、商店、宝箱、监狱检视）的布局；警戒度只在地图与监狱页显示（现有位置不动）。

## 2. 信息清点与减量口径

### 2.1 视口与画布

`project.godot` 为 `viewport 1600×900`、`stretch/mode=canvas_items`、`aspect=keep`，三种视口的逻辑内容相同，差别只在缩放与令牌：

| 视口 | 缩放 | 留边 | 令牌（`ui/battle/battle_metrics.gd::tokens`） |
| --- | --- | --- | --- |
| 1920×1080（桌面） | 1.20 | 无 | 桌面：`hit` 56、`font_min` 14、`gap_s` 4、`gap_m` 8 |
| 1280×720（桌面） | 0.80 | 无 | 桌面（同上） |
| 2400×1080（手机） | 1.20 | 左右各 240 | 粗粒度：`hit` 102、`font_min` 24、`gap_s` 6、`gap_m` 12 |

减量只能靠减少项数与字数，不能靠视口。下表按桌面令牌清点，粗粒度只改尺寸不改项数。

### 2.2 常驻项清点与去向（改前基线 `5c0f79f`）

「常驻」定义：战斗相位空闲态（无选中牌、无拖动、行动树收起、详情层与抽屉关闭、无悬停、敌方行动演出结束、无对白气泡）。
基准局面：原角色、2 名敌人各 1 个意图与 1 个状态、手牌 5 张、遗物 3 个、道具 1 个、能力 2 张、我方状态 2 个、无捕缚、距墙 2 格、中文。
字数＝去掉空白后的字符数；下表为读源码的静态估计，片一（第 9.2 节）实测后以实测为准。

| # | 信息项（节点名） | 来源函数 | 改前区划 | 改前字数／元素 | 去向（按裁定） | 改后字数／元素 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 层数 `HeaderFloor` | `ui/shell/header.gd::configure` | 顶栏左 | 3 | 战斗内隐藏（地图页照旧） | 0 |
| 2 | 回合 `HeaderRound` | 同上 | 顶栏左 | 4 | 并入结束回合键第二行「第n回合」 | 4（计在 26） |
| 3 | 先后手 `HeaderOrder` | 同上 | 顶栏左 | 2 | 战斗内隐藏 | 0 |
| 4 | 距墙 `WallPosition` | 同上 | 顶栏左 | 4 | 人像随距墙位移＋地面格标记；全文进人像详情（第 5.2 节） | 0（图形） |
| 5 | 警戒 `HeaderSecurity` | 同上 | 顶栏左 | 5 | 战斗内隐藏；只在地图与监狱页显示 | 0 |
| 6 | 教程书 `OpenTutorial` | 同上 | 顶栏中 | 3 | 进设置菜单 | 0 |
| 7 | 状态 `OpenStatus` | 同上 | 顶栏右 | 2 | 顶栏删除；角色状态抽屉入口见第 12 节第 5 项，S 键照旧 | 0 |
| 8 | 道具 `OpenItems` | 同上 | 顶栏右 | 5 | 顶栏直接显示道具图标（每件一个） | 1 图标 |
| 9 | 卡组 `OpenDeck` | 同上 | 顶栏右 | 4 | 矢量图标（张数进详情） | 1 图标 |
| 10 | 塔路 `OpenMap` | 同上 | 顶栏右 | 2 | 矢量图标 | 1 图标 |
| 11 | 菜单 `OpenMenu` | 同上 | 顶栏右 | 3 | 「设置」矢量图标，打开游戏菜单抽屉（存档失败时图标变红保留） | 1 图标 |
| 12 | 遗物 `RelicShortcut_*` | `ui/main.gd::_relic_row` | 舞台左上 | 3 图标 | 顶栏下方左侧一排 | 3 图标 |
| 13 | 问题与建议 `OpenFeedback` | `ui/main.gd::_feedback_entry` | 舞台右上 | 5 | 进设置菜单 | 0 |
| 14 | 立绘坞立绘 `PortraitEntry` | `ui/shell/body_sidebar.gd::configure` | 左栏上 | 1 图 | 放大为满高立绘列（与 15 并存） | 1 图 |
| 15 | 舞台人物 `HeroArt` | `ui/main.gd::_battle_scene` | 舞台左 | 1 图 | 保留为战斗区「人像」 | 1 图 |
| 16 | 四区角标 `BodyBadge_*` | `ui/shell/body_sidebar.gd::configure` | 左栏 | 4 个，约 24 字 | 删除常驻；立绘列右上「+」打开身体详情层（新拘束提示点挂在「+」上） | 1 控件 |
| 17 | 左栏资源框 `MainResourcePanel`（快感／魔力两行） | `ui/main.gd::_build_resource_bar` | 左栏中 | 2 条，约 16 字 | 删除 | 0 |
| 18 | 舞台资源条 `HeroOverload`／`HeroMana` | `ui/main.gd::_sync_hero_stage_meters` | 舞台 | 2 条，12 字 | 快感→立绘列底部「快感」行（条＋数值，为 0 时隐藏）；魔力→魔瓶块数值 | 2＋2 字，1 条 |
| 19 | 施法率 `HeroCastingChance` | 同上 | 舞台 | 10 | 缎带框，只在选中法术卡时出现，过低字变红 | 0（非常驻） |
| 20 | 我方状态 `StatusIcon_*` | `ui/main.gd::_status_strip` | 舞台人物旁 | 2 图标 | 人像下方一排 | 2 图标 |
| 21 | 魔瓶 `ManaFlask`（6 控件） | `ui/mana_flask.gd::build` | 左下坞 | 6 控件，约 13 字 | 动态魔瓶（液面＝当前魔力／上限）＋上方魔力数值，一块；点按打开存取面板 | 1 控件，2 字 |
| 22 | 能量 `EnergyMedallion` | `ui/main.gd::_build_resource_bar` | 左下坞 | 1 字 | 左下圆章（魔瓶块上方） | 1 字 |
| 23 | 能力区 `OpenPowers` | 同上 | 左下坞 | 5 | 每张能力一个球，散布在人像周围预设位置；P 键照旧打开能力区抽屉 | 2 图标 |
| 24 | 抽牌堆 `DrawPileButton` | 同上 | 左下坞 | 5 | 手牌带内左下，图标＋张数 | 2 字 |
| 25 | 弃牌堆 `DiscardPileButton` | 同上 | 右下 | 4 | 手牌带内右下，图标＋张数 | 1 字 |
| 26 | 结束回合 `EndTurnButton` | 同上 | 右下 | 4 | 右列第二个：大字「结束回合」、小字「第n回合」 | 8 字 |
| 27 | 投降 `SurrenderButton` | 同上 | 右下 | 2 | 右列第三个（位置照草图，两次确认不变） | 2 字 |
| 28 | 行动入口 `ActionMenuButton` | `ui/main.gd::_build_action_rail` | 右下 | 2 | 右列第一个：圆钮图标（无字） | 1 图标 |
| 29 | 敌名条 `EnemySelect_*` | `ui/main.gd::_sync_enemy_select` | 敌人脚下 | 约 8 字 | 悬停或点按敌人才显示；被选中的敌人加选中环 | 0 |
| 30 | 敌人生命 `EnemyHp_*` | `ui/main.gd::_sync_enemy_stage` | 敌人脚下 | 2×5 字 | 保留 | 10 字 |
| 31 | 敌人意图 `IntentIcon_*` | `ui/main.gd::_sync_enemy_intent_icons` | 敌人头顶 | 2 图标 | 保留 | 2 图标 |
| 32 | 敌人状态 `StatusIcon_*` | `ui/main.gd::_status_strip` | 敌人脚下 | 2 图标 | 敌人下方一排 | 2 图标 |
| 33 | 即时记录末条图标 | `ui/battle_feed.gd` | 舞台右上 | 1 图标 | 删除常驻入口；行动日志进设置菜单；即时记录的淡出条目照旧（非常驻） | 0 |
| 34 | 键盘角标 `KeyboardHint` | `ui/keyboard_input.gd::refresh_hints` | 各按钮 | 约 13 字（仅桌面） | 只保留手牌与结束回合；行动树叶上的键位角标只在树展开时显示 | 单列口径 |
| 35 | 生命＋护甲（草图新增槽） | 无（`GameView` 没有主角生命与护甲字段） | — | — | 槽位保留不显示，见第 12 节第 1 项 | 0 |

改前合计（静态估计，不含手牌卡面与第 34 项）：常驻文字约 160 字、常驻可交互控件约 44 个、界面框面积约 29%。
改后估计：常驻文字约 36 字（结束回合 8、敌人生命 10、快感 4、魔力 2、能量 1、两个牌堆 3、投降 2、意图与状态角标约 6）、
控件约 26 个（「+」1、道具 1、导航 3、遗物 3、我方状态 2、能力球 2、意图 2、敌人状态 2、敌人生命 2、能量 1、魔瓶块 1、两个牌堆 2、圆钮 1、结束回合 1、投降 1、快感条 1）、
界面框面积约 9%。控件数估计 26／44＝59%，贴近验收线，片十三实测不过线时由协调者决定是否把投降改为图标或把道具并为一个图标。

### 2.3 可量化口径（headless 测量）

三个口径在既有 `display` 界面套件内由一个测试方法测量（片一），只读场景树、不渲染：

| 口径 | 定义 | 测量方法 | 验收线 |
| --- | --- | --- | --- |
| 常驻文字字数 | 空闲态下战斗页可见的 `Label`／`Button`／`RichTextLabel` 文本去空白后的字符数之和 | 从 `layout` 递归，取 `is_visible_in_tree()` 为真者；排除 `ui/card_face.gd` 子树、`ui/battle_feed.gd` 子树、`TermExplanation`、抽屉、对白、`KeyboardHint` | 改后 ≤ 改前 × 0.40 |
| 常驻控件数 | 可见且 `mouse_filter=STOP` 的 `BaseButton`、`Range` 与 `TextureRect` 个数 | 同上遍历；排除手牌卡面 | 改后 ≤ 改前 × 0.60 |
| 界面框面积占比 | 可见且绘制内容的控件全局矩形之并，占 1600×900 的比例 | 矩形落到 8×8 逻辑像素网格（200×113 格）求并后计数；排除人物立绘、人像、敌人立绘、手牌卡面、背景 | 改后 ≤ 15%，且 ≤ 改前 × 0.5 |
| 参考：手牌卡面字数 | 手牌 `CardFace` 内可见文本字数 | 同上，只取卡面子树 | 只报告 |
| 参考：键盘角标字数 | 第 34 项 | 同上，只取 `KeyboardHint` | 只报告 |

- 局面由 `tests/` 既有夹具构造，分别以桌面令牌与粗粒度令牌各测一次；两次的字数与控件数必须相等，面积分别报告。
- 改前数字由片一在基线上实测写入 `docs/record/verification.md`；片十三在终版上实测并按上表判定。中间切片只报告、不判线。

## 3. 区划 v2（按草图）

### 3.1 版面要点

- **立绘列**（左，满高）：立绘区占整列；右上角「+」打开身体详情层（解拘束入口）；底部「快感」「捕缚」两行无框，叠在立绘下部，
  每行是图标字＋条＋数值，数值为 0 时整行隐藏。捕缚行同时是捕缚拖放目标（原 `GuardBindTarget`）。
- **人像与立绘并存**：立绘列是大立绘（`ui/shell/body_sidebar.gd` 的立绘，放大满高）；战斗区人像仍是 `ui/shell/game_layout.gd::hero_portrait` 的实例，
  由 `ui/arena.gd::configure_hero` 按姿势、驷马缚专图与装备差分切换。人像仍是拖放目标（原 `hero` 接收器）。
- **详情层** `overlay`：只覆盖立绘列以外的战斗区（x 360—1600），不遮立绘列。
- **顶栏**（立绘列右侧）：左端「生命＋护甲」槽（第 12 节第 1 项，暂不显示）；中右道具图标（每件一个，节点名沿用 `OpenItems` 作容器）；
  右端「地图」「卡组」「设置」三个代码绘制的矢量图标（`ui/battle/nav_icons.gd`，新增）。
- **遗物**：顶栏下方左侧一排，超出时末位显示「+n」球，点按打开遗物详情。
- **战斗区**：人像在左、敌人在右，各自下方一排状态；能力球散布在人像周围（第 5.3 节）；台词气泡在说话者头顶（第 5.5 节）。
- **缎带框**：手牌带上方居中，只在选中法术卡（原 `HeroCastingChance` 的出现条件加上「选中牌是法术卡」）时出现；成功率低于 50% 时字用危险色。
- **底部左**：能量圆章；其下魔力数值与动态魔瓶是同一块（`ui/mana_flask.gd::build` 改为这块，点按打开存取面板）。
- **手牌带**：抽牌堆在带内左下，弃牌堆在带内右下；牌在两者之间排扇形（第 6 节）。
- **右列**：行动圆钮、结束回合（「结束回合」大字＋「第n回合」小字，英文「Nth Turn」）、投降。

### 3.2 区划表（逻辑画布 1600×900；`ui/battle/battle_metrics.gd::regions` 新键）

| 区划键 | 桌面（`hit` 56） | 粗粒度（`hit` 102） | 内容 |
| --- | --- | --- | --- |
| `portrait_column` | (0, 0, 360, 900) | (0, 0, 360, 900) | 满高立绘 |
| `body_plus` | (296, 8, 56, 56) | (252, 6, 102, 102) | 「+」，身体详情层入口 |
| `vitals` | (8, 784, 344, 112)，两行各 56 | (6, 692, 348, 204)，两行各 102 | 快感、捕缚（叠在立绘下部，无框） |
| `top_bar` | (360, 0, 1240, 72) | (360, 0, 1240, 108) | 顶栏 |
| `vital_slot` | (376, 8, 200, 56) | (372, 3, 200, 102) | 生命＋护甲槽（暂不显示） |
| `items` | (1056, 8, 312, 56)，最多 5 件 | (620, 3, 558, 102) | 道具图标 |
| `nav` | (1400, 8, 184, 56) | (1258, 3, 330, 102) | 地图、卡组、设置 |
| `relics` | (376, 80, 560, 56)，8 个 | (372, 114, 444, 102)，4 个 | 遗物一排 |
| `stage` | (360, 72, 1240, 652) | (360, 108, 1240, 592) | 战斗区 |
| `hero_stage(d)` | 中心 x＝560＋30·d，(x−100, 236, 200, 300) | 中心 x＝560＋36·d，(x−90, 230, 180, 280) | 人像，`d`＝距墙格数（第 5.2 节） |
| `hero_status` | 宽 360、高 56，y 566，随人像中心 | 宽 330、高 102，y 520，随人像中心 | 我方状态一排 |
| `ability_ring` | 圆心 (人像中心 x, 386)，半径 150，8 个预设角 | 圆心 (人像中心 x, 370)，半径 160，6 个预设角 | 能力球 |
| `enemy_stage` | x 860—1580；立绘 y 230—520，生命条 y 526，状态 y 566 | x 950—1590；立绘 y 226—446，生命条 y 450，状态 y 476 | 敌人（宽屏时只伸展此区） |
| `ribbon` | (764, 640, 352, 60) | (780, 626, 340, 66) | 施法成功率缎带框 |
| `energy` | (372, 648, 80, 80) | (366, 628, 102, 102) | 能量圆章 |
| `mana` | (372, 736, 80, 160) | (366, 736, 102, 162) | 魔力数值＋动态魔瓶 |
| `hand_band` | (464, 724, 1000, 176) | (474, 700, 990, 200) | 手牌带 |
| `draw_pile` | (468, 836, 56, 56) | (480, 794, 102, 102) | 带内左下 |
| `discard_pile` | (1404, 836, 56, 56) | (1356, 794, 102, 102) | 带内右下 |
| `action_orb` | (1484, 636, 92, 92) | (1478, 584, 102, 102) | 行动圆钮原位 |
| `end_turn` | (1476, 744, 116, 64) | (1472, 692, 124, 102) | 结束回合 |
| `surrender` | (1476, 824, 116, 56) | (1472, 798, 124, 102) | 投降 |
| `tree_bounds` | 同 `stage` | (360, 108, 1240, 792) | 行动树可占范围 |
| `tree_center` | (980, 388) | (980, 470) | 树中心（战斗区中央） |
| `tree_radii` | 里圈 110，外圈 216 | 里圈 150，外圈 290 | 第 7.3 节 |
| `park` | 中心 (980, 152) | 中心 (880, 165) | 选中节点停放处：战斗区顶部居中偏上 |
| `filter` | (360, 0, 1240, 900) | 同左 | 滤镜：立绘列以外全部区域 |
| `overlay` | (360, 72, 1240, 652) | (360, 108, 1240, 592) | 身体详情层 |

- 判据（片二）：常驻矩形两两不重叠（牌堆在手牌带内除外）、全部在画布内、操作件宽高不小于 `hit`、整树外接圆在 `tree_bounds` 内；
  距墙 0—4 格五个人像位置都满足。示意图生成脚本按同一张表做了这些检查，两套令牌均无冲突。
- 粗粒度停放处左移到 x 880，是为了避开第一个敌人的意图图标（粗粒度意图在 y 118 起）；桌面停放处在战斗区水平中线上。
- 三视口对照：1920×1080 与 1280×720 用桌面列（物理坐标＝逻辑坐标 × 1.20 或 × 0.80）；2400×1080 用粗粒度列（× 1.20＋左侧 240）。
- 被取代的旧键 `hero_stage`、`hero_status`、`action_panel`、`action_menu_button`、`side_dock`、`overlay`（旧值）保留到片十三再删。

## 4. 统一详情入口、触屏单击与双击

### 4.1 三类控件

现状有两条显示详情的路：`ui/main.gd::_show_term` 与原生 `tooltip_text`（触屏长按由 `ui/touch_input.gd::show_details` 合成 `mouse_entered`，再用 `tooltip_text` 兜底）。本方案收成一条：
战斗页常驻控件的详情只经 `ui/main.gd::_show_term(anchor, entry)`；新增 `ui/battle/detail_hint.gd::attach(control, entry_fn, kind)` 统一连线，
在控件上写元数据 `detail_kind`；entry 由 `entry_fn` 在显示时现取。

| 类 | 成员 | 桌面 | 触屏 |
| --- | --- | --- | --- |
| 信息件 `info` | 能量、快感／捕缚行、魔力数值、状态、能力球、意图、遗物、敌人生命、人像（距墙与姿势）、敌人（名字） | 悬停显示 | 单击显示（固定，点别处收起） |
| 导航件 `nav` | 地图、卡组、设置、道具图标、「+」、牌堆、魔瓶块、行动圆钮、行动树的类节点 | 单击执行；悬停显示 | 单击执行（打开抽屉、面板或展开下一层不是游戏行动） |
| 操作件 `action` | 手牌、行动树的叶、结束回合、投降、魔瓶面板的存入／取出 | 单击执行；悬停显示 | **单击显示详情，双击执行** |

- 选目标态里的合法目标（敌人、挣扎牌、身体部位）是确认步骤：触屏单击即提交（第 12 节第 4 项）。
- 拖牌期间不显示信息件详情；拖牌本身就是执行，触屏拖牌照旧。

### 4.2 触屏时序（`ui/touch_input.gd` 内唯一分类）

| 手势 | 判定 | 结果 |
| --- | --- | --- |
| 单击 | 按下到松开 < 0.4 秒且位移 < 拖动阈值 | 显示该控件详情（`detail_kind` 为 `action` 时也只显示，不执行） |
| 双击 | 第一次松开后 **0.30 秒**内在同一控件上再次按下（两次按下点距离 < `hit` × 0.5） | 执行一次（等同桌面单击）；第二次按下即收起详情 |
| 长按 | 按住 ≥ `ui/touch_input.gd::HOLD_SECONDS`（0.4 秒） | 显示详情，不执行（沿用）；按住时长超过 0.4 秒即不再算作双击的任一次 |
| 拖动 | 位移 ≥ 拖动阈值 | 取消单击／双击判定；手牌照旧开始拖牌 |
| 停留 | 拖牌经过目标 0.35 秒（`ui/main.gd::BODY_OVERLAY_DWELL`） | 只在拖牌中生效，与单击／双击无关；停留目标从立绘坞角标改为「+」 |

- 0.30 秒小于长按的 0.4 秒，所以「按住」与「双击」不会同时成立；单击的详情立即显示，不等双击窗口结束。
- 手牌：单击放大显示（原悬停放大，`ui/card_face.gd::_hover`），双击等于桌面单击（选中；自身目标牌直接打出），拖动照旧。
- 投降：双击得到第一次确认文案，再双击提交（两次确认不变）。
- `_show_term` 现有守卫「手指按下且未长按时不显示」改为按 `detail_kind` 放行触屏单击；键盘与鼠标路径不变。

## 5. 立绘列与战斗区

### 5.1 立绘列

- 立绘：`ui/shell/body_sidebar.gd` 的立绘放大到整列（360×900 内按高度受限缩放）；不再显示四区角标文字。
- 「+」：唯一常驻的身体入口，打开详情层浏览模式（`ui/main.gd::_open_body_overlay`）；有新拘束时「+」右上角显示提示点；
  混合目标牌拖到「+」上停留 0.35 秒打开详情层（`ui/main.gd::_dwell_body_overlay` 的停留目标改为它）。
- 快感行与捕缚行：`ui/main.gd::_sync_hero_stage_meters` 改为写这两行；数值为 0 时隐藏整行；上限、临时值与说明进详情。

### 5.2 距墙：人像位移为主，地面格为辅

- **现状结论：人像不随距墙移动。** 人像由 `ui/shell/game_layout.gd::hero_portrait(view, fixed, rect)` 放在 `ui/main.gd::HERO_STAGE_RECT`，
  该属性读区划缓存的 `hero_stage`，在 `ui/battle/battle_metrics.gd::regions` 中是常量 `Rect2(442.1,170.5,295.8,331.5)`，不读任何墙字段；
  距墙只以文字出现在 `ui/shell/header.gd::configure` 的 `WallPosition`（「距墙%d格」，无墙时隐藏）。
  数据来源是 `GameView` 的 `wall` 与 `wall_position.distance`（`core/game.gd::wall_view`；开战时距墙 1—4 格，贴墙为 0）。
- **方案**：人像中心 x＝`hero_x0`＋`wall_step`·min(`wall_position.distance`, 4)（桌面 560／30，粗粒度 560／36），墙在 d＝−1 处画一条竖墙；
  人像脚下画 5 个地面格，当前格高亮。`wall` 为 `none` 时不画墙与格，人像在 d＝2 处。
  遗物「视为贴墙」不改变物理距离：人像按 `distance` 放，详情写「视为贴墙」。
- 位置只在视图版本变化且距墙值变化时重算（区划缓存派生，不进点击路径）；向墙移动后人像当帧到新位置，减弱动效关闭时可加 120 毫秒平移。
- 人像详情（悬停／触屏单击）：姿势、墙面名与距墙全文（原 `wall_text`）。

### 5.3 能力球

- 每张已打出的能力（`GameView.powers`）一个球，按预设位置在人像周围均匀散布：桌面 8 个角（200°、225°、250°、290°、315°、340°、160°、20°，0° 朝右、顺时针），
  粗粒度 6 个角（200°、235°、305°、340°、160°、20°）。超出时末位显示「+n」球，点按打开能力区抽屉（`OpenPowers` 节点名保留在该球上）。
- 球面图标：有能力图标用图标；没有就裁该卡的卡面插画（圆形遮罩，取插画中心）；不使用图像生成。
- 球是信息件：悬停或触屏单击显示该能力的卡面说明。

### 5.4 敌人

- 常态只显示立绘、生命条与意图；名字在悬停或触屏单击敌人时出现在其详情里；被选中的敌人脚下加选中环（替代 `EnemySelect_*` 名字条）。
- 敌人状态一排在生命条下方（`enemy_stage` 的状态 y）。

### 5.5 台词气泡

- 现状：`ui/main.gd::_speech_bubble` 把主角气泡放在固定矩形 `Rect2(408,82,300,96)`，`ui/main.gd::_npc_speech_bubble` 另放。
- 方案：气泡锚在说话者头顶——主角锚 `hero_stage(d)` 顶边中点，敌人锚该敌人立绘顶边中点（在意图图标之上）；
  靠近画布边缘时水平夹到 `stage` 内，尾巴始终指向说话者。气泡不拦截输入，规则不变。

## 6. 底部与手牌持握

- 能量：圆章 `energy`；详情写上限与每回合恢复规则（原 `tooltip_text` 文案改走 `_show_term`）。
- 魔力与魔瓶：`mana` 块上方是当前魔力数值，下方竖瓶液面高度＝当前魔力 ÷ 魔力上限（临时魔力画在液面上方一截浅色）；
  液面变化走 `ui/resource_feedback.gd` 既有的资源反馈时机做 120 毫秒补间（减弱动效时当帧到位）。
  点按瓶身打开存取面板：`FlaskDeposit`、`FlaskWithdraw`、次数点阵与魔瓶余额沿用 `ui/mana_flask.gd` 的控件与候选；点面板外只收起面板。
- 牌堆：带内左下、右下，图标＋张数；点按打开对应抽屉（A／D 键照旧）。
- **手牌持握**（参考真实扑克牌，可以重叠遮挡）：`ui/battle/hand_fan.gd::slots` 的参数改法——
  - 牌区改为手牌带去掉两侧牌堆后的部分（桌面 x 532—1396）；静止牌缩放 0.82（桌面卡面 129×207）；
  - 步距 `min(卡宽 × 0.62, (牌区宽 − 卡宽) ÷ (张数 − 1))`，即至少遮住 38%；十张时桌面步距约 76（露出 59%）；
  - 角度步长 `ANGLE_STEP` 由 1.5° 改为 3.0°，总张角上限 24°（张数多时按比例收）；
  - 下沉改为共圆弧：每张下沉 `R·(1 − cos θ)`，`R`＝卡高 × 2.2，替代线性 `DROP_STEP`；
  - 静止牌的下缘可以低于画布底边（桌面约 19% 卡高，第 12 节第 6 项）；悬停或触屏单击时照旧放大 1.35 倍并整张抬进画布。
  - 新参数作为 `slots(count, band, card, gap)` 之外的常量（`REST_SCALE`、`OVERLAP_MIN`、`ANGLE_STEP`、`SPREAD_MAX`、`ARC_RADIUS_RATIO`），纯函数不变。
- 结束回合：两行文字，`第%d回合`／`%s Turn`（英文序数 1st、2nd、3rd、Nth）；本地化键另立 `ui.battle.end_turn.round`。
- 投降：右列第三个，两次确认不变。

## 7. 环形行动树

### 7.1 常态

- 行动圆钮 `ActionMenuButton`（节点名沿用，测试与键位角标不改定位）在 `action_orb`，图标取 `ui/battle/action_icons.gd::TEXTURES` 的 `menu`，无字。

### 7.2 类与叶（依据现有候选；外圈每种形态一叶）

| 里圈类（预设角） | 外圈叶（每种形态一叶；节点名） | 候选来源 | 点叶后 |
| --- | --- | --- | --- |
| 攻击（−45°，朝敌人） | 肘击、肘击·连击；近身短打、近身短打·连击；腿部动作的各形态（正义飞踢、横扫、站着踢或坐着踢、连续踢，自由时另有变体）`BasicAttack_<type>_<form>` | `TargetQueries.facts(view,"attack")` 中 `kind=attack`，形态来自 `data/basic_attacks.gd::forms`，当前姿势不允许的形态不出现 | 停放，选敌人；横扫等全体攻击点任一合法敌人即提交 |
| 施法（−135°） | 原角色：火球术；小魔女：手、嘴、腿、精神各部位的各形态 `BasicAttack_witch_<部位>_<form>` | 同上，类型 fireball 或 `witch_action` | 停放，选敌人；探索相位的火球术进入详情层选装备（沿用 `ui/keyboard_input.gd::select_attack` 路径） |
| 挣脱（135°） | 头颈、手胸、性器、臀腿 `QuickRelease_<区域>` | `ui/quick_release_bar.gd::ORDER` 与其现有候选 | 停放该区域，再点挣扎牌 |
| 自身（45°） | 相邻姿态 `Posture_<姿势>[_wall]`、向墙移动 `WallMove_toward`、深呼吸 `DeepBreath` | `facts(view,"posture")` 的 `adjacent`；`facts(view,"wall_move")` 的 `direction=toward`；`facts(view,"pressure")` 的 `kind=calm` | **直接执行**：收起树、经 `command_router.emit` 提交、回到常态，不进停放态 |

- 所有不需要选目标的行动都归「自身」类，点叶即执行。
- 只有一叶的类（原角色的施法）仍先出里圈节点，点它再出一叶（保持「点类出外圈」的一致手势）。
- 类为空（如小魔女无「攻击」）时不出现该里圈节点；类里全部不可用时节点变暗仍出现，叶逐个显示正式原因。
- 形态由叶直接给出：点某叶即把 `ui/main.gd::attack_forms` 中该类型写为该形态（唯一写入 `ui/main.gd::_set_attack_form`，收口现有 `_build_action_rail` 内右键切换与 `ui/keyboard_input.gd::flip` 两处写入），
  零费用、不推进随机；停放节点上不再切换形态。
- 叶数（单类最多）：攻击 2＋2＋腿部（同一姿势下通常 3，自由时更多，上限按 `forms` 返回数）；施法（小魔女）4 部位×形态数；挣脱 4；自身最多 4（坐姿时站起、躺下，加贴墙站起或向墙移动之一，再加深呼吸）。

### 7.3 布局（`ui/battle/radial_layout.gd`，纯函数）

`layout(center, categories, expanded, both_rings, tokens, bounds) -> {inner, outer, links, center, overflow}`：

1. 里圈节点按预设角放在半径 `r1`（攻击 −45°、施法 −135°、挣脱 135°、自身 45°；缺类时其余不移位）。
2. **只展开一类**（默认）：该类叶以类角为中线，在半径 `r2` 上按角步距 `(hit + gap_m) ÷ r2` 对称排开，不受扇区限制。
3. **一次展开两圈**（设置打开）：各类按叶数加权分 360°（首类扇区中线保持其预设角），叶在本扇区内以步距 `min(扇区角 ÷ 叶数, (hit + gap_m) ÷ r2)` 排开。
4. 不重叠：同圈相邻中心距 ≥ `hit + gap_m`；放不下时外圈改为两层交错（第二层半径 `r2 + 0.9·hit`），返回 `overflow=true`。
5. 越界：整树外接圆超出 `tree_bounds` 时平移中心到界内。
6. 连线：直线，圆边到圆边（中心→里圈、里圈→其叶），桌面 3、粗粒度 5，强调色；节点空心圆，视觉直径 0.84·`hit`，命中区直径 `hit`。

### 7.4 展开流程与动画（每段 ≤ 120 毫秒）

| 段 | 触发 | 内容 | 时长 |
| --- | --- | --- | --- |
| 移动 | 点圆钮 | 圆钮从 `action_orb` 移到 `tree_center`，原位留虚线空圈 | 100 毫秒，ease-out cubic |
| 里圈 | 移动结束 | 里圈节点从中心径向飞到 `r1`，连线随之伸长 | 90 毫秒，ease-out quad |
| 外圈 | 点某一类（默认）；或里圈段结束后自动接续（「一次展开两圈」打开时，同一次点击的第二段） | 该类（或全部类）的叶从各自类节点飞到 `r2` | 90 毫秒，ease-out quad |

- 点另一类：当前外圈当帧收起，新类外圈播放外圈段；再点已展开的类收起其外圈。
- 每段结束后本段节点才接收点击；动画中再点圆钮或按 Esc 立即收起；动画中按叶快捷键直接执行该叶（第 8 节），跳过余下动画。
- 收起不做动画：树当帧隐藏，圆钮当帧回原位。
- **人工动态模糊**（`ui/battle/motion_trail.gd`）：每个运动节点带 3 个预建残影（透明度 0.35／0.20／0.10，按缓动函数在 t−8、t−16、t−24 毫秒处解析求位置）；
  沿速度方向拉伸 `1 + 0.35·|v|/v_max`、垂直方向按面积守恒收缩，到位恢复。不用着色器（每节点 `ShaderMaterial` 会打断 gl_compatibility 的画布批处理；屏幕纹理模糊每帧多一次后台缓冲拷贝）。
  节点池在首次展开时建好；动画由一个 `Tween` 驱动，空闲时无 `_process`。
- **减弱动效**：设置名由「减弱卡牌动效」改为「减弱动效」（键 `display/reduced_card_motion` 不改名，免迁移），同时控制行动树的移动与展开动画、滤镜展开、魔瓶液面与人像平移；开启时全部当帧到位、无残影。

### 7.5 点需要目标的叶之后：选目标态

- **树与圆钮**：当帧隐藏树；圆钮当帧回到 `action_orb`；选中的叶当帧出现在停放处 `park`（双圈，视觉直径＝`hit`）。
- **停放处**：战斗区顶部居中偏上，不挡敌我（桌面中心 (980, 152)，粗粒度 (880, 165)；物理坐标 1920×1080 为 (1176, 182)，1280×720 为 (784, 122)，2400×1080 为 (1296, 198)）。
- **滤镜**：覆盖立绘列以外的全部区域（`filter`），55% 黑色半透明层，从战斗区中心向外展开 90 毫秒（矩形以中心为轴缩放 0→1，无着色器）；
  合法目标、停放节点与行动圆钮抬到滤镜之上，合法目标加可选目标描边色（第 10 节）。合法目标与高亮沿用 `ui/drag_targets.gd::begin`／`highlight`，滤镜不重新判定目标。
- 选目标的输入沿用现有通道：攻击与施法叶＝`ui/keyboard_input.gd::select_attack(type)`；点敌人经 `ui/keyboard_input.gd::mouse_target`；确认键经 `ui/keyboard_input.gd::confirm`；
  挣脱叶＝`ui/quick_release_bar.gd::select(ui, region, false)`，滤镜下高亮可对该区当前装备使用的手牌，点牌经 `ui/command_routes.gd::assemble` 既有挣脱改道提交；
  停放挣脱叶时左右箭头与 ←／→ 切换该区装备（沿用 `ui/quick_release_bar.gd::cycle`）。
- 提交成功即回到常态：滤镜撤去、停放节点消失、选择被既有提交清理清空。
- **取消路径**（只改显示态，快照不变）：

| 输入 | 效果 |
| --- | --- |
| Esc | `ui/keyboard_input.gd::cancel` 先清选择 → 回到常态 |
| 安卓返回键 | `ui/main.gd::_notification` → `ui/main.gd::_dismiss_top_layer`（层序：抽屉／模态 → 详情层 → 选目标态 → 展开的行动树） |
| 点滤镜上的空白 | 回到常态 |
| 再点停放节点 | 回到常态 |
| 点行动圆钮（原位） | 取消选择并重新展开树（里圈） |
| 点一张手牌 | 取消行动选择、改为选中该牌（既有 `select_card` 清理） |
| 开始拖牌、视图版本变化、打开抽屉或详情层 | 回到常态 |

### 7.6 键盘

- 树展开时：←／→ 在同一圈内移动焦点；↓ 从里圈进入该类（并展开其外圈），↑ 回到里圈；Tab／Shift+Tab 按角度遍历可见节点；Enter／Space 等同点按；Esc 收起。
- 选目标态：Tab／Shift+Tab 循环合法目标，Enter 确认。
- 叶快捷键与钉组见第 8 节；原 R 键对基础动作的形态切换随「每形态一叶」取消（R 仍翻面手牌）。

## 8. 快捷键与设置键（需人确认的理解）

人原话：「给行动树添加一个右键钉快捷键，右键子节点来确认这一页的快捷键归属，另外可以给每个键分别配置快捷键，默认的配置都是组合键。」

下表把原话逐句对到方案；第 12 节第 2、3 项是需要人确认的两处。

| 原话 | 方案 |
| --- | --- |
| 「给行动树添加一个右键钉快捷键」 | 新增一组**钉组键** `pin_1`…`pin_8`（默认 Alt+1…Alt+8）。它们不固定指向某个行动，而是指向「当前被钉住的类」的第 1…8 片叶（按顺时针序）。 |
| 「右键子节点来确认这一页的快捷键归属」 | 在展开的树上**右键里圈的类节点**（或该类的任一叶）＝把钉组钉到该类（相当于原来的「页」）；被钉的类节点显示图钉标记，其叶显示 1…n 角标。再右键同一类取消钉住。钉住的类持久化。树收起时按钉组键直接执行或停放对应叶，不展开树。 |
| 「另外可以给每个键分别配置快捷键」 | 每片叶在 `ui/key_bindings.gd::ACTIONS` 中有自己的条目，可在设置的键位页逐项改键；按下即直接执行或停放该叶，不展开树。 |
| 「默认的配置都是组合键」 | 新增条目的默认值都是组合键（见下表）；现有 Z／X／V／F 的处理见第 12 节第 2 项。 |

触屏没有右键与键盘，钉组只在桌面生效（`ui/keyboard_input.gd::handle` 在安卓直接返回）。

### 8.1 键名与默认组合键（`ui/key_bindings.gd::ACTIONS` 新增条目）

| 键名 | 显示名 | 默认 |
| --- | --- | --- |
| `pin_1`…`pin_8` | 钉组第1…8叶 | Alt+1…Alt+8 |
| `leaf_strike_0`、`leaf_strike_1` | 肘击、肘击·连击 | Ctrl+Z、Ctrl+Shift+Z |
| `leaf_heavy_0`、`leaf_heavy_1` | 近身短打、近身短打·连击 | Ctrl+V、Ctrl+Shift+V |
| `leaf_kick_0`…`leaf_kick_3` | 正义飞踢、横扫、站着踢／坐着踢、连续踢 | Ctrl+X、Ctrl+Shift+X、Ctrl+Alt+X、Ctrl+Alt+Shift+X |
| `leaf_kick_4`…`leaf_kick_7` | 腿部动作自由变体 | 未绑定 |
| `leaf_fireball_0` | 火球术 | Ctrl+F |
| `leaf_witch_<部位>_0`、`leaf_witch_<部位>_1`（部位 hand、mouth、legs、mind） | 各部位两种形态 | Ctrl+1…Ctrl+4、Ctrl+Shift+1…Ctrl+Shift+4 |
| `leaf_release_region_head`、`_upper`、`_intimate`、`_lower` | 挣脱四区 | Ctrl+Alt+1…Ctrl+Alt+4 |
| `leaf_posture_stand`、`leaf_posture_sit`、`leaf_posture_lie`、`leaf_posture_stand_wall` | 站起、坐下／坐起、躺下、贴墙站起 | Ctrl+↑、Ctrl+←、Ctrl+↓、Ctrl+Shift+↑ |
| `leaf_wall_toward` | 向墙移动 | Ctrl+W |
| `leaf_deep_breath` | 深呼吸 | Ctrl+Q |

- 键值沿用现有格式：`int` 键码按位或修饰键掩码（与 `ui/keyboard_input.gd::handle` 的 `base|get_modifiers_mask()` 一致）。
- 触发入口唯一：钉组键与叶键都只经新 `ui/keyboard_input.gd::trigger_leaf(leaf_id)`，它查当前树行（不可用则显示正式原因、不提交），
  需要目标的叶走第 7.5 节停放，自身叶直接提交。叶在当前局面不存在（例如小魔女按肘击键）时无效果。

### 8.2 冲突处理

- 全表唯一：`ui/key_bindings.gd::assign` 的现有规则不变——同一键码不能分给两个条目，Esc 不可绑定，冲突时报「%s已用于「%s」。」并拒绝。
- 新增「未绑定」：叶条目与钉组条目的槽可以为 0（未绑定）；原有条目仍不允许为 0。键位页给叶与钉组条目加「清除」按钮。
- 升级时默认值撞上玩家已改的键：该新条目记为未绑定，不改玩家的键。
- 「恢复默认键位」恢复全部条目与钉住的类（清为空）。

### 8.3 持久化格式

| 文件与节键 | 类型 | 默认 | 写入 |
| --- | --- | --- | --- |
| `user://key-bindings.cfg` `[keyboard] bindings` | 字典：条目键名 → 键码数组（含新增 `pin_*`、`leaf_*`） | `ACTIONS` 默认 | `ui/key_bindings.gd::save`（唯一） |
| 同上 `[keyboard] pinned_category` | 字符串：`attack`／`cast`／`release`／`self`／空 | 空 | 同上 |
| 同上 `[keyboard] version` | 整数 | 2 | 同上 |
| `user://display-settings.cfg` `[display] action_tree_both_rings` | 布尔 | false | `ui/display_settings.gd::save`（唯一） |
| 同上 `[display] reduced_card_motion` | 布尔（键名不变，显示名改「减弱动效」） | false | 同上 |

- **读取迁移**（持久化变化，计划因此标 `needs-human-review`）：现 `ui/key_bindings.gd::_read_bindings` 要求字典条目数恰好等于 `ACTIONS` 条目数，否则整表丢弃——
  直接扩表会让所有老玩家的自定义键位回到默认。改为：文件中出现的条目逐项校验（规则同现状，另允许叶与钉组条目为 0）；缺失的条目取默认，默认撞键则记为未绑定；
  有任一非法条目仍整表丢弃（保持「不取半张表」）。`version` 缺失视为 1。旧目录导入 `ui/key_bindings.gd::import_from` 走同一读取函数。
- `ui/display_settings.gd::_read_settings` 对 `action_tree_both_rings` 只接受布尔，其它值保持默认（与 `reduced_card_motion` 同款）。
- 设置页：「一次展开两圈」复选框与「减弱动效」并列（`ui/main.gd` 设置抽屉中 `ReducedCardMotion` 旁新增 `ActionTreeBothRings`）。

## 9. 层级、状态与写入面

### 9.1 层级（自下而上）

1. 背景 `MoonlitGallery`
2. 立绘列（立绘、「+」、快感／捕缚行）、顶栏、遗物、战斗区（人像、地面格、能力球、敌人、状态行）、能量、魔瓶块、牌堆、右列
3. 手牌（静止）
4. 即时记录（不拦截输入）、台词气泡
5. 详情层 `overlay`（不盖立绘列）
6. 滤镜（选目标态）；合法目标、停放节点、行动圆钮抬到其上
7. 行动树层（展开态；立绘列以外的透明输入层，点空白收起）
8. 悬停放大的手牌、拖牌幽灵
9. 详情气泡 `TermExplanation`
10. 抽屉与模态（按兄弟顺序置顶）

详情层、行动树、选目标态三者互斥：打开其中一个先收起另外两个。

### 9.2 状态字段与唯一写入函数

显示态（不进 GameState、不入存档，`ui/main.gd::_reset_interface` 清零）：

| 字段 | 含义 | 唯一写入 |
| --- | --- | --- |
| `ui/main.gd::action_menu_open` | 行动树开合 | `ui/main.gd::_set_action_menu`（复位例外 `_reset_interface`） |
| `ui/main.gd::action_tree_category` | 已展开外圈的类（空＝只有里圈） | `ui/main.gd::_set_action_tree_category` |
| `ui/battle/action_tree.gd::phase` | 动画段（`moving`／`inner`／`outer`／`open`） | `ui/battle/action_tree.gd::_advance`（呈现者内部） |
| `ui/keyboard_input.gd::selection` | 停放的攻击或施法 | `select_attack`／`clear`（既有） |
| `ui/main.gd::quick_release_open`、`quick_release_region` | 停放的挣脱区域 | `ui/quick_release_bar.gd::toggle`、`ui/quick_release_bar.gd::select` |
| `ui/main.gd::attack_forms` | 各类型当前形态 | `ui/main.gd::_set_attack_form`（新，收口两处） |
| 滤镜与停放节点 | 选目标态显示 | 只由 `ui/main.gd::_battle_filter_sync` 按派生条件开合，不另存字段 |
| `ui/main.gd::palette_id` | 当前界面配色所属角色 | `ui/main.gd::_apply_character_palette`（第 10.3 节） |

持久化（第 8.3 节）：`ui/key_bindings.gd::bindings`、`pinned_category` 只经 `ui/key_bindings.gd::assign`／`pin`／`defaults` 改、`save` 写盘；
`ui/display_settings.gd::action_tree_both_rings` 只经设置抽屉的复选框改、`save` 写盘。

### 9.3 与现有入口的关系

| 现有入口 | 处理 |
| --- | --- |
| `ui/main.gd::_dismiss_top_layer` | 保留为唯一收起入口；层序：抽屉／模态 → 详情层 → 选目标态 → 展开的外圈 → 展开的行动树 |
| `ui/main.gd::_set_action_menu` | 保留；改为开合树并触发移动与里圈段 |
| `ui/main.gd::_open_body_overlay`／`_close_body_overlay`／`_body_overlay_sync` | 保留；入口改为「+」；`overlay` 区划改为不盖立绘列 |
| `ui/main.gd::_build_action_rail` | 保留节构建器之名，改为产出树的行数据交给 `ui/battle/action_tree.gd` |
| `ui/main.gd::_refresh_posture_section`、`_posture_controls`、`_wall_controls` | 保留 `posture` 节与例程名，改为产出「自身」类的叶行 |
| `ui/main.gd::_menu_drawer` | 增加教程、本局回顾、问题与建议三行；原存档、快速SL、种子、日志、重开、设置、返回主页照旧；`_drawer_key_hit` 的期望节点表同批更新 |
| `ui/main.gd::_show_term` | 唯一详情入口；守卫按 `detail_kind` 放行触屏单击 |
| `ui/main.gd::_speech_bubble`、`_npc_speech_bubble` | 改为锚在说话者头顶 |

## 10. 界面换色（逐角色配色）

### 10.1 现状

- `ui/visual_theme.gd` 只有一套全局常量：`GOLD` c9ad79、`CYAN` 89d6d2、`TEXT` eee8d9、`MUTED` a5b3bd、`RED` ed9393、`INK` 17191f、`HUD` 101217、`HAIRLINE` 383b43、`OVERLOAD` ed82b9；
  按钮底色 22252d 等写在 `ui/visual_theme.gd::button_style` 内。`ui/main.gd` 以 `const GOLD=Palette.GOLD` 等常量引用，运行期不可换。
- **没有任何角色主题色定义**。可选角色以现有数据为准只有两名：`original`（主页显示「魔法少女(futa)」）与 `witch`（`core/witch_character.gd::ID`，主页「小魔女·测试版」），
  选择在 `ui/home_screen.gd` 的 `CharacterSelect`，局内读 `GameView.character_id`。
- 因此主题色取自两名角色的站立立绘（`assets/art/hero-stand-cutout-v2.png`、`assets/art/witch-stand-cutout-v1.png`）中饱和像素的主色相：
  原角色玫瑰粉，色相约 350°（饱和像素 91% 落在该色相，均值 #d88d9b）；小魔女紫罗兰，色相约 262°（87%，均值 #a286d3）。主题色来源待人确认（第 12 节第 8 项）。
- 现状的问题不是文字对比度（正文对背景 14.4:1），而是**面与面分不开**：面板对背景只有 1.15:1、分隔线对背景 1.57:1，背景亮度 0.0098，整屏发黑发闷。

### 10.2 配色表（由主题色相 h 派生；HSL）

派生规则：背景 (h, 16%, 19%)、面板 (h, 20%, 27%)、描边 (h, 40%, 58%)、正文 (h, 30%, 95%)、次要文字 (h, 18%, 78%)、强调 (h, 62%, 77%)、
强调上文字 (h, 40%, 13%)、危险 (2°, 90%, 76%，两角色同)、能量 (43°, 80%, 70%，两角色同)、可选目标描边取与主题色拉开的色相（原角色 172° 青、小魔女 46° 金）。

| 角色 | 背景 | 面板 | 描边 | 正文 | 次要文字 | 强调 | 强调上文字 | 危险 | 可选目标描边 | 能量 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 原角色 `original`（h 350°） | #38292b | #53373c | #bf6977 | #f6eef0 | #d1bdc0 | #e9a0ac | #2e1418 | #f98e8b | #5ff2de | #f0cd75 |
| 小魔女 `witch`（h 262°） | #2e2938 | #413753 | #8869bf | #f1eef6 | #c4bdd1 | #bba0e9 | #1e142e | #f98e8b | #f2d05f | #f0cd75 |
| 现状（参考） | #17191f | #22252d | #383b43 | #eee8d9 | #a5b3bd | #c9ad79 | #101217 | #ed9393 | #89d6d2 | — |

### 10.3 对比度（WCAG 相对亮度公式）

| 组合 | 下限 | 原角色 | 小魔女 | 现状 |
| --- | --- | --- | --- | --- |
| 正文／背景 | 4.5 | 12.16 | 12.33 | 14.37 |
| 正文／面板 | 4.5 | 9.34 | 9.67 | 12.54 |
| 次要文字／面板 | 4.5 | 5.94 | 6.08 | 7.14 |
| 强调（作文字）／面板 | 4.5 | 5.10 | 4.90 | — |
| 强调上文字／强调（主按钮） | 4.5 | 8.19 | 7.80 | — |
| 危险（施法率过低等）／面板 | 4.5 | 4.70 | 4.89 | 6.71 |
| 能量数字／面板 | 4.5 | 6.92 | 7.21 | — |
| 可选目标描边／滤镜后背景（背景叠 50% 黑） | 3.0（非文字） | 13.10 | 12.04 | 11.71 |
| 描边／背景 | 3.0（非文字） | 3.62 | 3.24 | 1.57 |
| 面板／背景（面的分离度，参考） | — | 1.30 | 1.27 | 1.15 |
| 背景相对亮度（参考） | — | 0.0259 | 0.0244 | 0.0098 |

结论：背景亮度提高到现状的约 2.6 倍，描边对背景从 1.57 提到 3.2 以上（达到非文字界面元素 3:1），面板与背景分得开；
全部文字组合 ≥ 4.5:1。正文对比度略降但仍在 12:1 以上。数值由示意图配色脚本按上表色值计算，片十二以测试复算。

### 10.4 切换时机与唯一入口

- 新增 `ui/visual_theme.gd::palette(character_id) -> Dictionary`（纯函数，角色键 → 上表角色令牌；未知角色回落 `original`）与 `ui/visual_theme.gd::controls(palette)`（由配色生成根 `Theme`）。
- 唯一应用入口 `ui/main.gd::_apply_character_palette(character_id)`：写 `palette_id`、换根 `Theme`、通知已建呈现者重取配色；
  只在「当前角色」与 `palette_id` 不同时执行（增量：每次渲染只比较一个字符串）。
- 「当前角色」：局内＝`view.character_id`（开局、读档、重开时随之变化）；主页＝`selected_character`（切换角色下拉时预览配色）。
- 读取路径：战斗页呈现者与 `ui/main.gd` 的战斗相关节从 `palette` 读角色令牌（键名：`bg`、`panel`、`border`、`text`、`muted`、`accent`、`on_accent`、`danger`、`target`、`energy`）；
  `GOLD`／`CYAN` 等常量保留为非战斗页的中性默认，逐页迁移不在本方案。`OVERLOAD`（快感粉）与卡面配色不随角色变。
- 判据：新改或新增的战斗页代码不写颜色字面量（片十二在 `tests/architecture_cases.gd` 加源文本检查，范围限 `ui/battle/` 与新增函数）。

## 11. 删除表、模块切分与依赖

### 11.1 删除表

| 第一版控件或函数 | 替代入口 |
| --- | --- |
| `ui/battle/action_menu.gd`（面板、行、格、页签与收起手势） | `ui/battle/action_tree.gd`＋`ui/battle/radial_layout.gd` |
| 面板 `BasicActionRail`、切页键 `ActionRailToggle` | 树的四个类 |
| `ui/main.gd::_basic_action_tile` 及行动格文字（`_fit_action_line`、`_action_line`、`_attack_tile_labels`） | 树节点：图标＋能量角标＋锁形角标；说明走 `_show_term` |
| 右键切形态（行动格）、`ui/keyboard_input.gd::flip` 对基础动作的形态切换 | 每形态一叶；`_set_attack_form` |
| 区划键 `action_panel`、`action_menu_button`、`side_dock`、旧 `hero_stage`、`hero_status` | 第 3.2 节新键 |
| 四区角标 `BodyBadge_*` 常驻文字 | 「+」与详情层 |
| 左栏 `MainResourcePanel`、`MainOverload`、`MainMana`、`MainGuardBind`、`SidebarGuardBindTarget`、`ResourceToolsPanel`、`ResourceTurnDivider` | 立绘列快感／捕缚行；魔瓶块 |
| 舞台 `HeroOverload`、`HeroMana`、`HeroCastingChance` | 快感行、魔瓶块、缎带框 |
| 顶栏 `HeaderFloor`、`HeaderOrder`、`HeaderSecurity`、`WallPosition`、`HeaderRound`、`OpenTutorial`、`OpenStatus` 文字按钮 | 隐藏或迁出（第 2.2 节）；`HeaderRound` 并入结束回合 |
| `OpenFeedback`（舞台右上） | 设置菜单行 |
| 敌名条 `EnemySelect_*` | 选中环＋详情 |
| 即时记录末条图标 | 设置菜单的行动日志 |
| 战斗页常驻控件上的 `tooltip_text` | `ui/battle/detail_hint.gd::attach` → `_show_term` |

### 11.2 切片

共同约定沿用第一版第 6.0 节（每片合入后可玩、同一区域只有一种实现、测试助手唯一适配点 `tests/ui_smoke.gd`、生成物只经生成器、判据表冲突按并集合并后跑 `-Suite architecture`）。
门禁在 `spire-godot/` 下执行；改 `docs/spec`／`docs/design` 的切片加跑 `tools/check-docs.ps1`。每片完成定义见本节末。

```mermaid
flowchart LR
  S1[片一 测量口径] --> S13[片十三 收尾与验收线]
  S2[片二 区划 v2] --> S4[片四 立绘列]
  S2 --> S5[片五 战斗区]
  S2 --> S6[片六 顶栏与设置迁入]
  S2 --> S7[片七 底部与手牌持握]
  S2 --> S8[片八 环形行动树]
  S3[片三 详情入口与触屏双击] --> S4
  S3 --> S5
  S3 --> S7
  S10[片十 设置键与键位表] --> S8
  S8 --> S9[片九 选目标态]
  S8 --> S11[片十一 钉组与叶快捷键]
  S10 --> S11
  S12[片十二 界面换色] --> S13
  S4 --> S13
  S5 --> S13
  S6 --> S13
  S7 --> S13
  S9 --> S13
  S11 --> S13
```

可并行：片一、二、三、十、十二互不相交；片二与片三之后，片四、五、六、七、八文件面按函数分开（同改 `ui/main.gd` 时只改各自列出的函数）可并行；
片九与片十一都在片八之后，二者同改 `ui/keyboard_input.gd` 的不同函数，可并行但合入时按并集合并后重跑 `-Suite architecture`。

#### 片一：测量口径（只改测试）

- 域：`tests/display_ui_cases.gd` 新增测试方法 `battle_info_budget`（第 2.3 节；只报告不判线，改前数字写验证记录）。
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

#### 片二：区划 v2（行为不变）

- 域：`ui/battle/battle_metrics.gd::regions` 新增第 3.2 节各键（旧键保留到片十三）；`hero_stage(d)` 由新纯函数 `ui/battle/battle_metrics.gd::hero_rect(regions, distance, has_wall)` 给出。
- 依赖表：`ui/battle/battle_metrics.gd`；`tests/display_ui_cases.gd`（并入既有 `battle_metrics_geometry`）。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite display`。

```gherkin
功能: 区划 v2
  场景: 桌面（正例）
    那么 第 3.2 节常驻矩形两两不重叠（牌堆在手牌带内除外），均在 1600×900 内，操作件宽高不小于 hit
  场景: 距墙五档（边界）
    当 distance 取 0 到 4；以及 distance 为 7、无墙
    那么 人像与其状态行不与其它常驻矩形重叠；7 按 4 放；无墙按 2 放
  场景: 粗粒度（边界）
    假如 hit 为 102
    那么 同样不重叠、不越界，整树外接圆在 tree_bounds 内
  场景: 旧键（最近反例）
    那么 side_dock、action_panel、action_menu_button 取值与片二前相等
```

#### 片三：统一详情入口与触屏单击／双击

- 域：新增 `ui/battle/detail_hint.gd`；`ui/main.gd::_show_term` 守卫；`ui/touch_input.gd` 的单击／双击／长按分类（新常量 `DOUBLE_TAP_SECONDS`＝0.30）；
  迁移 `_status_control`、`_relic_row`、`_sync_enemy_intent_icons` 的悬停连线到 `attach`。
- 依赖表：`ui/battle/detail_hint.gd`、`ui/main.gd`（上列函数）、`ui/touch_input.gd`、`tests/touch_ui_cases.gd`、`tests/display_ui_cases.gd`；`docs/design/input-controls.md`。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite touch,display,status,keyboard`；`& tools/check-docs.ps1`。

```gherkin
功能: 触屏单击看详情、双击执行
  场景: 单击操作件（正例）
    当 手指在结束回合上轻点一次并松开
    那么 显示结束回合详情，回合未结束，快照不变
  场景: 双击操作件（正例）
    当 0.30 秒内在结束回合上轻点两次
    那么 结束回合提交一次
  场景: 间隔过长（最近反例）
    当 两次轻点间隔 0.35 秒
    那么 两次都只显示详情，不提交
  场景: 长按（边界）
    当 在结束回合上按住 0.4 秒后松开，再立即轻点
    那么 只显示详情，不提交
  场景: 信息件
    当 轻点我方状态图标
    那么 显示该状态详情；拖牌经过意图图标时不显示意图详情
```

#### 片四：立绘列（依赖片二、三）

- 域：`ui/shell/body_sidebar.gd`／`.tscn`（满高立绘、「+」、删四区角标文字）；`ui/main.gd::_sync_hero_stage_meters`、`_sync_stage_meter`（改写快感／捕缚行）、
  `_build_resource_bar` 中左栏资源框的删除、`_dwell_body_overlay` 的停留目标；`ui/battle/body_overlay.gd` 的 `detail_rect`／`card_rect`（不盖立绘列）。
- 依赖表：上列文件；`tests/body_layout_ui_cases.gd`、`tests/guard_ui_cases.gd`、`tests/hero_art_ui_cases.gd`、`tests/ui_smoke.gd`（`inspect_body`、`reveal_body`）；
  `docs/spec/release-interface.md`（第 11.3 节点名段落）、`docs/spec/battle-ui-dependencies.md`。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite body_layout,guard,hero_art,display,interface,touch,keyboard,equipment_complete,special_equipment`；`& tools/check-docs.ps1`。

```gherkin
功能: 立绘列
  场景: 开局（正例）
    那么 立绘列满高显示大立绘，战斗区另有人像，两幅同时可见；不存在 BodyBadge 文字与 MainResourcePanel
  场景: 快感为 0（边界）
    假如 快感 0、无捕缚
    那么 快感行与捕缚行都隐藏；快感升到 1 时快感行出现并显示 1
  场景: 「+」（正例）
    当 点「+」
    那么 打开详情层浏览模式，详情层不覆盖立绘列，快照不变
  场景: 拖牌到捕缚行（最近反例）
    假如 存在捕缚
    当 把非捕缚目标牌拖到捕缚行松手
    那么 不提交；捕缚目标牌拖到同处提交一次
```

#### 片五：战斗区（依赖片二、三）

- 域：`ui/main.gd::_battle_scene`、`_place_enemy_row`、`_status_strip`（两排状态的放置）、`_sync_enemy_select`（名字条改选中环）、`_speech_bubble`、`_npc_speech_bubble`；
  人像位移（`ui/shell/game_layout.gd::hero_portrait` 的放置矩形改由 `hero_rect` 给出）；地面格与墙（新 `ui/battle/wall_marker.gd`，只绘制）；能力球（新 `ui/battle/power_orbs.gd`，呈现者）。
- 依赖表：上列文件；`tests/hero_art_ui_cases.gd`、`tests/enemy_ui_cases.gd`、`tests/wall_ui_cases.gd`、`tests/card_power_ui_cases.gd`、`tests/display_ui_cases.gd`；`docs/spec/release-interface.md`。
- 不得：改 `ui/arena.gd::configure_hero` 的姿势与差分规则；用本地化文本判断贴墙。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite hero_art,enemies,wall,card_power,status,display,interface,touch`；`& tools/check-docs.ps1`。

```gherkin
功能: 距墙可视化
  场景: 向墙移动（正例）
    假如 距墙 3 格
    当 提交向墙移动 2 格
    那么 人像中心左移 2 个 wall_step，地面格高亮移到第 1 格，快照只经该指令改变
  场景: 遗物视为贴墙（最近反例）
    假如 持有视为贴墙的遗物、距墙 2 格
    那么 人像仍画在第 2 格，详情写「视为贴墙」
  场景: 无墙（边界）
    那么 不画墙与地面格，人像在第 2 格位置

功能: 能力球与敌人
  场景: 能力散布
    假如 打出 3 张能力
    那么 3 个球按预设角前 3 个位置出现；第 9 张（桌面）时出现「+n」球
  场景: 敌名
    那么 常态不显示敌名；悬停敌人显示含名字的详情；选中的敌人脚下有选中环
  场景: 台词
    当 敌人 2 说话
    那么 气泡尾巴指向敌人 2 立绘顶边中点，气泡在 stage 内
```

#### 片六：顶栏与设置迁入（依赖片二）

- 域：`ui/shell/header.gd`／`.tscn`（隐藏层数、先后手、警戒、距墙文字；道具图标行；三个导航图标；节点名 `OpenItems`、`OpenDeck`、`OpenMap`、`OpenMenu` 保留）；
  新 `ui/battle/nav_icons.gd`（地图、卡组、设置三个代码绘制的矢量图标）；`ui/main.gd::_relic_row`（宿主移到 `relics`）、`_feedback_entry`（移入菜单）、`_menu_drawer`、`_drawer_key_hit`。
- 依赖表：上列文件；`tests/interface_ui_cases.gd`、`tests/service_ui_cases.gd`、`tests/item_inventory_ui_cases.gd`、`tests/display_ui_cases.gd`、`tests/route_ui_cases.gd`；`docs/design/input-controls.md`、`docs/spec/release-interface.md`、`docs/spec/run-review.md`（入口位置）。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite interface,services,items,display,route`；`& tools/check-docs.ps1`。

```gherkin
功能: 顶栏与设置
  场景: 战斗常态（正例）
    那么 顶栏不显示层数、先后手、警戒度、距墙文字与教程书；道具每件一个图标；地图、卡组、设置三个图标
  场景: 设置菜单（正例）
    当 点设置图标
    那么 菜单抽屉含教程、行动日志、存档、本局回顾、种子、问题与建议、重开
  场景: 地图页（最近反例）
    当 离开战斗进入地图
    那么 警戒度与层数照旧显示
  场景: 存档失败（边界）
    假如 存档失败
    那么 设置图标显示为危险色
```

#### 片七：底部与手牌持握（依赖片二、三）

- 域：`ui/main.gd::_build_resource_bar`、`_refresh_resource_section`、`_resource_presentation_key`（能量、牌堆、结束回合两行、投降、缎带框的显示条件）、`_hand_place_row`；
  `ui/mana_flask.gd::build`（动态魔瓶块＋存取面板，控件名保留）；`ui/battle/hand_fan.gd`（第 6 节参数）；`ui/keyboard_input.gd::refresh_hints`（角标只留手牌与结束回合）。
- 依赖表：上列文件；`tests/mana_flask_ui_cases.gd`、`tests/interface_ui_cases.gd`、`tests/keyboard_ui_cases.gd`、`tests/casting_ui_cases.gd`、`tests/display_ui_cases.gd`；`docs/design/input-controls.md`、`docs/spec/release-interface.md`。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite consumables,interface,keyboard,display,casting,services,card_power`；`& tools/check-docs.ps1`。

```gherkin
功能: 底部
  场景: 缎带框（正例）
    当 选中一张法术卡
    那么 缎带框出现并显示施法成功率；成功率低于 50% 时字为危险色
  场景: 非法术卡（最近反例）
    当 选中一张攻击卡
    那么 缎带框不出现
  场景: 魔瓶
    当 点瓶身，再点存入
    那么 魔力数值与液面同帧更新，次数点阵减一；点面板外只收起面板
  场景: 十张手牌（边界）
    假如 手牌 10 张
    那么 每张至少露出卡宽的 38% 以上且不越过牌堆；悬停任一张时整张在画布内
  场景: 结束回合
    那么 结束回合键显示「结束回合」与「第n回合」，英文显示「End Turn」与序数「Nth Turn」
```

#### 片八：环形行动树（依赖片二、十）

- 域：新增 `ui/battle/action_tree.gd`（圆钮、两圈节点、连线、分段动画、节点池、焦点导航）、`ui/battle/radial_layout.gd`（纯函数）、`ui/battle/motion_trail.gd`；删除 `ui/battle/action_menu.gd`；
  `ui/main.gd::_build_action_rail`、`_set_action_menu`、新 `_set_action_tree_category`、新 `_set_attack_form`、`_action_presentation_key`、`_action_key_hit`、`_basic_action_tile` 及文字助手、
  `_posture_controls`、`_wall_controls`、`_posture_layout`、`_posture_presentation_key`、`_posture_key_hit`；`ui/battle/action_icons.gd::TEXTURES`（类图标、魔女部位）；
  `ui/quick_release_bar.gd::build`（产出挣脱叶行）；`ui/keyboard_input.gd::handle` 的树焦点导航与 `flip` 去掉形态切换；设置抽屉「减弱动效」改名。
- 依赖表：上列文件；`tests/basic_attack_ui_cases.gd`、`tests/keyboard_ui_cases.gd`、`tests/wall_ui_cases.gd`、`tests/action_copy_ui_cases.gd`、`tests/display_ui_cases.gd`、`tests/ui_smoke.gd`（`action_button`、`drag_control_to` 先经真实输入展开树与类）、`tests/architecture_cases.gd`；
  `docs/spec/release-interface.md`、`docs/spec/response-pipeline.md`（节键 `actions`／`posture` 与「减弱动效」范围）、`docs/design/input-controls.md`；本地化表中 `ui.settings.reduced_card_motion` 的三语文本。
- 不得：新增或删除候选；隐藏不可用的行动；树开合改变快照。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite basic_attacks,action_copy,keyboard,display,interface,wall,status,pressure,touch,card_power,exploration,casting,guard,slip_motion,home`；`& tools/check-docs.ps1`。

```gherkin
功能: 默认只展开里圈
  场景: 点圆钮（正例）
    当 真实点击行动圆钮
    那么 依次经过 moving、inner 到 open，只有里圈节点可见，每段不超过 120 毫秒，快照不变
  场景: 点类（正例）
    当 再点「攻击」
    那么 只出现攻击的外圈，每种形态一叶，节点不重叠、不越出 tree_bounds
  场景: 一次展开两圈（边界）
    假如 设置「一次展开两圈」打开
    当 点圆钮
    那么 同一次点击里先展开里圈、再展开全部外圈
  场景: 飞行中点击（最近反例）
    当 外圈段进行中点击尚未到位的叶位置
    那么 不触发任何叶

功能: 自身与形态
  场景: 自身类直接执行
    当 展开「自身」后点深呼吸
    那么 提交一次，树收起，不出现滤镜与停放节点
  场景: 形态叶
    当 展开「攻击」后点「肘击·连击」
    那么 attack_forms 中 strike 为 1，进入选目标态；费用与随机不变
  场景: 减弱动效
    假如 开启「减弱动效」
    那么 点圆钮当帧为 open，无残影节点；设置名显示为「减弱动效」
```

#### 片九：选目标态（依赖片八）

- 域：新增 `ui/battle/battle_filter.gd`（压暗层、从中心展开、抬层）；`ui/main.gd::_battle_filter_sync`（新）、`_dismiss_top_layer`、`_notification`；
  `ui/keyboard_input.gd::select_attack`、`mouse_target`、`cancel`；`ui/quick_release_bar.gd::select`、`toggle`；`ui/drag_targets.gd::highlight`（抬层标记）。
- 依赖表：上列文件；`tests/keyboard_ui_cases.gd`、`tests/target_sidebar_ui_cases.gd`、`tests/basic_attack_ui_cases.gd`、`tests/touch_ui_cases.gd`、`tests/display_ui_cases.gd`；
  `docs/spec/release-interface.md`、`docs/spec/battle-ui-dependencies.md`、`docs/design/input-controls.md`。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite keyboard,targeting,basic_attacks,touch,display,interface,exploration,casting,body_layout`；`& tools/check-docs.ps1`。

```gherkin
功能: 选目标态
  场景: 点肘击叶（正例）
    当 展开攻击后点肘击
    那么 同一帧内树隐藏、圆钮在 action_orb、停放节点在 park；滤镜覆盖 filter 且不覆盖 portrait_column；合法敌人在滤镜上方并描边
    当 点敌人 2
    那么 经 command_router 对敌人 2 提交一次，回到常态
  场景: 取消（最近反例）
    当 停放后依次试 Esc、返回键、点滤镜空白、再点停放节点
    那么 每次都回到常态，快照不变，不发指令
  场景: 滤镜展开（边界）
    那么 滤镜从中心展开不超过 90 毫秒；减弱动效时当帧完整
  场景: 挣脱
    当 点挣脱的手胸叶，再点一张挣扎牌
    那么 对手胸当前装备提交一次，回到常态
  场景: 版本变化
    假如 停放期间视图版本变化
    那么 回到常态
```

#### 片十：设置键与键位表（持久化面；可与片一、二、三、十二并行）

- 域：`ui/key_bindings.gd`（`ACTIONS` 新增第 8.1 节条目、`_read_bindings` 迁移规则、未绑定、`pin`／`pinned_category`、`version`、键位页「清除」按钮）；
  `ui/display_settings.gd`（`action_tree_both_rings` 读写）；`ui/main.gd` 设置抽屉 `ActionTreeBothRings` 复选框。
- 依赖表：上列文件；`tests/keyboard_ui_cases.gd`、`tests/display_ui_cases.gd`（设置项）、`tests/home_persistence_ui_cases.gd`、`tests/persistence_cases.gd`（旧目录导入）；`docs/design/input-controls.md`、`docs/spec/save-fixed-points.md`（「旧目录导入」键位一句）。
- 不得：改动现有条目的默认键；改 `display/reduced_card_motion` 键名。
- 门禁：`& tools/check.ps1 -Suite runner,architecture,persistence -UI -UISuite keyboard,display,home_persistence`；`& tools/check-docs.ps1`。

```gherkin
功能: 键位迁移
  场景: 旧文件（正例）
    假如 一份旧版键位文件把肘击改成了 Q、没有任何 leaf_ 与 pin_ 条目
    当 启动
    那么 肘击仍是 Q，新增条目取默认组合键，hold_end 保留
  场景: 默认撞键（边界）
    假如 旧文件把「地图」改成了 Ctrl+W
    那么 leaf_wall_toward 记为未绑定，地图仍是 Ctrl+W
  场景: 非法条目（最近反例）
    假如 文件中某条目含 Esc
    那么 整表丢弃，全部取默认
  场景: 设置键
    当 勾选「一次展开两圈」后重启
    那么 读回为真；文件中该键为非布尔时读回为假
```

#### 片十一：钉组与叶快捷键（依赖片八、十）

- 域：`ui/keyboard_input.gd::trigger_leaf`（新，唯一触发入口）、`ui/keyboard_input.gd::handle` 的 `pin_*` 与 `leaf_*` 分支；`ui/battle/action_tree.gd` 的右键钉住、图钉与 1…n 角标、叶上键位角标。
- 依赖表：上列文件；`tests/keyboard_ui_cases.gd`、`tests/basic_attack_ui_cases.gd`；`docs/design/input-controls.md`。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite keyboard,basic_attacks,home,wall,pressure`；`& tools/check-docs.ps1`。

```gherkin
功能: 钉组
  场景: 右键钉住（正例）
    当 展开树后右键「攻击」，收起树，按 Alt+2
    那么 攻击类第 2 片叶进入选目标态；重启后钉住的类仍是攻击
  场景: 钉组越界（最近反例）
    假如 钉住「挣脱」（4 叶）
    当 按 Alt+5
    那么 无效果，快照不变
  场景: 叶键（正例）
    当 按 Ctrl+Q
    那么 深呼吸提交一次，树不展开
  场景: 不存在的叶（边界）
    假如 小魔女
    当 按 Ctrl+Z
    那么 无效果
```

#### 片十二：界面换色（可与片一、二、三、十并行）

- 域：`ui/visual_theme.gd::palette`、`ui/visual_theme.gd::controls(palette)`；`ui/main.gd::_apply_character_palette`、`palette_id`；战斗页已有呈现者（`ui/battle/body_overlay.gd`、`ui/battle/action_icons.gd`）改读配色；
  `ui/home_screen.gd`（切换角色时预览）。后续片新写的战斗页代码直接读 `palette`。
- 依赖表：上列文件；`tests/display_ui_cases.gd`（配色与对比度）、`tests/home_ui_cases.gd`、`tests/architecture_cases.gd`（颜色字面量源文本检查）；`docs/spec/battle-ui-dependencies.md`、`docs/guide/` 下界面配色说明（如有）。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite display,home,interface`；`& tools/check-docs.ps1`。

```gherkin
功能: 逐角色配色
  场景: 原角色开局（正例）
    那么 palette_id 为 original，战斗背景为 #38292b，正文对背景对比度不低于 4.5
  场景: 小魔女读档（正例）
    当 读取小魔女存档
    那么 palette_id 为 witch，第 10.3 节各文字组合不低于 4.5，可选目标描边对滤镜后背景不低于 3
  场景: 同角色重复渲染（最近反例）
    当 同一局内连续渲染 10 次
    那么 _apply_character_palette 只执行一次
  场景: 未知角色（边界）
    假如 character_id 为未登记值
    那么 回落原角色配色
```

#### 片十三：收尾与验收线（依赖片一、四至九、十一、十二）

- 域：删除 `battle_metrics` 旧键；`docs/spec/battle-ui-dependencies.md` 收为索引；`docs/spec/release-interface.md` 被取代段落改写或删除；`battle_info_budget` 改为按第 2.3 节验收线判定。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite display,interface,body_layout,basic_attacks,keyboard,touch,guard,consumables`；`& tools/check-docs.ps1`；
  合入后 `& tools/check.ps1 -Suite recipe -TimeoutSeconds 1800`。

```gherkin
功能: 信息减量
  场景: 改后（正例）
    那么 常驻文字字数 ≤ 改前 × 0.40，常驻控件数 ≤ 改前 × 0.60，界面框面积 ≤ 15% 且 ≤ 改前 × 0.5
  场景: 规则信息仍可达（最近反例）
    当 逐个悬停或触屏单击第 2.2 节中隐藏或迁出的项
    那么 每项的规则数字都能在详情、设置菜单或地图页取得
```

完成定义（每片）：列出的门禁 `PASS`、`summary.json` 为 `status=passed` 且非 `source_changed`；每个 Gherkin 场景有断言，同一功能的正例、最近反例、边界在同一测试方法里；
清洁者报告写明域；加固按协调者选档完成或经批准跳过；第 11.3 节点名段落同批改写。未完成：任何门禁未跑或红、生成物手改、旧控件仍被调用、新控件绕过 `command_router`、
测试经隐藏控件 `pressed.emit()` 通过、树或选目标态开合改变快照、键位文件读取让旧文件的自定义键丢失。

加固输入域（供协调者选档后展开）：角色 {原角色, 小魔女}；相位 {battle, prepare, rest, prison}；姿势 {站, 坐, 躺, 墙边坐}；距墙 {0, 1, 4, 7, 无墙}；
叶可用性 {全可用, 能量不足, 部位被缚, 次数用尽}；令牌 {桌面, 粗粒度}；输入 {鼠标, 键盘, 触屏单击, 触屏双击, 长按}；动效 {常规, 减弱}；一次展开两圈 {关, 开}；
键位文件 {无, 旧版, 新版, 非法}；敌人数 {1, 2, 3}；能力数 {0, 3, 9}；捕缚 {无, 有}；语言 {简体中文, English, 日本語}。

### 11.3 契约改写清单

| 文件与段落 | 处理 | 切片 |
| --- | --- | --- |
| `docs/spec/release-interface.md`「场景结构」立绘坞与左栏三框几何 | 改为立绘列、顶栏、底部与区划 v2 | 片四、六、七 |
| 同上「界面状态」详情层打开方式 | 改为「+」；停留目标改为「+」 | 片四 |
| 同上「身体入口、区域与详情卡」「耐久条与严密度显示」 | 删四区角标常驻文字；详情层不盖立绘列 | 片四 |
| 同上「行动菜单（行动页／挣脱页）」整段 | 取代为行动圆钮、环形树与选目标态 | 片八、九 |
| 同上「捕缚条接收拖牌」 | 改为立绘列捕缚行＋详情层捕缚行 | 片四 |
| 同上「输入域」 | 改为第 4、7.6、8 节 | 片三、八、十一 |
| `docs/spec/response-pipeline.md` 节键表 `actions`、`posture`、`resources`、`body_bar`；「减弱卡牌动效」段 | 键内容随树与底部改写；改名「减弱动效」并写入新覆盖范围 | 片四、七、八 |
| `docs/spec/battle-ui-dependencies.md` | 第 11.4 节条目 | 片二至十三 |
| `docs/design/input-controls.md` 第 2、5 节 | 圆钮、触屏单击／双击、钉组、叶键、角标、减弱动效 | 片三、七、八、十、十一 |
| `docs/spec/save-fixed-points.md`「旧目录导入」 | 键位文件按新读取规则导入 | 片十 |
| `docs/spec/run-review.md` 入口位置 | 战斗内入口改为设置菜单 | 片六 |

### 11.4 依赖边（`docs/spec/battle-ui-dependencies.md` 的待改条目；本方案不改该文件）

「已落地文件」表待改：

| 文件 | 改动 |
| --- | --- |
| `ui/battle/action_menu.gd` | 删除行（片八） |
| `ui/battle/action_tree.gd` | 新增：行动树呈现者；只调用 `ui/main.gd` 交来的 `on_leaf`、`on_category`、`on_pin`、`dismiss` 回调 |
| `ui/battle/radial_layout.gd` | 新增：纯静态布局函数 |
| `ui/battle/motion_trail.gd` | 新增：残影与拉伸，只绘制 |
| `ui/battle/battle_filter.gd` | 新增：压暗层、展开与抬层 |
| `ui/battle/detail_hint.gd` | 新增：详情连线助手 |
| `ui/battle/nav_icons.gd` | 新增：地图、卡组、设置矢量图标，只绘制 |
| `ui/battle/power_orbs.gd` | 新增：能力球呈现者；行由 `ui/main.gd` 交入 |
| `ui/battle/wall_marker.gd` | 新增：墙与地面格，只绘制 |
| `ui/battle/battle_metrics.gd` | 区划键换为第 3.2 节；新增 `hero_rect` |
| `ui/battle/hand_fan.gd` | 第 6 节持握参数 |

「允许的依赖边」新增：

| 从 | 到 | 说明 |
| --- | --- | --- |
| `ui/main.gd` | `ui/battle/action_tree.gd`、`ui/battle/battle_filter.gd`、`ui/battle/detail_hint.gd`、`ui/battle/power_orbs.gd`、`ui/battle/wall_marker.gd` | 节构建器调用呈现者（替换到 `ui/battle/action_menu.gd` 的边） |
| `ui/battle/action_tree.gd` | `ui/battle/radial_layout.gd`、`ui/battle/motion_trail.gd`、`ui/battle/action_icons.gd`、`ui/visual_theme.gd` | 布局、动画、图标、配色 |
| `ui/shell/body_sidebar.gd`、`ui/shell/header.gd`、`ui/mana_flask.gd` | `ui/battle/detail_hint.gd` | 常驻控件挂详情 |
| `ui/shell/header.gd` | `ui/battle/nav_icons.gd` | 导航图标 |
| `ui/battle/battle_filter.gd`、`ui/battle/power_orbs.gd`、`ui/battle/wall_marker.gd`、`ui/battle/nav_icons.gd` | `ui/visual_theme.gd` | 配色 |
| `ui/home_screen.gd` | `ui/visual_theme.gd` | 角色配色预览 |

「禁止的边」新增：`ui/battle/radial_layout.gd` → 任何控件或 View；`ui/battle/action_tree.gd`、`ui/battle/battle_filter.gd`、`ui/battle/detail_hint.gd`、`ui/battle/power_orbs.gd` → `ui/target_queries.gd`、`ui/command_router.gd`、`ui/key_bindings.gd`、core、data；
任何文件为战斗页常驻控件设 `tooltip_text`（判据：`tests/architecture_cases.gd` 方向判据加源文本检查，片三落地）。

「写入面」改写为第 9.2 节表；「Esc 与安卓返回键」层序改为第 9.3 节；新增持久化写入面（第 8.3 节）。

## 12. 待人裁定（仍未定的项）

已被裁定覆盖并从本表删除：里圈外圈的出现方式、叶的粒度、滤镜范围与过程、停放位置、自身行动、触屏区分、左下坞各元素去向、立绘合并、教程等迁出、减弱动效、敌名、行动快捷键（理解见第 8 节，下表第 2、3 项待确认）。

| # | 问题 | 选项 | 推荐与理由 | 影响 |
| --- | --- | --- | --- | --- |
| 1 | 草图顶栏「生命＋护甲」：现有规则没有主角生命与护甲（`GameView` 无此字段） | A 保留槽位、暂不显示，规则加入后再接；B 把快感移到这里（立绘列底部只留捕缚）；C 删掉该槽 | **A**：AGENTS 禁止为展示伪造状态；位置先留，版面不变 | 片六 |
| 2 | 现有 Z／X／V／F 与「默认都是组合键」 | A 现有 `strike`／`heavy`／`kick`／`fireball` 条目并入对应形态 0 的叶条目（保留 Z／X／V／F 与玩家已改的键），其余叶默认组合键；B 两套并存（类型键＝当前首个可用形态，叶键＝确切形态）；C 全部改为组合键，取消 Z／X／V／F | **A**：一个叶只有一条键位路径，老玩家的键不丢；与原话「都是组合键」的差别只在这 4 个已有键 | 片十、十一 |
| 3 | 钉组的理解 | A 第 8 节：右键类节点或其叶＝把 Alt+1…8 钉到该类，钉住持久化；B 右键某片叶＝把该叶加入下一个空钉组槽（逐叶钉）；C 只能右键类节点 | **A**：对应原话「这一页的快捷键归属」，一个动作即可整类切换；逐叶需求已由叶键覆盖 | 片十一 |
| 4 | 选目标态里触屏点合法目标 | A 单击即提交（双击已在点叶时做过）；B 也要双击 | **A**：选目标本身就是确认步骤，再要双击会让一次攻击需要四次点按 | 片三、九 |
| 5 | 角色状态抽屉（原顶栏 `OpenStatus`）的触屏入口 | A 进设置菜单（桌面 S 键照旧）；B 我方状态行末尾加「全部」球；C 只留 S 键（触屏无入口） | **A**：不增加常驻控件；触屏仍可达 | 片六 |
| 6 | 静止手牌是否允许下缘低于画布 | A 允许（静止 0.82 倍，约 19% 卡高在画布外，悬停或单击时整张抬起）；B 不允许，手牌带上移到 y 648 起（与草图不符）；C 静止缩到 0.70 全部可见 | **A**：与草图的手牌带高度一致，符合真实持牌的遮挡；卡面正文在放大时完整可读 | 片七 |
| 7 | 静止手牌是否压缩卡面 | A 不改（非目标）；B 静止只露卡名、费用与插画 | **A**：卡面正文是出牌依据；如仍觉得密再单独立片 | 后续 |
| 8 | 角色主题色的来源 | A 取立绘主色相（原角色 350° 玫瑰粉、小魔女 262° 紫罗兰），按第 10.2 节派生；B 由人指定两个主题色，派生规则不变 | **A**：现有数据里没有主题色，立绘色相最能代表角色；人如另有偏好只需换色相，表与对比度按同规则重算 | 片十二 |

## 13. 示意图

逻辑画布 1600×900 绘制、按视口缩放；2400×1080 带左右留边与粗粒度令牌。局面：原角色站立、距墙 2 格、2 名敌人、能力 5 张、道具 3 件、遗物 3 个；
常态图同时画出缎带框（实际只在选中法术卡时出现）。行动树按第 7.3 节：里圈四类；外圈图为展开「攻击」（站姿 7 个形态叶）。配色为第 10.2 节原角色配色。

| 视口 | 常态 | 行动树：里圈 | 行动树：展开外圈 | 选目标：停放＋滤镜 |
| --- | --- | --- | --- | --- |
| 1920×1080 | [常态](battle-rewrite-v2/1920x1080-idle.svg) | [里圈](battle-rewrite-v2/1920x1080-inner.svg) | [外圈](battle-rewrite-v2/1920x1080-outer.svg) | [选目标](battle-rewrite-v2/1920x1080-target.svg) |
| 1280×720 | [常态](battle-rewrite-v2/1280x720-idle.svg) | [里圈](battle-rewrite-v2/1280x720-inner.svg) | [外圈](battle-rewrite-v2/1280x720-outer.svg) | [选目标](battle-rewrite-v2/1280x720-target.svg) |
| 2400×1080 | [常态](battle-rewrite-v2/2400x1080-idle.svg) | [里圈](battle-rewrite-v2/2400x1080-inner.svg) | [外圈](battle-rewrite-v2/2400x1080-outer.svg) | [选目标](battle-rewrite-v2/2400x1080-target.svg) |

示意图只表达区划与树形，不是美术稿；文字标签是图注，不是界面文案。与人的草图并排的对照图与 PNG 预览不入库，随规划报告交协调者。

## 14. 验收流程（验收者，像人一样操作）

前置：独立 APPDATA；按锁协议启动窗口模式 Godot；不得用测试替身直接调函数。三种视口各走一遍：1920×1080、1280×720、2400×1080（2400×1080 另以触屏事件重走带 ★ 的步骤）。
每步截图 `<视口>-<步骤号>-<名称>.png`；结论逐视口逐步写通过、失败或未验证；桌面触屏模拟不得写成安卓真机验收。

1. 开局第一场战斗：截图与第 13 节常态图对照——立绘列满高与人像同时可见；顶栏无层数、先后手、警戒度；遗物一排在顶栏下方左侧；右列自上而下为圆钮、结束回合（含「第n回合」）、投降。
2. ★ 信息件：悬停（触屏单击）能量、快感行、状态、能力球、意图、敌人，各出现详情；敌人详情含名字；点别处收起；快照不变。
3. ★ 操作件：触屏单击结束回合只出详情；0.30 秒内双击才结束回合；长按 0.4 秒只出详情。
4. ★ 行动树：点圆钮，目视移动与里圈两段且有拖尾，只有里圈；点「攻击」出外圈，每种形态一叶；点「自身」改出自身外圈。
5. 设置打开「一次展开两圈」，再点圆钮：同一次点击里先里圈后外圈全部出现；重启后设置仍在。
6. ★ 选目标：点肘击叶，确认无树动画、滤镜从中心展开且不盖立绘列、肘击停在战斗区顶部居中偏上、圆钮已回原位；点敌人，核对能量与敌人生命变化后回到常态。
7. ★ 取消：再次进入选目标态，依次用 Esc（触屏用返回键）、点空白、再点停放节点取消，每次确认回到常态且无变化。
8. ★ 自身：点「自身」→ 深呼吸，确认直接提交、无滤镜。
9. ★ 挣脱：点挣脱的手胸叶，再点一张挣扎牌，确认对手胸装备生效。
10. ★ 距墙：向墙移动，确认人像向墙平移、地面格高亮随之变化；人像详情写距墙全文。
11. ★ 魔瓶：确认魔力数值在瓶上方、液面随魔力变化；点瓶身存入、取出各一次；点面板外只收起面板。
12. ★ 缎带框：选中一张法术卡，缎带框出现；选中攻击卡时不出现；把成功率压低时字变红。
13. ★ 身体：点「+」打开详情层，确认不遮立绘列；按 B 收起。
14. 快捷键（桌面）：右键「攻击」钉住，收起树按 Alt+1 进入第一片攻击叶的选目标态；按 Ctrl+Q 深呼吸直接提交；在键位页把某叶改为已占用的键，看到冲突提示且未改。
15. 减弱动效：设置名为「减弱动效」；开启后点圆钮树当帧出现，选叶后滤镜当帧完整。
16. 换色：原角色与小魔女各开一局，截图对照第 10.2 节配色；主页切换角色时配色随之预览。
17. 台词：敌人说话时气泡在其头顶；主角说话时在人像头顶。
18. 2400×1080：确认令牌为粗粒度（圆钮、节点、牌堆命中区 ≥ 96 逻辑像素），树不越出画布，两侧留边内无控件被裁切。

片十三的 `battle_info_budget` 判第 2.3 节三条验收线；验收者在报告中引用该运行号，不另行目测计数。

## 15. 复杂度标记与假设（交协调者）

标记 `needs-human-review`：新增 `ui/battle/` 下九个文件与依赖边；键位文件读取规则变化（持久化迁移）；手感（动画、滤镜、双击）无法只靠 Gherkin 覆盖；
第 8 节快捷键是需人确认的理解；第 12 节 8 个待裁项中第 1、2、3、6 项决定片六、七、十、十一的接口。

假设（可能爆雷）：

- 第 2.2 节改前与改后数字是静态估计；控件数估计 59% 贴近验收线，实测不过线时按第 2.2 节末的两条退路交协调者，不改比例。
- 双击判定放在 `ui/touch_input.gd` 一处即可覆盖手牌、树叶、结束回合与魔瓶面板；若 Godot 原生拖放在手牌上吞掉第二次按下，手牌双击改为在 `ui/card_interaction.gd` 判定，仍只一处。
- 人像位移只改放置矩形，不影响 `ui/arena.gd` 的姿势切换与驷马缚专图；距墙超过 4 格的局面极少，按 4 画、详情写实数。
- 静止手牌下缘低于画布时，Godot 的输入命中按控件矩形计算，画布外部分不可点不影响操作；悬停放大的抬起量按新缩放重算。
- 树层的透明输入层不吞拖牌（树展开时开始拖牌即收起树）。
- `ui/key_bindings.gd::match_key` 按键码全等匹配，组合键与单键互不干扰（现有 Shift+Tab 已是此用法）。
- 战斗页配色改读 `palette` 后，非战斗页仍用常量；同一抽屉在战斗内外配色可能不同，片十二只保证战斗页与主页一致。
