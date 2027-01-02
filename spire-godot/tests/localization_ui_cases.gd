extends RefCounted
const Navigation=preload("res://tests/interface_ui_cases.gd")
const Settings=preload("res://ui/display_settings.gd")
const Queries=preload("res://ui/target_queries.gd")
const Palette=preload("res://ui/visual_theme.gd")
const Enemies=preload("res://data/enemies.gd")
const ShopScreen=preload("res://ui/shop_screen.gd")
const Catalogs=preload("res://tests/localization_cases.gd")
const BattleMetrics=preload("res://ui/battle/battle_metrics.gd")

static func choose(t, locale: String) -> void:
 var picker=t.ui.find_child("LanguageSelection",true,false)
 t.check(picker!=null,"LOCALE UI language selector exists below the home title")
 if picker==null: return
 var index=t.ui.localization.LOCALES.find(locale)
 picker.select(index);picker.item_selected.emit(index)
 await t.frames()
 check_font(t)

static func check_font(t) -> void:
 var font=t.ui.theme.default_font
 t.check(font is FontFile and font.resource_path=="res://assets/fonts/NotoSansCJKsc-Regular.otf","LOCALE UI uses the bundled font after startup and language changes")
 var title=t.ui.find_child("HomeTitle",true,false)
 if title!=null: t.check(title.get_theme_font("font")==font,"LOCALE real title inherits the bundled font")

static func chinese_runs(text: String) -> Array:
 var regex=RegEx.new();regex.compile(r"[\x{3400}-\x{9fff}]+")
 return regex.search_all(text).map(func(hit):return hit.get_string())

# Whether a translated text still holds Chinese. Japanese shares most characters, so there only the glyphs
# it never writes tell.
static func left_in_chinese(text: String, locale: String) -> bool:
 return RegEx.create_from_string(Catalogs.SIMPLIFIED).search(text)!=null if locale=="ja_JP" else not chinese_runs(text).is_empty()

