extends RefCounted
const Game=preload("res://tests/game_fixture.gd")
const Copy=preload("res://core/action_copy.gd")
const Words=preload("res://data/log_words.gd")
const Localizer=preload("res://ui/localization.gd")

static func prepare_failure(g) -> void:
 g.state.pressure=73.12345
 var chance=g.cast_view(g.Cards.cast_profile(g,"fireball"))
 for attempt in range(100):
  var index=g.state.rng.magic
  if g._random_index("magic",g.B.CAST_ROLL_STEPS)>=chance.winning_rolls:
   g.state.rng.magic=index
   return

static func run(t) -> void:
 shared_rounds(t)
 log_words_guard(t)
 log_words_producers(t)
 log_words_catalog(t)
 log_words_saved(t)
 var g=Game.new(42)
 prepare_failure(g)
 var card=preload("res://tests/curse_cases.gd").give(g,"ease")
 var target=g.add_fixture("wrist",8.0)
 # Both mouth spells have the same profile. Select a real failure roll for this card.
 var profile=g.cast_view(g.Cards.cast_profile(g,"ease"))
 for attempt in range(100):
  var index=g.state.rng.magic
  if g._random_index("magic",g.B.CAST_ROLL_STEPS)>=profile.winning_rolls:
   g.state.rng.magic=index
   break
 var c=t.find_action(g,"card",{"uid":card.uid,"target":target.id},true)
 var before=g.export_snapshot()
 t.check(c.valid and g.dispatch(g.command(c.payload,g.state.version),g.state.version).ok and g._magic_failed,"LOG real failed spell commits its cost")
 var text=g.get_view().action_log.map(func(row):return row.text).reduce(func(a,b):return a+"\n"+b,"")
 t.check(text.contains("魔力撑隙") and text.contains("施法失败") and text.contains("卡牌留在手中") and text.contains("成功率%s%%" % Copy.number(profile.chance*100)),"LOG failure names the spell, chance and actual card destination")
 t.check(text.contains("消耗1能量、%s魔力" % Copy.number(c.mana_payment.mana)) and text.find("施法失败")<text.find("消耗") and text.count("消耗")==1,"LOG outcome precedes one accurately rounded payment")
 t.check(not text.contains("未产生法术效果") and not text.contains("不退回") and g.state.hand==before.hand and is_equal_approx(g.state.mana,before.mana-c.mana_payment.mana+floorf(c.mana_payment.mana*0.5)) and g.state.equipment==before.equipment,"LOG concise failure preserves half refund, cards and equipment")
 before=g.export_snapshot();g.get_view();g.get_view()
 t.check(g.state==before and not g.dispatch(g.command(c.payload,g.state.version-1),g.state.version-1).ok and g.state==before,"LOG viewing and stale requests do not add text or change state")

 var raw=[{"round":1,"text":"购买完成。","data":{"player_action":{"mana":10.03625,"temporary_mana":2.500001,"mana_source":"flask","cost":1}}}]
 var raw_before=raw.duplicate(true)
 text=Copy.view(raw).actions[0].text
 t.check(text=="购买完成。\n消耗1能量、2.5临时魔力、10魔瓶魔力。" and raw==raw_before,"LOG all payment pools use compact numbers without rounding the source")
 t.check(Copy.number(0)=="0" and Copy.number(12.5)=="12.5" and Copy.number(0.004)=="<0.1" and Copy.number(1.25)=="1.3" and Copy.number(-1.25)=="-1.3" and Copy.number(1.96)=="2","LOG zero, trailing decimals and tiny nonzero costs remain truthful")

 g=Game.new(42);g.state.wall="rough";g.state.wall_distance=0
 target=g.add_fixture("ankle",40.0,100.0)
 card=preload("res://tests/curse_cases.gd").give(g,"strain")
 c=t.find_action(g,"card",{"uid":card.uid,"target":target.id},true)
 var old=target.durability
 t.check(c.valid and g.dispatch(g.command(c.payload,g.state.version),g.state.version).ok,"LOG real equipment strike produces calculation and summary")
 var record=g.state.logs.filter(func(row):return row.data.has("action_result"))[0]
 text=g.get_view().action_log.filter(func(row):return row.id==g.state.logs.find(record))[0].text
 t.check(text.contains("点挣扎伤害") and text.contains("耐久%s → %s" % [Copy.number(old),Copy.number(g._equipment(target.id).durability)]) and not text.contains("×") and record.text.contains(g._formula(c.payload.preview)),"LOG sidebar shows actual typed damage while full record retains the exact formula")
 before=g.export_snapshot();var restored=Game.new(7)
 t.check(restored.restore_snapshot(before).ok and restored.get_view().action_log==g.get_view().action_log,"LOG restored history preserves summaries without recomputing old damage")

 g=Game.new(42);g.RelicEffects.gain(g,"ember_crystal")
 t.check(t.action(g,"attack",{"type":"fireball","enemy":g.state.enemies[0].id}).ok,"LOG real casting guarantee relic triggers")
 var relic_rows=g.get_view().action_log.filter(func(row):return row.actor==g.Relics.TYPES.ember_crystal.name)
 t.check(relic_rows.size()==1 and relic_rows[0].text.contains("必定成功") and not relic_rows[0].text.contains("不再触发"),"LOG relic result uses its own name without repeating its cooldown rule")

 g=Game.new(42);target=preload("res://tests/slip_motion_cases.gd").piece(g,"thigh_root");g.state.wall_distance=2
 t.check(t.action(g,"wall_move",{"direction":"toward"}).ok,"LOG actual movement produces passive equipment results")
 var motion=g.state.logs.filter(func(row):return row.data.has("passive_slip"))
 t.check(not motion.is_empty() and Copy.result(motion[0])==motion[0].data.passive_slip.summary and motion[0].text.length()>Copy.result(motion[0]).length(),"LOG passive movement keeps per-target formulas in the full record")

