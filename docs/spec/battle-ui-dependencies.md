# 战斗界面模块：依赖约束（cleaner 核对）

本文件是战斗界面模块 `ui/battle/` 的依赖约束：允许的依赖边、禁止的边与写入面。
本文件不写执行结果：通过／失败／未执行登记 `docs/record/verification.md`。
重写设计见 `docs/record/proposals/battle-rewrite.md`（未落地提案；落地部分以本文件与 `docs/spec/release-interface.md` 为准）。

路径约定：不带 `spire-godot/` 前缀的 `ui/`、`tests/`、`tools/`、`core/`、`data/` 路径均相对 `spire-godot/`；`docs/` 相对仓库根。

## 已落地文件

| 文件 | 职责 |
| --- | --- |
| `ui/battle/battle_metrics.gd` | 纯静态：`ui/battle/battle_metrics.gd::dp_per_logical`（屏幕物理高与 dpi → 每逻辑像素的 dp；dpi ≤ 0 或屏高缺失按基准 160 换算）、`ui/battle/battle_metrics.gd::tokens`（`hit`／`font_min`／`font_body`／`font_title`／`gap_s`／`gap_m`／`gap_l`／`bar_h`／`coarse`）、`ui/battle/battle_metrics.gd::regions`（画布 → 战斗区划；宽 1600 时等于收口前的战斗几何，更宽只伸展敌方舞台）、`ui/battle/battle_metrics.gd::hero_rect` 与 `ui/battle/battle_metrics.gd::hero_status_rect`（区划、距墙格数、是否有墙 → 人像与状态行矩形） |
| `ui/battle/battle_motion.gd` | 纯数值表：战斗界面动效的时长、延迟、过冲系数，两个缓动函数 `ui/battle/battle_motion.gd::ease_out`、`ui/battle/battle_motion.gd::back_out`，轮盘图标浮动的 `ui/battle/battle_motion.gd::tree_float`，以及敌方行动各档的距离、振幅与次数（`ui/battle/battle_motion.gd::enemy_move`、`ui/battle/battle_motion.gd::enemy_way`），以及拘束变化演出的时间表（`ui/battle/battle_motion.gd::change_seconds`、`ui/battle/battle_motion.gd::change_page`）；呈现者与检查按常量名引用，自己不引用任何文件 |
| `ui/battle/radial_layout.gd` | 纯静态：`ui/battle/radial_layout.gd::layout`（中心、按类排列的叶键、展开的类、是否全开、节点直径 `hit`（取区划 `tree_hit`）、`coarse`、`tree_radii` 与圆钮直径 `orb`、边界 → 里圈与外圈各点、连线、是否用了拉长外圈）。中心不移动。类的方向固定（`ui/battle/radial_layout.gd::ANGLES`），缺类不移位；`release` 没有外圈叶与外圈连线；按弦长排叶，命中区不缩、叶不丢，放不下先加大半径，再横向拉长外圈。圆面占比 `ui/battle/radial_layout.gd::VISUAL`、圆面半径 `ui/battle/radial_layout.gd::drawn_radius` 与名字条的位置、大小（`ui/battle/radial_layout.gd::name_rect`）也在这里，排叶按命中圆与名字条都不相压计算（`ui/battle/radial_layout.gd::meet`）。唯一界面调用方是 `ui/battle/action_tree.gd` |
| `ui/battle/hand_fan.gd` | 纯静态：`ui/battle/hand_fan.gd::slots`（张数、手牌带、卡面尺寸 → 每张的位置与倾角；放不下时步距收窄为叠放，不越出手牌带） |
| `ui/battle/action_tree.gd` | 行动轮盘呈现者：圆钮、类圈、叶圈与连线的放置和绘制，圆形命中区，名字条与角标，圈内键盘焦点，点轮盘以外收起，拖叶期间让出画面。开合与换类的动效（`ui/battle/action_tree.gd::play`；只改控件的绘制偏移与不透明度，不改矩形与命中区；唯一的 Tween 与时钟在这里，任何新按下经 `ui/battle/action_tree.gd::_finish` 先落地；收起后还在渐隐的画面要提前撤掉时，`ui/main.gd::_set_action_menu` 调 `ui/battle/action_tree.gd::end_fade`，同样由 `_finish` 结束）。落地后的浮动与放大只在 `ui/battle/action_tree.gd::_stir` 逐帧推进，是否逐帧只由 `ui/battle/action_tree.gd::_wake` 决定。压暗的进度由 `ui/battle/action_tree.gd::shade` 给出，变化时调 `shaded`，压暗层本身归 `ui/main.gd`。几何、文案、叶（含每片叶的行）与回调 `on_leaf`、`on_category`、`on_orb`、`dismiss`、`label`、`shaded` 及只读查询 `blocked`（有没有窗口在页面前面，取 `ui/keyboard_input.gd::window_in_front`，不含过载）、`reduced`、`picked`（触屏当前选中的控件，取 `ui/touch_input.gd::armed_control`，并入放大与亮边的同一处判断；只由 `ui/battle/action_tree.gd::_mark` 询问，逐帧时每一步一次，静止时随 `ui/battle/action_tree.gd::_wake` 归位一次）都由 `ui/main.gd` 交入；叶按所属节分组（`ui/battle/action_tree.gd::configure` 收 `actions` 组，`ui/battle/action_tree.gd::set_group` 收其它组），一节只换自己的组；控件只在它显示的内容变化时重建，详情与拖放载荷每次从最新的叶读。不解释叶里的行 |
| `ui/battle/mana_bottle.gd` | 只绘制：动态魔瓶（`ui/battle/mana_bottle.gd::pour` 收自身、临时与上限三个数，`ui/battle/mana_bottle.gd::reading` 纯函数换算成各部分的份额，`ui/battle/mana_bottle.gd::layers` 是液体的唯一画法）与瓶旁的圆键 `Key`（「＋」「－」）；没有临时魔力时不逐帧。数值、文字、说明与按压都由 `ui/mana_flask.gd` 接 |
| `ui/battle/motion_trail.gd` | 移动中的圆形节点的残影：`ui/battle/motion_trail.gd::begin` 收各节点的起点、终点、起始时刻与时长，`ui/battle/motion_trail.gd::place` 按持有者的时钟摆放，`ui/battle/motion_trail.gd::clear` 收走；只画不收输入，没有自己的时钟，图像节点跨播放复用。唯一持有者是 `ui/battle/action_tree.gd` |
| `ui/battle/action_icons.gd` | 行动图标：`ui/battle/action_icons.gd::icon` 是图标控件的唯一工厂（由 `ui/battle/action_tree.gd` 与 `ui/main.gd` 调用并放置），`ui/battle/action_icons.gd::kind_for`（行动 type 与魔女标志 → kind）与 `TEXTURES` 声明表（含菜单入口 `menu` 与四个类）；`FITS` 记每张 PNG 图片里内容所在的圆，没有 `FITS` 条目的图（手、口、腿三张 SVG）与程序绘制按图片中心处理（`ui/battle/action_icons.gd::FIT_CENTRED`）；`ui/battle/action_icons.gd::placing` 据此把图贴到圆面并叠加浮动量 `drift`；只绘制，不读规则，没有时钟 |
| `ui/battle/body_overlay.gd` | 部位层呈现者（选中以身体部位为目标的牌，或挂钩选部位）：四区页签与当前区部位按钮；行、查询与回调都由 `ui/main.gd` 交入；只在 `ui/battle/body_overlay.gd::presentation_key` 变化时重建；选牌模式与选部位模式的部位按钮单击回调 `ui/main.gd::_pick_player_part`，并经 `ui/battle/detail_hint.gd::attach` 以 `target` 类挂详情（`ui/battle/body_overlay.gd::card_part_entry`，行取 `ui/main.gd::_part_rows`）；选位条标题由 `ui/battle/body_overlay.gd::pick_title` 派生；区页签外观只经 `ui/battle/body_overlay.gd::style_region_tab`（脱缚选择界面的区页签共用） |
| `ui/battle/detail_hint.gd` | 战斗常驻控件详情的唯一连线点：`ui/battle/detail_hint.gd::attach` 是元数据 `detail_kind`／`detail_entry` 的唯一写入者（类别取 `ui/battle/detail_hint.gd::KINDS` 的 `info`／`nav`／`action`／`target`），`ui/battle/detail_hint.gd::kind` 与 `ui/battle/detail_hint.gd::entry` 只读；显示与收起只经祖先中第一个定义 `_show_term` 的节点的 `_show_term`／`_hide_term` |
| `ui/battle/restraint_picker.gd` | 脱缚选择界面呈现者：居中立绘实例、同尺寸圆角框（按状态发光或灰）、叠放的后框与前框右上角的「+n」标签、外沿不透明向内渐隐的双靶环与两段折线引线、覆盖层（状态 `expanded` 只由 `_set_expanded` 写）、动效（数值取自 `ui/battle/battle_motion.gd`；入场、滑出与浮动只在 `_process` 改各框画面子节点 `RestraintFrameArt` 的位置与缩放、描线长度和引线层，收回与离场各用自己的 Tween，只画不收输入；都不改按钮矩形与布局；减弱动效经 `_body_overlay_sync` 交入）、焦点、区页签；只查看时按下只固定详情卡（`pinned` 只由 `_set_pinned` 写，每次同步经 `_refresh_detail` 更新或收起；卡的矩形用 `ui/battle/callout_layout.gd::detail_place` 选位），提交只经 `_submit`（可选框与详情卡的「解下」共用）；框、原因读取、左上角的卡面或总览牌构造与 `choose`／`cast`／`dismiss` 回调都由 `ui/main.gd::_body_overlay_sync` 交入；不读 `ui/target_queries.gd`、`ui/command_router.gd`、`ui/quick_release_bar.gd`、core、data |
| `ui/battle/restraint_detail.gd` | 只查看时固定在框旁的详情卡：一件的装备条目与它在这一页的键（「解下」「火球术」）；条目不变不重建。文字、费用、结果与原因都取交入的条目与行，按下只调 `release`／`cast`；唯一持有者是 `ui/battle/restraint_picker.gd` |
| `ui/battle/restraint_summary.gd` | 只查看时左上角的总览牌：标题、教程与关闭键、四区行（分页时换成选择界面交入的页签）、自由部位与页面说明；文字与回调全部交入，建好后不再改，由 `ui/main.gd::_body_overlay_sync` 在选择界面的 `card_fn` 里建 |
| `ui/battle/callout_layout.gd` | 纯静态：`ui/battle/callout_layout.gd::layout`（摆开与折叠、按侧容量（扣掉交入的避让矩形所占区段）、先放连接件的分边与取平、每侧固定的弧形模板（有避让时行只排在空档里）、两段折线引线与确定修正、各框的前框、后框与外缘矩形（引线接点、连接线端点与动效轴心取外缘）、覆盖层几何、放不下时按区分页；不用随机数）；`ui/battle/callout_layout.gd::plate_rect`（总览牌的矩形，分页时按页签数加高）；`ui/battle/callout_layout.gd::detail_place`（脱缚选择界面悬停详情与固定详情卡的选位；候选与逐级取舍见 [界面契约](release-interface.md) 脱缚选择模式） |
| `ui/battle/durability_stroke.gd` | 只绘制：框底与边（可选框 `restraint_pick.frame`、`restraint_pick.edge`，灰框 `restraint_pick.blocked_frame`、`restraint_pick.blocked_edge`）与沿圆角框边的耐久描线（`ui/battle/durability_stroke.gd::reveal` 只截短画出的部分，不改比例与颜色）；`ui/battle/durability_stroke.gd::trace` 是同一圈上用来对照的第二个长度，画成一道细线加一个刻度，要在改比例后留住旧长度的一方写它，默认不画；`ui/battle/durability_stroke.gd::path` 纯函数；框底、边与后框底的取色只经 `ui/battle/durability_stroke.gd::frame_colours`（选择界面的后框、灰框引线与灰靶环也经它取色） |
| `ui/battle/restraint_changes.gd` | 纯静态：`ui/battle/restraint_changes.gd::between`（提交前后两份 View → 逐框的变化与捕缚的升高，没有就是空）与 `ui/battle/restraint_changes.gd::on_show`（框与一页的上限 → 画哪些框、分几页、按种类的件数与没画出的件数）；规则见 [界面契约](release-interface.md)「拘束变化演出」 |
| `ui/battle/battle_filter.gd` | 压暗层，一层两用：脱缚选择界面取 `filter.dim`，打开的行动轮盘取 `filter.wheel`；开合只经 `ui/main.gd::_battle_filter_sync`，轮盘移动时的压暗进度经 `ui/main.gd::_battle_filter_shade` 写入，两者不同时出现，互换在同一帧内完成（先撤轮盘的，整页重建后再装选择界面的）。脱缚选择时在它上面点一下，松开时调交入的 `dismiss`；轮盘打开时没有 `dismiss`，收起由 `ui/battle/action_tree.gd::_input` 判定，淡入淡出由 `ui/main.gd::_battle_filter_shade` 按轮盘的 `shade` 写。其它控件相对压暗层的 `z_index` 只由三个助手写，抬高与还原只由 `ui/main.gd::_battle_filter_sync` 调用：`ui/main.gd::_battle_filter_place` 在压暗层开着时把控件放到它下一层（脱缚选择打开期间压暗层与抬起手牌之间的其它控件；轮盘打开期间的行动日志入口，此时数值比平时大），压暗层不在时写平时的值（行动轮盘的容器 `AttackActions` 建节点时由 `ui/main.gd::_build_action_rail` 经它取 `z_index`）；`ui/main.gd::_battle_filter_raise` 抬到压暗层上一层（脱缚选择的混合目标；打开或正在淡出的轮盘的 `AttackActions`）；`ui/main.gd::_battle_filter_restore` 还原（压暗层关闭，或控件不再是混合目标）。鼠标行为 `mouse_behavior_recursive` 由 `_battle_filter_place` 关掉、`_battle_filter_restore` 还原；另有一处直接写：同一次打开中先放到压暗层下、后来成为混合目标的控件，由 `_battle_filter_sync` 抬高后直接恢复它的鼠标行为并删掉元数据 `pick_idle_mouse` |