static func run(t) -> void:
 var ui=t.ui
 ui.restart(42);await t.frames()
 ui.game.state.mana=23.456
 var mana_snapshot=ui.game.export_snapshot()
 ui.render();await t.frames()
 var meter=ui.find_child("HeroManaValue",true,false)
 t.check(meter!=null and meter.text.begins_with("23.5/") and ui.game.state==mana_snapshot,"LOCALE UI resource meter rounds the label while preserving exact mana and state")
 ui.options_tab="display"
 ui._return_home();await t.frames()
 check_font(t)
 var before=ui.game.export_snapshot()
 var facts=ui.view.display_facts.duplicate(true)
 var picker=ui.find_child("LanguageSelection",true,false)
 t.check(picker.item_count==3 and picker.get_item_text(1)=="English" and picker.get_item_text(2)=="日本語","LOCALE UI lists the finished Japanese pack")
 await choose(t,"en_US")
 t.check(ui.localization.locale=="en_US" and ui.find_child("HomeTitle",true,false).text=="Bound Spire","LOCALE UI selects the completed English catalog")
 t.check(ui.find_child("HomeCursedPlateMasochist",true,false).text=="Masochist Mode","LOCALE new-game mode reads a semantic message instead of fragment translation")
 await Navigation.press(t,"HomeOptions")
 t.check(ui.find_child("DisplayMode",true,false).get_item_text(0)=="Windowed","LOCALE UI translates registered setting options")
 var home_remains=chinese_runs(t.visible_text(ui.layout))
 t.check(home_remains.is_empty(),"LOCALE English home and settings contain no Chinese display fragments: "+str(home_remains.slice(0,12)))
 await t.capture("ui-english-settings.png")
 await choose(t,"ja_JP")
 t.check(ui.localization.locale=="ja_JP" and ui.display_settings.locale=="ja_JP" and ui.find_child("HomeTitle",true,false).text=="緊縛の尖塔","LOCALE UI real language selection uses the completed Japanese catalog")
 t.check(ui.find_child("HomeNewGame",true,false).text=="ニューゲーム" and ui.find_child("SettingsTab_audio",true,false).text=="サウンド","LOCALE Japanese home and settings use authored copy")
 await t.capture("ui-japanese-settings.png")
 t.check(ui.game.export_snapshot()==before and ui.view.display_facts==facts,"LOCALE UI switching keeps game state, facts, RNG and version unchanged")
 var panel=ui.find_child("InformationDrawer",true,false)
 var settings_scroll=ui.find_child("DisplayOptionsScroll",true,false)
 var final_setting=ui.find_child("RestraintChangeShow",true,false)
 settings_scroll.ensure_control_visible(final_setting);await t.frames()
 t.check(panel.get_global_rect().encloses(final_setting.get_global_rect()) and settings_scroll.get_global_rect().encloses(final_setting.get_global_rect()),"LOCALE UI final display setting remains fully reachable by scrolling inside the window")
 settings_scroll.scroll_vertical=0;await t.frames()
 t.check(ui.find_child("LanguageSelection",true,false).get_parent()==ui.find_child("GameHome",true,false) and not settings_scroll.is_ancestor_of(ui.find_child("LanguageSelection",true,false)),"LOCALE UI keeps the single language selector on the homepage instead of duplicating it in display settings")
 # In-memory pseudo copy proves that wired controls actually read the resource.
 var sample={"schema_version":1,"locale":"ja_JP","messages":{
  "ui.home.title":{"source":"紧缚尖塔","text":"[TEST TITLE]"},
  "ui.settings.music_volume":{"source":"音乐音量 · {percent}%","text":"{percent}% [TEST VOLUME]"}
 }}
 t.check(ui.localization.install_translation("ja_JP",sample),"LOCALE UI isolated pseudo catalog loads without changing shipped Japanese file")
 ui.render(ui.view);await t.frames()
 t.check(ui.find_child("HomeTitle",true,false).text=="[TEST TITLE]","LOCALE UI static caption uses selected language resource")
 await Navigation.press(t,"SettingsTab_audio")
 var volume=ui.find_child("CardMusicVolume",true,false)
 var old_volume=volume.value
 volume.value=37;await t.frames()
 t.check(ui.find_child("CardMusicVolumeLabel",true,false).text=="37% [TEST VOLUME]","LOCALE UI dynamic caption resolves reordered named parameter after slider update")
 volume.value=old_volume
 await Navigation.press(t,"SettingsTab_display")
 await choose(t,"zh_CN")
 t.check(ui.find_child("HomeTitle",true,false).text=="紧缚尖塔" and ui.game.export_snapshot()==before,"LOCALE UI switch back restores Chinese without altering game")
 ui.localization.load_directory()
 await t.capture("ui-localization-framework.png")
 await t.close_information()
 # Only test settings files; never the player's preferences or saves.
 var path="res://build/localization-settings-%s.cfg" % OS.get_process_id()
 var settings=Settings.new();settings.path=path;settings.initialize(t.root,false);settings.persistence_enabled=true
 t.check(settings.set_locale("ja_JP") and settings.save_error.is_empty(),"LOCALE preference saves through the existing display settings store")
 var restored=Settings.new();restored.path=path;restored.initialize(t.root)
 t.check(restored.locale=="ja_JP" and not restored.set_locale("unknown") and restored.locale=="ja_JP","LOCALE preference reloads and rejects unsupported languages")
 var config=ConfigFile.new();config.load(path);config.set_value("localization","locale",99);config.save(path)
 restored.initialize(t.root)
 t.check(restored.locale=="zh_CN","LOCALE malformed saved language falls back to Chinese")
 config.erase_section("localization");config.save(path);restored.initialize(t.root)
 t.check(restored.locale=="zh_CN","LOCALE existing settings without a language remain valid Chinese defaults")
 DirAccess.remove_absolute(path)
 ui.restart(42);await t.frames()
 before=ui.game.export_snapshot();facts=ui.view.display_facts.duplicate(true)
 await t.open_menu();await Navigation.press(t,"OpenOptions")
 t.check(ui.find_child("LanguageSelection",true,false)==null,"LOCALE in-game settings do not duplicate the homepage language selector")
 await t.close_information();ui._return_home();await t.frames()
 await choose(t,"ja_JP");await choose(t,"zh_CN")
 t.check(ui.game.export_snapshot()==before and ui.view.display_facts==facts,"LOCALE homepage selector changes language without restarting or submitting an action")
 t.check(ui.localization.diagnostics().is_empty(),"LOCALE wired screens resolve every registered template without silent errors")
 await Navigation.press(t,"HomeContinue")
 ui._set_language("en_US");await t.frames()
 var remains=chinese_runs(t.visible_text(ui.layout))
 t.check(remains.is_empty(),"LOCALE English in-game interface has no Chinese display fragments: "+str(remains.slice(0,12)))
 await t.start_practice("Practice_shop");await t.frames()
 remains=chinese_runs(t.visible_text(ui.layout))
 t.check(remains.is_empty(),"LOCALE English shop surface has no Chinese display fragments: "+str(remains.slice(0,12)))
 await t.capture("ui-english-shop.png")
 await t.start_practice("Practice_floating_belt_cluster");await t.frames()
 remains=chinese_runs(t.visible_text(ui.layout))
 t.check(remains.is_empty(),"LOCALE English event surface has no Chinese display fragments: "+str(remains.slice(0,12)))
 await t.capture("ui-english-event.png")
 await t.start_practice("Practice_henshin");await t.frames()
 remains=chinese_runs(t.visible_text(ui.layout))
 t.check(remains.is_empty(),"LOCALE English battle surface has no Chinese display fragments: "+str(remains.slice(0,12)))
 await t.capture("ui-english-battle.png")
 await battle_button_boxes(t)
 await written_in_place(t)
 await translated_once(t)
 ui._set_language("zh_CN");await t.frames()

# The box of each translated button of the battle screen, canvas coordinates. Heights are the ones the
# buttons stand at in Chinese: where the theme's minimum height passes the placed rect, the box has it.
const BATTLE_BOXES={
 "OpenTutorial":Rect2(714,12,100,40),"OpenStatus":Rect2(830,12,144,40),"OpenItems":Rect2(990,12,154,40),
 "OpenDeck":Rect2(1160,12,118,40),"OpenMap":Rect2(1294,12,118,40),"OpenMenu":Rect2(1428,12,136,40),
 "OpenFeedback":Rect2(1438,82,138,40)}
