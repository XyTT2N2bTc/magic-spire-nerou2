extends ColorRect
# The battle dim layer over the whole canvas, under a choosing layer: the restraint picker (token
# filter.dim) or the open action tree (token filter.wheel). Presenter only: opened, closed and placed
# only by ui/main.gd::_battle_filter_sync; its share (`shade`) is also set step by step while the open tree
# moves, by ui/main.gd::_battle_filter_shade. A left or right press on it calls `dismiss` (the host's single
# dismiss entry), or is only taken when there is none, as under the tree, which folds itself on a press
# beside it. Reads nothing, submits nothing. `holes` (the raised mixed-target controls, written
# by the same sync) let a press reach them; their rects are read at press time, so a target laid out
# after the sync (the cell door inside its scroll list) still passes.

const Palette=preload("res://ui/visual_theme.gd")

var dismiss: Callable=Callable()
var holes: Array=[]
# Palette key of the dim, which also names the choosing layer it stands under.
var token: StringName=&""

func configure(on_dismiss: Callable, dim: StringName=&"filter.dim") -> void:
 dismiss=on_dismiss;token=dim
 color=Palette.color(token)
 position=Vector2.ZERO;size=Vector2(1600,900)
 mouse_filter=Control.MOUSE_FILTER_STOP

# How far the dim is in, 0..1, and whether it takes the pointer: one on its way out lets a press through.
func shade(share: float, takes: bool) -> void:
 modulate.a=share
 mouse_filter=Control.MOUSE_FILTER_STOP if takes else Control.MOUSE_FILTER_IGNORE

func _has_point(point: Vector2) -> bool:
 if not Rect2(Vector2.ZERO,size).has_point(point): return false
 var local=get_global_transform().affine_inverse()
 return not holes.any(func(node):return is_instance_valid(node) and node.is_visible_in_tree() and (local*node.get_global_rect()).has_point(point))

func _gui_input(event: InputEvent) -> void:
 if event is InputEventMouseButton and not event.pressed and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
  accept_event()
  if dismiss.is_valid(): dismiss.call()
