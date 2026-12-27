extends RefCounted
const Navigation=preload("res://tests/interface_ui_cases.gd")
const Settings=preload("res://ui/display_settings.gd")
const Queries=preload("res://ui/target_queries.gd")
const Palette=preload("res://ui/visual_theme.gd")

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
 var final_setting=ui.find_child("FeedbackSpeed",true,false)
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
 ui._set_language("zh_CN");await t.frames()

# The box of each translated button of the battle screen, canvas coordinates. Heights are the ones the
# buttons stand at in Chinese: where the theme's minimum height passes the placed rect, the box has it.
const BATTLE_BOXES={
 "OpenTutorial":Rect2(714,12,100,40),"OpenStatus":Rect2(830,12,144,40),"OpenItems":Rect2(990,12,154,40),
 "OpenDeck":Rect2(1160,12,118,40),"OpenMap":Rect2(1294,12,118,40),"OpenMenu":Rect2(1428,12,136,40),
 "OpenFeedback":Rect2(1438,82,138,40),"OpenPowers":Rect2(161,790,198,39),"DrawPileButton":Rect2(161,835,198,44),
 "DiscardPileButton":Rect2(1327,786,82,70),"EndTurnButton":Rect2(1424,735,155,90),"SurrenderButton":Rect2(1424,833,155,44)}
# The flask buttons sit in the capsule, so only their size is fixed here.
const FLASK_SIZE=Vector2(72,36)
# The smallest readable caption size of these buttons.
const READABLE_FONT=12
# Width of the flow button box of the resource bar.
const FLOW_WIDTH=155
# Every caption of the "flow" facts (core/game.gd::flow_facts and ::_unit_climax_end,
# core/departure.gd), with a state that produces it. `standing`: the resource bar
# (ui/main.gd::_build_resource_bar) shows its flow button in that state. The other states draw the fact
# elsewhere, so their caption is measured on a button built with the same style and fit call.
const FLOW_CAPTIONS=[
 ["battle","结束回合",true],
 ["climax","继续 · 高潮后缓一缓",true],
 ["prepare","提前结束整备",true],
 ["rest","提前离开休息房",true],
 ["pack","整理完成，离开房间",false],
 ["opening","直接出发",false],
 ["opening_done","出发  ›",false]]

# One reading per flow caption and language: [locale, state, source, rect, font size, shown text];
# the last three are null when the state does not offer the caption or its standing button is absent.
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
   var reading=[locale,state,row[1],null,null,null]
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
   if not row[2]: button.free()
 return out

static func battle_button_boxes(t) -> void:
 var ui=t.ui
 await t.start_practice("Practice_henshin");await t.frames()
 var canvas=Rect2(0,0,1600,900)
 var faults=[]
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
   for id in (["OpenMap"] if state=="route" else BATTLE_BOXES.keys()+["FlaskDeposit","FlaskWithdraw"]):
    var button=ui.layout.find_child(id,true,false)
    if button==null or not button.is_visible_in_tree():faults.append([locale,state,id,"missing"]);continue
    var rect=button.get_global_rect()
    var box=BATTLE_BOXES.get(id,Rect2(rect.position,FLASK_SIZE))
    if not box.grow(0.5).encloses(rect) or not canvas.encloses(rect):faults.append([locale,state,id,rect])
    var font_size=button.get_theme_font_size("font_size")
    if font_size<READABLE_FONT:faults.append([locale,state,id,"font size",font_size])
    if id=="DiscardPileButton" and button.text.count("\n")!=1:faults.append([locale,state,id,"not two lines",button.text])
    if id=="SurrenderButton" and state=="confirming":question=button.text
    if id=="SurrenderButton" and state=="pressed" and (button.text!=question or button.text==chinese_question):faults.append([locale,state,id,"caption",button.text])
    for other in rects:
     if rects[other].intersects(rect):faults.append([locale,state,id,"meets",other])
    rects[id]=rect
  if locale=="zh_CN":chinese_question=question
 ui.show_route=false;ui.surrender_version=-1
 for reading in await flow_button_readings(t):
  var rect=reading[3]
  if rect==null or rect.size.x>FLOW_WIDTH+0.5 or not canvas.encloses(rect) or reading[4]<READABLE_FONT:faults.append(reading)
 t.check(faults.is_empty(),"LOCALE battle buttons stay inside their own boxes and the 1600x900 canvas, apart from each other, at a readable size, a pressed surrender button asks in the chosen language, and every flow caption fits the flow button, in zh_CN, en_US and ja_JP: "+str(faults))
