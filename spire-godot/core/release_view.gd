extends RefCounted

# Read-only presentation of existing physical layers and action previews.
const REGIONS=preload("res://data/equipment.gd").PANEL_REGIONS
const Replacement=preload("res://core/equipment_replacement.gd")

# Escape cards that release restraints without asking for a target, and the faces that do.
const OUTCOME_FACES={"full_escape":[false,true],"henshin":[false],"hannya_henshin":[false],"witch_authority":[false]}
# One trial per tie branch, each a whole card resolution: a fully dressed run costs about 40 ms a branch, so
# this is what keeps one query under a quarter second. Past it the untried pieces are undetermined.
const OUTCOME_BRANCHES=4

# {valid, reason, chance, complete, pieces:{id:{before,low,high}}, bind:{before,low,high}}. A fresh
# container that never depends on the seed and leaves no trace: ties are tried branch by branch, not
# rolled. low==high is a certain result and 0 means taken off. `chance` is the casting success chance and
# the durabilities are those of a successful cast.
static func outcome(g, payload: Dictionary) -> Dictionary:
 if payload.get("kind","")!="card" or bool(payload.get("free",false)) not in OUTCOME_FACES.get(payload.get("type",""),[]): return _refused("这张牌没有结果预览。")
 var chosen=g.command_fact({"kind":"card","params":payload})
 if chosen.is_empty(): return _refused("该行动已经失效，请重新选择。")
 if not chosen.valid: return _refused(chosen.reason)
 var chance=_cast_chance(g,chosen)
 var before=_durabilities(g)
 var bind_before=float(g.state.guard_bind.get("progress",0.0))
 var path: Array=[]
 var low={};var high={};var bind_low=g.CaptureBind.BIND_MAXIMUM;var bind_high=0.0
 var gone: Array=[]
 var complete=true
 for branch in range(OUTCOME_BRANCHES):
  var trial={"start":before,"path":path,"sizes":[],"stopped":false,"blocked_at":null,"gone":null}
  var end=_trial(g,chosen,trial)
  # A roll nobody enumerates matters only if some piece or the capture bar changed after it.
  var cut=trial.stopped or (trial.blocked_at!=null and trial.blocked_at!=end)
  if cut:
   complete=false
   gone=trial.gone
  for id in before:
   var left=float(end.pieces.get(id,0.0))
   low[id]=minf(low.get(id,left),left);high[id]=maxf(high.get(id,left),left)
  bind_low=minf(bind_low,end.bind);bind_high=maxf(bind_high,end.bind)
  var sizes: Array=trial.sizes
  var last=sizes.size()-1
  while last>=0 and path[last]+1>=sizes[last]: last-=1
  if last<0: break
  path.resize(last+1);path[last]+=1
  if branch==OUTCOME_BRANCHES-1:
   complete=false
   gone=trial.gone
 var pieces={}
 for id in before:
  # Only what was already off before the first open choice is certain in an incomplete answer.
  var settled=complete or id in gone
  pieces[id]={"before":before[id],"low":low[id] if settled else 0.0,"high":high[id] if settled else before[id]}
 # An untried branch may raise the bar as well as lower it, or start a capture the run does not have yet.
 if not complete:
  bind_low=0.0
  bind_high=g.CaptureBind.BIND_MAXIMUM if _bind_possible(g) else 0.0
 return {"valid":true,"reason":"","chance":chance,"complete":complete,"pieces":pieces,"bind":{"before":bind_before,"low":bind_low,"high":bind_high}}

static func _refused(reason: String) -> Dictionary:
 return {"valid":false,"reason":reason,"chance":0.0,"complete":true,"pieces":{},"bind":{}}

static func _cast_chance(g, chosen: Dictionary) -> float:
 var p=chosen.payload
 if not g.Cards.uses_magic(p): return 1.0
 return g.cast_view(g.Cards.cast_profile(g,p.type,chosen.mana>0,p.get("free"),p.get("uid",""))).chance

static func _durabilities(g) -> Dictionary:
 var result={}
 for item in g.action_targets(): result[item.id]=float(item.durability)
 return result

