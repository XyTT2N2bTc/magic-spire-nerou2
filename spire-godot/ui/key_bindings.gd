extends RefCounted

const Palette=preload("res://ui/visual_theme.gd")
const BasicAttacks=preload("res://data/basic_attacks.gd")

# Entry -> [display name, default key codes...]. A code is a key code OR-ed with its modifier mask (the
# form ui/keyboard_input.gd::handle builds); 0 is an unbound slot, which only leaf_* entries may hold.
# Leaf names declared in data/basic_attacks.gd::TYPES are read from it so they cannot drift; the kick
# variants of core/game.gd::kick_profile and the witch forms of core/witch_character.gd::attack_offer_fact
# are built inside core functions, so those leaves repeat the game names and must follow them by hand.
const ACTIONS={
 "card_1":["第1张手牌",KEY_1],"card_2":["第2张手牌",KEY_2],"card_3":["第3张手牌",KEY_3],"card_4":["第4张手牌",KEY_4],"card_5":["第5张手牌",KEY_5],
 "card_6":["第6张手牌",KEY_6],"card_7":["第7张手牌",KEY_7],"card_8":["第8张手牌",KEY_8],"card_9":["第9张手牌",KEY_9],"card_10":["第10张手牌",KEY_0],
 "flip":["翻面／切换",KEY_R],"confirm":["使用／确认目标",KEY_SPACE,KEY_ENTER],"next":["下一个目标",KEY_TAB],"previous":["上一个目标",KEY_TAB|KEY_MASK_SHIFT],
 "end":["结束回合",KEY_E],"page_1":["行动页第1键",KEY_Z],"page_2":["行动页第2键",KEY_X],"page_3":["行动页第3键",KEY_V],"page_4":["行动页第4键",KEY_F],
 "draw":["抽牌堆",KEY_A],"discard":["弃牌堆",KEY_D],"deck":["完整卡组",KEY_C],"powers":["能力区",KEY_P],"items":["道具",KEY_I],
 "body":["身体与拘束具",KEY_B],"status":["角色状态",KEY_S],"map":["地图",KEY_M],"log":["行动日志",KEY_L],
 "leaf_strike_0":[BasicAttacks.TYPES.strike[0].name,0],"leaf_strike_1":[BasicAttacks.TYPES.strike[1].name,KEY_Z|KEY_MASK_CTRL],
 "leaf_heavy_0":[BasicAttacks.TYPES.heavy[0].name,0],"leaf_heavy_1":[BasicAttacks.TYPES.heavy[1].name,KEY_V|KEY_MASK_CTRL],
 "leaf_kick_0":[BasicAttacks.TYPES.kick[0].name,0],"leaf_kick_1":[BasicAttacks.TYPES.kick[1].name,KEY_X|KEY_MASK_CTRL],"leaf_kick_2":[BasicAttacks.TYPES.kick[2].postures.stand.name+"／"+BasicAttacks.TYPES.kick[2].postures.sit.name,KEY_X|KEY_MASK_CTRL|KEY_MASK_SHIFT],"leaf_kick_3":[BasicAttacks.TYPES.kick[3].name,KEY_X|KEY_MASK_CTRL|KEY_MASK_ALT],
 "leaf_kick_4":["并拢飞踢",0],"leaf_kick_5":["并腿蹬击",0],"leaf_kick_6":["坐姿踢击",0],"leaf_kick_7":[BasicAttacks.TYPES.kick[2].postures.sit.name,0],
 "leaf_fireball_0":[BasicAttacks.TYPES.fireball[0].name,0],
 "leaf_witch_hand_0":["手部施法",KEY_1|KEY_MASK_CTRL],"leaf_witch_mouth_0":["嘴部施法",KEY_2|KEY_MASK_CTRL],"leaf_witch_legs_0":["腿部施法",KEY_3|KEY_MASK_CTRL],"leaf_witch_mind_0":["精神施法",KEY_4|KEY_MASK_CTRL],
 "leaf_witch_hand_1":["火焰箭／烈焰箭／炎枪术",KEY_1|KEY_MASK_CTRL|KEY_MASK_SHIFT],"leaf_witch_mouth_1":["吹雪／冰风／暴风雪",KEY_2|KEY_MASK_CTRL|KEY_MASK_SHIFT],"leaf_witch_legs_1":["魔女飞踹！",KEY_3|KEY_MASK_CTRL|KEY_MASK_SHIFT],"leaf_witch_mind_1":["思维侵入／思维扰乱／思维破坏",KEY_4|KEY_MASK_CTRL|KEY_MASK_SHIFT],
 "leaf_release_region_head":["挣脱 · 头颈",KEY_1|KEY_MASK_CTRL|KEY_MASK_ALT],"leaf_release_region_upper":["挣脱 · 手胸",KEY_2|KEY_MASK_CTRL|KEY_MASK_ALT],"leaf_release_region_intimate":["挣脱 · 性器",KEY_3|KEY_MASK_CTRL|KEY_MASK_ALT],"leaf_release_region_lower":["挣脱 · 臀腿",KEY_4|KEY_MASK_CTRL|KEY_MASK_ALT],
 "leaf_posture_stand":["站起",KEY_UP|KEY_MASK_CTRL],"leaf_posture_sit":["坐下／坐起",KEY_LEFT|KEY_MASK_CTRL],"leaf_posture_lie":["躺下",KEY_DOWN|KEY_MASK_CTRL],"leaf_posture_stand_wall":["贴墙站起",KEY_UP|KEY_MASK_CTRL|KEY_MASK_SHIFT],
 "leaf_wall_toward":["向墙移动",KEY_W|KEY_MASK_CTRL],"leaf_deep_breath":["深呼吸",KEY_Q|KEY_MASK_CTRL]}