# The keys at the foot of the battle screen and the words beside them, each with its region in
# ui/battle/battle_metrics.gd, which has a column for either density.
const FOOT_KEYS={"OpenPowers":"powers_transit","DrawPileButton":"draw_pile","DiscardPileButton":"discard_pile","EndTurnButton":"end_turn","SurrenderButton":"surrender","FlaskDeposit":"mana_deposit","FlaskWithdraw":"mana_withdraw"}
const FOOT_WORDS={"ActionCaption":"action_caption","FlaskManaCaption":"mana_stock","FlaskManaValue":"mana_stock","ManaBottleValue":"mana_bottle","EndTurnRound":"end_turn"}
# The smallest readable caption size of these buttons.
const READABLE_FONT=12
# An enemy's name button follows its enemy: width as placed, height as it stands.
const ENEMY_NAME_BOX=Vector2(236,40)
const CANVAS=Rect2(0,0,1600,900)
# Width of a flow button that stands on a page of its own.
const FLOW_WIDTH=155
# Every caption of the "flow" facts (core/game.gd::flow_facts and ::_unit_climax_end,
# core/departure.gd), with a state that produces it. `standing`: the battle screen
# (ui/main.gd::_build_turn_keys) shows its flow button in that state. The other states draw the fact
# elsewhere, so their caption is measured on a button built with the same style and fit call.
const FLOW_CAPTIONS=[
 ["battle","结束回合",true],
 ["climax","继续 · 高潮后缓一缓",true],
 ["prepare","提前结束整备",true],
 ["rest","提前离开休息房",true],
 ["pack","整理完成，离开房间",false],
 ["opening","直接出发",false],
 ["opening_done","出发  ›",false]]

