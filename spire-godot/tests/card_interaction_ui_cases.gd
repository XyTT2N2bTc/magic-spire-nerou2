extends RefCounted
const Give=preload("res://tests/curse_cases.gd")
const Touch=preload("res://tests/touch_ui_cases.gd")
const Feedback=preload("res://ui/combat_feedback.gd")
const CardFace=preload("res://ui/card_face.gd")

# Every face on screen that shows the same card as `face`, itself included; a face hidden behind its
# drag or flip copy (alpha 0) does not show.
static func copies(t, face) -> Array:
 return t.ui.find_children("*","Button",true,false).filter(func(node):return node.get_script()==CardFace and node.symbol==face.symbol and node.is_visible_in_tree() and node.modulate.a>0)

# The canvas rect a control covers, tilt and zoom included.
static func covered(control: Control) -> Rect2:
 return control.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,control.size)

# Whether the open detail panel explains `face`, shows whole on screen and leaves the face uncovered.
static func panel_clear(t, face) -> bool:
 var popup=t.ui.find_child("TermExplanation",true,false)
 if popup==null or not popup.is_visible_in_tree() or t.ui.term_anchor!=face: return false
 return Rect2(Vector2.ZERO,Vector2(t.root.size)).encloses(covered(popup)) and not covered(popup).intersects(covered(face))

# What a real hover does to a card of a page (departure, rewards), read once any hover motion would have
# landed. `frame` is the part of the screen the page shows its cards in.
static func page_hover(t, face, frame: Rect2) -> Dictionary:
 await t.move_mouse(Vector2(20,880));await t.frames()
 var rest=covered(face);var shown=copies(t,face)
 await t.move_mouse(face.get_global_transform_with_canvas()*Vector2(80,75))
 await t.create_timer(0.2).timeout;await t.frames()
 return {"still":covered(face)==rest,"whole":frame.grow(0.5).encloses(covered(face)),"single":face in shown and copies(t,face)==shown,"panel":panel_clear(t,face)}

static func setup(t, type: String) -> String:
 var ui=t.ui
 ui.restart(42);await t.frames();ui.game._discard_end()
 var card=Give.give(ui.game,type)
 card.draw_free=false
 ui.card_faces[card.uid]=false;ui.render();await t.frames()
 return card.uid

static func start(t, uid: String) -> void:
 await t.move_mouse(t.card_point(uid))
 var point=t.card_point(uid)
 await t.mouse_button(point,MOUSE_BUTTON_LEFT,true)
 await t.move_mouse(point+Vector2(0,-50),true)
 t.check(t.root.gui_is_dragging(),"CARD INPUT native upward drag starts")

static func refreshed_preview(t) -> void:
 var ui=t.ui
 var uid=await setup(t,"panic")
 await t.move_mouse(Vector2(80,80))
 var button=ui.card_buttons[uid]
 var initial_id=button.get_instance_id()
 ui.game.state.energy=0
 var before=ui.game.export_snapshot()
 ui.present(["hand"],ui.game.get_view());await t.frames()
 t.check(ui.card_buttons[uid].get_instance_id()==initial_id,"CARD PREVIEW incremental update retains the interactive card")
 await start(t,uid)
 var current=button.find_child("CardAvailability",true,false)
 var preview=ui.find_child("CardDragPreview",true,false)
 var shown=preview.find_child("CardAvailability",true,false) if preview!=null else null
 t.check(current!=null and not current.text.is_empty(),"CARD PREVIEW zero energy provides a changed availability value")
 t.check(current!=null and shown!=null and shown.text==current.text,"CARD PREVIEW the drag copy of a reused card reads current availability rather than its mount snapshot")
 var back=Vector2(820,790)
 await t.move_mouse(back,true);await t.mouse_button(back,MOUSE_BUTTON_LEFT,false)
 t.check(ui.game.export_snapshot()==before,"CARD PREVIEW refreshed drag copy preserves state and RNG")

static func full_escape(t) -> void:
 var ui=t.ui
 for second in [false,true]:
  var uid=await setup(t,"full_escape")
  var g=ui.game
  g.state.energy=2
  var wrist=g.add_fixture("wrist",6)
  var shin=g.add_fixture("calf",6)
  ui.render();await t.frames()
  if second: await t.flip(uid)
  var face=ui.card_buttons[uid]
  t.check(face.get_node("CardCost").text=="X" and t.visible_text(face).contains("滑脱4×X" if second else "挣扎4×X") and t.visible_text(face).contains("顺延"),"FULL ESCAPE UI each bound face displays X, the correct method and continuation")
  await preload("res://tests/curse_ui_cases.gd").click_card(t,uid)
  var hit_targets=g.state.logs.filter(func(log):return log.data.has("follow_through_hit")).map(func(log):return log.data.follow_through_hit.target)
  t.check(g.state.energy==0 and wrist.id in hit_targets and shin.id in hit_targets and g.state.discard.any(func(card):return card.uid==uid),"FULL ESCAPE UI native click plays on both eligible parts without target selection")

