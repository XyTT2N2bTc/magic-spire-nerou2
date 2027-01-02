extends RefCounted
const Queries=preload("res://ui/target_queries.gd")
const BattleMetrics=preload("res://ui/battle/battle_metrics.gd")
const Pointer=preload("res://tests/target_sidebar_ui_cases.gd")
const Motion=preload("res://ui/battle/battle_motion.gd")
const Navigation=preload("res://tests/interface_ui_cases.gd")

static func run(t) -> void:
 await action_menu(t)
 await action_tree_memory(t)
 await action_tree_dim(t)
 await action_tree_dim_press(t)
 await action_tree_dim_layers(t)
 await action_tree_dim_exits(t)
 await action_tree_nodes(t)
 await action_tree_names(t)
 await action_orb_word(t)
 await action_tree_icons(t)
 await action_tree_life(t)
 await action_tree_grow(t)
 await action_tree_cover(t)
 await action_tree_rest(t)
 await action_tree_motion(t)
 await action_tree_change(t)
 await action_tree_interrupt(t)
 await action_tree_still(t)
 await action_tree_rebuild(t)
 await action_tree_leaves(t)
 await action_tree_prepare(t)
 await manual_release(t)
 await manual_release_gray(t)
 await manual_release_stale(t)
 await posture_visibility(t)
 await card_release(t)
 await browse_navigation(t)
 await noncombat_actions(t)
 await exploration_fireball(t)
 await fireball_gap(t)
 await disabled_leaves(t)
 await infusion(t)
 await justice_opening(t)
 await bound_kick(t)
 t.ui.restart(42);t.ui.game.state.round=2;t.ui.render();await t.frames()
 var ui=t.ui
 var kick=t.action_button("BasicAttack_kick","node")
 var choice=Queries.find(ui.view,"attack",{"type":"kick","form":0,"enemy":ui.selected_enemy})
 t.check(t.visible_text(kick).contains("正义飞踢") and choice.cost==2 and kick.get_node("BasicActionEnergy/EnergyCost").text=="2" and (await t.hover_detail(kick)).contains("18"),"JUSTICE UI displays official name two-energy cost and eighteen damage")
 t.check(ui._action_tree().leaves().map(func(leaf):return String(leaf.id))==["BasicAttack_strike_0","BasicAttack_strike_1","BasicAttack_kick_0","BasicAttack_kick_1","BasicAttack_kick_2","BasicAttack_heavy_0","BasicAttack_heavy_1"],"BASIC UI attack leaves run elbow, kick, close strike, each form once")
 for type in ["strike","heavy","kick"]:
  ui.restart(42);await t.frames()
  var before=ui.game.export_snapshot()
  var button=t.action_button("BasicAttack_%s_1" % type,"node")
  var c=Queries.find(ui.view,"attack",{"type":type,"form":1,"enemy":ui.selected_enemy})
  t.check(button.drag_payload.form==1 and t.visible_text(button).contains(c.label) and ui.candidate_buttons.get(ui.display_key(c.payload))==button,"BASIC UI the second form is its own leaf with its own candidate and drag payload")
  t.check(ui.game.export_snapshot()==before and ui.attack_forms.get(type,0)==0,"BASIC UI showing the forms costs nothing and arms none")
  var old_energy=ui.game.state.energy
  t.check(await t.click("attack",{"type":type,"form":1,"enemy":ui.selected_enemy}) and ui.game.state.energy==old_energy-c.cost and ui.attack_forms[type]==1,"BASIC UI selected form submits once")
  if type=="kick":
   t.check(ui.game.state.enemies.all(func(enemy):return enemy.hp==enemy.max_hp-5),"BASIC UI sweep damages all enemies")
   t.check(await t.click("attack",{"type":type,"form":1,"enemy":ui.selected_enemy}),"BASIC UI sweep can immediately repeat")
 ui.restart(42);ui.game.state.energy=0;ui.render();await t.frames()
 var fire=t.action_button("BasicAttack_fireball","node")
 t.check(fire.disabled and fire.get_node("BasicActionEnergy/EnergyCost").text=="1","FIREBALL UI first use shows one energy on the leaf and blocks at zero")
 ui.game.state.energy=1;ui.render();await t.frames()
 var mana=ui.view.mana
 t.check(await t.click("attack",{"type":"fireball","enemy":ui.selected_enemy}) and ui.view.energy==0 and ui.view.mana==mana-10,"FIREBALL UI first cast pays one energy and mana once")
 fire=t.action_button("BasicAttack_fireball","node")
 t.check(not fire.disabled and fire.get_node("BasicActionEnergy/EnergyCost").text=="0","FIREBALL UI later use switches the leaf cost to zero")
 t.check(await t.click("attack",{"type":"fireball","enemy":ui.selected_enemy}) and ui.view.energy==0 and ui.view.mana==mana-20,"FIREBALL UI second cast works at zero energy")
 await third_kick(t)
 await continuous_kick(t)

# Forms of an attack type the tree offers (its attack leaves unfolded by a real click), in ring order.
static func offered(t, type: String) -> Array:
 t.action_button("DeepBreath","node")
 var tree=t.ui._action_tree()
 var category=tree.node("ActionCategory_attack")
 if category!=null: t.tap(category)
 return tree.leaves().filter(func(leaf):return leaf.row.get("payload",{}).get("type","")==type).map(func(leaf):return int(leaf.row.payload.form))

