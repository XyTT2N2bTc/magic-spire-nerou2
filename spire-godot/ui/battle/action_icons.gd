extends Control
const Palette=preload("res://ui/visual_theme.gd")
# Action tile glyph: action type -> drawn icon. No rule reads, no View, no callbacks; `icon` is the
# only factory, ui/main.gd places what it returns and the glyph only draws (docs/spec/battle-ui-dependencies.md).
# TEXTURES is the single kind -> image table; a kind without an entry, or whose image fails to
# load, falls back to the placeholder drawing below, so a tile is never empty.
# "menu" is the orb of the action tree and "attack", "cast", "release", "self" are its categories; they
# are no action types, so kind_for never returns them. A witch action shows the part it casts with.
# Unknown kinds draw a neutral ring. On a disc the picture is fitted to it (FITS) and can float.

const TEXTURES={
 "strike":"res://assets/ui/icons/icon-elbow.png",
 "heavy":"res://assets/ui/icons/icon-close-strike.png",
 "kick":"res://assets/ui/icons/icon-kick.png",
 "fireball":"res://assets/ui/icons/icon-fireball.png",
 "calm":"res://assets/ui/icons/icon-deep-breath.png",
 "sit":"res://assets/ui/icons/icon-sit.png",
 "stand":"res://assets/ui/icons/icon-stand.png",
 "wall":"res://assets/ui/icons/icon-wall-move.png",
 "witch":"res://assets/ui/icons/icon-witch-action.png",
 "witch_hand":"res://assets/ui/action-arms.svg",
 "witch_mouth":"res://assets/ui/action-mouth.svg",
 "witch_legs":"res://assets/ui/action-legs.svg",
 "attack":"res://assets/ui/icons/icon-close-strike.png",
 "cast":"res://assets/ui/icons/icon-fireball.png",
 "release":"res://assets/ui/icons/icon-release.png",
 "self":"res://assets/ui/icons/icon-stand.png",
 "menu":"res://assets/ui/icons/icon-actions-menu.png"}
# The circle that holds the drawing inside each image: centre x, centre y and radius as shares of the
# side, measured on the image's outline (its outermost 1.5 percent left out). An image without an entry,
# and a placeholder, count as centred.
const FITS={
 "res://assets/ui/icons/icon-elbow.png":Vector3(0.518,0.442,0.37),
 "res://assets/ui/icons/icon-close-strike.png":Vector3(0.498,0.482,0.379),
 "res://assets/ui/icons/icon-kick.png":Vector3(0.49,0.498,0.4),
 "res://assets/ui/icons/icon-fireball.png":Vector3(0.463,0.492,0.466),
 "res://assets/ui/icons/icon-deep-breath.png":Vector3(0.498,0.455,0.402),
 "res://assets/ui/icons/icon-sit.png":Vector3(0.486,0.534,0.426),
 "res://assets/ui/icons/icon-stand.png":Vector3(0.497,0.504,0.416),
 "res://assets/ui/icons/icon-wall-move.png":Vector3(0.559,0.5,0.45),
 "res://assets/ui/icons/icon-witch-action.png":Vector3(0.497,0.502,0.398),
 "res://assets/ui/icons/icon-release.png":Vector3(0.498,0.512,0.446),
 "res://assets/ui/icons/icon-actions-menu.png":Vector3(0.5,0.498,0.361)}
const FIT_CENTRED=Vector3(0.5,0.5,0.52)
# Share of the disc's radius that circle is drawn at, and the pixels left at the rim for the disc's edge:
# whatever of the picture lies further out is cut off.
const FILL=0.97
const RIM=1.5
# Read from the active palette on every access so a character switch reaches live icons.
static var dimmed_tint: Color:
 get: return Palette.color(&"action_icon.dimmed")

# Rim of a disc of radius 1, the one shape every picture on a disc is cut to.
static var unit_disc=PackedVector2Array(range(48).map(func(i):return Vector2.from_angle(TAU*i/48.0)))

# Loaded only when `kind` changes, never inside _draw (one load per tile build).
var texture: Texture2D=null
var kind="":
 set(value):
  kind=value
  texture=load_texture(TEXTURES.get(value,""))
  queue_redraw()
