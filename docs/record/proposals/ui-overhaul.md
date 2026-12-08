# 界面优化方案：排布过密、手感、安卓兼容

状态：**未落地**（方案与切片计划，规划者契约；不代表当前界面契约）。
日期：2026-12-09。域：`spire-godot/ui/`、`spire-godot/project.godot` 的显示与输入项、
`spire-godot/export_presets.cfg` 的安卓屏幕项。现行界面契约仍以 `docs/spec/release-interface.md`、
`docs/design/input-controls.md` 为准；切片落地后由实现者在同批改写对应契约段落。

路径约定：不带 `spire-godot/` 前缀的 `ui/`、`tests/`、`tools/` 路径均相对 `spire-godot/`。

## 1. 目标与非目标

目标：

- **过密**：战斗 HUD 与首页在 1280×720 窗口仍可读；常驻文字不低于 13 逻辑像素，
  常用按钮短边不低于 44 逻辑像素；首页控件不越出所在面板。
- **手感**：触屏的轻点、拖动与长按符合手机惯例；拖牌取消或被拒后有回弹；按下手牌有即时反馈。
- **安卓**：横屏可按重力翻转 180°；与桌面共用的显示与输入设置有判据钉住，不被无意改回。

非目标（今晚不做，见第 6、7 节）：

- 不改 `core/`、`content/`、`data/` 的规则语义，不改卡牌、数值与玩法；不新增运行时依赖或插件。
- 不改存档 schema 或设置文件格式；不新增持久化键。
- 不改玩家可见文案的意思（只做换行、排版与按 `docs/guide/action-copy-guide.md` 允许的缩写）。
- 今晚不做手机专用布局（重排布局体系，见 7.1）；不宣称安卓真机验收。

## 2. 现状取证

取证方式：在仓外写只读探针脚本（`--script` 载入 `main.tscn`，使用 `tests/game_fixture.gd`，
`persistence_enabled=false`，独立 APPDATA），分别以窗口 1920×1080、1280×720、2400×1080、1080×2400
和 2400×1080＋`aspect=expand` 对照运行。每种视口截取主页、战斗、卡组、身体区域展开、设置、菜单、
战斗奖励、事件八屏，并枚举可见且启用的 `BaseButton` 与非空 `Label`/`RichTextLabel`。
截图与指标 JSON 是仓外证据，不入库。

几何事实：`project.godot` 为 1600×900、`stretch/mode="canvas_items"`、`aspect="keep"`，
界面几何由各处 `_place(node, Rect2(...))` 以 1600×900 绝对坐标写入。因此五种视口的逻辑指标**逐字节相同**；
差别只在缩放倍数与留边：

| 视口 | 缩放 | 留边 | 11 逻辑像素字号的实际像素 |
| --- | --- | --- | --- |
| 1920×1080 | 1.2 | 无 | 13.2 |
| 1280×720 | 0.8 | 无 | 8.8 |
| 2400×1080（20:9 手机横屏） | 1.2 | 左右各 240 物理像素 | 13.2 |
| 1080×2400（竖屏） | 0.675 | 上下大块空白，画面只占约 25% 高度 | 7.4 |
| 2400×1080＋expand | 1.2 | 逻辑宽 2000，右侧 400 逻辑像素空白（布局不随宽度伸展） | 13.2 |

手机换算（6.5 英寸 2400×1080，约 405 ppi，约 2.53 物理像素每 dp，缩放 1.2）：
1 逻辑像素 ≈ 0.47 dp ≈ 0.075 mm。由此 48 dp ≈ 101 逻辑像素，12 sp ≈ 25 逻辑像素。

探针指标（逻辑像素，战斗页）：启用按钮 36 个，短边 <44 的 19 个、<64 的 26 个；
非空文字中字号 11 的 28 处、13 的 13 处。设置抽屉打开时短边 <44 的按钮 32/50。
代码侧字面量字号：10 出现 1 次，11 出现 7 次，12 出现 18 次（`_label` 调用）。

