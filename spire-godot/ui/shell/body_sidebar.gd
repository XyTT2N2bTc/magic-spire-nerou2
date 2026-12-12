extends PanelContainer
# Collapsed body entry (side dock): the equipment portrait is one button that opens the body
# detail overlay, and four region badges (count, degree, new-restraint dot) open it on their
# region. Region lists and part buttons live only in the overlay (ui/battle/body_overlay.gd).
# Reuse and invalidation: badges are rebuilt only when _presentation_key changes (region facts,
# the hint set, locale, dock size); the portrait is reconfigured from its own display fields.

const Palette=preload("res://ui/visual_theme.gd")
const BADGE_HEIGHT=56.0
const BADGE_GAP=6.0
var _ui
var _slots_key: Array=[]
var _button_index: Dictionary={}
var _laid_out=false

static func expand_applied(ui, before: Dictionary, after: Dictionary) -> void:
 # Only committed battle actions call this. Compare projected physical IDs,
 # so equal-count replacement and shared/link components are not missed.
 # A new restraint marks its region's badge and makes it the next default tab; it never
 # opens the overlay, selects equipment or dispatches anything.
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
 resized.connect(func():call_deferred("_layout"))

# The dock survives a palette switch when a run restarts in battle under another character, so
# colours are read from the active table on every configure; an unchanged table writes nothing.
# A changed table also invalidates the badge key, so the badges are rebuilt with the new colours.
# PAINT_TOKENS is exactly the tokens read by _paint (Palette.hud_surface, the quiet hover
# button_style) and by the badges (ui._button, quiet Palette.style_button); a new indirect read
# must be added here.
const PAINT_TOKENS=[&"surface.hud",&"line.hairline",&"shadow.panel",&"accent.primary",&"accent.focus",&"text.body",&"button.disabled_text",&"surface.panel",&"surface.raised",&"surface.pressed",&"surface.disabled"]
var painted: Array=[]

func _paint() -> bool:
 var colours=Palette.changed_colours(PAINT_TOKENS,painted)
 if colours.is_empty(): return false
 painted=colours
 add_theme_stylebox_override("panel",Palette.hud_surface())
 for state in ["normal","hover","pressed","focus","disabled"]:
  $Canvas/PortraitEntry.add_theme_stylebox_override(state,StyleBoxEmpty.new() if state!="hover" else Palette.button_style("hover",Palette.color(&"accent.focus"),"quiet"))
 return true

# Artwork takes the dock height above the two badge rows.
func _layout() -> void:
 var canvas=size-get_theme_stylebox("panel").get_minimum_size()
 var badges_height=BADGE_HEIGHT*2+BADGE_GAP
 var portrait_height=maxf(0.0,canvas.y-badges_height-BADGE_GAP)
 for node in [$Canvas/EquipmentPortrait,$Canvas/PortraitEntry]:
  node.position=Vector2.ZERO;node.size=Vector2(canvas.x,portrait_height)
 $Canvas/Badges.position=Vector2(0,portrait_height+BADGE_GAP);$Canvas/Badges.size=Vector2(canvas.x,badges_height)

func _presentation_key(ui) -> Array:
 # Only rendered facts: never retain an old View, candidate, or equipment graph.
 var regions=[]
 for region in ui.view.body_regions:
  regions.append([region.id,region.name,region.count,region.severity.duplicate(),region.id in ui.expanded_body_regions])
 return [size,ui.localization.locale,regions]

func configure(ui) -> void:
 _ui=ui
 if _paint(): _slots_key=[]
 var rect: Rect2=ui.battle_regions.side_dock
 # The scene's default offsets are not the laid-out geometry: lay out on the first configure too.
 if position!=rect.position or size!=rect.size or not _laid_out:
  position=rect.position;size=rect.size;_layout();_laid_out=true
 $Canvas/EquipmentPortrait.configure(ui.view,ui.EquipmentPortrait.uses_fixed_portrait(ui.view,ui.display_settings.fixed_hero_portrait))
 $Canvas/PortraitEntry.tooltip_text=ui.localization.display("身体与拘束具")
 if _slots_key==_presentation_key(ui):
  ui._register_body_buttons()
  return
 var badges=$Canvas/Badges
 badges.add_theme_constant_override("h_separation",int(BADGE_GAP));badges.add_theme_constant_override("v_separation",int(BADGE_GAP))
 _button_index.clear()
 for child in badges.get_children():
  badges.remove_child(child);child.queue_free()
 for region in ui._ordered_body_regions():
  var region_id=region.id
  var hinted=region.id in ui.expanded_body_regions
  var badge=ui._button(("● " if hinted else "")+ui._body_region_text(region),func():ui._open_body_overlay(region_id),Palette.color(&"accent.primary"),true)
  Palette.style_button(badge,Palette.color(&"accent.focus") if hinted else Palette.color(&"accent.primary"),"quiet")
  badge.name="BodyBadge_"+region.id;badge.clip_text=true
  badge.custom_minimum_size=Vector2(0,BADGE_HEIGHT);badge.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  badge.add_theme_font_size_override("font_size",14)
  badge.set_meta("hinted",hinted)
  ui._body_drop_target(badge,region.id);badges.add_child(badge)
  _button_index[region.id]=badge
  for body in region.members:
   _button_index[body.id]=badge
   for alias in body.slots:_button_index[alias]=badge
 _slots_key=_presentation_key(ui)
 ui._register_body_buttons()

# body_buttons entries owned by the dock: every region, body and alias maps to its badge.
func button_index() -> Dictionary:
 return _button_index
