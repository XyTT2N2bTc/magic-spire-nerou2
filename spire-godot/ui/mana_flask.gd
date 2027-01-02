extends RefCounted
const Palette=preload("res://ui/visual_theme.gd")
const Queries=preload("res://ui/target_queries.gd")
const ShopScreen=preload("res://ui/shop_screen.gd")
const ManaBottle=preload("res://ui/battle/mana_bottle.gd")
const DetailHint=preload("res://ui/battle/detail_hint.gd")
# The two transfers of the battle scene's bottle: the key's node, its title and the count of its turn limit.
const KEYS={
 "deposit":{"node":"FlaskDeposit","title":"存入","left":"本回合可存入%d次","limited":"limited","remaining":"remaining"},
 "withdraw":{"node":"FlaskWithdraw","title":"取出","left":"本回合可取出%d次","limited":"withdraw_limited","remaining":"withdraw_remaining"},
}

# Three places, one node name `ManaFlask`:
#  the battle scene (its hero is on the page): the bottle that shows the mana the hero can spend, with the
#   stock of the flask and the two keys beside it (_battle_bottle);
#  the shop's flask payment capsule (shop_capsule, layout coordinates; ui/shop_screen.gd FLASK_CAPSULE): the
#   flask picture at its left (FLASK_BOTTLE) and the transfer buttons at its right, full size; the balance is
#   printed once, by the capsule's payment button;
#  every other page: the flask picture with its own balance in the resource area.
# This file preloads ui/shop_screen.gd for the capsule geometry and the button fitting; that edge is
# one-way: the shop page must not preload this file back.
static func build(ui, shop_capsule: Rect2=Rect2()) -> void:
 if not ui.view.mana_flask.available: return
 var in_shop=shop_capsule.has_area()
 if not in_shop and ui.actor_targets.has("hero"):
  _battle_bottle(ui)
  return
 var panel=Control.new();panel.name="ManaFlask";panel.z_index=100;panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
 ui._place(panel,shop_capsule if in_shop else Rect2(38,697,300,87))
 var icon=TextureRect.new();icon.name="FlaskIcon";icon.tooltip_text="贴身魔瓶";icon.mouse_filter=Control.MOUSE_FILTER_STOP
 icon.texture=preload("res://assets/ui/mana-flask.svg");icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 ui._place(icon,ShopScreen.FLASK_BOTTLE if in_shop else Rect2(-3,-8,120,104),panel)
 if not in_shop:
  var value=ui._label(ui.game.number(ui.view.mana_flask.mana),25,Palette.color(&"resource.mana"));value.name="FlaskManaValue"
  value.autowrap_mode=TextServer.AUTOWRAP_OFF;value.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
  value.tooltip_text=ui.game.number(ui.view.mana_flask.mana);value.mouse_filter=Control.MOUSE_FILTER_STOP
  ui._place(value,Rect2(123,14,91,36),panel)
 for op in ["deposit","withdraw"]:
  var limit=ui.view.mana_flask.limit if op=="deposit" else ui.view.mana_flask.withdraw_limit
  if limit>0 and not in_shop:
   var left=ui.view.mana_flask.remaining if op=="deposit" else ui.view.mana_flask.withdraw_remaining
   var dots="●".repeat(left)+"○".repeat(limit-left)
   var caption=ui._kept("ui.flask."+op+"_uses","存 {dots}" if op=="deposit" else "取 {dots}",{"dots":dots})
   var uses=ui._label(caption,11,Palette.color(&"accent.primary"))
   uses.name="FlaskDepositUses" if op=="deposit" else "FlaskWithdrawUses"
   uses.tooltip_text=("本回合可存入%d次" if op=="deposit" else "本回合可取出%d次") % left;uses.mouse_filter=Control.MOUSE_FILTER_STOP
   ui._place(uses,Rect2(123,50 if op=="deposit" else 66,91,18),panel)
  var choice=_row(ui,op)
  if choice.is_empty(): continue
  var label="存入" if op=="deposit" else "取出"
  var button=ui._button(label,func():_send(ui,choice),Palette.color(&"accent.focus"))
  button.name="FlaskDeposit" if op=="deposit" else "FlaskWithdraw"
  button.disabled=not choice.valid;button.tooltip_text=_words(ui,choice)
  button.add_theme_font_size_override("font_size",14 if in_shop else 13);button.custom_minimum_size.y=28
  ui.Palette.style_button(button,Palette.color(&"accent.focus"),"quiet")
  for state in ["normal","hover","pressed","focus","disabled"]:
   var style=button.get_theme_stylebox(state);style.content_margin_left=6;style.content_margin_right=6
  if in_shop:
   ui._place(button,Rect2(shop_capsule.size.x-(132 if op=="deposit" else 68),0,62,0),panel)
   ui.Palette.fit_button(button,62,14,10)
   # The theme sets the height; centre whatever it came to.
   button.position.y=(shop_capsule.size.y-button.size.y)/2
  else:
   ui._place(button,Rect2(225,9 if op=="deposit" else 49,72,28),panel)
   ui.Palette.fit_button(button,72,13,ui.BUTTON_FONT_FLOOR)
  ui.candidate_buttons[choice.key]=button

