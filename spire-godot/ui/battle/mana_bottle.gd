extends Control
# The mana bottle of the battle scene and the round key that stands beside it
# (docs/spec/release-interface.md「魔瓶与存取」). Presenter only: ui/mana_flask.gd hands in the amounts and
# writes every word; this file reads no View and no rows and submits nothing.
#
# The liquid is the mana the hero can spend now: their own from the bottom up to the full line at the root of
# the neck, the temporary part on top of it. What passes the full line fills the neck; past NECK_ROOM of the
# maximum the cork leaves the mouth and the rest runs down both shoulders, as far as SPILL_END at most. The
# rect never changes, whatever the amounts.
const Palette=preload("res://ui/visual_theme.gd")

# Share of the maximum the neck holds, and the surplus the spill has its full length at.
const NECK_ROOM=0.25
const SPILL_END=1.0
# The bottle is drawn in the units of assets/ui/mana-flask.svg, whose outline it follows; BOX is the part of
# that picture the rect shows. Heights: mouth, full line, widest place, middle of the belly, bottom.
const BOX=Rect2(26,12,140,167)
const AXIS=96.0
const MOUTH=35.0
const FULL=59.0
const WIDEST=128.0
const BELLY=118.0
const FLOOR=176.25
const CORK=[Vector2(77,20),Vector2(96,16.5),Vector2(115,20),Vector2(111,36),Vector2(81,36)]
# Where the middle of the cork that left the mouth stands, and its tilt.
const CORK_OUT=Vector2(139,31)
const CORK_TILT=0.6
# Bubbles of the temporary part: place across the width (-1..1) and along the height (0..1), radius.
const BUBBLES=[Vector3(-0.55,0.15,1.6),Vector3(0.35,0.4,2.2),Vector3(-0.1,0.65,1.4),Vector3(0.62,0.8,1.8),Vector3(-0.4,0.92,2.0)]
const BUBBLE_RISE=0.22

# The reduced-motion preference, asked at every step: the bubbles stand still while it is on.
var reduced: Callable
var own=0.0
var temporary=0.0
var maximum=1.0
var _bubbling=0.0
# Half widths of the bottle by height, from the mouth to the bottom.
static var _profile: PackedVector2Array

# The amounts as shares: `own` and `temporary` of the height between the bottom and the full line, `neck` of
# the neck, `spill` of its full length, `popped` whether the cork has left the mouth. Own mana above the
# maximum stands at the full line: only the temporary part passes it.
static func reading(own_mana: float, temporary_mana: float, mana_max: float) -> Dictionary:
 var unit=mana_max if mana_max>0.0 else 1.0
 var base=clampf(own_mana/unit,0.0,1.0)
 var above=maxf(0.0,temporary_mana/unit)
 var surplus=maxf(0.0,base+above-1.0)
 # Shares come from a division, so the edge itself is judged with a margin.
 var popped=surplus>NECK_ROOM+0.0001
 return {"own":base,"temporary":minf(above,1.0-base),"neck":minf(1.0,surplus/NECK_ROOM),"popped":popped,
  "spill":lerpf(0.2,1.0,clampf((surplus-NECK_ROOM)/(SPILL_END-NECK_ROOM),0.0,1.0)) if popped else 0.0}

func pour(own_mana: float, temporary_mana: float, mana_max: float) -> void:
 if own_mana==own and temporary_mana==temporary and mana_max==maximum: return
 own=own_mana;temporary=temporary_mana;maximum=mana_max
 set_process(temporary>0.0)
 queue_redraw()

# The liquid as it is drawn, bottom first: colour token and the heights it stands between, in pixels of the
# rect. An empty part has no layer.
func layers() -> Array:
 var level=reading(own,temporary,maximum)
 var surface=lerpf(FLOOR,FULL,level.own)
 var top=lerpf(FLOOR,FULL,level.own+level.temporary)
 if level.neck>0.0: top=lerpf(FULL,MOUTH,level.neck)
 var out=[]
 if level.own>0.0: out.append({"token":&"resource.mana","bottom":_at(0,FLOOR).y,"top":_at(0,surface).y})
 if top<surface: out.append({"token":&"resource.mana_temporary","bottom":_at(0,surface).y,"top":_at(0,top).y})
 return out

