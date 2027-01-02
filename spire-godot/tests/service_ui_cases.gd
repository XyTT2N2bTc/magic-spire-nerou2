extends RefCounted
const Pointer=preload("res://tests/target_sidebar_ui_cases.gd")
const Cases=preload("res://tests/service_cases.gd")
const ShopCopy=preload("res://data/shop_copy.gd")
const Queries=preload("res://ui/target_queries.gd")
const CardFaceScript=preload("res://ui/card_face.gd")

static func refresh_stock(t) -> void:
 var ui=t.ui
 ui.restart(42,true,"shop");ui.game.state.flask_mana=500.0;ui.render();await t.frames()
 var button=ui.find_child("ShopRefresh",true,false)
 var portrait=ui.find_child("ShopkeeperPortrait",true,false).get_global_rect()
 var rect=button.get_global_rect()
 var release=ui.find_child("ShopRelease",true,false).get_global_rect()
 t.check(button.text=="刷新 · 50魔力" and not button.disabled and not portrait.intersects(rect) and is_equal_approx(rect.position.y,release.position.y) and rect.end.x<=release.position.x,"REFRESH UI button leads the bottom service row with first price")
 var stock=ui.view.shop.stock.duplicate(true)
 await Pointer.press(t,button);await dismiss_payment(t);await t.frames()
 t.check(ui.view.mana==50 and ui.game.state.shop_refreshes==1 and ui.view.shop.stock!=stock and ui.find_child("ShopRefresh",true,false).text=="刷新 · 100魔力","REFRESH UI native click pays fifty and updates stock and next cost")
 t.check(ui.find_child("ShopRefresh",true,false).disabled,"REFRESH UI insufficient own balance disables second refresh")
 await Pointer.press(t,ui.find_child("ShopPayment_flask",true,false));await t.frames()
 t.check(not ui.find_child("ShopRefresh",true,false).disabled,"REFRESH UI switching to funded bottle enables refresh")
 await Pointer.press(t,ui.find_child("ShopRefresh",true,false));await t.frames()
 t.check(ui.view.mana==50 and ui.view.mana_flask.mana==400 and ui.game.state.shop_refreshes==2 and ui.find_child("ShopRefresh",true,false).text=="刷新 · 200魔力","REFRESH UI bottle payment keeps own mana and advances price")
 var before=ui.game.export_snapshot()
 ui.localization.set_locale("en_US");ui.render();await t.frames()
 t.check(ui.find_child("ShopRefresh",true,false).text=="Refresh · 200 Mana" and ui.game.state==before,"REFRESH UI English price is read-only")
 ui.localization.set_locale("zh_CN");ui.render();await t.frames()
 await t.capture("ui-shop-refresh.png")

static func repeated_shop_entry(t) -> void:
 var ui=t.ui
 ui.restart(37);await t.frames()
 ui.game=Cases.previous_tower_shop(t)
 ui.game._restart_tower();ui.render();await t.frames()
 var mana=ui.view.mana
 t.check(await t.click("depart",{"room":"floor_10_4"}),"SHOP UI actual map choice enters the new tower shop with a reused id")
 t.check(ui.view.phase=="shop" and ui.view.mana==mana and ui.view.shop.stock.all(func(row):return not row.taken) and ui.find_child("ShopPaymentPerformance",true,false)==null,"SHOP UI entering untouched stock never opens the previous tower CG")
 await t.capture("ui-shop-entry-no-stale-cg.png")
 var before=ui.game.export_snapshot()
 await Pointer.press(t,ui.find_child("ShopPayment_flask",true,false))
 await Pointer.press(t,ui.find_child("ShopPayment_self",true,false))
 t.check(ui.game.state==before and ui.find_child("ShopPaymentPerformance",true,false)==null,"SHOP UI browsing payment sources neither trades nor revives stale CG")
 var buy=Queries.select(ui.view,"service").filter(func(c):return c.valid and c.payload.op=="take" and c.payload.payment=="self")[0]
 await Pointer.press(t,ui.candidate_buttons[buy.key])
 t.check(ui.view.mana<mana and ui.find_child("ShopPaymentPerformance",true,false)!=null,"SHOP UI current purchase still opens the payment CG")
 ui.restart(42);await t.frames()

