extends Control
# Restraint picker (docs/spec/release-interface.md「脱缚选择界面」): the body overlay's derived
# mode `restraint` for a source that aims at restraints. Presenter only: the frames (one per
# restraint on the body, one per end for a link, each with its row from release_offers or none;
# `target` is the physical id, `link` the link id or "", `grade` big|normal|small, `tier` the
# tightness tier, `host` the frame a covered piece stacks behind or ""), the refusal reader, the
# card builder, the choose / dismiss callbacks and the touch-hold probe come from
# ui/main.gd::_body_overlay_sync, the only writer of this node. It never reads target queries, the
# router, core or data, and never submits by itself: a selectable frame calls `choose` with its
# row; gray frames only show their reason.
#
# Frames sit in the slots of ui/battle/callout_layout.gd::layout (slot = click area, never shrunk
# by the grade or the coarse grain), laid out clear of `avoid` (canvas rects of the mixed targets
# raised in place for this choice, handed in by the same sync; [] when none); each draws a rounded frame of its grade inside the slot. A
# frame with a stack (a folded part's first piece, or a spread host with covered pieces behind it)
# draws one or two stacked gray shadows and "+n" coloured by the tightest stacked tier
# (restraint_pick.tier_*). Its overlay `RestraintExpand` (at most one, `expanded`, written only by
# `_set_expanded`) dims the canvas and shows one card per stacked piece at the layout's `expand`
# rects; the shown frame stays where it is. Mouse: entering the frame opens, leaving the stay area
# closes (no timer). Touch (the coarse grain): a hold opens, a tap outside only closes; dragging
# inside scrolls. Keyboard: focus on the frame or a stacked piece opens, focus leaving both closes.
# Opening and closing never call configure, layout or the refusal reader and never move a frame.
# No motion: the overlay shows and hides in one frame.
#
# Reuse and invalidation (docs/spec/response-pipeline.md, section body_details): the layout key
# (source, locale, hit, coarse, region page, frame set in order with parts, regions, names, hosts,
# kinds, reasons, costs and labels, avoid rects) closes the overlay, rebuilds every node and reads
# the refusals once; a frame whose value key [durability, maximum, grade, stack tier] changed only redraws it;
# the picker is freed whole on close and keeps nothing across openings.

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
# The overlay's dim: filter.dim with this alpha.
const EXPAND_DIM_ALPHA=0.55
# Frame names use the body font (battle_metrics.gd::tokens font_body at the minimum font size).
const FONT_BODY=16
# Corner radius of a drawn frame (desktop / coarse).
const RADIUS={false:12.0,true:14.0}
# Leaders run this far under the drawn frame so no gap shows at the join.
const LEADER_TUCK=2.0

var focus_id=""
# The frame chosen by the last selectable press (read by leave for the stroke that runs back);
# "" until then.
var chosen=""
var _leaving: Tween=null
var hover_id=""
var page=""
# The shown frame whose overlay is open, or "".
var expanded=""
# Process frame of the press that closed the overlay (its emulated twin is swallowed), -1.
var _swallow_frame=-1
var _key: Array=[]
var _frames: Dictionary={}
var _cards: Dictionary={}
var _layout: Dictionary={}
var _tokens: Dictionary={}
var _data: Dictionary={}
var _refusals: Dictionary={}
var _values: Dictionary={}
var _host_of: Dictionary={}
var _line=2.0
var _ui=null

func configure(ui, data: Dictionary) -> void:
 _data=data;_ui=ui
 position=Vector2.ZERO;size=Layout.CANVAS
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 var key=data.key+[page]
 if key!=_key or get_child_count()==0:
  _key=key
  _set_expanded("")
  _refusals=data.refusals_fn.call()
  _build(ui)
  # A rebuild re-applies the focus as a move, so a focused stack reopens its overlay.
  if _host_of.has(focus_id) or _layout.get("stacks",{}).has(focus_id):
   var kept=focus_id;focus_id="";_set_focus(kept,false)
 else:
  _update_values()
 if focus_id=="" or not _has(focus_id): _set_focus(String(data.get("focus","")),false)