边：`ui/main.gd` → `ui/battle/restraint_picker.gd`、`ui/battle/battle_filter.gd`（经 `_body_overlay_sync`／`_battle_filter_sync` 配置）；`ui/main.gd::_restraint_offers` → `ui/target_queries.gd::release_offers`（`ui/main.gd` 读「来源可指向的束具」的唯一调用处，读路径登记在 `tests/architecture_cases.gd::SECTION_BODIES` 的 `body_details`）；`ui/main.gd` → `game.target_refusals`（只在 `ui/battle/restraint_picker.gd` 布局键变化时经交入的读取调用）；`ui/main.gd::_restraint_frames` 是框数据（每件束具一条、连接件每端一条，及其行、分级、紧度档与叠放宿主 `host`）的唯一来源，部位内次序经 `ui/quick_release_bar.gd::_ordered_equipment`、`release_standing`（不读事实）；`host` 由它读 `view.body_groups` 条目的 `cover_ids` 求出（`cover_ids` 的唯一读者），`ui/battle/callout_layout.gd::layout` 只消费 `host`，折叠与摆开的叠放同出一个 `stacks`；`ui/main.gd::_restraint_mixed_targets` → `ui/target_queries.gd::select`（混合目标捕缚，读该牌的 `card` 组，读路径登记在 `body_details`）与 `ui/main.gd::_restraint_door` → `ui/main.gd::_door_candidate`（混合目标牢门，读 `prison` 组，与牢门接收器同一入口），由 `ui/main.gd::_battle_filter_sync` 与 `ui/main.gd::_prison_location_details` 的牢门按钮单击回调调用；`ui/main.gd::_battle_filter_sync` 返回被抬起的控件，`ui/main.gd::_body_overlay_sync` 经 `ui/main.gd::_restraint_avoid_rects` 取它们的画布矩形，作为 `avoid` 交给 `ui/battle/restraint_picker.gd`（进其布局键），再交给 `ui/battle/callout_layout.gd::layout`；`ui/main.gd::_battle_filter_sync` 还经 `ui/main.gd::battle_feed` 把 `ui/battle_feed.gd` 节点（行动日志入口）放到压暗层下一层并关掉它的鼠标行为，关闭即还原。挂钩选部位读 `hook` 组的唯一路径是 `ui/main.gd::_pick_usable_parts`（经 `ui/drag_targets.gd::offers`），登记在 `tests/architecture_cases.gd::SECTION_BODIES` 的 `body_details` 与 `QUERY_WRAPPER_GROUPS`；`ui/main.gd::PRESENT_DEMAND` 的 `body_details` 行声明 `hook`。
只查看的来源（`ui/main.gd::_restraint_source` 派生的 `{kind:"inspect"}`）经同一个 `ui/main.gd::_restraint_frames` 取框，另读炫火自解行（`attack` 组，同经 `ui/main.gd::_restraint_offers`）与各件覆盖的部位；总览牌的数据只由 `ui/main.gd::_restraint_plate` 从 `view.body_regions` 与 `view.body_groups` 取；新拘束提示的清除只经 `ui/main.gd::_see_body_regions`。
演出拘束变化的来源（`{kind:"changes"}`）也经同一个 `ui/main.gd::_restraint_frames` 取框，不读任何事实行，另补被取下的件的框；时刻由 `ui/enemy_feedback.gd` 经 `ui/main.gd::_play_restraint_show` 交给 `ui/battle/restraint_picker.gd::play`，选择界面自己的时钟停着。
展示字段 `ui/main.gd::restraint_focus`：唯一写入函数 `ui/main.gd::_set_restraint_focus`（调用方 `ui/main.gd::_open_restraint_pick`、`ui/main.gd::_close_body_overlay` 与呈现者的 `focus_changed`）；失效条件：界面关闭即清空，打开期间随焦点移动更新，全量重建后据它恢复焦点。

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
`ui/main.gd::_hand_place_row` 读同一缓存的 `hand_transit` 与 `hand_card_height`，经 `ui/battle/hand_fan.gd::slots` 排扇形。
新呈现者读的区划键：`hand_transit`（手牌扇形）、`action_orb`、`action_caption`（圆钮旁的字）、`tree_center`、`tree_radii`、`tree_bounds`、`tree_hit`（行动轮盘；`tree_hit` 是打开后各节点的命中直径）、`side_dock`（立绘坞）、`overlay`（详情层）、`hit`（命中区令牌，收起的圆钮与详情层行高同源）；`ui/main.gd::_build_energy_and_piles` 与 `ui/main.gd::_build_turn_keys` 读 `energy`、`powers_transit`、`draw_pile`、`discard_pile`、`end_turn`、`surrender`，`ui/mana_flask.gd` 读 `mana_bottle`、`mana_stock`、`mana_deposit`、`mana_withdraw`；`ui/main.gd::_beside_bottle` 读 `card_band` 的左沿，使手牌区上方的面板不盖住瓶旁的键；`ui/main.gd::_retain_bar` 在粗粒度列读 `powers_transit` 的上沿，使保留选择条不盖住能力区键。
详情层矩形只由 `ui/main.gd::_body_overlay_area` 派生（`overlay` 截去立绘列），经 `ui/main.gd::_body_overlay_sync` 交给 `ui/battle/body_overlay.gd`（其静态矩形函数收 `(regions, area)`）。
层级按 `docs/record/proposals/battle-rewrite.md` 第 4.1 节：详情层 170、详情列与卡列 180 < 收起的行动轮盘 `ui/main.gd::ACTION_PANEL_Z` 190 < 悬停放大的手牌 200（`ui/card_face.gd::_hover`）< 打开的轮盘的压暗 `ui/main.gd::BATTLE_FILTER_TREE_Z` 205 < 打开的轮盘 206 < 拖放提示 220、抽屉 228／230、拖牌幽灵 240 < 模态 300 起。
鼠标取点按同级次序而不按 `z_index`：轮盘打开时 `ui/main.gd::_raise_action_tree` 把压暗层与轮盘依次移到同级控件之后（抽屉打开时排在抽屉层之前，并经 `ui/battle/action_tree.gd::cover` 停住轮盘的逐帧）。

