extends RefCounted
# Pure layout of the restraint picker (docs/spec/release-interface.md「脱缚选择界面」): the centred
# portrait, the played card corner and the arc template of callout frames around the portrait.
# Static, no nodes, no reads, no randomness and no clock: the caller passes the tokens (hit,
# gap_s, gap_m, gap_l, coarse, optional region order, `plate` when the corner holds the overview plate
# of a look-only source), the portrait and card rects, the items
# (id, part, region, anchor in canvas coordinates, grade clears|open|blocked|view, read only to pick the
# default page, link: the link id of a link end frame or "", host: the frame id a covered piece
# stacks behind or "") and the avoid
# rects (canvas rects of the mixed targets raised in place for this choice, clipped to what shows;
# empty when there are none). Items arrive in body group order, inside a part in the one
# restraint order. The same input gives the same output field by field; an empty avoid list gives
# the output of a layout that never had one. The tests call it directly.
#
# Steps (fixed order): units (a part spreads one frame per shown piece while the body holds at most
# SPREAD_MAX frames counted by pieces, else folds to one frame; a link is one unit of its end
# frames and never folds) -> room (per side: the free vertical spans of its column once every avoid
# rect reaching that column, grown by gap_s, is cut out, and the rows K_side they hold; a side no
# avoid rect reaches keeps the whole span and K) -> sides (links first, then parts split at the
# portrait midline by anchor x, then balance moves only the part next to the cut toward frame
# counts in proportion to K_left : K_right; over its K_side a side folds its busiest part, then
# moves a link, else pages by region) -> one fixed template of rows per side (even pitch,
# staggered, bowed round the portrait; with free spans the rows are dealt to the spans, each laid
# out the same way inside its span) -> units take rows by anchor y -> two-segment
# leaders (horizontal first run, bend from the STAG table) with deterministic repairs (swap single
# rows, swap units, lambda 1 / 0.5 / 0, fold a block, try link sides; at most REPAIR_BUDGET
# placements per call, counted, then the best found so far stays) -> stacks, drawn frames (the
# front frame, a stack's back frame and the stack's outer rect) and the overlay geometry of every
# frame that carries "+n".
#
# Invariants: slots (= click areas) are at least one hit tall, never overlap, stay on the canvas,
# clear of the portrait, the card and the region tabs, and at least gap_s clear of every avoid
# rect; every item is shown exactly once, in its own frame or in one frame's stack (over the
# pages when it pages); a side never holds more than its K_side frames; frames of one part are
# adjacent on one side and share one ring; leaders without a link crossing the cut never cross and
# never pass through a frame.

const CANVAS=Vector2(1600,900)
const RING_OUTER=0.28
const RING_INNER=0.14
const SPREAD_MAX=14
# Drawn frame (desktop / coarse): every frame, link end and overlay card draws this size whatever
# its state; nothing scales it.
const DRAWN={false:Vector2(224,56),true:Vector2(264,84)}
# A stack's back frame is the drawn size shifted this far right and down from its front frame
# (desktop / coarse). The edges it shows right of and below the front frame only say that more
# pieces lie under it (their count is a tag on the front frame); the stack's outer rect is centred
# vertically in its slot (frame_rects).
const STACK_SHIFT={false:Vector2(8,8),true:Vector2(10,10)}
# Slot floor (desktop / coarse), the click area, as the rows were laid out with (rows, pitch and
# leaders depend on it). Width = gap_s + drawn + back frame shift + spare: desktop 4 + 224 + 8 +
# 18.4, coarse 6 + 264 + 10 + 11.84. Height (raised to hit when hit is taller) = drawn + back frame
# shift + spare: desktop 56 + 8 + 5.6, coarse 84 + 10 + 7.04.
# Kept as plain floats (not Vector2, which stores float32) so the rows see the same slot values as
# before the drawn size changed.
const SLOT_W={false:254.4,true:291.84}
const SLOT_H={false:69.6,true:101.04}
# Arc: minimum offset from the portrait edge, bow amplitude, stagger scale.
const ARC={false:{"omin":40.0,"oamp":190.0,"jx":1.0},true:{"omin":28.0,"oamp":80.0,"jx":0.6}}
const BOW_K=0.9
# Stagger tables per side (cycled by row index, the two sides differ) and bend shares.
const JX={"left":[14,-20,16,-10,22,-14],"right":[-16,18,-12,20,-18,12]}
const JY={"left":[-6,10,-12,8,-10,6],"right":[8,-10,12,-6,10,-8]}
const STAG={"left":[0.32,0.62,0.45,0.80,0.55,0.30],"right":[0.55,0.30,0.75,0.42,0.60,0.35]}
const LAMBDAS=[1.0,0.5,0.0]
# Placements (one side at one lambda, default or trial) one layout call may compute. The repairs
# stop once it is spent and keep the best found so far; the fallbacks start no new attempt. A
# count, never a clock: the same input gives the same output.
const REPAIR_BUDGET=200 # from 200 up the measured inputs lay out the same as with no cap

# The centred portrait: full height minus 2 gap_l, centred on the canvas midline, width from the
# base texture aspect (width / height).
static func portrait_rect(canvas: Vector2, tokens: Dictionary, aspect: float) -> Rect2:
 var height=canvas.y-2.0*float(tokens.gap_l)
 var width=height*aspect
 return Rect2((canvas.x-width)/2.0,float(tokens.gap_l),width,height)

# The played card at the top left corner, gap_l from both edges.
static func card_rect(tokens: Dictionary, card_size: Vector2) -> Rect2:
 return Rect2(Vector2(float(tokens.gap_l),float(tokens.gap_l)),card_size)

