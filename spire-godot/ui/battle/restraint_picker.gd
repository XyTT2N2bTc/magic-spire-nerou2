extends Control
# Restraint picker (docs/spec/release-interface.md「脱缚选择界面」): the body overlay's derived
# mode `restraint` for a source that aims at restraints. Presenter only: the frames (one per
# restraint on the body, one per end for a link, each with its row from release_offers or none;
# `target` is the physical id, `link` the link id or "", `grade` clears|open|blocked (a clears
# frame glows) or view, `tier` the tightness tier, `host` the frame a covered piece stacks behind or
# ""), the refusal reader, the card builder, the choose / dismiss callbacks and the touch-hold probe
# come from ui/main.gd::_body_overlay_sync, the only writer of this node. It never reads target queries, the
# router, core or data, and never submits by itself: a selectable frame calls `choose` with its
# row; gray frames only show their reason.
#
# A look-only source (every frame's grade is `view`, the data carries `plate`) shares all of this and
# differs in four places: no frame is gray whatever its row says, a locked piece wears a lock badge and
# target rings show only with the focus; a press on a frame pins its detail card
# (ui/battle/restraint_detail.gd, at most one, `pinned`, written only by `_set_pinned`) or takes it
# away, and only the card's own keys call `choose` or `cast`; the played card's corner holds the
# overview plate `card_fn` builds (ui/battle/restraint_summary.gd), whose region lines are the page tabs
# when it pages; and the keyboard walk goes on through the card's keys and over the page ends. The
# card follows its piece on every sync and goes away with it, never taking the picker along.
#
# The show of what the enemies changed (the data carries `show`) draws the same look-only frames as a picture
# that moves by itself: no control of it takes the pointer or the focus, nothing opens, pins or chooses, and
# its own clock stands still. The owner of the clock calls `play` with a moment of it, and everything on the page is
# drawn from that moment alone, so a rebuild in between, a skipped frame or a jump cannot leave it half way. The
# layout is made once per page from the frames after the change and those of the pieces that left; only the look of a
# frame says what was before. `show`: pages, rest and counts (ui/battle/restraint_changes.gd::on_show), bind, `still`
# (reduced motion: one picture holding both sides, for the same time) and `at`, the moment to build at.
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
const Detail=preload("res://ui/battle/restraint_detail.gd")
const RestraintChanges=preload("res://ui/battle/restraint_changes.gd")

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
# Lock badge of a look-only frame (desktop / coarse): scale of the one lock icon, LOCK_SIZE at scale 1.
const LOCK_SCALE={false:0.62,true:0.8}
const LOCK_SIZE=Vector2(26,28)
# The detail card stands this far off its frame.
const DETAIL_GAP=12.0

var focus_id=""
# The frame chosen by the last selectable press (read by leave for the stroke that runs back);
# "" until then.
var chosen=""
# The leave after a submit: its tween, and how far it has run in seconds (-1 before it).
var _leaving: Tween=null
var _leave_at=-1.0
var hover_id=""
var page=""
# Look-only source: the frame whose detail card is pinned, or "" (see _set_pinned), and that card.
var pinned=""
var _detail: Control=null
# Corner rect of the played card or the overview plate as the last build laid it out.
var _card_rect=Rect2()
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
# Parts with a shown frame that is not gray (their rings are not tinted), written only by _build. Valid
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
# The show: the moment on display in seconds, what each shown frame of the page tells (_mark), when it starts
# inside the changes, how long those run, and the moment its leaders were last drawn at.
var _at=0.0
var _marks: Dictionary={}
var _starts: Dictionary={}
var _span=0.0
var _lines_at=-1.0

func configure(ui, data: Dictionary) -> void:
 _data=data;_ui=ui
 _motion=not bool(data.get("reduced_motion",false)) and not _showing()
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
   # A full render builds a new picker: the host hands back the page and the card it showed.
   page=String(data.get("page",""));pinned=String(data.get("pinned",""))
   if _showing(): _at=float(data.show.at);page=_due_page()
  _build(ui)
  # Stored after the build: paging can land on another page than the one asked for (a first opening
  # asks for ""), and the next sync of the same content must match the page shown.
  _key=_layout_key()
  # A rebuild re-applies the focus as a move, so a focused stack reopens its overlay, its slide going
  # on where it was.
  if _host_of.has(focus_id) or _layout.get("stacks",{}).has(focus_id):
   var kept=focus_id;focus_id="";_set_focus(kept,false)
   if host!="" and expanded==host: _slide_from=slide
  if _looking(): _data.page_shown.call(page)
 else:
  _update_values()
 if _showing():
  _draw_show();return
 if focus_id=="" or not _has(focus_id): _set_focus(String(data.get("focus","")),false)
 _refresh_detail()
 _apply_motion()

