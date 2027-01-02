# 解缚界面契约（目标查询 · 装备详情 · 场景与立绘刷新）

本文件合并原「四区解缚界面预览」与「UI 场景拆分与立绘按需刷新」两份记录，作为解缚界面的唯一契约：
界面入口、共享查询、详情投影、快捷栏与刷新边界。
本文件不写执行结果；通过／失败／未执行只登记在验证记录（`docs/record/verification.md`）。

路径约定：不带 `spire-godot/` 前缀的源码、场景与测试路径（`ui/`、`core/`、`tests/`、`build/`）
均相对 `spire-godot/`；`docs/` 相对仓库根。

## 域

- 四区解缚界面：身体入口（头颈／手胸／臀腿／性器）、装备详情、行动轮盘（含徒手解下）、拖牌与目标高亮、
  快捷目标循环、捕缚条接收拖牌、探索火球术，以及支撑它们的共享目标查询。
- 界面场景拆分与刷新边界：节点所有权、生命周期、立绘与身体栏的按需刷新与复用。
- 不含：规则判定、候选资格与候选 ID、费用、数值公式、事务、事件、固定点、回合、随机域、
  存档与迁移、十四规则交互轴；也不含候选提交管线（见 `docs/spec/response-pipeline.md`）。

## 接口

### 卡面尺寸与图鉴预览

- `CardFace.dimensions` 按约 5:8 的宽高比计算卡面，`main._card` 统一落地；普通页面保留原牌高并在原布局槽中居中。容器最小尺寸与转移动画使用实际卡面尺寸。
- 战斗手牌扇形叠放：`ui/battle/hand_fan.gd::slots` 由张数、区划缓存的 `hand_transit`（抽牌堆与弃牌堆之间）与实际卡面尺寸给出每张牌的位置与角度。放得下时间距为卡宽＋8；放不下时压缩为（带宽−卡宽）÷（张数−1）并相互重叠，被盖住的牌露出左侧一条（费用与卡名开头）。角度每张约 1.5°，左负右正，中间最高；一张牌居中、角度为 0。`ui/main.gd::_hand_place_row` 是唯一调用者与行几何唯一写入点，只在顺序、张数或带宽变化时调用。
- 手牌悬停（触屏为手指按下时合成的鼠标进入）只经 `ui/card_face.gd::_hover`：该牌以底边中点为枢轴放大到 1.35 倍、角度归零、上抬 44 并置于最上层；相邻牌不移动，不提交指令、不重排。移出恢复。放大与恢复的位置、角度与大小都在 `ui/battle/battle_motion.gd::SHORT` 内先快后慢地到位；快速扫过多张牌时每张都从当前位置接着动，不跳、不排队。按下缩放同样先快后慢，与放大相乘（1.35×0.96）；开始拖动时取消放大；开启「减弱卡牌动效」时放大与恢复当帧到位。非手牌卡面不放大、不上抬，出发页与奖励页的牌悬停时位置与大小不变，不会因此被滚动框裁掉一截。悬停不另建同一张牌的副本；词条说明框（`ui/main.gd::_card_tooltip`）的锚面是原牌，手牌把 `ui/card_face.gd::shown_rect`（当前外接框与抬起放大后外接框的并集，含倾斜）作为 `ui/main.gd::_show_term` 的可选键 `anchor_rect` 交入，只经同一条摆放路径（`ui/main.gd::_position_term`）由这一份矩形算出落点（面板尺寸变化时就同一矩形重摆，落点不变），所以牌还在抬起时说明框就已让开，始终不遮住牌面，也不出屏幕。
- 图鉴卡牌预览为 300×480，卡名、费用及正文按大卡面字号重新渲染，不缩放低分辨率卡面截图；标题栏左侧为能量圆章，右侧用空心晶石表示基础，一颗银晶、两颗蓝晶、三颗金晶分别表示普通、罕见、稀有，诅咒与状态另用裂晶与圆环，费用数字禁自动换行并居中。派生卡仍自动换行并可滚动查看。
- 图鉴点击卡面立绘（含派生卡）打开原图检视，直接复用该面 `CardIllustration.texture`，沿用当前画风与正反面差分；不截取卡面、不裁剪源图。默认完整居中适配屏幕，可切换1:1原始像素并滚动查看。点击图片周围暗色空白处、Esc及安卓返回仅关闭检视，不另设关闭键；保留图鉴选择和滚动位置，复用模态输入阻挡，不向底层传递操作或改写游戏状态。
- 手牌、预览、图鉴、奖励、商店与背包道具详情的卡图区一律是内框宽、宽高 4:3 的图框（`ui/card_face.gd::ART_WINDOW_RATIO`），高度不随图片比例、正文、语言或正反面变化；插画等比完整居中放入。不透明插画空出的两侧或上下由 `ui/card_face.gd::art_fill_mesh` 按 `ui/display_settings.gd::ART_EDGE_FILL` 补齐：每侧把最外 2 像素等分成若干段、各取中位数（离线测得），一段即单色，多段沿边上下渐变；填色越过图缘按 smoothstep 渐隐到原图，渐隐宽度逐图设定，不盖住脸和手。填色是画在插画之上的顶点着色几何，只在插画尺寸或纹理变化时重画，随卡面 modulate 一同变暗；数据与图片的一致性由 `spire-godot/tests/interface_ui_cases.gd::card_art_edge_table` 核对，画在真实卡面上的结果由同文件的 `card_art_edge_fill` 核对。自带底板的卡图与加宽的猪神之皇焚正式图恰为 4:3，不需填色（`spire-godot/tests/interface_ui_cases.gd::card_art_self_fill`）；透明插画露出卡图底。信息带用青色散带表示自由面、粉色蝴蝶结表示拘束面，单面牌省略缎带。类型名称与图形并列，特殊双面的名称随面显示。魔力徽章使用独立深底和带正负号的浅色数字；单枚徽章靠右，与类型共用一行。长译名在左栏内折行，多枚徽章放不下时才另起一行；立绘保持原图比例、完整显示，不裁剪或拉伸。窄卡面保留全部效果、费用和限制；长文统一沿用正文滚动及悬停详情。
- 卡面已有词条中的独立关键词句（如唯一、消耗、保留、虚无、固有、顺延）由 `CardFace.separate_keywords` 从未本地化的显示文案中分离，使用浅金字与深色衬底，排在类型信息带下方，与条件、正文共用左边距；`HFlowContainer` 按实际字宽整词排列。词条、施法条件和效果正文依次置于同一滚动区。鼠标悬停描述区或手指轻点描述区时，超出原有空间的文字从卡底向上展开，信息带随之上移，按所需高度覆盖插画。立绘保留原尺寸，卡名和能量费用始终可见。展开后仍放不下的文字可滚动至末行。鼠标移出描述区、手指再点描述区或点到别处时收起。只做排版，不由文字判断规则；含关键词的效果句保持完整；翻面切换到该面已缓存的词条与条件（同一批节点原地重写值，不重建卡面、不新建样式资源）。

### 装备材质音效

- 绳索／皮革装备实际受到正伤害、或成功佩戴时，沿 `core/game.gd::_equipment_feedback` 向现有事务收据登记；材质判定统一在 `core/resource_feedback.gd::equipment`，只认实例的 `material`，不根据名称或部位猜测。普通装备、链接（含股绳连接）、复合部件、特殊装备、肩带及新生躯干连接沿各自已有写入入口登记；伤害统一从 `_apply_equipment_damage` 的实际耐久差登记。直接解除、零伤害、既有部件刷新不触发。
- 同一次玩家行动内的材质触发合并为一个 `rope_leather_tension` 字符串；敌方触发按既有 `_copy_context` 的敌人实例、行动序号和种类分别合并，由 `core/resource_feedback.gd::sound_events` 输出 `{cue, enemy_id, sequence, kind}`。两类记录仍经成功 `dispatch` 的 `sound_feedback` 返回；角色语音保持原字符串与合并逻辑。推演沿既有 `_resource_feedback=null` 隔离，事务失败直接丢弃全部收据；音效标识不入存档，不扫描装备。
- `ui/main.gd::_submit` 将无敌方身份的材质标识立即交给 `ui/equipment_audio.gd::consume`；敌方标识由 `ui/combat_feedback.gd::steps` 按既有行动身份绑定到展示队列，`ui/enemy_feedback.gd::_next` 到达对应行动时再播放。相同敌人的不同操作分别触发；同一步的多件装备只播一次；隐藏准备仍沿公开的 unseen 身份展示，不暴露动作详情。无实际施加／伤害的停顿、闪避等动作没有材质声。
- 材质播放器独立于角色语音、交互音效和卡牌音乐，可同时播放。它自身允许最多 8 段尾音重叠，音量 −9 dB，不循环；下一行动直接开始新播放，前一段自然结束，达到声部上限时由引擎结束最早的尾音。没有额外音频等待队列；跳过敌方展示丢弃后续未展示动作的声音，回主页及重开／读档重置停止已播放声音，普通重绘保持安静。

```mermaid
flowchart LR
  Write[既有装备安装与实际伤害入口] --> Receipt[resource_feedback.equipment 按行动增量合并]
  Receipt --> Commit[dispatch 成功后的 sound_feedback]
  Commit --> Player[玩家标识立即播放]
  Commit --> Steps[combat_feedback.steps 按敌人行动身份绑定]
  Steps --> Next[enemy_feedback._next 到达该动作]
  Next --> Audio[equipment_audio 独立重叠播放]
  Player --> Audio
  Fail[失败或推演] --> Drop[丢弃音频收据]
```

验证：`tests/equipment_audio_cases.gd`（`application` 分类）覆盖材质、普通／特殊／链接／复合部件、零伤害、销毁、预览、每个敌人的操作身份以及玩家／敌方事务回滚；`tests/equipment_audio_ui_cases.gd`（`enemy_feedback` 分类）覆盖与角色语音／音乐／交互音效并行、真实提交、逐怪播放及尾音重叠、跳过展示、闪避静默、重绘静默和主页／重置停止。角色语音判据继续由原测试独立验证。

### 角色触发语音

- `core/resource_feedback.gd` 在事务内增量记录四类事实：快感值实际增加、成功安装拘束具、卡牌及其附带工具直接造成正装备伤害、高潮次数增加。成功提交末尾由 `voice` 合并为一个角色语音标识；优先级固定为高潮 `orgasm` ＞ 卡牌／卡牌续段成功伤害拘束具 `struggle` ＞ 施加拘束具 `hit` ＞ 获得快感 `edge`。同类或多类在同一提交重复触发仍只产生一个角色语音标识；卡牌提交期间由能力周期、高潮或移动产生的被动装备损伤不冒充 `struggle`，但仍可触发独立的材质音效。
- 堵嘴版本只按提交完成时 `equipment_at("mouth")` 是否仍有正耐久装备选择；有则使用 `gagged` 池，否则使用普通池。名称、材质、动画和文案不参与该判定。失败施法未造成伤害、零伤害、被拒提交、推演和回滚均不生成语音。
- `data/girl_sound_profile.gd` 是 Profile A 的目录与文件编号真源：edge普通25／堵嘴24，hit普通45／堵嘴37，orgasm普通21／堵嘴14，struggle普通8／堵嘴12。`ui/hero_voice.gd` 只消费成功返回的 `sound_feedback`，使用独立的表现层随机数从对应池抽一段；不推进玩法随机、不写存档。
- 角色语音播放器只有一个声部、音量−9 dB、全部不循环。已有角色语音播放时丢弃新标识，不重新抽取、不重启、不叠放、不排队；自然结束后下一次提交才能重新抽取。装备材质音效仍由独立播放器处理。回主页及重开／读档重置停止旧语音，普通重绘不播放。

