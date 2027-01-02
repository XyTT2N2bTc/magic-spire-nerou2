extends Control
# One restraint picker frame drawn inside its slot (draw only; no input, no reads): the rounded
# frame filled with restraint_pick.frame and edged with restraint_pick.edge, a clears frame's glow
# (accent.primary at GLOW_ALPHA) and, over the frame, the durability stroke from the bottom middle
# running clockwise for clamp(durability / maximum, 0, 1) of the rounded perimeter, coloured along
# the line low -> mid -> high (restraint_pick.durability_*). A maximum of zero or less draws no
# stroke. A gray frame fills and edges in the neutral gray set (frame_colours) and multiplies only
# its stroke by drag.blocked_tint; the focused frame adds an accent.focus outline. A second length of
# the same loop (`trace`) is drawn beside the stroke, so both can be read at once at any moment and
# without colour: thin against thick, its end marked by a tick. The owner sets the fields and calls
# queue_redraw only when its value key or the part on show changes.

const Palette=preload("res://ui/visual_theme.gd")

# Glow opacity over accent.primary for a frame that clears in one press (a named constant, no
# colour literal).
const GLOW_ALPHA=0.55
# Segments per rounded corner of the stroke path.
const CORNER_STEPS=6
# The second length: a line of TRACE_WIDTH of the stroke's at TRACE_ALPHA over text.body, just inside the
# stroke, and across both at its end an opaque tick TRACE_TICK long.
const TRACE_WIDTH=0.5
const TRACE_ALPHA=0.45
const TRACE_TICK=8.0

var ratio=-1.0
# Part of that stroke on show, 0..1 along its length (the entrance draws it out); it only cuts the
# drawing, the ratio, its colours and "no maximum, no stroke" stay as they are.
var reveal=1.0
# The length to compare with, as a share of the loop like `ratio` (ratio_of); -1 draws none. Whoever
# moves `ratio` away from a value and wants that value to stay readable sets it here.
var trace=-1.0
var line_width=2.0
var radius=12.0
var blocked=false
var focused=false
var glow=false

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

# The closed rounded outline from the bottom middle, clockwise on screen (left along the bottom
# first), each corner CORNER_STEPS segments, ending where it started.
static func outline(rect: Rect2, corner: float) -> PackedVector2Array:
 var r=clampf(corner,0.0,minf(rect.size.x,rect.size.y)/2.0)
 var start=Vector2(rect.get_center().x,rect.end.y)
 var points=PackedVector2Array([start])
 var centres=[Vector2(rect.position.x+r,rect.end.y-r),Vector2(rect.position.x+r,rect.position.y+r),Vector2(rect.end.x-r,rect.position.y+r),Vector2(rect.end.x-r,rect.end.y-r)]
 for c in 4:
  var a0=PI/2.0+PI/2.0*float(c)
  for i in CORNER_STEPS+1:
   var t=a0+float(i)/float(CORNER_STEPS)*PI/2.0
   points.append(centres[c]+Vector2(cos(t),sin(t))*r)
 points.append(start)
 return points

# Length of the closed rounded outline.
static func perimeter(rect: Rect2, corner: float) -> float:
 var loop=outline(rect,corner);var length=0.0
 for i in range(1,loop.size()): length+=loop[i].distance_to(loop[i-1])
 return length

# Polyline along the rounded outline covering `share` of its length. params[i] is the loop
# position (0..1) of points[i].
static func path(rect: Rect2, share: float, corner: float) -> Dictionary:
 var points=PackedVector2Array();var params=PackedFloat32Array()
 if share<=0.0: return {"points":points,"params":params}
 var loop=outline(rect,corner)
 var total=perimeter(rect,corner)
 var goal=total*clampf(share,0.0,1.0)
 var walked=0.0
 points.append(loop[0]);params.append(0.0)
 for i in range(1,loop.size()):
  var length=loop[i].distance_to(loop[i-1])
  if length<=0.0: continue
  if walked+length>=goal:
   points.append(loop[i-1].lerp(loop[i],(goal-walked)/length));params.append(goal/total)
   break
  walked+=length
  points.append(loop[i]);params.append(walked/total)
 return {"points":points,"params":params}

