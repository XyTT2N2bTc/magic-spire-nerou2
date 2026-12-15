# 战斗界面第二版方案：按人的草图改版——立绘列与人像并存、顶栏图标、行动树、快捷键与逐角色换色

状态：**未落地**（规划者契约：方案、切片、Gherkin、验收流程与依赖草案；不代表当前界面契约）。
日期：2026-12-10（同日按人的草图与逐条裁定修订两次：第二次写入修订稿待裁项的裁定与晚到裁定）；2026-12-16 按人的设计与裁定增补片十五「脱缚选择界面」，同日按人对片十五待裁项的作答修订。标记：`needs-human-review`（新增 `ui/battle/` 模块与依赖边；
键位文件读取规则变化属持久化迁移；第 12 节仍有待裁项）。
域：`spire-godot/ui/` 战斗页表现层（`ui/main.gd` 战斗相关节、`ui/battle/`、`ui/shell/`、`ui/mana_flask.gd`、`ui/quick_release_bar.gd`、
`ui/keyboard_input.gd`、`ui/key_bindings.gd`、`ui/display_settings.gd`、`ui/visual_theme.gd`、`ui/drag_targets.gd`、`ui/touch_input.gd`），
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
- **脱缚选择界面**（人的设计与裁定，2026-12-16；第 11.2 节片十五）：以束具为目标的牌照常打出，之后进入新界面——立绘移到画面中央，战斗区压暗，
  身上每件束具一个指示框，靶环落在立绘部位上，引线连到框；框线两层：底框（配色令牌，取值待人定）与按耐久绘制的红黄绿沿线渐变描线，
  描线起点在框下边中点、顺时针，耐久损失时从末端退回起点；框内写束具名，悬停看详情，单击选择。
  进入范围是所有以束具为目标的牌，以及武装火球术后点己方人像（「火球术 · 自解」）；不以束具为目标的牌照旧；进入界面不扣费，单击束具才结算并扣费，Esc、右键或点空白退出、牌回手里；
  不可选与这张牌指不到的束具都画灰框，悬停显示规则层给出的原因。片四先收尾，拖牌部位层取过渡形态（第 11.2 节片四）；本界面单独成片，对以束具为目标的牌取代该过渡形态。
- 仍然有效的早先要求：处理排布过密；改善手感；安卓兼容。
- **范围**（人原话「这次基本算重构了，一定会动底层」）：界面底层——主题与配色令牌、区划、输入分类——可以重构；
  规则内核、`data/`、存档语义与指令路由不改，只消费现有查询与提交入口（`ui/command_router.gd::emit`、`ui/target_queries.gd`、`ui/main.gd::_submit`）；
  实现中发现必须动这些时，先列给人。人已点名的例外（2026-12-16）：规则层为脱缚选择界面补「不能指向」的原因（片十五乙一），只读，不改候选、判定与指令路由。
- 第一版方案 `docs/record/proposals/battle-rewrite.md` 已落地区划令牌、身体折叠与详情层、行动菜单、手牌扇形；其中「舞台、顶栏与坞」一片未实现，由本方案取代。
- 人已批准的新增持久化面：行动树「一次展开两圈」设置键；快捷键键位（钉住的类与逐叶键位）；「减弱卡牌动效」改名「减弱动效」（玩家可见文案变化）。
  其余仍不在授权内：改 `core/`、`content/`、`data/` 语义；新运行时依赖；新增 `GameView` 字段；数值与玩法。

## 1. 目标与非目标

目标（按优先级）：

1. **常驻信息可量化地减少**：第 2 节口径下，常驻文字字数降到改前的 40% 以下，常驻控件数降到 60% 以下，界面框面积占比降到 15% 以下。
2. **版面与草图一致**：三视口区划（第 3 节）与草图的相对位置一致；示意图与草图并排对照。
3. **行动入口一处**：全部行动从一个圆钮展开；默认只展开里圈，点类再出外圈（同场记住上次展开的类）；类节点的提示写明该类的定位；不需要选目标的行动点叶即执行。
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
| `tree_bounds` | 同 `stage` | (360, 108, 1240, 792) | 行动树可占范围 |
| `tree_center` | (980, 388) | (980, 470) | 树中心（战斗区中央） |
| `tree_radii` | 里圈 110，外圈 216 | 里圈 150，外圈 290 | 第 7.3 节 |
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

- 选目标态里的合法目标（敌人、挣扎牌、身体部位）是确认步骤：触屏点合法目标一下就提交（人已裁定）。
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
- 位置只在视图版本变化且距墙值变化时重算（区划缓存派生，不进点击路径）；向墙移动后人像当帧到新位置，减弱动效关闭时可加 120 毫秒平移。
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
  液面变化走 `ui/resource_feedback.gd` 既有的资源反馈时机做 120 毫秒补间（减弱动效时当帧到位）。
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

- 行动圆钮 `ActionMenuButton`（节点名沿用，测试与键位角标不改定位）在 `action_orb`，图标取 `ui/battle/action_icons.gd::TEXTURES` 的 `menu`，无字。

### 7.2 类与叶（依据现有候选；外圈每种形态一叶）

| 里圈类（预设角） | 外圈叶（每种形态一叶；节点名） | 候选来源 | 点叶后 |
| --- | --- | --- | --- |
| 攻击（−45°，朝敌人） | 肘击、肘击·连击；近身短打、近身短打·连击；腿部动作的各形态（正义飞踢、横扫、站着踢或坐着踢、连续踢，自由时另有变体）`BasicAttack_<type>_<form>` | `TargetQueries.facts(view,"attack")` 中 `kind=attack`，形态来自 `data/basic_attacks.gd::forms`，当前姿势不允许的形态不出现 | 停放，选敌人；横扫等全体攻击点任一合法敌人即提交 |
| 施法（−135°） | 原角色：火球术；小魔女：手、嘴、腿、精神各部位的各形态 `BasicAttack_witch_<部位>_<form>` | 同上，类型 fireball 或 `witch_action` | 停放，选敌人；探索相位的火球术进入详情层选装备（沿用 `ui/keyboard_input.gd::select_attack` 路径） |
| 挣脱（135°） | 头颈、手胸、性器、臀腿 `QuickRelease_<区域>` | `ui/quick_release_bar.gd::ORDER` 与其现有候选 | 停放该区域，再点挣扎牌：进入脱缚选择界面，该区当前装备的框预先聚焦（片十五） |
| 自身（45°） | 相邻姿态 `Posture_<姿势>[_wall]`、向墙移动 `WallMove_toward`、深呼吸 `DeepBreath` | `facts(view,"posture")` 的 `adjacent`；`facts(view,"wall_move")` 的 `direction=toward`；`facts(view,"pressure")` 的 `kind=calm` | **直接执行**：收起树、经 `command_router.emit` 提交、回到常态，不进停放态 |

- 所有不需要选目标的行动都归「自身」类，点叶即执行。
- **类节点的提示写明该类的定位**（人原话：新手手动打开二级菜单一点点看，「类的tooltip上记得写定位」）：悬停类节点（触屏点按类节点）时经 `_show_term` 显示，
  标题是类名，正文是一句定位；不可用时再加一行正式原因。文案走本地化键 `ui.battle.tree.category.<类>.role`，中文草案如下
  （按 `docs/guide/action-copy-guide.md`「前端文字表达」：正面表达、只写定位、不写操作教程；英文与日文按 `docs/guide/localization.md` 的流程另译，需人审）：

| 类 | 键 | 定位文案草案 |
| --- | --- | --- |
| 攻击 | `ui.battle.tree.category.attack.role` | 用肘、拳、腿直接伤害敌人；外圈每片是一种形态。 |
| 施法（原角色） | `ui.battle.tree.category.cast.role` | 消耗魔力施放火球术，结果按施法成功率判定。 |
| 施法（小魔女） | `ui.battle.tree.category.cast.role_witch` | 用手、嘴、腿或精神施放魔法；外圈按部位与形态排开。 |
| 挣脱 | `ui.battle.tree.category.release.role` | 选一个身体区域，再打出挣扎牌对付那里的拘束具。 |
| 自身 | `ui.battle.tree.category.self.role` | 调整姿势、移向墙边或深呼吸，作用于自己，选定即生效。 |

  草案中「火球术消耗魔力」对应 `data/basic_attacks.gd::fireball_mana`，「按施法成功率判定」对应同文件的「施法成功才消耗次数」说明；
  文案定稿前由实现者再对照现有行动说明，不一致时以现有说明为准。

### 7.2.1 记住上次展开的类（同场显示态）

人原话「你的第一条其实很好，可以保留」，条件如下：

- 同一场战斗内，再次打开行动树时，自动展开上次**手动**展开过的那一类的外圈；其余类仍收起。
- 第一次展开仍由玩家手动完成（场内首次打开树只出里圈），与「新手手动打开二级菜单」不冲突。
- 显示态，不持久化：字段 `ui/main.gd::action_tree_remembered`（类键或空），唯一写入 `ui/main.gd::_set_action_tree_category`——玩家点类展开外圈时写入该类，
  点已展开的类把它收起时清空；自动展开本身不写入。
- 换场或重开时清空：`ui/main.gd::_reset_interface`（开局、读档、重开）与 `ui/main.gd::render` 中相位离开 `battle` 时各清一次（两处都是复位，不是第二个写入语义）。
- 设置「一次展开两圈」打开时本条不起作用（一次已展开全部外圈），字段也不读。
- 动画：记住的外圈接在里圈段之后播放外圈段，与「一次展开两圈」的第二段同一条路径，只是只展开一类。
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
| 外圈 | 点某一类（默认）；或里圈段结束后自动接续（「一次展开两圈」打开时展开全部类；否则本场记住的类，第 7.2.1 节） | 该类（或全部类）的叶从各自类节点飞到 `r2` | 90 毫秒，ease-out quad |

- 点另一类：当前外圈当帧收起，新类外圈播放外圈段；再点已展开的类收起其外圈。
- **动画期间不锁输入**（人已采纳）：动画进行中的任何点击、点按或按键，先把全部进行中的段跳到终态（`ui/battle/action_tree.gd::_finish`，
  `phase` 当帧到 `open`），再按终态布局判定这次输入命中了什么。点圆钮或按 Esc 即收起；按叶快捷键即执行该叶（第 8 节）。
- 收起不做动画：树当帧隐藏，圆钮当帧回原位。
- **人工动态模糊**（`ui/battle/motion_trail.gd`）：每个运动节点带 3 个预建残影（透明度 0.35／0.20／0.10，按缓动函数在 t−8、t−16、t−24 毫秒处解析求位置）；
  沿速度方向拉伸 `1 + 0.35·|v|/v_max`、垂直方向按面积守恒收缩，到位恢复。不用着色器（每节点 `ShaderMaterial` 会打断 gl_compatibility 的画布批处理；屏幕纹理模糊每帧多一次后台缓冲拷贝）。
  节点池在首次展开时建好；动画由一个 `Tween` 驱动，空闲时无 `_process`。
- **减弱动效**：设置名由「减弱卡牌动效」改为「减弱动效」（键 `display/reduced_card_motion` 不改名，免迁移），同时控制行动树的移动与展开动画、滤镜展开、魔瓶液面与人像平移；
  开启时直接到终态、无残影。

### 7.5 点需要目标的叶之后：选目标态

- **树与圆钮**：当帧隐藏树；圆钮当帧回到 `action_orb`；选中的叶当帧出现在停放处 `park`（双圈，视觉直径＝`hit`）。
- **停放处**：战斗区顶部居中偏上，不挡敌我（桌面中心 (980, 152)，粗粒度 (880, 165)；物理坐标 1920×1080 为 (1176, 182)，1280×720 为 (784, 122)，2400×1080 为 (1296, 198)）。
- **滤镜**：覆盖立绘列以外的全部区域（`filter`），55% 黑色半透明层（令牌 `filter.dim`；压暗层呈现者 `ui/battle/battle_filter.gd` 由片十五先建，本态与脱缚选择界面共用），从战斗区中心向外展开 90 毫秒（矩形以中心为轴缩放 0→1，无着色器）；
  合法目标、停放节点与行动圆钮抬到滤镜之上，合法目标加可选目标描边色（第 10 节）。合法目标与高亮沿用 `ui/drag_targets.gd::begin`／`highlight`，滤镜不重新判定目标。