写入面：区划缓存 `ui/main.gd::battle_regions` 只由 `ui/main.gd::_refresh_battle_metrics` 写入，
它只在 `ui/main.gd::_ready` 与视口 `size_changed` 时调用；表值不变不重绘，表值改变触发一次全量 `render`。
点击与提交路径只读缓存，不重算（判据：`tests/display_ui_cases.gd::battle_metrics_geometry`）。

第二版区划键（`docs/record/proposals/battle-rewrite-v2.md` 第 3.2、5.2 节）与上面的旧键并存；其中 `skip_show` 由 `ui/enemy_feedback.gd` 读取；旧键在其读者迁走前保持原值。
- 两列共用：`portrait_column`、`hero_x0`、`filter`、`tree_center`、`tree_bounds`。按 `coarse` 分桌面列与粗粒度列：`body_plus`、`vitals`、`top_bar`、`items`、`nav`、`relics`、`stage`、`wall_step`、`hero_box`、`hero_status_box`、`ability_ring`、`enemy_stage`、`enemy_rows`、`ribbon`、`energy`、`powers_transit`、`mana_bottle`、`mana_stock`、`mana_deposit`、`mana_withdraw`、`card_band`、`draw_pile`、`discard_pile`、`hand_transit`、`action_caption`、`action_orb`、`end_turn`、`surrender`、`skip_show`、`tree_hit`、`tree_radii`、`park`。
- 底部的键（`energy`、`powers_transit`、`mana_deposit`、`mana_withdraw`、两个牌堆、`end_turn`、`surrender`）的大小是各列的固定值，不随 `hit` 变：桌面列按 `hit`＝56、粗粒度列按 `hit`＝102 给出。`hit` 在 103～112（桌面列在 57～79）时，其中有的键略小于 `hit`；只有收起的圆钮（`action_orb`）随 `hit` 放大。
- 派生：`detail_overlay` 两列都等于 `stage`。画布变宽只伸展 `enemy_stage`。
- 第二版手牌带叫 `card_band`、身体详情层叫 `detail_overlay`（`overlay` 是旧键）。
- 过渡键：`hand_transit` 让现有大小的手牌排在两个牌堆之间，手牌改用 `card_band` 的尺寸后删除；`powers_transit` 把能力区放在能量上方，能力改为环绕人像后删除。
- 人像中心 x＝`hero_x0`＋`wall_step`×clamp(距墙格数, 0, 4)，无墙按 2 格；矩形为 `hero_box` 平移到该中心。状态行取同一中心 x，尺寸与 y 取 `hero_status_box`。两者只由 `ui/battle/battle_metrics.gd::hero_rect`、`ui/battle/battle_metrics.gd::hero_status_rect` 计算。
- 判据：`tests/display_ui_cases.gd::battle_metrics_geometry`（状态行与人像同中心；其辅助 `tests/display_ui_cases.gd::battle_metrics_v2_conflicts` 判常驻矩形两两不重叠、人像与状态行在每个距墙档位都落在 `stage` 内）。