# Layout key part owned by the picker: what each frame shows apart from its value key.
static func presentation_key(frames: Array) -> Array:
 var out=[]
 for f in frames:
  var row: Dictionary=f.row
  out.append([f.id,f.part,f.region,f.name,String(f.get("host","")),row.is_empty(),bool(row.get("valid",false)),String(row.get("reason","")),row.get("cost",0),String(row.get("label",""))])
 return out

# Value key of one frame: [durability, maximum, grade, tier] (the shown frame's stack tier is
# derived from its stacked frames' tiers by the picker).
static func value_key(frame: Dictionary) -> Array:
 return [frame.durability,frame.maximum,String(frame.get("grade","normal")),int(frame.get("tier",0))]

# Focus order: left side top-down, then right side top-down; with an overlay open its stacked
# pieces follow the shown frame in their order.
func focus_order() -> Array:
 var order: Array=_layout.get("order",[]).duplicate()
 if expanded!="" and order.has(expanded):
  var at=order.find(expanded)+1
  for id in _layout.stacks[expanded]:
   order.insert(at,id);at+=1
 return order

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
 if _node(focus_id)==null: return
 _press(focus_id)

func _frame(id: String) -> Dictionary:
 for f in _data.get("frames",[]):
  if f.id==id: return f
 return {}

# A frame id known to the picker: shown in its own slot or stacked behind one.
func _has(id: String) -> bool:
 return _frames.has(id) or _host_of.has(id)

# The live button of a frame: its slot button, or its card while its overlay is open.
func _node(id: String) -> Control:
 if _frames.has(id): return _frames[id]
 if _cards.has(id) and is_instance_valid(_cards[id]): return _cards[id]
 return null

func _build(ui) -> void:
 for child in get_children():
  remove_child(child);child.queue_free()
 _frames.clear();_values.clear();_cards.clear();_host_of.clear()
 # Gaps follow ui/battle/battle_metrics.gd::tokens (x1.5 under the coarse grain).
 var coarse=bool(ui.battle_regions.get("coarse",false))
 var grain=1.5 if coarse else 1.0
 _tokens={"hit":float(ui.battle_regions.get("hit",56)),"gap_s":float(roundi(4*grain)),"gap_m":float(roundi(8*grain)),"gap_l":float(roundi(16*grain)),"coarse":coarse,"regions":_data.get("region_names",{}).keys()}
 _line=3.0 if coarse else 2.0
 var portrait=EquipmentPortrait.new();portrait.name="RestraintPortrait"
 portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(portrait)
 portrait.configure(ui.view,EquipmentPortrait.uses_fixed_portrait(ui.view,ui.display_settings.fixed_hero_portrait))
 var aspect=float(portrait.texture.get_width())/float(portrait.texture.get_height()) if portrait.texture!=null else 0.5
 var rect=Layout.portrait_rect(Layout.CANVAS,_tokens,aspect)
 portrait.position=rect.position;portrait.size=rect.size
 var anchors=portrait.anchor_points()
 var items=[]
 for f in _data.frames:
  var anchor: Vector2=rect.get_center()
  if anchors.has(f.part): anchor=rect.position+anchors[f.part]
  items.append({"id":f.id,"part":f.part,"region":f.region,"anchor":anchor,"grade":String(f.get("grade","normal")),"link":String(f.get("link","")),"host":String(f.get("host",""))})
 var card_rect=Layout.card_rect(_tokens,_data.card_size)
 _layout=Layout.layout(items,rect,card_rect,_tokens,page,_data.get("avoid",[]))
 page=String(_layout.page)
 for id in _layout.stacks:
  for piece in _layout.stacks[id]: _host_of[piece]=id
 var rings=Control.new();rings.name="RestraintRings";rings.mouse_filter=Control.MOUSE_FILTER_IGNORE
 rings.size=Layout.CANVAS;add_child(rings)
 rings.draw.connect(func():_draw_rings(rings,_layout.leaders.keys(),false))
 var card=_data.card_fn.call(self,card_rect)
 var card_button=Button.new();card_button.name="RestraintPickCard";card_button.flat=true
 card_button.position=card_rect.position;card_button.size=card_rect.size
 for style in ["normal","hover","pressed","focus"]: card_button.add_theme_stylebox_override(style,StyleBoxEmpty.new())
 card_button.pressed.connect(func():_data.dismiss.call())
 _exit_on_right(card_button)
 add_child(card_button)
 if card is Control: card.mouse_filter=Control.MOUSE_FILTER_IGNORE
 if _layout.pages.size()>1:
  # Region tabs stand in a column under the played card: card wide, one hit tall.
  var tabs=VBoxContainer.new();tabs.name="RestraintRegions";tabs.position=Vector2(card_rect.position.x,card_rect.end.y+_tokens.gap_m)
  tabs.add_theme_constant_override("separation",int(_tokens.gap_m))
  add_child(tabs)
  for region in _layout.pages:
   var tab=ui._button(String(_data.region_names.get(region,region)),func():page=String(region);_key=[];configure(ui,_data),Palette.color(&"accent.focus" if region==page else &"text.muted"))
   tab.name="RestraintRegion_"+String(region);tab.custom_minimum_size=Vector2(card_rect.size.x,_tokens.hit)
   _exit_on_right(tab);tabs.add_child(tab)
 for id in _layout.frames:
  var button=_frame_button(String(id),_layout.frames[id],_layout.drawn[id],String(_layout.side[id]),"RestraintFrame_")
  var frame_id=String(id)
  button.mouse_entered.connect(func():
   hover_id=frame_id;rings.queue_redraw())
  button.mouse_exited.connect(func():
   if hover_id==frame_id: hover_id="";rings.queue_redraw())
  add_child(button)
  _frames[id]=button
  _values[id]=_value(frame_id)
  _dress_stack(frame_id)
 _apply_focus()

