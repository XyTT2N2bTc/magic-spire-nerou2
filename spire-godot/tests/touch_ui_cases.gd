extends RefCounted

const Interface=preload("res://tests/interface_ui_cases.gd")
const DetailHint=preload("res://ui/battle/detail_hint.gd")
const Keys=preload("res://tests/keyboard_ui_cases.gd")
const BattleMetrics=preload("res://ui/battle/battle_metrics.gd")

# The finger alone, in the frame of the call; `finger` also waits for what it shows.
static func put(t, position: Vector2, down: bool, index: int=0, canceled: bool=false) -> void:
 var event=InputEventScreenTouch.new();event.position=position;event.pressed=down;event.index=index;event.canceled=canceled
 t.ui.get_viewport().push_input(event,true)

static func finger(t, position: Vector2, down: bool, index: int=0, canceled: bool=false) -> void:
 put(t,position,down,index,canceled)
 await t.frames()

static func move(t, position: Vector2, index: int=0) -> void:
 var event=InputEventScreenDrag.new();event.position=position;event.index=index
 t.ui.get_viewport().push_input(event,true)
 await t.frames()

static func tap(t, control: Control) -> void:
 await tap_at(t,control.get_global_rect().get_center())

static func tap_at(t, point: Vector2) -> void:
 await finger(t,point,true);await finger(t,point,false)

static func hold(t, position: Vector2) -> void:
 await finger(t,position,true)
 await t.create_timer(0.56).timeout
 await t.frames()

# A finger held on a control for exactly the hold time, then lifted.
static func hold_tap(t, control: Control) -> void:
 var bridge=t.ui.touch_input;var point=control.get_global_rect().get_center()
 bridge.set_process(false)
 await finger(t,point,true);bridge._process(bridge.HOLD_SECONDS);await t.frames(1);await finger(t,point,false)
 bridge.set_process(true)

