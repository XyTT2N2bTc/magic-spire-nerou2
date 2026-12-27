extends RefCounted
const Palette=preload("res://ui/visual_theme.gd")
const Queries=preload("res://ui/target_queries.gd")

# UI selection only. Targets, damage and availability always come from the current display facts.
const ORDER=["region_head","region_upper","region_intimate","region_lower"]
const SLOT_ACTIONS=["strike","kick","heavy","fireball"]
const ARROW_WIDTH=28.0
const MODES=Queries.RELEASE_MODES

# Finished words in `localization.keep`, ready to be written or joined with other pieces.
static func message(ui, key: String, fallback: String, params: Dictionary={}) -> String:
 return ui.localization.kept_text("ui.quick_release."+key,fallback,params)

static func selected_data(ui) -> Dictionary:
 return {"card_uid":ui.selected_card,"free":ui.card_faces.get(ui.selected_card,false),"version":ui.view.version} if ui.selected_card!="" else {}

static func first(offers: Array) -> Dictionary:
 return Queries.first_usable(offers)

static func body_at(ui, region_id: String) -> Dictionary:
 return _selection(ui,region_id,false).body

# Resolve once per interaction; faces and UI selection may change without a new View version.
static func _selection(ui, region_id: String, with_equipment: bool=true) -> Dictionary:
 var region=ui._body_at(region_id)
 var id=ui.quick_release_parts.get(region_id,"")
 var body: Dictionary={}
 var usable: Dictionary={}
 var scanned=false
 for member in region.members:
  if member.id==id:
   body=member;break
 if body.is_empty():
  usable=_usable_targets(ui);scanned=true
  var targets=_ordered_equipment(region,usable)
  if not targets.is_empty():
   for member in region.members:
    if member.targets.has(targets[0].id):
     body=member;break
  if body.is_empty():body=region.members[0] if not region.members.is_empty() else region
 var result={"region":region,"body":body,"equipment":{}}
 if not with_equipment:return result
 var target=ui.quick_release_targets.get(region_id,"")
 if body.targets.has(target):result.equipment=body.targets[target]
 else:
  if not scanned:usable=_usable_targets(ui)
  var entries=_ordered_equipment(body,usable)
  if not entries.is_empty():result.equipment=entries[0]
 return result

# The quick release standing: the current strain rows of every hand card on its shown face.
static func _usable_targets(ui) -> Dictionary:
 return release_standing(Queries.facts(ui.view,"card").filter(func(c):return c.valid and c.payload.get("mode","")=="strain" and c.payload.free==ui.card_faces.get(c.payload.uid,false)))

# Release standing (pure, reads no facts; rows already read are handed in): the valid rows merged
# per payload.target into {after}, the least release_preview.after (projected on every row by
# core/game_view.gd::build). A row without release_preview adds its target without an after and the
# order then counts the current durability (no preview leaves it above the durability). Only
# presence and the minimum are used, so the row order never changes the result.
static func release_standing(rows: Array) -> Dictionary:
 var standing={}
 for c in rows:
  if not bool(c.get("valid",false)): continue
  var target=String(c.payload.get("target",""))
  var merged: Dictionary=standing.get(target,{})
  if c.has("release_preview") and (not merged.has("after") or float(c.release_preview.after)<float(merged.after)): merged.after=float(c.release_preview.after)
  standing[target]=merged
 return standing

static func ordered_equipment(ui, body: Dictionary) -> Array:
 return _ordered_equipment(body,_usable_targets(ui))

# The one restraint order, shared by the quick release bar and the restraint picker
# (ui/main.gd::_restraint_frames). Five keys form a total order (ids are unique), so the result
# depends neither on the input order nor on sort stability: 1) 0 usable (in standing) and
# uncovered, 1 usable but covered, 2 unusable; 2) 0 when this release clears it (after == 0);
# 3) remaining ratio, after / maximum when usable, durability / maximum otherwise (maximum <= 0
# counts as 1), snapped to 1e-6; 4) sort_order; 5) id. The tightness tier is not a key.
static func _ordered_equipment(body: Dictionary, standing: Dictionary) -> Array:
 var entries=body.targets.values()
 var keys={}
 for e in entries:
  var usable=standing.has(e.id)
  var after=float(standing[e.id].get("after",e.durability)) if usable else float(e.durability)
  var maximum=float(e.maximum) if float(e.maximum)>0.0 else 1.0
  keys[e.id]=[(0 if e.get("covers",[]).is_empty() else 1) if usable else 2,0 if usable and after==0.0 else 1,snappedf(after/maximum,0.000001),e.sort_order]
 entries.sort_custom(func(a,b):
  var ka=keys[a.id];var kb=keys[b.id]
  for i in ka.size():
   if ka[i]!=kb[i]:return ka[i]<kb[i]
  return String(a.id)<String(b.id))
 return entries

static func equipment_at(ui, region_id: String) -> Dictionary:
 return _selection(ui,region_id).equipment

