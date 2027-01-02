extends Control
const Palette=preload("res://ui/visual_theme.gd")
const RadialLayout=preload("res://ui/battle/radial_layout.gd")
const ActionIcons=preload("res://ui/battle/action_icons.gd")
const DetailHint=preload("res://ui/battle/detail_hint.gd")
const DropTarget=preload("res://ui/drop_target.gd")
const Motion=preload("res://ui/battle/battle_motion.gd")
const MotionTrail=preload("res://ui/battle/motion_trail.gd")
# Radial action tree presenter (docs/spec/release-interface.md「行动轮盘」): the orb, the category ring,
# the leaf ring and the links between them. ui/main.gd owns every state field and every row; it hands in
# geometry, words, leaves and callbacks, and this node only places, draws and reports presses. No View,
# no TargetQueries, no command_router, no key table, no core, no data: a leaf stays opaque here.
#
# Leaves come in groups, one per page section that owns them (`configure` takes the "actions" group,
# `set_group` any other), so a section replaces its own leaves only. A control is rebuilt only when what
# it shows changed; its details and its drag payload are read from the newest leaf every time.
#
# Every control stands at its final place from the frame it exists; opening, unfolding and folding only
# move the drawing (`play`), so the pointer, the focus and the details never wait for the picture. Any
# later input lands the whole motion first (_finish) and is then judged on the landed tree. Once landed,
# the icons of usable nodes float and the node pointed at grows (`_stir`); that too is only drawn.
#
# The page under the open tree is dimmed. The dim is ui/main.gd's layer: this node tells how far it is
# in (`shade`) and calls `shaded` whenever that changed.
#
# leaf: id (node name), category (key of radial_layout.gd::ANGLES), icon (action_icons.gd kind), text,
# cost (null = no badge), usable, entry (Callable -> {label, detail}), payload (drag data, {} = no drag),
# drag_label. Every other key belongs to ui/main.gd.
const ORB="ActionMenuButton"
const CAPTION="ActionCaption"
const RELEASE="ManualRelease"
const CATEGORY="ActionCategory_"
# Order of the groups inside one category: posture and wall leaves stand before breath and preparation.
const GROUPS=["posture","actions"]
# Name strip under a node (radial_layout.gd::name_rect): smallest font, and the room the words leave to
# either end of the strip.
const FONT_FLOOR=12
const NAME_PAD=3.0
# Dashes of the ring left at the orb's closed place while it travels.
const HOME_DASHES=12
# Segments of a motion and their lengths; the numbers are battle_motion.gd's.
const SEGMENTS={"orb":Motion.TREE_MOVE,"inner":Motion.TREE_INNER,"outer":Motion.TREE_OUTER}

# on_leaf(leaf, version), on_category(id), on_orb(), dismiss(fade), blocked() -> bool (a modal, a drawer
# or a takeover owns the input), reduced() -> bool (the reduced-motion preference, read at every step so
# turning it on lands a motion under way and stills the icons), picked() -> Control (what a finger has
# selected, a node of the tree or not, or null; the host calls `repick` when the answer changed),
# label(text, size, colour) -> Label, shaded() (`shade` changed).
var on_leaf: Callable
var on_category: Callable
var on_orb: Callable
var dismiss: Callable
var blocked: Callable
var reduced: Callable
var picked: Callable
var label: Callable
var shaded: Callable
# The View version the leaves stand for; ui/main.gd moves it with every View it shows.
var version=-1
var _spec: Dictionary={}
var _groups: Dictionary={}
# Node name -> what it shows, its control and the value key the control was built from.
var _data: Dictionary={}
var _nodes: Dictionary={}
var _keys: Dictionary={}
var _inner: Array=[]
var _outer: Array=[]
var _links: Control
var _link_rows: Array=[]
var _yielding=false
# The motion under way: the one tween, the seconds it has run, the start of each segment it has (a
# segment it lacks stands at its end) and the fading picture of what it took off the page. At rest
# null, {} and null.
var _tween: Tween=null
var _clock=0.0
var _starts: Dictionary={}
var _fade: Control=null
var _trail: MotionTrail
# An open drawer stands over the tree (`cover`).
var _covered=false
# Seconds the landed tree has lived: the one clock of the floating and of the growing. It stands still
# while the tree does, so what goes on goes on from where it was.
var _life=0.0

