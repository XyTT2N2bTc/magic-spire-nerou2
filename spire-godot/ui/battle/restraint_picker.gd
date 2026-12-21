extends Control
# Restraint picker (docs/spec/release-interface.md「脱缚选择界面」): the body overlay's derived
# mode `restraint` for a source that aims at restraints. Presenter only: the frames (one per
# restraint on the body, one per end for a link, each with its row from release_offers or none;
# `target` is the physical id, `link` the link id or ""), the refusal reader, the
# card builder, the choose / dismiss callbacks and the touch-hold probe come from ui/main.gd::_body_overlay_sync, the only
# writer of this node. It never reads target queries, the router, core or data, and never submits
# by itself: a selectable frame calls `choose` with its row; gray frames only show their reason.
#
# Reuse and invalidation (docs/spec/response-pipeline.md, section body_details): the layout key
# (source, locale, hit, coarse, region page, frame set with kinds, reasons, costs and labels) rebuilds
# every node and reads the refusals once; a frame whose value key [durability, maximum] changed
# only redraws its stroke; the picker is freed whole on close and keeps nothing across openings.

const Palette=preload("res://ui/visual_theme.gd")
const Layout=preload("res://ui/battle/callout_layout.gd")
const Stroke=preload("res://ui/battle/durability_stroke.gd")
const DetailHint=preload("res://ui/battle/detail_hint.gd")
const EquipmentPortrait=preload("res://ui/equipment_portrait.gd")

# Longest stay after a submit (the chosen stroke runs back to its new value, then the picker goes).
const LEAVE_SECONDS=0.24
# Ring and leader opacity over accent.primary (named constants, no colour literals); raised over
# the deeper filter.dim so the rings read clearly while the hue still follows the palette.
const RING_ALPHA=0.55
const LEADER_ALPHA=0.60
const RING_ALPHA_FOCUS=0.95
# Frame names use the body font (battle_metrics.gd::tokens font_body at the minimum font size).
const FONT_BODY=16

var focus_id=""
# The frame chosen by the last selectable press (read by leave for the stroke that runs back);
# "" until then.
var chosen=""
var _leaving: Tween=null
var hover_id=""
var page=""
var _key: Array=[]
var _frames: Dictionary={}
var _layout: Dictionary={}
var _data: Dictionary={}
var _refusals: Dictionary={}
var _values: Dictionary={}
var _line=2.0

func configure(ui, data: Dictionary) -> void:
 _data=data
 position=Vector2.ZERO;size=Layout.CANVAS
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 var key=data.key+[page]
 if key!=_key or get_child_count()==0:
  _key=key
  _refusals=data.refusals_fn.call()
  _build(ui)
 else:
  _update_values()
 if focus_id=="" or not _frames.has(focus_id): _set_focus(String(data.get("focus","")),false)

# Layout key part owned by the picker: what each frame shows apart from its durability.
static func presentation_key(frames: Array) -> Array:
 var out=[]
 for f in frames:
  var row: Dictionary=f.row
  out.append([f.id,f.part,f.region,f.name,row.is_empty(),bool(row.get("valid",false)),String(row.get("reason","")),row.get("cost",0),String(row.get("label",""))])
 return out

# Focus order: left column top-down, then right column top-down.
func focus_order() -> Array:
 return _layout.get("order",[]).duplicate()

func frame_kind(id: String) -> String:
 var row: Dictionary=_frame(id).get("row",{})
 if row.is_empty(): return "refused"
 return "open" if bool(row.valid) else "blocked"

func cycle(direction: int) -> void:
 var order=focus_order()
 if order.is_empty(): return
 var index=order.find(focus_id)
 index=posmod(index+direction,order.size()) if index>=0 else (0 if direction>0 else order.size()-1)
 _set_focus(order[index],true)

# Space / Enter: a selectable focused frame chooses; a gray one only shows its reason.
func confirm() -> void:
 if not _frames.has(focus_id): return
 _press(focus_id)

