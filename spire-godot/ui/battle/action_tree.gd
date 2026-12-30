extends Control
const Palette=preload("res://ui/visual_theme.gd")
const RadialLayout=preload("res://ui/battle/radial_layout.gd")
const ActionIcons=preload("res://ui/battle/action_icons.gd")
const DetailHint=preload("res://ui/battle/detail_hint.gd")
const DropTarget=preload("res://ui/drop_target.gd")
# Radial action tree presenter (docs/spec/release-interface.md「行动轮盘」): the orb, the category ring,
# the leaf ring and the links between them. ui/main.gd owns every state field and every row; it hands in
# geometry, words, leaves and callbacks, and this node only places, draws and reports presses. No View,
# no TargetQueries, no command_router, no key table, no core, no data: a leaf stays opaque here.
#
# Leaves come in groups, one per page section that owns them (`configure` takes the "actions" group,
# `set_group` any other), so a section replaces its own leaves only. A control is rebuilt only when what
# it shows changed; its details and its drag payload are read from the newest leaf every time.
#
# leaf: id (node name), category (key of radial_layout.gd::ANGLES), icon (action_icons.gd kind), text,
# cost (null = no badge), usable, entry (Callable -> {label, detail}), payload (drag data, {} = no drag),
# drag_label. Every other key belongs to ui/main.gd.
const ORB="ActionMenuButton"
const RELEASE="ManualRelease"
const CATEGORY="ActionCategory_"
# Order of the groups inside one category: posture and wall leaves stand before breath and preparation.
const GROUPS=["posture","actions"]
# Name line inside a hit circle, as shares of its diameter; the name may be as wide as the circle.
const NAME_TOP=0.60
const NAME_HEIGHT=0.24
const FONT_FLOOR=12

# on_leaf(leaf, version), on_category(id), on_orb(), dismiss(), blocked() -> bool (a modal, a drawer or
# a takeover owns the input), label(text, size, colour) -> Label.
var on_leaf: Callable
var on_category: Callable
var on_orb: Callable
var dismiss: Callable
var blocked: Callable
var label: Callable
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

# One round control: the whole hit circle takes the pointer, the drawn disc is VISUAL of it.
class Disc extends DropTarget:
 var chosen=false
 var greyed=false
 func _has_point(point: Vector2) -> bool:
  return point.distance_to(size/2.0)<=size.x/2.0
 func _draw() -> void:
  var centre=size/2.0
  var radius=size.x*RadialLayout.VISUAL/2.0
  var hot=is_hovered() or has_focus()
  var fill=&"surface.disabled" if greyed else (&"surface.pressed" if chosen or button_pressed else (&"surface.raised" if hot else &"action_menu.panel"))
  draw_circle(centre,radius,Palette.color(fill))
  var edge=Palette.color(&"accent.focus") if hot or chosen else (Palette.color(&"line.hairline") if greyed else Palette.color(&"accent.primary").darkened(0.45))
  draw_arc(centre,radius,0,TAU,48,edge,3.0 if hot or chosen else 2.0,true)

func _init() -> void:
 name="ActionTree"
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 _links=Control.new();_links.name="ActionTreeLinks";_links.mouse_filter=Control.MOUSE_FILTER_IGNORE
 _links.draw.connect(func():
  for link in _link_rows: _links.draw_line(link.from,link.to,Palette.color(&"accent.primary"),link.width,true))
 add_child(_links)

# spec: open, expanded (category or ""), both_rings, tokens (hit, gap_m, coarse, tree_radii), center,
# bounds, orb (closed rect of the orb), orb_entry, categories (ordered [{id, icon, text, role, usable,
# reason}]; `usable` and `reason` are read for the leafless category only).
func configure(spec: Dictionary, leaves: Array) -> void:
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
 var order=1
 for id in _data:
  _show(id)
  move_child(_nodes[id],order);order+=1
 _links.size=size
 _links.queue_redraw()

