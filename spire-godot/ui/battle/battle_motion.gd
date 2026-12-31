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
