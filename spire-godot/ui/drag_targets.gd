extends RefCounted
const Palette=preload("res://ui/visual_theme.gd")
const Queries=preload("res://ui/target_queries.gd")

# Presentation only: every target is an existing display fact of this view/version.
static func choices(ui, data: Dictionary) -> Array:
 return offers(ui,data).filter(func(c):return c.valid)

static func offers(ui, data: Dictionary) -> Array:
 return Queries.drag_facts(ui.view,data,ui.view.version)

static func targeted(c: Dictionary) -> bool:
 return c.payload.get("target","")!="" and c.payload.kind in ["item_use","release","attack"]

# 拖放意图装配（N2；批 R4）：把行／显示事实落成稳定 ID 形状的拖放数据——组名＋族键＋版本，
# 不含提交身份 id、不含候选行（原 siblings 的字段面）。落点族由 Queries.family_facts 按同一声明键面取回。
static func source(ui, button: Button, c: Dictionary) -> void:
 button.drag_payload=intent(c,ui.view.version)
 button.drag_label=c.label

static func intent(c: Dictionary, version: int) -> Dictionary:
 var data={"group":String(c.get("group","action")),"version":version}
 for key in Queries.FAMILY_FIELDS:
  if c.payload.has(key): data[key]=c.payload[key]
 return data

static func clear(ui, refresh_quick: bool=true) -> void:
 if is_instance_valid(ui.card_interaction): ui.card_interaction.clear()
 for entry in ui.drag_hints:
  if is_instance_valid(entry): entry.hide();entry.queue_free()
 ui.drag_hints.clear()
 for entry in ui.drag_hidden:
  if is_instance_valid(entry): entry.show()
 ui.drag_hidden.clear()
 for actor in ui.actor_targets.values()+ui.body_buttons.values()+[ui.find_child("SidebarGuardBindTarget",true,false),ui.find_child("OverlayGuardBindTarget",true,false)]:
  if is_instance_valid(actor) and actor.has_meta("idle_normal"):
   actor.add_theme_stylebox_override("normal",actor.get_meta("idle_normal"))
   actor.add_theme_stylebox_override("hover",actor.get_meta("idle_hover"))
   actor.add_theme_stylebox_override("disabled",actor.get_meta("idle_disabled"))
   actor.modulate=actor.get_meta("idle_modulate",Color.WHITE)
   if actor.has_meta("target_selectable"): actor.remove_meta("target_selectable")
   actor.remove_meta("idle_disabled")
   actor.remove_meta("idle_modulate")
   actor.remove_meta("idle_normal");actor.remove_meta("idle_hover")
 ui.active_drag={}
 if refresh_quick:
  preload("res://ui/quick_release_bar.gd").refresh(ui,preload("res://ui/quick_release_bar.gd").selected_data(ui))

