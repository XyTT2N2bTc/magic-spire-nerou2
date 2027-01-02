extends RefCounted
const Feedback=preload("res://ui/combat_feedback.gd")
const Queries=preload("res://ui/target_queries.gd")
const Motion=preload("res://ui/battle/battle_motion.gd")

static func run(t) -> void:
 await preload("res://tests/girl_sound_ui_cases.gd").run(t)
 await preload("res://tests/equipment_audio_ui_cases.gd").run(t)
 await grouped_feed(t)
 await live_feed(t)
 await capture_feed(t)
 await player_interactions(t)
 await step_motion(t)
 await step_force(t)
 await repeated_steps(t)
 await covers_nobody(t)
 await skip_restores(t)
 await reduced_motion(t)
 await changes_compare(t)
 await changes_open(t)
 await changes_merge(t)
 await changes_replace(t)
 await changes_stack(t)
 await changes_over_a_page(t)
 await changes_bind(t)
 await changes_press(t)
 await changes_seen_through(t)
 await changes_order(t)
 await changes_capture(t)
 await changes_still(t)
 await changes_languages(t)
 var ui=t.ui
 ui.restart(42);await t.frames()
 var before=ui.view
 var end=Queries.find(ui.view,"flow",{"kind":"end"})
 if end.is_empty(): end=ui.view.display_facts.filter(func(c):return c.payload.kind=="end")[0]
 ui.feedback_duration=0.2
 ui.command_router.emit(String(end.payload.get("kind","")),end)
 var committed=ui.game.export_snapshot()
 var presenter=ui.enemy_feedback
 t.check(is_instance_valid(presenter),"FEEDBACK enemy operation opens presentation")
 var steps=Feedback.steps(before,ui.view)
 t.check(steps.any(func(step):return step.kind=="apply" and step.title=="施加装备" and not step.slots.is_empty()),"FEEDBACK unified application retains its title and actual affected positions")
 t.check(steps.size()>=2 and steps[0].enemy_id!=steps[-1].enemy_id,"FEEDBACK different enemy instances shown in actual order")
 t.check(presenter.current.enemy_id==steps[0].enemy_id and presenter.heading.text==steps[0].actor+" · "+steps[0].title,"FEEDBACK compact banner shows only the current orange action title")
 var banner=presenter.find_child("EnemyActionBanner",true,false)
 t.check(banner.size.x<=400 and banner.size.y<=48 and banner.position.y<170 and banner.find_children("*","Label",true,false).size()==1,"FEEDBACK top banner has a single compact title with no detail or counter")
 t.check(presenter.actor!=null and presenter.actor==ui.layout.find_child("EnemyArt_"+steps[0].enemy_id,true,false),"FEEDBACK the portrait of the enemy that acts carries its step")
 var next=ui.view.display_facts.filter(func(c):return c.valid)[0]
 ui.command_router.emit(String(next.payload.get("kind","")),next)
 t.check(ui.game.export_snapshot()==committed,"FEEDBACK clicks cannot submit gameplay during presentation")
 await t.capture("ui-100-enemy-action.png")
 await t.frames()
 t.check(not is_instance_valid(ui.enemy_feedback) and ui.game.export_snapshot()==committed,"FEEDBACK sequence finishes without any extra game effect")
 t.check(Feedback.steps(ui.view,ui.view).is_empty(),"FEEDBACK re-render/save snapshot cannot replay history")
 before=ui.view
 end=ui.view.display_facts.filter(func(c):return c.payload.kind=="end")[0]
 ui.command_router.emit(String(end.payload.get("kind","")),end)
 committed=ui.game.export_snapshot()
 presenter=ui.enemy_feedback
 if is_instance_valid(presenter):
  presenter.find_child("SkipEnemyFeedback",true,false).pressed.emit()
 t.check(not is_instance_valid(ui.enemy_feedback) and ui.game.export_snapshot()==committed,"FEEDBACK skip affects display only")
 # Hidden preparation must remain hidden in the new overlay too.
 ui.restart(42);await t.frames()
 ui.game.add_fixture("eyes",4)
 for e in ui.game.state.enemies: e.stage=3;e.intent=ui.game._plan(e)
 ui.render();before=ui.view
 end=ui.view.display_facts.filter(func(c):return c.payload.kind=="end")[0]
 ui.command_router.emit(String(end.payload.get("kind","")),end)
 steps=Feedback.steps(before,ui.view)
 t.check(not steps.is_empty() and steps.all(func(step):return step.kind=="unseen"),"FEEDBACK blind preparation does not leak its action kind")
 ui.restart(43)
 t.check(not is_instance_valid(ui.enemy_feedback),"FEEDBACK new run clears old presentation")
 # Two operations from one guard stay separate, including a retargeted second lock.
 ui.restart(42,true,"guard");await t.frames()
 var a=ui.game.add_fixture("thigh",4);var b=ui.game.add_fixture("forearm",4)
 ui.game.state.enemies[0].intent={"kind":"guard_sequence","priority":false,"delayed":false,"text":"连续上锁","operations":[{"kind":"lock","target":a.id,"text":"上锁","delayed":false},{"kind":"lock","target":b.id,"text":"上锁","delayed":false}]}
 ui.render();before=ui.view
 ui.command_router.emit(String(ui.view.display_facts.filter(func(c):return c.payload.kind=="end")[0].payload.get("kind","")),ui.view.display_facts.filter(func(c):return c.payload.kind=="end")[0])
 steps=Feedback.steps(before,ui.view)
 t.check(steps.size()==2 and steps[0].enemy_id==steps[1].enemy_id and steps[0].key!=steps[1].key,"FEEDBACK guard's two operations retain separate sequence positions")
 t.check(steps[0].slots==["thigh"] and steps[1].slots==["forearm"],"FEEDBACK each operation points to its actual affected body part")
 await t.frames()
 # One formal batch is one step that carries every actual installation, not only its first log.
 await t.start_practice("Practice_trader_solo")
 before=ui.view
 ui.command_router.emit(String(ui.view.display_facts.filter(func(c):return c.payload.kind=="end")[0].payload.get("kind","")),ui.view.display_facts.filter(func(c):return c.payload.kind=="end")[0])
 steps=Feedback.steps(before,ui.view)
 var expected=[];var installed=0
 for log in ui.view.logs.slice(before.logs.size()):
  if log.data.has("enemy_action") and log.data.has("installed_name"): installed+=1
  for slot in log.data.get("enemy_action",{}).get("slots",[]):
   if slot not in expected: expected.append(slot)
 presenter=ui.enemy_feedback
 committed=ui.game.export_snapshot()
 t.check(expected.size()>=2 and steps.size()==1 and steps[0].slots==expected,"FEEDBACK one batch merges all actual affected body locations")
 t.check(is_instance_valid(presenter) and presenter.current.slots==expected and presenter.current.pieces==installed and installed>=2 and presenter.move==Motion.enemy_move("apply",installed,0),"FEEDBACK the batch lands once, with the force of every piece it put on")
 await t.frames()
 t.check(not is_instance_valid(ui.enemy_feedback) and ui.game.export_snapshot()==committed,"FEEDBACK batch presentation preserves committed state")
 ui.feedback_duration=0.04
 await t.frames()

# A real end of turn with the given intents (the last one goes to every enemy left over), stopped before its
# first frame: a check moves the clock itself, in seconds of a step. `speed` is the feedback speed (0 keeps a
# standard step). `seen` is taken before the turn.
static func held_turn(t, intents: Array, speed: float=0.0) -> Dictionary:
 var ui=t.ui
 var living=ui.game.state.enemies.filter(func(e):return not e.gone)
 for i in range(living.size()): living[i].intent=intents[mini(i,intents.size()-1)].duplicate(true)
 ui.render();await t.frames()
 ui.feedback_duration=speed if speed>0.0 else Motion.ENEMY_STEP
 var seen={"page":ui.layout.position,"arts":{},"layers":{}}
 for e in living:
  var art=ui.layout.find_child("EnemyArt_"+e.id,true,false)
  seen.arts[e.id]=[art.position,art.scale,art.pivot_offset];seen.layers[e.id]=ui.layout.enemies[e.id].z_index
 ui.command_router.emit("end",ui.view.display_facts.filter(func(c):return c.payload.kind=="end")[0])
 var presenter=ui.enemy_feedback
 if is_instance_valid(presenter): presenter.set_process(false)
 return {"presenter":presenter,"seen":seen,"committed":ui.game.export_snapshot()}

# A final application is a departure: it lands and the enemy leaves with that commit (core/enemy_plans.gd).
static func application(t, final: bool=false) -> Dictionary:
 return t.ui.game.EnemyPlans.application(["rope"],1,1,1,final)

# Everything a step moves, against the values from before the turn.
static func displaced(ui, seen: Dictionary) -> Array:
 var out=[]
 if ui.layout.position!=seen.page: out.append(["page",ui.layout.position])
 for id in seen.arts:
  var art=ui.layout.find_child("EnemyArt_"+id,true,false)
  if not is_instance_valid(art): continue
  if [art.position,art.scale,art.pivot_offset]!=seen.arts[id]: out.append([id,art.position,art.scale,art.pivot_offset])
  if ui.layout.enemies[id].z_index!=seen.layers[id]: out.append([id,"layer",ui.layout.enemies[id].z_index])
 return out

static func shaking(ui) -> int:
 return ui.impact_feedback.shake_pulses if is_instance_valid(ui.impact_feedback) else 0

static func swing(ui) -> float:
 return ui.impact_feedback.shake_amplitude if is_instance_valid(ui.impact_feedback) else 0.0

