extends RefCounted
# The cards a commit gave, changed or took away, shown over the page (ui/card_reveal.gd; docs/spec/release-interface.md
# 「得牌展示」), reached by real clicks on the rest, shop, event and opening pages.
const Events=preload("res://tests/event_ui_cases.gd")
const Hover=preload("res://tests/card_interaction_ui_cases.gd")
const Keys=preload("res://tests/keyboard_ui_cases.gd")
const Touch=preload("res://tests/touch_ui_cases.gd")
const Departure=preload("res://tests/departure_cases.gd")
const CardFace=preload("res://ui/card_face.gd")
const Motion=preload("res://ui/battle/battle_motion.gd")
const Queries=preload("res://ui/target_queries.gd")
# Written out here on purpose: the copy the player must read, per language.
const COPY={
 "zh_CN":{"gained":"获得卡牌","changed":"卡牌变化","removed":"移除卡牌","mixed":"卡牌变动","tags":["获得","变化","移除"],"hint":"点击任意处关闭"},
 "en_US":{"gained":"Card Gained","changed":"Card Transformed","removed":"Card Removed","mixed":"Cards Changed","tags":["Gained","Transformed","Removed"],"hint":"Click anywhere to close"},
 "ja_JP":{"gained":"カード獲得","changed":"カード変化","removed":"カード除去","mixed":"カードの変動","tags":["獲得","変化","除去"],"hint":"クリックして閉じる"},
}

static func run(t) -> void:
 var ui=t.ui;var reduced=ui.display_settings.reduced_card_motion
 ui.display_settings.reduced_card_motion=false
 await source_rest(t)
 await source_shop(t)
 await source_wager(t)
 await source_removal(t)
 await silent_pages(t)
 await closing(t)
 await reading(t)
 await fading(t)
 await waiting(t)
 await leaving(t)
 await languages(t)
 ui.display_settings.reduced_card_motion=reduced
 ui.restart(42);await t.frames()

static func canvas(t) -> Rect2:
 return Rect2(Vector2.ZERO,Vector2(t.root.size))

static func faces(t) -> Array:
 var reveal=t.ui.find_child("CardReveal",true,false)
 if reveal==null: return []
 return reveal.find_children("*","Button",true,false).filter(func(node):return node.get_script()==CardFace and node.is_visible_in_tree())

static func gone(t) -> bool:
 var ui=t.ui
 return not ui.show_card_reveal and ui.card_notices.is_empty() and ui.find_child("CardReveal",true,false)==null and ui.find_child("DismissDrawer",true,false)==null

# What is wrong with a reveal that should draw the card types `wanted` from left to right, one arrow for each
# change, under the title of `kind`. Card texts are read from the view: a type missing there falls back to its
# catalog text.
static func faults(t, wanted: Array, kind: String, locale: String="zh_CN") -> Array:
 var ui=t.ui;var out=[]
 var reveal=ui.find_child("CardReveal",true,false)
 if not ui.show_card_reveal or reveal==null: return ["not shown"]
 var drawn=faces(t);var symbols=drawn.map(func(face):return String(face.symbol))
 if str(symbols)!=str(wanted): out.append(["drawn",symbols,"wanted",wanted])
 if not ui.projection_misses.is_empty(): out.append(["misses",ui.projection_misses])
 var lines=[["CardRevealTitle",COPY[locale][kind]],["CardRevealHint",COPY[locale].hint]]
 if kind=="mixed":
  for i in range(3): lines.append([["CardRevealTag_0","CardRevealTag_2","CardRevealTag_3"][i],COPY[locale].tags[i]])
 elif not reveal.find_children("CardRevealTag_*","",true,false).is_empty(): out.append("group captions without groups")
 for line in lines:
  var label=reveal.find_child(line[0],true,false)
  if label==null: out.append([line[0],"missing"]);continue
  var width=label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x
  if label.text!=line[1] or label.get_line_count()!=1 or width>label.size.x or not canvas(t).encloses(Hover.covered(label)): out.append([line,label.text,label.get_line_count(),width,label.size.x])
 var title=reveal.find_child("CardRevealTitle",true,false);var hint=reveal.find_child("CardRevealHint",true,false)
 for i in range(drawn.size()):
  var rect=Hover.covered(drawn[i])
  if not ui.view.card_texts.has(drawn[i].symbol): out.append([i,"text not projected",drawn[i].symbol])
  if drawn[i].get_node("CardTitle").text.is_empty(): out.append([i,"no name"])
  if not drawn[i].size.is_equal_approx(CardFace.dimensions(330)): out.append([i,"size",drawn[i].size])
  if not canvas(t).encloses(rect): out.append([i,"off canvas",rect])
  if title!=null and rect.position.y<Hover.covered(title).end.y or hint!=null and rect.end.y>Hover.covered(hint).position.y: out.append([i,"over a line of text",rect])
  if i>0 and rect.position.x<Hover.covered(drawn[i-1]).end.x: out.append([i,"over the card before it",rect])
 var arrows=reveal.find_children("CardRevealArrow","",true,false)
 var changes=1 if kind in ["changed","mixed"] else 0
 if arrows.size()!=changes: out.append(["arrows",arrows.size(),"wanted",changes])
 elif changes==1:
  var old=0 if kind=="changed" else 1
  var arrow=Hover.covered(arrows[0])
  if drawn.size()>old+1 and (arrow.position.x<Hover.covered(drawn[old]).end.x or arrow.end.x>Hover.covered(drawn[old+1]).position.x): out.append(["arrow not between the two cards",arrow])
 return out

