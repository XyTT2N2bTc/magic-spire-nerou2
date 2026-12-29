extends Control
# Restraint picker (docs/spec/release-interface.md「脱缚选择界面」): the body overlay's derived
# mode `restraint` for a source that aims at restraints. Presenter only: the frames (one per
# restraint on the body, one per end for a link, each with its row from release_offers or none;
# `target` is the physical id, `link` the link id or "", `grade` clears|open|blocked (a clears
# frame glows), `tier` the tightness tier, `host` the frame a covered piece stacks behind or ""),
# the refusal reader, the
# card builder, the choose / dismiss callbacks and the touch-hold probe come from
# ui/main.gd::_body_overlay_sync, the only writer of this node. It never reads target queries, the
# router, core or data, and never submits by itself: a selectable frame calls `choose` with its
# row; gray frames only show their reason.
#
# Frames sit in the slots of ui/battle/callout_layout.gd::layout (slot = click area, never shrunk
# by the coarse grain), laid out clear of `avoid` (canvas rects of the mixed targets raised in
# place for this choice, handed in by the same sync; [] when none). Each frame draws a rounded
# frame of the one drawn size at the layout's rect inside the slot; only its look follows the
# state (a clears frame glows, a blocked one is gray).
#
# A frame with a stack (a folded part's first piece, or a spread host with covered pieces behind it)
# draws a back frame of its own size under it at the layout's `back` rect (right and down of the
# front frame; the picker adds no offset of its own) and "+n" as a tag over the front frame's top
# right corner (count_rect), coloured by the tightest stacked tier (restraint_pick.tier_*); its name
# area narrows by the same amount on both sides to clear the tag. Its overlay `RestraintExpand` (at
# most one, `expanded`, written only by
# `_set_expanded`) dims the canvas and shows one card per stacked piece at the layout's `expand`
# rects; the shown frame stays where it is. Mouse: entering the frame opens, leaving the stay area
# closes (no timer). Touch (the coarse grain): a hold opens, a tap outside only closes; dragging
# inside scrolls. Keyboard: focus on the frame or a stacked piece opens, focus leaving both closes.
# Every pointer close goes through _pointer_close.
# Opening and closing never call configure, layout or the refusal reader and never move a frame.
#
# Motion (lengths and curves in ui/battle/battle_motion.gd; off with reduced motion, handed in by the
# same sync): every frame and card draws inside its art child `RestraintFrameArt` (back frame, stroke,
# name, "+n"); motion only moves or scales that child, draws the stroke and the leader layer partly and
# fades whole pictures, so click rects are final from the first frame and input is never held: a press
# first lands whatever is under way (_settle), then is judged once on that picture.
# Coming in (entrance, slide) runs on _process alone, its clock summing `delta` only; it never reads
# facts, calls layout or the refusal reader, or builds or frees nodes. The entrance plays once, on the
# first build after opening; a rebuild during it or during a slide keeps its clock (nothing replays or
# cuts short), a later one lands at once.
# Going out is only drawn, already closed to input: a closed overlay folding back (_start_fold) and
# the leave (leave), each on a tween of its own that frees it at the end.
#
# Reuse and invalidation (docs/spec/response-pipeline.md, section body_details): the layout key
# (source, locale, hit, coarse, the region page the last build landed on, frame set in order with
# parts, regions, names, hosts, kinds, reasons, costs and labels, avoid rects) re-indexes the frames,
# closes the overlay, rebuilds every node (and the parts with a selectable frame) and reads the
# refusals once; a frame whose value key [durability, maximum, grade, stack tier] changed only
# redraws it; the picker is freed whole on close and keeps nothing across openings.

const Palette=preload("res://ui/visual_theme.gd")
const Layout=preload("res://ui/battle/callout_layout.gd")
const Stroke=preload("res://ui/battle/durability_stroke.gd")
const DetailHint=preload("res://ui/battle/detail_hint.gd")
const EquipmentPortrait=preload("res://ui/equipment_portrait.gd")
const BodyOverlay=preload("res://ui/battle/body_overlay.gd")
const Motion=preload("res://ui/battle/battle_motion.gd")