static func run(t) -> void:
 await refresh_stock(t)
 await repeated_shop_entry(t)
 await preload("res://tests/ditto_ui_cases.gd").run(t)
 await preload("res://tests/universal_scanner_ui_cases.gd").run(t)
 await preload("res://tests/membership_card_ui_cases.gd").run(t)
 await m_donalds(t)
 await t.start_practice("Practice_shop")
 var shop_view=t.ui.view
 var portrait=t.ui.find_child("ShopkeeperPortrait",true,false)
 t.check(shop_view.phase=="shop" and shop_view.practice and shop_view.shop.stock.size()==12,"SHOP practice entry opens the real twelve-slot store")
 t.check(portrait!=null and portrait.texture.resource_path=="res://assets/characters/shopkeeper.png","SHOP uses supplied merchant portrait")
 t.check(t.ui.find_child("BodyEquipmentPanel",true,false)==null and t.ui.find_child("MainMana",true,false)==null,"SHOP merchant is unobstructed by the body dock and resource bar")
 await t.capture("ui-shopkeeper-new.png")
 await shop_presentation(t)
 await shop_tool_art(t)
 await shop_page_layout(t)
 await shop_spotlight(t)
 await t.start_practice("Practice_shop")
 var practice_offer=Queries.select(t.ui.view,"service").filter(func(c):return c.payload.get("op","")=="take" and c.payload.get("payment","")=="self" and c.valid)[0]
 var practice_mana=t.ui.game.state.mana
 await Pointer.press(t,t.ui.candidate_buttons[practice_offer.key])
 t.check(t.ui.game.state.mana<practice_mana and t.ui.view.shop.stock[practice_offer.payload.index].taken,"SHOP test entry purchases via formal stock and payment")
 var performance=t.ui.find_child("ShopPaymentPerformance",true,false)
 t.check(performance!=null and t.ui.view.shop.performance.method=="self" and t.ui.find_child("ShopPaymentPerformanceArt",true,false).texture.resource_path=="res://assets/art/shop-payment-self-v1.png","SHOP free upper body opens the supplied self-payment performance")
 var after_purchase=t.ui.game.export_snapshot()
 await Pointer.press(t,t.ui.find_child("ShopPaymentContinue",true,false))
 t.check(t.ui.find_child("ShopPaymentPerformance",true,false)==null and t.ui.game.export_snapshot()==after_purchase,"SHOP performance confirmation only closes the presentation")
 t.check(await t.click("service",{"op":"leave"}) and t.ui.view.phase=="cleared","SHOP test entry leaves via normal service candidate")
 var ui=t.ui
 ui.restart(42);await t.frames()
 t.check(await t.click("departure",{"op":"skip"}),"SERVICE UI completes the opening choice through its real button")
 t.check(ui.view.phase=="map" and ui.view.enemies.is_empty(),"SERVICE UI real random opening displays map")
 var graph=ui.find_child("TowerRoute",true,false)
 t.check(graph!=null and ui.view.route.any(func(r):return r.icon=="shop") and ui.view.route.any(func(r):return r.icon=="treasure"),"SERVICE UI shop and treasure appear on genuine map")
 ui.map_overview=true;ui.render();await t.frames()
 await t.capture("ui-96-random-tower.png")
 for kind in ["shop","treasure"]:
  ui.restart(42)
  ui.game.RelicEffects.gain(ui.game,"flyer")
  Cases.arrive(ui.game,kind)
  ui.render();await t.frames()
  var id=ui.game.room_data(ui.game.state.room).next.filter(func(next):return ui.game.room_data(next).kind==kind)[0]
  t.check(await t.click("depart",{"room":id}),"SERVICE UI actual adjacent departure")
  while ui.view.phase=="travel":t.check(await t.click("travel_step"),"SERVICE UI travel enters service room")
  t.check(ui.find_child("RoomServicePanel" if kind=="shop" else "BattleRewards",true,false)!=null and ui.view.phase==kind,"SERVICE UI shop keeps its panel and treasure uses common rewards")
  t.check(ui.game.state.flask_mana==(20 if kind=="shop" else 0),"FLYER UI real arrival credits only shop")
  var flyer=ui.view.relics.filter(func(row):return row.id=="flyer")[0]
  t.check(flyer.rarity_name=="普通" and flyer.detail.contains("魔瓶补充20") and ui.find_child("RelicShortcut_flyer",true,false)!=null,"FLYER UI shared icon and ordinary description")
  if kind=="shop":
   check_stock_layout(t)
   var before_log=ui.game.export_snapshot()
   await t.open_menu();await preload("res://tests/interface_ui_cases.gd").press(t,"OpenLog")
   t.check(ui.show_log and ui.game.state==before_log,"SHOP UI log uses read-only drawer without covering stock by default")
   await t.close_information()
   var card_offer=ui.view.shop.stock.filter(func(o):return o.kind=="card")[0]
   var face=ui.find_child("ShopOffer%d" % card_offer.index,true,false)
   t.check(face.get_script()==preload("res://ui/card_face.gd") and face.drag_payload.is_empty(),"SHOP uses hand face without gameplay drag")
   var relic_offer=ui.view.shop.stock.filter(func(o):return o.kind=="relic")[0]
   var relic_button=ui.find_child("ShopOffer%d" % relic_offer.index,true,false)
   t.check(t.visible_text(relic_button).contains(relic_offer.rarity_name) and relic_offer.detail.begins_with(relic_offer.rarity_name+"遗物"),"RELIC shop displays rarity in both stock and details")
  if kind=="treasure":
   ui.game._install_special("negative_plate_lock_medium","special_2_a",2)
   ui.game.state.mana=0;ui.game.state.flask_mana=0;ui.render();await t.frames()
   t.check(ui.view.battle_rewards[0].available and not t.visible_text(ui.find_child("BattleRewards",true,false)).contains(ShopCopy.PLATE_SELF_BLOCK_REASON),"TREASURE UI locked player sees available free reward without shop payment warning")
  var offer=Queries.select(ui.view,"service")[0]
  var mana_before=ui.view.mana
  var stock=ui.view.shop.stock[offer.payload.index]
  var pickup=ui.game.Relics.TYPES[stock.type].modifiers.get("pickup_mana",0.0) if stock.kind=="relic" else 0.0
  var button=ui.candidate_buttons[offer.key]
  await Pointer.press(t,button)
  t.check(ui.view.mana==mana_before-offer.mana+pickup and not ui.candidate_buttons.has(offer.key),"SERVICE UI native purchase spends exact mana and removes offer")
  if kind=="shop": await dismiss_payment(t)
  await t.capture("ui-97-"+kind+".png")
  t.check(await t.click("service",{"op":"leave"}) and ui.view.phase=="map","SERVICE UI leaves without extra turns")
 await release_service(t)
 await payment_dialogues(t)
 ui.restart(42,true,"equipment");await t.frames()
 var single=ui.view.bodies.filter(func(body):return body.id=="wrist")[0].equipment[0].id
 var detail=await t.inspect_body("wrist",single)
 var text=t.visible_text(detail)
 t.check(text.contains("耐久 3.2 / 8") and text.contains("紧度 1档"),"BODY UI equipment keeps explicit basic labels")
 # An unavailable manual release keeps its key gray over the exact reason (ui/battle/restraint_detail.gd).
 var blocked=Queries.find(ui.view,"manual",{"target":single})
 var gray=detail.find_child("RestraintRelease",true,false) if detail!=null else null
 t.check(not blocked.valid and text.contains(blocked.reason) and gray!=null and gray.disabled,"BODY UI a piece a bare hand cannot release shows its gray key and exact reason")
 # A free-handed legal target exposes the same formal command.
 ui.restart(42,true,"equipment")
 ui.game.state.equipment=[];ui.game.add_fixture("thigh",4)
 ui.render();await t.frames()
 var target=ui.view.bodies.filter(func(b):return b.id=="thigh")[0].equipment[0].id
 var c=Queries.find(ui.view,"manual",{"target":target})
 detail=await t.inspect_body("thigh",target)
 var key=detail.find_child("RestraintRelease",true,false) if detail!=null else null
 t.check(c.valid and key!=null and not key.disabled,"BODY UI eligible manual command stays visible")
 if key!=null: await Pointer.press(t,key)
 t.check(ui.game._equipment(target).is_empty() and ui.view.energy==2,"BODY UI visible quick release pays and removes actual target")

static func dismiss_payment(t) -> void:
 var button=t.ui.find_child("ShopPaymentContinue",true,false)
 if button!=null: await Pointer.press(t,button)

