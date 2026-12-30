extends RefCounted

# 显示查询（docs/spec/candidate-removal.md「接口」T9；批 R4 落地、批 R5 收口）：只读一个 View 的显示事实。
# 无节点、无游戏、无跨刷新缓存——每次调用都从传入的 View 取事实。行动行索引（历史名 action_index.gd）已在 R5 删除。
# 事实表是扁平数组（core/game_view.gd::build 的 view.display_facts）：组取用按事实自带的 group 字段过滤，
# 显示点身份按事实自带的 key（形状键）取用——组名与显示键都只有一套命名，不再有行组→View 键的映射表。
# 纯显示查询（body_at／equipment_entries）语义不变。
const RELEASE_MODES=["tool","strain","slip","magic_slip","lower","unlock"]
# Non-restraint targets a release source can also aim at (stable target ids): the capture bar and
# the cell door.
const MIXED_TARGETS=["guard_bind","prison_door"]
# 拖放族键面（同一拖起语义的落点族）：与改动前 siblings 的字段面逐条一致。
const FAMILY_FIELDS=["kind","type","item","mode","action","free","form"]

# Debug-only observation is not query state or a cache; release never installs it.
static var _debug_read_observer: Callable=Callable()

static func debug_exchange_read_observer(observer: Callable) -> Callable:
 if not OS.is_debug_build(): return Callable()
 var previous=_debug_read_observer
 _debug_read_observer=observer
 return previous

static func _debug_observe_read(view: Dictionary, op: String, request: String, rows: Array) -> void:
 if not OS.is_debug_build() or not _debug_read_observer.is_valid(): return
 var stack=[]
 for frame in get_stack(): stack.append({"source":String(frame.get("source","")),"function":String(frame.get("function",""))})
 _debug_read_observer.call({"op":op,"request":request,"version":int(view.get("version",-1)),"phase":String(view.get("phase","")),"scope":view.get("display_fact_scope",[]).duplicate(),"rows":rows.duplicate(true),"stack":stack})

static func body_at(view: Dictionary, slot: String) -> Dictionary:
 for region in view.body_regions:
  if region.id==slot: return region
 for body in view.body_groups:
  if body.id==slot or slot in body.slots: return body
 return view.body_groups[0]

static func equipment_entries(body: Dictionary) -> Dictionary:
 var entries={}
 for section in body.sections:
  for e in section.equipment:
   if not entries.has(e.id): entries[e.id]={"equipment":e,"locations":[]}
   entries[e.id].locations.append(section.name)
 return entries

# 事实表（view.display_facts 的唯一读法）：非数组的旧式分组建投影视为空表。
static func all_facts(view: Dictionary) -> Array:
 var entries=view.get("display_facts",[])
 return entries if entries is Array else []

# 组取用（组名＝事实的 group 字段，与改动前的行组名同值）：取不到的组返回空表。
static func facts(view: Dictionary, group: String) -> Array:
 var rows=all_facts(view).filter(func(f):return String(f.get("group","action"))==group)
 _debug_observe_read(view,"group",group,rows)
 return rows

# 显示键的唯一取值点（事实自带的形状键；不含提交身份 id）。
static func fact_key(c: Dictionary) -> String:
 return String(c.get("key",""))

static func fact_by_key(view: Dictionary, key: String) -> Dictionary:
 if key=="": return {}
 var result={}
 for f in all_facts(view):
  if fact_key(f)==key:
   result=f
   break
 _debug_observe_read(view,"key",key,[] if result.is_empty() else [result])
 return result

# 组查询（显示侧）：字段按 payload 比较，语义与改动前的显示查询一致。
static func select(view: Dictionary, group: String, fields: Dictionary={}) -> Array:
 var result: Array=[]
 for f in facts(view,group):
  var matches=true
  for field in fields:
   if f.payload.get(field)!=fields[field]:
    matches=false
    break
  if matches: result.append(f)
 return result

static func find(view: Dictionary, group: String, fields: Dictionary={}) -> Dictionary:
 var matches=select(view,group,fields)
 return matches[0] if not matches.is_empty() else {}

# 首个可用项的唯一通道（销 DUP4，docs/spec/candidate-removal.md「接口」显示消费）：回退策略显式声明，不静默统一——
#  "first"＝快捷解除／身体详情／自由面：无可用时保留**首条**拒绝（改动前 target_queries.first_usable 的行为）；
#  "last"＝行动栏取项（改动前行动行索引 first_usable 的末条拒绝行为，R5 随行索引删除后由本参数承载）。
static func first_usable(offers: Array, fallback: String="first") -> Dictionary:
 for c in offers:
  if c.valid: return c
 if offers.is_empty(): return {}
 return offers[0] if fallback=="first" else offers.back()