static func idle_candidate(ui, body: Dictionary, target: String) -> Dictionary:
 var offers=Queries.facts(ui.view,"card").filter(func(c):return c.payload.get("mode","") in MODES and c.payload.target==target and body.targets.has(target) and c.payload.free==ui.card_faces.get(c.payload.uid,false))
 return first(offers)

static func candidate(ui, region_id: String, data: Dictionary) -> Dictionary:
 var selection=_selection(ui,region_id)
 return _candidate_for(ui,selection.body,selection.equipment,data)

static func _candidate_for(ui, body: Dictionary, equipment: Dictionary, data: Dictionary) -> Dictionary:
 return Queries.release_candidate(ui.view,body,equipment.get("id",""),data,ui.view.version)

static func cycle(ui, region_id: String, direction: int) -> void:
 var region=ui._body_at(region_id)
 var entries=ordered_equipment(ui,region)
 if entries.is_empty():return
 var ids=entries.map(func(e):return e.id)
 var current=equipment_at(ui,region_id).get("id","")
 var index=ids.find(current)
 if index<0:index=0 if direction<0 else -1
 ui.quick_release_targets[region_id]=ids[posmod(index+direction,ids.size())]
 for body in region.members:
  if body.targets.has(ui.quick_release_targets[region_id]):
   ui.quick_release_parts[region_id]=body.id;break
 select(ui,region_id,true)

static func activate(ui, region_id: String) -> void:
 var details=ui.find_child("EquipmentDetails",true,false)
 var close=ui.quick_release_region==region_id and details!=null and details.is_visible_in_tree()
 select(ui,region_id,not close)

static func select(ui, region_id: String, inspect: bool=true) -> void:
 ui.keyboard_input.clear()
 var selection=_selection(ui,region_id)
 ui.quick_release_region=region_id;ui.quick_release_parts[region_id]=selection.body.id
 ui.selected_slot=selection.body.id;ui.selected_card="";ui.selected_candidate="";ui.show_body=inspect
 if inspect:
  ui.quick_release_inspected=selection.equipment.get("id","")
  ui.expanded_body_regions.erase(region_id);ui.expanded_body_regions.append(region_id)
 ui.render(ui.view)
 if inspect:reveal.call_deferred(ui)

static func reveal(ui) -> void:
 var card=ui.find_child("EquipmentCard_"+ui.quick_release_inspected,true,false)
 if card==null:return
 var scroll=card.get_parent()
 while scroll!=null and not scroll is ScrollContainer:scroll=scroll.get_parent()
 if scroll is ScrollContainer:scroll.ensure_control_visible(card)

static func refresh(ui, data: Dictionary={}) -> void:
 for id in ORDER:
  var button=ui.find_child("QuickRelease_"+id,true,false)
  if button!=null: update_tile(ui,button,id,data)

static func update_tile(ui, button: Button, region_id: String, data: Dictionary) -> void:
 var selection=_selection(ui,region_id)
 var body=selection.body
 var equipment=selection.equipment
 var c=_candidate_for(ui,body,equipment,data) if not data.is_empty() else idle_candidate(ui,body,equipment.get("id",""))
 var title=ui.localization.piece(selection.region.name)+" · "+ui.localization.piece(body.name)
 var detail=message(ui,"empty","自由") if equipment.is_empty() else ui.localization.piece(equipment.name)
 var status=""
 if not equipment.is_empty():
  status=message(ui,"durability","耐久 {current}/{maximum} · 紧度{tier}",{"current":ui.game.number(equipment.durability),"maximum":ui.game.number(equipment.maximum),"tier":equipment.tier})
  if equipment.get("no_tightness",false): status=ui.localization.piece("耐久 %s/%s · 无紧度" % [ui.game.number(equipment.durability),ui.game.number(equipment.maximum)])
  if equipment.locked: status+=" · "+ui.localization.piece("已上锁")
 var reason=""
 if not data.is_empty():
  if data.get("version",-1)!=ui.view.version: reason=ui.localization.piece("行动已失效，请重新选择。")
  elif c.is_empty(): reason=message(ui,"wrong_card","请选择适用于当前拘束具的卡牌")
  elif not c.valid: reason=ui.localization.piece(c.reason)
 elif not c.is_empty() and not c.valid: reason=ui.localization.piece(c.reason)
 ui.localization.write(button.get_node("Title"),&"text",title)
 ui.localization.write(button.get_node("Equipment"),&"text",detail)
 var durability=button.get_node("DurabilityBar")
 durability.visible=not equipment.is_empty()
 durability.value=equipment.get("ratio",0.0)
 button.get_node("Equipment").size.x=button.size.x-2*(ARROW_WIDTH+4)-(56 if durability.visible else 0)
 ui.localization.write(button.get_node("Status"),&"text",status)
 ui.localization.write(button.get_node("Reason"),&"text",reason)
 var tooltip=title+"\n"+detail+"\n"+status+"\n"+message(ui,"help","先选部位再点牌，或直接拖牌；右键切小部位，左右箭头切换拘束具。")
 if not c.is_empty(): tooltip+="\n"+ui.localization.piece(c.reason if not c.valid else ui.detail_of(c))
 ui.localization.write(button,&"tooltip_text",tooltip)
 button.modulate=Palette.color(&"quick_release.invalid_tint") if not data.is_empty() and (c.is_empty() or not c.valid) else Color.WHITE
 button.set_meta("body_id",body.id)
 button.set_meta("target_id",equipment.get("id",""))
 button.set_meta("target_selectable",not c.is_empty() and c.valid)
 button.add_theme_stylebox_override("normal",ui._style(Palette.color(&"quick_release.selected_bg") if ui.quick_release_region==region_id else Palette.color(&"quick_release.tile_bg"),Palette.color(&"accent.focus") if ui.quick_release_region==region_id else Palette.color(&"accent.primary").darkened(0.45),8))