# Whether every word of a key whose text is clipped at its edges is on show: on one line or wrapped.
static func words_fit(button: Button) -> bool:
 var margins=button.get_theme_stylebox("normal");var font=button.get_theme_font("font");var font_size=button.get_theme_font_size("font_size")
 var room=button.size-Vector2(margins.get_margin(SIDE_LEFT)+margins.get_margin(SIDE_RIGHT),margins.get_margin(SIDE_TOP)+margins.get_margin(SIDE_BOTTOM))
 if button.autowrap_mode==TextServer.AUTOWRAP_OFF: return font.get_string_size(button.text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x<=room.x+0.5
 var block=font.get_multiline_string_size(button.text,HORIZONTAL_ALIGNMENT_CENTER,room.x,font_size)
 return block.x<=room.x+0.5 and block.y<=room.y+0.5

# One reading per flow caption and language: [locale, state, source, rect, font size, shown text, whether a
# standing button fills its region with all its words on show]; the last four are null when the state does
# not offer the caption or its standing button is absent.
static func flow_button_readings(t) -> Array:
 var ui=t.ui
 var out=[]
 for row in FLOW_CAPTIONS:
  var state=row[0]
  ui.restart(42);await t.frames()
  # The suite's fixture factory skips the opening reward; its two states take the opening fixture,
  # which offers the wrist option.
  if state.begins_with("opening"):
   ui.game=preload("res://tests/departure_cases.gd").fixture("wrist");ui._reset_interface(ui.game.get_view())
  match state:
   "battle": ui.game._start_battle()
   "climax": ui.game.state.phase="prepare";ui.game.state.prepare_left=3;ui.game.state.overloaded=true
   "prepare": ui.game.state.phase="prepare";ui.game.state.prepare_left=3
   "rest": ui.game.state.phase="rest";ui.game.state.rest_left=3
   "pack": ui.game.state.phase="pack"
   "opening_done": ui.render();await t.frames();await t.click("departure",{"op":"choose","option":"wrist"})
  for locale in ui.localization.LOCALES:
   ui._set_language(locale);ui.render();await t.frames()
   var reading=[locale,state,row[1],null,null,null,null]
   out.append(reading)
   var facts=Queries.facts(ui.view,"flow").filter(func(c):return c.label==row[1])
   if facts.is_empty(): continue
   var button
   if row[2]:
    var kind=String(facts[0].payload.kind)
    button=ui.layout.find_child("EndTurnButton" if kind=="end" else "FlowButton_"+kind,true,false)
   else:
    button=ui._button(facts[0].label,func():pass)
    ui._place(button,Rect2(1424,837,FLOW_WIDTH,38));Palette.fit_button(button,FLOW_WIDTH,16,ui.BUTTON_FONT_FLOOR)
    await t.frames()
   if button==null or not button.is_visible_in_tree(): continue
   reading[3]=button.get_global_rect();reading[4]=button.get_theme_font_size("font_size");reading[5]=button.text
   reading[6]=not row[2] or reading[3].is_equal_approx(ui.battle_regions.end_turn if button.name=="EndTurnButton" else ui.battle_regions.surrender) and words_fit(button)
   if not row[2]: button.free()
 return out

# What is wrong with one button in its place: absent, outside its box or the canvas, below the smallest
# font it may reach, or over a button of `rects`, the ones read before it on the same screen. A box that
# is only a size stands wherever the button does. `at` ends with the button's name and opens each fault.
static func box_faults(at: Array, button: Button, box: Variant, floor_size: int, rects: Dictionary) -> Array:
 if button==null or not button.is_visible_in_tree(): return [at+["missing"]]
 var faults=[]
 var rect=button.get_global_rect()
 if box is Vector2: box=Rect2(rect.position,box)
 if not box.grow(0.5).encloses(rect) or not CANVAS.encloses(rect): faults.append(at+[rect,button.text])
 var font_size=button.get_theme_font_size("font_size")
 if font_size<floor_size: faults.append(at+["font size",font_size])
 for other in rects:
  if rects[other].intersects(rect): faults.append(at+["meets",other])
 rects[at.back()]=rect
 return faults

# The selected enemy's name button of the standing battle: the widest catalog name of each language in
# its box, and the same words and font after English turns into Japanese on the standing button as in a
# battle drawn in Japanese.
static func enemy_name_faults(t) -> Array:
 var ui=t.ui
 var faults=[]
 # Numbered as core/game.gd numbers a repeated type.
 var names=Enemies.TYPES.values().map(func(spec):return spec.name+"（2）")
 for encounter in Enemies.ENCOUNTERS.values():
  names.append_array(encounter.members.filter(func(member):return member.has("name")).map(func(member):return member.name+"（2）"))
 var enemy=ui.game.state.enemies.filter(func(e):return not e.gone)[0]
 var id="EnemySelect_"+String(enemy.id)
 ui.selected_enemy=enemy.id
 var widths={}
 for locale in ui.localization.LOCALES:
  ui._set_language(locale)
  widths[locale]=names.map(func(name):return Palette.UI_FONT.get_string_size(ui.localization.display(name),HORIZONTAL_ALIGNMENT_LEFT,-1,16).x)
  enemy.name=names[widths[locale].find(widths[locale].max())]
  ui.render();await t.frames()
  var button=ui.layout.find_child(id,true,false)
  faults.append_array(box_faults([locale,"battle",id],button,ENEMY_NAME_BOX,READABLE_FONT,{}))
  if button!=null and button.text!="◇ "+ui.localization.display(enemy.name): faults.append([locale,"battle",id,"caption",button.text])
 # The name that is wider in English by the most: its font has to grow back.
 var gaps=range(names.size()).map(func(i):return widths.en_US[i]-widths.ja_JP[i])
 enemy.name=names[gaps.find(gaps.max())]
 ui._set_language("ja_JP");ui.render();await t.frames()
 var drawn=ui.layout.find_child(id,true,false)
 var expected=[drawn.text,drawn.get_theme_font_size("font_size")]
 ui._set_language("en_US");await t.frames()
 var standing=ui.layout.find_child(id,true,false)
 var english=standing.get_theme_font_size("font_size")
 # The language alone, then the refresh that keeps the button: a full render would build a new one.
 ui.localization.set_locale("ja_JP");ui.present(["scene_instances"]);await t.frames()
 if ui.layout.find_child(id,true,false)!=standing: faults.append(["en_US to ja_JP",id,"rebuilt"])
 elif [standing.text,standing.get_theme_font_size("font_size")]!=expected: faults.append(["en_US to ja_JP",id,standing.text,standing.get_theme_font_size("font_size"),"instead of",expected])
 if english==expected[1]: faults.append(["en_US to ja_JP",id,"both languages use font",english])
 return faults

# The page's own buttons in their boxes of ui/shop_screen.gd, before and after the card removal is used.
static func shop_faults(t) -> Array:
 var ui=t.ui
 var faults=[]
 var boxes={"ShopPayment_self":ShopScreen.SELF_CAPSULE,"ShopPayment_flask":ShopScreen.FLASK_PAYMENT}
 for id in ["ShopRefresh","ShopRelease","ShopRemove","ShopInventory","ShopLeave"]: boxes[id]=ShopScreen._service_rect(boxes.size()-2)
 await t.start_practice("Practice_shop");await t.frames()
 var room=ui.game.room_data(ui.game.state.room)
 var read=func(locale: String, state: String):
  room.remove_used=state!="shop"
  ui.render();await t.frames()
  var origin=ui.find_child("RoomServicePanel",true,false).global_position
  var rects={}
  for id in boxes:
   # Continue has its own floor in ui/shop_screen.gd::_services.
   faults.append_array(box_faults([locale,state,id],ui.layout.find_child(id,true,false),Rect2(origin+boxes[id].position,boxes[id].size),14 if id=="ShopLeave" else READABLE_FONT,rects))
  if ui.layout.find_child("ShopRemove",true,false).disabled!=room.remove_used: faults.append([locale,state,"ShopRemove","not in this state"])
 for locale in ui.localization.LOCALES:
  ui._set_language(locale)
  for state in ["shop","shop, removal used"]: await read.call(locale,state)
 # In memory only, a caption too wide at the first font and narrow enough at the floor. The shipped ones
 # fit at the first font, so they cannot tell a font fitted to the Chinese source from one fitted to them.
 var pack=ui.localization._read(Localizer.DIRECTORY+"/legacy-ja_JP.json")
 for entry in pack.messages:
  if entry.source=="删牌服务 · 已使用": entry.text="カード削除サービス終了済み"
 if not ui.localization.install_legacy_translation("ja_JP",pack): faults.append(["ja_JP","longer caption","does not install"])
 await read.call("ja_JP","shop, removal used, longer caption")
 ui.localization.load_directory()
 return faults

static func battle_button_boxes(t) -> void:
 var ui=t.ui
 await t.start_practice("Practice_henshin");await t.frames()
 var faults=[]
 for dpi in [92,405]:
  ui.density_override=BattleMetrics.dp_per_logical(1080,dpi);ui.get_viewport().size_changed.emit();await t.frames(4)
  if bool(ui.battle_regions.coarse)!=(dpi==405): faults.append([dpi,"density"])
  faults.append_array(await battle_screen_faults(t))
  for reading in await flow_button_readings(t):
   if reading[3]==null or not reading[6] or reading[3].size.x>FLOW_WIDTH+0.5 or not CANVAS.encloses(reading[3]) or reading[4]<READABLE_FONT:faults.append([dpi]+reading)
  await t.start_practice("Practice_henshin");await t.frames()
 ui.density_override=0.0;ui.get_viewport().size_changed.emit();await t.frames(4)
 faults.append_array(await enemy_name_faults(t))
 faults.append_array(await shop_faults(t))
 t.check(faults.is_empty(),"LOCALE battle buttons, the words beside the bottle and the orb, enemy names and shop buttons stay inside their own boxes and the 1600x900 canvas, apart from each other, at a readable size, on either density, a pressed surrender button asks in the chosen language, a name keeps no font of the language before, and every flow caption fits its key, in zh_CN, en_US and ja_JP: "+str(faults))

# The battle screen in each language: every button in its box, clear of the ones read before it, and the
# words at its foot inside their regions.
static func battle_screen_faults(t) -> Array:
 var ui=t.ui
 var faults=[]
 var boxes=BATTLE_BOXES.duplicate()
 for id in FOOT_KEYS: boxes[id]=ui.battle_regions[FOOT_KEYS[id]]
 var chinese_question=""
 for locale in ui.localization.LOCALES:
  ui._set_language(locale);await t.frames()
  var question=""
  # The surrender confirmation and the route page each swap one caption for a longer one; the pressed
  # state reaches the confirmation by a real click, which changes the standing button without a render.
  for state in ["battle","confirming","route","pressed"]:
   ui.surrender_version=ui.view.version if state=="confirming" else -1
   ui.show_route=state=="route"
   ui.render(ui.view);await t.frames()
   if state=="pressed": await Navigation.press(t,"SurrenderButton")
   var rects={}
   for id in (["OpenMap"] if state=="route" else boxes.keys()):
    var button=ui.layout.find_child(id,true,false)
    faults.append_array(box_faults([locale,state,id],button,boxes[id],READABLE_FONT,rects))
    if button==null: continue
    if FOOT_KEYS.has(id) and not words_fit(button): faults.append([locale,state,id,"cut",button.text])
    if id=="SurrenderButton" and state=="confirming":question=button.text
    if id=="SurrenderButton" and state=="pressed" and (button.text!=question or button.text==chinese_question):faults.append([locale,state,id,"caption",button.text])
   if state=="route": continue
   for id in FOOT_WORDS:
    var label=ui.layout.find_child(id,true,false);var area: Rect2=ui.battle_regions[FOOT_WORDS[id]]
    if label==null or not label.is_visible_in_tree() or label.text=="": faults.append([locale,state,id,"missing"]);continue
    var wide=label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.get_theme_font_size("font_size")).x
    var rect=label.get_global_rect()
    if wide>area.size.x+0.5 or rect.position.x<area.position.x-0.5 or rect.end.x>area.end.x+0.5 or not area.has_point(rect.get_center()) or label.get_theme_font_size("font_size")<READABLE_FONT: faults.append([locale,state,id,wide,rect,area,label.text])
  if locale=="zh_CN":chinese_question=question
 ui.show_route=false;ui.surrender_version=-1
 return faults

