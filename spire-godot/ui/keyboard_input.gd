extends Node
const Queries=preload("res://ui/target_queries.gd")
const Palette=preload("res://ui/visual_theme.gd")

var host
var settings=preload("res://ui/key_bindings.gd").new()
var capture_id=""
var capture_slot=0
var binding_message=""
var held_keys={}
var selection={}
var choices: Array=[]
var choice_index=0
var end_hold={}
var target_panel: Control

func _ready() -> void:
 settings.initialize(host.persistence_enabled)

func blocked() -> bool:
 return host._takeover_locked() or popup_region()!=null or host.show_reward_cards or host.show_reward_relics or is_instance_valid(host.enemy_feedback) or host.view.pressure.overloaded

func popup_region() -> Control:
 var modal=host.modal_region()
 if modal!=null: return modal
 if host.DRAWERS.any(func(id):return host.get(id)): return host.drawer_layer
 if host.show_home: return host.layout
 var rewards=host.layout.get_node_or_null("BattleRewards") if is_instance_valid(host.layout) else null
 if rewards==null and is_instance_valid(host.layout): rewards=host.layout.get_node_or_null("RelicBundleRewards")
 return rewards if rewards!=null and rewards.is_visible_in_tree() and not rewards.is_queued_for_deletion() else null

func text_entry() -> bool:
 var focus=get_viewport().gui_get_focus_owner()
 return focus is LineEdit or focus is TextEdit

func handle(event: InputEvent) -> bool:
 if host._takeover_locked(): return true
 if OS.has_feature("android"): return false
 if not event is InputEventKey: return false
 var base=int(event.keycode if event.keycode!=0 else event.physical_keycode)
 if base==0: return false
 var key=base|int(event.get_modifiers_mask())
 if not event.pressed:
  held_keys.erase(base)
  if not end_hold.is_empty() and end_hold.key==base: end_hold={}
  return false
 if capture_id=="" and base!=KEY_ESCAPE and text_entry(): return false
 if event.echo or held_keys.has(base): return settings.match_key(key)!="" or base==KEY_ESCAPE or capture_id!=""
 held_keys[base]=true
 if capture_id!="":
  if not host.show_options or host.options_tab!="keys": capture_id=""
  elif base==KEY_ESCAPE:
   capture_id="";binding_message="";host._refresh_drawers();return true
  elif base not in [KEY_SHIFT,KEY_CTRL,KEY_ALT,KEY_META]:
   if settings.assign(capture_id,capture_slot,key):
    capture_id="";binding_message="";refresh_hints.call_deferred()
   else: binding_message=settings.error
   host._refresh_drawers();return true
  else: return true
 if host.modal_region()!=null:
  var modal_action=settings.match_key(key)
  if not text_entry() and modal_action in ["confirm","next","previous"]: popup_navigation(modal_action)
  return true
 if base==KEY_ESCAPE:
  cancel();return true
 if text_entry(): return false
 if base in [KEY_LEFT,KEY_RIGHT] and event.get_modifiers_mask()==0 and not blocked() and selection.is_empty() and cycle_region()!="" and not host.show_route and not host._selecting_hand() and not get_viewport().gui_is_dragging():
  preload("res://ui/quick_release_bar.gd").cycle(host,cycle_region(),-1 if base==KEY_LEFT else 1)
  return true
 var action=settings.match_key(key)
 if action=="": return not selection.is_empty() and base in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER,KEY_TAB]
 if blocked():
  var zones={"draw":"draw","discard":"discard","deck":"deck","powers":"powers"}
  if action in zones and host.show_deck and host.deck_zone==zones[action]:
   host._close_drawers();host._refresh_drawers();return true
  if (action=="items" and host.show_items) or (action=="status" and host.show_pressure) or (action=="log" and host.show_log):
   host._close_drawers();host._refresh_drawers();return true
  if action=="flip":
   var region=popup_region()
   var hover=get_viewport().gui_get_hovered_control()
   if region!=null and hover!=null and region.is_ancestor_of(hover): flip()
   return true
  if action in ["confirm","next","previous"]: popup_navigation(action)
  return true
 if action in ["next","previous"] and selection.is_empty() and restraint_picker()==null: return false
 if action=="confirm" and selection.is_empty() and restraint_picker()==null: return false
 if host._selecting_hand():
  if action.begins_with("card_"):
   var hand_index=int(action.trim_prefix("card_"))-1
   if hand_index<host.view.hand.size(): host._activate_card(host.view.hand[hand_index].uid)
  return true
 if action.begins_with("card_"):
  var index=int(action.trim_prefix("card_"))-1
  if index<host.view.hand.size(): select_card(host.view.hand[index].uid)
 elif action in ["strike","heavy","kick","fireball"]:
  # A collapsed action menu opens on its current page first; the key then acts on that page.
  if not host.show_route and host._action_rail_phase(): host._set_action_menu(true)
  var quick=preload("res://ui/quick_release_bar.gd")
  var region=quick.ORDER[quick.SLOT_ACTIONS.find(action)]
  var button=host.find_child("QuickRelease_"+region,true,false)
  if host.quick_release_open and button!=null and button.is_visible_in_tree() and not host.show_route:
   quick.activate(host,region)
  else:select_attack(action)
 elif action=="flip": flip()
 elif action=="confirm": confirm()
 elif action in ["next","previous"]: cycle(-1 if action=="previous" else 1)
 elif action=="end":
  var c=Queries.find(host.view,"flow",{"kind":"end"})
  if not c.is_empty() and c.valid and is_instance_valid(host.end_button) and host.end_button.is_visible_in_tree():
   if settings.hold_end: end_hold={"candidate":c,"version":host.view.version,"key":base,"elapsed":0.0}
   else: clear();host.command_router.emit(String(c.payload.get("kind","")),c,host.view.version)
 else: navigate(action)
 return true