# The overview plate of a look-only source (ui/battle/restraint_summary.gd) in the same corner, for
# `tabs` of its region lines standing as page tabs, 0 while one screen holds every frame. Desktop or
# coarse size PLATE, never narrower than its two hit-wide keys side by side; a tab is a hit high
# where a line is PLATE_LINE, so a paged plate grows by the difference.
const PLATE={false:Vector2(200,264),true:Vector2(236,356)}
const PLATE_LINE={false:24.0,true:28.0}
static func plate_rect(tokens: Dictionary, tabs: int=0) -> Rect2:
 var coarse=bool(tokens.get("coarse",false));var hit=float(tokens.hit)
 var size: Vector2=PLATE[coarse]
 return card_rect(tokens,Vector2(maxf(size.x,hit*2.0+float(tokens.gap_l)),size.y+float(tabs)*(hit-float(PLATE_LINE[coarse]))))

# Slot size (click area: SLOT_W x SLOT_H, the height raised to hit), row pitch floor and rows per side for
# the tokens.
static func sizes(tokens: Dictionary) -> Dictionary:
 var coarse=bool(tokens.get("coarse",false))
 var gs=float(tokens.gap_s);var hit=float(tokens.hit)
 var ws=float(SLOT_W[coarse])
 var hs=maxf(hit,float(SLOT_H[coarse]))
 var span=CANVAS.y-2.0*float(tokens.gap_l)
 return {"ws":ws,"hs":hs,"span":span,"k":int(floor((span+gs)/(hs+gs))),"pitch_min":hs+gs,"pcap":2.4*hs}

# Returns {frames:{id:Rect2 slot}, drawn:{id:Rect2 front frame}, back:{stacked id:Rect2 back frame},
# outer:{id:Rect2 the stack's bounding rect, = drawn without a stack}, side:{id:"left"|"right"},
# order:[focus order],
# stacks:{shown id:[stacked ids]}, expand:{shown id:{dir, cols, cards, stay, view, scroll}},
# leaders:{id:[ring point, bend, join point]}, rings:{part:Vector2}, links:{link id:[points]},
# ring_radius, mode:"spread"|"fold", folded:[parts], pages:[regions], page, crossings, lambda, repairs}.
# avoid: canvas rects the slots keep gap_s clear of (see header); [] changes nothing.
static func layout(items: Array, portrait: Rect2, card: Rect2, tokens: Dictionary, page: String, avoid: Array=[]) -> Dictionary:
 var out=_with_fallbacks(items,portrait,card,tokens,page,avoid)
 _finish(out,tokens)
 return out

# Fallback chain: default; crossings left while a spread block exists -> fold the busiest block
# (repeat); crossings left with links -> every side choice of the links whose ends straddle the
# cut (at most 2^4), the fewest crossings wins, ties keep the default.
static func _with_fallbacks(items: Array, portrait: Rect2, card: Rect2, tokens: Dictionary, page: String, avoid: Array) -> Dictionary:
 # Placements left for this call (counted, see REPAIR_BUDGET).
 var budget={"n":REPAIR_BUDGET}
 var room=_room(tokens,sizes(tokens),portrait,avoid)
 var o=_once(items,portrait,card,tokens,page,{},[],budget,room)
 var folds=[]
 while int(o.crossings)>0 and int(budget.n)>0:
  var big=_busiest(o.units,o.rank,[])
  if big=="": break
  folds.append(big)
  o=_once(items,portrait,card,tokens,page,{},folds,budget,room)
  o.repairs=int(o.repairs)+folds.size()
 if int(o.crossings)>0 and not o.link_side.is_empty():
  var mid=portrait.get_center().x
  var keys=[]
  for link in o.link_side:
   var ends: Array=o.link_items[link]
   if ends.size()==2 and (ends[0].anchor.x<mid)!=(ends[1].anchor.x<mid): keys.append(link)
  var best=o
  for combo in range(1<<keys.size()):
   var forced=o.link_side.duplicate()
   for i in keys.size(): forced[keys[i]]="right" if (combo>>(keys.size()-1-i))&1 else "left"
   if forced==o.link_side: continue
   if int(budget.n)<=0: break
   var c=_once(items,portrait,card,tokens,page,forced,folds,budget,room)
   if int(c.count.left)>int(room.caps.left) or int(c.count.right)>int(room.caps.right): continue
   if int(c.crossings)<int(best.crossings): best=c
   if int(best.crossings)==0: break
  o=best
 return o

# The part with the most frames among those with two or more (ties: earlier body group), "".
static func _busiest(units: Dictionary, rank: Dictionary, among: Array) -> String:
 var pick="";var size=1
 for part in units:
  if not among.is_empty() and not part in among: continue
  var n=int(units[part])
  if n>size or (n==size and n>=2 and pick!="" and int(rank[part])<int(rank[pick])): pick=part;size=n
 return pick if size>=2 else ""