func _frame(id: String) -> Dictionary:
 for f in _data.get("frames",[]):
  if f.id==id: return f
 return {}

func _build(ui) -> void:
 for child in get_children():
  remove_child(child);child.queue_free()
 _frames.clear();_values.clear()
 # Gaps follow ui/battle/battle_metrics.gd::tokens (x1.5 under the coarse grain).
 var coarse=bool(ui.battle_regions.get("coarse",false))
 var tokens={"hit":float(ui.battle_regions.get("hit",56)),"gap_l":float(roundi(16*(1.5 if coarse else 1.0))),"gap_m":float(roundi(8*(1.5 if coarse else 1.0))),"coarse":coarse}
 _line=3.0 if tokens.coarse else 2.0
 var portrait=EquipmentPortrait.new();portrait.name="RestraintPortrait"
 portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(portrait)
 portrait.configure(ui.view,EquipmentPortrait.uses_fixed_portrait(ui.view,ui.display_settings.fixed_hero_portrait))
 var aspect=float(portrait.texture.get_width())/float(portrait.texture.get_height()) if portrait.texture!=null else 0.5
 var rect=Layout.portrait_rect(Layout.CANVAS,tokens,aspect)
 portrait.position=rect.position;portrait.size=rect.size
 var anchors=portrait.anchor_points()
 var items=[]
 for f in _data.frames:
  var anchor: Vector2=rect.get_center()
  if anchors.has(f.part): anchor=rect.position+anchors[f.part]
  items.append({"id":f.id,"part":f.part,"region":f.region,"anchor":anchor,"selectable":frame_kind(f.id)=="open","link":String(f.get("link",""))})
 var card_rect=Layout.card_rect(tokens,_data.card_size)
 _layout=Layout.layout(items,rect,card_rect,tokens,page)
 page=String(_layout.page)
 var rings=Control.new();rings.name="RestraintRings";rings.mouse_filter=Control.MOUSE_FILTER_IGNORE
 rings.size=Layout.CANVAS;add_child(rings)
 rings.draw.connect(func():_draw_rings(rings,tokens))
 var card=_data.card_fn.call(self,card_rect)
 var card_button=Button.new();card_button.name="RestraintPickCard";card_button.flat=true
 card_button.position=card_rect.position;card_button.size=card_rect.size
 card_button.add_theme_stylebox_override("normal",StyleBoxEmpty.new());card_button.add_theme_stylebox_override("hover",StyleBoxEmpty.new())
 card_button.add_theme_stylebox_override("pressed",StyleBoxEmpty.new());card_button.add_theme_stylebox_override("focus",StyleBoxEmpty.new())
 card_button.pressed.connect(func():_data.dismiss.call())
 _exit_on_right(card_button)
 add_child(card_button)
 if card is Control: card.mouse_filter=Control.MOUSE_FILTER_IGNORE
 if _layout.pages.size()>1:
  var tabs=HBoxContainer.new();tabs.name="RestraintRegions";tabs.position=Vector2(card_rect.position.x,card_rect.end.y+tokens.gap_m)
  add_child(tabs)
  for region in _layout.pages:
   var tab=ui._button(String(_data.region_names.get(region,region)),func():page=String(region);_key=[];configure(ui,_data),Palette.color(&"accent.focus" if region==page else &"text.muted"))
   tab.name="RestraintRegion_"+String(region);_exit_on_right(tab);tabs.add_child(tab)
 for id in _layout.frames:
  var f=_frame(id)
  var kind=frame_kind(id)
  var button=Button.new();button.name="RestraintFrame_"+id;button.flat=true
  for style in ["normal","hover","pressed","focus","disabled"]: button.add_theme_stylebox_override(style,StyleBoxEmpty.new())
  button.focus_mode=Control.FOCUS_ALL
  button.set_meta("frame_kind",kind);button.set_meta("body_id",String(f.part));button.set_meta("target",String(f.get("target",id)))
  var r: Rect2=_layout.frames[id]
  button.position=r.position;button.size=r.size
  var stroke=Stroke.new();stroke.name="DurabilityStroke";stroke.mouse_filter=Control.MOUSE_FILTER_IGNORE
  stroke.size=r.size;stroke.line_width=_line;stroke.blocked=kind!="open"
  stroke.ratio=Stroke.ratio_of(float(f.durability),float(f.maximum))
  button.add_child(stroke)
  var label=ui._label(String(f.name),FONT_BODY,Palette.color(&"text.body" if kind=="open" else &"text.muted"))
  label.name="RestraintFrameName";label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;label.max_lines_visible=2
  label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;label.clip_text=true
  label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
  label.mouse_filter=Control.MOUSE_FILTER_IGNORE;label.position=Vector2(_line*2,_line);label.size=r.size-Vector2(_line*4,_line*2)
  button.add_child(label)
  var frame_id=String(id)
  DetailHint.attach(button,func():return _entry(frame_id),&"target")
  button.mouse_entered.connect(func():hover_id=frame_id;rings.queue_redraw())
  button.mouse_exited.connect(func():
   if hover_id==frame_id: hover_id="";rings.queue_redraw())
  button.pressed.connect(func():_press(frame_id))
  _exit_on_right(button)
  add_child(button)
  _frames[id]=button;_values[id]=[f.durability,f.maximum]
 _apply_focus()

