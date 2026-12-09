extends RefCounted
# Hand fan slots (docs/spec/battle-ui-dependencies.md). Pure static: no preloads, no controls,
# no View, no tree. ui/main.gd::_hand_place_row is the only caller and the only writer of the
# resulting positions; it calls this only when hand order, count or band changes.

# Per-card tilt away from the centre (about 1.5 degrees) and the arc drop per card.
const ANGLE_STEP=0.0261799
const DROP_STEP=4.0

# One {position, rotation} per card, left to right. `card` is the face size; `gap` the spacing
# between faces while they fit side by side. When they do not fit the step shrinks to
# (band width - card width) / (count - 1) so the row never leaves the band; faces then overlap
# and every face still shows a strip one step wide. The arc drop shrinks the same way so the
# lowest card never leaves the band height. count <= 0 yields no slots; one card is centred
# with rotation 0 (no division by count - 1).
static func slots(count: int, band: Rect2, card: Vector2, gap: float=8.0) -> Array:
 var out=[]
 if count<=0: return out
 var step=card.x+gap
 var drop=DROP_STEP
 if count>1:
  step=minf(step,maxf(0.0,band.size.x-card.x)/float(count-1))
  drop=minf(drop,maxf(0.0,band.size.y-card.y)/(float(count-1)/2.0))
 var start=band.get_center().x-(float(count-1)*step+card.x)/2.0
 for index in range(count):
  var mid=float(index)-float(count-1)/2.0
  out.append({"position":Vector2(start+index*step,band.position.y+absf(mid)*drop),"rotation":mid*ANGLE_STEP})
 return out
