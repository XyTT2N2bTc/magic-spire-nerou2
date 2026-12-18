extends RefCounted
const Pointer=preload("res://tests/target_sidebar_ui_cases.gd")
const Queries=preload("res://ui/target_queries.gd")
static func run(t) -> void:
 var ui=t.ui
 ui.game.state.wall="normal";ui.game.state.wall_distance=4
 var e=ui.game._install_template("belt","thigh",4,10,false,"fixture",1,0,0,"thigh_root")
 ui.render();await t.frames()
 var card=ui.game.command_facts().filter(func(c):return c.payload.get("target","")==e.id and c.payload.get("mode","")=="slip")[0]
 t.check(card.payload.preview.position.factor==1.5,"MOTION UI active candidate carries factor")
 var before=ui.game.state.version
 await Pointer.press(t,t.action_button("WallMove_toward","node"))
 t.check(ui.game.state.version==before+1 and is_equal_approx(ui.game._equipment(e.id).durability,2.5),"MOTION UI real movement applies passive once")
 var panel=ui.find_child("PlayerActionFeedback",true,false)
 t.check(panel!=null and t.visible_text(panel).contains("2.5"),"MOTION UI existing feedback displays actual loss")
 t.check(ui.view.logs.any(func(log):return log.data.has("passive_slip")),"MOTION UI visible logs retain structured explanation")
 t.check(not ui.view.summary.contains("倍率") and ui.view.summary.contains("耐久－1.5"),"MOTION UI main summary stays short while formulas remain in logs")
 t.check(preload("res://ui/combat_feedback.gd").movement_changes(ui.view,ui.view).is_empty(),"MOTION UI redraw cannot replay historical movement damage")
 await t.capture("ui-112-slip-motion.png")

 await t.start_practice("Practice_leg_pair")
 t.check(ui.view.practice_kind=="leg_pair" and ui.game.state.composites.size()==2 and ui.game.state.links.is_empty(),"PRACTICE sleeve pair opens from the menu with two independent assemblies")
 t.check(ui.view.practice_options.all(func(entry):return entry.id not in ["links","component_links"]) and ui.view.practice_options.any(func(entry):return entry.id=="shoulder_links"),"PRACTICE menu retains shoulder straps and omits retired rope entries")
 ui.restart(42,true,"equipment");await t.frames()
 var target=ui.game.equipment_at("calf")[0]
 target.durability=target.maximum*0.4
 # A second calf piece gives the part two usable rows, so the part click lists its cells.
 ui.game.add_fixture("calf",100,100);ui.render();await t.frames()
 var uid=ui.view.hand.filter(func(c):return c.type=="slip")[0].uid
 if ui.card_faces.get(uid,false): await t.flip(uid)
 card=Queries.find(ui.view,"card",{"uid":uid,"target":target.id})
 var durability=target.durability;var damage=card.payload.preview.damage
 t.check(card.valid and card.payload.preview.link_factor==1.0,"SLIP UI reads shared preview")
 await t.start_drag(uid,"calf")
 # The release opened the restraint picker: the calf frame's details show the row's numeric
 # before/after (release_preview.headline) at the ordinary multiplier, never the ×1.25 one.
 var shown=await t.restraint_detail(t.restraint_frame("",card.key))
 t.check(shown.contains(String(card.release_preview.headline)) and String(card.release_preview.headline)!="" and not shown.contains("×1.25"),"SLIP UI shows final slip damage at the ordinary multiplier"+": "+shown)
 await t.capture("ui-ordinary-slip.png")
 await t.release_target(await t.reveal_drop_target(card.key))
 t.check((ui.game._equipment(target.id).is_empty() if damage>=durability else is_equal_approx(ui.game._equipment(target.id).durability,durability-damage)),"SLIP UI native drag matches preview")
