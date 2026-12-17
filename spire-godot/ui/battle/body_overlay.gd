extends Control
# Body detail overlay (docs/spec/release-interface.md「身体入口与详情层」). The on-demand layer that
# covers the battle stage with four region tabs and the precise part buttons of one region; the
# detail column next to it hosts ui/main.gd's EquipmentDetails / drop-target panels. Presenter
# only: rows, queries and callbacks come from ui/main.gd.
# It never submits, never reads game state and never preloads core or data.
#
# Reuse and invalidation: configure() rebuilds tabs and parts only when presentation_key changes
# (region facts, the region on show, the inspected body, pick mode, locale, the overlay rect and
# the hit token, and whether card mode is on). Switching between browse and drag mode keeps the
# same buttons; only the backdrop's input filter follows mode. Card mode parts pick for the chosen
# card (ui/main.gd::_pick_player_part) and carry target details, so card mode rebuilds them.
#
# Row height is the host's hit token (regions.hit), never a constant: every tab, part and pick
# button is at least one hit high; rows that do not fit scroll inside their column.

const Palette=preload("res://ui/visual_theme.gd")
const DetailHint=preload("res://ui/battle/detail_hint.gd")
const REGION_ORDER={"region_head":0,"region_upper":1,"region_intimate":2,"region_lower":3}
const GAP=8.0
const PARTS_WIDTH=236.0
const DETAIL_WIDTH=576.0

var mode=""
var region_id=""
var row=56.0
var _key: Array=[]
var _index: Dictionary={}

static func row_height(regions: Dictionary) -> float:
 return float(regions.get("hit",56))

# Detail column inside the overlay rectangle `area` (ui/main.gd::_body_overlay_area): the first
# column under the region tabs; the parts column sits right of it (configure). Browsing, the area
# starts right of the portrait column and the column is DETAIL_WIDTH wide. A drag lays the area
# over the portrait column (it ends at or before portrait_column.end.x): the detail and parts
# columns then share its width (detail 75%, parts the rest), so neither leaves the column.
static func detail_rect(regions: Dictionary, area: Rect2) -> Rect2:
 var left=area.position.x+GAP*2
 var top=area.position.y+GAP+row_height(regions)+GAP
 var width=DETAIL_WIDTH
 if _in_portrait_column(regions,area): width=floorf((area.size.x-GAP*4)*0.75)
 return Rect2(left,top,width,area.end.y-top-GAP)

# The one test for the drag layout: an overlay area ending at or before the portrait column's
# right edge lies over that column (ui/main.gd::_body_overlay_area during a drag); detail_rect and
# configure both size their columns from it.
static func _in_portrait_column(regions: Dictionary, area: Rect2) -> bool:
 return area.end.x<=Rect2(regions.get("portrait_column",Rect2())).end.x

# Card column right of the parts column (detail, parts, card from left to right): the selected
# card's large face and cancel, or the region summary and tutorial while browsing.
static func card_rect(regions: Dictionary, area: Rect2) -> Rect2:
 var detail=detail_rect(regions,area)
 var left=detail.end.x+GAP+PARTS_WIDTH+GAP
 return Rect2(left,detail.position.y,maxf(0.0,area.end.x-GAP-left),detail.size.y)

# Full-width column for the pick mode grid (parts and details together).
static func pick_rect(regions: Dictionary, area: Rect2) -> Rect2:
 var left=area.position.x+GAP*2
 var top=area.position.y+GAP+row_height(regions)+GAP
 return Rect2(left,top,PARTS_WIDTH+GAP+DETAIL_WIDTH,area.end.y-top-GAP)

static func ordered_regions(view: Dictionary) -> Array:
 var ordered=view.body_regions.duplicate()
 ordered.sort_custom(func(a,b):return REGION_ORDER.get(a.id,99)<REGION_ORDER.get(b.id,99))
 return ordered

# The region a body id (or region id) belongs to; "" when the id is unknown.
static func region_for(view: Dictionary, body_id: String) -> String:
 for region in view.body_regions:
  if region.id==body_id or region.members.any(func(member):return member.id==body_id): return region.id
 return ""

# Sections already order their targets from outside inward. Only read each section's first
# entry; the count of anatomical sections is bounded.
static func outer_item(body: Dictionary) -> Dictionary:
 var outer={}
 for section in body.sections:
  if section.equipment.is_empty(): continue
  var item=section.equipment[0]
  if outer.is_empty() or item.layer>outer.layer: outer=item
 return outer

static func region_text(region: Dictionary) -> String:
 var text=region.name+"  "+str(region.count)
 if not region.severity.is_empty(): text+="  ·  %s/%s" % [_number(region.severity.value),_number(region.severity.maximum)]
 return text

static func _number(value) -> String:
 return str(snappedf(float(value),0.1)).trim_suffix(".0")