# Middle of the belly, in pixels of a bottle of this size: where the own amount is written.
static func belly(rect_size: Vector2) -> Vector2:
 return (Vector2(AXIS,BELLY)-BOX.position)/BOX.size*rect_size

func _init() -> void:
 mouse_filter=Control.MOUSE_FILTER_STOP
 set_process(false)

func _process(delta: float) -> void:
 if reduced.is_valid() and reduced.call(): return
 _bubbling=fposmod(_bubbling+delta*BUBBLE_RISE,1.0)
 queue_redraw()

func _at(x: float, y: float) -> Vector2:
 return (Vector2(x,y)-BOX.position)/BOX.size*size

static func _outline() -> PackedVector2Array:
 if _profile.is_empty():
  _profile.append_array([Vector2(118,MOUTH),Vector2(116,FULL)])
  for curve in [[Vector2(116,59),Vector2(118,72),Vector2(143,76),Vector2(152,99),8],[Vector2(152,99),Vector2(163,127),Vector2(149,160),Vector2(126,171),10],[Vector2(126,171),Vector2(112,178),Vector2(80,178),Vector2(66,171),8]]:
   var steps: int=curve[4]
   # The last curve is the bottom: its first half ends on the axis, the other half is the mirror.
   for i in range(1,(steps/2 if curve[3].x<AXIS else steps)+1): _profile.append(curve[0].bezier_interpolate(curve[1],curve[2],curve[3],float(i)/steps))
 return _profile

# The right edge of the bottle between two heights, downwards, ends included. A height this close to a point
# of the profile takes that point, so no shape has two corners on one spot.
const SAME=0.01
static func _edge(from: float, to: float) -> PackedVector2Array:
 var profile=_outline();var out=PackedVector2Array()
 for i in range(profile.size()):
  var point=profile[i]
  if i>0:
   var before=profile[i-1]
   for cut in [from,to]:
    if cut>before.y+SAME and cut<point.y-SAME: out.append(before.lerp(point,(cut-before.y)/(point.y-before.y)))
  if point.y>=from-SAME and point.y<=to+SAME: out.append(point)
 return out

# The inside of the bottle between two heights as one closed shape in pixels of the rect.
func _shape(from: float, to: float) -> PackedVector2Array:
 var right=_edge(from,to);var out=PackedVector2Array()
 for point in right: out.append(_at(point.x,point.y))
 for i in range(right.size()-1,-1,-1):
  # A point on the axis is its own mirror.
  if right[i].x>AXIS+SAME: out.append(_at(2.0*AXIS-right[i].x,right[i].y))
 return out

func _height(pixels: float) -> float:
 return pixels/size.y*BOX.size.y+BOX.position.y

func _draw() -> void:
 var stroke=3.0 if size.x>90.0 else 2.0
 var level=reading(own,temporary,maximum)
 draw_colored_polygon(_shape(MOUTH,FLOOR),Color(Palette.color(&"mana_bottle.glass"),0.85))
 var drawn=layers()
 for layer in drawn:
  if layer.bottom-layer.top<0.5: continue
  draw_colored_polygon(_shape(_height(layer.top),_height(layer.bottom)),Palette.color(layer.token))
 # The two colours are close in brightness, so the temporary part also has a dark edge under it and bubbles.
 var added=drawn.filter(func(layer):return layer.token==&"resource.mana_temporary")
 if not added.is_empty():
  if level.own>0.0:
   var right=_edge(_height(added[0].bottom),FLOOR)[0]
   draw_line(_at(2.0*AXIS-right.x,right.y),_at(right.x,right.y),Palette.color(&"mana_bottle.divider"),stroke)
  _draw_bubbles(added[0])
 var glint=Color(Palette.color(&"mana_bottle.glint"),0.6)
 draw_polyline(PackedVector2Array([_at(70,166),_at(82,169.5),_at(96,170.5),_at(110,169.5),_at(122,166)]),glint,stroke,true)
 var rim=_shape(MOUTH,FLOOR)
 rim.append(rim[0])
 draw_polyline(rim,Palette.color(&"mana_bottle.outline"),stroke,true)
 if level.popped: _draw_spill(level.spill,stroke*2.0)
 _draw_cork(level.popped)

