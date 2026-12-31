extends RefCounted
const Click=preload("res://tests/interface_ui_cases.gd")
const Settings=preload("res://ui/key_bindings.gd")
const Queries=preload("res://ui/target_queries.gd")

# The key alone, in the frame of the call; `key` also waits for what it shows.
static func push(t, code: int, down: bool=true, shift: bool=false, echo: bool=false) -> void:
 var event=InputEventKey.new();event.keycode=code;event.pressed=down;event.shift_pressed=shift;event.echo=echo
 t.root.push_input(event,true)

static func key(t, code: int, down: bool=true, shift: bool=false, echo: bool=false) -> void:
 push(t,code,down,shift,echo);await t.frames()

static func tap(t, code: int, shift: bool=false) -> void:
 await key(t,code,true,shift);await key(t,code,false,shift)

# Page keys on a folded and on an open tree: Z arms the elbow awaiting a target with the tree folded
# either way (no payment); the first Escape drops the parked attack, an open tree folds on Escape and
# keeps its category for the next opening.
static func menu_keys(t) -> void:
 var ui=t.ui;var input=ui.keyboard_input
 input.settings.defaults();input.held_keys.clear();input.clear()
 ui.restart(42);await t.frames()
 var frozen=ui.game.export_snapshot()
 t.check(not ui.action_menu_open and ui.find_child("ActionCategory_attack",true,false)==null,"MENU KEYS fixture starts with the tree folded")
 await tap(t,KEY_Z)
 t.check(not ui.action_menu_open and input.selection.get("type","")=="strike" and not input.choices.is_empty() and ui.game.export_snapshot()==frozen,"MENU KEYS Z selects the elbow awaiting a target without opening the tree")
 await tap(t,KEY_ESCAPE)
 t.check(input.selection.is_empty() and not ui.show_menu,"MENU KEYS first Escape cancels the pending attack")
 t.action_button("DeepBreath","node")
 await tap(t,KEY_X)
 t.check(not ui.action_menu_open and input.selection.get("type","")=="kick" and ui.game.export_snapshot()==frozen,"MENU KEYS X on an open tree folds it and selects the kick")
 await tap(t,KEY_ESCAPE)
 t.action_button("DeepBreath","node")
 await tap(t,KEY_ESCAPE);await tap(t,KEY_ESCAPE)
 t.check(not ui.action_menu_open and not ui.show_menu and ui.game.export_snapshot()==frozen,"MENU KEYS Escape folds the leaves, then the tree, before any drawer")
 var assigned=input.settings.assign("page_1",0,KEY_Q)
 await tap(t,KEY_Z)
 var replaced=input.selection.is_empty()
 await tap(t,KEY_Q)
 t.check(assigned and replaced and input.selection.get("type","")=="strike" and ui.game.export_snapshot()==frozen,"MENU KEYS a custom page key arms the elbow in place of Z")
 await tap(t,KEY_ESCAPE)
 input.settings.defaults();input.held_keys.clear();input.clear()
 # Round trips across tree fold/unfold, overlay open/close and a hand fan reorder never leave a
 # freed or duplicated hit target behind, and the keyboard focus never rests on a dead node.
 var click=preload("res://tests/target_sidebar_ui_cases.gd")
 var stale=[]
 for step in ["fold","unfold","overlay","close","unfold","reorder","fold"]:
  match step:
   "fold","unfold": await click.press(t,ui.find_child("ActionMenuButton",true,false))
   "overlay","close": await tap(t,KEY_B)
   "reorder": ui.game.state.hand.reverse();ui.render();await t.frames()
  var problem=dead_hit_targets(t)
  if problem!="": stale.append(step+": "+problem)
 t.check(stale.is_empty() and ui.game.state.hand.size()>1,"MENU KEYS tree, overlay and hand fan round trips keep every candidate button and the focus chain live and unique: "+str(stale))
 input.settings.defaults();input.held_keys.clear();input.clear()
 ui.restart(42);await t.frames()

# "" when every registered candidate button is a live, in-tree node that is the only visible node
# of its name, and the focus owner and focus chain hold no freed or dying control; otherwise the
# first problem found.
static func dead_hit_targets(t) -> String:
 var ui=t.ui
 for key in ui.candidate_buttons:
  var button=ui.candidate_buttons[key]
  if not is_instance_valid(button) or button.is_queued_for_deletion() or not button.is_inside_tree(): return "freed candidate "+str(key)
  if button.is_visible_in_tree() and ui.find_children(String(button.name),"",true,false).filter(func(node):return node is Control and node.is_visible_in_tree()).size()!=1: return "duplicate visible "+String(button.name)
 var focus=ui.get_viewport().gui_get_focus_owner()
 if focus!=null and (not is_instance_valid(focus) or focus.is_queued_for_deletion() or not focus.is_inside_tree()): return "dead focus owner"
 var chain=[]
 ui.keyboard_input.collect_focus(ui,chain)
 for control in chain:
  if not is_instance_valid(control) or control.is_queued_for_deletion(): return "dead focus chain node"
 return ""

# Keyboard focus on the tree (real keys): Down enters the ring and the leaves of a category, Left and
# Right stay on a ring, Up goes back, Tab walks every node on show, and Enter presses the focused one.
# The release category has nothing below it: Down stays, Enter opens the picker with no command. Under an
# open drawer the arrows stop at the tree: they move, unfold and play nothing until it is closed.
static func tree_focus_keys(t) -> void:
 var ui=t.ui;var input=ui.keyboard_input
 input.settings.defaults();input.held_keys.clear();input.clear()
 ui.restart(42);ui.game.state.equipment.clear();ui.game.add_fixture("ankle",60,100);ui.render();await t.frames()
 var frozen=ui.game.export_snapshot()
 var at=func() -> String:
  var owner=ui.get_viewport().gui_get_focus_owner()
  return String(owner.name) if owner!=null else ""
 ui.find_child("ActionMenuButton",true,false).grab_focus()
 await tap(t,KEY_ENTER)
 var path=[ui.action_menu_open]
 for code in [KEY_DOWN,KEY_RIGHT]:
  await tap(t,code);path.append(at.call())
 while at.call()!="ActionCategory_attack" and path.size()<8:
  await tap(t,KEY_RIGHT);path.append(at.call())
 await tap(t,KEY_DOWN)
 var first=at.call()
 await tap(t,KEY_RIGHT)
 var second=at.call()
 await tap(t,KEY_LEFT);await tap(t,KEY_UP)
 var back=at.call()
 await tap(t,KEY_UP)
 var centre=at.call()
 t.check(path[0]==true and first=="BasicAttack_strike_0" and second=="BasicAttack_strike_1" and back=="ActionCategory_attack" and centre=="ActionMenuButton" and ui.action_tree_category=="attack" and ui.game.export_snapshot()==frozen,"TREE FOCUS tree_focus_keys: arrows walk the ring, enter the leaves and come back: "+str([path,first,second,back,centre]))
 var seen=[]
 for i in 40:
  await tap(t,KEY_TAB)
  if at.call() in seen: break
  seen.append(at.call())
 var tree=ui._action_tree()
 t.check(seen.size()==1+tree._inner.size()+tree._outer.size(),"TREE FOCUS tree_focus_keys: Tab walks every node on show once: "+str(seen))
 tree.node("ManualRelease").grab_focus()
 await tap(t,KEY_DOWN)
 var stayed=at.call()
 await tap(t,KEY_ENTER)
 t.check(stayed=="ManualRelease" and ui._body_overlay_mode()=="restraint" and not ui.action_menu_open and ui.game.export_snapshot()==frozen,"TREE FOCUS tree_focus_keys: nothing lies below the release category and Enter opens its picker with no command: "+stayed)
 await tap(t,KEY_ESCAPE)
 var still=ui.display_settings.reduced_card_motion
 ui.display_settings.reduced_card_motion=false
 ui.restart(42);await t.frames()
 t.tap(ui.find_child("ActionMenuButton",true,false))
 tree=ui._action_tree()
 tree.node("ActionCategory_attack").grab_focus()
 await tap(t,KEY_L)
 var behind=[ui.show_log and ui.action_menu_open and at.call()=="ActionCategory_attack"]
 for code in [KEY_DOWN,KEY_RIGHT,KEY_LEFT,KEY_UP]:
  push(t,code);behind.append(ui.show_log and at.call()=="ActionCategory_attack" and ui.action_tree_category=="" and tree._tween==null);push(t,code,false)
 await tap(t,KEY_L)
 behind.append(not ui.show_log and ui.action_menu_open)
 await tap(t,KEY_DOWN)
 behind.append(at.call()=="BasicAttack_strike_0" and ui.action_tree_category=="attack")
 t.check(behind.all(func(step):return step),"TREE FOCUS tree_focus_keys: the arrows reach nothing of a tree under an open drawer and work again once it is closed: "+str(behind))
 ui.display_settings.reduced_card_motion=still
 ui.restart(42);await t.frames()