static func _once(items: Array, portrait: Rect2, card: Rect2, tokens: Dictionary, page: String, force_sides: Dictionary, force_fold: Array, budget: Dictionary, room: Dictionary) -> Dictionary:
 var hit=float(tokens.hit);var gs=float(tokens.gap_s);var gm=float(tokens.gap_m);var gl=float(tokens.gap_l)
 var size=sizes(tokens)
 var mid=portrait.get_center().x
 var radius=RING_OUTER*hit
 # Parts (non-link items, item order) and links (end items, first-seen order); rank = body group
 # order (first appearance of the part among all items).
 var rank={};var anchor={};var region={};var pieces={};var link_items={}
 for item in items:
  var part=String(item.part)
  if not rank.has(part): rank[part]=rank.size();anchor[part]=item.anchor;region[part]=String(item.region)
  var link=String(item.get("link",""))
  if link!="": link_items[link]=link_items.get(link,[])+[item]
  else: pieces[part]=pieces.get(part,[])+[item]
 var total=0
 for part in pieces: total+=pieces[part].size()
 for link in link_items: total+=link_items[link].size()
 var spread=total<=SPREAD_MAX
 # Shown pieces per part: in spread a piece whose host is a shown frame of its own part stacks.
 var shown={}
 for part in pieces:
  var ids=pieces[part].map(func(it):return String(it.id))
  var stacked={}
  if spread:
   for it in pieces[part]:
    var host=String(it.get("host",""))
    if host!="" and host in ids and host!=String(it.id): stacked[String(it.id)]=host
  # A host must itself be shown: a piece whose host stacks keeps its own frame.
  for id in stacked.keys():
   if stacked.has(stacked[id]): stacked.erase(id)
  shown[part]=pieces[part].filter(func(it):return not stacked.has(String(it.id)))
 var units={}
 for part in pieces: units[part]=1 if (not spread or part in force_fold) else shown[part].size()
 var pages=[];var band=card.end.y
 var links=link_items.keys()
 var res=_sides(units,links,link_items,anchor,rank,mid,room.caps,spread)
 if res.is_empty():
  var found=[]
  for item in items:
   if not String(item.region) in found: found.append(String(item.region))
  var order: Array=tokens.get("regions",[])
  pages=order.filter(func(r):return r in found)+found.filter(func(r):return not r in order)
  if not page in pages:
   page=String(pages[0])
   for r in pages:
    if items.any(func(it):return String(it.region)==r and String(it.get("grade","open"))!="blocked"): page=r;break
  units={}
  for part in pieces:
   if region[part]==page: units[part]=1
  links=links.filter(func(l):return link_items[l].any(func(it):return String(it.region)==page))
  # The tabs stand under the played card, or are lines of the overview plate, which grows for them.
  band=plate_rect(tokens,pages.size()).end.y if bool(tokens.get("plate",false)) else card.end.y+gm+float(pages.size())*hit+float(pages.size()-1)*gm
  res=_sides(units,links,link_items,anchor,rank,mid,room.caps,false)
  if res.is_empty(): res=_sides_forced(units,links,link_items,anchor,rank,mid)
 else: page=""
 var side: Dictionary=res.side;var link_side: Dictionary=res.link_side;units=res.units
 if not force_sides.is_empty():
  for link in link_side: link_side[link]=force_sides.get(link,link_side[link])
 var folded=[]
 for part in units:
  if pieces[part].size()>=2 and int(units[part])==1 and (not spread or shown[part].size()>=2 or part in force_fold): folded.append(part)
 var out={"frames":{},"drawn":{},"back":{},"outer":{},"side":{},"order":[],"stacks":{},"expand":{},"leaders":{},"rings":{},"links":{},
  "ring_radius":radius,"mode":"spread" if spread else "fold","folded":folded,"pages":pages,"page":page,
  "crossings":0,"lambda":1.0,"repairs":0,"units":units,"rank":rank,"link_side":link_side,"link_items":link_items,
  "count":{"left":0,"right":0},"part_of":{},"anchor_of":{}}
 var fixed=[]
 for s in ["left","right"]:
  # Units of this side by anchor y (a link by its ends' mean; ties by body group order).
  var seq=[]
  for part in units:
   if side[part]==s: seq.append({"y":float(anchor[part].y),"r":float(rank[part]),"kind":"part","key":part})
  for link in links:
   if link_side[link]!=s: continue
   var ends: Array=link_items[link]
   var y=0.0;var r=INF
   for it in ends: y+=float(it.anchor.y)/float(ends.size());r=minf(r,float(rank[String(it.part)]))
   seq.append({"y":y,"r":r-0.5,"kind":"link","key":link})
  seq.sort_custom(func(a,b):return a.y<b.y or (a.y==b.y and a.r<b.r))
  var k=0
  for u in seq: k+=int(units[u.key]) if u.kind=="part" else link_items[u.key].size()
  out.count[s]=k
  if k==0: continue
  var xs=[]
  for u in seq:
   if u.kind=="part": xs.append(float(anchor[u.key].x))
   else:
    for it in link_items[u.key]: xs.append(float(it.anchor.x))
  var xb=(xs.min()-radius-gs) if s=="left" else (xs.max()+radius+gs)
  var rows=_template(tokens,size,s,k,portrait,card,xb,band,room[s])
  # memo: per-lambda tables of leaders and their crossing / through-slot facts, keyed by leader id
  # (anchor index * rows + row; aid numbers every anchor of this side); unit_frames: the frames of
  # each unit. They live for this side of this call only.
  var aid={}
  for u in seq:
   var ats=[anchor[u.key]] if u.kind=="part" else link_items[u.key].map(func(it):return it.anchor)
   for at in ats:
    if not aid.has(at): aid[at]=aid.size()
  var ctx={"s":s,"rows":rows,"xb":xb,"hit":hit,"radius":radius,"units":units,"anchor":anchor,"link_items":link_items,"rank":rank,"fixed":fixed,"shown":shown,"aid":aid,"lids":aid.size()*k,"memo":{},"unit_frames":{},"budget":budget}
  var blocky=seq.any(func(u):return _block(u,units))
  var best={}
  for lam in LAMBDAS:
   if not best.is_empty() and int(budget.n)<=0: break
   var cur=_build(ctx,seq,lam,0)
   var moves=0
   while int(cur.bad)>0 and blocky and int(budget.n)>0:
    var improved={}
    var sq: Array=cur.seq
    var blk=sq.map(func(u):return _block(u,units))
    for a in sq.size():
     if not cur.inv.has(a): continue
     for b in sq.size():
      if a==b: continue
      if not (blk[a] or blk[b]): continue
      if int(budget.n)<=0: break
      var trial=sq.duplicate();trial[a]=sq[b];trial[b]=sq[a]
      var c=_build(ctx,trial,lam,int(cur.bad))
      if int(c.bad)<int(cur.bad): improved=c;break
     if not improved.is_empty(): break
    if improved.is_empty(): break
    cur=improved;moves+=1
   cur.lam=lam;cur.moves=moves
   best=cur
   if int(cur.bad)==0: break
  out.lambda=minf(float(out.lambda),float(best.lam))
  out.repairs=int(out.repairs)+int(best.swaps)+int(best.moves)
  var frames: Array=best.frames
  for i in frames.size():
   var f: Dictionary=frames[i]
   var item: Dictionary=f.item if not f.single else shown[best.assign[i]][0]
   var id=String(item.id)
   out.frames[id]=rows[i];out.side[id]=s;out.leaders[id]=best.L[i]
   out.part_of[id]=String(item.part);out.anchor_of[id]=best.anchors[i]
   out.rings[String(item.part)]=anchor[String(item.part)]
   fixed.append([best.L[i][0],best.L[i][1]]);fixed.append([best.L[i][1],best.L[i][2]])
 # Stacks: a folded part's first piece carries every other piece; in spread a host carries the
 # pieces that name it. One output for both modes.
 for part in units:
  if part in folded:
   var first=String(shown[part][0].id)
   var rest=pieces[part].map(func(it):return String(it.id)).filter(func(id):return id!=first)
   if out.frames.has(first) and not rest.is_empty(): out.stacks[first]=rest
  elif spread:
   for it in pieces[part]:
    if it in shown[part]: continue
    var host=String(it.host)
    if out.frames.has(host): out.stacks[host]=out.stacks.get(host,[])+[String(it.id)]
 out.crossings=_crossings(out.leaders)
 return out