### 2.1 问题清单

严重度：阻塞＝影响操作或明显错位；重要＝显著影响可读性或手感；次要＝打磨项。
截图文件名前缀即视口（如 `2400x1080-02-battle.png`）。

| # | 类别 | 严重度 | 视口 | 证据 | 问题 |
| --- | --- | --- | --- | --- | --- |
| P1 | 过密 | 阻塞 | 全部 | `*-01-home.png`；`ui/home_screen.gd` | 首页右栏越出面板：面板框 `Rect2(1000,164,425,734)`，角色选择 y=140、精英与存档按钮 y=95 在框上沿之外；底部 `custom`／`masochist`／`custom_hint` 三行 32/32/18 高挤在 805—887，提示文字压在上一行上 |
| P2 | 安卓 | 重要 | 2400×1080 | 换算见上；`ui/visual_theme.gd` 无最小按钮尺寸 | 常用按钮 38—40 逻辑像素高，在手机上约 18—19 dp（约 3 mm），远低于 48 dp |
| P3 | 过密 | 重要 | 1280×720、手机 | `*-02-battle.png`；`main.gd::_attack_tile_labels` | 动作格 60 高却叠三行，第三行为禁用原因（如“当前快感已经降到最低”），字号 11，1280×720 下只有 8.8 像素 |
| P4 | 过密 | 重要 | 全部 | `main.gd::_build_resource_bar`、`_bottom_controls` | 左下魔瓶区“存／取”点阵、存入／取出、能力区、抽牌堆挤在 375×201 内；`FlaskDeposit` 72×36 |
| P5 | 过密 | 次要 | 全部 | `ui/shell/header.gd::configure` | 顶栏 11 项同一行，按钮高 38，快捷键提示字母为 11 号字 |
| P6 | 手感 | 重要 | 手机 | `ui/touch_input.gd::MOVE_THRESHOLD=12.0` | 轻点容差 12 逻辑像素 ≈ 5.7 dp，低于安卓惯用触摸容差 8 dp；手指轻微移动即被当成拖动 |
| P7 | 手感 | 重要 | 全部 | `ui/card_interaction.gd::clear` | 拖牌取消或被拒时原卡瞬间复位，没有回弹过渡 |
| P8 | 手感 | 次要 | 全部 | `ui/card_face.gd::_hover` | 只有悬停上抬（-44，0.13 s），按下没有反馈；触屏没有悬停，按下时无任何视觉回应 |
| P9 | 手感 | 次要 | 手机 | `ui/touch_input.gd::HOLD_SECONDS=0.5` | 长按 0.5 s 才显示说明（含卡面词条），比安卓默认长按 0.4 s 慢 |
| P10 | 安卓 | 重要 | 手机 | `project.godot` `window/handheld/orientation=0` | 锁定单一横向，用户把手机转 180° 后画面倒置无法翻转 |
| P11 | 安卓 | 次要 | 手机 | 全仓未使用 `DisplayServer.screen_get_dpi`／`get_display_safe_area` | 无 DPI 感知；20:9 下 keep 留边（每侧约 15 mm）恰好避开挖孔，16:9 以外的异形屏未核对 |
| P12 | 过密 | 重要 | 1280×720 | `ui/display_settings.gd::RESOLUTIONS` | 允许 1280×720 窗口，全部字号乘 0.8，11 号字只剩 8.8 像素 |
| P13 | 手感 | 次要 | 全部 | `ui/impact_feedback.gd` | 震屏与边框闪烁不读“减弱卡牌动效”；`ui/first_turn_presenter.gd` 无跳过；敌方行动展示速度 `FeedbackSpeed` 不持久化 |
| P14 | 过密 | 次要 | 全部 | `ui/shell/body_sidebar.gd` | 立绘放大按钮 `ExpandPortrait` 34×38；身体栏区域标题超长时降到 11 号字 |
| P15 | 安卓 | 次要 | 1080×2400 | `1080x2400-*.png` | 竖屏不支持（预期行为，横屏锁定）；记录以免误报 |