static func full_hand_flip(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames();ui.game._discard_end()
 for i in range(ui.game.B.HAND_LIMIT):
  var card=preload("res://tests/curse_cases.gd").give(ui.game,"strain")
  card.draw_free=false
 ui.render();await t.frames()
 var uid=ui.view.hand[0].uid
 var first=ui.card_buttons[uid]
 var point=first.get_global_transform_with_canvas()*Vector2(28,80)
 var before=ui.game.export_snapshot()
 var expected=ui.card_faces.duplicate();expected[uid]=true
 # The hold clock sums process deltas (one frame adds at most the engine's process step cap), so
 # over this pause and the move a few long frames would make the finger a hold before it swipes:
 # paused for the gesture, which is no hold.
 ui.touch_input.set_process(false)
 await finger(t,point,true)
 await t.create_timer(0.15).timeout
 await move(t,point+Vector2(0,65));await finger(t,point+Vector2(0,65),false)
 ui.touch_input.set_process(true)
 t.check(ui.card_faces==expected and ui.game.state==before,"TOUCH full hand downward swipe from exposed left edge flips only the first card and never plays it")

static func description_reading(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames()
 ui._open_drawer("show_encyclopedia");await t.frames()
 var book=ui.find_child("Encyclopedia",true,false)
 # Hannya Soup's copy overflows the 480-high encyclopedia face below the 4:3 art window and fits once expanded.
 book.show_entry(book.rows.filter(func(row):return row.category=="cards" and row.id=="hannya_1")[0]);await t.frames()
 var face=book.find_child("DisplayCard_encyclopedia_hannya_1",true,false)
 var area=face.get_node("CardText")
 var picture=face.get_node("CardIllustration")
 var snapshot=ui.game.export_snapshot()
 await t.move_mouse(picture.get_global_rect().get_center())
 var compact=area.get_rect()
 var illustration=picture.get_rect()
 var point=area.get_global_rect().get_center()
 await t.move_mouse(point);await t.frames()
 t.check(face.description_expanded and area.position.y<compact.position.y and is_equal_approx(area.get_rect().end.y,compact.end.y) and picture.get_rect()==illustration,"CARD READ hovering the description borrows height from the artwork with a fixed bottom and an unchanged picture")
 t.check(not is_instance_valid(ui.term_popup),"CARD READ inline mouse reading does not repeat the description in a floating panel")
 t.check(area.get_node("Content").get_rect().end.y<=area.size.y+1 and face.art_bottom>=illustration.position.y,"CARD READ ordinary long copy fits without reaching the title")
 await t.capture("ui-card-description-expanded.png")
 await t.move_mouse(picture.get_global_rect().position+Vector2(8,8));await t.frames()
 t.check(not face.description_expanded and area.get_rect().is_equal_approx(compact),"CARD READ leaving the expanded description restores its original size")
 await finger(t,point,true);await finger(t,point,false,0,true)
 t.check(not face.description_expanded,"CARD READ canceled touch does not expand the card")
 await tap_at(t,point)
 t.check(face.description_expanded and ui.find_child("ArtInspectionImage",true,false)==null,"CARD READ tapping text expands without opening artwork")
 face.set_effect("可滚动的说明。\n".repeat(32));await t.frames()
 var pinned=area.get_rect()
 var start=area.get_global_rect().get_center()
 await finger(t,start,true);await move(t,start-Vector2(0,72));await finger(t,start-Vector2(0,72),false)
 t.check(area.scroll_vertical>0 and area.get_rect()==pinned and area.position.y>=illustration.position.y and picture.get_rect()==illustration,"CARD READ a long expanded description scrolls inside the card")
 await finger(t,start,true);await move(t,start+Vector2(0,65));await finger(t,start+Vector2(0,65),false)
 t.check(not face.free_face and area.scroll_vertical<72 and face.description_expanded,"CARD READ downward scrolling inside expanded copy does not flip the card")
 await tap_at(t,point)
 t.check(not face.description_expanded and area.scroll_vertical==0 and ui.game.export_snapshot()==snapshot,"CARD READ tapping again closes and resets the read position without gameplay")
 await tap_at(t,point)
 var outside=book.find_child("EncyclopediaSearch",true,false).get_global_rect().get_center()
 await tap_at(t,outside)
 t.check(not face.description_expanded,"CARD READ tapping another control dismisses expanded text")
 book.show_entry(book.rows.filter(func(row):return row.category=="cards" and row.id=="shared_fate")[0]);await t.frames()
 face=book.find_child("DisplayCard_encyclopedia_shared_fate",true,false)
 area=face.get_node("CardText");compact=area.get_rect()
 await t.move_mouse(area.get_global_rect().get_center())
 t.check(not face.description_expanded and compact==area.get_rect(),"CARD READ short copy keeps its original height")
 await t.close_information()
 ui.restart(42);ui.game._discard_end()
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"henshin")
 ui.render();await t.frames()
 face=ui.card_buttons[card.uid];area=face.get_node("CardText")
 snapshot=ui.game.export_snapshot()
 point=area.get_global_rect().get_center()
 await tap_at(t,point);await t.frames(4)
 t.check(face.description_expanded and preload("res://tests/card_interaction_ui_cases.gd").copies(t,face)==[face] and ui.game.export_snapshot()==snapshot,"CARD READ hand text tap opens inline without playing or duplicating the card")

static func tap_slop_and_hold(t) -> void:
 var ui=t.ui
 var Bridge=preload("res://ui/touch_input.gd")
 var phone=Bridge.tap_slop(420,1.2)
 t.check(is_equal_approx(phone,17.5) and is_equal_approx(Bridge.tap_slop(96,1.0),12.0) and is_equal_approx(Bridge.tap_slop(0,1.2),12.0) and is_equal_approx(Bridge.tap_slop(-1,0.0),12.0),"TOUCH SLOP 8 dp at 420 dpi and 1.2 canvas scale is 17.5; 96 dpi and unknown density keep the 12 floor")
 var uid=(await preload("res://tests/card_interaction_ui_cases.gd").setup(t,"strain"))
 var card=ui.card_buttons[uid]
 var bridge=ui.touch_input
 var cached=bridge.tap_threshold
 bridge.tap_threshold=phone
 var taps=[0];var count=func():taps[0]+=1
 card.pressed.connect(count)
 var before=ui.game.export_snapshot()
 var point=t.card_point(uid)
 await finger(t,point,true);await move(t,point+Vector2(15,0))
 var dragged=ui.get_viewport().gui_is_dragging() or bridge.dragging
 await finger(t,point+Vector2(15,0),false)
 t.check(not dragged and armed_control(ui)==card and taps[0]==0 and ui.game.export_snapshot()==before,"TOUCH SLOP a 15 px wobble inside the phone slop is one tap that selects the hand card, not a drag")
 point=t.card_point(uid)
 await finger(t,point,true);await move(t,point-Vector2(0,phone+1))
 t.check(bridge.dragging and taps[0]==0 and armed_control(ui)==null,"TOUCH SLOP moving slop+1 starts a drag and clears the touch selection")
 await finger(t,point-Vector2(0,phone+1),false,0,true)
 if is_instance_valid(card) and card.pressed.is_connected(count): card.pressed.disconnect(count)
 bridge.tap_threshold=cached
 t.check(ui.game.export_snapshot()==before,"TOUCH SLOP canceled drag leaves the game unchanged")
 uid=await preload("res://tests/card_interaction_ui_cases.gd").setup(t,"concentration")
 point=t.card_point(uid);before=ui.game.export_snapshot()
 # The hold timer accumulates process delta; the frames awaited around each touch event would
 # add a wall-clock amount, so the bridge is paused and the test advances its clock explicitly.
 bridge.set_process(false)
 await finger(t,point,true);bridge._process(0.35);await t.frames(1)
 await finger(t,point,false)
 t.check(not is_instance_valid(ui.term_popup) and not ui.card_faces[uid],"TOUCH HOLD releasing at 0.35 s shows no details")
 await t.move_mouse(Vector2(70,300));await t.frames()
 await finger(t,point,true);bridge._process(0.4);await t.frames(1)
 t.check(is_instance_valid(ui.term_popup) and not ui.card_faces[uid] and ui.game.export_snapshot()==before,"TOUCH HOLD 0.4 s shows the current face details without flipping")
 await finger(t,point,false)
 bridge.set_process(true)

static func armed_control(ui) -> Control:
 if not ui.touch_input.has_method(&"armed_control"): return null
 return ui.touch_input.armed_control()

# docs/design/input-controls.md: a touch tap on an action control shows its details and selects
# it; only a later tap on the same selected control executes, whatever the interval. Info
# controls show pinned details, nav controls execute at once, and a card drag shows no details.
static func second_tap_executes(t) -> void:
 var ui=t.ui
 var bridge=ui.touch_input
 ui.restart(42);await t.frames()
 var end=ui.end_button
 var round=int(ui.game.state.round);var before=ui.game.export_snapshot()
 await tap(t,end)
 t.check(is_instance_valid(ui.term_popup) and ui.term_anchor==end and armed_control(ui)==end and int(ui.game.state.round)==round and ui.game.export_snapshot()==before,"SECOND TAP first tap on end turn shows its details and selects it without ending the turn or changing the snapshot")
 # The popup itself is followed: the redraw replaces the button, and a card dealt under the resting
 # system pointer may open its own details.
 var opened=func(anchor):return ui.term_popup.get_instance_id() if is_instance_valid(ui.term_popup) and ui.term_anchor==anchor else 0
 var gone=func(id):return id!=0 and not (is_instance_id_valid(id) and instance_from_id(id).visible)
 var details=opened.call(end)
 await t.frames(12)
 await tap(t,end);await t.frames(4)
 t.check(int(ui.game.state.round)==round+1 and armed_control(ui)==null and gone.call(details),"SECOND TAP a second tap 0.2 s later ends the turn once, hides the details and clears the selection")
 ui.restart(42);await t.frames()
 end=ui.end_button;round=int(ui.game.state.round)
 await tap(t,end);details=opened.call(end);await t.frames(300);await tap(t,end);await t.frames(4)
 t.check(int(ui.game.state.round)==round+1 and armed_control(ui)==null,"SECOND TAP a second tap 5 s later still ends the turn once: no time window")
 t.check(gone.call(details),"SECOND TAP a second tap 5 s later also hides the end turn details")
 ui.restart(42);await t.frames()
 end=ui.end_button;round=int(ui.game.state.round);before=ui.game.export_snapshot()
 var blank=Vector2(800,330)
 await tap(t,end);await tap_at(t,blank)
 var cleared=armed_control(ui)==null
 await tap(t,end)
 t.check(cleared and armed_control(ui)==end and is_instance_valid(ui.term_popup) and ui.game.export_snapshot()==before,"SECOND TAP a tap elsewhere clears the selection, so the next tap on end turn only shows details again")
 await tap_at(t,blank)
 # A render rebuilds the end turn button, which would retire the selection on its own; bumping
 # only the presented version keeps the same button, so only the version retires the selection.
 await tap(t,end)
 ui.view.version=int(ui.view.version)+1
 round=int(ui.game.state.round);before=ui.game.export_snapshot()
 await tap(t,end);await t.frames(4)
 t.check(armed_control(ui)==end and is_instance_valid(ui.term_popup) and ui.term_anchor==end and int(ui.game.state.round)==round and ui.game.export_snapshot()==before,"SECOND TAP a view version change between taps on end turn clears the selection: the next tap only shows details: armed_end="+str(armed_control(ui)==end)+" round="+str(int(ui.game.state.round)-round)+" snapshot_same="+str(ui.game.export_snapshot()==before))
 ui.render();await t.frames()
 await tap_at(t,blank)
 end=ui.end_button;round=int(ui.game.state.round);before=ui.game.export_snapshot()
 await tap_at(t,blank)
 bridge.set_process(false)
 var point=end.get_global_rect().get_center()
 await finger(t,point,true);bridge._process(0.4);await t.frames(1);await finger(t,point,false)
 t.check(armed_control(ui)==end and int(ui.game.state.round)==round and ui.game.export_snapshot()==before,"SECOND TAP a 0.4 s hold shows details and selects without executing")
 bridge.set_process(true)
 await tap(t,end);await t.frames(4)
 t.check(int(ui.game.state.round)==round+1,"SECOND TAP a tap after a hold executes once")
 # Esc and Android back retire the selection; a menu either of them opens is closed again
 # before the next tap, so only the selection decides what that tap does.
 for exit_kind in ["escape","android_back"]:
  ui.restart(42);await t.frames()
  end=ui.end_button;round=int(ui.game.state.round);before=ui.game.export_snapshot()
  await tap(t,end)
  var armed_first=armed_control(ui)==end
  if exit_kind=="escape": await Keys.tap(t,KEY_ESCAPE)
  else:
   ui._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await t.frames()
  var exit_cleared=armed_control(ui)==null
  var exit_same=ui.game.export_snapshot()==before
  if ui.show_menu: ui._open_drawer("show_menu");await t.frames()
  await tap(t,end);await t.frames(4)
  t.check(armed_first and exit_cleared and exit_same and armed_control(ui)==end and int(ui.game.state.round)==round and ui.game.export_snapshot()==before,"SECOND TAP "+exit_kind+" clears the selection without changing the snapshot, so the next tap on end turn only shows details: armed_first="+str(armed_first)+" cleared="+str(exit_cleared)+" snapshot_same="+str(exit_same)+" menu="+str(ui.show_menu)+" armed_end="+str(armed_control(ui)==end)+" round="+str(int(ui.game.state.round)-round))
 ui.restart(42);await t.frames();before=ui.game.export_snapshot()
 var surrender=ui.find_child("SurrenderButton",true,false)
 var phase=String(ui.view.phase)
 await tap(t,surrender)
 t.check(armed_control(ui)==surrender and ui.surrender_version==-1 and ui.game.export_snapshot()==before,"SECOND TAP first surrender tap only selects")
 await tap(t,surrender)
 t.check(ui.surrender_version==ui.view.version and String(ui.view.phase)==phase and ui.game.export_snapshot()==before,"SECOND TAP second surrender tap reaches the first confirmation only")
 await tap(t,surrender);await t.frames(4)
 t.check(String(ui.view.phase)!=phase or ui.game.export_snapshot()!=before,"SECOND TAP third surrender tap submits")
 ui.restart(42);await t.frames();ui.game._discard_end()
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"strain");ui.render();await t.frames()
 var face=ui.card_buttons[card.uid];before=ui.game.export_snapshot()
 await finger(t,t.card_point(card.uid),true);await finger(t,t.card_point(card.uid),false)
 t.check(armed_control(ui)==face and ui.selected_card=="" and ui.game.export_snapshot()==before,"SECOND TAP first tap on a hand card selects it for touch without playing or choosing it")
 await finger(t,t.card_point(card.uid),true);await finger(t,t.card_point(card.uid),false);await t.frames(4)
 t.check(ui.selected_card==card.uid or not ui.card_buttons.has(card.uid),"SECOND TAP second tap on the hand card acts like a desktop click")
 ui.restart(42);await t.frames();before=ui.game.export_snapshot()
 var icon=ui.find_children("IntentIcon_*","",true,false)[0]
 await tap(t,icon);await t.frames()
 t.check(DetailHint.kind(icon)==&"info" and is_instance_valid(ui.term_popup) and ui.term_anchor==icon and armed_control(ui)==null and ui.game.export_snapshot()==before,"SECOND TAP a tap on an intent icon pins its details")
 await tap(t,ui.find_child("OpenItems",true,false))
 t.check(ui.show_items and not (is_instance_valid(ui.term_popup) and ui.term_anchor==icon),"SECOND TAP a tap on the items icon opens the bag at once")
 await t.close_information()
 ui.game._discard_end();card=preload("res://tests/curse_cases.gd").give(ui.game,"strain");ui.render();await t.frames()
 icon=ui.find_children("IntentIcon_*","",true,false)[0]
 point=t.card_point(card.uid)
 await finger(t,point,true);await move(t,point-Vector2(0,40));await move(t,icon.get_global_rect().get_center());await t.frames()
 t.check(not (is_instance_valid(ui.term_popup) and ui.term_anchor==icon),"SECOND TAP dragging a card over an intent icon shows no intent details")
 await finger(t,icon.get_global_rect().get_center(),false,0,true)