# Hover or focus: the lit rings' radii x (1 + PULSE_DEPTH*sin(t/PULSE_TIME)); FLOW_DOTS dots run
# along the lit leader once per FLOW_PERIOD.
const PULSE_DEPTH=0.12
const PULSE_TIME=0.18
const FLOW_DOTS=3
const FLOW_PERIOD=0.5
# Floating: each shown frame's art drifts FLOAT_X / FLOAT_Y at a frequency in FLOAT_HZ, phases
# fixed by row and side; the open overlay's frame and cards stay still.
const FLOAT_X=1.5
const FLOAT_Y=2.5
const FLOAT_HZ=[0.9,1.3]
# Leader opacity over accent.primary (named constants, no colour literals): at rest, and for the
# hovered or focused frame's leader (and every leader drawn deep).
const LEADER_ALPHA=0.60
const LEADER_ALPHA_FOCUS=0.95
# Target rings, each in accent.primary opaque from its own outer edge inward over RING_CORE line
# widths (so the edge reads opaque on whole pixels), then fading linearly inward to 0 at
# RING_FADE_GAP line widths outside what lies next inward (the inner ring's edge, the centre dot's
# edge); the edge softens outward over half a line width; RING_SEGMENTS per circle.
const RING_CORE=0.5
const RING_FADE_GAP=1.5
const RING_SEGMENTS=64
# Digit rise over the body font size (the bundled CJK font's 0 to 9 reach 0.746 em above the
# baseline): "+n" is centred on it inside its tag.
const DIGIT_RISE=0.75
# "+n" tag, in line widths: its right and top edges stand COUNT_INSET in from the front frame's
# (inside the durability stroke and the rounded corner), COUNT_PAD_X either side of the digits'
# advance and COUNT_PAD_Y above and below their rise; a stacked frame's name keeps COUNT_GAP off it.
# Kept slim so the narrowed name area still holds the shipped locales' two-line names.
const COUNT_INSET=2.5
const COUNT_PAD_X=1.0
const COUNT_PAD_Y=1.5
const COUNT_GAP=0.5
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
# The leave after a submit: its tween, and how far it has run in seconds (-1 before it).
var _leaving: Tween=null
var _leave_at=-1.0
var hover_id=""
var page=""
# The shown frame whose overlay is open, or "".
var expanded=""
# The picture of the last closed overlay while it folds back (see _start_fold), its tween and the
# frame it folds into; null, null and "" when none.
var _fold: Control=null
var _folding: Tween=null
var _fold_host=""
# Process frame of the last press outside the stay area that closed the overlay, -1 none (see the
# end of _input).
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
# Frame id -> its position in `_data.frames`, written only by _index_frames on a layout key change.
# Valid while the key stands: the key holds every frame id in order, so a value-only sync hands in
# the same ids at the same positions.
var _index: Dictionary={}
# Parts with a selectable shown frame (their rings are not tinted), written only by _build. Valid
# while the key stands: the key holds each frame's row presence and `valid`, so no sync changes a
# frame's kind.
var _open_parts: Dictionary={}
var _line=2.0
var _ui=null
# Motion state: on unless reduced motion; the clock (sum of process deltas, 0 at the build); whether
# the entrance is under way (the first build starts it, later rebuilds keep it); the overlay opening's
# clock (-1 none: at rest); per shown frame its entrance delay and float wave [x rate, y rate, x phase,
# y phase]. The entrance, the slide and the float run on the one process clock; the fold and the leave
# have a tween each (their own lifetime: a fold can outlive a rebuild, a leave outlives the node's
# place in the layout).
var _motion=true
var _clock=0.0
var _entering=false
var _built=false
var _slide_from=-1.0
var _delay: Dictionary={}
var _wave: Dictionary={}

func configure(ui, data: Dictionary) -> void:
 _data=data;_ui=ui
 _motion=not bool(data.get("reduced_motion",false))
 if not _motion: _end_fold();_entering=false;_slide_from=-1.0
 set_process(_motion and _leaving==null)
 position=Vector2.ZERO;size=Layout.CANVAS
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 if _layout_key()!=_key:
  # Re-indexed first: no later step (closing the overlay fires its cards' exit callbacks) can then
  # read the new frames through the old index.
  _index_frames()
  _end_fold()
  var host=expanded;var slide=_slide_from
  _set_expanded("",false)
  _refusals=data.refusals_fn.call()
  if not _built:
   _built=true
   if _motion: _entering=true
  _build(ui)
  # Stored after the build: paging can land on another page than the one asked for (a first opening
  # asks for ""), and the next sync of the same content must match the page shown.
  _key=_layout_key()
  # A rebuild re-applies the focus as a move, so a focused stack reopens its overlay, its slide going
  # on where it was.
  if _host_of.has(focus_id) or _layout.get("stacks",{}).has(focus_id):
   var kept=focus_id;focus_id="";_set_focus(kept,false)
   if host!="" and expanded==host: _slide_from=slide
 else:
  _update_values()
 if focus_id=="" or not _has(focus_id): _set_focus(String(data.get("focus","")),false)
 _apply_motion()

# The layout key as it stands (see the header): the sync's key and the region page.
func _layout_key() -> Array:
 return _data.key+[page]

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
 return [frame.durability,frame.maximum,String(frame.get("grade","open")),int(frame.get("tier",0))]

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
 return _kind_of(_frame(id))

# The one kind judgment of a frame: no row refused, a valid row open, otherwise blocked.
static func _kind_of(f: Dictionary) -> String:
 var row: Dictionary=f.get("row",{})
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
 var at: int=_index.get(id,-1)
 return _data.frames[at] if at>=0 else {}

# The one writer of `_index` (see its invariant).
func _index_frames() -> void:
 _index.clear()
 var frames: Array=_data.get("frames",[])
 for i in frames.size(): _index[String(frames[i].id)]=i

# A frame id known to the picker: shown in its own slot or stacked behind one.
func _has(id: String) -> bool:
 return _frames.has(id) or _host_of.has(id)

# The live button of a frame: its slot button, or its card while its overlay is open.
func _node(id: String) -> Control:
 if _frames.has(id): return _frames[id]
 if _cards.has(id): return _cards[id]
 return null