static func payment_dialogues(t) -> void:
 var ui=t.ui
 ui.restart(42,true,"shop");ui.game.state.flask_mana=500;ui.render();await t.frames()
 await Pointer.press(t,ui.find_child("ShopPayment_flask",true,false))
 var offer=Queries.select(ui.view,"service").filter(func(c):return c.payload.get("op","")=="take" and c.payload.get("payment","")=="flask" and c.valid)[0]
 await Pointer.press(t,ui.candidate_buttons[offer.key])
 var body=ui.find_child("ShopkeeperSpeechText",true,false)
 t.check(ui.find_child("ShopPaymentPerformance",true,false)==null and ui.speech_group.visible and body.text==ShopCopy.FLASK_PAYMENT,"SHOP flask payment stays in the ordinary merchant dialogue bubble")
 ui.restart(42,true,"shop");await t.frames()
 var browse=Queries.select(ui.view,"service").filter(func(c):return c.payload.get("op","")=="take" and c.payload.get("payment","")=="self" and c.valid)[0]
 var before=ui.game.export_snapshot();ui.candidate_buttons[browse.key].mouse_entered.emit()
 t.check(ShopCopy.BROWSE.has(ui.find_child("ShopkeeperSpeechText",true,false).text) and ui.game.export_snapshot()==before,"SHOP hovering an affordable product plays read-only random browsing dialogue")
 ui.game.state.mana=0;ui.render();await t.frames()
 var poor=Queries.select(ui.view,"service").filter(func(c):return c.payload.get("op","")=="take" and c.payload.get("payment","")=="self")[0]
 before=ui.game.export_snapshot();ui.candidate_buttons[poor.key].mouse_entered.emit()
 t.check(ShopCopy.INSUFFICIENT_SELF_FREE.has(ui.find_child("ShopkeeperSpeechText",true,false).text) and ui.game.export_snapshot()==before,"SHOP insufficient self payment has free-upper-body dialogue without changing state")
 ui.game.add_fixture("wrist",4);ui.render();await t.frames()
 poor=Queries.select(ui.view,"service").filter(func(c):return c.payload.get("op","")=="take" and c.payload.get("payment","")=="self")[0]
 before=ui.game.export_snapshot();ui.candidate_buttons[poor.key].mouse_entered.emit()
 t.check(ShopCopy.INSUFFICIENT_SELF_BOUND.has(ui.find_child("ShopkeeperSpeechText",true,false).text) and ui.game.export_snapshot()==before,"SHOP insufficient self payment has restrained-upper-body dialogue without changing state")
 await Pointer.press(t,ui.find_child("ShopPayment_flask",true,false))
 var flask_poor=Queries.select(ui.view,"service").filter(func(c):return c.payload.get("op","")=="take" and c.payload.get("payment","")=="flask")[0]
 before=ui.game.export_snapshot();ui.candidate_buttons[flask_poor.key].mouse_entered.emit()
 t.check(ShopCopy.INSUFFICIENT_FLASK.has(ui.find_child("ShopkeeperSpeechText",true,false).text) and ui.game.export_snapshot()==before,"SHOP insufficient flask payment has its own ordinary merchant dialogue without changing state")
 ui.restart(42,true,"shop");await t.frames()
 var lock=ui.game._install_special("negative_plate_lock_medium","special_2_a",2);ui.render();await t.frames()
 var plate_offer=Queries.select(ui.view,"service").filter(func(c):return c.payload.get("op","")=="take" and c.payload.get("payment","")=="self")[0]
 before=ui.game.export_snapshot();ui.candidate_buttons[plate_offer.key].mouse_entered.emit()
 body=ui.find_child("ShopkeeperSpeechText",true,false)
 var payment_notice=ui.find_child("ShopPaymentNotice",true,false)
 t.check(not plate_offer.valid and ui.candidate_buttons[plate_offer.key].disabled and body.text==ShopCopy.PLATE_SELF_BROWSE[0] and payment_notice!=null and payment_notice.text==ShopCopy.PLATE_SELF_BLOCK_REASON and ui.game.export_snapshot()==before,"SHOP flat-lock product stays disabled with one payment-area explanation")
 t.check(t.visible_text(ui.find_child("RoomServicePanel",true,false)).count(ShopCopy.PLATE_SELF_BLOCK_REASON)==1 and not t.visible_text(ui.candidate_buttons[plate_offer.key].get_parent()).contains(ShopCopy.PLATE_SELF_BLOCK_REASON),"SHOP shared payment restriction is not repeated under individual goods")
 t.check(payment_notice.get_global_rect().end.y<=ui.candidate_buttons[plate_offer.key].get_global_rect().position.y,"SHOP payment notice fits above the card row: %s / %s" % [payment_notice.get_global_rect(),ui.candidate_buttons[plate_offer.key].get_global_rect()])
 await t.capture("ui-shop-shared-payment-note.png")
 await Pointer.press(t,ui.find_child("ShopPayment_flask",true,false));await t.frames()
 t.check(ui.find_child("ShopPaymentNotice",true,false)==null and ui.game.export_snapshot()==before,"SHOP switching payment removes obsolete notice without changing state")
 await Pointer.press(t,ui.find_child("ShopPayment_self",true,false));await t.frames()
 await Pointer.press(t,ui.find_child("ShopRemove",true,false));await t.frames()
 var service_notice=ui.find_child("ShopServicePaymentNotice",true,false)
 t.check(service_notice!=null and t.visible_text(service_notice.get_parent()).count(ShopCopy.PLATE_SELF_BLOCK_REASON)==1 and ui.game.export_snapshot()==before,"SHOP card-removal drawer shares one explanation without repeating it per card")
 await t.close_information()
 await Pointer.press(t,ui.find_child("ShopRelease",true,false))
 var release=Queries.find(ui.view,"service_release",{"op":"release","target":lock.id,"payment":"self"})
 await Pointer.press(t,ui.candidate_buttons[release.key])
 var scene=ui.view.shop.performance
 t.check(scene.method=="self" and ui.find_child("ShopPaymentPerformanceArt",true,false).texture.resource_path=="res://assets/art/shop-payment-self-v1.png" and ui.find_child("ShopPaymentPerformanceText",true,false).text==ShopCopy.PLATE_RELEASE_PERFORMANCES.self.text and ui.find_child("ShopPaymentContinue",true,false).text=="完成付款","SHOP flat-lock release keeps the supplied image and shows its dedicated payment copy")
 await dismiss_payment(t);await t.close_information()