# Everything the answer reports about the run, read the same way at a blocked roll and at the end.
static func _reading(g) -> Dictionary:
 return {"pieces":_durabilities(g),"bind":float(g.state.guard_bind.get("progress",0.0))}

static func _bind_possible(g) -> bool:
 return g.state.phase=="battle" and (not g.state.guard_bind.is_empty() or g.state.enemies.any(func(e):return not e.gone and g.CaptureBind.kind(g,e)!=""))

# Every Game member a card resolution may write besides `state`, with the value a trial starts it at:
# scratch cleared, running records copied from live, and `_scene_start` kept since only the command
# path rewrites it. A fresh map per branch, because the branch mutates these containers.
static func _trial_start(g) -> Dictionary:
 return {
  "_resource_feedback":null,
  "_card_feedback":[],
  "_card_notices":[],
  "_equipment_read":{},
  "_equipment_index_issues":g._equipment_index_issues.duplicate(),
  "copy_router_failures":g.copy_router_failures.duplicate(),
  "debug_check_failures":g.debug_check_failures.duplicate(),
  "_rope_observing":false,
  "_rope_trial":false,
  "_capture_onset_equipment":false,
  "_copy_context":{},
  "_recovery_target":"",
  "_transition_log":g._transition_log.duplicate(),
  "_transition_written":g._transition_written.duplicate(true),
  "_energy_pressure_pending":false,
  "_card_energy_pressure_pending":0.0,
  "_capture_energy_pending":{},
  "_magic_failed":false,
  "_scene_start":g._scene_start,
 }

# One branch on a copy of the run: pay, settle the card, clean up, read. Nothing here returns early, and
# the caller of _run continues even if the card code fails, so the members are always put back.
static func _trial(g, chosen: Dictionary, trial: Dictionary) -> Dictionary:
 var original=g.state
 var start=_trial_start(g)
 var saved={}
 for name in start: saved[name]=g.get(name)
 g.state=Replacement.trial_copy(original)
 for name in start: g.set(name,start[name])
 g._outcome_trial=trial
 _run(g,chosen.duplicate(true))
 var end=_reading(g)
 # Pieces the branch removed are reported as 0, so compare them in the same form.
 if trial.blocked_at!=null:
  for id in trial.blocked_at.pieces:
   if not end.pieces.has(id): end.pieces[id]=0.0
 g._outcome_trial={}
 g.state=original
 for name in saved: g.set(name,saved[name])
 return end

static func _run(g, c: Dictionary) -> void:
 g.state.energy-=c.cost
 g._pay_mana(c.mana_payment)
 g.Cards.settle(g,c,g._card(c.payload.uid),true)
 g._cleanup()
 g.CaptureBind.observe(g)

# The first point where a branch leaves the certain path: remember what is already off.
static func _mark_open(g) -> void:
 if g._outcome_trial.gone!=null: return
 var left=_durabilities(g)
 g._outcome_trial.gone=g._outcome_trial.start.keys().filter(func(id):return left.get(id,0.0)<=0.0)

static func trial_pick(g, size: int) -> int:
 var trial=g._outcome_trial
 if trial.blocked_at!=null:
  trial.stopped=true
  return -1
 if size<=1: return 0
 _mark_open(g)
 var depth=trial.sizes.size()
 trial.sizes.append(size)
 if depth==trial.path.size(): trial.path.append(0)
 return trial.path[depth]

static func trial_blocked(g) -> void:
 if g._outcome_trial.blocked_at!=null: return
 _mark_open(g)
 g._outcome_trial.blocked_at=_reading(g)

static func regions(g, bodies: Array) -> Array:
 var result=[]
 for definition in REGIONS:
  var region=definition.duplicate(true)
  region.severity={}
  if definition.id in ["region_upper","region_lower"]:
   var upper=definition.id=="region_upper"
   region.severity={"label":"上身拘束严密度" if upper else "腿部拘束严密度","value":g.restraint_degree("arms" if upper else "legs"),"maximum":4.0}
  region.slots=[];region.targets={};region.sections=[];region.equipment=[];region.links=[]
  region.members=bodies.filter(func(body):return body.id in definition.members)
  var roots={}
  for body in region.members:
   region.slots.append_array(body.slots);region.targets.merge(body.targets)
   region.sections.append_array(body.sections);region.links.append_array(body.links)
   for e in body.equipment: roots[e.root_id if e.root_id!="" else e.id]=true
  region.equipment=region.targets.values();region.count=roots.size();region.occupied=region.count>0
  region.can_release=region.members.any(func(body):return body.can_release)
  result.append(region)
 return result

