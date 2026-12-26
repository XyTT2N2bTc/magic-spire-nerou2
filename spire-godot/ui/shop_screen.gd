extends Control
const Queries=preload("res://ui/target_queries.gd")
const Scenery=preload("res://ui/shop_scenery.gd")
const Glyph=preload("res://ui/shop_glyph.gd")
const ShopCopy=preload("res://data/shop_copy.gd")
const Palette=preload("res://ui/visual_theme.gd")
const PAYMENT_ART={
 "self":preload("res://assets/art/shop-payment-self-v1.png"),
 "sleeve":preload("res://assets/art/shop-payment-sleeve-v1.png"),
 "hand":preload("res://assets/art/shop-payment-hand-v1.png"),
 "foot":preload("res://assets/art/shop-payment-foot-v1.png")
}
const ART={
 "sign":preload("res://assets/ui/shop/shop-sign.svg"),
 "window":preload("res://assets/ui/shop/shop-window.svg"),
 "nameplate":preload("res://assets/ui/shop/shop-nameplate.svg"),
 "tag":preload("res://assets/ui/shop/shop-tag.svg"),
 "spot":preload("res://assets/ui/shop/shop-spot.svg"),
 "refresh":preload("res://assets/ui/shop/shop-act-refresh.svg"),
 "release":preload("res://assets/ui/shop/shop-act-release.svg"),
 "remove":preload("res://assets/ui/shop/shop-act-remove.svg"),
 "discard":preload("res://assets/ui/shop/shop-act-bag.svg")
}
# Page layout, in this panel's coordinates (ui/main.gd::_service_screen places it, 1552x790).
# Header: sign and title at the left, the feedback entry right of the sign, the payment notice
# between it and the two payment capsules. Left column: the merchant portrait whole (the image is
# 2:3, so is the rect) inside its window frame, the name plate under it and the speech bubble.
# Right: five cards standing on the first shelf, tools and relics on the second, services below.
const SIGN=Rect2(18,0,340,66)
# The shop name ends before the star at the sign art's right end (x 304 of 340).
const TITLE=Rect2(86,14,232,38)
const FEEDBACK=Rect2(380,17,138,32)
const NOTICE=Rect2(600,6,398,52)
const SELF_CAPSULE=Rect2(1010,10,196,44)
const FLASK_CAPSULE=Rect2(1216,10,316,44)
# ui/mana_flask.gd lays the bottle out at FLASK_BOTTLE (capsule-local) and its transfer buttons at
# the capsule's right end; the flask payment button fills the capsule's height from the bottle's
# right edge.
const FLASK_BOTTLE=Rect2(4,-2,44,48)
const FLASK_PAYMENT=Rect2(FLASK_CAPSULE.position.x+FLASK_BOTTLE.end.x,FLASK_CAPSULE.position.y,130,FLASK_CAPSULE.size.y)
const PORTRAIT=Rect2(20,88,336,504)
const WINDOW=Rect2(8,76,360,528)
const NAMEPLATE=Rect2(113,593,150,36)
const SPEECH=Rect2(18,642,340,130)
const SIDEBAR_TOGGLE=Rect2(357,216,30,58)
const WALL=Rect2(380,64,1152,612)
const VALANCE=Rect2(380,62,1152,26)
# Five card columns across the wall; a card's column runs from CARD_TOP down to the goods row.
const COLUMN=WALL.size.x/5.0
const CARD_TOP=90.0
# Real card faces are 5:8; 310 high is the largest that leaves the goods row its room.
const CARD_SIZE=Vector2(194,310)
const SHELVES=[394.0,598.0]
const GOODS_TOP=462.0
# Goods slots (_goods_x): SLOT wide, GOODS_GAP apart from 6 px inside the wall; the relics sit
# RELIC_SHIFT further right, past the divider centred in their wider gap.
const SLOT=Vector2(158,226)
const GOODS_GAP=2.0
const RELIC_SHIFT=26.0
# Price tags (_price_tag) hang TAG_DROP below the top edge of their row's shelf. Per row: the tag
# art's size, the price's width between the tag's end dots, the price font and its floor, the gap
# from the tag down to the reason line and how many lines that reason may take.
const TAG_DROP=11.0
const CARD_TAG={"tag":Vector2(132,38),"price_width":96.0,"font":17,"floor":11,"reason_gap":1.0,"reason_lines":1}
const GOODS_TAG={"tag":Vector2(120,36),"price_width":88.0,"font":16,"floor":10,"reason_gap":2.0,"reason_lines":2}
# Bottom row (_service_rect): four services SERVICE_WIDTHS wide, SERVICE_GAP apart from the wall's
# left edge, then continue to the wall's right edge.
const SERVICE_TOP=706.0
const SERVICE_HEIGHT=56.0
const SERVICE_GAP=12.0
const SERVICE_WIDTHS=[196,190,232,190]
var ui

