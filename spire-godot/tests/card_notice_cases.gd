extends RefCounted
# The cards a commit reports as given, changed or taken away (core/game.gd::_card_notice): the result of a
# real commit against the difference of the decks around it.
const Game=preload("res://tests/game_fixture.gd")
const Departure=preload("res://tests/departure_cases.gd")
const Events=preload("res://tests/event_cases.gd")
const Draw=preload("res://tests/event_draw_cases.gd")
const Boss=preload("res://tests/boss_relic_cases.gd")
const Hannya=preload("res://tests/hannya_cases.gd")
const Give=preload("res://tests/curse_cases.gd")
const ROLES=["original","witch"]
const CUBE="desire_cube_pro_max"

class RejectCommit extends Game:
 var reject=false
 # The most cards noted at one time, read after a failure to tell that it came late enough to matter.
 var noted=0
 func _card_notice(how: String, card: Dictionary, from: String="") -> void:
  super._card_notice(how,card,from);noted=maxi(noted,_card_notices.size())
 func validate() -> String:
  return "card notice rollback probe" if reject else super.validate()

static func run(t) -> void:
 written_entries(t)
 silent_entries(t)
 trial_runs(t)
 failed_commit(t)
 failed_execution(t)
 outside_the_save(t)
 kept_through_takeover(t)

static func fresh(role: String="original", seed_value: int=42):
 return Game.new(seed_value,false,"equipment",true,false,25,false,false,role)

# What the two decks say happened: cards gained and changed in deck order, then the ones gone.
static func difference(before: Array, after: Array) -> Array:
 var old={};var out=[];var left={}
 for card in before: old[card.uid]=card.type
 for card in after:
  left[card.uid]=true
  if not old.has(card.uid): out.append({"how":"gained","uid":card.uid,"type":card.type,"from":""})
  elif old[card.uid]!=card.type: out.append({"how":"changed","uid":card.uid,"type":card.type,"from":old[card.uid]})
 for card in before:
  if not left.has(card.uid): out.append({"how":"removed","uid":card.uid,"type":card.type,"from":""})
 return out

# One real commit: [accepted, the rows it reports or "no key", the rows its deck asks for].
static func commit(t, g, kind: String, extra: Dictionary={}) -> Array:
 var deck=g.state.deck.duplicate(true)
 var result=t.action(g,kind,extra)
 return [result.ok,result.get("card_notices","no key"),difference(deck,g.state.deck)]

static func rest(role: String="original"):
 var g=fresh(role);g.state.room="rest";g._start_rest()
 return g

static func boss(role: String, type: String):
 var g=fresh(role);Boss.boss_reward(g);g.state.pressure=0.0
 g.state.boss_relic_options=[type]
 if type not in g.state.relic_seen: g.state.relic_seen.append(type)
 return g

static func stocked(g, kind: String, row: Dictionary):
 g.state.room=g.state.rooms.filter(func(room):return room.kind==kind)[0].id;g.Services.start(g)
 g.room_data(g.state.room).stock=[row]
 if row.kind=="relic" and row.type not in g.state.relic_seen: g.state.relic_seen.append(row.type)
 return g

static func chest(role: String, type: String):
 return stocked(fresh(role),"treasure",{"kind":"relic","type":type,"price":0.0,"taken":false})

static func at_event(role: String, id: String, node: String="", seed_value: int=42):
 var g=fresh(role,seed_value);Events.arrive(g,id)
 if node!="": g.Events.enter_node(g,node)
 return g

# The first wager of a card that the frozen outcome loses.
static func losing_wager(role: String) -> Array:
 for seed_value in range(40):
  var g=at_event(role,"succubus_three_games","",seed_value)
  var lost=g.state.room_event.options.filter(func(option):return option.effects.any(func(effect):return effect.op=="transform_card"))
  if not lost.is_empty(): return [g,lost[0].id]
 return []

