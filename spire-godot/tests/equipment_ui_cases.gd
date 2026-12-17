extends RefCounted
const Queries=preload("res://ui/target_queries.gd")

static func target(t, slot: String, part: String) -> Dictionary:
 var body=t.ui.view.bodies.filter(func(b):return b.id==slot)[0]
 return body.targets.values().filter(func(e):return e.part==part)[0]

static func tools_panel(t) -> String:
 var ui=t.ui
 ui.show_items=true; ui.selected_item=ui.view.items[0].id
 ui.render(); await t.frames()
 return ui.selected_item

# Item cards cut through a native drag of their valid face onto the chosen restraint
# (core/item_cards.gd::sites and ::reason decide the face and target).
static func drag_item_card(t, uid: String, target_id: String) -> bool:
 var ui=t.ui
 var choices=Queries.select(ui.view,"card",{"uid":uid,"target":target_id}).filter(func(c):return c.valid)
 if choices.is_empty(): return false
 var c=choices[0]
 if bool(ui.card_faces.get(uid,false))!=bool(c.payload.free): await t.flip(uid)
 await t.play_body_card(uid,c.payload.slot,c.key)
 return true

# Non-card sources pick like body cards: 「使用挂钩」 opens the pick layer (no drawer, no command)
# titled with the hook's place and uses; hovering a part shows its hook rows; Escape closes with
# the uses unchanged; a single usable part opens focused. An item card in hand opens card mode on
# a click and on a blank-stage drag release alike.
static func noncard_menu(t) -> void:
 var ui=t.ui
 await t.start_practice("Practice_head_harness")
 t.check(await t.click("posture",{"dest":"sit","wall":false}),"HOOK MENU seated practice reaches the hook")
 var before=ui.game.export_snapshot();var uses=ui.view.hook_uses
 await t.open_hook_pick()
 var title=ui.find_child("PlayerPickTitle",true,false)
 t.check(ui._body_overlay_mode()=="pick" and ui.find_child("InformationDrawer",true,false)==null and title!=null and t.visible_text(title).contains(ui.view.hook_location) and t.visible_text(title).contains(str(uses)) and ui.game.export_snapshot()==before,"HOOK MENU the hook button opens the titled pick layer with no drawer and no command")
 var rows=Queries.facts(ui.view,"hook")
 var usable_parts=ui.view.body_groups.filter(func(body):return rows.any(func(r):return r.valid and body.targets.has(r.payload.target)))
 if not rows.is_empty():
  var part=t.hook_part(String(rows[0].payload.target))
  if part!=null: await t.move_mouse(part.get_global_rect().get_center());await t.frames()
  var hover=ui.find_child("TermExplanation",true,false)
  t.check(part!=null and hover!=null and t.visible_text(hover).contains(rows[0].label) and ui.game.export_snapshot()==before,"HOOK MENU hovering a part shows its hook rows without using the hook")
 if usable_parts.size()==1:
  var focus=ui.get_viewport().gui_get_focus_owner()
  t.check(focus!=null and String(focus.name)=="PlayerPart_"+usable_parts[0].id,"HOOK MENU a single usable part opens focused")
 await preload("res://tests/keyboard_ui_cases.gd").tap(t,KEY_ESCAPE)
 t.check(ui._body_overlay_mode()=="" and ui.view.hook_uses==uses and ui.game.export_snapshot()==before,"HOOK MENU Escape closes the pick layer with the hook uses unchanged")
 ui.game._gain_tool("saw");ui.render();await t.frames()
 var item=await tools_panel(t)
 t.check(await t.click("item_use",{"item":item}),"ITEM MENU the item converts into a hand card")
 var uid=ui.game.state.hand.back().uid
 ui.show_items=false;ui.render();await t.frames()
 before=ui.game.export_snapshot()
 await t.open_body_menu(uid);await t.frames()
 var clicked=ui._body_overlay_mode()=="card" and ui.selected_card==uid
 await preload("res://tests/keyboard_ui_cases.gd").tap(t,KEY_ESCAPE)
 var point=t.card_point(uid)
 await t.move_mouse(point);await t.mouse_button(point,MOUSE_BUTTON_LEFT,true);await t.move_mouse(point+Vector2(0,-42),true)
 var spot=t.blank_stage_point()
 await t.move_mouse(spot,true);await t.mouse_button(spot,MOUSE_BUTTON_LEFT,false);await t.frames()
 t.check(clicked and ui._body_overlay_mode()=="card" and ui.selected_card==uid and ui.game.export_snapshot()==before,"ITEM MENU an item card opens card mode on a click and on a blank-stage release alike: "+str([clicked,ui._body_overlay_mode(),ui.selected_card==uid,ui.game.export_snapshot()==before,ui.view.phase]))
 ui._close_body_overlay();ui.restart(42);await t.frames()

