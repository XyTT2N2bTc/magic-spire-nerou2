extends SceneTree
const Queries=preload("res://ui/target_queries.gd")

var ui
var screenshots: Array=[]
var engine_errors=preload("res://tests/error_collector.gd").new()
var failures: Array[String]=[]
var assertions=0
var started_at=Time.get_ticks_msec()
var external_mouse_events=0
# Application focus-outs the engine delivered to this main loop (see _notification), recorded only:
# one entry each, its ms since started_at (the zero of `UI TIME:`) and what ran at that moment.
var application_focus_outs: Array=[]
# The UI suite module_checks is running, "" outside one (start-up, finish, the recipe host); read
# only by the focus-out record.
var running_suite=""
var mouse_position=Vector2.ZERO
var drag_test_slot=""
# Set by start_drag when its blank-stage release or real part click already acted (one usable row was
# submitted or moved on to its next step) and listed no click-to-use cells.
var drag_test_committed=false
# The restraint a drag helper revealed in the picker (pressed by release_target), "" when none.
var drag_test_reveal=""
# Master bus state after the sandbox preset was applied; every suite must leave it unchanged.
var master_bus: Array=[]
const UI_MODULES={"enchantments":"res://tests/enchantment_ui_cases.gd","localization":"res://tests/localization_ui_cases.gd","card_power":"res://tests/card_power_ui_cases.gd","encyclopedia":"res://tests/encyclopedia_ui_cases.gd","home_persistence":"res://tests/home_persistence_ui_cases.gd","siphon":"res://tests/siphon_ui_cases.gd","card_splash":"res://tests/card_splash_ui_cases.gd","display":"res://tests/display_ui_cases.gd","basic_attacks":"res://tests/basic_attack_ui_cases.gd","trader":"res://tests/trader_ui_cases.gd","installed_tools":"res://tests/installed_tools_ui_cases.gd","exploration":"res://tests/exploration_ui_cases.gd","hand_assist":"res://tests/hand_assist_ui_cases.gd","shoulder":"res://tests/shoulder_ui_cases.gd","slip_motion":"res://tests/slip_motion_ui_cases.gd","torso_binding":"res://tests/torso_binding_ui_cases.gd",
 "items":"res://tests/item_inventory_ui_cases.gd",
 "touch":"res://tests/touch_ui_cases.gd",
 "card_interaction":"res://tests/card_interaction_ui_cases.gd",
 "interaction_audio":"res://tests/interaction_audio_ui_cases.gd",
 "keyboard":"res://tests/keyboard_ui_cases.gd",
 "casting":"res://tests/casting_ui_cases.gd",
 "card_growth":"res://tests/concentration_ui_cases.gd",
 "wall":"res://tests/wall_ui_cases.gd",
 "special_equipment":"res://tests/special_equipment_ui_cases.gd",
 "baseline":null,
 "home":"res://tests/home_ui_cases.gd",
 "enemy_feedback":"res://tests/enemy_feedback_ui_cases.gd",
 "route":"res://tests/route_ui_cases.gd",
 "services":"res://tests/service_ui_cases.gd",
 "equipment_art":"res://tests/equipment_art_ui_cases.gd",
 "hero_art":"res://tests/hero_art_ui_cases.gd",
 "body_layout":"res://tests/body_layout_ui_cases.gd",
 "targeting":"res://tests/target_sidebar_ui_cases.gd",
 "intent":"res://tests/intent_ui_cases.gd",
 "action_copy":"res://tests/action_copy_ui_cases.gd",
 "status":"res://tests/status_ui_cases.gd",
 "interface":"res://tests/interface_ui_cases.gd",
 "normal_play":"res://tests/normal_play_ui_cases.gd",
 "enemies":"res://tests/enemy_ui_cases.gd",
 "equipment_complete":"res://tests/equipment_ui_cases.gd",
 "pressure":"res://tests/pressure_ui_cases.gd",
 "impact_feedback":"res://tests/impact_feedback_ui_cases.gd",
 "guard":"res://tests/guard_ui_cases.gd",
 "prison":"res://tests/prison_ui_cases.gd",
 "tower_progression":"res://tests/tower_progression_ui_cases.gd",
 "events":"res://tests/event_ui_cases.gd",
 "consumables":"res://tests/consumable_ui_cases.gd",
 "rewards":"res://tests/reward_ui_cases.gd",
 "card_reveal":"res://tests/card_reveal_ui_cases.gd",
 "persistence":"res://tests/persistence_ui_cases.gd",
 "update":"res://tests/update_ui_cases.gd"}

func module_checks(selected: Array) -> void:
 for name in UI_MODULES:
  if not "all" in selected and not name in selected: continue
  print("SUITE START: "+name)
  running_suite=name
  var previous_failures=failures.size();var previous_errors=engine_errors.count()
  # A suite stopped mid-override must not hand its palette to the next one.
  var Palette=preload("res://ui/visual_theme.gd")
  Palette._active=Palette.palette(&"default")
  check(Palette.DEFAULT_PALETTE.keys().all(func(token):return Palette.color(token)==Palette.DEFAULT_PALETTE[token]),"PALETTE UI suite "+name+" starts on the default palette table")
  ui.game_factory=preload("res://core/game.gd") if name in ["services","normal_play","route"] else preload("res://tests/game_fixture.gd")
  # Ordinary scenarios use a returning player; home tests exercise first launch explicitly.
  ui.display_settings.first_battle_tutorial_seen=true
  ui.restart(20260906 if name=="baseline" else 42);await frames()
  if engine_errors.count()>previous_errors: return
  var started=Time.get_ticks_msec();var before=assertions
  if name=="baseline": await _baseline_tests()
  else:
   var suite=load(UI_MODULES[name])
   if suite==null or not suite.can_instantiate():
    check(false,"Cannot load selected UI suite: "+name);return
   await suite.run(self)
  if name=="display": load(UI_MODULES["display"]).present_demand_recorder_cleanup(self)
  print("UI SUITE %s: %d assertions, %d ms" % [name,assertions-before,Time.get_ticks_msec()-started])
  var failed=failures.size()>previous_failures or engine_errors.count()>previous_errors
  print("SUITE RESULT: %s %s" % [name,"FAIL" if failed else "PASS"])
  running_suite=""
  var runtime_error=engine_errors.count()-previous_errors>failures.size()-previous_failures
  if failed and (runtime_error or "--keep-going" not in OS.get_cmdline_user_args()): return

func finish_checks() -> void:
 running_suite=""
 load(UI_MODULES["display"]).present_demand_recorder_cleanup(self)
 if not master_bus.is_empty():
  var now=[AudioServer.is_bus_mute(0),AudioServer.get_bus_volume_db(0)]
  print("UI MASTER BUS: start muted=%s db=%s, end muted=%s db=%s" % [master_bus[0],master_bus[1],now[0],now[1]])
  check(now==master_bus,"AUDIO the Master bus keeps the run's starting mute and volume through every selected suite")
 print("UI TIME: %d ms" % (Time.get_ticks_msec()-started_at))
 print("UI INPUT: ",external_mouse_events," OS mouse events isolated from scripted pointer; ",application_focus_outs.size()," application focus-outs reached the main loop",(" at "+", ".join(application_focus_outs)) if not application_focus_outs.is_empty() else "")
 var passed=failures.is_empty() and engine_errors.count()==0
 print("UI %s: %d assertions" % ["PASS" if passed else "FAIL",assertions])
 if not passed: print("UI ENGINE ERRORS: ",engine_errors.count())
 quit(0 if passed else 1)

func _initialize() -> void:
 OS.add_logger(engine_errors)
 if "--probe-runtime-error" in OS.get_cmdline_user_args():
  preload("res://tests/runtime_error_probe.gd").run()
  finish_checks();return
 _run.call_deferred()

func check(ok: bool, text: String) -> void:
 assertions+=1
 if not ok:
  failures.append(text)
  push_error(text)

func frames(n: int=2, settle_feedback: bool=true) -> void:
 # Animation assertions observe intermediate frames; ordinary input still waits
 # for arrival before accessing the real interactive card controls.
 if settle_feedback and is_instance_valid(ui) and is_instance_valid(ui.enemy_feedback):
  var deadline=Time.get_ticks_msec()+5000
  while is_instance_valid(ui.enemy_feedback) and Time.get_ticks_msec()<deadline: await process_frame
 if settle_feedback and is_instance_valid(ui) and is_instance_valid(ui.card_motion):
  var deadline=Time.get_ticks_msec()+5000
  while is_instance_valid(ui.card_motion) and not ui.card_motion.pending_draws.is_empty() and Time.get_ticks_msec()<deadline: await process_frame
 for i in range(n): await process_frame
 # Wait for the actual resized/scrolled canvas before the next pointer event.
 await RenderingServer.frame_post_draw

func open_menu() -> void:
 if ui.show_menu: return
 await close_information()
 var button=ui.find_child("OpenMenu",true,false)
 var point=button.get_global_rect().get_center()
 await move_mouse(point)
 await mouse_button(point,MOUSE_BUTTON_LEFT,true)
 await mouse_button(point,MOUSE_BUTTON_LEFT,false)
 check(ui.show_menu and ui.find_child("OpenRestart",true,false)!=null,"MENU native click opens secondary actions")

# The cards a commit gave stand over the page until the player closes them: one real click beside them.
func close_reveal() -> void:
 if not ui.show_card_reveal: return
 var version=ui.view.version
 var beside=Vector2(20,880)
 await move_mouse(beside)
 await mouse_button(beside,MOUSE_BUTTON_LEFT,true)
 await mouse_button(beside,MOUSE_BUTTON_LEFT,false)
 check(not ui.show_card_reveal and ui.view.version==version,"REVEAL a click beside the cards closes them before the next step")