## 配色令牌层

颜色只经 `ui/visual_theme.gd::color`（参数为 `ui/visual_theme.gd::TOKENS` 中登记的令牌名）读取；令牌名按「部件.用途」命名，不含色名与序号。
颜色字面量只落在 `ui/visual_theme.gd::DEFAULT_PALETTE` 与 `ui/visual_theme.gd::PALETTES` 的角色覆盖表（`original`、`witch`）里；覆盖表只写与默认表不同的令牌，`ui/visual_theme.gd::palette` 合并默认表与覆盖表（覆盖表缺项与未知角色回落默认表）。例外：`ui/display_settings.gd::ART_EDGE_FILL` 以十六进制串记录逐图采样的卡图两侧填充色，不随角色配色变；它不经 `Color(...)` 写法，故不被 `tests/architecture_cases.gd::palette_tokens_only` 命中，与图片的一致性由 `tests/interface_ui_cases.gd::card_art_edge_table` 核对。
未登记的令牌不回落为某个默认色，而是由 `tests/architecture_cases.gd::palette_tokens_only` 判红。

- 读取边：`ui/` 下的界面文件 → `ui/visual_theme.gd::color`；页面经 `const Palette=preload("res://ui/visual_theme.gd")` 读 `ui/visual_theme.gd::color`、`ui/visual_theme.gd::surface`、`ui/visual_theme.gd::window_frame`，不另设页面级颜色常量。不算颜色字面量的只有：`Color.TRANSPARENT`、`Color.WHITE`、四参数 `Color(0,0,0,0)`、RGB 全为 1 的四参数 `Color(1,1,1,a)`；三参数等其它写法都算字面量（判定只由 `tests/architecture_cases.gd::palette_exempt` 给出）。
- 字面量的写法由 `tests/architecture_cases.gd::PALETTE_LITERAL` 列出：数字（可带正负号）或字符串（单引号、双引号或 `r` 原始字符串）开头的 `Color(`（`Color` 与括号之间、括号与参数之间都可有空白）、`Color.html`／`Color.hex`／`Color.hex64`／`Color.from_*` 构造与 `Color8`（构造名与括号之间可有空白）、`Color.` 后接任一命名常量；
  `Color(` 在行尾未闭合时，按 `tests/architecture_cases.gd::PALETTE_OPEN_CALL` 把后续行接到右括号为止（至多 8 行）再判定，算在起始行。
- 兼容别名 `ui/visual_theme.gd::GOLD`、`CYAN`、`TEXT`、`MUTED`、`RED`、`INK`、`HUD`、`HAIRLINE` 与 `ui/main.gd::GOLD`、`CYAN`、`RED` 只读默认表，不随角色切换；
  `ui/` 下的读取全部已迁到令牌；`ui/main.gd` 的三个别名只剩 `tests/` 里 `ui.GOLD`、`ui.CYAN`、`ui.RED` 的读者，`tests/architecture_cases.gd::PALETTE_ALIAS` 列出全部别名名，`ui/visual_theme.gd` 整个文件不做别名扫描，其余 `ui/` 文件出现一处即判红（`ui/main.gd` 的别名定义行除外）。
