extends Panel
const Palette=preload("res://ui/visual_theme.gd")
# Battle action menu presenter (docs/spec/release-interface.md「行动菜单」).
# Owns only geometry and the collapse gestures; ui/main.gd owns the open flag, builds the tiles
# and hands in the only callback this node may call (`dismiss`). No preload of core, no View,
# no command_router: tiles submit through the callbacks ui/main.gd attached to them.
const Icons=preload("res://ui/battle/action_icons.gd")
const VisualTheme=preload("res://ui/visual_theme.gd")
const ROW_GAP=8.0
const MAX_TILE=170.0
const POSTURE_TILE=200.0

var dismiss: Callable
var entry: Control
# The release page tiles receive dragged cards, so only the actions page folds on a card drag.
var fold_on_card_drag=true

static func row_height(panel: Rect2) -> float:
 return panel.size.y/2.0

# Row 0 (bottom, next to the hand) holds the page toggle and the action tiles; row 1 (top)
# holds the posture and wall tiles.
static func row_rect(panel: Rect2, row: int) -> Rect2:
 var h=row_height(panel)
 return Rect2(panel.position.x,panel.end.y-(row+1)*h,panel.size.x,h)

static func tile_height(panel: Rect2) -> float:
 return row_height(panel)-ROW_GAP

static func toggle_rect(panel: Rect2) -> Rect2:
 var row=row_rect(panel,0)
 var side=tile_height(panel)
 return Rect2(row.position.x+ROW_GAP,row.position.y+ROW_GAP/2.0,side,side)

# Cell `index` of `count` equal action tiles after the toggle on row 0.
static func action_rect(panel: Rect2, index: int, count: int) -> Rect2:
 var toggle=toggle_rect(panel)
 var left=toggle.end.x+ROW_GAP
 var room=panel.end.x-ROW_GAP-left
 var width=minf(MAX_TILE,(room-ROW_GAP*maxi(0,count-1))/maxi(1,count))
 return Rect2(left+index*(width+ROW_GAP),toggle.position.y,width,toggle.size.y)

# Release page: `count` region tiles after the toggle on row 0, at most 236 wide each.
static func release_rects(panel: Rect2, count: int) -> Array:
 var toggle=toggle_rect(panel)
 var width=minf(236.0,(panel.end.x-toggle.end.x-ROW_GAP*(count+1))/maxi(1,count))
 var cells=[]
 for i in range(count): cells.append(Rect2(toggle.end.x+ROW_GAP+i*(width+ROW_GAP),toggle.position.y,width,toggle.size.y))
 return cells

# Cell `index` on row 1; the wall move takes cell 0 when present.
static func posture_rect(panel: Rect2, index: int) -> Rect2:
 var row=row_rect(panel,1)
 return Rect2(row.position.x+ROW_GAP+index*(POSTURE_TILE+ROW_GAP),row.position.y+ROW_GAP/2.0,POSTURE_TILE,tile_height(panel))

func setup(panel: Rect2, entry_button: Control, on_dismiss: Callable, release_page: bool=false) -> void:
 name="BasicActionRail"
 fold_on_card_drag=not release_page
 entry=entry_button;dismiss=on_dismiss
 position=row_rect(panel,0).position;size=row_rect(panel,0).size

# A glyph for a tile; `kind` comes from Icons.kind_for.
static func icon(kind: String, rect: Rect2, dimmed: bool) -> Control:
 var glyph=Icons.new()
 glyph.name="ActionIcon";glyph.kind=kind;glyph.dimmed=dimmed
 glyph.position=rect.position;glyph.size=rect.size
 return glyph

func _ready() -> void:
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_theme_stylebox_override("panel",VisualTheme.surface(Palette.color(&"action_menu.panel"),Palette.color(&"accent.primary").darkened(0.45),10))

# Collapse gestures: a left press on stage blank (no button under the pointer, outside the
# panel rows and the entry) and, on the actions page, the start of a card drag. Both only change
# display state.
func _input(event: InputEvent) -> void:
 if not dismiss.is_valid(): return
 if not (event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT): return
 var point=event.position
 if get_global_rect().grow_side(SIDE_TOP,size.y).has_point(point): return
 if is_instance_valid(entry) and entry.get_global_rect().has_point(point): return
 var hovered=get_viewport().gui_get_hovered_control()
 while hovered!=null and not hovered is BaseButton: hovered=hovered.get_parent() as Control
 if hovered==null: dismiss.call_deferred()

func _notification(what: int) -> void:
 if what!=NOTIFICATION_DRAG_BEGIN or not dismiss.is_valid() or not fold_on_card_drag: return
 var data=get_viewport().gui_get_drag_data()
 if data is Dictionary and data.has("card_uid"): dismiss.call_deferred()
