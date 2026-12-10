# 战斗界面模块：依赖约束（cleaner 核对）

本文件是战斗界面模块 `ui/battle/` 的依赖约束：允许的依赖边、禁止的边与写入面。
本文件不写执行结果：通过／失败／未执行登记 `docs/record/verification.md`。
重写设计见 `docs/record/proposals/battle-rewrite.md`（未落地提案；落地部分以本文件与 `docs/spec/release-interface.md` 为准）。

路径约定：不带 `spire-godot/` 前缀的 `ui/`、`tests/`、`tools/`、`core/`、`data/` 路径均相对 `spire-godot/`；`docs/` 相对仓库根。

## 已落地文件

| 文件 | 职责 |
| --- | --- |
| `ui/battle/battle_metrics.gd` | 纯静态：`ui/battle/battle_metrics.gd::dp_per_logical`（屏幕物理高与 dpi → 每逻辑像素的 dp；dpi ≤ 0 或屏高缺失按基准 160 换算）、`ui/battle/battle_metrics.gd::tokens`（`hit`／`font_min`／`font_body`／`font_title`／`gap_s`／`gap_m`／`gap_l`／`bar_h`／`coarse`）、`ui/battle/battle_metrics.gd::regions`（画布 → 战斗区划；宽 1600 时等于收口前的战斗几何，更宽只伸展敌方舞台） |
| `ui/battle/hand_fan.gd` | 纯静态：`ui/battle/hand_fan.gd::slots`（张数、手牌带、卡面尺寸 → 每张的位置与倾角；放不下时步距收窄为叠放，不越出手牌带） |
| `ui/battle/action_menu.gd` | 行动菜单呈现者：面板几何（行、格、页签、挣脱格、姿态格）与收起手势；只调用 `ui/main.gd` 交来的 `dismiss` 回调；`ui/battle/action_menu.gd::icon` 生成图标控件 |
| `ui/battle/action_icons.gd` | 行动格图标：`ui/battle/action_icons.gd::kind_for`（行动 type 与魔女标志 → kind）与 `TEXTURES` 声明表（含菜单入口 `menu`）；只绘制，不读规则 |
| `ui/battle/body_overlay.gd` | 身体详情层呈现者：四区页签与当前区部位按钮；行、查询与回调都由 `ui/main.gd` 交入；只在 `ui/battle/body_overlay.gd::presentation_key` 变化时重建 |

## 令牌

| 令牌 | 公式 |
| --- | --- |
| `hit` | `clamp(ceil(48 ÷ dp), 56, 112)` |
| `font_min` | `max(14, ceil(11 ÷ dp))`；`font_body`＝`font_min`＋2；`font_title`＝`font_min`＋6 |
| `gap_s`／`gap_m`／`gap_l` | 4／8／16；`coarse`（`hit` ≥ 80）时 ×1.5 取整 |
| `bar_h` | `max(60, hit − 6)` |

`dp`＝`(屏幕物理高 ÷ 900) × 160 ÷ dpi`。

## 区划

`ui/main.gd` 的 `ENEMY_STAGE_LEFT`、`ENEMY_STAGE_WIDTH`、`HERO_STAGE_RECT`、`HERO_STATUS_RECT` 保留原名，改为读区划缓存的只读属性；
`ui/main.gd::_hand_place_row` 读同一缓存的 `hand_band` 与 `hand_card_height`，经 `ui/battle/hand_fan.gd::slots` 排扇形。
新呈现者读的区划键：`hand_band`（手牌带）、`action_panel` 与 `action_menu_button`（行动菜单）、`side_dock`（立绘坞）、`overlay`（行动面板收起时的详情层）、`overlay_beside_actions`（行动面板展开时的详情层，底边收到 `action_panel` 上沿）、`hit`（命中区令牌，行动面板与详情层行高同源）。
详情层矩形只由 `ui/main.gd::_body_overlay_area` 按行动面板开合派生，经 `ui/main.gd::_body_overlay_sync` 交给 `ui/battle/body_overlay.gd`（其静态矩形函数收 `(regions, area)`）。
层级按 `docs/record/proposals/battle-rewrite.md` 第 4.1 节：详情层 170、详情列与卡列 180 < 行动面板 `ui/main.gd::ACTION_PANEL_Z` 190 < 悬停放大的手牌 200（`ui/card_face.gd::_hover`）< 拖放提示 220、抽屉 228／230、拖牌幽灵 240 < 模态 300 起。

写入面：区划缓存 `ui/main.gd::battle_regions` 只由 `ui/main.gd::_refresh_battle_metrics` 写入，
它只在 `ui/main.gd::_ready` 与视口 `size_changed` 时调用；表值不变不重绘，表值改变触发一次全量 `render`。
点击与提交路径只读缓存，不重算（判据：`tests/display_ui_cases.gd::battle_metrics_geometry`）。

## 配色令牌层

颜色只经 `ui/visual_theme.gd::color`（参数为 `ui/visual_theme.gd::TOKENS` 中登记的令牌名）读取；令牌名按「部件.用途」命名，不含色名与序号。
`ui/visual_theme.gd::DEFAULT_PALETTE` 是颜色字面量的唯一落点；`ui/visual_theme.gd::PALETTES` 按角色 id 给覆盖表，`ui/visual_theme.gd::palette` 合并默认表与覆盖表（未知角色回落默认表）。
未登记的令牌不回落为某个默认色，而是由 `tests/architecture_cases.gd::palette_tokens_only` 判红。