static func begin(ui, data: Dictionary) -> void:
 clear(ui);ui._clear_drop_targets();ui._hide_term()
 ui.active_drag=data.duplicate(true)
 # The drag's facts are read once here and handed to every decision below.
 var offered=offers(ui,data)
 var available=offered.filter(func(c):return c.valid)
 focus_bodies(ui,data)
 # The hero highlight shows where the dragged thing acts, not where it lands: it is lit before
 # any receiver is placed, whether or not a receiver takes the drop or the cost is met.
 if acts_on_hero(ui,data,offered): highlight(ui,ui.actor_targets.hero)
 # Only a drag with a row aimed at an enemy draws the aim arc (the usable rows, or every row when
 # all are blocked): a body, self-target or untargeted card shows no landing while dragged.
 var aims=(available if not available.is_empty() else offered).any(func(c):return enemy_row(c))
 if available.is_empty():
  # A body card whose rows are all blocked still opens the body menu on release (it shows why).
  if data.has("card_uid"):
   if offered.any(func(c):return body_row(ui,c)): play_area(ui,"BodyCardPlayArea",data,func(incoming):ui._activate_card(String(incoming.card_uid)))
   ui._card_interaction().begin_drag(data,aims)
  return
 # Menus remain intact and return after cancel; only their visible layer is hidden.
 if is_instance_valid(ui.drawer_layer) and ui.drawer_layer.visible:
  ui.drag_hidden.append(ui.drawer_layer);ui.drawer_layer.hide()
 var actors={};var hands={}
 for c in available:
  var p=c.payload
  if p.get("target","")=="prison_door":
   var panel=hint(ui,"prison_door","牢门","开锁",Rect2(960,180,160,60))
   receiver(ui,panel,"DoorDragTarget",c,data)
  elif p.has("hand_uid") and p.get("self_target",false):
   hands[p.hand_uid]=c
  elif p.has("enemy") or p.get("mode","")=="enemy":
   var actor_id=p.get("enemy",p.get("target",""))
   if ui.actor_targets.has(actor_id): actors[actor_id]=c
  elif p.get("target","")=="guard_bind": actors.guard_bind=c
  elif p.get("self_target",false) or data.has("self_action_key") or (p.kind=="card" and ui._card_is_free(p.uid,p.get("free",false))): actors.hero=c
 for id in actors:
  if id=="hero": continue
  if not ui.actor_targets.has(id): continue
  var actor=ui.actor_targets[id];var c=actors[id]
  highlight(ui,actor)
  var title="捕缚" if id=="guard_bind" else ""
  for enemy in ui.view.enemies:
   if enemy.id==id: title=enemy.name
  var detail=c.get("brief","")
  if not c.has("brief"): detail=ui.detail_of(c)
  if id=="guard_bind" and c.payload.has("preview"): detail=ui.game.number(c.payload.preview.damage)+"点伤害"
  if id=="guard_bind":
   var sidebar=ui.find_child("SidebarGuardBindTarget",true,false)
   if sidebar!=null:
    highlight(ui,sidebar)
    var rect=ui.layout.get_global_transform().affine_inverse()*sidebar.get_global_rect()
    hint(ui,"guard_bind_sidebar",title,detail,Rect2(rect.position.x,rect.end.y+4,rect.size.x,52))
  var bounds=ui.layout.get_global_transform().affine_inverse()*actor.get_global_rect()
  hint(ui,id,title,detail,Rect2(bounds.position.x,bounds.end.y+6,maxf(150,minf(230,bounds.size.x)),52))
 for uid in hands:
  if not ui.card_buttons.has(uid): continue
  var button=ui.card_buttons[uid];var c=hands[uid]
  var bounds=ui.layout.get_global_transform().affine_inverse()*button.get_global_rect()
  var panel=hint(ui,"hand_"+uid,button.display_name,"消耗这张牌",Rect2(bounds.position.x,530,142,60))
  receiver(ui,panel,"HandDragTarget_"+uid,c,data)
 if data.has("card_uid"):
  var untargeted=actors.has("hero") and available.all(func(c):return c.payload.get("enemy","")=="" and (c.payload.get("self_target",false) or c.payload.get("target","")==""))
  if untargeted:
   # The battlefield is the native receiver; the hand, sidebar and header stay cancel space.
   var zone=Control.new();zone.name="SelfCardPlayArea";zone.z_index=220
   zone.mouse_filter=Control.MOUSE_FILTER_IGNORE;zone.set_meta("target_id","cast")
   ui._place(zone,Rect2(384,74,1200,546));ui.drag_hints.append(zone)
   receiver(ui,zone,"CardCastZone",actors.hero,data)
  # A card with a body-class target (part, equipment or the capture bar) never picks a part
  # while dragged: a release on blank battlefield is a click on it (ui/main.gd::_activate_card),
  # which opens the body menu or resolves a landing the rule fixes.
  elif available.any(func(c):return body_row(ui,c)):
   play_area(ui,"BodyCardPlayArea",data,func(incoming):ui._activate_card(String(incoming.card_uid)))
  ui._card_interaction().begin_drag(data,aims)
 # The hook button's drag: a release on the page body is a click on it (ui/main.gd::_open_player_pick).
 elif String(data.get("group",""))=="hook":
  play_area(ui,"HookPlayArea",data,func(incoming):ui._open_player_pick(incoming))