- 魔力显示读规则色 `resource.mana`，不读界面令牌 `accent.*`：`ui/main.gd` 资源栏的 `MainMana` 条与标题、人像下的 `HeroMana` 条，动态魔瓶的液面（`ui/battle/mana_bottle.gd::layers`；瓶身与瓶旁的数字是正文色），没有战斗场景的页面上 `ui/mana_flask.gd::build` 的 `FlaskManaValue`（商店里不建：魔瓶收进付款胶囊，余额只印在 `ShopPayment_flask` 的按钮文字上），以及 `ui/shop_screen.gd` 以魔力计价的价格（`ui/shop_screen.gd::_price_tag` 的卡牌、道具与遗物价，`ui/shop_screen.gd::services` 的删牌说明与逐张价格）；卡牌、道具与遗物价只在 `ui/shop_screen.gd::_price_tag` 一处取色，经 `ui/shop_screen.gd::_price_colour`：售罄读 `text.muted`、不可支付读 `state.danger`、可支付读 `resource.mana`；按钮文字里连写的价格沿用按钮文字色。
- 临时魔力在魔瓶与资源条上读规则色 `resource.mana_temporary`；瓶体读 `mana_bottle.*`（瓶塞、玻璃、描边、两色交界、反光与气泡）。
- 待迁表 `tests/architecture_cases.gd::PALETTE_PENDING_LITERALS`、`tests/architecture_cases.gd::PALETTE_PENDING_ALIASES` 及其冻结文件集 `tests/architecture_cases.gd::PALETTE_PENDING_LITERAL_FILES`、`tests/architecture_cases.gd::PALETTE_PENDING_ALIAS_FILES` 均为空：任何文件入表即判红。
- 写入面：当前表 `ui/visual_theme.gd::_active` 只由 `ui/visual_theme.gd::use_palette` 写入；
  `use_palette` 的唯一调用方是 `ui/main.gd::_apply_character_palette`（相位切换与家园选角时调用；角色不变时只做一次比较，合并表不变时不重建主题与页面）。
- 按需读色：换表只在新开局、读档、重新开始与家园选角发生，属相位切换，随之全量 `render` 新建的节点直接按新表构建。
  跨换表存活的节点不另建广播，也不由 `_apply_character_palette` 逐个通知，而是在已有更新点经 `ui/visual_theme.gd::changed_colours` 比对自己上次写入的颜色，不变不写：
  `ui/first_turn_presenter.gd::sync`（令牌表 `ui/first_turn_presenter.gd::PAINT_TOKENS`）、`ui/battle_feed.gd::sync`（入口按钮，令牌表 `ui/battle_feed.gd::ENTRY_TOKENS`，颜色变化时经 `ui/main.gd::_button` 重建并保留文本与禁用态）、`ui/shell/body_sidebar.gd::configure`（令牌表 `ui/shell/body_sidebar.gd::PAINT_TOKENS`）、`ui/dungeon_backdrop.gd` 的 `rest` 属性 setter（由 `ui/main.gd::render` 写入，令牌表 `ui/dungeon_backdrop.gd::PAINT_TOKENS`，颜色变化时重绘）。
  令牌表须列出节点直接读与经辅助函数（`ui/main.gd::_button`、`ui/visual_theme.gd::style_button`、表面样式函数）间接读到的全部令牌；新增间接读取同批加进表。新增跨换表存活且取色的节点，同批走同一做法并纳入下面的判据。

判据：
- `tests/architecture_cases.gd::palette_tokens_only`：`ui/` 颜色字面量只在 `DEFAULT_PALETTE` 与多行 `PALETTES` 表内（单行 `PALETTES` 声明照常扫描）、两名角色各有覆盖表且只写与默认表不同的令牌、别名不被读取、令牌全部登记、`TOKENS` 与默认表键一致、`use_palette` 单一调用方、待迁表与冻结文件集为空；上面列出的每种字面量写法与每个别名名各有一条注入探针。
- `tests/display_ui_cases.gd::palette_single_switch`：每次相位切换在角色改变时恰好换表一次、角色不变时不换；两名角色互换时重建主题，合并表相同时不重建主题与页面；未知角色回落默认表；主页切换角色即按所选角色的表预览，从磁盘继续小魔女存档按小魔女的表构建页面。
- `tests/display_ui_cases.gd::palette_override_reaches_built_colours`：换表后新建部件读新表；对默认表的每个令牌，先回到本局角色的表刷新一次，再单独注入该令牌，三个存活节点经真实更新点刷新后须与同表新建的同类节点逐项相等。
- `tests/display_ui_cases.gd::palette_override_repaints_surviving_backdrop`：改 `PAINT_TOKENS` 中的令牌时背景重绘为新色，改表外令牌或表不变时不重绘，还原后重绘回默认色。
- `tests/display_ui_cases.gd::palette_contrast_floors`：两名角色的合并表按 `ui/visual_theme.gd::PALETTES` 现算，满足对比度下限（文字 4.5、非文字 3.0，含条上数字 `text.body` 对其描边 `resource_bar.number_shadow`）；战斗页与地图页上魔力、快感、捕缚、敌人耐久四种条的数字保持 `text.body`，带 `resource_bar.number_shadow` 的整圈描边，字形加粗（`ui/main.gd::_outline_bar_number`，四种条共用一个只建一次的 `FontVariation`），不带单侧投影；从渲染像素读（`tests/display_ui_cases.gd::bar_number_digits`，1280×720 与 1920×1080），填充色上的每个数字笔画最亮处达到 `text.body` 相对亮度的 0.9，四周有对填充对比度不低于 3.0 的完整暗边；靶环与引线落在立绘上的组合不入下限：只改颜色无解，待靶环描边的改法裁定。
- `tests/display_ui_cases.gd::mana_reads_resource_colour`：两名角色下魔力条、标题与魔瓶液面的实际着色等于 `resource.mana`，不等于 `accent.focus`；商店里可支付的卡牌、道具、遗物价格与删牌说明、逐张价格读 `resource.mana`，售罄的道具与卡牌读 `text.muted`，不可支付的遗物与卡牌读 `state.danger`。
- 套件入口复位：`tests/ui_smoke.gd::module_checks` 在每个 UI 套件开始时把当前表复位为默认表并断言每个令牌取值等于 `DEFAULT_PALETTE`，改写当前表的用例中途出脚本错误时，覆盖表不会带进下一个套件。

## 允许的依赖边

新增只限下列，其余沿用现状：

