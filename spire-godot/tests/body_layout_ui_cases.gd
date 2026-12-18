extends RefCounted
const Pointer=preload("res://tests/target_sidebar_ui_cases.gd")
const Queries=preload("res://ui/target_queries.gd")
const BattleMetrics=preload("res://ui/battle/battle_metrics.gd")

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
 t.check(ui.find_child("EquipmentDetails",true,false)==null,"BODY compact sidebar starts without large details overlay")
 await t.capture("ui-83-portrait-equipment-sidebar.png")
 var before=ui.game.export_snapshot()
 await t.inspect_body("toes")
 var selected_style=ui.body_buttons.toes.get_theme_stylebox("normal")
 var idle_style=ui.body_buttons.ankle.get_theme_stylebox("normal")
 t.check(selected_style.bg_color!=idle_style.bg_color and selected_style.border_width_left>idle_style.border_width_left,"BODY selected subslot retains a visible marker without mouse hover")
 await t.inspect_body("ankle")
 t.check(ui.body_buttons.ankle.get_theme_stylebox("normal").border_width_left>ui.body_buttons.toes.get_theme_stylebox("normal").border_width_left and ui.game.export_snapshot()==before,"BODY inspection moves the selection marker and preserves gameplay")
 await t.inspect_body("toes")
 t.check(ui.game.export_snapshot()==before and t.visible_text(ui.find_child("EquipmentDetails",true,false)).contains("脚趾"),"BODY inspecting lowest free slot spends no resources or turn")
 await Pointer.press(t,ui.find_child("CloseEquipmentDetails",true,false))
 t.check(ui.find_child("EquipmentDetails",true,false)==null and ui.view.body_groups.size()==14,"BODY closing details preserves all body targets")
 await t.start_practice("Practice_head_harness")
 before=ui.game.export_snapshot()
 await t.inspect_body("eyes")
 t.check(ui.game.export_snapshot()==before and t.visible_text(ui.find_child("EquipmentDetails",true,false)).contains("眼罩"),"BODY head details show actual equipment without action")
 var cards=ui.find_child("EquipmentDetails",true,false).find_children("EquipmentCard_*","PanelContainer",true,false)
 t.check(cards.size()==2 and cards[0].get_parent() is GridContainer and cards[0].get_parent().columns==1,"BODY masks use one readable vertical layer sequence")
 var outer=ui._body_at("eyes").sections[0].equipment[0]
 var meter=ui.body_buttons.eyes.get_node("BodyDurability")
 t.check(is_equal_approx(meter.value,outer.durability) and is_equal_approx(meter.max_value,outer.maximum) and meter.mouse_filter==Control.MOUSE_FILTER_IGNORE,"BODY sidebar meter reflects the outer equipment without intercepting clicks")
 var art=cards[0].find_child("EquipmentArtwork",true,false)
 t.check(art!=null and art.size.x>=96 and art.stretch_mode==TextureRect.STRETCH_KEEP_ASPECT_CENTERED,"BODY artwork leads the compact tile at its original aspect ratio")
 var first_rect=cards[0].get_global_rect()
 var second_rect=cards[1].get_global_rect()
 t.check(first_rect.end.y<=second_rect.position.y and is_equal_approx(first_rect.position.x,second_rect.position.x),"BODY layer rows follow vertically without overlap")
 var toggle=cards[0].find_child("EquipmentCardDetailsToggle",true,false)
 t.check(cards.all(func(card):return card.find_child("EquipmentActions",true,false).get_child_count()==0),"BODY collapsed equipment does not build hidden action trees")
 await Pointer.press(t,toggle)
 t.check(toggle.tooltip_text.contains("收起") and cards[0].find_child("EquipmentActions",true,false).visible and ui.game.export_snapshot()==before,"BODY expanding equipment reveals methods without state changes")
 var action_panel=cards[0].find_child("EquipmentActions",true,false)
 var retained_children=action_panel.get_children()
 toggle.pressed.emit();toggle.pressed.emit();await t.frames()
 t.check(action_panel.get_children()==retained_children and ui.game.export_snapshot()==before,"BODY reopening details reuses their controls without duplicating actions or spending resources")
 await Pointer.press(t,toggle)
 t.check(toggle.tooltip_text.contains("查看") and not t.visible_text(cards[0]).contains("视觉受阻") and ui.game.export_snapshot()==before,"BODY closing card details stays local and preserves gameplay")
 await t.capture("ui-84-body-equipment-details.png")
 var uid=ui.view.hand.filter(func(c):return c.type=="slip")[0].uid
 var held=t.card_point(uid)
 await t.lift(held)
 t.check(ui.find_child("EquipmentPortrait",true,false).is_visible_in_tree(),"BODY existing portrait stays visible while dragging to equipment")
 await t.capture("ui-85-body-card-drop.png")
 await t.move_mouse(Vector2(1100,90),true)
 await t.mouse_button(Vector2(1100,90),MOUSE_BUTTON_LEFT,false)
 t.check(ui.game.export_snapshot()==before,"BODY cancelling drag out of target spends nothing")
 await t.start_practice("Practice_jacket")
 await t.inspect_body("hands")
 var detail=ui.find_child("EquipmentDetails",true,false)
 cards=detail.find_children("EquipmentCard_*","PanelContainer",true,false)
 t.check(cards.size()==1 and t.visible_text(cards[0]).contains("左手掌、右手掌"),"BODY shared jacket appears once with both palm locations")
 t.check(cards[0].size.x>detail.size.x*0.8 and detail.size.x<=preload("res://ui/battle/body_overlay.gd").DETAIL_WIDTH and cards[0].get_parent().columns==1,"BODY single card uses available width instead of leaving an empty column")
 t.check(cards[0].find_child("EquipmentActions",true,false).visible,"BODY shared physical equipment opens actions once despite covering several subslots")
 await t.capture("ui-109-compact-jacket-card.png")
 ui.game=preload("res://tests/game_fixture.gd").new(42)
 ui.game.add_fixture("palm",4)
 ui.game.add_fixture("fingers",4)
 ui.render();await t.frames();await t.inspect_body("hands")
 detail=ui.find_child("EquipmentDetails",true,false)
 cards=detail.find_children("EquipmentCard_*","PanelContainer",true,false)
 t.check(cards.size()==2 and cards[0].get_parent()==cards[1].get_parent() and cards[0].position.y<cards[1].position.y,"BODY different hand subslots keep separate labeled rows")
 t.check(t.visible_text(cards[0]).contains("手掌") and t.visible_text(cards[1]).contains("手指"),"BODY packed cards retain their exact subslot labels")
 await t.capture("ui-110-compact-cross-slot-cards.png")
 await shared_hand_target(t)
 await selection_focus(t)
 await single_click_play(t)
 await release_preview(t)
 await adaptive_regions(t)
 await portrait_resize(t)
 await applied_regions(t)
 await portrait_zoom(t)
 await card_overlay(t)
 await card_menu_pick(t)
 await drag_overlay(t)
 await hero_scope(t)
 await bind_pick_overlay(t)
 await restraint_pick_entry(t)
 restraint_callout_layout(t)
 restraint_durability_stroke(t)
 if "ui-compact-glove-art.png" in t.screenshots:
  await t.start_practice("StartShortGlovePractice")
  await t.inspect_body("upper_arm")
  await t.move_mouse(Vector2(1080,82))
  await capture_panel(t,"ui-compact-glove-art.png")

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
 t.check(ui.find_child("BodyOverlay",true,false)!=null,"PORTRAIT shortened column still opens the body overlay")
 await Pointer.press(t,ui.find_child("CloseEquipmentDetails",true,false))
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
 await t.inspect_body("special_1")
 t.check(ui._body_overlay_region()=="region_intimate","BODY nipple inspection opens genital region")
 ui.restart(42);await t.frames()

