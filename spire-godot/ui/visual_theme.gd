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
 &"filter.wheel",
 &"shadow.panel",
 &"shadow.window",
 &"shadow.primary",
 &"resource.mana",
 &"resource.pleasure",
 &"feedback.calm",
 &"feedback.charge",
 &"action_icon.dimmed",
 &"action_icon.dimmed_ink",
 &"action_icon.ink",
 &"action_menu.panel",
 &"arena.box_frame",
 &"arena.box_rim",
 &"arena.box_strap",
 &"arena.bundle_cloth",
 &"arena.bundle_leather",
 &"arena.bundle_metal",
 &"arena.circle_core",
 &"arena.circle_glow",
 &"arena.drone_body",
 &"arena.drone_core",
 &"arena.enemy_glow",
 &"arena.enemy_trim",
 &"arena.inactive_tint",
 &"arena.pile_leather",
 &"arena.pile_shade",
 &"arena.plinth_ring",
 &"arena.plinth_shadow",
 &"arena.serpent_eye",
 &"arena.serpent_shade",
 &"arena.six_bind_lining",
 &"arena.six_bind_magic",
 &"arena.six_bind_outfit",
 &"arena.six_bind_skin",
 &"arena.six_bind_trim",
 &"arena.trader_coat",
 &"arena.trader_lining",
 &"arena.trader_magic",
 &"arena.trader_outline",
 &"arena.trader_skin",
 &"arena.versatile_lining",
 &"arena.versatile_magic",
 &"arena.versatile_metal",
 &"arena.versatile_outfit",
 &"arena.versatile_skin",
 &"art_inspection.backdrop",
 &"attack_tile.invalid_badge",
 &"attack_tile.invalid_icon",
 &"body_overlay.backdrop",
 &"body_overlay.region_bg",
 &"body_overlay.region_selected_bg",
 &"button.disabled_text",
 &"capture_bind.chain",
 &"capture_bind.glow",
 &"capture_bind.outline",
 &"card.art_well_bound",
 &"card.art_well_free",
 &"card.header_bound",
 &"card.header_free",
 &"card.keyword",
 &"card.mana_amount",
 &"card.mana_badge_bg",
 &"card.mana_cost",
 &"card.mana_gain",
 &"card.mana_label",
 &"card.mana_temporary",
 &"card.outline_bound",
 &"card.outline_free",
 &"card.rarity_basic",
 &"card.rarity_curse",
 &"card.rarity_rare",
 &"card.rarity_special",
 &"card.rarity_uncommon",
 &"card.requirement_bound",
 &"card.requirement_free",
 &"card.shadow",
 &"card.strip_bound",
 &"card.strip_free",
 &"card.title_bar",
 &"card_drag.accepted",
 &"card_drag.rejected",
 &"card_motion.burn_out",
 &"card_motion.ghost_bound",
 &"card_motion.ghost_free",
 &"card_motion.pulse",
 &"card_motion.return_panel",
 &"combat_fx.damage_outline",
 &"combat_fx.damage_text",
 &"combat_fx.player_flash",
 &"drag.blocked_bg",
 &"drag.blocked_tint",
 &"drag.highlight",
 &"drag.hint_bg",
 &"drag.target_bg",
 &"drawer.scrim",
 &"drawer.shade",
 &"drop.actor_hover_bg",
 &"drop.actor_hover_border",
 &"drop.panel_bg",
 &"drop.rejected_tint",
 &"dungeon.art_tint",
 &"dungeon.base",
 &"dungeon.dust",
 &"dungeon.floor_fade",
 &"dungeon.veil",
 &"enemy_fx.action_ink",
 &"enemy_fx.backdrop",
 &"enemy_fx.charge_ink",
 &"enemy_fx.label_bg",
 &"enemy_fx.label_border",
 &"enemy_select.bg",
 &"enemy_select.hover_bg",
 &"equip_lock.body",
 &"equip_lock.body_border",
 &"equip_lock.body_highlight",
 &"equip_lock.break_mark",
 &"equip_lock.break_shadow",
 &"equip_lock.keyhole",
 &"equip_lock.shackle",
 &"equip_lock.shackle_shadow",
 &"equip_target.accent",
 &"equip_target.bar_bg",
 &"equip_target.mark",
 &"equip_target.mark_shadow",
 &"equipment.tile_bg",
 &"feed.enemy_border",
 &"feed.entry_bg",
 &"feed.player_border",
 &"feedback_report.input_bg",
 &"feedback_report.input_border",
 &"feedback_report.input_focus_bg",
 &"feedback_report.section_bg",
 &"feedback_report.section_border",
 &"feedback_report.tab_selected_bg",
 &"first_turn.bubble_bg",
 &"first_turn.bubble_tail",
 &"first_turn.click_ring",
 &"first_turn.cursor",
 &"first_turn.cursor_outline",
 &"hand.dim_tint",
 &"hand.unselectable_tint",
 &"hand.restraint_tint",
 &"header.divider",
 &"home.art_tint",
 &"home.disclaimer",
 &"home.pillar_shade",
 &"home.rule",
 &"home.rule_faint",
 &"home.veil",
 &"intent.backdrop",
 &"intent.badge_outline",
 &"intent.badge_text",
 &"intent.debuff",
 &"intent.highlight",
 &"intent.ink",
 &"meter.track",
 &"narration.climax_bg",
 &"pressure.row_bg",
 &"prison.distance_outline",
 &"prison.site_bg",
 &"release.preview_bg",
 &"relic.badge_bg",
 &"relic.badge_text",
 &"relic.hover_tint",
 &"resource_bar.number_shadow",
 &"resource_bar.turn_divider",
 &"resource_fx.loss",
 &"resource_fx.relic_flash",
 &"resource_fx.text_outline",
 &"reward.card_bg",
 &"reward.shade",
 &"route_map.available",
 &"route_map.faded",
 &"route_map.frame",
 &"route_map.label",
 &"route_map.paper_tint",
 &"route_map.pencil",
 &"route_map.travelled",
 &"screen.artwork_bg",
 &"screen.failure",
 &"screen.success",
 &"screen.success_banner_bg",
 &"shop.disabled_tint",
 &"shop.performance_bg",
 &"shop.performance_shade",
 &"shop.service_card_bg",
 &"shop.sign_text",
 &"shop.speech_bg",
 &"shop.taken_tint",
 &"shop_glyph.card_bg",
 &"shop_glyph.halo",
 &"shop_glyph.mana",
 &"shop_glyph.relic_glint",
 &"shop_glyph.scroll_paper",
 &"shop_glyph.scroll_rod",
 &"shop_glyph.scroll_seal",
 &"shop_glyph.tool_shaft",
 &"shop_glyph.trim",
 &"shop_scenery.shade",
 &"speech.bubble_tail",
 &"speech.npc_bg",
 &"speech.npc_border",
 &"status_chip.bg",
 &"status_chip.hover_bg",
 &"status_icon.armor",
 &"status_icon.backdrop",
 &"status_icon.bad",
 &"status_icon.badge_outline",
 &"status_icon.badge_text",
 &"status_icon.bound_dot",
 &"status_icon.disabled_tint",
 &"status_icon.emphasized",
 &"status_icon.free_dot",
 &"status_icon.good",
 &"status_icon.ink",
 &"status_icon.inset",
 &"status_icon.mana",
 &"status_icon.slash",
 &"status_icon.weakness_slash",
 &"tool_target.card_bg",
 &"restraint_pick.frame",
 &"restraint_pick.durability_low",
 &"restraint_pick.durability_mid",
 &"restraint_pick.durability_high",
 &"restraint_pick.edge",
 &"restraint_pick.back",
 &"restraint_pick.count_bg",
 &"restraint_pick.tier_3",
 &"restraint_pick.tier_2",
 &"restraint_pick.tier_1",
 &"restraint_pick.tier_0",
 &"restraint_pick.blocked_frame",
 &"restraint_pick.blocked_edge",
 &"restraint_pick.blocked_back",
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
 &"filter.dim":Color(0,0,0,0.80),
 &"filter.wheel":Color(0,0,0,0.65),
 &"shadow.panel":Color(0.015,0.022,0.035,0.45),
 &"shadow.window":Color(0,0,0,0.32),
 &"shadow.primary":Color(0.78,0.64,0.38,0.12),
 &"resource.mana":Color("8fd3ee"),
 &"resource.pleasure":Color("ed82b9"),
 &"feedback.calm":Color("f2ede0"),
 &"feedback.charge":Color("e8c47b"),
 &"action_icon.dimmed":Color(0.6,0.6,0.6,0.55),
 &"action_icon.dimmed_ink":Color(0.55,0.55,0.58),
 &"action_icon.ink":Color("f0d58a"),
 &"action_menu.panel":Color(0.06,0.07,0.09,0.86),
 &"arena.box_frame":Color("334b58"),
 &"arena.box_rim":Color("a9bec7"),
 &"arena.box_strap":Color("785448"),
 &"arena.bundle_cloth":Color("aaa9a0"),
 &"arena.bundle_leather":Color("705044"),
 &"arena.bundle_metal":Color("78928b"),
 &"arena.circle_core":Color(0.08,0.03,0.15,0.8),
 &"arena.circle_glow":Color("bc81d5"),
 &"arena.drone_body":Color("566f7b"),
 &"arena.drone_core":Color("172d38"),
 &"arena.enemy_glow":Color("8bdbd4"),
 &"arena.enemy_trim":Color("cdb780"),
 &"arena.inactive_tint":Color(0.65,0.7,0.76,0.3),
 &"arena.pile_leather":Color("684d42"),
 &"arena.pile_shade":Color("263943"),
 &"arena.plinth_ring":Color(0.42,0.73,0.75,0.23),
 &"arena.plinth_shadow":Color(0.015,0.025,0.045,0.4),
 &"arena.serpent_eye":Color("19333b"),
 &"arena.serpent_shade":Color("55462e"),
 &"arena.six_bind_lining":Color("682d48"),
 &"arena.six_bind_magic":Color("a46fca"),
 &"arena.six_bind_outfit":Color("24232b"),
 &"arena.six_bind_skin":Color("c99c89"),
 &"arena.six_bind_trim":Color("d2b66e"),
 &"arena.trader_coat":Color("624737"),
 &"arena.trader_lining":Color("b78c55"),
 &"arena.trader_magic":Color("80ddd1"),
 &"arena.trader_outline":Color("252830"),
 &"arena.trader_skin":Color("bd987c"),
 &"arena.versatile_lining":Color("713c49"),
 &"arena.versatile_magic":Color("80ddd1"),
 &"arena.versatile_metal":Color("c2aa72"),
 &"arena.versatile_outfit":Color("34373f"),
 &"arena.versatile_skin":Color("bd987c"),
 &"art_inspection.backdrop":Color(0.01,0.015,0.025,0.94),
 &"attack_tile.invalid_badge":Color(0.6,0.6,0.6),
 &"attack_tile.invalid_icon":Color(0.68,0.67,0.7),
 &"body_overlay.backdrop":Color(0.035,0.055,0.075,0.94),
 &"body_overlay.region_bg":Color("254b50"),
 &"body_overlay.region_selected_bg":Color("293b40"),
 &"button.disabled_text":Color("8c99a3"),
 &"capture_bind.chain":Color("d5e5ed"),
 &"capture_bind.glow":Color("86d7dc"),
 &"capture_bind.outline":Color("344656"),
 &"card.art_well_bound":Color("d9ccd5"),
 &"card.art_well_free":Color("c2dedb"),
 &"card.header_bound":Color("554657"),
 &"card.header_free":Color("3d595a"),
 &"card.keyword":Color("ffe5b6"),
 &"card.mana_amount":Color("fff3fa"),
 &"card.mana_badge_bg":Color("27323e"),
 &"card.mana_cost":Color("8dd6ef"),
 &"card.mana_gain":Color("80e0c5"),
 &"card.mana_label":Color("fff1d6"),
 &"card.mana_temporary":Color("c4a0ef"),
 &"card.outline_bound":Color("554657"),
 &"card.outline_free":Color("3d595a"),
 &"card.rarity_basic":Color("bec3c8"),
 &"card.rarity_curse":Color("b091c8"),
 &"card.rarity_rare":Color("d5b86d"),
 &"card.rarity_special":Color("b7d8ce"),
 &"card.rarity_uncommon":Color("77b8ed"),
 &"card.requirement_bound":Color("dec9da"),
 &"card.requirement_free":Color("bedad4"),
 &"card.shadow":Color(0.015,0.023,0.03,0.58),
 &"card.strip_bound":Color("4c3e50"),
 &"card.strip_free":Color("354d4e"),
 &"card.title_bar":Color("303943"),
 &"card_drag.accepted":Color("87ddd8"),
 &"card_drag.rejected":Color("b1a998"),
 &"card_motion.burn_out":Color(1.0,0.4,0.15,0.0),
 &"card_motion.ghost_bound":Color("ffe1a2"),
 &"card_motion.ghost_free":Color("c9fff3"),
 &"card_motion.pulse":Color("9eeedb"),
 &"card_motion.return_panel":Color("213c47"),
 &"combat_fx.damage_outline":Color("13202d"),
 &"combat_fx.damage_text":Color("ffdec0"),
 &"combat_fx.player_flash":Color("a6fff2"),
 &"drag.blocked_bg":Color("14202a"),
 &"drag.blocked_tint":Color(0.48,0.48,0.48,1),
 &"drag.highlight":Color(0.15,0.55,0.6,0.10),
 &"drag.hint_bg":Color("101e29"),
 &"drag.target_bg":Color("254b50"),
 &"drawer.scrim":Color(0.02,0.03,0.04,0.85),
 &"drawer.shade":Color(0.015,0.025,0.04,0.55),
 &"drop.actor_hover_bg":Color(0.4,0.8,0.8,0.05),
 &"drop.actor_hover_border":Color(0.5,0.85,0.85,0.6),
 &"drop.panel_bg":Color("101e29"),
 &"drop.rejected_tint":Color(0.48,0.48,0.48,1),
 &"dungeon.art_tint":Color(0.48,0.59,0.70),
 &"dungeon.base":Color("10101b"),
 &"dungeon.dust":Color(0.89,0.83,1.0),
 &"dungeon.floor_fade":Color(0.035,0.038,0.05),
 &"dungeon.veil":Color(0.025,0.065,0.11,0.16),
 &"enemy_fx.action_ink":Color("e9bc77"),
 &"enemy_fx.backdrop":Color(0.01,0.02,0.04,0.1),
 &"enemy_fx.charge_ink":Color("91dfd2"),
 &"enemy_fx.label_bg":Color(0.05,0.075,0.10,0.93),
 &"enemy_fx.label_border":Color("bc9663"),
 &"enemy_select.bg":Color("1b2b39"),
 &"enemy_select.hover_bg":Color("2b4553"),
 &"equip_lock.body":Color("bb8344"),
 &"equip_lock.body_border":Color("664323"),
 &"equip_lock.body_highlight":Color("f3d295"),
 &"equip_lock.break_mark":Color("ff5962"),
 &"equip_lock.break_shadow":Color("40191b"),
 &"equip_lock.keyhole":Color("49321f"),
 &"equip_lock.shackle":Color("e7bd78"),
 &"equip_lock.shackle_shadow":Color("634124"),
 &"equip_target.accent":Color("87d2d0"),
 &"equip_target.bar_bg":Color("0b1720"),
 &"equip_target.mark":Color("ffd75e"),
 &"equip_target.mark_shadow":Color("07131d"),
 &"equipment.tile_bg":Color("192a38"),
 &"feed.enemy_border":Color("bc9663"),
 &"feed.entry_bg":Color(0.035,0.06,0.085,0.78),
 &"feed.player_border":Color("558a8f"),
 &"feedback_report.input_bg":Color("0b141d"),
 &"feedback_report.input_border":Color("354751"),
 &"feedback_report.input_focus_bg":Color("0d1922"),
 &"feedback_report.section_bg":Color("0e1923"),
 &"feedback_report.section_border":Color("35464c"),
 &"feedback_report.tab_selected_bg":Color("23403f"),
 &"first_turn.bubble_bg":Color(0.078,0.149,0.2,0.75),
 &"first_turn.bubble_tail":Color("83c9c6"),
 &"first_turn.click_ring":Color("ffdc91"),
 &"first_turn.cursor":Color("fff4d8"),
 &"first_turn.cursor_outline":Color("203343"),
 &"hand.dim_tint":Color(0.55,0.55,0.55,1),
 &"hand.unselectable_tint":Color(0.45,0.45,0.45,1),
 &"hand.restraint_tint":Color(0.35,0.35,0.35,1),
 &"header.divider":Color(0.208, 0.259, 0.290, 1),
 &"home.art_tint":Color(0.6,0.68,0.8),
 &"home.disclaimer":Color("858585"),
 &"home.pillar_shade":Color(0.025,0.035,0.055),
 &"home.rule":Color(0.78,0.66,0.43,0.5),
 &"home.rule_faint":Color(0.78,0.66,0.43,0.22),
 &"home.veil":Color(0.02,0.035,0.06,0.34),
 &"intent.backdrop":Color(0.04,0.06,0.1,0.9),
 &"intent.badge_outline":Color("081321"),
 &"intent.badge_text":Color("effff2"),
 &"intent.debuff":Color("d9a5f3"),
 &"intent.highlight":Color("8cdbdc"),
 &"intent.ink":Color("e8c47b"),
 &"meter.track":Color("101c25"),
 &"narration.climax_bg":Color("1c1019"),
 &"pressure.row_bg":Color("111d28"),
 &"prison.distance_outline":Color("111820"),
 &"prison.site_bg":Color("192a38"),
 &"release.preview_bg":Color("102c32"),
 &"relic.badge_bg":Color("101924"),
 &"relic.badge_text":Color("fff0bf"),
 &"relic.hover_tint":Color("ffe6ad"),
 &"resource_bar.number_shadow":Color.BLACK,
 &"resource_bar.turn_divider":Color("35464b"),
 &"resource_fx.loss":Color("f0b68f"),
 &"resource_fx.relic_flash":Color("ffdc83"),
 &"resource_fx.text_outline":Color("101723"),
 &"reward.card_bg":Color("152530"),
 &"reward.shade":Color(0.018,0.026,0.04),
 &"route_map.available":Color("29646c"),
 &"route_map.faded":Color("656362"),
 &"route_map.frame":Color("8d7957"),
 &"route_map.label":Color("26303e"),
 &"route_map.paper_tint":Color(0.78,0.78,0.78,1.0),
 &"route_map.pencil":Color("933e46"),
 &"route_map.travelled":Color("81612e"),
 &"screen.artwork_bg":Color("111923"),
 &"screen.failure":Color("ff8797"),
 &"screen.success":Color("8fdfba"),
 &"screen.success_banner_bg":Color("10221e"),
 &"shop.disabled_tint":Color(0.6,0.6,0.6),
 &"shop.performance_bg":Color("111b25"),
 &"shop.performance_shade":Color(0.01,0.015,0.025,0.82),
 &"shop.service_card_bg":Color("172633"),
 &"shop.sign_text":Color("fff1cf"),
 &"shop.speech_bg":Color("24322f"),
 &"shop.taken_tint":Color(0.66,0.64,0.59),
 &"shop_glyph.card_bg":Color("233847"),
 &"shop_glyph.halo":Color(0.69,0.62,0.4,0.07),
 &"shop_glyph.mana":Color("88d3db"),
 &"shop_glyph.relic_glint":Color("e3f6dc"),
 &"shop_glyph.scroll_paper":Color("a38b62"),
 &"shop_glyph.scroll_rod":Color("e2cc9d"),
 &"shop_glyph.scroll_seal":Color("415c6b"),
 &"shop_glyph.tool_shaft":Color("aec5c8"),
 &"shop_glyph.trim":Color("cfb67d"),
 &"shop_scenery.shade":Color(0,0,0,0.5),
 &"speech.bubble_tail":Color(0.055,0.09,0.135,0.97),
 &"speech.npc_bg":Color("17232ff4"),
 &"speech.npc_border":Color("8e9aa8"),
 &"status_chip.bg":Color("111d28"),
 &"status_chip.hover_bg":Color("243b48"),
 &"status_icon.armor":Color("d5e1ed"),
 &"status_icon.backdrop":Color("111f2a"),
 &"status_icon.bad":Color("e7a2a7"),
 &"status_icon.badge_outline":Color("09121c"),
 &"status_icon.badge_text":Color("fff1cd"),
 &"status_icon.bound_dot":Color("deb78e"),
 &"status_icon.disabled_tint":Color(0.55,0.55,0.55,0.8),
 &"status_icon.emphasized":Color("ffcf65"),
 &"status_icon.free_dot":Color("8fd8dd"),
 &"status_icon.good":Color("91d6d0"),
 &"status_icon.ink":Color("d8c18f"),
 &"status_icon.inset":Color("1c3240"),
 &"status_icon.mana":Color("c5a2ed"),
 &"status_icon.slash":Color("da8c98"),
 &"status_icon.weakness_slash":Color("df939b"),
 &"tool_target.card_bg":Color("192a38"),
 # Restraint picker: the frame fill is a slate the names read on at 4.5 and the durability
 # colours at 3.0; the three stroke tokens start at state.danger, accent.primary and screen.success
 # and are registered separately.
 &"restraint_pick.frame":Color("51596c"),
 &"restraint_pick.durability_low":Color("ed9393"),
 &"restraint_pick.durability_mid":Color("c9ad79"),
 &"restraint_pick.durability_high":Color("8fdfba"),
 # Frame edge (3.0 on the frame and the back frame), the back frame of a stack (darker than the
 # frame) and the "+n" tag background (dark, the tier colours read on it at 4.5); the "+n" tier
 # colours start at state.danger, accent.primary, screen.success and text.muted and are registered
 # separately.
 &"restraint_pick.edge":Color("a9b4cc"),
 &"restraint_pick.back":Color("3c424e"),
 &"restraint_pick.count_bg":Color("1f2229"),
 &"restraint_pick.tier_3":Color("ed9393"),
 &"restraint_pick.tier_2":Color("c9ad79"),
 &"restraint_pick.tier_1":Color("8fdfba"),
 &"restraint_pick.tier_0":Color("a5b3bd"),
 # Gray frames (no selectable row): one neutral gray set (channels within 8/255) for every character
 # (no palette overrides it), shown as is. The fill reads text.muted at 4.5; it is no lighter than
 # surface.panel of the original and witch palettes and lighter than the default table's. The edge
 # reads 3.0 on both fills and on the dimmed backdrop (the gray leaders and rings take it too); the
 # back fill of a stack is darker than the fill (1.25).
 &"restraint_pick.blocked_frame":Color("313336"),
 &"restraint_pick.blocked_edge":Color("838689"),
 &"restraint_pick.blocked_back":Color("1f2022"),
}
# Per-character override tables: only the tokens whose colour differs from DEFAULT_PALETTE. Each
# character derives its surfaces, lines and accent from its theme hue (original sky blue, witch bright
# purple); focus and legal-target colours take a warm gold kept apart from both hues.
const PALETTES={
 &"default":DEFAULT_PALETTE,
 &"original":{
  &"surface.bg":Color("1e2e38"),
  &"surface.panel":Color("2a4051"),
  &"surface.raised":Color("34546a"),
  &"surface.pressed":Color("2b495f"),
  &"surface.disabled":Color("20272c"),
  &"surface.hud":Color("17232b"),
  &"surface.input":Color("14232e"),
  &"surface.scroll":Color("0f1b24"),
  &"line.border":Color("3f93cf"),
  &"line.hairline":Color("465f72"),
  &"line.input":Color("517e9e"),
  &"line.separator":Color("506a7c"),
  &"line.grabber":Color("5d8bac"),
  &"text.body":Color("edf3f7"),
  &"text.muted":Color("bfced9"),
  &"text.on_accent":Color("040e16"),
  &"accent.primary":Color("5cb8ff"),
  &"accent.focus":Color("ffc861"),
  &"accent.selection":Color("356282"),
  &"state.target":Color("ffc861"),
  &"shadow.primary":Color("5cb8ff24"),
  &"action_menu.panel":Color("15232de0"),
  &"body_overlay.backdrop":Color("14232ef0"),
  &"body_overlay.region_bg":Color("385971"),
  &"body_overlay.region_selected_bg":Color("374d5d"),
  &"button.disabled_text":Color("a2acb3"),
  &"card_drag.accepted":Color("ffc861"),
  &"drag.blocked_bg":Color("20303c"),
  &"drag.highlight":Color("ffc8611a"),
  &"drag.hint_bg":Color("1c2f3e"),
  &"drag.target_bg":Color("365972"),
  &"drop.actor_hover_bg":Color("ffc8610f"),
  &"drop.actor_hover_border":Color("ffc861b2"),
  &"drop.panel_bg":Color("1c2f3e"),
  &"enemy_select.bg":Color("233f52"),
  &"enemy_select.hover_bg":Color("39566a"),
  &"equip_target.accent":Color("ffc861"),
  &"equip_target.bar_bg":Color("152633"),
  &"equipment.tile_bg":Color("233f52"),
  &"feed.entry_bg":Color("182c39cc"),
  &"feed.player_border":Color("6296bc"),
  &"feedback_report.input_bg":Color("14232e"),
  &"feedback_report.input_border":Color("517e9e"),
  &"feedback_report.input_focus_bg":Color("172936"),
  &"feedback_report.section_bg":Color("1d313e"),
  &"feedback_report.section_border":Color("517e9e"),
  &"feedback_report.tab_selected_bg":Color("34546a"),
  &"first_turn.bubble_bg":Color("233f52cc"),
  &"first_turn.bubble_tail":Color("5cb8ff"),
  &"header.divider":Color("426680"),
  &"home.rule":Color("5cb8ff80"),
  &"home.rule_faint":Color("5cb8ff38"),
  &"meter.track":Color("172936"),
  &"pressure.row_bg":Color("1c2f3e"),
  &"prison.site_bg":Color("233f52"),
  &"release.preview_bg":Color("233643"),
  &"resource_bar.turn_divider":Color("466881"),
  &"reward.card_bg":Color("233c4d"),
  &"screen.artwork_bg":Color("233c4d"),
  &"shop.performance_bg":Color("233c4d"),
  &"shop.service_card_bg":Color("233c4d"),
  &"shop.speech_bg":Color("314554"),
  &"status_chip.bg":Color("1c2f3e"),
  &"status_chip.hover_bg":Color("395365"),
  &"tool_target.card_bg":Color("233f52"),
  &"restraint_pick.frame":Color("235d84"),
  &"restraint_pick.edge":Color("77bae7"),
  &"restraint_pick.back":Color("1c4460"),
  &"restraint_pick.count_bg":Color("102431"),
 },
 &"witch":{
  &"surface.bg":Color("2e1e38"),
  &"surface.panel":Color("402a51"),
  &"surface.raised":Color("54346a"),
  &"surface.pressed":Color("492b5f"),
  &"surface.disabled":Color("27202c"),
  &"surface.hud":Color("23172b"),
  &"surface.input":Color("23142e"),
  &"surface.scroll":Color("1b0f24"),
  &"line.border":Color("a762d8"),
  &"line.hairline":Color("5f4672"),
  &"line.input":Color("7e519e"),
  &"line.separator":Color("6a507c"),
  &"line.grabber":Color("8b5dac"),
  &"text.body":Color("f3edf7"),
  &"text.muted":Color("cebfd9"),
  &"text.on_accent":Color("0e0416"),
  &"accent.primary":Color("d494ff"),
  &"accent.focus":Color("f3d35a"),
  &"accent.selection":Color("623582"),
  &"state.target":Color("f3d35a"),
  &"shadow.primary":Color("d494ff24"),
  &"action_menu.panel":Color("23152de0"),
  &"body_overlay.backdrop":Color("23142ef0"),
  &"body_overlay.region_bg":Color("593871"),
  &"body_overlay.region_selected_bg":Color("4d375d"),
  &"button.disabled_text":Color("a399ab"),
  &"card_drag.accepted":Color("f3d35a"),
  &"drag.blocked_bg":Color("30203c"),
  &"drag.highlight":Color("f3d35a1a"),
  &"drag.hint_bg":Color("2f1c3e"),
  &"drag.target_bg":Color("593672"),
  &"drop.actor_hover_bg":Color("f3d35a0f"),
  &"drop.actor_hover_border":Color("f3d35ab2"),
  &"drop.panel_bg":Color("2f1c3e"),
  &"enemy_select.bg":Color("3f2352"),
  &"enemy_select.hover_bg":Color("56396a"),
  &"equip_target.accent":Color("f3d35a"),
  &"equip_target.bar_bg":Color("261533"),
  &"equipment.tile_bg":Color("3f2352"),
  &"feed.entry_bg":Color("2c1839cc"),
  &"feed.player_border":Color("9662bc"),
  &"feedback_report.input_bg":Color("23142e"),
  &"feedback_report.input_border":Color("7e519e"),
  &"feedback_report.input_focus_bg":Color("291736"),
  &"feedback_report.section_bg":Color("311d3e"),
  &"feedback_report.section_border":Color("7e519e"),
  &"feedback_report.tab_selected_bg":Color("54346a"),
  &"first_turn.bubble_bg":Color("3f2352cc"),
  &"first_turn.bubble_tail":Color("d494ff"),
  &"header.divider":Color("664280"),
  &"home.rule":Color("d494ff80"),
  &"home.rule_faint":Color("d494ff38"),
  &"meter.track":Color("291736"),
  &"pressure.row_bg":Color("2f1c3e"),
  &"prison.site_bg":Color("3f2352"),
  &"release.preview_bg":Color("362343"),
  &"resource_bar.turn_divider":Color("684681"),
  &"reward.card_bg":Color("3c234d"),
  &"screen.artwork_bg":Color("3c234d"),
  &"shop.performance_bg":Color("3c234d"),
  &"shop.service_card_bg":Color("3c234d"),
  &"shop.speech_bg":Color("453154"),
  &"status_chip.bg":Color("2f1c3e"),
  &"status_chip.hover_bg":Color("533965"),
  &"tool_target.card_bg":Color("3f2352"),
  &"restraint_pick.frame":Color("7e38a7"),
  &"restraint_pick.edge":Color("d0a3e9"),
  &"restraint_pick.back":Color("5c2b78"),
  &"restraint_pick.count_bg":Color("30183e"),
 },
}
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

