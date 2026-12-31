extends RefCounted
# Radial layout of the action tree (docs/spec/battle-ui-dependencies.md): pure geometry over ordered
# leaf keys. No preloads, no controls, no View, no tree; no rule and no copy is read here.

# Category directions in degrees, clockwise from +x because canvas y points down. A direction
# belongs to its category: a missing category leaves its place empty and never moves the others.
const ANGLES={"attack":-45.0,"cast":-135.0,"release":135.0,"self":45.0}
# This category is one trigger on the inner ring: it owns no outer sector, leaf or outer link.
const LEAFLESS="release"
# Drawn diameter of a node as a share of its hit diameter; links end on the drawn edge.
const VISUAL=0.92
# The name strip under the drawn edge: the gap between them in canvas pixels, the rest as shares of the
# hit diameter: its font size, its height in lines of that font and the widest it may grow.
const NAME_GAP=2.0
const NAME_FONT=0.2
const NAME_LINES=1.5
const NAME_WIDTH=1.1
const LINK_WIDTH=3.0
const LINK_WIDTH_COARSE=5.0
# Outer ring when no circle inside the bounds holds every leaf: two half circles of this radius
# joined by straight lines of this span.
const STRETCH_RADIUS=320.0
const STRETCH_SPAN=480.0
# Step of the outer radius, as a share of the hit diameter, while a leaf still meets a category.
const RING_STEP=0.05

# center: the tree centre; it never moves. categories: ordered [{"id": key of ANGLES, "leaves": ordered
# leaf keys}]. expanded: the category whose leaves are placed ("" = none); both_rings places every
# category. tokens: hit (diameter of every node), orb (diameter of the centre button), coarse and
# tree_radii (inner, outer; the outer one is where the leaves start from). bounds: every hit circle and
# every name strip stays inside it, and none of them meets another node's.
# Returns inner {category: centre}, outer {leaf: centre}, links [{category, leaf, from, to, width}]
# (leaf "" = centre button to category) and overflow (true = the stretched ring is used). The hit
# diameter never shrinks and no leaf is dropped.
static func layout(center: Vector2, categories: Array, expanded: String, both_rings: bool, tokens: Dictionary, bounds: Rect2) -> Dictionary:
 var hit=float(tokens.hit)
 var radii: Vector2=tokens.tree_radii
 var groups=categories.filter(func(c):return c.id!=LEAFLESS and not c.leaves.is_empty() and (both_rings or c.id==expanded))
 groups.sort_custom(func(a,b):return ANGLES[a.id]<ANGLES[b.id])
 var count=0
 for group in groups: count+=group.leaves.size()
 var inner={};var links=[]
 var width=LINK_WIDTH_COARSE if tokens.coarse else LINK_WIDTH
 for category in categories:
  inner[category.id]=center+Vector2.from_angle(deg_to_rad(ANGLES[category.id]))*radii.x
  links.append(_link(category.id,"",center,float(tokens.orb),inner[category.id],hit,width))
 var apart=spacing(hit)
 var largest=_largest(center,hit,bounds)
 var ring=_ring(count,apart,radii,largest)
 var outer=_leaves(groups,ring,center)
 while not ring.stretched and ring.radius<largest.x and outer.values().any(func(at):return inner.values().any(func(own):return meet(at,own,hit))):
  ring=_circle(minf(ring.radius+hit*RING_STEP,largest.x),apart)
  outer=_leaves(groups,ring,center)
 for group in groups:
  for leaf in group.leaves: links.append(_link(group.id,leaf,inner[group.id],hit,outer[leaf],hit,width))
 return {"inner":inner,"outer":outer,"links":links,"overflow":ring.stretched}

# Drawn radius of a node: its hit circle at VISUAL. The disc (action_tree.gd) and the name strip below it
# (name_rect) both take it from here.
static func drawn_radius(hit: float) -> float:
 return hit*VISUAL/2.0

# The widest name strip a node of this hit diameter may wear, about the node's centre.
static func name_rect(hit: float) -> Rect2:
 var width=hit*NAME_WIDTH
 return Rect2(-width/2.0,drawn_radius(hit)+NAME_GAP,width,ceilf(roundf(hit*NAME_FONT)*NAME_LINES))

# Distance at which two neighbours are clear of each other whichever way one lies from the other: from a
# centre to the far corner of its own strip, plus the other's hit circle.
static func spacing(hit: float) -> float:
 return name_rect(hit).end.length()+hit/2.0

# Whether two nodes touch: their hit circles, their strips, or the circle of one and the strip of the other.
static func meet(a: Vector2, b: Vector2, hit: float) -> bool:
 var way=b-a;var strip=name_rect(hit)
 if way.length()<hit or strip.intersects(Rect2(strip.position+way,strip.size)): return true
 return [way,-way].any(func(at):return at.distance_to(at.clamp(strip.position,strip.end))<hit/2.0)

# x: the largest circle about the centre whose nodes, strips included, stay inside the bounds. y: how
# far a node centre may lie to either side.
static func _largest(center: Vector2, hit: float, bounds: Rect2) -> Vector2:
 var strip=name_rect(hit)
 var side=minf(center.x-bounds.position.x,bounds.end.x-center.x)-maxf(hit/2.0,strip.end.x)
 return Vector2(minf(side,minf(center.y-bounds.position.y-hit/2.0,bounds.end.y-center.y-strip.end.y)),side)

# Outline of the outer ring and the arc length one leaf takes on it.
static func _ring(count: int, apart: float, radii: Vector2, largest: Vector2) -> Dictionary:
 if count==0: return {"radius":radii.x,"span":0.0,"length":TAU*radii.x,"step":0.0,"stretched":false}
 var radius=radii.y if count==1 else maxf(radii.y,apart/(2.0*sin(PI/count)))
 if radius<=largest.x: return _circle(radius,apart)
 radius=minf(STRETCH_RADIUS,largest.x)
 var span=minf(STRETCH_SPAN,2.0*(largest.y-radius))
 var length=TAU*radius+2.0*span
 return {"radius":radius,"span":span,"length":length,"step":length/count,"stretched":true}

# Neighbours on a circle are kept apart by their straight distance: an equal arc is always longer than
# its chord, so an arc of `apart` would let them come too close.
static func _circle(radius: float, apart: float) -> Dictionary:
 return {"radius":radius,"span":0.0,"length":TAU*radius,"step":2.0*radius*asin(apart/(2.0*radius)),"stretched":false}

static func _leaves(groups: Array, ring: Dictionary, center: Vector2) -> Dictionary:
 var out={}
 var shifts=_shifts(groups,ring.step,ring.length)
 var cell=0
 for i in groups.size():
  for leaf in groups[i].leaves:
   out[leaf]=center+_outline(shifts[i]+(cell+0.5)*ring.step,ring.radius,ring.span)
   cell+=1
 return out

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
