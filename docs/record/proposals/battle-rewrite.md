# 战斗界面重写方案：主区不受挤压、身体折叠、行动菜单、扇形手牌

状态：**未落地**（重写设计与切片计划，规划者契约；不代表当前界面契约）。
日期：2026-12-09。标记：`needs-human-review`（新增界面模块与界面包内依赖边，见第 9 节）。
域：`spire-godot/ui/` 的战斗页表现层（`ui/main.gd` 战斗相关节、`ui/shell/`、`ui/elements/`、
`ui/arena.gd`、`ui/quick_release_bar.gd`、`ui/drag_targets.gd`、`ui/keyboard_input.gd` 与新增的 `ui/battle/`）。
现行界面契约仍以 `docs/spec/release-interface.md`、`docs/spec/response-pipeline.md` 为准；
每个切片落地时由实现者在同批改写第 7 节点名的契约段落。

路径约定：不带 `spire-godot/` 前缀的 `ui/`、`tests/`、`tools/`、`core/` 路径均相对 `spire-godot/`。

## 0. 依据与范围

- 人的裁定（2026-12-09）：战斗内降密会继续挤压主战斗区，改为**按现有接口重写战斗界面**；
  布局、层级、区域划分、信息呈现方式可推倒重来，新增界面文件、界面内部模块与界面包内的依赖边在授权内。
  原「切片 C 战斗 HUD 降密」作废（见 `docs/record/proposals/ui-overhaul.md` 第 5 节）。
- 人的补充方向（同日，最新，优先于本文其它设想）：
  1. 身体与拘束具**常态折叠**，平时主区旁只放一幅立绘；选中解拘束类牌（或其它以装备／身体部位为目标的操作）后，
     用**遮住主战斗区的详情层**显示身体部位与装备详情，完成、取消或打出后收起。
  2. 行动 **icon 化**，全部行动收进**同一个二级菜单**，点击入口后展开全部行动。
  3. 手牌**扇形叠放、悬停放大**。
- 必须原样复用、不得绕过的接口见第 2 节；重写的是表现层，不是规则内核。
- 不在授权内（列入第 10 节待人裁定，不排进今晚）：改 `core/`、`content/`、`data/` 语义；新运行时依赖；
  存档 schema 或设置文件格式变化（含新增键位等持久化键）；玩法与数值；玩家可见文案的意思。

## 1. 目标与非目标

目标（按优先级）：

1. **主战斗区占主导**：常驻控件只保留立绘入口、资源、手牌、行动菜单入口、结束回合与少量导航；
   其余信息按需展开，展开层覆盖在主区之上，收起后主区完整恢复。
2. **手机横屏可用**：所有可点控件满足命中下限（≥48 dp 等效，第 3.2 节），常驻文字满足字号下限；
   键盘与触屏两种输入都能走完一场战斗。
3. **一个语义一条路径**：解拘束的选牌、选目标、拖牌、快捷目标只保留一个详情层；
   行动只保留一个菜单；提交仍只经 `ui/command_router.gd::emit`。

非目标：

- 不改规则判定、候选资格、费用、数值、随机与存档；不新增 `GameView` 字段（需要时列为待裁）。
- 今晚不切换 `stretch/aspect`（保持 1600×900＋`keep`）；宽屏利用与安全区放在后续切片 F1。
- 不重写非战斗页（地图、事件、商店、宝箱、监狱检视）；它们共用的身体栏组件随本方案一起改为折叠形态（第 4.6 节）。
- 不引入外部图标素材；缺图标时用程序绘制或文字占位（第 4.4 节）。

## 2. 现状取证（接口清单与耦合测试）

取证范围：读 `docs/spec/release-interface.md` 全文、`docs/spec/response-pipeline.md`、`docs/spec/project-map.md`、
`skills/spire-architecture/SKILL.md`、`skills/spire-ui-content/SKILL.md`，并在 `ui/main.gd` 及其依赖文件中定位入口。
现状截图沿用 `ui-overhaul.md` 第 2 节的仓外证据（`*-02-battle.png`、`*-04-equipment-detail.png`），本次未重截。

### 2.1 战斗界面的构建、刷新与输入入口

| 类别 | 入口（文件 → 符号） | 作用 |
| --- | --- | --- |
| 全量构建 | `ui/main.gd::render` → `_header`、`_battle_scene`、`_fixed_actions`、`_hand`、`_bottom_controls`、`_body_drawer`、`_feedback_entry`、`_player_picker`、`_refresh_drawers` | 战斗相位走 `render` 的末尾分支（含 `prepare`／`rest`／`prison`／战斗内奖励与驷马缚恢复） |
| 局部刷新 | `ui/main.gd::present`（`PRESENT_SECTIONS` 逐节）、`_present_needs_full_render` | 节键见 `docs/spec/response-pipeline.md`「既有节键表」 |
| 提交 | `ui/command_router.gd::emit`／`emit_deferred` → `ui/command_routes.gd::assemble` → `ui/main.gd::_submit` | 唯一提交通道；成功后统一清 `selected_card`／`show_body`／`player_pick` |
| 场景实例 | `ui/shell/game_layout.gd::begin_frame`／`hero_portrait`／`enemy_group`／`body_sidebar`／`end_frame` | 立绘与敌人分组跨帧复用 |
| 身体栏 | `ui/shell/body_sidebar.gd::configure`／`_presentation_key`／`_toggle`／`_drop_callbacks`／`expand_applied`／`handle_portrait_input` | 区域列表、先开先收、立绘放大、拖牌接收 |
| 身体详情 | `ui/main.gd::_body_drawer`／`_body_details`／`_refresh_body_details_section`／`_body_details_presentation_key`／`_equipment_tile`／`_equipment_actions`／`_card_target`／`_action_row` | 装备详情卡、选牌后的目标列表、保留牌列表 |
| 拖牌目标 | `ui/drag_targets.gd::begin`／`clear`／`focus_bodies`／`receiver`／`hint`；`ui/main.gd::_show_drop_targets`（`EquipmentDropStrip`） | 拖牌高亮、身体部位弹出目标条 |
| 部位选择 | `ui/main.gd::_player_picker`（`PlayerPart_*`）、`_receive_player_drop`、`_free_player_candidate` | 自由面牌选部位 |
| 动作栏 | `ui/main.gd::_build_action_rail`／`_basic_action_tile`／`_attack_tile_labels`／`_fit_action_line`／`_basic_action_reason`／`_action_presentation_key` | 体术、火球术、深呼吸；右键切形态 |
| 快捷挣脱栏 | `ui/quick_release_bar.gd::build`／`toggle`／`select`／`activate`／`cycle`／`candidate`／`update_tile` | 四区快捷目标、← → 循环、拖牌接收 |
| 姿态与墙面 | `ui/main.gd::_posture_controls`／`_wall_controls`／`_refresh_posture_section` | 坐下／站起、向墙移动 |
| 资源与回合 | `ui/main.gd::_build_resource_bar`、`_sync_hero_stage_meters`、`ui/mana_flask.gd::build` | 快感／魔力／捕缚条（侧栏与舞台各一套）、能量、抽弃牌堆、能力区、结束回合、投降、魔瓶 |
| 手牌 | `ui/main.gd::_hand`／`_hand_place_row`／`_card`；`ui/card_face.gd::_hover`／`_get_drag_data` | 增量手牌、行几何唯一写入点 |
| 输入 | `ui/main.gd::_input`／`_unhandled_key_input`／`_notification`（返回键）；`ui/keyboard_input.gd::handle`／`cancel`／`select_card`／`select_attack`；`ui/touch_input.gd` | 键盘、返回键、触屏桥接 |
| 反馈 | `ui/combat_feedback.gd`、`ui/enemy_feedback.gd`、`ui/battle_feed.gd`、`ui/impact_feedback.gd`、`ui/resource_feedback.gd`、`ui/card_motion.gd`、`ui/card_interaction.gd` | 只消费已提交结果 |

### 2.2 战斗界面消费的接口（必须原样复用）

