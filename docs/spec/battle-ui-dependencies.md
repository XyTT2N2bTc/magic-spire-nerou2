# 战斗界面模块：依赖约束（cleaner 核对）

本文件是战斗界面模块 `ui/battle/` 的依赖约束：允许的依赖边、禁止的边与写入面。
本文件不写执行结果：通过／失败／未执行登记 `docs/record/verification.md`。
重写设计见 `docs/record/proposals/battle-rewrite.md`（未落地提案；落地部分以本文件与 `docs/spec/release-interface.md` 为准）。

路径约定：不带 `spire-godot/` 前缀的 `ui/`、`tests/`、`tools/`、`core/`、`data/` 路径均相对 `spire-godot/`；`docs/` 相对仓库根。

## 已落地文件

| 文件 | 职责 |
| --- | --- |
| `ui/battle/battle_metrics.gd` | 纯静态：`ui/battle/battle_metrics.gd::dp_per_logical`（屏幕物理高与 dpi → 每逻辑像素的 dp；dpi ≤ 0 或屏高缺失按基准 160 换算）、`ui/battle/battle_metrics.gd::tokens`（`hit`／`font_min`／`font_body`／`font_title`／`gap_s`／`gap_m`／`gap_l`／`bar_h`／`coarse`）、`ui/battle/battle_metrics.gd::regions`（画布 → 战斗区划；宽 1600 时等于收口前的战斗几何，更宽只伸展敌方舞台） |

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
`ui/main.gd::_hand_place_row` 的行中心、跨度、行高与卡高读同一缓存。

写入面：区划缓存 `ui/main.gd::battle_regions` 只由 `ui/main.gd::_refresh_battle_metrics` 写入，
它只在 `ui/main.gd::_ready` 与视口 `size_changed` 时调用；表值不变不重绘，表值改变触发一次全量 `render`。
点击与提交路径只读缓存，不重算（判据：`tests/display_ui_cases.gd::battle_metrics_geometry`）。

## 允许的依赖边

新增只限下列，其余沿用现状：

| 从 | 到 | 说明 |
| --- | --- | --- |
| `ui/main.gd` | `ui/battle/battle_metrics.gd` | 区划缓存的唯一读写者 |
| `ui/shell/body_sidebar.gd`、`ui/shell/header.gd` | `ui/battle/battle_metrics.gd` | 读令牌与区划 |
| `ui/card_face.gd` | 无新增 | 悬停放大只读 host 的显示设置 |
| `ui/battle/action_icons.gd` | `assets/ui/icons/*.png` | 声明表纹理＋缺图回落程序绘制：`TEXTURES` 是 kind → 图标的唯一来源，只在 `kind` 变化时加载；无表项或加载失败的 kind 回落程序绘制 |

`ui/battle/` 下尚未落地的呈现者（身体详情层 body_overlay、行动菜单 action_menu、手牌扇形 hand_fan）
的允许边以 `docs/record/proposals/battle-rewrite.md` 第 8 节为准；各自落地时同批把对应行写进上表。

## 禁止的边

- `ui/battle/*` → `core/*`、`data/*`（不 preload）。
- `ui/battle/*` → `ui/command_router.gd`（提交只经 `ui/main.gd` 交来的回调）。
- `ui/battle/battle_metrics.gd` 与后续的手牌扇形 hand_fan → 任何控件或 View（纯函数）。
- 任何文件读 `game.state`。

判据：`tests/architecture_cases.gd::slice_dependency_directions`（`ui/battle/` 不引用 core、data、路由与 `game.state`；`ui/battle/battle_metrics.gd` 无控件、View、场景树、显示服务器与 preload）。

## 写入面

详情层模式、页签、行动面板开合与页、魔瓶面板开合只由 `ui/main.gd` 的对应字段持有，各有唯一写入函数；
区划缓存只在 `ui/main.gd::_ready` 与视口 `size_changed` 回调写入（见「区划」）。