# docs/design/input-controls.md: a finger on the action tree. The orb and a category act on the tap; a
# leaf shows its details first and executes on the next tap on the same leaf. Nearest counterexamples:
# after a category switch the leaf that comes back starts over with its details, and an unusable leaf
# never executes, however often it is tapped. A leaf selected by holding it stays grown once the finger is
# gone, and goes back when another leaf takes the selection. With reduced motion it wears the lit edge
# instead, for as long as it is selected, and the next tap submits it once.
static func leaf_taps(t) -> void:
 var ui=t.ui
 var wheel=preload("res://tests/basic_attack_ui_cases.gd");var motion=preload("res://ui/battle/battle_motion.gd")
 ui.restart(42);ui.game.state.pressure=40.0;ui.render();await t.frames()
 var before=ui.game.export_snapshot()
 var node=func(id): return ui._action_tree().node(id)
 await tap(t,ui.find_child("ActionMenuButton",true,false))
 var opened=ui.action_menu_open
 await tap(t,node.call("ActionCategory_self"))
 var breath=node.call("DeepBreath")
 t.check(opened and breath!=null and not breath.disabled and ui.game.export_snapshot()==before,"LEAF TAPS leaf_taps: one tap opens the tree and one tap unfolds a category")
 if breath==null: return
 await tap(t,breath)
 var shown=ui.action_menu_open and armed_control(ui)==breath and is_instance_valid(ui.term_popup) and ui.term_anchor==breath and ui.game.export_snapshot()==before
 t.check(shown,"LEAF TAPS leaf_taps: the first tap on a leaf shows its details and submits nothing")
 # A leaf that already acted has folded the tree: the steps after it have nothing left to tap.
 if not shown: return
 await tap(t,node.call("ActionCategory_attack"))
 var cleared=armed_control(ui)==null
 await tap(t,node.call("ActionCategory_self"))
 breath=node.call("DeepBreath")
 await tap(t,breath)
 t.check(cleared and ui.action_menu_open and armed_control(ui)==breath and ui.game.export_snapshot()==before,"LEAF TAPS leaf_taps: after a category switch the same leaf starts over with its details")
 await tap(t,breath);await t.frames(4)
 t.check(not ui.action_menu_open and armed_control(ui)==null and ui.game.state.version==before.version+1 and ui.game.state.pressure<before.pressure,"LEAF TAPS leaf_taps: the second tap on the same leaf submits it once and folds the tree")
 ui.restart(42);ui.game.state.energy=0;ui.render();await t.frames()
 before=ui.game.export_snapshot()
 await tap(t,ui.find_child("ActionMenuButton",true,false));await tap(t,node.call("ActionCategory_attack"))
 var strike=node.call("BasicAttack_strike_0")
 for _time in range(3): await tap(t,strike)
 var reason=preload("res://ui/target_queries.gd").find(ui.view,"attack",{"type":"strike","form":0,"enemy":ui.selected_enemy}).reason
 t.check(reason!="" and is_instance_valid(ui.term_popup) and t.visible_text(ui.term_popup).contains(reason) and ui.keyboard_input.selection.is_empty() and ui.game.export_snapshot()==before,"LEAF TAPS leaf_taps: an unusable leaf keeps saying why and never executes")
 var still=ui.display_settings.reduced_card_motion
 ui.display_settings.reduced_card_motion=false
 ui.restart(42);ui.game.state.pressure=40.0;ui.render();await t.frames()
 before=ui.game.export_snapshot()
 await tap(t,ui.find_child("ActionMenuButton",true,false));await tap(t,node.call("ActionCategory_self"))
 var tree=ui._action_tree();wheel.run_to(tree,1.0)
 var grown=func() -> Array:
  tree._stir(0.0);tree._stir(motion.TREE_HOT)
  return tree._nodes.keys().filter(func(id):return is_equal_approx(node.call(id).offset_transform_scale.x,motion.TREE_HOT_SCALE))
 await hold_tap(t,node.call("DeepBreath"))
 var held=[armed_control(ui)==node.call("DeepBreath"),grown.call()]
 await tap(t,node.call("Posture_sit"))
 var passed=[armed_control(ui)==node.call("Posture_sit"),grown.call()]
 t.check(held==[true,["DeepBreath"]] and passed==[true,["Posture_sit"]] and ui.action_menu_open and ui.game.export_snapshot()==before,"LEAF TAPS leaf_taps: a held leaf stays grown after the finger is gone, until another one is selected: "+str([held,passed]))
 ui.display_settings.reduced_card_motion=true
 ui.restart(42);ui.game.state.pressure=40.0;ui.render();await t.frames()
 before=ui.game.export_snapshot()
 await tap(t,ui.find_child("ActionMenuButton",true,false));await tap(t,node.call("ActionCategory_self"))
 tree=ui._action_tree()
 # What each node last drew: the edge of one pointed at, or the plain one.
 var drawn={}
 for id in tree._nodes: node.call(id).draw.connect(func():drawn[id]=tree.node(id).hot())
 var lit=func() -> Array: return tree._nodes.keys().filter(func(id):return drawn.get(id,false))
 var resting=func() -> bool: return not tree.is_processing() and tree._nodes.values().all(func(disc):return disc.offset_transform_scale==Vector2.ONE and disc.z_index==0 and disc.get_node("ActionIcon").drift==Vector3(1,0,0))
 var chosen=func(id: String) -> bool: return armed_control(ui)==node.call(id) and resting.call()
 await hold_tap(t,node.call("DeepBreath"))
 var shows=[[chosen.call("DeepBreath") and not is_instance_valid(ui.term_popup),lit.call()]]
 await tap(t,node.call("Posture_sit"));shows.append([chosen.call("Posture_sit"),lit.call()])
 var point=node.call("Posture_sit").get_global_rect().get_center()
 await finger(t,point,true);await finger(t,point,false,0,true);shows.append([armed_control(ui)==null and resting.call(),lit.call()])
 await hold_tap(t,node.call("DeepBreath"));shows.append([chosen.call("DeepBreath") and ui.game.export_snapshot()==before,lit.call()])
 await tap(t,node.call("DeepBreath"));await t.frames(4)
 var once=not ui.action_menu_open and armed_control(ui)==null and ui.game.state.version==before.version+1
 t.check(shows==[[true,["DeepBreath"]],[true,["Posture_sit"]],[true,[]],[true,["DeepBreath"]]] and once,"LEAF TAPS leaf_taps: with reduced motion the edge alone tells the selected leaf, until another or none is selected, and the next tap submits it once: "+str([shows,once]))
 ui.display_settings.reduced_card_motion=still
 ui.restart(42);await t.frames()