# The release page of the action menu: one region tile per cell the menu hands in (ORDER order).
# Geometry comes from the menu; behaviour and key bindings are unchanged.
static func build(ui, container: Control, cells: Array) -> void:
 for i in range(ORDER.size()):
  var id=ORDER[i]
  var button=ui._button("",func():activate(ui,id),Palette.color(&"accent.focus"),true)
  button.name="QuickRelease_"+id;button.clip_contents=true
  var cell: Rect2=cells[i]
  var width=cell.size.x
  ui._place(button,cell,container)
  for row in [{"name":"Title","y":0,"size":12},{"name":"Equipment","y":15,"size":12},{"name":"Status","y":30,"size":10},{"name":"Reason","y":45,"size":10}]:
   var label=ui._label("",row.size,Palette.color(&"accent.focus") if row.name=="Title" else Palette.color(&"state.danger") if row.name=="Reason" else Palette.color(&"text.body"))
   label.name=row.name;label.autowrap_mode=TextServer.AUTOWRAP_OFF;label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
   ui._place(label,Rect2(ARROW_WIDTH+4,row.y,width-2*(ARROW_WIDTH+4),15),button)
  var durability=ui._bar(0,1,Palette.color(&"accent.focus"))
  durability.name="DurabilityBar";durability.step=0.000001;durability.mouse_filter=Control.MOUSE_FILTER_IGNORE
  ui._place(durability,Rect2(width-ARROW_WIDTH-4-48,19,48,8),button)
  button.gui_input.connect(func(event):
   if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_RIGHT and event.pressed:
    var region=ui._body_at(id);var current=body_at(ui,id).id
    var ids=region.members.map(func(body):return body.id)
    if not ids.is_empty(): ui.quick_release_parts[id]=ids[(ids.find(current)+1)%ids.size()]
    ui.quick_release_targets.erase(id)
    button.accept_event()
    if not ui.active_drag.is_empty():update_tile(ui,button,id,ui.active_drag)
    else:select(ui,id,true)
  )
  for step in [-1,1]:
   var arrow=ui._button("",func():cycle(ui,id,step),Palette.color(&"accent.primary"))
   arrow.name="QuickEquipmentPrevious_"+id if step<0 else "QuickEquipmentNext_"+id
   arrow.custom_minimum_size=Vector2.ZERO
   for state in ["normal","hover","pressed","focus","disabled"]:
    var style=arrow.get_theme_stylebox(state).duplicate()
    style.content_margin_top=0;style.content_margin_bottom=0;style.content_margin_left=0;style.content_margin_right=0
    arrow.add_theme_stylebox_override(state,style)
   arrow.draw.connect(func():
    var points=PackedVector2Array([Vector2(7,30),Vector2(21,12),Vector2(21,48)]) if step<0 else PackedVector2Array([Vector2(21,30),Vector2(7,12),Vector2(7,48)])
    arrow.draw_colored_polygon(points,Palette.color(&"text.muted").darkened(0.35) if arrow.disabled else Palette.color(&"accent.primary")))
   ui.localization.write(arrow,&"tooltip_text",message(ui,"previous","上一个拘束具（←）") if step<0 else message(ui,"next","下一个拘束具（→）"))
   arrow.disabled=ui._body_at(id).targets.size()<2
   ui._place(arrow,Rect2(0 if step<0 else width-ARROW_WIDTH,0,ARROW_WIDTH,cell.size.y),button)

  button.accepted_kind="any"
  button.hover_card=func(data):update_tile(ui,button,id,data)
  button.accept_card=func(data):return candidate(ui,id,data).get("valid",false)
  button.receive_card=func(data):
   var c=candidate(ui,id,data)
   if not c.is_empty() and c.valid: ui.command_router.emit_deferred(String(c.payload.get("kind","")),c,int(data.version))
  update_tile(ui,button,id,selected_data(ui))

# Page switch inside the open action menu (display state only).
static func toggle(ui) -> void:
 ui.quick_release_open=not ui.quick_release_open
 ui._hide_term();ui._clear_drop_targets()
 ui._remove_local_panel("AttackActions")
 ui._build_action_rail()
 ui.keyboard_input.refresh_hints.call_deferred()