static func run(t) -> void:
 await full_escape(t)
 await refreshed_preview(t)
 var ui=t.ui
 var uid=await setup(t,"strain")
 var before=ui.game.export_snapshot()
 await t.move_mouse(t.card_point(uid));await t.create_timer(0.2).timeout;await t.frames()
 var hovered=ui.card_buttons[uid]
 t.check(hovered.scale.x>1 and copies(t,hovered)==[hovered],"CARD HOVER the raised hand card is the only copy of itself on screen: "+str(copies(t,hovered)))
 t.check(ui.game.export_snapshot()==before,"CARD HOVER never pays, changes RNG or writes state")
 await t.capture("ui-card-inspection.png")
 await t.flip(uid)
 t.check(ui.card_faces[uid] and ui.game.export_snapshot()==before,"CARD FLIP native right click updates face without a command")
 t.check(ui.find_child("CardFlipOld",true,false)!=null and ui.find_child("CardFlipNew",true,false)!=null,"CARD FLIP both sides participate in the visual turn")
 await t.capture("ui-card-flip.png")
 await t.create_timer(0.35).timeout;await t.frames()
 t.check(ui.card_buttons[uid].modulate.a==1 and ui.find_child("CardFlipOld",true,false)==null,"CARD FLIP restores original interactive card and removes ghosts")
 await t.flip(uid);await t.flip(uid)
 await t.create_timer(0.35).timeout;await t.frames()
 t.check(ui.card_faces[uid] and ui.card_buttons[uid].modulate.a==1 and ui.game.export_snapshot()==before,"CARD FLIP repeated flips preserve parity and restore opacity")
 uid=await setup(t,"strain")
 ui.game.add_fixture("ankle",100,100);ui.render();await t.frames()
 before=ui.game.export_snapshot()
 await start(t,uid)
 t.check(ui.find_child("CardDragPreview",true,false)!=null and not ui.card_interaction.targeting,"CARD DRAG body card keeps a full card preview and draws no aim arc")
 var drag_preview=ui.find_child("CardDragPreview",true,false)
 t.check(drag_preview!=null and (drag_preview.get_child(0).get_global_transform()*Vector2(80,75)).distance_to(t.mouse_position)<2,"CARD DRAG keeps the original grabbed point under the cursor: offset="+str(drag_preview.get_child(0).position)+" transform="+str(drag_preview.get_child(0).get_global_transform())+" pointer="+str(t.mouse_position))
 t.check(ui.find_child("SelfCardPlayArea",true,false)==null and ui.find_child("CardCastZone",true,false)==null and ui.find_child("BodyCardPlayArea",true,false)!=null,"CARD DRAG equipment-targeted card gets the body-card battlefield receiver, not the self-play surface: "+str([ui.find_child("CardCastZone",true,false)!=null,ui.find_child("BodyCardPlayArea",true,false)!=null]))
 t.check(ui.card_buttons[uid].modulate.a==0 and copies(t,ui.card_buttons[uid])==[drag_preview.get_child(0)] and ui.find_child("CardFlipOld",true,false)==null,"CARD DRAG hides the source and every other copy of the card")
 await t.move_mouse(ui.body_buttons.ankle.get_global_rect().get_center(),true)
 t.check(ui.card_interaction.endpoint.distance_to(ui.body_buttons.ankle.get_global_rect().get_center())<100,"CARD AIM tracks synthesized pointer position rather than the OS cursor")
 # A body card drag lists no target cells: its receiver is the blank battlefield (BodyCardPlayArea),
 # and over it the aim takes that native receiver's acceptance.
 var stage=t.blank_stage_point()
 await t.move_mouse(stage,true)
 t.check(ui.card_interaction.accepted,"CARD AIM uses the native receiver's acceptance result")
 await t.capture("ui-card-targeting.png")
 # The hand is cancel space (blank battlefield would equal a click on this body card).
 var cancel_point=t.card_point(uid)+Vector2(160,0)
 await t.move_mouse(cancel_point,true);await t.mouse_button(cancel_point,MOUSE_BUTTON_LEFT,false)
 t.check(ui.game.export_snapshot()==before and ui.active_drag.is_empty() and ui.card_interaction.drag.is_empty(),"CARD CANCEL invalid release clears aim without a command")
 t.check(ui.card_buttons[uid].modulate.a==1 and ui.find_child("CardDragPreview",true,false)==null,"CARD CANCEL restores the hand source and removes the moving card")
 # Counterexample: a card aimed at an enemy still draws the aim arc.
 uid=await setup(t,"pocket_knife")
 ui.game.state.equipment.clear();ui.game.add_fixture("palm",10);ui.render();await t.frames()
 await t.move_mouse(Vector2(1100,90))
 # As at the first drag of a session, when no earlier flip or drag has left the drag layer behind.
 if is_instance_valid(ui.card_interaction): ui.card_interaction.free()
 await start(t,uid)
 t.check(ui.card_interaction.targeting,"CARD DRAG an enemy-target card draws the aim arc")
 t.check(ui.card_interaction.pointer.distance_to(t.mouse_position)<1,"CARD AIM the first drag of a session aims from the pointer at once: "+str(ui.card_interaction.pointer))
 cancel_point=t.card_point(uid)+Vector2(160,0)
 await t.move_mouse(cancel_point,true);await t.mouse_button(cancel_point,MOUSE_BUTTON_LEFT,false)
 uid=await setup(t,"panic")
 before=ui.game.export_snapshot()
 await start(t,uid)
 var zone=ui.find_child("CardCastZone",true,false)
 t.check(zone!=null and not ui.card_interaction.targeting,"CARD CAST untargeted card exposes a cast zone without a target arc")
 t.check(not ui.drag_hints.any(func(hint):return hint.get_meta("target_id","")=="hero"),"CARD COPY self highlight does not repeat the card effect in a second panel")
 if zone!=null:
  t.check(t.visible_text(zone.get_parent()).strip_edges()=="","CARD COPY self play has no action box")
  var destination=Vector2(820,340)
  await t.move_mouse(destination,true)
  await t.capture("ui-card-self-release.png")
  await t.move_mouse(destination,true);await t.mouse_button(destination,MOUSE_BUTTON_LEFT,false)
  t.check(ui.game.state.exhaust.any(func(card):return card.uid==uid) and ui.game.state.version==before.version+1,"CARD CAST native drop consumes exactly one original command")
  t.check(ui.find_child("CardUseResult",true,false)==null,"CARD COPY successful play has no duplicate announcement")
 # Single-face cards and canceled gestures must not accidentally use the card.
 uid=await setup(t,"sensitive")
 before=ui.game.export_snapshot()
 var point=t.card_point(uid)
 await Touch.finger(t,point,true);await Touch.move(t,point+Vector2(0,70));await Touch.finger(t,point+Vector2(0,70),false)
 t.check(not ui.card_faces[uid] and ui.game.export_snapshot()==before,"CARD SWIPE single-face card cannot flip or play")
 uid=await setup(t,"strain")
 ui.display_settings.reduced_card_motion=true
 before=ui.game.export_snapshot()
 await t.flip(uid)
 t.check(ui.card_faces[uid] and ui.card_buttons[uid].modulate.a==1 and ui.find_child("CardFlipOld",true,false)==null and ui.game.export_snapshot()==before,"CARD MOTION reduced mode keeps flip semantics without ghosts")
 ui.display_settings.reduced_card_motion=false

 var window_size=t.root.size
 t.root.size=Vector2i(1280,720);await t.frames()
 await start(t,uid)
 var moving=ui.find_child("CardDragPreview",true,false)
 t.check(moving!=null and moving.get_child(0).get_global_transform().get_scale().is_equal_approx(ui.card_buttons[uid].get_global_transform().get_scale()),"CARD DRAG preview follows actual viewport scale rather than fixed screen pixels")
 t.check(moving!=null and (moving.get_child(0).get_global_transform()*Vector2(80,75)).distance_to(t.mouse_position)<2,"CARD DRAG scaled preview keeps the original grabbed point under the cursor")
 await t.move_mouse(Vector2(10,10),true);await t.mouse_button(Vector2(10,10),MOUSE_BUTTON_LEFT,false)
 t.root.size=window_size;await t.frames()
 await drag_lifecycle(t)
 await rebound_and_press(t)
 await hover_zoom(t)
 await hover_panel(t)
 await transfer_ghosts(t)
 await flight_details(t)
 await self_release(t)
 await damage_records(t)
 await equipment_hits(t)
 await failed_cast(t)