| 文件 | 符号 | 用途与约束 |
| --- | --- | --- |
| `ui/command_router.gd` | `emit`、`emit_deferred`、`ROUTES` | 唯一指令入口；新控件只调这两个函数 |
| `ui/command_routes.gd` | `assemble`（经 host 读 `selecting_hand`、`card_is_free`、`free_card_source`、`quick_release_source`、`single_restraint_source`、`open_hand_selection`、`single_face_notice`、`quick_release_open`、`quick_release_region`） | 卡牌意图改道链；这些 host 成员名与语义不变 |
| `ui/target_queries.gd` | `facts`、`find`、`select`、`fact_key`、`fact_by_key`、`first_usable`、`body_at`、`equipment_entries`、`body_cards`、`single_body_card`、`single_equipment_card`、`drag_facts`、`equipment_choices`、`release_choices`、`release_candidate`、`family_facts`、`RELEASE_MODES` | 唯一目标查询；新模块不复制筛选算法 |
| `core/game.gd`（经 `ui/main.gd`） | `dispatch`、`get_view`、`number`、`command` | 只有 `ui/main.gd` preload core；新文件不 preload core |
| 只读投影 | `view.hand`、`view.body_groups`、`view.body_regions`、`view.display_facts`、`view.guard_bind`、`view.pressure`、`view.casting`、`view.enemies`、`view.statuses` 等 | 见 `docs/spec/release-interface.md`「只读投影与显示数据」 |
| 增量刷新 | `PRESENT_SECTIONS`、`PRESENT_DEMAND`、各 `*_presentation_key`／`*_key_hit`、`_sync_drag_versions`、`_submit_presentation_keys` | 节名与需求声明保持；新增读取同批进键 |
| 立绘 | `ui/equipment_portrait.gd::uses_fixed_portrait`、`snapshot`、`configure`；`ui/arena.gd::configure_hero`、`configure_enemy` | 立绘唯一组合器 |
| 拖放 | `ui/drop_target.gd`（`accepted_kind`、`hover_card`、`accept_card`、`receive_card`）、`ui/drag_targets.gd::receiver` | 原生拖放接收器；版本比对保留 |
| 卡面 | `ui/card_face.gd::dimensions`、`separate_keywords`、`_hover`；`ui/card_interaction.gd::inspect`／`begin_drag`／`clear` | 卡面与手势组件（切片 B 合入后消费） |
| 文案 | `ui/localization.gd::display`／`text`、`docs/spec/ondemand-copy.md`、`docs/spec/card-terms.md` | 不改文案意思 |
| 事件与反馈 | `docs/spec/event-pipeline.md`、`ui/combat_feedback.gd::play`／`sync_feed` | 不预测、不改结算 |
| 装备查询 | `docs/spec/equipment-query-seam.md` | 界面不重算外层与可触及 |

### 2.3 与现有战斗几何强耦合的界面测试

断言保留原则：**行为断言必须保住，几何断言随新布局重写**；同一行为只由一个测试方法验证。
下表的「要保住的行为」是重写后各切片 Gherkin 的输入。

| `-UISuite` | 文件 | 断言了什么（现状） | 要保住的行为 | 承接切片 |
| --- | --- | --- | --- | --- |
| `body_layout` | `tests/body_layout_ui_cases.gd` | 四区入口在立绘右侧且在 `BodyEquipmentPanel` 内；先开先收；放大立绘；详情卡纵向排列；拖牌取消不付费 | 查看部位不改状态；详情按真实 `layer` 外到内；耐久条读外层；共享装备只出现一次；拖牌取消不付费 | D1 |
| `targeting` | `tests/target_sidebar_ui_cases.gd` | 目标条贴在被瞄准部位旁；快捷区选中后点牌只提交一次；旧版本拒绝 | 共享查询契约；快捷目标提交一次；版本拒绝；普通悬停不打开行动目标 | D1、D3 |
| `basic_attacks` | `tests/basic_attack_ui_cases.gd` | 动作栏铺满战斗列、五格等宽、最右留切换键；部位图标不挡标题；快捷栏循环与探索火球术 | 右键切形态不扣费不推随机；姿势可见性；禁用原因可读；快捷循环；探索火球术不直接开火 | D3 |
| `keyboard` | `tests/keyboard_ui_cases.gd` | Z/X/V/F 在快捷页选区不攻击；B 开关身体详情；←/→ 循环 | 原快捷键全部有效；B 开关详情层；Esc 收起 | D1、D3 |
| `touch` | `tests/touch_ui_cases.gd` | 长按说明、下滑翻面、`PlayerPart_*` 触屏选择 | 触屏可达全部战斗操作；长按不提交 | D1、D2 |
| `display` | `tests/display_ui_cases.gd` | 局部刷新只重建脏节；`AttackActions`／`BodyEquipmentPanel` 节点保活；需求记录器 | 节键命中时节点与滚动保留；高频路径只做增量 | D0–D4 |
| `interface` | `tests/interface_ui_cases.gd` | 面板切换保留场景与手牌；关闭后无残留候选控件 | 同左 | D3、D4 |
| `guard` | `tests/guard_ui_cases.gd` | `HeroGuardBind` 位置不随悬停移动；捕缚移动按钮不与姿态重叠；单敌占满舞台 | 捕缚条拖牌造成伤害；读条不改状态 | D1、D4 |
| `consumables`（内含 `tests/mana_flask_ui_cases.gd`）及 `body_layout`、`services`、`wall`、`hero_art` 中的魔瓶断言 | `tests/mana_flask_ui_cases.gd` 等 | 瓶在抽牌堆上方；存入／取出按钮即时更新余额 | 真实点击存取；余额即时更新；次数点阵 | D4 |
| `wall` | `tests/wall_ui_cases.gd` | 真实点击墙面移动不结束回合；`Posture_stand_wall` | 同左（入口改进行动菜单） | D3 |
| `equipment_complete`、`special_equipment`、`shoulder`、`torso_binding`、`card_power`、`card_growth`（`tests/concentration_ui_cases.gd`）、`home`、`services`、`enemy_feedback` | 各 `*_ui_cases.gd` | 经 `ui.body_buttons[slot]`、`EquipmentDetails`、`ActionRailToggle`、`QuickRelease_*` 定位并真实点击 | 定位方式改由测试助手统一适配（第 6.0 节），断言语义不变 | D1、D3 |
| 共用助手 | `tests/ui_smoke.gd::inspect_body`、`reveal_body`、`start_drag`、`release_target`、`action_button`、`drag_control_to` | 直接点身体栏按钮与动作格 | 助手先经真实输入打开详情层或行动菜单，再定位原名控件 | D1、D3 |

另有源文本判据会随结构变化：`tests/architecture_cases.gd` 的 `SECTION_BODIES`、`SECTION_READ_SETS`、
`QUERY_WRAPPER_GROUPS`、`PRESENT_EXTERNAL_OWNERS`、`PRESENT_SYMBOL_FLOOR`（只升不降）。
新模块若在 `ui/main.gd` 之外读取事实组，须按既有机制同批登记（第 8 节）。

## 3. 尺度体系

### 3.1 逻辑画布与缩放

- 今晚保持 `display/window/size` 1600×900、`stretch/mode="canvas_items"`、`aspect="keep"`；
  战斗页的全部矩形由 `ui/battle/battle_metrics.gd` 的区划表派生，不再在函数内写字面坐标。
- 区划表以**画布尺寸**为输入：高恒为 900，宽 W∈[1600, 2100]。今晚 W 恒为 1600；
  后续切片 F1 改 `aspect="expand"` 后，20:9 横屏得到 W=2000，表按宽度伸展舞台，其余区域位置不变。
- 区划表只在视口尺寸或屏幕密度变化时重算（`size_changed`），重算触发一次全量 `render`；点击与提交不重算。

### 3.2 令牌（`ui/battle/battle_metrics.gd`）

换算：`dp_per_logical = (屏幕物理高 ÷ 900) × 160 ÷ dpi`；dpi 不可用（≤0）时按 160 处理。

| 令牌 | 公式 | 桌面 1920×1080（约 92 ppi） | 手机 2400×1080（约 405 ppi） |
| --- | --- | --- | --- |
| `HIT` 命中下限 | `clamp(ceil(48 ÷ dp_per_logical), 56, 112)` | 56 | 102 |
| `FONT_MIN` 常驻文字下限 | `max(14, ceil(11 ÷ dp_per_logical))` | 14 | 24 |
| `FONT_BODY` | `FONT_MIN + 2` | 16 | 26 |
| `FONT_TITLE` | `FONT_MIN + 6` | 20 | 30 |
| `GAP_S`／`GAP_M`／`GAP_L` | 4／8／16（手机 ×1.5 取整） | 4／8／16 | 6／12／24 |
| `BAR_H` 顶栏高 | `max(60, HIT − 6)` | 60 | 96 |

- 判断「粗粒度触控」只用 `HIT ≥ 80`：同一套布局，在粗粒度时切换少数组合方式（行动菜单两行、详情层右栏下移），
  不另建第二套界面。
- 命中区可以大于视觉：图标 44×44、命中区 `HIT`×`HIT`；相邻命中区不重叠，间距 ≥ `GAP_M`。
- 卡面内文字不受 `FONT_MIN` 约束（随卡面尺寸渲染）；静止手牌靠悬停放大与长按说明阅读（第 4.5 节）。
- 安全区：今晚 `keep` 的左右留边覆盖 20:9 机型的挖孔；运行时安全区计算放在 F1。

### 3.3 区划（W=1600，桌面令牌；括号内为粗粒度令牌下的值）

```
y=0   ┌──────────────────────────── 顶栏 BAR_H（60 / 96）────────────────────────────┐
      │ 层数·回合·先后手·警戒·距墙   遗物行            状态 道具 卡组 塔路 反馈 菜单 │
y=60  ├────────┬──────────────────────────────────────────────────────────────────────┤
      │ 立绘入口 │                         主战斗区（舞台）                          │
      │ 260 宽  │   我方站姿＋状态条＋快感/魔力/捕缚条        敌人 1   敌人 2   敌人 3 │
      │ 四区角标 │                                                   即时记录（右上）│
y=580 │        │                 ┌──── 行动菜单展开面板（仅展开时）────┐            │
y=680 ├────────┴───────┬─────────┴──────── 手牌扇形叠放 ────────────┴┬────────────┤
      │ 左下坞：能量 抽牌堆 │                                         │ 右下坞：结束回合│
      │ 魔瓶 能力区       │                                         │ 弃牌堆 行动 投降 │
y=900 └────────────────┴─────────────────────────────────────────────┴──────────────┘
```