# 拖放落点族：同组＋同族键（data 里出现的 FAMILY_FIELDS 键逐条相等）且 target 非空的显示事实。
# data 由 ui/drag_targets.gd::intent 按同一声明键面装配（原 siblings 的字段面）。
static func family_facts(view: Dictionary, data: Dictionary) -> Array:
 var group=String(data.get("group",""))
 if group=="": return []
 return facts(view,group).filter(func(f):
  if f.payload.get("target","")=="": return false
  for key in FAMILY_FIELDS:
   if data.has(key) and f.payload.get(key)!=data[key]: return false
  return true)

static func body_cards(view: Dictionary, body: Dictionary, uid: String) -> Array:
 return body_cards_from(select(view,"card",{"uid":uid}),body)

# Part ownership of preselected card rows (one card's select result): filter to the body, merge
# one row per physical target and face, order by the body's equipment. Callers that cover many
# parts select once and call this per part, so a click never rescans the fact table per part.
static func body_cards_from(rows: Array, body: Dictionary) -> Array:
 var includes_neck=body.id=="neck" or body.get("members",[]).any(func(member):return member.id=="neck")
 var choices=rows.filter(func(c):return c.payload.slot in body.slots or ((includes_neck or c.payload.get("mode","")=="tool") and body.targets.has(c.payload.target)))
 var seen={};var unique=[]
 for c in choices:
  # Merge a physical target per face, preferring a usable candidate without reordering it.
  var key=(c.payload.target if c.payload.target!="" or body.id=="neck" else c.payload.slot)+str(c.payload.free)
  if not seen.has(key):
   seen[key]=unique.size();unique.append(c)
  elif c.valid and not unique[seen[key]].valid:
   unique[seen[key]]=c
 var order=equipment_entries(body).keys()
 unique.sort_custom(func(a,b):return order.find(a.payload.target)<order.find(b.payload.target))
 return unique

static func single_body_card(view: Dictionary, body: Dictionary, uid: String, free: bool) -> Dictionary:
 var entries=equipment_entries(body)
 if entries.size()!=1:return {}
 var choices=body_cards(view,body,uid).filter(func(c):return c.payload.free==free)
 if choices.size()!=1 or not entries.has(choices[0].payload.target):return {}
 return choices[0]

# 拖放候选（批 R4）：卡面按 uid／自由面、动作按类型／形态、已解析动作按拖放族取显示事实。
static func drag_facts(view: Dictionary, data: Dictionary, version: int) -> Array:
 if data.get("version",-1)!=version:return []
 if data.has("card_uid"):
  var out=select(view,"card",{"uid":data.card_uid,"free":data.get("free",false)})
  if not data.get("free",false):out.append_array(select(view,"prison",{"action":"unlock","uid":data.card_uid}))
  var seen=[]
  return out.filter(func(c):
   if not c.payload.has("hand_uid") or c.payload.get("self_target",false):return true
   var key=[c.payload.target,c.payload.slot]
   if key in seen:return false
   seen.append(key);return true)
 if data.has("action_type"):
  return select(view,"attack",{"type":data.action_type,"form":data.get("form",0)})
 # Legacy drag payloads list display keys (first-turn equipment strips, explicit key lists).
 # Resolve them against display facts in caller order, keeping duplicates and dropping misses.
 if data.has("fact_keys") or data.has("self_action_key"):
  var keys: Array=data.get("fact_keys",[])
  if keys.is_empty() and data.has("self_action_key"): keys=[data.self_action_key]
  var found=[]
  for key in keys:
   var fact=fact_by_key(view,String(key))
   if not fact.is_empty(): found.append(fact)
  return found
 return family_facts(view,data)

# Restraints a source can aim at (the one "targets a restraint" judgement): a card source
# ({card_uid, free, version}) reads its card rows once, a fireball source ({action_type:"fireball",
# form, version}) its drag facts once, a bare-hand source ({kind:"manual", version}) the manual group
# once; a stale version gives none. Each source reads only its own group, so no source ever offers
# another one's rows. The prison door's unlock rows are never read here.
static func release_offers(view: Dictionary, source: Dictionary, version: int) -> Array:
 if source.get("version",-1)!=version: return []
 var ids=restraint_ids(view)
 var links=link_ids(view)
 if source.has("card_uid"): return release_offers_from(select(view,"card",{"uid":source.card_uid,"free":source.get("free",false)}),ids,links)
 if source.get("kind","")=="manual": return release_offers_from(facts(view,"manual"),ids,links)
 return release_offers_from(drag_facts(view,source,version),ids,links)