```mermaid
flowchart LR
  Facts[快感／安装／卡牌伤害／高潮事实] --> Receipt[resource_feedback 增量收据]
  Receipt --> Pick[成功提交按优先级合并一个 cue]
  Pick --> Gag{结算后嘴部有拘束具}
  Gag -->|是| Gagged[gagged 池]
  Gag -->|否| Clear[普通池]
  Gagged --> Voice[hero_voice 随机抽一段]
  Clear --> Voice
  Busy[已有语音播放] --> Drop[本次触发丢弃]
```

验证：`tests/girl_sound_cases.gd`（`application` 分类）覆盖四类提交、堵嘴分流、同提交优先级、非卡牌伤害与卡牌期间被动伤害反例及原子回滚共用通路；`tests/girl_sound_ui_cases.gd`（`enemy_feedback` 分类）覆盖186项资源、八个池、随机抽取、单声部忙时丢弃、真实UI提交、重绘静默及重置停止。

### 行动日志

- 战斗界面最右侧用 `ui/battle_feed.gd` 播放即时记录：新条目从底部加入，旧条目上移，每条按折行后的实际高度排版，空间不足时移除最早的整条，最多同时显示6条。同一敌人同一行动的连续装备安装记录合为数量与装备名两行，完整日志保留逐件记录；先显示图标，再显出文字，停留后淡出。末条图标保留为行动日志入口，菜单入口及L快捷键仍打开同一窗口。
- 敌方行动提示位于战场顶部中央，仅显示橙色“敌人 · 行动”标题；详细结果由右侧即时记录播放。记录沿 `CombatFeedback.play` 消费已提交 View 的新增日志，敌人实例与动作序号经 `CombatFeedback.enemy_key` 关联，在 `EnemyFeedback._next` 展示该动作时开放其结果；跳过展示开放剩余记录，不重复结算。纯计算日志仍收在详细记录中。
- 敌方每一步由行动者的立绘演出（`ui/enemy_feedback.gd`），画面在命中时振动；没有底色、方框或连线。
  - 档位：`ui/combat_feedback.gd::steps` 给每步写 `band` 与 `pieces`。种类归档只有 `ui/combat_feedback.gd::MOVES` 一张表：自身（原地抬高并略放大再落回）、落空（探出一点就退回）、加固、上锁、施加、整套、捕缚（前移再回原位，命中时振动）、收押（只振动：提交后先换成收押页，页上没有敌人立绘）。自身档的步骤改了束具就按施加演，`unseen` 除外，动作不透露被隐藏的内容；表外种类有束具变化按施加，没有按自身。
  - 命中：`ui/combat_feedback.gd::landed` 只读记录的结构化字段与步骤部位；`LANDED_ALWAYS` 列出只在生效后才记录的种类，`LANDED_BY_VIEW` 列出记录不带束具字段的种类，后者比对提交前后 View 的束具或紧度，同次提交的其它记录已点名的束具不算，点名复合束具的根件即包含它的全部组件（按 View 条目的 `root_id`）。自身档除点名的束具外只认 `LANDED_SELF` 的字段：这一步里主角高潮也会推动捕缚进度，那不是敌人改了束具。不读句子。命中类档位没有依据就按落空演，闪避抵消也是落空。
  - 数值：距离、振幅、次数、时长、连续步骤的比例与总倍率 `ENEMY_FORCE` 都在 `ui/battle/battle_motion.gd`，由 `ui/battle/battle_motion.gd::enemy_move` 与 `ui/battle/battle_motion.gd::enemy_way` 给出；时钟以 `ENEMY_STEP` 为一步，随「敌方行动展示速度」同比缩放。一步施加多件时振幅逐件加大、封顶，达到 `many` 件改为多次。
  - 同一敌人紧接着的步骤按 `ENEMY_REPEAT` 减小前移与振幅，至多振动一次，时长取 `ENEMY_REPEAT_STEP`，与第二步的减小比例相同；换一名敌人恢复全幅与全长。
  - 只移立绘 `EnemyArt_<id>`，意图、生命与状态留在原位。移动期间其它敌人组的 `z_index` 临时加 1，立绘从邻人身后经过；前沿不越过人像右缘加 `ENEMY_HERO_GAP`，超出就截短。已随这次提交离场的敌人没有立绘，只振动。
  - 振动经 `ui/main.gd::_impact_feedback` 进入 `ui/impact_feedback.gd::play`，不另有第二处。
  - 「跳过展示」位于区划 `skip_show`；该处与顶部标题相交时（触屏列）移到标题左侧。跳过在同一次调用内还原立绘的位置、缩放、层次与画面偏移（`ui/enemy_feedback.gd::finish`、`ui/impact_feedback.gd::settle`）。
  - 减弱动效：不移、不放大、不振动；行动的敌人整步带一圈静止描边（`enemy_fx.action_ink`，宽 `ENEMY_OUTLINE`），步骤时长不变。
  - 最后一步之后，这次提交改了束具就接着演出变化（见「拘束变化演出」）；没有变化时标题停留片刻后结束。
- 即时层独立于场景重建，最多保留6个显示节点；普通重绘不重播，按日志索引去重。换场、重新开始、读档回退或返回主页清理队列；战后整备保留本场未播完的结果。收押或试炼结束时，最后一次提交的记录播完并淡出后隐藏，进入监狱等下一页面清理。文本层不拦截战场输入，只有日志图标接收点击；完整抽屉覆盖即时层。演出拘束变化期间即时层隐藏且停表（`ui/battle_feed.gd::hold`）。
- `show_log → _log_drawer` 只读展示 `view.action_log` 的角色、回合与行动结果；原 `view.logs` 最近记录收在“详细记录”折叠区。
- 复用单一抽屉及遮罩，支持返回菜单、关闭与 Esc；遮罩点击只关闭窗口，不触发背后的行动。查看日志不改状态、随机、手牌或场景实例。

```mermaid
flowchart LR
  Commit[提交后的 View 日志增量] --> Feedback[CombatFeedback.play]
  Feedback --> Feed[battle_feed: 排队 / 去重 / 六条淡出]
  Feedback --> Enemy[enemy_feedback: 顶部行动名 / 立绘动作]
  Enemy -->|命中| Shake[impact_feedback: 画面振动]
  Enemy -->|当前动作开放记录| Feed
  Enemy -->|最后一步之后，束具有变化| Changes[restraint_picker: 拘束变化演出]
  Feed -->|图标点击| Log[既有 show_log 抽屉]
```

验证入口：`tests/enemy_feedback_ui_cases.gd::live_feed` 覆盖真实结束回合的播放顺序、尚未展示的敌方结果、跳过、去重、淡出、日志点击及重开清理；`run` 验证紧凑标题、由行动者的立绘演出与一批多件只命中一次。`step_motion` 覆盖施加、蓄力、落空与加固各自的位移、振动与逐位还原，`step_force` 覆盖种类归档、命中依据与多件加力，`repeated_steps` 覆盖连续步骤减弱、振动间隔与总时长，`covers_nobody` 覆盖多名敌人的层次与人像前的截短，`skip_restores` 覆盖振动最大时真实点击跳过的同帧还原与按钮位置，`reduced_motion` 覆盖静止描边。

### 共享目标查询（`ui/target_queries.gd`）

- 承接：身体／区域定位、身体装备归并、按牌筛选身体目标、单件自动选择、拖放数据解析与装备目标筛选，
  以及快捷解除的牌面／版本／精准目标选择。解除模式列表**只在共享模块定义**。
- `main`、`drag_targets`、`quick_release_bar` 保留原 UI 入口、提示与提交；已有回调调用的薄入口转给共用查询，
  不保留另一份筛选算法。
- 方法语义分别保持：
  - 身体显示按物理目标＋牌面归并，优先可用候选但**保持原目标位置**；
  - 通用拖牌按原手牌目标和精准槽去重，保留首项及自身目标；
  - 自解火球、自由面与部位层没有可用项时保留**首个不可用原因**（`ui/target_queries.gd::first_usable` 默认策略）；
    行动栏取项走 `first_usable(offers,"last")` 的末项拒绝回退；
  - 「以束具为目标」的行（`ui/target_queries.gd::release_offers_from`）只收 `target` 为束具 id 的行（束具 id 集合只由 `ui/target_queries.gd::restraint_ids` 从 `view.body_groups` 各组的 `targets` 键派生），不含捕缚等混合目标（`ui/target_queries.gd::MIXED_TARGETS`），也不含指向身体部位的道具行（它们照旧走部位层）；同一件多行时按原次序取首条可用行，全不可用取首条原因；显式选择的装备不可用或不存在时不改投别件；
  - 牢门开锁只随原拘束面载荷加入，火球沿原候选，旧版本继续拒绝。
- 拖放载荷的 `version` 由**显示侧**刷新（`ui/main.gd::_sync_drag_versions`：`present`／`render` 落地后遍历 `card_buttons` 与 `candidate_buttons` 的存活节点——手牌卡面、行动瓦片、体态瓦片、部位层的点击使用格等——原地改 `drag_payload`，同 `_refresh_card_face` 的保活刷新方式）：
  一个在版本自增前构建、却仍活在界面上的按钮，其载荷在每次展示落地后追平当前 `view.version`，之后发起的拖拽便带当前版本；
  **拖拽开始时不再改载荷**——手写的过期载荷、以及拖拽期间发生的状态变化仍被拒：接收器与拖放字段都比对当下的 `view.version`，拒绝时按当次原因为「目标已离场或行动已失效。」或「行动已失效，请重新选择。」（既有断言按子串 `行动已失效` 判读），提交时 `expected_version` 取该载荷版本。

### 只读投影与显示数据

- 卡牌确认及装备操作预览由只读 `ReleaseView` 从正式候选投影：耐久前后值、实际减少量、紧度变化、
  开锁或解除结果；锁倍率、紧度倍率、目标倍率、堆叠及部位衰减以红字短提示展示。
  包含已投影的固定工具伤害与魔法附成功条件；限制项圈只显示开锁／取下，不把内部生命周期值显示成耐久。
  默认不展开公式，原完整效果仍可折叠查看，机械日志保留。
  `ReleaseView.layers` 在 `covers`（外层名称）之外另投影外层 id `cover_ids`，与 `covers` 同序同长、逐项对应同一件外层；只读，只供脱缚选择界面把被压的件归到外层框（读者只有 `ui/main.gd::_restraint_frames`），不作判定。
- 立绘与身体栏共用 `EquipmentPortrait.uses_fixed_portrait`：只读取既有 `view.character_id` 与固定立绘偏好；
  保留角色 2 固定立绘、角色 1 可切换偏好及原按需刷新语义，不新增角色规则或投影字段。
- 精简视图的唯一构造点是 `EquipmentPortrait.snapshot`，与外观字段的消费方一起维护；
  arena 只领取这份独立显示数据，不保留完整 View 或候选；`composite_portrait_layers` 由同一构造派生。

### 场景结构