| 区域 | 矩形（桌面） | 说明 |
| --- | --- | --- |
| 顶栏 `top_bar` | (0, 0, W, BAR_H) | 信息条＋图标导航；遗物行并入顶栏中段 |
| 立绘入口 `side_dock` | (0, BAR_H, 260, 620−BAR_H) | 只放装备立绘与四区角标（第 4.2 节） |
| 舞台 `stage` | (260, BAR_H, W−260, 680−BAR_H) | 我方占左 1/3，敌人占右 2/3；即时记录贴右上 |
| 行动面板 `action_panel` | (300, 580−(HIT+16)·rows, W−600, (HIT+16)·rows) | 只在展开时存在，锚在手牌带上方 |
| 详情层 `overlay` | (0, BAR_H, W, 680−BAR_H) | 覆盖立绘入口与舞台；不覆盖顶栏与手牌带 |
| 手牌带 `hand_band` | (300, 680, W−600, 220) | 卡面高 252，静止露出约 210，悬停整张抬起 |
| 左下坞 `left_dock` | (0, 620, 300, 280) | 能量圆章、抽牌堆、魔瓶、能力区，2×2 排布，每格 ≥ HIT |
| 右下坞 `right_dock` | (W−300, 620, 300, 280) | 结束回合（主按钮）、弃牌堆、行动菜单入口、投降 |

## 4. 重写设计

### 4.1 场景树

```mermaid
flowchart TB
  Main[ui/main.gd 页面编排与唯一提交入口] --> Layout[ui/shell/game_layout.tscn]
  Layout --> Gallery[MoonlitGallery 背景]
  Layout --> TopBar[ui/shell/header.tscn 顶栏：信息＋图标导航＋遗物行]
  Layout --> Dock[ui/shell/body_sidebar.tscn 立绘入口（折叠形态）]
  Layout --> Stage[舞台：HeroArt＋EnemyGroup_*＋舞台资源条＋状态条＋即时记录]
  Layout --> HandBand[手牌带：card_face 按扇形槽位]
  Layout --> LeftDock[左下坞：能量／抽牌堆／魔瓶按钮／能力区]
  Layout --> RightDock[右下坞：结束回合／弃牌堆／ActionMenuButton／投降]
  Layout --> Overlay[ui/battle/body_overlay.gd 身体详情层（按需）]
  Layout --> Menu[ui/battle/action_menu.gd 行动面板（按需）]
  Layout --> Popover[魔瓶弹出面板（按需）]
  Main --> Drawers[既有抽屉与模态层（最上层）]
  Metrics[ui/battle/battle_metrics.gd 令牌与区划表] -.-> TopBar
  Metrics -.-> Dock
  Metrics -.-> Stage
  Metrics -.-> HandBand
  Metrics -.-> Overlay
  Metrics -.-> Menu
```

层级（自下而上）：背景 → 舞台与坞 → 手牌（静止）→ 详情层 → 行动面板 → 悬停放大的手牌与拖牌幽灵 → 抽屉与模态。
详情层与行动面板同时存在时，详情层底边收到行动面板上沿（区划表给出两种矩形）。
模态抽屉仍按兄弟顺序置顶（不能只靠 `z_index`，见 `docs/spec/release-interface.md`「界面状态」）。

### 4.2 身体与拘束具：常态折叠 ＋ 详情层

**立绘入口（常驻）**：`ui/shell/body_sidebar.gd` 改为折叠形态——只保留 `EquipmentPortrait`（装备差分立绘）、
四区角标（头颈／手胸／性器／臀腿：件数、手胸与臀腿的 `restraint_degree`／4）与「新拘束」提示点。
区域列表、先开先收、立绘放大按钮（`ExpandPortrait`）删除。整块立绘是一个按钮（命中区 ≥ HIT），
四个角标是同一入口的分区快捷点：点角标＝打开详情层并定位到该区。

**详情层 `ui/battle/body_overlay.gd`（按需）**：覆盖 `overlay` 区域，深色半透明底，内容分四栏：

| 栏 | 内容 | 来源（复用） |
| --- | --- | --- |
| 立绘栏 | 同一 `EquipmentPortrait` 的大图（复用实例，不新建组合） | `ui/equipment_portrait.gd::configure` |
| 区域栏 | 四个区域页签（件数、严密度）＋所选区域的精准部位按钮（注册进 `ui.body_buttons`，节点名与现状一致，底部保留 `BodyDurability` 外层耐久条） | 原 `body_sidebar.gd::configure` 的部位构造与 `_outer_item` |
| 详情栏 | 浏览：所选部位的装备卡（`EquipmentCard_*`，按真实 `layer` 外到内，展开后出现 `EquipmentActions`）；选牌：该牌在所选部位的目标卡（`EquipmentDropCard_*`，含伤害／耐久／开锁预览与禁用原因，点击即用、可接收拖牌）＋捕缚行 | 原 `_body_details`、`_equipment_tile`、`_card_target`、`_show_drop_targets`、`release_details.gd` |
| 牌栏 | 选牌时显示该牌大卡面（可翻面）、「取消」；浏览时显示区域摘要与「教程」 | `_display_card`、`release_details.gd::region_summary` |

打开方式（三种模式共用一个详情层，模式只是本地显示态）：

| 模式 | 打开 | 收起 |
| --- | --- | --- |
| 浏览 | 点立绘或角标；按 B；点快捷挣脱格（行动菜单「挣脱」页） | 关闭按钮（`CloseEquipmentDetails`）、再按 B、Esc／返回键、打开任一抽屉 |
| 选牌 | 点或按数字键选中一张以身体／装备为目标的牌（现有 `_activate_card` 设 `show_body=true` 的分支） | 成功提交（`_submit` 既有清理）、「取消」、Esc／返回键、改选不需身体目标的牌 |
| 拖牌 | 拖起一张只有身体／装备／捕缚目标的牌时自动打开；拖起混合目标的牌经过立绘入口停留 0.35 秒时打开 | 松手（提交、被拒或取消）后自动收起；不调用全量 `render`（拖动中的卡面不能被重建） |

键盘与触屏可达：页签、部位、装备卡、目标卡都是 ≥ HIT 的按钮，进入 `keyboard_input` 的焦点导航；
←／→ 在已选区域内循环拘束具（沿用 `quick_release_bar.gd::cycle`）；Esc 与安卓返回键先收起详情层再处理其它；
触屏长按目标卡显示说明，不提交。

**「新拘束」提示**：`body_sidebar.gd::expand_applied` 仍是唯一判定（只在战斗内成功提交后比较 `body_regions.targets`
的物理 ID）；效果从「展开左侧区域」改为「对应角标亮起提示点，并把该区设为下次打开详情层时的默认页签」。
不自动打开详情层，不选择装备，不派发行动。

### 4.3 解拘束流程逐条去处

| 现有流程（契约出处） | 新结构中的承担者 |
| --- | --- |
| 点身体区域、查看精准部位与装备（`release-interface.md`「身体入口、区域与详情卡」） | 立绘入口 → 详情层浏览模式的区域页签与部位按钮 |
| 先开先收、按高度收起最早区域（「自适应展开与严密度显示」） | 删除：详情层一次显示一个区域，部位列表在栏内滚动；严密度显示在页签与角标 |
| 部位按钮底部外层耐久条 | 保留在详情层部位按钮（`BodyDurability`），规则不变 |
| 详情卡：深色、细金边、装备小图、确认按钮固定在底部、正文独立滚动 | 详情层详情栏，规则不变；宽度由区划表给出（桌面 ≥ 560） |
| 点解除牌 → 选部位 → 选装备 → 确认（`_activate_card` → `_body_details` 的 `_card_target`） | 详情层选牌模式：区域页签上高亮可用区（`DragTargets.focus`），目标卡点击即提交 |
| 唯一装备直接落点（`single_restraint_source`） | 不变：点牌直接提交，不打开详情层 |
| 拖牌到身体部位 → 弹出目标条 `EquipmentDropStrip`（`_show_drop_targets`） | 拖牌模式：详情层自动打开，部位按钮悬停即在详情栏列出目标卡；目标条删除 |
| 自由面牌拖到人物 → 选部位面板（`_receive_player_drop`、`_player_picker`） | 详情层选牌模式（自由面）：区域栏按钮沿用 `PlayerPart_*` 名称，点部位后详情栏列出该部位的自由面目标 |
| 捕缚条接收拖牌（「捕缚条接收拖牌」：侧栏整行＋舞台条） | 舞台捕缚条（`HeroGuardBind`＋`GuardBindTarget`）保留；侧栏行删除；详情层打开时在详情栏顶部给出捕缚目标行，复用 `_guard_bind_drop_target` 的同一接收函数 |
| 快捷挣脱栏：四区格、右键切小部位、← → 循环、点格再点牌（「动作栏／快捷挣脱栏」「快捷目标循环…」） | 行动菜单「挣脱」页（第 4.4 节）保留四区格与全部手势；点格打开详情层浏览该装备；已选目标在详情层收起后仍有效 |
| 快捷模式下详情窗缩至横栏上方 | 详情层底边收到行动面板上沿（同一详情层，不另建窗口） |
| 探索火球术：单击进入目标选择、拖动到部位或快捷格 | 行动菜单火球术格：单击进入详情层选牌模式（火球的装备候选），拖动同拖牌模式 |
| 保留牌（`pending_retain` 在 `_body_details` 中列出） | 移出详情层，改为手牌带上方的选择条（与手牌选择器同一位置）；节仍为 `body_details` |
| 立绘放大（`ExpandPortrait`、`handle_portrait_input`） | 删除：详情层立绘栏即大图 |