func _ready() -> void:
 var scenery=Scenery.new();scenery.name="ShopScenery"
 scenery.wall=WALL;scenery.valance=VALANCE;scenery.shelves=SHELVES
 scenery.lanterns=[1,2,3,4].map(func(i):return WALL.position.x+i*COLUMN)
 # The 1.5 px divider is centred in the gap between the last tool and the first relic.
 var gap=(_goods_x(3)+SLOT.x+_goods_x(4))/2.0
 scenery.divider=Rect2(gap-0.75,GOODS_TOP+4,1.5,130)
 ui._place(scenery,Rect2(Vector2.ZERO,size),self)
 var sign_art=_decor("ShopSign",ART.sign,SIGN)
 _merchant()
 var title=_text("月灯杂货铺",TITLE,25,Palette.color(&"shop.sign_text"))
 title.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;_fit_line(title,TITLE.size,25,16)
 # The open sidebar covers the sign's left part, so the sign and its name hide with the merchant.
 for node in [sign_art,title]: node.visible=not ui.shop_sidebar_open
 _wallet()
 var cards=ui.view.shop.stock.filter(func(o):return o.kind=="card")
 for i in range(cards.size()): _card_offer(cards[i],Rect2(WALL.position.x+i*COLUMN,CARD_TOP,COLUMN,GOODS_TOP-CARD_TOP))
 for kind in ["tool","relic"]:
  var goods=ui.view.shop.stock.filter(func(o):return o.kind==kind)
  var first=0 if kind=="tool" else 4
  for i in range(goods.size()): _offer(goods[i],Rect2(_goods_x(first+i),GOODS_TOP,SLOT.x,SLOT.y))
  if goods.is_empty():
   var empty=_text("遗物已售罄",Rect2(_goods_x(first),GOODS_TOP+60,SLOT.x*(4 if kind=="tool" else 3),30),17,Palette.color(&"text.muted"))
   empty.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 _services()

# Tools take slots 0-3, relics 4-6 past the divider gap.
static func _goods_x(slot: int) -> float:
 return WALL.position.x+6.0+slot*(SLOT.x+GOODS_GAP)+(RELIC_SHIFT if slot>3 else 0.0)

# Decor art stretched over `rect` in `parent` (this page when null); it never takes the mouse.
func _decor(node_name: String, texture: Texture2D, rect: Rect2, parent: Control=null) -> TextureRect:
 var art=TextureRect.new();art.name=node_name;art.texture=texture
 art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.stretch_mode=TextureRect.STRETCH_SCALE
 art.mouse_filter=Control.MOUSE_FILTER_IGNORE
 ui._place(art,rect,self if parent==null else parent)
 return art