static func release_service(t) -> void:
 var ui=t.ui
 ui.restart(42)
 ui.game=preload("res://tests/shop_release_cases.gd").shop()
 var root=ui.game._install_assembly("glove","long","fixture",2,2,{},"cross")
 root.components[1].locked=true
 var kept=ui.game.add_fixture("ankle",8)
 ui.render();await t.frames()
 var snapshot=ui.game.export_snapshot()
 await Pointer.press(t,ui.find_child("ShopRelease",true,false))
 t.check(ui.show_shop_service and ui.game.export_snapshot()==snapshot,"SHOP UI opening service consumes nothing")
 var panel=ui.find_child("InformationDrawer",true,false)
 var text=t.visible_text(panel)
 t.check(text.contains("复合处理15") and text.contains("开锁10") and text.contains("45魔力"),"SHOP UI displays complete quote and additive surcharges")
 await t.capture("ui-shop-release.png")
 var c=Queries.find(ui.view,"service_release",{"op":"release","target":root.id})
 await Pointer.press(t,ui.candidate_buttons[c.key])
 t.check(ui.view.mana==55 and ui.game.state.composites.is_empty() and ui.game._equipment(kept.id)==kept,"SHOP UI native click removes whole locked composite and preserves independent equipment")
 t.check(not ui.view.shop.release_jobs.any(func(job):return job.id==root.id),"SHOP UI purchased target disappears from updated jobs")
 var scene=ui.view.shop.performance
 var art=ui.find_child("ShopPaymentPerformanceArt",true,false)
 t.check(scene.method in ["sleeve","hand","foot"] and art!=null and art.texture.resource_path=="res://assets/art/shop-payment-%s-v1.png" % scene.method,"SHOP restrained release opens the matching supplied assisted-payment art")
 await dismiss_payment(t)
 await t.close_information()
 var remove=ui.find_child("ShopRemove",true,false)
 t.check(remove.text.contains("30魔力"),"REMOVE UI entry shows the current shared removal price")
 await Pointer.press(t,remove)
 var card=Queries.select(ui.view,"service_remove")[0]
 var deck=ui.view.deck_count
 t.check(ui.candidate_buttons[card.key].get_script()==preload("res://ui/card_face.gd"),"REMOVE service uses selectable hand card face")
 await Pointer.press(t,ui.candidate_buttons[card.key]);await dismiss_payment(t);await t.close_information()
 t.check(ui.view.deck_count==deck-1 and ui.find_child("ShopRemove",true,false).disabled and ui.game.state.shop_removals==1 and ui.view.shop.remove_price==50,"SHOP UI actual removal advances future price while marking the local service used")
 ui.game.state.mana=19;ui.render();await t.frames()
 await Pointer.press(t,ui.find_child("ShopRelease",true,false))
 c=Queries.find(ui.view,"service_release",{"op":"release","target":kept.id})
 var low_before=ui.game.export_snapshot();ui.candidate_buttons[c.key].mouse_entered.emit()
 t.check(ShopCopy.INSUFFICIENT_SELF_FREE.has(ui.find_child("ShopkeeperSpeechText",true,false).text) and ui.game.export_snapshot()==low_before,"SHOP disabled release plays the matching insufficient-payment dialogue")
 t.check(not c.valid and ui.candidate_buttons[c.key].disabled and t.visible_text(ui.find_child("InformationDrawer",true,false)).contains(c.reason),"SHOP UI insufficient balance visibly explains disabled removal")
 await t.close_information()
 await t.capture("ui-shop-low-mana.png")
 ui.game.state.mana=20;ui.render();await t.frames()
 await Pointer.press(t,ui.find_child("ShopRelease",true,false))
 c=Queries.find(ui.view,"service_release",{"op":"release","target":kept.id})
 await Pointer.press(t,ui.candidate_buttons[c.key])
 await dismiss_payment(t)
 t.check(t.visible_text(ui.find_child("InformationDrawer",true,false)).contains("当前全身自由"),"SHOP UI empty list after final removal")
 await t.close_information()
 var shop=ui.find_child("RoomServicePanel",true,false)
 var rect=shop.get_global_rect()
 t.check(rect.end.y<=ui.get_viewport_rect().size.y and rect.size.y>600,"SHOP UI shop stays inside desktop viewport")
 t.root.size=Vector2i(1280,720);await t.frames()
 check_stock_layout(t)
 await Pointer.press(t,ui.find_child("ShopRelease",true,false))
 t.check(ui.show_shop_service,"SHOP UI service remains clickable at 1280 by 720")
 await t.close_information()
 await t.capture("ui-shop-1280.png")
 t.root.size=Vector2i(1600,900);await t.frames()

static func check_stock_layout(t) -> void:
 var ui=t.ui
 var shop=ui.find_child("RoomServicePanel",true,false)
 var rectangles=[]
 t.check(ui.view.shop.stock.size()==12,"SHOP UI displays all twelve frozen offers")
 for offer in ui.view.shop.stock:
  var button=ui.find_child("ShopOffer%d" % offer.index,true,false)
  if offer.kind in ["card","relic"]:
   var rarity=ui.game.Cards.Rules.SPECS[offer.type].rarity if offer.kind=="card" else ui.game.Relics.TYPES[offer.type].rarity
   var prices=ui.game.Services.Data.CARD_PRICES if offer.kind=="card" else ui.game.Services.Data.RELIC_PRICES
   var price_nodes=button.get_parent().get_children() if offer.kind=="card" else button.get_children()
   t.check(offer.price==prices[rarity] and price_nodes.any(func(node):return node is Label and node.text==("售罄" if offer.taken else ui.game.number(offer.price)+" 魔力")),"SHOP UI printed price matches product rarity and frozen offer")
  var rect=button.get_global_rect()
  if offer.kind=="card":
   var price=ui.find_child("ShopPrice%d" % offer.index,true,false)
   var price_rect=price.get_global_rect()
   t.check(button.size.x>162 and button.size.x<=194 and button.size.y<=310 and button.size.x==roundf(button.size.y*5.0/8.0) and price.horizontal_alignment==HORIZONTAL_ALIGNMENT_CENTER and absf(price_rect.get_center().x-rect.get_center().x)<1 and price_rect.position.y>rect.end.y,"SHOP portrait card and price share a center with a clear vertical gap")
   var tag=price.get_parent().get_node_or_null("ShopPriceTag")
   t.check(tag!=null and tag.get_global_rect().encloses(price_rect) and tag.get_global_rect().position.y>=rect.end.y,"SHOP price sits on its tag hanging from the shelf under the card")
  t.check(button.is_visible_in_tree() and shop.get_global_rect().encloses(rect) and ui.get_viewport_rect().encloses(rect),"SHOP UI every product remains inside shop and viewport: "+str(offer.index))
  t.check(rectangles.all(func(other):return not other.intersects(rect)),"SHOP UI product hit areas never overlap: "+str(offer.index))
  rectangles.append(rect)