# One round control: the whole hit circle takes the pointer, the drawn disc is VISUAL of it.
class Disc extends DropTarget:
 var chosen=false
 var greyed=false
 var glyph: ActionIcons
 # Place in the common sway (battle_motion.gd::tree_float) and the moment on the tree's clock it began.
 var phase=0.0
 var born=0.0
 # Growth 0..1 of the node pointed at: now, and the way it is on.
 var heat=0.0
 var heat_from=0.0
 var heat_to=0.0
 var heat_at=0.0
 # The engine asks what the pointer is over only when the pointer moves, so a node that moved away from
 # under it still counts as hovered. This tells such a node, until the pointer leaves it or reaches it anew.
 var left=false
 # More ground of this node outside its circle, in its own pixels: the word beside the folded orb.
 var annex=Rect2()
 # Selected by a finger, whose next tap executes it: it stays pointed at after the finger is gone, with
 # reduced motion too. Written by `mark` alone.
 var picked=false
 # Edge at rest; the ring the orb leaves behind and the afterimages wear it too.
 static func edge_colour() -> Color:
  return Palette.color(&"accent.primary").darkened(0.45)
 # The one drawing of a disc's face: a filled circle under a stroked edge, worn by the control itself,
 # the ring the orb leaves behind and the afterimages.
 static func draw_disc(canvas: CanvasItem, centre: Vector2, radius: float, fill: Color, edge: Color, width: float) -> void:
  canvas.draw_circle(centre,radius,fill)
  canvas.draw_arc(centre,radius,0,TAU,48,edge,width,true)
 # Pointed at: under the mouse or the finger's last place, selected by a finger, or holding a focus the
 # keyboard gave it. The focus a click leaves behind does not count, or the node would stay grown after
 # the pointer left.
 func hot() -> bool:
  return (is_hovered() and not left) or picked or has_focus(true)
 func place(at: Vector2) -> void:
  if at==position: return
  left=is_hovered()
  position=at
 func _gui_input(event: InputEvent) -> void:
  if event is InputEventMouse: left=false
 func _notification(what: int) -> void:
  if what==NOTIFICATION_MOUSE_ENTER or what==NOTIFICATION_MOUSE_EXIT: left=false
 func mark(on: bool) -> void:
  if picked==on: return
  picked=on;queue_redraw()
 # The picture of a moment: the icon of a usable node sways and the node pointed at grows.
 func stir(at: float) -> void:
  if not greyed: glyph.drift=Vector3(1,0,0).lerp(Motion.tree_float(at,phase),Motion.ease_out((at-born)/Motion.TREE_FLOAT_IN))
  var want=1.0 if hot() else 0.0
  if want!=heat_to: heat_from=heat;heat_to=want;heat_at=at
  _grow(lerpf(heat_from,heat_to,Motion.ease_out((at-heat_at)/Motion.TREE_HOT)))
 # Back to rest at once: no sway and no growth. A node pointed at keeps its lit edge.
 func settle(at: float) -> void:
  glyph.drift=Vector3(1,0,0);born=at
  heat_from=0.0;heat_to=0.0
  _grow(0.0)
 # A grown node is drawn over its neighbours.
 func _grow(share: float) -> void:
  heat=share
  offset_transform_scale=Vector2.ONE*lerpf(1.0,Motion.TREE_HOT_SCALE,share)
  z_index=1 if share>0.0 else 0
 func _has_point(point: Vector2) -> bool:
  return point.distance_to(size/2.0)<=size.x/2.0 or annex.has_point(point)
 func _draw() -> void:
  var centre=size/2.0
  var lit=hot()
  var fill=&"surface.disabled" if greyed else (&"surface.pressed" if chosen or button_pressed else (&"surface.raised" if lit else &"action_menu.panel"))
  var edge=Palette.color(&"accent.focus") if lit or chosen else (Palette.color(&"line.hairline") if greyed else edge_colour())
  draw_disc(self,centre,RadialLayout.drawn_radius(size.x),Palette.color(fill),edge,3.0 if lit or chosen else 2.0)