已确认无需修改：返回键（`main.gd::_notification` 处理 `NOTIFICATION_WM_GO_BACK_REQUEST`，按弹出菜单→模态→选人→抽屉→附魔→奖励的顺序关闭，最后打开菜单）；
单指桥接（`touch_input` 合成鼠标事件，第二指忽略，系统取消走 `cancel()`）；
投降两次确认（`main.gd::_build_resource_bar` 的 `surrender_version`）；字体启用 MSDF，高 DPI 缩放不糊。

## 3. 设计

### 3.1 布局体系

- **基准分辨率保持 1600×900、`canvas_items`＋`keep`**。理由：全部界面几何与 51 个 UI 套件
  （`tests/ui_smoke.gd::_run` 固定 `root.size=1600×900`，`tests/body_layout_ui_cases.gd` 等断言具体矩形）
  都以此为准；改基准或改 `expand` 需要先把绝对坐标改成锚点布局，属于 7.1 的手机布局，不是今晚的工作量。
  expand 对照截图证明：只改 aspect 时右侧留出 400 逻辑像素空白，不会自动利用宽屏。
- **尺度令牌**集中在 `ui/visual_theme.gd`（新增常量，不新增文件）：
  `FONT_MIN=13`（常驻可读文字下限）、`FONT_BODY=15`、`FONT_TITLE=17`；
  `TOUCH_MIN=44`（按钮短边下限，逻辑像素）；`GAP_S=4`、`GAP_M=8`、`GAP_L=16`。
  今晚只在被切片点名的区域使用；全局套用列为后续（7.2），以免一次改动波及全部 UI 套件。
- **安全区**：20:9 横屏下 keep 的左右留边覆盖常见挖孔区；今晚不加运行时安全区计算，列入 7.5。

### 3.2 手感规则

| 项 | 规则 |
| --- | --- |
| 轻点容差 | `max(12, 8 dp 换算的逻辑像素)`；换算＝`8 × dpi / 160 ÷ 画布缩放`；dpi 不可用（≤0）时取 12 |
| 长按 | 0.4 s 显示说明（卡牌与非卡牌长按同值）；键位页“长按结束回合”不在此列，保持原值 |
| 拖牌回弹 | 取消或被拒后，原卡从松手处以 0.16 s ease-out 回到手牌位；开启“减弱卡牌动效”时立即复位 |
| 按下反馈 | 可拖的手牌按下即缩到 0.96（0.06 s），松手或进入拖动恢复 1.0；不可打出的牌不缩放 |
| 相邻目标间距 | 新排或改排的按钮间距 ≥ `GAP_M`（8） |
| 动效时长 | 本次新增的过渡不超过 0.2 s；不改变已有动效时长 |

### 3.3 安卓适配项

- `window/handheld/orientation=4`（sensor_landscape，两种横向随重力翻转）。
- `stretch/mode`、`aspect`、`pointing/emulate_mouse_from_touch=false`、导出预设的
  `screen/immersive_mode=true` 保持不变，并由架构判据钉住，防止误改。
- 返回键、触屏桥接沿用现状（见第 2 节已确认项）。

### 3.4 结构图

