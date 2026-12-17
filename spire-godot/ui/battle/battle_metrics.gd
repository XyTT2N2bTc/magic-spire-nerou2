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
 var wide=width-CANVAS_MIN_WIDTH
 var coarse=bool(tokens.get("coarse",false))
 var out={
  "action_panel":Rect2(384,626.0-2.0*row,width-600.0,2.0*row),
  "action_menu_button":Rect2(width-270.0,629,249,hit),
  "canvas":Vector2(width,CANVAS_HEIGHT),
  "hero_stage":Rect2(442.1,170.5,295.8,331.5),
  "hero_status":Rect2(386,196,52,306),
  "enemy_stage_left":788.0,
  "enemy_stage_width":780.0+wide,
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
  "coarse":coarse,
  # Layout v2 keys shared by both density columns.
  "portrait_column":Rect2(0,0,360,900),"hero_x0":560.0,"filter":Rect2(360,0,1240,900),
 }
 # Layout v2 keys (docs/record/proposals/battle-rewrite-v2.md §3.2). No presenter reads them
 # yet; the superseded keys above keep their values until their readers move. The table has
 # one desktop and one coarse column; extra width only widens enemy_stage.
 # hand_band and overlay already name the superseded rects, so the v2 hand band is card_band
 # and the v2 body detail layer is detail_overlay.
 # hero_x0/wall_step/hero_box/hero_status_box feed hero_rect and hero_status_rect (§5.2);
 # ability_ring is centred on the hero rect centre x at ability_ring.center_y.
 if coarse:
  out.merge({
   "body_plus":Rect2(252,6,102,102),"vitals":Rect2(6,692,348,204),
   "top_bar":Rect2(360,0,1240,108),"items":Rect2(620,3,558,102),"nav":Rect2(1258,3,330,102),
   "relics":Rect2(372,114,444,102),"stage":Rect2(360,108,1240,592),
   "wall_step":36.0,"hero_box":Rect2(-90,230,180,280),"hero_status_box":Rect2(-165,520,330,102),
   "ability_ring":{"center_y":370.0,"radius":160.0,"angles":[200.0,235.0,305.0,340.0,160.0,20.0]},
   "enemy_stage":Rect2(950,226,640+wide,352),"enemy_rows":{"art_top":226.0,"art_bottom":446.0,"hp_y":450.0,"status_y":476.0},
   "ribbon":Rect2(780,626,340,66),"energy":Rect2(366,628,102,102),"mana":Rect2(366,736,102,162),
   "card_band":Rect2(474,700,990,200),"draw_pile":Rect2(480,794,102,102),"discard_pile":Rect2(1356,794,102,102),
   "action_orb":Rect2(1478,584,102,102),"end_turn":Rect2(1472,692,124,102),"surrender":Rect2(1472,798,124,102),
   "tree_bounds":Rect2(360,108,1240,792),"tree_center":Vector2(980,470),"tree_radii":Vector2(150,290),
   "park":Vector2(880,165),
  })
 else:
  out.merge({
   "body_plus":Rect2(296,8,56,56),"vitals":Rect2(8,784,344,112),
   "top_bar":Rect2(360,0,1240,72),"items":Rect2(1056,8,312,56),"nav":Rect2(1400,8,184,56),
   "relics":Rect2(376,80,560,56),"stage":Rect2(360,72,1240,652),
   "wall_step":30.0,"hero_box":Rect2(-100,236,200,300),"hero_status_box":Rect2(-180,566,360,56),
   "ability_ring":{"center_y":386.0,"radius":150.0,"angles":[200.0,225.0,250.0,290.0,315.0,340.0,160.0,20.0]},
   "enemy_stage":Rect2(860,230,720+wide,392),"enemy_rows":{"art_top":230.0,"art_bottom":520.0,"hp_y":526.0,"status_y":566.0},
   "ribbon":Rect2(764,640,352,60),"energy":Rect2(372,648,80,80),"mana":Rect2(372,736,80,160),
   "card_band":Rect2(464,724,1000,176),"draw_pile":Rect2(468,836,56,56),"discard_pile":Rect2(1404,836,56,56),
   "action_orb":Rect2(1484,636,92,92),"end_turn":Rect2(1476,744,116,64),"surrender":Rect2(1476,824,116,56),
   "tree_center":Vector2(980,388),"tree_radii":Vector2(110,216),
   "park":Vector2(980,152),
  })
  # Desktop action tree may use the whole battle stage.
  out.tree_bounds=out.stage
 # The body detail layer covers exactly the battle stage in both columns.
 out.detail_overlay=out.stage
 # Transitional portrait column body: below the header (y 64) and above the left-column bottom
 # controls (mana flask from y 697, energy, powers and draw pile), so the portrait, the "+" and
 # the pleasure and capture rows overlap none of them. The rows sit at the bottom of this rect
 # until the bottom controls leave the portrait column; then they return to vitals.
 out.portrait_transit=Rect2(0,64,out.portrait_column.size.x,628)
 return out

# Hero portrait rect for a wall distance (docs/record/proposals/battle-rewrite-v2.md §5.2):
# centre x = hero_x0 + wall_step * min(distance, 4); no wall places the hero at distance 2.
# Negative distances clamp to 0 so the rect never crosses into the portrait column.
static func hero_rect(regions: Dictionary, distance: int, has_wall: bool) -> Rect2:
 var cells=clampi(distance,0,4) if has_wall else 2
 var centre=float(regions.get("hero_x0",560.0))+float(regions.get("wall_step",30.0))*cells
 var box: Rect2=regions.get("hero_box",Rect2())
 return Rect2(box.position+Vector2(centre,0),box.size)

# Hero status row: same centre x as hero_rect, fixed y and size from hero_status_box.
static func hero_status_rect(regions: Dictionary, distance: int, has_wall: bool) -> Rect2:
 var centre=hero_rect(regions,distance,has_wall).get_center().x
 var box: Rect2=regions.get("hero_status_box",Rect2())
 return Rect2(box.position+Vector2(centre,0),box.size)
