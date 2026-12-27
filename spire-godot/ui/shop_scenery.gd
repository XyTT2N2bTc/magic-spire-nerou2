extends Control
const Palette=preload("res://ui/visual_theme.gd")
const ART={
 "backwall":preload("res://assets/ui/shop/shop-backwall.svg"),
 "valance":preload("res://assets/ui/shop/shop-valance.svg"),
 "shelf":preload("res://assets/ui/shop/shop-shelf.svg"),
 "lantern":preload("res://assets/ui/shop/shop-lantern.svg")
}

# Decor layer behind the whole shop page; it only draws and never takes the mouse.
# Wood, gold and lamp light are fixed warm colours inside the SVGs. The valance and the back-wall
# line work are white art tinted here by accent.primary, so both characters share one set of art.
# ui/shop_screen.gd writes the rows below before the node enters the tree; they are the same
# numbers it lays the goods out on, so a shelf always sits under its row.
var wall=Rect2()
var valance=Rect2()
var shelves: Array=[]
var lanterns: Array=[]
var divider=Rect2()
# A draw call keeps only a texture's RID, so the generated gradients live as long as this node;
# a gradient made inside _draw would be freed on return and draw as a blank white texture.
var _shade: GradientTexture2D
var _wall: GradientTexture2D
var _line: GradientTexture2D

func _ready() -> void:
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 _shade=_vertical(Palette.color(&"shop_scenery.shade"))
 _wall=_radial(Palette.color(&"surface.raised"),Palette.color(&"surface.bg"))
 _line=_divider(Palette.color(&"accent.primary"))

func _draw() -> void:
 var panel=Palette.surface(Palette.color(&"surface.panel"),Palette.color(&"line.border"),8)
 panel.shadow_size=12;panel.shadow_color=Palette.color(&"shadow.window")
 draw_style_box(panel,Rect2(Vector2.ZERO,size))
 draw_texture_rect(_shade,Rect2(Vector2(1,1),size-Vector2(2,2)),false)
 var header=StyleBoxFlat.new();header.bg_color=Palette.color(&"surface.hud")
 header.corner_radius_top_left=7;header.corner_radius_top_right=7
 draw_style_box(header,Rect2(1.5,1.5,size.x-3,62))
 draw_line(Vector2(1.5,63.5),Vector2(size.x-1.5,63.5),Palette.color(&"line.hairline"),1)
 draw_texture_rect(_wall,wall,false)
 var tint=Palette.color(&"accent.primary")
 draw_texture_rect(ART.backwall,wall,false,_alpha(tint,0.75))
 draw_texture_rect(ART.valance,valance,false,_alpha(tint,0.7))
 for x in lanterns: draw_texture_rect(ART.lantern,Rect2(x-17,valance.position.y-2,34,56),false)
 if divider.has_area(): draw_texture_rect(_line,divider,false)
 for y in shelves: draw_texture_rect(ART.shelf,Rect2(wall.position.x,y,wall.size.x,30),false)

static func _alpha(colour: Color, alpha: float) -> Color:
 colour.a=alpha
 return colour

# The shade token darkens the top of the page and, a little less, its foot.
static func _vertical(shade: Color) -> GradientTexture2D:
 var gradient=Gradient.new()
 gradient.offsets=PackedFloat32Array([0.0,0.22,0.7,1.0])
 gradient.colors=PackedColorArray([shade,_alpha(shade,0.0),_alpha(shade,0.0),_alpha(shade,shade.a*0.75)])
 var texture=GradientTexture2D.new();texture.gradient=gradient
 texture.fill_from=Vector2(0,0);texture.fill_to=Vector2(0,1)
 return texture

# Back wall: raised colour around the upper middle fading to the page background at the edges.
static func _radial(inner: Color, outer: Color) -> GradientTexture2D:
 var gradient=Gradient.new()
 gradient.offsets=PackedFloat32Array([0.0,1.0]);gradient.colors=PackedColorArray([inner,outer])
 var texture=GradientTexture2D.new();texture.gradient=gradient
 texture.fill=GradientTexture2D.FILL_RADIAL
 texture.fill_from=Vector2(0.5,0.3);texture.fill_to=Vector2(0.5,1.25)
 return texture

# The thin line between tools and relics fades out at both ends.
static func _divider(tint: Color) -> GradientTexture2D:
 var gradient=Gradient.new()
 gradient.offsets=PackedFloat32Array([0.0,0.5,1.0])
 gradient.colors=PackedColorArray([_alpha(tint,0.0),_alpha(tint,0.8),_alpha(tint,0.0)])
 var texture=GradientTexture2D.new();texture.gradient=gradient
 texture.fill_from=Vector2(0,0);texture.fill_to=Vector2(0,1)
 return texture
