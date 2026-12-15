extends Control
const Palette=preload("res://ui/visual_theme.gd")
var kind="relic"
var symbol=""

func _ready() -> void:
 mouse_filter=Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
 var center=size/2
 var gold=Palette.color(&"shop_glyph.trim");var cyan=Palette.color(&"shop_glyph.mana")
 draw_circle(center,30,Palette.color(&"shop_glyph.halo"))
 if kind=="card":
  var card_bg=Palette.color(&"shop_glyph.card_bg")
  for i in range(3):
   var card=Rect2(center+Vector2(-25+i*9,-27+i*5),Vector2(35,49))
   draw_style_box(Palette.surface(card_bg,gold,3),card)
  draw_line(center+Vector2(3,0),center+Vector2(17,0),cyan,3,true)
 elif kind=="tool":
  if symbol.ends_with("potion"):
   draw_rect(Rect2(center+Vector2(-8,-27),Vector2(16,13)),gold)
   var neck=Palette.color(&"shop_glyph.flask_neck")
   draw_line(center+Vector2(-7,-14),center+Vector2(-17,-3),neck,3,true)
   draw_line(center+Vector2(7,-14),center+Vector2(17,-3),neck,3,true)
   draw_circle(center+Vector2(0,8),21,Palette.color(&"shop_glyph.flask_glass"))
   draw_circle(center+Vector2(0,10),17,{"mana_potion":cyan,"energy_potion":gold,"charge_potion":Palette.color(&"shop_glyph.charge_potion"),"lubricant_potion":Palette.color(&"shop_glyph.lubricant_potion")}.get(symbol,cyan))
   draw_line(center+Vector2(-9,0),center+Vector2(-12,9),Palette.color(&"shop_glyph.flask_shine"),3,true)
  elif symbol.ends_with("scroll"):
   draw_style_box(Palette.surface(Palette.color(&"shop_glyph.scroll_paper"),gold,3),Rect2(center+Vector2(-19,-21),Vector2(38,45)))
   var rod=Palette.color(&"shop_glyph.scroll_rod")
   for y in [-22,23]: draw_line(center+Vector2(-26,y),center+Vector2(26,y),rod,6,true)
   draw_arc(center,9,0,TAU,20,Palette.color(&"shop_glyph.scroll_seal"),2,true)
  elif symbol=="shard":
   draw_colored_polygon(PackedVector2Array([center+Vector2(-20,19),center+Vector2(-8,-24),center+Vector2(20,8)]),Palette.color(&"shop_glyph.shard_face"))
   draw_line(center+Vector2(-8,-24),center+Vector2(2,12),Palette.color(&"shop_glyph.shard_edge"),2,true)
  elif symbol=="saw":
   draw_line(center+Vector2(-25,21),center+Vector2(15,-18),Palette.color(&"shop_glyph.saw_blade"),12,true)
   draw_arc(center+Vector2(22,-23),12,0,TAU,24,gold,5,true)
   var teeth=Palette.color(&"shop_glyph.saw_teeth")
   for n in range(5): draw_line(center+Vector2(-22+n*6,20-n*6),center+Vector2(-15+n*6,21-n*6),teeth,3,true)
  else:
   draw_line(center+Vector2(-23,22),center+Vector2(14,-19),gold,4,true)
   draw_arc(center+Vector2(17,-19),8,PI,TAU*1.25,22,gold,4,true)
   draw_line(center+Vector2(-14,25),center+Vector2(23,-12),Palette.color(&"shop_glyph.tool_shaft"),3,true)
 else:
  draw_arc(center,28,0,TAU,36,gold,2,true)
  var diamond=PackedVector2Array([center+Vector2(0,-24),center+Vector2(18,0),center+Vector2(0,24),center+Vector2(-18,0)])
  draw_colored_polygon(diamond,cyan.darkened(0.4));diamond.append(diamond[0]);draw_polyline(diamond,gold,2,true)
  draw_line(center+Vector2(0,-24),center+Vector2(0,24),cyan,2,true)
  draw_circle(center+Vector2(-5,-7),4,Palette.color(&"shop_glyph.relic_glint"))