# Whether the source only looks (see the header).
func _looking() -> bool:
 return bool(_data.get("plate",false))

func _showing() -> bool:
 return not _data.get("show",{}).is_empty()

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

# The one kind judgment of a frame: a look-only one view, no row refused, a valid row open,
# otherwise blocked.
static func _kind_of(f: Dictionary) -> String:
 if String(f.get("grade",""))=="view": return "view"
 var row: Dictionary=f.get("row",{})
 if row.is_empty(): return "refused"
 return "open" if bool(row.valid) else "blocked"

# Whether a kind is drawn gray; what can be looked at never is.
static func _gray(kind: String) -> bool:
 return kind in ["refused","blocked"]

# One step of the keyboard walk over _stops, round at the ends; a look-only picker with pages turns
# to the next one there instead, so a walk meets every piece once.
func cycle(direction: int) -> void:
 var stops=_stops()
 if stops.is_empty(): return
 var index=stops.find([focus_id,_focused_key()])
 var next=index+direction if index>=0 else (0 if direction>0 else stops.size()-1)
 if (next<0 or next>=stops.size()) and _looking() and _layout.pages.size()>1:
  turn(String(_layout.pages[posmod(_layout.pages.find(page)+direction,_layout.pages.size())]))
  stops=_stops()
  next=0 if direction>0 else stops.size()-1
 var stop: Array=stops[posmod(next,stops.size())]
 if stop[1]!=null: stop[1].grab_focus()
 else: _set_focus(stop[0],true)

# The pieces a walk meets: focus_order, whose stacked pieces join while their overlay is open. Looking, every
# piece of the page on show once, both ways: stacked ones always, and a link end only on its own
# region's page (a link across two regions is drawn on both).
func _walk() -> Array:
 if not _looking(): return focus_order()
 var ids=[]
 for id in _layout.get("order",[]):
  for piece in [id]+_layout.stacks.get(id,[]):
   if _layout.pages.size()<=1 or String(_frame(piece).region)==page: ids.append(piece)
 return ids

# Keyboard stops in walking order: [frame id, null] for each piece of _walk, and right after the
# pinned one [its id, key] for each usable key of its detail card.
func _stops() -> Array:
 var out=[]
 for id in _walk():
  out.append([id,null])
  if id==pinned and _detail!=null:
   for key in _detail.keys(): out.append([id,key])
 return out

# The detail card's key that holds the keyboard focus, or null.
func _focused_key() -> Variant:
 var owner=get_viewport().gui_get_focus_owner() if _detail!=null else null
 return owner if owner!=null and owner in _detail.keys() else null

# Shows another region page (its tab, or a walk past the page end).
func turn(region: String) -> void:
 page=region;_key=[];configure(_ui,_data)

