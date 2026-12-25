extends RefCounted
# Pure layout of the restraint picker (docs/spec/release-interface.md「脱缚选择界面」): the centred
# portrait, the played card corner, one callout frame per restraint in two columns beside the
# portrait, and the leader from each part's ring to its frame. Static, no nodes, no reads: the
# caller passes the tokens (hit, gap_l, gap_m, coarse), the portrait aspect and the items
# (id, part, region, anchor in canvas coordinates, selectable). The tests call it directly.
#
# Invariants: frames are at least one hit tall, never overlap, stay inside the canvas and clear
# of the portrait and the card; inside a column frames keep their anchors' vertical order, so
# same-side leaders never cross; frames of one part are adjacent on one side and share one ring.

const CANVAS=Vector2(1600,900)
const RING_OUTER=0.28
const RING_INNER=0.14

static func frame_width(tokens: Dictionary) -> float:
 return float(tokens.hit)*(3.0 if bool(tokens.get("coarse",false)) else 4.0)

# Frames one column holds: floor((900 - 2 gap_l + gap_m) / (hit + gap_m)).
static func capacity(tokens: Dictionary) -> int:
 return int(floor((CANVAS.y-2.0*float(tokens.gap_l)+float(tokens.gap_m))/(float(tokens.hit)+float(tokens.gap_m))))

# The centred portrait: full height minus 2 gap_l, centred on the canvas midline, width from the
# base texture aspect (width / height).
static func portrait_rect(canvas: Vector2, tokens: Dictionary, aspect: float) -> Rect2:
 var height=canvas.y-2.0*float(tokens.gap_l)
 var width=height*aspect
 return Rect2((canvas.x-width)/2.0,float(tokens.gap_l),width,height)

# The played card at the top left corner, gap_l from both edges.
static func card_rect(tokens: Dictionary, card_size: Vector2) -> Rect2:
 return Rect2(Vector2(float(tokens.gap_l),float(tokens.gap_l)),card_size)

# Returns {frames:{id:Rect2}, side:{id:"left"|"right"}, order:[ids, left top-down then right],
# leaders:{id:[ring point, bend, frame point]}, rings:{part:Vector2}, ring_radius, pages:[region
# ids], page}. Over two columns' capacity the items are paged by region; `page` picks the region
# ("" = the first region holding a selectable item, else the first region).
static func layout(items: Array, portrait: Rect2, card: Rect2, tokens: Dictionary, page: String) -> Dictionary:
 var hit=float(tokens.hit);var gap=float(tokens.gap_m);var margin=float(tokens.gap_l)
 var cap=capacity(tokens)
 var pages=[]
 for item in items:
  if not String(item.region) in pages: pages.append(String(item.region))
 var shown=items
 if items.size()>2*cap:
  if not page in pages:
   page=String(pages[0])
   for item in items:
    if bool(item.get("selectable",false)): page=String(item.region);break
  shown=items.filter(func(item):return String(item.region)==page)
 else:
  pages=[pages[0]] if not pages.is_empty() else []
  page=""
 var mid=portrait.get_center().x
 # Parts in first-seen order; a part's side follows its anchor.
 var parts={};var part_order=[]
 for item in shown:
  var part=String(item.part)
  if not parts.has(part):
   parts[part]={"anchor":item.anchor,"items":[],"side":"left" if item.anchor.x<mid else "right"}
   part_order.append(part)
  parts[part].items.append(item)
 for side in ["left","right"]:
  var other="right" if side=="left" else "left"
  while _count(parts,side)>cap:
   var nearest="";var best=INF
   for part in part_order:
    if parts[part].side!=side: continue
    var d=absf(parts[part].anchor.x-mid)
    if d<best: best=d;nearest=part
   if nearest=="" or _count(parts,other)+parts[nearest].items.size()>cap: break
   parts[nearest].side=other
 var width=frame_width(tokens)
 var out={"frames":{},"side":{},"order":[],"leaders":{},"rings":{},"ring_radius":RING_OUTER*hit,"pages":pages,"page":page}
 for side in ["left","right"]:
  var x=portrait.position.x-hit-width if side=="left" else portrait.end.x+hit
  var column=part_order.filter(func(part):return parts[part].side==side)
  column.sort_custom(func(a,b):return parts[a].anchor.y<parts[b].anchor.y)
  var ids=[];var ideal=[]
  for part in column:
   for item in parts[part].items:
    ids.append(String(item.id));ideal.append(float(parts[part].anchor.y)-hit/2.0)
  var top=margin
  # A column sharing the card's horizontal span starts below the card.
  if Rect2(x,0,width,CANVAS.y).intersects(card): top=maxf(top,card.end.y+gap)
  var tops=[]
  for i in ids.size():
   tops.append(maxf(ideal[i],top if i==0 else tops[i-1]+hit+gap))
  for i in range(ids.size()-1,-1,-1):
   var limit=CANVAS.y-margin-hit if i==ids.size()-1 else tops[i+1]-gap-hit
   tops[i]=maxf(top if i==0 else margin,minf(tops[i],limit))
  var bend_x=portrait.position.x-hit/2.0 if side=="left" else portrait.end.x+hit/2.0
  for i in ids.size():
   var id=ids[i]
   var rect=Rect2(x,tops[i],width,hit)
   out.frames[id]=rect;out.side[id]=side;out.order.append(id)
   var item=shown.filter(func(entry):return String(entry.id)==id)[0]
   var ring: Vector2=parts[String(item.part)].anchor
   out.rings[String(item.part)]=ring
   var bend=Vector2(bend_x,rect.get_center().y)
   var start=ring+(bend-ring).normalized()*out.ring_radius if bend!=ring else ring
   var end=Vector2(rect.end.x if side=="left" else rect.position.x,rect.get_center().y)
   out.leaders[id]=[start,bend,end]
 return out

static func _count(parts: Dictionary, side: String) -> int:
 var n=0
 for part in parts:
  if parts[part].side==side: n+=parts[part].items.size()
 return n