static func posture_visibility(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 ui.restart(42);ui.game.state.energy=8;ui.render();await t.frames()
 var before=ui.game.export_snapshot()
 t.check(offered(t,"kick")==[0,1,2] and ui.game.export_snapshot()==before,"POSTURE UI standing offers the standing kicks without the seated-only combo")
 t.check(await t.click("posture",{"dest":"sit","wall":false}),"POSTURE UI enters sitting through the actual action")
 t.check(t.action_button("strike")==null and t.action_button("heavy")==null,"POSTURE UI sitting hides standing-only arm attacks")
 before=ui.game.export_snapshot()
 t.check(offered(t,"kick")==[0,2,3] and ui.game.export_snapshot()==before,"POSTURE UI sitting offers the combo and not the sweep")
 ui._set_attack_form("kick",3)
 t.check(await t.click("posture",{"dest":"stand","wall":false}),"POSTURE UI stands while combo was selected")
 t.check(ui.attack_forms.kick==0 and t.action_button("kick").drag_payload.form==0 and t.action_button("strike")!=null and t.action_button("heavy")!=null,"POSTURE UI standing restores arm attacks and replaces the stale seated form")
 t.check(await t.click("posture",{"dest":"sit","wall":false}) and await t.click("posture",{"dest":"lie","wall":false}),"POSTURE UI reaches lying through both real posture steps")
 t.check(t.action_button("fireball")!=null and t.action_button("kick")==null and t.action_button("strike")==null and t.action_button("heavy")==null and ui._action_tree().node("ActionCategory_attack")==null,"POSTURE UI lying hides physical forms and their empty category while retaining fireball")
 await keys.tap(t,KEY_X)
 t.check(ui.keyboard_input.selection.is_empty(),"POSTURE UI keyboard cannot select a hidden action")
 t.check(await t.click("posture",{"dest":"sit","wall":false}) and offered(t,"kick")==[0,2,3],"POSTURE UI sitting up restores leg actions")
 ui.restart(42);await t.frames()

static func third_kick(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames()
 var button=t.action_button("BasicAttack_kick_2","node")
 t.check(button.drag_payload.form==2 and t.visible_text(button).contains("站着踢") and (await t.hover_detail(button)).contains("8"),"KICK UI third form carries standing name, damage and drag identity")
 t.check(await t.click("attack",{"type":"kick","form":2,"enemy":ui.selected_enemy}) and ui.view.energy==2,"KICK UI standing ordinary kick pays one energy")
 t.check(await t.click("posture",{"dest":"sit","wall":false}),"KICK UI changes to actual sitting posture")
 button=t.action_button("BasicAttack_kick_2","node")
 t.check(ui.attack_forms.kick==2 and t.visible_text(button).contains("坐着踢") and (await t.hover_detail(button)).contains("6"),"KICK UI current third form automatically updates after posture change")
 t.check(await t.click("attack",{"type":"kick","form":2,"enemy":ui.selected_enemy}),"KICK UI ordinary sitting kick remains reusable after standing kick")
 ui.game.add_fixture("ankle",4);ui.game.add_fixture("foot",4);ui.render();await t.frames()
 var preview=Queries.find(ui.view,"attack",{"type":"kick","form":2,"enemy":ui.selected_enemy})
 t.check(preview.valid and is_equal_approx(preview.payload.damage,3.6) and (await t.hover_detail(t.action_button("BasicAttack_kick_2","node"))).contains("3.6"),"KICK UI level-three sitting preview reads shared damage")
 for slot in ["thigh","calf","toes"]: ui.game.add_fixture(slot,4)
 ui.render();await t.frames()
 var before=ui.game.export_snapshot()
 for form in [2,3]:
  button=t.action_button("BasicAttack_kick_%d" % form,"node")
  var reason=String(Queries.find(ui.view,"attack",{"type":"kick","form":form,"enemy":ui.selected_enemy}).reason)
  var shown=await t.hover_detail(button)
  t.check(button.disabled and reason.contains("≤3级") and shown.contains(reason),"KICK UI full leg restraint shows the specific reason on every disabled form: "+str([form,button.disabled,shown]))
  t.tap(button)
 t.check(not t.action_button("BasicAttack_kick_0","node").disabled,"KICK UI full leg restraint leaves the bound kick usable")
 t.check(ui.attack_forms.kick==2 and ui.keyboard_input.selection.is_empty() and ui.game.export_snapshot()==before,"KICK UI pressing a disabled form neither arms it nor spends resources")

static func continuous_kick(t) -> void:
 var ui=t.ui
 ui.restart(42);ui.game.state.posture="sit";ui.game.state.energy=3
 ui.game.state.enemies[0].hp=100;ui.game.state.enemies[0].max_hp=100
 ui.render();await t.frames()
 var button=t.action_button("BasicAttack_kick_3","node")
 var shown=await t.hover_detail(button)
 var row=Queries.find(ui.view,"attack",{"type":"kick","form":3,"enemy":ui.selected_enemy})
 t.check(t.visible_text(button).contains("连续踢！") and button.get_node("BasicActionEnergy/EnergyCost").text=="3" and shown.contains("3") and shown.contains("4") and shown.contains("躺下") and row.risk!="" and shown.contains(row.risk),"CONTINUOUS KICK UI shows real X cost hit count and fall warning: "+shown)
 await t.drag_control_to(button,ui.selected_enemy)
 t.check(ui.view.energy==0 and ui.view.posture=="lie" and ui.game.state.enemies[0].hp==88,"CONTINUOUS KICK UI native drag pays and resolves the full combo then falls")
 ui.game.state.posture="sit";ui.render();await t.frames()
 button=t.action_button("BasicAttack_kick_3","node")
 t.check(button.disabled and (await t.hover_detail(button)).contains("至少需要1"),"CONTINUOUS KICK UI zero energy displays the formal rejection")

static func justice_opening(t) -> void:
 var ui=t.ui
 ui.restart(42);ui.game.state.energy=6
 ui.game.state.enemies[0].hp=100;ui.game.state.enemies[0].max_hp=100
 ui.render();await t.frames()
 var button=t.action_button("BasicAttack_kick","node")
 t.check(not button.disabled and ui.game.state.round==1 and not (await t.hover_detail(button)).contains("打断"),"JUSTICE UI first-round action is available without innate interrupt")
 t.check(await t.click("attack",{"type":"kick","form":0,"enemy":ui.selected_enemy}) and ui.game.state.kick_last==-10,"JUSTICE UI actual click does not start cooldown")
 t.check(await t.click("attack",{"type":"kick","form":0,"enemy":ui.selected_enemy}) and ui.view.energy==2,"JUSTICE UI can immediately repeat")
 ui.game.add_fixture("thigh",4);ui.render();await t.frames()
 t.check(t.action_button("BasicAttack_kick_0","node").disabled and (await t.hover_detail(t.action_button("BasicAttack_kick_0","node"))).contains("双腿活动自由"),"JUSTICE UI leg restriction explains the real reason")

static func bound_kick(t) -> void:
 var ui=t.ui
 ui.restart(42);ui.game.state.posture="sit";ui.game.add_fixture("ankle",4);ui.render();await t.frames()
 var c=Queries.find(ui.view,"attack",{"type":"kick","form":0,"enemy":ui.selected_enemy})
 t.check(c.valid and c.payload.fall and ui.game.candidate_detail(c).contains("3回合冷却") and c.risk.contains("躺下") and (await t.hover_detail(t.action_button("BasicAttack_kick_0","node"))).contains("4"),"BOUND KICK UI shows reduced seated damage shared cooldown and fall cost")
 ui.game.state.strength=2;ui.game.state.charge=1;ui.render();await t.frames()
 var hp=ui.game._enemy(ui.selected_enemy).hp
 t.check((await t.hover_detail(t.action_button("BasicAttack_kick_0","node"))).contains("8"),"BOUND KICK UI includes strength and charge before body damage reduction")
 t.check(await t.click("attack",{"type":"kick","form":0,"enemy":ui.selected_enemy}) and ui.view.posture=="lie" and ui.game._enemy(ui.selected_enemy).hp==hp-8 and ui.game.state.charge==0,"BOUND KICK UI actual seated kick matches preview and consumes charge once")
 t.check(await t.click("posture",{"dest":"sit","wall":false}),"BOUND KICK UI recovers through actual posture action")
 c=Queries.find(ui.view,"attack",{"type":"kick","form":0,"enemy":ui.selected_enemy})
 t.check(not c.valid and c.reason.contains("冷却") and t.action_button("BasicAttack_kick_0","node").disabled and ui.view.statuses.any(func(s):return s.id=="kick_cooldown" and s.detail.contains("共用冷却")),"BOUND KICK UI displays cooldown in both actual action and status after sitting up")

static func infusion(t) -> void:
 var ui=t.ui
 ui.restart(42);ui.game._discard_end();ui.game.state.energy=6
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"infusion")
 ui.card_faces[card.uid]=false;ui.render();await t.frames()
 var face=ui.card_buttons[card.uid];var c=Queries.find(ui.view,"card",{"uid":card.uid,"free":false})
 t.check(face.rarity=="rare" and t.visible_text(face).contains("腿部体术") and c.cost==2 and c.mana==10,"INFUSION UI rare bound face shows leg preparation and actual prices")
 var before=ui.game.export_snapshot();await t.flip(card.uid)
 face=ui.card_buttons[card.uid];c=Queries.find(ui.view,"card",{"uid":card.uid,"free":true})
 t.check(ui.game.state==before and t.visible_text(face).contains("手部体术") and c.cost==1 and c.mana==20,"INFUSION UI flip shows hand preparation without spending resources")
 await t.capture("ui-infusion.png")
 await preload("res://tests/curse_ui_cases.gd").click_card(t,card.uid);await t.frames()
 t.check("infusion_free" in ui.game.state.card_buffs and ui.view.energy==5 and ui.view.mana==80 and (await t.hover_detail(t.action_button("BasicAttack_strike_0","node"))).contains("打断"),"INFUSION UI actual card use adds interruption to the matching action preview")
 t.check(await t.click("attack",{"type":"strike","form":0,"enemy":ui.selected_enemy}) and "infusion_free" not in ui.game.state.card_buffs and ui.game.state.enemies[0].intent.delayed,"INFUSION UI actual attack consumes the buff and delays intent")

# The action tree folded and open, by real presses: folded it is one round orb at hit size with no
# node of the tree on the page; open it shows the ring of the categories that have leaves plus the
# release trigger, and no leaf until a category is pressed. An unusable leaf explains itself on hover
# and submits nothing. Escape folds one ring at a time, a blank press, the orb, a card drag and an
# opened layer fold it whole; a blank press goes no further. No opening or folding changes the snapshot
# or the version. Nothing of the removed menu, its page toggle, its release tiles or a card is in it.
static func action_menu(t) -> void:
 var ui=t.ui;var keys=preload("res://tests/keyboard_ui_cases.gd")
 ui.restart(42);ui.game.state.equipment.clear();ui.game.state.energy=6;ui.game.state.pressure=0;ui.render();await t.frames()
 var hit=float(ui.battle_regions.hit)
 var entry=ui.find_child("ActionMenuButton",true,false)
 t.check(entry!=null and entry.is_visible_in_tree() and entry.size.x>=hit and entry.size.y>=hit and not ui.action_menu_open,"ACTION TREE battle page shows only the orb at hit size by default")
 var bare=func() -> bool: return ["ActionCategory_*","ManualRelease","DeepBreath","BasicAttack_*","Posture_*","WallMove_*"].all(func(pattern):return ui.find_children(pattern,"",true,false).is_empty())
 t.check(bare.call(),"ACTION TREE a folded page has no node of the tree")
 var frozen=ui.game.export_snapshot()
 t.tap(entry)
 var tree=ui._action_tree()
 t.check(ui.action_menu_open and tree.leaves().is_empty() and ["ActionCategory_attack","ActionCategory_cast","ManualRelease","ActionCategory_self"].all(func(id):return tree.node(id)!=null) and ui.game.export_snapshot()==frozen,"ACTION TREE a real click on the orb opens the ring of four categories with no leaf out")
 await t.frames()
 var role=await t.hover_detail(tree.node("ActionCategory_attack"))
 t.check(role.contains("攻击") and role.contains("用肘击、踢击或近身短打伤害敌人。"),"ACTION TREE hovering a category says what it is for: "+role)
 var breath=t.action_button("DeepBreath","node")
 t.check(ui.action_tree_category=="self" and breath.disabled and breath.has_node("ActionLocked") and breath.get_node("ActionIcon").dimmed,"ACTION TREE unavailable breath stays visible, dimmed and locked")
 await t.frames()
 var calm=Queries.find(ui.view,"pressure",{"kind":"calm"})
 t.check((await t.hover_detail(breath)).contains(calm.reason),"ACTION TREE hovering the unavailable breath shows its formal reason")
 await Pointer.press(t,breath)
 t.check(ui.game.export_snapshot()==frozen and ui.action_menu_open,"ACTION TREE clicking the unavailable breath submits nothing and keeps the tree")
 var old=["ActionRailToggle","BasicActionRail","PostureChoices","QuickReleaseTools"].filter(func(id):return ui.find_child(id,true,false)!=null)
 var cards=ui._action_tree().find_children("*","Button",true,false).filter(func(node):return node.get_script()==preload("res://ui/card_face.gd"))
 t.check(old.is_empty() and ui.find_children("QuickRelease_region_*","",true,false).is_empty() and cards.is_empty(),"ACTION TREE holds no card, no page toggle and no release tile: "+str(old))
 await keys.tap(t,KEY_ESCAPE)
 var ring=ui.action_menu_open and ui.action_tree_category=="" and tree.leaves().is_empty()
 await keys.tap(t,KEY_ESCAPE)
 t.check(ring and not ui.action_menu_open and not ui.show_menu and bare.call() and ui.game.export_snapshot()==frozen,"ACTION TREE Escape folds the leaves, then the tree, before any drawer")
 t.action_button("DeepBreath","node");t.tap(ui.find_child("ActionMenuButton",true,false));await t.frames()
 t.check(not ui.action_menu_open and bare.call() and ui.game.export_snapshot()==frozen,"ACTION TREE pressing the orb again folds the tree")
 t.action_button("DeepBreath","node")
 await keys.tap(t,KEY_B)
 var layered=[ui.show_body,ui.action_menu_open]
 await keys.tap(t,KEY_B)
 t.check(layered==[true,false] and not ui.show_body and ui.game.export_snapshot()==frozen,"ACTION TREE opening the body layer folds the tree and leaves the snapshot unchanged")
 # Icons: every texture in the table loads; a kind without one keeps the placeholder drawing.
 var icons=preload("res://ui/battle/action_icons.gd")
 t.check(icons.kind_for("kick",false)=="kick" and icons.kind_for("kick",true)=="witch" and icons.kind_for("witch_hand",true)=="witch_hand" and icons.kind_for("unknown_action",false)=="ring","ACTION TREE icon kinds follow the action type, the witch's body parts and an unknown fallback")
 var strike_icon=t.action_button("BasicAttack_strike","node").get_node("ActionIcon");var lie_icon=icons.new();lie_icon.kind="lie"
 t.check(icons.TEXTURES.keys().all(func(k):return icons.load_texture(icons.TEXTURES[k])!=null) and strike_icon.texture!=null and lie_icon.texture==null and not icons.TEXTURES.has("ring") and icons.load_texture("res://assets/ui/icons/missing.png")==null and icons.load_texture("")==null,"ACTION TREE icons draw the table texture and fall back to the placeholder drawing for kinds without one or a missing file")
 breath=t.action_button("DeepBreath","node")
 var breath_icon=breath.get_node("ActionIcon")
 t.check(breath_icon.dimmed and breath_icon.tint().a<1.0 and breath_icon.tint().r<1.0 and t.action_button("Posture_sit","node").get_node("ActionIcon").tint()==Color.WHITE,"ACTION TREE dimmed icon textures are greyed and faded, active ones stay full colour")
 lie_icon.free()
 var orb_icon=ui.find_child("ActionMenuButton",true,false).get_node_or_null("ActionIcon")
 t.check(orb_icon!=null and orb_icon.kind=="menu" and orb_icon.texture!=null and orb_icon.mouse_filter==Control.MOUSE_FILTER_IGNORE,"ACTION TREE the orb shows the menu icon, which never takes the click")
 ui.restart(42);await t.frames()

# What the tree remembers: a category the player unfolds comes back by itself at the next opening of
# the same scene; pressing it again forgets it, and so do another phase, a new battle and a new run.
# The preference that keeps every leaf out neither reads nor writes the memory and survives a new run,
# the memory does not. Opening, folding and remembering are never in the game snapshot.
static func action_tree_memory(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames()
 var frozen=JSON.stringify(ui.game.export_snapshot())
 var orb=func(): t.tap(ui.find_child("ActionMenuButton",true,false))
 var shown=func() -> Array: return [ui.action_menu_open,ui.action_tree_category,ui.find_child("DeepBreath",true,false)!=null,ui.find_child("BasicAttack_strike_0",true,false)!=null]
 orb.call()
 var first=shown.call()
 t.tap(ui._action_tree().node("ActionCategory_self"))
 var unfolded=shown.call()
 orb.call();orb.call()
 var again=shown.call()
 t.check(first==[true,"",false,false] and unfolded==[true,"self",true,false] and again==unfolded,"ACTION TREE action_tree_memory: the first opening shows the ring only, the category unfolded by hand comes back: "+str([first,unfolded,again]))
 t.tap(ui._action_tree().node("ActionCategory_attack"))
 var moved=shown.call()
 t.tap(ui._action_tree().node("ActionCategory_attack"))
 var closed=shown.call()
 orb.call();orb.call()
 t.check(moved==[true,"attack",false,true] and closed==first and shown.call()==first,"ACTION TREE action_tree_memory: another category takes the place, pressed again it folds and is forgotten: "+str([moved,closed,shown.call()]))
 t.tap(ui._action_tree().node("ActionCategory_self"));orb.call()
 var noted=ui.action_tree_remembered
 t.check(noted=="self" and JSON.stringify(ui.game.export_snapshot())==frozen and not frozen.contains("action_tree") and not frozen.contains("action_menu"),"ACTION TREE action_tree_memory: nothing of it reaches the snapshot")
 # The same run reaches another phase and then another battle.
 var phase=ui.game.state.phase
 ui.game.state.phase="prepare";ui.render();await t.frames()
 orb.call();var elsewhere=shown.call();orb.call()
 ui.game.state.phase=phase;ui.render();await t.frames()
 orb.call();var next_battle=shown.call();orb.call()
 t.check(elsewhere[1]=="" and next_battle==first,"ACTION TREE action_tree_memory: another phase and the battle after it open with the ring only: "+str([elsewhere,next_battle]))
 t.action_button("DeepBreath","node");orb.call()
 ui.display_settings.action_tree_both_rings=true
 orb.call();var both=shown.call()
 t.tap(ui._action_tree().node("ActionCategory_attack"))
 var pressed=shown.call();orb.call()
 t.check(both==[true,"",true,true] and pressed==both and ui.action_tree_remembered=="self","ACTION TREE action_tree_memory: with every leaf out nothing is read from or written to it: "+str([both,pressed,ui.action_tree_remembered]))
 ui.restart(42);await t.frames()
 t.check(ui.display_settings.action_tree_both_rings and ui.action_tree_remembered=="" and not ui.action_menu_open,"ACTION TREE action_tree_memory: a new run keeps the preference and drops the category")
 ui.display_settings.action_tree_both_rings=false
 orb.call()
 t.check(shown.call()==first,"ACTION TREE action_tree_memory: a new run opens with the ring only")
 ui.restart(42);await t.frames()

# The entry button of the action tree on the page.
static func tree_entry(ui) -> Node:
 return ui.find_child("ActionMenuButton",true,false)

# The dim layers on the page: the one that stands under the open tree or the restraint picker.
static func dim_layers(ui) -> Array:
 return ui.layout.get_children().filter(func(node):return String(node.name).contains("BattleFilter"))

# Colour, extent and strength of the one dim on the page (filter.wheel over the whole page), or -1 when
# it is not that dim.
static func dim_strength(ui) -> float:
 var on=dim_layers(ui)
 if on.size()!=1 or on[0].get_global_rect()!=Rect2(0,0,1600,900) or on[0].color!=preload("res://ui/visual_theme.gd").color(&"filter.wheel") or not is_equal_approx(on[0].color.a,0.65): return -1.0
 return on[0].modulate.a

# The rects of every node of an open tree, and where each node's icon floats now.
static func tree_rects(tree) -> Dictionary:
 var out={}
 for id in tree._nodes: out[id]=tree.node(id).get_global_rect()
 return out

static func tree_drifts(tree) -> Dictionary:
 var out={}
 for id in tree._nodes: out[id]=tree.node(id).get_node("ActionIcon").drift
 return out

# The dim under the open tree, for both characters in the four phases that act. It covers the whole canvas
# in the frame of the press, comes in with the travelling orb and goes out with the picture of a folded
# tree. The hero and the menu entry are drawn under it, and the orb and the tree over it.
static func action_tree_dim(t) -> void:
 var ui=t.ui
 var layers=preload("res://tests/body_layout_ui_cases.gd")
 var character=ui.selected_character;var still=ui.display_settings.reduced_card_motion
 ui.display_settings.reduced_card_motion=false
 var orb=func(): return tree_entry(ui)
 var dims=func() -> Array: return dim_layers(ui)
 var strength=func() -> float: return dim_strength(ui)
 var faults=[];var read=0
 for page in [["original","battle"],["witch","prepare"],["original","rest"],["witch","prison"]]:
  await release_page(t,page[0],page[1],["thigh"])
  var bare=dims.call().is_empty()
  t.tap(orb.call());hold(ui._action_tree())
  var tree=ui._action_tree()
  var steps=[strength.call()]
  run_to(tree,Motion.TREE_MOVE/2.0);steps.append(strength.call())
  run_to(tree,Motion.TREE_MOVE);steps.append(strength.call())
  if not bare or not is_zero_approx(steps[0]) or not is_equal_approx(steps[1],0.875) or not is_equal_approx(steps[2],1.0): faults.append(page+["coming in",bare,steps])
  run_to(tree,1.0)
  if dims.call().size()!=1:
   t.tap(orb.call());continue
  var dim=dims.call()[0]
  var covered=[ui.find_child("HeroArt",true,false),ui.find_child("OpenMenu",true,false)]
  if covered.any(func(node):return node==null or layers.drawn_z(node)>=layers.drawn_z(dim)) or 200>=layers.drawn_z(dim) or layers.drawn_z(orb.call())<=layers.drawn_z(dim): faults.append(page+["layers"])
  t.tap(orb.call());hold(tree)
  steps=[strength.call(),dim.mouse_filter==Control.MOUSE_FILTER_IGNORE]
  run_to(tree,Motion.TREE_CLOSE/2.0);steps.append(strength.call())
  run_to(tree,Motion.TREE_CLOSE+0.01)
  read+=1
  if not is_equal_approx(steps[0],1.0) or not steps[1] or not is_equal_approx(steps[2],0.125) or not dims.call().is_empty() or layers.drawn_z(orb.call())>=200: faults.append(page+["going out",steps,dims.call().size()])
 t.check(faults.is_empty() and read==4,"ACTION TREE action_tree_dim: one dim over the whole page comes with the open tree and goes with it, above the page and below the tree: read=%d faults=%s" % [read,str(faults.slice(0,8))])
 ui.display_settings.reduced_card_motion=still;ui.selected_character=character
 ui.restart(42);await t.frames()

# A press beside the nodes, with the tree open, folds it and reaches nothing under the dim whatever lies below: the left and the right button, a finger that taps or stays, and a turn lost to an overload, which is no window in front of the page. A dim that lets a press through is the nearest counterexample; a right press on a node and the wheel fold nothing.
static func action_tree_dim_press(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd");var touch=preload("res://tests/touch_ui_cases.gd")
 var character=ui.selected_character;var still=ui.display_settings.reduced_card_motion
 var orb=func(): return tree_entry(ui)
 var dims=func() -> Array: return dim_layers(ui)
 # Presses beside the nodes, on whatever lies under the dim.
 ui.display_settings.reduced_card_motion=true
 ui.selected_character="original";ui.restart(42);await t.frames()
 var frozen=ui.game.export_snapshot();var chosen=String(ui.selected_enemy)
 var places={"enemy":ui.actor_targets[String(ui.view.enemies.back().id)].get_global_rect().get_center(),"hand card":t.card_point(ui.view.hand[0].uid),"end of turn":ui.end_button.get_global_rect().get_center(),"menu":ui.find_child("OpenMenu",true,false).get_global_rect().get_center(),"body":ui.find_child("BodyPlus",true,false).get_global_rect().get_center(),"action log":ui.find_child("OpenBattleLog",true,false).get_global_rect().get_center(),"closed place of the orb":orb.call().get_global_rect().get_center(),"corner":Vector2(3,897)}
 var faces=ui.card_faces.duplicate();var through=[]
 for button in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
  for place in places:
   t.tap(orb.call())
   # The name of what lies under the pointer now, read before the press folds the tree away.
   var under=str(hover_at(t,places[place]).get("name"))
   if button==MOUSE_BUTTON_LEFT: await t.lift(places[place])
   else: await t.mouse_button(places[place],button,true)
   var dragged=t.root.gui_is_dragging()
   await t.mouse_button(places[place]+Vector2(0,-42),button,false)
   if under!="BattleFilter" or dragged or ui.action_menu_open or not dims.call().is_empty() or ui.selected_enemy!=chosen or ui.selected_card!="" or ui.show_body or ui.show_menu or ui.show_log or not ui.keyboard_input.selection.is_empty() or ui.card_faces!=faces or ui.game.export_snapshot()!=frozen: through.append([button,place,under,dragged,ui.action_menu_open,dims.call().size()])
   t.fold_action_tree()
 t.check(through.is_empty(),"ACTION TREE action_tree_dim: a press beside the nodes, left or right, folds the tree and reaches nothing under the dim: "+str(through))
 # A right press on a node keeps the tree and the details of that node; the wheel is no press.
 t.tap(orb.call())
 var node=ui._action_tree().node("ActionCategory_attack")
 await t.move_mouse(node.get_global_rect().get_center())
 for down in [true,false]: await t.mouse_button(t.mouse_position,MOUSE_BUTTON_RIGHT,down)
 var kept=[ui.action_menu_open,is_instance_valid(ui.term_popup) and ui.term_anchor==node]
 await t.move_mouse(places.corner)
 for down in [true,false]: await t.mouse_button(places.corner,MOUSE_BUTTON_WHEEL_UP,down)
 kept.append(ui.action_menu_open and ui.game.export_snapshot()==frozen)
 t.fold_action_tree()
 t.check(kept==[true,true,true],"ACTION TREE action_tree_dim: a right press on a node keeps showing its details and the wheel leaves the tree open: "+str(kept))
 # A finger that lands on the page, and one that stays there: the same.
 t.tap(orb.call())
 await touch.tap_at(t,places["hand card"])
 t.check(not ui.action_menu_open and ui.selected_card=="" and ui.game.export_snapshot()==frozen,"ACTION TREE action_tree_dim: a tap beside the nodes only folds the tree")
 t.fold_action_tree();t.tap(orb.call())
 var bridge=ui.touch_input;bridge.set_process(false)
 await touch.finger(t,places["hand card"],true)
 var opened=ui.action_menu_open
 bridge._process(bridge.HOLD_SECONDS)
 var held=not ui.action_menu_open
 await t.frames()
 var quiet=not is_instance_valid(ui.term_popup)
 await touch.finger(t,places["hand card"],false)
 bridge.set_process(true)
 t.check(opened and held and quiet and ui.selected_card=="" and touch.armed_control(ui)==null and ui.card_faces==faces and ui.game.export_snapshot()==frozen,"ACTION TREE action_tree_dim: a finger held beside the nodes only folds the tree: nothing under it is selected or shows its details: "+str([opened,held,quiet]))
 t.fold_action_tree()
 # A turn lost to an overload: no shortcut acts on the page, yet nothing stands in front of the tree.
 ui.game.state.overloaded=true;ui.game.state.energy=0;ui.render();await t.frames()
 frozen=ui.game.export_snapshot()
 await keys.tap(t,KEY_L)
 var lost=[ui.view.pressure.overloaded,not ui.show_log]
 for button in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
  t.tap(orb.call());lost.append(ui.action_menu_open)
  for down in [true,false]: await t.mouse_button(places.corner,button,down)
  lost.append(not ui.action_menu_open and dims.call().is_empty() and ui.game.export_snapshot()==frozen)
 t.check(lost.all(func(step):return step),"ACTION TREE action_tree_dim: a press beside the nodes folds the tree in a turn lost to an overload too, and the shortcuts stay off: "+str(lost))
 ui.display_settings.reduced_card_motion=still;ui.selected_character=character
 ui.restart(42);await t.frames()

# A drawer stands over the open tree and its dim, and the release category takes the dim for the picker in the frame of the press.
static func action_tree_dim_layers(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd");var layers=preload("res://tests/body_layout_ui_cases.gd");var palette=preload("res://ui/visual_theme.gd")
 var character=ui.selected_character;var still=ui.display_settings.reduced_card_motion
 ui.display_settings.reduced_card_motion=true
 ui.selected_character="original";ui.restart(42);await t.frames()
 var orb=func(): return tree_entry(ui)
 var dims=func() -> Array: return dim_layers(ui)
 var strength=func() -> float: return dim_strength(ui)
 # The layer over it and the layer after it.
 t.tap(orb.call())
 await keys.tap(t,KEY_L)
 var shut=ui.find_child("DismissDrawer",true,false)
 var over=hover_at(t,shut.get_global_rect().get_center()) if shut!=null else null
 t.check(ui.show_log and shut!=null and over!=null and (over==shut or ui.drawer_layer.is_ancestor_of(over)) and layers.drawn_z(shut)>layers.drawn_z(orb.call()) and is_equal_approx(strength.call(),1.0) and ui.action_menu_open,"ACTION TREE action_tree_dim: a drawer stands over the tree and its dim")
 await keys.tap(t,KEY_ESCAPE)
 await release_page(t,"original","battle",["thigh"])
 t.tap(orb.call())
 var wheel=strength.call()
 t.tap(ui._action_tree().node("ManualRelease"))
 var picked=dims.call()
 t.check(is_equal_approx(wheel,1.0) and picked.size()==1 and picked[0].color==palette.color(&"filter.dim") and picked[0].modulate.a==1.0 and ui.layout.get_node_or_null("RestraintPicker")!=null and layers.drawn_z(ui.layout.get_node("RestraintPicker"))>layers.drawn_z(picked[0]),"ACTION TREE action_tree_dim: the release category leaves the page dimmed for the picker in the frame of the press")
 await keys.tap(t,KEY_ESCAPE)
 ui.display_settings.reduced_card_motion=still;ui.selected_character=character
 ui.restart(42);await t.frames()

# A target choice, a submit, a dragged leaf and another phase take the dim away at once, with motion on. A submit folds the tree wherever it was sent from: a leaf, the end-turn key, pressed or held, and a drawer over the tree. It projects the page no more often than with the tree folded, and the tree on the page stays the same one: a page rebuilt from a View it already has would show in neither count but in that. A tree folded by the player just before leaves no picture behind either. A refused one, from a key or from a leaf on oneself, is the nearest counterexample: the tree stays.
static func action_tree_dim_exits(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var character=ui.selected_character;var still=ui.display_settings.reduced_card_motion
 var dims=func() -> Array: return dim_layers(ui)
 var strength=func() -> float: return dim_strength(ui)
 # Ways out that show the page at once, with motion on.
 ui.display_settings.reduced_card_motion=false
 ui.restart(42);ui.game.state.pressure=40;ui.render();await t.frames()
 var gone={}
 # Neither the dim nor the picture of a folded tree is on the page.
 var bare=func() -> bool: return dims.call().is_empty() and ui.find_child("ActionTreeFade",true,false)==null
 t.tap(t.action_button("BasicAttack_strike_0","node"));gone.target=dims.call().is_empty()
 await keys.tap(t,KEY_ESCAPE)
 t.tap(t.action_button("DeepBreath","node"));gone.submit=dims.call().is_empty()
 await t.frames()
 var leaf=t.action_button("BasicAttack_strike_0","node")
 await t.lift(leaf.get_global_rect().get_center())
 var bare_page=dims.call().size()==1 and is_zero_approx(dims.call()[0].modulate.a) and dims.call()[0].mouse_filter==Control.MOUSE_FILTER_IGNORE
 await t.move_mouse(Vector2(800,30),true);await t.mouse_button(Vector2(800,30),MOUSE_BUTTON_LEFT,false);await t.frames()
 gone.drag=bare_page and is_equal_approx(strength.call(),1.0) and dims.call()[0].mouse_filter==Control.MOUSE_FILTER_STOP
 ui.game.state.phase="prepare";ui.render();gone.phase=dims.call().is_empty()
 t.check(gone.values().all(func(on):return on),"ACTION TREE action_tree_dim: a target choice, a submit, a dragged leaf and another phase show the page at once: "+str(gone))
 var input=ui.keyboard_input
 input.settings.defaults();input.held_keys.clear();input.clear()
 var sent={};var reads={}
 for way in ["key","held key","item"]:
  reads[way]=[]
  for opened in [false,true]:
   ui.restart(42);ui.game._gain_tool("saw");ui.render();await t.frames()
   var standing=ui._action_tree()
   if opened: t.tap(tree_entry(ui))
   if way=="item": await keys.tap(t,KEY_I)
   var version=int(ui.view.version);var read=ui.game.view_reads
   var ready=ui.action_menu_open==opened and dims.call().size()==int(opened)
   if way=="item": ready=ready and ui.show_items and t.tap(ui.find_child("ItemToHand_"+String(ui.view.items[0].id),true,false))
   elif way=="key": keys.push(t,KEY_E)
   else:
    input.settings.hold_end=true;input.set_process(false)
    keys.push(t,KEY_E)
    ready=ready and ui.action_menu_open==opened and int(ui.view.version)==version
    input._process(0.5)
    input.settings.hold_end=false;input.set_process(true)
   reads[way].append(ui.game.view_reads-read)
   var at_once=not ui.action_menu_open and bare.call() and ui._action_tree()==standing
   if way!="item": keys.push(t,KEY_E,false)
   await t.frames()
   sent[way+(" open" if opened else " folded")]=[ready,int(ui.view.version)>version,at_once,not ui.action_menu_open and dims.call().is_empty()]
 t.check(sent.values().all(func(steps):return steps.all(func(step):return step)) and reads.values().all(func(counts):return counts[0]>0 and counts[0]==counts[1]),"ACTION TREE action_tree_dim: a submit from the end-turn key or a drawer folds the tree in its frame and projects the page as often as with the tree folded: "+str([sent,reads]))
 ui.restart(42);await t.frames()
 t.tap(tree_entry(ui));ui.game.state.version+=1
 var held_version=int(ui.game.state.version)
 keys.push(t,KEY_E);keys.push(t,KEY_E,false)
 t.check(ui.action_menu_open and is_equal_approx(strength.call(),1.0) and int(ui.game.state.version)==held_version and ui.notice!="","ACTION TREE action_tree_dim: a refused submit leaves the tree and its dim")
 # Folded by the player while the end-turn key is held: the commit finds the picture of it half gone.
 ui.restart(42);await t.frames()
 var wheel=ui._action_tree();var stamp=int(ui.view.version)
 t.tap(tree_entry(ui))
 input.settings.hold_end=true;input.set_process(false)
 keys.push(t,KEY_E);input._process(0.49)
 for down in [true,false]: button_at(t,Vector2(3,897),down)
 hold(wheel);run_to(wheel,Motion.TREE_CLOSE/2.0)
 var fading=[not ui.action_menu_open,is_equal_approx(strength.call(),0.125),not bare.call(),int(ui.view.version)==stamp]
 input._process(0.02)
 var ended=[int(ui.view.version)>stamp,ui._action_tree()==wheel,bare.call()]
 input.settings.hold_end=false;input.set_process(true)
 keys.push(t,KEY_E,false)
 await t.frames()
 t.check(fading==[true,true,true,true] and ended==[true,true,true],"ACTION TREE action_tree_dim: a submit takes the fading picture of a tree folded just before with it, in its frame: "+str([fading,ended]))
 # A leaf on oneself, refused and then settled: a breath, and a preparation of the witch, which is an attack row.
 var own={}
 for row in [["original","DeepBreath"],["witch","BasicAttack_witch_hand_0"]]:
  ui.selected_character=row[0];ui.restart(42);ui.game.state.pressure=40;ui.game.state.energy=6;ui.render();await t.frames()
  var node=t.action_button(row[1],"node")
  wheel=ui._action_tree();ui.game.state.version+=1;stamp=int(ui.game.state.version)
  var refused=[t.tap(node),ui.action_menu_open and is_equal_approx(strength.call(),1.0),wheel.node(row[1])==node,int(ui.game.state.version)==stamp,ui.notice!="" and is_instance_valid(ui.term_popup) and t.visible_text(ui.term_popup).contains(ui.notice)]
  var settled=[t.tap(node),int(ui.game.state.version)==stamp+1,not ui.action_menu_open and bare.call(),ui._action_tree()==wheel]
  own[row[0]]=[refused,settled]
  await t.frames()
 t.check(own.values().all(func(steps):return steps[0]==[true,true,true,true,true] and steps[1]==[true,true,true,true]),"ACTION TREE action_tree_dim: a refused leaf on oneself leaves the tree and its dim and says why; the same leaf folds them in the frame it settles: "+str(own))
 ui.display_settings.reduced_card_motion=still;ui.selected_character=character
 ui.restart(42);await t.frames()

# Where the nodes of a real page stand, by numbers only: for both characters, on desktop and coarse
# density in three viewports, with one category out and with all of them, and with the orb folded. The
# open tree stands about the middle of the canvas. The pointer at the centre of each node reaches that
# node; every hit circle and every name strip lies on the canvas and meets no other node's. The folded orb
# leaves the end-turn and surrender buttons free. One more page takes the largest hit area with the most
# leaves the tree is laid out for (18, more than the rules offer at once).
static func action_tree_nodes(t) -> void:
 var ui=t.ui
 var old_size=t.root.size;var character=ui.selected_character
 var faults=[];var read=0
 # The strip of a node on the canvas, or an empty rect without one.
 var strip=func(node) -> Rect2:
  var line=node.get_node_or_null("ActionNodeName")
  return line.get_global_rect() if line!=null else Rect2()
 var cuts=func(centre: Vector2, radius: float, rect: Rect2) -> bool: return rect.has_area() and centre.distance_to(centre.clamp(rect.position,rect.end))<radius-0.5
 for dpi in [92,405,500]:
  var full=dpi==500;var coarse=dpi>92
  for size in ([Vector2i(1920,1080)] if full else [Vector2i(1920,1080),Vector2i(1280,720),Vector2i(2400,1080)]):
   ui.density_override=BattleMetrics.dp_per_logical(1080,dpi)
   for who in (["original"] if full else ["original","witch"]):
    ui.selected_character=who;ui.restart(42);t.root.size=size;ui.get_viewport().size_changed.emit();await t.frames(6)
    var canvas=Rect2(Vector2.ZERO,ui.get_viewport().get_visible_rect().size)
    if bool(ui.battle_regions.coarse)!=coarse: faults.append(["density",coarse,size])
    for page in (["full"] if full else ["folded","attack","cast","self","all"]):
     ui.display_settings.action_tree_both_rings=page in ["all","full"]
     if page!="folded": t.tap(ui.find_child("ActionMenuButton",true,false))
     var tree=ui._action_tree()
     if full:
      var leaves=tree._groups.actions.duplicate()
      for room in [["attack",12],["self",5]]:
       var own=tree._leaves_of(room[0])
       for i in range(own.size(),room[1]):
        var extra=own[0].duplicate();extra.id="Full_%s_%d" % [room[0],i];leaves.append(extra)
      tree.configure(ui._action_tree_spec(),leaves)
      if tree.leaves().size()<18 or float(ui.battle_regions.hit)!=112.0: faults.append(["fixture",tree.leaves().size(),ui.battle_regions.hit])
     var category=tree.node("ActionCategory_"+page)
     if category!=null: t.tap(category)
     elif page in ["attack","cast","self"] and not (who=="witch" and page in ["attack","cast"]): faults.append(["missing",who,page])
     var ids=tree._nodes.keys()
     if page!="folded" and not tree.node(tree.ORB).get_global_rect().get_center().is_equal_approx(canvas.get_center()): faults.append([who,size,coarse,page,"off the middle",tree.node(tree.ORB).get_global_rect().get_center()])
     for id in ids:
      var node=tree.node(id)
      var circle=node.get_global_rect();var centre=circle.get_center();var radius=circle.size.x/2.0
      var name_rect=strip.call(node)
      read+=1
      var motion=InputEventMouseMotion.new();motion.position=centre;motion.global_position=centre
      t.root.push_input(motion,true)
      var reached=t.root.gui_get_hovered_control()
      var tag=[who,size,coarse,page,id]
      if reached!=node: faults.append(tag+["reaches",reached.name if reached!=null else "nothing"])
      if not canvas.grow(0.5).encloses(circle) or not canvas.grow(0.5).encloses(name_rect): faults.append(tag+["off canvas",circle,name_rect])
      if id!=tree.ORB and not is_equal_approx(circle.size.x,112.0 if coarse else 88.0): faults.append(tag+["hit size",circle.size.x])
      if name_rect.has_area()!=(id!=tree.ORB): faults.append(tag+["name strip",name_rect])
      if page=="folded":
       for name in ["EndTurnButton","SurrenderButton"]:
        var button=ui.find_child(name,true,false)
        if button==null or cuts.call(centre,radius,button.get_global_rect()): faults.append(tag+["covers",name])
      for other in ids:
       if other==id: continue
       var far=tree.node(other).get_global_rect();var far_name=strip.call(tree.node(other))
       if centre.distance_to(far.get_center())<radius+far.size.x/2.0-0.5: faults.append(tag+["meets",other])
       if cuts.call(centre,radius,far_name): faults.append(tag+["meets the name of",other])
       if name_rect.has_area() and far_name.has_area() and name_rect.grow(-0.5).intersects(far_name): faults.append(tag+["name meets the name of",other])
     if page!="folded": ui._set_action_menu(false)
 t.check(faults.is_empty() and read>200,"ACTION TREE action_tree_nodes: about the middle of the canvas every node takes its own press, and circles and names stay on it and clear of each other: read=%d faults=%s" % [read,str(faults.slice(0,8))])
 ui.display_settings.action_tree_both_rings=false
 ui.density_override=0.0;ui.selected_character=character
 t.root.size=old_size;ui.restart(42);await t.frames(8)

# The name of a node stands on a dark strip under its disc, in each language for both characters and on
# both densities, with every leaf out. The strip hugs the words and never grows past the room the layout
# keeps for it; the words stay inside it, smaller where they must and trimmed only at the smallest size,
# while the details keep the whole name. The badge of the cost and the lock stand clear of the strip, and
# the strip takes no pointer. The page has to show a name that fits at once, one that had to shrink and one
# that is trimmed.
static func action_tree_names(t) -> void:
 var ui=t.ui
 var RadialLayout=preload("res://ui/battle/radial_layout.gd")
 var character=ui.selected_character;var locale=ui.localization.locale
 ui.display_settings.action_tree_both_rings=true
 var faults=[];var read=0;var kinds={"plain":0,"shrunk":0,"trimmed":0}
 for language in ["zh_CN","en_US","ja_JP"]:
  for dpi in [92,405]:
   ui.density_override=BattleMetrics.dp_per_logical(1080,dpi);ui.get_viewport().size_changed.emit()
   for who in ["original","witch"]:
    ui.localization.set_locale(language);ui.selected_character=who;ui.restart(42);await t.frames(2)
    t.tap(ui.find_child("ActionMenuButton",true,false))
    var tree=ui._action_tree()
    var hit=float(ui.battle_regions.tree_hit);var room=RadialLayout.name_rect(hit)
    for id in tree._inner+tree._outer:
     var node=tree.node(id);var line: Label=node.get_node("ActionNodeName")
     var tag=[language,dpi,who,id,line.text]
     read+=1
     var box=line.get_theme_stylebox("normal");var used=line.get_theme_font_size("font_size")
     var drawn=line.get_theme_font("font").get_string_size(line.text,HORIZONTAL_ALIGNMENT_LEFT,-1,used).x
     var inside=line.size.x-box.get_margin(SIDE_LEFT)-box.get_margin(SIDE_RIGHT)
     var trimmed=drawn>inside+0.01
     kinds["trimmed" if trimmed else ("plain" if used==roundi(hit*0.2) else "shrunk")]+=1
     if trimmed and (used!=tree.FONT_FLOOR or line.text_overrun_behavior!=TextServer.OVERRUN_TRIM_ELLIPSIS or not line.clip_text): faults.append(tag+["overflows",drawn,inside,used])
     if line.get_line_count()>1 or line.size.y>room.size.y+0.01 or line.size.x>room.size.x+0.01 or (trimmed and not is_equal_approx(line.size.x,room.size.x)): faults.append(tag+["strip",line.size,room.size])
     if not is_equal_approx(line.position.x+line.size.x/2.0,hit/2.0) or line.position.y<hit/2.0+hit*RadialLayout.VISUAL/2.0: faults.append(tag+["place",line.position])
     if not box is StyleBoxFlat or box.bg_color.get_luminance()>0.2 or box.bg_color.a<0.8 or line.mouse_filter!=Control.MOUSE_FILTER_IGNORE: faults.append(tag+["look"])
     for part in ["BasicActionEnergy","ActionLocked"]:
      var mark=node.get_node_or_null(part)
      if mark==null: continue
      if (mark.get_rect().get_center().x<hit/2.0)!=(part=="BasicActionEnergy") or mark.get_rect().get_center().y>hit/2.0: faults.append(tag+["mark",part])
      # Both marks are round. No name covers one, neither the node's own nor a neighbour's.
      var disc=mark.get_global_rect()
      for other in tree._inner+tree._outer:
       var strip=tree.node(other).get_node("ActionNodeName").get_global_rect()
       var gap=disc.get_center().distance_to(disc.get_center().clamp(strip.position,strip.end))-disc.size.x/2.0
       if gap<0.0: faults.append(tag+["covered",part,other,snappedf(gap,0.1)])
     if trimmed and not String(tree._data[id].entry.call().label).contains(String(tree._data[id].text)): faults.append(tag+["details",tree._data[id].entry.call().label])
 t.check(faults.is_empty() and read>80 and kinds.values().all(func(count):return count>0),"ACTION TREE action_tree_names: a name keeps inside its strip under the disc in every language: read=%d kinds=%s faults=%s" % [read,str(kinds),str(faults.slice(0,8))])
 ui.display_settings.action_tree_both_rings=false;ui.density_override=0.0;ui.get_viewport().size_changed.emit()
 ui.localization.set_locale(locale);ui.selected_character=character
 ui.restart(42);await t.frames(2)

# The word left of the folded orb, on both densities and with and without motion: clear of the enemies, the
# hand and the turn key, a part of the orb to the pointer, gone in the frame the tree opens and back in its
# place in the frame it folds. A page whose phase has no orb has no word either.
static func action_orb_word(t) -> void:
 var ui=t.ui
 var still=ui.display_settings.reduced_card_motion
 var node=func(id):return ui.find_child(id,true,false)
 var faults=[]
 for dpi in [92,405]:
  ui.display_settings.reduced_card_motion=dpi==92
  ui.density_override=BattleMetrics.dp_per_logical(1080,dpi);ui.restart(42);ui.get_viewport().size_changed.emit();await t.frames(4)
  # The orb opens and folds at two sizes, each a node of its own, so it is looked up at every step.
  var orb=func():return node.call("ActionMenuButton")
  var word=node.call("ActionCaption")
  if orb.call()==null or word==null: faults.append([dpi,"missing"]);continue
  var places=func():return [orb.call().get_global_rect(),word.get_global_rect()]
  var rest=places.call()
  if word.text!="行动" or not word.is_visible_in_tree() or rest[1].end.x>rest[0].position.x+0.5 or absf(rest[1].get_center().y-rest[0].get_center().y)>1.0: faults.append([dpi,"place",word.text,rest])
  var around={"enemy_stage":ui.battle_regions.enemy_stage,"hand":ui.battle_regions.hand_transit,"card_band":ui.battle_regions.card_band,"end":ui.end_button.get_global_rect()}
  for id in ui.actor_targets: around[id]=ui.actor_targets[id].get_global_rect()
  for id in around:
   if around[id].intersects(rest[1]): faults.append([dpi,"meets",id,around[id]])
  for part in [0,1]:
   var point=rest[part].get_center()
   if hover_at(t,point)!=orb.call(): faults.append([dpi,part,"does not reach the orb"])
   button_at(t,point,true);button_at(t,point,false)
   # A click that reached the orb twice would have folded the tree again.
   if not ui.action_menu_open or word.visible: faults.append([dpi,part,"opens",ui.action_menu_open,word.visible])
   var tree=ui._action_tree();hold(tree);run_to(tree,Motion.TREE_OUTER_AFTER+Motion.TREE_OUTER);await t.frames()
   if hover_at(t,rest[1].get_center())==orb.call(): faults.append([dpi,part,"the word still takes the pointer"])
   t.tap(orb.call())
   if ui.action_menu_open or not word.visible or places.call()!=rest: faults.append([dpi,part,"folds",ui.action_menu_open,word.visible,places.call(),rest])
   await t.frames()
 ui.density_override=0.0;ui.get_viewport().size_changed.emit();ui.display_settings.reduced_card_motion=still
 ui.restart(42);ui.game._finish_battle();ui.render();await t.frames()
 if ui.view.phase!="reward" or node.call("ActionMenuButton")!=null or node.call("ActionCaption")!=null: faults.append(["page without an orb",ui.view.phase])
 t.check(faults.is_empty(),"ACTION TREE action_orb_word: the word beside the orb is part of it, leaves with the folded state and returns with it: "+str(faults))
 ui.restart(42);await t.frames()

# The picture of a node fills its disc. Every image of the table lands with the circle of its drawing on
# the centre of the disc, just inside its edge, and that circle holds the drawing of the image itself: it is
# measured on the pixels. The four categories wear the images of the close strike, of the fireball or the
# witch's action, of the release and of standing.
static func action_tree_icons(t) -> void:
 var ui=t.ui
 var icons=preload("res://ui/battle/action_icons.gd");var radial=preload("res://ui/battle/radial_layout.gd")
 var character=ui.selected_character
 var disc=80.0;var faults=[];var measured={}
 for kind in icons.TEXTURES:
  var glyph=icons.icon(kind,Rect2(0,0,disc,disc),false,true)
  var circle=glyph.fit();var place=glyph.placing()
  var radius=place.get_scale().x*circle.z
  if not (place*Vector2(circle.x,circle.y)).is_equal_approx(Vector2(disc,disc)/2.0) or not is_equal_approx(radius,disc/2.0*0.97): faults.append([kind,"off the disc",place*Vector2(circle.x,circle.y),radius])
  var path=String(icons.TEXTURES[kind])
  if path.ends_with(".png") and not measured.has(path):
   var image: Image=glyph.texture.get_image()
   if image.is_compressed(): image.decompress()
   image.resize(96,96,Image.INTERPOLATE_BILINEAR)
   var drawn=0;var held=0;var reach=0.0
   for y in 96:
    for x in 96:
     if image.get_pixel(x,y).a<0.5: continue
     var far=((Vector2(x,y)+Vector2(0.5,0.5))/96.0).distance_to(Vector2(circle.x,circle.y))
     drawn+=1;reach=maxf(reach,far)
     if far<=circle.z+0.01: held+=1
   measured[path]=[drawn,snappedf(float(held)/maxi(1,drawn),0.001),snappedf(reach/circle.z,0.01)]
   if not icons.FITS.has(path) or drawn<500 or held<0.97*drawn or reach<circle.z*0.95: faults.append([kind,"does not hold its drawing"]+measured[path])
  glyph.free()
 t.check(faults.is_empty() and measured.size()>=11,"ACTION TREE action_tree_icons: every image is fitted to the disc by the circle that holds its drawing: "+str(faults if not faults.is_empty() else [measured.size()]))
 var worn={};var loose=[];var sorts={"orb":0,"category":0,"leaf":0}
 for who in ["original","witch"]:
  ui.selected_character=who;ui.restart(42);await t.frames()
  t.tap(ui.find_child("ActionMenuButton",true,false))
  var tree=ui._action_tree()
  for id in tree._inner: worn[who+" "+id]=tree.node(id).get_node("ActionIcon").texture.resource_path.get_file()
  # The icons the page really wears, on the orb, the categories and the leaves of each: fitted to the disc
  # drawn under them. A picture that is not is drawn as a square over the edge.
  for category in tree._inner.filter(func(id):return tree._data[id].category!=radial.LEAFLESS):
   t.tap(tree.node(category))
   for id in tree._nodes:
    var glyph=tree.node(id).get_node("ActionIcon");var hit=tree.node(id).size.x
    sorts["orb" if id==tree.ORB else ("leaf" if tree._data[id].has("leaf") else "category")]+=1
    if not glyph.on_disc or not (glyph.position+glyph.size/2.0).is_equal_approx(Vector2(hit,hit)/2.0) or not is_equal_approx(glyph.size.x,2.0*radial.drawn_radius(hit)): loose.append([who,id,glyph.on_disc,glyph.position,glyph.size])
 t.check(loose.is_empty() and sorts.values().all(func(count):return count>0),"ACTION TREE action_tree_icons: the icons of the orb, the categories and the leaves on the page are fitted to their discs: "+str([sorts,loose.slice(0,6)]))
 t.check(worn=={"original ActionCategory_cast":"icon-fireball.png","original ActionCategory_attack":"icon-close-strike.png","original ActionCategory_self":"icon-stand.png","original ManualRelease":"icon-release.png","witch ActionCategory_cast":"icon-witch-action.png","witch ActionCategory_self":"icon-stand.png","witch ManualRelease":"icon-release.png"},"ACTION TREE action_tree_icons: each category wears its image: "+str(worn))
 ui.selected_character=character
 ui.restart(42);await t.frames()

# The landed tree, under the check's own clock (`_stir`, seconds). The icon of a usable node floats within
# its bounds and no two in step, that of an unusable one stands. All of it is drawn only: no hit circle moves.
static func action_tree_life(t) -> void:
 var ui=t.ui
 var still=ui.display_settings.reduced_card_motion
 ui.display_settings.reduced_card_motion=false
 ui.restart(42);await t.frames()
 var orb=func(): return tree_entry(ui)
 var rest=Vector3(1,0,0)
 var asleep=ui._action_tree().is_processing()
 t.tap(orb.call());var tree=ui._action_tree();hold(tree)
 var opening=tree.is_processing()
 run_to(tree,1.0);t.tap(tree.node("ActionCategory_self"));hold(tree);run_to(tree,1.0)
 hover_at(t,Vector2(3,3))
 var drifts=func() -> Dictionary: return tree_drifts(tree)
 var rects=func() -> Dictionary: return tree_rects(tree)
 var stood=rects.call();var count=tree.find_children("*","",true,false).size()
 tree._stir(1.0)
 var seen=[];var grey=[];var wild=[]
 for i in 40:
  var now=drifts.call()
  seen.append(now)
  for id in now:
   if tree._data[id].usable:
    if absf(now[id].x-1.0)>0.0221 or absf(now[id].y)>0.0261 or absf(now[id].z)>0.0301: wild.append([id,now[id]])
   elif now[id]!=rest: grey.append(id)
  tree._stir(0.1)
 var lively=tree._nodes.keys().filter(func(id):return tree._data[id].usable)
 var idle=lively.filter(func(id):return [0,1,2].any(func(axis):
  var values=seen.map(func(now):return now[id][axis])
  return values.max()-values.min()<[0.04,0.045,0.05][axis]))
 var paired=lively.filter(func(id):return lively.any(func(other):return other!=id and seen.all(func(now):return now[id].is_equal_approx(now[other]))))
 t.check(not asleep and not opening and tree.is_processing() and lively.size()>4 and lively.size()<tree._nodes.size() and idle.is_empty() and paired.is_empty() and wild.is_empty() and grey.is_empty() and rects.call()==stood and tree.find_children("*","",true,false).size()==count,"ACTION TREE action_tree_life: usable icons float within their bounds, each in its own time, unusable ones and every hit circle stand: "+str([asleep,opening,lively.size(),idle,paired,wild.slice(0,3),grey,rects.call()==stood]))
 ui.display_settings.reduced_card_motion=still
 ui.restart(42);await t.frames()

# A node the pointer, a key or a finger reaches grows over its neighbours and goes back when it lets go; a finger's choice stays grown until another is tapped, and the orb leaving the pointer that opened the tree leaves nothing grown.
static func action_tree_grow(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd");var touch=preload("res://tests/touch_ui_cases.gd")
 var still=ui.display_settings.reduced_card_motion
 ui.display_settings.reduced_card_motion=false
 ui.restart(42);await t.frames()
 var orb=func(): return tree_entry(ui)
 t.tap(orb.call());var tree=ui._action_tree();hold(tree)
 run_to(tree,1.0);t.tap(tree.node("ActionCategory_self"));hold(tree);run_to(tree,1.0)
 hover_at(t,Vector2(3,3))
 var rects=func() -> Dictionary: return tree_rects(tree)
 var stood=rects.call()
 # Growing: the pointer, a key, a finger; the nearest counterexample is the focus a click leaves behind.
 var size_of=func(id: String) -> float: return tree.node(id).offset_transform_scale.x
 var grown=func(id: String) -> Array:
  tree._stir(0.0);tree._stir(Motion.SHORT/2.0)
  var half=size_of.call(id)
  tree._stir(Motion.SHORT/2.0)
  return [is_equal_approx(half,1.0+0.13*0.875),is_equal_approx(size_of.call(id),1.13),tree._nodes.keys().all(func(other):return other==id or (tree.node(other).z_index<tree.node(id).z_index and is_equal_approx(size_of.call(other),1.0)))]
 var shrunk=func(id: String) -> Array:
  tree._stir(0.0);tree._stir(Motion.SHORT/2.0)
  var half=size_of.call(id)
  tree._stir(Motion.SHORT/2.0)
  return [is_equal_approx(half,1.0+0.13*0.125),is_equal_approx(size_of.call(id),1.0) and tree.node(id).z_index==0]
 var ways={}
 for id in ["Posture_sit","DeepBreath"]:
  hover_at(t,tree.node(id).get_global_rect().get_center());ways["pointer on "+id]=grown.call(id)
  hover_at(t,Vector2(3,3));ways["pointer off "+id]=shrunk.call(id)
 tree.node("ManualRelease").grab_focus();ways["key on"]=grown.call("ManualRelease")
 keys.push(t,KEY_RIGHT);keys.push(t,KEY_RIGHT,false)
 var next=String(ui.get_viewport().gui_get_focus_owner().name);ways["key moves"]=[next!="ManualRelease"]+grown.call(next)
 ui.get_viewport().gui_get_focus_owner().release_focus();ways["key off"]=shrunk.call(next)
 t.tap(tree.node("ActionCategory_self"));t.tap(tree.node("ActionCategory_self"));hold(tree);run_to(tree,1.0)
 hover_at(t,Vector2(3,3));tree._stir(Motion.SHORT)
 tree._stir(Motion.SHORT);ways["after a click"]=[is_equal_approx(size_of.call("ActionCategory_self"),1.0)]
 # The orb leaves the pointer that opened the tree behind.
 t.tap(orb.call());t.tap(orb.call());hold(tree);run_to(tree,1.0)
 tree._stir(0.0);tree._stir(Motion.SHORT);ways["orb gone from the pointer"]=[ui.action_menu_open,is_equal_approx(size_of.call("ActionMenuButton"),1.0)]
 t.check(ways.values().all(func(steps):return steps.all(func(step):return step)) and rects.call()==stood,"ACTION TREE action_tree_life: the node pointed at grows over its neighbours, fast at first, and goes back: "+str(ways))
 await touch.tap(t,tree.node("Posture_sit"));tree._stir(Motion.SHORT)
 var tapped=is_equal_approx(size_of.call("Posture_sit"),1.13) and touch.armed_control(ui)==tree.node("Posture_sit")
 await touch.tap(t,tree.node("DeepBreath"));tree._stir(0.0);tree._stir(Motion.SHORT)
 t.check(tapped and is_equal_approx(size_of.call("Posture_sit"),1.0) and is_equal_approx(size_of.call("DeepBreath"),1.13),"ACTION TREE action_tree_life: the leaf a finger chose stays grown until another is tapped")
 ui.display_settings.reduced_card_motion=still
 ui.restart(42);await t.frames()

# A drawer over the open tree stops its motion frame by frame, and closing the drawer lets the motion run on.
static func action_tree_cover(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var still=ui.display_settings.reduced_card_motion
 ui.display_settings.reduced_card_motion=false
 ui.restart(42);await t.frames()
 var orb=func(): return tree_entry(ui)
 t.tap(orb.call());var tree=ui._action_tree();hold(tree)
 run_to(tree,1.0);t.tap(tree.node("ActionCategory_self"));hold(tree);run_to(tree,1.0)
 hover_at(t,Vector2(3,3))
 var drifts=func() -> Dictionary: return tree_drifts(tree)
 # Standing still: a drawer over it, reduced motion in the middle, folding.
 var running=tree.is_processing()
 await keys.tap(t,KEY_L)
 var under=drifts.call();await t.frames(3)
 var covered=[running,ui.show_log and ui.action_menu_open,not tree.is_processing(),drifts.call()==under]
 await keys.tap(t,KEY_ESCAPE)
 covered.append(not ui.show_log and ui.action_menu_open and tree.is_processing())
 t.check(covered.all(func(step):return step),"ACTION TREE action_tree_life: an open drawer stops the tree under it and closing it lets it go on: "+str(covered))
 ui.display_settings.reduced_card_motion=still
 ui.restart(42);await t.frames()

# Reduced motion switched on in the middle of a moving tree puts every node at rest at once, and a fold and reopen under it keeps them there. Switched on in the settings page over the tree, which stopped it in the middle, it does so in the frame of the press.
static func action_tree_rest(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var still=ui.display_settings.reduced_card_motion
 ui.display_settings.reduced_card_motion=false
 ui.restart(42);await t.frames()
 var orb=func(): return tree_entry(ui)
 t.tap(orb.call());var tree=ui._action_tree();hold(tree)
 run_to(tree,1.0);t.tap(tree.node("ActionCategory_self"));hold(tree);run_to(tree,1.0)
 hover_at(t,Vector2(3,3))
 var rest=Vector3(1,0,0)
 var at_rest=func() -> bool: return not tree.is_processing() and tree._nodes.values().all(func(node):return node.get_node("ActionIcon").drift==rest and node.offset_transform_scale==Vector2.ONE and node.z_index==0)
 hover_at(t,tree.node("Posture_sit").get_global_rect().get_center());tree._stir(0.0);tree._stir(Motion.SHORT)
 var moving=not at_rest.call()
 ui.display_settings.reduced_card_motion=true
 tree._stir(0.01)
 var stopped=[moving,at_rest.call()]
 t.tap(orb.call());t.tap(orb.call());stopped.append(ui.action_menu_open and at_rest.call())
 ui.display_settings.reduced_card_motion=false
 t.tap(orb.call());t.tap(orb.call());hold(tree);run_to(tree,1.0);tree._stir(0.5)
 stopped.append(not at_rest.call())
 t.tap(orb.call());stopped.append(at_rest.call())
 run_to(tree,1.0);stopped.append(at_rest.call())
 t.check(stopped.all(func(step):return step),"ACTION TREE action_tree_life: reduced motion and folding put every node at rest at once and nothing runs on: "+str(stopped))
 t.tap(orb.call());hold(tree);run_to(tree,1.0)
 hover_at(t,tree.node("Posture_sit").get_global_rect().get_center());tree._stir(0.5);tree._stir(Motion.SHORT)
 await keys.tap(t,KEY_L);await Navigation.press(t,"LogBackToMenu");await Navigation.press(t,"OpenOptions")
 var page=func() -> bool: return ui.show_options and ui.action_menu_open and not tree.is_processing()
 var switched=[page.call() and not at_rest.call()]
 switched.append(t.tap(ui.find_child("ReducedCardMotion",true,false)) and ui.display_settings.reduced_card_motion and page.call() and at_rest.call())
 switched.append(t.tap(ui.find_child("ReducedCardMotion",true,false)) and not ui.display_settings.reduced_card_motion and page.call())
 t.check(switched.all(func(step):return step),"ACTION TREE action_tree_life: reduced motion switched on in the settings page puts the tree under it at rest in the frame of the press: "+str(switched))
 await keys.tap(t,KEY_ESCAPE)
 ui.display_settings.reduced_card_motion=still
 ui.restart(42);await t.frames()

# The motion of the tree under the check's own clock (docs/spec/release-interface.md「行动轮盘」): `hold`
# stops its tween right after the input that started it and `run_to` moves it to a moment, so no reading
# depends on the speed of the machine. Moments and lengths are battle_motion.gd's.
static func hold(tree) -> void:
 if tree._tween!=null: tree._tween.pause()

static func run_to(tree, at: float) -> void:
 if tree._tween!=null: tree._tween.custom_step(at-tree._tween.get_total_elapsed_time())

# Everything of the tree stands at its end: no tween, no afterimage on show, no fading picture, and every
# node is drawn on its own hit circle.
static func landed(tree) -> bool:
 return tree._tween==null and tree.find_child("ActionTreeFade",false,false)==null and tree._trail.get_children().all(func(image):return not image.visible) and tree._nodes.values().all(func(node):return node.offset_transform_position.is_zero_approx() and is_equal_approx(node.modulate.a,1.0))

static func spot(node) -> Vector2:
 return node.position+node.size/2.0

# One half of a click, in the frame of the call.
static func button_at(t, point: Vector2, down: bool) -> void:
 hover_at(t,point)
 var event=InputEventMouseButton.new();event.position=point;event.global_position=point
 event.button_index=MOUSE_BUTTON_LEFT;event.pressed=down;event.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
 t.root.push_input(event,true)

static func hover_at(t, point: Vector2) -> Control:
 var motion=InputEventMouseMotion.new();motion.position=point;motion.global_position=point
 t.mouse_position=point;t.root.push_input(motion,true)
 return t.root.gui_get_hovered_control()

# The opening, for both characters in the four phases that act, entered for the first time, with a
# remembered category and with every leaf out: the orb travels, then the ring unfolds from the centre, then
# leaves that are out unfold from their category. Every segment is read just before its start, at its
# middle (0.875 of the way on a cubic ease out, one half at an even pace) and just before its end: the
# drawn place, what is still unseen, and the afterimages with their places, opacities and stretch (with
# the square of the time left, the speed of that curve as a share of its peak). The
# hit circles have their final place from the frame of the press, nothing reaches the snapshot, and the
# opening lands by itself.
static func action_tree_motion(t) -> void:
 var ui=t.ui
 var character=ui.selected_character;var still=ui.display_settings.reduced_card_motion
 ui.display_settings.reduced_card_motion=false
 var orb=func(): return tree_entry(ui)
 var starts={"orb":0.0,"inner":Motion.TREE_INNER_AFTER,"outer":Motion.TREE_OUTER_AFTER}
 var lengths={"orb":Motion.TREE_MOVE,"inner":Motion.TREE_INNER,"outer":Motion.TREE_OUTER}
 var faults=[];var read=0
 for page in [["original","battle"],["witch","prepare"],["original","rest"],["witch","prison"]]:
  await release_page(t,page[0],page[1],["thigh"])
  if String(ui.view.phase)!=page[1]: faults.append(page+["phase",ui.view.phase]);continue
  for entry in ["first","remembered","both"]:
   var tag=page+[entry]
   ui.display_settings.action_tree_both_rings=entry=="both"
   if entry=="remembered":
    t.tap(orb.call());t.tap(ui._action_tree().node("ActionCategory_self"));t.tap(orb.call())
   var home=spot(orb.call())
   var frozen=ui.game.export_snapshot()
   t.tap(orb.call())
   var tree=ui._action_tree();hold(tree)
   if tree._tween==null or tree._outer.is_empty()!=(entry=="first"): faults.append(tag+["opening",tree._tween==null,tree._outer]);continue
   var segment=func(id): return "orb" if id==tree.ORB else ("inner" if id in tree._inner else "outer")
   var origin=func(id): return home if id==tree.ORB else (spot(tree.node(tree.ORB)) if id in tree._inner else spot(tree.node(tree._data[id].parent)))
   var rects={}
   for id in tree._nodes: rects[id]=tree.node(id).get_global_rect()
   var last=Motion.TREE_INNER_AFTER+Motion.TREE_INNER if entry=="first" else Motion.TREE_OUTER_AFTER+Motion.TREE_OUTER
   var moments=[]
   for part in (["orb","inner"] if entry=="first" else ["orb","inner","outer"]):
    moments.append_array([starts[part]-0.002,starts[part]+lengths[part]/2.0,starts[part]+lengths[part]-0.002])
   for at in moments:
    if at<0.0: continue
    run_to(tree,at)
    var images=tree._trail.get_children().filter(func(image):return image.visible)
    var trails=0
    for id in tree._nodes:
     var node=tree.node(id);var part=segment.call(id)
     var from=origin.call(id);var to=spot(node)
     var share=clampf((at-starts[part])/lengths[part],0.0,1.0)
     # Half of the time is seven eighths of the way: a cubic ease out, stated by its value.
     var way=0.875 if is_equal_approx(share,0.5) else Motion.ease_out(share)
     read+=1
     if not (to+node.offset_transform_position).is_equal_approx(from.lerp(to,way)): faults.append(tag+[at,id,"drawn",to+node.offset_transform_position,from.lerp(to,way)])
     if not is_equal_approx(node.modulate.a,0.0 if at<starts[part] else 1.0): faults.append(tag+[at,id,"seen",node.modulate.a])
     if node.get_global_rect()!=rects[id]: faults.append(tag+[at,id,"rect",node.get_global_rect()])
     if at<starts[part] or share>=1.0: continue
     for k in Motion.TRAIL_LAGS.size():
      var since=at-starts[part]-Motion.TRAIL_LAGS[k]
      if since<=0.0: continue
      trails+=1
      var place=from.lerp(to,Motion.ease_out(since/lengths[part]))
      if not images.any(func(image):return image.position.is_equal_approx(place) and is_equal_approx(image.modulate.a,Motion.TRAIL_ALPHAS[k]) and is_equal_approx(image.scale.x,1.0+Motion.TRAIL_STRETCH*pow(1.0-since/lengths[part],2.0)) and is_equal_approx(image.scale.x*image.scale.y,1.0) and is_equal_approx(absf(Vector2.from_angle(image.rotation).dot((to-from).normalized())),1.0)): faults.append(tag+[at,id,"trail",k])
    if images.size()!=trails: faults.append(tag+[at,"images",images.size(),trails])
   run_to(tree,last+0.01)
   if not landed(tree) or ui.game.export_snapshot()!=frozen: faults.append(tag+["end",tree._tween,ui.game.export_snapshot()==frozen])
   for id in tree._nodes:
    if tree.node(id).get_global_rect()!=rects[id]: faults.append(tag+[id,"end rect"])
   # A second opening of the same page has its afterimages already.
   var built=tree._trail.get_child_count()
   t.tap(orb.call());t.tap(orb.call());hold(tree)
   if tree._trail.get_child_count()!=built: faults.append(tag+["built again",built,tree._trail.get_child_count()])
   t.tap(orb.call())
 t.check(faults.is_empty() and read>300,"ACTION TREE action_tree_motion: the orb, the ring and the leaves run one after another on a cubic ease out over hit circles that never move: read=%d faults=%s" % [read,str(faults.slice(0,8))])
 ui.display_settings.action_tree_both_rings=false
 ui.restart(42);await t.frames()
 t.tap(orb.call())
 var alone=ui._action_tree();var started=alone._tween!=null
 var deadline=Time.get_ticks_msec()+5000
 while alone._tween!=null and Time.get_ticks_msec()<deadline: await t.process_frame
 t.check(started and landed(alone) and ui.action_menu_open,"ACTION TREE action_tree_motion: an opening left alone lands by itself")
 ui.display_settings.reduced_card_motion=still;ui.selected_character=character
 ui.restart(42);await t.frames()

# Category changes and folding: leaves unfolded by hand start at once with the rest of the tree at rest,
# and the ones they replace fade where they stood while the new ones unfold. A tree the player folds is
# gone from the page in that frame, the orb at its closed place, and only its picture fades: that picture
# takes no pointer and no focus, there is never a second one, whoever asks for it, and opening again removes
# it. A leaf that picks a target, a leaf that submits and a drag leave no picture. Forty presses on the orb
# in a row, none of them waited for, leave as many nodes and tweens as the first two.
static func action_tree_change(t) -> void:
 var ui=t.ui
 var character=ui.selected_character;var still=ui.display_settings.reduced_card_motion
 ui.display_settings.reduced_card_motion=false
 await release_page(t,"original","battle",["thigh"])
 ui.game.state.pressure=40;ui.render();await t.frames()
 var orb=func(): return tree_entry(ui)
 var home=orb.call().get_global_rect()
 var frozen=ui.game.export_snapshot()
 t.tap(orb.call())
 var tree=ui._action_tree()
 # A second picture added under the same name is renamed by the engine, so match on the name, not on it whole.
 var pictures=func() -> Array: return tree.get_children().filter(func(child):return String(child.name).contains("ActionTreeFade"))
 var ring=func() -> bool: return ([tree.ORB]+tree._inner).all(func(id):return tree.node(id).offset_transform_position==Vector2.ZERO and tree.node(id).modulate.a==1.0)
 # The leaves on show, all this share of the way from their category.
 var out=func(share: float) -> bool: return not tree._outer.is_empty() and tree._outer.all(func(id):return (spot(tree.node(id))+tree.node(id).offset_transform_position).is_equal_approx(spot(tree.node(tree._data[id].parent)).lerp(spot(tree.node(id)),share)))
 t.tap(tree.node("ActionCategory_attack"));hold(tree)
 var first=[pictures.call().is_empty(),ring.call(),out.call(0.0)]
 run_to(tree,Motion.TREE_OUTER/2.0)
 first.append_array([ring.call(),out.call(0.875)])
 run_to(tree,Motion.TREE_OUTER+0.01)
 t.check(first==[true,true,true,true,true] and landed(tree),"ACTION TREE action_tree_change: a category pressed by hand unfolds at once from its place while the ring stands: "+str(first))
 var places=tree._outer.map(func(id):return spot(tree.node(id)))
 t.tap(tree.node("ActionCategory_self"));hold(tree)
 var fade=pictures.call()[0] if pictures.call().size()==1 else null
 t.check(fade!=null and fade.get_children().map(spot)==places and is_equal_approx(fade.modulate.a,1.0) and out.call(0.0) and tree._outer.all(func(id):return tree._data[id].parent=="ActionCategory_self"),"ACTION TREE action_tree_change: the leaves of the other category stay as one picture while the new ones start")
 if fade!=null:
  run_to(tree,Motion.TREE_CLOSE/2.0)
  var half=[is_equal_approx(fade.modulate.a,0.125),out.call(Motion.ease_out(Motion.TREE_CLOSE/2.0/Motion.TREE_OUTER)),ring.call()]
  run_to(tree,Motion.TREE_CLOSE+0.002)
  t.check(half==[true,true,true] and is_zero_approx(fade.modulate.a) and tree._tween!=null,"ACTION TREE action_tree_change: the old leaves are gone from sight before the new ones arrive: "+str(half))
  run_to(tree,Motion.TREE_OUTER+0.01)
  t.check(landed(tree) and fade.is_queued_for_deletion(),"ACTION TREE action_tree_change: the picture leaves with the end of the motion")
 # A change asked for without a press (a render, a deferred fold reaches the same entries): the motion
 # under way is landed first, so the picture of what this change took off the page is the only one.
 t.tap(tree.node("ActionCategory_self"));hold(tree)
 ui._press_action_category("attack")
 hold(tree)
 var left=tree._outer.map(func(id):return spot(tree.node(id)))
 ui._press_action_category("self")
 hold(tree)
 var only=pictures.call()
 t.check(only.size()==1 and only[0].get_children().map(spot)==left and left.size()>1 and tree._outer.all(func(id):return tree._data[id].parent=="ActionCategory_self"),"ACTION TREE action_tree_change: a change asked for without a press lands the motion under way first, so one picture holds the leaves just left: "+str([only.size(),only.map(func(frame):return frame.get_child_count()),left.size()]))
 t.tap(tree.node("ActionCategory_self"));hold(tree)
 t.check(tree._outer.is_empty() and pictures.call().size()==1 and ring.call(),"ACTION TREE action_tree_change: a category pressed again folds its leaves only")
 # The whole tree, folded by the orb.
 t.tap(tree.node("ActionCategory_attack"))
 var stood=tree._nodes.keys().filter(func(id):return id!=tree.ORB).map(func(id):return tree.node(id).get_global_rect().get_center())
 t.tap(orb.call());hold(tree)
 var folded=[ui.action_menu_open,tree._nodes.keys()==[tree.ORB],orb.call().get_global_rect()==home,orb.call().offset_transform_position==Vector2.ZERO,pictures.call().size()]
 t.check(folded==[false,true,true,true,1],"ACTION TREE action_tree_change: folding is done in the frame of the press, with the orb at its closed place: "+str(folded))
 run_to(tree,Motion.TREE_CLOSE/2.0)
 fade=pictures.call()[0] if pictures.call().size()==1 else null
 var taken=[]
 if fade!=null:
  taken=stood.filter(func(point):
   var reached=hover_at(t,point)
   return reached!=null and (reached==fade or fade.is_ancestor_of(reached)))
  taken.append_array(fade.get_children().filter(func(node):return node.get_focus_mode_with_override()!=Control.FOCUS_NONE))
 t.check(fade!=null and is_equal_approx(fade.modulate.a,0.125) and fade.get_child_count()==stood.size() and stood.size()>4 and taken.is_empty() and tree._tween!=null,"ACTION TREE action_tree_change: the fading picture takes no pointer and no focus: "+str(taken))
 t.tap(orb.call());hold(tree)
 var again=[ui.action_menu_open,pictures.call().size(),tree._tween!=null]
 t.tap(orb.call());hold(tree)
 again.append_array([ui.action_menu_open,pictures.call().size(),tree._nodes.keys()==[tree.ORB]])
 t.check(again==[true,0,true,false,1,true],"ACTION TREE action_tree_change: opening during the fade removes the picture and folding again leaves one: "+str(again))
 run_to(tree,Motion.TREE_CLOSE+0.01)
 t.check(landed(tree) and ui.game.export_snapshot()==frozen,"ACTION TREE action_tree_change: a folded tree at rest holds no picture and changed no state")
 # One frame a round, so tweens that ended have left the engine's list; the fade itself is held.
 var rounds=[]
 for i in 20:
  t.tap(orb.call());t.tap(orb.call());hold(tree)
  await t.frames(1)
  rounds.append([ui.layout.find_children("*","",true,false).size(),t.get_processed_tweens().size(),pictures.call().size()])
 t.check(rounds.all(func(row):return row[0]<=rounds[0][0] and row[1]<=rounds[0][1] and row[2]==1) and not ui.action_menu_open and ui.game.export_snapshot()==frozen,"ACTION TREE action_tree_change: forty presses in a row pile up no node, no tween and no picture: "+str([rounds[0],rounds.back()]))
 run_to(tree,1.0)
 # Folds the player did not ask for as such.
 var bare=func() -> bool: return not ui.action_menu_open and landed(ui._action_tree()) and ui._action_tree()._nodes.keys()==[tree.ORB]
 t.tap(t.action_button("BasicAttack_strike_0","node"))
 var aimed=bare.call() and ui.keyboard_input.selection.get("type","")=="strike"
 t.tap(t.action_button("DeepBreath","node"))
 var acted=bare.call() and ui.game.state.version==frozen.version+1
 await t.frames()
 var leaf=t.action_button("BasicAttack_strike_0","node")
 var version=ui.game.state.version
 await t.drag_control_to(leaf,String(ui.view.enemies[0].id))
 t.check(aimed and acted and bare.call() and ui.game.state.version==version+1,"ACTION TREE action_tree_change: a target choice, a submit and a landed drag clear the tree at once: "+str([aimed,acted,bare.call()]))
 # Asked for once more in the middle of a fade, past the entry that lands it first.
 t.action_button("BasicAttack_strike_0","node");tree=ui._action_tree()
 t.tap(tree.node("ActionCategory_self"))
 var fading=tree._fade
 tree._part(false)
 var held=tree.get_children().filter(func(child):return String(child.name).contains("ActionTreeFade"))
 t.check(fading!=null and fading.is_queued_for_deletion() and held==[tree._fade],"ACTION TREE action_tree_change: taking another picture drops the one still fading: "+str(held))
 ui.display_settings.reduced_card_motion=still;ui.selected_character=character
 ui.restart(42);await t.frames()

# Input in the middle of each segment of an opening. The press lands the whole motion before anything is
# judged, and is then judged once on the landed tree, in the same frame: a leaf that attacks parks one
# target choice, a leaf on oneself submits once, the release category opens one picker and leaves nothing
# of the tree, the orb and a press beside the nodes fold it, Escape folds one layer. The drawn place of a
# node on its way counts for nothing: a press there does what the same press does on a tree at rest. A
# button that is only let go, or a pointer that only moves, does not cut the motion short.
static func action_tree_interrupt(t) -> void:
 var ui=t.ui
 var character=ui.selected_character;var still=ui.display_settings.reduced_card_motion
 ui.display_settings.reduced_card_motion=false
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var orb=func(): return tree_entry(ui)
 var starts={"orb":0.0,"inner":Motion.TREE_INNER_AFTER,"outer":Motion.TREE_OUTER_AFTER}
 var lengths={"orb":Motion.TREE_MOVE,"inner":Motion.TREE_INNER,"outer":Motion.TREE_OUTER}
 # One page with a remembered category and the tree folded again, at rest.
 var ready=func(category: String) -> void:
  await release_page(t,"original","battle",["thigh"])
  ui.game.state.pressure=40;ui.render();await t.frames()
  t.tap(orb.call());t.tap(ui._action_tree().node(category));t.tap(orb.call())
 var outcome=func() -> Array: return [ui.action_menu_open,ui.action_tree_category,ui.selected_enemy,ui.keyboard_input.selection.get("type",""),ui._body_overlay_mode(),ui.show_menu,ui.game.state.version]
 var faults=[];var read=0
 for part in starts:
  for gesture in ["attack","submit","release","orb","escape","blank","picture","let go"]:
   var tag=[part,gesture]
   await ready.call("ActionCategory_self" if gesture=="submit" else "ActionCategory_attack")
   var home=orb.call().get_global_rect()
   var before=ui.game.export_snapshot();var other=ui.selected_enemy
   t.tap(orb.call())
   var tree=ui._action_tree();hold(tree)
   # Halfway in time a node of a ring is drawn over its own hit circle already: its picture is pressed
   # after a fifth of the time, between two rings.
   run_to(tree,starts[part]+lengths[part]*(0.2 if gesture=="picture" and part!="orb" else 0.5))
   if tree._tween==null or landed(tree): faults.append(tag+["is not moving"]);continue
   var target: Control=null;var point=Vector2.ZERO
   match gesture:
    "attack": target=tree.node("BasicAttack_strike_0")
    "submit": target=tree.node("DeepBreath")
    "release": target=tree.node("ManualRelease")
    "orb": target=orb.call()
    "blank": point=ui.actor_targets[String(ui.view.enemies.back().id)].get_global_rect().get_center()
    "picture":
     var node=tree.node({"orb":tree.ORB,"inner":tree._inner[0],"outer":tree._outer[0]}[part])
     point=node.get_global_rect().get_center()+node.offset_transform_position
     if tree._nodes.values().has(hover_at(t,point)): faults.append(tag+["is drawn over a node",node.name]);continue
   read+=1
   if target!=null: point=target.get_global_rect().get_center()
   if gesture=="let go":
    var running=tree._tween
    button_at(t,spot(tree.node("ActionCategory_cast")),false)
    if tree._tween!=running or landed(tree) or not ui.action_menu_open or ui.game.export_snapshot()!=before: faults.append(tag+["cut short"])
    continue
   if gesture=="escape":
    keys.push(t,KEY_ESCAPE)
    var left=[ui.action_menu_open,ui.action_tree_category,tree._outer.size(),tree._inner.all(func(id):return tree.node(id).offset_transform_position.is_zero_approx() and is_equal_approx(tree.node(id).modulate.a,1.0))]
    keys.push(t,KEY_ESCAPE,false)
    if left!=[true,"",0,true] or not ui.action_menu_open or ui.show_menu or ui.game.export_snapshot()!=before: faults.append(tag+left+[ui.show_menu])
    continue
   button_at(t,point,true)
   if gesture=="picture":
    button_at(t,point,false)
    var midway=outcome.call()
    await ready.call("ActionCategory_attack")
    t.tap(orb.call());tree=ui._action_tree();hold(tree);run_to(tree,1.0)
    var rested=landed(tree)
    button_at(t,point,true);button_at(t,point,false)
    if not rested or midway!=outcome.call(): faults.append(tag+[rested]+midway+["at rest"]+outcome.call())
    continue
   if gesture=="blank":
    var fade=tree.find_child("ActionTreeFade",false,false)
    var stand=fade!=null and fade.get_children().all(func(node):return node.offset_transform_position.is_zero_approx() and is_equal_approx(node.modulate.a,1.0))
    button_at(t,point,false)
    if ui.action_menu_open or not stand or ui.selected_enemy!=other or not ui.keyboard_input.selection.is_empty() or ui.game.export_snapshot()!=before: faults.append(tag+[ui.action_menu_open,stand,ui.selected_enemy])
    continue
   var pressed=[landed(tree),ui.action_menu_open,ui.game.state.version==before.version,ui.keyboard_input.selection.is_empty()]
   button_at(t,point,false)
   if pressed!=[true,true,true,true]: faults.append(tag+["press"]+pressed)
   var now=ui._action_tree()
   var closed=not ui.action_menu_open and now._nodes.keys()==[now.ORB] and orb.call().get_global_rect()==home
   var done=false
   match gesture:
    "attack": done=landed(now) and ui.keyboard_input.selection.get("type","")=="strike" and ui.game.export_snapshot()==before
    "submit": done=landed(now) and ui.game.state.version==before.version+1 and ui.game.state.pressure<before.pressure
    "release": done=landed(now) and ui.find_children("RestraintPicker","",true,false).size()==1 and ui._restraint_source().get("kind","")=="manual" and ui.game.export_snapshot()==before
    "orb": done=now.find_child("ActionTreeFade",false,false)!=null and ui.game.export_snapshot()==before
   if not closed or not done: faults.append(tag+["release",closed,done])
 t.check(faults.is_empty() and read==24,"ACTION TREE action_tree_interrupt: a press lands the motion first and is judged once on the landed tree: read=%d faults=%s" % [read,str(faults.slice(0,8))])
 ui.display_settings.reduced_card_motion=still;ui.selected_character=character
 ui.restart(42);await t.frames()

# The reduced-motion preference, turned on at the settings page's own toggle: opening, changing the
# category and folding stand at their end in the frame of the press, with no trail and no fading picture.
# Turned on in the middle of a motion it lands at the next step; turned off again it plays nothing until
# the next opening.
static func action_tree_still(t) -> void:
 var ui=t.ui
 var still=ui.display_settings.reduced_card_motion
 ui.restart(42);await t.frames()
 var orb=func(): return tree_entry(ui)
 # Turned on where the player turns it on: the settings page's own toggle, pressed as it stands on the
 # page, and the page closed again before the orb. The field the tree reads is written by that press.
 ui.display_settings.reduced_card_motion=false
 await t.open_menu()
 await Navigation.press(t,"OpenOptions")
 await Navigation.press(t,"ReducedCardMotion")
 var turned_on=ui.display_settings.reduced_card_motion
 await t.close_information()
 await t.frames()
 t.check(turned_on and ui.display_settings.reduced_card_motion and not ui.show_options and not ui.action_menu_open,"ACTION TREE action_tree_still: the settings page toggle turns reduced motion on and the closed page leaves the folded tree: "+str([turned_on,ui.display_settings.reduced_card_motion,ui.show_options,ui.action_menu_open]))
 var steps=[]
 for both in [false,true]:
  ui.display_settings.action_tree_both_rings=both
  t.tap(orb.call())
  var tree=ui._action_tree()
  steps.append(ui.action_menu_open and landed(tree) and tree._outer.is_empty()!=both)
  if not both:
   for id in ["ActionCategory_attack","ActionCategory_self"]:
    t.tap(tree.node(id));steps.append(landed(tree) and not tree._outer.is_empty())
  t.tap(orb.call());steps.append(not ui.action_menu_open and landed(tree) and tree._nodes.keys()==[tree.ORB])
 t.check(steps.all(func(step):return step),"ACTION TREE action_tree_still: with reduced motion every change is at its end in the frame of the press: "+str(steps))
 var landings=[]
 for change in ["opening","category","folding"]:
  ui.display_settings.reduced_card_motion=false;ui.display_settings.action_tree_both_rings=change=="opening"
  t.tap(orb.call())
  var tree=ui._action_tree()
  if change!="opening": t.tap(tree.node("ActionCategory_attack"))
  if change=="category": t.tap(tree.node("ActionCategory_self"))
  if change=="folding": t.tap(orb.call())
  hold(tree);run_to(tree,0.05)
  var moving=tree._tween!=null and not landed(tree)
  ui.display_settings.reduced_card_motion=true
  run_to(tree,0.051)
  var at_end=landed(tree)
  ui.display_settings.reduced_card_motion=false
  await t.frames()
  landings.append([moving,at_end,landed(tree),ui.action_menu_open])
  t.fold_action_tree()
 t.check(landings==[[true,true,true,true],[true,true,true,true],[true,true,true,false]],"ACTION TREE action_tree_still: turned on in the middle it lands at the next step and turned off it plays nothing again: "+str(landings))
 ui.display_settings.action_tree_both_rings=false;ui.display_settings.reduced_card_motion=still
 ui.restart(42);await t.frames()

# A page built anew shows the open tree at rest and does not play the opening again; a refresh that only
# changes what the leaves say keeps the motion at its moment and gives the new controls its picture.
static func action_tree_rebuild(t) -> void:
 var ui=t.ui
 var still=ui.display_settings.reduced_card_motion
 ui.display_settings.reduced_card_motion=false;ui.display_settings.action_tree_both_rings=true
 ui.restart(42);await t.frames()
 t.tap(ui.find_child("ActionMenuButton",true,false))
 var tree=ui._action_tree();hold(tree)
 run_to(tree,Motion.TREE_OUTER_AFTER+Motion.TREE_OUTER/2.0)
 var tween=tree._tween
 var drawn=func() -> Dictionary:
  var out={}
  for id in tree._nodes: out[id]=spot(tree.node(id))+tree.node(id).offset_transform_position
  return out
 var before=drawn.call();var old=tree.node("BasicAttack_strike_0")
 tree.configure(ui._action_tree_spec(),tree._groups.actions.map(func(leaf):
  var other=leaf.duplicate();other.cost=9
  return other))
 var after=drawn.call()
 t.check(tween!=null and tree._tween==tween and after.keys().size()==before.size() and before.keys().all(func(id):return after[id].is_equal_approx(before[id])) and tree.node("BasicAttack_strike_0")!=old and not landed(tree),"ACTION TREE action_tree_rebuild: new values keep the motion at its moment")
 var shown=tree.get_instance_id()
 ui.render()
 var built=ui._action_tree()
 t.check(built.get_instance_id()!=shown and ui.action_menu_open and landed(built) and not built._outer.is_empty(),"ACTION TREE action_tree_rebuild: a page built anew shows the open tree at rest")
 await t.frames()
 t.check(landed(built),"ACTION TREE action_tree_rebuild: nothing plays afterwards")
 ui.display_settings.action_tree_both_rings=false;ui.display_settings.reduced_card_motion=still
 ui.restart(42);await t.frames()

# An attack or a spell leaf by real presses: it records its form, folds the tree and waits for a
# target; no cost, no random step and no version move until a legal enemy is pressed, which submits the
# recorded form once at the version it was chosen at. The other enemy is hit, not the selected one. An
# older version, an attack or one on oneself, and an unusable leaf submit nothing. A leaf dragged onto an
# enemy still settles once.
static func action_tree_leaves(t) -> void:
 var ui=t.ui
 var character=ui.selected_character
 for row in [["original","strike",1],["original","fireball",0],["witch","witch_hand",1]]:
  ui.selected_character=row[0];ui.restart(42)
  ui.game.state.energy=6
  for enemy in ui.game.state.enemies: enemy.hp=200;enemy.max_hp=200
  if row[0]=="witch":
   ui.render();await t.frames()
   t.check(await t.click("attack",{"type":row[1],"form":0}),"ACTION TREE action_tree_leaves: a real preparation charges the release")
  ui.render();await t.frames()
  var foe=String(ui.view.enemies.back().id)
  ui.selected_enemy=String(ui.view.enemies[0].id);ui.render();await t.frames()
  var before=ui.game.export_snapshot()
  var leaf=t.action_button("BasicAttack_%s_%d" % [row[1],row[2]],"node")
  t.check(leaf!=null and not leaf.disabled and not leaf.drag_payload.is_empty(),"ACTION TREE action_tree_leaves: "+str(row)+" is offered")
  if leaf==null: continue
  t.tap(leaf)
  var parked=ui.keyboard_input.selection.duplicate()
  t.check(ui.attack_forms[row[1]]==row[2] and parked.get("type","")==row[1] and parked.version==ui.view.version and not ui.action_menu_open and not ui.keyboard_input.choices.is_empty() and ui.game.export_snapshot()==before,"ACTION TREE action_tree_leaves: the press records the form and a target choice only: "+str(row))
  await t.frames()
  var fact=Queries.find(ui.view,"attack",{"type":row[1],"form":row[2],"enemy":foe})
  await t.click_control(ui.actor_targets[foe])
  var after=ui.game.export_snapshot()
  var hurt=range(before.enemies.size()).filter(func(i):return after.enemies[i].hp!=before.enemies[i].hp).map(func(i):return String(before.enemies[i].id))
  t.check(after.version==before.version+1 and after.energy==before.energy-fact.cost and (hurt==[foe] or (fact.has("casting") and hurt.is_empty())) and ui.keyboard_input.selection.is_empty(),"ACTION TREE action_tree_leaves: a legal enemy submits the recorded form once: "+str([row,hurt,foe]))
 ui.selected_character="original";ui.restart(42);ui.game.state.energy=6;ui.game.state.pressure=40;ui.render();await t.frames()
 # A leaf from an older version: the press is refused where it is made.
 var strike=t.action_button("BasicAttack_strike_1","node")
 var tree=ui._action_tree()
 var before=ui.game.export_snapshot()
 var held=tree._data["BasicAttack_strike_1"].leaf
 ui._press_action_leaf(held,int(ui.view.version)-1)
 t.check(strike!=null and ui.keyboard_input.selection.is_empty() and ui.attack_forms.get("strike",0)==0 and ui.game.export_snapshot()==before,"ACTION TREE action_tree_leaves: a leaf of an older version arms nothing")
 # A leaf on oneself by a real press, on a tree one version behind the page.
 var breath=t.action_button("DeepBreath","node")
 tree.version=int(ui.view.version)-1
 t.tap(breath)
 t.check(not breath.disabled and ui.action_menu_open and tree.node("DeepBreath")==breath and ui.game.export_snapshot()==before,"ACTION TREE action_tree_leaves: a leaf on oneself of an older version submits nothing and keeps the tree")
 tree.version=int(ui.view.version)
 var hp=ui.game._enemy(String(ui.view.enemies[0].id)).hp
 await t.drag_control_to(t.action_button("BasicAttack_strike_0","node"),String(ui.view.enemies[0].id))
 t.check(ui.game.state.version==before.version+1 and ui.game._enemy(String(before.enemies[0].id)).hp<hp and not ui.action_menu_open,"ACTION TREE action_tree_leaves: a leaf dragged onto an enemy settles once and folds the tree")
 # A drag let go on blank brings the tree back with nothing spent.
 before=ui.game.export_snapshot()
 var leaf=t.action_button("BasicAttack_strike_0","node")
 await t.lift(leaf.get_global_rect().get_center())
 var cleared=ui.action_menu_open and is_zero_approx(ui._action_tree().modulate.a)
 await t.move_mouse(Vector2(800,30),true);await t.mouse_button(Vector2(800,30),MOUSE_BUTTON_LEFT,false);await t.frames()
 t.check(cleared and ui.action_menu_open and is_equal_approx(ui._action_tree().modulate.a,1.0) and t.action_button("BasicAttack_strike_0","node")==leaf and ui.game.export_snapshot()==before,"ACTION TREE action_tree_leaves: a dragged leaf clears the stage and a cancelled drag brings the tree back")
 ui.selected_character=character
 ui.restart(42);await t.frames()

# A leaf on oneself by real presses: a breath, a posture and each witch preparation fold the tree and
# submit once at once, with no target choice in between; a posture can still be dragged onto the hero.
# The witch's four preparations are leaves of the self category only and name the selected enemy, her
# releases are leaves of the cast category only, she has no attack category, and the mouth's mass spell
# is confirmed once.
static func action_tree_prepare(t) -> void:
 var ui=t.ui
 var character=ui.selected_character
 ui.selected_character="original";ui.restart(42);ui.game.state.pressure=40;ui.render();await t.frames()
 for id in ["DeepBreath","Posture_sit"]:
  var before=ui.game.state.version
  t.tap(t.action_button(id,"node"))
  t.check(ui.game.state.version==before+1 and not ui.action_menu_open and ui.keyboard_input.selection.is_empty() and ui.find_child("KeyboardTargets",true,false)==null,"ACTION TREE action_tree_prepare: "+id+" submits once at the press with no target choice")
  await t.frames()
 var version=ui.game.state.version
 await t.drag_control_to(t.action_button("","posture","stand"),"hero")
 t.check(ui.view.posture=="stand" and ui.game.state.version==version+1,"ACTION TREE action_tree_prepare: a posture leaf dragged onto the hero still acts once")
 ui.selected_character="witch";ui.restart(42);ui.game.state.energy=20;ui.render();await t.frames()
 ui.selected_enemy=String(ui.view.enemies.back().id);ui.render();await t.frames()
 t.tap(ui.find_child("ActionMenuButton",true,false))
 var tree=ui._action_tree()
 var charges=tree._leaves_of("self").filter(func(leaf):return String(leaf.id).begins_with("BasicAttack_"))
 var parts=charges.map(func(leaf):return String(leaf.row.payload.type))
 t.check(tree.node("ActionCategory_attack")==null and parts==["witch_hand","witch_mouth","witch_legs","witch_mind"] and charges.all(func(leaf):return leaf.row.payload.charge_action and leaf.row.payload.enemy==ui.selected_enemy and leaf.payload.is_empty()) and tree._leaves_of("cast").all(func(leaf):return not leaf.row.payload.get("charge_action",false)),"ACTION TREE action_tree_prepare: the four preparations stand on the self category with the selected enemy's row, the releases on the cast category: "+str(parts))
 ui._set_action_menu(false)
 for part in parts:
  var before=ui.game.export_snapshot()
  var leaf=t.action_button("BasicAttack_%s_0" % part,"node")
  if leaf.disabled: t.check(false,"ACTION TREE action_tree_prepare: "+part+" is usable");continue
  t.tap(leaf)
  var place=String(part).trim_prefix("witch_")
  t.check(ui.game.state.version==before.version+1 and ui.game.state.witch_charges[place]==before.witch_charges[place]+1 and ui.keyboard_input.selection.is_empty() and not ui.action_menu_open and ui.game.state.enemies.map(func(e):return e.hp)==before.enemies.map(func(e):return e.hp),"ACTION TREE action_tree_prepare: "+part+" charges once at the press, with no target choice and no damage")
  await t.frames()
 var mass=t.action_button("BasicAttack_witch_mouth_1","node")
 t.check(mass!=null and not mass.disabled,"ACTION TREE action_tree_prepare: the mouth release is offered after its preparation")
 if mass!=null and not mass.disabled:
  version=ui.game.state.version
  t.tap(mass)
  var parked=ui.game.state.version==version and ui.keyboard_input.selection.get("type","")=="witch_mouth"
  await t.click_control(ui.actor_targets[ui.selected_enemy])
  t.check(parked and ui.game.state.version==version+1 and ui.game.state.witch_charges.mouth==0,"ACTION TREE action_tree_prepare: the mouth's mass spell waits for one confirmation and settles once")
 ui.selected_character=character
 ui.restart(42);await t.frames()

# A page in `phase` for `who` with no card that frees and the given restraints; null when the phase
# cannot be reached.
static func release_page(t, who: String, phase: String, slots: Array) -> Array:
 var ui=t.ui
 ui.selected_character=who
 if phase=="prison": await t.start_practice("Practice_prison_test")
 else:
  ui.restart(42)
  if phase!="battle": ui.game.state.phase=phase;ui.game.state[phase+"_left"]=3
 ui.game.state.equipment.clear();ui.game.state.links.clear();ui.game.state.composites.clear();ui.game.state.special_equipment.clear()
 ui.game._discard_end();ui.game.state.hand.clear();ui.game.state.energy=5
 var worn=slots.map(func(slot):return ui.game.add_fixture(slot,60,100))
 ui.render();await t.frames()
 return worn

# Bare-hand release without any card, for both characters in the four phases that act: a click, a tap
# and a keyboard confirm on the release category fold the tree in the same frame and leave one picker
# on the bare-hand source, with no parked attack, no chosen card, no mixed target and no cost. Leaving it
# submits nothing and keeps the category remembered in battle. The one usable piece submits once, for its
# own id, and the layer closes; a removed piece is gone and a piece only loosened comes back with
# the durability its row promised. Either end of a link rope submits its one row once.
static func manual_release(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd");var touch=preload("res://tests/touch_ui_cases.gd")
 var character=ui.selected_character
 var ways={"battle":"mouse","prepare":"touch","rest":"keys","prison":"mouse"}
 var open=func(way: String) -> void:
  t.tap(ui.find_child("ActionMenuButton",true,false))
  var node=ui._action_tree().node("ManualRelease")
  if way=="mouse": t.tap(node)
  elif way=="touch": await touch.tap(t,node)
  else:
   node.grab_focus();await keys.tap(t,KEY_ENTER)
 for who in ["original","witch"]:
  for phase in ways:
   var worn=await release_page(t,who,phase,["thigh"])
   if String(ui.view.phase)!=phase: t.check(false,"MANUAL RELEASE manual_release: "+who+" reaches "+phase+": "+String(ui.view.phase));continue
   var tag=who+" "+phase+": "
   if phase=="battle":
    t.action_button("DeepBreath","node");t.tap(ui.find_child("ActionMenuButton",true,false))
   var kept=ui.action_tree_remembered
   var before=ui.game.export_snapshot()
   await open.call(ways[phase])
   var pickers=ui.find_children("RestraintPicker","",true,false)
   t.check(not ui.action_menu_open and pickers.size()==1 and ui._restraint_source().get("kind","")=="manual" and ui.keyboard_input.selection.is_empty() and ui.selected_card=="" and not ui._selecting_hand() and ui.find_child("KeyboardTargets",true,false)==null and ui.game.export_snapshot()==before,"MANUAL RELEASE manual_release: "+tag+"the "+ways[phase]+" entry folds the tree and opens one picker with no cost")
   if pickers.is_empty(): continue
   await t.frames(2)
   await keys.tap(t,KEY_ESCAPE);await t.frames()
   t.check(ui._body_overlay_mode()=="" and ui.manual_pick_version==-1 and ui.action_tree_remembered==kept and (phase!="battle" or kept=="self") and ui.game.export_snapshot()==before,"MANUAL RELEASE manual_release: "+tag+"leaving submits nothing and keeps the remembered category")
   await open.call("mouse");await t.frames(2)
   var row=Queries.find(ui.view,"manual",{"target":worn[0].id})
   var frame=t.restraint_frame("",worn[0].id)
   t.check(row.get("valid",false) and frame!=null and String(frame.get_meta("frame_kind",""))=="open","MANUAL RELEASE manual_release: "+tag+"the worn piece is a usable frame")
   if frame==null or not row.get("valid",false): continue
   await t.click_control(frame);await t.frames(2)
   var left=ui.game._equipment(worn[0].id)
   t.check(ui.game.state.version==before.version+1 and ui.view.energy==before.energy-row.cost and (left.is_empty() if row.payload.after<=0.0 else is_equal_approx(left.durability,row.payload.after)) and ui._body_overlay_mode()=="" and ui.find_child("RestraintPicker",true,false)==null and not ui.show_body and ui.find_child("BattleFilter",true,false)==null,"MANUAL RELEASE manual_release: "+tag+"one press releases that piece once and closes the layer")
 # Restricted arms only loosen one tier: the row's own promise is what lands and what shows again.
 var bound=await release_page(t,"original","battle",["forearm","thigh"])
 var partial=Queries.facts(ui.view,"manual").filter(func(c):return c.valid and c.payload.after>0.0)
 t.check(not partial.is_empty(),"MANUAL RELEASE manual_release: the arm fixture leaves a piece that only loosens")
 if not partial.is_empty():
  var id=String(partial[0].payload.target)
  await open.call("mouse");await t.frames(2)
  await t.click_control(t.restraint_frame("",id));await t.frames(2)
  var landed=float(ui.game._equipment(id).durability)
  var closed=ui._body_overlay_mode()==""
  await open.call("mouse");await t.frames(2)
  var shown=ui.find_child("RestraintPicker",true,false)
  t.check(closed and is_equal_approx(landed,partial[0].payload.after) and shown!=null and is_equal_approx(float(shown._frame(id).durability),landed),"MANUAL RELEASE manual_release: a loosened piece is closed on once and shows its landed durability when opened again: "+str([closed,landed,bound.size()]))
  await keys.tap(t,KEY_ESCAPE);await t.frames()
 for end in [0,1]:
  var ends=await release_page(t,"original","battle",["thigh"])
  var anchor=ui.game._install_special("crotch_rope_low","special_3_a")
  var rope=ui.game._install_link(anchor.id,ends[0].id,8,"fixture")
  ui.render();await t.frames()
  await open.call("mouse");await t.frames(2)
  var frames=ui.find_children("RestraintFrame_*","",true,false).filter(func(f):return String(f.get_meta("target",""))==String(rope.get("id","none")))
  var fact=Queries.find(ui.view,"manual",{"target":rope.get("id","none")})
  t.check(frames.size()==2 and fact.get("valid",false),"MANUAL RELEASE manual_release: a link rope shows both ends: "+str([frames.size(),fact.get("reason","")]))
  if frames.size()!=2 or not fact.get("valid",false): continue
  var version=ui.game.state.version
  await t.click_control(frames[end]);await t.frames(2)
  t.check(ui.game.state.version==version+1 and (ui.game._equipment(rope.id).is_empty() if fact.payload.after<=0.0 else is_equal_approx(ui.game._equipment(rope.id).durability,fact.payload.after)),"MANUAL RELEASE manual_release: either end of a link rope releases it once: end %d" % end)
 ui.selected_character=character
 ui.restart(42);await t.frames()

# What the bare-hand picker cannot do, on real pages: a bare body greys the category with its reason and
# opens nothing; every other body opens it, whatever is usable. Each frame follows its bare-hand row:
# usable only when the row is, else grey with the row's reason (a piece without a row says why it has
# none), and pressing a grey frame submits nothing. Covered pieces of one part, a locked body, no energy,
# a special piece with and without a row and an unlocked collar with free and with bound arms are read.
static func manual_release_gray(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd");var touch=preload("res://tests/touch_ui_cases.gd")
 var character=ui.selected_character
 var open=func() -> void:
  t.tap(ui.find_child("ActionMenuButton",true,false))
  var node=ui._action_tree().node("ManualRelease")
  if node!=null: t.tap(node)
  await t.frames(2)
 for who in ["original","witch"]:
  await release_page(t,who,"battle",[])
  var before=ui.game.export_snapshot()
  t.tap(ui.find_child("ActionMenuButton",true,false))
  var node=ui._action_tree().node("ManualRelease")
  var said=await t.hover_detail(node)
  t.tap(node);await t.frames()
  t.check(node.disabled and node.greyed and said.contains("没有拘束具") and ui._body_overlay_mode()=="" and ui.find_child("RestraintPicker",true,false)==null and ui.manual_pick_version==-1 and ui.game.export_snapshot()==before,"MANUAL GRAY manual_release_gray: "+who+": a bare body greys the category with its reason and opens nothing: "+said)
  ui._set_action_menu(false)
  var cases={
   "locked":func(): ui.game.state.equipment[0].locked=true,
   "no energy":func(): ui.game.state.energy=0,
   "covered":func(): ui.game.add_fixture("palm",60,100);ui.game.add_fixture("fingers",30,100);ui.game.add_fixture("wrist",30,100),
   "special":func(): ui.game._install_special("nipple_clamp_low","special_1_a");ui.game._install_special("crotch_rope_low","special_3_a"),
   "collar, free arms":func(): ui.game.add_fixture("neck",60,100,false,0,"collar"),
   "collar, bound arms":func(): ui.game.add_fixture("neck",60,100,false,0,"collar");ui.game.add_fixture("wrist",60,100);ui.game.add_fixture("forearm",60,100),
  }
  for name in cases:
   var fixture=await release_page(t,who,"battle",["thigh"])
   cases[name].call()
   ui.render();await t.frames()
   before=ui.game.export_snapshot()
   await open.call()
   var picker=ui.find_child("RestraintPicker",true,false)
   var tag="MANUAL GRAY manual_release_gray: "+who+", "+name+": "
   t.check(picker!=null and ui.game.export_snapshot()==before and not fixture.is_empty(),tag+"the picker opens with no cost")
   if picker==null: continue
   var rows={}
   for c in Queries.release_offers(ui.view,{"kind":"manual","version":ui.view.version},ui.view.version): rows[String(c.payload.target)]=c
   var worn=Queries.restraint_ids(ui.view).keys()
   var faults=worn.filter(func(id):return not picker._frames.keys().any(func(key):return String(picker._frame(key).get("target",key))==String(id)))
   var grey=0
   for f in picker.find_children("RestraintFrame_*","",true,false):
    var id=String(f.get_meta("target",""));var row: Dictionary=rows.get(id,{})
    var usable=row.get("valid",false)
    if (String(f.get_meta("frame_kind",""))=="open")!=usable: faults.append([id,f.get_meta("frame_kind",""),usable])
    if usable: continue
    grey+=1
    var shown=await t.hover_detail(f)
    if shown=="" or (not row.is_empty() and not shown.contains(String(row.reason))): faults.append([id,"reason",shown,row.get("reason","")])
    if is_instance_valid(f) and f.is_inside_tree(): await t.click_control(f)
   t.check(faults.is_empty() and (grey>0 or name.begins_with("collar") or name in ["covered","special"]) and ui._body_overlay_mode()=="restraint" and ui.game.export_snapshot()==before,tag+"every frame follows its bare-hand row and a grey one submits nothing: grey=%d %s" % [grey,str(faults)])
   if name=="locked" or name=="no energy":
    # Tab reaches a grey frame and Enter leaves it alone; a held finger reads it and submits nothing.
    await keys.tap(t,KEY_TAB);await keys.tap(t,KEY_ENTER)
    var focused=picker.focus_id!="" and ui.game.export_snapshot()==before
    var held=t.restraint_frame("",String(worn[0])).get_global_rect().get_center()
    await touch.hold(t,held)
    var read=is_instance_valid(ui.term_popup) and t.visible_text(ui.term_popup).contains(String(rows[String(worn[0])].reason))
    await touch.finger(t,held,false);await t.frames()
    t.check(worn.all(func(id):return not rows.get(String(id),{}).get("valid",false)) and focused and read and ui._body_overlay_mode()=="restraint" and ui.game.export_snapshot()==before,tag+"no piece is usable, by key or by a held finger: "+str([focused,read]))
   await keys.tap(t,KEY_ESCAPE);await t.frames()
 ui.selected_character=character
 ui.restart(42);await t.frames()

# A bare-hand picker outlives neither its version nor its source: with the picker open another version
# of the page closes it before the next frame is drawn, a press where its frame stood pays nothing and
# no dim layer stays; a second release of the same version is refused; a body layer opened next is a
# plain inspection. The row of a frame kept from the older version is refused by the submit entry.
static func manual_release_stale(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var character=ui.selected_character
 var worn=await release_page(t,"original","battle",["thigh"])
 var open=func() -> void:
  t.tap(ui.find_child("ActionMenuButton",true,false));t.tap(ui._action_tree().node("ManualRelease"));await t.frames(2)
 await open.call()
 var frame=t.restraint_frame("",worn[0].id)
 var spot=frame.get_global_rect().get_center()
 var opened=int(ui.view.version)
 ui.game.state.version+=1;ui.render();await t.frames(1)
 var gone=ui._body_overlay_mode()=="" and ui.find_child("RestraintPicker",true,false)==null and ui.find_child("BattleFilter",true,false)==null and ui.manual_pick_version==-1
 var before=ui.game.export_snapshot()
 await t.move_mouse(spot);await t.mouse_button(spot,MOUSE_BUTTON_LEFT,true);await t.mouse_button(spot,MOUSE_BUTTON_LEFT,false);await t.frames()
 t.check(gone and ui.game.export_snapshot()==before,"MANUAL STALE manual_release_stale: a changed version closes the picker with no dim layer left and its frame pays nothing")
 if ui.show_body: await keys.tap(t,KEY_ESCAPE)
 await open.call()
 var now=int(ui.view.version)
 var current=ui.find_child("RestraintPicker",true,false)
 var row=Queries.find(ui.view,"manual",{"target":worn[0].id})
 ui._restraint_choose(row,current,opened)
 var refused=ui.game.export_snapshot()==before and ui.find_child("RestraintPicker",true,false)==current
 await t.click_control(t.restraint_frame("",worn[0].id));await t.frames(2)
 var once=ui.game.export_snapshot()
 ui.command_router.emit("manual",row,now);await t.frames(2)
 t.check(refused and once.version==before.version+1 and ui.game.export_snapshot()==once,"MANUAL STALE manual_release_stale: a choice opened at another version is dropped, the same version releases once and a second submit changes nothing")
 ui.game.add_fixture("wrist",60,100);ui.render();await t.frames()
 await keys.tap(t,KEY_B)
 t.check(ui._body_overlay_mode()=="browse" and ui._restraint_source().is_empty(),"MANUAL STALE manual_release_stale: the body layer opened after a release only inspects")
 ui.selected_character=character
 ui.restart(42);await t.frames()

# Cards that act on restraints, by real pointer: a click or a drag opens the picker and the chosen
# frame submits once with the row's own damage, energy and mana and touches no other piece. A grey
# frame (no energy, no mana, already unlocked) shows the row's reason and submits nothing.
static func card_release(t) -> void:
 var ui=t.ui;var keys=preload("res://tests/keyboard_ui_cases.gd")
 var cards=preload("res://tests/curse_cases.gd")
 var offer=func(uid: String, target: String) -> Dictionary: return (Queries.release_offers(ui.view,{"card_uid":uid,"free":false,"version":ui.view.version},ui.view.version).filter(func(c):return c.payload.target==target)+[{}])[0]
 ui.restart(42);ui.game.state.equipment.clear();ui.game.state.items.clear();ui.game._discard_end()
 var wrist=ui.game.add_fixture("wrist",60,100)
 var ankle=ui.game.add_fixture("ankle",60,100)
 var uids={}
 for type in ["strain","slip"]:
  uids[type]=cards.give(ui.game,type).uid;ui.card_faces[uids[type]]=false
 ui.game.state.energy=6;ui.render();await t.frames()
 var c=offer.call(uids.strain,wrist.id)
 var energy=ui.view.energy
 await t.move_mouse(t.card_point(uids.strain))
 await t.mouse_button(t.card_point(uids.strain),MOUSE_BUTTON_LEFT,true);await t.mouse_button(t.card_point(uids.strain),MOUSE_BUTTON_LEFT,false)
 await t.settle_picker(wrist.id)
 t.check(c.get("valid",false) and not ui.view.hand.any(func(card):return card.uid==uids.strain) and ui.view.energy==energy-c.cost and is_equal_approx(ui.game._equipment(wrist.id).durability,60-c.payload.preview.damage) and ui.game._equipment(ankle.id).durability==60,"CARD RELEASE a clicked strain submits exactly once on the pressed frame with formal damage and fee")
 ui.game.state.energy=0;ui.render();await t.frames()
 var frozen=ui.game.export_snapshot()
 c=offer.call(uids.slip,ankle.id)
 await t.open_body_menu(uids.slip)
 var gray=t.restraint_frame("",ankle.id)
 var said=await t.hover_detail(gray)
 await t.click_control(gray)
 t.check(not c.valid and said.contains(c.reason) and ui.game.export_snapshot()==frozen,"CARD RELEASE without energy the frame shows the formal reason and submits nothing: "+said)
 await keys.tap(t,KEY_ESCAPE)
 ui.game.state.energy=3;ui.render();await t.frames()
 c=offer.call(uids.slip,ankle.id);energy=ui.view.energy
 await t.lift(t.card_point(uids.slip))
 var dragging=t.root.gui_is_dragging()
 var spot=t.blank_stage_point()
 await t.move_mouse(spot,true);await t.mouse_button(spot,MOUSE_BUTTON_LEFT,false);await t.frames()
 await t.settle_picker(ankle.id)
 t.check(dragging and c.valid and not ui.view.hand.any(func(card):return card.uid==uids.slip) and ui.view.energy==energy-c.cost and is_equal_approx(ui.game._equipment(ankle.id).durability,60-c.payload.preview.damage),"CARD RELEASE a dragged slip submits once on the pressed frame")
 # Magic: lowering, then unlocking.
 ui.restart(42);ui.game.state.equipment.clear();ui.game._discard_end();ui.game.state.energy=8
 wrist=ui.game.add_fixture("wrist",100,100);ankle=ui.game.add_fixture("ankle",7,10,true)
 var ease=cards.give(ui.game,"ease");var unlock=cards.give(ui.game,"unlock")
 ui.card_faces[ease.uid]=false;ui.card_faces[unlock.uid]=false
 ui.render();await t.frames()
 c=offer.call(ease.uid,wrist.id);frozen=ui.game.export_snapshot()
 await t.open_body_menu(ease.uid)
 await t.settle_picker(wrist.id)
 var lowered=ui.game._equipment(wrist.id)
 t.check(c.get("valid",false) and c.payload.mode=="lower" and (lowered.is_empty() if c.payload.after<=0.0 else is_equal_approx(lowered.get("durability",-1.0),c.payload.after)) and ui.view.energy==frozen.energy-c.cost and ui.view.mana==frozen.mana-c.mana and ui.game._equipment(ankle.id).durability==7 and ui.game._equipment(ankle.id).locked and ui.selected_card=="","CARD RELEASE a lowering spell acts on the pressed piece once with formal spell costs")
 # Not consumed by the refusals below: an unlocked piece and a spent mana pool each keep the card.
 wrist=ui.game.add_fixture("wrist",7);ui.render();await t.frames()
 for blocked in [["",wrist.id],["mana",ankle.id]]:
  if blocked[0]=="mana": ui.game.state.mana=0
  ui.render();await t.frames()
  c=offer.call(unlock.uid,blocked[1]);frozen=ui.game.export_snapshot()
  await t.open_body_menu(unlock.uid)
  gray=t.restraint_frame("",blocked[1]);said=await t.hover_detail(gray)
  if gray!=null: await t.click_control(gray)
  t.check(not c.valid and gray!=null and said.contains(c.reason) and ui.game.export_snapshot()==frozen,"CARD RELEASE a refused unlock keeps its target and the original reason without spending: "+str(blocked)+" "+said)
  await keys.tap(t,KEY_ESCAPE)
 ui.game.state.mana=90;ui.render();await t.frames()
 c=offer.call(unlock.uid,ankle.id);frozen=ui.game.export_snapshot()
 await t.open_body_menu(unlock.uid)
 await t.settle_picker(ankle.id)
 t.check(c.valid and not ui.game._equipment(ankle.id).locked and ui.game._equipment(ankle.id).durability==7 and ui.view.energy==frozen.energy-c.cost and ui.view.mana==frozen.mana-c.mana and not ui.view.hand.any(func(card):return card.uid==unlock.uid),"CARD RELEASE unlocking frees only the pressed piece and pays formal costs once")
 ui.restart(42);await t.frames()

# Body details: Left and Right step through the pieces of the inspected region in the picker's order,
# across its small parts, unfold the current one and change nothing in the game; without an open
# inspection the keys do nothing. The details keep the one-press release, the manual loosening and the
# reason of a refused one. X and V arm the kick and the close strike.
static func browse_navigation(t) -> void:
 var ui=t.ui;var keys=preload("res://tests/keyboard_ui_cases.gd")
 var quick=preload("res://ui/quick_release_bar.gd")
 ui.restart(42);ui.game.state.equipment.clear();ui.game.state.energy=8
 var palm=ui.game.add_fixture("palm",60,100)
 var fingers=ui.game.add_fixture("fingers",30,100)
 var wrist=ui.game.add_fixture("wrist",25,100)
 ui.render();await t.frames()
 var frozen=ui.game.export_snapshot()
 await keys.tap(t,KEY_RIGHT)
 t.check(not ui.show_body and ui.quick_release_inspected=="","BROWSE the arrow keys do nothing with no body details open")
 await t.inspect_body("wrist")
 var seen=[]
 for i in 4:
  await keys.tap(t,KEY_RIGHT)
  var id=String(ui.quick_release_inspected)
  var card=ui.find_child("EquipmentCard_"+id,true,false)
  if card==null or not card.find_child("EquipmentActions",true,false).visible: seen.append("folded "+id)
  else: seen.append(id)
 var expected=[palm.id,fingers.id,wrist.id]
 t.check(seen.slice(0,3).all(func(id):return id in expected) and seen[0]!=seen[1] and seen[1]!=seen[2] and seen[2]!=seen[0] and seen[3]==seen[0] and ui.game.export_snapshot()==frozen,"BROWSE Right walks every piece of the region once, unfolds it and starts again: "+str(seen))
 await keys.tap(t,KEY_LEFT)
 t.check(ui.quick_release_inspected==seen[2],"BROWSE Left goes back one piece")
 var region=ui.keyboard_input.cycle_region()
 t.check(region!="" and quick.ordered_equipment(ui,ui.view.body_regions.filter(func(r):return r.id==region)[0]).size()==3,"BROWSE the region of the inspected part owns the order: "+region)
 await keys.tap(t,KEY_ESCAPE)
 t.check(not ui.show_body and ui.quick_release_inspected=="" and ui.game.export_snapshot()==frozen,"BROWSE leaving the details forgets the piece")
 # Loosening from the details is unchanged: the row of the open piece submits once.
 ui.restart(42);ui.game.state.equipment.clear();ui.game.state.energy=8
 var thigh=ui.game.add_fixture("thigh",60,100);ui.render();await t.frames()
 await t.inspect_body("thigh")
 var row=Queries.find(ui.view,"manual",{"target":thigh.id})
 var release=ui.find_child("QuickRelease_"+thigh.id,true,false)
 t.check(row.valid and release!=null and not release.disabled,"BROWSE the details keep the one-press release")
 if release!=null:
  var version=ui.game.state.version
  await t.click_control(release);await t.frames()
  t.check(ui.game.state.version==version+1 and (ui.game._equipment(thigh.id).is_empty() or ui.game._equipment(thigh.id).durability<60),"BROWSE the one-press release submits once")
 ui.restart(42);ui.keyboard_input.settings.defaults();ui.render();await t.frames()
 await keys.tap(t,KEY_X)
 t.check(ui.keyboard_input.selection.get("type","")=="kick","KEYS X selects kick")
 await keys.tap(t,KEY_ESCAPE);await keys.tap(t,KEY_V)
 t.check(ui.keyboard_input.selection.get("type","")=="heavy","KEYS V selects close strike")
 await keys.tap(t,KEY_ESCAPE)
 ui.restart(42);await t.frames()

# Outside battle the tree keeps the actions that phase allows: the breath pays and lowers pressure
# in the prepare and rest phases, opening and folding the tree there is read-only, and the prison's
# explored cell has the tree too.
static func noncombat_actions(t) -> void:
 var ui=t.ui
 for phase in ["prepare","rest"]:
  ui.restart(42);ui.game.state.phase=phase;ui.game.state.pressure=40;ui.render();await t.frames()
  var frozen=ui.game.export_snapshot()
  t.check(t.action_button("DeepBreath","node")!=null and ui.game.export_snapshot()==frozen,"NONCOMBAT keeps the tree and the breath: "+phase)
  var calm=Queries.find(ui.view,"pressure")
  t.check(calm.valid and await t.click("calm") and ui.view.energy==frozen.energy-calm.cost and ui.game.state.pressure<frozen.pressure,"NONCOMBAT breath still pays and lowers pressure: "+phase)
 await t.start_practice("Practice_prison_test")
 t.check(t.action_button("DeepBreath","node")!=null,"NONCOMBAT exploration keeps the tree")
 ui.restart(42);await t.frames()

# An unusable leaf without energy, for each attack type: greyed and locked, its cost numeral centred on
# the medallion, its row's reason in the details; bound legs state the formal restriction.
static func disabled_leaves(t) -> void:
 var ui=t.ui
 ui.restart(42);ui.game.state.energy=0;ui.render();await t.frames()
 for type in ["strike","heavy","kick","fireball"]:
  var button=t.action_button("BasicAttack_"+type,"node")
  await t.frames()
  var badge=button.get_node("BasicActionEnergy");var cost=badge.get_node("EnergyCost")
  var row=Queries.find(ui.view,"attack",{"type":type,"form":0,"enemy":ui.selected_enemy})
  var said=await t.hover_detail(button)
  t.check(button.disabled and button.greyed and button.has_node("ActionLocked") and row.reason!="" and said.contains(row.reason),"BASIC UI an unavailable leaf is greyed, locked and says why: "+type+" "+said)
  t.check(cost.text==str(row.cost) and cost.get_global_rect().get_center().distance_to(badge.get_global_rect().get_center())<0.5 and button.get_global_rect().encloses(badge.get_global_rect()),"BASIC UI the energy numeral stays centred inside its medallion: "+type)
 ui.restart(42);ui.game.add_fixture("thigh",4);ui.render();await t.frames()
 var kick=t.action_button("BasicAttack_kick_0","node")
 t.check(kick.disabled and (await t.hover_detail(kick)).contains("需要双腿活动自由"),"BASIC UI bound legs use the concise official restriction rather than a generic unavailable label")
 # Mana and the cast chance stay readable, whole, in both shipped locales.
 ui.restart(42);ui.game.state.round=2;ui.render();await t.frames()
 for locale in ["en_US","zh_CN"]:
  ui._set_language(locale);await t.frames()
  var fire=Queries.find(ui.view,"attack",{"type":"fireball","form":0,"enemy":ui.selected_enemy})
  var said=await t.hover_detail(t.action_button("BasicAttack_fireball","node"))
  t.check(said.contains(ui.game.number(fire.mana)) and said.contains(fire.casting.percent),"BASIC UI the details state mana and cast chance at "+locale+": "+said)
 ui._set_language("zh_CN");ui.restart(42);await t.frames()

static func exploration_fireball(t) -> void:
 var ui=t.ui;var click=preload("res://tests/target_sidebar_ui_cases.gd")
 ui.restart(42);ui.game.state.phase="prepare";ui.game.state.equipment.clear();ui.game.state.energy=8
 var target=ui.game.add_fixture("wrist",60,100)
 ui.render();await t.frames()
 var fire=t.action_button("BasicAttack_fireball","node")
 t.check(fire!=null and fire.disabled and (await t.hover_detail(fire)).contains("需要炫火自解"),"FIRE exploration retains a disabled fireball with its missing-ability reason")
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"flame_flourish")
 ui.render();await t.frames()
 var power=Queries.find(ui.view,"card",{"uid":card.uid,"free":false})
 ui.command_router.emit(String(power.payload.get("kind","")),power,ui.view.version);await t.frames()
 fire=t.action_button("BasicAttack_fireball","node")
 t.check(fire!=null and not fire.disabled and fire.drag_payload.action_type=="fireball" and t.action_button("DeepBreath","node")!=null,"FIRE exploration power exposes draggable fireball beside breath")
 # A page with the hero (the prepare phase draws it): the fireball leaf parks the fireball and lights
 # the hero; a hero click enters the restraint picker; Escape returns to the parked fireball and a
 # second Escape to normal. A page without the hero (its receiver removed: no such page reaches the
 # action tree today) enters the picker straight from the leaf and one Escape returns to normal.
 # Neither opens the detail layer to pick a restraint and nothing is spent.
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var idle=ui.game.export_snapshot()
 await t.click_control(t.action_button("BasicAttack_fireball","node"))
 var parked=ui.keyboard_input.selection.get("type","")=="fireball" and t.hero_lit() and ui._body_overlay_mode()==""
 await t.click_control(t.hero_target());await t.frames()
 var entered=ui._body_overlay_mode()=="restraint" and ui.layout.get_node_or_null("BodyOverlay")==null
 await keys.tap(t,KEY_ESCAPE)
 var back=ui.keyboard_input.selection.get("type","")=="fireball" and t.hero_lit() and ui._body_overlay_mode()==""
 await keys.tap(t,KEY_ESCAPE)
 var normal=ui.keyboard_input.selection.is_empty() and not t.hero_lit()
 ui.actor_targets.erase("hero")
 await t.click_control(t.action_button("BasicAttack_fireball","node"))
 var direct=ui._body_overlay_mode()=="restraint" and ui.layout.get_node_or_null("BodyOverlay")==null
 # The entry rendered the page again, which put the hero receiver back.
 ui.actor_targets.erase("hero")
 await keys.tap(t,KEY_ESCAPE)
 var closed=ui._body_overlay_mode()=="" and ui.keyboard_input.selection.is_empty()
 t.check(parked and entered and back and normal and direct and closed and ui.game.export_snapshot()==idle,"FIRE exploration fireball: with the hero the tile parks and the hero enters the picker, Escape twice returns; without the hero the tile enters at once and one Escape returns; nothing spent: "+str([parked,entered,back,normal,direct,closed]))
 ui.render();await t.frames()
 ui.game.state.equipment.clear()
 var toy=ui.game._install_special("shaft_ring_low","special_2_a",1)
 ui.render();await t.frames()
 fire=t.action_button("BasicAttack_fireball","node")
 t.check(not toy.is_empty() and Queries.find(ui.view,"attack",{"type":"fireball","target":toy.id}).is_empty() and fire!=null and fire.disabled and (await t.hover_detail(fire)).contains("可用目标为0"),"FIRE exploration with only a toy keeps the release button disabled and offers no toy target")
 ui.restart(42);await t.frames()

# A fireball reaches restraints through the restraint picker only: a fireball drag over the "+"
# (held 0.5 s) and the portrait column opens no body layer and a blank-stage release cancels; the
# equipment detail's spell row enters the picker focused on its restraint, with no command; a drop
# on an enemy still attacks it once.
static func fireball_gap(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 ui.restart(42);ui.game.state.equipment.clear();ui.game.state.energy=8
 var target=ui.game.add_fixture("wrist",60,100)
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"flame_flourish")
 ui.render();await t.frames()
 var power=Queries.find(ui.view,"card",{"uid":card.uid,"free":false})
 ui.command_router.emit(String(power.payload.get("kind","")),power,ui.view.version);await t.frames()
 var fire=t.action_button("BasicAttack_fireball","node")
 var c=Queries.find(ui.view,"attack",{"type":"fireball","target":target.id})
 t.check(fire!=null and not fire.disabled and c.valid,"FIRE GAP fireball_gap: battle fixture offers fireball with a valid restraint row")
 if fire==null or fire.disabled or not c.valid: return
 var frozen=ui.game.export_snapshot()
 var point=fire.get_global_rect().get_center()
 await t.move_mouse(point);await t.mouse_button(point,MOUSE_BUTTON_LEFT,true);await t.move_mouse(point+Vector2(0,-40),true)
 var modes=[ui._body_overlay_mode()]
 await t.move_mouse(ui.layout.body.get_node("Canvas/BodyPlus").get_global_rect().get_center(),true)
 await t.create_timer(0.5).timeout;await t.frames()
 modes.append(ui._body_overlay_mode())
 await t.move_mouse(ui.layout.body.get_node("Canvas/EquipmentPortrait").get_global_rect().get_center(),true);await t.frames()
 modes.append(ui._body_overlay_mode())
 t.check(t.root.gui_is_dragging() and modes==["","",""] and ui.drop_targets.is_empty(),"FIRE GAP fireball_gap: a fireball drag opens no body layer and no restraint targets: "+str(modes))
 var spot=t.blank_stage_point()
 await t.move_mouse(spot,true);await t.mouse_button(spot,MOUSE_BUTTON_LEFT,false);await t.frames()
 t.check(ui.game.export_snapshot()==frozen,"FIRE GAP fireball_gap: a blank-stage fireball release cancels without paying")
 t.tap(ui.find_child("ActionMenuButton",true,false))
 await t.inspect_body("wrist")
 var spell=ui.find_child("EquipmentSpell_"+target.id,true,false)
 t.check(spell!=null and not spell.disabled,"FIRE GAP fireball_gap: the restraint's equipment detail offers the spell row")
 if spell!=null: await t.click_control(spell);await t.frames()
 var picker=ui.layout.get_node_or_null("RestraintPicker")
 t.check(picker!=null and ui._body_overlay_mode()=="restraint" and picker.focus_id==String(target.id) and ui.game.export_snapshot()==frozen,"FIRE GAP fireball_gap: the spell row enters the restraint picker focused on its restraint, with no command: "+str([picker!=null,ui._body_overlay_mode(),picker.focus_id if picker!=null else ""]))
 await keys.tap(t,KEY_ESCAPE);await keys.tap(t,KEY_ESCAPE)
 ui._close_body_overlay();ui.render();await t.frames()
 var enemy=ui.game.state.enemies[0];var hp=enemy.hp;var version=ui.view.version
 fire=t.action_button("BasicAttack_fireball","node")
 if fire==null or fire.disabled: t.check(false,"FIRE GAP fireball_gap: fireball stays available for the enemy drop");return
 point=fire.get_global_rect().get_center()
 await t.move_mouse(point);await t.mouse_button(point,MOUSE_BUTTON_LEFT,true);await t.move_mouse(point+Vector2(0,-40),true)
 point=ui.actor_targets[enemy.id].get_global_rect().get_center()
 await t.move_mouse(point,true);await t.mouse_button(point,MOUSE_BUTTON_LEFT,false);await t.frames()
 t.check(ui.view.version==version+1 and ui.game.state.enemies[0].hp<hp and ui._body_overlay_mode()=="","FIRE GAP fireball_gap: a fireball drop on an enemy attacks it once, with no body layer")
 ui.restart(42);await t.frames()