func select_card(uid: String) -> void:
 if host.show_route or not host.card_buttons.has(uid) or not host.card_buttons[uid].is_visible_in_tree(): return
 clear();host._clear_player_picker();host._clear_drop_targets()
 var self_card=Queries.find(host.view,"card",{"uid":uid,"self_target":true,"free":host.card_faces.get(uid,false)})
 if self_card.get("payload",{}).has("hand_uid"):
  host._activate_card(uid);return
 # A card aiming at restraints opens the restraint picker (Tab cycles its frames there).
 if host._open_restraint_pick({"card_uid":uid,"free":bool(host.card_faces.get(uid,false)),"version":int(host.view.version)}): return
 # A body-target card opens the body menu through the click entry; its candidates stay on the
 # keyboard selection so Tab cycles them and Space submits the focused one.
 if body_card(uid):
  host._activate_card(uid)
  if host._body_overlay_mode()=="card" and host.selected_card==uid:
   selection={"kind":"card","uid":uid,"version":host.view.version};refresh_choices()
  return
 host.selected_card=uid;host.selected_candidate="";host.show_body=false
 selection={"kind":"card","uid":uid,"version":host.view.version}
 host.render(host.view);refresh_choices()

# A card whose current-face targets are all body parts, equipment or the capture bar (the body
# menu's cards; drag_targets.gd::overlay_region).
func body_card(uid: String) -> bool:
 var data={"card_uid":uid,"free":host.card_faces.get(uid,false),"version":host.view.version}
 return host.DragTargets.overlay_region(host,host.DragTargets.choices(host,data))!=""

# Rows of an attack type in its current form that the posture allows, usable or not and whoever
# they aim at: the projection says what can be armed, never a control found on the page.
func attack_rows(type: String) -> Array:
 return Queries.select(host.view,"attack",{"kind":"attack","type":type,"form":host.attack_forms.get(type,0)}).filter(func(c):return c.get("posture_available",true))

# Whether an attack type can be armed: the actions page of an action phase, with rows of its current
# form in this view. Outside battle the original's fireball is armed without a row too, only to say
# why it cannot be used, so it needs a place to say it.
func can_arm(type: String) -> bool:
 if host.show_route or host.quick_release_open or not host._action_rail_phase(): return false
 if not attack_rows(type).is_empty(): return true
 return type=="fireball" and host.view.phase!="battle" and host.view.character_id!="witch" and attack_anchor([])!=null

# Where the reason of an attack without a target shows: the control registered for one of its rows
# (host.candidate_buttons, by display key), else the action menu entry; null on a page with neither.
func attack_anchor(rows: Array) -> Control:
 for c in rows:
  var tile=host.candidate_buttons.get(Queries.fact_key(c))
  if is_instance_valid(tile) and tile.is_visible_in_tree(): return tile
 var entry=host.find_child("ActionMenuButton",true,false)
 return entry if entry!=null and entry.is_visible_in_tree() else null