# Every place that writes: the rows equal what the commit did to the deck, for both characters.
static func written_entries(t) -> void:
 for role in ROLES:
  var rows={}
  rows["rest random rare"]=[commit(t,rest(role),"rest_rare"),["gained"]]
  var g=chest(role,"sweat_smile");g.state.relics.append("pleading_face")
  rows["second emoji relic"]=[commit(t,g,"service",{"op":"take","index":0}),["gained"]]
  rows["pickup card relic"]=[commit(t,chest(role,"oune_hand"),"service",{"op":"take","index":0}),["gained"]]
  rows["tattoo sticker"]=[commit(t,boss(role,"tattoo_sticker"),"reward",{"category":"relic","type":"tattoo_sticker"}),["gained","gained"]]
  rows["desire cube"]=[commit(t,boss(role,CUBE),"reward",{"category":"relic","type":CUBE}),["gained","gained"]]
  # The ordinary relic of the cube is a gain inside a gain: give each candidate a card for the time of one commit.
  g=boss(role,CUBE)
  var themed=g.Relics.TYPES.keys().filter(func(id):return g.Relics.TYPES[id].get("required_relic","")==CUBE)
  for id in themed: g.Relics.TYPES[id].pickup_cards=["strain"]
  rows["desire cube whose relic brings a card"]=[commit(t,g,"reward",{"category":"relic","type":CUBE}),["gained","gained","gained"]]
  for id in themed: g.Relics.TYPES[id].erase("pickup_cards")
  g=boss(role,"nesting_doll")
  t.action(g,"reward",{"category":"relic","type":"nesting_doll"})
  g.state.relic_bundle.entries[1].type="oune_hand"
  if "oune_hand" not in g.state.relic_seen: g.state.relic_seen.append("oune_hand")
  rows["relic claimed out of a bundle"]=[commit(t,g,"relic_bundle",{"op":"claim","index":1}),["gained"]]
  rows["event card"]=[commit(t,at_event(role,"smuggled_mana_potions"),"event",{"action":"choose","choice":"credit"}),["gained"]]
  rows["event relic and card"]=[commit(t,at_event(role,"enchanters_empty_studio"),"event",{"action":"choose","choice":"search"}),["gained"]]
  var lost=losing_wager(role)
  rows["event change"]=[commit(t,lost[0],"event",{"action":"choose","choice":lost[1]}) if not lost.is_empty() else [false,"no losing wager",[]],["changed"]]
  g=at_event(role,"succubus_three_games","remove_reward")
  rows["event removal"]=[commit(t,g,"event",{"action":"choose","choice":"remove__"+g.state.deck[0].uid}),["removed"]]
  var faults=[]
  for name in rows:
   var seen=rows[name][0]
   if not seen[0] or str(seen[1])!=str(seen[2]) or seen[2].map(func(row):return row.how)!=rows[name][1]: faults.append([name,seen])
  t.check(faults.is_empty(),"NOTICE every writing entry reports exactly the cards its commit gained, changed or removed, "+role+": "+str(faults))

