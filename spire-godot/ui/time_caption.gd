extends Control
# The clock that marks a number of turns as time, and the one line of words beside it. Every price in time
# and the time left on the rest page and its enchantment page is built here; the numbers come from the view.
const Palette=preload("res://ui/visual_theme.gd")
# Drawn instead of loaded: the colour is read while drawing, so each character's palette reaches it.
var ink: StringName=&"accent.primary"

func _draw() -> void:
 var centre=size/2.0;var radius=minf(size.x,size.y)*0.44
 var width=maxf(1.5,radius*0.17);var colour=Palette.color(ink)
 draw_arc(centre,radius,0,TAU,40,colour,width,true)
 for quarter in range(4):
  var way=Vector2.UP.rotated(TAU*quarter/4.0)
  draw_line(centre+way*radius*0.68,centre+way*radius*0.84,colour,width*0.7,true)
 draw_line(centre,centre+Vector2.UP*radius*0.58,colour,width,true)
 draw_line(centre,centre+Vector2.RIGHT.rotated(PI/6.0)*radius*0.42,colour,width,true)
 draw_circle(centre,width*0.75,colour)

# What a choice spends. `entry` is a reward row or an affix offer: `turns`, or `turns_by_rarity` where the
# price depends on what is picked next.
static func spent(ui, entry: Dictionary, font_size: int, muted: bool=false) -> HBoxContainer:
 var words=ui._kept("ui.rest.time_spent_by_rarity","普通花费{common}回合时间 · 稀有花费{rare}回合时间",entry.turns_by_rarity) if entry.has("turns_by_rarity") else ui._kept("ui.rest.time_spent","花费{turns}回合时间",{"turns":entry.turns})
 return _line(ui,"TimeSpent",words,font_size,muted)

static func time_left(ui, font_size: int) -> HBoxContainer:
 var line=_line(ui,"TimeLeft",ui._kept("ui.rest.time_left","剩余时间 {turns}回合",{"turns":ui.view.rest_left}),font_size,false)
 line.alignment=BoxContainer.ALIGNMENT_CENTER
 return line

static func _line(ui, caption: String, text: String, font_size: int, muted: bool) -> HBoxContainer:
 var line=HBoxContainer.new();line.name=caption;line.mouse_filter=Control.MOUSE_FILTER_IGNORE
 line.add_theme_constant_override("separation",roundi(font_size*0.4))
 var clock=new();clock.name="Clock";clock.mouse_filter=Control.MOUSE_FILTER_IGNORE
 if muted: clock.ink=&"text.muted"
 clock.custom_minimum_size=Vector2.ONE*roundi(font_size*1.3);clock.size_flags_vertical=Control.SIZE_SHRINK_CENTER
 line.add_child(clock)
 var words=ui._label(text,font_size,Palette.color(&"text.muted" if muted else &"text.body"));words.name="Words"
 # A wrapping label has no width of its own inside a box.
 words.autowrap_mode=TextServer.AUTOWRAP_OFF;words.size_flags_vertical=Control.SIZE_SHRINK_CENTER
 line.add_child(words)
 return line