# Texts that change on a standing page: each is read in English, those of the player's action and the
# tutorial in Japanese as well, right after its trigger with no render in between, because the walk of a
# render would translate what the writer left in Chinese. The player's own words are the reverse case: no
# writer may translate them.
static func written_in_place(t) -> void:
 var ui=t.ui
 var faults=[]
 # Texts of a node that has just been built: some, and none in Chinese.
 var fresh=func(at: String, node: Node):
  var rows=[] if node==null else shown_texts(node)
  if rows.is_empty(): faults.append([at,"missing"])
  faults.append_array(rows.filter(func(row):return left_in_chinese(row[2],ui.localization.locale)).map(func(row):return [at,ui.localization.locale]+row))
 # Each named control must stay, change its text at the trigger and show no Chinese after it.
 var read=func(at: String, ids: Array, trigger: Callable):
  var nodes=ids.map(func(id):return ui.find_child(id,true,false))
  if nodes.has(null): faults.append([at,ids,"missing"]);return
  var before=nodes.map(func(node):return shown_texts(node))
  await trigger.call()
  for index in nodes.size():
   if not is_instance_valid(nodes[index]) or not nodes[index].is_inside_tree(): faults.append([at,ids[index],"rebuilt"]);continue
   var after=shown_texts(nodes[index])
   if after==before[index]: faults.append([at,ids[index],"unchanged"])
   faults.append_array(after.filter(func(row):return left_in_chinese(row[2],ui.localization.locale)).map(func(row):return [at,ui.localization.locale]+row))
   # A list filled again keeps no record of the entries before.
   var records=nodes[index].get_meta(Localizer.SHOWN_ITEMS,{})
   for entry in records:
    if entry>=nodes[index].item_count or nodes[index].get_item_text(entry)!=records[entry][1]: faults.append([at,ids[index],"old record",entry,records[entry]])
 var pick=func(id: String, index: int):
  var picker=ui.find_child(id,true,false)
  picker.select(index);picker.item_selected.emit(index)
 var press=func(id: String): ui.find_child(id,true,false).pressed.emit()
 # The log entry stands outside the layout and outlives renders, so it is built anew in Chinese first.
 ui._set_language("zh_CN");ui.restart(42);await t.frames()
 if is_instance_valid(ui.battle_feed): ui.battle_feed.free()
 ui.render();await t.frames()
 await read.call("log entry after a language change",["OpenBattleLog"],ui._set_language.bind("en_US"))
 await t.lift(t.action_button("BasicAttack_strike","node").get_global_rect().get_center())
 fresh.call("drag preview",ui.find_child("ActionDragPreview",true,false))
 var spot=t.blank_stage_point()
 await t.move_mouse(spot,true);await t.mouse_button(spot,MOUSE_BUTTON_LEFT,false)
 # A step that slips the belt off, a step that wears it down, and a card that takes a tier as well; the
 # panel is built after the last render of the action.
 for locale in ["en_US","ja_JP"]:
  ui._set_language(locale)
  for action in ["step, off","step, worn","card, worn"]:
   ui.restart(42);await t.frames()
   if action=="card, worn":
    var target=ui.game.add_fixture("ankle",9)
    ui.render();await t.frames()
    var uid=ui.view.hand.filter(func(c):return c.type=="slip")[0].uid
    if ui.card_faces.get(uid,false): await t.flip(uid)
    await t.play_body_card(uid,"ankle",Queries.select(ui.view,"card",{"uid":uid,"target":target.id})[0].key)
   else:
    ui.game.state.wall="normal";ui.game.state.wall_distance=4
    ui.game._install_template("belt","thigh",1 if action=="step, off" else 6,10,false,"fixture",1,0,0,"thigh_root")
    ui.render();await t.frames()
    t.action_button("WallMove_toward","node");await Navigation.press(t,"WallMove_toward")
   var panel=ui.find_child("PlayerActionFeedback",true,false)
   fresh.call("player action, "+action,panel)
   if panel==null or action=="step, off": continue
   # One sentence with both amounts, and the tier where it fell. Taken word by word it keeps the 度 of
   # 耐久度, a character Japanese writes as well.
   var sentence=RegEx.create_from_string(r"\n\D+[\d.]+ → [\d.]+"+(r" / [\d.]+ · \D+\d\D*$" if action=="card, worn" else "$"))
   for row in shown_texts(panel):
    if row[2].contains("度") or sentence.search(row[2].strip_edges())==null: faults.append(["player action, "+action,locale,"durability"]+row)
 ui._set_language("en_US");await t.frames()
 # Beside the layout, where no walk follows the setup.
 var browser=preload("res://ui/deck_browser.gd").new();ui.add_child(browser);browser.setup(ui,[])
 for id in ["DeckCostFilter","DeckTypeFilter","DeckRarityFilter","DeckSort"]: fresh.call("deck lists",browser.find_child(id,true,false))
 browser.free()
 ui._open_drawer("show_deck");await t.frames()
 await read.call("deck filter",["DeckCount"],pick.bind("DeckCostFilter",1))
 await t.close_information()
 await t.start_practice("Practice_shop");await t.frames()
 var ware=ui.find_child("ShopOffer%d" % ui.view.shop.stock.filter(func(offer):return offer.kind=="tool")[0].index,true,false)
 await t.move_mouse(Vector2(1,1))
 await read.call("pointer on a ware",["ShopkeeperSpeechText"],t.move_mouse.bind(ware.get_global_rect().get_center()))
 await t.move_mouse(Vector2(1,1))
 var settings=ui.display_settings
 var options=["fixed_hero_portrait","chastity_locks_enabled","cursed_plate_start","cursed_plate_masochist_mode","art_choices","path","persistence_enabled"]
 var kept=options.map(func(key):return settings.get(key))
 settings.art_choices=settings.art_choices.duplicate(true)
 # Every save of these preferences fails: the folder does not exist.
 settings.path="res://build/no-such-folder/settings.cfg"
 ui.selected_character="original";ui._return_home();await t.frames()
 # A pick that brings other colours rebuilds the page; with the colours named as applied it only writes.
 for index in [1,0]:
  ui.applied_palette=["original","witch"][index]
  await read.call("character %d" % index,["HomeFixedPortrait","HomeCursedPlateHint"],pick.bind("CharacterSelect",index))
 var fixed=ui.find_child("HomeFixedPortrait",true,false)
 for turn in 2:
  settings.persistence_enabled=turn==0
  await read.call("fixed portrait switch, save %s" % ("fails" if turn==0 else "off"),["HomeFixedPortrait","HomeSettingsSaveNotice"] if turn==0 else ["HomeFixedPortrait"],func():fixed.button_pressed=not fixed.button_pressed)
 ui._open_drawer("show_encyclopedia");await t.frames()
 await read.call("encyclopedia filter",["EncyclopediaCount"],pick.bind("EncyclopediaGrade",1))
 # From the longer list of rarities to the shorter one of grades, and back into a list of its own.
 for category in ["relics","equipment","enemies"]:
  await read.call("encyclopedia "+category,["EncyclopediaGroup","EncyclopediaCount"]+(["EncyclopediaGrade"] if category!="enemies" else []),press.bind("EncyclopediaCategory_"+category))
 press.call("EncyclopediaEntry_rope")
 for fails in [true,false]:
  settings.persistence_enabled=fails
  await read.call("artwork choice, save %s" % ("fails" if fails else "off"),["EncyclopediaArtNote"],pick.bind("EncyclopediaArtStyle",0))
 for index in options.size(): settings.set(options[index],kept[index])
 await t.close_information()
 for locale in ["en_US","ja_JP"]:
  ui._set_language(locale);ui._open_tutorial();await t.frames()
  await read.call("tutorial category",["TutorialResultCount"],press.bind("TutorialCategory_body"))
  # The introduction names the keys of both platforms, so it is written past the wording of one platform.
  press.call("TutorialCategory_basics")
  fresh.call("tutorial basics",ui.find_child("TutorialResults",true,false))
  await t.close_information()
 var report=ui.feedback_report
 var title="拘束解除后口部仍显示受限";var words="点击结束回合，手腕与口部都是自由。\n重开后恢复。"
 for locale in ["en_US","ja_JP"]:
  ui._set_language(locale)
  report.clear_draft();report.draft.title=title;report.draft.description=words
  report.open();report.review();await t.frames()
  var texts=shown_texts(ui.drawer_layer).map(func(row):return row[2])
  for expected in [ui.localization.display("Bug反馈")+" · "+title,words]:
   if expected not in texts: faults.append([locale,"feedback confirmation","not as typed",expected,texts])
  await t.close_information()
 report.clear_draft()
 t.check(faults.is_empty(),"LOCALE English texts written on a standing page without a render after them hold no Chinese: the log entry after a language change, the drag preview of an action, the panel of a player's action with its durability line in one sentence and the basics of the tutorial after a change of category (both in Japanese as well), the counts of the deck, the encyclopedia and the tutorial, the filter lists of the deck and the encyclopedia with no record of an earlier list, the shopkeeper's line for a ware under the pointer, the home options after a character pick or a switch, the notes of a failed save and of missing artwork; the feedback confirmation shows the player's title and text as typed in English and Japanese: "+str(faults))