- 选目标的输入沿用现有通道：攻击与施法叶＝`ui/keyboard_input.gd::select_attack(type)`；点敌人经 `ui/keyboard_input.gd::mouse_target`；确认键经 `ui/keyboard_input.gd::confirm`；
  挣脱叶＝`ui/quick_release_bar.gd::select(ui, region, false)`，滤镜下高亮可对该区当前装备使用的手牌；点牌进入脱缚选择界面（片十五），该区当前装备的框预先聚焦，
  单击该框（键盘空格）才提交——以束具为目标的牌一律经该界面选定（人的裁定，2026-12-16）；停放挣脱叶时左右箭头与 ←／→ 切换该区装备（沿用 `ui/quick_release_bar.gd::cycle`），切换结果决定预先聚焦哪个框。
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
- 页键、钉住与叶键见第 8 节；原 R 键对基础动作的形态切换随「每形态一叶」取消（R 仍翻面手牌）。

## 8. 快捷键与设置键（人已确认；只在桌面）

人原话：「给行动树添加一个右键钉快捷键，右键子节点来确认这一页的快捷键归属，另外可以给每个键分别配置快捷键，默认的配置都是组合键。」
对修订稿的裁定：「我说钉前面的那4个快捷键」；Z／X／V／F 保留，绑定到四种攻击各自形态 0 的叶，玩家已改的键保留，其余叶默认用组合键；
安卓「钉快捷键显然并非需求，哪来的键？」——安卓不提供钉快捷键与键位配置。

| 原话或裁定 | 方案 |
| --- | --- |
| 「右键钉快捷键」「钉前面的那4个快捷键」 | 被钉的是 **Z／X／V／F 四个页键**（第 8.1 节 `page_1`…`page_4`）。它们不固定指向某个行动，而是指向「当前页」的第 1…4 片叶。 |
| 「右键子节点来确认这一页的快捷键归属」 | 在展开的树上右键某一类的类节点或它的任一叶＝把四个页键钉到该类的前四片叶（按顺时针序）。被钉的类节点显示图钉标记，前四片叶显示当前绑定的键名角标；再右键同一类取消钉住，回到默认页。 |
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
| `leaf_witch_<部位>_0`、`leaf_witch_<部位>_1`（部位 hand、mouth、legs、mind） | 各部位两种形态 | Ctrl+1…Ctrl+4、Ctrl+Shift+1…Ctrl+Shift+4 | |
| `leaf_release_region_head`、`_upper`、`_intimate`、`_lower` | 挣脱四区 | Ctrl+Alt+1…Ctrl+Alt+4 | |
| `leaf_posture_stand`、`leaf_posture_sit`、`leaf_posture_lie`、`leaf_posture_stand_wall` | 站起、坐下／坐起、躺下、贴墙站起 | Ctrl+↑、Ctrl+←、Ctrl+↓、Ctrl+Shift+↑ | |
| `leaf_wall_toward` | 向墙移动 | Ctrl+W | |
| `leaf_deep_breath` | 深呼吸 | Ctrl+Q | |

- 现有 `ACTIONS` 没有任何 Ctrl／Alt 组合键（`ui/` 中不读 `KEY_MASK_CTRL`／`KEY_MASK_ALT`），新默认值与现有单键互不冲突。
- 键值沿用现有格式：`int` 键码按位或修饰键掩码（与 `ui/keyboard_input.gd::handle` 的 `base|get_modifiers_mask()` 一致）；`ui/key_bindings.gd::match_key` 全等匹配，组合键与单键互不干扰。
- 页与叶的对应只由一份声明派生：`ui/key_bindings.gd::LEAVES`（叶条目键名 → 叶标识）与 `ui/keyboard_input.gd::page_leaf(slot)`（当前页 → 第 slot 片叶；默认页按上表四种攻击形态 0）。
- 触发入口唯一：页键与叶键都只经新 `ui/keyboard_input.gd::trigger_leaf(leaf_id)`，它查当前树行，需要目标的叶走第 7.5 节停放，自身叶直接提交。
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
| 同上 `[keyboard] pinned_category` | 字符串：`attack`／`cast`／`release`／`self`／空（空＝默认页） | 空 | 同上 |
| 同上 `[keyboard] version` | 整数 | 2 | 同上 |
| `user://display-settings.cfg` `[display] action_tree_both_rings` | 布尔 | false | `ui/display_settings.gd::save`（唯一） |
| 同上 `[display] reduced_card_motion` | 布尔（键名不变，显示名改「减弱动效」） | false | 同上 |

- **读取迁移**（持久化变化，计划因此标 `needs-human-review`）：现 `ui/key_bindings.gd::_read_bindings` 要求字典条目数恰好等于 `ACTIONS` 条目数，否则整表丢弃——
  直接扩表会让所有老玩家的自定义键位回到默认。改为：
  1. `version` 缺失视为 1：先执行现有 `initialize` 中 heavy／kick 对调的旧迁移，再把 `strike`、`kick`、`heavy`、`fireball` 四个键名改为 `page_1`、`page_2`、`page_3`、`page_4`，键码原样保留；
  2. 文件中出现的条目逐项校验（规则同现状，另允许 `leaf_*` 为 0）；缺失的条目取默认，默认撞键则记为未绑定；
  3. 有任一非法条目仍整表丢弃（保持「不取半张表」）；`pinned_category` 不在四个类键内时读为空。
  旧目录导入 `ui/key_bindings.gd::import_from` 走同一读取函数。
- `ui/display_settings.gd::_read_settings` 对 `action_tree_both_rings` 只接受布尔，其它值保持默认（与 `reduced_card_motion` 同款）。
- 设置页：「一次展开两圈」复选框与「减弱动效」并列（`ui/main.gd` 设置抽屉中 `ReducedCardMotion` 旁新增 `ActionTreeBothRings`）；这两项安卓也显示。

## 9. 层级、状态与写入面

### 9.1 层级（自下而上）

1. 背景 `MoonlitGallery`
2. 立绘列（立绘、「+」、快感／捕缚行）、顶栏、遗物、战斗区（人像、地面格、能力球、敌人、状态行）、能量、魔瓶块、牌堆、右列
3. 手牌（静止）
4. 即时记录（不拦截输入）、台词气泡
5. 详情层 `overlay`（不盖立绘列）
6. 滤镜（选目标态）；合法目标、停放节点、行动圆钮抬到其上；脱缚选择界面（片十五）的居中立绘、靶环、引线、指示框与打出的牌也在这一层之上
7. 行动树层（展开态；立绘列以外的透明输入层，点空白收起）
8. 悬停放大的手牌、拖牌幽灵
9. 详情气泡 `TermExplanation`
10. 抽屉与模态（按兄弟顺序置顶）

详情层、行动树、选目标态三者互斥：打开其中一个先收起另外两个。脱缚选择界面是详情层的一种派生模式（`restraint`，第 11.2 节片十五），按详情层计入互斥。

### 9.2 状态字段与唯一写入函数

显示态（不进 GameState、不入存档，`ui/main.gd::_reset_interface` 清零）：

| 字段 | 含义 | 唯一写入 |
| --- | --- | --- |
| `ui/main.gd::action_menu_open` | 行动树开合 | `ui/main.gd::_set_action_menu`（复位例外 `_reset_interface`） |
| `ui/main.gd::action_tree_category` | 已展开外圈的类（空＝只有里圈） | `ui/main.gd::_set_action_tree_category` |
| `ui/main.gd::action_tree_remembered` | 本场上次手动展开的类（第 7.2.1 节） | `ui/main.gd::_set_action_tree_category`（复位例外 `_reset_interface` 与 `render` 中离开战斗相位） |
| `ui/touch_input.gd::armed` | 触屏首次点按选中的操作件（第 4.2 节） | `ui/touch_input.gd::arm`／`disarm` |
| `ui/battle/action_tree.gd::phase` | 动画段（`moving`／`inner`／`outer`／`open`） | `ui/battle/action_tree.gd::_advance`（呈现者内部） |
| `ui/keyboard_input.gd::selection` | 停放的攻击或施法 | `select_attack`／`clear`（既有） |
| `ui/main.gd::quick_release_open`、`quick_release_region` | 停放的挣脱区域 | `ui/quick_release_bar.gd::toggle`、`ui/quick_release_bar.gd::select` |
| `ui/main.gd::attack_forms` | 各类型当前形态 | `ui/main.gd::_set_attack_form`（新，收口两处） |
| 脱缚选择界面开合（片十五） | 由既有 `ui/main.gd::selected_card`、`ui/main.gd::show_body` 派生为详情层模式 `restraint`，不另存字段 | 进入只经 `ui/main.gd::_open_restraint_pick`（新）；退出只经既有 `ui/main.gd::_close_body_overlay`；选定后由既有提交清理清空 |
| 脱缚选择界面的键盘焦点框 | 当前聚焦的束具 id | `ui/battle/restraint_picker.gd::focus_box`（呈现者内部） |
| 滤镜与停放节点 | 选目标态显示 | 只由 `ui/main.gd::_battle_filter_sync` 按派生条件开合，不另存字段 |
| `ui/visual_theme.gd::_active`（静态） | 当前配色令牌表与其角色键 | `ui/visual_theme.gd::use_palette`，只由 `ui/main.gd::_apply_character_palette` 调用（第 10.3 节） |

持久化（第 8.3 节）：`ui/key_bindings.gd::bindings`、`pinned_category` 只经 `ui/key_bindings.gd::assign`／`pin`／`defaults` 改、`save` 写盘；
`ui/display_settings.gd::action_tree_both_rings` 只经设置抽屉的复选框改、`save` 写盘。

### 9.3 与现有入口的关系

| 现有入口 | 处理 |
| --- | --- |
| `ui/main.gd::_dismiss_top_layer` | 保留为唯一收起入口；层序：抽屉／模态 → 详情层 → 选目标态 → 展开的外圈 → 展开的行动树 |
| `ui/main.gd::_set_action_menu` | 保留；改为开合树并触发移动与里圈段 |
| `ui/main.gd::_open_body_overlay`／`_close_body_overlay`／`_body_overlay_sync` | 保留；入口改为「+」；`overlay` 区划改为不盖立绘列；`_body_overlay_sync` 在派生模式 `restraint` 时配置脱缚选择界面（片十五） |
| `ui/main.gd::_open_body_overlay_for_drag` | 片四取过渡形态（部位层铺在立绘列）；片十五起只用于不以束具为目标的身体目标牌（自由面选部位） |
| `ui/main.gd::_activate_card` | 未解析时的回落改为经 `ui/main.gd::_open_restraint_pick`（以束具为目标的牌）或原选牌显示（其余） |
| `ui/main.gd::_build_action_rail` | 保留节构建器之名，改为产出树的行数据交给 `ui/battle/action_tree.gd` |
| `ui/main.gd::_refresh_posture_section`、`_posture_controls`、`_wall_controls` | 保留 `posture` 节与例程名，改为产出「自身」类的叶行 |
| `ui/main.gd::_menu_drawer` | 增加教程、本局回顾、问题与建议三行；原存档、快速SL、种子、日志、重开、设置、返回主页照旧；`_drawer_key_hit` 的期望节点表同批更新 |
| `ui/main.gd::_show_term` | 唯一详情入口；守卫按 `detail_kind` 放行触屏点按 |
| `ui/main.gd::_speech_bubble`、`_npc_speech_bubble` | 改为锚在说话者头顶 |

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
| 以束具为目标的牌的拖牌部位层过渡形态（片四：`ui/drag_targets.gd::begin` 对这类牌调用 `ui/main.gd::_open_body_overlay_for_drag`） | 片十五乙：战斗区接收器 `RestraintPlayArea` → `ui/main.gd::_open_restraint_pick`；其余身体目标牌保留过渡形态 |
| 片四在 `tests/prison_ui_cases.gd`、`tests/body_layout_ui_cases.gd` 中用以束具为目标的牌驱动的拖牌部位层断言 | 片十五乙改为断言进入脱缚选择界面；用自由面选部位等身体目标牌驱动的同类断言保留 |
| 详情层 `card` 模式里以束具为目标的牌的目标卡 `CardTarget_*` 与 `PlaySelectedCard`（`ui/main.gd::_card_target`） | 片十五乙：脱缚选择界面的指示框；`_card_target` 在其余调用者清空后删除，仍有调用者则保留 |
| `ui/main.gd::quick_release_source` 内联的 `RELEASE_MODES` 判定 | 片十五乙：`ui/target_queries.gd::release_offers` |
| `ui/command_routes.gd::_card_intent` 快捷解除分支的直接提交 | 片十五乙：进入界面并预先聚焦该区当前装备的框 |
| 唯一装备面直接落点（`ui/main.gd::single_restraint_source`、`ui/target_queries.gd::single_equipment_card`） | 片十五乙二删除：改为进入界面并预先聚焦唯一可选框，再点一次才提交 |
| 战斗相位火球术对束具的落点（`ui/drag_targets.gd::begin` 对火球自解行调用 `ui/main.gd::_open_body_overlay_for_drag`） | 片十五乙二：己方人像接收器 → `ui/main.gd::_open_restraint_pick`（火球来源） |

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
  S10 --> S8
  S8 --> S9[片九 选目标态]
  S0 --> S15[片十五 脱缚选择界面]
  S2 --> S15
  S3 --> S15
  S4 --> S15
  S15 --> S9
  S8 --> S11[片十一 页键钉住与叶快捷键]
  S10 --> S11
  S4 --> S13
  S5 --> S13
  S6 --> S13
  S7 --> S13
  S9 --> S13
  S11 --> S13
  S15 --> S13