# One frame button: the slot is the click area; the drawn frame (grade size, rounded) sits inside
# it; the name wraps to two lines, then ellipsis (the full name is in the detail).
func _frame_button(id: String, slot: Rect2, drawn: Rect2, side: String, prefix: String) -> Button:
 var f=_frame(id)
 var kind=frame_kind(id)
 var button=Button.new();button.name=prefix+id;button.flat=true
 for style in ["normal","hover","pressed","focus","disabled"]: button.add_theme_stylebox_override(style,StyleBoxEmpty.new())
 button.focus_mode=Control.FOCUS_ALL
 button.set_meta("frame_kind",kind);button.set_meta("body_id",String(f.part));button.set_meta("target",String(f.get("target",id)))
 button.set_meta("side",side)
 button.position=slot.position;button.size=slot.size
 var stroke=Stroke.new();stroke.name="DurabilityStroke";stroke.mouse_filter=Control.MOUSE_FILTER_IGNORE
 stroke.line_width=_line;stroke.radius=float(RADIUS[bool(_tokens.coarse)]);stroke.blocked=kind!="open"
 stroke.glow=String(f.get("grade",""))=="big"
 stroke.position=drawn.position-slot.position;stroke.size=drawn.size
 stroke.ratio=Stroke.ratio_of(float(f.durability),float(f.maximum))
 button.add_child(stroke)
 var label=_ui._label(String(f.name),FONT_BODY,Palette.color(&"text.body" if kind=="open" else &"text.muted"))
 label.name="RestraintFrameName"
 label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;label.max_lines_visible=2
 label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;label.clip_text=true
 label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 label.mouse_filter=Control.MOUSE_FILTER_IGNORE
 button.add_child(label)
 _place_name(label,Rect2(drawn.position-slot.position,drawn.size),0.0)
 DetailHint.attach(button,func():return _entry(id),&"target")
 button.pressed.connect(func():_press(id))
 _exit_on_right(button)
 return button