```mermaid
flowchart TB
  subgraph Input[输入通道]
    Touch[InputEventScreenTouch/Drag] --> TI[ui/touch_input.gd<br/>轻点容差 · 长按 · 下滑翻面]
    TI -->|push_input 合成鼠标| VP[Viewport GUI]
    Mouse[鼠标] --> VP
    Key[键盘] --> KI[ui/keyboard_input.gd<br/>Android 不处理]
    VP --> CF[ui/card_face.gd<br/>悬停 · 按下反馈]
    VP --> CI[ui/card_interaction.gd<br/>拖放预览 · 取消回弹]
    VP --> Btn[按钮回调]
  end
  CI --> Router[ui/command_router.gd 唯一提交通道]
  Btn --> Router
  KI --> Router
  Router --> Game[core 规则与只读 View]
  Game --> Main[ui/main.gd::render / present]
  subgraph Scene[场景树（1600×900 逻辑画布）]
    Main --> Header[ui/shell/header.tscn]
    Main --> Body[ui/shell/body_sidebar.tscn]
    Main --> Arena[ui/elements/arena.tscn]
    Main --> Rail[动作栏 _build_action_rail]
    Main --> Res[资源栏 _build_resource_bar / _bottom_controls]
    Main --> Hand[手牌 _hand → card_face]
    Main --> Home[ui/home_screen.gd]
    Theme[ui/visual_theme.gd 尺度令牌] -.-> Header
    Theme -.-> Rail
    Theme -.-> Res
    Theme -.-> Home
  end
```

本方案不新增模块、调用通道或状态写入点；所有提交仍经 `command_router`，组件不直接改资源、装备或回合。

## 4. 待人裁定（越界项，不排进今晚）

1. **手机专用布局（7.1）**：是否为手机做第二套逻辑画布（例如 1280×720）并把绝对坐标改成锚点布局。
   这是“最大自由度重建前端”的主体，但工作量以天计，且要改写大量 UI 套件的几何断言。
2. **“减弱卡牌动效”扩为“减弱动效”**：让震屏、边框闪烁也服从此开关，需要改设置项文案的意思。
3. **敌方行动展示速度持久化**：`FeedbackSpeed` 写入 `display-settings.cfg` 属于设置文件新增键。
4. **1280×720 及更小窗口分辨率的去留**（P12）：移除选项或保留并接受 0.8 倍字号。
5. **首回合演示可跳过**：`ui/first_turn_presenter.gd` 的每次点击都提交原候选，跳过需定义提交语义。

## 5. 今晚切片（文件不相交，可并行；按收益排序）

共同约定：

- 每片在自己的分支上实现，单独合入不留过渡态。
- **生成物例外**：`tests/check_index.json`（只许 `tools/check-index.ps1 -Write` 写）与
  `tests/state_readers.json`（只许 `tools/build_state_readers.gd -- --write` 写）三片都会变。
  每片在自己分支重生成并随该片提交；合入时**按序串行合并**，遇冲突不手工合并生成物，
  在集成分支重跑两个生成器后再跑 `runner`＋`architecture`。
- 门禁命令在 `spire-godot/` 下执行，Godot 串行单引擎。改到 `docs/spec`／`docs/design` 的切片加跑 `tools/check-docs.ps1`。
- 加固：档次由协调者选定。下表“加固输入域”是可选范围，供协调者选档后展开。

### 切片 A：首页重排与安卓显示基线（预计 60 分钟）

域：`ui/home_screen.gd`（`_ready` 及其中全部 `_place` 几何、`_draw` 的面板框）、
`project.godot` 的 `[display] window/handheld/orientation`。

依赖表（允许改的文件面）：

| 文件 | 允许的改动 |
| --- | --- |
| `ui/home_screen.gd` | 右栏改为面板内的纵向容器或等价的单一几何声明；面板框可调整高度与位置 |
| `project.godot` | 只改 `window/handheld/orientation` 为 `4` |
| `tests/home_ui_cases.gd` | 新增首页几何判据 |
| `tests/architecture_cases.gd` | 新增显示与输入设置钉住判据 |
| `docs/spec/packaging.md` | 安卓段补一句横屏随重力翻转 |
| `tests/check_index.json`、`tests/state_readers.json` | 仅经生成器 |

做什么：

1. 首页右栏（精英开关、存档与继续、角色选择、主按钮组、种子开局、进度提示、扶她出去、贞操锁池三联、
   平板锁、抖M、提示）全部收进面板框内，纵向间距 ≥8，按钮高 ≥44；面板框按内容调整，不越出 900 高。