# The tap that opens the tree starts the motion and does not cut it short itself, nor does a finger that is
# only lifted in the middle of it. A finger put down in the
# middle of any segment lands the motion first: the touch bridge notes the leaf at its final place, and the
# tap counts as the first one on it; the second submits once.
static func motion_taps(t) -> void:
 var ui=t.ui
 var still=ui.display_settings.reduced_card_motion
 var wheel=preload("res://tests/basic_attack_ui_cases.gd");var motion=preload("res://ui/battle/battle_motion.gd")
 ui.display_settings.reduced_card_motion=false
 var orb=func(): return ui.find_child("ActionMenuButton",true,false)
 var middles={"orb":motion.TREE_MOVE/2.0,"ring":motion.TREE_INNER_AFTER+motion.TREE_INNER/2.0,"leaves":motion.TREE_OUTER_AFTER+motion.TREE_OUTER/2.0}
 for part in middles:
  ui.restart(42);ui.game.state.pressure=40.0;ui.render();await t.frames()
  t.tap(orb.call());t.tap(ui._action_tree().node("ActionCategory_self"));t.tap(orb.call())
  var before=ui.game.export_snapshot()
  var start=orb.call().get_global_rect().get_center()
  put(t,start,true);put(t,start,false)
  var tree=ui._action_tree();wheel.hold(tree)
  var started=ui.action_menu_open and tree._tween!=null
  wheel.run_to(tree,middles[part])
  put(t,start,false)
  var breath=tree.node("DeepBreath")
  var moving=started and breath!=null and not wheel.landed(tree)
  t.check(moving,"LEAF TAPS motion_taps: the tap that opens the tree lets it play: "+part)
  if not moving: continue
  var point=breath.get_global_rect().get_center()
  await finger(t,point,true)
  var down=[wheel.landed(tree),ui.touch_input.pressed_control.get_ref()==breath]
  await finger(t,point,false)
  t.check(down==[true,true] and ui.action_menu_open and armed_control(ui)==breath and ui.term_anchor==breath and ui.game.export_snapshot()==before,"LEAF TAPS motion_taps: a finger down lands the motion, then the tap shows the details of the leaf under it: "+part+str(down))
  # A first tap that submitted has freed the leaf; the check above is already red.
  if not is_instance_valid(breath): continue
  await tap(t,breath);await t.frames(4)
  t.check(not ui.action_menu_open and ui.game.state.version==before.version+1,"LEAF TAPS motion_taps: the second tap submits it once: "+part)
 ui.display_settings.reduced_card_motion=still
 ui.restart(42);await t.frames()