var dimmed=false:
 set(value):
  dimmed=value
  queue_redraw()
var ink: Color:
 get: return Palette.color(&"action_icon.ink")
# With `on_disc`, `size` is the square around a disc and the picture is fitted to that disc. `drift` moves
# the picture inside the disc and never the disc: scale, turn in radians, rise as a share of its radius.
var on_disc=false
var drift=Vector3(1,0,0):
 set(value):
  if drift==value: return
  drift=value
  queue_redraw()

static func kind_for(action_type: String, witch_action: bool) -> String:
 if witch_action: return action_type if action_type.begins_with("witch_") else "witch"
 if action_type in ["strike","heavy","kick","fireball","calm","sit","stand","lie","wall"]: return action_type
 return "ring"

# A glyph of one kind filling `rect` in its parent, greyed for an unusable row; `fitted` fits it to the
# disc `rect` encloses. The caller adds it.
static func icon(for_kind: String, rect: Rect2, greyed: bool, fitted: bool=false) -> Control:
 var glyph=new()
 glyph.name="ActionIcon";glyph.kind=for_kind;glyph.dimmed=greyed;glyph.on_disc=fitted
 glyph.position=rect.position;glyph.size=rect.size
 return glyph

# Missing path or failed load -> null, which selects the placeholder drawing.
static func load_texture(path: String) -> Texture2D:
 if path=="" or not ResourceLoader.exists(path): return null
 return load(path) as Texture2D

# Texture modulate: full colour when active, greyed and faded when dimmed.
func tint() -> Color:
 return dimmed_tint if dimmed else Color.WHITE

func _ready() -> void:
 mouse_filter=Control.MOUSE_FILTER_IGNORE

# Circle of the picture inside its image (FITS).
func fit() -> Vector3:
 return FITS.get(TEXTURES.get(kind,""),FIT_CENTRED) if texture!=null else FIT_CENTRED

# Where the image lands on a disc: from shares of its side to canvas pixels of this control.
func placing() -> Transform2D:
 var circle=fit();var radius=minf(size.x,size.y)/2.0
 var side=radius*FILL/circle.z*drift.x
 return Transform2D(drift.y,Vector2(side,side),0.0,size/2.0+Vector2(0,radius*drift.z)).translated_local(-Vector2(circle.x,circle.y))

# The picture as a disc of its own, so nothing of it lies over the edge. Where the image ends inside the
# disc the shape ends with it, or the last row of pixels would be drawn out to the rim.
func _draw_on_disc() -> void:
 var place=placing();var back=place.affine_inverse()
 var radius=minf(size.x,size.y)/2.0-RIM
 var points=Transform2D(0.0,Vector2(radius,radius),0.0,size/2.0)*unit_disc
 var reach=Vector2.ONE*radius/place.get_scale().x
 if not Rect2(0,0,1,1).encloses(Rect2(back*(size/2.0)-reach,reach*2.0)):
  points=Geometry2D.intersect_polygons(points,place*PackedVector2Array([Vector2.ZERO,Vector2(1,0),Vector2.ONE,Vector2(0,1)]))[0]
 draw_polygon(points,PackedColorArray([tint()]),back*points,texture)

