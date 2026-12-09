extends RefCounted
# Battle page density tokens and region table (docs/spec/battle-ui-dependencies.md).
# Pure static functions: no preloads, no controls, no View, no tree. ui/main.gd owns the only
# cache and recomputes it on _ready and viewport size_changed; clicks and submits only read it.

const CANVAS_HEIGHT=900.0
const CANVAS_MIN_WIDTH=1600.0
const CANVAS_MAX_WIDTH=2100.0
const BASE_DPI=160.0
const COARSE_HIT=80

# Logical canvas pixels to density-independent points. An unknown dpi (<=0) or a missing
# screen height converts at the base density so the result is always finite and positive.
static func dp_per_logical(screen_height: float, dpi: float) -> float:
 var density=dpi if dpi>0.0 else BASE_DPI
 var height=screen_height if screen_height>0.0 else CANVAS_HEIGHT
 return (height/CANVAS_HEIGHT)*BASE_DPI/density

static func tokens(dp: float) -> Dictionary:
 var unit=dp if dp>0.0 and is_finite(dp) else 1.0
 var hit=clampi(ceili(48.0/unit),56,112)
 var font_min=maxi(14,ceili(11.0/unit))
 var coarse=hit>=COARSE_HIT
 var gap=func(value: int) -> int: return roundi(value*1.5) if coarse else value
 return {
  "dp":unit,"hit":hit,"coarse":coarse,
  "font_min":font_min,"font_body":font_min+2,"font_title":font_min+6,
  "gap_s":gap.call(4),"gap_m":gap.call(8),"gap_l":gap.call(16),
  "bar_h":maxi(60,hit-6),
 }

# Battle regions for a canvas (height fixed at 900, width clamped to 1600..2100). At 1600 the
# values equal the battle geometry that used to be literal in ui/main.gd; extra width only
# widens the enemy stage.
static func regions(canvas: Vector2, tokens: Dictionary) -> Dictionary:
 var width=clampf(canvas.x,CANVAS_MIN_WIDTH,CANVAS_MAX_WIDTH)
 # Action menu: two rows (actions at the bottom, posture and wall above), each one hit target
 # plus gaps high, with its bottom edge 4 above the hand row (the top edge of hand_band) and its left edge
 # clear of the 375-wide left column (body, resources); the entry button
 # sits in the right dock column.
 var hit=float(tokens.get("hit",56))
 var row=hit+16.0
 return {
  "action_panel":Rect2(384,626.0-2.0*row,width-600.0,2.0*row),
  "action_menu_button":Rect2(width-270.0,629,249,hit),
  "canvas":Vector2(width,CANVAS_HEIGHT),
  "hero_stage":Rect2(442.1,170.5,295.8,331.5),
  "hero_status":Rect2(386,196,52,306),
  "enemy_stage_left":788.0,
  "enemy_stage_width":780.0+(width-CANVAS_MIN_WIDTH),
  # Hand fan band: x/width from the former row centre 850 and span 746 plus one card width;
  # height is the card plus the deepest arc drop, so a ten-card fan ends at the canvas bottom.
  "hand_band":Rect2(398.0,630.0,904.0,270.0),
  "hand_card_height":252.0,
  # Body entry dock (left column below the header) and the two body detail overlay rects.
  # overlay: menu folded; full width from the header down to y=546, above hand_band (630).
  # overlay_beside_actions: menu expanded; same rect with its bottom edge at the action_panel
  # top (482 at hit 56), so the two never intersect. ui/main.gd::_body_overlay_area picks one.
  # Layer order (ui/main.gd z_index): overlay 170 (detail columns 180) < action panel 190 <
  # raised hand card 200 < drawers and modals; the order only governs drawing, the disjoint
  # rects keep every action tile clickable.
  "side_dock":Rect2(0,64,260,531),
  "overlay":Rect2(0,64,width,482),
  "overlay_beside_actions":Rect2(0,64,width,626.0-2.0*row-64.0),
  # Shared hit token: action tiles (row=hit+16) and overlay tabs/parts read the same value.
  "hit":hit,
 }