# The name area inside the drawn frame: the same side inset as the "+n" badge (two stroke widths
# plus a third of the corner radius); with a badge of text width `badge` it also keeps clear of
# the badge and a small gap. The text is the full name, laid out by wrap_name.
func _place_name(label: Label, drawn: Rect2, badge: float) -> void:
 var inset=_line*2.0+float(RADIUS[bool(_tokens.coarse)])/3.0
 var right=inset+badge+float(_tokens.gap_s) if badge>0.0 else inset
 label.position=drawn.position+Vector2(inset,_line)
 label.size=Vector2(maxf(1.0,drawn.size.x-inset-right),maxf(1.0,drawn.size.y-_line*2.0))
 if not label.has_meta("full_text"): label.set_meta("full_text",label.text)
 label.text=wrap_name(String(label.get_meta("full_text")),label.get_theme_font(&"font"),FONT_BODY,label.size.x)
 # Two lines must both show: when the label is too short for two lines at the theme spacing (the
 # small desktop frame), the spacing shrinks by the shortfall; otherwise the theme spacing stays.
 label.remove_theme_constant_override(&"line_spacing")
 if label.get_line_count()<2: return
 var spacing=label.get_theme_constant(&"line_spacing")
 var need=label.get_theme_font(&"font").get_height(FONT_BODY)*2.0+spacing+label.get_theme_stylebox(&"normal").get_minimum_size().y
 if need>label.size.y: label.add_theme_constant_override(&"line_spacing",spacing-ceili(need-label.size.y))

# Typographic break points of a frame name: before an opening bracket, after a separator (dot,
# enumeration comma, comma, dash, slash), then at a space. Plain typography; no name is matched.
const BREAK_BEFORE="（([【「"
const BREAK_AFTER="・·、，,—／/"

# Lines of a frame name `width` wide: the text itself when it fits on one line; otherwise two lines
# split at the most even break point where both halves fit (separators first, spaces only when no
# separator works); otherwise the text unchanged (the label wraps it, then ends it with an ellipsis).
static func wrap_name(text: String, font: Font, size: int, width: float) -> String:
 if font==null or _text_width(font,text,size)<=width: return text
 for spaces in [false,true]:
  var best=-1;var best_gap=INF
  for i in range(1,text.length()):
   var hit=(text[i]==" " or text[i-1]==" ") if spaces else (BREAK_BEFORE.contains(text[i]) or BREAK_AFTER.contains(text[i-1]))
   if not hit: continue
   var head=_text_width(font,text.substr(0,i).strip_edges(),size)
   var tail=_text_width(font,text.substr(i).strip_edges(),size)
   if head<=width and tail<=width and absf(head-tail)<best_gap: best=i;best_gap=absf(head-tail)
  if best>0: return text.substr(0,best).strip_edges()+"\n"+text.substr(best).strip_edges()
 return text

static func _text_width(font: Font, text: String, size: int) -> float:
 return font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

# The stacked look of a frame with a stack: one gray shadow (n <= 4) or two (n > 4), each offset
# gap_s further right and down and kept inside the slot, and "+n" in the bottom-right corner in the
# colour of the tightest stacked tier. One path for folded parts and spread hosts.
func _dress_stack(id: String) -> void:
 var button: Control=_frames[id]
 for old in ["RestraintStack","RestraintStackCount"]:
  var node=button.get_node_or_null(old)
  if node!=null: button.remove_child(node);node.queue_free()
 var stroke=button.get_node("DurabilityStroke")
 var name_label: Label=button.get_node("RestraintFrameName")
 var n: int=_layout.stacks.get(id,[]).size()
 # Badge text width: "+n" at the body size plus its one-pixel outline on both sides.
 var badge_w=_text_width(name_label.get_theme_font(&"font"),"+%d" % n,FONT_BODY)+2.0 if n>0 else 0.0
 _place_name(name_label,Rect2(stroke.position,stroke.size),badge_w)
 if not _layout.stacks.has(id): return
 var gs=float(_tokens.gap_s)
 var shadow=Control.new();shadow.name="RestraintStack";shadow.mouse_filter=Control.MOUSE_FILTER_IGNORE
 shadow.size=button.size
 var drawn=Rect2(stroke.position,stroke.size)
 var layers=[]
 for k in ([2,1] if n>4 else [1]):
  var off=Vector2(minf(gs*k,button.size.x-drawn.end.x),minf(gs*k,button.size.y-drawn.end.y))
  layers.append(Rect2(drawn.position+off,drawn.size))
 shadow.set_meta("layers",layers)
 var corner=float(RADIUS[bool(_tokens.coarse)])
 shadow.draw.connect(func():
  for r in layers: shadow.draw_style_box(Stroke.box(Palette.color(&"restraint_pick.stack"),Palette.color(&"restraint_pick.edge"),corner,_line),r))
 button.add_child(shadow);button.move_child(shadow,0)
 var tone=Palette.color(stack_tier_token(_stack_tier(id)))
 var count=_ui._label("+%d" % n,FONT_BODY,tone);count.name="RestraintStackCount"
 # Bold by a one-pixel outline in the same tier colour.
 count.add_theme_color_override("font_outline_color",tone);count.add_theme_constant_override("outline_size",1)
 count.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT;count.vertical_alignment=VERTICAL_ALIGNMENT_BOTTOM
 count.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var badge=Vector2(float(FONT_BODY)*2.4,float(FONT_BODY)*1.5)
 count.size=badge;count.position=stroke.position+stroke.size-badge-Vector2(_line*2.0+corner/3.0,_line)
 button.add_child(count)