# Back to the page and its cards, the way a player gets there: the look at what is worn closed by its own key,
# then an open drawer by its own.
func close_information() -> void:
 await close_reveal()
 if looking():
  await click_control(ui.find_child("RestraintClose",true,false))
  check(not looking(),"PANEL the look at what is worn closes before returning to cards")
 var close=ui.find_child("CloseDrawer",true,false)
 if close==null: return
 var point=close.get_global_rect().get_center()
 await move_mouse(point)
 await mouse_button(point,MOUSE_BUTTON_LEFT,true)
 await mouse_button(point,MOUSE_BUTTON_LEFT,false)
 check(ui.find_child("InformationDrawer",true,false)==null,"PANEL close information before returning to cards")

# Whether the restraint picker is open and only looks (docs/spec/release-interface.md「主动查看」).
func looking() -> bool:
 return ui._body_overlay_mode()=="restraint" and String(ui._restraint_source().get("kind",""))=="inspect"

# Looks at what is worn by a real click on the body entry ("+"), unless the look-only picker is already
# open. Returns that picker, null when none opened.
func look_body() -> Control:
 if looking(): return ui.find_child("RestraintPicker",true,false)
 await close_information()
 await click_control(ui.body_buttons.region_head)
 check(looking(),"BODY a click on the body entry opens the look-only restraint picker")
 return ui.find_child("RestraintPicker",true,false) if looking() else null

# What the look-only picker says of one restraint: real presses bring its frame up (its page tab, the
# stack that holds it) and pin its detail card. The restraint is `id`, or the first one on the part
# holding `slot` ("" with an id: wherever it is). Returns the card, null when no such restraint is worn.
func inspect_body(slot: String, id: String="") -> Control:
 var picker=await look_body()
 if picker==null: return null
 var body: Dictionary=ui._body_at(slot) if slot!="" else {}
 var found=picker._data.frames.filter(func(f):return (id=="" or String(f.target)==id) and (slot=="" or body.targets.has(f.target)))
 var own=found.filter(func(f):return slot!="" and String(f.part)==String(body.id))
 if not own.is_empty(): found=own
 if found.is_empty(): return null
 var key=String(found[0].id)
 if picker.pinned==key: return picker.find_child("RestraintDetail",true,false)
 if picker.pages().size()>1 and picker.page!=String(found[0].region): await click_control(picker.find_child("RestraintRegion_"+String(found[0].region),true,false))
 # The card pinned before may stand over the frame.
 if picker.pinned!="": await preload("res://tests/keyboard_ui_cases.gd").tap(self,KEY_ESCAPE)
 if picker._host_of.has(key): await move_mouse(picker._frames[picker._host_of[key]].get_global_rect().get_center())
 var frame: Control=picker._node(key)
 if frame!=null:
  var window=frame.get_parent()
  while window!=picker and not window is ScrollContainer: window=window.get_parent()
  if window is ScrollContainer: window.ensure_control_visible(frame);await frames()
  await click_control(frame)
 var card=picker.find_child("RestraintDetail",true,false) if is_instance_valid(picker) else null
 check(card!=null and picker.pinned==key,"BODY a real press on a frame of the look-only picker pins its detail card: "+key)
 return card

# The detail cards of every restraint on the part holding `slot`, one after the other, as shown text.
func inspect_texts(slot: String) -> String:
 var text=""
 for id in ui._body_at(slot).targets.keys():
  var card=await inspect_body(slot,String(id))
  if card!=null: text+=visible_text(card)
 return text

# Opens the part menu (card mode) on `slot` for a hand card with a face that aims at no restraint, so the
# menu stands whatever is worn. Returns the card's uid, "" when the hand has none.
func open_part_menu(slot: String) -> String:
 for card in ui.view.hand:
  for free in [false,true]:
   if not ui._restraint_offers({"card_uid":card.uid,"free":free,"version":ui.view.version}).is_empty(): continue
   ui.card_faces[card.uid]=free;ui.selected_card=card.uid;ui.selected_slot=slot;ui.show_body=true
   ui.render(ui.view);await frames()
   if ui._body_overlay_mode()=="card": return card.uid
 return ""

# With a chosen card's part menu open: a real click on the region tab, so that body_buttons[slot] is the
# part itself. The same control is never pressed twice.
func reveal_body(slot: String) -> void:
 var pressed=null
 for step in 2:
  var button=ui.body_buttons[slot]
  if button.get_meta("body_id",slot)==ui._body_at(slot).id or button==pressed: return
  pressed=button
  var point=button.get_global_rect().get_center()
  await move_mouse(point)
  await mouse_button(point,MOUSE_BUTTON_LEFT,true)
  await mouse_button(point,MOUSE_BUTTON_LEFT,false)

# 显示键（R3 域）优先、行身份键（R4／R5 域）回落：按钮注册键随批迁移，测试语义不变。
func candidate_button(c: Dictionary) -> Button:
 var key=ui.display_key(c.payload)
 if ui.candidate_buttons.has(key): return ui.candidate_buttons[key] as Button
 if ui.candidate_buttons.has(String(c.get("key",""))): return ui.candidate_buttons[String(c.get("key",""))] as Button
 return null

func click(kind: String, extra: Dictionary={}, settle_feedback: bool=true) -> bool:
 await close_reveal()
 # Result acknowledgement is a real UI click, not a rule action or skipped stage.
 if kind=="event":
  var next=ui.find_child("EventContinue",true,false)
  if next!=null:
   var point=next.get_global_rect().get_center()
   await move_mouse(point)
   await mouse_button(point,MOUSE_BUTTON_LEFT,true)
   await mouse_button(point,MOUSE_BUTTON_LEFT,false)
 if kind in ["attack","calm","posture","wall_move"]: return await act(kind,extra,settle_feedback)
 for c in ui.view.display_facts:
  if c.payload.kind!=kind or not c.valid: continue
  var matches=true
  for k in extra:
   if c.payload.get(k)!=extra[k]: matches=false
  if matches and candidate_button(c)==null and ui.view.reward_panel.active:
   var rows=ui.view.battle_rewards.filter(func(row):return Queries.fact_key(c) in row.action_keys)
   if not rows.is_empty():
    var row=rows[0]
    var opener=ui.find_child("Reward_"+row.category+("_"+row.id if row.id!="" else ""),true,false)
    if opener!=null: opener.pressed.emit();await frames()
  if matches and kind=="event" and candidate_button(c)==null:
   var groups=ui.view.room_event.selections.filter(func(group):return group.options.any(func(option):return option.choice==c.payload.get("choice","")))
   if not groups.is_empty(): await preload("res://tests/event_ui_cases.gd").open_selection(self,groups[0].id)
   elif c.payload.action=="reward" and c.payload.get("type","")!="skip": await preload("res://tests/event_ui_cases.gd").open_selection(self,"reward")
  if matches and kind=="item_use" and candidate_button(c)==null:
   var item=ui.view.items.filter(func(i):return i.id==c.payload.item)[0]
   var groups=item.target_groups.filter(func(group):return Queries.fact_key(c) in group.keys)
   if not groups.is_empty():
    ui.selected_item=item.id;ui.selected_item_slot=""
    if ui.show_items: ui.render(ui.view)
    else: ui._open_drawer("show_items")
    await frames()
    var menu=ui.find_child("ToolSlot_"+groups[0].id,true,false)
    if menu!=null: menu.pressed.emit();await frames()
  if matches and kind=="item_install" and candidate_button(c)==null:
   ui.selected_item=c.payload.item;ui.selected_item_slot=""
   if ui.show_items: ui.render(ui.view)
   else: ui._open_drawer("show_items")
   await frames()
   var install_menu=ui.find_child("ToolInstallMenu",true,false)
   if install_menu!=null: install_menu.pressed.emit();await frames()
  # Hook rows have no row buttons: 「使用挂钩」 opens the pick layer, the part holding the target
  # submits a single usable row, several rows list cells and the row's cell submits.
  if matches and kind=="hook" and candidate_button(c)==null:
   if ui._body_overlay_mode()!="pick": await open_hook_pick()
   var part=hook_part(String(c.payload.target))
   if part!=null:
    var version=ui.view.version
    await click_control(part)
    if ui.view.version==version and ui.drop_targets.has(Queries.fact_key(c)): await click_control(ui.drop_targets[Queries.fact_key(c)])
    await frames(2,settle_feedback)
    return ui.view.version!=version
  # A bare-hand release is a key of the piece's detail card.
  if matches and kind=="manual":
   var version=ui.view.version
   var card=await inspect_body("",String(c.payload.target))
   var key=card.find_child("RestraintRelease",true,false) if card!=null else null
   if key!=null: await click_control(key)
   await frames(2,settle_feedback)
   return ui.view.version!=version
  var button=candidate_button(c)
  if matches and button!=null:
   button.pressed.emit()
   await frames(2,settle_feedback)
   return true
 return false

func capture(filename: String) -> void:
 if filename not in screenshots and "*" not in screenshots: return
 await RenderingServer.frame_post_draw
 check(root.get_texture().get_image().save_png("res://build/"+filename)==OK,"screenshot "+filename)

func move_mouse(point: Vector2, held: bool=false) -> void:
 var event=InputEventMouseMotion.new()
 event.position=point
 event.global_position=point
 event.relative=point-mouse_position
 mouse_position=point
 event.button_mask=MOUSE_BUTTON_MASK_LEFT if held else 0
 root.push_input(event,true)
 await frames()

func mouse_button(point: Vector2, button: int, pressed: bool) -> void:
 var event=InputEventMouseButton.new()
 event.position=point
 event.global_position=point
 event.button_index=button
 event.pressed=pressed
 event.button_mask=MOUSE_BUTTON_MASK_LEFT if pressed and button==MOUSE_BUTTON_LEFT else 0
 root.push_input(event,true)
 await frames()

func card_point(uid: String) -> Vector2:
 # In a full hand the right neighbour covers a card but for a strip one step wide: then its middle.
 var card=ui.card_buttons[uid];var strip=INF
 for other in ui.card_buttons.values():
  if "home" in other and other.home.x>card.home.x: strip=minf(strip,other.home.x-card.home.x)
 return card.get_global_transform_with_canvas()*Vector2(80.0 if strip>=88.0 else strip/2.0,75)

func flip(uid: String) -> void:
 await close_information()
 await move_mouse(card_point(uid))
 await mouse_button(card_point(uid),MOUSE_BUTTON_RIGHT,true)
 await mouse_button(card_point(uid),MOUSE_BUTTON_RIGHT,false)