# An applied piece sends the portrait out, shakes once and brings everything back; a preparation rises in
# place; a tightening that finds only what cannot be tightened peeks out. Neither of the two shakes.
static func step_motion(t) -> void:
 var ui=t.ui;var still=ui.display_settings.reduced_card_motion
 ui.display_settings.reduced_card_motion=false
 var tighten={"kind":"tighten","text":"加固拘束具","delayed":false}
 for row in [["apply",application(t),""],["self",{"kind":"charge","text":"蓄力","delayed":false},""],["miss",tighten,"ankle_cuffs"],["tighten",tighten,"rope"]]:
  ui.restart(42,true,"guard");await t.frames()
  if row[2]!="": ui.game.add_fixture("ankle",4,10,row[2]=="ankle_cuffs",0,row[2])
  var turn=await held_turn(t,[row[1]]);var presenter=turn.presenter
  var tag="ENEMY MOTION "+row[0]+": "
  t.check(is_instance_valid(presenter) and presenter.queue.size()==1 and presenter.current.band==row[0],tag+"the real turn plays one step of this band")
  if not is_instance_valid(presenter) or presenter.current.band!=row[0]: presenter_done(ui);continue
  var art=presenter.actor;var home=turn.seen.arts[presenter.current.enemy_id]
  var move=Motion.enemy_move(row[0],presenter.current.pieces,0)
  presenter._process(Motion.ENEMY_HIT-0.01)
  t.check(shaking(ui)==0,tag+"nothing shakes before the portrait arrives")
  presenter._process(0.011)
  var hit=row[0] in ["apply","tighten"]
  t.check(shaking(ui)==(1 if hit else 0),tag+"the screen shakes once for a landed step and not at all otherwise")
  if hit:
   t.check(is_equal_approx(swing(ui),Motion.ENEMY_BANDS[row[0]].swing*Motion.ENEMY_FORCE),tag+"the shake swings as far as the band says, with no floor lifting it: "+str(swing(ui)))
   var swung=false;var deadline=Time.get_ticks_msec()+2000
   while shaking(ui)>0 and Time.get_ticks_msec()<deadline:
    await t.process_frame
    swung=swung or ui.layout.position!=turn.seen.page
   t.check(swung and ui.layout.position==turn.seen.page,tag+"the page swings and returns to the exact place")
  presenter._process(Motion.ENEMY_OUT-Motion.ENEMY_HIT)
  var gone=home[0]-art.position
  if row[0]=="self": t.check(gone.x==0.0 and gone.y>0.0 and art.scale.x>home[1].x,tag+"the portrait rises and grows in place with no horizontal way: "+str([gone,art.scale]))
  else: t.check(is_equal_approx(gone.x,move.forward) and gone.y==0.0 and art.scale==home[1],tag+"the portrait goes this band's way towards the hero and nowhere else: "+str([gone,move.forward]))
  if row[0]=="miss": t.check(gone.x>0.0 and gone.x<Motion.enemy_move("tighten",1,0).forward,tag+"a miss only peeks out: "+str(gone.x))
  presenter._process(Motion.ENEMY_HOLD+Motion.ENEMY_BACK)
  t.check(art.position==home[0] and art.scale==home[1],tag+"the portrait is home before the step ends")
  while is_instance_valid(ui.enemy_feedback): presenter._process(presenter.duration)
  t.check(displaced(ui,turn.seen).is_empty() and ui.game.export_snapshot()==turn.committed,tag+"afterwards portrait, layers and page equal the ones before bit for bit and no state changed: "+str(displaced(ui,turn.seen)))
 # The clock of a step runs at the feedback speed: the shake and the return fall at the same share of the step at a
 # fast and at a slow setting, and the portrait is home before the step ends.
 for speed in [0.8,1.8]:
  ui.restart(42,true,"guard");await t.frames()
  var paced=await held_turn(t,[application(t)],speed);var pace=paced.presenter
  var tag="ENEMY SPEED %.1f: " % speed
  var paced_ok=is_instance_valid(pace) and pace.current.band=="apply" and is_equal_approx(pace.duration,speed)
  t.check(paced_ok,tag+"the real turn plays an apply step at this speed")
  if not paced_ok: presenter_done(ui);continue
  var pace_art=pace.actor;var pace_home=paced.seen.arts[pace.current.enemy_id]
  var at=func(standard: float) -> float: return standard*speed/Motion.ENEMY_STEP
  pace._process(at.call(Motion.ENEMY_HIT)-0.01-pace.elapsed)
  t.check(shaking(ui)==0,tag+"nothing shakes before the portrait arrives")
  pace._process(0.02)
  t.check(shaking(ui)==1,tag+"the screen shakes once when the step lands, at its own share of the step")
  var home_at=at.call(Motion.ENEMY_OUT+Motion.ENEMY_HOLD+Motion.ENEMY_BACK)
  pace._process(home_at-0.02-pace.elapsed)
  t.check(pace_art.position!=pace_home[0],tag+"the portrait is still on its way just before it gets home")
  pace._process(0.02)
  t.check(pace_art.position.is_equal_approx(pace_home[0]) and pace_art.scale.is_equal_approx(pace_home[1]) and pace.index==0,tag+"the portrait is home before the step ends")
  presenter_done(ui)
  t.check(displaced(ui,paced.seen).is_empty() and ui.game.export_snapshot()==paced.committed,tag+"nothing stays displaced and no state changed")
 # An enemy whose final application lands leaves with that commit and has no portrait left: the hit of its step
 # still shakes the screen once, and the step moves nothing (core/enemy_plans.gd: a final application sets gone).
 ui.restart(42,true,"guard");await t.frames()
 var left_turn=await held_turn(t,[application(t,true)]);var left=left_turn.presenter
 var leavers=ui.game.state.enemies.filter(func(e):return e.gone)
 var left_ok=is_instance_valid(left) and left.current.band=="apply" and leavers.size()==1
 t.check(left_ok,"ENEMY LEAVING the final application lands and its enemy leaves with the same commit: "+str(leavers.size()))
 if left_ok:
  left._process(Motion.ENEMY_HIT+0.01)
  t.check(left.actor==null and shaking(ui)==1,"ENEMY LEAVING the step that lands shakes the screen once though its portrait is gone")
 presenter_done(ui)
 t.check(displaced(ui,left_turn.seen).is_empty(),"ENEMY LEAVING nothing stays displaced after the step of the enemy that left")
 ui.display_settings.reduced_card_motion=still;ui.feedback_duration=0.04;await t.frames()

static func presenter_done(ui) -> void:
 if is_instance_valid(ui.enemy_feedback): ui.enemy_feedback.finish()

# Every kind has a band with numbers, a band that hits needs a structured proof, a kind that stays in place goes
# out once its step changed a restraint, and several pieces in one step hit harder. The sentence of each record
# says the opposite, so reading it would fail here.
static func step_force(t) -> void:
 var bands=Motion.ENEMY_BANDS.keys()
 t.check(Feedback.MOVES.values().all(func(band):return band in bands) and bands.all(func(band):return band in Feedback.MOVES.values()),"ENEMY FORCE every kind names a band of the motion table and no band is unused")
 var worn={"body_groups":[{"slots":["neck","shoulder"],"targets":{"old":{"tier":1}}}]}
 var more={"body_groups":[{"slots":["neck","shoulder"],"targets":{"old":{"tier":1},"new":{"tier":1}}}]}
 var tighter={"body_groups":[{"slots":["neck","shoulder"],"targets":{"old":{"tier":2}}}]}
 var wrong=[]
 for row in [
  ["apply",[],{"equipment":"a","installed_name":"绳"},worn,"apply"],["apply",[],{},worn,"miss"],["apply",[],{"installed_name":"绳"},worn,"apply"],["carried_apply",[],{},more,"miss"],
  ["tighten",["thigh"],{},worn,"tighten"],["lock",["thigh"],{},worn,"lock"],["lock",[],{},worn,"miss"],["idle",[],{},worn,"miss"],
  ["bind_apply",[],{"guard_bind":{"action":"apply"}},worn,"bind"],["bind_apply",[],{},worn,"miss"],["capture",[],{},worn,"capture"],["debuff",[],{},worn,"apply"],
  ["smuggler_steal",[],{"flask_theft":{"amount":3}},worn,"apply"],["smuggler_steal",[],{},worn,"self"],["six_tease",[],{"temporary_curse":{"count":1}},worn,"apply"],["six_tease",[],{},more,"self"],
  ["assembly",[],{},more,"set"],["assembly",[],{},worn,"miss"],["install",["shoulder"],{},more,"apply"],["install",["ankle"],{},more,"miss"],
  ["detective_tighten",[],{},tighter,"apply"],["detective_tighten",[],{},worn,"self"],["unseen",[],{},more,"self"],["leave",[],{},worn,"self"],
  ["turn_install",[],{},worn,"apply"],["art_seal",[],{},worn,"lock"],["iron_restraints",[],{},more,"apply"],["iron_restraints",[],{},worn,"miss"],["iron_composite",[],{},more,"set"],["iron_composite",[],{},worn,"miss"],
  ["iron_recharge",[],{"iron_capture_equipment":{"installed":"a"}},worn,"apply"],["iron_recharge",[],{},more,"self"],["art_refill",[],{"installed_name":"绳"},worn,"apply"],["art_refill",[],{},more,"self"],
  ["charge",[],{"guard_bind":{"action":"gain"}},worn,"self"],["unseen",[],{"guard_bind":{"action":"gain"}},worn,"self"],["unseen",[],{"equipment":"a"},worn,"self"]]:
  var step=made_step(row[0],row[1],[row[2]],worn,row[3])
  if step.band!=row[4]: wrong.append([row[0],row[2],step.band,row[4]])
 t.check(wrong.is_empty(),"ENEMY FORCE a step lands on a structured proof alone and a kind outside the table follows whether restraints changed: "+str(wrong))
 var apply=Motion.ENEMY_BANDS.apply;var loads=[]
 for count in [1,2,apply.many,12]:
  var records=range(count).map(func(i):return {"equipment":"piece_%d" % i})
  records.append({"equipment":"piece_0","equipment_enchantment":"tough"})
  var step=made_step("apply",[],records,worn,worn)
  var move=Motion.enemy_move(step.band,step.pieces,0)
  loads.append([step.pieces,move.pulses,snappedf(move.swing/Motion.ENEMY_FORCE,0.001)])
 t.check(loads==[[1,1,apply.swing],[2,1,apply.swing+apply.per_piece],[apply.many,apply.many_pulses,apply.swing+apply.per_piece*(apply.many-1)],[12,apply.many_pulses,apply.most]],"ENEMY FORCE each piece after the first adds to the swing up to its cap, several shake twice, and a second record of one piece counts once: "+str(loads))
 # A step that names no piece counts the pieces its turn shows new, but never one that another record of the same
 # turn names, and a record names a composite by its root while the view shows the parts: the view-counted kinds
 # have no record of their own to name theirs.
 var view_before={"body_groups":[{"slots":["neck"],"targets":{"old":{"tier":1,"root_id":""}}}],"logs":[]}
 var view_after={"body_groups":[{"slots":["neck"],"targets":{"old":{"tier":1,"root_id":""},"new":{"tier":1,"root_id":""},"set_body":{"tier":1,"root_id":"set"},"set_belt":{"tier":1,"root_id":"set"}}}]}
 var installing={"text":"施加了","data":{"enemy_action":{"enemy_id":"probe","sequence":1,"kind":"install","actor":"probe","slots":["neck"]}}}
 var counts=[]
 for names in [[],["new"],["set"],["new","set"]]:
  var logs=[installing]+names.map(func(id):return {"text":"另一件","data":{"equipment":id}})
  counts.append(Feedback.steps(view_before,view_after.merged({"logs":logs})).map(func(step):return step.pieces))
 t.check(counts==[[3],[2],[1],[0]],"ENEMY FORCE a piece that another record of the turn names, itself or by the root of its composite, is not counted again by a step that names none: "+str(counts))
 # The same in real turns. A recharge that fits a device is an application. Then one enemy's two pieces are dodged
 # and it finds nothing to tighten, so the summary it writes is a step of its own, in the turn in which the other
 # enemy puts on a composite: the parts belong to the second enemy's step alone.
 var ui=t.ui;var played=func(shown):return shown.presenter.queue.map(func(step):return [step.kind,step.band,step.pieces]) if is_instance_valid(shown.presenter) else []
 ui.restart(42,true,"guard");await t.frames()
 var turn=await held_turn(t,[{"kind":"iron_recharge","text":"补充电量","delayed":false}])
 t.check(played.call(turn)==[["iron_recharge","apply",1]],"ENEMY FORCE a real recharge that fits a device goes out and lands: "+str(played.call(turn)))
 presenter_done(ui)
 ui.restart(42,true,"guard");await t.frames()
 ui.game._append_enemies([{"type":"guard","grade":1}]);ui.game.state.evasion=2
 var composite=ui.game.Guard.composite_or_reinforce(ui.game,ui.game.state.enemies[1])
 turn=await held_turn(t,[{"kind":"iron_restraints","count":2,"grade":2,"tier":2,"reinforce":1,"text":"皮革束缚","delayed":false},composite])
 var parts={}
 for body in ui.view.body_groups:
  for id in body.targets:
   if body.targets[id].root_id!="": parts[id]=true
 t.check(not parts.is_empty() and played.call(turn)==[["apply","miss",0],["iron_restraints","miss",0],["apply","apply",1]],"ENEMY FORCE in a real turn the parts of one enemy's composite do not land the empty step of another: "+str([parts.keys(),played.call(turn)]))
 presenter_done(ui);ui.feedback_duration=0.04;await t.frames()