- 共享视觉令牌集中于 `ui/visual_theme.gd`：深灰底与细分隔线承载常驻信息，金色强调主要操作，青色保留资源、焦点及可交互状态。`button_style` 统一派生普通、轻量及主要操作的悬停、按下、禁用与键盘焦点样式；`style_button` 应用同一套样式，不改变按钮的候选与事件。
- 顶栏采用轻量导航，左侧立绘列使用连续底色；行动轮盘不设底板，只有圆钮、圆钮旁的「行动」、名字条与连线，结束回合使用金色胶囊按钮。共享窗口保留不透明底色与阴影，避免内容叠在战场上难以阅读。可读性与色彩层级依靠实际窗口人审；交互沿既有 UI 套件验证。
- 左侧是立绘列（`ui/battle/battle_metrics.gd::regions` 的 `portrait_column`，宽 360）。立绘列本体占过渡区域 `portrait_transit`（x=0—360、y=64—692，下沿是非战斗页左栏资源框的上沿）：装备立绘按高度受限缩放铺满，
  右上角「+」按 `body_plus` 相对立绘列左上角的偏移放在本体内；快感行、捕缚行在本体底部（行高取 `vitals` 的一半）。
  底部控件都在立绘列右侧（见「魔瓶与存取」），本体以下是空的。
  以上只在战斗场景（本次绘制注册了舞台人像拖放目标 `actor_targets.hero`）成立；地图、事件、宝箱、商店侧栏与监狱检视等非战斗页
  保留原左栏：立绘坞占 `side_dock`，放装备立绘（整幅是一个入口按钮 `PortraitEntry`）与四区角标 `BodyBadge_<区域>`（件数、严密度、新拘束提示点），不显示「+」；其下仍是 `ui/main.gd::_build_resource_bar`
  建的左栏资源框 `MainResourcePanel`（快感、魔力、捕缚）与工具框 `ResourceToolsPanel`。
  部位层占 `overlay` 并截去立绘列（左边从 `portrait_column` 右沿起），不盖立绘列；矩形由 `ui/main.gd::_body_overlay_area` 选取，行高取 `hit` 令牌。
  身体入口打开的层与行动轮盘不同时显示：打开任一个先收起另一个。

```mermaid
flowchart LR
  View[既有只读 View] --> Body[body_sidebar.tscn / configure]
  View --> Bottom[main._bottom_controls]
  Body --> Frame[立绘列与左列底部控件]
  Bottom --> Frame
  Frame --> Input[指令路由与版本提交入口]
```

几何只由原场景及底栏编排写入；本调整不新增状态、候选、判定或规则写入点。

- `ui/shell/game_layout.tscn` 保留背景及当前使用的立绘；`header.tscn` 与 `body_sidebar.tscn`
  承载顶栏、身体栏静态布局；`ui/elements/` 中的 arena、enemy_group、equipment_portrait 场景管理角色展示。
- 主界面继续负责正式提交（指令路由）和页面编排。

### 界面状态（纯 UI，不进 GameState／存档）

- 身体入口打开的层（部位层或脱缚选择界面）的模式由既有显示态派生，不另存字段（`ui/main.gd::_body_overlay_mode`）：
  演出拘束变化时（`ui/main.gd::restraint_show` 非空）恒为脱缚选择模式，先于下列各项（见「拘束变化演出」）；
  非卡牌来源（挂钩）选部位为选部位模式（`player_pick`），
  选中以身体／装备为目标的牌为选牌模式（`show_body` 且 `selected_card`）；没有选中的牌时 `show_body` 一律为脱缚选择模式，不以束具为目标就是只查看（见「主动查看」）；都不成立即收起。
  选中的牌或停放的火球（`ui/keyboard_input.gd::fireball_source`，由 `ui/keyboard_input.gd::selection` 派生、不另存字段，先于只查看判定，版本已换时收起而不是转为查看）以束具为目标（`ui/main.gd::_restraint_offers` 对 `ui/main.gd::_restraint_source` 非空）时为脱缚选择模式 `restraint`，取代选牌模式（火球停放时点「+」因此直接进入）：
  「以束具为目标」只经 `ui/target_queries.gd::release_offers`（牌来源读该牌的 `card` 组行，火球来源读一次 `drag_facts`，徒手来源 `{kind:"manual", version}` 与只查看的来源 `{kind:"inspect", version}` 读一次 `manual` 组；每种来源只读自己的组，互不混入；来源版本与当前 `view.version` 不符时没有行。读出的行连同 `ui/target_queries.gd::restraint_ids` 派生的束具 id 集合交给 `ui/target_queries.gd::release_offers_from` 过滤、按束具去重；连接件（`ui/target_queries.gd::link_ids`：身体组 `links` 里的链接绳 id）按（束具、端点 slot）去重）判定，`ui/main.gd` 里唯一调用处是 `_restraint_offers`；
  进入唯一入口 `ui/main.gd::_open_restraint_pick`（点选回落、键盘选牌、拖到战场松手、轮盘的「解下」都经它；徒手来源 `{kind:"manual", version}` 的进入与关闭见下文「徒手解下」；火球来源 `{action_type, form, version}` 的进入见下文「火球术 · 自解」；来源不以束具为目标时不写任何字段并返回 `false`；不发指令；只查看不经它，由 `ui/main.gd::_open_body_overlay` 打开），呈现者 `ui/battle/restraint_picker.gd` 只由 `ui/main.gd::_body_overlay_sync` 配置：
  居中立绘、身上每件束具一个指示框（可选、有判定不可选、指不到三种，只查看时另有一种 `view`；有判定不可选与指不到为灰框，原因取该行 `reason` 或 `Game.target_refusals`；连接件每端一个框，灰端原因按端取 `Game.target_refusals` 的 `ends` 键 `<连接件 id>|<slot>`（`ui/battle/restraint_picker.gd::_entry`，键经 `ui/main.gd` 交入的 `core/card_effects.gd::link_end_key` 拼写））、靶环与两段折线引线、按耐久的描线（`ui/battle/durability_stroke.gd`）；
  连接件每端一个框（`ui/main.gd::_restraint_frames`：框 id 为 `ui/target_queries.gd::link_frame_id`，框名「束具名·部位名」，行到框的唯一映射是 `ui/target_queries.gd::release_frame_id`：卡牌行恒带 slot，归该 slot 所在的一端，点哪端提交哪端的行、波及按该端落点结算；火球自解行不带 slot、作用于整件，两端的框都携带它，可选与否、原因、费用与预览两端相同，点任一端提交同一条指令一次）；复合件与其它束具仍一件一框。版面只由纯函数 `ui/battle/callout_layout.gd::layout` 给出：全身件数（连接件每端计一框）不超过 14 时每件一框，只有被外层压住、这一下点不到且压住它的外层在同部位有框的件叠在该外层框后面（同部位多件外层时归最外面一件；归属 `host` 由 `ui/main.gd::_restraint_frames` 求出）；超过时每个部位只露部位内次序第一的一件，其余叠在它后面；两种叠放同一样子：露出框后面垫一张同尺寸的后框（可选框的后框底 `restraint_pick.back`、边 `restraint_pick.edge`，灰框的见下文），两侧都向右下错开（`ui/battle/callout_layout.gd::STACK_SHIFT`），露出的右边与底边只表示下面还有件、不写字；「+n」是前框右上角的小标签（`ui/battle/restraint_picker.gd::count_rect`：底 `restraint_pick.count_bg`、边 `restraint_pick.edge`，画在前框与框名之上，不出槽；n 为叠在该框后面的件数，颜色取被藏各件紧度最高一档 `restraint_pick.tier_3`／`tier_2`／`tier_1`／`tier_0`），带标签的框名称区左右等量收窄让开标签，名称仍居中；触屏某侧放不下时只折最挤的部位。先放连接件（两端各一框、同侧相邻、不折叠；连线在两框外侧：折线两端落在两框画出的外侧边、各自槽中线上，竖段在槽外 `gap_m`），部位按锚点 x 分左右并取平（左侧锚点 x 不大于右侧）；每侧按框数取一套固定的弧形模板（上下均匀、左右错落、两侧不同），框为圆角，画出的大小只分桌面与触屏两档、与状态、叠放、连接件端和选项卡无关（`ui/battle/callout_layout.gd::DRAWN`）；这一下能解掉的发光，其余可选的普通，其余灰框（前框底 `restraint_pick.blocked_frame`、边 `restraint_pick.blocked_edge`、后框底 `restraint_pick.blocked_back`，其引线与没有可选框的部位的靶环同取 `restraint_pick.blocked_edge`；这组中性灰只在默认表定义、各角色相同，按原值显示；耐久描线仍乘 `drag.blocked_tint`，框名仍用 `text.muted`；取色只经 `ui/battle/durability_stroke.gd::frame_colours`）；点击区是固定大小的槽位，不随状态变；前后框合起的外缘（`ui/battle/callout_layout.gd::frame_rects`，不叠时即前框）在槽内竖直居中，朝人像一侧的边落在原接点；引线第一段自该边水平、第二段斜向部位锚点上的靶环，折点按模板固定，互不交叉、不穿框（只有两端分在两侧的连接件可能例外）；同一部位的多个框共用一个靶环。框还避让本次选择中被抬起的混合目标：`ui/main.gd::_body_overlay_sync` 把它们的画布矩形（按所在滚动容器裁到可见部分，由 `ui/main.gd::_restraint_avoid_rects` 取得；所在容器排版后矩形变化时再同步一次）交给 `layout`，矩形够到的那一侧扣掉它上下各 `gap_s` 的竖向区段，该侧容量随之变小，取平按两侧容量之比进行，行只排在剩下的空档里，所有框的点击区与这些矩形至少隔 `gap_s`；没有混合目标时传空，版面与不避让时逐字段相同。放不下时仍走折叠与按区分页（桌面因此也可能分页）。只在放不下时按区分页，区页签在打出的牌下方纵排，当前页的页签用按下样式（与身体详情层当前区域页签同一外观，只经 `ui/battle/body_overlay.gd::style_region_tab`）。悬停带「+n」的框、触屏长按该框或键盘焦点落到该框或被藏的件，打开覆盖层：其余画面压暗，选项卡自该框后面向下滑出（下方放不下向上；鼠标两向都不够时排两列，触屏层内拖动查看），该框原位不动，不重排其它框；收起的判定当帧完成，状态只由 `ui/battle/restraint_picker.gd::_set_expanded` 写；画面随后只作演出（`ui/battle/restraint_picker.gd::_start_fold`）：选项卡自当前位置收回宿主框后面，压暗淡出，留下的画面不接指针、不占焦点，再次打开、按下或重建即刻清掉。由指针收起（鼠标移出停留区、按在停留区外或层上空隙、触屏点外，同一入口 `ui/battle/restraint_picker.gd::_pointer_close`）时，键盘焦点若在被收起的选项卡上就落回宿主框，不重开覆盖层。动效的时长、延迟与缓动只取自 `ui/battle/battle_motion.gd`，都先快后慢：入场共 `ui/battle/battle_motion.gd::ENTER_SECONDS`（同侧逐行错开，引线自靶环描出，框自引线接点弹出并略微过冲，耐久描线随后描出；只在界面打开后第一次建框时播放，之后的重建当帧到位，入场中途的重建沿用同一时钟）；悬停或聚焦时该部位靶环脉动、引线上有流光点；选项卡自宿主框后面逐张滑出，每张 `ui/battle/battle_motion.gd::SLIDE_SECONDS`，末张至多晚 `ui/battle/battle_motion.gd::SLIDE_SPAN` 起步，压暗在 `ui/battle/battle_motion.gd::DIM_FADE` 内淡入；平时各框轻微浮动（打开覆盖层的框与选项卡不浮动）。动效只改框的画面子节点 `RestraintFrameArt`、描线与引线层的描出和整幅画面的透明度，点击区从第一帧就在终位，期间照常接受点击；任何按键或按下先让进行中的画面到位（`ui/battle/restraint_picker.gd::_settle`），再照常判定一次；减弱动效（`display_settings.reduced_card_motion`）时第一帧即终态、覆盖层当帧打开与收起、不留残留画面，不浮动不脉动无流光。部位内次序只经 `ui/quick_release_bar.gd::_ordered_equipment`（与快捷挣脱栏同一入口）；
  单击可选框经指令路由提交（只在此处扣费），灰框只显示原因（触屏长按任一框只看详情，不退出、不提交）；Esc、右键、点压暗层（`ui/battle/battle_filter.gd`，开合只经 `ui/main.gd::_battle_filter_sync`）或左上角打出的牌退出，经 `ui/main.gd::_dismiss_top_layer`。界面打开时压暗层取 `filter.dim`，整手手牌着色取 `hand.restraint_tint`（比其它手牌着色更暗；唯一写入点 `ui/main.gd::_hand_apply_card`，由 `ui/main.gd::_hand_presentation_key` 末位的界面开合位触发逐卡重应用），关闭即恢复。压暗层盖住整张画布；除立绘、靶环、引线、框、打出的牌、手牌与混合目标外，原先画在压暗层与抬起的手牌（`z_index` 200）之间的控件（行动轮盘的圆钮、详情列、行动日志入口「≡」）降到压暗层之下并不接收鼠标，点它们等同点压暗层空白；打开期间这些控件的 `z_index` 由 `ui/main.gd::_battle_filter_place` 写，打开期间重建的也落在压暗层之下；圆钮所在容器平时的层序也由它写，行动日志入口平时的层序由 `ui/battle_feed.gd::_ready` 写；混合目标由 `ui/main.gd::_battle_filter_raise` 抬高；关闭时 `ui/main.gd::_battle_filter_sync` 经 `ui/main.gd::_battle_filter_restore` 还原 `z_index` 与鼠标行为；抽屉、弹窗与词条说明层序不变。只有一件可选束具时预先聚焦（是连接件时取它按框次序的第一端），再点才提交。
  可选框的详情为行文案与费用，解除行另附数值前后对照（行的 `release_preview.headline`）。悬停、触屏长按或键盘聚焦框或选项卡时，详情框的位置在固定次序的候选位里逐级取舍。候选位：框（选项卡）背向人像的一侧（顶对齐）、下方、上方（都与该框背向人像一侧的边缘对齐）、朝人像的一侧（顶对齐）；覆盖层打开时再加整个展开区（宿主框连同全部选项卡，滚动时取可见窗口）朝人像一侧之外、背向人像一侧之外（都与该框顶对齐）；间距与夹取范围与其它详情相同。逐级比较、不相加，每级小者优先：压该框（选项卡）的面积、压覆盖层已展示的其它选项卡（滚动时取窗口）的面积、压该部位靶环（脉动最大时的外沿）外接正方形的面积、该框整条引线（选项卡取宿主框的）在候选位外扩流光点半径后的范围内的长度、是否压到左上角打出的牌，最后按次序。因此有全空的位置时取次序里第一个（不压打出的牌者优先），只有全部候选都压该框时才压它，只有不压该框的候选都压选项卡时才压其它选项卡，候选都不全空时可能碰到靶环或引线；压到别的框允许。选位数据由 `ui/battle/restraint_picker.gd::_detail_place` 按布局矩形（不用浮动中的画面）求出，每类矩形一个键，绑定框 id 后作为详情条目的可选键 `place` 交给 `ui/main.gd::_show_term`；定位延后到打开详情的那次输入之后，由 `ui/main.gd::_position_term` 定位时才读取，鼠标悬停时由同一次输入随后打开的覆盖层因此已在其中；位置只由它经纯函数 `ui/battle/callout_layout.gd::detail_place` 求出，不交 `place` 的调用方位置不变（判据：`tests/body_layout_ui_cases.gd::restraint_detail_clear`）。
  预先聚焦存在展示字段 `ui/main.gd::restraint_focus`（框 id，取自 `ui/target_queries.gd::release_frame_id`：一般为束具 id，连接件每端为 `ui/target_queries.gd::link_frame_id` 的 `<束具 id>__<部位 id>`；空为无）：唯一写入函数 `ui/main.gd::_set_restraint_focus`（`ui/main.gd::_open_restraint_pick` 进入时、呈现者焦点移动时经交入的 `focus_changed`、`ui/main.gd::_close_body_overlay` 关闭时清空）；不进 `Game` 状态与存档；全量重建时呈现者按它恢复焦点。
  混合目标（`ui/target_queries.gd::MIXED_TARGETS`：捕缚、牢门）：来源同时指向捕缚（读该牌的 `card` 组行）或牢门（只经牢门接收器的同一入口 `ui/main.gd::_door_candidate`，由 `ui/main.gd::_restraint_door` 交入，取得可用行才算）时，`ui/main.gd::_restraint_mixed_targets` 列出它们；这些目标经 `actor_targets` 找到，留在原位、抬到压暗层之上（`z_index` 高于压暗层，关闭即还原，都在 `ui/main.gd::_battle_filter_sync`），压暗层对它们的矩形放行按下（`ui/battle/battle_filter.gd` 的 `holes`），框不压在它们上面（见上文避让）；单击捕缚条按捕缚行、单击牢门（`ui/main.gd::_prison_location_details` 的牢门按钮）按牢门行经指令路由提交一次；界面未打开或牢门未抬升时单击牢门不提交。
  选定后的演出：可选框经 `ui/main.gd::_restraint_choose` 提交，呈现者先改名 `RestraintPickerLeaving` 移出战斗布局；提交先于演出，在点击的同一次调用内落地；随后所选框描线在 `ui/battle/battle_motion.gd::LEAVE_STROKE` 内退回新值，整幅画面接着淡出，仍画着的覆盖层压暗在末尾的 `ui/battle/battle_motion.gd::DIM_OUT` 内淡出，满 `ui/battle/battle_motion.gd::LEAVE_SECONDS` 时自行释放；离场期间呈现者挂在 `ui/main.gd` 根节点（保持原全局位置，不随战斗布局重建），压暗层随派生模式立即关闭；离场节点的控件（含仍画着的覆盖层）都不接指针，也不再开合覆盖层；任何按键或按下立即结束并释放，这次按下照常送到下面的控件；减弱动效（`display_settings.reduced_card_motion`）或提交被拒时当帧释放，不离场；提交被拒（派生模式仍为脱缚选择：落地的提交会清掉所选牌与 `show_body`）时在同一次调用内经 `ui/main.gd::_body_overlay_sync` 把界面重建回战斗布局，压暗层不会单独留在画面上。
  显示的区域页签取所选部位所在区域、最新提示区域或第一个区域（`ui/main.gd::_body_overlay_region`）。
  火球术 · 自解（经己方人像进入）：火球停放时（攻击选择的唯一写入者是 `ui/keyboard_input.gd::park_attack`）选目标态的目标是可用的敌人行与己方人像——火球的自解行（`ui/target_queries.gd::release_offers_from` 对已读出的可用行）收成人像一个目标排在敌人之后，不逐件出现在目标轮换里；人像在至少一行自解可用时高亮，面板写「自身 · 可用 n件」，悬停或触屏长按人像只显示自解详情（行名、伤害与次数、可用件数）。单击人像、键盘轮换到人像按空格或 Enter、触屏点按人像、拖到人像松手（见下文人像认领）都进入界面，主动查看时详情卡的「火球术」键 `RestraintFireball` 单击以火球来源进入并聚焦该件（连接件取所查看的那一端），页面没有己方人像（`ui/main.gd::actor_targets` 无 `hero`）时点火球叶直接进入；进入不扣费、火球保持停放，打出的牌位置画火球叶图标（`ui/battle/action_icons.gd::icon`）。Esc、右键、点压暗层或打出的牌、安卓返回第一次只关界面，火球仍停放、敌人与人像重新高亮；第二次（含点战斗区空白与右键空白，`ui/keyboard_input.gd::_input` 转 `ui/keyboard_input.gd::cancel`）回到常态，各方式都经 `ui/main.gd::_dismiss_top_layer`；没有己方人像的页面第一次即回常态（`ui/main.gd::_close_body_overlay`）。提交落地时火球选择随界面清掉；被拒且视图版本未换时界面重建、火球仍武装；视图已换版本时界面与火球一并清掉，不留查看界面与压暗层；换版本、翻页、打开抽屉、选手牌等使火球选择失效的途径同样经 `ui/keyboard_input.gd::clear` 关掉火球打开的界面。