# Keys while the tree moves: the Down that unfolds a category starts the motion, and neither its own release
# nor its repeats cut it short; the next key lands it and moves the focus once, on the landed tree.
static func tree_motion_keys(t) -> void:
 var ui=t.ui
 var still=ui.display_settings.reduced_card_motion
 var wheel=preload("res://tests/basic_attack_ui_cases.gd");var motion=preload("res://ui/battle/battle_motion.gd")
 ui.display_settings.reduced_card_motion=false
 ui.restart(42);await t.frames()
 var frozen=ui.game.export_snapshot()
 var at=func() -> String: return String(ui.get_viewport().gui_get_focus_owner().name) if ui.get_viewport().gui_get_focus_owner()!=null else ""
 t.tap(ui.find_child("ActionMenuButton",true,false))
 var tree=ui._action_tree()
 tree.node("ActionCategory_attack").grab_focus()
 push(t,KEY_DOWN);wheel.hold(tree)
 var tween=tree._tween
 wheel.run_to(tree,motion.TREE_OUTER/2.0)
 push(t,KEY_DOWN,true,false,true);push(t,KEY_DOWN,false)
 var kept=[tween!=null,tree._tween==tween,not wheel.landed(tree),at.call()]
 push(t,KEY_RIGHT)
 var moved=[wheel.landed(tree),at.call()]
 push(t,KEY_RIGHT,false)
 t.check(kept==[true,true,true,"BasicAttack_strike_0"] and moved==[true,"BasicAttack_strike_1"] and at.call()=="BasicAttack_strike_1" and ui.game.export_snapshot()==frozen,"TREE FOCUS tree_motion_keys: the key that unfolds lets the motion run and the next one lands it and moves once: "+str([kept,moved]))
 ui.display_settings.reduced_card_motion=still
 ui.restart(42);await t.frames()