# The one declaration of which action-tree leaf each leaf_* entry names (the leaf's node name). Only the
# table and its keys live here; triggering a leaf is not wired yet, so match_key() skips leaf entries.
const LEAVES={
 "leaf_strike_0":"BasicAttack_strike_0","leaf_strike_1":"BasicAttack_strike_1","leaf_heavy_0":"BasicAttack_heavy_0","leaf_heavy_1":"BasicAttack_heavy_1",
 "leaf_kick_0":"BasicAttack_kick_0","leaf_kick_1":"BasicAttack_kick_1","leaf_kick_2":"BasicAttack_kick_2","leaf_kick_3":"BasicAttack_kick_3",
 "leaf_kick_4":"BasicAttack_kick_4","leaf_kick_5":"BasicAttack_kick_5","leaf_kick_6":"BasicAttack_kick_6","leaf_kick_7":"BasicAttack_kick_7",
 "leaf_fireball_0":"BasicAttack_fireball_0",
 "leaf_witch_hand_0":"BasicAttack_witch_hand_0","leaf_witch_mouth_0":"BasicAttack_witch_mouth_0","leaf_witch_legs_0":"BasicAttack_witch_legs_0","leaf_witch_mind_0":"BasicAttack_witch_mind_0",
 "leaf_witch_hand_1":"BasicAttack_witch_hand_1","leaf_witch_mouth_1":"BasicAttack_witch_mouth_1","leaf_witch_legs_1":"BasicAttack_witch_legs_1","leaf_witch_mind_1":"BasicAttack_witch_mind_1",
 "leaf_release_region_head":"QuickRelease_region_head","leaf_release_region_upper":"QuickRelease_region_upper","leaf_release_region_intimate":"QuickRelease_region_intimate","leaf_release_region_lower":"QuickRelease_region_lower",
 "leaf_posture_stand":"Posture_stand","leaf_posture_sit":"Posture_sit","leaf_posture_lie":"Posture_lie","leaf_posture_stand_wall":"Posture_stand_wall",
 "leaf_wall_toward":"WallMove_toward","leaf_deep_breath":"DeepBreath"}