func _build(ui) -> void:
 for child in get_children():
  remove_child(child);child.queue_free()
 _frames.clear();_values.clear();_cards.clear();_host_of.clear();_open_parts.clear()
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
  items.append({"id":f.id,"part":f.part,"region":f.region,"anchor":anchor,"grade":String(f.get("grade","open")),"link":String(f.get("link","")),"host":String(f.get("host",""))})
 var card_rect=Layout.card_rect(_tokens,_data.card_size)
 _layout=Layout.layout(items,rect,card_rect,_tokens,page,_data.get("avoid",[]))
 page=String(_layout.page)
 for id in _layout.stacks:
  for piece in _layout.stacks[id]: _host_of[piece]=id
 # Entrance delay and float wave per shown frame: rows top-down on each side.
 _delay.clear();_wave.clear()
 for side in ["left","right"]:
  var ids=_layout.frames.keys().filter(func(id):return String(_layout.side[id])==side)
  ids.sort_custom(func(a,b):return _layout.frames[a].position.y<_layout.frames[b].position.y)
  var s=1.0 if side=="right" else 0.0
  for i in ids.size():
   _delay[ids[i]]=Motion.ENTER_ROW_DELAY*float(i)/float(maxi(ids.size()-1,1))
   _wave[ids[i]]=[TAU*lerpf(FLOAT_HZ[0],FLOAT_HZ[1],fposmod(i*0.37+s*0.5,1.0)),TAU*lerpf(FLOAT_HZ[0],FLOAT_HZ[1],fposmod(i*0.61+s*0.25+0.3,1.0)),float(i)*1.3+s*2.1,float(i)*0.7+s*0.9]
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
   var tab=ui._button(String(_data.region_names.get(region,region)),func():page=String(region);_key=[];configure(ui,_data))
   # The page on show wears the pressed look, the body overlay's look for its region tab on show.
   BodyOverlay.style_region_tab(tab,region==page)
   tab.name="RestraintRegion_"+String(region);tab.custom_minimum_size=Vector2(card_rect.size.x,_tokens.hit)
   _exit_on_right(tab);tabs.add_child(tab)
 for id in _layout.frames:
  var button=_frame_button(String(id),_layout.frames[id],_layout.drawn[id],_layout.outer[id],String(_layout.side[id]),"RestraintFrame_")
  var frame_id=String(id)
  button.mouse_entered.connect(func():
   hover_id=frame_id;rings.queue_redraw())
  button.mouse_exited.connect(func():
   if hover_id==frame_id: hover_id="";rings.queue_redraw())
  add_child(button)
  _frames[id]=button
  _values[id]=_value(frame_id)
  _dress_stack(frame_id)
  if frame_kind(frame_id)=="open": _open_parts[String(_frame(frame_id).part)]=true
 _apply_focus()

# One frame button: the slot is the click area; the drawn frame (rounded) sits inside it at
# `drawn`, `outer` bounding it with its back frame (the same rect without a stack); the name wraps
# to two lines, then ellipsis (the full name is in the detail).
func _frame_button(id: String, slot: Rect2, drawn: Rect2, outer: Rect2, side: String, prefix: String) -> Button:
 var f=_frame(id)
 var kind=frame_kind(id)
 var button=Button.new();button.name=prefix+id;button.flat=true
 for style in ["normal","hover","pressed","focus","disabled"]: button.add_theme_stylebox_override(style,StyleBoxEmpty.new())
 button.focus_mode=Control.FOCUS_ALL
 button.set_meta("frame_kind",kind);button.set_meta("body_id",String(f.part));button.set_meta("target",String(f.get("target",id)))
 button.set_meta("side",side)
 button.position=slot.position;button.size=slot.size
 # The art child holds everything drawn; motion scales it about the leader join (the midpoint of
 # the stack's inner edge, on the slot's centre line) and moves it, never the button.
 var art=Control.new();art.name="RestraintFrameArt";art.mouse_filter=Control.MOUSE_FILTER_IGNORE
 art.size=slot.size
 art.pivot_offset=Vector2((outer.position.x if side=="right" else outer.end.x)-slot.position.x,outer.get_center().y-slot.position.y)
 button.add_child(art)
 var stroke=Stroke.new();stroke.name="DurabilityStroke";stroke.mouse_filter=Control.MOUSE_FILTER_IGNORE
 stroke.line_width=_line;stroke.radius=float(RADIUS[bool(_tokens.coarse)]);stroke.blocked=kind!="open"
 _place_stroke(stroke,f,slot,drawn)
 art.add_child(stroke)
 var label=_ui._label(String(f.name),FONT_BODY,Palette.color(&"text.body" if kind=="open" else &"text.muted"))
 label.name="RestraintFrameName"
 label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;label.max_lines_visible=2
 label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;label.clip_text=true
 label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 label.mouse_filter=Control.MOUSE_FILTER_IGNORE
 art.add_child(label)
 _place_name(label,Rect2(drawn.position-slot.position,drawn.size))
 DetailHint.attach(button,func():return _entry(id),&"target")
 button.pressed.connect(func():_press(id))
 _exit_on_right(button)
 return button

# The one way to a frame or card button's durability stroke.
static func _stroke(button: Control) -> Control:
 return button.get_node("RestraintFrameArt/DurabilityStroke")

# The one placement of a stroke: the drawn rect relative to its slot, the glow of a clears frame
# and the durability share. Build and value redraw both come here; how much of that share shows during
# the entrance is written by _apply_motion alone.
static func _place_stroke(stroke: Control, f: Dictionary, slot: Rect2, drawn: Rect2) -> void:
 stroke.position=drawn.position-slot.position;stroke.size=drawn.size
 stroke.glow=String(f.get("grade",""))=="clears"
 stroke.ratio=Stroke.ratio_of(float(f.durability),float(f.maximum))

# The name area inside the drawn frame: both sides inset by two stroke widths plus a third of the
# corner radius; with `clear` (a stack's "+n" tag, in the same space) both insets grow until the
# area's right edge stands COUNT_GAP line widths left of the tag, so the name stays centred. The
# text is the full name, laid out by wrap_name.
func _place_name(label: Label, drawn: Rect2, clear: Rect2=Rect2()) -> void:
 var inset=_line*2.0+float(RADIUS[bool(_tokens.coarse)])/3.0
 if clear.has_area(): inset=maxf(inset,drawn.end.x-clear.position.x+_line*COUNT_GAP)
 label.position=drawn.position+Vector2(inset,_line)
 label.size=Vector2(maxf(1.0,drawn.size.x-inset*2.0),maxf(1.0,drawn.size.y-_line*2.0))
 if not label.has_meta("full_text"): label.set_meta("full_text",label.text)
 _ui.localization.write(label,&"text",_ui.localization.keep(wrap_name(String(label.get_meta("full_text")),label.get_theme_font(&"font"),FONT_BODY,label.size.x)))
 # Two lines must both show: when the label is too short for two lines at the theme spacing (the
 # desktop frame), the spacing shrinks by the shortfall; otherwise the theme spacing stays.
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