# A finger on the keys beside the mana bottle, on a dense screen: both are whole hit squares clear of what
# stands around them, the first tap only tells, the second transfers once, and the key that outlives the
# commit starts over.
static func transfer_taps(t) -> void:
 var ui=t.ui
 ui.density_override=BattleMetrics.dp_per_logical(1080,405);ui.restart(42);ui.get_viewport().size_changed.emit()
 ui.game.state.mana=50.0;ui.game.state.flask_mana=40.0;ui.render();await t.frames(4)
 var near=["ManaFlask","EnergyMedallion","DrawPileButton","FlaskDeposit","FlaskWithdraw"].map(func(id):return ui.find_child(id,true,false))
 var key=near[3]
 var faults=[]
 for id in ["FlaskDeposit","FlaskWithdraw"]:
  var rect=ui.find_child(id,true,false).get_global_rect()
  if rect.size.x<102 or rect.size.y<102: faults.append([id,rect.size])
  for other in near.map(func(node):return node.get_global_rect())+[ui.battle_regions.card_band,ui.battle_regions.hand_transit]:
   if other!=rect and other.intersects(rect): faults.append([id,rect,other])
 t.check(bool(ui.battle_regions.coarse) and faults.is_empty(),"SECOND TAP transfer_taps: the keys beside the bottle are whole hit squares, clear of the energy, the bottle, the pile and the hand: "+str(faults))
 var before=ui.game.export_snapshot()
 await tap(t,key)
 t.check(armed_control(ui)==key and is_instance_valid(ui.term_popup) and ui.term_anchor==key and ui.game.export_snapshot()==before,"SECOND TAP transfer_taps: the first tap shows the details and submits nothing")
 await tap(t,key);await t.frames(4)
 var once=[ui.game.state.version-before.version,ui.view.mana,ui.view.mana_flask.mana,is_instance_valid(ui.term_popup)]
 before=ui.game.export_snapshot()
 await tap(t,ui.find_child("FlaskDeposit",true,false))
 t.check(once==[1,40.0,50.0,false] and ui.game.export_snapshot()==before,"SECOND TAP transfer_taps: the second tap stores once and closes the details, and the tap after it only tells again: "+str(once))
 ui.density_override=0.0;ui.get_viewport().size_changed.emit()
 ui.restart(42);await t.frames(4)

