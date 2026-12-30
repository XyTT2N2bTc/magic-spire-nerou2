extends RefCounted
# Radial layout of the action tree (docs/spec/battle-ui-dependencies.md): pure geometry over ordered
# leaf keys. No preloads, no controls, no View, no tree; no rule and no copy is read here.

# Category directions in degrees, clockwise from +x because canvas y points down. A direction
# belongs to its category: a missing category leaves its place empty and never moves the others.
const ANGLES={"attack":-45.0,"cast":-135.0,"release":135.0,"self":45.0}
# This category is one trigger on the inner ring: it owns no outer sector, leaf or outer link.
const LEAFLESS="release"
# Drawn diameter of a node as a share of its hit diameter; links end on the drawn edge.
const VISUAL=0.84
const LINK_WIDTH=3.0
const LINK_WIDTH_COARSE=5.0
# Outer ring when no circle inside the bounds holds every leaf: two half circles of this radius
# joined by straight lines of this span.
const STRETCH_RADIUS=320.0
const STRETCH_SPAN=440.0

# center: wanted tree centre. categories: ordered [{"id": key of ANGLES, "leaves": ordered leaf keys}].
# expanded: the category whose leaves are placed ("" = none); both_rings places every category.
# tokens: battle_metrics.tokens (hit, gap_m, coarse) merged with "tree_radii" (inner, outer) and
# "orb" (hit diameter of the centre button). bounds: every hit circle stays inside it.
# Returns inner {category: centre}, outer {leaf: centre}, links [{category, leaf, from, to, width}]
# (leaf "" = centre button to category), center (moved only as far as the ring needs) and overflow
# (true = the stretched ring is used). The hit diameter never shrinks and no leaf is dropped.
static func layout(center: Vector2, categories: Array, expanded: String, both_rings: bool, tokens: Dictionary, bounds: Rect2) -> Dictionary:
 var hit=float(tokens.hit)
 var radii: Vector2=tokens.tree_radii
 var groups=categories.filter(func(c):return c.id!=LEAFLESS and not c.leaves.is_empty() and (both_rings or c.id==expanded))
 groups.sort_custom(func(a,b):return ANGLES[a.id]<ANGLES[b.id])
 var count=0
 for group in groups: count+=group.leaves.size()
 var ring=_ring(count,hit+float(tokens.gap_m),radii,bounds.size-Vector2(hit,hit))
 var reach=Vector2(ring.radius+ring.span/2.0,ring.radius)+Vector2(hit,hit)/2.0
 var origin=center.clamp(bounds.position+reach,bounds.end-reach)
 var inner={};var outer={};var links=[]
 var width=LINK_WIDTH_COARSE if tokens.coarse else LINK_WIDTH
 for category in categories:
  inner[category.id]=origin+Vector2.from_angle(deg_to_rad(ANGLES[category.id]))*radii.x
  links.append(_link(category.id,"",origin,maxf(float(tokens.orb),hit),inner[category.id],hit,width))
 var shifts=_shifts(groups,ring.step,ring.length)
 var cell=0
 for i in groups.size():
  for leaf in groups[i].leaves:
   outer[leaf]=origin+_outline(shifts[i]+(cell+0.5)*ring.step,ring.radius,ring.span)
   links.append(_link(groups[i].id,leaf,inner[groups[i].id],hit,outer[leaf],hit,width))
   cell+=1
 return {"inner":inner,"outer":outer,"links":links,"center":origin,"overflow":ring.span>0.0}

# Outline of the outer ring and the arc length one leaf takes on it. room is the area the leaf
# centres may use. Neighbours are kept apart by their straight distance: an equal arc is always
# longer than its chord, so an arc of `apart` would let neighbouring hit circles come too close.
static func _ring(count: int, apart: float, radii: Vector2, room: Vector2) -> Dictionary:
 if count==0: return {"radius":radii.x,"span":0.0,"length":TAU*radii.x,"step":0.0}
 var largest=minf(room.x,room.y)/2.0
 var radius=radii.y if count==1 else maxf(radii.y,apart/(2.0*sin(PI/count)))
 if radius<=largest: return {"radius":radius,"span":0.0,"length":TAU*radius,"step":2.0*radius*asin(apart/(2.0*radius))}
 radius=minf(STRETCH_RADIUS,largest)
 var span=minf(STRETCH_SPAN,room.x-2.0*radius)
 var length=TAU*radius+2.0*span
 return {"radius":radius,"span":span,"length":length,"step":length/count}

# Arc offset of each group; leaf number `cell` over all groups sits at offset+(cell+0.5)*step.
# Every group wants its leaves centred on its own direction. Groups that would overlap share one
# offset weighted by leaf count, so offsets never decrease and the order around the ring holds;
# their spread is capped by the free arc, which keeps the last leaf clear of the first.
static func _shifts(groups: Array, step: float, length: float) -> Array:
 var pools=[]
 var cells=0
 for group in groups:
  var leaves=group.leaves.size()
  var pool={"shift":ANGLES[group.id]/360.0*length-(cells+leaves/2.0)*step,"leaves":leaves,"groups":1}
  while not pools.is_empty() and pools.back().shift>pool.shift:
   var last=pools.pop_back()
   pool.shift=(last.shift*last.leaves+pool.shift*pool.leaves)/(last.leaves+pool.leaves)
   pool.leaves+=last.leaves;pool.groups+=last.groups
  pools.append(pool)
  cells+=leaves
 var middle=0.0
 for pool in pools: middle+=pool.shift*pool.leaves/cells
 var free=maxf(0.0,length-cells*step)/2.0
 var out=[]
 for pool in pools:
  for i in pool.groups: out.append(clampf(pool.shift,middle-free,middle+free))
 return out

# Point of the outline at an arc length measured clockwise from +x. The second half of the outline
# is the first half (right half circle, then the lower line) turned about the centre.
static func _outline(arc: float, radius: float, span: float) -> Vector2:
 var half=PI*radius+span
 var turn=fposmod(arc+PI*radius/2.0,2.0*half)
 var side=1.0 if turn<half else -1.0
 turn=fposmod(turn,half)
 if turn>PI*radius: return side*Vector2(span/2.0-(turn-PI*radius),radius)
 return side*(Vector2(span/2.0,0.0)+Vector2.from_angle(turn/radius-PI/2.0)*radius)

static func _link(category: String, leaf: String, from: Vector2, from_hit: float, to: Vector2, to_hit: float, width: float) -> Dictionary:
 var toward=from.direction_to(to)
 return {"category":category,"leaf":leaf,"from":from+toward*from_hit*VISUAL/2.0,"to":to-toward*to_hit*VISUAL/2.0,"width":width}