# Only rendered facts: never retain an old View, candidate, or equipment graph.
static func presentation_key(ui, pick: bool, shown_region: String, area: Rect2) -> Array:
 var regions=[]
 for region in ui.view.body_regions:
  var members=[]
  for body in region.members:
   var outer=outer_item(body)
   members.append([outer.get("durability",0),outer.get("maximum",0),outer.get("lock_only",false),body.id,body.name,body.count,body.occupied,not body.links.is_empty(),body.can_release,body.get("special",false),body.slots.duplicate()])
  regions.append([region.id,region.name,region.count,region.severity.duplicate(),members])
 var picking=[]
 if pick:
  for body in ui.view.body_groups:
   picking.append([body.id,body.name,body.count,body.occupied,body.get("special",false),ui._body_card_actions(body.id,ui.player_pick_data.get("card_uid","")).any(func(c):return c.payload.free==ui.player_pick_data.get("free",false) and c.valid)])
 return [pick,shown_region,ui.localization.locale,ui._body_at(ui.selected_slot).get("id",""),regions,picking,ui.player_pick_data.get("free",false) if pick else false,area,row_height(ui.battle_regions)]

func configure(ui, next_mode: String, shown_region: String, rect: Rect2) -> void:
 mode=next_mode;region_id=shown_region;row=row_height(ui.battle_regions)
 position=rect.position;size=rect.size
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 # Card mode parts pick and carry target details, so entering or leaving card mode rebuilds them.
 var key=presentation_key(ui,mode=="pick",shown_region,rect)+[mode=="card"]
 if key==_key and get_child_count()>0:
  _apply_mode()
  return
 _key=key
 # Region tabs survive a rebuild (a drag hovering a tab switches the region under the pointer);
 # every other node is rebuilt.
 var keep=[] if mode=="pick" else ordered_regions(ui.view).map(func(region):return "BodyRegion_"+region.id)
 for child in get_children():
  if String(child.name) in keep: continue
  remove_child(child);child.queue_free()
 _index.clear()
 var backdrop=ColorRect.new();backdrop.name="BodyOverlayBackdrop"
 backdrop.color=Palette.color(&"body_overlay.backdrop")
 add_child(backdrop);move_child(backdrop,0);backdrop.position=Vector2.ZERO;backdrop.size=size
 var left=GAP*2
 if mode=="pick": _build_pick(ui,left)
 else:
  _build_regions(ui,left)
  # Tabs span the detail and parts columns from `left`; the parts column moves right of the
  # detail column (see detail_rect). Inside the portrait column (drag) the parts column takes
  # what the detail column leaves and the tabs share the column width.
  var detail=detail_rect(ui.battle_regions,rect)
  var parts=get_node_or_null("BodyRegionContent_"+region_id)
  if parts!=null: parts.position.x=left+detail.size.x+GAP
  if _in_portrait_column(ui.battle_regions,rect):
   if parts!=null: parts.size.x=maxf(0.0,size.x-GAP-parts.position.x)
   var tabs=ordered_regions(ui.view)
   var tab_width=(size.x-left-GAP-GAP*(tabs.size()-1))/maxf(1.0,tabs.size())
   var x=left
   for region in tabs:
    var tab=get_node_or_null("BodyRegion_"+region.id)
    if tab==null: continue
    tab.position.x=x;tab.size.x=tab_width;x+=tab_width+GAP
 _apply_mode()

# Drag mode lets drops fall through the backdrop to stage receivers (free cards cast on the
# battlefield); browse and card mode absorb clicks so nothing behind the layer is triggered.
func _apply_mode() -> void:
 var backdrop=get_node_or_null("BodyOverlayBackdrop")
 if backdrop!=null: backdrop.mouse_filter=Control.MOUSE_FILTER_IGNORE if mode=="drag" else Control.MOUSE_FILTER_STOP