func select_attack(type: String) -> void:
 if not can_arm(type): return
 clear();host.selected_card="";host.show_body=false;host._clear_player_picker()
 park_attack(type)
 # A page without the hero has nothing to park the fireball on: it enters its picker at once.
 if type=="fireball" and not host.actor_targets.has("hero") and host._open_restraint_pick(fireball_source()): return
 refresh_choices()

# The only writer of an attack selection (keyboard arming, and a fireball source entering the
# restraint picker through ui/main.gd::_open_restraint_pick, which stays parked on it). The caller
# clears first, while the layer state the old selection held is still its own.
func park_attack(type: String) -> void:
 selection={"kind":"attack","type":type,"version":host.view.version}

# The parked fireball as a picker source ({action_type, form, version}, the selection_data shape,
# whatever its version), or {} when no fireball is parked.
func fireball_source() -> Dictionary:
 if selection.get("kind","")!="attack" or selection.get("type","")!="fireball": return {}
 return selection_data()

# The hero target of a parked fireball: its usable self-release rows (`own`) counted, with the
# first row's label and brief for the detail.
func hero_choice(own: Array) -> Dictionary:
 var loc=host.localization
 var count=loc.piece("可用")+" "+loc.piece("%d件" % own.size())
 var first: Dictionary=own[0]
 return {"hero":true,"payload":{"target":"hero"},"label":String(first.label),"name":loc.piece("自身")+" · "+count,"detail":loc.piece(String(first.get("brief","")))+" · "+loc.piece(String(first.get("brief_tags","")))+"\n"+count}

func refresh_choices() -> void:
 if selection.is_empty(): return
 # A choice made on an older view is dropped, never aimed at the rows of the new one.
 if selection.version!=host.view.version:
  clear();return
 var matches=Queries.select(host.view,"card",{"uid":selection.uid,"free":host.card_faces.get(selection.uid,false)}) if selection.kind=="card" else attack_rows(selection.type)
 choices=host.DragTargets.choices(host,selection_data())
 # A parked fireball's self-release rows become one target, the hero, after the enemies
 # (TargetQueries.release_offers_from over the usable rows already read): the picker then
 # chooses the piece, so no restraint is a target of its own here.
 if not fireball_source().is_empty():
  var own=Queries.release_offers_from(choices,Queries.restraint_ids(host.view),Queries.link_ids(host.view))
  var aimed={}
  for c in own: aimed[String(c.payload.target)]=true
  choices=choices.filter(func(c):return not aimed.has(String(c.payload.get("target",""))))
  if not own.is_empty() and host.actor_targets.has("hero"): choices.append(hero_choice(own))
 choice_index=0
 host.selected_candidate=""
 if choices.is_empty():
  var anchor=host.card_buttons.get(selection.uid) if selection.kind=="card" else attack_anchor(matches)
  if anchor!=null: host._show_term(anchor,{"label":"","detail":matches[0].reason if not matches.is_empty() else "请在可行动阶段使用。"})
 draw_targets()

func selection_data() -> Dictionary:
 if selection.is_empty(): return {}
 if selection.kind=="card": return {"card_uid":selection.uid,"free":host.card_faces.get(selection.uid,false),"version":selection.version}
 return {"action_type":selection.type,"form":host.attack_forms.get(selection.type,0),"version":selection.version}

func cycle(direction: int) -> void:
 var picker=restraint_picker()
 if picker!=null:
  picker.cycle(direction);return
 if choices.is_empty(): return
 choice_index=posmod(choice_index+direction,choices.size())
 var part=""
 if selection.kind=="card":
  host.selected_candidate=Queries.fact_key(choices[choice_index])
  # In the body menu the focused candidate's part takes the focus outline (the inspected part's
  # accent.focus border) and shows its details; nothing is submitted.
  part=menu_part(choices[choice_index])
  if part!="":
   host.selected_slot=part;host.render(host.view)
 draw_targets()
 var button=host.body_buttons.get(part) if part!="" else null
 if is_instance_valid(button) and button.is_visible_in_tree(): button.grab_focus()

# The body menu part (overlay part button id) holding a candidate's target; "" outside card mode.
func menu_part(c: Dictionary) -> String:
 if host._body_overlay_mode()!="card": return ""
 var target=String(c.payload.get("target",""));var slot=String(c.payload.get("slot",""))
 for region in host.view.body_regions:
  for body in region.members:
   if (target!="" and host._body_at(body.id).targets.has(target)) or (slot!="" and slot in body.slots): return body.id
 return ""