- 打开：点立绘列「+」（非战斗页为立绘入口或角标）、按 B（主动查看）；单击、按数字键或触屏再点一次身体目标牌（选牌，唯一入口 `ui/main.gd::_activate_card`，进入不发指令；只有一个部位可用时该部位预先聚焦）；
  点「使用挂钩」（选部位，唯一入口 `ui/main.gd::_open_player_pick`，数据为挂钩首行的拖放族意图，进入不发指令；没有可用挂钩行时按钮置灰并显示首行原因，`ui/main.gd::_rest_controls`）。
  拖动不打开详情层，也不显示部位落点：身体目标牌与进手后的道具牌拖到战斗区空白处（接收器 `BodyCardPlayArea`，`ui/drag_targets.gd::play_area`）或己方人像（接收器 `HeroDropTarget`，`ui/main.gd::_battle_scene` 放置，对牌经 `ui/drag_targets.gd::release_on_stage` 交给同一个战斗区接收器，悬停不显示拒绝提示）松手等同单击，经 `ui/main.gd::_activate_card`；只打敌人的牌没有战斗区接收器，松在人像上与空白处一样取消；
  拖动途中只有含以敌人为目标的行的牌画瞄准弧（`ui/drag_targets.gd::begin` 传给 `ui/card_interaction.gd::begin_drag` 的第二参数，由 `ui/drag_targets.gd::enemy_row` 判定），身体牌、自身目标与无目标牌不画，全部行被挡时同一规则；
  全部行都不指向敌人、且是自身目标或无目标的牌拖到战斗区（`SelfCardPlayArea`／`CardCastZone`，`ui/drag_targets.gd::begin`）松手即提交该行；
  拖动期间己方人像以落点高亮（`ui/drag_targets.gd::highlight`）标出生效范围，与落点无关（人的裁定，2026-12-17）：是否高亮只由 `ui/drag_targets.gd::acts_on_hero` 判定——姿势、「使用挂钩」、含身体类行或含不指向敌人与手牌的自身目标／无目标行的牌、带自解行的火球（`ui/target_queries.gd::release_offers_from` 对本次拖动已读出的全部行，可用与否都算），不看是否被接住、费用是否足够；以敌人或手牌为目标的牌与其它基础攻击（含没有自解行的火球）不高亮；
  人像高亮框即 `HeroDropTarget` 本身：取 `HERO_STAGE_RECT` 左右各内收 38、上加 24、下加 12，不贴头顶与脚底，下缘止于人像下方魔力条（y 520）之上（人的裁定，2026-12-18）；
  「使用挂钩」拖到页面主体区（`HookPlayArea`，同一矩形）或己方人像松手等同单击；人像只自行结算姿势与火球（`ui/main.gd::_hero_owns_drag`，只看数据形状；火球在至少一行自解可用时接住，松手经 `ui/main.gd::_open_restraint_pick` 进入脱缚选择界面、不发指令，悬停不弹拒绝提示，没有可用行时不接住，与空白处一样取消），对其它拖动（牌、挂钩）都交给本次拖动的战斗区接收器（`ui/drag_targets.gd::release_on_stage`）；
  松在敌人身上：该敌人有本次拖动的目标行时照旧按该行结算或给出拒绝理由；没有时，若本次拖动有战斗区接收器（`BodyCardPlayArea`／`CardCastZone`／`HookPlayArea`），经 `ui/drag_targets.gd::release_on_stage` 交给它，结果与松在战斗区空白处相同，悬停不显示拒绝提示（`ui/main.gd::_configure_enemy_drop`；人的裁定，2026-12-18）；没有战斗区接收器的拖动（只打敌人的牌、姿势）照旧拒绝；
  牢门、捕缚行等只有一个目标的接收器照旧松手即用；手牌区、立绘列与顶栏取消。
  「+」的详情类别为 `nav`（`ui/battle/detail_hint.gd::attach`），触屏点按即打开。
  拖牌或选牌高亮时，收起的详情层把各区与部位都映射到「+」：任一区有可用目标「+」即亮，全部不可用才暗（`ui/drag_targets.gd::focus_bodies`）。
  收起：「关闭」、牌栏「取消」、再按 B、Esc 或安卓返回键（先于菜单）、打开任一抽屉、成功提交；
  这些收起都经唯一入口 `ui/main.gd::_close_body_overlay`。点「+」另清理已有快捷键与长按结束回合的待执行状态，但与点角标一样保留键盘已选的牌及其目标（`ui/keyboard_input.gd::clear` 的 `keep_selection`）。