```

- 片零是首个实现片：其余改产品代码的切片都在片零合入后开始，新写代码只用令牌，不写颜色字面量（片零的检查判红）。
- 片一只改测试，可与片零并行。
- 片零之后：片二、三、十、十四互不相交，可并行；片十二等人定色后再开始。
- 片二与片三之后，片四、五、六、七、八文件面按函数分开（同改 `ui/main.gd` 时只改各自列出的函数）可并行；
  片九与片十一都在片八之后，二者同改 `ui/keyboard_input.gd` 的不同函数，可并行但合入时按并集合并后重跑 `-Suite architecture`。
- 片十五在片四合入后开始，不等行动树：子片甲（锚点表）只依赖片零，可提前；子片乙新建压暗层 `ui/battle/battle_filter.gd` 与 `ui/main.gd::_battle_filter_sync`，片九在其上扩展停放形态，因此片九排在片十五乙之后。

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
- **拖牌部位层（过渡形态）**：拖牌打开部位层时（`ui/main.gd::_open_body_overlay_for_drag` 路径），部位层铺在立绘列 `portrait_column` 的范围内；
  部位层打开期间，舞台上的人像整体目标经既有 `ui/drag_targets.gd::yield_to_overlay` 让位，不新增让位入口；部位层不盖敌人目标与牢门目标。
  列宽放不下详情栏时，拖牌期间不显示详情栏（`_open_body_overlay_for_drag` 已移除 `EquipmentDetails`）。点「+」打开的浏览态保持原列序。
  片十五对以束具为目标的牌取代本形态（拖到战斗区松手进入脱缚选择界面）；自由面选部位等其余以身体为目标的牌继续用本形态。
- 依赖表：上列文件；`ui/drag_targets.gd::yield_to_overlay`（沿用，不改签名）；`tests/body_layout_ui_cases.gd`、`tests/prison_ui_cases.gd`、`tests/guard_ui_cases.gd`、`tests/hero_art_ui_cases.gd`、`tests/ui_smoke.gd`（`inspect_body`、`reveal_body`）；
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
  场景: 拖牌部位层（过渡形态，三视口）
    当 在 prison 与 body_layout 夹具里拖起一张只以身体为目标的牌
    那么 部位层各栏落在 portrait_column 内，与敌人目标、牢门目标的矩形不相交；部位层打开期间人像整体目标不接收松手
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

#### 片八：环形行动树（依赖片二、十）

- 域：新增 `ui/battle/action_tree.gd`（圆钮、两圈节点、连线、分段动画、节点池、焦点导航）、`ui/battle/radial_layout.gd`（纯函数）、`ui/battle/motion_trail.gd`；删除 `ui/battle/action_menu.gd`；
  `ui/main.gd::_build_action_rail`、`_set_action_menu`、新 `_set_action_tree_category`、新 `_set_attack_form`、`_action_presentation_key`、`_action_key_hit`、`_basic_action_tile` 及文字助手、
  `_posture_controls`、`_wall_controls`、`_posture_layout`、`_posture_presentation_key`、`_posture_key_hit`；`ui/battle/action_icons.gd::TEXTURES`（类图标、魔女部位）；
  `ui/quick_release_bar.gd::build`（产出挣脱叶行）；`ui/keyboard_input.gd::handle` 的树焦点导航与 `flip` 去掉形态切换；设置抽屉「减弱动效」改名。
- 依赖表：上列文件；`tests/basic_attack_ui_cases.gd`、`tests/keyboard_ui_cases.gd`、`tests/wall_ui_cases.gd`、`tests/action_copy_ui_cases.gd`、`tests/display_ui_cases.gd`、`tests/ui_smoke.gd`（`action_button`、`drag_control_to` 先经真实输入展开树与类）、`tests/architecture_cases.gd`；
  `docs/spec/release-interface.md`、`docs/spec/response-pipeline.md`（节键 `actions`／`posture` 与「减弱动效」范围）、`docs/design/input-controls.md`；本地化表中 `ui.settings.reduced_card_motion` 的三语文本。
- 不得：新增或删除候选；隐藏不可用的行动；树开合改变快照。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite all`；`& tools/check-docs.ps1`。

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
  场景: 动画中点击（最近反例）
    当 外圈段进行中点击「肘击」叶的终态位置
    那么 动画当帧跳到终态，肘击进入选目标态；点击尚未到位时的中途位置以终态布局判定

功能: 类的定位与记忆
  场景: 类的定位提示
    当 悬停「挣脱」类节点（触屏：点按）
    那么 详情显示 ui.battle.tree.category.release.role 的文本
  场景: 同场记住上次展开的类（正例）
    当 点圆钮、点「攻击」、收起，再点圆钮
    那么 里圈段后自动展开攻击外圈，其余类收起
  场景: 首次与换场（最近反例）
    假如 新的一场战斗开始
    当 点圆钮
    那么 只有里圈；action_tree_remembered 为空
  场景: 一次展开两圈时不起作用（边界）
    假如 记住了「攻击」且「一次展开两圈」打开
    当 点圆钮
    那么 展开全部外圈，记忆字段不被读取或改写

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

#### 片九：选目标态（依赖片八、十五）

- 域：`ui/battle/battle_filter.gd`（片十五新建的压暗层；本片加从中心展开与停放形态的抬层）；`ui/main.gd::_battle_filter_sync`（片十五新建；本片加停放条件）、`_dismiss_top_layer`、`_notification`；
  `ui/keyboard_input.gd::select_attack`、`mouse_target`、`cancel`；`ui/quick_release_bar.gd::select`、`toggle`；`ui/drag_targets.gd::highlight`（抬层标记）。
- 依赖表：上列文件；`tests/keyboard_ui_cases.gd`、`tests/target_sidebar_ui_cases.gd`、`tests/basic_attack_ui_cases.gd`、`tests/touch_ui_cases.gd`、`tests/display_ui_cases.gd`；
  `docs/spec/release-interface.md`、`docs/spec/battle-ui-dependencies.md`、`docs/design/input-controls.md`。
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
    那么 滤镜从中心展开不超过 90 毫秒；减弱动效时当帧完整
  场景: 触屏点目标一下即提交
    当 触屏下停放肘击后轻点敌人 2 一次
    那么 提交一次，不先显示详情
  场景: 挣脱
    当 点挣脱的手胸叶，再点一张挣扎牌
    那么 进入脱缚选择界面，手胸当前装备的框已聚焦，未发指令；单击该框后对它提交一次，回到常态
  场景: 版本变化
    假如 停放期间视图版本变化
    那么 回到常态
```

#### 片十：设置键与键位表（持久化面；片零之后可与片二、三、十四并行）

- 域：`ui/key_bindings.gd`（`ACTIONS` 中 `strike`／`kick`／`heavy`／`fireball` 改名 `page_1`…`page_4` 并新增第 8.1 节 `leaf_*` 条目、`LEAVES`、`_read_bindings` 迁移规则、未绑定、
  `pin`／`pinned_category`、`version`、键位页「清除」按钮）；`ui/keyboard_input.gd::refresh_hints` 中旧键名表；`ui/display_settings.gd`（`action_tree_both_rings` 读写）；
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
    当 勾选「一次展开两圈」后重启
    那么 读回为真；文件中该键为非布尔时读回为假
```

#### 片十一：页键钉住与叶快捷键（依赖片八、十；只在桌面）

- 域：`ui/keyboard_input.gd::trigger_leaf`（新，唯一触发入口）、`ui/keyboard_input.gd::page_leaf`（新）、`ui/keyboard_input.gd::handle` 的 `page_*` 与 `leaf_*` 分支；
  `ui/battle/action_tree.gd` 的右键钉住（安卓不连线）、图钉与键名角标。