# Browse mode of the body overlay: real portrait entry, B, Esc, Android back, touch, redraw.
static func portrait_zoom(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 ui.restart(42);await t.frames()
 var panel=ui.layout.body
 var portrait=panel.get_node("Canvas/EquipmentPortrait")
 var entry=panel.get_node("Canvas/BodyPlus")
 var compact=panel.get_global_rect()
 var before=ui.game.export_snapshot()
 t.check(entry.get_global_rect().size.y>=56 and entry.get_global_rect().size.x>=56,"PORTRAIT + entry meets the hit floor")
 await Pointer.press(t,entry)
 var overlay=ui.find_child("BodyOverlay",true,false)
 var area: Rect2=ui._body_overlay_area()
 t.check(overlay!=null and ui.show_body and overlay.get_global_rect()==area and overlay.get_global_rect().encloses(ui.layout.hero.get_global_rect()),"PORTRAIT pointer opens the overlay over the battle stage")
 var parts_column=overlay.find_children("BodyRegionContent_*","ScrollContainer",true,false)
 t.check(parts_column.size()==1 and not parts_column[0].get_global_rect().intersects(ui.actor_targets.hero.get_global_rect()) and not ui.battle_regions.portrait_column.intersects(overlay.get_global_rect()),"PORTRAIT overlay parts column clears the hero drop target and the layer clears the portrait column")
 var tabs=overlay.find_children("BodyRegion_*","Button",true,false)
 var shown=ui._body_overlay_region()
 var region=ui.view.body_regions.filter(func(r):return r.id==shown)[0]
 t.check(tabs.size()==4 and region.members.all(func(body):return overlay.find_child("BodySlot_"+body.id,true,false)!=null) and ui.find_children("BodySlot_*","",true,false).size()==region.members.size(),"PORTRAIT overlay shows four region tabs and only the shown region's parts")
 # The floor is the live HIT token; a phone density (1080 high, 405 dpi: HIT 102) goes through
 # the same pure token and region functions the host caches, then the host table is restored.
 var desk_hit=BattleMetrics.tokens(BattleMetrics.dp_per_logical(float(DisplayServer.screen_get_size().y),float(DisplayServer.screen_get_dpi()))).hit
 var short_desk=overlay.find_children("*","Button",true,false).filter(func(button):return button.is_visible_in_tree() and button.size.y<desk_hit).map(func(b):return [String(b.name),b.size.y])
 var desk_table=ui.battle_regions
 var phone_hit=BattleMetrics.tokens(BattleMetrics.dp_per_logical(1080,405)).hit
 ui.battle_regions=BattleMetrics.regions(desk_table.canvas,BattleMetrics.tokens(BattleMetrics.dp_per_logical(1080,405)))
 ui.render(ui.view);await t.frames()
 var phone_overlay=ui.find_child("BodyOverlay",true,false)
 var short_phone=[] if phone_overlay==null else phone_overlay.find_children("*","Button",true,false).filter(func(button):return button.is_visible_in_tree() and button.size.y<phone_hit).map(func(b):return [String(b.name),b.size.y])
 var phone_open=phone_overlay!=null
 ui.battle_regions=desk_table;ui.render(ui.view);await t.frames()
 overlay=ui.find_child("BodyOverlay",true,false)
 t.check(phone_hit>56 and phone_open and short_desk.is_empty() and short_phone.is_empty(),"PORTRAIT overlay tabs and parts meet the hit floor: desktop "+str(desk_hit)+" "+str(short_desk)+" phone "+str(phone_hit)+" "+str(short_phone))
 t.check(overlay.get_node("BodyOverlayBackdrop").color.a>=0.9 and overlay.z_index>ui.layout.hero.z_index,"PORTRAIT opaque overlay backdrop covers stage controls")
 t.check(portrait.is_visible_in_tree() and panel.get_global_rect()==compact and ui.game.export_snapshot()==before,"PORTRAIT column portrait stays as the large view beside the overlay without state changes")
 ui.render(ui.view);await t.frames()
 t.check(ui.layout.body==panel and panel.get_node("Canvas/EquipmentPortrait")==portrait and ui._body_overlay_region()==shown and ui.find_child("BodyOverlay",true,false)!=null,"PORTRAIT refresh reuses the portrait and keeps the shown region")
 await t.capture("ui-portrait-expanded.png")
 # A stage point under the overlay that none of its columns covers (the backdrop's bottom-right
 # margin); the enemy's centre may lie under the parts column.
 var enemy=ui.find_child("BodyOverlayBackdrop",true,false).get_global_rect().end-Vector2(3,3)
 var selected_enemy=ui.selected_enemy
 await t.mouse_button(enemy,MOUSE_BUTTON_LEFT,true);await t.mouse_button(enemy,MOUSE_BUTTON_LEFT,false)
 t.check(ui.find_child("BodyOverlay",true,false)!=null and ui.selected_enemy==selected_enemy and ui.game.export_snapshot()==before,"PORTRAIT click on the covered stage keeps inspection without click-through")
 var touch=InputEventScreenTouch.new();touch.position=enemy;touch.pressed=true
 t.root.push_input(touch,true);await t.frames()
 touch=InputEventScreenTouch.new();touch.position=enemy;touch.pressed=false
 t.root.push_input(touch,true);await t.frames()
 t.check(ui.find_child("BodyOverlay",true,false)!=null and ui.game.export_snapshot()==before,"PORTRAIT touch on the covered stage keeps inspection without actions")
 await keys.tap(t,KEY_ESCAPE)
 t.check(ui.find_child("BodyOverlay",true,false)==null and not ui.show_body and not ui.show_menu and ui.game.export_snapshot()==before,"PORTRAIT Escape closes the overlay before any menu")
 await keys.tap(t,KEY_B)
 t.check(ui.find_child("BodyOverlay",true,false)!=null and ui.game.export_snapshot()==before,"PORTRAIT B opens the overlay")
 var column=ui.find_child("BodyCardColumn",true,false)
 var card_area=preload("res://ui/battle/body_overlay.gd").card_rect(ui.battle_regions,ui._body_overlay_area())
 t.check(column!=null and card_area.encloses(column.get_global_rect()) and column.find_child("RegionSeverity",true,false)!=null and column.find_child("EquipmentTutorial",true,false)!=null and column.find_child("BodyCardFace",true,false)==null,"PORTRAIT browsing card column shows the region summary and the tutorial")
 await keys.tap(t,KEY_B)
 t.check(ui.find_child("BodyOverlay",true,false)==null and ui.find_child("BodyCardColumn",true,false)==null,"PORTRAIT second B closes the overlay")
 await keys.tap(t,KEY_B)
 await keys.tap(t,KEY_L)
 t.check(ui.show_log and ui.find_child("BodyOverlay",true,false)==null and ui.find_child("EquipmentDetails",true,false)==null and not ui.show_body and ui.game.export_snapshot()==before,"PORTRAIT opening a drawer closes the overlay")
 ui._close_drawers();ui._refresh_drawers();await t.frames()
 await keys.tap(t,KEY_B)
 ui._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await t.frames()
 t.check(ui.find_child("BodyOverlay",true,false)==null and not ui.show_menu and ui.game.export_snapshot()==before,"PORTRAIT Android back closes the overlay first")
 ui._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await t.frames()
 t.check(ui.show_menu,"PORTRAIT next Android back reaches the menu")
 ui._close_drawers();ui._refresh_drawers();await t.frames()
 ui.keyboard_input.settings.hold_end=true
 await keys.key(t,KEY_E)
 t.check(not ui.keyboard_input.end_hold.is_empty(),"PORTRAIT fixture arms actual end-turn hold")
 await Pointer.press(t,entry)
 await keys.key(t,KEY_E,false)
 await t.create_timer(0.6).timeout;await t.frames()
 t.check(ui.keyboard_input.end_hold.is_empty() and ui.keyboard_input.held_keys.is_empty() and ui.game.export_snapshot()==before,"PORTRAIT inspection cancels pending hold and clears held shortcuts")
 await keys.tap(t,KEY_ESCAPE)
 await keys.key(t,KEY_E)
 t.check(not ui.keyboard_input.end_hold.is_empty(),"PORTRAIT released shortcut works again after inspection")
 await keys.key(t,KEY_E,false)
 ui.keyboard_input.settings.hold_end=false
 await Pointer.press(t,entry)
 ui.restart(42);await t.frames()
 t.check(ui.find_child("BodyOverlay",true,false)==null and ui.layout.body.get_global_rect()==compact,"PORTRAIT new session restores the closed overlay")
 ui.layout.scale=Vector2(0.85,0.85);ui.layout.position=Vector2(35,25);await t.frames()
 var touch_input=preload("res://tests/touch_ui_cases.gd")
 await touch_input.tap(t,ui.layout.body.get_node("Canvas/BodyPlus"))
 t.check(ui.find_child("BodyOverlay",true,false)!=null,"PORTRAIT touch opens the overlay in scaled layout")
 var inside=ui.find_child("BodyOverlayBackdrop",true,false).get_global_rect().get_center()
 await touch_input.finger(t,inside,true);await touch_input.finger(t,inside,false)
 t.check(ui.find_child("BodyOverlay",true,false)!=null and ui.game.export_snapshot()==before,"PORTRAIT scaled touch inside the overlay keeps inspection without actions")
 ui.layout.scale=Vector2.ONE;ui.layout.position=Vector2.ZERO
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
 t.check(ui._body_overlay_region()==region_id and ui.find_child("BodyOverlay",true,false)!=null,"AUTO REGION hinted + opens the overlay on the newest hinted region")
 for region in affected:
  if region.id in ui.expanded_body_regions: await Pointer.press(t,ui.body_buttons[region.id])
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

static func adaptive_regions(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames()
 var panel=ui.find_child("BodyEquipmentPanel",true,false)
 var before=ui.game.export_snapshot()
 t.check(Rect2(panel.position,panel.size)==ui.battle_regions.portrait_transit,"REGIONS portrait column body fills its transitional rect")
 await Pointer.press(t,ui.body_buttons.region_head)
 await Pointer.press(t,ui.body_buttons.region_lower)
 var overlay=ui.find_child("BodyOverlay",true,false)
 t.check(ui._body_overlay_region()=="region_lower" and overlay.find_child("BodyRegionContent_region_lower",true,false)!=null and overlay.find_child("BodyRegionContent_region_head",true,false)==null,"REGIONS the overlay shows one region at a time")
 t.check(ui.body_buttons.thigh.get_theme_font_size("font_size")>=14,"REGIONS precise body labels keep the enlarged font")
 var scroll=overlay.find_child("BodyRegionContent_region_lower",true,false)
 scroll.size.y=ui.body_buttons.thigh.size.y*1.5;await t.frames(3)
 t.check(scroll.get_v_scroll_bar().max_value>scroll.size.y,"REGIONS a region taller than its column scrolls locally")
 for button in overlay.find_children("*","Button",true,false):
  if button.is_visible_in_tree() and not scroll.is_ancestor_of(button): t.check(overlay.get_global_rect().encloses(button.get_global_rect()),"REGIONS every visible tab stays within the overlay")
 ui.render(ui.view);await t.frames()
 t.check(ui._body_overlay_region()=="region_lower" and ui.game.export_snapshot()==before,"REGIONS refresh preserves the shown region without changing gameplay")
 await Pointer.press(t,ui.body_buttons.region_upper)
 t.check(ui._body_overlay_region()=="region_upper" and ui.find_child("BodyRegionContent_region_lower",true,false)==null,"REGIONS switching tabs replaces the shown region")
 ui.game.state.equipment.clear();ui.game.state.composites.clear();ui.game.state.links.clear()
 ui.game.add_fixture("upper_arm",4,10)
 ui.selected_slot="region_upper";ui.show_body=true;ui.render();await t.frames()
 var severity=ui.view.body_regions.filter(func(region):return region.id=="region_upper")[0].severity
 t.check(severity.value==ui.game.restraint_degree("arms") and severity.value==0.5,"REGIONS severity preserves authoritative fractional degree instead of rounded level")
 t.check(t.visible_text(ui.find_child("RegionSeverity",true,false)).contains("0.5 / 4") and ui.find_child("BodyRegion_region_upper",true,false).text.contains("0.5/4"),"REGIONS current degree appears beside its meter and on the tab")
 t.check(ui.view.body_regions.filter(func(region):return region.id in ["region_head","region_intimate"]).all(func(region):return region.severity.is_empty()),"REGIONS no invented overall degree for head or special equipment")
 await Pointer.press(t,ui.body_buttons.region_intimate)
 await Pointer.press(t,ui.body_buttons.region_upper)
 await Pointer.press(t,ui.body_buttons.upper_arm)
 await capture_panel(t,"ui-release-adaptive-panel.png")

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
 var details=ui.find_child("EquipmentDetails",true,false)
 var text=t.visible_text(details)
 t.check(text.contains(result.headline) and not text.contains("手部辅助）") and details.find_child("ReleasePreview",true,false)!=null,"RELEASE numeric before/after replaces default formula text")
 await t.capture("ui-release-numeric-preview.png")
 await capture_panel(t,"ui-release-numeric-panel.png")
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
 await capture_panel(t,"ui-release-region-panel.png")

static func capture_panel(t, filename: String) -> void:
 if filename not in t.screenshots: return
 await RenderingServer.frame_post_draw
 var x=t.ui.body_buttons.region_head.get_global_rect().position.x-8
 var details=t.ui.find_child("EquipmentDetails",true,false).get_global_rect()
 var sidebar=t.ui.find_child("BodyEquipmentPanel",true,false).get_global_rect()
 var rect=Rect2i(int(x),int(sidebar.position.y),int(details.end.x-x+4),int(sidebar.size.y))
 t.check(t.root.get_texture().get_image().get_region(rect).save_png("res://build/"+filename)==OK,"RELEASE focused UI screenshot "+filename)

static func single_click_play(t) -> void:
 var ui=t.ui
 # A click on the hand card chooses the only physical restraint, even when
 # the previously inspected body slot is unrelated. Never infer a new action.
 for type in ["strain","concentration"]:
  ui.restart(42);ui.game.state.equipment.clear();ui.game._discard_end()
  ui.game.state.wall="normal"
  var target=ui.game.add_fixture("ankle",400,1000)
  var card=preload("res://tests/curse_cases.gd").give(ui.game,type)
  ui.selected_slot="wrist";ui.card_faces[card.uid]=type=="concentration"
  ui.render();await t.frames()
  var before=ui.game.export_snapshot()
  var c=Queries.find(ui.view,"card",{"uid":card.uid,"target":target.id,"free":ui.card_faces[card.uid]})
  await preload("res://tests/curse_ui_cases.gd").click_card(t,card.uid);await t.frames()
  t.check(c.valid and ui.game.state.version==before.version+1 and ui.game.state.energy==before.energy-c.cost,"SINGLE CLICK native hand click pays once using the current face: "+type)
  t.check(not ui.card_buttons.has(card.uid) and is_equal_approx(ui.game._equipment(target.id).durability,400-c.payload.preview.damage),"SINGLE CLICK removes the played card and applies exactly the formal preview: "+type)
  t.check(ui.selected_card=="" and ui.find_child("EquipmentDetails",true,false)==null and ui.find_child("PlaySelectedCard",true,false)==null,"SINGLE CLICK has no second target or play confirmation: "+type)
 ui.restart(42);ui.game.state.equipment.clear();ui.game._discard_end()
 var target=ui.game.add_fixture("ankle",400,1000)
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"strain")
 ui.game.state.energy=0;ui.selected_slot="eyes";ui.render();await t.frames()
 var before=ui.game.export_snapshot()
 var blocked=Queries.find(ui.view,"card",{"uid":card.uid,"target":target.id,"free":false})
 await preload("res://tests/curse_ui_cases.gd").click_card(t,card.uid);await t.frames()
 t.check(ui.game.state==before and ui.card_buttons.has(card.uid),"SINGLE CLICK insufficient energy preserves card, resources and random state")
 t.check(not blocked.valid and t.visible_text(ui.find_child("EquipmentDetails",true,false)).contains(blocked.reason),"SINGLE CLICK blocked unique target shows its actual reason at the correct body slot")
 await t.close_information()
 ui.game.state.energy=3;ui.game.add_fixture("wrist",4,10);ui.render();await t.frames()
 before=ui.game.export_snapshot()
 await preload("res://tests/curse_ui_cases.gd").click_card(t,card.uid);await t.frames()
 t.check(ui.game.state==before and ui.selected_card==card.uid,"SINGLE CLICK multiple physical restraints continue to require target selection")
 await t.close_information()
 ui.game.state.equipment=ui.game.state.equipment.filter(func(e):return e.id==target.id)
 ui.render();await t.frames()
 ui.game.state.version+=1
 before=ui.game.export_snapshot()
 await preload("res://tests/curse_ui_cases.gd").click_card(t,card.uid);await t.frames()
 t.check(ui.game.state==before and ui.card_buttons.has(card.uid) and ui.notice.contains("状态已更新"),"SINGLE CLICK stale view cannot spend a card through automatic targeting")
 await t.start_practice("Practice_guard")
 ui.game.state.equipment.clear();ui.game.state.links.clear();ui.game.state.composites.clear()
 ui.game._discard_end();ui.game.add_fixture("wrist",4,10)
 ui.game.CaptureBind.apply_bind(ui.game,ui.game.state.enemies[0])
 card=preload("res://tests/curse_cases.gd").give(ui.game,"strain")
 ui.render();await t.frames();before=ui.game.export_snapshot()
 await preload("res://tests/curse_ui_cases.gd").click_card(t,card.uid);await t.frames()
 t.check(not ui.view.guard_bind.is_empty() and ui.game.state==before and ui.selected_card==card.uid,"SINGLE CLICK capture bar plus one restraint preserves explicit choice")

static func selection_focus(t) -> void:
 var ui=t.ui
 ui.restart(42);ui.game.state.equipment.clear();ui.game._discard_end()
 ui.game.state.wall="normal";ui.game.state.wall_distance=0
 var ankle=ui.game.add_fixture("ankle",4,10)
 ui.game.add_fixture("wrist",4,10)
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"crossed_legs")
 ui.render();await t.frames()
 var before=ui.game.export_snapshot()
 await preload("res://tests/curse_ui_cases.gd").click_card(t,card.uid)
 t.check(ui.selected_card==card.uid and ui.game.export_snapshot()==before,"FOCUS native card selection does not execute an action")
 t.check(ui.body_buttons.ankle.get_meta("target_selectable",false) and not ui.body_buttons.wrist.get_meta("target_selectable",true),"FOCUS leg-only card highlights a usable leg and dims occupied but ineligible wrists")
 t.check(ui.body_buttons.ankle.modulate.r>ui.body_buttons.wrist.modulate.r,"FOCUS valid and invalid body targets differ visibly")
 var candidate=Queries.find(ui.view,"card",{"uid":card.uid,"target":ankle.id,"free":false})
 t.check(candidate.valid and ui._body_at(ui.selected_slot).id==ui._body_at("ankle").id and ui.selected_candidate==String(candidate.get("key","")),"FOCUS the single usable part opens focused with its formal row")
 t.check(ui.game.export_snapshot()==before,"FOCUS opening single target preserves resources, card and random state")
 await t.capture("ui-card-target-focus.png")
 var hand_id=ui.card_buttons[card.uid].get_instance_id()
 await t.flip(card.uid)
 for body in ui.view.body_groups:
  var available=preload("res://ui/drag_targets.gd").choices(ui,{"card_uid":card.uid,"free":true,"version":ui.view.version})
  var usable=available.any(func(c):return c.payload.get("slot","") in body.slots or body.targets.has(c.payload.get("target","")))
  t.check(ui.body_buttons[body.id].get_meta("target_selectable")==usable,"FOCUS face flip refreshes formal availability: "+body.id)
 t.check(ui.card_buttons[card.uid].get_instance_id()==hand_id and ui.game.export_snapshot()==before,"FOCUS face flip retains the hand control and gameplay state")
 await t.flip(card.uid)
 ui.game.state.energy=0;ui.render();await t.frames()
 t.check(not ui.body_buttons.ankle.get_meta("target_selectable",true),"FOCUS insufficient energy dims the otherwise valid target")
 before=ui.game.export_snapshot()
 await t.pick_body_part("ankle")
 t.check(ui.game.export_snapshot()==before and ui.card_buttons.has(card.uid),"FOCUS insufficient energy: a part click prevents play")
 candidate=Queries.find(ui.view,"card",{"uid":card.uid,"target":ankle.id,"free":false})
 t.check(t.visible_text(ui.find_child("EquipmentDetails",true,false)).contains(candidate.reason),"FOCUS auto-selected blocked equipment keeps its exact unavailable reason")
 await Pointer.press(t,ui.find_child("CloseEquipmentDetails",true,false))
 t.check(not ui.body_buttons.ankle.has_meta("target_selectable") and ui.body_buttons.ankle.modulate==Color.WHITE,"FOCUS cancel restores ordinary body appearance")
 ui.game.state.energy=3
 ui.game.add_fixture("ankle",4,10)
 ui.render();await t.frames()
 before=ui.game.export_snapshot()
 await preload("res://tests/curse_ui_cases.gd").click_card(t,card.uid)
 t.check(ui.selected_card==card.uid and ui.game.export_snapshot()==before,"FOCUS multiple physical restraints open the menu without a command")
 t.check(ui._body_card_actions("ankle",card.uid).filter(func(c):return c.payload.free==false).size()==2,"FOCUS multiple restraints each have a selectable or dimmed entry")
 var usable=ui._body_card_actions("ankle",card.uid).filter(func(c):return c.payload.free==false and c.valid)
 await t.pick_body_part("ankle")
 if usable.size()>1 and ui.drop_targets.has(Queries.fact_key(usable[0])): await t.click_control(ui.drop_targets[Queries.fact_key(usable[0])])
 t.check(not usable.is_empty() and ui.view.energy==before.energy-usable[0].cost and not ui.card_buttons.has(card.uid),"FOCUS play submits exactly one formal candidate once")

