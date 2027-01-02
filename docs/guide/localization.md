# 本地化（操作指南）

现状：默认简体中文；设置页可即时切换 English／日本語。
本文只写怎么改、怎么验；卡面与候选详情文案的按需投影契约见 `docs/spec/ondemand-copy.md`，语言在显示边界的处理入口是 `ui/localization.gd`（代码即接口）。

## 资源结构

| 文件 | 作用 |
| --- | --- |
| `assets/localization/zh_CN.json` | 共用语义 ID 与当前中文源文。 |
| `assets/localization/en_US.json` | 共用语义 ID 的英文译文，`source` 必须与中文源文一致。 |
| `assets/localization/ja_JP.json` | 共用语义 ID 的日文译文。 |
| `assets/localization/legacy-ja_JP.json` | 尚未逐项迁移为语义 ID 的全运行时日文兼容目录。 |
| `assets/localization/legacy-en_US.json` | 尚未逐项迁移为语义 ID 的全运行时英文兼容目录，每项保存稳定哈希 ID、中文 `source` 与英文 `text`。 |

写入约定：

- 新增文案优先稳定语义 ID 或 `narrativeCue + payload`；兼容目录只承接现有硬编码正文的过渡，**不得**用于规则判断、候选身份、随机键或状态枚举。
- 语义消息格式：`"ui.example": {"source":"当前{count}次", "text":"{count} remaining"}`；命名参数由调用方通过 `localization.text(...)` 代入。
- 动态模板至少保留两个中文文字字符（空白、标点与拉丁字母不能凑足两个字）；弱模板跳过，已登记的完整字符串仍可精确翻译。
- 兼容目录只匹配完整源句或受约束的动态模板，再代入并递归翻译其中的牌名、装备名、状态词等参数；不从译文反推规则。
- 语言偏好保存于 `localization.locale`（显示设置），不进入 `GameState` 或玩法存档。

## 谁翻译、翻几次

一段文字只翻一次。译文里的词可能同时是另一条源文（日文 `口部` 是 `嘴部` 的译文，本身又是一条源文），再翻一次就会坏。
所以“翻过没有”不从文字判断，由控件上的记录判断：`ui/localization.gd::write` 是译文写上控件的唯一入口，写入时记下源文与显示的文字。

| 要写什么 | 写法 |
| --- | --- |
| 标签、按钮 | `_label(源文)`、`_button(源文)`，两者都经 `write` |
| 用语义 ID 的文字，交给 `_label`、`_button`、`_drawer_shell` | `_kept(ID, 源文, 参数)` |
| 直接改控件的文字、占位文字、提示 | `localization.write(控件, 属性, 源文)` |
| 下拉框与列表的选项 | `localization.add_item(控件, 源文)`；下拉框自身的文字跟随选中项，不单独翻 |
| 由几块拼成的文字 | 每块用 `localization.piece(源文)`，已有译文的用 `localization.keep(译文)`，拼好后交给上面任一写法 |
| 把控件上已显示的文字拼进别处 | `localization.standing(控件, 属性)` |
| 直接赋给控件的中文 | 渲染后由 `ui/main.gd::_localize_controls` 翻一次并留下记录 |

- `_text`、`display`、`log_display` 返回的是译文：不直接赋给控件，也不直接交给 `_label`、`_button`，先经 `keep`。
- `keep` 用一对私用区字符括住译文；`display` 照抄括住的部分，只翻其余部分，所以这对字符不会出现在控件上。中文界面不加括号，也不留记录。
- 渲染后的遍历见控件文字与记录一致就跳过。结果与 `display` 的缓存是否清空无关。
- 切换语言时，`ui/localization.gd::rewrite_shown` 按记录的源文重写仍在的控件；没有记录的文字（例如中文界面下写好的）按遍历的同一规则翻一次；由几块拼成的文字没有单一源文，由写它的代码在重绘时更新。