# Space / Enter: a selectable focused frame chooses; a gray one only shows its reason; a look-only
# one pins or unpins its card, whose focused key is pressed instead.
func confirm() -> void:
 var key=_focused_key()
 if key!=null:
  key.pressed.emit();return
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
 _detail=null
 _frames.clear();_values.clear();_cards.clear();_host_of.clear();_open_parts.clear()
 # Gaps follow ui/battle/battle_metrics.gd::tokens (x1.5 under the coarse grain).
 var coarse=bool(ui.battle_regions.get("coarse",false))
 var grain=1.5 if coarse else 1.0
 _tokens={"hit":float(ui.battle_regions.get("hit",56)),"gap_s":float(roundi(4*grain)),"gap_m":float(roundi(8*grain)),"gap_l":float(roundi(16*grain)),"coarse":coarse,"regions":_data.get("region_names",{}).keys(),"plate":_looking() or _showing()}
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
  if _showing() and page!="" and not _data.show.pages[page].has(f.id): continue
  var anchor: Vector2=rect.get_center()
  if anchors.has(f.part): anchor=rect.position+anchors[f.part]
  items.append({"id":f.id,"part":f.part,"region":f.region,"anchor":anchor,"grade":String(f.get("grade","open")),"link":String(f.get("link","")),"host":String(f.get("host",""))})
 _card_rect=Layout.plate_rect(_tokens) if bool(_tokens.plate) else Layout.card_rect(_tokens,_data.card_size)
 _layout=Layout.layout(items,rect,_card_rect,_tokens,page,_data.get("avoid",[]))
 if not _showing(): page=String(_layout.page)
 if _looking(): _card_rect=Layout.plate_rect(_tokens,_layout.pages.size())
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
 var card=_show_plate() if _showing() else _data.card_fn.call(self,_card_rect)
 if _showing(): pass
 elif _looking():
  # The plate is no way back: its keys and tabs act, and a right click anywhere on it leaves.
  for node in [card]+card.find_children("*","Button",true,false): _exit_on_right(node)
 else:
  var card_button=Button.new();card_button.name="RestraintPickCard";card_button.flat=true
  card_button.position=_card_rect.position;card_button.size=_card_rect.size
  for style in ["normal","hover","pressed","focus"]: card_button.add_theme_stylebox_override(style,StyleBoxEmpty.new())
  card_button.pressed.connect(func():_data.dismiss.call())
  _exit_on_right(card_button)
  add_child(card_button)
  if card is Control: card.mouse_filter=Control.MOUSE_FILTER_IGNORE
  if _layout.pages.size()>1:
   # Region tabs stand in a column under the played card: card wide, one hit tall.
   var tabs=VBoxContainer.new();tabs.name="RestraintRegions";tabs.position=Vector2(_card_rect.position.x,_card_rect.end.y+_tokens.gap_m)
   tabs.add_theme_constant_override("separation",int(_tokens.gap_m))
   add_child(tabs)
   for region in _layout.pages:
    var tab=region_tab(String(region),_card_rect.size.x)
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
  if not _gray(frame_kind(frame_id)): _open_parts[String(_frame(frame_id).part)]=true
 if _showing(): _stage_show()
 _apply_focus()

# Region pages of the last build ([] on one screen), and the tab of one of them, `width` wide and a hit
# tall: the one look and press of a page tab, in the column under a played card and on the plate.
func pages() -> Array:
 return _layout.get("pages",[])

func region_tab(region: String, width: float) -> Button:
 var tab=_ui._button(String(_data.region_names.get(region,region)),func():turn(region))
 # The page on show wears the pressed look, the body overlay's look for its region tab on show.
 BodyOverlay.style_region_tab(tab,region==page)
 # The column under a played card takes its width from the tabs; on the plate a tab fills its line.
 tab.name="RestraintRegion_"+region;tab.custom_minimum_size=Vector2(0.0 if _looking() else width,_tokens.hit)
 # A translated caption can be longer than the tab: it steps its size down to fit, never widening the plate.
 tab.clip_text=true
 tab.resized.connect(func():tab.add_theme_font_size_override("font_size",Palette.fit_font_size(tab.get_theme_font("font"),tab.text,tab.size.x-tab.get_theme_stylebox("normal").get_minimum_size().x,FONT_BODY,_ui.BUTTON_FONT_FLOOR)))
 return tab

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
 stroke.line_width=_line;stroke.radius=float(RADIUS[bool(_tokens.coarse)]);stroke.blocked=_gray(kind)
 _place_stroke(stroke,f,slot,drawn)
 art.add_child(stroke)
 var label=_ui._label(String(f.name),FONT_BODY,Palette.color(&"text.muted" if _gray(kind) else &"text.body"))
 label.name="RestraintFrameName"
 label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;label.max_lines_visible=2
 label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;label.clip_text=true
 label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 label.mouse_filter=Control.MOUSE_FILTER_IGNORE
 art.add_child(label)
 _dress_lock(art,f,Rect2(drawn.position-slot.position,drawn.size))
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

# The lock badge of a look-only frame over a locked piece, in the front frame's top left corner (the
# other sources say it in the frame's detail), then the name placed beside it. Rebuilt whole with the
# frame and when the lock changes.
func _dress_lock(art: Control, f: Dictionary, front: Rect2) -> void:
 var old=art.get_node_or_null("RestraintFrameLock")
 if old!=null: art.remove_child(old);old.queue_free()
 if _locked_view(f):
  _ui._equipment_lock(art,true,String(f.target),true)
  var badge=art.get_child(-1);badge.name="RestraintFrameLock";badge.size=LOCK_SIZE
  badge.scale=Vector2.ONE*float(LOCK_SCALE[bool(_tokens.coarse)]);badge.position=front.position+Vector2(_line,_line)
 _place_name(art.get_node("RestraintFrameName"),front,Rect2(),_lock_lead(f))

