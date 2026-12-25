extends RefCounted
const Queries=preload("res://ui/target_queries.gd")
const BattleMetrics=preload("res://ui/battle/battle_metrics.gd")

static func run(t) -> void:
 await action_menu(t)
 await posture_visibility(t)
 await quick_selection_refresh(t)
 await quick_release_magic(t)
 await quick_equipment_navigation(t)
 await exploration_fireball(t)
 await fireball_gap(t)
 await quick_release(t)
 await combo_label_fit(t)
 await resource_detail(t)
 await disabled_layout(t)
 await infusion(t)
 await justice_opening(t)
 await bound_kick(t)
 t.ui.restart(42);t.ui.game.state.round=2;t.ui.render();await t.frames()
 var ui=t.ui
 var kick=t.action_button("BasicAttack_kick","node")
 var choice=Queries.find(ui.view,"attack",{"type":"kick","form":0,"enemy":ui.selected_enemy})
 t.check(t.visible_text(kick).contains("正义飞踢") and choice.cost==2 and t.action_button("BasicAttackDetail_kick","node").text=="18 伤害","JUSTICE UI displays official name two-energy cost and eighteen damage")
 ui.game.state.pressure=40;ui.render();await t.frames()
 var rail=t.action_button("BasicActionRail","node")
 var slots=[t.action_button("BasicAttack_strike","node"),t.action_button("BasicAttack_kick","node"),t.action_button("BasicAttack_heavy","node"),t.action_button("BasicAttack_fireball","node"),t.action_button("DeepBreath","node")]
 t.check(range(1,slots.size()).all(func(i):return slots[i-1].get_global_rect().end.x<=slots[i].get_global_rect().position.x),"BASIC UI order is elbow, kick, close strike, fireball, breath")
 var panel: Rect2=ui.battle_regions.action_panel
 t.check(rail.get_global_rect().position.x==panel.position.x and rail.size.x==panel.size.x and is_equal_approx(rail.get_global_rect().end.y,panel.end.y) and panel.end.y<ui.battle_regions.hand_band.position.y,"BASIC UI action row spans the menu panel and clears the hand")
 t.check(slots.all(func(b):return rail.get_global_rect().encloses(b.get_global_rect()) and is_equal_approx(b.size.x,slots[0].size.x) and b.size.y>=56),"BASIC UI five equal action tiles stay inside the panel row at hit size")
 t.check(t.action_button("ActionRailToggle","node").get_global_rect().end.x<=slots[0].get_global_rect().position.x and rail.get_global_rect().encloses(t.action_button("ActionRailToggle","node").get_global_rect()),"BASIC UI page toggle is the first cell of the action row")
 for type in ["strike","heavy","kick","fireball"]:
  var c=Queries.find(ui.view,"attack",{"type":type,"form":0,"enemy":ui.selected_enemy})
  var label=t.action_button("BasicAttackDetail_"+type,"node")
  t.check(label.text==c.brief and not label.text.contains(ui.view.enemies[0].name),"BASIC UI compact damage uses the authoritative preview without target prose")
  check_alignment(t,t.action_button("BasicAttack_"+type,"node"))
 t.check(slots.back().has_node("BodyIcon_mouth") and slots.back().get_node("BasicAttackMeta").text.contains("下回合"),"BASIC UI breath retains its mouth icon and deferred energy")
 await t.move_mouse(Vector2(30,90));await t.move_mouse(slots[2].get_global_rect().get_center());await t.frames()
 t.check(is_instance_valid(ui.term_popup) and t.visible_text(ui.term_popup).contains("部位：双臂／双腿"),"BASIC UI hovering the combined attack explains both pictured limbs")
 await t.move_mouse(Vector2(30,90));await t.frames()
 await t.capture("ui-basic-action-rail.png")
 for locale in ["en_US","ja_JP"]:
  ui._set_language(locale);await t.frames()
  var spell=t.action_button("fireball")
  check_alignment(t,spell)
  var breath=t.action_button("DeepBreath","node")
  var meta=breath.get_node("BasicAttackMeta")
  var effect=breath.get_node("DeepBreathDetail")
  t.check(not effect.get_rect().intersects(meta.get_rect()),"BASIC UI translated breath effect and resources do not overlap at "+locale)
  t.check(breath.get_node("BasicAttackTitle").get_rect().end.y<=effect.position.y and effect.get_rect().end.y<=meta.position.y,"BASIC UI name, effect and resources stack in three rows at "+locale)
 ui._set_language("zh_CN");await t.frames()
 for type in ["strike","heavy","kick"]:
  ui.restart(42);await t.frames()
  var before=ui.game.export_snapshot()
  var button=t.action_button("BasicAttack_"+type,"node")
  var point=button.get_global_rect().get_center()
  await t.mouse_button(point,MOUSE_BUTTON_RIGHT,true)
  await t.mouse_button(point,MOUSE_BUTTON_RIGHT,false)
  t.check(ui.attack_forms[type]==1 and ui.game.export_snapshot()==before,"BASIC UI right click flips form without cost or randomness")
  button=t.action_button("BasicAttack_"+type,"node")
  t.check(button.drag_payload.form==1,"BASIC UI drag payload preserves selected form")
  var c=Queries.find(ui.view,"attack",{"type":type,"form":1,"enemy":ui.selected_enemy})
  t.check(ui.candidate_buttons.has(ui.display_key(c.payload)) and t.visible_text(button).contains(c.label),"BASIC UI flipped form uses its actual candidate")
  if type=="heavy":
   t.check(button.size.x<240 and t.visible_text(button).contains("6 × 3 伤害"),"BASIC UI multi-hit short strike fits its action slot")
   check_alignment(t,button)
   await t.capture("ui-basic-attack-forms.png")
  var old_energy=ui.game.state.energy
  t.check(await t.click("attack",{"type":type,"form":1,"enemy":ui.selected_enemy}) and ui.game.state.energy==old_energy-c.cost,"BASIC UI selected form submits once")
  if type=="kick":
   t.check(ui.game.state.enemies.all(func(enemy):return enemy.hp==enemy.max_hp-5),"BASIC UI sweep damages all enemies")
   t.check(await t.click("attack",{"type":type,"form":1,"enemy":ui.selected_enemy}),"BASIC UI sweep can immediately repeat")
 ui.restart(42);ui.game.state.energy=0;ui.render();await t.frames()
 var fire=t.action_button("BasicAttack_fireball","node")
 t.check(fire.disabled and fire.get_node("BasicActionEnergy/EnergyCost").text=="1","FIREBALL UI first use shows one energy in the left icon and blocks at zero")
 ui.game.state.energy=1;ui.render();await t.frames()
 var mana=ui.view.mana
 t.check(await t.click("attack",{"type":"fireball","enemy":ui.selected_enemy}) and ui.view.energy==0 and ui.view.mana==mana-10,"FIREBALL UI first click pays one energy and mana once")
 fire=t.action_button("BasicAttack_fireball","node")
 t.check(not fire.disabled and fire.get_node("BasicActionEnergy/EnergyCost").text=="0","FIREBALL UI later use switches left energy icon to zero")
 t.check(await t.click("attack",{"type":"fireball","enemy":ui.selected_enemy}) and ui.view.energy==0 and ui.view.mana==mana-20,"FIREBALL UI second click works at zero energy")
 var button=t.action_button("BasicAttack_heavy","node")
 var point=button.get_global_rect().get_center()
 await t.mouse_button(point,MOUSE_BUTTON_RIGHT,true);await t.mouse_button(point,MOUSE_BUTTON_RIGHT,false)
 t.check(ui.attack_forms.get("heavy",0)==1 and t.action_button("BasicAttack_heavy","node").disabled,"BASIC UI disabled attack can still change form")
 await third_kick(t)
 await continuous_kick(t)