- 选牌模式里单击部位即选位，唯一入口 `ui/main.gd::_pick_player_part`（与选部位模式共用）：该部位对这张牌恰有一行可用即经指令路由提交（只在此处扣费）；
  多行在详情栏列出点击使用格 `EquipmentDropCard_*`，单击其一提交；没有可用行不提交，只显示该部位详情。
  一个部位的行只取 `ui/main.gd::_part_rows`（牌取该牌在部位上的行，非卡牌取该族在部位装备上的行；详情栏与其呈现键经 `ui/main.gd::_body_card_actions` 转调它），可用与否只按 `ui/main.gd::_usable_rows`；单落点判定另走 `ui/main.gd::_single_body_card_action`（`ui/target_queries.gd::single_body_card`，部位只有一件装备且该面恰一行时选中该行，不是行列表）；
  来源的行只经 `ui/main.gd::_source_rows` 读取；选部位模式每次同步（`ui/main.gd::_pick_usable_parts`，由 `ui/main.gd::_refresh_body_details_section` 读一次后交给呈现键、`ui/main.gd::_body_overlay_sync` 与重建后的键）与选牌入口列可用部位（`ui/main.gd::_card_parts`）都只读一次，再经 `ui/main.gd::_part_rows` 按部位筛选（选部位模式先把行按其槽位或目标分进各部位组的桶，每组只查自己的桶，耗时随行数而不随部位数×行数增长），呈现键与部位高亮共用，只有一个部位可用时该部位取得键盘焦点；选位条标题为挂钩地点、剩余次数与可接触部位（`ui/battle/body_overlay.gd::pick_title`）。
  选牌模式的部位按钮经 `ui/battle/detail_hint.gd::attach` 以 `target` 类连线：悬停、键盘焦点与触屏长按只显示该部位的装备与这张牌的各行（可用时费用、不可用时原因），不写 `selected_slot`、不提交；触屏轻点即选位。
  键盘数字键选中身体目标牌同样经 `ui/main.gd::_activate_card` 打开选牌模式，Tab／Shift+Tab 把焦点移到候选所在部位，Space／Enter 提交焦点候选（`ui/keyboard_input.gd::cycle`、`confirm`）。
- 各模式的底板都拦截点击，舞台上的控件不被穿透触发。
- 选中部位与选中物理 ID、选择界面的焦点与固定的详情卡、`card_faces`、提示区域（`expanded_body_regions`）等显示态。
- 立绘列与详情层的缓存只保存**显示字段与本层节点索引**；回调只保留稳定部位 ID。

```mermaid
flowchart LR
  Entry[「+」／B／选牌／挂钩] --> State[show_body · selected_card · player_pick]
  State --> Mode[main._body_overlay_mode 派生模式]
  Mode --> Sync[main._body_overlay_sync 详情层唯一写入点]
  Sync --> Overlay[ui/battle/body_overlay.gd 页签与部位]
  Sync --> Picker[ui/battle/restraint_picker.gd 选择与主动查看]
  Sync --> Index[main._register_body_buttons → body_buttons]
  Overlay --> Details[EquipmentDetails／EquipmentDropTargets 详情栏]
```
- 模态抽屉仍位于交互层最上方；显示时恢复原兄弟节点顺序，不能只依赖 `z_index`
  （否则 Godot 的鼠标命中可能先落到商店整页面板上）。

## 界面行为契约（逐区）

### 身体入口、区域与详情卡

- 身体入口归为头颈、手胸、臀腿、性器；乳头归入性器区域。展示实际层级，执行前突出前后数值，有明显衰减时标红。
- 常态（战斗场景）：立绘列只放装备立绘（只看，不是按钮）与唯一常驻身体入口「+」`BodyPlus`，没有四区角标文字与区域部位列表；非战斗页的立绘坞见上文「场景结构」。
  点「+」打开主动查看；有新拘束时「+」右上角显示提示点 `BodyPlusHint`。
- 部位层（选中一张以身体部位为目标、不以束具为目标的牌时打开）一次显示一个区域：顶部四个区域页签 `BodyRegion_<区域>`，页签下自左向右为详情栏、部位栏、牌栏。
  详情栏（`ui/battle/body_overlay.gd::detail_rect`）展示这张牌在所示部位的各行（只显示，不提交）、多行部位的点击使用格 `EquipmentDropCard_*`；
  目标格列数由详情栏宽度推出（每格最小宽 100，至多 5 列），目标多时换行，不撑宽详情栏（`ui/main.gd::_show_drop_targets`）；
  部位栏是该区的精准部位按钮 `BodySlot_<部位>`（注册进 `body_buttons`，其它区域的部位与别名指向对应页签；收起时战斗场景全部指向「+」，非战斗页指向该区角标），
  放在详情栏右侧。
  立绘列的立绘留在部位层左侧作为大图，不另建组合。
- 部位栏右侧是牌栏 `BodyCardColumn`（`ui/battle/body_overlay.gd::card_rect`），与详情栏同生同灭：显示该牌大卡面
  `BodyCardFace`（可翻面，只改这张展示卡）与「取消」`BodyCardCancel`。
- 同一区域同一物理目标只展示一次，覆盖位置合并；不同部位分别分组，**不构造跨部位的解除先后顺序**；
  区域件数按可见装备根去重，只作显示，不修改卡牌和遗物的计数规则。
- 同一精准部位按真实 `layer` 从外到内显示，覆盖者名称来自正式外层查询，连接和附属部件单独标识。
  该顺序只是物理展示：挣扎仍可能要求先处理紧度最高的内层，滑脱仍按其原有外层条件判定；
  原候选的可用性、具体阻止原因和风险保持权威。
- 详情栏宽 576（`ui/battle/body_overlay.gd::detail_rect`），长列表在栏内滚动；拖牌／焦点高亮沿用原按钮内边距，
  避免高亮时改变部位按钮高度。逐件的装备详情不在这里，见「主动查看」。
- 页签、部位按钮与目标格的命中区不低于 56；保留牌不进部位层，改在手牌上方的保留选择条（`RetainSelectionBar`）。
  粗粒度列里它的下沿落在能力区键上沿，内容增高时向上伸展，跳过键与说明排在牌的下方；桌面列左上角在 (384,420)。判据 `tests/display_ui_cases.gd::battle_metrics_geometry`。

### 耐久条与严密度显示

- 部位层的部位按钮底部显示最外层装备剩余耐久（`BodyDurability`）。按各接触点已排好的首件取最高层，同层取靠前的接触点。空位和无耐久装备隐藏细条；准确的耐久与上限在主动查看的详情卡上。
- 部位列表比栏高时在栏内滚动；普通刷新保留所显示的区域。
- 手胸、臀腿的正式 `restraint_degree` 及其上限 4 显示在部位层页签、主动查看的总览牌与非战斗页角标上，保留 0.5 等真实小数，
  不以向上取整的行动等级替代；头颈与性器没有现成的总严密度，不虚构数值，仍展示各件紧度。

### 魔瓶与存取

- 有战斗场景的页面（本次绘制注册了 `actor_targets.hero`）底部左侧自上而下是能力区 `OpenPowers`（只在战斗中）、能量 `EnergyMedallion` 与动态魔瓶 `ManaFlask`；瓶右一列是「存储 n」、「＋」`FlaskDeposit`、「－」`FlaskWithdraw`；抽牌堆、弃牌堆在手牌两侧。
  右列是结束回合（按钮内第二行小字写回合）与投降；离开整备、休息的流程键与投降同一位置，两者不同时出现。全部矩形取自 `ui/battle/battle_metrics.gd::regions`，不随文字与数值改变。
- 魔瓶表示现在能用的魔力：自瓶底到满线（瓶颈根部）是自身魔力占上限的份额，临时魔力是压在其上的另一种颜色，交界有一道暗线，层内有气泡。越过满线的部分先进瓶颈；超出上限的 25% 后瓶塞离口，其余沿两肩溢下，超出一倍时溢流最长。
  瓶身写自身魔力，有临时魔力时其上另写「+n」。存储只是瓶旁的「存储 n」，不画进瓶里。
- 魔力文字只有一种写法：`ui/main.gd::_mana_parts` 给出自身部分与「+」临时部分，魔瓶分两行写，资源条经 `ui/main.gd::_mana_text` 写成 `a+b/max`，没有临时魔力时是 `a/max`。资源条上临时部分同样另用一种颜色，到条尾为止。
- 魔瓶与魔力资源条（`MainMana`、`HeroMana`）的动画与每次刷新的末次写入归 `ui/main.gd::_show_mana`；资源条建立与就地更新在它之前由 `ui/main.gd::_resource_meter`、`ui/main.gd::_sync_stage_meter` 写。
  没有战斗场景的页面上的存储余额由 `ui/mana_flask.gd::build` 写，商店两个余额由 `ui/shop_screen.gd` 写。数值都经同一个格式函数 `core/game.gd::number`。
  填充与液面跟随数字动画（`ui/resource_feedback.gd::update_numbers`），文字与临时部分直接是提交后的数值；开启「减弱卡牌动效」时填充与液面也当帧到位，气泡静止。
- 「＋」「－」常驻，没有面板与开合状态：能否使用与原因只读 `flask` 事实行，次数只读 `view.mana_flask`。灰显时位置与大小不变，说明里写该行原因，有次数上限时另写本回合还可存取几次。点可用的键提交一次存取，数值、液面与资源条同帧更新；提交后指针或键盘焦点仍在键上时，说明按新的事实行重新显示。
  键跨提交复用，按下或显示说明时才取当前行（`ui/mana_flask.gd::_row`）；存取键只由 `ui/mana_flask.gd::transfer_key` 建。
- `ui/battle/mana_bottle.gd` 只绘制：数值与文字由 `ui/mana_flask.gd` 交入，液体只按 `ui/battle/mana_bottle.gd::layers` 画。
- 商店与没有战斗场景的页面不用动态魔瓶。商店付款胶囊用静态瓶图标，写「自身魔力 n」「魔瓶魔力 n」；其它页面在左栏工具框里用静态瓶图标、存储余额与「存入」「取出」两个文字键。
- 判据 `tests/mana_flask_ui_cases.gd::bottle_shows_current_mana`、`tests/mana_flask_ui_cases.gd::transfers_beside_bottle`、`tests/touch_ui_cases.gd::transfer_taps`、`tests/service_ui_cases.gd::flask_in_capsule`。

### 行动轮盘

- 战斗、整备、休息及监狱探索（`ui/main.gd::_action_rail_phase`）只常驻一个圆钮 `ActionMenuButton`（区划 `action_orb`，边长不小于令牌 `hit`，向画布内侧放大）；轮盘默认收起，收起时页面上没有类与叶的节点。
  圆钮左侧是「行动」二字（`ui/battle/action_tree.gd::CAPTION`，区划 `action_caption`，圆钮放大时随之左移）。它是圆钮的一部分：点它等于点圆钮，自己没有焦点与说明；轮盘打开的当帧隐去，收起的当帧与圆钮一起回到原位。判据 `tests/basic_attack_ui_cases.gd::action_orb_word`。
  呈现者 `ui/battle/action_tree.gd` 只放置、绘制并上报按压，几何只取自 `ui/battle/radial_layout.gd::layout`；行、文案、几何与回调由 `ui/main.gd` 交入。