static func layers(g, e: Dictionary) -> Dictionary:
 var covers={}
 if not g.SpecialEquipment.is_special(e) and e.template!="link_rope":
  for slot in g.Equipment.contact_slots(e):
   var cover=g._outer_cover_at(e,slot)
   if not cover.is_empty(): covers[cover.id]=g._equipment_name(cover)
 var label="连接" if e.template=="link_rope" or e.has("parent_id") else ("附属" if e.get("part","") not in ["","body"] or e.has("shoulder_host") else ("内层" if not covers.is_empty() else "外层"))
 if g.SpecialEquipment.is_special(e): label="附属" if g.SpecialEquipment.is_reinforcement(e) else "主体"
 # cover_ids: the outer pieces' ids from the same dictionary as covers (same order and length,
 # pair by pair the same piece); read-only, read only by the restraint picker's frame hosts.
 return {"is_special":g.SpecialEquipment.is_special(e),"layer":e.get("layer",0),"covers":covers.values(),"cover_ids":covers.keys(),"layer_label":label}

static func preview(g, c: Dictionary) -> Dictionary:
 var p=c.payload
 var target=g._equipment(p.get("target",""))
 if target.is_empty(): return {}
 var result={"valid":c.valid,"reason":c.reason,"headline":"","change":"","note":"","method":{"strain":"挣扎","slip":"滑脱","magic_slip":"魔法滑脱","lower":"降低紧度"}.get(p.get("mode",""),""),"modifiers":[],"before":target.durability,"after":target.durability}
 if not c.valid: return result
 if p.get("mode","")=="unlock" or p.get("op","")=="unlock" or (p.kind=="item_use" and g.Tools.operation(g._item(p.item).get("type",""))=="unlock"):
  if g.Equipment.is_shackle(target):
   result.headline="开锁 → 整件取下";result.after=0.0
   var attached=_taken_along(g,target,{},result.after)
   if not attached.is_empty(): result.also=attached
   return result
  result.headline="已上锁 → 已开锁"
  result.note="开锁后，双臂自由时可取下。" if g.Equipment.lock_only(target) else "耐久与紧度保留。"
  return result
 if g.Equipment.lock_only(target):
  if p.kind=="manual": result.headline="整件取下"
  return result
 var damage=0.0
 var released={}
 var direct=false
 if p.has("preview"):
  var source=p.preview
  damage=source.damage+p.get("tool_bonus",{}).get("damage",0.0)
  if source.get("immune",false): result.modifiers.append("三档紧度 · 普通滑脱无效")
  for factor in [{"key":"lock_multiplier","label":"锁具"},{"key":"penalty","label":"目标限制"},{"key":"multiplier","label":"紧度"}]:
   var value=source.get(factor.key,1.0)
   if value<1.0: result.modifiers.append(factor.label+" ×"+g.DisplayNumbers.factor(value))
  if source.get("divisor",1.0)>1.0: result.modifiers.append("堆叠 ×"+g.DisplayNumbers.factor(1.0/source.divisor))
  if source.get("position",{}).get("factor",1.0)<1.0: result.modifiers.append("部位 ×"+g.DisplayNumbers.factor(source.position.factor))
  if source.get("release",false):
   released=g._strain_release_root(target)
   if not released.is_empty(): result.note="同时取下"+released.name+"。"
  if damage>0 and g.SpecialEquipment.unlocked_release(target,p.get("mode","")): damage=target.durability
 elif p.has("after"):
  # A hook sets the durability outright; every other lowering keeps the sealed-rope floor.
  direct=true
  damage=target.durability-(p.after if p.kind=="hook" else g.RopeArt.floor_value(g,target,p.after))
 elif p.has("damage"):
  damage=p.damage
 else: return {}
 if direct: result.after=maxf(0,target.durability-damage)
 else:
  result.after=_landing(g,target,p,damage)
  if not released.is_empty() and target.id in _broken_parts(g,released): result.after=0.0
 var also=_taken_along(g,target,released,result.after)
 if not also.is_empty(): result.also=also
 result.headline="耐久 %s → %s" % [g.number(result.before),g.number(result.after)]
 result.change="−"+g.number(result.before-result.after)
 if result.after==0:
  if result.note=="": result.note="解除连接" if target.template=="link_rope" or target.has("parent_id") else ("解除该部件" if target.get("root_id","")!="" and target.get("part","")!="body" else "整件取下")
 elif not target.has("parent_id") and not g.Equipment.is_shackle(target):
  var before_tier=g.tier(result.before,target.maximum);var after_tier=g.tier(result.after,target.maximum)
  if before_tier!=after_tier: result.note=(result.note+" · " if result.note!="" else "")+"紧度 %d档 → %d档" % [before_tier,after_tier]
 if c.mana>0: result.note=(result.note+" · " if result.note!="" else "")+"施法成功时"
 return result