static func shop_presentation(t) -> void:
 var ui=t.ui
 var snapshot=ui.game.export_snapshot()
 var bubble=ui.find_child("ShopkeeperSpeech",true,false)
 var deadline=ui.speech_deadline
 t.check(bubble!=null and bubble.is_visible_in_tree() and deadline>Time.get_ticks_msec() and deadline<=Time.get_ticks_msec()+5000,"SHOP greeting starts with a five-second lifetime")
 await t.mouse_button(Vector2(650,60),MOUSE_BUTTON_RIGHT,true);await t.mouse_button(Vector2(650,60),MOUSE_BUTTON_RIGHT,false)
 ui.render();await t.frames()
 t.check(ui.speech_group.is_visible_in_tree() and ui.speech_deadline==deadline,"SHOP right click and repaint preserve original greeting deadline")
 await t.create_timer(maxf(0.01,(deadline-Time.get_ticks_msec())/1000.0+0.1)).timeout
 t.check(not ui.speech_group.visible and ui.speech_deadline==0 and ui.game.export_snapshot()==snapshot,"SHOP greeting expires naturally without changing gameplay")
 await Pointer.press(t,ui.find_child("ShopSidebarToggle",true,false))
 t.check(ui.shop_sidebar_open and ui.find_child("BodyEquipmentPanel",true,false)!=null and ui.find_child("MainMana",true,false)!=null,"SHOP sidebar can expand to inspect body and resources")
 t.check(ui.find_children("ManaFlask","",true,false).size()==1,"SHOP expanding sidebar keeps one functional flask")
 check_stock_layout(t)
 t.root.size=Vector2i(1280,720);await t.frames()
 check_stock_layout(t)
 await t.capture("ui-shop-sidebar.png")
 var dock=ui.find_child("BodyEquipmentPanel",true,false)
 t.check(dock.find_children("BodyBadge_*","Button",true,false).size()==4 and not dock.get_node("Canvas/BodyPlus").visible and String(ui.body_buttons.wrist.name)=="BodyBadge_"+ui._body_region_for("wrist"),"SHOP off-battle dock keeps its four region badges and no + entry")
 # The page's own keys stand under the dim layer of a look: a press on one closes it and moves no mana.
 for name in ["FlaskDeposit","ShopSidebarToggle"]:
  await t.look_body()
  var under=ui.find_child(name,true,false)
  var dim=ui.layout.get_node_or_null("BattleFilter")
  if under==null or dim==null:
   t.check(false,"SHOP the look at what is worn dims the page over its key: "+name)
   continue
  var top=under
  while top.get_parent()!=ui.layout: top=top.get_parent()
  var dimmed=top.z_index<dim.z_index
  await Pointer.press(t,under)
  t.check(dimmed and ui.shop_sidebar_open and ui.find_child("RestraintPicker",true,false)==null and ui.game.export_snapshot()==snapshot,"SHOP a press on the page under the dim layer only closes the look at what is worn: "+name)
 await Pointer.press(t,ui.find_child("ShopSidebarToggle",true,false))
 t.check(not ui.shop_sidebar_open and ui.find_child("BodyEquipmentPanel",true,false)==null,"SHOP edge toggle collapses sidebar")
 await Pointer.press(t,ui.find_child("ShopPayment_flask",true,false))
 t.check(ui.shop_payment=="flask" and not ui.find_child("ShopkeeperSpeech",true,false).visible and ui.game.export_snapshot()==snapshot,"SHOP sidebar and payment toggles cannot revive dismissed speech or alter game state")
 await Pointer.press(t,ui.find_child("ShopPayment_self",true,false))
 t.root.size=Vector2i(1600,900);await t.frames()

static func m_donalds(t) -> void:
 var ui=t.ui
 ui.restart(42);ui.game=Cases.m_donalds_shop()
 t.check(ui.game!=null,"M UI actual shop fixture contains the exclusive relic")
 if ui.game==null: return
 ui.game.state.mana=40;ui.game.state.flask_mana=70;ui.shop_payment="self";ui.render();await t.frames()
 var offer=ui.view.shop.stock.filter(func(row):return row.type=="m_donalds")[0]
 var button=ui.find_child("ShopOffer%d" % offer.index,true,false)
 t.check(button.disabled and t.visible_text(button).contains("仅可使用魔瓶购买") and t.visible_text(button).contains("70 魔瓶魔力") and t.visible_text(button).contains("罕见"),"M UI self selection displays exact restriction and bottle price on the product")
 await Pointer.press(t,ui.find_child("ShopPayment_flask",true,false))
 t.check(not ui.find_child("ShopOffer%d" % offer.index,true,false).disabled,"M UI switching to bottle enables the actual purchase button")
 await Pointer.press(t,ui.find_child("ShopOffer%d" % offer.index,true,false))
 t.check(ui.view.mana==110 and ui.view.mana_max==110 and ui.view.mana_flask.mana==0 and ui.find_child("RelicShortcut_m_donalds",true,false)!=null,"M UI purchase refreshes actual maximum, full mana, bottle and owned icon")
 t.check(ui.find_child("ShopOffer%d" % offer.index,true,false).disabled and t.visible_text(ui.find_child("ShopOffer%d" % offer.index,true,false)).contains("售罄"),"M UI purchased relic is visibly sold out")
 await t.capture("ui-m-donalds.png")
 ui.restart(42);await t.frames()

# The flask (ui/mana_flask.gd) sits at full size inside the shop's flask payment capsule, which
# prints its balance once: the flask's own balance label is not built here, nor is the bottle of the
# battle scene, which shows the mana to spend and not the stock: the capsules name both amounts in words.
# Both transfer buttons exist, show, keep at least 60x31 inside the capsule and sit centred between its top and foot.
static func flask_in_capsule(ui) -> bool:
 var flask=ui.find_child("ManaFlask",true,false)
 var capsule=ui.find_child("ShopWallet_flask",true,false)
 if flask==null or capsule==null: return false
 var frame=capsule.get_global_rect()
 var room=frame.grow(0.5)
 var buttons=["FlaskDeposit","FlaskWithdraw"].map(func(name):return ui.find_child(name,true,false))
 return flask.scale==Vector2.ONE and room.encloses(flask.get_global_rect()) and ui.find_child("FlaskManaValue",true,false)==null and not flask.has_method("layers") and ui.find_child("ShopPayment_self",true,false).text=="自身魔力 "+ui.game.number(ui.view.mana) and ui.find_child("ShopPayment_flask",true,false).text=="魔瓶魔力 "+ui.game.number(ui.view.mana_flask.mana) and buttons.all(func(b):return b!=null and b.is_visible_in_tree() and b.size.x>=60 and b.size.y>=31 and room.encloses(b.get_global_rect()) and absf((b.get_global_rect().position.y-frame.position.y)-(frame.end.y-b.get_global_rect().end.y))<=1.0)

