# 战斗界面第二版方案：按人的草图改版——立绘列与人像并存、顶栏图标、行动树、快捷键与逐角色换色

状态：**部分落地**（规划者契约：方案、切片、Gherkin、验收流程与依赖草案；不代表当前界面契约）。
日期：2026-12-10（同日按人的草图与逐条裁定修订两次：第二次写入修订稿待裁项的裁定与晚到裁定）。标记：`needs-human-review`（新增 `ui/battle/` 模块与依赖边；
键位文件读取规则变化属持久化迁移；第 12 节仍有待裁项）。
域：`spire-godot/ui/` 战斗页表现层（`ui/main.gd` 战斗相关节、`ui/battle/`、`ui/shell/`、`ui/mana_flask.gd`、`ui/quick_release_bar.gd`、
`ui/keyboard_input.gd`、`ui/key_bindings.gd`、`ui/target_queries.gd`、`ui/command_routes.gd`（仅第 11.2 节八三的待批删除）、`ui/display_settings.gd`、`ui/visual_theme.gd`、`ui/drag_targets.gd`、`ui/touch_input.gd`），
以及配色令牌层迁移涉及的 `ui/` 绘制代码（第 10.4 节清单）。
现行界面契约仍以 `docs/spec/release-interface.md`、`docs/spec/response-pipeline.md`、`docs/spec/battle-ui-dependencies.md` 为准；
每个切片落地时由实现者同批改写第 11.3 节点名的契约段落。

路径约定：不带 `spire-godot/` 前缀的 `ui/`、`tests/`、`tools/`、`core/`、`data/` 路径均相对 `spire-godot/`。
示意图在 [battle-rewrite-v2/](battle-rewrite-v2/) 目录（第 13 节）。

## 0. 依据与范围

- **版面以人画的草图为准**（2026-12-10 最新版）。草图读出的版面：左列满高立绘（右上角「+」，底部「快感」「捕缚」两行）；
  立绘列右侧是顶栏（中右「道具」图标，右端「地图」「卡组」「设置」三个图标；草图左端的「生命＋护甲」槽已由人裁定删除，主角没有生命与护甲）；遗物一排在顶栏下方左侧；
  战斗区左「人像」、右「敌人」，二者下方各一排状态；能力球散布在人像周围；手牌带上方居中是施法成功率缎带框（只在选中法术卡时出现）；
  底部左侧能量圆章，其下魔力数值与魔瓶；手牌带左下内嵌抽牌堆、右下内嵌弃牌堆；右侧自上而下是行动菜单圆钮、结束回合、投降。
- **人的逐条裁定**（2026-12-10，含修订稿待裁项的裁定与晚到裁定）已全部写进正文；第 12 节只保留仍未定的项。被裁定推翻的旧推荐
  （立绘合并为一幅、自动三段展开两圈、每个行动类型一叶并在停放处切形态、停放在立绘列右缘、触屏长按看详情、0.30 秒计时双击、
  钉组 Alt+1…8、「生命＋护甲」槽、能量与牌堆贴手牌两端、投降进菜单、以立绘色相定主题色）已从正文删除。
- 仍然有效的早先要求：处理排布过密；改善手感；安卓兼容。
- **范围**（人原话「这次基本算重构了，一定会动底层」）：界面底层——主题与配色令牌、区划、输入分类——可以重构；
  规则内核、`data/`、存档语义与指令路由不改，只消费现有查询与提交入口（`ui/command_router.gd::emit`、`ui/target_queries.gd`、`ui/main.gd::_submit`）；
  实现中发现必须动这些时，先列给人。
- 第一版方案 `docs/record/proposals/battle-rewrite.md` 已落地区划令牌、身体折叠与详情层、行动菜单、手牌扇形；其中「舞台、顶栏与坞」一片未实现，由本方案取代。
- 人已批准的新增持久化面：行动树「默认展开行动」设置键；快捷键键位（钉住的类与逐叶键位）；「减弱卡牌动效」改名「减弱动效」（玩家可见文案变化）。
  其余仍不在授权内：改 `core/`、`content/`、`data/` 语义；新运行时依赖；新增 `GameView` 字段；数值与玩法。

## 1. 目标与非目标

目标（按优先级）：

1. **常驻信息可量化地减少**：第 2 节口径下，常驻文字字数降到改前的 40% 以下，常驻控件数降到 60% 以下，界面框面积占比降到 15% 以下。
2. **版面与草图一致**：三视口区划（第 3 节）与草图的相对位置一致；示意图与草图并排对照。
3. **行动入口一处**：圆钮展开攻击、施法、解下、自身，牌留在手牌。默认只展开里圈，同场记住上次手动展开的外圈。解下单点进入全身选择，其余类点开外圈。无需选目标的叶确认即执行。
4. **信息一个入口**：桌面悬停与触屏首次点按都只经 `ui/main.gd::_show_term` 显示详情；触屏再点同一项执行（第二次点按即执行，不计时）。
5. **颜色可改**：界面颜色全部从写死改为配色令牌，按角色切换只有一个入口（第 10 节，令牌层是首个实现片）；调亮与逐角色色值待人定。
6. **安卓可用**：所有可点控件命中区不小于令牌 `hit`；动画在 gl_compatibility 渲染器下不依赖着色器；快捷键相关界面在安卓隐藏。

**草图比例**（人原话「mockup是不对比例的，无需较真，主要是我没有用正式的软件画」）：草图只规定元素的相对位置与归属——在哪一侧、挨着谁、上下顺序；
不规定尺寸与比例。尺寸、间距与比例由第 3.2 节区划表按三条依据确定：操作件边长不小于令牌 `hit`（桌面 56、粗粒度 102）；
常驻矩形两两不重叠、全部在 1600×900 逻辑画布内；三视口（1920×1080、1280×720、2400×1080）同一张区划在各自缩放下成立。
与草图并排的对照图（第 13 节）只核对位置关系，不要求像素对齐。

非目标：

- 不改规则判定、候选资格、费用、数值、随机与存档；不新增 `GameView` 字段。
- 不切换 `stretch/aspect`；宽屏仍是第一版待裁项。
- 不改手牌卡面内容（卡名、费用、正文照旧）；静止手牌只缩放、不压缩卡面内容（人已裁定）。
- 不改非战斗页（地图、事件、商店、宝箱、监狱检视）的布局；警戒度只在地图与监狱页显示（现有位置不动）。非战斗页的颜色迁到令牌但取值不变（第 10.4 节）。
- 本轮不定角色主题色的具体色值与对应关系（人原话「先搁置，反正变量化」）。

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
| 7 | 状态 `OpenStatus` | 同上 | 顶栏右 | 2 | 顶栏删除；点任一我方状态球打开全部状态列表（第 5.6 节），S 键照旧 | 0 |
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
| 20 | 我方状态 `StatusIcon_*` | `ui/main.gd::_status_strip` | 舞台人物旁 | 2 图标 | 人像下方一排；点按打开全部状态列表并选中该状态 | 2 图标 |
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
| 34 | 键盘角标 `KeyboardHint` | `ui/keyboard_input.gd::refresh_hints` | 各按钮 | 约 13 字（仅桌面） | 只保留手牌与结束回合；行动树叶上的 Z／X／V／F 与叶键角标只在树展开时显示；安卓不显示（现状已如此） | 单列口径 |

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
- **顶栏**（立绘列右侧）：中右道具图标（每件一个，节点名沿用 `OpenItems` 作容器）；右端「地图」「卡组」「设置」三个代码绘制的矢量图标
  （`ui/battle/nav_icons.gd`，新增）；左段不放控件（草图的「生命＋护甲」槽已删）。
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
| `tree_bounds` | (8, 8, 1584, 884) | 同左 | 行动树可占范围：整张画布四边各留 8，名字条算在内 |
| `tree_center` | (800, 450) | 同左 | 树中心（画布正中） |
| `tree_hit` | 88 | `max(hit, 112)` | 树打开后各节点的命中直径 |
| `tree_radii` | 里圈 142，外圈 262 | 里圈 158，外圈 292 | 第 7.3 节；外圈是起点，叶多时加大 |
| `park` | 中心 (980, 152) | 中心 (880, 165) | 选中节点停放处：战斗区顶部居中偏上 |
| `filter` | (360, 0, 1240, 900) | 同左 | 滤镜：立绘列以外全部区域 |
| `overlay` | (360, 72, 1240, 652) | (360, 108, 1240, 592) | 身体详情层 |

- 判据（片二）：常驻矩形两两不重叠（牌堆在手牌带内除外）、全部在画布内、操作件宽高不小于 `hit`、整树外接圆在 `tree_bounds` 内；
  距墙 0—4 格五个人像位置都满足。示意图生成脚本按同一张表做了这些检查，两套令牌均无冲突（每套 23 个常驻矩形）。
- 尺寸理由（草图不定尺寸，第 1 节）：立绘列宽 360 取画布宽的 22.5%，使 1280×720 下立绘仍有 288 物理像素宽；顶栏高＝`hit`＋两侧各 8（粗粒度 `hit`＋6）；
  手牌带高 176 容下 0.82 倍静止卡面的可见部分（第 6 节）；右列三键宽 116／124，大于 `hit` 以容下「结束回合」四个大字；
  其余操作件取正好 `hit`。尺寸变化只改本表与 `ui/battle/battle_metrics.gd::regions`，不改相对位置。
- 粗粒度停放处左移到 x 880，是为了避开第一个敌人的意图图标（粗粒度意图在 y 118 起）；桌面停放处在战斗区水平中线上。
- 三视口对照：1920×1080 与 1280×720 用桌面列（物理坐标＝逻辑坐标 × 1.20 或 × 0.80）；2400×1080 用粗粒度列（× 1.20＋左侧 240）。
- 被取代的旧键 `hero_stage`、`hero_status`、`action_panel`、`action_menu_button`、`side_dock`、`overlay`（旧值）保留到片十三再删。

## 4. 统一详情入口与触屏「第二次点按即执行」

### 4.1 三类控件

现状有两条显示详情的路：`ui/main.gd::_show_term` 与原生 `tooltip_text`（触屏长按由 `ui/touch_input.gd::show_details` 合成 `mouse_entered`，再用 `tooltip_text` 兜底）。本方案收成一条：
战斗页常驻控件的详情只经 `ui/main.gd::_show_term(anchor, entry)`；新增 `ui/battle/detail_hint.gd::attach(control, entry_fn, kind)` 统一连线，
在控件上写元数据 `detail_kind`；entry 由 `entry_fn` 在显示时现取。

| 类 | 成员 | 桌面 | 触屏 |
| --- | --- | --- | --- |
| 信息件 `info` | 能量、快感／捕缚行、魔力数值、能力球、意图、遗物、敌人生命、人像（距墙与姿势）、敌人（名字） | 悬停显示 | 点按显示（固定，点别处收起） |
| 导航件 `nav` | 地图、卡组、设置、道具图标、「+」、牌堆、魔瓶块、我方状态球、行动圆钮、行动树的类节点 | 单击执行；悬停显示 | 点按即执行（打开抽屉、面板或展开下一层，不是游戏行动）；类节点点按同时显示其定位提示 |
| 操作件 `action` | 手牌、行动树的叶、结束回合、投降、魔瓶面板的存入／取出 | 单击执行；悬停显示 | **首次点按显示详情并选中，再点同一项执行** |

- 触屏点合法目标一次即确认。敌人、可选束具框等最终落点直接提交。挣扎牌是来源，火球自解的人像是选件入口，二者均须再确认具体束具。
- 拖牌期间不显示信息件详情；拖牌本身就是执行，触屏拖牌照旧。

### 4.2 触屏时序（`ui/touch_input.gd` 内唯一分类）

「第二次点按即执行」以一个显示态实现：`ui/touch_input.gd::armed`（被首次点按选中的操作件，弱引用；空＝无）。它不进 GameState、不入存档。

| 手势 | 判定 | 结果 |
| --- | --- | --- |
| 点按 | 按下到松开 < `HOLD_SECONDS`（0.4 秒）且位移 < 拖动阈值（`ui/touch_input.gd::tap_slop`） | 操作件：若它不是 `armed`，显示详情并把它写为 `armed`（不执行）；若它就是 `armed`，执行一次（等同桌面单击）、收起详情、清空 `armed`。信息件与导航件：按第 4.1 节，并清空 `armed` |
| 长按 | 按住 ≥ `HOLD_SECONDS` | 显示详情，不执行（沿用）；长按操作件同样把它写为 `armed`，松开后再点它即执行 |
| 拖动 | 位移 ≥ 拖动阈值 | 取消本次点按判定，清空 `armed`；手牌照旧开始拖牌 |
| 停留 | 拖牌经过目标 0.35 秒（`ui/main.gd::BODY_OVERLAY_DWELL`） | 只在拖牌中生效，与点按无关；停留目标从立绘坞角标改为「+」 |

- **不计时**：两次点按之间没有时间窗；间隔多久都算第二次点按。取代修订稿的 0.30 秒计时双击，因此不再有 `DOUBLE_TAP_SECONDS`。
- 清空 `armed` 的事件（唯一写入 `ui/touch_input.gd::arm`／`disarm`）：点按其它控件或空白、开始拖动、视图版本变化、打开抽屉／详情层／行动树、进入或离开选目标态、Esc 与安卓返回键。
  因此局面一变，旧的选中失效，第二次点按不会执行已经不同的东西。
- 与长按 0.4 秒的关系：点按与长按以按住时长二分，互不重叠；二者都只「显示并选中」，执行永远来自对已选中项的一次点按。
- 与拖牌的关系：手牌首次点按放大显示（原悬停放大，`ui/card_face.gd::_hover`）并选中；再点同一张等于桌面单击（选中出牌；自身目标牌直接打出）；拖动照旧，拖动开始即清空 `armed`。
- 与停留 0.35 秒的关系：停留只看拖牌经过的目标，`armed` 在拖动开始时已清空，二者不同时生效。
- 投降：第一次点按显示详情并选中，第二次点按得到第一次确认文案，第三次点按提交（两次确认不变）。
- `_show_term` 现有守卫「手指按下且未长按时不显示」改为按 `detail_kind` 放行触屏点按；键盘与鼠标路径不变。
- **动画期间不锁输入**：行动树、滤镜等动画进行中的点按，先把动画跳到终态，再按终态的命中处理这次点按（第 7.4 节）。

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
- 位置只在视图版本变化且距墙值变化时重算（区划缓存派生，不进点击路径）；向墙移动后人像当帧到新位置，减弱动效关闭时可按第 7.4 节 `SHORT` 缓入缓出平移。
- 人像详情（悬停／触屏点按）：姿势、墙面名与距墙全文（原 `wall_text`）。

### 5.3 能力球

- 每张已打出的能力（`GameView.powers`）一个球，按预设位置在人像周围均匀散布：桌面 8 个角（200°、225°、250°、290°、315°、340°、160°、20°，0° 朝右、顺时针），
  粗粒度 6 个角（200°、235°、305°、340°、160°、20°）。超出时末位显示「+n」球，点按打开能力区抽屉（`OpenPowers` 节点名保留在该球上）。
- 球面（人已采纳）：外圈颜色表示能力类型（取配色令牌 `power.<类型>`，第 10.2 节）；中心显示层数；有能力图标时图标作底纹，
  没有就裁该卡的卡面插画（圆形遮罩，取插画中心）只作底纹；不使用图像生成。
- 球是信息件：悬停或触屏点按显示该能力的卡面说明。

### 5.4 敌人

- 常态只显示立绘、生命条与意图；名字在悬停或触屏点按敌人时出现在其详情里；被选中的敌人脚下加选中环（替代 `EnemySelect_*` 名字条）。
- 敌人状态一排在生命条下方（`enemy_stage` 的状态 y）。

### 5.5 台词气泡

- 现状：`ui/main.gd::_speech_bubble` 把主角气泡放在固定矩形 `Rect2(408,82,300,96)`，`ui/main.gd::_npc_speech_bubble` 另放。
- 方案：气泡锚在说话者头顶——主角锚 `hero_stage(d)` 顶边中点，敌人锚该敌人立绘顶边中点（在意图图标之上）；
  靠近画布边缘时水平夹到 `stage` 内，尾巴始终指向说话者。气泡不拦截输入，规则不变。

### 5.6 状态行与全部状态列表（原 S 键抽屉）

- 人已裁定：点任一我方状态球就打开全部状态列表；单个状态的详情与全部列表合一（打开时选中被点的那个状态）；S 键照旧。
- 现有路径已能做到：`ui/main.gd::_status_control(status, compact)` 在 `compact` 为真时写 `selected_status`、`status_filter="all"` 并 `_open_drawer("show_pressure")`。
  方案把人像下方的状态球都按 `compact` 构建，不新增入口；道具状态（带 `item_id`）照旧打开道具抽屉。