# A real drag of `uid` (no part hover: a drag never shows part targets). A body-target card is
# released on blank battlefield (BodyCardPlayArea), which equals clicking it; when that opens card
# mode, the part holding `slot` is clicked for real (pick_body_part): one usable row submits at
# once (the view version moves and drag_test_committed is set; release_target finds no cells),
# several list click-to-use cells that release_target clicks. Cards without the blank-stage
# receiver stay dragged for release_target (cast zone, an enemy, a door or the header).
func start_drag(uid: String, slot: String) -> void:
 drag_test_slot=slot
 drag_test_committed=false
 drag_test_reveal=""
 await close_information()
 if ui._close_body_overlay(): ui.render();await frames()
 await lift(card_point(uid))
 check(root.gui_is_dragging(),"native card drag starts")
 check(ui.active_drag.get("card_uid","")==uid and ui.find_child("BodyOverlay",true,false)==null and not looking(),"DRAG a body card drag keeps its target context and opens no body layer")
 var zone=ui.find_child("BodyCardPlayArea",true,false)
 if zone==null: return
 var version=ui.view.version
 var spot=blank_stage_point()
 await move_mouse(spot,true)
 await mouse_button(spot,MOUSE_BUTTON_LEFT,false)
 await frames()
 if ui.view.version==version and ui._body_overlay_mode()=="card" and ui.selected_card==uid:
  await pick_body_part(slot)
  await frames()
 drag_test_committed=ui.view.version!=version or ui.drop_targets.is_empty()

# The one real pointer pick-up of every drag helper: press at `point` (a hand card's card_point or
# a control's center) and move up past the drag threshold, so the native drag starts there.
func lift(point: Vector2) -> void:
 await move_mouse(point)
 await mouse_button(point,MOUSE_BUTTON_LEFT,true)
 await move_mouse(point+Vector2(0,-42),true)

# The hero stage receiver (ui/main.gd::_battle_scene names it HeroDropTarget): a release there
# equals a click on the card, like a blank-battlefield release; null off the battle scene.
func hero_target() -> Control:
 return ui.find_child("HeroDropTarget",true,false) as Control

func hero_point() -> Vector2:
 var hero=hero_target()
 check(hero!=null,"DRAG the battle scene names its hero receiver HeroDropTarget")
 return hero.get_global_rect().get_center() if hero!=null else Vector2.ZERO

# The hero receiver wears the drop highlight (ui/drag_targets.gd::highlight: drag.highlight fill,
# accent.focus border) as its normal style while the dragged thing acts on the player.
func hero_lit() -> bool:
 var hero=hero_target()
 if hero==null: return false
 var style=hero.get_theme_stylebox("normal")
 var Palette=preload("res://ui/visual_theme.gd")
 return style is StyleBoxFlat and style.bg_color==Palette.color(&"drag.highlight") and style.border_color==Palette.color(&"accent.focus")

# A point of the blank battlefield (the BodyCardPlayArea receiver when one is up, else the stage
# rectangle it shares with CardCastZone) outside every actor, door and hint, in global
# coordinates; scanned on a 40 px grid so the release never lands on another receiver.
func blank_stage_point(zone_name: String="BodyCardPlayArea") -> Vector2:
 var zone=ui.find_child(zone_name,true,false)
 var rect: Rect2=zone.get_global_rect() if zone!=null else ui.layout.get_global_transform()*Rect2(384,74,1200,546)
 var taken=[]
 for id in ui.actor_targets:
  var actor=ui.actor_targets[id]
  if is_instance_valid(actor) and actor.is_visible_in_tree(): taken.append(actor.get_global_rect())
 for hint in ui.drag_hints:
  if is_instance_valid(hint) and hint!=zone and hint is Control and hint.is_visible_in_tree(): taken.append(hint.get_global_rect())
 # The zone is its parent's first child: any later input-taking control (a relic shortcut, a page
 # panel) over a point receives that release instead, so the point is not blank stage.
 if zone!=null: _input_rects(zone.get_parent(),zone,taken)
 var y=rect.position.y+20
 while y<rect.end.y:
  var x=rect.position.x+20
  while x<rect.end.x:
   var spot=Vector2(x,y)
   if not taken.any(func(r):return r.grow(4).has_point(spot)): return spot
   x+=40
  y+=40
 check(false,"DRAG blank_stage_point finds a blank battlefield point in "+zone_name+" "+str(rect))
 return rect.get_center()

# Input-taking controls under `node`, CanvasLayer subtrees included (a CanvasLayer is not a
# CanvasItem, yet its controls such as the information layer take the release).
func _input_rects(node: Node, skip: Node, out: Array) -> void:
 for child in node.get_children():
  if child==skip: continue
  if child is CanvasLayer:
   if child.visible: _input_rects(child,skip,out)
   continue
  if not child is CanvasItem or not child.is_visible_in_tree(): continue
  if child is Control and child.mouse_filter!=Control.MOUSE_FILTER_IGNORE: out.append(child.get_global_rect())
  _input_rects(child,skip,out)

func release_target(index: int=-1) -> void:
 if root.gui_is_dragging():
  var destination=Vector2(1050,90)
  var cast_zone=ui.find_child("CardCastZone",true,false)
  if cast_zone!=null:
   destination=cast_zone.get_global_rect().get_center()
  await move_mouse(destination,true)
  await mouse_button(destination,MOUSE_BUTTON_LEFT,false)
  return
 # A release that opened the restraint picker: the frame on the drag's part (or the one
 # reveal_drop_target named) submits. A cell index names a drop cell, which the picker has none of.
 if ui._body_overlay_mode()=="restraint":
  check(index<0,"RESTRAINT PICK release_target takes no cell index while the picker is open: index="+str(index))
  var id=drag_test_reveal;drag_test_reveal=""
  await settle_picker(id,drag_test_slot if id=="" else "")
  return
 if ui.drop_targets.is_empty(): return
 if index<0:
  var body=ui._body_at(drag_test_slot)
  var matching=ui.drop_targets.keys().filter(func(id):return Queries.fact_by_key(ui.view,id).payload.get("slot","") in body.slots)
  index=ui.drop_targets.keys().find(matching[0]) if not matching.is_empty() else 0
 await click_control(ui.drop_targets.values()[index])

# Rest hook: a real click on 「使用挂钩」 opens the pick layer for the hook (no drawer).
func open_hook_pick() -> void:
 await close_information()
 var button=ui.find_child("OpenRestHook",true,false)
 check(button!=null and not button.disabled,"HOOK the rest page offers a usable hook button")
 if button==null or button.disabled: return
 await click_control(button)

# The pick-layer part (PlayerPart_<group>) whose body group holds equipment `target`.
func hook_part(target: String) -> Button:
 for body in ui.view.body_groups:
  if body.targets.has(target): return ui.find_child("PlayerPart_"+body.id,true,false) as Button
 return null

# Real left click at the center of a control (pointer moves there first, so hover runs too).
func click_control(control: Control) -> void:
 var point=control.get_global_rect().get_center()
 await move_mouse(point)
 await mouse_button(point,MOUSE_BUTTON_LEFT,true)
 await mouse_button(point,MOUSE_BUTTON_LEFT,false)

# A real click on a hand card: a body-target card opens the body overlay's card mode (or
# resolves a unique target at once through the router).
func open_body_menu(uid: String) -> void:
 await close_information()
 await move_mouse(card_point(uid))
 var point=card_point(uid)
 await mouse_button(point,MOUSE_BUTTON_LEFT,true)
 await mouse_button(point,MOUSE_BUTTON_LEFT,false)

# What a player sees of `slot` before committing `uid`: a real click on the card opens card mode,
# the pointer rests on the part (its read-only detail: equipment, then each row with its cost or
# its reason), then leaves and Escape closes the menu with nothing committed. Empty when the part
# shows no detail.
func card_part_hover_text(uid: String, slot: String) -> String:
 await open_body_menu(uid);await frames()
 if ui._body_overlay_mode() not in ["card","restraint"]: return ""
 var part=restraint_frame(slot) if ui._body_overlay_mode()=="restraint" else null
 if part==null:
  if ui._body_overlay_mode()=="restraint": return ""
  await reveal_body(slot)
  part=ui.body_buttons[slot]
 var shown=await hover_detail(part)
 await move_mouse(Vector2(1500,70))
 await preload("res://tests/keyboard_ui_cases.gd").tap(self,KEY_ESCAPE)
 return shown

# A real click on the part holding `slot` in the open overlay (its region tab first when that
# region is not on show); the free-face pick grid clicks its PlayerPart_* button instead; the
# restraint picker clicks the frame of `id` (restraint_frame), else its frame on that part.
func pick_body_part(slot: String, id: String="") -> void:
 if ui._body_overlay_mode()=="restraint":
  var frame=restraint_frame(slot,id)
  check(frame!=null,"RESTRAINT PICK picker shows the requested frame: slot="+slot+" id="+id)
  if frame!=null: await click_control(frame)
  return
 if ui._body_overlay_mode()=="pick":
  var part=ui.find_child("PlayerPart_"+ui._body_at(slot).id,true,false)
  check(part!=null,"MENU PICK pick grid shows the part "+slot)
  if part!=null: await click_control(part)
  return
 await reveal_body(slot)
 await click_control(ui.body_buttons[slot])

# A card click or blank-stage release that opened the restraint picker: click the frame of `id`
# (a physical target id or fact key; "" = the focused or only selectable frame on `slot`, or the
# focused frame). No-op when the picker is not open.
func settle_picker(id: String="", slot: String="") -> void:
 if ui._body_overlay_mode()!="restraint": return
 var frame=restraint_frame(slot,id) if id!="" or slot!="" else null
 if frame==null:
  var picker=ui.find_child("RestraintPicker",true,false)
  if picker!=null and picker.focus_id!="": frame=picker.find_child("RestraintFrame_"+picker.focus_id,true,false)
 check(frame!=null,"RESTRAINT PICK picker shows the frame to settle: id="+id+" slot="+slot)
 if frame!=null: await click_control(frame)
 await frames()