func _draw_bubbles(layer: Dictionary) -> void:
 var tall: float=layer.bottom-layer.top
 if tall<8.0: return
 for bubble in BUBBLES:
  var y=layer.bottom-3.0-fposmod(bubble.y+_bubbling,1.0)*(tall-6.0)
  var half=_edge(_height(y),FLOOR)[0].x-AXIS
  draw_circle(Vector2(_at(AXIS+half*0.75*bubble.x,0).x,y),bubble.z*size.x/80.0,Color(Palette.color(&"mana_bottle.glint"),0.75))

# Both streams start at the mouth and follow the shoulders; they stay inside the outline's own rect.
func _draw_spill(length: float, width: float) -> void:
 var colour=Palette.color(&"resource.mana_temporary")
 var right=_edge(MOUTH,lerpf(MOUTH,WIDEST,length))
 draw_line(_at(2.0*AXIS-right[0].x,MOUTH),_at(right[0].x,MOUTH),colour,width)
 for side in [1.0,-1.0]:
  var stream=PackedVector2Array()
  for point in right: stream.append(_at(AXIS+side*(point.x-AXIS),point.y))
  draw_polyline(stream,colour,width,true)
  draw_circle(stream[-1],width*0.7,colour)

func _draw_cork(out_of_mouth: bool) -> void:
 var middle=_at(AXIS,27);var place=_at(CORK_OUT.x,CORK_OUT.y) if out_of_mouth else middle
 var shape=PackedVector2Array()
 for point in CORK: shape.append(place+(_at(point.x,point.y)-middle).rotated(CORK_TILT if out_of_mouth else 0.0))
 draw_colored_polygon(shape,Palette.color(&"mana_bottle.cork"))

# The round key beside the bottle: a plus or a minus drawn as lines in a circle centred in the whole square,
# all of which takes the pointer. Greyed it stays in place, never lights up and still tells its details.
class Key extends Button:
 var plus=false
 var disc=18.0
 func _init() -> void:
  for state in ["normal","hover","pressed","focus","disabled"]: add_theme_stylebox_override(state,StyleBoxEmpty.new())
 func grey(on: bool) -> void:
  if disabled==on: return
  disabled=on
  queue_redraw()
 func _draw() -> void:
  var middle=size/2.0
  var lit=not disabled and (is_hovered() or has_focus(true))
  var faded=Color(Palette.color(&"text.muted"),0.45)
  draw_circle(middle,disc,Palette.color(&"surface.disabled") if disabled else Palette.color(&"surface.pressed") if button_pressed else Palette.color(&"surface.raised"))
  draw_arc(middle,disc,0,TAU,40,faded if disabled else Palette.color(&"accent.focus") if lit else Palette.color(&"line.border"),2.0,true)
  # A greyed key under the keyboard keeps its faded face; only the focus ring says where the focus is.
  if disabled and has_focus(true): draw_arc(middle,disc+3.0,0,TAU,40,Palette.color(&"accent.focus"),1.5,true)
  var ink=faded if disabled else Palette.color(&"resource.mana")
  var arm=disc*0.5;var width=disc/6.0
  draw_line(middle-Vector2(arm,0),middle+Vector2(arm,0),ink,width)
  if plus: draw_line(middle-Vector2(0,arm),middle+Vector2(0,arm),ink,width)