static func rest_page(t) -> void:
 var ui=t.ui
 ui.restart(42);ui.game.state.room="rest";ui.game._start_rest();ui.render();await t.frames()

static func rest_reveal(t) -> void:
 await rest_page(t)
 await t.click_control(t.ui.find_child("Reward_card_rare",true,false));await t.frames()

# A shop whose first relic brings a card, bought by a real click. The payment scene stays for the caller.
static func buy_card_relic(t) -> void:
 var ui=t.ui
 ui.restart(42,true,"shop")
 var stock=ui.game.room_data(ui.game.state.room).stock
 var index=range(stock.size()).filter(func(i):return stock[i].kind=="relic")[0]
 stock[index].type="oune_hand";stock[index].price=10.0
 if "oune_hand" not in ui.game.state.relic_seen: ui.game.state.relic_seen.append("oune_hand")
 ui.render();await t.frames()
 var offer=Queries.select(ui.view,"service").filter(func(c):return c.valid and c.payload.op=="take" and c.payload.index==index and c.payload.payment=="self")[0]
 await t.click_control(ui.candidate_buttons[offer.key]);await t.frames()

static func choose_event_card(t, selection: String, id: String) -> void:
 var ui=t.ui
 await Events.open_selection(t,selection)
 var fact=ui.view.display_facts.filter(func(c):return c.payload.get("choice","")==id)[0]
 await t.click_control(ui.candidate_buttons[fact.key]);await t.frames()

# The four pages that can owe a card, each through its own button: one method for each of them.
static func source_rest(t) -> void:
 var ui=t.ui
 await rest_page(t)
 var size=ui.game.state.deck.size()
 await t.click_control(ui.find_child("Reward_card_rare",true,false));await t.frames()
 var found=faults(t,[ui.game.state.deck[-1].type],"gained")
 t.check(found.is_empty() and ui.game.state.deck.size()==size+1 and ui.find_child("Reward_card_rare",true,false).disabled,"REVEAL the random rare card of a rest shows over a page that already took the choice: "+str(found))

static func source_shop(t) -> void:
 var ui=t.ui
 await buy_card_relic(t)
 var paying=ui.find_child("ShopPaymentPerformance",true,false)!=null and not ui.show_card_reveal and ui.card_notices.size()==1
 await t.click_control(ui.find_child("ShopPaymentContinue",true,false));await t.frames()
 var found=faults(t,["magic_hand_gift"],"gained")
 t.check(paying and found.is_empty(),"REVEAL the card a bought relic brings waits for the payment scene, then shows: "+str([paying,found]))

static func source_wager(t) -> void:
 var ui=t.ui
 var lost=[]
 for seed_value in range(40):
  await Events.arrive(t,"succubus_three_games",seed_value)
  lost=ui.game.state.room_event.options.filter(func(option):return option.effects.any(func(effect):return effect.op=="transform_card"))
  if not lost.is_empty(): break
 var uid=lost[0].effects.filter(func(effect):return effect.op=="transform_card")[0].target
 var old=ui.game.state.deck.filter(func(card):return card.uid==uid)[0].type
 await choose_event_card(t,"wager_card",lost[0].id)
 var found=faults(t,[old,"panic"],"changed")
 t.check(found.is_empty() and ui.view.room_event.stage=="after_round_one" and not ui.show_event_selection and ui.find_child("EventContinue",true,false)!=null,"REVEAL a lost wager shows the old card, an arrow and the new card in place of the picker, over the result page: "+str(found))