# The open sidebar takes the merchant column's place, so the portrait, frame and plate are not
# drawn beside it (the sign hides with them in _ready); the speech bubble stays.
func _merchant() -> void:
 var portrait=TextureRect.new();portrait.name="ShopkeeperPortrait"
 portrait.texture=preload("res://assets/characters/shopkeeper.png")
 portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE
 ui._place(portrait,PORTRAIT,self)
 var frame=_decor("ShopWindowFrame",ART.window,WINDOW)
 var plate=_decor("ShopNameplate",ART.nameplate,NAMEPLATE)
 var name_label=_text("店主",NAMEPLATE,17,Palette.color(&"shop.sign_text"));name_label.name="ShopkeeperName"
 name_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;name_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 _fit_line(name_label,NAMEPLATE.size,17,12)
 for node in [portrait,frame,plate,name_label]: node.visible=not ui.shop_sidebar_open
 var bubble=PanelContainer.new();bubble.name="ShopkeeperSpeech"
 var style=ui._style(Palette.color(&"shop.speech_bg"),Palette.color(&"line.border"),10)
 style.content_margin_left=18;style.content_margin_right=14;style.content_margin_top=14;style.content_margin_bottom=12
 bubble.add_theme_stylebox_override("panel",style)
 ui._place(bubble,SPEECH,self)
 # The tail points up at the name plate's centre and hides with the bubble.
 var tip=NAMEPLATE.position.x+NAMEPLATE.size.x/2-SPEECH.position.x
 var tail=Polygon2D.new();tail.color=style.bg_color
 tail.polygon=PackedVector2Array([Vector2(tip-14,1),Vector2(tip,-11),Vector2(tip+14,1)])
 var edge=Line2D.new();edge.width=1.0;edge.default_color=style.border_color
 edge.points=PackedVector2Array([Vector2(tip-14,0),Vector2(tip,-11),Vector2(tip+14,0)])
 bubble.add_child(tail);bubble.add_child(edge)
 var speech=ui._label(ui.view.shop.greeting,16,Palette.color(&"text.body"));speech.name="ShopkeeperSpeechText"
 var speech_scroll=ScrollContainer.new();speech_scroll.name="ShopkeeperSpeechScroll"
 speech_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 speech_scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL;speech_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
 speech.custom_minimum_size.x=290;speech.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 bubble.add_child(speech_scroll);speech_scroll.add_child(speech);ui._ignore_mouse(speech);ui.speech_group=bubble
 bubble.visible=ui.view.shop.greeting!="" and ui._speech_visible(ui.view.shop.greeting_id)

# Two payment capsules; the chosen one is outlined in accent.focus and lit, the other stays dark.
# The flask capsule also holds the bottle and its transfer buttons (ui/mana_flask.gd), so its
# balance is printed once, on its payment button.
func _wallet() -> void:
 for source in ["self","flask"]:
  var chosen=ui.shop_payment==source
  var capsule=Panel.new();capsule.name="ShopWallet_"+source;capsule.mouse_filter=Control.MOUSE_FILTER_IGNORE
  var plate=_round_style(Palette.color(&"surface.raised") if chosen else Palette.color(&"surface.bg"),Palette.color(&"accent.focus") if chosen else Palette.color(&"line.hairline"),2 if chosen else 1)
  capsule.add_theme_stylebox_override("panel",plate)
  ui._place(capsule,SELF_CAPSULE if source=="self" else FLASK_CAPSULE,self)
  var balance=ui.view.mana if source=="self" else ui.view.mana_flask.mana
  var label=("自身魔力 " if source=="self" else "魔瓶魔力 ")+ui.game.number(balance)
  var button=ui._button(label,func():ui.shop_payment=source;ui.render(ui.view),Palette.color(&"accent.focus"))
  button.name="ShopPayment_"+source;button.button_pressed=chosen;button.toggle_mode=true
  _flat(button,22,false)
  var ink=Palette.color(&"text.body") if chosen else Palette.color(&"text.muted")
  for key in ["font_color","font_hover_color","font_pressed_color","font_hover_pressed_color","font_focus_color"]: button.add_theme_color_override(key,ink)
  button.add_theme_font_size_override("font_size",16)
  var rect=SELF_CAPSULE if source=="self" else FLASK_PAYMENT
  ui._place(button,rect,self)
  _fit_button(button,rect.size.x,16,12)
 var payment_note=ui.view.shop.payment_notices.get(ui.shop_payment,"")
 if payment_note!="":
  var notice=ui._label(payment_note,14,Palette.color(&"state.danger"))
  notice.name="ShopPaymentNotice";notice.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
  notice.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
  _put(notice,NOTICE,self)
  _fit_lines(notice,NOTICE.size,2,14,11)

func _text(text: String, rect: Rect2, font: int, color: Color) -> Label:
 return _put(ui._label(text,font,color),rect,self)

# Places a label at rect, sized before it enters the tree: a wrapping label that enters at zero
# width measures one glyph per line, and a Control never shrinks back below a size it once took.
# The fit helpers below end by restoring the box after changing the font, for the same reason.
func _put(label: Label, rect: Rect2, parent: Control) -> Label:
 label.size=rect.size
 ui._place(label,rect,parent)
 return label

