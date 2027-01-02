extends Control
const Palette=preload("res://ui/visual_theme.gd")
# Presentation clock is independent from the already committed game state.
var host
var pending=[]
var shown={}
var active={}
var elapsed=0.0
var duration=1.15
var anchor=Vector2(560,250)
var floating: Label
# The liquid of the pleasure pillar: the levels still ahead of it, where the present leg began, how long that
# leg has run, and where the liquid stands (below 0 while it rests at the committed level). It has a clock of
# its own beside the floats, as pleasure shows none, and each leg takes `duration`.
var way=[]
var leg_from=0.0
var leg=0.0
var level=-1.0

func _ready() -> void:
 name="ResourceFeedback";mouse_filter=Control.MOUSE_FILTER_IGNORE;z_index=270

func enqueue(events: Array, point: Vector2, instant_fields: Array=[]) -> void:
 anchor=point
 # Keep earlier action/relic floats, but stop them replaying an outdated balance.
 for field in instant_fields: shown.erase(field)
 for event in pending+[active]:
  if instant_fields.has(event.get("field","")): event.interpolate=false
 for event in events:
  if instant_fields.has(event.field): continue
  pending.append(event.duplicate(true))
  if event.field!="" and not shown.has(event.field): shown[event.field]=float(event.before)
 update_numbers()

# Sets the liquid on its way: from `from`, or from wherever an unfinished move has brought it, to each of
# `stops` in turn. A level the unfinished move was only to pass (the top, when a limit was passed) is still
# passed first; its end is dropped for the new one. The same level twice in a row is one stop.
func pour(from: float, stops: Array) -> void:
 leg_from=level if level>=0.0 else from
 leg=0.0
 var path=[]
 for stop in way.slice(0,-1)+stops:
  if path.is_empty() or not is_equal_approx(path.back(),stop): path.append(stop)
 way=[] if path.all(func(stop):return is_equal_approx(stop,leg_from)) else path
 level=-1.0 if way.is_empty() else leg_from
 update_numbers()

func run_liquid(delta: float) -> void:
 if way.is_empty(): return
 leg=minf(duration,leg+delta)
 level=lerpf(leg_from,way[0],smoothstep(0.0,1.0,leg/duration))
 if leg<duration: return
 leg_from=way.pop_front();leg=0.0
 if way.is_empty(): level=-1.0

func _process(delta: float) -> void:
 if host.show_home:
  queue_free()
  return
 if active.is_empty() and not pending.is_empty(): start_next()
 if not active.is_empty():
  elapsed=minf(duration,elapsed+delta)
  var progress=elapsed/duration
  if active.field!="" and active.get("interpolate",true): shown[active.field]=lerpf(float(active.before),float(active.after),smoothstep(0.0,1.0,progress))
  floating.position.y=anchor.y-20-65*progress
  floating.modulate.a=1.0-clampf((progress-0.72)/0.28,0.0,1.0)
  if elapsed>=duration:
   floating.queue_free();floating=null;active={}
   if pending.is_empty(): shown.clear()
 run_liquid(delta)
 update_numbers()

func start_next() -> void:
 active=pending.pop_front();elapsed=0.0
 floating=Label.new();floating.name="ResourceFloat"
 floating.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var text=active.label+"触发"
 var color=Palette.color(&"accent.primary")
 if active.field!="":
  var difference=float(active.after)-float(active.before)
  text=active.label+(" +" if difference>0 else " −")+host.game.number(absf(difference))
  if active.source!="": text=active.source+"\n"+text
  color=Palette.color(&"accent.focus") if difference>0 else Palette.color(&"resource_fx.loss")
 floating.text=text;floating.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 floating.add_theme_font_size_override("font_size",26)
 floating.add_theme_color_override("font_color",color)
 floating.add_theme_color_override("font_outline_color",Palette.color(&"resource_fx.text_outline"))
 floating.add_theme_constant_override("outline_size",6)
 floating.position=Vector2(clampf(anchor.x-180,15,1220),anchor.y-20);floating.size.x=360
 add_child(floating)
 if active.source!="":
  var relic=host.find_child("RelicRow",true,false)
  if relic!=null:
   relic.modulate=Palette.color(&"resource_fx.relic_flash")
   relic.create_tween().tween_property(relic,"modulate",Color.WHITE,0.8)

# Hands the mana and the pleasure level this animation stands at to the one writer of each
# (ui/main.gd::_show_mana, _show_pleasure); with reduced motion they stand at the committed amount from the
# first frame.
func update_numbers() -> void:
 if host==null or not is_instance_valid(host.layout): return
 var still=host.display_settings.reduced_card_motion
 host._show_mana(host.view.mana if still else shown.get("mana",host.view.mana))
 host._show_pleasure(host._pleasure_level(host.view.pressure) if still or level<0.0 else level)
