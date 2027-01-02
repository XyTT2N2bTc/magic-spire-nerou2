extends PanelContainer
# Overview plate of the restraint picker while it only looks (docs/spec/release-interface.md
# 「主动查看」): title, tutorial and close keys, one line per body region, the parts that carry no
# restraint and a page note. It stands where a played card stands for the other sources.
# Presenter only: every text arrives finished from ui/main.gd::_restraint_plate and every press goes
# to a handed-in callback; it reads no View, no row and no rule, and submits nothing.
#
# Built once per picker build (its data is part of the picker's layout key) and never changed in
# place. The rect is ui/battle/callout_layout.gd::plate_rect's, so the frames keep clear of it; a
# translation that needs more height scrolls inside it and is never cut.

const Palette=preload("res://ui/visual_theme.gd")
const PAD=8.0
const GAP=4.0
# Text sizes of the lines (desktop / coarse) and the width the title needs to share the key row.
const FONT_LINE={false:14,true:16}
const TITLE_ROOM=56.0

# `data`: regions [{id, text, hot}], free (part names joined, "" when none), empty (nothing worn),
# note ("" = none), pages (region ids that are tabs now, [] = one screen), tab (region id, width ->
# the picker's tab button), tutorial and close callbacks, hit and coarse.
func configure(ui, rect: Rect2, data: Dictionary) -> void:
 name="RestraintPlate"
 mouse_filter=Control.MOUSE_FILTER_STOP
 var frame=Palette.surface()
 frame.set_content_margin_all(PAD)
 add_theme_stylebox_override("panel",frame)
 var hit=float(data.hit);var coarse=bool(data.coarse);var inner=rect.size.x-PAD*2.0
 var font=int(FONT_LINE[coarse])
 var column=VBoxContainer.new();column.mouse_filter=Control.MOUSE_FILTER_IGNORE
 column.add_theme_constant_override("separation",int(GAP));add_child(column)
 var title=ui._label("拘束",font+2,Palette.color(&"accent.primary"));title.name="RestraintPlateTitle"
 title.autowrap_mode=TextServer.AUTOWRAP_OFF;title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 var keys=HBoxContainer.new();keys.mouse_filter=Control.MOUSE_FILTER_IGNORE;keys.add_theme_constant_override("separation",int(GAP))
 # Two hit-wide keys leave no room for the title on a narrow plate: it then stands on its own line.
 if inner-hit*2.0-GAP*2.0<TITLE_ROOM: column.add_child(title);keys.alignment=BoxContainer.ALIGNMENT_END
 else: keys.add_child(title)
 column.add_child(keys)
 keys.add_child(_key(ui,"RestraintTutorial","?",ui._kept("ui.battle.restraint.tutorial","教程"),hit,data.tutorial))
 keys.add_child(_key(ui,"RestraintClose","×","关闭",hit,data.close))
 var scroll=ScrollContainer.new();scroll.name="RestraintPlateScroll";scroll.mouse_filter=Control.MOUSE_FILTER_PASS
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
 column.add_child(scroll)
 var lines=VBoxContainer.new();lines.name="RestraintRegions";lines.mouse_filter=Control.MOUSE_FILTER_IGNORE
 lines.size_flags_horizontal=Control.SIZE_EXPAND_FILL;lines.add_theme_constant_override("separation",int(GAP))
 scroll.add_child(lines)
 for region in data.regions:
  if region.id in data.pages: lines.add_child(data.tab.call(String(region.id),inner))
  else: lines.add_child(_line(ui,"RestraintRegionLine_"+String(region.id),String(region.text),font,&"state.danger" if bool(region.hot) else &"text.body"))
 if bool(data.empty): lines.add_child(_line(ui,"RestraintPlateEmpty",ui._kept("ui.battle.restraint.empty","身上没有拘束具"),font,&"text.muted"))
 elif String(data.free)!="": lines.add_child(_line(ui,"RestraintPlateFree","自由："+String(data.free),font,&"text.muted"))
 if String(data.note)!="": lines.add_child(_line(ui,"RestraintPlateNote",String(data.note),font,&"accent.focus"))
 position=rect.position;size=rect.size

func _line(ui, node_name: String, text: String, font: int, token: StringName) -> Label:
 var label=ui._label(text,font,Palette.color(token));label.name=node_name
 label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 return label

func _key(ui, node_name: String, glyph: String, label: String, hit: float, press: Callable) -> Button:
 var key=ui._button(glyph,press,Palette.color(&"accent.primary"))
 key.name=node_name;key.custom_minimum_size=Vector2(hit,hit);key.focus_mode=Control.FOCUS_NONE
 key.add_theme_font_size_override("font_size",22)
 Palette.style_button(key,Palette.color(&"accent.primary"),"quiet")
 ui.DetailHint.attach(key,func():return {"label":label,"detail":""},&"nav")
 return key