2. orientation 改为 4。
3. 架构判据钉住：`orientation=4`、`stretch/mode="canvas_items"`、`aspect="keep"`、
   `pointing/emulate_mouse_from_touch=false`、安卓预设 `screen/immersive_mode=true`。

Gherkin：

```gherkin
功能: 首页右栏不越界
  场景: 默认首次启动（正例）
    假如 首页以默认设置显示
    当 枚举 GameHome 右栏所有可见控件
    那么 每个控件矩形都在面板框内
    并且 任意两个可见控件不重叠且纵向间距不小于 8
    并且 每个可见启用按钮高度不小于 44

  场景: 开启贞操锁池且显示存档失败提示（边界）
    假如 首页开启贞操锁池且 save_failed 为真
    当 枚举右栏可见控件
    那么 平板锁、抖M、提示三行全部可见且互不重叠
    并且 面板框底边不超过 900

  场景: 现状几何（最近反例）
    假如 角色选择控件放在面板框上沿之外
    那么 首页几何判据变红

功能: 显示与输入设置钉住
  场景: 读取 project.godot 与 export_presets.cfg
    那么 orientation 为 4，stretch 为 canvas_items＋keep，触屏不模拟鼠标，安卓预设 immersive_mode 为真
  场景: 最近反例
    假如 orientation 为 0
    那么 钉住判据变红
```

门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite home,home_persistence,update,display`；
`& tools/check-docs.ps1`。

加固输入域：语言 {简体中文, English, 日本語}（首页按钮文字长度不同）、`save_failed` {真, 假}、
贞操锁池 {开, 关}、更新提示 {无, 有}。

### 切片 B：触屏手感（预计 80 分钟）

域：`ui/touch_input.gd`（`MOVE_THRESHOLD`、`HOLD_SECONDS`、`_input`、`release`）、
`ui/card_interaction.gd`（`clear` 及取消／拒绝路径）、`ui/card_face.gd`（`_hover` 附近的按下反馈）。

依赖表：

| 文件 | 允许的改动 |
| --- | --- |
| `ui/touch_input.gd` | 新增静态 `tap_slop(dpi, canvas_scale) -> float`；轻点判定改用它（在视口尺寸变化时重算并缓存，不在每个事件里查询 DPI）；`HOLD_SECONDS=0.4` |
| `ui/card_interaction.gd` | 取消或被拒时的回弹补间；读 `host.display_settings.reduced_card_motion` |
| `ui/card_face.gd` | 按下缩放 0.96 与恢复；只作用于可拖手牌 |
| `tests/touch_ui_cases.gd` | 轻点容差与长按判据 |
| `tests/card_interaction_ui_cases.gd` | 回弹与按下反馈判据 |
| `docs/design/input-controls.md` | §5 改写长按时长与轻点容差 |
| `tests/check_index.json`、`tests/state_readers.json` | 仅经生成器 |

不得：改 `command_router` 路由、候选或版本判定；回弹与按下反馈不得提交指令、不改游戏快照。

Gherkin：

```gherkin
功能: 轻点容差随屏幕密度
  场景: 手机密度（正例）
    假如 dpi 为 420 且画布缩放为 1.2
    那么 tap_slop 约为 17.5 逻辑像素
    当 手指在可打出的手牌上移动 15 逻辑像素后松开
    那么 按轻点处理，不开始拖动
  场景: 超出容差（最近反例）
    当 手指移动 tap_slop+1 逻辑像素
    那么 开始拖动
  场景: 桌面与未知密度（边界）
    假如 dpi 为 96 或 0
    那么 tap_slop 等于 12

功能: 长按显示说明
  场景: 正例
    当 手指按住手牌 0.4 秒
    那么 显示该牌当前面说明，卡牌不翻面
  场景: 最近反例
    当 手指按住 0.35 秒后松开
    那么 不显示说明