# A unit that moves as a block in the repair swaps: a link, or a part spread over two or more rows.
static func _block(u: Dictionary, units: Dictionary) -> bool:
 return u.kind=="link" or int(units[u.key])>=2

# Free room per side: {left: spans, right: spans, caps: {left: K_left, right: K_right}}. A span is
# [top, bottom] of the column left free by the avoid rects that reach it (grown by gap_s), at least
# one slot tall; a side no avoid rect reaches has no spans (the whole column) and K rows.
static func _room(tokens: Dictionary, size: Dictionary, portrait: Rect2, avoid: Array) -> Dictionary:
 var gs=float(tokens.gap_s);var gl=float(tokens.gap_l);var hs=float(size.hs)
 var out={"left":[],"right":[],"caps":{"left":int(size.k),"right":int(size.k)}}
 var columns={"left":Rect2(0.0,0.0,portrait.position.x,CANVAS.y),"right":Rect2(portrait.end.x,0.0,CANVAS.x-portrait.end.x,CANVAS.y)}
 for s in columns:
  var cuts=[]
  for r in avoid:
   var g: Rect2=r.grow(gs)
   if g.has_area() and g.intersects(columns[s]): cuts.append(g)
  if cuts.is_empty(): continue
  var spans=[[gl,CANVAS.y-gl]]
  for g in cuts:
   var next=[]
   for sp in spans:
    if g.end.y<=sp[0] or g.position.y>=sp[1]: next.append(sp);continue
    if g.position.y>sp[0]: next.append([sp[0],g.position.y])
    if g.end.y<sp[1]: next.append([g.end.y,sp[1]])
   spans=next
  spans=spans.filter(func(sp):return sp[1]-sp[0]>=hs)
  spans.sort_custom(func(a,b):return a[0]<b[0])
  var cap=0
  for sp in spans: cap+=int(floor((sp[1]-sp[0]+gs)/float(size.pitch_min)))
  out[s]=spans if not spans.is_empty() else [[gl,gl]]
  out.caps[s]=cap
 return out

# Rows of one side: slot rects from the fixed template for k rows (see header). With free spans
# the rows go to the spans one at a time, each to the span with the most room per row among those
# not yet full (ties: the upper), and each span lays its rows out like the whole column, kept
# inside the span.
static func _template(tokens: Dictionary, size: Dictionary, s: String, k: int, portrait: Rect2, card: Rect2, xb: float, band: float, spans: Array) -> Array:
 var hs=float(size.hs)
 var p=0.0 if k==1 else minf(float(size.pcap),(float(size.span)-hs)/float(k-1))
 var room=maxf(0.0,(p-float(size.pitch_min))/2.0) if k>1 else 0.0
 var rows=[]
 if spans.is_empty():
  for i in k:
   var jy=clampf(float(JY[s][i%6]),-room,room)
   rows.append(_row(tokens,size,s,i,CANVAS.y/2.0+(float(i)-float(k-1)/2.0)*p+jy,portrait,card,xb,band))
  return rows
 var n=[]
 n.resize(spans.size());n.fill(0)
 for r in k:
  var pick=-1;var best=-INF
  for full in [false,true]:
   for j in spans.size():
    var length=float(spans[j][1])-float(spans[j][0])
    if not full and int(floor((length+float(tokens.gap_s))/float(size.pitch_min)))<=int(n[j]): continue
    var per=length/float(int(n[j])+1)
    if per>best: best=per;pick=j
   if pick>=0: break
  n[pick]=int(n[pick])+1
 var i=0
 for j in spans.size():
  var a=float(spans[j][0]);var b=float(spans[j][1]);var kj=int(n[j])
  var pj=0.0 if kj<=1 else minf(float(size.pcap),(b-a-hs)/float(kj-1))
  var rj=maxf(0.0,(pj-float(size.pitch_min))/2.0) if kj>1 else 0.0
  for m in kj:
   var jy=clampf(float(JY[s][i%6]),-rj,rj)
   var yc=clampf((a+b)/2.0+(float(m)-float(kj-1)/2.0)*pj+jy,a+hs/2.0,b-hs/2.0)
   rows.append(_row(tokens,size,s,i,yc,portrait,card,xb,band))
   i+=1
 return rows

# One row of the template: the slot centred at yc, offset from the portrait by the bow at yc plus
# the stagger of row i, kept off the card band and on the canvas.
static func _row(tokens: Dictionary, size: Dictionary, s: String, i: int, yc: float, portrait: Rect2, card: Rect2, xb: float, band: float) -> Rect2:
 var coarse=bool(tokens.get("coarse",false))
 var arc: Dictionary=ARC[coarse]
 var hit=float(tokens.hit);var gm=float(tokens.gap_m);var gl=float(tokens.gap_l)
 var hs=float(size.hs);var ws=float(size.ws)
 var half=(float(size.span)-hs)/2.0
 var bow_min=sqrt(1.0-BOW_K*BOW_K)
 var u=clampf((yc-CANVAS.y/2.0)/half,-1.0,1.0) if half>0.0 else 0.0
 var bow=sqrt(maxf(0.0,1.0-pow(BOW_K*u,2.0)))
 var off=float(arc.omin)+float(arc.oamp)*(bow-bow_min)/(1.0-bow_min)+float(JX[s][i%6])*float(arc.jx)
 var top=yc-hs/2.0
 var x=0.0
 if s=="left":
  if top<band+gm: off=minf(off,portrait.position.x-(card.end.x+gm)-ws)
  off=minf(off,portrait.position.x-gl-ws)
  off=maxf(off,maxf(gm,portrait.position.x-xb+hit/4.0))
  x=portrait.position.x-off-ws
 else:
  off=minf(off,CANVAS.x-gl-ws-portrait.end.x)
  off=maxf(off,maxf(gm,xb-portrait.end.x+hit/4.0))
  x=portrait.end.x+off
 return Rect2(x,top,ws,hs)