static func shared_rounds(t) -> void:
 var g=Game.new(42)
 for phase in ["battle","prepare","rest","prison","inspection"]:
  g.state.phase=phase;g.state.round=9;g.state.combat.turn=4;g.state.prison={"turn":7}
  var expected=7 if phase in ["prison","inspection"] else (4 if phase in ["prepare","rest"] else 9)
  g._emit("event","测试行动。",{"player_action":{"cost":1}})
  var saved=g.export_snapshot();var shown=g.View.run_header(g);var log=g.ActionCopy.view(g.state.logs).actions.back()
  t.check(shown.turn=="第%d回合" % expected and log.round==expected and g.state==saved,"ROUND header and recorded action agree without mutating phase clocks: "+phase)
 g=Game.new(42);g.state.round=3;g.state.combat.turn=3
 g._emit("event","战斗行动。",{"player_action":{"cost":1}})
 var past=g.state.logs.duplicate(true)
 g._finish_battle()
 t.check(t.action(g,"reward",{"type":"skip"}).ok and g.state.phase=="prepare" and g.display_round()==4,"ROUND preparation continues the session on the next player turn")
 t.check(g.get_view().run_header.turn=="第4回合" and g.get_view().action_log.back().round==4 and g.state.logs.slice(0,past.size())==past,"ROUND preparation entry logs current turn and preserves battle history")
 past=g.state.logs.duplicate(true)
 t.check(t.action(g,"end").ok and g.display_round()==5 and g.get_view().action_log.back().round==5 and g.state.logs.slice(0,past.size())==past,"ROUND next preparation turn advances header and new log only")
 var before=g.export_snapshot()
 t.check(not g.dispatch(g.command({"kind":"card","uid":"missing"},g.state.version),g.state.version).ok and g.state==before,"ROUND rejected action cannot rewrite historical round labels")
 g=Game.new(42);g.state.round=9;g.state.room="rest";g._start_rest()
 t.check(t.action(g,"rest_begin").ok and g.display_round()==1 and g.get_view().action_log.back().round==1,"ROUND rest starts its own turn one instead of retaining battle round nine")
 t.check(t.action(g,"end").ok and g.display_round()==2 and g.get_view().action_log.back().round==2,"ROUND second rest turn advances new log consistently")