# Restraint ids on the body: the keys of every body group's targets (equipment and link ids only,
# never part ids; core/game_view.gd::body_groups). The only derivation of this set.
static func restraint_ids(view: Dictionary) -> Dictionary:
 var ids={}
 for body in view.get("body_groups",[]):
  for id in body.get("targets",{}): ids[id]=true
 return ids

# Link ids on the body: the ids of every body group's `links` entries (link ropes; their two ends
# sit on different slots, core/game_view.gd::body_groups). Stable ids only; the only derivation.
static func link_ids(view: Dictionary) -> Dictionary:
 var ids={}
 for body in view.get("body_groups",[]):
  for e in body.get("links",[]): ids[String(e.id)]=true
 return ids

# The picker frame id of a link end: the link id and the body group id of that end.
static func link_frame_id(target: String, body_id: String) -> String:
 return target+"__"+body_id

# The picker frame id a release row lands on, the only frame attribution: its target, or for a
# link (`links`, link_ids) the end on the body group holding the row's slot (a card row always
# carries `slot`, core/game.gd::COMMAND_KEYS card). A row without a slot (a fireball or bare-hand one)
# acts on the whole link, so every end carries it: it lands on the end `body_id` names, or without
# one on the first end in view.body_groups order (the picker's frame order).
static func release_frame_id(view: Dictionary, payload: Dictionary, links: Dictionary, body_id: String="") -> String:
 var target=String(payload.get("target",""))
 if not links.has(target): return target
 var slot=String(payload.get("slot",""))
 if slot!="": return link_frame_id(target,String(body_at(view,slot).id))
 if body_id!="": return link_frame_id(target,body_id)
 for body in view.get("body_groups",[]):
  if equipment_entries(body).has(target): return link_frame_id(target,String(body.id))
 return target

# Filter of already-read rows: a card row whose mode is a release mode, a fireball self-release
# row (attack, fireball, no enemy) or a bare-hand row (manual), whose target is a restraint id
# (restraint_ids; a tool row aimed at a body part and the capture bar, a mixed target beside them,
# are not); one row per target, or for a link id in `links` one row per (target, slot): the first
# usable row, in the place of the target's first row, or that first row when none is usable.
# Reads nothing (same shape as body_cards_from).
static func release_offers_from(rows: Array, ids: Dictionary, links: Dictionary={}) -> Array:
 var out=[];var seen={}
 for c in rows:
  var p=c.payload
  var target=String(p.get("target",""))
  if not ids.has(target): continue
  var card=String(p.get("kind",""))=="card" and String(p.get("mode","")) in RELEASE_MODES
  var fireball=String(p.get("kind",""))=="attack" and String(p.get("type",""))=="fireball" and String(p.get("enemy",""))==""
  var manual=String(p.get("kind",""))=="manual"
  if not (card or fireball or manual): continue
  var key=target+"|"+String(p.get("slot","")) if links.has(target) else target
  if not seen.has(key):
   seen[key]=out.size();out.append(c)
  elif bool(c.valid) and not bool(out[seen[key]].valid):
   out[seen[key]]=c
 return out

static func equipment_choices(view: Dictionary, data: Dictionary, version: int, body: Dictionary) -> Array:
 return equipment_choices_from(drag_facts(view,data,version),body)

# Part ownership of preselected non-card drop-family rows (one drag_facts result): rows on the
# body's equipment, first row per physical target. Callers that cover many parts read the rows
# once and call this per part, so a sync never rescans the fact table per part.
static func equipment_choices_from(rows: Array, body: Dictionary) -> Array:
 var out=[];var seen=[]
 for c in rows:
  var target=c.payload.get("target","")
  if target in seen or not body.targets.has(target):continue
  seen.append(target);out.append(c)
 return out

static func release_choices(view: Dictionary, body: Dictionary, data: Dictionary, version: int) -> Array:
 if not data.has("card_uid") or data.get("version",-1)!=version:return []
 return body_cards(view,body,data.card_uid).filter(func(c):
  return c.payload.get("mode","") in RELEASE_MODES and c.payload.free==data.get("free",false) and body.targets.has(c.payload.target))

# Quick release takes card sources only (release_choices needs `card_uid`): a fireball source gives
# no offer, so the tile stays unusable. A fireball's self-release enters the restraint picker
# instead (ui/main.gd::_open_restraint_pick), the one path for it.
static func release_candidate(view: Dictionary, body: Dictionary, target: String, data: Dictionary, version: int) -> Dictionary:
 return first_usable(release_choices(view,body,data,version).filter(func(c):return c.payload.target==target))