### 4.4 行动：图标化 ＋ 一个二级菜单

- 右下坞一个入口按钮 `ActionMenuButton`（图标＋「行动」，命中区 ≥ HIT）。点击、或按任一行动快捷键，展开 `action_panel`。
- 面板两页，页签是面板首格的切换按钮（沿用节点名 `ActionRailToggle`）：
  - **行动页**：全部行动格——肘击、腿部动作（踢击／正义飞踢等形态）、近身短打、火球术、魔女行动、深呼吸、
    坐下／站起等姿态、向墙移动。节点名沿用 `BasicAttack_<type>`、`DeepBreath`、`Posture_*`、墙面原名，
    `candidate_buttons` 注册方式不变。
  - **挣脱页**：原四个快捷挣脱格（`QuickRelease_<region>` 与左右箭头），行为与键位不变。
- 行动格：主体是图标（44～64 视觉尺寸），左上角能量角标，右上角部位角标（沿用 `action-arms.svg`、`action-legs.svg`、
  `action-mouth.svg`），底边一行数值摘要（伤害、耗魔、次数）。不可用时整格变暗并带锁形角标；
  禁用原因与完整说明在悬停、键盘焦点或触屏长按时经 `_show_term` 显示（原 `_basic_action_tile` 的说明文本不变）。
  多形态行动：右键（桌面）或格内小箭头（触屏）切形态，零费用、不推随机，与现状一致。
- 点击行动格的效果与现状逐一相同：战斗中经 `command_router.emit` 提交当前所选敌人的候选；非战斗相位火球术进入目标选择；
  行动格仍可拖到敌人或人物。
- 面板开合：提交后面板保持展开（便于连续体术）；点入口、Esc／返回键、点面板外的舞台空白、开始选牌或拖牌时收起。
  开合与切页只改本地显示态，不提交、不读写存档；开合态不持久化。
- 快捷键：Z／X／V／F 在行动页对应行动（面板未展开时先展开再选中）；挣脱页展开时选区域（与现状快捷页一致）；
  B 打开详情层；行动菜单本身暂无独立快捷键（新增键位属设置文件新键，见第 10 节）。
- 图标来源：仓内已有 `assets/ui/action-*.svg` 与 `ui/status_icon.gd` 风格的程序绘制（`ui/battle/action_icons.gd`）。
  占位：火球术（程序绘制火焰）、深呼吸（三道弧线）、坐下／站起（程序绘制人形姿态）、向墙移动（箭头＋竖线）、
  魔女行动（星形）。程序图标不满意时列为后续手绘 SVG（F4）。

### 4.5 手牌：扇形叠放、悬停放大

- `ui/battle/hand_fan.gd` 提供纯函数 `slots(count, band: Rect2, card: Vector2) -> Array[{position, rotation}]`：
  牌数少时间距为卡宽＋`GAP_M`；放不下时压缩为 `(band.w − card.w) ÷ (count−1)`，允许重叠；
  角度按离中心距离线性变化（每张约 1.5°），中间高两端低的弧形。`ui/main.gd::_hand_place_row` 只调用它写位置，
  仍是行几何唯一写入点，「顺序／张数／带宽未变不调用」的规则不变。
- 悬停（桌面）或手指按下（触屏，`touch_input` 合成的鼠标进入）时，该牌放大到 1.35 倍、旋转归零、抬到完整可见并置于最上层；
  相邻牌不移动（避免每次悬停重排）。移出或松手恢复。该行为写在 `ui/card_face.gd::_hover`（扩展既有悬停入口，不另建）。
- 与切片 B 的协调：按下缩放反馈与悬停放大相乘（1.35×0.96）；长按 0.4 秒显示说明的规则不变；
  拖动开始时取消放大并交给 `card_interaction.begin_drag`；「减弱卡牌动效」时放大与恢复不做补间，直接到位。
- 拖牌出牌、选目标、翻面、抽牌演出与 `card_motion` 的位置抓取沿用现有接口；`card_motion.positions` 取到的是静止位，不是放大位。

### 4.6 舞台、顶栏与坞

- 舞台：我方站姿、状态条（竖排）、舞台资源条（快感、魔力、捕缚，唯一一套）位于舞台左 1/3；
  敌人按现有 `_place_enemy_row` 规则在右 2/3 排开；敌方行动标题在舞台顶部中央；即时记录贴舞台右上，不拦截输入。
- 顶栏：左侧信息条（层数、回合、先后手、警戒、距墙），中段遗物行，右侧图标导航（状态、道具、卡组、塔路、反馈、菜单），
  图标下方保留短标签与快捷键角标；「教程书」移入菜单抽屉。
- 左下坞：能量圆章（大）、抽牌堆、魔瓶按钮、能力区；魔瓶按钮打开弹出面板，面板内「存入」「取出」与次数点阵沿用
  `ui/mana_flask.gd` 的控件与候选，点面板外只收起面板，不穿透。
- 右下坞：结束回合（主按钮，保持长按结束与锁定纹样）、弃牌堆、行动菜单入口、投降（两次确认不变）。
- 非战斗页（地图、事件、宝箱、商店侧栏）共用折叠后的立绘入口与详情层；它们的资源栏与页面几何今晚不改，后续 F2 统一。

### 4.7 数据流与指令通道

```mermaid
flowchart LR
  subgraph Core[core（不改）]
    Dispatch[Game.dispatch] --> View[GameView.build 只读 View]
  end
  View --> Main[ui/main.gd：render / present 节构建器]
  Main -->|行与回调| Dock[body_sidebar 立绘入口]
  Main -->|行与回调| Overlay[body_overlay 详情层]
  Main -->|行与回调| Menu[action_menu 行动面板]
  Main -->|顺序与卡面| Fan[hand_fan 槽位 → card_face]
  Metrics[battle_metrics 令牌与区划] --> Main
  Queries[ui/target_queries.gd 共享查询] --> Main
  Queries --> Overlay
  Pointer[鼠标／触屏] --> Controls[按钮／卡面／DropTarget]
  Keys[键盘] --> KI[keyboard_input.handle]
  Controls --> Router[command_router.emit]
  KI --> Router
  Router --> Routes[command_routes.assemble]
  Routes --> Submit[ui/main.gd::_submit]
  Submit --> Dispatch
```

- 新模块是**呈现者**：从 `ui/main.gd` 的节构建器拿到已查询的行与回调，自己不调用 `command_router`、不读 `game`、
  不 preload core。详情层可直接调用 `ui/target_queries.gd` 的纯查询（它只吃 View），按第 8 节登记读集。
- 本地显示态（详情层模式与页签、行动面板开合与页、魔瓶面板开合）都是 `ui/main.gd` 上的纯 UI 字段，
  不进 GameState、不入存档；`_reset_interface` 与重开时清零。

### 4.8 增量刷新与失效条件

| 节（`PRESENT_SECTIONS` 名不变） | 构建器 | 键新增内容 | 失效即重建的范围 |
| --- | --- | --- | --- |
| `body_bar` | `layout.body_sidebar` → 立绘入口 | 角标（四区件数、严密度、提示点集合）、令牌、画布尺寸；删去展开顺序与部位行 | 只重建角标；立绘仍按 `EquipmentPortrait` 显示字段比较 |
| `body_details` | `_refresh_body_details_section` → 详情层或保留条 | 模式、当前页签、选中部位、选中牌 uid 与面、`quick_release_inspected`、拖牌载荷身份（不含版本）、令牌 | 详情层内容；立绘栏复用同一立绘实例 |
| `actions` | `_build_action_rail` → 入口按钮＋行动面板 | 面板开合、当前页、令牌、画布尺寸（原 `_action_presentation_key` 字段保留） | 收起时只保留入口按钮；展开时按键重建面板 |
| `hand` | `_hand`（`_hand_place_row` → `hand_fan.slots`） | 带宽（来自区划表） | 只有顺序、张数或带宽变化时重排；悬停放大不触发重建 |
| `resources` | `_refresh_resource_section` | 魔瓶面板开合 | 坞内控件按名复用 |
| `header` | `header.configure` | 令牌、画布尺寸 | 顶栏按钮 |

- 拖牌模式打开或收起详情层走 `_refresh_body_details_section` 的局部路径，不 `begin_frame`、不清 `card_buttons`。
- 视口尺寸或密度变化：区划表重算后全量 `render`；这是阶段切换级事件，不在点击路径上。
- 版本仍不进任何键；拖放载荷版本仍由 `_sync_drag_versions` 追平。