# The one right-click exit of the picker's buttons (frames, the played card, region tabs): a
# button takes the right release itself, so each one forwards it to `dismiss`, the same exit as a
# right click on the dim layer. A touch hold arrives as a right press/release pair for details;
# only a real right click exits.
func _exit_on_right(button: Control) -> void:
 button.gui_input.connect(func(event):
  if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_RIGHT and not event.pressed and not bool(_data.get("touch_hold",func():return false).call()): _data.dismiss.call())

func _update_values() -> void:
 for f in _data.frames:
  if not _frames.has(f.id): continue
  var value=[f.durability,f.maximum]
  if _values.get(f.id)==value: continue
  _values[f.id]=value
  var stroke=_frames[f.id].get_node("DurabilityStroke")
  stroke.ratio=Stroke.ratio_of(float(f.durability),float(f.maximum));stroke.queue_redraw()

func _entry(id: String) -> Dictionary:
 var f=_frame(id)
 var row: Dictionary=f.get("row",{})
 var detail=""
 if row.is_empty():
  # A link end is its own frame: its reason is the refusal for that end's slot (target_refusals
  # ends=true, keyed by the core spelling handed in as end_key), the plain id entry when the whole
  # link has no row.
  var target=String(f.get("target",id))
  var hit: Dictionary=_refusals.get(target,{})
  if String(f.get("link",""))!="":
   for slot in f.get("slots",[]):
    hit=_refusals.get(_data.end_key.call(target,String(slot)),hit)
  detail=String(hit.get("reason",""))
 elif bool(row.valid):
  detail=String(row.label)+" · "+str(row.cost)+"能量"
  # A release row's numeric before/after replaces the default formula text.
  var headline=String(row.get("release_preview",{}).get("headline",""))
  if headline!="": detail+="
"+headline
 else: detail=String(row.reason)
 return {"label":String(f.get("name","")),"detail":detail}

func _press(id: String) -> void:
 if _leaving!=null: return
 if frame_kind(id)=="open":
  chosen=id
  _data.choose.call(_frame(id).row)
  return
 _set_focus(id,true)
 DetailHint.open(_frames[id])

func _set_focus(id: String, grab: bool) -> void:
 focus_id=id if _frames.has(id) else ""
 var changed: Callable=_data.get("focus_changed",Callable())
 if changed.is_valid(): changed.call(focus_id)
 _apply_focus()
 if grab and _frames.has(focus_id):
  if _frames[focus_id].has_focus(): DetailHint.open(_frames[focus_id])
  else: _frames[focus_id].grab_focus()