static func rebound_and_press(t) -> void:
 var ui=t.ui
 for reduced in [false,true]:
  ui.display_settings.reduced_card_motion=reduced
  var uid=await setup(t,"strain")
  ui.game.add_fixture("ankle",100,100);ui.render();await t.frames()
  var card=ui.card_buttons[uid]
  var before=ui.game.export_snapshot()
  await start(t,uid)
  # The header is cancel space; blank battlefield is the body card's click receiver.
  var release=Vector2(800,30)
  await t.move_mouse(release,true);await t.mouse_button(release,MOUSE_BUTTON_LEFT,false)
  card=ui.card_buttons[uid]
  var away=card.position.distance_to(card.home)
  if reduced: t.check(away<1 and card.modulate.a==1,"CARD REBOUND reduced motion returns the canceled card to its hand slot at once: away="+str(away))
  else: t.check(away>60 and card.modulate.a==1,"CARD REBOUND canceled card starts visible from the release point: away="+str(away))
  await t.create_timer(0.2).timeout;await t.frames(1)
  card=ui.card_buttons[uid]
  t.check(card.position.distance_to(card.home)<1 and card.modulate.a==1 and ui.game.export_snapshot()==before,"CARD REBOUND canceled card is home within 0.2 s with no command or state change")
 ui.display_settings.reduced_card_motion=false
 var uid=await setup(t,"strain")
 var before=ui.game.export_snapshot()
 var point=t.card_point(uid)
 await t.move_mouse(point);await t.create_timer(0.2).timeout;await t.frames(1)
 await t.mouse_button(point,MOUSE_BUTTON_LEFT,true);await t.create_timer(0.08).timeout;await t.frames(1)
 var pressed=ui.card_buttons[uid].scale.x
 # Release off the card so the press stays a pure presentation probe and never clicks.
 await t.mouse_button(Vector2(1520,840),MOUSE_BUTTON_LEFT,false);await t.create_timer(0.2).timeout;await t.frames(1)
 var released=ui.card_buttons[uid].scale.x
 point=t.card_point(uid)
 await t.mouse_button(point,MOUSE_BUTTON_LEFT,true);await t.move_mouse(point+Vector2(0,-50),true);await t.create_timer(0.08).timeout;await t.frames(1)
 var dragging=ui.card_buttons[uid].scale.x
 await t.move_mouse(Vector2(1520,840),true);await t.mouse_button(Vector2(1520,840),MOUSE_BUTTON_LEFT,false)
 var unchanged=ui.game.export_snapshot()==before
 uid=await setup(t,"sensitive")
 point=t.card_point(uid)
 await t.move_mouse(point);await t.create_timer(0.2).timeout;await t.frames(1)
 await t.mouse_button(point,MOUSE_BUTTON_LEFT,true);await t.create_timer(0.08).timeout;await t.frames(1)
 var unplayable=ui.card_buttons[uid].scale.x
 await t.mouse_button(Vector2(1520,840),MOUSE_BUTTON_LEFT,false)
 var zoom=preload("res://ui/card_face.gd").HOVER_ZOOM
 t.check(is_equal_approx(pressed,zoom*0.96) and unchanged and is_equal_approx(released,1.0) and is_equal_approx(dragging,1.0) and is_equal_approx(unplayable,zoom),"CARD PRESS a draggable card shrinks to 0.96 of its hover zoom while held and recovers on release or drag; an unplayable card stays put; no command is sent: "+str([pressed,released,dragging,unplayable]))