## 5. 新旧对照表

| 旧区域／函数 | 新位置 | 旧行为由谁承担 |
| --- | --- | --- |
| 左栏身体框 `BodyEquipmentPanel`（x 0—375，y 64—595） | 立绘入口 `side_dock` | 立绘：同一 `EquipmentPortrait`；区域与部位：详情层区域栏 |
| `body_sidebar.gd` 的 `_resize_regions`、先开先收、`expanded_body_regions` | 删除 | 详情层一次一个区域；`expanded_body_regions` 只剩「下次默认页签」 |
| `body_sidebar.gd::set_portrait_expanded`、`handle_portrait_input`、`ui/main.gd::handle_portrait_input` | 删除 | 详情层立绘栏 |
| `body_sidebar.gd::_toggle` | 详情层页签点击 | 同一本地选中态（`selected_slot`、`show_body`） |
| `body_sidebar.gd::_drop_callbacks` | 详情层部位按钮 | 同一 `_free_player_candidate` 接收逻辑 |
| `ui/main.gd::_body_details`（`EquipmentDetails` 面板） | 详情层详情栏与牌栏 | 装备卡、目标卡、区域摘要、关闭与教程按钮 |
| `ui/main.gd::_show_drop_targets`（`EquipmentDropStrip`） | 详情层详情栏的目标卡 | 同一候选、同一预览文字与禁用原因、同一 `receive_card` 提交 |
| `ui/main.gd::_player_picker`（选部位面板 `player_picker_panel`） | 详情层选牌模式（自由面） | `PlayerPart_*` 按钮名保留 |
| `_body_details` 里的保留牌列表 | 手牌带上方选择条 | 同一 `retain` 行与 `_action_row` |
| 资源区捕缚行 `SidebarGuardBindTarget` | 删除；详情层捕缚目标行 | 同一 `_guard_bind_drop_target` 接收函数 |
| 资源区 `MainResourcePanel`、`MainOverload`／`MainMana`／`MainGuardBind` | 删除 | 舞台资源条 `HeroOverload`／`HeroMana`／`HeroGuardBind`（唯一一套，提示文本合并） |
| `ResourceToolsPanel`、`EnergyMedallion`、`DrawPileButton`、`OpenPowers` | 左下坞 | 同一回调与抽屉 |
| `ManaFlask`（`FlaskDeposit`／`FlaskWithdraw`） | 左下坞魔瓶按钮＋弹出面板 | 同一 `mana_flask.gd` 控件与候选 |
| `DiscardPileButton`、`EndTurnButton`、`SurrenderButton`、`FlowButton_*` | 右下坞 | 同一候选、长按结束、锁定纹样、两次确认 |
| 动作栏 `BasicActionRail`、`_basic_action_tile`、`_attack_tile_labels`、`_fit_action_line` | 行动面板与 `action_icons` | 同一候选与说明；三行文字改为图标＋角标＋一行摘要 |
| 切换键 `ActionRailToggle`（⇄） | 行动面板首格（页签切换） | 同一 `quick_release_open` 语义 |
| `quick_release_bar.gd::build` | 行动面板「挣脱」页 | 四区格、箭头、右键、拖牌接收不变 |
| 姿态与墙面按钮（右侧 x 1330 列） | 行动面板行动页 | 同一 `posture`／`wall_move` 候选 |
| 顶栏文字按钮、`OpenTutorial` | 顶栏图标导航；教程进菜单抽屉 | 同一抽屉入口与快捷键 |
| `OpenFeedback`（舞台右上） | 顶栏图标 | 同一 `feedback_report.open` |
| `_relic_row`（舞台左上） | 顶栏中段 | 同一遗物候选与节键 |
| `_hand_place_row` 的平铺弧形 | `hand_fan.slots` 扇形叠放 | 行几何唯一写入点不变 |
| `card_face.gd::_hover` 上抬 44 | 放大 1.35 并置顶 | 同一悬停入口 |

## 6. 切片计划

### 6.0 共同约定

- **合入规则**：每片合入后游戏可玩；同一区域在任一时刻只有一种实现；不加开关，不保留旧控件。
  切片按区域替换，未轮到的区域保持现状，这不算两套界面并存。
- **起点**：切片 A、B 合入后的 `worker/ui-overhaul` 集成分支。`ui/card_face.gd`、`ui/touch_input.gd`、`ui/card_interaction.gd`
  作为组件消费；需要改动的切片在依赖表写明并给出理由。
- **测试适配**：`tests/ui_smoke.gd` 的共用助手是唯一适配点——`inspect_body`、`reveal_body`、`start_drag`
  先经真实输入打开详情层（D1）；`action_button`、`drag_control_to` 先经真实输入展开行动面板（D3）。
  不得用隐藏但仍可 `pressed.emit()` 的控件让测试通过。
- **生成物**：`tests/check_index.json`（只许 `tools/check-index.ps1 -Write`）与 `tests/state_readers.json`
  （只许 `tools/build_state_readers.gd -- --write`）每片在自己分支重生成；并行切片合入时冲突不手工合并，
  在集成分支重跑两个生成器后跑 `-Suite runner,architecture`。
- **判据表冲突**：`tests/architecture_cases.gd` 的 `SECTION_BODIES`／`QUERY_WRAPPER_GROUPS` 若两片同改，合入时按并集合并，
  合并后必须跑 `-Suite architecture`。
- **门禁**：在 `spire-godot/` 下执行；Godot 单引擎串行，按锁协议排队；改 `docs/spec`／`docs/design` 的切片加跑 `tools/check-docs.ps1`。
- **加固**：档次由协调者选定；各片「加固输入域」供选档后展开。

### 6.1 顺序与并行

```mermaid
flowchart LR
  D0[D0 区划令牌收口 · 35 分] --> D1[D1 身体折叠与详情层 · 120 分]
  D0 --> D2[D2 手牌扇形叠放 · 70 分]
  D0 --> D3[D3 行动菜单 · 110 分]
  D1 --> D4[D4 舞台、顶栏与坞 · 100 分]
  D3 --> D4
```

- D1、D2、D3 文件面不相交（主要冲突点已在 6.0 约定），可并行；D4 依赖 D1（捕缚行迁移）与 D3（入口按钮位置）。
- 今晚机时约 4 小时：D0 → D1∥D2∥D3 是今晚主体（关键路径约 155 分钟＋排队门禁）；
  D4 是今晚第二波，余时不足则顺延为后续第一项，届时右下坞入口按钮先放在 D3 给定的位置。

### 6.2 切片 D0：区划令牌收口（行为不变，预计 35 分钟）

域：新增 `ui/battle/battle_metrics.gd`；`ui/main.gd` 的常量 `HERO_STAGE_RECT`、`HERO_STATUS_RECT`、`ENEMY_STAGE_LEFT`、
`ENEMY_STAGE_WIDTH` 与 `_hand_place_row` 内的字面量（行中心 850、跨度 746、行高 630、卡高 252）。

依赖表：

| 文件 | 允许的改动 |
| --- | --- |
| `ui/battle/battle_metrics.gd`（新增） | 纯静态：`tokens(dp_per_logical)`、`dp_per_logical(screen_height, dpi)`、`regions(canvas, tokens)`；本片区划值等于现状几何；不 preload core，不读 View |
| `ui/main.gd` | 上列常量改为引用区划表（常量名保留）；`_hand_place_row` 读区划表；`_ready` 与视口 `size_changed` 时重算一次并缓存 |
| `tests/display_ui_cases.gd` | 令牌公式与区划判据（纯函数判据放在既有 `display` 界面套件内，不新增未登记的套件） |
| `tests/architecture_cases.gd` | `ui/battle/` 不 preload core 的判据（并入既有依赖方向判据） |
| `docs/spec/battle-ui-dependencies.md`（新增） | 第 8 节依赖规约原文落地 |
| `docs/spec/response-pipeline.md` | 文件域加 `ui/battle/` |
| `tests/check_index.json`、`tests/state_readers.json` | 仅经生成器 |

Gherkin：

```gherkin
功能: 令牌随屏幕密度换算
  场景: 手机密度（正例）
    假如 屏幕物理高 1080、dpi 405
    那么 HIT 为 102，FONT_MIN 为 24
  场景: 桌面（边界）
    假如 屏幕物理高 1080、dpi 92
    那么 HIT 为 56，FONT_MIN 为 14
  场景: 密度未知（最近反例）
    假如 dpi 为 0
    那么 按 160 换算，不出现除零或负值

功能: 收口不改几何
  场景: 1600×900 战斗页
    当 以区划表渲染战斗页
    那么 HeroArt、EnemyGroup_*、手牌各卡的矩形与收口前逐项相等
  场景: 点击路径不重算（最近反例）
    当 连续出两张牌
    那么 区划表重算次数为 0
```