# Frames of a unit sequence: a part block lists its shown pieces, a single part one frame
# (swappable), a link its ends by anchor y (ties by body group order). Returns [frames, unit index
# of each frame]; the frames of a unit are built once per side (ctx.unit_frames).
static func _frames_of(ctx: Dictionary, seq: Array) -> Array:
 var frames=[];var fu=PackedInt32Array()
 var cache: Dictionary=ctx.unit_frames
 for ui in seq.size():
  var u: Dictionary=seq[ui]
  var key=String(u.kind)+":"+String(u.key)
  if not cache.has(key): cache[key]=_unit_frames(ctx,u)
  var list: Array=cache[key]
  frames.append_array(list)
  for f in list: fu.append(ui)
 return [frames,fu]

static func _unit_frames(ctx: Dictionary, u: Dictionary) -> Array:
 var frames=[]
 if u.kind=="part":
  var n=int(ctx.units[u.key])
  for j in n: frames.append({"part":u.key,"single":n==1,"item":ctx.shown[u.key][j] if n>1 else {},"anchor":ctx.anchor[u.key]})
 else:
  var ends: Array=ctx.link_items[u.key].duplicate()
  ends.sort_custom(func(a,b):return a.anchor.y<b.anchor.y or (a.anchor.y==b.anchor.y and int(ctx.rank[String(a.part)])<int(ctx.rank[String(b.part)])))
  for it in ends: frames.append({"part":String(it.part),"single":false,"item":it,"anchor":it.anchor})
 return frames

# The leader of an anchor on row i at lam (ring point, bend, join point), memoised in the table of
# the current lambda (ctx.L, set by _build) under its leader id.
static func _leader(ctx: Dictionary, lid: int, a: Vector2, i: int, lam: float) -> Array:
 var tab: Array=ctx.L
 var v=tab[lid]
 if v!=null: return v
 var rect: Rect2=ctx.rows[i];var s=String(ctx.s);var xb=float(ctx.xb);var hit=float(ctx.hit);var r=float(ctx.radius)
 var e=Vector2(rect.end.x if s=="left" else rect.position.x,rect.get_center().y)
 var run=absf(xb-e.x)-hit/4.0
 var bx=xb-lam*float(STAG[s][i%6])*run if s=="left" else xb+lam*float(STAG[s][i%6])*run
 var d=Vector2(bx,e.y)-a
 var dl=d.length()
 if dl==0.0: dl=1.0
 v=[a+d/dl*r,Vector2(bx,e.y),e]
 tab[lid]=v
 return v

# Tables of one lambda, indexed by leader id (and a pair of them, first * ids + second): L leaders,
# P crossings of two leaders (-1 = not yet), F first-run crossings (2 = not yet), O facts of one
# leader (see _own).
static func _tables(ctx: Dictionary, lam: float) -> void:
 var memo: Dictionary=ctx.memo
 if not memo.has(lam):
  var n: int=ctx.lids
  var L=[];L.resize(n)
  var O=[];O.resize(n)
  var P=PackedInt32Array();P.resize(n*n);P.fill(-1)
  var F=PackedByteArray();F.resize(n*n);F.fill(2)
  memo[lam]={"L":L,"P":P,"F":F,"O":O}
 var t: Dictionary=memo[lam]
 ctx.L=t.L;ctx.P=t.P;ctx.F=t.F;ctx.O=t.O

# Leader ids (anchor index * rows + row) of an anchor sequence; ctx.aid holds every anchor of the side.
static func _lids(ctx: Dictionary, anchors: Array) -> PackedInt32Array:
 var aid: Dictionary=ctx.aid;var k: int=ctx.rows.size()
 var out=PackedInt32Array();out.resize(anchors.size())
 for i in anchors.size(): out[i]=int(aid[anchors[i]])*k+i
 return out

# Crossings and leaders through slots of one side (against itself and the leaders already placed
# on the other side); inv = unit indices involved. With limit > 0 the count stops once it reaches
# limit (the caller only asks whether the placement beats limit).
static func _bad(ctx: Dictionary, lids: PackedInt32Array, anchors: Array, fu: PackedInt32Array, lam: float, limit: int) -> Dictionary:
 var bad: int=0;var inv={}
 var k: int=lids.size();var n_ids: int=ctx.lids
 var pair: PackedInt32Array=ctx.P;var own: Array=ctx.O
 for i in k:
  var li: int=lids[i]
  var Li: Array=_leader(ctx,li,anchors[i],i,lam)
  var base: int=li*n_ids
  for j in range(i+1,k):
   var lj: int=lids[j]
   var n: int=pair[base+lj]
   if n<0:
    var Lj: Array=_leader(ctx,lj,anchors[j],j,lam)
    n=int(seg_cross(Li[0],Li[1],Lj[0],Lj[1]))+int(seg_cross(Li[0],Li[1],Lj[1],Lj[2]))+int(seg_cross(Li[1],Li[2],Lj[0],Lj[1]))+int(seg_cross(Li[1],Li[2],Lj[1],Lj[2]))
    pair[base+lj]=n
   if n>0: bad+=n;inv[fu[i]]=true;inv[fu[j]]=true
  var o=own[li]
  if o==null: o=_own(ctx,Li,i);own[li]=o
  var nf: int=o[0]
  if nf>0: bad+=nf;inv[fu[i]]=true
  for j in o[1]: bad+=1;inv[fu[i]]=true;inv[fu[j]]=true
  if limit>0 and bad>=limit: break
 return {"bad":bad,"inv":inv}