func _init() -> void:
 name="ActionTree"
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 _links=Control.new();_links.name="ActionTreeLinks";_links.mouse_filter=Control.MOUSE_FILTER_IGNORE
 _links.draw.connect(func():
  if _starts.has("orb") and _clock<SEGMENTS["orb"]: _draw_home()
  for link in _link_rows: _draw_link(_links,link,_share("inner" if link.leaf=="" else "outer")))
 add_child(_links)
 _trail=MotionTrail.new();_trail.name="ActionTreeTrail"
 _trail.paint=func(canvas,radius):
  Disc.draw_disc(canvas,Vector2.ZERO,radius,Palette.color(&"action_menu.panel"),Disc.edge_colour(),2.0)
 add_child(_trail)

# spec: open, expanded (category or ""), both_rings, tokens (hit, coarse, tree_radii), center,
# bounds, orb (closed rect of the orb), orb_entry, caption (text, rect, size of the word beside the closed
# orb), categories (ordered [{id, icon, text, role, usable,
# reason}]; `usable` and `reason` are read for the leafless category only).
# `fade`: the player folded the tree or changed the category, so what this takes off the page fades (the
# caller plays it, see `play`); otherwise it is gone at once. A tree that opens, folds or changes its
# category lands the motion under way first; any other refresh leaves its clock running.
func configure(spec: Dictionary, leaves: Array, fade: bool=false) -> void:
 if _spec.is_empty() or spec.open!=_spec.open or spec.expanded!=_spec.expanded: _finish()
 if fade and not _still(): _part(not bool(spec.open))
 _spec=spec
 _groups.actions=leaves
 _refresh()

func set_group(source: String, leaves: Array) -> void:
 _groups[source]=leaves
 _refresh()

func holds(source: String) -> bool:
 return _groups.has(source)

# Control of a node on show, or null.
func node(id: String) -> Control:
 return _nodes.get(id)

# Leaves on show, clockwise; of one group when `source` names it.
func leaves(source: String="") -> Array:
 var own=_groups.get(source,[]).map(func(leaf):return leaf.id)
 return _outer.filter(func(id):return source=="" or id in own).map(func(id):return _data[id].leaf)

func _leaves_of(category: String) -> Array:
 var out=[]
 for source in GROUPS: out.append_array(_groups.get(source,[]).filter(func(leaf):return leaf.category==category))
 return out

func _refresh() -> void:
 if _spec.is_empty(): return
 var tokens: Dictionary=_spec.tokens.duplicate()
 var hit=float(tokens.hit)
 var orb: Rect2=_spec.orb
 tokens.orb=orb.size.x
 _data={ORB:{"kind":&"nav","icon":"menu","text":"","cost":null,"usable":true,"chosen":false,"entry":_spec.orb_entry,"at":orb.get_center(),"hit":orb.size.x}}
 _inner=[];_outer=[];_link_rows=[]
 if bool(_spec.open): _lay_out(tokens,hit)
 for id in _nodes.keys():
  if not _data.has(id): _drop(id)
 var order=_trail.get_index()+1
 for id in _data:
  _show(id)
  move_child(_nodes[id],order);order+=1
 _name_orb()
 _links.size=size
 _links.queue_redraw()
 # A refresh during a motion only gives it the nodes of now: its clock is not touched.
 if _tween!=null:
  _trail.begin(_ways());_pose()
 _wake()