功能: 拖牌取消回弹
  场景: 正例
    假如 拖动一张需要目标的牌到无效区域并松手
    那么 原卡在 0.2 秒内回到手牌原位且可见
    并且 游戏快照与拖动前相同，未发出任何指令
  场景: 减弱动效（边界）
    假如 开启“减弱卡牌动效”
    那么 取消后同一帧内回到原位

功能: 按下反馈
  场景: 正例
    当 按下可打出的手牌
    那么 该牌缩放小于 1
    当 松开或开始拖动
    那么 缩放恢复为 1
  场景: 最近反例
    当 按下不可打出的手牌
    那么 缩放保持 1
```

门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite touch,card_interaction,hand_assist,keyboard,interface`；
`& tools/check-docs.ps1`。

加固输入域：dpi {0, 72, 96, 420, 640}×画布缩放 {0.8, 1.0, 1.2, 2.0}；移动距离 {slop−1, slop, slop+1}；
长按 {0.39, 0.40, 0.41} 秒；视图版本在拖动中改变；系统取消（`event.canceled`）。

### 切片 C：战斗 HUD 降密（预计 90 分钟）

域：`ui/visual_theme.gd`（新增尺度令牌）、`ui/shell/header.gd`（`configure` 中按钮几何）、
`ui/main.gd` 的 `_build_action_rail`、`_basic_action_tile`、`_attack_tile_labels`、`_fit_action_line`、
`_build_resource_bar`、`_bottom_controls`（只限这些函数）。

依赖表：

| 文件 | 允许的改动 |
| --- | --- |
| `ui/visual_theme.gd` | 新增 `FONT_MIN`、`FONT_BODY`、`FONT_TITLE`、`TOUCH_MIN`、`GAP_S`、`GAP_M`、`GAP_L` 常量 |
| `ui/shell/header.gd`（必要时 `header.tscn`） | 导航按钮高 44，间距 ≥8；信息项字号 ≥13 |
| `ui/main.gd` 上列六个函数 | 动作格最多两行；资源栏按钮高 ≥44；本区文字 ≥13 |
| `tests/basic_attack_ui_cases.gd` | 动作格行数与字号判据 |
| `tests/body_layout_ui_cases.gd` | 资源栏与顶栏几何判据（同批更新受影响的既有几何断言并说明理由） |
| `docs/spec/release-interface.md` | 「场景结构」段改写新尺寸 |
| `tests/check_index.json`、`tests/state_readers.json` | 仅经生成器 |

做什么：

1. 动作格：首行名称与费用，第二行在可用时显示数值摘要，在禁用时显示禁用原因（`_basic_action_reason`），
   不再有第三行；两行字号 ≥13。原因文字不改意思，可按文案指南缩写。
2. 资源栏：`FlaskDeposit` 等按钮高 ≥44，存取点阵与文字 ≥13；左侧三框边界（y=64—595、599—695、699—900）不动。
3. 顶栏：导航按钮高 44；快捷键提示保持现有位置，字号 ≥12（提示角标例外，令牌注释写明）。
4. 只改几何与字号，不改展示键（`_action_presentation_key` 等）与增量刷新的失效条件。

Gherkin：

```gherkin
功能: 动作格两行
  场景: 可用动作（正例）
    假如 战斗中“肘击”可用
    那么 动作格可见文字为两行，第二行为数值摘要，字号不小于 13
  场景: 禁用动作（边界）
    假如 快感已降到最低使“深呼吸”禁用
    那么 第二行显示禁用原因，不出现第三行
    并且 原因文字在格宽内单行完整显示
  场景: 最近反例
    假如 动作格仍以 11 号字渲染第三行
    那么 判据变红

功能: HUD 命中与字号下限
  场景: 战斗页
    当 枚举顶栏、动作栏、资源栏的可见启用按钮与非空文字
    那么 按钮短边不小于 44（令牌注释列出的图标例外除外）
    并且 文字字号不小于 13（快捷键角标不小于 12）
  场景: 增量刷新不退化
    当 连续两次结束回合
    那么 顶栏与动作栏只在展示键变化时重建（沿用既有 present 判据）
```