# Key-bindings import parity (docs/spec/save-fixed-points.md legacy import section): one key-bindings.cfg read by initialize() and
# imported by import_from() leaves both owners with the same table and hold setting. A legal table is taken
# whole and a missing action takes its default; a reused, Escape, missing-slot, non-integer or non-positive
# key, a table of the wrong type or a missing section leaves both on the defaults they held before the read.
# hold_end is only ever written as a bool, so the rows keep it a bool or leave it out.
static func keyboard_import_matches_initialize(t) -> void:
 var root="res://build/keyboard-parity-%d-%d" % [OS.get_process_id(),Time.get_ticks_usec()]
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(root))
 # Every fixture file carries an unrelated section, so a file without keyboard keys still loads.
 var write=func(name: String, values: Dictionary) -> String:
  var file=root.path_join(name)
  var config=ConfigFile.new()
  config.set_value("unrelated","key",1)
  for key in values: config.set_value("keyboard",key,values[key])
  config.save(file)
  return file
 var legal=Settings.new().bindings.duplicate(true)
 legal.card_1=[KEY_F1];legal.end=[KEY_Q];legal.confirm=[KEY_KP_ENTER,KEY_ENTER]
 var reused=legal.duplicate(true);reused.card_2=[KEY_F1]
 var escape=legal.duplicate(true);escape.card_3=[KEY_ESCAPE]
 var short=legal.duplicate(true);short.confirm=[KEY_KP_ENTER]
 var typed=legal.duplicate(true);typed.card_4=["4"]
 var zero=legal.duplicate(true);zero.card_5=[0]
 var missing=legal.duplicate(true);missing.erase("log")
 # Each row is a current-format file; "expected" is the table both readers must land on: the file's own
 # table when it is accepted (a missing entry takes its default), the defaults when it is refused.
 var defaults=Settings.new().bindings
 var filled_log=missing.duplicate(true);filled_log.log=defaults.log.duplicate()
 var rows=[
  {"name":"legal table with hold-to-end","bindings":legal,"hold_end":true,"expected":legal},
  {"name":"legal table without the hold key","bindings":legal,"expected":legal},
  {"name":"a key used twice","bindings":reused,"hold_end":true,"expected":defaults},
  {"name":"Escape bound","bindings":escape,"hold_end":true,"expected":defaults},
  {"name":"wrong slot count","bindings":short,"hold_end":true,"expected":defaults},
  {"name":"non-integer key","bindings":typed,"hold_end":true,"expected":defaults},
  {"name":"non-positive key","bindings":zero,"hold_end":true,"expected":defaults},
  {"name":"an action missing","bindings":missing,"hold_end":true,"expected":filled_log},
  {"name":"bindings that are not a table","bindings":"F1","hold_end":true,"expected":defaults},
  {"name":"no keyboard section","expected":defaults},
 ]
 for index in range(rows.size()):
  var row=rows[index]
  var values={}
  for key in ["bindings","hold_end"]:
   if row.has(key): values[key]=row[key]
  if row.has("bindings"): values["version"]=Settings.VERSION
  var source=write.call("source-%d.cfg" % index,values)
  var importer=Settings.new()
  importer.path=root.path_join("absent-%d.cfg" % index)
  importer.initialize(true)
  importer.path=root.path_join("imported-%d.cfg" % index)
  importer.import_from(source)
  var reader=Settings.new()
  reader.path=source
  reader.initialize(true)
  t.check(reader.bindings==importer.bindings and reader.hold_end==importer.hold_end,"KEYS keyboard_import_matches_initialize ["+String(row.name)+"]: import_from() keeps exactly the bindings and hold setting initialize() reads from the same file: same_table="+str(reader.bindings==importer.bindings)+" initialize_hold="+str(reader.hold_end)+" import_hold="+str(importer.hold_end))
  var verdict="accepted" if row.expected!=defaults else "refused"
  t.check(reader.bindings==row.expected and importer.bindings==row.expected and reader.hold_end==(verdict=="accepted" and row.get("hold_end",false)),"KEYS keyboard_import_matches_initialize ["+String(row.name)+"]: the file is "+verdict+" by both readers: initialize_expected="+str(reader.bindings==row.expected)+" import_expected="+str(importer.bindings==row.expected)+" initialize_defaults="+str(reader.bindings==defaults)+" initialize_hold="+str(reader.hold_end))
 # Reader migration (docs/design/input-controls.md key table): a file without a version is a first-format table;
 # its old heavy/kick pair is swapped back, its four attack keys become page_1..page_4 with their key codes,
 # missing entries take their defaults, a default already used by the file is left unbound, and the file is
 # written back as version 2. Any illegal entry still drops the whole table, pinned_category included; an
 # unknown category reads as empty. Restoring defaults after a migrated read matches a fresh install.
 var fresh=Settings.new()
 var old={}
 for id in ["card_1","card_2","card_3","card_4","card_5","card_6","card_7","card_8","card_9","card_10","flip","confirm","next","previous","end","draw","discard","deck","powers","items","body","status","map","log"]: old[id]=fresh.bindings[id].duplicate()
 old.strike=[KEY_Q];old.heavy=[KEY_V];old.kick=[KEY_X];old.fireball=[KEY_F]
 var source=write.call("old.cfg",{"bindings":old,"hold_end":true})
 var reader=Settings.new();reader.path=source;reader.initialize(true)
 var written=ConfigFile.new();written.load(source)
 t.check(reader.bindings.get("page_1")==[KEY_Q] and reader.bindings.get("page_2")==[KEY_X] and reader.bindings.get("page_3")==[KEY_V] and reader.bindings.get("page_4")==[KEY_F] and reader.bindings.get("leaf_strike_1")==[KEY_Z|KEY_MASK_CTRL] and reader.bindings.get("leaf_kick_2")==[KEY_X|KEY_MASK_CTRL|KEY_MASK_SHIFT] and reader.bindings.get("leaf_kick_4")==[0] and reader.bindings.get("leaf_strike_0")==[0] and reader.hold_end and not reader.bindings.has("strike") and written.get_value("keyboard","version",0)==2,"KEYS keyboard_import_matches_initialize migration, old file: attack keys become page keys with their codes, leaves take default chords, hold kept, version 2 written: page_1="+str(reader.bindings.get("page_1"))+" version="+str(written.get_value("keyboard","version",0)))
 var importer=Settings.new();importer.path=root.path_join("old-imported.cfg");importer.import_from(source)
 var imported=ConfigFile.new();imported.load(importer.path)
 t.check(importer.bindings==reader.bindings and imported.get_value("keyboard","version",0)==2,"KEYS keyboard_import_matches_initialize migration, old file: import_from() migrates through the same reader and writes version 2")
 # The parity rows pin that import_from() keeps the hold setting of an accepted current-format file in memory;
 # this check pins it for a migrated first-format file and for the hold_end value import_from() writes out.
 t.check(importer.hold_end and importer.hold_end==reader.hold_end and imported.get_value("keyboard","hold_end",false)==true,"KEYS keyboard_import_matches_initialize migration, old file: import_from() keeps the hold setting initialize() reads and writes it: import_hold="+str(importer.hold_end)+" initialize_hold="+str(reader.hold_end))
 var swapped=old.duplicate(true);swapped.heavy=[KEY_X];swapped.kick=[KEY_V];swapped.strike=[KEY_Z]
 var pair=Settings.new();pair.path=write.call("pair.cfg",{"bindings":swapped});pair.initialize(true)
 t.check(pair.bindings.get("page_2")==[KEY_X] and pair.bindings.get("page_3")==[KEY_V],"KEYS keyboard_import_matches_initialize migration, old file: the first-format heavy/kick pair is swapped back before the rename")
 var taken=old.duplicate(true);taken.strike=[KEY_Z];taken.map=[KEY_W|KEY_MASK_CTRL]
 var clash=Settings.new();clash.path=write.call("clash.cfg",{"bindings":taken});clash.initialize(true)
 t.check(clash.bindings.get("leaf_wall_toward")==[0] and clash.bindings.map==[KEY_W|KEY_MASK_CTRL] and clash.bindings.get("leaf_deep_breath")==[KEY_Q|KEY_MASK_CTRL],"KEYS keyboard_import_matches_initialize migration, default clash: a new leaf whose default the player already uses is unbound and the player's key stays")
 var current=fresh.bindings.duplicate(true)
 current["leaf_strike_1"]=[0];current["page_1"]=[KEY_G]
 var pinned=Settings.new();pinned.path=write.call("legal.cfg",{"bindings":current,"version":2,"pinned_category":"self"});pinned.initialize(true)
 t.check(pinned.bindings.get("leaf_strike_1")==[0] and pinned.bindings.get("page_1")==[KEY_G] and pinned.get("pinned_category")=="self","KEYS keyboard_import_matches_initialize migration, version 2: an unbound leaf and the pinned category read back")
 var odd=Settings.new();odd.path=write.call("odd.cfg",{"bindings":current,"version":2,"pinned_category":"bogus"});odd.initialize(true)
 t.check(odd.get("pinned_category")=="" and odd.bindings.get("page_1")==[KEY_G],"KEYS keyboard_import_matches_initialize migration, version 2: an unknown pinned category reads as empty and keeps the table")
 for bad in [{"page_1":[0]},{"card_3":[KEY_ESCAPE]},{"strike":[KEY_Z]}]:
  var broken=current.duplicate(true)
  for id in bad: broken[id]=bad[id]
  var dropped=Settings.new();dropped.path=write.call("bad.cfg",{"bindings":broken,"version":2,"pinned_category":"self","hold_end":true});dropped.initialize(true)
  t.check(dropped.bindings==fresh.bindings and dropped.get("pinned_category")=="" and not dropped.hold_end,"KEYS keyboard_import_matches_initialize migration, illegal entry "+str(bad)+": the whole table is dropped and pinned_category stays empty")
 # Retired entries: a version-2 file that still names the four release region keys loses exactly those
 # four; the player's page keys, leaf keys, unbound leaves, hold setting and a valid pin stay, a pin on
 # the removed release page reads as empty, and the freed key codes can be bound again. The next save
 # writes the file without them. Nearest counterexample: an unknown entry with a similar name still
 # refuses the whole file and its bytes stay.
 var retired=["leaf_release_region_head","leaf_release_region_upper","leaf_release_region_intimate","leaf_release_region_lower"]
 var carried=current.duplicate(true)
 for index in range(retired.size()): carried[retired[index]]=[[KEY_F5,KEY_F6,KEY_F7,0][index]]
 for pin in ["cast","release"]:
  var kept_file=write.call("retired-%s.cfg" % pin,{"bindings":carried,"version":2,"pinned_category":pin,"hold_end":true})
  var moved=Settings.new();moved.path=root.path_join("retired-%s-imported.cfg" % pin);moved.import_from(kept_file)
  var owner=Settings.new();owner.path=kept_file;owner.initialize(true)
  var same=owner.bindings==current and moved.bindings==current and owner.hold_end and owner.get("pinned_category")==("cast" if pin=="cast" else "") and moved.get("pinned_category")==owner.get("pinned_category")
  var bound=owner.assign("page_2",0,KEY_F5)
  var rewritten=ConfigFile.new();rewritten.load(kept_file)
  var saved: Dictionary=rewritten.get_value("keyboard","bindings",{})
  var next=Settings.new();next.path=kept_file;next.initialize(true)
  t.check(same and bound and saved.get("page_2")==[KEY_F5] and retired.all(func(id):return not saved.has(id)) and next.bindings==owner.bindings and next.hold_end,"KEYS keyboard_import_matches_initialize retired keys, pinned "+pin+": only the four are dropped by both readers, a freed key binds again and the save keeps the rest: "+str([same,bound,saved.get("page_2"),next.bindings==owner.bindings]))
 var lookalike=current.duplicate(true);lookalike["leaf_release_region_heads"]=[0]
 # First-format files with the old names migrate too.
 var early=old.duplicate(true);early[retired[0]]=[KEY_F5]
 var aged=Settings.new();aged.path=write.call("retired-old.cfg",{"bindings":early});aged.initialize(true)
 t.check(aged.bindings==reader.bindings,"KEYS keyboard_import_matches_initialize retired keys, first format: the migration still runs and the retired entry is dropped")
 # Leaf declaration: the leaf_* entries of ACTIONS and the keys of LEAVES are one set, so is_leaf() and the
 # key table never disagree about which entries may be unbound.
 var action_leaves=Settings.ACTIONS.keys().filter(func(id):return String(id).begins_with("leaf_"))
 action_leaves.sort()
 var leaf_keys=Settings.LEAVES.keys()
 leaf_keys.sort()
 t.check(not leaf_keys.is_empty() and action_leaves==leaf_keys,"KEYS keyboard_import_matches_initialize leaves: the leaf_* entries of ACTIONS are exactly the keys of LEAVES: actions_only="+str(action_leaves.filter(func(id):return id not in leaf_keys))+" leaves_only="+str(leaf_keys.filter(func(id):return id not in action_leaves)))
 # A file the reader refuses leaves the owner on its defaults and is never written back: its bytes stay.
 var refused=func(label: String, values: Dictionary) -> void:
  values["pinned_category"]="self";values["hold_end"]=true
  var file=write.call("refused.cfg",values)
  var bytes=FileAccess.get_file_as_bytes(file)
  var owner=Settings.new();owner.path=file;owner.initialize(true)
  var same=FileAccess.get_file_as_bytes(file)==bytes
  t.check(owner.bindings==fresh.bindings and owner.get("pinned_category")=="" and not owner.hold_end and same,"KEYS keyboard_import_matches_initialize migration, refused file ["+label+"]: the whole table is dropped, defaults stay and the file is not rewritten: defaults="+str(owner.bindings==fresh.bindings)+" bytes_kept="+str(same))
 for version in ["2",2.5,3,0]: refused.call("version "+var_to_str(version),{"bindings":current,"version":version})
 refused.call("an unknown entry named like a retired one",{"bindings":lookalike,"version":2})
 var paged=old.duplicate(true);paged["page_1"]=[KEY_G]
 refused.call("first format already holding page_1",{"bindings":paged})
 var typed_key=current.duplicate(true);typed_key.card_4=["4"]
 refused.call("non-integer key",{"bindings":typed_key,"version":2})
 var twice=current.duplicate(true);twice.card_2=twice.card_1.duplicate()
 refused.call("a key used twice",{"bindings":twice,"version":2})
 var slots=current.duplicate(true);slots.confirm=[KEY_ENTER]
 refused.call("wrong slot count",{"bindings":slots,"version":2})
 var negative_leaf=current.duplicate(true);negative_leaf.leaf_strike_0=[-1]
 refused.call("negative leaf key",{"bindings":negative_leaf,"version":2})
 var occupied=current.duplicate(true);occupied.erase("log");occupied.draw=[KEY_L]
 refused.call("missing non-leaf entry whose default the file uses",{"bindings":occupied,"version":2})
 var free=current.duplicate(true);free.erase("log")
 var filled=Settings.new();filled.path=write.call("free.cfg",{"bindings":free,"version":2,"pinned_category":"self"});filled.initialize(true)
 t.check(filled.bindings.get("log")==[KEY_L] and filled.bindings.get("page_1")==[KEY_G] and filled.get("pinned_category")=="self","KEYS keyboard_import_matches_initialize migration, missing non-leaf entry with a free default: it takes the default and the table is kept")
 for half in [{"heavy":[KEY_X],"kick":[KEY_G]},{"heavy":[KEY_G],"kick":[KEY_V]}]:
  var one=old.duplicate(true);one.strike=[KEY_Z]
  for id in half: one[id]=half[id]
  var kept=Settings.new();kept.path=write.call("half.cfg",{"bindings":one});kept.initialize(true)
  t.check(kept.bindings.get("page_3")==half.heavy and kept.bindings.get("page_2")==half.kick,"KEYS keyboard_import_matches_initialize migration, old file "+str(half)+": heavy/kick are swapped back only when both hold the old pair: page_2="+str(kept.bindings.get("page_2"))+" page_3="+str(kept.bindings.get("page_3")))
 # Write-back: a first-format file is written as version 2 once; reading the written file again leaves it.
 var once=write.call("once.cfg",{"bindings":old})
 var migrated=Settings.new();migrated.path=once;migrated.initialize(true)
 var marked=ConfigFile.new();marked.load(once);marked.set_value("unrelated","key",2);marked.save(once)
 var before_bytes=FileAccess.get_file_as_bytes(once)
 var again=Settings.new();again.path=once;again.initialize(true)
 t.check(marked.get_value("keyboard","version",0)==2 and FileAccess.get_file_as_bytes(once)==before_bytes and again.bindings==migrated.bindings,"KEYS keyboard_import_matches_initialize write-back: a migrated file is written as version 2 once and a second initialize() leaves its bytes alone")
 # A refused import leaves the import target untouched.
 var target=write.call("target.cfg",{"bindings":current,"version":2})
 var target_bytes=FileAccess.get_file_as_bytes(target)
 for bad_source in [write.call("bad-source.cfg",{"bindings":twice,"version":2}),root.path_join("no-such-source.cfg")]:
  var failed=Settings.new();failed.path=target
  var answer=failed.import_from(bad_source)
  t.check(not answer and FileAccess.get_file_as_bytes(target)==target_bytes,"KEYS keyboard_import_matches_initialize write-back: a refused import_from() returns false and leaves the target file's bytes: source="+bad_source.get_file()+" answer="+str(answer))
 reader.defaults();reader.save()
 var restarted=Settings.new();restarted.path=source;restarted.initialize(true)
 t.check(restarted.bindings==fresh.bindings and restarted.get("pinned_category")=="" and not restarted.hold_end and fresh.bindings.has("page_1"),"KEYS keyboard_import_matches_initialize migration, rollback: restoring defaults after a migrated read and restarting matches a fresh install")