# Facts of one leader on row i: crossings with the other side's placed leaders and the rows
# (other than i) it passes through.
static func _own(ctx: Dictionary, L: Array, i: int) -> Array:
 var p0: Vector2=L[0];var p1: Vector2=L[1];var p2: Vector2=L[2]
 var n=0
 for b in ctx.fixed: n+=int(seg_cross(p0,p1,b[0],b[1]))+int(seg_cross(p1,p2,b[0],b[1]))
 var through=[]
 var rows: Array=ctx.rows
 for j in rows.size():
  if j!=i and (seg_rect(p0,p1,rows[j]) or seg_rect(p1,p2,rows[j])): through.append(j)
 return [n,through]

# One placement at lambda: single-frame units swap rows while their first runs cross (each swap
# shortens the total, guard k^3), then the crossings and through-slot count (limit: see _bad).
static func _build(ctx: Dictionary, seq: Array, lam: float, limit: int) -> Dictionary:
 ctx.budget.n=int(ctx.budget.n)-1
 _tables(ctx,lam)
 var ff=_frames_of(ctx,seq)
 var frames: Array=ff[0];var fu: PackedInt32Array=ff[1]
 var k: int=frames.size()
 var assign=[];var anchors=[];var singles=PackedInt32Array()
 assign.resize(k);anchors.resize(k)
 for i in k:
  var f: Dictionary=frames[i]
  assign[i]=f.part;anchors[i]=f.anchor
  if f.single: singles.append(i)
 var swaps: int=0;var n_ids: int=ctx.lids;var ns: int=singles.size()
 var lids=_lids(ctx,anchors)
 var first: PackedByteArray=ctx.F
 var aid: Dictionary=ctx.aid
 while true:
  var pi: int=-1;var pj: int=-1
  for ii in ns:
   var i: int=singles[ii];var li: int=lids[i]
   for jj in range(ii+1,ns):
    var j: int=singles[jj];var lj: int=lids[j]
    var x: int=first[li*n_ids+lj]
    if x==2:
     var Li: Array=_leader(ctx,li,anchors[i],i,lam);var Lj: Array=_leader(ctx,lj,anchors[j],j,lam)
     x=1 if seg_cross(Li[0],Li[1],Lj[0],Lj[1]) else 0;first[li*n_ids+lj]=x
    if x==1: pi=i;pj=j;break
   if pi>=0: break
  if pi<0 or swaps>=k*k*k: break
  var t=assign[pi];assign[pi]=assign[pj];assign[pj]=t
  var ta=anchors[pi];anchors[pi]=anchors[pj];anchors[pj]=ta
  lids[pi]=int(aid[anchors[pi]])*k+pi;lids[pj]=int(aid[anchors[pj]])*k+pj
  swaps+=1
 var b=_bad(ctx,lids,anchors,fu,lam,limit)
 var leaders=[]
 for i in k: leaders.append(_leader(ctx,lids[i],anchors[i],i,lam))
 return {"frames":frames,"assign":assign,"anchors":anchors,"L":leaders,"bad":b.bad,"inv":b.inv,"seq":seq,"lam":lam,"swaps":swaps}

# Sides: links by their ends' mean x, parts split at the cut by anchor x, then balance moves the
# part next to the cut while the weighted difference left * K_right - right * K_left shrinks
# (equal capacities: the plain difference); over its K_side a spread side folds its busiest
# block, else a link moves to the other side (each at most once per link); {} when nothing fits.
static func _sides(units_in: Dictionary, links: Array, link_items: Dictionary, anchor: Dictionary, rank: Dictionary, mid: float, caps: Dictionary, spread: bool) -> Dictionary:
 var kl=int(caps.left);var kr=int(caps.right)
 var units=units_in.duplicate()
 var order=units.keys()
 order.sort_custom(func(a,b):return anchor[a].x<anchor[b].x or (anchor[a].x==anchor[b].x and int(rank[a])<int(rank[b])))
 var link_side={}
 for link in links:
  var x=0.0
  for it in link_items[link]: x+=float(it.anchor.x)/float(link_items[link].size())
  link_side[link]="left" if x<mid else "right"
 var moved=0
 while true:
  var cut=order.filter(func(p):return anchor[p].x<mid).size()
  var counts=func(c: int) -> Array:
   var l=0;var r=0
   for i in order.size():
    if i<c: l+=int(units[order[i]])
    else: r+=int(units[order[i]])
   for link in link_side:
    if link_side[link]=="left": l+=link_items[link].size()
    else: r+=link_items[link].size()
   return [l,r]
  while true:
   var lr=counts.call(cut);var d=lr[0]*kr-lr[1]*kl
   if d==0: break
   var n=-1
   if d>0 and cut>0: n=cut-1
   elif d<0 and cut<order.size(): n=cut+1
   else: break
   var lr2=counts.call(n)
   if absi(lr2[0]*kr-lr2[1]*kl)<absi(d): cut=n
   else: break
  var lr=counts.call(cut)
  if lr[0]<=kl and lr[1]<=kr:
   var side={}
   for i in order.size(): side[order[i]]="left" if i<cut else "right"
   return {"side":side,"link_side":link_side,"units":units}
  var over="left" if lr[0]-kl>lr[1]-kr else "right"
  var overset=order.slice(0,cut) if over=="left" else order.slice(cut)
  if spread:
   var big=_busiest(units,rank,overset)
   if big!="": units[big]=1;continue
  var cand=link_side.keys().filter(func(l):return link_side[l]==over)
  if not cand.is_empty() and moved<links.size():
   var pick=cand[0];var best=INF
   for l in cand:
    var x=0.0
    for it in link_items[l]: x+=float(it.anchor.x)/float(link_items[l].size())
    if absf(x-mid)<best: best=absf(x-mid);pick=l
   link_side[pick]="right" if over=="left" else "left"
   moved+=1
   continue
  return {}
 return {}

