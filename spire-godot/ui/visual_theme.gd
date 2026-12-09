extends RefCounted

# Presentation colour tokens only; no gameplay state or eligibility lives here.
# Battle-page drawing reads every colour through color(token). Token names are `<use>.<variant>`
# StringNames declared in TOKENS; DEFAULT_PALETTE holds the colour literals of the UI layer
# (checked by tests/architecture_cases.gd::palette_tokens_only).
const TOKENS=[
 &"surface.bg",
 &"surface.panel",
 &"surface.raised",
 &"surface.pressed",
 &"surface.disabled",
 &"surface.hud",
 &"surface.input",
 &"surface.scroll",
 &"line.border",
 &"line.hairline",
 &"line.input",
 &"line.separator",
 &"line.grabber",
 &"text.body",
 &"text.muted",
 &"text.on_accent",
 &"accent.primary",
 &"accent.focus",
 &"accent.selection",
 &"state.danger",
 &"state.target",
 &"filter.dim",
 &"shadow.panel",
 &"shadow.window",
 &"shadow.primary",
 &"resource.mana",
 &"resource.pleasure",
 &"feedback.calm",
 &"feedback.charge",
 &"action_icon.dimmed",
 &"action_icon.draw",
 &"action_icon.ink",
 &"action_menu.panel",
 &"arena.draw",
 &"arena.draw_10",
 &"arena.draw_11",
 &"arena.draw_12",
 &"arena.draw_13",
 &"arena.draw_14",
 &"arena.draw_15",
 &"arena.draw_16",
 &"arena.draw_17",
 &"arena.draw_18",
 &"arena.draw_2",
 &"arena.draw_3",
 &"arena.draw_4",
 &"arena.draw_5",
 &"arena.draw_6",
 &"arena.draw_7",
 &"arena.draw_8",
 &"arena.draw_9",
 &"arena.draw_six_bind",
 &"arena.draw_six_bind_2",
 &"arena.draw_six_bind_3",
 &"arena.draw_six_bind_4",
 &"arena.draw_six_bind_5",
 &"arena.draw_trader",
 &"arena.draw_trader_2",
 &"arena.draw_trader_3",
 &"arena.draw_trader_4",
 &"arena.draw_trader_5",
 &"arena.draw_versatile",
 &"arena.draw_versatile_2",
 &"arena.draw_versatile_3",
 &"arena.draw_versatile_4",
 &"arena.draw_versatile_5",
 &"arena.refresh_enemy_art",
 &"battle.actor_drop_area",
 &"battle.actor_drop_area_2",
 &"battle.attack_tile_labels",
 &"battle.attack_tile_labels_2",
 &"battle.bar",
 &"battle.build_resource_bar",
 &"battle.button",
 &"battle.capture_intro_screen",
 &"battle.capture_screen",
 &"battle.capture_screen_2",
 &"battle.capture_screen_3",
 &"battle.climax_narration",
 &"battle.drawer_shell",
 &"battle.equipment_tile",
 &"battle.hand_apply_card",
 &"battle.hand_apply_card_2",
 &"battle.inspection_screen",
 &"battle.inspection_screen_2",
 &"battle.inspection_screen_3",
 &"battle.npc_speech_bubble",
 &"battle.npc_speech_bubble_2",
 &"battle.pressure_drawer",
 &"battle.prison_controls",
 &"battle.prison_distance_meter",
 &"battle.refresh_card_face",
 &"battle.relic_row",
 &"battle.resource_meter",
 &"battle.save_drawer",
 &"battle.settings_drawer",
 &"battle.show_drop_targets",
 &"battle.show_drop_targets_2",
 &"battle.speech_bubble",
 &"battle.status_control",
 &"battle.status_control_2",
 &"battle.sync_enemy_select",
 &"battle.sync_enemy_select_2",
 &"battle.sync_enemy_stage",
 &"battle.tool_target_card",
 &"body_overlay.build_regions",
 &"body_overlay.build_regions_2",
 &"body_overlay.configure",
 &"capture_bind.draw",
 &"capture_bind.draw_2",
 &"capture_bind.draw_3",
 &"card.draw",
 &"card.draw_2",
 &"card.draw_3",
 &"card.draw_4",
 &"card.draw_5",
 &"card.draw_6",
 &"card.draw_header",
 &"card.draw_header_2",
 &"card.draw_header_3",
 &"card.draw_header_4",
 &"card.keyword",
 &"card.mana_cost",
 &"card.mana_gain",
 &"card.mana_temporary",
 &"card.rarity_basic",
 &"card.rarity_curse",
 &"card.rarity_rare",
 &"card.rarity_special",
 &"card.rarity_uncommon",
 &"card.set_requirements",
 &"card.set_requirements_2",
 &"card.write_mana",
 &"card.write_mana_2",
 &"card.write_mana_3",
 &"card_drag.draw",
 &"card_drag.draw_2",
 &"card_motion.enqueue",
 &"card_motion.enqueue_2",
 &"card_motion.enqueue_3",
 &"card_motion.enqueue_4",
 &"card_motion.fly_back",
 &"combat_fx.play_damage",
 &"combat_fx.play_damage_2",
 &"combat_fx.play_player",
 &"drag.focus",
 &"drag.focus_2",
 &"drag.focus_3",
 &"drag.highlight",
 &"drag.hint",
 &"enemy_fx.draw",
 &"enemy_fx.draw_2",
 &"enemy_fx.draw_3",
 &"enemy_fx.ready",
 &"enemy_fx.ready_2",
 &"equip_lock.draw",
 &"equip_lock.draw_2",
 &"equip_lock.draw_3",
 &"equip_lock.draw_4",
 &"equip_lock.draw_5",
 &"equip_lock.draw_6",
 &"equip_lock.draw_7",
 &"equip_lock.draw_8",
 &"equip_target.accent",
 &"equip_target.draw",
 &"equip_target.draw_2",
 &"equip_target.draw_3",
 &"feed.append",
 &"feed.append_2",
 &"feed.append_3",
 &"first_turn.draw",
 &"first_turn.draw_2",
 &"first_turn.draw_3",
 &"first_turn.draw_4",
 &"first_turn.ready",
 &"header.divider",
 &"intent.draw",
 &"intent.draw_2",
 &"intent.draw_3",
 &"intent.draw_4",
 &"intent.highlight",
 &"intent.ink",
 &"quick_release.update_tile",
 &"quick_release.update_tile_2",
 &"quick_release.update_tile_3",
 &"relic.ready",
 &"relic.ready_2",
 &"resource_fx.start_next",
 &"resource_fx.start_next_2",
 &"resource_fx.start_next_3",
 &"status_icon.draw",
 &"status_icon.draw_2",
 &"status_icon.draw_3",
 &"status_icon.draw_4",
 &"status_icon.draw_5",
 &"status_icon.draw_6",
 &"status_icon.ink",
 &"status_icon.ready",
 &"status_icon.ready_2",
 &"status_icon.ready_3",
 &"status_icon.ready_4",
 &"status_icon.ready_5",
 &"status_icon.ready_6",
 &"status_icon.ready_7",
 &"status_icon.ready_8",
 &"status_icon.ready_9",
]
const DEFAULT_PALETTE={
 &"surface.bg":Color("17191f"),
 &"surface.panel":Color("22252d"),
 &"surface.raised":Color("333741"),
 &"surface.pressed":Color("3d3b35"),
 &"surface.disabled":Color("191b21"),
 &"surface.hud":Color("101217"),
 &"surface.input":Color("0d1923"),
 &"surface.scroll":Color("0a141e"),
 &"line.border":Color(0.39411764705882352,0.33921568627450982,0.23725490196078433),
 &"line.hairline":Color("383b43"),
 &"line.input":Color("46595f"),
 &"line.separator":Color("48514c"),
 &"line.grabber":Color("536b70"),
 &"text.body":Color("eee8d9"),
 &"text.muted":Color("a5b3bd"),
 &"text.on_accent":Color("101217"),
 &"accent.primary":Color("c9ad79"),
 &"accent.focus":Color("89d6d2"),
 &"accent.selection":Color("33585f"),
 &"state.danger":Color("ed9393"),
 &"state.target":Color("89d6d2"),
 &"filter.dim":Color(0,0,0,0.55),
 &"shadow.panel":Color(0.015,0.022,0.035,0.45),
 &"shadow.window":Color(0,0,0,0.32),
 &"shadow.primary":Color(0.78,0.64,0.38,0.12),
 &"resource.mana":Color("8fd3ee"),
 &"resource.pleasure":Color("ed82b9"),
 &"feedback.calm":Color("f2ede0"),
 &"feedback.charge":Color("e8c47b"),
 &"action_icon.dimmed":Color(0.6,0.6,0.6,0.55),
 &"action_icon.draw":Color(0.55,0.55,0.58),
 &"action_icon.ink":Color("f0d58a"),
 &"action_menu.panel":Color(0.06,0.07,0.09,0.86),
 &"arena.draw":Color(0.015,0.025,0.045,0.4),
 &"arena.draw_10":Color("705044"),
 &"arena.draw_11":Color("78928b"),
 &"arena.draw_12":Color("aaa9a0"),
 &"arena.draw_13":Color("55462e"),
 &"arena.draw_14":Color("19333b"),
 &"arena.draw_15":Color("bc81d5"),
 &"arena.draw_16":Color(0.08,0.03,0.15,0.8),
 &"arena.draw_17":Color("263943"),
 &"arena.draw_18":Color("684d42"),
 &"arena.draw_2":Color(0.42,0.73,0.75,0.23),
 &"arena.draw_3":Color("334b58"),
 &"arena.draw_4":Color("a9bec7"),
 &"arena.draw_5":Color("8bdbd4"),
 &"arena.draw_6":Color("785448"),
 &"arena.draw_7":Color("cdb780"),
 &"arena.draw_8":Color("566f7b"),
 &"arena.draw_9":Color("172d38"),
 &"arena.draw_six_bind":Color("24232b"),
 &"arena.draw_six_bind_2":Color("682d48"),
 &"arena.draw_six_bind_3":Color("d2b66e"),
 &"arena.draw_six_bind_4":Color("c99c89"),
 &"arena.draw_six_bind_5":Color("a46fca"),
 &"arena.draw_trader":Color("624737"),
 &"arena.draw_trader_2":Color("b78c55"),
 &"arena.draw_trader_3":Color("252830"),
 &"arena.draw_trader_4":Color("bd987c"),
 &"arena.draw_trader_5":Color("80ddd1"),
 &"arena.draw_versatile":Color("34373f"),
 &"arena.draw_versatile_2":Color("713c49"),
 &"arena.draw_versatile_3":Color("c2aa72"),
 &"arena.draw_versatile_4":Color("bd987c"),
 &"arena.draw_versatile_5":Color("80ddd1"),
 &"arena.refresh_enemy_art":Color(0.65,0.7,0.76,0.3),
 &"battle.actor_drop_area":Color(0.4,0.8,0.8,0.05),
 &"battle.actor_drop_area_2":Color(0.5,0.85,0.85,0.6),
 &"battle.attack_tile_labels":Color(0.6,0.6,0.6),
 &"battle.attack_tile_labels_2":Color(0.68,0.67,0.7),
 &"battle.bar":Color("101c25"),
 &"battle.build_resource_bar":Color("35464b"),
 &"battle.button":Color("8c99a3"),
 &"battle.capture_intro_screen":Color("111923"),
 &"battle.capture_screen":Color("111923"),
 &"battle.capture_screen_2":Color("10221e"),
 &"battle.capture_screen_3":Color("8fdfba"),
 &"battle.climax_narration":Color("1c1019"),
 &"battle.drawer_shell":Color(0.015,0.025,0.04,0.55),
 &"battle.equipment_tile":Color("192a38"),
 &"battle.hand_apply_card":Color(0.45,0.45,0.45,1),
 &"battle.hand_apply_card_2":Color(0.55,0.55,0.55,1),
 &"battle.inspection_screen":Color("111923"),
 &"battle.inspection_screen_2":Color("8fdfba"),
 &"battle.inspection_screen_3":Color("ff8797"),
 &"battle.npc_speech_bubble":Color("17232ff4"),
 &"battle.npc_speech_bubble_2":Color("8e9aa8"),
 &"battle.pressure_drawer":Color("111d28"),
 &"battle.prison_controls":Color("192a38"),
 &"battle.prison_distance_meter":Color("111820"),
 &"battle.refresh_card_face":Color(0.55,0.55,0.55,1),
 &"battle.relic_row":Color("ffe6ad"),
 &"battle.resource_meter":Color.BLACK,
 &"battle.save_drawer":Color(0.02,0.03,0.04,0.85),
 &"battle.settings_drawer":Color(0.02,0.03,0.04,0.85),
 &"battle.show_drop_targets":Color("101e29"),
 &"battle.show_drop_targets_2":Color(0.48,0.48,0.48,1),
 &"battle.speech_bubble":Color(0.055,0.09,0.135,0.97),
 &"battle.status_control":Color("111d28"),
 &"battle.status_control_2":Color("243b48"),
 &"battle.sync_enemy_select":Color("1b2b39"),
 &"battle.sync_enemy_select_2":Color("2b4553"),
 &"battle.sync_enemy_stage":Color("09121c"),
 &"battle.tool_target_card":Color("192a38"),
 &"body_overlay.build_regions":Color("254b50"),
 &"body_overlay.build_regions_2":Color("293b40"),
 &"body_overlay.configure":Color(0.035,0.055,0.075,0.94),
 &"capture_bind.draw":Color("344656"),
 &"capture_bind.draw_2":Color("d5e5ed"),
 &"capture_bind.draw_3":Color("86d7dc"),
 &"card.draw":Color(0.015,0.023,0.03,0.58),
 &"card.draw_2":Color("3d595a"),
 &"card.draw_3":Color("554657"),
 &"card.draw_4":Color("303943"),
 &"card.draw_5":Color("c2dedb"),
 &"card.draw_6":Color("d9ccd5"),
 &"card.draw_header":Color("3d595a"),
 &"card.draw_header_2":Color("554657"),
 &"card.draw_header_3":Color("354d4e"),
 &"card.draw_header_4":Color("4c3e50"),
 &"card.keyword":Color("ffe5b6"),
 &"card.mana_cost":Color("8dd6ef"),
 &"card.mana_gain":Color("80e0c5"),
 &"card.mana_temporary":Color("c4a0ef"),
 &"card.rarity_basic":Color("bec3c8"),
 &"card.rarity_curse":Color("b091c8"),
 &"card.rarity_rare":Color("d5b86d"),
 &"card.rarity_special":Color("b7d8ce"),
 &"card.rarity_uncommon":Color("77b8ed"),
 &"card.set_requirements":Color("bedad4"),
 &"card.set_requirements_2":Color("dec9da"),
 &"card.write_mana":Color("fff3fa"),
 &"card.write_mana_2":Color("27323e"),
 &"card.write_mana_3":Color("fff1d6"),
 &"card_drag.draw":Color("87ddd8"),
 &"card_drag.draw_2":Color("b1a998"),
 &"card_motion.enqueue":Color("9eeedb"),
 &"card_motion.enqueue_2":Color("c9fff3"),
 &"card_motion.enqueue_3":Color("ffe1a2"),
 &"card_motion.enqueue_4":Color(1.0,0.4,0.15,0.0),
 &"card_motion.fly_back":Color("213c47"),
 &"combat_fx.play_damage":Color("ffdec0"),
 &"combat_fx.play_damage_2":Color("13202d"),
 &"combat_fx.play_player":Color("a6fff2"),
 &"drag.focus":Color(0.48,0.48,0.48,1),
 &"drag.focus_2":Color("254b50"),
 &"drag.focus_3":Color("14202a"),
 &"drag.highlight":Color(0.15,0.55,0.6,0.10),
 &"drag.hint":Color("101e29"),
 &"enemy_fx.draw":Color(0.01,0.02,0.04,0.1),
 &"enemy_fx.draw_2":Color("e9bc77"),
 &"enemy_fx.draw_3":Color("91dfd2"),
 &"enemy_fx.ready":Color(0.05,0.075,0.10,0.93),
 &"enemy_fx.ready_2":Color("bc9663"),
 &"equip_lock.draw":Color("634124"),
 &"equip_lock.draw_2":Color("e7bd78"),
 &"equip_lock.draw_3":Color("bb8344"),
 &"equip_lock.draw_4":Color("664323"),
 &"equip_lock.draw_5":Color("f3d295"),
 &"equip_lock.draw_6":Color("49321f"),
 &"equip_lock.draw_7":Color("40191b"),
 &"equip_lock.draw_8":Color("ff5962"),
 &"equip_target.accent":Color("87d2d0"),
 &"equip_target.draw":Color("0b1720"),
 &"equip_target.draw_2":Color("07131d"),
 &"equip_target.draw_3":Color("ffd75e"),
 &"feed.append":Color(0.035,0.06,0.085,0.78),
 &"feed.append_2":Color("bc9663"),
 &"feed.append_3":Color("558a8f"),
 &"first_turn.draw":Color("83c9c6"),
 &"first_turn.draw_2":Color("ffdc91"),
 &"first_turn.draw_3":Color("fff4d8"),
 &"first_turn.draw_4":Color("203343"),
 &"first_turn.ready":Color(0.078,0.149,0.2,0.75),
 &"header.divider":Color(0.208, 0.259, 0.290, 1),
 &"intent.draw":Color(0.04,0.06,0.1,0.9),
 &"intent.draw_2":Color("d9a5f3"),
 &"intent.draw_3":Color("081321"),
 &"intent.draw_4":Color("effff2"),
 &"intent.highlight":Color("8cdbdc"),
 &"intent.ink":Color("e8c47b"),
 &"quick_release.update_tile":Color(0.55,0.55,0.55,1),
 &"quick_release.update_tile_2":Color("254b50"),
 &"quick_release.update_tile_3":Color("1b2b39"),
 &"relic.ready":Color("fff0bf"),
 &"relic.ready_2":Color("101924"),
 &"resource_fx.start_next":Color("f0b68f"),
 &"resource_fx.start_next_2":Color("101723"),
 &"resource_fx.start_next_3":Color("ffdc83"),
 &"status_icon.draw":Color("111f2a"),
 &"status_icon.draw_2":Color("1c3240"),
 &"status_icon.draw_3":Color("da8c98"),
 &"status_icon.draw_4":Color("df939b"),
 &"status_icon.draw_5":Color("deb78e"),
 &"status_icon.draw_6":Color("8fd8dd"),
 &"status_icon.ink":Color("d8c18f"),
 &"status_icon.ready":Color(0.55,0.55,0.55,0.8),
 &"status_icon.ready_2":Color("e7a2a7"),
 &"status_icon.ready_3":Color("91d6d0"),
 &"status_icon.ready_4":Color("d8c18f"),
 &"status_icon.ready_5":Color("c5a2ed"),
 &"status_icon.ready_6":Color("d5e1ed"),
 &"status_icon.ready_7":Color("ffcf65"),
 &"status_icon.ready_8":Color("fff1cd"),
 &"status_icon.ready_9":Color("09121c"),
}
# Per-character override tables: only tokens that differ from DEFAULT_PALETTE. Both are empty
# until a character colour scheme is decided, so every character renders the default table.
const PALETTES={&"default":DEFAULT_PALETTE,&"original":{},&"witch":{}}
# Compatibility aliases for pages that have not moved to color(token) yet (they read the
# default table and never follow use_palette). New code must not read them.
const GOLD=DEFAULT_PALETTE[&"accent.primary"]
const CYAN=DEFAULT_PALETTE[&"accent.focus"]
const TEXT=DEFAULT_PALETTE[&"text.body"]
const MUTED=DEFAULT_PALETTE[&"text.muted"]
const RED=DEFAULT_PALETTE[&"state.danger"]
const INK=DEFAULT_PALETTE[&"surface.bg"]
const HUD=DEFAULT_PALETTE[&"surface.hud"]
const HAIRLINE=DEFAULT_PALETTE[&"line.hairline"]
const BORDER_CALM=DEFAULT_PALETTE[&"feedback.calm"]
const BORDER_CHARGE=DEFAULT_PALETTE[&"feedback.charge"]
const BORDER_MANA=DEFAULT_PALETTE[&"resource.mana"]
const OVERLOAD=DEFAULT_PALETTE[&"resource.pleasure"]
const FEEDBACK_FALLBACK=OVERLOAD
const UI_FONT=preload("res://assets/fonts/NotoSansCJKsc-Regular.otf")