static func source_removal(t) -> void:
 var ui=t.ui
 await Events.arrive(t,"succubus_three_games")
 ui.game.Events.enter_node(ui.game,"remove_reward");ui.render();await t.frames()
 var taken=ui.game.state.deck[0].duplicate()
 await choose_event_card(t,"remove","remove__"+taken.uid)
 var found=faults(t,[taken.type],"removed")
 t.check(found.is_empty() and ui.game.state.deck.all(func(card):return card.uid!=taken.uid),"REVEAL a card an event takes away shows once more: "+str(found))

# Pages that draw the card themselves, or let the player pick it, open nothing; nor does a node that only tries its options.
static func silent_pages(t) -> void:
 var ui=t.ui;var seen={}
 await rest_page(t)
 var size=ui.game.state.deck.size();var type=ui.game.state.rest_cards[0]
 await t.click_control(ui.find_child("Reward_card_uncommon",true,false))
 await t.click_control(ui.find_child("RewardChoice_"+type,true,false));await t.frames(4)
 seen["picked rest card"]=[ui.game.state.deck.size()-size==1,gone(t)]
 ui.game=Departure.fixture("basics",["toolbox","oune_hand"]);ui._reset_interface(ui.game.get_view());ui.render();await t.frames()
 size=ui.game.state.deck.size()
 var choice=ui.view.display_facts.filter(func(c):return c.payload.kind=="departure" and c.payload.get("option","")=="basics")[0]
 await t.click_control(t.candidate_button(choice));await t.frames(4)
 seen["opening page"]=[ui.game.state.deck.size()-size==3 and ui.view.reward_panel.stage=="done",gone(t)]
 await Events.arrive(t,"mysterious_woman_statue")
 size=ui.game.state.deck.size()
 choice=Queries.find(ui.view,"event",{"action":"choose","choice":"use_sleeve"})
 await t.click_control(t.candidate_button(choice));await t.frames(4)
 seen["node that tries removals"]=[ui.view.room_event.stage=="remove_card" and ui.game.state.deck.size()==size,gone(t)]
 t.check(seen.values().all(func(row):return row==[true,true]),"REVEAL stays away from cards the player picked, from the opening page and from tried options [committed, nothing shown]: "+str(seen))

# Every way out closes the reveal once and does nothing else; the same spot or key acts on the page afterwards.
static func closing(t) -> void:
 var ui=t.ui;var found=[]
 for way in ["card","blank","touch","text",KEY_ESCAPE,KEY_ENTER,KEY_SPACE,KEY_M]:
  await rest_page(t)
  var rare=ui.find_child("Reward_card_rare",true,false)
  # The release of the touch, click or key that made the commit comes after it and must not count.
  if way is String and way=="touch": await Touch.tap(t,rare)
  elif way is int and way==KEY_ENTER:
   rare.grab_focus();await Keys.key(t,KEY_ENTER);await t.frames()
   await Keys.key(t,KEY_ENTER,true,false,true);await Keys.key(t,KEY_ENTER,false)
  else: await t.click_control(rare)
  await t.frames()
  if faces(t).size()!=1: found.append([way,"not open after its own trigger",ui.show_card_reveal]);continue
  var before=ui.game.export_snapshot();var version=ui.view.version
  var face=faces(t)[0];var turned=face.free_face;var copy_point=face.get_node("CardText").get_global_rect().get_center()
  var lower=ui.find_child("RewardContinue",true,false)
  var point=lower.get_global_rect().get_center()
  if Hover.covered(faces(t)[0]).has_point(point) or lower.disabled: found.append([way,"no live button beside the card"])
  if way is int: lower.grab_focus();await Keys.tap(t,way)
  elif way=="card": await t.click_control(faces(t)[0])
  elif way=="touch": await Touch.tap_at(t,point)
  elif way=="text": await Touch.tap_at(t,copy_point)
  else:
   await t.move_mouse(point);await t.mouse_button(point,MOUSE_BUTTON_LEFT,true);await t.mouse_button(point,MOUSE_BUTTON_LEFT,false)
  await t.frames()
  if not gone(t) or ui.view.version!=version or ui.game.state!=before or ui.show_menu or ui.show_route: found.append([way,"closed",gone(t),"commits",ui.view.version-version,"menu",ui.show_menu,"map",ui.show_route])
  if way is String and way=="text" and (is_instance_valid(face) and (face.free_face!=turned or face.description_expanded) or is_instance_valid(ui.term_popup) and ui.term_popup.is_visible_in_tree()): found.append([way,"turned, opened its text or explained it"])
  if way is String and way in ["blank","touch"]:
   if way=="touch": await Touch.tap_at(t,point)
   else:
    await t.mouse_button(point,MOUSE_BUTTON_LEFT,true);await t.mouse_button(point,MOUSE_BUTTON_LEFT,false)
   await t.frames()
   if ui.view.version!=version+1 or ui.view.phase!="rest": found.append([way,"the spot was dead all along",ui.view.version-version,ui.view.phase])
 t.check(found.is_empty(),"REVEAL a click on a card, a click or tap beside it, a tap on its text and any key close it once and reach nothing under it, the card neither turned nor its text opened: "+str(found))

