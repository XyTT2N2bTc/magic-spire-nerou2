extends RefCounted
const Navigation=preload("res://tests/interface_ui_cases.gd")
const Queries=preload("res://ui/target_queries.gd")

# Inventory items act only after conversion into hand cards (core/item_cards.gd::conversion);
# the row's Use button is the real entry (ui/main.gd::_item_details names it ItemToHand_<id>).
static func to_hand(t, id: String) -> String:
 var ui=t.ui
 ui.selected_item=id
 ui._close_drawers();ui.render();ui._open_drawer("show_items")
 await t.frames()
 await Navigation.press(t,"ItemToHand_"+id);await t.frames()
 if not ui.game._item(id).is_empty(): return ""
 return ui.game.state.hand.back().uid

# A self-targeted item card is released over the cast zone (tests/ui_smoke.gd::release_target).
static func play_self(t, uid: String) -> void:
 var ui=t.ui
 await t.close_information()
 var point=t.card_point(uid)
 await t.move_mouse(point);await t.mouse_button(point,MOUSE_BUTTON_LEFT,true);await t.move_mouse(point+Vector2(0,-42),true)
 await t.release_target()

static func body_group_item(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames()
 ui.game._gain_tool("lubricant_potion")
 var id=ui.game.state.items.back().id
 ui.selected_item=id;ui.render();ui._open_drawer("show_items");await t.frames()
 # The inventory card prints the item summary, its removal count and the unrestricted condition
 # (core/item_presentation.gd::_summary, data/card_rules.gd::remove_label, core/item_cards.gd::conditions).
 var shown=t.visible_text(ui.layout)
 t.check(shown.contains("润滑油") and shown.contains("滑脱伤害×2") and shown.contains("移除3") and shown.contains("选择部位"),"OIL UI body_group_item: bag card shows its summary, removal count and target condition")
 await t.capture("ui-lubricant-groups.png")
 var uid=await to_hand(t,id)
 t.check(uid!="","OIL UI body_group_item: converts the bottle into its hand card")
 if uid=="": return
 ui._close_drawers();ui.render();await t.frames()
 var groups=Queries.select(ui.view,"card",{"uid":uid}).map(func(c):return c.payload.target)
 var distinct=[]
 for group in groups:
  if group not in distinct: distinct.append(group)
 t.check(distinct.size()==14 and distinct.size()==ui.game.Equipment.panel_groups().size(),"OIL UI body_group_item: projects all fourteen sidebar groups including empty ones")
 var state=ui.game.export_snapshot()
 var c=Queries.find(ui.view,"card",{"uid":uid,"target":"hands"})
 await t.play_body_card(uid,c.payload.slot,c.key)
 t.check(ui.game.state.version==state.version+1 and ui.game.state.body_buffs==[{"type":"lubricant_potion","group":"hands"}],"OIL UI body_group_item: dragging the card onto one body group submits once without equipment selection")
 t.check(ui.view.statuses.any(func(s):return s.id=="body_buff_lubricant_potion_hands" and s.value=="滑脱×2"),"OIL UI body_group_item: status exposes actual coated group and multiplier")
 t.check(int(ui.game.Cards.instance(ui.game,uid).get("remove_left",0))==2,"OIL UI body_group_item: hand card keeps its current remaining removals")

static func run(t) -> void:
 await noncombat_recovery(t)
 await body_group_item(t)
 await preload("res://tests/mana_flask_ui_cases.gd").run(t)
 var ui=t.ui
 ui.restart(42);await t.frames()
 ui.game.state.mana=70
 ui.game._gain_tool("mana_potion")
 var id=ui.game.state.items.back().id
 ui.selected_item=id;ui.render();ui._open_drawer("show_items");await t.frames()
 t.check(t.visible_text(ui.layout).contains("药剂") and t.visible_text(ui.layout).contains("恢复20魔力"),"ITEM UI shows category and actual potion effect")
 var uid=await to_hand(t,id)
 if uid!="": await play_self(t,uid)
 t.check(uid!="" and ui.game.state.mana==90 and ui.game._item(id).is_empty() and not ui.game.state.hand.any(func(card):return card.uid==uid),"ITEM UI played potion card consumes the potion and restores mana")
 ui.game._gain_tool("casting_scroll");id=ui.game.state.items.back().id
 uid=await to_hand(t,id)
 if uid!="": await play_self(t,uid)
 t.check(uid!="" and ui.view.statuses.any(func(s):return s.id=="sure_cast"),"ITEM UI scroll exposes actual guarantee status")
 await Navigation.press(t,"OpenStatus")
 await Navigation.press(t,"StatusFilter_benefit")
 t.check(ui.find_child("Status_sure_cast",true,false)!=null,"ITEM UI guarantee appears in the actual benefit filter")
 await Navigation.press(t,"OpenItems")
 ui.game._gain_tool("draw_scroll");id=ui.game.state.items.back().id
 ui.game.add_fixture("fingers",8);ui.game.add_fixture("toes",8)
 ui.selected_item=id;ui.render();await t.frames()
 # The bag card prints the scroll condition; the play reason appears only on a play attempt (core/item_cards.gd::conditions).
 t.check(t.visible_text(ui.layout).contains("手指或脚趾可用"),"ITEM UI bag card prints the scroll finger-or-toe condition")
 # Without the friend, bound fingers and toes block the scroll card (core/consumables.gd::scroll_reason);
 # the rejected play leaves the card in hand and the piles untouched.
 var bound_uid=await to_hand(t,id)
 var blocked=Queries.find(ui.view,"card",{"uid":bound_uid})
 var before=ui.game.export_snapshot()
 if bound_uid!="": await play_self(t,bound_uid)
 t.check(bound_uid!="" and not blocked.is_empty() and not blocked.valid and blocked.reason==ui.game.Consumables.scroll_reason(ui.game) and blocked.reason=="手指和脚趾均被拘束，无法展开卷轴。" and ui.game.state.version==before.version and ui.game.state.hand.any(func(card):return card.uid==bound_uid) and ui.game.state.draw.size()==before.draw.size(),"FRIEND UI bound fingers and toes reject the scroll card without the friend")
 ui.game.RelicEffects.gain(ui.game,"tentacle_friend")
 ui.game._gain_tool("draw_scroll");id=ui.game.state.items.back().id
 ui.selected_item=id;ui._close_drawers();ui.render();ui._open_drawer("show_items");await t.frames()
 # Assisted scrolls drop the finger-or-toe condition from the printed card (core/item_cards.gd::conditions);
 # the bag row for this scroll stays shown with its name (ui/main.gd::_item_details InventoryRow_<id>, data/field_tools.gd draw_scroll).
 var printed=t.visible_text(ui.layout)
 var row=ui.find_child("InventoryRow_"+id,true,false)
 t.check(row!=null and row.is_visible_in_tree() and t.visible_text(row).contains("应变卷轴") and printed.contains("抽3张牌") and not printed.contains("手指或脚趾可用") and not printed.contains("手指和脚趾均被拘束"),"FRIEND UI printed scroll keeps its name and effect but drops the condition the friend overrides")
 # The friend lets the scroll play while fingers and toes stay bound: draw_scroll draws 3 (data/field_tools.gd amount, core/consumables.gd::apply).
 uid=await to_hand(t,id)
 var hand_before=ui.game.state.hand.size();var draw_before=ui.game.state.draw.size()
 if uid!="": await play_self(t,uid)
 t.check(uid!="" and ui.game.occupied("fingers") and ui.game.occupied("toes") and not ui.game.state.hand.any(func(card):return card.uid==uid) and ui.game.state.hand.size()==hand_before-1+3 and ui.game.state.draw.size()==draw_before-3,"FRIEND UI scroll card plays and draws three with bound fingers and toes")
 await t.close_information()
 await t.capture("ui-consumable-items.png")
 ui.game.state.item_drop_chance=100
 ui.game._finish_battle();ui._close_drawers();ui.render();await t.frames()
 t.check(ui.find_child("BattleItemDrop",true,false)!=null and t.visible_text(ui.layout).contains(ui.view.battle_item_drop),"DROP UI reward shows frozen item name")
 await t.capture("ui-item-drop-reward.png")

static func noncombat_recovery(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames()
 ui.game._finish_battle()
 ui.game.state.mana=40;ui.game.state.flask_mana=20
 ui.game.add_fixture("fingers",8);ui.game.add_fixture("wrist",8)
 ui.game._install_template("mouth_band","mouth",16,16,false,"fixture",2)
 ui.game._gain_tool("mana_potion");var id=ui.game.state.items.back().id
 ui.selected_item=id;ui.render();ui._open_drawer("show_items");await t.frames()
 # Outside battle the printed potion keeps only the mana and mouth conditions; the posture and grip
 # lines drop out (core/item_cards.gd::conditions) and the amount is already halved (core/consumables.gd::amount).
 var shown=t.visible_text(ui.layout)
 t.check(shown.contains("恢复10魔力") and shown.contains("口部受限时药效减半") and not shown.contains("站姿需握持"),"RECOVERY UI reward-page potion explains exemption and reduced amount")
 var tick=ui.game.state.tick
 var uid=await to_hand(t,id)
 t.check(uid!="" and await t.click("card",{"uid":uid,"target":"self"}) and ui.game.state.mana==50 and ui.game._item(id).is_empty() and ui.game.state.phase=="reward" and ui.game.state.tick==tick,"RECOVERY UI uses potion immediately without leaving rewards")
 ui._close_drawers();ui.render();await t.frames()
 t.check(await t.click("flask",{"op":"withdraw"}) and ui.game.state.mana==55 and ui.game.state.flask_mana==10,"RECOVERY UI flask withdrawal shares noncombat exemption and mouth penalty")