# The word beside the orb at its closed place. It is part of the orb: a press, a touch or the pointer on it is
# one on the orb, which alone has the focus and the details. It is gone from the frame the tree opens, when the
# orb leaves its place, and back in the frame the tree folds.
func _name_orb() -> void:
 var rect: Rect2=_spec.caption.rect
 var word: Label=get_node_or_null(CAPTION)
 if word==null:
  word=label.call(_spec.caption.text,_spec.caption.size,Palette.color(&"text.body"))
  word.name=CAPTION;word.mouse_filter=Control.MOUSE_FILTER_IGNORE;word.autowrap_mode=TextServer.AUTOWRAP_OFF
  word.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT;word.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
  word.add_theme_color_override("font_outline_color",Palette.color(&"resource_fx.text_outline"))
  word.add_theme_constant_override("outline_size",6)
  add_child(word)
  word.add_theme_font_size_override("font_size",Palette.fit_font_size(word.get_theme_font("font"),word.text,rect.size.x,int(_spec.caption.size),FONT_FLOOR))
  word.position=rect.position;word.size=rect.size
 word.visible=not bool(_spec.open)
 var orb: Disc=_nodes[ORB]
 orb.annex=Rect2(rect.position-orb.position,rect.size) if word.visible else Rect2()

# Plays the change just shown: the whole opening, or only the leaves a category press unfolded; the
# picture left by `configure` fades along. With nothing to move, or with reduced motion, everything
# stands at its end already.
func play(opening: bool) -> void:
 _starts={"orb":0.0,"inner":Motion.TREE_INNER_AFTER} if opening else {}
 if not _outer.is_empty(): _starts.outer=Motion.TREE_OUTER_AFTER if opening else 0.0
 var length=0.0 if _fade==null else Motion.TREE_CLOSE
 for segment in _starts: length=maxf(length,_starts[segment]+SEGMENTS[segment])
 if length<=0.0 or _still():
  _finish();return
 _trail.begin(_ways())
 _advance(0.0)
 if _tween!=null: _tween.kill()
 _tween=create_tween()
 _tween.tween_method(_advance,0.0,length,length)
 _tween.tween_callback(_finish)
 _wake()

# Lands the motion under way at its end, every segment of it, and takes the trail and the fading picture
# away. The only way a motion ends.
func _finish() -> void:
 if _tween!=null: _tween.kill();_tween=null
 if _starts.is_empty() and _fade==null: return
 _starts={};_clock=0.0
 _drop_fade()
 _trail.clear()
 _pose()
 _wake()

# The tree is folded and the page must show nothing of it: a picture of it still fading ends now. Without
# one nothing happens.
func end_fade() -> void:
 if _fade!=null: _finish()

func _drop_fade() -> void:
 if _fade==null: return
 remove_child(_fade);_fade.queue_free();_fade=null

# How far the dim under the tree is in (`share`, 0..1) and whether it takes the pointer (`takes`); empty
# without one. It comes in while the orb travels and goes out with the picture of a folded tree, letting
# every press through from the moment the tree folds. A leaf being dragged shows the bare page.
func shade() -> Dictionary:
 if bool(_spec.get("open",false)): return {"share":0.0 if _yielding else _share("orb"),"takes":not _yielding}
 return {} if _fade==null else {"share":1.0-Motion.ease_out(_clock/Motion.TREE_CLOSE),"takes":false}

# ui/main.gd tells that a finger selected something else or nothing. A tree that runs frame by frame finds
# out in its next step; one at rest marks the node here.
func repick() -> void:
 _wake()

# ui/main.gd tells whether an open drawer stands over the tree.
func cover(on: bool) -> void:
 _covered=on
 _wake()

# The landed tree runs frame by frame only while there is something to see: open, uncovered, no leaf of it
# on the pointer, no motion under way and no reduced motion. Folded or with reduced motion everything goes
# back to rest at once, where the lit edge alone tells what a finger has selected; otherwise it stops where
# it is and goes on from there.
func _wake() -> void:
 var open=bool(_spec.get("open",false));var still=_still()
 set_process(open and not still and not _covered and not _yielding and _tween==null)
 if not open or still:
  for id in _nodes: _nodes[id].settle(_life)
  _mark()

# The one place that asks what a finger has selected.
func _mark() -> void:
 var selected: Control=picked.call() if picked.is_valid() else null
 for id in _nodes: _nodes[id].mark(_nodes[id]==selected)

func _process(delta: float) -> void:
 _stir(delta)

# One step of the landed tree: the one place its icons float and its nodes grow from.
func _stir(delta: float) -> void:
 if _still():
  _wake();return
 _life+=delta
 _mark()
 for id in _nodes: _nodes[id].stir(_life)