门禁：`& tools/check.ps1 -Suite runner,architecture -UI -UISuite interface,basic_attacks,body_layout,action_copy,display,status,targeting,hand_assist`；
`& tools/check-docs.ps1`。

加固输入域：语言 {简体中文, English, 日本語}（文字最长）；动作禁用原因全集（`_basic_action_reason` 的全部返回分支）；
姿势 {站, 坐}；窗口 {1280×720, 1600×900}。

### 合入后

三片合入后在集成分支：重跑两个生成器并提交；`& tools/check.ps1 -Changed -Since 09faf2e` 作开发期反馈；
`& tools/check.ps1 -Suite recipe -TimeoutSeconds 1800`（真实输入长配方）。
是否跑完整回归 `-Suite all -UI -UISuite all` 由协调者按发版需要决定。验收者用验收流程（第 8 节）在三种视口实测。

## 6. 完成定义（每片）

- 上述门禁全部 `PASS`，`summary.json` 的 `status=passed`，非 `source_changed`。
- Gherkin 每个场景都有对应断言（同一功能的正例、最近反例、边界放在同一个测试方法里）。
- 清洁者报告写明域；加固者按协调者选定档次完成或经批准跳过并记录理由。
- 契约文档同批改写（被取代的段落改写或删除，不加批注）。
- 未完成：任何门禁未跑或红；生成物手工编辑；回弹或按下反馈导致快照变化或指令发出。

## 7. 后续切片（今晚不做）

1. **手机专用布局**（待人裁定 1）：引入布局令牌与锚点，将 `_place(Rect2)` 改为按断点派生的几何表；
   手机使用 1280×720 逻辑画布（文字与按钮整体放大 1.25 倍），身体栏收入抽屉，行动日志收入按钮。
   需新增模块（布局几何表）与依赖边，计划须标记 `needs-human-review`。
2. **全局字号下限**：`main.gd::_label`、`_button` 统一套用 `FONT_MIN`／`TOUCH_MIN`，逐套件修几何断言。
3. **动效收口**（待人裁定 2、3、5）。
4. **触屏就近命中**：轻点未命中时吸附到邻近候选按钮；须满足“高频路径只做增量”，不得随装备数量线性增长。
5. **安全区与异形屏**：用 `DisplayServer.get_display_safe_area` 校验 keep 留边是否覆盖挖孔；安卓真机验收。
6. **身体栏与魔瓶区**：`ExpandPortrait` 放大到 44、区域标题字号下限（P14）。

## 8. 验收流程（验收者，像人一样操作）

前置：独立 APPDATA；按锁协议启动窗口模式 Godot。

1. 以 1280×720、1600×900、2400×1080 三种窗口各启动一次：
   首页确认右栏所有控件在框内、可逐个点击；开局进战斗。
2. 战斗页：用真实鼠标点击顶栏“卡组”“状态”“菜单”各一次并关闭；读动作格，确认没有第三行小字；
   点击魔瓶“存入”“取出”。
3. 以触屏事件（`tests/ui_smoke.gd` 的真实输入助手同款 `InputEventScreenTouch/Drag`）：
   轻点手牌并带 10 逻辑像素抖动，确认按轻点处理；拖一张需目标的牌到空白处松手，确认回弹且快照不变；
   长按 0.4 秒看说明。
4. 每步截图存证；在 2400×1080 下用游戏内状态核对横屏设置为 sensor_landscape（真机翻转未验证，必须如实写明）。
5. 结论按视口与步骤逐条写明通过、失败或未验证；桌面触屏模拟不得写成安卓真机验收。