# After a drag release: the row `key` is offered as a selectable frame of the open restraint picker.
func picker_offers(key: String) -> bool:
 var frame=restraint_frame("",key)
 return frame!=null and String(frame.get_meta("frame_kind",""))=="open"

# The restraint picker frame on the part holding `slot` (a selectable one first), or the frame of
# the restraint `id` (a physical target id or fact key; a link's fact key picks the end on its
# slot's part); null when none is shown.
func restraint_frame(slot: String, id: String="") -> Control:
 var picker=ui.find_child("RestraintPicker",true,false)
 if picker==null: return null
 if id!="":
  var payload: Dictionary=Queries.fact_by_key(ui.view,id).get("payload",{})
  var physical=String(payload.get("target",id))
  var direct=picker.find_child("RestraintFrame_"+physical,true,false)
  if direct!=null: return direct
  # A link end frame: the end on the part holding the row's slot (any end for a bare id).
  var end_part=String(ui._body_at(String(payload.slot)).id) if payload.has("slot") else ""
  for f in picker.find_children("RestraintFrame_*","",true,false):
   if String(f.get_meta("target",""))==physical and (end_part=="" or String(f.get_meta("body_id",""))==end_part): return f
  return null
 var body=ui._body_at(slot).id
 var frames=picker.find_children("RestraintFrame_*","",true,false).filter(func(f):return String(f.get_meta("body_id",""))==body)
 var usable=frames.filter(func(f):return String(f.get_meta("frame_kind",""))=="open")
 if not usable.is_empty(): return usable[0]
 return null if frames.is_empty() else frames[0]

# What the pointer resting on `control` (a restraint picker frame or a body part) shows: its
# detail panel, "" when none or when the control is null.
func hover_detail(control: Control) -> String:
 if control==null: return ""
 await move_mouse(control.get_global_rect().get_center());await frames()
 var term=ui.find_child("TermExplanation",true,false)
 return visible_text(term) if term!=null and ui.term_anchor==control else ""

# Plays a body-target card by real clicks only: click the card, click the part, and when the
# part lists several rows click the row `id` (a fact key or physical target id; empty picks the
# first row on that part). Stops as soon as a click submitted (the view version moved).
func play_body_card(uid: String, slot: String, id: String="") -> void:
 var version=ui.view.version
 await open_body_menu(uid)
 if ui.view.version==version and ui._body_overlay_mode()=="restraint":
  await pick_body_part(slot,id);return
 if ui.view.version!=version or ui._body_overlay_mode() not in ["card","pick"]: return
 await pick_body_part(slot)
 if ui.view.version!=version or ui.drop_targets.is_empty(): return
 var index=0
 if id!="": index=await reveal_drop_target(id)
 else:
  var body=ui._body_at(slot)
  var matching=ui.drop_targets.keys().filter(func(key):return Queries.fact_by_key(ui.view,key).payload.get("slot","") in body.slots)
  if not matching.is_empty(): index=ui.drop_targets.keys().find(matching[0])
 await click_control(ui.drop_targets.values()[index])

func reveal_drop_target(id: String) -> int:
 # The release opened the restraint picker: remember the requested restraint; release_target
 # presses its frame (revealing previews only, like a drop cell).
 if ui._body_overlay_mode()=="restraint":
  drag_test_reveal=id
  return -1
 # start_drag already acted on the only usable row: no cell is left to reveal.
 if drag_test_committed and ui.drop_targets.is_empty(): return -1
 var key=id
 if not ui.drop_targets.has(key):
  var physical=Queries.fact_by_key(ui.view,id).get("payload",{}).get("target",id)
  var matches=ui.drop_targets.keys().filter(func(entry_key):return Queries.fact_by_key(ui.view,entry_key).get("payload",{}).get("target","")==physical)
  if not matches.is_empty(): key=matches[0]
 var index=ui.drop_targets.keys().find(key)
 check(index>=0,"requested physical target appears in drag popout")
 if index<0: return 0
 var button=ui.drop_targets[key]
 var ancestor=button.get_parent()
 while ancestor!=null and not ancestor is ScrollContainer: ancestor=ancestor.get_parent()
 if ancestor!=null: ancestor.ensure_control_visible(button)
 await frames()
 await move_mouse(button.get_global_rect().get_center(),root.gui_is_dragging())
 return index

func start_practice(node_name: String) -> void:
 await open_menu()
 var opener=ui.find_child("OpenRestart",true,false)
 # A menu without the entry is a red, not a null access that hides the earlier verdicts.
 if opener==null:
  check(false,"UI ROUTE start_practice: the open menu offers OpenRestart")
  return
 opener.pressed.emit(); await frames()
 var entry=ui.find_child(node_name,true,false)
 check(entry!=null and entry.is_visible_in_tree(),"practice entry visible: "+node_name)
 if entry==null: return
 var ancestor=entry.get_parent()
 while ancestor!=null and not ancestor is ScrollContainer: ancestor=ancestor.get_parent()
 if ancestor!=null: ancestor.ensure_control_visible(entry)
 await frames()
 var point=entry.get_global_rect().get_center()
 await move_mouse(point)
 await mouse_button(point,MOUSE_BUTTON_LEFT,true)
 await mouse_button(point,MOUSE_BUTTON_LEFT,false)

func finish_ui_room() -> void:
 if ui.view.phase in ["shop","treasure"]: check(await click("service",{"op":"leave"}),"UI ROUTE leaves service room through real action")
 if ui.view.phase=="rest_choice": check(await click("rest_begin"),"UI ROUTE selects rest duration")
 if ui.view.phase=="rest": check(await click("finish_rest"),"UI ROUTE leaves rest through real action")
 if ui.view.phase=="event":
  for step in range(30):
   if ui.view.phase!="event": break
   var next=preload("res://tests/route_driver.gd").event_action(ui.view.display_facts)
   check(not next.is_empty(),"UI ROUTE event has an available real step")
   if next.is_empty(): break
   var version=ui.view.version
   var committed=await click("event",next.payload)
   check(committed and ui.view.version>version,"UI ROUTE real event step commits once")
   if not committed or ui.view.version==version: break
  check(ui.view.phase!="event","UI ROUTE event resolves before travel")
 var guard=0
 while ui.view.phase=="battle" and guard<10:
  guard+=1
  if ui.view.energy==0:
   check(await click("end"),"UI ROUTE exhausted energy advances through a real turn")
   continue
  if preload("res://tests/route_driver.gd").shorten_persistent_enemies(ui.game):
   var attack=preload("res://tests/route_driver.gd").attack(ui.game)
   check(not attack.is_empty(),"UI ROUTE shortened guard requires legal real attack")
   if attack.is_empty(): return
   ui.selected_enemy=attack.payload.enemy;ui.render();await frames()
   check(await click("attack",{"type":attack.payload.type,"enemy":attack.payload.enemy}),"UI ROUTE actual attack defeats guard fixture")
  else: check(await click("end"),"end encounter round")
 if ui.view.phase=="reward": check(await click("reward",{"type":"skip"}),"skip optional reward")
 for i in range(20):
  var preparation=preload("res://tests/route_driver.gd").prepare_action(ui.game)
  if preparation.is_empty(): break
  var p=preparation.payload
  if p.kind=="card":
   if ui.card_faces.get(p.uid,false): await flip(p.uid)
   await play_body_card(p.uid,p.slot,preparation.key)
   check(not ui.card_buttons.has(p.uid),"UI ROUTE preparation consumes actual escape card")
  else:
   if p.kind=="manual": ui.selected_card=""
   check(await click(p.kind,{"target":p.target} if p.has("target") else {}),"UI ROUTE actual preparation action")
 if ui.view.phase=="prepare": check(await click("finish_prepare"),"finish preparation early")
 while ui.view.phase=="pack":
  var choice=preload("res://tests/route_driver.gd").packing_action(ui.game)
  check(not choice.is_empty(),"UI ROUTE packing has a legal next action")
  if choice.is_empty(): return
  var version=ui.view.version
  var committed=await click(choice.payload.kind,choice.payload)
  check(committed and ui.view.version>version,"UI ROUTE completes actual discard or packing through its visible button")
  if not committed or ui.view.version==version: return

# One battle action by real presses: its leaf (action_button), then for an attack or a spell the
# enemy it aims at (the hero for a row without one). `extra` narrows the usable row; without a form
# the armed one is taken, without an enemy the selected one, else the first usable row. True once
# the action was submitted (the view version moved).
func act(kind: String, extra: Dictionary={}, settle_feedback: bool=true) -> bool:
 var rows=ui.view.display_facts.filter(func(c):return c.payload.kind==kind and c.valid and extra.keys().all(func(k):return c.payload.get(k)==extra[k]))
 var rank=func(c):return (2 if int(c.payload.get("form",0))==int(ui.attack_forms.get(String(c.payload.get("type","")),0)) else 0)+(1 if String(c.payload.get("enemy",""))==ui.selected_enemy else 0)
 var order=range(rows.size());order.sort_custom(func(a,b):return rank.call(rows[a])>rank.call(rows[b]) if rank.call(rows[a])!=rank.call(rows[b]) else a<b)
 for i in order:
  var c: Dictionary=rows[i]
  var id={"attack":"BasicAttack_%s_%s" % [c.payload.get("type",""),c.payload.get("form",0)],"calm":"DeepBreath","posture":"Posture_%s%s" % [c.payload.get("dest",""),"_wall" if c.payload.get("wall",false) else ""],"wall_move":"WallMove_%s" % c.payload.get("direction","")}[kind]
  var leaf=action_button(id,"node") as BaseButton
  if leaf==null or leaf.disabled: continue
  var version=ui.view.version
  if not tap(leaf): continue
  if kind=="attack" and not c.payload.get("charge_action",false):
   var foe=String(c.payload.get("enemy",""))
   var actor=ui.actor_targets.get(foe if foe!="" else "hero")
   if actor==null or not tap(actor): return false
   # A row aimed at a restraint goes on in the picker the hero opens.
   if foe=="":
    await frames();await settle_picker(String(c.payload.get("target","")))
  await frames(2,settle_feedback)
  return ui.view.version!=version
 return false