func _still() -> bool:
 return reduced.is_valid() and reduced.call()

func _advance(at: float) -> void:
 if _still():
  _finish();return
 _clock=at
 _pose()

# How far a segment is, 0..1: the one reading of the clock, taken by nodes and links alike.
func _share(segment: String) -> float:
 return Motion.ease_out((_clock-_starts[segment])/SEGMENTS[segment]) if _starts.has(segment) else 1.0

# The segment a node moves in and the point it moves from: the orb from its closed place, a category
# from the centre, a leaf from its category.
func _way_of(id: String) -> Array:
 var data: Dictionary=_data[id]
 if data.has("leaf"): return ["outer",_data[data.parent].at]
 return ["inner",_data[ORB].at] if data.has("category") else ["orb",_spec.orb.get_center()]

# The ways of the nodes that have a segment to run (ui/battle/motion_trail.gd::begin).
func _ways() -> Array:
 var out=[]
 for id in _data:
  var way=_way_of(id)
  if _starts.has(way[0]): out.append({"from":way[1],"to":_data[id].at,"start":_starts[way[0]],"seconds":SEGMENTS[way[0]],"radius":RadialLayout.drawn_radius(float(_data[id].hit))})
 return out

# Writes the picture for the clock of now. Only drawing moves: a control's own rect, the hit circle and
# the anchor of its details stay where `_show` put them. A node whose segment has not begun is unseen.
func _pose() -> void:
 for id in _data:
  var way=_way_of(id);var disc: Control=_nodes[id]
  disc.offset_transform_position=(way[1]-_data[id].at)*(1.0-_share(way[0]))
  disc.modulate.a=0.0 if _starts.has(way[0]) and _clock<_starts[way[0]] else 1.0
 if _fade!=null: _fade.modulate.a=1.0-Motion.ease_out(_clock/Motion.TREE_CLOSE)
 _trail.place(_clock)
 _links.queue_redraw()
 if shaded.is_valid(): shaded.call()

# Takes the leaves on show, or with `whole` the ring too, off the page as a picture: the controls
# themselves with their links, under names of their own. At most one stands at a time: one still fading
# goes first. It stands under the live nodes and is only drawn: nothing in it takes the pointer or the
# focus, so none of their callbacks can run.
func _part(whole: bool) -> void:
 _drop_fade()
 var ids=_inner+_outer if whole else _outer
 if ids.is_empty(): return
 var fade=Control.new();fade.name="ActionTreeFade";fade.size=size
 fade.mouse_behavior_recursive=Control.MOUSE_BEHAVIOR_DISABLED;fade.focus_behavior_recursive=Control.FOCUS_BEHAVIOR_DISABLED
 var rows=_link_rows.filter(func(link):return whole or link.leaf!="")
 fade.draw.connect(func():
  for link in rows: _draw_link(fade,link,1.0))
 for id in ids:
  var disc: Control=_nodes[id]
  _nodes.erase(id);_keys.erase(id)
  remove_child(disc);disc.name="ActionTreeFaded";fade.add_child(disc)
 _fade=fade
 add_child(fade);move_child(fade,0)

# A link at a share of its segment: from its start towards its end, nothing before it begins, the whole
# line at 1.0 (the picture of a folded tree draws its own at 1.0).
static func _draw_link(canvas: CanvasItem, link: Dictionary, share: float) -> void:
 if share>0.0: canvas.draw_line(link.from,link.from.lerp(link.to,share),Palette.color(&"accent.primary"),link.width,true)

func _draw_home() -> void:
 var orb: Rect2=_spec.orb
 for i in HOME_DASHES: _links.draw_arc(orb.get_center(),RadialLayout.drawn_radius(orb.size.x),TAU*i/HOME_DASHES,TAU*(i+0.5)/HOME_DASHES,6,Disc.edge_colour(),2.0,true)