# Blank-battlefield receiver of a drag that picks no target while dragged (a body card, the hook
# button): the stage rectangle, placed under every receiver this drag declared (door, hand,
# capture rows), the actors and the action panel's release tiles (z PLAY_AREA_Z below
# ui/main.gd::ACTION_PANEL_Z, first in tree order), which keep their own drops; the hand, portrait
# column and header stay cancel space.
const PLAY_AREA_Z=100
static func play_area(ui, name: String, data: Dictionary, on_receive: Callable) -> void:
 var zone=Control.new();zone.name=name;zone.z_index=PLAY_AREA_Z
 zone.mouse_filter=Control.MOUSE_FILTER_IGNORE;zone.set_meta("target_id","play")
 ui._place(zone,Rect2(384,74,1200,546))
 # Input follows tree order as well as z: the zone is the first child, under every stage receiver.
 zone.get_parent().move_child(zone,0)
 ui.drag_hints.append(zone)
 receiver(ui,zone,name.trim_suffix("PlayArea")+"Drop",{},data,on_receive)

# The battlefield receivers begin() declares for a drag that picks no target while dragged.
const STAGE_AREAS=["BodyCardPlayArea","SelfCardPlayArea","HookPlayArea"]

# This drag's battlefield receiver (BodyCardDrop, CardCastZone or HookDrop) when it accepts
# `data`, else null. An actor receiver with no row of its own for the drag (the hero for the hook
# button, an enemy for a drag with no row on it) hands the release to it, so a release over that
# actor is a release on blank battlefield through the same callback.
static func stage_receiver(ui, data: Dictionary) -> Control:
 for zone in ui.drag_hints:
  if not is_instance_valid(zone) or not String(zone.name) in STAGE_AREAS or zone.get_child_count()==0: continue
  var target=zone.get_child(0)
  if target.accept_card.is_valid() and target.accept_card.call(data): return target
 return null

# Releases `data` through this drag's battlefield receiver; false when the drag declared none.
static func release_on_stage(ui, data: Dictionary) -> bool:
 var stage=stage_receiver(ui,data)
 if stage==null: return false
 stage.receive_card.call(data)
 return true

# Whether the dragged thing acts on the player (a ruling: the hero lights to show the scope of
# effect, independent of where the drag lands): a posture, the hook button, a fireball with a
# self-release row (TargetQueries.release_offers_from), or a card with a
# body-class row or a row on no enemy and no hand card (self-target, draw, energy, power). Reads
# every offered row (`offered`, the drag's facts read once by begin), valid or not, so an
# unaffordable or blocked card lights it too.
static func acts_on_hero(ui, data: Dictionary, offered: Array) -> bool:
 if not is_instance_valid(ui.actor_targets.get("hero")): return false
 if data.has("self_action_key") or String(data.get("group",""))=="hook": return true
 # A fireball acts on the player through its self-release rows, usable or not.
 if data.has("action_type"): return not Queries.release_offers_from(offered,Queries.restraint_ids(ui.view),Queries.link_ids(ui.view)).is_empty()
 if not data.has("card_uid"): return false
 return offered.any(func(c):return body_row(ui,c) or (not enemy_row(c) and String(c.payload.get("hand_uid",""))=="" and (c.payload.get("self_target",false) or c.payload.get("target","")=="")))

# A row aimed at an enemy.
static func enemy_row(c: Dictionary) -> bool:
 return String(c.payload.get("enemy",""))!="" or c.payload.get("mode","")=="enemy"

# A body-class row: its target is a part, equipment or the capture bar.
static func body_row(ui, c: Dictionary) -> bool:
 return c.payload.get("target","")=="guard_bind" or _region_of(ui,c)!=""

# Region of a card whose every target lies on the body: keyboard_input.gd::body_card reads it.
static func overlay_region(ui, available: Array) -> String:
 var first=""
 for c in available:
  if c.payload.get("target","")=="guard_bind": continue
  var region=_region_of(ui,c)
  if region=="": return ""
  if first=="": first=region
 return first

static func _region_of(ui, c: Dictionary) -> String:
 var target=String(c.payload.get("target",""));var slot=String(c.payload.get("slot",""))
 for region in ui.view.body_regions:
  if target!="" and region.targets.has(target): return region.id
  if slot!="" and region.members.any(func(body):return slot in body.slots): return region.id
 return ""