static func shared_hand_target(t) -> void:
 var ui=t.ui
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
 var queries=preload("res://ui/target_queries.gd")
 var shell_id=queries.fact_key(shell);var inner_id=queries.fact_key(inner)
 await t.start_drag(uid,"hands")
 await t.release_target(await t.reveal_drop_target(inner_id))
 t.check(ui.game.export_snapshot()==before and ui.card_buttons.has(uid),"BODY clicking dimmed equipment rejects the action without payment or state changes")
 ui._close_body_overlay();ui.render();await t.frames()
 await preload("res://tests/curse_ui_cases.gd").click_card(t,uid)
 await t.inspect_body("hands")
 var details=ui.find_child("EquipmentDetails",true,false)
 t.check(shell.reason.contains("肩带") and not shell.reason.contains("最外层") and t.visible_text(details).contains(shell.reason),"BODY glove entry names the shoulder restriction instead of labeling every hand target inner")
 t.check(inner.reason.contains(body.name) and inner.reason.contains("覆盖") and t.visible_text(details).contains(inner.reason),"BODY inner tape entry identifies the glove covering it")
 await t.pick_body_part("hands")
 t.check(ui.game.export_snapshot()==before and t.visible_text(ui.find_child("EquipmentDetails",true,false)).contains(inner.reason),"BODY rejected inner-tape part click does not spend energy, consume card or change RNG")
 await Pointer.press(t,ui.find_child("CloseEquipmentDetails",true,false))
 # Clear actual blockers through the existing damage/cleanup path, then use
 # the same deduplicated candidate in a real card drop.
 ui.game._apply_equipment_damage(root.components.filter(func(e):return e.part=="left")[0],100,"cut")
 ui.game._apply_equipment_damage(wrist,100,"cut");ui.game._cleanup()
 ui.render();await t.frames()
 choices=ui._body_card_actions("hands",uid)
 shell=choices.filter(func(c):return c.payload.target==body.id)[0]
 var inner_again=choices.filter(func(c):return c.payload.target==tape.id)[0]
 shell_id=queries.fact_key(shell);inner_id=queries.fact_key(inner_again)
 t.check(shell.valid and not inner_again.valid,"BODY removing shoulder and wrist cover enables only the outer glove")
 var durability=body.durability;var damage=shell.payload.preview.damage;var energy=ui.view.energy
 # Before committing, the card mode hover of the part shows the outer piece with its cost and
 # the covered inner piece with its reason.
 var hover_before=ui.game.export_snapshot()
 var shown=await t.card_part_hover_text(uid,"hands")
 t.check(shown.contains(" · "+str(shell.cost)+"能量") and inner_again.reason!="" and shown.contains(inner_again.reason) and ui.game.export_snapshot()==hover_before,"BODY same region distinguishes selectable outer piece from dimmed blocked inner piece: "+shown)
 await t.start_drag(uid,"hands")
 await t.capture("ui-body-target-brightness.png")
 await t.release_target(await t.reveal_drop_target(shell_id))
 t.check(is_equal_approx(ui.game._equipment(body.id).get("durability",0),maxf(0,durability-damage)) and ui.view.energy==energy-shell.cost,"BODY deduplicated glove target still commits the original candidate once")

