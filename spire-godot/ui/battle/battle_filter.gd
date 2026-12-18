extends ColorRect
# The battle dim layer (token filter.dim) over the whole canvas, under a choosing layer such as
# the restraint picker. Presenter only: opened, closed and placed only by
# ui/main.gd::_battle_filter_sync; a left or right press on it calls `dismiss` (the host's single
# dismiss entry). Reads nothing, submits nothing.

const Palette=preload("res://ui/visual_theme.gd")

var dismiss: Callable=Callable()

func configure(on_dismiss: Callable) -> void:
 dismiss=on_dismiss
 color=Palette.color(&"filter.dim")
 position=Vector2.ZERO;size=Vector2(1600,900)
 mouse_filter=Control.MOUSE_FILTER_STOP

func _gui_input(event: InputEvent) -> void:
 if event is InputEventMouseButton and not event.pressed and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
  accept_event()
  if dismiss.is_valid(): dismiss.call()