# A piece unlocked in the show wears its badge until the badge has left.
static func _locked_view(f: Dictionary) -> bool:
 return _kind_of(f)=="view" and (bool(f.get("piece",{}).get("locked",false)) or RestraintChanges.told(f)=="unlock")

# How far a frame's lock badge reaches in from its left edge, 0 without one.
func _lock_lead(f: Dictionary) -> float:
 return _line*1.5+LOCK_SIZE.x*float(LOCK_SCALE[bool(_tokens.coarse)]) if _locked_view(f) else 0.0

# The name area inside the drawn frame: both sides inset by two stroke widths plus a third of the
# corner radius; with `clear` (a stack's "+n" tag, in the same space) both insets grow until the
# area's right edge stands COUNT_GAP line widths left of the tag, and with `lead` (a lock badge) until
# its left edge stands past it, so the name stays centred. The text is the full name, laid out by
# wrap_name.
func _place_name(label: Label, drawn: Rect2, clear: Rect2=Rect2(), lead: float=0.0) -> void:
 var inset=maxf(lead,_line*2.0+float(RADIUS[bool(_tokens.coarse)])/3.0)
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
 var gray=_gray(frame_kind(id))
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
 _place_name(art.get_node("RestraintFrameName"),front,box,_lock_lead(_frame(id)))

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
 return value_key(_frame(id))+[_stack_tier(id),_locked_view(_frame(id))]

# The one right-click exit of the picker's buttons (frames, cards, the played card, region tabs, the
# overview plate, the detail card): a button takes the right release itself, so each one forwards it
# to `dismiss`, the same exit as a right click on the dim layer. A touch hold arrives as a right
# press/release pair: on a frame with a stack it opens the overlay (with the frame's details); only a
# real right click exits.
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
  _dress_lock(button.get_node("RestraintFrameArt"),f,Rect2(Rect2(_layout.drawn[id]).position-Rect2(_layout.frames[id]).position,Rect2(_layout.drawn[id]).size))
  _dress_stack(id)

func _entry(id: String) -> Dictionary:
 var f=_frame(id)
 var row: Dictionary=f.get("row",{})
 var detail=""
 if row.is_empty(): detail=_refusal(f)
 elif bool(row.valid):
  detail=String(row.label)+" · "+str(row.cost)+"能量"
  # A release row's numeric before/after replaces the default formula text.
  var headline=String(row.get("release_preview",{}).get("headline",""))
  if headline!="": detail+="\n"+headline
 else: detail=String(row.reason)
 return {"label":String(f.get("name","")),"detail":detail,"place":_hint_place.bind(id)}

# Why a frame has no row, "" when nothing says so. A link end is its own frame: its reason is the
# refusal for that end's slot (target_refusals ends=true, keyed by the core spelling handed in as
# end_key), the plain id entry when the whole link has no row.
func _refusal(f: Dictionary) -> String:
 var target=String(f.get("target",f.get("id","")))
 var hit: Dictionary=_refusals.get(target,{})
 if String(f.get("link",""))!="":
  for slot in f.get("slots",[]):
   hit=_refusals.get(_data.end_key.call(target,String(slot)),hit)
 return String(hit.get("reason",""))

# The hover panel's `place`: a frame's own, and clear of the pinned detail card as well.
func _hint_place(id: String) -> Dictionary:
 var out=_detail_place(id)
 if _detail!=null and not out.is_empty(): out.cards.append(_detail.get_rect())
 return out

# Where a panel about frame or card `id` may stand, for the hover panel (_hint_place, bound to `id` in
# _entry and called when the panel is placed: ui/main.gd::_position_term) and the pinned detail card,
# both ranked by ui/battle/callout_layout.gd::detail_place: canvas
# rects of the layout, never the floating art, one key per kind: `side` the frame's own, away from
# the portrait; `rings` the ring of its frame's part at the widest pulse (with its soft edge); `paths`
# the frame's whole leader (a stacked card takes its host frame's), measured inside the place grown
# by the flow dots (`pad`); `cards` the open overlay's cards other than `id` (its window when it
# scrolls); `region` the open overlay's stay area (absent when none is open); `last` the played
# card or the overview plate. Empty when `id`'s frame is not laid out. No facts, no layout call.
func _detail_place(id: String) -> Dictionary:
 var host=String(_host_of.get(id,id))
 if not _layout.get("frames",{}).has(host): return {}
 var part=String(_frame(host).part)
 var rings=[]
 if _layout.rings.has(part):
  var radius=_ring_radius(1.0+PULSE_DEPTH)+_line*0.5
  rings.append(Rect2(Vector2(_layout.rings[part])-Vector2(radius,radius),Vector2(radius,radius)*2.0))
 var out={"side":String(_layout.side[host]),"rings":rings,"cards":[],"paths":[PackedVector2Array(_layout.leaders[host])],"pad":_line*1.5,"last":[_card_rect]}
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
 if frame_kind(id)=="view":
  _toggle_pin(id);return
 if frame_kind(id)=="open":
  _submit(id);return
 _set_focus(id,true)
 DetailHint.open(_node(id))

