extends RefCounted
const Pointer=preload("res://tests/target_sidebar_ui_cases.gd")
const Game=preload("res://tests/game_fixture.gd")
const Queries=preload("res://ui/target_queries.gd")

static func run(t) -> void:
 var ui=t.ui
 await t.start_practice("Practice_special_equipment")
 t.check(ui.view.pressure.value==8 and ui.body_buttons.hands==ui.body_buttons.palm and ui.body_buttons.hands==ui.body_buttons.fingers and ui.body_buttons.feet==ui.body_buttons.toes,"SPECIAL UI merged controls preserve physical aliases")
 for id in ["HeroOverload","HeroMana"]:
  var bar=ui.find_child(id,true,false)
  t.check(bar!=null and bar.is_visible_in_tree() and bar.value==(8.0 if "Overload" in id else 100.0),"SPECIAL UI real resource meter "+id)
 t.check(ui.find_child("HeroOverloadValue",true,false).text=="8" and ui.find_child("HeroOverloadMaximum",true,false).text=="/100" and ui.find_child("HeroManaValue",true,false).text=="100/100","SPECIAL UI meters show their values")
 t.check(ui.find_child("HeroMana",true,false).position.y>=ui.find_child("HeroArt",true,false).get_rect().end.y,"SPECIAL UI hero mana meter sits below hero feet")
 t.check(ui.find_child("HeroOverload",true,false).get_global_rect().end.x<ui.layout.body.get_node("Canvas/EquipmentPortrait").get_global_rect().position.x,"SPECIAL UI the pleasure pillar leaves the portrait and its installed tools uncovered")
 var before=ui.game.export_snapshot()
 var text=await t.inspect_texts("special_2")
 t.check(text.contains("马眼") and text.contains("8毫米×20厘米硅胶马眼棒") and text.contains("耐久"),"SPECIAL UI named penis subslots show actual equipment durability")
 t.check(text.contains("高潮时滑脱伤害") and text.contains("6－紧度2－等级2＝2") and text.contains("凸粒隔着肉棒正面清楚鼓起"),"SPECIAL UI urethral rod detail shows current formula and physical stimulation")
 t.check(not text.contains("专用位置") and not text.contains("/7"),"SPECIAL UI shares the ordinary detail card without special capacity banner")
 t.check(ui.game.export_snapshot()==before,"SPECIAL UI inspecting sex toys is zero cost")
 await t.capture("ui-104-special-slots-and-meters.png")
 await t.close_information()
 t.check(await t.click("end") and await t.click("end"),"SPECIAL UI advances timed effects through normal end turn")
 t.check((await t.inspect_texts("special_1")).contains("电量剩余6回合"),"SPECIAL UI displays the real remaining battery after two player turns")
 await t.close_information()
 # Merged hand list keeps concrete equipment targets from both locations.
 ui.game=Game.new(42)
 var palm=ui.game.add_fixture("palm",4)
 var fingers=ui.game.add_fixture("fingers",4)
 ui.render();await t.frames()
 t.check(t.visible_text(await t.inspect_body("hands",palm.id)).contains("手掌") and t.visible_text(await t.inspect_body("hands",fingers.id)).contains("手指"),"SPECIAL UI the cards of a merged part retain precise positions")
 var uid=ui.view.hand.filter(func(c):return c.type=="strain")[0].uid
 var c=Queries.find(ui.view,"card",{"uid":uid,"slot":"fingers","target":fingers.id,"free":false})
 var old=ui.game._equipment(fingers.id).durability
 if ui.card_faces.get(uid,false): await t.flip(uid)
 await t.start_drag(uid,"hands")
 t.check(t.picker_offers(c.key),"SPECIAL UI merged hand drag exposes physical finger target")
 await t.release_target(await t.reveal_drop_target(c.key))
 t.check(ui.game._equipment(fingers.id).get("durability",0)<old and ui.game._equipment(palm.id).durability==4,"SPECIAL UI drag damages only selected physical part")
 # Full-width resource bars remain readable after a viewport resize.
 ui.get_window().size=Vector2i(1280,720);await t.frames();ui.render();await t.frames()
 for id in ["HeroOverload","HeroMana"]:
  t.check(Rect2(Vector2.ZERO,ui.get_viewport_rect().size).encloses(ui.find_child(id,true,false).get_global_rect()),"SPECIAL UI resized meter remains in viewport "+id)
 ui.get_window().size=Vector2i(1600,900);await t.frames()
 await t.capture("ui-105-compact-resource-meters.png")
 # The same drag interface handles each special root, including stacked neighbours.
 ui.game=Game.new(42)
 var first=ui.game._install_special("shaft_ring_low","special_2_a")
 var second=ui.game._install_special("full_cup_medium","special_2_a")
 ui.render();await t.frames()
 text=await t.inspect_texts("special_2")
 var line=ui.find_child("RestraintRegionLine_region_intimate",true,false)
 var unworn=ui.find_child("RestraintPlateFree",true,false)
 t.check(text.contains("柱身") and not text.contains("容量") and ui.view.body_groups.filter(func(b):return b.id=="special_2")[0].count==2,"SPECIAL UI uses the ordinary position display without capacity counters")
 t.check(line!=null and line.text.contains("2") and not line.text.contains("/") and unworn!=null and ui.view.body_groups.filter(func(b):return b.id=="special_1")[0].name in Array(unworn.text.trim_prefix("自由：").split("、")),"SPECIAL UI the plate shows the actual equipment count and names the empty part plainly")
 t.check(ui.game.SpecialEquipment.used_capacity(ui.game.state.special_equipment,"special_2_a")==2 and ui.game._install_special("urethral_full_cup_high","special_2_a").is_empty(),"SPECIAL UI simplification preserves formal capacity restrictions")
 await t.close_information()
 uid=ui.view.hand.filter(func(h):return h.type=="strain")[0].uid
 c=Queries.find(ui.view,"card",{"uid":uid,"target":second.id,"free":false})
 if ui.card_faces.get(uid,false): await t.flip(uid)
 await t.start_drag(uid,"special_2")
 t.check(t.picker_offers(c.key),"SPECIAL UI special body drag exposes individual root")
 var collateral=ui.game.Cards.Splash.select(ui.game,c.payload).filter(func(hit):return hit.target==first.id)[0].preview.damage
 await t.capture("ui-108-special-equipment-drag.png")
 await t.release_target(await t.reveal_drop_target(c.key))
 t.check(ui.game._equipment(second.id).durability<12.8 and is_equal_approx(ui.game._equipment(first.id).durability,8-collateral),"SPECIAL UI drag commits the selected root and current same-position splash")

 # Existing crotch equipment supplies a shared link target in both body regions.
 ui.game=Game.new(42);ui.game.state.equipment=[];ui.game.state.composites=[];ui.game.state.links=[]
 var anchor=ui.game._install_special("crotch_rope_low","special_3_a")
 var thigh=ui.game.add_fixture("thigh",8)
 var link=ui.game._install_link(anchor.id,thigh.id,8,"fixture")
 ui.render();await t.frames()
 t.check(t.visible_text(await t.inspect_body("special_3",link.id)).contains(link.name),"CROTCH LINK UI special region displays existing shared rope")
 await t.close_information()
 uid=ui.view.hand.filter(func(h):return h.type=="strain")[0].uid
 c=Queries.find(ui.view,"card",{"uid":uid,"target":link.id,"slot":"special_3_a"})
 if ui.card_faces.get(uid,false): await t.flip(uid)
 await t.start_drag(uid,"special_3")
 t.check(c.valid and t.picker_offers(c.key),"CROTCH LINK UI special-side drag uses formal rope candidate")
 var damage=c.payload.preview.damage
 collateral=ui.game.Cards.Splash.select(ui.game,c.payload).filter(func(hit):return hit.target==anchor.id)[0].preview.damage
 var initial_durability=[link.durability,anchor.durability,thigh.durability]
 t.check(damage<initial_durability[0] and collateral<initial_durability[1],"CROTCH LINK UI fixture preserves both anchors for the opposite-side inspection")
 await t.release_target(await t.reveal_drop_target(c.key))
 t.check(not ui.game._equipment(link.id).is_empty() and not ui.game._equipment(anchor.id).is_empty() and is_equal_approx(ui.game._equipment(link.id).durability,initial_durability[0]-damage) and is_equal_approx(ui.game._equipment(anchor.id).durability,initial_durability[1]-collateral) and ui.game._equipment(thigh.id).durability==initial_durability[2],"CROTCH LINK UI charges the selected rope, splashes its shared position and preserves the other endpoint")
 t.check(t.visible_text(await t.inspect_body("thigh",link.id)).contains(link.name),"CROTCH LINK UI opposite region displays same surviving rope")

 # Chastity roots and their linked reinforcement remain separate visible targets.
 await t.close_information()
 ui.game=Game.new(42,false,"equipment",true,true,25)
 var lock=ui.game._install_special("negative_vibrator_lock_catheter_high","special_2_a",3)
 ui.render();await t.frames()
 t.check(ui.view.pressure.maximum==130 and ui.view.body_groups.filter(func(b):return b.id=="special_2")[0].count==2,"CHASTITY UI projects the raised climax threshold and counts lock plus reinforcement")
 var strap_text=await t.inspect_texts("special_2")
 var lock_card=await t.inspect_body("",lock.id)
 text=t.visible_text(lock_card)
 t.check(strap_text.contains("高级平板锁加固带") and text.contains("负数跳蛋锁（导尿管）") and text.contains("自动上锁") and text.contains("消耗能量行动") and text.contains("当前系数3＝18") and text.contains("锁内震动系数0.4"),"CHASTITY UI shows the current stimulation and retention formulas: "+text)
 var lock_icon=lock_card.find_child("EquipmentLock_"+lock.id,true,false) if lock_card!=null else null
 t.check(lock.locked and lock_icon!=null and lock_icon.locked and lock_icon.lockable and text.contains("已上锁"),"CHASTITY UI shows the auto-locked root with the normal closed-lock icon and explicit state")
 await t.capture("ui-118-chastity-lock.png")
 # Unlocked owner with a tighter attached band: selection and damage use real facts.
 ui.game.state.equipment.clear();ui.game.state.composites.clear();ui.game.state.links.clear()
 lock.locked=false;lock.durability=lock.maximum*0.8
 var strap=ui.game.state.special_equipment.filter(func(e):return e.owner_id==lock.id)[0]
 var strain_card=preload("res://tests/curse_cases.gd").give(ui.game,"strain")
 ui.render();await t.frames()
 var strain_action=Queries.find(ui.view,"card",{"uid":strain_card.uid,"target":lock.id,"free":false})
 t.check(strain_action.valid and strain_action.release_preview.after==0,"PLATE STRAIN UI previews whole removal with attached band")
 await t.start_drag(strain_card.uid,"special_2")
 await t.release_target(await t.reveal_drop_target(strain_action.key))
 t.check(ui.game._equipment(lock.id).is_empty() and ui.game._equipment(strap.id).is_empty(),"PLATE STRAIN UI real drag removes owner and its band together")

 # Full-cup fixing bands share the component projection without borrowing lock state.
 await t.close_information()
 ui.game=Game.new(42)
 var cup=ui.game._install_special("urethral_full_cup_medium","special_2_a",3)
 ui.render();await t.frames()
 t.check(ui.view.body_groups.filter(func(body):return body.id=="special_2")[0].count==2 and not ui.game.SpecialEquipment.portrait_layers(ui.game.state.special_equipment).has("flat_lock_reinforcement"),"CUP BAND UI counts cup and component without showing plate-lock art")
 text=await t.inspect_texts("special_2")
 t.check(text.contains("中级马眼全包榨精杯") and text.contains("中级榨精杯固定带") and text.contains("滑脱需先切断固定带") and not text.contains("已上锁"),"CUP BAND UI shows the real owner, component and removal rule without lock controls")
