extends RefCounted
# The one wiring point for a battle control's detail panel. `attach` records the control's
# kind in the metadata `detail_kind` and the entry source in `detail_entry`; the entry is
# read through `entry_fn` only when the panel opens, so a long-lived control never shows a
# stale entry. Showing and hiding go only through the host's `_show_term` / `_hide_term`
# (the first ancestor that defines them). No rule reads, no router, no host field writes.
#
# Kinds (the touch classification in ui/touch_input.gd reads them):
#  info   - shows details; a touch tap shows them pinned.
#  nav    - executes on click; a touch tap executes at once.
#  action - executes on click; a touch tap first shows details and selects, the next tap on
#           the same control executes.
#  target - a pick in a choosing layer (body menu parts): click submits, hover only shows
#           details; a touch tap submits at once, a touch hold only shows details, never armed.

const KINDS=[&"info",&"nav",&"action",&"target"]

static func attach(control: Control, entry_fn: Callable, kind: StringName) -> void:
 assert(kind in KINDS,"detail_hint.attach: unknown kind "+String(kind))
 control.set_meta(&"detail_kind",kind)
 control.set_meta(&"detail_entry",entry_fn)
 control.mouse_entered.connect(func():open(control))
 control.mouse_exited.connect(func():close(control))
 control.focus_entered.connect(func():open(control))
 control.focus_exited.connect(func():close(control))

# Kind recorded by `attach`; an unattached control has none.
static func kind(control: Control) -> StringName:
 if not is_instance_valid(control) or not control.has_meta(&"detail_kind"): return &""
 return control.get_meta(&"detail_kind")

# The entry of an attached control, read now. A control wired elsewhere falls back to its own
# caption and tooltip so a touch hold or tap still has something to show.
static func entry(control: Control) -> Dictionary:
 if control.has_meta(&"detail_entry"):
  var source: Callable=control.get_meta(&"detail_entry")
  if source.is_valid(): return source.call()
 # Both are read off the control, so they may stand translated already.
 var host=_host(control)
 var read=func(property: StringName):return host.localization.standing(control,property) if host!=null else String(control.get(property))
 return {"label":read.call(&"text") if control is Button else "","detail":read.call(&"tooltip_text")}

static func open(control: Control) -> void:
 var host=_host(control)
 if host!=null: host._show_term(control,entry(control))

static func close(control: Control) -> void:
 var host=_host(control)
 if host!=null: host._hide_term()

static func _host(control: Node) -> Node:
 var node=control.get_parent() if is_instance_valid(control) else null
 while node!=null:
  if node.has_method(&"_show_term"): return node
  node=node.get_parent()
 return null