- 状态球因此是导航件（第 4.1 节）：桌面悬停仍经 `_show_term` 显示单个状态详情，单击打开列表；触屏点按打开列表。
- 状态的右键切换（`status_toggle` 候选）不变；敌人状态球仍是信息件，点按只显示详情。

## 6. 底部与手牌持握

- 能量：圆章 `energy`；详情写上限与每回合恢复规则（原 `tooltip_text` 文案改走 `_show_term`）。
- 魔力与魔瓶：`mana` 块上方是当前魔力数值，下方竖瓶液面高度＝当前魔力 ÷ 魔力上限（临时魔力画在液面上方一截浅色）；
  液面变化走 `ui/resource_feedback.gd` 既有的资源反馈时机，按第 7.4 节 `SHORT` 缓入缓出补间（减弱动效时当帧到位）。
  点按瓶身打开存取面板：`FlaskDeposit`、`FlaskWithdraw`、次数点阵与魔瓶余额沿用 `ui/mana_flask.gd` 的控件与候选；点面板外只收起面板。
- 牌堆：带内左下、右下，图标＋张数；点按打开对应抽屉（A／D 键照旧）。
- **手牌持握**（参考真实扑克牌，可以重叠遮挡）：`ui/battle/hand_fan.gd::slots` 的参数改法——
  - 牌区改为手牌带去掉两侧牌堆后的部分（桌面 x 532—1396）；静止牌缩放 `REST_SCALE` 0.82（桌面卡面 129×207）；
  - 步距 `min(卡宽 × 0.62, (牌区宽 − 卡宽) ÷ (张数 − 1))`，即至少遮住 38%；十张时桌面步距约 76（露出 59%）；
  - 角度步长 `ANGLE_STEP` 由 1.5° 改为 3.0°，总张角上限 24°（张数多时按比例收）；
  - 下沉改为共圆弧：每张下沉 `R·(1 − cos θ)`，`R`＝卡高 × 2.2，替代线性 `DROP_STEP`；
  - **下缘没入屏幕底边**（人已裁定）：静止牌缩放 0.82，下缘低于画布底边——示意图局面桌面没入 41 逻辑像素（约 20% 卡高），粗粒度约 21%；
    卡面内容不压缩。悬停（桌面）或首次点按（触屏）时整张抬起：`ui/card_face.gd::_hover` 的抬起目标改为「卡底边贴画布底边」再加 `HOVER_LIFT`，并放大到 `HOVER_ZOOM`（1.35）。
  - 新参数作为 `slots(count, band, card, gap)` 之外的常量（`REST_SCALE`、`OVERLAP_MIN`、`ANGLE_STEP`、`SPREAD_MAX`、`ARC_RADIUS_RATIO`、`SINK_MAX`），纯函数不变；
    `SINK_MAX` 限制没入量不超过卡高的 25%，并保证可见部分高度不小于令牌 `hit`。
- **没入部分的输入命中**：
  - 命中仍按控件的变换后矩形（Godot 对旋转控件按局部坐标判定），不另写 `_has_point`；画布外的部分没有指针能到达，不需要特殊处理。
  - 可点部分＝卡面在画布内的部分减去被右邻牌盖住的部分：重叠处归上层的牌（扇形中右邻在上，与真实持牌一致），每张牌至少露出一条步距宽的竖条。
  - 抬起后的卡底边不高于静止时可见部分的下缘，指针停在原位时仍落在抬起后的矩形内，悬停不会因为抬起而移出、来回闪动；
    这条由片七的边界场景（指针在可见部分最下一行时悬停保持）判定。
  - 安卓底部系统手势区：可见部分高度不小于 `hit`，可点竖条不会全部落在屏幕底边的手势区里；拖牌的起点同样按可见部分判定。
  - 牌区两端不越过带内的抽牌堆、弃牌堆（牌堆是独立常驻控件，命中优先于其下方的牌）。
- 结束回合：两行文字，`第%d回合`／`%s Turn`（英文序数 1st、2nd、3rd、Nth）；本地化键另立 `ui.battle.end_turn.round`。
- 投降：右列第三个，两次确认不变。

## 7. 环形行动树

### 7.1 常态

2026-12-30 以 `f2d4f260` 核对。片二已有 `ui/battle/battle_metrics.gd::regions`，片三已有详情与触屏分类，片十已有设置，片十五已有脱缚选择。片五至七的战斗区、顶栏、底部仍用旧布局。片八直接用已有区划，不等这三片。片九只补行动选目标的显示，片十一才接钉住与叶键。

- `ui/main.gd::_action_rail_phase` 仍管战斗、整备、休息、监狱。用一个 `ActionMenuButton`，从旧 `action_menu_button` 移到 `action_orb`，取 `ui/battle/action_icons.gd::TEXTURES` 的 `menu`，只画图标。命中直径至少 `hit`，超出原矩形时向画布内让位，避开现有结束回合与投降按钮。开合不改快照。
- `AttackActions` 留作宿主。替换 `BasicActionRail` 与 `ActionRailToggle`，同步撤下独立 `PostureChoices`。保留攻击拖到敌人、姿态拖到人像、火球拖到人像的既有落点与版本检查。拖动时让出落点，原生拖动结束前保留源控件。

### 7.2 类与叶（每种形态一叶）

行动轮盘不含牌。攻击与法术行只由主界面从 `ui/target_queries.gd::facts` 交入。`core/game.gd::attack_point_walk` 已按敌人枚举原角色的 `data/basic_attacks.gd::forms` 或小魔女的 `core/witch_character.gd::attack_offer_fact`。界面不调这些生产者。按 `payload.kind=attack`、`posture_available`（缺省真）收集，跨目标按 `(type,form)` 合并，保留组内原行。以当前敌人行作预览，另有可用目标时可选。全组无效仍展示正式原因。形态缺席才不画，不能沿用仅取 `selected_enemy` 和当前形态的过滤。节点对照 `ui/key_bindings.gd::LEAVES`，不以键表枚举候选。

| 里圈类与预设角 | 节点与来源 | 执行 |
| --- | --- | --- |
| 攻击 −45° | 原角色 `strike`、`kick`、`heavy` 的 `BasicAttack_<type>_<form>`。肘击、近身短打各至多两形态，腿部含自由变体至多八形态 | 按第 7.5 节选敌，横扫任选合法敌人一次 |
| 施法 −135° | 原角色 `BasicAttack_fireball_0` 合并对敌与自解行。小魔女只放 `BasicAttack_witch_<part>_1`，`part` 为 `hand/mouth/legs/mind` | 火球可选敌或己方人像。小魔女释放选敌，嘴部全体仍只确认一次 |
| 解下 135° | 里圈唯一触发节点（拟增 `ManualRelease`），没有外圈 | 点一下收树，打开全身脱缚选择，见第 7.2.2 节 |
| 自身 45° | `posture` 组 `payload.adjacent` → `Posture_<dest>[_wall]`，`wall_move` 组 `direction=toward` → `WallMove_toward`，`pressure` 组 `kind=calm` → `DeepBreath`，小魔女另有四个 `BasicAttack_witch_<part>_0` 预备叶 | 收树，按原行和版本经 `ui/command_router.gd::emit` 立即提交一次，不停放 |

小魔女按 `witch_action` 和 `charge_action` 分组。预备沿用当前敌人的真实行，保留 `enemy` 字段，玩家无需选敌，也不提供拖向敌人的预备操作。`core/witch_character.gd::execute` 仍判施法，成功时加预备层后返回。缺行不合成。`Posture_sit_wall`（躺姿贴墙坐起）有候选，`LEAVES` 尚无此键，照样显示，键表缺口留片十一。

- `ui/battle/detail_hint.gd::attach` 接圆钮和类为 `nav`、叶为 `action`，经 `ui/main.gd::_show_term` 展示。桌面悬停或聚焦、触屏点可展开类显示一句定位，解下的定位随入口图标带到选择界面，叶详情保留费用、效果、次数、风险与禁用原因。桌面单击叶，触屏首次点叶只显示并选中，再点同叶执行，合法目标单点确认。拟增键与正式文案如下，三语按 `docs/guide/localization.md` 核对。

| 类 | 拟增键 | 定位文案 |
| --- | --- | --- |
| 攻击 | `ui.battle.tree.category.attack.role` | 用肘击、踢击或近身短打伤害敌人。 |
| 施法（原角色） | `ui.battle.tree.category.cast.role` | 用火球术攻击敌人，习得自解后也能烧开束具。 |
| 施法（小魔女） | `ui.battle.tree.category.cast.role_witch` | 释放手、嘴、腿或精神法术。 |
| 解下 | `ui.battle.tree.category.release.role` | 徒手解下够得着、没上锁的束具，每次消耗1点能量；手臂受限时只松一档。 |
| 自身 | `ui.battle.tree.category.self.role` | 调整姿势、向墙移动或深呼吸。 |
| 自身（小魔女） | `ui.battle.tree.category.self.role_witch` | 调整姿势、向墙移动、深呼吸或预备法术。 |

### 7.2.1 记住上次展开的类（同场显示态）

- 设置「默认展开行动」关时，首次只出里圈。只有攻击、施法、自身可展开并记忆。手动展开一类替换原外圈，同场再开自动接上该类。再点该类只收外圈并清记忆，收整树保留记忆。自动展开不写记忆。缺类时只出里圈，单叶仍先出类，全灰仍可展开看原因。换场、重开、读档清空，探索不跨场记忆。
- 设置开时仅有叶的类一起展开，不读写记忆。解下始终只占里圈，既不替换上次记忆，也不随记忆或全开自动进入选择。
- 点有效形态叶先写 `attack_forms`，不扣费、不推进随机，停放后不切形态。失去姿势资格回到首个可显示形态，魔女释放提交成功后归零。写入口见第 9.2 节。

### 7.2.2 解下与挣扎共用全身选择界面

**入口分开，选件共用。** 挣扎牌只从手牌点选（含数字键、触屏再点）或拖到战场松手，经 `ui/main.gd::_activate_card` 或 `ui/keyboard_input.gd::select_card` 汇入 `ui/main.gd::_open_restraint_pick`。火球保留第 7.5 节的停放来源。解下不选牌、不停放攻击，也不打开装备详情。

`解下 → _open_restraint_pick → _body_overlay_mode → _body_overlay_sync → _restraint_frames → RestraintPicker.configure → _press → choose → _restraint_choose → command_router.emit`

1. **打开。** `ui/main.gd::_action_rail_phase` 覆盖战斗 `battle`、整备 `prepare`、休息 `rest`、监狱 `prison`。四相位同口径，不依赖敌人、人像、手牌或火球解锁。只看固定数量的 `view.body_groups` 中是否有非空 `targets`，含链接、项圈和特殊装备。全空则保留灰节点，悬停、聚焦或点按提示「没有拘束具」，不收树、不进入。只要有件就能打开看原因，包括全灰、能量不足和没有任何徒手行。保留接管、模态与选手牌的输入阻挡。
2. **来源。** 主界面传拟增来源 `{kind:"manual", version:view.version}` 给 `_open_restraint_pick`。先验相位、来源版本和有无束具，再收树、清旧选择，设 `show_body`，徒手只记打开版本（第 9.2 节）。`_restraint_source` 从互斥的手牌 `{card_uid,free,version}`、停放火球 `{action_type,form,version}`、徒手版本派生来源。此入口只为火球调用 `park_attack`。`_body_overlay_mode` 在回落浏览前识别徒手，有件即为 `restraint`，不受空行拦截。牌与火球仍要求有束具行。版本失效关层，不落入浏览。
3. **取行。** `_restraint_offers` 保留唯一查询和单槽复用，视图对象、版本、来源任一变化即失效。给 `ui/target_queries.gd::release_offers` 的第三参改传当前 `view.version`，与来源版本比对，徒手分支一次 `facts(view,"manual")`，交 `release_offers_from` 扩展接纳 `payload.kind=="manual"`。只取 `restraint_ids` 内的 `payload.target`，保留无效行。徒手同件按原序取首条有效行，全无效取首条原因。`core/game.gd::manual_facts` 在行动阶段按件给行，受 `command_tail` 等既有守卫约束，多行用查询边界用例验证。资格、费用和松解量均取投影，不按手臂、锁、能量或 `can_release` 再筛（后者只标整件可取）。
4. **配框。** `_body_overlay_sync` 在来源键中区分三种来源，沿用 `ui/battle/restraint_picker.gd::configure`。徒手的 `card_fn` 在原来源位显示解下图标，可点退出。徒手的 `refusals_fn` 按无行框的 `target` 返回下表的通用原因，不读火球字段，`_restraint_mixed_targets` 只为牌抬起捕缚或牢门。`_restraint_frames` 仍从 `equipment_entries` 枚举全身，按物理 id 去重，`release_standing` 与 `_ordered_equipment` 排序。只有一条有效行也只按 `release_frame_id` 给焦点，等待确认。

| 对象 | 框和反馈 |
| --- | --- |
| 普通件、复合件的可见部件 | 每个物理 id 一框，`valid` 为真才可点，显示原 `label`、`cost` 和 `release_preview.headline`。无效行显示 `reason`，能量不足时也按 `core/game.gd::eligibility` 的原因顺序显示 |
| 连接件 | `link_ids` 标出的链接每端一框，`link_frame_id` 区分。`release_frame_id` 把无 `slot` 的徒手行交给两端，任一点只提交同一 `target` 一次。牌行仍按 `slot` 归端 |
| 限制项圈 | 上锁、已开锁但手臂受限均按原行灰显。可取时按 `payload.after=0` 与「整件取下」显示，不把内部耐久当可松档数。`core/release_view.gd::preview` 对项圈提前返回，由 `release_standing` 对有效徒手行统一取 `payload.after` 供排序与 `_restraint_frames` 分级，不改原行 |
| 特殊装备及其它无行件 | 有「直接取出」行照用。`data/special_equipment.gd::allows` 不支持徒手时生产者跳过该件。无行仍留灰框，`core/game.gd::target_refusals` 只支持牌与攻击，主界面给无行框复用 `core/copy_router.gd` 的 `no_route` 现有文案「这件拘束具需用其他方式解除。」及已有翻译，不造拒绝行、不猜具体限制 |
| 被外层盖住 | `cover_ids` 只作归位。当前点不了且同部位有外层框时，沿 `host` 叠到最外层，展开「+n」见灰框和原因。跨部位无宿主则保留自己的框，仍可点的照常显示。连接端不叠，密排折叠与分页照旧 |

5. **选择与返回。** 桌面单击、触屏轻点可选框或展开项、键盘确认都经 `_press` 交原行。灰框只看原因。悬停、聚焦或触屏长按叠框展开，外点先收叠层且不穿透。Esc、右键、安卓返回、点遮罩空白或来源图标经 `_dismiss_top_layer` 离开徒手选择，回本相位常态。打开、查看与取消均无提交。
6. **结算。** `_restraint_choose` 校验回调仍属本次呈现者和来源版本，过期回调直接丢弃，不改投别件、不补新版本。沿用 `command_router.emit("manual", row, 打开版本)`，`ui/command_routes.gd::_battle` 经 `_box` 仅装箱既有 `target`。以 `_submit` 的成功分支清除 `show_body` 为准，不能用路由的 `ok` 或版本变化单独判成功。成功只扣该行费用一次，当帧关闭，即使只松一档也不连选。`leave` 将所点框描线从旧比例退到提交后同 id 的实际 `durability/maximum`，件消失退到零，再开按新值显示。减弱动效当帧移除。拒绝不播离场、不扣费，同版本由 `_body_overlay_sync` 重建，换版本清来源与压暗层。

### 7.3 布局（拟增 `ui/battle/radial_layout.gd`，纯函数）

拟增 `layout(center, categories, expanded, both_rings, tokens, bounds)` 只读几何与有序叶键，返回 `inner/outer/links/overflow`，中心固定在 `tree_center`，半径从 `tree_radii` 起。里圈按第 7.2 节预设角，缺类不移位。解下始终在 135°，不分配外圈扇区、叶或外连线。单类以类角为中线对称展开。全开按各类叶数分扇区，类内次序不变。直线连圆边，宽桌面 3、粗粒度 5，颜色用 `accent.primary`。节点的圆形命中直径为 `tree_hit`，视觉直径 `0.92·tree_hit`，图标贴满圆面。名字条在圆面正下方 2 处，字号约 `0.2·tree_hit`，条高 1.5 倍字号，最宽 `1.1·tree_hit`。

