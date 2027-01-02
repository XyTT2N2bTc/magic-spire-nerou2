extends RefCounted
# Motion numbers of the battle interface: lengths and delays in seconds, the overshoot factor and the
# two easing functions, each stated once. Presenters and checks read them from here by name; this file
# references nothing (no control, view or rule). Equal lengths are aliases of one tier and totals
# derive from their parts, so one change reaches every reader. Tweens that take the engine's own
# curves use the cubic ease out, the same curve as ease_out.

# Tiers: a short move, an unfolding, a fade.
const SHORT=0.15
const EXPAND=0.2
const FADE=0.11

# Restraint picker, entrance. Same-side row i of k starts ENTER_ROW_DELAY*i/(k-1) after the opening.
# From there its leader draws out from the ring over ENTER_LEADER, its frame pops from the leader join
# ENTER_POP_AFTER later over ENTER_POP (back_out), and its durability stroke draws STROKE_AFTER later
# over STROKE_SECONDS, landing with the frame. The last row lands at ENTER_SECONDS.
const ENTER_ROW_DELAY=0.08
const ENTER_LEADER=SHORT
const ENTER_POP_AFTER=0.06
const ENTER_POP=EXPAND
const STROKE_AFTER=0.1
const STROKE_SECONDS=0.16
const ENTER_SECONDS=ENTER_ROW_DELAY+maxf(ENTER_LEADER,maxf(ENTER_POP_AFTER+ENTER_POP,STROKE_AFTER+STROKE_SECONDS))
# Overshoot factor of back_out: the frame peaks at about 102.3 percent.
const POP_BACK=0.8

# Restraint picker, overlay. Card i starts min(i*SLIDE_CARD_DELAY, SLIDE_SPAN) after the opening and
# slides for SLIDE_SECONDS, so the last one lands at SLIDE_SECONDS+SLIDE_SPAN however long the stack;
# the dim comes in over DIM_FADE. Closing, the cards go back together over FOLD_SECONDS while the dim
# goes over DIM_OUT.
const SLIDE_SECONDS=EXPAND
const SLIDE_CARD_DELAY=0.02
const SLIDE_SPAN=0.06
const DIM_FADE=SHORT
const FOLD_SECONDS=SHORT
const DIM_OUT=SHORT

# Restraint picker, after a submit: the chosen stroke runs back over LEAVE_STROKE, the whole picture
# fades from LEAVE_FADE_AFTER over LEAVE_FADE, an open overlay's dim goes over the last DIM_OUT, and
# the node is gone at LEAVE_SECONDS.
const LEAVE_STROKE=SHORT
const LEAVE_FADE_AFTER=FADE
const LEAVE_FADE=FADE
const LEAVE_SECONDS=maxf(LEAVE_STROKE,LEAVE_FADE_AFTER+LEAVE_FADE)

# Action tree. Opening, the orb travels from its closed place to the centre over TREE_MOVE, the
# categories and their links unfold from the centre over TREE_INNER once it is there, and leaves that
# are out from the start unfold from their category over TREE_OUTER once the ring is there. Leaves the
# player unfolds take TREE_OUTER at once, while the ones they replace, like a folded tree, fade over
# TREE_CLOSE. Every segment runs on ease_out.
const TREE_MOVE=EXPAND
const TREE_INNER_AFTER=TREE_MOVE
const TREE_INNER=SHORT
const TREE_OUTER_AFTER=TREE_INNER_AFTER+TREE_INNER
const TREE_OUTER=SHORT
const TREE_CLOSE=FADE

# Action tree, landed. The icon of a usable node floats: its scale, its turn (radians) and its rise (share
# of the drawn radius) each follow a sine of their own speed (radians a second), so the three never line
# up; tree_float gives them. A node steps TREE_FLOAT_STEP radians away from the one before it, and a new
# one takes TREE_FLOAT_IN to reach the full swing. The node pointed at grows to TREE_HOT_SCALE, and back,
# over TREE_HOT on ease_out.
const TREE_FLOAT_SCALE=0.022
const TREE_FLOAT_TURN=0.026
const TREE_FLOAT_RISE=0.03
const TREE_FLOAT_SPEEDS=Vector3(1.9,1.3,1.6)
const TREE_FLOAT_STEP=2.4
const TREE_FLOAT_IN=EXPAND
const TREE_HOT_SCALE=1.13
const TREE_HOT=SHORT