# Bottom row: four services with their icons, then the primary continue button.
func _services() -> void:
 var refresh=Queries.find(ui.view,"service_refresh",{"payment":ui.shop_payment})
 var refresh_button=_service_button(ui.localization.text("ui.shop.refresh","刷新 · {price}魔力",{"price":ui.game.number(refresh.mana)}),ART.refresh,0,func():ui.command_router.emit(String(refresh.payload.get("kind","")),refresh))
 refresh_button.name="ShopRefresh";refresh_button.disabled=not refresh.valid
 refresh_button.tooltip_text=ui.detail_of(refresh) if refresh.valid else refresh.reason
 ui.candidate_buttons[refresh.key]=refresh_button
 _service_button("拘束解除",ART.release,1,_open_service.bind("release")).name="ShopRelease"
 var remove=_service_button("删牌服务 · %s魔力" % ui.game.number(ui.view.shop.remove_price),ART.remove,2,_open_service.bind("remove"));remove.name="ShopRemove"
 remove.disabled=ui.view.shop.remove_used
 if remove.disabled:
  remove.text="删牌服务 · 已使用";_fit_button(remove,SERVICE_WIDTHS[2],16,12)
 _service_button("整理道具",ART.discard,3,_open_service.bind("discard")).name="ShopInventory"
 var leave=Queries.select(ui.view,"service_flow")[0]
 var button=ui._button("继续旅程 →",func():ui.command_router.emit(String(leave.payload.get("kind","")),leave),Palette.color(&"accent.primary"));button.name="ShopLeave"
 Palette.style_button(button,Palette.color(&"accent.primary"),"primary")
 var solid=Palette.color(&"accent.primary")
 for state in ["normal","hover","pressed","disabled"]:
  var style: StyleBoxFlat=button.get_theme_stylebox(state)
  style.set_corner_radius_all(8)
  if state!="disabled": style.bg_color=solid if state=="normal" else (solid.lightened(0.12) if state=="hover" else solid.darkened(0.15))
 button.get_theme_stylebox("focus").set_corner_radius_all(8)
 button.add_theme_color_override("font_focus_color",Palette.color(&"text.on_accent"))
 button.add_theme_font_size_override("font_size",19)
 var rect=_service_rect(SERVICE_WIDTHS.size())
 ui.candidate_buttons[leave.key]=button;ui._place(button,rect,self)
 _fit_button(button,rect.size.x,19,14)

# Bottom-row slot `slot`: the services at SERVICE_WIDTHS, SERVICE_GAP apart from the wall's left
# edge; the slot after them (continue) runs on to the wall's right edge.
static func _service_rect(slot: int) -> Rect2:
 var x=WALL.position.x
 for i in range(slot): x+=SERVICE_WIDTHS[i]+SERVICE_GAP
 return Rect2(x,SERVICE_TOP,float(SERVICE_WIDTHS[slot]) if slot<SERVICE_WIDTHS.size() else WALL.end.x-x,SERVICE_HEIGHT)

# A service that opens its drawer (release, remove, discard) in ui/main.gd::_refresh_drawers.
func _open_service(mode: String) -> void:
 ui.shop_service_mode=mode
 ui._open_drawer("show_shop_service")

# A raised service button in bottom-row slot `slot`, its white icon tinted by accent.primary (greyed
# when disabled); a label that does not fit steps its font down instead of widening the button.
func _service_button(label: String, icon: Texture2D, slot: int, fn: Callable) -> Button:
 var button=ui._button(label,fn,Palette.color(&"accent.primary"))
 var rect=_service_rect(slot)
 for state in ["normal","hover","pressed","focus","disabled"]:
  var style=Palette.button_style(state,Palette.color(&"accent.primary"))
  style.set_corner_radius_all(8);style.content_margin_left=16;style.content_margin_right=12
  if state!="focus": style.set_border_width_all(1)
  if state=="normal": style.bg_color=Palette.color(&"surface.raised");style.border_color=Palette.color(&"line.hairline")
  if state=="hover": style.bg_color=Palette.color(&"surface.raised").lightened(0.08)
  button.add_theme_stylebox_override(state,style)
 button.icon=icon;button.expand_icon=false;button.alignment=HORIZONTAL_ALIGNMENT_LEFT
 button.add_theme_constant_override("icon_max_width",26);button.add_theme_constant_override("h_separation",10)
 for key in ["icon_normal_color","icon_hover_color","icon_pressed_color","icon_focus_color","icon_hover_pressed_color"]: button.add_theme_color_override(key,Palette.color(&"accent.primary"))
 button.add_theme_color_override("icon_disabled_color",Palette.color(&"button.disabled_text"))
 button.add_theme_font_size_override("font_size",16)
 ui._place(button,rect,self)
 _fit_button(button,rect.size.x,16,12)
 return button