# Reading the cards is no way out.
static func reading(t) -> void:
 var ui=t.ui
 await buy_card_relic(t)
 await t.click_control(ui.find_child("ShopPaymentContinue",true,false));await t.frames()
 var shown=faces(t)
 t.check(shown.size()==1,"REVEAL the reading fixture shows one card with rule terms")
 if shown.size()!=1: return
 var before=ui.game.export_snapshot();var version=ui.view.version
 var held=await Hover.page_hover(t,shown[0],canvas(t))
 var point=shown[0].get_global_rect().get_center()
 await t.mouse_button(point,MOUSE_BUTTON_RIGHT,true);await t.mouse_button(point,MOUSE_BUTTON_RIGHT,false);await t.frames()
 var turned=faces(t).size()==1 and faces(t)[0].free_face
 t.check(held.values().all(func(value):return value) and turned and ui.show_card_reveal and ui.view.version==version and ui.game.state==before,"REVEAL hovering explains the terms in place and a right click turns the card over, both with the reveal open: "+str([held,turned,ui.show_card_reveal]))

# The host is stopped and asked once by hand, so the fade is read at set moments.
static func fading(t) -> void:
 var ui=t.ui;var seen={}
 for reduced in [false,true]:
  ui.display_settings.reduced_card_motion=reduced
  await rest_page(t)
  ui.set_process(false)
  await t.click_control(ui.find_child("Reward_card_rare",true,false))
  ui._process(0.0)
  var layer=ui.drawer_layer;var reveal=layer.get_node_or_null("CardReveal")
  var alphas=[layer.modulate.a]
  if reveal!=null and reveal.fade!=null:
   reveal.fade.pause()
   for at in [Motion.EXPAND/2.0,Motion.EXPAND]:
    reveal.fade.custom_step(at-reveal.fade.get_total_elapsed_time());alphas.append(snappedf(layer.modulate.a,0.001))
  seen["reduced" if reduced else "full"]=alphas
 ui.display_settings.reduced_card_motion=false
 await rest_page(t)
 await t.click_control(ui.find_child("Reward_card_rare",true,false))
 ui._process(0.0)
 var during=ui.drawer_layer.get_node_or_null("CardReveal")
 if during!=null and during.fade!=null: during.fade.pause()
 var early=ui.drawer_layer.modulate.a<1.0
 var beside=Vector2(20,880)
 await t.move_mouse(beside);await t.mouse_button(beside,MOUSE_BUTTON_LEFT,true);await t.mouse_button(beside,MOUSE_BUTTON_LEFT,false)
 var closed=gone(t) and ui.drawer_layer.modulate.a==1.0
 ui.set_process(true)
 # Cubic ease-out: seven eighths of the way at half time.
 t.check(str(seen.full)==str([0.0,0.875,1.0]) and str(seen.reduced)==str([1.0]) and early and closed,"REVEAL fades in fast then slow, stands at once with reduced motion, and closes at once in the middle of the fade: "+str([seen,early,closed]))