- 依赖表：上列文件；`tests/keyboard_ui_cases.gd`、`tests/basic_attack_ui_cases.gd`、`tests/touch_ui_cases.gd`（安卓分支）；`docs/design/input-controls.md`。
- 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite all`；`& tools/check-docs.ps1`。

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

#### 片十三：收尾与验收线（依赖片一、四至九、十一、十五）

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

#### 片十五：脱缚选择界面（依赖片零、二、三、四；分甲、乙两个子片，乙分两步）

人的设计与裁定（2026-12-16，含同日对本片待裁项的作答）见第 0 节；草图要点：立绘部位上画靶环，引线连到立绘旁的指示框，每个框对应一件束具。
本片对以束具为目标的牌取代片四的拖牌部位层过渡形态，并让武装的火球术经己方人像进入同一界面。仍未定的只有第 12 节第 4—6 项（两组色值、非战斗相位的火球入口）。

**入口与状态**

- 「以束具为目标」的判定已有，不新增第二套：显示事实（`ui/target_queries.gd::drag_facts` 按来源取）中 `target` 为束具 id 且满足下面任一条的行，就是这个来源可指向的束具；可用与否及原因取该行的 `valid`／`reason`，费用取 `cost`：
  - 牌：`mode` 属于 `ui/target_queries.gd::RELEASE_MODES`（tool、strain、slip、magic_slip、lower、unlock）；
  - 火球术：`kind=attack`、`type=fireball`、`enemy` 为空（core 的装备自解家族 `core/game.gd::_equipment_spell_fact`，标签「火球术 · 自解」）。
- 现状里牌的这条判定内联在 `ui/main.gd::quick_release_source`（`matching.any(… in TargetQueries.RELEASE_MODES)`），按部位的同口径查询是 `ui/target_queries.gd::release_choices`。
  本片把它收成一个只读查询 `ui/target_queries.gd::release_offers(view, source, version)`：`source` 与 `ui/keyboard_input.gd::selection_data` 同形（牌 `{card_uid, free, version}`；火球 `{action_type:"fireball", form, version}`）；
  取 `drag_facts` 的结果、按上述条件过滤、按束具 id 去重（同一束具保留可用行）。`quick_release_source`、本界面与己方人像高亮都只调它。「这个来源以束具为目标」＝`release_offers` 非空。
- **不新增状态字段**。脱缚选择界面是身体详情层的一种派生模式：`ui/main.gd::_body_overlay_mode` 在 `show_body` 为真且当前来源的 `release_offers` 非空时返回 `restraint`
  （取代这类牌原来的 `card` 模式；其余选牌仍是 `card`）。当前来源只由既有字段派生（`ui/main.gd::_restraint_source`，新，纯读）：`selected_card` 非空取该牌当前面；
  否则 `ui/keyboard_input.gd::selection` 为火球时取火球。详情层节点的唯一写入点仍是 `ui/main.gd::_body_overlay_sync`，模式为 `restraint` 时配置新呈现者 `ui/battle/restraint_picker.gd`。
- **与片九「选目标态」的关系**：本界面是选目标态的「束具形态」，不是第二套选目标态。共用：压暗层呈现者 `ui/battle/battle_filter.gd` 与其唯一开合入口 `ui/main.gd::_battle_filter_sync`
  （本片新建，片九扩展停放形态）、唯一收起入口 `ui/main.gd::_dismiss_top_layer`、与行动树和详情层浏览态的互斥（第 9.1 节）、触屏「点合法目标一下即提交」（第 4.1 节）。
  不同：牌来源的状态由详情层模式派生，不经 `ui/keyboard_input.gd::selection` 的停放；火球来源保留片九的停放（界面叠在停放态之上）。不显示停放节点，改为在 `pick_card` 处显示打出的牌或火球叶。
- 三条路径的提交入口：

| 路径 | 入口 | 指令与支付 |
| --- | --- | --- |
| 进入 | 唯一入口 `ui/main.gd::_open_restraint_pick(source)`（新）：牌来源写 `selected_card`、`show_body`，清 `selected_candidate`；火球来源只写 `show_body`，保留片九的 `selection`；`render` 一次 | 无指令，不扣费，快照不变 |
| 选定 | 单击／触屏点按／键盘空格作用于可选框 → `ui/command_router.gd::emit`（参数为该框对应的显示行，与现 `PlaySelectedCard` 同一路径）→ `ui/command_routes.gd::_resolved_card` → `ui/main.gd::_submit` | 只在此处结算并扣费；带 `hand_uid` 的牌照旧先进手牌选择（`ui/command_routes.gd::_hand_or_box`） |
| 取消 | 唯一出口 `ui/main.gd::_close_body_overlay`：Esc 与安卓返回键经 `ui/main.gd::_dismiss_top_layer`；右键界面任意处、点压暗层空白、点 `pick_card` 上打出的牌 | 无指令，不扣费；牌留在手里；火球来源回到片九的停放态（层序：详情层 → 选目标态），再取消一次回到常态；快照不变 |

- 与三种出牌方式的衔接：
  - **点选**：`ui/main.gd::_activate_card` 经 `ui/command_router.gd::emit` 解析未果时（`ui/command_routes.gd::_card_intent` 返回空）回落到 `_open_restraint_pick`；
    `_card_intent` 的快捷解除分支（挣脱区域已停放）改为进入界面并预先聚焦该区当前装备的框，不再直接提交；唯一装备面分支同样改为进入界面（见下条）。
  - **只有一件可选束具**：仍进入界面，唯一可选框预先聚焦；再单击该框（键盘空格、触屏点按）才提交。`ui/main.gd::single_restraint_source` 与 `ui/target_queries.gd::single_equipment_card` 的直接落点删除（第 11.1 节）。
  - **拖牌**：`ui/drag_targets.gd::begin` 对 `release_offers` 非空的牌不再调用 `ui/main.gd::_open_body_overlay_for_drag`，改为在 `stage` 内放一个战斗区接收器 `RestraintPlayArea`
    （与无目标牌的 `CardCastZone` 同一构造方式，敌人、牢门、捕缚等已声明接收器的矩形优先），松手即调 `_open_restraint_pick`；拖回手牌带、立绘列或顶栏取消。拖牌期间不打开部位层。
  - **键盘选牌**：`ui/keyboard_input.gd::select_card` 对这类牌调 `_open_restraint_pick`；界面打开期间 Tab／Shift+Tab 经 `ui/keyboard_input.gd::cycle` 按框的焦点序轮换（含灰框），
    空格与 Enter 经 `ui/keyboard_input.gd::confirm`，焦点在可选框时提交、在灰框时只显示原因；Esc 经 `ui/keyboard_input.gd::cancel` 退出。焦点序＝左列自上而下、再右列自上而下。
- **混合目标**：同一来源还能指向牢门、捕缚等非束具目标时，这些目标留在原位，抬到压暗层之上，可直接点（复用片九「合法目标抬到滤镜之上」的 `ui/drag_targets.gd::highlight`，不新增框类型）。
- 不以束具为目标的牌照旧：攻击敌人的牌、自身目标牌、自由面选部位（`player_pick`）、只指向捕缚的牌不进本界面。

**火球术 · 自解：经己方人像进入**（人原话「高亮自己（战斗区的人像）表示也可作为目标」）

- 武装火球叶（片九：`ui/keyboard_input.gd::select_attack("fireball")`；片十一的页键与叶键同一路径）后，选目标态的合法目标＝可用的敌人行＋己方人像。
  己方人像在火球来源的 `release_offers` 中至少有一行 `valid` 时高亮：与敌人一样抬到压暗层之上、加可选目标描边（`ui/drag_targets.gd::highlight` 作用于既有 `ui/main.gd::actor_targets["hero"]`）；
  没有可用自解行（未获得炫火自解、小魔女、全部不可用）时己方人像不高亮，与不可用的敌人同样处理。
- 现状核对（只读）：`ui/keyboard_input.gd::refresh_choices` 对火球取 `ui/drag_targets.gd::choices`，其中已同时含敌人行与装备自解行（`core/game.gd::attack_point_walk` 两个家族同表）；
  火球可以同时以敌人和束具为目标，与本解读不冲突。改动只在 UI：自解行在选目标态里收成「己方人像」一个目标，不再逐件出现在目标轮换与部位层。
- 选到己方人像：
  - 鼠标：单击己方人像（经 `ui/keyboard_input.gd::mouse_target`）→ `_open_restraint_pick({action_type:"fireball", form, version})`；
  - 键盘：选目标态的 Tab／Shift+Tab 轮换序＝敌人（现有顺序）之后是己方人像，Enter／空格确认即进入界面；
  - 触屏：点按高亮的己方人像一次即进入界面（与点敌人一下即提交同一类别 `target`，进入不发指令）；长按 0.4 秒只显示详情（火球自解的 `brief` 与可用件数）；
  - 拖动火球叶到己方人像松手同样进入；`ui/drag_targets.gd::begin` 对火球自解行不再调用 `_open_body_overlay_for_drag`。
- 界面内与牌相同：全部束具画框，可选框＝`release_offers` 中可用的自解行；单击结算并扣火球的能量与魔力；取消不扣费并回到停放态。打出的牌位置 `pick_card` 显示火球叶图标。
- 非战斗相位（没有敌人）的火球自解入口按第 12 节第 6 项。

**数据**

- 每个框的显示数据只读三处：
  - 束具：`ui/target_queries.gd::equipment_entries`（遍历 `view.body_groups`）给出的装备显示行（`core/game_view.gd::equipment_entry` 产出的 `name`、`durability`、`maximum`、`ratio`、`locked`）与其部位 id；
  - 来源对它有判定：`release_offers` 中该束具的行（`valid`、`reason`、`cost`、`label`、`release_preview`）。详情经 `ui/main.gd::_show_term`，正文复用 `ui/main.gd::detail_of` 与 `ui/release_details.gd::preview`；
  - 来源指不到它：规则层只读入口 `Game.target_refusals`（下节）给出的稳定原因码与原因文案。
- **画框范围：身上全部束具**（`equipment_entries` 的全集）。三种框：

| 框 | 条件 | 外观与输入 | 原因来源 |
| --- | --- | --- | --- |
| 可选 | `release_offers` 有该束具且 `valid` | 亮框；单击提交 | — |
| 有判定不可选 | `release_offers` 有该束具且 `valid` 为假 | 灰框；不接收单击 | 该行 `reason` |
| 指不到 | `release_offers` 没有该束具 | 灰框；不接收单击 | `Game.target_refusals` 中该束具的 `reason` |

  界面不自造资格与原因：三种框的划分只看这两处输出；某件束具两处都没有时属于规则层缺陷（`target_refusals` 的全集判据为红），界面不补文案。
- **不设立绘部位命中区**：可点的只有指示框；靶环与引线不接收输入（悬停框时高亮它的靶环与引线）。理由：侧身立绘上各部位的命中多边形互相重叠，框满足 `hit` 令牌，命中更确定。
- **立绘部位锚点表（子片甲，前置）**：
  - 文件：`spire-godot/assets/art/portrait-anchors-original.json`、`spire-godot/assets/art/portrait-anchors-witch.json`，两个角色各一份；与现有差分图层的 `*-layer.json`、`*-layers.json` 放在一起。
  - 格式：`{"version":1,"bases":{"<底图键>":{"texture":"res://…","crop":[x,y],"anchors":{"<部位 id>":[x,y],…}}}}`。
    底图键：原角色 `free`（`ui/equipment_portrait.gd::FREE`，crop＝`FREE_CROP`）与 `bound`（全部束缚底图同源同坐标，crop＝`BOUND_CROP`）；小魔女 `sidebar`（`ui/equipment_portrait.gd::WITCH_SIDEBAR`，crop 按 `spire-godot/assets/art/ART-NOTES.md` 记录的 `(460,0)`）。
    部位 id＝`data/equipment.gd::PANEL_GROUPS` 派生的身体分组 id（eyes、mouth、neck、upper_arm、special_1、forearm、wrist、hands、special_2、special_3、thigh、calf、ankle、feet；小魔女没有 special_2）。
  - 坐标系：立绘原图坐标（与 `*-layer.json` 的 `origin`、`source_bounds` 同一坐标系，即未裁剪的源图像素）。显示坐标只由 `ui/equipment_portrait.gd::anchor_points`（新）换算：
    `offset + (anchor − crop) × factor`，与 `ui/equipment_portrait.gd::_align_layers` 放差分图层的公式与 `factor`、`offset` 同源；底图键由该实例当前选中的底图决定。
  - 量取：实现者在三张基底图上量取。**人审检查点（子片甲）**：每张底图一张锚点叠加截图 `ui-restraint-anchors-<底图键>.png` 交人目视一次，人看过才合入子片甲。
  - 判据（子片甲）：每张底图覆盖该角色全部部位 id；每个锚点换算后落在该底图不透明像素上；把一个锚点放在 `ui/equipment_portrait.gd::LAYERS` 的 `mouth` 原点时，换算结果等于 `Overlay_mouth` 图层位置。
- 一件束具覆盖多个部位时（链接绳、跨部位件）：靶环只画在 `equipment_entries` 的第一个所在部位（按 `PANEL_GROUPS` 序），详情列出全部所在位置。

**规则层：「不能指向」的原因（子片乙第一步，记作乙一）**

人的裁定要求原因由规则层给出（第 0 节点名例外）。先查重的结论：

- 「这张牌能指向哪些束具」的唯一走查是 `core/card_effects.gd::_card_slot_walk`（候选键枚举 `core/card_effects.gd::card_point_keys` 与表 pass 共用；跳过条件逐条在此）；
  火球自解的唯一走查是 `core/game.gd::attack_point_walk` 的装备自解循环（守卫 `core/game.gd::_is_fireball_release_target`）。指不到＝走查跳过了它，原因就是跳过它的那一条条件。
- 现有显示事实只有「能指向」的行；`Game.candidate_detail` 等按需只读入口只解释已有的行。没有现成入口给出「没有行」的原因。
- 不在显示事实里加「不可指向」行：那会改 `card_point_keys` 的候选键集合、事实表行数与 `docs/spec/fact-lookup-dependencies.md` 的等价判据；也不加 View 字段（第 0 节）。

做法（扩展上面两条走查，不另写判定）：

- 两条走查各加一个可选收集参数：`_card_slot_walk(g, card, refusals=null)`、`attack_point_walk` 的装备自解循环经同一参数传递。参数为空（表 pass、候选键枚举、点查询）时行为、走查次数与查询次数不变；
  传入字典时，在既有跳过分支处把被跳过的束具 id 记成 `{code, args}`，不改跳过条件的写法与顺序。
- 出口：在 `docs/spec/ondemand-copy.md`「只读入口」这一组按需只读入口里加一项 `Game.target_refusals(kind: String, params: Dictionary) -> Dictionary`：
  - 输入：`kind="card"`，`params={uid, free}`；或 `kind="attack"`，`params={type:"fireball", form}`。只用稳定 ID。
  - 返回：全新字典 `{<束具 id>: {"code": String, "reason": String}}`，键集合＝`core/game.gd::action_targets` 中该来源没有任何显示事实行的束具 id；有行的束具不出现（其状态由行的 `valid`／`reason` 表达）。
  - 稳定原因码（只增不改名；测试与界面只按 `code` 识别，不按文案）：

| `code` | 走查里的跳过条件 | 原因文案（草案，经文案路由） |
| --- | --- | --- |
| `outside_target_slots` | `_card_slot_walk`：部位不在这张牌的 `target_slots` 内（未声明部位上已有束具、特殊件或 `bound_modes` 的跳过分支） | 「这张牌只能指向{部位}。」 |
| `hogtie_first` | `core/card_effects.gd::_card_point_sites` 的驷马缚分支：只允许挣扎驷马缚 | 沿用 `core/rope_master.gd::HOGTIE_REASON`「先解开驷马缚。」 |
| `special_equipment` | `attack_point_walk`：`_is_fireball_release_target` 为假（特殊束具） | 「火球术不能指向特殊拘束具。」 |
| `no_route` | 来源的走查从未访问到该束具（全集兜底） | 「不能指向这件拘束具。」 |

  - 文案经既有文案路由 `core/copy_router.gd::text`，新增类别 `game.target_refusal`（参数 `code` 与 `slots`），与其它原因同一本地化路径；英文、日文按 `docs/guide/localization.md` 的流程另译。文案定稿按 `docs/guide/action-copy-guide.md`「前端文字表达」。
  - 共同语义与其它按需只读入口相同：只读（不写 `state`、不推进随机、不改 `version`、不产事件与日志、不进存档与快照）；每次返回新容器；不经 `get_view` 参数化，不进 `get_view` 白名单。
  - 调用点：只有 `ui/main.gd::_body_overlay_sync` 在脱缚选择界面的布局键变化时调用一次（打开或框集合变化），点击与提交路径不调用。
- 判据（乙一）：
  - 全集：对每个来源，`release_offers` 的束具 id ∪ `target_refusals` 的键＝`equipment_entries` 的束具 id 全集，两者不相交；
  - 同源：把 `_card_slot_walk` 的任一跳过条件改宽或改窄，候选键与 `target_refusals` 同时变化（敏感性：只改其中一处即红）；
  - 无副作用：调用前后快照、`version`、随机状态逐字段相等；收集参数为空时 `tests/architecture_cases.gd::table_rows_constructed_once` 的走查计数不变。
- 影响的既有测试（须保持通过，或按本节同批改写期望）：
  - 不改期望、须保持通过：`tests/architecture_cases.gd::table_rows_constructed_once`（`SlotWalkCountingGame` 走查计数）、`card_point_lookup_reads_one_row`、`card_fact_direct_lookup`、`attack_fact_direct_lookup`、`attack_point_lookup_reads_one_row`、`fact_lookup_equivalence`；
  - 同批改写期望：`tests/architecture_cases.gd::copy_route_bytes_unchanged`（`categories()` 字面表加 `game.target_refusal`）；`tests/localization_cases.gd::locale_legacy_catalog_matches_current_sources`（新增原因文案的译文）。
- 影响的依赖表行（第 11.3、11.4 节同列）：`docs/spec/ondemand-copy.md`「只读入口」表加一行；`docs/spec/response-pipeline.md`「三个按需只读入口」改为四个；
  `docs/spec/fact-lookup-dependencies.md`「仍靠人审」补一条：收集参数为空时走查形状不变；`docs/spec/battle-ui-dependencies.md` 新增 `ui/main.gd` → `game.target_refusals` 的调用边。

**布局**（逻辑画布 1600×900，三视口同一套规则，令牌取桌面或粗粒度；只写规则，不写死坐标）

1. `pick_portrait`、`pick_card` 两个矩形由 `ui/battle/callout_layout.gd::layout` 从区划令牌派生，不进 `ui/battle/battle_metrics.gd::regions`。居中立绘 `pick_portrait`：高＝900 − 2·`gap_l`，上边距 `gap_l`，水平中心在画布中线；宽按当前底图比例。立绘从立绘列移到此处（≤ 120 毫秒 ease-out；减弱动效时当帧到位），立绘列在界面打开期间不画立绘；退出当帧回到立绘列。
   居中立绘是呈现者自有的 `ui/equipment_portrait.gd` 实例，按同一 View 配置，不搬动立绘列的节点（立绘列属 `body_bar` 节，不因本界面重建）。
2. 压暗：令牌 `filter.dim`，范围是整张画布（立绘已移出立绘列；裁定「滤镜不盖立绘列」要保护的立绘仍在压暗层之上）。混合目标（牢门、捕缚等）留在原位，抬到压暗层之上。
3. 打出的牌 `pick_card`：卡面按静止缩放 `REST_SCALE` 放在左上角（距画布左、上边各 `gap_l`）；火球来源在此显示火球叶；指示框不得与它相交。
4. 指示框尺寸：高＝`hit`；宽＝桌面 4·`hit`、粗粒度 3·`hit`；名字用 `font_body`，最多两行，放不下省略，全名在详情里。
5. 两列：左列右缘＝立绘左缘 − `hit`，右列左缘＝立绘右缘 ＋ `hit`（留出引线折点）。单列容量＝⌊(900 − 2·`gap_l` ＋ `gap_m`) ÷ (`hit` ＋ `gap_m`)⌋，桌面 13、粗粒度 7。
6. 分边：按部位锚点在立绘中轴的左或右分边；同一部位的框连续排在同一边；一边超出容量时，把锚点离中轴最近的部位整组移到另一边。
7. 纵向：每个框的理想位置是框中线对齐其锚点 y；同列内按锚点 y 保序，先自上而下推开重叠，再自下而上收回越界，框间距 `gap_m`，全部落在 [`gap_l`, 900 − `gap_l`] 内。
8. 同一部位多件束具：共用一个靶环；框按 `equipment_entries` 的顺序（外层在前）相邻排列，各自一条引线从同一靶环出发。
9. 引线：靶环 → 折点（x＝立绘边缘向外 `hit`÷2，y＝框中线）→ 框内侧中点；线宽桌面 3、粗粒度 5（与行动树连线同宽）。同列按 y 保序使同侧引线不交叉；引线不得穿过其它框。
10. 超量：束具数超过两列容量之和（桌面 26、粗粒度 14）时，按四区（`data/equipment.gd::PANEL_REGIONS`）分页，区页签放在 `pick_card` 下方，只在超量时出现；默认页＝第一个含可选框的区。
11. 判据：框两两不相交、全部在画布内、不与 `pick_portrait` 和 `pick_card` 相交、宽高不小于 `hit`；同侧引线两两不相交；三视口各测一次。
    这些只由纯函数 `ui/battle/callout_layout.gd::layout` 给出，测试直接调用它。示意图生成脚本按同一组规则排了 9 件束具的局面，三视口均无冲突、引线零交叉（第 13 节）。

**绘制**

- 两层框线，逐框一个控件 `ui/battle/durability_stroke.gd`（只绘制）：
  - 底层：底框，整圈，令牌 `restraint_pick.frame`（新登记；取值占位，待人定，第 12 节第 4 项）；
  - 上层：耐久描线，与底框同宽、叠在其上。起点在框下边中点，顺时针，长度＝周长 × clamp(`durability` ÷ `maximum`, 0, 1)；
    `maximum` 不大于 0 的束具不画描线，只画底框。
  - 沿线固定渐变：从起点起顺时针红→黄→绿铺满一圈——沿线位置 0 取 `restraint_pick.durability_low`、0.5 取 `restraint_pick.durability_mid`、1 取 `restraint_pick.durability_high`，中间线性插值；
    满耐久时描线走满一圈、末端为绿；耐久下降时描线从末端往回缩，末端颜色随之由绿经黄变红。
  - 路径与取色是纯函数 `ui/battle/durability_stroke.gd::path(rect, ratio)`（返回折点与逐点颜色参数），绘制用 `draw_polyline_colors`，不用着色器。
- 新登记令牌（`ui/visual_theme.gd::TOKENS` 与 `DEFAULT_PALETTE`；命名按该文件的 `<use>.<variant>` 规则，用途段 `restraint_pick`）：

| 令牌 | 取值 |
| --- | --- |
| `restraint_pick.durability_low` | 沿用 `state.danger` 的现值（红） |
| `restraint_pick.durability_mid` | 沿用 `accent.primary` 的现值（黄） |
| `restraint_pick.durability_high` | 沿用 `screen.success` 的现值（绿） |
| `restraint_pick.frame` | 占位，待人定（第 12 节第 4 项） |
| `restraint_pick.ring`、`restraint_pick.leader` | 靶环三圈同心与引线；取值按第 12 节第 5 项 |

  三个描线令牌各自登记，不做别名：以后单独改描线色不影响原令牌。逐角色覆盖表 `PALETTES` 不登记这些令牌。
- 灰框（有判定不可选、指不到）：整框（含描线）乘既有令牌 `drag.blocked_tint`，不接收单击；悬停、长按、键盘聚焦显示原因（行的 `reason` 或 `target_refusals` 的 `reason`）。
- 焦点框（键盘或预先聚焦）：外圈描边取既有令牌 `accent.focus`。

**刷新（遵守 `docs/spec/response-pipeline.md`）**

- 节：沿用 `body_details`。`ui/main.gd::_body_details_presentation_key` 并入 `ui/battle/restraint_picker.gd::presentation_key`；`restraint` 模式走局部路径；`ui/main.gd::PRESENT_ADJACENCY` 同批登记新增例程。
- 布局键（变化才重排）：来源（牌 uid 与面，或火球形态）、语言、令牌（`hit`、`coarse`）、底图键、锚点表版本、框集合（按焦点序的束具 id、所在部位、名字、框种类、`valid`、`reason`、`cost`、`target_refusals` 的 `code`）。不含耐久。
- 逐框值键：`[durability, maximum]`。只有值键变化的框调用一次 `queue_redraw`，不重排、不重建节点；框节点按束具 id 复用，离开集合的框释放。
- 失效条件逐条：布局键任一项变化 ⇒ 重新取 `target_refusals` 并重排全部框与引线；某框值键变化 ⇒ 只重画该框；视口尺寸变化 ⇒ 经区划缓存触发既有全量 `render`；
  界面关闭 ⇒ 呈现者整块释放，不跨开合保留缓存。锚点换算、`target_refusals` 与布局只在布局键变化时计算，点击与提交路径不重算。
- 选定后的演出：提交成功后界面保留不超过 0.24 秒，所选框描线从旧值退回新值，随后关闭；减弱动效时直接关闭。不锁输入，期间任何输入先跳到终态并关闭。

**子片与域**

- 子片甲（锚点表，行为不变）：两份锚点表；`ui/equipment_portrait.gd::anchor_points`；`tests/display_ui_cases.gd` 新增锚点判据方法；`spire-godot/assets/art/ART-NOTES.md` 追加量取记录；
  锚点叠加截图 `ui-restraint-anchors-<底图键>.png`（只在点名时写出，不入库；人审检查点，见「数据」）。门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite all`；`& tools/check-docs.ps1`。