# Every tool the shop stocks (data/room_services.gd::TOOLS) has hand-drawn art, drawn through the
# one glyph entry (ui/shop_glyph.gd) the shop, inventory, rewards, status bar and relic icons share;
# a symbol without art (the return seal's scroll) still draws its fallback.
static func shop_tool_art(t) -> void:
 var tools=preload("res://data/room_services.gd").TOOLS
 var glyph_script=preload("res://ui/shop_glyph.gd")
 # Read as a Script resource: a missing table reads red here instead of failing to compile.
 var art=(load("res://ui/shop_glyph.gd") as Script).get_script_constant_map().get("TOOL_ART",{})
 var missing=tools.filter(func(id):return not ResourceLoader.exists("res://assets/ui/shop/tool-%s.svg" % id) or not art.has(id) or art[id]==null or art[id].resource_path!="res://assets/ui/shop/tool-%s.svg" % id)
 t.check(tools.size()==10 and missing.is_empty() and art.size()==tools.size(),"SHOP shop_tool_art each of the ten stocked tools has its own drawn art in the shared glyph entry: missing="+str(missing))
 var fallback=glyph_script.new();fallback.kind="tool";fallback.symbol="return_scroll"
 t.check(not art.has(fallback.symbol),"SHOP shop_tool_art a symbol without art keeps the drawn fallback")
 fallback.free()
 var shop=t.ui.find_child("RoomServicePanel",true,false)
 var drawn=[] if shop==null else shop.find_children("*","Control",true,false).filter(func(node):return node.get_script()==glyph_script and node.kind=="tool")
 t.check(not drawn.is_empty() and drawn.all(func(node):return art.has(node.symbol)),"SHOP shop_tool_art the shop's tool slots draw that art")

# Shop page layout (ui/shop_screen.gd) after a real map entry: every button, text and product keeps
# its own rect inside the panel; the merchant portrait is whole at its own ratio with nothing on it
# but the sidebar toggle; decor never takes the pointer; the flask sits in its payment capsule; the
# chosen payment capsule is outlined in accent.focus; continue is the solid primary button; and the
# sidebar's two states keep the toggle on its edge without half a window frame beside the dock.
# Nearest counterexamples and boundaries in the same pass: long English and Japanese goods names,
# three-digit prices, the payment notice in Chinese, English and Japanese, everything sold out and
# 1280x720.
static func shop_page_layout(t) -> void:
 var ui=t.ui
 ui.restart(42)
 Cases.arrive(ui.game,"shop");ui.render();await t.frames()
 var id=ui.game.room_data(ui.game.state.room).next.filter(func(next):return ui.game.room_data(next).kind=="shop")[0]
 t.check(await t.click("depart",{"room":id}),"SHOP shop_page_layout real departure toward the shop")
 while ui.view.phase=="travel": t.check(await t.click("travel_step"),"SHOP shop_page_layout real travel step into the shop")
 t.check(ui.view.phase=="shop","SHOP shop_page_layout real entry reaches the shop page")
 if ui.view.phase!="shop": return
 ui.game.state.mana=40.0;ui.game.state.flask_mana=0.0;ui.render();await t.frames()
 await _layout_clear(t,"plain page")
 var accent=ui.Palette.color(&"accent.focus")
 var chosen=ui.find_child("ShopWallet_self",true,false);var other=ui.find_child("ShopWallet_flask",true,false)
 t.check(chosen!=null and other!=null and chosen.get_theme_stylebox("panel").border_color==accent and other.get_theme_stylebox("panel").border_color!=accent and flask_in_capsule(ui),"SHOP shop_page_layout chosen payment capsule carries the focus outline and the flask sits in its capsule")
 var leave=ui.find_child("ShopLeave",true,false)
 t.check(leave!=null and leave.get_theme_stylebox("normal").bg_color==ui.Palette.color(&"accent.primary") and leave.get_theme_color("font_color")==ui.Palette.color(&"text.on_accent"),"SHOP shop_page_layout continue is the solid primary button")
 # Boundaries: long translated relic names and three-digit prices in English and Japanese.
 var stock=ui.game.room_data(ui.game.state.room).stock
 var relics=range(stock.size()).filter(func(i):return stock[i].kind=="relic")
 var tools=range(stock.size()).filter(func(i):return stock[i].kind=="tool")
 var cards=range(stock.size()).filter(func(i):return stock[i].kind=="card")
 stock[relics[0]].type="kings_gift_revised";stock[relics[1]].type="casting_manual"
 stock[tools[0]].price=150.0;stock[cards[0]].price=120.0;stock[relics[2]].price=999.0
 for locale in ["en_US","ja_JP"]:
  ui.localization.set_locale(locale);ui.render();await t.frames()
  var long_name=ui.find_child("ShopOffer%d" % relics[0 if locale=="en_US" else 1],true,false)
  var label=null if long_name==null else long_name.find_child("ShopGoodsName",true,false)
  t.check(label!=null and label.get_theme_font_size("font_size")==13 and label.get_line_count()<=2 and label.text_overrun_behavior==TextServer.OVERRUN_NO_TRIMMING and label.text==ui.localization.display(ui.view.shop.stock.filter(func(o):return o.index==relics[0 if locale=="en_US" else 1])[0].name),"SHOP shop_page_layout a long "+locale+" goods name drops to 13 px over at most two lines, uncut")
  await _layout_clear(t,"long names and three-digit prices "+locale)
  t.root.size=Vector2i(1280,720);await t.frames()
  await _layout_clear(t,"long names at 1280x720 "+locale)
  t.root.size=Vector2i(1600,900);await t.frames()
 ui.localization.set_locale("zh_CN");ui.render();await t.frames()
 var short=ui.find_child("ShopOffer%d" % tools[1],true,false)
 var short_label=null if short==null else short.find_child("ShopGoodsName",true,false)
 t.check(short_label!=null and short_label.get_theme_font_size("font_size")==16 and short_label.get_line_count()==1,"SHOP shop_page_layout a short goods name keeps 16 px on one line")
 # Boundary: the payment notice between the feedback entry and the capsules, in all three languages.
 ui.game._install_special("negative_plate_lock_medium","special_2_a",2)
 for locale in ["zh_CN","en_US","ja_JP"]:
  ui.localization.set_locale(locale);ui.render();await t.frames()
  var notice=ui.find_child("ShopPaymentNotice",true,false)
  t.check(notice!=null and notice.get_line_count()<=2,"SHOP shop_page_layout "+locale+" payment notice keeps to two lines: lines="+("none" if notice==null else str(notice.get_line_count())))
  await _layout_clear(t,"payment notice "+locale)
 ui.localization.set_locale("zh_CN");ui.render();await t.frames()
 # Boundary: everything sold out, also at 1280x720 and in English, whose sold-out mark is the
 # longest price text, and in Japanese.
 for offer in stock: offer.taken=true
 ui.render();await t.frames()
 var sold_problems=await layout_problems(t)
 t.check(ui.view.shop.stock.all(func(o):return o.taken) and sold_problems.is_empty(),"SHOP shop_page_layout all sold out: "+str(sold_problems))
 t.root.size=Vector2i(1280,720);await t.frames()
 await _layout_clear(t,"all sold out at 1280x720")
 t.root.size=Vector2i(1600,900);await t.frames()
 ui.localization.set_locale("en_US");ui.render();await t.frames()
 await _layout_clear(t,"all sold out in en_US")
 ui.localization.set_locale("ja_JP");ui.render();await t.frames()
 await _layout_clear(t,"all sold out in ja_JP")
 ui.localization.set_locale("zh_CN");ui.render();await t.frames()
 # Sidebar: the toggle keeps the column's edge in both states; open, no half window frame, sign or shop
 # name shows beside the dock.
 var toggle=ui.find_child("ShopSidebarToggle",true,false)
 var frame=ui.find_child("ShopWindowFrame",true,false)
 var closed_rect=Rect2() if toggle==null else toggle.get_global_rect()
 t.check(toggle!=null and frame!=null and frame.is_visible_in_tree() and absf(closed_rect.get_center().x-frame.get_global_rect().end.x)<=24,"SHOP shop_page_layout closed sidebar toggle sits on the window frame's edge")
 if toggle==null: return
 await Pointer.press(t,toggle)
 var dock=ui.find_child("BodyEquipmentPanel",true,false)
 frame=ui.find_child("ShopWindowFrame",true,false)
 var dock_rect=Rect2() if dock==null else dock.get_global_rect()
 var shop=ui.find_child("RoomServicePanel",true,false)
 var beside=[frame,null if shop==null else shop.find_child("ShopSign",true,false),null if shop==null else _sign_title(shop)]
 var half=beside.filter(func(node):return node!=null and node.is_visible_in_tree() and not dock_rect.encloses(node.get_global_rect())).map(func(node):return String(node.name))
 t.check(ui.shop_sidebar_open and dock!=null and half.is_empty() and ui.find_child("ShopSidebarToggle",true,false).get_global_rect()==closed_rect,"SHOP shop_page_layout open sidebar shows no half window frame or sign beside the dock and keeps the toggle in place: "+str(half))
 t.check(flask_in_capsule(ui),"SHOP shop_page_layout open sidebar keeps the flask in its payment capsule")
 await Pointer.press(t,ui.find_child("ShopSidebarToggle",true,false))
 t.check(not ui.shop_sidebar_open and ui.find_child("ShopWindowFrame",true,false)!=null and ui.find_child("ShopWindowFrame",true,false).is_visible_in_tree(),"SHOP shop_page_layout closing the sidebar brings the framed merchant back")
 ui.restart(42);await t.frames()

