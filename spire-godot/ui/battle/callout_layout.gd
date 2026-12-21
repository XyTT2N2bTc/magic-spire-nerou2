extends RefCounted
# Pure layout of the restraint picker (docs/spec/release-interface.md「脱缚选择界面」): the centred
# portrait, the played card corner, one callout frame per restraint in two columns beside the
# portrait, and the leader from each part's ring to its frame. Static, no nodes, no reads: the
# caller passes the tokens (hit, gap_l, gap_m, coarse), the portrait aspect and the items
# (id, part, region, anchor in canvas coordinates, selectable, link: the link id of a link end
# frame or ""). The tests call it directly.
#
# Invariants: frames are at least one hit tall, never overlap, stay inside the canvas and clear
# of the portrait and the card; inside a column frames keep their anchors' vertical order, so
# same-side leaders never cross; frames of one part are adjacent on one side and share one ring.
# A link's end frames are placed first: their parts are pinned to one side (the first end's) and
# never moved by the capacity balance, and the two frames sit next to each other, joined by a
# connector on the column's outer edge; the remaining parts then spread by their anchors.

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
# leaders:{id:[ring point, bend, frame point]}, rings:{part:Vector2}, links:{link id:[frame point,
# outer point, outer point, frame point]}, ring_radius, pages:[region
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
 # Link ends first: every part holding an end of one link joins the side of its first end, pinned
 # (never moved by the balance below); those parts form one unit kept together in the column.
 var unit={};var pinned={}
 for item in shown:
  var link=String(item.get("link",""))
  if link=="": continue
  var part=String(item.part)
  if not unit.has(link): unit[link]=String(pinned.get(part,part))
  var lead=String(unit[link])
  parts[part].side=parts[lead].side
  pinned[part]=lead
 for side in ["left","right"]:
  var other="right" if side=="left" else "left"
  while _count(parts,side)>cap:
   var nearest="";var best=INF
   for part in part_order:
    if parts[part].side!=side or pinned.has(part): continue
    var d=absf(parts[part].anchor.x-mid)
    if d<best: best=d;nearest=part
   if nearest=="" or _count(parts,other)+parts[nearest].items.size()>cap: break
   parts[nearest].side=other
 var width=frame_width(tokens)
 var out={"frames":{},"side":{},"order":[],"leaders":{},"rings":{},"links":{},"ring_radius":RING_OUTER*hit,"pages":pages,"page":page}
 for side in ["left","right"]:
  var x=portrait.position.x-hit-width if side=="left" else portrait.end.x+hit
  var column=part_order.filter(func(part):return parts[part].side==side)
  column.sort_custom(func(a,b):return parts[a].anchor.y<parts[b].anchor.y)
  # A link's parts stay together at the place of its first part in the column.
  var grouped=[]
  for part in column:
   if part in grouped: continue
   var lead=String(pinned.get(part,""))
   grouped.append_array([part] if lead=="" else column.filter(func(p):return String(pinned.get(p,""))==lead))
  column=grouped
  # The first part of each link unit in the column (keyed by its lead), read once per column.
  var head={}
  for part in column:
   if pinned.has(part) and not head.has(pinned[part]): head[pinned[part]]=part
  var ids=[];var ideal=[]
  for k in column.size():
   var part=column[k]
   var list: Array=parts[part].items.duplicate()
   # Inside a link unit the end frames meet at the parts' boundary: the upper part lists its link
   # end last, the lower part first.
   if pinned.has(part):
    var ends=list.filter(func(item):return String(item.get("link",""))!="")
    var rest=list.filter(func(item):return String(item.get("link",""))=="")
    var upper=k+1<column.size() and String(pinned.get(column[k+1],""))==String(pinned[part])
    list=rest+ends if upper else ends+rest
   # A link unit packs from its first part's anchor, so its frames stay contiguous.
   var from=part
   if pinned.has(part): from=head[pinned[part]]
   for item in list:
    ids.append(String(item.id));ideal.append(float(parts[from].anchor.y)-hit/2.0)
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
 # Connectors: one per link with two shown end frames, along the outer edge of their column.
 var ends_of={}
 for item in shown:
  var link=String(item.get("link",""))
  if link!="" and out.frames.has(String(item.id)): ends_of[link]=ends_of.get(link,[])+[String(item.id)]
 for link in ends_of:
  if ends_of[link].size()<2: continue
  var a=String(ends_of[link][0]);var b=String(ends_of[link][1])
  var left=out.side[a]=="left"
  var dx=-gap if left else gap
  var pa=Vector2(out.frames[a].position.x if left else out.frames[a].end.x,out.frames[a].get_center().y)
  var pb=Vector2(out.frames[b].position.x if left else out.frames[b].end.x,out.frames[b].get_center().y)
  out.links[link]=[pa,pa+Vector2(dx,0),pb+Vector2(dx,0),pb]
 return out

static func _count(parts: Dictionary, side: String) -> int:
 var n=0
 for part in parts:
  if parts[part].side==side: n+=parts[part].items.size()
 return n
