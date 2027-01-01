extends PanelContainer
# The one detail card the restraint picker pins while it only looks (docs/spec/release-interface.md
# 「主动查看」): what the equipment projection says of one piece, and under it the keys that piece has
# on this page. Presenter only: the entry comes from ui/battle/restraint_picker.gd::_refresh_detail,
# which also places the card; costs, results, availability and reasons are the handed-in rows' own
# words. It reads no View, judges nothing and submits nothing: a key calls back.
#
# An entry that changed rebuilds the card at once; the same entry again leaves every node alone.

const Palette=preload("res://ui/visual_theme.gd")
# Width, greatest height and text size (desktop / coarse): a longer text scrolls above the keys.
const WIDTH={false:320.0,true:420.0}
const HEIGHT={false:440.0,true:640.0}
const FONT={false:14,true:16}
const PAD=12.0
const GAP=6.0

var release: Callable=Callable()
var cast: Callable=Callable()
var _entry: Dictionary={}
var _keys: Array=[]

# `entry`: name, places (part names), piece (an equipment projection entry), row (the bare-hand row or
# {}), reason (why there is no such row, "" where the page has none at all), fire (the fireball
# self-release row or {}), number (the host's number formatter), hit, coarse. True when it changed.
func configure(ui, entry: Dictionary) -> bool:
 if entry==_entry: return false
 _entry=entry;_keys=[]
 name="RestraintDetail"
 mouse_filter=Control.MOUSE_FILTER_STOP
 for child in get_children():
  remove_child(child);child.queue_free()
 var frame=Palette.surface(Palette.color(&"surface.bg"),Palette.color(&"accent.focus"))
 frame.set_content_margin_all(PAD)
 add_theme_stylebox_override("panel",frame)
 var coarse=bool(entry.coarse);var font=int(FONT[coarse]);var inner=float(WIDTH[coarse])-PAD*2.0
 var column=VBoxContainer.new();column.mouse_filter=Control.MOUSE_FILTER_IGNORE
 column.add_theme_constant_override("separation",int(GAP));add_child(column)
 var heading=_line(ui,column,"RestraintDetailName",String(entry.name),font+4,&"accent.focus",inner)
 var scroll=ScrollContainer.new();scroll.name="RestraintDetailScroll";scroll.mouse_filter=Control.MOUSE_FILTER_PASS
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 column.add_child(scroll)
 var facts=VBoxContainer.new();facts.name="RestraintDetailFacts";facts.mouse_filter=Control.MOUSE_FILTER_IGNORE
 facts.size_flags_horizontal=Control.SIZE_EXPAND_FILL;facts.add_theme_constant_override("separation",int(GAP)-2)
 scroll.add_child(facts)
 _facts(ui,facts,entry,font,inner)
 var foot=VBoxContainer.new();foot.name="RestraintDetailKeys";foot.mouse_filter=Control.MOUSE_FILTER_IGNORE
 foot.add_theme_constant_override("separation",int(GAP));column.add_child(foot)
 _foot(ui,foot,entry,font,inner)
 # Every label already stands at the width it gets here, so the height is known without waiting for
 # the containers and the picker places the card in the same call.
 var room=float(HEIGHT[coarse])-PAD*2.0-heading.get_combined_minimum_size().y-foot.get_combined_minimum_size().y-GAP*2.0
 scroll.custom_minimum_size=Vector2(inner,minf(facts.get_combined_minimum_size().y,maxf(float(entry.hit),room)))
 size=Vector2(WIDTH[coarse],get_combined_minimum_size().y)
 return true

# The usable keys, top down: the picker walks them with the keyboard after the pinned frame.
func keys() -> Array:
 return _keys.filter(func(key):return not key.disabled)