# A real left click on a control without waiting a frame. False, and nothing pressed, when the
# pointer reaches another control there (a drawer or an overlay in front).
func tap(control: Control) -> bool:
 var point=control.get_global_rect().get_center()
 var motion=InputEventMouseMotion.new();motion.position=point;motion.global_position=point;motion.relative=point-mouse_position
 mouse_position=point;root.push_input(motion,true)
 var top=root.gui_get_hovered_control()
 if top==null or not (top==control or control.is_ancestor_of(top)): return false
 for pressed in [true,false]:
  var event=InputEventMouseButton.new();event.position=point;event.global_position=point
  event.button_index=MOUSE_BUTTON_LEFT;event.pressed=pressed;event.button_mask=MOUSE_BUTTON_MASK_LEFT if pressed else 0
  root.push_input(event,true)
 return true

# The only test path to the nodes of the action tree. The tree is folded by default and shows the
# leaves of one category, so this opens it with a real click on the orb and unfolds the leaf's
# category with a real click on it. group "node" takes a node name (BasicAttack_<type>[_<form>],
# DeepBreath, Posture_*, WallMove_*, ActionCategory_*, ManualRelease, AttackActions); "attack" takes
# an attack type and "posture" a destination. An attack without a form means the armed form. Null
# when the tree does not offer the node or cannot be reached.
func action_button(type: String, group: String="attack", destination: String="") -> Control:
 if not is_instance_valid(ui): return null
 var id={"node":type,"attack":"BasicAttack_"+type,"posture":"Posture_"+destination,"pressure":"DeepBreath"}[group]
 if not ui.action_menu_open:
  var entry=ui.find_child("ActionMenuButton",true,false)
  # Only a reachable orb is clicked: under an open drawer or overlay the click would land on that
  # layer (a drawer's dismiss surface closes it) and silently change the fixture.
  if entry!=null and entry.is_visible_in_tree():
   if not tap(entry): return ui.find_child(id,true,false)
   check(ui.action_menu_open,"ACTION TREE a real click on the orb opens the tree")
 if id.begins_with("BasicAttack_") and not id.get_slice("_",id.get_slice_count("_")-1).is_valid_int(): id+="_%d" % int(ui.attack_forms.get(id.trim_prefix("BasicAttack_"),0))
 var tree=ui._action_tree()
 if tree!=null and tree.node(id)==null:
  for category in ["attack","cast","self"]:
   if tree._leaves_of(category).any(func(leaf):return leaf.id==id): tap(tree.node(tree.CATEGORY+category))
 return ui.find_child(id,true,false)

# The only way a check folds an open action tree: a real click on the orb. The first press on the page
# only folds the tree, so a check calls this before it presses a card, a menu entry or a status under
# it. Does nothing when the tree is already folded.
func fold_action_tree() -> void:
 if not is_instance_valid(ui) or not ui.action_menu_open: return
 var entry=ui.find_child("ActionMenuButton",true,false)
 check(entry!=null and tap(entry) and not ui.action_menu_open,"ACTION TREE a real click on the orb folds the tree")

func drag_control_to(button: Control, actor: String) -> void:
 check(button!=null and button.is_visible_in_tree(),"fixed action drag source is a visible leaf of the action tree")
 await lift(button.get_global_rect().get_center())
 check(root.gui_is_dragging(),"fixed action native drag starts")
 var point=ui.actor_targets[actor].get_global_rect().get_center()
 await move_mouse(point,true)
 await mouse_button(point,MOUSE_BUTTON_LEFT,false)

func drop_card_on_actor(uid: String, actor: String) -> void:
 await close_information()
 await lift(card_point(uid))
 check(root.gui_is_dragging(),"card drag to actor starts")
 var point=ui.actor_targets[actor].get_global_rect().get_center()
 await move_mouse(point,true)
 await mouse_button(point,MOUSE_BUTTON_LEFT,false)

func _actor_drag_tests() -> void:
 ui.restart(20260906)
 await frames()
 check(ui.selected_enemy=="enemy_1","initial clicked target belt")
 await drag_control_to(action_button("strike"),"enemy_2")
 check(ui.game._enemy("enemy_1").hp==30 and ui.game._enemy("enemy_2").hp==22 and ui.view.energy==2,"drag targets actual enemy not preselected enemy")
 await drag_control_to(action_button("fireball"),"enemy_2")
 check(ui.game._enemy("enemy_2").hp==10 and ui.view.energy==1 and ui.view.mana==90,"drag first spell pays one energy and its magic once")
 var before=JSON.stringify(ui.game.state)
 await drag_control_to(action_button("strike"),"hero")
 check(JSON.stringify(ui.game.state)==before,"offensive action cannot target player")
 await drag_control_to(action_button("strike"),"enemy_2")
 check(not ui.game._enemy("enemy_2").gone and ui.game._enemy("enemy_2").hp==2 and ui.view.energy==0,"drag damage preserves the strengthened enemy until the final hit")
 await drag_control_to(action_button("fireball"),"enemy_2")
 check(ui.game._enemy("enemy_2").gone and ui.view.phase=="battle" and ui.view.energy==0 and ui.view.mana==80,"drag second spell can defeat selected enemy at zero energy while paying magic")
 await click("end")
 before=JSON.stringify(ui.game.state)
 ui.render();await frames()
 check(not ui.actor_targets.has("enemy_2") and JSON.stringify(ui.game.state)==before,"departed enemy has no drop target and rendering preserves state")
 var energy=ui.view.energy
 var round_number=ui.view.round
 var posture_cost=Queries.select(ui.view,"posture",{"dest":"sit","wall":false})[0].cost
 await lift(action_button("","posture","sit").get_global_rect().get_center())
 var hero_spot=ui.actor_targets.hero.get_global_rect().get_center()
 await move_mouse(hero_spot,true)
 await capture("ui-posture-drag-hero.png")
 await mouse_button(hero_spot,MOUSE_BUTTON_LEFT,false);await frames()
 check(ui.view.posture=="sit" and ui.view.energy==energy-posture_cost and ui.view.round==round_number,"posture drag onto player uses normal rules")
 await capture("ui-09-actor-actions.png")

 ui.restart(20260906)
 var wrist=ui.game.add_fixture("wrist",8)
 ui.render();await frames()
 var uid=ui.view.hand.filter(func(card):return card.type=="slip")[0].uid
 if ui.card_faces.get(uid,false): await flip(uid)
 check(Queries.find(ui.view,"card",{"uid":uid,"free":false,"target":wrist.id}).valid,"ACTOR bound escape fixture has a valid restraint target before rejecting an enemy")
 # A body card released over an enemy lands as on blank battlefield (body_layout::drag_overlay).
 if not ui.card_faces.get(uid,false): await flip(uid)
 before=JSON.stringify(ui.game.state)
 await drop_card_on_actor(uid,"hero")
 check(not ui.player_pick and ui.view.energy==2 and ui.game.state.next_energy==1 and not ui.card_buttons.has(uid),"hero free card resolves directly without target selection")
 await click("end")
 uid=ui.view.hand.filter(func(c):return c.type=="strain")[0].uid
 # The picker screenshot uses explicit equal targets, not a random enemy's chosen slot.
 ui.game.state.equipment=ui.game.state.equipment.filter(func(e):return e.slot!="wrist")
 ui.game.add_fixture("wrist",1);ui.game.add_fixture("wrist",1)
 ui.game._cleanup();ui.render();await frames()
 # A click opens the restraint picker (a hero release equals it: body_layout::drag_overlay), the
 # same one a blank-battlefield release opens; both wrist pieces listed and the second picked alone
 # are baseline's "bound drag removes exact second equipment", whose comment names the splash check.
 await open_body_menu(uid)
 check(ui._body_overlay_mode()=="restraint","RESTRAINT PICK _actor_drag_tests: a click on the bound strain card opens the restraint picker before ui-10-player-picker.png")
 await capture("ui-10-player-picker.png")

func _instant_free_tests() -> void:
 ui.restart(20260906); await frames()
 var uid=ui.view.hand.filter(func(c):return c.type=="slip")[0].uid
 if not ui.card_faces.get(uid,false): await flip(uid)
 ui.card_buttons[uid].pressed.emit(); await frames()
 check(ui.view.energy==2 and ui.game.state.next_energy==1 and not ui.player_pick,"click free card instant use")
 ui.restart(20260906); await frames()
 ui.game.add_fixture("mouth",4); ui.render(); await frames()
 uid=ui.view.hand.filter(func(c):return c.type=="ease")[0].uid
 if not ui.card_faces.get(uid,false): await flip(uid)
 var before=JSON.stringify(ui.game.state)
 ui.card_buttons[uid].pressed.emit(); await frames()
 check(ui.game.state.temporary_mana==10 and not ui.card_buttons.has(uid),"instant free preparation does not roll mouth casting")
 ui.restart(20260906);await frames()
 ui.game.add_fixture("fingers",4)
 var gesture=preload("res://tests/curse_cases.gd").give(ui.game,"unlock")
 for zone in ["draw","discard","exhaust"]: ui.game.state[zone]=ui.game.state[zone].filter(func(c):return c.uid!=gesture.uid)
 if not ui.game.state.hand.any(func(c):return c.uid==gesture.uid): ui.game.state.hand.append(gesture)
 ui.render();await frames()
 uid=gesture.uid
 if not ui.card_faces.get(uid,false): await flip(uid)
 before=JSON.stringify(ui.game.state)
 await drop_card_on_actor(uid,"hero")
 check(JSON.stringify(ui.game.state)==before,"invalid free spell drag does not pay")
 ui.restart(20260906); await frames()
 uid=ui.view.hand.filter(func(c):return c.type=="slip")[0].uid
 if not ui.card_faces.get(uid,false): await flip(uid)
 ui.game.state.energy=0; ui.render(); await frames()
 before=JSON.stringify(ui.game.state)
 ui.card_buttons[uid].pressed.emit(); await frames()
 check(JSON.stringify(ui.game.state)==before,"instant free card still requires energy")