最小中心距 `d` 取圆心到自己名字条远角的距离加 `tree_hit/2`，邻叶在任何方向上命中圆与名字条都互不相压。按弦长取最小角步 `2 asin(d/(2r))`，全开核对首尾，所有命中圆与名字条在 `tree_bounds` 内。原弧长步距会令弦长不足。叶碰到类节点或它的名字条时，外圈逐步加大半径。界内最大的圆仍放不下时才用横向拉长的外圈（两侧半圆、上下直线，按周长均分并复核弦长），返回 `overflow=true`。粗粒度 `tree_hit=112` 时界内最大的圆容不下原角色的 18 叶容量样本（攻击 12、火球 1、相邻姿态含借墙至多 3、向墙 1、深呼吸 1，仅作上界，不假定同时可用）。此时用半径 320、两圆心相距 480 的轮廓，用布局实测逐对验证与里圈、圆钮的距离，不能缩命中区或丢叶。

### 7.4 展开流程与动画

拟增 `ui/battle/battle_motion.gd` 作纯数值表。行动树、脱缚选择与手牌动作已选定「先快后慢」，时长按样片 ×1.0（毫秒，写入时换为秒），最终以试玩为准。只在表内声明一次，呈现者与检查引用常量名。短移 `SHORT=150`、展开 `EXPAND=200`、淡出 `FADE=110`。同值用别名，总长由分段推导。缓出取三次 `1−(1−t)³`，`t` 截到 0…1。

| 段 | 相对点圆钮的起止 | 常量与曲线 | 内容与理由 |
| --- | --- | --- | --- |
| 移动 | 0–200 | `TREE_MOVE=EXPAND`，缓出 | 从 `action_orb` 到布局中心，原位留虚线圈，让视线跟上长位移；整张画布的压暗同段淡入 |
| 里圈 | 200–350 | `TREE_INNER=SHORT`，缓出 | 圆钮落稳即从中心展开，连线同步延伸，先看清类 |
| 外圈 | 自动 350–500，手动点类 0–150 | `TREE_OUTER=SHORT`，缓出 | 仅展开攻击、施法、自身中有叶的类，同圈并行，无叶跳过此段。解下随里圈到位，无外圈等待 |
| 收起 | 触发后 0–110 | `TREE_CLOSE=FADE`，缓出 | 逻辑当帧关闭、圆钮立即归位。只淡出旧节点、线与压暗。切换可展开类时同时展开新外圈，压暗不变 |

- 压暗取 `filter.wheel`，盖住立绘、顶栏与手牌，树在其上。点树以外的任何地方、再点圆钮收整树，这次按下不穿透；点已展开单类只收其外圈。点解下进入选择、进入目标、提交、换场或重建时直接清旧画面，免遮挡下一步，点解下时压暗当帧换成选择界面的那一种。收尾画面不接指针、焦点和回调，至多一份。
- **不锁输入**。开树就排好最终命中区。任何后续输入先经拟增 `ui/battle/action_tree.gd` 的 `_finish` 当帧走完本次所有预定段（含记忆或全开外圈），清拖尾与淡出，再按终态分派一次，不能让触屏桥先记下旧控件。触发本次动画的同一手势只计一次。减弱动效开时含中途开启均当帧到位，无残影、无收尾，关回不重播。沿用 `display/reduced_card_motion`。
- 拟增 `ui/battle/motion_trail.gd` 按曲线在 t−8、t−16、t−24 毫秒采样三份预建残影，透明度 0.35／0.20／0.10，沿速度方向拉伸 `1 + 0.35·速率/峰值速率`，垂直等面积收缩，到位复原。节点池随行键更新，一个 Tween 推进，残影空闲不逐帧运行，不用着色器。
- 落定后可用节点的图标轻轻浮动：缩放 ±2.2%、转动 ±0.026 弧度、上下 ±3% 圆面半径，三者各有周期，节点间相位错开。鼠标悬停、键盘焦点或触屏选中的节点用 `SHORT` 放大到 1.13，画在最上。灰节点不浮动。收起、被抽屉盖住、拖叶期间与减弱动效时都不逐帧运行。

#### 7.4.1 脱缚选择的进退与摊开（片十五后续）