const Localizer=preload("res://ui/localization.gd")
const EnergyText=preload("res://ui/card_energy_text.gd")
# The word inside every mark of the marked pack. It is a source of that pack itself, so a piece that is
# translated again shows a mark inside its mark.
const AGAIN="重译"

# One finished text with each literal piece replaced by a mark that carries its index in `pieces`.
static func marked(text: String, dynamic: bool, pieces: Array) -> String:
 var out=""
 for token in (Localizer._template(text).tokens if dynamic else [{"literal":text}]):
  if token.has("parameter"): out+="{"+token.parameter+"}"
  elif token.literal!="":
   out+="〔%s%d〕" % [AGAIN,pieces.size()];pieces.append(token.literal)
 return out

# Installs the Japanese pack with marks in place of its words, in memory only; returns the words.
static func install_marked_pack(localization) -> Array:
 var pieces=[]
 var semantic=localization._read(Localizer.DIRECTORY+"/ja_JP.json")
 for key in semantic.messages: semantic.messages[key].text=marked(semantic.messages[key].text,true,pieces)
 var legacy=localization._read(Localizer.DIRECTORY+"/legacy-ja_JP.json")
 for entry in legacy.messages:
  entry.text=marked(entry.text,entry.text.contains("{") and Localizer._legacy_source(entry.source).dynamic,pieces)
 legacy.messages.append({"id":"legacy.translated_again","source":AGAIN,"text":"〔again〕"})
 return pieces if localization.install_translation("ja_JP",semantic) and localization.install_legacy_translation("ja_JP",legacy) else []