# Nearest ScrollContainer ancestor of a settings control; null when the control is not scrolled.
static func scroll_box(node: Node) -> ScrollContainer:
 var box=node
 while box!=null and not box is ScrollContainer: box=box.get_parent()
 return box

# A settings control counts as shown when its whole rect lies inside its nearest scroll container and
# the window; the keys page and the display page both judge their captures through this one check.
static func on_screen(t, node: Node) -> bool:
 if node==null: return false
 var box=scroll_box(node)
 return box!=null and box.get_global_rect().encloses(node.get_global_rect()) and t.root.get_visible_rect().encloses(node.get_global_rect())

static func run(t) -> void:
 keyboard_import_matches_initialize(t)
 await menu_keys(t)
 await tree_focus_keys(t)
 await tree_motion_keys(t)
 await reward_navigation(t)
 await keyboard_body_card_menu(t)
 await fireball_hero_keys(t)
 await keyboard_attack_target(t)
 await keyboard_attack_guard(t)
 var ui=t.ui;var input=ui.keyboard_input
 input.settings.defaults();input.held_keys.clear();input.clear()
 ui.restart(42);await t.frames()
 # A card outside the body menu: number keys on body cards open the menu (keyboard_body_card_menu).
 var index=ui.view.hand.map(func(h):return input.body_card(h.uid)).find(false)
 t.check(index>=0,"KEYS run: fixture hand has a card outside the body menu")
 if index<0: return
 var before=ui.game.export_snapshot();var uid=ui.view.hand[index].uid
 await tap(t,KEY_1+index)
 t.check(ui.selected_card==uid and ui.game.state==before,"KEYS number selects a card without paying or playing")
 var old_face=ui.card_faces.get(uid,false)
 await tap(t,KEY_R)
 t.check(ui.card_faces[uid]!=old_face and ui.game.state==before,"KEYS R uses existing card flip without state changes")
 await tap(t,KEY_ESCAPE)
 t.check(ui.selected_card=="" and input.selection.is_empty() and not ui.show_menu,"KEYS Escape cancels selection before opening a menu")
 for data in [[KEY_A,"draw"],[KEY_D,"discard"],[KEY_C,"deck"],[KEY_P,"powers"]]:
  await tap(t,data[0]);t.check(ui.show_deck and ui.deck_zone==data[1],"KEYS opens correct collection "+data[1])
  await tap(t,data[0]);t.check(not ui.show_deck,"KEYS same collection key closes it")
 await tap(t,KEY_ESCAPE);t.check(ui.show_menu,"KEYS Escape opens menu when no selection")
 await tap(t,KEY_1);await tap(t,KEY_F);await tap(t,KEY_E)
 t.check(ui.game.state==before and input.selection.is_empty(),"KEYS menu blocks background card, attack and end-turn keys")
 await tap(t,KEY_ESCAPE)
 await tap(t,KEY_B);t.check(ui.show_body,"KEYS B opens body details")
 await tap(t,KEY_B);t.check(not ui.show_body,"KEYS B closes body details")
 var log_open=ui.show_log
 await tap(t,KEY_L);t.check(ui.show_log!=log_open,"KEYS L toggles action log")
 await tap(t,KEY_L);t.check(ui.show_log==log_open,"KEYS L restores prior action log visibility")
 await tap(t,KEY_F)
 t.check(input.selection.get("type","")=="fireball" and not input.choices.is_empty() and ui.game.state==before,"KEYS fireball selects formal targets without firing")
 var c=input.choices[input.choice_index]
 await key(t,KEY_SPACE)
 var after=ui.game.export_snapshot()
 t.check(after.energy==before.energy-c.cost and after.mana<before.mana,"KEYS confirm submits one real fireball and pays actual costs")
 await key(t,KEY_SPACE,true,false,true);await key(t,KEY_SPACE,false)
 t.check(ui.game.state==after,"KEYS held confirmation never repeats an action")
 # Z on the map arms nothing, so the next battle opens folded and idle; Z in battle arms the elbow.
 var auto_travel=ui.map_auto_travel
 input.settings.defaults();input.held_keys.clear();input.clear();ui.show_menu=false;ui.show_route=false
 ui.restart(42);await t.frames()
 var g=ui.game;g._finish_battle()
 for i in range(30):
  var steps=g.command_facts()
  var automatic=steps.filter(func(c):return c.get("automated",false))
  var wanted=automatic if not automatic.is_empty() else steps.filter(func(c):return (c.payload.kind=="reward" and c.payload.type=="skip") or c.payload.kind=="finish_prepare")
  if wanted.is_empty(): break
  if not g.dispatch(g.command(wanted[0].payload,g.state.version),g.state.version).ok: break
 ui.render();await t.frames()
 t.check(ui.view.phase=="map","KEYS shortcut fixture reaches the real map through legal reward commands: "+String(ui.view.phase))
 if ui.view.phase!="map":
  ui.restart(42);await t.frames();return
 await tap(t,KEY_Z)
 var on_map=ui.action_menu_open
 var room=ui.view.route.filter(func(r):return r.status=="available")[0].id
 var route_graph=ui.find_child("TowerRoute",true,false)
 ui.find_child("TowerMapScroll",true,false).ensure_control_visible(route_graph.buttons[room]);await t.frames()
 ui.map_auto_travel=false
 await preload("res://tests/target_sidebar_ui_cases.gd").press(t,route_graph.buttons[room])
 var guard=0
 while ui.view.phase=="travel" and guard<12:
  guard+=1;await t.click("travel_step")
 ui.map_auto_travel=auto_travel
 t.check(String(ui.view.phase)=="battle" and not on_map and not ui.action_menu_open and ui.find_child("ActionCategory_attack",true,false)==null,"KEYS Z on the map leaves the next battle's action tree folded: map="+str(on_map)+" battle="+str(ui.action_menu_open)+" phase="+String(ui.view.phase))
 await tap(t,KEY_Z)
 t.check(not ui.action_menu_open and input.selection.get("type","")=="strike","KEYS Z in battle arms the elbow")
 ui.restart(42);await t.frames()
 await tap(t,KEY_Z);await tap(t,KEY_R)
 t.check(ui.attack_forms.get("strike",0)==0 and input.selection.get("type","")=="strike" and ui.view.energy==3,"KEYS R leaves a parked attack and its form alone")
 await tap(t,KEY_ESCAPE)
 ui.game._discard_end()
 var card=preload("res://tests/curse_cases.gd").give(ui.game,"mana_invocation")
 ui.render();await t.frames();before=ui.game.export_snapshot()
 await tap(t,KEY_1)
 t.check(ui.game.state==before and not input.choices.is_empty(),"KEYS self-target card is selected without immediate use")
 await tap(t,KEY_ENTER)
 t.check(ui.view.energy==before.energy-1 and not ui.view.hand.any(func(item):return item.uid==card.uid),"KEYS Enter uses a self-target card through the original action")
 ui.restart(42);await t.frames();await tap(t,KEY_F)
 var stale=input.selection.version
 ui.game.state.version+=1;ui.render();await t.frames();before=ui.game.export_snapshot()
 await tap(t,KEY_ENTER)
 t.check(ui.view.version>stale and ui.game.state==before and input.selection.is_empty(),"KEYS a changed snapshot invalidates pending keyboard targets")
 ui.restart(42);await t.frames();ui.game._discard_end()
 var first=ui.game.add_fixture("wrist",300,1000);var second=ui.game.add_fixture("ankle",300,1000)
 card=preload("res://tests/curse_cases.gd").give(ui.game,"strain")
 ui.render();await t.frames()
 before=ui.game.export_snapshot()
 # A restraint card opens the restraint picker; after Tab moves the keyboard focus, a mouse click
 # on a frame submits that frame's row (keyboard focus does not override it).
 await tap(t,KEY_1)
 var picker=ui.find_child("RestraintPicker",true,false)
 t.check(picker!=null and picker.focus_order().size()==2 and ui.game.state==before,"KEYS restraint card opens the picker with one frame per restraint")
 await tap(t,KEY_TAB)
 c=preload("res://ui/target_queries.gd").find(ui.view,"card",{"uid":card.uid,"target":second.id,"free":false})
 if picker!=null: await t.click_control(picker.find_child("RestraintFrame_"+second.id,true,false))
 t.check(ui.view.energy==before.energy-c.cost and ui.game._equipment(first.id).durability==300 and ui.game._equipment(second.id).durability<300,"KEYS mouse-selected restraint frame takes precedence over keyboard focus")
 ui.restart(42);await t.frames();input.settings.hold_end=true
 before=ui.game.export_snapshot()
 # The hold accumulates process delta; the frames awaited around each key event would add a
 # wall-clock amount, so the input node is paused and the test advances its clock explicitly.
 input.set_process(false)
 await key(t,KEY_E);await key(t,KEY_E,false)
 t.check(ui.game.state==before,"KEYS short press cannot end turn in hold mode")
 await key(t,KEY_E)
 input._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
 input._process(0.55);await t.frames();await key(t,KEY_E,false)
 t.check(ui.game.state==before,"KEYS focus loss cancels pending end-turn hold")
 await key(t,KEY_E)
 t.check(not input.end_hold.is_empty(),"KEYS held end-turn arms the current candidate")
 input._process(0.25);await t.frames()
 t.check(ui.game.state==before and not input.end_hold.is_empty(),"KEYS end-turn hold below 0.5 s does not submit yet")
 input._process(0.25);await t.frames();await key(t,KEY_E,false)
 t.check(ui.view.round>before.round,"KEYS completed hold submits the real end-turn candidate")
 input.set_process(true)
 input.settings.hold_end=false
 ui.restart(42);await t.frames();before=ui.game.export_snapshot();await tap(t,KEY_E)
 t.check(ui.view.round>before.round,"KEYS default end key submits on a single press")
 await t.open_menu();await Click.press(t,"OpenOptions");await Click.press(t,"SettingsTab_keys")
 t.check(ui.find_child("KeyBinding_card_1_0",true,false)!=null and ui.find_child("HoldEndTurn",true,false)!=null,"KEYS settings has an independent keys tab and hold preference")
 t.check(ui.find_child("ClearKeyBinding_leaf_strike_1",true,false)!=null and ui.find_child("ClearKeyBinding_page_1",true,false)==null and ui.find_child("ClearKeyBinding_card_1",true,false)==null,"KEYS only leaf entries offer a clear button")
 var clear_button=ui.find_child("ClearKeyBinding_leaf_strike_1",true,false)
 scroll_box(clear_button).ensure_control_visible(clear_button);await t.frames()
 t.check(on_screen(t,ui.find_child("ClearKeyBinding_leaf_strike_1",true,false)),"KEYS the leaf clear button is on screen before the clear capture")
 await t.capture("ui-key-bindings-clear.png")
 await Click.press(t,"ClearKeyBinding_leaf_strike_1")
 t.check(input.settings.bindings.get("leaf_strike_1")==[0] and not input.settings.call("clear","page_1") and input.settings.bindings.get("page_1")==[KEY_Z],"KEYS clear unbinds a leaf entry and refuses a page key")
 input.settings.set("pinned_category","self")
 ui.find_child("HoldEndTurn",true,false).grab_focus();await tap(t,KEY_SPACE)
 t.check(input.settings.hold_end,"KEYS focused settings checkbox uses native keyboard activation")
 await tap(t,KEY_SPACE)
 before=ui.game.export_snapshot()
 await Click.press(t,"KeyBinding_card_1_0");await tap(t,KEY_E)
 t.check(input.settings.bindings.card_1[0]==KEY_1 and input.capture_id=="card_1" and input.binding_message.contains("结束回合"),"KEYS conflicting binding is rejected with the conflicting action name")
 await tap(t,KEY_G)
 t.check(input.settings.bindings.card_1[0]==KEY_G and input.capture_id=="" and ui.game.state==before,"KEYS rebinding changes preferences only")
 t.check(ui.card_buttons[ui.view.hand[0].uid].get_node("KeyboardHint").text=="G","KEYS visible hints follow the rebound key")
 await Click.press(t,"KeyBinding_card_1_0");await tap(t,KEY_ESCAPE)
 t.check(ui.show_options and input.capture_id=="" and input.settings.bindings.card_1[0]==KEY_G,"KEYS Escape cancels capture without closing settings or changing binding")
 var path="res://build/keyboard-settings-%d.cfg" % OS.get_process_id()
 var saved=Settings.new();saved.path=path;saved.bindings=input.settings.bindings.duplicate(true);saved.hold_end=true;saved.save()
 var loaded=Settings.new();loaded.path=path;loaded.initialize(true)
 t.check(loaded.bindings.card_1[0]==KEY_G and loaded.hold_end,"KEYS independent settings persist across a fresh instance")
 DirAccess.remove_absolute(path)
 t.check(on_screen(t,ui.find_child("KeyBinding_page_1_0",true,false)),"KEYS the page key rows are on screen before the key-bindings capture")
 await t.capture("ui-key-bindings.png")
 var leaves=ui.find_child("KeyBinding_leaf_witch_hand_1_0",true,false)
 scroll_box(leaves).ensure_control_visible(leaves);await t.frames()
 t.check(on_screen(t,ui.find_child("KeyBinding_leaf_witch_hand_1_0",true,false)) and on_screen(t,ui.find_child("ClearKeyBinding_leaf_witch_hand_1",true,false)),"KEYS the leaf rows are on screen before the leaves capture")
 await t.capture("ui-key-bindings-leaves.png")
 await tap(t,KEY_ESCAPE);await tap(t,KEY_1)
 t.check(input.selection.is_empty(),"KEYS previous key no longer selects a card after rebinding")
 await tap(t,KEY_G)
 t.check(ui.selected_card==ui.view.hand[0].uid and ui.game.state==before,"KEYS rebound key selects the real hand card")
 await tap(t,KEY_ESCAPE);await t.open_menu();await Click.press(t,"OpenOptions")
 # Reset control is below the scroll list but outside its clipping region.
 await Click.press(t,"ResetKeyBindings")
 t.check(input.settings.bindings.card_1[0]==KEY_1 and input.settings.bindings.get("leaf_strike_1")==[KEY_Z|KEY_MASK_CTRL] and input.settings.get("pinned_category")=="" and not input.settings.hold_end and ui.game.state==before,"KEYS restore defaults preserves the game, rebinds cleared leaves and clears the pinned category")
 await tap(t,KEY_ESCAPE);await tap(t,KEY_C)
 var search=ui.find_child("DeckSearch",true,false);search.grab_focus();before=ui.game.export_snapshot()
 await tap(t,KEY_E);await tap(t,KEY_F);await tap(t,KEY_1)
 t.check(ui.show_deck and ui.game.state==before and input.selection.is_empty(),"KEYS focused text entry never invokes game shortcuts")
 await tap(t,KEY_ESCAPE)
 ui.restart(42,true,"shop");await t.frames()
 var offer=Queries.select(ui.view,"service",{"op":"take","payment":"self"}).filter(func(item):return item.valid)[0]
 ui.command_router.emit(String(offer.payload.get("kind","")),offer);await t.frames();before=ui.game.export_snapshot()
 t.check(ui.find_child("ShopPaymentPerformance",true,false)!=null,"KEYS shop purchase opens a real payment modal")
 await tap(t,KEY_M);await tap(t,KEY_I);await tap(t,KEY_ESCAPE)
 t.check(not ui.show_route and not ui.show_items and not ui.show_menu and ui.game.state==before,"KEYS payment modal blocks background navigation and Escape")
 await tap(t,KEY_TAB);await tap(t,KEY_ENTER)
 t.check(ui.find_child("ShopPaymentPerformance",true,false)==null and ui.game.state==before,"KEYS payment modal confirms its own button without a second purchase")
 ui.shop_performance_seen="";ui.render(ui.view);await t.frames()
 t.check(ui.modal_region()!=null,"KEYS mobile back fixture uses the same visible modal boundary")
 ui._notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST);await t.frames()
 t.check(ui.modal_region()==null and not ui.show_menu and ui.game.state==before,"KEYS mobile back closes the payment modal via its original button without opening a background menu or paying again")
 ui.options_tab="display";input.settings.defaults();input.held_keys.clear();input.clear()