func target_name(c: Dictionary) -> String:
 if c.get("hero",false): return String(c.name)
 if c.payload.has("enemy") or c.payload.get("mode","")=="enemy":
  var actor_id=c.payload.get("enemy",c.payload.get("target",""))
  for enemy in host.view.enemies:
   if enemy.id==actor_id: return enemy.name
 if c.payload.get("hand_uid","")!="" and c.payload.get("self_target",false):
  for card in host.view.hand:
   if card.uid==c.payload.hand_uid: return card.name
 return c.label

func draw_targets() -> void:
 if is_instance_valid(target_panel): target_panel.queue_free();target_panel.hide()
 if selection.is_empty() or choices.is_empty(): return
 var c=choices[choice_index]
 host.DragTargets.focus_bodies(host,selection_data())
 for choice in choices:
  var id=choice.payload.get("enemy",choice.payload.get("target","hero"))
  var anchor=host.actor_targets.get("hero" if id=="self" else id)
  if anchor!=null: host.DragTargets.highlight(host,anchor)
 target_panel=host._panel(Rect2(770,486,790,58));target_panel.name="KeyboardTargets";target_panel.z_index=216
 var row=HBoxContainer.new();target_panel.add_child(row)
 var prev=host._button("‹",func():cycle(-1));prev.name="KeyboardPrevious";row.add_child(prev)
 var button=host._button(target_name(c)+"  ·  "+settings.caption("confirm"),confirm,Palette.color(&"accent.focus"));button.name="KeyboardConfirm";button.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(button)
 button.mouse_entered.connect(func():host._show_term(button,{"label":c.label,"detail":host.detail_of(c)}))
 var next=host._button("›",func():cycle(1));next.name="KeyboardNext";row.add_child(next)
 row.add_child(host._label("%d/%d" % [choice_index+1,choices.size()],13,Palette.color(&"text.muted")))
 for id in host.actor_targets:
  var actor=host.actor_targets[id]
  if not actor.has_meta("keyboard_receive"):
   actor.set_meta("keyboard_receive",true)
   actor.pressed.connect(func():mouse_target(id))
 # The hero target's detail (hover, a touch hold): the self-release brief and the usable count.
 var hero=host.actor_targets.get("hero")
 if hero!=null and not hero.has_meta("keyboard_hero_term"):
  hero.set_meta("keyboard_hero_term",true)
  hero.mouse_entered.connect(func():
   var own=choices.filter(func(choice):return choice.get("hero",false))
   if selection.is_empty() or own.is_empty(): return
   host._show_term(hero,{"label":own[0].label,"detail":own[0].detail})
   if is_instance_valid(host.term_popup): host.term_popup.set_meta("fireball_hero",true))
  hero.mouse_exited.connect(func():
   if host.term_anchor==hero and is_instance_valid(host.term_popup) and host.term_popup.has_meta("fireball_hero"): host._hide_term())
 var card_button=host.card_buttons.get(selection.get("uid",""))
 if card_button!=null: card_button.mouse_entered.emit()

func mouse_target(id: String) -> void:
 if selection.is_empty() or blocked(): return
 if selection.version!=host.view.version:
  clear();return
 var matching=choices.filter(func(c):return c.payload.get("enemy","")==id or c.payload.get("target","")==id or (id=="hero" and c.payload.get("self_target",false)))
 if matching.size()==1:
  choice_index=choices.find(matching[0]);confirm()

func confirm() -> void:
 # Restraint picker: a selectable focused frame submits; a gray one only shows its reason.
 var picker=restraint_picker()
 if picker!=null:
  if not blocked(): picker.confirm()
  return
 # A chosen body card whose menu is closed: Space/Enter opens it (the click entry), no command.
 if not selection.is_empty() and selection.kind=="card" and host._body_overlay_mode()=="" and not blocked() and body_card(selection.uid):
  var uid=String(selection.uid);clear();select_card(uid);return
 if selection.is_empty() or choices.is_empty() or blocked(): return
 # The hero target of a parked fireball enters its restraint picker (no command; it stays parked).
 if choices[choice_index].get("hero",false):
  host._open_restraint_pick(fireball_source());return
 if selection.kind=="card" and host.selected_candidate!="":
  var index=_index_of_selected()
  if index<0: return
  choice_index=index
 var version=int(selection.version);var c=choices[choice_index]
 clear();host.command_router.emit(String(c.payload.get("kind","")),c,version)