# A drawer the player opened, a takeover up to the end of its last pause and the enemy's actions come first; the
# cards stay owed.
static func waiting(t) -> void:
 var ui=t.ui;var Reveal=preload("res://ui/card_reveal.gd")
 await rest_page(t)
 ui.set_process(false)
 await t.click_control(ui.find_child("Reward_card_rare",true,false))
 ui._open_drawer("show_log");Reveal.open(ui)
 var behind=ui.show_log and not ui.show_card_reveal
 ui._close_drawers();ui._refresh_drawers()
 var control=ui.view.first_turn_control
 ui.view.first_turn_control={"locked":true};Reveal.open(ui)
 var locked=not ui.show_card_reveal and ui.card_notices.size()==1
 ui.view.first_turn_control=control
 # The last step of a takeover lifts the lock before the presenter is done with the result.
 var takeover=ui.takeover_presenter;var busy_before=takeover.busy
 takeover.busy=true;Reveal.open(ui)
 var ending=not ui._takeover_locked() and not ui.show_card_reveal and ui.card_notices.size()==1
 takeover.busy=busy_before
 # The enemy's actions hold the screen too: ui/card_reveal.gd::open only asks whether the presenter is alive.
 var presenter_before=ui.enemy_feedback;var presenter=Control.new();ui.enemy_feedback=presenter;Reveal.open(ui)
 var enemy=not ui.show_card_reveal and ui.card_notices.size()==1
 ui.enemy_feedback=presenter_before;presenter.free()
 ui.set_process(true);await t.frames()
 t.check(behind and locked and ending and enemy and faces(t).size()==1,"REVEAL waits behind an open drawer, a takeover, the pause after its last step and the enemy's actions, and still comes: "+str([behind,locked,ending,enemy,faces(t).size()]))

# Leaving the run or loading a save drops what is on show and what is still owed.
static func leaving(t) -> void:
 var ui=t.ui;var seen={}
 for way in ["load","restart","home"]:
  await rest_reveal(t)
  var open=faces(t).size()==1
  if way=="load": ui._resume_snapshot(ui.game.export_snapshot())
  elif way=="restart": ui.restart(43)
  else: ui._return_home()
  await t.frames(4)
  seen[way]=[open,gone(t)]
  # A card still owed, held back from the popup, leaves with the page too. Whether it is dropped is read before the
  # frames run: a notice that survived would open on the page it left and crash there instead of failing this check.
  await rest_page(t)
  ui.set_process(false)
  await t.click_control(ui.find_child("Reward_card_rare",true,false))
  var owed=ui.card_notices.size()==1 and not ui.show_card_reveal
  if way=="load": ui._resume_snapshot(ui.game.export_snapshot())
  elif way=="restart": ui.restart(43)
  else: ui._return_home()
  var dropped=ui.card_notices.is_empty() and not ui.show_card_reveal
  if not dropped: ui.card_notices=[]
  ui.set_process(true);await t.frames(4)
  seen["owed "+way]=[owed and dropped,gone(t)]
 ui.restart(42);await t.frames()
 t.check(seen.values().all(func(row):return row==[true,true]),"REVEAL does not outlive the page it came from [was open or owed, gone for good, owed cards dropped]: "+str(seen))

# One reveal of each kind in each language. A commit that mixes kinds is laid out from noted rows, as no page makes one yet.
static func languages(t) -> void:
 var ui=t.ui;var found=[]
 await rest_page(t)
 var deck=ui.game.state.deck
 var gained={"how":"gained","uid":deck[0].uid,"type":"hannya_1","from":""}
 var changed={"how":"changed","uid":deck[1].uid,"type":"panic","from":"strain"}
 var removed={"how":"removed","uid":"gone","type":"slip","from":""}
 var sets={"gained":[[gained],["hannya_1"]],"changed":[[changed],["strain","panic"]],"removed":[[removed],["slip"]],"mixed":[[gained,changed,removed],["hannya_1","strain","panic","slip"]]}
 for kind in sets:
  ui._close_drawers();ui._refresh_drawers()
  ui.game._card_notices=sets[kind][0].duplicate(true);ui.card_notices=sets[kind][0].duplicate(true)
  ui.render();await t.frames()
  for locale in COPY:
   ui._set_language(locale);await t.frames()
   var out=faults(t,sets[kind][1],kind,locale)
   if not out.is_empty(): found.append([kind,locale,out])
 ui._set_language("zh_CN");ui.game._card_notices=[];await t.close_reveal()
 t.check(found.is_empty(),"REVEAL titles, group captions and the closing line fit on one line in zh_CN, en_US and ja_JP, with every card in place: "+str(found))