# Runs a hand card's live hover tweens `seconds` further without waiting for a frame.
static func hover_step(card, seconds: float) -> void:
 for motion in [card.tween,card.press_tween]:
  if is_instance_valid(motion) and motion.is_valid(): motion.custom_step(seconds)

# A card on its way to or from the hand, dealt by a real restart and played by a real click: its size and
# tilt keep pace with its place along the same eased-out curve. The first ghost's own tween is stepped
# by hand within the frame that started it; its journey is the stretch in which the size changes.
static func transfer_ghosts(t) -> void:
 var ui=t.ui
 var faults=[]
 for way in ["draw","play"]:
  if way=="draw": ui.restart(42)
  else:
   var uid=await setup(t,"panic")
   await t.move_mouse(t.card_point(uid))
   preload("res://tests/body_layout_ui_cases.gd").motion_click(t,t.card_point(uid))
  var ghosts=ui.card_motion.get_children().filter(func(node):return node.name.begins_with("CardMotion_"+way) and not node.is_queued_for_deletion()) if is_instance_valid(ui.card_motion) else []
  if ghosts.is_empty() or ui.card_motion.running.is_empty(): faults.append(way+": no ghost");continue
  var ghost=ghosts[0];var journey: Tween=ui.card_motion.running[0]
  var seen=[[ghost.position,ghost.scale.x,ghost.rotation]]
  for step in 200:
   if ghost.is_queued_for_deletion(): break
   journey.custom_step(0.01)
   var now=[ghost.position,ghost.scale.x,ghost.rotation]
   if is_equal_approx(now[1],seen[0][1]): seen=[now]
   else: seen.append(now)
  var middle=seen[seen.size()/2];var goal=seen[-1]
  if seen.size()<20 or not ghost.is_queued_for_deletion() or goal[2]==seen[0][2]: faults.append([way,"journey",seen.size(),goal]);continue
  var place=seen[0][0].distance_to(middle[0])/seen[0][0].distance_to(goal[0])
  var others=[1,2].map(func(i):return (middle[i]-seen[0][i])/(goal[i]-seen[0][i]))
  if place<=0.8 or others.any(func(share):return absf(share-place)>0.02): faults.append([way,place,others])
  await t.frames()
 t.check(faults.is_empty(),"CARD FX transfer_ghosts: a dealt and a played card grow or shrink and turn at the pace they travel, past 0.8 of the way at half the journey: "+str(faults))