# Badge colour token for the tightest stacked tier: 3 red, 2 yellow, 1 green, 0 gray.
static func stack_tier_token(tier: int) -> StringName:
 return [&"restraint_pick.tier_0",&"restraint_pick.tier_1",&"restraint_pick.tier_2",&"restraint_pick.tier_3"][clampi(tier,0,3)]

func _stack_tier(id: String) -> int:
 var tier=0
 for piece in _layout.get("stacks",{}).get(id,[]): tier=maxi(tier,int(_frame(piece).get("tier",0)))
 return tier

func _value(id: String) -> Array:
 return value_key(_frame(id))+[_stack_tier(id)]

# The one right-click exit of the picker's buttons (frames, cards, the played card, region tabs):
# a button takes the right release itself, so each one forwards it to `dismiss`, the same exit as
# a right click on the dim layer. A touch hold arrives as a right press/release pair: on a frame
# with a stack it opens the overlay (with the frame's details); only a real right click exits.
func _exit_on_right(button: Control) -> void:
 button.gui_input.connect(func(event):
  if not event is InputEventMouseButton or event.button_index!=MOUSE_BUTTON_RIGHT: return
  var hold=bool(_data.get("touch_hold",func():return false).call())
  if hold:
   if event.pressed and button.name.begins_with("RestraintFrame_"):
    var id=String(button.name).trim_prefix("RestraintFrame_")
    if _layout.stacks.has(id): _set_expanded(id)
   return
  if not event.pressed: _data.dismiss.call())

func _update_values() -> void:
 for f in _data.frames:
  if not _frames.has(f.id): continue
  var value=_value(f.id)
  if _values.get(f.id)==value: continue
  _values[f.id]=value
  var button: Control=_frames[f.id]
  var stroke=button.get_node("DurabilityStroke")
  var drawn=Layout.drawn_rect(_layout.frames[f.id],String(_layout.side[f.id]),String(f.get("grade","normal")),_tokens)
  stroke.position=drawn.position-_layout.frames[f.id].position;stroke.size=drawn.size
  stroke.glow=String(f.get("grade",""))=="big"
  stroke.ratio=Stroke.ratio_of(float(f.durability),float(f.maximum));stroke.queue_redraw()
  _dress_stack(f.id)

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
 var node=_node(id)
 if node!=null: DetailHint.open(node)

func _set_focus(id: String, grab: bool) -> void:
 var moved=(id if _has(id) else "")!=focus_id
 focus_id=id if _has(id) else ""
 var changed: Callable=_data.get("focus_changed",Callable())
 if changed.is_valid(): changed.call(focus_id)
 # Keyboard focus equals hover: on a frame with a stack or on a stacked piece its overlay opens;
 # leaving both closes it. Re-applying the same focus (a render) leaves a hover-opened overlay.
 if not moved: pass
 elif _layout.get("stacks",{}).has(focus_id): _set_expanded(focus_id)
 elif _host_of.has(focus_id): _set_expanded(String(_host_of[focus_id]))
 elif expanded!="" and focus_id!="": _set_expanded("")
 _apply_focus()
 var node=_node(focus_id)
 if grab and node!=null:
  if node.has_focus(): DetailHint.open(node)
  else: node.grab_focus()