- 子片乙一（规则层原因，界面不变；先于乙二合入）：
  - `core/card_effects.gd::_card_slot_walk`、`core/card_effects.gd::_card_point_sites`（驷马缚分支）、`core/game.gd::attack_point_walk`（收集参数）；`core/game.gd::target_refusals`（新，按需只读入口）；
    `core/copy_router.gd::_builders`（类别 `game.target_refusal`）；`spire-godot/assets/localization/` 的新增原因译文。
  - 依赖表：上列文件；`tests/architecture_cases.gd`、`tests/localization_cases.gd`；`docs/spec/ondemand-copy.md`、`docs/spec/response-pipeline.md`、`docs/spec/fact-lookup-dependencies.md`。
  - 不得：改跳过条件、候选键、`valid`／`reason` 的判定或显示事实行；新增 View 字段；按文案识别原因。
  - 门禁：`& tools/check.ps1 -Suite architecture,reasons,rope_master,special_equipment,basic_attacks,localization`（套件名取自 `tests/suite_selection.gd`）；`& tools/check-docs.ps1`。
- 子片乙二（界面）：
  - 新增 `ui/battle/restraint_picker.gd`（呈现者：居中立绘实例、靶环、引线、指示框、焦点、区页签；行、原因、查询结果与回调由 `ui/main.gd` 交入）、
    `ui/battle/callout_layout.gd`（纯静态布局）、`ui/battle/durability_stroke.gd`（只绘制）、`ui/battle/battle_filter.gd`（压暗层，片九扩展）；
  - `ui/target_queries.gd::release_offers`（新，收口 `ui/main.gd::quick_release_source` 的内联判定，并覆盖火球自解行）；
  - `ui/main.gd`：`_open_restraint_pick`（新）、`_restraint_source`（新）、`_body_overlay_mode`、`_body_overlay_sync`（调 `game.target_refusals`）、`_activate_card`、`quick_release_source`、`single_restraint_source`（删）、`_battle_filter_sync`（新）、`_body_details_presentation_key`、`PRESENT_ADJACENCY`；
  - `ui/command_routes.gd::_card_intent`（快捷解除与唯一装备面两个分支都改为进入界面并预先聚焦）；`ui/drag_targets.gd::begin`（`RestraintPlayArea`；火球自解行改为己方人像接收器）；
  - `ui/keyboard_input.gd::select_card`、`refresh_choices`（火球自解行收成己方人像一个目标）、`mouse_target`、`cycle`、`confirm`、`cancel`；`ui/touch_input.gd::kind_of` 与 `ui/battle/detail_hint.gd::KINDS` 增加类别 `target`（点按即提交或进入、长按看详情、不进 `armed`）；
  - `ui/visual_theme.gd::TOKENS` 与 `DEFAULT_PALETTE` 登记上表六个令牌。
  - 依赖表：上列文件；`tests/body_layout_ui_cases.gd`、`tests/prison_ui_cases.gd`、`tests/target_sidebar_ui_cases.gd`、`tests/keyboard_ui_cases.gd`、`tests/touch_ui_cases.gd`、`tests/card_interaction_ui_cases.gd`、`tests/basic_attack_ui_cases.gd`、`tests/display_ui_cases.gd`、`tests/architecture_cases.gd`、`tests/ui_smoke.gd`；
    `docs/spec/release-interface.md`、`docs/spec/response-pipeline.md`、`docs/spec/battle-ui-dependencies.md`、`docs/design/input-controls.md`（第 11.3 节）。
  - 不得：新增或改动候选与判定（可选与否只读 `valid`）；进入或取消时发指令；用本地化文本或图片识别束具、部位与原因；在 `ui/battle/restraint_picker.gd`、`ui/battle/callout_layout.gd`、`ui/battle/durability_stroke.gd` 中读 `ui/target_queries.gd`、`ui/command_router.gd`、core、data；写颜色字面量。
  - 门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite all`；`& tools/check-docs.ps1`。截图另加 `ui-v2-<视口>-restraint.png`（三视口；原角色）、`ui-v2-<视口>-restraint-witch.png`（三视口；小魔女）与 `ui-v2-<视口>-fireball-self.png`（三视口；火球停放、己方人像高亮），由 `tests/display_ui_cases.gd::battle_three_viewports` 经真实输入产出。
  - 合入前置：第 12 节第 4、5 项已由人定值。

```gherkin
功能: 锚点表（子片甲）
  场景: 覆盖与落点（正例）
    那么 original 的 free、bound 与 witch 的 sidebar 三张底图都含该角色全部部位 id；每个锚点换算后落在底图不透明像素上
  场景: 小魔女没有 special_2（最近反例）
    那么 witch 锚点表不含 special_2；original 两张底图都含 special_2
  场景: 换算与差分图层同源（边界）
    假如 一个锚点取 LAYERS.mouth 的原点
    那么 anchor_points 的结果等于 Overlay_mouth 图层的位置