# A card on its way to or from a pile is drawn by a copy that is built in the canvas corner. With the
# pointer resting there, a deal and a turn ended by key open no details, in flight or afterwards. Nearest
# counterexample: over a real hand card they open, when the pointer arrives and again when that card is
# refreshed in place under it. The host stands in a viewport of its own, where the engine answers the pointer with
# the last pushed motion; in the window it answers with the system pointer, which no test may move.
static func flight_details(t) -> void:
 var stage=SubViewport.new();stage.size=Vector2i(1600,900)
 var ui=load("res://main.tscn").instantiate()
 ui.persistence_enabled=false;ui.feedback_duration=0.04
 ui.game_factory=preload("res://tests/game_fixture.gd");ui.game=ui.game_factory.new()
 t.root.add_child(stage);stage.add_child(ui)
 stage.notification(Node.NOTIFICATION_VP_MOUSE_ENTER)
 ui.display_settings.first_battle_tutorial_seen=true
 var rest=func(point: Vector2) -> void:
  var motion=InputEventMouseMotion.new();motion.position=point;motion.global_position=point
  stage.push_input(motion,true)
  for _frame in 3: await t.process_frame
 # Watches every frame until the last copy has landed and a few more: the kinds of copies seen and the
 # anchors of any details open meanwhile.
 var land=func() -> Dictionary:
  var seen={"kinds":{},"open":{}}
  var still=0
  for _frame in 1200:
   await t.process_frame
   var flying=ui.card_motion.get_children().filter(func(node):return node is Button and not node.is_queued_for_deletion()) if is_instance_valid(ui.card_motion) else []
   for copy in flying: seen.kinds[String(copy.name).get_slice("_",1)]=true
   if is_instance_valid(ui.term_popup): seen.open[String(ui.term_anchor.name) if is_instance_valid(ui.term_anchor) else "freed"]=true
   still=0 if not flying.is_empty() or is_instance_valid(ui.enemy_feedback) else still+1
   if still==5: break
  return seen
 ui.restart(42);await land.call()
 # A spot inside the rect the copies are built in whose own control has no details to show.
 var corner=Vector2.ZERO
 for spot in [Vector2(60,60),Vector2(60,130),Vector2(120,130),Vector2(60,220),Vector2(150,220)]:
  await rest.call(spot)
  if not is_instance_valid(ui.term_popup): corner=spot;break
 ui.restart(42)
 var dealt=await land.call()
 var round=int(ui.game.state.round)
 for down in [true,false]:
  var key=InputEventKey.new();key.keycode=KEY_E;key.pressed=down
  stage.push_input(key,true)
 var ended=await land.call()
 var placed=corner!=Vector2.ZERO and ui.get_global_mouse_position().distance_to(corner)<1 and int(ui.game.state.round)==round+1
 ui.game._discard_end()
 var card=Give.give(ui.game,"strain")
 ui.card_faces[card.uid]=false;ui.render();await t.process_frame
 await rest.call(ui.card_buttons[card.uid].get_global_transform_with_canvas()*Vector2(80,75))
 var arrived=is_instance_valid(ui.term_popup) and ui.term_anchor==ui.card_buttons[card.uid]
 ui._hide_term();ui.game.state.energy=0;ui.present(["hand"],ui.game.get_view())
 for _frame in 3: await t.process_frame
 var refreshed=is_instance_valid(ui.term_popup) and ui.term_anchor==ui.card_buttons[card.uid]
 t.check(placed and dealt.kinds.has("draw") and ended.kinds.has("draw") and ended.kinds.has("discard") and dealt.open.is_empty() and ended.open.is_empty() and arrived and refreshed,"CARD FX flight_details: dealt and discarded copies open no details over a pointer resting where they are built, and a real hand card under the pointer still does: "+str([corner,placed,dealt,ended,arrived,refreshed]))
 t.root.remove_child(stage);stage.queue_free();await t.frames()

# docs/spec/release-interface.md「卡面尺寸与图鉴预览」: the detail panel of a hand card. Both ends and an
# overlapped card of a full hand by real hover, while the card is still rising and once it has risen;
# boundary: the tilted end cards at rest under keyboard focus.
static func hover_panel(t) -> void:
 var ui=t.ui
 await setup(t,"strain")
 while ui.game.state.hand.size()<10: Give.give(ui.game,"strain")
 ui.render();await t.frames()
 var away=Vector2(1100,90)
 var faults=[]
 for index in [0,3,9]:
  await t.move_mouse(away);await t.create_timer(0.2).timeout;await t.frames()
  var uid=String(ui._hand_layout[index]);var card=ui.card_buttons[uid]
  await t.move_mouse(t.card_point(uid))
  var rising=panel_clear(t,card)
  await t.create_timer(0.2).timeout;await t.frames()
  if not rising or not panel_clear(t,card) or not card.scale.x>1: faults.append([index,rising,panel_clear(t,card),card.scale.x,covered(card)])
 await t.move_mouse(away);await t.create_timer(0.2).timeout;await t.frames()
 for index in [0,9]:
  var card=ui.card_buttons[String(ui._hand_layout[index])]
  card.grab_focus();await t.frames()
  if not panel_clear(t,card) or is_zero_approx(card.rotation): faults.append([index,"focus",card.rotation,covered(card)])
  card.release_focus()
 t.check(faults.is_empty(),"CARD HOVER the detail panel stands beside its hand card, on screen and never over it, while the card rises, once it has risen and under focus at rest: "+str(faults))

