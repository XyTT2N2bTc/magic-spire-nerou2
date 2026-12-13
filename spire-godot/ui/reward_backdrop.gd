extends RefCounted
const Palette=preload("res://ui/visual_theme.gd")

static func build(ui, root: Control, opacity: float) -> void:
 var header=ui.layout.get_node("GameHeader")
 var top=header.get_rect().end.y
 var shade=ColorRect.new()
 shade.name="RewardShade"
 shade.color=Color(Palette.color(&"reward.shade"),opacity)
 ui._place(shade,Rect2(Vector2(0,top)-root.position,Vector2(1600,900-top)),root)
