extends RefCounted
const Queries=preload("res://ui/target_queries.gd")
const Palette=preload("res://ui/visual_theme.gd")
const CardFace=preload("res://ui/card_face.gd")

static func build(ui) -> void:
 var panel=ui.view.reward_panel
 var root=Control.new();root.name="BattleRewards";root.z_index=80
 ui._place(root,Rect2(0,78,1600,822))
 preload("res://ui/reward_backdrop.gd").build(ui,root,0.94)
 var crest=TextureRect.new();crest.texture=preload("res://assets/ui/crest.svg");crest.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 ui._place(crest,Rect2(773,34,54,54),root);crest.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var title=ui._label(panel.title,36,Palette.color(&"accent.primary"));title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 ui._place(title,Rect2(250,104,1100,56),root)
 var subtitle=ui._label(panel.destination,19,Palette.color(&"text.body") if panel.stage=="done" else Palette.color(&"text.muted"))
 subtitle.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;subtitle.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 var cards=panel.get("cards",[])
 ui._place(subtitle,Rect2(270,184,1060,68 if panel.stage!="done" else (260 if cards.is_empty() else 140)),root)
 result_cards(ui,root,cards)
 if panel.stage=="card":
  var scroll=ScrollContainer.new();scroll.name="DepartureCards";scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
  ui._place(scroll,Rect2(185,268,1230,516),root)
  var contents=Control.new();contents.custom_minimum_size=Vector2(1200,ceilf(panel.entries.size()/5.0)*352)
  scroll.add_child(contents)
  for i in range(panel.entries.size()):
   var entry=panel.entries[i];var choice=Queries.fact_by_key(ui.view,entry.action_key)
   var card=preload("res://data/encyclopedia.gd").card(entry.type)
   card.uid=entry.uid if entry.uid!="" else "departure_"+entry.type
   var button=ui._card(card,Rect2((i%5)*242,floori(i/5.0)*352,224,330),func():ui.command_router.emit(String(choice.payload.get("kind","")),choice),0,contents,false,false)
   button.disabled=not entry.valid;button.name="DepartureCard_"+str(i)
   ui.candidate_buttons[choice.key]=button
  return
 var index=0
 var option_count=panel.entries.filter(func(entry):return entry.op=="choose").size()
 var start_x=(1600-(mini(option_count,4)*352-28))/2.0
 for entry in panel.entries:
  var choice=Queries.fact_by_key(ui.view,entry.action_key)
  if entry.op in ["skip","finish"]:
   var button=ui._button(entry.label,func():ui.command_router.emit(String(choice.payload.get("kind","")),choice),Palette.color(&"accent.primary"))
   button.name="DepartureContinue";ui._place(button,Rect2(650,750 if option_count==5 else 692,300,54),root)
   ui.candidate_buttons[choice.key]=button
   continue
  var color=Palette.color(&"accent.primary") if index in [2,3] else Palette.color(&"accent.focus")
  var button=ui._button("",func():ui.command_router.emit(String(choice.payload.get("kind","")),choice),color);button.disabled=not entry.valid
  button.name="DepartureOption_"+str(index)
  if index==4:
   ui._place(button,Rect2(start_x+3*352,636,324,98),root)
   var extra_title=ui._label("05 · "+entry.label,20,Palette.color(&"accent.primary"))
   ui._place(extra_title,Rect2(16,8,292,28),button)
   var extra_detail=ui._label(entry.detail if entry.valid else entry.reason,17,Palette.color(&"text.body") if entry.valid else Palette.color(&"state.danger"))
   extra_detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
   ui._place(extra_detail,Rect2(16,38,292,54),button)
   for child in button.get_children(): ui._ignore_mouse(child)
   ui.candidate_buttons[choice.key]=button
   index+=1
   continue
  ui._place(button,Rect2(start_x+index*352,286,324,338),root)
  var number=ui._label("0%d" % (index+1),40,Color(color,0.40))
  ui._place(number,Rect2(24,22,100,54),button)
  var category=ui._label(entry.label,25,color)
  ui._place(category,Rect2(24,90,276,40),button)
  var detail=ui._label(entry.detail if entry.reason=="" else entry.reason,21,Palette.color(&"text.body") if entry.valid else Palette.color(&"state.danger"))
  detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  ui._place(detail,Rect2(24,148,276,136),button)
  var select=ui._label("选择  ›",17,color);select.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
  ui._place(select,Rect2(24,293,276,25),button)
  for child in button.get_children(): ui._ignore_mouse(child)
  ui.candidate_buttons[choice.key]=button
  index+=1

# The cards the choice changed or added, in one centred row between the text and the button. A row too long for
# the page draws its cards closer together, never smaller. Each face stands in a slot of its own because it
# takes the place it is built at as its resting place.
static func result_cards(ui, root: Control, cards: Array) -> void:
 if cards.is_empty(): return
 var face=CardFace.dimensions(330)
 var stride=minf(242.0,(1400.0-face.x)/maxi(1,cards.size()-1))
 var left=800.0-(face.x+stride*(cards.size()-1))/2.0
 for i in range(cards.size()):
  var slot=Control.new();slot.mouse_filter=Control.MOUSE_FILTER_IGNORE
  ui._place(slot,Rect2(Vector2(left+i*stride,342),face),root)
  ui._display_card(cards[i].type,slot,Callable(),"departure_"+cards[i].uid,face,cards[i].uid)
