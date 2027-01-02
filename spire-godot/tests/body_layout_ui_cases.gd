extends RefCounted
const Pointer=preload("res://tests/target_sidebar_ui_cases.gd")
const Queries=preload("res://ui/target_queries.gd")
const BattleMetrics=preload("res://ui/battle/battle_metrics.gd")
const Motion=preload("res://ui/battle/battle_motion.gd")

static func run(t) -> void:
 var display=preload("res://tests/display_ui_cases.gd")
 display.r4_display_points_do_not_read_rows(t)
 display.r4_display_facts_match_determination(t)
 var ui=t.ui
 await nipple_region(t)
 var portrait=ui.find_child("EquipmentPortrait",true,false)
 var panel=ui.find_child("BodyEquipmentPanel",true,false)
 t.check(portrait.texture.get_image().detect_alpha()!=Image.ALPHA_NONE and portrait.stretch_mode==TextureRect.STRETCH_KEEP_ASPECT_CENTERED,"BODY transparent original portrait keeps aspect ratio")
 var slots=["region_head","region_upper","region_intimate","region_lower"]
 var plus=panel.get_node("Canvas/BodyPlus")
 t.check(slots.all(func(slot):return ui.body_buttons[slot]==plus) and panel.get_global_rect().encloses(plus.get_global_rect()) and plus.get_global_rect().end.y<panel.get_global_rect().get_center().y,"BODY the four regions index the + entry at the top of the column")
 t.check(ui.find_child("RestraintPicker",true,false)==null and ui.find_child("EquipmentDetails",true,false)==null,"BODY compact sidebar starts with no layer over the stage")
 await t.capture("ui-83-portrait-equipment-sidebar.png")
 await t.start_practice("Practice_head_harness")
 var before=ui.game.export_snapshot()
 var masks=ui._body_at("eyes").sections[0].equipment
 var told=[]
 for piece in masks: told.append(t.visible_text(await t.inspect_body("eyes",piece.id)))
 t.check(told.size()==2 and range(2).all(func(i):return told[i].contains(masks[i].name) and told[i].contains(masks[i].layer_label+" · "+masks[i].material_name)) and ui.game.export_snapshot()==before,"BODY each of two masks on one part has a detail card of its own with its name, layer and material, and reading them changes nothing: "+str(told))
 await t.capture("ui-84-body-equipment-details.png")
 await Pointer.press(t,ui.layout.body.get_node("Canvas/BodyPlus"))
 var uid=ui.view.hand.filter(func(c):return c.type=="slip")[0].uid
 var held=t.card_point(uid)
 await t.lift(held)
 t.check(ui.find_child("EquipmentPortrait",true,false).is_visible_in_tree(),"BODY existing portrait stays visible while dragging to equipment")
 await t.capture("ui-85-body-card-drop.png")
 await t.move_mouse(Vector2(1100,90),true)
 await t.move_mouse(held,true)
 await t.mouse_button(held,MOUSE_BUTTON_LEFT,false)
 t.check(ui.game.export_snapshot()==before and ui._body_overlay_mode()=="","BODY a card dragged over the stage and back to the hand spends nothing and opens nothing")
 await t.start_practice("Practice_jacket")
 var jacket=await t.inspect_body("hands")
 var shared=ui.find_child("RestraintPicker",true,false)
 t.check(jacket!=null and t.visible_text(jacket).contains("左手掌、右手掌") and shared._data.frames.filter(func(f):return f.target==shared._data.frames.filter(func(g):return g.id==shared.pinned)[0].target).size()==1,"BODY a shared jacket has one frame, and its card names both palms: "+t.visible_text(jacket))
 await t.capture("ui-109-compact-jacket-card.png")
 await Pointer.press(t,ui.layout.body.get_node("Canvas/BodyPlus"))
 await shared_hand_target(t)
 await selection_focus(t)
 await single_click_play(t)
 await release_preview(t)
 await portrait_resize(t)
 await applied_regions(t)
 await look_layer(t)
 await card_part_list(t)
 await drag_overlay(t)
 await hero_scope(t)
 await fireball_hero_pick(t)
 await fireball_hero_drop(t)
 await fireball_pick_exit(t)
 await fireball_pick_choose(t)
 await fireball_pick_rebuild(t)
 await fireball_link_ends(t)
 await bind_pick_overlay(t)
 await restraint_pick_entry(t)
 await restraint_pick_exit(t)
 await restraint_pick_under_dim(t)
 await restraint_pick_gray(t)
 await restraint_pick_tint(t)
 await restraint_pick_stale(t)
 await restraint_pick_confirm(t)
 await restraint_offer_reuse(t)
 await restraint_rebuild_lookup(t)
 await restraint_rank_order(t)
 await restraint_pick_settle(t)
 await restraint_witch_picker(t)
 await restraint_pick_pages(t)
 await look_frames(t)
 await look_detail(t)
 await look_release(t)
 await look_follow(t)
 await look_view_pages(t)
 await look_pages(t)
 await look_words(t)
 var link_fix=await restraint_link_ends(t)
 if link_fix.picker!=null:
  restraint_link_wired(t,link_fix)
  restraint_link_ring(t,link_fix.picker)
 await restraint_link_tab(t,link_fix)
 await restraint_link_splash(t,link_fix)
 var gray_fix=await link_gray_fixture(t)
 restraint_link_gray_reason(t,gray_fix)
 restraint_link_end_key(t,gray_fix)
 await restraint_link_gray_submit(t,gray_fix)
 restraint_link_layout(t)
 restraint_callout_layout(t)
 restraint_layout_avoid(t)
 restraint_leader_bends(t)
 await restraint_spread_fold(t)
 await restraint_frame_grade(t)
 await restraint_stack_count(t)
 await restraint_ring_gradient(t)
 restraint_expand_geometry(t)
 await restraint_expand_overlay(t)
 await restraint_close_swallow(t)
 await restraint_motion(t)
 await restraint_detail_clear(t)
 restraint_durability_stroke(t)
 await restraint_name_wrap(t)

static func portrait_resize(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames()
 var panel=ui.layout.body
 var original=panel.get_global_rect()
 var portrait=panel.get_node("Canvas/EquipmentPortrait")
 var entry=panel.get_node("Canvas/BodyPlus")
 var parts=[portrait,entry]
 var rectangles=parts.map(func(node):return node.get_global_rect())
 var before=ui.game.export_snapshot()
 panel.size.y=300;await t.frames(5)
 for node in parts:
  t.check(panel.get_global_rect().encloses(node.get_global_rect()),"PORTRAIT shortened column contains "+String(node.name))
 t.check(portrait.stretch_mode==TextureRect.STRETCH_KEEP_ASPECT_CENTERED,"PORTRAIT shortened image preserves its full aspect and keeps the + entry on it")
 await t.capture("ui-body-short.png")
 await Pointer.press(t,entry)
 t.check(t.looking(),"PORTRAIT shortened column still opens the look at what is worn")
 if t.looking(): await Pointer.press(t,ui.find_child("RestraintClose",true,false))
 t.check(ui.find_child("RestraintPicker",true,false)==null,"PORTRAIT the close key of the overview plate closes it")
 panel.size=original.size;ui.render(ui.view);await t.frames(5)
 t.check(parts.map(func(node):return node.get_global_rect())==rectangles and ui.game.export_snapshot()==before,"PORTRAIT restoring dock height restores all artwork geometry without gameplay changes")
 await t.capture("ui-body-restored.png")

static func nipple_region(t) -> void:
 var ui=t.ui
 ui.restart(42)
 ui.game._install_special("nipple_clamp_low","special_1_a")
 ui.render();await t.frames()
 var upper=ui.view.body_regions.filter(func(region):return region.id=="region_upper")[0]
 var intimate=ui.view.body_regions.filter(func(region):return region.id=="region_intimate")[0]
 var nipple=ui.view.body_groups.filter(func(body):return body.id=="special_1")[0]
 t.check(not upper.members.any(func(body):return body.id=="special_1") and intimate.members.map(func(body):return body.id)==["special_1","special_2","special_3"],"BODY nipple group belongs to genital region")
 t.check(intimate.targets.keys()==nipple.targets.keys() and not upper.targets.keys().any(func(id):return nipple.targets.has(id)),"BODY nipple equipment and release targets project only through genital region")
 var nipple_card=await t.inspect_body("special_1")
 t.check(nipple_card!=null and ui.find_child("RestraintPicker",true,false)._data.frames.all(func(f):return f.part!="special_1" or f.region=="region_intimate"),"BODY a nipple piece is looked at under the genital region")
 ui.restart(42);await t.frames()

# The look at what is worn as a layer over the stage: the "+", the body key and a touch open it; the
# "+" and the body key close it at once, pinned detail card or not; Escape, a right click, the Android back
# key and a blank press take the detail card first and the layer next, and only then does the back key reach the
# menu. A drawer or a new game closes it, and it cancels a held end turn. Nothing of this changes the game. Boundary: the
# opening room has no body layer, so the body key opens nothing there and takes nothing from the next Escape.
static func look_layer(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var touch_input=preload("res://tests/touch_ui_cases.gd")
 empty_body(t)
 ui.game.add_fixture("thigh",60,100);ui.game.add_fixture("ankle",4,10)
 ui.render();await t.frames()
 var panel=ui.layout.body
 var portrait=panel.get_node("Canvas/EquipmentPortrait")
 var entry=panel.get_node("Canvas/BodyPlus")
 var compact=panel.get_global_rect()
 var before=ui.game.export_snapshot()
 var shut=func():return not t.looking() and not ui.show_body and ui.find_child("RestraintPicker",true,false)==null and ui.find_child("BattleFilter",true,false)==null and portrait.visible and ui.game.export_snapshot()==before
 t.check(entry.get_global_rect().size.y>=56 and entry.get_global_rect().size.x>=56,"LOOK look_layer: the + entry meets the hit floor")
 await Pointer.press(t,entry)
 t.check(t.looking() and ui.find_child("RestraintPlate",true,false)!=null and ui.find_child("BodyOverlay",true,false)==null and not portrait.visible and ui.game.export_snapshot()==before,"LOOK look_layer: the + opens the picker with its own portrait in place of the column's, without a command")
 await t.capture("ui-portrait-expanded.png")
 var at_once=[]
 for way in ["plus","key"]:
  for pin in [false,true]:
   if pin: await t.inspect_body("thigh")
   elif not t.looking(): await keys.tap(t,KEY_B)
   var was=[t.looking(),(ui.find_child("RestraintDetail",true,false)!=null)==pin]
   if way=="plus": await Pointer.press(t,entry)
   else: await keys.tap(t,KEY_B)
   at_once.append(was+[shut.call()])
 t.check(at_once.all(func(r):return not false in r),"LOOK look_layer: a second press of the + or of the body key closes the layer at once, pinned card or not: "+str(at_once))
 var steps={}
 for way in ["escape","right","back","blank"]:
  await t.inspect_body("thigh")
  var out=[ui.find_child("RestraintDetail",true,false)!=null]
  for i in 2:
   var filter=ui.find_child("BattleFilter",true,false)
   if filter==null: break
   var corner=filter.get_global_rect().end-Vector2(12,12)
   if way=="escape": await keys.tap(t,KEY_ESCAPE)
   elif way=="back": ui._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await t.frames()
   else:
    var button=MOUSE_BUTTON_RIGHT if way=="right" else MOUSE_BUTTON_LEFT
    await t.move_mouse(corner);await t.mouse_button(corner,button,true);await t.mouse_button(corner,button,false)
   out.append(t.looking() and ui.find_child("RestraintDetail",true,false)==null if i==0 else shut.call() and not ui.show_menu)
  steps[way]=out
 t.check(steps.values().all(func(r):return r==[true,true,true]),"LOOK look_layer: each way back takes the detail card first and the layer next: "+str(steps))
 ui._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await t.frames()
 t.check(ui.show_menu,"LOOK look_layer: the next Android back reaches the menu")
 ui._close_drawers();ui._refresh_drawers();await t.frames()
 await keys.tap(t,KEY_B)
 await keys.tap(t,KEY_L)
 t.check(ui.show_log and shut.call(),"LOOK look_layer: opening a drawer closes the layer")
 ui._close_drawers();ui._refresh_drawers();await t.frames()
 ui.keyboard_input.settings.hold_end=true
 await keys.key(t,KEY_E)
 t.check(not ui.keyboard_input.end_hold.is_empty(),"LOOK look_layer: fixture arms an actual end-turn hold")
 await Pointer.press(t,entry)
 await keys.key(t,KEY_E,false)
 await t.create_timer(0.6).timeout;await t.frames()
 t.check(ui.keyboard_input.end_hold.is_empty() and ui.keyboard_input.held_keys.is_empty() and ui.game.export_snapshot()==before,"LOOK look_layer: looking cancels the pending hold and clears held shortcuts")
 await keys.tap(t,KEY_ESCAPE)
 await keys.key(t,KEY_E)
 t.check(not ui.keyboard_input.end_hold.is_empty(),"LOOK look_layer: the released shortcut works again afterwards")
 await keys.key(t,KEY_E,false)
 ui.keyboard_input.settings.hold_end=false
 await Pointer.press(t,entry)
 ui.restart(42);await t.frames()
 t.check(ui.find_child("RestraintPicker",true,false)==null and ui.layout.body.get_global_rect()==compact,"LOOK look_layer: a new game starts with the layer closed")
 ui.game.state.equipment.clear();ui.game.add_fixture("thigh",60,100);ui.render();await t.frames()
 before=ui.game.export_snapshot()
 ui.layout.scale=Vector2(0.85,0.85);ui.layout.position=Vector2(35,25);await t.frames()
 await touch_input.tap(t,ui.layout.body.get_node("Canvas/BodyPlus"))
 var touched=t.looking()
 var frame=t.restraint_frame("thigh")
 if frame!=null: await touch_input.tap(t,frame)
 t.check(touched and ui.find_child("RestraintDetail",true,false)!=null and ui.game.export_snapshot()==before,"LOOK look_layer: in a scaled layout a touch opens the layer and a tap on a frame pins its card, without a command")
 ui.layout.scale=Vector2.ONE;ui.layout.position=Vector2.ZERO
 ui.game=preload("res://tests/departure_cases.gd").fixture("basics")
 ui._reset_interface(ui.game.get_view());ui.render();await t.frames()
 before=ui.game.export_snapshot()
 await keys.tap(t,KEY_B)
 var opening=[ui.view.phase=="departure",not ui.show_body,ui.find_child("RestraintPicker",true,false)==null]
 await keys.tap(t,KEY_ESCAPE)
 opening.append_array([ui.show_menu,ui.game.export_snapshot()==before])
 t.check(not false in opening,"LOOK look_layer: in the opening room, which draws no body layer, the body key opens nothing and the next Escape opens the menu at once: "+str(opening))
 ui._close_drawers();ui._refresh_drawers()
 ui.restart(42);await t.frames()

static func applied_regions(t) -> void:
 var ui=t.ui
 ui.game=preload("res://tests/enemy_cases.gd").encounter("double_rope")
 ui._reset_interface(ui.game.get_view());ui.render();await t.frames()
 var dock=ui.layout.body
 var plus=dock.get_node("Canvas/BodyPlus")
 t.check(ui.view.body_regions.all(func(region):return ui.body_buttons[region.id]==plus),"AUTO REGION closed overlay indexes every region on the + entry")
 t.check(ui.find_child("BodyOverlay",true,false)==null and ui.find_children("BodySlot_*","",true,false).is_empty() and ui.find_child("EquipmentDetails",true,false)==null and ui.find_child("ExpandPortrait",true,false)==null,"AUTO REGION closed page has no part list, details or portrait zoom")
 t.check(ui.expanded_body_regions.is_empty() and not plus.get_meta("hinted") and not plus.get_node("BodyPlusHint").visible,"AUTO REGION new battle does not mark starting equipment")
 var before=ui.game.export_snapshot()
 ui.command_router.emit(String(Queries.find(ui.view,"flow",{"kind":"end"}).payload.get("kind","")),Queries.find(ui.view,"flow",{"kind":"end"}),ui.view.version-1);await t.frames()
 t.check(ui.expanded_body_regions.is_empty() and ui.game.export_snapshot()==before,"AUTO REGION rejected action never marks a region or changes state")
 t.check(await t.click("end"),"AUTO REGION enemy application uses actual end-turn submission")
 var affected=ui.view.body_regions.filter(func(region):return not region.targets.is_empty())
 t.check(not affected.is_empty() and affected.all(func(region):return region.id in ui.expanded_body_regions) and plus.get_meta("hinted") and plus.get_node("BodyPlusHint").visible,"AUTO REGION new enemy restraints light the + hint dot")
 t.check(not ui.show_body and ui.find_child("BodyOverlay",true,false)==null and ui.find_child("EquipmentDetails",true,false)==null,"AUTO REGION does not force an inspection overlay")
 var region_id=ui.expanded_body_regions.back()
 await Pointer.press(t,plus)
 t.check(t.looking() and ui.expanded_body_regions.is_empty() and not plus.get_meta("hinted"),"AUTO REGION the hinted + shows every piece at once, so every hint is seen")
 before=ui.game.export_snapshot()
 ui.show_body=false;ui.render();await t.frames()
 t.check(ui.expanded_body_regions.is_empty() and not plus.get_meta("hinted") and not plus.get_node("BodyPlusHint").visible and ui.game.export_snapshot()==before,"AUTO REGION seen hints survive redraw without gameplay changes")
 t.check(await t.click("end") and region_id not in ui.expanded_body_regions,"AUTO REGION reinforcement of existing equipment does not mark the region again")
 # Equal-count replacement must compare IDs, not aggregate region counts.
 var old=ui.game.get_view()
 var item=ui.game.state.equipment[0]
 item.id="auto_region_replacement"
 var updated=ui.game.get_view()
 var sidebar=preload("res://ui/shell/body_sidebar.gd")
 before=ui.game.export_snapshot()
 sidebar.expand_applied(ui,old,updated);ui.render(updated);await t.frames()
 t.check(region_id in ui.expanded_body_regions and ui.game.export_snapshot()==before,"AUTO REGION equal-count replacement marks the region using read-only projection")
 ui.expanded_body_regions.clear()
 old.phase="rest"
 sidebar.expand_applied(ui,old,updated)
 t.check(ui.expanded_body_regions.is_empty(),"AUTO REGION nonbattle actions do not mark regions")
 ui.restart(42);await t.frames()

static func release_preview(t) -> void:
 var ui=t.ui
 ui.restart(42);ui.game.state.equipment.clear();ui.game._discard_end()
 ui.game.state.wall="normal"
 var target=ui.game.add_fixture("wrist",10,10)
 target.locked=true
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"strain")
 ui.game.add_fixture("ankle",4,10)
 var before=ui.game.export_snapshot()
 ui.selected_card=card.uid;ui.card_faces[card.uid]=false;ui.selected_slot="wrist";ui.show_body=true
 ui.render();await t.frames()
 var c=Queries.find(ui.view,"card",{"uid":card.uid,"target":target.id,"free":false})
 var result=c.release_preview
 t.check(c.valid and result.modifiers.any(func(text):return text.contains("锁具 ×0.5")),"RELEASE reduced damage identifies the actual lock factor")
 t.check(ui.game.export_snapshot()==before and result.before==10 and is_equal_approx(result.after,10-c.payload.preview.damage),"RELEASE projected numbers match authoritative damage without mutating resources/RNG")
 # The release card shows its rows in the restraint picker: the target frame's detail carries the
 # numeric before/after headline instead of the default formula text.
 var text=await t.hover_detail(t.restraint_frame("wrist",target.id))
 t.check(ui._body_overlay_mode()=="restraint" and text.contains(result.headline) and not text.contains("手部辅助）"),"RELEASE numeric before/after replaces default formula text: "+text)
 await t.capture("ui-release-numeric-preview.png")
 await t.pick_body_part("wrist")
 t.check(is_equal_approx(ui.game._equipment(target.id).durability,result.after) and ui.game.state.energy==before.energy-c.cost,"RELEASE actual commit equals numeric prediction and charges exactly once")
 # Display order follows physical layers, not action eligibility: a highest-tightness
 # inner piece can still be a legitimate strain target under the original rules.
 ui.game.state.equipment.clear();ui.game._discard_end()
 var inner=ui.game.add_fixture("wrist",8,10);inner.layer=0
 var outer=ui.game.add_fixture("wrist",4,10);outer.layer=1
 before=ui.game.export_snapshot();ui.selected_card="";ui.show_body=true;ui.selected_slot="region_upper"
 ui.render();await t.frames()
 var body=ui._body_at("wrist")
 t.check(body.sections[0].equipment[0].id==outer.id and body.targets[inner.id].covers==[ui.game._equipment_name(outer)],"RELEASE same-point layer order and covering label use actual equipment facts")
 t.check(ui.game.export_snapshot()==before and ui.view.body_regions.size()==4,"RELEASE region inspection remains read-only and preserves all four entrances")
 await t.capture("ui-release-region-layers.png")

# Only one selectable restraint (the single-equipment shortcut is gone): a click on the card enters
# the restraint picker with that frame focused and sends nothing; the frame click submits once with
# the current face. Boundaries: Space after a keyboard select submits only as the second step; a
# blocked single frame shows its reason and submits nothing; a stale view never spends. Nearest
# counterexamples: several restraints open unfocused; the capture bar beside one restraint keeps
# the explicit choice.
static func single_click_play(t) -> void:
 var ui=t.ui
 var curse=preload("res://tests/curse_ui_cases.gd")
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 for type in ["strain","concentration"]:
  ui.restart(42);ui.game.state.equipment.clear();ui.game._discard_end()
  ui.game.state.wall="normal"
  var target=ui.game.add_fixture("ankle",400,1000)
  var card=preload("res://tests/curse_cases.gd").give(ui.game,type)
  ui.selected_slot="wrist";ui.card_faces[card.uid]=type=="concentration"
  ui.render();await t.frames()
  var before=ui.game.export_snapshot()
  var c=Queries.find(ui.view,"card",{"uid":card.uid,"target":target.id,"free":ui.card_faces[card.uid]})
  await curse.click_card(t,card.uid);await t.frames()
  var picker=ui.find_child("RestraintPicker",true,false)
  t.check(c.valid and picker!=null and picker.focus_id==target.id and ui.game.export_snapshot()==before and ui.card_buttons.has(card.uid),"SINGLE CLICK a single selectable restraint enters the picker focused, with no command: "+type)
  if picker!=null: await t.click_control(picker.find_child("RestraintFrame_"+target.id,true,false));await t.frames()
  t.check(ui.game.state.version==before.version+1 and ui.game.state.energy==before.energy-c.cost,"SINGLE CLICK the focused frame click pays once using the current face: "+type)
  t.check(not ui.card_buttons.has(card.uid) and is_equal_approx(ui.game._equipment(target.id).durability,400-c.payload.preview.damage),"SINGLE CLICK removes the played card and applies exactly the formal preview: "+type)
  t.check(ui.selected_card=="" and ui.find_child("RestraintPicker",true,false)==null and ui.find_child("PlaySelectedCard",true,false)==null,"SINGLE CLICK has no second target or play confirmation: "+type)
 # Keyboard: the number key enters focused (no command), Space submits the focused frame once.
 ui.restart(42);ui.game.state.equipment.clear();ui.game._discard_end()
 var kept=ui.game.add_fixture("ankle",400,1000)
 var key_card=preload("res://tests/curse_cases.gd").give(ui.game,"strain")
 ui.card_faces[key_card.uid]=false;ui.render();await t.frames()
 var key_before=ui.game.export_snapshot()
 await keys.tap(t,KEY_1+ui.view.hand.find(ui.view.hand.filter(func(h):return h.uid==key_card.uid)[0]))
 var key_picker=ui.find_child("RestraintPicker",true,false)
 var entered=key_picker!=null and key_picker.focus_id==kept.id and ui.game.export_snapshot()==key_before
 await keys.tap(t,KEY_SPACE);await t.frames()
 t.check(entered and ui.game.state.version==key_before.version+1 and not ui.card_buttons.has(key_card.uid),"SINGLE CLICK keyboard: select enters focused with no command, Space submits once: entered="+str(entered))
 # Boundary: one usable frame among gray ones (a leg-only card, the wrist occupied but ineligible)
 # still opens focused on the usable one, with no command.
 ui.restart(42);ui.game.state.equipment.clear();ui.game._discard_end()
 ui.game.state.wall="normal";ui.game.state.wall_distance=0
 var leg=ui.game.add_fixture("ankle",4,10);ui.game.add_fixture("wrist",4,10)
 var legs=preload("res://tests/curse_cases.gd").give(ui.game,"crossed_legs")
 ui.render();await t.frames()
 var leg_before=ui.game.export_snapshot()
 await curse.click_card(t,legs.uid);await t.frames()
 var leg_picker=ui.find_child("RestraintPicker",true,false)
 var leg_frames=leg_picker.find_children("RestraintFrame_*","",true,false) if leg_picker!=null else []
 t.check(leg_picker!=null and leg_frames.size()==2 and leg_picker.focus_id==leg.id and leg_frames.filter(func(f):return String(f.get_meta("frame_kind",""))=="open").size()==1 and ui.game.export_snapshot()==leg_before,"SINGLE CLICK one usable frame among gray ones opens focused on it, with no command: focus="+(leg_picker.focus_id if leg_picker!=null else "<none>"))
 await keys.tap(t,KEY_ESCAPE)
 ui.restart(42);ui.game.state.equipment.clear();ui.game._discard_end()
 var target=ui.game.add_fixture("ankle",400,1000)
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"strain")
 ui.selected_slot="eyes";ui.game.add_fixture("wrist",4,10);ui.render();await t.frames()
 var before=ui.game.export_snapshot()
 await curse.click_card(t,card.uid);await t.frames()
 var many=ui.find_child("RestraintPicker",true,false)
 t.check(ui.game.state==before and ui.selected_card==card.uid and many!=null and many.focus_id=="","SINGLE CLICK multiple physical restraints continue to require target selection")
 await keys.tap(t,KEY_ESCAPE)
 ui.game.state.equipment=ui.game.state.equipment.filter(func(e):return e.id==target.id)
 ui.render();await t.frames()
 ui.game.state.version+=1
 before=ui.game.export_snapshot()
 await curse.click_card(t,card.uid);await t.frames()
 var stale=t.restraint_frame("ankle",target.id)
 if stale!=null: await t.click_control(stale);await t.frames()
 t.check(ui.game.state==before and ui.card_buttons.has(card.uid) and ui.notice.contains("状态已更新") and ui._body_overlay_mode()=="restraint" and ui.layout.get_node_or_null("RestraintPicker")!=null and ui.layout.get_node("RestraintPicker").has_node("RestraintFrame_"+target.id),"SINGLE CLICK stale view cannot spend a card through the picker; the rejected submit leaves the picker in place: picker="+str(ui.layout.get_node_or_null("RestraintPicker")!=null))
 await keys.tap(t,KEY_ESCAPE)
 await t.start_practice("Practice_guard")
 ui.game.state.equipment.clear();ui.game.state.links.clear();ui.game.state.composites.clear()
 ui.game._discard_end();ui.game.add_fixture("wrist",4,10)
 ui.game.CaptureBind.apply_bind(ui.game,ui.game.state.enemies[0])
 card=preload("res://tests/curse_cases.gd").give(ui.game,"strain")
 ui.render();await t.frames();before=ui.game.export_snapshot()
 await curse.click_card(t,card.uid);await t.frames()
 t.check(not ui.view.guard_bind.is_empty() and ui.game.state==before and ui.selected_card==card.uid and ui._body_overlay_mode()=="restraint","SINGLE CLICK capture bar plus one restraint preserves explicit choice")
 await keys.tap(t,KEY_ESCAPE)

static func selection_focus(t) -> void:
 var ui=t.ui
 var curse=preload("res://tests/curse_ui_cases.gd")
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 ui.restart(42);ui.game.state.equipment.clear();ui.game._discard_end()
 ui.game.state.wall="normal";ui.game.state.wall_distance=0
 var ankle=ui.game.add_fixture("ankle",4,10)
 var wrist=ui.game.add_fixture("wrist",4,10)
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"crossed_legs")
 ui.render();await t.frames()
 var before=ui.game.export_snapshot()
 await curse.click_card(t,card.uid)
 var picker=ui.find_child("RestraintPicker",true,false)
 var ankle_frame=picker.find_child("RestraintFrame_"+ankle.id,true,false) if picker!=null else null
 var wrist_frame=picker.find_child("RestraintFrame_"+wrist.id,true,false) if picker!=null else null
 t.check(ankle_frame!=null and wrist_frame!=null and String(ankle_frame.get_meta("frame_kind",""))=="open" and String(wrist_frame.get_meta("frame_kind",""))!="open","FOCUS leg-only card offers a usable leg frame and grays the occupied but ineligible wrist")
 t.check(ankle_frame!=null and wrist_frame!=null and not ankle_frame.get_node("RestraintFrameArt/DurabilityStroke").blocked and wrist_frame.get_node("RestraintFrameArt/DurabilityStroke").blocked,"FOCUS valid and invalid restraint frames differ visibly")
 var candidate=Queries.find(ui.view,"card",{"uid":card.uid,"target":ankle.id,"free":false})
 await t.capture("ui-card-target-focus.png")
 await keys.tap(t,KEY_ESCAPE)
 # Face flip (in hand, picker closed): the next entry follows the flipped face's offers.
 var hand_id=ui.card_buttons[card.uid].get_instance_id()
 await t.flip(card.uid)
 t.check(ui.card_buttons[card.uid].get_instance_id()==hand_id and ui.game.export_snapshot()==before,"FOCUS face flip retains the hand control and gameplay state")
 var flipped=Queries.release_offers(ui.view,{"card_uid":card.uid,"free":true,"version":ui.view.version},ui.view.version)
 await curse.click_card(t,card.uid);await t.frames()
 if flipped.is_empty():
  t.check(ui._body_overlay_mode()!="restraint","FOCUS face flip refreshes formal availability: the flipped face aims at no restraint")
 else:
  picker=ui.find_child("RestraintPicker",true,false)
  for c in flipped:
   var f=picker.find_child("RestraintFrame_"+String(c.payload.target),true,false) if picker!=null else null
   t.check(f!=null and String(f.get_meta("frame_kind",""))==("open" if c.valid else "blocked"),"FOCUS face flip refreshes formal availability: "+String(c.payload.target))
 await keys.tap(t,KEY_ESCAPE)
 await t.flip(card.uid)
 ui.game.state.energy=0;ui.render();await t.frames()
 await curse.click_card(t,card.uid);await t.frames()
 ankle_frame=t.restraint_frame("ankle",ankle.id)
 t.check(ankle_frame!=null and String(ankle_frame.get_meta("frame_kind",""))=="blocked","FOCUS insufficient energy grays the otherwise valid frame")
 candidate=Queries.find(ui.view,"card",{"uid":card.uid,"target":ankle.id,"free":false})
 var shown=await t.hover_detail(t.restraint_frame("ankle",ankle.id))
 t.check(shown.contains(candidate.reason),"FOCUS auto-selected blocked equipment keeps its exact unavailable reason: "+shown)
 await keys.tap(t,KEY_ESCAPE)
 t.check(ui.find_child("RestraintPicker",true,false)==null and not ui.body_buttons.ankle.has_meta("target_selectable") and ui.body_buttons.ankle.modulate==Color.WHITE,"FOCUS cancel restores ordinary body appearance")
 ui.game.state.energy=3
 ui.game.add_fixture("ankle",4,10)
 ui.render();await t.frames()
 t.check(ui._body_card_actions("ankle",card.uid).filter(func(c):return c.payload.free==false).size()==2,"FOCUS multiple restraints each have a selectable or dimmed entry")

static func shared_hand_target(t) -> void:
 var ui=t.ui
 var curse=preload("res://tests/curse_ui_cases.gd")
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 ui.game=preload("res://tests/game_fixture.gd").new(42)
 var tape=ui.game._install_template("tape","fingers",12.8,16,false,"fixture",2)
 var root=ui.game._install_assembly("glove","long","fixture",2,2)
 var body=ui.game._composite_body(root)
 var wrist=ui.game._install_template("belt","wrist",4,10,false,"fixture")
 ui.render();await t.frames()
 var uid=ui.view.hand.filter(func(c):return c.type=="slip")[0].uid
 if ui.card_faces.get(uid,false): await t.flip(uid)
 var before=ui.game.export_snapshot()
 var choices=ui._body_card_actions("hands",uid)
 var shell=choices.filter(func(c):return c.payload.target==body.id)[0]
 var inner=choices.filter(func(c):return c.payload.target==tape.id)[0]
 await curse.click_card(t,uid);await t.frames()
 var shell_frame=t.restraint_frame("hands",body.id)
 var inner_frame=t.restraint_frame("hands",tape.id)
 var shell_text=await t.hover_detail(shell_frame)
 var inner_text=await t.hover_detail(inner_frame)
 t.check(shell.reason.contains("肩带") and not shell.reason.contains("最外层") and shell_text.contains(shell.reason),"BODY glove entry names the shoulder restriction instead of labeling every hand target inner: "+shell_text)
 t.check(inner.reason.contains(body.name) and inner.reason.contains("覆盖") and inner_text.contains(inner.reason),"BODY inner tape entry identifies the glove covering it: "+inner_text)
 if inner_frame!=null: await t.click_control(inner_frame)
 t.check(ui.game.export_snapshot()==before and ui.card_buttons.has(uid) and ui._body_overlay_mode()=="restraint","BODY rejected inner-tape frame click does not spend energy, consume card or change RNG")
 await keys.tap(t,KEY_ESCAPE)
 # Clear actual blockers through the existing damage/cleanup path, then use
 # the same deduplicated candidate through the picker.
 ui.game._apply_equipment_damage(root.components.filter(func(e):return e.part=="left")[0],100,"cut")
 ui.game._apply_equipment_damage(wrist,100,"cut");ui.game._cleanup()
 ui.render();await t.frames()
 choices=ui._body_card_actions("hands",uid)
 shell=choices.filter(func(c):return c.payload.target==body.id)[0]
 var inner_again=choices.filter(func(c):return c.payload.target==tape.id)[0]
 t.check(shell.valid and not inner_again.valid,"BODY removing shoulder and wrist cover enables only the outer glove")
 var durability=body.durability;var damage=shell.payload.preview.damage;var energy=ui.view.energy
 # Before committing, the outer frame shows its cost and the covered inner frame its reason.
 var hover_before=ui.game.export_snapshot()
 await curse.click_card(t,uid);await t.frames()
 var outer_shown=await t.hover_detail(t.restraint_frame("hands",body.id))
 var inner_shown=await t.hover_detail(t.restraint_frame("hands",tape.id))
 t.check(outer_shown.contains(" · "+str(shell.cost)+"能量") and inner_again.reason!="" and inner_shown.contains(inner_again.reason) and ui.game.export_snapshot()==hover_before,"BODY same region distinguishes selectable outer piece from dimmed blocked inner piece: "+outer_shown+" | "+inner_shown)
 await t.capture("ui-body-target-brightness.png")
 var outer_frame=t.restraint_frame("hands",body.id)
 if outer_frame!=null: await t.click_control(outer_frame);await t.frames()
 t.check(is_equal_approx(ui.game._equipment(body.id).get("durability",0),maxf(0,durability-damage)) and ui.view.energy==energy-shell.cost,"BODY deduplicated glove target still commits the original candidate once")

# The part menu of a chosen card whose face aims at no restraint: four region tabs with the worn count and
# severity, the parts of the one region on show, a meter for an occupied part's outer piece, every
# button at least a hit tall on both grains, and a region taller than its column scrolling in place. Turning the
# tabs and drawing again submit nothing.
static func card_part_list(t) -> void:
 var ui=t.ui
 await menu_fixture(t,["upper_arm","ankle"])
 var panel=ui.layout.body
 t.check(Rect2(panel.position,panel.size)==ui.battle_regions.portrait_transit,"PART MENU card_part_list: the portrait column body fills its transitional rect")
 var before=ui.game.export_snapshot()
 var uid=await t.open_part_menu("upper_arm")
 var overlay=ui.find_child("BodyOverlay",true,false)
 t.check(uid!="" and overlay!=null and ui.find_child("EquipmentDetails",true,false)!=null,"PART MENU card_part_list: fixture opens the part menu of a card that aims at no restraint")
 if overlay==null: return
 var region=ui.view.body_regions.filter(func(r):return r.id=="region_upper")[0]
 t.check(overlay.find_children("BodyRegion_*","Button",true,false).size()==4 and ui.find_children("BodySlot_*","",true,false).size()==region.members.size() and region.members.all(func(body):return overlay.find_child("BodySlot_"+body.id,true,false)!=null) and overlay.get_node("BodyOverlayBackdrop").color.a>=0.9 and not ui.battle_regions.portrait_column.intersects(overlay.get_global_rect()),"PART MENU card_part_list: four tabs and only the shown region's parts over an opaque backdrop clear of the portrait column")
 # Severity: the fractional degree of the rules, not the rounded level; the head and the intimate region have none.
 t.check(region.severity.value==ui.game.restraint_degree("arms") and region.severity.value==0.5 and overlay.find_child("BodyRegion_region_upper",true,false).text.contains("0.5/4") and ui.view.body_regions.filter(func(r):return r.id in ["region_head","region_intimate"]).all(func(r):return r.severity.is_empty()),"PART MENU card_part_list: a region tab keeps the fractional severity, and the regions without a degree invent none")
 var outer=ui._body_at("upper_arm").sections.filter(func(s):return not s.equipment.is_empty())[0].equipment[0]
 var meter=ui.body_buttons.upper_arm.get_node("BodyDurability")
 t.check(is_equal_approx(meter.value,outer.durability) and is_equal_approx(meter.max_value,outer.maximum) and meter.mouse_filter==Control.MOUSE_FILTER_IGNORE,"PART MENU card_part_list: a part's meter shows its outer piece and takes no clicks")
 uid=await t.open_part_menu("ankle")
 t.check(uid!="" and ui._body_overlay_region()=="region_lower" and ui.find_child("BodySlot_upper_arm",true,false)==null and ui.body_buttons.thigh.get_theme_font_size("font_size")>=14,"PART MENU card_part_list: the menu opens on the region of the chosen part, its names at a readable size")
 # The floor is the live HIT token; a phone density (1080 high, 405 dpi: HIT 102) goes through
 # the same pure token and region functions the host caches, then the host table is restored.
 var desk_table=ui.battle_regions
 var short={}
 for dpi in [float(DisplayServer.screen_get_dpi()),405.0]:
  var tokens=BattleMetrics.tokens(BattleMetrics.dp_per_logical(1080 if dpi==405.0 else float(DisplayServer.screen_get_size().y),dpi))
  ui.battle_regions=BattleMetrics.regions(desk_table.canvas,tokens)
  ui.render(ui.view);await t.frames()
  var layer=ui.find_child("BodyOverlay",true,false)
  short[tokens.hit]=["closed"] if layer==null else layer.find_children("*","Button",true,false).filter(func(b):return b.is_visible_in_tree() and b.size.y<tokens.hit).map(func(b):return [String(b.name),b.size.y])
 ui.battle_regions=desk_table;ui.render(ui.view);await t.frames()
 t.check(short.values().all(func(r):return r.is_empty()) and short.keys().max()>56,"PART MENU card_part_list: tabs and parts meet the hit floor on both grains: "+str(short))
 overlay=ui.find_child("BodyOverlay",true,false)
 var scroll=overlay.find_child("BodyRegionContent_region_lower",true,false)
 scroll.size.y=ui.body_buttons.thigh.size.y*1.5;await t.frames(3)
 t.check(scroll.get_v_scroll_bar().max_value>scroll.size.y and overlay.find_children("*","Button",true,false).all(func(b):return not b.is_visible_in_tree() or scroll.is_ancestor_of(b) or overlay.get_global_rect().encloses(b.get_global_rect())),"PART MENU card_part_list: a region taller than its column scrolls in place and every tab stays inside the layer")
 await Pointer.press(t,ui.body_buttons.region_upper)
 t.check(ui._body_overlay_region()=="region_upper" and ui.find_child("BodyRegionContent_region_lower",true,false)==null and ui.find_child("BodyRegionContent_region_upper",true,false)!=null and ui.selected_card==uid and ui.game.export_snapshot()==before,"PART MENU card_part_list: a tab replaces the shown region, keeps the chosen card and submits nothing")
 await preload("res://tests/keyboard_ui_cases.gd").tap(t,KEY_ESCAPE)

# Battle fixture for the body menu: equipment on `slots`, one `type` card in hand (bound face).
static func menu_fixture(t, slots: Array, type: String="strain") -> Dictionary:
 var ui=t.ui
 ui.restart(42);ui.game.state.equipment.clear();ui.game._discard_end()
 ui.game.state.wall="normal";ui.game.state.wall_distance=0
 for slot in slots: ui.game.add_fixture(slot,4,10)
 var card=preload("res://tests/curse_cases.gd").give(ui.game,type)
 ui.card_faces[card.uid]=false;ui.selected_slot="eyes"
 ui.render();await t.frames()
 return card

static func drag_overlay_fixture(t, wrists: int) -> Dictionary:
 var ui=t.ui
 ui.restart(42);ui.game.state.equipment.clear();ui.game._discard_end()
 ui.game.state.wall="normal"
 for i in wrists: ui.game.add_fixture("wrist",4,10)
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"strain")
 ui.card_faces[card.uid]=false
 ui.render();await t.frames()
 return card

# Dragging a body card equals clicking it on release: in each viewport the drag passes the
# portrait column "+" (held 0.5 s) and the portrait without the body layer ever opening; releasing
# on blank battlefield opens card mode with no command; the hand and the header cancel; the
# receiver built for an older view rejects the release. Boundaries: a card whose rows are all
# blocked still gets the receiver (ui/drag_targets.gd::begin, available empty) and a blank-stage
# release opens card mode showing why, with no command; an item card (a body-group item) opens
# card mode on a click and on a blank-stage release alike. A release on the portrait or over an
# enemy with no row for the card lands as on blank battlefield (a mixed card too; an enemy-only
# card cancels there, a self-target card resolves once); a card aimed at that enemy still resolves
# on it, and a blocked row aimed at it shows its reason there.
static func drag_overlay(t) -> void:
 var ui=t.ui
 var card=await drag_overlay_fixture(t,2)
 var old_size=t.root.size
 for entry in preload("res://tests/display_ui_cases.gd").VIEWPORT_SHOTS:
  var size: Vector2i=entry[0]
  ui.density_override=preload("res://ui/battle/battle_metrics.gd").dp_per_logical(1080,405) if entry[1] else 0.0
  t.root.size=size;await t.frames(8)
  ui._close_body_overlay();ui.render();await t.frames()
  var before=ui.game.export_snapshot()
  var point=t.card_point(card.uid)
  await t.lift(point)
  var seen_modes=[ui._body_overlay_mode()]
  var plus=ui.layout.body.get_node("Canvas/BodyPlus")
  await t.move_mouse(plus.get_global_rect().get_center(),true)
  await t.create_timer(0.5).timeout;await t.frames()
  seen_modes.append(ui._body_overlay_mode())
  await t.move_mouse(ui.layout.body.get_node("Canvas/EquipmentPortrait").get_global_rect().get_center(),true);await t.frames()
  seen_modes.append(ui._body_overlay_mode())
  t.check(t.root.gui_is_dragging() and seen_modes==["","",""] and ui.find_child("BodyOverlay",true,false)==null and ui.drop_targets.is_empty() and ui.find_child("BodyCardPlayArea",true,false)!=null,"DRAG RELEASE drag_overlay: %dx%d a body card drag over the + and the portrait never opens the body layer: %s" % [size.x,size.y,str(seen_modes)])
  # The lit hero frame keeps a margin above the head and below the feet of the stage art, stays
  # inside the battle area and above the hero mana bar, and keeps its horizontal inset.
  var frame=t.hero_target().get_global_rect();var art=ui.layout.get_node("HeroArt").get_global_rect()
  var mana=ui.find_child("HeroMana",true,false).get_global_rect()
  var stage=ui.layout.get_global_transform()*Rect2(384,74,1200,546)
  t.check(frame.position.y<art.position.y-4 and frame.end.y>art.end.y+4 and frame.end.y<=mana.position.y and stage.encloses(frame) and frame.position.x>art.position.x and frame.end.x<art.end.x,"DRAG RELEASE drag_overlay: %dx%d the hero frame leaves room above the head and below the feet, inside the stage and above the mana bar: %s" % [size.x,size.y,str([frame,art,mana.position.y])])
  var spot=t.blank_stage_point()
  await t.move_mouse(spot,true);await t.mouse_button(spot,MOUSE_BUTTON_LEFT,false);await t.frames()
  t.check(ui._body_overlay_mode()=="restraint" and ui.selected_card==card.uid and ui.card_buttons.has(card.uid) and ui.game.export_snapshot()==before,"DRAG RELEASE drag_overlay: %dx%d releasing on blank battlefield opens the restraint picker like a click, with no command" % [size.x,size.y])
  ui._close_body_overlay();ui.render();await t.frames()
  for cancel in ["hand","header"]:
   point=t.card_point(card.uid)
   await t.lift(point)
   var away=Vector2(800,30) if cancel=="header" else t.card_point(card.uid)+Vector2(160,0)
   await t.move_mouse(away,true);await t.mouse_button(away,MOUSE_BUTTON_LEFT,false);await t.frames()
   t.check(ui._body_overlay_mode()=="" and ui.card_buttons.has(card.uid) and ui.game.export_snapshot()==before,"DRAG RELEASE drag_overlay: %dx%d releasing over the %s cancels without opening the body layer" % [size.x,size.y,cancel])
 ui.density_override=0.0
 t.root.size=old_size;await t.frames(8)
 ui._close_body_overlay();ui.render();await t.frames()
 var stale_before=ui.game.export_snapshot()
 var stale_point=t.card_point(card.uid)
 await t.lift(stale_point)
 var stale_spot=t.blank_stage_point()
 ui.view.version+=1
 await t.move_mouse(stale_spot,true);await t.mouse_button(stale_spot,MOUSE_BUTTON_LEFT,false);await t.frames()
 t.check(ui._body_overlay_mode()=="" and ui.card_buttons.has(card.uid) and ui.game.export_snapshot()==stale_before,"DRAG RELEASE drag_overlay: the blank-stage receiver built for an older view rejects the release")
 ui.view.version-=1;ui.render();await t.frames()
 ui.game.state.energy=0;ui.render();await t.frames()
 var blocked_rows=Queries.select(ui.view,"card",{"uid":card.uid})
 var blocked_before=ui.game.export_snapshot()
 var blocked_point=t.card_point(card.uid)
 await t.lift(blocked_point)
 var blocked_zone=ui.find_child("BodyCardPlayArea",true,false)!=null
 var blocked_spot=t.blank_stage_point()
 await t.move_mouse(blocked_spot,true);await t.mouse_button(blocked_spot,MOUSE_BUTTON_LEFT,false);await t.frames()
 t.check(not blocked_rows.is_empty() and blocked_rows.all(func(c):return not c.valid) and blocked_zone and ui._body_overlay_mode()=="restraint" and ui.selected_card==card.uid and ui.card_buttons.has(card.uid) and ui.game.export_snapshot()==blocked_before,"DRAG RELEASE drag_overlay: a card with every row blocked releases on blank battlefield into the restraint picker with no command: "+str([blocked_rows.size(),blocked_zone,ui._body_overlay_mode()]))
 ui._close_body_overlay();ui.render();await t.frames()
 await t.start_practice("Practice_head_harness")
 await t.click("posture",{"dest":"sit","wall":false})
 ui.game._gain_tool("saw");ui.render();await t.frames()
 var item=await preload("res://tests/equipment_ui_cases.gd").tools_panel(t)
 t.check(await t.click("item_use",{"item":item}),"ITEM MENU drag_overlay: the item converts into a hand card")
 var uid=ui.game.state.hand.back().uid
 ui.show_items=false;ui.render();await t.frames()
 var item_before=ui.game.export_snapshot()
 await t.open_body_menu(uid);await t.frames()
 var clicked=ui._body_overlay_mode()=="restraint" and ui.selected_card==uid
 await preload("res://tests/keyboard_ui_cases.gd").tap(t,KEY_ESCAPE)
 var item_point=t.card_point(uid)
 await t.lift(item_point)
 var item_spot=t.blank_stage_point()
 await t.move_mouse(item_spot,true);await t.mouse_button(item_spot,MOUSE_BUTTON_LEFT,false);await t.frames()
 t.check(clicked and ui._body_overlay_mode()=="restraint" and ui.selected_card==uid and ui.game.export_snapshot()==item_before,"ITEM MENU an item card opens the restraint picker on a click and on a blank-stage release alike: "+str([clicked,ui._body_overlay_mode(),ui.selected_card==uid,ui.game.export_snapshot()==item_before,ui.view.phase]))
 ui._close_body_overlay();ui.render();await t.frames()
 # The three battlefield places of one body card: the portrait, an enemy with no row for it
 # (ui/main.gd::_configure_enemy_drop hands it to the drag's battlefield receiver), and blank
 # battlefield above. Nearest counterexample: a card that targets that enemy resolves on it.
 card=await drag_overlay_fixture(t,2)
 var enemy=String(ui.view.enemies[0].id)
 var place_before=ui.game.export_snapshot()
 var place_point=t.card_point(card.uid)
 await t.lift(place_point)
 var hero_spot=t.hero_point()
 await t.move_mouse(hero_spot,true);await t.mouse_button(hero_spot,MOUSE_BUTTON_LEFT,false);await t.frames()
 t.check(ui._body_overlay_mode()=="restraint" and ui.selected_card==card.uid and ui.game.export_snapshot()==place_before,"DRAG RELEASE drag_overlay: a body card released on the portrait opens the restraint picker like a blank-stage release, with no command: "+str([ui._body_overlay_mode(),ui.selected_card==card.uid]))
 ui._close_body_overlay();ui.render();await t.frames()
 # A mixed card (no real card has one: a blocked self-target row beside usable body rows, built by
 # adding the blocked self row to this view's facts): the portrait gives the blank-stage result and
 # shows no rejection while hovered.
 var add_blocked_self=func():
  var self_row=Queries.find(ui.view,"card",{"uid":card.uid,"free":false}).duplicate(true)
  self_row.payload.merge({"target":"self","slot":"","self_target":true},true)
  self_row.valid=false;self_row.reason="blocked self row";self_row.key=String(self_row.get("key",""))+"|self"
  ui.view.display_facts.append(self_row)
 var mixed={}
 for place in ["blank","hero"]:
  add_blocked_self.call()
  await t.lift(t.card_point(card.uid))
  var mixed_spot=t.hero_point() if place=="hero" else t.blank_stage_point()
  await t.move_mouse(mixed_spot,true);await t.frames()
  var mixed_refused=is_instance_valid(ui.term_popup) and ui.term_popup.has_meta("drag_reason")
  await t.mouse_button(mixed_spot,MOUSE_BUTTON_LEFT,false);await t.frames()
  mixed[place]=[mixed_refused,ui._body_overlay_mode(),ui.selected_card==card.uid,ui.game.export_snapshot()==place_before]
  ui._close_body_overlay();ui.render();await t.frames()
 # In this fixture neither the blank-stage nor the portrait release (a click) opens the part layer:
 # the forged invalid self row is handled by the click first.
 t.check(mixed.has("blank") and mixed.blank[0]==false and mixed.blank[3] and mixed.hero==mixed.blank,"DRAG RELEASE drag_overlay: a mixed card with a blocked self row released on the portrait gives the blank-stage result, with no rejection: "+str(mixed))
 place_point=t.card_point(card.uid)
 await t.lift(place_point)
 var over=ui.actor_targets[enemy].get_global_rect().get_center()
 await t.move_mouse(over,true);await t.frames()
 var refused=is_instance_valid(ui.term_popup) and ui.term_popup.has_meta("drag_reason")
 var enemy_lit=ui.actor_targets[enemy].has_meta("idle_normal")
 await t.mouse_button(over,MOUSE_BUTTON_LEFT,false);await t.frames()
 t.check(not refused and not enemy_lit and ui._body_overlay_mode()=="restraint" and ui.selected_card==card.uid and ui.game.export_snapshot()==place_before,"DRAG RELEASE drag_overlay: a body card released over an enemy opens the restraint picker like a blank-stage release, with no rejection or enemy highlight: "+str([refused,enemy_lit,ui._body_overlay_mode(),ui.selected_card==card.uid]))
 ui._close_body_overlay();ui.render();await t.frames()
 var place_stale_before=ui.game.export_snapshot()
 place_point=t.card_point(card.uid)
 await t.lift(place_point)
 ui.view.version+=1
 await t.move_mouse(over,true);await t.mouse_button(over,MOUSE_BUTTON_LEFT,false);await t.frames()
 t.check(ui._body_overlay_mode()=="" and ui.game.export_snapshot()==place_stale_before,"DRAG RELEASE drag_overlay: a release over an enemy built for an older view is rejected")
 ui.view.version-=1;ui.render();await t.frames()
 ui.game.state.equipment.clear();ui.game.add_fixture("palm",10)
 var knife=preload("res://tests/curse_cases.gd").give(ui.game,"pocket_knife")
 ui.card_faces[knife.uid]=false;ui.render();await t.frames()
 var row=Queries.find(ui.view,"card",{"uid":knife.uid,"target":enemy,"free":false})
 var hp=ui.game._enemy(enemy).hp
 # A card aimed only at enemies has no battlefield receiver: the portrait cancels it like blank battlefield.
 var knife_before=ui.game.export_snapshot()
 await t.lift(t.card_point(knife.uid))
 var knife_hero=t.hero_point()
 await t.move_mouse(knife_hero,true);await t.mouse_button(knife_hero,MOUSE_BUTTON_LEFT,false);await t.frames()
 t.check(ui.selected_card!=knife.uid and ui._body_overlay_mode()=="" and ui.card_buttons.has(knife.uid) and ui.game.export_snapshot()==knife_before,"DRAG RELEASE drag_overlay: an enemy-only card released on the portrait cancels, with no command and no selection: "+str([ui.selected_card==knife.uid,ui._body_overlay_mode()]))
 ui._close_body_overlay();ui.render();await t.frames()
 # A row aimed at this enemy that is blocked shows its reason over the enemy and submits nothing
 # (the fireball's rows of this view are marked blocked after the drag starts).
 var blocked_strike_before=ui.game.export_snapshot()
 await t.lift(t.action_button("fireball").get_global_rect().get_center())
 for f in Queries.select(ui.view,"attack",{"type":"fireball"}):
  f.valid=false;f.reason="blocked fireball row"
 var blocked_strike=ui._attack_drop_candidate(ui.active_drag,enemy)
 var strike_over=ui.actor_targets[enemy].get_global_rect().get_center()
 await t.move_mouse(strike_over,true);await t.frames()
 var strike_reason=is_instance_valid(ui.term_popup) and t.visible_text(ui.term_popup).contains("blocked fireball row")
 await t.mouse_button(strike_over,MOUSE_BUTTON_LEFT,false);await t.frames()
 t.check(not blocked_strike.is_empty() and not blocked_strike.valid and strike_reason and ui.game.export_snapshot()==blocked_strike_before,"DRAG RELEASE drag_overlay: a blocked row aimed at the enemy shows its reason over it and submits nothing: "+str([blocked_strike.get("valid",null),strike_reason]))
 ui.render();await t.frames()
 # The cancelled drag of the leaf brought the tree back over the hand.
 t.tap(ui.find_child("ActionMenuButton",true,false))
 await t.drop_card_on_actor(knife.uid,enemy);await t.frames()
 t.check(row.get("valid",false) and ui.game._enemy(enemy).hp<hp and not ui.card_buttons.has(knife.uid),"DRAG RELEASE drag_overlay: a card that targets the enemy still resolves when released on it: "+str([row.get("valid",false),hp,ui.game._enemy(enemy).hp]))
 # A self-target card released on the portrait still resolves once (the cast zone takes it).
 var self_uid=await preload("res://tests/card_interaction_ui_cases.gd").setup(t,"panic")
 var self_before=ui.game.export_snapshot()
 await t.lift(t.card_point(self_uid))
 var self_hero=t.hero_point()
 await t.move_mouse(self_hero,true);await t.mouse_button(self_hero,MOUSE_BUTTON_LEFT,false);await t.frames()
 t.check(ui.game.state.exhaust.any(func(c):return c.uid==self_uid) and ui.game.state.version==self_before.version+1,"DRAG RELEASE drag_overlay: a self-target card released on the portrait resolves once")
 ui._close_body_overlay();ui.restart(42);await t.frames()

# The hero lights while the dragged thing acts on the player, wherever it lands and whatever it
# costs (ui/drag_targets.gd::acts_on_hero): a body card, a body card with every row blocked, a
# self-target card affordable or not, an item card, a posture, the hook button and the fireball
# with a self-release row light it; a card and an action aimed at an enemy (the fireball without
# a self-release row among them) do not. Every end of the drag (a use, a refusal, a cancel)
# restores it.
static func hero_scope(t) -> void:
 var ui=t.ui
 var header=Vector2(800,30)
 var lit={};var after={}
 var card=await drag_overlay_fixture(t,2)
 await t.lift(t.card_point(card.uid))
 lit.body=t.hero_lit()
 var spot=t.blank_stage_point()
 await t.move_mouse(spot,true);await t.mouse_button(spot,MOUSE_BUTTON_LEFT,false);await t.frames()
 after.body_used=t.hero_lit()
 ui._close_body_overlay();ui.render();await t.frames()
 await t.lift(t.card_point(card.uid))
 await t.move_mouse(header,true);await t.mouse_button(header,MOUSE_BUTTON_LEFT,false);await t.frames()
 after.body_cancelled=t.hero_lit()
 ui.game.state.energy=0;ui.render();await t.frames()
 await t.lift(t.card_point(card.uid))
 lit.blocked=t.hero_lit()
 await t.move_mouse(header,true);await t.mouse_button(header,MOUSE_BUTTON_LEFT,false);await t.frames()
 ui.game.state.energy=3;ui.render();await t.frames()
 await t.lift(t.action_button("strike").get_global_rect().get_center())
 lit.strike=t.hero_lit()
 await t.move_mouse(header,true);await t.mouse_button(header,MOUSE_BUTTON_LEFT,false);await t.frames()
 # The fireball acts on the player only through its self-release rows: unlit without the flame
 # flourish, lit once it is played (the body still holds the fixture restraints).
 await t.lift(t.action_button("BasicAttack_fireball","node").get_global_rect().get_center())
 lit.fireball=t.hero_lit()
 await t.move_mouse(header,true);await t.mouse_button(header,MOUSE_BUTTON_LEFT,false);await t.frames()
 await play_flame_flourish(t)
 await t.lift(t.action_button("BasicAttack_fireball","node").get_global_rect().get_center())
 lit.fireball_self=t.hero_lit()
 await t.move_mouse(header,true);await t.mouse_button(header,MOUSE_BUTTON_LEFT,false);await t.frames()
 after.fireball_cancelled=t.hero_lit()
 ui.game.state.energy=3;ui.render();await t.frames()
 ui.game.state.equipment.clear();ui.game.add_fixture("palm",10)
 var knife=preload("res://tests/curse_cases.gd").give(ui.game,"pocket_knife")
 ui.card_faces[knife.uid]=false;ui.render();await t.frames()
 await t.lift(t.card_point(knife.uid))
 lit.knife=t.hero_lit()
 await t.move_mouse(header,true);await t.mouse_button(header,MOUSE_BUTTON_LEFT,false);await t.frames()
 var Cast=preload("res://tests/card_interaction_ui_cases.gd")
 var uid=await Cast.setup(t,"panic")
 await t.lift(t.card_point(uid))
 lit.self=t.hero_lit()
 await t.move_mouse(header,true);await t.mouse_button(header,MOUSE_BUTTON_LEFT,false);await t.frames()
 ui.game.state.energy=0;ui.render();await t.frames()
 await t.lift(t.card_point(uid))
 lit.self_unaffordable=t.hero_lit()
 var field=Vector2(820,340)
 await t.move_mouse(field,true);await t.mouse_button(field,MOUSE_BUTTON_LEFT,false);await t.frames()
 after.self_refused=t.hero_lit()
 await t.start_practice("Practice_head_harness")
 await t.lift(t.action_button("","posture","sit").get_global_rect().get_center())
 lit.posture=t.hero_lit()
 var hero_spot=t.hero_point()
 await t.move_mouse(hero_spot,true);await t.mouse_button(hero_spot,MOUSE_BUTTON_LEFT,false);await t.frames()
 after.posture_used=t.hero_lit()
 var sat=ui.view.posture=="sit"
 ui.game._gain_tool("saw");ui.render();await t.frames()
 var item=await preload("res://tests/equipment_ui_cases.gd").tools_panel(t)
 await t.click("item_use",{"item":item})
 var item_uid=ui.game.state.hand.back().uid
 ui.show_items=false;ui.render();await t.frames()
 await t.lift(t.card_point(item_uid))
 lit.item=t.hero_lit()
 await t.move_mouse(header,true);await t.mouse_button(header,MOUSE_BUTTON_LEFT,false);await t.frames()
 var hook=ui.find_child("OpenRestHook",true,false)
 if hook!=null:
  await t.lift(hook.get_global_rect().get_center())
  lit.hook=t.hero_lit()
  await t.move_mouse(header,true);await t.mouse_button(header,MOUSE_BUTTON_LEFT,false);await t.frames()
  after.hook_cancelled=t.hero_lit()
 t.check(sat and hook!=null,"HERO SCOPE hero_scope: the seated practice reaches the hook: "+str([sat,hook!=null]))
 var expected_lit={"body":true,"blocked":true,"strike":false,"fireball":false,"fireball_self":true,"knife":false,"self":true,"self_unaffordable":true,"posture":true,"item":true,"hook":true}
 t.check(lit==expected_lit,"HERO SCOPE hero_scope: the hero lights for what acts on the player (the fireball with a self-release row) and stays unlit for an enemy-aimed card or action (the fireball without one): "+str(lit))
 t.check(after.values().all(func(on):return not on) and after.size()==6,"HERO SCOPE hero_scope: a use, a refusal and a cancel restore the hero: "+str(after))
 ui._close_body_overlay();ui.restart(42);await t.frames()

# Plays the flame flourish power for real through its card row (the fireball's self-release on the
# outermost restraints); the hand card is given first.
static func play_flame_flourish(t) -> void:
 var ui=t.ui
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"flame_flourish")
 ui.render();await t.frames()
 var power=Queries.find(ui.view,"card",{"uid":card.uid,"free":false})
 ui.command_router.emit(String(power.payload.get("kind","")),power,ui.view.version);await t.frames()

# A battle with the fireball's self-release unlocked, one fixture restraint (durability 60/100) per
# slot of `slots` and energy 8; returns the restraints.
static func fireball_fixture(t, slots: Array) -> Array:
 var ui=t.ui
 empty_body(t)
 ui.game.state.wall="normal";ui.game.state.wall_distance=0;ui.game.state.energy=8
 var targets=[]
 for slot in slots: targets.append(ui.game.add_fixture(slot,60,100))
 await play_flame_flourish(t)
 return targets

# A fresh battle with no restraint, link or composite (each case builds its own body); the ended
# turn is dropped too, so what the case installs is the whole body.
static func empty_body(t) -> void:
 var ui=t.ui
 ui.restart(42);ui.game.state.equipment.clear();ui.game.state.links.clear();ui.game.state.composites.clear();ui.game._discard_end()

# Arms the fireball with F and enters its picker from the hero (the key's own entry into it).
static func fireball_pick(t) -> void:
 await preload("res://tests/keyboard_ui_cases.gd").tap(t,KEY_F)
 await t.click_control(t.hero_target());await t.frames()

# Whether a stage control wears the target highlight (ui/drag_targets.gd::highlight: drag.highlight
# fill, accent.focus border) as its normal style.
static func target_lit(control: Control) -> bool:
 if not is_instance_valid(control): return false
 var style=control.get_theme_stylebox("normal")
 var Palette=preload("res://ui/visual_theme.gd")
 return style is StyleBoxFlat and style.bg_color==Palette.color(&"drag.highlight") and style.border_color==Palette.color(&"accent.focus")

# Stage receivers of the enemies a fireball row can hit now.
static func enemy_targets(t) -> Array:
 var ui=t.ui
 var out=[]
 for e in ui.view.enemies:
  var id=String(e.id)
  if ui.actor_targets.has(id) and bool(Queries.find(ui.view,"attack",{"type":"fireball","form":0,"enemy":id}).get("valid",false)): out.append(ui.actor_targets[id])
 return out

# Fireball self-release through the hero (real input). Armed with F, the hero is a fireball target
# beside the enemies while a self-release row is usable: the enemies and the hero are lit; a click
# on the hero enters the restraint picker with no command, the played-card place showing the
# fireball glyph and the usable restraints as selectable frames; "+" while armed enters the same
# picker, as it does for a chosen card. Nearest counterexample: without the self-release (the flame
# flourish not played), and for the witch, the hero is not lit and a click on it enters nothing.
static func fireball_hero_pick(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var targets=await fireball_fixture(t,["wrist","ankle"])
 var before=ui.game.export_snapshot()
 await keys.tap(t,KEY_F)
 var enemies=enemy_targets(t)
 var armed=ui.keyboard_input.selection.get("type","")=="fireball" and t.hero_lit() and not enemies.is_empty() and enemies.all(func(e):return target_lit(e))
 await t.click_control(t.hero_target());await t.frames()
 var picker=ui.layout.get_node_or_null("RestraintPicker")
 var face=picker.find_child("RestraintPickFace",true,false) if picker!=null else null
 var want=Queries.release_offers(ui.view,{"action_type":"fireball","form":0,"version":ui.view.version},ui.view.version).filter(func(c):return c.valid).map(func(c):return String(c.payload.target))
 var open=(picker.find_children("RestraintFrame_*","",true,false) if picker!=null else []).filter(func(f):return String(f.get_meta("frame_kind",""))=="open").map(func(f):return String(f.get_meta("target","")))
 want.sort();open.sort()
 t.check(armed and picker!=null and ui._body_overlay_mode()=="restraint" and face!=null and String(face.get("kind"))=="fireball" and want.size()==targets.size() and open==want and ui.game.export_snapshot()==before,"FIRE HERO fireball_hero_pick: armed, the enemies and the hero are lit; a hero click enters the picker showing the fireball glyph and the usable restraints, with no command: "+str([armed,picker!=null,face!=null,open,want]))
 await keys.tap(t,KEY_ESCAPE);await keys.tap(t,KEY_ESCAPE)
 await keys.tap(t,KEY_F)
 await t.click_control(ui.layout.body.get_node("Canvas/BodyPlus"));await t.frames()
 var plus=ui._body_overlay_mode()=="restraint" and ui.layout.get_node_or_null("RestraintPicker")!=null and ui.layout.get_node_or_null("BodyOverlay")==null and ui.game.export_snapshot()==before
 await keys.tap(t,KEY_ESCAPE);await keys.tap(t,KEY_ESCAPE)
 t.check(plus,"FIRE HERO fireball_hero_pick: \"+\" while the fireball is armed enters the same picker with no command")
 # Nearest counterexample: no self-release row (the flame flourish not played), and the witch.
 var unlit={}
 var saved=ui.selected_character
 for character in ["original","witch"]:
  ui.selected_character=character
  ui.restart(42);ui.game.state.equipment.clear();ui.game.state.links.clear();ui.game.state.composites.clear()
  ui.game.add_fixture("wrist",60,100);ui.game.add_fixture("ankle",60,100)
  ui.render();await t.frames()
  var idle=ui.game.export_snapshot()
  await keys.tap(t,KEY_F)
  var lit=t.hero_lit()
  await t.click_control(t.hero_target());await t.frames()
  unlit[character]=not lit and ui._body_overlay_mode()=="" and ui.layout.get_node_or_null("RestraintPicker")==null and ui.game.export_snapshot()==idle
  if not ui.keyboard_input.selection.is_empty(): await keys.tap(t,KEY_ESCAPE)
 ui.selected_character=saved
 t.check(unlit.size()==2 and unlit.values().all(func(ok):return ok),"FIRE HERO fireball_hero_pick: without a self-release row (and for the witch) the hero is not lit and a click on it enters nothing: "+str(unlit))
 ui.restart(42);await t.frames()

# Dragging the fireball onto the hero (the hero receiver claims the fireball source): over the hero
# it wears the scope highlight and shows no refusal; the release enters the restraint picker with
# no command; the scene keeps one hero receiver and the DropTarget kinds stay "any" and "card".
# Boundary: every self-release row unusable (marked on this view after the lift) still lights the
# hero, but the release is not taken: no picker, no refusal, nothing changes.
static func fireball_hero_drop(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 await fireball_fixture(t,["wrist","ankle"])
 var before=ui.game.export_snapshot()
 var hero=t.hero_point()
 var tile=t.action_button("BasicAttack_fireball","node")
 # Read when taken: the release renders and frees this tile, and a freed object equals null.
 var tiled=tile!=null
 if tiled: await t.lift(tile.get_global_rect().get_center())
 await t.move_mouse(hero,true)
 var lit=t.hero_lit()
 var refused=is_instance_valid(ui.term_popup) and ui.term_popup.has_meta("drag_reason")
 await t.mouse_button(hero,MOUSE_BUTTON_LEFT,false);await t.frames()
 var refused_after=is_instance_valid(ui.term_popup) and ui.term_popup.has_meta("drag_reason")
 var kinds={}
 for target in ui.find_children("*","Button",true,false):
  if target.get_script()==preload("res://ui/drop_target.gd"): kinds[String(target.accepted_kind)]=true
 var receivers=ui.find_children("HeroDropTarget","",true,false).size()
 t.check(tiled and lit and not refused and not refused_after and ui._body_overlay_mode()=="restraint" and ui.layout.get_node_or_null("RestraintPicker")!=null and ui.game.export_snapshot()==before and receivers==1 and kinds.keys().all(func(k):return k in ["any","card"]),"FIRE HERO fireball_hero_drop: a fireball dragged onto the hero lights it with no refusal and its release enters the picker with no command; one hero receiver, DropTarget kinds any and card: "+str([tiled,lit,refused,refused_after,ui._body_overlay_mode(),receivers,kinds.keys()]))
 await keys.tap(t,KEY_ESCAPE);await keys.tap(t,KEY_ESCAPE)
 tile=t.action_button("BasicAttack_fireball","node")
 tiled=tile!=null
 if tiled: await t.lift(tile.get_global_rect().get_center())
 var rows=Queries.release_offers(ui.view,{"action_type":"fireball","form":0,"version":ui.view.version},ui.view.version)
 for c in rows: c.valid=false
 await t.move_mouse(hero,true)
 var blocked_lit=t.hero_lit()
 var blocked_refused=is_instance_valid(ui.term_popup) and ui.term_popup.has_meta("drag_reason")
 await t.mouse_button(hero,MOUSE_BUTTON_LEFT,false);await t.frames()
 var blocked_refused_after=is_instance_valid(ui.term_popup) and ui.term_popup.has_meta("drag_reason")
 t.check(tiled and not rows.is_empty() and blocked_lit and not blocked_refused and not blocked_refused_after and ui._body_overlay_mode()=="" and ui.layout.get_node_or_null("RestraintPicker")==null and ui.game.export_snapshot()==before,"FIRE HERO fireball_hero_drop: with every self-release row unusable the hero still lights, and a release on it is not taken: no picker, no refusal, nothing changes: "+str([tiled,rows.size(),blocked_lit,blocked_refused,blocked_refused_after,ui._body_overlay_mode()]))
 ui.restart(42);await t.frames()

# Leaving the fireball's picker: Escape, a right click, a press outside it and the back key each
# close the picker on the first press with the fireball still armed (the enemies and the hero lit
# again), and return to normal on the second press; nothing is spent.
static func fireball_pick_exit(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 await fireball_fixture(t,["wrist","ankle"])
 var before=ui.game.export_snapshot()
 var outcome={}
 for way in ["escape","right","outside","back"]:
  await keys.tap(t,KEY_F)
  var blank=t.blank_stage_point()
  await t.click_control(t.hero_target());await t.frames()
  var opened=ui._body_overlay_mode()=="restraint"
  var filter=ui.layout.get_node_or_null("BattleFilter")
  await exit_press(t,way,filter.get_global_rect().get_center() if filter!=null else blank)
  var first=ui.layout.get_node_or_null("RestraintPicker")==null and ui._body_overlay_mode()=="" and ui.keyboard_input.selection.get("type","")=="fireball" and t.hero_lit() and enemy_targets(t).all(func(e):return target_lit(e))
  await exit_press(t,way,blank)
  var second=ui.keyboard_input.selection.is_empty() and not t.hero_lit() and ui._body_overlay_mode()=="" and not ui.show_menu
  outcome[way]=[opened,first,second]
 t.check(outcome.size()==4 and outcome.values().all(func(o):return not o.has(false)) and ui.game.export_snapshot()==before,"FIRE HERO fireball_pick_exit: each exit closes the picker first with the fireball armed and its targets lit, then returns to normal, spending nothing: "+str(outcome))
 ui.restart(42);await t.frames()

# One press of an exit; the right click and the press outside land at `point`.
static func exit_press(t, way: String, point: Vector2) -> void:
 var ui=t.ui
 if way=="escape":
  await preload("res://tests/keyboard_ui_cases.gd").tap(t,KEY_ESCAPE)
 elif way=="back":
  ui._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await t.frames()
 else:
  var button=MOUSE_BUTTON_RIGHT if way=="right" else MOUSE_BUTTON_LEFT
  await t.move_mouse(point);await t.mouse_button(point,button,true);await t.mouse_button(point,button,false);await t.frames()

# Choosing in the fireball's picker: a selectable frame click submits the self-release once through
# the router (energy and mana by its row, the restraint's durability down) and returns to normal;
# a rejected submit whose view was replaced (the armed fireball's version gone) closes the picker
# and the fireball, leaving no browse layer and no dim layer.
static func fireball_pick_choose(t) -> void:
 var ui=t.ui
 var targets=await fireball_fixture(t,["wrist","ankle"])
 var target=targets[0]
 await fireball_pick(t)
 var row=Queries.find(ui.view,"attack",{"type":"fireball","target":String(target.id)})
 var before=ui.game.export_snapshot()
 var frame=t.restraint_frame("",String(target.id))
 var found=frame!=null
 if found: await t.click_control(frame);await t.frames()
 var landed=found and bool(row.get("valid",false)) and ui.game.state.version==before.version+1 and ui.game.state.energy==before.energy-int(row.cost) and is_equal_approx(float(ui.game.state.mana),float(before.mana)-float(row.mana)) and float(ui.game._equipment(String(target.id)).get("durability",60))<60.0 and ui.keyboard_input.selection.is_empty() and ui.layout.get_node_or_null("RestraintPicker")==null and not t.hero_lit()
 t.check(landed,"FIRE HERO fireball_pick_choose: a selectable frame click submits the self-release once, pays its row, wears the restraint and returns to normal: "+str([found,ui.game.state.version-before.version,ui.game.state.energy,before.energy,row.get("cost",-1),ui.game.state.mana,before.mana,row.get("mana",-1),ui.keyboard_input.selection]))
 ui.game.state.combat.attack_uses.erase("fireball");ui.render();await t.frames()
 await fireball_pick(t)
 ui.game.state.version+=1
 var moved=ui.game.export_snapshot()
 frame=t.restraint_frame("",String(target.id))
 var found_moved=frame!=null
 if found_moved: await t.click_control(frame);await t.frames()
 var closed={"found":found_moved,"unchanged":ui.game.export_snapshot()==moved,"mode":ui._body_overlay_mode()=="","show_body":not ui.show_body,"picker":ui.layout.get_node_or_null("RestraintPicker")==null,"browse":ui.layout.get_node_or_null("BodyOverlay")==null,"dim":ui.layout.get_node_or_null("BattleFilter")==null,"cleared":ui.keyboard_input.selection.is_empty()}
 t.check(closed.values().all(func(ok):return ok),"FIRE HERO fireball_pick_choose: a rejected submit whose view was replaced closes the picker and the fireball, leaving no browse or dim layer: "+str(closed))
 ui.restart(42);await t.frames()

# A submit the game refuses on the view the picker was opened on (the fireball's uses spent behind
# it, the version unchanged): the picker is rebuilt in the layout in the same call, still in the
# restraint mode with the fireball armed, and nothing changes.
static func fireball_pick_rebuild(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var targets=await fireball_fixture(t,["wrist","ankle"])
 var target=targets[0]
 await fireball_pick(t)
 # The uses spent behind the shown view (same version): the game refuses the submit. Energy cannot
 # do it here: only the turn's first fireball costs energy (data/basic_attacks.gd::energy_cost).
 ui.game.state.combat.attack_uses["fireball"]=99
 var same=ui.game.export_snapshot()
 var frame=t.restraint_frame("",String(target.id))
 var found=frame!=null
 if found: await t.click_control(frame);await t.frames()
 var rebuilt={"found":found,"unchanged":ui.game.export_snapshot()==same,"mode":ui._body_overlay_mode()=="restraint","picker":ui.layout.get_node_or_null("RestraintPicker")!=null,"armed":ui.keyboard_input.selection.get("type","")=="fireball"}
 t.check(rebuilt.values().all(func(ok):return ok),"FIRE HERO fireball_pick_rebuild: a rejected submit on the same view rebuilds the picker with the fireball still armed: "+str(rebuilt))
 ui.game.state.combat.attack_uses.erase("fireball")
 # Back to normal: each Escape steps back one open layer (the picker, then the parked fireball);
 # with nothing open an Escape would fold the action menu or open the menu drawer.
 for i in 2:
  if ui._body_overlay_mode()!="" or not ui.keyboard_input.selection.is_empty(): await keys.tap(t,KEY_ESCAPE)
 ui.restart(42);await t.frames()

# The fireball on a link (a link rope with ends on two parts) beside an ordinary restraint: its
# self-release row has no slot and acts on the whole link, so both end frames carry it: both are
# selectable and a click on either end submits once (the link's durability, the fireball uses and
# the mana each move once). Nearest counterexample: the uses spent, both ends are blocked with the
# same reason. Boundary: the same body entered with a card keeps per-end rows (an end carries only
# a row of its own slot).
static func fireball_link_ends(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var curse=preload("res://tests/curse_ui_cases.gd")
 empty_body(t)
 ui.game.state.wall="normal";ui.game.state.wall_distance=0;ui.game.state.energy=8
 var anchor=ui.game._install_special("crotch_rope_low","special_3_a")
 var thigh=ui.game.add_fixture("thigh",8)
 var link=ui.game._install_link(anchor.id,thigh.id,30.0,"fixture",3)
 ui.game.add_fixture("wrist",60,100)
 await play_flame_flourish(t)
 var id=String(link.get("id",""))
 var row=Queries.find(ui.view,"attack",{"type":"fireball","target":id})
 await fireball_pick(t)
 var picker=ui.layout.get_node_or_null("RestraintPicker")
 var ends=(picker.find_children("RestraintFrame_*","",true,false) if picker!=null else []).filter(func(f):return String(f.get_meta("target",""))==id)
 var parts=ends.map(func(f):return String(f.get_meta("body_id","")))
 var both=ends.size()==2 and parts[0]!=parts[1] and ends.all(func(f):return String(f.get_meta("frame_kind",""))=="open")
 var before=ui.game.export_snapshot()
 var used=int(ui.game.BasicAttacks.usage(ui.game,"fireball").used)
 var clicks=[]
 for end in (2 if both else 0):
  # The second end starts from the amounts the first click started from, in a fresh picker.
  if end==1:
   for worn_link in ui.game.state.links.filter(func(l):return String(l.id)==id): worn_link.durability=30.0
   ui.game.state.combat.attack_uses["fireball"]=used
   ui.game.state.energy=before.energy;ui.game.state.mana=before.mana
   ui.render();await t.frames()
   await fireball_pick(t)
   picker=ui.layout.get_node_or_null("RestraintPicker")
   row=Queries.find(ui.view,"attack",{"type":"fireball","target":id})
  var from=ui.game.export_snapshot()
  var rested=from.energy==before.energy and is_equal_approx(float(from.mana),float(before.mana)) and int(ui.game.BasicAttacks.usage(ui.game,"fireball").used)==used and ui.game.state.links.any(func(l):return String(l.id)==id and is_equal_approx(float(l.durability),30.0))
  var frame=(picker.find_children("RestraintFrame_*","",true,false) if picker!=null else []).filter(func(f):return String(f.get_meta("target",""))==id and String(f.get_meta("body_id",""))==parts[end])
  var found=frame.size()==1
  if found: await t.click_control(frame[0]);await t.frames()
  var worn=ui.game.state.links.filter(func(l):return String(l.id)==id)
  clicks.append([rested,found,row.get("valid",false),ui.game.state.version-from.version,not worn.is_empty() and float(worn[0].durability)<30.0,int(ui.game.BasicAttacks.usage(ui.game,"fireball").used)-used,float(ui.game.state.mana)<float(before.mana)])
 t.check(clicks==[[true,true,true,1,true,1,true],[true,true,true,1,true,1,true]],"FIRE LINK fireball_link_ends: both link end frames carry the slotless fireball row and are selectable; a click on either end submits once from the same amounts: "+str([ends.size(),parts,both,clicks]))
 ui.game.state.combat.attack_uses["fireball"]=99;ui.render();await t.frames()
 await keys.tap(t,KEY_F)
 await t.click_control(ui.layout.body.get_node("Canvas/BodyPlus"));await t.frames()
 picker=ui.layout.get_node_or_null("RestraintPicker")
 var spent=(picker.find_children("RestraintFrame_*","",true,false) if picker!=null else []).filter(func(f):return String(f.get_meta("target",""))==id)
 var reasons=spent.map(func(f):return String(picker._entry(String(f.name).trim_prefix("RestraintFrame_")).detail))
 var blocked=spent.size()==2 and spent.all(func(f):return String(f.get_meta("frame_kind",""))=="blocked") and reasons[0]!="" and reasons[0]==reasons[1]
 await keys.tap(t,KEY_ESCAPE);await keys.tap(t,KEY_ESCAPE)
 ui.game.state.combat.attack_uses.erase("fireball")
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"strain")
 ui.card_faces[card.uid]=false;ui.render();await t.frames()
 await curse.click_card(t,card.uid);await t.frames()
 picker=ui.layout.get_node_or_null("RestraintPicker")
 var card_ends=(picker.find_children("RestraintFrame_*","",true,false) if picker!=null else []).filter(func(f):return String(f.get_meta("target",""))==id)
 var slots_of={}
 for body in ui.view.body_groups: slots_of[String(body.id)]=body.get("slots",[String(body.id)])
 var rowed=card_ends.filter(func(f):return not picker._frame(String(f.name).trim_prefix("RestraintFrame_")).get("row",{}).is_empty())
 var per_end=card_ends.size()==2 and not rowed.is_empty() and rowed.all(func(f):return String(picker._frame(String(f.name).trim_prefix("RestraintFrame_")).row.payload.get("slot","")) in slots_of.get(String(f.get_meta("body_id","")),[]))
 await keys.tap(t,KEY_ESCAPE)
 t.check(blocked and per_end,"FIRE LINK fireball_link_ends: with the uses spent both ends are blocked with one reason; a card on the same body keeps per-end rows of its own slots: "+str([spent.size(),reasons,card_ends.size(),rowed.size(),per_end]))
 ui.restart(42);await t.frames()

# Capture row and free-face pick inside the overlay.
static func bind_pick_overlay(t) -> void:
 var ui=t.ui
 ui.restart(42,true,"guard")
 preload("res://tests/guard_cases.gd").bind(ui.game,ui.game.state.enemies[0],36.0)
 ui.game.state.equipment.clear();ui.game.state.links.clear();ui.game.state.composites.clear()
 ui.game.state.wall="normal";ui.game.state.energy=5
 ui.game.add_fixture("wrist",4,10);ui.game.add_fixture("wrist",4,10)
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"strain")
 ui.card_faces[card.uid]=false
 ui.render();await t.frames()
 var bind=Queries.find(ui.view,"card",{"uid":card.uid,"target":"guard_bind","free":false})
 var frozen=ui.game.export_snapshot()
 # Mixed target: the capture bar stays in place, raised above the dim layer, while the picker is
 # open (boundary: Escape restores it); a click on it submits the capture row once.
 var row=ui.actor_targets.get("guard_bind")
 var idle_z=row.z_index if is_instance_valid(row) else -1
 await preload("res://tests/curse_ui_cases.gd").click_card(t,card.uid);await t.frames()
 var filter=ui.find_child("BattleFilter",true,false)
 row=ui.actor_targets.get("guard_bind")
 var raised=filter!=null and is_instance_valid(row) and row.is_visible_in_tree() and row.z_index>filter.z_index and ui._body_overlay_mode()=="restraint" and ui.game.export_snapshot()==frozen
 await preload("res://tests/keyboard_ui_cases.gd").tap(t,KEY_ESCAPE)
 row=ui.actor_targets.get("guard_bind")
 t.check(bind.valid and raised and is_instance_valid(row) and row.z_index==idle_z and ui.game.export_snapshot()==frozen,"BIND OVERLAY mixed target: the capture bar rises above the dim layer while the picker is open and drops back on exit: raised="+str(raised))
 # Nearest counterexample: an unusable capture row (no energy) stays under the dim layer, like an
 # unusable cell door; the picker still opens.
 ui.game.state.energy=0;ui.render();await t.frames()
 var broke=ui.game.export_snapshot()
 var dead=Queries.find(ui.view,"card",{"uid":card.uid,"target":"guard_bind","free":false})
 await preload("res://tests/curse_ui_cases.gd").click_card(t,card.uid);await t.frames()
 row=ui.actor_targets.get("guard_bind")
 var dim=ui.find_child("BattleFilter",true,false)
 t.check(not dead.is_empty() and not dead.valid and dim!=null and is_instance_valid(row) and row.z_index<dim.z_index and ui._body_overlay_mode()=="restraint" and ui.game.export_snapshot()==broke,"BIND OVERLAY mixed target: an unusable capture row is not raised above the dim layer")
 await preload("res://tests/keyboard_ui_cases.gd").tap(t,KEY_ESCAPE)
 ui.game.state.energy=5;ui.render();await t.frames()
 row=ui.actor_targets.get("guard_bind")
 if not is_instance_valid(row): return
 await preload("res://tests/curse_ui_cases.gd").click_card(t,card.uid);await t.frames()
 await t.click_control(ui.actor_targets.get("guard_bind"))
 t.check(is_equal_approx(ui.view.guard_bind.value,frozen.guard_bind.progress-bind.payload.preview.damage) and ui.view.energy==frozen.energy-bind.cost and t.visible_text(ui.find_child("HeroGuardBindValue",true,false)).contains(ui.game.number(ui.view.guard_bind.value)) and ui.find_child("RestraintPicker",true,false)==null,"BIND OVERLAY a click on the raised capture bar damages the bind once and the stage bar follows")
 ui.restart(42);ui.game.state.equipment.clear();ui.game._discard_end()
 ui.game.add_fixture("ankle",400,1000)
 var twin=preload("res://tests/curse_cases.gd").give(ui.game,"concentration")
 ui.card_faces[twin.uid]=true
 ui.render();await t.frames()
 frozen=ui.game.export_snapshot()
 # A free-face card dropped on the hero equals clicking it: its single restraint opens focused in
 # the restraint picker, never the pick layer; the frame click resolves it.
 await t.drop_card_on_actor(twin.uid,"hero")
 var twin_picker=ui.find_child("RestraintPicker",true,false)
 var twin_entered=not ui.player_pick and twin_picker!=null and twin_picker.focus_id!="" and ui.card_buttons.has(twin.uid)
 if twin_entered: await t.click_control(twin_picker.find_child("RestraintFrame_"+twin_picker.focus_id,true,false));await t.frames()
 t.check(twin_entered and not ui.player_pick and not ui.card_buttons.has(twin.uid),"PICK OVERLAY a free-face drop on the hero opens its single restraint focused, with no pick layer; the frame click resolves it")

# Restraint picker (a derived body-overlay mode for release cards), entry: a release card click
# enters without a command; every restraint on the body gets one frame (selectable,
# judged-but-blocked, or refused by the rule layer); the dim layer is on and the portrait column
# draws no portrait. Nearest counterexample: a card aiming at no restraint never opens the picker.
# Exits are restraint_pick_exit's, gray frames restraint_pick_gray's, the hand tint
# restraint_pick_tint's, the source leaving the hand restraint_pick_stale's, the confirm
# restraint_pick_confirm's.
static func restraint_pick_entry(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var curse=preload("res://tests/curse_ui_cases.gd")
 var card=await menu_fixture(t,["wrist","ankle","thigh"])
 var source={"card_uid":card.uid,"free":false,"version":ui.view.version}
 var offers=Queries.release_offers(ui.view,source,ui.view.version)
 var refusals=ui.game.target_refusals("card",{"uid":card.uid,"free":false})
 var ids=ui.game.state.equipment.map(func(e):return String(e.id))
 var before=ui.game.export_snapshot()
 await curse.click_card(t,card.uid)
 var picker=ui.find_child("RestraintPicker",true,false)
 t.check(picker!=null and ui._body_overlay_mode()=="restraint" and ui.find_child("BodyOverlay",true,false)==null and ui.game.export_snapshot()==before and ui.card_buttons.has(card.uid),"RESTRAINT PICK restraint_pick_entry: a release card click opens the picker without a command")
 if picker!=null:
  var frames=picker.find_children("RestraintFrame_*","",true,false)
  var stacked=0
  for id in picker._layout.stacks: stacked+=picker._layout.stacks[id].size()
  t.check(arc_shown(picker)==ids.size() and frames.size()==ids.size()-stacked,"RESTRAINT PICK restraint_pick_entry: shown frames plus stacked pieces equal the restraints on the body: frames=%d stacked=%d restraints=%d" % [frames.size(),stacked,ids.size()])
  var offered={}
  for c in offers: offered[String(c.payload.target)]=c
  for id in ids:
   var frame=picker.find_child("RestraintFrame_"+id,true,false)
   var want="open" if offered.has(id) and offered[id].valid else ("blocked" if offered.has(id) else "refused")
   t.check(picker.frame_kind(id)==want and (frame==null or String(frame.get_meta("frame_kind",""))==want),"RESTRAINT PICK restraint_pick_entry: frame kind follows release_offers / target_refusals: "+id+" want="+want)
   if want=="refused": t.check(refusals.has(id),"RESTRAINT PICK restraint_pick_entry: a refused frame has a rule-layer reason: "+id)
  t.check(ui.find_child("BattleFilter",true,false)!=null and not ui.find_child("BodyEquipmentPanel",true,false).get_node("Canvas/EquipmentPortrait").visible,"RESTRAINT PICK restraint_pick_entry: the dim layer is on and the portrait column draws no portrait")
  await keys.tap(t,KEY_ESCAPE)
 # Nearest counterexample: a card aiming at no restraint never opens the picker and keeps its own
 # entry. With the capture bar as its only target (no restraint on the body) a body card falls back
 # to the part menu (card mode) on a click. A missing fixture fails.
 # (No card in the current content aims at an enemy, so the enemy-target entry has no fixture.)
 ui.restart(42,true,"guard")
 preload("res://tests/guard_cases.gd").bind(ui.game,ui.game.state.enemies[0],36.0)
 ui.game.state.equipment.clear();ui.game.state.links.clear();ui.game.state.composites.clear()
 ui.game.state.wall="normal";ui.game.state.energy=5
 var bind_card=preload("res://tests/curse_cases.gd").give(ui.game,"strain")
 ui.card_faces[bind_card.uid]=false;ui.render();await t.frames()
 var bind_row=Queries.find(ui.view,"card",{"uid":bind_card.uid,"target":"guard_bind","free":false})
 var bind_before=ui.game.export_snapshot()
 await curse.click_card(t,bind_card.uid)
 await t.frames()
 t.check(not bind_row.is_empty() and Queries.release_offers(ui.view,{"card_uid":bind_card.uid,"free":false,"version":ui.view.version},ui.view.version).is_empty() and ui.find_child("RestraintPicker",true,false)==null and ui._body_overlay_mode()=="card" and ui.selected_card==bind_card.uid and ui.game.export_snapshot()==bind_before,"RESTRAINT PICK restraint_pick_entry: a card aiming at no restraint never opens the picker and opens the part menu (card mode): rows=%d mode=%s" % [int(not bind_row.is_empty()),ui._body_overlay_mode()])
 await keys.tap(t,KEY_ESCAPE)

# Picker exits: Escape, the dim layer and the played card each close the picker without a command,
# and the portrait returns (the right-click exit is restraint_pick_pages').
static func restraint_pick_exit(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var curse=preload("res://tests/curse_ui_cases.gd")
 var card=await menu_fixture(t,["wrist","ankle","thigh"])
 var before=ui.game.export_snapshot()
 await curse.click_card(t,card.uid)
 await keys.tap(t,KEY_ESCAPE)
 t.check(ui.find_child("RestraintPicker",true,false)==null and ui.selected_card=="" and ui.card_buttons.has(card.uid) and ui.game.export_snapshot()==before and ui.find_child("BodyEquipmentPanel",true,false).get_node("Canvas/EquipmentPortrait").visible,"RESTRAINT PICK restraint_pick_exit: Escape exits without a command and the portrait returns")
 await curse.click_card(t,card.uid)
 await t.click_control(ui.find_child("BattleFilter",true,false))
 t.check(ui.find_child("RestraintPicker",true,false)==null and ui.game.export_snapshot()==before,"RESTRAINT PICK restraint_pick_exit: a dim layer click exits without a command")
 await curse.click_card(t,card.uid)
 await t.click_control(ui.find_child("RestraintPickCard",true,false))
 t.check(ui.find_child("RestraintPicker",true,false)==null and ui.game.export_snapshot()==before,"RESTRAINT PICK restraint_pick_exit: a click on the played card exits without a command")

# Under the dim layer: while the picker is open, every control other than the picker, the hand and
# the usable mixed targets draws below the dim layer and takes no click, so a click on the action
# entry or on either "≡" entry (the action log, the header menu) exits like a dim layer click,
# without a command, a drawer or the action menu. Nearest counterexample: a usable mixed target
# (the capture bar) stays above the layer. Boundary: the action area rebuilt while the picker is
# open is under it as well; leaving restores every z and the action entry works again.
static func restraint_pick_under_dim(t) -> void:
 var ui=t.ui
 var curse=preload("res://tests/curse_ui_cases.gd")
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 ui.restart(42,true,"guard")
 preload("res://tests/guard_cases.gd").bind(ui.game,ui.game.state.enemies[0],36.0)
 ui.game.state.equipment.clear();ui.game.state.links.clear();ui.game.state.composites.clear()
 ui.game.state.wall="normal";ui.game.state.energy=5
 ui.game.add_fixture("wrist",4,10);ui.game.add_fixture("wrist",4,10)
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"strain")
 ui.card_faces[card.uid]=false
 ui.render();await t.frames()
 var before=ui.game.export_snapshot()
 var names=["ActionMenuButton","OpenBattleLog","OpenMenu"]
 var idle={}
 for name in names:
  var node=ui.find_child(name,true,false)
  idle[name]=drawn_z(node) if node!=null else null
 var under={};var exits={}
 for name in names:
  await curse.click_card(t,card.uid)
  var filter=ui.find_child("BattleFilter",true,false)
  var node=ui.find_child(name,true,false)
  var row=ui.actor_targets.get("guard_bind")
  under[name]=filter!=null and node!=null and drawn_z(node)<drawn_z(filter) and is_instance_valid(row) and drawn_z(row)>drawn_z(filter)
  if node!=null: await t.click_control(node)
  await t.frames()
  exits[name]=ui.find_child("RestraintPicker",true,false)==null and ui.find_child("InformationDrawer",true,false)==null and not ui.action_menu_open and ui.game.export_snapshot()==before
 t.check(idle.values().all(func(z):return z!=null) and under.values().all(func(on):return on) and exits.values().all(func(on):return on),"RESTRAINT PICK restraint_pick_under_dim: the action entry and both menu entries draw under the dim layer (the capture bar above it) and a click on them exits without a command: under=%s exits=%s" % [str(under),str(exits)])
 await curse.click_card(t,card.uid)
 ui._action_key=[];ui._build_action_rail();await t.frames()
 var rebuilt=ui.find_child("ActionMenuButton",true,false)
 var dim=ui.find_child("BattleFilter",true,false)
 var low=dim!=null and rebuilt!=null and drawn_z(rebuilt)<drawn_z(dim)
 await keys.tap(t,KEY_ESCAPE);await t.frames()
 var back={}
 for name in names:
  var node=ui.find_child(name,true,false)
  back[name]=drawn_z(node) if node!=null else null
 var entry=ui.find_child("ActionMenuButton",true,false)
 if entry!=null: await t.click_control(entry)
 await t.frames()
 var opened=ui.action_menu_open
 if opened: ui._set_action_menu(false);await t.frames()
 t.check(low and back==idle and opened and ui.game.export_snapshot()==before,"RESTRAINT PICK restraint_pick_under_dim: an action area rebuilt while the picker is open stays under the dim layer, and leaving restores every z: rebuilt_under=%s back=%s idle=%s entry_opens=%s" % [str(low),str(back),str(idle),str(opened)])

# Frame name lines (restraint_picker.gd::wrap_name): a name that fits stays one line; one that does
# not breaks once at the most even typographic point where both lines fit (before an opening
# bracket, after a separator dot; a space only when no separator works). Boundary: with no such
# point the text is left to the label (wrap, then ellipsis); a word is never split by a break.
# On presented frames the name stays within two lines inside the drawn frame; a frame with a stack
# narrows its name area by the same amount on both sides (the name stays centred) to clear its "+n"
# tag, and a name fitting that area shows as on a plain frame. Real names on real stacks, in every
# shipped locale: a stacked frame's name that shows in full on a plain frame shows in full on its
# stacked frame (the narrowing adds no ellipsis).
static func restraint_name_wrap(t) -> void:
 # Looked up at run time: the static is called through the script resource.
 var Picker: Variant=load("res://ui/battle/restraint_picker.gd")
 var font: Font=load("res://assets/fonts/NotoSansCJKsc-Regular.otf")
 var size=16
 var w=func(text):return font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
 var ok=Picker.has_method("wrap_name")
 var got={}
 if ok:
  var bracket="甲乙丙丁戊己（庚辛）"
  got.fits=Picker.call("wrap_name","甲乙丙",font,size,200.0)
  got.bracket=Picker.call("wrap_name",bracket,font,size,w.call(bracket)-1.0)
  var dot="甲乙丙丁・戊己庚辛"
  got.dot=Picker.call("wrap_name",dot,font,size,w.call(dot)-1.0)
  var words="Alpha beta gamma delta"
  got.words=Picker.call("wrap_name",words,font,size,w.call(words)*0.6)
  var mixed="Alpha beta · gamma delta epsilon"
  got.mixed=Picker.call("wrap_name",mixed,font,size,w.call(mixed)*0.7)
  var solid="甲乙丙丁戊己庚辛壬癸"
  got.solid=Picker.call("wrap_name",solid,font,size,w.call(solid)*0.6)
 var want={"fits":"甲乙丙","bracket":"甲乙丙丁戊己\n（庚辛）","dot":"甲乙丙丁・\n戊己庚辛","words":"Alpha beta\ngamma delta","mixed":"Alpha beta ·\ngamma delta epsilon","solid":"甲乙丙丁戊己庚辛壬癸"}
 t.check(ok and got==want,"RESTRAINT NAME restraint_name_wrap: a frame name breaks once at an even typographic point where both lines fit, else stays as is: "+str(got))
 # Drawn lines on a presented frame name, per grain on the one drawn frame size: a name split in
 # two lines draws both lines with no ellipsis and line pitch of at least one em (glyphs do not
 # overlap); a one-line name stays one line at the theme spacing; a name with no break point that
 # does not fit two lines still ends in an ellipsis. A frame with a stack (two wrist layers behind
 # the outer one, nobody usable) narrows the plain ankle frame's name rect symmetrically (same
 # centre, height and top, less width), and the same three names, sized to its own name area, read
 # the same way on it.
 var ui=t.ui
 var Layout=preload("res://ui/battle/callout_layout.gd")
 var old_size=t.root.size
 var faults=[];var table=[];var cases=0
 for coarse in [false,true]:
  await arc_viewport(t,coarse)
  var card=await arc_fixture(t,{"wrist":[6,7,8],"ankle":[9]},{"wrist":[0,1,2]},0)
  var picker=await arc_open(t,card)
  var frames=picker.find_children("RestraintFrame_*","",true,false) if picker!=null else []
  if frames.is_empty(): faults.append("no picker frame coarse=%s" % coarse);continue
  var rects={}
  for each in frames:
   var front: Control=each.get_node("RestraintFrameArt/DurabilityStroke")
   var name_label: Label=each.get_node("RestraintFrameArt/RestraintFrameName")
   rects[picker._layout.stacks.has(String(each.name).trim_prefix("RestraintFrame_"))]=Rect2(name_label.position-front.position,name_label.size)
  var narrowed=rects.size()==2 and absf(Rect2(rects[true]).get_center().x-Rect2(rects[false]).get_center().x)<=0.01 and is_equal_approx(rects[true].position.y,rects[false].position.y) and is_equal_approx(rects[true].size.y,rects[false].size.y) and rects[true].size.x<rects[false].size.x-1.0
  if not narrowed: faults.append(["stacked name rect",coarse,rects])
  for node in frames:
   var id=String(node.name).trim_prefix("RestraintFrame_")
   var stacked=picker._layout.stacks.has(id)
   var stroke: Control=node.get_node("RestraintFrameArt/DurabilityStroke")
   var label: Label=node.get_node("RestraintFrameArt/RestraintFrameName")
   var lfont: Font=label.get_theme_font(&"font")
   var drawn=Rect2(stroke.position,Layout.DRAWN[coarse])
   # The one placement of each frame's name: a stacked frame's goes through its stack dressing.
   var place=func():
    if stacked: picker.call("_dress_stack",id)
    else: picker.call("_place_name",label,drawn)
   place.call()
   var width=label.size.x
   # Head fits one line; with the four-glyph bracket tail the whole name does not.
   var head="".lpad(int(width/float(size))-2,"甲")
   var names={"long":head+"（乙丙）","short":"甲乙丙","solid":"".lpad(int(ceil(width*2.5/float(size))),"甲")}
   for kind in names:
    label.set_meta("full_text",names[kind])
    place.call()
    await t.frames()
    cases+=1
    var lines=label.get_line_count();var shown=label.get_visible_line_count()
    var spacing=label.get_theme_constant(&"line_spacing")
    var pitch=lfont.get_height(size)+spacing
    var row=[coarse,stacked,kind,snappedf(label.size.y,0.01),snappedf(lfont.get_height(size),0.01),spacing,lines,shown]
    table.append(row)
    var bad=false
    match kind:
     "long": bad=lines!=2 or shown!=2 or pitch<float(size)
     "short": bad=lines!=1 or shown!=1 or label.has_theme_constant_override(&"line_spacing")
     "solid": bad=not (shown<lines) or pitch<float(size)
    if label.position.y<drawn.position.y+1.0 or label.position.y+label.size.y>drawn.end.y-1.0: bad=true
    # At most two lines, inside the drawn frame at its side insets.
    var inset=float(picker._line)*2.0+float(preload("res://ui/battle/restraint_picker.gd").RADIUS[coarse])/3.0
    var over=label.position.x+label.size.x-(drawn.end.x-inset)
    if shown>2 or label.position.x<drawn.position.x+inset-0.01 or over>0.01: bad=true
    if bad: faults.append(row+[snappedf(over,0.01)])
  await arc_close(t)
 # Real names (the display stack fixture, whose folded parts carry stacks) per locale and grain: each
 # stacked frame's own name, placed on a plain frame of the same picker, against its stacked frame.
 var pieces=load("res://tests/display_ui_cases.gd").STACK_SHOT_PIECES
 var saved_locale=ui.localization.locale
 var real=0
 for coarse in [false,true]:
  await arc_viewport(t,coarse)
  for loc in preload("res://ui/localization.gd").LOCALES:
   ui.localization.set_locale(loc)
   var card=await arc_fixture(t,pieces)
   var picker=await arc_open(t,card)
   var frames=picker.find_children("RestraintFrame_*","",true,false) if picker!=null else []
   var plain=frames.filter(func(n):return not picker._layout.stacks.has(String(n.name).trim_prefix("RestraintFrame_")))
   if plain.is_empty() or plain.size()==frames.size():
    faults.append(["real names: no plain and stacked frames",coarse,loc]);await arc_close(t);continue
   var probe: Label=plain[0].get_node("RestraintFrameArt/RestraintFrameName")
   var probe_drawn=Rect2(plain[0].get_node("RestraintFrameArt/DurabilityStroke").position,Layout.DRAWN[coarse])
   var probe_text=String(probe.get_meta("full_text",probe.text))
   for node in frames:
    var id=String(node.name).trim_prefix("RestraintFrame_")
    if not picker._layout.stacks.has(id): continue
    var label: Label=node.get_node("RestraintFrameArt/RestraintFrameName")
    probe.set_meta("full_text",String(label.get_meta("full_text",label.text)))
    picker.call("_place_name",probe,probe_drawn)
    await t.frames()
    real+=1
    var fits=probe.get_line_count()<=2 and probe.get_visible_line_count()==probe.get_line_count()
    if fits and (label.get_line_count()>2 or label.get_visible_line_count()<label.get_line_count()):
     faults.append(["real name gains an ellipsis",coarse,loc,id,label.text.c_escape(),label.get_visible_line_count(),label.get_line_count()])
   probe.set_meta("full_text",probe_text);picker.call("_place_name",probe,probe_drawn)
   await arc_close(t)
 ui.localization.set_locale(saved_locale)
 ui.density_override=0.0;t.root.size=old_size;await t.frames(8)
 t.check(cases==12 and real>=6 and faults.is_empty(),"RESTRAINT NAME restraint_name_wrap: on presented frames, plain and stacked, a two-line name draws two lines without ellipsis or overlapping glyphs, a one-line name keeps the theme spacing, an unbreakable overlong name ends in an ellipsis, a frame with a stack narrows the plain name rect by the same amount on both sides, and a real stacked name (every locale) that fits a plain frame shows in full [coarse,stacked,kind,label_h,font_h,spacing,lines,shown]: "+str([cases,real,faults.slice(0,6),table]))

# Draw order of a canvas item: its z plus every relative ancestor's.
static func drawn_z(node: CanvasItem) -> int:
 var z=0;var n=node
 while n is CanvasItem:
  z+=n.z_index
  if not n.z_as_relative: break
  n=n.get_parent()
 return z

# Gray frames: a gray frame click submits nothing and keeps the picker. Boundary: every frame gray
# (no energy): a frame click submits nothing, keeps the same picker and shows that frame's reason.
static func restraint_pick_gray(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var curse=preload("res://tests/curse_ui_cases.gd")
 var card=await menu_fixture(t,["wrist","ankle","thigh"])
 var before=ui.game.export_snapshot()
 await curse.click_card(t,card.uid)
 var picker=ui.find_child("RestraintPicker",true,false)
 var gray=(picker.find_children("RestraintFrame_*","",true,false) if picker!=null else []).filter(func(f):return String(f.get_meta("frame_kind",""))!="open")
 if not gray.is_empty():
  await t.click_control(gray[0])
  t.check(ui.game.export_snapshot()==before and ui._body_overlay_mode()=="restraint","RESTRAINT PICK restraint_pick_gray: a gray frame click submits nothing and keeps the picker")
 # Escape closes the opened detail first, then the picker.
 for i in 3:
  if ui.find_child("RestraintPicker",true,false)!=null: await keys.tap(t,KEY_ESCAPE)
 ui.game.state.energy=0;ui.render();await t.frames()
 var broke=ui.game.export_snapshot()
 await curse.click_card(t,card.uid)
 var all_gray=ui.find_child("RestraintPicker",true,false)
 var gray_frames=all_gray.find_children("RestraintFrame_*","",true,false) if all_gray!=null else []
 var pressed_gray=gray_frames[0] if not gray_frames.is_empty() else null
 if pressed_gray!=null: await t.click_control(pressed_gray);await t.frames()
 t.check(all_gray!=null and not gray_frames.is_empty() and gray_frames.all(func(f):return String(f.get_meta("frame_kind",""))!="open") and ui.game.export_snapshot()==broke and arc_alive(t,all_gray) and ui.term_anchor==pressed_gray,"RESTRAINT PICK restraint_pick_gray: with every frame gray a frame click submits nothing, keeps the picker and shows its reason")
 for i in 3:
  if ui.find_child("RestraintPicker",true,false)!=null: await keys.tap(t,KEY_ESCAPE)

# Hand tint: under the dim layer the whole hand wears hand.restraint_tint, darker than every other
# hand tint, over a deeper dim; a card drawn while open wears it too; every close (Escape, the dim
# layer, the played card, the rebuild when the card leaves the hand) gives the idle tint back.
# Looking at what is worn tints it the same way. Nearest counterexample: the part menu of a card, an overlay
# without the dim layer, never does. The confirm close
# repaints through the same picker flag (submit clears the choice and the played card leaves the
# hand), so it carries no assertion of its own.
static func restraint_pick_tint(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var curse=preload("res://tests/curse_ui_cases.gd")
 var Palette=preload("res://ui/visual_theme.gd")
 var card=await menu_fixture(t,["wrist","ankle","thigh"])
 var idle_tints={}
 for uid in ui.card_buttons: idle_tints[uid]=ui.card_buttons[uid].modulate
 var idle_kept=func():return not idle_tints.is_empty() and idle_tints.keys().all(func(uid):return ui.card_buttons.has(uid) and ui.card_buttons[uid].modulate==idle_tints[uid])
 await curse.click_card(t,card.uid)
 var pick_tint=Palette.color(&"hand.restraint_tint") if Palette.TOKENS.has(&"hand.restraint_tint") else Color.TRANSPARENT
 var hand_dark=Palette.TOKENS.has(&"hand.restraint_tint") and pick_tint.v<Palette.color(&"hand.unselectable_tint").v and ui.card_buttons.values().all(func(b):return b.modulate==pick_tint)
 t.check(hand_dark and Palette.color(&"filter.dim").a>0.70,"RESTRAINT PICK restraint_pick_tint: the open picker tints every hand card with hand.restraint_tint over a deeper dim: "+str([pick_tint,ui.card_buttons.values().map(func(b):return b.modulate),Palette.color(&"filter.dim")]))
 await keys.tap(t,KEY_ESCAPE)
 t.check(idle_kept.call(),"RESTRAINT PICK restraint_pick_tint: closing the picker gives every hand card its idle tint back")
 await t.look_body()
 var look_dark=ui.card_buttons.values().all(func(b):return b.modulate==pick_tint)
 await keys.tap(t,KEY_ESCAPE)
 t.check(look_dark and idle_kept.call(),"RESTRAINT PICK restraint_pick_tint: looking at what is worn tints the hand the same way and closing gives it back")
 var menu=await t.open_part_menu("wrist")
 var menu_light=ui.card_buttons.values().all(func(b):return b.modulate!=pick_tint)
 if menu!="": ui.card_faces.erase(menu)
 ui.card_faces[card.uid]=false;ui._close_body_overlay();ui.render();await t.frames()
 t.check(menu!="" and menu_light,"RESTRAINT PICK restraint_pick_tint: the part menu of a card leaves the hand out of the dim tint")
 await curse.click_card(t,card.uid)
 await t.click_control(ui.find_child("BattleFilter",true,false))
 t.check(idle_kept.call(),"RESTRAINT PICK restraint_pick_tint: a dim layer exit gives every hand card its idle tint back")
 await curse.click_card(t,card.uid)
 await t.click_control(ui.find_child("RestraintPickCard",true,false))
 t.check(idle_kept.call(),"RESTRAINT PICK restraint_pick_tint: a played card exit gives every hand card its idle tint back")
 await curse.click_card(t,card.uid)
 var drawn=preload("res://tests/curse_cases.gd").give(ui.game,"strain")
 ui.render();await t.frames()
 var drawn_dark=ui.find_child("RestraintPicker",true,false)!=null and ui.card_buttons.has(drawn.uid) and ui.card_buttons.values().all(func(b):return b.modulate==pick_tint)
 t.check(drawn_dark,"RESTRAINT PICK restraint_pick_tint: a card drawn while the picker is open wears hand.restraint_tint with the whole hand: "+str(ui.card_buttons.values().map(func(b):return b.modulate)))
 # drawn stays in the hand to show the tint after the rebuild closes the picker.
 leave_hand(t,card.uid);await t.frames()
 var undimmed=func():return not ui.card_buttons.is_empty() and ui.card_buttons.values().all(func(b):return b.modulate!=pick_tint)
 t.check(undimmed.call(),"RESTRAINT PICK restraint_pick_tint: the rebuild that closes the picker takes hand.restraint_tint off every hand card: "+str(ui.card_buttons.values().map(func(b):return b.modulate)))
 await keys.tap(t,KEY_ESCAPE)

# Source leaving the hand: while open, the card leaves the hand (another path played or discarded
# it): the picker closes and a click where a frame was submits nothing.
static func restraint_pick_stale(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var curse=preload("res://tests/curse_ui_cases.gd")
 var moving=await menu_fixture(t,["wrist","ankle","thigh"])
 await curse.click_card(t,moving.uid);await t.frames()
 var reopened=ui.find_child("RestraintPicker",true,false)
 var reframes=reopened.find_children("RestraintFrame_*","",true,false) if reopened!=null else []
 var spot=reframes[0].get_global_rect().get_center() if not reframes.is_empty() else Vector2.ZERO
 var held=leave_hand(t,moving.uid)
 await t.frames()
 var away=ui.game.export_snapshot()
 var closed=ui.find_child("RestraintPicker",true,false)==null
 await t.mouse_button(spot,MOUSE_BUTTON_LEFT,true);await t.mouse_button(spot,MOUSE_BUTTON_LEFT,false);await t.frames()
 t.check(not held.is_empty() and closed and ui.game.export_snapshot()==away,"RESTRAINT PICK restraint_pick_stale: the card leaving the hand while open closes the picker and a click where a frame was submits nothing: mode="+ui._body_overlay_mode())
 await keys.tap(t,KEY_ESCAPE)

# Moves a hand card to the discard outside any command (another path played or discarded it) and
# renders; returns the moved hand entries.
static func leave_hand(t, uid: String) -> Array:
 var ui=t.ui
 var held=ui.game.state.hand.filter(func(h):return String(h.uid)==uid)
 ui.game.state.hand=ui.game.state.hand.filter(func(h):return String(h.uid)!=uid)
 ui.game.state.discard.append_array(held)
 ui.render()
 return held

# Confirm: an open frame click submits once and closes the picker.
static func restraint_pick_confirm(t) -> void:
 var ui=t.ui
 var curse=preload("res://tests/curse_ui_cases.gd")
 var confirming=await menu_fixture(t,["wrist","ankle"])
 await curse.click_card(t,confirming.uid);await t.frames()
 var confirm_picker=ui.find_child("RestraintPicker",true,false)
 var open_frames=(confirm_picker.find_children("RestraintFrame_*","",true,false) if confirm_picker!=null else []).filter(func(f):return String(f.get_meta("frame_kind",""))=="open")
 var confirm_version=ui.game.state.version
 if not open_frames.is_empty(): await t.click_control(open_frames[0]);await t.frames()
 t.check(not open_frames.is_empty() and ui.find_child("RestraintPicker",true,false)==null and ui.game.state.version==confirm_version+1,"RESTRAINT PICK restraint_pick_confirm: a confirmed frame submits once and closes the picker")

# Offer reuse: within one view the restraint offers of one source are read once and shared by
# every reader (mode, frames, presentation key, sync), also after another source was read in between;
# another source or a new view reads for itself. The rows always equal release_offers.
static func restraint_offer_reuse(t) -> void:
 var ui=t.ui
 var curse=preload("res://tests/curse_ui_cases.gd")
 var card=await menu_fixture(t,["wrist","ankle"])
 var other=preload("res://tests/curse_cases.gd").give(ui.game,"strain")
 ui.card_faces[other.uid]=false;ui.render();await t.frames()
 await curse.click_card(t,card.uid);await t.frames()
 var source=ui._restraint_source()
 var first=ui._restraint_offers(source)
 for i in 3: ui._body_overlay_mode()
 ui._restraint_frames(source);ui._body_details_presentation_key();ui._body_overlay_sync()
 var shared=not first.is_empty() and is_same(first,ui._restraint_offers(source)) and first==Queries.release_offers(ui.view,source,ui.view.version)
 var moved=ui._restraint_offers({"card_uid":other.uid,"free":false,"version":ui.view.version})
 var back=ui._restraint_offers(source)
 var swapped=not moved.is_empty() and not is_same(moved,first) and is_same(back,first)
 ui.game.state.energy=0;ui.render();await t.frames()
 var renewed=ui._restraint_source()
 var after=ui._restraint_offers(renewed)
 var reread=not is_same(after,back) and not after.is_empty() and after.all(func(c):return not c.valid) and after==Queries.release_offers(ui.view,renewed,ui.view.version)
 t.check(shared and swapped and reread and ui._body_overlay_mode()=="restraint","RESTRAINT REUSE restraint_offer_reuse: one view reads the offers of each source once for every reader; another source or a new view reads for itself: "+str([shared,swapped,reread]))
 await preload("res://tests/keyboard_ui_cases.gd").tap(t,KEY_ESCAPE)

# One open picker synced again (ui/main.gd::_body_overlay_sync on a new view, no render): after a
# rebuild (a piece fewer, pieces in another order, every row unusable and usable again) and after
# a value-only sync (a durability that keeps the layout key) each frame button shows the name,
# durability share and kind of its own frame, and a click on the selectable piece of the reordered
# part releases that very piece. Every row turning unusable tints the ring of each part that had a
# selectable frame; nearest counterexample: usable again, each ring draws as before (the drawn
# pixel is the only observable of the tint, rings being drawn, not nodes; their centres come from
# the layout output for the same reason).
static func restraint_rebuild_lookup(t) -> void:
 var ui=t.ui
 var Stroke=preload("res://ui/battle/durability_stroke.gd")
 var reduced=ui.display_settings.reduced_card_motion
 var start_size=t.root.size
 var faults=[]
 await arc_viewport(t,false)
 # Reduced motion: frames and rings hold still, so drawn ring pixels compare exactly.
 ui.display_settings.reduced_card_motion=true
 var card=await arc_fixture(t,{"wrist":[3,8],"ankle":[2,6],"thigh":[5],"calf":[7]})
 var picker=await arc_open(t,card)
 var sync=func() -> void:
  ui.view=ui.game.get_view();ui._body_overlay_sync()
 # What every shown frame must draw: the frames ui/main.gd hands in, read fresh.
 var own=func(step: String) -> void:
  if ui.find_child("RestraintPicker",true,false)!=picker: faults.append(step+":picker replaced");return
  for f in ui._restraint_frames(ui._restraint_source()):
   var button=picker.find_child("RestraintFrame_"+String(f.id),true,false)
   if button==null: continue
   var row: Dictionary=f.row
   var kind="refused" if row.is_empty() else ("open" if bool(row.valid) else "blocked")
   var name=String(button.get_node("RestraintFrameArt/RestraintFrameName").get_meta("full_text",""))
   var ratio=float(button.get_node("RestraintFrameArt/DurabilityStroke").ratio)
   if name!=String(f.name) or not is_equal_approx(ratio,Stroke.ratio_of(float(f.durability),float(f.maximum))) or String(button.get_meta("frame_kind",""))!=kind: faults.append("%s:%s %s" % [step,String(f.id),str([name,ratio,f.durability,button.get_meta("frame_kind",""),kind])])
 var order=func():return ui._restraint_frames(ui._restraint_source()).map(func(f):return String(f.id))
 if picker==null: faults.append("no picker")
 else:
  await t.move_mouse(Vector2(t.root.size)-Vector2(12,12))
  own.call("open")
  var first=order.call()
  # Value-only: the single thigh piece loses one point; the key stands, so the buttons stay.
  var thigh=ui.game.state.equipment.filter(func(e):return e.slot=="thigh")[0]
  var kept=picker.find_child("RestraintFrame_"+String(thigh.id),true,false)
  thigh.durability=float(thigh.durability)-1.0
  sync.call();await t.frames()
  if picker.find_child("RestraintFrame_"+String(thigh.id),true,false)!=kept or order.call()!=first: faults.append("value:rebuilt")
  own.call("value")
  # A piece fewer: the last frame's piece leaves (a shown frame: every part is on this page).
  var last=String(first.back())
  if picker.find_child("RestraintFrame_"+last,true,false)==null: faults.append("fewer:last frame not shown")
  ui.game.state.equipment=ui.game.state.equipment.filter(func(e):return String(e.id)!=last)
  sync.call();await t.frames()
  own.call("fewer")
  # Another order: two pieces of one part swap durabilities (frames keep body-group order, so a
  # part's own pieces are what can trade places).
  var pair=[]
  for slot in ["wrist","ankle"]:
   var pieces=ui.game.state.equipment.filter(func(e):return e.slot==slot)
   if pair.is_empty() and pieces.size()>=2: pair=pieces.slice(0,2)
  var was=order.call()
  if pair.size()==2:
   var d=pair[0].durability;pair[0].durability=pair[1].durability;pair[1].durability=d
  sync.call();await t.frames()
  if pair.size()!=2 or order.call()==was: faults.append("order:unchanged "+str(was))
  own.call("order")
  # Every row unusable: the ring of each part with a selectable frame tints.
  var ring_pixels=func() -> Dictionary:
   var image=t.root.get_texture().get_image()
   # Ring layer canvas -> window pixels: the canvas_items stretch is the viewport's final transform.
   var to_pixels=picker.get_viewport().get_final_transform()*picker.get_node("RestraintRings").get_global_transform_with_canvas()
   var out={}
   for part in picker._layout.rings: out[part]=image.get_pixelv(Vector2i((to_pixels*Vector2(picker._layout.rings[part])).round()))
   return out
  var open_parts={}
  for f in ui._restraint_frames(ui._restraint_source()):
   if not f.row.is_empty() and bool(f.row.valid) and picker.find_child("RestraintFrame_"+String(f.id),true,false)!=null: open_parts[String(f.part)]=true
  var lit=ring_pixels.call()
  ui.game.state.energy=0
  sync.call();await t.frames()
  own.call("unusable")
  var tinted=[]
  var dim=ring_pixels.call()
  for part in open_parts:
   if not lit.has(part) or dim.get(part,Color())==lit[part]: tinted.append("kept its ring:"+String(part))
  if open_parts.is_empty(): tinted.append("no selectable part")
  ui.game.state.energy=5
  sync.call();await t.frames()
  own.call("usable")
  var back=ring_pixels.call()
  for part in lit:
   if back.get(part,Color())!=lit[part]: tinted.append("usable again, drawn otherwise:"+String(part))
  t.check(tinted.is_empty(),"RESTRAINT REBUILD restraint_rebuild_lookup: every row turning unusable tints the ring of each part that had a selectable frame; usable again, each ring draws as before: "+str([tinted,open_parts.keys()]))
  # A click on the selectable piece of the swapped pair (a part offers only its tightest piece,
  # read from the fresh frames, not the picker) submits once, and that piece ends where its own
  # row's preview puts it (a piece on the same point may take splash, so others are not compared).
  var swapped=pair.map(func(e):return String(e.id))
  var aim={}
  for f in ui._restraint_frames(ui._restraint_source()):
   if swapped.has(String(f.id)) and not f.row.is_empty() and bool(f.row.valid): aim=f
  var pick=picker.find_child("RestraintFrame_"+String(aim.id),true,false) if not aim.is_empty() else null
  if pick==null: faults.append("click:no selectable piece in the swapped pair")
  else:
   var after=float(aim.row.get("release_preview",{}).get("after",-1.0))
   var version=ui.game.state.version
   await t.click_control(pick);await t.frames()
   var left=ui.game.state.equipment.filter(func(e):return String(e.id)==String(aim.id))
   var landed=after>=0.0 and ((after==0.0 and left.is_empty()) or (not left.is_empty() and is_equal_approx(float(left[0].durability),after)))
   if not landed or ui.game.state.version!=version+1: faults.append("click:%s %s" % [String(aim.id),str([after,left.map(func(e):return e.durability),ui.game.state.version-version])])
 await arc_close(t)
 ui.display_settings.reduced_card_motion=reduced
 ui.density_override=0.0;t.root.size=start_size;await t.frames(8)
 t.check(faults.is_empty(),"RESTRAINT REBUILD restraint_rebuild_lookup: after a rebuild or a value-only sync each frame shows its own name, durability share and kind, and a click releases its own piece: "+str(faults.slice(0,6)))

# The one restraint order (ui/quick_release_bar.gd::_ordered_equipment over release_standing):
# uncovered-usable / covered-usable / unusable, then "this release clears it", then the remaining
# ratio (after / maximum for usable, durability / maximum otherwise, maximum <= 0 counts as 1),
# then sort_order, then id. Each key decides one pair against every later key (the old tightness
# tier is set against the expected order); the nearest counterexample is four tied keys ordered by
# id; boundaries are 0 and 12 usable on one part. Every case sorts two insertion orders and must
# get the same result. Last, the picker frames stand in that order for real strain rows on a real
# part, for both characters.
static func restraint_rank_order(t) -> void:
 var ui=t.ui
 var quick=preload("res://ui/quick_release_bar.gd")
 var entry=func(id: String, durability: float, maximum: float, sort_order: int, covers: Array=[], tier: int=1) -> Dictionary:
  return {"id":id,"durability":durability,"maximum":maximum,"sort_order":sort_order,"covers":covers,"tier":tier,"ratio":durability/maxf(maximum,1.0)}
 var rank=func(entries: Array, standing: Dictionary) -> Array:
  var orders=[]
  for list in [entries,entries.duplicate()]:
   if orders.size()==1: list.reverse()
   var targets={}
   for e in list: targets[e.id]=e
   orders.append(quick._ordered_equipment({"targets":targets},standing).map(func(e):return String(e.id)))
  return orders[0] if orders[0]==orders[1] else ["insertion dependent"]+orders
 var cases=[
  ["key 1 covers and usability",[entry.call("a",8,10,3,[],3),entry.call("b",0,10,1,["x"],0),entry.call("c",0,10,2,[],0)],{"a":{"after":8.0},"b":{"after":0.0}},["a","b","c"]],
  ["key 2 cleared now",[entry.call("p",5,10,5,[],3),entry.call("q",1,1,1,[],1)],{"p":{"after":0.0},"q":{"after":0.0000001}},["p","q"]],
  ["key 3 remaining ratio",[entry.call("c30",9,10,9,[],3),entry.call("d60",9,10,1,[],1)],{"c30":{"after":3.0},"d60":{"after":6.0}},["c30","d60"]],
  ["key 3 unusable by durability, maximum 0 as 1",[entry.call("u5",5,10,3,[],1),entry.call("u0",0.5,0,2,[],3),entry.call("u2",2,10,9,[],3)],{},["u2","u0","u5"]],
  ["key 4 sort_order",[entry.call("z",4,10,1,[],3),entry.call("a",4,10,2,[],1)],{"z":{"after":2.0},"a":{"after":2.0}},["z","a"]],
  ["key 5 four keys tied",[entry.call("b",4,10,1),entry.call("c",4,10,1),entry.call("a",4,10,1)],{"a":{"after":2.0},"b":{"after":2.0},"c":{"after":2.0}},["a","b","c"]],
  ["usable without an after counts its durability",[entry.call("n",3,10,1),entry.call("m",5,10,2)],{"n":{},"m":{"after":4.0}},["n","m"]],
 ]
 var none=[];var all=[];var all_standing={};var want_none=[];var want_all=[]
 for i in 12:
  var id="r%02d" % i
  none.append(entry.call(id,float(12-i),12,1,[],1 if i%2==0 else 3))
  all.append(entry.call(id,12,12,1,[],1 if i%2==0 else 3));all_standing[id]={"after":float(12-i)}
  want_none.push_front(id);want_all.push_front(id)
 cases.append(["boundary 0 usable of 12",none,{},want_none])
 cases.append(["boundary 12 usable of 12",all,all_standing,want_all])
 for c in cases:
  var got=rank.call(c[1],c[2])
  t.check(got==c[3],"RESTRAINT RANK restraint_rank_order: "+c[0]+": got="+str(got)+" want="+str(c[3]))
 # release_standing: valid rows only, merged per target by the least after, row order free.
 var rows=[{"valid":true,"payload":{"target":"x"},"release_preview":{"after":4.0}},{"valid":true,"payload":{"target":"x"},"release_preview":{"after":2.0}},{"valid":false,"payload":{"target":"y"},"release_preview":{"after":0.0}},{"valid":true,"payload":{"target":"z"}}]
 var reversed=rows.duplicate();reversed.reverse()
 var standing=quick.release_standing(rows)
 t.check(standing==quick.release_standing(reversed) and standing.keys().size()==2 and is_equal_approx(float(standing.x.after),2.0) and not standing.has("y") and standing.has("z") and not standing.z.has("after"),"RESTRAINT RANK restraint_rank_order: release_standing keeps valid rows, the least after per target, independent of row order: "+str(standing))
 # The picker frames of a part (strain rows of the only card in hand) on three thigh restraints
 # installed out of rank order.
 var saved=ui.selected_character
 for character in ["original","witch"]:
  ui.selected_character=character
  ui.restart(42);ui.game.state.equipment.clear();ui.game._discard_end()
  ui.game.state.wall="normal";ui.game.state.wall_distance=0
  for durability in [9.0,2.0,6.0]: ui.game.add_fixture("thigh",durability,10)
  var card=preload("res://tests/curse_cases.gd").give(ui.game,"strain")
  ui.card_faces[card.uid]=false;ui.render();await t.frames()
  var body=ui._body_at("thigh")
  var source={"card_uid":card.uid,"free":false,"version":ui.view.version}
  var frames=ui._restraint_frames(source).filter(func(f):return f.link=="" and body.targets.has(f.target)).map(func(f):return String(f.target))
  var ranked=quick._ordered_equipment(body,quick.release_standing(ui._restraint_offers(source))).map(func(e):return String(e.id))
  var durability=frames.map(func(id):return float(body.targets[id].durability))
  t.check(frames.size()==3 and frames==ranked and durability==[2.0,6.0,9.0],"RESTRAINT RANK restraint_rank_order: picker frames stand in the one order ("+character+"): frames="+str(frames)+" ranked="+str(ranked)+" durability="+str(durability))
  # Link ends: a weak rope from a crotch rope to a thigh piece (the first that takes it; a
  # fourth thigh piece as in restraint_link_ends otherwise). The thigh's own pieces keep the one
  # order, the rope's end frame follows them, and reading twice gives the same order.
  var crotch=ui.game._install_special("crotch_rope_low","special_3_a")
  var rope={}
  for piece in ui.game.state.equipment.filter(func(e):return e.slot=="thigh"):
   rope=ui.game._install_link(crotch.id,piece.id,1,"fixture")
   if not rope.is_empty(): break
  if rope.is_empty(): rope=ui.game._install_link(crotch.id,ui.game.add_fixture("thigh",8).id,1,"fixture")
  ui.render();await t.frames()
  body=ui._body_at("thigh")
  source={"card_uid":card.uid,"free":false,"version":ui.view.version}
  var part_frames=ui._restraint_frames(source).filter(func(f):return String(f.part)==String(body.id))
  var own=part_frames.filter(func(f):return f.link=="").map(func(f):return String(f.target))
  var tail=part_frames.map(func(f):return String(f.link)).slice(own.size())
  var ranked_own=quick._ordered_equipment(body,quick.release_standing(ui._restraint_offers(source))).map(func(e):return String(e.id)).filter(func(id):return id in own)
  var again=ui._restraint_frames(source).filter(func(f):return String(f.part)==String(body.id)).map(func(f):return String(f.id))
  t.check(not rope.is_empty() and own==ranked_own and own.size()==3 and tail==[String(rope.id)] and again==part_frames.map(func(f):return String(f.id)),"RESTRAINT RANK restraint_rank_order: with a link end on the part its own pieces keep the one order and the end frame follows them ("+character+"): own="+str(own)+" ranked="+str(ranked_own)+" tail="+str(tail)+" rope="+str(not rope.is_empty()))
 ui.selected_character=saved

# Link restraints (a link rope whose two ends sit on different parts): one frame per end, named
# restraint · part. Nearest counterexample: a composite covering several parts keeps one frame.
# Returns the open picker and its fixture for the methods that read the same picker
# (restraint_link_wired, restraint_link_ring, restraint_link_tab, restraint_link_splash). The end
# frames' side, adjacency and connector geometry are restraint_link_layout's.
static func restraint_link_ends(t) -> Dictionary:
 var ui=t.ui
 var curse=preload("res://tests/curse_ui_cases.gd")
 ui.game=preload("res://tests/game_fixture.gd").new(42)
 ui.game.state.equipment.clear();ui.game.state.links.clear();ui.game.state.composites.clear()
 ui.game.state.energy=5
 var anchor=ui.game._install_special("crotch_rope_low","special_3_a")
 var thigh=ui.game.add_fixture("thigh",8)
 var link=ui.game._install_link(anchor.id,thigh.id,8,"fixture")
 var root=ui.game._install_assembly("glove","long","fixture",2,2)
 var shell=ui.game._composite_body(root)
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"strain")
 ui.card_faces[card.uid]=false
 ui.render();await t.frames()
 var thigh_row=Queries.find(ui.view,"card",{"uid":card.uid,"target":link.id,"slot":"thigh","free":false})
 var shell_parts=ui.view.body_groups.filter(func(b):return b.targets.has(shell.id)).size()
 await curse.click_card(t,card.uid);await t.frames()
 if "ui-v2-1920x1080-restraint-link.png" in t.screenshots:
  var old_size=t.root.size
  t.root.size=Vector2i(1920,1080);await t.frames(8)
  await t.capture("ui-v2-1920x1080-restraint-link.png")
  t.root.size=old_size;await t.frames(8)
 var picker=ui.find_child("RestraintPicker",true,false)
 var frames=picker.find_children("RestraintFrame_*","",true,false) if picker!=null else []
 var ends=frames.filter(func(f):return String(f.get_meta("target",""))==link.id)
 var names={}
 for body in ui.view.body_groups: names[String(body.id)]=String(body.name)
 var parts=ends.map(func(f):return String(f.get_meta("body_id","")))
 var named=ends.all(func(f):
  var text=String(f.get_node("RestraintFrameArt/RestraintFrameName").text)
  return text.contains(String(link.name)) and text.contains(names.get(String(f.get_meta("body_id","")),"?")))
 t.check(ends.size()==2 and "thigh" in parts and parts[0]!=parts[1] and named and thigh_row.valid,"RESTRAINT LINK restraint_link_ends: one frame per link end on its own part, named restraint and part: ends=%d parts=%s" % [ends.size(),str(parts)])
 var shells=frames.filter(func(f):return String(f.get_meta("target",""))==shell.id)
 t.check(shell_parts>=2 and shells.size()==1,"RESTRAINT LINK restraint_link_ends: a composite over several parts keeps one frame: parts=%d frames=%d" % [shell_parts,shells.size()])
 return {"picker":picker,"frames":frames,"ends":ends,"link":link,"anchor":anchor,"thigh":thigh,"row":thigh_row}

# Live wiring (on the restraint_link_ends picker): the picker hands the link to the layout, so its
# layout carries one connector for this link. The connector's geometry is restraint_link_layout's.
static func restraint_link_wired(t, fix: Dictionary) -> void:
 var lay: Dictionary=fix.picker._layout
 var id=String(fix.link.id)
 var joined=lay.get("links",{}).has(id) and lay.links[id].size()==4
 t.check(joined,"RESTRAINT LINK restraint_link_wired: the live picker's layout carries the link's connector: "+str(lay.get("links",{}).keys()))

# Tab walks both link end frames in turn (on the restraint_link_ends picker).
static func restraint_link_tab(t, fix: Dictionary) -> void:
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var ends: Array=fix.ends
 var a=String(ends[0].name).trim_prefix("RestraintFrame_") if ends.size()==2 else ""
 var b=String(ends[1].name).trim_prefix("RestraintFrame_") if ends.size()==2 else ""
 var visited=[]
 if a!="":
  for i in fix.frames.size():
   await keys.tap(t,KEY_TAB);visited.append(String(fix.picker.focus_id))
 var ia=visited.find(a);var ib=visited.find(b)
 t.check(ia>=0 and ib>=0 and absi(ia-ib)==1,"RESTRAINT LINK restraint_link_tab: Tab walks both end frames in turn: "+str(visited))

# A click on the thigh end (on the restraint_link_ends picker) charges the rope there and the
# splash stays at that end: the anchor end takes nothing.
static func restraint_link_splash(t, fix: Dictionary) -> void:
 var ui=t.ui
 var link=fix.link;var anchor=fix.anchor;var thigh=fix.thigh;var row=fix.row
 var hits={}
 for hit in ui.game.Cards.Splash.select(ui.game,row.payload): hits[String(hit.target)]=float(hit.preview.damage)
 var before={String(link.id):float(link.durability),String(anchor.id):float(anchor.durability),String(thigh.id):float(thigh.durability)}
 var thigh_frames=fix.ends.filter(func(f):return String(f.get_meta("body_id",""))=="thigh")
 if thigh_frames.size()==1: await t.click_control(thigh_frames[0]);await t.frames()
 var settled=thigh_frames.size()==1 and is_equal_approx(ui.game._equipment(link.id).durability,before[link.id]-float(row.payload.preview.damage)) and not hits.has(String(anchor.id)) and is_equal_approx(ui.game._equipment(anchor.id).durability,before[anchor.id])
 for id in hits:
  if before.has(id) and id!=String(link.id): settled=settled and is_equal_approx(ui.game._equipment(id).durability,before[id]-hits[id])
 t.check(settled,"RESTRAINT LINK restraint_link_splash: a click on the thigh end charges the rope there and the splash stays at that end: hits=%s" % str(hits))

# One-end-gray fixture: a knife on a crotch-wrist link offers the wrist end only; the crotch end
# sits on a special slot the knife cannot reach. Opens the picker and returns it with its ends for
# restraint_link_gray_reason, restraint_link_end_key and restraint_link_gray_submit.
static func link_gray_fixture(t) -> Dictionary:
 var ui=t.ui
 var curse=preload("res://tests/curse_ui_cases.gd")
 empty_body(t)
 ui.game.state.wall="normal";ui.game.state.wall_distance=0;ui.game.state.energy=5
 var crotch=ui.game._install_special("crotch_rope_low","special_3_a")
 var wrist=ui.game.add_fixture("wrist",4,10)
 var rope=ui.game._install_link(crotch.id,wrist.id,8,"fixture")
 var knife=preload("res://tests/curse_cases.gd").give(ui.game,"pocket_knife")
 ui.card_faces[knife.uid]=false;ui.render();await t.frames()
 await curse.click_card(t,knife.uid);await t.frames()
 var mixed=ui.find_child("RestraintPicker",true,false)
 var rope_ends=(mixed.find_children("RestraintFrame_*","",true,false) if mixed!=null and not rope.is_empty() else []).filter(func(f):return String(f.get_meta("target",""))==String(rope.id))
 return {"picker":mixed,"ends":rope_ends,"knife":knife}

# The gray link end's reason (one-end-gray fixture) is the rule's refusal for that end, not the
# generic per-piece reason of the link.
static func restraint_link_gray_reason(t, fix: Dictionary) -> void:
 var ui=t.ui
 var gray_end=fix.ends.filter(func(f):return String(f.get_meta("frame_kind",""))!="open")
 var gray_detail=String(fix.picker._entry(String(gray_end[0].name).trim_prefix("RestraintFrame_")).detail) if gray_end.size()==1 else "?"
 var gray_want=ui.game.CopyRouter.text(ui.game,{"kind":"game.target_refusal","args":{"code":"outside_target_slots","slots":ui.game.Cards.Rules.FOLLOW_THROUGH_SLOTS},"fallback":""})
 t.check(gray_detail!="" and gray_detail==gray_want,"RESTRAINT LINK restraint_link_gray_reason: a gray link end shows the rule's reason for that end: "+str([gray_detail,gray_want]))

# The picker spells the end key only through the core spelling handed in (no own "|" join to fall
# back on); read on the one-end-gray fixture's picker.
static func restraint_link_end_key(t, fix: Dictionary) -> void:
 var ui=t.ui
 var handed=fix.picker._data.get("end_key",Callable()) if fix.picker!=null else Callable()
 var picker_source=FileAccess.get_file_as_string("res://ui/battle/restraint_picker.gd")
 t.check(handed==ui.game.Cards.link_end_key and picker_source!="" and not picker_source.contains("\"|\""),"RESTRAINT LINK restraint_link_end_key: the picker reads link end keys only through the handed-in Cards.link_end_key: "+str(handed))

# One end gray (nearest counterexample to restraint_link_splash): the gray end's click submits
# nothing and opens its detail, and the usable wrist end then submits once.
static func restraint_link_gray_submit(t, fix: Dictionary) -> void:
 var ui=t.ui
 var rope_ends: Array=fix.ends
 var open_end=rope_ends.filter(func(f):return String(f.get_meta("frame_kind",""))=="open")
 var gray_end=rope_ends.filter(func(f):return String(f.get_meta("frame_kind",""))!="open")
 var mixed_before=ui.game.export_snapshot()
 var gray_ok=false
 if gray_end.size()==1:
  await t.click_control(gray_end[0]);await t.frames()
  gray_ok=ui.game.export_snapshot()==mixed_before and ui.term_anchor==gray_end[0]
 var wrist_end=open_end.size()==1 and String(open_end[0].get_meta("body_id",""))=="wrist"
 if open_end.size()==1: await t.click_control(open_end[0]);await t.frames()
 t.check(rope_ends.size()==2 and wrist_end and gray_ok and ui.game.state.version==mixed_before.version+1 and not ui.card_buttons.has(fix.knife.uid),"RESTRAINT LINK restraint_link_gray_submit: with one end gray only the usable end submits; a gray end click only opens its detail: "+str([rope_ends.size(),wrist_end,gray_end.size(),gray_ok]))

# Shared ring of an open picker (run on the restraint_link_ends picker): every frame's
# leader starts on its part's ring, one ring per part, and at least one part carries two frames.
static func restraint_link_ring(t, picker) -> void:
 var lay: Dictionary=picker._layout
 var ring_ok=true;var distinct={};var per_part={}
 for id in lay.frames:
  var node=picker.find_child("RestraintFrame_"+String(id),true,false)
  var part=String(node.get_meta("body_id","")) if node!=null else ""
  distinct[part]=true;per_part[part]=int(per_part.get(part,0))+1
  ring_ok=ring_ok and lay.rings.has(part) and lay.leaders[id][0].distance_to(lay.rings[part])<=float(lay.ring_radius)+0.5
 var shared=per_part.values().any(func(n):return n>=2)
 t.check(ring_ok and shared and lay.rings.size()==distinct.size(),"RESTRAINT LINK restraint_link_ring: frames on one part share one ring: rings=%d parts=%d per_part=%s" % [lay.rings.size(),distinct.size(),str(per_part)])

# Settling a selectable frame: one submit through the router, in the same call as the click and before
# any motion; the chosen frame's stroke runs back to the new value, then the picture fades, and the
# picker is gone within LEAVE_SECONDS (input not locked: a press meanwhile ends it at once; so do a
# touch press, taken by the touch bridge whose click on the lift reaches the control under it, a
# right press, Enter and Escape, each still arriving once). Stepped by hand, both parts are most of
# their way at half their length. Boundary: with reduced motion it closes in the same frame. After a
# submit from an overlay card the leaving picker keeps its overlay as it was, its dim going by its
# own curve only, and takes no pointer: a press outside reaches the control under it and ends the
# leave.
static func restraint_pick_settle(t) -> void:
 var ui=t.ui
 var curse=preload("res://tests/curse_ui_cases.gd")
 # The budget is the table's, the time is the node's: a tween running longer than the table says is
 # red. The table itself is the longer of its two parts, stated here once more.
 var limit_ms=Motion.LEAVE_SECONDS*1000.0
 t.check(is_equal_approx(Motion.LEAVE_SECONDS,maxf(Motion.LEAVE_STROKE,Motion.LEAVE_FADE_AFTER+Motion.LEAVE_FADE)) and Motion.LEAVE_FADE_AFTER<Motion.LEAVE_STROKE and Motion.DIM_OUT<=Motion.LEAVE_SECONDS,"RESTRAINT SETTLE restraint_pick_settle: the leave is as long as its parts, the fade overlapping the end of the stroke run: "+str([Motion.LEAVE_SECONDS,Motion.LEAVE_STROKE,Motion.LEAVE_FADE_AFTER,Motion.LEAVE_FADE,Motion.DIM_OUT]))
 # The release is pushed without the helper's settle wait (which outlasts the leave), so the
 # leaving picker is observed in the same frame as the submit: the one returned, or null.
 var submit_now=func(point: Vector2):
  motion_click(t,point)
  var found=ui.get_node_or_null("RestraintPickerLeaving")
  return found if found!=null and not found.is_queued_for_deletion() else null
 # A press alone, pushed the same way: within the helper's wait the leave could end by itself.
 var press_now=func(point: Vector2):
  var press=InputEventMouseButton.new();press.position=point;press.global_position=point;press.button_index=MOUSE_BUTTON_LEFT;press.pressed=true;press.button_mask=MOUSE_BUTTON_MASK_LEFT
  t.root.push_input(press,true)
 var reduced=ui.display_settings.reduced_card_motion
 var results={}
 # The pressed leave: [running before the press, ended right after it].
 var cut=[]
 # Other input while leaving, by name: [running before it, ended right after it, arrived once with
 # nothing more submitted].
 var inputs={}
 # The leave stepped by hand, by moment: whether the reading there is right, then the reading.
 var steps={}
 for motion in ["full","stepped","reduced","pressed","touch","right","enter","escape"]:
  ui.display_settings.reduced_card_motion=motion=="reduced"
  var card=await menu_fixture(t,["wrist","ankle"])
  var ankle=ui.game.state.equipment.filter(func(e):return e.slot=="ankle")[0]
  var row=Queries.find(ui.view,"card",{"uid":card.uid,"target":ankle.id,"free":false})
  var before=ui.game.export_snapshot()
  await curse.click_card(t,card.uid);await t.frames()
  var frame=t.restraint_frame("ankle",ankle.id)
  var old_ratio=frame.get_node("RestraintFrameArt/DurabilityStroke").ratio if frame!=null else -1.0
  var leaving=null
  var started=Time.get_ticks_msec()
  if frame!=null:
   var point=frame.get_global_rect().get_center()
   await t.move_mouse(point)
   started=Time.get_ticks_msec()
   leaving=submit_now.call(point)
  var submitted=ui.game.state.version==before.version+1 and ui.game.state.energy==before.energy-row.cost and ui.find_child("RestraintPicker",true,false)==null
  var stroke_ratio=-1.0
  if leaving!=null and leaving.has_node("RestraintFrame_"+ankle.id):
   stroke_ratio=leaving.get_node("RestraintFrame_"+ankle.id+"/RestraintFrameArt/DurabilityStroke").ratio
  # Read now: a freed leaving node compares equal to null afterwards.
  var seen_leaving=leaving!=null
  var elapsed=-1
  var step_ms=0
  if motion=="stepped" and leaving!=null:
   # Same frame as the submit, on the leave's own tween: no wall clock.
   var going: Tween=leaving._leaving
   var stroke=leaving.get_node("RestraintFrame_"+ankle.id+"/RestraintFrameArt/DurabilityStroke")
   var left: Dictionary=ui.game._equipment(ankle.id)
   var goal=float(left.durability)/float(left.maximum) if not left.is_empty() else 0.0
   var back=func():return (old_ratio-stroke.ratio)/(old_ratio-goal) if old_ratio>goal else -1.0
   going.pause()
   steps.start=[old_ratio>goal and back.call()==0.0 and leaving.modulate.a==1.0,old_ratio,goal]
   going.custom_step(Motion.LEAVE_STROKE/2.0)
   steps.stroke_half=[back.call()>EASED_HALF and back.call()<1.0 and leaving.modulate.a==1.0,back.call(),leaving.modulate.a]
   going.custom_step(Motion.LEAVE_STROKE-going.get_total_elapsed_time())
   steps.stroke_end=[is_equal_approx(back.call(),1.0) and leaving.modulate.a<1.0,back.call(),leaving.modulate.a]
   going.custom_step(Motion.LEAVE_FADE_AFTER+Motion.LEAVE_FADE/2.0-going.get_total_elapsed_time())
   steps.fade_half=[leaving.modulate.a<1.0-EASED_HALF and leaving.modulate.a>0.0,leaving.modulate.a]
   going.custom_step(Motion.LEAVE_SECONDS-0.002-going.get_total_elapsed_time())
   steps.last=[not leaving.is_queued_for_deletion() and leaving.modulate.a<0.01,leaving.modulate.a]
   going.custom_step(0.01)
   steps.gone=[leaving.is_queued_for_deletion()]
  elif motion=="pressed" and leaving!=null:
   # Pressed in the submit's frame, not waited for, so the leave cannot have ended by itself:
   # running before the press, gone or queued for deletion right after it (no wall clock).
   var running=is_instance_valid(leaving) and not leaving.is_queued_for_deletion()
   press_now.call(Vector2(1500,70))
   cut=[running,not is_instance_valid(leaving) or leaving.is_queued_for_deletion()]
   await t.mouse_button(Vector2(1500,70),MOUSE_BUTTON_LEFT,false)
  elif leaving!=null and motion in ["touch","right","enter","escape"]:
   # Pushed in the submit's frame too. Touch: the press alone (no mouse twin: emulate_mouse_from_touch
   # is off in project.godot and ui/touch_input.gd::_ready), which the touch bridge must take; its lift
   # then makes the bridge's own click (the hold clock paused, so no frame length turns the tap into a
   # hold): the draw pile button under it runs once (its drawer opens; twice would close it again).
   # Right: the button under it gets the one right press. Enter and Escape reach the keyboard layer.
   var running=is_instance_valid(leaving) and not leaving.is_queued_for_deletion()
   var target: Control=ui.find_child("DrawPileButton",true,false)
   var spot: Vector2=target.get_global_rect().get_center() if target!=null else Vector2(1500,70)
   var runs=[0];var rights=[0]
   if target!=null:
    target.pressed.connect(func():runs[0]+=1)
    target.gui_input.connect(func(e):if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT: rights[0]+=1)
   var ended=false;var arrived=false
   match motion:
    "touch":
     ui.touch_input.set_process(false)
     motion_touch(t,spot,true)
     ended=not is_instance_valid(leaving) or leaving.is_queued_for_deletion()
     var taken=ui.touch_input.finger==0
     await t.frames()
     motion_touch(t,spot,false)
     await t.frames()
     ui.touch_input.set_process(true)
     arrived=taken and target!=null and runs[0]==1 and ui.show_deck and ui.deck_zone=="draw"
    "right":
     var down=InputEventMouseButton.new();down.position=spot;down.global_position=spot;down.button_index=MOUSE_BUTTON_RIGHT;down.pressed=true;down.button_mask=MOUSE_BUTTON_MASK_RIGHT
     t.root.push_input(down,true)
     ended=not is_instance_valid(leaving) or leaving.is_queued_for_deletion()
     await t.mouse_button(spot,MOUSE_BUTTON_RIGHT,false)
     arrived=rights[0]==1
    _:
     var code=KEY_ENTER if motion=="enter" else KEY_ESCAPE
     ui.keyboard_input.held_keys.erase(code)
     var down=InputEventKey.new();down.keycode=code;down.pressed=true
     t.root.push_input(down,true)
     ended=not is_instance_valid(leaving) or leaving.is_queued_for_deletion()
     arrived=ui.keyboard_input.held_keys.has(code)
     var up=InputEventKey.new();up.keycode=code;up.pressed=false
     t.root.push_input(up,true)
   await t.frames()
   inputs[motion]=[running,ended,arrived and ui.game.state.version==before.version+1]
   ui._close_drawers();ui._refresh_drawers()
  else:
   # The stay is measured in process time (the clock the leave tween runs on), not wall time:
   # the sum of frame deltas the picker survived stays under the leave length, give or take the
   # frame it starts in and the one it ends in, so a busy machine only widens the bound by two of
   # its longest frames.
   var alive=0.0;var longest=0.0
   while is_instance_valid(leaving) and Time.get_ticks_msec()-started<1000:
    await t.root.get_tree().process_frame
    var delta=ui.get_process_delta_time()
    longest=maxf(longest,delta)
    if is_instance_valid(leaving): alive+=delta
   elapsed=roundi(alive*1000.0);step_ms=ceili(longest*1000.0)
  results[motion]=[submitted,seen_leaving,stroke_ratio<=old_ratio,elapsed,is_instance_valid(leaving),step_ms]
  await t.frames()
 ui.display_settings.reduced_card_motion=reduced
 t.check(results.full[0] and results.full[1] and results.full[2] and not results.full[4] and results.full[3]<=limit_ms+2*results.full[5],"RESTRAINT SETTLE restraint_pick_settle: a frame click submits once; the picker stays at most LEAVE_SECONDS with the stroke running back, then closes: "+str(results.full))
 t.check(results.stepped[0] and steps.size()==6 and steps.values().all(func(s):return s[0]),"RESTRAINT SETTLE restraint_pick_settle: the leave runs the stroke back first and fades the picture after it, each most of its way at half its length, and is gone at its end: "+str(steps))
 t.check(results.reduced[0] and not results.reduced[1],"RESTRAINT SETTLE restraint_pick_settle: reduced motion closes the picker in the same frame: "+str(results.reduced))
 t.check(results.pressed[0] and results.pressed[1] and cut==[true,true] and not results.pressed[4],"RESTRAINT SETTLE restraint_pick_settle: a press while leaving ends it at once: "+str(results.pressed+[cut]))
 t.check(inputs.size()==4 and inputs.values().all(func(r):return r==[true,true,true]),"RESTRAINT SETTLE restraint_pick_settle: while leaving, a touch press (the touch bridge takes it and its tap runs the control under it), a right press, Enter or Escape ends the leave at once and arrives once, submitting nothing more: "+str(inputs))
 # Leaving after a submit from an overlay card: the leaving node changes no overlay and takes no
 # pointer. A move onto another stacked frame keeps the overlay as it was; its dim on screen (the
 # overlay's own times the node's fade) is whole until the last DIM_OUT and then eases out by that
 # curve alone; a press outside the stay area reaches the control under it (a real control of the
 # battle layout) and ends the leave at once.
 ui.display_settings.reduced_card_motion=false
 var start_size=t.root.size
 await arc_viewport(t,false)
 var lcard=await arc_fixture(t,ARC_FOLDED)
 var lpicker=await arc_open(t,lcard)
 var overlay=["no picker"]
 if lpicker!=null and lpicker._layout.stacks.size()>=2:
  var pick=null;var host=""
  for h in lpicker._layout.stacks:
   await t.move_mouse(lpicker._frames[h].get_global_rect().get_center());await t.frames()
   var open=lpicker.find_children("RestraintCard_*","",true,false).filter(func(c):return String(c.get_meta("frame_kind",""))=="open")
   if not open.is_empty(): pick=open[0];host=String(h);break
  var other=lpicker._layout.stacks.keys().filter(func(h):return String(h)!=host)
  var other_point: Vector2=lpicker._frames[other[0]].get_global_rect().get_center() if pick!=null else Vector2.ZERO
  var other_stay: Rect2=Rect2(lpicker._layout.expand[host].stay) if pick!=null else Rect2()
  var lbefore=ui.game.export_snapshot()
  var lleaving=null
  if pick!=null:
   var point=pick.get_global_rect().get_center()
   await t.move_mouse(point)
   lleaving=submit_now.call(point)
  var lsubmitted=ui.game.state.version==lbefore.version+1
  var seen=lleaving!=null
  var kept=false;var got=[0];var ended=false;var target_ok=false;var dims=[]
  if seen:
   var target: Control=ui.find_child("DrawPileButton",true,false)
   var tpoint=target.get_global_rect().get_center() if target!=null else Vector2.ZERO
   target_ok=target!=null and not other_stay.has_point(tpoint)
   if target!=null: target.gui_input.connect(func(e):if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT: got[0]+=1)
   # The move is pushed without waiting too: the leave must still be running.
   motion_point(t,other_point)
   # Kept as it was: still the host's overlay with every card ignoring the pointer (closing it,
   # opening another or a card that takes the pointer all fail).
   kept=is_instance_valid(lleaving) and String(lleaving.expanded)==host and lleaving.find_children("RestraintCard_*","",true,false).all(func(c):return c.mouse_filter==Control.MOUSE_FILTER_IGNORE)
   for at in [Motion.LEAVE_SECONDS-Motion.DIM_OUT,Motion.LEAVE_SECONDS-Motion.DIM_OUT/2.0]:
    lleaving._leaving.custom_step(at-lleaving._leaving.get_total_elapsed_time())
    dims.append(lleaving._dim()*lleaving.modulate.a)
   press_now.call(tpoint)
   ended=not is_instance_valid(lleaving) or lleaving.is_queued_for_deletion()
   await t.root.get_tree().process_frame
   # Release off the control so the press never becomes a click.
   await t.mouse_button(Vector2(t.root.size)-Vector2(4,4),MOUSE_BUTTON_LEFT,false)
  overlay=[lsubmitted,seen,target_ok,kept,got[0],ended,dims]
 ui.density_override=0.0;t.root.size=start_size;await t.frames(8)
 ui.display_settings.reduced_card_motion=reduced
 t.check(overlay.size()==7 and overlay[0] and overlay[1] and overlay[2] and overlay[3] and overlay[4]==1 and overlay[5],"RESTRAINT SETTLE restraint_pick_settle: after an overlay card submit the leaving picker keeps its overlay as it was on a move, and a press outside the stay area reaches the control under it and ends the leave at once: "+str(overlay))
 t.check(overlay.size()==7 and overlay[6].size()==2 and is_equal_approx(overlay[6][0],1.0) and overlay[6][1]<1.0-EASED_HALF and overlay[6][1]>0.1,"RESTRAINT SETTLE restraint_pick_settle: the dim of a leaving overlay is whole until its last DIM_OUT, then eases out by its own curve, not multiplied by the fade: "+str(overlay))

# The other character (real input): the witch's picker draws her sidebar portrait, with wrist and
# ankle restraints the rings sit on that portrait's anchors for those parts, and a click on a
# selectable frame submits once.
static func restraint_witch_picker(t) -> void:
 var ui=t.ui
 var saved_character=ui.selected_character
 ui.selected_character="witch"
 var wcard=await menu_fixture(t,["wrist","ankle"])
 var wbefore=ui.game.export_snapshot()
 var wpicker=await arc_open(t,wcard)
 var witch=["no picker"]
 if wpicker!=null:
  var portrait=wpicker.get_node("RestraintPortrait")
  var anchors: Dictionary=portrait.anchor_points()
  var rings: Dictionary=wpicker._layout.rings
  var on_anchor=["wrist","ankle"].all(func(part):return anchors.has(part) and rings.has(part) and Vector2(rings[part]).distance_to(portrait.position+anchors[part])<=0.5)
  var sidebar=bool(portrait.witch_portrait) and portrait._anchor_base_key()=="sidebar"
  var open=wpicker.find_children("RestraintFrame_*","",true,false).filter(func(f):return String(f.get_meta("frame_kind",""))=="open")
  var wsubmitted=false
  if not open.is_empty():
   await t.click_control(open[0]);await t.frames()
   wsubmitted=ui.game.state.version==wbefore.version+1 and ui.game.state.energy<wbefore.energy
  witch=[sidebar,on_anchor,wsubmitted]
 ui.selected_character=saved_character
 t.check(witch.size()==3 and not witch.has(false),"RESTRAINT WITCH restraint_witch_picker: the witch's wrist and ankle rings sit on the sidebar portrait's anchors and a selectable frame click submits once: "+str(witch))

# Arc template inputs for the pure layout checks: the three token sets (desktop hit 56, coarse hit
# 102 and its upper bound 112) and the three base portraits (anchors from the shipped anchor
# tables, converted like ui/equipment_portrait.gd::anchor_points for a portrait of the texture's
# aspect).
const ARC_TOKENS={
 "desktop":{"hit":56.0,"gap_s":4.0,"gap_m":8.0,"gap_l":16.0,"coarse":false},
 "coarse102":{"hit":102.0,"gap_s":6.0,"gap_m":12.0,"gap_l":24.0,"coarse":true},
 "coarse112":{"hit":112.0,"gap_s":6.0,"gap_m":12.0,"gap_l":24.0,"coarse":true}}
const ARC_BASES={"free":"original","bound":"original","sidebar":"witch"}
const ARC_CROSS_LINKS=[["wrist","special_1"],["hands","special_3"],["forearm","thigh"],["upper_arm","ankle"]]

static func arc_scene(token: String, base: String) -> Dictionary:
 var Layout=preload("res://ui/battle/callout_layout.gd")
 var tokens: Dictionary=ARC_TOKENS[token].duplicate()
 var regions=preload("res://data/equipment.gd").PANEL_REGIONS
 tokens.regions=regions.map(func(r):return String(r.id))
 var table=JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/portrait-anchors-%s.json" % ARC_BASES[base])).bases[base]
 var tex: Vector2=load(String(table.texture)).get_size()
 var portrait=Layout.portrait_rect(Layout.CANVAS,tokens,tex.x/tex.y)
 var f=portrait.size.y/tex.y
 var anchors={};var region_of={}
 for part in table.anchors: anchors[part]=portrait.position+(Vector2(table.anchors[part][0],table.anchors[part][1])-Vector2(table.crop[0],table.crop[1]))*f
 for r in regions:
  for part in r.members: region_of[part]=String(r.id)
 return {"tokens":tokens,"portrait":portrait,"anchors":anchors,"region_of":region_of,"card":Layout.card_rect(tokens,Vector2(158,252))}

# Items in body group order: `counts` part -> pieces ("part#j"), the last hosts[part] pieces of a
# part stack behind "part#0"; each link [a, b] adds one end frame "L<i>@<part>" after its part's
# pieces. grade: every piece "open" unless `grades` names it.
static func arc_items(scene: Dictionary, counts: Dictionary, links: Array=[], hosts: Dictionary={}, grades: Dictionary={}) -> Array:
 var items=[]
 for part in scene.anchors:
  var n=int(counts.get(part,0))
  for j in n:
   var id="%s#%d" % [part,j]
   items.append({"id":id,"part":part,"region":scene.region_of[part],"anchor":scene.anchors[part],"grade":String(grades.get(id,"open")),"link":"","host":"%s#0" % part if j>=n-int(hosts.get(part,0)) and j>0 else ""})
  for i in links.size():
   for end in links[i]:
    if end==part: items.append({"id":"L%d@%s" % [i,part],"part":part,"region":scene.region_of[part],"anchor":scene.anchors[part],"grade":"open","link":"L%d" % i,"host":""})
 return items

static func arc_layout(scene: Dictionary, items: Array, page: String="") -> Dictionary:
 return preload("res://ui/battle/callout_layout.gd").layout(items,scene.portrait,scene.card,scene.tokens,page)

# Slot faults of one layout: overlap, off canvas, on the portrait, the card or the region tabs,
# smaller than hit, a side over K.
static func arc_faults(scene: Dictionary, out: Dictionary) -> Array:
 var Layout=preload("res://ui/battle/callout_layout.gd")
 var faults=[]
 var hit=float(scene.tokens.hit)
 var tabs=Rect2()
 if out.pages.size()>1: tabs=Rect2(scene.card.position.x,scene.card.end.y+scene.tokens.gap_m,scene.card.size.x,out.pages.size()*hit+(out.pages.size()-1)*scene.tokens.gap_m)
 var ids=out.frames.keys()
 for i in ids.size():
  var r: Rect2=out.frames[ids[i]]
  if not Rect2(Vector2.ZERO,Layout.CANVAS).grow(0.001).encloses(r): faults.append("canvas:"+ids[i])
  if r.intersects(scene.portrait): faults.append("portrait:"+ids[i])
  if r.intersects(scene.card): faults.append("card:"+ids[i])
  if tabs.has_area() and r.intersects(tabs): faults.append("tabs:"+ids[i])
  if r.size.y<hit-0.001 or r.size.x<hit-0.001: faults.append("hit:"+ids[i])
  for j in range(i+1,ids.size()):
   if r.intersects(out.frames[ids[j]]): faults.append("overlap:"+ids[i]+"/"+ids[j])
 var k=int(Layout.sizes(scene.tokens).k)
 for s in ["left","right"]:
  if out.side.values().count(s)>k: faults.append("capacity:"+s)
 return faults

# Leader faults: a first run that is not horizontal or whose bend leaves the span between the join
# and the bend line, proper crossings (all, and those touching no link frame) and leaders through
# another slot or the card.
static func arc_leader_faults(scene: Dictionary, out: Dictionary) -> Dictionary:
 var Layout=preload("res://ui/battle/callout_layout.gd")
 var bends=[];var through=[]
 var ids=out.leaders.keys()
 for id in ids:
  var l: Array=out.leaders[id]
  var e: Vector2=l[2];var b: Vector2=l[1]
  var inner=b.x>=e.x if out.side[id]=="left" else b.x<=e.x
  if not is_equal_approx(b.y,e.y) or not inner: bends.append(id)
  for other in ids:
   if other!=id and (Layout.seg_rect(l[0],l[1],out.frames[other]) or Layout.seg_rect(l[1],l[2],out.frames[other])): through.append(id+">"+other)
  if Layout.seg_rect(l[0],l[1],scene.card) or Layout.seg_rect(l[1],l[2],scene.card): through.append(id+">card")
 var crossings=0;var plain=0
 for a in ids.size():
  for c in range(a+1,ids.size()):
   var la: Array=out.leaders[ids[a]];var lc: Array=out.leaders[ids[c]]
   for i in 2:
    for j in 2:
     if Layout.seg_cross(la[i],la[i+1],lc[j],lc[j+1]):
      crossings+=1
      if not String(ids[a]).begins_with("L") and not String(ids[c]).begins_with("L"): plain+=1
 return {"bends":bends,"through":through,"crossings":crossings,"plain":plain}

# Callout layout (pure): three token sets x three bases x {1, 9, 14, 15, 72} pieces x {0, 1, 4}
# links: slots never overlap, stay on the canvas, off the portrait, the card and the tabs, at least
# one hit; a side holds at most K frames; with single units and no link the sides differ by at
# most one; the cut holds (every left part anchor x <= every right part anchor x); the same input
# gives the same output; the two sides' staggers differ.
static func restraint_callout_layout(t) -> void:
 var faults=[];var unbalanced=[];var cut=[];var drift=[];var mirrored=[]
 for token in ARC_TOKENS:
  for base in ARC_BASES:
   var scene=arc_scene(token,base)
   var parts=scene.anchors.keys()
   for total in [1,9,14,15,72]:
    for nlinks in [0,1,4]:
     var counts={}
     for i in total: counts[parts[i%parts.size()]]=int(counts.get(parts[i%parts.size()],0))+1
     var items=arc_items(scene,counts,ARC_CROSS_LINKS.slice(0,nlinks))
     var out=arc_layout(scene,items)
     var tag="%s/%s/%d/%d" % [token,base,total,nlinks]
     var bad=arc_faults(scene,out)
     if not bad.is_empty(): faults.append(tag+":"+str(bad.slice(0,3)))
     var left=out.side.values().count("left");var right=out.side.values().count("right")
     if nlinks==0 and out.pages.size()<=1 and (out.mode=="fold" or counts.values().all(func(n):return n==1)) and absi(left-right)>1: unbalanced.append(tag+":%d/%d" % [left,right])
     var lx=-INF;var rx=INF
     for id in out.frames:
      if String(id).begins_with("L"): continue
      var x=float(scene.anchors[String(id).get_slice("#",0)].x)
      if out.side[id]=="left": lx=maxf(lx,x)
      else: rx=minf(rx,x)
     if lx>rx+0.001: cut.append(tag)
     if arc_layout(scene,items)!=out: drift.append(tag)
     if token=="desktop" and base=="free" and total==14 and nlinks==0:
      var offsets={"left":[],"right":[]}
      for id in out.order: offsets[out.side[id]].append(roundi(scene.portrait.position.x-out.frames[id].end.x) if out.side[id]=="left" else roundi(out.frames[id].position.x-scene.portrait.end.x))
      if offsets.left==offsets.right or offsets.left.is_empty(): mirrored.append(str(offsets))
 t.check(faults.is_empty(),"RESTRAINT LAYOUT restraint_callout_layout: slots separate, on canvas, off portrait, card and tabs, at least one hit, at most K per side: "+str(faults.slice(0,4)))
 t.check(unbalanced.is_empty(),"RESTRAINT LAYOUT restraint_callout_layout: single units split evenly (sides differ by at most one): "+str(unbalanced.slice(0,4)))
 t.check(cut.is_empty(),"RESTRAINT LAYOUT restraint_callout_layout: every left part anchor lies left of every right part anchor: "+str(cut.slice(0,4)))
 t.check(drift.is_empty(),"RESTRAINT LAYOUT restraint_callout_layout: the same input gives the same layout field by field: "+str(drift.slice(0,4)))
 t.check(mirrored.is_empty(),"RESTRAINT LAYOUT restraint_callout_layout: the two sides stagger differently: "+str(mirrored))

# Pieces shown by one layout: id -> times it appears in a frame or a stack.
static func arc_seen(out: Dictionary) -> Dictionary:
 var seen={}
 for id in out.frames: seen[id]=int(seen.get(id,0))+1
 for id in out.stacks:
  for piece in out.stacks[id]: seen[piece]=int(seen.get(piece,0))+1
 return seen

# Layout around raised mixed targets (pure): with avoid rects (a cell door across the right column,
# the capture bar row in the left column) no slot comes within gap_s of them, on desktop and touch, dense, spread
# and with links, every piece still shows exactly once and the other slot faults stay clear.
# Nearest counterexample: the same input with no avoid rect lays out field by field like the call
# without the argument, and there a slot does lie on the door (so the positive case is not empty).
# Boundary: a door tall enough to leave the right column little room folds or pages, still with
# no slot on it and every piece shown exactly once over the pages.
static func restraint_layout_avoid(t) -> void:
 # Loaded untyped so the call is checked when it runs, not when this file parses.
 var lay=load("res://ui/battle/callout_layout.gd")
 var hits=[];var faults=[];var lost=[];var same=[];var under=[];var tight=[]
 for token in ["desktop","coarse102","coarse112"]:
  var scene=arc_scene(token,"bound" if token!="coarse112" else "sidebar")
  var gs=float(scene.tokens.gap_s)
  var door=Rect2(803,280,735,42)
  # The capture bar row as measured in the live battle (left column, under the action area).
  var left=Rect2(6,590,348,102) if scene.tokens.coarse else Rect2(8,636,344,56)
  var full={}
  for part in scene.anchors: full[part]=2
  var inputs={"dense":[full,[]],"spread":[{"neck":3,"wrist":3,"thigh":4,"ankle":2,"eyes":2},[]],"links":[{"neck":1,"wrist":2,"thigh":2,"ankle":1,"eyes":1,"feet":1,"calf":1},ARC_CROSS_LINKS.slice(0,2)]}
  for name in inputs:
   var items=arc_items(scene,inputs[name][0],inputs[name][1])
   var ids=items.map(func(it):return String(it.id))
   for avoid in [[door],[door,left]]:
    var tag="%s/%s/%d" % [token,name,avoid.size()]
    var out=lay.layout(items,scene.portrait,scene.card,scene.tokens,"",avoid)
    if not out is Dictionary: faults.append(tag+":no layout");continue
    for id in out.frames:
     for r in avoid:
      if out.frames[id].intersects(r.grow(gs-0.001)): hits.append(tag+":"+id)
    var bad=arc_faults(scene,out)
    if not bad.is_empty(): faults.append(tag+":"+str(bad.slice(0,3)))
    var all_pages={}
    for page in (out.pages if out.pages.size()>1 else [""]):
     var sub=out if page=="" else lay.layout(items,scene.portrait,scene.card,scene.tokens,page,avoid)
     var seen=arc_seen(sub)
     if seen.values().any(func(n):return n!=1): lost.append(tag+"@"+page+":twice")
     for id in seen: all_pages[id]=true
    if all_pages.size()!=ids.size(): lost.append(tag+":%d/%d" % [all_pages.size(),ids.size()])
   var plain=arc_layout(scene,items)
   var empty=lay.layout(items,scene.portrait,scene.card,scene.tokens,"",[])
   if not empty is Dictionary or empty!=plain: same.append(token+"/"+name)
   if plain.frames.values().any(func(r):return r.intersects(door)): under.append(token+"/"+name)
  var tall=Rect2(803,170,735,460)
  var items=arc_items(scene,full,ARC_CROSS_LINKS.slice(0,1))
  var out=lay.layout(items,scene.portrait,scene.card,scene.tokens,"",[tall])
  if not out is Dictionary: tight.append(token+":no layout");continue
  var all_pages={}
  for page in (out.pages if out.pages.size()>1 else [""]):
   var sub=out if page=="" else lay.layout(items,scene.portrait,scene.card,scene.tokens,page,[tall])
   for id in sub.frames:
    if sub.frames[id].intersects(tall.grow(gs-0.001)): tight.append(token+"@"+page+":"+id)
   var seen=arc_seen(sub)
   if seen.values().any(func(n):return n!=1): tight.append(token+"@"+page+":twice")
   for id in seen: all_pages[id]=true
  if all_pages.size()!=items.size(): tight.append(token+":%d/%d" % [all_pages.size(),items.size()])
 t.check(faults.is_empty() and hits.is_empty(),"RESTRAINT AVOID restraint_layout_avoid: no slot within gap_s of a raised target, other slot faults clear: "+str((faults+hits).slice(0,4)))
 t.check(lost.is_empty(),"RESTRAINT AVOID restraint_layout_avoid: around raised targets every piece shows exactly once: "+str(lost.slice(0,4)))
 t.check(same.is_empty() and under.size()>0,"RESTRAINT AVOID restraint_layout_avoid: no avoid rect lays out as before and there a slot lies on the door: "+str([same.slice(0,4),under.size()]))
 t.check(tight.is_empty(),"RESTRAINT AVOID restraint_layout_avoid: a door leaving little room folds or pages, clear of it, each piece once: "+str(tight.slice(0,4)))

# Leader bends (pure): every leader's first run is horizontal with its bend between the join and
# the bend line; on the fixed worst inputs (14 parts x 12 pieces, one part with 12 pieces in
# spread, a spread block of 9 + 5) for three token sets x three bases: no crossing and no leader
# through a slot or the card; at least one input needed a repair (lambda < 1 or a swap). Nearest
# counterexample: with links whose ends straddle the cut only crossings touching a link remain.
static func restraint_leader_bends(t) -> void:
 var bad=[];var repaired=0;var link_faults=[]
 for token in ARC_TOKENS:
  for base in ARC_BASES:
   var scene=arc_scene(token,base)
   var full={}
   for part in scene.anchors: full[part]=12
   var inputs={"14x12":full,"single12":{"neck":12,"eyes":1,"feet":1},"block9+5":{"thigh":9,"calf":1,"ankle":1,"feet":1,"special_3":1,"mouth":1}}
   for name in inputs:
    var out=arc_layout(scene,arc_items(scene,inputs[name]))
    var f=arc_leader_faults(scene,out)
    if not f.bends.is_empty() or not f.through.is_empty() or f.crossings>0: bad.append("%s/%s/%s:%s" % [token,base,name,str([f.bends.slice(0,2),f.through.slice(0,2),f.crossings])])
    if float(out.lambda)<1.0 or int(out.get("repairs",0))>0: repaired+=1
   var linked=arc_layout(scene,arc_items(scene,full,ARC_CROSS_LINKS))
   var lf=arc_leader_faults(scene,linked)
   if lf.plain>0 or not lf.bends.is_empty(): link_faults.append("%s/%s:%d" % [token,base,lf.plain])
 t.check(bad.is_empty(),"RESTRAINT LEADERS restraint_leader_bends: worst inputs keep horizontal first runs, no crossing and no leader through a slot: "+str(bad.slice(0,4)))
 t.check(repaired>0,"RESTRAINT LEADERS restraint_leader_bends: at least one worst input reaches zero only after a repair: repaired=%d" % repaired)
 t.check(link_faults.is_empty(),"RESTRAINT LEADERS restraint_leader_bends: with links straddling the cut only crossings touching a link remain: "+str(link_faults))

# Spread or fold, stacks behind covers (pure, plus the live frames): 14 pieces spread (one frame
# each), 15 fold (one frame per part, n = pieces - 1), N counts pieces not frames; in spread a piece
# with a host takes no frame and sits in its host's stack, the rest keep their order. Boundary:
# touch, one part with 9 pieces and 14 in all folds only that part. Links never fold or stack.
static func restraint_spread_fold(t) -> void:
 var scene=arc_scene("desktop","bound")
 var fourteen=arc_layout(scene,arc_items(scene,{"neck":3,"wrist":3,"thigh":4,"ankle":2,"eyes":2}))
 t.check(fourteen.mode=="spread" and fourteen.frames.size()==14 and fourteen.stacks.is_empty(),"RESTRAINT STACK restraint_spread_fold: 14 pieces spread one frame each: "+str([fourteen.mode,fourteen.frames.size()]))
 var fifteen=arc_layout(scene,arc_items(scene,{"neck":3,"wrist":3,"thigh":5,"ankle":2,"eyes":2}))
 var folded_ok=fifteen.mode=="fold" and fifteen.frames.size()==5 and fifteen.stacks.get("thigh#0",[]).size()==4 and fifteen.stacks.get("neck#0",[]).size()==2
 t.check(folded_ok,"RESTRAINT STACK restraint_spread_fold: 15 pieces fold one frame per part, the first piece carrying the rest: "+str([fifteen.mode,fifteen.frames.size(),fifteen.stacks]))
 # Hosts count as pieces for the threshold: 15 pieces with two stacked still fold.
 var hosted15=arc_layout(scene,arc_items(scene,{"neck":3,"wrist":3,"thigh":5,"ankle":2,"eyes":2},[],{"thigh":2}))
 t.check(hosted15.mode=="fold" and hosted15.frames.size()==5,"RESTRAINT STACK restraint_spread_fold: the threshold counts pieces, not frames left after stacking")
 var hosted=arc_layout(scene,arc_items(scene,{"neck":3,"wrist":3,"thigh":4,"ankle":2,"eyes":2},[],{"thigh":2,"neck":1}))
 var stacked_ok=hosted.mode=="spread" and hosted.frames.size()==11 and hosted.stacks.get("thigh#0",[])==["thigh#2","thigh#3"] and hosted.stacks.get("neck#0",[])==["neck#2"] and not hosted.frames.has("thigh#2") and hosted.frames.has("thigh#1")
 t.check(stacked_ok,"RESTRAINT STACK restraint_spread_fold: in spread a hosted piece takes no frame and sits in its host's stack: "+str([hosted.frames.size(),hosted.stacks]))
 var shown_once=true
 for out in [fourteen,fifteen,hosted]:
  var seen={}
  for id in out.frames: seen[id]=int(seen.get(id,0))+1
  for id in out.stacks:
   for piece in out.stacks[id]: seen[piece]=int(seen.get(piece,0))+1
  shown_once=shown_once and seen.size()==14+int(out==fifteen) and seen.values().all(func(n):return n==1)
 t.check(shown_once,"RESTRAINT STACK restraint_spread_fold: every piece shows exactly once, in a frame or a stack")
 var linked=arc_layout(scene,arc_items(scene,{"neck":3,"wrist":3,"thigh":5,"ankle":2,"eyes":2},[["wrist","thigh"]]))
 t.check(linked.frames.has("L0@wrist") and linked.frames.has("L0@thigh") and not linked.stacks.values().any(func(s):return s.any(func(id):return String(id).begins_with("L"))),"RESTRAINT STACK restraint_spread_fold: link ends never fold or stack")
 var touch=arc_scene("coarse102","bound")
 var crowded=arc_layout(touch,arc_items(touch,{"thigh":9,"neck":1,"eyes":1,"wrist":1,"ankle":1,"feet":1}))
 t.check(crowded.mode=="spread" and crowded.folded==["thigh"] and crowded.frames.size()==6 and crowded.stacks.get("thigh#0",[]).size()==8,"RESTRAINT STACK restraint_spread_fold: over K on touch only the busiest part folds: "+str([crowded.mode,crowded.folded,crowded.frames.size()]))
 # Live hosts (ui/main.gd::_restraint_frames, the only reader of cover_ids): three wrist layers.
 # With no energy nothing is usable, so the two covered pieces stack behind the outermost; with
 # energy a covered piece this card can use keeps its own frame (host empty).
 var ui=t.ui
 var card=await arc_fixture(t,{"wrist":[6,7,8],"thigh":[5]},{"wrist":[0,1,2]},0)
 var ids=ui.game.state.equipment.filter(func(e):return e.slot=="wrist").map(func(e):return String(e.id))
 var frames={}
 for f in ui._restraint_frames({"card_uid":card.uid,"free":false,"version":ui.view.version}): frames[String(f.id)]=f
 var outer=ids[2]
 t.check(frames.size()==4 and String(frames[ids[1]].host)==outer and String(frames[ids[0]].host)==outer and String(frames[outer].host)=="","RESTRAINT STACK restraint_spread_fold: covered pieces nobody can use stack behind the outermost cover of their part: "+str(ids.map(func(id):return frames[id].host)))
 ui.game.state.energy=5;ui.render();await t.frames()
 frames={}
 for f in ui._restraint_frames({"card_uid":card.uid,"free":false,"version":ui.view.version}): frames[String(f.id)]=f
 var agree=ids.slice(0,2).all(func(id):
  var usable=not frames[id].row.is_empty() and bool(frames[id].row.valid)
  return String(frames[id].host)==("" if usable else outer))
 t.check(agree,"RESTRAINT STACK restraint_spread_fold: with energy a covered piece stacks exactly when this card cannot use it: "+str(ids.slice(0,2).map(func(id):return [frames[id].host,frames[id].row.get("valid",null)])))

# Pure link layout: a link's two end frames sit on one side in adjacent rows, joined by a connector
# along their outer edges; the link is placed first (its side follows its ends' mean x and the
# balance never moves it). The connector meets the frames as drawn (link_end_faults), on either
# side and grain. Boundary: on touch a body of 14 folded parts fits one screen, one more link pages
# by region, and every page holding either end region shows both ends.
static func restraint_link_layout(t) -> void:
 var scene=arc_scene("desktop","bound")
 var mid=scene.portrait.get_center().x
 var counts={"neck":1,"wrist":2,"thigh":1,"ankle":1,"eyes":1,"feet":1}
 var out=arc_layout(scene,arc_items(scene,counts,[["wrist","thigh"]]))
 var a="L0@wrist";var b="L0@thigh"
 var rows=out.order.filter(func(id):return out.side[id]==out.side.get(a,""))
 var adjacent=out.frames.has(a) and out.frames.has(b) and absi(rows.find(a)-rows.find(b))==1
 var mean_side="left" if (scene.anchors.wrist.x+scene.anchors.thigh.x)/2.0<mid else "right"
 var joined=out.links.has("L0") and out.links.L0.size()==4 and Rect2(Vector2.ZERO,Vector2(1600,900)).has_point(out.links.L0[1])
 t.check(adjacent and out.side[a]==out.side[b] and out.side[a]==mean_side and joined,"RESTRAINT LINK restraint_link_layout: a link's ends sit on its mean side in adjacent rows, joined by a connector: "+str([out.side.get(a),out.side.get(b),mean_side,rows]))
 # The same body mirrored about the portrait's midline puts the link on the other side; touch too.
 var mirror=scene.duplicate(true)
 for part in mirror.anchors: mirror.anchors[part]=Vector2(2.0*mid-mirror.anchors[part].x,mirror.anchors[part].y)
 var ends=link_end_faults(scene,out,"L0")
 var flipped=arc_layout(mirror,arc_items(mirror,counts,[["wrist","thigh"]]))
 ends.append_array(link_end_faults(mirror,flipped,"L0"))
 var coarse=arc_scene("coarse102","bound")
 ends.append_array(link_end_faults(coarse,arc_layout(coarse,arc_items(coarse,counts,[["wrist","thigh"]])),"L0"))
 var sides=[out.side.get(a,""),flipped.side.get(a,"")]
 t.check(ends.is_empty() and sides.has("left") and sides.has("right"),"RESTRAINT LINK restraint_link_layout: the connector ends on each end frame's drawn outside edge at its slot's centre line, its outside run gap_m outside the slots, through no other slot (left and right side, desktop and touch): "+str([sides,ends.slice(0,6)]))
 var touch=arc_scene("coarse102","bound")
 var all={}
 for part in touch.anchors: all[part]=2
 var one=arc_layout(touch,arc_items(touch,all))
 var paged=arc_layout(touch,arc_items(touch,all,[["wrist","thigh"]]))
 var both={}
 for page in paged.pages:
  var sub=arc_layout(touch,arc_items(touch,all,[["wrist","thigh"]]),page)
  if page in [touch.region_of.wrist,touch.region_of.thigh]: both[page]=sub.frames.has(a) and sub.frames.has(b) and sub.links.has("L0")
 t.check(one.pages.size()<=1 and one.frames.size()==touch.anchors.size(),"RESTRAINT LINK restraint_link_layout: touch fits 14 folded parts on one screen: "+str([one.pages,one.frames.size()]))
 t.check(paged.pages.size()>1 and both.size()==2 and both.values().all(func(v):return v),"RESTRAINT LINK restraint_link_layout: one more link pages by region and both end pages show both ends: "+str([paged.pages,both]))

# Faults of the connector of `link` in the layout `out` against its two end frames as drawn: each
# end point lies on the outside edge (away from the portrait) of its end's drawn rect (`outer`),
# at its slot's centre line inside that rect's height; the run between them stands gap_m outside
# the slots' outside edges; the two end runs stay horizontal; no segment enters another slot, and
# no end run enters its own end's drawn rect.
static func link_end_faults(scene: Dictionary, out: Dictionary, link: String) -> Array:
 var Layout=preload("res://ui/battle/callout_layout.gd")
 var ends=out.frames.keys().filter(func(id):return String(id).begins_with(link+"@"))
 ends.sort_custom(func(p,q):return out.frames[p].position.y<out.frames[q].position.y)
 if ends.size()!=2 or not out.links.has(link) or out.links[link].size()!=4: return ["%s: ends %s, connector %s" % [link,str(ends),str(out.links.get(link))]]
 var pts: Array=out.links[link]
 var left=String(out.side[ends[0]])=="left"
 var faults=[]
 for k in 2:
  var id=String(ends[k]);var p: Vector2=pts[0] if k==0 else pts[3]
  var drawn: Rect2=out.outer[id];var slot: Rect2=out.frames[id]
  var edge=drawn.position.x if left else drawn.end.x
  if not is_equal_approx(p.x,edge) or not is_equal_approx(p.y,slot.get_center().y) or p.y<=drawn.position.y or p.y>=drawn.end.y: faults.append("%s end %s at %s, drawn %s slot %s" % [link,id,str(p),str(drawn),str(slot)])
 var sa: Rect2=out.frames[ends[0]];var sb: Rect2=out.frames[ends[1]]
 var xo=minf(sa.position.x,sb.position.x)-float(scene.tokens.gap_m) if left else maxf(sa.end.x,sb.end.x)+float(scene.tokens.gap_m)
 if not is_equal_approx(Vector2(pts[1]).x,xo) or not is_equal_approx(Vector2(pts[2]).x,xo) or not is_equal_approx(Vector2(pts[1]).y,Vector2(pts[0]).y) or not is_equal_approx(Vector2(pts[2]).y,Vector2(pts[3]).y): faults.append("%s outside run %s, want x %s" % [link,str(pts),str(xo)])
 for k in 3:
  for id in out.frames:
   var own=(k==0 and id==ends[0]) or (k==2 and id==ends[1])
   if not own and Layout.seg_rect(pts[k],pts[k+1],out.frames[id]): faults.append("%s segment %d through slot %s" % [link,k,String(id)])
 if Layout.seg_rect(pts[0],pts[1],out.outer[ends[0]]) or Layout.seg_rect(pts[3],pts[2],out.outer[ends[1]]): faults.append("%s end run inside its drawn frame" % link)
 return faults

# Region pages (real input): desktop shows a dense body with links on one screen without tabs;
# touch pages only past 14 frames, with tabs stacked under the played card, the default page holding
# a selectable frame, a tab switching pages with no command; a right click on a tab, the dim layer
# or the played card exits with no command. A resize while open reflows on the canvas. The page a
# paged opening lands on is kept: the first sync after it, with the same content, keeps the page,
# every frame node and the refusals read at opening (nearest counterexample: the tab switch, which
# rebuilds). So is the page every other rebuild lands on: after a tab switch, after a content change
# that takes away the page shown (another tab) and after one that ends the paging (no tab), the next
# sync of the same content rebuilds nothing.
static func restraint_pick_pages(t) -> void:
 var ui=t.ui
 var curse=preload("res://tests/curse_ui_cases.gd")
 var old_size=t.root.size
 var shown={};var resized=[];var exits=[];var resync=[];var relanded={};var landed_at={};var looks=[]
 # One content change while the picker shows: the pieces of every frame `keep` rejects (special
 # equipment too) leave straight from the state with the links on them (as in
 # restraint_rebuild_lookup), then two syncs of the same content. Returns [rebuilt (new frame nodes,
 # refusals read again), still the live picker, off the page shown before, on a page as `paged`
 # says (one of the tabs, or none and no tabs), frames shown, the second sync kept that page, every
 # frame node and the refusals].
 var land=func(step: String, keep: Callable, paged: bool) -> Array:
  var live=ui.find_child("RestraintPicker",true,false)
  if live==null: landed_at[step]="no picker";return [false]
  var asked=String(live.page);var nodes=live._frames.values();var refusals=live._refusals
  var gone=[]
  for f in live._data.frames:
   if String(f.link)=="" and not keep.call(f): gone.append(String(f.target))
  ui.game.state.equipment=ui.game.state.equipment.filter(func(e):return not String(e.id) in gone)
  ui.game.state.special_equipment=ui.game.state.special_equipment.filter(func(e):return not String(e.id) in gone and not String(e.get("owner_id","")) in gone)
  ui.game.state.links=ui.game.state.links.filter(func(l):return not l.ends.any(func(id):return String(id) in gone))
  ui.view=ui.game.get_view();ui._body_overlay_sync()
  var rebuilt=live._frames.values()!=nodes and not is_same(refusals,live._refusals)
  var page=String(live.page);var built=live._frames.values();var read=live._refusals
  var tabs=live.find_child("RestraintRegions",true,false)
  landed_at[step]="%s -> %s of %s" % [asked,page,str(live._layout.pages)]
  ui._body_overlay_sync()
  return [rebuilt,arc_alive(t,live),page!=asked,(tabs!=null and page in live._layout.pages) if paged else (tabs==null and page==""),not built.is_empty(),String(live.page)==page and live._frames.values()==built and is_same(read,live._refusals)]
 for coarse in [false,true]:
  await arc_viewport(t,coarse)
  var paged=await paged_fixture(t)
  var card: Dictionary=paged[0];var extra=int(paged[1])
  ui.render();await t.frames()
  var before=ui.game.export_snapshot()
  var picker=null
  if coarse:
   # Opened by a click pushed without waiting, so the picker is read in the frame of its first
   # build and the sync below is the first one after opening (a later frame may sync by itself).
   var first=await motion_open(t,card)
   if first!=null:
    var nodes=first._frames.values();var refusals=first._refusals;var page=String(first.page)
    ui._body_overlay_sync()
    resync=[page!="",arc_alive(t,first) and String(first.page)==page,first._frames.values()==nodes,is_same(refusals,first._refusals)]
   picker=await arc_settle(t)
  else: picker=await arc_open(t,card)
  var tabs=picker.find_child("RestraintRegions",true,false) if picker!=null else null
  var record=[picker!=null,tabs!=null,picker._layout.frames.size() if picker!=null else 0,extra]
  if tabs!=null:
   var column=tabs is VBoxContainer and tabs.position.y>=ui.find_child("RestraintPickCard",true,false).position.y+ui.find_child("RestraintPickCard",true,false).size.y
   var default_ok=picker._layout.frames.keys().any(func(id):return picker.frame_kind(id)=="open")
   var other=tabs.get_children().filter(func(b):return b.name!="RestraintRegion_"+picker.page)
   var switched=false
   looks.append(region_tab_look(tabs,picker.page))
   if not other.is_empty():
    var want=String(other[0].name).trim_prefix("RestraintRegion_")
    # Pressed without waiting, so the sync below is the first one after the switch (a later frame
    # may sync by itself).
    var at=other[0].get_global_rect().get_center()
    await t.move_mouse(at);motion_click(t,at)
    var nodes=picker._frames.values();var refusals=picker._refusals
    ui._body_overlay_sync()
    relanded["switch"]=[picker.page==want,arc_alive(t,picker),picker._frames.values()==nodes,is_same(refusals,picker._refusals)]
    await t.frames()
    switched=picker.page==want and ui.game.export_snapshot()==before
    looks.append(region_tab_look(picker.find_child("RestraintRegions",true,false),want))
   record.append_array([column,default_ok,switched])
   for name in ["RestraintRegion_"+picker.page,"BattleFilter","RestraintPickCard"]:
    if ui.find_child("RestraintPicker",true,false)==null: await curse.click_card(t,card.uid);await t.frames()
    var target=ui.find_child(name,true,false)
    var found=target!=null
    if found: await right_click(t,target)
    exits.append([name.get_slice("_",0),found and ui.find_child("RestraintPicker",true,false)==null and ui.game.export_snapshot()==before])
   # Three more links on the legs (any pieces of adjacent parts the link rules accept) keep the body
   # paging without the intimate page. Reopened on that page: the crotch rope leaves with its links,
   # then every piece but the head's, so it stops paging. Each change keeps the frames built after
   # it at their first-build positions (the head leads the frame order and the crotch rope's frames
   # sit after every page landed on), so a stale frame index misreads instead of overrunning.
   var more=0
   for link_pair in [["calf","ankle"],["thigh","calf"],["ankle","feet"],["upper_arm","forearm"],["forearm","wrist"]]:
    for end_a in ui.game.state.equipment.filter(func(e):return e.slot==link_pair[0]):
     for end_b in ui.game.state.equipment.filter(func(e):return e.slot==link_pair[1]):
      if more<3 and not ui.game._install_link(end_a.id,end_b.id,8,"fixture").is_empty(): more+=1
   landed_at["links added"]=more
   ui.render();await t.frames()
   var again=await arc_open(t,card)
   var intimate=again.find_child("RestraintRegion_region_intimate",true,false) if again!=null else null
   if intimate!=null and again.page!="region_intimate": await t.click_control(intimate);await t.frames()
   relanded["vanish"]=land.call("vanish",func(f):return String(f.region)!="region_intimate",true)
   relanded["unpaged"]=land.call("unpaged",func(f):return String(f.region)=="region_head",false)
  shown[coarse]=record
  if not coarse and picker!=null:
   ui.density_override=preload("res://ui/battle/battle_metrics.gd").dp_per_logical(1080,405)
   t.root.size=Vector2i(2400,1080);ui.get_viewport().size_changed.emit();await t.frames(8)
   var live=ui.find_child("RestraintPicker",true,false)
   var hit=float(ui.battle_regions.get("hit",0))
   var canvas=Rect2(Vector2.ZERO,preload("res://ui/battle/callout_layout.gd").CANVAS)
   var live_frames=live.find_children("RestraintFrame_*","",true,false) if live!=null else []
   var inside=not live_frames.is_empty() and live_frames.all(func(f):return f.size.y>=hit and canvas.encloses(Rect2(f.position,f.size)))
   if live!=null: inside=inside and live._layout.leaders.values().all(func(l):return l.all(func(p):return canvas.has_point(p)))
   resized=[live!=null,hit,inside,ui.game.export_snapshot()==before]
  await arc_close(t)
 ui.density_override=0.0
 t.root.size=old_size;await t.frames(8)
 ui.render();await t.frames()
 t.check(shown.has(false) and shown[false][0] and not shown[false][1],"RESTRAINT PAGES restraint_pick_pages: desktop shows a dense body with links on one screen without tabs: "+str(shown.get(false)))
 t.check(resized.size()==4 and resized[0] and resized[1]>56.0 and resized[2] and resized[3],"RESTRAINT PAGES restraint_pick_pages: a resize while open reflows frames and leaders on the canvas at the new grain, with no command: "+str(resized))
 t.check(shown.has(true) and shown[true][1] and shown[true].size()==7 and shown[true][3]>=1 and shown[true][4] and shown[true][5] and shown[true][6],"RESTRAINT PAGES restraint_pick_pages: touch past 14 frames pages by region: tabs in a column under the card, default page selectable, a tab switches with no command: "+str(shown.get(true)))
 t.check(resync.size()==4 and not resync.has(false),"RESTRAINT PAGES restraint_pick_pages: the first sync after a paged opening, with the same content, keeps the page it landed on, every frame node and the refusals read at opening: "+str(resync))
 t.check(relanded.size()==3 and relanded.values().all(func(r):return r.size()>=4 and not r.has(false)),"RESTRAINT PAGES restraint_pick_pages: after a tab switch, or a content change that takes away the page shown (rebuilt once onto another tab) or the need to page (onto no tab), the build lands on a page with frames and the next sync of the same content keeps that page, every frame node and the refusals: "+str([relanded,landed_at]))
 t.check(exits.size()==3 and exits.all(func(e):return e[1]),"RESTRAINT PICK restraint_pick_pages: a right click on a region tab, the dim layer or the played card exits without a command: "+str(exits))
 t.check(looks.size()==2 and looks.all(func(l):return l[0]),"RESTRAINT PAGES restraint_pick_pages: the tab of the page on show has a fill of its own while the other tabs share one look, and the look moves with a tab switch: "+str(looks))

# A body that pages on touch and fits one screen on the desktop: more than fourteen pieces and links between
# parts, with a strain card in hand. Returns [the card, how many of the extra links the rules took].
static func paged_fixture(t) -> Array:
 var ui=t.ui
 # Eight parts: the eyes (two pieces) and the mouth (one) full, three pieces on each limb part.
 var slots={"eyes":[4,4],"mouth":[4],"upper_arm":[4,4,4],"forearm":[4,4,4],"wrist":[4,4,4],"thigh":[4,4,4],"calf":[4,4,4],"ankle":[4,4,4]}
 var card=await arc_fixture(t,slots)
 var crotch=ui.game._install_special("crotch_rope_low","special_3_a")
 var thigh=ui.game.state.equipment.filter(func(e):return e.slot=="thigh")[0]
 var wrist=ui.game.state.equipment.filter(func(e):return e.slot=="wrist")[0]
 ui.game._install_link(crotch.id,thigh.id,8,"fixture")
 ui.game._install_link(crotch.id,wrist.id,8,"fixture")
 # More links push touch past what both sides hold, so it pages. The crotch rope only reaches
 # the wrist and the thigh, so these join plain pieces of adjacent parts.
 var extra=0
 for pair in [["calf","ankle"],["thigh","calf"],["upper_arm","forearm"],["forearm","wrist"],["ankle","feet"],["neck","upper_arm"]]:
  if extra>=2: break
  var a=ui.game.state.equipment.filter(func(e):return e.slot==pair[0])
  var b=ui.game.state.equipment.filter(func(e):return e.slot==pair[1])
  if a.is_empty() or b.is_empty(): continue
  if not ui.game._install_link(a.back().id,b.back().id,8,"fixture").is_empty(): extra+=1
 return [card,extra]

# A body to look at, on the same seed every time: a thigh piece, a mouth piece and a locked ankle piece, the
# arms free. Returns {loose, whole, locked} ids.
static func look_fixture(t) -> Dictionary:
 var ui=t.ui
 empty_body(t)
 ui.game.state.wall="normal";ui.game.state.wall_distance=0;ui.game.state.energy=5
 var out={"loose":ui.game.add_fixture("thigh",60,100).id,"whole":ui.game.add_fixture("mouth",4,10,false,0,"mouth_band").id,"locked":ui.game.add_fixture("ankle",8,10,true).id}
 ui.render();await t.frames()
 return out

# The picker on the bare-hand source, by the release node of the action tree.
static func look_other_way(t) -> Control:
 t.tap(t.ui.find_child("ActionMenuButton",true,false));t.tap(t.ui._action_tree().node("ManualRelease"));await t.frames(2)
 return t.ui.find_child("RestraintPicker",true,false)

# Looking at what is worn (docs/spec/release-interface.md「主动查看」): one frame per piece, none gray whatever
# its row says, a lock badge on the locked one, and the overview plate in the played card's corner with every
# region's count and severity and the parts that carry nothing; the old detail panel does not exist and nothing is
# submitted. Nearest counterexample: the same body opened by the release node grays the locked piece.
# Boundary: an empty body shows the portrait and the plate alone, saying so.
static func look_frames(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var worn=await look_fixture(t)
 ui.game.add_fixture("upper_arm",4,10);ui.render();await t.frames()
 var before=ui.game.export_snapshot()
 var gray=func(picker) -> Array:
  if picker==null: return ["no picker"]
  return picker.find_children("RestraintFrame_*","",true,false).filter(func(f):return f.get_node("RestraintFrameArt/DurabilityStroke").blocked).map(func(f):return String(f.get_meta("target")))
 var picker=await t.look_body()
 var frames=picker.find_children("RestraintFrame_*","",true,false) if picker!=null else []
 var badges=frames.filter(func(f):return f.get_node_or_null("RestraintFrameArt/RestraintFrameLock")!=null).map(func(f):return String(f.get_meta("target")))
 var refused=Queries.find(ui.view,"manual",{"target":worn.locked})
 var looked=gray.call(picker)
 t.check(frames.size()==4 and not refused.is_empty() and not refused.valid and looked.is_empty() and badges==[String(worn.locked)] and ui.find_child("EquipmentDetails",true,false)==null and ui.find_child("RestraintDetail",true,false)==null and ui.game.export_snapshot()==before,"LOOK look_frames: one frame per piece, none gray, the lock badge on the locked one, no old panel and no command: "+str([frames.size(),looked,badges]))
 var plate=ui.find_child("RestraintPlate",true,false)
 var missing=[]
 for region in ui.view.body_regions:
  var line=plate.find_child("RestraintRegionLine_"+String(region.id),true,false) if plate!=null else null
  var degree="" if region.severity.is_empty() else ui.game.number(region.severity.value)+"/4"
  if line==null or not line.text.contains(region.name) or not line.text.contains(str(region.count)) or (degree!="" and not line.text.contains(degree)): missing.append(region.id)
 var free=plate.find_child("RestraintPlateFree",true,false) if plate!=null else null
 var bare=ui.view.body_groups.filter(func(body):return body.targets.is_empty()).map(func(body):return String(body.name))
 var said=Array(String(free.text).trim_prefix("自由：").split("、")) if free!=null else []
 t.check(missing.is_empty() and ui.view.body_regions.any(func(r):return not r.severity.is_empty() and r.severity.value==0.5) and bare.size()==ui.view.body_groups.size()-4 and said==bare and plate.find_child("RestraintPlateEmpty",true,false)==null,"LOOK look_frames: the overview plate says each region's count and severity and names every part that carries nothing: "+str([missing,said]))
 await keys.tap(t,KEY_ESCAPE)
 var other=await look_other_way(t)
 var hand=gray.call(other)
 await keys.tap(t,KEY_ESCAPE)
 t.check(String(worn.locked) in hand and ui.find_child("RestraintPlate",true,false)==null and ui.game.export_snapshot()==before,"LOOK look_frames: the release node's picker on the same body grays the locked piece and has no overview plate: "+str(hand))
 empty_body(t);ui.render();await t.frames()
 before=ui.game.export_snapshot()
 picker=await t.look_body()
 plate=ui.find_child("RestraintPlate",true,false)
 var empty=plate.find_child("RestraintPlateEmpty",true,false) if plate!=null else null
 t.check(picker!=null and picker.has_node("RestraintPortrait") and picker.find_children("RestraintFrame_*","",true,false).is_empty() and empty!=null and empty.text=="身上没有拘束具" and plate.find_child("RestraintPlateFree",true,false)==null and ui.game.export_snapshot()==before,"LOOK look_frames: an empty body shows the portrait and the plate alone, saying nothing is worn")
 await keys.tap(t,KEY_ESCAPE)

# A frame of the look-only picker is read, not used: a click pins one detail card with the piece's lock,
# durability, tightness, layer, parts and description, and a release key that a refused row leaves gray over its reason; a
# click on another frame changes the card and a second click on the same one takes it away. None of it, nor a
# press on the gray key, submits anything. A covered piece, a link and a piece a card marked have a line of their own each, and
# no other piece has it. A double click or tap on the fireball key only opens the fireball's frames, though its second press
# lands on one of them; a press of its own there then casts.
static func look_detail(t) -> void:
 var ui=t.ui
 var worn=await look_fixture(t)
 var before=ui.game.export_snapshot()
 var cards=func():return ui.find_children("RestraintDetail","",true,false).filter(func(n):return not n.is_queued_for_deletion())
 var card=await t.inspect_body("",worn.locked)
 var piece: Dictionary=ui._body_at("ankle").targets[worn.locked]
 var row=Queries.find(ui.view,"manual",{"target":worn.locked})
 var text=t.visible_text(card)
 var wanted=[piece.name,piece.layer_label,piece.material_name,"已上锁","耐久 8 / 10","紧度 %d档" % int(piece.tier),piece.description,row.reason]
 var absent=wanted.filter(func(w):return w=="" or not text.contains(w))
 var lock=card.find_child("EquipmentLock_"+String(worn.locked),true,false) if card!=null else null
 var key=card.find_child("RestraintRelease",true,false) if card!=null else null
 if key!=null: await t.click_control(key)
 t.check(cards.call().size()==1 and absent.is_empty() and lock!=null and lock.locked and not row.valid and key!=null and key.disabled and ui.game.export_snapshot()==before,"LOOK look_detail: the locked piece pins one card with its facts and a gray release key over the row's reason, and nothing is submitted: missing="+str(absent)+" text="+text)
 var picker=ui.find_child("RestraintPicker",true,false)
 var swapped=[]
 if picker!=null and card!=null:
  for id in [worn.loose,worn.whole]:
   var frame=t.restraint_frame("",id)
   if frame==null or card.get_global_rect().has_point(frame.get_global_rect().get_center()): continue
   await t.click_control(frame)
   swapped=[cards.call().size()==1,picker.pinned==String(id),t.visible_text(ui.find_child("RestraintDetail",true,false)).contains(ui.game._equipment(id).name)]
   await t.click_control(frame)
   swapped.append_array([cards.call().is_empty(),picker.pinned=="",t.looking()])
   break
 t.check(swapped==[true,true,true,true,true,true] and ui.game.export_snapshot()==before,"LOOK look_detail: another frame changes the one card, and a second click on the same frame takes it away, with no command: "+str(swapped))
 if t.looking(): await Pointer.press(t,ui.find_child("RestraintClose",true,false))
 empty_body(t)
 var under=ui.game.add_fixture("wrist",5,10,false,0);var worn_over=ui.game.add_fixture("wrist",6,10,false,1)
 var marked=ui.game.add_fixture("calf",5,10);var plain=ui.game.add_fixture("thigh",4,10)
 var rope=ui.game._install_link(ui.game._install_special("crotch_rope_low","special_3_a").id,plain.id,8,"fixture")
 ui.game.Cards.add_vulnerable(ui.game,marked.id,2)
 ui.render();await t.frames()
 before=ui.game.export_snapshot()
 var lines={}
 for id in [worn_over.id,under.id,marked.id,plain.id,rope.get("id","no link")]:
  card=await t.inspect_body("",id)
  lines[id]=[]
  for row_name in ["Covers","Shared","Status"]:
   var line=card.find_child("RestraintDetail"+row_name,true,false) if card!=null else null
   lines[id].append(line.text if line!=null else "")
 var told={worn_over.id:["","",""],under.id:["外层覆盖："+ui.game._equipment_name(worn_over),"",""],marked.id:["","","脆弱2层"],plain.id:["","",""],rope.get("id","no link"):["","共享耐久",""]}
 t.check(lines==told and ui.game.export_snapshot()==before,"LOOK look_detail: the cover, the shared durability and the card mark each stand on the card of the one piece they are about: "+str(lines)+" want="+str(told))
 if t.looking(): await Pointer.press(t,ui.find_child("RestraintClose",true,false))
 var twice={}
 for finger in [false,true]:
  var spot=await look_fire_key(t,finger)
  if not spot.has("point"):
   twice[finger]=spot;continue
  var out=[ui.game.export_snapshot()==spot.before]
  await second_press(t,spot.point,finger)
  out.append(ui.game.export_snapshot()==spot.before and arc_alive(t,spot.picker))
  await look_press(t,spot.point,finger)
  out.append(ui.game.state.version==int(spot.before.version)+1 and not ui.show_body)
  twice[finger]=out
 t.check(twice.values().all(func(r):return r is Array and r==[true,true,true]),"LOOK look_detail: a double click or tap on the fireball key opens the fireball's frames and chooses none of them, and a press of its own there then casts once (by touch: no command on opening, none on the second press, one on its own press): "+str(twice))

# One whole press at `point`, by mouse or finger.
static func look_press(t, point: Vector2, finger: bool) -> void:
 if finger:
  await preload("res://tests/touch_ui_cases.gd").tap_at(t,point)
 else:
  await t.move_mouse(point)
  await t.mouse_button(point,MOUSE_BUTTON_LEFT,true);await t.mouse_button(point,MOUSE_BUTTON_LEFT,false)
 await t.frames()

# The second press of a double click (or double tap) at `point`, with its release.
static func second_press(t, point: Vector2, finger: bool) -> void:
 for down in [true,false]:
  var event: InputEvent
  if finger:
   event=InputEventScreenTouch.new();event.double_tap=down
  else:
   event=InputEventMouseButton.new();event.global_position=point;event.button_index=MOUSE_BUTTON_LEFT
   event.double_click=down;event.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
  event.position=point;event.pressed=down
  t.root.push_input(event,true)
  await t.frames()

# A body the fireball can be turned on: the power that allows it played by a real click with nothing worn, then one
# piece per durability, `ropes` adding a crotch rope tied to a thigh and a wrist piece, and a cast that cannot fail.
static func flame_fixture(t, pieces: Dictionary, ropes: bool) -> void:
 var ui=t.ui
 empty_body(t)
 ui.game.state.wall="normal";ui.game.state.wall_distance=0;ui.game.state.energy=5
 var power=preload("res://tests/curse_cases.gd").give(ui.game,"flame_flourish")
 ui.card_faces[power.uid]=false
 ui.render();await t.frames()
 await preload("res://tests/curse_ui_cases.gd").click_card(t,power.uid);await arc_settle(t)
 for slot in pieces:
  for durability in pieces[slot]: ui.game.add_fixture(slot,float(durability),10)
 if ropes:
  var crotch=ui.game._install_special("crotch_rope_low","special_3_a")
  for slot in ["thigh","wrist"]: ui.game._install_link(crotch.id,ui.game.state.equipment.filter(func(e):return e.slot==slot)[0].id,8,"fixture")
 ui.game.state.energy=5;ui.game.state.sure_cast=true
 ui.render();await t.frames()

# Presses the fireball key of pinned detail cards, body after body, until the picker it opens has a selectable frame
# of a single piece right under the press. Returns {point, before: the snapshot from before the press, picker}, that
# picker left open; {tried: what was pressed} when no body here leads to one. A card stands right over or under its frame, so
# its key meets another frame where a side holds many: the roped body, eight or more a side, comes first.
static func look_fire_key(t, finger: bool) -> Dictionary:
 var ui=t.ui
 var tried=[]
 for body in [[DETAIL_BODIES.wide.merged({"neck":[5]}),true],[{"eyes":[7],"mouth":[6],"upper_arm":[8,6],"forearm":[5],"wrist":[8],"palm":[5],"thigh":[9,5],"calf":[6,6],"ankle":[6],"foot":[7],"neck":[5]},false],[DETAIL_BODIES.wide,false]]:
  await flame_fixture(t,body[0],body[1])
  var picker=await t.look_body()
  if picker==null: break
  await motion_rest(t,picker)
  for id in picker._layout.frames.keys():
   picker=await t.look_body()
   var card=await t.inspect_body("",String(picker._frames[id].get_meta("target")))
   var key=card.find_child("RestraintFireball",true,false) if card!=null else null
   if key==null or key.disabled: tried.append([id,"no key"]);continue
   var point: Vector2=key.get_global_rect().get_center()
   var before=ui.game.export_snapshot()
   await look_press(t,point,finger)
   var fire=await arc_settle(t)
   var source=String(ui._restraint_source().get("action_type",""))
   if fire!=null and fire!=picker and source=="fireball" and fire._frames.keys().any(func(other):return String(fire._frames[other].get_meta("frame_kind",""))=="open" and not fire._layout.stacks.has(other) and fire._frames[other].get_global_rect().has_point(point)): return {"point":point,"before":before,"picker":fire}
   tried.append([id,source])
   await flame_fixture(t,body[0],body[1])
  if t.looking(): await Pointer.press(t,ui.find_child("RestraintClose",true,false))
 return {"tried":tried}

# A release from the detail card is the release of the orb: on the same seed both leave the same run, one
# version on, the row's own cost paid and the layer closed; the key says the cost and what the row leaves. Both
# a piece that comes off whole (free arms) and one that is only loosened (a piece on the upper arm). Nearest counterexample: on the release node's picker
# a click on the frame itself submits and no detail card ever shows.
static func look_release(t) -> void:
 var ui=t.ui
 for piece in ["loose","whole"]:
  var ends=[];var notes=[]
  for way in ["look","orb"]:
   var worn=await look_fixture(t)
   if piece=="loose": ui.game.add_fixture("upper_arm",4,10);ui.render();await t.frames()
   var row=Queries.find(ui.view,"manual",{"target":worn[piece]})
   var before=ui.game.export_snapshot()
   var pressed: Control=null
   if way=="look":
    var card=await t.inspect_body("",worn[piece])
    pressed=card.find_child("RestraintRelease",true,false) if card!=null else null
    var left="整件取下" if piece=="whole" else String(row.release_preview.headline)
    notes.append(pressed!=null and not pressed.disabled and left!="" and pressed.text.contains(str(row.cost)+"能量") and pressed.text.contains(left) and (float(row.payload.after)==0.0)==(piece=="whole"))
   else:
    await look_other_way(t)
    pressed=t.restraint_frame("",worn[piece])
    notes.append(pressed!=null and String(pressed.get_meta("frame_kind",""))=="open")
   var still=ui.game.export_snapshot()==before
   if pressed!=null: await t.click_control(pressed);await t.frames(2)
   var after=ui.game.export_snapshot()
   notes.append(still and after.version==before.version+1 and after.energy==before.energy-row.cost and not ui.show_body and ui.find_child("RestraintPicker",true,false)==null and ui.find_child("RestraintDetail",true,false)==null)
   ends.append(after)
  t.check(ends[0]==ends[1] and not false in notes,"LOOK look_release: releasing the "+piece+" piece from its detail card submits its row once and leaves the run the orb's release leaves: "+str(notes))

# The card follows its piece: a tighter or looser piece changes the numbers on the card in the same frame, on a
# section refresh and on a full render alike, the card staying pinned; a piece that is gone takes its card with it and
# leaves the picker open. None of it is a command.
static func look_follow(t) -> void:
 var ui=t.ui
 var worn=await look_fixture(t)
 await t.inspect_body("",worn.loose)
 var tier=int(ui._body_at("thigh").targets[worn.loose].tier)
 var seen=[]
 for way in ["section","render"]:
  ui.game._equipment(worn.loose).durability=20.0 if way=="section" else 90.0
  if way=="section": ui.present(["body_details"],ui.game.get_view())
  else: ui.render()
  var now=int(ui._body_at("thigh").targets[worn.loose].tier)
  var card=ui.find_child("RestraintDetail",true,false)
  seen.append([t.looking(),now!=tier,t.visible_text(card).contains("耐久 %s / 100" % ui.game.number(ui.game._equipment(worn.loose).durability)),t.visible_text(card).contains("紧度 %d档" % now)])
  tier=now
 t.check(seen.all(func(r):return not false in r),"LOOK look_follow: the pinned card shows the piece's new durability and tightness in the same frame: "+str(seen))
 var picker=ui.find_child("RestraintPicker",true,false)
 ui.game.state.equipment=ui.game.state.equipment.filter(func(e):return e.id!=worn.loose)
 var before=ui.game.export_snapshot()
 ui.present(["body_details"],ui.game.get_view());await t.frames()
 t.check(t.looking() and arc_alive(t,picker) and ui.find_child("RestraintDetail",true,false)==null and ui.restraint_pinned=="" and t.restraint_frame("",worn.loose)==null and t.restraint_frame("",worn.locked)!=null and ui.game.export_snapshot()==before,"LOOK look_follow: a piece that is gone takes its card away and leaves the picker open on the rest")
 if t.looking(): await Pointer.press(t,ui.find_child("RestraintClose",true,false))

# Every page with a body entry can look, whether or not it lets a bare hand act: on the map the same body shows
# its frames and cards with no release key, no reason and no notice. Nearest counterexample: the rest room has the
# rows, so its cards carry the key, and its plate says what works there. The same holds for the moments an action page lets
# nothing be released (a climax, an unfinished card chain, a choice of cards to keep, the hogtie recovery): no key and no reason
# on any card. Nearest counterexample: at an ordinary moment the same piece has its key, and a piece no bare hand takes off says so.
static func look_view_pages(t) -> void:
 var ui=t.ui
 var faults=[]
 for phase in ["map","rest"]:
  var worn=await look_fixture(t)
  ui.game.state.phase=phase
  if phase=="rest": ui.game.state.rest_left=3
  ui.render();await t.frames()
  var rows=Queries.facts(ui.view,"manual")
  if rows.is_empty()!=(phase=="map"): faults.append(phase+": rows "+str(rows.size()))
  var before=ui.game.export_snapshot()
  for id in worn.values():
   var card=await t.inspect_body("",id)
   var key=card.find_child("RestraintRelease",true,false) if card!=null else null
   if card==null or not t.visible_text(card).contains(ui.game._equipment(id).name): faults.append(phase+": no card for "+String(id))
   elif (key!=null)!=(phase=="rest"): faults.append(phase+": release key "+str(key!=null))
   elif phase=="map" and card.find_child("RestraintDetailRoute",true,false)!=null: faults.append("map: a reason with nothing to refuse")
  var note=ui.find_child("RestraintPlateNote",true,false)
  if (note!=null)!=(phase=="rest"): faults.append(phase+": note "+str(note!=null))
  if ui.notice!="" or ui.game.export_snapshot()!=before: faults.append(phase+": notice or command: "+ui.notice)
  if t.looking(): await Pointer.press(t,ui.find_child("RestraintClose",true,false))
  if ui.find_child("RestraintPicker",true,false)!=null: faults.append(phase+": not closed")
 t.check(faults.is_empty(),"LOOK look_view_pages: the map shows frames and cards without a release key, the rest room with one: "+str(faults))
 faults=[]
 var Cards=preload("res://tests/curse_cases.gd")
 for moment in ["ordinary","climax","chain","keep","recovery"]:
  empty_body(t)
  ui.game.state.wall="normal";ui.game.state.wall_distance=0;ui.game.state.energy=5
  if moment=="climax": ui.game.state.overloaded=true;ui.game.state.energy=0
  elif moment=="chain":
   ui.game.state.pressure=50;ui.game.state.sure_cast=true
   var spell=Cards.give(ui.game,"forced_climax");ui.render();await t.frames()
   await preload("res://tests/curse_ui_cases.gd").click_card(t,spell.uid);await arc_settle(t)
  elif moment=="keep": Cards.give(ui.game,"strain");ui.game.Cards.request_retain(ui.game,1)
  elif moment=="recovery": ui.game.state.phase="prepare";ui.game.state.prepare_left=0;ui.game.add_fixture("wrist",8,10,false,0,"zip_hogtie")
  var loose=ui.game.add_fixture("thigh",60,100).id;var fixed=ui.game._install_special("crotch_rope_low","special_3_a").id
  ui.render();await t.frames()
  var now={"climax":bool(ui.view.pressure.overloaded),"chain":not ui.view.card_chain.is_empty(),"keep":bool(ui.view.pending_retain),"recovery":bool(ui.view.hogtie_recovery)}
  if now.keys().filter(func(k):return now[k])!=([] if moment=="ordinary" else [moment]) or Queries.facts(ui.view,"manual").is_empty()!=(moment!="ordinary"): faults.append(moment+": fixture "+str(now))
  var before=ui.game.export_snapshot()
  for id in [loose,fixed]:
   var card=await t.inspect_body("",id)
   if card==null: faults.append(moment+": no card for "+String(id));continue
   var key=card.find_child("RestraintRelease",true,false);var route=card.find_child("RestraintDetailRoute",true,false)
   if (key!=null)!=(moment=="ordinary" and id==loose): faults.append(moment+": release key "+str(key!=null)+" on "+String(id))
   if (route.text if route!=null else "")!=("这件拘束具需用其他方式解除。" if moment=="ordinary" and id==fixed else ""): faults.append(moment+": reason on "+String(id)+": "+(route.text if route!=null else "none"))
  if ui.game.export_snapshot()!=before: faults.append(moment+": a command")
  if t.looking(): await Pointer.press(t,ui.find_child("RestraintClose",true,false))
  if ui.find_child("RestraintPicker",true,false)!=null: faults.append(moment+": not closed")
 ui.restart(42);await t.frames()
 t.check(faults.is_empty(),"LOOK look_view_pages: while nothing can be released a card has neither a release key nor a reason of its own, and at an ordinary moment only the piece no bare hand takes off says so: "+str(faults))

# More pieces than one screen holds: the region lines of the overview plate are the page tabs, and the walk turns
# the page at its ends, so one lap meets every frame exactly once, stacked ones included, and the walk back meets them in
# reverse. Opening sees only the new-restraint hint of the page on show; turning sees the next one's. Boundary: the same
# body on the desktop fits one screen, so the lines stay plain and every hint is seen at once.
static func look_pages(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var old_size=t.root.size
 var seen={}
 for coarse in [false,true]:
  await arc_viewport(t,coarse)
  await paged_fixture(t)
  ui.render();await t.frames()
  var hinted=ui.view.body_regions.filter(func(r):return not r.targets.is_empty()).map(func(r):return String(r.id))
  ui.expanded_body_regions.assign(hinted);ui.render();await t.frames()
  var before=ui.game.export_snapshot()
  var picker=await t.look_body()
  if picker==null: seen[coarse]=["no picker"];continue
  await motion_rest(t,picker)
  var all=picker._data.frames.map(func(f):return String(f.id))
  var tabs=picker.find_children("RestraintRegion_*","Button",true,false).map(func(b):return String(b.name).trim_prefix("RestraintRegion_"))
  var plate=ui.find_child("RestraintPlate",true,false)
  var out={"pieces":all.size(),"tabs":tabs==Array(picker.pages()) and tabs.size()+plate.find_children("RestraintRegionLine_*","",true,false).size()==4 and picker.find_children("RestraintRegion_*","Button",true,false).all(func(b):return plate.is_ancestor_of(b) and b.size.y>=ui.battle_regions.hit),"paged":picker.pages().size()>1}
  out.hints=ui.expanded_body_regions.duplicate()==hinted.filter(func(id):return out.paged and id!=picker.page)
  var walk=[]
  var turned=[String(picker.page)]
  for i in all.size()+1:
   await keys.tap(t,KEY_RIGHT)
   walk.append(String(picker.focus_id))
   if String(picker.page)!=turned.back(): turned.append(String(picker.page))
  var lap=walk.slice(0,all.size());var sorted=lap.duplicate();sorted.sort();all.sort()
  out.lap=sorted==all and walk.back()==lap[0]
  out.turned=turned.size()==(picker.pages().size()+1 if out.paged else 1)
  out.seen=ui.expanded_body_regions.is_empty()
  # The last step stands on the first frame again: one step back is the last one of the lap.
  await keys.tap(t,KEY_LEFT)
  out.back=String(picker.focus_id)==lap.back()
  out.still=arc_alive(t,picker) and ui.game.export_snapshot()==before
  if not false in out.values() and tabs.size()>1:
   var other=picker.find_child("RestraintRegion_"+tabs.filter(func(id):return id!=picker.page)[0],true,false)
   var want=String(other.name).trim_prefix("RestraintRegion_")
   # The walk may have ended on a stacked piece, whose open overlay takes the first press beside it.
   await t.click_control(ui.find_child("RestraintPlateTitle",true,false))
   await t.click_control(other)
   out.tab=picker.page==want and region_tab_look(ui.find_child("RestraintRegions",true,false),want)[0]
   var id=String(picker._layout.frames.keys()[0])
   await t.click_control(picker._frames[id])
   ui.render(ui.view);await t.frames()
   var again=ui.find_child("RestraintPicker",true,false)
   out.render=again!=null and again!=picker and again.page==want and again.pinned==id and again.find_child("RestraintDetail",true,false)!=null
  seen[coarse]=out
  if t.looking(): await Pointer.press(t,ui.layout.body.get_node("Canvas/BodyPlus"))
 ui.density_override=0.0
 t.root.size=old_size;await t.frames(8)
 ui.render();await t.frames()
 t.check(seen.values().all(func(o):return o is Dictionary and o.pieces>14 and not false in [o.tabs,o.hints,o.lap,o.turned,o.seen,o.back,o.still]) and not seen[false].paged and seen[true].paged and seen[true].get("tab",false) and seen[true].get("render",false),"LOOK look_pages: past one screen the plate's lines are the tabs, the arrows turn the page at its ends and one lap meets every piece once; a full render keeps the page and the card: "+str(seen))

# Nothing on the plate or on a detail card is cut, in the three languages, on both grains, for both characters:
# every text line fits its own width and height, every key holds its words, and plate and card stand on the canvas
# clear of each other. On a body that pages on both grains each tab holds its whole caption on one line, and the plate keeps the width
# the layout gives it.
static func look_words(t) -> void:
 var ui=t.ui
 var old_size=t.root.size;var saved=ui.selected_character;var faults=[]
 for character in ["original","witch"]:
  ui.selected_character=character
  for coarse in [false,true]:
   await arc_viewport(t,coarse)
   for locale in ["zh_CN","en_US","ja_JP"]:
    ui.localization.set_locale(locale)
    var worn=await look_fixture(t)
    var at="%s/%s/%s " % [character,"coarse" if coarse else "desktop",locale]
    for id in worn.values():
     var card=await t.inspect_body("",id)
     var plate=ui.find_child("RestraintPlate",true,false)
     if card==null or plate==null: faults.append(at+"no card");continue
     var canvas: Rect2=ui.layout.get_global_rect()
     if not canvas.encloses(card.get_global_rect()) or not canvas.encloses(plate.get_global_rect()) or card.get_global_rect().intersects(plate.get_global_rect()): faults.append(at+"place "+str([card.get_global_rect(),plate.get_global_rect()]))
     for box in [card,plate]:
      for label in box.find_children("*","Label",true,false):
       var need=label.get_minimum_size()
       if need.x>label.size.x+0.5 or need.y>label.size.y+0.5 or label.text_overrun_behavior!=TextServer.OVERRUN_NO_TRIMMING: faults.append(at+String(label.name)+" "+str([need,label.size]))
      for button in box.find_children("*","Button",true,false):
       var font: Font=button.get_theme_font("font")
       var words=font.get_multiline_string_size(button.text,HORIZONTAL_ALIGNMENT_LEFT,-1,button.get_theme_font_size("font_size"))
       if words.x>button.size.x+0.5 or words.y>button.size.y+0.5 or button.size.y<ui.battle_regions.hit: faults.append(at+String(button.name)+" "+str([words,button.size]))
      for child in box.find_children("*","Control",true,false):
       if child.is_visible_in_tree() and not child.get_parent() is ScrollContainer and not box.find_children("*","ScrollContainer",true,false).any(func(s):return s.is_ancestor_of(child)) and not box.get_global_rect().grow(0.5).encloses(child.get_global_rect()): faults.append(at+String(child.name)+" outside")
    if t.looking(): await Pointer.press(t,ui.find_child("RestraintClose",true,false))
 ui.selected_character=saved
 var paged=[]
 for coarse in [false,true]:
  await arc_viewport(t,coarse)
  for locale in ["zh_CN","en_US","ja_JP"]:
   ui.localization.set_locale(locale)
   var picker=await paged_look(t)
   var plate=ui.find_child("RestraintPlate",true,false)
   var at="%s/%s " % ["coarse" if coarse else "desktop",locale]
   if picker==null or plate==null or picker.pages().size()<2: paged.append(at+"fixture: one page");continue
   var given: float=preload("res://ui/battle/callout_layout.gd").plate_rect(picker._tokens,picker.pages().size()).size.x
   if plate.size.x>given+0.5: paged.append(at+"plate %.1f wide, given %.1f" % [plate.size.x,given])
   for tab in picker.find_children("RestraintRegion_*","Button",true,false):
    var wide=tab.get_theme_font("font").get_string_size(tab.text,HORIZONTAL_ALIGNMENT_LEFT,-1,tab.get_theme_font_size("font_size")).x
    var room=tab.size.x-tab.get_theme_stylebox("normal").get_minimum_size().x
    var box=Vector2(tab.get_global_rect().position.x,tab.get_global_rect().end.x)
    if tab.text=="" or tab.text.contains("\n") or wide>room+0.5 or box.x<plate.get_global_rect().position.x or box.y>plate.get_global_rect().end.x+0.5: paged.append(at+"tab \"%s\" %.1f wide, room %.1f" % [tab.text,wide,room])
   if t.looking(): await Pointer.press(t,ui.find_child("RestraintClose",true,false))
 ui.localization.set_locale("zh_CN")
 ui.density_override=0.0
 t.root.size=old_size;await t.frames(8)
 ui.restart(42);await t.frames()
 t.check(faults.is_empty(),"LOOK look_words: no word of the plate or a detail card is cut in any language, grain or character: "+str(faults.slice(0,6)))
 t.check(paged.is_empty(),"LOOK look_words: on a paged body the plate keeps the width the layout gives it and every tab holds its whole caption, in any language and grain: "+str(paged))

# Looks at a body past one screen on both grains: the paged fixture with the rest of the parts worn and more ropes
# between its pieces. Returns the picker.
static func paged_look(t) -> Control:
 var ui=t.ui
 await paged_fixture(t)
 for slot in ["neck","palm","foot"]: ui.game.add_fixture(slot,5,10)
 ui.game._install_special("nipple_clamp_low","special_1_a")
 var worn=ui.game.state.equipment.map(func(e):return e.id)
 for a in worn:
  for b in worn:
   if a<b and ui.game.state.links.size()<9: ui.game._install_link(a,b,8,"fixture")
 ui.render();await t.frames()
 return await t.look_body()

# The page on show told apart at a glance: its tab's normal style has a fill of its own and the
# other tabs share one look. Returns [told apart, fill by page].
static func region_tab_look(tabs: Control, page: String) -> Array:
 if tabs==null: return [false,"no tabs"]
 var fills={}
 # The overview plate of a look keeps its plain lines in the same column.
 for tab in tabs.find_children("RestraintRegion_*","Button",false,false):
  var style=tab.get_theme_stylebox("normal")
  fills[String(tab.name).trim_prefix("RestraintRegion_")]=style.bg_color if style is StyleBoxFlat else null
 var mine=fills.get(page)
 var others=fills.keys().filter(func(k):return k!=page).map(func(k):return fills[k])
 return [mine!=null and not others.is_empty() and others.all(func(c):return c!=null and c!=mine and c==others[0]),fills]

# Durability stroke path: along the rounded frame (corner radius) from the bottom middle,
# clockwise (left first), for ratio of the rounded perimeter, coloured low -> mid -> high along the
# line; a maximum of zero draws nothing. The picker tokens are registered (edge, back frame, "+n" tag
# background, the four tier colours with their source values) and the unread stack token is gone.
static func restraint_durability_stroke(t) -> void:
 var Stroke=preload("res://ui/battle/durability_stroke.gd")
 var Palette=preload("res://ui/visual_theme.gd")
 var rect=Rect2(0,0,200,50)
 var full=Stroke.path(rect,1.0,12.0)
 var perimeter=Stroke.perimeter(rect,12.0)
 t.check(full.points[0]==Vector2(100,50) and full.points[1].x<100 and is_equal_approx(full.params[0],0.0) and is_equal_approx(full.params[full.params.size()-1],1.0) and perimeter<500.0 and perimeter>500.0-8.0*12.0,"DURABILITY STROKE restraint_durability_stroke: full: starts bottom middle, runs clockwise (left first) round the rounded corners, ends at 1: perimeter=%s" % str(perimeter))
 t.check(Stroke.color_at(0.0)==Palette.color(&"restraint_pick.durability_low") and Stroke.color_at(1.0)==Palette.color(&"restraint_pick.durability_high") and Stroke.color_at(0.5)==Palette.color(&"restraint_pick.durability_mid"),"DURABILITY STROKE restraint_durability_stroke: colours: low at 0, mid at 0.5, high at 1")
 t.check(Stroke.color_at(0.25).is_equal_approx(Palette.color(&"restraint_pick.durability_low").lerp(Palette.color(&"restraint_pick.durability_mid"),0.5)),"DURABILITY STROKE restraint_durability_stroke: quarter: halfway between low and mid")
 for ratio in [0.5,0.25]:
  var part=Stroke.path(rect,ratio,12.0)
  var length=0.0
  for i in range(1,part.points.size()): length+=part.points[i].distance_to(part.points[i-1])
  t.check(is_equal_approx(length,perimeter*ratio) and is_equal_approx(part.params[part.params.size()-1],ratio),"DURABILITY STROKE restraint_durability_stroke: partial length equals ratio of the rounded perimeter: %s" % str(ratio))
 t.check(Stroke.path(rect,0.0,12.0).points.is_empty() and Stroke.ratio_of(5,0)<0.0,"DURABILITY STROKE restraint_durability_stroke: nearest counterexample: no maximum draws no stroke")
 var d=Palette.DEFAULT_PALETTE
 var tokens_ok=Palette.TOKENS.has(&"restraint_pick.frame") and d[&"restraint_pick.durability_low"]==d[&"state.danger"] and d[&"restraint_pick.durability_mid"]==d[&"accent.primary"] and d[&"restraint_pick.durability_high"]==d[&"screen.success"] and not Palette.TOKENS.has(&"restraint_pick.ring") and not Palette.TOKENS.has(&"restraint_pick.leader")
 var fresh=[&"restraint_pick.edge",&"restraint_pick.back",&"restraint_pick.count_bg",&"restraint_pick.tier_3",&"restraint_pick.tier_2",&"restraint_pick.tier_1",&"restraint_pick.tier_0"]
 tokens_ok=tokens_ok and fresh.all(func(k):return Palette.TOKENS.has(k) and d.has(k)) and not Palette.TOKENS.has(&"restraint_pick.stack") and d.get(&"restraint_pick.tier_3")==d[&"state.danger"] and d.get(&"restraint_pick.tier_2")==d[&"accent.primary"] and d.get(&"restraint_pick.tier_1")==d[&"screen.success"] and d.get(&"restraint_pick.tier_0")==d[&"text.muted"]
 t.check(tokens_ok,"DURABILITY STROKE restraint_durability_stroke: tokens: three stroke tokens and seven picker tokens registered with their source values; no ring, leader or stack token")

# Sets the viewport and grain: coarse uses the 2400x1080 grain of the paging checks; `size` (when
# given) replaces the viewport size, for pixel checks that need a window the screen can hold (a
# viewport wider than the screen is shown cropped, so window pixels no longer match canvas points).
static func arc_viewport(t, coarse: bool, size: Vector2i=Vector2i()) -> void:
 var ui=t.ui
 # Desktop is pinned too (not the automatic density, which the window may leave coarse).
 var Metrics=preload("res://ui/battle/battle_metrics.gd")
 ui.density_override=Metrics.dp_per_logical(1080,405) if coarse else Metrics.dp_per_logical(1080,0.0)
 t.root.size=size if size!=Vector2i() else (Vector2i(2400,1080) if coarse else Vector2i(1920,1080))
 ui.get_viewport().size_changed.emit();await t.frames(8)

# Fifteen pieces, over the 14 frames shown one per piece: every part folds, showing its first piece
# with the rest stacked behind it (wrist, ankle and thigh two each, calf five).
const ARC_FOLDED={"wrist":[2,9,9],"ankle":[2,5,5],"thigh":[1,2,3],"calf":[1,1,1,1,1,1]}

# Pieces per slot with the given durabilities (out of 10, layer 0 unless layers names one), a
# `type` card (strain unless named) in hand; returns the card. A piece the game refuses (a slot its
# default template does not reach, a full slot or position) would leave the body without it while
# every check still reads the body as given: red, naming each refused piece as slot #index.
static func arc_fixture(t, pieces: Dictionary, layers: Dictionary={}, energy: int=5, type: String="strain") -> Dictionary:
 var ui=t.ui
 empty_body(t)
 ui.game.state.wall="normal";ui.game.state.wall_distance=0;ui.game.state.energy=energy
 var refused=[]
 for slot in pieces:
  var list: Array=pieces[slot]
  for i in list.size():
   if ui.game.add_fixture(slot,float(list[i]),10,false,int(layers[slot][i]) if layers.has(slot) else 0).is_empty(): refused.append("%s #%d" % [slot,i])
 if not refused.is_empty(): t.check(false,"ARC FIXTURE arc_fixture: every piece of the fixture is installed; refused (slot #index): "+str(refused))
 var card=preload("res://tests/curse_cases.gd").give(ui.game,type)
 ui.card_faces[card.uid]=false;ui.selected_slot="eyes"
 ui.render();await t.frames()
 return card

static func arc_open(t, card: Dictionary):
 await preload("res://tests/curse_ui_cases.gd").click_card(t,card.uid)
 return await arc_settle(t)

# Waits for the picker a click opened this frame to be ready for pointing: one frame, then the
# played card's input takeover (bounded), then the picker's motion at rest.
static func arc_settle(t):
 await t.frames()
 var started=Time.get_ticks_msec()
 while t.ui._takeover_locked() and Time.get_ticks_msec()-started<2000: await t.frames()
 var picker=t.ui.find_child("RestraintPicker",true,false)
 await motion_rest(t,picker)
 return picker

static func arc_close(t) -> void:
 for i in 3:
  if t.ui.find_child("RestraintPicker",true,false)!=null: await preload("res://tests/keyboard_ui_cases.gd").tap(t,KEY_ESCAPE)

# `picker` is still the live picker: not freed, and the one the layout holds.
static func arc_alive(t, picker) -> bool:
 return is_instance_valid(picker) and t.ui.find_child("RestraintPicker",true,false)==picker

# Pieces each in its own frame, or stacked: entry counts frames plus stacked pieces.
static func arc_shown(picker) -> int:
 var n=picker.find_children("RestraintFrame_*","",true,false).size()
 for id in picker._layout.stacks: n+=picker._layout.stacks[id].size()
 return n

# Folded parts no strain clears (no glow lies over a back frame): with energy every shown frame is
# open, without energy every one is gray; each part shows its first piece with the rest stacked
# behind it.
const ARC_GRAY={"wrist":[9,9,9],"ankle":[9,9,9],"thigh":[9,9,9],"calf":[9,9,9,9,9,9]}
# The gray set of gray frames, defined once in the default table (no character overrides it): front
# fill, edge (the leaders take it too) and a stack's back fill.
const GRAY_TOKENS=[&"restraint_pick.blocked_frame",&"restraint_pick.blocked_edge",&"restraint_pick.blocked_back"]
# A neutral gray's channels differ by at most NEUTRAL_SPREAD; window pixels add the 8-bit rounding
# of the capture and of each blend (PIXEL_TOL per channel).
const NEUTRAL_SPREAD=8.0/255.0
const PIXEL_TOL=3.0/255.0

# Off-gray residue of window pixel `p` over `under` (the same pixel without the drawing): a colour
# drawn at coverage c gives p = c*colour + (1-c)*under, so the channel differences of p are c times
# the colour's plus (1-c) times the under pixel's. The residue is the largest channel difference of
# p left after taking away the best k (0..1) times the under pixel's: for a gray colour at most its
# own channel spread (plus rounding), whatever the coverage.
static func off_gray(p: Color, under: Color) -> float:
 var cp=Vector3(p.r-p.g,p.g-p.b,p.r-p.b);var cu=Vector3(under.r-under.g,under.g-under.b,under.r-under.b)
 var k=clampf(cp.dot(cu)/cu.length_squared(),0.0,1.0) if cu.length_squared()>0.0 else 0.0
 var r=cp-cu*k
 return maxf(absf(r.x),maxf(absf(r.y),absf(r.z)))

static func near_colour(a: Color, b: Color) -> bool:
 return absf(a.r-b.r)<=PIXEL_TOL and absf(a.g-b.g)<=PIXEL_TOL and absf(a.b-b.b)<=PIXEL_TOL

# The commonest colour of `pixels` (a frame's flat fill).
static func commonest(pixels: Array) -> Color:
 var count={};var best=Color();var top=0
 for p in pixels:
  var key=Color(p).to_rgba32()
  count[key]=int(count.get(key,0))+1
  if int(count[key])>top: top=int(count[key]);best=p
 return best

# One still read of the open picker in window pixels, its frames drawn bare (no durability stroke,
# name or "+n": those keep their own colours) over what lies under them (every frame's art hidden:
# the dimmed backdrop and the leader layer), and the leaders over the backdrop alone (the leader
# layer hidden too). Per shown frame: `front` and `back` window rects (back empty without a stack),
# kind and grade; `cells` [pixel, shown, under] whose centres lie in the front or back rect grown by
# a pixel (the outer antialiasing); `fill` the commonest pixel three pixels inside the front rect and
# `back_fill` the commonest of the exposed back three pixels clear of the front; `leader` samples
# [pixel, shown, under] every window pixel along the frame's leader, clear of every ring and frame,
# where the leader layer changes the pixel. `still` is false when a second capture differs in a cell.
static func bare_read(t, picker) -> Dictionary:
 var Layout=preload("res://ui/battle/callout_layout.gd")
 var layer: CanvasItem=picker.get_node("RestraintRings")
 var nodes=picker.find_children("RestraintFrame_*","",true,false)
 for node in nodes:
  var stroke=node.get_node("RestraintFrameArt/DurabilityStroke");stroke.ratio=-1.0;stroke.queue_redraw()
  node.get_node("RestraintFrameArt/RestraintFrameName").visible=false
  var tag=node.get_node_or_null("RestraintFrameArt/RestraintStackCount")
  if tag!=null: tag.visible=false
 await t.frames(2)
 var shown=t.root.get_texture().get_image()
 await t.frames(2)
 var again=t.root.get_texture().get_image()
 for node in nodes: node.get_node("RestraintFrameArt").visible=false
 await t.frames(2)
 var under=t.root.get_texture().get_image()
 layer.visible=false;await t.frames(2)
 var bare=t.root.get_texture().get_image()
 layer.visible=true
 for node in nodes: node.get_node("RestraintFrameArt").visible=true
 await t.frames(2)
 var w=shown.get_width();var h=shown.get_height()
 var out={};var still=true;var clear=[]
 for node in nodes:
  var art: Control=node.get_node("RestraintFrameArt")
  var px=to_window(art)
  var front: Control=art.get_node("DurabilityStroke");var back=art.get_node_or_null("RestraintStack")
  var fp: Rect2=px*Rect2(front.position,front.size)
  var bp: Rect2=px*Rect2(back.position,back.size) if back!=null else Rect2()
  clear.append(fp.grow(3.0))
  if back!=null: clear.append(bp.grow(3.0))
  var box: Rect2=fp.grow(1.0).merge(bp.grow(1.0)) if back!=null else fp.grow(1.0)
  var cells=[];var fills=[];var backs=[]
  for y in range(maxi(0,floori(box.position.y)),mini(h,ceili(box.end.y))):
   for x in range(maxi(0,floori(box.position.x)),mini(w,ceili(box.end.x))):
    var c=Vector2(x+0.5,y+0.5)
    if not fp.grow(1.0).has_point(c) and not (back!=null and bp.grow(1.0).has_point(c)): continue
    var p=shown.get_pixel(x,y)
    if p!=again.get_pixel(x,y): still=false
    cells.append([Vector2i(x,y),p,under.get_pixel(x,y)])
    if fp.grow(-3.0).has_point(c): fills.append(p)
    elif back!=null and bp.grow(-3.0).has_point(c) and not fp.grow(3.0).has_point(c): backs.append(p)
  var id=String(node.name).trim_prefix("RestraintFrame_")
  out[id]={"front":fp,"back":bp,"kind":picker.frame_kind(id),"grade":String(picker._frame(id).get("grade","")),"cells":cells,"fill":commonest(fills),"back_fill":commonest(backs),"leader":[]}
 var lpx=to_window(layer)
 var reach=(Layout.RING_OUTER*float(picker._tokens.hit)+float(picker._line)*2.0)*lpx.get_scale().x
 var rings=picker._layout.rings.values().map(func(r):return lpx*Vector2(r))
 for id in out:
  var path: Array=picker._layout.leaders.get(id,[])
  for k in range(1,mini(path.size(),3)):
   var a: Vector2=lpx*Vector2(path[k-1]);var b: Vector2=lpx*Vector2(path[k])
   var n=maxi(1,ceili(a.distance_to(b)))
   for i in n+1:
    var q=a.lerp(b,float(i)/float(n))
    if rings.any(func(r):return Vector2(r).distance_to(q)<=reach) or clear.any(func(r):return Rect2(r).has_point(q)): continue
    var at=Vector2i(q.floor())
    if at.x<0 or at.y<0 or at.x>=w or at.y>=h: continue
    var p=shown.get_pixelv(at);var u=bare.get_pixelv(at)
    if maxf(absf(p.r-u.r),maxf(absf(p.g-u.g),absf(p.b-u.b)))<0.06: continue
    out[id].leader.append([at,p,u])
 return {"frames":out,"still":still,"focus":picker.focus_id,"hover":picker.hover_id,"expanded":picker.expanded}

# Gray frames on screen for the selected character at the current grain: the ARC_GRAY stacks open
# (energy 5), gray (energy 0) and open again, each read bare (bare_read). Gray: every pixel of the
# front and back frames, edges and antialiasing included, and every leader sample is gray up to what
# shows through (off_gray within NEUTRAL_SPREAD + PIXEL_TOL); the front fill is the default table's
# restraint_pick.blocked_frame and the back fill its restraint_pick.blocked_back, darker than the
# front. Open (nearest counterexample): the fills are the palette's restraint_pick.frame and back,
# and every leader shows its theme hue off gray. Open again (boundary): every frame pixel is back to
# the first and the leader shows its theme hue again. Returns {faults, compared (stacked frames read
# in all three states), fill (a gray front fill)}.
static func gray_faults(t) -> Dictionary:
 var ui=t.ui
 var Palette=preload("res://ui/visual_theme.gd")
 var who=String(ui.selected_character)
 var card=await arc_fixture(t,ARC_GRAY)
 var reads=[];var faults=[];var opened=[]
 for energy in [5,0,5]:
  ui.game.state.energy=energy;ui.render();await t.frames()
  var picker=await arc_open(t,card)
  if picker==null: faults.append("%s energy %d: no picker" % [who,energy]);break
  await t.move_mouse(Vector2(t.root.size)-Vector2(12,12));await t.frames(2)
  var read: Dictionary=await bare_read(t,picker)
  opened.append([Palette.color(&"restraint_pick.frame"),Palette.color(&"restraint_pick.back"),String(ui.applied_palette)])
  await arc_close(t)
  if not read.still: faults.append("%s energy %d: the scene moves between two captures, its pixels cannot be read" % [who,energy]);break
  if read.focus!="" or read.hover!="" or read.expanded!="": faults.append("%s energy %d: a frame is focused, hovered or open %s" % [who,energy,str([read.focus,read.hover,read.expanded])]);break
  reads.append(read.frames)
 if reads.size()<3: return {"faults":faults,"compared":0,"fill":Color()}
 if String(opened[0][2])!=who: faults.append("%s: palette %s applied" % [who,String(opened[0][2])])
 var gray_fill=Palette.DEFAULT_PALETTE.get(&"restraint_pick.blocked_frame");var gray_back=Palette.DEFAULT_PALETTE.get(&"restraint_pick.blocked_back")
 if gray_fill==null or gray_back==null: faults.append("%s: restraint_pick.blocked_frame or blocked_back missing from the default table" % who)
 var tol=NEUTRAL_SPREAD+PIXEL_TOL
 var compared=0;var fill=Color()
 for id in reads[0]:
  var a: Dictionary=reads[0][id];var g: Dictionary=reads[1].get(id,{});var b: Dictionary=reads[2].get(id,{})
  # A stack may put another piece in front once every piece is gray; only a frame shown in all three
  # states is compared (compared counts them, the caller requires one).
  if g.is_empty() or b.is_empty(): continue
  var states=[[a.kind,a.grade],[g.kind,g.grade],[b.kind,b.grade]]
  if not (states[0]==["open","open"] and String(g.kind)=="blocked" and states[2]==["open","open"] and Rect2(a.back).has_area()): faults.append("%s %s: fixture states %s (stacked %s), not open, gray, open without a glow" % [who,id,str(states),str(Rect2(a.back).has_area())]);continue
  if not (Rect2(a.front).is_equal_approx(g.front) and Rect2(a.front).is_equal_approx(b.front) and Rect2(a.back).is_equal_approx(g.back) and Rect2(a.back).is_equal_approx(b.back) and a.cells.size()==g.cells.size() and a.cells.size()==b.cells.size()):
   faults.append("%s %s: the frame moved between states %s %s %s" % [who,id,str(a.front),str(g.front),str(b.front)]);continue
  compared+=1
  if not near_colour(a.fill,opened[0][0]) or not near_colour(a.back_fill,opened[0][1]): faults.append("%s %s: open fills %s / %s, want the palette's restraint_pick.frame %s / back %s" % [who,id,Color(a.fill).to_html(false),Color(a.back_fill).to_html(false),Color(opened[0][0]).to_html(false),Color(opened[0][1]).to_html(false)])
  if gray_fill!=null and gray_back!=null and (not near_colour(g.fill,gray_fill) or not near_colour(g.back_fill,gray_back)): faults.append("%s %s: gray fills %s / %s, want restraint_pick.blocked_frame %s / blocked_back %s" % [who,id,Color(g.fill).to_html(false),Color(g.back_fill).to_html(false),Color(gray_fill).to_html(false),Color(gray_back).to_html(false)])
  if Color(g.back_fill).get_luminance()>=Color(g.fill).get_luminance(): faults.append("%s %s: gray back fill %s not darker than the front %s" % [who,id,Color(g.back_fill).to_html(false),Color(g.fill).to_html(false)])
  fill=g.fill
  var off=[];var moved=[]
  for i in a.cells.size():
   var cell: Array=g.cells[i]
   if off_gray(cell[1],cell[2])>tol: off.append([cell[0],Color(cell[1]).to_html(false),Color(cell[2]).to_html(false)])
   if not near_colour(b.cells[i][1],a.cells[i][1]): moved.append([a.cells[i][0],Color(a.cells[i][1]).to_html(false),Color(b.cells[i][1]).to_html(false)])
  if not off.is_empty(): faults.append("%s %s: %d of %d gray frame pixels off gray (pixel, shown, under): %s" % [who,id,off.size(),a.cells.size(),str(off.slice(0,3))])
  if not moved.is_empty(): faults.append("%s %s: %d frame pixels differ once open again (pixel, first, again): %s" % [who,id,moved.size(),str(moved.slice(0,3))])
  if a.leader.is_empty() or g.leader.is_empty(): faults.append("%s %s: no leader pixel read (open %d, gray %d)" % [who,id,a.leader.size(),g.leader.size()]);continue
  var loff=g.leader.filter(func(s):return off_gray(s[1],s[2])>tol)
  if not loff.is_empty(): faults.append("%s %s: %d of %d gray leader pixels off gray (pixel, shown, under): %s" % [who,id,loff.size(),g.leader.size(),str(loff.slice(0,3).map(func(s):return [s[0],Color(s[1]).to_html(false),Color(s[2]).to_html(false)]))])
  if not a.leader.any(func(s):return off_gray(s[1],s[2])>tol) or not b.leader.any(func(s):return off_gray(s[1],s[2])>tol): faults.append("%s %s: an open leader shows no theme hue (first %d, again %d samples)" % [who,id,a.leader.size(),b.leader.size()])
 return {"faults":faults,"compared":compared,"fill":fill}

# Frame state (`grade`): clears (valid row, release_preview.after 0), open (other valid rows) and
# blocked (invalid or no row) follow the row. Every frame draws one size per grain whatever its
# state: both ends of a link, a frame with a stack behind it, and the overlay cards too; the slot
# (click area) keeps its size (desktop 254.4 x 69.6, touch 291.84 x max(hit, 101.04)). Only the
# look follows the state: a clears frame glows, a blocked one is gray and a click on it submits
# nothing; the coarse grain keeps the desktop name font size. Gray is judged on screen (gray_faults,
# both characters, desktop and touch): the front frame, the back frame of its stack, their edges and
# its leader are in the one neutral gray set GRAY_TOKENS of the default table, which no character
# overrides, while an open frame keeps its palette's colours, and the same frame turns back once
# open. The pixels are read on a still scene: reduced motion stills the picker and the gallery's
# ambient dust is frozen the way the other pixel probes freeze it.
static func restraint_frame_grade(t) -> void:
 var ui=t.ui
 var Layout=preload("res://ui/battle/callout_layout.gd")
 var old_size=t.root.size
 var seen={};var faults=[];var fonts={};var cover={}
 for coarse in [false,true]:
  await arc_viewport(t,coarse)
  for energy in [5,0]:
   # Ankle 0.2 clears and calf 9 opens (energy 5); the two inner wrist layers stack behind the
   # outer one (energy 0, when nothing reaches them); a crotch-thigh rope gives two link ends.
   # Energy 0 makes every frame blocked.
   var card=await arc_fixture(t,{"ankle":[0.2],"calf":[9],"wrist":[6,7,8],"thigh":[5]},{"wrist":[0,1,2]},energy)
   var crotch=ui.game._install_special("crotch_rope_low","special_3_a")
   var thigh=ui.game.state.equipment.filter(func(e):return String(e.slot)=="thigh")
   if not crotch.is_empty() and not thigh.is_empty(): ui.game._install_link(crotch.id,thigh[0].id,8,"fixture")
   ui.render();await t.frames()
   var picker=await arc_open(t,card)
   if picker==null: faults.append("no picker:%s/%d" % [str(coarse),energy]);continue
   var hit=float(ui.battle_regions.get("hit",56))
   var slot_want=Vector2(291.84,maxf(hit,101.04)) if coarse else Vector2(254.4,69.6)
   var drawn_want: Vector2=Layout.DRAWN[coarse]
   var clicked=false
   for f in ui._restraint_frames(ui._restraint_source()):
    var node=picker.find_child("RestraintFrame_"+String(f.id),true,false)
    if node==null: continue
    var row: Dictionary=f.row
    var want="blocked" if row.is_empty() or not bool(row.valid) else ("clears" if float(row.get("release_preview",{}).get("after",-1))==0.0 else "open")
    var stroke: Control=node.get_node("RestraintFrameArt/DurabilityStroke")
    seen[want]=true;cover["%s:%s" % [str(coarse),want]]=true
    if String(f.get("link",""))!="": cover["%s:link:%s" % [str(coarse),String(f.id)]]=true
    if picker._layout.stacks.has(String(f.id)): cover["%s:stack" % str(coarse)]=true
    if String(f.grade)!=want: faults.append("grade:%s:%s!=%s" % [String(f.id),String(f.grade),want])
    if not node.size.is_equal_approx(slot_want): faults.append("slot:%s:%s" % [String(f.id),str(node.size)])
    if not stroke.size.is_equal_approx(drawn_want): faults.append("drawn:%s:%s:%s" % [String(f.id),want,str(stroke.size)])
    if bool(stroke.glow)!=(want=="clears") or bool(stroke.blocked)!=(want=="blocked"): faults.append("look:%s:%s glow=%s gray=%s" % [String(f.id),want,str(stroke.glow),str(stroke.blocked)])
    fonts[coarse]=node.get_node("RestraintFrameArt/RestraintFrameName").get_theme_font_size("font_size")
    if want=="blocked" and not clicked:
     clicked=true
     var before=ui.game.export_snapshot()
     await t.click_control(node);await t.frames()
     if ui.game.export_snapshot()!=before: faults.append("blocked submits:"+String(f.id))
   # The stacked frame's overlay cards (opened by a real hover, or a hold on touch) draw that size.
   var hosts: Array=picker._layout.stacks.keys()
   if not hosts.is_empty():
    var host=String(hosts[0])
    var point=picker.find_child("RestraintFrame_"+host,true,false).get_global_rect().get_center()
    if coarse:
     var touch=preload("res://tests/touch_ui_cases.gd")
     await touch.hold(t,point);await touch.finger(t,point,false)
    else: await t.move_mouse(point)
    await t.frames(4)
    if picker.expanded!=host: faults.append("overlay not open:"+host)
    for piece in picker._cards:
     cover["%s:card" % str(coarse)]=true
     var size: Vector2=picker._cards[piece].get_node("RestraintFrameArt/DurabilityStroke").size
     if not size.is_equal_approx(drawn_want): faults.append("card:%s:%s" % [String(piece),str(size)])
    await t.move_mouse(Vector2(t.root.size)-Vector2(12,12));await t.frames(2)
   await arc_close(t)
 # Gray on screen. The gray set is the default table's, neutral, and no character overrides it.
 var Palette=preload("res://ui/visual_theme.gd")
 var d: Dictionary=Palette.DEFAULT_PALETTE
 for token in GRAY_TOKENS:
  var c=d.get(token)
  var spread=maxf(c.r,maxf(c.g,c.b))-minf(c.r,minf(c.g,c.b)) if c!=null else INF
  if not Palette.TOKENS.has(token) or spread>NEUTRAL_SPREAD or Palette.PALETTES.keys().any(func(id):return id!=&"default" and Palette.PALETTES[id].has(token)): faults.append("token %s: registered %s, channel spread %s, overridden by a character" % [String(token),str(Palette.TOKENS.has(token)),str(spread)])
 var reduced=ui.display_settings.reduced_card_motion
 ui.display_settings.reduced_card_motion=true
 var dust=ui.layout.find_child("AmbientDust",true,false)
 var dust_shown=dust!=null and dust.visible
 preload("res://tests/impact_feedback_ui_cases.gd").freeze_decoration(t)
 var saved=ui.selected_character
 for coarse in [false,true]:
  # Pixels are read off the window: the coarse grain at 1920x1080, which the screen holds.
  await arc_viewport(t,coarse,Vector2i(1920,1080))
  var fills=[]
  for who in ["original","witch"]:
   ui.selected_character=who
   var got: Dictionary=await gray_faults(t)
   faults.append_array(got.faults)
   if int(got.compared)>0: cover["%s:gray:%s" % [str(coarse),who]]=true;fills.append(got.fill)
  if fills.size()==2 and not near_colour(fills[0],fills[1]): faults.append("coarse %s: gray front fills differ between the characters %s %s" % [str(coarse),Color(fills[0]).to_html(false),Color(fills[1]).to_html(false)])
 ui.selected_character=saved
 ui.display_settings.reduced_card_motion=reduced
 if dust!=null: dust.visible=dust_shown
 ui.density_override=0.0;t.root.size=old_size;await t.frames(8)
 var missing=[]
 for coarse in [false,true]:
  for key in ["clears","open","blocked","stack","card","gray:original","gray:witch"]:
   if not cover.has("%s:%s" % [str(coarse),key]): missing.append("%s:%s" % [str(coarse),key])
  if cover.keys().filter(func(k):return String(k).begins_with("%s:link:" % str(coarse))).size()<2: missing.append("%s:two link ends" % str(coarse))
 t.check(faults.is_empty() and missing.is_empty(),"RESTRAINT GRADE restraint_frame_grade: states follow the row; every frame (each state, both link ends, with a stack, overlay cards; desktop and touch) draws one size inside an unchanged slot; clears glows, blocked is gray and submits nothing; on screen a gray frame, its stack's back frame, their edges and its leader are the default table's neutral restraint_pick.blocked_* set for both characters while an open frame keeps its palette's colours, and the same frame turns back once open: "+str([faults.slice(0,6),missing]))
 t.check(fonts.size()==2 and fonts[false]==fonts[true],"RESTRAINT GRADE restraint_frame_grade: the coarse grain draws its frames with the desktop name font size: "+str(fonts))

# Window pixels of a canvas item's own coordinates (the canvas_items stretch is the viewport's
# final transform).
static func to_window(item: CanvasItem) -> Transform2D:
 return item.get_viewport().get_final_transform()*item.get_global_transform_with_canvas()

# Window pixel bounds of what `node` draws inside `area` (a rect in `space`'s coordinates): `node`
# shown and hidden, every pixel that differs counts ({ink, still}; ink empty when nothing differs).
# The scene must be still for that to hold: a second capture with `node` shown must match the first
# inside the area, else still is false (ink is then not read).
static func drawn_pixels(t, node: CanvasItem, space: CanvasItem, area: Rect2) -> Dictionary:
 node.visible=true;await t.frames(2)
 var shown=t.root.get_texture().get_image()
 await t.frames(2)
 var again=t.root.get_texture().get_image()
 node.visible=false;await t.frames(2)
 var hidden=t.root.get_texture().get_image()
 node.visible=true;await t.frames(2)
 var box: Rect2=to_window(space)*area
 var x0=maxi(0,floori(box.position.x));var y0=maxi(0,floori(box.position.y))
 var x1=mini(shown.get_width(),ceili(box.end.x));var y1=mini(shown.get_height(),ceili(box.end.y))
 var lo=Vector2i(x1,y1);var hi=Vector2i(x0-1,y0-1);var still=true
 for y in range(y0,y1):
  for x in range(x0,x1):
   var p=shown.get_pixel(x,y)
   if p!=again.get_pixel(x,y): still=false
   if p!=hidden.get_pixel(x,y): lo=Vector2i(mini(lo.x,x),mini(lo.y,y));hi=Vector2i(maxi(hi.x,x),maxi(hi.y,y))
 return {"ink":Rect2i(lo,hi-lo+Vector2i.ONE) if hi.x>=lo.x else Rect2i(),"still":still}

# Faults of one stacked frame `node` with `n` pieces behind it, from its drawn nodes and pixels: the
# back frame RestraintStack is the front frame's size, drawn before it, shifted 6 to 12 right and 6 to
# 12 down, its pixels showing right of and below the front frame; "+n" is the tag
# RestraintStackCount (digits RestraintStackDigits: text and tier colour `tone`), drawn after the
# front frame and its name, its pixels inside the front frame's top right quarter (so inside the
# slot), clear of the name's pixels, and no leader or link connector enters it; the name is never cut
# short.
static func stack_faults(t, picker, node: Control, n: int, tone: Color) -> Array:
 var Layout=preload("res://ui/battle/callout_layout.gd")
 var id=String(node.name).trim_prefix("RestraintFrame_")
 var art: Control=node.get_node("RestraintFrameArt")
 var front: Control=art.get_node("DurabilityStroke")
 var name_label: Label=art.get_node("RestraintFrameName")
 var back=art.get_node_or_null("RestraintStack");var tag=art.get_node_or_null("RestraintStackCount")
 var digits=tag.get_node_or_null("RestraintStackDigits") if tag!=null else null
 if back==null or tag==null or not digits is Label: return ["%s: no back frame or +n tag" % id]
 var faults=[]
 var f=Rect2(front.position,front.size);var b=Rect2(back.position,back.size)
 var shift=b.position-f.position
 if not b.size.is_equal_approx(f.size): faults.append("%s size %s vs %s" % [id,str(b.size),str(f.size)])
 if back.get_index()>=front.get_index(): faults.append("%s back drawn over the front" % id)
 if tag.get_index()<=maxi(front.get_index(),name_label.get_index()): faults.append("%s tag drawn under the front frame or its name" % id)
 if shift.x<6.0 or shift.x>12.0 or shift.y<6.0 or shift.y>12.0: faults.append("%s shift %s" % [id,str(shift)])
 if String(digits.text)!="+%d" % n or digits.get_theme_color("font_color")!=tone: faults.append("%s text %s tone %s" % [id,String(digits.text),str(digits.get_theme_color("font_color"))])
 if name_label.get_line_count()>name_label.get_visible_line_count(): faults.append("%s name cut short: %d of %d lines" % [id,name_label.get_visible_line_count(),name_label.get_line_count()])
 var area=Rect2(Vector2(-8,-8),art.size+Vector2(16,16))
 var tag_px: Dictionary=await drawn_pixels(t,tag,art,area)
 var name_px: Dictionary=await drawn_pixels(t,name_label,art,area)
 var back_px: Dictionary=await drawn_pixels(t,back,art,area)
 if not (tag_px.still and name_px.still and back_px.still): return faults+["%s: the scene around it moves between two captures, its pixels cannot be read" % id]
 var px=to_window(art)
 var fp: Rect2=px*f;var bp: Rect2=px*b
 var ink=Rect2(tag_px.ink);var words=Rect2(name_px.ink);var edge=Rect2(back_px.ink)
 if not ink.has_area(): faults.append("%s +n tag draws nothing" % id)
 elif not fp.grow(1.0).encloses(ink) or ink.get_center().x<=fp.get_center().x or ink.get_center().y>=fp.get_center().y or not (px*Rect2(Vector2.ZERO,art.size)).grow(1.0).encloses(ink):
  faults.append("%s +n tag pixels %s outside the front frame's top right quarter %s" % [id,str(ink),str(fp)])
 if not words.has_area(): faults.append("%s name draws nothing" % id)
 elif ink.intersects(words): faults.append("%s +n tag pixels %s meet the name's %s" % [id,str(ink),str(words)])
 if not edge.has_area() or edge.end.x<floorf(bp.end.x)-1.0 or edge.end.y<floorf(bp.end.y)-1.0 or edge.end.x<=ceilf(fp.end.x)+1.0 or edge.end.y<=ceilf(fp.end.y)+1.0:
  faults.append("%s back frame pixels %s show no edge right of and below the front %s" % [id,str(edge),str(fp)])
 var box=Rect2(node.position+art.position+tag.position,tag.size)
 var paths=picker._layout.leaders.values()+picker._layout.get("links",{}).values()
 for path in paths:
  for k in range(1,path.size()):
   if Layout.seg_rect(Vector2(path[k-1]),Vector2(path[k]),box): faults.append("%s +n tag %s crossed by a line %s" % [id,str(box),str(path)]);break
 return faults

# Stacks, judged on drawn node rects and rendered pixels (not metadata): every frame with a stack
# draws one back frame (stack_faults: front size, under it, shifted right and down, its edge showing
# right of and below the front frame) and "+n" as a tag over the front frame's top right corner,
# inside the slot, clear of the name and of every leader; n is the pieces behind (a folded part:
# pieces - 1; a spread host: its covered pieces), one and two digits, coloured by the tightest stacked
# tier's restraint_pick.tier_* (3, 2 and 1 live, 0 by the token map); desktop and touch. A name two
# lines long on the stacked frame shows both lines, clear of the tag. Nearest counterexample: a body
# with no stack draws no back frame and no tag. The pixels are read on a still scene: reduced motion
# stills the picker, and the gallery's ambient dust (which reduced motion leaves drifting, under the
# dim) is frozen the way the other pixel probes freeze it; drawn_pixels checks the stillness.
static func restraint_stack_count(t) -> void:
 var ui=t.ui
 var Palette=preload("res://ui/visual_theme.gd")
 var Picker=preload("res://ui/battle/restraint_picker.gd")
 var old_size=t.root.size
 var reduced=ui.display_settings.reduced_card_motion
 # The pointer rests in the corner and no details panel is left over the frames: the played card stands
 # in the picker's top left corner and opens its own when the system pointer happens to rest on it.
 var park=func():
  await t.move_mouse(Vector2(t.root.size)-Vector2(12,12));ui._hide_term();await t.frames(2)
 # Still frames: two captures of one frame must differ only by "+n".
 ui.display_settings.reduced_card_motion=true
 var dust=ui.layout.find_child("AmbientDust",true,false)
 var dust_shown=dust!=null and dust.visible
 preload("res://tests/impact_feedback_ui_cases.gd").freeze_decoration(t)
 var faults=[];var counted={}
 var want_tone={"wrist":3,"ankle":2,"thigh":1}
 for coarse in [false,true]:
  # Pixels are read off the window: the coarse grain at 1920x1080, which the screen holds.
  await arc_viewport(t,coarse,Vector2i(1920,1080))
  var card=await arc_fixture(t,ARC_FOLDED)
  var picker=await arc_open(t,card)
  await park.call()
  if picker==null: faults.append("no picker");continue
  var nodes=picker.find_children("RestraintFrame_*","",true,false)
  for node in nodes:
   var id=String(node.name).trim_prefix("RestraintFrame_")
   var part=String(node.get_meta("body_id",""))
   var pieces=ui._restraint_frames(ui._restraint_source()).filter(func(f):return String(f.part)==part).size()
   var tone=Palette.color(Picker.stack_tier_token(want_tone.get(part,picker._stack_tier(id))))
   faults.append_array(await stack_faults(t,picker,node,pieces-1,tone))
   counted["%s:%d" % [str(coarse),pieces-1]]=true
  # Two digits: the same frame with twelve pieces behind it (ids no frame holds add tier 0).
  if not nodes.is_empty():
   var id=String(nodes[0].name).trim_prefix("RestraintFrame_")
   var tone=Palette.color(Picker.stack_tier_token(picker._stack_tier(id)))
   var behind: Array=picker._layout.stacks[id].duplicate()
   while behind.size()<12: behind.append("extra_%d" % behind.size())
   picker._layout.stacks[id]=behind
   picker.call("_dress_stack",id);await t.frames(2)
   faults.append_array(await stack_faults(t,picker,nodes[0],12,tone))
   counted["%s:12" % str(coarse)]=true
   # A name two lines long in the stacked frame's name area: both lines show, clear of the tag.
   var label: Label=nodes[0].get_node("RestraintFrameArt/RestraintFrameName")
   label.set_meta("full_text","".lpad(maxi(1,int(label.size.x/16.0)-2),"甲")+"（乙丙）")
   picker.call("_dress_stack",id);await t.frames(2)
   if label.get_line_count()!=2 or label.get_visible_line_count()!=2: faults.append("%s two-line name shows %d of %d lines: %s" % [id,label.get_visible_line_count(),label.get_line_count(),label.text.c_escape()])
   faults.append_array(await stack_faults(t,picker,nodes[0],12,tone))
   counted["%s:long" % str(coarse)]=true
  await arc_close(t)
 # A spread host: three wrist layers, nobody usable, two stacked behind the outer one.
 await arc_viewport(t,false)
 var card=await arc_fixture(t,{"wrist":[6,7,8],"thigh":[5]},{"wrist":[0,1,2]},0)
 var picker=await arc_open(t,card)
 await park.call()
 var hosts: Array=picker._layout.stacks.keys() if picker!=null else []
 if hosts.size()!=1: faults.append("spread hosts "+str(hosts))
 else:
  var host=picker.find_child("RestraintFrame_"+String(hosts[0]),true,false)
  faults.append_array(await stack_faults(t,picker,host,2,Palette.color(Picker.stack_tier_token(picker._stack_tier(String(hosts[0]))))))
 await arc_close(t)
 card=await arc_fixture(t,{"thigh":[6],"wrist":[5],"ankle":[4]})
 picker=await arc_open(t,card)
 var plain=picker!=null and picker._layout.stacks.is_empty() and picker.find_children("RestraintStackCount","",true,false).is_empty() and picker.find_children("RestraintStack","",true,false).is_empty()
 await arc_close(t)
 ui.display_settings.reduced_card_motion=reduced
 if dust!=null: dust.visible=dust_shown
 ui.density_override=0.0;t.root.size=old_size;await t.frames(8)
 var digits=counted.has("false:12") and counted.has("true:12") and counted.has("false:long") and counted.has("true:long") and counted.keys().any(func(k):return String(k).begins_with("false:") and String(k).get_slice(":",1).is_valid_int() and int(String(k).get_slice(":",1))<10)
 t.check(faults.is_empty() and digits,"RESTRAINT STACK restraint_stack_count: each stacked frame draws a back frame of its size under it, shifted right and down with its edge showing, and a +n tag (pieces behind, tightest tier colour; one and two digits; folded and spread; desktop and touch) over the front frame's top right corner, inside the slot, clear of the name (also a two-line one) and of every leader: "+str([faults.slice(0,6),counted.keys()]))
 t.check(range(4).all(func(tier):return Picker.stack_tier_token(tier)==StringName("restraint_pick.tier_%d" % tier)),"RESTRAINT STACK restraint_stack_count: tiers 0 to 3 map to their tokens")
 t.check(plain,"RESTRAINT STACK restraint_stack_count: nearest counterexample: a body without a stack draws no back frame and no +n tag")

# Alpha of the ring colour `want` in window pixel `p` drawn over `bg`, and the off-colour residue
# (0 when p lies on the bg -> want line); low contrast (|want - bg| < 0.12) gives [-1, 0].
static func ring_alpha(p: Color, bg: Color, want: Color) -> Array:
 var d=Vector3(want.r-bg.r,want.g-bg.g,want.b-bg.b);var q=Vector3(p.r-bg.r,p.g-bg.g,p.b-bg.b)
 if d.length()<0.12: return [-1.0,0.0]
 var a=q.dot(d)/d.length_squared()
 return [a,(q-d*a).length()]

# One part's ring sampled pixel by pixel from its centre outward on a ray clear of its leaders and
# of other rings (the clearest of eight, by the least contrast against what lies under it), rings
# shown against hidden. Returns {r: canvas radii, rt: each sampled pixel centre's own canvas radius,
# a: alpha of `want`, res: residues, dir}.
static func ring_profile(t, picker, part: String, want: Color) -> Dictionary:
 var Layout=preload("res://ui/battle/callout_layout.gd")
 var layer: CanvasItem=picker.get_node("RestraintRings")
 var c: Vector2=picker._layout.rings[part]
 var hit=float(picker._tokens.hit)
 var outer=Layout.RING_OUTER*hit
 var px=to_window(layer)
 var step=1.0/px.get_scale().x
 layer.visible=true;await t.frames(2)
 var shown=t.root.get_texture().get_image()
 layer.visible=false;await t.frames(2)
 var hidden=t.root.get_texture().get_image()
 layer.visible=true;await t.frames(2)
 # Directions of the leaders leaving this ring.
 var taken=[]
 for id in picker._layout.leaders:
  var l: Array=picker._layout.leaders[id]
  if Vector2(l[0]).distance_to(c)<=outer+1.0: taken.append((Vector2(l[0])-c).angle())
 var best={};var best_contrast=-1.0
 for k in 8:
  var angle=TAU*float(k)/8.0
  if taken.any(func(a):return absf(angle_difference(a,angle))<deg_to_rad(40.0)): continue
  var dir=Vector2.from_angle(angle)
  if picker._layout.rings.keys().any(func(p):return p!=part and Geometry2D.get_closest_point_to_segment(Vector2(picker._layout.rings[p]),c,c+dir*(outer+4.0)).distance_to(Vector2(picker._layout.rings[p]))<outer+2.0): continue
  var rs=[];var rts=[];var alphas=[];var res=[];var low=INF
  var r=outer+2.0*step
  while r>=0.0:
   var at=Vector2i((px*(c+dir*r)).round())
   var got=ring_alpha(shown.get_pixelv(at),hidden.get_pixelv(at),want)
   rs.append(r);rts.append((px.affine_inverse()*(Vector2(at)+Vector2(0.5,0.5))).distance_to(c));alphas.append(got[0]);res.append(got[1])
   var bg: Color=hidden.get_pixelv(at)
   low=minf(low,Vector3(want.r-bg.r,want.g-bg.g,want.b-bg.b).length())
   r-=step
  if low>best_contrast: best_contrast=low;best={"r":rs,"rt":rts,"a":alphas,"res":res,"dir":k}
 return best

# Faults of one ring band in a profile (samples run from outside inward): its best sample within
# 1.5 of its outer edge `edge` (canvas radius) has alpha at least 0.8 and off-colour residue under
# 0.08; inward from there to `end` the alpha never rises by more than 0.08; from `end` to `stop`
# (just before the next ring in) it is at most 0.12. Mid band: every sample whose pixel centre lies
# strictly between `core` (where the opaque core ends) and `fade` (where the fade reaches 0) has
# the alpha of a straight fall from 1 at `core` to 0 at `fade` within 0.25, and there is at least
# one (a band left opaque to the fade end, or cut off before it, misses it). Low-contrast samples
# are skipped.
static func ring_band_faults(profile: Dictionary, edge: float, core: float, fade: float, end: float, stop: float, tag: String) -> Array:
 if profile.is_empty(): return [tag+": no clear ray"]
 var faults=[];var peak=-1.0;var peak_res=0.0;var prev=-1.0;var faded=0;var mid=0
 for i in profile.r.size():
  var r=float(profile.r[i]);var a=float(profile.a[i])
  var rt=float(profile.rt[i])
  if a>=-0.5 and rt>fade and rt<core:
   mid+=1
   var want=(rt-fade)/(core-fade)
   if absf(a-want)>0.25: faults.append("%s mid band %.2f at %.2f, a straight fade gives %.2f" % [tag,a,rt,want])
  if a<-0.5 or r>edge: continue
  if r>=edge-1.5:
   if a>peak: peak=a;peak_res=float(profile.res[i])
   prev=peak
  elif r>=end:
   if prev>=0.0 and a>prev+0.08: faults.append("%s rises %.2f->%.2f at %.2f" % [tag,prev,a,r])
   prev=a
  elif r>=stop:
   faded+=1
   if a>0.12: faults.append("%s not faded %.2f at %.2f" % [tag,a,r])
 if peak<0.8 or peak_res>=0.08: faults.append("%s edge alpha %.2f residue %.2f" % [tag,peak,peak_res])
 if faded==0: faults.append("%s no sample before the next ring" % tag)
 if mid==0: faults.append("%s no sample inside the fade" % tag)
 return faults

# Target rings, judged on rendered pixels along a radius (rings shown against hidden): each ring of
# a part is opaque at its own outer edge (RING_OUTER / RING_INNER x hit, unchanged) over half a
# line width, then fades inward in a straight fall (no flat opaque band) to 0 a line and a half
# outside the next ring in (the outer ring the inner ring's edge, the inner ring the centre dot's),
# without rising, and stays about 0 up to that ring; the centre dot stays opaque. The colour is
# accent.primary read when drawn (a palette with another accent.primary draws that one); a part
# with no selectable frame draws them in the default table's restraint_pick.blocked_edge (the
# neutral gray of gray frames' edges).
static func restraint_ring_gradient(t) -> void:
 var ui=t.ui
 var Palette=preload("res://ui/visual_theme.gd")
 var Layout=preload("res://ui/battle/callout_layout.gd")
 var old_size=t.root.size
 var reduced=ui.display_settings.reduced_card_motion
 ui.display_settings.reduced_card_motion=true
 await arc_viewport(t,false)
 var faults=[]
 var accent=Palette.color(&"accent.primary");var gray=Palette.DEFAULT_PALETTE.get(&"restraint_pick.blocked_edge")
 for energy in [5,0]:
  if energy==0 and gray==null: faults.append("energy 0: restraint_pick.blocked_edge missing from the default table");continue
  var card=await arc_fixture(t,{"wrist":[9],"ankle":[9]},{},energy)
  var picker=await arc_open(t,card)
  await t.move_mouse(Vector2(t.root.size)-Vector2(12,12));await t.frames(2)
  if picker==null: faults.append("no picker");continue
  var hit=float(picker._tokens.hit);var line=float(picker._line)
  var outer=Layout.RING_OUTER*hit;var inner=Layout.RING_INNER*hit
  var wants=[[accent if energy>0 else gray,"energy %d" % energy]]
  # Another accent.primary (the focus colour) drawn by the same rings: the hue follows the palette.
  var other=Palette.color(&"accent.focus")
  if energy>0: wants.append([other,"palette"])
  var saved: Dictionary=Palette._active
  for w in wants:
   if String(w[1])=="palette":
    var table=saved.duplicate();table[&"accent.primary"]=other;Palette._active=table
   picker.get_node("RestraintRings").queue_redraw();await t.frames(2)
   for part in ["wrist","ankle"]:
    var p=await ring_profile(t,picker,part,w[0])
    var tag="%s %s" % [String(w[1]),part]
    # Each fade runs from half a line inside its edge to a line and a half outside the next ring in;
    # faded windows: a quarter line width clear of where each fade ends and of the next ring.
    faults.append_array(ring_band_faults(p,outer,outer-line*0.5,inner+line*1.5,inner+line*1.25,inner+line*0.75,tag+" outer"))
    faults.append_array(ring_band_faults(p,inner,inner-line*0.5,line*2.5,line*2.25,line*1.75,tag+" inner"))
    if not p.is_empty() and float(p.a[-1])<0.9 and float(p.a[-1])>-0.5: faults.append("%s centre dot %.2f" % [tag,float(p.a[-1])])
   Palette._active=saved
  picker.get_node("RestraintRings").queue_redraw();await t.frames(2)
  await arc_close(t)
 ui.display_settings.reduced_card_motion=reduced
 ui.density_override=0.0;t.root.size=old_size;await t.frames(8)
 t.check(faults.is_empty(),"RESTRAINT RING restraint_ring_gradient: each ring is opaque at its outer edge and fades inward in a straight fall (lighter mid band) to about 0 before the next ring, the centre dot opaque, in accent.primary as drawn (restraint_pick.blocked_edge when no frame of the part is selectable): "+str(faults.slice(0,8)))

# Overlay geometry (pure): down when the cards fit below, else up, else two columns with the mouse
# and one scrolling column on touch; cards on the canvas and at least one hit tall; the first card
# gap_s from the slot inside the stay area.
static func restraint_expand_geometry(t) -> void:
 var Layout=preload("res://ui/battle/callout_layout.gd")
 var faults=[]
 for token in ["desktop","coarse102"]:
  var tokens: Dictionary=ARC_TOKENS[token]
  var size=Layout.sizes(tokens)
  var hit=float(tokens.hit);var gs=float(tokens.gap_s)
  var cases={"top":[Rect2(100,40,size.ws,size.hs),3,"down"],"bottom":[Rect2(100,900-40-size.hs,size.ws,size.hs),3,"up"],"middle":[Rect2(100,450-size.hs/2.0,size.ws,size.hs),11,"two" if not tokens.coarse else "scroll"]}
  for name in cases:
   var slot: Rect2=cases[name][0]
   var outer: Rect2=Layout.frame_rects(slot,"left",true,tokens).outer
   var g=Layout.expand(slot,outer,"left",int(cases[name][1]),tokens)
   var kind=String(g.dir)
   if g.cols==2: kind="two"
   if g.scroll: kind="scroll"
   if kind!=cases[name][2]: faults.append("%s/%s:%s" % [token,name,kind])
   var first: Rect2=g.cards[0]
   var gap=first.position.y-slot.end.y if g.dir=="down" else slot.position.y-first.end.y
   if not is_equal_approx(gap,gs): faults.append("%s/%s gap %s" % [token,name,str(gap)])
   for c in g.cards:
    if c.size.y<hit-0.001: faults.append("%s/%s hit" % [token,name])
    if not g.scroll and (not Rect2(Vector2.ZERO,Layout.CANVAS).encloses(c) or not Rect2(g.stay).encloses(c)): faults.append("%s/%s card off" % [token,name])
   if not Rect2(g.stay).encloses(slot): faults.append("%s/%s stay" % [token,name])
 t.check(faults.is_empty(),"RESTRAINT EXPAND restraint_expand_geometry: down first, then up, then two mouse columns or one scrolling touch column; cards on canvas, one hit tall, gap_s from the slot inside the stay area: "+str(faults))

# Overlay (real input) on a folded frame and on a spread host: the mouse entering the frame opens
# it, moving between the frame and its cards keeps it, leaving the stay area closes it (ten round
# trips, no extra toggles); Tab onto the frame opens it and walks its cards, leaving them closes
# it; opening and closing re-read no refusals, move no frame and change no snapshot; a click on a
# card submits once. Keyboard focus on a card and the pointer leaving the stay area: the overlay
# closes and the focus falls back to the host without reopening it (Tab goes on after the host,
# Enter acts on it). A deferred layer close after input of its own frame that started the leave or
# freed the picker changes neither the leaving overlay nor the restraint focus. Touch: a hold opens,
# a tap outside only closes (no submit, no exit), a tap on the shown frame submits once, a drag
# inside the overlay scrolls it without a submit.
static func restraint_expand_overlay(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var touch=preload("res://tests/touch_ui_cases.gd")
 var faults=[]
 var start_size=t.root.size
 # Keyboard focus walks onto a card (a mouse pointer resting outside the stay area), then a pointer
 # closes the overlay by `way`: leave = the pointer moves, still outside; press = a left press
 # where it rests; gap = a left press on the overlay layer itself (inside the stay area, between the
 # shown frame and its first card); touch = a tap outside. The overlay closes, the picker stays,
 # nothing is submitted and the focus falls back to the host frame without reopening it (its
 # stroke focused); then Tab goes on from the host's next frame, or Enter acts on the host (a
 # selectable host submits once). Returns the outcome; any false entry is a fault. A picker gone
 # (an earlier step or the close submitted) is a fault, never read.
 var fold_back=func(picker, way: String, step: String) -> Array:
  if not arc_alive(t,picker): return [false,"picker gone"]
  var corner=Vector2(t.root.size)-Vector2(12,12)
  if way!="touch": await t.move_mouse(corner);await t.frames()
  # One lap of the frames reaches a frame with a stack (its overlay opens), one more Tab its first
  # card.
  var guard=picker.focus_order().size()+1
  while not picker._host_of.has(picker.focus_id) and guard>0:
   await keys.tap(t,KEY_TAB);guard-=1
  var host=String(picker._host_of.get(picker.focus_id,""))
  if host=="": return [false,"no card focus"]
  var before=ui.game.export_snapshot()
  var reached=true
  # Where the left press of `press` and `gap` lands.
  var at=corner
  match way:
   "leave": await t.move_mouse(corner-Vector2(2,2))
   "gap":
    # The gap_s strip between the shown frame and the first card: in the stay area, on no button,
    # and the layer is what the pointer hovers there.
    var layer=picker.get_node("RestraintExpand")
    var shown: Rect2=picker._frames[host].get_global_rect()
    var first: Rect2=picker._cards[String(picker._layout.stacks[host][0])].get_global_rect()
    var y=(shown.end.y+first.position.y)/2.0 if first.position.y>=shown.end.y else (first.end.y+shown.position.y)/2.0
    at=Vector2(first.get_center().x,y)
    var stay: Rect2=picker.get_global_transform()*Rect2(picker._layout.expand[host].stay)
    reached=stay.has_point(at) and not ([picker._frames[host]]+picker._cards.values()).any(func(b):return b.get_global_rect().has_point(at))
    await t.move_mouse(at)
    reached=reached and picker.expanded==host and t.root.gui_get_hovered_control()==layer
   "touch": await touch.tap_at(t,Vector2(t.root.size)-Vector2(20,20))
  if way in ["press","gap"]: await t.mouse_button(at,MOUSE_BUTTON_LEFT,true);await t.mouse_button(at,MOUSE_BUTTON_LEFT,false)
  await t.frames()
  if not arc_alive(t,picker): return [false,"picker gone"]
  var landed=[reached,picker.expanded=="",picker.focus_id==host,picker._frames.has(host) and picker._frames[host].get_node("RestraintFrameArt/DurabilityStroke").focused,ui.game.export_snapshot()==before]
  if step=="tab":
   var order=picker.focus_order()
   var want=String(order[(order.find(host)+1)%order.size()]) if order.has(host) else "?"
   await keys.tap(t,KEY_TAB)
   return landed+[String(picker.focus_id)==want]
  var version=ui.game.state.version
  var kind=picker.frame_kind(host)
  await keys.tap(t,KEY_ENTER);await t.frames()
  return landed+[kind=="open",ui.game.state.version==version+1]
 await arc_viewport(t,false)
 for scene in ["fold","host"]:
  var card={}
  if scene=="fold": card=await arc_fixture(t,ARC_FOLDED)
  else: card=await arc_fixture(t,{"wrist":[6,7,8],"thigh":[5]},{"wrist":[0,1,2]},0)
  var picker=await arc_open(t,card)
  if picker==null or picker._layout.stacks.is_empty(): faults.append(scene+":no stack");continue
  var id=String(picker._layout.stacks.keys()[0])
  var frame=picker.find_child("RestraintFrame_"+id,true,false)
  var rects={}
  for f in picker.find_children("RestraintFrame_*","",true,false): rects[f.name]=f.get_global_rect()
  var refusals=picker._refusals
  var before=ui.game.export_snapshot()
  for i in 10:
   await t.move_mouse(frame.get_global_rect().get_center());await t.frames()
   var opened=picker.expanded==id
   var cards=picker.find_children("RestraintCard_*","",true,false)
   if not cards.is_empty(): await t.move_mouse(cards[cards.size()-1].get_global_rect().get_center());await t.frames()
   var kept=picker.expanded==id
   await t.move_mouse(Vector2(t.root.size)-Vector2(12,12));await t.frames()
   var closed=picker.expanded==""
   if not (opened and kept and closed and cards.size()==picker._layout.stacks[id].size()): faults.append("%s:mouse %d %s" % [scene,i,str([opened,kept,closed,cards.size()])]);break
  var moved=[]
  for f in picker.find_children("RestraintFrame_*","",true,false):
   if not f.get_global_rect().is_equal_approx(rects.get(f.name,Rect2())): moved.append(f.name)
  if not moved.is_empty() or not is_same(refusals,picker._refusals) or ui.game.export_snapshot()!=before: faults.append(scene+":moved or re-read "+str(moved))
  # Keyboard: Tab until the frame takes focus, then its cards follow; leaving closes.
  var walked=[]
  for i in picker.focus_order().size()+picker._layout.stacks[id].size()+1:
   await keys.tap(t,KEY_TAB)
   walked.append([String(picker.focus_id),String(picker.expanded)])
  var at=walked.map(func(w):return w[0]).find(id)
  var follow=at>=0 and at+picker._layout.stacks[id].size()<walked.size()
  if follow:
   for k in picker._layout.stacks[id].size(): follow=follow and walked[at+1+k][0]==String(picker._layout.stacks[id][k]) and walked[at+1+k][1]==id
   follow=follow and walked[at][1]==id and walked[at+1+picker._layout.stacks[id].size()][1]!=id
  if not follow: faults.append(scene+":tab "+str(walked))
  if scene=="fold":
   # Keyboard focus on a card, then a mouse pointer closes the overlay (see fold_back).
   for way in ["leave","press","gap"]:
    for step in ["tab","enter"]:
     var outcome=await fold_back.call(picker,way,step)
     if outcome.has(false): faults.append("fold:keyboard then %s %s %s" % [way,step,str(outcome)])
    # The Enter submitted: the next way and the card click below need the picker again.
    card=await arc_fixture(t,ARC_FOLDED)
    picker=await arc_open(t,card)
    if picker==null or picker._layout.stacks.is_empty(): break
   if picker==null or picker._layout.stacks.is_empty(): faults.append("fold:no picker after enter");continue
   # A press on the layer closes it deferred: when a pointer move pushed in the same frame (not
   # waited for) has already closed the overlay, or replaced it by another frame's (one outside its
   # stay area), that close changes neither the overlay nor the focus.
   var a=String(picker._layout.stacks.keys()[0])
   var others=picker._layout.stacks.keys().filter(func(h):return h!=a and picker._frames.has(h) and not Rect2(picker._layout.expand[a].stay).grow(0.5).has_point(Rect2(picker._layout.frames[h]).get_center()))
   var deferred=[]
   for target in ["",String(others[0]) if not others.is_empty() else "?"]:
    await t.move_mouse(picker._frames[a].get_global_rect().get_center())
    # Read before waiting: the closed layer is freed by then (a freed object equals null).
    var layer=picker.get_node_or_null("RestraintExpand")
    var opened=layer!=null
    var press=InputEventMouseButton.new();press.button_index=MOUSE_BUTTON_LEFT;press.pressed=true
    if opened: layer.gui_input.emit(press)
    motion_point(t,picker._frames[target].get_global_rect().get_center() if picker._frames.has(target) else Vector2(t.root.size)-Vector2(12,12))
    var focus=picker.focus_id
    var now=picker.expanded
    await t.frames()
    deferred.append([opened,now==target,picker.expanded==target,picker.focus_id==focus])
   if deferred.any(func(d):return d.has(false)): faults.append("fold:deferred close "+str(deferred))
   # The same deferred close after input of its own frame that started the leave (Enter on the
   # focused selectable host submits) or freed the picker (Escape closes it, keyboard focus on a
   # card): the leaving node keeps its overlay, and ui/main.gd::restraint_focus keeps the "" of the
   # close. Read by a call queued behind that close, so before the leave can end by itself.
   var same=[]
   for way in ["leave","close"]:
    if way=="close":
     card=await arc_fixture(t,ARC_FOLDED)
     picker=await arc_open(t,card)
    if not arc_alive(t,picker): same.append([way,false,"picker gone"]);continue
    await t.move_mouse(Vector2(t.root.size)-Vector2(12,12))
    # One lap of the frames reaches a frame with a stack (its overlay opens); close: one more Tab
    # its first card.
    var reached=func() -> bool: return picker._layout.stacks.has(picker.focus_id) if way=="leave" else picker._host_of.has(picker.focus_id)
    var bound=picker.focus_order().size()+1
    while not reached.call() and bound>0:
     await keys.tap(t,KEY_TAB);bound-=1
    var host=String(picker.focus_id) if way=="leave" else String(picker._host_of.get(picker.focus_id,""))
    var layer=picker.get_node_or_null("RestraintExpand")
    var ready=reached.call() and layer!=null and picker.expanded==host and (way=="close" or picker.frame_kind(host)=="open")
    var version=ui.game.state.version
    # [overlay kept, focus kept, the focus right after the input, queued for deletion by it]
    var seen=[]
    if ready:
     var press=InputEventMouseButton.new();press.button_index=MOUSE_BUTTON_LEFT;press.pressed=true
     layer.gui_input.emit(press)
     motion_key(t,KEY_ENTER if way=="leave" else KEY_ESCAPE)
     var focus=String(ui.restraint_focus)
     var freed=picker.is_queued_for_deletion()
     (func():seen.append_array([is_instance_valid(picker) and picker.expanded==host and picker.get_node_or_null("RestraintExpand")==layer,String(ui.restraint_focus)==focus,focus,freed])).call_deferred()
    await t.frames()
    var landed=seen.size()==4
    if way=="leave": same.append([way,ready,ui.game.state.version==version+1,landed and seen[0] and not seen[3]])
    else: same.append([way,ready,ui.game.state.version==version,landed and seen[3] and seen[2]=="" and seen[1] and String(ui.restraint_focus)==""])
   if same.any(func(s):return s.has(false)): faults.append("fold:same-frame close "+str(same))
   card=await arc_fixture(t,ARC_FOLDED)
   picker=await arc_open(t,card)
   if picker==null or picker._layout.stacks.is_empty(): faults.append("fold:no picker after same-frame close");continue
  # A click on a card submits once (the first selectable card, else none is asked).
  var open_cards=[]
  for sid in picker._layout.stacks:
   var sframe=picker.find_child("RestraintFrame_"+String(sid),true,false)
   if sframe==null: continue
   await t.move_mouse(sframe.get_global_rect().get_center());await t.frames()
   open_cards=picker.find_children("RestraintCard_*","",true,false).filter(func(c):return String(c.get_meta("frame_kind",""))=="open")
   if not open_cards.is_empty(): break
  if scene=="fold":
   var version=ui.game.state.version
   if open_cards.is_empty(): faults.append("fold:no open card")
   else:
    await t.click_control(open_cards[0]);await t.frames()
    if ui.game.state.version!=version+1: faults.append("fold:card click did not submit once")
  await arc_close(t)
 # Touch: hold opens, a tap outside only closes.
 var old_size=start_size
 await arc_viewport(t,true)
 var tcard=await arc_fixture(t,ARC_FOLDED)
 var tpicker=await arc_open(t,tcard)
 if tpicker!=null and not tpicker._layout.stacks.is_empty():
  var tid=String(tpicker._layout.stacks.keys()[0])
  var tframe=tpicker.find_child("RestraintFrame_"+tid,true,false)
  var point=tframe.get_global_rect().get_center()
  var tbefore=ui.game.export_snapshot()
  await touch.hold(t,point);await touch.finger(t,point,false)
  var held=tpicker.expanded==tid
  var outside=Vector2(t.root.size.x-20,t.root.size.y-20)
  await touch.tap_at(t,outside);await t.frames()
  var stayed=arc_alive(t,tpicker)
  if not held or not stayed or tpicker.expanded!="" or ui.game.export_snapshot()!=tbefore: faults.append("touch "+str([held,stayed,tpicker.expanded if stayed else "?"]))
  # A tap on the shown frame of an open overlay submits once at once.
  if stayed:
   await touch.hold(t,point);await touch.finger(t,point,false)
   var reheld=tpicker.expanded==tid
   var host_open=tpicker.frame_kind(tid)=="open"
   var tversion=ui.game.state.version
   await touch.tap_at(t,point);await t.frames()
   if not (reheld and host_open and ui.game.state.version==tversion+1): faults.append("touch:host tap "+str([reheld,host_open,ui.game.state.version-tversion]))
 else: faults.append("touch:no stack")
 await arc_close(t)
 # Touch: keyboard focus on a card, then a tap outside (see fold_back).
 tcard=await arc_fixture(t,ARC_FOLDED)
 tpicker=await arc_open(t,tcard)
 if tpicker!=null and not tpicker._layout.stacks.is_empty():
  for step in ["tab","enter"]:
   var outcome=await fold_back.call(tpicker,"touch",step)
   if outcome.has(false): faults.append("touch:keyboard then tap %s %s" % [step,str(outcome)])
 else: faults.append("touch:keyboard no stack")
 await arc_close(t)
 # Touch, one part full (the thigh's three points hold three pieces each: one outer layer over the
 # other eight): a drag inside the overlay past the tap threshold scrolls it, submits nothing and
 # keeps it open.
 var dcard=await arc_fixture(t,{"thigh":[1,2,3,4,5,6,7,8,9]},{"thigh":[1,0,0,0,0,0,0,0,0]})
 var dpicker=await arc_open(t,dcard)
 var dhost=""
 if dpicker!=null:
  for h in dpicker._layout.stacks:
   if dhost=="" or dpicker._layout.stacks[h].size()>dpicker._layout.stacks[dhost].size(): dhost=String(h)
 if dhost!="":
  var dpoint=dpicker._frames[dhost].get_global_rect().get_center()
  await touch.hold(t,dpoint);await touch.finger(t,dpoint,false)
  var scroller: ScrollContainer=dpicker.find_child("RestraintExpandView",true,false)
  var dbefore=ui.game.export_snapshot()
  if dpicker.expanded!=dhost or scroller==null: faults.append("touch drag:no scrolling overlay "+str([dpicker.expanded,scroller!=null,dpicker._layout.stacks[dhost].size(),ui.game.state.equipment.size()]))
  else:
   var view=scroller.get_global_rect()
   var from=scroller.scroll_vertical
   # Drag away from the end the view starts at.
   var sign=1.0 if from>0 else -1.0
   var grab=view.get_center()
   var reach=maxf(ui.touch_input.tap_threshold*3.0,view.size.y*0.4)
   await touch.finger(t,grab,true)
   for k in range(1,7): await touch.move(t,grab+Vector2(0,sign*reach*float(k)/6.0))
   await touch.finger(t,grab+Vector2(0,sign*reach),false);await t.frames()
   # The overlay may have closed (its view freed) when the drag did not scroll.
   var live=is_instance_valid(scroller)
   var dragged=[live and scroller.scroll_vertical!=from,ui.game.export_snapshot()==dbefore,is_instance_valid(dpicker) and dpicker.expanded==dhost]
   if dragged.has(false): faults.append("touch drag "+str(dragged+[from,scroller.scroll_vertical if live else -1]))
 else: faults.append("touch drag:no stack")
 await arc_close(t)
 ui.density_override=0.0;t.root.size=old_size;await t.frames(8)
 t.check(faults.is_empty(),"RESTRAINT EXPAND restraint_expand_overlay: hover, keyboard and touch open and close the overlay in place without re-reading refusals or moving frames; a card click submits once; a pointer close puts keyboard focus on a card back on its host frame: "+str(faults.slice(0,8)))

# A press outside the stay area of an open overlay (real input) only closes it, and the pointer
# presses reaching the picker after it in that same frame (pushed without waiting) act on nothing
# either: a second click queued in the same frame, a second finger landing with the first. Nearest
# counterexample: the same second click one frame later reaches the frame under it and submits
# once. Releases and lifts in that frame pass, so a press made before the close still ends: a right
# press held on the host frame and released in that frame ends that right click (the picker
# exits); finger A, still down from the hold that opened the overlay, lifts in the frame finger B's
# press on empty canvas closes it (B lifts one frame later), and the touch bridge sees that lift
# (else it keeps A down and eats the next tap), so the overlay stays closed past the hold time and
# the next plain tap on a selectable frame submits it once. The right release must reach the GUI
# and the lift the touch bridge: a rule passing only lifts fails the first, one passing only mouse
# releases the second. The release or lift of the closing pointer itself is not checked: with its
# press swallowed it acts on nothing, passed or not. The pointer rests on a selectable shown frame
# outside the stay area while Tab opens another frame's overlay, so no move closes it first; the
# hold runs under the touch grain, where no move opens an overlay.
static func restraint_close_swallow(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var touch=preload("res://tests/touch_ui_cases.gd")
 var start_size=t.root.size
 await arc_viewport(t,false)
 var faults=[]
 # The readings each way must give; the ways run in this order (the hold, last, switches to the
 # touch grain).
 var want={"click":[true,0],"finger":[true,0],"later":[false,1],"right":[false,0,true],"hold":[true,true,true,1,true]}
 for way in want:
  if way=="hold": await arc_viewport(t,true)
  var card=await arc_fixture(t,ARC_FOLDED)
  var picker=await arc_open(t,card)
  if picker==null: faults.append([way,"no picker"]);continue
  var order=picker.focus_order().filter(func(id):return picker._layout.stacks.has(id))
  var host=String(order[0]) if not order.is_empty() else ""
  var stay=Rect2(picker._layout.expand[host].stay).grow(0.5) if host!="" else Rect2()
  var spots=picker._frames.keys().filter(func(id):return String(id)!=host and picker.frame_kind(id)=="open" and not stay.intersects(Rect2(picker._layout.frames[id])))
  if spots.is_empty(): faults.append([way,"no spot",host]);continue
  var spot: Vector2=picker._frames[spots[0]].get_global_rect().get_center()
  var at: Vector2=picker._frames[host].get_global_rect().get_center()
  var empty=Vector2(t.root.size)-Vector2(12,12)
  var got: Array
  if way=="hold":
   await touch.hold(t,at)
   var opened=picker.expanded==host and ui.touch_input.finger==0 and ui.touch_input.held and not (picker.get_global_transform()*stay).has_point(empty)
   var was=ui.game.state.version
   motion_touch(t,empty,true,1);motion_touch(t,at,false,0)
   await t.frames()
   motion_touch(t,empty,false,1)
   await t.frames()
   var closed=arc_alive(t,picker) and picker.expanded=="" and ui.game.state.version==was
   await t.create_timer(0.56).timeout;await t.frames()
   var shut=arc_alive(t,picker) and picker.expanded==""
   await touch.finger(t,spot,true);motion_touch(t,spot,false,0)
   # Read as the lift lands: the submit starts the leave, which frees the picker.
   var picked=is_instance_valid(picker) and String(picker.chosen)==String(spots[0])
   await t.frames()
   got=[opened,closed,shut,ui.game.state.version-was,picked]
  else:
   await t.move_mouse(spot)
   var bound=picker.focus_order().size()+1
   while String(picker.focus_id)!=host and bound>0:
    await keys.tap(t,KEY_TAB);bound-=1
   if picker.expanded!=host: faults.append([way,"no overlay",host,picker.expanded]);continue
   var version=ui.game.state.version
   ui.touch_input.set_process(false)
   match way:
    "click": motion_click(t,spot);motion_click(t,spot)
    "finger":
     # The first finger, on empty canvas, closes the overlay; the second lands on the frame.
     motion_touch(t,empty,true,0);motion_touch(t,spot,true,1)
     await t.frames()
     motion_touch(t,empty,false,0);motion_touch(t,spot,false,1)
    "later":
     motion_click(t,spot)
     await t.root.get_tree().process_frame
     motion_click(t,spot)
    "right":
     # A right press held on the host frame (in the stay area); the left press on the frame
     # outside it and the right release land in one frame.
     await t.move_mouse(at);await t.mouse_button(at,MOUSE_BUTTON_RIGHT,true)
     motion_button(t,spot,MOUSE_BUTTON_LEFT,true);motion_button(t,at,MOUSE_BUTTON_RIGHT,false);motion_button(t,spot,MOUSE_BUTTON_LEFT,false)
   await t.frames()
   ui.touch_input.set_process(true)
   got=[arc_alive(t,picker) and picker.expanded=="",ui.game.state.version-version]
   # right: no picker left, so the exit is not a submit's leave or a rebuild.
   if way=="right": got.append(ui.find_child("RestraintPicker",true,false)==null)
  if got!=want[way]: faults.append([way]+got)
  await arc_close(t)
 ui.density_override=0.0;t.root.size=start_size;await t.frames(8)
 t.check(faults.is_empty(),"RESTRAINT EXPAND restraint_close_swallow: a press outside the stay area only closes the overlay, and a second click or finger in the same frame acts on nothing; one frame later a click submits once; a right release or a finger lift in that frame still ends its press: "+str(faults))

# Halfway through its length a part that eases out is past this share of its way (the cubic reads
# 0.875; an even pace, one half).
const EASED_HALF=0.8

# Motion: the entrance reaches its end state within ENTER_SECONDS and the overlay cards slide in within
# SLIDE_SECONDS+SLIDE_SPAN (ui/battle/battle_motion.gd), counted in process time (the sum of frame
# deltas, the clock the motion runs on) give or take two of the longest frames (the frame it starts
# in, and the frame the check resumes in before the picker steps), so a busy machine only widens
# the bound by its own frames; the order of the parts, how far each is at half its length and where
# it lands are read on injected steps (motion_steps). A rebuild during the entrance neither replays
# nor cuts it, one after it lands at once. A click during the entrance or the slide submits once at
# the final rects. Floating keeps every click rect and the layout leaders, moves each frame's art at
# most 3 px, reads no facts (the refusal reader, the view and the layout key stay untouched) and adds
# no node; the open overlay's frame and cards stay still. Reduced motion: the first frame is the end
# state, the overlay opens and closes in the same frame with nothing left over, nothing moves for 60
# frames and _process is off.
static func restraint_motion(t) -> void:
 var ui=t.ui
 const FLOAT_LIMIT=3.0
 var pieces=ARC_FOLDED
 var reduced=ui.display_settings.reduced_card_motion
 var start_size=t.root.size
 var faults=[]
 for coarse in [false,true]:
  await arc_viewport(t,coarse)
  ui.display_settings.reduced_card_motion=false
  # Entrance, measured from the release that opens the picker; one rebuild on its second frame.
  var card=await arc_fixture(t,pieces)
  var picker=await motion_open(t,card)
  if picker==null: faults.append("no picker coarse=%s" % coarse);continue
  var started=not motion_settled(picker)
  var alive=0.0;var longest=0.0;var frame=0
  var kept=true
  # Rebuilds during the entrance: a forced one, then a raised door rect handed in twice (the
  # second sync finds the same key); the entrance keeps its clock through all of them, so the forced
  # rebuild of the same layout draws its leaders where they were and none of them settles it.
  var door=[Rect2(803,280,735,42)]
  while not motion_settled(picker) and alive<1.0:
   await t.root.get_tree().process_frame
   var delta=ui.get_process_delta_time();alive+=delta;longest=maxf(longest,delta);frame+=1
   if frame==2:
    var shares={}
    for id in picker._delay: shares[id]=picker._reveal(id)
    picker._key=[];ui._body_overlay_sync()
    for id in shares:
     if not is_equal_approx(picker._reveal(id),shares[id]): kept=false
   if frame==3 or frame==4:
    var shifted: Dictionary=picker._data.duplicate();shifted.avoid=door;shifted.key=shifted.key+door
    picker.configure(ui,shifted)
   if frame>=2 and frame<=4 and alive<Motion.ENTER_SECONDS and not picker._entering: kept=false
  if not started or alive>Motion.ENTER_SECONDS+2.0*longest: faults.append("enter coarse=%s %s" % [coarse,str([started,alive,longest])])
  var landed=picker._frames.keys().all(func(id):return picker._frames[id].position==Rect2(picker._layout.frames[id]).position and picker._frames[id].get_node("RestraintFrameArt").scale==Vector2.ONE)
  if not kept or not landed or frame<4: faults.append("enter rebuilds coarse=%s %s" % [coarse,str([kept,landed,frame])])
  # A rebuild after the entrance lands at once.
  picker._key=[];ui._body_overlay_sync()
  if not motion_settled(picker): faults.append("rebuild replays coarse=%s" % coarse)
  # Floating: 60 frames.
  var rects={}
  for f in picker.find_children("RestraintFrame_*","",true,false): rects[f.name]=f.get_global_rect()
  var leaders=picker._layout.leaders.duplicate(true)
  var nodes=picker.find_children("*","",true,false).size()
  var reads=[0]
  var reader: Callable=picker._data.refusals_fn
  picker._data.refusals_fn=func():reads[0]+=1;return reader.call()
  var view=ui.view;var key=picker._key
  var moved=false;var far=0.0
  for i in 60:
   await t.root.get_tree().process_frame
   for f in picker.find_children("RestraintFrame_*","",true,false):
    var art: Control=f.get_node_or_null("RestraintFrameArt")
    if art==null: far=INF;break
    far=maxf(far,art.position.length());moved=moved or art.position!=Vector2.ZERO
    if not f.get_global_rect().is_equal_approx(rects.get(f.name,Rect2())): faults.append("rect moved "+f.name);break
  if not moved or far>FLOAT_LIMIT or picker._layout.leaders!=leaders or picker.find_children("*","",true,false).size()!=nodes or reads[0]!=0 or not is_same(view,ui.view) or picker._key!=key: faults.append("float coarse=%s %s" % [coarse,str([moved,far,reads[0],picker.find_children("*","",true,false).size(),nodes])])
  picker._data.refusals_fn=reader
  await arc_close(t)
  # A click during the entrance submits once at the final rect.
  card=await arc_fixture(t,pieces)
  picker=await motion_open(t,card)
  await t.root.get_tree().process_frame
  var open=picker.find_children("RestraintFrame_*","",true,false).filter(func(f):return String(f.get_meta("frame_kind",""))=="open") if picker!=null else []
  if open.is_empty(): faults.append("no open frame coarse=%s" % coarse)
  else:
   var version=ui.game.state.version
   var entering=not motion_settled(picker)
   motion_click(t,open[0].get_global_rect().get_center())
   await t.frames()
   if not entering or ui.game.state.version!=version+1: faults.append("enter click coarse=%s %s" % [coarse,str([entering,ui.game.state.version-version])])
  await arc_close(t)
  if coarse: continue
  # Mid-entrance exits: Escape, a right click on a frame, Tab then Enter. Each acts once, and no
  # picker node is left in the tree once the leave is over.
  for exit in ["escape","right","confirm"]:
   card=await arc_fixture(t,pieces)
   # The keyboard waits out the opening takeover lock; the entrance is opened after it.
   var waited=Time.get_ticks_msec()
   while ui._takeover_locked() and Time.get_ticks_msec()-waited<2000: await t.frames()
   picker=await motion_open(t,card)
   await t.root.get_tree().process_frame
   var before=ui.game.export_snapshot()
   var entering=picker!=null and not motion_settled(picker)
   if picker!=null:
    match exit:
     "escape": motion_key(t,KEY_ESCAPE)
     "right":
      var spot=picker.find_children("RestraintFrame_*","",true,false)[0].get_global_rect().get_center()
      for down in [true,false]:
       var event=InputEventMouseButton.new();event.position=spot;event.global_position=spot;event.button_index=MOUSE_BUTTON_RIGHT;event.pressed=down
       t.root.push_input(event,true)
     "confirm":
      # Tab lands on the first selectable frame of the focus order.
      var order: Array=picker.focus_order()
      var at=0
      while at<order.size() and picker.frame_kind(order[at])!="open": at+=1
      picker.focus_id=order[at-1] if at>0 else ""
      motion_key(t,KEY_TAB);motion_key(t,KEY_ENTER)
   var spent=0.0
   while spent<0.5:
    await t.root.get_tree().process_frame;spent+=ui.get_process_delta_time()
   var left=ui.find_children("RestraintPicker*","",true,false).size()
   var steps=ui.game.state.version-int(before.version)
   if not entering or left!=0 or is_instance_valid(picker) or steps!=(1 if exit=="confirm" else 0): faults.append("enter exit %s %s" % [exit,str([entering,left,is_instance_valid(picker),steps])])
   await arc_close(t)
  # Mid-entrance: reduced motion turned on lands at once with _process off and the art at rest;
  # turned off again _process resumes without replaying the entrance. A single 1 s frame (mid
  # entrance, then mid slide) reaches the end state with no value past it.
  card=await arc_fixture(t,pieces)
  picker=await motion_open(t,card)
  await t.root.get_tree().process_frame
  if picker==null: faults.append("toggle: no picker")
  else:
   var entering=not motion_settled(picker)
   ui.display_settings.reduced_card_motion=true;ui._body_overlay_sync()
   var arts=picker.find_children("RestraintFrameArt","",true,false)
   var off=motion_settled(picker) and not picker.is_processing() and arts.all(func(a):return a.position==Vector2.ZERO and a.scale==Vector2.ONE)
   ui.display_settings.reduced_card_motion=false;ui._body_overlay_sync()
   var on=motion_settled(picker) and picker.is_processing()
   if not (entering and off and on): faults.append("reduced toggle "+str([entering,off,on]))
  await arc_close(t)
  card=await arc_fixture(t,pieces)
  picker=await motion_open(t,card)
  await t.root.get_tree().process_frame
  if picker==null or picker._layout.stacks.is_empty(): faults.append("long frame: no picker")
  else:
   var entering=not motion_settled(picker)
   picker._process(1.0)
   var arts=picker.find_children("RestraintFrameArt","",true,false)
   var entered=motion_settled(picker) and arts.all(func(a):return a.scale==Vector2.ONE)
   motion_point(t,picker.find_child("RestraintFrame_"+String(picker._layout.stacks.keys()[0]),true,false).get_global_rect().get_center())
   var sliding=picker.expanded!="" and not motion_settled(picker)
   picker._process(1.0)
   var slid=motion_settled(picker) and picker._cards.values().all(func(c):return c.get_node("RestraintFrameArt").position==Vector2.ZERO)
   if not (entering and entered and sliding and slid): faults.append("long frame "+str([entering,entered,sliding,slid]))
  await arc_close(t)
 # Slide (mouse): opened by a pointer move, measured to the end state; a card click mid-slide
 # submits once; the open overlay's frame and cards do not float.
 await arc_viewport(t,false)
 faults.append_array(await motion_steps(t))
 for click in [false,true]:
  var card=await arc_fixture(t,pieces)
  var picker=await arc_open(t,card)
  if picker==null or picker._layout.stacks.is_empty(): faults.append("slide: no stack");continue
  var id=String(picker._layout.stacks.keys()[0])
  var host: Control=picker.find_child("RestraintFrame_"+id,true,false)
  motion_point(t,host.get_global_rect().get_center())
  var cards=picker.find_children("RestraintCard_*","",true,false)
  var sliding=picker.expanded==id and not motion_settled(picker)
  if click:
   var open=cards.filter(func(c):return String(c.get_meta("frame_kind",""))=="open")
   if open.is_empty(): faults.append("slide: no open card")
   else:
    var version=ui.game.state.version
    motion_click(t,open[0].get_global_rect().get_center())
    await t.frames()
    if not sliding or ui.game.state.version!=version+1: faults.append("slide click "+str([sliding,ui.game.state.version-version]))
   await arc_close(t);continue
  # Mid-slide the pointer leaves and comes back, then moves to another frame with a stack: at
  # every step at most one overlay layer (a child holding the cards) is in the tree.
  var layers=func():return picker.get_children().filter(func(c):return not String(c.name).begins_with("RestraintFrame_") and not c.find_children("RestraintCard_*","",true,false).is_empty()).size()
  var counts=[layers.call()]
  motion_point(t,Vector2(t.root.size)-Vector2(12,12));counts.append(layers.call())
  motion_point(t,host.get_global_rect().get_center());counts.append(layers.call())
  var other=picker._layout.stacks.keys().filter(func(s):return String(s)!=id)
  if not other.is_empty():
   motion_point(t,Vector2(t.root.size)-Vector2(12,12))
   motion_point(t,picker.find_child("RestraintFrame_"+String(other[0]),true,false).get_global_rect().get_center());counts.append(layers.call())
  if counts!=([1,0,1,1] if not other.is_empty() else [1,0,1]) or (not other.is_empty() and picker.expanded!=String(other[0])): faults.append("slide layers "+str([counts,picker.expanded]))
  await arc_close(t)
  picker=await arc_open(t,card)
  host=picker.find_child("RestraintFrame_"+id,true,false)
  motion_point(t,host.get_global_rect().get_center())
  cards=picker.find_children("RestraintCard_*","",true,false)
  sliding=picker.expanded==id and not motion_settled(picker)
  var alive=0.0;var longest=0.0
  while not motion_settled(picker) and alive<1.0:
   await t.root.get_tree().process_frame
   var delta=ui.get_process_delta_time();alive+=delta;longest=maxf(longest,delta)
  if not sliding or cards.is_empty() or alive>Motion.SLIDE_SECONDS+Motion.SLIDE_SPAN+2.0*longest: faults.append("slide "+str([sliding,cards.size(),alive,longest]))
  var still=true
  for i in 30:
   await t.root.get_tree().process_frame
   for node in [host]+cards: still=still and node.get_node_or_null("RestraintFrameArt")!=null and node.get_node("RestraintFrameArt").position==Vector2.ZERO
  if not still or picker.expanded!=id: faults.append("overlay floats")
  await arc_close(t)
 # Reduced motion, desktop and coarse: end state on the first frame, still for 60 frames.
 for coarse in [false,true]:
  await arc_viewport(t,coarse)
  ui.display_settings.reduced_card_motion=true
  var card=await arc_fixture(t,pieces)
  var picker=await motion_open(t,card)
  if picker==null: faults.append("reduced: no picker");continue
  var first=motion_settled(picker) and not picker.is_processing()
  var arts={}
  for f in picker.find_children("RestraintFrameArt","",true,false): arts[f]=[f.position,f.scale]
  if not coarse:
   var id=String(picker._layout.stacks.keys()[0]) if not picker._layout.stacks.is_empty() else ""
   if id!="":
    motion_point(t,picker.find_child("RestraintFrame_"+id,true,false).get_global_rect().get_center())
    first=first and picker.expanded==id and motion_settled(picker)
    for f in picker.find_children("RestraintFrameArt","",true,false): arts[f]=[f.position,f.scale]
  var still=true
  for i in 60:
   await t.root.get_tree().process_frame
   for f in arts: still=still and is_instance_valid(f) and [f.position,f.scale]==arts[f]
  if not first or not still or picker.is_processing(): faults.append("reduced coarse=%s %s" % [coarse,str([first,still,picker.is_processing()])])
  if not coarse:
   var opened=picker.expanded!=""
   motion_point(t,Vector2(t.root.size)-Vector2(12,12))
   if not opened or picker.expanded!="" or picker.get_node_or_null("RestraintFold")!=null or not motion_settled(picker): faults.append("reduced close "+str([opened,picker.expanded,picker.get_node_or_null("RestraintFold")!=null]))
  await arc_close(t)
 ui.display_settings.reduced_card_motion=reduced
 ui.density_override=0.0;t.root.size=start_size;await t.frames(8)
 t.check(faults.is_empty(),"RESTRAINT MOTION restraint_motion: entrance within ENTER_SECONDS and slide within SLIDE_SECONDS+SLIDE_SPAN, each part easing out in its order, a closed overlay folding back closed to input, clicks during them submit once, floating moves only the art, reduced motion is still: "+str(faults.slice(0,4)))

# The picker's motion on injected steps, all pushed within one frame (its own clock and tweens are
# stepped by hand, no wall clock). Entrance, on the first and the last row of a side: the leader is
# most of its way at half its length, the frame waits for it and overshoots a little, the stroke
# starts after the frame and lands with it. Slide: card i starts SLIDE_CARD_DELAY later than the one
# before, at most SLIDE_SPAN after the first, all equally long; a rebuild mid-slide keeps its clock.
# The fold is its own helper (motion_fold_steps). Returns the faults.
static func motion_steps(t) -> Array:
 var ui=t.ui
 var faults=[]
 var card=await arc_fixture(t,ARC_FOLDED)
 # The keyboard steps below need the opening takeover lock gone.
 var waited=Time.get_ticks_msec()
 while ui._takeover_locked() and Time.get_ticks_msec()-waited<2000: await t.frames()
 var picker=await motion_open(t,card)
 if picker==null or picker._layout.stacks.is_empty(): return ["steps: no picker"]
 picker.set_process(false)
 # Each frame's reading: [leader share, frame scale, stroke share].
 var read=func(id):return [picker._reveal(id),picker._frames[id].get_node("RestraintFrameArt").scale.x,picker._stroke(picker._frames[id]).reveal]
 var rows=picker._delay.keys()
 rows.sort_custom(func(a,b):return picker._delay[a]<picker._delay[b])
 var ends=maxf(Motion.ENTER_LEADER,maxf(Motion.ENTER_POP_AFTER+Motion.ENTER_POP,Motion.STROKE_AFTER+Motion.STROKE_SECONDS))
 if picker._delay[rows[0]]!=0.0 or not is_equal_approx(picker._delay[rows[-1]],Motion.ENTER_ROW_DELAY) or not is_equal_approx(Motion.ENTER_SECONDS,Motion.ENTER_ROW_DELAY+ends): faults.append("steps: rows "+str([picker._delay,Motion.ENTER_SECONDS]))
 # Moments from a row's start, each with what must hold there.
 var moments={
  "frame waits":[Motion.ENTER_POP_AFTER-0.001,func(r):return r[0]>0.0 and is_zero_approx(r[1]) and r[2]==0.0],
  "leader half":[Motion.ENTER_LEADER/2.0,func(r):return r[0]>EASED_HALF and r[0]<1.0],
  "stroke waits":[Motion.STROKE_AFTER-0.001,func(r):return r[1]>0.0 and r[2]==0.0],
  "leader lands":[Motion.ENTER_LEADER,func(r):return is_equal_approx(r[0],1.0) and r[1]<1.0],
  "frame half":[Motion.ENTER_POP_AFTER+Motion.ENTER_POP/2.0,func(r):return r[1]>EASED_HALF and r[1]<1.0],
  "stroke half":[Motion.STROKE_AFTER+Motion.STROKE_SECONDS/2.0,func(r):return r[2]>EASED_HALF and r[2]<1.0],
  "frame past":[Motion.ENTER_POP_AFTER+Motion.ENTER_POP*0.7,func(r):return r[1]>1.01 and r[1]<1.04],
  "row lands":[ends,func(r):return is_equal_approx(r[0],1.0) and is_equal_approx(r[1],1.0) and is_equal_approx(r[2],1.0)]}
 var stops=[]
 for id in [rows[0],rows[-1]]:
  for name in moments: stops.append([float(picker._delay[id])+moments[name][0],id,name])
 stops.sort_custom(func(a,b):return a[0]<b[0])
 for stop in stops:
  if stop==stops[-1] and motion_settled(picker): faults.append("steps: settled before the last row")
  picker._process(maxf(0.0,stop[0]-picker._clock))
  if not moments[stop[2]][1].call(read.call(stop[1])): faults.append("steps: %s at %.3f %s" % [stop[2],stop[0],str(read.call(stop[1]))])
 if not motion_settled(picker): faults.append("steps: not settled at ENTER_SECONDS")
 # Slide, on the frame with the longest stack.
 var host=""
 for id in picker._layout.stacks:
  if host=="" or picker._layout.stacks[id].size()>picker._layout.stacks[host].size(): host=String(id)
 var at_host: Vector2=picker._frames[host].get_global_rect().get_center()
 motion_point(t,at_host)
 var stacked: Array=picker._layout.stacks[host]
 var center: Vector2=Rect2(picker._layout.drawn[host]).get_center()
 # Share of card i's way from under the front frame of its host to its slot.
 var way=func(i):return 1.0-picker._cards[stacked[i]].get_node("RestraintFrameArt").position.length()/(center-Rect2(picker._layout.expand[host].cards[i]).get_center()).length()
 var last=stacked.size()-1
 var slides={
  "second waits":[Motion.SLIDE_CARD_DELAY-0.001,func():return way.call(0)>0.0 and is_zero_approx(way.call(1))],
  "last waits":[Motion.SLIDE_SPAN-0.001,func():return is_zero_approx(way.call(last))],
  "dim half":[Motion.DIM_FADE/2.0,func():return picker._dim()>EASED_HALF and picker._dim()<1.0],
  "first half":[Motion.SLIDE_SECONDS/2.0,func():return way.call(0)>EASED_HALF and way.call(0)<1.0],
  "last half":[Motion.SLIDE_SPAN+Motion.SLIDE_SECONDS/2.0,func():return way.call(last)>EASED_HALF and way.call(last)<1.0 and picker._dim()==1.0],
  "first lands":[Motion.SLIDE_SECONDS,func():return is_equal_approx(way.call(0),1.0) and way.call(last)<1.0 and not motion_settled(picker)],
  "last lands":[Motion.SLIDE_SECONDS+Motion.SLIDE_SPAN,func():return motion_settled(picker)]}
 if picker.expanded!=host or float(last)*Motion.SLIDE_CARD_DELAY<=Motion.SLIDE_SPAN: return faults+["steps: no long overlay "+str([picker.expanded,host,last])]
 for name in slides:
  picker._process(maxf(0.0,slides[name][0]-(picker._clock-picker._slide_from)))
  if not slides[name][1].call(): faults.append("steps: slide %s %s" % [name,str([way.call(0),way.call(1),way.call(last),picker._dim()])])
 # Fold: the pointer leaves the open overlay (its own helper below).
 faults.append_array(motion_fold_steps(t,picker,host,center))
 # A rebuild mid-slide of an overlay the keyboard focus holds open keeps the slide where it was; a
 # press then lands it.
 var guard=ui.game.state.equipment.size()+1
 while String(picker.focus_id)!=host and guard>0:
  motion_key(t,KEY_TAB);guard-=1
 picker._process(Motion.SLIDE_SECONDS/4.0)
 var slide_from=float(picker._slide_from)
 picker._key=[];ui._body_overlay_sync();picker.set_process(false)
 var kept=picker.expanded==host and picker._slide_from==slide_from and not motion_settled(picker)
 motion_key(t,KEY_SHIFT)
 if not kept or picker.expanded!=host or not motion_settled(picker): faults.append("steps: rebuild or press mid-slide "+str([kept,picker.expanded,slide_from,picker._slide_from]))
 await arc_close(t)
 # A press mid-entrance lands it at once and sends nothing by itself.
 card=await arc_fixture(t,ARC_FOLDED)
 picker=await motion_open(t,card)
 var version=ui.game.state.version
 var entering=picker!=null and not motion_settled(picker)
 motion_key(t,KEY_SHIFT)
 if not entering or not motion_settled(picker) or ui.game.state.version!=version: faults.append("steps: press mid-entrance "+str([entering,ui.game.state.version-version]))
 await arc_close(t)
 return faults

# Fold: closed at once and drawn by nothing that takes input, the cards end under their host while
# the dim fades. A press, reopening, or reduced motion turned on ends whatever is under way.
# Returns the faults.
static func motion_fold_steps(t, picker, host: String, center: Vector2) -> Array:
 var ui=t.ui
 var faults=[]
 var corner=Vector2(t.root.size)-Vector2(12,12)
 motion_point(t,corner)
 var fold=picker.get_node_or_null("RestraintFold")
 if picker.expanded!="" or fold==null or picker.get_node_or_null("RestraintExpand")!=null: return ["steps: no fold "+str([picker.expanded,fold!=null])]
 var parts=[fold]+fold.find_children("*","Control",true,false)
 var closed=parts.all(func(c):return c.mouse_filter==Control.MOUSE_FILTER_IGNORE and not c is BaseButton) and picker.get_child(picker.get_child_count()-1)==picker._frames[host]
 # Farthest card art from the centre of the host's front frame, and the strength of the dim.
 var spread=func():return fold.get_node("Pile").get_children().map(func(a):return (fold.get_node("Pile").position+a.position+a.size/2.0).distance_to(center)).max()
 var from=spread.call();var shade=fold.get_node("Shade")
 var folding: Tween=picker._folding;folding.pause()
 var fades=[shade.modulate.a]
 folding.custom_step(Motion.FOLD_SECONDS/2.0)
 var half=spread.call()/from;fades.append(shade.modulate.a)
 folding.custom_step(Motion.FOLD_SECONDS/2.0-0.002)
 var near=spread.call();fades.append(shade.modulate.a)
 folding.custom_step(0.01)
 if not closed or from<=100.0 or half>=1.0-EASED_HALF or half<=0.0 or near>=1.0 or fades[0]!=1.0 or fades[1]>=1.0-EASED_HALF or fades[1]<=0.0 or fades[2]>=0.01 or picker.get_node_or_null("RestraintFold")!=null or not motion_settled(picker): faults.append("steps: fold "+str([closed,from,half,near,fades]))
 # A second fold ends at once under each: the overlay opening again, a press, reduced motion.
 var at_host: Vector2=picker._frames[host].get_global_rect().get_center()
 for way_out in ["reopen","press","reduced"]:
  motion_point(t,at_host);motion_point(t,corner)
  var folds=picker.get_node_or_null("RestraintFold")!=null
  match way_out:
   "reopen": motion_point(t,at_host)
   "press": motion_key(t,KEY_SHIFT)
   "reduced": ui.display_settings.reduced_card_motion=true;ui._body_overlay_sync()
  if not folds or picker.get_node_or_null("RestraintFold")!=null or picker.expanded!=(host if way_out=="reopen" else ""): faults.append("steps: fold then %s %s" % [way_out,str([folds,picker.expanded])])
  ui.display_settings.reduced_card_motion=false;ui._body_overlay_sync();picker.set_process(false)
  motion_point(t,corner)
 return faults

# Opens the picker by a card click pushed without waiting, so the entrance is observed from its start.
static func motion_open(t, card: Dictionary):
 await t.close_information()
 await t.move_mouse(t.card_point(card.uid))
 motion_click(t,t.card_point(card.uid))
 return t.ui.find_child("RestraintPicker",true,false)

static func motion_click(t, point: Vector2) -> void:
 for down in [true,false]: motion_button(t,point,MOUSE_BUTTON_LEFT,down)

# One left or right mouse button event pushed without waiting, so several land in the same frame;
# its mask holds only that button while it is down, as ui/touch_input.gd::button builds them.
static func motion_button(t, point: Vector2, button: int, down: bool) -> void:
 var event=InputEventMouseButton.new();event.position=point;event.global_position=point;event.button_index=button;event.pressed=down
 event.button_mask=(MOUSE_BUTTON_MASK_LEFT if button==MOUSE_BUTTON_LEFT else MOUSE_BUTTON_MASK_RIGHT) if down else 0
 t.root.push_input(event,true)

static func motion_key(t, code: int) -> void:
 for down in [true,false]:
  var event=InputEventKey.new();event.keycode=code;event.pressed=down
  t.root.push_input(event,true)

static func motion_point(t, point: Vector2) -> void:
 var event=InputEventMouseMotion.new();event.position=point;event.global_position=point
 t.root.push_input(event,true)

# One screen touch of finger `index` pushed without waiting, so several land in the same frame.
static func motion_touch(t, point: Vector2, down: bool, index: int=0) -> void:
 var event=InputEventScreenTouch.new();event.index=index;event.position=point;event.pressed=down
 t.ui.get_viewport().push_input(event,true)

# Waits (bounded, process time) until the picker's motion reaches its end state, so checks that
# read drawn geometry see the final frames.
static func motion_rest(t, picker) -> void:
 var alive=0.0
 while is_instance_valid(picker) and not motion_settled(picker) and alive<1.0:
  await t.root.get_tree().process_frame;alive+=t.ui.get_process_delta_time()

# Every frame and card art at rest (scale 1 at its slot; floating aside) with leaders and strokes fully
# drawn, the overlay dim at full strength and no closed overlay still folding: the motion's end state.
static func motion_settled(picker) -> bool:
 if not is_instance_valid(picker) or not picker.has_method("_apply_motion"): return false
 for id in picker._frames:
  if is_instance_valid(picker._frames[id]) and (picker._frames[id].get_node("RestraintFrameArt").scale!=Vector2.ONE or picker._stroke(picker._frames[id]).reveal<1.0): return false
 for id in picker._cards:
  if is_instance_valid(picker._cards[id]) and picker._cards[id].get_node("RestraintFrameArt").position!=Vector2.ZERO: return false
 for id in picker._layout.get("leaders",{}):
  if picker._reveal(id)<1.0: return false
 return picker.get_node_or_null("RestraintFold")==null and (picker.expanded=="" or picker._dim()>=1.0)

# A real right click (press and release) on `control`.
static func right_click(t, control: Control) -> void:
 var point=control.get_global_rect().get_center()
 await t.move_mouse(point)
 await t.mouse_button(point,MOUSE_BUTTON_RIGHT,true);await t.mouse_button(point,MOUSE_BUTTON_RIGHT,false);await t.frames()

# Bodies of the detail checks: the spread body of the picker acceptance (one piece each on the
# wrist, ankle and thigh), a wide spread one (ten parts, one piece each: top and bottom rows on
# both sides, right frames near the canvas edge) and a column one (nine thigh pieces, all three
# thigh points full, and six calf pieces: fifteen fold; the thigh frame's eight stacked cards fit
# neither below nor above in one column, so the desktop mouse lays them out in two columns and
# touch scrolls them) and a lockpicks one (the column body plus an ankle and a foot piece: the feet
# frame below the thigh frame on the right side makes the thigh frame that side's upper row, its
# two-column overlay opening down with the second column's top cards beside the thigh ring and its
# leader); the folded body is ARC_FOLDED.
const DETAIL_BODIES={"acceptance":{"wrist":[8],"ankle":[6],"thigh":[9]},"wide":{"eyes":[7],"mouth":[6],"palm":[5],"upper_arm":[8],"forearm":[5],"wrist":[8],"thigh":[9],"calf":[6],"ankle":[6],"foot":[7]},"column":{"thigh":[9,8,7,6,5,4,3,2,1],"calf":[6,5,4,3,2,1]},"lockpicks":{"thigh":[9,8,7,6,5,4,3,2,1],"calf":[6,5,4,3,2,1],"ankle":[5],"foot":[5]}}

# Detail panel of a picker frame or overlay card (docs/spec/release-interface.md「脱缚选择界面」),
# read on the layout, never the floating art: every frame of the acceptance, wide and folded
# bodies hovered with the mouse, both characters, at 1920x1080, 1280x720 and the 2400x1080 grain,
# and of the column body at 1920x1080 (saved character) and at the 2400x1080 grain (both), and of the lockpicks body
# with lockpicks in hand at 1920x1080 (saved character); every
# card of the overlays the mouse opens on the desktop grain (the stacked pieces' reasons are the
# longest details), two columns among them; a touch hold on the acceptance wrist frame, on folded
# frames and on the column body's frames, and in an overlay that scrolls on its first and last card
# showing in the window; one keyboard focus. Faults (detail_faults): no panel; a panel over its
# anchor; over another card of the open overlay while a tried place (detail_tries) misses the
# anchor and every card; over the ring of its frame's part or its frame's leader (a card takes its
# host frame's) while a tried place is clear; with no clear place, over that ring while a tried
# place misses the anchor, every card and the ring.
# Positive examples: the acceptance body's left wrist frame at the 2400x1080 grain gets its panel
# at the first clear tried place that misses the played card; a mouse hover whose first clear tried
# place is the side toward the portrait gets its panel there, and one whose first clear tried place
# is past the whole spread away from the portrait (a second-column card's narrow panel: the
# lockpicks body with lockpicks in hand) gets its panel there (detail_toward). Independent of the tried places
# (detail_beside_spread): under the desktop mouse a first-column card of a two-column overlay with
# cards of its own column above and below it and no room on its side away from the portrait even
# flush with it gets its panel top aligned with it, one gap past the inner edge of the second
# column. Nearest counterexample: an enemy intent icon's panel keeps the place every other caller
# has (right of the anchor + 12, else left; clamped).
static func restraint_detail_clear(t) -> void:
 var ui=t.ui
 var Metrics=preload("res://ui/battle/battle_metrics.gd")
 var touch=preload("res://tests/touch_ui_cases.gd")
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var old_size=t.root.size;var saved=ui.selected_character
 var faults=[];var plain=[];var outer=[];var crowded=[];var toward=[];var past_away=[];var beside=[]
 var seen={"frames":0,"cards":0,"columns":0,"hold":0,"window":0,"focus":0,"longest":""}
 for port in [[Vector2i(1920,1080),false],[Vector2i(1280,720),false],[Vector2i(2400,1080),true]]:
  ui.density_override=Metrics.dp_per_logical(1080,405) if port[1] else Metrics.dp_per_logical(1080,0.0)
  t.root.size=port[0];ui.get_viewport().size_changed.emit();await t.frames(8)
  # Off every canvas (input points are canvas points): over no control, outside every stay area.
  var away=t.root.get_visible_rect().end+Vector2(60,60)
  for role in [saved,"witch"]:
   ui.selected_character=role
   for body in ["acceptance","wide","fold","column","lockpicks"]:
    # The column body only where its overlays take another shape: two columns under the desktop
    # mouse (1280x720 lays the canvas out as 1920x1080 does), a scrolling window under touch (both
    # characters: the witch's thigh window sits by the left edge, its first card's outer side full).
    if body=="column" and (port[0].x==1280 or not port[1] and role!=saved): continue
    # The lockpicks body with lockpicks in hand (every piece unlocked, so each row is refused with a
    # short reason), under the desktop mouse: a second-column card's panel is narrow enough to fit
    # past the whole spread away from the portrait, its only clear place (the thigh ring and leader
    # cover the places toward the portrait).
    if body=="lockpicks" and (port[1] or port[0].x==1280 or role!=saved): continue
    var cell="%dx%d/%s/%s" % [port[0].x,port[0].y,String(role),body]
    var card=await arc_fixture(t,ARC_FOLDED if body=="fold" else DETAIL_BODIES[body],{},5,"picks" if body=="lockpicks" else "strain")
    if body=="acceptance" and role==saved: plain.append(await detail_plain_place(t,cell))
    var picker=await arc_open(t,card)
    if picker==null: faults.append({"kind":"no picker","at":cell});continue
    for frame in picker.find_children("RestraintFrame_*","",true,false):
     if detail_gone(faults,frame,cell+" frame before its hover"): continue
     await t.move_mouse(away);await t.frames()
     await t.move_mouse(frame.get_global_rect().get_center());await t.frames()
     if detail_gone(faults,frame,cell+" frame by its hover"): continue
     var s=detail_scene(t,picker,frame)
     faults.append_array(detail_faults(t,picker,s,cell,crowded))
     detail_toward(t,picker,s,cell,toward,past_away)
     seen.frames+=1
     if port[1] and body=="acceptance" and role==saved and String(picker._frame(s.id).part)=="wrist":
      # The first clear place in the order that misses the played card (crossed only when no other
      # place is clear).
      var first=detail_first_clear(t,picker,s)
      outer.append([s.side=="left" and s.panel.has_area() and s.played.has_area() and not first.is_empty() and first[1] and s.panel.is_equal_approx(first[0]),s.panel,s.anchor,s.played])
     # The mouse opened this frame's overlay (desktop grain): every card, moved onto from the frame.
     for piece in (picker._layout.stacks.get(s.id,[]) if picker.expanded==s.id else []):
      var node=picker._cards.get(piece)
      if node==null: faults.append({"kind":"not shown","at":cell+" card "+String(piece)});continue
      await t.move_mouse(node.get_global_rect().get_center());await t.frames()
      if detail_gone(faults,node,cell+" card "+String(piece)+" by its hover"): continue
      var on_card=detail_scene(t,picker,node)
      faults.append_array(detail_faults(t,picker,on_card,cell,crowded))
      detail_toward(t,picker,on_card,cell,toward,past_away)
      seen.cards+=1
      if int(picker._layout.expand[s.id].cols)==2:
       seen.columns+=1
       beside.append_array(detail_beside_spread(picker,s.id,String(piece),on_card,cell))
      var text=String(preload("res://ui/battle/detail_hint.gd").entry(node).detail)
      if text.length()>seen.longest.length(): seen.longest=text
    await t.move_mouse(away);await t.frames()
    # Touch, coarse grain: a hold on the acceptance wrist frame and on each folded or column frame
    # (its overlay opens with the details).
    if port[1] and (role==saved or body=="column") and body!="wide":
     for frame in picker.find_children("RestraintFrame_*","",true,false):
      if detail_gone(faults,frame,cell+" hold: frame before its hold"): continue
      var id=String(frame.name).trim_prefix("RestraintFrame_")
      if body=="acceptance" and String(picker._frame(id).part)!="wrist": continue
      var at=frame.get_global_rect().get_center()
      await touch.hold(t,at)
      if detail_gone(faults,frame,cell+" hold: frame by its hold"): continue
      faults.append_array(detail_faults(t,picker,detail_scene(t,picker,frame),cell+" hold",crowded))
      seen.hold+=1
      await touch.finger(t,at,false)
      # The overlay the hold opened scrolls: a hold on its first and on its last card showing in the
      # window (detail_window_ends).
      for end in detail_window_ends(picker):
       await touch.hold(t,end[1])
       if detail_gone(faults,end[0],cell+" hold: window card by its hold"): continue
       faults.append_array(detail_faults(t,picker,detail_scene(t,picker,end[0]),cell+" hold",crowded))
       seen.window+=1
       await touch.finger(t,end[1],false)
      # A tap off the canvas only closes the overlay the hold opened (the next hold then reaches its
      # frame instead of closing it).
      if picker.expanded!="": await touch.tap_at(t,away)
    # Keyboard: Tab onto a frame shows its details as a hover does.
    if not port[1] and port[0].x==1920 and role==saved and body=="acceptance":
     await keys.tap(t,KEY_TAB);await t.frames()
     var focused=picker._node(picker.focus_id)
     if focused==null: faults.append({"kind":"no frame focused","at":cell+" focus"})
     else: faults.append_array(detail_faults(t,picker,detail_scene(t,picker,focused),cell+" focus",crowded));seen.focus+=1
    await arc_close(t)
 ui.selected_character=saved
 ui.density_override=0.0;t.root.size=old_size;await t.frames(8)
 ui.render();await t.frames()
 # Hovers where no tried place is clear (the panel then touches only the leader, the ring when every
 # tried place off the anchor and the cards touches it too, or a card when no tried place misses the
 # cards).
 print("RESTRAINT DETAIL crowded hovers (no clear place among the tried ones): %d %s" % [crowded.size(),str(crowded.map(func(f):return detail_note(f)))])
 var over_anchor=faults.filter(func(f):return f.kind=="over its anchor").size()
 var over_card=faults.filter(func(f):return f.kind=="over another card").size()
 t.check(faults.is_empty() and seen.frames>0 and seen.cards>0 and seen.columns>0 and seen.hold>=2 and seen.window>=2 and seen.focus==1,"RESTRAINT DETAIL restraint_detail_clear: hovering, holding or focusing a frame or overlay card never puts the detail panel over the anchor, over another card while a tried place misses the cards, over its ring or leader while a tried place is clear, or over its ring while a tried place misses the anchor, the cards and the ring (three viewports, both characters, spread and folded, two columns, a scrolling window): "+str([faults.size(),"over anchor",over_anchor,"over card",over_card,faults.slice(0,40).map(func(f):return detail_note(f)),seen]))
 t.check(outer.size()==1 and outer[0][0],"RESTRAINT DETAIL restraint_detail_clear: the acceptance body's left wrist frame at the 2400x1080 grain gets its panel at the first clear tried place (detail_tries order) that misses the played card: "+str(outer))
 t.check(not toward.is_empty() and toward.all(func(p):return p[0]),"RESTRAINT DETAIL restraint_detail_clear: a mouse hover whose first clear tried place is the side toward the portrait gets its panel there (not past the overlay): "+str([toward.size(),toward.filter(func(p):return not p[0]).slice(0,6)]))
 t.check(not past_away.is_empty() and past_away.all(func(p):return p[0]),"RESTRAINT DETAIL restraint_detail_clear: a mouse hover whose first clear tried place is past the whole spread away from the portrait (a second-column card, the lockpicks body with lockpicks in hand) gets its panel there: "+str([past_away.size(),past_away.filter(func(p):return not p[0]).slice(0,6)]))
 t.check(not beside.is_empty() and beside.all(func(p):return p[0]),"RESTRAINT DETAIL restraint_detail_clear: a first-column card of a desktop two-column overlay with cards of its own column above and below it and no room on its side away from the portrait gets its panel top aligned with it, one gap past the second column's inner edge (layout rects, not the tried places): "+str([beside.size(),beside.filter(func(p):return not p[0]).slice(0,6)]))
 t.check(plain.size()==3 and plain.all(func(p):return p.size()==4 and p[1]),"RESTRAINT DETAIL restraint_detail_clear: nearest counterexample: an enemy intent icon's panel keeps the place every other caller has: "+str(plain))

# One hover of a picker frame or overlay card `node`, read once (layout rects): its name, id, host
# frame (a card's is the frame it stacks behind) and that frame's side; its anchor; whether its
# detail panel shows, and that panel (empty when not); the played card (empty when none); the
# places the order tries for the panel (detail_tries; none when no panel shows).
static func detail_scene(t, picker, node: Control) -> Dictionary:
 var ui=t.ui
 var into=ui.layout.get_global_transform().affine_inverse()
 var label=String(node.name)
 var card=label.begins_with("RestraintCard_")
 var id=label.trim_prefix("RestraintCard_") if card else label.trim_prefix("RestraintFrame_")
 var host=String(picker._host_of.get(id,id)) if card else id
 var popup=ui.term_popup
 var shown=is_instance_valid(popup) and ui.term_anchor==node and popup.is_visible_in_tree()
 var pick=ui.find_child("RestraintPickCard",true,false)
 var s={"label":label,"card":card,"id":id,"host":host,"side":String(picker._layout.side.get(host,"")),"anchor":into*node.get_global_rect(),"shown":shown,"panel":Rect2(popup.position,popup.size) if shown else Rect2(),"played":into*pick.get_global_rect() if pick!=null else Rect2()}
 s["tries"]=detail_tries(picker,s.anchor,s.panel.size,s.side) if shown else []
 return s

# The faults of the hover `s` (detail_scene; `cell` names the viewport, character and body): no
# panel; a panel over its anchor; over another card while a tried place misses the anchor and every
# card; any other cover while a tried place is clear; with no clear try, over the ring while a tried
# place misses the anchor, every card and the ring (the ring outranks the leader). Any other covered
# panel with no clear try goes to `crowded` instead. Each entry is {kind, at}, a cover's also with
# its hits (detail_hits), the panel and the place that was on offer.
static func detail_faults(t, picker, s: Dictionary, cell: String, crowded: Array) -> Array:
 var at=cell+" "+s.label
 if not s.shown: return [{"kind":"no panel","at":at}]
 var hits=detail_hits(t,picker,s,s.panel)
 if hits.is_empty(): return []
 var f={"at":at,"hits":hits,"panel":s.panel}
 var kinds=hits.map(func(h):return h[0])
 if kinds.has("anchor"):
  f["kind"]="over its anchor"
  return [f]
 if kinds.has("card"):
  for r in s.tries:
   var near=detail_hits(t,picker,s,r).map(func(h):return h[0])
   if not near.has("anchor") and not near.has("card"):
    f["kind"]="over another card";f["place"]=r
    return [f]
 var first=detail_first_clear(t,picker,s)
 if first.is_empty():
  if kinds.has("ring"):
   for r in s.tries:
    var near=detail_hits(t,picker,s,r).map(func(h):return h[0])
    if not near.has("anchor") and not near.has("card") and not near.has("ring"):
     f["kind"]="over its ring";f["place"]=r
     return [f]
  f["kind"]="crowded";crowded.append(f)
  return []
 f["kind"]="covered while a place is clear";f["place"]=first[0]
 return [f]

# What `panel` (a layout rect) covers for the hover `s` (detail_scene), as [kind, amount] pairs in
# this order: "anchor"; "ring" (its frame's part at the widest pulse); "leader" (its frame's, a card
# taking its host frame's; amount: its length inside the panel, detail_inside); "card" (each open
# overlay card other than the node; while the overlay scrolls, its window, which also holds the node,
# as ui/battle/restraint_picker.gd::_detail_place hands it in). Rect kinds carry the shared area.
# Empty when clear.
static func detail_hits(t, picker, s: Dictionary, panel: Rect2) -> Array:
 var Layout=preload("res://ui/battle/callout_layout.gd")
 var Picker=preload("res://ui/battle/restraint_picker.gd")
 var lay: Dictionary=picker._layout
 var radius=Layout.RING_OUTER*float(t.ui.battle_regions.get("hit",56))*(1.0+Picker.PULSE_DEPTH)
 var center: Vector2=lay.rings.get(String(picker._frame(s.host).part),Vector2.ZERO)
 var hits=[]
 for named in [["anchor",s.anchor],["ring",Rect2(center-Vector2(radius,radius),Vector2(radius,radius)*2.0)]]:
  if panel.intersects(named[1]): hits.append([named[0],panel.intersection(named[1]).get_area()])
 var leader: Array=lay.leaders.get(s.host,[])
 var crossed=false
 for k in range(1,leader.size()): crossed=crossed or Layout.seg_rect(leader[k-1],leader[k],panel)
 if crossed: hits.append(["leader",detail_inside(leader,panel)])
 if picker.expanded!="":
  var g: Dictionary=lay.expand[picker.expanded]
  var scroll=bool(g.scroll)
  var own=lay.stacks[picker.expanded].find(s.id) if s.card and not scroll else -1
  var rects: Array=[g.view] if scroll else g.cards
  for i in rects.size():
   if i!=own and panel.intersects(rects[i]): hits.append(["card",panel.intersection(rects[i]).get_area()])
 return hits

# Length of the polyline `points` inside `r`, by the engine's polyline-polygon intersection (the
# test's own measure; only the messages read it).
static func detail_inside(points: Array, r: Rect2) -> float:
 var box=PackedVector2Array([r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)])
 var length=0.0
 for part in Geometry2D.intersect_polyline_with_polygon(PackedVector2Array(points),box):
  for k in range(1,part.size()): length+=part[k-1].distance_to(part[k])
 return length

# The places the detail order tries beside `anchor` (layout rects), in order: the side away from
# the portrait (`side`, top aligned), below, above (aligned with the anchor's edge on that side),
# the side toward the portrait (top aligned); with an overlay open, past its whole spread (the
# shown frame and every card, the window when it scrolls) toward the portrait, then away from it
# (both top aligned with the anchor). Each 12 px off and clamped (detail_clamp).
static func detail_tries(picker, anchor: Rect2, size: Vector2, side: String) -> Array:
 var left=side=="left"
 var top=anchor.position.y
 var edge=anchor.position.x if left else anchor.end.x-size.x
 var spots=[Vector2(anchor.position.x-12-size.x if left else anchor.end.x+12,top),Vector2(edge,anchor.end.y+12),Vector2(edge,top-12-size.y),Vector2(anchor.end.x+12 if left else anchor.position.x-12-size.x,top)]
 if picker.expanded!="":
  var lay: Dictionary=picker._layout
  var g: Dictionary=lay.expand[picker.expanded]
  var spread=Rect2(lay.frames[picker.expanded])
  for r in ([g.view] if bool(g.scroll) else g.cards): spread=spread.merge(r)
  spots.append(Vector2(spread.end.x+12 if left else spread.position.x-12-size.x,top))
  spots.append(Vector2(spread.position.x-12-size.x if left else spread.end.x+12,top))
 var out=[]
 for at in spots: out.append(Rect2(detail_clamp(at.x,at.y,size),size))
 return out

# The range every detail panel's top-left is clamped to (x 20..1580, y 74..886 less the panel),
# the test's own copy for detail_tries and detail_plain_place.
static func detail_clamp(x: float, y: float, size: Vector2) -> Vector2:
 return Vector2(clampf(x,20,maxf(20,1580-size.x)),clampf(y,74,maxf(74,886-size.y)))

# The place the order owes the hover `s` (detail_scene) among its clear tries (detail_hits empty):
# the first that misses the played card, else the first. Returns [that place, whether it misses
# the played card]; empty when no try is clear.
static func detail_first_clear(t, picker, s: Dictionary) -> Array:
 var clear=s.tries.filter(func(r):return detail_hits(t,picker,s,r).is_empty())
 var off=clear.filter(func(r):return not r.intersects(s.played))
 if not off.is_empty(): return [off[0],true]
 return [] if clear.is_empty() else [clear[0],false]

# Positive examples of the side toward the portrait and of the place past the spread away from it:
# when the place the order owes the hover `s` (detail_first_clear) is the one toward the portrait
# (the fourth of detail_tries), `toward` gets [panel there, cell, name, panel, that place]; when it
# is past the spread away from the portrait (the sixth, no earlier try at the same place),
# `past_away` gets the same.
static func detail_toward(t, picker, s: Dictionary, cell: String, toward: Array, past_away: Array) -> void:
 if not s.shown: return
 var first=detail_first_clear(t,picker,s)
 if first.is_empty(): return
 if first[0]==s.tries[3]: toward.append([s.panel.is_equal_approx(first[0]),cell,s.label,s.panel,first[0]])
 elif s.tries.find(first[0])==5: past_away.append([s.panel.is_equal_approx(first[0]),cell,s.label,s.panel,first[0]])

# The expectation of a hover `s` (detail_scene) on card `piece` of the two-column overlay of frame
# `host` that does not go through detail_tries, read on the layout rects: when the card sits in the
# first column (the one aligned with the frame) with a card of that column right above and right
# below it, and its panel cannot fit on its side away from the portrait inside the clamp range
# (x 20..1580) even flush with it (so the clamped place there covers it), every place beside it but
# the one past the whole spread toward the portrait covers it or another card, so its panel is top
# aligned with it and 12 px past the second column's inner edge. A panel that fits flush there but
# not 12 px off clamps to 0..12 px clear of the card, the first place tried, so that case is left
# out. Returns [[met, cell, name, panel, that edge]] for such a card, else [].
static func detail_beside_spread(picker, host: String, piece: String, s: Dictionary, cell: String) -> Array:
 var g: Dictionary=picker._layout.expand[host]
 var cards: Array=g.cards
 var i=picker._layout.stacks[host].find(piece)
 if i<0 or not s.shown: return []
 var own: Rect2=cards[i]
 var x0=Rect2(cards[0]).position.x
 var column=cards.filter(func(r):return absf(Rect2(r).position.x-x0)<1.0)
 var row=column.find(own)
 if absf(own.position.x-x0)>=1.0 or row<=0 or row>=column.size()-1: return []
 var left=s.side=="left"
 if (own.position.x-s.panel.size.x>=20) if left else (own.end.x+s.panel.size.x<=1580): return []
 var inner=-INF if left else INF
 for r in cards: inner=maxf(inner,Rect2(r).end.x) if left else minf(inner,Rect2(r).position.x)
 var x=inner+12 if left else inner-12-s.panel.size.x
 return [[is_equal_approx(s.panel.position.x,x) and is_equal_approx(s.panel.position.y,own.position.y),cell,s.label,s.panel,inner]]

# The first and the last card showing in the open overlay's scrolling window, each as [node, the
# middle of its part inside the window] (a point to hold); none when no overlay scrolls.
static func detail_window_ends(picker) -> Array:
 var view=picker.find_child("RestraintExpandView",true,false)
 if picker.expanded=="" or view==null: return []
 var shown=[]
 for piece in picker._layout.stacks[picker.expanded]:
  var node=picker._cards.get(piece)
  if node==null: continue
  var part: Rect2=node.get_global_rect().intersection(view.get_global_rect())
  if part.has_area(): shown.append([node,part.get_center()])
 return shown if shown.size()<=1 else [shown[0],shown[shown.size()-1]]

# A frame or card freed by a rebuild is a fault of its own, so a mutation reads red instead of
# ending the sweep in a script error: true, with the fault, when `node` is gone. `node` stays
# untyped (a freed object passed to a typed parameter is that script error).
static func detail_gone(faults: Array, node, at: String) -> bool:
 if is_instance_valid(node): return false
 faults.append({"kind":"freed","at":at})
 return true

# A fault or crowded hover (detail_faults) as text, for the messages only.
static func detail_note(f: Dictionary) -> String:
 var text="%s: %s" % [f.at,f.kind]
 if f.has("hits"): text+=" %s panel=%s" % [str(f.hits.map(func(h):return ("%s %.1f" if h[0]=="leader" else "%s %.0f") % h)),str(f.panel)]
 if f.has("place"): text+=" place=%s" % str(f.place)
 return text

# An enemy intent icon's panel (another caller of ui/main.gd::_show_term, handing in no place):
# [cell, at the place it always had, its position, that place].
static func detail_plain_place(t, cell: String) -> Array:
 var ui=t.ui
 var icon: Control=null
 for node in ui.find_children("IntentIcon_*","",true,false):
  if node is Control and node.is_visible_in_tree(): icon=node;break
 if icon==null: return [cell,"no intent icon"]
 await t.move_mouse(icon.get_global_rect().get_center());await t.frames()
 var popup=ui.term_popup
 if not is_instance_valid(popup) or ui.term_anchor!=icon: return [cell,"no panel"]
 var a=ui.layout.get_global_transform().affine_inverse()*icon.get_global_rect()
 var w=popup.size.x;var h=popup.size.y
 var x=a.end.x+12
 if x+w>1580: x=a.position.x-w-12
 var want=detail_clamp(x,a.position.y,Vector2(w,h))
 var at=popup.position
 await t.move_mouse(t.root.get_visible_rect().end+Vector2(60,60));await t.frames()
 return [cell,at.is_equal_approx(want),at,want]
