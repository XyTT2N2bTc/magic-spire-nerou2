extends RefCounted
const Palette=preload("res://ui/visual_theme.gd")
const Queries=preload("res://ui/target_queries.gd")
const ShopScreen=preload("res://ui/shop_screen.gd")

# shop_capsule (layout coordinates) is the shop's flask payment capsule (ui/shop_screen.gd
# FLASK_CAPSULE): there the bottle sits at its left (FLASK_BOTTLE) and the transfer buttons at its
# right, full size, and the balance is printed once, by the capsule's payment button. Elsewhere the
# bottle keeps its resource-area place with its own balance.
# This file preloads ui/shop_screen.gd for the capsule geometry and the button fitting; that edge is
# one-way: the shop page must not preload this file back.
static func build(ui, shop_capsule: Rect2=Rect2()) -> void:
 if not ui.view.mana_flask.available: return
 var in_shop=shop_capsule.has_area()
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
   var caption=ui.localization.text("ui.flask."+op+"_uses","存 {dots}" if op=="deposit" else "取 {dots}",{"dots":dots})
   var uses=ui._label(caption,11,Palette.color(&"accent.primary"))
   uses.name="FlaskDepositUses" if op=="deposit" else "FlaskWithdrawUses"
   uses.tooltip_text=("本回合可存入%d次" if op=="deposit" else "本回合可取出%d次") % left;uses.mouse_filter=Control.MOUSE_FILTER_STOP
   ui._place(uses,Rect2(123,50 if op=="deposit" else 66,91,18),panel)
  var choice=Queries.find(ui.view,"flask",{"op":op})
  if choice.is_empty(): continue
  var label="存入" if op=="deposit" else "取出"
  var button=ui._button(label,func():ui.command_router.emit(String(choice.payload.get("kind","")),choice),Palette.color(&"accent.focus"))
  button.name="FlaskDeposit" if op=="deposit" else "FlaskWithdraw"
  button.disabled=not choice.valid;button.tooltip_text=ui.detail_of(choice) if choice.valid else choice.reason
  button.add_theme_font_size_override("font_size",14 if in_shop else 13);button.custom_minimum_size.y=28
  ui.Palette.style_button(button,Palette.color(&"accent.focus"),"quiet")
  if in_shop:
   for state in ["normal","hover","pressed","focus","disabled"]:
    var style=button.get_theme_stylebox(state);style.content_margin_left=6;style.content_margin_right=6
   ui._place(button,Rect2(shop_capsule.size.x-(132 if op=="deposit" else 68),0,62,0),panel)
   ui.Palette.fit_button(button,62,14,10)
   # The theme sets the height; centre whatever it came to.
   button.position.y=(shop_capsule.size.y-button.size.y)/2
  else:
   ui._place(button,Rect2(225,9 if op=="deposit" else 49,72,28),panel)
   ui.Palette.fit_button(button,72,13,ui.BUTTON_FONT_FLOOR)
  ui.candidate_buttons[choice.key]=button