# The bottle of the battle scene. A refresh writes into the standing one, so a commit changes only what
# moved: the liquid, the numbers and which key is greyed.
static func _battle_bottle(ui) -> void:
 var bottle=ui.layout.get_node_or_null("ManaFlask") as ManaBottle
 if bottle==null: bottle=_new_bottle(ui)
 for op in KEYS:
  var key=bottle.get_node(KEYS[op].node)
  var row=_row(ui,op)
  key.grey(row.is_empty() or not row.valid)
  var known=String(key.get_meta(&"row_key",""))
  if ui.candidate_buttons.get(known)==key: ui.candidate_buttons.erase(known)
  key.set_meta(&"row_key",String(row.get("key","")))
  if not row.is_empty(): ui.candidate_buttons[row.key]=key
 ui._show_mana(ui.view.mana)

# The bottle node is the bottle's own rect; the stock and the keys are its children beside it.
static func _new_bottle(ui) -> ManaBottle:
 var regions: Dictionary=ui.battle_regions
 var coarse=bool(regions.coarse)
 var bottle=ManaBottle.new();bottle.name="ManaFlask";bottle.z_index=100
 bottle.reduced=func():return ui.display_settings.reduced_card_motion
 ui._place(bottle,regions.mana_bottle)
 DetailHint.attach(bottle,func():return _bottle_entry(ui),&"info")
 var belly=ManaBottle.belly(regions.mana_bottle.size)
 var wide=regions.mana_bottle.size.x
 var own=_number(ui,bottle,"ManaBottleValue",30 if coarse else 26,Palette.color(&"text.body"),Rect2(4,belly.y,wide-8,0))
 var above=own.position.y-(13 if coarse else 9)
 _number(ui,bottle,"ManaBottleTemporary",24 if coarse else 16,Palette.color(&"resource.mana_temporary"),Rect2(wide*0.15,above,wide*0.7,0))
 var stock=Rect2(regions.mana_stock.position-regions.mana_bottle.position,regions.mana_stock.size)
 var caption=ui._label(ui._kept("ui.battle.flask.stock","存储"),24 if coarse else 14,Palette.color(&"text.muted"));caption.name="FlaskManaCaption"
 _centre(ui,bottle,caption,Rect2(stock.position.x,stock.position.y+stock.size.y*0.25,stock.size.x,0))
 _number(ui,bottle,"FlaskManaValue",24 if coarse else 18,Palette.color(&"text.body"),Rect2(stock.position.x,stock.position.y+stock.size.y*0.74,stock.size.x,0))
 for op in KEYS: transfer_key(ui,bottle,op,Rect2(regions["mana_"+op].position-regions.mana_bottle.position,regions["mana_"+op].size))
 return bottle

# One transfer key at `rect` of `parent`. It finds its row when it is pressed or read, so every press is judged
# by the rows of the View on the page, and it never decides anything itself.
static func transfer_key(ui, parent: Control, op: String, rect: Rect2) -> Button:
 var key=ManaBottle.Key.new();key.name=KEYS[op].node;key.plus=op=="deposit"
 key.disc=30.0 if bool(ui.battle_regions.coarse) else 18.0
 key.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
 ui._place(key,rect,parent)
 key.pressed.connect(func():_press(ui,op,key))
 DetailHint.attach(key,func():return _key_entry(ui,op),&"action")
 return key