func _card_offer(offer: Dictionary, column: Rect2) -> void:
 var candidate=Queries.find(ui.view,"service",{"op":"take","index":offer.index,"payment":ui.shop_payment})
 var box=Control.new();box.name="ShopColumn%d" % offer.index;box.mouse_filter=Control.MOUSE_FILTER_IGNORE
 ui._place(box,column,self)
 var button=ui._display_card(offer.type,box,func():
  if not candidate.is_empty(): ui.command_router.emit(String(candidate.payload.get("kind","")),candidate),"shop_"+str(offer.index),CARD_SIZE)
 button.position.x=(column.size.x-button.size.x)/2
 button.name="ShopOffer%d" % offer.index
 button.disabled=offer.taken or not candidate.get("valid",false)
 if not offer.taken: ui.candidate_buttons[candidate.key]=button
 if not offer.taken: _connect_chatter(button,candidate)
 button.modulate=Palette.color(&"shop.disabled_tint") if button.disabled else Color.WHITE
 # The price tag hangs from the first shelf's front edge under the card.
 _price_tag(box,offer,candidate,SHELVES[0],CARD_TAG,"ShopPrice%d" % offer.index)

# The price tag of one stock offer, centred in `parent` (a card's column, a goods slot), whose top is
# at panel y parent.position.y: the tag art TAG_DROP below the top of the shelf at panel y `shelf`;
# the price (the sold-out mark once taken) centred between the tag's end dots, 7 px below its top and
# 2 px above its foot, stepped down to spec.floor and past that widening the tag (_widen_tag, at most
# to 2 px inside the parent); then the reason the offer cannot be taken, from spec.reason_gap under
# the tag to the parent's foot. Cards and goods differ only in `spec` (CARD_TAG, GOODS_TAG) and the
# price's node name.
func _price_tag(parent: Control, offer: Dictionary, candidate: Dictionary, shelf: float, spec: Dictionary, price_name: String) -> void:
 var centre=parent.size.x/2
 var tag=_decor("ShopPriceTag",ART.tag,Rect2(centre-spec.tag.x/2,shelf+TAG_DROP-parent.position.y,spec.tag.x,spec.tag.y),parent)
 # Only relics carry required_payment (core/room_services.gd::view); the rest price in mana.
 var currency="魔瓶魔力" if offer.get("required_payment","")=="flask" else "魔力"
 var price=ui._label("售罄" if offer.taken else "%s %s" % [ui.game.number(offer.price),currency],spec.font,_price_colour(offer.taken,candidate))
 price.name=price_name;price.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 price.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;price.autowrap_mode=TextServer.AUTOWRAP_OFF
 var price_box=Rect2(centre-spec.price_width/2,tag.position.y+7,spec.price_width,spec.tag.y-9)
 _put(price,price_box,parent)
 _fit_line(price,price_box.size,spec.font,spec.floor)
 _widen_tag(tag,price,price_box,parent.size.x-4)
 if offer.taken or candidate.valid or candidate.get("reason_scope","")=="payment": return
 var reason=ui._label(candidate.reason,12,Palette.color(&"state.danger"))
 reason.name="ShopReason";reason.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 var top=tag.position.y+spec.tag.y+spec.reason_gap
 var reason_box=Rect2(2,top,parent.size.x-4,parent.size.y-top)
 if spec.reason_lines==1:
  reason.autowrap_mode=TextServer.AUTOWRAP_OFF
  _put(reason,reason_box,parent)
  _fit_line(reason,reason_box.size,12,9)
 else:
  _put(reason,reason_box,parent)
  _fit_lines(reason,reason_box.size,spec.reason_lines,12,9)

# One price colour for every stock offer (cards in _card_offer, tools and relics in _offer): sold out
# reads text.muted, an offer that cannot be taken reads state.danger, a payable one resource.mana.
static func _price_colour(taken: bool, candidate: Dictionary) -> Color:
 if taken: return Palette.color(&"text.muted")
 return Palette.color(&"resource.mana") if candidate.get("valid",false) else Palette.color(&"state.danger")