func _apply_focus() -> void:
 for map in [_frames,_cards]:
  for id in map:
   if not is_instance_valid(map[id]): continue
   var stroke=map[id].get_node("DurabilityStroke")
   if stroke.focused!=(id==focus_id):
    stroke.focused=id==focus_id;stroke.queue_redraw()
 var rings=get_node_or_null("RestraintRings")
 if rings!=null: rings.queue_redraw()

# The one writer of `expanded`: opening builds RestraintExpand over every frame, ring and leader
# (the canvas dims, the shown frame is lifted above it in place with its ring and leader deepened,
# one card per stacked piece at the layout's expand rects); closing frees it and puts the frame
# back. Neither calls configure, layout or the refusal reader, nor moves any frame.
func _set_expanded(id: String) -> void:
 if id==expanded: return
 var old=get_node_or_null("RestraintExpand")
 if old!=null:
  remove_child(old);old.queue_free()
 if _frames.has(expanded) and is_instance_valid(_frames[expanded]):
  move_child(_frames[expanded],int(_frames[expanded].get_meta("index",_frames[expanded].get_index())))
 _cards.clear()
 expanded=id if _layout.get("stacks",{}).has(id) else ""
 if expanded=="": return
 var geometry: Dictionary=_layout.expand[expanded]
 var layer=Control.new();layer.name="RestraintExpand";layer.size=Layout.CANVAS
 layer.mouse_filter=Control.MOUSE_FILTER_STOP
 var dim=Palette.color(&"filter.dim")
 var lit=[expanded]
 layer.draw.connect(func():
  layer.draw_rect(Rect2(Vector2.ZERO,Layout.CANVAS),Color(dim.r,dim.g,dim.b,EXPAND_DIM_ALPHA))
  _draw_rings(layer,lit,true))
 # Touch: a tap anywhere outside the cards and the shown frame only closes (no submit, no exit).
 layer.gui_input.connect(func(event):
  if event is InputEventMouseButton and event.pressed:
   layer.accept_event();_set_expanded.call_deferred(""))
 add_child(layer)
 var host: Control=_frames[expanded]
 host.set_meta("index",host.get_index())
 move_child(host,get_child_count()-1)
 var parent: Control=layer
 if bool(geometry.scroll):
  var view: Rect2=geometry.view
  var scroller=ScrollContainer.new();scroller.name="RestraintExpandView"
  scroller.position=view.position;scroller.size=view.size
  scroller.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
  scroller.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER
  layer.add_child(scroller)
  var content=Control.new();content.name="RestraintExpandCards";content.mouse_filter=Control.MOUSE_FILTER_PASS
  var cards: Array=geometry.cards
  var top=view.position.y;var bottom=view.end.y
  for r in cards: top=minf(top,r.position.y);bottom=maxf(bottom,r.end.y)
  content.custom_minimum_size=Vector2(view.size.x,bottom-top)
  content.position=Vector2.ZERO
  scroller.add_child(content)
  parent=content
  parent.set_meta("origin",Vector2(view.position.x,top))
  if String(geometry.dir)=="up": scroller.set_deferred("scroll_vertical",int(bottom-top-view.size.y))
 var stacked: Array=_layout.stacks[expanded]
 var origin: Vector2=parent.get_meta("origin",Vector2.ZERO)
 for i in stacked.size():
  var piece=String(stacked[i])
  var slot: Rect2=geometry.cards[i]
  var drawn=Layout.drawn_rect(slot,String(_layout.side[expanded]),"normal",_tokens,true)
  var card=_frame_button(piece,Rect2(slot.position-origin,slot.size),Rect2(drawn.position-origin,drawn.size),String(_layout.side[expanded]),"RestraintCard_")
  parent.add_child(card)
  _cards[piece]=card
 _apply_focus()