# The stack of a frame with one, rebuilt whole: the back frame RestraintStack (back fill and edge of
# Stroke.frame_colours for the frame's state, the front frame's corner and border) at the layout's
# back rect, first in the art so the front frame covers its top left; and the "+n" tag
# RestraintStackCount, last in the art so it draws over the front frame and its name: a box at
# count_rect in restraint_pick.count_bg edged restraint_pick.edge, holding the digits
# RestraintStackDigits in the colour of the tightest stacked tier, centred on DIGIT_RISE. The name is
# then placed clear of the tag. The rects are the layout's; the picker adds no offset. One path for
# folded parts and spread hosts.
func _dress_stack(id: String) -> void:
 var art: Control=_frames[id].get_node("RestraintFrameArt")
 for old in ["RestraintStack","RestraintStackCount"]:
  var node=art.get_node_or_null(old)
  if node!=null: art.remove_child(node);node.queue_free()
 if not _layout.stacks.has(id): return
 var origin: Vector2=Rect2(_layout.frames[id]).position
 var front: Rect2=_layout.drawn[id];front.position-=origin
 var back: Rect2=_layout.back[id];back.position-=origin
 var corner=float(RADIUS[bool(_tokens.coarse)])
 var shadow=Control.new();shadow.name="RestraintStack";shadow.mouse_filter=Control.MOUSE_FILTER_IGNORE
 shadow.position=back.position;shadow.size=back.size
 var gray=frame_kind(id)!="open"
 shadow.draw.connect(func():shadow.draw_style_box(Stroke.box(Stroke.frame_colours(gray).back,Stroke.frame_colours(gray).edge,corner,_line),Rect2(Vector2.ZERO,shadow.size)))
 art.add_child(shadow);art.move_child(shadow,0)
 var digits=_ui._label("+%d" % _layout.stacks[id].size(),FONT_BODY,Palette.color(stack_tier_token(_stack_tier(id))))
 digits.name="RestraintStackDigits";digits.autowrap_mode=TextServer.AUTOWRAP_OFF
 digits.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;digits.vertical_alignment=VERTICAL_ALIGNMENT_TOP
 digits.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var font: Font=digits.get_theme_font(&"font")
 var box=count_rect(front,font.get_string_size(digits.text,HORIZONTAL_ALIGNMENT_LEFT,-1,FONT_BODY).x,_line)
 var tag=Control.new();tag.name="RestraintStackCount";tag.mouse_filter=Control.MOUSE_FILTER_IGNORE
 tag.position=box.position;tag.size=box.size
 tag.draw.connect(func():tag.draw_style_box(Stroke.box(Palette.color(&"restraint_pick.count_bg"),Palette.color(&"restraint_pick.edge"),_line*COUNT_PAD_Y,_line),Rect2(Vector2.ZERO,tag.size)))
 art.add_child(tag)
 tag.add_child(digits)
 # The label is one font height tall (taller than the box); only its digits' rise is centred.
 digits.size=Vector2(box.size.x,font.get_height(FONT_BODY))
 digits.position=Vector2(0.0,box.size.y/2.0+DIGIT_RISE*float(FONT_BODY)/2.0-font.get_ascent(FONT_BODY)-digits.get_theme_stylebox(&"normal").get_margin(SIDE_TOP))
 _place_name(art.get_node("RestraintFrameName"),front,box)

# The "+n" tag box inside a front frame `front` (any space) for digits `advance` wide at line width
# `line`: COUNT_PAD_X line widths either side of the advance, COUNT_PAD_Y above and below the digit
# rise, its right and top edges COUNT_INSET line widths in from the front frame's. Pure.
static func count_rect(front: Rect2, advance: float, line: float) -> Rect2:
 var size=Vector2(ceilf(advance+line*COUNT_PAD_X*2.0),ceilf(DIGIT_RISE*float(FONT_BODY)+line*COUNT_PAD_Y*2.0))
 return Rect2(Vector2(front.end.x-line*COUNT_INSET-size.x,front.position.y+line*COUNT_INSET),size)

# Colour token of "+n" for the tightest stacked tier: 3 red, 2 yellow, 1 green, 0 gray.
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

# Walks the shown frames, not every frame handed in (frames of other region pages have no node);
# each value key still reads the tiers of the pieces stacked behind its frame.
func _update_values() -> void:
 for id in _frames:
  var f=_frame(id)
  var value=_value(id)
  if _values.get(id)==value: continue
  _values[id]=value
  var button: Control=_frames[id]
  var stroke=_stroke(button)
  _place_stroke(stroke,f,_layout.frames[id],_layout.drawn[id])
  stroke.queue_redraw()
  _dress_stack(id)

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
  if headline!="": detail+="\n"+headline
 else: detail=String(row.reason)
 return {"label":String(f.get("name","")),"detail":detail,"place":_detail_place.bind(id)}