- 点圆钮打开：圆钮移到区划 `tree_center`（画布正中），四周是类 `ActionCategory_attack`（攻击）、`ActionCategory_cast`（施法）、`ActionCategory_self`（自身）与 `ManualRelease`（解下）。类的方向固定，缺类留空位；除「解下」外，没有叶的类不显示。
  点类展开它的叶并换下已展开的叶；再点同一类收起叶。
  节点的命中圆直径取区划 `tree_hit`（桌面 88，粗粒度至少 112），画出的圆面是它的 `ui/battle/radial_layout.gd::VISUAL`；收起的圆钮不随它变大。
  中心不平移；命中圆与名字条都在区划 `tree_bounds`（整张画布四边各留 8）内，可以盖住手牌与右列按钮。各节点的命中圆与名字条互不相压：叶多时外圈先加大半径，再横向拉长，命中圆不缩、叶不丢。
- 打开时整张画布压暗（`filter.wheel`，黑色 65%；立绘、顶栏、手牌与行动日志入口都在其下），轮盘在压暗之上，抽屉与窗口在轮盘之上；四种相位相同。
  压暗与脱缚选择界面共用一层（`ui/battle/battle_filter.gd`），开合只经 `ui/main.gd::_battle_filter_sync`。它随圆钮移动淡入、随收起淡出，淡出期间不接指针；成功的提交（自身的叶也是提交）、进入选目标、拖动与换场景时当帧撤掉，正在淡出的也一样；按「解下」时当帧换成选择界面的压暗。
- 打开、收起与换类的结果都在按下的同一帧落地：节点、命中区、焦点与详情的锚点立即在终位。之后只有画面在动（`ui/battle/action_tree.gd::play`；时长与残影数值取自 `ui/battle/battle_motion.gd` 的 `TREE_*` 与 `TRAIL_*`，各段都先快后慢）：
  - 打开依次播放：圆钮从原位移到 `tree_center`（`TREE_MOVE`，期间原位留虚线圈，压暗同段淡入）；类与「解下」连同连线从中心展开（`TREE_INNER`）；有记住的类或打开了「默认展开行动」时，叶再从所属的类展开（`TREE_OUTER`）。移动中的节点带残影（`ui/battle/motion_trail.gd`）。
  - 点类：新叶立即从该类展开（`TREE_OUTER`），被换下或收起的叶留在原处渐隐（`TREE_CLOSE`）。
  - 用圆钮、点轮盘以外、Esc 或返回键收起：圆钮当帧回到原位，其余节点、连线与压暗渐隐（`TREE_CLOSE`）。渐隐的画面不接指针与焦点，同时最多一份。按下「解下」、成功的提交（自身的叶也是提交）、进入选目标（攻击与施法叶）、拖动、打开详情层与换场景时直接清掉，不渐隐；先前收起、还在渐隐的画面也在这时清掉。
  - 播放中按下鼠标、键盘或手指时，全部画面先落到终位，这次按下再按落地后的轮盘判定一次；移动指针、松开与按键的重复不打断播放。
  - 「减弱动效」打开时全部当帧落到终位，没有残影与渐隐；播放中打开则立即落地，再关闭也不补播。页面整体重建后轮盘直接停在终位，不重播。
- 落地后（`ui/battle/action_tree.gd::_stir`，数值取自 `ui/battle/battle_motion.gd` 的 `TREE_FLOAT_*` 与 `TREE_HOT*`）：可用节点的图标在圆面内轻轻浮动，各节点相位错开，变灰的不动；鼠标悬停、键盘焦点或触屏选中的节点连同名字放大并画在最上面，移开后缩回；触屏选中的叶在手指离开后仍放大，选中解除才缩回。减弱动效下不浮动也不放大，触屏选中的叶只保持悬停时那样的亮边，选中解除即消失。
  只改画面，命中圆、详情锚点与焦点不变。只有轮盘打开、没有被抽屉盖住、没有在拖叶、没有在播放、没有减弱动效时才逐帧运行；收起或打开减弱动效时当帧停稳，在盖住轮盘的设置页里打开也一样；停稳后触屏选中变化只重画亮边（`ui/battle/action_tree.gd::repick`），不恢复逐帧。
- 叶（节点名／去处）：
  - 攻击：每个攻击类型的每个形态各一片 `BasicAttack_<类型>_<形态>`，没有换形态的操作；
  - 施法：原角色为火球术 `BasicAttack_fireball_0`，小魔女为手、嘴、腿、精神的释放；
  - 自身：姿势 `Posture_<姿势>[_wall]`、向墙移动 `WallMove_toward`、深呼吸 `DeepBreath`、小魔女的四种预备 `BasicAttack_witch_<部位>_0`。
  只列当前姿势允许的形态（事实字段 `posture_available`）。攻击与施法叶显示所选敌人的行，任一目标可用即可用；预备叶只取所选敌人的行。
- 图标按图片里内容所在的圆放大到贴满圆面，超出圆面的部分裁掉（`ui/battle/action_icons.gd::FITS`、`ui/battle/action_icons.gd::placing`）；名称写在圆外正下方的深色条里，过长先缩字再省略，圆钮没有名称；叶的能量角标在左上，锁形标在右上；不可用时变灰并加锁形标。部位、伤害、成功率、耗魔、次数、风险与正式原因在详情里（`ui/battle/detail_hint.gd::attach`，叶为 `action` 类）。
  类变灰表示其下的叶都不可用，仍可展开查看原因；类的详情写这一类的用途。
- 按下叶（`ui/main.gd::_press_action_leaf`）：
  - 攻击与施法叶记录形态，收起轮盘并进入选目标（`ui/keyboard_input.gd::select_attack`），不提交；点中合法目标才提交一次；
  - 自身的叶立即提交自己的行一次，不选目标；提交成功才收起轮盘，被拒时轮盘与压暗不变；
  - 攻击、施法与姿势叶可拖到敌人或己方人像。拖动期间轮盘与压暗都透明且不接指针，落地后收起，取消则恢复原样；
  - 叶所属的视图版本已换时，三种叶都不生效：轮盘保持打开，不发指令。
- 打开、收起与展开的类是显示态，不提交、不进快照与存档，写入函数见 `docs/spec/battle-ui-dependencies.md`「写入面」。
  玩家手动展开的类在本场景内记住：下次打开直接展开它；手动收起（再点该类，或 Esc、返回键收起它）即忘掉；收起整个轮盘不改记忆；相位切换与重新开始清空。
  「默认展开行动」打开时全部叶始终显示，不读也不写记忆。
- 轮盘、详情层与选目标同时只有一个：打开轮盘先放下已选牌、详情层与停放的攻击。
  收起：再点圆钮；没有别的窗口在前时，用左键或右键点轮盘以外的任何地方，触屏轻点或长按也算，包括手牌、顶栏与右列按钮（这次按下只收起，不传给下面的控件；高潮中断的回合同样；滚轮不算；右键点节点照旧看它的详情）；用按键选牌；Esc 或安卓返回键先收起已展开的叶，再收起轮盘（唯一入口 `ui/main.gd::_dismiss_top_layer`）。
  成功的提交也收起轮盘，不论从哪里发出（自身的叶、结束回合键、盖在轮盘上的道具抽屉）；只在 `ui/main.gd::_submit` 的归一化段收，被拒的提交不收起。轮盘已收起、画面还在渐隐时，同一处把渐隐当帧结束。
- 键盘：圆钮获得焦点后，↓ 进入类，←／→ 在同一圈内移动，↓ 进入该类的叶（未展开时先展开），↑ 返回，Tab／Shift+Tab 依次经过全部节点，Enter 或空格按下。轮盘被抽屉盖住时这些键不作用于它：不移动焦点，不换类。
- 键盘选中攻击前只按投影行判断（`ui/keyboard_input.gd::can_arm`）：行动页、可建轮盘的相位、当前版本里该类型当前形态有姿势允许的行（可用与否都算），不查找叶节点。
  没有可选目标时，原因提示挂在该行注册的叶（`ui/main.gd::candidate_buttons`），没有注册的叶则挂在圆钮（`ui/keyboard_input.gd::attack_anchor`）；旧版本留下的选择直接清除。
- 非战斗相位：原角色保留火球术叶。有自解行时按下即停放火球并进入选目标（页面没有己方人像时直接进入脱缚选择界面）；没有行时该叶不可用，分别说明「需要炫火自解。」或「当前可用目标为0。」。小魔女此时没有施法类。
- 开合与换类只重建 `actions`、`posture` 两节，立绘与手牌节点保留；例外是打开时已选手牌、身体详情层或己方选择开着，这时先放下它们并整页重建（`ui/main.gd::_set_action_menu`）；开合还经 `ui/main.gd::_battle_filter_sync` 增删压暗层并调整层序；叶按内容比对，只重建变化的那一片。

### 徒手解下

- 「解下」没有外圈。按下即收起轮盘并以徒手来源 `{kind:"manual", version}` 打开脱缚选择界面（`ui/main.gd::_open_restraint_pick`），不扣费、不发指令。
- 身上有任何束具（装备、连接绳、项圈、特殊装备）就能打开，与有没有可用行无关；一件都没有时「解下」变灰并说明「没有拘束具」，按下不打开。
- 框与原因只读 `manual` 组的行：可用行为可选框；不可用行为灰框，原因取该行 `reason`；没有行的件说明徒手不能解（`ui/main.gd::_manual_refusals`）。解下后的数值取行的 `payload.after`；项圈按整件取下显示，不显示内部耐久。
- 单击可选框提交该行一次，界面随即关闭；只松一档的件留在身上，重新打开时显示落地后的耐久。Esc、右键、点压暗层、安卓返回键退出，不提交，也不改轮盘记住的类。
- 徒手来源只在打开时的版本有效：视图版本或相位改变时，`ui/main.gd::_expire_manual_pick` 在下一帧绘制前关闭界面，之后打开的是主动查看。

### 非战斗页的提示与道具

- 休息规则提示位于页面上方。
- 休息处选择页（开始休息之前）：标题「要做些什么呢……」与第一行选项之间常驻剩余时间，页脚不再重复；每行依次写名称、花费、效果。附魔页的标题下方同样写剩余时间，每个词条与选中后的小标题写明花费。
- 花费与剩余时间都由 `ui/time_caption.gd` 画成钟表图标加一行字。花费只写「N回合」，取奖励行或词条的整数字段 `turns`；附魔一行写普通到稀有的范围「2-4回合」，取 `turns_by_rarity`（`core/game_view.gd::reward_panel`）；含义由钟表图标与上方的剩余时间说明。剩余时间取视图的 `rest_left`。界面不从文字里取数。
- 顶栏「道具」打开背包。列表每行显示图标、名称、「使用」和「丢弃」，同名道具各占一行。打开时右侧显示所选道具的卡面，点图标或名称可切换详情，双面道具可就地翻面。「使用」将这件道具加入手牌。

### 得牌展示

页面没有画出牌面就进出卡组的牌，提交落地后由 `ui/card_reveal.gd` 弹出，一次提交弹一次；同时有多种变动时合在一页，每组下方标「获得」「变化」「移除」。