门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite display,interface,guard,action_copy,hand_assist`；`& tools/check-docs.ps1`。

加固输入域：dpi {0, 72, 92, 160, 405, 640}×屏幕高 {720, 900, 1080, 1440, 2160}；画布宽 {1600, 2000, 2100}。

### 6.3 切片 D1：身体折叠与详情层（预计 120 分钟）

域：`ui/shell/body_sidebar.gd`／`.tscn`（改为立绘入口）、新增 `ui/battle/body_overlay.gd`；
`ui/main.gd` 的 `_body_drawer`、`_body_details`、`_refresh_body_details_section`、`_body_details_presentation_key`、
`_body_details_key_hit`、`_body_details_candidate_slice`、`_show_drop_targets`、`_player_picker`、`_receive_player_drop`、
`handle_portrait_input`、`_input` 中的立绘放大转发；`ui/drag_targets.gd::begin`／`clear`／`focus_bodies`；
`ui/keyboard_input.gd::cancel`；`ui/main.gd::_notification`（返回键顺序加入详情层）。

依赖表：

| 文件 | 允许的改动 |
| --- | --- |
| `ui/shell/body_sidebar.gd`、`ui/shell/body_sidebar.tscn` | 删除区域列表与放大态；保留 `configure`、`_presentation_key`、`expand_applied`（效果改为角标提示）、`_outer_item` |
| `ui/battle/body_overlay.gd`（新增） | 详情层三种模式；部位按钮注册 `ui.body_buttons`；装备卡与目标卡调用 `ui/main.gd` 既有构造函数 |
| `ui/main.gd` | 上列函数；保留牌改为手牌带上方选择条 |
| `ui/drag_targets.gd` | 拖牌模式开合详情层；捕缚提示改指详情层捕缚行 |
| `ui/keyboard_input.gd` | `cancel` 先收起详情层；←/→ 条件改读详情层已选区域 |
| `ui/battle/battle_metrics.gd` | 只改 `overlay` 与 `side_dock` 两项的值 |
| `tests/ui_smoke.gd` | `inspect_body`、`reveal_body`、`start_drag`、`release_target` 适配 |
| `tests/body_layout_ui_cases.gd`、`tests/target_sidebar_ui_cases.gd`、`tests/touch_ui_cases.gd`、`tests/keyboard_ui_cases.gd`、`tests/guard_ui_cases.gd`、`tests/concentration_ui_cases.gd` | 几何断言改为详情层判据；行为断言保留 |
| `tests/architecture_cases.gd` | `SECTION_BODIES`／`QUERY_WRAPPER_GROUPS` 登记详情层读集 |
| `docs/spec/release-interface.md` | 改写第 7 节列出的身体相关段落 |
| `docs/spec/response-pipeline.md` | 节键表 `body_bar`、`body_details` 行 |
| `tests/check_index.json`、`tests/state_readers.json` | 仅经生成器 |

不得：改 `ui/target_queries.gd` 的筛选算法；改候选、版本或提交；让详情层打开或收起触发全量 `render`（拖牌期间）。

Gherkin：

```gherkin
功能: 身体常态折叠
  场景: 战斗开局（正例）
    假如 战斗页以默认设置显示
    那么 立绘入口可见，四区角标显示件数
    并且 不存在区域部位列表、EquipmentDetails 与 ExpandPortrait
  场景: 新施加拘束具（边界）
    假如 敌人行动给手胸施加一件新拘束具
    那么 手胸角标出现提示点，详情层不自动打开，游戏快照只有该行动的变化
  场景: 同件加固（最近反例）
    假如 敌人只加固已有拘束具
    那么 不出现提示点

功能: 浏览详情层
  场景: 点立绘（正例）
    当 真实点击立绘入口
    那么 详情层覆盖舞台，显示四个区域页签与当前区的部位按钮
    并且 游戏快照不变
  场景: 键盘与返回（边界）
    当 按 B 打开后按 Esc
    那么 详情层收起，背后不触发任何行动
    当 安卓返回键请求
    那么 先收起详情层，再处理菜单
  场景: 查看装备
    当 点头颈页签再点眼部
    那么 详情栏按真实 layer 外到内列出眼罩等装备卡，部位按钮的耐久条读最外层

功能: 选牌打开详情层
  场景: 点挣扎牌（正例）
    当 点击一张挣扎牌
    那么 详情层以选牌模式打开，可用区域页签高亮
    当 点某目标卡
    那么 经 command_router 提交一次，详情层收起，能量按候选扣除
  场景: 唯一装备（边界）
    假如 该牌只有一个可落点
    当 点击该牌
    那么 直接提交，不打开详情层
  场景: 不可用目标（最近反例）
    当 点一张因上锁不可用的目标卡
    那么 显示正式原因，不提交，不改投别件
  场景: 取消
    当 选牌后按 Esc
    那么 详情层收起，selected_card 清空，快照不变

功能: 拖牌打开详情层
  场景: 拖解除牌到部位（正例）
    当 真实拖起一张解除牌
    那么 详情层自动打开且手牌节点未被重建
    当 悬停到手胸的乳头部位并松手在目标卡上
    那么 提交一次，详情层收起
  场景: 拖到空白处取消（最近反例）
    当 拖起后在顶栏松手
    那么 详情层收起，快照不变，不发指令
  场景: 旧版本（边界）
    假如 拖动期间视图版本变化
    那么 目标卡拒绝接收并显示「行动已失效」

功能: 捕缚与自由面
  场景: 捕缚行
    假如 存在捕缚
    当 拖挣扎牌并打开详情层
    那么 详情栏顶部有捕缚目标行，松手后伤害与舞台捕缚条同步
  场景: 自由面选部位
    当 把需选部位的自由面牌拖到人物
    那么 详情层以自由面选牌模式打开，PlayerPart_* 按钮可点
```

门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite body_layout,targeting,keyboard,touch,display,guard,equipment_complete,special_equipment,shoulder,torso_binding,card_growth,card_power,home,services,card_interaction`；
`& tools/check-docs.ps1`。

加固输入域：区域 {头颈, 手胸, 性器, 臀腿}×部位状态 {空, 单件, 多层, 共享外套, 上锁}；
打开方式 {点立绘, 点角标, B, 选牌, 拖牌, 快捷格}；收起方式 {关闭, Esc, 返回键, 成功提交, 改选牌, 抽屉}；
令牌 {桌面, 粗粒度}；语言 {简体中文, English, 日本語}。

### 6.4 切片 D2：手牌扇形叠放、悬停放大（预计 70 分钟）

域：新增 `ui/battle/hand_fan.gd`；`ui/main.gd::_hand_place_row`；`ui/card_face.gd::_hover`（切片 B 合入后）。

依赖表：

| 文件 | 允许的改动 |
| --- | --- |
| `ui/battle/hand_fan.gd`（新增） | 纯函数 `slots(count, band, card)` |
| `ui/main.gd` | 只改 `_hand_place_row` |
| `ui/card_face.gd` | `_hover` 放大、置顶、旋转归零与恢复；读「减弱卡牌动效」；理由：悬停的唯一入口在此，切片 B 已合入不冲突 |
| `ui/battle/battle_metrics.gd` | 只改 `hand_band` 一项 |
| `tests/card_interaction_ui_cases.gd`、`tests/display_ui_cases.gd` | 扇形与放大判据；`present_hand_incremental` 不退化 |
| `docs/spec/release-interface.md` | 「卡面尺寸与图鉴预览」首条中的手牌间距与悬停枢轴 |
| `tests/check_index.json`、`tests/state_readers.json` | 仅经生成器 |

Gherkin：

```gherkin
功能: 扇形叠放
  场景: 五张牌（正例）
    那么 相邻牌不重叠，角度左负右正，中间最高
  场景: 十张牌（边界）
    那么 全部牌在手牌带内，相邻牌重叠且每张至少露出卡名与费用
  场景: 一张牌（最近反例）
    那么 居中、角度为 0，不除零

功能: 悬停放大
  场景: 鼠标悬停（正例）
    当 鼠标移到被重叠的第 4 张牌
    那么 该牌放大到 1.35、角度 0、完整可见且在最上层，相邻牌位置不变
    并且 游戏快照不变
  场景: 触屏按住（正例）
    当 手指按在该牌上
    那么 同样放大；按住 0.4 秒显示说明，不提交
  场景: 开始拖动（边界）
    当 放大后拖动
    那么 放大取消，拖牌与选目标流程与现状一致
  场景: 减弱动效
    假如 开启「减弱卡牌动效」
    那么 放大与恢复在同一帧到位
  场景: 增量刷新不退化（最近反例）
    当 悬停 10 次
    那么 _hand_place_row 调用 0 次，手牌节点身份不变
```