# The entry's `place` for frame or card `id` (bound to `id` in _entry, called when the panel is
# placed: ui/main.gd::_position_term, ranked by ui/battle/callout_layout.gd::detail_place): canvas
# rects of the layout, never the floating art, one key per kind: `side` the frame's own, away from
# the portrait; `rings` the ring of its frame's part at the widest pulse (with its soft edge); `paths`
# the frame's whole leader (a stacked card takes its host frame's), measured inside the place grown
# by the flow dots (`pad`); `cards` the open overlay's cards other than `id` (its window when it
# scrolls); `region` the open overlay's stay area (absent when none is open); `last` the played
# card. Empty when `id`'s frame is not laid out. No facts, no layout call.
func _detail_place(id: String) -> Dictionary:
 var host=String(_host_of.get(id,id))
 if not _layout.get("frames",{}).has(host): return {}
 var part=String(_frame(host).part)
 var rings=[]
 if _layout.rings.has(part):
  var radius=_ring_radius(1.0+PULSE_DEPTH)+_line*0.5
  rings.append(Rect2(Vector2(_layout.rings[part])-Vector2(radius,radius),Vector2(radius,radius)*2.0))
 var out={"side":String(_layout.side[host]),"rings":rings,"cards":[],"paths":[PackedVector2Array(_layout.leaders[host])],"pad":_line*1.5,"last":[Layout.card_rect(_tokens,_data.card_size)]}
 if expanded!="":
  var geometry: Dictionary=_layout.expand[expanded]
  out.region=Rect2(geometry.stay)
  if bool(geometry.scroll): out.cards.append(Rect2(geometry.view))
  else:
   var own=_layout.stacks[expanded].find(id)
   for i in geometry.cards.size():
    if i!=own: out.cards.append(Rect2(geometry.cards[i]))
 return out

func _press(id: String) -> void:
 if frame_kind(id)=="open":
  chosen=id
  _data.choose.call(_frame(id).row)
  return
 _set_focus(id,true)
 DetailHint.open(_node(id))

# `reopen` false: the move leaves the overlay as it is (the pointer has just closed it, and the
# keyboard rule below would open it again).
func _set_focus(id: String, grab: bool, reopen: bool=true) -> void:
 var moved=(id if _has(id) else "")!=focus_id
 focus_id=id if _has(id) else ""
 var changed: Callable=_data.get("focus_changed",Callable())
 if changed.is_valid(): changed.call(focus_id)
 # Keyboard focus equals hover: on a frame with a stack or on a stacked piece its overlay opens;
 # leaving both closes it. Re-applying the same focus (a render) leaves a hover-opened overlay.
 if not moved or not reopen: pass
 elif _layout.get("stacks",{}).has(focus_id): _set_expanded(focus_id)
 elif _host_of.has(focus_id): _set_expanded(String(_host_of[focus_id]))
 elif expanded!="" and focus_id!="": _set_expanded("")
 _apply_focus()
 var node=_node(focus_id)
 if grab:
  if node.has_focus(): DetailHint.open(node)
  else: node.grab_focus()

func _apply_focus() -> void:
 for map in [_frames,_cards]:
  for id in map:
   var stroke=_stroke(map[id])
   if stroke.focused!=(id==focus_id):
    stroke.focused=id==focus_id;stroke.queue_redraw()
 get_node("RestraintRings").queue_redraw()

# The one writer of `expanded`: opening builds RestraintExpand over every frame, ring and leader
# (the canvas dims, the shown frame is lifted above it in place with its ring and leader deepened,
# one card per stacked piece at the layout's expand rects); closing frees it at once, leaving at most
# its picture to fold back (not with `fold` false, a rebuild), and puts the frame back. Neither calls
# configure, layout or the refusal reader, nor moves any frame.
func _set_expanded(id: String, fold: bool=true) -> void:
 if id==expanded: return
 _end_fold()
 var next=id if _layout.get("stacks",{}).has(id) else ""
 var old=get_node_or_null("RestraintExpand")
 if old!=null:
  if fold and _motion and next=="": _start_fold()
  remove_child(old);old.queue_free()
 if _fold==null: _lower(expanded)
 _cards.clear()
 expanded=next
 _slide_from=_clock if _motion and expanded!="" else -1.0
 if expanded=="": _apply_motion();return
 var geometry: Dictionary=_layout.expand[expanded]
 var layer=Control.new();layer.name="RestraintExpand";layer.size=Layout.CANVAS
 layer.mouse_filter=Control.MOUSE_FILTER_STOP
 var lit=expanded
 layer.draw.connect(func():_draw_shade(layer,lit,_dim()))
 # A press on the layer itself (in the stay area, off the cards and the shown frame; _input takes
 # one outside it) only closes (no submit, no exit), deferred: the close frees this layer.
 layer.gui_input.connect(func(event):
  if event is InputEventMouseButton and event.pressed:
   layer.accept_event();_pointer_close.call_deferred(layer))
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
  var drawn: Rect2=Layout.frame_rects(slot,String(_layout.side[expanded]),false,_tokens,true).front
  drawn.position-=origin
  var card=_frame_button(piece,Rect2(slot.position-origin,slot.size),drawn,drawn,String(_layout.side[expanded]),"RestraintCard_")
  parent.add_child(card)
  # Slides from behind the shown frame: the art starts exactly under its front frame (one drawn size).
  card.set_meta("slide_from",Rect2(_layout.drawn[expanded]).get_center()-slot.get_center())
  _cards[piece]=card
 _apply_focus()
 _apply_motion()

# Puts a lifted frame back at its place in the order; nothing for "".
func _lower(id: String) -> void:
 if _frames.has(id): move_child(_frames[id],int(_frames[id].get_meta("index",_frames[id].get_index())))

# What an overlay draws under its cards for the frame `host`: the canvas dim at `strength` and the
# frame's ring and leader, deepened.
func _draw_shade(layer: Control, host: String, strength: float) -> void:
 var dim=Palette.color(&"filter.dim")
 layer.draw_rect(Rect2(Vector2.ZERO,Layout.CANVAS),Color(dim.r,dim.g,dim.b,EXPAND_DIM_ALPHA*strength))
 _draw_rings(layer,[host],true)

