extends Control

# A presentation screen only; starting/resuming uses the existing controller.
const Art=preload("res://ui/pixel_art.gd")
const Palette=preload("res://ui/visual_theme.gd")
var ui
# The right column's single geometry declaration: rows stack top-down inside this frame, which
# _draw paints. Invariant: every row fits the frame and the frame stays within the 900-high canvas.
const COLUMN_X=1030.0
const COLUMN_WIDTH=365.0
const ROW_GAP=8.0
const PANEL_PAD=Vector2(30,20)
const PANEL_TOP=40.0
var panel_rect=Rect2()

func _ready() -> void:
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 var character=OptionButton.new();character.name="CharacterSelect"
 ui.localization.add_item(character,ui._kept("ui.home.character.original","魔法少女(futa)"))
 ui.localization.add_item(character,ui._kept("ui.home.character.witch","小魔女·测试版"))
 character.select(1 if ui.selected_character=="witch" else 0)
 character.add_theme_font_size_override("font_size",18)
 character.item_selected.connect(func(index):ui.selected_character="witch" if index==1 else "original";ui._apply_character_palette(ui.selected_character))
 var elite=CheckBox.new();elite.name="HomeEliteMagicalGirl"
 ui.localization.write(elite,&"text",ui._kept("ui.home.elite_magical_girl","精英魔法少女"))
 ui.localization.write(elite,&"tooltip_text",ui._kept("ui.home.elite_magical_girl_hint","新局的初始卡组加入1张 henshin。"))
 elite.add_theme_font_size_override("font_size",16)
 elite.add_theme_color_override("font_color",Palette.color(&"accent.primary"))
 elite.toggled.connect(func(enabled):ui.elite_magical_girl_start=enabled)
 var title=ui._label(ui._kept("ui.home.title","紧缚尖塔"),96,Palette.color(&"accent.primary"));title.name="HomeTitle"
 ui._place(title,Rect2(145,330,720,140),self)
 var language=ui._language_selector()
 language.add_theme_font_size_override("font_size",18)
 ui._place(language,Rect2(145,475,365,42),self)
 var disclaimer=ui._label(ui._kept("ui.home.disclaimer","免责声明：本游戏为爱发电，免费发布。\n如果你花钱购买了本游戏，说明你上当了。"),14,Palette.color(&"home.disclaimer"))
 disclaimer.name="HomeDisclaimer";disclaimer.mouse_filter=Control.MOUSE_FILTER_IGNORE
 ui._place(disclaimer,Rect2(100,825,850,50),self)
 var entry=ui.save_summaries.get("tower",{"available":false,"text":"开始塔路冒险"})
 var resume_text=ui._kept("ui.home.continue_practice","继续练习") if ui.session_started and ui.view.practice else ui._kept("ui.home.continue","继续游戏")
 var resume=ui._button(resume_text,ui._home_continue,Palette.color(&"accent.focus"))
 resume.name="HomeContinue";resume.disabled=(not ui.session_started and not entry.available) or (ui.session_started and ui.view.demo_finished)
 var start=ui._button(ui._kept("ui.home.new_game","开始新游戏"),func():ui.restart(int(randi())),Palette.color(&"accent.primary"));start.name="HomeNewGame"
 var buttons=[resume,start,
  ui._button(ui._kept("ui.home.encyclopedia","图鉴"),func():ui._open_drawer("show_encyclopedia")),
  ui._button(ui._kept("ui.home.tutorial","教程书"),func():ui._open_tutorial()),
  ui._button(ui._kept("ui.home.practice","练习与自定义"),func():ui._open_drawer("show_settings")),
  ui._button(ui._kept("ui.settings.title","设置"),func():ui._open_drawer("show_options")),
  ui._button(ui._kept("ui.home.quit","退出游戏"),func():get_tree().quit(),Palette.color(&"text.muted"))]
 var names=["HomeContinue","HomeNewGame","HomeEncyclopedia","HomeTutorial","HomePractice","HomeOptions","HomeQuit"]
 for i in range(buttons.size()):
  var button=buttons[i];button.name=names[i]
  button.add_theme_font_size_override("font_size",20 if i<2 else 17)
 var seeded=ui._button(ui._kept("ui.seed.open","种子开局"),func():ui._open_drawer("show_settings","seed"),Palette.color(&"accent.focus"))
 seeded.name="HomeSeedGame";seeded.add_theme_font_size_override("font_size",17)
 var progress=(ui.view.room_name+" · "+("练习进度" if ui.view.practice else "当前进度")) if ui.session_started else entry.text
 if not ui.session_started and not ui.saves.has_files("tower"): progress="首次来到尖塔？从「开始新游戏」出发。"
 if ui.save_failed: progress=ui.save_notice
 elif ui.session_started and ui.view.demo_finished: progress="本次demo已结束。"
 var progress_label=ui._label(progress,14,Palette.color(&"state.danger") if ui.save_failed else Palette.color(&"text.muted"))
 var saved=ui._button(ui._kept("ui.home.saves","存档与继续"),ui._open_saves,Palette.color(&"text.muted"));saved.name="HomeSaves"
 var save_notice=ui._label(ui.display_settings.save_error,13,Palette.color(&"state.danger"))
 save_notice.name="HomeSettingsSaveNotice"
 var fixed=ui._button("扶她出去",func():pass,Palette.color(&"accent.focus"))
 fixed.name="HomeFixedPortrait";fixed.toggle_mode=true
 fixed.button_pressed=ui.display_settings.fixed_hero_portrait
 fixed.text="扶她出去 · "+("开" if fixed.button_pressed else "关")
 fixed.tooltip_text="装备与战斗立绘固定为初始站姿。"
 var chastity=ui._button("",func():pass,Palette.color(&"accent.primary"));chastity.name="HomeChastityLocks";chastity.toggle_mode=true
 var down=ui._button("▼",func():pass,Palette.color(&"text.muted"));down.name="HomeChastityChanceDown"
 var up=ui._button("▲",func():pass,Palette.color(&"text.muted"));up.name="HomeChastityChanceUp"
 var custom=CheckBox.new();custom.name="HomeCursedPlateStart"
 custom.text="用「诅咒平板锁」替换初始遗物"
 custom.add_theme_font_size_override("font_size",16)
 custom.add_theme_color_override("font_color",Palette.color(&"accent.primary"))
 var masochist=CheckBox.new();masochist.name="HomeCursedPlateMasochist"
 ui.localization.write(masochist,&"text",ui._kept("ui.home.masochist_mode","抖M专用版"))
 masochist.add_theme_font_size_override("font_size",16)
 masochist.add_theme_color_override("font_color",Palette.color(&"state.danger"))
 var custom_hint=ui._label("",13,Palette.color(&"text.muted"));custom_hint.name="HomeCursedPlateHint"
 var refresh_opening_options=func():
  var witch=ui.selected_character=="witch"
  elite.disabled=witch
  elite.set_pressed_no_signal(not witch and ui.elite_magical_girl_start)
  fixed.disabled=witch
  fixed.set_pressed_no_signal(witch or ui.display_settings.fixed_hero_portrait)
  fixed.text="角色2 · 固定站立立绘" if witch else "扶她出去 · "+("开" if fixed.button_pressed else "关")
  chastity.set_pressed_no_signal(ui.display_settings.chastity_locks_enabled)
  ui.localization.write(chastity,&"text","贞操锁池 · %s（%d%%）" % ["开" if chastity.button_pressed else "关",ui.display_settings.chastity_lock_chance])
  chastity.disabled=witch or ui.display_settings.fixed_hero_portrait
  down.disabled=chastity.disabled or not chastity.button_pressed or ui.display_settings.chastity_lock_chance<=5
  up.disabled=chastity.disabled or not chastity.button_pressed or ui.display_settings.chastity_lock_chance>=100
  custom.disabled=chastity.disabled or not chastity.button_pressed
  custom.set_pressed_no_signal(ui.display_settings.cursed_plate_start)
  masochist.disabled=chastity.disabled or not chastity.button_pressed
  masochist.set_pressed_no_signal(ui.display_settings.cursed_plate_masochist_mode)
  if witch: custom_hint.text="魔法少女开局选项"
  else: ui.localization.write(custom_hint,&"text","开启贞操锁池后可选" if custom.disabled else "仅新局生效")
  ui.localization.write(custom,&"tooltip_text","新局以「诅咒平板锁」替换「余烬护符」，保留前三项开局选择和直接出发。")
  ui.localization.write(masochist,&"tooltip_text","诅咒平板锁的跳蛋持续生效，高潮后快感保留系数可持续增长。")
  ui.localization.write(chastity,&"tooltip_text","随机施加性玩具时选择平板锁的概率。范围5%～100%，每次调整5%；锁具位置已满时改选普通性玩具。")
 refresh_opening_options.call()
 character.item_selected.connect(func(_index):refresh_opening_options.call())
 fixed.toggled.connect(func(enabled):
  ui.display_settings.set_fixed_hero_portrait(enabled)
  fixed.text="扶她出去 · "+("开" if enabled else "关")
  refresh_opening_options.call()
  save_notice.text=ui.display_settings.save_error)
 chastity.toggled.connect(func(enabled):
  ui.display_settings.set_chastity_locks(enabled)
  refresh_opening_options.call()
  save_notice.text=ui.display_settings.save_error)
 down.pressed.connect(func():ui.display_settings.adjust_chastity_chance(-5);refresh_opening_options.call();save_notice.text=ui.display_settings.save_error)
 up.pressed.connect(func():ui.display_settings.adjust_chastity_chance(5);refresh_opening_options.call();save_notice.text=ui.display_settings.save_error)
 custom.toggled.connect(func(enabled):ui.display_settings.set_cursed_plate_start(enabled);refresh_opening_options.call();save_notice.text=ui.display_settings.save_error)
 masochist.toggled.connect(func(enabled):ui.display_settings.set_cursed_plate_masochist_mode(enabled);refresh_opening_options.call();save_notice.text=ui.display_settings.save_error)
 # Each row: height, then [node, width] cells laid left to right with ROW_GAP between them.
 _place_column([
  [44,[[elite,212],[saved,145]]],
  [44,[[character,COLUMN_WIDTH]]],
  [50,[[buttons[0],COLUMN_WIDTH]]],
  [50,[[start,228],[seeded,129]]],
  [50,[[buttons[2],COLUMN_WIDTH]]],
  [50,[[buttons[3],COLUMN_WIDTH]]],
  [50,[[buttons[4],COLUMN_WIDTH]]],
  [50,[[buttons[5],COLUMN_WIDTH]]],
  [50,[[buttons[6],COLUMN_WIDTH]]],
  [40,[[progress_label,COLUMN_WIDTH]]],
  [44,[[fixed,COLUMN_WIDTH]]],
  [44,[[chastity,235],[down,57],[up,57]]],
  [44,[[custom,COLUMN_WIDTH]]],
  [44,[[masochist,COLUMN_WIDTH]]],
  [20,[[custom_hint,COLUMN_WIDTH]]]])
 ui._place(save_notice,Rect2(100,790,850,28),self)
 # docs/spec/update-check.md「主页提示」: the offer notice is placed on the home layout, not
 # under this screen, so the title-area child count stays at four (HOME asserts it).
 ui._home_update_notice()
 # Fixed homepage captions should not retain a tall wrap minimum from initial layout.
 for child in get_children():
  if child is Label:
   child.autowrap_mode=TextServer.AUTOWRAP_OFF
   child.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
   child.max_lines_visible=4
   child.size.y=child.get_minimum_size().y