# An attack armed by its key and finished with the pointer (real keys and clicks): one submit at the
# row's own cost (the fireball's first-shot mana included), aimed at the clicked enemy only. The
# elbow goes to the second enemy, which is not the one the page has selected.
static func keyboard_attack_target(t) -> void:
 var ui=t.ui;var input=ui.keyboard_input
 for case in [[KEY_Z,"strike",1],[KEY_F,"fireball",0]]:
  input.settings.defaults();input.held_keys.clear();input.clear()
  ui.restart(42);await t.frames()
  var before=ui.game.export_snapshot()
  var enemy=String(ui.view.enemies[case[2]].id)
  await tap(t,case[0])
  var row=Queries.find(ui.view,"attack",{"type":case[1],"form":0,"enemy":enemy})
  var armed=input.selection.get("type","")==case[1] and (ui.selected_enemy!=enemy)==(case[2]==1) and ui.game.export_snapshot()==before
  await t.click_control(ui.actor_targets[enemy])
  var after=ui.game.export_snapshot()
  var hit=range(before.enemies.size()).filter(func(i):return after.enemies[i].hp!=before.enemies[i].hp).map(func(i):return String(before.enemies[i].id))
  var paid=after.version==before.version+1 and after.energy==before.energy-row.cost and is_equal_approx(float(after.mana),float(before.mana)-float(row.get("mana_payment",{}).get("mana",0)))
  # A cast may fail, so only the elbow must hurt its target; no attack hurts another enemy.
  t.check(armed and paid and input.selection.is_empty() and (hit==[enemy] or (case[1]=="fireball" and hit.is_empty())),"KEYS keyboard_attack_target: "+case[1]+" armed by its key hits only the clicked enemy, once, at the row's cost: "+str([armed,paid,hit,enemy]))
 input.settings.defaults();input.held_keys.clear();input.clear()
 ui.restart(42);await t.frames()