# A tool or relic slot is one clickable area with no plate of its own: the spotlight, icon, name,
# rarity, price tag and reason all sit inside it. Hover and keyboard focus brighten the spotlight
# and outline the slot; an offer that cannot be bought dims its icon, a sold-out one dims the slot.
func _offer(offer: Dictionary, rect: Rect2) -> void:
 var candidate=Queries.find(ui.view,"service",{"op":"take","index":offer.index,"payment":ui.shop_payment})
 var button=ui._button("",func():
  if not candidate.is_empty(): ui.command_router.emit(String(candidate.payload.get("kind","")),candidate),Palette.color(&"accent.primary"))
 button.name="ShopOffer%d" % offer.index
 button.disabled=offer.taken or not candidate.get("valid",false)
 button.tooltip_text=offer.name+"\n"+offer.detail+("" if candidate.get("valid",false) or candidate.get("reason_scope","")=="payment" else "\n"+candidate.get("reason","已售罄"))
 _flat(button,10,true)
 ui._place(button,rect,self)
 if not offer.taken: ui.candidate_buttons[candidate.key]=button
 if not offer.taken: _connect_chatter(button,candidate)
 var spot=_decor("ShopSpot",ART.spot,Rect2(4,0,rect.size.x-8,118),button)
 _light(spot,false)
 var glyph: Control
 if offer.kind=="relic":
  glyph=preload("res://ui/relic_icon.gd").new();glyph.relic={"id":offer.type}
 else:
  glyph=Glyph.new();glyph.kind=offer.kind;glyph.symbol=offer.type
 var icon=Rect2((rect.size.x-88)/2,20,88,88)
 ui._place(glyph,icon,button)
 if offer.kind=="relic":
  var rarity=ui._label(offer.rarity_name,12,ui.CardFace.rarity_colors[offer.rarity])
  rarity.name="RelicRarity";rarity.autowrap_mode=TextServer.AUTOWRAP_OFF
  var rarity_box=Rect2(6,2,rect.size.x-12,17)
  _put(rarity,rarity_box,button)
  _fit_line(rarity,rarity_box.size,12,9)
 var name_label=ui._label(offer.name,16,Palette.color(&"text.body") if not offer.taken else Palette.color(&"text.muted"))
 name_label.name="ShopGoodsName";name_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 name_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 # The name sits right under the icon.
 var name_box=Rect2(2,icon.end.y,rect.size.x-4,38)
 _put(name_label,name_box,button)
 _fit_name(name_label,name_box.size)
 _price_tag(button,offer,candidate,SHELVES[1],GOODS_TAG,"ShopGoodsPrice")
 if offer.taken: button.modulate=Palette.color(&"shop.taken_tint")
 elif button.disabled: glyph.modulate=Palette.color(&"shop.disabled_tint")
 for pair in [[button.mouse_entered,true],[button.mouse_exited,false],[button.focus_entered,true],[button.focus_exited,false]]:
  var lit=pair[1]
  pair[0].connect(func():_light(spot,lit or button.has_focus()))

static func _light(spot: TextureRect, lit: bool) -> void:
 var glow=Palette.color(&"accent.primary");glow.a=1.0 if lit else 0.6
 spot.modulate=glow

# Transparent at rest; hover shows a faint wash (outlined in accent.primary for a goods slot, bare
# inside a payment capsule, whose own plate carries the outline), keyboard focus an accent.focus
# outline. A pressed payment toggle stays bare: its capsule already marks the choice.
static func _flat(button: Button, radius: int, outline: bool) -> void:
 var clear=Palette.color(&"accent.primary");clear.a=0.0
 var wash=Palette.color(&"accent.primary");wash.a=0.08
 for state in ["normal","disabled"]: button.add_theme_stylebox_override(state,StyleBoxEmpty.new())
 for state in ["hover","pressed","hover_pressed"]: button.add_theme_stylebox_override(state,_round_style(wash,Palette.color(&"accent.primary"),1 if outline else 0,radius))
 if not outline: button.add_theme_stylebox_override("pressed",StyleBoxEmpty.new())
 button.add_theme_stylebox_override("focus",_round_style(clear,Palette.color(&"accent.focus"),2,radius))

static func _round_style(bg: Color, border: Color, width: int, radius: int=22) -> StyleBoxFlat:
 var style=StyleBoxFlat.new();style.bg_color=bg;style.border_color=border
 style.set_border_width_all(width);style.set_corner_radius_all(radius)
 return style

# A one-line label in `box` steps its font down until the text's width fits, never below the floor,
# then stops wrapping and takes the box back (see _put).
static func _fit_line(label: Label, box: Vector2, from: int, floor_size: int) -> void:
 var font=label.get_theme_font("font")
 var font_size=from
 while font_size>floor_size and font.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>box.x: font_size-=1
 label.add_theme_font_size_override("font_size",font_size)
 label.autowrap_mode=TextServer.AUTOWRAP_OFF
 label.size=box