# Motion trail: one afterimage per entry of TRAIL_LAGS, standing where its node was that many seconds
# before, at the opacity of the same entry of TRAIL_ALPHAS. At the node's peak speed an image is longer
# by TRAIL_STRETCH along the way, in step with the speed below it, and thinner by as much across.
const TRAIL_LAGS=[0.008,0.016,0.024]
const TRAIL_ALPHAS=[0.35,0.2,0.1]
const TRAIL_STRETCH=0.35

# Enemy action. One row per band of ui/combat_feedback.gd MOVES, in canvas pixels before ENEMY_FORCE: the way
# the portrait goes towards the hero, its lift and growth in place, and the swing and count of the screen
# shake when it lands (per_piece: what each piece after the first adds, up to most; from `many` pieces on
# the shake counts many_pulses). ENEMY_FORCE scales every distance and swing, never a count or a length.
const ENEMY_FORCE=0.6
const ENEMY_BANDS={
 "self":{"forward":0.0,"lift":14.0,"growth":0.05,"swing":0.0,"pulses":0},
 "miss":{"forward":28.0,"lift":0.0,"growth":0.0,"swing":0.0,"pulses":0},
 "tighten":{"forward":56.0,"lift":0.0,"growth":0.0,"swing":5.0,"pulses":1},
 "lock":{"forward":56.0,"lift":0.0,"growth":0.0,"swing":6.0,"pulses":1},
 "apply":{"forward":72.0,"lift":0.0,"growth":0.0,"swing":6.0,"pulses":1,"per_piece":1.0,"most":9.0,"many":3,"many_pulses":2},
 "set":{"forward":96.0,"lift":0.0,"growth":0.0,"swing":8.0,"pulses":2},
 "bind":{"forward":96.0,"lift":0.0,"growth":0.0,"swing":9.0,"pulses":2},
 "capture":{"forward":120.0,"lift":0.0,"growth":0.0,"swing":10.0,"pulses":3},
}
# Its clock, for a step of ENEMY_STEP seconds; another feedback speed scales all of it alike. Out, a stop, back,
# both ways on ease_out; the shake starts ENEMY_HIT after the start, when nearly all of the way is done.
const ENEMY_STEP=1.3
const ENEMY_OUT=0.18
const ENEMY_HOLD=0.08
const ENEMY_BACK=0.34
const ENEMY_HIT=0.11
# Steps of one enemy in a row: the way and the swing of the second, and of every later one, are these shares
# of a first step's; such a step shakes once at most and takes ENEMY_REPEAT_STEP of the length.
const ENEMY_REPEAT=[1.0,0.6,0.4]
const ENEMY_REPEAT_STEP=0.6
# The front edge of a moving portrait stops this far past the hero picture's right edge; with reduced motion
# a still outline of ENEMY_OUTLINE marks the acting enemy instead.
const ENEMY_HERO_GAP=16.0
const ENEMY_OUTLINE=4.0

# What a step plays: `repeat` steps of the same enemy came right before it and `pieces` restraints changed.
# length is its share of a full step.
static func enemy_move(band: String, pieces: int, repeat: int) -> Dictionary:
 var row=ENEMY_BANDS[band]
 var share=ENEMY_FORCE*float(ENEMY_REPEAT[mini(repeat,ENEMY_REPEAT.size()-1)])
 var swing=float(row.swing);var pulses=int(row.pulses)
 if row.has("per_piece"):
  swing=minf(swing+float(row.per_piece)*maxi(0,pieces-1),float(row.most))
  if pieces>=int(row.many): pulses=int(row.many_pulses)
 return {"forward":float(row.forward)*share,"lift":float(row.lift)*ENEMY_FORCE,"growth":float(row.growth)*ENEMY_FORCE,
  "swing":swing*share,"pulses":mini(pulses,1) if repeat>0 else pulses,"length":ENEMY_REPEAT_STEP if repeat>0 else 1.0}

# How far along its way the portrait is `at` seconds into a step of ENEMY_STEP: 0 -> 1, a stop, 1 -> 0.
static func enemy_way(at: float) -> float:
 if at<ENEMY_OUT: return ease_out(at/ENEMY_OUT)
 return 1.0-ease_out((at-ENEMY_OUT-ENEMY_HOLD)/ENEMY_BACK)