# Card mode: a body-target card opens the overlay; Escape cancels; a target submits once and closes it.
static func card_overlay(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var curse=preload("res://tests/curse_ui_cases.gd")
 ui.restart(42);ui.game.state.equipment.clear();ui.game._discard_end()
 ui.game.state.wall="normal"
 ui.game.add_fixture("wrist",4,10)
 ui.game.add_fixture("ankle",4,10)
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"strain")
 ui.card_faces[card.uid]=false;ui.selected_slot="wrist"
 ui.render();await t.frames()
 var before=ui.game.export_snapshot()
 await curse.click_card(t,card.uid)
 var overlay=ui.find_child("BodyOverlay",true,false)
 t.check(ui.selected_card==card.uid and overlay!=null and overlay.mode=="card" and ui.find_child("EquipmentDetails",true,false)!=null and ui.game.export_snapshot()==before,"CARD OVERLAY clicking a release card opens the overlay in card mode without paying")
 var face=ui.find_child("BodyCardFace",true,false)
 t.check(face!=null and face.is_visible_in_tree() and ui.find_child("BodyCardCancel",true,false)!=null and ui.find_child("BodyCardColumn",true,false).find_child("EquipmentTutorial",true,false)==null,"CARD OVERLAY card column shows the selected card's large face and cancel")
 var shown=face.free_face if face!=null else false
 await Pointer.press(t,ui.find_child("BodyCardFlip",true,false))
 var flipped=ui.find_child("BodyCardFace",true,false)
 t.check(flipped!=null and flipped.free_face!=shown and not ui.card_faces[card.uid] and ui.selected_card==card.uid and ui.game.export_snapshot()==before,"CARD OVERLAY card column flip turns only the large face")
 await Pointer.press(t,ui.find_child("BodyCardCancel",true,false))
 t.check(ui.find_child("BodyOverlay",true,false)==null and ui.selected_card=="" and ui.game.export_snapshot()==before,"CARD OVERLAY card column cancel closes the overlay without paying")
 await curse.click_card(t,card.uid)
 overlay=ui.find_child("BodyOverlay",true,false)
 var available=preload("res://ui/drag_targets.gd").choices(ui,{"card_uid":card.uid,"free":false,"version":ui.view.version})
 for region in ui.view.body_regions:
  var usable=available.any(func(c):return region.targets.has(c.payload.get("target","")))
  t.check(overlay.find_child("BodyRegion_"+region.id,true,false).get_meta("target_selectable",false)==usable,"CARD OVERLAY region tab highlight follows the formal candidates: "+region.id)
 await keys.tap(t,KEY_ESCAPE)
 t.check(ui.find_child("BodyOverlay",true,false)==null and ui.selected_card=="" and not ui.show_body and ui.game.export_snapshot()==before,"CARD OVERLAY Escape closes the overlay and clears the selected card")
 await curse.click_card(t,card.uid)
 await Pointer.press(t,ui.find_child("BodyRegion_region_lower",true,false))
 t.check(ui.selected_card==card.uid and ui.find_child("BodyOverlay",true,false).mode=="card" and ui.game.export_snapshot()==before,"CARD OVERLAY switching region keeps the card in card mode without paying")
 await keys.tap(t,KEY_ESCAPE)