# Page key -> the attack type of the default page. One table serves both directions: the first file format
# stored these four keys under the attack type names, and the existing keyboard path still dispatches a page
# key as its default-page attack (match_key returns the type), so the four keys act exactly as before.
const PAGE_TYPES={"page_1":"strike","page_2":"kick","page_3":"heavy","page_4":"fireball"}
const CATEGORIES=["attack","cast","release","self"]
const VERSION=2
var bindings={}
var hold_end=false
# The category the four page keys are pinned to; empty is the default page. Persisted here only.
var pinned_category=""
var path="user://key-bindings.cfg"
var persist=true
var error=""

func _init() -> void:
 defaults()

func defaults() -> void:
 bindings.clear()
 for id in ACTIONS: bindings[id]=ACTIONS[id].slice(1)
 hold_end=false
 pinned_category=""

# A file read in an older format is written back once in the current one.
func initialize(enabled: bool) -> void:
 persist=enabled
 if not persist: return
 if _read_bindings(path)==1: save()

# Legacy import (docs/spec/save-fixed-points.md「旧目录导入」): read another path through the same
# reader as initialize() (_read_bindings below, migration included), then write this module's own path
# through save().
func import_from(source: String) -> bool:
 if not persist: return false
 if _read_bindings(source)==0: return false
 save()
 return error==""

# The single reader of a key-bindings file, shared by initialize() and import_from(); returns the format
# version it read, or 0 when it took nothing (file missing or unreadable, no bindings table, or any illegal
# entry: no half table is ever taken). Version 1 (no version key) is migrated first: the old heavy/kick swap,
# then the four attack type names become their page keys with the key codes kept. Every entry present must
# be a known one with its slot count of distinct, non-Escape, positive codes (a leaf slot may also be 0).
# A missing entry takes its default; a default code the file already uses leaves that slot unbound, and a
# non-leaf entry that would have to be unbound makes the file illegal. pinned_category outside CATEGORIES
# reads as empty.
func _read_bindings(file: String) -> int:
 var config=ConfigFile.new()
 if config.load(file)!=OK or not config.has_section_key("keyboard","bindings"): return 0
 var saved=config.get_value("keyboard","bindings")
 var version=config.get_value("keyboard","version",1)
 if not saved is Dictionary or not version is int or version not in [1,VERSION]: return 0
 saved=saved.duplicate(true)
 if version==1:
  if saved.get("heavy")==[KEY_X] and saved.get("kick")==[KEY_V]:
   saved.heavy=[KEY_V];saved.kick=[KEY_X]
  for page in PAGE_TYPES:
   if saved.has(page): return 0
   if saved.has(PAGE_TYPES[page]):
    saved[page]=saved[PAGE_TYPES[page]];saved.erase(PAGE_TYPES[page])
 var used={}
 for id in saved:
  if not id is String or not ACTIONS.has(id): return 0
  var keys=saved[id]
  if not keys is Array or keys.size()!=ACTIONS[id].size()-1: return 0
  for key in keys:
   if not key is int: return 0
   if key==0 and is_leaf(id): continue
   if key<=0 or (key & KEY_CODE_MASK)==KEY_ESCAPE or used.has(key): return 0
   used[key]=true
 var table={}
 for id in ACTIONS:
  if saved.has(id):
   table[id]=saved[id];continue
  var keys=[]
  for key in ACTIONS[id].slice(1):
   if key!=0 and used.has(key):
    if not is_leaf(id): return 0
    key=0
   if key!=0: used[key]=true
   keys.append(key)
  table[id]=keys
 bindings=table
 hold_end=config.get_value("keyboard","hold_end",false)==true
 var category=config.get_value("keyboard","pinned_category","")
 pinned_category=category if category is String and category in CATEGORIES else ""
 return version