# The broken body takes every part that cannot stand alone, whatever the hit itself removed.
static func _broken_parts(g, root: Dictionary) -> Array:
 var body=g._composite_body(root)
 return root.components.filter(func(part):return part.id==body.id or g._dependent_part(part)).map(func(part):return part.id)

# The other ids that leave with this hit: parts of a broken composite, what hangs on the removed piece
# (shoulder straps, its torso connection, a head harness), then the straps and links that lose what they
# are fastened to. Links come last, as any of the others may be one of their ends. The target itself is
# never listed.
static func _taken_along(g, target: Dictionary, released: Dictionary, after: float) -> Array:
 var root=released
 if root.is_empty() and after<=0.000001 and target.has("root_id") and target.get("part","")=="body": root=g._composite(target.root_id)
 var gone: Array=[] if root.is_empty() else _broken_parts(g,root)
 if after<=0.000001 and target.id not in gone: gone.append(target.id)
 if gone.is_empty(): return []
 for host in g.state.equipment:
  if host.id not in gone: continue
  for strap in host.get("shoulders",{}).get("pieces",[]):
   if g.Shoulders.falls(strap,after): gone.append(strap.id)
  var fed=g.Binding.connection(host)
  if not fed.is_empty(): gone.append(fed.id)
 for harness in g.state.composites:
  if g._harness_orphaned(harness,gone): gone.append_array(harness.components.map(func(part):return part.id).filter(func(id):return id not in gone))
 var owners=g.state.special_equipment.filter(func(item):return item.id not in gone)
 for strap in owners:
  if g.SpecialEquipment.is_reinforcement(strap) and not g._strap_held(strap,owners): gone.append(strap.id)
 var anchors=g.link_anchors().filter(func(item):return item.id not in gone)
 for link in g.state.links:
  if link.id not in gone and not g._link_held(link,anchors): gone.append(link.id)
 gone.erase(target.id)
 return gone

# Where the row's damage leaves the piece: the same delivery, block and landing rules settlement uses,
# applied to a copy. Only a card in play can be blocked, and one block covers all of its hits.
static func _landing(g, target: Dictionary, p: Dictionary, damage: float) -> float:
 var piece=target.duplicate(true)
 var bonus=float(p.get("tool_bonus",{}).get("damage",0.0)) if p.has("preview") else 0.0
 var card: bool=g.Cards.is_card_action(p) or p.kind=="chain"
 var kind: String=g.Cards.Rules.damage_type(p.type,p.get("free",false)) if card else (p.get("mode","") if p.has("preview") else p.get("damage_type",""))
 var hits=[[damage-bonus,kind]]
 if bonus>0: hits.append([bonus,"cut"])
 for hit in hits:
  if piece.durability<=0: break
  var delivered=g._delivered_damage(piece,hit[0],hit[1])
  if delivered==null: continue
  if card and g.RopeArt.blocks(g.RopeArt.card_block(g,piece),piece): delivered=0.0
  piece.merge(g._damage_landing(piece,delivered),true)
 return piece.durability