# Last resort inside one page: the plain cut, unbalanced. Reached when one region's page holds more
# frames than both sides take: stacked pieces on the limb parts plus about five links into that
# region on touch, about nine on desktop, with no avoid rect, the cell door or the capture bar (the
# two are never raised together: the bar exists only in battle, the door row only in prison). A side
# then gets more rows than its K_side and its slots overlap, so some frames can be fully covered.
static func _sides_forced(units: Dictionary, links: Array, link_items: Dictionary, anchor: Dictionary, rank: Dictionary, mid: float) -> Dictionary:
 var side={};var link_side={}
 for part in units: side[part]="left" if anchor[part].x<mid else "right"
 for link in links: link_side[link]="left" if link_items[link][0].anchor.x<mid else "right"
 return {"side":side,"link_side":link_side,"units":units}

# Proper crossings between any two leaders (segments sharing only an end do not count).
static func _crossings(leaders: Dictionary) -> int:
 var ids=leaders.keys();var n=0
 for a in ids.size():
  for b in range(a+1,ids.size()):
   var la: Array=leaders[ids[a]];var lb: Array=leaders[ids[b]]
   for i in 2:
    for j in 2:
     if seg_cross(la[i],la[i+1],lb[j],lb[j+1]): n+=1
 return n

# Orientation tests written out (hot path); segments whose boxes are apart never cross.
static func seg_cross(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> bool:
 if maxf(a.x,b.x)<minf(c.x,d.x) or maxf(c.x,d.x)<minf(a.x,b.x) or maxf(a.y,b.y)<minf(c.y,d.y) or maxf(c.y,d.y)<minf(a.y,b.y): return false
 var ex=b.x-a.x;var ey=b.y-a.y
 var d1=ex*(c.y-a.y)-ey*(c.x-a.x);var d2=ex*(d.y-a.y)-ey*(d.x-a.x)
 if d1*d2>= -1e-9: return false
 var fx=d.x-c.x;var fy=d.y-c.y
 return (fx*(a.y-c.y)-fy*(a.x-c.x))*(fx*(b.y-c.y)-fy*(b.x-c.x))< -1e-9

# A segment entering the open interior of `r`.
static func seg_rect(a: Vector2, b: Vector2, r: Rect2) -> bool:
 var x0=r.position.x;var y0=r.position.y;var x1=r.end.x;var y1=r.end.y
 if maxf(a.x,b.x)<=x0 or minf(a.x,b.x)>=x1 or maxf(a.y,b.y)<=y0 or minf(a.y,b.y)>=y1: return false
 if (a.x>x0 and a.x<x1 and a.y>y0 and a.y<y1) or (b.x>x0 and b.x<x1 and b.y>y0 and b.y<y1): return true
 var c0=r.position;var c1=Vector2(x1,y0);var c2=r.end;var c3=Vector2(x0,y1)
 return seg_cross(a,b,c0,c1) or seg_cross(a,b,c1,c2) or seg_cross(a,b,c2,c3) or seg_cross(a,b,c3,c0)

# Drawn frames (frame_rects), focus order, link connectors (ending on the end frames' drawn outside
# edges) and the overlay geometry of every frame with a stack.
static func _finish(out: Dictionary, tokens: Dictionary) -> void:
 var gm=float(tokens.gap_m)
 for id in out.frames:
  var rects=frame_rects(out.frames[id],String(out.side[id]),out.stacks.has(id),tokens)
  out.drawn[id]=rects.front;out.outer[id]=rects.outer
  if out.stacks.has(id): out.back[id]=rects.back
 for s in ["left","right"]:
  var ids=out.frames.keys().filter(func(id):return out.side[id]==s)
  ids.sort_custom(func(a,b):return out.frames[a].position.y<out.frames[b].position.y)
  out.order.append_array(ids)
 for link in out.link_items:
  var ends=out.link_items[link].map(func(it):return String(it.id)).filter(func(id):return out.frames.has(id))
  if ends.size()<2: continue
  ends.sort_custom(func(a,b):return out.frames[a].position.y<out.frames[b].position.y)
  var left=out.side[ends[0]]=="left"
  var a: Rect2=out.frames[ends[0]];var b: Rect2=out.frames[ends[1]]
  # The outside run stands gap_m outside the slots' outside edges (inside no slot); each end run
  # crosses its own slot's margin to the drawn frame's outside edge, on the slot's centre line.
  var xo=minf(a.position.x,b.position.x)-gm if left else maxf(a.end.x,b.end.x)+gm
  var oa: Rect2=out.outer[ends[0]];var ob: Rect2=out.outer[ends[1]]
  var pa=Vector2(oa.position.x if left else oa.end.x,a.get_center().y)
  var pb=Vector2(ob.position.x if left else ob.end.x,b.get_center().y)
  out.links[link]=[pa,Vector2(xo,pa.y),Vector2(xo,pb.y),pb]
 for id in out.stacks: out.expand[id]=expand(out.frames[id],out.outer[id],out.side[id],out.stacks[id].size(),tokens)
 for key in ["units","rank","link_side","link_items","count","part_of","anchor_of"]: out.erase(key)

# The one geometry of what a frame draws inside its slot: {front, back, outer}. The front frame is
# DRAWN; with a stack the back frame is DRAWN shifted STACK_SHIFT right and down, so the front
# frame covers its top left. outer bounds both (= front without a stack). Its inner edge (toward
# the portrait) sits gap_s in from the slot's inner edge whether stacked or not: on the left side
# that edge is the back frame's right edge, on the right side the front frame's left edge, so the
# leader joins the stack where it joins a plain frame. outer is centred vertically in the slot. An
# overlay card (card=true, never stacked) is the front frame from the card rect's inner edge.
static func frame_rects(slot: Rect2, side: String, stacked: bool, tokens: Dictionary, card: bool=false) -> Dictionary:
 var coarse=bool(tokens.get("coarse",false))
 var size: Vector2=DRAWN[coarse]
 var shift: Vector2=STACK_SHIFT[coarse] if stacked and not card else Vector2.ZERO
 var gs=0.0 if card else float(tokens.gap_s)
 var x=slot.end.x-gs-size.x-shift.x if side=="left" else slot.position.x+gs
 var outer=Rect2(x,slot.get_center().y-(size.y+shift.y)/2.0,size.x+shift.x,size.y+shift.y)
 return {"front":Rect2(outer.position,size),"back":Rect2(outer.position+shift,size),"outer":outer}

# Overlay geometry for a shown frame with m stacked pieces: cards of the drawn size, click height
# hit, pitch hit + gap_s, first column aligned with the inner edge of the shown frame's stack
# (`outer`, see frame_rects); down when
# it fits below, else up; else the mouse uses two columns (the second toward the portrait, gap_m
# apart); touch keeps one column in the larger room and scrolls. stay = slot plus every card (or
# the visible window), so the pointer never leaves it between the frame and the cards.
static func expand(slot: Rect2, outer: Rect2, side: String, m: int, tokens: Dictionary) -> Dictionary:
 var coarse=bool(tokens.get("coarse",false))
 var hit=float(tokens.hit);var gs=float(tokens.gap_s);var gm=float(tokens.gap_m);var gl=float(tokens.gap_l)
 var w=float(DRAWN[coarse].x)
 var q=hit+gs
 var below=CANVAS.y-gl-(slot.end.y+gs)
 var above=slot.position.y-gs-gl
 var need=float(m)*q-gs
 var dir="down";var cols=1;var scroll=false
 if need<=below: dir="down"
 elif need<=above: dir="up"
 elif not coarse and float(ceili(m/2.0))*q-gs<=below: cols=2
 elif not coarse and float(ceili(m/2.0))*q-gs<=above: cols=2;dir="up"
 else:
  scroll=true;dir="down" if below>=above else "up"
 var per=ceili(m/2.0) if cols==2 else m
 var x0=outer.end.x-w if side=="left" else outer.position.x
 var step=(w+gm)*(1.0 if side=="left" else -1.0)
 var cards=[]
 for i in m:
  var col=i/per;var row=i%per
  var y=slot.end.y+gs+float(row)*q if dir=="down" else slot.position.y-float(row+1)*q
  cards.append(Rect2(x0+float(col)*step,y,w,hit))
 var view=Rect2()
 if scroll:
  var room=below if dir=="down" else above
  view=Rect2(x0,slot.end.y+gs,w,room) if dir=="down" else Rect2(x0,slot.position.y-gs-room,w,room)
 var stay=slot
 if scroll: stay=stay.merge(view)
 else:
  for c in cards: stay=stay.merge(c)
 return {"dir":dir,"cols":cols,"cards":cards,"stay":stay,"view":view,"scroll":scroll}

# Top-left of the restraint picker's detail panel (ui/main.gd::_position_term; `place` is
# ui/battle/restraint_picker.gd::_detail_place's, which says what each key holds): a panel of
# `size` clamped to `bounds`, tried `gap` off `anchor` or off the open overlay (`place.region`).
# The places and their level-by-level ranking are stated in docs/spec/release-interface.md
# 「脱缚选择界面」; `tries` and `rank` below list them in that order. Pure: no nodes, no reads; the
# same input gives the same output.
static func detail_place(anchor: Rect2, size: Vector2, place: Dictionary, bounds: Rect2, gap: float) -> Vector2:
 var left=String(place.get("side","right"))=="left"
 var low=bounds.position
 var high=Vector2(maxf(bounds.position.x,bounds.end.x-size.x),maxf(bounds.position.y,bounds.end.y-size.y))
 var top=anchor.position.y
 var edge=anchor.position.x if left else anchor.end.x-size.x
 var tries=[Vector2(_beside(anchor,size.x,gap,left),top),Vector2(edge,anchor.end.y+gap),Vector2(edge,top-gap-size.y),Vector2(_beside(anchor,size.x,gap,not left),top)]
 var region: Rect2=place.get("region",Rect2())
 if region.has_area(): tries.append_array([Vector2(_beside(region,size.x,gap,not left),top),Vector2(_beside(region,size.x,gap,left),top)])
 var pad=float(place.get("pad",0.0))
 var best=Vector2.ZERO;var best_rank=[]
 for t in tries:
  var at: Vector2=t.clamp(low,high)
  var r=Rect2(at,size)
  var grown=r.grow(pad)
  var leader=0.0
  for path in place.get("paths",[]):
   for k in range(1,path.size()): leader+=_inside_length(path[k-1],path[k],grown)
  var last=1.0 if place.get("last",[]).any(func(c):return r.intersects(c)) else 0.0
  # Array < compares element by element: the first level that differs decides.
  var rank=[r.intersection(anchor).get_area(),_shared(r,place.get("cards",[])),_shared(r,place.get("rings",[])),leader,last]
  if best_rank.is_empty() or rank<best_rank: best=at;best_rank=rank
 return best

# The x of a panel `width` wide, `gap` off `r`: left of it when `left`, else right of it.
static func _beside(r: Rect2, width: float, gap: float, left: bool) -> float:
 return r.position.x-gap-width if left else r.end.x+gap

# The area `r` shares with each rect of `rects`, summed.
static func _shared(r: Rect2, rects: Array) -> float:
 var area=0.0
 for a in rects: area+=r.intersection(a).get_area()
 return area

# Length of the segment a-b inside `r` (Liang-Barsky clip); 0 when it stays outside.
static func _inside_length(a: Vector2, b: Vector2, r: Rect2) -> float:
 var d=b-a
 var t0=0.0;var t1=1.0
 for e in [[-d.x,a.x-r.position.x],[d.x,r.end.x-a.x],[-d.y,a.y-r.position.y],[d.y,r.end.y-a.y]]:
  var p=float(e[0]);var q=float(e[1])
  if p==0.0:
   if q<0.0: return 0.0
  elif p<0.0: t0=maxf(t0,q/p)
  else: t1=minf(t1,q/p)
 return maxf(0.0,t1-t0)*d.length()