# The open overlay's picture as it closes (called by _set_expanded while the overlay still stands): from
# wherever they are the cards slide back under the host frame, which stays lifted until the end, and
# the dim fades. Only the cards' art children are kept, moved out of their buttons, so the picture
# takes no pointer, focus or callback. At most one; _end_fold alone removes it, at the end or as
# soon as anything opens, is pressed, is rebuilt or turns motion off.
func _start_fold() -> void:
 _fold_host=expanded
 var host=expanded;var strength=_dim()
 var geometry: Dictionary=_layout.expand[host]
 # A scrolled overlay shows its cards through a window; the fold keeps it.
 var window=Rect2(geometry.view) if bool(geometry.scroll) else Rect2(Vector2.ZERO,Layout.CANVAS)
 _fold=Control.new();_fold.name="RestraintFold"
 var shade=Control.new();shade.name="Shade";shade.size=Layout.CANVAS
 shade.draw.connect(func():_draw_shade(shade,host,strength))
 var pile=Control.new();pile.name="Pile";pile.position=window.position;pile.size=window.size
 pile.clip_contents=bool(geometry.scroll)
 for part in [_fold,shade,pile]: part.mouse_filter=Control.MOUSE_FILTER_IGNORE
 _fold.add_child(shade);_fold.add_child(pile)
 var under=Rect2(_layout.drawn[host]).get_center()-window.position
 for id in _cards:
  var card: Control=_cards[id]
  var art: Control=card.get_node("RestraintFrameArt")
  var at=(get_global_transform().affine_inverse()*card.get_global_transform()).origin-window.position
  art.set_meta("fold",[at+art.position,under-card.size/2.0])
  card.remove_child(art);pile.add_child(art)
 add_child(_fold);move_child(_fold,_frames[host].get_index())
 _fold_step(0.0)
 var length=maxf(Motion.FOLD_SECONDS,Motion.DIM_OUT)
 _folding=create_tween()
 _folding.tween_method(_fold_step,0.0,length,length)
 _folding.tween_callback(_end_fold)

# The fold `at` seconds in.
func _fold_step(at: float) -> void:
 _fold.get_node("Shade").modulate.a=1.0-Motion.ease_out(at/Motion.DIM_OUT)
 for art in _fold.get_node("Pile").get_children():
  var way: Array=art.get_meta("fold")
  art.position=Vector2(way[0]).lerp(way[1],Motion.ease_out(at/Motion.FOLD_SECONDS))

func _end_fold() -> void:
 if _fold==null: return
 var host=_fold_host
 _folding.kill();_folding=null;_fold_host=""
 remove_child(_fold);_fold.queue_free();_fold=null
 _lower(host)

# Lands whatever is under way at its end state: the entrance, the slide and the fold.
func _settle() -> void:
 _end_fold()
 if not _entering and _slide_from<0.0: return
 _entering=false;_slide_from=-1.0
 _apply_motion()
 get_node("RestraintRings").queue_redraw()
 if expanded!="": get_node("RestraintExpand").queue_redraw()

# The stay area of an open overlay is its shown slot and its cards, gap_s apart, so a pointer moving
# between them never closes it.
func _input(event: InputEvent) -> void:
 # Any key, mouse button or touch press (not an echo) first ends the motion under way, then goes on
 # to whatever it is meant for, so input never waits for a picture. Leaving (see leave), the node
 # ends with it: it opens or closes no overlay and handles no event itself.
 var pressed=event.is_pressed() and not event.is_echo() and (event is InputEventKey or event is InputEventMouseButton or event is InputEventScreenTouch)
 if _leaving!=null:
  if pressed: _leaving.kill();queue_free()
  return
 if pressed: _settle()
 # One stay-area hit test for a mouse move (touch opens by a hold, not a move) and a press: outside
 # it the open overlay closes, and a press that closed it does nothing else (also off the canvas).
 # A mouse move that leaves no overlay open then opens the overlay of the stacked frame under it.
 var move=event is InputEventMouseMotion and not bool(_tokens.get("coarse",false))
 var press=(event is InputEventScreenTouch or event is InputEventMouseButton) and event.is_pressed()
 if move or press:
  var point=make_input_local(event).position
  if expanded!="" and not Rect2(_layout.expand[expanded].stay).grow(0.5).has_point(point):
   _pointer_close(get_node("RestraintExpand"))
   if press: _swallow_frame=Engine.get_process_frames();get_viewport().set_input_as_handled();return
  if move and expanded=="":
   for id in _layout.get("stacks",{}):
    if _frames.has(id) and Rect2(_layout.frames[id]).has_point(point): _set_expanded(String(id));break
 # Pointer presses after that press in the same frame are swallowed too: a second finger landing
 # with the first, a second click queued with it in a long frame, or the click ui/touch_input.gd
 # pushes for a lift in that frame would otherwise act on what lies under it at once (one frame
 # later it does). Releases and lifts pass: one whose press was swallowed acts on nothing (neither
 # the GUI nor ui/touch_input.gd saw that press); one whose press came before the close must reach
 # them, or a held right button loses its click and ui/touch_input.gd keeps that finger down (the
 # next tap does nothing; one lifted before the hold time fires a hold later). There is no engine
 # mouse twin: emulate_mouse_from_touch is off.
 if press and _swallow_frame==Engine.get_process_frames():
  get_viewport().set_input_as_handled()

# The one pointer close of the overlay `layer` (callers: _input, and the layer's gui_input deferred;
# keyboard moves and rebuilds close through _set_focus and configure): keyboard focus on a closed
# card would name a freed node (Enter does nothing, Tab restarts at the first frame), so it falls
# back to their host frame and opens nothing. The deferred call follows the rest of its frame's
# input and does nothing once that input started the leave (a leaving node opens or closes no
# overlay), queued this node for deletion (a close, a render or a submit freeing it: its focus would
# still reach ui/main.gd through focus_changed) or closed `layer`, maybe opening another; a closed
# layer is still valid, as deferred calls run before the frame's queued deletions.
func _pointer_close(layer: Control) -> void:
 if _leaving!=null or is_queued_for_deletion() or layer!=get_node_or_null("RestraintExpand"): return
 var closed=expanded
 _set_expanded("")
 if String(_host_of.get(focus_id,""))==closed: _set_focus(closed,false,false)