func _lay_out(tokens: Dictionary, hit: float) -> void:
 var rows=[];var words={};var by_id={}
 for category in _spec.categories:
  var own=_leaves_of(category.id)
  if own.is_empty() and category.id!=RadialLayout.LEAFLESS: continue
  words[category.id]=category
  rows.append({"id":category.id,"leaves":own.map(func(leaf):return leaf.id)})
  for leaf in own: by_id[leaf.id]=leaf
 var placed=RadialLayout.layout(_spec.center,rows,String(_spec.expanded),bool(_spec.both_rings),tokens,_spec.bounds)
 _data[ORB].at=placed.center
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
  var focused=disc!=null and disc.has_focus()
  if disc!=null: _drop(id)
  disc=_disc(id,data)
  add_child(disc)
  _nodes[id]=disc;_keys[id]=key
  if focused: disc.grab_focus()
 disc.position=data.at-disc.size/2.0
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
 disc.greyed=not data.usable;disc.disabled=data.get("closed",false)
 disc.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
 for state in ["normal","hover","pressed","focus","disabled"]: disc.add_theme_stylebox_override(state,StyleBoxEmpty.new())
 var words=String(data.text)
 var side=hit*(0.42 if words!="" else 0.56)
 var top=hit*0.17 if words!="" else (hit-side)/2.0
 disc.add_child(ActionIcons.icon(String(data.icon),Rect2((hit-side)/2.0,top,side,side),not data.usable))
 if words!="":
  var preferred=maxi(14,ceili(11.0*hit/48.0))
  var line: Label=label.call(words,preferred,Palette.color(&"text.body") if data.usable else Palette.color(&"text.muted"))
  line.name="ActionNodeName";line.mouse_filter=Control.MOUSE_FILTER_IGNORE
  line.autowrap_mode=TextServer.AUTOWRAP_OFF;line.clip_text=true;line.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
  line.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;line.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
  disc.add_child(line)
  line.position=Vector2(0,hit*NAME_TOP);line.size=Vector2(hit,hit*NAME_HEIGHT)
  line.add_theme_font_size_override("font_size",Palette.fit_font_size(line.get_theme_font("font"),line.text,hit,preferred,maxi(FONT_FLOOR,roundi(preferred*0.7))))
 if data.cost!=null: disc.add_child(_cost_badge(str(data.cost),hit,data.usable))
 if data.has("leaf") and not data.usable:
  var lock=ActionIcons.icon("lock",Rect2(hit*0.70,hit*0.06,hit*0.26,hit*0.26),false)
  lock.name="ActionLocked";disc.add_child(lock)
 disc.pressed.connect(func():_press(id))
 disc.gui_input.connect(func(event):_step(event,id))
 DetailHint.attach(disc,func():return _data[id].entry.call() if _data.has(id) else {"label":"","detail":""},data.kind)
 return disc

func _cost_badge(text: String, hit: float, usable: bool) -> Control:
 var badge=TextureRect.new();badge.name="BasicActionEnergy"
 badge.texture=preload("res://assets/ui/energy-medallion.svg")
 badge.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;badge.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
 badge.modulate=Color.WHITE if usable else Palette.color(&"attack_tile.invalid_badge")
 var side=hit*0.38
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
# category has nothing below it: only a confirm (the press itself) enters it.
func _step(event: InputEvent, id: String) -> void:
 if not event is InputEventKey or not event.pressed or not bool(_spec.get("open",false)): return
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

# A left press on blank (no button under the pointer) folds the whole tree and goes no further.
func _input(event: InputEvent) -> void:
 if not bool(_spec.get("open",false)) or _yielding or not dismiss.is_valid(): return
 if not (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT): return
 if blocked.is_valid() and blocked.call(): return
 var hovered=get_viewport().gui_get_hovered_control()
 while hovered!=null and not hovered is BaseButton: hovered=hovered.get_parent() as Control
 if hovered!=null: return
 get_viewport().set_input_as_handled()
 dismiss.call()

# Dragging one of its own leaves clears the battlefield: the tree turns invisible and takes no
# pointer, but keeps its controls, since the native drag needs its source until it ends. A landed drag
# folds the tree, a cancelled one brings it back. Any other drag (a card) folds it at once.
func _notification(what: int) -> void:
 if what==NOTIFICATION_DRAG_BEGIN:
  if not bool(_spec.get("open",false)): return
  var data=get_viewport().gui_get_drag_data()
  if _outer.any(func(id):return not _nodes[id].drag_payload.is_empty() and is_same(_nodes[id].drag_payload,data)): _yield(true)
  else: dismiss.call_deferred()
 elif what==NOTIFICATION_DRAG_END and _yielding:
  _yield(false)
  if get_viewport().gui_is_drag_successful(): dismiss.call_deferred()

func _yield(on: bool) -> void:
 _yielding=on
 modulate.a=0.0 if on else 1.0
 mouse_behavior_recursive=Control.MOUSE_BEHAVIOR_DISABLED if on else Control.MOUSE_BEHAVIOR_INHERITED