# The one way a frame's row leaves the picker: a selectable frame, or the release key of a detail card.
func _submit(id: String) -> void:
 chosen=id
 _data.choose.call(_frame(id).row)

# A press on a look-only frame: its detail card, or away with it when it is already there.
func _toggle_pin(id: String) -> void:
 if pinned==id:
  _set_pinned("");return
 _set_focus(id,true)
 _set_pinned(id)
 # The card says everything the hover panel does.
 DetailHint.close(_node(id))

# The one writer of `pinned` after the first build; the host keeps a copy for the next full render.
func _set_pinned(id: String) -> void:
 pinned=id if _has(id) else ""
 _data.pin_changed.call(pinned)
 _refresh_detail()

func unpin() -> void:
 _set_pinned("")

# The card in step with its piece, on every pin and sync: built, changed in place, moved only when its
# size changed, or taken away when the piece is gone (the picker stays).
func _refresh_detail() -> void:
 if pinned!="" and not _has(pinned):
  _set_pinned("");return
 if pinned=="":
  if _detail!=null: remove_child(_detail);_detail.queue_free();_detail=null
  return
 var fresh=_detail==null
 if fresh:
  _detail=Detail.new();add_child(_detail)
  _detail.release=func():_submit(pinned)
  _detail.cast=func():_data.cast.call(pinned)
  _exit_on_right(_detail)
 var f=_frame(pinned)
 var before=_detail.size
 var changed=_detail.configure(_ui,{"name":f.name,"places":f.get("places",[]),"piece":f.get("piece",{}),"row":f.row,"reason":_refusal(f) if f.row.is_empty() else "","fire":f.get("fire",{}),"number":_data.number,"hit":_tokens.hit,"coarse":_tokens.coarse})
 if changed:
  for key in _detail.find_children("*","Button",true,false): _exit_on_right(key)
 if fresh or _detail.size!=before: _place_detail()

# Beside its frame (a stacked piece: its card while that overlay is open, else its host frame), on top
# of everything and right of the overview plate, whose keys and lines stay in reach.
func _place_detail() -> void:
 var node=_node(pinned) if _node(pinned)!=null else _node(String(_host_of.get(pinned,"")))
 var anchor=Rect2(get_global_transform().affine_inverse()*node.global_position,node.size)
 var edge=float(_tokens.gap_l)
 var room=Rect2(Vector2.ZERO,Layout.CANVAS).grow(-edge).grow_side(SIDE_LEFT,-_card_rect.end.x)
 _detail.position=Layout.detail_place(anchor,_detail.size,_detail_place(pinned),room,DETAIL_GAP)
 move_child(_detail,-1)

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
 # The pinned card stays on top, and off the stacked pieces that just came out.
 if _detail!=null:
  if _detail.get_rect().intersects(geometry.stay): _place_detail()
  move_child(_detail,-1)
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
 if _showing(): return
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
  # The pinned detail card belongs to whatever is open under it: it neither closes nor opens one.
  var on_detail=_detail!=null and _detail.get_rect().has_point(point)
  if expanded!="" and not on_detail and not Rect2(_layout.expand[expanded].stay).grow(0.5).has_point(point):
   _pointer_close(get_node("RestraintExpand"))
   if press: _swallow_frame=Engine.get_process_frames();get_viewport().set_input_as_handled();return
  if move and expanded=="" and not on_detail:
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
# link's two end frames are joined by its connector at LEADER_ALPHA. A look-only picker draws the rings
# of lit parts only.
func _draw_rings(layer: Control, ids: Array, deep: bool) -> void:
 var base=Palette.color(&"accent.primary")
 var gray=Stroke.frame_colours(true).edge
 var hit=float(_tokens.hit)
 var lit={}
 for id in [focus_id,hover_id]+(ids if deep else []):
  if _layout.get("frames",{}).has(id): lit[String(_frame(id).part)]=true
 for id in _marks:
  if _own(id)>=0.0: lit[String(_frame(id).part)]=true
 var parts={}
 for id in ids:
  var f=_frame(id)
  var focus=deep or id==focus_id or id==hover_id or (_marks.has(id) and _own(id)>=0.0)
  var hue=gray if _gray(_kind_of(f)) else base
  var color=Color(hue.r,hue.g,hue.b,(LEADER_ALPHA_FOCUS if focus else LEADER_ALPHA)*_presence(id))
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
   var run=PackedVector2Array(_layout.links[link]);var end=_link_end(link)
   # In the show a new link grows as its two leaders do; the entrance draws the connector whole.
   if _showing() and _reveal(end)<1.0: run=_leader_part(run,_reveal(end))
   if run.size()>=2: layer.draw_polyline(run,Color(base.r,base.g,base.b,LEADER_ALPHA*_presence(end)),_line)
 var indices=PackedInt32Array()
 for i in RING_SEGMENTS:
  var a=i*4;var b=((i+1)%RING_SEGMENTS)*4
  for k in 3: indices.append_array([a+k,a+k+1,b+k+1,a+k,b+k+1,b+k])
 for part in _layout.get("rings",{}):
  if not parts.has(part) or ((_looking() or _showing()) and not lit.has(part)): continue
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
 # Motion stops at its end state (floating stays where it is). A pinned card said what was; it goes.
 _settle();set_process(false)
 if _detail!=null: remove_child(_detail);_detail.queue_free();_detail=null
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
 if _showing(): return _own(id) if RestraintChanges.told(_frame(id))=="new" else INF
 return _clock-float(_delay.get(id,0.0)) if _entering else INF

