extends Node2D
const Motion=preload("res://ui/battle/battle_motion.gd")
# Afterimages of round nodes on the move (docs/spec/battle-ui-dependencies.md). It only draws: no
# control, so nothing here takes the pointer or the focus, and no clock or tween of its own. The owner
# hands in the ways once per motion (`begin`), then the moment on its clock (`place`), and ends it
# (`clear`). The images are built at the first motion that needs them, painted once per motion and only
# moved during it; at rest they are hidden and wait for the next one.

# paint(canvas, radius) draws the disc of a node about the origin of `canvas`.
var paint: Callable
# One way per node on the move: {from, to, start, seconds, radius}, `start` on the owner's clock.
var _ways: Array=[]
# TRAIL_LAGS.size() images per way, in the order of the ways.
var _images: Array=[]

class Afterimage extends Node2D:
 var radius=0.0
 func _draw() -> void:
  get_parent().paint.call(self,radius)

func begin(ways: Array) -> void:
 clear()
 _ways=ways
 var lags=Motion.TRAIL_LAGS.size()
 while _images.size()<ways.size()*lags:
  var image=Afterimage.new();image.hide();image.modulate.a=Motion.TRAIL_ALPHAS[_images.size()%lags]
  add_child(image);_images.append(image)
 for w in ways.size():
  for k in lags:
   var image=_images[w*lags+k]
   image.radius=ways[w].radius
   image.rotation=ways[w].from.angle_to_point(ways[w].to)
   image.queue_redraw()

# An image shows from the moment its own time passes the start until its node arrives. Its speed as a
# share of the peak follows from ease_out: p=1-(1-t)^3 moves at (1-t)^2 of its first speed.
func place(at: float) -> void:
 var lags=Motion.TRAIL_LAGS.size()
 for w in _ways.size():
  var way: Dictionary=_ways[w]
  for k in lags:
   var image=_images[w*lags+k]
   var since=at-float(way.start)-float(Motion.TRAIL_LAGS[k])
   image.visible=since>0.0 and at<float(way.start)+float(way.seconds)
   if not image.visible: continue
   var share=Motion.ease_out(since/float(way.seconds))
   var stretch=1.0+Motion.TRAIL_STRETCH*pow(1.0-share,2.0/3.0)
   image.position=way.from.lerp(way.to,share)
   image.scale=Vector2(stretch,1.0/stretch)

func clear() -> void:
 _ways=[]
 for image in _images: image.hide()