func _facts(ui, parent: Node, entry: Dictionary, font: int, inner: float) -> void:
 var e: Dictionary=entry.piece
 _line(ui,parent,"RestraintDetailPlaces","、".join(entry.places),font,&"text.body",inner)
 var layer=String(e.get("layer_label",""));var material=String(e.get("material_name",""))
 _line(ui,parent,"RestraintDetailLayer",layer+" · "+material if layer!="" else material,font,&"text.muted",inner)
 var lock=HBoxContainer.new();lock.name="RestraintDetailLock";lock.mouse_filter=Control.MOUSE_FILTER_IGNORE;parent.add_child(lock)
 var locked=bool(e.get("locked",false));var lockable=bool(e.get("lockable",false))
 ui._equipment_lock(lock,locked,String(e.get("id","")),lockable)
 var state=ui._kept("ui.battle.restraint.locked","已上锁") if locked else (ui._kept("ui.battle.restraint.lockable","可上锁") if lockable else ui._kept("ui.battle.restraint.lockless","无锁"))
 _line(ui,lock,"RestraintDetailLockText",state,font,&"state.danger" if locked else &"text.muted",inner-32.0).size_flags_vertical=Control.SIZE_SHRINK_CENTER
 if bool(e.get("lock_only",false)): _line(ui,parent,"RestraintDetailDurability","无耐久",font,&"text.body",inner)
 else:
  _line(ui,parent,"RestraintDetailDurability","耐久 %s / %s" % [entry.number.call(e.get("durability",0)),entry.number.call(e.get("maximum",0))],font,&"text.body",inner)
  _line(ui,parent,"RestraintDetailTightness","无紧度" if bool(e.get("no_tightness",false)) else "紧度 %d档" % int(e.get("tier",0)),font,&"state.danger" if int(e.get("tier",0))>=3 else &"text.body",inner)
 if not e.get("covers",[]).is_empty(): _line(ui,parent,"RestraintDetailCovers","外层覆盖："+"、".join(e.covers),font,&"text.muted",inner)
 if bool(e.get("linked",false)): _line(ui,parent,"RestraintDetailShared","共享耐久",font,&"accent.focus",inner)
 if String(e.get("card_status",""))!="": _line(ui,parent,"RestraintDetailStatus",String(e.card_status),font,&"accent.focus",inner)
 if String(e.get("description",""))!="": _line(ui,parent,"RestraintDetailDescription",String(e.description),font,&"text.muted",inner)

func _foot(ui, parent: Node, entry: Dictionary, font: int, inner: float) -> void:
 var row: Dictionary=entry.row
 if not row.is_empty():
  # What the row leaves of the piece: nothing, or the projection's own before and after.
  var result="整件取下" if float(row.get("payload",{}).get("after",-1.0))==0.0 else String(row.get("release_preview",{}).get("headline",""))
  _key(ui,parent,"RestraintRelease",ui._kept("ui.battle.tree.category.release.name","解下"),row,result,font,inner,float(entry.hit),func():release.call())
 elif String(entry.reason)!="": _line(ui,parent,"RestraintDetailRoute",String(entry.reason),font,&"text.muted",inner)
 if not entry.fire.is_empty(): _key(ui,parent,"RestraintFireball","火球术",entry.fire,"",font,inner,float(entry.hit),func():cast.call())

# A key with the row's own cost and, when it can be pressed, its result; a row that cannot be used
# leaves the key gray over its reason.
func _key(ui, parent: Node, node_name: String, label: String, row: Dictionary, result: String, font: int, inner: float, hit: float, press: Callable) -> void:
 var usable=bool(row.get("valid",false))
 var mana=float(row.get("mana",0.0))
 var text=label+" · "+str(row.get("cost",0))+"能量"+(" / "+String(_entry.number.call(mana))+"魔力" if mana>0.0 else "")
 var key=ui._button(text+("\n"+result if usable and result!="" else ""),press,Palette.color(&"accent.focus"))
 key.name=node_name;key.disabled=not usable;key.custom_minimum_size=Vector2(0.0,hit)
 parent.add_child(key);_keys.append(key)
 Palette.fit_button(key,inner,font+2,font-2)
 if not usable: _line(ui,parent,node_name+"Reason",String(row.get("reason","")),font,&"state.danger",inner)

# A wrapped text line that already stands at its final width, so its height is final too.
func _line(ui, parent: Node, node_name: String, text: String, font: int, token: StringName, width: float) -> Label:
 var label=ui._label(text,font,Palette.color(token));label.name=node_name
 label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 parent.add_child(label)
 label.size.x=width;label.update_minimum_size()
 return label