# Seconds since the overlay opened (INF when none is open): the one reading of the slide clock.
func _slide_elapsed() -> float:
 return _clock-_slide_from if _slide_from>=0.0 else INF

# Drawn share of a frame's leader during the entrance (1 at rest).
func _reveal(id) -> float:
 if not _entering and not _showing(): return 1.0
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

# --- The show (see the header). ---

# What a change is called on its frame and on the plate; a new piece that only raises a "+n" is stacked.
const CHANGE_WORDS={"new":"新增","stack":"叠加","lock":"上锁","unlock":"开锁","tighten":"加固","loosen":"松开","gone":"移除"}
# Tag of a changed frame: on its top edge, TAG_RISE of its height above it, TAG_INSET line widths in from the
# frame's left edge and never wider than the frame; a longer text is set smaller, as a button's.
const TAG_RISE=0.8
const TAG_INSET=4.0
const TAG_PAD=5.0

func _word(how: String) -> String:
 return _ui._text("ui.battle.restraint.change."+how,CHANGE_WORDS[how])

# Shows the moment `at`, in seconds of a standard enemy step.
func play(at: float) -> void:
 _at=at
 if _due_page()!=page: turn(_due_page());return
 _draw_show()

func show_seconds() -> float:
 return Motion.change_seconds(_marks.size(),_span,_data.show.pages.size())

# How far the capture bar is on its way, 0..1.
func bind_share() -> float:
 return 1.0 if bool(_data.show.still) else Motion.ease_out((_at-Motion.CHANGE_IN-Motion.CHANGE_BEFORE)/Motion.CHANGE_STEP)

func _due_page() -> String:
 var pages: Array=_data.show.pages.keys()
 return String(pages[Motion.change_page(_at,pages.size())]) if not pages.is_empty() else ""

# What the shown frame `id` tells: {how, text}, {} when neither it nor a piece stacked behind it changed. The
# heaviest change is told; one of a stacked piece names it, since its own frame is out of sight.
func _mark(id: String) -> Dictionary:
 var inside={}
 for piece in _layout.stacks.get(id,[]): inside[RestraintChanges.told(_frame(piece))]=inside.get(RestraintChanges.told(_frame(piece)),[])+[_ui.localization.piece(String(_frame(piece).name))]
 for how in CHANGE_WORDS:
  if RestraintChanges.told(_frame(id))==how: return {"how":how,"text":_ui.localization.keep(_word(how))}
  if inside.has(how): return {"how":how,"text":_ui.localization.keep(_word(RestraintChanges.called(how,true)))+" · "+_ui._kept("ui.feed.join","、").join(inside[how])}
 return {}

# Number of pieces stacked behind `id` that were not there before the change.
func _fresh(id: String) -> int:
 return _layout.stacks.get(id,[]).filter(func(piece):return RestraintChanges.told(_frame(piece))=="new").size()