static func run(t) -> void:
 var ui=t.ui
 var feedback_duration=ui.feedback_duration
 await second_tap_executes(t)
 await leaf_taps(t)
 await motion_taps(t)
 await transfer_taps(t)
 await tap_slop_and_hold(t)
 await description_reading(t)
 await full_hand_flip(t)
 await touch_body_card_menu(t)
 await fireball_hero_touch(t)
 ui.restart(42);await t.frames();ui.game._discard_end()
 ui.game.state.wall="normal";ui.game.state.wall_distance=0
 var target=ui.game.add_fixture("ankle",400.0,1000.0)
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"concentration")
 ui.card_faces[card.uid]=false;ui.render();await t.frames()
 var point=t.card_point(card.uid);var before=ui.game.export_snapshot()
 await finger(t,point,true)
 t.check(not ui.card_faces[card.uid] and not is_instance_valid(ui.term_popup),"TOUCH initial press neither flips nor shows details")
 await t.create_timer(0.56).timeout;await t.frames()
 t.check(not ui.card_faces[card.uid] and ui.game.state==before,"TOUCH card hold only inspects and never flips or plays")
 t.check(is_instance_valid(ui.term_popup),"TOUCH hold shows details of the current face")
 var effect=ui.card_buttons[card.uid].get_node("CardText/Content/CardEffect").text
 t.check(t.visible_text(ui.term_popup).contains(effect),"TOUCH long-hold details include current card effect even when the printed text fits")
 await t.create_timer(0.6).timeout;await t.frames()
 t.check(not ui.card_faces[card.uid],"TOUCH continued hold preserves the face")
 await finger(t,point,false)
 t.check(ui.game.state==before and ui.card_buttons.has(card.uid),"TOUCH long-hold release never also clicks or spends the card")
 # Lifting the finger restores the raised card, as moving the mouse off it does.
 var lifted=ui.card_buttons[card.uid]
 t.check(not lifted._zoomed and lifted.z_index<=20,"TOUCH lifting after a card hold restores the raised card: zoomed="+str(lifted._zoomed)+" z="+str(lifted.z_index))
 point=t.card_point(card.uid)
 await finger(t,point,true);await move(t,point+Vector2(0,65))
 t.check(not ui.card_faces[card.uid] and not ui.get_viewport().gui_is_dragging(),"TOUCH downward card gesture does not start a play drag")
 await finger(t,point+Vector2(0,65),false)
 t.check(ui.card_faces[card.uid] and ui.game.state==before,"TOUCH downward swipe flips the original card exactly once without spending")
 await t.create_timer(0.3).timeout;await t.frames()
 for canceled in [false,true]:
  point=t.card_point(card.uid)
  var offset=Vector2(0,65 if canceled else 20)
  await finger(t,point,true);await move(t,point+offset);await finger(t,point+offset,false,0,canceled)
  t.check(ui.card_faces[card.uid] and ui.game.state==before,"TOUCH short or canceled downward swipe neither flips nor clicks")
 point=t.card_point(card.uid)
 await finger(t,point,true)
 await move(t,point+Vector2(0,-30))
 var hero=ui.actor_targets.hero.get_global_rect().get_center()
 await move(t,hero);await finger(t,hero,false)
 # Dropping on the hero equals a tap: the restraint picker opens with the single restraint focused;
 # one tap on that frame submits it.
 var focused=ui.find_child("RestraintPicker",true,false)
 var entered=focused!=null and focused.focus_id==String(target.id) and ui.game.state==before
 if focused!=null: await tap(t,focused.find_child("RestraintFrame_"+String(target.id),true,false));await t.frames()
 t.check(entered and not ui.card_buttons.has(card.uid) and ui.view.energy==before.energy-1 and ui.game._equipment(target.id).durability<400,"TOUCH target taps submit the original action exactly once")
 ui.restart(42);await t.frames()
 var attack=t.action_button("BasicAttack_strike_1","node")
 point=attack.get_global_rect().get_center();before=ui.game.export_snapshot()
 await hold(t,point)
 var described=is_instance_valid(ui.term_popup) and ui.term_anchor==attack
 await finger(t,point,false)
 t.check(described and ui.attack_forms.get("strike",0)==0 and ui.keyboard_input.selection.is_empty() and ui.game.state==before,"TOUCH holding an attack leaf shows its details without choosing or attacking")
 await tap(t,ui.find_child("ActionMenuButton",true,false))
 ui.game._gain_charge(3);preload("res://tests/charge_cases.gd").unlock_single(ui.game);ui.render();await t.frames()
 var charge=ui.find_child("StatusIcon_charge",true,false)
 if charge==null: charge=ui.find_child("Status_charge",true,false)
 t.check(charge!=null,"TOUCH charge has a real status control")
 if charge!=null:
  before=ui.game.export_snapshot();point=charge.get_global_rect().get_center()
  await hold(t,point);await finger(t,point,false)
  t.check(ui.game.state.charge_all and ui.game.state.charge==3 and ui.view.energy==before.energy,"TOUCH charge hold reuses zero-cost toggle without spending stacks")
 ui.game.state.pressure=40;ui.render();await t.frames();before=ui.game.export_snapshot()
 var breath=t.action_button("DeepBreath","node");point=breath.get_global_rect().get_center()
 # Eight awaited frames with the first finger down: the hold clock is paused (see full_hand_flip),
 # so only the second finger is under test, not the frame length.
 await tap(t,breath)
 ui.touch_input.set_process(false)
 await finger(t,point,true);await finger(t,point+Vector2(10,0),true,1)
 await finger(t,point+Vector2(10,0),false,1);await finger(t,point,false)
 ui.touch_input.set_process(true)
 t.check(ui.view.energy==before.energy-1,"TOUCH second finger never generates a duplicate click")
 before=ui.game.export_snapshot();point=t.action_button("DeepBreath","node").get_global_rect().get_center()
 await finger(t,point,true);await finger(t,point,false,0,true)
 t.check(ui.game.state==before,"TOUCH canceled contact causes no action")
 # A scroll gesture must not become a tap on the button where it ends.
 var scroller=ScrollContainer.new();scroller.name="TouchScrollProbe"
 scroller.position=Vector2(700,250);scroller.size=Vector2(250,160);scroller.z_index=290
 ui.layout.add_child(scroller)
 var rows=VBoxContainer.new();rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL;scroller.add_child(rows)
 var clicks=[0]
 for index in range(16):
  var row=Button.new();row.text="测试行 "+str(index);row.custom_minimum_size=Vector2(220,40)
  row.pressed.connect(func():clicks[0]+=1);rows.add_child(row)
 await t.frames()
 point=scroller.get_global_rect().position+Vector2(100,125)
 # The finger is down over awaited frames (their number follows whatever is still settling): the
 # hold clock is paused (see full_hand_flip), so the gesture stays a scroll whatever the frame
 # length.
 ui.touch_input.set_process(false)
 await finger(t,point,true);await move(t,point-Vector2(0,90));await finger(t,point-Vector2(0,90),false)
 ui.touch_input.set_process(true)
 t.check(scroller.scroll_vertical>0 and clicks[0]==0 and ui.game.state==before,"TOUCH scrolling changes only the viewport and never clicks a row")
 scroller.queue_free();await t.frames()
 ui._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await t.frames()
 var ring=ui.action_menu_open and ui.action_tree_category==""
 ui._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await t.frames()
 t.check(ring and not ui.action_menu_open and not ui.show_menu and ui.game.state==before,"TOUCH Android back folds the leaves, then the tree, without exiting or changing state")
 ui._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await t.frames()
 t.check(ui.show_menu and ui.game.state==before,"TOUCH Android back opens menu without exiting or changing state")
 ui._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await t.frames()
 t.check(not ui.show_menu and ui.game.state==before,"TOUCH Android back dismisses the open drawer")
 var settings=ui.display_settings;settings.mobile=true
 ui._open_drawer("show_options");await t.frames()
 t.check(ui.find_child("DisplayMode",true,false)==null and ui.find_child("FeedbackSpeed",true,false)!=null,"TOUCH Android settings omit desktop window controls and retain feedback speed")
 var picker=ui.find_child("FeedbackSpeed",true,false)
 var options_scroll=ui.find_child("DisplayOptionsScroll",true,false)
 options_scroll.ensure_control_visible(picker);await t.frames()
 await tap(t,picker)
 t.check(picker.get_popup().visible,"TOUCH Android tap opens a settings dropdown")
 var popup=picker.get_popup()
 await t.create_timer(0.4).timeout
 var row_height=(popup.size.y-popup.get_theme_stylebox("panel").get_minimum_size().y)/popup.item_count
 var choice=Vector2(popup.size.x/2.0,popup.get_theme_stylebox("panel").get_margin(SIDE_TOP)+row_height*2.5)
 for down in [true,false]:
  await finger(t,Vector2(popup.position)+choice,down)
 t.check(not popup.visible and is_equal_approx(ui.feedback_duration,1.8),"TOUCH selecting a dropdown row applies its value through real popup touch input")
 # Reopen a newly built dropdown: cancellation, a second contact and Android back.
 picker=ui.find_child("FeedbackSpeed",true,false)
 options_scroll=ui.find_child("DisplayOptionsScroll",true,false)
 options_scroll.ensure_control_visible(picker);await t.frames();await tap(t,picker)
 popup=picker.get_popup();await t.frames()
 choice=Vector2(popup.position)+Vector2(popup.size.x/2.0,20)
 await finger(t,choice,true);await finger(t,choice,false,0,true)
 t.check(popup.visible and is_equal_approx(ui.feedback_duration,1.8),"TOUCH canceled popup contact preserves the selection")
 ui._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await t.frames()
 t.check(not popup.visible and ui.show_options,"TOUCH Android back closes the dropdown before its settings drawer")
 # Long option lists use the same popup bridge and must scroll without selecting.
 var long_picker=OptionButton.new();long_picker.position=Vector2(650,250);long_picker.size=Vector2(300,50)
 long_picker.z_index=290
 ui.layout.add_child(long_picker)
 for index in range(40): long_picker.add_item("Option "+str(index))
 var choices=[0];long_picker.item_selected.connect(func(_index):choices[0]+=1)
 await t.frames();await tap(t,long_picker);popup=long_picker.get_popup();await t.frames()
 var popup_scroll=popup.get_node("TouchInput")._popup_scroller(popup)
 popup_scroll.scroll_vertical=0;await t.frames()
 point=Vector2(popup.position)+Vector2(100,minf(popup.size.y-30,300))
 await finger(t,point,true);await move(t,point-Vector2(0,90));await finger(t,point-Vector2(0,90),false)
 t.check(popup.visible and popup_scroll.scroll_vertical>0 and choices[0]==0,"TOUCH popup swipe scrolls options without selecting")
 popup.hide();long_picker.queue_free();await t.frames()
 var size=t.root.size;settings.set_mode(0);settings.set_resolution(Vector2i(1280,720))
 t.check(t.root.size==size,"TOUCH mobile settings cannot resize native Android window")
 settings.mobile=false;ui._close_drawers();ui._refresh_drawers();await t.frames()
 # The hold path reaches the same term boxes as the mouse hover on a battle-exterior face
 # (docs/spec/card-terms.md「触发面」).
 ui.restart(42);await t.frames()
 ui._open_drawer("show_encyclopedia");await t.frames()
 var book=ui.find_child("Encyclopedia",true,false)
 book.show_entry(book.rows.filter(func(row):return row.category=="cards" and row.id=="mana_search")[0]);await t.frames()
 var face=ui.find_child("DisplayCard_encyclopedia_mana_search",true,false)
 before=ui.game.export_snapshot()
 await t.move_mouse(Vector2(70,300));await t.frames()
 await hold(t,face.get_global_rect().get_center())
 var side="free" if face.free_face else "bound"
 t.check(Interface.term_boxes(ui.term_popup)==Interface.pinned_terms("mana_search",side),"TOUCH hold shows the same term boxes as hover: "+str(Interface.term_boxes(ui.term_popup)))
 await finger(t,face.get_global_rect().get_center(),false)
 t.check(ui.game.export_snapshot()==before,"TOUCH hold term boxes change no state")
 await t.close_information()
 await noncard_drag(t)
 # The dropdown above chose the slow enemy action speed, which every later suite of this process would wait for.
 ui.feedback_duration=feedback_duration