# Card mode as a click-to-pick menu: a click on a body card opens it without a command; a click
# on a part submits its only usable row (router, pays once, closes); hovering a part only shows
# its equipment and the card's rows; a part without rows only shows details; a part with several
# rows lists them and a row click submits; a card with one usable part opens with that part
# focused; browsing (no card) and enemy-target cards never pick.
static func card_menu_pick(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var hint=preload("res://ui/battle/detail_hint.gd")
 var card=await menu_fixture(t,["wrist","ankle"])
 var wrist=ui.game.state.equipment.filter(func(e):return e.slot=="wrist")[0]
 var ankle=ui.game.state.equipment.filter(func(e):return e.slot=="ankle")[0]
 var before=ui.game.export_snapshot()
 await t.open_body_menu(card.uid)
 var overlay=ui.find_child("BodyOverlay",true,false)
 t.check(overlay!=null and overlay.mode=="card" and ui.selected_card==card.uid and ui.card_buttons.has(card.uid) and ui.game.export_snapshot()==before,"MENU PICK card_menu_pick: clicking a body card opens card mode without a command")
 # Hover only: the term shows the part's equipment and this card's row; nothing is picked.
 await t.reveal_body("ankle")
 var slot_before=ui.selected_slot
 var row=Queries.find(ui.view,"card",{"uid":card.uid,"target":ankle.id,"free":false})
 var part=ui.body_buttons.ankle
 t.check(hint.kind(part)==&"target","MENU PICK card_menu_pick: card mode parts are wired as target controls: "+String(hint.kind(part)))
 await t.move_mouse(part.get_global_rect().get_center())
 var term=ui.find_child("TermExplanation",true,false)
 var shown=t.visible_text(term) if term!=null else ""
 t.check(ui.term_anchor==part and shown.contains(ui.game._equipment_name(ankle)) and shown.contains(row.label) and ui.selected_slot==slot_before and ui.game.export_snapshot()==before,"MENU PICK card_menu_pick: hovering a part shows its equipment and the card's row without picking: "+shown)
 await t.move_mouse(Vector2(1500,70))
 t.check(ui.term_anchor!=part and ui.game.export_snapshot()==before,"MENU PICK card_menu_pick: leaving the part hides its details")
 await keys.tap(t,KEY_ESCAPE)
 t.check(ui.find_child("BodyOverlay",true,false)==null and ui.selected_card=="" and ui.card_buttons.has(card.uid) and ui.game.export_snapshot()==before,"MENU PICK card_menu_pick: Escape closes the menu and keeps the card")
 # A part with one usable row submits on click.
 await t.open_body_menu(card.uid)
 var c=Queries.find(ui.view,"card",{"uid":card.uid,"target":wrist.id,"free":false})
 await t.pick_body_part("wrist")
 t.check(c.valid and ui.game.state.version==before.version+1 and ui.game.state.energy==before.energy-c.cost and not ui.card_buttons.has(card.uid) and ui.find_child("BodyOverlay",true,false)==null,"MENU PICK card_menu_pick: clicking a part submits its only row once and closes the menu")
 # A part without rows: no command, its details show.
 card=await menu_fixture(t,["wrist","ankle"])
 before=ui.game.export_snapshot()
 await t.open_body_menu(card.uid)
 await t.pick_body_part("eyes")
 t.check(ui.game.export_snapshot()==before and ui._body_overlay_mode()=="card" and ui._body_at(ui.selected_slot).id==ui._body_at("eyes").id and ui.find_child("EquipmentDetails",true,false)!=null,"MENU PICK card_menu_pick: a part without rows only shows its details")
 await keys.tap(t,KEY_ESCAPE)
 # A part whose row is unusable (energy short, unlike the covered inner piece): its reason shows.
 card=await menu_fixture(t,["wrist","ankle"])
 await t.open_body_menu(card.uid)
 ui.game.state.energy=0;ui.render();await t.frames()
 before=ui.game.export_snapshot()
 var short=Queries.find(ui.view,"card",{"uid":card.uid,"target":ui.game.state.equipment.filter(func(e):return e.slot=="wrist")[0].id,"free":false})
 await t.pick_body_part("wrist")
 var details=ui.find_child("EquipmentDetails",true,false)
 var reason_shown=t.visible_text(details) if details!=null else ""
 t.check(not short.is_empty() and not short.valid and short.reason!="" and reason_shown.contains(short.reason) and ui._body_overlay_mode()=="card" and ui.game.export_snapshot()==before,"MENU PICK card_menu_pick: an unusable row shows its reason in card mode details: "+String(short.get("reason","")))
 await keys.tap(t,KEY_ESCAPE)
 # A part with two usable rows lists them; a row click submits exactly one.
 card=await menu_fixture(t,["palm","fingers","ankle"])
 before=ui.game.export_snapshot()
 var rows=ui._body_card_actions("hands",card.uid).filter(func(r):return r.valid and not r.payload.free)
 await t.open_body_menu(card.uid)
 await t.pick_body_part("hands")
 t.check(rows.size()==2 and ui.drop_targets.size()==2 and ui.game.export_snapshot()==before,"MENU PICK card_menu_pick: a part with two rows lists both without a command: rows="+str(rows.size())+" listed="+str(ui.drop_targets.size()))
 if rows.size()==2 and ui.drop_targets.has(Queries.fact_key(rows[1])):
  await t.click_control(ui.drop_targets[Queries.fact_key(rows[1])])
  t.check(ui.game.state.version==before.version+1 and ui.game.state.energy==before.energy-rows[1].cost and not ui.card_buttons.has(card.uid),"MENU PICK card_menu_pick: a listed row click submits that row once")
 # One usable part: the menu opens with it focused; the click on it submits.
 card=await menu_fixture(t,["wrist","ankle"],"crossed_legs")
 before=ui.game.export_snapshot()
 c=Queries.find(ui.view,"card",{"uid":card.uid,"target":ui.game.state.equipment.filter(func(e):return e.slot=="ankle")[0].id,"free":false})
 await t.open_body_menu(card.uid)
 t.check(ui._body_overlay_mode()=="card" and ui._body_at(ui.selected_slot).id==ui._body_at("ankle").id and ui.game.export_snapshot()==before,"MENU PICK card_menu_pick: a card with one usable part opens with that part focused: "+String(ui.selected_slot))
 await t.pick_body_part("ankle")
 t.check(c.valid and ui.game.state.version==before.version+1 and not ui.card_buttons.has(card.uid),"MENU PICK card_menu_pick: clicking the focused part submits once")
 # Browsing (no card): a part click only inspects.
 card=await menu_fixture(t,["wrist","ankle"])
 before=ui.game.export_snapshot()
 await t.inspect_body("wrist")
 t.check(ui._body_overlay_mode()=="browse" and ui.game.export_snapshot()==before and ui.card_buttons.has(card.uid),"MENU PICK card_menu_pick: browsing a part never submits")
 await keys.tap(t,KEY_ESCAPE)
 # Out of scope: an enemy-target card click selects an enemy target, never the body menu.
 ui.restart(42);ui.game.state.equipment.clear();ui.game.state.relics=["pocket_knife"]
 ui.game._start_battle();ui.render();await t.frames()
 var enemy_cards=ui.view.hand.filter(func(h):return not Queries.find(ui.view,"card",{"uid":h.uid,"free":ui.card_faces.get(h.uid,false),"mode":"enemy"}).is_empty())
 t.check(not enemy_cards.is_empty(),"MENU PICK card_menu_pick: fixture hand has an enemy-target card")
 if not enemy_cards.is_empty():
  before=ui.game.export_snapshot()
  await t.open_body_menu(enemy_cards[0].uid)
  t.check(ui.selected_card==enemy_cards[0].uid and ui.find_child("BodyOverlay",true,false)==null and ui.game.export_snapshot()==before,"MENU PICK card_menu_pick: an enemy-target card click never opens the body menu")
  await keys.tap(t,KEY_ESCAPE)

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
  t.check(ui._body_overlay_mode()=="card" and ui.selected_card==card.uid and ui.card_buttons.has(card.uid) and ui.game.export_snapshot()==before,"DRAG RELEASE drag_overlay: %dx%d releasing on blank battlefield opens card mode like a click, with no command" % [size.x,size.y])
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
 t.check(not blocked_rows.is_empty() and blocked_rows.all(func(c):return not c.valid) and blocked_zone and ui._body_overlay_mode()=="card" and ui.selected_card==card.uid and ui.card_buttons.has(card.uid) and ui.game.export_snapshot()==blocked_before,"DRAG RELEASE drag_overlay: a card with every row blocked releases on blank battlefield into card mode with no command: "+str([blocked_rows.size(),blocked_zone,ui._body_overlay_mode()]))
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
 var clicked=ui._body_overlay_mode()=="card" and ui.selected_card==uid
 await preload("res://tests/keyboard_ui_cases.gd").tap(t,KEY_ESCAPE)
 var item_point=t.card_point(uid)
 await t.lift(item_point)
 var item_spot=t.blank_stage_point()
 await t.move_mouse(item_spot,true);await t.mouse_button(item_spot,MOUSE_BUTTON_LEFT,false);await t.frames()
 t.check(clicked and ui._body_overlay_mode()=="card" and ui.selected_card==uid and ui.game.export_snapshot()==item_before,"ITEM MENU an item card opens card mode on a click and on a blank-stage release alike: "+str([clicked,ui._body_overlay_mode(),ui.selected_card==uid,ui.game.export_snapshot()==item_before,ui.view.phase]))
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
 t.check(ui._body_overlay_mode()=="card" and ui.selected_card==card.uid and ui.game.export_snapshot()==place_before,"DRAG RELEASE drag_overlay: a body card released on the portrait opens card mode like a blank-stage release, with no command: "+str([ui._body_overlay_mode(),ui.selected_card==card.uid]))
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
 t.check(not refused and not enemy_lit and ui._body_overlay_mode()=="card" and ui.selected_card==card.uid and ui.game.export_snapshot()==place_before,"DRAG RELEASE drag_overlay: a body card released over an enemy opens card mode like a blank-stage release, with no rejection or enemy highlight: "+str([refused,enemy_lit,ui._body_overlay_mode(),ui.selected_card==card.uid]))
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
# self-target card affordable or not, an item card, a posture and the hook button light it; a card
# and an action aimed at an enemy do not. Every end of the drag (a use, a refusal, a cancel)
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
 var expected_lit={"body":true,"blocked":true,"strike":false,"knife":false,"self":true,"self_unaffordable":true,"posture":true,"item":true,"hook":true}
 t.check(lit==expected_lit,"HERO SCOPE hero_scope: the hero lights for what acts on the player and stays unlit for an enemy-aimed card or action: "+str(lit))
 t.check(after.values().all(func(on):return not on) and after.size()==5,"HERO SCOPE hero_scope: a use, a refusal and a cancel restore the hero: "+str(after))
 ui._close_body_overlay();ui.restart(42);await t.frames()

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
 await t.start_drag(card.uid,"wrist")
 var row=ui.find_child("OverlayGuardBindTarget",true,false)
 t.check(bind.valid and row!=null and is_instance_valid(ui.drop_panel) and ui.drop_panel.is_ancestor_of(row) and row.get_index()<=1,"BIND OVERLAY the detail column starts with the capture row while dragging")
 if row==null: return
 await t.click_control(row)
 t.check(is_equal_approx(ui.view.guard_bind.value,frozen.guard_bind.progress-bind.payload.preview.damage) and ui.view.energy==frozen.energy-bind.cost and t.visible_text(ui.find_child("HeroGuardBindValue",true,false)).contains(ui.game.number(ui.view.guard_bind.value)),"BIND OVERLAY dropping on the capture row damages the bind once and the stage bar follows")
 ui.restart(42);ui.game.state.equipment.clear();ui.game._discard_end()
 ui.game.add_fixture("ankle",400,1000)
 var twin=preload("res://tests/curse_cases.gd").give(ui.game,"concentration")
 ui.card_faces[twin.uid]=true
 ui.render();await t.frames()
 frozen=ui.game.export_snapshot()
 # A free-face card dropped on the hero equals clicking it: card mode opens, never the pick layer.
 await t.drop_card_on_actor(twin.uid,"hero")
 t.check(not ui.player_pick and ui._body_overlay_mode()=="" and not ui.card_buttons.has(twin.uid),"PICK OVERLAY a free-face drop on the hero resolves like a click on its single restraint, with no pick layer")

# Restraint picker (a derived body-overlay mode for release cards): a click enters without a
# command; every restraint on the body gets one frame (selectable, judged-but-blocked, or refused
# by the rule layer); a gray frame click never submits; Escape, a right click, the dim layer and the
# played card exit without a command; Tab cycles frames left column then right column, gray ones
# included; one selectable frame opens focused and only the second click submits.
static func restraint_pick_entry(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var curse=preload("res://tests/curse_ui_cases.gd")
 var card=await menu_fixture(t,["wrist","ankle","thigh","neck"])
 var source={"card_uid":card.uid,"free":false,"version":ui.view.version}
 var offers=Queries.release_offers(ui.view,source,ui.view.version)
 var refusals=ui.game.target_refusals("card",{"uid":card.uid,"free":false})
 var ids=ui.game.state.equipment.map(func(e):return String(e.id))
 var before=ui.game.export_snapshot()
 await curse.click_card(t,card.uid)
 var picker=ui.find_child("RestraintPicker",true,false)
 t.check(picker!=null and ui._body_overlay_mode()=="restraint" and ui.find_child("BodyOverlay",true,false)==null and ui.game.export_snapshot()==before and ui.card_buttons.has(card.uid),"RESTRAINT PICK entry: a release card click opens the picker without a command")
 if picker==null: return
 var frames=picker.find_children("RestraintFrame_*","",true,false)
 t.check(frames.size()==ids.size(),"RESTRAINT PICK entry: one frame per restraint on the body: frames=%d restraints=%d" % [frames.size(),ids.size()])
 var offered={}
 for c in offers: offered[String(c.payload.target)]=c
 for id in ids:
  var frame=picker.find_child("RestraintFrame_"+id,true,false)
  var want="valid" if offered.has(id) and offered[id].valid else ("blocked" if offered.has(id) else "refused")
  t.check(frame!=null and String(frame.get_meta("frame_kind",""))==want,"RESTRAINT PICK entry: frame kind follows release_offers / target_refusals: "+id+" want="+want)
  if want=="refused": t.check(refusals.has(id),"RESTRAINT PICK entry: a refused frame has a rule-layer reason: "+id)
 t.check(ui.find_child("BattleFilter",true,false)!=null and not ui.find_child("BodyEquipmentPanel",true,false).get_node("Canvas/EquipmentPortrait").visible,"RESTRAINT PICK entry: the dim layer is on and the portrait column draws no portrait")
 var gray=frames.filter(func(f):return String(f.get_meta("frame_kind",""))!="valid")
 if not gray.is_empty():
  await t.click_control(gray[0])
  t.check(ui.game.export_snapshot()==before and ui._body_overlay_mode()=="restraint","RESTRAINT PICK entry: a gray frame click submits nothing and keeps the picker")
 # Focus order: left column top-down, then right column top-down; gray frames included; wraps.
 var order=picker.focus_order()
 t.check(order.size()==frames.size(),"RESTRAINT PICK entry: focus order covers every frame")
 for i in order.size()+1:
  await keys.tap(t,KEY_TAB)
  t.check(picker.focus_id==order[i%order.size()],"RESTRAINT PICK entry: Tab focuses frame %d" % i)
 await keys.tap(t,KEY_ESCAPE)
 t.check(ui.find_child("RestraintPicker",true,false)==null and ui.selected_card=="" and ui.card_buttons.has(card.uid) and ui.game.export_snapshot()==before and ui.find_child("BodyEquipmentPanel",true,false).get_node("Canvas/EquipmentPortrait").visible,"RESTRAINT PICK entry: Escape exits without a command and the portrait returns")
 await curse.click_card(t,card.uid)
 await t.mouse_button(Vector2(1500,500),MOUSE_BUTTON_RIGHT,true);await t.mouse_button(Vector2(1500,500),MOUSE_BUTTON_RIGHT,false);await t.frames()
 t.check(ui.find_child("RestraintPicker",true,false)==null and ui.game.export_snapshot()==before,"RESTRAINT PICK entry: a right click exits without a command")
 await curse.click_card(t,card.uid)
 await t.click_control(ui.find_child("BattleFilter",true,false))
 t.check(ui.find_child("RestraintPicker",true,false)==null and ui.game.export_snapshot()==before,"RESTRAINT PICK entry: a dim layer click exits without a command")
 await curse.click_card(t,card.uid)
 await t.click_control(ui.find_child("RestraintPickCard",true,false))
 t.check(ui.find_child("RestraintPicker",true,false)==null and ui.game.export_snapshot()==before,"RESTRAINT PICK entry: a click on the played card exits without a command")
 # One selectable restraint (the single-equipment shortcut is gone): enter focused, then submit.
 card=await menu_fixture(t,["ankle"])
 before=ui.game.export_snapshot()
 var only=Queries.release_offers(ui.view,{"card_uid":card.uid,"free":false,"version":ui.view.version},ui.view.version).filter(func(c):return c.valid)
 await curse.click_card(t,card.uid)
 picker=ui.find_child("RestraintPicker",true,false)
 t.check(only.size()==1 and picker!=null and picker.focus_id==String(only[0].payload.target) and ui.game.export_snapshot()==before,"RESTRAINT PICK entry: one selectable restraint opens focused without a command")
 if picker!=null and only.size()==1:
  await t.click_control(picker.find_child("RestraintFrame_"+String(only[0].payload.target),true,false));await t.frames()
  t.check(ui.game.state.version==before.version+1 and ui.game.state.energy==before.energy-only[0].cost and not ui.card_buttons.has(card.uid) and ui.find_child("RestraintPicker",true,false)==null,"RESTRAINT PICK entry: the second click submits once and closes")
 # Nearest counterexample: an enemy-target card never opens the picker.
 ui.restart(42);ui.game.state.equipment.clear();ui.game._start_battle();ui.render();await t.frames()
 var enemy_cards=ui.view.hand.filter(func(h):return not Queries.find(ui.view,"card",{"uid":h.uid,"free":ui.card_faces.get(h.uid,false),"mode":"enemy"}).is_empty())
 if not enemy_cards.is_empty():
  await curse.click_card(t,enemy_cards[0].uid)
  t.check(ui.find_child("RestraintPicker",true,false)==null,"RESTRAINT PICK entry: an enemy-target card never opens the picker")
  await keys.tap(t,KEY_ESCAPE)

# Pure callout layout: frames never overlap, stay on the canvas, avoid the portrait and the card,
# are at least one hit tall; same-side leaders never cross; two items on one part share a ring and
# sit next to each other; over capacity pages by region (tabs only then).
static func restraint_callout_layout(t) -> void:
 var Layout=preload("res://ui/battle/callout_layout.gd")
 for tokens in [{"hit":56.0,"gap_l":16.0,"gap_m":8.0,"coarse":false},{"hit":84.0,"gap_l":24.0,"gap_m":12.0,"coarse":true}]:
  for count in [1,9,14,27 if not tokens.coarse else 15]:
   var portrait=Layout.portrait_rect(Vector2(1600,900),tokens,0.5)
   var items=[]
   for i in count:
    var part="p%d" % (i/2)
    var x=portrait.position.x+portrait.size.x*(0.3 if i%4<2 else 0.7)
    items.append({"id":"e%d" % i,"part":part,"region":"r%d" % (i%4),"anchor":Vector2(x,portrait.position.y+portrait.size.y*float(i)/maxf(1,count)),"selectable":i==0})
   var card=Rect2(tokens.gap_l,tokens.gap_l,120,160)
   var out=Layout.layout(items,portrait,card,tokens,"")
   var rects=out.frames.values()
   var ok=rects.all(func(r):return r.size.y>=tokens.hit and Rect2(0,0,1600,900).encloses(r) and not r.intersects(portrait) and not r.intersects(card))
   for a in rects.size():
    for b in range(a+1,rects.size()): ok=ok and not rects[a].intersects(rects[b])
   t.check(ok,"RESTRAINT LAYOUT frames separate, on canvas, off portrait and card: count=%d coarse=%s" % [count,str(tokens.coarse)])
   var paged=count>2*Layout.capacity(tokens)
   t.check(paged==(out.pages.size()>1),"RESTRAINT LAYOUT pages only over capacity: count=%d pages=%d" % [count,out.pages.size()])
   for side in ["left","right"]:
    var ids=out.frames.keys().filter(func(id):return out.side[id]==side)
    ids.sort_custom(func(a,b):return out.frames[a].position.y<out.frames[b].position.y)
    var ordered=true
    for i in range(1,ids.size()): ordered=ordered and out.leaders[ids[i]][1].y>=out.leaders[ids[i-1]][1].y
    t.check(ordered,"RESTRAINT LAYOUT same-side leaders keep order (no crossing): "+side)
   if count>=2:
    t.check(out.side.e0==out.side.e1 and absf(out.frames.e0.position.y-out.frames.e1.position.y)<=tokens.hit+tokens.gap_m+0.5 and out.leaders.e0[0].distance_to(out.rings.p0)<=0.28*tokens.hit+0.5,"RESTRAINT LAYOUT two items on one part sit adjacent on one side from one ring")

# Durability stroke path: starts at the bottom middle, runs clockwise for ratio of the perimeter,
# colours low -> mid -> high along the line; a maximum of zero draws only the frame.
static func restraint_durability_stroke(t) -> void:
 var Stroke=preload("res://ui/battle/durability_stroke.gd")
 var Palette=preload("res://ui/visual_theme.gd")
 var rect=Rect2(0,0,200,50)
 var full=Stroke.path(rect,1.0)
 t.check(full.points[0]==Vector2(100,50) and full.points[1].x<100 and is_equal_approx(full.params[0],0.0) and is_equal_approx(full.params[full.params.size()-1],1.0),"DURABILITY STROKE full: starts bottom middle, runs clockwise (left first), ends at 1")
 t.check(Stroke.color_at(0.0)==Palette.color(&"restraint_pick.durability_low") and Stroke.color_at(1.0)==Palette.color(&"restraint_pick.durability_high") and Stroke.color_at(0.5)==Palette.color(&"restraint_pick.durability_mid"),"DURABILITY STROKE colours: low at 0, mid at 0.5, high at 1")
 t.check(Stroke.color_at(0.25).is_equal_approx(Palette.color(&"restraint_pick.durability_low").lerp(Palette.color(&"restraint_pick.durability_mid"),0.5)),"DURABILITY STROKE quarter: halfway between low and mid")
 for ratio in [0.5,0.25]:
  var part=Stroke.path(rect,ratio)
  var length=0.0
  for i in range(1,part.points.size()): length+=part.points[i].distance_to(part.points[i-1])
  t.check(is_equal_approx(length,500.0*ratio) and is_equal_approx(part.params[part.params.size()-1],ratio),"DURABILITY STROKE partial length equals ratio of the perimeter: %s" % str(ratio))
 t.check(Stroke.path(rect,0.0).points.is_empty() and Stroke.ratio_of(5,0)<0.0,"DURABILITY STROKE nearest counterexample: no maximum draws no stroke")
 t.check(Palette.TOKENS.has(&"restraint_pick.frame") and Palette.DEFAULT_PALETTE[&"restraint_pick.durability_low"]==Palette.DEFAULT_PALETTE[&"state.danger"] and Palette.DEFAULT_PALETTE[&"restraint_pick.durability_mid"]==Palette.DEFAULT_PALETTE[&"accent.primary"] and Palette.DEFAULT_PALETTE[&"restraint_pick.durability_high"]==Palette.DEFAULT_PALETTE[&"screen.success"] and not Palette.TOKENS.has(&"restraint_pick.ring") and not Palette.TOKENS.has(&"restraint_pick.leader"),"DURABILITY STROKE tokens: three stroke tokens registered with their source values; no ring or leader token")