static func posture_visibility(t) -> void:
 var ui=t.ui
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var touch=preload("res://tests/touch_ui_cases.gd")
 ui.restart(42);ui.game.state.energy=8;ui.render();await t.frames()
 var before=ui.game.export_snapshot()
 for form in [1,2,0]:
  var point=t.action_button("kick").get_global_rect().get_center()
  await t.mouse_button(point,MOUSE_BUTTON_RIGHT,true);await t.mouse_button(point,MOUSE_BUTTON_RIGHT,false)
  t.check(t.action_button("kick").drag_payload.form==form and ui.game.export_snapshot()==before,"POSTURE UI standing cycle skips seated-only combo without changing state")
 t.check(await t.click("posture",{"dest":"sit","wall":false}),"POSTURE UI enters sitting through the actual action")
 t.check(t.action_button("strike")==null and t.action_button("heavy")==null,"POSTURE UI sitting hides standing-only arm attacks")
 before=ui.game.export_snapshot()
 await keys.tap(t,KEY_X)
 for form in [2,3]:
  await keys.tap(t,KEY_R)
  t.check(t.action_button("kick").drag_payload.form==form and ui.game.export_snapshot()==before,"POSTURE UI keyboard seated cycle skips sweep and reaches combo")
 await keys.tap(t,KEY_ESCAPE)
 t.check(await t.click("posture",{"dest":"stand","wall":false}),"POSTURE UI stands while combo was selected")
 t.check(t.action_button("kick").drag_payload.form==0 and t.action_button("strike")!=null and t.action_button("heavy")!=null,"POSTURE UI standing restores arm attacks and replaces the stale seated form")
 t.check(await t.click("posture",{"dest":"sit","wall":false}) and await t.click("posture",{"dest":"lie","wall":false}),"POSTURE UI reaches lying through both real posture steps")
 t.check(t.action_button("kick")==null and t.action_button("strike")==null and t.action_button("heavy")==null and t.action_button("fireball")!=null,"POSTURE UI lying hides physical forms while retaining fireball")
 await keys.tap(t,KEY_X)
 t.check(ui.keyboard_input.selection.is_empty(),"POSTURE UI keyboard cannot select a hidden action")
 t.check(await t.click("posture",{"dest":"sit","wall":false}),"POSTURE UI sitting up restores leg actions")
 before=ui.game.export_snapshot()
 for form in [2,3]:
  var point=t.action_button("kick").get_global_rect().get_center()
  await touch.hold(t,point);await touch.finger(t,point,false)
  t.check(t.action_button("kick").drag_payload.form==form and ui.game.export_snapshot()==before,"POSTURE UI touch hold uses the same seated form cycle without attacking")
 ui.restart(42);await t.frames()