func _lay_out(tokens: Dictionary, hit: float) -> void:
 var rows=[];var words={};var by_id={}
 for category in _spec.categories:
  var own=_leaves_of(category.id)
  if own.is_empty() and category.id!=RadialLayout.LEAFLESS: continue
  words[category.id]=category
  rows.append({"id":category.id,"leaves":own.map(func(leaf):return leaf.id)})
  for leaf in own: by_id[leaf.id]=leaf
 var placed=RadialLayout.layout(_spec.center,rows,String(_spec.expanded),bool(_spec.both_rings),tokens,_spec.bounds)
 _data[ORB].at=_spec.center
 _data[ORB].chosen=true
 rows.sort_custom(func(a,b):return RadialLayout.ANGLES[a.id]<RadialLayout.ANGLES[b.id])
 for row in rows:
  var id=String(row.id);var category: Dictionary=words[id]
  var trigger=id==RadialLayout.LEAFLESS
  var usable=bool(category.usable) if trigger else row.leaves.any(func(leaf):return by_id[leaf].usable)
  var detail=String(category.role) if usable or not trigger else String(category.role)+"\n"+String(category.reason)
  var entry={"label":String(category.text),"detail":detail}
  var name=RELEASE if trigger else CATEGORY+id
  # The leafless category executes only while it can be used; otherwise a touch tap shows why not.
  # A category of unusable leaves is greyed but still unfolds, so every reason stays readable.
  _data[name]={"kind":&"nav" if usable or not trigger else &"info","icon":category.icon,"text":category.text,"cost":null,"usable":usable,"closed":trigger and not usable,"chosen":row.leaves.any(func(leaf):return placed.outer.has(leaf)),"entry":func():return entry,"at":placed.inner[id],"hit":hit,"category":id,"first":String(row.leaves[0]) if not row.leaves.is_empty() else ""}
  _inner.append(name)
  for leaf_id in row.leaves:
   if not placed.outer.has(leaf_id): continue
   var leaf: Dictionary=by_id[leaf_id]
   _data[leaf_id]={"kind":&"action","icon":leaf.icon,"text":leaf.text,"cost":leaf.cost,"usable":leaf.usable,"closed":not leaf.usable,"chosen":false,"entry":leaf.entry,"at":placed.outer[leaf_id],"hit":hit,"leaf":leaf,"parent":name}
   _outer.append(leaf_id)
 _link_rows=placed.links

func _show(id: String) -> void:
 var data: Dictionary=_data[id]
 var payload: Dictionary=data.leaf.payload if data.has("leaf") else {}
 var key=[data.kind,data.icon,data.text,data.cost,data.usable,data.get("closed",false),data.hit]
 var disc: Disc=_nodes.get(id)
 if disc==null or _keys[id]!=key:
  var focused=disc!=null and disc.has_focus();var shy=focused and not disc.has_focus(true)
  if disc!=null: _drop(id)
  disc=_disc(id,data)
  disc.phase=Motion.TREE_FLOAT_STEP*_data.keys().find(id);disc.born=_life
  add_child(disc)
  _nodes[id]=disc;_keys[id]=key
  if focused: disc.grab_focus(shy)
 disc.place(data.at-disc.size/2.0)
 disc.chosen=data.chosen
 disc.drag_payload=payload
 disc.drag_label=String(data.leaf.get("drag_label","")) if data.has("leaf") else ""
 disc.queue_redraw()

func _drop(id: String) -> void:
 var disc: Control=_nodes[id]
 _nodes.erase(id);_keys.erase(id)
 disc.hide();remove_child(disc);disc.queue_free()