func _build_regions(ui, left: float) -> void:
 var tabs=ordered_regions(ui.view)
 var tab_width=(PARTS_WIDTH+GAP+DETAIL_WIDTH-GAP*(tabs.size()-1))/maxf(1.0,tabs.size())
 var x=left
 var shown={}
 for region in tabs:
  var id=region.id
  var tab=get_node_or_null("BodyRegion_"+id)
  if tab==null:
   tab=ui._button(region_text(region),func():ui._open_body_overlay(id),Palette.color(&"accent.primary"),true)
   tab.name="BodyRegion_"+id;add_child(tab)
  tab.text=region_text(region);tab.clip_text=true
  tab.custom_minimum_size=Vector2(0,row)
  Palette.style_button(tab,Palette.color(&"accent.primary"),"quiet")
  if id==region_id: tab.add_theme_stylebox_override("normal",Palette.button_style("pressed",Palette.color(&"accent.primary"),"quiet"))
  tab.add_theme_font_size_override("font_size",16)
  tab.set_meta("body_id",id)
  ui._body_drop_target(tab,id)
  tab.position=Vector2(x,GAP);tab.size=Vector2(tab_width,row)
  x+=tab_width+GAP
  _index[id]=tab
  if id!=region_id:
   for body in region.members:
    _index[body.id]=tab
    for alias in body.slots:_index[alias]=tab
  else: shown=region
 if shown.is_empty(): return
 var scroller=ScrollContainer.new();scroller.name="BodyRegionContent_"+region_id
 scroller.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 add_child(scroller);scroller.position=Vector2(left,GAP+row+GAP);scroller.size=Vector2(PARTS_WIDTH,size.y-row-GAP*3)
 var column=VBoxContainer.new();column.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 column.add_theme_constant_override("separation",4);scroller.add_child(column)
 var selected=ui._body_at(ui.selected_slot).id
 for body in shown.members:
  var body_id=body.id
  # Card mode: a click picks the part for the chosen card; browsing only inspects it.
  var press=(func():ui._pick_player_part(body_id)) if mode=="card" else (func():ui._inspect_overlay_body(body_id))
  var button=ui._button(body.name+("  "+str(body.count) if body.occupied else "")+("·链" if not body.links.is_empty() else ""),press,Palette.color(&"accent.focus") if body.id==selected else (Palette.color(&"accent.primary") if body.occupied else Palette.color(&"text.muted").darkened(0.5)),true)
  button.name="BodySlot_"+body.id;button.custom_minimum_size=Vector2(0,row);button.clip_text=true
  Palette.style_button(button,Palette.color(&"accent.focus"),"quiet")
  button.add_theme_font_size_override("font_size",16)
  var tip=body.name+(" · %d件" % body.count if body.occupied else " · 自由")
  if body.can_release:
   var style=button.get_theme_stylebox("normal").duplicate()
   style.bg_color=Palette.color(&"body_overlay.region_bg");style.border_color=Palette.color(&"accent.focus")
   button.add_theme_stylebox_override("normal",style);tip+=" · 可一键解除"
  if body.id==selected:
   var selected_style=button.get_theme_stylebox("normal").duplicate()
   selected_style.bg_color=Palette.color(&"body_overlay.region_selected_bg");selected_style.border_color=Palette.color(&"accent.focus")
   selected_style.border_width_left=3
   button.add_theme_stylebox_override("normal",selected_style)
  button.set_meta("can_release",body.can_release)
  # Card mode: hover, focus and a touch hold only show the part's equipment and the card's rows
  # (no pick, no selected_slot write) through the detail panel, never a native tooltip.
  if mode=="card": DetailHint.attach(button,func():return card_part_entry(ui,body_id),&"target")
  else: button.tooltip_text=tip
  ui._body_drop_target(button,body.id);column.add_child(button)
  var outer=outer_item(body)
  if not outer.is_empty() and not outer.get("lock_only",false) and outer.maximum>0:
   var bar=ui._bar(outer.durability,outer.maximum,Palette.color(&"accent.primary"))
   bar.name="BodyDurability";bar.custom_minimum_size.y=4;bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
   button.add_child(bar);bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
   bar.offset_left=8;bar.offset_right=-8;bar.offset_top=-6;bar.offset_bottom=-2
  _index[body.id]=button
  for alias in body.slots:_index[alias]=button

# Detail entry of a card mode part: its equipment, then each row of the chosen card (current face)
# with its cost when usable or its reason when not.
static func card_part_entry(ui, body_id: String) -> Dictionary:
 var body=ui._body_at(body_id)
 var free=ui.card_faces.get(ui.selected_card,false)
 var lines=[]
 for target in body.targets.values(): lines.append(target.name)
 if lines.is_empty(): lines.append("自由")
 for c in ui._body_card_actions(body_id,ui.selected_card):
  if c.payload.free!=free: continue
  lines.append(c.label+" · "+(str(c.cost)+"能量" if c.valid else c.reason))
 return {"label":body.name,"detail":"\n".join(lines)}

# Free-face pick: every eligible body group as one button grid (names PlayerPart_*). The grid
# scrolls vertically when hit-high rows do not fit the overlay.
func _build_pick(ui, left: float) -> void:
 var title=ui._label("选择部位",22,Palette.color(&"accent.focus"));title.name="PlayerPickTitle"
 add_child(title);title.position=Vector2(left,GAP);title.size=Vector2(PARTS_WIDTH,row)
 var scroller=ScrollContainer.new();scroller.name="PlayerPartScroll"
 scroller.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 add_child(scroller);scroller.position=Vector2(left,GAP+row+GAP);scroller.size=Vector2(PARTS_WIDTH+GAP+DETAIL_WIDTH,size.y-row-GAP*3)
 var grid=GridContainer.new();grid.name="PlayerPartGrid";grid.columns=4;grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 grid.add_theme_constant_override("h_separation",GAP);grid.add_theme_constant_override("v_separation",GAP)
 scroller.add_child(grid)
 var data=ui.player_pick_data
 for body in ui.view.body_groups:
  if body.special and ui._card_is_free(data.get("card_uid",""),data.get("free",false)): continue
  var body_id=body.id
  var button=ui._button(body.name+"\n"+("%d件装备" % body.count if body.occupied else "自由"),func():ui._pick_player_part(body_id),Palette.color(&"accent.focus"))
  button.custom_minimum_size=Vector2(0,row);button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  button.name="PlayerPart_"+body.id
  # A pick part is a target control like a card mode part: tap picks, hold only shows the same entry.
  DetailHint.attach(button,func():return card_part_entry(ui,body_id),&"target")
  grid.add_child(button)

# body_buttons entries owned by the overlay (parts of the shown region, tabs for the others).
func button_index() -> Dictionary:
 return _index