func assign(id: String, slot: int, key: int) -> bool:
 error=""
 if (key & KEY_CODE_MASK)==KEY_ESCAPE:
  error="Esc用于取消和返回。";return false
 for other in bindings:
  for index in range(bindings[other].size()):
   if bindings[other][index]==key and (other!=id or index!=slot):
    error="%s已用于「%s」。" % [OS.get_keycode_string(key),ACTIONS[other][0]];return false
 bindings[id][slot]=key;save();return true

# Unbinds every slot of a leaf entry; any other entry always keeps a key.
func clear(id: String) -> bool:
 if not is_leaf(id) or not bindings.has(id): return false
 bindings[id]=bindings[id].map(func(_key):return 0);save()
 return true

# Whether an entry is an action-tree leaf; LEAVES is the one declaration of leaf entries.
func is_leaf(id) -> bool:
 return LEAVES.has(id)

func save() -> void:
 error=""
 if not persist: return
 var config=ConfigFile.new();config.set_value("keyboard","bindings",bindings);config.set_value("keyboard","hold_end",hold_end)
 config.set_value("keyboard","pinned_category",pinned_category);config.set_value("keyboard","version",VERSION)
 if config.save(path)!=OK: error="键位保存失败，请重试。"

# The action a pressed code names. Leaf entries have no trigger yet and are skipped; a page key answers
# with its default-page attack type, the name the keyboard path dispatches.
func match_key(key: int) -> String:
 for id in bindings:
  if is_leaf(id) or key not in bindings[id]: continue
  return PAGE_TYPES.get(id,id)
 return ""

func caption(id: String) -> String:
 return " / ".join(bindings[id].filter(func(key):return key!=0).map(func(key):return OS.get_keycode_string(key)))

func build(host, content: VBoxContainer, input) -> void:
 var note=host._label("Esc 固定用于取消选择、关闭窗口或菜单。",14,Palette.color(&"text.muted"));content.add_child(note)
 var hold=CheckBox.new();hold.name="HoldEndTurn";hold.text="结束回合需长按 0.5 秒";hold.button_pressed=hold_end;content.add_child(hold)
 hold.toggled.connect(func(value):hold_end=value;save())
 var message=host._label(input.binding_message if input.binding_message!="" else error,15,Palette.color(&"state.danger"));message.name="KeyBindingMessage";content.add_child(message)
 var list=host._scroll(content)
 var grid=GridContainer.new();grid.columns=2;grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL;grid.add_theme_constant_override("h_separation",24);list.add_child(grid)
 for id in ACTIONS:
  var row=HBoxContainer.new();row.custom_minimum_size.x=350;grid.add_child(row)
  var label=host._label(ACTIONS[id][0],15);label.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(label)
  for slot in range(bindings[id].size()):
   var key=bindings[id][slot]
   var text="等待按键…" if input.capture_id==id and input.capture_slot==slot else ("未绑定" if key==0 else OS.get_keycode_string(key))
   var button=host._button(text,func():input.capture_id=id;input.capture_slot=slot;input.binding_message="请按下新按键，按 Esc 取消。";host._refresh_drawers(),Palette.color(&"accent.focus"))
   button.name="KeyBinding_"+id+"_"+str(slot);button.custom_minimum_size=Vector2(90,34);row.add_child(button)
  if is_leaf(id):
   var unbind=host._button("清除绑定",func():
    if input.capture_id==id: input.capture_id=""
    input.binding_message="";clear(id);host._refresh_drawers(),Palette.color(&"text.muted"))
   unbind.name="ClearKeyBinding_"+id;unbind.custom_minimum_size=Vector2(56,34);unbind.disabled=bindings[id].all(func(key):return key==0);row.add_child(unbind)
 var reset=host._button("恢复默认键位",func():defaults();save();input.capture_id="";input.binding_message="";host._refresh_drawers();input.refresh_hints.call_deferred())
 reset.name="ResetKeyBindings";content.add_child(reset)