- 触发：休息的随机稀有牌；遗物拾取时加入的牌（`core/relic_effects.gd::gain` 的全部加牌处，含由它再得到的遗物）；事件效果 `card`、`transform_card`、`remove_card`（`core/room_events.gd::apply_effects`）。
- 不触发：玩家当场选的牌（休息选牌、战斗奖励、事件三选一）、商店买牌与删牌、扫描全能王的复制、附魔、战斗中的临时牌与进化，以及整个开局页（结果由 `ui/departure_screen.gd::result_cards` 画出）。
- 显示：遮罩铺满画布；牌面只经 `ui/main.gd::_display_card`，变化为旧牌、箭头、新牌。一行牌的排法 `ui/card_reveal.gd::row` 与开局结果页共用，放不下时只收紧间距，不缩小牌面。
- 时机：登记了得牌的提交收起已打开的抽屉，由 `ui/main.gd::_process` 调 `ui/card_reveal.gd::open` 弹出；接管、敌方行动演出（含拘束变化演出）、商店付款演出或其它抽屉在前时等它们结束。
- 关闭：左键单击（含牌面）、触屏轻点、键盘任意键（仅非安卓平台）与安卓返回键都只关闭，不传给下层；安卓上外接键盘只有 Esc 同样关闭，其它键不处理；悬停看词条、右键翻面不关闭。触发提交的那次点击或按键的松开不算。
- 动效：淡入 `ui/battle/battle_motion.gd::EXPAND`，先快后慢；减弱动效时直接显示；关闭无动效，淡入途中也可关闭。
- 待展示的牌 `ui/main.gd::card_notices` 是显示态，不进存档：关闭、回到主页、重新开始与读档都会清空，读档后不重弹。

### 捕缚条接收拖牌

- 立绘列的捕缚行 `GuardBindTarget`（标签、进度条、数值整行）接收挣扎／滑脱等具有正式捕缚目标的牌，经 `ui/main.gd::_guard_bind_drop_target`
  复用当前候选和版本校验，拖牌时高亮并显示原伤害预览；命中区不与左列底部控件重叠。
- 详情栏列出点击使用格时，顶部另有捕缚行 `OverlayGuardBindTarget`，复用同一接收函数 `ui/main.gd::_guard_bind_drop_target`。
- 错误牌面／不支持的牌／旧版本保持拒绝；移除捕缚后同时移除接收区；原选牌后点击捕缚也可用。

### 主动查看

- 「+」、非战斗页的立绘入口与角标、B 键打开同一套脱缚选择界面，来源为只查看 `{kind:"inspect", version}`。它由 `ui/main.gd::_restraint_source` 派生、不另存字段：`show_body` 打开，没有选中的牌、没有徒手来源，也没有能以束具为目标的停放火球。版本恒取当前 `view.version`，情况变化不会关掉它。有身体入口的页面都能打开，不画身体层的启程页按 B 不打开（`ui/main.gd::_has_body_layer`）；打开、查看与关闭不扣费、不发指令，身上一件也没有时照样打开。
- 框与其它来源同一份数据（`ui/main.gd::_restraint_frames`）、同一版面与次序，差别只有五处：
  - 一律不灰（分级 `view`），能不能解不影响外观；
  - 上了锁的件在框左上角显示锁形标 `RestraintFrameLock`；
  - 靶环只在悬停或聚焦时显示；
  - 只有锁、没有耐久的件（限制项圈）不画耐久描线；
  - 单击、触屏点按、空格或 Enter 只在该框旁固定它的详情卡 `RestraintDetail`，永不提交。再按同一框收起，按另一框换过去，同时至多一张。
- 详情卡（`ui/battle/restraint_detail.gd`）依次写名称、覆盖的全部部位、层次与材质、锁（已上锁、可上锁、无锁）、耐久（或「无耐久」）、紧度（或「无紧度」）、外层覆盖、共享耐久、牌的状态与装备说明，都取自 `view.body_groups` 的装备条目；放不下时在卡内滚动，键固定在下方。位置与悬停详情同一套选位（`ui/battle/callout_layout.gd::detail_place`），并始终让开总览牌。
- 详情卡的键，用语、费用、结果与原因都取行自己的字段，界面不判定：
  - 「解下」`RestraintRelease`：该件有 `manual` 组的行才有。可用时写费用与结果，按下经 `ui/main.gd::_restraint_choose` 提交这一行一次，与轮盘「解下」里单击该框相同，成功即关闭；不可用时变灰，原因写在键下。
  - 该件没有行时不画键；只有规则层此刻开放徒手（`ui/main.gd::_bare_hand_open`：`core/game.gd::command_tail` 为真且不在驷马缚恢复）才写徒手不能解的原因 `RestraintDetailRoute`。不能徒手解的页面，以及高潮、连锁出牌未结束、正在选保留手牌、驷马缚恢复时两者都没有，只供查看。
  - 「火球术」`RestraintFireball`：该件有炫火自解行才有。按下换成火球来源并聚焦该件，不提交、不扣费。
- 左上角打出的牌的位置换成总览牌 `RestraintPlate`（`ui/battle/restraint_summary.gd`，矩形取 `ui/battle/callout_layout.gd::plate_rect`，放不下时牌内滚动）：「教程」`RestraintTutorial`、「关闭」`RestraintClose`，四区各一行 `RestraintRegionLine_<区域>`（名称、件数、严密度，严密度到 3 标红），没有束具的部位合成一行「自由」；一件都没有时这一行改写「身上没有拘束具」；休息房另写只能使用卡牌拘束效果。
- 放不下一屏时按区分页：总览牌上有束具的区域行换成页签 `RestraintRegion_<区域>`，译文比页签宽时字号收到放得下、牌宽不变，每件在自己区域的页上；两端分属两区的连接件在两页都画出，键盘只在各端自己的那一页停。先开最新提示的区域，没有提示时开默认区域（`ui/main.gd::_body_overlay_region`）。
- 键盘：←／→ 与 Tab／Shift+Tab 走同一圈，前后两个方向都逐件经过，叠在后面的件也在内；固定着详情卡的框之后接着走它的可用键；分页时越过一页两端翻到相邻页，走完一圈每件恰好一次。空格与 Enter 固定或收起该框的卡，焦点在键上时按下该键。
- 情况变化后（`ui/main.gd::_body_overlay_sync` 每次同步）详情卡跟着更新；该件不在了只收起卡，界面留着。
- 收起分两步：Esc、安卓返回键、右键与点压暗层先收起详情卡，没有卡时才关闭界面。「关闭」、B 与战斗场景的「+」一次关掉两者（「+」在压暗层下仍可按）；打开任一抽屉（含教程）也一次关掉。
- 固定的卡存在显示态 `ui/main.gd::restraint_pinned`（框 id，空为无；唯一写入函数 `ui/main.gd::_set_restraint_pinned`），不进游戏状态与存档；整页重建后据它恢复，来源不再是只查看或界面关闭即清空。
- 判据（都在 `tests/body_layout_ui_cases.gd`）：`look_frames`（框、总览牌与打开关闭）、`look_detail`（单击只看）、`look_release`（解下与轮盘一致）、`look_follow`（跟随与消失）、`look_view_pages`（不能徒手解的页面）、`look_pages`（分页与键盘）、`look_words`（三种语言放得下）。

### 拘束变化演出

敌人行动完以后，这一次提交若改了束具，就用拘束界面自己演出变化，再回到战斗。没有变化时完全不出现，敌方行动照原样收尾。

- 触发：只有一处比较 `ui/battle/restraint_changes.gd::between`，由 `ui/combat_feedback.gd::play` 每次提交调一次，输入是提交前后的两份 View。它逐框（框 id 与脱缚选择界面相同，连接件每端一框）比较装备条目，只读条目与 `guard_bind`，不读日志、句子与规则。
  - 算变化：多一件、少一件（复合件按组件计）；上锁状态变了；紧度变了；捕缚进度升高。
  - 不算变化：只有耐久变了。同一次提交里另有变化时，这一件的描线照样走到新长度，但不写短标。
  - 同一次提交里多名敌人、多轮行动合成一次净变化。
- 相位：提交后处于战斗、战后整备或奖励（`ui/combat_feedback.gd::CHANGE_PHASES`）时演出；收押与试炼结束不演。
- 画面：脱缚选择界面的第四种来源 `{kind:"changes", version}`（`ui/main.gd::_restraint_source`），框与只查看同为 `view`，没有详情卡、键与页签，不能选，也不接指针与焦点。
  - 版面只排一次，用变化后的件加上被取下的件；整段演出里框的位置不变。先照改变前的样子出现，没变的框随后压暗，再逐件变化：新框长出；取下的描线退空后淡出，同部位的新件等它退完才长出；紧度变化时描线走到新长度，旧长度留一道细线与一个刻度（`ui/battle/durability_stroke.gd::trace`）；锁形标落下或离开。
  - 压在原有外层下面的新件不另起框，外层框的「+n」变大，短标写出新件的名字；压住别人的新件自成一框，被它压住的也保留原框。
  - 每个变化的框上沿有一张短标：新增、叠加、上锁、开锁、加固、松开、移除；同时有两种时取排在前面的一种。左上角小牌按种类写件数；捕缚升高时捕缚条抬到压暗层之上走到新值，小牌写升高的量。
  - 框数超过 `ui/battle/callout_layout.gd::SPREAD_MAX` 时只画变化的框与压住它们的外层框，小牌末行写其余几件未变；变化的框仍然超过时才按区分页，自动翻。取舍只在 `ui/battle/restraint_changes.gd::on_show`。
- 时间：时间表与缓动都在 `ui/battle/battle_motion.gd`（`CHANGE_*`、`ui/battle/battle_motion.gd::change_seconds`），以标准步长计，随「敌方行动展示速度」同比缩放；标准速度下一页 2.2–2.9 秒，分页时不超过 `CHANGE_LIMIT`。时钟只有 `ui/enemy_feedback.gd` 一个，画面由 `ui/battle/restraint_picker.gd::play` 按给定时刻整幅画出，所以跳过、重建或跳帧都不会留下半截画面。
- 先后：在最后一名敌人的步骤之后、得牌展示之前。期间台词气泡不计时，演完仍有原来剩下的时间；即时记录隐藏并停表，演完接着走。
- 跳过：这次提交有变化要演时，点击任意处或按任意键结束眼前这一段（敌方行动 → 变化 → 战斗）；「跳过展示」、Esc 与安卓返回键一次结束两段。只认演出开始后才按下的键、鼠标与触点；被用来跳过的那一下，连同它的拖动与松开，都不再传给手牌与结束回合。看完或跳过，战斗页面相同。
- 减弱动效：从头到尾一张静图，新旧长度同时在图上，被取下的件半透明，时长不变。
- 开关：显示设置「拘束变化演出」（`ui/display_settings.gd::restraint_change_show`，默认开，缺键按开读），关闭后不比较也不演出。
- 显示态 `ui/main.gd::restraint_show` 只在演出期间非空，唯一写入函数 `ui/main.gd::_set_restraint_show`；不进游戏状态与存档，演出不发指令。
- 判据（都在 `tests/enemy_feedback_ui_cases.gd`）：`changes_compare`（哪些算变化）、`changes_open`（出现、时长与不出现的情形）、`changes_merge`（多名敌人合一次）、`changes_replace`（替换与框位不变）、`changes_stack`（叠放）、`changes_over_a_page`（超过一页）、`changes_bind`（捕缚）、`changes_press`（跳过与误触）、`changes_seen_through`（遮挡与指针）、`changes_order`（得牌、台词与记录）、`changes_capture`（收押）、`changes_still`（减弱动效）、`changes_languages`（三种语言放得下）。分页的自动翻页没有界面判据，靠人审。

### 束具次序

- 部位内次序只经 `ui/quick_release_bar.gd::_ordered_equipment`（脱缚选择界面与主动查看共用）：未被盖且可挣扎 → 被盖但可挣扎 → 不可挣扎；这一下能解掉的在前；剩余比例低的在前（可挣扎件按解后耐久，其余按当前耐久）；再按解剖序、束具 id；紧度档不参与排序。

### 场景拆分与按需刷新

- 场景拆分方向：`ui/shell/game_layout.tscn` 保留背景及当前使用的立绘；`header.tscn` 与 `body_sidebar.tscn`
  承载顶栏、身体栏静态布局；`ui/elements/` 中的 arena、enemy_group、equipment_portrait 管理角色展示；
  主界面继续负责正式候选提交和页面编排。
- 每次界面更新清理临时控件，不销毁仍使用的立绘。身体外观按实际显示字段比较；姿势、装备外观和固定立绘偏好
  改变时更新；固定立绘忽略不会改变图片的姿势／装备变化。