func _disc(id: String, data: Dictionary) -> Disc:
 var hit=float(data.hit)
 var disc=Disc.new()
 disc.name=id;disc.size=Vector2(hit,hit)
 disc.offset_transform_enabled=true;disc.offset_transform_visual_only=true
 disc.greyed=not data.usable;disc.disabled=data.get("closed",false)
 disc.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
 for state in ["normal","hover","pressed","focus","disabled"]: disc.add_theme_stylebox_override(state,StyleBoxEmpty.new())
 disc.offset_transform_pivot=Vector2.ZERO;disc.offset_transform_pivot_ratio=Vector2(0.5,0.5)
 var radius=RadialLayout.drawn_radius(hit)
 disc.glyph=ActionIcons.icon(String(data.icon),Rect2(hit/2.0-radius,hit/2.0-radius,2.0*radius,2.0*radius),not data.usable,true)
 disc.add_child(disc.glyph)
 if String(data.text)!="": disc.add_child(_name_strip(String(data.text),hit,data.usable))
 if data.cost!=null: disc.add_child(_cost_badge(str(data.cost),hit,data.usable))
 if data.has("leaf") and not data.usable:
  var lock=ActionIcons.icon("lock",Rect2(hit*0.74,0,hit*0.26,hit*0.26),false)
  lock.name="ActionLocked";disc.add_child(lock)
 disc.pressed.connect(func():_press(id))
 disc.gui_input.connect(func(event):_step(event,id))
 DetailHint.attach(disc,func():return _data[id].entry.call() if _data.has(id) else {"label":"","detail":""},data.kind)
 return disc

# The name of a node on a dark strip under its disc, as wide as the words. Words too long for the widest
# strip shrink to the font floor, then end in an ellipsis.
func _name_strip(words: String, hit: float, usable: bool) -> Label:
 var widest=RadialLayout.name_rect(hit)
 var preferred=roundi(hit*RadialLayout.NAME_FONT);var room=widest.size.x-2.0*NAME_PAD
 var line: Label=label.call(words,preferred,Palette.color(&"text.body") if usable else Palette.color(&"text.muted"))
 line.name="ActionNodeName";line.mouse_filter=Control.MOUSE_FILTER_IGNORE
 line.autowrap_mode=TextServer.AUTOWRAP_OFF;line.clip_text=true;line.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
 line.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;line.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 var strip=StyleBoxFlat.new();strip.bg_color=Palette.color(&"action_menu.panel");strip.set_corner_radius_all(8)
 strip.content_margin_left=NAME_PAD;strip.content_margin_right=NAME_PAD
 line.add_theme_stylebox_override("normal",strip)
 var font=line.get_theme_font("font")
 var fitted=Palette.fit_font_size(font,line.text,room,preferred,FONT_FLOOR)
 line.add_theme_font_size_override("font_size",fitted)
 var width=minf(widest.size.x,ceilf(font.get_string_size(line.text,HORIZONTAL_ALIGNMENT_LEFT,-1,fitted).x)+4.0*NAME_PAD)
 line.size=Vector2(width,widest.size.y)
 line.position=Vector2((hit-width)/2.0,hit/2.0+widest.position.y)
 return line

func _cost_badge(text: String, hit: float, usable: bool) -> Control:
 var badge=TextureRect.new();badge.name="BasicActionEnergy"
 badge.texture=preload("res://assets/ui/energy-medallion.svg")
 badge.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;badge.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
 badge.modulate=Color.WHITE if usable else Palette.color(&"attack_tile.invalid_badge")
 var side=hit*0.34
 badge.size=Vector2(side,side)
 var energy: Label=label.call(text,roundi(side*0.6),Palette.color(&"text.body") if usable else Palette.color(&"text.muted"))
 energy.name="EnergyCost";energy.mouse_filter=Control.MOUSE_FILTER_IGNORE;energy.autowrap_mode=TextServer.AUTOWRAP_OFF
 energy.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;energy.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 badge.add_child(energy)
 # Growing both ways: a line taller than the medallion stays centred on it.
 energy.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 energy.grow_horizontal=Control.GROW_DIRECTION_BOTH;energy.grow_vertical=Control.GROW_DIRECTION_BOTH
 return badge

func _press(id: String) -> void:
 if not _data.has(id): return
 var data: Dictionary=_data[id]
 if data.has("leaf"): on_leaf.call(data.leaf,version)
 elif data.has("category"):
  on_category.call(data.category)
  # Unfolding a category also says what it is for. A touch tap leaves the control when the finger
  # lifts, after this press, so the details open once that input is done.
  if _nodes.has(id): _describe.call_deferred(id)
 else: on_orb.call()