static func self_release(t) -> void:
 var ui=t.ui
 for touch in [false,true]:
  var uid=await setup(t,"panic")
  var before=ui.game.export_snapshot()
  await start(t,uid)
  var back=Vector2(820,790)
  await t.move_mouse(back,true);await t.mouse_button(back,MOUSE_BUTTON_LEFT,false)
  t.check(ui.game.export_snapshot()==before and ui.card_buttons[uid].modulate.a==1,"CARD SELF returning to the hand cancels without paying")
  var target=ui.actor_targets[ui.view.enemies[0].id].get_global_rect().get_center()
  if touch:
   var point=t.card_point(uid)
   await Touch.finger(t,point,true);await Touch.move(t,point+Vector2(0,-50));await Touch.move(t,target);await Touch.finger(t,target,false)
  else:
   await start(t,uid);await t.move_mouse(target,true);await t.mouse_button(target,MOUSE_BUTTON_LEFT,false)
  t.check(ui.game.state.exhaust.any(func(card):return card.uid==uid) and ui.game.state.version==before.version+1,"CARD SELF battlefield release resolves once even above an enemy for mouse and touch")
 var uid=await setup(t,"panic")
 ui.game.state.energy=0;ui.render();await t.frames()
 var before=ui.game.export_snapshot()
 await start(t,uid)
 t.check(ui.find_child("SelfCardPlayArea",true,false)==null,"CARD SELF unaffordable card does not enable battlefield release")
 var field=Vector2(820,340)
 await t.move_mouse(field,true);await t.mouse_button(field,MOUSE_BUTTON_LEFT,false)
 t.check(ui.game.export_snapshot()==before and ui.card_buttons[uid].modulate.a==1,"CARD SELF unaffordable release preserves state and restores its source")

static func drag_lifecycle(t) -> void:
 var ui=t.ui
 var uid=await setup(t,"strain")
 var before=ui.game.export_snapshot()
 await t.flip(uid)
 await start(t,uid)
 t.check(ui.card_buttons[uid].modulate.a==0 and ui.find_child("CardFlipOld",true,false)==null,"CARD DRAG starting during a flip leaves only the drag preview")
 await t.move_mouse(Vector2(1520,840),true);await t.mouse_button(Vector2(1520,840),MOUSE_BUTTON_LEFT,false)
 t.check(ui.card_buttons[uid].modulate.a==1 and ui.game.export_snapshot()==before,"CARD DRAG quick flip and cancel restores opacity without payment")
 ui.game.state.energy=0;ui.render();await t.frames()
 before=ui.game.export_snapshot()
 ui.display_settings.reduced_card_motion=true
 await start(t,uid)
 t.check(ui.card_buttons[uid].modulate.a==0 and ui.active_drag.get("card_uid","")==uid,"CARD DRAG unavailable card still lifts its source in reduced-motion mode")
 await t.move_mouse(Vector2(1520,840),true);await t.mouse_button(Vector2(1520,840),MOUSE_BUTTON_LEFT,false)
 t.check(ui.card_buttons[uid].modulate.a==1 and ui.card_buttons[uid].modulate.r<0.7 and ui.game.export_snapshot()==before,"CARD DRAG rejected card returns with its original unavailable tint")
 ui.display_settings.reduced_card_motion=false

static func equipment_hits(t) -> void:
 var ui=t.ui
 var uid=await setup(t,"repeated_strain")
 var target=ui.game.add_fixture("ankle",100,100)
 ui.render();await t.frames()
 var before=ui.view
 var choice=preload("res://ui/target_queries.gd").find(ui.view,"card",{"uid":uid,"free":false,"target":target.id})
 t.check(not choice.is_empty() and choice.valid,"CARD EQUIPMENT actual multihit card has a valid target")
 if choice.is_empty() or not choice.valid: return
 ui.command_router.emit("card",choice);await t.frames(2,false)
 var hits=[]
 for i in range(before.logs.size(),ui.view.logs.size()):
  var record=ui.view.logs[i].data
  if record.has("follow_through_hit"): hits.append(record.follow_through_hit)
 var labels=ui.layout.find_children("EquipmentHitFeedback*","Label",true,false)
 t.check(hits.size()==5 and labels.size()==5,"CARD EQUIPMENT five actual releases produce five hit feedback entries")
 for i in range(mini(labels.size(),hits.size())):
  t.check(labels[i].get_meta("target")==hits[i].target and is_equal_approx(labels[i].get_meta("damage"),maxf(0,hits[i].before-hits[i].after)),"CARD EQUIPMENT hit feedback follows actual target and durability delta")