static func run(t) -> void:
 var ui=t.ui
 await noncard_menu(t)
 var images=preload("res://data/equipment_images.gd")
 for type in ui.game.Equipment.SHACKLES:
  ui.restart(42)
  var item=preload("res://tests/shackle_cases.gd").install(ui.game,type)
  ui.render();await t.frames();await t.inspect_body(item.slot)
  var row=ui._body_at(item.slot).targets[item.id]
  var card=ui.find_child("EquipmentCard_"+item.id,true,false)
  t.check(row.no_tightness and row.tier==0 and t.visible_text(card).contains("无紧度") and not t.visible_text(card).contains("紧度3档"),"SHACKLE real equipment panel shows no-tightness status")
  t.check(ResourceLoader.exists(row.image) and row.image==images.path({"template":"fine_belt" if item.slot in ["fingers","toes"] else "belt","slot":item.slot,"material":"leather","grade":1,"variant":0}),"SHACKLE panel reuses corresponding leather item image")
  var materials=ui.game.View.portrait_materials(ui.game,[item])
  if item.slot in ["wrist","fingers"]: t.check(materials.upper=="leather","SHACKLE upper portrait reuses leather layer")
  elif item.slot=="ankle": t.check(materials.ankle=="leather","SHACKLE ankle portrait reuses leather layer")
 for family in images.MATERIALS:
  for file in images.MATERIALS[family]:
   var texture=load("res://assets/ui/equipment/"+file+".png") as Texture2D
   var pixels=texture.get_image()
   t.check(pixels.detect_alpha()!=Image.ALPHA_NONE and pixels.get_pixel(0,0).a==0 and pixels.get_used_rect().has_area(),"Equipment material icon has a transparent backing and visible art: "+file)
 ui.restart(42)
 var inner=ui.game._install_assembly("leg","upper","fixture",2,3)
 var outer=ui.game._install_assembly("leg","toes","fixture",2,3)
 t.check(not inner.is_empty() and not outer.is_empty(),"RELEASE layered leg sleeves install through normal factories")
 var inner_band=inner.components.filter(func(e):return e.part=="above_knee")[0]
 var outer_band=outer.components.filter(func(e):return e.part=="above_knee")[0]
 ui.render();await t.frames();await t.inspect_body("thigh")
 t.check(t.action_button("QuickRelease_"+outer_band.id,"node")!=null and ui.find_child("BodySlot_thigh",true,false).get_meta("can_release"),"RELEASE outer unlocked leg band exposes quick release and thigh highlight")
 var inner_card=ui.find_child("EquipmentCard_"+inner_band.id,true,false)
 inner_card.find_child("EquipmentCardDetailsToggle",true,false).pressed.emit();await t.frames()
 t.check(t.visible_text(inner_card).contains("外层仍覆盖"),"RELEASE covered inner leg band explains actual outer-layer blocker")
 ui.game.state.energy=0;ui.render();await t.frames()
 var outer_card=ui.find_child("EquipmentCard_"+outer_band.id,true,false)
 outer_card.find_child("EquipmentCardDetailsToggle",true,false).pressed.emit();await t.frames()
 t.check(t.action_button("QuickRelease_"+outer_band.id,"node")==null and t.visible_text(outer_card).contains("需要1能量"),"RELEASE energy shortage is shown beside the disabled outer-band action")
 ui.restart(42);ui.game.state.equipment.clear()
 var removable=ui.game.add_fixture("mouth",4,10,false,0,"mouth_band")
 ui.render();await t.frames();await t.reveal_body("mouth")
 t.check(ui.find_child("BodySlot_mouth",true,false).get_meta("can_release"),"RELEASE free hands highlight removable mouth equipment")
 await t.inspect_body("mouth")
 var release=t.action_button("QuickRelease_"+removable.id,"node")
 t.check(release!=null and release.is_visible_in_tree(),"RELEASE one-click action visible without opening further details")
 await t.capture("ui-quick-release.png")
 removable.locked=true;ui.render();await t.frames()
 t.check(not ui.find_child("BodySlot_mouth",true,false).get_meta("can_release") and t.action_button("QuickRelease_"+removable.id,"node")==null,"RELEASE locked target has no highlight or quick button")
 t.check(ui.find_child("EquipmentCard_"+removable.id,true,false).find_child("EquipmentActions",true,false).is_visible_in_tree(),"RELEASE single equipment automatically opens its actions")
 t.check(t.visible_text(ui.layout).contains("目标已上锁"),"RELEASE details show actual locked reason instead of hiding the action")
 removable.locked=false;ui.game.state.energy=0;ui.render();await t.frames()
 t.check(not ui.find_child("BodySlot_mouth",true,false).get_meta("can_release"),"RELEASE unavailable energy prevents actionable highlight")
 ui.game.state.energy=3;ui.render();await t.frames()
 var old_energy=ui.game.state.energy
 var old_details=ui.find_child("EquipmentCard_"+removable.id,true,false)
 t.check(await t.click("manual",{"target":removable.id}) and ui.game._equipment(removable.id).is_empty() and ui.game.state.energy==old_energy-1,"RELEASE actual button removes target and pays formal cost")
 await t.frames()
 t.check(not is_instance_valid(old_details) and ui.find_child("EquipmentCard_"+removable.id,true,false)==null,"RELEASE removed restraint releases its old detail nodes")
 t.check(ui.game._equipment_read.is_empty() and ui.candidate_buttons.values().all(func(button):return is_instance_valid(button) and button.is_inside_tree()),"RELEASE no read index or detached action control survives the new state")
 await t.reveal_body("mouth")
 t.check(not ui.find_child("BodySlot_mouth",true,false).get_meta("can_release"),"RELEASE highlight disappears after removal")
 await t.start_practice("Practice_lock_solo")
 var lock_target=ui.game.state.equipment[0]
 await t.inspect_body(lock_target.slot)
 var lock_icon=ui.find_child("EquipmentLock_"+lock_target.id,true,false)
 t.check(lock_icon!=null and not lock_icon.locked,"LOCK ICON unlocked equipment displays open copper lock")
 lock_target.locked=true;ui.render();await t.frames()
 await t.inspect_body(lock_target.slot)
 lock_icon=ui.find_child("EquipmentLock_"+lock_target.id,true,false)
 t.check(lock_icon!=null and lock_icon.locked,"LOCK ICON locked equipment displays closed copper lock")
 await t.capture("ui-equipment-copper-lock.png")
 await t.start_practice("Practice_leg_pair")
 t.check(ui.view.practice_kind=="leg_pair","CATALOG scrolled native menu opens exact selected scenario")
 var body=target(t,"thigh","body")
 var band=target(t,"thigh","above_knee")
 var item=await tools_panel(t)
 t.check(await t.click("item_use",{"item":item}),"LEG take the cutting card from the inventory")
 var blade=ui.game.state.hand.back().uid
 ui.show_items=false;ui.render();await t.frames()
 ui.game._equipment(body.id).durability=1
 ui.render();await t.frames()
 t.check(await drag_item_card(t,blade,body.id),"LEG play the cutting card against the upper sleeve")
 t.check(ui.game._equipment(body.id).is_empty() and not ui.game._equipment(band.id).is_empty() and ui.game.state.links.is_empty(),"LEG displayed independent bands remain equipped independently after cutting the sleeve")
 ui.show_items=false; ui.render(); await t.frames(); await t.inspect_body("thigh")
 t.check(t.visible_text(ui.layout).contains("遗留外带"),"LEG remaining bands are described in visible equipment group")
 await t.capture("ui-27-leg-bands-retained.png")
 var uid=ui.view.hand.filter(func(c):return c.type=="strain")[0].uid
 var c=Queries.find(ui.view,"card",{"uid":uid,"slot":"thigh","target":band.id})
 var expected=c.payload.preview.damage
 var before=ui.game._equipment(band.id).durability
 await t.start_drag(uid,"thigh")
 var drop_index=await t.reveal_drop_target(c.key)
 await t.capture("ui-118-equipment-drag-card.png")
 t.check(ui.drop_targets[c.key].size.y<=90 and preload("res://ui/battle/body_overlay.gd").detail_rect(ui.battle_regions,ui._body_overlay_area()).encloses(ui.drop_panel.get_global_rect()) and not ui.drop_panel.get_global_rect().intersects(ui.body_buttons.thigh.get_global_rect()),"Equipment targets remain compact in the detail column beside their body button")
 var preview_text=t.visible_text(ui.term_popup)
 t.check(preview_text.contains(ui.game.number(expected)+"点挣扎伤害") and not preview_text.contains("能量") and not preview_text.contains("耐久") and ui.drop_targets[c.key].get_parent().find_child("EquipmentTargetImage",true,false)!=null,"Equipment hover shows current typed damage without repeating costs or equipment details")
 await t.release_target(drop_index)
 t.check(is_equal_approx(ui.game._equipment(band.id).durability,before-expected) and ui.view.energy==2,"LEG native drag targets surviving independent band exactly once")

 await t.start_practice("Practice_wrap_left")
 t.check(ui.view.practice_kind=="wrap_left" and ui.view.arms==1 and ui.view.capacity==3,"WRAP one restrained hand counts toward the arm region while retaining one free hand")
 body=target(t,"palm","body")
 item=await tools_panel(t)
 t.check(await t.click("item_use",{"item":item}),"WRAP take the cutting card from the inventory")
 var wrap_blade=ui.game.state.hand.back().uid
 ui.show_items=false;ui.render();await t.frames()
 t.check(await drag_item_card(t,wrap_blade,body.id) and ui.game.state.composites.is_empty(),"WRAP opposite free hand cuts both covered regions through one actual target")

 await t.start_practice("Practice_jacket")
 t.check(ui.view.practice_kind=="jacket" and ui.view.arms==4,"JACKET real menu starts full arm restriction")
 var sleeves=target(t,"wrist","sleeves")
 body=target(t,"wrist","body")
 c=Queries.find(ui.view,"hook",{"target":sleeves.id})
 # The pick layer shows the sleeves' hook row on hover, blocked with its structural reason.
 await t.open_hook_pick()
 var sleeve_part=t.hook_part(sleeves.id)
 if sleeve_part!=null: await t.move_mouse(sleeve_part.get_global_rect().get_center());await t.frames()
 var sleeve_hover=ui.find_child("TermExplanation",true,false)
 t.check(not c.valid and c.reason!="" and sleeve_hover!=null and t.visible_text(sleeve_hover).contains(c.reason),"JACKET structural no-slip target shows its hook reason in the pick layer")
 if ui._close_body_overlay(): ui.render();await t.frames()
 t.check(not Queries.find(ui.view,"hook",{"target":body.id}).valid,"JACKET body hook requires removal of its real attached components")
 await t.capture("ui-28-jacket-structure.png")

 await t.start_practice("Practice_head_harness")
 t.check(ui.view.practice_kind=="head_harness","HEAD menu selects harness scenario")
 t.check(await t.click("posture",{"dest":"sit","wall":false}),"HEAD sitting reaches fixed mid-height hook")
 var eyes=ui.game.equipment_at("eyes")
 var cloth=eyes.filter(func(e):return e.template=="eye_cloth")[0]
 var tape=eyes.filter(func(e):return e.template=="eye_tape")[0]
 c=Queries.find(ui.view,"hook",{"target":cloth.id})
 # The pick layer shows the eyes' hook rows on hover; the blocked mask carries its reason there.
 await t.open_hook_pick()
 var eyes_part=t.hook_part(cloth.id)
 if eyes_part!=null: await t.move_mouse(eyes_part.get_global_rect().get_center());await t.frames()
 var hover=ui.find_child("TermExplanation",true,false)
 t.check(not c.valid and c.reason.contains("更紧") and hover!=null and t.visible_text(hover).contains(c.reason),"HEAD stricter harness blocks this specific mask visibly")
 # The hook lowers to the candidate's after (core/game.gd::hook_facts through lower_durability).
 var tape_hook=Queries.find(ui.view,"hook",{"target":tape.id})
 t.check(await t.click("hook",{"target":tape.id}) and is_equal_approx(ui.game._equipment(tape.id).durability,tape_hook.payload.after),"HEAD equal tightness allows hook and preserves the other mask")
 t.check(ui.game.equipment_at("eyes").size()==2 and ui.game.state.composites.is_empty() and ui.game.Equipment.has_mouth_harness(ui.game.equipment_at("mouth")[0]),"HEAD processing one mask keeps the integrated mouth harness")
 ui.render(); await t.frames(); await t.inspect_body("eyes")
 await t.capture("ui-29-head-comparison.png")

 await t.start_practice("Practice_advanced")
 t.check(ui.view.practice_kind=="advanced" and ui.game.state.equipment.all(func(e):return e.grade==3),"GRADE bottom menu opens real high-grade equipment")
 await t.inspect_body(ui.selected_slot)
 t.check(t.visible_text(ui.layout).contains("魔导纤维绳"),"GRADE material name is shown in equipment information")
 await t.capture("ui-30-advanced-catalog.png")
