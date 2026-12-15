# 输入与键位

本文件是电脑版键位、键盘导航范围与触屏输入的现行说明。玩家面同表见 `release/基础操作教学.txt`（该文件的去重由另一批负责，本文件不改它）。

代码真源：`spire-godot/ui/key_bindings.gd`（本地配置与键位页）、`spire-godot/ui/keyboard_input.gd`（UI选择）、`spire-godot/ui/touch_input.gd`（触屏手势）、`spire-godot/ui/drag_targets.gd` 与 `spire-godot/ui/target_queries.gd`（目标事实与高亮）；提交经 `spire-godot/ui/command_router.gd` 收口。

## 1. 设置页与保存

- 设置分为“显示”和“键位”两个页面。键位页支持修改按键、组合键、冲突提示、恢复默认，以及可选的“长按 0.5 秒结束回合”。
- Esc 固定用于取消和返回；改键时按 Esc 只取消当前改键。
- 键位保存到独立的 `user://key-bindings.cfg`，不写入游戏存档；显示与画风偏好另存 `display-settings.cfg`。
- 显示页的“默认展开行动”（`display-settings.cfg` 的 `[display] action_tree_both_rings`，布尔，默认关，非布尔读回关）与“减弱动效”（键名仍是 `reduced_card_motion`）并列，安卓同样显示；唯一写入是 `spire-godot/ui/display_settings.gd::save`。

### 1.1 键位表（`spire-godot/ui/key_bindings.gd::ACTIONS`）

- 四个页键 `page_1`…`page_4`（键位页“行动 1”…“行动 4”）默认 Z、X、V、F，不允许未绑定；默认页依次是肘击、腿部动作、近身短打、火球术（`spire-godot/ui/key_bindings.gd::PAGE_TYPES`），行为见第 2 节。
- 每片行动叶有自己的 `leaf_*` 条目，叶条目与叶节点的对应只写在 `spire-godot/ui/key_bindings.gd::LEAVES`。默认值：

| 条目 | 默认 |
| --- | --- |
| `leaf_strike_0`、`leaf_kick_0`、`leaf_heavy_0`、`leaf_fireball_0`（默认页已覆盖）、`leaf_kick_4`…`leaf_kick_7` | 未绑定 |
| `leaf_strike_1`、`leaf_heavy_1` | Ctrl+Z、Ctrl+V |
| `leaf_kick_1`…`leaf_kick_3` | Ctrl+X、Ctrl+Shift+X、Ctrl+Alt+X |
| `leaf_witch_<部位>_0`、`leaf_witch_<部位>_1`（hand、mouth、legs、mind） | Ctrl+1…Ctrl+4、Ctrl+Shift+1…Ctrl+Shift+4 |
| `leaf_release_region_head`、`_upper`、`_intimate`、`_lower` | Ctrl+Alt+1…Ctrl+Alt+4 |
| `leaf_posture_stand`、`leaf_posture_sit`、`leaf_posture_lie`、`leaf_posture_stand_wall` | Ctrl+↑、Ctrl+←、Ctrl+↓、Ctrl+Shift+↑ |
| `leaf_wall_toward`、`leaf_deep_breath` | Ctrl+W、Ctrl+Q |

- 叶键目前只建表与改键，按下不触发行动（`spire-godot/ui/key_bindings.gd::match_key` 跳过 `leaf_*`）。
- 冲突：全表唯一，Esc 不可绑定，冲突时报「%s已用于「%s」。」并拒绝（`spire-godot/ui/key_bindings.gd::assign`）。只有 `leaf_*` 可以未绑定（键码 0），键位页给它们“清除绑定”按钮（`spire-godot/ui/key_bindings.gd::clear`）。
- “恢复默认键位”恢复全部条目，并把钉住的类 `pinned_category` 清为空（默认页）。
- 文件格式：`[keyboard]` 节的 `bindings`（条目 → 键码数组）、`hold_end`、`pinned_category`（`attack`／`cast`／`release`／`self`／空）与 `version`（2），唯一写入 `spire-godot/ui/key_bindings.gd::save`。
- 读取（唯一读取函数 `spire-godot/ui/key_bindings.gd::_read_bindings`，启动与旧目录导入共用）：
  1. 无 `version` 视为 1：先执行旧的 heavy／kick 对调，再把 `strike`、`kick`、`heavy`、`fireball` 改名为 `page_1`、`page_2`、`page_3`、`page_4`，键码原样保留；启动时读到版本 1 即按版本 2 写回。
  2. 文件里的条目逐项校验；缺失的条目取默认，默认键已被文件占用时该叶条目记为未绑定，玩家的键不变（非叶条目无法未绑定时整表不取）。
  3. 以下任一情况整表丢弃，`pinned_category` 一并保持为空：`version` 不是整数或不在 {1, 2}；无 `version` 的文件已含 `page_*` 条目；任一非法条目（未知条目、槽数不符、非整数、负数、非叶条目为 0、Esc、重复）。叶条目为 0 表示未绑定，是合法值。`pinned_category` 不在四个类键内时读为空。
