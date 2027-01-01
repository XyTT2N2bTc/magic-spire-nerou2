extends RefCounted
const Pointer=preload("res://tests/target_sidebar_ui_cases.gd")
const Queries=preload("res://ui/target_queries.gd")
const DetailHint=preload("res://ui/battle/detail_hint.gd")
const ManaBottle=preload("res://ui/battle/mana_bottle.gd")

# The liquid of the bottle on the page: one [colour, from, to] per layer, heights as shares of the way from
# the bottom (0) to the full line (1).
static func liquid(ui) -> Array:
 var bottle=ui.find_child("ManaFlask",true,false)
 var bottom=bottle._at(0,ManaBottle.FLOOR).y;var full=bottle._at(0,ManaBottle.FULL).y
 var share=func(y):return snappedf((bottom-y)/(bottom-full),0.001)
 return bottle.layers().map(func(layer):return [String(layer.token).trim_prefix("resource."),share.call(layer.bottom),share.call(layer.top)])

# Every mana amount of the battle scene: own and temporary on the bottle, the stock beside it, the bar.
static func words(ui) -> Array:
 return ["ManaBottleValue","ManaBottleTemporary","FlaskManaValue","HeroManaValue"].map(func(id):return ui.find_child(id,true,false).text)

# The liquid and the numbers are the mana to spend, in two colours; the stock is a word beside them.
static func bottle_shows_current_mana(t) -> void:
 var ui=t.ui
 var neck=snappedf((ManaBottle.FLOOR-ManaBottle.MOUTH)/(ManaBottle.FLOOR-ManaBottle.FULL),0.001)
 var tenth=snappedf(1.0+(neck-1.0)*0.4,0.001)
 # Own, temporary, stock; liquid; words; whether the cork is out and how long the spill is.
 var states=[
  [50,0,40,[["mana",0.0,0.5]],["50","","40","50/100"],false,0.0],
  [50,20,40,[["mana",0.0,0.5],["mana_temporary",0.5,0.7]],["50","+20","40","50+20/100"],false,0.0],
  [50,0,90,[["mana",0.0,0.5]],["50","","90","50/100"],false,0.0],
  [100,10,40,[["mana",0.0,1.0],["mana_temporary",1.0,tenth]],["100","+10","40","100+10/100"],false,0.0],
  [100,30,40,[["mana",0.0,1.0],["mana_temporary",1.0,neck]],["100","+30","40","100+30/100"],true,0.25],
  [100,200,40,[["mana",0.0,1.0],["mana_temporary",1.0,neck]],["100","+200","40","100+200/100"],true,1.0],
  [0,0,40,[],["0","","40","0/100"],false,0.0],
  [100,0,40,[["mana",0.0,1.0]],["100","","40","100/100"],false,0.0],
 ]
 ui.restart(42)
 var faults=[]
 for state in states:
  ui.game.state.mana=float(state[0]);ui.game.state.temporary_mana=float(state[1]);ui.game.state.flask_mana=float(state[2])
  ui.render();await t.frames()
  var bottle=ui.find_child("ManaFlask",true,false)
  var level=ManaBottle.reading(bottle.own,bottle.temporary,bottle.maximum)
  var near=func(read,wanted):return read.size()==wanted.size() and range(read.size()).all(func(i):return read[i][0]==wanted[i][0] and absf(read[i][1]-wanted[i][1])<0.003 and absf(read[i][2]-wanted[i][2])<0.003)
  if not near.call(liquid(ui),state[3]) or words(ui)!=state[4]: faults.append([state,liquid(ui),words(ui)])
  if level.popped!=state[5] or absf(level.spill-state[6])>0.06: faults.append([state,"overflow",level])
  if bottle.get_global_rect()!=ui.battle_regions.mana_bottle: faults.append([state,"rect",bottle.get_global_rect()])
  # The bar under the hero carries the same two parts: the temporary one in its own colour, up to the end.
  var bar=ui.find_child("HeroMana",true,false);var part=bar.get_node("TemporaryMana")
  var room=minf(state[1],100.0-state[0])/100.0*bar.size.x
  if bar.value!=state[0] or part.visible!=(room>0.0) or (part.visible and (absf(part.size.x-room)>0.5 or absf(part.position.x-state[0]/100.0*bar.size.x)>0.5)): faults.append([state,"bar",bar.value,part.get_rect()])
  if state==states[1]:
   var said=await t.hover_detail(bottle)
   for line in ["自身魔力 50","临时魔力 20","魔力上限 100","存储 40"]:
    if not said.contains(line): faults.append(["details",line,said])
 t.check(faults.is_empty(),"FLASK UI bottle_shows_current_mana: liquid, numbers and bar state the mana to spend, its temporary part apart, the overflow above the full line, and the stock only as a word: "+str(faults))
 # A paid spell: the numbers state the committed amounts at once, the liquid follows the number animation,
 # which the transfer before it has put on the page and this check moves by hand.
 var still=ui.display_settings.reduced_card_motion
 for reduced in [false,true]:
  ui.restart(42);ui.game.state.mana=60.0;ui.game.state.temporary_mana=5.0;ui.render();await t.frames()
  ui.display_settings.reduced_card_motion=reduced
  await Pointer.press(t,ui.find_child("FlaskDeposit",true,false))
  var presenter=ui.resource_feedback;presenter.set_process(false)
  var cast=await t.click("attack",{"type":"fireball","enemy":ui.game.state.enemies[0].id},false)
  var first=[words(ui),liquid(ui)]
  for step in range(presenter.pending.size()+2): presenter._process(presenter.duration)
  var last=[words(ui),liquid(ui)]
  presenter.set_process(true)
  var paid=["45","","10","45/100"]
  t.check(cast and first==[paid,[["mana",0.0,0.45 if reduced else 0.5]]] and last==[paid,[["mana",0.0,0.45]]],"FLASK UI bottle_shows_current_mana: a spell takes the temporary part first and the liquid lands on the own part, at once with reduced motion: "+str([reduced,cast,first,last]))
 # The bubbles of the temporary part stand still under reduced motion and rise when it is off. Real frames drive
 # the page; the bubble phase is read off the bottle node, which only its own frame step writes.
 var bubbles=[]
 for reduced in [true,false]:
  ui.restart(42);ui.game.state.temporary_mana=20.0;ui.display_settings.reduced_card_motion=reduced;ui.render();await t.frames()
  var glass=ui.find_child("ManaFlask",true,false)
  var bubble_phase=glass._bubbling
  await t.frames(5)
  bubbles.append([reduced,glass._bubbling!=bubble_phase])
 t.check(bubbles==[[true,false],[false,true]],"FLASK UI bottle_shows_current_mana: the temporary bubbles stand still under reduced motion and rise when it is off: "+str(bubbles))
 # A short stock keeps the font size it is drawn at. A 13-digit one is wider than the stock place at that size, so it
 # takes a smaller font and stays inside the place; the floor size still fits it.
 var stock=[]
 for amount in [40.0,1234567890123.0]:
  ui.restart(42);ui.game.state.flask_mana=amount;ui.render();await t.frames()
  var stock_label=ui.find_child("FlaskManaValue",true,false)
  var font_now=stock_label.get_theme_font_size("font_size")
  stock.append([stock_label.text,font_now==int(stock_label.get_meta(&"font_from")),stock_label.get_theme_font("font").get_string_size(stock_label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_now).x<=ui.battle_regions.mana_stock.size.x])
 t.check(stock==[["40",true,true],["1234567890123",false,true]],"FLASK UI bottle_shows_current_mana: a short stock keeps its font size and a long one shrinks to stay in its place: "+str(stock))
 ui.display_settings.reduced_card_motion=still
 ui.restart(42);await t.frames()

