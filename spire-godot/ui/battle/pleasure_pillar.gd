extends Control
# The pleasure pillar of the battle scene, at the left edge of the page
# (docs/spec/release-interface.md「快感竖柱」). Presenter only: ui/main.gd::_sync_pleasure_pillar hands in the
# committed amounts, the stage the rules give and whether the limit was passed, and writes every word; the
# number animation moves the liquid. This file reads no View and no rows, judges no threshold and submits
# nothing.
#
# From the top: a gem set in a cornice, the number plate, the tube with its scale between two rails, the
# base with a heart. All of it stands at 0 as well, since the pillar is the edge of the column: only the
# liquid and the numbers go. The liquid has the colour of the rules, everything else the character's.
const Palette=preload("res://ui/visual_theme.gd")
const Motion=preload("res://ui/battle/battle_motion.gd")

# A pillar wider than this has the measures of the coarse column.
const DESKTOP_WIDTH=56.0
# The last of the stages core/pressure.gd::stage gives.
const LAST_STAGE=3
# Share of its light the gem keeps while there is no pleasure.
const GEM_ASLEEP=0.45
# The scale has a mark every tenth, a long one at each half; the rails have a ring every quarter.
const MARKS=10
const LONG_EVERY=5
const RINGS=4

# The reduced-motion preference, asked at every step: the gem shines steadily while it is on.
var reduced: Callable
var value=0.0
var maximum=1.0
var stage=0
var overloaded=false
# Where the liquid stands, as a share of the tube.
var level=0.0
var _pulse=0.0

# The parts of a pillar of this size, in its own pixels.
static func parts(pillar: Vector2) -> Dictionary:
 var coarse=pillar.x>DESKTOP_WIDTH
 var side=16.0 if coarse else 12.0
 var top=108.0 if coarse else 84.0
 var base=44.0 if coarse else 40.0
 return {
  "cap":Rect2(0,0,pillar.x,32.0 if coarse else 28.0),
  "plate":Rect2(0,36,pillar.x,64) if coarse else Rect2(0,32,pillar.x,44),
  "tube":Rect2(side,top,pillar.x-2.0*side,pillar.y-base-8.0-top),
  "base":Rect2(0,pillar.y-base,pillar.x,base),
 }

# The marks beside the tube as [start, end], from the bottom up. They measure the tube and state no rule.
static func marks(pillar: Vector2) -> Array:
 var tube: Rect2=parts(pillar).tube
 var out=[]
 for i in range(MARKS+1):
  var from=Vector2(tube.end.x,lerpf(tube.end.y,tube.position.y,float(i)/MARKS))
  out.append([from,from+Vector2(8.0 if i%LONG_EVERY==0 else 4.0,0)])
 return out

func _init() -> void:
 mouse_filter=Control.MOUSE_FILTER_STOP

# The engine switches _process on just before this; only the pulse needs it.
func _ready() -> void:
 set_process(pulsing())

# The committed facts. The gem starts its pulse when it enters the last stage and stops when it leaves it.
func show_facts(amount: float, limit: float, tier: int, passed: bool) -> void:
 if amount==value and limit==maximum and tier==stage and passed==overloaded: return
 value=amount;maximum=limit;stage=tier;overloaded=passed
 if is_processing()!=pulsing():
  _pulse=0.0
  set_process(pulsing())
 queue_redraw()

func pour(share: float) -> void:
 if share==level: return
 level=share
 queue_redraw()

func pulsing() -> bool:
 return stage==LAST_STAGE and not overloaded

# The colour of the frame round the tube and of the gem.
func edge() -> StringName:
 if overloaded: return &"state.danger"
 return &"resource.pleasure" if stage==LAST_STAGE else &"accent.primary"

func gem() -> Color:
 var light=Motion.pillar_gem(_pulse) if pulsing() else GEM_ASLEEP if stage==0 and not overloaded else 1.0
 return Palette.color(edge()).darkened(1.0-light)

func liquid() -> Rect2:
 var tube: Rect2=parts(size).tube
 return Rect2(tube.position.x,tube.end.y-tube.size.y*level,tube.size.x,tube.size.y*level)

