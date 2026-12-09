extends Control
# Action tile glyph: action type -> placeholder drawing. No rule reads, no View, no callbacks;
# the action menu sets `kind` and `dimmed` and the glyph only draws (docs/spec/battle-ui-dependencies.md).
# Unknown kinds draw a neutral ring so a new action never renders an empty tile.

var kind=""
var dimmed=false
var ink=Color("f0d58a")

static func kind_for(action_type: String, witch_action: bool) -> String:
 if witch_action: return "witch"
 if action_type in ["strike","heavy","kick","fireball","calm","sit","stand","lie","wall"]: return action_type
 return "ring"

func _ready() -> void:
 mouse_filter=Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
 var color=Color(0.55,0.55,0.58) if dimmed else ink
 var s=minf(size.x,size.y)
 var o=(size-Vector2(s,s))/2.0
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
   draw_arc(p.call(0.5,0.42),s*0.2,PI,TAU,10,Color("ed9393"),w)
   draw_rect(Rect2(p.call(0.24,0.42),Vector2(0.52,0.42)*s),Color("ed9393"))
  "witch":
   var star=PackedVector2Array()
   for i in 10:
    var radius=0.4 if i%2==0 else 0.17
    var a=-PI/2+i*PI/5
    star.append(p.call(0.5+cos(a)*radius,0.52+sin(a)*radius))
   draw_colored_polygon(star,color)
  _:
   draw_circle(p.call(0.5,0.5),s*0.3,color,false,w)
