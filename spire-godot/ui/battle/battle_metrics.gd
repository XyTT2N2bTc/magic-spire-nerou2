extends RefCounted
# Battle page density tokens and region table (docs/spec/battle-ui-dependencies.md).
# Pure static functions: no preloads, no controls, no View, no tree. ui/main.gd owns the only
# cache and recomputes it on _ready and viewport size_changed; clicks and submits only read it.

const CANVAS_HEIGHT=900.0
const CANVAS_MIN_WIDTH=1600.0
const CANVAS_MAX_WIDTH=2100.0
const BASE_DPI=160.0
const COARSE_HIT=80
# Where the left column of a page starts: right below the header, whose strip ends at y 62.
const COLUMN_TOP=64.0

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
 var hit=float(tokens.get("hit",56))
 var wide=width-CANVAS_MIN_WIDTH
 var coarse=bool(tokens.get("coarse",false))
 var out={
  "canvas":Vector2(width,CANVAS_HEIGHT),
  "hero_stage":Rect2(442.1,170.5,295.8,331.5),
  "hero_status":Rect2(386,196,52,306),
  "enemy_stage_left":788.0,
  "enemy_stage_width":780.0+wide,
  "hand_card_height":252.0,
  # Body entry dock (left column below the header) and the body detail overlay: full width from the
  # header down to y=546, above the hand row (y 630). The action tree is folded while the overlay shows.
  # Layer order (ui/main.gd z_index): overlay 170 (detail columns 180) < folded action tree 190 <
  # raised hand card 200 < the dim of the open action tree 205 < that tree 206 < drawers and modals.
  "side_dock":Rect2(0,64,260,531),
  "overlay":Rect2(0,64,width,482),
  # Shared hit token: the folded orb of the action tree and overlay tabs/parts read the same value;
  # the nodes of the open tree have their own, tree_hit.
  "hit":hit,
  "coarse":coarse,
  # Layout v2 keys shared by both density columns.
  "portrait_column":Rect2(0,0,360,900),"hero_x0":560.0,"filter":Rect2(360,0,1240,900),
  # The open action tree stands over the dimmed page, so it takes the whole of it but a margin of 8.
  "tree_center":Vector2(800,450),"tree_bounds":Rect2(8,8,1584,884),
 }
 # Layout v2 keys (docs/record/proposals/battle-rewrite-v2.md §3.2). A key without a reader yet keeps
 # its value here; the superseded keys above keep their values until their readers move. The table has
 # one desktop and one coarse column; extra width only widens enemy_stage.
 # overlay names the superseded body detail rect: the v2 hand band is card_band and the v2 body
 # detail layer is detail_overlay.
 # mana_stock, mana_deposit and mana_withdraw stand in one column right of mana_bottle, so card_band starts
 # right of them. The keys at the foot have the fixed sizes of their column, drawn for hit 56 and hit 102: a
 # larger hit within a column does not enlarge them, only the folded orb follows it.
 # pleasure_pillar, portrait_art, column_foot and body_plus are given for a column that starts at the top of
 # the page; left_column places them below a header.
 # Transitional keys: hand_transit holds the fan at its present card size between the two piles until the
 # cards take their own size in card_band; powers_transit keeps the powers key above the energy until the
 # powers stand round the hero.
 # hero_x0/wall_step/hero_box/hero_status_box feed hero_rect and hero_status_rect (§5.2);
 # ability_ring is centred on the hero rect centre x at ability_ring.center_y.
 if coarse:
  out.merge({
   "pleasure_pillar":Rect2(8,8,64,884),"portrait_art":Rect2(80,0,280,784),"column_foot":Rect2(80,792,280,102),"body_plus":Rect2(252,6,102,102),
   "top_bar":Rect2(360,0,1240,108),"items":Rect2(620,3,558,102),"nav":Rect2(1258,3,330,102),
   "relics":Rect2(372,114,444,102),"stage":Rect2(360,108,1240,592),
   "wall_step":36.0,"hero_box":Rect2(-90,230,180,280),"hero_status_box":Rect2(-165,520,330,102),
   "ability_ring":{"center_y":370.0,"radius":160.0,"angles":[200.0,235.0,305.0,340.0,160.0,20.0]},
   "enemy_stage":Rect2(950,226,640+wide,352),"enemy_rows":{"art_top":226.0,"art_bottom":446.0,"hp_y":450.0,"status_y":476.0},
   "ribbon":Rect2(853,626,340,66),"skip_show":Rect2(826,114,118,102),"energy":Rect2(366,628,102,102),"powers_transit":Rect2(366,520,102,102),
   "mana_bottle":Rect2(366,736,102,162),"mana_stock":Rect2(474,628,102,56),"mana_deposit":Rect2(474,690,102,102),"mana_withdraw":Rect2(474,796,102,102),
   "card_band":Rect2(582,700,882,200),"draw_pile":Rect2(588,794,102,102),"discard_pile":Rect2(1356,794,102,102),"hand_transit":Rect2(696,630,654,270),
   "action_caption":Rect2(1372,616,98,38),"action_orb":Rect2(1478,584,102,102),"end_turn":Rect2(1472,692,124,102),"surrender":Rect2(1472,798,124,102),
   "tree_hit":maxf(hit,112.0),"tree_radii":Vector2(158,292),
   "park":Vector2(880,165),
  })
 else:
  out.merge({
   "pleasure_pillar":Rect2(8,8,48,884),"portrait_art":Rect2(64,0,296,828),"column_foot":Rect2(64,836,296,56),"body_plus":Rect2(296,8,56,56),
   "top_bar":Rect2(360,0,1240,72),"items":Rect2(1056,8,312,56),"nav":Rect2(1400,8,184,56),
   "relics":Rect2(376,80,560,56),"stage":Rect2(360,72,1240,652),
   "wall_step":30.0,"hero_box":Rect2(-100,236,200,300),"hero_status_box":Rect2(-180,566,360,56),
   "ability_ring":{"center_y":386.0,"radius":150.0,"angles":[200.0,225.0,250.0,290.0,315.0,340.0,160.0,20.0]},
   "enemy_stage":Rect2(860,230,720+wide,392),"enemy_rows":{"art_top":230.0,"art_bottom":520.0,"hp_y":526.0,"status_y":566.0},
   "ribbon":Rect2(816,640,352,60),"skip_show":Rect2(1212,640,160,56),"energy":Rect2(372,648,80,80),"powers_transit":Rect2(372,584,80,56),
   "mana_bottle":Rect2(372,736,80,160),"mana_stock":Rect2(456,736,56,40),"mana_deposit":Rect2(456,780,56,56),"mana_withdraw":Rect2(456,840,56,56),
   "card_band":Rect2(520,724,944,176),"draw_pile":Rect2(524,836,56,56),"discard_pile":Rect2(1404,836,56,56),"hand_transit":Rect2(588,630,808,270),
   "action_caption":Rect2(1400,666,76,32),"action_orb":Rect2(1484,636,92,92),"end_turn":Rect2(1476,744,116,64),"surrender":Rect2(1476,824,116,56),
   "tree_hit":88.0,"tree_radii":Vector2(142,262),
   "park":Vector2(980,152),
  })
 # The body detail layer covers exactly the battle stage in both columns.
 out.detail_overlay=out.stage
 return out

# The left column of a page whose header ends at `top`. Everything stands on the page's bottom edge, so a
# header takes its height off the pillar and the picture from above and moves the "+" down; the row at the
# foot stays. `column` is the panel behind them.
static func left_column(regions: Dictionary, top: float) -> Dictionary:
 var below=func(rect: Rect2) -> Rect2: return Rect2(rect.position.x,rect.position.y+top,rect.size.x,rect.size.y-top)
 return {
  "column":below.call(regions.portrait_column),
  "pleasure_pillar":below.call(regions.pleasure_pillar),
  "portrait_art":below.call(regions.portrait_art),
  "column_foot":regions.column_foot,
  "body_plus":Rect2(regions.body_plus.position+Vector2(0,top),regions.body_plus.size),
 }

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