# A goods slot's spotlight stays dim at rest, reaches full alpha under the real pointer or real
# keyboard focus, and stays lit while either of the two still holds the slot: read the art's own
# modulate, never ui/shop_screen.gd::_light. The balance makes the first tool buyable, so its slot
# takes keyboard focus.
static func shop_spotlight(t) -> void:
 var ui=t.ui
 ui.restart(42,true,"shop");ui.game.state.mana=1000.0;ui.render();await t.frames()
 var offers=ui.view.shop.stock.filter(func(o):return o.kind=="tool" and not o.taken)
 var slot: Button=null
 if not offers.is_empty(): slot=ui.find_child("ShopOffer%d" % offers[0].index,true,false) as Button
 var spot: Control=null
 if slot!=null: spot=slot.find_child("ShopSpot",true,false) as Control
 var leave_focus=ui.find_child("ShopLeave",true,false) as Button
 t.check(spot!=null and not slot.disabled and leave_focus!=null,"SHOP shop_spotlight a buyable goods slot carries its spotlight art")
 if spot==null or leave_focus==null: return
 await t.move_mouse(Vector2(4,896))
 var dim=spot.modulate.a
 await t.move_mouse(slot.get_global_rect().get_center())
 var hovered=spot.modulate.a
 await t.move_mouse(Vector2(4,896))
 var cleared=spot.modulate.a
 slot.grab_focus();await t.frames()
 var focused=spot.modulate.a
 leave_focus.grab_focus();await t.frames()
 var blurred=spot.modulate.a
 # The pointer rests on the slot while the focus comes and goes.
 await t.move_mouse(slot.get_global_rect().get_center())
 slot.grab_focus();await t.frames()
 leave_focus.grab_focus();await t.frames()
 var held=spot.modulate.a
 # The focus rests on the slot while the pointer comes and goes.
 await t.move_mouse(Vector2(4,896))
 slot.grab_focus();await t.frames()
 await t.move_mouse(slot.get_global_rect().get_center())
 await t.move_mouse(Vector2(4,896))
 var kept=spot.modulate.a
 t.check(slot.has_focus() and is_equal_approx(kept,1.0) and spot.is_visible_in_tree() and spot.get("texture")!=null,"SHOP shop_spotlight the pointer leaving a focused goods slot keeps its light at 1.0 with the spotlight art on screen (visible and textured): focus=%s light=%.2f visible=%s texture=%s" % [str(slot.has_focus()),kept,str(spot.is_visible_in_tree()),str(spot.get("texture"))])
 t.check(is_equal_approx(dim,0.6) and is_equal_approx(cleared,0.6) and is_equal_approx(blurred,0.6) and is_equal_approx(hovered,1.0) and is_equal_approx(focused,1.0) and is_equal_approx(held,1.0),"SHOP shop_spotlight goods spotlight reads 0.6 at rest and 1.0 under the pointer or keyboard focus: rest=%.2f hover=%.2f left=%.2f focus=%.2f blur=%.2f held=%.2f" % [dim,hovered,cleared,focused,blurred,held])
 await t.move_mouse(Vector2(4,896))
 ui.restart(42);await t.frames()

# One layout_problems pass asserted as a shop_page_layout check named `label`.
static func _layout_clear(t, label: String) -> void:
 var problems=await layout_problems(t)
 t.check(problems.is_empty(),"SHOP shop_page_layout "+label+": "+str(problems))