# A price still wider than its box at the floor size (the English sold-out mark) widens its tag
# about the centre, keeping the price's margins to the tag's end dots, up to `widest`, instead of
# running over the dots.
static func _widen_tag(tag: TextureRect, price: Label, box: Rect2, widest: float) -> void:
 var need=ceilf(price.get_theme_font("font").get_string_size(price.text,HORIZONTAL_ALIGNMENT_LEFT,-1,price.get_theme_font_size("font_size")).x)
 if need<=box.size.x: return
 var margin=tag.size.x-box.size.x
 var width=minf(need,widest-margin)
 var centre=box.get_center().x
 tag.position.x=centre-(width+margin)/2.0;tag.size.x=width+margin
 price.position.x=centre-width/2.0;price.size.x=width

# A wrapping label in `box` steps its font down until it needs at most `lines` lines: it counts lines
# where _fit_line measures width.
static func _fit_lines(label: Label, box: Vector2, lines: int, from: int, floor_size: int) -> void:
 label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 var font_size=from
 label.add_theme_font_size_override("font_size",font_size)
 label.size=box
 while font_size>floor_size and label.get_line_count()>lines:
  font_size-=1;label.add_theme_font_size_override("font_size",font_size)
 label.size=box

# Goods names do not step: 16 px on one line, or else 13 px over at most two lines, never cut.
static func _fit_name(label: Label, box: Vector2) -> void:
 var one_line=label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x<=box.x
 label.add_theme_font_size_override("font_size",16 if one_line else 13)
 label.autowrap_mode=TextServer.AUTOWRAP_OFF if one_line else TextServer.AUTOWRAP_WORD_SMART
 label.size=box

# A button steps its font down until its minimum width (text, icon and margins, where the label
# helpers measure the text alone) fits `width`, never below the floor, then takes that width.
static func _fit_button(button: Button, width: float, from: int, floor_size: int) -> void:
 var font_size=from
 button.add_theme_font_size_override("font_size",font_size)
 while font_size>floor_size and button.get_minimum_size().x>width:
  font_size-=1;button.add_theme_font_size_override("font_size",font_size)
 button.size.x=width

func _connect_chatter(control: Control, candidate: Dictionary) -> void:
 control.mouse_entered.connect(func():ui._shop_chatter(_chatter_pool(ui,candidate)))

static func _chatter_pool(ui, candidate: Dictionary) -> Array:
 var payment=str(candidate.payload.get("payment",ui.shop_payment))
 var required=float(candidate.mana_payment.flask_mana if payment=="flask" else candidate.mana_payment.mana)
 var balance=float(ui.view.mana_flask.mana if payment=="flask" else ui.view.mana)
 return ShopCopy.chatter_pool(payment,int(ui.view.arms),balance<required,str(candidate.get("copy_context","")))