# The active table. Written only by use_palette, whose only caller is
# ui/main.gd::_apply_character_palette; read only by color.
static var _active: Dictionary=palette(&"default")

# Pure: the default table merged with the character's overrides; unknown ids fall back to default.
static func palette(character_id: StringName) -> Dictionary:
 var table: Dictionary=DEFAULT_PALETTE.duplicate()
 table.merge(PALETTES.get(character_id,{}),true)
 return table

# An unregistered token is a defect caught by palette_tokens_only, never a silent fallback colour.
static func color(token: StringName) -> Color:
 return _active[token]

static func use_palette(character_id: StringName) -> void:
 _active=palette(character_id)

static func surface(bg: Color=color(&"surface.bg"), border: Color=color(&"line.border"), radius: int=8) -> StyleBoxFlat:
 var s=StyleBoxFlat.new()
 s.bg_color=bg;s.border_color=border
 s.set_border_width_all(1)
 s.set_corner_radius_all(radius)
 s.content_margin_left=12;s.content_margin_right=12
 s.content_margin_top=8;s.content_margin_bottom=8
 s.shadow_color=color(&"shadow.panel")
 s.shadow_size=4;s.shadow_offset=Vector2(0,2)
 return s

static func window_frame() -> StyleBoxFlat:
 var s=surface(color(&"surface.bg"),color(&"line.hairline"),8)
 s.border_width_top=2
 s.shadow_size=12;s.shadow_color=color(&"shadow.window")
 return s