func _rest_ui_tests() -> void:
 ui.restart(20260906); await frames()
 print("UI BASELINE: checking rest-room route and tools")
 # Room boundary fixture keeps this test focused; complete climbs use the route tests.
 var parent=ui.game.state.rooms.filter(func(r):return "rest" in r.next)[0]
 ui.game._discard_end();ui.game.state.room=parent.id;ui.game.state.phase="map";ui.game.state.completed_rooms=[parent.id]
 ui.game.add_fixture("ankle",4);ui.game.add_fixture("forearm",4)
 ui.render();await frames()
 check(await click("depart",{"room":"rest"}),"rest route selectable")
 while ui.view.phase=="travel": await click("travel_step")
 check(await click("rest_begin"),"rest route starts six turns after choosing no bonus")
 check(ui.view.phase=="rest" and ui.view.rest_left==6 and ui.view.hook_uses==3,"rest UI starts six turns and three hooks")
 await capture("ui-11-rest-room.png")
 # Use a physical card so a separate spell-body restriction cannot mask the rest rule.
 var uid=ui.view.hand.filter(func(c):return c.type in ["strain","slip"])[0].uid
 await flip(uid)
 var before=JSON.stringify(ui.game.state)
 ui.card_buttons[uid].pressed.emit(); await frames()
 check(JSON.stringify(ui.game.state)==before and ui.notice.contains("休息房"),"rest UI rejects free effects")
 var hook=ui.find_child("OpenRestHook",true,false)
 check(hook!=null,"rest UI offers the hook button")
 check(await click("hook"),"real hook action from UI")
 check(ui.view.hook_uses==2,"hook counter updates")
 await capture("ui-12-hook-targets.png")
 ui.game._gain_tool("saw");ui.render();await frames()
 check(ui.view.items.size()==1,"tool fixture available in the rest room")
 await capture("ui-13-field-tool.png")
 ui.show_items=false; ui.render(); await frames()
 check(await click("finish_rest") and ui.view.phase=="map","leave rest early")
 check(await click("depart",{"room":ui.game.room_data("rest").next[0]}),"rest connects back to tower")
 while ui.view.phase=="travel": await click("travel_step")
 check(ui.view.phase=="battle" and ui.view.encounter==2,"rest did not add fake battle or reward")

func _index_boundary_tests() -> void:
 ui.restart(42)
 await frames()
 var before=JSON.stringify(ui.game.state)
 var old_version=ui.view.version
 var old_action=Queries.find(ui.view,"attack",{"type":"strike","enemy":"enemy_1"})
 check(not old_action.is_empty() and Queries.find(ui.view,"attack",{"enemy":"missing"}).is_empty(),"indexed targets distinguish actual enemy from missing enemy")
 check(Queries.select(ui.view,"item").is_empty(),"empty action group stays empty")
 ui.show_deck=true; ui.render(); await frames()
 check(JSON.stringify(ui.game.state)==before,"UI redraw does not advance rules or random cursors")
 var finish=Queries.find(ui.view,"flow",{"kind":"end"})
 check(ui.game.dispatch(ui.game.command(finish.payload,old_version),old_version).ok,"external turn advances state for stale UI test")
 before=JSON.stringify(ui.game.state)
 ui.command_router.emit(String(old_action.payload.get("kind","")),old_action,old_version)
 await frames()
 check(JSON.stringify(ui.game.state)==before and ui.notice!="","stale displayed action rejected without spending")
 check(ui.view.version==ui.game.state.version and ui.view.energy==ui.game.state.energy,"failed submission refreshes displayed snapshot")
 check(ui._attack_drop_candidate({"version":old_version,"action_type":"strike"},"enemy_1").is_empty(),"old drag rejected after index replacement")
 var current=Queries.find(ui.view,"attack",{"type":"strike","enemy":"enemy_1"})
 check(not current.is_empty() and not Queries.fact_by_key(ui.view,String(current.get("key",""))).is_empty(),"current action index rebuilt after state change")

func visible_text(node: Node) -> String:
 var result=""
 if node==null: return result
 if node is Control and not node.is_visible_in_tree(): return result
 if node is Label or node is Button: result+=node.text+"\n"
 for child in node.get_children(): result+=visible_text(child)
 return result

func _equipment_practice_tests() -> void:
 await open_menu()
 ui.find_child("OpenRestart",true,false).pressed.emit(); await frames()
 var entry=ui.find_child("StartEquipmentPractice",true,false)
 check(entry!=null and entry.is_visible_in_tree(),"practice entry visible in restart menu")
 ui.seed_field.text="invalid"; ui.seed_field.text_changed.emit("invalid"); await frames()
 check(entry.disabled and visible_text(ui.layout).contains("有效的整数种子"),"invalid practice seed disables start with explanation")
 ui.seed_field.text="42"; ui.seed_field.text_changed.emit("42"); await frames()
 check(not entry.disabled,"valid seed restores practice entry")
 var point=entry.get_global_rect().get_center()
 await capture("ui-16-practice-menu.png")
 await move_mouse(point)
 await mouse_button(point,MOUSE_BUTTON_LEFT,true)
 await mouse_button(point,MOUSE_BUTTON_LEFT,false)
 await frames()
 check(ui.view.practice and ui.view.phase=="rest" and ui.view.rest_left==6 and ui.view.items.size()==2,"real practice button starts configured room")
 check(ui.view.encounter==0 and ui.view.reward_count==0 and ui.view.route.is_empty(),"practice UI isolated from tower progress")
 var taped=await inspect_texts("calf")
 check(taped.contains("纸质胶带") and taped.contains("胶带请使用适用的解除牌或工具。"),"a detail card keeps the material and the exact reason a bare hand cannot release the piece")
 await capture("ui-14-equipment-practice.png")
 var plastic=ui.game.state.equipment.filter(func(e):return e.template=="cable_tie")[0].id
 var stone=ui.view.items[0].id
 var saw=ui.view.items[1].id
 # Inventory tools act only after conversion into hand cards (core/item_cards.gd::conversion);
 # the material gate of the played card is core/item_cards.gd::reason.
 ui.show_items=true; ui.selected_item=stone; ui.render(); await frames()
 check(await click("item_use",{"item":stone}) and ui.game._item(stone).is_empty(),"stone converts into a hand card from the bag")
 var stone_card=ui.game.state.hand.back().uid
 ui.selected_item=saw; ui.render(); await frames()
 check(await click("item_use",{"item":saw}) and ui.game._item(saw).is_empty(),"saw converts into a hand card from the bag")
 var saw_card=ui.game.state.hand.back().uid
 ui.show_items=false; ui.render(); await frames()
 var cut=Queries.find(ui.view,"card",{"uid":stone_card,"target":plastic,"free":false})
 check(not cut.is_empty() and not cut.valid and cut.reason=="请选择适用材料。","incompatible stone card keeps the formal material reason on plastic")
 await capture("ui-15-material-tools.png")
 if ui.card_faces.get(saw_card,false): await flip(saw_card)
 var saw_cut=Queries.find(ui.view,"card",{"uid":saw_card,"target":plastic,"free":false})
 check(not saw_cut.is_empty() and saw_cut.valid,"saw card offers its hand-held cut on plastic")
 await play_body_card(saw_card,ui.game._equipment(plastic).slot,saw_cut.key)
 # The card deals the saw's full damage in one cut (core/item_cards.gd::resolve), removing the basic tie.
 check(ui.game._equipment(plastic).is_empty() and ui.view.energy==3,"saw card cuts plastic from UI at zero energy")
 var slip=ui.view.hand.filter(func(c):return c.type=="slip")[0].uid
 await start_drag(slip,"calf")
 await release_target()
 check(ui.game.equipment_at("calf").is_empty() and ui.view.energy==2,"native card drag slips off actual tape")
 var rope=ui.game.equipment_at("wrist")[0].id
 check(await click("hook",{"target":rope}) and ui.game._equipment(rope).is_empty(),"hook removes tier-one rope through normal rule")
 check(await click("finish_rest") and ui.view.phase=="cleared" and ui.view.reward_count==0,"practice exit ends exercise without awarding combat reward")
 check(visible_text(ui.layout).contains("装备练习结束") and not visible_text(ui.layout).contains("抵达试炼出口"),"practice ending uses its own accurate text")
 ui.restart(42); await frames()
 check(not ui.view.practice and ui.view.phase=="battle" and ui.view.items.is_empty(),"returning to tower resets practice equipment and tools")