# By then the pointer may stand on another node, whose own details stay.
func _describe(id: String) -> void:
 if not _nodes.has(id) or not _nodes[id].is_inside_tree(): return
 if _nodes.values().any(func(disc):return disc!=_nodes[id] and disc.is_hovered()): return
 DetailHint.open(_nodes[id])

# Keyboard focus: left and right stay on a ring, down enters the leaves of a category (unfolding it
# first), up returns to the category and then to the orb, Tab walks every node on show. The leafless
# category has nothing below it: only a confirm (the press itself) enters it. Under an open drawer a key
# that still reaches the tree goes no further, except the one that leaves the drawer.
func _step(event: InputEvent, id: String) -> void:
 if not event is InputEventKey or not event.pressed or not bool(_spec.get("open",false)): return
 if _covered:
  if not event.is_action_pressed("ui_cancel"): accept_event()
  return
 var data: Dictionary=_data[id]
 var ring=_outer if data.has("leaf") else _inner
 var to=id
 if event.is_action_pressed("ui_focus_next",true,true) or event.is_action_pressed("ui_focus_prev",true,true):
  var all=[ORB]+_inner+_outer
  to=all[posmod(all.find(id)+(1 if event.is_action_pressed("ui_focus_next",true,true) else -1),all.size())]
 elif event.is_action_pressed("ui_left",true,true): to=ring[posmod(ring.find(id)-1,ring.size())] if ring.has(id) else ring.back()
 elif event.is_action_pressed("ui_right",true,true): to=ring[posmod(ring.find(id)+1,ring.size())] if ring.has(id) else ring[0]
 elif event.is_action_pressed("ui_up",true,true): to=String(data.get("parent",ORB))
 elif event.is_action_pressed("ui_down",true,true):
  if id==ORB: to=_inner[0]
  elif String(data.get("first",""))!="":
   to=data.first
   if not _nodes.has(to): on_category.call(data.category)
 else: return
 accept_event()
 if _nodes.has(to): _nodes[to].grab_focus()

# Any press (key, button, finger) lands the motion under way before anything reads the page. A release,
# a pointer move or a repeated key belongs to a press that did so already, so the gesture that starts a
# motion never cuts it short. This node stands after ui/main.gd's input bridges in the scene and is asked
# first: the touch bridge notes the control under the finger on the landed tree.
# A left or right press beside the nodes, wherever on the page, folds the whole tree and goes no further (a
# finger held there presses right). Their hit circles decide it, not what the pointer was last seen over:
# that may be a frame old.
func _input(event: InputEvent) -> void:
 if event.is_pressed() and not event.is_echo(): _finish()
 if not bool(_spec.get("open",false)) or _yielding or not dismiss.is_valid(): return
 if not (event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]): return
 if blocked.is_valid() and blocked.call(): return
 if _nodes.values().any(func(disc):return disc._has_point(disc.make_input_local(event).position)): return
 get_viewport().set_input_as_handled()
 dismiss.call(true)

# Dragging one of its own leaves clears the battlefield: the tree turns invisible and takes no
# pointer, but keeps its controls, since the native drag needs its source until it ends. A landed drag
# folds the tree, a cancelled one brings it back. Any other drag (a card) folds it at once. Folding for a
# drag leaves no picture: the stage is what the player looks at next.
func _notification(what: int) -> void:
 if what==NOTIFICATION_DRAG_BEGIN:
  if not bool(_spec.get("open",false)): return
  var data=get_viewport().gui_get_drag_data()
  if _outer.any(func(id):return not _nodes[id].drag_payload.is_empty() and is_same(_nodes[id].drag_payload,data)): _yield(true)
  else: dismiss.call_deferred(false)
 elif what==NOTIFICATION_DRAG_END and _yielding:
  _yield(false)
  if get_viewport().gui_is_drag_successful(): dismiss.call_deferred(false)

func _yield(on: bool) -> void:
 _yielding=on
 modulate.a=0.0 if on else 1.0
 mouse_behavior_recursive=Control.MOUSE_BEHAVIOR_DISABLED if on else Control.MOUSE_BEHAVIOR_INHERITED
 _wake()
 if shaded.is_valid(): shaded.call()