# What a key may arm is judged on the projected rows of this view, never on a leaf found by name
# (real keys, nothing paid anywhere): with the tree folded, so no elbow leaf exists, Z arms it;
# without energy the row's reason and outside battle, without a row, the fireball's reason hang on
# the orb. Nearest counterexamples: with the map over the battle Z arms nothing although the rows
# exist, and a choice left from an older view is dropped by Enter instead of being submitted against
# the new rows. Lying down (no arm rows) is posture_visibility's.
static func keyboard_attack_guard(t) -> void:
 var ui=t.ui;var input=ui.keyboard_input
 input.settings.defaults();input.held_keys.clear();input.clear()
 ui.restart(42);await t.frames()
 var before=ui.game.export_snapshot()
 await tap(t,KEY_Z)
 t.check(input.selection.get("type","")=="strike" and not input.choices.is_empty() and ui.find_child("BasicAttack_strike*",true,false)==null and ui.game.export_snapshot()==before,"KEYS keyboard_attack_guard: Z arms the elbow from its rows with no elbow leaf on the page")
 await tap(t,KEY_ESCAPE)
 ui.selected_enemy=String(ui.view.enemies[1].id);ui.game.state.energy=0;ui.render();await t.frames()
 before=ui.game.export_snapshot()
 await tap(t,KEY_Z)
 var row=Queries.find(ui.view,"attack",{"type":"strike","form":0,"enemy":ui.selected_enemy})
 var shown=t.visible_text(ui.term_popup) if is_instance_valid(ui.term_popup) else ""
 t.check(input.selection.get("type","")=="strike" and input.choices.is_empty() and not row.valid and row.reason!="" and ui.term_anchor!=null and String(ui.term_anchor.name)=="ActionMenuButton" and shown.contains(row.reason) and ui.game.export_snapshot()==before,"KEYS keyboard_attack_guard: without energy the armed elbow shows its row's reason on the tile registered for the selected enemy: "+str([row.reason,shown]))
 ui.restart(42);ui.game.state.phase="prepare";ui.game.state.equipment.clear();ui.render();await t.frames()
 before=ui.game.export_snapshot()
 await tap(t,KEY_F)
 var entry=ui.find_child("ActionMenuButton",true,false)
 shown=t.visible_text(ui.term_popup) if is_instance_valid(ui.term_popup) else ""
 t.check(Queries.select(ui.view,"attack",{"type":"fireball"}).is_empty() and input.selection.get("type","")=="fireball" and entry!=null and ui.term_anchor==entry and shown.contains("请在可行动阶段使用。") and ui.game.export_snapshot()==before,"KEYS keyboard_attack_guard: outside battle a fireball without a row shows its reason on the action entry: "+str([input.selection,shown]))
 await tap(t,KEY_ESCAPE)
 var cancelled=input.selection.is_empty()
 ui.restart(42);await t.frames()
 before=ui.game.export_snapshot()
 await tap(t,KEY_M);await tap(t,KEY_Z)
 t.check(cancelled and ui.show_route and not Queries.select(ui.view,"attack",{"type":"strike"}).is_empty() and input.selection.is_empty() and not ui.action_menu_open and ui.game.export_snapshot()==before,"KEYS keyboard_attack_guard: with the map over the battle Z arms nothing although the rows exist")
 ui.restart(42);await t.frames()
 await tap(t,KEY_Z)
 # The frame poll that drops stale choices is paused, so only the key's own path can drop this one.
 input.set_process(false)
 var armed=input.selection.duplicate()
 ui.game.state.version+=1;ui.render();await t.frames()
 var kept=input.selection==armed and not armed.is_empty() and armed.version!=ui.view.version
 before=ui.game.export_snapshot()
 await tap(t,KEY_ENTER)
 t.check(kept and input.selection.is_empty() and input.choices.is_empty() and ui.game.export_snapshot()==before,"KEYS keyboard_attack_guard: a choice from an older view is dropped, not aimed at the new rows: "+str([kept,input.selection]))
 input.set_process(true)
 input.settings.defaults();input.held_keys.clear();input.clear()
 ui.restart(42);await t.frames()