func flip() -> void:
 var button: Control
 if not selection.is_empty():
  button=host.card_buttons.get(selection.uid) if selection.kind=="card" else host.find_child("BasicAttack_"+selection.type,true,false)
 elif host.selected_card!="": button=host.card_buttons.get(host.selected_card)
 else:
  button=get_viewport().gui_get_hovered_control()
  while button!=null and not (button is Button): button=button.get_parent() as Control
 if button==null: return
 var event=InputEventMouseButton.new();event.button_index=MOUSE_BUTTON_RIGHT;event.pressed=true
 if button.get_script()==preload("res://ui/card_face.gd"): button._gui_input(event)
 else: button.gui_input.emit(event)
 if not selection.is_empty(): refresh_choices()

func navigate(action: String) -> void:
 var body_was_open=host.show_body
 clear()
 host.selected_card="";host.selected_candidate="";host.show_body=false;host._refresh_body_details()
 for button in host.card_buttons.values(): button.chosen=false;button.queue_redraw()
 if action in ["draw","discard","deck","powers"]:
  var node={"draw":"DrawPileButton","discard":"DiscardPileButton","deck":"OpenDeck","powers":"OpenPowers"}[action]
  press(node)
 elif action in ["items","status","map"]: press({"items":"OpenItems","status":"OpenStatus","map":"OpenMap"}[action])
 elif action=="body":
  host.show_body=not body_was_open;host.selected_card="";host._refresh_body_details()
 elif action=="log": host._open_drawer("show_log")

func press(name: String) -> void:
 var button=host.find_child(name,true,false)
 if button is BaseButton and button.is_visible_in_tree() and not button.disabled: button.pressed.emit()

func popup_navigation(action: String) -> void:
 var region=popup_region()
 if region==null: return
 var focus=get_viewport().gui_get_focus_owner()
 if action=="confirm":
  if focus is BaseButton and region.is_ancestor_of(focus) and focus.is_visible_in_tree() and not focus.disabled:
   for down in [true,false]:
    var event=InputEventAction.new();event.action="ui_accept";event.pressed=down;get_viewport().push_input(event,true)
  return
 var controls: Array=[]
 collect_focus(region,controls)
 if controls.is_empty(): return
 var index=controls.find(focus)
 index=posmod(index+(-1 if action=="previous" else 1),controls.size()) if index>=0 else (controls.size()-1 if action=="previous" else 0)
 controls[index].grab_focus()

func collect_focus(node: Node, controls: Array) -> void:
 for child in node.get_children():
  if child is Control and child.name!="DismissDrawer" and child.is_visible_in_tree() and child.focus_mode!=Control.FOCUS_NONE and (not child is BaseButton or not child.disabled): controls.append(child)
  collect_focus(child,controls)

# ←/→ cycle restraints of the quick-release region, or of the region the body overlay browses.
func cycle_region() -> String:
 if host.quick_release_open and host.quick_release_region!="": return host.quick_release_region
 if host._body_overlay_mode()=="browse": return host._body_overlay_region()
 return ""

# The open restraint picker, or null.
func restraint_picker() -> Control:
 if host._body_overlay_mode()!="restraint" or not is_instance_valid(host.layout): return null
 return host.layout.get_node_or_null("RestraintPicker")

func cancel() -> void:
 end_hold={}
 # A parked fireball steps back one layer per press through the shared dismiss entry: its picker
 # first (the fireball stays parked), then the fireball itself (ui/main.gd::_dismiss_top_layer).
 if not fireball_source().is_empty() and host._dismiss_top_layer(): return
 # The body overlay closes first (selection, pick or inspection), before menus open.
 if not selection.is_empty() or host.selected_card!="" or host.player_pick:
  clear();host._close_body_overlay();host.selected_card="";host.selected_candidate="";host._clear_drop_targets();host.render(host.view);return
 # Drawer, body overlay, expanded action menu: the layer order shared with the Android back key.
 if host._dismiss_top_layer(): return
 if host.show_reward_cards or host.show_reward_relics: host.show_reward_cards=false;host.show_reward_relics=false;host.render(host.view);return
 if host.show_route:
  host.show_route=false;host.render(host.view);return
 if not host.show_home: host._open_drawer("show_menu")