# The two keys beside the bottle stand in their places whatever they can do, and a press on a usable one is
# the whole transfer.
static func transfers_beside_bottle(t) -> void:
 var ui=t.ui
 var key=func(op):return ui.find_child({"deposit":"FlaskDeposit","withdraw":"FlaskWithdraw"}[op],true,false)
 var row=func(op):return Queries.find(ui.view,"flask",{"op":op})
 var page=func():return ui.layout.get_children().map(func(node):return String(node.name)).filter(func(id):return not id.begins_with("@") and not id.contains("TermExplanation"))
 var placed=func():return ["deposit","withdraw"].all(func(op):return key.call(op).is_visible_in_tree() and key.call(op).get_global_rect()==ui.battle_regions["mana_"+op])
 ui.restart(42);ui.game.state.mana=50.0;ui.game.state.flask_mana=40.0;ui.render();await t.frames()
 var before=ui.game.export_snapshot();var stood=page.call()
 var said=await t.hover_detail(key.call("deposit"))
 t.check(said.contains("存入") and said.contains("存入10魔力，本回合剩余3次。"),"FLASK UI transfers_beside_bottle: the key tells what it stores: "+said)
 var pressed=t.tap(key.call("deposit"))
 var now=[ui.game.state.version-before.version,ui.view.mana,ui.view.mana_flask.mana,liquid(ui),words(ui)]
 await t.frames()
 t.check(pressed and now==[1,40.0,50.0,[["mana",0.0,0.4]],["40","","50","40/100"]] and page.call()==stood and placed.call() and ui.game.state.tick==before.tick,"FLASK UI transfers_beside_bottle: one press stores once and every amount is on the page in the same frame, with no panel: "+str([now,page.call()]))
 said=await t.hover_detail(key.call("withdraw"))
 pressed=t.tap(key.call("withdraw"))
 now=[ui.game.state.version-before.version,ui.view.mana,ui.view.mana_flask.mana,liquid(ui),words(ui)]
 await t.frames()
 t.check(pressed and said.contains("取出") and said.contains("取出10魔力，恢复自身10魔力，本回合剩余3次。") and now==[2,50.0,40.0,[["mana",0.0,0.5]],["50","","40","50/100"]] and ui.resource_feedback.active.is_empty() and ui.resource_feedback.pending.is_empty(),"FLASK UI transfers_beside_bottle: the other key takes back what its row says, without floats: "+str([said,now]))
 for _time in range(2): await Pointer.press(t,key.call("deposit"))
 before=ui.game.export_snapshot()
 # The pointer has not left the key since the press that spent the last use.
 said=t.visible_text(ui.term_popup) if is_instance_valid(ui.term_popup) and ui.term_anchor==key.call("deposit") else "no details"
 await Pointer.press(t,key.call("deposit"))
 t.check(key.call("deposit").disabled and said.contains("本回合已存入3次。") and said.contains("本回合可存入0次") and ui.game.export_snapshot()==before and not key.call("withdraw").disabled and placed.call(),"FLASK UI transfers_beside_bottle: with its uses spent the key greys in its place, says why to the pointer still on it and submits nothing, the other one stays usable: "+said)
 t.check(await t.click("end") and ui.view.phase=="battle" and not key.call("deposit").disabled and DetailHint.entry(key.call("deposit")).detail.contains("本回合剩余3次"),"FLASK UI transfers_beside_bottle: the next turn gives the uses back")
 # Own mana, stock, and which of the two keys is usable.
 for amounts in [[0,40,false,true],[50,0,true,false],[100,40,true,false]]:
  ui.restart(42);ui.game.state.mana=float(amounts[0]);ui.game.state.flask_mana=float(amounts[1]);ui.render();await t.frames()
  var usable=["deposit","withdraw"].map(func(op):return not key.call(op).disabled)
  var greyed="withdraw" if amounts[2] else "deposit"
  said=await t.hover_detail(key.call(greyed))
  t.check(usable==[amounts[2],amounts[3]] and row.call(greyed).reason!="" and said.contains(row.call(greyed).reason) and placed.call(),"FLASK UI transfers_beside_bottle: an empty or full side greys only the key it stops, in its place and with its reason: "+str([amounts,usable,said]))
 # The rules give no transfer row while the climax runs: both keys grey in their places. Once it is over the same
 # board lights them again. Both states are read off the page's own view.
 ui.restart(42);ui.game.state.mana=50.0;ui.game.state.flask_mana=40.0;ui.game.state.overloaded=true;ui.render();await t.frames()
 var climax=[ui.view.pressure.overloaded,["deposit","withdraw"].map(func(op):return row.call(op).is_empty()),["deposit","withdraw"].map(func(op):return not key.call(op).disabled),placed.call()]
 ui.game.state.overloaded=false;ui.render();await t.frames()
 var calm=["deposit","withdraw"].map(func(op):return not key.call(op).disabled)
 t.check(climax==[true,[true,true],[false,false],true] and calm==[true,true],"FLASK UI transfers_beside_bottle: on the climax no transfer row is given and both keys grey in their places, and both light again once it is over: "+str([climax,calm]))
 ui.restart(42);await t.frames()

