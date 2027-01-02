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
 ui.display_settings.reduced_card_motion=false
 ui.restart(42,true,"guard");await t.frames()
 var locks=["thigh","forearm","ankle"].map(func(slot):return {"kind":"lock","target":ui.game.add_fixture(slot,4).id,"text":"上锁","delayed":false})
 ui.game._append_enemies([{"type":"rope","grade":1}])
 var turn=await held_turn(t,[{"kind":"guard_sequence","priority":false,"delayed":false,"text":"连续上锁","operations":locks},application(t)])
 var presenter=turn.presenter
 t.check(is_instance_valid(presenter) and presenter.queue.map(func(step):return step.band)==["lock","lock","lock","apply"],"ENEMY REPEAT three operations of one enemy and one of the next are four steps")
 if not is_instance_valid(presenter) or presenter.queue.size()!=4: presenter_done(ui);return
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