func _apply_focus() -> void:
 for id in _frames:
  var stroke=_frames[id].get_node("DurabilityStroke")
  if stroke.focused!=(id==focus_id):
   stroke.focused=id==focus_id;stroke.queue_redraw()
 var rings=get_node_or_null("RestraintRings")
 if rings!=null: rings.queue_redraw()

# Rings and leaders: hollow concentric rings plus a centre dot (the only fill) in accent.primary at
# RING_ALPHA / LEADER_ALPHA, one ring per part however many frames lead to it; the hovered or
# focused frame's ring and leader at RING_ALPHA_FOCUS; gray frames' lines also multiplied by
# drag.blocked_tint. A link's two end frames are joined by its connector at LEADER_ALPHA.
func _draw_rings(layer: Control, tokens: Dictionary) -> void:
 var base=Palette.color(&"accent.primary")
 var tint=Palette.color(&"drag.blocked_tint")
 var hit=float(tokens.hit)
 var lit={}
 for id in [focus_id,hover_id]:
  if _layout.get("frames",{}).has(id): lit[String(_frame(id).part)]=true
 for id in _layout.get("leaders",{}):
  var focus=id==focus_id or id==hover_id
  var color=Color(base.r,base.g,base.b,RING_ALPHA_FOCUS if focus else LEADER_ALPHA)
  if frame_kind(id)!="open": color*=tint
  layer.draw_polyline(PackedVector2Array(_layout.leaders[id]),color,_line)
 for link in _layout.get("links",{}):
  layer.draw_polyline(PackedVector2Array(_layout.links[link]),Color(base.r,base.g,base.b,LEADER_ALPHA),_line)
 for part in _layout.get("rings",{}):
  var center: Vector2=_layout.rings[part]
  var color=Color(base.r,base.g,base.b,RING_ALPHA_FOCUS if lit.has(part) else RING_ALPHA)
  var selectable=_layout.frames.keys().any(func(id):return String(_frame(id).part)==part and frame_kind(id)=="open")
  if not selectable: color*=tint
  layer.draw_arc(center,Layout.RING_OUTER*hit,0.0,TAU,48,color,_line)
  layer.draw_arc(center,Layout.RING_INNER*hit,0.0,TAU,32,color,_line)
  layer.draw_circle(center,_line,color)

# Leaving after a submit (ui/main.gd::_restraint_choose renamed this node and moved it out of the
# battle layout): no frame takes input, the chosen stroke tweens from its old ratio to `value`
# ([durability, maximum]) within LEAVE_SECONDS, then the node frees itself. Any key or button press
# meanwhile jumps to the end (input is never locked; the press is not consumed).
func leave(value: Array) -> void:
 for id in _frames: _frames[id].mouse_filter=Control.MOUSE_FILTER_IGNORE;_frames[id].focus_mode=Control.FOCUS_NONE
 var target=Stroke.ratio_of(float(value[0]),float(value[1]))
 var stroke=_frames[chosen].get_node("DurabilityStroke") if _frames.has(chosen) else null
 _leaving=create_tween()
 # The frame may be freed before the leave ends (the picker rebuilt or reset): the step holds the
 # stroke's instance id, not the node (a freed captured node errors on every call), and skips it.
 var stroke_id=stroke.get_instance_id() if stroke!=null else 0
 var step=func(r):
  var live=instance_from_id(stroke_id)
  if live!=null: live.ratio=r;live.queue_redraw()
 if stroke!=null: _leaving.tween_method(step,stroke.ratio,maxf(target,0.0),LEAVE_SECONDS)
 else: _leaving.tween_interval(LEAVE_SECONDS)
 _leaving.tween_callback(queue_free)

func _input(event: InputEvent) -> void:
 if _leaving==null or not event.is_pressed() or event.is_echo(): return
 if event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch:
  _leaving.kill();queue_free()