门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite card_interaction,touch,hand_assist,display,interface,keyboard,card_splash`；
`& tools/check-docs.ps1`。

加固输入域：手牌数 {0, 1, 2, 5, 8, 10, 12}；牌状态 {可打出, 不可打出, 翻面中, 新抽入}；输入 {鼠标, 触屏}；动效 {常规, 减弱}。

### 6.5 切片 D3：行动菜单（预计 110 分钟）

域：新增 `ui/battle/action_menu.gd`、`ui/battle/action_icons.gd`；`ui/main.gd` 的 `_fixed_actions`、`_build_action_rail`、
`_basic_action_tile`、`_attack_tile_labels`、`_fit_action_line`、`_action_line`、`_basic_action_reason`、`_action_presentation_key`、
`_action_key_hit`、`_posture_layout`、`_posture_presentation_key`、`_posture_key_hit`、`_unload_posture_section`、
`_refresh_posture_section`、`_posture_controls`、`_wall_controls`、`_bottom_controls`；
`ui/quick_release_bar.gd::build`／`toggle`；`ui/keyboard_input.gd::handle` 的行动键分支与 `select_attack`。

依赖表：

| 文件 | 允许的改动 |
| --- | --- |
| `ui/battle/action_menu.gd`（新增） | 入口按钮、面板、两页、格子排版；只调用 `ui/main.gd` 交来的回调 |
| `ui/battle/action_icons.gd`（新增） | 行动类型 → 纹理或程序绘制；无规则读取 |
| `ui/main.gd` | 上列函数 |
| `ui/quick_release_bar.gd` | `build` 改为在面板「挣脱」页内排版；`toggle` 改为切页 |
| `ui/keyboard_input.gd` | 行动键在面板收起时先展开；`select_attack` 改为不依赖动作栏常驻 |
| `ui/battle/battle_metrics.gd` | 只改 `action_panel` 与入口按钮两项 |
| `tests/ui_smoke.gd` | `action_button`、`drag_control_to` 适配 |
| `tests/basic_attack_ui_cases.gd`、`tests/keyboard_ui_cases.gd`、`tests/wall_ui_cases.gd`、`tests/action_copy_ui_cases.gd` | 几何断言改为面板判据；行为断言保留 |
| `tests/architecture_cases.gd` | 登记新文件读集（若有） |
| `docs/spec/release-interface.md` | 「动作栏／快捷挣脱栏」「快捷目标循环、详情联动与探索火球术」「输入域」键位段 |
| `docs/spec/response-pipeline.md` | 节键表 `actions`、`posture` 行 |
| `tests/check_index.json`、`tests/state_readers.json` | 仅经生成器 |

不得：新增或删除候选；改 `attack_forms` 的规则；把禁用的行动隐藏（不可用要显示原因）；新增持久化键位。

Gherkin：

```gherkin
功能: 行动折入一个菜单
  场景: 默认收起（正例）
    那么 战斗页只有 ActionMenuButton，没有 BasicActionRail 与常驻行动格
  场景: 展开（正例）
    当 真实点击 ActionMenuButton
    那么 面板显示肘击、腿部动作、近身短打、火球术、深呼吸、姿态与墙面移动的全部可用与不可用格
    并且 每格有图标与能量角标，命中区不小于 HIT
  场景: 提交（正例）
    当 点肘击格
    那么 对所选敌人提交一次，面板保持展开
  场景: 不可用（最近反例）
    假如 快感已降到最低使深呼吸禁用
    当 悬停或长按深呼吸格
    那么 显示正式原因，不提交
  场景: 收起（边界）
    当 按 Esc、点入口或开始拖牌
    那么 面板收起，快照不变

功能: 原快捷键
  场景: Z 选肘击
    假如 面板收起
    当 按 Z
    那么 面板展开并选中肘击，等待目标确认，与现状键盘流程一致
  场景: 挣脱页
    假如 面板处于挣脱页
    当 按 X
    那么 选中手胸区域，不攻击、不扣费；再按 X 收起该区详情

功能: 形态与姿态
  场景: 右键切形态
    当 在腿部动作格上右键
    那么 形态切换，零费用、随机不推进
  场景: 坐下
    当 点坐下格
    那么 提交姿态候选一次；坐姿下不可用的行动格显示原因
  场景: 墙面
    当 点向墙移动格
    那么 移动且不结束回合

功能: 探索火球术
  场景: 准备阶段
    当 点火球术格
    那么 进入详情层选牌模式列出火球的装备候选，不直接开火
```

门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite basic_attacks,action_copy,keyboard,display,interface,wall,status,pressure,touch,card_power,consumables,enemy_feedback,exploration,casting,guard,slip_motion`；
`& tools/check-docs.ps1`。

加固输入域：角色 {原角色, 小魔女}；相位 {battle, prepare, rest, prison}；姿势 {站, 坐, 靠墙}；
行动可用性 {全可用, 能量不足, 部位被缚, 次数用尽}；页 {行动, 挣脱}；令牌 {桌面, 粗粒度}；语言 {简体中文, English, 日本語}。

### 6.6 切片 D4：舞台、顶栏与坞（预计 100 分钟；依赖 D1、D3）

域：`ui/shell/header.gd`／`.tscn`、`ui/main.gd` 的 `_battle_scene`、`_sync_hero_stage_meters`、`_build_resource_bar`、
`_refresh_resource_section`、`_resource_presentation_key`、`_relic_row`、`_feedback_entry`、`_place_enemy_row`、`_speech_bubble` 几何；
`ui/mana_flask.gd::build`；`ui/battle_feed.gd::_ready` 的位置与尺寸；`ui/battle/battle_metrics.gd` 切换为第 3.3 节的最终区划。

依赖表：

| 文件 | 允许的改动 |
| --- | --- |
| `ui/shell/header.gd`、`ui/shell/header.tscn` | 图标导航、信息条、遗物行宿主；教程书移出 |
| `ui/main.gd` | 上列函数；删除侧栏资源面板与重复资源条 |
| `ui/mana_flask.gd` | 改为按钮＋弹出面板，控件名保留 |
| `ui/battle_feed.gd` | 只改 `_ready` 中的位置与尺寸 |
| `ui/battle/battle_metrics.gd` | 全表切换为最终区划 |
| `tests/guard_ui_cases.gd`、`tests/mana_flask_ui_cases.gd`、`tests/body_layout_ui_cases.gd`、`tests/display_ui_cases.gd`、`tests/interface_ui_cases.gd`、`tests/hero_art_ui_cases.gd`、`tests/enemy_ui_cases.gd` | 几何断言改为新区划判据 |
| `docs/spec/release-interface.md` | 「场景结构」「行动日志」位置描述、「捕缚条接收拖牌」 |
| `tests/check_index.json`、`tests/state_readers.json` | 仅经生成器 |

Gherkin：

```gherkin
功能: 主区不受挤压
  场景: 1600×900 三敌战斗（正例）
    那么 舞台宽不小于 1300，三名敌人与我方站姿互不重叠且不被常驻控件遮挡
  场景: 命中与字号下限（正例）
    当 枚举顶栏、左下坞、右下坞的可见启用按钮与非空文字
    那么 命中区短边不小于 HIT，文字不小于 FONT_MIN（快捷键角标除外）
  场景: 粗粒度令牌（边界）
    假如 HIT 为 102
    那么 左下坞与右下坞的 2×2 排布仍在各自区域内，不越过手牌带

功能: 资源只有一套
  场景: 快感与魔力
    那么 战斗页只有 HeroOverload、HeroMana，提示文本包含原侧栏说明
  场景: 捕缚（最近反例）
    假如 存在捕缚
    那么 只有舞台捕缚条与详情层捕缚行两个接收入口，不存在 SidebarGuardBindTarget

功能: 魔瓶弹出面板
  场景: 存入（正例）
    当 点魔瓶按钮再点存入
    那么 余额与两条资源条即时更新，次数点阵减一
  场景: 点面板外（最近反例）
    当 面板打开时点舞台空白
    那么 只收起面板，不触发背后行动

功能: 结束回合
  场景: 长按结束与锁定
    那么 EndTurnButton 在右下坞，长按结束与锁定纹样行为不变
```