| 从 | 到 | 说明 |
| --- | --- | --- |
| `ui/main.gd` | `ui/battle/battle_metrics.gd` | 区划缓存的唯一读写者 |
| `ui/main.gd` | `ui/battle/body_overlay.gd`、`ui/battle/action_tree.gd`、`ui/battle/action_icons.gd`、`ui/battle/hand_fan.gd` | 节构建器调用呈现者；图标控件由 `ui/main.gd` 直接取自 `ui/battle/action_icons.gd::icon` |
| `ui/battle/action_tree.gd` | `ui/battle/radial_layout.gd` | 各节点中心与连线、圆面占比与名字条；不另算几何 |
| `ui/battle/action_tree.gd` | `ui/battle/action_icons.gd` | 类与叶的图标、锁形标 |
| `ui/battle/action_tree.gd` | `ui/battle/detail_hint.gd` | 圆钮与类以 `nav`、叶以 `action`、不可用的「解下」以 `info` 挂详情 |
| `ui/battle/action_tree.gd` | `ui/drop_target.gd` | 圆钮控件沿用 `ui/drop_target.gd` 的拖放载荷与拖动预览，不另写一套拖动 |
| `ui/battle/action_tree.gd` | `ui/visual_theme.gd` | 配色与名称缩字 |
| `ui/battle/action_tree.gd` | `ui/battle/battle_motion.gd` | 展开、换类与收起的时长、先后与缓动，落地后的浮动与放大 |
| `ui/battle/action_tree.gd` | `ui/battle/motion_trail.gd` | 移动中节点的残影 |
| `ui/mana_flask.gd` | `ui/battle/mana_bottle.gd` | 战斗场景的动态魔瓶与瓶旁的圆键 |
| `ui/mana_flask.gd` | `ui/battle/detail_hint.gd` | 瓶身以 `info`、「＋」「－」以 `action` 挂详情 |
| `ui/battle/mana_bottle.gd` | `ui/visual_theme.gd` | 配色 |
| `ui/battle/motion_trail.gd` | `ui/battle/battle_motion.gd` | 残影的延迟、不透明度、拉长与缓动 |
| `ui/battle/body_overlay.gd` | `ui/visual_theme.gd` | 配色；行与查询由 `ui/main.gd` 交入 |
| `ui/battle/body_overlay.gd` | `ui/battle/detail_hint.gd` | 部位按钮经 `ui/battle/detail_hint.gd::attach` 以 `target` 类挂详情 |
| `ui/battle/restraint_picker.gd` | `ui/battle/body_overlay.gd` | 区页签外观经 `ui/battle/body_overlay.gd::style_region_tab`，与身体详情层同一做法 |
| `ui/battle/restraint_picker.gd` | `ui/battle/battle_motion.gd` | 入场、滑出、收回与离场的数值和缓动 |
| `ui/enemy_feedback.gd` | `ui/battle/battle_motion.gd` | 敌方行动的距离、振幅、次数、时长与描边宽度，并以标准步长给拘束变化演出计时；档位随步骤由 `ui/combat_feedback.gd::steps` 交入，是否减弱动效只读 host 的显示设置 |
| `ui/combat_feedback.gd` | `ui/battle/restraint_changes.gd` | `ui/combat_feedback.gd::play` 每次提交比较一次，结果交给 `ui/enemy_feedback.gd` |
| `ui/main.gd` | `ui/battle/restraint_changes.gd` | 取一页画哪些框（`ui/battle/restraint_changes.gd::on_show`）与框的变化种类（`ui/battle/restraint_changes.gd::told`），不再比较 |
| `ui/battle/restraint_picker.gd` | `ui/battle/restraint_changes.gd` | 演出的框变化种类（`ui/battle/restraint_changes.gd::told`）与叠加的名字（`ui/battle/restraint_changes.gd::called`） |
| `ui/battle/restraint_changes.gd` | `ui/target_queries.gd` | 装备条目与连接件的框 id；只读交入的 View |
| `ui/battle/restraint_picker.gd` | `ui/battle/restraint_detail.gd` | 只查看时固定的详情卡 |
| `ui/main.gd` | `ui/battle/restraint_summary.gd` | `ui/main.gd::_body_overlay_sync` 为只查看的来源建总览牌 |
| `ui/battle/restraint_detail.gd`、`ui/battle/restraint_summary.gd` | `ui/visual_theme.gd` | 配色与键文字缩字；其余部件（文字、按钮、锁形标、详情挂接）经交入的 host 取 |
| `ui/card_face.gd` | `ui/battle/battle_motion.gd` | 手牌悬停的时长；是否减弱动效只读 host 的显示设置 |
| `ui/card_reveal.gd` | `ui/battle/battle_motion.gd` | 得牌展示的淡入时长；是否减弱动效只读 host 的显示设置 |
| `ui/card_reveal.gd` | `ui/card_face.gd`、`ui/visual_theme.gd` | 牌面尺寸（`ui/card_face.gd::dimensions`）与配色；牌面本身由 `ui/main.gd::_display_card` 建 |
| `ui/card_reveal.gd` | `ui/first_turn_presenter.gd` | 经 host 的 `ui/main.gd::takeover_presenter` 只读 `busy`：接管演出放完最后结果才弹出 |
| `ui/main.gd`、`ui/departure_screen.gd` | `ui/card_reveal.gd` | 前者登记抽屉、分发并在 `ui/main.gd::_process` 弹出；后者只用共享排法 `ui/card_reveal.gd::row` |
| `ui/main.gd` | `ui/battle/callout_layout.gd` | `ui/main.gd::_position_term` 为带 `place` 的详情条目经 `ui/battle/callout_layout.gd::detail_place` 选位 |
| `ui/main.gd` | `ui/battle/detail_hint.gd` | `ui/main.gd::_status_control`、`ui/main.gd::_relic_row`、`ui/main.gd::_sync_enemy_intent_icons`、`ui/main.gd::_build_energy_and_piles`（能量以 `info`、两个牌堆以 `nav`）、`ui/main.gd::_body_overlay_sync`（徒手来源的「解下」图标）经 `ui/battle/detail_hint.gd::attach` 挂详情 |
| `ui/touch_input.gd` | `ui/battle/detail_hint.gd` | 读类别（`ui/battle/detail_hint.gd::kind`）与条目（`ui/battle/detail_hint.gd::entry`） |
| `ui/key_bindings.gd` | `ui/visual_theme.gd` | 键位页「清除」按钮读 `ui/visual_theme.gd::color` |
| `ui/key_bindings.gd` | `data/basic_attacks.gd` | 叶条目显示名由 `data/basic_attacks.gd::TYPES` 派生（只读常量） |
| `ui/keyboard_input.gd` | `ui/key_bindings.gd::PAGE_TYPES` | `ui/keyboard_input.gd::refresh_hints` 读页键 → 基本攻击类型 |
| `ui/battle/action_icons.gd` | `assets/ui/icons/*.png` | 声明表纹理＋缺图回落程序绘制：`TEXTURES` 是 kind → 图标的唯一来源，只在 `kind` 变化时加载；无表项或加载失败的 kind 回落程序绘制 |
| `ui/main.gd` | `ui/card_energy_text.gd` | `ui/main.gd::_term_body` 经 `ui/card_energy_text.gd::font_for` 取带能量图标的正文字体 |

上表以外的新增边（例如提案第 8 节为 `ui/battle/body_overlay.gd` 预留的查询边）落地时同批写进上表。