func _place_column(rows: Array) -> void:
 var y=PANEL_TOP+PANEL_PAD.y
 for row in rows:
  var x=COLUMN_X
  for cell in row[1]:
   ui._place(cell[0],Rect2(x,y,cell[1],row[0]),self)
   x+=cell[1]+ROW_GAP
  y+=row[0]+ROW_GAP
 panel_rect=Rect2(COLUMN_X-PANEL_PAD.x,PANEL_TOP,COLUMN_WIDTH+PANEL_PAD.x*2,y-ROW_GAP+PANEL_PAD.y-PANEL_TOP)

func _draw() -> void:
 draw_texture_rect(Art.BACKGROUND,Rect2(0,0,1600,900),false,Palette.color(&"home.art_tint"))
 draw_rect(Rect2(0,0,1600,900),Palette.color(&"home.veil"))
 var pillar_shade=Palette.color(&"home.pillar_shade")
 for i in range(80):
  var x=i*20.0
  var opacity=0.68+0.20*absf(x-800)/800
  draw_rect(Rect2(x,0,20,900),Color(pillar_shade,opacity))
 draw_style_box(Palette.window_frame(),panel_rect)
 for x in [65,1535]:
  draw_line(Vector2(x,65),Vector2(x,835),Palette.color(&"home.rule_faint"),1)
  draw_line(Vector2(x,65),Vector2(x+(35 if x<800 else -35),65),Palette.color(&"home.rule"),2)