# Domain: the reworded enemy, capture, pleasure and theft sentences and their words (data/log_words.gd).
static func log_words_guard(t) -> void:
 var g=Game.new(42)
 g._emit("event","另一句。",{"action_result":"乙停顿。","words":[["{who}<停顿>。","乙"]]})
 t.check(g.state.logs.back().data.has("words"),"WORDS spelling the shown action result are kept")
 # The refusal pushes an engine error on purpose; keep it out of the suite's count and output.
 OS.remove_logger(t.engine_errors);Engine.print_error_messages=false
 g._emit("event","甲停顿。",{"words":[["{who}<停顿>。","乙"]]})
 Engine.print_error_messages=true;OS.add_logger(t.engine_errors)
 var row=g.state.logs.back()
 t.check(row.text=="甲停顿。" and g.state.summary=="甲停顿。" and not row.data.has("words"),"WORDS that differ from the sentence are dropped, and the sentence stays")

# One real producer call; the appended row holding `expected` must carry words of these kinds.
static func logged(t, g, mark: int, expected: String, kinds: Array) -> void:
 var rows=g.state.logs.slice(mark).filter(func(row):return row.text==expected)
 t.check(rows.size()==1,"WORDS producer logs the sentence: %s, got %s" % [expected,g.state.logs.slice(mark).map(func(row):return row.text)])
 if rows.size()!=1: return
 var words=rows[0].data.get("words",[])
 var found=Words.split(words).filter(func(run):return run.kind!="").map(func(run):return run.kind)
 t.check(Words.plain(words)==expected and found==kinds,"WORDS spell the sentence with their kinds: %s, got %s" % [expected,found])

static func operate(g, e: Dictionary, intent: Dictionary) -> int:
 var mark=g.state.logs.size()
 g._execute_enemy_operation(e,intent,false)
 return mark