# Mouse: the overlay closes once the pointer leaves the stay area (the shown slot and the cards,
# gap_s apart, so moving between them never closes it). Touch keeps it until a tap outside.
func _input(event: InputEvent) -> void:
 # Mouse: entering a frame with a stack opens its overlay, leaving the stay area closes it (one
 # hit test for both; touch opens by a hold instead).
 if event is InputEventMouseMotion and not bool(_tokens.get("coarse",false)):
  var point=make_input_local(event).position
  if expanded!="" and not Rect2(_layout.expand[expanded].stay).grow(0.5).has_point(point): _set_expanded("")
  if expanded=="":
   for id in _layout.get("stacks",{}):
    if _frames.has(id) and Rect2(_layout.frames[id]).has_point(point): _set_expanded(String(id));break
 # Open overlay: a press outside its stay area (also off the canvas) only closes it.
 if expanded!="" and (event is InputEventScreenTouch or event is InputEventMouseButton) and event.is_pressed():
  var at=make_input_local(event).position
  if not Rect2(_layout.expand[expanded].stay).grow(0.5).has_point(at):
   _set_expanded("");_swallow_frame=Engine.get_process_frames();get_viewport().set_input_as_handled();return
 # The emulated twin of that press (touch <-> mouse) arrives in the same frame: swallow it too.
 if _swallow_frame==Engine.get_process_frames() and (event is InputEventScreenTouch or event is InputEventMouseButton):
  get_viewport().set_input_as_handled();return
 if _leaving==null or not event.is_pressed() or event.is_echo(): return
 if event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch:
  _leaving.kill();queue_free()

# Rings and leaders for the frames `ids`: hollow concentric rings plus a centre dot (the only fill)
# in accent.primary at RING_ALPHA / LEADER_ALPHA, one ring per part however many frames lead to
# it; the hovered or focused frame's ring and leader (and every one drawn `deep`) at
# RING_ALPHA_FOCUS; gray frames' lines also multiplied by drag.blocked_tint. Each leader is the
# layout's two-segment polyline whose last point runs LEADER_TUCK under the drawn frame. A link's
# two end frames are joined by its connector at LEADER_ALPHA.
func _draw_rings(layer: Control, ids: Array, deep: bool) -> void:
 var base=Palette.color(&"accent.primary")
 var tint=Palette.color(&"drag.blocked_tint")
 var hit=float(_tokens.hit)
 var lit={}
 for id in [focus_id,hover_id]+(ids if deep else []):
  if _layout.get("frames",{}).has(id): lit[String(_frame(id).part)]=true
 var parts={}
 for id in ids:
  var focus=deep or id==focus_id or id==hover_id
  var color=Color(base.r,base.g,base.b,RING_ALPHA_FOCUS if focus else LEADER_ALPHA)
  if frame_kind(id)!="open": color*=tint
  var points=PackedVector2Array(_layout.leaders[id])
  var drawn: Rect2=Rect2(_frames[id].position+_frames[id].get_node("DurabilityStroke").position,_frames[id].get_node("DurabilityStroke").size) if _frames.has(id) else _layout.drawn[id]
  var join=drawn.position.x+LEADER_TUCK if String(_layout.side[id])=="right" else drawn.end.x-LEADER_TUCK
  points[2]=Vector2(join,points[2].y)
  layer.draw_polyline(points,color,_line)
  parts[String(_frame(id).part)]=true
 if not deep:
  for link in _layout.get("links",{}):
   layer.draw_polyline(PackedVector2Array(_layout.links[link]),Color(base.r,base.g,base.b,LEADER_ALPHA),_line)
 for part in _layout.get("rings",{}):
  if not parts.has(part): continue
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
 for map in [_frames,_cards]:
  for id in map:
   if is_instance_valid(map[id]): map[id].mouse_filter=Control.MOUSE_FILTER_IGNORE;map[id].focus_mode=Control.FOCUS_NONE
 var target=Stroke.ratio_of(float(value[0]),float(value[1]))
 var node=_node(chosen)
 var stroke=node.get_node("DurabilityStroke") if node!=null else null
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