static func made_step(kind: String, slots: Array, records: Array, before: Dictionary, after: Dictionary) -> Dictionary:
 var action={"enemy_id":"probe","sequence":1,"kind":kind,"actor":"probe","slots":slots}
 var logs=records.map(func(data):return {"text":"落空" if not data.is_empty() else "施加了拘束具","data":data.merged({"enemy_action":action})})
 return Feedback.steps(before.merged({"logs":[]}),after.merged({"logs":logs}))[0]

# Steps of one enemy in a row fade and take less time, another enemy starts at full force and length again, and
# the whole turn is over no later than steps of full length would be.
static func repeated_steps(t) -> void:
 var ui=t.ui;var still=ui.display_settings.reduced_card_motion
 # The changes on show have a length of their own (changes_open).
 ui.display_settings.reduced_card_motion=false;ui.display_settings.restraint_change_show=false
 ui.restart(42,true,"guard");await t.frames()
 var locks=["thigh","forearm","ankle"].map(func(slot):return {"kind":"lock","target":ui.game.add_fixture(slot,4).id,"text":"上锁","delayed":false})
 ui.game._append_enemies([{"type":"rope","grade":1}])
 var turn=await held_turn(t,[{"kind":"guard_sequence","priority":false,"delayed":false,"text":"连续上锁","operations":locks},application(t)])
 var presenter=turn.presenter
 t.check(is_instance_valid(presenter) and presenter.queue.map(func(step):return step.band)==["lock","lock","lock","apply"],"ENEMY REPEAT three operations of one enemy and one of the next are four steps")
 if not is_instance_valid(presenter) or presenter.queue.size()!=4: presenter_done(ui);ui.display_settings.restraint_change_show=true;return
 var ways=[0.0,0.0,0.0,0.0];var pulses=[0,0,0,0];var swings=[0.0,0.0,0.0,0.0];var lengths=[0.0,0.0,0.0,0.0];var hits=[];var clock=0.0
 while is_instance_valid(ui.enemy_feedback) and clock<20.0:
  var index=presenter.index;var due=presenter.hit_due
  if index<4:
   var art=presenter.actor;var home=turn.seen.arts[presenter.current.enemy_id][0]
   presenter._play((presenter.elapsed+0.01)*Motion.ENEMY_STEP/presenter.duration)
   ways[index]=maxf(ways[index],home.x-art.position.x)
   if due and not presenter.hit_due: hits.append(clock);pulses[index]+=shaking(ui);swings[index]=swing(ui)
  presenter._process(0.01);clock+=0.01
  if index<4: lengths[index]+=0.01
 var lock=Motion.ENEMY_BANDS.lock;var apply=Motion.ENEMY_BANDS.apply;var share=Motion.ENEMY_REPEAT.map(func(part):return part*Motion.ENEMY_FORCE)
 t.check(near(ways,[lock.forward*share[0],lock.forward*share[1],lock.forward*share[2],apply.forward*share[0]]) and near(swings,[lock.swing*share[0],lock.swing*share[1],lock.swing*share[2],apply.swing*share[0]]),"ENEMY REPEAT way and swing fall to the second and third share and the next enemy is back at full: "+str([ways,swings]))
 t.check(pulses==[1,1,1,1] and Motion.enemy_move("bind",1,0).pulses>1 and Motion.enemy_move("bind",1,1).pulses==1,"ENEMY REPEAT every step shakes once at most when it follows one of the same enemy: "+str(pulses))
 # A step is shortened by the share that weakens a second step; read from there, a longer ENEMY_REPEAT_STEP fails.
 var full=Motion.ENEMY_STEP;var short=Motion.ENEMY_STEP*Motion.ENEMY_REPEAT[1]
 t.check(near(lengths,[full,short,short,full],0.015),"ENEMY REPEAT a step right after one of the same enemy is as much shorter as a second step is weaker, and the next enemy takes a full step: "+str(lengths))
 var gaps=range(1,hits.size()).map(func(i):return hits[i]-hits[i-1])
 t.check(gaps.size()==3 and gaps.min()>=0.7 and clock<=Motion.ENEMY_STEP*4.55,"ENEMY REPEAT two shakes keep 0.7 seconds apart at standard speed and the turn never outlasts full steps: "+str([gaps,clock]))
 t.check(displaced(ui,turn.seen).is_empty() and ui.game.export_snapshot()==turn.committed,"ENEMY REPEAT nothing stays displaced after the last step")
 ui.display_settings.restraint_change_show=true
 ui.display_settings.reduced_card_motion=still;ui.feedback_duration=0.04;await t.frames()

static func near(a: Array, b: Array, within: float=0.01) -> bool:
 return a.size()==b.size() and range(a.size()).all(func(i):return absf(a[i]-b[i])<within)

# The last of three enemies goes out behind its neighbours; the first of four stops short of the hero.
static func covers_nobody(t) -> void:
 var ui=t.ui;var still=ui.display_settings.reduced_card_motion
 ui.display_settings.reduced_card_motion=false
 var idle={"kind":"idle","text":"停顿","delayed":false}
 for count in [3,4]:
  ui.restart(42);await t.frames()
  while ui.game.state.enemies.size()<count: ui.game._append_enemies([{"type":"rope","grade":1}])
  var acting=count-1 if count==3 else 0
  var turn=await held_turn(t,range(count).map(func(i):return application(t) if i==acting else idle))
  var presenter=turn.presenter;var tag="ENEMY ROW %d: " % count
  t.check(is_instance_valid(presenter) and presenter.queue.size()==count and presenter.queue[acting].band=="apply",tag+"every enemy plays its own step")
  if not is_instance_valid(presenter) or presenter.queue.size()!=count: presenter_done(ui);continue
  for i in range(acting): presenter._process(presenter.duration)
  presenter._process(Motion.ENEMY_OUT+0.01)
  var own=ui.layout.enemies[presenter.current.enemy_id];var art=presenter.actor.get_global_rect()
  var others=ui.layout.enemies.values().filter(func(group):return group!=own)
  if count==3:
   var crossed=others.filter(func(group):return group.get_child(0).get_global_rect().intersects(art))
   t.check(not crossed.is_empty() and others.size()==2 and others.all(func(group):return group.z_index>own.z_index),tag+"the portrait crosses a neighbour and every neighbour, with its intent and health, is drawn above it: "+str([crossed.size(),own.z_index]))
   t.check(own.get_child(0)==presenter.actor and presenter.actor.z_index==0,tag+"its own intent and health stay above its portrait")
  else:
   var limit=ui.layout.hero.get_global_rect().end.x+Motion.ENEMY_HERO_GAP
   var start=art.position.x+(turn.seen.arts[presenter.current.enemy_id][0].x-presenter.actor.position.x)*own.scale.x
   t.check(start>limit and start-presenter.move.forward<limit and is_equal_approx(art.position.x,limit),tag+"the front edge stops at the hero's picture and its gap although the full way is longer: "+str([start,art.position.x,limit]))
  presenter.finish()
  t.check(displaced(ui,turn.seen).is_empty() and ui.game.export_snapshot()==turn.committed,tag+"layers and places are back after the turn: "+str(displaced(ui,turn.seen)))
 ui.display_settings.reduced_card_motion=still;ui.feedback_duration=0.04;await t.frames()

# A real click on the button at the widest moment of the shake puts everything back before the click returns.
static func skip_restores(t) -> void:
 var ui=t.ui;var still=ui.display_settings.reduced_card_motion
 ui.display_settings.reduced_card_motion=false
 ui.restart(42);await t.frames()
 var turn=await held_turn(t,[application(t)]);var presenter=turn.presenter
 t.check(is_instance_valid(presenter),"ENEMY SKIP the real turn opens the presentation")
 if not is_instance_valid(presenter): return
 var skip=presenter.find_child("SkipEnemyFeedback",true,false);var banner=presenter.find_child("EnemyActionBanner",true,false)
 await t.process_frame
 t.check(skip.get_rect()==ui.battle_regions.skip_show and not skip.get_rect().intersects(banner.get_rect()),"ENEMY SKIP the button stands at its own place, clear of the title: "+str(skip.get_rect()))
 presenter._process(Motion.ENEMY_HIT+0.001)
 t.check(shaking(ui)==1,"ENEMY SKIP the step shakes before the click")
 if shaking(ui)==0: presenter.finish();ui.display_settings.reduced_card_motion=still;return
 var layer=ui.impact_feedback
 layer.shake_tween.pause();layer.shake_tween.custom_step(layer.shake_step)
 var away=displaced(ui,turn.seen)
 t.check(is_equal_approx(ui.layout.position.x-turn.seen.page.x,layer.shake_amplitude) and away.size()>=3,"ENEMY SKIP the click comes while page, portrait and layers are all displaced: "+str(away))
 var point=skip.get_global_rect().get_center()
 for pressed in [true,false]: t.root.push_input(preload("res://tests/impact_feedback_ui_cases.gd").pointer_event(point,pressed),true)
 t.check(not is_instance_valid(ui.enemy_feedback) and displaced(ui,turn.seen).is_empty() and layer.shake_pulses==0,"ENEMY SKIP place, size, layer and page are exact again within the same frame: "+str(displaced(ui,turn.seen)))
 await t.frames(12,false)
 t.check(displaced(ui,turn.seen).is_empty() and ui.game.export_snapshot()==turn.committed,"ENEMY SKIP nothing moves again afterwards and no state changed")
 # Touch layout: the button hides no part of the title that is still there (its size is checked in display_ui_cases).
 var desk=ui.battle_regions;var Metrics=preload("res://ui/battle/battle_metrics.gd")
 ui.restart(42);await t.frames()
 ui.battle_regions=Metrics.regions(desk.canvas,Metrics.tokens(Metrics.dp_per_logical(1080,405)))
 presenter=(await held_turn(t,[application(t)])).presenter
 await t.process_frame
 skip=presenter.find_child("SkipEnemyFeedback",true,false);banner=presenter.find_child("EnemyActionBanner",true,false)
 t.check(ui.battle_regions.coarse and not skip.get_rect().intersects(banner.get_rect()),"ENEMY SKIP the touch button leaves the title readable: "+str([skip.get_rect(),banner.get_rect()]))
 presenter.finish();ui.battle_regions=desk;ui.render(ui.view)
 ui.display_settings.reduced_card_motion=still;ui.feedback_duration=0.04;await t.frames()