- Android 继续使用触屏操作，键盘规则不适用。

## 2. 默认按键

| 默认按键 | 操作 |
| --- | --- |
| 1—9、0 | 选择从左到右第1—10张手牌，不立即使用 |
| R | 翻转选中牌／切换选中基础动作；无选择时操作鼠标悬停的卡牌、基础动作或蓄力图标 |
| Space、Enter | 使用选中牌／动作，对当前选定目标结算 |
| Tab、Shift+Tab | 循环选择当前牌／动作的合法目标 |
| E | 结束回合；默认点按，可开启长按 |
| Z、X、V、F | 页键 `page_1`…`page_4`：默认页选择肘击、腿部动作、近身短打、火球术，再确认或点击目标；行动菜单收起时先展开（挣脱页展开时选区域）。行动菜单本身暂无独立快捷键 |
| A、D、C、P | 抽牌堆、弃牌堆、完整卡组、能力区；同键关闭 |
| I、B、S、M、L | 道具、身体与拘束具、状态、地图、行动日志 |
| Esc | 优先取消选择；再每次只收起最上层：抽屉／窗口 → 身体详情层 → 展开的行动菜单；都没有时打开菜单 |

## 3. 键盘导航规则

- 数字选牌会显示该牌当前效果，合法目标在原区域高亮；目标条可点击确认，箭头与 Tab 用于切换，敌人目标可直接鼠标点击。
- 手牌和常用按钮显示实际绑定按键；输入框保留正常文字输入。
- 弹窗中的键盘确认和焦点移动限制在当前窗口，不触发背景行动；键盘重复事件不连发；丢失焦点会取消结束回合长按。
- 视图版本改变、重开和加载会清除待确认动作。鼠标选择部位后按确认使用最新选中的候选，不另选其他目标。
- Esc 与 Android 系统返回键共用同一收起入口 `spire-godot/ui/main.gd::_dismiss_top_layer`，层序相同；收起不提交行动、不改游戏状态。
- 挣脱页点选区域后再点一张以身体或装备为目标的牌，仍对该区域直接用牌（详情层同时以浏览模式打开，只用于查看）。
- 没有键盘专属规则或存档字段：合法目标、高亮与恢复共用 `DragTargets` 与 `TargetQueries` 中的显示事实，支付和规则结果仍由 `main._submit` 完成，右键切换复用原 CardFace 与控件回调。
- 基础动作栏及其切换列表只显示当前姿势允许的形态：连续踢在坐姿出现，横扫在站姿出现；无视姿势的效果沿用规则判定。姿势改变后，已不适用的选中形态回到该类首个可显示形态；能量、次数、冷却和拘束等其他限制仍显示禁用原因。

## 4. 弹窗与奖励界面的焦点范围

- 统一奖励列表、选牌页与 Boss 遗物页共用当前弹窗键盘范围：Tab／Shift+Tab 循环选项，Enter／空格操作选中的原按钮，R 翻转鼠标悬停的奖励卡牌；Esc 先返回奖励列表，不自动领取或跳过。抽屉打开后其键盘范围优先于背后的奖励页。
- 商店付款演出显示时，键盘焦点限制在该演出内：Tab 选择按钮，Enter 或空格沿原控件确认；Esc 和其他快捷键不会打开背后的页面，确认只关闭表现、不重复付款。
- 付款弹窗范围由 `main.modal_region` 共用识别；Android 系统返回键调用该弹窗原确认按钮，优先关闭演出，不打开背后菜单，也不重复付款。

## 5. 卡牌触屏与表现