# A frame's colours by state: {fill, edge, back} (back: the fill of a stack's back frame). Selectable,
# the palette's restraint_pick.frame, edge and back; gray, the neutral restraint_pick.blocked_frame,
# blocked_edge and blocked_back, the same for every palette, shown as is. The one source of a gray
# frame's colours: the front frame, its back frame, its leader and a ring with no selectable frame.
static func frame_colours(gray: bool) -> Dictionary:
 if gray: return {"fill":Palette.color(&"restraint_pick.blocked_frame"),"edge":Palette.color(&"restraint_pick.blocked_edge"),"back":Palette.color(&"restraint_pick.blocked_back")}
 return {"fill":Palette.color(&"restraint_pick.frame"),"edge":Palette.color(&"restraint_pick.edge"),"back":Palette.color(&"restraint_pick.back")}

# A rounded box in the token colours (fill, edge) used by the frame and a stack's back frame.
static func box(fill: Color, edge: Color, corner: float, width: float) -> StyleBoxFlat:
 var style=StyleBoxFlat.new()
 style.bg_color=fill;style.border_color=edge
 style.set_border_width_all(maxi(1,roundi(width/2.0)))
 style.set_corner_radius_all(roundi(corner))
 style.anti_aliasing=true
 return style

func _draw() -> void:
 var tint=Palette.color(&"drag.blocked_tint") if blocked else Color.WHITE
 var rect=Rect2(Vector2.ZERO,size)
 var colours=frame_colours(blocked)
 var style=box(colours.fill,colours.edge,radius,line_width)
 if glow:
  var accent=Palette.color(&"accent.primary")
  style.shadow_color=Color(accent.r,accent.g,accent.b,GLOW_ALPHA);style.shadow_size=roundi(line_width*4.0)
 draw_style_box(style,rect)
 var inner=rect.grow(-line_width/2.0)
 var stroke=path(inner,ratio*reveal,maxf(0.0,radius-line_width/2.0))
 if stroke.points.size()>=2:
  var colors=PackedColorArray()
  for u in stroke.params: colors.append(color_at(u)*tint)
  draw_polyline_colors(stroke.points,colors,line_width)
 if trace>=0.0: _draw_trace(rect)
 if focused: draw_polyline(outline(rect.grow(line_width),radius+line_width),Palette.color(&"accent.focus"),line_width)

# The second length and its tick. A length of 0 is the tick alone, at the start of the loop.
func _draw_trace(rect: Rect2) -> void:
 var hue=Palette.color(&"text.body")
 var inset=line_width*(1.0+TRACE_WIDTH/2.0)
 var line: PackedVector2Array=path(rect.grow(-inset),trace,maxf(0.0,radius-inset)).points
 if line.size()>=2: draw_polyline(line,Color(hue.r,hue.g,hue.b,TRACE_ALPHA),line_width*TRACE_WIDTH)
 var tick=trace_tick(rect.grow(-line_width/2.0),trace,maxf(0.0,radius-line_width/2.0))
 draw_line(tick[0],tick[1],hue,line_width)

# Both ends of the tick where `share` of the loop ends: TRACE_TICK long across the line, half of it on
# either side.
static func trace_tick(rect: Rect2, share: float, corner: float) -> PackedVector2Array:
 var points: PackedVector2Array=path(rect,share,corner).points
 var loop=outline(rect,corner)
 var at=points[-1] if points.size()>=2 else loop[0]
 var along=(at-points[-2] if points.size()>=2 else loop[1]-loop[0]).normalized()
 var across=Vector2(-along.y,along.x)*TRACE_TICK/2.0
 return PackedVector2Array([at-across,at+across])