static func _row(ui, op: String) -> Dictionary:
 return Queries.find(ui.view,"flask",{"op":op})

# Every transfer, whichever page it is on, is submitted by its row's own command with the row as payload.
static func _send(ui, row) -> void:
 ui.command_router.emit(String(row.payload.get("kind","")),row)

# What a key says about its row: the detail while the row can be used, its reason while it cannot.
static func _words(ui, row):
 return ui.detail_of(row) if row.valid else String(row.reason)

static func _press(ui, op: String, key: Button) -> void:
 var row=_row(ui,op)
 if row.is_empty() or not row.valid: return
 _send(ui,row)
 # A commit closes every detail panel. The key outlives it under the same pointer or keyboard focus, so it
 # tells anew what it can do now; a finger that lifts leaves the key and takes the panel along.
 if is_instance_valid(key) and key.is_inside_tree() and (key.is_hovered() or key.has_focus(true)): DetailHint.open(key)

# A usable key tells what the transfer does, a greyed one the row's reason and, where a turn has a limit, how
# many are left. Without a row (the enemies act, something resolves) only the title stands.
static func _key_entry(ui, op: String) -> Dictionary:
 var key: Dictionary=KEYS[op]
 var row=_row(ui,op)
 var detail=""
 if not row.is_empty():
  detail=_words(ui,row)
  # Two sentences, each translated as a whole: joined as sources they would match no entry of a language.
  if not row.valid and ui.view.mana_flask[key.limited]: detail=ui.localization.piece(detail)+"\n"+ui.localization.piece(key.left % int(ui.view.mana_flask[key.remaining]))
 return {"label":key.title,"detail":detail}

static func _bottle_entry(ui) -> Dictionary:
 var amount=func(value):return ui.game.number(value)
 return {"label":"魔力","detail":ui._kept("ui.battle.mana.detail","自身魔力 {own}\n临时魔力 {temporary}\n魔力上限 {maximum}\n存储 {stock}",
  {"own":amount.call(ui.view.mana),"temporary":amount.call(ui.view.temporary_mana),"maximum":amount.call(ui.view.mana_max),"stock":amount.call(ui.view.mana_flask.mana)})}

# The bottle's part of ui/main.gd::_show_mana: the liquid stands where the number animation does, the
# numbers state the committed amounts. Nothing happens on a page without the bottle.
static func show_mana(ui, shown: float) -> void:
 var bottle=ui.layout.get_node_or_null("ManaFlask") as ManaBottle
 if bottle==null: return
 bottle.pour(shown,ui.view.temporary_mana,ui.view.mana_max)
 var parts: Array=ui._mana_parts(ui.view.mana,ui.view.temporary_mana)
 _write(bottle.get_node("ManaBottleValue"),parts[0])
 _write(bottle.get_node("ManaBottleTemporary"),parts[1])
 _write(bottle.get_node("FlaskManaValue"),ui.game.number(ui.view.mana_flask.mana))

# A bold number with its full outline, centred on the line `row` stands at.
static func _number(ui, parent: Control, id: String, font_size: int, colour: Color, row: Rect2) -> Label:
 # The outline draws two sizes above the label's own.
 var label=ui._label("",font_size-2,colour);label.name=id
 ui._outline_bar_number(label)
 label.set_meta(&"font_from",font_size)
 _centre(ui,parent,label,row)
 return label

static func _centre(ui, parent: Control, label: Label, row: Rect2) -> void:
 label.autowrap_mode=TextServer.AUTOWRAP_OFF
 label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 ui._place(label,row,parent)
 label.position.y=row.position.y-label.size.y/2.0

# A longer number takes a smaller font, never a wider place.
static func _write(label: Label, text: String) -> void:
 if label.text==text: return
 var place=Rect2(label.position,label.size)
 label.text=text
 label.add_theme_font_size_override("font_size",Palette.fit_font_size(label.get_theme_font("font"),text,place.size.x,int(label.get_meta(&"font_from")),12))
 label.size=place.size;label.position=place.position