# Keyboard (real keys): armed with F, Tab walks the enemies and then the hero, with no separate
# restraint targets; on the hero the target panel names the self target with its usable piece
# count; Space there enters the restraint picker with no command.
static func fireball_hero_keys(t) -> void:
 var ui=t.ui;var input=ui.keyboard_input
 input.settings.defaults();input.held_keys.clear();input.clear()
 await preload("res://tests/body_layout_ui_cases.gd").fireball_fixture(t,["wrist","ankle"])
 var before=ui.game.export_snapshot()
 await tap(t,KEY_F)
 var enemies=ui.view.enemies.filter(func(e):return bool(Queries.find(ui.view,"attack",{"type":"fireball","form":0,"enemy":String(e.id)}).get("valid",false))).map(func(e):return String(e.id))
 var walked=[]
 for i in range(enemies.size()+1):
  var payload: Dictionary=input.choices[input.choice_index].get("payload",{}) if not input.choices.is_empty() else {}
  walked.append(String(payload.get("enemy",payload.get("target",""))))
  if i<enemies.size(): await tap(t,KEY_TAB)
 var panel=ui.find_child("KeyboardConfirm",true,false)
 var text=String(panel.text) if panel!=null else ""
 var count=Queries.release_offers(ui.view,{"action_type":"fireball","form":0,"version":ui.view.version},ui.view.version).filter(func(c):return c.valid).size()
 var total=input.choices.size()
 await tap(t,KEY_SPACE)
 var shown=walked.slice(0,enemies.size());shown.sort();enemies.sort()
 t.check(not enemies.is_empty() and walked.back()=="hero" and shown==enemies and total==enemies.size()+1 and text.contains("自身") and text.contains("%d件" % count) and count==2 and ui._body_overlay_mode()=="restraint" and ui.game.export_snapshot()==before,"KEYS fireball_hero_keys: Tab walks the enemies then the hero, the panel names the self target with its usable count, Space enters the picker with no command: "+str([walked,enemies,text,count,ui._body_overlay_mode()]))
 await tap(t,KEY_ESCAPE);await tap(t,KEY_ESCAPE)
 input.settings.defaults();input.held_keys.clear();input.clear()
 ui.restart(42);await t.frames()