static func third_kick(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames()
 for form in [1,2]:
  var point=t.action_button("BasicAttack_kick","node").get_global_rect().get_center()
  await t.mouse_button(point,MOUSE_BUTTON_RIGHT,true);await t.mouse_button(point,MOUSE_BUTTON_RIGHT,false)
  t.check(ui.attack_forms.kick==form,"KICK UI cycles through all three formal alternatives")
 var button=t.action_button("BasicAttack_kick","node")
 t.check(button.drag_payload.form==2 and t.visible_text(button).contains("站着踢") and t.action_button("BasicAttackDetail_kick","node").text=="8 伤害","KICK UI third form carries standing name, damage and drag identity")
 t.check(await t.click("attack",{"type":"kick","form":2,"enemy":ui.selected_enemy}) and ui.view.energy==2,"KICK UI standing ordinary kick pays one energy")
 t.check(await t.click("posture",{"dest":"sit","wall":false}),"KICK UI changes to actual sitting posture")
 button=t.action_button("BasicAttack_kick","node")
 t.check(ui.attack_forms.kick==2 and t.visible_text(button).contains("坐着踢") and t.action_button("BasicAttackDetail_kick","node").text=="6 伤害","KICK UI current third form automatically updates after posture change")
 t.check(await t.click("attack",{"type":"kick","form":2,"enemy":ui.selected_enemy}),"KICK UI ordinary sitting kick remains reusable after standing kick")
 ui.game.add_fixture("ankle",4);ui.game.add_fixture("foot",4);ui.render();await t.frames()
 var preview=Queries.find(ui.view,"attack",{"type":"kick","form":2,"enemy":ui.selected_enemy})
 t.check(preview.valid and is_equal_approx(preview.payload.damage,3.6) and t.action_button("BasicAttackDetail_kick","node").text=="3.6 伤害","KICK UI level-three sitting preview reads shared damage")
 for slot in ["thigh","calf","toes"]: ui.game.add_fixture(slot,4)
 ui.render();await t.frames()
 t.check(t.action_button("BasicAttack_kick","node").disabled and t.visible_text(t.action_button("BasicAttack_kick","node")).contains("4级"),"KICK UI full leg restraint shows specific disabled reason")
 var before=ui.game.export_snapshot()
 for form in [3,0,2]:
  var point=t.action_button("BasicAttack_kick","node").get_global_rect().get_center()
  await t.mouse_button(point,MOUSE_BUTTON_RIGHT,true);await t.mouse_button(point,MOUSE_BUTTON_RIGHT,false)
  t.check(ui.attack_forms.kick==form and ui.game.export_snapshot()==before,"KICK UI disabled forms still cycle without spending resources or resetting cooldown")

static func continuous_kick(t) -> void:
 var ui=t.ui
 ui.restart(42);ui.game.state.posture="sit";ui.game.state.energy=3
 ui.game.state.enemies[0].hp=100;ui.game.state.enemies[0].max_hp=100
 ui.render();await t.frames()
 var before=ui.game.export_snapshot()
 for form in [2,3]:
  var point=t.action_button("kick").get_global_rect().get_center()
  await t.mouse_button(point,MOUSE_BUTTON_RIGHT,true);await t.mouse_button(point,MOUSE_BUTTON_RIGHT,false)
  t.check(ui.attack_forms.kick==form and ui.game.state==before,"CONTINUOUS KICK UI cycling reaches seated combo without changing state")
 var button=t.action_button("kick")
 t.check(t.visible_text(button).contains("连续踢！") and button.get_node("BasicActionEnergy/EnergyCost").text=="3" and t.action_button("BasicAttackDetail_kick","node").text=="3 × 4 伤害" and t.visible_text(button).contains("击后躺下"),"CONTINUOUS KICK UI shows real X cost hit count and fall warning")
 check_alignment(t,button)
 await t.drag_control_to(button,ui.selected_enemy)
 t.check(ui.view.energy==0 and ui.view.posture=="lie" and ui.game.state.enemies[0].hp==88,"CONTINUOUS KICK UI native drag pays and resolves the full combo then falls")
 ui.game.state.posture="sit";ui.render();await t.frames()
 t.check(t.action_button("kick").disabled and t.visible_text(t.action_button("kick")).contains("至少需要1"),"CONTINUOUS KICK UI zero energy displays the formal rejection")

static func justice_opening(t) -> void:
 var ui=t.ui
 ui.restart(42);ui.game.state.energy=6
 ui.game.state.enemies[0].hp=100;ui.game.state.enemies[0].max_hp=100
 ui.render();await t.frames()
 var button=t.action_button("BasicAttack_kick","node")
 t.check(not button.disabled and ui.game.state.round==1 and not t.visible_text(button).contains("打断"),"JUSTICE UI first-round action is available without innate interrupt")
 t.check(await t.click("attack",{"type":"kick","form":0,"enemy":ui.selected_enemy}) and ui.game.state.kick_last==-10,"JUSTICE UI actual click does not start cooldown")
 t.check(await t.click("attack",{"type":"kick","form":0,"enemy":ui.selected_enemy}) and ui.view.energy==2,"JUSTICE UI can immediately repeat")
 ui.game.add_fixture("thigh",4);ui.render();await t.frames()
 t.check(t.action_button("BasicAttack_kick","node").disabled and t.visible_text(t.action_button("BasicAttack_kick","node")).contains("双腿活动自由"),"JUSTICE UI leg restriction explains the real reason")
static func bound_kick(t) -> void:
 var ui=t.ui
 ui.restart(42);ui.game.state.posture="sit";ui.game.add_fixture("ankle",4);ui.render();await t.frames()
 var c=Queries.find(ui.view,"attack",{"type":"kick","form":0,"enemy":ui.selected_enemy})
 t.check(c.valid and c.payload.fall and ui.game.candidate_detail(c).contains("3回合冷却") and c.risk.contains("躺下") and t.action_button("BasicAttackDetail_kick","node").text.contains("4 伤害"),"BOUND KICK UI shows reduced seated damage shared cooldown and fall cost")
 ui.game.state.strength=2;ui.game.state.charge=1;ui.render();await t.frames()
 var hp=ui.game._enemy(ui.selected_enemy).hp
 t.check(t.action_button("BasicAttackDetail_kick","node").text.contains("8 伤害"),"BOUND KICK UI includes strength and charge before body damage reduction")
 t.check(await t.click("attack",{"type":"kick","form":0,"enemy":ui.selected_enemy}) and ui.view.posture=="lie" and ui.game._enemy(ui.selected_enemy).hp==hp-8 and ui.game.state.charge==0,"BOUND KICK UI actual seated kick matches preview and consumes charge once")
 t.check(await t.click("posture",{"dest":"sit","wall":false}),"BOUND KICK UI recovers through actual posture action")
 c=Queries.find(ui.view,"attack",{"type":"kick","form":0,"enemy":ui.selected_enemy})
 t.check(not c.valid and c.reason.contains("冷却") and t.action_button("BasicAttack_kick","node").disabled and ui.view.statuses.any(func(s):return s.id=="kick_cooldown" and s.detail.contains("共用冷却")),"BOUND KICK UI displays cooldown in both actual action and status after sitting up")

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
 t.check("infusion_free" in ui.game.state.card_buffs and ui.view.energy==5 and ui.view.mana==80 and t.visible_text(t.action_button("BasicAttack_strike","node")).contains("打断"),"INFUSION UI actual card use adds interruption to the matching action preview")
 t.check(await t.click("attack",{"type":"strike","form":0,"enemy":ui.selected_enemy}) and "infusion_free" not in ui.game.state.card_buffs and ui.game.state.enemies[0].intent.delayed,"INFUSION UI actual attack consumes the buff and delays intent")

# Battle actions fold into one menu: collapsed by default (entry visible, no action tiles), a
# real click expands every available and unavailable tile with an icon and an energy corner at
# hit size, a tile click submits once and keeps the menu open, an unavailable tile explains
# itself on hover without submitting, and Esc / the entry / a card drag fold it with no
# gameplay change.
static func action_menu(t) -> void:
 var ui=t.ui;var pointer=preload("res://tests/target_sidebar_ui_cases.gd")
 ui.restart(42);ui.game.state.equipment.clear();ui.game.state.energy=6;ui.game.state.pressure=0;ui.render();await t.frames()
 var hit=56.0
 var entry=ui.find_child("ActionMenuButton",true,false)
 t.check(entry!=null and entry.is_visible_in_tree() and entry.size.x>=hit and entry.size.y>=hit and not ui.action_menu_open,"ACTION MENU battle page shows only the entry button at hit size by default")
 t.check(ui.find_child("BasicActionRail",true,false)==null and ui.find_child("DeepBreath",true,false)==null and ui.find_children("BasicAttack_*","",true,false).is_empty() and ui.find_children("Posture_*","",true,false).is_empty(),"ACTION MENU collapsed page has no rail and no resident action tiles")
 var frozen=ui.game.export_snapshot()
 var rail=t.action_button("BasicActionRail","node")
 t.check(rail!=null and rail.is_visible_in_tree() and ui.game.export_snapshot()==frozen,"ACTION MENU real entry click expands the panel without a gameplay change")
 var tiles=[]
 for type in ["strike","kick","heavy","fireball"]: tiles.append(t.action_button("BasicAttack_"+type,"node"))
 tiles.append(t.action_button("DeepBreath","node"))
 t.check(tiles.all(func(b):return b!=null and b.is_visible_in_tree() and b.has_node("ActionIcon") and b.has_node("BasicActionEnergy") and b.size.x>=hit and b.size.y>=hit),"ACTION MENU every action tile has an icon, an energy corner and a hit-size target")
 var sit=t.action_button("","posture","sit")
 t.check(sit!=null and sit.is_visible_in_tree() and sit.has_node("ActionIcon") and sit.size.y>=hit and not rail.get_global_rect().intersects(sit.get_global_rect()),"ACTION MENU posture tile sits on its own row with an icon")
 var icons=preload("res://ui/battle/action_icons.gd")
 t.check(icons.kind_for("kick",false)=="kick" and icons.kind_for("kick",true)=="witch" and icons.kind_for("unknown_action",false)=="ring" and tiles[0].get_node("ActionIcon").kind=="strike","ACTION MENU icon kinds follow the action type, witch actions and an unknown fallback")
 var strike_icon=tiles[0].get_node("ActionIcon");var breath_icon=tiles[4].get_node("ActionIcon");var lie_icon=icons.new();lie_icon.kind="lie"
 t.check(icons.TEXTURES.keys().all(func(k):return icons.load_texture(icons.TEXTURES[k])!=null) and strike_icon.texture!=null and sit.get_node("ActionIcon").texture!=null and lie_icon.texture==null and not icons.TEXTURES.has("ring") and icons.load_texture("res://assets/ui/icons/missing.png")==null and icons.load_texture("")==null,"ACTION MENU icons draw the table texture and fall back to the placeholder drawing for kinds without one or a missing file")
 t.check(breath_icon.dimmed and breath_icon.texture!=null and breath_icon.tint().a<1.0 and breath_icon.tint().r<1.0 and not strike_icon.dimmed and strike_icon.tint()==Color.WHITE,"ACTION MENU dimmed icon textures are greyed and faded, active ones stay full colour")
 lie_icon.free()
 # Entry button: icon plus the unchanged label, drawn from the same table; a missing image falls back.
 var entry_icon=entry.get_node_or_null("ActionIcon")
 t.check(entry_icon!=null and entry_icon.kind=="menu" and entry_icon.texture!=null and icons.TEXTURES.get("menu","")=="res://assets/ui/icons/icon-actions-menu.png" and entry.text=="行动" and entry.size.x>=hit and entry.size.y>=hit and entry.get_global_rect().encloses(entry_icon.get_global_rect()) and entry_icon.mouse_filter==Control.MOUSE_FILTER_IGNORE,"ACTION MENU entry shows the menu icon beside the action label at hit size and the icon never takes the click")
 var bare_menu=icons.new();bare_menu.kind="menu_missing"
 t.check(bare_menu.texture==null and icons.load_texture(String(icons.TEXTURES.get("menu_missing","")))==null,"ACTION MENU an entry kind without an image keeps the placeholder drawing")
 bare_menu.free()
 var breath=t.action_button("DeepBreath","node")
 t.check(breath.disabled and breath.has_node("ActionLocked"),"ACTION MENU unavailable breath stays visible, dimmed and locked")
 await t.move_mouse(breath.get_global_rect().get_center());await t.frames()
 var calm=Queries.find(ui.view,"pressure",{"kind":"calm"})
 t.check(is_instance_valid(ui.term_popup) and t.visible_text(ui.term_popup).contains(calm.reason),"ACTION MENU hovering the unavailable breath shows its formal reason")
 await pointer.press(t,breath)
 t.check(ui.game.export_snapshot()==frozen and ui.action_menu_open,"ACTION MENU clicking the unavailable breath submits nothing")
 await t.move_mouse(Vector2(30,90))
 var hp=ui.game.state.enemies[0].hp;var energy=ui.view.energy
 var strike=Queries.find(ui.view,"attack",{"type":"strike","form":0,"enemy":ui.selected_enemy})
 await pointer.press(t,t.action_button("BasicAttack_strike","node"))
 t.check(ui.view.energy==energy-strike.cost and ui.game.state.enemies[0].hp<hp and ui.action_menu_open and t.action_button("BasicActionRail","node")!=null,"ACTION MENU elbow tile submits once on the selected enemy and the menu stays open")
 frozen=ui.game.export_snapshot()
 await preload("res://tests/keyboard_ui_cases.gd").tap(t,KEY_ESCAPE)
 t.check(not ui.action_menu_open and ui.find_child("BasicActionRail",true,false)==null and not ui.show_menu and ui.game.export_snapshot()==frozen,"ACTION MENU Esc folds the menu before any drawer and keeps the snapshot")
 t.action_button("BasicActionRail","node")
 await pointer.press(t,ui.find_child("ActionMenuButton",true,false))
 t.check(not ui.action_menu_open and ui.find_child("BasicActionRail",true,false)==null and ui.game.export_snapshot()==frozen,"ACTION MENU clicking the entry again folds the menu")
 t.action_button("BasicActionRail","node")
 var uid=ui.view.hand[0].uid;var start=t.card_point(uid)
 await t.lift(start);await t.frames()
 t.check(t.root.gui_is_dragging() and not ui.action_menu_open and ui.find_child("BasicActionRail",true,false)==null,"ACTION MENU starting a card drag folds the menu")
 await t.move_mouse(Vector2(800,40),true);await t.mouse_button(Vector2(800,40),MOUSE_BUTTON_LEFT,false);await t.frames()
 t.check(ui.game.export_snapshot()==frozen,"ACTION MENU folding by drag leaves the snapshot unchanged")
 # Esc order: a quick-release tile opens the body overlay while the menu stays expanded; the first
 # Esc closes the overlay only, the second folds the menu.
 ui.restart(42);ui.game.add_fixture("wrist",7);ui.render();await t.frames()
 await pointer.press(t,t.action_button("ActionRailToggle","node"))
 await pointer.press(t,t.action_button("QuickRelease_region_upper","node"))
 frozen=ui.game.export_snapshot()
 t.check(ui.show_body and ui.action_menu_open,"ACTION MENU quick-release tile opens the overlay with the menu still expanded")
 await preload("res://tests/keyboard_ui_cases.gd").tap(t,KEY_ESCAPE)
 t.check(not ui.show_body and ui.action_menu_open and ui.game.export_snapshot()==frozen,"ACTION MENU first Esc closes the overlay before the menu")
 await preload("res://tests/keyboard_ui_cases.gd").tap(t,KEY_ESCAPE)
 t.check(not ui.action_menu_open and not ui.show_body and not ui.show_menu and ui.game.export_snapshot()==frozen,"ACTION MENU second Esc folds the menu without opening the menu drawer")
 # Layer order with both open: the overlay ends at the expanded panel's top edge on every
 # supported canvas (1920x1080 and 1280x720 give 1600x900, 2400x1080 gives 2000x900) and
 # density; the panel draws above the overlay; a raised hand card draws above the panel.
 var readings=[]
 for canvas in [Vector2(1600,900),Vector2(2000,900)]:
  for dpi in [92.0,405.0]:
   var table=BattleMetrics.regions(canvas,BattleMetrics.tokens(BattleMetrics.dp_per_logical(1080,dpi)))
   var beside: Rect2=table.get("overlay_beside_actions",table.overlay)
   if beside.intersects(table.action_panel) or beside.size.y<=0.0: readings.append([canvas,dpi,beside,table.action_panel])
 t.check(readings.is_empty(),"ACTION MENU overlay beside the expanded panel never intersects it: "+str(readings))
 await pointer.press(t,ui.find_child("ActionMenuButton",true,false))
 if not ui.quick_release_open: await pointer.press(t,t.action_button("ActionRailToggle","node"))
 await pointer.press(t,t.action_button("QuickRelease_region_upper","node"))
 var overlay=ui.find_child("BodyOverlay",true,false)
 var actions=ui.find_child("AttackActions",true,false)
 var postures=ui.find_child("PostureChoices",true,false)
 t.check(ui.show_body and ui.action_menu_open and overlay!=null and actions!=null and postures!=null and not overlay.get_rect().intersects(ui.battle_regions.action_panel) and actions.z_index>overlay.z_index and postures.z_index>overlay.z_index,"ACTION MENU expanded panel sits below the overlay edge and above its layer: "+(str([overlay.get_rect(),overlay.z_index,ui.battle_regions.action_panel]) if overlay!=null else "no overlay"))
 if overlay==null or actions==null or postures==null:
  ui.restart(42);await t.frames();return
 var raised=ui.card_buttons[String(ui.view.hand[0].uid)]
 await t.move_mouse(t.card_point(String(ui.view.hand[0].uid)));await t.frames()
 t.check(raised._zoomed and raised.z_index>actions.z_index,"ACTION MENU a raised hand card draws above the panel and the overlay: z="+str(raised.z_index))
 var tile: Button=null
 for button in postures.get_children():
  if button is Button and not button.disabled: tile=button
 t.check(tile!=null,"ACTION MENU fixture offers an enabled posture tile beside the overlay")
 if tile!=null:
  var stance=String(ui.view.posture)
  var edge=tile.get_global_rect().position+Vector2(tile.size.x/2.0,4.0)
  await t.move_mouse(edge);await t.mouse_button(edge,MOUSE_BUTTON_LEFT,true);await t.mouse_button(edge,MOUSE_BUTTON_LEFT,false);await t.frames()
  t.check(String(ui.view.posture)!=stance,"ACTION MENU a real click on the posture tile's top edge changes posture while the overlay is open")
 ui.restart(42);await t.frames()

# The resource row (mana, uses, cast chance) may be wider than an icon tile; the row stays
# clipped inside the tile and the action detail (hover; touch long-press emits the same
# mouse_entered) shows the whole line untrimmed, in both shipped locales.
static func resource_detail(t) -> void:
 var ui=t.ui
 ui.restart(42);ui.game.state.round=2;ui.game.state.pressure=40;ui.render();await t.frames()
 for locale in ["en_US","zh_CN"]:
  ui._set_language(locale);await t.frames()
  for id in ["BasicAttack_fireball","DeepBreath"]:
   var tile=t.action_button(id,"node")
   var meta=tile.get_node("BasicAttackMeta")
   var full=String(meta.text)
   var width=meta.get_theme_font("font").get_string_size(full,HORIZONTAL_ALIGNMENT_LEFT,-1,meta.get_theme_font_size("font_size")).x
   t.check(tile.get_global_rect().encloses(meta.get_global_rect()) and (width<=meta.size.x+1 or (meta.clip_text and meta.text_overrun_behavior!=TextServer.OVERRUN_NO_TRIMMING)),"BASIC UI visible resource row stays inside the tile at "+locale+": "+id)
   await t.move_mouse(Vector2(30,90));await t.move_mouse(tile.get_global_rect().get_center());await t.frames()
   var whole=false
   if is_instance_valid(ui.term_popup):
    for label in ui.term_popup.find_children("*","Label",true,false):
     # A clipped, ellipsis-trimmed or line-capped detail label would hide part of the line.
     if label.is_visible_in_tree() and String(label.text).contains(full) and not label.clip_text and label.text_overrun_behavior==TextServer.OVERRUN_NO_TRIMMING and label.get_visible_line_count()>=label.get_line_count(): whole=true
   t.check(full!="" and whole,"BASIC UI action detail shows the full resource text untrimmed at "+locale+": "+full)
  await t.move_mouse(Vector2(30,90));await t.frames()
 ui._set_language("zh_CN");await t.frames()

static func check_alignment(t, button: Button) -> void:
 var title=button.get_node("BasicAttackTitle")
 var detail=button.get_node("BasicAttackDetail_"+button.drag_payload.action_type)
 var meta=button.get_node("BasicAttackMeta")
 var energy=button.get_node("BasicActionEnergy")
 var candidate=Queries.find(t.ui.view,"attack",{"type":button.drag_payload.action_type,"form":button.drag_payload.form,"enemy":t.ui.selected_enemy})
 t.check(energy.get_node("EnergyCost").get_global_rect().get_center().distance_to(energy.get_global_rect().get_center())<0.5,"BASIC UI available energy numeral is centered")
 var type=button.drag_payload.action_type
 var expected={"strike":["arms"],"heavy":["arms","legs"],"kick":["legs"],"fireball":["mouth"]}[type]
 var icons=button.find_children("BodyIcon_*","TextureRect",false,false)
 t.check(icons.size()==expected.size() and expected.all(func(part):return button.has_node("BodyIcon_"+part) and button.get_node("BodyIcon_"+part).texture.resource_path=="res://assets/ui/action-"+part+".svg"),"BASIC UI physical and mouth actions show their exact limb pictograms")
 t.check(energy.get_node("EnergyCost").text==str(candidate.cost) and energy.texture!=null and not meta.text.contains(candidate.body_part) and not meta.text.contains("能量"),"BASIC UI cost appears once and the metadata does not repeat the pictured limb")
 t.check(title.position.x>=energy.position.x+energy.size.x and icons.all(func(icon):return title.get_rect().end.x<=icon.position.x and button.get_global_rect().encloses(icon.get_global_rect()) and icon.mouse_filter==Control.MOUSE_FILTER_IGNORE),"BASIC UI title fits between the cost and input-transparent body icons")
 t.check(not title.get_rect().intersects(detail.get_rect()) and not detail.get_rect().intersects(meta.get_rect()) and title.get_theme_font_size("font_size")>=11 and detail.get_theme_font_size("font_size")>=11,"BASIC UI name, effect and metadata fit without overlap in either arrangement")
 for label in [title,detail]:
  t.check(label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x<=label.size.x+1 and button.get_global_rect().encloses(label.get_global_rect()),"BASIC UI full action text fits inside the tile: "+label.text)
 var hint=button.get_node_or_null("KeyboardHint")
 t.check(hint!=null and hint.get_theme_font_size("font_size")==11 and not meta.get_global_rect().intersects(hint.get_global_rect()),"BASIC UI original shortcut style keeps a separate clear area")

static func disabled_layout(t) -> void:
 var ui=t.ui
 ui.restart(42);ui.game.state.energy=0;ui.render();await t.frames()
 for type in ["strike","heavy","kick","fireball"]:
  var button=t.action_button("BasicAttack_"+type,"node")
  var badge=button.get_node("BasicActionEnergy")
  var cost=badge.get_node("EnergyCost")
  var reason=button.get_node("BasicAttackDetail_"+type)
  var meta=button.get_node("BasicAttackMeta")
  t.check(cost.get_global_rect().get_center().distance_to(badge.get_global_rect().get_center())<0.5 and badge.get_global_rect().encloses(cost.get_global_rect()),"BASIC UI energy numeral stays centered inside the medallion after layout")
  t.check(button.disabled and not reason.text.is_empty() and reason.get_theme_color("font_color")==ui.RED and reason.get_theme_font_size("font_size")==11,"BASIC UI unavailable action has a small red reason")
  t.check(button.get_global_rect().encloses(reason.get_global_rect()) and reason.position.y>=meta.position.y+meta.size.y and reason.autowrap_mode==TextServer.AUTOWRAP_OFF,"BASIC UI reason fits below body metadata without wrapping outside the clipped button: %s button=%s meta=%s reason=%s" % [type,button.get_global_rect(),meta.get_global_rect(),reason.get_global_rect()])
 ui.restart(42);ui.game.add_fixture("thigh",4);ui.render();await t.frames()
 var kick=t.action_button("BasicAttack_kick","node")
 t.check(kick.disabled and kick.get_node("BasicAttackDetail_kick").text=="需要双腿活动自由","BASIC UI bound legs use the concise official restriction rather than a generic unavailable label")

static func combo_label_fit(t) -> void:
 var ui=t.ui
 ui.restart(42);ui.game.state.equipment.clear();ui.game.state.energy=5
 for installed in [false,true]:
  if installed:
   ui.game._gain_tool("shard")
   ui.game.state.items.back().mount="hand_wall"
  ui.attack_forms.strike=1;ui.attack_forms.heavy=1
  var before=ui.game.export_snapshot()
  ui.render();await t.frames()
  for type in ["strike","heavy"]:
   var button=t.action_button("BasicAttack_"+type,"node")
   var title=button.get_node("BasicAttackTitle")
   var damage=button.get_node("BasicAttackDetail_"+type)
   t.check(title.text==("肘击 · 连击" if type=="strike" else "近身短打 · 连击"),"COMBO UI keeps the complete technique name")
   for label in [title,damage]:
    var width=label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x
    t.check(width<=label.size.x and button.get_global_rect().encloses(label.get_global_rect()),"COMBO UI full text fits without ellipsis, including installed-tool rail")
   t.check(not title.get_global_rect().intersects(damage.get_global_rect()),"COMBO UI complete name and damage never overlap")
  t.check(ui.game.export_snapshot()==before,"COMBO UI fitting text leaves resources and combat unchanged")
 ui.restart(42);await t.frames()


static func quick_selection_refresh(t) -> void:
 var ui=t.ui;var quick=preload("res://ui/quick_release_bar.gd")
 ui.restart(42);ui.game.state.equipment.clear();ui.game.state.energy=8
 var palm=ui.game.add_fixture("palm",60,100)
 var fingers=ui.game.add_fixture("fingers",30,100)
 ui.render();await t.frames()
 quick.toggle(ui);await t.frames()
 var button=t.action_button("QuickRelease_region_upper","node")
 var frozen=ui.game.export_snapshot();var original_view=ui.view.duplicate(true)
 t.check(button.get_meta("target_id")==fingers.id,"QUICK REFRESH initial selection uses current facts")
 # These UI inputs change in the same View, without a transaction or a full render.
 ui.quick_release_parts.region_upper="hands";ui.quick_release_targets.region_upper=palm.id
 quick.refresh(ui)
 t.check(button.get_meta("target_id")==palm.id and is_equal_approx(button.get_node("DurabilityBar").value,0.6),"QUICK REFRESH same-version explicit target immediately updates title and durability")
 var uid=ui.view.hand.filter(func(card):return card.type=="strain")[0].uid
 var data={"card_uid":uid,"free":false,"version":ui.view.version}
 var c=quick.candidate(ui,"region_upper",data)
 quick.refresh(ui,data)
 t.check(c.valid and c.payload.target==palm.id and button.get_meta("target_selectable") and Queries.fact_by_key(ui.view,Queries.fact_key(c))==c,"QUICK REFRESH highlight and selected target use the original candidate")
 ui.card_faces[uid]=true;var free=data.duplicate();free.free=true
 quick.refresh(ui,free)
 t.check(not button.get_meta("target_selectable") and button.get_meta("target_id")==palm.id and quick.candidate(ui,"region_upper",free).is_empty(),"QUICK REFRESH same-version face change cannot reuse the bound-face action or change target")
 ui.card_faces[uid]=false;quick.refresh(ui,data)
 t.check(button.get_meta("target_selectable") and quick.candidate(ui,"region_upper",data)==c,"QUICK REFRESH flipping back restores the original candidate")
 var stale=data.duplicate();stale.version-=1;quick.refresh(ui,stale)
 t.check(not button.get_meta("target_selectable") and button.get_node("Reason").text=="行动已失效，请重新选择。","QUICK REFRESH stale payload replaces the previous usable highlight with its specific reason")
 ui.quick_release_targets.region_upper="missing-target";quick.refresh(ui)
 t.check(button.get_meta("target_id")==fingers.id,"QUICK REFRESH missing target falls back within the selected small part")
 ui.quick_release_parts.region_upper="upper_arm";quick.refresh(ui)
 t.check(button.get_meta("body_id")=="upper_arm" and button.get_meta("target_id")=="" and not button.get_node("DurabilityBar").visible,"QUICK REFRESH selected empty part stays empty instead of silently choosing another part")
 ui.quick_release_parts.region_upper="missing-part";quick.refresh(ui)
 t.check(button.get_meta("body_id")=="hands" and button.get_meta("target_id")==fingers.id,"QUICK REFRESH missing part falls back to the current region order")
 t.check(ui.game.export_snapshot()==frozen and ui.view==original_view and t.action_button("QuickRelease_region_upper","node")==button,"QUICK REFRESH all selection changes preserve state random cursor View and tile node")
 ui.restart(42);await t.frames()

static func quick_release(t) -> void:
 var ui=t.ui
 var pointer=preload("res://tests/target_sidebar_ui_cases.gd")
 var quick=preload("res://ui/quick_release_bar.gd")
 ui.restart(42);ui.game.state.equipment.clear();ui.game.state.items.clear()
 var wrist=ui.game.add_fixture("wrist",60,100)
 var ankle=ui.game.add_fixture("ankle",60,100)
 ui.game.state.energy=6;ui.render();await t.frames()
 var frozen=ui.game.export_snapshot()
 var hero=ui.layout.hero.get_instance_id();var cards=ui.card_buttons.values()[0].get_instance_id()
 await pointer.press(t,t.action_button("ActionRailToggle","node"))
 t.check(ui.quick_release_open and t.action_button("DeepBreath","node")==null and ui.game.export_snapshot()==frozen,"QUICK switch replaces actions without a gameplay change")
 t.check(ui.layout.hero.get_instance_id()==hero and ui.card_buttons.values()[0].get_instance_id()==cards,"QUICK page switch preserves portrait and hand nodes")
 var prior=0.0
 for id in quick.ORDER:
  var b=t.action_button("QuickRelease_"+id,"node")
  t.check(b!=null and b.position.x>prior and b.size.y>=56 and t.action_button("BasicActionRail","node").get_global_rect().encloses(b.get_global_rect()),"QUICK four ordered body targets fit the menu action row")
  prior=b.position.x
 var upper=t.action_button("QuickRelease_region_upper","node")
 t.check(upper.get_meta("body_id")=="wrist" and upper.get_meta("target_id")==wrist.id and t.visible_text(upper).contains("60/100"),"QUICK default shows occupied playable part and true durability")
 var point=upper.get_global_rect().get_center()
 await t.mouse_button(point,MOUSE_BUTTON_RIGHT,true);await t.mouse_button(point,MOUSE_BUTTON_RIGHT,false)
 upper=t.action_button("QuickRelease_region_upper","node")
 t.check(upper.get_meta("body_id")!="wrist" and ui.game.export_snapshot()==frozen,"QUICK right click cycles small parts without cost")
 for i in range(8):
  if upper.get_meta("body_id")=="wrist":break
  await t.mouse_button(point,MOUSE_BUTTON_RIGHT,true);await t.mouse_button(point,MOUSE_BUTTON_RIGHT,false)
  upper=t.action_button("QuickRelease_region_upper","node")
 if ui.show_body:
  await pointer.press(t,upper)
  upper=t.action_button("QuickRelease_region_upper","node")
 await pointer.press(t,upper)
 t.check(ui.quick_release_region=="region_upper" and ui.game.export_snapshot()==frozen and ui.show_body and ui.quick_release_inspected==wrist.id,"QUICK clicking region selects current equipment and opens its details without acting")
 var inspected=ui.find_child("EquipmentCard_"+wrist.id,true,false)
 t.check(inspected!=null and inspected.find_child("EquipmentActions",true,false).visible,"QUICK clicking region expands matching third-level equipment actions")
 await pointer.press(t,t.action_button("QuickRelease_region_upper","node"))
 t.check(not ui.show_body and ui.quick_release_region=="region_upper","QUICK closing details retains the target for the following direct card click")
 var uid=ui.view.hand.filter(func(card):return card.type=="strain")[0].uid
 if ui.card_faces.get(uid,false):await t.flip(uid)
 var data={"card_uid":uid,"free":false,"version":ui.view.version}
 var c=quick.candidate(ui,"region_upper",data)
 t.check(c.valid and c.payload.target==wrist.id,"QUICK selected part resolves its original card candidate")
 var old=ui.game._equipment(wrist.id).durability;var energy=ui.view.energy
 var click=t.card_point(uid)
 await t.move_mouse(click);await t.mouse_button(click,MOUSE_BUTTON_LEFT,true);await t.mouse_button(click,MOUSE_BUTTON_LEFT,false)
 await t.settle_picker(wrist.id)
 t.check(not ui.view.hand.any(func(card):return card.uid==uid) and ui.view.energy==energy-c.cost and is_equal_approx(ui.game._equipment(wrist.id).durability,old-c.payload.preview.damage),"QUICK part then card native clicks submit exactly once with formal damage and fee")
 t.check(ui.game._equipment(ankle.id).durability==60,"QUICK card click leaves other region unchanged")
 uid=ui.view.hand.filter(func(card):return card.type=="slip")[0].uid
 if ui.card_faces.get(uid,false):await t.flip(uid)
 data={"card_uid":uid,"free":false,"version":ui.view.version}
 var lower=t.action_button("QuickRelease_region_lower","node")
 c=quick.candidate(ui,"region_lower",data);old=ui.game._equipment(ankle.id).durability;energy=ui.view.energy
 t.check(c.valid and c.payload.target==ankle.id,"QUICK slip has an original lower-body candidate")
 ui.game.state.energy=0;ui.render();await t.frames()
 lower=t.action_button("QuickRelease_region_lower","node")
 var blocked={"card_uid":uid,"free":false,"version":ui.view.version}
 var reason=quick.candidate(ui,"region_lower",blocked).reason
 frozen=ui.game.export_snapshot()
 t.check(not lower._can_drop_data(Vector2.ZERO,blocked) and t.visible_text(lower).contains(reason) and t.visible_text(lower).contains("60/100"),"QUICK insufficient energy shows formal reason while preserving durability")
 lower._drop_data(Vector2.ZERO,blocked)
 t.check(ui.game.export_snapshot()==frozen,"QUICK invalid drop cannot spend resources or apply damage")
 blocked.free=true
 t.check(not lower._can_drop_data(Vector2.ZERO,blocked),"QUICK free-effect face is never silently flipped to escape")
 ui.game.state.energy=energy;ui.render();await t.frames()
 lower=t.action_button("QuickRelease_region_lower","node")
 frozen=ui.game.export_snapshot()
 var stale=data.duplicate();stale.version-=1
 t.check(not lower.accept_card.call(stale) and not lower.accept_card.call({"action_type":"strike","version":ui.view.version}) and ui.game.export_snapshot()==frozen,"QUICK stale payload and basic attacks cannot be submitted as escape cards")
 var start=t.card_point(uid)
 await t.lift(start)
 t.check(t.root.gui_is_dragging(),"QUICK native slip drag starts")
 point=lower.get_global_rect().get_center()
 await t.move_mouse(point,true);await t.mouse_button(point,MOUSE_BUTTON_LEFT,false)
 await t.settle_picker(ankle.id)
 t.check(not ui.view.hand.any(func(card):return card.uid==uid) and ui.view.energy==energy-c.cost and is_equal_approx(ui.game._equipment(ankle.id).durability,old-c.payload.preview.damage),"QUICK native drag onto region submits slip once")
 for phase in ["prepare","rest"]:
  ui.restart(42);ui.game.state.phase=phase;ui.game.state.pressure=40;ui.render();await t.frames()
  t.check(t.action_button("BasicActionRail","node")!=null and t.action_button("DeepBreath","node")!=null,"QUICK noncombat keeps action rail and breath: "+phase)
  check_exploration_rail_alignment(t)
  frozen=ui.game.export_snapshot()
  await pointer.press(t,t.action_button("ActionRailToggle","node"));await pointer.press(t,t.action_button("ActionRailToggle","node"))
  t.check(ui.game.export_snapshot()==frozen,"QUICK noncombat page switches are read-only: "+phase)
  var calm=Queries.find(ui.view,"pressure")
  t.check(calm.valid,"QUICK noncombat breath original candidate remains valid")
  await pointer.press(t,t.action_button("DeepBreath","node"))
  t.check(ui.view.energy==frozen.energy-calm.cost and ui.game.state.pressure<frozen.pressure,"QUICK noncombat breath click still pays and lowers pressure")
 await t.start_practice("Practice_prison_test")
 t.check(t.action_button("BasicActionRail","node")!=null,"QUICK exploration retains rail")
 check_exploration_rail_alignment(t)
 ui.game._gain_tool("shard");var tool=ui.game.state.items[-1];ui.render();await t.frames()
 await pointer.press(t,t.action_button("ActionRailToggle","node"))
 var regions=t.action_button("AttackActions","node").find_children("QuickRelease_region_*","Button",true,false)
 t.check(regions.size()==4 and ui.find_child("QuickReleaseTools",true,false)==null,"QUICK escape rail reserves all four tiles for body targets")
 await pointer.press(t,ui.find_child("OpenItems",true,false))
 t.check(ui.show_items and ui.find_child("ItemToHand_"+tool.id,true,false)!=null,"QUICK header opens the bag while the escape rail is active")
 await t.close_information()
 ui.restart(42);ui.localization.set_locale("en_US");ui.render();await t.frames()
 await pointer.press(t,t.action_button("ActionRailToggle","node"))
 t.check(t.action_button("QuickRelease_region_upper","node").tooltip_text.contains("Select a body part"),"QUICK body interaction guidance has an English translation")
 ui.localization.set_locale("zh_CN");ui.restart(42);await t.frames()


static func quick_release_magic(t) -> void:
 var ui=t.ui;var click=preload("res://tests/target_sidebar_ui_cases.gd")
 var quick=preload("res://ui/quick_release_bar.gd");var cards=preload("res://tests/curse_cases.gd")
 ui.restart(42);ui.game.state.equipment.clear();ui.game.state.energy=8
 # The wrist must survive one lowering: the unlock check below reuses it as an unlocked target.
 var wrist=ui.game.add_fixture("wrist",100,100)
 var ankle=ui.game.add_fixture("ankle",7,10,true)
 var ease=cards.give(ui.game,"ease");var unlock=cards.give(ui.game,"unlock")
 ui.card_faces[ease.uid]=false;ui.card_faces[unlock.uid]=false
 ui.render();await t.frames()
 await click.press(t,t.action_button("ActionRailToggle","node"))
 await click.press(t,t.action_button("QuickRelease_region_upper","node"))
 var data={"card_uid":ease.uid,"free":false,"version":ui.view.version}
 var c=quick.candidate(ui,"region_upper",data)
 t.check(not c.is_empty() and c.valid and c.payload.target==wrist.id and c.payload.mode=="lower","QUICK MAGIC selected restraint exposes original lowering candidate")
 if c.is_empty():return
 var frozen=ui.game.export_snapshot()
 var point=t.card_point(ease.uid)
 await t.move_mouse(point);await t.mouse_button(point,MOUSE_BUTTON_LEFT,true);await t.mouse_button(point,MOUSE_BUTTON_LEFT,false)
 # The card opens the restraint picker focused on the selected region's restraint; its frame submits.
 await t.settle_picker(wrist.id)
 # Lowering to zero removes the piece (the candidate's after from core/game.gd::lower_durability).
 var lowered=ui.game._equipment(wrist.id)
 t.check((lowered.is_empty() if c.payload.after<=0.0 else is_equal_approx(lowered.get("durability",-1.0),c.payload.after)) and ui.view.energy==frozen.energy-c.cost and ui.view.mana==frozen.mana-c.mana and not ui.view.hand.any(func(card):return card.uid==ease.uid),"QUICK MAGIC select then click lowers exact restraint once with formal spell costs")
 t.check(ui.game._equipment(ankle.id).durability==7 and ui.game._equipment(ankle.id).locked and ui.selected_card=="","QUICK MAGIC direct lowering leaves other equipment unchanged and no second target prompt")
 # An unlocked selected target must not fall back to the locked ankle; the lowering above removed
 # the first wrist piece, so a fresh unlocked one stands on the selected region.
 ui.game.add_fixture("wrist",7);ui.render();await t.frames()
 frozen=ui.game.export_snapshot()
 c=quick.candidate(ui,"region_upper",{"card_uid":unlock.uid,"free":false,"version":ui.view.version})
 t.check(not c.is_empty() and not c.valid,"QUICK MAGIC original unlock rule rejects already-unlocked selected target")
 point=t.card_point(unlock.uid)
 await t.move_mouse(point);await t.mouse_button(point,MOUSE_BUTTON_LEFT,true);await t.mouse_button(point,MOUSE_BUTTON_LEFT,false)
 # The picker opens focused on the selected (unlocked) restraint: a gray frame showing the original
 # reason; pressing it submits nothing.
 var gray=t.restraint_frame("",c.payload.target)
 if gray!=null: await t.click_control(gray)
 var gray_reason=""
 if gray!=null: gray_reason=await t.hover_detail(gray)
 t.check(ui.game.export_snapshot()==frozen and gray!=null and String(gray.get_meta("frame_kind",""))!="open" and gray_reason.contains(c.reason),"QUICK MAGIC invalid direct unlock keeps exact target and original reason without spending: "+str([ui.game.export_snapshot()==frozen,gray!=null,String(gray.get_meta("frame_kind","")) if gray!=null else "",gray_reason,c.reason,ui._body_overlay_mode()]))
 # The rejected click leaves the picker open, which folds the action menu; Esc closes it so the
 # release page can be expanded again through its entry.
 await preload("res://tests/keyboard_ui_cases.gd").tap(t,KEY_ESCAPE)
 await click.press(t,t.action_button("QuickRelease_region_lower","node"))
 ui.game.state.mana=0;ui.render();await t.frames()
 data={"card_uid":unlock.uid,"free":false,"version":ui.view.version}
 c=quick.candidate(ui,"region_lower",data);frozen=ui.game.export_snapshot()
 var button=t.action_button("QuickRelease_region_lower","node")
 t.check(not button._can_drop_data(Vector2.ZERO,data) and t.visible_text(button).contains(c.reason),"QUICK MAGIC insufficient mana displays original rejection on selected restraint")
 button._drop_data(Vector2.ZERO,data)
 t.check(ui.game.export_snapshot()==frozen,"QUICK MAGIC rejected mana payment cannot unlock or consume card")
 ui.game.state.mana=90;ui.render();await t.frames()
 button=t.action_button("QuickRelease_region_lower","node")
 data={"card_uid":unlock.uid,"free":false,"version":ui.view.version}
 c=quick.candidate(ui,"region_lower",data);frozen=ui.game.export_snapshot()
 var stale=data.duplicate();stale.version-=1
 var free=data.duplicate();free.free=true
 t.check(c.valid and not button.accept_card.call(stale) and not button.accept_card.call(free),"QUICK MAGIC accepts bound unlock without accepting stale or free preparation face")
 point=t.card_point(unlock.uid)
 await t.lift(point)
 t.check(t.root.gui_is_dragging(),"QUICK MAGIC native unlock card drag starts")
 point=button.get_global_rect().get_center()
 await t.move_mouse(point,true);await t.mouse_button(point,MOUSE_BUTTON_LEFT,false)
 t.check(not ui.game._equipment(ankle.id).locked and ui.game._equipment(ankle.id).durability==7 and ui.view.energy==frozen.energy-c.cost and ui.view.mana==frozen.mana-c.mana and not ui.view.hand.any(func(card):return card.uid==unlock.uid),"QUICK MAGIC native drop unlocks only selected gear and pays formal costs once")
 ui.restart(42);await t.frames()

static func quick_equipment_navigation(t) -> void:
 var ui=t.ui;var click=preload("res://tests/target_sidebar_ui_cases.gd");var keys=preload("res://tests/keyboard_ui_cases.gd")
 var quick=preload("res://ui/quick_release_bar.gd")
 ui.restart(42);ui.game.state.equipment.clear();ui.game.state.energy=8
 var palm=ui.game.add_fixture("palm",60,100)
 var fingers=ui.game.add_fixture("fingers",30,100)
 ui.render();await t.frames()
 var frozen=ui.game.export_snapshot()
 await click.press(t,t.action_button("ActionRailToggle","node"))
 var button=t.action_button("QuickRelease_region_upper","node")
 t.check(button.get_meta("body_id")=="hands" and button.get_meta("target_id")==fingers.id,"QUICK default picks the available uncovered strain target with the lowest remaining share")
 for id in quick.ORDER:
  var region_button=t.action_button("QuickRelease_"+id,"node")
  var previous=region_button.get_node("QuickEquipmentPrevious_"+id)
  var next=region_button.get_node("QuickEquipmentNext_"+id)
  t.check(previous.position==Vector2.ZERO and is_equal_approx(next.position.x+next.size.x,region_button.size.x) and previous.size==Vector2(28,region_button.size.y) and next.size==Vector2(28,region_button.size.y),"QUICK arrows occupy full-height opposite edges "+id)
  for name in ["Title","Equipment","Status","Reason","KeyboardHint"]:
   var text=region_button.get_node(name)
   t.check(text.position.x>=previous.size.x and text.position.x+text.size.x<=next.position.x+0.5,"QUICK text stays between side arrows "+id+" "+name)
  t.check(previous.disabled==(id!="region_upper") and next.disabled==previous.disabled,"QUICK empty regions disable both side arrows "+id)
  var bar=region_button.get_node("DurabilityBar")
  t.check(bar.visible==(id=="region_upper") and not bar.show_percentage and bar.mouse_filter==Control.MOUSE_FILTER_IGNORE,"QUICK durability bar has no numbers or input capture and is hidden for empty parts "+id)
  if bar.visible:
   t.check(is_equal_approx(bar.value,0.3) and region_button.get_node("Equipment").get_global_rect().end.x<bar.get_global_rect().position.x and bar.position.x+bar.size.x<next.position.x,"QUICK durability bar shows selected remaining ratio beside name clear of arrows")
 var bar_point=button.get_node("DurabilityBar").get_global_rect().get_center()
 await t.move_mouse(bar_point);await t.mouse_button(bar_point,MOUSE_BUTTON_LEFT,true);await t.mouse_button(bar_point,MOUSE_BUTTON_LEFT,false)
 t.check(ui.show_body and ui.quick_release_inspected==fingers.id and ui.game.export_snapshot()==frozen,"QUICK clicking through durability bar opens selected equipment without spending")
 await t.mouse_button(bar_point,MOUSE_BUTTON_LEFT,true);await t.mouse_button(bar_point,MOUSE_BUTTON_LEFT,false)
 t.check(not ui.show_body,"QUICK clicking through durability bar still toggles details closed")
 button=t.action_button("QuickRelease_region_upper","node")
 await click.press(t,button)
 var current_tile=ui.find_child("EquipmentCard_"+fingers.id,true,false)
 t.check(ui.quick_release_inspected==fingers.id and current_tile!=null and current_tile.find_child("EquipmentActions",true,false).visible and ui.game.export_snapshot()==frozen,"QUICK center click opens selected low-tier equipment detail when several pieces share the part")
 await click.press(t,t.action_button("QuickRelease_region_upper","node"))
 t.check(not ui.show_body and ui.find_child("EquipmentDetails",true,false)==null and ui.quick_release_region=="region_upper" and quick.equipment_at(ui,"region_upper").id==fingers.id and ui.game.export_snapshot()==frozen,"QUICK second center click closes details while retaining selected target without spending")
 await click.press(t,t.action_button("QuickRelease_region_upper","node"))
 t.check(ui.show_body and ui.find_child("EquipmentCard_"+fingers.id,true,false).find_child("EquipmentActions",true,false).visible,"QUICK third center click reopens same equipment details")
 await click.press(t,t.action_button("QuickEquipmentNext_region_upper","node"))
 t.check(ui.quick_release_targets.region_upper==palm.id and ui.selected_slot=="hands" and "region_upper" in ui.expanded_body_regions and ui.show_body,"QUICK arrow selects next exact equipment and opens matching left body section")
 t.check(is_equal_approx(t.action_button("QuickRelease_region_upper","node").get_node("DurabilityBar").value,0.6),"QUICK durability bar follows equipment cycling")
 var tile=ui.find_child("EquipmentCard_"+palm.id,true,false)
 t.check(tile!=null and tile.find_child("EquipmentActions",true,false).visible and ui.find_child("EquipmentDetails",true,false).get_global_rect().end.y<t.action_button("BasicActionRail","node").get_global_rect().position.y,"QUICK matching third-level equipment details open without covering rail arrows")
 await keys.tap(t,KEY_LEFT)
 t.check(ui.quick_release_targets.region_upper==fingers.id and ui.find_child("EquipmentCard_"+fingers.id,true,false).find_child("EquipmentActions",true,false).visible,"QUICK keyboard Left cycles back and synchronizes equipment details")
 await keys.tap(t,KEY_RIGHT)
 t.check(ui.quick_release_targets.region_upper==palm.id and ui.game.export_snapshot()==frozen,"QUICK keyboard Right cycles with no game state or random change")
 var card=ui.view.hand.filter(func(c):return c.type=="strain")[0]
 if ui.card_faces.get(card.uid,false):await t.flip(card.uid)
 var c=quick.candidate(ui,"region_upper",{"card_uid":card.uid,"free":false,"version":ui.view.version})
 t.check(c.payload.target==palm.id,"QUICK explicitly cycled target is used instead of changing to an easier restraint")
 var energy=ui.view.energy
 var point=t.card_point(card.uid);await t.move_mouse(point);await t.mouse_button(point,MOUSE_BUTTON_LEFT,true);await t.mouse_button(point,MOUSE_BUTTON_LEFT,false)
 await t.settle_picker(palm.id)
 t.check(ui.view.energy==energy-c.cost and is_equal_approx(ui.game._equipment(palm.id).durability,60-c.payload.preview.damage) and ui.game._equipment(fingers.id).durability==30,"QUICK card click damages only the explicitly selected equipment")
 t.check(is_equal_approx(t.action_button("QuickRelease_region_upper","node").get_node("DurabilityBar").value,ui.game._equipment(palm.id).durability/100.0),"QUICK durability bar follows actual card damage")
 var wrist=ui.game.add_fixture("wrist",25,100)
 ui.render();await t.frames()
 for i in range(4):
  if quick.equipment_at(ui,"region_upper").get("id","")==wrist.id:break
  await keys.tap(t,KEY_RIGHT)
 t.check(ui.selected_slot=="wrist" and ui.quick_release_inspected==wrist.id and ui.find_child("EquipmentCard_"+wrist.id,true,false).find_child("EquipmentActions",true,false).visible,"QUICK cycling crosses small parts and opens the corresponding third-level details")
 ui.quick_release_parts.region_upper="upper_arm";ui.quick_release_targets.erase("region_upper");ui.render();await t.frames()
 await keys.tap(t,KEY_LEFT)
 t.check(not quick.equipment_at(ui,"region_upper").is_empty(),"QUICK arrows from an empty small part can still select another restraint in the region")
 ui.restart(42);ui.keyboard_input.settings.defaults();ui.render();await t.frames()
 await keys.tap(t,KEY_X)
 t.check(ui.keyboard_input.selection.get("type","")=="kick","KEYS X now selects kick")
 await keys.tap(t,KEY_ESCAPE);await keys.tap(t,KEY_V)
 t.check(ui.keyboard_input.selection.get("type","")=="heavy","KEYS V now selects close strike")
 await keys.tap(t,KEY_ESCAPE)
 ui.restart(42);await t.frames()

static func exploration_fireball(t) -> void:
 var ui=t.ui;var click=preload("res://tests/target_sidebar_ui_cases.gd")
 ui.restart(42);ui.game.state.phase="prepare";ui.game.state.equipment.clear();ui.game.state.energy=8
 var target=ui.game.add_fixture("wrist",60,100)
 ui.render();await t.frames()
 var fire=t.action_button("BasicAttack_fireball","node")
 t.check(fire!=null and fire.disabled and fire.tooltip_text.contains("需要炫火自解"),"FIRE exploration retains a disabled fireball with its missing-ability reason")
 check_exploration_rail_alignment(t)
 await t.capture("ui-exploration-action-rail.png")
 ui.localization.set_locale("en_US");ui.render();await t.frames()
 check_exploration_rail_alignment(t)
 ui.localization.set_locale("zh_CN");ui.render();await t.frames()
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"flame_flourish")
 ui.render();await t.frames()
 var power=Queries.find(ui.view,"card",{"uid":card.uid,"free":false})
 ui.command_router.emit(String(power.payload.get("kind","")),power,ui.view.version);await t.frames()
 fire=t.action_button("BasicAttack_fireball","node")
 t.check(fire!=null and not fire.disabled and fire.drag_payload.action_type=="fireball" and t.action_button("DeepBreath","node")!=null,"FIRE exploration power exposes draggable fireball beside breath")
 # A page with the hero (the prepare phase draws it): the fireball tile parks the fireball and lights
 # the hero; a hero click enters the restraint picker; Escape returns to the parked fireball and a
 # second Escape to normal. A page without the hero (its receiver removed: no such page reaches the
 # action rail today) enters the picker straight from the tile and one Escape returns to normal.
 # Neither opens the detail layer to pick a restraint and nothing is spent.
 var keys=preload("res://tests/keyboard_ui_cases.gd")
 var idle=ui.game.export_snapshot()
 if fire!=null: await t.click_control(fire)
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
 t.check(not toy.is_empty() and Queries.find(ui.view,"attack",{"type":"fireball","target":toy.id}).is_empty() and fire.disabled and fire.tooltip_text.contains("可用目标为0"),"FIRE exploration with only a toy keeps the release button disabled and offers no toy target")
 check_exploration_rail_alignment(t)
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

static func check_exploration_rail_alignment(t) -> void:
 var rail=t.action_button("BasicActionRail","node").get_global_rect()
 var fire=t.action_button("BasicAttack_fireball","node").get_global_rect()
 var breath=t.action_button("DeepBreath","node").get_global_rect()
 var toggle=t.action_button("ActionRailToggle","node").get_global_rect()
 t.check(rail.encloses(fire) and is_equal_approx(fire.position.y,breath.position.y) and is_equal_approx(fire.end.y,breath.end.y) and is_equal_approx(fire.end.y,toggle.end.y),"FIRE exploration placeholder aligns with breath and toggle inside the rail")