- 立绘列在同一界面连续刷新时复用，离开不需要它的页面时释放；「+」只建一次，提示点随提示集合更新，部位索引只在区域与部位 ID 变化时重建；非战斗页的角标只在键（区域名、件数、严密度、提示集合、语言、坞尺寸）变化时重建。
- 部位层与脱缚选择界面由 `ui/main.gd::_body_overlay_sync` 按派生模式开合；部位层的页签与部位只在
  `ui/battle/body_overlay.gd::presentation_key`（区域与部位显示字段、所显示区域、检查焦点、选部位模式及其来源与部位可用、语言）变化时重建。该键并入 `body_details` 节键，局部刷新命中时保留部位列表与其滚动。
- 精简视图（`EquipmentPortrait.snapshot`）是立绘与战场站姿的唯一显示数据来源；
  新增短／长单手套夹具检查两处底图、配套腿根切片及嵌套输入隔离。
- 装备材质立绘由 `GameView.portrait_materials` 汇总存活实体装备，随 `body_coverage.materials` 投影到两处共用组合器；外层关系复用装备查询，不在界面重算。部位存在最外层皮革装备时优先皮带图，否则皮革数量严格多于红绳时选皮带，红绳较多、相等或两者皆无时选红绳。上身把手臂、手部、颈部与肩部合计，每件实体只计一次；腿部七个物理锚点独立判定，无覆盖的锚点仍使用自由切片。
- 材质属于外观缓存键；同一部位仍被覆盖但外层装备解除时，两处立绘必须刷新。普通及平板锁组合使用完整连续腿切片，单腿套复用同一边界；含单手套的组合继续使用原单手套底图、切片与坐标，不接入皮带／股绳切换。
- 原角色进入 `captured` 时，`ui/main.gd::_capture_intro_screen` 先显示一次只读被捕过场，继续后才显示既有收押完成页；小魔女直接进入既有收押页。固定主角立绘偏好或 `equipment_portrait_layers` 含 `flat_lock` 时使用平板锁插图，否则由 `core/game_view.gd::restraint_material_points` 按装备真实 `material` 将皮革／绳索覆盖的不同物理点投影到 `body_coverage.material_points`：皮革严格更多时使用皮革图，相等或绳索更多时使用绳索图。金属镣铐虽然在普通人物立绘中借用皮革外观，但不计入此处的皮革覆盖。该过场只记录本次界面确认，不提交指令，也不改变已经结算完成的收押状态。
- 原角色身上存在有效驷马缚（`data/equipment.gd::is_hogtie`）时，`core/game_view.gd::build` 在既有 `body_coverage` 中投影 `special_pose=hogtie`；`ui/arena.gd::configure_hero` 只在战斗人物画面切换到驷马缚透明姿势图。身体侧栏仍使用原装备组合立绘；驷马缚解除后，战斗人物画面按当前姿势立即恢复。固定主角立绘偏好和小魔女不使用该专图；此映射不改变驷马缚的装备、姿势或链接规则。

```mermaid
flowchart LR
  Pieces[实体装备材质及现有外层查询] --> Materials[GameView.portrait_materials]
  Materials --> View[body_coverage.materials]
  View --> Portrait[EquipmentPortrait 共用组合器]
  Portrait --> Sidebar[身体侧栏]
  Portrait --> Arena[战场站姿]
  Pieces --> Points[按材质去重的物理覆盖点]
  Links[连接绳覆盖点] --> Points
  Points --> CaptureView[body_coverage.material_points]
  CaptureView --> CaptureIntro[被捕过场插图选择]
  Plate[equipment_portrait_layers / 固定立绘偏好] --> CaptureIntro
  Pieces -->|有效驷马缚| HogtiePose[body_coverage.special_pose]
  HogtiePose --> Arena[仅战斗人物画面]
```

### 详情面板字体

- `ui/main.gd::_show_term` 的正文与词条释义只经 `ui/main.gd::_term_body` 建标签，字体取 `ui/card_energy_text.gd::font_for`：
  牌面文字搬进详情面板时，私有码位的能量图标仍画成图标。
  判据 `tests/binding_search_ui_cases.gd::detail_panel_energy_icon`。

### 固定矩形按钮缩字

- 顶栏六键、反馈入口、存入与取出、敌人名字，以及商店按钮，译文放不下时缩字号、矩形不变，
  只经 `ui/visual_theme.gd::fit_button`（内部用 `ui/visual_theme.gd::fit_font_size`）。
  战斗界面的字号下限是 `ui/main.gd::BUTTON_FONT_FLOOR`（12 号，读得清）；中文都放得下，字号不变。
  到下限仍放不下的按钮会被文字撑出框：缩短那条译文，不降下限、不改矩形。
  先写译文再缩字：缩字量的是控件上的文字，先缩后译就会按中文宽度定字号。
- 战斗场景底部的按键（能力区、抽牌堆、弃牌堆、结束回合与流程键、投降）只经 `ui/main.gd::_write_key` 写字：一行放得下就只缩字号，缩到起始字号的四分之三仍放不下则折行，取折行后放得下的最大字号；下限同上，文字没变时不重算。
- 存入与取出的左右内边距为 6，商店与没有战斗场景的页面同一段代码（`ui/mana_flask.gd::build`）。
- 敌人名字按钮只经 `ui/main.gd::_sync_enemy_select` 写字与缩字，建按钮与改字同一处；局部刷新保留按钮，
  名称、选中、离场或语言任一变化时重写并重新缩字。
- 投降按钮的两种文字（「投降」与点第一次后的确认句）只由 `ui/main.gd::_write_surrender` 写，
  刷新与点击都经它；点击不重绘页面，直接改现有按钮。
- 判据 `tests/localization_ui_cases.gd::battle_button_boxes`（中、英、日，1600×900 画布，桌面与粗粒度两档；战斗、投降确认、路线图与真实点击投降之后；商店页在移除卡牌用过前后；
  每种语言里最长的敌人名；只切语言、不重建按钮时，敌人名的字号与直接用该语言进入时相同；
  另量流程键的全部文字，以及「行动」、「存储 n」、瓶身数字与回合小字：都在自己的框内、不截断、字号不低于下限）。

## 输入域

- 共享查询的输入只有**当前 View 的数据（含 `view.display_facts`）和本次载荷**；不接收 `Game` 或控件，不写状态。
  源文本判据＝`tests/architecture_cases.gd::target_queries_stay_stateless`（`ui/target_queries.gd` 不出现
  `game.`／`Game.`／`.state`／`dispatch(`／`_submit(`）。
- 界面输入为真实 viewport 输入（鼠标、键盘、触屏）；提交一律走**指令路由（`ui/command_router.gd::emit` 唯一入口）＋ 版本复核**的正式入口（R2 起）。
- 触屏轻点与长按只在 `ui/touch_input.gd` 分类：控件类别读 `ui/battle/detail_hint.gd::attach` 写的元数据 `detail_kind`，未接线的手牌、结束回合、投降按操作件处理。
  操作件首次轻点或长按只显示详情并写入 `ui/touch_input.gd::armed`（只经 `arm`／`disarm`），再点同一项时合成与桌面相同的单击，经原入口提交；`armed` 不进 GameState、存档与快照。
  详情面板只经 `ui/main.gd::_show_term`，其触屏放行只经 `ui/touch_input.gd::allows_detail`；鼠标与键盘路径不变。
- 四个页键（肘击、腿部动作、近身短打、火球术）直接选中对应攻击并进入选目标，不打开轮盘；轮盘展开时先收起。轮盘与「解下」没有独立快捷键，键盘经圆钮焦点进入。
- 固定 ←／→ 只在主动查看打开、且无抽屉与模态、输入框或拖拽时接管，走 `ui/keyboard_input.gd::cycle`，与 Tab 同一圈；原键位设置和菜单导航继续使用。
- 键位现状：踢击默认 X、近身短打默认 V（两键对调，已有配置若恰为旧默认组合同步对调，其他自定义绑定保留）；道具继续使用原 I 快捷键。
- 探索时轮盘保留火球术与深呼吸：火球术具有炫火自解效果时从原装备施法候选选取入口，
  单击停放火球并进入目标选择（己方人像高亮，点人像进入脱缚选择界面）、拖动到己方人像进入同一选择界面（无可用自解行时不接）；对拘束具只经脱缚选择界面：主动查看时详情卡的「火球术」键以火球来源进入该界面并聚焦这件束具，不直接提交，**不直接向默认装备开火**。

## 失败语义

- 不可用一律显示**正式原因**：不转用其他装备或区域，不伪造可用性，不自行改牌面，
  不绕过上锁、层级、触及、施法或费用；无有效目标时只显示原因。
- 显式选择的装备不可用或不存在时不改投别件；只有一件可选束具时也只预先聚焦，仍由玩家选择。
- 点击部位本身不行动、不扣费、不弹确认；切页、展开、折叠与查看不推进游戏、不派发行动。
- 复用（立绘、身体栏、显示态）必须附**可证失效规则**；不保留旧装备图或旧候选，
  拖牌查询读当前 View（`view.display_facts`）并复核版本。
- 身体外观按实际显示字段比较；部位层比较实际显示的区域／部位名称、件数、严密度、占用、连接标记、解除标记、
  别名、检查焦点、提示集合与语言，这些不变时保留按钮和滚动容器并重新接回当前输入索引（`ui/main.gd::_register_body_buttons`）。
- 新拘束提示只在**战斗内动作成功后**，以提交前后只读 `body_regions.targets` 的物理 ID 对比确认
  新增或替换的拘束具（`ui/shell/body_sidebar.gd::expand_applied`）：不在开局、读档、SL、非战斗行动、普通重绘或失败提交时触发；
  同件纯加固／降档不触发。效果只是「+」（非战斗页为对应角标）亮起提示点，并把该区设为下次打开时的默认页；
  主动查看一屏显示全部件时提示一次全清，分页时只清看过的区，全部看过后「+」提示点熄灭。不自动打开，不选择装备，不派发额外动作。
- 敌人按稳定 ID 保留分组，仅外观字段或对应素材设置改变时更新，离场删除；程序绘制敌人不再有空闲逐帧重绘
  或浮动动画，纹理立绘同样不逐帧位移，背景飘尘保留原独立动画。
- 界面不读不写 `game.state`（判据＝`tests/architecture_cases.gd::ui_never_reads_game_state`）；
  `GameView` 只新增只读事实（如火球术自解能力布尔值），不增加游戏或存档字段。

## 证据入口

- 规则／界面分类（按受影响面选择，不做全项目发布测试）：
  `targeting`、`basic_attacks`、`body_layout`、`keyboard`、`guard`、`equipment_complete`、`casting`、
  `card_power`、`exploration`、`display`、`hero_art`、`equipment_art`、`home`、`touch`、`localization`、
  `architecture`（只读隔离）。
- 输入必须真实：复用既有 `move_mouse`／`mouse_button`／`flip`／`start_drag`／`release_target` 等助手；
  几何检查覆盖立绘列与部位层矩形、命中区下限、一次一区与部位栏内部滚动、真实小数严密度。
- 已完成的对照证据：`build/target-queries-20260915` 保存旧 UI 参照与七场景 9730 项查询对照
  （完整候选、顺序、状态与 View 一致）；截图仅在显式指定文件名时输出到 `build/`。
- 测试登记：`witch_character_cases` 使用唯一规则分类 `witch_character`（原案例不复制，交叉影响登记到
  `suite_selection`，runner 校验归属与选择）；`display` 的音乐连打案例夹具显式提供本段连续出牌所需能量，
  并在点击前检查正式候选有效。
- 结果与未执行项登记在验证记录（`docs/record/verification.md`）；未执行项不记作通过。
