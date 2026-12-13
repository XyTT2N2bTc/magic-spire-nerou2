extends Control

const Art=preload("res://ui/pixel_art.gd")
const Palette=preload("res://ui/visual_theme.gd")
# Survives palette switches (ui/shell/game_layout.gd::begin_frame keeps it). render writes rest on
# every in-run frame: that existing update point redraws only when a painted colour changed.
# PAINT_TOKENS is exactly the tokens _draw reads; Dust reads its own token on every redraw.
const PAINT_TOKENS=[&"dungeon.base",&"dungeon.art_tint",&"dungeon.veil",&"surface.hud",&"line.hairline",&"dungeon.floor_fade"]
var painted: Array=[]
var rest=false:
 set(value):
  rest=value
  _paint()

func _paint() -> void:
 var colours=Palette.changed_colours(PAINT_TOKENS,painted)
 if colours.is_empty(): return
 painted=colours
 queue_redraw()

class Dust extends Control:
 var clock=0.0
 var pending=0.0

 func _process(delta: float) -> void:
  clock+=delta;pending+=delta
  if pending<1.0/30.0: return
  pending=fmod(pending,1.0/30.0)
  queue_redraw()

 func _draw() -> void:
  var dust=Palette.color(&"dungeon.dust")
  for i in range(16):
   var point=Vector2(400+fmod(i*173.0+clock*3,1160),160+fmod(i*71.0-clock*4+10000,245))
   draw_circle(point,1.2,Color(dust,0.12+sin(clock+i)*0.06),true,-1,true)

func _ready() -> void:
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 var dust=Dust.new();dust.name="AmbientDust"
 dust.mouse_filter=Control.MOUSE_FILTER_IGNORE
 add_child(dust)

func _draw() -> void:
 draw_rect(Rect2(Vector2.ZERO,size),Palette.color(&"dungeon.base"))
 # Align the painted floor with the actors, leaving the lower region quiet for cards.
 draw_texture_rect(Art.BACKGROUND,Rect2(0,-100,1600,900),false,Palette.color(&"dungeon.art_tint"))
 draw_rect(Rect2(0,0,1600,900),Palette.color(&"dungeon.veil"))
 # Quiet borders frame the stage while preserving the original background art.
 draw_rect(Rect2(0,62,376,838),Palette.color(&"surface.hud"))
 draw_line(Vector2(375,62),Vector2(375,900),Palette.color(&"line.hairline"),1)
 var floor_fade=Palette.color(&"dungeon.floor_fade")
 for i in range(24):
  draw_rect(Rect2(376,475+i*14,1224,14),Color(floor_fade,minf(0.98,float(i)/13.0)))