# Outer radius of a part's target ring at the pulse factor `pulse` (1.0 at rest): the ring
# _draw_rings draws and, at the widest pulse, the one _detail_place keeps the panel off.
func _ring_radius(pulse: float) -> float:
 return Layout.RING_OUTER*float(_tokens.hit)*pulse

# Rings and leaders for the frames `ids`: per part (one however many frames lead to it) two fading
# rings (_fade_ring: the outer one from RING_OUTER x hit, the inner one from RING_INNER x hit) and
# an opaque centre dot, in accent.primary, or in the gray edge of Stroke.frame_colours when no frame
# of the part is selectable; a lit part (hovered or focused frame, or drawn `deep`) differs only by
# the pulse. Leaders in accent.primary (a gray frame's in that gray edge) at LEADER_ALPHA, the
# hovered or focused frame's (and every one drawn `deep`) at LEADER_ALPHA_FOCUS. Each leader is
# the layout's two-segment polyline whose last point runs LEADER_TUCK under the stack's inner edge
# (the layout's `outer` rect: the back frame on the left side, the front frame on the right). A
# link's two end frames are joined by its connector at LEADER_ALPHA.
func _draw_rings(layer: Control, ids: Array, deep: bool) -> void:
 var base=Palette.color(&"accent.primary")
 var gray=Stroke.frame_colours(true).edge
 var hit=float(_tokens.hit)
 var lit={}
 for id in [focus_id,hover_id]+(ids if deep else []):
  if _layout.get("frames",{}).has(id): lit[String(_frame(id).part)]=true
 var parts={}
 for id in ids:
  var f=_frame(id)
  var focus=deep or id==focus_id or id==hover_id
  var hue=base if _kind_of(f)=="open" else gray
  var color=Color(hue.r,hue.g,hue.b,LEADER_ALPHA_FOCUS if focus else LEADER_ALPHA)
  var points=PackedVector2Array(_layout.leaders[id])
  var outer: Rect2=_layout.outer[id]
  var join=outer.position.x+LEADER_TUCK if String(_layout.side[id])=="right" else outer.end.x-LEADER_TUCK
  points[2]=Vector2(join,points[2].y)
  # Entrance: the leader draws out from the ring (its first point).
  var reveal=_reveal(id)
  if reveal<1.0: points=_leader_part(points,reveal)
  if points.size()>=2: layer.draw_polyline(points,color,_line)
  if focus and _motion and reveal>=1.0:
   for k in FLOW_DOTS: layer.draw_circle(_leader_part(points,fposmod(_clock/FLOW_PERIOD+float(k)/float(FLOW_DOTS),1.0))[-1],_line*1.5,color)
  parts[String(f.part)]=true
 if not deep:
  for link in _layout.get("links",{}):
   layer.draw_polyline(PackedVector2Array(_layout.links[link]),Color(base.r,base.g,base.b,LEADER_ALPHA),_line)
 var indices=PackedInt32Array()
 for i in RING_SEGMENTS:
  var a=i*4;var b=((i+1)%RING_SEGMENTS)*4
  for k in 3: indices.append_array([a+k,a+k+1,b+k+1,a+k,b+k+1,b+k])
 for part in _layout.get("rings",{}):
  if not parts.has(part): continue
  var center: Vector2=_layout.rings[part]
  var hue=base if _open_parts.has(part) else gray
  var color=Color(hue.r,hue.g,hue.b,1.0)
  var pulse=1.0+PULSE_DEPTH*sin(_clock/PULSE_TIME) if _motion and lit.has(part) else 1.0
  var inner=Layout.RING_INNER*hit*pulse
  _fade_ring(layer,indices,center,_ring_radius(pulse),inner+_line*RING_FADE_GAP,color)
  _fade_ring(layer,indices,center,inner,_line*(1.0+RING_FADE_GAP),color)
  layer.draw_circle(center,_line,color)

# One fading ring on `layer`: `color` opaque from radius `edge` inward over RING_CORE line widths,
# linear to transparent at `end` inward and at edge + half a line width outward (the soft edge),
# RING_SEGMENTS segments of three quads over four radii in one triangle array (`indices` from
# _draw_rings).
func _fade_ring(layer: CanvasItem, indices: PackedInt32Array, center: Vector2, edge: float, end: float, color: Color) -> void:
 var clear=Color(color.r,color.g,color.b,0.0)
 var points=PackedVector2Array();var colors=PackedColorArray()
 for i in RING_SEGMENTS:
  var d=Vector2.from_angle(TAU*float(i)/float(RING_SEGMENTS))
  points.append_array([center+d*(edge+_line*0.5),center+d*edge,center+d*(edge-_line*RING_CORE),center+d*end])
  colors.append_array([clear,color,color,clear])
 RenderingServer.canvas_item_add_triangle_array(layer.get_canvas_item(),indices,points,colors)

