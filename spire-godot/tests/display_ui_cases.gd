extends RefCounted
const Navigation=preload("res://tests/interface_ui_cases.gd")
const Settings=preload("res://ui/display_settings.gd")
const Portrait=preload("res://ui/equipment_portrait.gd")
const Art=preload("res://ui/pixel_art.gd")
const Cases=preload("res://tests/architecture_cases.gd")
const TargetQueries=preload("res://ui/target_queries.gd")
const BattleMetrics=preload("res://ui/battle/battle_metrics.gd")
const HandFan=preload("res://ui/battle/hand_fan.gd")
const RadialLayout=preload("res://ui/battle/radial_layout.gd")

# docs/spec/candidate-removal.md「接口」判据真源（r3_display_points_do_not_read_rows；批 R3 的手牌／行动／姿态／墙面／底栏域）：夹具矩阵 0／12／26／44 件
# × 战斗／整备／休息（同种子 42）。①每个显示点的可用／原因／风险／费用与唯一判定对同一形状的输出逐字段相等
# （同一形状恰有一条候选行＝G2 已断言的前提）；②显示文本与批准文案基线逐字相等。
# Copy-only refresh on 2026-10-31: original hashes reproduced first; keys, costs and verdicts unchanged.
# Keys identify display points; submission IDs are excluded.
# Refreshed again to follow the current product copy and starting deck (hand uids shifted): every value, here and
# in R4_G5_BASELINE, is the digest this check reports as current= (JSON.stringify(point).sha256_text(), first 32 hex).
# 2026-12-26 human-approved re-freeze (card face wording, committed tree 081d3cee): 44 R3 points and 0 R4 cells moved;
# a moved hand point differs only in its bound/free face text (availability and cost unchanged), any other moved
# point only in its label/reason/risk/brief text.
const R3_G5_CELLS=[["battle",0],["battle",12],["battle",26],["battle",44],["prepare",0],["prepare",12],["prepare",26],["prepare",44],["rest",0],["rest",12],["rest",26],["rest",44]]
const R3_G5_BASELINE={
 "battle:0":{"attack|08fca583":"ebcecd4a035227be67b22d098ba35a83","attack|0c0c7bd1":"0a1b193599a04105a0d109039781b9b8","attack|113750c3":"237d7d23d5ab52c223807e9a90b3bf70","attack|2c270d2a":"963fa87eff7e653428353ffc76fa5342","attack|52271fb5":"4de1bd5271b4cda78e40e480149e5920","attack|52fc0492":"9eed933e9067640e55df0697bf87aae5","attack|576c7b23":"638426dd3d8bc3f4cfc2ce8c351d6d32","attack|57c9f6c8":"9d8c1538d03513e2dc45f55a28a5546d","attack|6234891c":"495dfff5b54eba4ba4d31aa180db5c06","attack|828e3ba0":"f82f4cd3c7733dcec866447972d10f31","attack|a2e396da":"e24c68f50bc5da0b10030899f2e348a6","attack|d845d27a":"e0cf1531d0f801334eb0b6112957f9b7","attack|e01afa84":"e03c0e7604d0d09f5874c40bf3707e6b","attack|e271ef98":"93e85e7c5148fb4adb815a0e1cc062e9","attack|e8b9ed92":"21c8238f2244fe1a2e94c381bc0efc85","attack|edbfd60b":"237d7d23d5ab52c223807e9a90b3bf70","attack|f1466260":"59035bc1ddd448038b67af9bd27ab48a","attack|fd8648f7":"36c7a68bbc66301508eeec21d95013c2","calm|44136fa3":"22f22bd5655c18cf140d6b62a6d553c0","end|44136fa3":"c38c400f7520d606b0333c1b2bea4cb5","hand|card_11":"7fc43376e94685fab06f46d4b9e47a2d","hand|card_2":"abdfb7640f3260f9a6b889e55aece3ea","hand|card_6":"abdfb7640f3260f9a6b889e55aece3ea","hand|card_7":"2cef93ec87602eca7a69f21b2dd03bfe","hand|card_9":"37e19755b13529b3377c0c6793d2123a","posture|415624d6":"3dc6869ed063cccd93b1db8ab41a8180","posture|99cbd16f":"f19cc76fdf4e9eddc9289705ea7c699b","posture|b7ae54f1":"1ba4b0f2263a41546ccdefde8482bf31","surrender|44136fa3":"be8c1cda992e77565be9e8d4c859f37a","wall_move|3c876c16":"4f821d273c3558f2d7084e4d7f6bbd2e","wall_move|8d07fe3f":"77ea87741aed851bce39adc11e91723c"},
 "battle:12":{"attack|08fca583":"bde08ee0a94b3ca804cd5ace0b3261a4","attack|0c0c7bd1":"2e74c4762ef257abe1542d50852591a0","attack|113750c3":"590aba8a0f18c4031680e067cee07264","attack|2c270d2a":"4bc223ffcdbc57aed714bc3b87b7021e","attack|52271fb5":"f2e1cc003503160845338bda5adb24dd","attack|52fc0492":"df4d341105465e0bf9c4b9b9457d61dc","attack|576c7b23":"07ce7158d916b2aab3d6d7ad2a7ccf06","attack|57c9f6c8":"2c47bc0698359eb21c5c7f65baf4d63c","attack|6234891c":"512d66a9635cf4229c9cb2f78cc533b3","attack|828e3ba0":"68c55a650b92ce194ab1af0488314b95","attack|a2e396da":"72fd74b1c3892776bf00dde3f5def709","attack|d845d27a":"4918a2f9aa99e7bea9f4bf89fb1dfcf8","attack|e01afa84":"9aca51c28ee5c7880940ca40b8c5d8fe","attack|e271ef98":"6801da56fd9bc796a39a6c21a12a005f","attack|e8b9ed92":"03e1362a1eeed3b21540803785fe857e","attack|edbfd60b":"590aba8a0f18c4031680e067cee07264","attack|f1466260":"82a7065144c01bc2d041ea47b1e1c7d8","attack|fd8648f7":"29a5cd9418de9a522b0f27d3d86d1b34","calm|44136fa3":"41ea03020ea2e37ff17b9aa376452480","end|44136fa3":"c38c400f7520d606b0333c1b2bea4cb5","hand|card_11":"7fc43376e94685fab06f46d4b9e47a2d","hand|card_2":"d9bf60edab076639b5f240415030c74b","hand|card_6":"d9bf60edab076639b5f240415030c74b","hand|card_7":"a227f1b4f8ca3f81c9adde7512fec8de","hand|card_9":"e1ed369b2a35486b47a27b5545d3fe33","posture|415624d6":"c6a990f1ee09a4cf670bcb3d384c659c","posture|99cbd16f":"893f5abd33222c88851a76cdbd17f95e","posture|b7ae54f1":"b2ab8c5543f2ef0dee335d72d9383b8f","surrender|44136fa3":"be8c1cda992e77565be9e8d4c859f37a","wall_move|3c876c16":"9bf29c46253ca398fc1b9546cedc12a8","wall_move|8d07fe3f":"c0754730134c79121d487c9fded03264"},
 "battle:26":{"attack|08fca583":"bde08ee0a94b3ca804cd5ace0b3261a4","attack|0c0c7bd1":"2e74c4762ef257abe1542d50852591a0","attack|113750c3":"590aba8a0f18c4031680e067cee07264","attack|2c270d2a":"4bc223ffcdbc57aed714bc3b87b7021e","attack|52271fb5":"f2e1cc003503160845338bda5adb24dd","attack|52fc0492":"df4d341105465e0bf9c4b9b9457d61dc","attack|576c7b23":"07ce7158d916b2aab3d6d7ad2a7ccf06","attack|57c9f6c8":"2c47bc0698359eb21c5c7f65baf4d63c","attack|6234891c":"512d66a9635cf4229c9cb2f78cc533b3","attack|828e3ba0":"68c55a650b92ce194ab1af0488314b95","attack|a2e396da":"72fd74b1c3892776bf00dde3f5def709","attack|d845d27a":"4918a2f9aa99e7bea9f4bf89fb1dfcf8","attack|e01afa84":"9aca51c28ee5c7880940ca40b8c5d8fe","attack|e271ef98":"6801da56fd9bc796a39a6c21a12a005f","attack|e8b9ed92":"03e1362a1eeed3b21540803785fe857e","attack|edbfd60b":"590aba8a0f18c4031680e067cee07264","attack|f1466260":"82a7065144c01bc2d041ea47b1e1c7d8","attack|fd8648f7":"29a5cd9418de9a522b0f27d3d86d1b34","calm|44136fa3":"41ea03020ea2e37ff17b9aa376452480","end|44136fa3":"c38c400f7520d606b0333c1b2bea4cb5","hand|card_11":"7fc43376e94685fab06f46d4b9e47a2d","hand|card_2":"d9bf60edab076639b5f240415030c74b","hand|card_6":"d9bf60edab076639b5f240415030c74b","hand|card_7":"a227f1b4f8ca3f81c9adde7512fec8de","hand|card_9":"e1ed369b2a35486b47a27b5545d3fe33","posture|415624d6":"c6a990f1ee09a4cf670bcb3d384c659c","posture|99cbd16f":"893f5abd33222c88851a76cdbd17f95e","posture|b7ae54f1":"b2ab8c5543f2ef0dee335d72d9383b8f","surrender|44136fa3":"be8c1cda992e77565be9e8d4c859f37a","wall_move|3c876c16":"9bf29c46253ca398fc1b9546cedc12a8","wall_move|8d07fe3f":"c0754730134c79121d487c9fded03264"},
 "battle:44":{"attack|08fca583":"bde08ee0a94b3ca804cd5ace0b3261a4","attack|0c0c7bd1":"2e74c4762ef257abe1542d50852591a0","attack|113750c3":"590aba8a0f18c4031680e067cee07264","attack|2c270d2a":"229e68eeac926d88a5be8f97e8e1ef30","attack|52271fb5":"f2e1cc003503160845338bda5adb24dd","attack|52fc0492":"df4d341105465e0bf9c4b9b9457d61dc","attack|576c7b23":"07ce7158d916b2aab3d6d7ad2a7ccf06","attack|57c9f6c8":"2c47bc0698359eb21c5c7f65baf4d63c","attack|6234891c":"512d66a9635cf4229c9cb2f78cc533b3","attack|828e3ba0":"c2e8e6ed922168f61f0c89a9a0070cc6","attack|a2e396da":"72fd74b1c3892776bf00dde3f5def709","attack|d845d27a":"4918a2f9aa99e7bea9f4bf89fb1dfcf8","attack|e01afa84":"9aca51c28ee5c7880940ca40b8c5d8fe","attack|e271ef98":"6801da56fd9bc796a39a6c21a12a005f","attack|e8b9ed92":"03e1362a1eeed3b21540803785fe857e","attack|edbfd60b":"590aba8a0f18c4031680e067cee07264","attack|f1466260":"82a7065144c01bc2d041ea47b1e1c7d8","attack|fd8648f7":"29a5cd9418de9a522b0f27d3d86d1b34","calm|44136fa3":"41ea03020ea2e37ff17b9aa376452480","end|44136fa3":"c38c400f7520d606b0333c1b2bea4cb5","hand|card_11":"7fc43376e94685fab06f46d4b9e47a2d","hand|card_2":"d9bf60edab076639b5f240415030c74b","hand|card_6":"d9bf60edab076639b5f240415030c74b","hand|card_7":"a227f1b4f8ca3f81c9adde7512fec8de","hand|card_9":"e1ed369b2a35486b47a27b5545d3fe33","posture|415624d6":"c6a990f1ee09a4cf670bcb3d384c659c","posture|99cbd16f":"893f5abd33222c88851a76cdbd17f95e","posture|b7ae54f1":"b2ab8c5543f2ef0dee335d72d9383b8f","surrender|44136fa3":"be8c1cda992e77565be9e8d4c859f37a","wall_move|3c876c16":"9bf29c46253ca398fc1b9546cedc12a8","wall_move|8d07fe3f":"c0754730134c79121d487c9fded03264"},
 "prepare:0":{"calm|44136fa3":"22f22bd5655c18cf140d6b62a6d553c0","end|44136fa3":"dc0a6424dc60278ba9e6e12c39cafba1","finish_prepare|44136fa3":"a704624b782670017a4c1daf3127e91d","hand|card_4":"abdfb7640f3260f9a6b889e55aece3ea","hand|card_5":"2cef93ec87602eca7a69f21b2dd03bfe","hand|card_7":"2cef93ec87602eca7a69f21b2dd03bfe","hand|card_8":"abdfb7640f3260f9a6b889e55aece3ea","hand|card_9":"37e19755b13529b3377c0c6793d2123a","posture|415624d6":"3dc6869ed063cccd93b1db8ab41a8180","posture|99cbd16f":"f19cc76fdf4e9eddc9289705ea7c699b","posture|b7ae54f1":"1ba4b0f2263a41546ccdefde8482bf31","wall_move|3c876c16":"4f821d273c3558f2d7084e4d7f6bbd2e","wall_move|8d07fe3f":"77ea87741aed851bce39adc11e91723c"},
 "prepare:12":{"calm|44136fa3":"41ea03020ea2e37ff17b9aa376452480","end|44136fa3":"dc0a6424dc60278ba9e6e12c39cafba1","finish_prepare|44136fa3":"a704624b782670017a4c1daf3127e91d","hand|card_4":"d9bf60edab076639b5f240415030c74b","hand|card_5":"a227f1b4f8ca3f81c9adde7512fec8de","hand|card_7":"a227f1b4f8ca3f81c9adde7512fec8de","hand|card_8":"d9bf60edab076639b5f240415030c74b","hand|card_9":"e1ed369b2a35486b47a27b5545d3fe33","posture|415624d6":"c6a990f1ee09a4cf670bcb3d384c659c","posture|99cbd16f":"893f5abd33222c88851a76cdbd17f95e","posture|b7ae54f1":"b2ab8c5543f2ef0dee335d72d9383b8f","wall_move|3c876c16":"9bf29c46253ca398fc1b9546cedc12a8","wall_move|8d07fe3f":"c0754730134c79121d487c9fded03264"},
 "prepare:26":{"calm|44136fa3":"41ea03020ea2e37ff17b9aa376452480","end|44136fa3":"dc0a6424dc60278ba9e6e12c39cafba1","finish_prepare|44136fa3":"a704624b782670017a4c1daf3127e91d","hand|card_4":"d9bf60edab076639b5f240415030c74b","hand|card_5":"a227f1b4f8ca3f81c9adde7512fec8de","hand|card_7":"a227f1b4f8ca3f81c9adde7512fec8de","hand|card_8":"d9bf60edab076639b5f240415030c74b","hand|card_9":"e1ed369b2a35486b47a27b5545d3fe33","posture|415624d6":"c6a990f1ee09a4cf670bcb3d384c659c","posture|99cbd16f":"893f5abd33222c88851a76cdbd17f95e","posture|b7ae54f1":"b2ab8c5543f2ef0dee335d72d9383b8f","wall_move|3c876c16":"9bf29c46253ca398fc1b9546cedc12a8","wall_move|8d07fe3f":"c0754730134c79121d487c9fded03264"},
 "prepare:44":{"calm|44136fa3":"41ea03020ea2e37ff17b9aa376452480","end|44136fa3":"dc0a6424dc60278ba9e6e12c39cafba1","finish_prepare|44136fa3":"a704624b782670017a4c1daf3127e91d","hand|card_4":"d9bf60edab076639b5f240415030c74b","hand|card_5":"a227f1b4f8ca3f81c9adde7512fec8de","hand|card_7":"a227f1b4f8ca3f81c9adde7512fec8de","hand|card_8":"d9bf60edab076639b5f240415030c74b","hand|card_9":"e1ed369b2a35486b47a27b5545d3fe33","posture|415624d6":"c6a990f1ee09a4cf670bcb3d384c659c","posture|99cbd16f":"893f5abd33222c88851a76cdbd17f95e","posture|b7ae54f1":"b2ab8c5543f2ef0dee335d72d9383b8f","wall_move|3c876c16":"9bf29c46253ca398fc1b9546cedc12a8","wall_move|8d07fe3f":"c0754730134c79121d487c9fded03264"},
 "rest:0":{"calm|44136fa3":"22f22bd5655c18cf140d6b62a6d553c0","end|44136fa3":"dc0a6424dc60278ba9e6e12c39cafba1","finish_rest|44136fa3":"080e941244f81ab6fb9b5f4aeaf3ae69","hand|card_11":"7dc2fb4ce29696d222e488a17c4339fd","hand|card_2":"c2e09e933a0bb2b61171394b68f95b39","hand|card_6":"c2e09e933a0bb2b61171394b68f95b39","hand|card_7":"e490995e413e23d65606cc925a4cdd61","hand|card_9":"7af199ab7b2ffe626dbe4bdd2a35d735","posture|415624d6":"3dc6869ed063cccd93b1db8ab41a8180","posture|99cbd16f":"f19cc76fdf4e9eddc9289705ea7c699b","posture|b7ae54f1":"1ba4b0f2263a41546ccdefde8482bf31","wall_move|3c876c16":"4f821d273c3558f2d7084e4d7f6bbd2e","wall_move|8d07fe3f":"77ea87741aed851bce39adc11e91723c"},
 "rest:12":{"calm|44136fa3":"41ea03020ea2e37ff17b9aa376452480","end|44136fa3":"dc0a6424dc60278ba9e6e12c39cafba1","finish_rest|44136fa3":"080e941244f81ab6fb9b5f4aeaf3ae69","hand|card_11":"7dc2fb4ce29696d222e488a17c4339fd","hand|card_2":"d9bf60edab076639b5f240415030c74b","hand|card_6":"d9bf60edab076639b5f240415030c74b","hand|card_7":"a227f1b4f8ca3f81c9adde7512fec8de","hand|card_9":"e1ed369b2a35486b47a27b5545d3fe33","posture|415624d6":"c6a990f1ee09a4cf670bcb3d384c659c","posture|99cbd16f":"893f5abd33222c88851a76cdbd17f95e","posture|b7ae54f1":"b2ab8c5543f2ef0dee335d72d9383b8f","wall_move|3c876c16":"9bf29c46253ca398fc1b9546cedc12a8","wall_move|8d07fe3f":"c0754730134c79121d487c9fded03264"},
 "rest:26":{"calm|44136fa3":"41ea03020ea2e37ff17b9aa376452480","end|44136fa3":"dc0a6424dc60278ba9e6e12c39cafba1","finish_rest|44136fa3":"080e941244f81ab6fb9b5f4aeaf3ae69","hand|card_11":"7dc2fb4ce29696d222e488a17c4339fd","hand|card_2":"d9bf60edab076639b5f240415030c74b","hand|card_6":"d9bf60edab076639b5f240415030c74b","hand|card_7":"a227f1b4f8ca3f81c9adde7512fec8de","hand|card_9":"e1ed369b2a35486b47a27b5545d3fe33","posture|415624d6":"c6a990f1ee09a4cf670bcb3d384c659c","posture|99cbd16f":"893f5abd33222c88851a76cdbd17f95e","posture|b7ae54f1":"b2ab8c5543f2ef0dee335d72d9383b8f","wall_move|3c876c16":"9bf29c46253ca398fc1b9546cedc12a8","wall_move|8d07fe3f":"c0754730134c79121d487c9fded03264"},
 "rest:44":{"calm|44136fa3":"41ea03020ea2e37ff17b9aa376452480","end|44136fa3":"dc0a6424dc60278ba9e6e12c39cafba1","finish_rest|44136fa3":"080e941244f81ab6fb9b5f4aeaf3ae69","hand|card_11":"7dc2fb4ce29696d222e488a17c4339fd","hand|card_2":"d9bf60edab076639b5f240415030c74b","hand|card_6":"d9bf60edab076639b5f240415030c74b","hand|card_7":"a227f1b4f8ca3f81c9adde7512fec8de","hand|card_9":"e1ed369b2a35486b47a27b5545d3fe33","posture|415624d6":"c6a990f1ee09a4cf670bcb3d384c659c","posture|99cbd16f":"893f5abd33222c88851a76cdbd17f95e","posture|b7ae54f1":"b2ab8c5543f2ef0dee335d72d9383b8f","wall_move|3c876c16":"9bf29c46253ca398fc1b9546cedc12a8","wall_move|8d07fe3f":"c0754730134c79121d487c9fded03264"},
}

# 显示点的显示文本字段（与基线同一取数口径：标签、费用、可用性、原因、风险、短文案、部位、施法、详情）。
static func r3_point_fields(c: Dictionary) -> Array:
 var casting=c.get("casting",{})
 return [String(c.label),str(c.cost),str(c.mana),str(c.valid),String(c.reason),String(c.risk),String(c.get("brief","")),String(c.get("brief_tags","")),String(c.get("body_part","")),str(casting.get("percent","")),str(casting.get("formula","")),String(c.get("detail",""))]

# 本批删边的核对面（docs/spec/candidate-removal.md「接口」显示消费；机读面＝tests/display_ui_cases.gd::r3_display_points_do_not_read_rows）：手牌／行动／姿态／墙面／底栏域的
# 显示读只经显示事实，不再在点名函数里按 payload 字段取候选行。域外显示点（练习／捕获／路线／身体／道具／
# 拖放等）本批不动，仍按行读，故按函数点名核对而不是全文件扫描。
const R3_DISPLAY_POINTS={
 "_attack_rows":["attack"],
 "_action_leaves":["attack","pressure"],
 "_posture_leaves":["posture"],
 "_wall_leaves":["wall_move"],
 "_bottom_controls":["flow","surrender"],
 "_hand_choice":["card"],
}

static func r3_display_points_do_not_read_rows(t) -> void:
 var handle=FileAccess.open("res://ui/main.gd",FileAccess.READ)
 var declaration=RegEx.new()
 var slash=String.chr(92)
 declaration.compile("^"+slash+"s*func"+slash+"s+([A-Za-z_][A-Za-z0-9_]*)")
 var offenders=[]
 var current=""
 var text="" if handle==null else handle.get_as_text()
 for line in text.split(String.chr(10)):
  var code=String(line).split("#")[0]
  var declared=declaration.search(code)
  if declared!=null: current=declared.get_string(1)
  if not R3_DISPLAY_POINTS.has(current): continue
  if not (code.contains("actions.select(") or code.contains("actions.find(")): continue
  for group in R3_DISPLAY_POINTS[current]:
   if code.contains(String.chr(34)+group+String.chr(34)): offenders.append(current+" "+code.strip_edges())
 t.check(offenders.is_empty(),"G5 display_facts_match_determination: the R3 display points read display facts instead of candidate rows: "+str(offenders.slice(0,3)))

static func r3_point_key(g, payload: Dictionary) -> String:
 var kind=String(payload.get("kind",""))
 return kind+"|"+JSON.stringify(g.command_params(kind,payload)).sha256_text().substr(0,8)

# 判定参考（docs/spec/candidate-removal.md「接口」唯一合法性判定）：唯一判定对同一显示点输入的重算。原始输入来自
# core/game.gd::command_facts（未合并判定的事实），投影来自 view.display_facts；接管锁定的显示点在接管期内
# 的结论由接管锁给出（G8 覆盖面），此处按其锁结论核对。
static func r3_determination_mismatches(g, view: Dictionary, groups: Array) -> Array:
 var queries=preload("res://ui/target_queries.gd")
 var raw={}
 for f in g._fact_source(): raw[g.shape_key(f.payload)]=f
 var lock=g.eligibility_takeover()
 var chosen=""
 for f in view.display_facts:
  if bool(f.get("automated",false)): chosen=String(queries.fact_key(f))
 var mismatches=[]
 for group in groups:
  for f in queries.facts(view,group):
   var key=g.shape_key(f.payload)
   var source=raw.get(key,{})
   if source.is_empty():
    mismatches.append("no source fact for "+key)
    continue
   var verdict=g.eligibility(source.payload,source.get("cost",0),source.get("mana",0.0),String(source.get("source_reason","")),String(source.get("risk","")))
   if not lock.is_empty() and String(queries.fact_key(f))!=chosen: verdict=lock
   for field in ["valid","reason","risk","cost","mana"]:
    if f.get(field)!=verdict.get(field): mismatches.append(key+"."+field+" fact="+str(f.get(field))+" determination="+str(verdict.get(field)))
   if JSON.stringify(f.get("mana_payment",{}))!=JSON.stringify(verdict.get("mana_payment",{})): mismatches.append(key+".mana_payment fact="+JSON.stringify(f.get("mana_payment",{}))+" determination="+JSON.stringify(verdict.get("mana_payment",{})))
 return mismatches

static func display_facts_match_determination(t) -> void:
 var queries=preload("res://ui/target_queries.gd")
 for cell in R3_G5_CELLS:
  var name="%s:%d" % [cell[0],cell[1]]
  var g=Cases.r1_build(cell[0],cell[1])
  var view=g.get_view()
  var points={}
  var mismatches=r3_determination_mismatches(g,view,["attack","pressure","flow","surrender","posture","wall_move","card","prison"])
  for group in ["attack","pressure","flow","surrender","posture","wall_move"]:
   for f in queries.facts(view,group): points[r3_point_key(g,f.payload)]=r3_point_fields(f)
  for card in view.hand:
   points["hand|"+String(card.uid)]=[JSON.stringify(card.availability),String(card.bound),String(card.free),String(card.cost)]
  t.check(mismatches.is_empty(),"G5 display_facts_match_determination: every display fact equals the single determination for the same shape ("+name+"): "+str(mismatches.slice(0,3)))
  var expected=R3_G5_BASELINE.get(name,{})
  var problems=[]
  for key in points:
   var digest=JSON.stringify(points[key]).sha256_text().substr(0,32)
   if expected.get(key,"")!=digest: problems.append(key+" baseline="+str(expected.get(key,""))+" current="+digest)
  for key in expected:
   if not points.has(key): problems.append(key+" missing")
  t.check(problems.is_empty(),"G5 display_facts_match_determination: display text equals the approved-copy baseline ("+name+"): "+str(problems.slice(0,3)))

# docs/spec/candidate-removal.md「接口」判据真源（r4_display_points_do_not_read_rows；批 R4 的装备／快捷解除／拖放／道具域）。
# 夹具与 R3 相同，并补上商店／事件／监狱（该节 Given 的其余阶段）。文本基线按同一批已批准文案冻结，取证见R3说明。
const R4_G5_CELLS=[["battle",0],["battle",12],["battle",26],["battle",44],["prepare",0],["prepare",12],["prepare",26],["prepare",44],["rest",0],["rest",12],["rest",26],["rest",44],["shop",0],["shop",12],["shop",26],["shop",44],["event",0],["event",12],["event",26],["event",44],["prison",0],["prison",12],["prison",26],["prison",44]]
const R4_G5_BASELINE={
 "battle:0":"99941294bdf2fb752519832979fe4dcc","battle:12":"938e675f1d07aea4bfc78d3889936de8","battle:26":"cdf5a77e83664ccc473cd741cf7423a8","battle:44":"2edd15efcf08137961d0fc96e79d8974",
 "prepare:0":"d5fb9e746e08c6bd50384c4a26ba4b7d","prepare:12":"6c65f2fcabc990c958112ef7ffe01962","prepare:26":"0239b25fca7570cf4b61485e93c54cea","prepare:44":"e63876ba1b2483f60db979a173d32b3d",
 "rest:0":"23106516f8bf0e816fb15c37ba3a62b7","rest:12":"dabb01375a159d2dba9976a31697396d","rest:26":"c35e6a96492bdad5aab791b985027635","rest:44":"2b1269beff7a2647b939c908462b4c15",
 "shop:0":"e3b0c44298fc1c149afbf4c8996fb924","shop:12":"e3b0c44298fc1c149afbf4c8996fb924","shop:26":"e3b0c44298fc1c149afbf4c8996fb924","shop:44":"e3b0c44298fc1c149afbf4c8996fb924",
 "event:0":"e3b0c44298fc1c149afbf4c8996fb924","event:12":"e3b0c44298fc1c149afbf4c8996fb924","event:26":"e3b0c44298fc1c149afbf4c8996fb924","event:44":"e3b0c44298fc1c149afbf4c8996fb924",
 "prison:0":"88261a7163493b835080d1f57f762fa9","prison:12":"7b00272038b462457d940ab6203913f5","prison:26":"7df2319e29f03b4bb17f159a5435d58b","prison:44":"b2507eb6b52c31f3a062b8010c3b0961",
}
const R4_ROW_FREE_FUNCTIONS={
 "res://ui/main.gd":["_restraint_offers","_attack_drop_candidate","_item_details","_door_candidate","_free_player_candidate","_guard_bind_card_candidate","_chain_screen"],
}

# R4 点面：View 键名（冻结基线的前缀）→ 事实组名（事实自带的 group 字段）。
const R4_POINT_GROUPS=[["equipment","manual"],["hooks","hook"],["items","item"],["chain","chain"],["retain","retain"]]

static func r4_entries(view: Dictionary, group: String) -> Array:
 return preload("res://ui/target_queries.gd").facts(view,group)

static func r4_points(g, view: Dictionary) -> Dictionary:
 var queries=preload("res://ui/target_queries.gd")
 var points={}
 for pair in R4_POINT_GROUPS:
  for f in r4_entries(view,pair[1]):
   points[pair[0]+"|"+r3_point_key(g,f.payload)]=r3_point_fields(f)
 for f in r4_entries(view,"card"):
  if not (String(f.payload.get("mode","")) in queries.RELEASE_MODES): continue
  points["release|"+r3_point_key(g,f.payload)]=[String(f.label),str(f.valid),String(f.reason),str(f.cost),str(f.mana)]
 for item in view.items:
  points["itemview|"+String(item.id)]=[JSON.stringify(item.get("unavailable_reasons",[])),JSON.stringify(item.get("target_groups",[]))]
 return points

static func r4_digest(points: Dictionary) -> String:
 var keys=points.keys()
 keys.sort()
 var lines=[]
 for key in keys: lines.append(String(key)+"="+JSON.stringify(points[key]))
 return "\n".join(lines).sha256_text().substr(0,32)

static func r4_fact_mismatches(g, view: Dictionary) -> Array:
 var queries=preload("res://ui/target_queries.gd")
 var mismatches=r3_determination_mismatches(g,view,["manual","hook","item","chain","retain","card","service","event","prison","route","reward","relic","flask","status_toggle","rest_service","departure","demo_exit"])
 return mismatches

static func r4_display_points_do_not_read_rows(t) -> void:
 var declaration=RegEx.new()
 var slash=String.chr(92)
 declaration.compile("^"+slash+"s*func"+slash+"s+([A-Za-z_][A-Za-z0-9_]*)")
 var offenders=[]
 for path in R4_ROW_FREE_FUNCTIONS:
  var handle=FileAccess.open(path,FileAccess.READ)
  var text="" if handle==null else handle.get_as_text()
  var current=""
  var watched=R4_ROW_FREE_FUNCTIONS[path]
  for line in text.split(String.chr(10)):
   var code=String(line).split("#")[0]
   var declared=declaration.search(code)
   if declared!=null: current=declared.get_string(1)
   if not (current in watched): continue
   if code.contains("actions.select(") or code.contains("actions.find(") or code.contains("actions.first_usable(") or code.contains("actions.by_id"):
    offenders.append(path+" "+current)
 var keyboard=FileAccess.open("res://ui/keyboard_input.gd",FileAccess.READ)
 var keyboard_text="" if keyboard==null else keyboard.get_as_text()
 if keyboard_text.contains("host.actions"): offenders.append("ui/keyboard_input.gd host.actions")
 for path in ["res://ui/quick_release_bar.gd","res://ui/drag_targets.gd"]:
  var reader=FileAccess.open(path,FileAccess.READ)
  var body="" if reader==null else reader.get_as_text()
  if body.contains("ui.actions") or body.contains(".actions.select") or body.contains(".actions.find"): offenders.append(path)
 var queries=FileAccess.open("res://ui/target_queries.gd",FileAccess.READ)
 var query_text="" if queries==null else queries.get_as_text()
 if query_text.contains(".by_id") or query_text.contains("Action"+"Index"): offenders.append("ui/target_queries.gd row index")
 t.check(offenders.is_empty(),"G5 display_facts_match_determination: R4 display points read display facts instead of candidate rows: "+str(offenders.slice(0,4)))

static func r4_display_facts_match_determination(t) -> void:
 for cell in R4_G5_CELLS:
  var name="%s:%d" % [cell[0],cell[1]]
  var g=Cases.r1_build(cell[0],cell[1])
  var view=g.get_view()
  var mismatches=r4_fact_mismatches(g,view)
  t.check(mismatches.is_empty(),"G5 display_facts_match_determination: every R4 display fact equals the single determination for the same shape ("+name+"): "+str(mismatches.slice(0,3)))
  var digest=r4_digest(r4_points(g,view))
  var expected=String(R4_G5_BASELINE.get(name,""))
  t.check(expected!="" and expected==digest,"G5 display_facts_match_determination: R4 display text equals the approved-copy baseline ("+name+"): baseline="+expected+" current="+digest)

static func choose(t, name: String, index: int) -> void:
 var picker=t.ui.find_child(name,true,false)
 t.check(picker!=null and not picker.disabled,"DISPLAY enabled selector "+name)
 if picker==null or picker.disabled: return
 picker.select(index);picker.item_selected.emit(index)
 await t.frames(10)

static func portrait_snapshot_boundary(t) -> void:
 var ui=t.ui
 var saved_fixed=ui.display_settings.fixed_hero_portrait
 var saved_character=ui.selected_character
 ui.display_settings.fixed_hero_portrait=false
 ui.selected_character="original";ui.restart(42);await t.frames()
 var original_game=ui.game;var original_view=ui.view
 var original_state=original_game.export_snapshot()
 ui.selected_character="witch";ui.restart(42);await t.frames()
 var witch_game=ui.game;var witch_view=ui.view
 var witch_state=witch_game.export_snapshot()
 var witch_hero=ui.find_child("HeroArt",true,false)
 var witch_sidebar=ui.find_child("EquipmentPortrait",true,false)
 t.check(not witch_hero.fixed_portrait and not witch_sidebar.fixed_portrait and witch_hero.get_node("HeroPose").texture==Art.WITCH_POSES[witch_view.posture] and witch_sidebar.texture==Portrait.WITCH_SIDEBAR,"DISPLAY witch snapshot selects its posture art and narrow sidebar crop in both scenes")
 # Render a detached snapshot while the authoritative game is a different character.
 # Neither portrait may call live character rules behind that snapshot.
 ui.render(original_view);await t.frames()
 t.check(not ui.find_child("HeroArt",true,false).fixed_portrait and not ui.find_child("EquipmentPortrait",true,false).fixed_portrait,"DISPLAY original snapshot controls both portraits even while live game is witch")
 ui.display_settings.fixed_hero_portrait=true;ui.render(original_view);await t.frames()
 t.check(ui.find_child("HeroArt",true,false).fixed_portrait and ui.find_child("EquipmentPortrait",true,false).fixed_portrait,"DISPLAY explicit fixed preference still overrides original snapshot in both scenes")
 ui.display_settings.fixed_hero_portrait=false;ui.game=original_game;ui.render(witch_view);await t.frames()
 witch_hero=ui.find_child("HeroArt",true,false);witch_sidebar=ui.find_child("EquipmentPortrait",true,false)
 t.check(not witch_hero.fixed_portrait and not witch_sidebar.fixed_portrait and witch_hero.get_node("HeroPose").texture==Art.WITCH_POSES[witch_view.posture] and witch_sidebar.texture==Portrait.WITCH_SIDEBAR,"DISPLAY witch snapshot controls both character-specific portraits even while live game is original")
 t.check(original_game.export_snapshot()==original_state and witch_game.export_snapshot()==witch_state,"DISPLAY snapshot rendering and preferences do not change either game's state or random domains")
 ui.display_settings.fixed_hero_portrait=saved_fixed;ui.selected_character=saved_character
 ui.restart(42);await t.frames()

static func portrait_composite_boundary(t) -> void:
 var ui=t.ui
 var saved_fixed=ui.display_settings.fixed_hero_portrait
 ui.display_settings.fixed_hero_portrait=false
 for practice in ["glove_short","glove_long"]:
  ui.game=preload("res://tests/game_fixture.gd").new(42,true,practice)
  var before=ui.game.export_snapshot()
  ui.render();await t.frames()
  var hero=ui.find_child("HeroArt",true,false)
  var sidebar=ui.find_child("EquipmentPortrait",true,false)
  t.check(hero.hero_sprite is Portrait and hero.hero_sprite.texture==sidebar.texture and sidebar.texture==Portrait.BOUND_SINGLE_GLOVE,"DISPLAY composite portrait reaches both arena and sidebar: "+practice)
  t.check(hero.hero_sprite.active_composite_layers==["single_glove"] and hero.hero_sprite.get_node("Overlay_thigh_root").texture==Portrait.SINGLE_GLOVE_THIGH.free,"DISPLAY arena retains composite layer and matching slice: "+practice)
  var exposed=ui.view.duplicate(true)
  var retained=Portrait.snapshot(exposed)
  exposed.composite_portrait_layers.clear();exposed.body_coverage.clear();exposed.bodies[0].occupied=not exposed.bodies[0].occupied
  t.check(retained==Portrait.snapshot(ui.view) and not retained.has("facts") and ui.game.export_snapshot()==before,"DISPLAY retained appearance is detached from mutable input and does not retain gameplay facts: "+practice)
 ui.display_settings.fixed_hero_portrait=saved_fixed;ui.restart(42);await t.frames()

# Anchor tables: coverage and opaque landing per base, witch without special_2, and the
# display conversion sharing _align_layers' formula (mouth origin lands on Overlay_mouth).
static func portrait_anchor_table(t) -> void:
 var script=Portrait
 var portrait=Portrait.new()
 portrait.size=Vector2(178,454)
 t.root.add_child(portrait)
 var ids=preload("res://data/equipment.gd").panel_groups().map(func(group):return group.id)
 var cases=[["original","free",Portrait.FREE,-1,false],["original","bound",Portrait.BOUND_BASE,0,false],["witch","sidebar",Portrait.WITCH_SIDEBAR,-1,true]]
 for row in cases:
  portrait.witch_portrait=row[4];portrait.variant=row[3];portrait.texture=row[2];portrait._align_layers()
  var base=script.anchor_tables[row[0]].bases[row[1]]
  var points=portrait.anchor_points()
  var expected=ids.filter(func(id):return row[0]!="witch" or id!="special_2")
  var keys=points.keys();keys.sort();expected.sort()
  t.check(keys==expected,"DISPLAY anchor table %s.%s covers every body group id: %s" % [row[0],row[1],keys])
  t.check((row[0]=="witch")!=points.has("special_2"),"DISPLAY anchor table %s.%s has special_2 only for the original character" % [row[0],row[1]])
  var image=row[2].get_image()
  var crop=Vector2(base.crop[0],base.crop[1])
  for id in base.anchors:
   var source=Vector2(base.anchors[id][0],base.anchors[id][1])
   # Bounds first: get_pixelv outside the image returns an opaque default Color.
   var local_base=Vector2i(source-crop)
   var inside=Rect2i(Vector2i.ZERO,image.get_size()).has_point(local_base)
   t.check(inside,"DISPLAY anchor %s.%s.%s lies inside the %s base image %s: %s" % [row[0],row[1],id,row[1],image.get_size(),local_base])
   var opaque=inside and image.get_pixelv(local_base).a>0.5
   # Bound legs are drawn by the leg slices on top of the torso-only base.
   for key in Portrait.leg_layers if row[1]=="bound" else []:
    var slice=Portrait.leg_layers[key].styles.plain.free.get_image()
    var local=Vector2i(source-Portrait.leg_layers[key].origin)
    if Rect2i(Vector2i.ZERO,slice.get_size()).has_point(local) and slice.get_pixelv(local).a>0.5:opaque=true
   t.check(opaque,"DISPLAY anchor %s.%s.%s lands on an opaque base pixel" % [row[0],row[1],id])
 # The original table repeats the overlay crops; both registrations must move together.
 var original=script.anchor_tables.original.bases
 for pair in [["free",Portrait.FREE_CROP],["bound",Portrait.BOUND_CROP]]:
  var table_crop=Vector2(original[pair[0]].crop[0],original[pair[0]].crop[1])
  t.check(table_crop==pair[1],"DISPLAY anchor table original.%s crop matches the overlay crop constant: %s vs %s" % [pair[0],table_crop,pair[1]])
 var bound=original.bound
 var saved=bound.anchors.mouth
 bound.anchors.mouth=[Portrait.LAYERS.mouth.origin.x,Portrait.LAYERS.mouth.origin.y]
 portrait.witch_portrait=false;portrait.variant=0;portrait.texture=Portrait.BOUND_BASE;portrait._align_layers()
 var mouth=portrait.anchor_points().get("mouth",Vector2.INF)
 bound.anchors.mouth=saved
 t.check(mouth.is_equal_approx(portrait.get_node("Overlay_mouth").position),"DISPLAY anchor at LAYERS.mouth origin converts to the Overlay_mouth position: %s vs %s" % [mouth,portrait.get_node("Overlay_mouth").position])
 portrait.queue_free();await t.frames()

static func portrait_refresh(t) -> void:
 var ui=t.ui
 ui.restart(20260906);await t.frames(8)
 var before=ui.game.export_snapshot()
 var hero=ui.find_child("HeroArt",true,false)
 var equipment=ui.find_child("EquipmentPortrait",true,false)
 var enemy=ui.find_child("EnemyArt_*",true,false)
 var layout_id=ui.layout.get_instance_id()
 var sprite=hero.hero_sprite
 var draws=[0,0,0]
 hero.draw.connect(func():draws[0]+=1)
 equipment.draw.connect(func():draws[1]+=1)
 enemy.draw.connect(func():draws[2]+=1)
 await t.frames(8)
 draws.assign([0,0,0])
 for count in range(3):
  ui.render(ui.view)
  await t.frames(3)
 t.check(ui.layout.get_instance_id()==layout_id,"DISPLAY scene root persists across ordinary view refreshes")
 t.check(ui.find_child("HeroArt",true,false)==hero and hero.hero_sprite==sprite,"DISPLAY unchanged hero keeps its arena and sprite instances")
 t.check(ui.find_child("EquipmentPortrait",true,false)==equipment and ui.find_child("EnemyArt_*",true,false)==enemy,"DISPLAY equipment and enemy portrait instances survive UI refreshes")
 t.check(draws==[0,0,0],"DISPLAY unrelated UI refreshes do not redraw portraits")
 t.check(not hero.is_processing() and not enemy.is_processing(),"DISPLAY portraits have no idle frame callbacks")
 t.check(ui.game.export_snapshot()==before,"DISPLAY retained scenes never mutate game state")
 # The procedural fallback must also stay idle (not just texture-backed enemies).
 var fallback=preload("res://ui/elements/arena.tscn").instantiate()
 fallback.mode="six_bind";fallback.size=Vector2(240,288)
 ui.add_child(fallback)
 var fallback_draws=[0]
 fallback.draw.connect(func():fallback_draws[0]+=1)
 await t.frames(8);fallback_draws[0]=0
 await t.frames(12)
 t.check(fallback_draws[0]==0 and not fallback.is_processing(),"DISPLAY procedural enemy portrait does not redraw every frame")
 ui.remove_child(fallback);fallback.queue_free()
 var changed=ui.view.duplicate(true)
 changed.posture="sit"
 hero.configure_hero(changed,false);await t.frames(3)
 t.check(hero.pose=="sit" and hero.hero_sprite.texture==preload("res://ui/pixel_art.gd").hero_texture("sit",ui.view.has_restraint_level),"DISPLAY posture changes update the existing hero scene")
 hero.configure_hero(ui.view,false);await t.frames(3)
 t.check(hero.pose==ui.view.posture,"DISPLAY restoring the pose restores the retained portrait")
 hero.configure_hero(ui.view,true);equipment.configure(ui.view,true);await t.frames(4)
 draws.assign([0,0,0])
 hero.configure_hero(changed,true);equipment.configure(changed,true);await t.frames(4)
 t.check(draws[0]==0 and draws[1]==0,"DISPLAY fixed portraits ignore posture changes that cannot alter their image")
 hero.configure_hero(ui.view,false);equipment.configure(ui.view,false);await t.frames(4)
 draws.assign([0,0,0])
 ui.display_settings.art_changed.emit("cards",enemy.template)
 ui.display_settings.art_changed.emit("enemies","unrelated_enemy")
 await t.frames(3)
 t.check(draws[2]==0,"DISPLAY unrelated art imports do not invalidate this enemy")
 var enemy_node=enemy.get_instance_id()
 ui.display_settings.art_changed.emit("enemies",enemy.template)
 await t.frames(3)
 t.check(enemy.get_instance_id()==enemy_node and draws[2]>0,"DISPLAY matching art imports refresh the existing enemy scene")

static func sidebar_refresh(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 ui.selected_slot="region_upper";ui.show_body=false;ui.render(ui.view);await t.frames(5)
 var panel=ui.find_child("BodyEquipmentPanel",true,false)
 var header=ui.body_buttons.region_upper
 var wrist=ui.body_buttons.wrist
 var before=ui.game.export_snapshot()
 t.check(header.name=="BodyPlus" and wrist==header,"DISPLAY closed overlay indexes the region and its parts on the + entry")
 for count in range(3):
  ui.render(ui.view);await t.frames(3)
 t.check(ui.body_buttons.region_upper==header and ui.body_buttons.wrist==wrist,"DISPLAY unchanged body controls retain their instances and input index")
 t.check(ui.game.export_snapshot()==before,"DISPLAY cached body presentation does not mutate gameplay")
 # Same visible facts in a fresh view must not depend on dictionary identity.
 ui.render(ui.view.duplicate(true));await t.frames(3)
 t.check(ui.body_buttons.wrist==wrist,"DISPLAY equivalent fresh projection retains body controls")
 ui.localization.set_locale("en_US");ui.render(ui.view);await t.frames(5)
 t.check(ui.body_buttons.region_upper==header and header.text=="+","DISPLAY language change keeps the + entry")
 ui.localization.set_locale("zh_CN");ui.render(ui.view);await t.frames(5)
 ui.game.add_fixture("upper_arm",4,10);ui.render();await t.frames(5)
 t.check(ui.body_buttons.region_upper==header and ui.body_buttons.wrist==header,"DISPLAY equipment changes keep the + entry and its index")
 var menu=await t.open_part_menu("wrist")
 t.check(menu!="" and ui.body_buttons.wrist.name=="BodySlot_wrist" and ui.body_buttons.wrist.get_theme_stylebox("hover").border_color==ui.Palette.color(&"accent.focus"),"DISPLAY a card's part menu refreshes body selection styles")
 ui._close_body_overlay();ui.render(ui.view);await t.frames(3)
 var full=panel.size.y
 var portrait=panel.get_node("Canvas/EquipmentPortrait");var stood=portrait.get_global_rect()
 panel.size.y=300;await t.frames(5)
 t.check(panel.get_global_rect().encloses(header.get_global_rect()),"DISPLAY shortened column keeps its + entry inside")
 panel.size.y=full;await t.frames(5)
 t.check(panel.get_global_rect().encloses(header.get_global_rect()) and portrait.get_global_rect()==stood and is_equal_approx(stood.end.y,ui._left_column().portrait_art.end.y),"DISPLAY resized column keeps the portrait standing on the floor of its area: "+str([stood,portrait.get_global_rect()]))

class GetViewCountingGame extends "res://tests/game_fixture.gd":
 var get_view_calls=0
 func get_view(demand: Array = []) -> Dictionary:
  get_view_calls+=1
  return super.get_view(demand)

class SubmitCountingGame extends GetViewCountingGame:
 var view_demands=[]
 func get_view(demand: Array = []) -> Dictionary:
  view_demands.append(demand.duplicate())
  return super.get_view(demand)
 var last_result={}
 func dispatch(cmd: Dictionary, expected_version: int) -> Dictionary:
  last_result=super.dispatch(cmd,expected_version)
  return last_result

class SubmitSaveProbe extends RefCounted:
 var writes=0
 func write_game(_game, _replace=false, _drawings={}) -> Dictionary:
  writes+=1
  return {"ok":true,"message":""}

class SubmitFeedbackProbe extends "res://ui/resource_feedback.gd":
 var calls=0
 var presented_version=-1
 func enqueue(events: Array, point: Vector2, instant_fields: Array=[]) -> void:
  calls+=1
  presented_version=host.view.version
  super.enqueue(events,point,instant_fields)

# Given a mounted battle, when local/full presentation and real submissions run,
# then node identity, committed projection, and success-only side effects agree.
static func submit_presents_local_dirty_or_full(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 t.check(ui.view.phase=="battle" and not ui.show_home and not ui.show_route and not ui.show_log and not ui.view.pressure.overloaded and not ui._takeover_locked() and not ui._selecting_hand() and ui.notice=="","SUBMIT PRESENT fixture is an ordinary mounted battle")
 var counting=SubmitCountingGame.new(42,false,"equipment",false)
 t.check(counting.restore_snapshot(ui.game.export_snapshot()).ok,"SUBMIT PRESENT counting game restores the live run")
 ui.game=counting
 # Restore advances version; synchronize once before measuring submissions.
 ui.render(counting.get_view());await t.frames()
 t.check(ui.view.version==counting.state.version,"SUBMIT PRESENT counting baseline uses the restored version")
 var baseline=counting.get_view_calls
 var before=counting.export_snapshot()
 var before_rng=counting.state.rng.duplicate(true)
 var header=ui.find_child("GameHeader",true,false)
 var hero=ui.find_child("HeroArt",true,false)
 var resources=ui.find_child("EnergyMedallion",true,false)
 var attacks=t.action_button("AttackActions","node")
 ui.present(["header","resources"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header and ui.find_child("HeroArt",true,false)==hero,"SUBMIT PRESENT two local sections preserve header and hero")
 t.check((resources==null or ui.find_child("EnergyMedallion",true,false)==resources) and (attacks==null or t.action_button("AttackActions","node")==attacks),"SUBMIT PRESENT unchanged resource and attack panels retain identity")
 t.check(counting.get_view_calls==baseline,"SUBMIT PRESENT local sections do not fetch a view")
 for dirty in [["*"],["header","not_a_section"],["page"]]:
  var old_header=ui.find_child("GameHeader",true,false).get_instance_id()
  ui.present(dirty);await t.frames()
  t.check(ui.find_child("GameHeader",true,false).get_instance_id()!=old_header,"SUBMIT PRESENT explicit full fallback replaces header: "+str(dirty))
  t.check(counting.get_view_calls==baseline,"SUBMIT PRESENT full fallback uses current view: "+str(dirty))
 t.check(counting.export_snapshot()==before and counting.state.rng==before_rng,"SUBMIT PRESENT read-only presentation preserves snapshot and RNG")
 var usable=ui.view.display_facts.filter(func(c):return c.valid and c.payload.get("kind","")=="attack" and c.payload.get("enemy","")!="")
 t.check(not usable.is_empty(),"SUBMIT PRESENT fixture has a valid enemy attack")
 if usable.is_empty(): return
 var attack=usable[0].duplicate(true)
 var version=ui.view.version
 var energy=ui.view.energy
 header=ui.find_child("GameHeader",true,false)
 hero=ui.find_child("HeroArt",true,false)
 var old_saves=ui.saves
 var old_persistence=ui.persistence_enabled
 var save_probe=SubmitSaveProbe.new()
 ui.saves=save_probe;ui.persistence_enabled=true
 if is_instance_valid(ui.resource_feedback):
  ui.remove_child(ui.resource_feedback);ui.resource_feedback.queue_free()
 var feedback=SubmitFeedbackProbe.new();feedback.host=ui;ui.add_child(feedback);ui.resource_feedback=feedback
 var outcome=ui.command_router.emit("attack",attack,version)
 t.check(outcome.submitted and counting.last_result.ok and feedback.calls==1 and feedback.presented_version==ui.view.version and ui.view.version>version,"SUBMIT PRESENT success feedback runs after the committed view is presented")
 await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header and ui.find_child("HeroArt",true,false)==hero and present_named_live_count(ui,"HeroArt")==1,"SUBMIT PRESENT battle attack preserves header and the single hero")
 var energy_label=ui.find_child("EnergyValue",true,false)
 t.check(ui.view.energy<energy and ui.view.energy==counting.state.energy and energy_label!=null and String(energy_label.text)==ui.game.number(ui.view.energy),"SUBMIT PRESENT attack payment appears in EnergyValue and committed view")
 t.check(counting.get_view_calls==baseline+1 and counting.export_snapshot()!=before and ui.view.version==counting.state.version,"SUBMIT PRESENT attack advances snapshot with exactly one get_view")
 var committed=counting.export_snapshot()
 var committed_rng=counting.state.rng.duplicate(true)
 var writes=save_probe.writes
 var feedback_calls=feedback.calls
 var damage_nodes=ui.find_children("DamageFeedback","",true,false).map(func(node):return node.get_instance_id())
 outcome=ui.command_router.emit("attack",attack,version)
 t.check(outcome.submitted and not counting.last_result.ok and String(counting.last_result.get("checkpoint",""))=="" and save_probe.writes==writes,"SUBMIT PRESENT stale rejection has no checkpoint and does not save")
 t.check(feedback.calls==feedback_calls and ui.find_children("DamageFeedback","",true,false).all(func(node):return node.get_instance_id() in damage_nodes),"SUBMIT PRESENT stale rejection creates no success feedback")
 await t.frames()
 t.check(counting.export_snapshot()==committed and counting.state.rng==committed_rng,"SUBMIT PRESENT stale rejection preserves snapshot and RNG")
 t.check(ui.notice!="" and ui.notice.contains("状态已更新，请重新选择行动。") and ui.notice.contains(String(counting.last_result.error)),"SUBMIT PRESENT stale rejection keeps the verbatim reason")
 t.check(ui.find_child("GameHeader",true,false)==header and counting.get_view_calls==baseline+2,"SUBMIT PRESENT stale rejection preserves header and fetches exactly one view")
 ui.saves=old_saves;ui.persistence_enabled=old_persistence
 ui.restart(42);await t.frames()
 await t.start_practice("StartEquipmentPractice")
 t.check(ui.view.phase!="battle","SUBMIT PRESENT practice reaches a non-battle page")
 var flows=ui.view.display_facts.filter(func(c):return c.valid and c.payload.get("kind","") in ["end","finish_rest"])
 t.check(not flows.is_empty(),"SUBMIT PRESENT non-battle fixture has a legal flow")
 if flows.is_empty(): return
 var old_header=ui.find_child("GameHeader",true,false).get_instance_id()
 version=ui.view.version
 ui.command_router.emit(String(flows[0].payload.kind),flows[0],version);await t.frames()
 t.check(ui.view.version>version and ui.find_child("GameHeader",true,false).get_instance_id()!=old_header,"SUBMIT PRESENT non-battle submission rebuilds the page")

# Given mounted overlays, when a legal battle attack submits, then those overlays unmount.
static func submit_unmounts_closed_overlay_sections(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 t.check(ui.view.phase=="battle" and not ui.show_home and not ui.show_route and not ui.show_log and not ui.view.pressure.overloaded and not ui._takeover_locked() and ui.find_child("GameHeader",true,false)!=null,"SUBMIT UNMOUNT hand fixture is a mounted battle")
 var counting=SubmitCountingGame.new(42,false,"equipment",false)
 t.check(counting.restore_snapshot(ui.game.export_snapshot()).ok,"SUBMIT UNMOUNT hand counting game restores the live run")
 ui.game=counting
 ui.render(counting.get_view());await t.frames()
 t.check(not ui.view.hand.is_empty(),"SUBMIT UNMOUNT hand fixture has a card")
 ui.open_hand_selection({"uid":ui.view.hand[0].uid,"free":false,"target":"","slot":""},ui.view.version);await t.frames()
 t.check(ui._selecting_hand() and ui.find_child("HandSelectionBar",true,false)!=null and ui.find_child("HandTargetCancel",true,false)!=null,"SUBMIT UNMOUNT opens HandSelectionBar before the attack")
 var baseline=counting.get_view_calls
 var usable=ui.view.display_facts.filter(func(c):return c.valid and c.payload.get("kind","")=="attack" and c.payload.get("enemy","")!="")
 t.check(not usable.is_empty(),"SUBMIT UNMOUNT hand fixture has a valid enemy attack")
 if usable.is_empty(): return
 ui.command_router.emit("attack",usable[0].duplicate(true),ui.view.version);await t.frames()
 t.check(ui.find_child("HandSelectionBar",true,false)==null and ui.find_child("HandTargetCancel",true,false)==null,"SUBMIT UNMOUNT attack removes HandSelectionBar and HandTargetCancel")
 t.check(present_named_live_count(ui,"HandSelectionBar")==0 and present_named_live_count(ui,"HandTargetCancel")==0,"SUBMIT UNMOUNT attack leaves no live hand overlay")
 t.check(counting.get_view_calls==baseline+2,"SUBMIT UNMOUNT hand attack fetches the demand projection plus the complete fallback (a nonempty dirty set whose overlay unmount turns the full predicate true)")
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 t.check(ui.view.phase=="battle" and not ui.show_home and not ui.show_route and not ui.show_log and not ui.view.pressure.overloaded and not ui._takeover_locked() and ui.find_child("GameHeader",true,false)!=null,"SUBMIT UNMOUNT details fixture is a mounted battle")
 counting=SubmitCountingGame.new(42,false,"equipment",false)
 t.check(counting.restore_snapshot(ui.game.export_snapshot()).ok,"SUBMIT UNMOUNT details counting game restores the live run")
 ui.game=counting
 ui.render(counting.get_view());await t.frames()
 await t.open_part_menu("wrist")
 t.check(ui.find_child("EquipmentDetails",true,false)!=null and ui.find_child("CloseEquipmentDetails",true,false)!=null,"SUBMIT UNMOUNT opens EquipmentDetails before the attack")
 baseline=counting.get_view_calls
 usable=ui.view.display_facts.filter(func(c):return c.valid and c.payload.get("kind","")=="attack" and c.payload.get("enemy","")!="")
 t.check(not usable.is_empty(),"SUBMIT UNMOUNT details fixture has a valid enemy attack")
 if usable.is_empty(): return
 ui.command_router.emit("attack",usable[0].duplicate(true),ui.view.version);await t.frames()
 t.check(ui.find_child("EquipmentDetails",true,false)==null and ui.find_child("CloseEquipmentDetails",true,false)==null,"SUBMIT UNMOUNT attack removes EquipmentDetails and CloseEquipmentDetails")
 t.check(present_named_live_count(ui,"EquipmentDetails")==0 and present_named_live_count(ui,"CloseEquipmentDetails")==0,"SUBMIT UNMOUNT attack leaves no live equipment details")
 t.check(counting.get_view_calls==baseline+2,"SUBMIT UNMOUNT details attack fetches the demand projection plus the complete fallback (a nonempty dirty set whose overlay unmount turns the full predicate true)")

static func present_visible_slot_names(ui) -> Array:
 var names=[]
 for node in ui.find_children("BodySlot_*","",true,false):
  if node.is_visible_in_tree(): names.append(String(node.name))
 names.sort()
 return names

# Parts are listed only by the part menu of a chosen card, for the one region on show.
static func present_expected_slot_names(ui) -> Array:
 var names=[]
 if ui._body_overlay_mode()!="card": return names
 for region in ui.view.body_regions:
  if region.id!=ui._body_overlay_region(): continue
  for body in region.members:
   names.append("BodySlot_"+String(body.id))
 names.sort()
 return names

static func present_routes_body_bar_or_full(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 ui.selected_slot="region_upper";ui.show_body=false;ui.render(ui.view);await t.frames(5)
 t.check(String(ui.view.phase)=="battle" and ui.find_child("GameHeader",true,false)!=null and is_instance_valid(ui.layout) and is_instance_valid(ui.layout.body),"DISPLAY present fixture is a battle page with header and body")
 var panel=ui.find_child("BodyEquipmentPanel",true,false)
 t.check(panel!=null and ui.body_buttons.wrist.name=="BodyPlus","DISPLAY present fixture has the portrait column with the overlay closed")
 var counting=GetViewCountingGame.new(42,false,"equipment",false)
 t.check(counting.restore_snapshot(ui.game.export_snapshot()).ok,"DISPLAY present counting wrapper restores the live run")
 ui.game=counting
 ui.render(ui.view);await t.frames(3)
 var baseline=counting.get_view_calls
 var before=ui.game.export_snapshot()
 var before_rng=ui.game.state.rng.duplicate(true)
 panel=ui.find_child("BodyEquipmentPanel",true,false)
 var header=ui.find_child("GameHeader",true,false)
 var wrist=ui.body_buttons.wrist
 t.check(is_instance_valid(header) and is_instance_valid(wrist),"DISPLAY present baseline has header and wrist control")
 var oracle=ui.layout.body._presentation_key(ui)
 ui.present(["body_bar"]);await t.frames()
 t.check(ui.layout.body._presentation_key(ui)==oracle,"DISPLAY present body_bar keeps the body presentation key")
 t.check(ui.find_child("GameHeader",true,false)==header,"DISPLAY present body_bar keeps GameHeader")
 t.check(ui.body_buttons.wrist==wrist,"DISPLAY present body_bar keeps wrist instance")
 t.check(ui.find_child("BodyEquipmentPanel",true,false)==panel,"DISPLAY present body_bar keeps the body dock")
 t.check(counting.get_view_calls==baseline,"DISPLAY present body_bar does not call get_view")
 t.check(is_instance_valid(ui.layout.hero) and ui.layout.hero.visible and is_instance_valid(ui.layout.body),"DISPLAY present body_bar end_frame keeps hero and body")
 t.check(ui.layout.enemies.values().all(func(group):return is_instance_valid(group)),"DISPLAY present body_bar end_frame keeps enemies")
 var header_before_star=ui.find_child("GameHeader",true,false)
 ui.present(["*"]);await t.frames()
 var header_after_star=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_star) and header_after_star.get_instance_id()!=header_before_star.get_instance_id(),"DISPLAY present * replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present * does not call get_view")
 var header_before_unknown=ui.find_child("GameHeader",true,false)
 ui.present(["not_a_section"]);await t.frames()
 var header_after_unknown=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_unknown) and header_after_unknown.get_instance_id()!=header_before_unknown.get_instance_id(),"DISPLAY present unknown section replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present unknown section does not call get_view")
 var header_after_full=header_after_unknown
 var wrist_before_mutation=ui.body_buttons.wrist
 var mutated=null
 for region in ui.view.body_regions:
  if region.id=="region_upper": mutated=region
 t.check(mutated!=null,"DISPLAY present mutation target exists in the view")
 var plus_hint=ui.layout.body.get_node("Canvas/BodyPlus/BodyPlusHint")
 mutated.count=int(mutated.count)+7
 ui.expanded_body_regions.append(mutated.id)
 var expected=present_expected_slot_names(ui)
 ui.present(["body_bar"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_full,"DISPLAY present body_bar after a view change keeps GameHeader")
 t.check(ui.body_buttons.wrist==wrist_before_mutation and plus_hint.visible,"DISPLAY present body_bar keeps the + entry and lights its hint dot")
 t.check(present_visible_slot_names(ui)==expected,"DISPLAY present body_bar visible slots match the mutated view")
 ui.expanded_body_regions.erase(mutated.id)
 ui.present(["body_bar"]);await t.frames()
 t.check(not plus_hint.visible and counting.get_view_calls==baseline,"DISPLAY present body_bar clears the hint dot without calling get_view")
 var snap=ui.view.duplicate(true)
 ui.present(["body_bar"],snap);await t.frames()
 t.check(counting.get_view_calls==baseline,"DISPLAY present body_bar snapshot does not call get_view")
 t.check(is_same(ui.view,snap),"DISPLAY present replaces view with the given snapshot")
 t.check(ui.game.export_snapshot()==before,"DISPLAY present does not mutate export_snapshot")
 t.check(ui.game.state.rng==before_rng,"DISPLAY present does not mutate random cursors")

static func present_header_button_count(header) -> int:
 return header.find_children("*","Button",true,false).size()

static func present_hand_live_count(ui, uid: String) -> int:
 var n=0
 for node in ui.find_children("HandCard_"+String(uid),"",true,false):
  if is_instance_valid(node) and node.is_inside_tree(): n+=1
 return n

static func present_named_live_count(ui, node_name: String) -> int:
 var n=0
 for node in ui.find_children(node_name,"",true,false):
  if is_instance_valid(node) and node.is_inside_tree(): n+=1
 return n

static func present_routes_header_or_full(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 t.check(String(ui.view.phase)=="battle" and ui.find_child("GameHeader",true,false)!=null,"DISPLAY header fixture is a battle page with GameHeader")
 var counting=GetViewCountingGame.new(42,false,"equipment",false)
 t.check(counting.restore_snapshot(ui.game.export_snapshot()).ok,"DISPLAY header counting wrapper restores the live run")
 ui.game=counting
 ui.render(ui.view);await t.frames(3)
 var baseline=counting.get_view_calls
 var before=ui.game.export_snapshot()
 var before_rng=ui.game.state.rng.duplicate(true)
 var header=ui.find_child("GameHeader",true,false)
 t.check(present_header_button_count(header)==6,"DISPLAY header baseline Button count is 6")
 var tutorial=header.find_child("OpenTutorial",true,false)
 var relics=ui.find_children("RelicStrip","",true,false)
 var relic=relics[0] if not relics.is_empty() else null
 var relic_count=relics.size()
 var oracle=header._presentation_key(ui)
 t.check(is_instance_valid(tutorial) and header.get_node("HeaderInfo/HeaderSecurity")!=null,"DISPLAY header baseline has OpenTutorial and HeaderSecurity")
 ui.present(["header"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header,"DISPLAY present header keeps GameHeader on first call")
 t.check(header.find_child("OpenTutorial",true,false).get_instance_id()==tutorial.get_instance_id(),"DISPLAY present header keeps OpenTutorial on first call")
 ui.present(["header"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header,"DISPLAY present header keeps GameHeader on second call")
 t.check(ui.find_children("GameHeader","",true,false).size()==1,"DISPLAY present header keeps a single GameHeader")
 t.check(present_header_button_count(header)==6,"DISPLAY present header does not stack Buttons")
 t.check(header.find_child("OpenTutorial",true,false).get_instance_id()==tutorial.get_instance_id(),"DISPLAY present header keeps OpenTutorial on second call")
 t.check(header.find_child("OpenStatus",true,false)!=null and header.find_child("OpenItems",true,false)!=null and header.find_child("OpenDeck",true,false)!=null and header.find_child("OpenMenu",true,false)!=null,"DISPLAY present header keeps named action buttons")
 var map_keys=0
 if header.find_child("OpenMap",true,false)!=null: map_keys+=1
 if header.find_child("OpenPrisonTutorial",true,false)!=null: map_keys+=1
 t.check(map_keys==1,"DISPLAY present header keeps one map or prison button")
 t.check(ui.find_children("RelicStrip","",true,false).size()==relic_count,"DISPLAY present header does not grow RelicStrip")
 t.check(relic==null or ui.find_child("RelicStrip",true,false)==relic,"DISPLAY present header keeps RelicStrip instance when present")
 t.check(is_instance_valid(ui.layout.hero) and ui.layout.hero.visible and is_instance_valid(ui.layout.body),"DISPLAY present header keeps hero and body")
 t.check(ui.layout.enemies.values().all(func(group):return is_instance_valid(group)),"DISPLAY present header keeps enemies")
 t.check(header._presentation_key(ui)==oracle,"DISPLAY present header keeps the presentation key")
 t.check(counting.get_view_calls==baseline,"DISPLAY present header does not call get_view")
 var header_before_star=ui.find_child("GameHeader",true,false)
 ui.present(["*"]);await t.frames()
 var header_after_star=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_star) and header_after_star.get_instance_id()!=header_before_star.get_instance_id(),"DISPLAY present * replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present * does not call get_view")
 var header_before_unknown=ui.find_child("GameHeader",true,false)
 ui.present(["not_a_section"]);await t.frames()
 var header_after_unknown=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_unknown) and header_after_unknown.get_instance_id()!=header_before_unknown.get_instance_id(),"DISPLAY present unknown section replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present unknown section does not call get_view")
 var header_after_full=header_after_unknown
 ui.view.security=int(ui.view.security)+3
 var expected_security=int(ui.view.security)
 ui.present(["header"]);await t.frames()
 header=ui.find_child("GameHeader",true,false)
 t.check(header==header_after_full,"DISPLAY present header after a key change keeps GameHeader")
 t.check(String(header.get_node("HeaderInfo/HeaderSecurity").text).contains(str(expected_security)),"DISPLAY present header shows the mutated security")
 t.check(present_header_button_count(header)==6,"DISPLAY present header after a key change does not stack Buttons")
 t.check(counting.get_view_calls==baseline,"DISPLAY present header after a key change does not call get_view")
 var header_after_mutation=header
 ui.present(["body_bar"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present body_bar still keeps GameHeader")
 var header_before_page=ui.find_child("GameHeader",true,false)
 ui.present(["page"]);await t.frames()
 var header_after_page=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_page) and header_after_page.get_instance_id()!=header_before_page.get_instance_id(),"DISPLAY present page replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present page does not call get_view")
 var snap=ui.view.duplicate(true)
 ui.present(["header"],snap);await t.frames()
 t.check(counting.get_view_calls==baseline,"DISPLAY present header snapshot does not call get_view")
 t.check(is_same(ui.view,snap),"DISPLAY present header replaces view with the given snapshot")
 t.check(ui.game.export_snapshot()==before,"DISPLAY present header does not mutate export_snapshot")
 t.check(ui.game.state.rng==before_rng,"DISPLAY present header does not mutate random cursors")

static func present_routes_relics_or_full(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 t.check(String(ui.view.phase)=="battle" and ui.find_child("GameHeader",true,false)!=null,"DISPLAY relics fixture is a battle page with GameHeader")
 t.check(not ui.view.relics.is_empty(),"DISPLAY relics fixture has a non-empty relics view")
 var first_id=String(ui.view.relics[0].id)
 t.check(ui.find_children("RelicStrip","",true,false).size()==1 and ui.find_child("RelicShortcut_"+first_id,true,false)!=null,"DISPLAY relics fixture has one RelicStrip and the first RelicShortcut")
 var counting=GetViewCountingGame.new(42,false,"equipment",false)
 t.check(counting.restore_snapshot(ui.game.export_snapshot()).ok,"DISPLAY relics counting wrapper restores the live run")
 ui.game=counting
 ui.render(ui.view);await t.frames(3)
 var baseline=counting.get_view_calls
 var before=ui.game.export_snapshot()
 var before_rng=ui.game.state.rng.duplicate(true)
 var header=ui.find_child("GameHeader",true,false)
 var strip=ui.find_child("RelicStrip",true,false)
 var shortcut=ui.find_child("RelicShortcut_"+first_id,true,false)
 var wrist=ui.body_buttons.get("wrist")
 t.check(is_instance_valid(header) and is_instance_valid(strip) and is_instance_valid(shortcut),"DISPLAY relics baseline has header, strip, and shortcut")
 ui.present(["relics"]);await t.frames()
 ui.present(["relics"]);await t.frames()
 t.check(ui.find_child("RelicStrip",true,false)==strip,"DISPLAY present relics keeps RelicStrip on key hit")
 t.check(ui.find_children("RelicStrip","",true,false).size()==1,"DISPLAY present relics keeps a single RelicStrip")
 t.check(ui.find_child("RelicShortcut_"+first_id,true,false)==shortcut,"DISPLAY present relics keeps RelicShortcut instance")
 t.check(ui.find_children("RelicShortcut_"+first_id,"",true,false).size()==1,"DISPLAY present relics keeps a single RelicShortcut for the same id")
 t.check(ui.find_child("GameHeader",true,false)==header,"DISPLAY present relics keeps GameHeader")
 t.check(wrist==null or ui.body_buttons.wrist==wrist,"DISPLAY present relics keeps wrist instance")
 t.check(is_instance_valid(ui.layout.hero) and ui.layout.hero.visible and is_instance_valid(ui.layout.body),"DISPLAY present relics keeps hero and body")
 t.check(ui.layout.enemies.values().all(func(group):return is_instance_valid(group)),"DISPLAY present relics keeps enemies")
 t.check(counting.get_view_calls==baseline,"DISPLAY present relics does not call get_view")
 var header_before_star=ui.find_child("GameHeader",true,false)
 ui.present(["*"]);await t.frames()
 var header_after_star=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_star) and header_after_star.get_instance_id()!=header_before_star.get_instance_id(),"DISPLAY present * replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present * does not call get_view")
 var header_before_unknown=ui.find_child("GameHeader",true,false)
 ui.present(["not_a_section"]);await t.frames()
 var header_after_unknown=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_unknown) and header_after_unknown.get_instance_id()!=header_before_unknown.get_instance_id(),"DISPLAY present unknown section replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present unknown section does not call get_view")
 var header_after_full=header_after_unknown
 var strip_before_mutation=ui.find_child("RelicStrip",true,false)
 ui.view.relics[0].counter={"text":"probe","detail":"probe detail"}
 ui.present(["relics"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_full,"DISPLAY present relics after a key change keeps GameHeader")
 var strip_after_mutation=ui.find_child("RelicStrip",true,false)
 t.check(is_instance_valid(strip_after_mutation) and strip_after_mutation.get_instance_id()!=strip_before_mutation.get_instance_id(),"DISPLAY present relics rebuilds RelicStrip when the presentation key changes")
 var badge=ui.find_child("RelicCounter",true,false)
 t.check(badge!=null and String(badge.text)=="probe","DISPLAY present relics shows the mutated counter")
 t.check(ui.find_children("RelicStrip","",true,false).size()==1,"DISPLAY present relics after a key change keeps a single RelicStrip")
 t.check(counting.get_view_calls==baseline,"DISPLAY present relics after a key change does not call get_view")
 var header_after_mutation=ui.find_child("GameHeader",true,false)
 ui.present(["header"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present header still keeps GameHeader")
 t.check(ui.find_child("RelicStrip",true,false)==strip_after_mutation,"DISPLAY present header does not replace RelicStrip")
 var header_after_header=ui.find_child("GameHeader",true,false)
 ui.present(["body_bar"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_header,"DISPLAY present body_bar still keeps GameHeader")
 t.check(ui.find_child("RelicStrip",true,false)==strip_after_mutation,"DISPLAY present body_bar does not replace RelicStrip")
 t.check(ui.find_children("RelicStrip","",true,false).size()==1,"DISPLAY present body_bar keeps a single RelicStrip")
 var header_before_page=ui.find_child("GameHeader",true,false)
 ui.present(["page"]);await t.frames()
 var header_after_page=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_page) and header_after_page.get_instance_id()!=header_before_page.get_instance_id(),"DISPLAY present page replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present page does not call get_view")
 var snap=ui.view.duplicate(true)
 ui.present(["relics"],snap);await t.frames()
 t.check(counting.get_view_calls==baseline,"DISPLAY present relics snapshot does not call get_view")
 t.check(is_same(ui.view,snap),"DISPLAY present relics replaces view with the given snapshot")
 t.check(ui.game.export_snapshot()==before,"DISPLAY present relics does not mutate export_snapshot")
 t.check(ui.game.state.rng==before_rng,"DISPLAY present relics does not mutate random cursors")
 t.check(not ui.find_children("RelicStrip","",true,false).is_empty(),"DISPLAY relics snapshot path still has a RelicStrip")
 var extra_host=Control.new();ui.layout.add_child(extra_host)
 var extra=ScrollContainer.new();extra.name="RelicStrip"
 extra_host.add_child(extra)
 t.check(ui.find_children("RelicStrip","",true,false).size()==2,"DISPLAY relics duplicate RelicStrip fixture has two strips")
 ui.present(["relics"]);await t.frames()
 t.check(ui.find_children("RelicStrip","",true,false).size()==1,"DISPLAY present relics collapses extra RelicStrip to one")
 var host=VBoxContainer.new();host.name="RouteMapColumn"
 ui.layout.add_child(host)
 var live=ui.find_child("RelicStrip",true,false)
 live.reparent(host)
 live.custom_minimum_size=Vector2(0,48)
 live.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 live.position=Vector2.ZERO
 var map_scroll=ScrollContainer.new();map_scroll.name="TowerMapScroll"
 host.add_child(map_scroll)
 t.check(live.get_index()==0 and host.get_child(1)==map_scroll,"DISPLAY relics host fixture has RelicStrip then TowerMapScroll")
 ui.view.relics[0].counter={"text":"host-probe","detail":"host probe"}
 ui.present(["relics"]);await t.frames()
 var rebuilt=ui.find_child("RelicStrip",true,false)
 t.check(is_instance_valid(rebuilt) and rebuilt.get_parent()==host,"DISPLAY present relics rebuild keeps RelicStrip parent")
 t.check(rebuilt.get_index()==0,"DISPLAY present relics rebuild keeps RelicStrip at child index 0")
 t.check(host.get_child_count()>1 and host.get_child(1)==map_scroll,"DISPLAY present relics rebuild keeps TowerMapScroll as the next sibling")
 t.check(rebuilt.position==Vector2.ZERO,"DISPLAY present relics rebuild keeps RelicStrip position")
 t.check(rebuilt.size_flags_horizontal==Control.SIZE_EXPAND_FILL,"DISPLAY present relics rebuild keeps RelicStrip size flags")
 t.check(ui.find_children("RelicStrip","",true,false).size()==1,"DISPLAY present relics rebuild under host keeps a single RelicStrip")
 var header_before_empty=ui.find_child("GameHeader",true,false)
 ui.view.relics=[]
 ui.present(["relics"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_before_empty,"DISPLAY present relics empty view keeps GameHeader")
 t.check(ui.find_children("RelicStrip","",true,false).is_empty(),"DISPLAY present relics unloads RelicStrip when view relics are empty")
 t.check(counting.get_view_calls==baseline,"DISPLAY present relics empty unload does not call get_view")
 t.check(ui.game.export_snapshot()==before,"DISPLAY present relics empty unload does not mutate export_snapshot")
 t.check(ui.game.state.rng==before_rng,"DISPLAY present relics empty unload does not mutate random cursors")
 var leftover=ScrollContainer.new();leftover.name="RelicStrip"
 ui.layout.add_child(leftover)
 t.check(ui.find_children("RelicStrip","",true,false).size()==1,"DISPLAY relics leftover RelicStrip fixture has one strip")
 ui.present(["relics"]);await t.frames()
 t.check(ui.find_children("RelicStrip","",true,false).is_empty(),"DISPLAY present relics unloads leftover RelicStrip when view relics stay empty")
 t.check(counting.get_view_calls==baseline,"DISPLAY present relics leftover unload does not call get_view")

static func present_routes_hand_or_full(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 t.check(String(ui.view.phase)=="battle" and ui.find_child("GameHeader",true,false)!=null and not ui.view.hand.is_empty() and not bool(ui.view.pressure.overloaded),"DISPLAY hand fixture is a battle page with a non-empty non-overloaded hand")
 var first_uid=String(ui.view.hand[0].uid)
 var counting=GetViewCountingGame.new(42,false,"equipment",false)
 t.check(counting.restore_snapshot(ui.game.export_snapshot()).ok,"DISPLAY hand counting wrapper restores the live run")
 ui.game=counting
 ui.render(ui.view);await t.frames(3)
 var baseline=counting.get_view_calls
 var before=ui.game.export_snapshot()
 var before_rng=ui.game.state.rng.duplicate(true)
 var header=ui.find_child("GameHeader",true,false)
 var relics=ui.find_children("RelicStrip","",true,false)
 var relic=relics[0] if not relics.is_empty() else null
 var first_card=ui.card_buttons.get(first_uid)
 var wrist=ui.body_buttons.get("wrist")
 t.check(is_instance_valid(header) and is_instance_valid(first_card),"DISPLAY hand baseline has GameHeader and first card button")
 ui.present(["hand"]);await t.frames()
 ui.present(["hand"]);await t.frames()
 t.check(ui.card_buttons.get(first_uid)==first_card,"DISPLAY present hand keeps first card instance")
 t.check(present_hand_live_count(ui,first_uid)==1,"DISPLAY present hand keeps one live button per uid")
 t.check(ui.card_buttons.size()==ui.view.hand.size(),"DISPLAY present hand card_buttons keys match hand size")
 t.check(ui.find_child("GameHeader",true,false)==header,"DISPLAY present hand keeps GameHeader")
 t.check(relic==null or ui.find_child("RelicStrip",true,false)==relic,"DISPLAY present hand keeps RelicStrip instance when present")
 t.check(wrist==null or ui.body_buttons.wrist==wrist,"DISPLAY present hand keeps wrist instance")
 t.check(is_instance_valid(ui.layout.hero) and ui.layout.hero.visible and is_instance_valid(ui.layout.body),"DISPLAY present hand keeps hero and body")
 t.check(ui.layout.enemies.values().all(func(group):return is_instance_valid(group)),"DISPLAY present hand keeps enemies")
 t.check(counting.get_view_calls==baseline,"DISPLAY present hand does not call get_view")
 var header_before_star=ui.find_child("GameHeader",true,false)
 ui.present(["*"]);await t.frames()
 var header_after_star=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_star) and header_after_star.get_instance_id()!=header_before_star.get_instance_id(),"DISPLAY present * replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present * does not call get_view")
 var header_before_unknown=ui.find_child("GameHeader",true,false)
 ui.present(["not_a_section"]);await t.frames()
 var header_after_unknown=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_unknown) and header_after_unknown.get_instance_id()!=header_before_unknown.get_instance_id(),"DISPLAY present unknown section replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present unknown section does not call get_view")
 var header_after_full=header_after_unknown
 var card_before_mutation=ui.card_buttons.get(first_uid)
 if bool(ui.card_faces.get(first_uid,false)): await t.flip(first_uid)
 var face="free" if bool(ui.card_faces.get(first_uid,false)) else "bound"
 var subtree_before=present_hand_nodes(card_before_mutation)
 var av=ui.view.hand[0].availability[face]
 av.text="probe-hand";av.usable=false;av.dim=true
 ui.present(["hand"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_full,"DISPLAY present hand after a key change keeps GameHeader")
 var card_after_mutation=ui.card_buttons.get(first_uid)
 t.check(is_instance_valid(card_after_mutation) and card_after_mutation.get_instance_id()==card_before_mutation.get_instance_id(),"DISPLAY present hand keeps the card and rewrites its values when the presentation key changes")
 var availability=card_after_mutation.find_child("CardAvailability",true,false)
 t.check(availability!=null and String(availability.text).contains("probe-hand"),"DISPLAY present hand shows the mutated availability")
 t.check(present_hand_nodes(card_after_mutation)==subtree_before,"DISPLAY present hand rewrites the key-changed card in place with zero create and zero destroy: "+str(present_hand_lost(present_hand_nodes(card_after_mutation),subtree_before)))
 t.check(present_hand_live_count(ui,first_uid)==1,"DISPLAY present hand after a key change keeps one live button per uid")
 t.check(counting.get_view_calls==baseline,"DISPLAY present hand after a key change does not call get_view")
 var header_after_mutation=ui.find_child("GameHeader",true,false)
 var card_after_hand_mutation=ui.card_buttons.get(first_uid)
 ui.present(["header"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present header still keeps GameHeader")
 t.check(ui.card_buttons.get(first_uid)==card_after_hand_mutation,"DISPLAY present header does not replace the hand card")
 ui.present(["body_bar"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present body_bar still keeps GameHeader")
 t.check(ui.card_buttons.get(first_uid)==card_after_hand_mutation,"DISPLAY present body_bar does not replace the hand card")
 ui.present(["relics"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present relics still keeps GameHeader")
 t.check(ui.card_buttons.get(first_uid)==card_after_hand_mutation,"DISPLAY present relics does not replace the hand card")
 var header_before_page=ui.find_child("GameHeader",true,false)
 ui.present(["page"]);await t.frames()
 var header_after_page=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_page) and header_after_page.get_instance_id()!=header_before_page.get_instance_id(),"DISPLAY present page replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present page does not call get_view")
 var snap=ui.view.duplicate(true)
 ui.present(["hand"],snap);await t.frames()
 t.check(counting.get_view_calls==baseline,"DISPLAY present hand snapshot does not call get_view")
 t.check(is_same(ui.view,snap),"DISPLAY present hand replaces view with the given snapshot")
 t.check(ui.game.export_snapshot()==before,"DISPLAY present does not mutate export_snapshot")
 t.check(ui.game.state.rng==before_rng,"DISPLAY present does not mutate random cursors")

static func present_routes_actions_or_full(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 t.check(String(ui.view.phase)=="battle" and ui.find_child("GameHeader",true,false)!=null and not bool(ui.view.pressure.overloaded) and not ui._selecting_hand() and ui.view.card_chain.is_empty() and not bool(ui.view.reward_panel.active),"DISPLAY actions fixture is a battle page without full-render extras")
 t.check(t.action_button("AttackActions","node")!=null and t.action_button("DeepBreath","node")!=null,"DISPLAY actions fixture has AttackActions and DeepBreath")
 var counting=GetViewCountingGame.new(42,false,"equipment",false)
 t.check(counting.restore_snapshot(ui.game.export_snapshot()).ok,"DISPLAY actions counting wrapper restores the live run")
 ui.game=counting
 ui.render(ui.view);await t.frames(3)
 var baseline=counting.get_view_calls
 var before=ui.game.export_snapshot()
 var before_rng=ui.game.state.rng.duplicate(true)
 var header=ui.find_child("GameHeader",true,false)
 var relics=ui.find_children("RelicStrip","",true,false)
 var relic=relics[0] if not relics.is_empty() else null
 var rail=t.action_button("AttackActions","node")
 var breath=t.action_button("DeepBreath","node")
 var wrist=ui.body_buttons.get("wrist")
 t.check(is_instance_valid(header) and is_instance_valid(rail) and is_instance_valid(breath),"DISPLAY actions baseline has header, AttackActions, and DeepBreath")
 ui.present(["actions"]);await t.frames()
 ui.present(["actions"]);await t.frames()
 t.check(t.action_button("AttackActions","node")==rail,"DISPLAY present actions keeps AttackActions on key hit")
 t.check(ui.find_children("AttackActions","",true,false).size()==1,"DISPLAY present actions keeps a single AttackActions")
 t.check(t.action_button("DeepBreath","node")==breath,"DISPLAY present actions keeps DeepBreath instance")
 t.check(ui.find_children("DeepBreath","",true,false).size()==1,"DISPLAY present actions keeps a single DeepBreath")
 t.check(ui.find_children("ActionMenuButton","",true,false).size()==1,"DISPLAY present actions keeps a single ActionMenuButton")
 t.check(ui.find_child("GameHeader",true,false)==header,"DISPLAY present actions keeps GameHeader")
 t.check(relic==null or ui.find_child("RelicStrip",true,false)==relic,"DISPLAY present actions keeps RelicStrip instance when present")
 t.check(wrist==null or ui.body_buttons.wrist==wrist,"DISPLAY present actions keeps wrist instance")
 t.check(is_instance_valid(ui.layout.hero) and ui.layout.hero.visible and is_instance_valid(ui.layout.body),"DISPLAY present actions keeps hero and body")
 t.check(ui.layout.enemies.values().all(func(group):return is_instance_valid(group)),"DISPLAY present actions keeps enemies")
 t.check(counting.get_view_calls==baseline,"DISPLAY present actions does not call get_view")
 var header_before_star=ui.find_child("GameHeader",true,false)
 ui.present(["*"]);await t.frames()
 var header_after_star=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_star) and header_after_star.get_instance_id()!=header_before_star.get_instance_id(),"DISPLAY present * replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present * does not call get_view")
 var header_before_unknown=ui.find_child("GameHeader",true,false)
 ui.present(["not_a_section"]);await t.frames()
 var header_after_unknown=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_unknown) and header_after_unknown.get_instance_id()!=header_before_unknown.get_instance_id(),"DISPLAY present unknown section replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present unknown section does not call get_view")
 var header_after_full=header_after_unknown
 var breath_before_mutation=t.action_button("DeepBreath","node").get_instance_id()
 var probe=null
 for fact in ui.view.display_facts:
  if String(fact.get("group",""))=="pressure" and String(fact.payload.get("kind",""))=="calm":
   probe=fact
   break
 t.check(probe!=null,"DISPLAY actions mutation target exists")
 probe.label="probe-actions"
 ui.present(["actions"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_full,"DISPLAY present actions after a key change keeps GameHeader")
 breath=t.action_button("DeepBreath","node")
 t.check(is_instance_valid(breath) and breath.get_instance_id()!=breath_before_mutation,"DISPLAY present actions rebuilds DeepBreath when the presentation key changes")
 t.check(t.visible_text(breath).contains("probe-actions"),"DISPLAY present actions shows the mutated calm label")
 t.check(ui.find_children("AttackActions","",true,false).size()==1,"DISPLAY present actions after a key change keeps a single AttackActions")
 t.check(counting.get_view_calls==baseline,"DISPLAY present actions after a key change does not call get_view")
 var header_after_mutation=ui.find_child("GameHeader",true,false)
 var rail_after_actions_mutation=t.action_button("AttackActions","node")
 ui.present(["header"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present header still keeps GameHeader")
 t.check(t.action_button("AttackActions","node")==rail_after_actions_mutation,"DISPLAY present header does not replace AttackActions")
 ui.present(["body_bar"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present body_bar still keeps GameHeader")
 t.check(t.action_button("AttackActions","node")==rail_after_actions_mutation,"DISPLAY present body_bar does not replace AttackActions")
 ui.present(["relics"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present relics still keeps GameHeader")
 t.check(t.action_button("AttackActions","node")==rail_after_actions_mutation,"DISPLAY present relics does not replace AttackActions")
 ui.present(["hand"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present hand still keeps GameHeader")
 t.check(t.action_button("AttackActions","node")==rail_after_actions_mutation,"DISPLAY present hand does not replace AttackActions")
 var header_before_page=ui.find_child("GameHeader",true,false)
 ui.present(["page"]);await t.frames()
 var header_after_page=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_page) and header_after_page.get_instance_id()!=header_before_page.get_instance_id(),"DISPLAY present page replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present page does not call get_view")
 var snap=ui.view.duplicate(true)
 ui.present(["actions"],snap);await t.frames()
 t.check(counting.get_view_calls==baseline,"DISPLAY present actions snapshot does not call get_view")
 t.check(is_same(ui.view,snap),"DISPLAY present actions replaces view with the given snapshot")
 t.check(ui.game.export_snapshot()==before,"DISPLAY present does not mutate export_snapshot")
 t.check(ui.game.state.rng==before_rng,"DISPLAY present does not mutate random cursors")

static func present_routes_posture_or_full(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 t.check(String(ui.view.phase)=="battle" and not ui.show_route and ui.find_child("GameHeader",true,false)!=null and not bool(ui.view.pressure.overloaded),"DISPLAY posture fixture is a battle page with GameHeader")
 t.check(t.action_button("Posture_sit","node")!=null,"DISPLAY posture fixture has Posture_sit")
 var counting=GetViewCountingGame.new(42,false,"equipment",false)
 t.check(counting.restore_snapshot(ui.game.export_snapshot()).ok,"DISPLAY posture counting wrapper restores the live run")
 ui.game=counting
 ui.render(ui.view);await t.frames(3)
 var baseline=counting.get_view_calls
 var before=ui.game.export_snapshot()
 var before_rng=ui.game.state.rng.duplicate(true)
 var header=ui.find_child("GameHeader",true,false)
 var relics=ui.find_children("RelicStrip","",true,false)
 var relic=relics[0] if not relics.is_empty() else null
 var rail=t.action_button("AttackActions","node")
 var sit=t.action_button("Posture_sit","node")
 var wall=t.action_button("WallMove_toward","node")
 var end_button=ui.find_child("EndTurnButton",true,false)
 var wrist=ui.body_buttons.get("wrist")
 t.check(is_instance_valid(header) and is_instance_valid(sit),"DISPLAY posture baseline has header and Posture_sit")
 ui.present(["posture"]);await t.frames()
 ui.present(["posture"]);await t.frames()
 t.check(t.action_button("Posture_sit","node")==sit,"DISPLAY present posture keeps Posture_sit instance")
 t.check(present_named_live_count(ui,"Posture_sit")==1,"DISPLAY present posture keeps a single Posture_sit")
 t.check(wall==null or t.action_button("WallMove_toward","node")==wall,"DISPLAY present posture keeps WallMove_toward instance when present")
 t.check(wall==null or present_named_live_count(ui,"WallMove_toward")==1,"DISPLAY present posture keeps a single WallMove_toward when present")
 t.check(ui.find_child("GameHeader",true,false)==header,"DISPLAY present posture keeps GameHeader")
 t.check(relic==null or ui.find_child("RelicStrip",true,false)==relic,"DISPLAY present posture keeps RelicStrip instance when present")
 t.check(rail==null or t.action_button("AttackActions","node")==rail,"DISPLAY present posture keeps AttackActions instance when present")
 t.check(end_button==null or ui.find_child("EndTurnButton",true,false)==end_button,"DISPLAY present posture keeps EndTurnButton instance when present")
 t.check(wrist==null or ui.body_buttons.wrist==wrist,"DISPLAY present posture keeps wrist instance")
 t.check(is_instance_valid(ui.layout.hero) and ui.layout.hero.visible and is_instance_valid(ui.layout.body),"DISPLAY present posture keeps hero and body")
 t.check(ui.layout.enemies.values().all(func(group):return is_instance_valid(group)),"DISPLAY present posture keeps enemies")
 t.check(counting.get_view_calls==baseline,"DISPLAY present posture does not call get_view")
 var header_before_star=ui.find_child("GameHeader",true,false)
 ui.present(["*"]);await t.frames()
 var header_after_star=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_star) and header_after_star.get_instance_id()!=header_before_star.get_instance_id(),"DISPLAY present * replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present * does not call get_view")
 var header_before_unknown=ui.find_child("GameHeader",true,false)
 ui.present(["not_a_section"]);await t.frames()
 var header_after_unknown=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_unknown) and header_after_unknown.get_instance_id()!=header_before_unknown.get_instance_id(),"DISPLAY present unknown section replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present unknown section does not call get_view")
 var header_after_full=header_after_unknown
 var end_after_full=ui.find_child("EndTurnButton",true,false)
 var choices_before_mutation=t.action_button("Posture_sit","node")
 var probe=null
 for fact in ui.view.display_facts:
  if String(fact.get("group",""))=="posture" and bool(fact.payload.get("adjacent",false)) and String(fact.payload.get("dest",""))=="sit" and not bool(fact.payload.get("wall",false)):
   probe=fact
   break
 t.check(probe!=null,"DISPLAY posture mutation target exists")
 probe.cost=99
 ui.present(["posture"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_full,"DISPLAY present posture after a key change keeps GameHeader")
 var choices_after_mutation=t.action_button("Posture_sit","node")
 t.check(is_instance_valid(choices_after_mutation) and choices_after_mutation.get_instance_id()!=choices_before_mutation.get_instance_id(),"DISPLAY present posture rebuilds Posture_sit when the presentation key changes")
 sit=t.action_button("Posture_sit","node")
 t.check(sit!=null and sit.get_node("BasicActionEnergy/EnergyCost").text=="99","DISPLAY present posture shows the mutated sit cost")
 t.check(present_named_live_count(ui,"Posture_sit")==1,"DISPLAY present posture after a key change keeps a single Posture_sit")
 t.check(end_after_full==null or ui.find_child("EndTurnButton",true,false)==end_after_full,"DISPLAY present posture after a key change keeps EndTurnButton")
 t.check(counting.get_view_calls==baseline,"DISPLAY present posture after a key change does not call get_view")
 var header_after_mutation=ui.find_child("GameHeader",true,false)
 var choices_after_posture_mutation=t.action_button("Posture_sit","node")
 ui.present(["header"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present header still keeps GameHeader")
 t.check(t.action_button("Posture_sit","node")==choices_after_posture_mutation,"DISPLAY present header does not replace Posture_sit")
 ui.present(["body_bar"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present body_bar still keeps GameHeader")
 t.check(t.action_button("Posture_sit","node")==choices_after_posture_mutation,"DISPLAY present body_bar does not replace Posture_sit")
 ui.present(["relics"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present relics still keeps GameHeader")
 t.check(t.action_button("Posture_sit","node")==choices_after_posture_mutation,"DISPLAY present relics does not replace Posture_sit")
 ui.present(["hand"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present hand still keeps GameHeader")
 t.check(t.action_button("Posture_sit","node")==choices_after_posture_mutation,"DISPLAY present hand does not replace Posture_sit")
 ui.present(["actions"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present actions still keeps GameHeader")
 t.check(t.action_button("Posture_sit","node")==choices_after_posture_mutation,"DISPLAY present actions does not replace Posture_sit")
 var header_before_page=ui.find_child("GameHeader",true,false)
 ui.present(["page"]);await t.frames()
 var header_after_page=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_page) and header_after_page.get_instance_id()!=header_before_page.get_instance_id(),"DISPLAY present page replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present page does not call get_view")
 var snap=ui.view.duplicate(true)
 ui.present(["posture"],snap);await t.frames()
 t.check(counting.get_view_calls==baseline,"DISPLAY present posture snapshot does not call get_view")
 t.check(is_same(ui.view,snap),"DISPLAY present posture replaces view with the given snapshot")
 t.check(ui.game.export_snapshot()==before,"DISPLAY present does not mutate export_snapshot")
 t.check(ui.game.state.rng==before_rng,"DISPLAY present does not mutate random cursors")

static func present_routes_resources_or_full(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 t.check(String(ui.view.phase)=="battle" and not ui.show_route and ui.find_child("GameHeader",true,false)!=null and not bool(ui.view.pressure.overloaded),"DISPLAY resources fixture is a battle page with GameHeader")
 t.check(ui.find_child("EnergyMedallion",true,false)!=null and ui.find_child("EnergyValue",true,false)!=null and ui.find_child("EndTurnButton",true,false)!=null,"DISPLAY resources fixture has EnergyMedallion, EnergyValue, and EndTurnButton")
 var counting=GetViewCountingGame.new(42,false,"equipment",false)
 t.check(counting.restore_snapshot(ui.game.export_snapshot()).ok,"DISPLAY resources counting wrapper restores the live run")
 ui.game=counting
 ui.render(ui.view);await t.frames(3)
 var baseline=counting.get_view_calls
 var before=ui.game.export_snapshot()
 var before_rng=ui.game.state.rng.duplicate(true)
 var header=ui.find_child("GameHeader",true,false)
 var relics=ui.find_children("RelicStrip","",true,false)
 var relic=relics[0] if not relics.is_empty() else null
 var rail=t.action_button("AttackActions","node")
 var sit=t.action_button("Posture_sit","node")
 var panel=ui.find_child("EnergyMedallion",true,false)
 var energy=ui.find_child("EnergyValue",true,false)
 var end_button=ui.find_child("EndTurnButton",true,false)
 var draw_pile=ui.find_child("DrawPileButton",true,false)
 var wrist=ui.body_buttons.get("wrist")
 var hero_overload=ui.find_child("HeroOverload",true,false)
 var hero_mana=ui.find_child("HeroMana",true,false)
 t.check(is_instance_valid(header) and is_instance_valid(panel) and is_instance_valid(energy) and is_instance_valid(end_button) and is_instance_valid(draw_pile),"DISPLAY resources baseline has header and resource bar")
 ui.present(["resources"]);await t.frames()
 ui.present(["resources"]);await t.frames()
 t.check(ui.find_child("EnergyMedallion",true,false)==panel,"DISPLAY present resources keeps EnergyMedallion on key hit")
 t.check(present_named_live_count(ui,"EnergyMedallion")==1,"DISPLAY present resources keeps a single EnergyMedallion")
 t.check(ui.find_child("EnergyValue",true,false)==energy,"DISPLAY present resources keeps EnergyValue instance")
 t.check(present_named_live_count(ui,"EnergyValue")==1,"DISPLAY present resources keeps a single EnergyValue")
 t.check(ui.find_child("EndTurnButton",true,false)==end_button,"DISPLAY present resources keeps EndTurnButton instance")
 t.check(present_named_live_count(ui,"EndTurnButton")==1,"DISPLAY present resources keeps a single EndTurnButton")
 t.check(ui.end_button==end_button,"DISPLAY present resources keeps end_button pointing at EndTurnButton")
 t.check(ui.find_child("DrawPileButton",true,false)==draw_pile,"DISPLAY present resources keeps DrawPileButton instance")
 t.check(present_named_live_count(ui,"DrawPileButton")==1,"DISPLAY present resources keeps a single DrawPileButton")
 t.check(ui.find_child("GameHeader",true,false)==header,"DISPLAY present resources keeps GameHeader")
 t.check(relic==null or ui.find_child("RelicStrip",true,false)==relic,"DISPLAY present resources keeps RelicStrip instance when present")
 t.check(rail==null or t.action_button("AttackActions","node")==rail,"DISPLAY present resources keeps AttackActions instance when present")
 t.check(sit==null or t.action_button("Posture_sit","node")==sit,"DISPLAY present resources keeps Posture_sit instance when present")
 t.check(wrist==null or ui.body_buttons.wrist==wrist,"DISPLAY present resources keeps wrist instance")
 t.check(hero_overload==null or ui.find_child("HeroOverload",true,false)==hero_overload,"DISPLAY present resources keeps HeroOverload instance when present")
 t.check(hero_mana==null or ui.find_child("HeroMana",true,false)==hero_mana,"DISPLAY present resources keeps HeroMana instance when present")
 t.check(is_instance_valid(ui.layout.hero) and ui.layout.hero.visible and is_instance_valid(ui.layout.body),"DISPLAY present resources keeps hero and body")
 t.check(ui.layout.enemies.values().all(func(group):return is_instance_valid(group)),"DISPLAY present resources keeps enemies")
 t.check(counting.get_view_calls==baseline,"DISPLAY present resources does not call get_view")
 var header_before_star=ui.find_child("GameHeader",true,false)
 ui.present(["*"]);await t.frames()
 var header_after_star=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_star) and header_after_star.get_instance_id()!=header_before_star.get_instance_id(),"DISPLAY present * replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present * does not call get_view")
 var header_before_unknown=ui.find_child("GameHeader",true,false)
 ui.present(["not_a_section"]);await t.frames()
 var header_after_unknown=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_unknown) and header_after_unknown.get_instance_id()!=header_before_unknown.get_instance_id(),"DISPLAY present unknown section replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present unknown section does not call get_view")
 var header_after_full=header_after_unknown
 var choices_after_full=t.action_button("Posture_sit","node")
 # Every standing control of the section outlives a commit that changes what it says: the numbers are
 # written into it, so its hover, focus and touch selection stay.
 var standing_names=["EnergyMedallion","EnergyValue","OpenPowers","DrawPileButton","DiscardPileButton","EndTurnButton","SurrenderButton","ManaFlask","FlaskDeposit","FlaskWithdraw"]
 var standing=standing_names.map(func(id):return ui.find_child(id,true,false))
 ui.view.energy=99;ui.view.draw_count=7;ui.view.discard_count=8;ui.view.mana_flask.mana=33.0
 ui.present(["resources"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_full,"DISPLAY present resources after a key change keeps GameHeader")
 t.check(not standing.has(null) and standing_names.map(func(id):return ui.find_child(id,true,false))==standing and standing_names.all(func(id):return present_named_live_count(ui,id)==1),"DISPLAY present resources writes a changed key into the standing controls, one of each: "+str(standing_names.filter(func(id):return not ui.find_child(id,true,false) in standing)))
 t.check([ui.find_child("EnergyValue",true,false).text,ui.find_child("DrawPileButton",true,false).text,ui.find_child("DiscardPileButton",true,false).text,ui.find_child("FlaskManaValue",true,false).text]==["99","7","8","33"],"DISPLAY present resources shows the mutated energy, piles and stock")
 # Nearest counterexample: with a control gone the whole section is taken down and built again.
 ui.layout.get_node("DrawPileButton").free()
 ui.present(["resources"]);await t.frames()
 t.check(standing_names.all(func(id):return present_named_live_count(ui,id)==1) and ui.find_child("DrawPileButton",true,false).text=="7","DISPLAY present resources repairs a section that lost a control")
 t.check(choices_after_full==null or t.action_button("Posture_sit","node")==choices_after_full,"DISPLAY present resources after a key change keeps Posture_sit")
 t.check(counting.get_view_calls==baseline,"DISPLAY present resources after a key change does not call get_view")
 var header_after_mutation=ui.find_child("GameHeader",true,false)
 var panel_after_resources_mutation=ui.find_child("EnergyMedallion",true,false)
 ui.present(["header"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present header still keeps GameHeader")
 t.check(ui.find_child("EnergyMedallion",true,false)==panel_after_resources_mutation,"DISPLAY present header does not replace EnergyMedallion")
 ui.present(["body_bar"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present body_bar still keeps GameHeader")
 t.check(ui.find_child("EnergyMedallion",true,false)==panel_after_resources_mutation,"DISPLAY present body_bar does not replace EnergyMedallion")
 ui.present(["relics"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present relics still keeps GameHeader")
 t.check(ui.find_child("EnergyMedallion",true,false)==panel_after_resources_mutation,"DISPLAY present relics does not replace EnergyMedallion")
 ui.present(["hand"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present hand still keeps GameHeader")
 t.check(ui.find_child("EnergyMedallion",true,false)==panel_after_resources_mutation,"DISPLAY present hand does not replace EnergyMedallion")
 ui.present(["actions"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present actions still keeps GameHeader")
 t.check(ui.find_child("EnergyMedallion",true,false)==panel_after_resources_mutation,"DISPLAY present actions does not replace EnergyMedallion")
 ui.present(["posture"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present posture still keeps GameHeader")
 t.check(ui.find_child("EnergyMedallion",true,false)==panel_after_resources_mutation,"DISPLAY present posture does not replace EnergyMedallion")
 var header_before_page=ui.find_child("GameHeader",true,false)
 ui.present(["page"]);await t.frames()
 var header_after_page=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_page) and header_after_page.get_instance_id()!=header_before_page.get_instance_id(),"DISPLAY present page replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present page does not call get_view")
 var snap=ui.view.duplicate(true)
 ui.present(["resources"],snap);await t.frames()
 t.check(counting.get_view_calls==baseline,"DISPLAY present resources snapshot does not call get_view")
 t.check(is_same(ui.view,snap),"DISPLAY present resources replaces view with the given snapshot")
 t.check(ui.game.export_snapshot()==before,"DISPLAY present does not mutate export_snapshot")
 t.check(ui.game.state.rng==before_rng,"DISPLAY present does not mutate random cursors")

static func present_routes_show_log_or_full(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 t.check(String(ui.view.phase)=="battle" and not ui.show_route and ui.find_child("GameHeader",true,false)!=null and not bool(ui.view.pressure.overloaded) and not ui.show_home,"DISPLAY show_log fixture is a battle page with GameHeader")
 ui._open_drawer("show_log");await t.frames()
 t.check(ui.show_log and ui.find_child("InformationLayer",true,false)!=null and ui.find_child("InformationDrawer",true,false)!=null and ui.find_child("DismissDrawer",true,false)!=null and ui.find_child("LogBackToMenu",true,false)!=null and ui.find_child("LogDetails",true,false)!=null,"DISPLAY show_log fixture has the log overlay")
 var counting=GetViewCountingGame.new(42,false,"equipment",false)
 t.check(counting.restore_snapshot(ui.game.export_snapshot()).ok,"DISPLAY show_log counting wrapper restores the live run")
 ui.game=counting
 ui.render(ui.view);await t.frames(3)
 t.check(ui.show_log,"DISPLAY show_log remains open after counting render")
 var baseline=counting.get_view_calls
 var before=ui.game.export_snapshot()
 var before_rng=ui.game.state.rng.duplicate(true)
 var header=ui.find_child("GameHeader",true,false)
 var layer=ui.find_child("InformationLayer",true,false)
 var drawer=ui.find_child("InformationDrawer",true,false)
 var dismiss=ui.find_child("DismissDrawer",true,false)
 var back=ui.find_child("LogBackToMenu",true,false)
 var details=ui.find_child("LogDetails",true,false)
 var panel=ui.find_child("EnergyMedallion",true,false)
 var rail=t.action_button("AttackActions","node")
 var choices=t.action_button("Posture_sit","node")
 var wrist=ui.body_buttons.get("wrist")
 t.check(is_instance_valid(header) and is_instance_valid(layer) and is_instance_valid(drawer) and is_instance_valid(dismiss) and is_instance_valid(back) and is_instance_valid(details),"DISPLAY show_log baseline has header and log overlay")
 ui.present(["show_log"]);await t.frames()
 ui.present(["show_log"]);await t.frames()
 t.check(ui.find_child("InformationDrawer",true,false)==drawer,"DISPLAY present show_log keeps InformationDrawer on key hit")
 t.check(present_named_live_count(ui,"InformationDrawer")==1,"DISPLAY present show_log keeps a single InformationDrawer")
 t.check(ui.find_child("InformationLayer",true,false)==layer,"DISPLAY present show_log keeps InformationLayer instance")
 t.check(present_named_live_count(ui,"InformationLayer")==1,"DISPLAY present show_log keeps a single InformationLayer")
 t.check(ui.find_child("DismissDrawer",true,false)==dismiss,"DISPLAY present show_log keeps DismissDrawer instance")
 t.check(present_named_live_count(ui,"DismissDrawer")==1,"DISPLAY present show_log keeps a single DismissDrawer")
 t.check(ui.find_child("LogBackToMenu",true,false)==back,"DISPLAY present show_log keeps LogBackToMenu instance")
 t.check(present_named_live_count(ui,"LogBackToMenu")==1,"DISPLAY present show_log keeps a single LogBackToMenu")
 t.check(ui.find_child("LogDetails",true,false)==details,"DISPLAY present show_log keeps LogDetails instance")
 t.check(present_named_live_count(ui,"LogDetails")==1,"DISPLAY present show_log keeps a single LogDetails")
 t.check(ui.find_child("GameHeader",true,false)==header,"DISPLAY present show_log keeps GameHeader")
 t.check(panel==null or ui.find_child("EnergyMedallion",true,false)==panel,"DISPLAY present show_log keeps EnergyMedallion instance when present")
 t.check(rail==null or t.action_button("AttackActions","node")==rail,"DISPLAY present show_log keeps AttackActions instance when present")
 t.check(choices==null or t.action_button("Posture_sit","node")==choices,"DISPLAY present show_log keeps Posture_sit instance when present")
 t.check(wrist==null or ui.body_buttons.wrist==wrist,"DISPLAY present show_log keeps wrist instance")
 t.check(is_instance_valid(ui.layout.hero) and ui.layout.hero.visible and is_instance_valid(ui.layout.body),"DISPLAY present show_log keeps hero and body")
 t.check(ui.layout.enemies.values().all(func(group):return is_instance_valid(group)),"DISPLAY present show_log keeps enemies")
 t.check(counting.get_view_calls==baseline,"DISPLAY present show_log does not call get_view")
 var header_before_star=ui.find_child("GameHeader",true,false)
 ui.present(["*"]);await t.frames()
 var header_after_star=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_star) and header_after_star.get_instance_id()!=header_before_star.get_instance_id(),"DISPLAY present * replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present * does not call get_view")
 var header_before_unknown=ui.find_child("GameHeader",true,false)
 ui.present(["not_a_section"]);await t.frames()
 var header_after_unknown=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_unknown) and header_after_unknown.get_instance_id()!=header_before_unknown.get_instance_id(),"DISPLAY present unknown section replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present unknown section does not call get_view")
 var header_after_full=header_after_unknown
 var layer_after_full=ui.find_child("InformationLayer",true,false)
 var panel_after_full=ui.find_child("EnergyMedallion",true,false)
 var drawer_before_mutation=ui.find_child("InformationDrawer",true,false)
 ui.view.action_log.append({"actor":"切片探针","round":99,"text":"show_log键未命中"})
 ui.present(["show_log"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_full,"DISPLAY present show_log after a key change keeps GameHeader")
 t.check(ui.find_child("InformationLayer",true,false)==layer_after_full,"DISPLAY present show_log after a key change keeps InformationLayer")
 var drawer_after_mutation=ui.find_child("InformationDrawer",true,false)
 t.check(is_instance_valid(drawer_after_mutation) and drawer_after_mutation.get_instance_id()!=drawer_before_mutation.get_instance_id(),"DISPLAY present show_log rebuilds InformationDrawer when the presentation key changes")
 t.check(t.visible_text(drawer_after_mutation).contains("切片探针"),"DISPLAY present show_log shows the mutated action_log actor")
 t.check(present_named_live_count(ui,"InformationDrawer")==1,"DISPLAY present show_log after a key change keeps a single InformationDrawer")
 t.check(present_named_live_count(ui,"DismissDrawer")==1,"DISPLAY present show_log after a key change keeps a single DismissDrawer")
 t.check(present_named_live_count(ui,"LogBackToMenu")==1,"DISPLAY present show_log after a key change keeps a single LogBackToMenu")
 t.check(panel_after_full==null or ui.find_child("EnergyMedallion",true,false)==panel_after_full,"DISPLAY present show_log after a key change keeps EnergyMedallion")
 t.check(counting.get_view_calls==baseline,"DISPLAY present show_log after a key change does not call get_view")
 var header_after_mutation=ui.find_child("GameHeader",true,false)
 var drawer_after_log_mutation=ui.find_child("InformationDrawer",true,false)
 ui.present(["header"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present header still keeps GameHeader")
 t.check(ui.find_child("InformationDrawer",true,false)==drawer_after_log_mutation,"DISPLAY present header does not replace InformationDrawer")
 ui.present(["body_bar"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present body_bar still keeps GameHeader")
 t.check(ui.find_child("InformationDrawer",true,false)==drawer_after_log_mutation,"DISPLAY present body_bar does not replace InformationDrawer")
 ui.present(["relics"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present relics still keeps GameHeader")
 t.check(ui.find_child("InformationDrawer",true,false)==drawer_after_log_mutation,"DISPLAY present relics does not replace InformationDrawer")
 ui.present(["hand"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present hand still keeps GameHeader")
 t.check(ui.find_child("InformationDrawer",true,false)==drawer_after_log_mutation,"DISPLAY present hand does not replace InformationDrawer")
 ui.present(["actions"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present actions still keeps GameHeader")
 t.check(ui.find_child("InformationDrawer",true,false)==drawer_after_log_mutation,"DISPLAY present actions does not replace InformationDrawer")
 ui.present(["posture"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present posture still keeps GameHeader")
 t.check(ui.find_child("InformationDrawer",true,false)==drawer_after_log_mutation,"DISPLAY present posture does not replace InformationDrawer")
 ui.present(["resources"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present resources still keeps GameHeader")
 t.check(ui.find_child("InformationDrawer",true,false)==drawer_after_log_mutation,"DISPLAY present resources does not replace InformationDrawer")
 var header_before_page=ui.find_child("GameHeader",true,false)
 ui.present(["page"]);await t.frames()
 var header_after_page=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_page) and header_after_page.get_instance_id()!=header_before_page.get_instance_id(),"DISPLAY present page replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present page does not call get_view")
 var snap=ui.view.duplicate(true)
 ui.present(["show_log"],snap);await t.frames()
 t.check(counting.get_view_calls==baseline,"DISPLAY present show_log snapshot does not call get_view")
 t.check(is_same(ui.view,snap),"DISPLAY present show_log replaces view with the given snapshot")
 t.check(ui.game.export_snapshot()==before,"DISPLAY present does not mutate export_snapshot")
 t.check(ui.game.state.rng==before_rng,"DISPLAY present does not mutate random cursors")

static func present_routes_body_details_or_full(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 ui.game.add_fixture("thigh",4)
 ui.render();await t.frames()
 t.check(String(ui.view.phase)=="battle" and ui.find_child("GameHeader",true,false)!=null and not ui.show_route and not bool(ui.view.pressure.overloaded) and not ui._selecting_hand() and not bool(ui.view.pending_retain),"DISPLAY body_details fixture is a battle page with GameHeader")
 await t.open_part_menu("wrist")
 t.check(ui.find_child("EquipmentDetails",true,false)!=null and ui.find_child("CloseEquipmentDetails",true,false)!=null and ui.find_child("BodyCardFace",true,false)!=null,"DISPLAY body_details fixture has EquipmentDetails")
 # The log drawer is set open as state only: opening it through _open_drawer closes the overlay.
 ui.show_log=true;ui._refresh_drawers();await t.frames()
 var counting=GetViewCountingGame.new(42,false,"equipment",false)
 t.check(counting.restore_snapshot(ui.game.export_snapshot()).ok,"DISPLAY body_details counting wrapper restores the live run")
 ui.game=counting
 ui.render(ui.view);await t.frames(3)
 t.check(ui.show_body and ui.show_log,"DISPLAY body_details remains open after counting render")
 var baseline=counting.get_view_calls
 var before=ui.game.export_snapshot()
 var before_rng=ui.game.state.rng.duplicate(true)
 var header=ui.find_child("GameHeader",true,false)
 var details=ui.find_child("EquipmentDetails",true,false)
 var close=ui.find_child("CloseEquipmentDetails",true,false)
 var shown=ui.find_child("BodyCardFace",true,false)
 var panel=ui.find_child("BodyEquipmentPanel",true,false)
 var resources=ui.find_child("EnergyMedallion",true,false)
 var rail=t.action_button("AttackActions","node")
 var choices=t.action_button("Posture_sit","node")
 var drawer=ui.find_child("InformationDrawer",true,false)
 var wrist=ui.body_buttons.get("wrist")
 t.check(is_instance_valid(header) and is_instance_valid(details) and is_instance_valid(close) and is_instance_valid(shown),"DISPLAY body_details baseline has header and equipment details")
 var header_before_hit=ui.find_child("GameHeader",true,false)
 var details_before_hit=ui.find_child("EquipmentDetails",true,false)
 var parts=ui.find_child("BodyOverlay",true,false).find_child("BodyRegionContent_*",true,false)
 parts.size.y=ui.body_buttons.wrist.size.y*1.5;await t.frames(3)
 parts.scroll_vertical=20;await t.frames(3)
 var offset=parts.scroll_vertical
 ui.present(["body_details"]);await t.frames()
 ui.present(["body_details"]);await t.frames()
 t.check(offset>0 and ui.find_child("BodyOverlay",true,false).find_child("BodyRegionContent_*",true,false)==parts and parts.scroll_vertical==offset,"DISPLAY present body_details keeps the overlay part list and its scroll")
 t.check(ui.find_child("EquipmentDetails",true,false)==details_before_hit,"DISPLAY present body_details keeps EquipmentDetails on key hit")
 t.check(present_named_live_count(ui,"EquipmentDetails")==1,"DISPLAY present body_details keeps a single EquipmentDetails")
 t.check(ui.find_child("CloseEquipmentDetails",true,false)==close,"DISPLAY present body_details keeps CloseEquipmentDetails instance")
 t.check(present_named_live_count(ui,"CloseEquipmentDetails")==1,"DISPLAY present body_details keeps a single CloseEquipmentDetails")
 t.check(ui.find_child("BodyCardFace",true,false)==shown and present_named_live_count(ui,"BodyCardFace")==1,"DISPLAY present body_details keeps the one large face of the card")
 t.check(ui.find_child("GameHeader",true,false)==header_before_hit,"DISPLAY present body_details keeps GameHeader")
 t.check(panel==null or ui.find_child("BodyEquipmentPanel",true,false)==panel,"DISPLAY present body_details keeps BodyEquipmentPanel instance when present")
 t.check(resources==null or ui.find_child("EnergyMedallion",true,false)==resources,"DISPLAY present body_details keeps EnergyMedallion instance when present")
 t.check(rail==null or t.action_button("AttackActions","node")==rail,"DISPLAY present body_details keeps AttackActions instance when present")
 t.check(choices==null or t.action_button("Posture_sit","node")==choices,"DISPLAY present body_details keeps Posture_sit instance when present")
 t.check(drawer==null or ui.find_child("InformationDrawer",true,false)==drawer,"DISPLAY present body_details keeps InformationDrawer instance when present")
 t.check(wrist==null or ui.body_buttons.wrist==wrist,"DISPLAY present body_details keeps wrist instance")
 t.check(is_instance_valid(ui.layout.hero) and ui.layout.hero.visible and is_instance_valid(ui.layout.body),"DISPLAY present body_details keeps hero and body")
 t.check(ui.layout.enemies.values().all(func(group):return is_instance_valid(group)),"DISPLAY present body_details keeps enemies")
 t.check(counting.get_view_calls==baseline,"DISPLAY present body_details does not call get_view")
 var header_before_star=ui.find_child("GameHeader",true,false)
 ui.present(["*"]);await t.frames()
 var header_after_star=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_star) and header_after_star.get_instance_id()!=header_before_star.get_instance_id(),"DISPLAY present * replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present * does not call get_view")
 var header_before_unknown=ui.find_child("GameHeader",true,false)
 ui.present(["not_a_section"]);await t.frames()
 var header_after_unknown=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_unknown) and header_after_unknown.get_instance_id()!=header_before_unknown.get_instance_id(),"DISPLAY present unknown section replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present unknown section does not call get_view")
 var header_after_full=header_after_unknown
 var panel_after_full=ui.find_child("BodyEquipmentPanel",true,false)
 var resources_after_full=ui.find_child("EnergyMedallion",true,false)
 var details_before_mutation=ui.find_child("EquipmentDetails",true,false)
 var wrist_body=ui._body_at("wrist")
 var other=null
 for body in ui.view.body_groups:
  if String(body.id)!=String(wrist_body.id) and String(body.name)!=String(wrist_body.name):
   other=body
   break
 t.check(other!=null,"DISPLAY body_details mutation target exists in body_groups")
 ui.selected_slot=String(other.id)
 ui.present(["body_details"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_full,"DISPLAY present body_details after a key change keeps GameHeader")
 t.check(panel_after_full==null or ui.find_child("BodyEquipmentPanel",true,false)==panel_after_full,"DISPLAY present body_details after a key change keeps BodyEquipmentPanel")
 var details_after_mutation=ui.find_child("EquipmentDetails",true,false)
 t.check(is_instance_valid(details_after_mutation) and details_after_mutation.get_instance_id()!=details_before_mutation.get_instance_id(),"DISPLAY present body_details rebuilds EquipmentDetails when the presentation key changes")
 t.check(t.visible_text(details_after_mutation).contains(String(other.name)),"DISPLAY present body_details shows the mutated body name")
 t.check(present_named_live_count(ui,"EquipmentDetails")==1,"DISPLAY present body_details after a key change keeps a single EquipmentDetails")
 t.check(present_named_live_count(ui,"CloseEquipmentDetails")==1,"DISPLAY present body_details after a key change keeps a single CloseEquipmentDetails")
 t.check(resources_after_full==null or ui.find_child("EnergyMedallion",true,false)==resources_after_full,"DISPLAY present body_details after a key change keeps EnergyMedallion")
 t.check(counting.get_view_calls==baseline,"DISPLAY present body_details after a key change does not call get_view")
 var header_after_mutation=ui.find_child("GameHeader",true,false)
 var details_after_slot_mutation=ui.find_child("EquipmentDetails",true,false)
 ui.present(["header"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present header still keeps GameHeader")
 t.check(ui.find_child("EquipmentDetails",true,false)==details_after_slot_mutation,"DISPLAY present header does not replace EquipmentDetails")
 ui.present(["body_bar"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present body_bar still keeps GameHeader")
 t.check(ui.find_child("EquipmentDetails",true,false)==details_after_slot_mutation,"DISPLAY present body_bar does not replace EquipmentDetails")
 ui.present(["relics"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present relics still keeps GameHeader")
 t.check(ui.find_child("EquipmentDetails",true,false)==details_after_slot_mutation,"DISPLAY present relics does not replace EquipmentDetails")
 ui.present(["hand"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present hand still keeps GameHeader")
 t.check(ui.find_child("EquipmentDetails",true,false)==details_after_slot_mutation,"DISPLAY present hand does not replace EquipmentDetails")
 ui.present(["actions"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present actions still keeps GameHeader")
 t.check(ui.find_child("EquipmentDetails",true,false)==details_after_slot_mutation,"DISPLAY present actions does not replace EquipmentDetails")
 ui.present(["posture"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present posture still keeps GameHeader")
 t.check(ui.find_child("EquipmentDetails",true,false)==details_after_slot_mutation,"DISPLAY present posture does not replace EquipmentDetails")
 ui.present(["resources"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present resources still keeps GameHeader")
 t.check(ui.find_child("EquipmentDetails",true,false)==details_after_slot_mutation,"DISPLAY present resources does not replace EquipmentDetails")
 ui.present(["show_log"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present show_log still keeps GameHeader")
 t.check(ui.find_child("EquipmentDetails",true,false)==details_after_slot_mutation,"DISPLAY present show_log does not replace EquipmentDetails")
 var header_before_page=ui.find_child("GameHeader",true,false)
 ui.present(["page"]);await t.frames()
 var header_after_page=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_page) and header_after_page.get_instance_id()!=header_before_page.get_instance_id(),"DISPLAY present page replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present page does not call get_view")
 var snap=ui.view.duplicate(true)
 ui.present(["body_details"],snap);await t.frames()
 t.check(counting.get_view_calls==baseline,"DISPLAY present body_details snapshot does not call get_view")
 t.check(is_same(ui.view,snap),"DISPLAY present body_details replaces view with the given snapshot")
 # Looking at what is worn goes through the same section: unchanged facts keep the picker and its pinned card,
 # another pinned piece changes the card inside the same picker.
 ui._close_drawers();ui._close_body_overlay();ui.render(ui.view);await t.frames()
 var worn=[]
 for body in ui.view.body_groups:
  for id in body.targets:
   if not id in worn: worn.append(id)
 t.check(not worn.is_empty(),"DISPLAY body_details fixture wears something to look at")
 if not worn.is_empty():
  var card=await t.inspect_body("",String(worn[0]))
  var picker=ui.find_child("RestraintPicker",true,false)
  var page_header=ui.find_child("GameHeader",true,false)
  ui.present(["body_details"]);await t.frames()
  t.check(card!=null and ui.find_child("RestraintPicker",true,false)==picker and ui.find_child("RestraintDetail",true,false)==card and ui.find_child("GameHeader",true,false)==page_header,"DISPLAY present body_details keeps the look-only picker and its pinned card on key hit")
  if picker!=null: picker.unpin()
  ui.present(["body_details"]);await t.frames()
  t.check(ui.find_child("RestraintPicker",true,false)==picker and ui.find_child("RestraintDetail",true,false)==null and counting.get_view_calls==baseline,"DISPLAY present body_details follows the pinned card inside the same picker without get_view")
 t.check(ui.game.export_snapshot()==before,"DISPLAY present body_details does not mutate export_snapshot")
 t.check(ui.game.state.rng==before_rng,"DISPLAY present body_details does not mutate random cursors")

static func present_routes_pickers_or_full(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 t.check(String(ui.view.phase)=="battle" and ui.find_child("GameHeader",true,false)!=null and not ui.show_route and not bool(ui.view.pressure.overloaded) and ui.view.hand.size()>=2,"DISPLAY pickers fixture is a battle page with GameHeader and two cards")
 ui._open_drawer("show_log");await t.frames()
 t.check(ui.show_log,"DISPLAY pickers fixture opens the log before hand selection")
 var source=ui.view.hand[0]
 var other=null
 for card in ui.view.hand:
  if String(card.uid)!=String(source.uid):
   other=card
   break
 t.check(other!=null,"DISPLAY pickers fixture has a second hand card")
 ui.open_hand_selection({"uid":source.uid,"free":false,"target":"","slot":""},int(ui.view.version));await t.frames()
 t.check(ui._selecting_hand() and ui.find_child("HandSelectionBar",true,false)!=null and ui.find_child("HandTargetCancel",true,false)!=null,"DISPLAY pickers fixture has HandSelectionBar")
 var counting=GetViewCountingGame.new(42,false,"equipment",false)
 t.check(counting.restore_snapshot(ui.game.export_snapshot()).ok,"DISPLAY pickers counting wrapper restores the live run")
 ui.game=counting
 ui.render(ui.view);await t.frames(3)
 t.check(ui._selecting_hand() and ui.show_log,"DISPLAY pickers remains selecting after counting render")
 var baseline=counting.get_view_calls
 var before=ui.game.export_snapshot()
 var before_rng=ui.game.state.rng.duplicate(true)
 var header=ui.find_child("GameHeader",true,false)
 var bar=ui.find_child("HandSelectionBar",true,false)
 var cancel=ui.find_child("HandTargetCancel",true,false)
 var drawer=ui.find_child("InformationDrawer",true,false)
 var resources=ui.find_child("EnergyMedallion",true,false)
 var choices=t.action_button("Posture_sit","node")
 var wrist=ui.body_buttons.get("wrist")
 t.check(is_instance_valid(header) and is_instance_valid(bar) and is_instance_valid(cancel) and bar.is_ancestor_of(cancel),"DISPLAY pickers baseline has header and HandSelectionBar")
 var header_before_hit=ui.find_child("GameHeader",true,false)
 var bar_before_hit=ui.find_child("HandSelectionBar",true,false)
 ui.present(["pickers"]);await t.frames()
 ui.present(["pickers"]);await t.frames()
 t.check(ui.find_child("HandSelectionBar",true,false)==bar_before_hit,"DISPLAY present pickers keeps HandSelectionBar on key hit")
 t.check(present_named_live_count(ui,"HandSelectionBar")==1,"DISPLAY present pickers keeps a single HandSelectionBar")
 t.check(ui.find_child("HandTargetCancel",true,false)==cancel,"DISPLAY present pickers keeps HandTargetCancel instance")
 t.check(present_named_live_count(ui,"HandTargetCancel")==1,"DISPLAY present pickers keeps a single HandTargetCancel")
 t.check(ui.find_child("HandSelectionBar",true,false).is_ancestor_of(ui.find_child("HandTargetCancel",true,false)),"DISPLAY present pickers keeps HandTargetCancel under HandSelectionBar")
 t.check(ui.find_child("GameHeader",true,false)==header_before_hit,"DISPLAY present pickers keeps GameHeader")
 t.check(drawer==null or ui.find_child("InformationDrawer",true,false)==drawer,"DISPLAY present pickers keeps InformationDrawer instance when present")
 t.check(resources==null or ui.find_child("EnergyMedallion",true,false)==resources,"DISPLAY present pickers keeps EnergyMedallion instance when present")
 t.check(choices==null or t.action_button("Posture_sit","node")==choices,"DISPLAY present pickers keeps Posture_sit instance when present")
 t.check(wrist==null or ui.body_buttons.wrist==wrist,"DISPLAY present pickers keeps wrist instance")
 t.check(is_instance_valid(ui.layout.hero) and ui.layout.hero.visible and is_instance_valid(ui.layout.body),"DISPLAY present pickers keeps hero and body")
 t.check(ui.layout.enemies.values().all(func(group):return is_instance_valid(group)),"DISPLAY present pickers keeps enemies")
 t.check(counting.get_view_calls==baseline,"DISPLAY present pickers does not call get_view")
 var header_before_star=ui.find_child("GameHeader",true,false)
 ui.present(["*"]);await t.frames()
 var header_after_star=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_star) and header_after_star.get_instance_id()!=header_before_star.get_instance_id(),"DISPLAY present * replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present * does not call get_view")
 var header_before_unknown=ui.find_child("GameHeader",true,false)
 ui.present(["not_a_section"]);await t.frames()
 var header_after_unknown=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_unknown) and header_after_unknown.get_instance_id()!=header_before_unknown.get_instance_id(),"DISPLAY present unknown section replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present unknown section does not call get_view")
 var header_after_full=header_after_unknown
 var drawer_after_full=ui.find_child("InformationDrawer",true,false)
 var bar_before_mutation=ui.find_child("HandSelectionBar",true,false)
 ui.player_pick_data.card_uid=String(other.uid)
 ui.present(["pickers"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_full,"DISPLAY present pickers after a key change keeps GameHeader")
 t.check(drawer_after_full==null or ui.find_child("InformationDrawer",true,false)==drawer_after_full,"DISPLAY present pickers after a key change keeps InformationDrawer")
 var bar_after_mutation=ui.find_child("HandSelectionBar",true,false)
 t.check(is_instance_valid(bar_after_mutation) and bar_after_mutation.get_instance_id()!=bar_before_mutation.get_instance_id(),"DISPLAY present pickers rebuilds HandSelectionBar when the presentation key changes")
 t.check(t.visible_text(bar_after_mutation).contains("选择一张手牌消耗"),"DISPLAY present pickers shows the hand selection prompt")
 t.check(present_named_live_count(ui,"HandSelectionBar")==1,"DISPLAY present pickers after a key change keeps a single HandSelectionBar")
 t.check(present_named_live_count(ui,"HandTargetCancel")==1,"DISPLAY present pickers after a key change keeps a single HandTargetCancel")
 t.check(String(ui.player_pick_data.card_uid)==String(other.uid),"DISPLAY present pickers keeps the mutated card_uid")
 t.check(counting.get_view_calls==baseline,"DISPLAY present pickers after a key change does not call get_view")
 var header_after_mutation=ui.find_child("GameHeader",true,false)
 var bar_after_card_mutation=ui.find_child("HandSelectionBar",true,false)
 ui.present(["header"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present header still keeps GameHeader")
 t.check(ui.find_child("HandSelectionBar",true,false)==bar_after_card_mutation,"DISPLAY present header does not replace HandSelectionBar")
 ui.present(["body_bar"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present body_bar still keeps GameHeader")
 t.check(ui.find_child("HandSelectionBar",true,false)==bar_after_card_mutation,"DISPLAY present body_bar does not replace HandSelectionBar")
 ui.present(["relics"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present relics still keeps GameHeader")
 t.check(ui.find_child("HandSelectionBar",true,false)==bar_after_card_mutation,"DISPLAY present relics does not replace HandSelectionBar")
 ui.present(["hand"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present hand still keeps GameHeader")
 t.check(ui.find_child("HandSelectionBar",true,false)==bar_after_card_mutation,"DISPLAY present hand does not replace HandSelectionBar")
 ui.present(["posture"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present posture still keeps GameHeader")
 t.check(ui.find_child("HandSelectionBar",true,false)==bar_after_card_mutation,"DISPLAY present posture does not replace HandSelectionBar")
 ui.present(["resources"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present resources still keeps GameHeader")
 t.check(ui.find_child("HandSelectionBar",true,false)==bar_after_card_mutation,"DISPLAY present resources does not replace HandSelectionBar")
 ui.present(["show_log"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present show_log still keeps GameHeader")
 t.check(ui.find_child("HandSelectionBar",true,false)==bar_after_card_mutation,"DISPLAY present show_log does not replace HandSelectionBar")
 var header_before_page=ui.find_child("GameHeader",true,false)
 ui.present(["page"]);await t.frames()
 var header_after_page=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_page) and header_after_page.get_instance_id()!=header_before_page.get_instance_id(),"DISPLAY present page replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present page does not call get_view")
 var snap=ui.view.duplicate(true)
 ui.present(["pickers"],snap);await t.frames()
 t.check(counting.get_view_calls==baseline,"DISPLAY present pickers snapshot does not call get_view")
 t.check(is_same(ui.view,snap),"DISPLAY present pickers replaces view with the given snapshot")
 t.check(ui.game.export_snapshot()==before,"DISPLAY present pickers does not mutate export_snapshot")
 t.check(ui.game.state.rng==before_rng,"DISPLAY present pickers does not mutate random cursors")

static func present_routes_speech_or_full(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 t.check(String(ui.view.phase)=="battle" and ui.find_child("GameHeader",true,false)!=null and not ui.show_route and not ui.show_home and not bool(ui.view.pressure.overloaded) and not ui._takeover_locked() and ui.view.get("npc_speech",{}).is_empty() and not ui._selecting_hand(),"DISPLAY speech fixture is a battle page with GameHeader")
 ui.view.speech={"id":9001,"text":"切片探针台词"}
 ui.render(ui.view);await t.frames()
 t.check(ui.find_child("HeroSpeechGroup",true,false)!=null and ui.find_child("HeroSpeech",true,false)!=null and ui.find_child("HeroSpeechText",true,false)!=null,"DISPLAY speech fixture has HeroSpeechGroup")
 ui._open_drawer("show_log");await t.frames()
 t.check(ui.show_log,"DISPLAY speech fixture opens the log after the bubble")
 var counting=GetViewCountingGame.new(42,false,"equipment",false)
 t.check(counting.restore_snapshot(ui.game.export_snapshot()).ok,"DISPLAY speech counting wrapper restores the live run")
 ui.game=counting
 ui.render(ui.view);await t.frames(3)
 t.check(ui.show_log and not ui.view.get("speech",{}).is_empty(),"DISPLAY speech remains after counting render")
 var baseline=counting.get_view_calls
 var before=ui.game.export_snapshot()
 var before_rng=ui.game.state.rng.duplicate(true)
 var header=ui.find_child("GameHeader",true,false)
 var group=ui.find_child("HeroSpeechGroup",true,false)
 var bubble=ui.find_child("HeroSpeech",true,false)
 var body=ui.find_child("HeroSpeechText",true,false)
 var drawer=ui.find_child("InformationDrawer",true,false)
 var resources=ui.find_child("EnergyMedallion",true,false)
 var choices=t.action_button("Posture_sit","node")
 var rail=t.action_button("AttackActions","node")
 var wrist=ui.body_buttons.get("wrist")
 t.check(is_instance_valid(header) and is_instance_valid(group) and is_instance_valid(bubble) and is_instance_valid(body) and group.is_ancestor_of(bubble) and group.is_ancestor_of(body),"DISPLAY speech baseline has header and HeroSpeechGroup")
 var header_before_hit=ui.find_child("GameHeader",true,false)
 var group_before_hit=ui.find_child("HeroSpeechGroup",true,false)
 ui.present(["speech"]);await t.frames()
 ui.present(["speech"]);await t.frames()
 t.check(ui.find_child("HeroSpeechGroup",true,false)==group_before_hit,"DISPLAY present speech keeps HeroSpeechGroup on key hit")
 t.check(present_named_live_count(ui,"HeroSpeechGroup")==1,"DISPLAY present speech keeps a single HeroSpeechGroup")
 t.check(ui.find_child("HeroSpeech",true,false)==bubble,"DISPLAY present speech keeps HeroSpeech instance")
 t.check(present_named_live_count(ui,"HeroSpeech")==1,"DISPLAY present speech keeps a single HeroSpeech")
 t.check(ui.find_child("HeroSpeechGroup",true,false).is_ancestor_of(ui.find_child("HeroSpeech",true,false)),"DISPLAY present speech keeps HeroSpeech under HeroSpeechGroup")
 t.check(ui.find_child("HeroSpeechText",true,false)==body,"DISPLAY present speech keeps HeroSpeechText instance")
 t.check(present_named_live_count(ui,"HeroSpeechText")==1,"DISPLAY present speech keeps a single HeroSpeechText")
 t.check(ui.find_child("HeroSpeechGroup",true,false).is_ancestor_of(ui.find_child("HeroSpeechText",true,false)),"DISPLAY present speech keeps HeroSpeechText under HeroSpeechGroup")
 t.check(ui.find_child("GameHeader",true,false)==header_before_hit,"DISPLAY present speech keeps GameHeader")
 t.check(drawer==null or ui.find_child("InformationDrawer",true,false)==drawer,"DISPLAY present speech keeps InformationDrawer instance when present")
 t.check(resources==null or ui.find_child("EnergyMedallion",true,false)==resources,"DISPLAY present speech keeps EnergyMedallion instance when present")
 t.check(choices==null or t.action_button("Posture_sit","node")==choices,"DISPLAY present speech keeps Posture_sit instance when present")
 t.check(rail==null or t.action_button("AttackActions","node")==rail,"DISPLAY present speech keeps AttackActions instance when present")
 t.check(wrist==null or ui.body_buttons.wrist==wrist,"DISPLAY present speech keeps wrist instance")
 t.check(is_instance_valid(ui.layout.hero) and ui.layout.hero.visible and is_instance_valid(ui.layout.body),"DISPLAY present speech keeps hero and body")
 t.check(ui.layout.enemies.values().all(func(group):return is_instance_valid(group)),"DISPLAY present speech keeps enemies")
 t.check(counting.get_view_calls==baseline,"DISPLAY present speech does not call get_view")
 var header_before_star=ui.find_child("GameHeader",true,false)
 ui.present(["*"]);await t.frames()
 var header_after_star=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_star) and header_after_star.get_instance_id()!=header_before_star.get_instance_id(),"DISPLAY present * replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present * does not call get_view")
 var header_before_unknown=ui.find_child("GameHeader",true,false)
 ui.present(["not_a_section"]);await t.frames()
 var header_after_unknown=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_unknown) and header_after_unknown.get_instance_id()!=header_before_unknown.get_instance_id(),"DISPLAY present unknown section replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present unknown section does not call get_view")
 var header_after_full=header_after_unknown
 var drawer_after_full=ui.find_child("InformationDrawer",true,false)
 var group_before_mutation=ui.find_child("HeroSpeechGroup",true,false)
 ui.view.speech.text="切片探针台词·键未命中"
 ui.present(["speech"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_full,"DISPLAY present speech after a key change keeps GameHeader")
 t.check(drawer_after_full==null or ui.find_child("InformationDrawer",true,false)==drawer_after_full,"DISPLAY present speech after a key change keeps InformationDrawer")
 var group_after_mutation=ui.find_child("HeroSpeechGroup",true,false)
 t.check(is_instance_valid(group_after_mutation) and group_after_mutation.get_instance_id()!=group_before_mutation.get_instance_id(),"DISPLAY present speech rebuilds HeroSpeechGroup when the presentation key changes")
 t.check(t.visible_text(group_after_mutation).contains("切片探针台词·键未命中"),"DISPLAY present speech shows the mutated line")
 t.check(present_named_live_count(ui,"HeroSpeechGroup")==1,"DISPLAY present speech after a key change keeps a single HeroSpeechGroup")
 t.check(present_named_live_count(ui,"HeroSpeech")==1,"DISPLAY present speech after a key change keeps a single HeroSpeech")
 t.check(present_named_live_count(ui,"HeroSpeechText")==1,"DISPLAY present speech after a key change keeps a single HeroSpeechText")
 t.check(int(ui.view.speech.id)==9001,"DISPLAY present speech keeps the mutated speech id")
 t.check(counting.get_view_calls==baseline,"DISPLAY present speech after a key change does not call get_view")
 var header_after_mutation=ui.find_child("GameHeader",true,false)
 var group_after_text_mutation=ui.find_child("HeroSpeechGroup",true,false)
 ui.present(["header"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present header still keeps GameHeader")
 t.check(ui.find_child("HeroSpeechGroup",true,false)==group_after_text_mutation,"DISPLAY present header does not replace HeroSpeechGroup")
 ui.present(["body_bar"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present body_bar still keeps GameHeader")
 t.check(ui.find_child("HeroSpeechGroup",true,false)==group_after_text_mutation,"DISPLAY present body_bar does not replace HeroSpeechGroup")
 ui.present(["relics"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present relics still keeps GameHeader")
 t.check(ui.find_child("HeroSpeechGroup",true,false)==group_after_text_mutation,"DISPLAY present relics does not replace HeroSpeechGroup")
 ui.present(["hand"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present hand still keeps GameHeader")
 t.check(ui.find_child("HeroSpeechGroup",true,false)==group_after_text_mutation,"DISPLAY present hand does not replace HeroSpeechGroup")
 ui.present(["actions"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present actions still keeps GameHeader")
 t.check(ui.find_child("HeroSpeechGroup",true,false)==group_after_text_mutation,"DISPLAY present actions does not replace HeroSpeechGroup")
 ui.present(["posture"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present posture still keeps GameHeader")
 t.check(ui.find_child("HeroSpeechGroup",true,false)==group_after_text_mutation,"DISPLAY present posture does not replace HeroSpeechGroup")
 ui.present(["resources"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present resources still keeps GameHeader")
 t.check(ui.find_child("HeroSpeechGroup",true,false)==group_after_text_mutation,"DISPLAY present resources does not replace HeroSpeechGroup")
 ui.present(["show_log"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present show_log still keeps GameHeader")
 t.check(ui.find_child("HeroSpeechGroup",true,false)==group_after_text_mutation,"DISPLAY present show_log does not replace HeroSpeechGroup")
 var header_before_page=ui.find_child("GameHeader",true,false)
 ui.present(["page"]);await t.frames()
 var header_after_page=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_page) and header_after_page.get_instance_id()!=header_before_page.get_instance_id(),"DISPLAY present page replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present page does not call get_view")
 var snap=ui.view.duplicate(true)
 ui.present(["speech"],snap);await t.frames()
 t.check(counting.get_view_calls==baseline,"DISPLAY present speech snapshot does not call get_view")
 t.check(is_same(ui.view,snap),"DISPLAY present speech replaces view with the given snapshot")
 t.check(ui.game.export_snapshot()==before,"DISPLAY present speech does not mutate export_snapshot")
 t.check(ui.game.state.rng==before_rng,"DISPLAY present speech does not mutate random cursors")

static func present_routes_notice_or_full(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 t.check(String(ui.view.phase)=="battle" and ui.find_child("GameHeader",true,false)!=null and not ui.show_route and not ui.show_home and not bool(ui.view.pressure.overloaded) and not ui._takeover_locked() and ui.view.get("npc_speech",{}).is_empty() and not ui._selecting_hand() and ui.actor_targets.has("hero") and is_instance_valid(ui.actor_targets.hero) and ui.actor_targets.hero.is_inside_tree(),"DISPLAY notice fixture is a battle page with GameHeader and hero target")
 ui.view.speech={"id":9001,"text":"切片探针台词"}
 ui.notice="切片探针提示"
 ui.render(ui.view);await t.frames()
 t.check(is_instance_valid(ui.term_popup) and String(ui.term_popup.name)=="TermExplanation" and ui.term_anchor==ui.actor_targets.hero and t.visible_text(ui.term_popup).contains("切片探针提示"),"DISPLAY notice fixture has TermExplanation on the hero")
 ui._open_drawer("show_log");await t.frames()
 t.check(ui.show_log,"DISPLAY notice fixture opens the log after the bubble")
 var counting=GetViewCountingGame.new(42,false,"equipment",false)
 t.check(counting.restore_snapshot(ui.game.export_snapshot()).ok,"DISPLAY notice counting wrapper restores the live run")
 ui.game=counting
 ui.render(ui.view);await t.frames(3)
 t.check(ui.show_log and ui.notice=="切片探针提示" and is_instance_valid(ui.term_popup),"DISPLAY notice remains after counting render")
 var baseline=counting.get_view_calls
 var before=ui.game.export_snapshot()
 var before_rng=ui.game.state.rng.duplicate(true)
 var header=ui.find_child("GameHeader",true,false)
 var term=ui.find_child("TermExplanation",true,false)
 var drawer=ui.find_child("InformationDrawer",true,false)
 var resources=ui.find_child("EnergyMedallion",true,false)
 var choices=t.action_button("Posture_sit","node")
 var rail=t.action_button("AttackActions","node")
 var speech=ui.find_child("HeroSpeechGroup",true,false)
 var wrist=ui.body_buttons.get("wrist")
 var hero=ui.actor_targets.hero
 t.check(is_instance_valid(header) and is_instance_valid(term) and is_instance_valid(hero) and ui.term_anchor==hero,"DISPLAY notice baseline has header, TermExplanation, and hero anchor")
 var header_before_hit=ui.find_child("GameHeader",true,false)
 var term_before_hit=ui.find_child("TermExplanation",true,false)
 ui.present(["notice"]);await t.frames()
 ui.present(["notice"]);await t.frames()
 t.check(ui.find_child("TermExplanation",true,false)==term_before_hit,"DISPLAY present notice keeps TermExplanation on key hit")
 t.check(present_named_live_count(ui,"TermExplanation")==1,"DISPLAY present notice keeps a single TermExplanation")
 t.check(ui.term_anchor==hero,"DISPLAY present notice keeps term_anchor on the hero")
 t.check(is_instance_valid(ui.term_popup) and t.visible_text(ui.term_popup).contains("切片探针提示"),"DISPLAY present notice keeps the probe notice")
 t.check(not ui.term_popup.has_meta("drag_reason"),"DISPLAY present notice keeps a notice bubble without drag_reason")
 t.check(ui.find_child("GameHeader",true,false)==header_before_hit,"DISPLAY present notice keeps GameHeader")
 t.check(drawer==null or ui.find_child("InformationDrawer",true,false)==drawer,"DISPLAY present notice keeps InformationDrawer instance when present")
 t.check(resources==null or ui.find_child("EnergyMedallion",true,false)==resources,"DISPLAY present notice keeps EnergyMedallion instance when present")
 t.check(choices==null or t.action_button("Posture_sit","node")==choices,"DISPLAY present notice keeps Posture_sit instance when present")
 t.check(rail==null or t.action_button("AttackActions","node")==rail,"DISPLAY present notice keeps AttackActions instance when present")
 t.check(speech==null or ui.find_child("HeroSpeechGroup",true,false)==speech,"DISPLAY present notice keeps HeroSpeechGroup instance when present")
 t.check(wrist==null or ui.body_buttons.wrist==wrist,"DISPLAY present notice keeps wrist instance")
 t.check(is_instance_valid(ui.layout.hero) and ui.layout.hero.visible and is_instance_valid(ui.layout.body),"DISPLAY present notice keeps hero and body")
 t.check(ui.layout.enemies.values().all(func(group):return is_instance_valid(group)),"DISPLAY present notice keeps enemies")
 t.check(counting.get_view_calls==baseline,"DISPLAY present notice does not call get_view")
 var header_before_star=ui.find_child("GameHeader",true,false)
 ui.present(["*"]);await t.frames()
 var header_after_star=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_star) and header_after_star.get_instance_id()!=header_before_star.get_instance_id(),"DISPLAY present * replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present * does not call get_view")
 var header_before_unknown=ui.find_child("GameHeader",true,false)
 ui.present(["not_a_section"]);await t.frames()
 var header_after_unknown=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_unknown) and header_after_unknown.get_instance_id()!=header_before_unknown.get_instance_id(),"DISPLAY present unknown section replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present unknown section does not call get_view")
 var header_after_full=header_after_unknown
 var drawer_after_full=ui.find_child("InformationDrawer",true,false)
 var term_before_mutation=ui.find_child("TermExplanation",true,false)
 ui.notice="切片探针提示·键未命中"
 ui.present(["notice"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_full,"DISPLAY present notice after a key change keeps GameHeader")
 t.check(drawer_after_full==null or ui.find_child("InformationDrawer",true,false)==drawer_after_full,"DISPLAY present notice after a key change keeps InformationDrawer")
 var term_after_mutation=ui.find_child("TermExplanation",true,false)
 t.check(is_instance_valid(term_after_mutation) and term_after_mutation.get_instance_id()!=term_before_mutation.get_instance_id(),"DISPLAY present notice rebuilds TermExplanation when the presentation key changes")
 t.check(is_instance_valid(ui.term_popup) and t.visible_text(ui.term_popup).contains("切片探针提示·键未命中"),"DISPLAY present notice shows the mutated line")
 t.check(present_named_live_count(ui,"TermExplanation")==1,"DISPLAY present notice after a key change keeps a single TermExplanation")
 t.check(ui.term_anchor==ui.actor_targets.hero,"DISPLAY present notice after a key change keeps term_anchor on the hero")
 t.check(counting.get_view_calls==baseline,"DISPLAY present notice after a key change does not call get_view")
 var header_after_mutation=ui.find_child("GameHeader",true,false)
 ui.present(["header"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present header still keeps GameHeader")
 ui.present(["body_bar"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present body_bar still keeps GameHeader")
 ui.present(["relics"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present relics still keeps GameHeader")
 ui.present(["hand"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present hand still keeps GameHeader")
 ui.present(["actions"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present actions still keeps GameHeader")
 ui.present(["posture"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present posture still keeps GameHeader")
 ui.present(["resources"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present resources still keeps GameHeader")
 ui.present(["show_log"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present show_log still keeps GameHeader")
 ui.present(["speech"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present speech still keeps GameHeader")
 ui.present(["notice"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present notice after other local sections keeps GameHeader")
 t.check(present_named_live_count(ui,"TermExplanation")==1,"DISPLAY present notice after other local sections rebuilds a single TermExplanation")
 t.check(is_instance_valid(ui.term_popup) and t.visible_text(ui.term_popup).contains("切片探针提示·键未命中"),"DISPLAY present notice after other local sections shows the mutated line")
 t.check(ui.term_anchor==ui.actor_targets.hero,"DISPLAY present notice after other local sections keeps term_anchor on the hero")
 t.check(counting.get_view_calls==baseline,"DISPLAY present notice after other local sections does not call get_view")
 var header_before_page=ui.find_child("GameHeader",true,false)
 ui.present(["page"]);await t.frames()
 var header_after_page=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_page) and header_after_page.get_instance_id()!=header_before_page.get_instance_id(),"DISPLAY present page replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present page does not call get_view")
 var snap=ui.view.duplicate(true)
 ui.present(["notice"],snap);await t.frames()
 t.check(counting.get_view_calls==baseline,"DISPLAY present notice snapshot does not call get_view")
 t.check(is_same(ui.view,snap),"DISPLAY present notice replaces view with the given snapshot")
 t.check(ui.notice=="切片探针提示·键未命中","DISPLAY present notice snapshot keeps the mutated notice")
 t.check(ui.game.export_snapshot()==before,"DISPLAY present notice does not mutate export_snapshot")
 t.check(ui.game.state.rng==before_rng,"DISPLAY present notice does not mutate random cursors")

static func present_routes_drawers_or_full(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 t.check(String(ui.view.phase)=="battle" and ui.find_child("GameHeader",true,false)!=null and not ui.show_route and not ui.show_home and not bool(ui.view.pressure.overloaded) and not ui._takeover_locked() and not ui._selecting_hand() and not ui.save_failed and not bool(ui.view.get("demo_finished",false)),"DISPLAY drawers fixture is a battle page with GameHeader")
 ui._open_drawer("show_menu");await t.frames()
 t.check(ui.show_menu and ui.DRAWERS.all(func(field):return field=="show_menu" or not bool(ui.get(field))) and ui.find_child("InformationLayer",true,false)!=null and ui.find_child("InformationDrawer",true,false)!=null and ui.find_child("DismissDrawer",true,false)!=null and ui.find_child("OpenSaves",true,false)!=null and ui.find_child("QuickSL",true,false)!=null,"DISPLAY drawers fixture has the game menu overlay")
 var counting=GetViewCountingGame.new(42,false,"equipment",false)
 t.check(counting.restore_snapshot(ui.game.export_snapshot()).ok,"DISPLAY drawers counting wrapper restores the live run")
 ui.game=counting
 ui.render(ui.view);await t.frames(3)
 t.check(ui.show_menu,"DISPLAY drawers remains open after counting render")
 var baseline=counting.get_view_calls
 var before=ui.game.export_snapshot()
 var before_rng=ui.game.state.rng.duplicate(true)
 var header=ui.find_child("GameHeader",true,false)
 var layer=ui.find_child("InformationLayer",true,false)
 var drawer=ui.find_child("InformationDrawer",true,false)
 var dismiss=ui.find_child("DismissDrawer",true,false)
 var saves=ui.find_child("OpenSaves",true,false)
 var quick=ui.find_child("QuickSL",true,false)
 var resources=ui.find_child("EnergyMedallion",true,false)
 var choices=t.action_button("Posture_sit","node")
 var rail=t.action_button("AttackActions","node")
 var speech=ui.find_child("HeroSpeechGroup",true,false)
 var wrist=ui.body_buttons.get("wrist")
 t.check(is_instance_valid(header) and is_instance_valid(layer) and is_instance_valid(drawer) and is_instance_valid(dismiss) and is_instance_valid(saves) and is_instance_valid(quick) and layer.is_ancestor_of(saves) and layer.is_ancestor_of(quick),"DISPLAY drawers baseline has header and menu overlay")
 var header_before_hit=ui.find_child("GameHeader",true,false)
 var drawer_before_hit=ui.find_child("InformationDrawer",true,false)
 ui.present(["drawers"]);await t.frames()
 ui.present(["drawers"]);await t.frames()
 t.check(ui.find_child("InformationDrawer",true,false)==drawer_before_hit,"DISPLAY present drawers keeps InformationDrawer on key hit")
 t.check(present_named_live_count(ui,"InformationDrawer")==1,"DISPLAY present drawers keeps a single InformationDrawer")
 t.check(ui.find_child("InformationLayer",true,false)==layer,"DISPLAY present drawers keeps InformationLayer instance")
 t.check(present_named_live_count(ui,"InformationLayer")==1,"DISPLAY present drawers keeps a single InformationLayer")
 t.check(ui.find_child("DismissDrawer",true,false)==dismiss,"DISPLAY present drawers keeps DismissDrawer instance")
 t.check(present_named_live_count(ui,"DismissDrawer")==1,"DISPLAY present drawers keeps a single DismissDrawer")
 t.check(ui.find_child("OpenSaves",true,false)==saves,"DISPLAY present drawers keeps OpenSaves instance")
 t.check(present_named_live_count(ui,"OpenSaves")==1,"DISPLAY present drawers keeps a single OpenSaves")
 t.check(ui.find_child("InformationLayer",true,false).is_ancestor_of(ui.find_child("OpenSaves",true,false)),"DISPLAY present drawers keeps OpenSaves under InformationLayer")
 t.check(ui.find_child("QuickSL",true,false)==quick,"DISPLAY present drawers keeps QuickSL instance")
 t.check(present_named_live_count(ui,"QuickSL")==1,"DISPLAY present drawers keeps a single QuickSL")
 t.check(ui.find_child("InformationLayer",true,false).is_ancestor_of(ui.find_child("QuickSL",true,false)),"DISPLAY present drawers keeps QuickSL under InformationLayer")
 t.check(ui.find_child("GameHeader",true,false)==header_before_hit,"DISPLAY present drawers keeps GameHeader")
 t.check(resources==null or ui.find_child("EnergyMedallion",true,false)==resources,"DISPLAY present drawers keeps EnergyMedallion instance when present")
 t.check(choices==null or t.action_button("Posture_sit","node")==choices,"DISPLAY present drawers keeps Posture_sit instance when present")
 t.check(rail==null or t.action_button("AttackActions","node")==rail,"DISPLAY present drawers keeps AttackActions instance when present")
 t.check(speech==null or ui.find_child("HeroSpeechGroup",true,false)==speech,"DISPLAY present drawers keeps HeroSpeechGroup instance when present")
 t.check(wrist==null or ui.body_buttons.wrist==wrist,"DISPLAY present drawers keeps wrist instance")
 t.check(is_instance_valid(ui.layout.hero) and ui.layout.hero.visible and is_instance_valid(ui.layout.body),"DISPLAY present drawers keeps hero and body")
 t.check(ui.layout.enemies.values().all(func(group):return is_instance_valid(group)),"DISPLAY present drawers keeps enemies")
 t.check(counting.get_view_calls==baseline,"DISPLAY present drawers does not call get_view")
 var header_before_star=ui.find_child("GameHeader",true,false)
 ui.present(["*"]);await t.frames()
 var header_after_star=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_star) and header_after_star.get_instance_id()!=header_before_star.get_instance_id(),"DISPLAY present * replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present * does not call get_view")
 var header_before_unknown=ui.find_child("GameHeader",true,false)
 ui.present(["not_a_section"]);await t.frames()
 var header_after_unknown=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_unknown) and header_after_unknown.get_instance_id()!=header_before_unknown.get_instance_id(),"DISPLAY present unknown section replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present unknown section does not call get_view")
 var header_after_full=header_after_unknown
 var layer_after_full=ui.find_child("InformationLayer",true,false)
 var drawer_before_mutation=ui.find_child("InformationDrawer",true,false)
 ui.save_failed=true
 ui.present(["drawers"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_full,"DISPLAY present drawers after a key change keeps GameHeader")
 t.check(ui.find_child("InformationLayer",true,false)==layer_after_full,"DISPLAY present drawers after a key change keeps InformationLayer")
 var drawer_after_mutation=ui.find_child("InformationDrawer",true,false)
 t.check(is_instance_valid(drawer_after_mutation) and drawer_after_mutation.get_instance_id()!=drawer_before_mutation.get_instance_id(),"DISPLAY present drawers rebuilds InformationDrawer when the presentation key changes")
 t.check(t.visible_text(drawer_after_mutation).contains("存档异常"),"DISPLAY present drawers shows the mutated save_failed text")
 t.check(present_named_live_count(ui,"InformationDrawer")==1,"DISPLAY present drawers after a key change keeps a single InformationDrawer")
 t.check(present_named_live_count(ui,"DismissDrawer")==1,"DISPLAY present drawers after a key change keeps a single DismissDrawer")
 t.check(present_named_live_count(ui,"OpenSaves")==1,"DISPLAY present drawers after a key change keeps a single OpenSaves")
 t.check(counting.get_view_calls==baseline,"DISPLAY present drawers after a key change does not call get_view")
 var header_after_mutation=ui.find_child("GameHeader",true,false)
 var drawer_after_menu_mutation=ui.find_child("InformationDrawer",true,false)
 ui.present(["header"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present header still keeps GameHeader")
 t.check(ui.find_child("InformationDrawer",true,false)==drawer_after_menu_mutation,"DISPLAY present header does not replace InformationDrawer")
 ui.present(["body_bar"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present body_bar still keeps GameHeader")
 t.check(ui.find_child("InformationDrawer",true,false)==drawer_after_menu_mutation,"DISPLAY present body_bar does not replace InformationDrawer")
 ui.present(["relics"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present relics still keeps GameHeader")
 t.check(ui.find_child("InformationDrawer",true,false)==drawer_after_menu_mutation,"DISPLAY present relics does not replace InformationDrawer")
 ui.present(["hand"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present hand still keeps GameHeader")
 t.check(ui.find_child("InformationDrawer",true,false)==drawer_after_menu_mutation,"DISPLAY present hand does not replace InformationDrawer")
 ui.present(["actions"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present actions still keeps GameHeader")
 t.check(ui.find_child("InformationDrawer",true,false)==drawer_after_menu_mutation,"DISPLAY present actions does not replace InformationDrawer")
 ui.present(["posture"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present posture still keeps GameHeader")
 t.check(ui.find_child("InformationDrawer",true,false)==drawer_after_menu_mutation,"DISPLAY present posture does not replace InformationDrawer")
 ui.present(["resources"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present resources still keeps GameHeader")
 t.check(ui.find_child("InformationDrawer",true,false)==drawer_after_menu_mutation,"DISPLAY present resources does not replace InformationDrawer")
 var header_before_page=ui.find_child("GameHeader",true,false)
 ui.present(["page"]);await t.frames()
 var header_after_page=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_page) and header_after_page.get_instance_id()!=header_before_page.get_instance_id(),"DISPLAY present page replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present page does not call get_view")
 var snap=ui.view.duplicate(true)
 ui.present(["drawers"],snap);await t.frames()
 t.check(counting.get_view_calls==baseline,"DISPLAY present drawers snapshot does not call get_view")
 t.check(is_same(ui.view,snap),"DISPLAY present drawers replaces view with the given snapshot")
 t.check(ui.save_failed,"DISPLAY present drawers snapshot keeps save_failed")
 t.check(ui.game.export_snapshot()==before,"DISPLAY present drawers does not mutate export_snapshot")
 t.check(ui.game.state.rng==before_rng,"DISPLAY present drawers does not mutate random cursors")

static func present_routes_scene_instances_or_full(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 t.check(String(ui.view.phase)=="battle" and ui.find_child("GameHeader",true,false)!=null and not ui.show_route and not ui.show_home and String(ui.view.get("character_id","original"))!="witch" and not bool(ui.display_settings.fixed_hero_portrait) and not bool(ui.view.pressure.overloaded) and not ui._takeover_locked() and not ui._selecting_hand(),"DISPLAY scene_instances fixture is a battle page with GameHeader")
 t.check(is_instance_valid(ui.layout.hero) and String(ui.layout.hero.name)=="HeroArt" and ui.layout.hero.is_inside_tree() and is_instance_valid(ui.layout.body) and ui.layout.body.is_inside_tree() and ui.layout.body.get_node_or_null("Canvas/EquipmentPortrait")!=null and ui.view.enemies.any(func(e):return not bool(e.get("gone",false)) and is_instance_valid(ui.layout.enemies.get(e.get("id","")))),"DISPLAY scene_instances fixture has hero, body portrait, and a living enemy group")
 var counting=GetViewCountingGame.new(42,false,"equipment",false)
 t.check(counting.restore_snapshot(ui.game.export_snapshot()).ok,"DISPLAY scene_instances counting wrapper restores the live run")
 ui.game=counting
 ui.render(ui.view);await t.frames(3)
 var baseline=counting.get_view_calls
 var before=ui.game.export_snapshot()
 var before_rng=ui.game.state.rng.duplicate(true)
 var header=ui.find_child("GameHeader",true,false)
 var hero=ui.layout.hero
 var hero_appearance=hero.appearance.duplicate(true)
 var pose=hero.find_child("HeroPose",true,false)
 var body_portrait=ui.layout.body.get_node("Canvas/EquipmentPortrait")
 var body_appearance=body_portrait.appearance.duplicate(true)
 var living_id=""
 for e in ui.view.enemies:
  if not bool(e.get("gone",false)) and is_instance_valid(ui.layout.enemies.get(e.get("id",""))):
   living_id=String(e.id)
   break
 var enemy_group=ui.layout.enemies[living_id]
 var enemy_art=enemy_group.get_child(0)
 var intent_count=present_named_live_count(ui,"IntentIcon_*")
 var enemy_select=ui.find_child("EnemySelect_*",true,false)
 var resources=ui.find_child("EnergyMedallion",true,false)
 var choices=t.action_button("Posture_sit","node")
 var rail=t.action_button("AttackActions","node")
 var drawer=ui.find_child("InformationDrawer",true,false)
 var speech=ui.find_child("HeroSpeechGroup",true,false)
 var wrist=ui.body_buttons.get("wrist")
 t.check(is_instance_valid(header) and is_instance_valid(hero) and is_instance_valid(body_portrait) and is_instance_valid(enemy_group) and is_instance_valid(enemy_art),"DISPLAY scene_instances baseline has header, hero, body portrait, and enemy art")
 var header_before_hit=ui.find_child("GameHeader",true,false)
 var hero_before_hit=ui.layout.hero
 ui.present(["scene_instances"]);await t.frames()
 ui.present(["scene_instances"]);await t.frames()
 t.check(ui.layout.hero==hero_before_hit,"DISPLAY present scene_instances keeps HeroArt on key hit")
 t.check(present_named_live_count(ui,"HeroArt")==1,"DISPLAY present scene_instances keeps a single HeroArt")
 t.check(ui.layout.hero.appearance==hero_appearance,"DISPLAY present scene_instances keeps hero appearance on key hit")
 t.check(pose==null or ui.layout.hero.find_child("HeroPose",true,false)==pose,"DISPLAY present scene_instances keeps HeroPose instance when present")
 t.check(ui.layout.body.get_node("Canvas/EquipmentPortrait")==body_portrait,"DISPLAY present scene_instances keeps body EquipmentPortrait")
 t.check(ui.layout.enemies[living_id]==enemy_group,"DISPLAY present scene_instances keeps the enemy group")
 t.check(ui.layout.enemies[living_id].get_child(0)==enemy_art,"DISPLAY present scene_instances keeps the enemy art child")
 t.check(present_named_live_count(ui,"IntentIcon_*")==intent_count,"DISPLAY present scene_instances keeps IntentIcon count")
 t.check(enemy_select==null or ui.find_child("EnemySelect_*",true,false)==enemy_select,"DISPLAY present scene_instances keeps EnemySelect instance when present")
 t.check(ui.find_child("GameHeader",true,false)==header_before_hit,"DISPLAY present scene_instances keeps GameHeader")
 t.check(resources==null or ui.find_child("EnergyMedallion",true,false)==resources,"DISPLAY present scene_instances keeps EnergyMedallion instance when present")
 t.check(choices==null or t.action_button("Posture_sit","node")==choices,"DISPLAY present scene_instances keeps Posture_sit instance when present")
 t.check(rail==null or t.action_button("AttackActions","node")==rail,"DISPLAY present scene_instances keeps AttackActions instance when present")
 t.check(drawer==null or ui.find_child("InformationDrawer",true,false)==drawer,"DISPLAY present scene_instances keeps InformationDrawer instance when present")
 t.check(speech==null or ui.find_child("HeroSpeechGroup",true,false)==speech,"DISPLAY present scene_instances keeps HeroSpeechGroup instance when present")
 t.check(wrist==null or ui.body_buttons.wrist==wrist,"DISPLAY present scene_instances keeps wrist instance")
 t.check(is_instance_valid(ui.layout.hero) and ui.layout.hero.visible and is_instance_valid(ui.layout.body),"DISPLAY present scene_instances keeps hero and body")
 t.check(ui.layout.enemies.values().all(func(group):return is_instance_valid(group)),"DISPLAY present scene_instances keeps enemies")
 t.check(counting.get_view_calls==baseline,"DISPLAY present scene_instances does not call get_view")
 var header_before_star=ui.find_child("GameHeader",true,false)
 ui.present(["*"]);await t.frames()
 var header_after_star=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_star) and header_after_star.get_instance_id()!=header_before_star.get_instance_id(),"DISPLAY present * replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present * does not call get_view")
 var header_before_unknown=ui.find_child("GameHeader",true,false)
 ui.present(["not_a_section"]);await t.frames()
 var header_after_unknown=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_unknown) and header_after_unknown.get_instance_id()!=header_before_unknown.get_instance_id(),"DISPLAY present unknown section replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present unknown section does not call get_view")
 var header_after_full=header_after_unknown
 var hero_after_full=ui.layout.hero
 var body_portrait_after_full=ui.layout.body.get_node("Canvas/EquipmentPortrait")
 var enemy_group_after_full=ui.layout.enemies[living_id]
 var intent_after_full=present_named_live_count(ui,"IntentIcon_*")
 ui.view.equipment_portrait_layers=ui.view.equipment_portrait_layers.duplicate()
 ui.view.equipment_portrait_layers.append("slice_probe_layer")
 ui.present(["scene_instances"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_full,"DISPLAY present scene_instances after a key change keeps GameHeader")
 t.check(ui.layout.hero==hero_after_full,"DISPLAY present scene_instances after a key change keeps HeroArt")
 t.check(ui.layout.hero.appearance!=hero_appearance,"DISPLAY present scene_instances updates hero appearance when the leaf key misses")
 t.check(ui.layout.body.get_node("Canvas/EquipmentPortrait")==body_portrait_after_full,"DISPLAY present scene_instances after a key change keeps body EquipmentPortrait")
 t.check(ui.layout.body.get_node("Canvas/EquipmentPortrait").appearance!=body_appearance,"DISPLAY present scene_instances updates body portrait appearance when the leaf key misses")
 t.check(present_named_live_count(ui,"IntentIcon_*")==intent_after_full,"DISPLAY present scene_instances after a key change keeps IntentIcon count")
 t.check(ui.layout.enemies[living_id]==enemy_group_after_full,"DISPLAY present scene_instances after a key change keeps the enemy group")
 t.check(present_named_live_count(ui,"HeroArt")==1,"DISPLAY present scene_instances after a key change keeps a single HeroArt")
 t.check(counting.get_view_calls==baseline,"DISPLAY present scene_instances after a key change does not call get_view")
 var header_after_mutation=ui.find_child("GameHeader",true,false)
 var hero_after_mutation=ui.layout.hero
 ui.present(["header"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present header still keeps GameHeader")
 t.check(ui.layout.hero==hero_after_mutation,"DISPLAY present header does not replace HeroArt")
 ui.present(["body_bar"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present body_bar still keeps GameHeader")
 t.check(ui.layout.hero==hero_after_mutation,"DISPLAY present body_bar does not replace HeroArt")
 ui.present(["relics"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present relics still keeps GameHeader")
 t.check(ui.layout.hero==hero_after_mutation,"DISPLAY present relics does not replace HeroArt")
 ui.present(["hand"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present hand still keeps GameHeader")
 t.check(ui.layout.hero==hero_after_mutation,"DISPLAY present hand does not replace HeroArt")
 ui.present(["actions"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present actions still keeps GameHeader")
 t.check(ui.layout.hero==hero_after_mutation,"DISPLAY present actions does not replace HeroArt")
 ui.present(["posture"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present posture still keeps GameHeader")
 t.check(ui.layout.hero==hero_after_mutation,"DISPLAY present posture does not replace HeroArt")
 ui.present(["resources"]);await t.frames()
 t.check(ui.find_child("GameHeader",true,false)==header_after_mutation,"DISPLAY present resources still keeps GameHeader")
 t.check(ui.layout.hero==hero_after_mutation,"DISPLAY present resources does not replace HeroArt")
 var header_before_page=ui.find_child("GameHeader",true,false)
 ui.present(["page"]);await t.frames()
 var header_after_page=ui.find_child("GameHeader",true,false)
 t.check(is_instance_valid(header_after_page) and header_after_page.get_instance_id()!=header_before_page.get_instance_id(),"DISPLAY present page replaces GameHeader")
 t.check(counting.get_view_calls==baseline,"DISPLAY present page does not call get_view")
 var snap=ui.view.duplicate(true)
 ui.present(["scene_instances"],snap);await t.frames()
 t.check(counting.get_view_calls==baseline,"DISPLAY present scene_instances snapshot does not call get_view")
 t.check(is_same(ui.view,snap),"DISPLAY present scene_instances replaces view with the given snapshot")
 t.check(ui.view.equipment_portrait_layers.has("slice_probe_layer"),"DISPLAY present scene_instances snapshot keeps slice_probe_layer")
 t.check(ui.game.export_snapshot()==before,"DISPLAY present scene_instances does not mutate export_snapshot")
 t.check(ui.game.state.rng==before_rng,"DISPLAY present scene_instances does not mutate random cursors")

# docs/spec/response-pipeline.md「resources」／「scene_instances」: a successful battle
# submission refreshes through the local sections, so the hero-stage meters and every
# enemy's stage widgets must follow the committed View without a full page rebuild.
static func present_syncs_battle_stage_widgets(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 t.check(String(ui.view.phase)=="battle" and not ui.show_home and not ui.show_route,"DISPLAY present stage_widgets fixture is an ordinary battle page")
 var overload=ui.find_child("HeroOverload",true,false)
 var mana=ui.find_child("HeroMana",true,false)
 var overload_value=ui.find_child("HeroOverloadValue",true,false)
 var mana_value=ui.find_child("HeroManaValue",true,false)
 t.check(is_instance_valid(overload) and is_instance_valid(mana) and is_instance_valid(overload_value) and is_instance_valid(mana_value),"DISPLAY present stage_widgets baseline has both hero-stage meters and labels")
 if not (is_instance_valid(overload) and is_instance_valid(mana) and is_instance_valid(overload_value) and is_instance_valid(mana_value)): return
 # (a) hero-stage meters follow a changed View through the ["resources"] section.
 var pressure_before=float(overload.value)
 var mana_before=float(mana.value)
 ui.view.pressure.value=maxf(0.0,float(ui.view.pressure.maximum)-13.0)
 ui.view.mana=float(ui.view.mana_max)-3.0
 ui.view.temporary_mana=4.0
 t.check(not is_equal_approx(pressure_before,float(ui.view.pressure.value)) and not is_equal_approx(mana_before,float(ui.view.mana)),"DISPLAY present stage_widgets fixture moves both hero-stage meters away from their displayed values")
 var header=ui.find_child("GameHeader",true,false)
 ui.present(["resources"]);await t.frames()
 t.check(ui.find_child("HeroOverload",true,false)==overload and ui.find_child("HeroMana",true,false)==mana,"DISPLAY present resources keeps the hero-stage meter instances")
 t.check(ui.find_child("HeroOverloadValue",true,false)==overload_value and ui.find_child("HeroManaValue",true,false)==mana_value,"DISPLAY present resources keeps the hero-stage meter labels")
 t.check(present_named_live_count(ui,"HeroOverload")==1 and present_named_live_count(ui,"HeroMana")==1,"DISPLAY present resources keeps a single hero-stage meter pair")
 t.check(is_equal_approx(overload.value,float(ui.view.pressure.value)) and is_equal_approx(overload.maximum,float(ui.view.pressure.maximum)) and is_equal_approx(overload.level,ui.view.pressure.value/ui.view.pressure.maximum),"DISPLAY present resources syncs the pleasure pillar's amount, maximum and liquid")
 t.check(String(overload_value.text)==ui.game.number(ui.view.pressure.value) and String(overload.get_node("HeroOverloadMaximum").text)=="/"+ui.game.number(ui.view.pressure.maximum),"DISPLAY present resources syncs the pleasure pillar's two numbers")
 t.check(is_equal_approx(mana.value,float(ui.view.mana)) and is_equal_approx(mana.max_value,float(ui.view.mana_max)),"DISPLAY present resources syncs the hero mana meter value and maximum have="+str(mana.value)+"/"+str(mana.max_value)+" view="+str(ui.view.mana)+"/"+str(ui.view.mana_max))
 t.check(String(mana_value.text)==("%s+%s/%s" % [ui.game.number(ui.view.mana),ui.game.number(ui.view.temporary_mana),ui.game.number(ui.view.mana_max)]),"DISPLAY present resources syncs the hero mana label with the temporary pool have="+String(mana_value.text))
 t.check(ui.find_child("GameHeader",true,false)==header,"DISPLAY present resources keeps GameHeader while syncing the hero-stage meters")
 ui.view.pressure.value=maxf(0.0,float(ui.view.pressure.value)-5.0)
 ui.view.temporary_mana=0.0
 ui.present(["resources"]);await t.frames()
 t.check(ui.find_child("HeroOverload",true,false)==overload and is_equal_approx(overload.value,float(ui.view.pressure.value)),"DISPLAY present resources updates the same hero overload meter on the next value change")
 t.check(String(ui.find_child("HeroManaValue",true,false).text)==("%s/%s" % [ui.game.number(ui.view.mana),ui.game.number(ui.view.mana_max)]),"DISPLAY present resources drops the temporary pool from the hero mana label")
 ui.present(["resources"]);await t.frames()
 t.check(ui.find_child("HeroOverload",true,false)==overload and ui.find_child("HeroMana",true,false)==mana,"DISPLAY present resources keeps the hero-stage meters on a key hit")
 # (b) enemy-stage widgets follow a changed View through the ["scene_instances"] section.
 var living=ui.view.enemies.filter(func(e):return not e.gone)
 t.check(not living.is_empty(),"DISPLAY present stage_widgets fixture has a living enemy")
 if living.is_empty(): return
 var enemy=living[0]
 var enemy_id=String(enemy.id)
 var group=ui.layout.enemies.get(enemy_id)
 var bar=group.get_node_or_null("EnemyHp_"+enemy_id) if is_instance_valid(group) else null
 var hp=group.get_node_or_null("EnemyHpValue_"+enemy_id) if is_instance_valid(group) else null
 var select=group.get_node_or_null("EnemySelect_"+enemy_id) if is_instance_valid(group) else null
 t.check(is_instance_valid(group) and is_instance_valid(bar) and is_instance_valid(hp) and is_instance_valid(select),"DISPLAY present stage_widgets baseline has the enemy group, health bar, health text and name button")
 if not (is_instance_valid(group) and is_instance_valid(bar) and is_instance_valid(hp) and is_instance_valid(select)): return
 var other=""
 for e in living:
  if String(e.id)!=enemy_id: other=String(e.id)
 ui.selected_enemy=other if other!="" else enemy_id
 enemy.hp=float(enemy.hp)-9.0
 enemy.intent_icons=[{"kind":"delayed","label":"","detail":"敌人的行动已被打断","caption":""}]
 ui.present(["scene_instances"]);await t.frames()
 t.check(ui.layout.enemies.get(enemy_id)==group and group.get_node_or_null("EnemyHp_"+enemy_id)==bar and group.get_node_or_null("EnemyHpValue_"+enemy_id)==hp and group.get_node_or_null("EnemySelect_"+enemy_id)==select,"DISPLAY present scene_instances keeps the enemy group and its stage widget instances")
 t.check(is_equal_approx(bar.value,float(enemy.hp)) and is_equal_approx(bar.max_value,float(enemy.maximum)),"DISPLAY present scene_instances syncs the enemy health bar")
 t.check(String(hp.text)=="%s / %s" % [ui.game.number(enemy.hp),ui.game.number(enemy.maximum)],"DISPLAY present scene_instances syncs the enemy health text")
 t.check(not String(select.text).begins_with("◇ ") and String(select.text).contains(String(enemy.name)),"DISPLAY present scene_instances clears the mark on an unselected enemy")
 t.check(present_named_live_count(ui,"IntentIcon_"+enemy_id+"_*")==1 and present_named_live_count(ui,"IntentIcon_"+enemy_id+"_delayed")==1,"DISPLAY present scene_instances replaces the intent icon set with the View list")
 var icon=group.get_node_or_null("IntentIcon_"+enemy_id+"_delayed")
 t.check(is_instance_valid(icon),"DISPLAY present scene_instances builds the icon of the current View list")
 if is_instance_valid(icon):
  await t.move_mouse(icon.get_global_rect().get_center());await t.frames()
  var popup=ui.find_child("TermExplanation",true,false)
  t.check(popup!=null and t.visible_text(popup).strip_edges()=="敌人的行动已被打断","DISPLAY present scene_instances wires hover on a replaced intent icon")
  await t.move_mouse(Vector2(700,510));await t.frames()
 ui.selected_enemy=enemy_id
 ui.present(["scene_instances"]);await t.frames()
 t.check(String(select.text).begins_with("◇ ") and String(select.text).contains(String(enemy.name)) and not select.disabled,"DISPLAY present scene_instances marks the selected enemy and keeps it selectable")
 if other!="":
  var other_group=ui.layout.enemies.get(other)
  var other_select=other_group.get_node_or_null("EnemySelect_"+other) if is_instance_valid(other_group) else null
  t.check(other_select==null or not String(other_select.text).begins_with("◇ "),"DISPLAY present scene_instances clears the mark on the enemy that lost the selection")
 var keeper=living[1] if living.size()>1 else null
 var keeper_before=Vector2.INF
 if keeper!=null:
  var keeper_group=ui.layout.enemies.get(String(keeper.id))
  if is_instance_valid(keeper_group): keeper_before=keeper_group.position
 enemy.gone=true
 ui.present(["scene_instances"]);await t.frames()
 t.check(not ui.layout.enemies.has(enemy_id) and ui.find_child("EnemyGroup_"+enemy_id,true,false)==null,"DISPLAY present scene_instances releases a gone enemy's stage slot")
 t.check(not ui.actor_targets.has(enemy_id),"DISPLAY present scene_instances drops the gone enemy's actor target")
 t.check(keeper==null or is_instance_valid(ui.layout.enemies.get(String(keeper.id))),"DISPLAY present scene_instances keeps a living enemy's group")
 # The surviving row is re-laid out, not left in the pre-kill geometry.
 var order=ui._enemy_row()
 var row_scale=minf(1.0,ui.ENEMY_STAGE_WIDTH/(ui.ENEMY_GROUP_WIDTH*maxi(1,order.size())))
 var row_width=order.size()*ui.ENEMY_GROUP_WIDTH*row_scale
 var row_start=ui.ENEMY_STAGE_LEFT+(ui.ENEMY_STAGE_WIDTH-row_width)/2.0
 var misplaced=[]
 var moved=false
 for i in range(order.size()):
  var placed=ui.layout.enemies.get(String(order[i].get("id","")))
  if not is_instance_valid(placed): misplaced.append(String(order[i].get("id",""))+":missing");continue
  var want=Vector2(row_start+i*ui.ENEMY_GROUP_WIDTH*row_scale,497.0*(1.0-row_scale))
  if not placed.position.is_equal_approx(want) or not placed.scale.is_equal_approx(Vector2.ONE*row_scale): misplaced.append(String(order[i].get("id",""))+"@"+str(placed.position)+"/"+str(placed.scale))
  if keeper!=null and placed==ui.layout.enemies.get(String(keeper.id)) and not placed.position.is_equal_approx(keeper_before): moved=true
 t.check(misplaced.is_empty() and (keeper==null or moved),"DISPLAY present scene_instances re-lays out the surviving row after a kill have="+str(misplaced.slice(0,2)))
 # (c) the defect's own trigger: a successful battle submission lands both stages on the
 # committed View through the local sections.
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 var counting=SubmitCountingGame.new(42,false,"equipment",false)
 t.check(counting.restore_snapshot(ui.game.export_snapshot()).ok,"DISPLAY present stage_widgets counting game restores the live run")
 ui.game=counting
 ui.render(counting.get_view());await t.frames(3)
 var usable=ui.view.display_facts.filter(func(c):return c.valid and String(c.payload.get("kind",""))=="attack" and String(c.payload.get("enemy",""))!="")
 t.check(not usable.is_empty(),"DISPLAY present stage_widgets battle fixture has a valid attack")
 if usable.is_empty(): return
 var attack=usable[0].duplicate(true)
 var target_id=String(attack.payload.enemy)
 for row in counting.state.enemies:
  if String(row.id)==target_id: row.hp=float(row.max_hp)
 ui.render(counting.get_view());await t.frames(3)
 var baseline=counting.get_view_calls
 var header_before=ui.find_child("GameHeader",true,false)
 var hp_before=float(ui.view.enemies.filter(func(e):return String(e.id)==target_id)[0].hp)
 ui.command_router.emit("attack",attack,ui.view.version);await t.frames()
 var committed=ui.view.enemies.filter(func(e):return String(e.id)==target_id)[0]
 t.check(bool(counting.last_result.get("ok",false)) and String(ui.view.phase)=="battle" and float(committed.hp)<hp_before,"DISPLAY present stage_widgets real attack lowers the committed enemy hp on a battle page")
 t.check(counting.get_view_calls==baseline+1 and ui.find_child("GameHeader",true,false)==header_before,"DISPLAY present stage_widgets real attack refreshes through the local sections without a full page rebuild")
 var committed_group=ui.layout.enemies.get(target_id)
 var committed_bar=committed_group.get_node_or_null("EnemyHp_"+target_id) if is_instance_valid(committed_group) else null
 var committed_text=committed_group.get_node_or_null("EnemyHpValue_"+target_id) if is_instance_valid(committed_group) else null
 t.check(is_instance_valid(committed_bar) and is_equal_approx(committed_bar.value,float(committed.hp)) and is_equal_approx(committed_bar.max_value,float(committed.maximum)),"DISPLAY present stage_widgets real attack leaves the enemy health bar on the committed view")
 t.check(is_instance_valid(committed_text) and String(committed_text.text)=="%s / %s" % [ui.game.number(committed.hp),ui.game.number(committed.maximum)],"DISPLAY present stage_widgets real attack leaves the enemy health text on the committed view")
 var committed_overload=ui.find_child("HeroOverload",true,false)
 t.check(is_instance_valid(committed_overload) and is_equal_approx(committed_overload.value,float(ui.view.pressure.value)) and is_equal_approx(committed_overload.maximum,float(ui.view.pressure.maximum)),"DISPLAY present stage_widgets real attack leaves the pleasure pillar on the committed view")

# docs/spec/ondemand-copy.md「证据入口」: the body detail section resolves the card face through
# the single display entry, so a deleted card_texts key must recompute the same text and leave a
# named record instead of raising or silently blanking.
static func copy_missing_key_never_crashes(t) -> void:
 var ui=t.ui
 ui.restart(42);ui.game.state.equipment.clear();ui.game.state.wall="normal"
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"strain")
 ui.game.add_fixture("wrist",4,10,false);ui.game.add_fixture("wrist",4,10,false)
 ui.selected_slot="wrist";ui.show_body=true;ui.selected_card=card.uid
 ui.render();await t.frames()
 t.check(ui.projection_misses.is_empty(),"COPY complete projection records no display miss")
 var before=ui.game.export_snapshot()
 var baseline={};var hinted=false
 # The body detail section is the card column, or the restraint picker for a release face.
 var section=func():
  var node=ui.find_child("EquipmentDetails",true,false)
  return node if node!=null else ui.find_child("RestraintPicker",true,false)
 for free_face in [false,true]:
  ui.card_faces[card.uid]=free_face
  ui.render();await t.frames()
  t.check(section.call()!=null,"COPY body detail section renders for face "+str(free_face))
  baseline[free_face]=t.visible_text(section.call())
  hinted=hinted or baseline[free_face].contains("请右键切换到")
 t.check(hinted or ui.find_child("RestraintPicker",true,false)!=null or baseline.values().any(func(text):return text!=""),"COPY body detail fixture renders a card face through the single entry")
 var copy=ui.game.get_view().duplicate(true)
 copy.card_texts.erase(card.type)
 for free_face in [false,true]:
  ui.card_faces[card.uid]=free_face
  ui.render(copy);await t.frames()
  var erased=t.visible_text(section.call())
  t.check(erased==baseline[free_face],"COPY deleted card_texts key keeps the body detail text identical for face "+str(free_face))
 t.check(ui.projection_misses.any(func(entry):return entry.point=="card_entry" and entry.key.begins_with(card.type)),"COPY deleted card key is recomputed through the single entry and recorded: "+str(ui.projection_misses))
 t.check(ui.game.export_snapshot()==before,"COPY missing-key rendering never changes state or random cursors")

# docs/spec/candidate-removal.md「失败语义」（批 R2）：拒绝语义不变。三类拒绝（陈旧版本／形状不合法／判定不通过）
# 与五预检各一例，文案逐字、失败全回滚；真实窗口、真实输入，不绕过 UI 入口。
static func g3_reject_probes(g) -> Array:
 return [
  {"name":"Consumables.validate_buffs","break":func():g.state.body_buffs=[{"type":"not_a_tool","group":"torso"}],
   "restore":func():g.state.body_buffs=[]},
  {"name":"Binding.state_issue","break":func():
   if g.state.equipment.is_empty(): g.add_fixture("wrist",7,10)
   g.state.equipment[0].binding={"kind":"no_such_binding"},
   "restore":func():g.state.equipment[0].erase("binding")},
  {"name":"SpecialEquipment.validate","break":func():
   g.state.special_equipment=[{"id":"probe","type":"not_a_special"}],
   "restore":func():g.state.special_equipment=[]},
  {"name":"Cards.validate","break":func():g.state.evasion=-1,
   "restore":func():g.state.evasion=0},
  {"name":"RelicEffects.validate","break":func():g.state.cursed_plate_released="probe",
   "restore":func():g.state.cursed_plate_released=false},
 ]

static func submit_reject_semantics_unchanged(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames()
 var g=ui.game
 var usable=ui.view.display_facts.filter(func(c):return c.valid)
 t.check(not usable.is_empty(),"REJECT fixture exposes a usable command")
 if usable.is_empty(): return
 var version=ui.view.version
 var before=g.export_snapshot()
 # 1) 陈旧 expected_version
 var stale=g.dispatch(g.command(usable[0].payload,version-1),version-1)
 t.check(not stale.ok and String(stale.error)=="状态已更新，请重新选择行动。" and g.export_snapshot()==before,"REJECT stale expected_version keeps its verbatim text and rolls back")
 # 2) 当前状态不可提交的指令形状（表外 kind／键面外参数）
 var unknown=g.dispatch({"kind":"no_such_command","params":{},"expected_version":version},version)
 t.check(not unknown.ok and String(unknown.error)=="该行动已经失效，请重新选择。" and g.export_snapshot()==before,"REJECT an unknown kind keeps its verbatim text and rolls back")
 var forged=g.dispatch({"kind":"end","params":{"label":"probe"},"expected_version":version},version)
 t.check(not forged.ok and String(forged.error)=="该行动已经失效，请重新选择。" and g.export_snapshot()==before,"REJECT a parameter outside the declared face keeps its verbatim text and rolls back")
 # 3) 判定不通过：判定 reason 原文
 var blocked=ui.view.display_facts.filter(func(c):return not c.valid and c.reason!="")
 if not blocked.is_empty():
  var rejected=g.dispatch(g.command(blocked[0].payload,version),version)
  t.check(not rejected.ok and String(rejected.error)==String(blocked[0].reason) and g.export_snapshot()==before,"REJECT a blocked command returns the determination reason verbatim and rolls back")
 # 4) 五预检各一例失败：error 逐字等于该预检文本，失败后全回滚
 for probe in g3_reject_probes(g):
  probe["break"].call()
  var expected=""
  match String(probe.name):
   "Consumables.validate_buffs": expected=g.Consumables.validate_buffs(g,g.state.body_buffs)
   "Binding.state_issue": expected=g.Binding.state_issue(g)
   "SpecialEquipment.validate": expected=g.SpecialEquipment.validate(g.state.special_equipment)
   "Cards.validate": expected=g.Cards.validate(g)
   "RelicEffects.validate": expected=g.RelicEffects.validate(g)
  var frozen=g.export_snapshot()
  var refused=g.dispatch(g.command(usable[0].payload,g.state.version),g.state.version)
  t.check(expected!="" and not refused.ok and String(refused.error)==expected and g.export_snapshot()==frozen,"REJECT precheck keeps its verbatim text and rolls back: "+String(probe.name)+" error="+str(refused.get("error","")))
  probe["restore"].call()

# docs/spec/candidate-removal.md「接口」唯一合法性判定（接管路径；批 R2）：接管路径不变。真实演示入口、真实输入；
# 只有已选步骤可提交，其余显示同一文案；手动输入被接管锁阻挡；换局后旧步骤不提交。
static func takeover_path_unchanged(t) -> void:
 var ui=t.ui
 await t.start_practice("StartDoubaoPractice")
 t.check(ui.view.practice_kind=="doubao" and ui.view.phase=="battle" and ui._takeover_locked(),"TAKEOVER the real practice entry starts the locked takeover")
 var banner=ui.find_child("FirstTurnControlBanner",true,false)
 t.check(banner!=null and banner.text=="豆包接管中","TAKEOVER the banner keeps its text")
 var rows=ui.view.display_facts
 var automated=rows.filter(func(c):return c.get("automated",false))
 var blocked=rows.filter(func(c):return String(c.get("reason",""))=="豆包接管中")
 var still_open=blocked.filter(func(c):c.valid)
 t.check(automated.size()==1 and not blocked.is_empty() and still_open.is_empty(),"TAKEOVER only the selected step is committable and the rest keep the same reason: automated="+str(automated.size())+" blocked="+str(blocked.size())+" open="+str(still_open.map(func(c):return [c.payload,c.valid])))
 if automated.is_empty() or blocked.is_empty(): return
 # 手动输入被挡：真实点击被挡行动 + 同一入口不带接管标记
 var before=ui.game.export_snapshot()
 var button=ui.candidate_buttons.get(String(blocked[0].get("key","")))
 if button!=null:
  var point=button.get_global_rect().get_center()
  await t.move_mouse(point);await t.mouse_button(point,MOUSE_BUTTON_LEFT,true);await t.mouse_button(point,MOUSE_BUTTON_LEFT,false)
  await t.frames()
 t.check(ui.game.export_snapshot()==before,"TAKEOVER a manual click on a blocked step changes nothing")
 ui.command_router.emit(String(blocked[0].payload.get("kind","")),blocked[0],ui.view.version)
 t.check(ui.game.export_snapshot()==before,"TAKEOVER a manual command without the takeover flag is refused by the lock")
 # 只有已选步骤可提交，且经同一入口（takeover 参数语义不变）
 var version=ui.view.version
 var outcome=ui.command_router.emit(String(automated[0].payload.get("kind","")),automated[0],version,true)
 t.check(outcome.submitted and ui.view.version>version,"TAKEOVER the selected step commits through the single entry")
 # 返回首页后旧步骤不提交（首页守卫与接管锁都在同一入口上）
 ui._return_home();await t.frames()
 var home_before=ui.game.export_snapshot()
 ui.command_router.emit(String(automated[0].payload.get("kind","")),automated[0],version)
 t.check(ui.show_home and ui.game.export_snapshot()==home_before,"TAKEOVER a previous step cannot commit after returning home")
 ui.restart(42);await t.frames()

# docs/spec/candidate-removal.md「接口」判据真源（r5_display_facts_match_determination；批 R5 的服务／事件／监狱／路线／奖励／出发域）：夹具矩阵同 R4，
# 另按真实阶段补奖励／路线／出发／demo 四个夹具。文本基线由 G6 的 facts_text 摘要承担（全显示点），
# 这里承担「每个显示点的可用／原因／风险／费用＝唯一判定对同一形状的输出」的逐字段相等与域覆盖。
const R5_G5_GROUPS=["attack","pressure","flow","surrender","posture","wall_move","card","prison","manual","hook","item","chain","retain","relic","flask","status_toggle","service","event","reward","rest_service","route","departure","demo_exit"]
const R5_G5_REQUIRED={"shop":"service","event":"event","prison":"prison","battle":"attack","prepare":"flow","rest":"flow"}

static func r5_group_counts(view: Dictionary) -> Dictionary:
 var counts={}
 for f in view.display_facts:
  var group=String(f.get("group","action"))
  counts[group]=int(counts.get(group,0))+1
 return counts

static func r5_cell_problems(g, name: String, required: Array=[]) -> Array:
 var view=g.get_view()
 var problems=r3_determination_mismatches(g,view,R5_G5_GROUPS)
 if not problems.is_empty(): problems=[name+": "+str(problems.slice(0,2))]
 var counts=r5_group_counts(view)
 for group in required:
  if int(counts.get(group,0))<=0: problems.append(name+" missing "+String(group))
 return problems

static func r5_display_facts_match_determination(t) -> void:
 var problems=[]
 for cell in R4_G5_CELLS:
  var name="%s:%d" % [cell[0],cell[1]]
  problems.append_array(r5_cell_problems(Cases.r1_build(cell[0],cell[1]),name,[String(R5_G5_REQUIRED.get(cell[0],"attack"))]))
 # 奖励阶段：真实战斗胜利后停在奖励屏。
 var reward=Cases.r1_build("battle",12)
 reward._finish_battle("victory")
 problems.append_array(r5_cell_problems(reward,"reward stage",["reward"]))
 # 路线阶段：领完奖励并结束整备后进入塔图（route 显示点与 depart 事实）。
 var route=Cases.r1_build("prepare",12)
 problems.append_array(r5_cell_problems(route,"route stage",["route"]))
 # 出发阶段：新局的出狱起点选择（departure 显示点；其事实组名为 reward／flow，按 kind 核对到达）。
 var departure=preload("res://core/game.gd").new(42)
 var departure_problems=r5_cell_problems(departure,"departure stage",[])
 if not departure.get_view().display_facts.any(func(f):return String(f.payload.get("kind",""))=="departure"): departure_problems.append("departure stage missing departure facts")
 problems.append_array(departure_problems)
 # demo 出口：真实通关夹具的显示点。
 var demo=preload("res://tests/game_fixture.gd").new(42)
 preload("res://tests/demo_exit_cases.gd").exit_fixture(demo)
 problems.append_array(r5_cell_problems(demo,"demo stage",["demo_exit"]))
 t.check(problems.is_empty(),"G5 display_facts_match_determination: every R5 display domain equals the single determination and is really reached: "+str(problems.slice(0,3)))

# ---- 手牌卡增量刷新（hand refresh，本片）：计数只用测试侧实例 id 集合差，不新增生产计数器 ----

# 某卡子树（该 uid 的手牌按钮及其全部后代）的实例 id 集合。
static func present_hand_nodes(button) -> Dictionary:
 var out={}
 if button==null or not is_instance_valid(button): return out
 var pending: Array=[button]
 while not pending.is_empty():
  var node=pending.pop_back()
  out[node.get_instance_id()]=String(node.name)
  for child in node.get_children(): pending.append(child)
 return out

# 每个魔力徽章的 `panel` 样式资源实例 id（按名＋位置），用于"不新建 StyleBox"判据。
static func present_hand_styles(button) -> Dictionary:
 var out={}
 if button==null or not is_instance_valid(button): return out
 var group=button.get_node_or_null("CardMana")
 if group==null: return out
 for badge in group.get_children():
  if not badge.has_theme_stylebox_override("panel"): continue
  out[String(badge.name)+"#"+str(badge.get_index())]=badge.get_theme_stylebox("panel").get_instance_id()
 return out

static func present_hand_children(button) -> Dictionary:
 var out={}
 if button==null or not is_instance_valid(button): return out
 for child in button.get_children(): out[String(child.name)]=child.get_instance_id()
 return out

static func present_hand_lost(before: Dictionary, after: Dictionary) -> Array:
 var out=[]
 for id in before:
  if not after.has(id): out.append(String(before[id]))
 out.sort()
 return out

# Instance ids lost and gained between two subtree maps, ignoring the content labels whose
# destroy/create is allowed when a content slot crosses the empty boundary
# (docs/spec/hand-refresh-dependencies.md, content delta).
static func present_hand_delta(before: Dictionary, after: Dictionary, allowed: Array) -> Dictionary:
 var lost=[]
 var gained=[]
 for id in before:
  if not after.has(id) and not (String(before[id]) in allowed): lost.append(String(before[id]))
 for id in after:
  if not before.has(id) and not (String(after[id]) in allowed): gained.append(String(after[id]))
 lost.sort();gained.sort()
 return {"lost":lost,"gained":gained}

# Per-face usability from the projected hand row: the hand face slice shows the availability line
# exactly when the face is not usable (ui/main.gd::_hand_face_slice).
static func present_hand_usable(row, free: bool) -> bool:
 return bool(row.availability.get("free" if free else "bound",{}).get("usable",true))

# 每张手牌按钮的判据行：实例 id、子树实例集合、徽章样式资源、全部直接子级、位置。
static func present_hand_row(button) -> Dictionary:
 return {"id":button.get_instance_id(),"nodes":present_hand_nodes(button),"styles":present_hand_styles(button),"children":present_hand_children(button),"position":button.position}

static func present_hand_rows(ui) -> Dictionary:
 var out={}
 for uid in ui.card_buttons: out[String(uid)]=present_hand_row(ui.card_buttons[uid])
 return out

# 行几何（与 ui/main.gd::_hand_place_row 同一公式；测试侧独立复算，用于槽位断言）。
static func present_hand_slot(index: int, count: int) -> Vector2:
 # The desktop band between the piles: 808 wide about x 992.
 var dimensions=preload("res://ui/card_face.gd").dimensions(252)
 var step=minf(dimensions.x+8,(808.0-dimensions.x)/maxi(1,count-1))
 var start=992.0-(float(count-1)*step+dimensions.x)/2
 var mid=float(index)-float(count-1)/2
 return Vector2(start+index*step,630+absf(mid)*4)

# docs/spec/battle-ui-dependencies.md「令牌」: density tokens are a pure function of the physical
# screen height and dpi; an unknown dpi (<=0) converts at 160 instead of dividing by zero.
static func battle_metrics_tokens(t) -> void:
 var metrics=BattleMetrics
 var phone=metrics.tokens(metrics.dp_per_logical(1080,405))
 t.check(phone.hit==102 and phone.font_min==24 and phone.font_body==26 and phone.font_title==30 and phone.bar_h==96 and phone.coarse,"METRICS phone density 1080/405 gives HIT 102 and FONT_MIN 24: "+str(phone))
 t.check([phone.gap_s,phone.gap_m,phone.gap_l]==[6,12,24],"METRICS phone density scales the gaps by 1.5: "+str(phone))
 var desktop=metrics.tokens(metrics.dp_per_logical(1080,92))
 t.check(desktop.hit==56 and desktop.font_min==14 and desktop.font_body==16 and desktop.font_title==20 and desktop.bar_h==60 and not desktop.coarse,"METRICS desktop density 1080/92 sits on the HIT and FONT_MIN floors: "+str(desktop))
 t.check([desktop.gap_s,desktop.gap_m,desktop.gap_l]==[4,8,16],"METRICS desktop gaps stay 4/8/16: "+str(desktop))
 var unknown=metrics.dp_per_logical(1080,0)
 t.check(is_equal_approx(unknown,1.2) and is_equal_approx(metrics.dp_per_logical(1080,-3),1.2),"METRICS unknown dpi converts at 160: "+str(unknown))
 var degenerate=metrics.dp_per_logical(0,0)
 t.check(is_finite(degenerate) and degenerate>0.0,"METRICS a zero screen height never yields zero, negative or infinite density: "+str(degenerate))
 var floor_tokens=metrics.tokens(degenerate)
 t.check(floor_tokens.hit>=56 and floor_tokens.hit<=112 and floor_tokens.font_min>=14,"METRICS degenerate density still clamps HIT into 56..112: "+str(floor_tokens))

# Action tree layout (ui/battle/radial_layout.gd) over both characters' leaf sets, one opened category
# at a time, all together, and with categories missing, for the desktop, the coarse and the largest hit
# area. Everything is measured from the returned points: the given centre, fixed category directions, no
# leaf lost or out of order, every hit circle and every name strip inside the bounds and clear of all the
# others (last to first, inner ring and centre button included), neighbours no closer than keeps them clear
# whichever way they lie, links owned by their category and ending on the drawn edges, and `release` alone
# or with the rest never owning a leaf or an outer link.
# The full original set is a capacity bound (18 leaves), not a set the rules offer at once.
static func action_tree_radial_layout(t) -> void:
 var strikes=["strike_0","strike_1","heavy_0","heavy_1","kick_0","kick_1","kick_2","kick_3","kick_4","kick_5","kick_6","kick_7"]
 var stances=["Posture_sit","Posture_lie","Posture_stand_wall","WallMove_toward","DeepBreath"]
 var original=[{"id":"attack","leaves":strikes},{"id":"cast","leaves":["fireball_0"]},{"id":"release","leaves":["ManualRelease"]},{"id":"self","leaves":stances}]
 var witch=[{"id":"cast","leaves":["witch_hand_1","witch_mouth_1","witch_legs_1","witch_mind_1"]},{"id":"release","leaves":[]},{"id":"self","leaves":["witch_hand_0","witch_mouth_0","witch_legs_0","witch_mind_0"]+stances}]
 var bare=[{"id":"attack","leaves":[]},{"id":"release","leaves":[]},{"id":"self","leaves":["DeepBreath"]}]
 # [name, categories, expanded, both rings, leaves expected clockwise from the lower left].
 var cases=[
  ["original attack",original,"attack",false,strikes],["original cast",original,"cast",false,["fireball_0"]],["original self",original,"self",false,stances],
  ["original release",original,"release",false,[]],["original closed",original,"",false,[]],["original all",original,"",true,["fireball_0"]+strikes+stances],
  ["witch cast",witch,"cast",false,witch[0].leaves],["witch self",witch,"self",false,witch[2].leaves],["witch missing attack",witch,"attack",false,[]],["witch all",witch,"self",true,witch[0].leaves+witch[2].leaves],
  ["bare self",bare,"self",false,["DeepBreath"]],["bare empty attack",bare,"attack",false,[]],["bare all",bare,"",true,["DeepBreath"]],
  ["release alone",[{"id":"release","leaves":[]}],"release",true,[]],
 ]
 var directions={"attack":Vector2(1,-1),"cast":Vector2(-1,-1),"release":Vector2(-1,1),"self":Vector2(1,1)}
 for dpi in [92,405,500]:
  var tokens=BattleMetrics.tokens(BattleMetrics.dp_per_logical(1080,dpi))
  var regions=BattleMetrics.regions(Vector2(1600,900),tokens)
  t.check(tokens.hit=={92:56,405:102,500:112}[dpi],"ACTION TREE action_tree_radial_layout fixture: dpi %d gives the desktop, the coarse and the largest hit area: %s" % [dpi,str(tokens.hit)])
  var hit=float(regions.tree_hit);var orb=maxf(regions.action_orb.size.x,float(tokens.hit));var center: Vector2=regions.tree_center
  tokens={"hit":hit,"coarse":tokens.coarse,"tree_radii":regions.tree_radii,"orb":orb}
  var bounds: Rect2=regions.tree_bounds
  # The widest name strip about a node: under its drawn edge, 1.1 hit diameters wide.
  var strip=RadialLayout.name_rect(hit)
  t.check(hit==(88.0 if dpi==92 else 112.0) and center==Vector2(800,450) and bounds==Rect2(8,8,1584,884) and is_equal_approx(strip.size.x,hit*1.1) and is_equal_approx(strip.get_center().x,0.0) and strip.position.y>=hit*0.46 and strip.size.y>=roundf(hit*0.2)*1.2,"ACTION TREE action_tree_radial_layout: the tree stands in the middle of the canvas with nodes of its own size and names under them: "+str([hit,center,bounds,strip]))
  var apart=Vector2(strip.end.x,strip.end.y).length()+hit/2.0
  for case in cases:
   var before=[case[1].duplicate(true),tokens.duplicate(true)]
   var out=RadialLayout.layout(center,case[1],case[2],case[3],tokens,bounds)
   var tag="ACTION TREE action_tree_radial_layout hit=%d %s: " % [int(hit),case[0]]
   var single=not case[3]
   var full=case[0]=="original all"
   t.check(before==[case[1],tokens],tag+"the inputs stay as given")
   var ids=case[1].map(func(c):return c.id)
   var fixed=out.inner.keys()==ids and ids.all(func(id):return out.inner[id].distance_to(center+directions[id].normalized()*regions.tree_radii.x)<0.01)
   t.check(fixed,tag+"every category keeps its own diagonal on the inner ring whichever others are missing: "+str(out.inner))
   # Clockwise order read from the points; the reading starts at the first expected leaf.
   var around=out.outer.keys()
   around.sort_custom(func(a,b):return (out.outer[a]-center).angle()<(out.outer[b]-center).angle())
   if not case[4].is_empty() and case[4][0] in around:
    var first=around.find(case[4][0])
    around=around.slice(first)+around.slice(0,first)
   t.check(around==case[4],tag+"every leaf is placed once, clockwise in its category's order, none for release: "+str(around))
   var circles=[["orb",center,orb/2.0]];var names={}
   for id in out.inner: circles.append([id,out.inner[id],hit/2.0])
   for leaf in out.outer: circles.append([leaf,out.outer[leaf],hit/2.0])
   for circle in circles.slice(1): names[circle[0]]=Rect2(circle[1]+strip.position,strip.size)
   var close=[]
   for i in circles.size():
    for j in i:
     var room=circles[i][1].distance_to(circles[j][1])-circles[i][2]-circles[j][2]
     if room<0.0: close.append([circles[i][0],circles[j][0],room])
     for pair in [[circles[i],circles[j]],[circles[j],circles[i]]]:
      if not names.has(pair[1][0]): continue
      var name: Rect2=names[pair[1][0]]
      if pair[0][1].distance_to(pair[0][1].clamp(name.position,name.end))<pair[0][2]: close.append([pair[0][0],"name of",pair[1][0]])
     if names.has(circles[i][0]) and names.has(circles[j][0]) and names[circles[i][0]].intersects(names[circles[j][0]]): close.append(["names of",circles[i][0],circles[j][0]])
   t.check(close.is_empty(),tag+"no hit circle and no name meets another node's: "+str(close))
   var spilled=circles.filter(func(c):return not bounds.grow(0.01).encloses(Rect2(c[1]-Vector2.ONE*c[2],Vector2.ONE*c[2]*2.0)) or (names.has(c[0]) and not bounds.grow(0.01).encloses(names[c[0]])))
   t.check(spilled.is_empty(),tag+"every hit circle and every name is inside the bounds: "+str(spilled))
   # One link per category from the centre button and one per leaf from the category owning it.
   var owners={}
   for category in case[1]:
    owners[[category.id,""]]=[center,orb,out.inner.get(category.id,Vector2.INF)]
    for leaf in category.leaves:
     if leaf in case[4]: owners[[category.id,leaf]]=[out.inner.get(category.id,Vector2.INF),hit,out.outer.get(leaf,Vector2.INF)]
   var wrong=[]
   for link in out.links:
    var ends=owners.get([link.category,link.leaf],[])
    owners.erase([link.category,link.leaf])
    if ends.is_empty(): wrong.append(["not owned",link]);continue
    var way: Vector2=(ends[2]-ends[0]).normalized()
    if link.from.distance_to(ends[0]+way*ends[1]*0.46)>0.01 or link.to.distance_to(ends[2]-way*hit*0.46)>0.01 or link.width!=(3.0 if dpi==92 else 5.0): wrong.append(["off the edge",link])
   t.check(wrong.is_empty() and owners.is_empty(),tag+"links join the drawn edges of a category and its own leaves, each exactly once: "+str([wrong,owners.keys()]))
   if single and not case[4].is_empty():
    # An opened category fans out evenly about its own direction, neighbours exactly as far apart as they
    # have to be.
    var axis: Vector2=directions[case[2]].normalized()
    var uneven=[]
    for i in case[4].size():
     var from: Vector2=out.outer[case[4][i]]-center
     var twin: Vector2=out.outer[case[4][case[4].size()-1-i]]-center
     if (2.0*from.dot(axis)*axis-from).distance_to(twin)>0.01: uneven.append(case[4][i])
     if i>0 and absf(out.outer[case[4][i]].distance_to(out.outer[case[4][i-1]])-apart)>0.01: uneven.append([case[4][i-1],case[4][i]])
    t.check(uneven.is_empty(),tag+"the opened leaves mirror about their category's direction at the least distance that keeps names clear: "+str(uneven))
   # The ring starts at the radius of the region table and widens only where a leaf would meet a category
   # or where the leaves need more room; past the bounds, with the capacity set on the coarse tree, it is
   # stretched sideways.
   var reaches=out.outer.values().map(func(p):return p.distance_to(center))
   t.check(out.overflow==(full and hit==112.0),tag+"only the capacity set on the coarse tree needs the stretched ring: "+str(out.overflow))
   if not out.overflow and not reaches.is_empty():
    var low=float(regions.tree_radii.y)
    t.check(reaches.all(func(r):return absf(r-reaches[0])<0.01) and reaches[0]>=low-0.01 and (case[4].size()>1 or reaches[0]<low+hit*0.3),tag+"the leaves share one circle about the centre, no smaller than the region table's and for a lone leaf hardly larger: "+str(reaches))

# docs/spec/battle-ui-dependencies.md「区划」: the region table reproduces the battle geometry that
# was literal before it existed, and only viewport size changes recompute it (never a card play).
static func battle_metrics_geometry(t) -> void:
 # Layout v2 keys (docs/record/proposals/battle-rewrite-v2.md §3.2, §5.2) are pure table data:
 # both density columns keep every resident leaf rect inside the canvas and disjoint, every
 # control at least `hit`, the starting rings of the action tree inside tree_bounds, and the hero rect and its
 # status row inside stage and disjoint from the rest at wall distance 0..4, 7 (clamped to 4) and no wall (2).
 var desktop_regions=BattleMetrics.regions(Vector2(1600,900),BattleMetrics.tokens(BattleMetrics.dp_per_logical(1080,92)))
 var coarse_regions=BattleMetrics.regions(Vector2(1600,900),BattleMetrics.tokens(BattleMetrics.dp_per_logical(1080,405)))
 t.check(float(desktop_regions.hit)==56.0 and float(coarse_regions.hit)==102.0,"METRICS v2 fixtures are the desktop (hit 56) and coarse (hit 102) columns: "+str([desktop_regions.hit,coarse_regions.hit]))
 for regions in [desktop_regions,coarse_regions]:
  var tag="hit="+str(regions.hit)+" "
  var ring_bad=[]
  for d in [-3,-1,0,1,2,3,4,7]: ring_bad.append_array(battle_metrics_v2_conflicts(regions,d,true))
  ring_bad.append_array(battle_metrics_v2_conflicts(regions,0,false))
  # The left column under a header: the same places, cut from above, and nothing starts above the header's end.
  var column=BattleMetrics.left_column(regions,BattleMetrics.COLUMN_TOP)
  ring_bad.append_array(battle_metrics_v2_conflicts(regions.merged(column,true),2,true))
  for key in ["pleasure_pillar","portrait_art","column_foot"]:
   if column[key].end!=regions[key].end or column[key].size.x!=regions[key].size.x or column[key].position.y<BattleMetrics.COLUMN_TOP: ring_bad.append("left column "+key+str(column[key]))
  if column.column!=Rect2(0,BattleMetrics.COLUMN_TOP,360,900-BattleMetrics.COLUMN_TOP) or column.body_plus!=Rect2(regions.body_plus.position+Vector2(0,BattleMetrics.COLUMN_TOP),regions.body_plus.size) or BattleMetrics.left_column(regions,0.0).pleasure_pillar!=regions.pleasure_pillar: ring_bad.append("left column "+str(column))
  t.check(ring_bad.is_empty(),"METRICS v2 "+tag+"resident rects are inside 1600x900, disjoint (piles inside hand band), controls >= hit, and the hero rect and status row stay inside stage and clear of the rest at wall distance -3, -1, 0..4, 7 and no wall: "+str(ring_bad))
  # The transitional hand band holds the cards at their present size above and beside everything that
  # takes the pointer at the foot of the page, and the transitional powers key stands clear of the energy.
  var cut=["energy","mana_bottle","mana_stock","mana_deposit","mana_withdraw","draw_pile","discard_pile","action_caption","action_orb","end_turn","surrender"].filter(func(key):return regions.hand_transit.intersects(regions[key]))
  cut.append_array(["energy","mana_bottle","mana_stock","mana_deposit","card_band","portrait_column"].filter(func(key):return regions.powers_transit.intersects(regions[key])))
  t.check(cut.is_empty() and Rect2(0,0,1600,900).encloses(regions.hand_transit) and regions.powers_transit.size.x>=regions.hit and regions.powers_transit.size.y>=regions.hit,"METRICS v2 "+tag+"the transitional hand band and powers key meet no control of the foot: "+str(cut))
  var x0=BattleMetrics.hero_rect(regions,0,true).get_center().x
  var step=BattleMetrics.hero_rect(regions,1,true).get_center().x-x0
  t.check(is_equal_approx(x0,560.0) and is_equal_approx(step,30.0 if not regions.coarse else 36.0),"METRICS v2 "+tag+"hero centre is 560 plus one wall step per cell: "+str([x0,step]))
  # The status row follows the portrait: same horizontal centre at every wall cell and with no wall.
  var off_centre=[]
  for pos in [[0,true],[1,true],[2,true],[3,true],[4,true],[0,false]]:
   var status_x=BattleMetrics.hero_status_rect(regions,pos[0],pos[1]).get_center().x
   if not is_equal_approx(status_x,BattleMetrics.hero_rect(regions,pos[0],pos[1]).get_center().x): off_centre.append(pos)
  t.check(off_centre.is_empty(),"METRICS v2 "+tag+"hero status row centre x follows the hero centre at wall distance 0..4 and no wall: "+str(off_centre))
  var same=[]
  for pair in [[7,true,4,true],[0,false,2,true],[-1,true,0,true],[-3,true,0,true]]:
   if BattleMetrics.hero_rect(regions,pair[0],pair[1])!=BattleMetrics.hero_rect(regions,pair[2],pair[3]) or BattleMetrics.hero_status_rect(regions,pair[0],pair[1])!=BattleMetrics.hero_status_rect(regions,pair[2],pair[3]): same.append(pair)
  t.check(same.is_empty() and BattleMetrics.hero_rect(regions,3,true)!=BattleMetrics.hero_rect(regions,4,true) and BattleMetrics.hero_rect(regions,-1,true)!=BattleMetrics.hero_rect(regions,1,true),"METRICS v2 "+tag+"hero and status row: distance 7 sits at 4, no wall at 2, negative at 0, 3 differs from 4: "+str(same))
  var bounds: Rect2=regions.tree_bounds
  var reach=float(regions.tree_radii.y)+float(regions.tree_hit)/2.0
  var tree_box=Rect2(regions.tree_center-Vector2(reach,reach),Vector2(reach,reach)*2.0)
  t.check(bounds.encloses(tree_box),"METRICS v2 "+tag+"outer ring plus half a node fits in tree_bounds: "+str(tree_box)+" in "+str(bounds))
 # Superseded keys keep their pre-layout-v2 values (no reader changes in this table revision);
 # the expected literals are BattleMetrics.regions output at commit eb0559b.
 var old_desktop={"side_dock":Rect2(0,64,260,531),"hero_stage":Rect2(442.1,170.5,295.8,331.5),"hero_status":Rect2(386,196,52,306),"overlay":Rect2(0,64,1600,482),"hand_card_height":252.0,"enemy_stage_left":788.0,"enemy_stage_width":780.0,"canvas":Vector2(1600,900)}
 var old_coarse={"side_dock":Rect2(0,64,260,531)}
 var drift=[]
 for pair in [[desktop_regions,old_desktop],[coarse_regions,old_coarse]]:
  for key in pair[1]:
   if pair[0].get(key)!=pair[1][key]: drift.append(key+"@"+str(pair[0].hit)+"="+str(pair[0].get(key)))
 t.check(drift.is_empty(),"METRICS v2 superseded keys keep their previous values: "+str(drift))
 # Layout v2 keys are every key except the superseded ones.
 var v2_keys=desktop_regions.keys().filter(func(k): return not V2_SUPERSEDED.has(k))
 # Wide canvas (clamped to 2100) only widens enemy_stage; every other v2 key keeps its 1600 value.
 for regions in [desktop_regions,coarse_regions]:
  var wide=BattleMetrics.regions(Vector2(2133,900),BattleMetrics.tokens(BattleMetrics.dp_per_logical(1080,405 if regions.coarse else 92)))
  var moved=[]
  for key in v2_keys:
   if key!="enemy_stage" and wide.get(key)!=regions.get(key): moved.append(key)
  var stage: Rect2=regions.enemy_stage
  var wide_stage: Rect2=wide.enemy_stage
  t.check(v2_keys.size()>=20 and moved.is_empty() and wide_stage.position==stage.position and wide_stage.size==stage.size+Vector2(500,0),"METRICS v2 hit="+str(regions.hit)+" a 2133x900 canvas only widens enemy_stage by 500: moved="+str(moved)+" stage="+str(wide_stage))
 # Density boundary: hit one below BattleMetrics.COARSE_HIT reads the desktop column, hit at it the coarse column.
 var edge={}
 for dpi in range(100,600):
  var hit=int(BattleMetrics.tokens(BattleMetrics.dp_per_logical(900,dpi)).hit)
  if (hit==BattleMetrics.COARSE_HIT-1 or hit==BattleMetrics.COARSE_HIT) and not edge.has(hit): edge[hit]=dpi
 var columns=[]
 for pair in [[BattleMetrics.COARSE_HIT-1,desktop_regions],[BattleMetrics.COARSE_HIT,coarse_regions]]:
  if not edge.has(pair[0]):
   columns.append("no dpi for hit "+str(pair[0]))
   continue
  var regions=BattleMetrics.regions(Vector2(1600,900),BattleMetrics.tokens(BattleMetrics.dp_per_logical(900,edge[pair[0]])))
  for key in v2_keys:
   if regions.get(key)!=pair[1].get(key): columns.append(str(pair[0])+":"+key)
 t.check(columns.is_empty(),"METRICS v2 hit "+str(BattleMetrics.COARSE_HIT-1)+" reads the desktop column and hit "+str(BattleMetrics.COARSE_HIT)+" the coarse column: dpi="+str(edge)+" "+str(columns))
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 t.check(String(ui.view.phase)=="battle","METRICS geometry fixture is an ordinary battle page")
 var hero=ui.find_child("HeroArt",true,false)
 t.check(is_instance_valid(hero) and hero.get_rect().is_equal_approx(Rect2(442.1,170.5,295.8,331.5)),"METRICS HeroArt keeps its pre-table rect: "+(str(hero.get_rect()) if is_instance_valid(hero) else "missing"))
 var order=ui._enemy_row()
 var row_scale=minf(1.0,780.0/(280.0*maxi(1,order.size())))
 var row_start=788.0+(780.0-order.size()*280.0*row_scale)/2.0
 var misplaced=[]
 for i in range(order.size()):
  var id=String(order[i].get("id",""))
  var group=ui.find_child("EnemyGroup_"+id,true,false)
  var want=Vector2(row_start+i*280.0*row_scale,497.0*(1.0-row_scale))
  if not is_instance_valid(group) or not group.position.is_equal_approx(want) or not group.scale.is_equal_approx(Vector2.ONE*row_scale): misplaced.append(id)
 t.check(not order.is_empty() and misplaced.is_empty(),"METRICS EnemyGroup_* keep their pre-table positions: "+str(misplaced))
 t.check(battle_metrics_hand_misplaced(ui).is_empty(),"METRICS hand cards keep their pre-table slots: "+str(battle_metrics_hand_misplaced(ui)))
 var counter=ui.get("battle_metrics_recomputes")
 t.check(counter!=null and int(counter)>=1,"METRICS the region table is computed when the page starts: "+str(counter))
 if counter==null: return
 ui.game.state.energy=20
 ui.render(ui.game.get_view());await t.frames()
 var played=0
 for n in range(2):
  var choices=TargetQueries.facts(ui.view,"card").filter(func(c):return c.valid)
  if choices.is_empty(): break
  ui.command_router.emit("card",choices[0]);await t.frames(2,false)
  played+=1
 t.check(played==2 and int(ui.battle_metrics_recomputes)==int(counter),"METRICS two card plays never recompute the region table: played="+str(played)+" recomputes="+str(ui.battle_metrics_recomputes)+" before="+str(counter))
 # Draw and discard motion finish before the slots are read; the resting slot is `home`.
 await t.frames(30)
 t.check(battle_metrics_hand_misplaced(ui).is_empty(),"METRICS the hand re-laid out after plays still uses the table slots: "+str(battle_metrics_hand_misplaced(ui)))
 ui.get_viewport().size_changed.emit();await t.frames()
 t.check(int(ui.battle_metrics_recomputes)==int(counter)+1,"METRICS a viewport size change recomputes the region table exactly once")
 # While cards to keep are chosen, the bar of that choice ends above the powers key of either column in every
 # language and stays on the page, a click on the middle or the upper edge of that key opens its drawer, and
 # a click on a card of the bar keeps it, one on the last option ends the choice.
 var covered=[]
 for setup in [[405,"zh_CN"],[405,"en_US"],[405,"ja_JP"],[92,"zh_CN"],[92,"en_US"],[92,"ja_JP"]]:
  ui.density_override=BattleMetrics.dp_per_logical(1080,setup[0]);ui._set_language(setup[1])
  ui.restart(42);ui.get_viewport().size_changed.emit();await t.frames(4)
  ui.game.Cards.request_retain(ui.game,2);ui.render();await t.frames(4)
  var bar=ui.find_child("RetainSelectionBar",true,false);var powers=ui.find_child("OpenPowers",true,false)
  if not ui.view.pending_retain or bar==null or powers==null or bool(ui.battle_regions.coarse)!=(setup[0]==405): covered.append(setup+["fixture"]);continue
  var key_rect=powers.get_global_rect();var bar_rect=bar.get_global_rect()
  if bar_rect.end.y>key_rect.position.y+0.5 or not ui.get_viewport_rect().encloses(bar_rect): covered.append(setup+["bar",bar_rect,key_rect])
  for point in [key_rect.get_center(),Vector2(key_rect.get_center().x,key_rect.position.y+1.0)]:
   await t.move_mouse(point);await t.mouse_button(point,MOUSE_BUTTON_LEFT,true);await t.mouse_button(point,MOUSE_BUTTON_LEFT,false)
   if not ui.show_deck or ui.deck_zone!="powers" or ui.find_child("InformationDrawer",true,false)==null: covered.append(setup+["does not open",point])
   await t.close_information()
  var left=int(ui.view.retain_left);var answered=[]
  for kind in ["retain","retain_skip"]:
   var options=TargetQueries.facts(ui.view,"retain").filter(func(c):return c.payload.kind==kind)
   if options.is_empty(): break
   await t.click_control(t.candidate_button(options[-1]));await t.frames(4)
   answered.append([int(ui.view.retain_left),bool(ui.view.pending_retain)])
  if answered.size()<2 or answered[0]!=[left-1,true] or answered[1][1]: covered.append(setup+["options",answered])
 # Six cards stand side by side in that bar, 8 apart. A full hand does not fit: there the right card lies over
 # the left one, the row ends inside the bar and every card keeps a strip no narrower than `hit`. Each run clicks
 # one card 2 pixels inside an end of its strip, the right end of the first or the left end of the last, and that
 # very card is kept.
 var crowded=[];var page=ui.get_viewport_rect()
 ui._set_language("zh_CN")
 for dpi in [405,92]:
  ui.density_override=BattleMetrics.dp_per_logical(1080,dpi)
  for run in [[6,0],[ui.game.B.HAND_LIMIT,0],[ui.game.B.HAND_LIMIT,-1]]:
   ui.restart(42);ui.get_viewport().size_changed.emit();await t.frames(4)
   while ui.game.state.hand.size()<run[0]: preload("res://tests/curse_cases.gd").give(ui.game,"strain")
   ui.game.Cards.request_retain(ui.game,2);ui.render();await t.frames(4)
   var bar=ui.find_child("RetainSelectionBar",true,false)
   var options=TargetQueries.facts(ui.view,"retain").filter(func(c):return c.payload.kind=="retain")
   var faces=options.map(func(c):return t.candidate_button(c))
   if bar==null or options.size()!=run[0] or null in faces or bool(ui.battle_regions.coarse)!=(dpi==405): crowded.append([dpi,run,"fixture",options.size()]);continue
   var places=faces.map(func(face):return face.get_global_rect())
   var steps=range(1,places.size()).map(func(i):return places[i].position.x-places[i-1].position.x)
   if not page.encloses(bar.get_global_rect()) or not places.all(func(place):return bar.get_global_rect().encloses(place)): crowded.append([dpi,run,"off the page or the bar",bar.get_global_rect(),places[0],places[-1]])
   if run[0]==6 and not steps.all(func(step):return is_equal_approx(step,places[0].size.x+8.0)): crowded.append([dpi,run,"gap",steps])
   if not steps.all(func(step):return step>=float(ui.battle_regions.hit)): crowded.append([dpi,run,"strip",steps])
   var point=Vector2(places[-1].position.x+2.0 if run[1]<0 else minf(places[0].end.x,places[1].position.x)-2.0,places[0].get_center().y)
   await t.move_mouse(point);await t.mouse_button(point,MOUSE_BUTTON_LEFT,true);await t.mouse_button(point,MOUSE_BUTTON_LEFT,false)
   var kept=ui.game.state.hand.filter(func(card):return card.retain_until>=0).map(func(card):return card.uid)
   if kept!=[options[run[1]].payload.uid]: crowded.append([dpi,run,"keeps",kept,options[run[1]].payload.uid])
 t.check(crowded.is_empty(),"METRICS six cards to keep stand 8 apart, a full hand of them overlaps inside the bar on the page of both columns, and the visible strip of a card keeps that card: "+str(crowded))
 ui.density_override=0.0;ui._set_language("zh_CN");ui.restart(42);ui.get_viewport().size_changed.emit();await t.frames(4)
 t.check(covered.is_empty(),"METRICS the bar of the cards to keep stands on the page above the powers key of both columns and its options take a click: "+str(covered))

# Stack shot body: eyes and palm fold to "+1", thigh to the most a slot holds; the 0.2 pieces clear
# in one press (glow).
const STACK_SHOT_PIECES={"eyes":[3,9],"mouth":[0.2],"upper_arm":[1,7,9,9],"forearm":[0.2,5,5],"wrist":[1,9,9],"palm":[4,8],"thigh":[1,2,3,6,8,9],"calf":[0.2,3,5],"ankle":[2,5,5],"foot":[6,9]}

# Arc template picker shots, each reached through real input (card click, pointer hover, touch
# hold); taken only when named (or "*"). Dense: ten parts with one to six pieces (folded, "+n" in
# three tier colours). Spread (1920x1080 only): a slip card cannot reach the two wrist
# pieces under the outer wrist piece, so they stack behind it.
static func restraint_arc_shots(t, tag: String, coarse: bool) -> void:
 var ui=t.ui
 var Layout=preload("res://tests/body_layout_ui_cases.gd")
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var wanted=func(name: String) -> bool:return name in t.screenshots or "*" in t.screenshots
 var dense="ui-v2-"+tag+"-restraint-dense.png";var expand="ui-v2-"+tag+"-restraint-expand.png"
 if wanted.call(dense) or (tag!="1280x720" and wanted.call(expand)):
  var pieces={"eyes":[3,9],"mouth":[5],"upper_arm":[3,7,9,9],"forearm":[2,5,5],"wrist":[2,9,9],"palm":[4,8],"thigh":[1,2,3,6,8,9],"calf":[3,3,5],"ankle":[2,5,5],"foot":[6,9]}
  var card=await Layout.arc_fixture(t,pieces)
  var picker=await Layout.arc_open(t,card)
  await t.move_mouse(Vector2(t.root.size)-Vector2(12,12));await t.frames(10)
  t.check(picker!=null and not picker._layout.stacks.is_empty(),"VIEWPORTS "+tag+" the dense restraint picker folds parts with +n")
  if wanted.call(dense): await t.capture(dense)
  if picker!=null and tag!="1280x720" and wanted.call(expand) and not picker._layout.stacks.is_empty():
   var id=""
   for k in picker._layout.stacks:
    if id=="" or picker._layout.stacks[k].size()>picker._layout.stacks[id].size(): id=k
   var point=picker.find_child("RestraintFrame_"+id,true,false).get_global_rect().get_center()
   if coarse:
    var touch=preload("res://tests/touch_ui_cases.gd")
    await touch.hold(t,point);await touch.finger(t,point,false)
   else: await t.move_mouse(point)
   await t.frames(10)
   t.check(picker.expanded==id,"VIEWPORTS "+tag+" a real hover or hold opens the restraint overlay")
   await t.capture(expand)
  await Layout.arc_close(t)
 var spread="ui-v2-"+tag+"-restraint-spread.png";var spread_expand="ui-v2-"+tag+"-restraint-spread-expand.png"
 if tag=="1920x1080" and (wanted.call(spread) or wanted.call(spread_expand)):
  var card=await Layout.menu_fixture(t,["ankle","eyes"],"slip")
  for layer in 3: ui.game.add_fixture("wrist",6+layer,10,false,layer)
  ui.render();await t.frames()
  var picker=await Layout.arc_open(t,card)
  await t.move_mouse(Vector2(t.root.size)-Vector2(12,12));await t.frames(10)
  var hosted=picker!=null and picker._layout.mode=="spread" and not picker._layout.stacks.is_empty()
  t.check(hosted,"VIEWPORTS "+tag+" a spread body stacks covered pieces behind their outer frame")
  if wanted.call(spread): await t.capture(spread)
  if hosted and wanted.call(spread_expand):
   var id=String(picker._layout.stacks.keys()[0])
   await t.move_mouse(picker.find_child("RestraintFrame_"+id,true,false).get_global_rect().get_center());await t.frames(10)
   await t.capture(spread_expand)
  await Layout.arc_close(t)
 # Stack shots (named only; 1920x1080 and 2400x1080, each character): folded parts from "+1" up to
 # the largest "+n" a slot holds, glowing, selectable and gray frames, a crotch-wrist rope with its
 # gray crotch end. "-focus" (first character, 1920x1080) then tabs the keyboard focus onto the
 # frame right under a stacked frame on the same side, so its ring sits next to that "+n".
 var focus="ui-v2-"+tag+"-restraint-stack-focus.png"
 for who in [ui.selected_character,"witch"]:
  var stack="ui-v2-"+tag+"-restraint-stack-"+String(who)+".png"
  var take_focus=who!="witch" and tag=="1920x1080" and wanted.call(focus)
  if tag=="1280x720" or not (wanted.call(stack) or take_focus): continue
  var character=ui.selected_character
  ui.selected_character=who
  var card=await Layout.arc_fixture(t,STACK_SHOT_PIECES)
  var crotch=ui.game._install_special("crotch_rope_low","special_3_a")
  var wrist=ui.game.state.equipment.filter(func(e):return String(e.slot)=="wrist")
  if not crotch.is_empty() and not wrist.is_empty(): ui.game._install_link(crotch.id,wrist[0].id,8,"fixture")
  ui.render();await t.frames()
  var picker=await Layout.arc_open(t,card)
  await t.move_mouse(Vector2(t.root.size)-Vector2(12,12));await t.frames(10)
  var seen={"kinds":{},"counts":[],"link":false}
  if picker!=null:
   for f in picker.find_children("RestraintFrame_*","",true,false): seen.kinds[String(f.get_meta("frame_kind",""))]=true
   for id in picker._layout.stacks: seen.counts.append(picker._layout.stacks[id].size())
   seen.link=not picker._layout.links.is_empty()
  seen.counts.sort()
  t.check(picker!=null and seen.counts.has(1) and seen.counts.size()>1 and seen.kinds.has("open") and seen.kinds.size()>1 and seen.link,"VIEWPORTS "+tag+" the "+String(who)+" stack shot has +1 and a larger +n, selectable and gray frames and a link: "+str(seen))
  if wanted.call(stack): await t.capture(stack)
  if picker!=null and take_focus:
   # The unstacked frame nearest below any stacked frame on its side.
   var below="";var nearest=INF
   for id in picker._layout.stacks:
    var top: Rect2=picker._layout.outer[id]
    for other in picker._layout.drawn:
     if picker._layout.stacks.has(other) or picker._layout.side[other]!=picker._layout.side[id]: continue
     var gap=Rect2(picker._layout.drawn[other]).position.y-top.end.y
     if gap>=0.0 and gap<nearest: below=other;nearest=gap
   var bound=picker.focus_order().size()+1
   while below!="" and picker.focus_id!=below and bound>0:
    await keys.tap(t,KEY_TAB);bound-=1
   await t.frames(10)
   t.check(below!="" and picker.focus_id==below,"VIEWPORTS "+tag+" keyboard focus reaches the frame right under a stacked frame: "+below)
   await t.capture(focus)
  await Layout.arc_close(t)
  ui.selected_character=character
 await Layout.menu_fixture(t,["wrist","ankle"])

# docs/record/proposals/battle-rewrite-v2.md §11.2: the nine reference screenshots (three viewports x
# idle/open/target) are reached through real input only; 2400x1080 uses the phone density through
# ui/main.gd::density_override so the coarse tokens are exercised on a desktop host.
const VIEWPORT_SHOTS=[[Vector2i(1920,1080),false],[Vector2i(1280,720),false],[Vector2i(2400,1080),true]]
static func battle_three_viewports(t) -> void:
 var ui=t.ui
 var old_size=t.root.size
 var screen=DisplayServer.window_get_current_screen()
 var screen_dp=BattleMetrics.dp_per_logical(float(DisplayServer.screen_get_size(screen).y),float(DisplayServer.screen_get_dpi(screen)))
 for entry in VIEWPORT_SHOTS:
  var size: Vector2i=entry[0];var tag="%dx%d" % [size.x,size.y]
  var dp=BattleMetrics.dp_per_logical(1080,405) if entry[1] else 0.0
  ui.density_override=dp
  ui.restart(42);await t.frames(8)
  t.root.size=size;await t.frames(8)
  var want=BattleMetrics.regions(ui.get_viewport().get_visible_rect().size,BattleMetrics.tokens(dp if dp>0.0 else screen_dp))
  t.check(t.root.size==size and String(ui.view.phase)=="battle" and ui.battle_regions==want,"VIEWPORTS "+tag+" battle page uses the region table of its size and density (coarse="+str(entry[1])+")")
  await t.move_mouse(Vector2(4,4));await t.frames(30)
  await t.capture("ui-v2-"+tag+"-idle.png")
  # The witch idle page in the same viewport (named or all shots): a witch run under its palette,
  # then back to the previous character before the open and target shots.
  if "ui-v2-"+tag+"-idle-witch.png" in t.screenshots or "*" in t.screenshots:
   var idle_character=ui.selected_character
   ui.selected_character="witch";ui.restart(42);await t.frames(8)
   await t.move_mouse(Vector2(4,4));await t.frames(30)
   t.check(String(ui.view.get("character_id",""))=="witch" and ui.applied_palette=="witch","VIEWPORTS "+tag+" the witch idle page renders under the witch palette")
   await t.capture("ui-v2-"+tag+"-idle-witch.png")
   ui.selected_character=idle_character;ui.restart(42);await t.frames(8)
   await t.move_mouse(Vector2(4,4));await t.frames(30)
  t.action_button("BasicAttack_strike","node");await t.frames(30)
  t.check(ui.action_menu_open,"VIEWPORTS "+tag+" a real click opens the action entry")
  await t.capture("ui-v2-"+tag+"-open.png")
  var frozen=ui.game.export_snapshot()
  # The open tree covers the page: it is folded before the card is picked up.
  t.tap(ui.find_child("ActionMenuButton",true,false));await t.frames()
  var uid=ui.view.hand[0].uid;var start=t.card_point(uid)
  await t.lift(start);await t.frames(30)
  t.check(t.root.gui_is_dragging(),"VIEWPORTS "+tag+" a real card drag reaches the target state")
  await t.capture("ui-v2-"+tag+"-target.png")
  await t.move_mouse(Vector2(800,40),true);await t.mouse_button(Vector2(800,40),MOUSE_BUTTON_LEFT,false);await t.frames()
  t.check(ui.game.export_snapshot()==frozen,"VIEWPORTS "+tag+" capturing the three states leaves the game snapshot unchanged")
  # Body menu: a real click on a body card opens card mode; the pointer rests on a part with a row.
  await preload("res://tests/body_layout_ui_cases.gd").menu_fixture(t,["wrist","ankle"])
  var body_cards=ui.view.hand.filter(func(h):return h.type=="strain" and ui.keyboard_input.body_card(h.uid))
  t.check(not body_cards.is_empty(),"VIEWPORTS "+tag+" the fixture hand has a body-target card")
  if not body_cards.is_empty():
   await t.open_body_menu(body_cards[0].uid);await t.frames(10)
   var picker=ui.find_child("RestraintPicker",true,false)
   var usable=picker.find_children("RestraintFrame_*","",true,false).filter(func(f):return String(f.get_meta("frame_kind",""))=="open") if picker!=null else []
   if not usable.is_empty(): await t.move_mouse(usable[0].get_global_rect().get_center());await t.frames(30)
   t.check(ui._body_overlay_mode()=="restraint" and not usable.is_empty() and ui.term_anchor==usable[0],"VIEWPORTS "+tag+" a real click opens the restraint picker and hovering a frame shows its details")
   await t.capture("ui-v2-"+tag+"-body-menu.png")
   await t.move_mouse(Vector2(1580,880));await t.frames(10)
   await t.capture("ui-v2-"+tag+"-restraint.png")
   await preload("res://tests/keyboard_ui_cases.gd").tap(t,KEY_ESCAPE)
   # The same picker for the witch (sidebar base, wrists and ankles).
   if "ui-v2-"+tag+"-restraint-witch.png" in t.screenshots or "*" in t.screenshots:
    var character=ui.selected_character
    ui.selected_character="witch"
    var witch_card=await preload("res://tests/body_layout_ui_cases.gd").menu_fixture(t,["wrist","ankle"])
    await t.open_body_menu(witch_card.uid);await t.frames(10)
    await t.move_mouse(Vector2(1580,880));await t.frames(10)
    t.check(ui._body_overlay_mode()=="restraint" and String(ui.view.get("character_id",""))=="witch","VIEWPORTS "+tag+" the witch release card opens the restraint picker")
    await t.capture("ui-v2-"+tag+"-restraint-witch.png")
    await preload("res://tests/keyboard_ui_cases.gd").tap(t,KEY_ESCAPE)
    ui.selected_character=character
    await preload("res://tests/body_layout_ui_cases.gd").menu_fixture(t,["wrist","ankle"])
   # Arc template shots (named only): dense (folded parts with "+n"), the overlay on a folded
   # frame (mouse hover on desktop, a touch hold under the coarse grain), and at 1920x1080 a
   # spread body with a covered piece stacked behind its outer frame, then that overlay.
   await restraint_arc_shots(t,tag,entry[1])
   # Body drag shot: a real drag of the same card held over the battlefield (that the body layer
   # stays closed is judged by body_layout_ui_cases.gd::drag_overlay).
   var point=t.card_point(body_cards[0].uid)
   await t.lift(point)
   var held=Vector2(point.x,point.y-260)
   await t.move_mouse(held,true);await t.frames(10)
   t.check(t.root.gui_is_dragging(),"VIEWPORTS "+tag+" the body card drag is held for the shot")
   await t.capture("ui-v2-"+tag+"-body-drag.png")
   await t.move_mouse(Vector2(800,30),true);await t.mouse_button(Vector2(800,30),MOUSE_BUTTON_LEFT,false);await t.frames()
  # Fireball shots (named only): armed with F, the hero is lit as a fireball target; at 1920x1080
  # also the picker entered from the hero (both judged by body_layout_ui_cases.gd::fireball_hero_pick).
  if "ui-v2-"+tag+"-fireball-self.png" in t.screenshots or "*" in t.screenshots:
   var keys=preload("res://tests/keyboard_ui_cases.gd")
   await preload("res://tests/body_layout_ui_cases.gd").fireball_fixture(t,["wrist","ankle"])
   # Composition only: the flame flourish's gain line (its action callout and its battle feed row)
   # fades before the shot, waited for at most 8 s.
   var deadline=Time.get_ticks_msec()+8000
   while Time.get_ticks_msec()<deadline and (ui.find_child("PlayerActionFeedback",true,false)!=null or (is_instance_valid(ui.battle_feed) and not (ui.battle_feed.rows.is_empty() and ui.battle_feed.pending.is_empty()))): await t.frames(1)
   await keys.tap(t,KEY_F);await t.move_mouse(Vector2(4,4));await t.frames(30)
   t.check(ui.keyboard_input.selection.get("type","")=="fireball" and t.hero_lit(),"VIEWPORTS "+tag+" the armed fireball lights the hero")
   await t.capture("ui-v2-"+tag+"-fireball-self.png")
   if tag=="1920x1080":
    await t.click_control(t.hero_target());await t.move_mouse(Vector2(1580,880));await t.frames(30)
    t.check(ui._body_overlay_mode()=="restraint","VIEWPORTS "+tag+" a hero click enters the fireball's restraint picker")
    await t.capture("ui-v2-"+tag+"-fireball-pick.png")
    await keys.tap(t,KEY_ESCAPE)
   await keys.tap(t,KEY_ESCAPE)
 ui.density_override=0.0
 t.root.size=old_size;await t.frames(8)

# Rest hook shot (1920x1080): a real click on 「使用挂钩」 opens the pick layer; its title and the
# layer itself are judged by equipment_ui_cases.gd::noncard_menu.
static func hook_menu_shot(t) -> void:
 var ui=t.ui
 await t.start_practice("Practice_head_harness")
 t.check(await t.click("posture",{"dest":"sit","wall":false}),"HOOK MENU seated practice reaches the hook")
 await t.open_hook_pick();await t.frames(10)
 await t.capture("ui-v2-1920x1080-hook-menu.png")
 if ui._close_body_overlay(): ui.render()
 ui.restart(42);await t.frames()

# docs/record/proposals/battle-rewrite-v2.md §10.3: ui/main.gd::_apply_character_palette is the one
# switch; repeated renders of one run switch once, and an unknown character reads the default table.
static func palette_single_switch(t) -> void:
 var ui=t.ui;var Palette=preload("res://ui/visual_theme.gd")
 var reads=func(id: StringName) -> bool:
  var table=Palette.palette(id)
  return Palette.TOKENS.all(func(k):return Palette.color(k)==table[k])
 ui.restart(42);await t.frames(4)
 t.check(ui.applied_palette=="original" and reads.call(&"original") and Palette.color(&"accent.primary")!=Palette.DEFAULT_PALETTE[&"accent.primary"],"PALETTE a run of the original character renders the original table, whose accent differs from the default: "+str(ui.applied_palette))
 ui.applied_palette=""
 var before=int(ui.palette_switches)
 for n in range(10): ui.render(ui.view)
 t.check(int(ui.palette_switches)==before+1 and ui.applied_palette=="original","PALETTE ten renders of one run switch the palette exactly once: "+str(int(ui.palette_switches)-before))
 # Every phase switch (restart, home pick, new run, load) switches exactly once when the character
 # changes and not at all when it stays. A switch between the two characters changes the merged
 # table and rebuilds the theme; a switch between two ids that both fall back to the default table
 # rebuilds neither the theme nor the page (boundary: equal merged table).
 var theme=ui.theme
 var switches=func():return int(ui.palette_switches)-before
 ui.restart(42);await t.frames(4)
 t.check(switches.call()==1 and ui.theme==theme,"PALETTE a restart with the same character does not switch: "+str(switches.call()))
 var original_run=ui.game.export_snapshot()
 ui._return_home();await t.frames(4)
 var pick=ui.find_child("CharacterSelect",true,false)
 t.check(pick!=null and switches.call()==1,"PALETTE returning home with the same character does not switch")
 if pick==null: return
 # Home preview: picking a character repaints the home page under its table at once.
 pick.select(1);pick.item_selected.emit(1);await t.frames()
 var title=ui.find_child("HomeTitle",true,false)
 t.check(switches.call()==2 and ui.applied_palette=="witch" and ui.theme!=theme and reads.call(&"witch") and title!=null and title.get_theme_color("font_color")==Palette.palette(&"witch")[&"accent.primary"],"PALETTE picking witch on home switches once, rebuilds the theme and previews the witch table on the home page: "+str(switches.call())+" "+ui.applied_palette)
 # The switch re-renders the home page, so the picker is a new node.
 theme=ui.theme
 pick=ui.find_child("CharacterSelect",true,false)
 t.check(pick!=null,"PALETTE the home page rebuilt by the switch still offers the character picker")
 if pick==null: return
 pick.item_selected.emit(1);await t.frames()
 ui.restart(42);await t.frames(4)
 t.check(String(ui.view.character_id)=="witch" and switches.call()==2 and ui.theme==theme,"PALETTE re-picking witch and starting a witch run do not switch again: "+str(switches.call()))
 var store=ui.SaveStore.new("res://build/palette-saves-"+str(Time.get_ticks_usec()))
 var written=store.write_game(ui.game)
 ui._resume_snapshot(original_run);await t.frames(4)
 t.check(String(ui.view.character_id)=="original" and ui.applied_palette=="original" and switches.call()==3 and reads.call(&"original"),"PALETTE loading an original run from a witch run switches once: "+str(switches.call()))
 ui._resume_snapshot(original_run);await t.frames(4)
 ui._quick_sl();await t.frames(4)
 t.check(switches.call()==3,"PALETTE loading again and quick restart with the same character do not switch: "+str(switches.call()))
 # A witch save read back from disk through the continue path renders under the witch table.
 var saves=ui.saves;ui.saves=store
 ui._continue_save(String(written.get("slot","")));await t.frames(4)
 ui.saves=saves
 var end_turn=ui.find_child("EndTurnButton",true,false)
 t.check(bool(written.get("ok",false)) and String(ui.view.character_id)=="witch" and ui.applied_palette=="witch" and switches.call()==4 and reads.call(&"witch") and end_turn!=null and end_turn.get_theme_stylebox("normal").bg_color==Palette.palette(&"witch")[&"accent.primary"].darkened(0.15),"PALETTE continuing a witch save from disk switches once and builds the battle page under the witch table: "+str(written)+" "+str(switches.call()))
 for file in [store.path(String(written.get("slot",""))),store.path(String(written.get("slot","")))+".bak",store.directory]: DirAccess.remove_absolute(ProjectSettings.globalize_path(file))
 # Back on home the picked character still previews: picking the original character repaints the
 # home page under the original table.
 ui._return_home();await t.frames(4)
 pick=ui.find_child("CharacterSelect",true,false)
 t.check(pick!=null and switches.call()==4,"PALETTE returning home from the witch save keeps the witch pick")
 if pick==null: return
 pick.select(0);pick.item_selected.emit(0);await t.frames()
 title=ui.find_child("HomeTitle",true,false)
 t.check(switches.call()==5 and ui.applied_palette=="original" and reads.call(&"original") and title!=null and title.get_theme_color("font_color")==Palette.palette(&"original")[&"accent.primary"],"PALETTE picking the original character on home previews the original table: "+str(switches.call())+" "+ui.applied_palette)
 theme=ui.theme
 ui.selected_character="witch"
 ui.restart(42);await t.frames(4)
 t.check(ui.applied_palette=="witch" and switches.call()==6 and ui.theme!=theme,"PALETTE a new run with another character switches once and rebuilds the theme: "+str(switches.call()))
 # The categories exist only while the action tree is open; restart folds it, so open it first.
 ui._set_action_menu(true);await t.frames()
 # Called without a redraw: a redraw renders the current view, whose character (witch) is switched
 # back at once. In the product only render() and the home pick call the switch, each with the id
 # render chooses, so a redraw never meets a foreign id.
 theme=ui.theme
 ui._apply_character_palette("nobody",false);await t.frames()
 t.check(ui.applied_palette=="nobody" and switches.call()==7 and ui.theme!=theme and Palette.TOKENS.all(func(k):return Palette.color(k)==Palette.DEFAULT_PALETTE[k]),"PALETTE an unregistered character id switches to the default table and rebuilds the theme: "+ui.applied_palette)
 theme=ui.theme
 var rail=ui.find_child("ActionCategory_self",true,false)
 ui._apply_character_palette("stranger");await t.frames()
 t.check(ui.applied_palette=="stranger" and switches.call()==8 and rail!=null and ui.theme==theme and is_instance_valid(rail) and ui.find_child("ActionCategory_self",true,false)==rail,"PALETTE a switch whose merged table is unchanged rebuilds neither the theme nor the page")
 ui._set_action_menu(false);await t.frames()
 # The fallback ids above left the active table out of step with the view (witch); the first density
 # pass keeps the region table and does not render, so render once to put the view's table back.
 ui.render(ui.view);await t.frames()
 # Colours do not depend on density: desktop and coarse density read the same value for every token.
 var by_density=[]
 for dp in [0.0,BattleMetrics.dp_per_logical(1080,405)]:
  ui.density_override=dp;ui.get_viewport().size_changed.emit();await t.frames()
  by_density.append(Palette.TOKENS.map(func(k):return Palette.color(k)))
 ui.density_override=0.0;ui.get_viewport().size_changed.emit()
 t.check(by_density[0]==by_density[1],"PALETTE desktop and coarse density read the same colour for every token")
 ui.selected_character="original"
 ui.restart(42);await t.frames()

# A character table that differs from the default reaches every colour read after the switch:
# the card face statics, the action icon tint and ink, the impact border rows, and status icon,
# target face and impact filter nodes that were built before the switch, and the nodes that outlive
# a switch (first-turn takeover presenter, battle feed entry, body dock). Tokens are injected into the active table only inside this
# test and the active table is restored before the method returns.
static func palette_override_reaches_built_colours(t) -> void:
 var ui=t.ui;var Palette=preload("res://ui/visual_theme.gd")
 var CardFace=preload("res://ui/card_face.gd");var ActionIcons=preload("res://ui/battle/action_icons.gd")
 ui.restart(42);await t.frames(4)
 # The run renders its character's table; every comparison is against that baseline.
 var baseline=Palette.palette(StringName(ui.applied_palette))
 var status_icon=preload("res://ui/status_icon.gd").new()
 status_icon.status={"icon":"info","tone":"","badge":""}
 ui.add_child(status_icon);await t.frames()
 var action_icon=ActionIcons.new()
 var target_face=preload("res://ui/equipment_target_face.gd").new()
 var assigned_face=preload("res://ui/equipment_target_face.gd").new();assigned_face.accent=Color("0a0b0c")
 var Impact=preload("res://ui/impact_feedback.gd")
 var impact=Impact.new();impact.host=ui;ui.add_child(impact);await t.frames()
 var read=func() -> Dictionary:
  action_icon.dimmed=true
  var dimmed_tint=action_icon.tint()
  action_icon.dimmed=false
  impact.play([{"field":"pressure","before":0.0,"after":10.0}],{"kind":"end"},{"pressure":{"value":6.5,"maximum":130.0}})
  return {&"card.rarity_rare":CardFace.rarity_colors["rare"],&"card.keyword":CardFace.keyword_ink,&"card.mana_cost":CardFace.mana_colors["cost"],&"action_icon.dimmed":dimmed_tint,&"action_icon.ink":action_icon.ink,&"status_icon.ink":status_icon.ink,&"equip_target.accent":target_face.accent,&"feedback.calm":Impact.border_row("calm").color,&"resource.pleasure":impact.filter_bands.color}
 # One hand face's mana badge border (_write_mana) and keyword tag (_write_tags), and the page
 # header dividers (header.configure). A full render rebuilds the hand faces and the header,
 # so every read looks the nodes up again: the face by uid, the badge by its mana kind.
 var parts=func(uid) -> Array:
  var mana=ui.card_buttons[uid].get_node_or_null("CardMana") if ui.card_buttons.has(uid) else null
  var tags=ui.card_buttons[uid].get_node_or_null("CardText/Content/CardKeywords") if ui.card_buttons.has(uid) else null
  if mana==null or tags==null: return []
  var panels=mana.get_children().filter(func(n):return n is PanelContainer)
  var labels=tags.get_children().filter(func(n):return n is Label and n.visible)
  return [] if panels.is_empty() or labels.is_empty() else [panels[0],labels[0]]
 var face_uid=""
 for uid in ui.card_buttons:
  if not parts.call(uid).is_empty(): face_uid=uid;break
 t.check(face_uid!="","PALETTE the opening hand has a built card with a mana badge and a keyword tag: "+str(ui.card_buttons.keys()))
 if face_uid=="":
  status_icon.queue_free();impact.queue_free();action_icon.free();target_face.free();assigned_face.free()
  return
 var badge_kind=String(parts.call(face_uid)[0].get_meta("mana_kind"))
 var badge_token=CardFace.MANA_TOKENS[badge_kind]
 var read_built=func() -> Dictionary:
  var header=ui.find_child("GameHeader",true,false)
  var found=parts.call(face_uid)
  return {"mana_border":found[0].get_theme_stylebox("panel").border_color if not found.is_empty() and String(found[0].get_meta("mana_kind"))==badge_kind else null,"keyword_ink":found[1].get_theme_color("font_color") if not found.is_empty() else null,"divider1":header.get_node("HeaderInfo/Divider1").color,"divider2":header.get_node("HeaderInfo/Divider2").color}
 var built_from=func(table: Dictionary) -> Dictionary:
  return {"mana_border":table[badge_token],"keyword_ink":table[&"card.keyword"],"divider1":table[&"header.divider"],"divider2":table[&"header.divider"]}
 var override={}
 var tokens=read.call().keys()
 for token in [badge_token,&"header.divider"]:
  if not token in tokens: tokens.append(token)
 for index in range(tokens.size()): override[tokens[index]]=Color(0.01*(index+1),0.2,0.3,1.0)
 t.check(read_built.call()==built_from.call(baseline),"PALETTE before the switch the built hand face and header read the character's table: "+str(read_built.call()))
 t.check(override.keys().all(func(k):return override[k]!=baseline[k]),"PALETTE the injected table differs from the character's table on every probed token")
 var saved=Palette._active
 Palette._active=saved.merged(override,true)
 ui.render(ui.view);await t.frames()
 var switched=read.call()
 t.check(switched.keys().all(func(k):return switched[k]==override[k]),"PALETTE after a switch to a different table every built colour reads the new table: "+str(switched))
 t.check(assigned_face.accent==Color("0a0b0c"),"PALETTE an accent assigned by the caller survives the switch: "+str(assigned_face.accent))
 var built=read_built.call()
 t.check(built==built_from.call(override),"PALETTE after a switch the built hand face and header dividers read the new table: "+str(built))
 Palette._active=saved
 ui.render(ui.view);await t.frames()
 var restored=read.call()
 t.check(restored.keys().all(func(k):return restored[k]==baseline[k]),"PALETTE under the character's table every built colour keeps its value: "+str(restored))
 t.check(read_built.call()==built_from.call(baseline),"PALETTE restoring the character's table returns the built hand face and the header to its colours: "+str(read_built.call()))
 # The hand-written token lists of the three long-lived nodes must cover every colour they read,
 # directly or through ui._button, Palette.style_button and the surface helpers. For every token of
 # the default table, inject one distinct colour, refresh the live nodes through their real update
 # points, and compare them with nodes freshly built by the same constructors under that table: a
 # token missing from a list leaves the live node on its old colour. Each injection starts from
 # live nodes repainted under the character's table, so a repaint triggered by the previous token
 # reverting cannot pick up the next token and hide its absence from a list.
 var colours_of=func(top: Node) -> Dictionary:
  var out={}
  var stack=[[top,"."]]
  while not stack.is_empty():
   var item=stack.pop_back();var node=item[0];var path=item[1]
   if node is Control:
    var base=ThemeDB.get_default_theme()
    for name in base.get_color_list(node.get_class()): out[path+":"+name]=node.get_theme_color(name)
    for name in base.get_stylebox_list(node.get_class()):
     var box=node.get_theme_stylebox(name)
     for property in ([] if box==null else box.get_property_list()):
      if property.type==TYPE_COLOR: out[path+":"+name+"."+property.name]=box.get(property.name)
   if node is ColorRect: out[path+":color"]=node.color
   for index in range(node.get_child_count()): stack.append([node.get_child(index),path+"/"+str(index)])
  return out
 var live_presenter=ui.takeover_presenter;var live_feed=ui.battle_feed;var live_body=ui.layout.body
 t.check(is_instance_valid(live_feed) and is_instance_valid(live_body),"PALETTE the battle page has a live battle feed and body dock to probe")
 if not is_instance_valid(live_feed) or not is_instance_valid(live_body):
  status_icon.queue_free();impact.queue_free();action_icon.free();target_face.free();assigned_face.free()
  return
 var fresh_of=func() -> Dictionary:
  var presenter=live_presenter.get_script().new();presenter.host=ui;ui.add_child(presenter)
  var feed=live_feed.get_script().new();feed.ui=ui;ui.add_child(feed)
  var body=live_body.scene_file_path;body=load(body).instantiate();ui.add_child(body);body.configure(ui)
  var out={"first-turn presenter":colours_of.call(presenter),"battle feed entry":colours_of.call(feed.entry),"body dock":colours_of.call(body)}
  for node in [presenter,feed,body]: ui.remove_child(node);node.free()
  return out
 var refresh_live=func() -> Dictionary:
  live_presenter.sync();live_feed.sync(ui.view,ui.show_home or ui.show_route);live_body.configure(ui)
  return {"first-turn presenter":colours_of.call(live_presenter),"battle feed entry":colours_of.call(live_feed.entry),"body dock":colours_of.call(live_body)}
 var fresh_default=fresh_of.call()
 var stale=[];var sensed={}
 for token in Palette.DEFAULT_PALETTE:
  var probe=baseline[token].inverted();probe.a=1.0
  if probe.is_equal_approx(baseline[token]): probe=Color(0.123,0.456,0.789,1.0)
  Palette._active=saved
  refresh_live.call()
  Palette._active=saved.merged({token:probe},true)
  var live=refresh_live.call();var fresh=fresh_of.call()
  for node_name in fresh:
   if fresh[node_name]!=fresh_default[node_name]: sensed[node_name]=true
   for key in fresh[node_name]:
    if live[node_name].get(key)!=fresh[node_name][key]: stale.append(node_name+" misses "+String(token)+" at "+key)
 Palette._active=saved
 var restored_live=refresh_live.call()
 t.check(sensed.size()==3,"PALETTE injecting single tokens changes the freshly built first-turn presenter, battle feed entry and body dock colours: "+str(sensed.keys()))
 t.check(stale.is_empty(),"PALETTE the first-turn presenter, battle feed entry and body dock repaint every token they read after a one-token switch: "+str(stale))
 t.check(restored_live==fresh_default,"PALETTE restoring the default table returns the three long-lived nodes to freshly built default colours")
 ui.render(ui.view);await t.frames()
 status_icon.queue_free();impact.queue_free();action_icon.free();target_face.free();assigned_face.free()
 await t.frames()

# Resident leaf rects of layout v2 at one wall position; containers (portrait_column, top_bar,
# stage, tree_bounds, filter, detail_overlay) only bound their children and join no pair. The "+" stands on
# a corner of the portrait's area.
const V2_LEAVES=["pleasure_pillar","portrait_art","column_foot","body_plus","items","nav","relics","enemy_stage","ribbon","energy","mana_bottle","mana_stock","mana_deposit","mana_withdraw","action_caption","card_band","draw_pile","discard_pile","action_orb","end_turn","surrender","skip_show"]
const V2_CONTROLS=["column_foot","body_plus","items","nav","relics","energy","mana_deposit","mana_withdraw","draw_pile","discard_pile","action_orb","end_turn","surrender","skip_show"]
# Keys of BattleMetrics.regions at commit eb0559b, before the layout v2 keys were added.
const V2_SUPERSEDED=["canvas","hero_stage","hero_status","enemy_stage_left","enemy_stage_width","hand_card_height","side_dock","overlay","hit"]
const V2_NESTED={"pleasure_pillar":"portrait_column","portrait_art":"portrait_column","column_foot":"portrait_column","body_plus":"portrait_art","items":"top_bar","nav":"top_bar","draw_pile":"card_band","discard_pile":"card_band","hero":"stage","hero_status":"stage"}
# The palette-switch survivor (MoonlitGallery) repaints through its rest setter only when a token
# it paints changed. The test writes rest directly with its current value: that is the exact write
# ui/main.gd makes on every in-run render, without a full render rebuilding unrelated nodes.
static func palette_override_repaints_surviving_backdrop(t) -> void:
 var ui=t.ui;var Palette=preload("res://ui/visual_theme.gd")
 ui.restart(42);await t.frames(4)
 var backdrop=ui.find_child("MoonlitGallery",true,false)
 t.check(backdrop!=null,"DISPLAY palette repaint: the run keeps a MoonlitGallery backdrop")
 if backdrop==null: return
 var saved: Dictionary=Palette._active
 var default_colours=backdrop.PAINT_TOKENS.map(func(token):return saved[token])
 var draws=[0]
 var count=func():draws[0]+=1
 backdrop.draw.connect(count)
 var poke=func() -> int:
  await t.frames(2)
  draws[0]=0
  backdrop.rest=backdrop.rest
  await t.frames(2)
  return draws[0]
 t.check(backdrop.painted==default_colours,"DISPLAY palette repaint: the backdrop starts painted with the default colours")
 var shifted=Color("0a0b0c")
 Palette._active=saved.merged({&"dungeon.dust":shifted},true)
 var off_token_draws=await poke.call()
 t.check(off_token_draws==0 and backdrop.painted==default_colours,"DISPLAY palette repaint: a token the backdrop does not paint leaves it unredrawn and unchanged")
 Palette._active=saved.merged({&"dungeon.base":shifted},true)
 var expected=backdrop.PAINT_TOKENS.map(func(token):return Palette._active[token])
 var on_token_draws=await poke.call()
 t.check(on_token_draws>=1 and backdrop.painted==expected and backdrop.painted[0]==shifted,"DISPLAY palette repaint: a changed painted token redraws the backdrop with the new colour")
 var steady_draws=await poke.call()
 t.check(steady_draws==0,"DISPLAY palette repaint: an unchanged table does not redraw the backdrop again")
 Palette._active=saved
 var restored_draws=await poke.call()
 t.check(restored_draws>=1 and backdrop.painted==default_colours,"DISPLAY palette repaint: restoring the table repaints the backdrop with the default colours")
 backdrop.draw.disconnect(count)

# WCAG 2 relative luminance of an opaque colour.
static func relative_luminance(c: Color) -> float:
 var ch=[c.r,c.g,c.b].map(func(v):return v/12.92 if v<=0.04045 else pow((v+0.055)/1.055,2.4))
 return 0.2126*ch[0]+0.7152*ch[1]+0.0722*ch[2]

# WCAG 2 contrast of two opaque colours.
static func contrast_ratio(a: Color, b: Color) -> float:
 var la: float=relative_luminance(a);var lb: float=relative_luminance(b)
 return (maxf(la,lb)+0.05)/(minf(la,lb)+0.05)

# Rendered-pixel reading of a number that stands on a plain plate: the brightest pixel in each digit's advance
# box as a share of text.body's relative luminance. Returns [[character, share], ...].
static func plate_number_digits(image: Image, label: Label, body: Color) -> Array:
 var to_px: Transform2D=label.get_viewport().get_final_transform()*label.get_global_transform_with_canvas()
 var font: Font=label.get_theme_font("font");var size=label.get_theme_font_size("font_size")
 var start=(label.size.x-font.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)/2.0
 var out=[]
 for i in range(label.text.length()):
  if not label.text[i] in "0123456789": continue
  var from: Vector2=to_px*Vector2(start+font.get_string_size(label.text.left(i),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x,0.0)
  var to: Vector2=to_px*Vector2(start+font.get_string_size(label.text.left(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x,label.size.y)
  var brightest=0.0
  for y in range(int(from.y),int(to.y)):
   for x in range(int(from.x),int(to.x)): brightest=maxf(brightest,relative_luminance(image.get_pixel(x,y)))
  out.append([label.text[i],snappedf(brightest/relative_luminance(body),0.001)])
 return out

# Rendered-pixel reading of one bar number over its bar's fill (the fill stylebox colour, drawn from the
# left over value/max of the width; 3 px kept clear of each rounded end). Every digit whose advance box
# lies wholly over the fill is read from the frame inside the fill rect: share = the brightest stroke
# pixel (a pixel lighter than the fill) as a share of text.body's relative luminance, and ringed = along
# every row and column, each stroke run reaches a dark pixel (darker than the fill, contrast >= 3.0
# against it) before any fill pixel. Returns [[character, share, ringed], ...].
static func bar_number_digits(image: Image, label: Label, bar: ProgressBar, body: Color) -> Array:
 var fill: Color=bar.get_theme_stylebox("fill").bg_color
 var fill_l=relative_luminance(fill);var body_l=relative_luminance(body)
 var to_px: Transform2D=label.get_viewport().get_final_transform()*label.get_global_transform_with_canvas()
 var bar_px: Transform2D=bar.get_viewport().get_final_transform()*bar.get_global_transform_with_canvas()
 var ratio=clampf((bar.value-bar.min_value)/maxf(0.001,bar.max_value-bar.min_value),0.0,1.0)
 var fill_a: Vector2=bar_px*Vector2(3.0,0.0);var fill_b: Vector2=bar_px*Vector2(bar.size.x*ratio-3.0,bar.size.y)
 var top=int(ceilf(maxf(fill_a.y,(to_px*Vector2.ZERO).y)));var bottom=int(floorf(minf(fill_b.y,(to_px*Vector2(0.0,label.size.y)).y)))-1
 var left=int(ceilf(fill_a.x));var right=int(floorf(fill_b.x))-1
 top=maxi(top,0);bottom=mini(bottom,image.get_height()-1);left=maxi(left,0);right=mini(right,image.get_width()-1)
 var kind=func(x: int, y: int) -> int:
  var c=image.get_pixel(x,y)
  if absf(c.r-fill.r)<=0.06 and absf(c.g-fill.g)<=0.06 and absf(c.b-fill.b)<=0.06: return 0
  var l=relative_luminance(c)
  if l>fill_l+0.03: return 1
  if l<fill_l and contrast_ratio(c,fill)>=3.0: return 2
  return 3
 # From a stroke pixel, walk one way: a dark pixel or another stroke ends the path cleanly, a fill
 # pixel first means the stroke touches the fill without a dark edge; leaving the fill rect is clean.
 var walk=func(x: int, y: int, dx: int, dy: int) -> bool:
  x+=dx;y+=dy
  while x>=left and x<=right and y>=top and y<=bottom:
   var k: int=kind.call(x,y)
   if k==2 or k==1: return true
   if k==0: return false
   x+=dx;y+=dy
  return true
 var font: Font=label.get_theme_font("font");var size=label.get_theme_font_size("font_size")
 var text: String=label.text
 var start=floorf((label.size.x-font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x)/2.0)
 var out=[]
 for i in range(text.length()):
  if not text[i] in "0123456789": continue
  var x0=int(ceilf((to_px*Vector2(start+font.get_string_size(text.left(i),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x,0.0)).x))
  var x1=int(floorf((to_px*Vector2(start+font.get_string_size(text.left(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,size).x,0.0)).x))-1
  if x0<left or x1>right or top>bottom: continue
  var brightest=0.0;var ringed=true
  for y in range(top,bottom+1):
   for x in range(x0,x1+1):
    if kind.call(x,y)!=1: continue
    brightest=maxf(brightest,relative_luminance(image.get_pixel(x,y)))
    if x==x0 or kind.call(x-1,y)!=1: ringed=ringed and walk.call(x,y,-1,0)
    if x==x1 or kind.call(x+1,y)!=1: ringed=ringed and walk.call(x,y,1,0)
    if y==top or kind.call(x,y-1)!=1: ringed=ringed and walk.call(x,y,0,-1)
    if y==bottom or kind.call(x,y+1)!=1: ringed=ringed and walk.call(x,y,0,1)
  out.append([text[i],snappedf(brightest/body_l,0.001),ringed])
 return out

# [pair, floor, foreground, background] of one merged table, derived the way the drawing code
# derives them: primary button backgrounds are accent.primary.darkened (ui/visual_theme.gd::
# button_style), the dimmed backdrop is surface.bg under filter.dim, and the picker ring's opaque
# edge, its leader and the focused leader are accent.primary at their alphas (1, LEADER_ALPHA,
# LEADER_ALPHA_FOCUS) over that backdrop, and a bar number (text.body) is read against its outline
# (resource_bar.number_shadow). Text floors 4.5, shape 3.0. Picker frames
# (ui/battle/durability_stroke.gd, restraint_picker.gd::_dress_stack): the name (text.body, a gray
# frame's text.muted on restraint_pick.blocked_frame) and "+n" (restraint_pick.tier_* on its tag
# restraint_pick.count_bg) take the text floor; the durability colours, the edge and the focus ring
# the shape floor on the frame (the edge on the back frame too), and so does a gray frame's edge
# restraint_pick.blocked_edge on its fill, on its back fill restraint_pick.blocked_back and on the
# dimmed backdrop; the back frame against the front frame and the dimmed backdrop, the tag against the
# frame, a gray frame against an open one and a gray back frame against its front take the surface
# floor 1.25. A token missing from the table is reported by name.
# Rings and leaders over the portrait are left out: at LEADER_ALPHA no single colour reaches 3.0 over
# both the dimmed backdrop and the light skin and clothing, so their floor waits for the ruling on an
# outline under the ring.
static func contrast_pairs(table: Dictionary) -> Array:
 var Picker=preload("res://ui/battle/restraint_picker.gd")
 var primary: Color=table[&"accent.primary"]
 var dimmed: Color=table[&"surface.bg"].blend(table[&"filter.dim"])
 var pairs=[]
 for row in [["text.body","surface.bg"],["text.body","surface.panel"],["text.muted","surface.panel"],["text.muted","surface.bg"],["accent.primary","surface.panel"],["accent.primary","surface.bg"],["accent.focus","surface.panel"],["text.body","surface.raised"],["text.body","surface.pressed"],["text.body","surface.hud"],["text.muted","surface.hud"],["text.on_accent","accent.primary"],["button.disabled_text","surface.disabled"],["button.disabled_text","surface.panel"],["state.danger","surface.panel"],["state.danger","surface.bg"],["text.body","surface.input"],["restraint_pick.tier_3","restraint_pick.count_bg"],["restraint_pick.tier_2","restraint_pick.count_bg"],["restraint_pick.tier_1","restraint_pick.count_bg"],["restraint_pick.tier_0","restraint_pick.count_bg"],["text.body","restraint_pick.frame"],["text.body","resource_bar.number_shadow"]]:
  pairs.append([row[0]+"/"+row[1],4.5,table.get(StringName(row[0])),table.get(StringName(row[1]))])
 pairs.append(["text.muted/restraint_pick.blocked_frame",4.5,table[&"text.muted"],table.get(&"restraint_pick.blocked_frame")])
 for amount in [0.15,0.02,0.3]: pairs.append(["text.on_accent/accent.primary.darkened(%s)" % amount,4.5,table[&"text.on_accent"],primary.darkened(amount)])
 for row in [["line.border","surface.bg"],["line.border","surface.panel"],["accent.focus","surface.bg"],["restraint_pick.edge","restraint_pick.frame"],["restraint_pick.edge","restraint_pick.back"],["restraint_pick.durability_low","restraint_pick.frame"],["restraint_pick.durability_mid","restraint_pick.frame"],["restraint_pick.durability_high","restraint_pick.frame"],["accent.focus","restraint_pick.frame"],["restraint_pick.blocked_edge","restraint_pick.blocked_frame"],["restraint_pick.blocked_edge","restraint_pick.blocked_back"]]:
  pairs.append([row[0]+"/"+row[1],3.0,table.get(StringName(row[0])),table.get(StringName(row[1]))])
 for token in ["accent.focus","restraint_pick.edge","restraint_pick.blocked_edge"]: pairs.append([token+"/dimmed backdrop",3.0,table.get(StringName(token)),dimmed])
 for row in [["restraint_pick.back","restraint_pick.frame"],["restraint_pick.count_bg","restraint_pick.frame"],["restraint_pick.frame","restraint_pick.blocked_frame"],["restraint_pick.blocked_back","restraint_pick.blocked_frame"]]:
  pairs.append([row[0]+"/"+row[1],1.25,table.get(StringName(row[0])),table.get(StringName(row[1]))])
 pairs.append(["restraint_pick.back/dimmed backdrop",1.25,table.get(&"restraint_pick.back"),dimmed])
 for row in [["ring edge",1.0],["leader",Picker.LEADER_ALPHA],["focused leader",Picker.LEADER_ALPHA_FOCUS]]:
  pairs.append([String(row[0])+"/dimmed backdrop",3.0,dimmed.blend(Color(primary,float(row[1]))),dimmed])
 return pairs

# The pairs of one merged table under their floor, as "pair ratio<floor".
static func contrast_failures(table: Dictionary) -> Array:
 var out=[]
 for pair in contrast_pairs(table):
  if pair[2]==null or pair[3]==null: out.append("%s missing" % pair[0]);continue
  var ratio=contrast_ratio(pair[2],pair[3])
  if ratio<float(pair[1]): out.append("%s %.2f<%.1f" % [pair[0],ratio,pair[1]])
 return out

# docs/record/proposals/battle-rewrite-v2.md §10.5: both characters' merged tables meet the contrast
# floors, recomputed from ui/visual_theme.gd::PALETTES. Nearest counterexample: the muted text darkened
# step by step on the panel is reported on the first step under 4.5 and not on the step before it.
# Boundary: a token missing from a character's override table reads the default table, and an
# unregistered character reads the default table whole. On the live pages, the numbers of the mana,
# pleasure, capture and enemy-health bars sit over both the fill and the empty track, so each one keeps
# its text.body colour and carries a full outline in resource_bar.number_shadow (the floor above)
# instead of a one-sided shadow.
static func palette_contrast_floors(t) -> void:
 var Palette=preload("res://ui/visual_theme.gd")
 for id in [&"original",&"witch"]:
  var failures=contrast_failures(Palette.palette(id))
  t.check(failures.is_empty(),"PALETTE CONTRAST "+String(id)+" meets every text and shape floor: "+str(failures))
 var table=Palette.palette(&"witch")
 var muted: Color=table[&"text.muted"]
 var last_pass=muted;var first_fail=muted
 for step in range(1,201):
  first_fail=muted.darkened(step*0.005)
  if contrast_ratio(first_fail,table[&"surface.panel"])<4.5: break
  last_pass=first_fail
 var at_floor=contrast_failures(table.merged({&"text.muted":last_pass},true))
 var under=contrast_failures(table.merged({&"text.muted":first_fail},true))
 t.check(contrast_ratio(last_pass,table[&"surface.panel"])>=4.5 and at_floor.is_empty() and under.any(func(f):return String(f).begins_with("text.muted/surface.panel ")),"PALETTE CONTRAST a muted text just under 4.5 on the panel is reported while the step before it is not: "+str(under)+" "+str(at_floor))
 for id in [&"original",&"witch"]:
  var merged=Palette.palette(id);var override: Dictionary=Palette.PALETTES.get(id,{})
  t.check(override.size()<Palette.TOKENS.size() and Palette.TOKENS.all(func(k):return merged[k]==(override[k] if override.has(k) else Palette.DEFAULT_PALETTE[k])),"PALETTE CONTRAST "+String(id)+" reads its override where written and the default table for every missing token")
 t.check(Palette.palette(&"nobody")==Palette.DEFAULT_PALETTE,"PALETTE CONTRAST an unregistered character reads the default table")
 # Both pages that build bar numbers: the battle page (left column and enemy stage) and the map
 # page (resource frame), with pleasure above 0 and a capture bind so every bar is built.
 var ui=t.ui
 for id in ["original","witch"]:
  ui.selected_character=id;ui.restart(42);await t.frames(4)
  var enemy=ui.game.state.enemies[0]
  ui.game.state.pressure=40
  ui.game.state.guard_bind={"progress":50.0,"sources":{"guard":{"enemy":enemy.id,"energy":0}}}
  var outline: Color=Palette.color(&"resource_bar.number_shadow");var body: Color=Palette.color(&"text.body")
  var rows=[]
  var collect=func(names: Array) -> void:
   for name in names:
    var label=ui.find_child(name,true,false)
    rows.append([name,label!=null and label.get_theme_constant("outline_size")>0 and label.get_theme_color("font_outline_color")==outline and label.get_theme_color("font_color")==body and not label.has_theme_color_override("font_shadow_color")])
  ui.show_route=false;ui.render();await t.frames(4)
  collect.call(["HeroManaValue","HeroOverloadValue","HeroGuardBindValue","EnemyHpValue_"+String(enemy.id)])
  ui.show_route=true;ui.render();await t.frames(4)
  collect.call(["MainManaValue","MainOverloadValue","MainGuardBindValue"])
  ui.show_route=false
  t.check(rows.size()==7 and rows.all(func(row):return row[1]),"PALETTE CONTRAST palette_contrast_floors "+id+": the mana, pleasure, capture and enemy-health bar numbers keep text.body and carry a full resource_bar.number_shadow outline, no shadow: "+str(rows))
 # Rendered pixels (bar_number_digits) at 1280x720 and 1920x1080 for both characters: mana, the capture
 # bind and the first enemy's health at 55% (the other enemies full), so the leading digits
 # of every kind sit over its fill and the rest straddle its edge. Each digit over a fill reaches 0.9
 # of text.body's luminance at its brightest stroke pixel (a thin stroke blended into its outline reads
 # grey) and keeps a full dark edge against the fill. The numbers of the pleasure pillar stand on a plate
 # of their own, away from its liquid: there the brightness of each digit alone counts.
 var old_size=t.root.size
 for size in [Vector2i(1280,720),Vector2i(1920,1080)]:
  t.root.size=size;ui.get_viewport().size_changed.emit();await t.frames(8)
  for id in ["original","witch"]:
   ui.selected_character=id;ui.restart(42);await t.frames(4)
   var g=ui.game;var enemy=g.state.enemies[0]
   g.state.mana=floorf(float(g.state.mana_max)*0.55)
   enemy.hp=ceilf(float(enemy.max_hp)*0.55)
   g.state.pressure=floori(float(ui.view.pressure.maximum)*0.55)
   g.state.guard_bind={"progress":55.0,"sources":{"guard":{"enemy":enemy.id,"energy":0}}}
   ui.show_route=false;ui.render();await t.frames(8)
   await t.move_mouse(Vector2(4,4));await t.frames(8)
   var image=t.root.get_texture().get_image()
   var body: Color=Palette.color(&"text.body")
   var pairs=[["HeroMana","HeroManaValue"],["HeroGuardBind","HeroGuardBindValue"]]
   for shown in ui.view.enemies: pairs.append(["EnemyHp_"+String(shown.id),"EnemyHpValue_"+String(shown.id)])
   var faults=[]
   for pair in pairs:
    var bar=ui.find_child(pair[0],true,false);var label=ui.find_child(pair[1],true,false)
    var digits: Array=bar_number_digits(image,label,bar,body) if bar is ProgressBar and label is Label else []
    if digits.is_empty() or not digits.all(func(d):return d[1]>=0.9 and d[2]): faults.append([pair[1],digits])
   for name in ["HeroOverloadValue","HeroOverloadMaximum"]:
    var digits: Array=plate_number_digits(image,ui.find_child(name,true,false),body)
    if digits.is_empty() or not digits.all(func(d):return d[1]>=0.9): faults.append([name,digits])
   t.check(ui.applied_palette==id and faults.is_empty(),"PALETTE CONTRAST palette_contrast_floors "+id+" "+str(size)+": every digit over a bar fill reaches 0.9 of text.body at its brightest stroke and keeps a full dark edge (>= 3.0 against the fill), and every digit of the pleasure pillar's plate is as bright: "+str(faults))
 t.root.size=old_size;ui.get_viewport().size_changed.emit();await t.frames(8)
 ui.selected_character="original";ui.restart(42);await t.frames()

# Mana displays read resource.mana under both character tables, never the focus colour: the
# meter under the hero (HeroMana) and the liquid of the bottle (ManaFlask) on the battle page, and the
# resource-frame meter and its caption (MainMana, MainManaCaption) on a page without the battle
# scene. Nearest counterexample: under a distinct injected resource.mana all four repaint to it after
# a full render, while a distinct injected accent.focus reaches none of them. Shop prices that quote a
# mana amount (ui/shop_screen.gd) read resource.mana too when payable: the card, tool and relic prices,
# the remove-service note and its per-card price; nearest counterexamples on the same offers: a
# sold-out tool and a sold-out card keep text.muted and, with no mana left, an unpayable relic and an
# unpayable card keep state.danger (cards and other offers share one price colour rule).
static func mana_reads_resource_colour(t) -> void:
 var ui=t.ui;var Palette=preload("res://ui/visual_theme.gd");var Queries=preload("res://ui/target_queries.gd")
 # The price colour of one stock offer: the card's ShopPrice<index>; a tool or relic price is the
 # ShopGoodsPrice label on its slot's price tag (ui/shop_screen.gd::_offer).
 var price_of=func(offer: Dictionary) -> Color:
  var label=null
  if offer.kind=="card": label=ui.find_child("ShopPrice%d" % offer.index,true,false)
  else:
   var button=ui.find_child("ShopOffer%d" % offer.index,true,false)
   if button!=null: label=button.find_child("ShopGoodsPrice",true,false)
  return label.get_theme_color("font_color") if label!=null else Color(0,0,0,0)
 var shop_prices=func() -> Array:
  var g=ui.game
  g.state.room=g.state.rooms.filter(func(room):return room.kind=="shop")[0].id
  g.Services.start(g);ui.shop_payment="self"
  g.state.mana=500.0;g.state.flask_mana=500.0;ui.render();await t.frames(4)
  var stock: Array=ui.view.shop.stock
  var tool=stock.filter(func(o):return o.kind=="tool")[0]
  var cards=stock.filter(func(o):return o.kind=="card")
  var relic=stock.filter(func(o):return o.kind=="relic" and o.get("required_payment","")=="")[0]
  var payable={"card":price_of.call(cards[0]),"tool":price_of.call(tool),"relic":price_of.call(relic)}
  ui.shop_service_mode="remove";ui._open_drawer("show_shop_service");await t.frames(4)
  var drawer=ui.find_child("InformationDrawer",true,false)
  var notes=drawer.get_child(0).get_children().filter(func(n):return n is Label and n.name!="ShopServicePaymentNotice") if drawer!=null else []
  payable["remove note"]=notes[0].get_theme_color("font_color") if notes.size()==1 else Color(0,0,0,0)
  var removal=Queries.select(ui.view,"service_remove")
  var face=ui.candidate_buttons.get(removal[0].key) if not removal.is_empty() else null
  var labels=face.get_parent().get_children().filter(func(n):return n is Label) if is_instance_valid(face) else []
  payable["remove price"]=labels[0].get_theme_color("font_color") if not labels.is_empty() else Color(0,0,0,0)
  ui._close_drawers();ui._refresh_drawers();await t.frames()
  g.room_data(g.state.room).stock[tool.index].taken=true
  g.room_data(g.state.room).stock[cards[0].index].taken=true
  g.state.mana=0.0;g.state.flask_mana=0.0;ui.render();await t.frames(4)
  var after=func(offer: Dictionary) -> Color: return price_of.call(ui.view.shop.stock.filter(func(o):return o.index==offer.index)[0])
  return [payable,after.call(tool),after.call(relic),after.call(cards[0]),after.call(cards[1]) if cards.size()>1 else Color(0,0,0,0)]
 var shown=func() -> Dictionary:
  var out={}
  for id in ["HeroMana","MainMana"]:
   var bar=ui.find_child(id,true,false)
   if bar!=null: out[id]=bar.get_theme_stylebox("fill").bg_color
  var caption=ui.find_child("MainManaCaption",true,false)
  if caption!=null: out["MainManaCaption"]=caption.get_theme_color("font_color")
  var bottle=ui.find_child("ManaFlask",true,false)
  if bottle!=null and bottle.has_method("layers"): out["ManaFlask"]=Palette.color(bottle.layers()[0].token)
  return out
 var both_pages=func() -> Dictionary:
  ui.show_route=false;ui.render(ui.view);await t.frames(4)
  var out: Dictionary=shown.call()
  ui.show_route=true;ui.render(ui.view);await t.frames(4)
  out.merge(shown.call(),false)
  ui.show_route=false;ui.render(ui.view);await t.frames(4)
  return out
 for id in ["original","witch"]:
  ui.selected_character=id;ui.restart(42);await t.frames(4)
  var colours: Dictionary=await both_pages.call()
  var mana=Palette.color(&"resource.mana");var focus=Palette.color(&"accent.focus")
  t.check(ui.applied_palette==id and colours.size()==4 and colours.values().all(func(c):return c==mana) and mana!=focus,"MANA COLOUR "+id+": the mana meters, caption and bottle read resource.mana, not accent.focus: "+str(colours))
  var shop: Array=await shop_prices.call()
  t.check(shop[0].size()==5 and shop[0].values().all(func(c):return c==mana) and shop[1]==Palette.color(&"text.muted") and shop[2]==Palette.color(&"state.danger") and shop[3]==Palette.color(&"text.muted") and shop[4]==Palette.color(&"state.danger"),"MANA COLOUR mana_reads_resource_colour "+id+": payable card, tool and relic prices and the remove-service note and price read resource.mana; a sold-out tool and card read text.muted and an unpayable relic and card state.danger: "+str(shop))
  ui.selected_character=id;ui.restart(42);await t.frames(4)
 var saved: Dictionary=Palette._active
 var probe=Color(0.11,0.22,0.33,1.0)
 Palette._active=saved.merged({&"resource.mana":probe},true)
 var followed: Dictionary=await both_pages.call()
 Palette._active=saved.merged({&"accent.focus":probe},true)
 var ignored: Dictionary=await both_pages.call()
 Palette._active=saved
 ui.render(ui.view);await t.frames(4)
 t.check(followed.size()==4 and followed.values().all(func(c):return c==probe) and ignored.size()==4 and ignored.values().all(func(c):return c!=probe),"MANA COLOUR an injected resource.mana reaches all four mana displays and an injected accent.focus reaches none: "+str(followed)+" "+str(ignored))
 ui.selected_character="original";ui.restart(42);await t.frames()

static func battle_metrics_v2_conflicts(regions: Dictionary, distance: int, has_wall: bool) -> Array:
 var out=[]
 var rects={}
 for key in V2_LEAVES:
  if not regions.get(key) is Rect2: out.append("missing "+key);continue
  rects[key]=regions[key]
 if not out.is_empty(): return out
 rects["hero"]=BattleMetrics.hero_rect(regions,distance,has_wall)
 rects["hero_status"]=BattleMetrics.hero_status_rect(regions,distance,has_wall)
 var canvas=Rect2(0,0,1600,900)
 var keys=rects.keys()
 for i in range(keys.size()):
  var a: Rect2=rects[keys[i]]
  if not canvas.encloses(a): out.append(keys[i]+" outside canvas "+str(a))
  for j in range(i+1,keys.size()):
   if V2_NESTED.get(keys[i])==keys[j] or V2_NESTED.get(keys[j])==keys[i]: continue
   if a.intersects(rects[keys[j]]): out.append(keys[i]+" x "+keys[j]+" d="+str(distance)+" wall="+str(has_wall))
 for child in V2_NESTED:
  if not Rect2(regions.get(V2_NESTED[child],Rect2())).encloses(rects[child]): out.append(child+" outside "+V2_NESTED[child])
 for key in V2_CONTROLS:
  var size: Vector2=rects[key].size
  if size.x<float(regions.hit) or size.y<float(regions.hit): out.append(key+" below hit "+str(size))
 return out

static func battle_metrics_hand_misplaced(ui) -> Array:
 var out=[]
 var count=ui.view.hand.size()
 for index in range(count):
  var button=ui.card_buttons.get(String(ui.view.hand[index].uid))
  if not is_instance_valid(button) or not button.home.is_equal_approx(present_hand_slot(index,count)) or not button.size.is_equal_approx(preload("res://ui/card_face.gd").dimensions(252)): out.append(String(ui.view.hand[index].uid)+("" if not is_instance_valid(button) else "@"+str(button.home)+"/"+str(present_hand_slot(index,count))+" size="+str(button.size)+" n="+str(count)))
 return out

static func present_hand_seat(ui, uid: String) -> int:
 for index in range(ui.view.hand.size()):
  if String(ui.view.hand[index].uid)==uid: return index
 return -1

static func present_hand_given(ui, type: String, free: bool) -> Dictionary:
 var card=preload("res://tests/curse_cases.gd").give(ui.game,type)
 ui.card_faces[card.uid]=free
 ui.view=ui.game.get_view()
 ui.present(["hand"])
 return card

static func present_hand_incremental(t) -> void:
 var ui=t.ui
 var face_script=preload("res://ui/card_face.gd")
 var Cards=preload("res://tests/curse_cases.gd")
 var Click=preload("res://tests/curse_ui_cases.gd")
 # ---------- P1 值变只改值 ----------
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 t.check(String(ui.view.phase)=="battle" and ui.view.hand.size()>=3 and not bool(ui.view.pressure.overloaded),"DISPLAY hand refresh fixture is a battle page with a non-overloaded hand")
 var uid=String(ui.view.hand[0].uid)
 if bool(ui.card_faces.get(uid,false)): await t.flip(uid)
 await t.move_mouse(Vector2(1100,90));await t.frames(30)
 var reads=ui.game.view_reads
 var before=ui.game.export_snapshot()
 var faces_before=ui.card_faces.keys();faces_before.sort()
 var base=present_hand_row(ui.card_buttons[uid])
 var face="free" if bool(ui.card_faces.get(uid,false)) else "bound"
 var availability=ui.view.hand[0].availability[face]
 availability.text="probe-hand"
 ui.present(["hand"]);await t.frames()
 var after_key=present_hand_row(ui.card_buttons[uid])
 var faces_after=ui.card_faces.keys();faces_after.sort()
 t.check(after_key.id==base.id,"DISPLAY hand refresh value change keeps the card instance")
 t.check(after_key.nodes==base.nodes,"DISPLAY hand refresh value change keeps the card subtree with zero create and zero destroy: "+str(present_hand_lost(after_key.nodes,base.nodes)))
 t.check(after_key.children==base.children,"DISPLAY hand refresh value change keeps all direct children")
 t.check(ui.card_buttons[uid].home==base.position and ui.card_buttons[uid].position==base.position and is_equal_approx(ui.card_buttons[uid].rotation,ui.card_buttons[uid].resting_angle),"DISPLAY hand refresh value change writes no position and keeps the resting angle: "+str(ui.card_buttons[uid].position)+" vs "+str(base.position))
 t.check(String(ui.card_buttons[uid].find_child("CardAvailability",true,false).text).contains("probe-hand") and t.visible_text(ui.card_buttons[uid]).contains("probe-hand"),"DISPLAY hand refresh value change rewrites only its values")
 t.check(ui.card_buttons.size()==ui.view.hand.size() and ui.game.view_reads==reads and faces_after==faces_before,"DISPLAY hand refresh value change keeps one button per uid without reprojecting")
 t.check(ui.game.export_snapshot()==before and ui.card_buttons[uid].drag_payload.version==ui.view.version,"DISPLAY hand refresh value change does not change gameplay state")
 ui.selected_card=uid
 ui.present(["hand"]);await t.frames()
 t.check(ui.card_buttons[uid].chosen and ui.card_buttons[uid].get_node("CardText").scroll_vertical==0,"DISPLAY hand refresh marks the selected card without rebuilding it")
 ui.selected_card=""
 ui.present(["hand"]);await t.frames()
 t.check(not ui.card_buttons[uid].chosen and present_hand_row(ui.card_buttons[uid]).id==base.id,"DISPLAY hand refresh clears the selection mark when the submit drops it")
 # ---------- P2 翻面不重建（含翻回零增删、切片至多构造一次） ----------
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 var flip_uid=""
 # The zero create/destroy claim covers a round trip whose starting face carries no conditional
 # content label the other face lacks (a one-sided label would be destroyed on the way out and
 # rebuilt as a new instance on the way back). Pick such a card when one exists, so the judgement
 # is explicit instead of fixture luck; the excluded round trip is pinned by P4 below.
 for card in ui.view.hand:
  if bool(card.single_face): continue
  var bound_shape=[card.face_mana.bound.size(),card.face_keywords.bound.size(),card.face_requirements.bound.size()]
  var free_shape=[card.face_mana.free.size(),card.face_keywords.free.size(),card.face_requirements.free.size()]
  var card_start_free=bool(ui.card_faces.get(String(card.uid),false))
  if bound_shape!=free_shape and (present_hand_usable(card,card_start_free) or not present_hand_usable(card,not card_start_free)): flip_uid=String(card.uid);break
 if flip_uid=="":
  for card in ui.view.hand:
   if bool(card.single_face): continue
   var card_start_free=bool(ui.card_faces.get(String(card.uid),false))
   if present_hand_usable(card,card_start_free) or not present_hand_usable(card,not card_start_free): flip_uid=String(card.uid);break
 if flip_uid=="":
  for card in ui.view.hand:
   if not bool(card.single_face): flip_uid=String(card.uid);break
 t.check(flip_uid!="","DISPLAY hand refresh flip fixture has a non-single-face hand card")
 var flip_row=null
 for card in ui.view.hand:
  if String(card.uid)==flip_uid: flip_row=card
 var flip_start_free=bool(ui.card_faces.get(flip_uid,false))
 var flip_coverage_ok=flip_row!=null and (present_hand_usable(flip_row,flip_start_free) or not present_hand_usable(flip_row,not flip_start_free))
 t.check(flip_coverage_ok,"DISPLAY hand refresh flip fixture starts without a one-sided content label (the zero create/destroy claim holds only for that round trip)")
 var reads_flip=ui.game.view_reads
 var snapshot_flip=ui.game.export_snapshot()
 var flip_base=present_hand_row(ui.card_buttons[flip_uid])
 var flip_face=bool(ui.card_faces.get(flip_uid,false))
 await t.flip(flip_uid)
 var cached=ui._hand_cards[flip_uid].sides.duplicate()
 var flip_type=""
 for card in ui.view.hand:
  if String(card.uid)==flip_uid: flip_type=String(card.type)
 t.check(ui.card_buttons[flip_uid].get_instance_id()==flip_base.id and ui.card_buttons[flip_uid].free_face!=flip_face,"DISPLAY hand refresh flip keeps the card instance and switches the face")
 t.check(present_hand_children(ui.card_buttons[flip_uid])==flip_base.children,"DISPLAY hand refresh flip keeps all direct children")
 t.check(t.visible_text(ui.card_buttons[flip_uid]).contains(ui.game.Cards.face_text(ui.game,flip_type,not flip_face,flip_uid)),"DISPLAY hand refresh flip shows the current face copy")
 t.check(cached.has("bound") and cached.has("free"),"DISPLAY hand refresh flip caches one slice per face")
 await t.flip(flip_uid)
 var flip_back=present_hand_row(ui.card_buttons[flip_uid])
 t.check(flip_back.id==flip_base.id and flip_back.nodes==flip_base.nodes and flip_back.styles==flip_base.styles,"DISPLAY hand refresh flip back restores the same subtree and styles with zero create and zero destroy: "+str(present_hand_lost(flip_back.nodes,flip_base.nodes)))
 t.check(is_same(cached.bound,ui._hand_cards[flip_uid].sides.bound) and is_same(cached.free,ui._hand_cards[flip_uid].sides.free),"DISPLAY hand refresh flip back reuses the cached face slices (at most one build per card and side)")
 t.check(ui.game.view_reads==reads_flip and ui.game.export_snapshot()==snapshot_flip,"DISPLAY hand refresh flip does not reproject or change gameplay state")
 # 两面同 kind 的魔力条目：只改文本，徽章节点与 `panel` 样式资源实例 id 不变。
 var steady=present_hand_given(ui,"sensitive",false)
 await t.frames()
 var steady_before=present_hand_row(ui.card_buttons[steady.uid])
 if not bool(ui.card_faces.get(steady.uid,false)): await t.flip(steady.uid)
 var swap_before=present_hand_row(ui.card_buttons[steady.uid])
 await t.flip(steady.uid)
 var swap_after=present_hand_row(ui.card_buttons[steady.uid])
 t.check(swap_after.id==swap_before.id and swap_after.styles==swap_before.styles,"DISPLAY hand refresh flip keeps unchanged mana badges and their panel styles: "+str(swap_before.styles)+" vs "+str(swap_after.styles))
 t.check(not steady_before.nodes.is_empty() and swap_after != {} and swap_after.id==swap_before.id,"DISPLAY hand refresh keeps the given card instance across both faces")
 # ---------- P3 顺序变仅重排（幂等） ----------
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 var order_before=ui.card_buttons.keys()
 var rows_before=present_hand_rows(ui)
 var ids_before={}
 for key in rows_before: ids_before[key]=rows_before[key].id
 ui.view.hand.reverse()
 ui.present(["hand"]);await t.frames()
 var rows_after=present_hand_rows(ui)
 var instable=true
 for key in rows_after: instable=instable and rows_after[key].id==ids_before[key]
 var seat_ok=true
 for index in range(ui.view.hand.size()):
  var seat_uid=String(ui.view.hand[index].uid)
  seat_ok=seat_ok and rows_after[seat_uid].position==present_hand_slot(index,ui.view.hand.size())
 t.check(instable,"DISPLAY hand refresh reorder keeps every surviving card instance")
 t.check(seat_ok,"DISPLAY hand refresh reorder swaps cards into the new row slots")
 var created_reorder=0
 for key in rows_after: created_reorder+=present_hand_lost(rows_after[key].nodes,rows_before[key].nodes).size()
 t.check(created_reorder==0,"DISPLAY hand refresh reorder creates no node")
 var settled=present_hand_rows(ui)
 ui.present(["hand"]);await t.frames()
 var rows_again=present_hand_rows(ui)
 t.check(rows_again==settled,"DISPLAY hand refresh second present writes nothing (positions, instances and subtrees unchanged)")
 t.check(order_before.size()==ui.card_buttons.size(),"DISPLAY hand refresh reorder keeps the row size")
 # ---------- P4 content delta across the empty boundary: only that content label may be rebuilt ----------
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 var delta_uid=""
 for card in ui.view.hand:
  if not bool(card.single_face): delta_uid=String(card.uid);break
 if delta_uid=="": delta_uid=String(ui.view.hand[0].uid)
 var delta_row=null
 for card in ui.view.hand:
  if String(card.uid)==delta_uid: delta_row=card
 var delta_face="free" if bool(ui.card_faces.get(delta_uid,false)) else "bound"
 var delta_button=ui.card_buttons[delta_uid]
 # Normalise to the usable state first: the starting line, if the fixture had one, is a delta of
 # its own and must not leak into the baseline below.
 delta_row.availability[delta_face].usable=true
 delta_row.availability[delta_face].text=""
 delta_row.availability[delta_face].dim=false
 ui.present(["hand"]);await t.frames()
 t.check(delta_button.find_child("CardAvailability",true,false)==null,"DISPLAY hand refresh content-delta fixture starts with no availability line")
 var delta_base=present_hand_row(delta_button)
 delta_row.availability[delta_face].usable=false
 delta_row.availability[delta_face].text="（内容差额探针）"
 delta_row.availability[delta_face].dim=true
 ui.present(["hand"]);await t.frames()
 var line_first=delta_button.find_child("CardAvailability",true,false)
 t.check(line_first!=null and String(line_first.text)=="（内容差额探针）","DISPLAY hand refresh mounts the availability line when the face becomes unusable")
 var with_line=present_hand_row(delta_button)
 var mounted_delta=present_hand_delta(delta_base.nodes,with_line.nodes,["CardAvailability"])
 t.check(mounted_delta.lost.is_empty() and mounted_delta.gained.is_empty() and with_line.id==delta_base.id and with_line.children==delta_base.children and with_line.position==delta_base.position,"DISPLAY hand refresh an appearing availability adds only that content label: "+str(mounted_delta))
 # Same occupancy, new value: zero create and zero destroy.
 delta_row.availability[delta_face].text="（内容差额探针二）"
 ui.present(["hand"]);await t.frames()
 t.check(present_hand_row(delta_button).nodes==with_line.nodes and String(delta_button.find_child("CardAvailability",true,false).text)=="（内容差额探针二）","DISPLAY hand refresh rewrites the line in place while it stays mounted")
 delta_row.availability[delta_face].usable=true
 delta_row.availability[delta_face].text=""
 delta_row.availability[delta_face].dim=false
 ui.present(["hand"]);await t.frames()
 var cleared=present_hand_row(delta_button)
 var cleared_delta=present_hand_delta(with_line.nodes,cleared.nodes,["CardAvailability"])
 t.check(delta_button.find_child("CardAvailability",true,false)==null and (not is_instance_valid(line_first) or line_first.is_queued_for_deletion()),"DISPLAY hand refresh clearing the availability drops that instance")
 t.check(cleared_delta.lost.is_empty() and cleared_delta.gained.is_empty() and cleared.id==delta_base.id and cleared.children==delta_base.children,"DISPLAY hand refresh clearing the availability removes only that content label: "+str(cleared_delta))
 delta_row.availability[delta_face].usable=false
 delta_row.availability[delta_face].text="（内容差额探针三）"
 delta_row.availability[delta_face].dim=true
 ui.present(["hand"]);await t.frames()
 var line_again=delta_button.find_child("CardAvailability",true,false)
 var refilled=present_hand_row(delta_button)
 var refill_delta=present_hand_delta(cleared.nodes,refilled.nodes,["CardAvailability"])
 t.check(line_again!=null and line_again!=line_first and String(line_again.text)=="（内容差额探针三）","DISPLAY hand refresh rebuilds the availability line instead of re-inserting the freed instance")
 t.check(refill_delta.lost.is_empty() and refill_delta.gained.is_empty() and refilled.id==delta_base.id and refilled.children==delta_base.children,"DISPLAY hand refresh refilling the availability adds only that content label: "+str(refill_delta))
 # Across faces: one face unusable and the other usable, so the round trip crosses the boundary.
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 var cross_uid=""
 for card in ui.view.hand:
  if not bool(card.single_face): cross_uid=String(card.uid);break
 t.check(cross_uid!="","DISPLAY hand refresh cross-face fixture has a non-single-face hand card")
 var cross_face="free" if bool(ui.card_faces.get(cross_uid,false)) else "bound"
 var cross_other="bound" if cross_face=="free" else "free"
 var cross_row=null
 for card in ui.view.hand:
  if String(card.uid)==cross_uid: cross_row=card
 cross_row.availability[cross_face]["usable"]=false
 cross_row.availability[cross_face]["dim"]=true
 cross_row.availability[cross_face]["text"]="（跨面探针）"
 cross_row.availability[cross_other]["usable"]=true
 cross_row.availability[cross_other]["dim"]=false
 cross_row.availability[cross_other]["text"]=""
 ui.present(["hand"]);await t.frames()
 var cross_button=ui.card_buttons[cross_uid]
 var cross_line=cross_button.find_child("CardAvailability",true,false)
 t.check(cross_line!=null and String(cross_line.text)=="（跨面探针）","DISPLAY hand refresh cross-face fixture shows the line on the unusable face")
 var cross_before=present_hand_row(cross_button)
 await t.flip(cross_uid)
 var cross_on_other=present_hand_row(cross_button)
 var other_delta=present_hand_delta(cross_before.nodes,cross_on_other.nodes,["CardAvailability"])
 t.check(cross_button.find_child("CardAvailability",true,false)==null and other_delta.lost.is_empty() and other_delta.gained.is_empty() and cross_on_other.id==cross_before.id and cross_on_other.children==cross_before.children,"DISPLAY hand refresh flipping onto the usable face removes only that content label: "+str(other_delta))
 await t.flip(cross_uid)
 var cross_back_line=cross_button.find_child("CardAvailability",true,false)
 var cross_back=present_hand_row(cross_button)
 var back_delta=present_hand_delta(cross_on_other.nodes,cross_back.nodes,["CardAvailability"])
 t.check(cross_back_line!=null and cross_back_line!=cross_line and String(cross_back_line.text)=="（跨面探针）","DISPLAY hand refresh flipping back rebuilds the line instead of re-inserting it")
 t.check(back_delta.lost.is_empty() and back_delta.gained.is_empty() and cross_back.id==cross_before.id and cross_back.children==cross_before.children,"DISPLAY hand refresh flipping back across unequal occupancy rebuilds only that content label: "+str(back_delta))
 # ---------- E7 draw_serial 变、面不变 ⇒ 零写入 ----------
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 var serial_uid=String(ui.view.hand[0].uid)
 var serial_seat=present_hand_seat(ui,serial_uid)
 var serial_face=bool(ui.card_faces.get(serial_uid,false))
 var serial_row=present_hand_row(ui.card_buttons[serial_uid])
 var serial_key=ui._hand_presentation_key()
 ui.view.hand[serial_seat].draw_serial=int(ui.view.hand[serial_seat].get("draw_serial",0))+1
 ui.present(["hand"]);await t.frames()
 t.check(ui._hand_presentation_key()!=serial_key,"DISPLAY hand refresh moves the row key when only the draw serial changes")
 t.check(bool(ui.card_faces.get(serial_uid,false))==serial_face and present_hand_row(ui.card_buttons[serial_uid])==serial_row,"DISPLAY hand refresh rewrites nothing when only the draw serial changes (the row key moved, the face slice did not)")
 # ---------- E8 抽牌换面 ⇒ 值更新（不重建） ----------
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 var draw_uid=String(ui.view.hand[0].uid)
 var draw_face=bool(ui.card_faces.get(draw_uid,false))
 var draw_base=present_hand_row(ui.card_buttons[draw_uid])
 var draw_key=ui._hand_presentation_key()
 ui.card_draw_serials[draw_uid]=int(ui.card_draw_serials.get(draw_uid,0))-1
 for index in range(ui.view.hand.size()):
  if String(ui.view.hand[index].uid)==draw_uid: ui.view.hand[index].draw_free=not draw_face
 ui.present(["hand"]);await t.frames()
 var draw_after=present_hand_row(ui.card_buttons[draw_uid])
 t.check(bool(ui.card_faces.get(draw_uid,false))!=draw_face and ui.card_buttons[draw_uid].free_face==bool(ui.card_faces.get(draw_uid,false)),"DISPLAY hand refresh applies a new draw face")
 t.check(ui._hand_presentation_key()!=draw_key,"DISPLAY hand refresh moves the row key on a draw face change")
 t.check(draw_after.id==draw_base.id and draw_after.children==draw_base.children,"DISPLAY hand refresh applies a new draw face without rebuilding the card: instance "+str(draw_after.id)+" vs "+str(draw_base.id))
 # ---------- E4 与卡面无关的设置项变：零动作 ----------
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 var quiet_before=present_hand_rows(ui)
 var reads_quiet=ui.game.view_reads
 ui.display_settings.set_frame_limit(0)
 ui.display_settings.set_vsync(false)
 ui.present(["hand"]);await t.frames()
 t.check(present_hand_rows(ui)==quiet_before,"DISPLAY hand refresh ignores unrelated display settings")
 t.check(ui.game.view_reads==reads_quiet,"DISPLAY hand refresh ignores unrelated display settings without reprojecting")
 ui.display_settings.set_frame_limit(60)
 ui.display_settings.set_vsync(true)
 # ---------- E3 语言切换的键覆盖（局部路径） ----------
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 var locale_uid=String(ui.view.hand[0].uid)
 var locale_before=t.visible_text(ui.card_buttons[locale_uid])
 ui.display_settings.set_locale("en_US")
 ui.localization.set_locale("en_US")
 ui.present(["hand"]);await t.frames()
 var locale_en=t.visible_text(ui.card_buttons[locale_uid])
 t.check(locale_en!=locale_before and not locale_en.contains("可用"),"DISPLAY hand refresh key covers the locale on a local path: "+locale_en.substr(0,60))
 ui.display_settings.set_locale("zh_CN")
 ui.localization.set_locale("zh_CN")
 ui.present(["hand"]);await t.frames()
 t.check(t.visible_text(ui.card_buttons[locale_uid])==locale_before,"DISPLAY hand refresh restores the Chinese copy after the local locale round trip")
 # ---------- N5 语言切换（唯一入口的全量路径） ----------
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 var lang_uid=String(ui.view.hand[0].uid)
 var lang_zh=t.visible_text(ui.card_buttons[lang_uid])
 ui._set_language("en_US")
 await t.frames()
 t.check(ui.card_buttons.size()==ui.view.hand.size() and present_hand_live_count(ui,lang_uid)==1,"DISPLAY hand refresh follows a language switch with a complete row")
 t.check(not t.visible_text(ui.card_buttons[lang_uid]).contains("拘束"),"DISPLAY hand refresh follows a language switch without stale card copy")
 ui._set_language("zh_CN")
 await t.frames()
 t.check(t.visible_text(ui.card_buttons[lang_uid])==lang_zh,"DISPLAY hand refresh returns to the Chinese copy through the single entry")
 # ---------- E1 同提交多字段变 ----------
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 var many_uid=String(ui.view.hand[2].uid)
 if bool(ui.card_faces.get(many_uid,false)): await t.flip(many_uid)
 var many_face="free" if bool(ui.card_faces.get(many_uid,false)) else "bound"
 var many_base=present_hand_row(ui.card_buttons[many_uid])
 var many_row=null
 var many_type=""
 for card in ui.view.hand:
  if String(card.uid)==many_uid: many_row=card;many_type=String(card.type)
 var many_sources=[ui.view.card_texts[many_type]]
 if ui.view.card_instances.has(many_uid): many_sources.append(ui.view.card_instances[many_uid])
 many_row.name="多字段探针"
 many_row.cost="7"
 many_row.availability[many_face].text="探针可用性"
 many_row.availability[many_face].usable=false
 var extra_mana=many_sources[0].face_mana[many_face]+[{"kind":"temporary","text":"+3","detail":"探针。"}]
 var extra_keywords=Array(many_sources[0].face_keywords[many_face])+[{"name":"探针词条","detail":"探针。"}]
 var extra_effect=String(many_sources[0].face_effects[many_face])+"附加探针。探针词条。"
 for source in many_sources:
  source.face_mana[many_face]=extra_mana
  source.face_keywords[many_face]=extra_keywords
  source.face_effects[many_face]=extra_effect
  source.face_costs[many_face]="7"
 ui.present(["hand"]);await t.frames()
 var many_after=present_hand_row(ui.card_buttons[many_uid])
 var many=ui.card_buttons[many_uid]
 t.check(many_after.id==many_base.id and many_after.children==many_base.children,"DISPLAY hand refresh applies many field changes in one pass without rebuilding the face")
 t.check(String(many.get_node("CardCost").text)=="7" and String(many.get_node("CardTitle").text).contains("多字段探针"),"DISPLAY hand refresh applies the title and cost in place")
 t.check(many.get_node("CardMana").get_child_count()==extra_mana.size(),"DISPLAY hand refresh keeps one mana badge per entry: "+str(many.get_node("CardMana").get_child_count())+" vs "+str(extra_mana.size()))
 var expected_tags=face_script.separate_keywords(extra_effect,extra_keywords)
 var expected_tag_count=expected_tags.keywords.size()+(1 if bool(many_row.get("retained",false)) and "保留" not in expected_tags.keywords else 0)
 t.check(many.get_node("CardText/Content/CardKeywords").get_child_count()==expected_tag_count,"DISPLAY hand refresh keeps one keyword tag per entry: "+str(many.get_node("CardText/Content/CardKeywords").get_child_count())+" vs "+str(expected_tag_count))
 t.check(t.visible_text(many).contains("附加探针") and t.visible_text(many).contains("探针词条") and t.visible_text(many).contains("探针可用性"),"DISPLAY hand refresh shows every changed field")
 t.check(many.get_node("CardText").get_rect().end.y<=many.size.y and many.get_node("CardTitle").get_rect().end.x<=many.size.x,"DISPLAY hand refresh lays the changed fields out once")
 # ---------- E9 一致性守卫失灵只修一张 ----------
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 var broken_uid=String(ui.view.hand[1].uid)
 if not bool(ui.card_faces.get(broken_uid,false)):
  ui.card_faces[broken_uid]=true
  ui.present(["hand"])
  await t.frames()
 t.check(bool(ui.card_faces.get(broken_uid,false)) and ui.card_buttons[broken_uid].free_face,"DISPLAY hand refresh broken-card fixture starts on the turned face")
 var intact={}
 for key in ui.card_buttons:
  if String(key)!=broken_uid: intact[String(key)]=present_hand_row(ui.card_buttons[key])
 # 选择态下登记的候选键 + 一条指向同一按钮的幽灵行：外部释放后都不得留下悬空条目。
 ui.candidate_buttons["probe|"+broken_uid]=ui.card_buttons[broken_uid]
 ui.card_buttons["card_ghost"]=ui.card_buttons[broken_uid]
 ui.card_buttons[broken_uid].queue_free()
 await t.frames(3)
 var reads_broken=ui.game.view_reads
 ui.present(["hand"]);await t.frames()
 var intact_after=true
 for key in intact: intact_after=intact_after and present_hand_row(ui.card_buttons[key])==intact[key]
 t.check(ui.card_buttons.has(broken_uid) and is_instance_valid(ui.card_buttons[broken_uid]) and present_hand_live_count(ui,broken_uid)==1,"DISPLAY hand refresh repairs only the broken card")
 t.check(ui.card_buttons[broken_uid].free_face and bool(ui.card_faces.get(broken_uid,false)),"DISPLAY hand refresh keeps the turned face across a same-row release and mount")
 t.check(not ui.candidate_buttons.has("probe|"+broken_uid) and ui.candidate_buttons.values().all(func(button):return is_instance_valid(button)),"DISPLAY hand refresh drops the stale candidate entry of a released button")
 t.check(not ui.card_buttons.has("card_ghost"),"DISPLAY hand refresh drops a non-member row without mounting it")
 t.check(intact_after,"DISPLAY hand refresh repair leaves every other card untouched")
 t.check(ui.game.view_reads==reads_broken and ui.card_buttons.size()==ui.view.hand.size(),"DISPLAY hand refresh repair does not reproject")
 # ---------- E5 手牌清空与从空恢复 ----------
 ui.restart(42);ui.game.state.equipment.clear();ui.game._discard_end()
 ui.game.state.wall="normal"
 ui.game.add_fixture("ankle",400,1000)
 var last=Cards.give(ui.game,"strain")
 ui.game.state.hand=[last]
 ui.selected_slot="wrist"
 ui.card_faces[last.uid]=false
 ui.view=ui.game.get_view()
 ui.render();await t.frames()
 t.check(ui.view.hand.size()==1 and ui.card_buttons.has(last.uid),"DISPLAY hand refresh empty fixture starts with exactly one card")
 # A restraint card opens the restraint picker; its one selectable frame plays the last card.
 await Click.click_card(t,last.uid);await t.frames()
 var last_frame=t.restraint_frame("ankle")
 if last_frame!=null: await t.click_control(last_frame)
 await t.frames()
 t.check(ui.view.hand.is_empty() and ui.card_buttons.is_empty() and present_named_live_count(ui,"EmptyHand")==1,"DISPLAY hand refresh mounts the empty row when the last card leaves")
 t.check(not ui.card_faces.has(last.uid) and not ui.card_draw_serials.has(last.uid) and not ui._hand_cards.has(last.uid),"DISPLAY hand refresh drops every per-uid table when the last card leaves")
 t.check(present_named_live_count(ui,"HandCard_*")==0 and ui.find_children("HandCard_*","",true,false).is_empty(),"DISPLAY hand refresh leaves no live hand card when the row is empty")
 var drawn=Cards.give(ui.game,"slip")
 ui.card_faces[drawn.uid]=false
 ui.view=ui.game.get_view()
 ui.present(["hand"]);await t.frames()
 t.check(present_named_live_count(ui,"EmptyHand")==0 and ui.card_buttons.has(drawn.uid) and present_hand_live_count(ui,drawn.uid)==1,"DISPLAY hand refresh unmounts the empty row when a card comes back")
 var restored=present_hand_row(ui.card_buttons[drawn.uid])
 ui.present(["hand"]);await t.frames()
 t.check(present_hand_row(ui.card_buttons[drawn.uid])==restored,"DISPLAY hand refresh empty-to-card transition registers the row key")
 # ---------- E6 满手牌 ----------
 ui.restart(42);await t.frames(8)
 ui.game.state.hand=[]
 for index in range(10): ui.game._gain_card("strain" if index%2==0 else "slip",{},true)
 ui.view=ui.game.get_view()
 ui.render(ui.view);await t.frames()
 var full_before=present_hand_rows(ui)
 t.check(ui.view.hand.size()==10 and ui.card_buttons.size()==10,"DISPLAY hand refresh full-hand fixture holds ten cards")
 var full_uid=String(ui.view.hand[0].uid)
 var full_face="free" if bool(ui.card_faces.get(full_uid,false)) else "bound"
 ui.view.hand[0].availability[full_face].text="满手牌探针"
 ui.present(["hand"]);await t.frames()
 var full_after=present_hand_rows(ui)
 t.check(full_after[full_uid].nodes==full_before[full_uid].nodes,"DISPLAY hand refresh keeps a full hand stable on a value change")
 var full_geometry=true
 for index in range(ui.view.hand.size()):
  full_geometry=full_geometry and full_after[String(ui.view.hand[index].uid)].position==present_hand_slot(index,ui.view.hand.size())
 t.check(full_geometry,"DISPLAY hand refresh keeps the full-hand row geometry")
 var full_positions={}
 for key in full_after: full_positions[key]=full_after[key].position
 ui.game._gain_card("ease",{},true)
 ui.view=ui.game.get_view()
 ui.present(["hand"]);await t.frames()
 var capped=true
 for key in ui.card_buttons: capped=capped and ui.card_buttons[key].position==full_positions.get(String(key),ui.card_buttons[key].position)
 t.check(ui.view.hand.size()==10 and ui.card_buttons.size()==10 and capped,"DISPLAY hand refresh keeps ten cards and their positions when the draw is capped")
 # ---------- N1／E2 出牌与抽牌同提交：只动涉及 uid ----------
 ui.restart(42);ui.game.state.equipment.clear();ui.game._discard_end()
 ui.game.state.wall="normal"
 var ankle=ui.game.add_fixture("ankle",400,1000)
 var playable=Cards.give(ui.game,"strain")
 var play_uid=String(playable.uid)
 ui.selected_slot="wrist"
 ui.card_faces[play_uid]=false
 ui.render();await t.frames()
 t.check(ui.view.hand.any(func(c):return String(c.uid)==play_uid),"DISPLAY hand refresh play fixture holds the chosen card in the current view")
 var survivors={}
 for key in ui.card_buttons:
  if String(key)!=play_uid: survivors[String(key)]=present_hand_row(ui.card_buttons[key])
 var survivors_ids={}
 for key in survivors: survivors_ids[key]=survivors[key].id
 var reads_play=ui.game.view_reads
 var version_play=ui.view.version
 await Click.click_card(t,play_uid);await t.frames()
 var play_frame=t.restraint_frame("ankle",String(ankle.id))
 if play_frame!=null: await t.click_control(play_frame);await t.frames()
 t.check(ui.view.version>version_play,"DISPLAY hand refresh play fixture commits the click: version "+str(version_play)+" -> "+str(ui.view.version))
 t.check(not ui.card_buttons.has(play_uid),"DISPLAY hand refresh removes the played card and only it")
 t.check(not ui.card_faces.has(play_uid) and not ui.card_draw_serials.has(play_uid) and not ui._hand_cards.has(play_uid),"DISPLAY hand refresh drops the played card from every per-uid table")
 var untouched=true
 var reused=0
 for key in survivors:
  var now=ui.card_buttons.get(key)
  if now==null:
   continue
  if present_hand_row(now).id!=survivors_ids[key]: untouched=false
  reused+=present_hand_lost(present_hand_nodes(now),survivors[key].nodes).size()
 t.check(untouched and reused==0,"DISPLAY hand refresh keeps every surviving card instance and creates no node for them: "+str(reused))
 t.check(ui.card_buttons.size()==ui.view.hand.size() and ui.game.view_reads>reads_play,"DISPLAY hand refresh keeps one button per remaining uid after the play")
 t.check(ui._hand_cards.keys().size()==ui.view.hand.size() and ui.card_buttons.keys().all(func(key):return ui._hand_cards.has(String(key))),"DISPLAY hand refresh keeps every per-uid table aligned with the hand")
 # ---------- 过载行态（S8：climax 面板替换整行，随后恢复） ----------
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 ui.view.pressure.overloaded=true
 ui.present(["hand"]);await t.frames()
 t.check(present_named_live_count(ui,"ClimaxNarration")==1 and ui.card_buttons.is_empty() and ui._hand_cards.is_empty(),"DISPLAY hand refresh mounts the climax row when the pressure overloads")
 t.check(ui.find_children("HandCard_*","",true,false).is_empty(),"DISPLAY hand refresh unmounts the card row on the climax row")
 ui.view.pressure.overloaded=false
 ui.present(["hand"]);await t.frames()
 t.check(present_named_live_count(ui,"ClimaxNarration")==0 and ui.card_buttons.size()==ui.view.hand.size(),"DISPLAY hand refresh returns to the card row after the overload ends")
 # ---------- 计数同提交（E2：出牌＋抽牌同一次提交） ----------
 ui.restart(42);ui.game.state.equipment.clear();ui.game._discard_end()
 ui.game.state.wall="normal"
 ui.game.add_fixture("ankle",400,1000)
 var kept_card=Cards.give(ui.game,"kip_up")
 var discarded_card=Cards.give(ui.game,"strain")
 var discarded_uid=String(discarded_card.uid)
 var kept_uid=String(kept_card.uid)
 ui.view=ui.game.get_view()
 ui.render(ui.view);await t.frames()
 t.check(ui.view.hand.any(func(c):return String(c.uid)==kept_uid) and ui.view.hand.any(func(c):return String(c.uid)==discarded_uid),"DISPLAY hand refresh combo fixture holds the retained and the discarded card")
 var combo_before=present_hand_rows(ui)
 var combo_version=ui.view.version
 t.check(await t.click("end",{},false),"DISPLAY hand refresh combo fixture submits the end turn without settling")
 await t.frames(2,false)
 var pending_uid=""
 if is_instance_valid(ui.card_motion):
  for key in ui.card_motion.pending_draws: pending_uid=String(key)
 t.check(pending_uid!="" and ui.card_buttons.has(pending_uid) and not ui.card_buttons[pending_uid].visible,"DISPLAY hand refresh hides the pending draw while it animates: "+pending_uid)
 var pending_id=ui.card_buttons[pending_uid].get_instance_id() if ui.card_buttons.has(pending_uid) else 0
 if ui.card_buttons.has(pending_uid):
  for card in ui.view.hand:
   if String(card.uid)==pending_uid:
    var pending_face="free" if bool(ui.card_faces.get(pending_uid,false)) else "bound"
    card.availability[pending_face].text="pending-probe"
  ui.present(["hand"])
  await t.frames(2,false)
 t.check(ui.card_buttons.has(pending_uid) and ui.card_buttons[pending_uid].get_instance_id()==pending_id and not ui.card_buttons[pending_uid].visible,"DISPLAY hand refresh keeps the pending draw instance across a local refresh")
 await t.frames(20)
 t.check(ui.card_buttons.has(pending_uid) and ui.card_buttons[pending_uid].get_instance_id()==pending_id and ui.card_buttons[pending_uid].visible,"DISPLAY hand refresh shows the pending draw after the animation on the same instance")
 var combo_new=ui.card_buttons.keys().filter(func(key):return not combo_before.has(String(key)))
 var combo_gone=combo_before.keys().filter(func(key):return not ui.card_buttons.has(String(key)))
 var combo_touched=present_hand_rows(ui).keys().filter(func(key):return combo_before.has(String(key)) and present_hand_row(ui.card_buttons[key]).id!=combo_before[key].id)
 t.check(ui.view.version>combo_version and not combo_gone.is_empty() and not combo_new.is_empty(),"DISPLAY hand refresh handles a simultaneous remove and draw: gone="+str(combo_gone)+" new="+str(combo_new))
 t.check(ui.card_buttons.has(kept_uid) and present_hand_row(ui.card_buttons[kept_uid]).id==combo_before[kept_uid].id,"DISPLAY hand refresh keeps the retained card instance across the end turn")
 t.check(combo_touched.is_empty(),"DISPLAY hand refresh rebuilds no surviving card on a remove plus draw commit: "+str(combo_touched))
 t.check(ui._hand_cards.keys().size()==ui.view.hand.size(),"DISPLAY hand refresh keeps the hand cache aligned after a remove plus draw commit")
 # ---------- 悬停详情读当前数据（不是挂载快照） ----------
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 var hover_uid=""
 var hover_seat=-1
 for index in range(ui.view.hand.size()):
  var hover_row=ui.view.hand[index]
  var hover_side="free" if bool(ui.card_faces.get(String(hover_row.uid),false)) else "bound"
  if bool(hover_row.get("cast_faces",{}).get(hover_side,false)):
   hover_uid=String(hover_row.uid);hover_seat=index;break
 t.check(hover_uid!="","DISPLAY hand refresh hover fixture has a spell hand card whose current face casts")
 await t.move_mouse(Vector2(1100,90));await t.frames()
 # 焦点与旧弹层都清掉：否则  的延迟重入会用当前数据补弹层，掩盖闭包路径。
 ui.card_buttons[hover_uid].release_focus()
 ui.get_viewport().gui_release_focus()
 var hover_face="free" if bool(ui.card_faces.get(hover_uid,false)) else "bound"
 var hover_type=String(ui.view.hand[hover_seat].type)
 var hover_texts=ui.view.card_texts[hover_type]
 # 整个 `face_casting`／`casting` 换成新字典：浅拷贝共享同一对象，只改内层字段会让挂载快照一起变，
 # 那样就掩盖了闭包路径（本条的靶子）。
 for source in [hover_texts,ui.view.card_instances.get(hover_uid,{})]:
  if source.has("face_casting"):
   var casting_faces={}
   for face_key in source.face_casting:
    var face_copy=(source.face_casting[face_key] as Dictionary).duplicate()
    if String(face_key)==hover_face: face_copy.percent="0%"
    casting_faces[face_key]=face_copy
   source.face_casting=casting_faces
  if source.has("casting"):
   var profile_copy=(source.casting as Dictionary).duplicate()
   profile_copy.percent="0%"
   source.casting=profile_copy
 ui.present(["hand"]);await t.frames()
 await t.move_mouse(t.card_point(hover_uid));await t.frames()
 t.check(ui.find_child("TermExplanation",true,false)!=null and t.visible_text(ui.term_popup).contains("施法部位：") and t.visible_text(ui.term_popup).contains(" · 0%"),"DISPLAY hand refresh keeps the hover detail on the current casting copy: "+t.visible_text(ui.term_popup).substr(0,80))
 await t.move_mouse(Vector2(1100,90));await t.frames()
 # ---------- E10 源文本判据：手牌行只有一条例程 ----------
 present_hand_source_text(t)
 # ---------- N2 type 变只重建该 uid ----------
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 var swap_uid=String(ui.view.hand[0].uid)
 var keep_uid=String(ui.view.hand[1].uid)
 var keep_row=present_hand_row(ui.card_buttons[keep_uid])
 var swap_id=ui.card_buttons[swap_uid].get_instance_id()
 if not bool(ui.card_faces.get(swap_uid,false)):
  ui.card_faces[swap_uid]=true
  ui.present(["hand"])
  await t.frames()
 ui.view.hand[0].type="concentration"
 ui.view.hand[0].name="凝神"
 ui.view.hand[0].cost="1"
 ui.present(["hand"]);await t.frames()
 t.check(ui.card_buttons.has(swap_uid) and ui.card_buttons[swap_uid].get_instance_id()!=swap_id,"DISPLAY hand refresh rebuilds exactly the card whose type changed")
 t.check(present_hand_row(ui.card_buttons[keep_uid])==keep_row,"DISPLAY hand refresh type change leaves every other card untouched")
 t.check(String(ui.card_buttons[swap_uid].symbol)=="concentration","DISPLAY hand refresh type change shows the new symbol")
 t.check(ui.card_buttons[swap_uid].free_face and bool(ui.card_faces.get(swap_uid,false)),"DISPLAY hand refresh type change keeps the turned face across the rebuild")
 # ---------- N3 行矩变（收窄口径：不重建） ----------
 ui.restart(42);ui.game.state.equipment.clear();ui.game._discard_end()
 ui.game.state.wall="normal"
 var retreat_ankle=ui.game.add_fixture("ankle",400,1000)
 var retreat=Cards.give(ui.game,"strain")
 ui.selected_slot="wrist"
 ui.card_faces[String(retreat.uid)]=false
 ui.render();await t.frames()
 var count_before=ui.view.hand.size()
 var row_before=present_hand_rows(ui)
 await Click.click_card(t,String(retreat.uid));await t.frames()
 var retreat_frame=t.restraint_frame("ankle",String(retreat_ankle.id))
 if retreat_frame!=null: await t.click_control(retreat_frame);await t.frames()
 t.check(ui.view.hand.size()==count_before-1,"DISPLAY hand refresh row geometry fixture removes exactly one card: "+str(count_before)+" -> "+str(ui.view.hand.size()))
 var geometry_ok=true
 var kept=0
 for key in ui.card_buttons:
  var index=present_hand_seat(ui,String(key))
  if index<0: continue
  kept+=1
  geometry_ok=geometry_ok and ui.card_buttons[key].position==present_hand_slot(index,ui.view.hand.size())
  geometry_ok=geometry_ok and ui.card_buttons[key].home==ui.card_buttons[key].position
 t.check(kept==ui.view.hand.size() and geometry_ok,"DISPLAY hand refresh places row geometry in place after a member change")
 var row_after=present_hand_rows(ui)
 var row_rebuilt=[]
 for key in row_after:
  if row_before.has(key) and row_after[key].id!=row_before[key].id: row_rebuilt.append(key)
 t.check(row_rebuilt.is_empty(),"DISPLAY hand refresh does not rebuild surviving cards when the row geometry changes: "+str(row_rebuilt))
 # ---------- N4 卡面画风变：就地换图 ----------
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 var art_card=present_hand_given(ui,"strain",false)
 await t.frames()
 var art_uid=String(art_card.uid)
 var art_row=present_hand_row(ui.card_buttons[art_uid])
 var art_tex=ui.card_buttons[art_uid].get_node("CardIllustration").texture
 ui.display_settings.set_art_style("cards","strain","test")
 ui.present(["hand"]);await t.frames()
 var fallback=ui.card_buttons[art_uid].get_node("CardIllustration").texture
 t.check(ui.card_buttons[art_uid].get_instance_id()==art_row.id and present_hand_nodes(ui.card_buttons[art_uid])==art_row.nodes,"DISPLAY hand refresh swaps card art in place when the display style changes")
 t.check(fallback!=art_tex and fallback==face_script.ILLUSTRATIONS.get("strain"),"DISPLAY hand refresh falls back to the built-in illustration for the test style")
 ui.display_settings.set_art_style("cards","strain","formal")
 ui.present(["hand"]);await t.frames()
 t.check(ui.card_buttons[art_uid].get_node("CardIllustration").texture==art_tex,"DISPLAY hand refresh restores the formal illustration in place")
 # ---------- N5 悬停放大不触发重排 ----------
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 var hover_layout=ui._hand_layout
 var hover_rows={}
 for key in ui.card_buttons: hover_rows[key]=ui.card_buttons[key].get_instance_id()
 var hover_keys=ui.card_buttons.keys()
 for i in range(10):
  await t.move_mouse(t.card_point(String(hover_keys[i%hover_keys.size()])))
  await t.move_mouse(Vector2(1100,90))
 var hover_ids={}
 for key in ui.card_buttons: hover_ids[key]=ui.card_buttons[key].get_instance_id()
 t.check(is_same(ui._hand_layout,hover_layout) and hover_ids==hover_rows,"DISPLAY hand refresh ten hovers never call _hand_place_row and keep every hand card instance")

# docs/spec/release-interface.md「卡面尺寸与图鉴预览」: hand fan slots between the two piles. Positive (5
# cards side by side), boundary (10 cards overlap inside the band of either density, each still showing its
# cost and the start of its title),
# nearest negative (1 card centred at angle 0, 0 cards no slots), and the live hand row is written
# from the same slots by ui/main.gd::_hand_place_row.
static func hand_fan_slots(t) -> void:
 var fan=HandFan
 var table=BattleMetrics.regions(Vector2(1600,900),BattleMetrics.tokens(1.0))
 var band: Rect2=table.hand_transit
 var card=preload("res://ui/card_face.gd").dimensions(table.hand_card_height)
 var five=fan.slots(5,band,card)
 var apart=five.size()==5
 for i in range(4): apart=apart and five[i+1].position.x-five[i].position.x>=card.x
 t.check(apart,"FAN five cards sit side by side without overlap: "+str(five))
 t.check(five[0].rotation<0 and five[1].rotation<0 and is_zero_approx(five[2].rotation) and five[3].rotation>0 and five[4].rotation>0,"FAN five cards tilt left-negative, right-positive, centre 0: "+str(five.map(func(s):return s.rotation)))
 var highest=true
 for i in [0,1,3,4]: highest=highest and five[2].position.y<five[i].position.y
 t.check(highest,"FAN the middle card of five is the highest: "+str(five.map(func(s):return s.position.y)))
 for area in [band,BattleMetrics.regions(Vector2(1600,900),BattleMetrics.tokens(BattleMetrics.dp_per_logical(1080,405))).hand_transit]:
  var ten=fan.slots(10,area,card)
  var inside=ten.size()==10
  var overlapped=true
  var exposed=true
  for i in range(ten.size()):
   inside=inside and area.encloses(Rect2(ten[i].position,card))
   if i<ten.size()-1:
    var step=ten[i+1].position.x-ten[i].position.x
    overlapped=overlapped and step<card.x
    # The cost medallion ends 32 from the left edge and the title starts at 35, one character wide 17
    # (ui/card_face.gd::_layout_header).
    exposed=exposed and step>=52.0
  t.check(inside,"FAN ten cards stay inside the hand band "+str(area)+": "+str(ten.map(func(s):return s.position)))
  t.check(overlapped and exposed,"FAN ten cards overlap yet each shows its cost and the start of its title: "+str(ten.map(func(s):return s.position.x)))
 var one=fan.slots(1,band,card)
 t.check(one.size()==1 and is_equal_approx(one[0].position.x+card.x/2,band.get_center().x) and is_zero_approx(one[0].rotation) and one[0].position.is_finite(),"FAN one card is centred at angle 0 without dividing by zero: "+str(one))
 t.check(fan.slots(0,band,card).is_empty(),"FAN zero cards yield no slots")
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 ui.render(ui.view);await t.frames()
 var order=ui._hand_layout
 var live=fan.slots(order.size(),ui.battle_regions.hand_transit,card)
 var placed=order.size()==ui.view.hand.size() and order.size()>0
 for i in range(order.size()):
  var button=ui.card_buttons.get(String(order[i]))
  placed=placed and is_instance_valid(button) and button.home==live[i].position and is_equal_approx(button.resting_angle,live[i].rotation)
 t.check(placed,"FAN the live battle hand row is placed from hand_fan slots over the cached hand_transit")

# 源文本判据（裁定 9）：手牌行只有一条例程，建卡只有一个构造点。
static func present_hand_source_text(t) -> void:
 var handle=FileAccess.open("res://ui/main.gd",FileAccess.READ)
 var declaration=RegEx.new()
 var slash=String.chr(92)
 declaration.compile("^"+slash+"s*func"+slash+"s+([A-Za-z_][A-Za-z0-9_]*)")
 var bodies={}
 var current=""
 var text="" if handle==null else handle.get_as_text()
 for line in text.split(String.chr(10)):
  var code=String(line).split("#")[0]
  var declared=declaration.search(code)
  if declared!=null:
   current=declared.get_string(1)
   bodies[current]=""
   continue
  if current!="": bodies[current]=String(bodies[current])+code+String.chr(10)
 t.check(bodies.has("render") and String(bodies["render"]).contains("_hand()"),"DISPLAY hand refresh keeps render on the single row routine")
 var face_new=[]
 for name in bodies:
  if String(bodies[name]).contains("CardFace.new()"): face_new.append(name)
 t.check(face_new==["_card"],"DISPLAY hand refresh keeps one card constructor: "+str(face_new))
 var caller=RegEx.new()
 caller.compile("(^|[^A-Za-z0-9_])_card"+slash+"(")
 var callers=[]
 for name in bodies:
  if name=="_card": continue
  if caller.search(String(bodies[name]))!=null: callers.append(name)
 callers.sort()
 t.check(callers==["_display_card","_hand_mount_card"],"DISPLAY hand refresh builds hand cards only through the member step: "+str(callers))

static func submit_full_fallback_uses_source(t) -> void:
 var ui=t.ui
 ui.game_factory=SubmitCountingGame
 ui.restart(42);await t.frames(8)
 var old=ui.view
 var source=old.duplicate(true)
 source.pressure.overloaded=true
 t.check(ui._present_needs_full_render(["hand"],source) and not ui._present_needs_full_render(["hand"],old),"F4 submit_full_fallback_uses_source: nonempty dirty reads overload from source, not the previous View")
 source=old.duplicate(true)
 source.first_turn_control={"locked":true}
 source.speech={"id":"source-test","text":"test"}
 source.npc_speech={}
 ui.suppressed_hero_speech_id=""
 t.check(ui._present_needs_full_render(["speech"],source),"F4 submit_full_fallback_uses_source: a nonempty speech dirty set falls back from source takeover lock")
 var game=ui.game
 var baseline=game.get_view_calls
 game.view_demands.clear()
 var attack=ReadQueries.facts(ui.view,"attack").filter(func(row):return row.valid and row.payload.get("enemy","")!="")
 t.check(not attack.is_empty(),"F4 submit_full_fallback_uses_source: a real attack fixture offers a legal submission")
 if not attack.is_empty():
  var enemy_id=String(attack[0].payload.enemy)
  var detached=ui.layout.enemies[enemy_id]
  ui.layout.enemies.erase(enemy_id)
  var header=ui.find_child("GameHeader",true,false).get_instance_id()
  var outcome=ui.command_router.emit("attack",attack[0],int(ui.view.version))
  await t.frames(3)
  if is_instance_valid(detached): detached.queue_free()
  t.check(outcome.submitted and game.last_result.ok and game.get_view_calls==baseline+2 and game.view_demands.size()==2 and not game.view_demands[0].is_empty() and game.view_demands[1].is_empty(),"F4 submit_full_fallback_uses_source: dirty nonempty scene fallback uses cropped key input then the existing full-group second fetch")
  t.check(ui.find_child("GameHeader",true,false).get_instance_id()!=header and ui.view.display_fact_scope==Cases.e_row_groups(game.command_facts()),"F4 submit_full_fallback_uses_source: the final full render receives the complete group face")
 ui.game_factory=preload("res://tests/game_fixture.gd")
 ui.restart(42);await t.frames(2)

# Actual leaf observations only; policy and independent oracle never generate UI read coverage.
const ReadQueries=preload("res://ui/target_queries.gd")
const EXTERNAL_READ_OWNERS={
 "ui/mana_flask.gd":["resources",["build","_row"]],
 "ui/event_screen.gd":["page",["build","drawer"]],
 "ui/shop_screen.gd":["page",["_ready","_card_offer","_offer","services"]],
 "ui/reward_screen.gd":["page",["build","row","cards","relics","skip_button"]],
 "ui/departure_screen.gd":["page",["build"]],
 "ui/relic_bundle_screen.gd":["page",["build"]],
 "ui/command_routes.gd":["hand",["_card_intent"]],
 # refresh_choices is a leaf both choices share, so its outer entry owns the read: select_card here,
 # select_attack (a page key, a leaf of the action tree) as an interaction in SECTION_BODIES.
 "ui/keyboard_input.gd":["hand",["handle","select_card"]],
}
# Interaction callbacks resolve through architecture_cases.gd::SECTION_BODIES via f_main_owners:
# there is no second ownership table (C-F-2 fix G1: static and runtime owners share one declaration).
# Full-screen only groups are not fed back into the local demand declaration.
const PAGE_READ_GROUPS=["chain","demo_exit","event","flow","hook","item","prison","rest_service","reward","route","service","service_flow","service_refresh","service_release","service_remove"]
static var _read_session={}
static var _read_coverage={}

static func present_demand_recorder_begin(t) -> Dictionary:
 var session={"events":[],"snapshots":{},"conflicts":[],"closed":false,"installed":false,"old":Callable(),"observer":Callable()}
 var observer=func(event: Dictionary): session.events.append(event)
 session.observer=observer
 var previous=ReadQueries.debug_exchange_read_observer(observer)
 session.old=previous
 if previous.is_valid():
  ReadQueries.debug_exchange_read_observer(previous)
  t.check(false,"F3 present_demand_recorder: observer occupation is rejected and the old Callable restored")
  session.observer=Callable()
  return session
 session.installed=true
 _read_session=session
 return session

static func present_demand_recorder_snapshot(session: Dictionary, snapshot: Dictionary) -> void:
 var version=int(snapshot.get("version",-1))
 var isolated=snapshot.duplicate(true)
 if session.snapshots.has(version) and JSON.stringify(session.snapshots[version])!=JSON.stringify(isolated): session.conflicts.append(version)
 else: session.snapshots[version]=isolated

static func _read_owner(event: Dictionary) -> Dictionary:
 var saw_ui=false
 var role="key" if event.stack.any(func(frame):return String(frame.function).ends_with("_presentation_key") or String(frame.function).ends_with("_key_hit") or String(frame.function)=="_hand_card_key") else "rebuild"
 for frame in event.stack:
  var file=String(frame.source).trim_prefix("res://")
  var name=String(frame.function)
  if not file.begins_with("ui/") or file=="ui/target_queries.gd": continue
  saw_ui=true
  if name.ends_with("_presentation_key") or name.ends_with("_key_hit"): role="key"
  if EXTERNAL_READ_OWNERS.has(file):
   var declared=EXTERNAL_READ_OWNERS[file]
   if name in declared[1]: return {"section":declared[0],"domain":"page" if declared[0]=="page" else "local","role":role}
  var owners=Cases.f_main_owners(name,file)
  if owners.size()==1: return {"section":owners[0],"domain":"interaction" if owners[0]=="target_drag" else "page" if owners[0]=="page" else "local","role":role}
  # Shared leaf ownership is decided by its outer section, never by the requested group.
 return {"section":"","domain":"unknown" if saw_ui else "test","role":role}

static func present_demand_recorder_end(t, session: Dictionary) -> void:
 if session.closed: return
 session.closed=true
 if not session.installed: return
 var current=ReadQueries.debug_exchange_read_observer(session.old)
 t.check(current==session.observer,"F3 present_demand_recorder: the installed observer owns its lifetime and restores the exact old Callable before oracle queries")
 session.installed=false
 _read_session={}
 print("F3 OBSERVER RESTORED "+str(current==session.observer))
 t.check(session.conflicts.is_empty(),"F3 present_demand_recorder: each observed View version names one immutable input snapshot: "+str(session.conflicts))
 var full_by_version={}
 var misses=[]
 var unknown=[]
 var unknown_stacks=[]
 var observed=0
 var nonempty=0
 var roles={"key":0,"rebuild":0}
 for event in session.events:
  var owner=_read_owner(event)
  if owner.domain=="test": continue
  observed+=1
  roles[owner.role]=int(roles.get(owner.role,0))+1
  if owner.domain=="unknown": unknown.append(str(event.stack));unknown_stacks.append(event.stack);continue
  var version=int(event.version)
  if not session.snapshots.has(version): misses.append("unknown-version="+str(version)+" phase="+String(event.phase));continue
  if not full_by_version.has(version):
   var snapshot: Dictionary=session.snapshots[version]
   var fresh=preload("res://core/game.gd").new(int(snapshot.get("seed",7)))
   var restored_ok=fresh.restore_snapshot(snapshot).ok
   t.check(restored_ok,"F3 present_demand_recorder: independent oracle restores version="+str(version))
   if not restored_ok:
    misses.append("invalid-oracle-version="+str(version));continue
   var restored=fresh.export_snapshot()
   var diff=snapshot.keys().filter(func(key):return key!="version" and JSON.stringify(snapshot[key])!=JSON.stringify(restored.get(key)))
   var equal=diff.is_empty() and int(restored.version)>version
   t.check(equal,"F3 present_demand_recorder: restored state equals snapshot except declared version advance: "+str(diff))
   if not equal:
    misses.append("unequal-oracle-version="+str(version));continue
   full_by_version[version]=fresh.get_view()
  var full: Dictionary=full_by_version[version]
  var want=[]
  var groups=[]
  if event.op=="group":
   want=ReadQueries.facts(full,String(event.request))
   groups=[String(event.request)]
  else:
   var row=ReadQueries.fact_by_key(full,String(event.request))
   if not row.is_empty():
    want=[row]
    groups=[String(row.get("group",""))]
  if not want.is_empty(): nonempty+=1
  var label="version=%d phase=%s domain=%s section=%s role=%s request=%s" % [version,event.phase,owner.domain,owner.section,owner.role,event.request]
  if JSON.stringify(event.rows)!=JSON.stringify(want): misses.append(label+" got="+str(event.rows.size())+" want="+str(want.size()))
  var domain=String(owner.domain)
  var section=String(owner.section)
  if not _read_coverage.has(domain): _read_coverage[domain]={}
  if not _read_coverage[domain].has(section): _read_coverage[domain][section]={}
  for group in groups:
   _read_coverage[domain][section][group]=int(_read_coverage[domain][section].get(group,0))+1
   var expected=PAGE_READ_GROUPS if domain=="page" else Cases.SECTION_READ_SETS.get(section,[])
   if domain!="interaction" and group not in expected: misses.append(label+" undeclared-group="+group+" stack="+str(event.stack))
 # Report every distinct innermost ui/ frame (file::function) of the unowned reads, their total and the
 # first unowned stack (a shared leaf such as ui/drag_targets.gd::offers is innermost; the caller that
 # should own the read sits further out);
 # the judgement itself is unchanged (any unowned read is red).
 var innermost=[]
 for stack in unknown_stacks:
  var frame=""
  for f in stack:
   var source=String(f.get("source",""))
   # The read leaf itself (ui/target_queries.gd) owns nothing; the first caller frame names the read.
   if source.begins_with("res://ui/") and source!="res://ui/target_queries.gd":
    frame=source.trim_prefix("res://")+"::"+String(f.get("function",""));break
  if not frame in innermost: innermost.append(frame)
 t.check(unknown.is_empty(),"F3 present_demand_recorder / section_read_sets_runtime: every actual UI read has a unique file/function section owner: total=%d innermost=%s first_stack=%s" % [unknown.size(),str(innermost),str(unknown_stacks[0].map(func(f):return String(f.get("source","")).trim_prefix("res://")+"::"+String(f.get("function",""))) if not unknown_stacks.is_empty() else [])])
 t.check(observed>0 and nonempty>0,"F3 present_demand_recorder: actual UI leaf observations are nonempty (disabled notifications are red): events=%d nonempty=%d" % [observed,nonempty])
 t.check(misses.is_empty(),"F3 present_demand_recorder: every real group/key request, including an empty result, equals its independent full-group oracle: "+str(misses.slice(0,4)))
 var before=session.events.size()
 ReadQueries.facts(t.ui.view,"relic")
 t.check(session.events.size()==before,"F3 present_demand_recorder: closed observation does not append events")
 print("F3 ACTUAL READS events=%d nonempty=%d versions=%d roles=%s coverage=%s" % [observed,nonempty,full_by_version.size(),str(roles),str(_read_coverage)])
 session.observer=Callable()

static func present_demand_recorder_cleanup(t) -> void:
 if _read_session.is_empty() or bool(_read_session.get("closed",false)): return
 var session=_read_session
 session.closed=true
 if bool(session.get("installed",false)): ReadQueries.debug_exchange_read_observer(session.old)
 session.observer=Callable()
 _read_session={}
 t.check(false,"F3 present_demand_recorder: leaked observer was restored at the runner boundary; the failed lifetime cannot become PASS")

static func section_read_sets_runtime(t) -> void:
 var missing=[]
 for section in Cases.SECTION_READ_SETS:
  if section=="page": continue
  var actual=_read_coverage.get("local",{}).get(section,{})
  for group in Cases.SECTION_READ_SETS[section]:
   if not actual.has(group): missing.append(section+"."+group)
 var page=_read_coverage.get("page",{}).get("page",{})
 for group in PAGE_READ_GROUPS:
  if not page.has(group): missing.append("page."+group)
 t.check(missing.is_empty(),"F2 section_read_sets_runtime: recipe plus explicit retained-view/page fixtures observe every independently declared section group: "+str(missing))

static func read_observer_boundaries(t) -> void:
 var view=t.ui.view
 var before=JSON.stringify(view)
 var plain=ReadQueries.facts(view,"attack")
 var events=[]
 var callback=func(event: Dictionary): events.append(event)
 var old=ReadQueries.debug_exchange_read_observer(callback)
 t.check(not old.is_valid(),"F3 read_observer_boundaries: the boundary fixture installs only on an idle observer")
 var observed=ReadQueries.facts(view,"attack")
 ReadQueries.facts(view,"no_such_group")
 ReadQueries.fact_by_key(view,"no_such_key")
 var count=events.size()
 ReadQueries.fact_by_key(view,"")
 t.check(JSON.stringify(plain)==JSON.stringify(observed) and JSON.stringify(view)==before,"F3 read_observer_boundaries: observed and unobserved leaf return bytes and live View are identical")
 t.check(events.size()==count and events.any(func(event):return event.op=="group" and event.request=="no_such_group" and event.rows.is_empty()) and events.any(func(event):return event.op=="key" and event.request=="no_such_key" and event.rows.is_empty()),"F3 read_observer_boundaries: real nonempty requests returning empty are observed; the old empty-key early return remains unobserved")
 # G4 fix: the copy-sensitivity criterion exercises the first NONEMPTY leaf event; a fixture that
 # cannot produce one is an explicit red, never a silent pass of the mutation judgment.
 var mutated=null
 for event in events:
  if not event.rows.is_empty(): mutated=event;break
 if mutated==null: t.check(false,"F3 read_observer_boundaries / first-nonempty-leaf-event: the copy-sensitivity criterion needs a nonempty leaf event and this fixture produced none")
 else:
  mutated.rows[0]["label"]="event-copy-only"
  mutated.rows.clear();mutated.scope.clear()
 t.check(JSON.stringify(view)==before,"F3 read_observer_boundaries: changing isolated event rows/scope cannot change the live projection")
 var detector=BoundaryFailureCollector.new()
 var refused=present_demand_recorder_begin(detector)
 t.check(not refused.installed and detector.failures.size()==1,"F3 read_observer_boundaries: an occupied observer is rejected, not overwritten")
 var restored=ReadQueries.debug_exchange_read_observer(old)
 t.check(restored==callback,"F3 read_observer_boundaries: rejected installation preserves the exact original Callable")
 var leaked=present_demand_recorder_begin(t)
 present_demand_recorder_cleanup(detector)
 var none=ReadQueries.debug_exchange_read_observer(Callable())
 t.check(not none.is_valid() and detector.failures.size()==2,"F3 read_observer_boundaries: ordinary-failure cleanup restores ownership and reports the leaked lifetime RED")
 var closed=events.size()
 ReadQueries.facts(view,"attack")
 t.check(events.size()==closed,"F3 read_observer_boundaries: restored observation no longer appends events")

class BoundaryFailureCollector extends RefCounted:
 var failures=[]
 func check(ok: bool, message: String) -> void:
  if not ok: failures.append(message)

static func _read_fixture_ready(t, fixture, label: String) -> bool:
 var snapshot=fixture.export_snapshot()
 var fresh=preload("res://core/game.gd").new(int(snapshot.seed))
 var restored=fresh.restore_snapshot(snapshot)
 var valid=bool(restored.ok)
 t.check(valid,"F3 present_demand_recorder setup: independent restore accepts "+label+": "+str(restored))
 if not valid: return false
 var copy=fresh.export_snapshot()
 var expected=snapshot.duplicate(true);expected.erase("version")
 var actual=copy.duplicate(true);actual.erase("version")
 valid=preload("res://tests/persistence_cases.gd").same(snapshot,copy) and JSON.stringify(expected)==JSON.stringify(actual) and int(copy.version)>int(snapshot.version) and fixture.export_snapshot()==snapshot
 t.check(valid,"F3 present_demand_recorder setup: complete state bytes match except renewed version and live snapshot stays unchanged "+label)
 return valid

static func _read_card_ready(t, uid: String, label: String) -> bool:
 var ui=t.ui
 var button=ui.card_buttons.get(uid)
 var valid=ui.view.hand.any(func(card):return card.uid==uid) and ui.game.state.hand.any(func(card):return card.uid==uid) and is_instance_valid(button) and button.is_inside_tree() and button.is_visible_in_tree() and int(button.drag_payload.get("version",-1))==int(ui.view.version) and int(ui.view.version)==int(ui.game.state.version)
 t.check(valid,"F3 present_demand_recorder battle card: live UID/control and drag version are valid before "+label+" uid="+uid)
 return valid

static func bound_click_focus_owner(t, events: Array) -> bool:
 var actual=events.filter(func(event):return event.op=="group" and event.request=="prison" and event.stack.any(func(frame):return frame.source=="res://ui/drag_targets.gd" and frame.function=="focus_bodies"))
 var valid=not actual.is_empty() and actual.all(func(event):return _read_owner(event)=={"section":"target_drag","domain":"interaction","role":"rebuild"})
 t.check(valid,"F2 bound_click_focus_owner: the real bound-click prison leaf, even when empty, belongs to the nearest dedicated interaction/target_drag entry, not outer hand")
 return valid

static func _record_card_inputs(t, session: Dictionary, uid: String, count: int) -> bool:
 var ui=t.ui
 await t.close_information()
 present_demand_recorder_snapshot(session,ui.game.export_snapshot())
 if not _read_card_ready(t,uid,"bound input"): return false
 var before=ui.game.export_snapshot()
 if count>0:
  var event_start=session.events.size()
  await preload("res://tests/curse_ui_cases.gd").click_card(t,uid)
  present_demand_recorder_snapshot(session,ui.game.export_snapshot())
  if not bound_click_focus_owner(t,session.events.slice(event_start)): return false
  var selected=ui.selected_card==uid and ui.show_body and (ui.find_child("EquipmentDetails",true,false)!=null or ui.find_child("RestraintPicker",true,false)!=null) and ui.game.export_snapshot()==before
  t.check(selected,"F2 section_read_sets_runtime battle44: real bound click enters body_details.card without consuming the UID")
  if not selected: return false
 if ui._body_overlay_mode()=="restraint": await preload("res://tests/keyboard_ui_cases.gd").tap(t,KEY_ESCAPE)
 if not _read_card_ready(t,uid,"flip"): return false
 await t.flip(uid)
 present_demand_recorder_snapshot(session,ui.game.export_snapshot())
 var flipped=_read_card_ready(t,uid,"drag") and bool(ui.card_buttons.get(uid).free_face) and ui.game.export_snapshot()==before
 t.check(flipped,"F3 present_demand_recorder battle card: real flip retains UID and changes only the displayed face")
 if not flipped: return false
 var held=t.card_point(uid)
 await t.lift(held)
 present_demand_recorder_snapshot(session,ui.game.export_snapshot())
 var dragging=t.root.gui_is_dragging() and ui.active_drag.get("card_uid","")==uid and int(ui.active_drag.get("version",-1))==int(ui.view.version)
 t.check(dragging,"F3 present_demand_recorder battle card: native drag receives the retained UID and current View version")
 if dragging: await t.move_mouse(ui.actor_targets.hero.get_global_rect().get_center(),true)
 present_demand_recorder_snapshot(session,ui.game.export_snapshot())
 await t.move_mouse(Vector2(1550,70),true);await t.mouse_button(Vector2(1550,70),MOUSE_BUTTON_LEFT,false)
 present_demand_recorder_snapshot(session,ui.game.export_snapshot())
 var cancelled=not t.root.gui_is_dragging() and ui.active_drag.is_empty() and ui.game.export_snapshot()==before
 t.check(cancelled,"F3 present_demand_recorder battle card: empty-space release cancels without a rule submission")
 if not dragging or not cancelled: return false
 if count==0:
  if not _read_card_ready(t,uid,"final consuming click"): return false
  var usable=ReadQueries.facts(ui.view,"card").any(func(row):return row.valid and row.payload.get("uid","")==uid and row.payload.get("free",false))
  t.check(usable and ui.card_buttons.get(uid).free_face,"F3 present_demand_recorder battle0: the final real click has a valid free-face fact")
  if not usable: return false
  await preload("res://tests/curse_ui_cases.gd").click_card(t,uid)
  present_demand_recorder_snapshot(session,ui.game.export_snapshot())
  var consumed=int(ui.view.version)>int(before.version) and not ui.view.hand.any(func(card):return card.uid==uid) and not ui.card_buttons.has(uid)
  t.check(consumed,"F3 present_demand_recorder battle0: native click commits last and removes the UID/control before any further lookup")
  if not consumed: return false
 return true

static func _record_clear_overlays(t, session: Dictionary) -> bool:
 var ui=t.ui
 var before=ui.game.export_snapshot()
 present_demand_recorder_snapshot(session,before)
 await t.close_information()
 present_demand_recorder_snapshot(session,ui.game.export_snapshot())
 var close=ui.find_child("CloseEquipmentDetails",true,false)
 if close==null: close=ui.find_child("RestraintClose",true,false)
 if close!=null:
  await preload("res://tests/target_sidebar_ui_cases.gd").press(t,close)
  present_demand_recorder_snapshot(session,ui.game.export_snapshot())
 var clear=not ui.show_body and ui.find_child("EquipmentDetails",true,false)==null and ui.find_child("RestraintPicker",true,false)==null and ui.find_child("InformationDrawer",true,false)==null and ui.game.export_snapshot()==before
 t.check(clear,"F3 present_demand_recorder retained page: native close removes both covering layers without changing state/version")
 return clear

static func _record_shop_services(t, session: Dictionary) -> void:
 var ui=t.ui
 if not await _record_clear_overlays(t,session): return
 var before=ui.game.export_snapshot()
 for service in [["ShopRelease","release"],["ShopRemove","remove"],["ShopInventory","discard"]]:
  await t.close_information()
  present_demand_recorder_snapshot(session,ui.game.export_snapshot())
  var closed=not ui.show_shop_service and ui.find_child("InformationDrawer",true,false)==null and ui.game.export_snapshot()==before
  t.check(closed,"F3 present_demand_recorder shop service: native close precedes the next same-field opener "+service[0])
  if not closed: return
  var control=ui.find_child(service[0],true,false)
  var ready=is_instance_valid(control) and control.is_inside_tree() and control.is_visible_in_tree() and not control.disabled
  t.check(ready,"F3 present_demand_recorder shop service: fresh visible enabled control receives native input "+service[0])
  if not ready: return
  await preload("res://tests/target_sidebar_ui_cases.gd").press(t,control)
  present_demand_recorder_snapshot(session,ui.game.export_snapshot())
  var opened=ui.show_shop_service and ui.shop_service_mode==service[1] and ui.find_child("InformationDrawer",true,false)!=null and ui.game.export_snapshot()==before
  t.check(opened,"F3 present_demand_recorder shop service: native opener shows its real service mode without rule/version change "+service[0])
  if not opened: return

static func present_demand_recorder(t) -> void:
 var ui=t.ui
 _read_coverage={}
 read_observer_boundaries(t)
 if not _read_fixture_ready(t,ui.game,"retained-entry"): return
 var session=present_demand_recorder_begin(t)
 present_demand_recorder_snapshot(session,ui.game.export_snapshot())
 ui._open_drawer("show_items");await t.frames(2)
 ui._open_drawer("show_menu");await t.frames(2)
 ui.show_body=true;ui.selected_card="";ui.render(ui.view);await t.frames(2)
 present_demand_recorder_snapshot(session,ui.game.export_snapshot())
 present_demand_recorder_end(t,session)
 ui._close_drawers();ui.show_body=false
 # Existing rule fixtures supply explicit inputs before observation, never writes to the live recorded run.
 for cell in [["battle",0],["battle",44],["prepare",0],["rest",0],["shop",0],["event",0],["prison",0],["takeover",0]]:
  var fixture=Cases.r1_build(cell[0],cell[1])
  if cell[0]=="battle":
   if not fixture.state.hand.any(func(card):return card.type=="strain"): preload("res://tests/curse_cases.gd").give(fixture,"strain")
   fixture._gain_charge(2)
   Cases.charge_switch_enrich(fixture)
  ui.game=fixture
  ui._reset_interface(fixture.get_view())
  var uid=""
  if cell[0]=="battle":
   ui.render();await t.frames(2)
   var cards=ui.view.hand.filter(func(card):return card.type=="strain")
   t.check(not cards.is_empty(),"F3 present_demand_recorder setup: battle fixture supplies its existing strain card")
   if cards.is_empty(): continue
   uid=String(cards[0].uid)
   if not _read_card_ready(t,uid,"setup"): continue
   if ui.card_buttons.get(uid).free_face: await t.flip(uid)
   t.check(not ui.card_buttons.get(uid).free_face,"F3 present_demand_recorder setup: native flip establishes the bound face before observation")
  if not _read_fixture_ready(t,fixture,String(cell[0])+":"+str(cell[1])): continue
  session=present_demand_recorder_begin(t)
  present_demand_recorder_snapshot(session,fixture.export_snapshot())
  ui.render();await t.frames(2)
  ui.show_body=cell[0] in ["battle","prepare","rest","prison","takeover"];ui.selected_slot="wrist"
  ui.render(ui.view);await t.frames(2)
  for drawer in ["show_items","show_pressure"]:
   ui._open_drawer(drawer);await t.frames(2)
  if cell[0]=="battle":
   if not await _record_card_inputs(t,session,uid,int(cell[1])):
    present_demand_recorder_end(t,session)
    continue
   ui._set_action_menu(true);ui.render(ui.view);await t.frames(2)
   ui._press_action_category("release");await t.frames(2)
   ui._set_action_menu(false);ui.show_body=false;ui.selected_card="";ui.render(ui.view);await t.frames(2)
   var button=t.action_button("BasicAttack_fireball","node")
   if button!=null and not button.disabled and not ui.actor_targets.is_empty():
    var origin=button.get_global_rect().get_center()
    await t.move_mouse(origin);await t.mouse_button(origin,MOUSE_BUTTON_LEFT,true)
    await t.move_mouse(origin+Vector2(0,-42),true)
    var enemies=ui.view.enemies.filter(func(enemy):return not enemy.get("gone",false))
    if not enemies.is_empty(): await t.move_mouse(ui.actor_targets[enemies[0].id].get_global_rect().get_center(),true)
    await t.move_mouse(Vector2(1550,70),true);await t.mouse_button(Vector2(1550,70),MOUSE_BUTTON_LEFT,false)
   # A hand card dragged across an enemy asks the enemy drop area for its card row (scene_instances reads card).
   # The cancelled drag of the leaf brought the tree back, and the first press beside it would only fold it.
   if ui.action_menu_open: t.tap(ui.find_child("ActionMenuButton",true,false))
   var hand_buttons=ui.card_buttons.values().filter(func(b):return is_instance_valid(b) and b.is_visible_in_tree())
   var live_enemies=ui.view.enemies.filter(func(enemy):return not enemy.get("gone",false) and ui.actor_targets.has(enemy.id))
   t.check(not hand_buttons.is_empty() and not live_enemies.is_empty(),"F3 present_demand_recorder setup: battle fixture has a visible hand card and a live enemy for the card drag")
   if not hand_buttons.is_empty() and not live_enemies.is_empty():
    var start=hand_buttons[0].get_global_rect().get_center()
    await t.move_mouse(start);await t.mouse_button(start,MOUSE_BUTTON_LEFT,true)
    await t.move_mouse(start+Vector2(0,-42),true)
    await t.move_mouse(ui.actor_targets[live_enemies[0].id].get_global_rect().get_center(),true)
    await t.move_mouse(Vector2(1550,70),true);await t.mouse_button(Vector2(1550,70),MOUSE_BUTTON_LEFT,false)
  if cell[0]=="prison":
   if not await _record_clear_overlays(t,session):
    present_demand_recorder_end(t,session)
    continue
   var sites=ui.view.prison.space.sites.filter(func(site):return site.interaction.get("kind","")=="door")
   t.check(not sites.is_empty(),"F3 present_demand_recorder prison inspect: legal fixture exposes a stable door site")
   if sites.is_empty():
    present_demand_recorder_end(t,session)
    continue
   var id=String(sites[0].id)
   var inspect=ui.find_child("InspectPrison_"+id,true,false)
   var delivered=is_instance_valid(inspect) and inspect.is_inside_tree() and inspect.is_visible_in_tree() and not inspect.disabled
   t.check(delivered,"F3 present_demand_recorder prison inspect: uncovered stable-id control is visible and enabled before native input")
   if not delivered:
    present_demand_recorder_end(t,session)
    continue
   var before=fixture.export_snapshot()
   await preload("res://tests/exploration_ui_cases.gd").open_details(t,id)
   present_demand_recorder_snapshot(session,fixture.export_snapshot())
   t.check(ui.prison_detail==id and ui.find_child("PrisonLocationDetails",true,false)!=null and ui.find_child("PrisonExploration",true,false)==null and fixture.export_snapshot()==before,"F3 present_demand_recorder prison inspect: native delivery opens only the selected secondary page and preserves state/version")
  if cell[0]=="prepare":
   var map=ui.find_child("OpenMap",true,false)
   if map!=null: map.pressed.emit();await t.frames(2)
  if cell[0]=="shop": await _record_shop_services(t,session)
  present_demand_recorder_snapshot(session,fixture.export_snapshot())
  present_demand_recorder_end(t,session)
  ui._close_drawers();ui.show_body=false
 var extras=[]
 var retain_fixture=Cases.r1_build("battle",12)
 retain_fixture.Cards.request_retain(retain_fixture,2)
 extras.append(["retain",retain_fixture])
 var departure_fixture=Cases.r1_build("battle",0)
 departure_fixture.Departure.start(departure_fixture)
 extras.append(["departure",departure_fixture])
 var bundle_fixture=Cases.r1_build("battle",0)
 bundle_fixture.RelicEffects.gain(bundle_fixture,"nesting_doll")
 bundle_fixture.RelicBundle.start(bundle_fixture,"nesting_doll")
 extras.append(["bundle",bundle_fixture])
 var chain_fixture=preload("res://tests/reward_cases.gd").setup()
 var first_lock=chain_fixture.add_fixture("thigh",4,10,true)
 var second_lock=chain_fixture.add_fixture("ankle",4,10,true)
 var chain_card=preload("res://tests/curse_cases.gd").give(chain_fixture,"double_unlock")
 var unlock=chain_fixture.command_facts().filter(func(row):return row.valid and row.payload.get("kind","")=="card" and row.payload.get("uid","")==chain_card.uid and row.payload.get("target","")==first_lock.id and not row.payload.get("free",true) and row.payload.get("mode","")=="unlock")
 t.check(not unlock.is_empty(),"F3 present_demand_recorder chain setup: the existing two-magic-lock fixture supplies the formal bound unlock action")
 if not unlock.is_empty():
  var result=chain_fixture.dispatch(chain_fixture.command(unlock[0].payload,chain_fixture.state.version),chain_fixture.state.version)
  var chain=chain_fixture.state.card_chain
  var pending=result.ok and not chain.is_empty() and chain.get("mode","")=="unlock" and int(chain.get("remaining",0))==1 and chain_fixture.command_facts().any(func(row):return row.valid and row.payload.get("kind","")=="chain" and row.payload.get("target","")==second_lock.id)
  t.check(pending,"F3 present_demand_recorder chain setup: one formal unlock leaves remaining=1 and a valid second locked target")
  if pending: extras.append(["chain",chain_fixture])
 var reward_fixture=Cases.r1_build("battle",0)
 reward_fixture._finish_battle()
 extras.append(["reward",reward_fixture])
 var rest_choice_fixture=Cases.r1_build("battle",0)
 rest_choice_fixture.state.room="rest"
 rest_choice_fixture._start_rest()
 t.check(rest_choice_fixture.state.phase=="rest_choice","F3 present_demand_recorder rest setup: a non-practice rest entry exposes the reward choice page")
 extras.append(["rest_choice",rest_choice_fixture])
 var demo_fixture=Cases.r1_build("battle",0)
 demo_fixture.room_data(demo_fixture.state.room).kind="exit"
 demo_fixture.state.phase="cleared"
 extras.append(["demo",demo_fixture])
 for entry in extras:
  var fixture=entry[1]
  if not _read_fixture_ready(t,fixture,String(entry[0])): continue
  ui.game=fixture
  ui._reset_interface(fixture.get_view())
  session=present_demand_recorder_begin(t)
  present_demand_recorder_snapshot(session,fixture.export_snapshot())
  ui.render();await t.frames(2)
  ui.show_body=true;ui.render(ui.view);await t.frames(2)
  present_demand_recorder_snapshot(session,fixture.export_snapshot())
  present_demand_recorder_end(t,session)
  ui._close_drawers()
  # Closed like its own key does it: left on stage, the dim layer of the look takes the next native click.
  if ui._close_body_overlay():
   ui.render(ui.view);await t.frames(2)
 await _record_hook_pick(t)
 section_read_sets_runtime(t)
 ui.game_factory=preload("res://tests/game_fixture.gd")
 ui.restart(42);await t.frames(2)

# Rest hook pick (player_pick, a non-card source) under observation: a real click on 「使用挂钩」,
# a hover on the part (ui/battle/body_overlay.gd::card_part_entry) and a click on it
# (ui/main.gd::_pick_player_part); their reads must be owned and inside the declared read sets.
static func _record_hook_pick(t) -> void:
 var ui=t.ui
 await t.start_practice("Practice_head_harness")
 var seated=await t.click("posture",{"dest":"sit","wall":false})
 t.check(seated,"F3 present_demand_recorder hook setup: seated practice reaches the hook")
 if not seated or not _read_fixture_ready(t,ui.game,"hook"): return
 var hook_game=ui.game
 var rows=ReadQueries.facts(ui.view,"hook").filter(func(r):return r.valid)
 t.check(not rows.is_empty(),"F3 present_demand_recorder hook setup: the seated practice has a usable hook row")
 if rows.is_empty(): return
 var target=String(rows[0].payload.target)
 var uses=int(ui.view.hook_uses)
 var session=present_demand_recorder_begin(t)
 present_demand_recorder_snapshot(session,hook_game.export_snapshot())
 await t.open_hook_pick();await t.frames(2)
 var part=t.hook_part(target)
 var opened=ui._body_overlay_mode()=="pick" and part!=null
 if opened:
  await t.move_mouse(part.get_global_rect().get_center());await t.frames(2)
  await t.click_control(part);await t.frames(2)
 present_demand_recorder_snapshot(session,hook_game.export_snapshot())
 present_demand_recorder_end(t,session)
 t.check(opened,"F3 present_demand_recorder hook pick: the hook opens the pick layer with the target part under real input (uses before/after): "+str([opened,uses,ui.view.hook_uses]))
 if ui._close_body_overlay(): ui.render()

# Display-settings import parity (docs/spec/save-fixed-points.md legacy import section): one display-settings.cfg read by initialize()
# and imported by import_from() yields the same value for every key save() writes. Legal values are kept
# (clamped to a range end or closed by another key where the rules say so); illegal values and missing keys
# fall back to the same value on both sides. The importing owner first runs initialize() against a missing
# file, the order ui/main.gd::_ready uses, so both sides start from the same reset defaults and the same
# window-derived mode and resolution. The reading owner sets mobile=true, so its apply() only touches the
# frame budget and vertical sync, which are restored at the end; the test window is never moved.
static func display_import_matches_initialize(t) -> void:
 var Persistence=preload("res://tests/persistence_cases.gd")
 var root="res://build/display-parity-%d-%d" % [OS.get_process_id(),Time.get_ticks_usec()]
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(root))
 var fps=Engine.max_fps
 var vsync=DisplayServer.window_get_vsync_mode(t.root.get_window_id())
 var rows=[
  {"name":"legal values off their defaults","given":{"display/mode":1,"display/frame_limit":240,"display/vsync_enabled":false,"display/reduced_card_motion":true,"display/action_tree_both_rings":true,"localization/locale":"ja_JP","display/resolution":Vector2i(1366,768),"art/choices":{"cards":{"strain":"test","binding_enthusiast":"fixed","hannya_2":"test"},"enemies":{"six_bind":"test"}},"art/fixed_hero_portrait":false,"gameplay/chastity_locks_enabled":true,"gameplay/chastity_lock_chance":40,"gameplay/cursed_plate_start":true,"gameplay/cursed_plate_masochist_mode":true,"onboarding/first_battle_tutorial_seen":true,"audio/card_music_enabled":false,"audio/card_music_volume":0.35,"audio/doubao_voice_enabled":false,"audio/doubao_voice_volume":0.5,"audio/interaction_audio_enabled":false,"audio/interaction_audio_volume":0.25,"audio/master_muted":true,"audio/master_volume":0.6,"audio/equipment_sound_enabled":false,"audio/equipment_sound_volume":0.4,"audio/hero_voice_enabled":false,"audio/hero_voice_volume":0.3}},
  {"name":"legal values clamped or closed by another key","given":{"display/mode":2,"display/frame_limit":0,"display/resolution":Vector2i(5000,3000),"art/fixed_hero_portrait":true,"gameplay/chastity_locks_enabled":true,"gameplay/chastity_lock_chance":0,"gameplay/cursed_plate_start":true,"gameplay/cursed_plate_masochist_mode":true,"audio/card_music_volume":1.7,"audio/doubao_voice_volume":-0.5,"audio/interaction_audio_volume":3,"audio/master_volume":-1,"audio/equipment_sound_volume":2.5,"audio/hero_voice_volume":-0.2}},
  {"name":"illegal values for every key","given":{"display/mode":9,"display/frame_limit":90,"display/vsync_enabled":"invalid","display/reduced_card_motion":1,"display/action_tree_both_rings":1,"localization/locale":"xx_XX","display/resolution":Vector2i(100,50),"art/choices":{"cards":{"strain":"bogus","slip":7},"enemies":"test"},"art/fixed_hero_portrait":"yes","gameplay/chastity_locks_enabled":"invalid","gameplay/chastity_lock_chance":27,"gameplay/cursed_plate_start":"invalid","gameplay/cursed_plate_masochist_mode":0,"onboarding/first_battle_tutorial_seen":"true","audio/card_music_enabled":"no","audio/card_music_volume":"loud","audio/doubao_voice_enabled":1,"audio/doubao_voice_volume":[0.5],"audio/interaction_audio_enabled":[],"audio/interaction_audio_volume":Vector2(1,1),"audio/master_muted":"true","audio/master_volume":INF,"audio/equipment_sound_enabled":0,"audio/equipment_sound_volume":"quiet","audio/hero_voice_enabled":[true],"audio/hero_voice_volume":NAN}},
  {"name":"illegal value types for mode, resolution, frame budget, chance and the art table","given":{"display/mode":"全屏","display/resolution":"1920x1080","display/frame_limit":240.0,"gameplay/chastity_lock_chance":"40","art/choices":"test"}},
  {"name":"every owner key missing","given":{"unrelated/key":1}},
  {"name":"some keys present, the rest missing","given":{"display/frame_limit":120,"gameplay/chastity_locks_enabled":true,"gameplay/cursed_plate_start":true,"audio/card_music_volume":0.6,"audio/master_muted":true,"audio/hero_voice_volume":0.8}},
 ]
 for index in range(rows.size()):
  var row=rows[index]
  var source=root.path_join("source-%d.cfg" % index)
  var config=ConfigFile.new()
  for key in row.given: config.set_value(String(key).get_slice("/",0),String(key).get_slice("/",1),row.given[key])
  config.save(source)
  var importer=Settings.new()
  importer.path=root.path_join("absent-%d.cfg" % index)
  importer.initialize(t.root)
  importer.path=root.path_join("imported-%d.cfg" % index)
  var imported=importer.import_from(source)
  var reader=Settings.new()
  reader.mobile=true
  reader.path=source
  reader.initialize(t.root)
  reader.path=root.path_join("initialized-%d.cfg" % index)
  reader.save()
  var read_back=Persistence.legacy_cfg_values(reader.path)
  var differing=Persistence.legacy_cfg_diff(read_back,Persistence.legacy_cfg_values(importer.path))
  t.check(imported and not read_back.is_empty() and differing.is_empty(),"DISPLAY display_import_matches_initialize ["+String(row.name)+"]: import_from() keeps exactly the values initialize() reads from the same file, key for key: differing="+str(differing))
  var rings=row.given.get("display/action_tree_both_rings") is bool and row.given.get("display/action_tree_both_rings")
  t.check(reader.get("action_tree_both_rings")==rings and read_back.get("display/action_tree_both_rings")==rings,"DISPLAY display_import_matches_initialize ["+String(row.name)+"]: action_tree_both_rings reads back only a saved bool and is written back: "+str(reader.get("action_tree_both_rings")))
 # An owner already holding both rings on is reset by initialize(): a string "true" or a missing key reads
 # as the default off, a saved bool true reads back on.
 for given in [["true",false],[null,false],[true,true]]:
  var rings_source=root.path_join("rings.cfg")
  var rings_config=ConfigFile.new()
  rings_config.set_value("unrelated","key",1)
  if given[0]!=null: rings_config.set_value("display","action_tree_both_rings",given[0])
  rings_config.save(rings_source)
  var rings_owner=Settings.new()
  rings_owner.mobile=true
  rings_owner.set("action_tree_both_rings",true)
  rings_owner.path=rings_source
  rings_owner.initialize(t.root)
  t.check(rings_owner.get("action_tree_both_rings")==given[1],"DISPLAY display_import_matches_initialize both rings saved as "+var_to_str(given[0])+": initialize() resets the owner and keeps only a saved bool: "+str(rings_owner.get("action_tree_both_rings")))
 Engine.max_fps=fps
 DisplayServer.window_set_vsync_mode(vsync,t.root.get_window_id())

static func run(t) -> void:
 r3_display_points_do_not_read_rows(t)
 display_facts_match_determination(t)
 r4_display_points_do_not_read_rows(t)
 r4_display_facts_match_determination(t)
 r5_display_facts_match_determination(t)
 battle_metrics_tokens(t)
 action_tree_radial_layout(t)
 await portrait_snapshot_boundary(t)
 await submit_reject_semantics_unchanged(t)
 await submit_presents_local_dirty_or_full(t)
 await submit_full_fallback_uses_source(t)
 await submit_unmounts_closed_overlay_sections(t)
 await takeover_path_unchanged(t)
 await portrait_composite_boundary(t)
 await portrait_anchor_table(t)
 await copy_missing_key_never_crashes(t)
 var ui=t.ui
 await sidebar_refresh(t)
 await present_routes_body_bar_or_full(t)
 await present_routes_header_or_full(t)
 await present_routes_relics_or_full(t)
 await present_routes_hand_or_full(t)
 await present_hand_incremental(t)
 await hand_fan_slots(t)
 await present_routes_actions_or_full(t)
 await present_routes_posture_or_full(t)
 await present_routes_resources_or_full(t)
 await present_routes_show_log_or_full(t)
 await present_routes_body_details_or_full(t)
 await present_routes_pickers_or_full(t)
 await present_routes_speech_or_full(t)
 await present_routes_notice_or_full(t)
 await present_routes_drawers_or_full(t)
 await present_routes_scene_instances_or_full(t)
 await present_syncs_battle_stage_widgets(t)
 await battle_metrics_geometry(t)
 await battle_three_viewports(t)
 await hook_menu_shot(t)
 await palette_single_switch(t)
 await palette_override_reaches_built_colours(t)
 await palette_override_repaints_surviving_backdrop(t)
 await palette_contrast_floors(t)
 await mana_reads_resource_colour(t)
 await battle_info_budget(t)
 await portrait_refresh(t)
 var backdrop=ui.find_child("MoonlitGallery",true,false)
 var static_draws=[0]
 backdrop.draw.connect(func():static_draws[0]+=1)
 await t.frames(8)
 static_draws[0]=0
 await t.frames(12)
 t.check(static_draws[0]==0,"DISPLAY idle decorative animation does not redraw static scenery")
 t.check(Engine.max_fps==60,"DISPLAY game presentation defaults to a 60 FPS budget")
 var old_mode=t.root.mode;var old_border=t.root.borderless;var old_size=t.root.size;var old_position=t.root.position
 var before=ui.game.export_snapshot()
 await t.open_menu();await Navigation.press(t,"OpenOptions")
 var fps=ui.find_child("FrameLimit",true,false)
 t.check(fps.item_count==4 and range(4).map(func(index):return fps.get_item_text(index))==["60 帧","120 帧","240 帧","无上限"],"DISPLAY exposes all four frame budgets")
 for index in range(4):
  await choose(t,"FrameLimit",index)
  t.check(Engine.max_fps==[60,120,240,0][index] and ui.display_settings.frame_limit==Engine.max_fps,"DISPLAY frame selection immediately changes the actual engine budget")
 await Navigation.press(t,"VSyncEnabled")
 t.check(not ui.display_settings.vsync_enabled and DisplayServer.window_get_vsync_mode(t.root.get_window_id())==DisplayServer.VSYNC_DISABLED,"DISPLAY vertical sync can be disabled independently of the unlimited budget")
 await choose(t,"FrameLimit",1)
 await Navigation.press(t,"VSyncEnabled")
 t.check(ui.display_settings.vsync_enabled and Engine.max_fps==120 and DisplayServer.window_get_vsync_mode(t.root.get_window_id())==DisplayServer.VSYNC_ENABLED,"DISPLAY vertical sync re-enables without replacing the chosen frame cap")
 var rings=ui.find_child("ActionTreeBothRings",true,false)
 var motion=ui.find_child("ReducedCardMotion",true,false)
 t.check(rings is CheckButton and not rings.button_pressed and motion!=null and motion.text=="减弱动效" and rings.text=="默认展开行动","DISPLAY settings offer the both-rings toggle off by default beside the renamed reduced-motion toggle")
 await Navigation.press(t,"ActionTreeBothRings")
 t.check(ui.display_settings.get("action_tree_both_rings")==true and ui.game.export_snapshot()==before,"DISPLAY both-rings toggle turns the setting on without touching the game")
 await Navigation.press(t,"ActionTreeBothRings")
 t.check(ui.display_settings.get("action_tree_both_rings")==false,"DISPLAY both-rings toggle turns the setting back off")
 var picker=ui.find_child("DisplayMode",true,false)
 t.check(picker.item_count==3 and range(3).map(func(index):return picker.get_item_text(index))==["窗口","无边框窗口","全屏"],"DISPLAY three distinct native window modes")
 var sizes=ui.display_settings.choices()
 t.check(Vector2i(3840,2160) in sizes and Vector2i(2560,1440) in sizes,"DISPLAY 1440p and 4K stay selectable regardless of monitor size")
 var small=sizes.find(Vector2i(1280,720))
 t.check(small>=0,"DISPLAY 720p is selectable on test monitor")
 await choose(t,"DisplayResolution",small)
 t.check(t.root.size==Vector2i(1280,720) and t.root.mode==Window.MODE_WINDOWED and not t.root.borderless,"DISPLAY resolution changes actual framed window")
 await choose(t,"DisplayMode",1)
 t.check(t.root.mode==Window.MODE_WINDOWED and t.root.borderless and t.root.size==Vector2i(1280,720),"DISPLAY borderless retains chosen window resolution")
 await choose(t,"DisplayMode",2)
 t.check(t.root.mode==Window.MODE_FULLSCREEN and ui.find_child("DisplayResolution",true,false).disabled,"DISPLAY fullscreen uses monitor size and does not offer ineffective window resolution")
 await choose(t,"DisplayMode",0)
 t.check(t.root.mode==Window.MODE_WINDOWED and not t.root.borderless and t.root.size==Vector2i(1280,720),"DISPLAY leaving fullscreen restores chosen size and clears forced borderless flag")
 t.check(Engine.max_fps==120 and ui.display_settings.vsync_enabled,"DISPLAY window transitions retain frame and sync preferences")
 t.check(ui.game.export_snapshot()==before,"DISPLAY changing resolution and modes never changes game or turn state")
 rings=ui.find_child("ActionTreeBothRings",true,false)
 t.check(rings!=null and rings.is_visible_in_tree() and preload("res://tests/keyboard_ui_cases.gd").on_screen(t,rings),"DISPLAY the default-expand toggle is on screen before the settings capture")
 await t.capture("ui-display-settings.png")
 # The same preference reader/writer uses a test-only file, never the player's settings.
 var path="res://build/display-settings-%s.cfg" % OS.get_process_id()
 var settings=Settings.new();settings.path=path;settings.initialize(t.root,false)
 settings.persistence_enabled=true;settings.set_mode(1)
 settings.set_frame_limit(240);settings.set_vsync(false)
 settings.set_art_style("enemies","six_bind","test")
 settings.set_art_style("cards","strain","test")
 settings.set_art_style("cards","slip","test")
 settings.set_chastity_locks(true);settings.adjust_chastity_chance(10)
 t.check(not settings.cursed_plate_start and not settings.cursed_plate_masochist_mode,"CUSTOM DISPLAY cursed-plate preferences default off")
 settings.set_cursed_plate_start(true)
 settings.set_cursed_plate_masochist_mode(true)
 var custom_reload=Settings.new();custom_reload.path=path;custom_reload.initialize(t.root)
 t.check(custom_reload.frame_limit==240 and not custom_reload.vsync_enabled and Engine.max_fps==240 and DisplayServer.window_get_vsync_mode(t.root.get_window_id())==DisplayServer.VSYNC_DISABLED,"DISPLAY frame and sync preferences persist and apply in a fresh settings instance")
 settings.set_frame_limit(0)
 custom_reload.initialize(t.root)
 t.check(custom_reload.frame_limit==0 and Engine.max_fps==0,"DISPLAY unlimited survives preference reload")
 t.check(not settings.set_frame_limit(90) and settings.frame_limit==0 and Engine.max_fps==0,"DISPLAY unsupported frame cap is rejected without side effects")
 t.check(custom_reload.cursed_plate_start and custom_reload.cursed_plate_masochist_mode and custom_reload.chastity_locks_enabled,"CUSTOM DISPLAY enabled cursed-plate preferences persist")
 t.check(settings.chastity_locks_enabled and settings.chastity_lock_chance==35,"DISPLAY chastity pool defaults to 25 percent and adjusts in five-point steps")
 settings.set_fixed_hero_portrait(true)
 t.check(not settings.cursed_plate_start and not settings.cursed_plate_masochist_mode,"CUSTOM DISPLAY fixed portrait clears both cursed-plate preferences")
 t.check(not settings.chastity_locks_enabled,"DISPLAY fixed hero portrait disables the incompatible chastity pool")
 settings.set_resolution(Vector2i(3840,2160))
 t.check(settings.resolution==Vector2i(3840,2160),"DISPLAY selecting 4K keeps requested resolution")
 t.check(settings.save_error.is_empty() and FileAccess.file_exists(path),"DISPLAY preferences saved separately from game snapshots")
 var restored=Settings.new();restored.path=path;restored.initialize(t.root)
 t.check(restored.mode==1 and restored.resolution==Vector2i(3840,2160) and t.root.borderless,"DISPLAY fresh settings instance restores persisted mode and size")
 t.check(restored.fixed_hero_portrait,"DISPLAY fixed portrait preference survives a settings reload")
 t.check(not restored.chastity_locks_enabled and restored.chastity_lock_chance==35,"DISPLAY fixed portrait keeps the saved chance but suppresses the chastity pool")
 t.check(restored.art_style("enemies","six_bind")=="test" and restored.art_choices.cards.keys().size()==2,"ART each card and enemy choice persists independently alongside display settings")
 restored.set_art_style("enemies","six_bind","formal")
 t.check(restored.art_texture("enemies","six_bind")!=null and restored.art_choices.cards==settings.art_choices.cards,"ART changing one enemy keeps both card preferences")
 var config=ConfigFile.new();config.set_value("display","mode",99);config.set_value("display","resolution",Vector2i(99999,99999));config.set_value("gameplay","chastity_locks_enabled","invalid");config.set_value("gameplay","chastity_lock_chance",27);config.save(path)
 restored.initialize(t.root)
 t.check(restored.frame_limit==60 and restored.vsync_enabled and Engine.max_fps==60,"DISPLAY absent pacing settings use safe defaults")
 config.set_value("display","frame_limit",90);config.set_value("display","vsync_enabled","invalid");config.save(path)
 restored.initialize(t.root)
 t.check(restored.frame_limit==60 and restored.vsync_enabled and DisplayServer.window_get_vsync_mode(t.root.get_window_id())==DisplayServer.VSYNC_ENABLED,"DISPLAY malformed pacing settings fall back to 60 FPS and vertical sync")
 t.check(not restored.fixed_hero_portrait,"DISPLAY missing fixed portrait setting defaults off")
 t.check(not restored.chastity_locks_enabled and restored.chastity_lock_chance==25,"DISPLAY invalid chastity settings fall back to off and 25 percent")
 restored.set_cursed_plate_start(true)
 restored.set_cursed_plate_masochist_mode(true)
 t.check(not restored.cursed_plate_start and not restored.cursed_plate_masochist_mode,"CUSTOM DISPLAY disabled pool cannot set cursed-plate preferences")
 config.set_value("gameplay","cursed_plate_start",true);config.save(path);restored.initialize(t.root)
 t.check(not restored.cursed_plate_start,"CUSTOM DISPLAY inconsistent saved setting is suppressed")
 config.set_value("gameplay","chastity_locks_enabled",true);config.set_value("gameplay","cursed_plate_start","invalid");config.save(path);restored.initialize(t.root)
 t.check(not restored.cursed_plate_start,"CUSTOM DISPLAY malformed saved setting defaults off")
 config.set_value("gameplay","chastity_lock_chance",0);config.save(path)
 restored.initialize(t.root)
 t.check(restored.chastity_lock_chance==5,"DISPLAY formerly saved zero chance clamps to five percent")
 restored.set_chastity_locks(true);restored.adjust_chastity_chance(-5)
 t.check(restored.chastity_lock_chance==5,"DISPLAY repeated lowering cannot pass the five-percent minimum")
 restored.adjust_chastity_chance(200)
 t.check(restored.chastity_lock_chance==100,"DISPLAY probability upper bound stays at one hundred percent")
 t.check(restored.mode in range(3) and restored.resolution in restored.choices(),"DISPLAY invalid saved preference falls back to supported resolution")
 DirAccess.remove_absolute(path)
 t.root.mode=Window.MODE_WINDOWED;t.root.borderless=old_border;t.root.size=old_size;t.root.position=old_position;t.root.mode=old_mode
 display_import_matches_initialize(t)
 ui.display_settings.initialize(t.root,false)
 await t.close_information();await t.frames()
 await present_demand_recorder(t)
 await preload("res://tests/card_music_ui_cases.gd").run(t)

# Resident information budget of the idle battle page (docs/record/proposals/battle-rewrite-v2.md
# sections 2.2 and 2.3). Reports only: the acceptance lines are judged by the closing slice, not here.
# The scene is the section 2.2 reference scene built from existing state fixtures; every scene
# parameter is printed so the numbers can be traced back to the scene.
# Invariants checked: density tokens change sizes, never the item set (text and control counts
# match between desktop and coarse tables); hovering a hand card leaves all three main metrics
# unchanged. The hover tooltip appearing is only a precondition of that check.
const INFO_BUDGET_SKIP_NAMES=["TermExplanation","ClosingTermExplanation","InformationLayer","InformationDrawer","DismissDrawer","HeroSpeechGroup","NpcSpeechGroup"]
# Area excludes character art, portraits and enemy art (section 2.3 area row). A node whose name
# starts with a prefix excludes its whole subtree (e.g. EnemyArt_*/EnemySprite, HeroArt/HeroPose);
# the matched subtree roots are printed.
const INFO_BUDGET_ART_PREFIXES=["HeroArt","EnemyArt_","EquipmentPortrait","PortraitEntry"]
# Area excludes the background (section 2.3 area row). Background means only the stage and page
# base images and full-size colour washes laid over them; panels, bars, buttons, meters and
# frames are interface frames and stay counted. Exact node names.
const INFO_BUDGET_BACKGROUND_NAMES=["MoonlitGallery"]
const INFO_BUDGET_SCREEN=Rect2(0,0,1600,900)
const INFO_BUDGET_TOP=15

static func battle_info_budget(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames(8)
 battle_info_reference_scene(ui.game)
 ui.localization.set_locale("zh_CN")
 ui.render();await t.frames()
 await t.move_mouse(Vector2(1100,90));await t.frames(30)
 var scene=battle_info_scene(ui)
 print("BATTLE INFO BUDGET scene %s" % " ".join(scene.keys().map(func(key):return "%s=%s" % [key,str(scene[key])])))
 t.check(String(ui.view.phase)=="battle" and scene.role=="original" and scene.enemies==2 and scene.enemy_intents==[1,1] and scene.enemy_statuses==[1,1] and scene.hand==5 and scene.relics==3 and scene.items==1 and scene.powers==2 and scene.hero_statuses==2 and scene.capture==0 and scene.wall_distance==2 and scene.locale=="zh_CN","BUDGET fixture is the section 2.2 reference scene: "+str(scene))
 var desktop=battle_info_measure(ui)
 battle_info_print("desktop",desktop)
 battle_info_print_breakdown(desktop)
 t.check(desktop.new.text>0 and desktop.new.controls>0 and desktop.new.cells>0 and desktop.card_text>0,"BUDGET desktop idle page measures non-empty text, controls, area and card text: "+str(desktop.new))
 # Coarse tokens: the region table is the battle page's only token consumer, so writing the
 # coarse table keeps the 1600x900 canvas and changes only token-driven sizes.
 var regions_before=ui.battle_regions
 ui.battle_regions=BattleMetrics.regions(regions_before.canvas,BattleMetrics.tokens(BattleMetrics.dp_per_logical(1080,405)))
 ui.render(ui.view);await t.frames(4)
 await t.move_mouse(Vector2(1100,90));await t.frames(30)
 var coarse=battle_info_measure(ui)
 battle_info_print("coarse",coarse)
 t.check(float(ui.battle_regions.hit)!=float(regions_before.hit),"BUDGET coarse table really uses the coarse hit token: "+str(ui.battle_regions.hit))
 var items=func(m):return [m.old.text,m.old.controls,m.new.text,m.new.controls]
 t.check(items.call(coarse)==items.call(desktop),"BUDGET tokens never change the resident item set (old text, old controls, new text, new controls): desktop="+str(items.call(desktop))+" coarse="+str(items.call(coarse)))
 ui.battle_regions=regions_before
 ui.render(ui.view);await t.frames(4)
 await t.move_mouse(Vector2(1100,90));await t.frames(30)
 var idle=battle_info_measure(ui)
 var uid=String(ui.view.hand[0].uid)
 await t.move_mouse(t.card_point(uid));await t.frames(30)
 var tip=ui.find_child("TermExplanation",true,false)
 if tip==null or not tip.is_visible_in_tree():
  t.check(false,"BUDGET precondition: hovering a hand card shows its detail tooltip")
  await t.move_mouse(Vector2(1100,90));await t.frames(30)
  return
 var hovered=battle_info_measure(ui)
 battle_info_print("hover",hovered)
 var mains=func(m):return [m.old.text,m.old.controls,m.old.cells,m.new.text,m.new.controls,m.new.cells]
 t.check(mains.call(hovered)==mains.call(idle),"BUDGET hover tooltip and hand card faces are excluded from the main metrics: idle="+str(mains.call(idle))+" hover="+str(mains.call(hovered)))
 await t.move_mouse(Vector2(1100,90));await t.frames(30)

# Section 2.2 reference scene on top of restart(42): original role, 2 enemies with one intent and
# one status each, 5 hand cards, 3 relics, 1 carried item, 2 powers, 2 hero statuses, no capture,
# 2 cells from the wall. Uses the same state writes as existing fixtures (tests/status_ui_cases.gd,
# tests/card_power_cases.gd, tests/wall_ui_cases.gd); the scene check reports any mismatch.
static func battle_info_reference_scene(g) -> void:
 for relic in ["break_bracer","pleasure_extractor","lucidity_necklace"]:
  if g.state.relics.size()>=3: break
  if relic not in g.state.relics: g.RelicEffects.gain(g,relic)
 g.state.items.clear();g._gain_tool("shard")
 g.state.powers.clear()
 for i in 2:
  var power=preload("res://tests/curse_cases.gd").give(g,"reuse");g.state.hand.erase(power)
  power.power_face="bound";g.state.powers.append(power)
 for enemy in g.state.enemies: g.state.combat.get_or_add("vulnerable",{})[enemy.id]=1
 g.state.capture={}
 g.state.wall="normal";g.state.wall_distance=2
 for field in ["next_energy","charge","temporary_mana"]:
  if g.get_view().statuses.filter(func(e):return e.active and e.owner=="hero").size()>=2: break
  g.state[field]=1

static func battle_info_scene(ui) -> Dictionary:
 var live=ui.view.enemies.filter(func(e):return not e.gone)
 return {"role":"witch" if preload("res://core/witch_character.gd").active(ui.game) else "original","enemies":live.size(),
  "enemy_intents":live.map(func(e):return e.intent_icons.size()),
  "enemy_statuses":live.map(func(e):return ui.view.statuses.filter(func(s):return s.active and s.owner==e.id).size()),
  "hand":ui.view.hand.size(),"relics":ui.game.state.relics.size(),"items":ui.game.state.items.size(),"powers":ui.game.state.powers.size(),
  "hero_statuses":ui.view.statuses.filter(func(s):return s.active and s.owner=="hero").size(),
  "capture":ui.game.state.capture.size(),"wall_distance":ui.game.state.wall_distance,"locale":String(ui.localization.locale)}

static func battle_info_print(label: String, m: Dictionary) -> void:
 for mode in ["old","new"]:
  var d=m[mode]
  print("BATTLE INFO BUDGET %s visibility=%s text=%d controls=%d area_cells=%d area=%.4f card_text=%d key_hints=%d" % [label,mode,d.text,d.controls,d.cells,d.area,m.card_text,m.hints])

# Area breakdown under the new visibility judgment: the largest counted nodes by their own cells
# (cells overlap between nodes, so the rows do not sum to area_cells), then the excluded background.
static func battle_info_print_breakdown(m: Dictionary) -> void:
 print("BATTLE INFO BUDGET art_excluded %s" % ",".join(m.new.art))
 print("BATTLE INFO BUDGET empty_hit_excluded nodes=%d cells=%d paths=%s" % [m.new.empty_nodes.size(),m.new.empty_grid.size(),",".join(m.new.empty_nodes)])
 var rows=m.new.nodes.keys().map(func(path):return [m.new.nodes[path],path])
 rows.sort_custom(func(a,b):return a[0]>b[0] or (a[0]==b[0] and a[1]<b[1]))
 for i in mini(INFO_BUDGET_TOP,rows.size()): print("BATTLE INFO BUDGET area_top %d cells=%d node=%s" % [i+1,rows[i][0],rows[i][1]])
 print("BATTLE INFO BUDGET background_excluded %s" % ",".join(m.new.background))

static func battle_info_measure(ui) -> Dictionary:
 var out={"old":battle_info_tally(),"new":battle_info_tally(),"card_text":0,"hints":0}
 battle_info_walk(ui.layout,ui.layout,[],false,out)
 for button in ui.card_buttons.values():
  if is_instance_valid(button) and button.is_visible_in_tree(): out.card_text+=battle_info_text(button)
 for mode in ["old","new"]:
  out[mode].cells=out[mode].grid.size()
  out[mode].area=float(out[mode].cells)/(200.0*113.0)
  out[mode].erase("grid")
 return out

static func battle_info_tally() -> Dictionary:
 return {"text":0,"controls":0,"grid":{},"nodes":{},"background":[],"art":[],"empty_nodes":[],"empty_grid":{}}

# Two visibility judgments side by side. old: is_visible_in_tree only. new: additionally on the
# 1600x900 screen and not fully cut away by any clip_contents ancestor; its area counts only the
# visible part. clips carries the global rects of clip_contents ancestors; art is true inside an
# art subtree, whose nodes keep text and control counts but never cover area.
static func battle_info_walk(root: Node, node: Node, clips: Array, art: bool, out: Dictionary) -> void:
 if node is CanvasItem and not node.is_visible_in_tree(): return
 var node_name=String(node.name)
 if node.get_script()==preload("res://ui/card_face.gd") or node.get_script()==preload("res://ui/battle_feed.gd"): return
 if node_name=="KeyboardHint":
  out.hints+=battle_info_chars(node)
  return
 if node_name in INFO_BUDGET_SKIP_NAMES: return
 var inner=clips
 var inner_art=art or INFO_BUDGET_ART_PREFIXES.any(func(prefix):return node_name.begins_with(prefix))
 if node is Control:
  var rect=node.get_global_rect()
  var seen=battle_info_shown(rect,INFO_BUDGET_SCREEN) and clips.all(func(clip):return battle_info_shown(rect,clip))
  var chars=battle_info_chars(node)
  var control=node.mouse_filter==Control.MOUSE_FILTER_STOP and (node is BaseButton or node is Range or node is TextureRect)
  var path=String(root.get_path_to(node))
  # old covers the on-screen rect; new covers only the part left after every clip ancestor.
  var on_screen=rect.intersection(INFO_BUDGET_SCREEN)
  var shown=on_screen
  for clip in clips: shown=shown.intersection(clip)
  out.old.text+=chars;out.old.controls+=int(control)
  if seen: out.new.text+=chars;out.new.controls+=int(control)
  if inner_art and not art:
   out.old.art.append(path)
   if seen: out.new.art.append(path)
  if battle_info_draws(node) and not inner_art:
   if battle_info_empty_hit(node):
    battle_info_cover(on_screen,out.old.empty_grid)
    out.old.empty_nodes.append(path)
    if seen:
     battle_info_cover(shown,out.new.empty_grid)
     out.new.empty_nodes.append(path)
   elif node_name in INFO_BUDGET_BACKGROUND_NAMES:
    out.old.background.append(node_name)
    if seen: out.new.background.append(node_name)
   else:
    battle_info_cover(on_screen,out.old.grid)
    if seen:
     var own={}
     battle_info_cover(shown,own)
     out.new.grid.merge(own)
     if not own.is_empty(): out.new.nodes[path]=own.size()
  if node.clip_contents: inner=clips+[rect]
 for child in node.get_children(): battle_info_walk(root,child,inner,inner_art,out)

# A rect with area is shown when it overlaps the bound; a zero-size rect when its position lies in it.
static func battle_info_shown(rect: Rect2, bound: Rect2) -> bool:
 return rect.intersects(bound) if rect.has_area() else bound.has_point(rect.position)

static func battle_info_chars(node: Node) -> int:
 var text=""
 if node is Label or node is Button: text=node.text
 elif node is RichTextLabel: text=node.get_parsed_text()
 return RegEx.create_from_string("\\s").sub(text,"",true).length()

static func battle_info_text(node: Node) -> int:
 if node is CanvasItem and not node.is_visible_in_tree(): return 0
 var total=battle_info_chars(node)
 for child in node.get_children(): total+=battle_info_text(child)
 return total

# Draws content: text, a texture, a styled box, a flat colour, a button, a range, or a script _draw.
static func battle_info_draws(node: Control) -> bool:
 if node is Label or node is RichTextLabel: return battle_info_chars(node)>0
 if node is TextureRect: return node.texture!=null
 if node is BaseButton or node is Range or node is Panel or node is PanelContainer or node is ColorRect: return true
 return node.get_script()!=null and node.has_method("_draw")

# A hit area that draws nothing: a button whose current box is absent, StyleBoxEmpty, or a flat
# box with no visible fill, border or shadow, and which has no text, no icon or texture and no
# script _draw. Judged on the drawn content, never on the node name; it still counts as a control.
static func battle_info_empty_hit(node: Control) -> bool:
 if not node is BaseButton or node.get_script()!=null and node.has_method("_draw"): return false
 if node is TextureButton: return node.texture_normal==null and node.texture_pressed==null and node.texture_hover==null
 if battle_info_chars(node)>0 or node is Button and node.icon!=null: return false
 if node is Button and node.flat: return true
 var box=node.get_theme_stylebox("normal")
 if box==null or box is StyleBoxEmpty: return true
 if not box is StyleBoxFlat: return false
 var fill=box.draw_center and box.bg_color.a>0.0
 var border=box.border_color.a>0.0 and (box.border_width_left+box.border_width_top+box.border_width_right+box.border_width_bottom)>0
 var shadow=box.shadow_color.a>0.0 and box.shadow_size>0
 return not (fill or border or shadow)

static func battle_info_cover(rect: Rect2, grid: Dictionary) -> void:
 if rect.size.x<=0.0 or rect.size.y<=0.0: return
 for gx in range(floori(rect.position.x/8.0),ceili(rect.end.x/8.0)):
  for gy in range(floori(rect.position.y/8.0),ceili(rect.end.y/8.0)): grid[Vector2i(gx,gy)]=true