# Touch: with the fireball armed (F), one tap on the hero enters the restraint picker at once (no
# detail first); a 0.4 s hold on the hero only shows the self-release detail (its name and usable
# piece count), with no picker.
static func fireball_hero_touch(t) -> void:
 var ui=t.ui
 await preload("res://tests/body_layout_ui_cases.gd").fireball_fixture(t,["wrist","ankle"])
 var before=ui.game.export_snapshot()
 await Keys.tap(t,KEY_F)
 var hero=t.hero_point()
 await tap_at(t,hero)
 var entered=ui._body_overlay_mode()=="restraint" and ui.game.export_snapshot()==before
 await Keys.tap(t,KEY_ESCAPE);await Keys.tap(t,KEY_ESCAPE)
 await Keys.tap(t,KEY_F)
 await hold(t,hero)
 var shown=t.visible_text(ui.term_popup) if is_instance_valid(ui.term_popup) else ""
 var held_mode=ui._body_overlay_mode()
 await finger(t,hero,false)
 t.check(entered and shown.contains("火球术 · 自解") and shown.contains("2件") and held_mode=="" and ui._body_overlay_mode()=="" and ui.game.export_snapshot()==before,"TOUCH fireball_hero_touch: a tap on the armed hero enters the picker at once; a hold only shows the self-release detail: "+str([entered,shown,held_mode,ui._body_overlay_mode()]))
 if not ui.keyboard_input.selection.is_empty(): await Keys.tap(t,KEY_ESCAPE)
 ui.restart(42);await t.frames()