static func focus_bodies(ui, data: Dictionary) -> void:
 preload("res://ui/quick_release_bar.gd").refresh(ui,data)
 var available=choices(ui,data)
 # Several bodies can share one control (the closed overlay maps every region and part to the
 # portrait column "+"): a shared control is usable when any of its bodies is.
 var usable_of={}
 for body in ui.view.body_groups+ui.view.body_regions:
  if not ui.body_buttons.has(body.id): continue
  var usable=available.any(func(c):return c.payload.get("slot","") in body.slots or body.targets.has(c.payload.get("target","")))
  var control=ui.body_buttons[body.id]
  usable_of[control]=usable_of.get(control,false) or usable
 for control in usable_of: focus(ui,control,usable_of[control])

static func focus(ui, control: Control, selectable: bool) -> void:
 highlight(ui,control)
 control.set_meta("target_selectable",selectable)
 control.modulate=control.get_meta("idle_modulate") if selectable else Palette.color(&"drag.blocked_tint")
 var style=ui._style(Palette.color(&"drag.target_bg"),Palette.color(&"accent.focus"),8) if selectable else ui._style(Palette.color(&"drag.blocked_bg"),Palette.color(&"text.muted").darkened(0.55),8)
 preserve_margins(style,control.get_meta("idle_normal"))
 for key in ["normal","hover","disabled"]: control.add_theme_stylebox_override(key,style)

static func highlight(ui, control: Control) -> void:
 if control.has_meta("idle_normal"): return
 control.set_meta("idle_normal",control.get_theme_stylebox("normal"));control.set_meta("idle_hover",control.get_theme_stylebox("hover"))
 control.set_meta("idle_modulate",control.modulate)
 control.set_meta("idle_disabled",control.get_theme_stylebox("disabled"))
 var style=ui._style(Palette.color(&"drag.highlight"),Palette.color(&"accent.focus"),12)
 preserve_margins(style,control.get_meta("idle_normal"))
 control.add_theme_stylebox_override("normal",style);control.add_theme_stylebox_override("hover",style)

static func preserve_margins(style: StyleBox, original: StyleBox) -> void:
 for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: style.set_content_margin(side,original.get_margin(side))

# Drop receiver over `panel`: submits row `c` through the router, or calls `on_receive` instead
# when given (a release that equals a click: no row is chosen while dragging).
static func receiver(ui, panel: Control, name: String, c: Dictionary, data: Dictionary, on_receive: Callable=Callable()) -> void:
 var target=ui.DropTarget.new();target.accepted_kind="any";target.name=name
 panel.add_child(target)
 target.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for key in ["normal","hover","pressed","focus"]: target.add_theme_stylebox_override(key,StyleBoxEmpty.new())
 target.accept_card=func(incoming):return incoming==data and ui.view.version==data.version
 if on_receive.is_valid(): target.receive_card=func(incoming):on_receive.call_deferred(incoming)
 else: target.receive_card=func(incoming):ui.command_router.emit_deferred(String(c.payload.get("kind","")),c,int(incoming.version))

static func hint(ui, id: String, title: String, detail: String, rect: Rect2) -> PanelContainer:
 var panel=PanelContainer.new();panel.name="DragTargetHint_"+id;panel.z_index=220
 panel.set_meta("target_id",id)
 var style=ui._style(Palette.color(&"drag.hint_bg"),Palette.color(&"accent.focus").darkened(0.25),8);style.shadow_size=3
 panel.add_theme_stylebox_override("panel",style)
 ui._place(panel,Rect2(rect.position,Vector2(rect.size.x,0)))
 var column=VBoxContainer.new();column.add_theme_constant_override("separation",3);panel.add_child(column)
 column.add_child(ui._label(title,14,Palette.color(&"accent.focus")))
 if detail!="": column.add_child(ui._label(detail,12,Palette.color(&"text.body")))
 ui._ignore_mouse(panel);ui.drag_hints.append(panel)
 panel.minimum_size_changed.connect(func(): fit_hint.call_deferred(panel,rect))
 fit_hint.call_deferred(panel,rect)
 return panel

static func fit_hint(panel: PanelContainer, rect: Rect2) -> void:
 if not is_instance_valid(panel) or panel.is_queued_for_deletion(): return
 # Wrapped labels can first report a tall minimum before receiving their width.
 # Containers grow automatically, but must be resized to shrink after wrapping.
 panel.size=Vector2(rect.size.x,panel.get_combined_minimum_size().y)
 panel.position=Vector2(clampf(rect.position.x,20,maxf(20,1580-panel.size.x)),clampf(rect.position.y,74,maxf(74,886-panel.size.y)))