- 读取边：`ui/` 下的界面文件 → `ui/visual_theme.gd::color`；透明与白色调制（`Color.TRANSPARENT`、`Color.WHITE`、RGB 全为 1 的 `Color(...)`）不算颜色字面量。
- 尚未迁移的非战斗页按文件登记在 `tests/architecture_cases.gd::PALETTE_PENDING_LITERALS`（允许的颜色字面量处数）与 `tests/architecture_cases.gd::PALETTE_PENDING_ALIASES`（允许读取兼容别名的处数）；
  处数超过登记值判红，迁移后实际处数低于登记值也判红（登记值须同批下调，归零即删行），新文件不得入表。
  兼容别名 `ui/visual_theme.gd::GOLD` 等与 `ui/main.gd::GOLD` 等只读默认表，不随角色切换，新代码不得读取。
- 写入面：当前表 `ui/visual_theme.gd::_active` 只由 `ui/visual_theme.gd::use_palette` 写入；
  `use_palette` 的唯一调用方是 `ui/main.gd::_apply_character_palette`（相位切换与家园选角时调用；角色不变时只做一次比较，合并表不变时不重建主题与页面）。

判据：`tests/architecture_cases.gd::palette_tokens_only`（`ui/` 颜色字面量只在 `DEFAULT_PALETTE`、令牌全部登记、`TOKENS` 与默认表键一致、`use_palette` 单一调用方、待迁表处数与实际一致）。

## 允许的依赖边

新增只限下列，其余沿用现状：

| 从 | 到 | 说明 |
| --- | --- | --- |
| `ui/main.gd` | `ui/battle/battle_metrics.gd` | 区划缓存的唯一读写者 |
| `ui/main.gd` | `ui/battle/body_overlay.gd`、`ui/battle/action_menu.gd`、`ui/battle/action_icons.gd`、`ui/battle/hand_fan.gd` | 节构建器调用呈现者 |
| `ui/battle/action_menu.gd` | `ui/battle/action_icons.gd`、`ui/visual_theme.gd` | 排版与图标 |
| `ui/battle/body_overlay.gd` | `ui/visual_theme.gd` | 配色；行与查询由 `ui/main.gd` 交入 |
| `ui/card_face.gd` | 无新增 | 悬停放大只读 host 的显示设置 |
| `ui/battle/action_icons.gd` | `assets/ui/icons/*.png` | 声明表纹理＋缺图回落程序绘制：`TEXTURES` 是 kind → 图标的唯一来源，只在 `kind` 变化时加载；无表项或加载失败的 kind 回落程序绘制 |

上表以外的新增边（例如提案第 8 节为 `ui/battle/body_overlay.gd` 预留的查询边）落地时同批写进上表。

## 禁止的边

- `ui/battle/*` → `core/*`、`data/*`（不 preload）。
- `ui/battle/*` → `ui/command_router.gd`（提交只经 `ui/main.gd` 交来的回调）。
- `ui/battle/battle_metrics.gd` 与 `ui/battle/hand_fan.gd` → 任何控件或 View（纯函数）。
- 任何文件读 `game.state`。

判据：`tests/architecture_cases.gd::slice_dependency_directions`（`ui/battle/` 不引用 core、data、路由与 `game.state`；`ui/battle/battle_metrics.gd` 无控件、View、场景树、显示服务器与 preload）。

## 写入面

详情层模式、页签、行动面板开合与页、魔瓶面板开合只由 `ui/main.gd` 的对应字段持有，各有唯一写入函数：
- 行动面板开合：字段 `ui/main.gd::action_menu_open`，只经 `ui/main.gd::_set_action_menu` 写入；唯一例外是重开局复位 `ui/main.gd::_reset_interface` 直接清零（复位时不重建行动区）。
  能建行动面板的相位只由 `ui/main.gd::_action_rail_phase` 判定，`ui/main.gd::_build_action_rail` 与 `ui/keyboard_input.gd::handle` 的快捷键展开共用它。
- 详情层：打开经 `ui/main.gd::_open_body_overlay`、`ui/main.gd::_open_body_overlay_for_drag`（混合目标牌经 `ui/main.gd::_dwell_body_overlay` 停留 0.35 秒），
  用户收起（Esc／返回键、`ui/keyboard_input.gd::cancel`、打开抽屉、详情层的「关闭」「取消」按钮）只经 `ui/main.gd::_close_body_overlay`，同时清已选牌与候选；
  选牌、选行动、选敌、键盘导航、商店侧栏与复位等迁移在各自的状态切换里直接清 `ui/main.gd::show_body`，不经它；
  详情层部位按钮只经 `ui/main.gd::_inspect_overlay_body` 切换检视（再按同一部位取反显示）；显示同步只经 `ui/main.gd::_body_overlay_sync`。
- Esc 与安卓返回键只经 `ui/main.gd::_dismiss_top_layer`（调用方 `ui/keyboard_input.gd::cancel`、`ui/main.gd::_notification`），
  每次只收起最上层：抽屉／模态 → 详情层 → 展开的行动菜单；都没有时走原回退。
区划缓存只在 `ui/main.gd::_ready` 与视口 `size_changed` 回调写入（见「区划」）。