# Touch in the body menu (2400x1080 coarse): the first tap on a body card only shows its details;
# the second tap opens the menu; holding a part 0.4 s only shows its details and never arms it;
# a tap on a usable part submits once.
# Touch in the restraint picker (2400x1080 coarse): the second tap on the card enters; a hold on a
# frame only shows its details (a gray frame's reason too); the Android back key and a tap on the
# blank dim layer exit with no command; one tap on a selectable frame submits at once.
static func touch_body_card_menu(t) -> void:
 var ui=t.ui
 var old_size=t.root.size
 t.root.size=Vector2i(2400,1080);ui.density_override=preload("res://ui/battle/battle_metrics.gd").dp_per_logical(1080,405)
 await t.frames(8)
 var card=await preload("res://tests/body_layout_ui_cases.gd").menu_fixture(t,["wrist","ankle","eyes"])
 var before=ui.game.export_snapshot()
 await tap_at(t,t.card_point(card.uid))
 t.check(ui._body_overlay_mode()=="" and armed_control(ui)==ui.card_buttons[card.uid] and ui.game.export_snapshot()==before,"TOUCH MENU touch_body_card_menu: first tap on a body card only shows and selects it")
 await tap_at(t,t.card_point(card.uid))
 var picker=ui.find_child("RestraintPicker",true,false)
 t.check(picker!=null and ui.selected_card==card.uid and ui.game.export_snapshot()==before,"TOUCH MENU touch_body_card_menu: second tap opens the restraint picker without a command: mode="+ui._body_overlay_mode())
 if picker!=null:
  var ankle=String(ui.game.state.equipment.filter(func(e):return e.slot=="ankle")[0].id)
  var gray=picker.focus_order().filter(func(id):return picker.frame_kind(id)!="open")
  var held={}
  for id in [ankle]+gray.slice(0,1):
   picker=ui.find_child("RestraintPicker",true,false)
   var frame=picker.find_child("RestraintFrame_"+id,true,false) if picker!=null else null
   if frame==null: continue
   var point=frame.get_global_rect().get_center()
   await hold(t,point)
   var shown=ui.term_anchor==frame and armed_control(ui)!=frame
   await finger(t,point,false)
   held[id]=shown and ui.game.export_snapshot()==before and ui._body_overlay_mode()=="restraint"
  t.check(held.size()==2 and held.values().all(func(v):return v),"TOUCH MENU touch_body_card_menu: holding a frame (selectable or gray) shows its details without arming or submitting: "+str(held))
  ui._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await t.frames()
  var back_closed=ui.find_child("RestraintPicker",true,false)==null and ui.game.export_snapshot()==before
  await tap_at(t,t.card_point(card.uid));await tap_at(t,t.card_point(card.uid))
  var filter=ui.find_child("BattleFilter",true,false)
  if filter!=null: await tap_at(t,Vector2(filter.get_global_rect().end.x-40,filter.get_global_rect().position.y+40))
  t.check(back_closed and ui.find_child("RestraintPicker",true,false)==null and ui.card_buttons.has(card.uid) and ui.game.export_snapshot()==before,"TOUCH MENU touch_body_card_menu: the Android back key and a tap on the blank dim layer exit with no command")
  await tap_at(t,t.card_point(card.uid));await tap_at(t,t.card_point(card.uid))
  picker=ui.find_child("RestraintPicker",true,false)
  var c=preload("res://ui/target_queries.gd").find(ui.view,"card",{"uid":card.uid,"target":ankle,"free":false})
  if picker!=null: await tap(t,picker.find_child("RestraintFrame_"+ankle,true,false))
  t.check(c.valid and ui.game.state.version==before.version+1 and ui.game.state.energy==before.energy-c.cost and not ui.card_buttons.has(card.uid),"TOUCH MENU touch_body_card_menu: one tap on a selectable frame submits once")
 ui.density_override=0.0
 t.root.size=old_size;await t.frames(8)
 ui.render();await t.frames()

static func noncard_drag(t) -> void:
 var ui=t.ui
 await t.start_practice("Practice_head_harness")
 t.check(await t.click("posture",{"dest":"sit","wall":false}),"TOUCH HOOK noncard_drag: seated practice reaches the hook")
 var choices=preload("res://ui/target_queries.gd").facts(ui.view,"hook").filter(func(row):return row.valid)
 var button=ui.find_child("OpenRestHook",true,false)
 t.check(button!=null and not button.disabled and not button.drag_payload.is_empty() and not choices.is_empty(),"TOUCH HOOK noncard_drag: the hook button is a usable drag source")
 if button==null or choices.is_empty(): return
 var before=ui.game.export_snapshot();var uses=ui.view.hook_uses
 # Dragging the hook button never opens the body layer; the header cancels.
 var point=button.get_global_rect().get_center()
 await finger(t,point,true);await move(t,point+Vector2(0,-45))
 t.check(t.root.gui_is_dragging() and ui._body_overlay_mode()=="","TOUCH HOOK noncard_drag: the hook button starts a native drag without opening the body layer")
 var header=Vector2(800,30)
 await move(t,header);await finger(t,header,false);await t.frames()
 t.check(ui._body_overlay_mode()=="" and ui.view.hook_uses==uses and ui.game.export_snapshot()==before,"TOUCH HOOK noncard_drag: releasing over the header cancels without a hook use")
 # The hero is battlefield too: a hook released on the portrait opens the pick layer like a tap.
 button=ui.find_child("OpenRestHook",true,false)
 point=button.get_global_rect().get_center()
 await finger(t,point,true);await move(t,point+Vector2(0,-45));await t.frames()
 var hero_spot=t.hero_point()
 await move(t,hero_spot);await t.frames()
 await t.capture("ui-hook-drag-hero.png")
 await finger(t,hero_spot,false);await t.frames()
 t.check(ui._body_overlay_mode()=="pick" and ui.view.hook_uses==uses and ui.game.export_snapshot()==before,"TOUCH HOOK noncard_drag: releasing on the portrait opens the pick layer like a tap: "+str([ui._body_overlay_mode(),t.root.gui_is_dragging()]))
 ui._close_body_overlay();ui.render();await t.frames()
 # Releasing on the page body equals tapping the button: the pick layer opens.
 button=ui.find_child("OpenRestHook",true,false)
 point=button.get_global_rect().get_center()
 await finger(t,point,true);await move(t,point+Vector2(0,-45));await t.frames()
 var zone=ui.find_child("HookPlayArea",true,false)
 # The release spot is page body no other control covers (the relic strip keeps its own input).
 var built=zone!=null
 var spot=t.blank_stage_point("HookPlayArea")
 await move(t,spot);await finger(t,spot,false);await t.frames()
 t.check(built and ui._body_overlay_mode()=="pick" and ui.view.hook_uses==uses and ui.game.export_snapshot()==before,"TOUCH HOOK noncard_drag: releasing on the page body opens the pick layer like a tap: "+str([built,spot,ui._body_overlay_mode(),t.root.gui_is_dragging()]))
 var part=t.hook_part(String(choices[0].payload.target))
 if ui._body_overlay_mode()!="pick" or part==null: return
 # A pick part is a target control: holding shows its rows, one tap uses the hook once.
 var center=part.get_global_rect().get_center()
 await hold(t,center)
 t.check(ui.term_anchor==part and preload("res://ui/battle/detail_hint.gd").kind(part)==&"target" and ui.game.export_snapshot()==before,"TOUCH HOOK noncard_drag: holding a pick part shows its details without using the hook")
 await finger(t,center,false)
 t.check(ui.game.export_snapshot()==before and ui._body_overlay_mode()=="pick","TOUCH HOOK noncard_drag: lifting a pick part hold uses nothing")
 await tap(t,t.hook_part(String(choices[0].payload.target)))
 t.check(ui.view.hook_uses==uses-1 and ui._body_overlay_mode()=="","TOUCH HOOK noncard_drag: one tap on a usable part uses the hook once and closes the layer")
 ui.restart(42);await t.frames()
