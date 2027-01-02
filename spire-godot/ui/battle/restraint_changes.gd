extends RefCounted
# What one commit changed on the body (docs/spec/release-interface.md「拘束变化演出」): the one comparison
# of the view before it with the view after it, and what of the frames goes on one page. Pure: it reads
# the projected pieces (ui/target_queries.gd::equipment_entries), the picker's frame ids and the value of
# guard_bind, never a log, a sentence or a rule, and it knows no node.

const Queries=preload("res://ui/target_queries.gd")

# {frames:{frame id:{how, from, to, part}}, bind:{from, to} or {}}, or {} when there is nothing to show.
# `from` and `to` are the projected piece on either side ({} on the side without it), `part` the body
# group of the frame. `how` is new, lock, unlock, tighten, loosen or gone, for a piece with two changes the one
# that comes first here. A frame id is a piece, or one end of a link. To show are: a piece more or less, a
# tier or a lock that changed, and a bind that rose. A piece whose durability alone changed is listed with
# how "" (it is drawn as it is when something else opens the show) and never opens it.
static func between(before: Dictionary, after: Dictionary) -> Dictionary:
 var old=_pieces(before);var now=_pieces(after)
 var frames={};var told=false
 for id in now:
  var from: Dictionary=old.get(id,{}).get("piece",{});var to: Dictionary=now[id].piece
  var how=_how(from,to)
  if how=="" and float(from.durability)==float(to.durability) and float(from.maximum)==float(to.maximum): continue
  frames[id]={"how":how,"from":from,"to":to,"part":now[id].part}
  told=told or how!=""
 for id in old:
  if now.has(id): continue
  frames[id]={"how":"gone","from":old[id].piece,"to":{},"part":old[id].part};told=true
 var bind={"from":_bind(before),"to":_bind(after)}
 if bind.to<=bind.from: bind={}
 return {"frames":frames,"bind":bind} if told or not bind.is_empty() else {}

static func _how(from: Dictionary, to: Dictionary) -> String:
 if from.is_empty(): return "new"
 if bool(from.locked)!=bool(to.locked): return "lock" if bool(to.locked) else "unlock"
 if int(from.tier)!=int(to.tier): return "tighten" if int(to.tier)>int(from.tier) else "loosen"
 return ""

# Frame id -> {piece, part}, as ui/main.gd::_restraint_frames names its frames: the first part holding a
# piece has it, a link has one frame per part.
static func _pieces(view: Dictionary) -> Dictionary:
 var out={};var links=Queries.link_ids(view)
 for body in view.get("body_groups",[]):
  var entries=Queries.equipment_entries(body)
  for id in entries:
   var key=Queries.link_frame_id(String(id),String(body.id)) if links.has(String(id)) else String(id)
   if not out.has(key): out[key]={"piece":entries[id].equipment,"part":String(body.id)}
 return out

static func _bind(view: Dictionary) -> float:
 return float(view.get("guard_bind",{}).get("value",0.0))

# What a picker frame of the show tells, "" when its piece stays as it was.
static func told(frame: Dictionary) -> String:
 return String(frame.get("change",{}).get("how",""))

# What a change is called on its frame: a new piece under a cover is a stack, which the cover's "+n" tells.
static func called(how: String, stacked: bool) -> String:
 return "stack" if how=="new" and stacked else how

# What of the picker frames `frames` is drawn when one page holds `limit`: {frames, rest, pages, counts}.
# Up to the limit every frame; over it the changed ones, the frames they lie under (`cover`) and what
# is stacked behind a drawn one, so that its "+n" stays true. `rest` is the number of pieces left out. Still
# over it, `pages` splits them by region, in the order of the frames, {region: {frame id: true}}, for the
# regions with a change; a link stands on the page of either end. `counts` is the number of pieces per
# change, a new piece that only raises the "+n" of its cover under "stack".
static func on_show(frames: Array, limit: int) -> Dictionary:
 var kept=frames;var pages={};var counts={}
 if frames.size()>limit:
  var ids={}
  for f in frames:
   if told(f)=="": continue
   ids[f.id]=true
   if String(f.get("cover",""))!="": ids[f.cover]=true
  kept=frames.filter(func(f):return ids.has(f.id) or ids.has(f.host))
 if kept.size()>limit:
  for f in kept:
   if told(f)!="" and not pages.has(f.region): pages[f.region]={}
  for region in pages:
   var links={}
   for f in kept:
    if f.region==region and f.link!="": links[f.link]=true
   for f in kept:
    if f.region==region or links.has(f.link): pages[region][f.id]=true
 var seen={};var drawn={}
 for f in kept: drawn[f.target]=true
 var left={}
 for f in frames:
  if not drawn.has(f.target): left[f.target]=true
  var how=told(f)
  if how=="" or seen.has(f.target): continue
  seen[f.target]=true
  how=called(how,f.host!="")
  counts[how]=int(counts.get(how,0))+1
 return {"frames":kept,"rest":left.size(),"pages":pages,"counts":counts}