## 维护流程

先盘点，再生成，最后人工检查受影响的界面：

1. `python tools/localization_inventory.py` 重新扫描运行时源码与内容包，输出 `build/localization/inventory.json`。清单跳过 `legacy-*` 翻译目录；注释、测试夹具、开发文档与图片内文字不计入。
2. `python tools/build_english_catalog.py` 从本机离线模型与缓存重建兼容英文目录；`python tools/build_japanese_catalog.py` 从中文源文重建语义 ID 与日文兼容目录。日文生成器使用 `build/nllb-200-distilled-600M-ct2-int8/` 下的 CTranslate2 模型；模型与缓存均在被忽略的 `build/` 下工作，不随游戏资源发布。高频界面和关键规则使用生成器内的人工日文，自动生成内容仍须按本次改动涉及的界面人工复核。所有源文已有缓存时，重建无需加载离线模型。
3. 新增或修改中文时按「盘点 → 生成 → 人工检查关键界面」执行；成功加载中文源目录后清空旧兼容缓存，缺失／损坏的兼容包回退原文。

维护注意：`tools/build_english_catalog.py` 的缓存缺键位页、声音设置与休息处选择页新增的兼容条目，这些条目目前在 `legacy-en_US.json`、`legacy-ja_JP.json` 中手工维护；重建目录前先把它们同步进生成器，否则重建会覆盖手译。`tools/build_japanese_catalog.py::LEGACY_OVERRIDES` 里 `%s · %d件拘束具 · %s` 的日文不过生成器自带的 `information_loss` 校验，原样重建会在该条断言处中止。

条目数（共用语义 ID 数、兼容目录条数、覆盖的中文串数）用上面两条命令复算，不写死在本文。

## 日志句元与尖括号

日志的显示句仍是纯中文整句；同一条日志的 `data.words` 另存模板与参数，供按类别分色。接口见 `data/log_words.gd`（`plain`、`split`、`key`）。

- 句元是 `[模板, 参数…]`，`words` 是句元数组。占位符名即类别：`{who}`、`{gear}`、`{power}`、`{part}`、`{num}`，同类第二个起写 `{num2}`；其它名字没有类别。固定的行为词写 `<施加>`。
- 产生处经 `core/game.gd::_emit_words` 写入，句子只由 `plain(words)` 生成；`core/game.gd::_emit` 发现 `words` 与显示句不同时报错并丢弃 `words`。没有 `words` 的记录（含旧存档）按原句显示。
- 兼容目录的 `source` 写 `data/log_words.gd::key` 的结果（参数一律 `{pN}`），`source` 与 `text` 都用尖括号标行为词；`ui/localization.gd::install_legacy_translation` 登记时去掉尖括号。
- 敌人名「玩偶」在固定句里写作字面量，不作参数：它的整词词条不是句中用词。
- 模板除参数外没有汉字时（如 `{power}＋{num}。`）不会登记成匹配模式，它拼出的每一句另登记整句词条。
- 日志记录可带换行追加的内容（如支付行）；`ui/localization.gd::log_display` 按行翻译后接回。
- 由两个句元拼成的句子另登记一条整句词条。只用作参数的短词登记整词条目，并列入 `ui/localization.gd::WHOLE_ONLY`，使它不在更长的文字里做片段替换。
- 卡牌、遗物、道具与来源名没有类别，占位写 `{card}`、`{relic}`、`{item}`、`{from}`；运行时拼好的整段尾句用 `{rest}` 原样带上，单独成一个句元，不拆、不猜其中的词。
- 显示句另存于 `data.action_result` 的伤害摘要，`words` 拼的是那一句（`core/card_effects.gd::result_words`）。
- 除参数外不足两个汉字的模板不加整句词条；`{power}结束。`、`在{part}使用{item}。` 登记成模式会匹配到别的句子，同样不加。这些句子按改前的目录显示。
- `tools/localization_inventory.py` 在盘点结果里给日志模板标出 `catalog_source`。