static func button_style(state: String, accent: Color=color(&"accent.primary"), role: String="default") -> StyleBoxFlat:
 var backgrounds={"normal":color(&"surface.panel"),"hover":color(&"surface.raised"),"pressed":color(&"surface.pressed"),"disabled":color(&"surface.disabled"),"focus":Color(0,0,0,0)}
 var s=surface(backgrounds[state],color(&"line.hairline") if state=="disabled" else accent.darkened(0.5),5)
 s.shadow_size=0;s.set_border_width_all(0)
 s.border_width_bottom=1
 if role=="quiet":
  if state=="normal": s.bg_color=Color(0,0,0,0)
  s.border_width_bottom=0
 if role=="primary":
  s.set_corner_radius_all(40)
  if state not in ["disabled","focus"]:
   var primary=color(&"accent.primary")
   s.bg_color=primary.darkened(0.15 if state=="normal" else 0.02 if state=="hover" else 0.3)
   s.border_color=primary.lightened(0.25);s.set_border_width_all(1)
   s.shadow_color=color(&"shadow.primary");s.shadow_size=8
 if state in ["hover","pressed"]:
  s.border_color=accent;s.border_width_bottom=2
 if state=="focus":
  s.border_color=color(&"accent.focus");s.set_border_width_all(2)
 return s