# Leaving after a submit (ui/main.gd::_restraint_choose renamed this node and moved it out of the
# battle layout): every control of this node stops taking the pointer and focus, an open overlay
# included, which stays drawn so the chosen card's stroke can still run back. The chosen stroke runs
# from its old ratio to `value` ([durability, maximum]), then the whole picture fades and the node
# frees itself at LEAVE_SECONDS; a press meanwhile ends it early (see _input).
func leave(value: Array) -> void:
 # Motion stops at its end state (floating stays where it is).
 _settle();set_process(false)
 for node in find_children("*","Control",true,false):
  node.mouse_filter=Control.MOUSE_FILTER_IGNORE;node.focus_mode=Control.FOCUS_NONE
 var node=_node(chosen)
 var stroke=_stroke(node) if node!=null else null
 # The frame may be freed before the leave ends (the picker rebuilt or reset): the step holds the
 # stroke's instance id, not the node (a freed captured node errors on every call), and skips it.
 var step=_leave_step.bind(stroke.get_instance_id() if stroke!=null else 0,stroke.ratio if stroke!=null else 0.0,maxf(Stroke.ratio_of(float(value[0]),float(value[1])),0.0))
 _leaving=create_tween()
 _leaving.tween_method(step,0.0,Motion.LEAVE_SECONDS,Motion.LEAVE_SECONDS)
 _leaving.tween_callback(queue_free)

# The leave `at` seconds in: the chosen stroke between its ratios `from` and `to`, the fade of the
# whole node, and an open overlay's dim (see _dim).
func _leave_step(at: float, stroke_id: int, from: float, to: float) -> void:
 _leave_at=at
 modulate.a=1.0-Motion.ease_out((at-Motion.LEAVE_FADE_AFTER)/Motion.LEAVE_FADE)
 var stroke=instance_from_id(stroke_id) if stroke_id!=0 else null
 if stroke!=null: stroke.ratio=lerpf(from,to,Motion.ease_out(at/Motion.LEAVE_STROKE));stroke.queue_redraw()
 var layer=get_node_or_null("RestraintExpand")
 if layer!=null: layer.queue_redraw()

# One motion step: the clock advances by `delta` only; the art children take their place and at
# most the top leader layer redraws (two while an entrance runs under an open overlay).
func _process(delta: float) -> void:
 if not _motion or _leaving!=null: set_process(false);return
 _clock+=delta
 _apply_motion()
 var entering=_entering and _clock<=Motion.ENTER_SECONDS+delta
 var lit=focus_id!="" or hover_id!=""
 if entering or (expanded=="" and lit):
  get_node("RestraintRings").queue_redraw()
 if expanded!="": get_node("RestraintExpand").queue_redraw()

# Writes every art child for the current clock: entrance scale and stroke, float offset (not on the
# frame of an open or folding overlay), card slide. At rest (reduced motion, or after the entrance and
# slide) every scale is 1, every stroke whole and every offset 0 except the float.
func _apply_motion() -> void:
 for id in _frames:
  var art: Control=_frames[id].get_node("RestraintFrameArt")
  var own=_enter_own(id)
  var grow=Motion.back_out((own-Motion.ENTER_POP_AFTER)/Motion.ENTER_POP)
  art.scale=Vector2(grow,grow)
  var stroke=_stroke(_frames[id]);var share=Motion.ease_out((own-Motion.STROKE_AFTER)/Motion.STROKE_SECONDS)
  if stroke.reveal!=share: stroke.reveal=share;stroke.queue_redraw()
  var wave: Array=_wave.get(id,[])
  if not _motion or id==expanded or id==_fold_host or wave.is_empty(): art.position=Vector2.ZERO
  else: art.position=Vector2(FLOAT_X*sin(wave[0]*_clock+wave[2]),FLOAT_Y*sin(wave[1]*_clock+wave[3]))
 if expanded=="" or not _layout.get("stacks",{}).has(expanded): return
 var slide=_slide_elapsed()
 var stacked: Array=_layout.stacks[expanded]
 for i in stacked.size():
  var card: Control=_cards[stacked[i]]
  var start=minf(Motion.SLIDE_CARD_DELAY*float(i),Motion.SLIDE_SPAN)
  card.get_node("RestraintFrameArt").position=Vector2(card.get_meta("slide_from",Vector2.ZERO))*(1.0-Motion.ease_out((slide-start)/Motion.SLIDE_SECONDS))

# Seconds into the frame `id`'s entrance (INF once it has been settled, or never ran): the one
# reading of the entrance clock, taken by the frame art and its leader alike.
func _enter_own(id) -> float:
 return _clock-float(_delay.get(id,0.0)) if _entering else INF

# Seconds since the overlay opened (INF when none is open): the one reading of the slide clock.
func _slide_elapsed() -> float:
 return _clock-_slide_from if _slide_from>=0.0 else INF

# Drawn share of a frame's leader during the entrance (1 at rest).
func _reveal(id) -> float:
 if not _entering: return 1.0
 return Motion.ease_out(_enter_own(id)/Motion.ENTER_LEADER)

# Overlay dim strength (1 at rest). Leaving, the node's own fade already covers the dim, so it is
# divided out: on screen the dim goes by its own curve alone, never by the product of the two.
func _dim() -> float:
 if _leave_at>=0.0:
  if modulate.a<=0.0: return 0.0
  return (1.0-Motion.ease_out((_leave_at-(Motion.LEAVE_SECONDS-Motion.DIM_OUT))/Motion.DIM_OUT))/modulate.a
 if _slide_from<0.0: return 1.0
 return Motion.ease_out(_slide_elapsed()/Motion.DIM_FADE)

# The first `share` of a polyline by length (its last point is where that share ends).
static func _leader_part(points: PackedVector2Array, share: float) -> PackedVector2Array:
 var total=0.0
 for i in range(1,points.size()): total+=points[i-1].distance_to(points[i])
 var left=total*clampf(share,0.0,1.0)
 var out=PackedVector2Array([points[0]])
 for i in range(1,points.size()):
  var step=points[i-1].distance_to(points[i])
  if step>=left:
   out.append(points[i-1].lerp(points[i],left/step if step>0.0 else 1.0));return out
  out.append(points[i]);left-=step
 return out
