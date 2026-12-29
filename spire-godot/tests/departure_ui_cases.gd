extends RefCounted
const Click=preload("res://tests/interface_ui_cases.gd")
const Cases=preload("res://tests/departure_cases.gd")

static func run(t) -> void:
 var ui=t.ui
 ui.game_factory=preload("res://core/game.gd");ui.restart(42);await t.frames()
 var before=ui.game.export_snapshot()
 preload("res://tests/relic_bundle_ui_cases.gd").check_backdrop(t,ui.find_child("BattleRewards",true,false))
 t.check(ui.view.phase=="departure" and ui.find_child("HeaderFloor",true,false).text=="第0层" and ui.find_child("DepartureOption_4",true,false)!=null,"OPENING UI shows floor zero and five categories")
 var fourth=ui.find_child("DepartureOption_3",true,false).get_global_rect()
 var fifth=ui.find_child("DepartureOption_4",true,false).get_global_rect()
 t.check(is_equal_approx(fourth.position.x,fifth.position.x) and fifth.position.y>fourth.end.y and fifth.end.y<ui.find_child("DepartureContinue",true,false).get_global_rect().position.y,"OPENING UI fifth swap sits below fourth without overlapping continue")
 var title_faults=[]
 for locale in ui.localization.LOCALES:
  ui._set_language(locale);await t.frames()
  for index in 5:
   var captions=ui.find_child("DepartureOption_%d" % index,true,false).get_children().filter(func(child):return child is Label)
   # The first four options have their number in a label of its own before the title.
   var at=0 if index==4 else 1
   # A wrapping label keeps the height of its first narrow layout, so the lines tell where the title ends.
   var ends=captions[at].position.y+captions[at].get_line_count()*captions[at].get_line_height()
   if ends>captions[at+1].position.y: title_faults.append([locale,index,captions[at].text,"lines",captions[at].get_line_count(),"ends at",ends,"text from",captions[at+1].position.y])
 ui._set_language("zh_CN");await t.frames()
 t.check(title_faults.is_empty(),"OPENING UI titles of the five options stay clear of the text under them in zh_CN, en_US and ja_JP: "+str(title_faults))
 t.check(ui.view.reward_panel.entries[3].detail.contains("Boss") and ui.view.reward_panel.entries[3].label=="初始遗物交换","OPENING UI fourth slot always describes starter exchange")
 await t.capture("ui-departure.png")
 await Click.press(t,"OpenMap")
 t.check(ui.show_route and ui.find_child("TowerRoute",true,false)!=null and ui.game.export_snapshot()==before,"OPENING UI map preview has no cost or reroll")
 await Click.press(t,"OpenMap")
 t.check(not ui.show_route and ui.find_child("DepartureOption_0",true,false)!=null and ui.game.export_snapshot()==before,"OPENING UI map returns to same five options")
 await Click.press(t,"DepartureOption_4")
 t.check(ui.game.state.relics==["return_seal","desire_cube_pro_max"] and ui.view.reward_panel.stage=="done" and ui.game.state.pressure==50,"OPENING UI fifth button exchanges the starter, keeps the return seal and grants pressure")
 t.check(await t.click("departure",{"op":"finish"}) and ui.view.phase=="map","OPENING UI confirmation enters actual route")
 ui.game=Cases.fixture("transform");ui._reset_interface(ui.game.get_view());ui.render();await t.frames()
 t.check(await t.click("departure",{"op":"choose","option":"transform"}) and ui.find_child("DepartureCards",true,false)!=null and ui.find_child("DepartureContinue",true,false)==null,"OPENING UI transform opens card picker with no skip")
 await t.capture("ui-departure-cards.png")
 var frame=ui.find_child("DepartureCards",true,false).get_global_rect()
 # A first-row card with rule terms, so that the hover has something to explain.
 var faces=ui.find_children("DepartureCard_?","Button",true,false).slice(0,5).filter(func(face):return not ui.game.B.card_metadata(face.symbol).face_keywords["bound"].is_empty())
 t.check(not faces.is_empty(),"OPENING UI the first row of the card picker offers a card with rule terms")
 if not faces.is_empty():
  var seen=await preload("res://tests/card_interaction_ui_cases.gd").page_hover(t,faces[0],frame)
  t.check(seen.values().all(func(held):return held),"OPENING UI a hovered card stays in place, whole inside the scroll frame and the only copy of itself, with its detail panel beside it: "+str(seen))
  await t.capture("ui-departure-card-hover.png")
 # The card face itself is what a player clicks: the fact's registered button is the face
 # ui/departure_screen.gd::build made, so click it with a real pointer instead of its signal.
 var card_choice=ui.view.display_facts.filter(func(c):return c.payload.kind=="departure" and c.payload.op=="card" and c.valid)[0]
 var card_version=ui.view.version
 await t.click_control(ui.candidate_buttons[ui.display_key(card_choice.payload)])
 t.check(ui.game.state.departure.stage=="done" and ui.view.reward_panel.destination.contains("变化为") and ui.view.version==card_version+1,"OPENING UI a real pointer click on the departure card face performs the transformation once and shows its result: "+str([ui.game.state.departure.stage,ui.view.version-card_version]))
 t.check(await t.click("departure",{"op":"finish"}) and ui.view.phase=="map","OPENING UI result confirmation leaves opening")
 ui.game=Cases.fixture("wrist");ui._reset_interface(ui.game.get_view());ui.render();await t.frames()
 t.check(await t.click("departure",{"op":"choose","option":"wrist"}) and ui.game.state.equipment.size()==1 and ui.view.reward_panel.destination.contains("中级、紧度3、无锁"),"OPENING UI wrist option installs medium unlocked tier-three rope")
 ui.game=preload("res://core/game.gd").new(42,false,"equipment",true,false,25,false,false,"witch")
 ui._reset_interface(ui.game.get_view());ui.render();await t.frames()
 t.check(ui.find_child("DepartureOption_4",true,false)==null and ui.find_child("DepartureOption_3",true,false)!=null and ui.view.reward_panel.destination.contains("四选一"),"OPENING UI witch retains four options without original-only swap")
 await cube_boss_pickup(t)
 ui.game_factory=preload("res://tests/game_fixture.gd")

static func cube_boss_pickup(t) -> void:
 var ui=t.ui;var type="desire_cube_pro_max"
 for role in ["original","witch"]:
  ui.game=preload("res://core/game.gd").new(42,false,"equipment",true,false,25,false,false,role)
  var g=ui.game
  g.state.room="summit";g._start_battle();g._finish_battle();g.state.pressure=0.0
  for attempt in range(32):
   if type in g.state.boss_relic_options: break
   g.RelicRewards.battle_drop(g)
  ui._reset_interface(g.get_view());ui.render();await t.frames()
  var before=g.export_snapshot()
  t.check(await t.click("reward",{"category":"relic","type":type}) and type in g.state.relics and g.state.deck.size()==before.deck.size()+2,"DESIRE UI actual boss selection grants permanent bonus cards: "+role)
  var heart=g.state.hand.filter(func(card):return card.type==g.Character.card_id(g,"itching_heart"))
  t.check(heart.size()==1 and g.state.relics.filter(func(id):return g.Relics.TYPES[id].get("required_relic","")==type).size()==1,"DESIRE UI bonus heart enters hand and one themed relic is owned: "+role)
  t.check(await t.click("reward",{"type":"skip"}) and ui.view.phase=="prepare" and ui.card_buttons.has(heart[0].uid),"DESIRE UI bonus heart is usable in preparation after leaving rewards: "+role)