# Every visible button, text and product of the shop page (card face internals and the speech text
# excluded; a goods slot's own texts checked inside its slot), plus the flask transfer buttons, the
# feedback entry and the sidebar toggle: the four named controls must exist (a missing one is a
# problem), and every item sits inside the panel and stays pairwise clear; every price inside its tag
# between the end dots and the shop name clear of the sign's star; the portrait whole at its own
# ratio with nothing but the toggle on it; decor ignoring the mouse, and the pointer at each button's
# centre reaching that button.
static func layout_problems(t) -> Array:
 var ui=t.ui
 var shop=ui.find_child("RoomServicePanel",true,false)
 if shop==null: return ["no shop panel"]
 var problems=[]
 var panel=shop.get_global_rect()
 var items=[];var slots=[]
 for node in shop.find_children("*","Control",true,false):
  if not node.is_visible_in_tree() or _has_ancestor(node,shop,func(at):return at.get_script()==CardFaceScript or at.name=="ShopkeeperSpeech"): continue
  if node.name=="ShopkeeperSpeech": items.append(node)
  elif node is Button:
   items.append(node)
   if String(node.name).begins_with("ShopOffer") and node.get_script()!=CardFaceScript: slots.append(node)
  elif node is Label and not _has_ancestor(node,shop,func(at):return at is Button): items.append(node)
 for name in ["OpenFeedback","ShopSidebarToggle","FlaskDeposit","FlaskWithdraw"]:
  var extra=ui.find_child(name,true,false)
  if extra==null: problems.append("missing "+name)
  elif extra.is_visible_in_tree(): items.append(extra)
 for i in items.size():
  var a=items[i].get_global_rect()
  if not panel.encloses(a): problems.append("outside "+String(items[i].name)+str(a))
  for j in range(i+1,items.size()):
   if a.intersects(items[j].get_global_rect()): problems.append("overlap "+String(items[i].name)+"/"+String(items[j].name))
 for slot in slots:
  var inner=slot.find_children("*","Label",true,false).filter(func(l):return l.is_visible_in_tree())
  var box=slot.get_global_rect()
  for i in inner.size():
   var a=inner[i].get_global_rect()
   if not box.encloses(a): problems.append("slot text outside "+String(slot.name)+"/"+String(inner[i].name)+str(a))
   for j in range(i+1,inner.size()):
    if a.intersects(inner[j].get_global_rect()): problems.append("slot overlap "+String(slot.name)+"/"+String(inner[i].name)+"/"+String(inner[j].name))
 # The tag art keeps 15 of its 132 px at each end for a dot; the price text stays between them.
 for price in shop.find_children("ShopPrice*","Label",true,false)+shop.find_children("ShopGoodsPrice","Label",true,false):
  if not price.is_visible_in_tree(): continue
  var tag=price.get_parent().get_node_or_null("ShopPriceTag")
  var tag_rect=Rect2() if tag==null else tag.get_global_rect()
  var span=tag_rect.grow_individual(-tag_rect.size.x*15.0/132.0,0,-tag_rect.size.x*15.0/132.0,0)
  if tag==null or not span.encloses(price.get_global_rect()) or _text_width(price)>price.get_global_rect().size.x+0.5: problems.append("price off its tag "+String(price.name)+" "+price.text)
 # The sign art carries a star from x 304 of its 340 px; the shop name ends before it.
 var sign=shop.find_child("ShopSign",true,false);var title=_sign_title(shop)
 if sign!=null and sign.is_visible_in_tree():
  var star=sign.get_global_rect().position.x+sign.get_global_rect().size.x*304.0/340.0
  if title==null or title.get_global_rect().end.x>star or _text_width(title)>title.get_global_rect().size.x+0.5: problems.append("shop name on the sign star "+("none" if title==null else title.text))
 var portrait=ui.find_child("ShopkeeperPortrait",true,false)
 if portrait==null or portrait.texture==null: problems.append("no portrait")
 elif portrait.is_visible_in_tree():
  var rect=portrait.get_global_rect();var art=portrait.texture.get_size()
  if portrait.stretch_mode!=TextureRect.STRETCH_KEEP_ASPECT_CENTERED or absf(portrait.size.x/portrait.size.y-art.x/art.y)>0.005 or portrait.size.x<336: problems.append("portrait not whole at its ratio "+str(portrait.size))
  for item in items:
   if item.name!="ShopSidebarToggle" and item.get_global_rect().intersects(rect): problems.append("on portrait "+String(item.name))
 var decor=[]
 for name in ["ShopScenery","ShopSign","ShopWindowFrame","ShopNameplate","ShopWallet_self","ShopWallet_flask"]:
  var node=shop.find_child(name,true,false)
  if node==null: problems.append("missing decor "+name)
  else: decor.append(node)
 for pattern in ["ShopPriceTag*","ShopSpot*","ShopColumn*"]: decor.append_array(shop.find_children(pattern,"Control",true,false))
 for node in decor:
  if node.mouse_filter!=Control.MOUSE_FILTER_IGNORE: problems.append("decor takes the mouse "+String(node.name))
 var scenery=shop.find_child("ShopScenery",true,false)
 var valance=Rect2() if scenery==null or scenery.get("valance")==null else scenery.valance
 if valance.has_area():
  var band=Rect2(panel.position+valance.position,valance.size)
  for item in items:
   if item.get_global_rect().intersects(band): problems.append("under valance "+String(item.name))
 elif scenery!=null: problems.append("no valance band")
 for item in items:
  if not item is Button: continue
  await t.move_mouse(item.get_global_rect().get_center())
  var hovered=ui.get_viewport().gui_get_hovered_control()
  if hovered==null or not (hovered==item or item.is_ancestor_of(hovered)): problems.append("pointer misses "+String(item.name)+" -> "+(String(hovered.name) if hovered!=null else "none"))
 await t.move_mouse(Vector2(4,896))
 return problems

# The shop name is the one label laid inside the sign's rect.
static func _sign_title(shop: Control) -> Label:
 var sign=shop.find_child("ShopSign",true,false)
 if sign==null: return null
 for node in shop.find_children("*","Label",true,false):
  if sign.get_global_rect().encloses(node.get_global_rect()): return node
 return null

static func _text_width(label: Label) -> float:
 return label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x

# Whether an ancestor of `node` below `stop` passes `test`.
static func _has_ancestor(node: Node, stop: Node, test: Callable) -> bool:
 var at=node.get_parent()
 while at!=null and at!=stop:
  if test.call(at): return true
  at=at.get_parent()
 return false