门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite guard,body_layout,display,interface,hero_art,enemies,enemy_feedback,status,pressure,card_power,card_growth,services,wall,items,consumables`；
`& tools/check-docs.ps1`。

加固输入域：敌人数 {1, 2, 3}×敌人类型 {普通, 守卫, 六缚, 傀儡师}；捕缚 {无, 有}；魔瓶 {空, 半, 满, 次数用尽}；
令牌 {桌面, 粗粒度}；语言 {简体中文, English, 日本語}。

### 6.7 合入后

- 在集成分支重跑两个生成器并提交；`& tools/check.ps1 -Changed -Since <切片 A、B 合入后的集成提交>` 作开发期反馈；
  `& tools/check.ps1 -Suite recipe -TimeoutSeconds 1800`（真实输入长配方）。
- 是否跑完整回归 `-Suite all -UI -UISuite all` 由协调者按发版需要决定。
- 验收者按第 7.1 节流程实测。

### 6.8 完成定义（每片）

- 列出的门禁全部 `PASS`，`summary.json` 的 `status=passed` 且非 `source_changed`。
- 每个 Gherkin 场景有对应断言；同一功能的正例、最近反例、边界在同一个测试方法里。
- 清洁者报告写明域（核对 `docs/spec/battle-ui-dependencies.md`）；加固者按协调者选定档次完成或经批准跳过并记录理由。
- 第 7 节点名的契约段落同批改写（被取代的段落改写或删除，不加批注）。
- 未完成：任何门禁未跑或红；生成物手工编辑；被删除的旧控件在别处仍有调用；新控件绕过 `command_router`；
  测试经隐藏控件 `pressed.emit()` 通过；详情层或行动面板开合改变游戏快照。

### 6.9 后续切片（按收益排序）

1. **F1 宽屏与安全区**（待人裁定 2）：`project.godot` 改 `aspect="expand"`，区划表按 W 伸展；
   运行时读 `DisplayServer.get_display_safe_area` 收缩顶栏与坞；首页、地图、事件、商店等非战斗页需逐页确认在 W>1600 时
   居中或伸展不坏（影响面：全部页面与 `tests/ui_smoke.gd::_run` 固定的 1600×900 根尺寸），须先列页面清单再动手。
2. **F2 非战斗页统一坞**：地图、事件、宝箱、商店侧栏改用左下坞与舞台资源条，删除旧左栏资源面板。
3. **F3 行动菜单独立快捷键**（待人裁定 1）。
4. **F4 手绘行动图标**：替换程序绘制占位（火球术、深呼吸、姿态、墙面、魔女行动）。
5. **F5 粗粒度触控下的详情层排版**：牌栏下移为底部抽屉，部位列表横向滑动。
6. **F6 悬停时相邻牌让位**：需证明让位只改显示位置、不触发 `_hand_place_row`。

## 7. 验收流程与契约改写

### 7.1 验收流程（验收者，像人一样操作）

前置：独立 APPDATA；按锁协议启动**窗口模式** Godot；不得用测试替身直接调函数。
三种视口各走一遍：1920×1080、1280×720、2400×1080（2400×1080 另以触屏事件重走带 ★ 的步骤）。
每步截图，文件名 `<视口>-<步骤号>-<名称>.png`，结论逐视口逐步写通过、失败或未验证；桌面触屏模拟不得写成安卓真机验收。

1. 开局进入第一场战斗：截图确认舞台、立绘入口、手牌、行动菜单入口、结束回合同时可见，舞台未被常驻控件遮挡。
2. ★ 手牌：鼠标依次悬停第 1、3、末张牌，确认放大置顶；触屏按住 0.4 秒看到说明后松开，确认未出牌。
3. ★ 出牌：点一张攻击牌后点敌人；再把另一张攻击牌拖到另一名敌人。核对能量与敌人生命变化。
4. ★ 选目标：点一张挣扎或滑脱牌，确认详情层遮住舞台；在详情层切到有拘束具的区域，点目标卡；确认提交后详情层收起。
5. ★ 拖牌到目标：拖一张解除牌，确认详情层自动打开；悬停部位、松手在目标卡上；再拖一次到顶栏松手，确认取消且无变化。
6. ★ 行动菜单：点入口展开；点肘击打敌人；右键（触屏为格内箭头）切腿部动作形态；点深呼吸；按 Esc 收起；
   按 Z 确认面板展开并选中肘击；切到挣脱页点手胸格，确认详情层显示该区装备。
7. ★ 魔瓶：点魔瓶按钮，存入一次、取出一次，核对余额与资源条；点面板外确认只收起面板。（D4 未落地时按原位置操作并注明。）
8. ★ 装备详情：点立绘入口，逐个页签查看，展开一件装备的操作；按 B 收起；再按 B 打开后用 Esc 收起。
9. 结束回合：点结束回合（或按 E），等待敌方行动展示完毕；若有新拘束，确认角标提示点出现且详情层未自动打开。
10. 2400×1080：核对令牌为粗粒度（命中区 ≥ 96 逻辑像素），截图确认两侧留边内无控件被裁切。

### 7.2 `docs/spec/release-interface.md` 改写清单

| 段落 | 处理 | 切片 |
| --- | --- | --- |
| 「卡面尺寸与图鉴预览」首条（手牌间距、悬停枢轴） | 改写为扇形槽位与悬停放大 | D2 |
| 「场景结构」中左侧 x=0—375 三框几何、顶栏与动作栏框装饰两条 | 整段取代为区划表与坞 | D4（D1 先删身体框条目） |
| 「界面状态」立绘放大按钮与放大态输入两条及其图 | 整段删除，改写为详情层模式与开合 | D1 |
| 「界面行为契约 · 身体入口、区域与详情卡」 | 整段取代为立绘入口＋详情层 | D1 |
| 「自适应展开与严密度显示」 | 删除先开先收与框高规则；保留耐久条与严密度显示两条并改指详情层 | D1 |
| 「动作栏／快捷挣脱栏」 | 整段取代为行动菜单两页 | D3 |
| 「捕缚条接收拖牌」 | 改为舞台捕缚条＋详情层捕缚行 | D1（行）、D4（删侧栏） |
| 「快捷目标循环、详情联动与探索火球术」 | 详情窗口改为详情层；快捷格位置改为面板挣脱页 | D1、D3 |
| 「行动日志」中「战斗界面最右侧」 | 改为舞台右上 | D4 |
| 「场景拆分与按需刷新」中身体栏复用两条 | 改为立绘入口与详情层的复用与失效条件 | D1 |
| 「输入域」快捷栏按键与 ←/→ 条件 | 改为面板挣脱页与详情层 | D3、D1 |
| 「失败语义」自动展开一条 | 改为角标提示 | D1 |
| 「证据入口」几何检查一条 | 改为区划表判据 | D4 |

另：`docs/spec/response-pipeline.md` 的文件域（D0）、节键表 `body_bar`／`body_details`（D1）、`actions`／`posture`（D3）、
`resources`（D4）同批改写；`docs/design/input-controls.md` 的悬停放大与行动菜单键位由 D2、D3 补写。

## 8. 依赖规约（草案，D0 落地为 `docs/spec/battle-ui-dependencies.md`）

允许的依赖边（新增只限下列，其余沿用现状）：

| 从 | 到 | 说明 |
| --- | --- | --- |
| `ui/main.gd` | `ui/battle/battle_metrics.gd`、`ui/battle/body_overlay.gd`、`ui/battle/action_menu.gd`、`ui/battle/hand_fan.gd` | 节构建器调用呈现者 |
| `ui/shell/body_sidebar.gd` | `ui/battle/battle_metrics.gd` | 读令牌与区划 |
| `ui/shell/header.gd` | `ui/battle/battle_metrics.gd` | 读令牌与区划 |
| `ui/battle/body_overlay.gd` | `ui/target_queries.gd`、`ui/equipment_portrait.gd`、`ui/release_details.gd`、`ui/visual_theme.gd`、`ui/battle/battle_metrics.gd` | 纯查询与显示；读集登记到 `tests/architecture_cases.gd::QUERY_WRAPPER_GROUPS` |
| `ui/battle/action_menu.gd` | `ui/battle/action_icons.gd`、`ui/quick_release_bar.gd`、`ui/visual_theme.gd`、`ui/battle/battle_metrics.gd` | 排版与图标 |
| `ui/card_face.gd` | 无新增 | 悬停放大只读 host 的显示设置 |

禁止的边：`ui/battle/*` → `core/*`、`data/*`（不 preload）；`ui/battle/*` → `ui/command_router.gd`（提交只经 `ui/main.gd` 交来的回调）；
`ui/battle/hand_fan.gd`、`ui/battle/battle_metrics.gd` → 任何控件或 View（纯函数）；任何文件读 `game.state`。

写入面：详情层模式、页签、行动面板开合与页、魔瓶面板开合只由 `ui/main.gd` 的对应字段持有，各有唯一写入函数；
区划表缓存只在 `_ready` 与视口 `size_changed` 回调写入。

## 9. 复杂度标记（交协调者）

本计划标 `needs-human-review`，原因：新增 `ui/battle/` 模块与界面包内依赖边；D1 与 D3 无法仅凭 Gherkin 覆盖全部手感，
需要验收流程实测。人的裁定已授权新增界面文件、模块与界面包内依赖边（第 0 节），是否据此视为已审由协调者记录。

假设（可能爆雷）：

- `ui/main.gd` 中 D1、D3 改动的函数在文本上不相邻，并行合并只在生成物与判据表冲突；若实际冲突超出预期，改为 D1 → D3 串行。
- 拖牌期间局部打开详情层不会让原生拖拽丢失源控件；若 Godot 在兄弟顺序调整时中断拖拽，改为预建隐藏的详情层宿主。
- 粗粒度令牌下 9 个行动格需要约 9×(102+12)≈1030 宽，超过面板宽 1000，故面板按两行排（区划表给出一行与两行两种高度）；若两行仍遮住敌人名条，改为面板向上展开并收窄舞台敌人名条的下沿。
- 切片 B 的按下缩放与悬停放大相乘后视觉可接受；不可接受时由协调者裁定按下反馈只在非手牌控件上生效。
- 现有 UI 套件的真实输入助手足以驱动详情层与行动面板；若某套件绕过助手直接点旧节点，按 6.0 的适配规则在该片内修正。

## 10. 待人裁定（不排进今晚）

1. 行动菜单独立快捷键：需要在 `ui/key_bindings.gd::ACTIONS` 新增键位，属于设置文件新增持久化键。
2. 宽屏 `aspect="expand"` 与安全区（F1）：影响全部页面与界面测试的根尺寸，是否启用、何时启用。
3. 「减弱卡牌动效」是否同时关闭悬停放大的补间（本方案默认关闭补间、保留放大）：若人希望减弱动效时连放大也取消，需改设置项的意思。
4. 投降按钮是否移入菜单抽屉以减少右下坞误触：会改变常驻入口位置与两次确认的上下文。