func _new_encounter_map_tests() -> void:
 ui.restart(42); await frames()
 await finish_ui_room()
 var graph=ui.find_child("TowerRoute",true,false)
 var scroll=ui.find_child("TowerMapScroll",true,false)
 check(graph!=null and scroll!=null and graph.buttons.size()==ui.view.route.size(),"MAP every room has a clickable icon")
 var before=JSON.stringify(ui.game.state)
 var point=Vector2.ZERO
 graph=ui.find_child("TowerRoute",true,false); scroll=ui.find_child("TowerMapScroll",true,false)
 scroll.scroll_vertical=0; await frames()
 point=graph.buttons.exit.get_global_rect().get_center()
 await move_mouse(point); await mouse_button(point,MOUSE_BUTTON_LEFT,true); await mouse_button(point,MOUSE_BUTTON_LEFT,false)
 check(ui.route_focus=="exit" and JSON.stringify(ui.game.state)==before and Queries.find(ui.view,"route",{"room":"exit"}).is_empty(),"MAP future room inspection never bypasses route eligibility")
 check(ui.find_child("TowerMapScroll",true,false).scroll_vertical==0,"MAP inspecting nodes preserves scroll position")
 await capture("ui-19-spire-map.png")
 var overview=ui.find_child("MapOverview",true,false)
 point=overview.get_global_rect().get_center()
 await move_mouse(point); await mouse_button(point,MOUSE_BUTTON_LEFT,true); await mouse_button(point,MOUSE_BUTTON_LEFT,false)
 graph=ui.find_child("TowerRoute",true,false)
 check(graph.compact and graph.rooms.size()>=25 and JSON.stringify(ui.game.state)==before,"MAP overview fits entire generated tower without changing state")
 await capture("ui-20-full-tower.png")
 var locate=ui.find_child("MapLocate",true,false)
 point=locate.get_global_rect().get_center()
 await move_mouse(point); await mouse_button(point,MOUSE_BUTTON_LEFT,true); await mouse_button(point,MOUSE_BUTTON_LEFT,false)
 graph=ui.find_child("TowerRoute",true,false)
 check(not graph.compact and ui.route_focus=="entrance" and ui.find_child("TowerMapScroll",true,false).scroll_vertical>500,"MAP locate restores detailed current floor after overview")
 check(await click("depart",{"room":"west"}),"MAP node activation directly enters selected branch")
 while ui.view.phase=="travel": await click("travel_step")
 check(ui.view.enemies[0].type=="rope" and ui.view.enemies[1].type=="tape","ENEMY mixed encounter appears on actual route")
 var rope=ui.view.enemies[0].id
 var eyes=ui.view.enemies[1].id
 check(ui.actor_targets.has(rope) and ui.actor_targets.has(eyes) and ui.view.enemies[1].template=="tape","ENEMY new actor targets and public charge visible")
 await capture("ui-17-rope-blindfold.png")
 for i in range(3): await click("end")
 check(ui.view.phase=="battle" and not ui.game._enemy(eyes).gone and not ui.game._enemy(rope).gone and ui.game._enemy(eyes).stage==4,"ENEMY both material enemies reach final attachment after preparation")
 check(ui.view.reward_count==1 and not ui.view.enemies[0].intent_icons.is_empty(),"ENEMY one departure gives no extra reward and keeps public intent")
 await finish_ui_room()
 check(await click("depart",{"room":"landing"}),"ENEMY route reaches double rope encounter")
 while ui.view.phase=="travel": await click("travel_step")
 var first=ui.view.enemies[0].id
 var second=ui.view.enemies[1].id
 check(first!=second and ui.view.enemies[0].type=="rope" and ui.view.enemies[1].type=="rope" and ui.view.enemies[0].name!=ui.view.enemies[1].name,"DOUBLE two ropes visible with distinct identities")
 await capture("ui-18-double-rope.png")
 # Seated kick retains interruption; standing justice kick no longer has it.
 ui.game.state.equipment.clear(); ui.game.state.posture="sit"; ui.render(); await frames()
 var first_hp=ui.game._enemy(first).hp
 await drag_control_to(action_button("kick"),second)
 check(ui.game._enemy(first).hp==first_hp and ui.game._enemy(second).hp<first_hp and not ui.game._enemy(first).intent.delayed and ui.game._enemy(second).intent.delayed,"DOUBLE native drag damages and interrupts exact second rope")
 check(await click("end") and ui.game._enemy(first).stage==2 and ui.game._enemy(second).stage==1,"DOUBLE independent phases remain correct after real drag")
 ui.show_route=true; ui.render(); await frames()
 check(not ui.candidate_buttons.values().any(func(b):return b.text=="结束回合"),"MAP viewing route does not overlay combat controls on paper")
 before=JSON.stringify(ui.game.state)
 graph=ui.find_child("TowerRoute",true,false)
 graph.buttons.rest.pressed.emit(); await frames()
 check(JSON.stringify(ui.game.state)==before and Queries.select(ui.view,"route").is_empty(),"MAP battle inspection cannot move between rooms")

# Test-only isolation of the window from the OS, the one copy for every host that drives this window
# (tests/recipe_driver.gd calls it too). OS input events are dropped, so OS cursor traffic never
# replaces the scripted pointer. A click on the window cannot activate it, so no click brings the
# application focus-out that ends such an activation. On Windows the main window answers
# WM_MOUSEACTIVATE with MA_NOACTIVATE from then on, also after a window mode or size change;
# setting the flag also hides the window until such a change shows it again, and the viewport still
# renders. Notifications the tests send themselves still reach the product, and every test event
# still enters the real Viewport/Control input path.
func isolate_os_input() -> void:
 DisplayServer.window_set_input_event_callback(func(event):
  if event is InputEventMouse: external_mouse_events+=1)
 DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)

# Application focus-outs reach this main loop during startup, before isolate_os_input sets its flag
# (where those come from is not established). None has been seen after the flag is set, but the
# flag does not make a window that already has the foreground give it up, so one can still arrive
# when the window started in the foreground and another window is activated later.
# The engine also propagates each to every node (ui/touch_input.gd::_notification cancels a
# scripted touch on it); recording here changes none of that.
# Both hosts (this script and tests/recipe_driver.gd, which extends it) record each for the
# `UI INPUT:` line: its ms since started_at, then in brackets the UI suite running and "before
# isolation" while isolate_os_input has not yet set the flag (no brackets when neither holds).
# Nothing is judged or retried on them. A test calling a node's _notification directly never
# reaches the main loop, so it is not recorded.
func _notification(what: int) -> void:
 if what!=NOTIFICATION_APPLICATION_FOCUS_OUT: return
 var notes=[running_suite] if running_suite!="" else []
 if not DisplayServer.window_get_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS): notes.append("before isolation")
 application_focus_outs.append("%d ms" % (Time.get_ticks_msec()-started_at)+(" (%s)" % ", ".join(notes) if not notes.is_empty() else ""))

func _run() -> void:
 var selected: Array=["home"]
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--screenshots="): screenshots=Array(arg.trim_prefix("--screenshots=").split(",",false))
  if arg.begins_with("--ui-suite="): selected=Array(arg.trim_prefix("--ui-suite=").split(",",false))
 if selected.is_empty() or selected.any(func(name):return name!="all" and not UI_MODULES.has(name)):
  check(false,"Unknown or empty UI check suite");finish_checks();return
 print("UI SCREENSHOTS: "+("none" if screenshots.is_empty() else ",".join(screenshots)))
 print("UI SCOPE: "+",".join(UI_MODULES.keys().filter(func(name):return "all" in selected or name in selected)))
 if "--list-only" in OS.get_cmdline_user_args():
  for name in UI_MODULES:
   if "all" in selected or name in selected: print("  %s [%s]" % [name,preload("res://tests/suite_selection.gd").stage(name)])
  print("PLAN ONLY: no UI tests executed")
  quit(0);return
 isolate_os_input()
 root.size=Vector2i(1600,900)
 ui=load("res://main.tscn").instantiate()
 ui.persistence_enabled=false
 ui.feedback_duration=0.04
 ui.game_factory=preload("res://tests/game_fixture.gd")
 ui.game=ui.game_factory.new()
 root.add_child(ui)
 await frames()
 if engine_errors.count()>0: finish_checks();return
 # The window runs with persistence off, so startup leaves the Master bus alone; apply the user-directory
 # preset here through the product reader and the one bus writer, so acceptance runs can start muted.
 var audio_prefs=preload("res://ui/display_settings.gd").new()
 if audio_prefs._read_settings(audio_prefs.path): audio_prefs.apply_master_bus()
 master_bus=[AudioServer.is_bus_mute(0),AudioServer.get_bus_volume_db(0)]
 print("UI MASTER BUS PRESET: muted=%s db=%s" % master_bus)
 DirAccess.make_dir_recursive_absolute("res://build")
 await module_checks(selected)
 finish_checks()