功能: 不能指向的原因（子片乙一，规则层）
  场景: 部位外的束具（正例）
    假如 原角色，手腕有手铐、大腿有麻绳，手牌有一张 target_slots 只含手腕的挣扎牌
    那么 target_refusals 对大腿麻绳给出 code outside_target_slots，reason 非空；对手铐不给（它有显示事实行）
  场景: 有判定的束具不进原因表（最近反例）
    假如 同一张牌对手铐的行 valid 为假（例如能量不足）
    那么 手铐仍不在 target_refusals 中，原因只取该行 reason
  场景: 全集与互斥（边界）
    假如 0 件、1 件、26 件束具与驷马缚各一局
    那么 每局 release_offers 的束具 id 与 target_refusals 的键互不相交，并集等于 equipment_entries 的全部束具 id；驷马缚局中非驷马缚束具的 code 为 hogtie_first
  场景: 火球来源
    假如 已获得炫火自解，身上有一件普通束具与一件特殊束具
    那么 target_refusals("attack",{type:fireball}) 只含特殊束具，code 为 special_equipment
  场景: 只读
    那么 调用前后快照、version 与随机状态逐字段相等；收集参数为空时单卡夹具的走查计数与改动前相同

功能: 进入与取消
  场景: 点牌进入（正例）
    假如 原角色，身上 4 件束具；手牌有一张挣扎牌，它对其中 3 件有显示事实、2 件可用
    当 真实单击这张牌
    那么 出现居中立绘、4 个框（2 个可选、2 个灰框）与各自靶环和引线；能量不变，快照不变，未发指令，牌仍在手牌里
  场景: 三种退出（最近反例）
    当 分别按 Esc、右键界面、点压暗层空白、点 pick_card 上的牌（触屏另测安卓返回键）
    那么 每次都关闭界面、立绘回到立绘列、牌留在手里，能量与快照不变，未发指令
  场景: 拖牌进入
    当 把这张牌拖到战斗区松手
    那么 进入同一界面，拖牌期间部位层没有打开；拖回手牌带松手则不进入
  场景: 不以束具为目标的牌（最近反例）
    当 单击一张攻击敌人的牌；另测一张自由面选部位的牌
    那么 都不进入本界面，分别照旧选敌人与进入选部位
  场景: 混合目标
    假如 牌还能指向牢门
    那么 牢门留在原位、在压暗层之上，单击它按牢门提交一次

功能: 灰框与原因
  场景: 指不到的束具（正例）
    假如 上例中这张牌指不到的第 4 件束具
    当 悬停它的灰框
    那么 详情显示 target_refusals 给出的 reason；单击不发指令、不扣费，界面保持
  场景: 有判定不可选（最近反例）
    当 悬停有显示事实但 valid 为假的灰框
    那么 详情显示该行的 reason，不显示 target_refusals 的文案
  场景: 键盘与触屏看原因（边界）
    当 键盘焦点移到灰框按空格；触屏长按灰框 0.4 秒
    那么 只显示原因，不发指令；两种灰框的原因各自来自上面两处，界面没有自编文案

功能: 选定与支付
  场景: 单击可选框（正例）
    当 单击「麻绳（大腿·第1条）」的框
    那么 经 command_router 对该束具提交一次，能量按该行 cost 减少，该束具耐久按规则减少；所选框描线在 0.24 秒内退回新值后界面关闭
  场景: 减弱动效（边界）
    假如 设置开启减弱动效
    当 单击可选框
    那么 提交一次，界面在同一帧关闭
  场景: 需要消耗手牌的牌
    当 选定一个可选框
    那么 先进入既有手牌选择，此时才按该组合提交

功能: 只有一件可选束具
  场景: 仍进入界面并预先聚焦（正例）
    假如 牌只对 1 件束具可用
    当 单击这张牌
    那么 进入界面，该框预先聚焦，未发指令；再单击该框才提交一次
  场景: 键盘与触屏（边界）
    当 键盘选中这张牌后按空格；另测触屏点按这张牌后再点按该框
    那么 第一次只进入界面并聚焦，第二次才提交
  场景: 唯一装备面捷径已删（最近反例）
    假如 身上只有 1 件束具，且这张牌对它可用
    当 单击这张牌
    那么 不直接提交，进入界面并预先聚焦该框

功能: 火球术 · 自解
  场景: 己方人像高亮（正例）
    假如 原角色已获得炫火自解，身上有 2 件普通束具，战斗中有 2 名敌人
    当 点施法类的火球叶
    那么 选目标态中 2 名敌人与己方人像都在压暗层之上并描边
  场景: 点己方人像进入
    当 单击己方人像
    那么 进入脱缚选择界面，pick_card 处是火球叶，可选框为自解可用的束具；能量、魔力与快照不变，未发指令
  场景: 取消不扣费（最近反例）
    当 按 Esc
    那么 界面关闭，回到火球的停放态，敌人与己方人像仍高亮；再按 Esc 回到常态；能量、魔力与快照不变，未发指令
  场景: 选定后结算
    当 再次经己方人像进入，单击一个可选框
    那么 经 command_router 提交一次火球自解，能量与魔力按该行扣除，该束具耐久按规则减少，回到常态
  场景: 键盘与触屏
    当 键盘武装火球后连按 Tab
    那么 焦点依次经过各敌人，再到己方人像；在己方人像上按空格进入界面
    当 触屏下点按己方人像一次
    那么 直接进入界面，不先显示详情；长按 0.4 秒只显示详情
  场景: 没有可用自解行（边界）
    假如 未获得炫火自解；另测小魔女
    当 点火球叶（小魔女为施法叶）
    那么 己方人像不高亮，单击它不进入界面

功能: 键盘与触屏
  场景: 键盘（正例）
    当 键盘选中这张牌，连按 Tab
    那么 焦点按左列自上而下、再右列自上而下轮换，含灰框，末尾回到第一个；焦点在可选框时按空格提交一次
  场景: 键盘聚焦灰框（最近反例）
    当 焦点在灰框时按空格
    那么 只显示原因，不发指令
  场景: 触屏
    当 在 2400×1080 触屏下点按可选框一次
    那么 立即提交一次，不先显示详情；长按 0.4 秒只显示详情不提交；点按空白退出
  场景: 挣脱区域预先聚焦
    假如 行动菜单挣脱页（片九后为挣脱叶）已停放手胸
    当 单击一张挣扎牌
    那么 进入本界面，手胸当前装备的框已聚焦，未发指令

功能: 耐久描线
  场景: 满耐久（正例）
    假如 一件束具耐久 20/20
    那么 描线自框下边中点起、顺时针走满一圈，起点颜色等于 restraint_pick.durability_low，末端颜色等于 restraint_pick.durability_high
  场景: 半耐久与低耐久（边界）
    假如 耐久 10/20；另测 5/20
    那么 描线长度为周长的 0.5 与 0.25，末端颜色分别等于 durability_mid 与 durability_low 到 durability_mid 的 0.5 插值
  场景: 无上限（最近反例）
    假如 maximum 为 0
    那么 只画底框，不画描线
  场景: 令牌取值
    那么 durability_low、durability_mid、durability_high 的默认值分别等于 state.danger、accent.primary、screen.success 的默认值，且是各自登记的令牌
  场景: 只重画变化的框
    假如 界面打开中某框的 durability 变化、其余不变
    那么 该框重画一次，其余框不重画，框与引线不重排、节点不重建，target_refusals 不重新调用

功能: 布局
  场景: 三视口（正例）
    假如 1、9、14 件束具三档局面，分别在 1920×1080、1280×720、2400×1080
    那么 框两两不相交、在画布内、不与 pick_portrait 和 pick_card 相交、宽高不小于 hit，同侧引线两两不相交
  场景: 同部位两件（边界）
    假如 大腿有两条麻绳
    那么 两个框相邻、同侧、外层在前，两条引线出自同一靶环
  场景: 超量分页（边界）
    假如 桌面 27 件（粗粒度 15 件）
    那么 出现四区页签，当前页的框满足上面全部判据；不超过两列容量时不出现页签（最近反例）

功能: 两个角色
  场景: 小魔女
    假如 小魔女身上有手腕与脚踝束具
    那么 靶环落在 sidebar 底图的对应锚点，界面行为与原角色相同