# Shown portrait column rows: caption and value centred on their bar, all inside the column and
# clear of the mana flask below them.
static func rows_aligned(ui) -> bool:
 var bounds: Rect2=ui.battle_regions.portrait_column
 var flask=ui.find_child("ManaFlask",true,false).get_global_rect()
 for id in ["HeroOverload","HeroGuardBind"]:
  var bar=ui.find_child(id,true,false)
  if bar==null or not bar.is_visible_in_tree(): continue
  if bar.get_global_rect().intersects(flask): return false
  for suffix in ["Caption","Value"]:
   var rect=ui.find_child(id+suffix,true,false).get_global_rect()
   if not bounds.encloses(rect) or absf(rect.get_center().y-bar.get_global_rect().get_center().y)>1: return false
 return true

static func balances_shown(ui, mana: float, flask: float) -> bool:
 var bar=ui.find_child("HeroMana",true,false)
 if bar!=null and (not is_equal_approx(bar.value,mana) or ui.find_child("HeroManaValue",true,false).text!=ui.game.number(mana)+"/100"): return false
 return ui.find_child("FlaskManaValue",true,false).text==ui.game.number(flask)

static func run(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames()
 await bottle_shows_current_mana(t)
 await transfers_beside_bottle(t)
 var before=ui.game.export_snapshot()
 var flask_rect=ui.find_child("ManaFlask",true,false).get_global_rect()
 ui.game.state.pressure=8;ui.render();await t.frames()
 t.check(ui.find_child("HeroGuardBind",true,false)==null and ui.find_child("HeroOverload",true,false).is_visible_in_tree() and rows_aligned(ui),"FLASK UI pleasure row without capture aligns inside the column above the bottle")
 var text=t.visible_text(ui.layout)
 t.check(not text.contains("共用能量") and not text.contains("右键翻面 · 拖牌选目标") and ui.find_child("CastingChance",true,false)==null,"FLASK UI removes redundant permanent help text")
 for _time in range(3): await Pointer.press(t,ui.find_child("FlaskDeposit",true,false))
 for _time in range(3): await Pointer.press(t,ui.find_child("FlaskWithdraw",true,false))
 var spent=DetailHint.entry(ui.find_child("FlaskWithdraw",true,false)).detail
 t.check(ui.view.mana==100 and ui.view.mana_flask.mana==0 and ["FlaskDeposit","FlaskWithdraw"].all(func(id):return ui.find_child(id,true,false).disabled) and spent=="本回合已取出3次。\n本回合可取出0次","FLASK UI the third withdrawal spends an allowance of its own: "+spent)
 await t.move_mouse(Vector2(1500,700));await t.capture("ui-mana-flask.png")
 await transfer_during_feedback(t)
 ui.restart(42,true,"guard")
 ui.game.CaptureBind.apply_bind(ui.game,ui.game.state.enemies[0]);ui.render();await t.frames()
 t.check(ui.find_child("HeroGuardBindValue",true,false).text=="50/100" and ui.find_child("ManaFlask",true,false).get_global_rect()==flask_rect and rows_aligned(ui),"FLASK UI actual capture adds an aligned capture row without moving the bottle")
 await t.capture("ui-mana-flask-capture.png")
 ui.game.CaptureBind.clear_bind(ui.game)
 before=ui.game.export_snapshot();ui.render();await t.frames()
 t.check(ui.find_child("HeroGuardBind",true,false)==null and ui.find_child("ManaFlask",true,false).get_global_rect()==flask_rect and ui.game.export_snapshot()==before,"FLASK UI clearing capture removes the capture row without changing resources or random state")
 ui.restart(42)
 t.check(preload("res://tests/mana_flask_cases.gd").shop(ui.game),"FLASK UI reaches actual shop through travel")
 ui.game.state.flask_mana=100;ui.game.state.mana=0;ui.render();await t.frames()
 var candidate=Queries.find(ui.view,"service",{"op":"take","payment":"flask"})
 var index=candidate.payload.index
 t.check(ui.find_child("ShopOffer%d" % index,true,false).disabled,"FLASK UI personal payment begins blocked when mana is empty")
 before=ui.game.export_snapshot()
 await Pointer.press(t,ui.find_child("ShopPayment_flask",true,false));await t.frames()
 t.check(ui.shop_payment=="flask" and not ui.find_child("ShopOffer%d" % index,true,false).disabled and ui.game.state==before,"FLASK UI payment switch only changes selection and enables real bottle candidate")
 await t.capture("ui-shop-flask-payment.png")
 await Pointer.press(t,ui.find_child("ShopOffer%d" % index,true,false));await t.frames()
 t.check(ui.view.mana==0 and ui.view.mana_flask.mana==100-candidate.mana,"FLASK UI native purchase deducts selected bottle balance")
 await deposit_turn_limit_off_battle(t)

static func transfer_during_feedback(t) -> void:
 var ui=t.ui
 ui.restart(42);ui.game.state.mana=60
 for enemy in ui.game.state.enemies: enemy.hp=0;enemy.gone=true
 ui.game.state.enemies[0].hp=1;ui.game.state.enemies[0].gone=false
 ui.render();await t.frames()
 t.check(await t.click("attack",{"type":"fireball","enemy":ui.game.state.enemies[0].id}) and ui.view.phase=="reward" and ui.view.mana==50,"FLASK UI spell pays now while battle-end recovery waits for preparation")
 var presenter=ui.resource_feedback
 presenter.set_process(false)
 t.check(await t.click("reward",{"type":"skip"}) and ui.view.phase=="prepare" and ui.view.mana==50,"FLASK UI reward continuation preserves the paid balance")
 t.check(await t.click("finish_prepare") and ui.view.phase=="map" and ui.view.mana==60,"FLASK UI formal preparation completion produces the relic recovery")
 # A page without a battle scene keeps the flask picture, with the stock as its own balance.
 t.check(not ui.find_child("ManaFlask",true,false).has_method("layers") and ui.find_child("FlaskIcon",true,false).tooltip_text=="贴身魔瓶" and not ui.view.mana_flask.limited and ui.find_child("FlaskDepositUses",true,false)==null and ui.find_child("FlaskWithdrawUses",true,false)==null and ui.find_child("FlaskDeposit",true,false).tooltip_text.contains("可反复操作"),"FLASK UI outside battle hides limited-use indicators and explains unlimited transfers")
 var count=presenter.pending.size()+(0 if presenter.active.is_empty() else 1)
 t.check(count>=2 and presenter.pending.any(func(event):return event.source!=""),"FLASK UI interruption fixture includes payment and relic recovery")
 await Pointer.press(t,ui.find_child("FlaskDeposit",true,false));await t.frames()
 t.check(balances_shown(ui,50,10) and count==presenter.pending.size()+(0 if presenter.active.is_empty() else 1),"FLASK UI deposit during feedback updates immediately and preserves earlier action/relic floats")
 await Pointer.press(t,ui.find_child("FlaskWithdraw",true,false));await t.frames()
 var committed=ui.game.export_snapshot()
 var stable=balances_shown(ui,60,0)
 for step in range(count+1):
  presenter._process(presenter.duration)
  stable=stable and balances_shown(ui,60,0)
 presenter.set_process(true)
 t.check(stable and presenter.pending.is_empty() and presenter.active.is_empty() and ui.game.export_snapshot()==committed,"FLASK UI old feedback cannot rewind transferred balances or modify committed state")

# The deposit's turn limit off the battle scene: a preparation gives three deposits a turn and a prison cell one.
# Once spent the key greys in its place and says why; the next turn gives them back. Withdrawals stay unlimited.
static func deposit_turn_limit_off_battle(t) -> void:
 var ui=t.ui
 ui.restart(42);ui.game._finish_battle()
 ui.render();await t.frames()
 t.check(await t.click("reward",{"type":"skip"}) and ui.view.phase=="prepare","FLASK UI enters preparation through reward action")
 ui.game.state.mana=60;ui.game.state.flask_mana=100;ui.render();await t.frames()
 var said=func(id):return DetailHint.entry(ui.find_child(id,true,false)).detail
 t.check(said.call("FlaskDeposit").contains("本回合剩余3次") and said.call("FlaskWithdraw").contains("可反复操作"),"FLASK UI preparation has three deposits and no withdrawal limit")
 for i in range(3): await Pointer.press(t,ui.find_child("FlaskDeposit",true,false))
 t.check(ui.find_child("FlaskDeposit",true,false).disabled and said.call("FlaskDeposit")=="本回合已存入3次。\n本回合可存入0次","FLASK UI third preparation deposit disables only deposit")
 for i in range(5): await Pointer.press(t,ui.find_child("FlaskWithdraw",true,false))
 t.check(balances_shown(ui,80,80) and not ui.find_child("FlaskWithdraw",true,false).disabled and ui.find_child("FlaskDeposit",true,false).disabled,"FLASK UI five preparation withdrawals commit without restoring deposits")
 t.check(await t.click("end") and ui.view.phase=="prepare" and said.call("FlaskDeposit").contains("本回合剩余3次") and not ui.find_child("FlaskDeposit",true,false).disabled,"FLASK UI next preparation turn restores three deposits")
 ui.restart(42,true,"prison_test")
 preload("res://tests/prison_cases.gd").clear_fixture(ui.game)
 ui.game.state.mana=50.0;ui.game.state.flask_mana=100.0
 ui.render();await t.frames()
 said=func(id):return DetailHint.entry(ui.find_child(id,true,false)).detail
 t.check(said.call("FlaskDeposit").contains("本回合剩余1次") and said.call("FlaskWithdraw").contains("可反复操作"),"FLASK UI cell has one deposit and no withdrawal limit")
 await Pointer.press(t,ui.find_child("FlaskDeposit",true,false));await t.frames()
 t.check(ui.view.mana==40 and ui.view.mana_flask.mana==110 and balances_shown(ui,40,110),"FLASK UI cell native deposit updates balances")
 var button=ui.find_child("FlaskDeposit",true,false)
 t.check(button.disabled and said.call("FlaskDeposit")=="本回合已存入1次。\n本回合可存入0次" and not ui.find_child("FlaskWithdraw",true,false).disabled,"FLASK UI exhausted cell deposit explains denial without disabling withdrawal")
 t.check(await t.click("end") and ui.view.phase=="prison","FLASK UI actual cell end advances exploration")
 t.check(said.call("FlaskDeposit").contains("本回合剩余1次") and not ui.find_child("FlaskDeposit",true,false).disabled,"FLASK UI next cell turn restores the one deposit")