## 禁止的边

- `ui/battle/*` → `core/*`、`data/*`（不 preload）。
- `ui/battle/*` → `ui/command_router.gd`（提交只经 `ui/main.gd` 交来的回调）。
- `ui/battle/battle_metrics.gd` 与 `ui/battle/hand_fan.gd` → 任何控件或 View（纯函数）。
- `ui/battle/battle_motion.gd` → 任何文件、控件或 View（纯数值表，只被引用）。
- `ui/battle/radial_layout.gd` → 任何文件、控件或 View（纯函数；几何与叶键全部由参数交入）。
- `ui/battle/radial_layout.gd`、`ui/battle/battle_motion.gd`、`ui/battle/motion_trail.gd`、`ui/battle/detail_hint.gd`、`ui/battle/action_icons.gd`、`ui/drop_target.gd` → `ui/battle/action_tree.gd`。
- `ui/battle/mana_bottle.gd` → `ui/visual_theme.gd` 以外的任何文件；它不读 View 与事实行，不提交。
- `ui/battle/restraint_changes.gd` → `ui/target_queries.gd` 以外的任何文件；它不读日志、句子与事实行，也不认识节点。
- `ui/battle/motion_trail.gd` → `ui/battle/battle_motion.gd` 以外的任何文件；它也没有控件、计时器与 Tween。
- `ui/battle/action_tree.gd` → `ui/main.gd`、`ui/target_queries.gd`、`ui/key_bindings.gd`、`ui/keyboard_input.gd`、`ui/touch_input.gd`，也不读 `candidate_buttons`（行、键、查询与回调都由 `ui/main.gd` 交入）。
- `ui/enemy_feedback.gd` → `ui/impact_feedback.gd` 的 preload 或自建的振动：振动只经 `ui/main.gd::_impact_feedback`，还原只经 `ui/impact_feedback.gd::settle`；也不移动敌人的意图、生命与状态。
- `ui/impact_feedback.gd` → 日志；`ui/combat_feedback.gd` 的命中与归档判断 → 日志的句子。
- 任何文件读 `game.state`。
- `ui/battle/detail_hint.gd` → `ui/target_queries.gd`、`ui/key_bindings.gd`（不引用）。
- `ui/battle/detail_hint.gd` → `ui/main.gd`（不 preload；只调用祖先节点的 `_show_term`／`_hide_term`）。
- `ui/battle/detail_hint.gd`、`ui/battle/action_tree.gd` 与 `tests/architecture_cases.gd::DETAIL_HINT_FUNCTIONS` 列出的 `ui/main.gd` 函数不赋值 `tooltip_text`；其余控件仍用 `tooltip_text`，迁到 `attach` 时同批加入该表。

判据：`tests/architecture_cases.gd::slice_dependency_directions`（`ui/battle/` 不引用 core、data、路由与 `game.state`；`ui/battle/battle_metrics.gd`、`ui/battle/battle_motion.gd` 与 `ui/battle/radial_layout.gd` 无控件、View、场景树、显示服务器与 preload；`ui/battle/action_tree.gd` 与 `ui/battle/mana_bottle.gd` 的上述禁止边；`ui/battle/detail_hint.gd` 不引用 `ui/target_queries.gd`、`ui/key_bindings.gd`；敌方行动只经一处振动、只按字段判命中；`tooltip_text` 赋值经 `tests/architecture_cases.gd::tooltip_assignments` 扫描）；`tests/architecture_cases.gd::motion_trail_has_no_clock`（`ui/battle/motion_trail.gd` 的上述禁止边，以及没有控件、计时器与 Tween）。
`tests/architecture_cases.gd::restraint_changes_compared_once`：`ui/battle/restraint_changes.gd` 的上述禁止边，以及每次提交只比较一次。
`ui/battle/detail_hint.gd` 不 preload `ui/main.gd` 一条没有机械判据，靠人审。

## 写入面

详情层模式、页签、行动轮盘的开合与类、徒手来源只由 `ui/main.gd` 的对应字段持有，各有唯一写入函数：
- 行动轮盘开合：字段 `ui/main.gd::action_menu_open`，只经 `ui/main.gd::_set_action_menu` 写入；唯一例外是重开局复位 `ui/main.gd::_reset_interface` 直接清零（复位时不重建行动区）。判据：`tests/architecture_cases.gd::action_menu_open_single_writer`。
  能建轮盘的相位只由 `ui/main.gd::_action_rail_phase` 判定，`ui/main.gd::_build_action_rail`、`ui/main.gd::_open_restraint_pick` 与 `ui/keyboard_input.gd::can_arm` 共用它。
- 轮盘展开的类与记住的类：字段 `ui/main.gd::action_tree_category`、`ui/main.gd::action_tree_remembered`，只经 `ui/main.gd::_set_action_tree_category` 成对写入（复位也经它）：`_set_action_menu` 打开时读记忆、收起时只清展开；`ui/main.gd::_press_action_category` 改记忆；`ui/main.gd::render` 在相位改变时清空两者。判据：`tests/architecture_cases.gd::action_tree_memory_single_writer`。
- 徒手来源：字段 `ui/main.gd::manual_pick_version`（打开时的视图版本，-1 为无），只经 `ui/main.gd::_set_manual_pick_version` 写入：`ui/main.gd::_open_restraint_pick` 写，`ui/main.gd::_close_body_overlay`、落地的提交、`ui/main.gd::_expire_manual_pick` 与复位清。判据：`tests/architecture_cases.gd::manual_pick_single_writer`。
- 界面自写的显示原因只有两处，都不产出可用性判定：`ui/main.gd::_action_tree_spec` 说明身上没有束具时「解下」为何灰着，`ui/main.gd::_manual_refusals` 给徒手与主动查看时没有行的件套用规则层现成的 `no_route` 句子。判据：`tests/architecture_cases.gd::single_eligibility_implementation`。
- 主动查看时固定的详情卡：字段 `ui/main.gd::restraint_pinned`（框 id，空为无），只经 `ui/main.gd::_set_restraint_pinned` 写入：选择界面的 `pin_changed`、`ui/main.gd::_open_body_overlay` 打开时清空，以及 `ui/main.gd::_body_overlay_sync` 在来源不再是只查看时清空。判据：`tests/architecture_cases.gd::pinned_card_single_writer`。
- 正在演出的拘束变化：字段 `ui/main.gd::restraint_show`（空为没有），只经 `ui/main.gd::_set_restraint_show` 写入，调用方只有 `ui/enemy_feedback.gd`；同一次调用里停住或放开即时记录与台词的时间，并同步脱缚选择界面。判据：`tests/architecture_cases.gd::restraint_show_single_writer`。
- 攻击形态：字段 `ui/main.gd::attack_forms`（攻击类型 → 当前显示并提交的形态，显示态），只经 `ui/main.gd::_set_attack_form` 写入：`ui/main.gd::_press_action_leaf` 按下的叶、`ui/main.gd::_build_action_rail` 的姿势回落、`ui/main.gd::_submit` 的魔女释放成功复位、`ui/first_turn_presenter.gd::_step`；唯一例外是重开局复位 `ui/main.gd::_reset_interface` 清空整表（判据：`tests/architecture_cases.gd::attack_forms_single_writer`）。
- 拖牌落点：身体目标牌由战斗区空白处接收器 `BodyCardPlayArea`（`ui/drag_targets.gd::play_area`）接住，松手经 `ui/main.gd::_activate_card`；己方人像接收器 `HeroDropTarget`（`ui/main.gd::_battle_scene`）对牌不另设判定；自身目标与无目标牌由 `CardCastZone` 接住并提交该行。
  人像与敌人接收器对自己没有目标行的拖动（人像：`ui/main.gd::_hero_owns_drag` 为假，即姿势与火球以外的拖动——牌与挂钩；敌人：该敌人上无目标行）不另行分派，只经 `ui/drag_targets.gd::stage_receiver`／`ui/drag_targets.gd::release_on_stage` 交给本次拖动由 `ui/drag_targets.gd::begin` 放置的战斗区接收器，回调与松在空白处同一个；人像接收器矩形（也是高亮框）为 `HERO_STAGE_RECT.grow_individual(-38,24,-38,12)`。
  人像的生效范围高亮与落点不同源（人的裁定，2026-12-17）：只由 `ui/drag_targets.gd::begin` 依 `ui/drag_targets.gd::acts_on_hero` 写入（`ui/drag_targets.gd::highlight`），姿势、「使用挂钩」与火球的拖动也经 `begin`；还原只经 `ui/drag_targets.gd::clear`。