# With reduced motion the acting enemy gets a still outline for its whole step, of the same length, and
# neither portrait nor page moves.
static func reduced_motion(t) -> void:
 var ui=t.ui;var still=ui.display_settings.reduced_card_motion
 ui.display_settings.reduced_card_motion=true
 ui.restart(42);await t.frames()
 var turn=await held_turn(t,[application(t)]);var presenter=turn.presenter
 t.check(is_instance_valid(presenter) and presenter.current.band=="apply","ENEMY STILL the real turn plays a step that would hit")
 if not is_instance_valid(presenter): ui.display_settings.reduced_card_motion=still;return
 var art=ui.layout.find_child("EnemyArt_"+presenter.current.enemy_id,true,false)
 var drawn=presenter.outline;var moved=[]
 t.check(drawn.has_area() and (presenter.get_global_transform()*drawn).is_equal_approx(art.get_global_rect()),"ENEMY STILL the outline surrounds the enemy that acts: "+str(drawn))
 for i in range(int((Motion.ENEMY_STEP-0.01)/0.02)):
  presenter._process(0.02)
  if not displaced(ui,turn.seen).is_empty() or shaking(ui)>0 or presenter.outline!=drawn: moved.append(displaced(ui,turn.seen))
 t.check(moved.is_empty() and presenter.index==0,"ENEMY STILL nothing moves, grows or shakes and the outline stays as it is to the end of the step: "+str(moved.slice(0,2)))
 presenter._process(0.03)
 t.check(presenter.index==1 and presenter.outline!=drawn,"ENEMY STILL the step takes its ordinary length and its outline goes with it")
 presenter.finish()
 t.check(not presenter.outline.has_area() and ui.game.export_snapshot()==turn.committed,"ENEMY STILL the end leaves no outline and no state change")
 ui.display_settings.reduced_card_motion=still;ui.feedback_duration=0.04;await t.frames()

static func grouped_feed(t) -> void:
 var ui=t.ui;ui.restart(42);await t.frames()
 var feed=ui.battle_feed;feed.clear()
 var action={"enemy_id":"circle_a","sequence":1,"kind":"apply","actor":"小型魔法阵"}
 var logs=[]
 for item in ["手腕皮带","堵嘴胶带","手指细绳","脚踝绳索"]:
  logs.append({"kind":"event","text":"小型魔法阵施加了"+item+"。","data":{"enemy_action":action,"installed_name":item}})
 logs.append({"kind":"event","text":"仪式生效","data":{"enemy_action":action,"ritual":{"gain":3,"bonus":6}}})
 logs.append({"kind":"event","text":"第3回合：你先行动。","data":{"round_start":{"round":3,"order_text":"你先行动","visible_intents":true}}})
 var next=logs[0].duplicate(true);logs.append(next)
 next=next.duplicate(true);next.data.enemy_action.sequence=2;logs.append(next)
 next=next.duplicate(true);next.data.enemy_action.enemy_id="circle_b";logs.append(next)
 var original=logs.duplicate(true)
 feed.enqueue({"logs":[]},{"logs":logs})
 t.check(feed.pending.size()==6 and feed.pending[0].items.size()==4 and logs==original,"FEED only consecutive installs from one exact action merge; full history remains intact")
 feed.release_remaining();feed.set_process(false)
 feed._process(0.23)
 var first=feed.rows[0]
 t.check(first.label.text.replace("\n","、")=="小型魔法阵施加了 4 件拘束具、手腕皮带、堵嘴胶带、手指细绳、脚踝绳索" and first.label.text.ends_with("\n脚踝绳索") and feed.rows[1].label.text.contains("累计 +6"),"FEED grouped names wrap at item boundaries and cumulative ritual bonus retains its meaning")
 t.check(first.node.size.y>feed.MIN_ROW_HEIGHT and first.node.get_global_rect().encloses(first.label.get_global_rect()) and first.node.get_rect().end.y<feed.rows[1].node.position.y,"FEED multiline result fits and clears the next row")
 var entering_y=first.node.position.y
 feed._process(0.09)
 t.check((first.node.position.y<entering_y or ui.display_settings.reduced_card_motion) and first.node.get_rect().end.y<feed.rows[1].node.position.y,"FEED grouped rows slide together without crossing")
 feed._process(0.14)
 feed._process(0.21)
 t.check(feed.rows[2].label.text=="第 3 回合 · 你先行动","FEED turn marker uses the committed round and order")
 if "ui-grouped-battle-feed.png" in t.screenshots:
  await RenderingServer.frame_post_draw
  var area=Rect2i(first.node.get_global_rect().merge(feed.rows[2].node.get_global_rect()).grow(4))
  t.check(t.root.get_texture().get_image().get_region(area).save_png("res://build/ui-grouped-battle-feed.png")==OK,"FEED grouped preview capture")
 for i in range(8):
  var long_row={"kind":"event","text":"甲乙丙丁戊己庚辛壬癸".repeat(7),"data":{}}
  logs.append(long_row)
 feed.enqueue({"logs":original},{"logs":logs})
 for i in range(logs.size()): feed._process(0.23)
 t.check(feed.rows.size()<feed.MAX_ROWS and feed.rows[0].node.position.y>=feed.entry.size.y+4 and feed.rows.back().node.get_meta("log_id")==logs.size()-1,"FEED tall rows evict the oldest whole results and retain the newest")
 for i in range(1,feed.rows.size()):
  t.check(feed.rows[i-1].node.get_rect().end.y<feed.rows[i].node.position.y,"FEED wrapped rows do not overlap")