static func log_words_producers(t) -> void:
 var g=Game.new(42);var e=g.state.enemies[0];var who=e.name
 e.application_bonus=0;e.ritual=0
 var m=operate(g,e,{"kind":"pause"});logged(t,g,m,who+"停顿。",["who","act"])
 m=operate(g,e,{"kind":"debuff","effect":"weakness","turns":1});logged(t,g,m,who+"对你施加了「无力化」。",["who","act","power"])
 m=operate(g,e,{"kind":"charge","quantity_gain":1,"ritual_gain":3})
 logged(t,g,m,who+"获得1层「狂躁」，现有%d层。" % e.application_bonus,["who","act","num","power","num"])
 logged(t,g,m,who+"获得3点「仪式」，现有%d点。" % e.ritual,["who","act","num","power","num"])
 logged(t,g,m,who+"正在蓄力。",["who","act"])
 m=g.state.logs.size();g.EnemyPlans.end_turn(g,e);logged(t,g,m,who+"的「仪式」生效：施加数量＋%d，现为＋%d。" % [e.ritual,e.application_bonus],["who","power","num","num"])
 m=operate(g,e,{"kind":"bind_prepare"});logged(t,g,m,who+"正在准备捕缚。",["who"])
 m=operate(g,e,{"kind":"six_prepare"});logged(t,g,m,who+"展开了法阵。",["who"])
 m=g.state.logs.size();g._enemy_operation(e,{"kind":"tighten","text":"加固拘束具","delayed":false});logged(t,g,m,who+"加固落空：没有可加固的拘束具。",["who","act"])
 m=g.state.logs.size();g._enemy_operation(e,{"kind":"lock","text":"上锁","delayed":false});logged(t,g,m,who+"上锁落空：没有可上锁的拘束具。",["who","act"])
 m=g.state.logs.size();g.EnemyPlans.execute_tighten_budget(g,e,{"budget":2});logged(t,g,m,who+"共加固0档，其余2档落空：没有可用目标。",["who","act","num","num"])
 m=operate(g,e,{"kind":"tighten","target":"gone"});logged(t,g,m,who+"加固落空：原定目标已解除。",["who","act"])
 e.application_bonus=0
 m=operate(g,e,g.EnemyPlans.application(["rope"],1,1,1))
 var applied=g.state.logs.slice(m).filter(func(row):return row.data.has("installed_name"))
 t.check(applied.size()==1,"WORDS ordinary application installs one piece")
 if applied.size()==1: logged(t,g,m,who+"施加了"+applied[0].data.installed_name+"。",["who","act","gear"])
 g=Game.new(42);e=g.state.enemies[0];who=e.name
 var piece=g.add_fixture("wrist",4.0,10.0,false,0,"rope")
 m=operate(g,e,{"kind":"tighten","target":piece.id})
 logged(t,g,m,who+"加固了"+g._equipment_name(piece)+"，紧度升至%d档。" % g.tier(piece.durability,piece.maximum),["who","act","gear","num"])
 var belt=g.add_fixture("ankle",10.0,10.0,false,0,"belt")
 m=operate(g,e,{"kind":"tighten","target":belt.id});logged(t,g,m,who+"加固了"+g._equipment_name(belt)+"并上锁，耐久恢复至上限。",["who","act","gear","act"])
 m=operate(g,e,{"kind":"lock","target":belt.id});logged(t,g,m,who+"上锁落空：原定目标无法上锁。",["who","act"])
 var strap=g.add_fixture("thigh",4.0,10.0,false,0,"belt")
 m=operate(g,e,{"kind":"lock","target":strap.id});logged(t,g,m,who+"给"+strap.name+"上锁。",["who","gear","act"])
 var cuffs=g.add_fixture("fingers",10.0,10.0,false,0,"finger_cuffs")
 m=operate(g,e,{"kind":"tighten","target":cuffs.id});logged(t,g,m,who+"加固落空："+g._equipment_name(cuffs)+"无法加固。",["who","act","gear"])
 g=Game.new(42);e=g.state.enemies[0];who=e.name
 e.stolen_mana=0.0;g.state.flask_mana=0
 m=g.state.logs.size();g.ManaSmuggler.execute(g,e,"smuggler_steal");logged(t,g,m,who+"偷取落空：魔瓶是空的，改为多施加一件拘束具。",["who","act"])
 g=Game.new(42)
 m=g.state.logs.size();g.Pressure.gain(g,5.0,"测试来源");logged(t,g,m,"测试来源：快感＋%s。" % g.number(g.state.logs[m].data.gain),["num"])
 g.state.charge=2
 m=g.state.logs.size();var climax=g.Pressure.scripted_climax(g,"测试")
 logged(t,g,m,"高潮1次：魔力－%s，快感降至%s。蓄力2 → %d。" % [g.number(climax.mana_lost),g.number(g.state.pressure),g.state.charge],["num","num","num","num","num"])
 g=Game.new(42);g.state.room_encounters.entrance="drone_solo";g._start_battle();e=g.state.enemies[0];who=e.name
 m=g.state.logs.size();g.CaptureBind.apply_bind(g,e)
 var bound=g.state.logs.slice(m).filter(func(row):return row.data.get("guard_bind",{}).get("action","")=="apply")
 t.check(bound.size()==1 and bound[0].text.begins_with(who+"施加了捕缚，进度＋"),"WORDS capture application is reworded")
 if bound.size()==1: logged(t,g,m,bound[0].text,["who","act","num","num"])
 m=g.state.logs.size();g.CaptureBind.apply_bind(g,e);logged(t,g,m,who+"施加捕缚落空：同类捕缚已生效。",["who","act"])
 m=g.state.logs.size();g.CaptureBind.gain_bind(g,10.0,"测试来源")
 logged(t,g,m,"测试来源：捕缚进度＋%s，现为%s/100。" % [g.number(g.state.logs[m].data.guard_bind.value-g.state.logs[m].data.guard_bind.before),g.number(g.state.guard_bind.progress)],["num","num"])
 g=Game.new(42);e=g.state.enemies[0];g.add_fixture("eyes",4.0)
 m=g.state.logs.size();g._enemy_preparation(e,[["{who}正在<蓄力>。",e.name]])
 var hidden=g.state.logs.back()
 t.check(g.state.logs.size()==m+1 and hidden.text==e.name+"的行动已隐藏：视线受阻。" and not hidden.data.has("words"),"WORDS hidden preparation logs one sentence and stores none of it")