static func services(ui, parent: VBoxContainer) -> void:
 var group={"release":"service_release","remove":"service_remove","discard":"item"}[ui.shop_service_mode]
 var offers=Queries.select(ui.view,group).filter(func(c):return c.payload.get("payment",ui.shop_payment)==ui.shop_payment)
 if offers.any(func(c):return c.get("reason_scope","")=="payment"):
  var notice=ui._label(ui.view.shop.payment_notices.get(ui.shop_payment,""),15,Palette.color(&"state.danger"))
  notice.name="ShopServicePaymentNotice";parent.add_child(notice)
 if ui.shop_service_mode=="discard": offers=Queries.select(ui.view,"item",{"kind":"item_discard"})
 if ui.shop_service_mode=="release":
  parent.add_child(ui._label("选择一件交给店主。开锁与复合处理会在价格中列明。",16,Palette.color(&"accent.focus")))
 elif ui.shop_service_mode=="remove": parent.add_child(ui._label("永久移除一张牌，本店仅一次。本次%s魔力。" % ui.game.number(ui.view.shop.remove_price),16,Palette.color(&"resource.mana")))
 var scroll=ui._scroll(parent)
 if offers.is_empty():
  scroll.add_child(ui._label({"release":"当前全身自由。","remove":"本店的删牌服务已使用。","discard":"道具栏为空。"}[ui.shop_service_mode],18,Palette.color(&"text.muted")));return
 if ui.shop_service_mode=="remove":
  var grid=GridContainer.new();grid.columns=3;grid.add_theme_constant_override("h_separation",18);scroll.add_child(grid)
  for c in offers:
   var entry=ui.view.deck_cards.filter(func(e):return e.uid==c.payload.uid)[0]
   var box=VBoxContainer.new();grid.add_child(box)
   var live=ui.game.live_card_text_set([{"type":entry.type,"uid":entry.uid}])
   var source={}
   source.merge(live.texts.get(entry.type,{}),true)
   source.merge(live.instances.get(entry.uid,{}),true)
   var face=ui._display_card(entry.type,box,func():ui.command_router.emit(String(c.payload.get("kind","")),c),"remove_"+entry.uid,Vector2(226,290),entry.uid,true,source)
   face.disabled=not c.valid;ui.candidate_buttons[c.key]=face
   face.mouse_entered.connect(func():ui._shop_chatter(_chatter_pool(ui,c)))
   box.add_child(ui._label(ui.game.number(c.mana)+("魔瓶魔力" if ui.shop_payment=="flask" else "魔力"),16,Palette.color(&"resource.mana")))
   if not c.valid and c.get("reason_scope","")!="payment": box.add_child(ui._label(c.reason,13,Palette.color(&"state.danger")))
  return
 for c in offers:
  var card=PanelContainer.new();card.add_theme_stylebox_override("panel",ui._style(Palette.color(&"shop.service_card_bg"),Palette.color(&"accent.primary").darkened(0.4)))
  scroll.add_child(card)
  var body=VBoxContainer.new();body.add_theme_constant_override("separation",7);card.add_child(body)
  if ui.shop_service_mode=="release":
   var jobs=ui.view.shop.release_jobs.filter(func(j):return j.id==c.payload.target)
   if not jobs.is_empty(): body.add_child(ui._label(jobs[0].location,14,Palette.color(&"accent.focus")))
  ui._action_row(body,c)
  var action=ui.candidate_buttons.get(c.key)
  if is_instance_valid(action): action.mouse_entered.connect(func():ui._shop_chatter(_chatter_pool(ui,c)))

static func payment_overlay(ui) -> void:
 var scene=ui.view.shop.get("performance",{})
 if scene.is_empty() or scene.get("id","")==ui.shop_performance_seen: return
 var method=str(scene.get("method",""))
 if not PAYMENT_ART.has(method): return
 var overlay=Control.new();overlay.name="ShopPaymentPerformance";overlay.z_index=280
 overlay.mouse_filter=Control.MOUSE_FILTER_STOP
 ui._place(overlay,Rect2(0,0,1600,900),ui.layout)
 var shade=ColorRect.new();shade.color=Palette.color(&"shop.performance_shade");shade.mouse_filter=Control.MOUSE_FILTER_STOP
 ui._place(shade,Rect2(0,0,1600,900),overlay)
 var panel=PanelContainer.new();panel.name="ShopPaymentPerformancePanel"
 panel.add_theme_stylebox_override("panel",ui._style(Palette.color(&"shop.performance_bg"),Palette.color(&"accent.primary")))
 ui._place(panel,Rect2(315,125,970,650),overlay)
 var row=HBoxContainer.new();row.add_theme_constant_override("separation",24);panel.add_child(row)
 var art=TextureRect.new();art.name="ShopPaymentPerformanceArt";art.texture=PAYMENT_ART[method]
 art.custom_minimum_size=Vector2(500,600);art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;art.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 art.mouse_filter=Control.MOUSE_FILTER_IGNORE;row.add_child(art)
 var copy=VBoxContainer.new();copy.add_theme_constant_override("separation",18);copy.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(copy)
 var title=ui._label(scene.get("title","付款"),27,Palette.color(&"accent.primary"));title.name="ShopPaymentPerformanceTitle";copy.add_child(title)
 copy.add_child(HSeparator.new())
 var scroll=ScrollContainer.new();scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;copy.add_child(scroll)
 var text=ui._label(scene.get("text",""),17,Palette.color(&"text.body"));text.name="ShopPaymentPerformanceText"
 text.size_flags_horizontal=Control.SIZE_EXPAND_FILL;scroll.add_child(text)
 var id=str(scene.id)
 var close=ui._button(scene.get("button","收下商品"),func():ui.shop_performance_seen=id;ui.render(ui.view),Palette.color(&"accent.focus"))
 close.name="ShopPaymentContinue";copy.add_child(close)