static func damage_records(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames()
 ui.game.state.energy=4;ui.game.state.posture="sit";ui.game.state.charge=0
 ui.game.state.enemies[0].hp=1000;ui.game.state.enemies[0].max_hp=1000
 ui.render();await t.frames()
 var before=ui.view
 ui.attack_forms.kick=3;ui.render();await t.frames()
 t.check(await t.click("attack",{"type":"kick","form":3,"enemy":ui.game.state.enemies[0].id},false),"CARD HITS actual multi-hit action commits")
 var expected=[]
 for i in range(before.logs.size(),ui.view.logs.size()):
  var data=ui.view.logs[i].data
  if data.has("damage") and data.has("enemy") and ui.actor_targets.has(data.enemy): expected.append(data.damage)
 var labels=ui.layout.find_children("DamageFeedback*","Label",true,false)
 t.check(expected.size()>1 and labels.size()==expected.size(),"CARD HITS creates one feedback per committed hit rather than a summed hit")
 for i in range(mini(labels.size(),expected.size())): t.check(is_equal_approx(labels[i].get_meta("damage"),expected[i]),"CARD HITS uses committed damage including per-hit reductions")
 var snapshot=ui.game.export_snapshot()
 await t.create_timer(2).timeout;await t.frames()
 t.check(ui.game.export_snapshot()==snapshot,"CARD HITS animation does not reapply damage or spend resources")

static func failed_cast(t) -> void:
 var ui=t.ui
 var uid=await setup(t,"henshin")
 ui.game.state.pressure=99;ui.game.state.mana=100;ui.game.state.energy=10
 var profile=ui.game.cast_view(ui.game.Cards.cast_profile(ui.game,"henshin"))
 var rng=ui.game.state.rng.magic
 while ui.game._random_index("magic",ui.game.B.CAST_ROLL_STEPS)<profile.winning_rolls: rng=ui.game.state.rng.magic
 ui.game.state.rng.magic=rng
 ui.render();await t.frames()
 var candidates=preload("res://ui/target_queries.gd").select(ui.view,"card",{"uid":uid,"free":false})
 var choice=candidates.filter(func(c):return c.valid)
 t.check(not choice.is_empty(),"CARD FAILURE fixture exposes a real cast")
 if choice.is_empty(): return
 ui.command_router.emit("card",choice[0]);await t.frames(2,false)
 var notice=ui.find_child("CardUseResult",true,false)
 t.check(notice!=null and t.visible_text(notice).contains("施法失败") and ui.game.state.hand.any(func(card):return card.uid==uid),"CARD FAILURE failed spell remains in hand with a distinct result")
 t.check(ui.find_child("HeroManaValue",true,false).text.begins_with(ui.game.number(ui.view.mana)+"/"),"CARD RESOURCE number shows committed mana while the feedback runs")

# docs/spec/release-interface.md「卡面尺寸与图鉴预览」: hover zoom. Mouse hover on an overlapped
# card (positive), finger hold (positive: 0.4 s details, no submit), drag start cancels the zoom
# (boundary), reduced card motion lands in the same frame; neighbours never move and no command
# is sent. Stepped by hand within one frame (no clock), the lift, the turn and the zoom are most of
# their way at half of HOVER_SECONDS (they ease out; an even pace reads one half), and a quick sweep
# over four cards takes each from where it is: nothing jumps, and one HOVER_SECONDS after the last
# move only the last card is raised.
static func hover_zoom(t) -> void:
 var ui=t.ui
 await setup(t,"strain")
 while ui.game.state.hand.size()<10: Give.give(ui.game,"strain")
 # A body target keeps the released strain drag a cancel instead of a self play.
 ui.game.add_fixture("ankle",100,100)
 ui.render();await t.frames()
 await t.move_mouse(Vector2(1100,90))
 await t.create_timer(0.2).timeout;await t.frames()
 var order=ui._hand_layout
 t.check(order.size()==10,"CARD ZOOM fixture holds ten hand cards: "+str(order.size()))
 if order.size()<5: return
 var uid=String(order[3])
 var card=ui.card_buttons[uid]
 var left=ui.card_buttons[String(order[2])].position
 var right=ui.card_buttons[String(order[4])].position
 var before=ui.game.export_snapshot()
 t.check(right.x-card.position.x<card.size.x,"CARD ZOOM the fourth card is overlapped by its neighbour")
 var Layout=preload("res://tests/body_layout_ui_cases.gd")
 # How far a face is raised, by place, tilt and size: 0 at rest, 1 raised.
 var raised=func(face):return [face.position.distance_to(face.home)/CardFace.HOVER_LIFT,1.0-face.rotation/face.resting_angle,(face.scale.x-1.0)/(CardFace.HOVER_ZOOM-1.0)]
 Layout.motion_point(t,t.card_point(uid))
 var path=[raised.call(card)]
 for part in 2:
  hover_step(card,CardFace.HOVER_SECONDS/2.0);path.append(raised.call(card))
 t.check(path[0].all(func(p):return is_zero_approx(p)) and path[1].all(func(p):return p>0.8 and p<1.0) and path[2].all(func(p):return is_equal_approx(p,1.0)),"CARD ZOOM hover_zoom: the lift, the turn and the zoom start fast and slow to a stop, each past 0.8 of its way at half of HOVER_SECONDS: "+str(path))
 var faces=order.map(func(id):return ui.card_buttons[String(id)])
 var jumps=[]
 for index in range(4,7):
  var was=faces.map(func(face):return [face.position,face.rotation,face.scale])
  Layout.motion_point(t,t.card_point(String(order[index])))
  if faces.map(func(face):return [face.position,face.rotation,face.scale])!=was or not faces[index]._zoomed: jumps.append(index)
  for face in faces: hover_step(face,CardFace.HOVER_SECONDS/3.0)
 var midway=raised.call(faces[5])
 for face in faces: hover_step(face,CardFace.HOVER_SECONDS)
 var ends=faces.map(func(face):return face._zoomed and is_equal_approx(face.scale.x,CardFace.HOVER_ZOOM) if face==faces[6] else face.position==face.home and is_equal_approx(face.scale.x,1.0) and is_equal_approx(face.rotation,face.resting_angle))
 t.check(jumps.is_empty() and midway[0]>0.0 and midway[0]<1.0 and not ends.has(false),"CARD ZOOM hover_zoom: a quick sweep takes every card on from where it is, and only the last one stays raised: "+str([jumps,midway,ends]))
 await t.move_mouse(Vector2(1100,90))
 await t.create_timer(0.2).timeout;await t.frames()
 await t.move_mouse(t.card_point(uid))
 await t.create_timer(0.2).timeout;await t.frames()
 var top=true
 for key in ui.card_buttons:
  if ui.card_buttons[key]!=card: top=top and card.z_index>ui.card_buttons[key].z_index
 var screen=Rect2(Vector2.ZERO,Vector2(t.root.size)).grow(0.5)
 var transform=card.get_global_transform_with_canvas()
 var whole=true
 for corner in [Vector2.ZERO,Vector2(card.size.x,0),card.size,Vector2(0,card.size.y)]: whole=whole and screen.has_point(transform*corner)
 t.check(is_equal_approx(card.scale.x,1.35) and is_zero_approx(card.rotation),"CARD ZOOM hovered card scales to 1.35 at angle 0: "+str([card.scale,card.rotation]))
 t.check(top and whole,"CARD ZOOM hovered card is topmost and fully on screen: "+str([card.z_index,transform]))
 t.check(ui.card_buttons[String(order[2])].position==left and ui.card_buttons[String(order[4])].position==right and ui.game.export_snapshot()==before,"CARD ZOOM neighbours keep their slots and the snapshot is unchanged")
 await t.move_mouse(Vector2(1100,90))
 await t.create_timer(0.2).timeout;await t.frames()
 t.check(is_equal_approx(card.scale.x,1.0) and card.position.distance_to(card.home)<0.5 and is_equal_approx(card.rotation,card.resting_angle),"CARD ZOOM leaving restores scale, slot and resting angle")
 var point=t.card_point(uid)
 await Touch.finger(t,point,true)
 await t.create_timer(0.2).timeout;await t.frames()
 var touched=card.scale.x
 await t.create_timer(0.3).timeout;await t.frames()
 var details=is_instance_valid(ui.term_popup)
 await Touch.finger(t,point,false)
 await t.move_mouse(Vector2(1100,90))
 t.check(touched>1.2 and details and ui.game.export_snapshot()==before,"CARD ZOOM a finger hold zooms the same way, shows details after 0.4 s and submits nothing: "+str([touched,details]))
 await t.create_timer(0.2).timeout;await t.frames()
 await start(t,uid)
 t.check(is_equal_approx(card.scale.x,1.0) and not ui.card_interaction.drag.is_empty(),"CARD ZOOM drag start cancels the zoom and hands over to card_interaction: "+str(card.scale))
 var hand_point=t.card_point(uid)+Vector2(160,0)
 await t.move_mouse(hand_point,true);await t.mouse_button(hand_point,MOUSE_BUTTON_LEFT,false)
 await t.create_timer(0.3).timeout;await t.frames()
 t.check(ui.game.export_snapshot()==before,"CARD ZOOM canceled drag after zoom changes nothing")
 ui.display_settings.reduced_card_motion=true
 await t.move_mouse(t.card_point(uid))
 var reduced_in=[card.scale.x,card.rotation,card.position.distance_to(card.home)]
 await t.move_mouse(Vector2(1100,90))
 var reduced_out=[card.scale.x,card.rotation-card.resting_angle,card.position.distance_to(card.home)]
 ui.display_settings.reduced_card_motion=false
 t.check(is_equal_approx(reduced_in[0],1.35) and is_zero_approx(reduced_in[1]) and reduced_in[2]>1 and is_equal_approx(reduced_out[0],1.0) and is_zero_approx(reduced_out[1]) and reduced_out[2]<0.5,"CARD ZOOM reduced card motion zooms and restores within the same frame: "+str([reduced_in,reduced_out]))