- 轻点卡面描述区可原地阅读长说明，再点该区或点到别处收起。展开的描述区内，上下滑动滚动文字。点按描述区只用于阅读。
- 从其余卡面区域或尚未展开的描述区向下滑动并松手，翻动按下时的那张牌。先确认下滑方向，再达到42个界面逻辑像素的距离才触发。短滑、系统取消、视图版本改变或单面牌不翻面，也不转成点击出牌。上滑及其他拖牌仍走原生拖放。
- 手指移动不超过轻点容差时按轻点处理，超过才开始拖动或滚动。轻点容差为 8 dp 换算的界面逻辑像素（`8 × dpi ÷ 160 ÷ 画布缩放`），下限 12；屏幕密度不可用时取 12。容差由 `spire-godot/ui/touch_input.gd` 的 `tap_slop` 计算，视口尺寸变化时重算，不在每个触摸事件里查询密度。
- 长按0.4秒查看说明：卡牌显示当前面说明，不翻面；基础动作切换、蓄力图标等非卡牌长按用同一时长。键位页“长按结束回合”不在此列。滚动抽屉里的非卡牌拖放动作仍可拖向目标。
- 轻点按控件分三类处理（分类只在 `spire-godot/ui/touch_input.gd::kind_of`；控件经 `spire-godot/ui/battle/detail_hint.gd::attach` 写元数据 `detail_kind`）：
  - 信息件（意图、遗物等）：轻点显示详情并固定，点别处收起。
  - 导航件（状态图标、道具图标等未列为操作件的控件）：轻点即执行，与桌面单击相同。
  - 操作件（手牌、结束回合、投降）：首次轻点显示详情并选中，不执行；再点同一项才执行一次（等同桌面单击）并收起详情、清空选中。两次轻点之间不计时。长按操作件同样只显示并选中。投降仍是两次确认：首次轻点选中，第二次得到确认文案，第三次提交。
  - 选中项（`spire-godot/ui/touch_input.gd::armed`，只经 `arm`／`disarm` 写入）是显示态，不进游戏状态与存档。以下情况立即清空选中：轻点其它控件或空白、开始拖动或下滑、按 Esc、按安卓返回键。另外，下一次按下时若视图版本、抽屉、行动菜单、已选手牌、选目标或详情层的状态与选中时不同，也清空选中。
  - 拖牌经过信息件不显示详情。
- 鼠标右键、键盘翻面与触屏下滑复用同一翻面回调。逻辑牌面立即更新，旧面收窄、新面展开只作视觉过渡；动画不提交行动、不改费用或随机。
- 手牌按扇形叠放（`spire-godot/ui/battle/hand_fan.gd::slots`，放不下时收窄步距叠放）；悬停（触屏为手指按下）放大到1.35倍并置于手牌与行动面板之上，移出、松手或系统取消即恢复（触屏的松手与取消共用 `spire-godot/ui/touch_input.gd::leave`；首次轻点选中的手牌保持放大，直到下一次按下），保留现有点击使用、键盘确认与快捷解除。拖牌时隐藏原手牌，只显示一张跟随按下位置、适配界面缩放的卡；取消或拒绝后原卡带不可用色调从松手处以0.16秒 ease-out 回到手牌位（开启“减弱动效”时立即复位），提交后沿原归堆流程。可拖的手牌按下即缩到0.96（0.06秒），松手或开始拖动恢复原大小；不可打出的牌按下不缩放。回弹与按下反馈不提交行动、不改游戏状态。瞄准线仅消费原生落点的接受结果。无目标／对自身牌拖到手牌上方的战场松手使用，不显示人物目标框或“使用”按钮；拖回手牌区、侧栏或顶部导航取消。需要具体目标的牌仍使用既有身体、装备、敌人或手牌目标，不把多件拘束具擅自合为一个目标。只以身体／装备／捕缚为目标的牌拖起即打开身体详情层；目标里还有其它对象的牌在立绘坞角标上停留0.35秒才打开，停留不足或移开不打开。
- 操作方法留在教学与键位页，不在每次悬停、拖动时重复翻面／松手／取消说明。费用、概率、词条与失败原因仍按原入口显示。
- 新表现由 `spire-godot/ui/card_interaction.gd` 维护；预览随离开、销毁或提交清除，拖放随结束或视图版本变化清除；不改变手牌顺序。设置中的“减弱动效”独立保存，不写游戏存档。

## 6. 检查入口

键盘规则与窗口用例：`tools/check.ps1 -UIOnly -UISuite keyboard`；显示、普通导航、主页和事件窗口分别复用 display／interface／home／events 分类，触屏复用 touch 分类。默认不截图，键位页代表性截图按 `-Screenshots ui-key-bindings.png` 显式生成。命令细则见 `skills/repo-ops/SKILL.md`。

卡牌表现复用 card_interaction 分类：真实鼠标翻面、触屏上下滑、取消、单面牌、非卡牌抽屉拖放、施放区域、逐击日志、施法失败与只读快照检查；安卓原生输入由桌面触屏事件模拟验证，不能据此宣称真机验收。