# Every words template written in core/ must be shown through its own catalog entry in both languages,
# so no wider pattern or older entry takes it over.
static func log_words_catalog(t) -> void:
 var quoted=RegEx.create_from_string("\"([^\"\\n]*\\{(?:who|gear|power|part|num[0-9]*|material|why|pose|from)\\}[^\"\\n]*)\"")
 var templates={}
 for file in DirAccess.get_files_at("res://core"):
  if file.get_extension()!="gd": continue
  for hit in quoted.search_all(FileAccess.get_file_as_string("res://core/"+file)): templates[hit.get_string(1)]=true
 t.check(templates.size()>=45,"WORDS templates are collected from core: %d" % templates.size())
 var cases=templates.keys().map(func(template):return [template])
 # Sentences that core composes from two clauses have one catalog entry of their own.
 cases.append(["{who}<施加>了捕缚，进度＋{num}，现为{num2}/100。","你被固定为{pose}。"])
 for climax in ["高潮","滑精"]: cases.append([climax+"{num}次：魔力－{num2}，快感降至{num3}。","蓄力{num} → {num2}。"])
 var marks=RegEx.create_from_string("<([^<>\\n]+)>")
 for locale in ["en_US","ja_JP"]:
  var l=Localizer.new()
  t.check(l.set_locale(locale) and l.diagnostics().is_empty(),"WORDS catalogs load without diagnostics "+locale)
  var catalog={}
  for entry in JSON.parse_string(FileAccess.get_file_as_string("res://assets/localization/legacy-"+locale+".json")).messages: catalog[entry.source]=entry.text
  for clauses in cases:
   var words=[];var args=[];var joined=""
   for template in clauses:
    var clause=[template]
    for at in range(template.count("{")):
     clause.append("A%d" % args.size());args.append(clause.back())
    words.append(clause);joined+=template
   var key=Words.key(joined)
   var expected=marks.sub(str(catalog.get(key,"")),"$1",true)
   for at in range(args.size()): expected=expected.replace("{p%d}" % at,args[at])
   # The charge clause only ever follows a climax clause; alone, an older wider entry reads it.
   if clauses==["蓄力{num} → {num2}。"]:
    t.check(catalog.has(key),"WORDS %s carries the clause entry: %s" % [locale,key])
    continue
   var shown=l.display(Words.plain(words))
   t.check(catalog.has(key) and shown==expected,"WORDS %s shows its own entry: %s -> %s" % [locale,key,shown])
 var named=Words.split([["{who}<加固>了{gear}。","甲","锁链"]])
 t.check(named.filter(func(run):return run.kind=="gear").map(func(run):return run.text)==["锁链"] and named.filter(func(run):return run.kind=="act").size()==1,"WORDS a name containing an action word stays one gear run")

static func log_words_saved(t) -> void:
 var g=Game.new(42)
 g._emit("event","旧记录。")
 g._emit_words([["{who}<停顿>。","甲"]])
 var restored=preload("res://tests/persistence_cases.gd").roundtrip(t,g,"log words")
 if restored==null: return
 var rows=restored.state.logs.slice(-2)
 t.check(not rows[0].data.has("words") and rows[0].text=="旧记录。" and rows[1].data.words==[["{who}<停顿>。","甲"]],"WORDS survive a save, and a record without them stays as it was")