## 日文固定用词

同一个词全表用同一译法；改译文时按下表写，生成脚本的对照表里直接写成这些词。标点用全角 `。、！`，参数、换行、图标码位原样保留。

| 中文 | 日文 |
|---|---|
| 自由（与“拘束”相对） | 自由 |
| 拘束具／拘束效果 | 拘束具／拘束効果 |
| 手腕 | 手首 |
| 头颈 | 頭・首 |
| 眼部 | 目 |
| 乳头 | 乳首 |
| 嘴部 | 口部 |
| 滑脱（动作） | 抜け出す |
| 开／关（开关） | オン／オフ |
| 无 | なし |
| 普通／稀有（稀有度） | コモン／レア |
| 全部（筛选） | すべて |
| 皮革 | 革 |
| 绳 | ロープ |
| 锁孔 | 鍵穴 |
| 上锁 | 施錠 |
| 链接绳 | 連結ロープ |
| 欲望魔方 | 欲望のキューブ |
| 挣扎 | もがく |
| 行动日志 | 行動ログ |
| 种子（随机） | シード |
| 紧度%d档 | 締め付け{p0}段階 |
| 控火 | 火の制御 |
| 拘束就是力量！ | 拘束こそ力！ |
| 魔力松缚 | 魔力の緩め |
| 用力！ | 力いっぱい！ |
| 活动媚肉 | 媚肉ほぐし |
| 顾涌！ | もぞもぞ！ |
| 漂浮皮带 | 浮遊ベルト |
| 月灯杂货铺 | 月灯雑貨店 |

- 单独的「普通」只作稀有度，译「コモン」；「普通口球」一类名称另有整条词条。
- 目录里的参数写 `{pN}`，百分号写单个 `%`。
- 拼接出来的整句补整句或带参数的模板词条：模板两端锚定，参数匹配不跨行，多一句就不再命中。

## 判据

- 资源校验由 `ui/localization.gd` 执行：重复键、源文版本、模板参数与结构。未知 ID、中文源文变化、参数错漏及损坏资源都会留下开发诊断并安全回退；非法资源整包拒绝，不产生半套翻译。
- 语言只影响显示：切换后立即重绘当前页面；卡面延迟缩字、拖拽预览、商店台词滚动区等后续刷新保持当前语言。判据是不改候选、费用、随机结果与存档快照。
- 字体：所有语言统一使用随游戏提供的 `assets/fonts/NotoSansCJKsc-Regular.otf`（主界面主题与项目默认字体均指向它，切换语言不改回系统字体，玩家无需安装字体或改系统地区）；来源、固定版本与授权见 `assets/fonts/SOURCE.md`，Windows／Android 导出均包含原始 OFL 许可。

## 验证

- 规则侧覆盖：英文资源完整性、源文变更、缺译／未知 ID 回退、动态模板、嵌套参数、非法包原子拒绝、偏好保存，以及语言切换前后快照与候选不变。
- 窗口侧覆盖：主页、设置、商店、事件、战斗、卡面延迟刷新与切回中文；扫描代表性英文页面不得残留中文字符。
- 只翻一次：`tests/localization_ui_cases.gd::translated_once` 把日文包的每段译文换成带编号的记号，记号里含一条源文，任何一处翻第二次都会显出嵌套的记号；再用真实日文包核对各页文字等于一次翻译的结果，且重绘、清空缓存、来回切换语言后不变。
- 一次实际范围示例（2026-09-13 批次）：资源导入 + `localization`／`architecture`／`runner` 规则分类 + `localization`／`home`／`display`／`services`／`events`／`card_power` 窗口分类。命令与分类语义见 `skills/repo-ops/SKILL.md`。
- 未运行的范围（全项目回归、安卓真机、打包）必须在结论里写明；结果只登记到 `docs/record/verification.md`。
