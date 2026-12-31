extends Control
# The cards a commit gave, changed or took away where the page draws no face of them, shown over the page
# until the next click, tap or key (docs/spec/release-interface.md「得牌展示」). One of the drawers of
# ui/main.gd: it owns the owed notices and the open flag, this file decides when they may open, lays the
# faces out and fades them in. Display only: nothing here submits, and the one way to close it is
# ui/main.gd::_close_drawers.
const CardFace=preload("res://ui/card_face.gd")
const Motion=preload("res://ui/battle/battle_motion.gd")
const Palette=preload("res://ui/visual_theme.gd")
const CANVAS=Rect2(0,0,1600,900)
const CARD_HEIGHT=330.0
# Widest row of cards, the space between two of them, and the space that holds the arrow of a change.
const ROOM=1400.0
const GAP=36.0
const ARROW_GAP=112.0
const ARROW=Vector2(64,48)
const TITLES={
 "gained":["ui.card_reveal.title.gained","获得卡牌"],
 "changed":["ui.card_reveal.title.changed","卡牌变化"],
 "removed":["ui.card_reveal.title.removed","移除卡牌"],
 "mixed":["ui.card_reveal.title.mixed","卡牌变动"],
}
const TAGS={
 "gained":["ui.card_reveal.tag.gained","获得"],
 "changed":["ui.card_reveal.tag.changed","变化"],
 "removed":["ui.card_reveal.tag.removed","移除"],
}
const HINT=["ui.card_reveal.hint","点击任意处关闭"]
var fade: Tween

# Opens the owed notices once nothing else has the screen: a takeover, the enemy's actions, a modal page
# such as the shop's payment, or another drawer. Until then they stay owed and the host asks again.
static func open(ui) -> void:
 if ui._takeover_locked() or is_instance_valid(ui.enemy_feedback) or ui.modal_region()!=null: return
 if ui.DRAWERS.any(func(field):return bool(ui.get(field))): return
 ui._open_drawer("show_card_reveal")
 if ui.display_settings.reduced_card_motion: return
 var layer=ui.drawer_layer
 var reveal=layer.get_node("CardReveal")
 layer.modulate.a=0.0
 reveal.fade=reveal.create_tween()
 reveal.fade.tween_property(layer,"modulate:a",1.0,Motion.EXPAND).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

static func drawer(ui) -> void:
 ui._drawer_shade(CANVAS)
 var reveal=new();reveal.name="CardReveal";reveal.z_index=230
 # A press beside the cards belongs to the shade under them.
 reveal.mouse_filter=Control.MOUSE_FILTER_IGNORE
 ui._place(reveal,CANVAS)
 reveal._build(ui)

func _build(ui) -> void:
 var notices=ui.card_notices
 var kinds={}
 for notice in notices: kinds[notice.how]=true
 var mixed=kinds.size()>1
 _line(ui,"CardRevealTitle",TITLES["mixed" if mixed else notices[0].how],36,&"accent.primary",Rect2(200,190,1200,56))
 var cards=[];var gaps=[]
 for notice in notices:
  if not cards.is_empty(): gaps.append(GAP)
  if notice.how=="changed":
   # The deck entry already is the new card, so the old face is that of its type alone.
   cards.append({"type":notice.from,"uid":""});gaps.append(ARROW_GAP)
  cards.append({"type":notice.type,"uid":notice.uid})
 var slots=row(ui,self,cards,gaps,(CANVAS.size.y-CARD_HEIGHT)/2.0,"reveal_",func():ui._close_drawers();ui._refresh_drawers())
 var index=0
 for notice in notices:
  var first=Rect2(slots[index].position,slots[index].size)
  if notice.how=="changed":
   index+=1
   _arrow(ui,first.end.x,slots[index].position.x,first.get_center().y)
  var span=first.merge(Rect2(slots[index].position,slots[index].size))
  if mixed: _line(ui,"CardRevealTag_%d" % index,TAGS[notice.how],20,&"text.body",Rect2(span.position.x,span.end.y+12,span.size.x,32))
  index+=1
 _line(ui,"CardRevealHint",HINT,16,&"text.muted",Rect2(200,700,1200,28))

func _line(ui, id: String, copy: Array, font_size: int, tone: StringName, rect: Rect2) -> void:
 var label=ui._label(ui._kept(copy[0],copy[1]),font_size,Palette.color(tone));label.name=id
 label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 # A wrapping label keeps the height of its first narrow layout and would reach over the cards.
 label.autowrap_mode=TextServer.AUTOWRAP_OFF
 ui._place(label,rect,self)

func _arrow(ui, from: float, to: float, middle: float) -> void:
 var arrow=Control.new();arrow.name="CardRevealArrow";arrow.mouse_filter=Control.MOUSE_FILTER_IGNORE
 arrow.draw.connect(func():
  var head=ARROW.x*0.5;var shaft=ARROW.y*0.18;var half=ARROW.y/2.0
  arrow.draw_colored_polygon(PackedVector2Array([Vector2(0,half-shaft),Vector2(head,half-shaft),Vector2(head,0),Vector2(ARROW.x,half),Vector2(head,ARROW.y),Vector2(head,half+shaft),Vector2(0,half+shaft)]),Palette.color(&"accent.primary")))
 ui._place(arrow,Rect2(Vector2((from+to-ARROW.x)/2.0,middle-ARROW.y/2.0),ARROW),self)

# The one layout of result cards, shared with ui/departure_screen.gd::result_cards: a centred row of faces for
# `cards` ([{type,uid}]), gaps[i] being the space wanted after card i. A row wider than ROOM takes the same
# amount off every gap, so its cards stand closer, never smaller. Each face stands in a slot of its own because
# it takes the place it is built at as its resting place. Returns the slots.
static func row(ui, parent: Control, cards: Array, gaps: Array, top: float, key: String, pressed: Callable=Callable()) -> Array:
 var face=CardFace.dimensions(CARD_HEIGHT)
 var total=face.x*cards.size()
 for gap in gaps: total+=gap
 var cut=maxf(0.0,total-ROOM)/maxi(1,gaps.size())
 var left=(CANVAS.size.x-minf(total,ROOM))/2.0
 var slots=[]
 for i in range(cards.size()):
  var slot=Control.new();slot.mouse_filter=Control.MOUSE_FILTER_IGNORE
  ui._place(slot,Rect2(Vector2(left,top),face),parent)
  ui._display_card(cards[i].type,slot,pressed,key+cards[i].uid,face,cards[i].uid)
  slots.append(slot)
  if i<gaps.size(): left+=face.x+gaps[i]-cut
 return slots