# Steps the font size down from `start` while `text` is wider than `limit` on `font`, never below
# `floor_size`; returns the size reached. The one shrink loop of the text fitters; each caller applies
# the size and its own wrap and box rules.
static func fit_font_size(font: Font, text: String, limit: float, start: int, floor_size: int) -> int:
 var font_size=start
 while font_size>floor_size and font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>limit: font_size-=1
 return font_size

# A button steps its font down until its minimum width (text, icon and margins) fits `width`, never
# below the floor, then takes that width. Only the text part of the minimum width scales with the
# font, so the widest text line gets what icon and margins leave of `width`.
static func fit_button(button: Button, width: float, from: int, floor_size: int) -> void:
 button.add_theme_font_size_override("font_size",from)
 var font=button.get_theme_font("font")
 var widest=""
 var widest_width=0.0
 for line in button.text.split("\n"):
  var line_width=font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,from).x
  if line_width>widest_width: widest=line;widest_width=line_width
 var chrome=button.get_minimum_size().x-widest_width
 button.add_theme_font_size_override("font_size",fit_font_size(font,widest,width-chrome,from,floor_size))
 button.size.x=width

# Read-only: the active colours of tokens, in order, or [] when they equal painted (the colours
# the caller last wrote). The one repaint check of nodes that outlive a palette switch.
static func changed_colours(tokens: Array, painted: Array) -> Array:
 var colours=tokens.map(func(token):return color(token))
 return [] if colours==painted else colours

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