# Restraint changes on show, after the enemies' last step, on that step's clock (another feedback speed scales
# both alike). The page comes in over CHANGE_IN as it was before, stands CHANGE_BEFORE while what stays fades
# to CHANGE_DIM, then the changes run, CHANGE_STEP each and CHANGE_NEXT apart, all of them within
# CHANGE_SPAN_MIN to CHANGE_SPAN_MAX; it stands CHANGE_HOLD and CHANGE_HOLD_MORE for each one after the first, up
# to CHANGE_HOLD_MAX, and goes over CHANGE_OUT. Split over pages, each page takes CHANGE_PAGE with its changes
# inside, less when the whole would outlast CHANGE_LIMIT. A lock travels CHANGE_LOCK_DROP pixels, a "+n" that grows
# starts at CHANGE_COUNT_JUMP of its size; reduced motion shows what left at CHANGE_GHOST.
const CHANGE_IN=EXPAND
const CHANGE_BEFORE=0.35
const CHANGE_DIM=0.35
const CHANGE_STEP=0.37
const CHANGE_NEXT=0.08
const CHANGE_SPAN_MIN=CHANGE_STEP+CHANGE_NEXT
const CHANGE_SPAN_MAX=0.8
const CHANGE_HOLD=1.0
const CHANGE_HOLD_MORE=0.05
const CHANGE_HOLD_MAX=1.35
const CHANGE_OUT=EXPAND
const CHANGE_PAGE=0.9
const CHANGE_LIMIT=4.5
const CHANGE_LOCK_DROP=14.0
const CHANGE_COUNT_JUMP=1.5
const CHANGE_GHOST=0.5

# How long `count` changes of one page run. With `swapped` a piece takes the place of another on its part: the
# last change then starts only when the first is over.
static func change_span(count: int, swapped: bool=false) -> float:
 return CHANGE_SPAN_MAX if swapped else clampf(CHANGE_STEP+CHANGE_NEXT*float(count-1),CHANGE_SPAN_MIN,CHANGE_SPAN_MAX)

static func change_page_seconds(pages: int) -> float:
 return minf(CHANGE_PAGE,(CHANGE_LIMIT-CHANGE_IN-CHANGE_BEFORE-CHANGE_OUT)/float(pages))

# The page on show `at` seconds in, counted from 0, and the seconds into its changes (below 0 before them).
static func change_page(at: float, pages: int) -> int:
 return clampi(floori((at-CHANGE_IN-CHANGE_BEFORE)/change_page_seconds(pages)),0,pages-1) if pages>1 else 0

static func change_into(at: float, pages: int) -> float:
 return at-CHANGE_IN-CHANGE_BEFORE-(float(change_page(at,pages))*change_page_seconds(pages) if pages>1 else 0.0)

# The whole show: one page of `count` changes running for `span`, or `pages` of them.
static func change_seconds(count: int, span: float, pages: int) -> float:
 var middle=change_page_seconds(pages)*float(pages) if pages>1 else span+clampf(CHANGE_HOLD+CHANGE_HOLD_MORE*float(count-1),CHANGE_HOLD,CHANGE_HOLD_MAX)
 return CHANGE_IN+CHANGE_BEFORE+middle+CHANGE_OUT

# Scale (about 1), turn and rise of a floating icon at a moment, for a node `phase` radians along.
static func tree_float(at: float, phase: float) -> Vector3:
 return Vector3(1.0+TREE_FLOAT_SCALE*sin(at*TREE_FLOAT_SPEEDS.x+phase),TREE_FLOAT_TURN*sin(at*TREE_FLOAT_SPEEDS.y+phase),TREE_FLOAT_RISE*sin(at*TREE_FLOAT_SPEEDS.z+2.0*phase))

# Cubic ease out, 0 -> 1: fast at the start, slowing to a stop. `p` is clamped to 0..1, so a clock
# before its start reads 0 and one past its end exactly 1.
static func ease_out(p: float) -> float:
 return 1.0-pow(1.0-clampf(p,0.0,1.0),3.0)

# Overshooting ease out, 0 -> 1: a little past 1 on the way (POP_BACK), exactly 1 at the end; clamped
# like ease_out.
static func back_out(p: float) -> float:
 var left=clampf(p,0.0,1.0)-1.0
 return 1.0+(POP_BACK+1.0)*pow(left,3.0)+POP_BACK*pow(left,2.0)