- 身体入口打开的层：打开经 `ui/main.gd::_open_body_overlay`（主动查看，以及选牌时换区）、`ui/main.gd::_activate_card`（选牌）与 `ui/main.gd::_open_player_pick`（选部位，挂钩的单击与拖放共用）；拖动不打开它，
  用户收起（Esc／返回键、`ui/keyboard_input.gd::cancel`、打开抽屉、「关闭」与「取消」按钮）只经 `ui/main.gd::_close_body_overlay`，同时清已选牌与候选；
  选牌、选行动、选敌、键盘导航、商店侧栏与复位等迁移在各自的状态切换里直接清 `ui/main.gd::show_body`，不经它；
  主动查看的框只固定或收起详情卡，不写检视部位；选牌模式与选部位模式的部位按钮只经 `ui/main.gd::_pick_player_part` 选位（一行可用即提交，多行列出点击使用格，无可用行只显示详情；部位的行只取 `ui/main.gd::_part_rows`，详情栏经 `ui/main.gd::_body_card_actions` 转调它；单落点判定另走 `ui/main.gd::_single_body_card_action`）；选牌模式只经 `ui/main.gd::_activate_card` 进入；显示同步只经 `ui/main.gd::_body_overlay_sync`。
- Esc 与安卓返回键只经 `ui/main.gd::_dismiss_top_layer`（调用方 `ui/keyboard_input.gd::cancel`、`ui/main.gd::_notification`），
  每次只收起最上层：抽屉／模态 → 固定的详情卡（`ui/main.gd::_unpin_restraint`） → 部位层或脱缚选择界面 → 停放的火球 → 轮盘展开的叶 → 轮盘；都没有时走原回退。停放火球时右键或点空白（`ui/keyboard_input.gd::_input`）同样经 `ui/keyboard_input.gd::cancel` 走此入口。
区划缓存只在 `ui/main.gd::_ready` 与视口 `size_changed` 回调写入（见「区划」）。
- 触屏选中项：`ui/touch_input.gd::armed` 与 `ui/touch_input.gd::armed_context` 只经 `ui/touch_input.gd::arm`／`ui/touch_input.gd::disarm` 写入，变化时由它们发出 `ui/touch_input.gd::selection_changed`；是显示态，不进 GameState、存档与快照。轮盘与触屏桥互不引用：`ui/main.gd::_repick_action_tree` 收到信号后调 `ui/battle/action_tree.gd::repick`，轮盘再经交入的 `picked` 询问。
- 待展示的牌：字段 `ui/main.gd::card_notices`，只由 `ui/main.gd::_submit` 追加，只由 `ui/main.gd::_close_drawers`（展示正开着时）、`ui/main.gd::_return_home` 与 `ui/main.gd::_reset_interface` 清空；`ui/card_reveal.gd` 只读。
- 触屏详情放行：`ui/main.gd::_show_term` 的触屏放行只经 `ui/touch_input.gd::allows_detail`。
- 过渡：尚未调用 `attach` 的战斗动作按节点名兜底分类（`ui/touch_input.gd::ACTION_NODES`、`ui/touch_input.gd::CONFIRM_NODES`）；这些控件重建时删除兜底表。
- 「默认展开行动」：`ui/main.gd::_options_drawer` 读写 `ui/display_settings.gd::action_tree_both_rings`，写后经 `ui/display_settings.gd::save` 落盘。
- 「拘束变化演出」：`ui/main.gd::_options_drawer` 读写 `ui/display_settings.gd::restraint_change_show`，同样经 `ui/display_settings.gd::save` 落盘；读者只有 `ui/combat_feedback.gd::play`。

## 键位表公开接口

`ui/key_bindings.gd` 的公开符号：`ui/key_bindings.gd::ACTIONS`、`ui/key_bindings.gd::LEAVES`（叶条目与叶节点的唯一对应表）、`ui/key_bindings.gd::PAGE_TYPES`、`ui/key_bindings.gd::CATEGORIES`、`ui/key_bindings.gd::VERSION`、`ui/key_bindings.gd::pinned_category`、`ui/key_bindings.gd::assign`、`ui/key_bindings.gd::clear`、`ui/key_bindings.gd::is_leaf`、`ui/key_bindings.gd::match_key`、`ui/key_bindings.gd::caption`、`ui/key_bindings.gd::import_from`、`ui/key_bindings.gd::save`。
`ui/key_bindings.gd::match_key` 跳过叶条目；页键返回默认页的基本攻击类型名，由 `ui/keyboard_input.gd::handle` 沿原分支执行。
叶条目显示名写在 `ui/key_bindings.gd::ACTIONS`：`data/basic_attacks.gd::TYPES` 已声明的名字由其派生；数据里没有声明的局部名（与 `core/game.gd::kick_profile`、`core/witch_character.gd::attack_offer_fact` 中的局部名对应）在 `ui/key_bindings.gd::ACTIONS` 中手工跟随，无机械判据，靠人审。