# Keyboard in the body menu: the number key opens card mode without a command; Tab moves the
# focus to a candidate's part (focus outline, its details) without submitting; Space submits
# the focused row once.
static func keyboard_body_card_menu(t) -> void:
 var ui=t.ui;var input=ui.keyboard_input
 input.settings.defaults();input.held_keys.clear();input.clear()
 # wrist and ankle usable, eyes refused by the rule layer (a gray frame).
 var card=await preload("res://tests/body_layout_ui_cases.gd").menu_fixture(t,["wrist","ankle","eyes"])
 var before=ui.game.export_snapshot()
 await tap(t,KEY_1+ui.view.hand.find(ui.view.hand.filter(func(h):return h.uid==card.uid)[0]))
 var picker=ui.find_child("RestraintPicker",true,false)
 t.check(picker!=null and ui._body_overlay_mode()=="restraint" and ui.selected_card==card.uid and ui.game.export_snapshot()==before,"KEYS MENU keyboard_body_card_menu: number key opens the restraint picker without a command: mode="+ui._body_overlay_mode())
 if picker==null: return
 # Focus order: every frame, gray ones included (left column top-down, then right); Tab walks it
 # and wraps past the end, Shift Tab steps back; no command.
 var order=picker.focus_order()
 var walk=[]
 for i in order.size()+1:
  await tap(t,KEY_TAB)
  walk.append(picker.focus_id)
 await tap(t,KEY_TAB,true)
 walk.append(picker.focus_id)
 var want=[]
 for i in order.size()+1: want.append(order[i%order.size()] if not order.is_empty() else "")
 want.append(order[order.size()-1] if not order.is_empty() else "")
 t.check(order.size()==picker.find_children("RestraintFrame_*","",true,false).size() and order.any(func(id):return picker.frame_kind(id)!="open") and walk==want and ui.game.export_snapshot()==before,"KEYS MENU keyboard_body_card_menu: Tab walks every frame (gray included) and wraps, Shift Tab steps back, with no command: walk="+str(walk)+" want="+str(want))
 # Nearest counterexample: Space on a gray frame only shows its reason.
 var gray=picker.focus_order().filter(func(id):return picker.frame_kind(id)!="open")
 var valid=picker.focus_order().filter(func(id):return picker.frame_kind(id)=="open")
 var gray_shown=false
 if not gray.is_empty():
  while picker.focus_id!=gray[0]: await tap(t,KEY_TAB)
  await key(t,KEY_SPACE);await key(t,KEY_SPACE,false)
  gray_shown=ui.term_anchor==picker.find_child("RestraintFrame_"+gray[0],true,false) and ui.game.export_snapshot()==before
 t.check(not gray.is_empty() and gray_shown,"KEYS MENU keyboard_body_card_menu: Space on a gray frame only shows its reason, with no command")
 while picker.focus_id!=valid[0]: await tap(t,KEY_TAB)
 var frame=picker.find_child("RestraintFrame_"+valid[0],true,false)
 t.check(frame.get_node("RestraintFrameArt/DurabilityStroke").focused and ui.term_anchor==frame and ui.game.export_snapshot()==before,"KEYS MENU keyboard_body_card_menu: Tab focuses a frame with the focus outline and its details, without a command")
 var row=preload("res://ui/target_queries.gd").find(ui.view,"card",{"uid":card.uid,"target":valid[0],"free":false})
 await key(t,KEY_SPACE);await key(t,KEY_SPACE,false)
 t.check(ui.game.state.version==before.version+1 and ui.game.state.energy==before.energy-row.cost and not ui.card_buttons.has(card.uid),"KEYS MENU keyboard_body_card_menu: Space submits the focused frame once")
 input.clear()

static func reward_navigation(t) -> void:
 var ui=t.ui;var input=ui.keyboard_input
 input.settings.defaults();input.held_keys.clear();input.clear()
 ui.restart(42);ui.game._finish_battle();ui.render();await t.frames()
 var before=ui.game.export_snapshot()
 await tap(t,KEY_TAB)
 var root_panel=ui.find_child("BattleRewards",true,false)
 var root_focus=t.root.gui_get_focus_owner()
 t.check(root_focus!=null and root_panel.is_ancestor_of(root_focus) and ui.game.state==before,"KEYS reward list navigation stays inside the visible reward panel without claiming")
 await Click.press(t,"Reward_card")
 await tap(t,KEY_TAB)
 var panel=ui.find_child("BattleRewards",true,false)
 var focus=t.root.gui_get_focus_owner()
 t.check(focus!=null and panel.is_ancestor_of(focus),"KEYS unified reward choices keep Tab focus inside their own panel")
 var type=ui.game.state.reward_options[0]
 var card=ui.find_child("RewardChoice_"+type,true,false)
 await t.move_mouse(card.get_global_rect().get_center())
 var face=ui.card_faces.get("reward_"+type,false)
 await tap(t,KEY_R)
 t.check(ui.card_faces.get("reward_"+type,false)!=face and ui.game.state==before,"KEYS R flips a hovered reward card without claiming it")
 card.grab_focus();await tap(t,KEY_ENTER)
 t.check(ui.game.state.reward_claimed.get("card","")==type and ui.game.state.deck.size()==before.deck.size()+1,"KEYS Enter claims a focused unified reward exactly once")
 before=ui.game.export_snapshot();await tap(t,KEY_ENTER)
 t.check(ui.game.state==before,"KEYS reward redraw does not leave confirmation focused on an already claimed card")
 ui.restart(42);preload("res://tests/boss_relic_cases.gd").boss_reward(ui.game);ui.render();await t.frames()
 await Click.press(t,"Reward_relic")
 panel=ui.find_child("BattleRewards",true,false);await tap(t,KEY_TAB)
 focus=t.root.gui_get_focus_owner()
 t.check(focus!=null and panel.is_ancestor_of(focus),"KEYS Boss relic choices share the reward keyboard focus boundary")
 var relic=ui.view.battle_rewards.filter(func(row):return row.has("choices"))[0].choices[0].id
 ui.find_child("BossRelicChoice_"+relic,true,false).grab_focus();await tap(t,KEY_ENTER)
 t.check(ui.game.state.reward_claimed.get("relic","")==relic and relic in ui.view.relics.map(func(row):return row.id),"KEYS Boss relic confirmation grants the focused original reward")
 ui.restart(42);await t.frames()
