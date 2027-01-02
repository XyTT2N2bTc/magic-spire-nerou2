extends PanelContainer
# Body entry beside the stage. In battle it is the left column: the large equipment portrait
# (inspection only), standing on the bottom edge of its area whatever picture it shows, and the "+"
# entry, the one permanent body entry, which opens the body detail overlay and shows a dot while a
# region holds a new restraint; the pleasure pillar beside the portrait and the capture row below it
# are ui/main.gd::_sync_hero_stage_meters controls drawn above this panel, and no rect of the three
# meets another (ui/battle/battle_metrics.gd::left_column). Off the battle scene it is the
# side dock those pages keep: the portrait is one button that opens the overlay and four region
# badges (count, degree, new-restraint dot) open it on their region. Region tabs and part buttons
# live only in the overlay (ui/battle/body_overlay.gd).
# Reuse and invalidation: the "+" is built once, its hint dot and drop wiring follow the view and its
# place the density of the page; badges and the index are rebuilt only when _presentation_key changes
# (scene, region facts, the hint set, locale, dock size); the portrait is reconfigured from its own
# display fields and placed again only when its picture or its area changed.

const Palette=preload("res://ui/visual_theme.gd")
const PLUS_NAME="BodyPlus"
const BADGE_HEIGHT=56.0
const BADGE_GAP=6.0
var _ui
var _slots_key: Array=[]
var _button_index: Dictionary={}
var _plus: Button
# Battle scene (full-height column with the "+") or another page (the side dock with badges above the
# left resource frame).
var _battle=false
# The picture and the area the portrait was last placed for.
var _stood: Array=[]
# Where the "+" was last placed.
var _plus_rect=Rect2()

static func expand_applied(ui, before: Dictionary, after: Dictionary) -> void:
 # Only committed battle actions call this. Compare projected physical IDs,
 # so equal-count replacement and shared/link components are not missed.
 # A new restraint lights the "+" dot (or marks its region's badge) and makes its region the
 # next default tab; it never opens the overlay, selects equipment or dispatches anything.
 if before.phase!="battle" or after.phase not in ["battle","prepare","reward"]: return
 var previous={}
 for region in before.body_regions: previous[region.id]=region.targets
 for region in after.body_regions:
  var known=previous.get(region.id,{})
  if region.targets.keys().any(func(id):return not known.has(id)):
   ui.expanded_body_regions.erase(region.id)
   ui.expanded_body_regions.append(region.id)

func _ready() -> void:
 $Canvas/PortraitEntry.pressed.connect(func():if is_instance_valid(_ui): _ui._toggle_body_overlay())
 _paint()
 resized.connect(func():if is_instance_valid(_ui) and is_instance_valid(_plus): call_deferred("_layout",_ui))

# The column survives a palette switch when a run restarts in battle under another character, so
# colours are read from the active table on every configure; an unchanged table writes nothing.
# A changed table also invalidates the badge key, so the badges are rebuilt with the new colours.
# PAINT_TOKENS is exactly the tokens read by _paint (Palette.hud_surface, the quiet hover
# button_style) and by the "+" and the badges (ui._button, quiet Palette.style_button, the
# accent.focus hint dot); a new indirect read must be added here.
const PAINT_TOKENS=[&"surface.hud",&"line.hairline",&"shadow.panel",&"accent.primary",&"accent.focus",&"text.body",&"button.disabled_text",&"surface.panel",&"surface.raised",&"surface.pressed",&"surface.disabled"]
var painted: Array=[]

func _paint() -> bool:
 var colours=Palette.changed_colours(PAINT_TOKENS,painted)
 if colours.is_empty(): return false
 painted=colours
 add_theme_stylebox_override("panel",Palette.hud_surface())
 for state in ["normal","hover","pressed","focus","disabled"]:
  $Canvas/PortraitEntry.add_theme_stylebox_override(state,StyleBoxEmpty.new() if state!="hover" else Palette.button_style("hover",Palette.color(&"accent.focus"),"quiet"))
 if is_instance_valid(_plus): _style_plus()
 return true

func _style_plus() -> void:
 Palette.style_button(_plus,Palette.color(&"accent.primary"),"quiet")
 _plus.add_theme_color_override("font_disabled_color",Palette.color(&"button.disabled_text"))
 _plus.get_node("BodyPlusHint").add_theme_color_override("font_color",Palette.color(&"accent.focus"))

# Rendered facts only: never retain an old View, candidate, or equipment graph. In battle a
# locale or count change rebuilds nothing; off battle the badge text follows region facts.
func _presentation_key(ui) -> Array:
 var regions=[]
 for region in ui.view.body_regions:
  if _battle: regions.append([region.id,region.members.map(func(body):return [body.id,body.slots.duplicate()])])
  else: regions.append([region.id,region.name,region.count,region.severity.duplicate(),region.id in ui.expanded_body_regions])
 if _battle: return [true,not ui.expanded_body_regions.is_empty(),regions]
 return [false,size,ui.localization.locale,regions]

func _build_plus(ui) -> void:
 _plus=ui._button("",func():if is_instance_valid(_ui): _ui._toggle_body_overlay(),Palette.color(&"accent.primary"),true)
 _plus.name=PLUS_NAME;_plus.text="+";_plus.focus_mode=Control.FOCUS_NONE
 _plus.add_theme_font_size_override("font_size",30)
 var dot=Label.new();dot.name="BodyPlusHint";dot.text="●";dot.mouse_filter=Control.MOUSE_FILTER_IGNORE
 dot.add_theme_font_size_override("font_size",14)
 _plus.add_child(dot)
 _plus.set_meta("body_id","")
 ui.DetailHint.attach(_plus,func():return {"label":"身体与拘束具","detail":""},&"nav")
 $Canvas.add_child(_plus)
 _style_plus()