```

完成定义（每片）：列出的门禁 `PASS`（UI 部分为 `-UISuite all`）、`summary.json` 为 `status=passed` 且非 `source_changed`；每个 Gherkin 场景有断言，同一功能的正例、最近反例、边界在同一测试方法里；
三视口 × 三状态九张截图已交协调者且人已看过；独立审查已完成且无未处理的发现；清洁者报告写明域；加固按协调者选档完成或经批准跳过；第 11.3 节点名段落同批改写。
未完成：任何门禁未跑或红、截图未经人看、未做独立审查、生成物手改、旧控件仍被调用、新控件绕过 `command_router`、新代码写颜色字面量、
测试经隐藏控件 `pressed.emit()` 通过、树或选目标态开合改变快照、键位文件读取让旧文件的自定义键丢失。

加固输入域（供协调者选档后展开）：角色 {原角色, 小魔女}；相位 {battle, prepare, rest, prison}；姿势 {站, 坐, 躺, 墙边坐}；距墙 {0, 1, 4, 7, 无墙}；
叶可用性 {全可用, 能量不足, 部位被缚, 次数用尽}；令牌 {桌面, 粗粒度}；输入 {鼠标, 键盘, 触屏首次点按, 触屏再点, 长按}；动效 {常规, 减弱}；一次展开两圈 {关, 开}；
记住的类 {空, 有}；钉住的类 {空, attack, cast, release, self}；脱缚选择界面束具数 {1, 9, 14, 27}；框种类 {可选, 有判定不可选, 指不到, 无上限}；同部位件数 {1, 2}；出牌方式 {点选, 拖牌, 键盘, 触屏, 挣脱区域预选}；脱缚来源 {牌, 火球经己方人像}；可选束具数 {0, 1, 多}；键位文件 {无, 旧版, 新版, 非法}；敌人数 {1, 2, 3}；能力数 {0, 3, 9}；捕缚 {无, 有}；语言 {简体中文, English, 日本語}。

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
| `docs/design/input-controls.md` 第 2、5 节 | 圆钮、触屏首次点按与再点、页键与钉住、叶键、角标、安卓隐藏快捷键界面、减弱动效 | 片三、七、八、十、十一 |
| `docs/spec/battle-ui-dependencies.md` 配色读取与写入面 | 新增配色令牌层的读取边与唯一写入 `use_palette` | 片零 |
| `docs/spec/save-fixed-points.md`「旧目录导入」 | 键位文件按新读取规则导入 | 片十 |
| `docs/spec/run-review.md` 入口位置 | 战斗内入口改为设置菜单 | 片六 |
| `docs/spec/release-interface.md`「界面状态」详情层模式、「身体入口、区域与详情卡」选牌目标卡 | 增加派生模式 `restraint` 与脱缚选择界面（全部束具画框，三种框）；以束具为目标的牌与火球自解不再用选牌目标卡与拖牌部位层 | 片十五乙二 |
| `docs/spec/response-pipeline.md` 节键表 `body_details` | 并入脱缚选择界面的布局键与逐框值键，写明失效条件；`restraint` 模式走局部路径 | 片十五 |
| `docs/design/input-controls.md` 第 2、5 节 | 以束具为目标的牌：点选、拖到战斗区、键盘选牌都进入脱缚选择界面；只有一件可选束具时预先聚焦、再点才提交；火球选目标态中己方人像为目标（Tab 序在敌人之后）；Tab 轮换框、空格确认、Esc 退出；触屏点按即选、长按看详情；新增详情类别 `target` | 片十五乙二 |
| `docs/spec/ondemand-copy.md`「只读入口」 | 新增 `Game.target_refusals(kind, params)`：语义、稳定原因码表、新增文案类别 `game.target_refusal` | 片十五乙一 |
| `docs/spec/response-pipeline.md`「三个按需只读入口」 | 改为四个，加 `game.target_refusals`；调用点只在 `ui/main.gd::_body_overlay_sync` 的布局键变化时 | 片十五乙一 |
| `docs/spec/fact-lookup-dependencies.md`「仍靠人审」 | 补一条：`core/card_effects.gd::_card_slot_walk` 与 `core/game.gd::attack_point_walk` 的收集参数为空时，走查形状、次数与候选键不变 | 片十五乙一 |
| `spire-godot/assets/art/ART-NOTES.md` | 追加立绘部位锚点表的来源、坐标系与量取记录 | 片十五甲 |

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
| `ui/battle/hand_fan.gd` | 第 6 节持握参数（含 `REST_SCALE`、`SINK_MAX`） |
| `ui/visual_theme.gd` | 新增配色令牌层：`TOKENS`、`PALETTES`、`palette`、`color`、`use_palette`（片零）；登记 `restraint_pick.*` 六个令牌（片十五乙二；三个描线令牌沿用既有色值，`frame`、`ring`、`leader` 按第 12 节第 4、5 项） |
| `ui/battle/restraint_picker.gd` | 新增：脱缚选择界面呈现者；行、锚点与回调由 `ui/main.gd` 交入，只调用交来的 `on_pick`、`on_focus`、`dismiss` 回调 |
| `ui/battle/callout_layout.gd` | 新增：指示框与引线的纯静态布局 |
| `ui/battle/durability_stroke.gd` | 新增：底框与耐久描线，只绘制；`path` 为纯函数 |
| `ui/equipment_portrait.gd` | 新增 `anchor_points`（读两份锚点表，与 `_align_layers` 同一换算） |

「允许的依赖边」新增：

| 从 | 到 | 说明 |
| --- | --- | --- |
| `ui/main.gd` | `ui/battle/action_tree.gd`、`ui/battle/battle_filter.gd`、`ui/battle/detail_hint.gd`、`ui/battle/power_orbs.gd`、`ui/battle/wall_marker.gd` | 节构建器调用呈现者（替换到 `ui/battle/action_menu.gd` 的边） |
| `ui/main.gd` | `ui/battle/restraint_picker.gd` | 经 `ui/main.gd::_body_overlay_sync` 配置脱缚选择界面（片十五） |
| `ui/main.gd` | `game.target_refusals` | 按需只读入口，只在 `ui/main.gd::_body_overlay_sync` 的脱缚选择界面布局键变化时调用（片十五乙一出口、乙二调用） |
| `ui/battle/restraint_picker.gd` | `ui/battle/callout_layout.gd`、`ui/battle/durability_stroke.gd`、`ui/battle/detail_hint.gd`、`ui/equipment_portrait.gd`、`ui/visual_theme.gd` | 布局、框线、详情连线、居中立绘与锚点、配色 |
| `ui/battle/durability_stroke.gd` | `ui/visual_theme.gd` | 配色 |
| `ui/battle/action_tree.gd` | `ui/battle/radial_layout.gd`、`ui/battle/motion_trail.gd`、`ui/battle/action_icons.gd`、`ui/visual_theme.gd` | 布局、动画、图标、配色 |
| `ui/shell/body_sidebar.gd`、`ui/shell/header.gd`、`ui/mana_flask.gd` | `ui/battle/detail_hint.gd` | 常驻控件挂详情 |
| `ui/shell/header.gd` | `ui/battle/nav_icons.gd` | 导航图标 |
| `ui/battle/battle_filter.gd`、`ui/battle/power_orbs.gd`、`ui/battle/wall_marker.gd`、`ui/battle/nav_icons.gd` | `ui/visual_theme.gd` | 配色 |
| `ui/home_screen.gd` | `ui/visual_theme.gd` | 角色配色预览（只读令牌；预览经 `ui/main.gd::_apply_character_palette`） |
| `ui/` 下全部绘制代码 | `ui/visual_theme.gd::color` | 取色只经令牌（第 10.4 节） |

「禁止的边」新增：`ui/battle/radial_layout.gd`、`ui/battle/callout_layout.gd` → 任何控件或 View；`ui/battle/restraint_picker.gd`、`ui/battle/durability_stroke.gd` → `ui/target_queries.gd`、`ui/command_router.gd`、core、data；`ui/battle/action_tree.gd`、`ui/battle/battle_filter.gd`、`ui/battle/detail_hint.gd`、`ui/battle/power_orbs.gd` → `ui/target_queries.gd`、`ui/command_router.gd`、`ui/key_bindings.gd`、core、data；
任何文件为战斗页常驻控件设 `tooltip_text`（判据：`tests/architecture_cases.gd` 方向判据加源文本检查，片三落地）；
`ui/main.gd::_apply_character_palette` 以外调用 `ui/visual_theme.gd::use_palette`；`ui/visual_theme.gd::PALETTES` 以外写颜色字面量（判据：`palette_tokens_only`，片零落地）。

「写入面」改写为第 9.2 节表；「Esc 与安卓返回键」层序改为第 9.3 节；新增持久化写入面（第 8.3 节）。

## 12. 待人裁定（仍未定的项）

已被裁定覆盖并从本表删除（2026-12-10 两轮）：里圈外圈的出现方式、叶的粒度、滤镜范围与过程、停放位置、自身行动、触屏区分（第二次点按即执行）、
左下坞各元素去向、立绘合并、教程等迁出、减弱动效、敌名、「生命＋护甲」槽（删除）、Z／X／V／F（保留为页键，默认四种攻击形态 0）、钉快捷键（钉四个页键）、
触屏选目标（点一下提交）、角色状态抽屉（点状态球打开全部列表）、静止手牌没入底边与不压缩卡面、记住上次展开的类（同场显示态）、类节点提示写定位、安卓隐藏快捷键界面。
2026-12-16 裁定覆盖：脱缚选择界面的进入范围（所有以束具为目标的牌）、费用与取消（进入不扣费，单击束具才扣费，Esc／右键／点空白退出）、不可选束具（照样画框、变灰、悬停显示原因）、切片（片四先收尾取过渡形态，本界面单独成片）、描线起点（框下边中点）；同日托盘作答覆盖：描线三色（沿用 `state.danger`、`accent.primary`、`screen.success` 的值，各自登记令牌）、渐变画法（沿线固定渐变，从末端往回缩）、描线方向（顺时针）、画框范围（身上全部束具，指不到的画灰框，原因由规则层给）、只有一件可选束具（仍进界面并预先聚焦）、压暗范围（整张画布）、混合目标（留在原位、抬到压暗层之上）、选定后演出（≤ 0.24 秒描线回缩再关闭）、锚点量取（实现者量，交叠图人看一次）、火球术 · 自解（经己方人像进入）。

| # | 问题 | 选项 | 推荐与理由 | 影响 |
| --- | --- | --- | --- | --- |
| 1 | 角色主题色与逐角色色值（人原话「先搁置，反正变量化」；另一位作者提出深紫与浅蓝） | A 采用深紫与浅蓝，并定哪个角色用哪个；B 人另指定主题色；C 两名角色共用一套调亮后的配色 | **继续搁置到片十二开工前**：令牌层（片零）不依赖色值；定色后只改 `PALETTES` 覆盖表并按第 10.5 节下限复算 | 片十二 |
| 2 | 小魔女的默认页（小魔女没有四种攻击，Z／X／V／F 在默认页无叶可指） | A 小魔女的默认页＝施法类前四叶；B 默认页为空，需右键钉住后页键才生效 | **A**：页键开箱即用，与原角色的默认页同为「最常用的四片叶」；只是 `page_leaf` 的默认页按角色取，不加新键 | 片十一 |
| 3 | 类节点定位文案（第 7.2 节草案） | A 按草案定稿；B 人改写后定稿 | **A** 作起点，但须人审一次：这是新手展开二级菜单时读的第一句话 | 片八 |
| 4 | 脱缚选择界面底框 `restraint_pick.frame` 的取值（人已定为令牌，取值待人定） | A 人给出色值；B 先按截图试几种底色，人看后再定 | **B** 若人暂无偏好：底框只是描线的衬底，对着实际描线三色看更容易定；令牌已登记，定值只改 `DEFAULT_PALETTE` 一处 | 片十五乙二合入前必须定 |
| 5 | 靶环 `restraint_pick.ring` 与引线 `restraint_pick.leader` 的取值 | A 沿用 `state.target` 的现值（可选目标描边色）；B 沿用 `accent.primary` 的现值；C 人另给 | **A**：靶环与引线表示「指向这件」，与片九合法目标描边同义；`accent.primary` 已定为描线中段的黄，靶环同色会和描线混在一起 | 片十五乙二合入前必须定 |
| 6 | 非战斗相位（整备、休息等，没有敌人）的火球自解入口 | A 与战斗相同：点火球叶停放，己方人像高亮，点人像进入脱缚选择界面；所在页没有己方人像时，点火球叶直接进入界面；B 保留第 7.2 节施法行的做法（进入详情层选装备） | **A**：火球对束具只走一条路径，与「以束具为目标的都进这个界面」一致；选 A 时第 7.2 节施法行的探索相位说明同批改写 | 片十五乙二 |

## 13. 示意图

逻辑画布 1600×900 绘制、按视口缩放；2400×1080 带左右留边与粗粒度令牌。局面：原角色站立、距墙 2 格、2 名敌人、能力 5 张、道具 3 件、遗物 3 个；
常态图同时画出缎带框（实际只在选中法术卡时出现）。行动树按第 7.3 节：里圈四类；外圈图为展开「攻击」（站姿 7 个形态叶）。配色为第 10.5 节示意 A（示意、待定）。外圈图在攻击形态 0 的三片叶上画出默认页的 Z／X／V 角标，并注明同场记忆；里圈图画出「攻击」类节点的定位提示。

| 视口 | 常态 | 行动树：里圈 | 行动树：展开外圈 | 选目标：停放＋滤镜 |
| --- | --- | --- | --- | --- |
| 1920×1080 | [常态](battle-rewrite-v2/1920x1080-idle.svg) | [里圈](battle-rewrite-v2/1920x1080-inner.svg) | [外圈](battle-rewrite-v2/1920x1080-outer.svg) | [选目标](battle-rewrite-v2/1920x1080-target.svg) |
| 1280×720 | [常态](battle-rewrite-v2/1280x720-idle.svg) | [里圈](battle-rewrite-v2/1280x720-inner.svg) | [外圈](battle-rewrite-v2/1280x720-outer.svg) | [选目标](battle-rewrite-v2/1280x720-target.svg) |
| 2400×1080 | [常态](battle-rewrite-v2/2400x1080-idle.svg) | [里圈](battle-rewrite-v2/2400x1080-inner.svg) | [外圈](battle-rewrite-v2/2400x1080-outer.svg) | [选目标](battle-rewrite-v2/2400x1080-target.svg) |

脱缚选择界面（片十五）：[1920×1080](battle-rewrite-v2/restraint-picker-1920x1080.svg)、[1280×720](battle-rewrite-v2/restraint-picker-1280x720.svg)、[2400×1080](battle-rewrite-v2/restraint-picker-2400x1080.svg)。
局面：原角色束缚底图，9 件束具（同部位两件一组；灰框 3 个，其中 2 个有判定不可选、1 个这张牌指不到；耐久 25%—100%），键盘焦点在一个框上；整张画布压暗。
描线三色按已登记令牌的取值画（红 `state.danger`、黄 `accent.primary`、绿 `screen.success`），顺时针、沿线固定渐变；靶环、引线与底框的颜色只是示意（第 12 节第 4、5 项），框内文字是示意。
火球经己方人像进入的选目标态不另画：它与第 13 节「选目标」图同一版面，只多一个高亮的己方人像。

示意图只表达区划与树形，不是美术稿；文字标签是图注，不是界面文案；配色是示意、待定。与人的草图并排的对照图（三视口常态各一张）与 PNG 预览不入库，随规划报告交协调者；
对照只核对相对位置与归属（第 1 节「草图比例」），不核对尺寸。

## 14. 验收流程（验收者，像人一样操作）

前置：独立 APPDATA；按锁协议启动窗口模式 Godot；不得用测试替身直接调函数。三种视口各走一遍：1920×1080、1280×720、2400×1080（2400×1080 另以触屏事件重走带 ★ 的步骤）。
每步截图 `<视口>-<步骤号>-<名称>.png`；结论逐视口逐步写通过、失败或未验证；桌面触屏模拟不得写成安卓真机验收。

1. 开局第一场战斗：截图与第 13 节常态图对照——立绘列满高与人像同时可见；顶栏无层数、先后手、警戒度；遗物一排在顶栏下方左侧；右列自上而下为圆钮、结束回合（含「第n回合」）、投降。
2. ★ 信息件：悬停（触屏点按）能量、快感行、能力球、意图、敌人，各出现详情；敌人详情含名字；点别处收起；快照不变。点按我方任一状态球打开全部状态列表并选中该状态。
3. ★ 操作件：触屏首次点按结束回合只出详情；隔几秒再点同一处才结束回合；首次点按后点别处再点结束回合仍只出详情；长按 0.4 秒只出详情。
4. ★ 行动树：点圆钮，目视移动与里圈两段且有拖尾，只有里圈；悬停（触屏点按）各类节点，提示写明该类的定位；点「攻击」出外圈，每种形态一叶；点「自身」改出自身外圈。
   收起后再点圆钮：自动展开「自身」外圈（同场记忆）；打完这一场进入下一场，再点圆钮只有里圈。动画进行中点击，动画当帧到终态并按终态响应。
5. 设置打开「一次展开两圈」，再点圆钮：同一次点击里先里圈后外圈全部出现；重启后设置仍在。
6. ★ 选目标：点肘击叶，确认无树动画、滤镜从中心展开且不盖立绘列、肘击停在战斗区顶部居中偏上、圆钮已回原位；点敌人，核对能量与敌人生命变化后回到常态。
7. ★ 取消：再次进入选目标态，依次用 Esc（触屏用返回键）、点空白、再点停放节点取消，每次确认回到常态且无变化。
8. ★ 自身：点「自身」→ 深呼吸，确认直接提交、无滤镜。
9. ★ 挣脱：点挣脱的手胸叶，再点一张挣扎牌，确认进入脱缚选择界面且手胸当前装备的框已聚焦；单击该框后对手胸装备生效。
10. ★ 距墙：向墙移动，确认人像向墙平移、地面格高亮随之变化；人像详情写距墙全文。
11. ★ 手牌：静止手牌下缘没入画布底边；悬停（触屏首次点按）一张时整张抬起完整可见，指针停在原处不闪动；两张重叠处点到的是右边那张。
    ★ 魔瓶：确认魔力数值在瓶上方、液面随魔力变化；点瓶身存入、取出各一次；点面板外只收起面板。
12. ★ 缎带框：选中一张法术卡，缎带框出现；选中攻击卡时不出现；把成功率压低时字变红。
13. ★ 身体：点「+」打开详情层，确认不遮立绘列；按 B 收起。
14. 快捷键（桌面）：未钉住时按 Z 进入肘击选目标态；右键「自身」钉住，收起树按 Z 执行自身类第一片叶；再右键「自身」取消，Z 回到肘击；按 Ctrl+Q 深呼吸直接提交；在键位页把某叶改为已占用的键，看到冲突提示且未改。
    2400×1080 触屏：设置里没有「键位」页签，树上没有键名角标。
15. 减弱动效：设置名为「减弱动效」；开启后点圆钮树当帧出现，选叶后滤镜当帧完整。
16. 换色：片零后原角色与小魔女各开一局，界面与改前一致；片十二（定色后）再对照人定的配色截图，主页切换角色时配色随之预览。
17. 台词：敌人说话时气泡在其头顶；主角说话时在人像头顶。
18. 2400×1080：确认令牌为粗粒度（圆钮、节点、牌堆命中区 ≥ 96 逻辑像素），树不越出画布，两侧留边内无控件被裁切。
19. ★ 脱缚选择（原角色，身上至少 4 件束具：至少 1 件对所选牌有判定但不可用、至少 1 件这张牌指不到）：单击一张挣扎牌，目视立绘移到中央、整张画布压暗、身上每件束具一个框、靶环在对应部位、引线连到框；记下能量。
    悬停两种灰框各看到一条原因（文案来自规则层，不是界面统一文字）；悬停可选框看到详情且其靶环与引线高亮。截图与第 13 节脱缚选择示意图对照相对位置。
20. ★ 退出：依次用 Esc（触屏用返回键）、右键、点空白、点左上角打出的牌退出，每次确认牌回到手里、能量未变、立绘回到立绘列。
21. ★ 选定：再次进入后单击一个可选框，确认描线在约 0.24 秒内退回后界面关闭、能量按牌面费用减少、该束具耐久减少；再进入一次，该框描线比上次短，末端颜色偏红。
    只有一件可选束具：换一张只对 1 件可用的牌，单击后进入界面且该框已聚焦、能量未变；再单击该框才扣费。
22. 键盘（桌面）：用键盘选中挣扎牌进入界面，Tab 轮换所有框（含灰色框）并回绕，空格在灰色框上只出原因，在可选框上提交一次。
23. ★ 拖牌：把挣扎牌拖到战斗区松手进入界面，拖牌途中没有部位层；把它拖回手牌带松手则不进入。挣脱：停放某区后点挣扎牌，该区当前装备的框已聚焦。
24. 小魔女开一局重走第 19、21 步：靶环落在小魔女立绘的对应部位，行为与原角色相同。
25. ★ 火球术 · 自解（原角色，已获得炫火自解，身上至少 2 件普通束具）：点火球叶，确认敌人与己方人像都高亮；点己方人像进入脱缚选择界面，左上角是火球叶，能量与魔力未变。
    按 Esc（触屏用返回键）回到火球停放态，再按一次回常态，能量与魔力未变；再次经己方人像进入并单击可选框，确认能量与魔力扣除、该束具耐久减少。桌面另用 Tab 轮换到己方人像后按空格进入。

片十三的 `battle_info_budget` 判第 2.3 节三条验收线；验收者在报告中引用该运行号，不另行目测计数。
每片合入前另有三视口 × 三状态九张截图交人看过（第 11.2 节）；本流程是全部切片合入后的整体验收，不替代逐片截图。

## 15. 复杂度标记与假设（交协调者）

标记 `needs-human-review`：新增 `ui/battle/` 下九个文件与依赖边；配色令牌层改动 `ui/` 下 39 个文件的取色方式（片零、片十四）；
键位文件读取规则变化与四个键名改名（持久化迁移）；手感（动画、滤镜、第二次点按、手牌没入）无法只靠 Gherkin 覆盖，靠逐片截图人审与验收流程；
第 12 节待裁项中第 2 项决定片十一的 `page_leaf` 默认页，第 1 项决定片十二能否开工，第 4、5 项决定片十五乙二能否合入、第 6 项决定非战斗相位的火球入口。
片十五另需标记：新增 `ui/battle/` 下三个文件与压暗层的提前新建（片九的依赖因此改为片八、十五）；新增两份锚点表资源与 `ui/equipment_portrait.gd::anchor_points`；以束具为目标的牌的出牌流程整体改道（点选、拖牌、键盘、挣脱区域预选、唯一装备面）；规则层改动（片十五乙一）：两条走查加收集参数、新增按需只读入口 `Game.target_refusals` 与文案类别，属第 0 节点名例外，交协调者确认这一入口形态。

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
- 片十五假设 `ui/target_queries.gd::drag_facts` 对一张以束具为目标的牌，会为每件它能指向的束具给出显示事实（不可用的也给，带 `reason`）；没有事实的束具由 `Game.target_refusals` 给原因，不由界面补。
- 片十五假设 `view.body_groups` 中的束具 id 都在 `core/game.gd::action_targets` 内；若有例外，乙一的全集判据为红，按规则层缺陷修，不由界面补文案。
- 片十五假设战斗页的己方人像 `ui/main.gd::actor_targets["hero"]` 在选目标态中可抬到压暗层之上并接收点击（现有拖放接收已用它）；小魔女没有火球自解行，不受影响。
- 片十五假设选定成功后既有提交清理会清空 `selected_card`，使派生模式回到空、界面关闭；若不清空，由 `ui/main.gd::_submit` 的既有清理段补一处，不另开关闭入口。
- 片十五假设束缚底图族共用 `BOUND_CROP` 同一坐标系（`spire-godot/assets/art/ART-NOTES.md` 记载这些底图同源对齐），因此原角色只需 `free`、`bound` 两张锚点表；若某张束缚底图与源图有位移，为它另加一个底图键。
- 粗粒度单列容量只有 7、两列 14；身上束具更多时靠第 11.2 节布局规则第 10 条分页，分页后一次只看到一区，这是触屏命中下限 `hit` 102 的代价。

## 16. 状态记录（只追加）

### 2026-12-14 · 域：第 10.4 节 C 组颜色迁移
- 第 10.4 节 C 组文件已迁到令牌，`ui/key_bindings.gd`、`ui/keyboard_input.gd` 两个键位文件除外。
- 证据：HEAD `ad4785a` 上 `tests/architecture_cases.gd::PALETTE_PENDING_LITERALS` 为 `{}`、`PALETTE_PENDING_LITERAL_FILES` 为 `[]`；`PALETTE_PENDING_ALIASES` 只剩 `ui/key_bindings.gd`（2 处）与 `ui/keyboard_input.gd`（3 处）。现行契约见 `docs/spec/battle-ui-dependencies.md`「配色令牌层」。
- 未跑：本条只读源码核对，没有运行 Godot 门禁。
