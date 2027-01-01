extends Control
const Palette=preload("res://ui/visual_theme.gd")
const Motion=preload("res://ui/battle/battle_motion.gd")

# Presentation only: game state was committed atomically before this node exists.
# Each step moves the portrait of the enemy that acts, out and back or up and down in place, and shakes the
# screen once the step lands. Only the portrait moves; intent, health and status stay. The band comes with
# the step (ui/combat_feedback.gd MOVES), every number from ui/battle/battle_motion.gd. finish() puts
# everything back within its own call.
var ui
var queue: Array=[]
var duration=0.8
var index=-1
var elapsed=0.0
var current={}
var heading: Label
# What this step plays (Motion.enemy_move) and how many steps of the same enemy came right before it.
var move={}
var repeat=0
# The portrait held for this step, its own values to restore, and its way out in its parent's units.
var actor: Control
var rest={}
var way_out=Vector2.ZERO
# Groups of the other enemies, drawn one layer up while the portrait moves, so it passes behind them.
var raised: Array=[]
var outline=Rect2()
var hit_due=false
var closing=false

func _ready() -> void:
 z_index=250
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 mouse_filter=Control.MOUSE_FILTER_STOP
 var panel=PanelContainer.new()
 panel.name="EnemyActionBanner"
 panel.position=Vector2(800,118);panel.size=Vector2(380,42)
 var style=StyleBoxFlat.new();style.bg_color=Palette.color(&"enemy_fx.label_bg")
 style.border_color=Palette.color(&"enemy_fx.label_border");style.border_width_bottom=2;style.set_corner_radius_all(4)
 style.content_margin_left=14;style.content_margin_right=14
 style.content_margin_top=6;style.content_margin_bottom=6
 panel.add_theme_stylebox_override("panel",style);add_child(panel)
 heading=ui._label("",20,Palette.color(&"accent.primary"));heading.name="EnemyActionTitle"
 heading.autowrap_mode=TextServer.AUTOWRAP_OFF;heading.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
 heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;heading.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 panel.add_child(heading)
 var skip=ui._button("跳过展示",finish,Palette.color(&"accent.focus"))
 var place: Rect2=ui.battle_regions.skip_show
 # The coarse place lies under the title: there the button stands beside it, so neither hides the other.
 if place.intersects(Rect2(panel.position,panel.size)): place.position.x=panel.position.x-place.size.x-8
 skip.name="SkipEnemyFeedback";skip.position=place.position;skip.size=place.size;add_child(skip)
 _next()

func _next() -> void:
 _restore_actor()
 var last=String(current.get("enemy_id",""))
 index+=1;elapsed=0
 if index>=queue.size():
  closing=true;current={}
  var closing_text="轮到你行动" if ui.view.phase=="battle" else {"reward":"选择战斗奖励","prepare":"进入战后整备","captured":"进入监狱","prison_end":"本次试炼结束"}.get(ui.view.phase,"敌方行动结束")
  if ui.view.pressure.overloaded: closing_text="高潮 · 先缓过这一回合"
  ui.localization.write(heading,&"text",closing_text)
  if is_instance_valid(ui.battle_feed): ui.battle_feed.release_remaining()
  return
 current=queue[index]
 repeat=repeat+1 if current.enemy_id==last else 0
 move=Motion.enemy_move(current.band,current.pieces,repeat)
 hit_due=move.pulses>0 and not ui.display_settings.reduced_card_motion
 for log_index in current.binds: ui.CombatFeedback.play_bind(ui,log_index)
 ui.equipment_audio.consume(current.get("sound_feedback",[]))
 ui.localization.write(heading,&"text",ui.localization.piece(current.actor)+" · "+ui.localization.piece(current.title))
 if is_instance_valid(ui.battle_feed): ui.battle_feed.release_step(current.key)
 _hold_actor(String(current.enemy_id))

# An enemy that left with this commit has no portrait on the page: its step still shakes the screen.
func _hold_actor(id: String) -> void:
 var art=ui.layout.find_child("EnemyArt_"+id,true,false) as Control
 if not is_instance_valid(art): return
 if ui.display_settings.reduced_card_motion:
  outline=get_global_transform().affine_inverse()*art.get_global_rect()
  queue_redraw();return
 actor=art
 rest={"position":art.position,"scale":art.scale,"pivot_offset":art.pivot_offset}
 art.pivot_offset=Vector2(art.size.x*0.5,art.size.y)
 # Distances are canvas pixels; a crowded row is drawn smaller, so its own units are longer.
 var units: Transform2D=ui.layout.get_global_transform().affine_inverse()*art.get_parent().get_global_transform()
 var forward=float(move.forward)
 if is_instance_valid(ui.layout.hero):
  forward=minf(forward,maxf(0.0,(units*art.position).x-ui.layout.hero.get_rect().end.x-Motion.ENEMY_HERO_GAP))
 way_out=Vector2(-forward,-float(move.lift))/units.get_scale()
 for other in ui.layout.enemies:
  var group=ui.layout.enemies[other]
  if String(other)==id or not is_instance_valid(group): continue
  group.z_index+=1;raised.append(group)

func _process(delta: float) -> void:
 elapsed+=delta
 if not closing: _play(elapsed*Motion.ENEMY_STEP/maxf(duration,0.01))
 if elapsed>=duration*(0.55 if closing else float(move.length)):
  if closing: finish()
  else: _next()

# The moment `at` on the clock of a standard step. Called before the step may end, so a long frame that runs
# past the landing still shakes.
func _play(at: float) -> void:
 if is_instance_valid(actor):
  var way=Motion.enemy_way(at)
  actor.position=rest.position+way_out*way
  actor.scale=rest.scale*(1.0+float(move.growth)*way)
 if hit_due and at>=Motion.ENEMY_HIT:
  hit_due=false
  ui._impact_feedback([],{"kind":"enemy_action","pulses":move.pulses,"amplitude":move.swing},ui.view)

func _draw() -> void:
 if outline.has_area(): draw_rect(outline,Palette.color(&"enemy_fx.action_ink"),false,Motion.ENEMY_OUTLINE,true)

func _restore_actor() -> void:
 if is_instance_valid(actor):
  for property in rest: actor.set(property,rest[property])
 for group in raised:
  if is_instance_valid(group): group.z_index-=1
 actor=null;raised.clear();outline=Rect2()
 queue_redraw()

func finish() -> void:
 set_process(false)
 _restore_actor()
 if is_instance_valid(ui.impact_feedback): ui.impact_feedback.settle()
 if is_instance_valid(ui.battle_feed): ui.battle_feed.release_remaining()
 if ui.enemy_feedback==self: ui.enemy_feedback=null
 hide();queue_free()