func _index_of_selected() -> int:
 var key=String(host.selected_candidate)
 for i in choices.size():
  if Queries.fact_key(choices[i])==key: return i
 return -1

# keep_selection: only drop held shortcuts and the end-turn hold; the chosen card, its
# candidates and the target panel stay (browsing the body keeps the keyboard choice).
func clear(release_keys: bool=false,keep_selection: bool=false) -> void:
 if release_keys: held_keys.clear()
 if keep_selection:
  end_hold={};return
 # The layer a parked fireball opened leaves with it (Esc on a page without the hero, a stale
 # view, a drawer, another choice): no browse or dim layer stays open on its own.
 var fire_open=host.show_body and host.selected_card=="" and not fireball_source().is_empty()
 if not selection.is_empty() and host.active_drag.is_empty(): host.DragTargets.clear(host)
 selection={};choices=[];end_hold={}
 if is_instance_valid(target_panel): target_panel.hide();target_panel.queue_free()
 if fire_open and host._close_body_overlay(): host._body_overlay_sync()

# A press on blank stage (no button under the pointer, read as ui/battle/action_menu.gd reads it),
# left or right, while a fireball is parked without its picker: the same as Esc (cancel).
func _input(event: InputEvent) -> void:
 if not (event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]): return
 if fireball_source().is_empty() or restraint_picker()!=null or blocked(): return
 var hovered=get_viewport().gui_get_hovered_control()
 while hovered!=null and not hovered is BaseButton: hovered=hovered.get_parent() as Control
 if hovered==null: cancel()

func _process(delta: float) -> void:
 if not selection.is_empty():
  var changed_card=host.selected_card!=selection.get("uid","")
  if selection.version!=host.view.version or blocked() or changed_card or get_viewport().gui_is_dragging(): clear()
  elif selection.kind=="card" and host.selected_candidate!="":
   var index=_index_of_selected()
   if index>=0 and index!=choice_index: choice_index=index;draw_targets()
 if end_hold.is_empty(): return
 if blocked() or text_entry() or end_hold.version!=host.view.version:
  end_hold={};return
 end_hold.elapsed+=delta
 if end_hold.elapsed>=0.5:
  var c=end_hold.candidate;var version=int(end_hold.version);clear();host.command_router.emit(String(c.payload.get("kind","")),c,version)

func _notification(what: int) -> void:
 if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]:
  held_keys.clear();end_hold={}

func refresh_hints() -> void:
 if OS.has_feature("android"): return
 var nodes={"draw":"DrawPileButton","discard":"DiscardPileButton","deck":"OpenDeck","powers":"OpenPowers","items":"OpenItems","status":"OpenStatus","map":"OpenMap"}
 for page in settings.PAGE_TYPES: nodes[page]="BasicAttack_"+settings.PAGE_TYPES[page]
 for id in nodes:
  var button=host.find_child(nodes[id],true,false)
  if button!=null: hint(button,settings.caption(id))
 var quick=preload("res://ui/quick_release_bar.gd")
 for i in range(quick.ORDER.size()):
  var button=host.find_child("QuickRelease_"+quick.ORDER[i],true,false)
  if button==null:continue
  hint(button,settings.caption(settings.PAGE_TYPES.find_key(quick.SLOT_ACTIONS[i])))
  var label=button.get_node("KeyboardHint")
  label.position=Vector2(button.size.x-quick.ARROW_WIDTH-4-label.get_minimum_size().x,0)
  button.get_node("Title").size.x=maxf(0,label.position.x-button.get_node("Title").position.x-4)
 if is_instance_valid(host.end_button): hint(host.end_button,settings.caption("end"))
 for index in range(host.view.hand.size()):
  var button=host.card_buttons.get(host.view.hand[index].uid)
  if button!=null and index<10: hint(button,settings.caption("card_"+str(index+1)),true)

func hint(button: Control, text: String, card: bool=false) -> void:
 var label=button.get_node_or_null("KeyboardHint")
 if label==null:
  label=host._label("",11,Palette.color(&"accent.primary"));label.name="KeyboardHint";label.autowrap_mode=TextServer.AUTOWRAP_OFF;button.add_child(label)
 label.text=text
 label.position=Vector2(8,43) if card else Vector2(maxf(2,button.size.x-label.get_minimum_size().x-6),maxf(0,button.size.y-13))