# Once per build of a page: what each frame tells, its tag and its start. What leaves goes first and what takes its
# place on the same part waits until it is gone; the rest follow in the order of the frames.
func _stage_show() -> void:
 mouse_behavior_recursive=Control.MOUSE_BEHAVIOR_DISABLED;focus_behavior_recursive=Control.FOCUS_BEHAVIOR_DISABLED
 _marks.clear();_starts.clear();_lines_at=-1.0
 for id in _layout.order:
  var mark=_mark(id)
  if mark.is_empty(): continue
  _marks[id]=mark;_hang_tag(id,mark.text)
 var out=_marks.keys().filter(func(id):return _marks[id].how=="gone")
 var left={}
 for id in out: left[_frame(id).part]=true
 var order=out+_marks.keys().filter(func(id):return _marks[id].how!="gone")
 var swapped=order.filter(func(id):return _marks[id].how=="new" and left.has(_frame(id).part))
 _span=Motion.change_span(order.size(),not swapped.is_empty())
 if _data.show.pages.size()>1: _span=Motion.CHANGE_SPAN_MIN
 var last=_span-Motion.CHANGE_STEP
 for i in order.size(): _starts[order[i]]=last*float(i)/float(maxi(1,order.size()-1))
 for id in swapped:
  _starts[id]=last
  for other in out:
   if _frame(other).part==_frame(id).part: _starts[other]=0.0

# Seconds into the change of frame `id` (below 0 before it, INF for reduced motion, which is at the end of
# every change from the first picture on).
func _own(id) -> float:
 if bool(_data.show.still): return INF
 return Motion.change_into(_at,_data.show.pages.size())-float(_starts.get(id,0.0))

# How much of a shown frame and its lines is there (1 outside the show): what did not change goes back, what left
# goes once its stroke is empty.
func _presence(id) -> float:
 if not _showing(): return 1.0
 var still=bool(_data.show.still)
 if not _marks.has(id): return Motion.CHANGE_DIM if still else lerpf(1.0,Motion.CHANGE_DIM,Motion.ease_out((_at-Motion.CHANGE_IN)/Motion.CHANGE_BEFORE))
 if RestraintChanges.told(_frame(id))!="gone": return 1.0
 return Motion.CHANGE_GHOST if still else 1.0-Motion.ease_out(_own(id)/Motion.CHANGE_STEP*2.0-1.0)

func _link_end(link: String) -> String:
 for id in _frames:
  if String(_frame(id).link)==link: return id
 return ""

# Everything on the page at the moment `_at`; what stands still is not drawn again.
func _draw_show() -> void:
 var still=bool(_data.show.still);var total=show_seconds()
 modulate.a=1.0 if still else Motion.ease_out(_at/Motion.CHANGE_IN)*(1.0-Motion.ease_out((_at-total+Motion.CHANGE_OUT)/Motion.CHANGE_OUT))
 _apply_motion()
 for id in _frames: _draw_change(String(id),still)
 var into=clampf(Motion.change_into(_at,_data.show.pages.size()),-Motion.CHANGE_BEFORE,_span)
 if into!=_lines_at:
  _lines_at=into
  get_node("RestraintRings").queue_redraw()

func _draw_change(id: String, still: bool) -> void:
 var f=_frame(id);var change: Dictionary=f.get("change",{});var how=RestraintChanges.told(f)
 var button: Control=_frames[id];var art: Control=button.get_node("RestraintFrameArt");var stroke=_stroke(button)
 var presence=_presence(id)
 if art.modulate.a!=presence: art.modulate.a=presence
 var own=_own(id);var begun=_marks.has(id) and own>=0.0
 var share=Motion.ease_out(own/Motion.CHANGE_STEP)
 if not change.is_empty() and how!="new" and float(f.maximum)>0.0:
  var from=Stroke.ratio_of(float(change.from.durability),float(change.from.maximum))
  var to=0.0
  if how=="gone": share=Motion.ease_out(own/Motion.CHANGE_STEP*2.0)
  else: to=Stroke.ratio_of(float(change.to.durability),float(change.to.maximum))
  # What left keeps its old length in a still picture: it is not there to show a new one.
  var ratio=from if still and how=="gone" else lerpf(from,to,share)
  var trace=from if begun and how in ["tighten","loosen"] else -1.0
  if stroke.ratio!=ratio or stroke.trace!=trace: stroke.ratio=ratio;stroke.trace=trace;stroke.queue_redraw()
 if stroke.focused!=begun: stroke.focused=begun;stroke.queue_redraw()
 var tag=button.get_node_or_null("RestraintChangeTag")
 if tag!=null: tag.modulate.a=1.0 if still else Motion.ease_out(own/Motion.ENTER_LEADER)
 if how in ["lock","unlock"]:
  var badge=art.get_node("RestraintFrameLock")
  if not badge.has_meta("place"): badge.set_meta("place",badge.position)
  # A lock drops shut on the frame, an opened one lifts off it and is gone.
  var on=share if how=="lock" else 1.0-share
  badge.modulate.a=Motion.CHANGE_GHOST if still and how=="unlock" else on
  badge.position=Vector2(badge.get_meta("place"))-Vector2(0.0,Motion.CHANGE_LOCK_DROP*(1.0-on))
 var fresh=_fresh(id)
 if fresh==0: return
 var count: int=_layout.stacks[id].size()-(0 if begun else fresh)
 var number: Control=art.get_node("RestraintStackCount");var digits: Label=number.get_node("RestraintStackDigits")
 number.visible=count>0;art.get_node("RestraintStack").visible=count>0
 _ui.localization.write(digits,&"text",_ui.localization.keep("+%d" % count))
 number.pivot_offset=number.size/2.0
 number.scale=Vector2.ONE*(lerpf(Motion.CHANGE_COUNT_JUMP,1.0,share) if begun else 1.0)

