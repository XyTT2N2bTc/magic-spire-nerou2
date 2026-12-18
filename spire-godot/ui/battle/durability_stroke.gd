extends Control
# One restraint picker frame's two strokes (draw only; no input, no reads): the base frame in
# token restraint_pick.frame and, over it, the durability stroke from the bottom middle running
# clockwise for clamp(durability / maximum, 0, 1) of the perimeter, coloured along the line low
# -> mid -> high (restraint_pick.durability_*). A maximum of zero or less draws the frame only.
# Gray frames multiply everything by drag.blocked_tint; the focused frame adds an accent.focus
# outline. The owner sets the fields and calls queue_redraw only when its value key changes.

const Palette=preload("res://ui/visual_theme.gd")

var ratio=-1.0
var line_width=2.0
var blocked=false
var focused=false

# Stroke share of the perimeter; -1 when there is no maximum (frame only).
static func ratio_of(durability: float, maximum: float) -> float:
 if maximum<=0.0: return -1.0
 return clampf(durability/maximum,0.0,1.0)

# Colour at position u (0..1) along the full loop: low at 0, mid at 0.5, high at 1, linear between.
static func color_at(u: float) -> Color:
 var low=Palette.color(&"restraint_pick.durability_low")
 var mid=Palette.color(&"restraint_pick.durability_mid")
 var high=Palette.color(&"restraint_pick.durability_high")
 if u<=0.5: return low.lerp(mid,clampf(u/0.5,0.0,1.0))
 return mid.lerp(high,clampf((u-0.5)/0.5,0.0,1.0))

# Polyline from the bottom middle, clockwise on screen (left along the bottom first), covering
# `share` of the perimeter. params[i] is the loop position (0..1) of points[i].
static func path(rect: Rect2, share: float) -> Dictionary:
 var points=PackedVector2Array();var params=PackedFloat32Array()
 if share<=0.0: return {"points":points,"params":params}
 var start=Vector2(rect.get_center().x,rect.end.y)
 var corners=[start,rect.position+Vector2(0,rect.size.y),rect.position,Vector2(rect.end.x,rect.position.y),rect.end,start]
 var perimeter=2.0*(rect.size.x+rect.size.y)
 var goal=perimeter*clampf(share,0.0,1.0)
 var walked=0.0
 points.append(start);params.append(0.0)
 for i in range(1,corners.size()):
  var length=corners[i].distance_to(corners[i-1])
  if walked+length>=goal:
   var rest=goal-walked
   points.append(corners[i-1].lerp(corners[i],rest/length if length>0.0 else 0.0));params.append(goal/perimeter)
   break
  walked+=length
  points.append(corners[i]);params.append(walked/perimeter)
 return {"points":points,"params":params}

func _draw() -> void:
 var tint=Palette.color(&"drag.blocked_tint") if blocked else Color.WHITE
 var rect=Rect2(Vector2(line_width,line_width)/2.0,size-Vector2(line_width,line_width))
 draw_rect(rect,Palette.color(&"restraint_pick.frame")*tint,false,line_width)
 var stroke=path(rect,ratio)
 if stroke.points.size()>=2:
  var colors=PackedColorArray()
  for u in stroke.params: colors.append(color_at(u)*tint)
  draw_polyline_colors(stroke.points,colors,line_width)
 if focused: draw_rect(Rect2(Vector2(-line_width,-line_width),size+Vector2(line_width,line_width)*2.0),Palette.color(&"accent.focus"),false,line_width)