# Every shown string under a node, in tree order: [control, property, text].
static func shown_texts(node: Node, out: Array=[]) -> Array:
 if node is Control:
  if not node.is_visible_in_tree(): return out
  var id=node.get_class() if String(node.name).begins_with("@") else String(node.name)
  var values={}
  if node is Label or node is Button or node is RichTextLabel: values["text"]=node.text
  if node is LineEdit or node is TextEdit: values["placeholder_text"]=node.placeholder_text
  if node is OptionButton or node is ItemList:
   for index in node.item_count: values["item %d" % index]=node.get_item_text(index)
  values["tooltip_text"]=node.tooltip_text
  for property in values:
   if values[property]!="": out.append([id,property,values[property]])
 for child in node.get_children(): shown_texts(child,out)
 return out

# The detail panel of every control that opens one.
static func detail_texts(ui) -> Array:
 var out=[]
 for anchor in ui.layout.find_children("*","Control",true,false):
  if not is_instance_valid(anchor) or not anchor.is_visible_in_tree() or anchor.get_signal_connection_list("mouse_entered").is_empty(): continue
  ui._hide_term();anchor.mouse_entered.emit()
  if is_instance_valid(ui.term_popup): shown_texts(ui.term_popup,out)
  ui._hide_term();anchor.mouse_exited.emit()
 return out

# The screens read: [name, arrival, has detail panels to read].
static func translated_once_screens(t) -> Array:
 var ui=t.ui
 var home=func(field: String="", tab: String="display"):
  ui.restart(42);ui._return_home();ui.options_tab=tab
  if field!="": ui._open_drawer(field)
 var phase=func(id: String, left: String):
  ui.restart(42);ui.game.state.phase=id;ui.game.state[left]=3;ui.render()
 var practice=func(id: String, page: String=""):
  ui.restart(42)
  ui.display_settings.action_tree_both_rings=page=="actions"
  await t.start_practice(id);await t.frames()
  if page=="actions": ui._set_action_menu(true)
  elif page=="release": ui._press_action_category("release")
  elif page!="": ui._open_body_overlay(page)
 return [
  ["home",home,false],
  ["display settings",home.bind("show_options"),false],
  ["audio settings",home.bind("show_options","audio"),false],
  ["key settings",home.bind("show_options","keys"),false],
  ["encyclopedia",home.bind("show_encyclopedia"),false],
  ["saves",func():home.call();ui._open_saves(),false],
  ["feedback",func():ui.restart(42);ui.feedback_report.open(),false],
  ["battle actions",practice.bind("Practice_double_guard","actions"),true],
  ["battle releases",practice.bind("Practice_double_guard","release"),true],
  ["battle body page",practice.bind("Practice_double_guard","region_upper"),true],
  ["shop",practice.bind("Practice_shop"),true],
  ["prepare",phase.bind("prepare","prepare_left"),true],
  ["rest",phase.bind("rest","rest_left"),true]]