# The tag of a changed frame, on the button and not in its art: it stays when the frame of a piece that left is gone.
func _hang_tag(id: String, text: String) -> void:
 var front: Rect2=_layout.drawn[id];front.position-=Rect2(_layout.frames[id]).position
 var tag=PanelContainer.new();tag.name="RestraintChangeTag";tag.mouse_filter=Control.MOUSE_FILTER_IGNORE;tag.z_index=1
 var style=Stroke.box(Palette.color(&"restraint_pick.count_bg"),Palette.color(&"accent.focus"),_line*COUNT_PAD_Y,_line)
 style.content_margin_left=TAG_PAD;style.content_margin_right=TAG_PAD
 tag.add_theme_stylebox_override("panel",style)
 var label=_ui._label(text,FONT_BODY,Palette.color(&"accent.focus"));label.name="RestraintChangeWord"
 label.autowrap_mode=TextServer.AUTOWRAP_OFF;tag.add_child(label);_frames[id].add_child(tag)
 var room=front.size.x-_line*TAG_INSET*2.0
 label.add_theme_font_size_override("font_size",Palette.fit_font_size(label.get_theme_font("font"),label.text,room-TAG_PAD*2.0,FONT_BODY,_ui.BUTTON_FONT_FLOOR))
 var wanted=tag.get_combined_minimum_size()
 if wanted.x>room: label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;label.clip_text=true
 tag.size=Vector2(minf(wanted.x,room),wanted.y)
 tag.position=front.position+Vector2(_line*TAG_INSET,-wanted.y*TAG_RISE)

# The plate of the show in the played card's corner: what changed, one line per kind and the pieces not drawn.
func _show_plate() -> Control:
 var show: Dictionary=_data.show
 var plate=PanelContainer.new();plate.name="RestraintChangePlate";plate.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var frame=Palette.surface();frame.set_content_margin_all(_tokens.gap_m);plate.add_theme_stylebox_override("panel",frame)
 var column=VBoxContainer.new();column.add_theme_constant_override("separation",int(_tokens.gap_s));plate.add_child(column)
 var line=func(node: String, text: String, token: StringName) -> void:
  var label=_ui._label(text,FONT_BODY,Palette.color(token));label.name=node;column.add_child(label)
 line.call("RestraintChangeTitle",_ui._kept("ui.battle.restraint.change.title","拘束变化"),&"accent.primary")
 for how in CHANGE_WORDS:
  if show.counts.has(how): line.call("RestraintChangeLine_"+how,_ui._kept("ui.battle.restraint.change.line","{how} {count} 件",{"how":_word(how),"count":show.counts[how]}),&"text.body")
 if not show.bind.is_empty(): line.call("RestraintChangeLine_bind",_ui._kept("ui.battle.restraint.change.bind","捕缚 ＋{amount}",{"amount":_data.number.call(float(show.bind.to)-float(show.bind.from))}),&"state.danger")
 if int(show.rest)>0: line.call("RestraintChangeRest",_ui._kept("ui.battle.restraint.change.rest","其余 {count} 件未变",{"count":show.rest}),&"text.muted")
 add_child(plate)
 plate.position=_card_rect.position;plate.size=Vector2(_card_rect.size.x,0.0)
 return plate