# Entries whose cards the player has just seen or picked, and cards made by play: the deck moves, nothing is noted.
static func silent_entries(t) -> void:
 var rows={}
 var g=rest()
 rows["rest pick"]=commit(t,g,"rest_card",{"type":g.state.rest_cards[0]})
 g=rest();g.room_data("rest").enchantments.offers=["retain","nimble","exhaust"]
 rows["enchant"]=commit(t,g,"enchant",{"op":"apply","enchantment":"exhaust"})+[false]
 g=fresh();g._finish_battle()
 rows["battle reward pick"]=commit(t,g,"reward",{"category":"card","type":g.state.reward_options[0]})
 g=at_event("original","succubus_magic_pawnshop")
 t.action(g,"event",{"action":"choose","choice":"small_trade"})
 rows["event three pick"]=commit(t,g,"event",{"action":"reward","type":g.state.room_event.reward[0]})
 g=stocked(fresh(),"shop",{"kind":"card","type":"inch","price":5.0,"taken":false})
 rows["shop card"]=commit(t,g,"service",{"op":"take","index":0,"payment":"self"})
 g=fresh();g.state.flask_mana=500;stocked(g,"shop",{"kind":"relic","type":"universal_scanner","price":5.0,"taken":false})
 rows["shop removal"]=commit(t,g,"service",{"op":"remove","payment":"flask"})
 g._gain_card("inch")
 rows["scanner purchase"]=commit(t,g,"service",{"op":"take","index":0,"payment":"flask"})+[false]
 rows["scanner copy"]=commit(t,g,"relic_bundle",{"op":"copy"})
 g=fresh();g._gain_tool("mana_potion")
 rows["tool turned into a card"]=commit(t,g,"item_use",{"item":g.state.items.back().id})
 g=Hannya.setup();var card=Give.give(g,"hannya_1")
 rows["card that grows and hands out temporary cards"]=commit(t,g,"card",{"uid":card.uid,"free":true})
 for id in ["remove","transform","uncommon","rare_card","curse","basics",CUBE]:
  g=Departure.fixture(id);var deck=g.state.deck.duplicate(true)
  var last=t.action(g,"departure",{"op":"choose","option":id})
  if id in preload("res://data/departure.gd").PICKERS: last=t.action(g,"departure",{"op":"card"})
  rows["opening "+id]=[last.ok,last.get("card_notices","no key"),difference(deck,g.state.deck)]
 g=Departure.fixture("boss",["tattoo_sticker"])
 rows["opening tattoo sticker"]=commit(t,g,"departure",{"op":"choose","option":"boss"})
 g=Departure.fixture("boss",["nesting_doll"]);t.action(g,"departure",{"op":"choose","option":"boss"})
 g.state.relic_bundle.entries[1].type="oune_hand"
 if "oune_hand" not in g.state.relic_seen: g.state.relic_seen.append("oune_hand")
 rows["opening bundle"]=commit(t,g,"relic_bundle",{"op":"claim","index":1})
 var faults=[]
 for name in rows:
  var seen=rows[name]
  # A fourth entry marks a commit that leaves the deck alone.
  if not seen[0] or str(seen[1])!="no key" or seen[2].is_empty()==(seen.size()==3): faults.append([name,seen])
 t.check(faults.is_empty(),"NOTICE silent_entries: picks, purchases, copies, enchantments, played cards and the opening page change the deck without reporting a card: "+str(faults))

# Arriving at a node freezes and tries each of its options. These nodes hold options that take, change or give a
# card, so every trial walks through a writer.
static func trial_runs(t) -> void:
 var faults=[]
 for role in ROLES:
  for row in [["binding_cleric","purify","remove_card"],["mysterious_woman_statue","use_sleeve","remove_card"]]:
   var g=at_event(role,row[0])
   var seen=commit(t,g,"event",{"action":"choose","choice":row[1]})
   if not seen[0] or g.state.room_event.stage!=row[2] or str(seen[1])!="no key" or not g._card_notices.is_empty(): faults.append([role,row,g.state.room_event.stage,seen])
  for id in ["succubus_three_games","smuggled_mana_potions","enchanters_empty_studio"]:
   var g=fresh(role)
   var room=g.state.rooms.filter(func(entry):return entry.kind=="event" and g.state.rooms.any(func(parent):return entry.id in parent.next))[0]
   g.state.event_seen=g.Events.Data.pool().filter(func(event):return event!=id)
   Draw.before_room(g,room.id)
   var seen=commit(t,g,"depart",{"room":room.id})
   while g.state.phase=="travel" and seen[0]: seen=commit(t,g,"travel_step")
   if g.state.phase!="event" or g.state.room_event.id!=id or not seen[0] or str(seen[1])!="no key" or not g._card_notices.is_empty(): faults.append([role,id,g.state.phase,seen])
 t.check(faults.is_empty(),"NOTICE trial runs on the way into an event node report no card: "+str(faults))

