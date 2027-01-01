extends RefCounted
const Palette=preload("res://ui/visual_theme.gd")

static func preview(ui, parent: Node, candidate: Dictionary) -> void:
 var p=candidate.release_preview
 if p.headline=="": return
 var panel=PanelContainer.new();panel.name="ReleasePreview"
 panel.add_theme_stylebox_override("panel",ui._style(Palette.color(&"release.preview_bg"),Palette.color(&"accent.focus").darkened(0.65),8));parent.add_child(panel)
 var box=VBoxContainer.new();box.add_theme_constant_override("separation",5);panel.add_child(box)
 if p.method!="": box.add_child(ui._label(p.method,12,Palette.color(&"accent.focus")))
 var row=HBoxContainer.new();box.add_child(row)
 var main=ui._label(p.headline,20,Palette.color(&"text.body"));main.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(main)
 var change=ui._label(p.change,20,Palette.color(&"accent.focus"));change.autowrap_mode=TextServer.AUTOWRAP_OFF;row.add_child(change)
 if p.note!="": box.add_child(ui._label(p.note,13,Palette.color(&"accent.focus")))
 if not p.modifiers.is_empty(): box.add_child(ui._label(" · ".join(p.modifiers),12,Palette.color(&"state.danger")))
 # Original effect text remains reachable, including secondary effects and chains.
 var detail=ui._label(ui.detail_of(candidate),12,Palette.color(&"text.muted"));detail.visible=false
 var toggle=ui._button("效果详情 ＋",func():detail.visible=not detail.visible,Palette.color(&"text.muted"))
 toggle.name="ReleaseEffectDetails";toggle.custom_minimum_size.y=22;toggle.add_theme_font_size_override("font_size",11)
 parent.add_child(toggle);parent.add_child(detail)