func _process(delta: float) -> void:
 var next=0.0 if reduced.is_valid() and reduced.call() else fposmod(_pulse+delta,Motion.GEM_PULSE)
 if next==_pulse: return
 _pulse=next
 queue_redraw()

func _draw() -> void:
 var at=parts(size)
 var stroke=3.0 if size.x>DESKTOP_WIDTH else 2.0
 _draw_rails(at.tube,stroke)
 draw_rect(at.tube,Palette.color(&"surface.input"))
 var wet=liquid()
 if wet.size.y>0.0:
  draw_rect(wet,Palette.color(&"resource.pleasure"))
  draw_rect(Rect2(wet.position,Vector2(wet.size.x,minf(stroke,wet.size.y))),Palette.color(&"resource.pleasure").lightened(0.6))
 draw_rect(at.tube,Palette.color(edge()),false,stroke)
 for mark in marks(size): draw_line(mark[0],mark[1],Palette.color(&"text.muted"),1.5)
 draw_rect(at.plate.grow(-1),Palette.color(&"surface.input"))
 draw_rect(at.plate.grow(-1),Palette.color(&"line.border"),false,1.5)
 _draw_cap(at.cap,stroke)
 _draw_base(at.base)

# Two thin rails along the tube, each held by small rings.
func _draw_rails(tube: Rect2, stroke: float) -> void:
 var inset=roundf(tube.position.x/3.0)
 for x in [inset,size.x-inset]:
  draw_line(Vector2(x,tube.position.y),Vector2(x,tube.end.y),Palette.color(&"line.border"),1.5)
  for i in range(RINGS+1):
   var middle=Vector2(x,lerpf(tube.end.y,tube.position.y,float(i)/RINGS))
   draw_circle(middle,stroke+1.0,Palette.color(&"surface.input"))
   draw_arc(middle,stroke+1.0,0,TAU,20,Palette.color(&"accent.primary"),1.5,true)

func _draw_cap(cap: Rect2, stroke: float) -> void:
 var unit=cap.size/Vector2(48,28)
 var slab=PackedVector2Array()
 for point in [Vector2(2,14),Vector2(46,14),Vector2(46,20),Vector2(39,27),Vector2(9,27),Vector2(2,20)]: slab.append(point*unit)
 draw_colored_polygon(slab,Palette.color(&"surface.raised"))
 slab.append(slab[0])
 draw_polyline(slab,Palette.color(&"line.border"),1.5,true)
 draw_line(Vector2(2,20)*unit,Vector2(46,20)*unit,Palette.color(&"line.border"),1.5)
 var stone=PackedVector2Array()
 for point in [Vector2(24,2),Vector2(33,14),Vector2(24,26),Vector2(15,14)]: stone.append(point*unit)
 draw_colored_polygon(stone,gem())
 # Two facets, lit from above.
 draw_colored_polygon(PackedVector2Array([stone[0],stone[1],stone[3]]),gem().lightened(0.25))
 stone.append(stone[0])
 draw_polyline(stone,Palette.color(edge()),stroke,true)

# Two steps, the lower one wider, with a heart across both.
func _draw_base(base: Rect2) -> void:
 var unit=base.size/Vector2(48,40)
 for step in [Rect2(6,0,36,17),Rect2(1,17,46,22)]:
  var block=Rect2(base.position+step.position*unit,step.size*unit)
  draw_rect(block,Palette.color(&"surface.raised"))
  draw_rect(block,Palette.color(&"line.border"),false,1.5)
 var middle=base.position+Vector2(24,20)*unit
 var heart=PackedVector2Array()
 for i in range(28):
  var turn=TAU*i/28
  heart.append(middle+Vector2(16.0*pow(sin(turn),3.0),-13.0*cos(turn)+5.0*cos(2.0*turn)+2.0*cos(3.0*turn)+cos(4.0*turn))*0.62*unit)
 draw_colored_polygon(heart,Palette.color(&"surface.input"))
 heart.append(heart[0])
 draw_polyline(heart,Palette.color(&"accent.primary"),1.5,true)