# Battle: portrait and "+" take their rects of the left column (canvas coordinates, the panel's place and
# margins taken off). Off battle: the artwork takes the dock height above two badge rows.
func _layout(ui) -> void:
 _stood=[]
 if not _battle:
  var canvas=size-get_theme_stylebox("panel").get_minimum_size()
  var badges_height=BADGE_HEIGHT*2+BADGE_GAP
  var portrait_height=maxf(0.0,canvas.y-badges_height-BADGE_GAP)
  for node in [$Canvas/EquipmentPortrait,$Canvas/PortraitEntry]:
   node.position=Vector2.ZERO;node.size=Vector2(canvas.x,portrait_height)
  $Canvas/Badges.position=Vector2(0,portrait_height+BADGE_GAP);$Canvas/Badges.size=Vector2(canvas.x,badges_height)
  return
 stand_portrait()
 _plus_rect=ui._left_column().body_plus
 _plus.position=_plus_rect.position-_origin();_plus.size=_plus_rect.size
 var dot=_plus.get_node("BodyPlusHint")
 dot.position=Vector2(_plus_rect.size.x-16,0);dot.size=Vector2(16,16)

# Where the panel's content starts on the page.
func _origin() -> Vector2:
 return position+get_theme_stylebox("panel").get_offset()

# The portrait draws its picture centred in its own rect, so that rect takes the height the picture has at
# the scale that fits it into the area, and stands on the area's bottom edge: every picture has its floor
# there, whatever its proportions. Called after every configure of the portrait, as that may change the picture.
func stand_portrait() -> void:
 if not _battle: return
 var portrait=$Canvas/EquipmentPortrait
 var area: Rect2=_ui._left_column().portrait_art
 var wanted=[portrait.texture,area]
 if _stood==wanted: return
 _stood=wanted
 portrait.size=area.size
 var height=roundf(portrait._base_frame()[0].y*portrait.texture.get_height())
 portrait.size=Vector2(area.size.x,height)
 portrait.position=Vector2(area.position.x,area.end.y-height)-_origin()

func configure(ui) -> void:
 _ui=ui
 if not is_instance_valid(_plus): _build_plus(ui)
 if _paint(): _slots_key=[]
 var battle=ui.actor_targets.has("hero")
 var places: Dictionary=ui._left_column()
 var rect: Rect2=places.column if battle else ui.battle_regions.side_dock
 # The scene's default offsets are not the laid-out geometry: lay out on the first configure too. The
 # density columns share the panel's rect and differ in the place of the "+".
 if battle!=_battle or position!=rect.position or size!=rect.size or (battle and _plus_rect!=places.body_plus) or _slots_key.is_empty():
  _battle=battle
  # The battle column lets presses through its empty area to the stage rows drawn above it.
  mouse_filter=Control.MOUSE_FILTER_IGNORE if battle else Control.MOUSE_FILTER_STOP
  _plus.visible=battle;$Canvas/PortraitEntry.visible=not battle;$Canvas/Badges.visible=not battle
  position=rect.position;size=rect.size;_layout(ui)
 $Canvas/EquipmentPortrait.configure(ui.view,ui.EquipmentPortrait.uses_fixed_portrait(ui.view,ui.display_settings.fixed_hero_portrait))
 stand_portrait()
 if battle:
  var hinted=not ui.expanded_body_regions.is_empty()
  _plus.get_node("BodyPlusHint").visible=hinted;_plus.set_meta("hinted",hinted)
 else: ui.localization.write($Canvas/PortraitEntry,&"tooltip_text","身体与拘束具")
 var key=_presentation_key(ui)
 if _slots_key==key:
  ui._register_body_buttons()
  return
 _button_index.clear()
 var badges=$Canvas/Badges
 for child in badges.get_children():
  badges.remove_child(child);child.queue_free()
 if battle:
  for region in ui.view.body_regions:
   _button_index[region.id]=_plus
   for body in region.members:
    _button_index[body.id]=_plus
    for alias in body.slots:_button_index[alias]=_plus
 else: _build_badges(ui,badges)
 _slots_key=key
 ui._register_body_buttons()

func _build_badges(ui, badges: GridContainer) -> void:
 badges.add_theme_constant_override("h_separation",int(BADGE_GAP));badges.add_theme_constant_override("v_separation",int(BADGE_GAP))
 for region in ui._ordered_body_regions():
  var region_id=region.id
  var hinted=region.id in ui.expanded_body_regions
  var badge=ui._button(("● " if hinted else "")+ui._body_region_text(region),func():ui._open_body_overlay(region_id),Palette.color(&"accent.primary"),true)
  Palette.style_button(badge,Palette.color(&"accent.focus") if hinted else Palette.color(&"accent.primary"),"quiet")
  badge.name="BodyBadge_"+region.id;badge.clip_text=true
  badge.custom_minimum_size=Vector2(0,BADGE_HEIGHT);badge.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  badge.add_theme_font_size_override("font_size",14)
  badge.set_meta("hinted",hinted)
  badge.set_meta("body_id",region.id);badges.add_child(badge)
  _button_index[region.id]=badge
  for body in region.members:
   _button_index[body.id]=badge
   for alias in body.slots:_button_index[alias]=badge

# body_buttons entries owned by the column: in battle every region, body and alias maps to the
# "+", the anchor of body feedback and drag rejections while the overlay is closed; off battle
# each maps to its region badge.
func button_index() -> Dictionary:
 return _button_index
