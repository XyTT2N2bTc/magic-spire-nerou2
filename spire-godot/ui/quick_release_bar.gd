extends RefCounted
const Queries=preload("res://ui/target_queries.gd")

# Release order, the browsed piece of the body details and the words of the exploration fireball.
# Targets, damage and availability always come from the current display facts.

# Finished words in `localization.keep`, ready to be written or joined with other pieces.
static func message(ui, key: String, fallback: String, params: Dictionary={}) -> String:
 return ui.localization.kept_text("ui.quick_release."+key,fallback,params)

static func first(offers: Array) -> Dictionary:
 return Queries.first_usable(offers)

# The browsing standing: the current strain rows of every hand card on its shown face.
static func _usable_targets(ui) -> Dictionary:
 return release_standing(Queries.facts(ui.view,"card").filter(func(c):return c.valid and c.payload.get("mode","")=="strain" and c.payload.free==ui.card_faces.get(c.payload.uid,false)))

# What a release row leaves of its target, -1.0 when it does not say: a bare-hand row carries the value
# itself (`payload.after`, a collar's preview has none), every other row its release_preview.after
# (projected by core/game_view.gd::build).
static func release_after(c: Dictionary) -> float:
 if String(c.payload.get("kind",""))=="manual": return float(c.payload.get("after",-1.0))
 return float(c.get("release_preview",{}).get("after",-1.0))

# Release standing (pure, reads no facts; rows already read are handed in): the valid rows merged
# per payload.target into {after}, the least release_after. A row that does not say adds its target
# without an after and the order then counts the current durability (no preview leaves it above the
# durability). Only presence and the minimum are used, so the row order never changes the result.
static func release_standing(rows: Array) -> Dictionary:
 var standing={}
 for c in rows:
  if not bool(c.get("valid",false)): continue
  var target=String(c.payload.get("target",""))
  var merged: Dictionary=standing.get(target,{})
  var after=release_after(c)
  if after>=0.0 and (not merged.has("after") or after<float(merged.after)): merged.after=after
  standing[target]=merged
 return standing

static func ordered_equipment(ui, body: Dictionary) -> Array:
 return _ordered_equipment(body,_usable_targets(ui))

# The one restraint order, shared by browsing the body details and the restraint picker
# (ui/main.gd::_restraint_frames). Five keys form a total order (ids are unique), so the result
# depends neither on the input order nor on sort stability: 1) 0 usable (in standing) and
# uncovered, 1 usable but covered, 2 unusable; 2) 0 when this release clears it (after == 0);
# 3) remaining ratio, after / maximum when usable, durability / maximum otherwise (maximum <= 0
# counts as 1), snapped to 1e-6; 4) sort_order; 5) id. The tightness tier is not a key.
static func _ordered_equipment(body: Dictionary, standing: Dictionary) -> Array:
 var entries=body.targets.values()
 var keys={}
 for e in entries:
  var usable=standing.has(e.id)
  var after=float(standing[e.id].get("after",e.durability)) if usable else float(e.durability)
  var maximum=float(e.maximum) if float(e.maximum)>0.0 else 1.0
  keys[e.id]=[(0 if e.get("covers",[]).is_empty() else 1) if usable else 2,0 if usable and after==0.0 else 1,snappedf(after/maximum,0.000001),e.sort_order]
 entries.sort_custom(func(a,b):
  var ka=keys[a.id];var kb=keys[b.id]
  for i in ka.size():
   if ka[i]!=kb[i]:return ka[i]<kb[i]
  return String(a.id)<String(b.id))
 return entries

# Browsing step of the body details (left and right arrows): the next piece of the region in the one
# release order, its part inspected and its card unfolded. With nothing browsed yet the first piece
# counts as the one on show. Display state only: no command, no card.
static func cycle(ui, region_id: String, direction: int) -> void:
 var region=ui._body_at(region_id)
 var ids=ordered_equipment(ui,region).map(func(e):return e.id)
 if ids.is_empty(): return
 var target=String(ids[posmod(maxi(0,ids.find(ui.quick_release_inspected))+direction,ids.size())])
 ui.keyboard_input.clear()
 for body in region.members:
  if body.targets.has(target):
   ui.selected_slot=body.id;break
 select(ui,target)
 ui.render(ui.view)
 reveal.call_deferred(ui)

# The only writer of the browsed piece (ui/main.gd::quick_release_inspected, "" = none). The body
# details unfold it; no choice, picker or tree reads it. Writes nothing else and draws nothing.
static func select(ui, target: String) -> void:
 ui.quick_release_inspected=target

static func reveal(ui) -> void:
 var card=ui.find_child("EquipmentCard_"+ui.quick_release_inspected,true,false)
 if card==null:return
 var scroll=card.get_parent()
 while scroll!=null and not scroll is ScrollContainer:scroll=scroll.get_parent()
 if scroll is ScrollContainer:scroll.ensure_control_visible(card)