func _draw() -> void:
 var s=minf(size.x,size.y)
 var o=(size-Vector2(s,s))/2.0
 if texture!=null:
  if on_disc: _draw_on_disc()
  else: draw_texture_rect(texture,Rect2(o,Vector2(s,s)),false,tint())
  return
 if on_disc:
  # The strokes below fill a square of side `s` from `o`; on a disc that square is the image.
  var place=placing()
  s=place.get_scale().x;o=-Vector2(s,s)/2.0
  draw_set_transform(place*Vector2(0.5,0.5),place.get_rotation())
 var color=Palette.color(&"action_icon.dimmed_ink") if dimmed else ink
 var p=func(x: float, y: float) -> Vector2: return o+Vector2(x,y)*s
 var w=maxf(2.0,s*0.08)
 match kind:
  "strike":
   draw_rect(Rect2(p.call(0.28,0.34),Vector2(0.44,0.34)*s),color,false,w)
   for i in 3: draw_line(p.call(0.36+i*0.12,0.34),p.call(0.36+i*0.12,0.22),color,w)
  "heavy":
   draw_circle(p.call(0.5,0.5),s*0.22,color,false,w)
   for i in 4:
    var a=PI/4+i*PI/2
    draw_line(p.call(0.5,0.5)+Vector2(cos(a),sin(a))*s*0.28,p.call(0.5,0.5)+Vector2(cos(a),sin(a))*s*0.42,color,w)
  "kick":
   draw_polyline(PackedVector2Array([p.call(0.3,0.15),p.call(0.42,0.55),p.call(0.78,0.62),p.call(0.8,0.78),p.call(0.38,0.78)]),color,w)
  "fireball":
   draw_colored_polygon(PackedVector2Array([p.call(0.5,0.1),p.call(0.68,0.42),p.call(0.72,0.66),p.call(0.5,0.88),p.call(0.28,0.66),p.call(0.34,0.42),p.call(0.44,0.52)]),Color(color.r,color.g*0.65,color.b*0.3,color.a))
  "calm":
   for i in 3: draw_arc(p.call(0.5,0.78),s*(0.18+i*0.12),PI*1.15,PI*1.85,12,color,w)
  "sit","stand","lie":
   draw_circle(p.call(0.5,0.2),s*0.09,color)
   var body={"stand":[Vector2(0.5,0.3),Vector2(0.5,0.6),Vector2(0.38,0.88),Vector2(0.5,0.6),Vector2(0.62,0.88)],
    "sit":[Vector2(0.5,0.3),Vector2(0.5,0.6),Vector2(0.75,0.6),Vector2(0.75,0.88)],
    "lie":[Vector2(0.2,0.7),Vector2(0.8,0.7)]}[kind]
   var points=PackedVector2Array()
   for point in body: points.append(p.call(point.x,point.y))
   draw_polyline(points,color,w)
  "wall":
   draw_line(p.call(0.82,0.12),p.call(0.82,0.88),color,w*1.4)
   draw_line(p.call(0.16,0.5),p.call(0.66,0.5),color,w)
   draw_colored_polygon(PackedVector2Array([p.call(0.7,0.5),p.call(0.56,0.38),p.call(0.56,0.62)]),color)
  "lock":
   draw_arc(p.call(0.5,0.42),s*0.2,PI,TAU,10,Palette.color(&"state.danger"),w)
   draw_rect(Rect2(p.call(0.24,0.42),Vector2(0.52,0.42)*s),Palette.color(&"state.danger"))
  "attack":
   draw_line(p.call(0.2,0.2),p.call(0.8,0.8),color,w*1.4)
   draw_line(p.call(0.8,0.2),p.call(0.2,0.8),color,w*1.4)
   for x in [0.2,0.8]: draw_line(p.call(x-0.1,0.66),p.call(x+0.1,0.66),color,w)
  "release":
   draw_arc(p.call(0.62,0.34),s*0.17,PI,TAU+PI*0.1,10,color,w)
   draw_line(p.call(0.45,0.34),p.call(0.45,0.48),color,w)
   draw_rect(Rect2(p.call(0.2,0.48),Vector2(0.5,0.36)*s),color,false,w)
  "self":
   draw_circle(p.call(0.5,0.28),s*0.14,color)
   draw_arc(p.call(0.5,0.86),s*0.3,PI,TAU,14,color,w*1.4)
  "witch_mind":
   draw_arc(p.call(0.5,0.5),s*0.3,0,TAU,20,color,w)
   draw_arc(p.call(0.5,0.5),s*0.13,PI*0.2,PI*1.8,14,color,w)
  "menu":
   for i in 3: draw_line(p.call(0.24,0.3+i*0.2),p.call(0.76,0.3+i*0.2),color,w)
  "witch","cast":
   var star=PackedVector2Array()
   for i in 10:
    var radius=0.4 if i%2==0 else 0.17
    var a=-PI/2+i*PI/5
    star.append(p.call(0.5+cos(a)*radius,0.52+sin(a)*radius))
   draw_colored_polygon(star,color)
  _:
   draw_circle(p.call(0.5,0.5),s*0.3,color,false,w)
