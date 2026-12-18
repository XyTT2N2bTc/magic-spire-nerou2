extends ColorRect
# The battle dim layer (token filter.dim) over the whole canvas, under a choosing layer such as
# the restraint picker. Presenter only: opened, closed and placed only by
# ui/main.gd::_battle_filter_sync; a left or right press on it calls `dismiss` (the host's single
# dismiss entry). Reads nothing, submits nothing. `holes` (filter-local rects, written by the same
# sync) let a press reach a mixed target raised above the layer (the capture bar).

const Palette=preload("res://ui/visual_theme.gd")

var dismiss: Callable=Callable()
var holes: Array=[]

func configure(on_dismiss: Callable) -> void:
 dismiss=on_dismiss
 color=Palette.color(&"filter.dim")
 position=Vector2.ZERO;size=Vector2(1600,900)
 mouse_filter=Control.MOUSE_FILTER_STOP

func _has_point(point: Vector2) -> bool:
 if not Rect2(Vector2.ZERO,size).has_point(point): return false
 return not holes.any(func(r):return r.has_point(point))

func _gui_input(event: InputEvent) -> void:
 if event is InputEventMouseButton and not event.pressed and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
  accept_event()
  if dismiss.is_valid(): dismiss.call()