func _baseline_tests() -> void:
 check(ui.card_buttons.size()==5 and ui.view.body_groups.size()==14,"hand and left body slots visible")
 check(ui.body_buttons.wrist.get_global_rect().position.x<355,"equipment on left")
 check(ui.find_child("MoonlitGallery",true,false)!=null and preload("res://ui/pixel_art.gd").HERO_POSES.size()==3,"ART gallery and three supplied pose cutouts are loaded")
 await capture("ui-01-battle.png")
 # The free-face slip grants next-turn energy for one energy (data/card_rules.gd SPECS.slip free_effects).
 var uid=ui.view.hand.filter(func(c):return c.type=="slip")[0].uid
 var before=JSON.stringify(ui.game.state)
 await flip(uid)
 check(not ui.card_faces.get(uid,false),"right click switches drawn free card to bound face")
 await flip(uid)
 check(ui.card_faces.get(uid,false),"right click switches back to free face")
 check(JSON.stringify(ui.game.state)==before,"flipping costs nothing")
 await start_drag(uid,"thigh")
 await capture("ui-02-free-drag.png")
 await release_target()
 check(ui.view.energy==2 and ui.game.state.next_energy==1 and not ui.card_buttons.has(uid),"free drag spends exact card and energy")
 check(await click("end"),"end first turn")
 # Target-frame geometry needs two wrist items; enemies now choose random legal positions.
 ui.game.state.equipment.clear()
 ui.game.add_fixture("wrist",4,10,false)
 ui.game.add_fixture("wrist",4,10,false)
 ui.render(); await frames()
 var strain=ui.view.hand.filter(func(c):return c.type=="strain")[0]
 uid=strain.uid
 await flip(uid)
 before=JSON.stringify(ui.game.state)
 await lift(card_point(uid))
 await move_mouse(ui.body_buttons.wrist.get_global_rect().get_center(),true)
 await mouse_button(ui.body_buttons.wrist.get_global_rect().get_center(),MOUSE_BUTTON_LEFT,false)
 check(JSON.stringify(ui.game.state)==before,"wrong card face drop on occupied body remains rejected unchanged")
 await flip(uid)
 # The bound strain released on blank battlefield opens the restraint picker: both same-spec wrist
 # pieces are selectable frames, found by stable id (RestraintFrame_<id>), and a click on the second
 # removes the second alone (the first stays) for one energy; the splash onto the first is
 # card_splash's "SPLASH UI native drop damages primary and collateral for one payment". A release
 # outside every receiver costing nothing is card_interaction's CARD CANCEL; the picker's exits are
 # body_layout's restraint_pick_exit.
 var pair=ui.game.equipment_at("wrist").map(func(e):return e.duplicate())
 var energy=ui.view.energy
 await start_drag(uid,"wrist")
 var picker=ui.find_child("RestraintPicker",true,false)
 var listed=pair.map(func(e):return picker.find_child("RestraintFrame_"+String(e.id),true,false) if picker!=null else null)
 check(pair.size()==2 and listed.all(func(f):return f!=null and String(f.get_meta("frame_kind",""))=="open"),"two equipment frames for two items")
 await capture("ui-03-two-targets.png")
 if listed.size()==2 and listed[1]!=null: await click_control(listed[1]);await frames()
 var kept=ui.game.equipment_at("wrist")
 check(ui.view.energy==energy-1 and kept.size()==1 and kept[0].id==pair[0].id and not ui.card_buttons.has(uid),"bound drag removes exact second equipment: "+str([energy,ui.view.energy,pair.map(func(e):return [e.id,e.durability]),kept.map(func(e):return [e.id,e.durability])]))
 for i in range(3): check(await click("end"),"advance to reward")
 check(ui.view.phase=="reward","reward appears after all enemies")
 await capture("ui-04-reward.png")
 check(await click("reward",{"type":Queries.select(ui.view,"reward")[0].payload.type}),"choose displayed reward card")
 check(await click("reward",{"type":"skip"}),"continue after card pickup")
 for i in range(3): check(await click("end"),"preparation round")
 check(ui.view.phase=="map" and ui.view.deck_count==12,"preparation opens route")
 await capture("ui-05-map.png")
 check(await click("depart",{"room":"west"}),"choose connected room")
 await capture("ui-06-travel.png")
 while ui.view.phase=="travel": check(await click("travel_step"),"advance travel")
 check(ui.view.encounter==2 and ui.view.enemies.size()==2,"configured room entered")
 await finish_ui_room()
 if ui.view.phase=="map":
  check(await click("depart",{"room":"landing"}),"next route edge")
  while ui.view.phase=="travel": await click("travel_step")
  await finish_ui_room()
 var long_room_guard=0
 while ui.view.phase=="map" and long_room_guard<20:
  var next=Queries.select(ui.view,"route")[0].payload.room
  check(await click("depart",{"room":next}),"long tower next edge")
  while ui.view.phase=="travel": await click("travel_step")
  if ui.view.phase=="rest_choice": await click("rest_begin")
  if ui.view.phase=="rest": await click("finish_rest")
  else: await finish_ui_room()
  long_room_guard+=1
 check(ui.view.phase=="cleared" and ui.view.reward_count==ui.view.encounter and ui.view.encounter+ui.view.route.filter(func(r):return r.icon=="event" and r.status=="completed").size()>=8,"full long route completed once: phase=%s room=%s rewards=%d encounters=%d" % [ui.view.phase,ui.view.room_name,ui.view.reward_count,ui.view.encounter])
 await capture("ui-07-cleared.png")
 ui.restart(20260906)
 await frames()
 root.size=Vector2i(1440,810)
 await frames()
 check(ui.view.encounter==1 and ui.view.deck_count==11,"restart resets run")
 check(ui.layout.get_global_rect().end.y<=901,"logical canvas fits")
 await capture("ui-08-default-window.png")
 print("UI BASELINE: default window captured; checking resize and actor drags")
 root.size=Vector2i(1600,900)
 await frames()
 ui.game.state.wall="normal"
 var immune=ui.game.add_fixture("ankle",10)
 ui.render()
 await frames()
 uid=ui.view.hand.filter(func(c):return c.type=="slip")[0].uid
 if ui.card_faces.get(uid,false): await flip(uid)
 await start_drag(uid,"ankle")
 await release_target()
 check(ui.view.energy==2 and ui.game._equipment(immune.id).durability==10 and not ui.card_buttons.has(uid),"red zero-damage slip target is still a paid legal attempt")
 await _instant_free_tests()
 print("UI BASELINE: free cards complete")
 await _rest_ui_tests()
 await _index_boundary_tests()
 await _equipment_practice_tests()
 await _new_encounter_map_tests()
 await _link_ui_tests()
 await _composite_ui_tests()

func _link_ui_tests() -> void:
 await start_practice("StartEquipmentPractice")
 check(ui.view.practice_options.all(func(entry):return entry.id not in ["links","component_links"]) and ui.game.state.links.is_empty(),"PRACTICE retired link scenarios are absent from the real practice menu")

func _composite_ui_tests() -> void:
 await start_practice("StartShortGlovePractice")
 # Fix the hand needed for the two-hit interaction, not the draw algorithm.
 var deck=ui.game.state.deck
 ui.game.state.hand=[deck[0],deck[1],deck[3],deck[8],deck[9]].duplicate(true)
 var ids=ui.game.state.hand.map(func(c):return c.uid)
 ui.game.state.draw=deck.filter(func(c):return c.uid not in ids).duplicate(true)
 ui.game.state.discard=[];ui.game.state.exhaust=[]
 ui.render();await frames()
 check(ui.view.practice_kind=="glove_short" and ui.view.arms==3 and ui.view.rest_left==6,"COMPOSITE real short practice applies arm restriction")
 var body_view=ui.view.bodies.filter(func(b):return b.id=="wrist")[0]
 var body=body_view.targets.values().filter(func(e):return e.part=="body")[0]
 var left=ui.view.body_groups.filter(func(b):return b.id=="neck")[0].targets.values().filter(func(e):return e.part=="left")[0]
 check(body_view.count==1 and body_view.groups.size()==1 and body_view.targets.size()==1,"COMPOSITE sleeve kept in arm and shoulders in neck")
 check(ui.view.bodies.filter(func(b):return b.id=="fingers")[0].occupied==false,"COMPOSITE short practice leaves fingers free")
 var energy_before=ui.view.energy
 var paid=0
 for i in range(2):
  if ui.game._equipment(left.id).is_empty(): break
  var uid=ui.view.hand.filter(func(c):return c.type=="slip")[0].uid
  var c=Queries.find(ui.view,"card",{"uid":uid,"target":left.id,"free":false})
  check(not c.is_empty() and c.valid,"COMPOSITE shoulder has a current formal card candidate")
  if c.is_empty() or not c.valid: return
  var expected=maxf(0.0,ui.game._equipment(left.id).durability-c.payload.preview.damage)
  paid+=c.cost
  await start_drag(uid,"neck")
  var index=await reveal_drop_target(c.key)
  if i==0:
   check(Queries.find(ui.view,"hook",{"target":body.id}).reason.contains("肩带"),"COMPOSITE body target explains actual prerequisite")
   await capture("ui-24-glove-components.png")
  await release_target(index)
  check(is_equal_approx(ui.game._equipment(left.id).get("durability",0.0),expected),"COMPOSITE shoulder drag applies its current previewed damage")
 check(ui.game._equipment(left.id).is_empty() and ui.view.arms==3 and ui.view.energy==energy_before-paid,"COMPOSITE actual slip drags remove the selected shoulder, retain the body and pay only used cards")
 var uid=ui.view.hand.filter(func(c):return c.type=="strain")[0].uid
 var c=Queries.find(ui.view,"card",{"uid":uid,"target":body.id,"free":false})
 check(not c.is_empty() and c.valid,"COMPOSITE body has a current formal card candidate")
 if c.is_empty() or not c.valid: return
 paid+=c.cost
 # The single-row forearm commits on the part click; its card mode hover lists no shortcut
 # preview, so the pre-commit preview check is retired here.
 await start_drag(uid,"forearm")
 var index=await reveal_drop_target(c.key)
 await capture("ui-25-glove-release-preview.png")
 await release_target(index)
 check(ui.view.arms==0 and ui.view.energy==energy_before-paid and ui.game.state.composites.is_empty() and ui.view.capacity==3,"COMPOSITE one formal strain releases assembly and updates abilities/capacity")

 await start_practice("StartLongGlovePractice")
 check(ui.view.practice_kind=="glove_long" and ui.view.arms==4 and ui.view.capacity==2,"COMPOSITE actual long practice closes fingers and applies single capacity penalty")
 body_view=ui.view.bodies.filter(func(b):return b.id=="fingers")[0]
 check(body_view.count==1 and body_view.targets.size()==1,"COMPOSITE long shoulder targets are separate from sleeve")
 body=body_view.targets.values().filter(func(e):return e.part=="body")[0]
 var cross=ui.view.body_groups.filter(func(b):return b.id=="neck")[0].targets.values().filter(func(e):return e.part=="left")[0]
 var blocked=Queries.find(ui.view,"hook",{"target":body.id})
 # No usable hook row: the hook button is disabled and shows the first row's reason, which is
 # this blocked structural row's.
 var hook_button=ui.find_child("OpenRestHook",true,false)
 var first_hook=Queries.facts(ui.view,"hook")[0]
 check(not blocked.valid and blocked.reason!="" and hook_button!=null and hook_button.disabled and first_hook.reason==blocked.reason and visible_text(hook_button.get_parent()).contains(blocked.reason),"COMPOSITE hook retains structural reason: "+str([first_hook.reason,blocked.reason]))
 check(not Queries.find(ui.view,"hook",{"target":cross.id}).valid and ui.view.hook_uses==3,"COMPOSITE crossed shoulder cannot use hook before reaching tier1")
 if ui._close_body_overlay(): ui.render();await frames()
 ui.show_items=true; ui.selected_item=ui.view.items[0].id; ui.render(); await frames()
 var item=ui.selected_item
 check(await click("item_use",{"item":item}),"COMPOSITE cutter converts into a hand card")
 var cutter=ui.game.state.hand.back().uid
 ui.show_items=false; ui.render(); await frames()
 # Covered fingers block the hand-held face (core/item_cards.gd::reason).
 blocked=Queries.find(ui.view,"card",{"uid":cutter,"target":body.id,"free":false})
 check(not blocked.is_empty() and not blocked.valid and blocked.reason.contains("手指"),"COMPOSITE handheld cutting correctly unavailable")
 check(Queries.find(ui.view,"card",{"uid":cutter,"target":body.id,"free":true}).get("valid",false),"COMPOSITE wall face still cuts despite covered hands")
 check(await click("posture",{"dest":"sit","wall":false}),"COMPOSITE sit through shared posture action")
 check(await click("posture",{"dest":"lie","wall":false}),"COMPOSITE lie through shared posture action")
 await capture("ui-26-long-glove-tool.png")