# One more full render in `locale` (a language change renders by itself), with a battle report line that
# is assembled from several names.
static func rendered_texts(t, locale: String) -> Array:
 var ui=t.ui
 var changed=ui.localization.locale!=locale
 # A speech bubble hides by the clock; every render here shows it anew.
 ui.speech_id=""
 if changed: ui._set_language(locale)
 ui.localization._clear_display_cache()
 if is_instance_valid(ui.battle_feed) and ui.view.phase=="battle":
  ui.battle_feed.clear();ui.battle_feed.set_process(false)
  ui.battle_feed._append({"id":1,"icon":"◆","enemy":true,"actor":"魅魔狱警","items":["皮革眼罩","麻绳捆绑","皮革眼罩"],"ritual":{},"round_start":{},"text":"","key":""})
 if changed: ui._localize_controls(ui.layout)
 else: ui.render(ui.view)
 await t.frames()
 # A redrawn card asks for the real cursor of the system (ui/main.gd::_refresh_card_face), which no test
 # places: over a card it opens the detail panel. Those panels are read one by one in detail_texts.
 ui._hide_term()
 return shown_texts(ui)

static func differences(name: String, expected: Array, actual: Array) -> Array:
 if expected.size()!=actual.size(): return [[name,"rows",expected.size(),actual.size()]]
 return range(expected.size()).filter(func(i):return expected[i]!=actual[i]).map(func(i):return [name,expected[i],actual[i]])

# The words of a marked text put back, and the form both sides are compared in: line breaks and joining
# marks follow the width of the words, and a card face draws its energy numbers as an icon.
static func restored_words(text: String, pieces: Array) -> String:
 var out="";var from=0
 for hit in RegEx.create_from_string("〔%s(\\d+)〕" % AGAIN).search_all(text):
  out+=text.substr(from,hit.get_start()-from)+pieces[int(hit.get_string(1))];from=hit.get_end()
 return out+text.substr(from)

static func comparable(text: String) -> String:
 return RegEx.create_from_string(r"[\s·・、]+").sub(EnergyText.render(text),"",true)

# A shown Japanese text is the translation of its Chinese source, made once: on a pack of marks no piece
# is translated a second time and nothing translatable is left, on the real pack each text is those marks
# put back into words; it does not change with later renders, an emptied cache or another language in
# between, and English and Chinese return unchanged as well.
static func translated_once(t) -> void:
 var ui=t.ui
 var faults=[]
 var twice=RegEx.create_from_string(r"〔[^〕]*〔|[\x{F0002}-\x{FFFFD}]")
 var mark=RegEx.create_from_string("〔[^〕]*〕")
 var screens=translated_once_screens(t)
 var marks={}
 ui._set_language("zh_CN")
 var pieces=install_marked_pack(ui.localization)
 if pieces.is_empty(): faults.append(["marked pack","does not install"])
 for pack in ["marked","real"]:
  if pack=="real": ui.localization.load_directory()
  for screen in screens:
   ui.action_menu_open=false;ui.shop_chatter_rng.seed=42
   await screen[1].call()
   # Off every control: a card under the pointer would open its detail panel.
   await t.move_mouse(Vector2(1,1))
   if pack=="marked":
    var first=await rendered_texts(t,"ja_JP")
    marks[screen[0]]=first
    faults.append_array(differences(screen[0]+", marked pack rendered again",first,await rendered_texts(t,"ja_JP")))
    # Another pick changes the caption of the control itself; a later walk meets it standing.
    for picker in ui.find_children("*","OptionButton",true,false):
     if picker.item_count>1: picker.select((picker.selected+1)%picker.item_count)
    ui._localize_controls(ui.layout)
    # Read before the details: a pointer over a ware also makes the shopkeeper say another line.
    var walked=shown_texts(ui.layout)
    var details=detail_texts(ui) if screen[2] else []
    for row in first+walked+shown_texts(ui)+details:
     if twice.search(row[2])!=null: faults.append([screen[0],"translated twice",row])
    # The walk covers the layout. What stands beside the marks there has been read as part of its
    # text, so it is looked up the same way, not as a text of its own.
    for row in walked+details:
     if ui.localization.display(mark.sub(row[2],ui.localization.keep("-"),true))!=mark.sub(row[2],"-",true): faults.append([screen[0],"not translated",row])
   else:
    var chinese=await rendered_texts(t,"zh_CN")
    var english=await rendered_texts(t,"en_US")
    var japanese=await rendered_texts(t,"ja_JP")
    var details=detail_texts(ui) if screen[2] else []
    faults.append_array(differences(screen[0]+", rendered again",japanese,await rendered_texts(t,"ja_JP")))
    if screen[2]: faults.append_array(differences(screen[0]+", details opened again",details,detail_texts(ui)))
    var words=marks[screen[0]].map(func(row):return [row[0],row[1],comparable(restored_words(row[2],pieces))])
    faults.append_array(differences(screen[0]+", one translation",words,japanese.map(func(row):return [row[0],row[1],comparable(row[2])])))
    faults.append_array(differences(screen[0]+", English after Japanese",english,await rendered_texts(t,"en_US")))
    faults.append_array(differences(screen[0]+", Japanese after English",japanese,await rendered_texts(t,"ja_JP")))
    faults.append_array(differences(screen[0]+", Chinese after Japanese",chinese,await rendered_texts(t,"zh_CN")))
  ui._set_language("zh_CN")
 ui.localization.load_directory()
 var listed={}
 var sample=faults.filter(func(fault):
  var kind=str([fault[0],fault[1] if fault[1] is String else ""]);listed[kind]=listed.get(kind,0)+1
  return listed[kind]<=2)
 t.check(faults.is_empty(),"LOCALE every visible text, tooltip, list item and detail panel of the home, settings, encyclopedia, saves, feedback, battle, shop, prepare and rest screens is translated exactly once in ja_JP and stays that text over renders and language changes: %d faults, the first of each kind %s" % [faults.size(),str(sample.slice(0,40))])