static func style_button(button: Button, accent: Color=color(&"accent.primary"), role: String="default") -> void:
 for state in ["normal","hover","pressed","focus","disabled"]:
  button.add_theme_stylebox_override(state,button_style(state,accent,role))
 for key in ["font_color","font_hover_color","font_pressed_color"]:
  button.add_theme_color_override(key,color(&"text.on_accent") if role=="primary" else color(&"text.body"))

static func hud_surface(separator: bool=false) -> StyleBoxFlat:
 var s=surface(color(&"surface.hud"),color(&"line.hairline"),0)
 s.set_border_width_all(0);s.shadow_size=0
 if separator: s.border_width_top=1
 return s

static func controls() -> Theme:
 var t=Theme.new();t.default_font=UI_FONT;t.default_font_size=16
 var body=color(&"text.body");var focus=color(&"accent.focus")
 for type in ["Button","OptionButton"]:
  for state in ["normal","hover","pressed","disabled","focus"]: t.set_stylebox(state,type,button_style(state))
  t.set_color("font_color",type,body);t.set_color("font_hover_color",type,body);t.set_color("font_pressed_color",type,body)
  t.set_color("font_disabled_color",type,color(&"text.muted").darkened(0.2))
 for state in ["normal","read_only"]:
  var input=surface(color(&"surface.input"),color(&"line.input"),6);input.shadow_size=0
  t.set_stylebox(state,"LineEdit",input)
 t.set_stylebox("focus","LineEdit",button_style("focus",focus))
 t.set_color("font_color","LineEdit",body);t.set_color("font_placeholder_color","LineEdit",color(&"text.muted"))
 t.set_color("caret_color","LineEdit",focus);t.set_color("selection_color","LineEdit",color(&"accent.selection"))
 t.set_stylebox("panel","PopupMenu",surface(color(&"surface.bg"),color(&"line.border"),8))
 t.set_stylebox("hover","PopupMenu",button_style("hover",focus))
 t.set_color("font_color","PopupMenu",body);t.set_color("font_hover_color","PopupMenu",body)
 for type in ["HSeparator","VSeparator"]:
  var line=StyleBoxLine.new();line.color=color(&"line.separator");line.thickness=1;line.vertical=type=="VSeparator"
  t.set_stylebox("separator",type,line)
 for type in ["VScrollBar","HScrollBar"]:
  var track=StyleBoxFlat.new();track.bg_color=color(&"surface.scroll");track.set_corner_radius_all(4)
  track.content_margin_left=4;track.content_margin_right=4;track.content_margin_top=4;track.content_margin_bottom=4
  t.set_stylebox("scroll",type,track)
  for state in ["grabber","grabber_highlight","grabber_pressed"]:
   var grip=track.duplicate();grip.bg_color=color(&"line.grabber") if state=="grabber" else focus.darkened(0.25)
   t.set_stylebox(state,type,grip)
 return t
