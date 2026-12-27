extends Control
const Palette=preload("res://ui/visual_theme.gd")
# Hand-drawn art of every tool data/room_services.gd::TOOLS stocks. This node is the one entry the
# shop, hand cards, rewards, the status bar and relic icons share, so a tool's picture changes here
# for all of them. The art fills the node's square (the SVG keeps its own margin); a symbol with no
# art (the return seal's scroll) keeps the drawn fallback.
const TOOL_ART={
 "shard":preload("res://assets/ui/shop/tool-shard.svg"),
 "saw":preload("res://assets/ui/shop/tool-saw.svg"),
 "picks":preload("res://assets/ui/shop/tool-picks.svg"),
 "mana_potion":preload("res://assets/ui/shop/tool-mana_potion.svg"),
 "energy_potion":preload("res://assets/ui/shop/tool-energy_potion.svg"),
 "charge_potion":preload("res://assets/ui/shop/tool-charge_potion.svg"),
 "draw_scroll":preload("res://assets/ui/shop/tool-draw_scroll.svg"),
 "mana_scroll":preload("res://assets/ui/shop/tool-mana_scroll.svg"),
 "casting_scroll":preload("res://assets/ui/shop/tool-casting_scroll.svg"),
 "lubricant_potion":preload("res://assets/ui/shop/tool-lubricant_potion.svg")
}
var kind="relic"
var symbol=""

func _ready() -> void:
 mouse_filter=Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
 var center=size/2
 if kind=="tool" and TOOL_ART.has(symbol):
  # A node drawn before it has a size keeps the old 64 px footprint: ui/card_face.gd::_apply_art_texture
  # builds its ToolGlyph unsized, and ui/card_face.gd::_layout_art sizes it only while it is visible.
  var side=minf(size.x,size.y)
  if side<=0.0: side=64.0
  draw_texture_rect(TOOL_ART[symbol],Rect2(center-Vector2(side,side)/2,Vector2(side,side)),false)
  return
 var gold=Palette.color(&"shop_glyph.trim");var cyan=Palette.color(&"shop_glyph.mana")
 draw_circle(center,30,Palette.color(&"shop_glyph.halo"))
 if kind=="card":
  var card_bg=Palette.color(&"shop_glyph.card_bg")
  for i in range(3):
   var card=Rect2(center+Vector2(-25+i*9,-27+i*5),Vector2(35,49))
   draw_style_box(Palette.surface(card_bg,gold,3),card)
  draw_line(center+Vector2(3,0),center+Vector2(17,0),cyan,3,true)
 elif kind=="tool":
  if symbol.ends_with("scroll"):
   draw_style_box(Palette.surface(Palette.color(&"shop_glyph.scroll_paper"),gold,3),Rect2(center+Vector2(-19,-21),Vector2(38,45)))
   var rod=Palette.color(&"shop_glyph.scroll_rod")
   for y in [-22,23]: draw_line(center+Vector2(-26,y),center+Vector2(26,y),rod,6,true)
   draw_arc(center,9,0,TAU,20,Palette.color(&"shop_glyph.scroll_seal"),2,true)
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