参考 [Carbon](https://www.carbondesignsystem.com/building-blocks/foundations/motion/overview) 的短移与展开分档、[Material UI](https://mui.com/material-ui/customization/transitions/) 的进退曲线、[Thumbprint](https://thumbprint.design/guidelines/motion) 的时长档及 [Atlassian](https://atlassian.design/foundations/motion/applying-motion) 的短退出原则（2026-12-28）。曲线及时长按第 7.4 节，试玩验收仍须实做。

基线 `_place_stroke` 直接写真实耐久比例，`ui/battle/durability_stroke.gd::_draw` 随框绘出整段，没有独立的进场耐久动画。匀速的是 `_reveal` 按折线长度展开引线、`_dim` 增加压暗和 `leave` 的默认线性回退。`_apply_motion` 的卡已三次缓出。对僵硬感的估计权重（人审假设，未实测）如下。

| 因素 | 估计 | 依据 |
| --- | --- | --- |
| 匀速 | 30% | 三处速度在端点突变，尤其引线硬停 |
| 无淡出 | 25% | `_set_expanded` 拆层、`leave` 到点释放，画面整块消失 |
| 衔接 | 20% | 框在引线只走 1/3 时就弹出，回退末帧紧接消失 |
| 过冲 | 15% | `_back_out` 系数 1.70158，峰值约 110%，短时间内明显反弹 |
| 逐张间隔 | 10% | 4 ms 小于 60 Hz 一帧，且共用终点，后卡越来越快 |

每侧第 `i` 行（从 0 起）延迟 `s=ENTER_ROW_DELAY·i/max(k−1,1)`，`k` 为该侧显示行数。下表每组从打开、摊开、收拢或成功提交分别计时，终点后无附加等待。新增常量与从 `ui/battle/restraint_picker.gd` 迁出的常量同放第 7.4 节数值表。

| 动作 | 旧值 ms | 新常量与起止 ms | 缓动与理由 |
| --- | --- | --- | --- |
| 逐行、引线 | 总错开 60，引线 90 | `ENTER_ROW_DELAY=80`，`ENTER_LEADER=SHORT`，s 至 s+150 | 缓出，从靶环沿折线先引导视线 |
| 框弹出 | 延迟 30，历时 110 | `ENTER_POP_AFTER=60`，`ENTER_POP=EXPAND`，s+60 至 s+260 | 引线约走完 78% 时起弹，沿用 `_back_out`，`POP_BACK=0.8`，峰值约 102.34%，轻落定 |
| 耐久描线 | 随框，无独立时段 | `STROKE_AFTER=100`，`STROKE_SECONDS=160`，s+100 至 s+260 | 从框底中点顺时针缓出，与框同停。仅裁绘制进度，真实比例、颜色和无上限时不画的语义不变 |
| 压暗淡入 | 80 | `DIM_FADE=SHORT`，0–150 | 缓出至 `EXPAND_DIM_ALPHA`，防止一闪压黑 |
| 摊开 | 120 内共终点，逐张 4 | `SLIDE_SECONDS=EXPAND`，`SLIDE_CARD_DELAY=20`，`SLIDE_SPAN=60`。第 i 张从 `a=min(i·SLIDE_CARD_DELAY,SLIDE_SPAN)` 到 a+200 | 三次缓出，每张等时，后续成组，长叠层也在 260 内结束 |
| 收拢 | 当帧拆层 | `FOLD_SECONDS=SHORT`，0–150 | 逻辑立即收起，只让旧画面同时缓出退回宿主，避免倒序等候 |
| 选中描线回退 | 120 | `LEAVE_STROKE=SHORT`，0–150 | 缓出到提交后比例，已解除退到零，先让人看清变动 |
| 离场淡出 | 无 | `LEAVE_FADE_AFTER=FADE`，`LEAVE_FADE=FADE`，110–220 | 旧框、引线、立绘与来源图缓出至透明，与回退交叠 40，末帧释放 |
| 压暗淡出 | 随层移除 | `DIM_OUT=SHORT`，收拢 0–150，提交从 `LEAVE_SECONDS−DIM_OUT` 到终点（70–220） | 覆盖层压暗与旧画面一起退，缓出。提交时合成透明度只算一次，底层 `BattleFilter` 仍当帧撤下 |

- `ui/battle/callout_layout.gd::sizes` 给出单侧无避让容量 `floor((900−2·gap_l+gap_s)/(max(hit,SLOT_H)+gap_s))`。桌面 56 为 11 行、粗粒度 102 为 7 行（112 也为 7），避让只减容量。两侧并行，最大总长 `ENTER_SECONDS=ENTER_ROW_DELAY+max(ENTER_LEADER,ENTER_POP_AFTER+ENTER_POP,STROKE_AFTER+STROKE_SECONDS)`，即 340 ms，单行 260。`LEAVE_SECONDS=max(LEAVE_STROKE,LEAVE_FADE_AFTER+LEAVE_FADE)` 为 220 ms。
- **动画附加等待 0 ms**。基线 `_build` 把按钮放在最终槽位，`_apply_motion` 只动 `RestraintFrameArt`，`_press` 直接调 `choose`。`_restraint_choose` 先提交再调 `leave`，离场禁用全体子控件鼠标与焦点，`_input` 遇非回声按键、鼠标或触屏按下即杀 Tween 并释放，不吞这次输入。进场与摊开已有终位命中，尚未统一跳完画面。修订后在判定新输入前也结清相应段，不能等待 Tween。外点只收层，`_swallow_frame` 防同帧多指穿透，下一帧可操作。这是防误触，不能用延长动画扩大吞键窗口。
- `configure` 重建沿用进场钟，值变只更新该框。`_process` 只按 delta 更新画面，不查候选、不排版、不建拆控件。收拢由 `_set_expanded` 当帧撤销命中并由原入口恢复宿主焦点，遗留画面不叫 `RestraintExpand`，重开、换宿主、重建、输入或减弱动效立即清掉。拒绝提交走原恢复路径，不播离场。减弱时首帧到位，无浮动、脉动、流光或残留。

### 7.5 目标选择：片八可独立合入

**片八复用现有选择。** 适配 `ui/keyboard_input.gd::select_attack`，把「找到可见 `BasicAttack_<type>`」守卫换为当前相位、版本、形态叶与可用行校验，空目标原因锚点也要改。旧 `ui/main.gd::_basic_action_tile` 在战斗直接打当前敌人，树叶不能接这个回调。先校验并记形态、收树，再经同一入口 `park_attack` → `refresh_choices` → `draw_targets`。`ui/drag_targets.gd::choices` 给有效行，`KeyboardTargets` 与 `highlight` 给目标反馈。点敌人经 `mouse_target` → `confirm` → `command_router.emit`，Tab 循环、Enter 确认。原角色攻击、魔女释放均走此路，目标按稳定 ID 区分，过期清选择，不自动打首敌。

- 原角色火球同入口，`refresh_choices` 经 `release_offers_from` 把可用自解行并为一个 `hero_choice`。有己方人像时与合法敌人一起高亮，点人像经 `confirm` → `_open_restraint_pick(fireball_source())`，不扣费。没有人像且有自解行时直接进选择界面。非战斗保留 `ui/quick_release_bar.gd::first` 取行与原锁定、无目标原因。火球来源无手牌，`_body_overlay_sync` 仍画 `RestraintPickFace`。
- 解下直达第 7.2.2 节，不进入攻击选择、`park` 或行动滤镜。自身叶含小魔女预备立即提交。整备、休息、监狱仍可解下，自身只显示原行，不生成对敌攻击或小魔女预备、释放。片八不画新的停放图标和行动滤镜。

**片九只换呈现。** 战斗中树当帧让位，圆钮回 `action_orb`，所选行动停在 `park`（战斗区顶部居中偏上，双圈，直径 `hit`）。以此替代行动的 `KeyboardTargets` 外观，保留同一组选择和确认。原 `ui/battle/battle_filter.gd::configure` 与 `ui/main.gd::_battle_filter_sync` 已服务脱缚选择。扩展同一实例，行动时按 `filter` 覆盖立绘列外区域，黑色 55%，`FILTER_OPEN=SHORT`，从触发起 0–150 ms 由中心向外缓出，减弱时当帧完整。只缩放画面，合法目标、停放节点和圆钮抬到其上，命中沿用 `holes`。高亮由 `draw_targets` 调 `highlight`，`begin` 只管拖动。火球转自解时立即切回原全画布压暗与混合目标避让，禁止两层相叠。

| 输入 | 响应 |
| --- | --- |
| 合法敌人或可选框 | 触屏也只需点一次，经原路由提交，成功清选择 |
| Esc、安卓返回 | `ui/keyboard_input.gd::cancel` 或 `ui/main.gd::_notification` 汇入第 9.3 节的退层顺序 |
| 点行动滤镜空白、再点停放节点（片九） | 取消，不提交。火球原有右键空白取消保留 |
| 点圆钮 | 清选择，再按当前设置与同场记忆开树 |
| 改选牌、拖牌、版本变化、开抽屉或详情 | 清旧选择和高亮，改选按原入口处理。火球主动进入自解保留来源，返回恢复目标 |

### 7.6 键盘

- 桌面让圆钮可获焦，Enter／Space 开树。←／→ 同圈移动，↓ 展开并进入有叶的类，↑ 回里圈，Tab／Shift+Tab 遍历可见节点。解下只接受确认进入，↓ 不展开。选择器优先走 `ui/keyboard_input.gd::cycle`／`confirm`，Tab 正反轮换含灰框与展开项，Enter／Space 确认，Esc 每次退一层。触屏点解下一次即进入，点目标一次即提交，外圈行动叶仍需再点。
- 片八沿用 `ui/key_bindings.gd::match_key` 的 `PAGE_TYPES` 与自定义绑定。`ui/keyboard_input.gd::handle` 删除 `SLOT_ACTIONS` 分派，页键始终按默认动作处理。`refresh_hints` 去掉旧格角标，`flip` 保留手牌翻面，取消行动右键换形态。片十一才接钉住、逐叶键和角标，安卓不接。

## 8. 快捷键与设置键（只在桌面改键）

人原话：「给行动树添加一个右键钉快捷键，右键子节点来确认这一页的快捷键归属，另外可以给每个键分别配置快捷键，默认的配置都是组合键。」
对修订稿的裁定：「我说钉前面的那4个快捷键」；Z／X／V／F 保留，绑定到四种攻击各自形态 0 的叶，玩家已改的键保留，其余叶默认用组合键；
安卓「钉快捷键显然并非需求，哪来的键？」——安卓不提供钉快捷键与键位配置。

| 原话或裁定 | 方案 |
| --- | --- |
| 「右键钉快捷键」「钉前面的那4个快捷键」 | 被钉的是 **Z／X／V／F 四个页键**（第 8.1 节 `page_1`…`page_4`）。它们不固定指向某个行动，而是指向「当前页」的第 1…4 片叶。 |
| 「右键子节点来确认这一页的快捷键归属」 | 在展开的树上右键有叶的类节点或它的任一叶＝把四个页键钉到该类的前四片叶（按顺时针序）。被钉的类节点显示图钉标记，前四片叶显示当前绑定的键名角标；再右键同一类取消钉住，回到默认页。 |
| 「Z／X／V／F 绑定到四种攻击各自形态 0 的叶」 | **默认页**（未钉住任何类时）：Z＝肘击、X＝腿部动作形态 0（正义飞踢）、V＝近身短打、F＝火球术——与现在四个键的行为相同。 |
| 「可以给每个键分别配置快捷键」「其余叶默认用组合键」 | 每片叶在 `ui/key_bindings.gd::ACTIONS` 中有自己的 `leaf_*` 条目，可在设置的键位页逐项改键；四种攻击形态 0 的叶已由默认页覆盖，其 `leaf_*` 条目默认未绑定，其余叶默认组合键。 |
| 安卓 | 键位页签不出现（现有 `ui/main.gd::_options_drawer` 已按 `display_settings.mobile` 去掉「键位」页签）；树上的右键钉住不连线；图钉与键名角标不画（`ui/keyboard_input.gd::refresh_hints` 现有安卓早退）；不设长按替代手势。 |

- 页键与叶键在树收起时同样生效：直接执行或停放对应叶，不展开树。
- 叶在当前局面不存在或页内没有第 n 片叶时无效果，快照不变；叶不可用时显示正式原因、不提交。

### 8.1 键名与默认值（`ui/key_bindings.gd::ACTIONS`）

| 键名 | 显示名（键位页） | 默认 | 说明 |
| --- | --- | --- | --- |
| `page_1`…`page_4` | 行动页第1键…第4键 | Z、X、V、F | 由现有 `strike`、`kick`、`heavy`、`fireball` 改名而来（第 8.3 节迁移，玩家已改的键随之保留）；不允许未绑定 |
| `leaf_strike_0`、`leaf_kick_0`、`leaf_heavy_0`、`leaf_fireball_0` | 肘击、正义飞踢、近身短打、火球术 | 未绑定 | 默认页已覆盖；玩家可另配 |
| `leaf_strike_1` | 肘击·连击 | Ctrl+Z | |
| `leaf_heavy_1` | 近身短打·连击 | Ctrl+V | |
| `leaf_kick_1`…`leaf_kick_3` | 横扫、站着踢／坐着踢、连续踢 | Ctrl+X、Ctrl+Shift+X、Ctrl+Alt+X | 按 `data/basic_attacks.gd::forms` 的形态序 |
| `leaf_kick_4`…`leaf_kick_7` | 腿部动作自由变体 | 未绑定 | |
| `leaf_witch_<部位>_0`、`leaf_witch_<部位>_1`（部位 hand、mouth、legs、mind） | 各部位预备（自身）与释放（施法） | Ctrl+1…Ctrl+4、Ctrl+Shift+1…Ctrl+Shift+4 | |
| `leaf_posture_stand`、`leaf_posture_sit`、`leaf_posture_lie`、`leaf_posture_stand_wall` | 站起、坐下／坐起、躺下、贴墙站起 | Ctrl+↑、Ctrl+←、Ctrl+↓、Ctrl+Shift+↑ | |
| `leaf_wall_toward` | 向墙移动 | Ctrl+W | |
| `leaf_deep_breath` | 深呼吸 | Ctrl+Q | |

- 解下无外圈叶。四个旧键按第 8.3 节退役，不默认将其中任何一个改作解下。是否另配触发键和钉页见第 12 节。
- 键值沿用现有格式：`int` 键码按位或修饰键掩码（与 `ui/keyboard_input.gd::handle` 的 `base|get_modifiers_mask()` 一致）；`ui/key_bindings.gd::match_key` 全等匹配，组合键与单键互不干扰。
- 页与叶的对应只由一份声明派生：`ui/key_bindings.gd::LEAVES`（叶条目键名 → 叶标识）与 片十一拟增的 `ui/keyboard_input.gd::page_leaf(slot)`（当前页 → 第 slot 片叶；默认页按上表四种攻击形态 0）。
- 触发入口唯一：页键与叶键都只经拟增 `ui/keyboard_input.gd::trigger_leaf(leaf_id)`，它查当前树行，需要目标的叶走第 7.5 节停放，自身叶直接提交。
- 原 `ui/keyboard_input.gd::refresh_hints` 中把 `strike`／`heavy`／`kick`／`fireball` 指向 `BasicAttack_*` 节点的表改为按 `page_leaf` 求叶节点。

### 8.2 冲突处理

- 全表唯一：`ui/key_bindings.gd::assign` 的现有规则不变——同一键码不能分给两个条目，Esc 不可绑定，冲突时报「%s已用于「%s」。」并拒绝。
- 新增「未绑定」：`leaf_*` 条目的槽可以为 0（未绑定）；原有条目（含改名后的 `page_*`）仍不允许为 0。键位页给 `leaf_*` 条目加「清除」按钮。
- 升级时新条目的默认值撞上玩家已改的键：该新条目记为未绑定，不改玩家的键。
- 「恢复默认键位」恢复全部条目，并把钉住的类清为空（回到默认页）。

### 8.3 持久化格式

| 文件与节键 | 类型 | 默认 | 写入 |
| --- | --- | --- | --- |
| `user://key-bindings.cfg` `[keyboard] bindings` | 字典：条目键名 → 键码数组（含 `page_*`、`leaf_*`） | `ACTIONS` 默认 | `ui/key_bindings.gd::save`（唯一） |
| 同上 `[keyboard] pinned_category` | 字符串：`attack`／`cast`／`self`／空（空＝默认页），原 `release` 的处理见下 | 空 | 同上 |
| 同上 `[keyboard] version` | 整数 | 2 | 同上 |
| `user://display-settings.cfg` `[display] action_tree_both_rings` | 布尔 | false | `ui/display_settings.gd::save`（唯一） |
| 同上 `[display] reduced_card_motion` | 布尔（键名不变，显示名改「减弱动效」） | false | 同上 |

- **旧键兼容（八三，持久化读取变化）**。`ui/key_bindings.gd` 已有 `VERSION=2`。旧 `ACTIONS` 与 `LEAVES` 一起移除 `leaf_release_region_head`、`leaf_release_region_upper`、`leaf_release_region_intimate`、`leaf_release_region_lower`（依次为 Ctrl+Alt+1…4，映射第 11.1 节四格）。同步撤掉键位行、角标与触发，释放占键。
  1. `initialize` 与 `import_from` 共用 `_read_bindings`。保持文件头、字典和版本检查，在副本上沿用无版本按 1、旧 heavy／kick 对调与 `PAGE_TYPES` 迁移。
  2. 当前读取器遇到未知键会拒绝整表。在遍历校验和登记占键之前，仅移除上述四个精确键名（含已改键和已清除项）。不按前缀删，不把四个键码转绑。其余照旧校验槽数、类型、重复、Esc 与未绑定。缺项补默认，撞键的叶置 0，非叶不可置 0。其它未知键或非法表仍整表拒绝，不覆写坏文件。
  3. 保留其它绑定、`hold_end` 与有效钉页。按第 12 节解下键推荐项，从 `CATEGORIES` 去掉 `release`，仅该值和原本非法的值读为空。沿用 `save` 唯一写回，版本 1 迁移与导入照常保存，版本 2 正常启动只读，下次保存自然去掉旧键。
- `ui/display_settings.gd::_read_settings` 对 `action_tree_both_rings` 只接受布尔，其它值保持默认（与 `reduced_card_motion` 同款）。
- 设置页：「默认展开行动」复选框与「减弱动效」并列（`ui/main.gd` 设置抽屉中 `ReducedCardMotion` 旁已有 `ActionTreeBothRings`）；这两项安卓也显示。

## 9. 层级、状态与写入面

### 9.1 层级（自下而上）

1. `ui/shell/game_layout.tscn` 的 `MoonlitGallery`、战斗布局、静止手牌、即时记录与气泡。片五至七完成前沿用现有位置。
2. 身体详情 `BodyOverlay`、行动树 `AttackActions`、行动选目标三种前景只激活一种。树层居画布正中，压暗盖住整张画布，点树以外只收起、不穿透。行动选目标从片八的 `KeyboardTargets` 过渡到片九的行动滤镜。
3. 脱缚选择优先。`BattleFilter` 在 `RestraintPicker` 下，混合目标经 `_battle_filter_sync` 抬起开孔。被压住的行动宿主经 `_battle_filter_place` 降层并停收输入。解下只用本层，火球可保留逻辑选择，隐藏行动目标层。`RestraintPickerLeaving` 只画不接输入。
4. 抬起的手牌与拖动图像、`TermExplanation`、抽屉与模态依次在上。

### 9.2 状态字段与唯一写入函数

未注明文件的字段与函数属 `ui/main.gd`。拟新增项只在实现片引入。显示态不进游戏快照。

| 字段 | 写入口与失效 |
| --- | --- |
| `action_menu_open` | `_set_action_menu`，重开由 `_reset_interface` 复位 |
| 拟增 `action_tree_category`、`action_tree_remembered` | 拟增 `_set_action_tree_category` 管当前外圈与本场记忆。整树收起清当前类。`render` 离开战斗、`_reset_interface` 经此入口清两者 |
| `ui/touch_input.gd` 的 `armed`、`armed_context` | `arm`／`disarm`，换类、回收叶、选择改变或版本变化即失效，防池化控件沿用旧选择 |
| 拟增 `ui/battle/action_tree.gd` 的 `phase` | 拟增 `_advance` 管 `moving/inner/outer/open/closed`，`_finish` 也经它跳段。淡出只留画面，逻辑已关闭 |
| `ui/keyboard_input.gd::selection` | 攻击与火球只经 `park_attack` 武装，牌经 `select_card`，`clear` 清除。版本变化或拖动等沿用 `_process` 失效 |
| `quick_release_inspected` | 仅供身体详情浏览。`ui/quick_release_bar.gd::select` 统一设置或清空当前件，退出浏览或复位时只清值，不打开详情。树与出牌均不读取 |
| 拟增 `manual_pick_version` | 拟增 `_set_manual_pick_version` 唯一写入，空为非徒手。`_open_restraint_pick` 进入记版本，切其它来源、`_close_body_overlay`、`_submit` 成功、换版本或相位、接管与 `_reset_interface` 均经此清除。失效同步撤焦点、选择层与压暗，禁止沿用至下次浏览 |
| `restraint_focus`、`ui/battle/restraint_picker.gd::expanded` | `_set_restraint_focus` 与 `_set_expanded` 各管一项，关层失效 |
| `attack_forms` | 拟增 `_set_attack_form` 收口点叶、`_build_action_rail` 的姿势回落、`_submit` 的魔女释放复位与 `ui/first_turn_presenter.gd::_step` 的接管选形态，`_reset_interface` 清表。`flip` 原来只转发右键 |
| 压暗层与停放图标 | `_battle_filter_sync` 由选择派生，切模式恢复旧层次与鼠标行为，不另存开关 |
| `ui/visual_theme.gd::_active` | `_apply_character_palette` 调 `ui/visual_theme.gd::use_palette`，树只消费令牌 |

片十已有 `ui/key_bindings.gd` 的 `bindings`、`pinned_category`、`defaults`、`assign`、`clear`、`_read_bindings` 与 `save`，`pin` 为片十一拟增。`_options_drawer` 读写 `ui/display_settings.gd` 的 `action_tree_both_rings` 与 `reduced_card_motion` 并调 `save`。片八只退役第 8.3 节所列旧键，不加存档字段。

### 9.3 与现有入口的关系

| 入口 | 处理 |
| --- | --- |
| `_dismiss_top_layer` | 沿用模态优先、抽屉 → 身体或脱缚选择 → 行动选择 → 单独展开的一类外圈 → 整树，每次只退一级。全开直接收树。解下一次退出，无停放层。有人像的火球第一次退自解并恢复高亮，第二次退火球。无人像直接进自解时一次退出 |
| `_open_body_overlay`／`_close_body_overlay`／`_body_overlay_sync` | 已有浏览、选位、选牌与脱缚选择，`_body_overlay_area` 改用正常关闭面板时的矩形，不再为旧行留空。`_body_overlay_sync` 按第 7.2.2 节传入徒手来源、原因与图标，`_body_details_presentation_key` 在徒手模式区分来源并跳过未展示的详情列逐件查行，火球图标须在移除 `ActionMenu.icon` 前移交 `ui/battle/action_icons.gd` |
| `_build_action_rail`、`_action_presentation_key`、`_action_key_hit` | `actions` 节提供攻击、施法、解下入口、深呼吸和预备，核对宿主与叶集。键含语言、相位、角色、预览敌人、各目标行展示差异、形态、开合、类别、两圈设置和区划。解下只加有无束具这一位，不把装备表放进键，版本变化更新载荷和选择 |
| `_refresh_posture_section`、`_posture_controls`、`_wall_controls` | `posture` 节按 `_posture_presentation_key`、`_posture_key_hit` 增量交付姿态与墙行，`_unload_posture_section` 只撤该组，淘汰 `_posture_layout` 旧面板几何。两节共享一棵树，任一组变动只更新该组，叶集或几何变化才重排 |
| `_show_term` | 已经 `ui/touch_input.gd::allows_detail` 放行，复用 `attach` |
| `_menu_drawer`、`_drawer_key_hit`、`_speech_bubble`、`_npc_speech_bubble` | 函数仍在。迁菜单与重定位气泡留片六、五 |

## 10. 界面换色：配色令牌层

人原话：「换色最重要的是把颜色从写死变成类似变量，留下改的空间。」角色主题色：另一位作者提出深紫与浅蓝，人原话「先搁置，反正变量化」。
因此本节的核心是**令牌层**：令牌清单与命名、按角色切换的唯一入口、迁移写死颜色的清单与检查方法；令牌层是首个实现片（第 11.2 节片零）。
第 10.5 节的逐角色色值全部是**示意、待定**，只用来证明令牌层能承载「调亮＋逐角色」且对比度可达标。

### 10.1 现状

- `ui/visual_theme.gd` 只有一套全局常量：`GOLD` c9ad79、`CYAN` 89d6d2、`TEXT` eee8d9、`MUTED` a5b3bd、`RED` ed9393、`INK` 17191f、`HUD` 101217、`HAIRLINE` 383b43、`OVERLOAD` ed82b9、
  `BORDER_CALM`／`BORDER_CHARGE`／`BORDER_MANA`；按钮底色 22252d 等写在 `ui/visual_theme.gd::button_style` 内，输入框、分隔线、滚动条底色写在 `ui/visual_theme.gd::controls` 内。
  `ui/main.gd` 以 `const GOLD=Palette.GOLD` 等常量引用，运行期不可换。
- 写死的颜色（2026-12-10 在本分支统计，正则 `Color\(\s*[0-9.]|Color\("|Color\.html\(|Color8\(|Color\.(WHITE|BLACK|RED|TRANSPARENT)`）：`ui/` 下 39 个 `.gd` 文件共 314 处；
  另有 `ui/shell/header.tscn` 3 行。常量名 `GOLD`／`CYAN`／`MUTED`／`INK`／`HUD`／`HAIRLINE` 的引用分布在 36 个文件（`GOLD` 168 处、`CYAN` 198 处、`MUTED` 129 处）。
- **没有任何角色主题色定义**。可选角色以现有数据为准只有两名：`original`（主页显示「魔法少女(futa)」）与 `witch`（`core/witch_character.gd::ID`，主页「小魔女·测试版」），
  选择在 `ui/home_screen.gd` 的 `CharacterSelect`，局内读 `GameView.character_id`。
- 辨识度问题不在文字对比度（正文对背景 14.4:1），而在**面与面分不开**：面板对背景 1.15:1、分隔线对背景 1.57:1，背景相对亮度 0.0098。

### 10.2 令牌清单与命名

命名规则：`<用途>.<变体>`，按语义命名，不按色相命名（不出现 gold、cyan 之类）；令牌名是 `StringName` 常量，集中声明在 `ui/visual_theme.gd::TOKENS`。
片零的初值逐个等于现有颜色，因此片零合入后界面像素不变。

| 令牌 | 用途 | 片零初值（来自现有常量或字面量） | 随角色换 |
| --- | --- | --- | --- |
| `surface.bg` | 战斗页与抽屉背景 | `INK` 17191f | 是 |
| `surface.panel` | 面板、按钮常态底 | 22252d（`button_style` normal） | 是 |
| `surface.raised` | 悬停底 | 333741 | 是 |
| `surface.pressed` | 按下底 | 3d3b35 | 是 |
| `surface.disabled` | 禁用底 | 191b21 | 是 |
| `surface.hud` | 顶栏、坞底 | `HUD` 101217 | 是 |
| `surface.input` | 输入框底 | 0d1923 | 是 |
| `line.border` | 面板描边 | `GOLD` 暗 50% | 是 |
| `line.hairline` | 分隔线、禁用描边 | `HAIRLINE` 383b43 | 是 |
| `text.body` | 正文 | `TEXT` eee8d9 | 是 |
| `text.muted` | 次要文字 | `MUTED` a5b3bd | 是 |
| `text.on_accent` | 主按钮上的文字 | `HUD` 101217 | 是 |
| `accent.primary` | 强调、主按钮、行动树连线 | `GOLD` c9ad79 | 是 |
| `accent.focus` | 焦点框、选中、信息强调 | `CYAN` 89d6d2 | 是 |
| `state.danger` | 危险、施法率过低、存档失败 | `RED` ed9393 | 是 |
| `state.target` | 滤镜之上合法目标的描边 | `CYAN` 89d6d2 | 是 |
| `filter.dim` | 选目标滤镜 | 黑色 55% | 否 |
| `filter.wheel` | 打开的行动树下的压暗 | 黑色 65% | 否 |
| `resource.energy` | 能量 | 片零从能量圆章 `EnergyMedallion` 的现有绘制取值 | 否 |
| `resource.mana` | 魔力、魔瓶液面 | `BORDER_MANA` 8fd3ee | 否 |
| `resource.pleasure` | 快感 | `OVERLOAD` ed82b9 | 否 |
| `power.<类型>` | 能力球外圈（第 5.3 节） | 由片五按能力类型登记 | 否 |
| `card.*` | 卡面配色（稀有度、边框三态） | `ui/card_face.gd` 现有字面量与 `BORDER_*` | 否 |

- 「随角色换」为否的令牌只有一套值（规则色与卡面不随角色变）；仍走令牌，留出以后改的空间。
- 新令牌只能加进 `TOKENS`；绘制代码出现未登记的令牌名由第 10.4 节检查判红（不在运行时兜底成某个颜色）。

### 10.3 按角色切换的唯一入口

- 数据：`ui/visual_theme.gd::PALETTES`——`default` 一套完整令牌表；每个角色键（`original`、`witch`）只写与 `default` 不同的令牌（覆盖表）。片零时两个角色的覆盖表都为空。
- 纯函数 `ui/visual_theme.gd::palette(character_id) -> Dictionary`：`default` 合并该角色覆盖表；未知角色回落 `default`。
- 读：绘制代码只经 `ui/visual_theme.gd::color(token)` 取色；`button_style`、`surface`、`hud_surface`、`window_frame`、`controls` 内部同样改读令牌。
- 写：`ui/visual_theme.gd::use_palette(character_id)` 写静态 `_active`；它只由 `ui/main.gd::_apply_character_palette(character_id)` 调用。
  后者在「当前角色」与已应用的角色不同时执行：`use_palette`、换根 `Theme`（`Palette.controls()`）、整页重绘一次；否则直接返回（增量：每次渲染只比较一个字符串）。
- 「当前角色」：局内＝`view.character_id`（开局、读档、重开时随之变化）；主页＝`selected_character`（切换角色下拉时预览配色）。
- 切换只发生在开局、读档、重开与主页切换角色这几个阶段切换点，不在点击与提交路径上（符合 `docs/spec/response-pipeline.md` 的全量重算限制）。

### 10.4 迁移写死颜色的清单与检查方法

| 组 | 文件 | 写死处数 | 何时迁 |
| --- | --- | --- | --- |
| A 底层 | `ui/visual_theme.gd`、`ui/main.gd`、`ui/shell/` 下 `.gd` 与 `ui/shell/header.tscn`、`ui/battle/` 下现有文件 | 84 处＋3 行 | 片零 |
| B 战斗页呈现 | `ui/arena.gd`、`ui/status_icon.gd`、`ui/intent_icon.gd`、`ui/card_face.gd`、`ui/drag_targets.gd`、`ui/mana_flask.gd`、`ui/quick_release_bar.gd`、`ui/resource_feedback.gd`、`ui/combat_feedback.gd`、`ui/enemy_feedback.gd`、`ui/battle_feed.gd`、`ui/card_motion.gd`、`ui/card_interaction.gd`、`ui/first_turn_presenter.gd`、`ui/capture_bind_effect.gd`、`ui/relic_icon.gd`、`ui/drop_target.gd`、`ui/equipment_target_face.gd`、`ui/equipment_lock.gd` | 156 处 | 片零（与 A 同批；常量名引用同批改为 `color(token)`） |
| C 非战斗页 | 其余文件（商店、塔路地图、主页、奖励、事件、地牢背景、图鉴等） | 74 处 | 片十四（可与片一以后各片并行） |

检查方法（片零落地，`tests/architecture_cases.gd` 新增一个测试方法 `palette_tokens_only`）：

1. 源文本扫描 `ui/**/*.gd` 与 `ui/**/*.tscn`：上面的正则命中只允许出现在 `ui/visual_theme.gd::PALETTES` 内；
   例外两类——完全透明 `Color(0,0,0,0)`／`Color.TRANSPARENT`，以及 RGB 全为 1、只改透明度的调制色 `Color(1,1,1,a)`（淡入淡出，不是配色）。
2. C 组文件在片十四前登记在该测试的待迁表里，记录每个文件当前处数；处数只许减少，减到 0 即从表中删除（棘轮），新文件不得进表。
3. 常量名 `GOLD`、`CYAN`、`MUTED`、`INK`、`HUD`、`HAIRLINE`、`OVERLOAD` 除 `ui/visual_theme.gd` 外不再被引用（片零删除 `ui/main.gd` 的 `const GOLD=Palette.GOLD` 等别名）。
4. 源码中出现的每个 `color(&"…")` 令牌名都在 `TOKENS` 中登记。
5. 负例：在任一 B 组文件临时加一处 `Color("123456")`，该测试必须判红（敏感性实验，片零报告附结果）。

### 10.5 逐角色配色（示意、待定）

以下色值是**示意、待定**：主题色来源与对应关系本轮不定，人定色后只改 `PALETTES` 的角色覆盖表，令牌层与各片代码不动。
示意的派生规则（由主题色相 h）：背景 (h, 16%, 19%)、面板 (h, 20%, 27%)、描边 (h, 40%, 58%)、正文 (h, 30%, 95%)、次要文字 (h, 18%, 78%)、强调 (h, 62%, 77%)、
强调上文字 (h, 40%, 13%)、危险 (2°, 90%, 76%)、能量 (43°, 80%, 70%)、可选目标描边取与主题色拉开的色相。示意取 h＝350° 与 262° 两例。

| 示意（待定） | `surface.bg` | `surface.panel` | `line.border` | `text.body` | `text.muted` | `accent.primary` | `text.on_accent` | `state.danger` | `state.target` | `resource.energy` |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 示意 A（h 350°） | #38292b | #53373c | #bf6977 | #f6eef0 | #d1bdc0 | #e9a0ac | #2e1418 | #f98e8b | #5ff2de | #f0cd75 |
| 示意 B（h 262°） | #2e2938 | #413753 | #8869bf | #f1eef6 | #c4bdd1 | #bba0e9 | #1e142e | #f98e8b | #f2d05f | #f0cd75 |
| 现状（片零 `default`） | #17191f | #22252d | #383b43 | #eee8d9 | #a5b3bd | #c9ad79 | #101217 | #ed9393 | #89d6d2 | — |

对比度（WCAG 相对亮度公式；人定色后按同一张表复算，下限是验收线）：

| 组合 | 下限 | 示意 A | 示意 B | 现状 |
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

结论：按示意规则调亮后，背景亮度约为现状的 2.6 倍，描边对背景从 1.57 提到 3.2 以上（达到非文字界面元素 3:1），全部文字组合 ≥ 4.5:1。
数值由示意图配色脚本按上表色值计算；片十二在人定色后以测试复算。

## 11. 删除表、模块切分与依赖

### 11.1 删除表

| 第一版控件或函数 | 替代入口 |
| --- | --- |
| `ui/battle/action_menu.gd`（面板、行、格、页签与收起手势） | `ui/battle/action_tree.gd`＋`ui/battle/radial_layout.gd` |
| 面板 `BasicActionRail`、切页键 `ActionRailToggle` | 树的四个类 |
| 旧挣脱格 `QuickRelease_region_head`、`QuickRelease_region_upper`、`QuickRelease_region_intimate`、`QuickRelease_region_lower`，格内 `QuickEquipmentPrevious_*`／`QuickEquipmentNext_*`、左右切换、右键循环、拖牌接收、⇄ 翻页 | 全部撤下。查看走「+」或 B，徒手走解下，牌走手牌。保留装备详情 `QuickRelease_<装备 id>` 与手动松解，禁止按前缀整删 |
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
| `ui/main.gd` 的 `const GOLD=Palette.GOLD` 等颜色别名与各文件的颜色字面量 | `ui/visual_theme.gd::color(token)`（片零、片十四） |
| 键名 `strike`、`kick`、`heavy`、`fireball` | `page_1`…`page_4`（第 8.3 节迁移；默认键不变） |

### 11.2 切片

共同约定沿用第一版第 6.0 节（每片合入后可玩、同一区域只有一种实现、测试助手唯一适配点 `tests/ui_smoke.gd`、生成物只经生成器、判据表冲突按并集合并后跑 `-Suite architecture`）。
门禁在 `spire-godot/` 下执行；改 `docs/spec`／`docs/design` 的切片加跑 `tools/check-docs.ps1`。每片完成定义见本节末。

本次各片共同的流程（人已裁定）：

- **每片跑全部 UI 套件**：每片门禁的 UI 部分一律 `-UI -UISuite all`；各片依赖表里列出的测试文件是重点套件，不是门禁范围的上限。
- **每片做独立审查**：按 `skills/spire-validation-release/SKILL.md`「审查流程」派新会话审查，审查者只读。
- **每片三视口 × 三状态截图，人看过再合入**：三视口 1920×1080、1280×720、2400×1080；三状态为常态、展开（行动入口展开）、选目标。
  截图用 `tools/check.ps1` 的 `-Screenshots` 参数（逗号分隔文件名；`tests/ui_smoke.gd::capture` 只在文件名被点名时写 `res://build/<文件名>`），例如：
  `& tools/check.ps1 -UIOnly -UISuite all -Screenshots ui-v2-1920x1080-idle.png,ui-v2-1920x1080-open.png,ui-v2-1920x1080-target.png,ui-v2-1280x720-idle.png,ui-v2-1280x720-open.png,ui-v2-1280x720-target.png,ui-v2-2400x1080-idle.png,ui-v2-2400x1080-open.png,ui-v2-2400x1080-target.png`。
  九个截图名与产出它们的测试方法由片零新增；之后改变「展开」「选目标」到达方式的切片（片八、片九）同批改该方法的输入路径；需要新增截图名的切片在本片内登记（片十二的小魔女常态 `ui-v2-<视口>-idle-witch.png`）。
  截图随切片报告交协调者，人看过后才合入；截图不入库。

```mermaid
flowchart LR
  S0[片零 配色令牌层（首片）] --> S2[片二 区划 v2]
  S0 --> S3[片三 详情入口与第二次点按]
  S0 --> S10[片十 设置键与键位表]
  S0 --> S12[片十二 调亮与逐角色色值（待定色）]
  S0 --> S14[片十四 非战斗页颜色迁移]
  S1[片一 测量口径] --> S13[片十三 收尾与验收线]
  S2 --> S4[片四 立绘列]
  S2 --> S5[片五 战斗区]
  S2 --> S6[片六 顶栏与设置迁入]
  S2 --> S7[片七 底部与手牌持握]
  S2 --> S8[片八 环形行动树]
  S3 --> S4
  S3 --> S5
  S3 --> S7
  S3 --> S8
  S15[片十五 脱缚选择] --> Motion[脱缚选择动效] --> S8
  S10 --> S8
  S8 --> S9[片九 选目标态]
  S8 --> S11[片十一 页键钉住与叶快捷键]
  S10 --> S11
  S4 --> S13
  S5 --> S13
  S6 --> S13
  S7 --> S13
  S9 --> S13
  S11 --> S13
```

- 片零是首个实现片：其余改产品代码的切片都在片零合入后开始，新写代码只用令牌，不写颜色字面量（片零的检查判红）。
- 片一只改测试，可与片零并行。
- 片零之后：片二、三、十、十四互不相交，可并行；片十二等人定色后再开始。
- 片八另依赖片十、片十五及其动效表。与片五至七共用 `ui/main.gd`，按函数交接，片七的 `refresh_hints` 与片八串行；
  片九与片十一都在片八之后，二者同改 `ui/keyboard_input.gd` 的不同函数，可并行但合入时按并集合并后重跑 `-Suite architecture`。

#### 片零：配色令牌层（首片）

- 域：`ui/visual_theme.gd`（`TOKENS`、`PALETTES`、`palette`、`color`、`use_palette`、`_active`；`surface`／`button_style`／`style_button`／`hud_surface`／`window_frame`／`controls` 改读令牌）；
  `ui/main.gd::_apply_character_palette`（新，唯一切换入口）与删除 `const GOLD=Palette.GOLD` 等别名；第 10.4 节 A、B 两组文件的颜色改为 `color(token)`；
  `ui/home_screen.gd`（切换角色时经 `_apply_character_palette` 预览）；
  三视口截图的测试方法与密度接缝：`ui/main.gd::density_override`（浮点，0＝读屏幕；只在 `ui/main.gd::_refresh_battle_metrics` 读取，用来在桌面测试中得到粗粒度令牌），
  `tests/display_ui_cases.gd` 新增测试方法 `battle_three_viewports`（经 `t.root.size` 与 `density_override` 切三视口，真实输入到达三状态，按九个截图名调用 `t.capture`）。
- 依赖表：上列文件；`tests/architecture_cases.gd`（`palette_tokens_only`，第 10.4 节五条）、`tests/display_ui_cases.gd`；`docs/spec/battle-ui-dependencies.md`（配色读取边）。
- 行为不变：两个角色的覆盖表为空，`default` 逐个等于现有颜色；截图与改前像素一致（片零报告附九张改前、改后截图的逐像素差异计数）。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite all`；`& tools/check-docs.ps1`。

```gherkin
功能: 配色令牌层
  场景: 行为不变（正例）
    假如 原角色开局，片零前后各截一次 ui-v2-1920x1080-idle.png
    那么 两张截图逐像素相同；visual_theme 的 color("accent.primary") 等于改前 GOLD
  场景: 写死颜色（最近反例）
    假如 在 ui/arena.gd 临时加入 Color("123456")
    那么 palette_tokens_only 判红并指出该文件；撤回后判绿
  场景: 未登记令牌（边界）
    假如 源码中出现 color(&"surface.unknown")
    那么 palette_tokens_only 判红
  场景: 唯一切换入口
    当 同一局内连续渲染 10 次
    那么 _apply_character_palette 只执行一次切换；未知角色回落 default
```

#### 片一：测量口径（只改测试）

- 域：`tests/display_ui_cases.gd` 新增测试方法 `battle_info_budget`（第 2.3 节；只报告不判线，改前数字写验证记录）。
- 依赖表：`tests/display_ui_cases.gd`；`tests/check_index.json` 只经 `tools/check-index.ps1 -Write`。
- 门禁：`& tools/check.ps1 -UIOnly -UISuite all`。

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
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite all`。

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

#### 片三：统一详情入口与触屏「第二次点按即执行」

- 域：新增 `ui/battle/detail_hint.gd`；`ui/main.gd::_show_term` 守卫；`ui/touch_input.gd` 的点按／长按分类与 `armed`（`arm`／`disarm`，第 4.2 节；不计时，无新时长常量）；
  迁移 `_status_control`、`_relic_row`、`_sync_enemy_intent_icons` 的悬停连线到 `attach`。
- 依赖表：`ui/battle/detail_hint.gd`、`ui/main.gd`（上列函数）、`ui/touch_input.gd`、`tests/touch_ui_cases.gd`、`tests/display_ui_cases.gd`；`docs/design/input-controls.md`。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite all`；`& tools/check-docs.ps1`。

```gherkin
功能: 触屏首次点按看详情、再点执行
  场景: 首次点按操作件（正例）
    当 手指在结束回合上轻点一次并松开
    那么 显示结束回合详情，结束回合为选中项，回合未结束，快照不变
  场景: 再点同一项（正例）
    当 随后再轻点结束回合（间隔 0.2 秒；另测间隔 5 秒）
    那么 两种间隔都提交一次结束回合，详情收起，选中项清空
  场景: 中间点了别处（最近反例）
    当 轻点结束回合，再轻点空白，再轻点结束回合
    那么 只显示两次详情，不提交
  场景: 局面变化（边界）
    当 轻点结束回合后视图版本变化，再轻点结束回合
    那么 只显示详情，不提交
  场景: 长按
    当 在结束回合上按住 0.4 秒后松开，再轻点一次
    那么 第二次轻点提交一次
  场景: 信息件与导航件
    当 轻点意图图标
    那么 显示意图详情；轻点道具图标直接打开道具抽屉；拖牌经过意图图标时不显示意图详情
```

#### 片四：立绘列（依赖片二、三）

- 域：`ui/shell/body_sidebar.gd`／`.tscn`（满高立绘、「+」、删四区角标文字）；`ui/main.gd::_sync_hero_stage_meters`、`_sync_stage_meter`（改写快感／捕缚行）、
  `_build_resource_bar` 中左栏资源框的删除、`_dwell_body_overlay` 的停留目标；`ui/battle/body_overlay.gd` 的 `detail_rect`／`card_rect`（不盖立绘列）。
- 依赖表：上列文件；`tests/body_layout_ui_cases.gd`、`tests/guard_ui_cases.gd`、`tests/hero_art_ui_cases.gd`、`tests/ui_smoke.gd`（`inspect_body`、`reveal_body`）；
  `docs/spec/release-interface.md`（第 11.3 节点名段落）、`docs/spec/battle-ui-dependencies.md`。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite all`；`& tools/check-docs.ps1`。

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
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite all`；`& tools/check-docs.ps1`。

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
  场景: 状态球打开全部列表
    当 点按人像下方任一状态球
    那么 打开全部状态列表并选中该状态；敌人状态球只显示详情（最近反例）；S 键照旧打开列表
  场景: 台词
    当 敌人 2 说话
    那么 气泡尾巴指向敌人 2 立绘顶边中点，气泡在 stage 内
```

#### 片六：顶栏与设置迁入（依赖片二）

- 域：`ui/shell/header.gd`／`.tscn`（隐藏层数、先后手、警戒、距墙文字；道具图标行；三个导航图标；节点名 `OpenItems`、`OpenDeck`、`OpenMap`、`OpenMenu` 保留）；
  新 `ui/battle/nav_icons.gd`（地图、卡组、设置三个代码绘制的矢量图标）；`ui/main.gd::_relic_row`（宿主移到 `relics`）、`_feedback_entry`（移入菜单）、`_menu_drawer`、`_drawer_key_hit`。
- 依赖表：上列文件；`tests/interface_ui_cases.gd`、`tests/service_ui_cases.gd`、`tests/item_inventory_ui_cases.gd`、`tests/display_ui_cases.gd`、`tests/route_ui_cases.gd`；`docs/design/input-controls.md`、`docs/spec/release-interface.md`、`docs/spec/run-review.md`（入口位置）。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite all`；`& tools/check-docs.ps1`。

```gherkin
功能: 顶栏与设置
  场景: 战斗常态（正例）
    那么 顶栏不显示层数、先后手、警戒度、距墙文字与教程书，左段没有控件；道具每件一个图标；地图、卡组、设置三个图标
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
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite all`；`& tools/check-docs.ps1`。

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
    那么 每张至少露出卡宽的 38% 以上且不越过牌堆；静止时下缘低于画布底边、可见高度不小于 hit；悬停任一张时整张在画布内
  场景: 没入部分的悬停（边界）
    当 指针停在某张静止牌可见部分的最下一行
    那么 该牌抬起后指针仍在其矩形内，连续 30 帧不出现收起再抬起
  场景: 重叠处归上层（最近反例）
    当 点按两张牌重叠的区域
    那么 选中的是右邻（上层）那张
  场景: 结束回合
    那么 结束回合键显示「结束回合」与「第n回合」，英文显示「End Turn」与序数「Nth Turn」
```

#### 片八：环形行动树（含片十五动效前置）

仅规划，`needs-human-review`。新增依赖边与键表兼容须经协调者记录切分与方案审阅。八三涉及第 0 节指令装配文件内旧分支的删除及第 12 节解下键选择，批准前不实施。共用片零、二、三、十、十五的现有接口。先合手牌悬停修复，核对 `ui/main.gd::_card` 的调用契约后做动效，再接树。悬停的 `ui/card_interaction.gd`、`ui/card_face.gd`、`ui/departure_screen.gd`、`ui/reward_screen.gd` 不在本批写面。动效不改 `_card`，树与悬停同文件不同函数。动效和树都动 `tests/body_layout_ui_cases.gd`、判据表、派生文件和契约，串行重生。片九与片十一后接。

| 子片与前置 | 允许改动（含对应判据） | 单独可验结果 |
| --- | --- | --- |
| 甲一，片十五后 | 拟增 `ui/battle/battle_motion.gd`，`ui/battle/restraint_picker.gd` 的 `configure`、`_build`、`_place_stroke`、`_update_values`、`_process`、`_apply_motion`、`_back_out`、`_reveal`、`_draw_rings`、`_dim`、`_input`，`ui/battle/durability_stroke.gd` 的 `_draw`，`tests/body_layout_ui_cases.gd` | 进场、摊开与压暗按第 7.4.1 节走完，重建不重播，终位直接可点 |
| 甲二，甲一后 | 同一数值表与选择器的 `_set_expanded`、`_pointer_close`、`_input`、`_apply_motion`、`_dim`、`leave` 和 `configure`，同一测试文件。`ui/main.gd::_restraint_choose` 只作调用核对 | 收拢与提交独立淡退，任何下一次输入不等动画 |
| 八一，甲二后 | 拟增 `ui/battle/radial_layout.gd`，`tests/display_ui_cases.gd` | 最早可单独合入，仍玩原菜单。验证无外圈触发点、缺类、两档命中与容量 |
| 八二，八一后 | `ui/main.gd` 与 `ui/first_turn_presenter.gd::_step` 的形态写入、`ui/main.gd::_build_action_rail`、`_body_overlay_sync`，`ui/battle/action_icons.gd`、`ui/battle/action_menu.gd` 的图标工厂，`ui/keyboard_input.gd` 的 `select_attack`、`refresh_choices`，`ui/target_queries.gd` 的 `release_offers`、`release_offers_from`，`tests/basic_attack_ui_cases.gd`、`tests/keyboard_ui_cases.gd`、`tests/body_layout_ui_cases.gd`、`tests/target_sidebar_ui_cases.gd` | 原菜单可玩。解除目标选择对旧按钮名的依赖，迁出图标工厂。只扩展查询接受徒手来源，验证行归并、火球与牌隔离，不挂临时入口 |
| 八三，八二与写面批准后 | 下列接线清单。原子替换菜单并清退旧键 | **最早可单独合入并试玩新轮盘**。静态树的攻击、施法、解下、自身均可完成，无需八四、片九或十一 |
| 八四，八三后 | 八三拟增的 `ui/battle/action_tree.gd`、拟增 `ui/battle/motion_trail.gd`、甲一拟增的数值表、`ui/main.gd` 输入与退层、`ui/keyboard_input.gd`、`ui/touch_input.gd`，`tests/basic_attack_ui_cases.gd`、`tests/touch_ui_cases.gd`、`tests/keyboard_ui_cases.gd`、`tests/body_layout_ui_cases.gd` | 先快后慢与打断完整，解下从里圈直接交给选择器，减弱与静态树行为一致 |

八三接线清单：

- 拟增 `ui/battle/action_tree.gd` 只收行、几何、颜色和回调。删 `ui/battle/action_menu.gd` 及配套 UID。`ui/main.gd` 限第 7.2.2、9、11.1 节入口与旧页状态、`_present_needs_full_render` 的旧页条件、`_select_enemy`、`_bottom_controls`、`_body_details` 调 `_equipment_tile` 的浏览展开联动及 `PRESENT_ADJACENCY`。`ui/battle/action_icons.gd` 用现有纹理与程序绘制区分类和部位。`candidate_buttons` 按显示键注册叶，收起撤销。解下触发器不注册为任一件的提交按钮。
- **旧入口核对。** `ui/quick_release_bar.gd::build` 只有查看与切换、拖牌接收及提示，没有其它独占指令。删 `build`、`toggle`、`activate`、`refresh`、`update_tile` 以及旧格专用查询和箭头，`ui/drag_targets.gd` 撤两处刷新。`ui/main.gd` 撤 `quick_release_open`、`quick_release_region`、`quick_release_parts`、`quick_release_targets`、`quick_release_source` 及旧页签键，`ui/first_turn_presenter.gd::advance` 撤旧页复位。`ui/command_routes.gd::_card_intent` 仅拟删读取旧区的改道分支，回到 `_activate_card` 已有回落。该文件超出第 0 节原边界，须单列批准，保持 `ui/command_router.gd::ROUTES`、装箱和提交语义不变。
- **保留功能。** 查看部位、锁、耐久与紧度从身体入口进，`ui/keyboard_input.gd::cycle_region` 仅在独立 `browse` 保留详情的 ←／→。`ui/quick_release_bar.gd::cycle` 在该模式沿用 `ordered_equipment`、`select` 与 `reveal`，当前件只由 `select` 写 `quick_release_inspected` 供详情展开，关层清除，不影响出牌。保留选择器排序和探索火球的 `first`、`message`。`ui/main.gd::_equipment_tile` 的一键解除、`_equipment_actions` 的手动松解、禁用原因与火球照旧。牌的目标、预览、原因与具体件确认回到手牌和选择器。删 `ui/target_queries.gd` 中仅供旧格的 `release_choices`、`release_candidate`，将 `tests/item_card_cases.gd`、`tests/link_cases.gd`、`tests/target_sidebar_ui_cases.gd` 的原目标、面、错版和不改投断言迁到共享查询及真实选框。
- `ui/keyboard_input.gd`、`ui/touch_input.gd` 接第 7 节输入、退层与详情。`ui/key_bindings.gd`、`tests/keyboard_ui_cases.gd`、`tests/home_persistence_ui_cases.gd`、`tests/persistence_cases.gd`、`docs/spec/save-fixed-points.md` 限第 8.3 节兼容。按 `docs/guide/localization.md` 维护 `assets/localization/zh_CN.json`、`assets/localization/en_US.json`、`assets/localization/ja_JP.json` 及 `tools/build_japanese_catalog.py` 对应语义键。不得改规则、游戏存档或悬停文件。
- `tests/ui_smoke.gd` 的 `action_button`、`drag_control_to` 先真实点入口和类，`tests/recipe_driver.gd` 按形态选叶，`tests/display_ui_cases.gd::battle_three_viewports` 改展开与目标到达方式。旧节点、换形态、先点叶再点目标的断言只准改 `tests/` 下这些 `*_ui_cases.gd` 的对应场景，原费用、失败、回滚与无穿透证据保留：
  `basic_attack`、`keyboard`、`wall`、`action_copy`、`body_layout`、`target_sidebar`、`touch`、`display`、`interface`、`witch_character`、`witch_revision`、`card_power`、`enemy`、`equipment`、`guard`、`event`、`impact_feedback`、`localization`、`normal_play`、`prison`、`status`、`trader`、`endless_war_goddess`、`kip_up`、`card_interaction`。

每子片另限受影响的 `tests/architecture_cases.gd`、`tests/mutations.json`、`tests/check_index_edges.gd`、`docs/spec/release-interface.md`、`docs/spec/battle-ui-dependencies.md`、`docs/spec/response-pipeline.md` 与 `docs/design/input-controls.md`，只在实现时同步。生成的 `.gd.uid` 随对应脚本。门禁按第 11.2 节共同约定逐片执行：

- 在 `spire-godot/` 用 `& $env:GODOT_BIN --headless --path . --script res://tools/build_state_readers.gd -- --write` 重生 `tests/state_readers.json`、`& tools/check-index.ps1 -Write` 重生 `tests/check_index.json`。`& tools/check.ps1 -Suite runner,architecture -UI -UISuite all`（八三改用 `-Suite runner,architecture,localization,persistence,item_cards,links,equipment,special_equipment`，UI 仍全跑），`& tools/check-docs.ps1`，`git diff --check`。八三另跑 `& tools/check.ps1 -Suite recipe -TimeoutSeconds 1800` 覆盖实际变更的路线助手。按变更逐一串行 `& tools/check-mutation.ps1 -Check <判据名>`，必须命中对应失败且原字节恢复。
- 清洁核对 `slice_dependency_directions`、`battle_presenters_never_write_host_fields`（八三同步换掉检查与突变的旧文件锚点）、`action_menu_open_single_writer`、`dismiss_top_layer_callers`、`SECTION_BODIES` 与邻接表。八二核对三种来源互不混用，八三另核 `instruction_router_single_entry`、旧页引用清零及 `restraint_rank_order`，补灰框误提交、跨版本提交、旧键毁表的负例。加固档次待协调者指定，域为原角色／小魔女 × 桌面鼠标键盘／触屏 × 减弱开关，树另交叉默认展开开关，覆盖三视口和四相位可达分支。每子片在真实界面按下列步骤与第 14 节对应步骤操作，观察版本、费用、目标、节点与时序，截图和审查按共同约定，缺项不算通过。
- 甲一把 `tests/body_layout_ui_cases.gd::restraint_motion` 的 `ENTER_LIMIT=0.2`、`SLIDE_LIMIT=0.12` 与旧断言消息换成 `ENTER_SECONDS`、`SLIDE_SECONDS+SLIDE_SPAN`，`motion_settled` 增查描线与压暗。甲二把 `restraint_pick_settle` 的 `LEAVE_LIMIT_MS=120` 改取 `LEAVE_SECONDS` 换算毫秒，保留两最长帧容差。两处都要查过程与终点，独立核对总长分解、起止顺序及归一化中点，不能仅放宽上限。
- `tests/mutations.json` 的 `restraint_pick_settle` 旧锚是 `const LEAVE_SECONDS=0.12` 改 0.9，迁为只拉长实际离场 Tween、保持预算常量不动。`restraint_motion` 原锚是去掉 `id==expanded` 静止保护，保留该负例，补匀速、无淡出与超长段负例。复核 `restraint_expand_overlay` 的停留区与 `restraint_close_swallow` 的同帧保护。`restraint_durability_stroke` 保留原比例、起点与颜色检查。
- `docs/spec/release-interface.md`「界面状态」在甲一替换「入场不超过 0.2 秒」「选项卡滑出不超过 0.12 秒，压暗 0.08 秒内淡入」「只改框的画面子节点」；甲二区分「收起当帧完成」的逻辑和画面，改「选定后的演出」旧 0.12 秒及常量归属。同步 `docs/spec/response-pipeline.md` 的 `body_details` 逐帧边界和离场上限、`docs/spec/battle-ui-dependencies.md` 的绘制边。八二同步共享目标查询的来源与去重。八三改「行动菜单」「快捷目标循环、详情联动与探索火球术」「输入域」，并同步「界面状态」的徒手来源与失效、响应管线旧页字段、键位导入。

```gherkin
功能: 脱缚选择可连续操作
  场景: 甲一 首次、重建和叠层
    假如 两侧有单行、满行或需分页的框，含灰框和多件叠层
    当 点束具目标牌，中途刷新，再悬停或长按叠框
    那么 逐行引线、框、描线依次启动且同钟不重播，末行在 ENTER_SECONDS 内落稳
    而且 压暗在 DIM_FADE 内到位，末卡在 SLIDE_SECONDS 加 SLIDE_SPAN 内落稳，宿主不动
    当 另轮在进场或滑动中点终位
    那么 灰框只显原因，可用框版本只增一，减弱时首帧落稳且无浮动

  场景: 甲二 收拢、提交与打断
    假如 打开叠层
    当 点外并同帧落第二指，再重新打开
    那么 只收层，焦点回宿主，收尾不接输入，重新打开只见一层
    当 点可用卡后分别等待、立即按键、点击或触屏按下
    那么 等待时先回退再交叠淡出，到 LEAVE_SECONDS 已清除，打断时下层收到该输入一次
    而且 旧版本拒绝无消费，减弱时成功也当帧移除，两者均不留遮罩

功能: 环形行动树
  场景: 八一 布局容量
    假如 两角色分别取缺类、单叶、全部形态和最大命中区
    当 输入单类与全开布局
    那么 连线归属正确，逐对中心距含首尾达标，命中圆均在 tree_bounds 内
    而且 解下固定在 135°，单独存在时外圈为空，全开没有解下的叶或外连线

  场景: 八二 现有目标通道
    假如 旧菜单仍在，场上有两个敌人
    当 页键选肘击后点第二敌，另轮选火球点人像，再取消
    那么 前者只打第二敌一次，后者只进选择界面并恢复火球，探索无人像时一步退出
    而且 魔女释放成功后形态复位，姿势切换后无失效形态，手牌仍能翻面
  场景: 八二 徒手行归并
    假如 从当前视图取徒手行，另在查询边界输入同件先无效后有效、两条有效、全无效与异物行
    当 分别查询徒手、牌、火球与旧版本来源
    那么 徒手按件稳定取首条有效或首条拒绝，过滤身外目标，旧版本为空，另两来源无徒手行
    而且 链接无槽行在两端指回同一条，带槽的牌只归对应端

  场景: 八三 类、记忆和输入
    假如 新战斗且默认展开关闭
    当 点圆钮，悬停或点类，手动展开自身，收整树后再开
    那么 首开只有里圈，类提示写定位，再开只自动展开自身，开合不改快照
    当 再点该类收外圈或换场再开
    那么 只有里圈，开启默认展开则一次全开且不读写记忆，重启保留开关不保留类
    而且 原角色单叶施法仍经类展开，小魔女不出现空攻击类，全灰类可看原因
    而且 触屏首次点叶仅出详情，换类后再点不执行旧叶，再点同一有效叶只执行一次

  场景: 八三 无片九也能完成行动
    假如 原角色有肘击两形态，小魔女有预备和释放行
    当 各自点连击叶或释放叶，再点合法敌人
    那么 先只记录形态和目标选择，肘击连击的 strike 为 1，费用和随机未变，再按正确版本提交一次
    而且 旧版本或不可用叶零提交，保留拒绝原因，拖攻击到敌人仍只结算一次
    当 另轮点深呼吸、姿态或魔女预备
    那么 各自收树立即提交一次，不出目标条，拖动姿态到人像仍可用
    而且 四种预备只在自身且保留当前敌人字段，释放只在施法，嘴部全体只确认一次

  场景: 八三 解下独立于牌
    假如 两角色分别在战斗、整备、休息、监狱的行动时段，手里没有挣扎牌
    当 战斗中先展开自身并收树，四相位分别单击、轻点或键盘确认解下
    那么 当帧收树，只有一个全身选择器，来源为徒手，无停放、手牌选择、混合目标或扣费
    当 分轮取消、点唯一可选件、点同一链接任一端、选只能松一档的件
    那么 取消零提交且战斗内原记忆不变，成功只对所点 id 提交一次并关闭，整件取下后框消失，只松一档则重开耐久等于落地值

  场景: 八三 灰框与失效
    假如 分轮准备空身、全锁、零能量、只剩无行特殊装备、同部位覆盖、已开锁项圈及可取特殊装备
    当 点解下，用鼠标、长按或 Tab 查看并尝试确认
    那么 空身灰节点有原因且不开层，其余均能查看，叠层能展开，灰框显示对应原因且无提交
    而且 项圈按双臂条件对照原行，特殊装备仅有效行可取，同版拒绝重建，换版再点旧框不扣费且不残留遮罩

  场景: 八三 入口隔离
    当 从手牌点选、按数字或拖到战场使用挣扎牌
    那么 先断言选择器存在且未扣费，再确认具体框，链接按端结算一次，捕缚与牢门原路径可达
    而且 树中无牌、旧格和翻页，身体详情仍可查看、按键浏览、一键解除、手动松解及火球自解

  场景: 八三 旧键兼容（解下键按第 12 节推荐项）
    假如 版本 2 含四个旧键、改过的页键、其它叶键、清除项、长按结束与钉页
    当 分别正常启动、从旧目录导入，保存再重启
    那么 只消去四键，旧 release 钉页回默认，其它有效钉页和改键不丢，空出的组合键可再分配
    而且 版本 1 迁移仍通，相似前缀的未知键、重复或 Esc 仍拒绝整表且不覆盖原文件

  场景: 八四 动效
    假如 分别用首次、记忆和全开进入
    当 依次观察 TREE_MOVE、TREE_INNER、按需 TREE_OUTER，收树观察 TREE_CLOSE
    那么 顺序与第 7.4 节一致，拖尾到位清除，淡出时圆钮已能重开
    当 另轮各段中途点击终位、中途画面位置或按 Esc
    那么 先结清全部预定段，只按终位处理一次，减弱时无等待或拖尾
    而且 中途点解下只进入选择一次，无所选类外圈残影或误点框，减弱开关中途切换不重播
```

#### 片九：选目标态（依赖片八）

- 域：扩展 `ui/battle/battle_filter.gd`、`ui/main.gd::_battle_filter_sync`（已有）、`_dismiss_top_layer`、`_notification`，`ui/keyboard_input.gd::draw_targets`、`cancel`，`ui/drag_targets.gd::highlight` 的显示衔接及数值表的 `FILTER_OPEN`。选择与提交沿用片八。
- 依赖表：上列文件与 `tests/keyboard_ui_cases.gd`、`tests/target_sidebar_ui_cases.gd`、`tests/basic_attack_ui_cases.gd`、`tests/touch_ui_cases.gd`、`tests/display_ui_cases.gd`、`tests/body_layout_ui_cases.gd`、`tests/architecture_cases.gd`，同步 `docs/spec/release-interface.md`、`docs/spec/battle-ui-dependencies.md`、`docs/design/input-controls.md`。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite all`；`& tools/check-docs.ps1`。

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
    那么 滤镜从中心展开用 FILTER_OPEN，动画中输入先跳终态；减弱动效时当帧完整
  场景: 触屏点目标一下即提交
    当 触屏下停放肘击后轻点敌人 2 一次
    那么 提交一次，不先显示详情
  场景: 火球自解、解下与手牌分流
    当 停放火球后点己方人像，再返回
    那么 同一滤镜改为脱缚选择模式，返回时恢复原目标，高亮和输入均无残留
    当 另轮点解下，或直接从手牌用挣扎牌
    那么 各自只出现脱缚选择层，不出现行动滤镜与停放图标，退回常态，框确认才提交
  场景: 版本变化
    假如 停放期间视图版本变化
    那么 回到常态
```

#### 片十：设置键与键位表（持久化面；片零之后可与片二、三、十四并行）

- 域：`ui/key_bindings.gd`（`ACTIONS` 中 `strike`／`kick`／`heavy`／`fireball` 改名 `page_1`…`page_4` 并新增第 8.1 节 `leaf_*` 条目、`LEAVES`、`_read_bindings` 迁移规则、未绑定、
  `pinned_category`、`VERSION`、键位页「清除」按钮）；`ui/keyboard_input.gd::refresh_hints` 中旧键名表；`ui/display_settings.gd`（`action_tree_both_rings` 读写）；
  `ui/main.gd` 设置抽屉 `ActionTreeBothRings` 复选框。
- 依赖表：上列文件；`tests/keyboard_ui_cases.gd`、`tests/display_ui_cases.gd`（设置项）、`tests/home_persistence_ui_cases.gd`、`tests/persistence_cases.gd`（旧目录导入）；`docs/design/input-controls.md`、`docs/spec/save-fixed-points.md`（「旧目录导入」键位一句）。
- 不得：改动现有条目的默认键（四个页键默认仍是 Z、X、V、F）；改 `display/reduced_card_motion` 键名。
- 门禁：`& tools/check.ps1 -Suite runner,architecture,persistence -UI -UISuite all`；`& tools/check-docs.ps1`。

```gherkin
功能: 键位迁移
  场景: 旧文件（正例）
    假如 一份无 version 的键位文件把肘击（strike）改成了 Q、没有任何 page_ 与 leaf_ 条目
    当 启动
    那么 page_1 为 Q，page_2、page_3、page_4 为 X、V、F，leaf_ 条目取默认组合键，hold_end 保留，文件写回 version 2
  场景: 默认撞键（边界）
    假如 旧文件把「地图」改成了 Ctrl+W
    那么 leaf_wall_toward 记为未绑定，地图仍是 Ctrl+W
  场景: 非法条目（最近反例）
    假如 文件中某条目含 Esc
    那么 整表丢弃，全部取默认，pinned_category 为空
  场景: 设置键
    当 勾选「默认展开行动」后重启
    那么 读回为真；文件中该键为非布尔时读回为假
```

#### 片十一：页键钉住与叶快捷键（依赖片八、十；只在桌面）

- 域：拟增 `ui/keyboard_input.gd::trigger_leaf`（键盘转入片八同一叶回调）、`ui/keyboard_input.gd::page_leaf`。`handle` 与 `ui/key_bindings.gd::match_key` 接 `page_*` 与 `leaf_*`，同文件拟增 `pin`。八三拟增的 `ui/battle/action_tree.gd` 接右键钉住（安卓不连线）、图钉与键名角标。只钉有叶的类，解下按第 12 节推荐项验收。
- 依赖表：上列文件；`tests/keyboard_ui_cases.gd`、`tests/basic_attack_ui_cases.gd`、`tests/touch_ui_cases.gd`（安卓分支）；`docs/design/input-controls.md`。
- 门禁：`& tools/check.ps1 -Suite runner,architecture,persistence -UI -UISuite all`；`& tools/check-docs.ps1`。

```gherkin
功能: 页键与钉住
  场景: 默认页（正例）
    假如 原角色、未钉住任何类
    当 树收起时按 X
    那么 正义飞踢进入选目标态（与改前 X 键行为相同）
  场景: 右键钉住（正例）
    当 展开树后右键「自身」，收起树，按 V
    那么 自身类第 3 片叶直接提交；重启后钉住的类仍是 self，四个页键角标在自身类前四叶上
  场景: 页内无此叶（最近反例）
    假如 钉住的类只有 2 片叶
    当 按 F
    那么 无效果，快照不变
  场景: 取消钉住与恢复默认（边界）
    当 再右键已钉住的类；另测「恢复默认键位」
    那么 两种情形都回到默认页，按 Z 为肘击
  场景: 叶键
    当 按 Ctrl+Q
    那么 深呼吸提交一次，树不展开
    当 小魔女按 Ctrl+1，再在具备释放条件时按 Ctrl+Shift+1
    那么 前者执行自身的手部预备，后者停放施法待点敌
  场景: 解下无叶（按推荐项）
    当 已钉自身时右键解下，另按未重绑的旧组合键
    那么 钉页不变，解下无图钉，未触发提交，仍可键盘聚焦解下并确认进入
  场景: 安卓
    假如 mobile 为真
    那么 设置无「键位」页签，右键类节点无效果，叶上无键名角标
```

#### 片十二：调亮与逐角色色值（依赖片零；等人定色后开始）

- 域：只改 `ui/visual_theme.gd::PALETTES` 的角色覆盖表（`original`、`witch`）为人定的色值；不改令牌层接口与各片代码。
- 依赖表：`ui/visual_theme.gd`；`tests/display_ui_cases.gd`（逐角色对比度复算）；`docs/spec/battle-ui-dependencies.md`。
- 新增截图名：`ui-v2-<视口>-idle-witch.png`（三视口，小魔女常态），由 `battle_three_viewports` 产出。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite all`；`& tools/check-docs.ps1`。

```gherkin
功能: 逐角色配色
  场景: 对比度（正例）
    那么 两名角色的配色都满足第 10.5 节对比度表的下限
  场景: 小魔女读档（正例）
    当 读取小魔女存档
    那么 界面按 witch 覆盖表着色；回到主页切换为原角色时预览原角色配色
  场景: 覆盖表缺项（边界）
    假如 witch 覆盖表只写了 surface.bg
    那么 其余令牌取 default
  场景: 未知角色（最近反例）
    假如 character_id 为未登记值
    那么 回落 default
```

#### 片十三：收尾与验收线（依赖片一、四至九、十一）

- 域：删除 `battle_metrics` 旧键；`docs/spec/battle-ui-dependencies.md` 收为索引；`docs/spec/release-interface.md` 被取代段落改写或删除；`battle_info_budget` 改为按第 2.3 节验收线判定。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite all`；`& tools/check-docs.ps1`；
  合入后 `& tools/check.ps1 -Suite recipe -TimeoutSeconds 1800`。

```gherkin
功能: 信息减量
  场景: 改后（正例）
    那么 常驻文字字数 ≤ 改前 × 0.40，常驻控件数 ≤ 改前 × 0.60，界面框面积 ≤ 15% 且 ≤ 改前 × 0.5
  场景: 规则信息仍可达（最近反例）
    当 逐个悬停或触屏点按第 2.2 节中隐藏或迁出的项
    那么 每项的规则数字都能在详情、设置菜单或地图页取得
```

#### 片十四：非战斗页颜色迁移（依赖片零；可与片一以后各片并行）

- 域：第 10.4 节 C 组文件的颜色改为 `color(token)`（缺令牌时先在 `TOKENS` 登记，初值等于原颜色）；清空 `palette_tokens_only` 的待迁表。
- 依赖表：C 组文件；`tests/architecture_cases.gd`；其页面所属的既有 UI 测试文件。
- 行为不变：非战斗页截图（各页既有截图名）改前改后逐像素相同。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite all`。

```gherkin
功能: 非战斗页颜色迁移
  场景: 待迁表清空（正例）
    那么 palette_tokens_only 的待迁表为空且判绿
  场景: 处数回升（最近反例）
    假如 迁移中某文件的写死处数比登记值多 1
    那么 palette_tokens_only 判红
```

完成定义（每片）：列出的门禁 `PASS`（UI 部分为 `-UISuite all`）、`summary.json` 为 `status=passed` 且非 `source_changed`；每个 Gherkin 场景有断言，同一功能的正例、最近反例、边界在同一测试方法里；
三视口 × 三状态九张截图已交协调者且人已看过；独立审查已完成且无未处理的发现；清洁者报告写明域；加固按协调者选档完成或经批准跳过；第 11.3 节点名段落同批改写。
未完成：任何门禁未跑或红、截图未经人看、未做独立审查、生成物手改、旧控件仍被调用、新控件绕过 `command_router`、新代码写颜色字面量、
测试经隐藏控件 `pressed.emit()` 通过、树或选目标态开合改变快照、键位文件读取让旧文件的自定义键丢失。

加固输入域（供协调者选档后展开）：角色 {原角色, 小魔女}；相位 {battle, prepare, rest, prison}；姿势 {站, 坐, 躺, 墙边坐}；距墙 {0, 1, 4, 7, 无墙}；
叶可用性 {全可用, 能量不足, 部位被缚, 次数用尽}；令牌 {桌面, 粗粒度}；输入 {鼠标, 键盘, 触屏首次点按, 触屏再点, 长按}；动效 {常规, 减弱}；默认展开行动 {关, 开}；
记住的类 {空, 有}；钉住的类 {空, attack, cast, release, self}；键位文件 {无, 旧版, 新版, 非法}；敌人数 {1, 2, 3}；能力数 {0, 3, 9}；捕缚 {无, 有}；语言 {简体中文, English, 日本語}。

### 11.3 契约改写清单

| 文件与段落 | 处理 | 切片 |
| --- | --- | --- |
| `docs/spec/release-interface.md`「场景结构」立绘坞与左栏三框几何 | 改为立绘列、顶栏、底部与区划 v2 | 片四、六、七 |
| 同上「界面状态」详情层打开方式 | 改为「+」；停留目标改为「+」 | 片四 |
| 同上「身体入口、区域与详情卡」「耐久条与严密度显示」 | 删四区角标常驻文字；详情层不盖立绘列 | 片四 |
| 同上「行动菜单（行动页／挣脱页）」及「快捷目标循环、详情联动与探索火球术」相关句 | 移除旧页与格，接圆钮、环形树、徒手来源与选目标态，保留独立详情和探索火球 | 片八、九 |
| 同上「捕缚条接收拖牌」 | 改为立绘列捕缚行＋详情层捕缚行 | 片四 |
| 同上「输入域」 | 改为第 4、7.6、8 节 | 片三、八、十一 |
| `docs/spec/response-pipeline.md` 节键表 `actions`、`posture`、`resources`、`body_bar` 与 `body_details` | 键内容随树与底部改写，写明减弱动效覆盖范围 | 片四、七、八 |
| `docs/spec/battle-ui-dependencies.md` | 第 11.4 节条目 | 片二至十三 |
| `docs/design/input-controls.md` 第 1.1、2、3、5 节 | 圆钮、触屏首次点按与再点、解下、退役旧键、页键与钉住、叶键、角标、安卓隐藏快捷键界面、减弱动效 | 片三、七、八、十、十一 |
| `docs/spec/battle-ui-dependencies.md` 配色读取与写入面 | 新增配色令牌层的读取边与唯一写入 `use_palette` | 片零 |
| `docs/spec/save-fixed-points.md`「旧目录导入」 | 键位文件按新读取规则导入 | 片十、八三 |
| `docs/spec/run-review.md` 入口位置 | 战斗内入口改为设置菜单 | 片六 |

### 11.4 依赖边（`docs/spec/battle-ui-dependencies.md` 的待改条目；本方案不改该文件）

「已落地文件」表待改：

| 文件 | 改动 |
| --- | --- |
| `ui/battle/action_menu.gd` | 删除行（片八）。`icon` 工厂移至 `ui/battle/action_icons.gd`，火球图标沿用既有主界面到图标的边 |
| `ui/battle/action_tree.gd` | 拟增行动树呈现者，只调用 `ui/main.gd` 交来的拟增回调 `on_leaf`、`on_category`（含解下）、`dismiss`，`on_pin` 留片十一 |
| `ui/battle/radial_layout.gd` | 拟增纯静态布局函数 |
| `ui/battle/motion_trail.gd` | 拟增残影与拉伸，只绘制 |
| `ui/quick_release_bar.gd` | 退出旧页呈现与拖放，仅留详情浏览、共用排序与探索火球辅助 |
| `ui/main.gd`、`ui/target_queries.gd`、`ui/battle/restraint_picker.gd` | 沿第 7.2.2 节既有依赖方向增徒手来源。选择器只读交入的框和回调，不直查候选或提交 |
| `ui/battle/battle_filter.gd` | 片十五已有，片九扩展行动模式与抬层 |
| `ui/battle/battle_motion.gd` | 拟增纯数值表，不读控件、View 或规则 |
| `ui/battle/detail_hint.gd` | 已有，树复用详情连线 |
| `ui/battle/nav_icons.gd` | 新增：地图、卡组、设置矢量图标，只绘制 |
| `ui/battle/power_orbs.gd` | 新增：能力球呈现者；行由 `ui/main.gd` 交入 |
| `ui/battle/wall_marker.gd` | 新增：墙与地面格，只绘制 |
| `ui/battle/battle_metrics.gd` | 片二已有第 3.2 节树区划和 `hero_rect`，旧键待消费者退出再删 |
| `ui/battle/hand_fan.gd` | 第 6 节持握参数（含 `REST_SCALE`、`SINK_MAX`） |
| `ui/visual_theme.gd` | 已有配色令牌层：`TOKENS`、`PALETTES`、`palette`、`color`、`use_palette`（片零） |

「允许的依赖边」新增：

| 从 | 到 | 说明 |
| --- | --- | --- |
| `ui/main.gd` | `ui/battle/action_tree.gd`、`ui/battle/power_orbs.gd`、`ui/battle/wall_marker.gd` | 树替换到 `ui/battle/action_menu.gd` 的边，滤镜和详情边已在 |
| `ui/battle/action_tree.gd` | `ui/battle/radial_layout.gd`、`ui/battle/motion_trail.gd`、`ui/battle/action_icons.gd`、`ui/battle/detail_hint.gd`、`ui/visual_theme.gd` | 布局、动画、图标、详情、配色 |
| `ui/battle/restraint_picker.gd`、`ui/battle/action_tree.gd`、`ui/battle/battle_filter.gd` | `ui/battle/battle_motion.gd` | 甲、片八、片九各自引入，供绘制计时 |
| `ui/shell/body_sidebar.gd`、`ui/shell/header.gd`、`ui/mana_flask.gd` | `ui/battle/detail_hint.gd` | 常驻控件挂详情 |
| `ui/shell/header.gd` | `ui/battle/nav_icons.gd` | 导航图标 |
| `ui/battle/power_orbs.gd`、`ui/battle/wall_marker.gd`、`ui/battle/nav_icons.gd` | `ui/visual_theme.gd` | 配色 |
| `ui/home_screen.gd` | `ui/visual_theme.gd` | 角色配色预览（只读令牌；预览经 `ui/main.gd::_apply_character_palette`） |
| `ui/` 下全部绘制代码 | `ui/visual_theme.gd::color` | 取色只经令牌（第 10.4 节） |

「禁止的边」新增：`ui/battle/radial_layout.gd` → 任何控件或 View；`ui/battle/action_tree.gd`、`ui/battle/battle_filter.gd`、`ui/battle/detail_hint.gd`、`ui/battle/power_orbs.gd` → `ui/target_queries.gd`、`ui/command_router.gd`、`ui/key_bindings.gd`、core、data；
任何文件为战斗页常驻控件设 `tooltip_text`（判据：`tests/architecture_cases.gd` 方向判据加源文本检查，片三落地）；
`ui/main.gd::_apply_character_palette` 以外调用 `ui/visual_theme.gd::use_palette`；`ui/visual_theme.gd::PALETTES` 以外写颜色字面量（判据：`palette_tokens_only`，片零落地）。

「写入面」改写为第 9.2 节表；「Esc 与安卓返回键」层序改为第 9.3 节；新增持久化写入面（第 8.3 节）。

## 12. 待人裁定（仍未定的项）

已被裁定覆盖并从本表删除（2026-12-10 两轮）：里圈外圈的出现方式、叶的粒度、滤镜范围与过程、停放位置、自身行动、触屏区分（第二次点按即执行）、
左下坞各元素去向、立绘合并、教程等迁出、减弱动效、敌名、「生命＋护甲」槽（删除）、Z／X／V／F（保留为页键，默认四种攻击形态 0）、钉快捷键（钉四个页键）、
触屏选目标（点一下提交）、角色状态抽屉（点状态球打开全部列表）、静止手牌没入底边与不压缩卡面、记住上次展开的类（同场显示态）、类节点提示写定位、安卓隐藏快捷键界面。

| # | 问题 | 选项 | 推荐与理由 | 影响 |
| --- | --- | --- | --- | --- |
| 1 | 角色主题色与逐角色色值（人原话「先搁置，反正变量化」；另一位作者提出深紫与浅蓝） | A 采用深紫与浅蓝，并定哪个角色用哪个；B 人另指定主题色；C 两名角色共用一套调亮后的配色 | **继续搁置到片十二开工前**：令牌层（片零）不依赖色值；定色后只改 `PALETTES` 覆盖表并按第 10.5 节下限复算 | 片十二 |
| 2 | 小魔女的默认页（小魔女没有四种攻击，Z／X／V／F 在默认页无叶可指） | A 小魔女的默认页＝施法类四个释放叶；B 默认页为空，需右键钉住后页键才生效 | **A**：页键开箱即用，预备仍可从自身或独立叶键进入；只是 `page_leaf` 的默认页按角色取，不加新键 | 片十一 |
| 3 | 解下没有叶后，桌面是否需要独立快捷键或钉页 | A 仅用圆钮与焦点确认，旧 `release` 钉页回默认。B 拟增单独可配的解下键，默认未绑定。C 可钉解下，仅第一个页键跳转，其余空 | **A** 保持页键只指向叶，不擅自挪用旧键。各案均无外圈，进入后仍须选件 | 八三、片十一 |
| 4 | 允许删除 `ui/command_routes.gd::_card_intent` 中旧页专属分支吗 | A 仅批准删除该分支。B 暂缓八三，先另批收掉旧分支及其调用 | **A** 该分支直接读待删字段，和旧页同批撤下可避免悬空引用。分类、指令形状与提交路径不变 | 八三写面 |

## 13. 示意图

逻辑画布 1600×900 绘制、按视口缩放；2400×1080 带左右留边与粗粒度令牌。局面：原角色站立、距墙 2 格、2 名敌人、能力 5 张、道具 3 件、遗物 3 个；
常态图同时画出缎带框（实际只在选中法术卡时出现）。行动树按第 7.3 节：里圈四类，图中 135° 的旧标签以第 7.2 节「解下」为准；外圈图为展开「攻击」（站姿 7 个形态叶）。配色为第 10.5 节示意 A（示意、待定）。外圈图在攻击形态 0 的三片叶上画出默认页的 Z／X／V 角标，并注明同场记忆；里圈图画出「攻击」类节点的定位提示。

| 视口 | 常态 | 行动树：里圈 | 行动树：展开外圈 | 选目标：停放＋滤镜 |
| --- | --- | --- | --- | --- |
| 1920×1080 | [常态](battle-rewrite-v2/1920x1080-idle.svg) | [里圈](battle-rewrite-v2/1920x1080-inner.svg) | [外圈](battle-rewrite-v2/1920x1080-outer.svg) | [选目标](battle-rewrite-v2/1920x1080-target.svg) |
| 1280×720 | [常态](battle-rewrite-v2/1280x720-idle.svg) | [里圈](battle-rewrite-v2/1280x720-inner.svg) | [外圈](battle-rewrite-v2/1280x720-outer.svg) | [选目标](battle-rewrite-v2/1280x720-target.svg) |
| 2400×1080 | [常态](battle-rewrite-v2/2400x1080-idle.svg) | [里圈](battle-rewrite-v2/2400x1080-inner.svg) | [外圈](battle-rewrite-v2/2400x1080-outer.svg) | [选目标](battle-rewrite-v2/2400x1080-target.svg) |

示意图只表达区划与树形，不是美术稿；文字标签是图注，不是界面文案；配色是示意、待定。与人的草图并排的对照图（三视口常态各一张）与 PNG 预览不入库，随规划报告交协调者；
对照只核对相对位置与归属（第 1 节「草图比例」），不核对尺寸。

## 14. 验收流程（验收者，像人一样操作）

前置：独立 APPDATA；按锁协议启动窗口模式 Godot；不得用测试替身直接调函数。三种视口各走一遍：1920×1080、1280×720、2400×1080（2400×1080 另以触屏事件重走带 ★ 的步骤）。
每步截图 `<视口>-<步骤号>-<名称>.png`；结论逐视口逐步写通过、失败或未验证；桌面触屏模拟不得写成安卓真机验收。
片八的步骤 4–9 分别用原角色与小魔女、桌面鼠标和键盘与触屏、减弱动效开与关。步骤 9 在战斗、整备、休息、监狱各走一次。缺少对应行动行的局面检查缺席或原因，不强造行动。

1. 开局第一场战斗：截图与第 13 节常态图对照——立绘列满高与人像同时可见；顶栏无层数、先后手、警戒度；遗物一排在顶栏下方左侧；右列自上而下为圆钮、结束回合（含「第n回合」）、投降。
2. ★ 信息件：悬停（触屏点按）能量、快感行、能力球、意图、敌人，各出现详情；敌人详情含名字；点别处收起；快照不变。点按我方任一状态球打开全部状态列表并选中该状态。
3. ★ 操作件：触屏首次点按结束回合只出详情；隔几秒再点同一处才结束回合；首次点按后点别处再点结束回合仍只出详情；长按 0.4 秒只出详情。
4. ★ 行动树：关闭默认展开，点圆钮。八三先看静态里圈，八四再看先快后慢与拖尾。悬停或聚焦各类读定位，触屏点可展开类看定位。原角色点「攻击」逐形态核对，小魔女点「施法」看四个释放叶。再点「自身」。
   收起后再点圆钮：自动展开「自身」外圈（同场记忆）；打完这一场进入下一场，再点圆钮只有里圈。动画进行中点击，动画当帧到终态并按终态响应。
5. 设置打开「默认展开行动」，再点圆钮，有叶的类一起展开，解下仍只有 135° 一个节点。重启后设置仍在。
6. ★ 选目标：片八点肘击叶或小魔女释放叶，从目标条选第二敌，核对一次提交。片九点肘击叶，确认无树动画、滤镜从中心展开且不盖立绘列、肘击停在战斗区顶部居中偏上、圆钮已回原位；点敌人，核对能量与敌人生命变化后回到常态。
7. ★ 取消：再次进入选目标态，依次用 Esc（触屏用返回键）、片九另试点滤镜空白或再点停放节点取消，每次确认回到常态且无变化。
8. ★ 自身：点深呼吸，小魔女再逐部位试预备。触屏首次点叶看详情，再点确认。核对预备立即提交，按施法结果核对层数，没有选敌或滤镜，释放仍须选敌。
9. ★ 解下：在没有挣扎牌时点解下（键盘聚焦后确认，触屏轻点一次）。先看树已收、全身只开一层、能量与版本未变。点唯一可选框，核对扣一次费用并关层。换链接两端各试，换只能松一档的件看描线退至新比例，重开查耐久，另在战斗核对原记忆。
   - 空身查灰节点及原因。全锁、能量不足、项圈开锁前后、可取与无行的特殊装备、外层覆盖逐一查框，分别核对可选与禁用原因。悬停、长按或 Tab 展开「+n」，试点灰框，点外收层，再分别试 Esc、返回、遮罩取消。确认灰框与取消无扣费、无残留。
   - 另从手牌点、数字键选、拖到战场松手。先看选择器和费用，再选具体件。检查旧页、四格、切换箭头和接牌热点均消失。从「+」或 B 查看装备，分别试一键解除、手动松解和施法，核对原候选与结果。
10. ★ 距墙：向墙移动，确认人像向墙平移、地面格高亮随之变化；人像详情写距墙全文。
11. ★ 手牌：静止手牌下缘没入画布底边；悬停（触屏首次点按）一张时整张抬起完整可见，指针停在原处不闪动；两张重叠处点到的是右边那张。
    ★ 魔瓶：确认魔力数值在瓶上方、液面随魔力变化；点瓶身存入、取出各一次；点面板外只收起面板。
12. ★ 缎带框：选中一张法术卡，缎带框出现；选中攻击卡时不出现；把成功率压低时字变红。
13. ★ 身体：点「+」打开详情层，确认不遮立绘列；按 B 收起。
14. 快捷键（桌面）：原角色未钉住时按 Z 进入肘击选目标态；右键「自身」钉住，收起树按 Z 执行自身类第一片叶；再右键「自身」取消，Z 回到肘击；按 Ctrl+Q 深呼吸直接提交；在键位页把某叶改为已占用的键，看到冲突提示且未改。 旧版改键文件分别启动与导入，按第 8.3 节逐项对照再保存重启。
    2400×1080 触屏：设置里没有「键位」页签，树上没有键名角标。
15. 减弱动效：开启后树、选择框和选敌滤镜当帧到位，收层及成功提交无残影。关闭后在移动、里圈、外圈中途点解下终位，各只开一次选择器，下一次按下无需等待。
16. 换色：片零后原角色与小魔女各开一局，界面与改前一致；片十二（定色后）再对照人定的配色截图，主页切换角色时配色随之预览。
17. 台词：敌人说话时气泡在其头顶；主角说话时在人像头顶。
18. 2400×1080：确认令牌为粗粒度（圆钮、节点、牌堆命中区 ≥ 96 逻辑像素），树不越出画布，两侧留边内无控件被裁切。

片十三的 `battle_info_budget` 判第 2.3 节三条验收线；验收者在报告中引用该运行号，不另行目测计数。
每片合入前另有三视口 × 三状态九张截图交人看过（第 11.2 节）；本流程是全部切片合入后的整体验收，不替代逐片截图。

## 15. 复杂度标记与假设（交协调者）

标记 `needs-human-review`：新增 `ui/battle/` 文件与依赖边；配色令牌层改动 `ui/` 下 39 个文件的取色方式（片零、片十四）；
键位文件读取规则变化与四个键名改名（持久化迁移）；手感（动画、滤镜、第二次点按、手牌没入）无法只靠 Gherkin 覆盖，靠逐片截图人审与验收流程；
第 12 节的解下键与旧分支删除影响八三，魔女默认页影响片十一拟增的 `page_leaf`，色值影响片十二。

假设（可能爆雷）：

- 第 2.2 节改前与改后数字是静态估计；控件数估计 59% 贴近验收线，实测不过线时按第 2.2 节末的两条退路交协调者，不改比例。
- 「第二次点按即执行」放在 `ui/touch_input.gd` 一处即可覆盖手牌、树叶、结束回合与魔瓶面板；若 Godot 原生拖放在手牌上吞掉第二次按下，手牌的判定改在 `ui/card_interaction.gd`，仍只一处。
- 不计时的选中靠「局面一变即清空」防止误执行；若人试玩觉得隔很久后再点仍执行不直观，只需在 `disarm` 的触发事件里加一条，不改判定结构。
- 人像位移只改放置矩形，不影响 `ui/arena.gd` 的姿势切换与驷马缚专图；距墙超过 4 格的局面极少，按 4 画、详情写实数。
- 静止手牌下缘低于画布时，Godot 按控件变换后矩形判定命中，画布外部分没有指针能到达；抬起量按新缩放重算，抬起后卡底边贴画布底边，指针不会因抬起移出。
- 安卓全屏时底部系统手势区可能吃掉贴底边的点按；可见部分高度不小于 `hit` 是缓解，真机效果只能在安卓真机验收中确认。
- 树层的透明输入层不吞拖牌（树展开时开始拖牌即收起树）。
- `ui/key_bindings.gd::match_key` 按键码全等匹配，组合键与单键互不干扰（现有 Shift+Tab 已是此用法）。
- 静态变量 `ui/visual_theme.gd::_active` 依赖 Godot 4.4 的 `static var`（仓内 `ui/card_energy_text.gd` 已在用）；令牌读取是一次字典查找，不在高频路径上新增全量计算。
- 片零要求截图逐像素不变：若个别颜色经 `darkened`／`lightened` 运算后与令牌初值有舍入差，以令牌保存运算后的值，不改像素。

## 16. 状态记录（只追加）

### 2026-12-14 · 域：第 10.4 节 C 组颜色迁移
- 第 10.4 节 C 组文件已迁到令牌，`ui/key_bindings.gd`、`ui/keyboard_input.gd` 两个键位文件除外。
- 证据：HEAD `ad4785a` 上 `tests/architecture_cases.gd::PALETTE_PENDING_LITERALS` 为 `{}`、`PALETTE_PENDING_LITERAL_FILES` 为 `[]`；`PALETTE_PENDING_ALIASES` 只剩 `ui/key_bindings.gd`（2 处）与 `ui/keyboard_input.gd`（3 处）。现行契约见 `docs/spec/battle-ui-dependencies.md`「配色令牌层」。
- 未跑：本条只读源码核对，没有运行 Godot 门禁。