static func live_feed(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames()
 var feed=ui.battle_feed
 var untouched=ui.game.export_snapshot()
 t.check(is_instance_valid(feed) and feed.rows.is_empty() and feed.pending.is_empty(),"FEED fresh battle never replays startup history")
 ui.render();await t.frames()
 t.check(ui.battle_feed==feed and feed.rows.is_empty() and ui.game.export_snapshot()==untouched,"FEED ordinary redraw reuses the presenter without creating records")
 var before=ui.view
 ui.feedback_duration=1.3
 var end=Queries.find(ui.view,"flow",{"kind":"end"})
 ui.command_router.emit("end",end)
 var committed=ui.game.export_snapshot()
 var presenter=ui.enemy_feedback
 presenter.set_process(false);feed.set_process(false)
 var expected=[]
 for i in range(before.logs.size(),ui.view.logs.size()):
  var log=ui.view.logs[i]
  if (log.kind!="mechanical" or log.data.has("enemy_action")) and ui.game.ActionCopy.result(log).strip_edges()!="": expected.append(i)
 t.check(not expected.is_empty() and feed.seen_end==ui.view.logs.size(),"FEED actual committed events enter the queue once")
 var first=presenter.current.key
 for i in range(expected.size()): feed._process(0.23)
 t.check(feed.pending.any(func(event):return event.key!="" and event.key!=first) and feed.rows.all(func(row):return Feedback.enemy_key(ui.view.logs[row.node.get_meta("log_id")].data.get("enemy_action",{})) in ["",first]),"FEED upcoming enemy results stay hidden until their presentation step")
 presenter.finish()
 for i in range(expected.size()): feed._process(0.23)
 t.check(feed.pending.is_empty() and not feed.rows.is_empty() and feed.rows.size()<=mini(feed.MAX_ROWS,expected.size()),"FEED skip releases each remaining result and retains at most six rows")
 var actual=feed.rows.map(func(row):return int(row.node.get_meta("log_id")))
 t.check(actual==expected.slice(-actual.size()) and feed.rows.all(func(row):return row.label.text==row.node.get_meta("full_text") and not row.label.text.is_empty()),"FEED repeated and distinct events retain exact committed order and text")
 t.check(feed.position.x>=1280 and feed.position.x+feed.size.x<=1600 and feed.position.y+feed.size.y<410 and feed.mouse_filter==Control.MOUSE_FILTER_IGNORE,"FEED stays at the battlefield right edge above enemy nameplates without intercepting target input")
 var ids=actual.duplicate()
 ui.render();await t.frames(2,false)
 feed.enqueue(before,ui.view)
 t.check(feed.pending.is_empty() and feed.rows.map(func(row):return int(row.node.get_meta("log_id")))==ids,"FEED duplicate delivery and redraw cannot enqueue old events")
 await t.capture("ui-battle-live-feed.png")
 feed._process(feed.HOLD+feed.FADE+0.1)
 t.check(feed.rows.is_empty() and feed.entry.is_visible_in_tree() and feed.entry.text!="≡" and ui.game.export_snapshot()==committed,"FEED faded rows leave the last icon and never modify committed state")
 await press(t,"OpenBattleLog");await t.frames()
 t.check(ui.show_log and ui.find_child("InformationDrawer",true,false)!=null and ui.game.export_snapshot()==committed,"FEED native icon click opens the existing read-only action history")
 await t.close_information()
 ui.restart(43);await t.frames()
 t.check(feed.rows.is_empty() and feed.pending.is_empty() and feed.entry.text=="≡","FEED restart clears rows, queued events and retained icon")
 ui._return_home();await t.frames()
 t.check(not feed.visible and feed.pending.is_empty(),"FEED home hides the feed and clears pending presentation")

static func capture_feed(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames()
 await t.start_practice("Practice_guard")
 var enemy=ui.game.state.enemies[0]
 ui.game.state.guard_bind={"progress":100.0,"sources":{"guard":{"enemy":enemy.id,"energy":0}}}
 enemy.intent={"kind":"capture","text":"执行收押 · 可打断","delayed":false}
 ui.render();await t.frames()
 var before=ui.view
 t.check(await t.click("end",{},false),"FEED capture uses the real end-turn action")
 var committed=ui.game.export_snapshot()
 var feed=ui.battle_feed
 t.check(ui.view.phase=="captured" and is_instance_valid(ui.enemy_feedback) and feed.visible and feed.seen_end==ui.view.logs.size(),"FEED final enemy results survive the capture phase transition")
 ui.enemy_feedback.finish();feed.set_process(false)
 for i in range(ui.view.logs.size()-before.logs.size()): feed._process(0.23)
 t.check(not feed.rows.is_empty() and feed.rows.any(func(row):return ui.view.logs[row.node.get_meta("log_id")].data.has("enemy_action")) and ui.game.export_snapshot()==committed,"FEED committed capture results remain readable after skipping the presentation")
 ui.render();await t.frames(2,false)
 t.check(feed.visible and not feed.rows.is_empty(),"FEED capture-screen redraw preserves pending final results")
 feed._process(feed.HOLD+feed.FADE+0.1)
 t.check(not feed.visible and feed.rows.is_empty() and ui.game.export_snapshot()==committed,"FEED terminal results fade before hiding their history entry")
 # The capture illustration is a read-only acknowledgement before intake actions.
 if ui.find_child("PrisonCaptureIntroContinue",true,false)!=null:
  await press(t,"PrisonCaptureIntroContinue");await t.frames()
  t.check(ui.game.export_snapshot()==committed,"FEED acknowledging capture artwork preserves the committed battle result")
 t.check(await t.click("prison",{"action":"enter"}) and ui.view.phase=="prison" and not feed.visible and feed.pending.is_empty(),"FEED entering the cell clears the battle-only presenter")

static func press(t, name: String) -> void:
 var button=t.ui.find_child(name,true,false)
 t.check(button!=null,"INTERACTION visible entry "+name)
 if button==null: return
 var point=button.get_global_rect().get_center()
 await t.move_mouse(point);await t.mouse_button(point,MOUSE_BUTTON_LEFT,true);await t.mouse_button(point,MOUSE_BUTTON_LEFT,false)

static func player_interactions(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames()
 # Self-faced cards always draw bound-side (core/card_effects.gd::has_escape_target).
 t.check(ui.view.hand.all(func(c):return ui.card_buttons[c.uid].free_face==not ui.game.Cards.Rules.SPECS[c.type].has("self_faces")),"DRAW UI empty body draws cards free-side except self-faced cards")
 var card=ui.game.state.hand.filter(func(c):return c.type=="slip")[0]
 var uid=card.uid
 await t.flip(uid);ui.render();await t.frames()
 t.check(not ui.card_buttons[uid].free_face,"DRAW UI right-click choice survives ordinary redraw")
 var target=ui.game.add_fixture("ankle",4)
 ui.game.state.hand.erase(card);ui.game.state.draw.append(card);ui.game._draw(1)
 ui.render();await t.frames()
 t.check(not ui.card_buttons[uid].free_face,"DRAW UI actual redraw chooses bound face when escape target exists")
 var previous=ui.view
 var c=Queries.select(ui.view,"card",{"uid":uid,"target":target.id})[0]
 await t.play_body_card(uid,"ankle",c.key)
 t.check(ui.find_child("PlayerActionFeedback",true,false)!=null and Feedback.equipment_changes(previous,ui.view).any(func(row):return row.text=="已解除"),"FEEDBACK actual escape drag immediately reports removal")
 var committed=ui.game.export_snapshot();ui.render();await t.frames()
 t.check(ui.find_child("PlayerActionFeedback",true,false)==null and ui.game.export_snapshot()==committed,"FEEDBACK redraw neither replays old player feedback nor changes state")
 ui.restart(42,true,"equipment");await t.frames()
 ui.game.state.equipment=[]
 ui.game.add_fixture("forearm",10,10,false,0,"tape")
 ui.render();await t.frames()
 t.check(await t.click("posture",{"dest":"sit","wall":false}),"POSTURE rest sits through the formal action before the wall ascent check")
 var ordinary=t.action_button("Posture_stand","node")
 var wall=t.action_button("Posture_stand_wall","node")
 t.check(wall!=null and ordinary!=null,"POSTURE rest wall ascent appears beside the matching normal option")
 var left=ui.view.rest_left
 t.action_button("Posture_stand_wall","node");await press(t,"Posture_stand_wall")
 t.check(ui.view.posture=="stand" and ui.view.rest_left==left,"POSTURE rest wall ascent preserves the current rest turn")
 await t.capture("ui-101-installed-tool-and-feedback.png")
 ui.restart(42);await t.frames()

# --- The changes on show after the last step (docs/spec/release-interface.md「拘束变化演出」). Every situation is a
# real end of turn of held_turn, and the checks move the clock, so a second here is a second at standard speed.

const Keys=preload("res://tests/keyboard_ui_cases.gd")
const Touch=preload("res://tests/touch_ui_cases.gd")
const Body=preload("res://tests/body_layout_ui_cases.gd")
const Changes=preload("res://ui/battle/restraint_changes.gd")
const IDLE={"kind":"idle","text":"停顿","delayed":false}

# `count` rope pieces of one enemy, on `slot` when given; never a link, so a piece is a frame.
static func ropes(t, count: int=1, slot: String="") -> Dictionary:
 var plan=t.ui.game.EnemyPlans.application(["rope"],1,1,count).merged({"allow_links":false},true)
 if slot!="": plan.slot=slot
 return plan

# One given piece on the wrist, in the shape the detective puts on its zip tie (core/succubus_detective.gd).
static func wrist_piece(t, template: String, layer: int=-1) -> Dictionary:
 return {"kind":"install","template":template,"slot":"wrist","point":"","grade":1,"tier":2,"variant":0,"locked":false,"layer":layer,"source":t.ui.game.state.enemies[0].id,"delayed":false,"text":"施加拘束具"}

static func worn_ids(ui) -> Array:
 return ui.game.state.equipment.map(func(e):return String(e.id))

static func show_picker(ui) -> Control:
 return ui.find_child("RestraintPicker",true,false)

# Plays the steps of a held turn at their own length up to the show; false when the turn ends without one.
static func to_show(ui) -> bool:
 var clock=0.0
 while is_instance_valid(ui.enemy_feedback) and ui.enemy_feedback.shown<0.0 and clock<20.0:
  ui.enemy_feedback._process(0.02);clock+=0.02
 return is_instance_valid(ui.enemy_feedback) and show_picker(ui)!=null

static func show_at(ui, at: float) -> void:
 ui.enemy_feedback._process(at-ui.enemy_feedback.shown)

# Plays what is left of a held turn: how often the picker came up, how long it stood, and the whole time.
static func play_out(ui) -> Dictionary:
 var out={"opened":0,"show":0.0,"clock":0.0};var open=false
 while is_instance_valid(ui.enemy_feedback) and out.clock<20.0:
  var now=show_picker(ui)!=null
  if now: out.show+=0.02
  if now and not open: out.opened+=1
  open=now
  ui.enemy_feedback._process(0.02);out.clock+=0.02
 return out

static func show_frames(picker) -> Dictionary:
 var out={}
 for frame in picker.find_children("RestraintFrame_*","",true,false): out[String(frame.name).trim_prefix("RestraintFrame_")]=frame
 return out

static func frame_art(frame: Control) -> Control:
 return frame.get_node("RestraintFrameArt")

# Frame id -> what its tag says; a frame without a tag is left out.
static func show_words(picker) -> Dictionary:
 var out={};var frames=show_frames(picker)
 for id in frames:
  var word=frames[id].find_child("RestraintChangeWord",true,false)
  if word!=null: out[id]=word.text
 return out

static func show_lines(picker) -> Array:
 return picker.find_child("RestraintChangePlate",true,false).find_children("*","Label",true,false).map(func(line):return line.text)

static func show_rects(picker) -> Dictionary:
 var frames=show_frames(picker);var out={}
 for id in frames: out[id]=frames[id].get_global_rect()
 return out

# Lying down she acts last, so the enemies act once in a commit, with the intents of held_turn: a hogtie put on in
# a round she opened makes her last in the next one and brings a second round into the same commit.
static func acts_last(ui) -> void:
 ui.game.state.posture="lie";ui.game.state.order="last"

# What counts as a change, and for which frames: pairs of real projections, each differing by one thing.
static func changes_compare(t) -> void:
 var ui=t.ui;Body.empty_body(t);var g=ui.game
 var loose=g.add_fixture("thigh",4);var tight=g.add_fixture("forearm",8);var locked=g.add_fixture("ankle",8,10,true)
 var base=g.get_view();var faults=[]
 var compare=func(name: String, change: Callable, wanted: Dictionary, from: Dictionary) -> void:
  change.call()
  var found=Changes.between(from,g.get_view());var hows={}
  for id in found.get("frames",{}): hows[id]=found.frames[id].how
  if hows!=wanted or found.is_empty()!=wanted.is_empty(): faults.append([name,hows])
 var piece=func(id: String) -> Dictionary: return g._equipment(id)
 compare.call("nothing",func():pass,{},base)
 compare.call("unlocked",func():piece.call(locked.id).locked=false,{locked.id:"unlock"},base)
 compare.call("locked",func():piece.call(locked.id).locked=true;piece.call(tight.id).locked=true,{tight.id:"lock"},base)
 compare.call("tightened",func():piece.call(tight.id).locked=false;piece.call(loose.id).durability=8.0,{loose.id:"tighten"},base)
 compare.call("loosened",func():piece.call(loose.id).durability=4.0;piece.call(tight.id).durability=3.0,{tight.id:"loosen"},base)
 compare.call("durability alone",func():piece.call(tight.id).durability=7.0,{},base)
 compare.call("durability beside a lock",func():piece.call(loose.id).locked=true,{tight.id:"",loose.id:"lock"},base)
 compare.call("gone",func():piece.call(loose.id).locked=false;piece.call(tight.id).durability=8.0;g.state.equipment.erase(piece.call(loose.id)),{loose.id:"gone"},base)
 var crotch=g._install_special("crotch_rope_low","special_3_a");var wrist=g.add_fixture("wrist",8)
 var before=g.get_view();var link=g._install_link(crotch.id,wrist.id,8,"fixture");var added={}
 for body in g.get_view().body_groups:
  if Changes.Queries.equipment_entries(body).has(link.id): added[Changes.Queries.link_frame_id(link.id,String(body.id))]="new"
 var ends=added.size()
 compare.call("both ends of a link",func():pass,added,before)
 before=g.get_view();var root=g._install_assembly("leg","upper","fixture",2,2);added={}
 for part in root.components: added[String(part.id)]="new"
 compare.call("every part of a composite",func():pass,added,before)
 t.check(faults.is_empty() and added.size()>=2 and ends==2,"CHANGES compare: a piece more or less, a lock, and a tier are changes of their own frame, durability alone is none: "+str(faults))
 ui.restart(42);await t.frames()

# The show opens once, after the last step, as the body was; then the new pieces come and what stayed goes back; it
# leaves the page as it was. Nearest counterexamples, each ending on the ordinary closing title: a preparation, a
# tightening with nothing to tighten, a turn whose end gives a piece durability within its tier. Boundary: switched
# off, the same two pieces are not shown.
static func changes_open(t) -> void:
 var ui=t.ui;var still=ui.display_settings.reduced_card_motion;ui.display_settings.reduced_card_motion=false
 var tighten={"kind":"tighten","text":"加固拘束具","delayed":false}
 Body.empty_body(t);var kept=String(ui.game.add_fixture("thigh",4).id)
 var turn=await held_turn(t,[ropes(t,2),IDLE]);var added=worn_ids(ui).filter(func(id):return id!=kept)
 var opened=to_show(ui);t.check(opened and added.size()==2,"CHANGES open: two pieces of one enemy open the show after the last step: "+str([opened,added]))
 if opened:
  var picker=show_picker(ui);var frames=show_frames(picker);var ids=frames.keys();ids.sort();var wanted=added+[kept];wanted.sort()
  show_at(ui,Motion.CHANGE_IN)
  var start=[picker.modulate.a,frame_art(frames[kept]).modulate.a]+added.map(func(id):return frame_art(frames[id]).scale.x)
  show_at(ui,Motion.CHANGE_IN+Motion.CHANGE_BEFORE+Motion.change_span(2))
  var end=[picker.modulate.a,frame_art(frames[kept]).modulate.a]+added.map(func(id):return frame_art(frames[id]).scale.x)
  t.check(ids==wanted and near(start,[1.0,1.0,0.0,0.0]) and near(end,[1.0,Motion.CHANGE_DIM,1.0,1.0]),"CHANGES open: first the body as it was, then two new frames while the one that stayed goes back: "+str([ids,start,end]))
  t.check(show_words(picker)=={added[0]:"新增",added[1]:"新增"} and show_lines(picker)==["拘束变化","新增 2 件"],"CHANGES open: only the new frames say so, and the plate counts them: "+str([show_words(picker),show_lines(picker)]))
  var past=ui.enemy_feedback.shown;var rest=play_out(ui)
  t.check(rest.opened==1 and past+rest.clock>=2.2 and past+rest.clock<=2.94,"CHANGES open: one page stands for 2.2 to 2.9 seconds at standard speed: "+str(past+rest.clock))
  t.check(show_picker(ui)==null and displaced(ui,turn.seen).is_empty() and ui.game.export_snapshot()==turn.committed,"CHANGES open: it goes by itself and neither page nor state keeps a trace")
 for row in [["preparation",{"kind":"charge","text":"蓄力","delayed":false},"",0],["nothing to tighten",tighten,"ankle_cuffs",0],["durability alone",IDLE,"rope",1],["switched off",ropes(t,2),"",2]]:
  Body.empty_body(t)
  var piece=ui.game.add_fixture("ankle",5 if row[3]==1 else 9,10,row[2]=="ankle_cuffs",0,row[2]) if row[2]!="" else {}
  if row[3]==1: ui.game.EquipmentEnchantments.attach(ui.game,ui.game._equipment(piece.id),"tighten","fixture")
  ui.display_settings.restraint_change_show=row[0]!="switched off"
  turn=await held_turn(t,[row[1],IDLE]);var steps=ui.enemy_feedback.queue.size()
  var happened=[worn_ids(ui).size()-(0 if piece.is_empty() else 1),0 if piece.is_empty() else int(ui.game._equipment(piece.id).durability==7.0)]
  var seen=play_out(ui)
  t.check(happened==([2,0] if row[3]==2 else [0,row[3]]) and seen.opened==0 and seen.clock<=Motion.ENEMY_STEP*(steps+0.55)+0.05 and ui.game.export_snapshot()==turn.committed,"CHANGES open: %s opens nothing and the turn closes as ever: " % row[0]+str([happened,seen,steps]))
 ui.display_settings.restraint_change_show=true
 ui.display_settings.reduced_card_motion=still;ui.feedback_duration=0.04;await t.frames()

# The rounds of two enemies in one commit make one show, which says for each piece what was done to it: the stroke of
# a tightened one runs from its old length to the new one beside a thin line that keeps the old, the lock of a locked
# one comes down on its frame.
static func changes_merge(t) -> void:
 var ui=t.ui;var still=ui.display_settings.reduced_card_motion;ui.display_settings.reduced_card_motion=false
 ui.restart(42,true,"guard");await t.frames()
 var tight=String(ui.game.add_fixture("thigh",4).id);var shut=String(ui.game.add_fixture("forearm",8).id);var worn=worn_ids(ui)
 ui.game._append_enemies([{"type":"rope","grade":1}])
 var work={"kind":"guard_sequence","priority":false,"delayed":false,"text":"加固并上锁","operations":[{"kind":"tighten","target":tight,"text":"加固","delayed":false},{"kind":"lock","target":shut,"text":"上锁","delayed":false}]}
 var turn=await held_turn(t,[work,ropes(t,1)]);var presenter=turn.presenter
 var added=worn_ids(ui).filter(func(id):return id not in worn)
 var actors={}
 for step in presenter.queue: actors[step.enemy_id]=true
 var early=show_picker(ui)!=null;var opened=to_show(ui)
 t.check(opened and not early and actors.size()==2 and added.size()==1 and presenter.index==presenter.queue.size(),"CHANGES merge: the show waits for the last step of the second enemy: "+str([opened,early,actors.size(),added]))
 if opened and added.size()==1:
  var picker=show_picker(ui);var frames=show_frames(picker)
  t.check(show_words(picker)=={tight:"加固",shut:"上锁",added[0]:"新增"} and show_lines(picker)==["拘束变化","新增 1 件","上锁 1 件","加固 1 件"],"CHANGES merge: each of the three pieces says what was done to it, whichever enemy did it: "+str([show_words(picker),show_lines(picker)]))
  var stroke=picker._stroke(frames[tight]);var lock=frame_art(frames[shut]).get_node("RestraintFrameLock")
  show_at(ui,Motion.CHANGE_IN);var start=[stroke.ratio,stroke.trace,lock.modulate.a];var hung=lock.position.y
  show_at(ui,Motion.CHANGE_IN+Motion.CHANGE_BEFORE+Motion.change_span(3))
  t.check(near(start,[0.4,-1.0,0.0]) and near([stroke.ratio,stroke.trace,lock.modulate.a,lock.position.y-hung],[0.8,0.4,1.0,Motion.CHANGE_LOCK_DROP]),"CHANGES merge: the stroke grows beside the line of its old length and the lock drops shut: "+str([start,stroke.ratio,stroke.trace,lock.modulate.a,lock.position.y-hung]))
 var seen=play_out(ui)
 t.check(seen.opened==1 and ui.game.export_snapshot()==turn.committed,"CHANGES merge: one show for the whole turn")
 ui.display_settings.reduced_card_motion=still;ui.feedback_duration=0.04;await t.frames()

# A piece that takes the place of another: the old stroke runs empty and its frame goes, only then the new one comes,
# and no frame moves during the whole show.
static func changes_replace(t) -> void:
 var ui=t.ui;var still=ui.display_settings.reduced_card_motion;ui.display_settings.reduced_card_motion=false
 Body.empty_body(t);ui.game.state.enemies.clear();ui.game._append_enemies([{"type":"mana_smuggler","grade":1}])
 var old=String(ui.game.add_fixture("mouth",4,10,false,0,"mouth_band").id)
 var turn=await held_turn(t,[ui.game.EnemyPlans.application(["mouth_band"],2,2).merged({"slot":"mouth","replace":true},true)])
 var now=worn_ids(ui);var opened=to_show(ui)
 t.check(opened and now.size()==1 and now[0]!=old,"CHANGES replace: the real turn swaps the gag and opens the show: "+str([opened,now]))
 if opened and now.size()==1:
  var picker=show_picker(ui);var frames=show_frames(picker);var fixed=show_rects(picker);var moved=[]
  var half=Motion.CHANGE_IN+Motion.CHANGE_BEFORE+Motion.CHANGE_STEP
  var out=frame_art(frames[old]);var stroke=picker._stroke(frames[old]);var fresh=frame_art(frames[now[0]])
  var seen=[[out.modulate.a,stroke.ratio,fresh.scale.x]]
  for at in [half,half+Motion.CHANGE_STEP+0.1]:
   while ui.enemy_feedback.shown<at:
    ui.enemy_feedback._process(0.02)
    if show_rects(picker)!=fixed: moved.append(ui.enemy_feedback.shown)
   seen.append([out.modulate.a,stroke.ratio,fresh.scale.x])
  t.check(show_words(picker)=={old:"移除",now[0]:"新增"} and near(seen[0],[1.0,0.4,0.0]) and near(seen[1],[0.0,0.0,0.0],0.05) and near(seen[2],[0.0,0.0,1.0],0.05),"CHANGES replace: the old frame is empty and gone before the new one comes: "+str([show_words(picker),seen]))
  t.check(moved.is_empty() and fixed.size()==2,"CHANGES replace: both frames keep their place from the first picture on: "+str([moved.slice(0,3),fixed]))
 play_out(ui)
 t.check(ui.game.export_snapshot()==turn.committed,"CHANGES replace: no state changed")
 ui.display_settings.reduced_card_motion=still;ui.feedback_duration=0.04;await t.frames()

# A piece that goes under a cover worn before only raises the cover's "+n", which names it. Nearest counterexample: a
# piece that goes over the others has its own frame, and what it covers keeps its own as well.
static func changes_stack(t) -> void:
 var ui=t.ui;var still=ui.display_settings.reduced_card_motion;ui.display_settings.reduced_card_motion=false
 for under in [true,false]:
  Body.empty_body(t)
  var inner=String(ui.game.add_fixture("wrist",4,10,false,0).id);var cover=String(ui.game.add_fixture("wrist",6,10,false,1).id)
  if under: acts_last(ui)
  var turn=await held_turn(t,[wrist_piece(t,"zip_hogtie") if under else wrist_piece(t,"rope",2),IDLE])
  var added=worn_ids(ui).filter(func(id):return id not in [inner,cover]);var opened=to_show(ui)
  t.check(opened and added.size()==1,"CHANGES stack: the real turn adds one piece on the wrist: "+str([under,opened,added]))
  if not opened or added.size()!=1: presenter_done(ui);continue
  var picker=show_picker(ui);var frames=show_frames(picker)
  var count=frame_art(frames[cover]).get_node("RestraintStackCount") if frames.has(cover) else null
  if under:
   show_at(ui,Motion.CHANGE_IN);var start=[count.get_node("RestraintStackDigits").text,count.scale.x]
   show_at(ui,Motion.CHANGE_IN+Motion.CHANGE_BEFORE+0.02);var jump=[count.get_node("RestraintStackDigits").text,count.scale.x>1.2]
   show_at(ui,Motion.CHANGE_IN+Motion.CHANGE_BEFORE+Motion.CHANGE_STEP);var end=[count.get_node("RestraintStackDigits").text,is_equal_approx(count.scale.x,1.0)]
   t.check(frames.keys()==[cover] and start==["+1",1.0] and jump==["+2",true] and end==["+2",true],"CHANGES stack: the cover alone is drawn and its number jumps up by one: "+str([frames.keys(),start,jump,end]))
   t.check(show_words(picker)=={cover:"叠加 · 第3条驷马缚扎带"} and show_lines(picker)==["拘束变化","叠加 1 件"],"CHANGES stack: the cover names the piece that went under it: "+str([show_words(picker),show_lines(picker)]))
  else: t.check(frames.size()==2 and frames.has(added[0]) and frames.has(cover) and show_words(picker)=={added[0]:"新增"},"CHANGES stack: a piece over the others has its own frame and hides none of those that were there: "+str([frames.keys(),show_words(picker)]))
  play_out(ui)
  t.check(ui.game.export_snapshot()==turn.committed,"CHANGES stack: no state changed")
 ui.display_settings.reduced_card_motion=still;ui.feedback_duration=0.04;await t.frames()

# Over what one page holds only the changed frames and the ones they lie under are drawn, the plate counts the rest,
# and nothing pages. Boundary: a body that still fits is drawn whole, without that line.
static func changes_over_a_page(t) -> void:
 var ui=t.ui;var still=ui.display_settings.reduced_card_motion;ui.display_settings.reduced_card_motion=false
 var full={"upper_arm":[4,4,4],"forearm":[4,4,4],"thigh":[4,4,4],"calf":[4,4,4],"eyes":[4],"mouth":[4],"wrist":[4,6]}
 var fits={"upper_arm":[4,4,4],"forearm":[4,4,4],"thigh":[4,4,4],"calf":[4,4,4],"mouth":[4]}
 for over in [true,false]:
  await Body.arc_fixture(t,full if over else fits,{"wrist":[0,1]} if over else {})
  var worn=worn_ids(ui);var cover=worn[-1]
  if over: acts_last(ui)
  var turn=await held_turn(t,[wrist_piece(t,"zip_hogtie") if over else wrist_piece(t,"rope"),IDLE]);var opened=to_show(ui)
  t.check(opened and worn.size()==(16 if over else 13) and worn_ids(ui).size()==worn.size()+1,"CHANGES page: the real turn adds one piece to the body: "+str([opened,worn.size(),worn_ids(ui).size()]))
  if not opened: presenter_done(ui);continue
  var picker=show_picker(ui);var fixed=show_rects(picker);var changed=[];var lines=show_lines(picker)
  while is_instance_valid(ui.enemy_feedback) and show_picker(ui)!=null and ui.enemy_feedback.shown<2.1:
   ui.enemy_feedback._process(0.05)
   if show_picker(ui)!=picker or show_rects(picker)!=fixed: changed.append(ui.enemy_feedback.shown)
  # The cover and the piece that was under it before are on the page too.
  if over: t.check(fixed.keys()==[cover] and lines==["拘束变化","叠加 1 件","其余 %d 件未变" % (worn.size()-2)] and changed.is_empty(),"CHANGES page: sixteen pieces and one more draw the cover of the new one alone, once, and count the rest: "+str([fixed.keys(),lines,changed.slice(0,3)]))
  else: t.check(fixed.size()==14 and lines==["拘束变化","新增 1 件"] and changed.is_empty(),"CHANGES page: fourteen frames fit and are all drawn, with nothing left to count: "+str([fixed.size(),lines,changed.slice(0,3)]))
  play_out(ui)
  t.check(ui.game.export_snapshot()==turn.committed,"CHANGES page: no state changed")
 ui.display_settings.reduced_card_motion=still;ui.feedback_duration=0.04;await t.frames()

# A bind that rose is a change of its own, with nothing worn at all: the capture bar stands out above the dim page and
# runs to its new value, the plate says by how much. Nearest counterexample: with the bind as it was the same turn
# leaves the bar alone.
static func changes_bind(t) -> void:
 var ui=t.ui;var still=ui.display_settings.reduced_card_motion;ui.display_settings.reduced_card_motion=false
 for rises in [true,false]:
  await t.start_practice("Practice_guard")
  ui.game.state.equipment.clear();ui.game.state.links.clear();ui.game.state.composites.clear()
  var enemy=ui.game.state.enemies[0]
  ui.game.state.guard_bind={"progress":40.0,"sources":{"guard":{"enemy":enemy.id,"energy":0}}}
  var turn=await held_turn(t,[{"kind":"bind_gain","text":"捕缚进度增加","delayed":false} if rises else IDLE]);var now=float(ui.view.guard_bind.get("value",0.0));var opened=to_show(ui)
  t.check(opened==rises and (now>40.0 if rises else now==40.0) and worn_ids(ui).is_empty(),"CHANGES bind: a bind that rises opens the show on a bare body, one that does not opens none: "+str([rises,opened,now]))
  if opened and rises:
   var bar=ui._stage_control("HeroGuardBind");var number=ui._stage_control("HeroGuardBindValue");var picker=show_picker(ui)
   show_at(ui,Motion.CHANGE_IN);var start=bar.value;var above=bar.z_index>ui.layout.get_node("BattleFilter").z_index or bar.has_meta("pick_idle_z")
   show_at(ui,Motion.CHANGE_IN+Motion.CHANGE_BEFORE+Motion.CHANGE_STEP)
   t.check(start==40.0 and bar.value==now and above and show_lines(picker)==["拘束变化","捕缚 ＋%s" % ui.game.number(now-40.0)],"CHANGES bind: the bar runs from its old value to the new one in plain sight: "+str([start,bar.value,above,show_lines(picker)]))
   ui.enemy_feedback.finish()
   t.check(bar.value==now and number.text.begins_with(ui.game.number(now)) and not bar.has_meta("pick_idle_z"),"CHANGES bind: the bar goes back among the others at its own value: "+number.text)
  presenter_done(ui)
  t.check(ui.game.export_snapshot()==turn.committed,"CHANGES bind: no state changed")
 ui.display_settings.reduced_card_motion=still;ui.feedback_duration=0.04;await t.frames()

# The battle page as it stands: every control in sight with its place, its text and its tone. The feed has its own
# clock and is left out.
static func standing_page(ui) -> Array:
 var out=[]
 for node in ui.layout.find_children("*","Control",true,false):
  if not node.is_visible_in_tree(): continue
  out.append([node.get_class(),"" if String(node.name).begins_with("@") else String(node.name),Rect2i(node.get_global_rect()),str(node.get("text")),node.modulate])
 return out

# A press of `way` at the place of a hand card, and its release.
static func press_way(t, way: String, point: Vector2, down: bool) -> void:
 if way=="key": Keys.push(t,KEY_1,down)
 elif way=="escape": Keys.push(t,KEY_ESCAPE,down)
 elif way=="touch": Touch.put(t,point,down)
 else: t.root.push_input(preload("res://tests/impact_feedback_ui_cases.gd").pointer_event(point,down),true)

# Any press ends the part under way: the steps go to the changes, the changes to the battle; Escape, the Android back
# key and the button end both. The press and its release do nothing else, wherever they fall, and the page they
# lead to is the one of a show watched to its end. Nearest counterexamples: the release and the repeats of a press
# from before the turn pass and end nothing; the same press once the show is over does choose the card under it.
static func changes_press(t) -> void:
 var ui=t.ui;var still=ui.display_settings.reduced_card_motion;ui.display_settings.reduced_card_motion=false
 var watched=[]
 for way in ["watched","card","key","touch","end turn","steps","escape","button","back"]:
  Keys.push(t,KEY_1,false);ui.keyboard_input.settings.defaults();ui.keyboard_input.held_keys.clear();ui.keyboard_input.clear()
  ui.restart(42);await t.frames();await t.move_mouse(Vector2(4,896))
  var turn=await held_turn(t,[ropes(t,2),IDLE]);var presenter=turn.presenter;var version=ui.view.version
  await t.process_frame;await t.process_frame
  var uid=ui.view.hand[0].uid;var point=t.card_point(uid);var tag="CHANGES press, %s: " % way
  if way=="end turn": point=ui.find_child("EndTurnButton",true,false).get_global_rect().get_center()
  if way in ["steps","escape","button","back"]:
   var early=presenter.shown<0.0 and show_picker(ui)==null
   if way=="button": point=presenter.find_child("SkipEnemyFeedback",true,false).get_global_rect().get_center()
   if way=="back": ui._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
   else: press_way(t,way,point,true);press_way(t,way,point,false)
   if way=="steps":
    t.check(early and is_instance_valid(ui.enemy_feedback) and presenter.shown==0.0 and show_picker(ui)!=null and displaced(ui,turn.seen).is_empty(),tag+"a press during the steps goes to the changes: "+str([early,presenter.shown]))
    press_way(t,way,point,true);press_way(t,way,point,false)
   t.check(early and not is_instance_valid(ui.enemy_feedback) and show_picker(ui)==null,tag+"both parts are over at once")
  elif way=="watched": t.check(to_show(ui) and play_out(ui).opened==1,tag+"the show opens and ends by itself")
  else:
   var opened=to_show(ui);show_at(ui,0.7)
   if way=="key": Keys.push(t,KEY_1,true,false,true);Keys.push(t,KEY_2,false)
   if way=="card": press_way(t,way,point,false)
   if way=="touch": Touch.put(t,point,false,0)
   t.check(opened and is_instance_valid(ui.enemy_feedback) and is_equal_approx(presenter.shown,0.7),tag+"what is left of an older press ends nothing")
   press_way(t,way,point,true)
   t.check(not is_instance_valid(ui.enemy_feedback) and show_picker(ui)==null and ui.selected_card=="" and ui.game.export_snapshot()==turn.committed,tag+"the press leads back to the battle at once and chooses nothing: "+str(ui.selected_card))
   if way=="touch":
    var drag=InputEventScreenDrag.new();drag.position=point-Vector2(0,200);drag.index=0;ui.get_viewport().push_input(drag,true)
   press_way(t,way,point-Vector2(0,200) if way=="touch" else point,false)
  await t.frames(6)
  var page=standing_page(ui)
  if way=="watched": watched=page
  var other=range(mini(page.size(),watched.size())).filter(func(i):return page[i]!=watched[i]).map(func(i):return [watched[i],page[i]])
  t.check(page.size()==watched.size() and other.is_empty(),tag+"the page is the one of a show watched to its end: "+str([page.size(),watched.size(),other.slice(0,3)]))
  t.check(ui.selected_card=="" and ui.view.version==version and ui.game.export_snapshot()==turn.committed and ui.find_children("EnemyActionFeedback*","",true,false).is_empty(),tag+"its release reaches neither hand nor turn, and nothing of the show is left: "+str(ui.selected_card))
  if way in ["card","key","touch"]:
   for down in [true,false]:
    press_way(t,way,point,down);await t.frames()
   t.check(ui.selected_card==uid or Touch.armed_control(ui)==ui.card_buttons.get(uid) or ui.view.version!=version,tag+"the same press afterwards does reach that card: "+str([ui.selected_card,uid,ui.view.version-version]))
   ui.keyboard_input.clear()
 ui.display_settings.reduced_card_motion=still;ui.feedback_duration=0.04;ui.restart(42);await t.frames()

# The enemies' node lies over the picker and is not seen: it draws nothing, hides nothing and takes the pointer, so
# no frame is hovered, focused or pinned while the changes are on show.
static func changes_seen_through(t) -> void:
 var ui=t.ui;var still=ui.display_settings.reduced_card_motion;ui.display_settings.reduced_card_motion=false
 Body.empty_body(t)
 var turn=await held_turn(t,[ropes(t,1),IDLE]);var presenter=turn.presenter;var opened=to_show(ui)
 t.check(opened,"CHANGES layer: the real turn opens the show")
 if opened:
  show_at(ui,1.2);await t.process_frame
  var picker=show_picker(ui);var frame=show_frames(picker).values()[0];var point=frame.get_global_rect().get_center()
  var motion=InputEventMouseMotion.new();motion.position=point;motion.global_position=point;motion.relative=Vector2(3,3)
  t.root.push_input(motion,true);await t.process_frame
  var owner=t.root.gui_get_focus_owner()
  t.check(t.root.gui_get_hovered_control()==presenter and picker.hover_id=="" and picker.pinned=="" and (owner==null or not picker.is_ancestor_of(owner)),"CHANGES layer: the pointer over a frame meets the enemies' node alone: "+str([t.root.gui_get_hovered_control(),picker.hover_id,owner]))
  t.check(presenter.z_index>picker.z_index and picker.is_visible_in_tree() and picker.modulate.a==1.0 and frame_art(frame).modulate.a==1.0 and not presenter.outline.has_area() and presenter.get_children().all(func(node):return not node.visible),"CHANGES layer: nothing of that node is drawn over the picker")
 presenter_done(ui)
 t.check(ui.game.export_snapshot()==turn.committed,"CHANGES layer: no state changed")
 ui.display_settings.reduced_card_motion=still;ui.feedback_duration=0.04;await t.frames()

# The cards a commit owes come after the changes; the bubble on the page keeps the time it had left, and the live feed
# is out of sight with its clock standing until the changes are over.
static func changes_order(t) -> void:
 var ui=t.ui;var still=ui.display_settings.reduced_card_motion;ui.display_settings.reduced_card_motion=false
 ui.restart(42);await t.frames()
 await t.drag_control_to(t.action_button("strike"),ui.view.enemies[0].id)
 var turn=await held_turn(t,[ropes(t,1),IDLE]);var feed=ui.battle_feed
 # A card of a type whose face the page already holds; less time left for the bubble than the show will take.
 var notices=[{"how":"gained","uid":"probe","type":ui.view.hand[0].type,"from":""}]
 ui.game._card_notices=notices.duplicate(true);ui.card_notices=notices.duplicate(true)
 var spoken=is_instance_valid(ui.speech_group) and ui.speech_group.is_visible_in_tree()
 ui.speech_deadline=Time.get_ticks_msec()+200
 var opened=to_show(ui)
 t.check(opened and spoken,"CHANGES order: the show opens while the heroine is still speaking: "+str([opened,spoken]))
 if opened:
  var clock=feed.clock;var rows=feed.rows.size()+feed.pending.size()
  await t.create_timer(0.5).timeout
  t.check(not ui.show_card_reveal and ui.card_notices.size()==1 and not feed.visible and feed.clock==clock and rows>0 and ui.speech_group.is_visible_in_tree(),"CHANGES order: during the show no card comes up, the feed stands still out of sight and the bubble does not run out: "+str([ui.show_card_reveal,feed.visible,feed.clock-clock,rows]))
  play_out(ui)
  var left=ui.speech_deadline-Time.get_ticks_msec()
  t.check(left>50 and left<=200 and ui.speech_group.is_visible_in_tree() and feed.visible and not ui.show_card_reveal,"CHANGES order: afterwards the bubble has the time it had before and the feed is back: "+str([left,feed.visible]))
  await t.frames(4)
  t.check(ui.show_card_reveal and ui.find_child("CardReveal",true,false)!=null and feed.clock>clock,"CHANGES order: then the cards come up and the feed goes on: "+str([ui.show_card_reveal,feed.clock-clock]))
 presenter_done(ui);await t.close_reveal();ui.card_notices=[];ui.game._card_notices=[]
 ui.display_settings.reduced_card_motion=still;ui.feedback_duration=0.04;await t.frames()

# An arrest goes straight to its own page although the same commit put a piece on. Nearest counterexample: a battle that
# ends with the last enemy leaving after its piece is shown, on the page that follows.
static func changes_capture(t) -> void:
 var ui=t.ui
 for arrest in [true,false]:
  await t.start_practice("Practice_guard")
  var guard=ui.game.state.enemies[0];var before_ids=worn_ids(ui)
  if arrest:
   ui.game._append_enemies([{"type":"rope","grade":1}]);ui.game.state.enemies.push_front(ui.game.state.enemies.pop_back())
   ui.game.state.guard_bind={"progress":100.0,"sources":{"guard":{"enemy":guard.id,"energy":0}}}
  var turn=await held_turn(t,[ropes(t,1),{"kind":"capture","text":"执行收押 · 可打断","delayed":false}] if arrest else [application(t,true).merged({"allow_links":false},true)])
  var added=worn_ids(ui).filter(func(id):return id not in before_ids);var phase=ui.view.phase;var seen=play_out(ui)
  if arrest: t.check(phase=="captured" and added.size()>=1 and seen.clock>0.0 and seen.opened==0,"CHANGES capture: an arrest is not held up by the piece put on before it: "+str([phase,added,seen]))
  else: t.check(phase!="battle" and phase in Feedback.CHANGE_PHASES and added.size()==1 and seen.opened==1,"CHANGES capture: the last piece of a battle is shown on the page after it: "+str([phase,added,seen]))
  t.check(ui.game.export_snapshot()==turn.committed,"CHANGES capture: no state changed")
 ui.feedback_duration=0.04;ui.restart(42);await t.frames()

# Reduced motion: one picture from the first moment to the last, with the old and the new length of a tightened stroke
# side by side, standing as long as the moving show of the same turn.
static func changes_still(t) -> void:
 var ui=t.ui;var still=ui.display_settings.reduced_card_motion;var lengths=[]
 for reduced in [true,false]:
  ui.display_settings.reduced_card_motion=reduced
  ui.restart(42,true,"guard");await t.frames()
  var tight=String(ui.game.add_fixture("thigh",4).id);var shut=String(ui.game.add_fixture("forearm",8).id)
  var turn=await held_turn(t,[{"kind":"guard_sequence","priority":false,"delayed":false,"text":"加固并上锁","operations":[{"kind":"tighten","target":tight,"text":"加固","delayed":false},{"kind":"lock","target":shut,"text":"上锁","delayed":false}]}])
  var opened=to_show(ui);t.check(opened,"CHANGES still: the real turn opens the show")
  if not opened: presenter_done(ui);continue
  var picker=show_picker(ui);var frames=show_frames(picker);var stroke=picker._stroke(frames[tight])
  var picture=func() -> Array:
   var out=[picker.modulate.a,stroke.ratio,stroke.trace]
   for node in picker.find_children("*","Control",true,false): out.append([node.get_global_rect(),node.scale,node.modulate.a,node.visible])
   return out
  var first=picture.call();var moved=[];var length=0.0
  while is_instance_valid(ui.enemy_feedback) and length<20.0:
   ui.enemy_feedback._process(0.02);length+=0.02
   if is_instance_valid(ui.enemy_feedback) and picture.call()!=first: moved.append(length)
  lengths.append(length)
  if reduced: t.check(moved.is_empty() and near(first.slice(0,3),[1.0,0.8,0.4]),"CHANGES still: one picture stands from beginning to end and holds both lengths: "+str([moved.slice(0,3),first.slice(0,3)]))
  else: t.check(not moved.is_empty(),"CHANGES still: without the setting the same show moves")
  t.check(ui.game.export_snapshot()==turn.committed,"CHANGES still: no state changed")
 t.check(lengths.size()==2 and is_equal_approx(lengths[0],lengths[-1]),"CHANGES still: it stands as long as the moving one: "+str(lengths))
 ui.display_settings.reduced_card_motion=still;ui.feedback_duration=0.04;await t.frames()

# Every word of the show is whole in the three languages and both densities, the longest tag included, and no Chinese
# is left in another language.
static func changes_languages(t) -> void:
 var ui=t.ui;var size=t.root.size;var faults=[];var checked=0
 var Picker=preload("res://ui/battle/restraint_picker.gd");var foreign=preload("res://tests/localization_ui_cases.gd")
 for coarse in [false,true]:
  await Body.arc_viewport(t,coarse)
  for locale in ["zh_CN","en_US","ja_JP"]:
   ui._set_language(locale)
   await Body.arc_fixture(t,{"upper_arm":[4,4,4],"forearm":[4,4,4],"thigh":[4,4,4],"calf":[4,4,4],"mouth":[4],"eyes":[4],"wrist":[4,6]},{"wrist":[0,1]})
   await held_turn(t,[wrist_piece(t,"zip_hogtie"),{"kind":"tighten","text":"加固拘束具","delayed":false}])
   if not to_show(ui): faults.append([coarse,locale,"no show"]);presenter_done(ui);continue
   await t.process_frame
   var picker=show_picker(ui);var texts=[]
   for label in picker.find_child("RestraintChangePlate",true,false).find_children("*","Label",true,false)+picker.find_children("RestraintChangeWord","",true,false):
    texts.append(label.text);checked+=1
    var wide=label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x
    if label.text.strip_edges()=="" or wide>label.size.x+0.5 or label.get_line_count()!=1: faults.append([coarse,locale,label.text,wide,label.size.x])
   if locale=="en_US":
    for text in texts:
     if not foreign.chinese_runs(text).is_empty(): faults.append([coarse,locale,text,"Chinese"])
   var words={}
   for how in Picker.CHANGE_WORDS: words[picker._word(how)]=true
   if words.size()!=Picker.CHANGE_WORDS.size() or (locale!="zh_CN" and Picker.CHANGE_WORDS.values().any(func(word):return words.has(word) and locale=="en_US")): faults.append([coarse,locale,words.keys()])
   presenter_done(ui)
 t.check(faults.is_empty() and checked>=24,"CHANGES languages: every line and tag is whole in each language and density: "+str([checked,faults.slice(0,6)]))
 ui._set_language("zh_CN");ui.density_override=0.0;t.root.size=size;ui.get_viewport().size_changed.emit()
 ui.feedback_duration=0.04;await t.frames(8)