# The commit is noted before the closing validation turns it down.
static func failed_commit(t) -> void:
 var g=RejectCommit.new(42);g.state.room="rest";g._start_rest()
 var before=g.export_snapshot();g.reject=true
 var action=t.find_action(g,"rest_rare")
 var failed=g.dispatch(g.command(action.payload,g.state.version),g.state.version)
 t.check(not failed.ok and not failed.has("card_notices") and g._card_notices.is_empty() and g.state==before,"NOTICE failed_commit: a commit that is rolled back reports no card and leaves none behind: "+str([failed,g._card_notices]))
 g.reject=false
 var seen=commit(t,g,"rest_rare")
 t.check(seen[0] and str(seen[1])==str(seen[2]) and seen[2].size()==1,"NOTICE failed_commit: the commit after a rolled back one reports its own card alone: "+str(seen))

# The execution itself fails after a card is noted. A bad effect never gets that far, as the trial of the option
# already refuses it; the item rewards are read only after the effects are applied.
static func failed_execution(t) -> void:
 var g=RejectCommit.new(42);Events.arrive(g,"smuggled_mana_potions")
 var option=g.state.room_event.options.filter(func(entry):return entry.id=="credit")[0]
 option.item_rewards=[]
 var before=g.export_snapshot()
 var action=t.find_action(g,"event",{"action":"choose","choice":"credit"})
 var failed=g.dispatch(g.command(action.payload,g.state.version),g.state.version)
 var late=action.valid and g.noted==1 and not failed.ok and failed.error.ends_with(g.Events.item_rewards_issue(g,[]))
 t.check(late and not failed.has("card_notices") and g._card_notices.is_empty() and g.state==before,"NOTICE failed_execution: a commit that fails while it is carried out, after noting a card, reports none, leaves none behind and restores the state: "+str([late,failed,g._card_notices,g.state==before]))
 option.erase("item_rewards")
 var seen=commit(t,g,"event",{"action":"choose","choice":"credit"})
 t.check(seen[0] and str(seen[1])==str(seen[2]) and seen[2].size()==1,"NOTICE failed_execution: the same choice in order reports its own card alone: "+str(seen))

static func outside_the_save(t) -> void:
 var g=rest();t.action(g,"rest_rare")
 var type=g.state.deck[-1].type;var noted=g._card_notices.size()
 var traces=[g.state,g.export_snapshot(),g.restart_snapshot(),g.get_view()].map(func(value):return JSON.stringify(value).contains("card_notices"))
 var projected=g.get_view().card_texts.has(type)
 var loaded=fresh();var restored=loaded.restore_snapshot(g.export_snapshot()).ok
 # The game that made the commit goes back too, as a scene restart does.
 var same=g.restore_snapshot(g.export_snapshot()).ok
 t.check(noted==1 and projected and traces==[false,false,false,false] and restored and loaded._card_notices.is_empty() and same and g._card_notices.is_empty(),"NOTICE outside_the_save: state, saves and view carry no notice, and a restored run has none: "+str([noted,projected,traces,restored,same,g._card_notices]))

# A page under a takeover shows its cards afterwards, so their texts outlast the automatic commits.
static func kept_through_takeover(t) -> void:
 var control=preload("res://tests/first_turn_control_cases.gd")
 var g=control.enter(t,"battle")
 g._card_notices=[{"how":"changed","uid":"probe","type":"panic","from":"hannya_4"}]
 var steps=0;var kept=true
 while g.FirstTurnControl.active(g) and steps<60:
  var action=control.next(g)
  if action.is_empty() or not g.dispatch(g.command(action.payload,g.state.version),g.state.version).ok: break
  steps+=1
  var texts=g.get_view().card_texts
  kept=kept and g._card_notices.size()==1 and texts.has("panic") and texts.has("hannya_4")
 var over=not g.FirstTurnControl.active(g)
 var ended=t.action(g,"end").ok
 t.check(steps>0 and kept and over and ended and g._card_notices.is_empty(),"NOTICE both faces of a change stay projected through a takeover and go with the next commit of the player: "+str([steps,kept,over,ended,g._card_notices]))
