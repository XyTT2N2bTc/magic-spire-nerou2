extends Control

const Game=preload("res://core/game.gd")
const ShopScreen=preload("res://ui/shop_screen.gd")
const Arena=preload("res://ui/arena.gd")
const EquipmentPortrait=preload("res://ui/equipment_portrait.gd")
const CardFace=preload("res://ui/card_face.gd")
const StatusIcon=preload("res://ui/status_icon.gd")
const RouteMap=preload("res://ui/route_map.gd")
const RunReview=preload("res://ui/run_review.gd")
const CardReveal=preload("res://ui/card_reveal.gd")
const DropTarget=preload("res://ui/drop_target.gd")
const DragTargets=preload("res://ui/drag_targets.gd")
const RestraintPicker=preload("res://ui/battle/restraint_picker.gd")
const RestraintChanges=preload("res://ui/battle/restraint_changes.gd")
const RestraintSummary=preload("res://ui/battle/restraint_summary.gd")
const BattleFilter=preload("res://ui/battle/battle_filter.gd")
const TargetQueries=preload("res://ui/target_queries.gd")
const CommandRouter=preload("res://ui/command_router.gd")
const Backdrop=preload("res://ui/dungeon_backdrop.gd")
const Palette=preload("res://ui/visual_theme.gd")
const CombatFeedback=preload("res://ui/combat_feedback.gd")
const ImpactFeedback=preload("res://ui/impact_feedback.gd")
const Queries=preload("res://ui/target_queries.gd")
const SaveStore=preload("res://core/save_store.gd")
# The smallest size a translated caption steps down to in a fixed battle button (Palette.fit_button):
# still readable. A caption that does not fit at this size needs shorter words, not a lower floor.
const BUTTON_FONT_FLOOR=12
const UpdateStore=preload("res://update/update_store.gd")
const UpdateCheck=preload("res://update/update_check.gd")
const PRISON_CAPTURE_INTRO_ART={
 "leather":preload("res://assets/art/prison-capture-intro-leather-v1.png"),
 "rope":preload("res://assets/art/prison-capture-intro-rope-v1.png"),
 "flat_lock":preload("res://assets/art/prison-capture-intro-flat-lock-v1.png")}
var saves=SaveStore.new()
var persistence_enabled=true
var touch_input: Node
var keyboard_input: Node
var options_tab="display"
var card_music
var equipment_audio
var hero_voice
var interaction_audio
var save_notice=""
var save_failed=false
var save_suspended=false
var show_saves=false
var show_home=true
var session_started=false
var show_options=false
var save_summaries={}
# Aliases read only by tests as ui.GOLD/ui.CYAN/ui.RED (tests/interface_ui_cases.gd, display_ui_cases.gd, basic_attack_ui_cases.gd, encyclopedia_ui_cases.gd, exploration_ui_cases.gd); this file itself reads tokens.
const GOLD=Palette.GOLD
const CYAN=Palette.CYAN
const RED=Palette.RED
const BattleMetrics=preload("res://ui/battle/battle_metrics.gd")
const ActionTree=preload("res://ui/battle/action_tree.gd")
const ActionIcons=preload("res://ui/battle/action_icons.gd")
const BodyOverlay=preload("res://ui/battle/body_overlay.gd")
const HandFan=preload("res://ui/battle/hand_fan.gd")
const DetailHint=preload("res://ui/battle/detail_hint.gd")
const CalloutLayout=preload("res://ui/battle/callout_layout.gd")
# Region table cache (docs/spec/battle-ui-dependencies.md): written only by
# _refresh_battle_metrics on _ready and viewport size_changed; clicks and submits only read it.
var battle_regions: Dictionary={}
var battle_metrics_recomputes=0
# Logical-pixel density override for desktop tests (0 = read the screen). Read only by
# _refresh_battle_metrics, so a test reaches the coarse (touch) tokens without a phone screen.
var density_override: float=0.0
# Character whose palette is active ("" before the first render); written only by
# _apply_character_palette. palette_switches counts real switches for tests.
var applied_palette=""
var palette_switches=0
var ENEMY_STAGE_LEFT: float:
 get: return battle_regions.enemy_stage_left
var ENEMY_STAGE_WIDTH: float:
 get: return battle_regions.enemy_stage_width
const ENEMY_GROUP_WIDTH=280.0
# 24 is the line height of the outlined health number (_outline_bar_number); a shorter rect
# would let the number label grow past the bar it must match.
const ENEMY_HP_RECT=Rect2((ENEMY_GROUP_WIDTH-226.0)/2.0,460,226,24)
const ENEMY_STATUS_RECT=Rect2(ENEMY_HP_RECT.position.x,ENEMY_HP_RECT.end.y+2,226,45)
var HERO_STAGE_RECT: Rect2:
 get: return battle_regions.hero_stage
var HERO_STATUS_RECT: Rect2:
 get: return battle_regions.hero_status

var enemy_feedback: Control
var battle_feed: Control
var resource_feedback: Control
var impact_feedback: Control
var card_motion: Control
var card_interaction: Control
var attack_forms: Dictionary={}
var selected_character="original"
var elite_magical_girl_start=false
var feedback_duration=1.3
var display_settings=preload("res://ui/display_settings.gd").new()
var localization=preload("res://ui/localization.gd").new()
# docs/spec/update-check.md「接口」: the check node is created here, before the scene enters the
# tree, so a probe or a test can install the transport stand-in before the automatic start runs.
var update_check=preload("res://update/update_check.gd").new()
# Owner of the patch state, built in a player session (a harness injects its own to assert the startup proof).
var update_store=null
# The single launch point for both offer links; a probe or a test replaces it with a recorder.
var open_url=Callable()
# docs/spec/update-check.md「主页补丁提示」: restart seams. The launcher is (path, args) -> pid and
# defaults to the engine's process start; the quit request defaults to leaving the tree.
var process_launcher=Callable()
var quit_request=Callable()
# "Later" hides the ready notice for this process only; it is never saved.
var update_notice_dismissed=false
# A restart whose launcher returned no process keeps the ready notice and says so.
var update_restart_failed=false
# The progress bar of the current notice; the progress tick updates it in place, never render().
var update_progress_bar: ProgressBar=null

var game_factory=Game
var game=Game.new()
# 指令路由（docs/spec/candidate-removal.md「接口」指令路由）：前端唯一指令入口，分类后交 _submit 执行段。
var command_router=CommandRouter.new(self)
var view: Dictionary
# Read-only display diagnostics (docs/ondemand-copy.md「显示侧取用 helper」): one entry per (point, key, view version),
# cleared when ui.view is replaced. Never rendered, logged, saved or counted.
var projection_misses: Array=[]
var layout: Control
var drawer_layer: Control
var drawer_base_buttons={}
var building_drawer=false
# Action tree state: display state only (never saved, never in GameState). The open flag is written
# only by _set_action_menu; the category whose leaves are out and the one this scene remembers are
# written only by _set_action_tree_category ("" = none).
var action_menu_open=false
var action_tree_category=""
var action_tree_remembered=""
# View version a bare-hand release was opened at, -1 while no bare-hand pick is open. Display state;
# its only writer is _set_manual_pick_version.
var manual_pick_version=-1
var selected_card=""
var selected_slot="wrist"
var selected_enemy=""
var selected_candidate=""
var notice=""
var show_route=false
var show_enchantments=false
var selected_enchantment=""
var show_reward_cards=false
var reward_card_row=""
var show_reward_relics=false
var show_body=false
# Restraint picker focus (a restraint id; "" = none). Presentation only, never saved: its only
# writer is _set_restraint_focus (opening, the picker's focus moves, closing); a full rebuild
# restores the picker's focus from it.
var restraint_focus=""
# The frame whose detail card is pinned while the picker only looks ("" = none), for the same reason.
# Its only writer is _set_restraint_pinned.
var restraint_pinned=""
# The enemies' changes while they are on show: {version, frames, bind (ui/battle/restraint_changes.gd::between),
# speech_left: milliseconds the bubble still had}; {} otherwise. Only writer: _set_restraint_show.
var restraint_show={}
# The reuse slot of _restraint_offers ({view, version, reads: [[source, rows], ...]}); its only writer.
var _restraint_offers_slot={}
var expanded_body_regions: Array=[]
var show_log=false
var show_feedback=false
var feedback_report: Node
var term_popup: PanelContainer
var term_anchor: Control
var show_deck=false
var deck_zone="deck"
var show_run_review=false
var show_event_selection=false
var event_selection={}
var event_read_page=""
const EventScreen=preload("res://ui/event_screen.gd")
var candidate_buttons={}
var card_buttons={}
var body_buttons={}
var end_button: Button
var seed_field: LineEdit
var show_settings=false
var settings_seed_only=false
var show_menu=false
var show_shop_service=false
var shop_service_mode="release"
var shop_payment="self"
var shop_sidebar_open=false
var shop_performance_seen=""
var shop_chatter_rng=RandomNumberGenerator.new()
var shop_last_chatter=""
var surrender_version=-1
var show_encyclopedia=false
var show_tutorial=false
var tutorial_category=""
const DRAWERS=["show_feedback","show_encyclopedia","show_shop_service","show_menu","show_tutorial","show_log","show_deck","show_run_review","show_event_selection","show_card_reveal","show_items","show_pressure","show_settings","show_saves","show_options"]
# Cards the page owes the player a look at, in commit order (core/game.gd::_card_notice). Display state: filled
# by _submit, opened by ui/card_reveal.gd::open, emptied when the reveal closes or the run is left.
var card_notices: Array=[]
var show_card_reveal=false
var seed_text="20260906"
var card_faces={}
var card_draw_serials={}
var drop_panel: PanelContainer
var drop_targets: Dictionary={}
var drag_hover_key=""
var active_drag: Dictionary={}
var drag_hints: Array=[]
var drag_hidden: Array=[]
var actor_targets={}
var player_pick=false
var player_pick_data={}
var player_picker_panel: PanelContainer
var show_items=false
var selected_item=""
var selected_item_slot=""
var prison_detail=""
var capture_intro_acknowledged=false
var show_pressure=false
var status_filter="all"
var selected_status=""
var route_focus=""
var map_drawings: Dictionary={}
var map_current_room=""
var map_scroll_value=-1
var map_overview=false
var map_auto_travel=false
var map_step_pending=false
var takeover_presenter: Control
var travel_log_scroll=-1
var travel_log_count=0
# docs/spec/seed-identity.md: the map chip only mirrors this deadline; clicking writes the
# clipboard and this display state, never a candidate, the random stream, the save or game.state.
var seed_chip: Button
# Second view of the same copy entry (docs/spec/run-review.md): the run review panel button.
# It owns no timer and no text; only _refresh_seed_chip writes both view texts.
var run_review_copy: Button
var quick_seed_copy: Button
var seed_copied_until=0
const SEED_COPIED_MS=1200
var speech_id=""
var suppressed_hero_speech_id=""
var speech_deadline=0
var speech_group: Control

func _process(_delta: float) -> void:
 if speech_deadline>0 and restraint_show.is_empty() and Time.get_ticks_msec()>=speech_deadline: _dismiss_speech()
 _refresh_seed_chip()
 _queue_takeover_step()
 _expire_manual_pick()
 if not card_notices.is_empty() and not show_card_reveal: CardReveal.open(self)

func _takeover_locked() -> bool:
 return not show_home and view.get("first_turn_control",{}).get("locked",false)

func _takeover_banner() -> void:
 if is_instance_valid(takeover_presenter): takeover_presenter.sync()

func _queue_takeover_step() -> void:
 if is_instance_valid(takeover_presenter): takeover_presenter.advance()

func _dismiss_speech() -> void:
 speech_deadline=0
 if is_instance_valid(speech_group): speech_group.hide()

func _skip_hero_speech(entry: Dictionary) -> void:
 if entry.is_empty(): return
 suppressed_hero_speech_id="hero:"+str(entry.id)
 speech_id=suppressed_hero_speech_id
 _dismiss_speech()

func _speech_visible(id: String) -> bool:
 if speech_id!=id:
  speech_id=id
  speech_deadline=Time.get_ticks_msec()+5000
 return int(restraint_show.speech_left)>0 if not restraint_show.is_empty() else speech_deadline>Time.get_ticks_msec()

# The only writer of battle_regions. A size change that leaves the table equal does not render;
# a changed table re-renders the whole page once (never on a click or submit path).
func _refresh_battle_metrics() -> void:
 var screen=DisplayServer.window_get_current_screen()
 var dp=density_override if density_override>0.0 else BattleMetrics.dp_per_logical(float(DisplayServer.screen_get_size(screen).y),float(DisplayServer.screen_get_dpi(screen)))
 var table=BattleMetrics.regions(get_viewport().get_visible_rect().size,BattleMetrics.tokens(dp))
 battle_metrics_recomputes+=1
 if table==battle_regions: return
 var first=battle_regions.is_empty()
 battle_regions=table
 if not first and is_inside_tree(): render(view)

# The only caller of Palette.use_palette. Runs on phase switches (start, load, restart, home
# character choice) and is a single string comparison otherwise. The theme and page are rebuilt
# only when the merged table actually changes; redraw=false when the caller is already render().
func _apply_character_palette(character_id: String, redraw: bool=true) -> void:
 if character_id==applied_palette: return
 var before=Palette.palette(StringName(applied_palette))
 applied_palette=character_id
 Palette.use_palette(StringName(character_id))
 palette_switches+=1
 if Palette.palette(StringName(character_id))==before: return
 theme=Palette.controls()
 if redraw and is_inside_tree(): render(view)

func _ready() -> void:
 _refresh_battle_metrics()
 get_viewport().size_changed.connect(_refresh_battle_metrics)
 if OS.has_feature("android"): get_tree().quit_on_go_back=false
 touch_input=preload("res://ui/touch_input.gd").new();touch_input.host=self;add_child(touch_input)
 touch_input.selection_changed.connect(_repick_action_tree)
 keyboard_input=preload("res://ui/keyboard_input.gd").new();keyboard_input.host=self;add_child(keyboard_input)
 feedback_report=preload("res://ui/feedback_report.gd").new();feedback_report.host=self;add_child(feedback_report)
 takeover_presenter=preload("res://ui/first_turn_presenter.gd").new();takeover_presenter.host=self;add_child(takeover_presenter)
 get_window().title=str(ProjectSettings.get_setting("application/config/name"))+" v"+UpdateStore.effective_version()
 shop_chatter_rng.randomize()
 display_settings.initialize(get_window(),persistence_enabled)
 if persistence_enabled: display_settings.apply_master_bus()
 localization.set_locale(display_settings.locale)
 localization.locale_changed.connect(func(_language):localization.rewrite_shown(self))
 card_music=preload("res://ui/card_music.gd").new();add_child(card_music)
 card_music.configure(display_settings.card_music_enabled,display_settings.card_music_volume)
 equipment_audio=preload("res://ui/equipment_audio.gd").new();add_child(equipment_audio)
 equipment_audio.configure(display_settings.equipment_sound_enabled,display_settings.equipment_sound_volume)
 hero_voice=preload("res://ui/hero_voice.gd").new();add_child(hero_voice)
 hero_voice.configure(display_settings.hero_voice_enabled,display_settings.hero_voice_volume)
 interaction_audio=preload("res://ui/interaction_audio.gd").new();interaction_audio.host=self;add_child(interaction_audio)
 interaction_audio.configure(display_settings.interaction_audio_enabled,display_settings.interaction_audio_volume)
 theme=Palette.controls()
 preload("res://ui/legacy_import.gd").run_once(self,OS.has_feature("pc"))
 _restore_startup()
 # Startup restore finished: this session proved itself, so a mounted patch stops being on probation.
 if update_store==null and UpdateStore.player_session(): update_store=UpdateStore.new()
 if update_store!=null: update_store.mark_boot_succeeded()
 render(view)
 update_check.host=self
 add_child(update_check)
 update_check.checked.connect(_on_update_checked)
 update_check.download_changed.connect(_on_update_download_changed)
 update_check.download_progress.connect(_on_update_download_progress)
 _start_update_check()

func _save_progress(replace_incompatible: bool=false) -> void:
 if not persistence_enabled or save_suspended or not session_started: return
 var result=saves.write_game(game,replace_incompatible,map_drawings)
 save_failed=not result.ok
 if not result.ok and result.get("code","")=="version": save_suspended=true
 save_notice=result.message if result.ok else result.error

func _restore_startup() -> void:
 if not persistence_enabled: return
 _refresh_save_summaries()
 if saves.has_files("tower") and not save_summaries.tower.available and not save_summaries.tower.get("finished",false):
  save_failed=true;save_suspended=true;save_notice=save_summaries.tower.text

func _return_home() -> void:
 if is_instance_valid(interaction_audio): interaction_audio.stop_all()
 if is_instance_valid(equipment_audio): equipment_audio.stop()
 if is_instance_valid(hero_voice): hero_voice.stop()
 map_auto_travel=false
 if is_instance_valid(enemy_feedback): enemy_feedback.finish()
 if is_instance_valid(battle_feed): battle_feed.clear()
 _clear_impact_feedback()
 _close_drawers();_clear_drop_targets();_clear_player_picker();_hide_term()
 card_notices=[]
 show_home=true;notice=""
 if persistence_enabled: _refresh_save_summaries()
 render(view)

func _home_continue() -> void:
 if session_started and view.demo_finished: return
 if session_started:
  _quick_sl()
 else: _continue_save("tower")

# docs/spec/update-check.md「自动检查」: the deferred start never blocks _ready, and the gate is
# the check node's own decision (factory default, saved preference, player session).
func _start_update_check() -> void:
 if update_check.auto_allowed(): update_check.check.call_deferred()

# A finished check only refreshes the page that shows its result. It never touches Game,
# the saves or the drawers' state beyond rebuilding the panel that displays the answer.
func _on_update_checked(_offer: Dictionary) -> void:
 if show_home: render(view)
 elif show_options: _refresh_drawers()

# docs/spec/update-check.md「主页提示」「主页补丁提示」: the notice is a home-only projection of the
# offer and the download state; the phase comes from UpdateCheck.notice_phase alone, this function
# only builds the nodes of that phase. It lives outside GameHome's title area, so the home layout
# assertions keep their four children.
func _home_update_notice() -> void:
 update_progress_bar=null
 var offer=update_check.offer
 var progress=update_check.download
 var phase=UpdateCheck.notice_phase(offer,progress)
 if phase=="none" or (phase=="ready" and update_notice_dismissed): return
 var patch=offer.get("patch",{}) if offer.get("patch",{}) is Dictionary else {}
 var target=String(progress.get("patch",{}).get("to","")) if phase in ["downloading","ready"] else String(patch.get("to",""))
 var notice=PanelContainer.new()
 notice.name="HomeUpdateNotice"
 notice.set_meta("update_phase",phase)
 notice.add_theme_stylebox_override("panel",Palette.window_frame())
 # Sits above the settings-save strip (100,790): the panel is content-sized, so the anchor
 # leaves room for two text rows plus the button row.
 _place(notice,Rect2(100,650,850,104))
 var box=VBoxContainer.new();box.add_theme_constant_override("separation",4)
 notice.add_child(box)
 var title: Label
 match phase:
  "full":
   var params={"version":String(offer.get("version","")),"size":_update_size_text(offer.get("bytes",0))}
   title=_label(_kept("ui.update.notice.revoked","当前版本已撤回，建议更新到 {version}（约 {size} MB）",params) if offer.get("revoked",false) else _kept("ui.update.notice","发现新版本 {version}（约 {size} MB）",params),18,Palette.color(&"accent.primary"))
  "available":
   title=_label(_kept("ui.update.patch.notice","可更新到 {version}（补丁约 {size} MB）",{"version":target,"size":_update_size_text(patch.get("bytes",0))}),18,Palette.color(&"accent.primary"))
  "downloading":
   title=_label(_kept("ui.update.patch.downloading","正在下载 {version}…",{"version":target}),18,Palette.color(&"accent.primary"))
  "ready":
   title=_label(_kept("ui.update.patch.ready","新版本已就绪，下次启动生效"),18,Palette.color(&"accent.primary"))
  "failed":
   var reason=String(progress.get("reason",""))
   title=_label(_kept("ui.update.patch.failed","更新没有完成：{cause}",{"cause":_update_reason_text(reason)}),18,Palette.color(&"accent.primary"))
   title.name="HomeUpdateReason";title.set_meta("update_reason",reason)
 box.add_child(title)
 var notes=String(offer.get("notes",""))
 if phase in ["full","available"] and not notes.is_empty(): box.add_child(_label(notes.left(200),13,Palette.color(&"text.muted")))
 if phase=="ready" and update_restart_failed:
  var failed=_label(_kept("ui.update.patch.restart_failed","无法自动重启，请手动重新打开游戏"),13,Palette.color(&"state.danger"))
  failed.name="HomeUpdateRestartFailed";box.add_child(failed)
 var row=HBoxContainer.new();row.add_theme_constant_override("separation",12)
 box.add_child(row)
 match phase:
  "full":
   _update_notice_button(row,"HomeUpdateDownload",_kept("ui.update.download","下载新版"),func():_open_update_url(String(offer.get("url",""))),Palette.color(&"accent.focus"))
   # Same address on both links: one button is enough.
   if String(offer.get("url",""))!=String(offer.get("mirror","")):
    _update_notice_button(row,"HomeUpdateMirror",_kept("ui.update.mirror","GitHub 备用"),func():_open_update_url(String(offer.get("mirror",""))),Palette.color(&"text.muted"))
  "available":
   _update_notice_button(row,"HomeUpdateInstall",_kept("ui.update.patch.install","立即更新"),func():update_check.download_patch(patch),Palette.color(&"accent.focus"))
   _update_notice_button(row,"HomeUpdateWeb",_kept("ui.update.patch.web","网页下载"),func():_open_update_url(String(offer.get("url",""))),Palette.color(&"text.muted"))
  "downloading":
   var bar=ProgressBar.new();bar.name="HomeUpdateProgress"
   bar.max_value=maxf(1.0,float(progress.get("patch",{}).get("bytes",0)));bar.value=0
   bar.size_flags_horizontal=Control.SIZE_EXPAND_FILL;bar.size_flags_vertical=Control.SIZE_SHRINK_CENTER
   row.add_child(bar);update_progress_bar=bar
   _update_notice_button(row,"HomeUpdateCancel",_kept("ui.update.patch.cancel","取消"),func():update_check.cancel_download(),Palette.color(&"text.muted"))
  "ready":
   _update_notice_button(row,"HomeUpdateRestart",_kept("ui.update.patch.restart","立即重启"),_restart_for_update,Palette.color(&"accent.focus"))
   _update_notice_button(row,"HomeUpdateLater",_kept("ui.update.patch.later","稍后"),func():update_notice_dismissed=true;render(view),Palette.color(&"text.muted"))
  "failed":
   _update_notice_button(row,"HomeUpdateRetry",_kept("ui.update.patch.retry","重试"),func():update_check.download_patch(patch),Palette.color(&"accent.focus"))
   _update_notice_button(row,"HomeUpdateWeb",_kept("ui.update.patch.web","网页下载"),func():_open_update_url(String(offer.get("url",""))),Palette.color(&"text.muted"))

func _update_notice_button(row: HBoxContainer, node_name: String, text: String, fn: Callable, color: Color) -> void:
 var button=_button(text,fn,color)
 button.name=node_name;button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 button.add_theme_font_size_override("font_size",16);row.add_child(button)

# Megabytes with one decimal, the one size format of the update notices.
static func _update_size_text(bytes) -> String:
 return "%.1f" % (float(bytes)/1048576.0)

# The three redirect failures share one player-facing reason; the stable ID stays on the node meta.
func _update_reason_text(reason: String) -> String:
 var key="redirect" if reason.begins_with("redirect") else reason
 var fallback={"network":"网络连接失败","http":"服务器没有给出文件","size":"文件超过声明大小","hash":"文件校验不符","redirect":"下载地址跳转异常","storage":"无法写入本地文件","cancelled":"已取消"}
 if not fallback.has(key): key="network"
 return _text("ui.update.patch.reason."+key,String(fallback[key]))

# A download state change refreshes the page that shows it, like a finished check. During a run
# neither page is shown, so the change is only recorded and the home page shows it on return.
func _on_update_download_changed(download: Dictionary) -> void:
 if String(download.get("state",""))!="ready": update_restart_failed=false
 if show_home: render(view)
 elif show_options: _refresh_drawers()

# Progress ticks every DOWNLOAD_TICK_SECONDS: only the bar of the current notice changes.
func _on_update_download_progress(received: int, total: int) -> void:
 if not is_instance_valid(update_progress_bar): return
 update_progress_bar.max_value=maxf(1.0,float(total))
 update_progress_bar.value=received

# docs/spec/update-check.md「主页补丁提示」: the single restart entry. Only a ready patch restarts;
# the new process is started before this one quits, and a launcher that returns no process
# keeps this process running with the ready notice and a manual-restart hint.
func _restart_for_update() -> void:
 if String(update_check.download.get("state",""))!="ready": return
 var path=OS.get_executable_path()
 var args=OS.get_cmdline_args()
 var pid=int(process_launcher.call(path,args)) if process_launcher.is_valid() else OS.create_process(path,args)
 if pid>0:
  if quit_request.is_valid(): quit_request.call()
  else: get_tree().quit()
  return
 update_restart_failed=true
 if show_home: render(view)

# docs/spec/update-check.md「跳转」: the single launch entry. The URL comes from the verified
# offer only, and the Callable seam lets a probe record the target instead of a browser.
func _open_update_url(url: String) -> void:
 if not url.begins_with("https://"): return
 if open_url.is_valid(): open_url.call(url);return
 OS.shell_open(url)

# The manual entry ignores the startup switch; check() is the only network entry either way.
func _manual_update_check() -> void:
 update_check.check()
 if show_options: _refresh_drawers()

func _update_status_text() -> String:
 if update_check.busy: return _text("ui.update.checking","正在检查更新…")
 var offer=update_check.offer
 if offer.get("kind","none")=="notice":
  return _text("ui.update.available","发现新版本 {version}。",{"version":String(offer.get("version",""))})
 if offer.get("reason","idle")=="": return _text("ui.update.latest","已是最新版本。")
 return ""

func _refresh_save_summaries() -> void:
 for slot in Game.Snapshot.SLOTS: save_summaries[slot]=saves.summary(slot)

func _open_saves() -> void:
 _refresh_save_summaries();_open_drawer("show_saves")

func _close_drawers() -> void:
 # Closing the reveal drops the notices it showed; closing another drawer leaves the owed ones waiting.
 if show_card_reveal: card_notices=[]
 for field in DRAWERS: set(field,false)

func _open_drawer(field: String, zone: String="deck") -> void:
 if view.phase=="travel": map_auto_travel=false
 var was_open=bool(get(field)) and (field!="show_deck" or deck_zone==zone)
 if field=="show_settings":
  was_open=bool(show_settings) and settings_seed_only==(zone=="seed")
  settings_seed_only=zone=="seed"
 if field=="show_deck": deck_zone=zone
 _close_drawers()
 set(field,not was_open)
 _clear_drop_targets();_clear_player_picker()
 # Opening a drawer closes the body overlay through its only close path.
 if _close_body_overlay(): _refresh_body_details()
 _refresh_drawers()

# One dismiss surface prevents clicks passing through to underlying actions.
func _drawer_shade(rect: Rect2) -> void:
 var dismiss=Button.new()
 dismiss.name="DismissDrawer";dismiss.z_index=228
 var shade=StyleBoxFlat.new();shade.bg_color=Palette.color(&"drawer.shade")
 for state in ["normal","hover","pressed","focus"]: dismiss.add_theme_stylebox_override(state,shade)
 dismiss.pressed.connect(func():_close_drawers();_refresh_drawers())
 _place(dismiss,rect)

func _drawer_shell(title: String, rect: Rect2, tone: Color=Palette.color(&"accent.focus")) -> VBoxContainer:
 _drawer_shade(Rect2(0,0,1600,900) if show_home or show_deck or show_run_review or show_event_selection or show_feedback else Rect2(376,64,1224,836))
 var panel=_panel(rect);panel.z_index=230;panel.name="InformationDrawer"
 var content=VBoxContainer.new();content.add_theme_constant_override("separation",12);panel.add_child(content)
 var heading=HBoxContainer.new();content.add_child(heading)
 heading.add_theme_constant_override("separation",10)
 if rect.size.x>=650:
  var crest=TextureRect.new();crest.texture=preload("res://assets/ui/crest.svg");crest.custom_minimum_size=Vector2(32,32)
  crest.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;crest.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;crest.mouse_filter=Control.MOUSE_FILTER_IGNORE;heading.add_child(crest)
 var label=_label(title,23,tone);label.size_flags_horizontal=Control.SIZE_EXPAND_FILL;heading.add_child(label)
 var close=_button(_kept("ui.common.close","关闭 ×"),func():_close_drawers();_refresh_drawers(),Palette.color(&"text.muted"));close.name="CloseDrawer";heading.add_child(close)
 content.add_child(HSeparator.new())
 return content

var _drawer_key=[]

# Only visible inventory rows and their available commands invalidate an open bag.
func _drawer_presentation_key() -> Array:
 var key=[bool(save_failed),bool(view.get("demo_finished",false)),bool(show_items)]
 if not show_items: return key
 key.append([view.carried_items,view.capacity])
 for item in view.items: key.append([item.id,item.type,item.name,item.uses,item.summary,item.face_requirements])
 for c in TargetQueries.facts(view,"item")+_inventory_potion_actions():
  key.append([TargetQueries.fact_key(c),c.valid,c.reason,c.cost,c.mana,c.risk,c.get("detail","")])
 return key

func _inventory_potion_actions() -> Array:
 if view.phase in ["battle","prepare","rest","prison"]: return []
 return TargetQueries.select(view,"card",{"type":"mana_potion"})

func _menu_drawer() -> void:
 var content=_drawer_shell("游戏菜单",Rect2(1090,78,474,554))
 var save=_button("存档异常 · 查看" if save_failed else "存档 / 继续",_open_saves,Palette.color(&"state.danger") if save_failed else Palette.color(&"accent.focus"))
 save.name="OpenSaves";content.add_child(save)
 var quick=_button("快速SL" if not view.demo_finished else "快速SL · 本局已结束",_quick_sl,Palette.color(&"accent.focus"))
 quick.name="QuickSL";quick.disabled=view.demo_finished
 quick.tooltip_text="回到当前场景开始，恢复初始手牌与资源。";content.add_child(quick)
 var seed_row=HBoxContainer.new();content.add_child(seed_row)
 quick_seed_copy=_button(localization.keep(_quick_seed_copy_text()),func():copy_seed(true),Palette.color(&"accent.focus"))
 quick_seed_copy.name="QuickCopySeed";quick_seed_copy.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 quick_seed_copy.tooltip_text=str(int(view.initial_seed));seed_row.add_child(quick_seed_copy)
 var seeded=_button(_kept("ui.seed.open","种子开局"),func():_open_drawer("show_settings","seed"))
 seeded.name="OpenSeedGame";seed_row.add_child(seeded)
 var log_button=_button("行动日志",func():_open_drawer("show_log"));log_button.name="OpenLog";content.add_child(log_button)
 var restart_button=_button("重开 / 练习",func():_open_drawer("show_settings"));restart_button.name="OpenRestart";content.add_child(restart_button)
 var options=_button(_kept("ui.settings.title","设置"),func():_open_drawer("show_options"));options.name="OpenOptions";content.add_child(options)
 var home=_button("返回主页",_return_home,Palette.color(&"accent.focus"));home.name="ReturnHome";content.add_child(home)

func _drawer_key_hit(key) -> bool:
 if _drawer_key!=key: return false
 if not is_instance_valid(layout): return false
 var live=[]
 for node in layout.find_children("InformationLayer","",true,false):
  if is_instance_valid(node) and node.is_inside_tree(): live.append(node)
 if live.size()!=1: return false
 var layer=live[0]
 var expected=["InformationDrawer","DismissDrawer","CloseDrawer"]
 if show_items:
  if not view.items.is_empty(): expected.append_array(["InventoryList","InventoryCardDetail","DisplayCard_inventory_"+selected_item])
 elif show_menu:
  expected.append_array(["OpenSaves","QuickSL","OpenLog","OpenRestart","OpenOptions","ReturnHome"])
 else:
  return false
 for node_name in expected:
  if _log_live_count(layer,node_name)!=1: return false
 return true

func _refresh_drawer_section() -> void:
 var key=_drawer_presentation_key()
 if _drawer_key_hit(key):
  return
 _ensure_log_layer()
 _unload_log_shell()
 building_drawer=true
 if show_items: _items_drawer()
 else: _menu_drawer()
 building_drawer=false
 _drawer_key=_drawer_presentation_key()

func _open_tutorial(category: String="") -> void:
 tutorial_category=category
 _open_drawer("show_tutorial")

func _encyclopedia_drawer() -> void:
 var content=_drawer_shell("图鉴",Rect2(160,78,1280,748),Palette.color(&"accent.primary"))
 var book=preload("res://ui/encyclopedia.gd").new()
 content.add_child(book);book.setup(self)

func _tutorial_drawer() -> void:
 var content=_drawer_shell("教程书",Rect2(396,78,1168,748),Palette.color(&"accent.primary"))
 var book=preload("res://ui/tutorial_book.gd").new()
 content.add_child(book);book.setup(self,tutorial_category)

func _continue_save(slot: String) -> void:
 var result=saves.read_slot(slot)
 if not result.ok:
  _save_unavailable(result.error);return
 show_saves=false;save_failed=false;save_suspended=false
 save_notice="已恢复场景起点备份。" if result.backup else "已回到最近保存的起点。"
 _resume_snapshot(result.snapshot,result.map_drawings)

func _resume_snapshot(snapshot: Dictionary, drawings: Dictionary={}) -> bool:
 var restored=game.restore_snapshot(snapshot)
 if not restored.ok:
  _save_unavailable(restored.error);return false
 var initial=game.get_view()
 var restored_drawings=drawings.duplicate(true)
 _reset_interface(initial)
 map_drawings=restored_drawings
 render(initial)
 _animate_cards(initial.hand.map(func(card):return {"kind":"draw","uid":card.uid,"type":card.type}),{})
 return true

func _quick_sl() -> void:
 if view.demo_finished: return
 # docs/save-fixed-points.md「域」：恢复不是进度固定点；磁盘仍持有上一次固定点内容。
 _resume_snapshot(game.restart_snapshot(),map_drawings)

func _save_unavailable(message: String) -> void:
 save_notice=message;save_failed=true;save_suspended=true
 _return_home()

func _style(bg: Color=Palette.color(&"surface.bg"), border: Color=Palette.color(&"accent.primary").darkened(0.4), radius: int=8) -> StyleBoxFlat:
 return Palette.surface(bg,border,radius)

func _text(key: String, fallback: String, params: Dictionary={}) -> String:
 return localization.text(key,fallback,params)

# The same text for a builder that translates what it is given (_label, _button, _drawer_shell).
func _kept(key: String, fallback: String, params: Dictionary={}) -> String:
 return localization.kept_text(key,fallback,params)

func _set_language(language: String) -> void:
 if not display_settings.set_locale(language): return
 localization.set_locale(language)
 theme=Palette.controls()
 render(view)

func _language_selector() -> OptionButton:
 var language=OptionButton.new();language.name="LanguageSelection"
 localization.add_item(language,_kept("ui.settings.language.zh_cn","简体中文"))
 localization.add_item(language,_kept("ui.settings.language.en_us","English"))
 localization.add_item(language,_kept("ui.settings.language.ja_jp","日本語"))
 for index in range(localization.LOCALES.size()): language.set_item_metadata(index,localization.LOCALES[index])
 language.select(localization.LOCALES.find(display_settings.locale))
 language.item_selected.connect(func(index):_set_language(language.get_item_metadata(index)))
 return language

func _label(text: String, fs: int=16, color: Color=Palette.color(&"text.body")) -> Label:
 var l=Label.new()
 localization.write(l,&"text",text)
 if OS.has_feature("android"): l.text=l.text.replace("右键","长按")
 l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 l.add_theme_font_size_override("font_size",fs)
 l.add_theme_color_override("font_color",color)
 l.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return l

func _button(text: String, fn: Callable, color: Color=Palette.color(&"accent.primary"), drop_zone: bool=false) -> Button:
 var b=DropTarget.new() if drop_zone else Button.new()
 localization.write(b,&"text",text)
 Palette.style_button(b,color)
 b.add_theme_color_override("font_color",Palette.color(&"text.body"))
 b.add_theme_color_override("font_disabled_color",Palette.color(&"button.disabled_text"))
 b.custom_minimum_size.y=36
 b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
 b.pressed.connect(fn)
 return b

func _place(node: Control, rect: Rect2, parent: Control=null) -> Control:
 var owner=parent if parent!=null else (drawer_layer if building_drawer else layout)
 owner.add_child(node)
 node.position=rect.position
 node.size=rect.size
 return node

func _panel(rect: Rect2, parent: Control=null) -> PanelContainer:
 var p=PanelContainer.new()
 p.add_theme_stylebox_override("panel",Palette.window_frame())
 return _place(p,rect,parent)

func _scroll(parent: Node) -> VBoxContainer:
 var scroll=ScrollContainer.new()
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
 parent.add_child(scroll)
 var box=VBoxContainer.new()
 box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 box.add_theme_constant_override("separation",9)
 scroll.add_child(box)
 return box

func _bar(value: float, maximum: float, color: Color) -> ProgressBar:
 var b=ProgressBar.new()
 b.max_value=maximum
 b.value=value
 b.show_percentage=false
 b.custom_minimum_size.y=8
 var back=StyleBoxFlat.new(); back.bg_color=Palette.color(&"meter.track");back.set_corner_radius_all(3)
 var fill=StyleBoxFlat.new(); fill.bg_color=color
 fill.set_corner_radius_all(3)
 b.add_theme_stylebox_override("background",back)
 b.add_theme_stylebox_override("fill",fill)
 return b

func render(snapshot: Dictionary={}) -> void:
 DragTargets.clear(self)
 _hide_term()
 var left_phase=String(view.get("phase",""))
 view=game.get_view() if snapshot.is_empty() else snapshot
 # The action tree belongs to one scene: another phase folds it and forgets the category.
 if String(view.phase)!=left_phase:
  _set_action_menu(false)
  _set_action_tree_category("","")
 _apply_character_palette(selected_character if show_home else String(view.get("character_id","original")),false)
 if view.phase!="captured": capture_intro_acknowledged=false
 CombatFeedback.sync_feed(self)
 projection_misses=[]
 if is_instance_valid(card_music): card_music.sync_phase(view.phase,show_home)
 if view.phase!="rest_choice" or view.reward_panel.get("enchantments",{}).get("used",false): show_enchantments=false;selected_enchantment=""
 if not view.reward_panel.active or view.battle_rewards.any(func(entry):return entry.category=="card" and entry.claimed): show_reward_cards=false
 if not view.reward_panel.active or view.battle_rewards.any(func(entry):return entry.category=="relic" and entry.claimed): show_reward_relics=false
 if show_event_selection and (view.phase!="event" or event_selection.get("version",-1)!=view.version): show_event_selection=false
 _sync_card_faces()
 var alive=view.enemies.filter(func(e):return not e.gone)
 if not alive.is_empty() and not alive.any(func(e):return e.id==selected_enemy): selected_enemy=alive[0].id
 drawer_layer=null;drawer_base_buttons.clear()
 candidate_buttons.clear(); card_buttons.clear(); body_buttons.clear()
 actor_targets.clear()
 if not is_instance_valid(layout):
  layout=preload("res://ui/shell/game_layout.tscn").instantiate()
  add_child(layout)
 layout.begin_frame(show_home)
 if show_home:
  var home=preload("res://ui/home_screen.gd").new();home.ui=self;home.name="GameHome"
  _place(home,Rect2(0,0,1600,900))
  _refresh_drawers()
  _localize_controls(layout)
  layout.end_frame()
  return
 if view.phase=="battle" and not _takeover_locked() and not show_route and not display_settings.first_battle_tutorial_seen:
  _close_drawers()
  tutorial_category="basics"
  show_tutorial=true
  display_settings.mark_first_battle_tutorial_seen()
 layout.get_node("MoonlitGallery").rest=view.phase in ["rest","rest_choice"]
 _header()
 if view.hogtie_recovery:
  _battle_scene()
  _place(_label("挣脱驷马绳",22,Palette.color(&"accent.primary")),Rect2(760,168,360,40))
  _hand()
 elif view.reward_panel.get("layout","")=="relic_bundle": _rewards()
 elif view.phase=="captured": _capture_screen()
 elif view.demo_exit: _demo_exit_screen()
 elif view.phase in ["inspection","prison_end"] or (view.phase=="pack" and view.prison.get("active",false)): _inspection_screen()
 elif show_route or view.phase in ["map","travel","cleared","pack"]:
  if view.practice: _practice_screen()
  else: _route_screen()
 elif view.phase in ["treasure","departure"]:
  _rewards()
 elif view.phase=="shop":
  _service_screen()
 elif view.phase=="event":
  if view.reward_panel.active and (view.room_event.report=="" or event_read_page==view.room_event.page_id): _rewards()
  else: _event_screen()
 else:
  _battle_scene()
  if not view.card_chain.is_empty(): _chain_screen()
  elif view.reward_panel.active: _rewards()
  else:
   if not _selecting_hand(): _fixed_actions()
   _hand()
 if view.phase=="shop" and not show_route:
  if shop_sidebar_open: _bottom_controls(false)
  # The shop page owns the rects of its flask capsule and edge toggle (ui/shop_screen.gd).
  var shop_origin=_shop_origin()
  preload("res://ui/mana_flask.gd").build(self,Rect2(shop_origin+ShopScreen.FLASK_CAPSULE.position,ShopScreen.FLASK_CAPSULE.size))
  var toggle=_button("‹" if shop_sidebar_open else "›",func():
   shop_sidebar_open=not shop_sidebar_open
   if not shop_sidebar_open: show_body=false
   render(view),Palette.color(&"accent.primary"))
  toggle.name="ShopSidebarToggle";toggle.z_index=BATTLE_FILTER_TOP_Z-1
  toggle.tooltip_text="收起身体与状态" if shop_sidebar_open else "展开身体与状态"
  _place(toggle,Rect2(shop_origin+ShopScreen.SIDEBAR_TOGGLE.position,ShopScreen.SIDEBAR_TOGGLE.size))
  # Last, so the flask keys and the toggle go under the dim layer like the rest of the page: the pointer
  # follows sibling order, and the layer lowers only what stands when it is synced. The body key also
  # works with the column folded away.
  if shop_sidebar_open: _body_drawer()
  elif show_body: _body_overlay_sync()
 elif _has_body_layer():
  _bottom_controls()
  _body_drawer()
 if not show_route and view.phase in ["battle","prepare","rest","prison","event","shop","treasure"]: _feedback_entry()
 _npc_speech_bubble()
 if player_pick: _player_picker()
 if selected_card!="" and not _selecting_hand(): DragTargets.focus_bodies(self,{"card_uid":selected_card,"free":card_faces.get(selected_card,false),"version":view.version})
 _refresh_drawers()
 if view.phase=="shop" and not show_route: ShopScreen.payment_overlay(self)
 if notice!="" and actor_targets.has("hero"):
  _refresh_notice_section()
 _takeover_banner()
 _sync_drag_versions()
 layout.end_frame()
 if is_instance_valid(keyboard_input): keyboard_input.refresh_hints.call_deferred()
 _localize_controls(layout)

const PRESENT_SECTIONS: Array[String]=["header","relics","hand","actions","posture","resources","show_log","body_bar","body_details","pickers","speech","notice","drawers","page","scene_instances"]
# 需求声明（K5 真源 1，plan §3 F 批；修复批 G2 分表；docs/spec/fact-table-dependencies.md「需求声明」）：
# 节 → 组集合的字面表。本表是**需求声明**不是读集名册：每节行＝该节实际读集
# （tests/architecture_cases.gd::SECTION_READ_SETS 冻结域）中需要本表声明来承载投影的组，默认排除两类——
# ① 投影承接组（core/command_registry.gd::VIEW_FACT_GROUPS，core/game_view.gd::build 跨组消费点已载，
# 恒在需求闭包 scope 内，声明与否不改变裁剪结果）；② 全屏 page 域组（page 渲染走完整谓词全组回落，
# 局部声明不承载）。逐节差集的登记理由冻结在 tests/architecture_cases.gd::F_DEMAND_EXCLUSIONS
# （理由=VIEW ⇒ 组 ∈ VIEW_FACT_GROUPS；理由=page ⇒ 节=page），判据＝demand_declarations_are_total。
# 声明域＝任何可显示的节（含节键读），不按"哪些抽屉正开着"取值——视图在两次投影之间被保留，
# 期间用户可开抽屉／看身体详情／开路线，这些都从同一份 display_facts 取数（design.md §K5 ④）。
# core 不读本表（词汇表分工：UI 声明要哪些组，core 声明组由谁产）。
#  逐节依据（节体与节键内的 TargetQueries 组字面；外部 ui 文件的包装读取见
#  tests/architecture_cases.gd::SECTION_READ_SETS 的声明注释）：
#   header／show_log／body_bar／pickers／speech／notice 的键与节体只读 View 键，不读事实
#   （body_bar 的拖放候选读 card，属承接组，不声明）；
#   relics——_relic_row 与 _relic_presentation_key（O-7）按 relic id 取 relic_discharge／relic_toggle 候选；
#   hand——_hand_choice 取 card 组（承接组，不声明）；手牌可用性由 View 的 hand[].availability 承载；
#   actions——行动栏与节键读 attack／pressure；
#   posture——姿态／墙面控制与节键读 posture（承接组）／wall_move（声明）；
#   resources——节键读 flow（承接组）／flask／surrender；_build_turn_keys 读 flow／surrender，_build_resource_bar 经 ui/mana_flask.gd::build 读 flask；
#   body_details——身体详情与节键读 manual／attack／card（后两者属承接组或已声明），_body_details 另读 retain；
#   drawers——道具／挂钩／角色状态抽屉读 item（承接组，pack 开抽屉由 _submit_opens 的 open_items 分支承载）
#           ／hook／status_toggle，装备条读 manual（承接组）；
#   page——渲染页分支读 prison／item／flow／route／chain／demo_exit：全屏页走完整谓词全组回落，
#          声明行不承载（page 行收窄为空；商店／事件等外屏同路径取全组）；
#   scene_instances——敌人落点的攻击候选读 attack，状态条读 status_toggle。
const PRESENT_DEMAND={
 "header":[],
 "relics":["relic"],
 "hand":[],
 "actions":["attack","pressure"],
 "posture":["wall_move"],
 "resources":["surrender","flask"],
 "show_log":[],
 "body_bar":[],
 "body_details":["attack","hook","retain"],
 "pickers":[],
 "speech":[],
 "notice":[],
 "drawers":["status_toggle"],
 "page":["hook"],
 "scene_instances":["attack","status_toggle"],
}
# 退化情形的字面表（K5 真源 3／§K5 ③）：PHASE_OPEN_DEMAND 只在 result.ok==false（失败结果不带 phase／
# overloaded 两键，精确开合不可得）时作保守兜底——state 未变、无节新开／关，按表多算不改变呈现。
# 键＝提交前 View 的相位；值＝该相位可能开着／新开的节所需的组。期望侧冻结在
# tests/architecture_cases.gd::demand_declarations_are_total。
const PHASE_OPEN_DEMAND={
 "battle":["attack","pressure"],
 "prepare":["attack","pressure"],
 "rest":["hook"],
 "prison":["item","prison"],
 "pack":["item"],
 "map":["route"],
 "travel":["route"],
 "reward":["reward"],
 "rest_choice":["rest_service"],
 "shop":["service","service_flow","service_refresh","service_release","service_remove"],
 "treasure":["service"],
 "event":["event"],
 "captured":["item","prison"],
 "inspection":["item","prison"],
 "departure":["reward"],
 "cleared":["demo_exit"],
 "prison_end":[],
}
# Declared present adjacency; guarded by
# tests/architecture_cases.gd::present_adjacency_graph_is_pinned (three checks: a declared
# edge must have a direct call in its parent body; a table symbol a registered parent calls
# directly must be declared; no dead entry - no phantom symbol, no unreachable row).
# Membership rule (the guard's premise):
#  - Entering the table: stable symbols of the present pipeline - the section routines and
#    their presentation-key routines, the stage/resource/enemy/drawer section routines in
#    `ui/main.gd`, plus the external parents declared below (`header.configure`,
#    `layout.body_sidebar`, `layout.hero_portrait`, `configure_enemy`,
#    `EquipmentPortrait.configure`). Each symbol must be a declared function in its owning
#    file; a rename or deletion on either side must be done in the same batch as this table.
#  - Every symbol named anywhere in the table must have its own row: a symbol that appears only
#    as a child (e.g. a leaf) is a missing row, `"symbol":[...]` or `"symbol":[]` required.
#  - Every edge is a direct call inside the parent body (including calls inside lambdas and
#    chained `….child(`); all direct calls a registered parent makes to table symbols must be
#    registered, and a symbol no registered parent calls directly is a dead entry.
#  - Boundary leaves (declared with no children and never expanded): the external symbols
#    `layout.hero_portrait`, `layout.body_sidebar`, `configure_enemy` and
#    `EquipmentPortrait.configure`, `CardFace.separate_keywords` and, in this file, leaves
#    that truly call no table symbol (e.g. `_place`). External symbols resolve in their owning
#    file; of them only `header.configure` declares a child, so it is the only external body
#    read for edge checking (`header.configure -> header._presentation_key`).
#  - Shared hand helpers `_label` and `_place` are admitted; all registered callers must
#    declare their direct edges to them. Other construction helpers (`_panel`/`_button`/
#    `_style`/`_bar`/`_scroll`/`_text`), frame chrome (`layout.begin_frame`/
#    `layout.end_frame`/`_localize_controls`), and domain routines reached only by
#    unregistered parents remain outside the table.
#  - Completeness floor (tests/architecture_cases.gd::present_adjacency_rows_are_complete /
#    present_section_dispatch_is_total / present_pipeline_routines_are_registered /
#    present_full_render_fallback_is_pinned / present_adjacency_symbol_floor_is_pinned):
#    every symbol anywhere in this table has its own row; every section in PRESENT_SECTIONS
#    except `page` has exactly one dispatch arm in the present dispatcher and each arm target is
#    declared on the `present` row; every ui/main.gd routine whose name matches a pipeline shape
#    is a table row reachable from `present`; `present` declares and directly calls both
#    `_present_needs_full_render` and `render`; the symbol count (keys and children) stays at
#    or above the frozen floor. Pipeline naming shapes (the mechanical source is the constants
#    in architecture_cases.gd; this list is the prose description): section rebuild
#    `_refresh_*_section`, present sync `_sync_*`, build entry `_build_*`, section key
#    `*_presentation_key`, section key-hit probe `_*_key_hit`, section unload
#    `_unload_*_section`, section full-fallback predicate `_*_need_full`, and the exact names
#    `render` and `_present_needs_full_render`. Arbitrarily named helpers that match no shape
#    (e.g. `_apply_new_stage`), externally named screen/drawer builders, and external symbol
#    internals remain the reviewer's responsibility. These structural checks do not prove the
#    call order or the read sets; read sets stay pinned by
#    tests/architecture_cases.gd::section_read_sets_are_pinned.
# Declared present adjacency (direct calls, stable symbols only): present routes to
# _present_needs_full_render (predicate), render (full fallback), header.configure
# (["header"] local), _relic_row (["relics"] local), _hand (["hand"] local; it also
# calls _sync_card_faces, the one routine that moves a new draw's face into card_faces
# for both render and this section, then runs the fixed order _hand_presentation_key /
# _hand_key_hit / _hand_row_plan / _hand_reset_row / _hand_apply_card /
# _hand_release_card / _hand_mount_card / _hand_place_row: key first, per-card values,
# member add/remove (removal first), geometry last), _build_action_rail (["actions"] local),
# _refresh_posture_section (["posture"]
# local), _refresh_resource_section (["resources"] local; it also calls
# _sync_hero_stage_meters, the one routine that builds and updates the portrait-column
# pleasure and capture rows, the capture drop target, the hero-stage mana meter and
# the casting-chance label), _refresh_log_section
# (["show_log"] local), _refresh_body_details_section (["body_details"] local),
# _refresh_picker_section (["pickers"] local), _refresh_speech_section (["speech"]
# local), _refresh_notice_section (["notice"] local), _refresh_drawer_section
# (["drawers"] local), _refresh_scene_instances_section (["scene_instances"]
# local; calls layout.hero_portrait, existing-group configure_enemy,
# _status_strip per owner, _sync_enemy_stage for each living enemy,
# _release_enemy_stage for each gone one, _enemy_row / _place_enemy_row for the
# row order and geometry, and EquipmentPortrait.configure) and
# layout.body_sidebar (["body_bar"] local).
# header.configure reads header._presentation_key; _relic_row reads
# _relic_presentation_key, _hand reads _hand_presentation_key,
# _build_action_rail reads _action_presentation_key, _refresh_posture_section /
# _posture_controls read _posture_presentation_key, _refresh_resource_section
# reads _resource_presentation_key, _refresh_log_section / _log_drawer read
# _log_presentation_key, _refresh_body_details_section / _body_details read
# _body_details_presentation_key, _refresh_picker_section / _hand_target_picker
# read _picker_presentation_key, _refresh_speech_section / _speech_bubble
# read _speech_presentation_key, _refresh_notice_section reads
# _notice_presentation_key then _show_term in this file (hit early-return,
# miss _hide_term then rebuild then save), and _refresh_drawer_section reads
# _drawer_presentation_key (hit early-return, miss unload shells then rebuild
# then save) then rebuilds the open drawer through _menu_drawer / _items_drawer.
# _present_needs_full_render probes GameHeader existence for header,
# view.pressure.overloaded only for ["hand"], non-battle /
# _selecting_hand / card_chain / reward_panel.active only for ["actions"],
# non-battle / show_route only for ["posture"] and ["resources"],
# not show_log / show_home only for ["show_log"], _selecting_hand /
# closed details / non-battle / pending_retain only for
# ["body_details"], not _selecting_hand only for ["pickers"], empty speech /
# show_home / show_route / non-battle / takeover lock / suppressed hero id /
# nonempty npc_speech only for ["speech"], empty notice / missing or
# invalid hero / show_home / show_route / non-battle / touch finger with
# details blocked only for ["notice"], neither show_menu nor show_items / show_home /
# show_route / non-battle / other DRAWERS only for ["drawers"], and
# show_home / show_route / non-battle / missing hero, body portrait, or
# living enemy group only for ["scene_instances"]. `layout.body_sidebar`,
# `layout.hero_portrait`, `configure_enemy` and `EquipmentPortrait.configure` are external
# boundary leaves; registered local helpers expand their direct calls to
# other table symbols, including shared hand primitives. `render` re-enters shared sections.
# present does not call _bottom_controls, _posture_controls,
# mana_flask.build, _refresh_drawers, _open_drawer, _close_drawers,
# _drawer_shell, _body_drawer, _refresh_body_details,
# _action_row, _card_target, release_details,
# _player_picker, _clear_player_picker, open_hand_selection,
# _npc_speech_bubble, _skip_hero_speech, _battle_scene, layout.enemy_group,
# _shop_chatter,
# _dismiss_speech, _speech_visible, _show_term, _drag_rejection,
# _card_tooltip, or _takeover_banner. Through `_restraint_frames` it reaches only the pure
# ordering helpers of quick_release_bar (`_ordered_equipment`, `release_standing`; no fact reads).
const PRESENT_ADJACENCY={
 "present":["_present_needs_full_render","render","header.configure","_relic_row","_hand","_build_action_rail","_refresh_posture_section","_refresh_resource_section","_refresh_log_section","_refresh_body_details_section","_refresh_picker_section","_refresh_speech_section","_refresh_notice_section","_refresh_drawer_section","_refresh_scene_instances_section","_sync_drag_versions","layout.body_sidebar","_hide_term"],
 "_present_needs_full_render":["_scene_instances_need_full","_selecting_hand"],
 "_scene_instances_need_full":[],
 "_refresh_scene_instances_section":["layout.hero_portrait","_place_enemy_row","_enemy_row","configure_enemy","_status_strip","_sync_enemy_stage","_release_enemy_stage","EquipmentPortrait.configure"],
 "_enemy_row":[],
 "_place_enemy_row":[],
 "_sync_enemy_stage":["_sync_enemy_select","_sync_enemy_intent_icons","_enemy_hp_text","_label","_place"],
 "_enemy_hp_text":[],
 "_sync_enemy_select":["_configure_enemy_drop","_place"],
 "_sync_enemy_intent_icons":["_intent_icon_rect","_unload_stage_node","_place"],
 "_intent_icon_rect":[],
 "_release_enemy_stage":[],
 "_unload_stage_node":[],
 "_configure_enemy_drop":["_attack_drop_candidate"],
 "_attack_drop_candidate":[],
 "_status_strip":["_status_control","_unload_resource_direct","_place"],
 "_status_control":["_label","_place","_hide_term"],
 "layout.hero_portrait":[],
 "configure_enemy":[],
 "EquipmentPortrait.configure":[],
 "header.configure":["header._presentation_key"],
 "header._presentation_key":[],
 "_relic_row":["_relic_presentation_key","_place","_hide_term"],
 "_relic_presentation_key":[],
 "_hand":["_sync_card_faces","_hand_presentation_key","_hand_key_hit","_hand_row_plan","_hand_reset_row","_hand_apply_card","_hand_release_card","_hand_mount_card","_hand_place_row"],
 "_hand_row_plan":["_hand_card_data","_hand_node_counts"],
 "_hand_reset_row":["_unload_hand_section","_climax_narration","_label","_place"],
 "_unload_hand_section":["_hand_release_card"],
 "_hand_release_card":[],
 "_hand_mount_card":["_hand_card_data","_hand_card_key","_hand_face_slice","_hand_apply_card","_card","_activate_card"],
 "_hand_apply_card":["_hand_face_slice","_selecting_hand","_hand_choice","display_key","_refresh_card_face"],
 "_hand_card_key":["card_entry","_hand_availability_slice","_selecting_hand","_hand_choice"],
 "_hand_card_data":["card_entry"],
 "_hand_node_counts":[],
 "_hand_key_hit":["_hand_node_counts"],
 "_hand_face_slice":["CardFace.separate_keywords"],
 "_hand_place_row":[],
 "_card":["_place","_label","_refresh_card_face","_hand_apply_card","_clear_player_picker","_clear_drop_targets","_refresh_body_details","_ignore_mouse","_card_tooltip","_hide_term","_selecting_hand"],
 "_refresh_card_face":["_hand_face_slice","_ignore_mouse","_card_tooltip"],
 "_ignore_mouse":[],
 "_card_tooltip":["_show_term","_hide_term"],
 "_sync_card_faces":[],
 "_sync_drag_versions":[],
 "_hand_presentation_key":["_hand_card_key","_body_overlay_mode"],
 "_build_action_rail":["_action_presentation_key","_action_key_hit","_attack_rows","_action_leaves","_refresh_posture_section","_place"],
 "_action_presentation_key":["_attack_rows"],
 "_attack_rows":[],
 "_action_leaves":["_attack_rows"],
 "_action_key_hit":[],
 "_refresh_posture_section":["_posture_presentation_key","_posture_key_hit","_posture_controls"],
 "_posture_controls":["_posture_presentation_key","_posture_leaves","_wall_leaves"],
 "_posture_leaves":["display_key"],
 "_wall_leaves":[],
 "_posture_presentation_key":[],
 "_posture_key_hit":["display_key"],
 "_refresh_resource_section":["_resource_presentation_key","_resource_key_hit","_resource_controls_stand","_unload_resource_section","_build_resource_bar","_sync_hero_stage_meters"],
 "_build_resource_bar":["_resource_presentation_key","_guard_bind_drop_target","_resource_meter","_show_mana","_build_energy_and_piles","_build_turn_keys","_label","_place"],
 "_build_energy_and_piles":["_bottom_key","_write_key","_label","_place"],
 "_build_turn_keys":["_bottom_key","_write_key","_write_surrender","_unload_resource_direct","_place","display_key"],
 "_bottom_key":["_place"],
 "_write_key":[],
 "_write_surrender":["_write_key"],
 "_show_mana":["_mark_temporary_mana","_mana_text"],
 "_mark_temporary_mana":[],
 "_mana_text":["_mana_parts"],
 "_mana_parts":[],
 "_resource_presentation_key":[],
 "_resource_controls_stand":[],
 "_resource_key_hit":["_resource_controls_stand","display_key"],
 "_unload_resource_section":["_unload_resource_direct"],
 "_sync_hero_stage_meters":["_stage_control","_resource_meter","_sync_stage_meter","_meter_value_text","_show_mana","_guard_bind_drop_target","_unload_resource_direct","_hero_casting_text","_label","_place"],
 "_sync_stage_meter":["_stage_control","_resource_meter","_meter_value_text"],
 "_hero_casting_text":[],
 "_meter_value_text":["_mana_text"],
 "_stage_control":[],
 "_resource_meter":["_meter_value_text","_label","_place"],
 "_guard_bind_drop_target":["_actor_drop_area"],
 "_actor_drop_area":["_place"],
 "_unload_resource_direct":[],
 "_refresh_log_section":["_log_presentation_key","_log_key_hit","_log_drawer"],
 "_log_drawer":["_log_presentation_key","_label"],
 "_log_presentation_key":[],
 "_log_key_hit":[],
 "_refresh_body_details_section":["_body_details_presentation_key","_body_details_key_hit","_body_details","_selecting_hand","_body_overlay_sync","_body_overlay_mode"],
 "_body_details":["_body_details_presentation_key","render","_label","_body_overlay_mode","_retain_bar","_body_card_column"],
 "_body_details_presentation_key":["_body_overlay_mode","_body_overlay_region","_restraint_frames","_restraint_source","_restraint_plate"],
 "_body_details_key_hit":[],
 "_body_overlay_sync":["_body_overlay_mode","_body_overlay_region","_register_body_buttons","_battle_filter_sync","_restraint_source","_restraint_frames","_restraint_avoid_rects","_set_restraint_focus","_set_restraint_pinned","_restraint_plate","_see_body_regions","_ordered_body_regions"],
 "_restraint_avoid_rects":[],
 "_set_restraint_focus":[],
 "_set_restraint_pinned":[],
 "_restraint_plate":["_ordered_body_regions"],
 "_see_body_regions":[],
 "_body_overlay_mode":["_selecting_hand","_restraint_offers","_restraint_source"],
 "_battle_filter_sync":["_body_overlay_mode","_restraint_source","_restraint_mixed_targets","_stage_control"],
 "_restraint_mixed_targets":[],
 "_restraint_source":["_restraint_offers"],
 "_restraint_offers":[],
 "_restraint_frames":["_restraint_offers","_restraint_frame"],
 "_restraint_frame":[],
 "_body_overlay_region":["_body_region_for","_ordered_body_regions"],
 "_body_region_for":[],
 "_ordered_body_regions":[],
 "_register_body_buttons":[],
 "_retain_bar":["_label"],
 "_body_card_column":["render"],
 "_refresh_picker_section":["_picker_presentation_key","_picker_key_hit","_hand_target_picker"],
 "_hand_target_picker":["_picker_presentation_key","render","_label","_clear_player_picker"],
 "_picker_presentation_key":[],
 "_picker_key_hit":[],
 "_refresh_speech_section":["_speech_presentation_key","_speech_key_hit","_speech_bubble"],
 "_speech_bubble":["_speech_presentation_key","_ignore_mouse","_label","_place"],
 "_speech_presentation_key":[],
 "_speech_key_hit":[],
 "_refresh_notice_section":["_notice_presentation_key","_notice_key_hit","_show_term","_hide_term"],
 "_notice_presentation_key":[],
 "_notice_key_hit":[],
 "_show_term":["_ignore_mouse","_label","_term_body","_hide_term"],
 "_term_body":["_label"],
 "_refresh_drawer_section":["_drawer_presentation_key","_drawer_key_hit","_menu_drawer","_items_drawer"],
 "_menu_drawer":[],
 "_items_drawer":["_label","_inventory_potion_actions"],
 "_drawer_presentation_key":["_inventory_potion_actions"],
 "_inventory_potion_actions":[],
 "_drawer_key_hit":[],
 "layout.body_sidebar":[],
 "render":["_hand","_body_overlay_sync","_refresh_notice_section","_sync_card_faces","_sync_drag_versions","_place","_selecting_hand","_hide_term"],
 "_climax_narration":["_label"],
 "_label":[],
 "_place":[],
 "_activate_card":["render","_selecting_hand"],
 "_selecting_hand":[],
 "_hand_choice":[],
 "display_key":[],
 "card_entry":[],
 "_hand_availability_slice":[],
 "CardFace.separate_keywords":[],
 "_clear_player_picker":[],
 "_clear_drop_targets":["_hide_term"],
 "_refresh_body_details":["_body_details","_selecting_hand","_body_overlay_sync","_body_overlay_mode"],
 "_hide_term":[],
}

func present(dirty: Array=["*"], snapshot: Dictionary={}) -> void:
 var next=view if snapshot.is_empty() else snapshot
 if _present_needs_full_render(dirty,next):
  render(next)
  return
 DragTargets.clear(self)
 if dirty.size()!=1 or String(dirty[0])!="notice":
  _hide_term()
 if not snapshot.is_empty(): view=snapshot
 CombatFeedback.sync_feed(self)
 for section in PRESENT_SECTIONS:
  if not dirty.has(section): continue
  if section=="header":
   layout.get_node("GameHeader").configure(self)
  elif section=="relics":
   _relic_row()
  elif section=="hand":
   _hand()
  elif section=="actions":
   _build_action_rail()
  elif section=="posture":
   _refresh_posture_section()
  elif section=="resources":
   _refresh_resource_section()
  elif section=="show_log":
   _refresh_log_section()
  elif section=="body_details":
   _refresh_body_details_section()
  elif section=="pickers":
   _refresh_picker_section()
  elif section=="speech":
   _refresh_speech_section()
  elif section=="notice":
   _refresh_notice_section()
  elif section=="drawers":
   _refresh_drawer_section()
  elif section=="scene_instances":
   _refresh_scene_instances_section()
  elif section=="body_bar":
   layout.body_sidebar(self)
 _raise_action_tree()
 _sync_drag_versions()
 layout.end_frame()
 if is_instance_valid(keyboard_input): keyboard_input.refresh_hints.call_deferred()
 _localize_controls(layout)

func _present_needs_full_render(dirty: Array, source: Dictionary={}) -> bool:
 var next=view if source.is_empty() else source
 if not is_instance_valid(layout) or next.is_empty() or dirty.is_empty():
  return true
 for value in dirty:
  var section=String(value)
  if section=="*" or section=="page" or not PRESENT_SECTIONS.has(section):
   return true
  if section=="hand":
   if bool(next.pressure.overloaded): return true
  if section=="header":
   if not is_instance_valid(layout.get_node_or_null("GameHeader")): return true
  if section=="actions":
   if String(next.phase)!="battle" or _selecting_hand() or not next.card_chain.is_empty() or bool(next.reward_panel.active): return true
  if section=="posture":
   if String(next.phase)!="battle" or show_route: return true
  if section=="resources":
   if String(next.phase)!="battle" or show_route: return true
  if section=="show_log":
   if not show_log or show_home: return true
  if section=="body_details":
   if _selecting_hand() or not show_body or player_pick or String(next.phase)!="battle" or bool(next.pending_retain): return true
  if section=="pickers":
   if not _selecting_hand(): return true
  if section=="speech":
   var speech=next.get("speech",{})
   if speech.is_empty() or show_home or show_route or String(next.phase)!="battle" or bool(next.get("first_turn_control",{}).get("locked",false)) or suppressed_hero_speech_id=="hero:"+str(speech.get("id","")) or not next.get("npc_speech",{}).is_empty(): return true
  if section=="notice":
   if notice=="" or not actor_targets.has("hero") or not is_instance_valid(actor_targets.hero) or not actor_targets.hero.is_inside_tree() or show_home or show_route or String(next.phase)!="battle" or (is_instance_valid(touch_input) and touch_input.finger>=0 and not touch_input.details_allowed): return true
  if section=="drawers":
   if not (show_menu or show_items) or show_home or show_route or String(next.phase)!="battle" or DRAWERS.any(func(field):return field not in ["show_menu","show_items"] and bool(get(field))): return true
  if section=="scene_instances":
   if _scene_instances_need_full(next): return true
 return false

func _scene_instances_need_full(source: Dictionary) -> bool:
 if show_home or show_route or String(source.get("phase",""))!="battle":
  return true
 if not is_instance_valid(layout.hero) or not layout.hero.is_inside_tree():
  return true
 if not is_instance_valid(layout.body) or not layout.body.is_inside_tree() or layout.body.get_node_or_null("Canvas/EquipmentPortrait")==null:
  return true
 for e in source.get("enemies",[]):
  if bool(e.get("gone",false)): continue
  var group=layout.enemies.get(e.get("id",""))
  if not is_instance_valid(group) or group.get_child_count()<1: return true
 return false

func _refresh_scene_instances_section() -> void:
 var fixed=EquipmentPortrait.uses_fixed_portrait(view,display_settings.fixed_hero_portrait)
 layout.hero_portrait(view,fixed,HERO_STAGE_RECT)
 _status_strip("hero",HERO_STATUS_RECT,null,true)
 _place_enemy_row(_enemy_row())
 for e in view.get("enemies",[]):
  var id=String(e.get("id",""))
  var group=layout.enemies.get(id)
  if not is_instance_valid(group): continue
  if bool(e.get("gone",false)):
   _release_enemy_stage(id)
   continue
  group.get_child(0).configure_enemy(e,display_settings)
  _status_strip(id,ENEMY_STATUS_RECT,group)
  _sync_enemy_stage(e,group)
 layout.body.get_node("Canvas/EquipmentPortrait").configure(view,fixed)

func _release_candidate_controls(root: Control) -> void:
 for key in candidate_buttons.keys():
  var button=candidate_buttons[key]
  if not is_instance_valid(button) or root.is_ancestor_of(button):
   candidate_buttons.erase(key)
   var previous=drawer_base_buttons.get(key)
   if is_instance_valid(previous) and previous.is_inside_tree(): candidate_buttons[key]=previous

# Information panels own only their overlay. Keep the scene, hand, focus and map alive.
func _refresh_drawers() -> void:
 interaction_audio.sync_windows(DRAWERS.filter(func(field):return bool(get(field))))
 _hide_term()
 if is_instance_valid(drawer_layer):
  _release_candidate_controls(drawer_layer)
  drawer_layer.hide();layout.remove_child(drawer_layer);drawer_layer.queue_free()
 drawer_base_buttons=candidate_buttons.duplicate()
 drawer_layer=Control.new();drawer_layer.name="InformationLayer"
 drawer_layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
 layout.add_child(drawer_layer)
 drawer_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 building_drawer=true
 if show_feedback: feedback_report.build(_drawer_shell("问题与建议",Rect2(270,74,1060,752),Palette.color(&"accent.focus")))
 if show_home:
  if show_encyclopedia: _encyclopedia_drawer()
  if show_tutorial: _tutorial_drawer()
  if show_settings: _settings_drawer()
  if show_options: _options_drawer()
  if show_saves: _save_drawer()
 else:
  if show_log: _log_drawer()
  if show_deck: _deck_drawer()
  if show_run_review: RunReview.drawer(self)
  if show_event_selection: EventScreen.drawer(self)
  if show_card_reveal: CardReveal.drawer(self)
  if show_items: _items_drawer()
  if show_pressure: _pressure_drawer()
  if show_settings: _settings_drawer()
  if show_saves: _save_drawer()
  if show_menu: _menu_drawer()
  if show_encyclopedia: _encyclopedia_drawer()
  if show_tutorial: _tutorial_drawer()
  if show_options: _options_drawer()
  if show_shop_service and view.phase=="shop":
   var title={"release":"拘束解除","remove":"删牌服务","discard":"整理道具"}[shop_service_mode]
   ShopScreen.services(self,_drawer_shell(title,Rect2(450,150,805,600),Palette.color(&"accent.primary")))
 building_drawer=false
 _drawer_key=_drawer_presentation_key()
 _localize_controls(drawer_layer)
 _raise_action_tree()

func _localize_controls(root: Node) -> void:
 if localization.locale==localization.DEFAULT_LOCALE or not is_instance_valid(root): return
 for node in root.find_children("*","Control",true,false): localization.translate_control(node)

func _header() -> void:
 var header=preload("res://ui/shell/header.tscn").instantiate()
 _place(header,Rect2(0,0,1600,62))
 header.configure(self)
 _relic_row()

var _relic_key=[]

func _relic_presentation_key() -> Array:
 # O-7（F 批收口，C-F-2 无例外文本）：节键必须覆盖本节重建读取的 relic 组——_relic_row 按 relic id
 # 取 relic_discharge／relic_toggle 候选行，行面（key／valid／reason）变化而 view.relics 未变时旧键会
 # 命中、条带接线陈旧。读法沿用同一组查询入口（TargetQueries.find），不新开接口；键仍只读当次
 # View＋本地态（节键语义不变）。
 var rows=[]
 var choices=[]
 for relic in view.relics:
  var counter=relic.counter.duplicate(true) if relic.counter is Dictionary else relic.counter
  rows.append([String(relic.id),String(relic.name),String(relic.detail),counter,String(relic.current),relic.rarity])
  var choice=TargetQueries.find(view,"relic",{"kind":"relic_discharge","relic":relic.id})
  if choice.is_empty(): choice=TargetQueries.find(view,"relic",{"kind":"relic_toggle","relic":relic.id})
  choices.append([] if choice.is_empty() else [TargetQueries.fact_key(choice),bool(choice.valid),String(choice.reason)])
 return [rows,choices,String(localization.locale)]

func _relic_row() -> void:
 var key=_relic_presentation_key()
 var strips=[]
 if is_instance_valid(layout): strips=layout.find_children("RelicStrip","",true,false)
 if _relic_key==key and strips.size()==(0 if view.relics.is_empty() else 1):
  return
 var host: Control=null
 var host_rect=Rect2(405,78,1013,56)
 var host_min_size=Vector2.ZERO
 var host_h=Control.SIZE_FILL
 var host_v=Control.SIZE_FILL
 var host_index=0
 for existing in strips:
  if not is_instance_valid(existing): continue
  if host==null and existing.get_parent() is Control:
   host=existing.get_parent()
   host_index=existing.get_index()
   host_rect=Rect2(existing.position,existing.size)
   host_min_size=existing.custom_minimum_size
   host_h=existing.size_flags_horizontal
   host_v=existing.size_flags_vertical
  var owner=existing.get_parent()
  if owner!=null: owner.remove_child(existing)
  existing.queue_free()
 if view.relics.is_empty():
  _relic_key=key
  return
 var strip=ScrollContainer.new();strip.name="RelicStrip"
 strip.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 strip.mouse_filter=Control.MOUSE_FILTER_IGNORE
 if is_instance_valid(host):
  _place(strip,host_rect,host)
  host.move_child(strip,host_index)
  strip.custom_minimum_size=host_min_size
  strip.size_flags_horizontal=host_h
  strip.size_flags_vertical=host_v
 else:
  _place(strip,Rect2(405,78,1013,56))
 var icons=HBoxContainer.new();icons.name="RelicRow";icons.add_theme_constant_override("separation",8)
 icons.mouse_filter=Control.MOUSE_FILTER_IGNORE
 strip.add_child(icons)
 for relic in view.relics:
  var shortcut=Control.new();shortcut.name="RelicShortcut_"+relic.id
  shortcut.custom_minimum_size=Vector2(40,40);shortcut.focus_mode=Control.FOCUS_ALL
  shortcut.mouse_default_cursor_shape=Control.CURSOR_HELP;icons.add_child(shortcut)
  var icon=preload("res://ui/relic_icon.gd").new();icon.relic=relic
  _place(icon,Rect2(0,0,40,40),shortcut)
  var detail=relic.rarity_name+"\n"+relic.detail
  if not relic.counter.is_empty(): detail+="\n\n"+relic.counter.detail
  if relic.current!="": detail+="\n\n"+relic.current
  var entry={"label":relic.name,"detail":detail}
  shortcut.mouse_entered.connect(func():icon.modulate=Palette.color(&"relic.hover_tint"))
  shortcut.mouse_exited.connect(func():icon.modulate=Color.WHITE)
  DetailHint.attach(shortcut,func():return entry,&"info")
  var choice=TargetQueries.find(view,"relic",{"kind":"relic_discharge","relic":relic.id})
  if choice.is_empty(): choice=TargetQueries.find(view,"relic",{"kind":"relic_toggle","relic":relic.id})
  if not choice.is_empty():
   shortcut.gui_input.connect(func(event):
    if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_RIGHT and event.pressed:
     shortcut.accept_event();_hide_term();command_router.emit(String(choice.payload.get("kind","")),choice))
 _relic_key=key

func _status_tooltip(status: Dictionary) -> Dictionary:
 return {"label":status.name+" · "+status.value,"detail":status.detail+"\n\n来源："+status.source+"\n持续："+status.duration}

func _status_control(status: Dictionary, compact: bool) -> Button:
 var button=Button.new();button.name=("StatusIcon_" if compact else "Status_")+status.id.validate_node_name()
 var icon_side=32 if compact and status.owner!="hero" else 38
 button.custom_minimum_size=Vector2(icon_side,icon_side) if compact else Vector2(163,64)
 var tone=Palette.color(&"state.danger") if status.tone=="bad" else Palette.color(&"accent.focus") if status.tone=="good" else Palette.color(&"accent.primary")
 var style=_style(Palette.color(&"status_chip.bg"),tone.darkened(0.7));style.shadow_size=0
 style.set_corner_radius_all(10);style.set_content_margin_all(0)
 if compact: style.bg_color=Color.TRANSPARENT;style.set_border_width_all(0)
 button.add_theme_stylebox_override("normal",style)
 var hover=style.duplicate();hover.bg_color=Palette.color(&"status_chip.hover_bg");hover.border_color=tone
 button.add_theme_stylebox_override("hover",hover);button.add_theme_stylebox_override("focus",hover)
 button.add_theme_stylebox_override("pressed",hover)
 var icon=StatusIcon.new();icon.status=status.duplicate()
 if not compact: icon.status.badge=""
 _place(icon,Rect2(0,0,icon_side,icon_side) if compact else Rect2(7,12,40,40),button)
 if not compact:
  var title=_label(status.name,13,tone);title.max_lines_visible=2
  _place(title,Rect2(55,9,101,34),button)
  var value=_label(status.value,11,Palette.color(&"text.muted"));value.max_lines_visible=1
  _place(value,Rect2(55,43,101,18),button)
  if selected_status==status.id: button.add_theme_stylebox_override("normal",hover)
 var entry=_status_tooltip(status)
 DetailHint.attach(button,func():return entry,&"nav")
 if status.get("toggle",false):
  var choice=TargetQueries.find(view,"status_toggle",{"status":status.id})
  if not choice.is_empty():
   button.gui_input.connect(func(event):
    if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_RIGHT and event.pressed:
     button.accept_event();_hide_term();command_router.emit(String(choice.payload.get("kind","")),choice))
 button.pressed.connect(func():
  if status.has("item_id"):
   selected_item=status.item_id;_open_drawer("show_items");return
  selected_status=status.id
  if compact: status_filter="all";_open_drawer("show_pressure")
  else: _refresh_drawers())
 return button

var _status_keys={}

# One routine owns each owner's status strip for both the full battle scene and the
# local ["scene_instances"] refresh: the stored key skips untouched strips, a missing
# strip (cleared by begin_frame) or a changed status list rebuilds this owner only,
# and an emptied list removes its strip.
func _status_strip(owner: String, rect: Rect2, parent: Control=null, vertical: bool=false) -> void:
 var host=layout if parent==null else parent
 var entries=view.statuses.filter(func(e):return e.active and e.owner==owner)
 var key=entries.duplicate(true)
 var strip=host.find_child("StatusStrip_"+owner,true,false) if is_instance_valid(host) else null
 if is_instance_valid(strip) and strip.is_inside_tree() and _status_keys.get(owner,[])==key: return
 _status_keys[owner]=key
 if is_instance_valid(strip): _unload_resource_direct(strip)
 if parent!=null:
  var previous_badge=host.get_node_or_null("StatusIcon_mech_armor_"+owner)
  if is_instance_valid(previous_badge): _unload_resource_direct(previous_badge)
 if entries.is_empty(): return
 strip=ScrollContainer.new();strip.name="StatusStrip_"+owner
 strip.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_AUTO if vertical else ScrollContainer.SCROLL_MODE_DISABLED
 strip.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED if vertical else ScrollContainer.SCROLL_MODE_AUTO
 _place(strip,rect,parent)
 var row: BoxContainer=VBoxContainer.new() if vertical else HBoxContainer.new()
 row.add_theme_constant_override("separation",4);strip.add_child(row)
 for entry in entries:
  var button=_status_control(entry,true)
  if parent!=null and entry.icon=="armor":
   host.add_child(button)
   button.scale=Vector2(0.86,0.86)
   button.position=Vector2(ENEMY_HP_RECT.end.x,ENEMY_HP_RECT.get_center().y-button.size.y*button.scale.y/2)
  else: row.add_child(button)

# Living enemies in presentation order; combat and target IDs retain their original order.
func _enemy_row() -> Array:
 var living=view.enemies.filter(func(e):return not e.gone)
 return living.filter(func(e):return e.template=="iron_drone")+living.filter(func(e):return e.template not in ["puppeteer","iron_man","iron_drone","rope_master"])+living.filter(func(e):return e.template in ["puppeteer","iron_man","rope_master"])

# One routine owns the row geometry (fit scale, row width, start and each group's position
# and scale) for the full battle page and the ["scene_instances"] local refresh, so a kill
# re-centers the survivors instead of leaving the previous row in place
# (docs/spec/response-pipeline.md「scene_instances」).
func _place_enemy_row(living: Array) -> void:
 var enemy_count=living.size()
 var enemy_scale=minf(1.0,ENEMY_STAGE_WIDTH/(ENEMY_GROUP_WIDTH*maxi(1,enemy_count)))
 var enemy_row_width=enemy_count*ENEMY_GROUP_WIDTH*enemy_scale
 var enemy_row_start=ENEMY_STAGE_LEFT+(ENEMY_STAGE_WIDTH-enemy_row_width)/2.0
 for i in range(enemy_count):
  var group=layout.enemies.get(String(living[i].get("id","")))
  if not is_instance_valid(group): continue
  group.position=Vector2(enemy_row_start+i*ENEMY_GROUP_WIDTH*enemy_scale,497.0*(1.0-enemy_scale))
  group.scale=Vector2.ONE*enemy_scale

func _battle_scene() -> void:
 layout.hero_portrait(view,EquipmentPortrait.uses_fixed_portrait(view,display_settings.fixed_hero_portrait),HERO_STAGE_RECT)
 # The receiver is also the lit hero frame: 24 above the head and 12 below the feet, so the frame
 # does not touch the art; the bottom stops short of the hero mana bar (y 520, from y 502).
 var hero_target=_actor_drop_area(HERO_STAGE_RECT.grow_individual(-38,24,-38,12))
 hero_target.name="HeroDropTarget"
 # A posture or a fireball lands on the hero itself (_hero_owns_drag); any other drag (a card, the hook button)
 # is released through the drag's battlefield receiver, so the portrait is battlefield for it and
 # shows no rejection; a drag with none (an enemy-only card) is cancelled there as on blank stage.
 hero_target.accepted_kind="any"
 hero_target.hover_card=func(data):
  if _hero_owns_drag(data): _player_drag_preview(data)
  else: _drag_rejection(hero_target,"")
 hero_target.accept_card=func(data): return _can_drop_on_player(data)
 hero_target.receive_card=func(data):
  if _hero_owns_drag(data): call_deferred("_receive_player_drop",data)
  else: DragTargets.release_on_stage(self,data)
 actor_targets["hero"]=hero_target
 _status_strip("hero",HERO_STATUS_RECT,null,true)
 _sync_hero_stage_meters()
 _speech_bubble()
 var living=_enemy_row()
 for e in living: layout.enemy_group(e,display_settings)
 _place_enemy_row(living)
 for e in living:
  var group=layout.enemies.get(String(e.get("id","")))
  if not is_instance_valid(group): continue
  var x=(ENEMY_GROUP_WIDTH-226.0)/2.0
  var guard=e.type in ["guard","six_bind","puppeteer","iron_man"]
  var picture=group.get_child(0)
  var picture_rect=Rect2(x+35,126,156,288) if e.type=="guard" else (Rect2(x-8,126,242,288) if guard else Rect2(x-19,198,264,216))
  picture.position=picture_rect.position;picture.size=picture_rect.size
  var receiver_rect=picture_rect
  var receiver=_actor_drop_area(receiver_rect,group,true)
  receiver.pressed.connect(func():_select_enemy(e.id))
  _configure_enemy_drop(receiver,e.id)
  actor_targets[e.id]=receiver
  _sync_enemy_stage(e,group)
  _status_strip(e.id,ENEMY_STATUS_RECT,group)

func _stage_control(node_name: String) -> Control:
 if not is_instance_valid(layout): return null
 var node=layout.find_child(node_name,true,false)
 if not is_instance_valid(node) or node.is_queued_for_deletion() or not node.is_inside_tree(): return null
 return node

# The portrait-column pleasure and capture rows (the capture row is also the capture drop
# receiver), the hero-stage mana meter and the casting-chance label. One routine owns
# create/update/remove for both the full _battle_scene and the ["resources"] local refresh
# (docs/spec/response-pipeline.md): live nodes are reused by name so a refresh never replaces a
# receiver, values update in place, a pleasure row at 0 is hidden, and an emptied bind removes
# its row, its target and the target's actor entry. The rows are drawn above the portrait column
# (z_index above ui/shell/body_sidebar.tscn) at the bottom of battle_regions.portrait_transit.
func _sync_hero_stage_meters() -> void:
 var meter_x=HERO_STAGE_RECT.get_center().x-80
 # Rows draw above the portrait column (ui/shell/body_sidebar.tscn z_index 20).
 var row_z=21
 var rows: Rect2=battle_regions.vitals
 var row_h=rows.size.y/2.0
 var row_top=battle_regions.portrait_transit.end.y-rows.size.y
 var caption_w=56.0;var bar_x=rows.position.x+caption_w;var bar_w=rows.size.x-caption_w
 var bar_h=minf(24.0,row_h-8.0)
 var pleasure_y=row_top+row_h*0.5
 _sync_stage_meter("HeroOverload",Rect2(bar_x,pleasure_y-bar_h/2,bar_w,bar_h),view.pressure.value,view.pressure.maximum,Palette.color(&"resource.pleasure"))
 var pleasure_caption=_stage_control("HeroOverloadCaption")
 if not is_instance_valid(pleasure_caption):
  pleasure_caption=_place(_label("快感",16,Palette.color(&"resource.pleasure")),Rect2(rows.position.x,pleasure_y-12,caption_w,24));pleasure_caption.name="HeroOverloadCaption"
  pleasure_caption.autowrap_mode=TextServer.AUTOWRAP_OFF;pleasure_caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;pleasure_caption.size=Vector2(caption_w,24)
  # Centre the caption on its bar whatever height its font gives it.
  pleasure_caption.position.y=pleasure_y-maxf(24.0,pleasure_caption.get_combined_minimum_size().y)/2
 var pleasure_shown=view.pressure.value>0
 for node in [pleasure_caption,_stage_control("HeroOverload"),_stage_control("HeroOverloadValue")]:
  if is_instance_valid(node): node.visible=pleasure_shown;node.z_index=row_z
 _sync_stage_meter("HeroMana",Rect2(meter_x,520,160,13),view.mana,view.mana_max,Palette.color(&"resource.mana"))
 _show_mana(view.mana)
 var mana_bar=_stage_control("HeroMana")
 if is_instance_valid(mana_bar):
  mana_bar.mouse_filter=Control.MOUSE_FILTER_STOP;mana_bar.tooltip_text="嘴部施法成功率 · "+view.casting.percent+"\n临时魔力优先抵扣法术和卡牌耗魔，上限无限；存瓶使用自身魔力；购物使用自身或魔瓶魔力。本场结束清空。"
 var bind=view.guard_bind
 var bind_y=row_top+row_h*1.5
 if bind.is_empty():
  var stale_target=_stage_control("GuardBindTarget")
  if is_instance_valid(stale_target) and actor_targets.get("guard_bind")==stale_target: actor_targets.erase("guard_bind")
  for node in [_stage_control("HeroGuardBindCaption"),_stage_control("HeroGuardBind"),_stage_control("HeroGuardBindValue"),stale_target]:
   if is_instance_valid(node): _unload_resource_direct(node)
 else:
  var caption=_stage_control("HeroGuardBindCaption")
  if not is_instance_valid(caption):
   var caption_label=_place(_label("捕缚",16,Palette.color(&"state.danger")),Rect2(rows.position.x,bind_y-12,caption_w,24));caption_label.name="HeroGuardBindCaption"
   caption_label.autowrap_mode=TextServer.AUTOWRAP_OFF;caption_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;caption_label.size=Vector2(caption_w,24)
   caption_label.position.y=bind_y-maxf(24.0,caption_label.get_combined_minimum_size().y)/2
   caption_label.z_index=row_z
  var bar=_stage_control("HeroGuardBind")
  if not is_instance_valid(bar):
   _resource_meter("HeroGuardBind",Rect2(bar_x,bind_y-bar_h/2,bar_w,bar_h),bind.value,bind.maximum,Palette.color(&"state.danger"))
   for node in [_stage_control("HeroGuardBind"),_stage_control("HeroGuardBindValue")]:
    if is_instance_valid(node): node.z_index=row_z
  else:
   bar.max_value=bind.maximum;bar.value=bind.value
   var value=_stage_control("HeroGuardBindValue")
   if is_instance_valid(value): value.text=_meter_value_text("HeroGuardBind",bind.value,bind.maximum)
  var target=_stage_control("GuardBindTarget")
  if not is_instance_valid(target):
   target=_guard_bind_drop_target(Rect2(rows.position.x,row_top+row_h,rows.size.x,row_h),"GuardBindTarget");target.z_index=row_z
  else: target.tooltip_text=bind.detail
  actor_targets["guard_bind"]=target
 var cast=_stage_control("HeroCastingChance")
 var cast_rect=Rect2(meter_x-10,537,180,14)
 if not is_instance_valid(cast):
  cast=_label(_hero_casting_text(),11,Palette.color(&"accent.focus"))
  cast.name="HeroCastingChance";cast.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  _place(cast,cast_rect)
 else:
  localization.write(cast,&"text",_hero_casting_text())
  cast.position=cast_rect.position

# One stage meter at a fixed rect: build it through _resource_meter when it is absent,
# otherwise update value, maximum and the numeric label in place. Both callers (the
# battle scene and the ["resources"] entry) reach the same nodes by name, so a local
# refresh keeps the live bar and its label instead of stacking a second pair.
func _sync_stage_meter(id: String, rect: Rect2, value: float, maximum: float, color: Color) -> void:
 var bar=_stage_control(id)
 if not is_instance_valid(bar):
  _resource_meter(id,rect,value,maximum,color)
  return
 bar.max_value=maximum
 bar.value=value
 var label=_stage_control(id+"Value")
 if is_instance_valid(label): label.text=_meter_value_text(id,value,maximum)

func _hero_casting_text() -> String:
 return "嘴部施法成功率 "+view.casting.percent

var _enemy_select_keys={}
var _intent_icon_keys={}

# One routine owns every enemy-stage widget the battle page builds for an enemy (name
# button, health bar, health text, intent icons) for both the full _battle_scene and the
# ["scene_instances"] local refresh (docs/spec/response-pipeline.md): live nodes are
# reused by name and updated in place, a missing widget is created exactly as the battle
# scene builds it, and the intent icon set only grows or shrinks with its entry key.
func _sync_enemy_stage(enemy: Dictionary, group: Control) -> void:
 var id=String(enemy.get("id",""))
 var x=(ENEMY_GROUP_WIDTH-226.0)/2.0
 var guard=String(enemy.get("type","")) in ["guard","six_bind","puppeteer","iron_man"]
 _sync_enemy_select(enemy,group,x)
 var bar=group.get_node_or_null("EnemyHp_"+id)
 if not is_instance_valid(bar):
  bar=_bar(enemy.hp,enemy.maximum,Palette.color(&"state.danger"));bar.name="EnemyHp_"+id
  _place(bar,ENEMY_HP_RECT,group)
 else:
  bar.max_value=float(enemy.maximum)
  bar.value=float(enemy.hp)
 var amount=float(enemy.get("armor",0.0))
 var coating=bar.get_node_or_null("ArmorFill")
 if amount>0 and coating==null:
  coating=Panel.new();coating.name="ArmorFill";coating.mouse_filter=Control.MOUSE_FILTER_IGNORE
  coating.add_theme_stylebox_override("panel",preload("res://assets/ui/enemy-armor-fill.tres"))
  bar.add_child(coating)
  coating.anchor_bottom=1.0
 if coating!=null:
  coating.visible=amount>0 and enemy.hp>0
  coating.anchor_right=clampf(amount/maxf(0.001,enemy.hp),0.0,1.0)
 var text=group.get_node_or_null("EnemyHpValue_"+id)
 if not is_instance_valid(text):
  text=_label(_enemy_hp_text(enemy),14,Palette.color(&"text.body"));text.name="EnemyHpValue_"+id
  text.autowrap_mode=TextServer.AUTOWRAP_OFF
  text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  text.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
  text.mouse_filter=Control.MOUSE_FILTER_IGNORE;text.z_index=1
  _outline_bar_number(text)
  _place(text,ENEMY_HP_RECT,group)
 else:
  text.text=_enemy_hp_text(enemy)
 _sync_enemy_intent_icons(enemy,group,x,guard)

func _enemy_hp_text(enemy: Dictionary) -> String:
 return "%s / %s" % [game.number(enemy.hp),game.number(enemy.maximum)]

# The select button keeps the battle scene's construction shape when it is first built;
# afterwards a changed name, mark, gone flag or language re-applies text, tone and disabled
# in place, so a refresh never replaces the live drop receiver. Either way the font is then
# fitted to the words shown, which is why the language is part of the key.
func _sync_enemy_select(enemy: Dictionary, group: Control, x: float) -> void:
 var id=String(enemy.get("id",""))
 var selected=String(selected_enemy)==id
 var gone=bool(enemy.get("gone",false))
 var key=[String(enemy.get("name","")),selected,gone,localization.locale]
 var button=group.get_node_or_null("EnemySelect_"+id) as Button
 if not is_instance_valid(button):
  button=_button(("◇ " if selected and not gone else "")+String(enemy.get("name","")),func():_select_enemy(id),Palette.color(&"accent.focus") if selected else Palette.color(&"accent.primary"),true)
  button.name="EnemySelect_"+id
  _configure_enemy_drop(button,id)
  _place(button,Rect2(x-5,418,236,37),group)
 else:
  if _enemy_select_keys.get(id,[])==key and button.disabled==gone: return
  var color=Palette.color(&"accent.focus") if selected else Palette.color(&"accent.primary")
  localization.write(button,&"text",("◇ " if selected and not gone else "")+String(enemy.get("name","")))
  button.add_theme_stylebox_override("normal",_style(Palette.color(&"enemy_select.bg"),color.darkened(0.25)))
  button.add_theme_stylebox_override("hover",_style(Palette.color(&"enemy_select.hover_bg"),color))
  button.disabled=gone
 _enemy_select_keys[id]=key
 Palette.fit_button(button,236,16,BUTTON_FONT_FLOOR)

# Intent icons are keyed by their own name (stable enemy id plus kind), so an unchanged
# entry is left untouched and a changed kind or detail is the only thing that replaces
# one icon; a new icon gets the battle scene's hover and focus wiring with the entry it
# was built from. Icons whose kind left the list are released.
func _sync_enemy_intent_icons(enemy: Dictionary, group: Control, x: float, guard: bool) -> void:
 var id=String(enemy.get("id",""))
 var entries=enemy.get("intent_icons",[])
 var keep={}
 for n in range(entries.size()):
  var entry=entries[n]
  var icon_name="IntentIcon_"+id+"_"+String(entry.get("kind",""))
  var rect=_intent_icon_rect(n,entries.size(),guard,x)
  var icon=group.get_node_or_null(icon_name)
  if not is_instance_valid(icon) or _intent_icon_keys.get(icon_name,[])!=entry:
   if is_instance_valid(icon): _unload_stage_node(icon)
   icon=preload("res://ui/intent_icon.gd").new()
   icon.kind=entry.kind;icon.badge=entry.get("badge","");icon.name=icon_name
   _place(icon,rect,group)
   icon.z_index=8
   DetailHint.attach(icon,func():return entry,&"info")
   _intent_icon_keys[icon_name]=entry.duplicate(true)
  else:
   icon.position=rect.position;icon.size=rect.size
  keep[icon_name]=true
 for child in group.get_children():
  var child_name=String(child.name)
  if not child_name.begins_with("IntentIcon_"+id+"_") or keep.has(child_name): continue
  _intent_icon_keys.erase(child_name)
  _unload_stage_node(child)

func _intent_icon_rect(index: int, count: int, guard: bool, x: float) -> Rect2:
 var columns=mini(4,count)
 var bottom=120 if guard else 192
 return Rect2(x+113-columns*27+(index%4)*54,bottom-ceili(count/4.0)*50+(index/4)*50,54,50)

func _unload_stage_node(node: Node) -> void:
 if not is_instance_valid(node): return
 var owner=node.get_parent()
 if owner!=null: owner.remove_child(node)
 node.queue_free()

# The local path never rebuilds layout.used, so the frame cannot identify a released
# slot: a gone enemy's whole group is freed here, exactly like the full page does
# through end_frame, together with its actor target and its stored widget keys.
func _release_enemy_stage(id: String) -> void:
 var group=layout.enemies.get(id)
 if not is_instance_valid(group): return
 layout.enemies.erase(id)
 actor_targets.erase(id)
 _enemy_select_keys.erase(id)
 _status_keys.erase(id)
 for icon_name in _intent_icon_keys.keys():
  if String(icon_name).begins_with("IntentIcon_"+id+"_"): _intent_icon_keys.erase(icon_name)
 layout.remove_child(group)
 group.queue_free()

func _select_enemy(enemy_id: String) -> void:
 if not view.enemies.any(func(e):return e.id==enemy_id and not e.gone): return
 if selected_card!="":
  var choice=_attack_drop_candidate({"card_uid":selected_card,"free":card_faces.get(selected_card,false),"version":view.version},enemy_id)
  if not choice.is_empty():
   command_router.emit("card",choice,int(view.version))
   return
 selected_enemy=enemy_id;selected_card="";show_body=false;selected_candidate=""
 _clear_drop_targets();_clear_player_picker();_refresh_body_details()
 for card in card_buttons.values():
  card.chosen=false;card.queue_redraw()
 # The name bars go through the same routine the stage sections use, so a selection click
 # and a local refresh apply one text expression, tone and disabled flag in one place.
 for enemy in view.enemies:
  if bool(enemy.get("gone",false)): continue
  var group=layout.enemies.get(String(enemy.get("id","")))
  if is_instance_valid(group): _sync_enemy_select(enemy,group,(ENEMY_GROUP_WIDTH-226.0)/2.0)
 if view.phase=="battle" and view.card_chain.is_empty(): _build_action_rail()

func _fixed_actions() -> void:
 if view.phase=="rest": _rest_controls()
 if view.phase=="prison": _prison_controls()
 _build_action_rail()

# The only writer of one attack form (the form an attack type is armed with; display state: no
# command, no snapshot, no save). Writers: a pressed attack leaf (_press_action_leaf), the posture
# fallback of _build_action_rail, the witch release reset of _submit and
# ui/first_turn_presenter.gd::_step. A new run clears the whole table in _reset_interface. Draws
# nothing: each caller owns its redraw.
func _set_attack_form(type: String, form: int) -> void:
 attack_forms[type]=form

# The only writer of the category on show and of the one the scene remembers. Opening the tree by
# itself, folding it and the bare-hand release never change the memory; a category pressed by the
# player does. Leaving a scene (render) and a new run (_reset_interface) clear both.
func _set_action_tree_category(shown: String, remembered: String) -> void:
 action_tree_category=shown
 action_tree_remembered=remembered

# The only writer of action_menu_open. Opening and folding are display state: no command, no snapshot
# or save change. The tree, the body layers and a target choice are one foreground: opening the tree
# drops the other two first (a chosen card or an open layer needs a full render to leave the page).
# Otherwise only the actions and posture sections are rebuilt. The flag, the nodes and their places are
# final when this returns; opening is then played on them (ui/battle/action_tree.gd::play). `fade`: the
# player folded the tree itself (the orb, a blank press, Esc or back), so it fades. Any other fold (a
# committed action, the release, a target choice, a drag, a layer, another scene) takes it off the page
# at once, and with it the picture of a tree the player folded just before.
func _set_action_menu(open: bool, fade: bool=false) -> void:
 if action_menu_open==open:
  var folded=_action_tree() if not open and not fade else null
  if folded!=null: folded.end_fade()
  return
 var layered=open and (show_body or player_pick or selected_card!="")
 if open and is_instance_valid(keyboard_input): keyboard_input.clear()
 action_menu_open=open
 _set_action_tree_category(action_tree_remembered if open and not display_settings.action_tree_both_rings else "",action_tree_remembered)
 _hide_term()
 if not is_instance_valid(layout) or view.is_empty(): return
 if layered:
  _close_body_overlay();selected_card="";selected_candidate="";_clear_drop_targets()
  render(view)
 else:
  if view.phase=="battle" and (not view.card_chain.is_empty() or view.reward_panel.active or _selecting_hand()): return
  _build_action_rail(fade)
  if not show_route and _action_rail_phase(): _refresh_posture_section()
  _battle_filter_sync()
  if is_instance_valid(keyboard_input): keyboard_input.refresh_hints.call_deferred()
 if open or fade: _play_action_tree(open)

var _action_key=[]

# Draw order of the folded action tree: above the body overlay (170, detail columns 180), below a
# raised hand card (card_face.gd::_hover, 200). Open, it stands over its dim (BATTLE_FILTER_TREE_Z).
const ACTION_PANEL_Z=190

# The only phase condition for the action tree: _build_action_rail builds it only here, so the open
# flag is never set where no tree exists.
func _action_rail_phase() -> bool:
 return view.phase in ["battle","prepare","rest","prison"]

# The tree on the page, or null.
func _action_tree() -> Control:
 return layout.get_node_or_null("AttackActions/ActionTree") if is_instance_valid(layout) else null

# The touch bridge's selection changed: the tree asks for it anew (ui/battle/action_tree.gd::repick). Neither
# knows the other.
func _repick_action_tree() -> void:
 var tree=_action_tree()
 if tree!=null: tree.repick()

# Plays the change the rail has just shown (ui/battle/action_tree.gd::play); no tree means nothing to play.
func _play_action_tree(opening: bool) -> void:
 var tree=_action_tree()
 if tree!=null: tree.play(opening)

func _action_presentation_key() -> Array:
 var attacks=[];var own=[]
 for c in _attack_rows():
  if String(c.payload.get("enemy",""))=="": own.append(c)
  else: attacks.append(_action_fact_slice(c))
 # The fireball's self-release rows count one per restraint; its leaf only shows the usable one.
 var spell=TargetQueries.first_usable(own)
 if not spell.is_empty(): attacks.append(_action_fact_slice(spell))
 var calms=[]
 for c in TargetQueries.facts(view,"pressure"):
  if String(c.payload.get("kind",""))!="calm": continue
  calms.append(_action_fact_slice(c))
 return [localization.locale,String(view.phase),String(view.get("character_id","")),String(selected_enemy),attack_forms.duplicate(true),bool(action_menu_open),action_tree_category,bool(display_settings.action_tree_both_rings),_has_restraints(),bool(view.get("equipment_fireball_unlocked",false)),battle_regions.get("action_orb"),battle_regions.get("action_caption"),battle_regions.get("tree_bounds"),battle_regions.get("tree_center"),battle_regions.get("tree_radii"),battle_regions.get("tree_hit"),battle_regions.get("hit"),attacks,calms]

func _action_fact_slice(c: Dictionary) -> Array:
 var casting=c.get("casting",{})
 return [TargetQueries.fact_key(c),bool(c.valid),String(c.reason),c.cost,c.mana,String(c.get("brief_tags","")),String(c.label),String(c.get("body_part","")),casting.duplicate(true) if casting is Dictionary else casting,String(c.get("brief","")),String(c.risk),bool(c.get("posture_available",true))]

func _action_key_hit(key) -> bool:
 if _action_key!=key: return false
 if not is_instance_valid(layout): return false
 var rails=layout.find_children("AttackActions","",true,false)
 return rails.size()==1 and rails[0].is_inside_tree()

# `fade` goes to the tree as it is (ui/battle/action_tree.gd::configure); its caller plays the result.
func _build_action_rail(fade: bool=false) -> void:
 # A chosen card or an open body layer folds the tree; the writer rebuilds this section itself.
 if action_menu_open and (selected_card!="" or show_body or player_pick):
  _set_action_menu(false)
  return
 if _action_key_hit(_action_presentation_key()):
  return
 if not _action_rail_phase():
  _remove_local_panel("AttackActions")
  _action_key=_action_presentation_key()
  return
 var rows=_attack_rows()
 for type in attack_forms.keys():
  var forms=rows.filter(func(c):return c.payload.type==type).map(func(c):return c.payload.form)
  if not forms.is_empty() and attack_forms[type] not in forms: _set_attack_form(type,forms[0])
 var tree=_action_tree()
 var fresh=tree==null
 if fresh:
  _remove_local_panel("AttackActions")
  var container=Control.new();container.name="AttackActions";container.mouse_filter=Control.MOUSE_FILTER_IGNORE;_battle_filter_place(container,ACTION_PANEL_Z)
  _place(container,Rect2(0,0,1600,900))
  tree=ActionTree.new()
  tree.on_leaf=_press_action_leaf;tree.on_category=_press_action_category
  tree.on_orb=func():_set_action_menu(not action_menu_open,true)
  tree.dismiss=func(fade_out):
   _set_action_menu(false,fade_out)
   # A finger held beside the tree has spent its press: what lay under the tree must not show its details next.
   if is_instance_valid(touch_input) and touch_input.held: touch_input.cancel()
  tree.blocked=func():return is_instance_valid(keyboard_input) and keyboard_input.window_in_front()
  tree.picked=func():return touch_input.armed_control() if is_instance_valid(touch_input) else null
  tree.reduced=func():return display_settings.reduced_card_motion
  tree.label=_label
  tree.shaded=_battle_filter_shade
  _place(tree,Rect2(0,0,1600,900),container)
 tree.version=int(view.version)
 tree.configure(_action_tree_spec(),_action_leaves() if action_menu_open else [],fade)
 _register_action_leaves(tree)
 _raise_action_tree()
 _action_key=_action_presentation_key()
 # The posture section owns its leaves; a tree built anew has none of them yet.
 if fresh and action_menu_open: _refresh_posture_section()

# Mouse picking follows sibling order, not z: while it is open the tree stands after every stage
# control and the hand, its dim right before it, both under an open drawer, which also stills the tree.
# Called whenever the tree, its dim, a drawer or another sibling was added, and when the reduced-motion
# preference is switched in a drawer over the tree: the tree reads it anew in the same call.
func _raise_action_tree() -> void:
 var container=layout.get_node_or_null("AttackActions")
 if container==null or not action_menu_open: return
 var covered=DRAWERS.any(func(field):return bool(get(field))) and is_instance_valid(drawer_layer) and drawer_layer.get_parent()==layout
 for node in [layout.get_node_or_null("BattleFilter"),container]:
  if node==null: continue
  var top=drawer_layer.get_index() if covered else layout.get_child_count()
  layout.move_child(node,top-1 if node.get_index()<top else top)
 _action_tree().cover(covered)

# Geometry and words of the tree. The closed orb keeps the region's place and grows to the hit token
# towards the canvas, so it never reaches the turn buttons under it, and the word beside it moves as far; the
# open nodes have their own size.
func _action_tree_spec() -> Dictionary:
 var orb: Rect2=battle_regions.action_orb
 var side=maxf(orb.size.x,float(battle_regions.hit))
 orb=Rect2(orb.end-Vector2(side,side),Vector2(side,side))
 var witch=String(view.get("character_id",""))=="witch"
 return {"open":action_menu_open,"expanded":action_tree_category,"both_rings":display_settings.action_tree_both_rings,
  "tokens":{"hit":float(battle_regions.tree_hit),"coarse":bool(battle_regions.coarse),"tree_radii":battle_regions.tree_radii},
  "center":battle_regions.tree_center,"bounds":battle_regions.tree_bounds,"orb":orb,"orb_entry":func():return {"label":"行动","detail":""},
  "caption":{"text":"行动","rect":Rect2(battle_regions.action_caption.position-Vector2(side-battle_regions.action_orb.size.x,0),battle_regions.action_caption.size),"size":24 if battle_regions.coarse else 20},
  "categories":[
   {"id":"attack","icon":"attack","text":_kept("ui.battle.tree.category.attack.name","攻击"),"role":_kept("ui.battle.tree.category.attack.role","用肘击、踢击或近身短打伤害敌人。")},
   {"id":"cast","icon":"witch" if witch else "cast","text":_kept("ui.battle.tree.category.cast.name","施法"),"role":_kept("ui.battle.tree.category.cast.role_witch","释放手、嘴、腿或精神法术。") if witch else _kept("ui.battle.tree.category.cast.role","用火球术攻击敌人，习得自解后也能烧开束具。")},
   {"id":"release","icon":"release","text":_kept("ui.battle.tree.category.release.name","解下"),"role":_release_role(),"usable":_has_restraints(),"reason":_kept("ui.battle.tree.category.release.empty","没有拘束具")},
   {"id":"self","icon":"self","text":_kept("ui.battle.tree.category.self.name","自身"),"role":_kept("ui.battle.tree.category.self.role_witch","调整姿势、向墙移动、深呼吸或预备法术。") if witch else _kept("ui.battle.tree.category.self.role","调整姿势、向墙移动或深呼吸。")}]}

func _release_role() -> String:
 return _kept("ui.battle.tree.category.release.role","徒手解下够得着、没上锁的束具，每次消耗1点能量；手臂受限时只松一档。")

# Attack rows the tree shows, whoever they aim at: every row the posture allows, and outside battle
# only the fireball's self-release rows.
func _attack_rows() -> Array:
 return TargetQueries.facts(view,"attack").filter(func(c):
  if String(c.payload.get("kind",""))!="attack" or not c.get("posture_available",true): return false
  return view.phase=="battle" or (String(c.payload.get("type",""))=="fireball" and String(c.payload.get("enemy",""))==""))

# Clockwise order of the attack types inside their category.
const ACTION_TYPE_ORDER=["strike","kick","heavy","fireball","witch_hand","witch_mouth","witch_legs","witch_mind"]

# Leaves the actions section owns (ui/battle/action_tree.gd's leaf shape plus `row`, the row a press
# acts on, and `rows`, every row the leaf stands for). One leaf per attack type and form: the selected
# enemy's row is shown, and the leaf is usable when any target is valid. A witch preparation is a leaf
# of the self category with the selected enemy's own row.
func _action_leaves() -> Array:
 var groups={}
 for c in _attack_rows():
  var id="BasicAttack_%s_%d" % [c.payload.type,c.payload.form]
  if not groups.has(id): groups[id]=[]
  groups[id].append(c)
 var out=[]
 for id in groups:
  var rows: Array=groups[id]
  var own=rows.filter(func(c):return String(c.payload.get("enemy",""))==selected_enemy)
  var c: Dictionary=own[0] if view.phase=="battle" and not own.is_empty() else TargetQueries.first_usable(rows)
  var prepare=bool(c.payload.get("charge_action",false))
  if prepare: rows=[c]
  var usable=rows.any(func(r):return r.valid)
  rows=rows.filter(func(r):return String(r.payload.get("enemy",""))!="") if view.phase=="battle" else [c]
  var category="self" if prepare else ("cast" if String(c.payload.type)=="fireball" or c.payload.get("witch_action",false) else "attack")
  out.append({"id":id,"category":category,"icon":ActionIcons.kind_for(String(c.payload.type),bool(c.payload.get("witch_action",false))),"text":c.label,"cost":c.cost,"usable":usable,"entry":func():return _action_entry(c),"payload":{} if prepare else {"action_type":c.payload.type,"form":c.payload.form,"version":view.version},"drag_label":c.label,"row":c,"rows":rows})
 out.sort_custom(func(a,b):
  var ka=[ACTION_TYPE_ORDER.find(String(a.row.payload.type)),int(a.row.payload.form)];var kb=[ACTION_TYPE_ORDER.find(String(b.row.payload.type)),int(b.row.payload.form)]
  return ka[0]<kb[0] if ka[0]!=kb[0] else ka[1]<kb[1])
 for c in TargetQueries.facts(view,"pressure"):
  if String(c.payload.get("kind",""))=="calm": out.push_front({"id":"DeepBreath","category":"self","icon":"calm","text":c.label,"cost":c.cost,"usable":c.valid,"entry":func():return _action_entry(c),"payload":{},"row":c,"rows":[c]})
 # Outside battle the original's fireball keeps its place without a row, to say what it is missing.
 if view.phase!="battle" and view.character_id!="witch" and groups.is_empty():
  var quick=preload("res://ui/quick_release_bar.gd")
  var reason=quick.message(self,"fire_locked","需要炫火自解。") if not view.equipment_fireball_unlocked else quick.message(self,"fire_empty","当前可用目标为0。")
  out.append({"id":"BasicAttack_fireball_0","category":"cast","icon":"fireball","text":"火球术","cost":null,"usable":false,"entry":func():return {"label":"火球术","detail":reason},"payload":{},"row":{},"rows":[]})
 return out

# candidate_buttons entries of the tree: every row a leaf on show stands for, by display key; a folded
# leaf has none. The release trigger is no piece's submit button, so it is never registered.
func _register_action_leaves(tree: Control) -> void:
 for key in candidate_buttons.keys():
  var button=candidate_buttons[key]
  if not is_instance_valid(button) or button.is_queued_for_deletion() or tree.is_ancestor_of(button): candidate_buttons.erase(key)
 for leaf in tree.leaves():
  for c in leaf.rows: candidate_buttons[display_key(c.payload)]=tree.node(leaf.id)

# An attack or a spell leaf records its form, folds the tree and is parked for a target
# (keyboard_input.gd::select_attack, no command). A leaf on oneself submits its own row once, at the
# version the tree stood for; the commit folds the tree (_submit), so a refused one leaves it open. A leaf
# of any other version than the page's does nothing at all: the tree stays, no command is sent.
func _press_action_leaf(leaf: Dictionary, version: int) -> void:
 var row: Dictionary=leaf.row
 if row.is_empty() or version!=int(view.version): return
 if String(leaf.category)=="self":
  command_router.emit(String(row.payload.get("kind","")),row,version)
  return
 _set_attack_form(String(row.payload.type),int(row.payload.form))
 _set_action_menu(false)
 keyboard_input.select_attack(String(row.payload.type))

# A category press unfolds its leaves in place of the ones out and remembers it; pressed again it
# folds them and forgets. With both rings always out there is nothing to unfold. The release category
# is a trigger: it opens the bare-hand restraint picker and leaves the memory alone.
func _press_action_category(id: String) -> void:
 if id==ActionTree.RadialLayout.LEAFLESS:
  _open_restraint_pick({"kind":"manual","version":int(view.version)});return
 if display_settings.action_tree_both_rings: return
 var next="" if action_tree_category==id else id
 _set_action_tree_category(next,next)
 _build_action_rail(true)
 _play_action_tree(false)

# Details of an action row: part, price, chance, effect, what a failed cast gives back, the reason it
# is unavailable, its risk and its mana and tags.
func _action_entry(c: Dictionary) -> Dictionary:
 var text="部位："+c.body_part+"\n消耗%d能量。\n" % c.cost+("当前施法成功率："+c.casting.percent+"\n" if c.has("casting") else "")+detail_of(c)
 if c.has("casting"): text+="\n失败返还50%自身耗魔，向下取整；临时魔力返还0，能量照扣。"+("蓄力保留，精神集中失去1层。" if c.payload.get("witch_action",false) else "火球术次数保留。")
 if not c.valid: text+="\n"+c.reason
 if c.risk!="": text+="\n"+c.risk
 var resources=[]
 if c.mana>0: resources.append("%s魔力" % game.number(c.mana))
 var tags=String(c.get("brief_tags",""))
 if c.has("casting"): tags+=(" · " if tags!="" else "")+c.casting.percent
 if tags!="": resources.append(tags)
 if not resources.is_empty(): text+="\n"+"  ".join(resources.map(func(fragment):return localization.keep(localization.display(fragment).replace(" · ","  "))))
 return {"label":c.label,"detail":text}

var _posture_key=[]

func _posture_presentation_key() -> Array:
 var postures=[]
 for c in TargetQueries.facts(view,"posture"):
  if not c.payload.adjacent: continue
  postures.append([TargetQueries.fact_key(c),bool(c.valid),String(c.reason),c.cost,bool(c.payload.adjacent),bool(c.payload.wall)])
 var toward=[]
 for c in TargetQueries.facts(view,"wall_move"):
  if String(c.payload.get("direction",""))!="toward": continue
  toward.append([TargetQueries.fact_key(c),bool(c.valid),String(c.reason),c.cost,c.payload.distance])
 return [String(view.posture),bool(view.guard_bind.is_empty()),bool(action_menu_open),postures,toward]

func _posture_key_hit(key) -> bool:
 if _posture_key!=key: return false
 var tree=_action_tree()
 # Without a tree on the page there is no place for the leaves; the tree asks for them when built.
 if tree==null: return true
 if not tree.holds("posture"): return false
 for leaf in tree.leaves("posture"):
  var button=tree.node(leaf.id)
  if button==null or not button.is_inside_tree(): return false
  for c in leaf.rows:
   if candidate_buttons.get(display_key(c.payload))!=button: return false
 return true

func _refresh_posture_section() -> void:
 var key=_posture_presentation_key()
 if _posture_key_hit(key):
  return
 _posture_controls()

# Hands the posture and wall leaves to the tree, which replaces only this group.
func _posture_controls() -> void:
 var tree=_action_tree()
 if tree!=null:
  tree.set_group("posture",_posture_leaves()+_wall_leaves() if action_menu_open else [])
  _register_action_leaves(tree)
 _posture_key=_posture_presentation_key()

# Adjacent posture rows in candidate order; a leaf can also be dragged onto the hero.
func _posture_leaves() -> Array:
 var out=[]
 for c in TargetQueries.facts(view,"posture"):
  if not c.payload.adjacent: continue
  var name_text=c.label if c.payload.wall else {"stand":"站起","sit":"坐下" if view.posture=="stand" else "坐起","lie":"躺下"}[c.payload.dest]
  out.append({"id":"Posture_"+String(c.payload.dest)+("_wall" if c.payload.wall else ""),"category":"self","icon":ActionIcons.kind_for(String(c.payload.dest),false),"text":name_text,"cost":c.cost,"usable":c.valid,
   "entry":func():return {"label":name_text,"detail":"消耗%d能量。\n" % c.cost+(detail_of(c) if c.valid else c.reason)+("\n少耗1能量" if c.valid and c.payload.wall else "")},
   # 拖放身份＝显示键（形状）；R5 域的行身份键仍可用（过渡）。
   "payload":{"self_action_key":display_key(c.payload),"version":view.version},"drag_label":c.label,"row":c,"rows":[c]})
 return out

func _wall_leaves() -> Array:
 var out=[]
 for c in TargetQueries.facts(view,"wall_move"):
  if String(c.payload.get("direction",""))!="toward" or not out.is_empty(): continue
  var title="向墙移动 · %d格 / %d能量" % [c.payload.distance,c.cost] if c.payload.distance>0 else "向墙移动 · 距墙0格"
  out.append({"id":"WallMove_toward","category":"self","icon":"wall","text":"向墙移动","cost":c.cost,"usable":c.valid,"entry":func():return {"label":title,"detail":detail_of(c) if c.valid else c.reason},"payload":{},"row":c,"rows":[c]})
 return out

# 显示边界的唯一卡面取用点（docs/ondemand-copy.md「显示侧取用 helper」）：命中投影即用，未命中经「只读入口」的 Game.live_card_text 补算并记录。
func card_entry(type: String, uid: String="") -> Dictionary:
 var texts=view.get("card_texts",{})
 var instances=view.get("card_instances",{})
 if texts.has(type) or (uid!="" and instances.has(uid)):
  var entry=(texts[type] if texts.has(type) else {}).duplicate()
  if uid!="" and instances.has(uid): entry.merge(instances[uid],true)
  return entry
 _record_projection_miss("card_entry",type if uid=="" else type+"#"+uid)
 return game.live_card_text(type,uid) if game.Cards.Rules.SPECS.has(type) else {}

# 卡面名称的安全取用：缺条目时补算并记录，仍取不到时返回空串，由调用方保留原文案。
func card_face_name(type: String, uid: String, free: bool) -> String:
 var side="free" if free else "bound"
 var names=card_entry(type,uid).get("face_names",{})
 if names.has(side): return names[side]
 _record_projection_miss("card_face_name",type+"#"+side)
 return ""

# 显示键（R3 起的手牌／行动／姿态／墙面／底栏按钮注册键）：指令形状 → 稳定键（core 的 shape_key），
# 提交身份 id 不参与；同一形状的按钮只有一个（G2 已断言每个 (kind, params) 恰有一条候选行）。
func display_key(payload: Dictionary) -> String:
 return game.shape_key(payload)

# 候选详情的唯一取用点（docs/ondemand-copy.md「显示侧取用 helper」）：命中即用，缺失时经「只读入口」的 Game.candidate_detail 按 payload 补算并记录。
func detail_of(candidate: Dictionary) -> String:
 if candidate.has("detail"): return candidate.detail
 # B3（docs/ondemand-copy.md「按需的候选详情」）：card 目标候选组本来就不带 detail，现算是正常路径，不记缺失；
 # 其余组缺 detail 才是意外，留具名记录而不是静默空白。
 if String(candidate.payload.get("kind",""))!="card":
  _record_projection_miss("detail_of",String(candidate.get("id","")))
 return game.candidate_detail(candidate)

func _record_projection_miss(point: String, key: String) -> void:
 var version=int(view.get("version",-1))
 for entry in projection_misses:
  if entry.point==point and entry.key==key and entry.view_version==version: return
 projection_misses.append({"point":point,"key":key,"view_version":version})

func _card(card: Dictionary, rect: Rect2, fn: Callable, rotation_value: float=0, parent: Node=null, hand_interaction: bool=true, lift: bool=true, live_state: bool=true, merged: Dictionary={}) -> Button:
 var dimensions=CardFace.dimensions(rect.size.y)
 rect.position.x+=(rect.size.x-dimensions.x)/2
 rect.size=dimensions
 # 手牌路径显式传入 `_hand_card_data` 的合并结果（唯一数据构造点）；其余调用方逐字保持既有合并分支。
 # 契约只允许加一个可选参数，故以 `merged.is_empty()` 作「有没有预合并数据」的信号——手牌路径显式传参、
 # 其余调用方不传（计划 A1：不得靠 `hand_interaction` 默认值或数据形状推断）。它同时表示"这一张的面值
 # 由 `_hand_mount_card` 经唯一入口 `_refresh_card_face`（带预构造切片）应用一次"，手牌路径不在此重复应用。
 if merged.is_empty():
  card=card.duplicate()
  if live_state:
   card.merge(view.card_texts.get(card.type,{}),true)
   card.merge(view.get("card_instances",{}).get(card.get("physical_uid",card.uid),{}),true)
 else:
  card=merged
 # Reused cards must supply current values to every deferred presentation callback.
 var hover_entry=func() -> Dictionary:
  var live=_hand_cards.get(String(card.uid),{})
  return live.get("data",card) if hand_interaction and not live.is_empty() else card
 var button=CardFace.new()
 button.art_settings=display_settings
 button.localization=localization
 button.lift_on_hover=lift
 button.symbol=card.type
 button.chosen=selected_card==card.uid
 button.free_face=card_faces.get(card.uid,false)
 button.display_name=card.name
 button.rarity=card.rarity
 button.single_face=card.single_face
 button.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
 button.add_theme_stylebox_override("hover",StyleBoxEmpty.new())
 button.add_theme_stylebox_override("pressed",StyleBoxEmpty.new())
 button.add_theme_stylebox_override("focus",StyleBoxEmpty.new())
 _place(button,rect,parent)
 button.home=rect.position
 button.resting_angle=rotation_value
 button.pivot_offset=Vector2(rect.size.x/2,rect.size.y)
 button.rotation=rotation_value
 button.pressed.connect(fn)
 if hand_interaction: button.pressed.connect(func():interaction_audio.request("card_pickup"))
 button.preview_factory=func(owner, height):
  var ghost=_card(hover_entry.call(),Rect2(Vector2.ZERO,CardFace.dimensions(height)),func():pass,0,owner,false,false,false)
  _ignore_mouse(ghost)
  return ghost
 if hand_interaction and not card.uid.begins_with("reward_") and not card.get("unplayable",false):
  if not card.get("chained",false): button.drag_payload={"card_uid":card.uid,"free":button.free_face,"version":view.version}
  button.drag_began.connect(func(_data): selected_card=""; selected_candidate=""; _clear_drop_targets(); _clear_player_picker())
  # The drag layer follows the pointer by its own _input: created at the first drag it would aim at the
  # canvas origin until the next motion, so the hover that comes before every drag creates it.
  button.mouse_entered.connect(_card_interaction)
 button.flip_requested.connect(func():
  if hand_interaction and _selecting_hand(): return
  if card.get("single_face",false): return
  interaction_audio.request("card_flip")
  var presentation=_card_interaction()
  var old_face=presentation.capture_flip(button)
  card_faces[card.uid]=not card_faces.get(card.uid,false)
  player_pick=false
  selected_candidate=""
  # 手牌卡按 uid 读当前数据与键（不再用构建期副本）；面切换走同一条逐卡应用路径。
  var live=_hand_cards.get(String(card.uid),{})
  if hand_interaction and not live.is_empty(): _hand_apply_card(String(card.uid),live.data,live.key,{},_hand_key.size()>5 and bool(_hand_key[5]))
  else: _refresh_card_face(button,card)
  if hand_interaction:
   _clear_player_picker();_clear_drop_targets()
   _refresh_body_details()
  presentation.flip(button,old_face)
  var hovered=get_viewport().gui_get_hovered_control()
  if button.has_focus() or (hovered!=null and (hovered==button or button.is_ancestor_of(hovered))): _card_tooltip(button,hover_entry.call()))
 var cost=_label(card.cost,23,Palette.color(&"text.body"));cost.name="CardCost"; cost.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 _place(cost,Rect2(0,1,38,37),button)
 var title=_label(card.name,17,Palette.color(&"text.body"));title.name="CardTitle"
 _place(title,Rect2(43,10,rect.size.x-48,31),button)
 var text_area=ScrollContainer.new();text_area.name="CardText"
 text_area.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 # The bar shows only when the copy overflows, but its lane is always kept: the copy column width never
 # depends on whether the bar shows, so a keyword row cannot wrap one way with the bar and the other way
 # without it. ui/card_face.gd::fit_text gives back as much of the lane as the right margin holds.
 text_area.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_RESERVE
 text_area.mouse_filter=Control.MOUSE_FILTER_PASS
 text_area.mouse_force_pass_scroll_events=false
 button.add_child(text_area)
 text_area.mouse_entered.connect(func():
  if touch_input.finger<0 and not get_viewport().gui_is_dragging(): button.set_description_expanded(true))
 text_area.mouse_exited.connect(func():
  if touch_input.finger<0 or touch_input.reading_card==null or touch_input.reading_card.get_ref()!=button: button.set_description_expanded(false))
 var textbox=VBoxContainer.new();textbox.name="Content"
 textbox.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 textbox.size_flags_vertical=Control.SIZE_EXPAND_FILL
 textbox.alignment=BoxContainer.ALIGNMENT_CENTER
 textbox.add_theme_constant_override("separation",1)
 text_area.add_child(textbox)
 var keywords=HFlowContainer.new();keywords.name="CardKeywords";keywords.mouse_filter=Control.MOUSE_FILTER_IGNORE
 keywords.alignment=FlowContainer.ALIGNMENT_CENTER
 keywords.add_theme_constant_override("h_separation",8);keywords.add_theme_constant_override("v_separation",2)
 textbox.add_child(keywords)
 var requirements=VBoxContainer.new();requirements.name="CardRequirements";requirements.mouse_filter=Control.MOUSE_FILTER_IGNORE
 requirements.add_theme_constant_override("separation",1)
 textbox.minimum_size_changed.connect(button._request_fit)
 textbox.add_child(requirements)
 # 悬停／聚焦详情读**当前**数据：手牌卡经 `_hand_cards[uid].data` 取（与翻面闭包同一入口），
 # 其余调用方仍读构建期 `card`。`_hand_apply_card` 每次都换入新的合并字典，构建期快照会过期。
 if merged.is_empty(): _refresh_card_face(button,card)
 button.mouse_entered.connect(func():_card_tooltip(button,hover_entry.call()))
 button.description_changed.connect(func(expanded):
  if expanded: _hide_term()
  elif touch_input.finger<0 and button.is_visible_in_tree():
   var hovered=get_viewport().gui_get_hovered_control()
   if hovered==button or (hovered!=null and button.is_ancestor_of(hovered)): _card_tooltip(button,hover_entry.call()))
 button.mouse_exited.connect(_hide_term)
 button.focus_entered.connect(func():_card_tooltip(button,hover_entry.call()))
 button.focus_exited.connect(_hide_term)
 _ignore_mouse(textbox)
 return button

func _card_interaction() -> Control:
 if not is_instance_valid(card_interaction):
  card_interaction=preload("res://ui/card_interaction.gd").new();card_interaction.host=self;add_child(card_interaction)
 return card_interaction

# Catalog, shop and deck use the hand face with no gameplay drag or hover displacement.
func _display_card(type: String, parent: Node, fn: Callable=Callable(), key: String="", dimensions: Vector2=Vector2(226,290), physical_uid: String="", live_state: bool=true, source: Dictionary={}) -> Button:
 var data=preload("res://data/encyclopedia.gd").card(type)
 # 全量入口的条目（docs/ondemand-copy.md「只读入口」Game.live_card_text_set）：非显示集合来源的卡面在这里合并，视图不再带它们的文案。
 # 身份键在合并之后写入，避免被来源行的 uid／physical_uid 覆盖（卡面翻转共用同一个键）。
 if not source.is_empty(): data.merge(source,true)
 data.uid="display_"+key+"_"+type
 data.physical_uid=physical_uid
 # An explicit source already includes physical-instance text. Reapplying the hand's
 # type-only projection would erase growth on a same-type card in another pile.
 var button=_card(data,Rect2(Vector2.ZERO,dimensions),fn if fn.is_valid() else func():pass,0,parent,false,false,live_state and source.is_empty())
 button.custom_minimum_size=button.size
 button.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
 button.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
 button.name="DisplayCard_"+key
 return button

# 卡面字段的唯一写入组合（保留名字与签名）：全部经 ui/card_face.gd 的原地 setter，
# 每个 setter 值相同即早退 ⇒ 只写差字段；节点写入不得在这里写第二份实现。
func _refresh_card_face(button: Button, card: Dictionary, prepared: Dictionary={}) -> void:
 button.free_face=card_faces.get(card.uid,false)
 var side="free" if button.free_face else "bound"
 # 预构造切片由调用方（`_hand_mount_card`／`_hand_apply_card`）传入，必须对应当前这一面；
 # 不传时在此现构造（非手牌调用方与既有直调路径逐字不变）。
 var values=prepared if not prepared.is_empty() else _hand_face_slice(card,side)
 button.rarity=String(values.rarity)
 button.single_face=bool(values.single_face)
 button.face_name=String(values.face_name)
 button.chosen=bool(values.chosen)
 if not button.drag_payload.is_empty(): button.drag_payload.free=button.free_face
 button.set_art(String(card.type),bool(values.effect_free))
 button.set_chained(bool(values.chained))
 button.set_title(String(values.title))
 button.set_cost(String(values.cost))
 button.set_mana(values.mana)
 button.set_classification(String(values.classification))
 button.set_effect(String(values.effect))
 button.set_warning(String(values.warning))
 button.set_availability(String(values.availability))
 button.set_keywords(values.keywords)
 button.set_requirements(values.requirements)
 button.modulate=Palette.color(&"hand.dim_tint") if bool(values.dim) else Color.WHITE
 var text_area=button.get_node("CardText")
 text_area.scroll_vertical=0
 _ignore_mouse(text_area.get_node("Content"))
 button.queue_redraw()
 if term_anchor==button or button.has_focus() or button.get_global_rect().has_point(get_global_mouse_position()):
  # 悬停重入与各 setter 的 `fit_text` 同为延迟调用，且入队更晚 ⇒ 详情读到的是本次值算完的
  # 溢出判据（`button.text_overflow`），不是上一面的布局结果；按钮若在同帧被释放则跳过。
  (func():
   if is_instance_valid(button): _card_tooltip(button,card)).call_deferred()

func _card_tooltip(button: Button, card: Dictionary) -> void:
 # A face that takes neither pointer nor focus is a passing picture, such as a copy in flight
 # (ui/card_motion.gd): it is built in the canvas corner and freed on landing, so details opened for a
 # pointer resting there would outlive it.
 if button.mouse_filter==Control.MOUSE_FILTER_IGNORE and button.focus_mode==Control.FOCUS_NONE: return
 var side="free" if button.free_face else "bound"
 button.effect_free=card.free_faces[side];button.face_name=card.face_names[side]
 var lines=[]
 var text_area=button.get_node("CardText")
 var content=text_area.get_node("Content")
 var keyboard_details=is_instance_valid(keyboard_input) and keyboard_input.selection.get("uid","")==card.uid
 var held_details=touch_input.held and touch_input.details_allowed
 if button.description_expanded and not keyboard_details and not held_details: return
 # 溢出判据读 `ui/card_face.gd::fit_text` 的结果（`text_overflow`），不读 `Content.size`：
 # 就地更新后节点尺寸要等引擎排序趟，会读到上一次布局的高度。
 if button.text_overflow or keyboard_details or held_details:
  for label in content.get_children():
   if label is Label and label.visible: lines.append(localization.standing(label,&"text"))
   elif label.name=="CardRequirements" and label.visible:
    for requirement in label.get_children(): lines.append(localization.standing(requirement,&"text"))
 if card.cast_faces[side] and card.has("casting"):
  var casting=card.get("face_casting",{}).get(side,card.casting)
  lines.append("施法部位：%s · %s" % ["脚趾" if casting.source_part=="toes" else game.Cards.Rules.CAST_PART_NAMES[casting.part],casting.percent])
 if card.note!="": lines.append(card.note)
 # Rule terms are read straight from the face metadata and travel as their own boxes
 # (docs/spec/card-terms.md「接口」); the summary keeps the selected body route and live success chance.
 var terms=card.face_keywords[side]
 if lines.is_empty() and terms.is_empty(): _hide_term();return
 # A finger opens the panel of a card by holding it; a tap only raises and selects a hand card.
 if touch_input.finger>=0 and not held_details: return
 var entry={"label":card.name+("" if card.single_face else (" · "+card.face_names[side])),"detail":"\n".join(lines),"terms":terms}
 # A hand face is still rising when its panel opens: it hands in the rect it covers now and once
 # raised (ui/card_face.gd::shown_rect), and the one placement keeps the panel off it throughout.
 if button.lift_on_hover: entry.anchor_rect=button.shown_rect()
 _show_term(button,entry)

func _remove_local_panel(node_name: String) -> void:
 var panel=layout.get_node_or_null(node_name)
 if panel==null: return
 for key in candidate_buttons.keys():
  var button=candidate_buttons[key]
  if not is_instance_valid(button) or panel.is_ancestor_of(button): candidate_buttons.erase(key)
 panel.hide();layout.remove_child(panel);panel.queue_free()
 # The overlay's card column lives and dies with the detail column.
 if node_name=="EquipmentDetails": _remove_local_panel("BodyCardColumn")

func _refresh_body_details() -> void:
 DragTargets.clear(self)
 _remove_local_panel("EquipmentDetails");_remove_local_panel("RetainSelectionBar")
 _body_overlay_sync()
 if _body_overlay_mode()=="card" or (view.pending_retain and not _selecting_hand()): _body_details()
 if selected_card!="" and not _selecting_hand(): DragTargets.focus_bodies(self,{"card_uid":selected_card,"free":card_faces.get(selected_card,false),"version":view.version})

var _hand_key=[]
# 每卡缓存：uid → {button_id, key=[数据部分, 面选择位], data, sides={面: 值切片}, side=已应用面}。
# `button_id` 是唯一防"跨按钮实例复用旧切片"的守卫；离行 uid 由 `_hand_release_card` 删除。
var _hand_cards={}
# 行几何键（`_hand_place_row` 的唯一写入点写入）：顺序与张数未变时重排步一次都不调用。
var _hand_layout=[]

# 每卡窄键的唯一计算点：`view.hand` 行 ∪ `card_entry(type,uid)` ∪ 本地显示态（`card_faces`／选择态／
# pending）∪ locale。不整行深拷贝、不读节点、不读 View 级切片（候选／身体／装备／`card_costs`）；
# 字段取值与 `_hand_card_data` 同一先后（entry 覆盖 row），键与值不会两处取数。
# 返回 [数据部分, 面选择位]：翻面只动后一位，数据部分不变 ⇒ 该卡的值切片不重建（裁定 2 判据 ③）。
func _hand_card_key(row) -> Array:
 var uid=String(row.uid)
 var type=String(row.type)
 var entry=card_entry(type,uid)
 var availability=row.get("availability",{})
 var castings=entry.get("face_casting",row.get("face_casting",{}))
 var faces={}
 for side in ["bound","free"]:
  var mana=[]
  for item in entry.get("face_mana",row.get("face_mana",{})).get(side,[]):
   mana.append([String(item.get("kind","")),String(item.get("text","")),String(item.get("detail",""))])
  var face_cast=castings.get(side,{})
  faces[side]=[
   String(entry.get("face_names",row.get("face_names",{})).get(side,"")),
   bool(entry.get("free_faces",row.get("free_faces",{})).get(side,false)),
   String(entry.get("face_costs",row.get("face_costs",{})).get(side,row.get("cost",""))),
   mana,
   String(entry.get("face_type_names",row.get("face_type_names",{})).get(side,row.get("type_name",""))),
   String(entry.get("face_warnings",row.get("face_warnings",{})).get(side,"")),
   Array(entry.get("face_keywords",row.get("face_keywords",{})).get(side,[])).duplicate(),
   Array(entry.get("face_requirements",row.get("face_requirements",{})).get(side,[])).duplicate(),
   String(entry.get("face_effects",row.get("face_effects",{})).get(side,"")),
   bool(entry.get("cast_faces",row.get("cast_faces",{})).get(side,false)),
   String(face_cast.get("percent","")),String(face_cast.get("formula","")),
   _hand_availability_slice(availability.get(side,{})),
  ]
 var casting=entry.get("casting",row.get("casting",{}))
 var selection=[]
 if _selecting_hand():
  var choice=_hand_choice(uid)
  selection=[choice.is_empty(),not choice.is_empty() and bool(choice.get("valid",false))]
 var input=[
  uid,type,String(entry.get("name",row.get("name",""))),String(row.get("cost","")),
  bool(entry.get("single_face",row.get("single_face",false))),bool(entry.get("retained",row.get("retained",false))),
  bool(entry.get("unplayable",row.get("unplayable",false))),bool(row.get("chained",false)),
  String(entry.get("rarity",row.get("rarity",""))),String(entry.get("rarity_name",row.get("rarity_name",""))),
  String(entry.get("type_name",row.get("type_name",""))),
  int(row.get("draw_serial",0)),String(entry.get("note",row.get("note",""))),
  [String(casting.get("percent","")),String(casting.get("formula",""))],
  faces.bound,faces.free,String(selected_card)==uid,
  is_instance_valid(card_motion) and card_motion.pending_draws.has(uid),selection,String(localization.locale),
 ]
 return [input,int(bool(card_faces.get(uid,false)))]

# 手牌卡数据的唯一构造点：行切片 ⊕ `card_entry(type,uid)`（与 `_card` 的既有合并先后一致）。
func _hand_card_data(row) -> Dictionary:
 var data=row.duplicate()
 data.merge(card_entry(String(row.type),String(row.uid)),true)
 return data

# 每面值切片的唯一构造点（裁定 2 的"每 (card, side) 值切片"）：只读合并数据，
# 不读节点、不读 View 级切片；写进节点的取值都在这里定一次。
func _hand_face_slice(data: Dictionary, side: String) -> Dictionary:
 var names=data.get("face_names",{})
 var classification=String(data.get("face_type_names",{}).get(side,data.get("type_name","")))
 var spec=game.Cards.Rules.SPECS.get(data.get("type",""),{})
 if spec.has("bound_modes") or spec.get("wall_face",false): classification+=" · "+String(names.get(side,""))
 if spec.get("starting_card",false): classification+=" · "+String(data.get("rarity_name",""))
 var warning=String(data.get("face_warnings",{}).get(side,""))
 var effect=String(data.get("face_effects",{}).get(side,""))
 var keywords=data.get("face_keywords",{}).get(side,[])
 var copy=CardFace.separate_keywords(effect.replace(warning,"") if warning!="" else effect,keywords)
 if bool(data.get("retained",false)) and "保留" not in copy.keywords: copy.keywords.append("保留")
 var mana=[]
 for item in data.get("face_mana",{}).get(side,[]):
  mana.append([String(item.get("kind","")),String(item.get("text","")),String(item.get("detail",""))])
 var availability=data.get("availability",{})
 var face_availability=availability.get(side,{})
 var usable=bool(face_availability.get("usable",true))
 var slice={
  "rarity":String(data.get("rarity","")),
  "single_face":bool(data.get("single_face",false)),
  "chained":bool(data.get("chained",false)),
  "chosen":String(selected_card)==String(data.get("uid","")),
  "effect_free":bool(data.get("free_faces",{}).get(side,false)),
  "face_name":String(names.get(side,"")),
  "title":String(data.get("face_titles",{}).get(side,data.get("name",""))),
  "cost":String(data.get("face_costs",{}).get(side,data.get("cost",""))),
  "mana":mana,
  "classification":classification,
  "effect":String(copy.body),
  "warning":warning,
  "keywords":copy.keywords,
  "requirements":Array(data.get("face_requirements",{}).get(side,[])).duplicate(),
 }
 slice["availability"]="" if usable else String(face_availability.get("text",""))
 slice["dim"]=bool(face_availability.get("dim",false))
 return slice

# 节键真源（门禁与提交脏集共用）：[locale, 行态, 顺序, pending, {uid: 每卡窄键}]。
# 每卡窄键覆盖该卡渲染实际读取的全部透传字段与本地显示态；`version` 不进键。
func _hand_presentation_key() -> Array:
 var cards={}
 var order=[]
 var pending=[]
 if is_instance_valid(card_motion): pending=card_motion.pending_draws.keys()
 pending=pending.duplicate();pending.sort()
 for row in view.hand:
  var uid=String(row.uid)
  order.append(uid)
  cards[uid]=_hand_card_key(row)
 var state="climax" if bool(view.pressure.overloaded) else ("empty" if view.hand.is_empty() else "cards")
 # Last field: the restraint picker is open (the whole hand then wears hand.restraint_tint).
 return [String(localization.locale),state,order,pending,cards,_body_overlay_mode()=="restraint"]

func _hand_availability_slice(row) -> Array:
 if not (row is Dictionary): return [true,false,""]
 return [bool(row.get("usable",true)),bool(row.get("dim",false)),String(row.get("text",""))]

# 幂等守卫：键相等 ＋ 成员集／每 uid 单节点／该 uid 缓存与活按钮相符 ＋ 行态节点数一致。
# 它只回答"能不能零动作"，不回答"什么变了"（变化由 `_hand_row_plan` 的纯数据 diff 判定）。
# 一次整树扫描得到"每个 `HandCard_<uid>` 名字的活节点数"：逐 uid 单独 `find_children` 会被手牌张数
# 放大成每提交 N 次全树遍历（命中路径与计划路径都读它）；"每 uid 单节点"的守卫语义不变。
func _hand_node_counts() -> Dictionary:
 var counts={}
 for node in find_children("HandCard_*","",true,false):
  var name=String(node.name)
  counts[name]=int(counts.get(name,0))+1
 return counts

func _hand_key_hit(key) -> bool:
 if _hand_key!=key: return false
 if not find_children("ClimaxNarration","",true,false).is_empty(): return false
 var counts=_hand_node_counts()
 if view.hand.is_empty():
  return card_buttons.is_empty() and _hand_cards.is_empty() and counts.is_empty() and find_children("EmptyHand","",true,false).size()==1
 if not find_children("EmptyHand","",true,false).is_empty(): return false
 if card_buttons.size()!=view.hand.size(): return false
 for card in view.hand:
  var uid=String(card.uid)
  var button=card_buttons.get(uid)
  if not is_instance_valid(button) or not button.is_inside_tree(): return false
  var entry=_hand_cards.get(uid,{})
  if entry.is_empty() or int(entry.get("button_id",0))!=button.get_instance_id(): return false
  if int(counts.get("HandCard_"+uid,0))!=1: return false
 return true

# 释放的唯一入口：一次性清 `card_buttons`／`candidate_buttons`（含该按钮的键）／`card_faces`／
# `card_draw_serials`／`_hand_cards` 中该 uid 的记录，再释放节点。
func _hand_release_card(uid: String) -> void:
 var button=card_buttons.get(uid)
 card_buttons.erase(uid)
 # 清理不放在 `button!=null` 守卫内：按钮可能已被外部释放（同一引用比较仍成立），
 # 否则 `candidate_buttons` 会留下指向失效节点的悬空条目。
 for key in candidate_buttons.keys():
  if candidate_buttons[key]==button: candidate_buttons.erase(key)
 card_faces.erase(uid)
 card_draw_serials.erase(uid)
 _hand_cards.erase(uid)
 if not is_instance_valid(button): return
 var owner=button.get_parent()
 if owner!=null: owner.remove_child(button)
 button.queue_free()

# 建卡的唯一入口（步骤 2）：数据与键都取自同一条行（唯一数据构造点），登记进 `card_buttons`
# 与每卡缓存；行矩由步骤 3 的 `_hand_place_row` 写（几何只在那一个地方算）。
func _hand_mount_card(uid: String, row, picking: bool=false) -> void:
 if not (row is Dictionary) or row.is_empty(): return
 var data=_hand_card_data(row)
 var key=_hand_card_key(row)
 var side="free" if bool(card_faces.get(uid,false)) else "bound"
 # (A)③：该面的值切片只在这里构造一次，经 `_hand_apply_card` 的预构造参数交给唯一的面应用入口
 # （`_card` 对手牌路径不再自行应用面值，见其注释）。
 var slice=_hand_face_slice(data,side)
 var button=_card(data,Rect2(Vector2.ZERO,Vector2.ZERO),func(): _activate_card(uid),0.0,null,true,true,true,data)
 button.name="HandCard_"+uid
 card_buttons[uid]=button
 _hand_cards[uid]={"button_id":button.get_instance_id(),"key":key,"data":data,"sides":{},"side":""}
 _hand_apply_card(uid,data,key,slice,picking)

# 逐卡值更新的唯一写入点（步骤 1）：先按每卡窄键的数据部分判定该卡两面值切片是否要重建
# （裁定 2 判据 ③：数据部分不变则切片不重建、翻回已应用过的面零写入），需要时经
# `_refresh_card_face` 走同一份"全字段组合"（各 setter 值相同即早退，只写差字段），
# 随后写选择态／pending 这些卡级值字段。不读节点文本、不读 `game.state`。
func _hand_apply_card(uid: String, data: Dictionary, key: Array, prepared: Dictionary={}, picking: bool=false) -> void:
 var entry=_hand_cards.get(uid,{})
 var button=card_buttons.get(uid)
 if entry.is_empty() or not is_instance_valid(button): return
 if int(entry.get("button_id",0))!=button.get_instance_id(): return
 var sides=entry.get("sides",{})
 var stored=entry.get("key",[])
 if stored[0]!=key[0]: sides={}
 var side="free" if bool(card_faces.get(uid,false)) else "bound"
 var applied=String(entry.get("side",""))
 var previous=sides.get(applied) if applied!="" else null
 var target=sides.get(side)
 if target==null: target=prepared if not prepared.is_empty() else _hand_face_slice(data,side)
 # 面切换（换面本身必须写 `free_face`）或该面还没有已应用切片（挂载、数据部分变后缓存作废）⇒
 # 走同一份全字段组合，并把这份切片交给它（`_refresh_card_face` 的预构造参数）——每个
 # (card, side) 的值切片因此只构造一次。值没变的提交（如同一面重抽的 `draw_serial`）仍会走这一次
 # 组合，由各 setter 值相同即早退实现**零节点写**；本片判据是零节点增删，不是零 setter 调用。
 if applied!=side or previous==null: _refresh_card_face(button,data,target)
 sides[side]=target
 entry["sides"]=sides
 entry["side"]=side
 entry["key"]=[key[0],int(bool(card_faces.get(uid,false)))]
 entry["data"]=data
 var selecting=_selecting_hand()
 var choice=_hand_choice(uid) if selecting else {}
 var selectable=selecting and not choice.is_empty() and bool(choice.get("valid",false))
 if not selecting:
  for candidate in candidate_buttons.keys():
   if candidate_buttons[candidate]==button: candidate_buttons.erase(candidate)
 elif not choice.is_empty():
  candidate_buttons[display_key(choice.payload)]=button
 if button.get_meta("hand_selectable",false)!=selectable: button.set_meta("hand_selectable",selectable)
 if button.disabled!=(selecting and not selectable): button.disabled=selecting and not selectable
 var chosen=selectable if selecting else String(selected_card)==uid
 if button.chosen!=chosen: button.chosen=chosen;button.queue_redraw()
 var unique=not uid.begins_with("reward_")
 if selecting or bool(data.get("unplayable",false)) or bool(data.get("chained",false)) or not unique:
  if not button.drag_payload.is_empty(): button.drag_payload={}
 else:
  var payload={"card_uid":uid,"free":bool(card_faces.get(uid,false)),"version":view.version}
  if button.drag_payload.get("card_uid","")!=uid or bool(button.drag_payload.get("free",false))!=bool(payload.free) or int(button.drag_payload.get("version",-1))!=int(payload.version): button.drag_payload=payload
 # `dim` 只从本面值切片读（唯一构造点），不再从原始数据二次计算。
 var dim=bool(target.get("dim",false))
 # 选择态沿用本片之前的规则：可选中＝纯白（不看 `dim`），不可选中＝0.45；只有非选择态按 `dim` 暗显。
 # 脱缚选择界面打开时（`picking`，由行键末位给出；选择态下该界面不会打开）整手一律 `hand.restraint_tint`。
 var tint=Palette.color(&"hand.unselectable_tint") if selecting and not selectable else (Palette.color(&"hand.restraint_tint") if picking else (Palette.color(&"hand.dim_tint") if dim and not selecting else Color.WHITE))
 if button.modulate!=tint: button.modulate=tint
 var hidden=is_instance_valid(card_motion) and card_motion.pending_draws.has(uid)
 if button.visible==hidden: button.visible=not hidden

# 纯数据 diff 的唯一计算点（步骤 0）：只比投影与本地显示态，不读节点文本、不读 `game.state`。
# `row` 是 `_hand_presentation_key` 的行键（唯一生产者），形状按该函数返回值直接取用。
func _hand_row_plan(row) -> Dictionary:
 var keys=row[4]
 var order=row[2]
 var state=String(row[1])
 var previous=String(_hand_key[1]) if _hand_key.size()>1 else ""
 var counts=_hand_node_counts()
 var registered={}
 var broken=[]
 for uid in card_buttons.keys():
  var button=card_buttons[uid]
  if not is_instance_valid(button) or not button.is_inside_tree() or int(counts.get("HandCard_"+String(uid),0))!=1:
   broken.append(String(uid));continue
  registered[String(uid)]=button
 var members={}
 var rows={}
 for card in view.hand:
  var uid=String(card.uid)
  members[uid]=true
  rows[uid]=card
 var changed=[]
 var picking=bool(row[5])
 var picking_flipped=_hand_key.size()<=5 or bool(_hand_key[5])!=picking
 for uid in members:
  if not registered.has(uid) or broken.has(uid): continue
  var entry=_hand_cards.get(uid,{})
  if not entry.has("key") or picking_flipped: changed.append(uid);continue
  # 边界 ②：牌型变（同 uid 换 type）只重建该 uid，不提供 `CardFace.symbol` 的原地变更。
  var cached=entry.key
  var fresh=keys.get(uid,[])
  if String(cached[0][1])!=String(fresh[0][1]):
   broken.append(uid)
   continue
  if cached!=fresh: changed.append(uid)
 var removed=[]
 for uid in registered.keys()+_hand_cards.keys():
  if not members.has(String(uid)) and not removed.has(String(uid)): removed.append(String(uid))
 for uid in broken:
  if not removed.has(uid): removed.append(uid)
 var added=[]
 for uid in members:
  if not registered.has(uid): added.append(uid)
 # 只有成员才会被挂载：`broken` 里的非成员（按钮被外部释放且已离行）只进 `removed`，
 # 否则 `_hand_mount_card(uid,rows[uid])` 会拿到 null 行。
 for uid in broken:
  if members.has(uid) and not added.has(uid): added.append(uid)
 var data={}
 for uid in changed: data[uid]=_hand_card_data(rows[uid])
 var empty_nodes=find_children("EmptyHand","",true,false).size()
 var climax_nodes=find_children("ClimaxNarration","",true,false).size()
 var row_broken=false
 if state=="cards": row_broken=empty_nodes>0 or climax_nodes>0
 elif state=="empty": row_broken=empty_nodes!=1 or climax_nodes>0 or not card_buttons.is_empty()
 else: row_broken=climax_nodes!=1 or empty_nodes>0 or not card_buttons.is_empty()
 return {"changed":changed,"removed":removed,"added":added,"broken":broken,"data":data,"keys":keys,"rows":rows,"order":order,"picking":picking,"row_state":state,"row_reset":state!=previous or row_broken,"layout_changed":order!=_hand_layout or not added.is_empty() or not removed.is_empty()}

# 行态（cards／empty／climax）的唯一切换点：行态变了才先逐卡释放（`_unload_hand_section` 经
# `_hand_release_card`，卡的节点销毁只有这一条路径），再清行态节点并按目标行态挂起；
# 目标仍是 cards 时只清残留行态节点，不动存活成员（失灵修复不得退回整行重建）。
func _hand_reset_row(state: String) -> void:
 var previous=String(_hand_key[1]) if _hand_key.size()>1 else ""
 if previous!=state: _unload_hand_section()
 for node in find_children("EmptyHand","",true,false)+find_children("ClimaxNarration","",true,false):
  if not is_instance_valid(node): continue
  var owner=node.get_parent()
  if owner!=null: owner.remove_child(node)
  node.queue_free()
 if state=="empty":
  var empty=_label("手牌已用完",19,Palette.color(&"text.muted"));empty.name="EmptyHand"
  _place(empty,Rect2(battle_regions.hand_transit.position.x,749,battle_regions.hand_transit.size.x,45))
 elif state=="climax": _climax_narration()
 _hand_layout=[]

func _unload_hand_section() -> void:
 for uid in _hand_cards.keys()+card_buttons.keys(): _hand_release_card(String(uid))

# A newly drawn card shows the face it was dealt on. render and the local hand
# section share this one sync; without it a local refresh keeps the face of the
# previous draw (stale free/bound) because nothing else writes card_faces.
func _sync_card_faces() -> void:
 for card in view.hand:
  if card_draw_serials.get(card.uid,-1)!=card.draw_serial:
   card_draw_serials[card.uid]=card.draw_serial
   card_faces[card.uid]=card.draw_free

# Every live drag source carries the version of the View it was built from, and a section
# key hit keeps its buttons across a version bump, so the display refreshes that field for
# all of them after each presentation (the same in-place style _refresh_card_face uses for
# the free face). A drag started afterwards therefore carries the current version, while a
# stale payload - set by hand, or overtaken by a state change during the drag - still fails
# the drop guards, which compare the payload against the live View
# (docs/spec/release-interface.md「共享目标查询」).
func _sync_drag_versions() -> void:
 for button in card_buttons.values()+candidate_buttons.values():
  if not is_instance_valid(button): continue
  var payload=button.get("drag_payload")
  if not (payload is Dictionary) or payload.is_empty(): continue
  payload["version"]=view.version
  button.set("drag_payload",payload)
 # The action tree's rows stand for this View too: a changed row rebuilt its leaf already.
 var tree=_action_tree()
 if tree!=null: tree.version=int(view.version)

# 手牌行的唯一例程（`present` 局部路径与 `render` 全量路径共用）。固定顺序：
# 拦截（行键＋纯数据 diff）→ 逐卡值更新 → 成员增删（先删后增）→ 重排（几何/顺序未变则零调用）。
func _hand() -> void:
 _sync_card_faces()
 var key=_hand_presentation_key()
 if _hand_key_hit(key): return
 var plan=_hand_row_plan(key)
 if plan.row_reset:
  _hand_reset_row(String(plan.row_state))
  if String(plan.row_state)!="cards":
   _hand_key=key
   return
 for uid in plan.changed: _hand_apply_card(String(uid),plan.data[uid],plan.keys[uid],{},bool(plan.picking))
 # 同行内"删＋增"（守卫修复／牌型变）保留该卡已显示的面：释放会擦 `card_faces`，
 # 故在释放前取值、在挂载前回填（挂载按 `card_faces` 定面）。
 var kept_faces={}
 for uid in plan.broken: kept_faces[String(uid)]=bool(card_faces.get(String(uid),false))
 for uid in plan.removed: _hand_release_card(String(uid))
 for uid in plan.added:
  if kept_faces.has(String(uid)): card_faces[String(uid)]=kept_faces[String(uid)]
 for uid in plan.added: _hand_mount_card(String(uid),plan.rows[uid],bool(plan.picking))
 if plan.layout_changed: _hand_place_row(plan.order)
 _hand_key=key

# 行几何与位置的唯一写入点：顺序／张数／（常量）卡面尺寸未变 ⇒ 调用方连这一步都不走。
func _hand_place_row(order) -> void:
 var dimensions=CardFace.dimensions(battle_regions.hand_card_height)
 var slots=HandFan.slots(order.size(),battle_regions.hand_transit,dimensions)
 for index in range(order.size()):
  var button=card_buttons.get(String(order[index]))
  if not is_instance_valid(button): continue
  if button.size!=dimensions: button.size=dimensions
  button.position=slots[index].position
  button.home=button.position
  button.pivot_offset=Vector2(dimensions.x/2,dimensions.y)
  button.resting_angle=slots[index].rotation
  button.rotation=button.resting_angle
  button.hover_zoom=CardFace.HOVER_ZOOM
 _hand_layout=order.duplicate()

# A panel over the hand area keeps its right edge and starts no further left than the hand band, clear of
# the bottle and the keys beside it.
func _beside_bottle(rect: Rect2) -> Rect2:
 var left=maxf(rect.position.x,battle_regions.card_band.position.x)
 return Rect2(left,rect.position.y,rect.end.x-left,rect.size.y)

func _climax_narration() -> void:
 var panel=_panel(_beside_bottle(Rect2(530,636,790,138)));panel.name="ClimaxNarration"
 var style=_style(Palette.color(&"narration.climax_bg"),Palette.color(&"resource.pleasure").darkened(0.35),12);style.shadow_size=5
 panel.add_theme_stylebox_override("panel",style)
 var column=VBoxContainer.new();column.add_theme_constant_override("separation",9);panel.add_child(column)
 var title=_label("高潮",21,Palette.color(&"resource.pleasure"));title.name="ClimaxNarrationTitle";column.add_child(title)
 var text=str(view.climax.get("text",""))
 var body=_label(text,16,Palette.color(&"text.body"));body.name="ClimaxNarrationText";body.visible=text!="";column.add_child(body)

var _resource_key=[]

func _resource_presentation_key() -> Array:
 var bind=[]
 if view.guard_bind.is_empty():
  bind=[true]
 else:
  bind=[false,view.guard_bind.value,view.guard_bind.maximum,String(view.guard_bind.get("detail",""))]
 var turn=TargetQueries.facts(view,"flow").map(func(c):return [String(c.payload.kind),String(c.label),bool(c.valid),String(c.reason)])
 var transfers=TargetQueries.facts(view,"flask").map(func(c):return [String(c.payload.op),bool(c.valid),String(c.reason)])
 var surrender=[] if TargetQueries.find(view,"surrender").is_empty() else [surrender_version==view.version]
 return [localization.locale,view.energy,view.mana,view.temporary_mana,view.mana_max,view.pressure.value,view.pressure.maximum,bind,view.powers.size(),view.draw_count,view.discard_count,String(view.phase),String(view.casting.percent),
  bool(view.mana_flask.available),view.mana_flask.mana,transfers,turn,String(view.run_header.turn),bool(view.end_turn_locked),surrender]

# The controls the section always has on this page stand where they belong: a refresh then writes into
# them. The turn keys come and go with their rows and are settled by _build_turn_keys.
func _resource_controls_stand() -> bool:
 if not is_instance_valid(layout): return false
 var stage=actor_targets.has("hero")
 var wanted={"MainResourcePanel":not stage,"ResourceToolsPanel":not stage}
 if _has_turn_controls():
  for id in ["EnergyMedallion","EnergyMedallion/EnergyValue","DrawPileButton","DiscardPileButton"]: wanted[id]=true
  wanted["OpenPowers"]=view.phase=="battle"
 if stage:
  for id in ["ManaFlask","ManaFlask/FlaskManaValue","ManaFlask/FlaskDeposit","ManaFlask/FlaskWithdraw"]: wanted[id]=bool(view.mana_flask.available)
 if wanted.keys().any(func(id):return layout.has_node(id)!=wanted[id]): return false
 return not is_instance_valid(end_button) or end_button==layout.get_node_or_null("EndTurnButton")

func _resource_key_hit(key) -> bool:
 if _resource_key!=key or not _resource_controls_stand(): return false
 for c in TargetQueries.facts(view,"flow"):
  var button=layout.get_node_or_null(_flow_node(String(c.payload.kind)))
  if button==null or candidate_buttons.get(display_key(c.payload))!=button: return false
 return layout.has_node("SurrenderButton")!=TargetQueries.find(view,"surrender").is_empty()

func _unload_resource_direct(node: Node) -> void:
 if not is_instance_valid(node): return
 if node==end_button: end_button=null
 for key in candidate_buttons.keys():
  var button=candidate_buttons[key]
  if not is_instance_valid(button) or button==node or node.is_ancestor_of(button):
   candidate_buttons.erase(key)
 var owner=node.get_parent()
 if owner!=null: owner.remove_child(node)
 node.queue_free()

func _unload_resource_section() -> void:
 if not is_instance_valid(layout): return
 var named=["MainResourcePanel","ResourceToolsPanel","ManaFlask","EnergyMedallion","OpenPowers","DrawPileButton","DiscardPileButton","EndTurnButton","SurrenderButton","SidebarGuardBindTarget","ResourceTurnDivider"]
 var doomed=[]
 for node in layout.get_children():
  var n=String(node.name)
  if n in named or n.begins_with("MainOverload") or n.begins_with("MainMana") or n.begins_with("MainGuardBind") or n.begins_with("FlowButton_"):
   doomed.append(node)
 for node in doomed:
  _unload_resource_direct(node)
 if not is_instance_valid(end_button): end_button=null

# A commit changes numbers, words and which key is greyed: those are written into the standing controls,
# so hover, focus and a touch selection outlive it. Only a damaged section is taken down and built anew.
func _refresh_resource_section() -> void:
 if _resource_key_hit(_resource_presentation_key()):
  return
 if not _resource_controls_stand(): _unload_resource_section()
 _build_resource_bar(true)
 # Hero-stage meters stay outside the sidebar unload set; the same routine the full
 # battle scene calls keeps them current instead of a second creation site.
 _sync_hero_stage_meters()

func _has_turn_controls() -> bool:
 return view.hogtie_recovery or (not show_route and view.phase in ["battle","prepare","rest","prison"])

func _build_resource_bar(include_tools: bool=true) -> void:
 # The left resource frame stays on every page without the battle scene (map, event, shop
 # sidebar, inspection); the battle scene (its hero drop target registered this render) shows
 # pleasure and capture in the portrait column (_sync_hero_stage_meters) and its mana in the bottle.
 if not actor_targets.has("hero"):
  var resource_back=Panel.new();resource_back.mouse_filter=Control.MOUSE_FILTER_IGNORE
  resource_back.name="MainResourcePanel"
  var resource_style=Palette.hud_surface(true)
  resource_back.add_theme_stylebox_override("panel",resource_style)
  _place(resource_back,Rect2(0,599,375,96))
  if include_tools:
   var tool_back=Panel.new();tool_back.mouse_filter=Control.MOUSE_FILTER_IGNORE
   var tool_style=Palette.hud_surface(true)
   tool_back.add_theme_stylebox_override("panel",tool_style)
   tool_back.name="ResourceToolsPanel"
   _place(tool_back,Rect2(0,699,375,201))
  if _has_turn_controls():
   var divider=ColorRect.new();divider.name="ResourceTurnDivider";divider.color=Palette.color(&"resource_bar.turn_divider");divider.mouse_filter=Control.MOUSE_FILTER_IGNORE
   _place(divider,Rect2(160,781,199,1))
  var meters=[
   {"id":"MainOverload","label":"快感","value":view.pressure.value,"maximum":view.pressure.maximum,"color":Palette.color(&"resource.pleasure")},
   {"id":"MainMana","label":"魔力","value":view.mana,"maximum":view.mana_max,"color":Palette.color(&"resource.mana")}]
  if not view.guard_bind.is_empty():
   meters.append({"id":"MainGuardBind","label":"捕缚","value":view.guard_bind.value,"maximum":view.guard_bind.maximum,"color":Palette.color(&"state.danger")})
  var row_height=resource_back.size.y/meters.size()
  var bar_height=24.0 if meters.size()==2 else 17.0
  for i in range(meters.size()):
   var meter=meters[i]
   var center=resource_back.position.y+row_height*(i+0.5)
   var caption=_label(meter.label,13,meter.color);caption.name=meter.id+"Caption"
   caption.autowrap_mode=TextServer.AUTOWRAP_OFF
   caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
   _place(caption,Rect2(18,center-12,64,24))
   _resource_meter(meter.id,Rect2(90,center-bar_height/2,269,bar_height),meter.value,meter.maximum,meter.color)
   if meter.id=="MainGuardBind": _guard_bind_drop_target(Rect2(12,center-14,351,28),"SidebarGuardBindTarget")
  var mana_bar=find_child("MainMana",true,false)
  mana_bar.mouse_filter=Control.MOUSE_FILTER_STOP;mana_bar.tooltip_text="嘴部施法成功率 · "+view.casting.percent+"\n临时魔力优先抵扣法术和卡牌耗魔，上限无限；存瓶使用自身魔力；购物使用自身或魔瓶魔力。本场结束清空。"
  _show_mana(view.mana)
 if include_tools: preload("res://ui/mana_flask.gd").build(self)
 if _has_turn_controls():
  _build_energy_and_piles()
  _build_turn_keys()
 _resource_key=_resource_presentation_key()

# Energy, the powers key and the two piles of the battle scene. Details go through
# ui/battle/detail_hint.gd::attach; every rect comes from battle_regions.
func _build_energy_and_piles() -> void:
 var coarse=bool(battle_regions.coarse)
 var orb=layout.get_node_or_null("EnergyMedallion")
 if orb==null:
  orb=TextureRect.new();orb.name="EnergyMedallion";orb.mouse_filter=Control.MOUSE_FILTER_STOP
  orb.texture=preload("res://assets/ui/energy-medallion.svg");orb.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;orb.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
  _place(orb,battle_regions.energy)
  var energy=_label("",43 if coarse else 34,Palette.color(&"text.body"));energy.name="EnergyValue"
  energy.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;energy.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
  _place(energy,Rect2(Vector2.ZERO,orb.size),orb)
  DetailHint.attach(orb,func():return {"label":"能量","detail":"能量上限：%d。每回合恢复至上限，再结算额外能量与惩罚。" % view.energy_max},&"info")
 orb.get_node("EnergyValue").text=str(view.energy)
 if view.phase=="battle":
  var powers=layout.get_node_or_null("OpenPowers")
  if powers==null:
   powers=_bottom_key("OpenPowers",battle_regions.powers_transit,func():_open_drawer("show_deck","powers"),Palette.color(&"accent.primary"))
  _write_key(powers,"能力区 · %d" % view.powers.size(),20 if coarse else 15)
 for pile in [["DrawPileButton","抽牌堆","draw",view.draw_count,battle_regions.draw_pile],["DiscardPileButton","弃牌堆","discard",view.discard_count,battle_regions.discard_pile]]:
  var button=layout.get_node_or_null(pile[0])
  if button==null:
   button=_bottom_key(pile[0],pile[4],func():_open_drawer("show_deck",pile[2]),Palette.color(&"accent.primary"))
   button.icon=preload("res://assets/ui/draw-pile.svg");button.expand_icon=true
   button.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER;button.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
   button.add_theme_constant_override("icon_max_width",52 if coarse else 28)
   # The one picture of a pile: full colour for the cards to come, muted for the spent ones.
   if pile[2]=="discard":
    for state in ["normal","hover","pressed","hover_pressed","focus"]: button.add_theme_color_override("icon_%s_color" % state,Palette.color(&"text.muted"))
   DetailHint.attach(button,func():return {"label":pile[1],"detail":"%d张" % (view.draw_count if pile[2]=="draw" else view.discard_count)},&"nav")
  _write_key(button,str(pile[3]),24 if coarse else 16)

# The right column: the turn key with the round under its words, and below it either another way on
# (ending a preparation or a rest) or the surrender, which never stand together. A key whose row is gone goes too.
func _build_turn_keys() -> void:
 var coarse=bool(battle_regions.coarse)
 var standing=[]
 for c in TargetQueries.facts(view,"flow"):
  var kind=String(c.payload.kind);var ends=kind=="end";var id=_flow_node(kind)
  standing.append(id)
  var button=layout.get_node_or_null(id)
  if button==null:
   button=_bottom_key(id,battle_regions.end_turn if ends else battle_regions.surrender,func():_press_flow(kind),Palette.color(&"accent.focus") if ends else Palette.color(&"accent.primary"))
   if ends: _add_round_line(button,coarse)
  candidate_buttons[display_key(c.payload)]=button
  _write_key(button,c.label,(24 if coarse else 20) if ends else (22 if coarse else 16))
  if not ends: continue
  end_button=button
  button.disabled=not c.valid;button.tooltip_text=c.reason
  var turn=button.get_node("EndTurnRound")
  localization.write(turn,&"text",String(view.run_header.turn))
  turn.add_theme_color_override("font_color",Palette.color(&"button.disabled_text") if button.disabled else Palette.color(&"text.on_accent"))
  var seal=button.get_node_or_null("EndTurnLockPattern")
  if view.end_turn_locked and seal==null:
   seal=TextureRect.new();seal.name="EndTurnLockPattern"
   seal.texture=preload("res://assets/ui/end-turn-locked.svg")
   seal.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;seal.stretch_mode=TextureRect.STRETCH_SCALE
   seal.mouse_filter=Control.MOUSE_FILTER_IGNORE
   _place(seal,Rect2(Vector2.ZERO,button.size),button)
  elif not view.end_turn_locked and seal!=null:
   button.remove_child(seal);seal.queue_free()
 if not TargetQueries.find(view,"surrender").is_empty():
  standing.append("SurrenderButton")
  if not layout.has_node("SurrenderButton"):
   var button=_bottom_key("SurrenderButton",battle_regions.surrender,_press_surrender,Palette.color(&"state.danger"),"quiet")
   button.add_theme_color_override("font_color",Palette.color(&"state.danger"))
  _write_surrender()
 for node in layout.get_children():
  var id=String(node.name)
  if (id in ["EndTurnButton","SurrenderButton"] or id.begins_with("FlowButton_")) and id not in standing: _unload_resource_direct(node)

func _flow_node(kind: String) -> String:
 return "EndTurnButton" if kind=="end" else "FlowButton_"+kind

# A press acts on the row of the View on the page: the standing key outlives the rows it was built with.
func _press_flow(kind: String) -> void:
 var row=TargetQueries.find(view,"flow",{"kind":kind})
 if not row.is_empty(): command_router.emit(kind,row)

# The first press only asks: it changes the standing key without a commit or a render.
func _press_surrender() -> void:
 if surrender_version!=view.version:
  surrender_version=view.version
  _write_surrender()
  return
 surrender_version=-1
 var row=TargetQueries.find(view,"surrender")
 if not row.is_empty(): command_router.emit(String(row.payload.get("kind","")),row)

func _write_surrender() -> void:
 _write_key(layout.get_node("SurrenderButton"),"确定要投降吗" if surrender_version==view.version else "投降",22 if battle_regions.coarse else 16)

# A key of the bottom area keeps the whole rect of its region whatever its words: narrow side margins
# leave the room to them.
func _bottom_key(id: String, rect: Rect2, fn: Callable, color: Color, role: String="default") -> Button:
 var button=_button("",fn,color);button.name=id
 if id=="EndTurnButton": Palette.style_button(button,Palette.color(&"accent.primary"),"primary")
 elif role!="default": Palette.style_button(button,color,role)
 for state in ["normal","hover","pressed","focus","disabled"]:
  var style=button.get_theme_stylebox(state)
  style.content_margin_left=4;style.content_margin_right=4;style.content_margin_top=4;style.content_margin_bottom=4
 button.clip_text=true
 _place(button,rect)
 return button

func _add_round_line(button: Button, coarse: bool) -> void:
 var font_size=18 if coarse else 13
 var line=_label("",font_size,Palette.color(&"text.on_accent"));line.name="EndTurnRound"
 line.autowrap_mode=TextServer.AUTOWRAP_OFF;line.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;line.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 var tall=line.get_theme_font("font").get_height(font_size)
 _place(line,Rect2(0,button.size.y-tall-(14.0 if coarse else 3.0),button.size.x,tall),button)
 # The words of the key stand in what the round leaves above it.
 for state in ["normal","hover","pressed","focus","disabled"]: button.get_theme_stylebox(state).content_margin_bottom=button.size.y-line.position.y
 button.get_theme_stylebox("normal").content_margin_top=4

# Writes the words of a bottom key and fits them to its room: one line while the font stays readable,
# otherwise the largest font whose wrapped lines fit, never below the floor. Words that did not change
# keep their fit.
func _write_key(button: Button, words: String, from: int) -> void:
 var before=button.text
 localization.write(button,&"text",words)
 if button.text==before: return
 var place=Rect2(button.position,button.size)
 var margins=button.get_theme_stylebox("normal")
 var room=place.size-Vector2(margins.get_margin(SIDE_LEFT)+margins.get_margin(SIDE_RIGHT),margins.get_margin(SIDE_TOP)+margins.get_margin(SIDE_BOTTOM))
 var font=button.get_theme_font("font");var least=maxi(BUTTON_FONT_FLOOR,roundi(from*0.75))
 var fitted=Palette.fit_font_size(font,button.text,room.x,from,least)
 var wraps=font.get_string_size(button.text,HORIZONTAL_ALIGNMENT_LEFT,-1,fitted).x>room.x
 if wraps:
  fitted=from
  while fitted>BUTTON_FONT_FLOOR:
   var block=font.get_multiline_string_size(button.text,HORIZONTAL_ALIGNMENT_CENTER,room.x,fitted)
   if block.x<=room.x and block.y<=room.y: break
   fitted-=1
 button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART if wraps else TextServer.AUTOWRAP_OFF
 button.add_theme_font_size_override("font_size",fitted)
 button.size=place.size;button.position=place.position

func _bottom_controls(include_tools: bool=true) -> void:
 _build_resource_bar(include_tools)
 if not show_route and _action_rail_phase(): _refresh_posture_section()

func _meter_value_text(id: String, value: float, maximum: float) -> String:
 if id in MANA_BARS: return _mana_text(value,view.temporary_mana,maximum)
 return "%s/%s" % [game.number(value),game.number(maximum)]

# The mana bars: in the resource frame and under the hero.
const MANA_BARS=["MainMana","HeroMana"]

# The one wording of a mana amount: the own part and, only while there is any, "+" the temporary part. The
# bottle writes the two on lines of their own, a bar writes them before its maximum (_mana_text).
func _mana_parts(own: float, temporary: float) -> Array:
 return [game.number(own),"+"+game.number(temporary) if temporary>0 else ""]

func _mana_text(own: float, temporary: float, maximum: float) -> String:
 return "".join(_mana_parts(own,temporary))+"/"+game.number(maximum)

# The bottle (ui/mana_flask.gd::show_mana) and the mana bars: their animation and the last write of every
# refresh. A bar is built and synced before it (_resource_meter, _sync_stage_meter); the stock off the battle
# scene and the shop's balances are written where they are built (ui/mana_flask.gd::build, ui/shop_screen.gd).
# All of them format an amount with game.number.
# `shown` is where the number animation stands (ui/resource_feedback.gd) and moves fills and liquid; the
# words and the temporary part state the committed amounts.
func _show_mana(shown: float) -> void:
 if not is_instance_valid(layout): return
 for id in MANA_BARS:
  var bar=layout.get_node_or_null(id)
  if bar==null: continue
  bar.value=shown
  _mark_temporary_mana(bar)
  layout.get_node(id+"Value").text=_mana_text(view.mana,view.temporary_mana,view.mana_max)
 preload("res://ui/mana_flask.gd").show_mana(self,shown)

# The temporary part of a mana bar follows the own part in its own colour and ends with the bar.
func _mark_temporary_mana(bar: ProgressBar) -> void:
 var part=bar.get_node_or_null("TemporaryMana")
 if part==null:
  part=Panel.new();part.name="TemporaryMana";part.mouse_filter=Control.MOUSE_FILTER_IGNORE
  var fill=StyleBoxFlat.new();fill.bg_color=Palette.color(&"resource.mana_temporary");fill.set_corner_radius_all(3)
  part.add_theme_stylebox_override("panel",fill)
  bar.add_child(part)
 var unit=bar.size.x/maxf(bar.max_value,0.001)
 part.visible=view.temporary_mana>0 and bar.value<bar.max_value
 part.position=Vector2(bar.value*unit,0);part.size=Vector2(minf(view.temporary_mana,bar.max_value-bar.value)*unit,bar.size.y)

func _resource_meter(id: String, rect: Rect2, value: float, maximum: float, color: Color, caption: String="") -> void:
 if caption!="":
  var label=_label(caption,13,color);label.name=id+"Caption"
  _place(label,Rect2(rect.position-Vector2(0,21),Vector2(rect.size.x,19)))
 var bar=_bar(value,maximum,color);bar.name=id
 _place(bar,rect)
 var number_label=_label(_meter_value_text(id,value,maximum),11 if caption=="" else 13,Palette.color(&"text.body"))
 number_label.name=id+"Value";number_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 number_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 number_label.autowrap_mode=TextServer.AUTOWRAP_OFF;number_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
 _outline_bar_number(number_label)
 _place(number_label,Rect2(rect.position+Vector2(0,(rect.size.y-22)/2),Vector2(rect.size.x,22)))

static var _bar_number_font: FontVariation

# A bar number (mana, pleasure and capture meters, enemy health) sits over both the fill and the empty
# track, so it keeps its text colour and carries one full dark outline instead of a one-sided shadow.
# Its strokes are emboldened: a thin stroke is mostly antialiased edge, and blended into the dark
# outline it reads grey over a light fill; the bolder stroke keeps centre pixels at the text colour.
# The outline is wide because only part of outline_size lands outside the stroke; a narrow one leaves
# an antialiased rim that is no darker than the fill.
# The font is 2 px above the label size so the bolder digit still has bright centre pixels at 1280x720.
# The variation is shared and every override is set once when the label is built; a refresh only
# rewrites the text.
func _outline_bar_number(label: Label) -> void:
 if _bar_number_font==null:
  _bar_number_font=FontVariation.new()
  _bar_number_font.base_font=Palette.UI_FONT
  _bar_number_font.variation_embolden=1.8
 label.add_theme_font_override("font",_bar_number_font)
 label.add_theme_font_size_override("font_size",label.get_theme_font_size("font_size")+2)
 label.add_theme_color_override("font_outline_color",Palette.color(&"resource_bar.number_shadow"))
 label.add_theme_constant_override("outline_size",7)

func _body_at(slot: String) -> Dictionary:
 return TargetQueries.body_at(view,slot)

# A card's rows on a part, read through the one row source of a part (_part_rows); kept as the
# card-shaped name the detail column and its presentation key call.
func _body_card_actions(slot: String, uid: String) -> Array:
 return _part_rows(slot,{"card_uid":uid})

func _body_drawer() -> void:
 layout.body_sidebar(self)
 _body_overlay_sync()
 if _body_overlay_mode()=="card" or (view.pending_retain and not _selecting_hand()): _body_details()

# Overlay mode is derived, never stored: pick (a non-card source such as the hook picks a part),
# restraint (the source aims at restraints, or only looks at them) or card (the selected card aims at
# body parts). "" means closed. A drag never opens it.
func _body_overlay_mode() -> String:
 # The changes on show stand before every choice: no input reaches one until they are over.
 if not restraint_show.is_empty(): return "restraint" if is_instance_valid(layout) else ""
 if _selecting_hand() or not is_instance_valid(layout): return ""
 if player_pick: return "pick"
 if not show_body: return ""
 var source=_restraint_source()
 # A card that aims at restraints opens the restraint picker instead of the part menu.
 if selected_card!="": return "restraint" if not _restraint_offers(source).is_empty() else "card"
 # A bare-hand release shows every piece, usable or not, so its rows do not decide the mode; once its
 # version is gone the layer is closed, never turned into a look (_expire_manual_pick then drops it).
 if manual_pick_version>=0: return "restraint" if not source.is_empty() and _has_restraints() else ""
 # A parked fireball with rows, or looking, which needs neither rows nor anything worn. Only a fireball
 # whose view version is gone names no source: its layer closes with the selection.
 return "restraint" if not source.is_empty() else ""

# Whether a fireball is parked on the keyboard selection (ui/keyboard_input.gd::fireball_source),
# whatever its view version. The one predicate over that state: ui/main.gd::_restraint_source is
# the only reader that also needs the version (a stale one names no source).
func _fireball_parked() -> bool:
 return is_instance_valid(keyboard_input) and not keyboard_input.fireball_source().is_empty()

# Whether anything is worn at all: equipment, link ropes, collars and special pieces alike. Reads the
# fixed list of body groups only.
func _has_restraints() -> bool:
 return view.get("body_groups",[]).any(func(body):return not body.get("targets",{}).is_empty())

# The only writer of manual_pick_version (-1 = no bare-hand pick).
func _set_manual_pick_version(version: int) -> void:
 manual_pick_version=version

# Runs once per frame while a bare-hand pick is recorded: another source, another version or phase, or
# a closed layer ends it, so no later look ever starts from it. A layer it still held closes with it,
# before the frame is drawn.
func _expire_manual_pick() -> void:
 if manual_pick_version<0 or view.is_empty(): return
 var current=manual_pick_version==int(view.version) and _action_rail_phase()
 if current and show_body and selected_card=="": return
 if show_body and selected_card=="" and _close_body_overlay(): _body_overlay_sync()
 _set_manual_pick_version(-1)

# The region tab on show: the inspected body's region, else the newest hinted region, else the
# first region.
func _body_overlay_region() -> String:
 var region=_body_region_for(selected_slot)
 if region!="": return region
 if not expanded_body_regions.is_empty(): return String(expanded_body_regions.back())
 var ordered=_ordered_body_regions()
 return "" if ordered.is_empty() else String(ordered[0].id)

func _body_region_for(slot: String) -> String:
 return BodyOverlay.region_for(view,String(_body_at(slot).get("id",slot)))

func _ordered_body_regions() -> Array:
 return BodyOverlay.ordered_regions(view)

func _body_region_text(region: Dictionary) -> String:
 return BodyOverlay.region_text(region)

# The only writer of the overlay node: opens, reconfigures or removes it to match the derived
# mode, then rebuilds the body_buttons index (dock badges, overridden by overlay tabs/parts).
# Local path: never renders, so a drag in progress keeps its hand controls.
func _body_overlay_sync(usable=null) -> void:
 if not is_instance_valid(layout): return
 var mode=_body_overlay_mode()
 var overlay=layout.get_node_or_null("BodyOverlay")
 var picker=layout.get_node_or_null("RestraintPicker")
 if picker!=null and mode!="restraint":
  picker.hide();layout.remove_child(picker);picker.queue_free();picker=null
 if overlay!=null and mode in ["","restraint"]:
  overlay.hide();layout.remove_child(overlay);overlay.queue_free();overlay=null
 # A detail card is pinned only while the picker looks; every other source or a closed layer ends it.
 if mode!="restraint" or String(_restraint_source().get("kind",""))!="inspect": _set_restraint_pinned("")
 # The portrait column draws no portrait while the picker shows its own centred instance.
 if is_instance_valid(layout.body): layout.body.get_node("Canvas/EquipmentPortrait").visible=mode!="restraint"
 var raised=_battle_filter_sync()
 if mode=="restraint":
  if picker==null:
   picker=RestraintPicker.new();picker.name="RestraintPicker";picker.z_index=170
   layout.add_child(picker)
  var source=_restraint_source()
  var frames=_restraint_frames(source)
  var hand=view.hand.filter(func(c):return c.uid==selected_card)
  var manual=String(source.get("kind",""))=="manual"
  var looking=String(source.get("kind",""))=="inspect"
  # The show of the changes (ui/battle/restraint_picker.gd header) is handed its frames, what each one tells
  # and the moment to draw; it takes no choice, no focus and no page from here and gives none back.
  var show={}
  if String(source.get("kind",""))=="changes":
   show=RestraintChanges.on_show(frames,CalloutLayout.SPREAD_MAX)
   show.merge({"bind":restraint_show.bind,"still":display_settings.reduced_card_motion,"at":enemy_feedback.shown if is_instance_valid(enemy_feedback) else 0.0})
   frames=show.frames
  # Looking, the overview plate stands in the played card's place and its region lines are the tabs.
  var plate=_restraint_plate() if looking else {}
  var regions={}
  for region in _ordered_body_regions() if looking else view.body_regions: regions[region.id]=_body_region_text(region) if looking else region.name
  # The frames keep clear of the mixed targets raised in place for this choice.
  var avoid=_restraint_avoid_rects(raised)
  picker.configure(self,{
   "key":[_restraint_source_id(source),bool(source.get("free",false)),localization.locale,battle_regions.get("hit",56),battle_regions.get("coarse",false),RestraintPicker.presentation_key(frames),avoid,plate],
   "frames":frames,"show":show,"avoid":avoid,"focus":restraint_focus,"region_names":regions,"focus_changed":func(id):_set_restraint_focus(id),
   "reduced_motion":display_settings.reduced_card_motion,
   "card_size":card_buttons[selected_card].size if card_buttons.has(selected_card) else Vector2(170,230),
   "plate":looking,"page":_body_overlay_region() if looking else "","pinned":restraint_pinned,"number":game.number,
   "pin_changed":func(id):_set_restraint_pinned(id),"page_shown":func(region):_see_body_regions(region),
   # The card's fireball key opens the same picker for the fireball, on that frame; it sends nothing.
   "cast":func(id):_open_restraint_pick({"action_type":"fireball","form":int(attack_forms.get("fireball",0)),"version":int(source.version)},id),
   "refusals_fn":func():return {} if not show.is_empty() else (_manual_refusals(frames) if manual or _bare_hand_open() else {}) if manual or looking else (game.target_refusals("card",{"uid":String(source.card_uid),"free":bool(source.free),"ends":true}) if source.has("card_uid") else game.target_refusals("attack",{"type":String(source.action_type),"form":int(source.form)})),
   "end_key":game.Cards.link_end_key,
   "choose":func(row):_restraint_choose(row,picker,int(source.version)),
   "dismiss":func():_dismiss_top_layer(),
   "touch_hold":func():return is_instance_valid(touch_input) and touch_input.held,
   "card_fn":func(parent,rect):
    if looking:
     var sheet=RestraintSummary.new();parent.add_child(sheet)
     sheet.configure(self,rect,plate.merged({"pages":picker.pages(),"tab":picker.region_tab,"tutorial":func():_open_tutorial("equipment"),"close":func():_toggle_body_overlay(),"hit":battle_regions.get("hit",56),"coarse":battle_regions.get("coarse",false)}))
     return sheet
    # A fireball or a bare-hand source shows its action icon where the played card stands.
    if manual or source.has("action_type"):
     var glyph=ActionIcons.icon("release" if manual else String(source.action_type),rect,false)
     glyph.name="RestraintPickFace";parent.add_child(glyph)
     return glyph
    if hand.is_empty(): return null
    var face=_display_card(hand[0].type,parent,Callable(),"restraint_"+hand[0].uid,rect.size,String(hand[0].get("physical_uid","")))
    face.name="RestraintPickFace";face.position=rect.position;face.size=rect.size
    return face})
  # What the bare-hand release does stays readable on its icon, the way back.
  var way_back=picker.get_node_or_null("RestraintPickCard")
  if manual and way_back!=null and DetailHint.kind(way_back)==&"":
   DetailHint.attach(way_back,func():return {"label":_kept("ui.battle.tree.category.release.name","解下"),"detail":_release_role()},&"nav")
  _register_body_buttons()
  return
 if mode!="":
  if overlay==null:
   overlay=BodyOverlay.new();overlay.name="BodyOverlay";overlay.z_index=170
   layout.add_child(overlay)
  # Pick usability is read once per sync (a caller that already read it for the presentation
  # key passes it in), shared by the overlay and the focus below; a single usable part takes the
  # keyboard focus.
  if mode!="pick": usable={}
  elif not usable is Dictionary: usable=_pick_usable_parts()
  overlay.configure(self,mode,_body_overlay_region(),_body_overlay_area(),usable)
  if mode=="pick":
   var only=usable.keys().filter(func(id):return usable[id])
   for button in overlay.find_children("PlayerPart_*","Button",true,false):
    DragTargets.focus(self,button,usable.get(String(button.name).trim_prefix("PlayerPart_"),false))
   if only.size()==1:
    var focused=overlay.find_child("PlayerPart_"+String(only[0]),true,false)
    if focused!=null: focused.grab_focus()
 _register_body_buttons()

# What the overview plate of a look-only picker says (ui/battle/restraint_summary.gd), from the
# projection alone: every region with its count and severity, whether anything is worn, the parts that
# carry nothing, and in the rest room what works there.
func _restraint_plate() -> Dictionary:
 var regions=_ordered_body_regions().map(func(region):return {"id":String(region.id),"text":_body_region_text(region),"hot":not region.severity.is_empty() and float(region.severity.value)>=3.0})
 var free=view.body_groups.filter(func(body):return body.targets.is_empty()).map(func(body):return String(body.name))
 return {"regions":regions,"empty":not _has_restraints(),"free":"、".join(free),"note":_kept("ui.battle.restraint.rest_note","休息房只能使用卡牌拘束效果。") if view.phase=="rest" else ""}

# The look-only picker shows `page`, or every piece at once (""): the new-restraint hints of what is on
# show are seen, and the next full render opens on the same page.
func _see_body_regions(page: String) -> void:
 if page!="": selected_slot=page
 var seen=expanded_body_regions.filter(func(id):return page=="" or id==page)
 if seen.is_empty(): return
 for id in seen: expanded_body_regions.erase(id)
 if is_instance_valid(layout.body) and layout.body.is_visible_in_tree(): layout.body.configure(self)

# Identity of a picker source: a card uid, an attack type, "manual", "inspect" or "" without a source.
func _restraint_source_id(source: Dictionary) -> String:
 return String(source.get("card_uid",source.get("action_type",source.get("kind",""))))

# Whether the rules let a bare hand act at this moment. A climax, an unfinished card chain, a choice of cards to
# keep and the hogtie recovery close it for every piece at once, so no piece is without a row for a reason of its own.
func _bare_hand_open() -> bool:
 return game.command_tail() and not view.hogtie_recovery

# Reasons of the frames a bare hand has no row on, by target id. The core only explains cards and
# attacks, so these take its general no-route line; no rule is guessed here.
func _manual_refusals(frames: Array) -> Dictionary:
 var out={}
 for frame in frames:
  if frame.row.is_empty(): out[String(frame.target)]={"code":"no_route","reason":game.CopyRouter.text(game,{"kind":"game.target_refusal","args":{"code":"no_route"},"fallback":""})}
 return out

# The only open/close entry of the battle dim layer (ui/battle/battle_filter.gd), one layer for two
# owners. Under the open action tree it lies over the whole page, the raised hand card included, with the
# tree above it and drawers above both; it comes and goes with the tree (`_battle_filter_shade`) and a
# press on it folds the tree (ui/battle/action_tree.gd::_input), so it has nothing to dismiss. The action
# log entry lies outside the layout and is lowered under it while the tree is open.
# While the restraint picker shows it lies below the picker; a press on it dismisses through
# _dismiss_top_layer. Pressing the release category swaps one for the other within the frame.
# Mixed targets the source can also aim at (the capture bar, the cell door) stay in place, raised
# above the layer, and the layer lets presses through to them. Every other control drawn between
# the layer and the raised hand card (the action area, the detail columns, the action log entry)
# is lowered under it and takes no mouse input, so a press there reaches the layer and dismisses;
# the hand (its own tint), drawers, popups and term explanations keep their order. Leaving
# restores every z and mouse behaviour recorded on the way in. Returns the raised controls
# (empty while the layer is off).
func _battle_filter_sync() -> Array:
 if not is_instance_valid(layout): return []
 var on=_body_overlay_mode()=="restraint"
 var tree=_action_tree()
 var shade: Dictionary=tree.shade() if tree!=null and not on else {}
 var dim=&"filter.dim" if on else (&"" if shade.is_empty() else &"filter.wheel")
 var filter=layout.get_node_or_null("BattleFilter")
 if filter!=null and filter.token!=dim:
  filter.hide();layout.remove_child(filter);filter.queue_free();filter=null
 if filter==null and dim!=&"":
  filter=BattleFilter.new();filter.name="BattleFilter";filter.z_index=165 if on else BATTLE_FILTER_TREE_Z
  layout.add_child(filter)
  if on:
   filter.configure(func():_dismiss_top_layer())
  else: filter.configure(Callable(),dim)
 var mixed=_restraint_mixed_targets(_restraint_source()) if on else []
 var holes=[]
 var raised=[]
 for target in RESTRAINT_MIXED_NODES:
  var nodes=RESTRAINT_MIXED_NODES[target].map(func(n):return _stage_control(n))
  nodes.append(actor_targets.get(target))
  for node in nodes:
   if not is_instance_valid(node) or not node is CanvasItem: continue
   if target in mixed:
    _battle_filter_raise(node)
    # A control lowered earlier in this opening and now a mixed target takes the mouse again.
    if node.has_meta("pick_idle_mouse"):
     node.mouse_behavior_recursive=int(node.get_meta("pick_idle_mouse"));node.remove_meta("pick_idle_mouse")
    _battle_filter_lowered.erase(node)
    raised.append(node)
    if node==actor_targets.get(target): holes.append(node)
   elif node.has_meta("pick_idle_z"):
    _battle_filter_restore(node)
 # Looking, the "+" under the layer still takes its press: it closes the layer at once, pinned card or not.
 if on and String(_restraint_source().get("kind",""))=="inspect" and is_instance_valid(layout.body):
  var plus=layout.body.get_node_or_null("Canvas/BodyPlus")
  if plus!=null: holes.append(plus)
 if filter!=null: filter.holes=holes
 if not on:
  for node in _battle_filter_lowered:
   if is_instance_valid(node) and node.has_meta("pick_idle_z"): _battle_filter_restore(node)
  _battle_filter_lowered.clear()
  if tree==null: return raised
  # The tree keeps its place over the dim until the picture of a folded one is gone.
  var rail=tree.get_parent()
  if shade.is_empty():
   if rail.has_meta("pick_idle_z"): _battle_filter_restore(rail)
   return raised
  _battle_filter_raise(rail)
  if action_menu_open and is_instance_valid(battle_feed): _battle_filter_place(battle_feed,battle_feed.z_index)
  filter.shade(shade.share,shade.takes)
  _raise_action_tree()
  return raised
 var lower=layout.get_children()
 if is_instance_valid(battle_feed): lower.append(battle_feed)
 for node in lower:
  if not node is CanvasItem or node==filter or node in raised or node.name=="RestraintPicker": continue
  var idle=int(node.get_meta("pick_idle_z",node.z_index))
  if idle>=filter.z_index and idle<BATTLE_FILTER_TOP_Z: _battle_filter_place(node,idle)
 return raised

# The tree moved its dim: a step of it coming in with the travelling orb or going out with the picture of
# a folded tree, or its end, which takes the layer away (ui/battle/action_tree.gd::shade).
func _battle_filter_shade() -> void:
 var filter=layout.get_node_or_null("BattleFilter")
 if filter==null or filter.token!=&"filter.wheel": return
 var shade: Dictionary=_action_tree().shade()
 if shade.is_empty(): _battle_filter_sync()
 else: filter.shade(shade.share,shade.takes)

# Layout rects of the raised mixed targets (_battle_filter_sync), each cut to the clipping
# containers above it (the cell door scrolls inside the location details); hidden or empty ones
# drop. A container sorts its children after this sync, so each target re-syncs the overlay once
# its rect changes (deferred, see _restraint_avoid_moved): the picker then lays out round the
# sorted rect, and an unchanged rect leaves the picker's layout key as it was.
func _restraint_avoid_rects(raised: Array) -> Array:
 var out=[]
 var to_layout=layout.get_global_transform().affine_inverse()
 for node in raised:
  if not node is Control or not node.is_visible_in_tree(): continue
  if not node.item_rect_changed.is_connected(_restraint_avoid_moved): node.item_rect_changed.connect(_restraint_avoid_moved,CONNECT_DEFERRED)
  var rect: Rect2=node.get_global_rect()
  var up=node.get_parent()
  while up is Control and up!=layout:
   if up.clip_contents: rect=rect.intersection(up.get_global_rect())
   up=up.get_parent()
  rect=to_layout*rect
  if rect.has_area(): out.append(rect)
 return out

func _restraint_avoid_moved() -> void:
 if is_instance_valid(layout) and _body_overlay_mode()=="restraint": _body_overlay_sync()

# Controls _battle_filter_sync lowered under the dim layer (restored and cleared when it closes),
# and the first z it leaves alone: the raised hand card (ui/card_face.gd::_hover) and everything
# above it (drawers, popups, term explanations).
var _battle_filter_lowered: Array=[]
const BATTLE_FILTER_TOP_Z=200
# The dim under the open action tree: over that hand card, below the target panels, drawers and popups.
const BATTLE_FILTER_TREE_Z=205

# Draws a control just above the dim layer, keeping the z it goes back to.
func _battle_filter_raise(node: CanvasItem) -> void:
 if not node.has_meta("pick_idle_z"): node.set_meta("pick_idle_z",node.z_index)
 node.z_index=layout.get_node("BattleFilter").z_index+1

# The one z writer for a control that may sit under the dim layer: with the layer off it takes its
# own idle z; with the layer on it is recorded and drawn just below the layer with mouse input
# disabled for its whole subtree. The builder of such a control (the action area) calls this instead
# of setting z, so a section rebuilt while the picker is open stays under the layer.
func _battle_filter_place(node: CanvasItem, idle_z: int) -> void:
 var filter=layout.get_node_or_null("BattleFilter") if is_instance_valid(layout) else null
 if filter==null:
  node.z_index=idle_z
  return
 node.set_meta("pick_idle_z",idle_z);node.z_index=filter.z_index-1
 if node is Control:
  if not node.has_meta("pick_idle_mouse"): node.set_meta("pick_idle_mouse",node.mouse_behavior_recursive)
  node.mouse_behavior_recursive=Control.MOUSE_BEHAVIOR_DISABLED
 if not node in _battle_filter_lowered: _battle_filter_lowered.append(node)

# Puts back the z (and mouse behaviour) recorded when a control was raised or lowered.
func _battle_filter_restore(node: CanvasItem) -> void:
 node.z_index=int(node.get_meta("pick_idle_z"));node.remove_meta("pick_idle_z")
 if node.has_meta("pick_idle_mouse"):
  node.mouse_behavior_recursive=int(node.get_meta("pick_idle_mouse"));node.remove_meta("pick_idle_mouse")

# Stage nodes drawn with each mixed target (its actor_targets receiver is raised as well).
const RESTRAINT_MIXED_NODES={"guard_bind":["HeroGuardBindCaption","HeroGuardBind","HeroGuardBindValue"],"prison_door":[]}

# Mixed targets of a picker source: stable target ids among TargetQueries.MIXED_TARGETS it has a
# usable card row on (the capture bar; an unusable row stays under the dim layer), plus the cell door when the door receiver's own entry
# (_door_candidate, through _restraint_door) gives a usable row. Empty source -> none; a fireball,
# bare-hand or look-only source (no card_uid) has no row on the capture bar or the cell door -> none. The
# show of the changes raises the capture bar when the bind rose, to be seen only.
func _restraint_mixed_targets(source: Dictionary) -> Array:
 if String(source.get("kind",""))=="changes": return [] if restraint_show.bind.is_empty() else ["guard_bind"]
 if source.is_empty() or not source.has("card_uid"): return []
 var out=[]
 for c in TargetQueries.select(view,"card",{"uid":String(source.card_uid),"free":bool(source.free)}):
  var target=String(c.payload.get("target",""))
  if target in TargetQueries.MIXED_TARGETS and target in RESTRAINT_MIXED_NODES and bool(c.valid) and not out.has(target): out.append(target)
 if "prison_door" in TargetQueries.MIXED_TARGETS and bool(_restraint_door(source).get("valid",false)): out.append("prison_door")
 return out

# The cell door row of a picker source, only through _door_candidate (the door receiver's entry):
# the same row a drop of this card on the door would submit; {} without a source or a row.
func _restraint_door(source: Dictionary) -> Dictionary:
 if source.is_empty(): return {}
 return _door_candidate({"version":int(source.version),"free":bool(source.free),"card_uid":String(source.card_uid)})

# The restraint picker source, derived from existing fields only: the selected card's current face,
# else an open bare-hand release, else the parked fireball (ui/keyboard_input.gd::fireball_source); the
# last two only while their version is current. The three never overlap (_open_restraint_pick). With the
# layer open and none of them aiming at a restraint it only looks: {kind:"inspect"}, always at the
# current version, so a changed situation never closes it.
# Before all of them, while the enemies' changes are on show: {kind:"changes"}, from restraint_show alone.
func _restraint_source() -> Dictionary:
 if not restraint_show.is_empty(): return {"kind":"changes","version":int(restraint_show.version)}
 if selected_card=="" and manual_pick_version>=0:
  return {"kind":"manual","version":manual_pick_version} if manual_pick_version==int(view.version) else {}
 if selected_card=="":
  var parked=keyboard_input.fireball_source() if is_instance_valid(keyboard_input) else {}
  if not parked.is_empty() and int(parked.version)!=int(view.version): return {}
  if not show_body or player_pick or not _restraint_offers(parked).is_empty(): return parked
  return {"kind":"inspect","version":int(view.version)}
 if not view.get("hand",[]).any(func(c):return c.uid==selected_card): return {}
 return {"card_uid":selected_card,"free":bool(card_faces.get(selected_card,false)),"version":int(view.version)}

# The only ui/main.gd caller of TargetQueries.release_offers: rows of the restraints the source
# aims at (empty source -> none). "The source targets a restraint" is this being non-empty.
# Reuse (docs/spec/response-pipeline.md, body_details): each source's rows are read once against the
# current view object and returned again while the view object and view.version are the same; a source
# is its card uid and face, the fireball form, or the kind, with its version. So the mode, frames,
# presentation key and sync of one render scan the fact table once per source. A new view (every render
# and submit installs one) or a version change drops them all. Callers never mutate the returned rows.
func _restraint_offers(source: Dictionary) -> Array:
 if source.is_empty(): return []
 if _restraint_offers_slot.is_empty() or not is_same(_restraint_offers_slot.view,view) or int(_restraint_offers_slot.version)!=int(view.version):
  _restraint_offers_slot={"view":view,"version":int(view.version),"reads":[]}
 for read in _restraint_offers_slot.reads:
  if read[0]==source: return read[1]
 var rows=TargetQueries.release_offers(view,source,int(view.version))
 _restraint_offers_slot.reads.append([source.duplicate(),rows])
 return rows

# One frame per restraint on the body (equipment_entries over body_groups, first holding part
# wins), each with the source's offer row or {} when the source cannot aim at it. A link
# (TargetQueries.link_ids) gets one frame per end instead (one per body group holding it, id
# TargetQueries.link_frame_id, named restraint · part, `link` = its id) carrying the row
# TargetQueries.release_frame_id gives that end (a card row's slot picks one end; a fireball or
# bare-hand row, without a slot, is carried by every end).
# Composites and every other restraint keep one frame.
# Order: body groups in view order; inside a group its restraint frames follow the one restraint
# order (ui/quick_release_bar.gd::_ordered_equipment over release_standing of the source's rows),
# then that group's link end frames in equipment_entries order (links stay outside the ranking).
# Each frame also carries `grade` (clears: its row is valid and leaves nothing, ui/quick_release_bar.gd::release_after; open:
# other valid rows; blocked: an invalid row or none; view: every frame of a look-only source, whatever
# its row), `tier` (the entry's tightness tier) and `host`. A look-only frame adds what its detail card
# shows: `piece` (the projection entry), `places` (the names of every part it covers) and `fire` (the
# fireball self-release row on it or {}).
# `host` is the only reader of the entries' cover_ids: a piece that is covered (cover_ids not
# empty), that this source cannot use now (no row or an invalid one) and whose cover has a frame
# on the same part stacks behind the outermost such cover: take the highest-layer cover among the
# part's own (non-link) frames (ties: earlier in the part's order) and climb while that cover meets
# the same three conditions itself. Every step raises the layer (_outer_cover_at only takes
# strictly higher layers), so the climb ends within the part's frame count; the end has its own
# frame. Links never stack and never host.
# The show of the changes reads no row (every frame is `view`) and adds `change` (what
# ui/battle/restraint_changes.gd::between says of the frame, {} for nothing) and `cover`, and a frame, last of its
# part, for each piece that left. There a piece only stacks under a cover that was worn before the change, so
# the picture starts as the body was; a piece with a change of its own is told on its own frame (`cover` still
# names the frame it lies under), except a new one, which raises that cover's "+n".
func _restraint_frames(source: Dictionary) -> Array:
 var quick=preload("res://ui/quick_release_bar.gd")
 var links=TargetQueries.link_ids(view)
 var showing=String(source.get("kind",""))=="changes"
 var changes: Dictionary=restraint_show.frames if showing else {}
 var rows=[] if showing else _restraint_offers(source)
 var standing=quick.release_standing(rows)
 var offers={};var link_rows={}
 for c in rows:
  var aim=String(c.payload.get("target",""))
  if links.has(aim):
   if not link_rows.has(aim): link_rows[aim]=[]
   link_rows[aim].append(c);continue
  var key=TargetQueries.release_frame_id(view,c.payload,links)
  if not offers.has(key) or (bool(c.valid) and not bool(offers[key].valid)): offers[key]=c
 var looking=String(source.get("kind",""))=="inspect"
 var places={};var fire={}
 if looking:
  for body in view.body_groups:
   var held=TargetQueries.equipment_entries(body)
   for id in held:
    for place in held[id].locations:
     if not place in places.get(id,[]): places[id]=places.get(id,[])+[place]
  for c in _restraint_offers({"action_type":"fireball","form":int(attack_forms.get("fireball",0)),"version":int(source.version)}):
   var aim=String(c.payload.get("target",""))
   if not fire.has(aim) or (bool(c.valid) and not bool(fire[aim].valid)): fire[aim]=c
 var frames=[];var seen={}
 for body in view.body_groups:
  var entries=TargetQueries.equipment_entries(body)
  var ranked={};var own={};var ends=[]
  for id in entries:
   var target=String(id)
   var link=links.has(target)
   var key=TargetQueries.link_frame_id(target,String(body.id)) if link else target
   if seen.has(key): continue
   seen[key]=true
   var e=entries[id].equipment
   var row: Dictionary=offers.get(key,{})
   for c in link_rows.get(target,[]):
    if TargetQueries.release_frame_id(view,c.payload,links,String(body.id))==key and (row.is_empty() or (bool(c.valid) and not bool(row.valid))): row=c
   var grade="blocked"
   if looking or showing: grade="view"
   elif not row.is_empty() and bool(row.valid): grade="clears" if quick.release_after(row)==0.0 else "open"
   var frame=_restraint_frame(key,body,e,link,row,grade)
   if looking: frame.merge({"places":places.get(id,[]),"fire":fire.get(target,{})})
   if showing: frame.change=changes.get(key,{})
   if link: ends.append(frame)
   else:
    own[target]=frame;ranked[target]=e
  var ordered=quick._ordered_equipment({"targets":ranked},standing)
  var place={}
  for i in ordered.size(): place[String(ordered[i].id)]=i
  # The pick among a piece's same-part covers, or "" when the piece keeps its own frame.
  var cover_of=func(target: String) -> String:
   var frame: Dictionary=own[target]
   var covers: Array=ranked[target].get("cover_ids",[])
   if covers.is_empty() or (not frame.row.is_empty() and bool(frame.row.valid)): return ""
   var pick=""
   for c in covers:
    var cover=String(c)
    if not own.has(cover) or RestraintChanges.told(own[cover])=="new": continue
    if pick=="" or int(ranked[cover].get("layer",0))>int(ranked[pick].get("layer",0)) or (int(ranked[cover].get("layer",0))==int(ranked[pick].get("layer",0)) and int(place[cover])<int(place[pick])): pick=cover
   return pick
  for e in ordered:
   var target=String(e.id)
   var host=cover_of.call(target)
   var steps=0
   while host!="" and steps<own.size():
    var next=cover_of.call(host)
    if next=="": break
    host=next;steps+=1
   assert(host=="" or cover_of.call(host)=="","_restraint_frames: the cover climb ends on a frame of its own")
   own[target].host=host
   if showing:
    own[target].cover=host
    if not RestraintChanges.told(own[target]) in ["","new"]: own[target].host=""
   frames.append(own[target])
  frames.append_array(ends)
  for key in changes:
   if changes[key].how!="gone" or changes[key].part!=String(body.id): continue
   var gone=_restraint_frame(key,body,changes[key].from,bool(changes[key].from.linked),{},"view")
   gone.change=changes[key];frames.append(gone)
 return frames

# One picker frame of the projected piece `e` on `body`; a look-only one (grade `view`) carries the whole
# piece. A lock-only piece has no durability (its 1 / 1 is a placeholder): looked at, its frame draws no stroke.
func _restraint_frame(key: String, body: Dictionary, e: Dictionary, link: bool, row: Dictionary, grade: String) -> Dictionary:
 var target=String(e.id)
 var frame={"id":key,"target":target,"link":target if link else "","part":String(body.id),"slots":body.get("slots",[String(body.id)]),"region":BodyOverlay.region_for(view,String(body.id)),"name":String(e.name)+"·"+String(body.name) if link else String(e.name),"durability":e.get("durability",0),"maximum":e.get("maximum",0),"row":row,"grade":grade,"tier":int(e.get("tier",0)),"host":""}
 if grade=="view":
  frame.piece=e
  if bool(e.get("lock_only",false)): frame.maximum=0
 return frame

# A selectable frame's submit: the picker leaves the layout first (a submit may rebuild it) and,
# once the submit landed, stays as RestraintPickerLeaving while the chosen stroke runs back to the
# new value and the picture fades (ui/battle/restraint_picker.gd::leave, for
# ui/battle/battle_motion.gd::LEAVE_SECONDS, closed to input throughout); reduced motion or a
# rejected submit frees it at once, and a rejected submit (the mode still restraint: a landed
# submit clears the chosen card and show_body) rebuilds the picker in the layout through
# _body_overlay_sync in the same call, so the dim layer never shows alone. The release key of a
# look-only picker's detail card comes here too. `picker` and `opened` are the picker the press came
# from and the version its source was read at: a press from another picker or an older view is
# dropped, never re-aimed.
func _restraint_choose(row: Dictionary, picker: Control, opened: int) -> void:
 if not is_instance_valid(picker) or not is_instance_valid(layout) or picker!=layout.get_node_or_null("RestraintPicker") or opened!=int(view.version): return
 var version=int(view.version)
 var fireball=_restraint_source().has("action_type")
 var manual=manual_pick_version>=0
 var place=picker.get_global_transform()
 picker.name="RestraintPickerLeaving";layout.remove_child(picker);add_child(picker)
 picker.position=place.origin;picker.scale=place.get_scale()
 command_router.emit(String(row.payload.get("kind","")),row,version)
 # A landed submit closed the layer; a fireball source's parked selection goes with it.
 if fireball and not show_body and is_instance_valid(keyboard_input): keyboard_input.clear()
 # Rejected: a landed submit clears the chosen card, so the mode still being restraint means the
 # router or the game refused it (a stale view may still have been replaced, version and all).
 if _body_overlay_mode()=="restraint":
  picker.queue_free();_body_overlay_sync();return
 # Rejected with the view replaced under a fireball source: its parked version is gone (a rejection
 # that kept the view keeps the mode restraint and rebuilds above). The picker goes and the stale
 # selection is left to ui/keyboard_input.gd::_process, which clears it in the same frame, before
 # the draw; the submit's own present already closed the dim layer (the mode is no longer
 # restraint), so nothing of this layer stays on its own. A bare-hand source ends the same way
 # (_expire_manual_pick): only a landed submit clears show_body.
 if (fireball or manual) and show_body:
  picker.queue_free();return
 if int(view.version)==version or display_settings.reduced_card_motion:
  picker.queue_free();return
 var value=[0,0]
 var target=String(row.payload.get("target",""))
 for body in view.get("body_groups",[]):
  var entries=TargetQueries.equipment_entries(body)
  if entries.has(target): value=[entries[target].equipment.get("durability",0),entries[target].equipment.get("maximum",0)]
 picker.leave(value)

# The only writer of restraint_focus.
func _set_restraint_focus(id: String) -> void:
 restraint_focus=id

# The only writer of restraint_show, called by the enemies' presenter alone (ui/enemy_feedback.gd): what changed
# opens the look at the body over the page, {} takes it away and leaves the page as it stood. No command, no
# render and no other field. The time of the page stands still for as long: the bubble keeps what it had
# left and the live feed stops.
func _set_restraint_show(changes: Dictionary) -> void:
 if changes.is_empty() and restraint_show.is_empty(): return
 var now=Time.get_ticks_msec()
 if changes.is_empty():
  if speech_deadline>0: speech_deadline=now+int(restraint_show.speech_left)
  restraint_show={}
  if not view.guard_bind.is_empty(): _show_guard_bind(view.guard_bind.value)
 else: restraint_show=changes.merged({"version":int(view.version),"speech_left":maxi(0,speech_deadline-now)})
 if is_instance_valid(battle_feed): battle_feed.hold(not restraint_show.is_empty())
 _body_overlay_sync()

# Draws the show `at` seconds in, on the clock of a standard enemy step: the picker, the dim layer with it and
# the capture bar on its way. False once it is over, or when there is no page to draw on.
func _play_restraint_show(at: float) -> bool:
 var picker=layout.get_node_or_null("RestraintPicker") if is_instance_valid(layout) else null
 if restraint_show.is_empty() or picker==null: return false
 picker.play(at)
 var filter=layout.get_node_or_null("BattleFilter")
 if filter!=null: filter.modulate.a=picker.modulate.a
 var bind: Dictionary=restraint_show.bind
 if not bind.is_empty(): _show_guard_bind(lerpf(bind.from,bind.to,picker.bind_share()))
 return at<picker.show_seconds()

# The capture bar at a value on its way; its own one is written by _sync_hero_stage_meters.
func _show_guard_bind(value: float) -> void:
 var bar=_stage_control("HeroGuardBind");var number=_stage_control("HeroGuardBindValue")
 if is_instance_valid(bar): bar.value=value
 if is_instance_valid(number): number.text=_meter_value_text("HeroGuardBind",value if value==float(view.guard_bind.value) else roundf(value),view.guard_bind.maximum)

# The only writer of restraint_pinned.
func _set_restraint_pinned(id: String) -> void:
 restraint_pinned=id

# Takes the pinned detail card away and leaves the look-only picker open: the step every way back
# (_dismiss_top_layer, ui/keyboard_input.gd::cancel) takes before it closes the layer. False without one.
func _unpin_restraint() -> bool:
 if restraint_pinned=="" or _body_overlay_mode()!="restraint": return false
 layout.get_node("RestraintPicker").unpin()
 return true

# The only entry of the restraint picker (click fallback, keyboard select, drag release through
# _activate_card; a fireball source {action_type, form, version}: its hero target, its hero drop, the
# fireball key of a pinned detail card, its leaf on a page without the hero; a bare-hand source
# {kind:"manual", version}: the release node of the action tree) for every source that aims; looking
# opens through _open_body_overlay.
# A card or fireball source aiming at no restraint (_restraint_offers empty) writes nothing and
# returns false. A bare-hand source needs an action phase, the current version and anything worn: rows
# do not decide, since the picker also answers why a piece cannot be released.
# Otherwise it writes the source (the chosen card, the parked fireball or the version of the bare-hand
# pick, never two of them) and show_body, folds the action tree, clears the chosen candidate, sends no
# command and returns true. `focus` pre-focuses a frame; without it a single selectable restraint is
# focused (a link: the frame TargetQueries.release_frame_id gives).
func _open_restraint_pick(source: Dictionary, focus: String="") -> bool:
 var manual=String(source.get("kind",""))=="manual"
 var offers=_restraint_offers(source)
 if manual:
  if not _action_rail_phase() or int(source.version)!=int(view.version) or not _has_restraints(): return false
 elif offers.is_empty(): return false
 var card=source.has("card_uid")
 if focus=="":
  var usable=offers.filter(func(c):return bool(c.valid))
  if usable.size()==1: focus=TargetQueries.release_frame_id(view,usable[0].payload,TargetQueries.link_ids(view))
 # A card source drops the keyboard choice; a fireball source stays parked on it (the picker's
 # source is derived from that selection, ui/keyboard_input.gd::park_attack).
 if is_instance_valid(keyboard_input):
  keyboard_input.clear()
  if not card and not manual: keyboard_input.park_attack(String(source.action_type))
 _set_action_menu(false)
 _set_manual_pick_version(int(source.version) if manual else -1)
 player_pick=false
 selected_card=String(source.get("card_uid",""));selected_candidate="";show_body=true;_set_restraint_focus(focus)
 show_route=false;show_log=false;show_deck=false
 render(view)
 return true

# The overlay rect on show: battle_metrics.gd::regions overlay, starting right of the portrait column,
# which the layer never covers. The action tree is folded while the layer shows.
# Read by _body_overlay_sync and by the detail columns placed inside the overlay.
func _body_overlay_area() -> Rect2:
 var area: Rect2=battle_regions.overlay
 var left=maxf(area.position.x,battle_regions.portrait_column.end.x)
 return Rect2(left,area.position.y,maxf(0.0,area.end.x-left),area.size.y)

func _register_body_buttons() -> void:
 body_buttons.clear()
 if not is_instance_valid(layout): return
 if is_instance_valid(layout.body): body_buttons.merge(layout.body.button_index(),true)
 var overlay=layout.get_node_or_null("BodyOverlay")
 if overlay!=null: body_buttons.merge(overlay.button_index(),true)

# The only close path of the body overlay (close, cancel, Esc/back, portrait toggle, drawers):
# clears the look, the chosen card, a bare-hand release and a free-face pick, and a fireball that
# entered on a page without the hero. Callers refresh or render.
# Returns false (and changes nothing) when no inspection, card choice or pick was open, so a
# card selected for a non-body target survives.
func _close_body_overlay() -> bool:
 if not (show_body or player_pick): return false
 show_body=false;selected_card="";selected_candidate="";_set_restraint_focus("");_clear_player_picker()
 _set_manual_pick_version(-1)
 # Without the hero there is no parked state to return to.
 if not actor_targets.has("hero") and _fireball_parked(): keyboard_input.clear()
 return true

# The single dismiss entry shared by Esc (keyboard_input.gd::cancel) and the Android back key
# (_notification): closes the topmost visible layer only, in layer order: an open drawer, then
# the pinned detail card of a look-only picker, then
# the body overlay (a parked fireball's picker re-lights its targets), then a parked attack, then the
# unfolded category of the action tree (as a second press on it would), then the tree itself; with
# both rings always out the tree folds at once. Returns false when none is open, so each
# caller keeps its own fallback (cancel chain, menu drawer). Popups and modals are handled by
# the callers before this, since Esc navigates them instead of dismissing.
func _dismiss_top_layer() -> bool:
 if DRAWERS.any(func(field):return bool(get(field))):
  _close_drawers();_refresh_drawers();return true
 if _unpin_restraint(): return true
 if _close_body_overlay():
  render(view)
  if is_instance_valid(keyboard_input) and not _restraint_source().is_empty(): keyboard_input.refresh_choices()
  return true
 if is_instance_valid(keyboard_input) and keyboard_input.selection.get("kind","")=="attack":
  keyboard_input.clear();return true
 if action_menu_open:
  var tree=_action_tree()
  if action_tree_category!="" and tree!=null and not tree.leaves().is_empty(): _press_action_category(action_tree_category)
  else: _set_action_menu(false,true)
  return true
 return false

# Whether the page on show draws the body column and its layer; the opening room has neither.
func _has_body_layer() -> bool:
 return view.phase!="departure"

# The body entry of every page ("+", dock portrait, the body key): looks at what is worn, or closes the
# layer when one is open, pinned detail card and all.
func _toggle_body_overlay() -> void:
 if _close_body_overlay():
  render(view);return
 # A look nobody sees would still take the next Escape.
 if not _has_body_layer(): return
 # Opening the body cancels a pending end-turn hold and held shortcuts; like a region
 # badge it leaves the selected card and its chosen target untouched.
 if is_instance_valid(keyboard_input): keyboard_input.clear(true,true)
 # The newest region with a new-restraint hint is the default page.
 _open_body_overlay(String(expanded_body_regions.back()) if not expanded_body_regions.is_empty() else _body_overlay_region())

# Badge, tab press or the body entry: without a chosen card the picker looks at every piece, starting on
# that region where it pages; with one its part menu turns to the region. Display only: payment and the
# selected card's chosen target are untouched. Seeing the region clears its new-restraint dot.
func _open_body_overlay(region_id: String) -> void:
 # A selected card keeps its chosen part in that region; a look starts with nothing focused or pinned.
 if selected_card=="" or _body_region_for(selected_slot)!=region_id: selected_slot=region_id
 if selected_card=="": _set_restraint_focus("");_set_restraint_pinned("")
 _set_action_menu(false)
 selected_candidate="";player_pick=false;show_body=true;_set_manual_pick_version(-1)
 expanded_body_regions.erase(region_id)
 render(view)

# The one click-to-pick entry of the body overlay, shared by the pick layer (a non-card source such
# as the hook, player_pick_data) and the card mode part buttons (the chosen card). The source's
# usable rows on that part decide: exactly one submits through the router (the only payment);
# several list as click-to-use cells in the detail column, a cell click submits; none submits
# nothing and the part's rows (with their reasons) or details show.
func _pick_player_part(body_id: String) -> void:
 var data=player_pick_data.duplicate(true) if player_pick else {"card_uid":selected_card,"free":card_faces.get(selected_card,false),"version":view.version}
 var rows=_usable_part_rows(body_id,data)
 if rows.size()==1:
  command_router.emit(String(rows[0].payload.get("kind","")),rows[0],int(data.get("version",view.version)))
  return
 # Cells listed for a previously picked part never outlive the pick of another part.
 _clear_drop_targets()
 if player_pick:
  _show_drop_targets(body_id,data,true)
  return
 selected_slot=body_id;selected_candidate=""
 show_body=true
 render(view)
 if rows.size()>1: _show_drop_targets(body_id,data,true)

# Parts (overlay part button ids) where the card has rows. usable_only keeps only the current
# face's valid rows (body menu focus); otherwise any row counts, so a single-face item whose rows
# are all invalid still opens the body menu (single_face_notice) and shows why.
# The card's rows are selected once and split per part through the same ownership rule as
# body_cards, so the click cost is one fact scan plus the parts, not one scan per part.
func _card_parts(uid: String, usable_only: bool) -> Array:
 var parts=[]
 var data={"card_uid":uid,"free":card_faces.get(uid,false)}
 var card_rows=_source_rows(data)
 for region in view.body_regions:
  for body in region.members:
   var rows=_usable_part_rows(body.id,data,card_rows) if usable_only else _part_rows(body.id,data,card_rows)
   if not rows.is_empty(): parts.append(body.id)
 return parts

# All rows of a drop-family source (data) before part ownership: a card's rows, else the non-card
# family's rows. Callers covering many parts read this once and pass it to _part_rows.
func _source_rows(data: Dictionary) -> Array:
 if data.has("card_uid"): return TargetQueries.select(view,"card",{"uid":data.card_uid})
 return DragTargets.offers(self,data)

# The one row source of a part for a drop-family source (data): a card's rows on the part, else
# the non-card family's rows on the part's equipment. Read by the detail column's cells
# (_show_drop_targets), the click pick (_pick_player_part), the pick layer's usability and the
# body menu parts (_card_parts). `family` is the source's rows already read (_source_rows); a
# caller covering many parts passes it so the fact table is read once, not once per part.
func _part_rows(slot: String, data: Dictionary, family=null) -> Array:
 var rows=family if family is Array else _source_rows(data)
 if data.has("card_uid"): return TargetQueries.body_cards_from(rows,_body_at(slot))
 return TargetQueries.equipment_choices_from(rows,_body_at(slot))

# Usable rows of a source on one part (the one usability rule applied to the one row source).
func _usable_part_rows(slot: String, data: Dictionary, family=null) -> Array:
 return _usable_rows(_part_rows(slot,data,family),bool(data.get("free",false)))

# The one usable-row rule (body menu rows, _card_parts usable_only, pick layer usability): rows of
# the given face whose candidate is valid; a non-card row has no face and counts as the first.
func _usable_rows(rows: Array, free) -> Array:
 return rows.filter(func(c):return bool(c.payload.get("free",false))==bool(free) and c.valid)

# Pick layer usability per body group (the PlayerPart_* ids): the open pick source's rows are read
# once and each row goes, in source order, into the bucket of every group whose slots or targets
# hold its slot or target; the part query then reads only that bucket, so the cost follows the
# rows, not groups x rows. A row the part query keeps always matches the group's slot or target,
# so the bucket keeps every such row in order and the result equals the query on all rows.
# Shared by the overlay presentation key and the part focus.
func _pick_usable_parts() -> Dictionary:
 var usable={}
 var family=_source_rows(player_pick_data)
 var buckets={};var by_slot={};var by_target={}
 for body in view.body_groups:
  buckets[body.id]=[]
  var part=_body_at(body.id)
  for slot in part.slots:
   if not by_slot.has(slot): by_slot[slot]=[]
   by_slot[slot].append(body.id)
  for target in part.targets:
   if not by_target.has(target): by_target[target]=[]
   by_target[target].append(body.id)
 for c in family:
  var ids={}
  for id in by_slot.get(c.payload.get("slot",""),[]): ids[id]=true
  for id in by_target.get(c.payload.get("target",""),[]): ids[id]=true
  for id in ids: buckets[id].append(c)
 for body in view.body_groups: usable[body.id]=not _usable_part_rows(body.id,player_pick_data,buckets[body.id]).is_empty()
 return usable

func _single_body_card_action(slot: String, uid: String) -> Dictionary:
 return TargetQueries.single_body_card(view,_body_at(slot),uid,card_faces.get(uid,false))

var _body_details_key=[]

func _body_details_candidate_slice(c: Dictionary) -> Array:
 var preview={}
 if c.has("release_preview"):
  var raw=c.release_preview
  preview=raw.duplicate(true) if raw is Dictionary or raw is Array else raw
 return [TargetQueries.fact_key(c),bool(c.valid),String(c.reason),c.cost,preview]

# `usable` is the pick layer usability already read in this sync (_pick_usable_parts); null reads it.
func _body_details_presentation_key(usable=null) -> Array:
 var faces={}
 for uid in card_faces:
  faces[String(uid)]=bool(card_faces[uid])
 var candidates=[]
 var mode=_body_overlay_mode()
 if selected_card!="":
  var bind=TargetQueries.find(view,"card",{"uid":selected_card,"target":"guard_bind","free":card_faces.get(selected_card,false)})
  if not bind.is_empty(): candidates.append(_body_details_candidate_slice(bind))
  for c in _body_card_actions(selected_slot,selected_card):
   candidates.append(_body_details_candidate_slice(c))
  var single=_single_body_card_action(selected_slot,selected_card)
  if not single.is_empty(): candidates.append(_body_details_candidate_slice(single))
 if mode!="pick": usable={}
 elif not usable is Dictionary: usable=_pick_usable_parts()
 var overlay=[]
 if mode=="restraint":
  # The picker's layout key plus every frame's value key (durability, grade, tier); refusals stay inside it.
  var source=_restraint_source()
  var frames=_restraint_frames(source)
  overlay=[_restraint_source_id(source),RestraintPicker.presentation_key(frames),frames.map(func(f):return RestraintPicker.value_key(f)),restraint_focus,localization.locale]
  # Looking shows more than the frames: the plate, and on a pinned card the whole projected piece.
  if String(source.get("kind",""))=="inspect": overlay+=[_restraint_plate(),restraint_pinned,frames.map(func(f):return [f.piece,f.places,f.fire])]
 elif mode!="": overlay=BodyOverlay.presentation_key(self,mode=="pick",_body_overlay_region(),_body_overlay_area(),usable)
 return [String(selected_slot),String(selected_card),String(selected_candidate),bool(show_body),bool(view.pending_retain),bool(view.guard_bind.is_empty()),faces,candidates,mode,overlay,battle_regions.get("overlay",Rect2())]

func _body_details_live_count(root: Node, node_name: String) -> int:
 var n=0
 if not is_instance_valid(root): return 0
 for node in root.find_children(node_name,"",true,false):
  if is_instance_valid(node) and node.is_inside_tree(): n+=1
 return n

func _body_details_key_hit(key) -> bool:
 if _body_details_key!=key: return false
 if not is_instance_valid(layout): return false
 if _body_details_live_count(layout,"BodyOverlay")!=(0 if key[8] in ["","restraint"] else 1): return false
 if key[8]=="": return _body_details_live_count(layout,"RetainSelectionBar")==1
 if key[8]=="restraint": return _body_details_live_count(layout,"RestraintPicker")==1
 if key[8]=="pick": return true
 var live=[]
 for node in layout.find_children("EquipmentDetails","",true,false):
  if is_instance_valid(node) and node.is_inside_tree(): live.append(node)
 if live.size()!=1: return false
 if _body_details_live_count(live[0],"CloseEquipmentDetails")!=1: return false
 # The card column lives with the detail column.
 return _body_details_live_count(layout,"BodyCardColumn")==1

# One section sync reads the pick usability once and shares it with the key, the overlay sync and
# the key stored after the rebuild.
func _refresh_body_details_section() -> void:
 var usable=_pick_usable_parts() if _body_overlay_mode()=="pick" else {}
 var key=_body_details_presentation_key(usable)
 if _body_details_key_hit(key):
  return
 _remove_local_panel("EquipmentDetails");_remove_local_panel("RetainSelectionBar")
 _body_overlay_sync(usable)
 _body_details(usable)
 if selected_card!="" and not _selecting_hand(): DragTargets.focus_bodies(self,{"card_uid":selected_card,"free":card_faces.get(selected_card,false),"version":view.version})

func _body_details(usable=null) -> void:
 if _body_overlay_mode()=="":
  # Retained cards are chosen from a bar above the hand, not from the body overlay.
  _retain_bar();_body_details_key=_body_details_presentation_key(usable);return
 # Only a chosen card has a detail column: the restraint picker and the pick grid are their whole
 # layer (configured by _body_overlay_sync), and a card that left the hand has nothing to list.
 var picked=view.hand.filter(func(c):return c.uid==selected_card)
 if _body_overlay_mode()!="card" or picked.is_empty():
  _body_details_key=_body_details_presentation_key(usable);return
 var card=picked[0]
 var panel=_panel(BodyOverlay.detail_rect(battle_regions,_body_overlay_area()));panel.name="EquipmentDetails";panel.z_index=180
 var v=VBoxContainer.new();v.add_theme_constant_override("separation",8);panel.add_child(v)
 var heading=HBoxContainer.new();v.add_child(heading)
 var title=_label(_body_at(selected_slot).name+" · 解缚",20,Palette.color(&"accent.primary"));title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;heading.add_child(title)
 var close=_button("关闭 ×",func():_close_body_overlay();render(view),Palette.color(&"text.muted"))
 close.name="CloseEquipmentDetails";heading.add_child(close)
 _body_card_column(card)
 var content=_scroll(v)
 content.add_child(_label(card.name,22,Palette.color(&"accent.focus")))
 var bind_action=TargetQueries.find(view,"card",{"uid":selected_card,"target":"guard_bind","free":card_faces.get(selected_card,false)})
 if not bind_action.is_empty():
  _guard_bind_row(content,bind_action)
  content.add_child(HSeparator.new())
 var choices=_body_card_actions(selected_slot,selected_card)
 var single=_single_body_card_action(selected_slot,selected_card)
 if not single.is_empty(): selected_candidate=TargetQueries.fact_key(single)
 for c in choices:
  if c.payload.free==card_faces.get(selected_card,false): _card_target(content,c)
  elif not choices.any(func(other):return other.payload.free==card_faces.get(selected_card,false)):
   var face_name=card_face_name(card.type,card.uid,c.payload.free)
   if face_name!="": content.add_child(_label("请右键切换到"+face_name+"。",14,Palette.color(&"state.danger")))
 _body_details_key=_body_details_presentation_key(usable)

# Card column of the overlay: the selected card's large face (flippable) with cancel. Removed together
# with EquipmentDetails.
func _body_card_column(card: Dictionary) -> void:
 var column=_panel(BodyOverlay.card_rect(battle_regions,_body_overlay_area()));column.name="BodyCardColumn";column.z_index=180
 var v=VBoxContainer.new();v.add_theme_constant_override("separation",8);column.add_child(v)
 # The large face starts on the hand card's face; flipping it only changes this display.
 card_faces["display_body_"+card.uid+"_"+card.type]=card_faces.get(card.uid,false)
 var face=_display_card(card.type,v,Callable(),"body_"+card.uid,Vector2(226,290),String(card.get("physical_uid","")))
 face.name="BodyCardFace"
 var row=HBoxContainer.new();row.add_theme_constant_override("separation",8);v.add_child(row)
 var flip=_button("翻面",func():face.flip_requested.emit(),Palette.color(&"accent.focus"));flip.name="BodyCardFlip";flip.visible=not face.single_face;row.add_child(flip)
 var cancel=_button("取消",func():_close_body_overlay();render(view),Palette.color(&"text.muted"))
 cancel.name="BodyCardCancel";row.add_child(cancel)

# In the coarse column the bar stands on the top edge of the powers key and grows upwards with its content, so
# it never covers that key. Skipping takes rows of its own there: inside the row of cards its words wrap to one
# character a line and would push the cards off the page.
func _retain_bar() -> void:
 if not view.pending_retain: return
 var coarse=bool(battle_regions.coarse)
 var panel=_panel(Rect2(384,battle_regions.powers_transit.position.y-126 if coarse else 420.0,1195,126));panel.name="RetainSelectionBar";panel.z_index=180
 if coarse: panel.grow_vertical=Control.GROW_DIRECTION_BEGIN
 var v=VBoxContainer.new();v.add_theme_constant_override("separation",6);panel.add_child(v)
 v.add_child(_label("还可保留%d张，保留至下回合结束" % view.retain_left,16,Palette.color(&"accent.focus")))
 var row=HBoxContainer.new();row.add_theme_constant_override("separation",8);v.add_child(row)
 for c in TargetQueries.facts(view,"retain"): _action_row(v if coarse and c.payload.kind=="retain_skip" else row,c)

func _equipment_card_face(box: Node,e: Dictionary,location: String,accent: Color,compact: bool=false) -> void:
 if location!="": box.add_child(_label(location,12,Palette.color(&"accent.focus")))
 var name_label=_label(e.name,14,Palette.color(&"accent.primary"));name_label.custom_minimum_size.y=0 if compact else 36;box.add_child(name_label)
 box.add_child(_label(e.material_name,11,Palette.color(&"text.muted")))
 if not e.get("lock_only",false):
  box.add_child(_label("耐久 %s / %s" % [game.number(e.durability),game.number(e.maximum)],12,Palette.color(&"text.body")))
  var meter=_bar(e.durability,e.maximum,accent);meter.custom_minimum_size.y=6;box.add_child(meter)
 var tightness=HBoxContainer.new();box.add_child(tightness)
 var tier_label=_label("无耐久" if e.get("lock_only",false) else ("无紧度" if e.get("no_tightness",false) else "紧度 %d档" % e.tier),12,accent)
 tier_label.autowrap_mode=TextServer.AUTOWRAP_OFF
 tightness.add_child(tier_label)
 _equipment_lock(tightness,e.locked,e.id,e.lockable)
 if e.linked: box.add_child(_label("共享耐久",12,Palette.color(&"accent.focus")))
 if e.card_status!="": box.add_child(_label(e.card_status,12,Palette.color(&"accent.focus")))

func _equipment_lock(parent: Node, locked: bool, id: String, lockable: bool) -> void:
 var icon=preload("res://ui/equipment_lock.gd").new()
 icon.name="EquipmentLock_"+id;icon.locked=locked;icon.lockable=lockable
 parent.add_child(icon)

func _action_row(parent: Node,c: Dictionary,label: String="") -> void:
 if c.payload.kind=="retain":
  var choices=view.hand.filter(func(card):return card.uid==c.payload.uid)
  if not choices.is_empty():
   var face=_display_card(choices[0].type,parent,func():command_router.emit(String(c.payload.get("kind","")),c),"retain_"+c.payload.uid)
   face.disabled=not c.valid;candidate_buttons[TargetQueries.fact_key(c)]=face
   return
 var fee=str(c.cost)+"能量"+(" / "+game.number(c.mana)+"魔力" if c.mana>0 else "")
 if c.payload.kind=="service": fee=game.number(c.mana)+("魔瓶魔力" if c.payload.get("payment","")=="flask" else "魔力") if c.mana>0 else "免费"
 var targeted=DragTargets.targeted(c)
 var b=_button((c.label if label.is_empty() else label)+("" if c.group in ["route","reward","rest_service","service_flow","demo_exit"] else " · "+fee),func(): command_router.emit(String(c.payload.get("kind","")),c),Palette.color(&"state.danger") if c.risk!="" else Palette.color(&"accent.primary"),targeted)
 if targeted: DragTargets.source(self,b,c)
 b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 b.disabled=not c.valid
 parent.add_child(b); candidate_buttons[TargetQueries.fact_key(c)]=b
 if c.has("release_preview") and c.valid: preload("res://ui/release_details.gd").preview(self,parent,c)
 else: parent.add_child(_label(detail_of(c) if c.valid else c.reason,14,Palette.color(&"text.muted") if c.valid else Palette.color(&"state.danger")))
 if c.risk!="" and c.valid: parent.add_child(_label(c.risk,13,Palette.color(&"state.danger")))

# Capture-bind row: the same receiver as the stage bar (click or drop submits through it), at the
# top of a detail column. Shared by the drop/click-to-use cells and card mode's detail column.
func _guard_bind_row(parent: Node,bind: Dictionary) -> void:
 var row=_guard_bind_drop_target(Rect2(0,0,1,48),"OverlayGuardBindTarget")
 row.get_parent().remove_child(row);parent.add_child(row)
 row.custom_minimum_size=Vector2(0,48);localization.write(row,&"text",localization.piece("捕缚 · ")+(game.number(bind.payload.preview.damage)+localization.piece("点伤害") if bind.payload.has("preview") else bind.label))

# One row of the chosen card on the inspected part in card mode's detail column. Display only:
# the row is picked by clicking the part (_pick_player_part) or a listed cell, never here.
func _card_target(parent: Node,c: Dictionary) -> void:
 var fee=str(c.cost)+"能量"+(" / "+game.number(c.mana)+"魔力" if c.mana>0 else "")
 parent.add_child(_label(c.label+" · "+fee,16,Palette.color(&"accent.focus") if c.valid else Palette.color(&"text.muted")))
 var equipment=_body_at(selected_slot).targets.get(c.payload.target,{})
 if not equipment.is_empty(): parent.add_child(_label(equipment.position_text+" · "+equipment.get("layer_label",""),12,Palette.color(&"text.muted")))
 if not c.valid: parent.add_child(_label(c.reason,14,Palette.color(&"state.danger")))
 elif c.risk!="": parent.add_child(_label(c.risk,14,Palette.color(&"state.danger")))
 if selected_candidate==TargetQueries.fact_key(c) and c.valid:
  if c.has("release_preview"): preload("res://ui/release_details.gd").preview(self,parent,c)
  else: parent.add_child(_label(detail_of(c),15,Palette.color(&"text.body")))

func _rewards() -> void:
 preload("res://ui/reward_screen.gd").build(self)

func _practice_screen() -> void:
 var panel=_panel(Rect2(415,172,1100,506))
 var v=VBoxContainer.new(); v.add_theme_constant_override("separation",20); panel.add_child(v)
 v.add_child(_label("装备练习结束" if view.phase=="cleared" else "装备练习",28,Palette.color(&"accent.primary")))
 v.add_child(_label(view.practice_description,19))
 v.add_child(_label(view.practice_hint,18,Palette.color(&"accent.focus")))
 if view.phase=="pack":
  v.add_child(_label("道具 · %d / %d格" % [view.carried_items,view.capacity],18,Palette.color(&"state.danger")))
  for c in TargetQueries.facts(view,"flow"): _action_row(v,c)
 elif view.phase=="rest": v.add_child(_button("返回练习",func(): show_route=false; render(view),Palette.color(&"accent.focus")))
 if view.phase=="cleared":
  v.add_child(_button("再次练习",func(): restart(view.seed,true,view.practice_kind)))
  v.add_child(_button("从入口开始塔路",func(): restart(view.seed)))
 if view.phase!="rest": v.add_child(_label(view.summary,16,Palette.color(&"text.muted")))

func _capture_screen() -> void:
 if capture_intro_required(view,capture_intro_acknowledged):
  _capture_intro_screen()
  return
 var panel=_panel(Rect2(405,158,895,652));panel.name="PrisonIntakePanel"
 var row=HBoxContainer.new();row.add_theme_constant_override("separation",24);panel.add_child(row)
 var left=VBoxContainer.new();left.custom_minimum_size.x=300;row.add_child(left)
 var artwork=PanelContainer.new();artwork.name="PrisonIntakeArtwork";artwork.custom_minimum_size=Vector2(300,520)
 artwork.add_theme_stylebox_override("panel",_style(Palette.color(&"screen.artwork_bg"),Palette.color(&"line.border")));left.add_child(artwork)
 artwork.add_child(_guard_portrait(game.Prison.SENIOR_GUARD,Vector2(300,520)))
 var right=VBoxContainer.new();right.name="PrisonIntakeContent";right.size_flags_horizontal=Control.SIZE_EXPAND_FILL;right.add_theme_constant_override("separation",12);row.add_child(right)
 right.add_child(_label("监狱收押",25,Palette.color(&"accent.primary")))
 var banner=PanelContainer.new();banner.name="PrisonIntakeBanner";banner.custom_minimum_size.y=64
 banner.add_theme_stylebox_override("panel",_style(Palette.color(&"screen.success_banner_bg"),Palette.color(&"screen.success")));right.add_child(banner)
 var banner_label=_label("✓  收押完成",30,Palette.color(&"screen.success"));banner_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;banner.add_child(banner_label)
 var prose=_scroll(right);prose.name="PrisonIntakeNarrative";prose.get_parent().name="PrisonIntakeNarrativeScroll"
 var scene=view.capture.get("intake_scene",{})
 if scene.is_empty():
  prose.add_child(_label("棕发狱警把你押到牢门前，逐件收紧新添的拘束，最后在登记板上盖下印章。",18,Palette.color(&"text.body")))
 else:
  prose.add_child(_label(scene.opening,18,Palette.color(&"text.body")))
  prose.add_child(_label("“%s”" % scene.guard_intro,18,Palette.color(&"accent.focus")))
  for line in scene.restraints: prose.add_child(_label(line,17,Palette.color(&"text.body")))
  for line in scene.links: prose.add_child(_label(line,17,Palette.color(&"text.body")))
  for line in scene.toys: prose.add_child(_label(line,17,Palette.color(&"text.body")))
  prose.add_child(_label(scene.milking,18,Palette.color(&"text.body")))
  prose.add_child(_label(scene.closing,18,Palette.color(&"text.body")))
  prose.add_child(_label("“%s”" % scene.guard_done,18,Palette.color(&"accent.focus")))
 var climax=scene.get("climax",{})
 right.add_child(_label("警戒度 %d　·　没收道具 %d件　·　榨取魔力 %s" % [view.security,view.capture.confiscated,game.number(climax.get("mana_lost",0.0))],15,Palette.color(&"text.muted")))
 right.add_child(HSeparator.new())
 var options=VBoxContainer.new();options.name="PrisonIntakeChoices";options.add_theme_constant_override("separation",8);right.add_child(options)
 for c in TargetQueries.facts(view,"prison"): preload("res://ui/event_screen.gd").action(self,options,c)
 if view.practice:
  left.add_child(_button("再次挑战",func(): restart(view.seed,true,view.practice_kind),Palette.color(&"accent.focus")))
 else:
  left.add_child(_button("重新开始",func(): restart(view.seed),Palette.color(&"accent.focus")))
 left.add_child(_button("其他练习",func():_open_drawer("show_settings")))

static func capture_intro_required(snapshot: Dictionary, acknowledged: bool) -> bool:
 return snapshot.get("character_id","original")=="original" and not acknowledged

static func capture_intro_art_key(snapshot: Dictionary, fixed_portrait: bool) -> String:
 if fixed_portrait or "flat_lock" in snapshot.get("equipment_portrait_layers",[]): return "flat_lock"
 var material_points=snapshot.get("body_coverage",{}).get("material_points",{})
 var leather=material_points.get("leather",[]).size()
 var rope=material_points.get("rope",[]).size()
 return "leather" if leather>rope else "rope"

func _capture_intro_screen() -> void:
 var art_key=capture_intro_art_key(view,display_settings.fixed_hero_portrait)
 var panel=_panel(Rect2(405,158,895,652));panel.name="PrisonCaptureIntroPanel"
 var row=HBoxContainer.new();row.add_theme_constant_override("separation",28);panel.add_child(row)
 var artwork_frame=PanelContainer.new();artwork_frame.custom_minimum_size=Vector2(370,620)
 artwork_frame.add_theme_stylebox_override("panel",_style(Palette.color(&"screen.artwork_bg"),Palette.color(&"line.border")));row.add_child(artwork_frame)
 var artwork=TextureRect.new();artwork.name="PrisonCaptureIntroArtwork";artwork.texture=PRISON_CAPTURE_INTRO_ART[art_key]
 artwork.set_meta("variant",art_key);artwork.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;artwork.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;artwork.mouse_filter=Control.MOUSE_FILTER_IGNORE
 artwork_frame.add_child(artwork)
 var content=VBoxContainer.new();content.size_flags_horizontal=Control.SIZE_EXPAND_FILL;content.add_theme_constant_override("separation",20);row.add_child(content)
 var title=_label(_kept("ui.prison_capture_intro.title","你被抓住了！"),32,Palette.color(&"state.danger"));title.name="PrisonCaptureIntroTitle";content.add_child(title)
 content.add_child(HSeparator.new())
 var body=_label(_kept("ui.prison_capture_intro.body","“老实点！”\n\n魅魔狱警拽了拽牵引绳，等待你的，将会是一段牢狱生活。"),21,Palette.color(&"text.body"));body.name="PrisonCaptureIntroText";body.size_flags_vertical=Control.SIZE_EXPAND_FILL;content.add_child(body)
 var continue_button=_button(_kept("ui.prison_capture_intro.continue","继续"),func():
  capture_intro_acknowledged=true
  render(view),Palette.color(&"accent.focus"))
 continue_button.name="PrisonCaptureIntroContinue";content.add_child(continue_button)

func _inspection_screen() -> void:
 if view.phase in ["pack","prison_end"]:
  var flow_panel=_panel(Rect2(397,158,1140,530))
  var flow=VBoxContainer.new();flow.add_theme_constant_override("separation",14);flow_panel.add_child(flow)
  if view.phase=="pack":
   flow.add_child(_label("整理随身道具",29,Palette.color(&"accent.primary")))
   flow.add_child(_label("反抗战后的整备结束。先使用或放弃超出容量的工具，再返回牢房；巡视继续暂停。",20))
   flow.add_child(_button("打开道具栏",func():_open_drawer("show_items"),Palette.color(&"accent.focus")))
   for c in TargetQueries.facts(view,"flow"): _action_row(flow,c)
  else:
   flow.add_child(_label("本次逃脱失败",29,Palette.color(&"state.danger")))
   flow.add_child(_label("监狱警戒度已经达到5，普通逃脱流程结束。",21))
   flow.add_child(_label(view.prison.terminal_text,18,Palette.color(&"accent.primary")))
   flow.add_child(_label("可在左侧查看最终装备；选择重新开始会替换本局进度。",17,Palette.color(&"text.muted")))
   flow.add_child(_button("重新开始一局",func():restart(view.seed),Palette.color(&"accent.focus")))
  return
 var panel=_panel(Rect2(405,158,895,652));panel.name="PrisonInspectionPanel"
 var row=HBoxContainer.new();row.add_theme_constant_override("separation",24);panel.add_child(row)
 var left=VBoxContainer.new();left.custom_minimum_size.x=300;row.add_child(left)
 var artwork=PanelContainer.new();artwork.name="PrisonInspectionArtwork";artwork.custom_minimum_size=Vector2(300,520)
 artwork.add_theme_stylebox_override("panel",_style(Palette.color(&"screen.artwork_bg"),Palette.color(&"line.border")));left.add_child(artwork)
 if view.phase=="inspection": artwork.add_child(_guard_portrait(view.prison.get("guard_visual",game.Prison.PATROL_GUARD),Vector2(300,520)))
 var v=VBoxContainer.new();v.size_flags_horizontal=Control.SIZE_EXPAND_FILL;v.add_theme_constant_override("separation",14);row.add_child(v)
 var p=view.prison
 v.add_child(_label("狱警巡视",25,Palette.color(&"accent.primary")))
 var status=p.get("result_status","neutral")
 var tone=Palette.color(&"screen.success") if status=="success" else (Palette.color(&"screen.failure") if status=="failure" else Palette.color(&"accent.primary"))
 var banner=PanelContainer.new();banner.name="PrisonInspectionBanner";banner.custom_minimum_size.y=64
 banner.set_meta("result_status",status);banner.add_theme_stylebox_override("panel",_style(Color(tone.r*0.14,tone.g*0.14,tone.b*0.14,1),tone));v.add_child(banner)
 var banner_text={"arrival":"◇  巡视开始","result":"✓  登记无误" if status=="success" else "×  发现问题","done":"✓  检查通过" if status=="success" else "×  处罚执行"}[p.stage]
 var banner_label=_label(banner_text,30,tone);banner_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;banner.add_child(banner_label)
 var prose=_scroll(v);prose.name="PrisonInspectionNarrative";prose.get_parent().name="PrisonInspectionNarrativeScroll"
 if p.get("narrative","")!="": prose.add_child(_label(p.narrative,18,Palette.color(&"text.body")))
 if p.get("guard_dialogue","")!="": prose.add_child(_label("“%s”" % p.guard_dialogue,18,Palette.color(&"accent.focus")))
 if p.stage!="arrival" and p.report!="": prose.add_child(_label(p.report,18,Palette.color(&"text.body")))
 v.add_child(_label(p.sentence,15,Palette.color(&"text.muted")))
 v.add_child(HSeparator.new())
 var options=VBoxContainer.new();options.name="PrisonInspectionChoices";options.add_theme_constant_override("separation",8);v.add_child(options)
 for c in TargetQueries.facts(view,"prison"): EventScreen.action(self,options,c)

func _prison_controls() -> void:
 var p=view.prison
 var panel=_panel(Rect2(803,155,735,337));panel.name="PrisonControls"
 var v=VBoxContainer.new();v.add_theme_constant_override("separation",8);panel.add_child(v)
 var heading=HBoxContainer.new();v.add_child(heading)
 var title=_label("巡视暂停" if p.paused else "巡视剩余 %d 回合" % p.left,20,Palette.color(&"accent.primary"))
 title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;heading.add_child(title)
 var remaining=_label("待探索 %d" % p.remaining,16,Palette.color(&"text.muted"));remaining.name="PrisonRemaining";remaining.autowrap_mode=TextServer.AUTOWRAP_OFF;heading.add_child(remaining)
 var sentence=_label(p.sentence,16,Palette.color(&"accent.focus"));sentence.name="PrisonSentence";v.add_child(sentence)
 var selected=p.space.sites.filter(func(site):return site.id==prison_detail and not site.interaction.is_empty())
 if not selected.is_empty():
  _prison_location_details(v,selected[0]);return
 prison_detail=""
 if view.pending_retain: v.add_child(_label("先选好要保留的手牌，再继续探索。",15,Palette.color(&"accent.focus")))
 var info="最多%d格 · %d能量 / 次" % [p.space.stride,p.space.cost]
 if p.space.fall.chance>0: info+=" · 摔倒率 %s%%" % game.number(p.space.fall.chance*100)
 v.add_child(_label(info,15,Palette.color(&"accent.focus")))
 var scroll=_scroll(v);scroll.name="PrisonExploration"
 var grid=GridContainer.new();grid.columns=2;grid.add_theme_constant_override("h_separation",10);grid.add_theme_constant_override("v_separation",8);scroll.add_child(grid)
 var locations=p.space.sites.filter(func(site):return site.has("installed"))+p.space.sites.filter(func(site):return not site.has("installed"))
 for site in locations:
  var tile=PanelContainer.new();tile.name="PrisonSite_"+site.id
  tile.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  tile.add_theme_stylebox_override("panel",_style(Palette.color(&"prison.site_bg"),Palette.color(&"accent.focus") if site.here or (p.space.blind and site.near) else Palette.color(&"line.border"),8));grid.add_child(tile)
  var box=VBoxContainer.new();box.add_theme_constant_override("separation",4);tile.add_child(box)
  var name_label=_label(site.label+(" · 当前" if site.here else ""),16,Palette.color(&"accent.focus") if site.here or (p.space.blind and site.near) else Palette.color(&"accent.primary"));box.add_child(name_label)
  if not p.space.blind:
   box.add_child(_label("%s · %s" % [site.bearing,"靠墙" if site.wall_distance==0 else "离墙%d格" % site.wall_distance],13,Palette.color(&"text.muted")))
   box.add_child(_prison_distance_meter(site))
  elif site.near: box.add_child(_label("两格以内",13,Palette.color(&"accent.focus")))
  if site.has("installed"): box.add_child(_label("%s · 剩余%d次" % [site.installed.mount,site.installed.uses],13,Palette.color(&"accent.focus")))
  var row=HBoxContainer.new();box.add_child(row)
  if not p.space.blind and not site.here:
   var c=TargetQueries.find(view,"prison",{"action":"explore","site":site.id})
   if not c.is_empty():
    var go=_button("前往",func():command_router.emit(String(c.payload.get("kind","")),c),Palette.color(&"accent.focus"));go.disabled=not c.valid;go.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(go);candidate_buttons[c.key]=go
  if not site.interaction.is_empty():
   var inspect=_button("查看 ›",func():prison_detail=site.id;render(view),Palette.color(&"accent.primary"))
   inspect.name="InspectPrison_"+site.id;inspect.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(inspect)
  if site.get("wall_warning","")!="": box.add_child(_label(site.wall_warning,13,Palette.color(&"state.danger")))
 if p.space.blind:
  var directions=GridContainer.new();directions.columns=2;scroll.add_child(directions)
  for c in TargetQueries.select(view,"prison",{"action":"explore"}):
   var choice=VBoxContainer.new();choice.size_flags_horizontal=Control.SIZE_EXPAND_FILL;directions.add_child(choice)
   var b=_button(c.label,func():command_router.emit(String(c.payload.get("kind","")),c),Palette.color(&"accent.focus"));b.disabled=not c.valid;b.size_flags_horizontal=Control.SIZE_EXPAND_FILL;choice.add_child(b);candidate_buttons[c.key]=b
   if c.payload.wall_warning!="": choice.add_child(_label(c.payload.wall_warning,13,Palette.color(&"state.danger")))
 # Common movement limitations appear once, instead of after every destination.
 var reasons=[]
 for c in TargetQueries.select(view,"prison",{"action":"explore"}):
  if not c.valid and c.reason!="已经在这里。" and c.reason not in reasons: reasons.append(c.reason)
 if not reasons.is_empty(): v.add_child(_label("\n".join(reasons),13,Palette.color(&"state.danger")))

func _prison_distance_meter(site: Dictionary) -> Control:
 var meter=PanelContainer.new();meter.name="PrisonDistance_"+site.id
 meter.custom_minimum_size.y=22;meter.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
 var scale=maxi(1,maxi(site.distance,site.initial_distance))
 # The red layer is exposed only beyond the original distance; both share one scale.
 var overflow=_bar(site.distance,scale,Palette.color(&"state.danger"));overflow.custom_minimum_size.y=22;overflow.name="Overflow";meter.add_child(overflow)
 var normal=_bar(mini(site.distance,site.initial_distance),scale,Palette.color(&"accent.focus"));normal.custom_minimum_size.y=22;normal.name="Normal"
 normal.add_theme_stylebox_override("background",StyleBoxEmpty.new());meter.add_child(normal)
 var text=_label("当前%d格 · 初始%d格" % [site.distance,site.initial_distance],12,Palette.color(&"text.body"))
 text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;text.autowrap_mode=TextServer.AUTOWRAP_OFF
 # An opaque text outline keeps small numbers legible over either fill colour.
 text.add_theme_color_override("font_outline_color",Palette.color(&"prison.distance_outline"));text.add_theme_constant_override("outline_size",4)
 meter.add_child(text);_ignore_mouse(meter)
 return meter

func _prison_location_details(parent: Node,site: Dictionary) -> void:
 var heading=HBoxContainer.new();parent.add_child(heading)
 var back=_button("‹ 返回地点",func():prison_detail="";render(view),Palette.color(&"text.muted"));back.name="PrisonDetailsBack";heading.add_child(back)
 var location_title=_label(site.label,20,Palette.color(&"accent.primary"));location_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;heading.add_child(location_title)
 var scroll=_scroll(parent);scroll.name="PrisonLocationDetails"
 var kind=site.interaction.kind
 var installed=kind=="item" and view.items.any(func(i):return i.id==site.interaction.item and i.installed)
 if not site.get("installation_points",[]).is_empty():
  var points=site.installation_points.map(func(point):return point.short_label+" · "+("空闲" if point.occupant=="" else "已占用"))
  scroll.add_child(_label("   /   ".join(points),13,Palette.color(&"accent.focus")))
  if not installed:
   var carry=view.items.filter(func(i):return not i.installed and not TargetQueries.select(view,"item",{"item":i.id}).filter(func(c):return c.payload.kind=="item_install").is_empty())
   if not carry.is_empty():
    if not carry.any(func(i):return i.id==selected_item): selected_item=carry[0].id
    var picker=OptionButton.new();picker.name="WallToolPicker"
    for item in carry:
     picker.add_item(item.name)
     if item.id==selected_item: picker.select(picker.item_count-1)
    picker.item_selected.connect(func(index):selected_item=carry[index].id;render(view));scroll.add_child(picker)
    for c in TargetQueries.select(view,"item",{"kind":"item_install","item":selected_item}): _compact_action(scroll,c)
 if kind=="door":
  # A click submits only while the restraint picker is open and raised the door (a mixed target):
  # the door row once, through the router like receive_card; otherwise it does nothing.
  var door_click=func():
   if _body_overlay_mode()!="restraint" or not "prison_door" in _restraint_mixed_targets(_restraint_source()): return
   var row=_restraint_door(_restraint_source())
   command_router.emit(String(row.payload.get("kind","")),row,int(view.version))
  var door=_button("牢门 · "+("已打开" if view.prison.door_open else "上锁"),door_click,Palette.color(&"accent.focus"),true)
  door.hover_card=func(data):
   var c=_door_candidate(data)
   _drag_rejection(door,"需要开锁牌的拘束面。" if c.is_empty() else ("" if c.valid else c.reason))
  door.accept_card=func(data):
   var c=_door_candidate(data)
   return not c.is_empty() and c.valid
  door.receive_card=func(data):
   var c=_door_candidate(data)
   if not c.is_empty() and c.valid: command_router.emit_deferred(String(c.payload.get("kind","")),c,int(data.version))
  scroll.add_child(door);actor_targets["prison_door"]=door
 elif kind=="vent": scroll.add_child(_label("格栅 %d / %d" % [view.prison.vent_hits,view.prison.vent_total],18,Palette.color(&"accent.focus")))
 if installed:
  var item=view.items.filter(func(i):return i.id==site.interaction.item)[0]
  scroll.add_child(_label(item.contact_text,13,Palette.color(&"accent.focus")))
  scroll.add_child(_label(item.passive_text,15,Palette.color(&"accent.focus")))
 var selected_actions=[]
 # C-F-5（O-6 的产品侧收口）：本页不再直读整表（view.display_facts 是按需求裁剪的投影），改走组查询——
 # 监狱页读 item／prison 两组；两组都不在 PRESENT_DEMAND 的声明行里（审查 RF-2 纠错）：page 域读组由
 # 全组回落承载（tests/architecture_cases.gd::F_DEMAND_EXCLUSIONS 的 page 行理由=page），item 另属
 # core/command_registry.gd::VIEW_FACT_GROUPS 承接组（同表 drawers 行理由=VIEW）。
 # 拼接序＝单元表序（审查 RF-1：65e1c08 曾拼成 prison 先、item 后，与 FACT_UNITS action_tail 段
 # item_action order=7 先于 prison_tail order=9 相反，本批恢复；两组各自内部按原序拼接）。呈现序两层
 # 都与改动前一致：compact 行每页只来自单组，item_use 行统一进末尾网格；组合序由
 # tests/architecture_cases.gd::prison_page_row_order_is_pinned 钉住（顺序颠倒即红）。
 var page_rows=TargetQueries.select(view,"item",{"item":site.interaction.item}) if kind=="item" else TargetQueries.facts(view,"item")
 page_rows.append_array(TargetQueries.facts(view,"prison"))
 for c in page_rows:
  var matches=(kind=="door" and ((c.payload.kind=="prison" and c.payload.action in ["key","door_exit","unlock"]) or (c.payload.kind=="item_use" and c.payload.target=="prison_door"))) or (kind=="vent" and c.payload.kind=="prison" and c.payload.action in ["vent_kick","vent_exit"]) or (kind=="item" and c.payload.get("item","")==site.interaction.item)
  if matches and c.payload.kind!="item_install": selected_actions.append(c)
 for c in selected_actions:
  if c.payload.kind!="item_use": _compact_action(scroll,c)
 var targets=selected_actions.filter(func(c):return c.payload.kind=="item_use")
 targets.sort_custom(func(a,b):return a.valid and not b.valid)
 var grid=GridContainer.new();grid.columns=2;grid.add_theme_constant_override("h_separation",8);grid.add_theme_constant_override("v_separation",8);scroll.add_child(grid)
 for c in targets: _tool_target_card(grid,c)
 if selected_actions.is_empty() and kind=="item": scroll.add_child(_label("请重新选择可用工具。",14,Palette.color(&"text.muted")))

func _compact_action(parent: Node,c: Dictionary,caption: String="",show_free_cost: bool=true) -> void:
 var label=c.label if caption=="" else caption
 if c.cost>0 or show_free_cost: label+=" · %d能量" % c.cost
 if c.mana>0: label+=" · %s魔力" % game.number(c.mana)
 var targeted=DragTargets.targeted(c)
 var button=_button(label,func():command_router.emit(String(c.payload.get("kind","")),c),Palette.color(&"accent.focus"),targeted)
 if targeted: DragTargets.source(self,button,c)
 button.disabled=not c.valid;button.tooltip_text=detail_of(c) if c.valid else c.reason
 parent.add_child(button);candidate_buttons[TargetQueries.fact_key(c)]=button
 if not c.valid: parent.add_child(_label(c.reason,13,Palette.color(&"state.danger")))
 elif c.risk!="": parent.add_child(_label(c.risk,13,Palette.color(&"state.danger")))
 elif c.payload.kind in ["item_install","item_retrieve"]: parent.add_child(_label(detail_of(c),13,Palette.color(&"accent.focus")))

func _tool_target_card(parent: Node,c: Dictionary) -> void:
 var equipment={}
 for body in view.body_groups:
  if body.targets.has(c.payload.target):
   equipment=body.targets[c.payload.target];break
 if equipment.is_empty():
  var fallback=VBoxContainer.new();fallback.size_flags_horizontal=Control.SIZE_EXPAND_FILL;parent.add_child(fallback)
  _action_row(fallback,c);return
 var panel=PanelContainer.new();panel.name="ToolTarget_"+c.payload.target;panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 panel.add_theme_stylebox_override("panel",_style(Palette.color(&"tool_target.card_bg"),Palette.color(&"accent.focus") if c.valid else Palette.color(&"text.muted"),8));parent.add_child(panel)
 var box=VBoxContainer.new();panel.add_child(box)
 _compact_action(box,c,"使用工具 · 1次")
 _equipment_card_face(box,equipment,equipment.get("position_text",""),Palette.color(&"accent.focus") if c.valid else Palette.color(&"text.muted"),true)
 if c.valid: box.add_child(_label(detail_of(c),13,Palette.color(&"accent.focus")))

# 牢门开锁落点（拖放域，批 R4）：显示事实取用；回退保持末条拒绝（原行动索引语义）。
func _door_candidate(data: Dictionary) -> Dictionary:
 if data.get("version",-1)!=view.version or data.get("free",true): return {}
 return TargetQueries.first_usable(TargetQueries.select(view,"prison",{"action":"unlock","uid":data.get("card_uid","")}),"last")

func _route_screen() -> void:
 var current=view.route.filter(func(r):return r.current)[0].id
 if view.tower_start_pending:
  var starts=view.route.filter(func(r):return r.status=="available")
  if not starts.is_empty(): current=starts[0].id
 if map_current_room!=current:
  map_current_room=current; map_scroll_value=-1; route_focus=current
 if not view.route.any(func(r):return r.id==route_focus): route_focus=current
 var panel=_panel(Rect2(376,68,1212,820));panel.name="RouteWorkspace"
 var row=HBoxContainer.new();row.add_theme_constant_override("separation",12);panel.add_child(row)
 var map_column=VBoxContainer.new();map_column.name="RouteMapColumn"
 map_column.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 map_column.add_theme_constant_override("separation",4);row.add_child(map_column)
 if view.tower_start_pending:
  var title=_label("选择出狱起点 · 第10—11层战斗、事件或商店 · 0回合",20,Palette.color(&"accent.primary"))
  title.name="PrisonStartTitle";map_column.add_child(title)
 var relic_strip=layout.find_child("RelicStrip",true,false)
 if relic_strip!=null:
  relic_strip.reparent(map_column)
  relic_strip.custom_minimum_size=Vector2(0,48)
  relic_strip.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  relic_strip.position=Vector2.ZERO
 var scroll=ScrollContainer.new(); scroll.name="TowerMapScroll"
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
 map_column.add_child(scroll)
 var graph=RouteMap.new(); graph.name="TowerRoute"
 graph.region_name=view.map_name
 graph.localize=localization.display
 graph.rooms=view.route; graph.selected=route_focus
 var drawing_key=view.map_name+str(view.seed)+JSON.stringify(view.route.map(func(room):return [room.id,room.floor,room.lane,room.paths.map(func(path):return path.to)]))
 if not map_drawings.has(drawing_key): map_drawings[drawing_key]=[]
 graph.strokes=map_drawings[drawing_key]
 graph.drawings_changed.connect(_save_progress)
 graph.compact=map_overview
 var floors=1
 for room in view.route: floors=maxi(floors,room.floor)
 graph.custom_minimum_size=Vector2(710,620 if map_overview else 170+floors*132)
 graph.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 graph.size_flags_vertical=Control.SIZE_EXPAND_FILL
 graph.room_selected.connect(_select_route_room)
 scroll.add_child(graph)
 graph.set_process_input(not DRAWERS.any(func(field):return get(field)))
 _restore_map_scroll.call_deferred(scroll,graph,map_scroll_value)
 # Map nodes are the existing departure controls, with the same candidate/version checks.
 for c in TargetQueries.select(view,"route",{"kind":"depart"}):
  candidate_buttons[c.key]=graph.buttons[c.payload.room]
 var right=VBoxContainer.new();right.name="RouteMessages";right.custom_minimum_size.x=220;row.add_child(right)
 for room in view.route:
  if room.icon=="boss":
   var boss_title=_label(room.name,20,Palette.color(&"accent.primary"))
   boss_title.name="TowerBossPreview";right.add_child(boss_title)
 var title_row=HBoxContainer.new();title_row.add_theme_constant_override("separation",8);right.add_child(title_row)
 var title=_label("移动消息",20,Palette.color(&"accent.primary"));title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;title_row.add_child(title)
 # Run identity chip: the only view/copy entry, hung on the existing title row (no extra row).
 var chip=_button(localization.keep(_seed_chip_text()),copy_seed,Palette.color(&"accent.focus"))
 chip.name="SeedChip";chip.custom_minimum_size.x=118;chip.add_theme_font_size_override("font_size",12)
 chip.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 chip.tooltip_text=seed_report_text()
 title_row.add_child(chip);seed_chip=chip
 if view.phase=="travel":
  right.add_child(_label("%s · %d / %d回合" % [view.journey.mode,view.journey.total-view.journey.remaining,view.journey.total],14,Palette.color(&"accent.focus")))
  right.add_child(_bar(view.journey.total-view.journey.remaining,view.journey.total,Palette.color(&"accent.focus")))
 elif TargetQueries.select(view,"route",{"kind":"depart"}).any(func(c):return c.valid): right.add_child(_label("%s · 每段%d回合" % [view.movement.mode,view.movement.turns],14,Palette.color(&"accent.focus")))
 elif view.phase=="cleared": right.add_child(_label("当前阶段完成",20,Palette.color(&"accent.focus")))
 var content=_scroll(right)
 var messages=content.get_parent() as ScrollContainer
 messages.name="TravelMessageScroll"
 for entry in view.travel_log:
  if entry.turn>=0: content.add_child(_label("移动 · 第%d回合" % entry.turn,13,Palette.color(&"accent.focus")))
  content.add_child(_label(entry.text,16,Palette.color(&"text.body")))
 var offset=-1 if travel_log_count!=view.travel_log.size() else travel_log_scroll
 travel_log_count=view.travel_log.size()
 _restore_travel_messages.call_deferred(messages,offset)
 if notice!="": right.add_child(_label(notice,14,Palette.color(&"text.muted")))
 if view.phase=="travel":
  var step=TargetQueries.find(view,"route",{"kind":"travel_step"})
  if not step.is_empty():
   var controls=HBoxContainer.new();right.add_child(controls)
   var advance=_button("前进一回合",func():command_router.emit(String(step.payload.get("kind","")),step),Palette.color(&"accent.focus"))
   advance.name="TravelStep";advance.disabled=not step.valid;controls.add_child(advance);candidate_buttons[step.key]=advance
   if not step.valid: right.add_child(_label(step.reason,14,Palette.color(&"state.danger")))
   var toggle=_button("暂停" if map_auto_travel else "自动前进",func():map_auto_travel=not map_auto_travel;render(view),Palette.color(&"accent.focus"))
   toggle.name="TravelToggle";controls.add_child(toggle)
  _queue_map_step()
 elif view.phase=="pack":
  for c in TargetQueries.facts(view,"flow"): _action_row(right,c)
 var navigation=GridContainer.new();navigation.columns=2;right.add_child(navigation)
 var overview=_button("详细路线" if map_overview else "地图总览",func():map_overview=not map_overview; map_scroll_value=-1; render(view),Palette.color(&"accent.focus"))
 overview.name="MapOverview";navigation.add_child(overview)
 var locate=_button("定位当前",func():map_overview=false;map_scroll_value=-1;route_focus=current;render(view),Palette.color(&"accent.focus"))
 locate.name="MapLocate";navigation.add_child(locate)
 # The single run review entry of this screen; it only opens the drawer (no candidate, no save).
 if RunReview.can_open(view.route):
  var review=_button(RunReview.title_text(self),func():_open_drawer("show_run_review"),Palette.color(&"accent.focus"))
  review.name="OpenRunReview";navigation.add_child(review)
 var drawing_tools=HBoxContainer.new();right.add_child(drawing_tools)
 var hint=_label("右键绘画",14,Palette.color(&"text.muted"));hint.size_flags_horizontal=Control.SIZE_EXPAND_FILL;drawing_tools.add_child(hint)
 var clear=_button("清除画线",func():graph.clear_strokes(),Palette.color(&"accent.focus"))
 clear.name="MapClearDrawing";drawing_tools.add_child(clear)

 for group in right.get_children():
  if group is HBoxContainer or group is GridContainer:
   for control in group.get_children():
    if control is Button and control!=chip:
     control.add_theme_font_size_override("font_size",14)
     control.size_flags_horizontal=Control.SIZE_EXPAND_FILL

func _select_route_room(id: String) -> void:
 route_focus=id
 var candidate=TargetQueries.find(view,"route",{"kind":"depart","room":id})
 if not candidate.is_empty() and candidate.valid:
  map_auto_travel=true
  command_router.emit(String(candidate.payload.get("kind","")),candidate)
 else:
  var room=view.route.filter(func(r):return r.id==id)
  notice=room[0].entry_reason if not room.is_empty() else ""
  render(view)

func _queue_map_step() -> void:
 if not map_auto_travel or map_step_pending or view.phase!="travel": return
 map_step_pending=true
 var observed_game=game
 var observed_version=view.version
 await get_tree().create_timer(0.45).timeout
 map_step_pending=false
 if not is_inside_tree(): return
 if observed_game!=game:
  _queue_map_step();return
 if not map_auto_travel or view.phase!="travel": return
 if view.version!=observed_version:
  _queue_map_step();return
 var step=TargetQueries.find(view,"route",{"kind":"travel_step"})
 if not step.is_empty() and step.valid and not view.pressure.overloaded: command_router.emit(String(step.payload.get("kind","")),step)
 else: map_auto_travel=false

# The four identity parts a player can quote. The identity is not a reproduction recipe:
# the current tower seed and the random counters move with play, so an exact replay needs
# the save that the same draft uploads (docs/spec/seed-identity.md).
func seed_report_text() -> String:
 return "紧缚尖塔 · 初始种子 %d · 第 %d 次塔路 · 当前塔路种子 %d（精确复现需同批上传的存档）" % [int(view.initial_seed),int(view.tower_generation)+1,int(view.seed)]

func copy_seed(plain: bool=false) -> String:
 var text=str(int(view.initial_seed)) if plain else seed_report_text()
 DisplayServer.clipboard_set(text)
 seed_copied_until=Time.get_ticks_msec()+SEED_COPIED_MS
 _refresh_seed_chip(true)
 return text

func _seed_chip_text() -> String:
 if seed_copied_until>Time.get_ticks_msec(): return _text("ui.map.seed_copied","已复制")
 return _text("ui.map.seed","初始种子 {initial} · 第 {iteration} 次塔路",{"initial":int(view.initial_seed),"iteration":int(view.tower_generation)+1})

# The panel button is the route chip's second view: same copy entry, same deadline, same caption.
func _run_review_copy_text() -> String:
 if seed_copied_until>Time.get_ticks_msec(): return _text("ui.map.seed_copied","已复制")
 return _text("ui.run_review.copy","复制本局标识")

func _quick_seed_copy_text() -> String:
 if seed_copied_until>Time.get_ticks_msec(): return _text("ui.map.seed_copied","已复制")
 return _text("ui.seed.copy","复制本局种子")

# Polled like speech: the deadline expires on its own frame, and a stale deadline can never
# rewrite a replaced run or a closed screen (no callback is kept at all, and a rebuilt control
# re-reads the deadline when it is created). copy_seed() forces the same writer so both views
# change together inside one window; a freed second view is skipped by the shared guard.
func _refresh_seed_chip(force: bool=false) -> void:
 if not force:
  if seed_copied_until<=0 or Time.get_ticks_msec()<seed_copied_until: return
  seed_copied_until=0
 if is_instance_valid(seed_chip): localization.write(seed_chip,&"text",localization.keep(_seed_chip_text()))
 if is_instance_valid(run_review_copy): localization.write(run_review_copy,&"text",localization.keep(_run_review_copy_text()))
 if is_instance_valid(quick_seed_copy): localization.write(quick_seed_copy,&"text",localization.keep(_quick_seed_copy_text()))

func _restore_travel_messages(scroll: ScrollContainer, offset: int) -> void:
 await get_tree().process_frame
 if not is_instance_valid(scroll): return
 scroll.scroll_vertical=int(scroll.get_v_scroll_bar().max_value) if offset<0 else offset
 scroll.get_v_scroll_bar().value_changed.connect(func(value):travel_log_scroll=int(value))

func _restore_map_scroll(scroll: ScrollContainer, graph: Control, offset: int) -> void:
 await get_tree().process_frame
 if not is_instance_valid(scroll) or not is_instance_valid(graph): return
 if offset>=0: scroll.scroll_vertical=offset
 else:
  var room=graph.rooms.filter(func(r):return r.id==route_focus if view.tower_start_pending else r.current)[0]
  scroll.scroll_vertical=int(graph.point_for(room).y-scroll.size.y*0.62)
 map_scroll_value=scroll.scroll_vertical
 scroll.get_v_scroll_bar().value_changed.connect(func(value):map_scroll_value=int(value))

var _log_key=[]

func _log_presentation_key() -> Array:
 var action=[]
 for note in view.action_log:
  action.append([String(note.actor),note.round,String(note.text)])
 var logs=[]
 for i in range(view.logs.size()-1,maxi(-1,view.logs.size()-45),-1):
  var e=view.logs[i]
  logs.append([String(e.kind),String(e.text)])
 return [action,logs]

func _log_live_count(root: Node, node_name: String) -> int:
 var n=0
 if not is_instance_valid(root): return 0
 for node in root.find_children(node_name,"",true,false):
  if is_instance_valid(node) and node.is_inside_tree(): n+=1
 return n

func _log_key_hit(key) -> bool:
 if _log_key!=key: return false
 if not is_instance_valid(layout): return false
 var live=[]
 for node in layout.find_children("InformationLayer","",true,false):
  if is_instance_valid(node) and node.is_inside_tree(): live.append(node)
 if live.size()!=1: return false
 var layer=live[0]
 for node_name in ["InformationDrawer","DismissDrawer","LogBackToMenu","LogDetails","LogDetailRows"]:
  if _log_live_count(layer,node_name)!=1: return false
 return true

func _ensure_log_layer() -> void:
 if not is_instance_valid(layout): return
 var live=[]
 for node in layout.find_children("InformationLayer","",true,false):
  if is_instance_valid(node) and node.is_inside_tree(): live.append(node)
 if not live.is_empty():
  if is_instance_valid(drawer_layer) and live.has(drawer_layer): return
  drawer_layer=live[0]
  return
 drawer_layer=Control.new();drawer_layer.name="InformationLayer"
 drawer_layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
 layout.add_child(drawer_layer)
 drawer_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _unload_log_shell() -> void:
 if not is_instance_valid(drawer_layer): return
 var doomed=[]
 for node in drawer_layer.get_children():
  var n=String(node.name)
  if n=="DismissDrawer" or n=="InformationDrawer": doomed.append(node)
 for node in doomed:
  if node is Control: _release_candidate_controls(node)
  drawer_layer.remove_child(node)
  node.queue_free()

func _refresh_log_section() -> void:
 var key=_log_presentation_key()
 if _log_key_hit(key):
  return
 _ensure_log_layer()
 _unload_log_shell()
 building_drawer=true
 _log_drawer()
 building_drawer=false

func _log_drawer() -> void:
 var v=_drawer_shell("行动日志",Rect2(650,150,870,560))
 var back=_button("返回菜单",func():_open_drawer("show_menu"),Palette.color(&"text.muted"));back.name="LogBackToMenu";v.add_child(back)
 var scroll=_scroll(v)
 if view.action_log.is_empty(): scroll.add_child(_label("行动记录为空。",14,Palette.color(&"text.muted")))
 for i in range(view.action_log.size()-1,-1,-1):
  var note=view.action_log[i]
  scroll.add_child(_label(note.actor+" · 第%d回合" % note.round,13,Palette.color(&"accent.focus")))
  scroll.add_child(_label(localization.keep(localization.log_display(note.text)),14,Palette.color(&"text.body")))
  scroll.add_child(HSeparator.new())
 var toggle=_button("详细记录",func():pass,Palette.color(&"text.muted"));toggle.name="LogDetails";toggle.toggle_mode=true;scroll.add_child(toggle)
 var details=VBoxContainer.new();details.name="LogDetailRows";details.visible=false;scroll.add_child(details)
 toggle.toggled.connect(func(visible: bool):details.visible=visible)
 for i in range(view.logs.size()-1,maxi(-1,view.logs.size()-45),-1):
  var e=view.logs[i]
  details.add_child(_label(("计算 · " if e.kind=="mechanical" else "")+localization.keep(localization.log_display(e.text)),14,Palette.color(&"text.muted")))
 _log_key=_log_presentation_key()

func _hide_term() -> void:
 if is_instance_valid(term_popup):
  term_popup.hide()
  term_popup.name="ClosingTermExplanation"
  term_popup.queue_free()
 term_popup=null
 term_anchor=null

# Widest rendered line of a label subtree, used to size the popup: autowrap labels give the
# containers no usable minimum width of their own, so the drawn text is the only measurement.
func _text_line_width(subtree: Node) -> float:
 var widest=0.0
 var pending: Array=[subtree]
 while not pending.is_empty():
  var node=pending.pop_back()
  for child in node.get_children(): pending.append(child)
  if not node is Label: continue
  var font=node.get_theme_font("font")
  var font_size=node.get_theme_font_size("font_size")
  for line in node.text.split("\n"):
   widest=maxf(widest,font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x)
 return widest

func _show_term(anchor: Control, entry: Dictionary) -> void:
 # Touch gate by detail kind (ui/touch_input.gd::allows_detail); mouse and keyboard pass.
 if is_instance_valid(touch_input) and not touch_input.allows_detail(anchor): return
 _hide_term()
 term_anchor=anchor
 term_popup=_panel(Rect2(0,0,0,0));term_popup.name="TermExplanation";term_popup.z_index=260
 var column=VBoxContainer.new();column.add_theme_constant_override("separation",10);term_popup.add_child(column)
 if entry.label!="": column.add_child(_label(entry.label,19,Palette.color(&"accent.focus")))
 if entry.detail!="": _term_body(column,entry.detail)
 # Optional key `terms` (raw face_keywords entries, never re-derived here): one box per term,
 # each box carries exactly the same name/definition label pair the single panel uses.
 # A missing or empty list keeps the plain panel verbatim for every other caller.
 for term in entry.get("terms",[]):
  var box=PanelContainer.new();box.name="TermBox"
  var frame=Palette.surface()
  box.add_theme_stylebox_override("panel",frame)
  var body=VBoxContainer.new();body.add_theme_constant_override("separation",2)
  box.add_child(body)
  body.add_child(_label(term.name,19,Palette.color(&"accent.focus")))
  _term_body(body,term.detail)
  column.add_child(box)
  # Each box spends its own stylebox left/right margin inside the column, so a box sized by the
  # label text alone hands the labels that much less width and wraps their last characters.
  var chrome=frame.get_margin(SIDE_LEFT)+frame.get_margin(SIDE_RIGHT)
  box.custom_minimum_size.x=clampf(ceilf(_text_line_width(box))+2,40,326)+chrome
 # Term boxes nest their labels one level deeper than the plain panel, so measure the subtree;
 # a term box already carries its own margin, while the plain panel keeps today's sizing verbatim.
 column.custom_minimum_size.x=clampf(ceilf(_text_line_width(column))+2,40,326)
 _ignore_mouse(term_popup)
 # Optional key `place` (ui/battle/restraint_picker.gd::_detail_place bound to its frame id), handed
 # unread to the deferred placement (now, past the input that opened the panel, and on every size
 # change), which reads it. Every other caller has none and keeps the plain placement.
 var place: Callable=entry.get("place",Callable())
 # Optional key `anchor_rect` (a canvas rect): the rect the panel goes beside, instead of the
 # anchor's own. A hand card hands in ui/card_face.gd::shown_rect, the union of where its face is and
 # where its hover motion lands, so this one placement keeps the panel off the face through the
 # rise. The anchor stays the owner (term_anchor) and every caller without the key keeps the plain
 # placement verbatim.
 var beside: Rect2=entry.get("anchor_rect",Rect2())
 var reposition=func():
  if is_instance_valid(anchor): _position_term.call_deferred(beside if beside.has_area() else anchor.get_global_rect(),place)
  else: _hide_term()
 term_popup.minimum_size_changed.connect(reposition)
 reposition.call()

# A body label of the detail panel. It can repeat card face copy (_card_tooltip), so it draws with
# the card face's font, which carries the private-use energy icon.
func _term_body(parent: Node, text: String) -> void:
 var label=_label(text,15,Palette.color(&"text.body"))
 parent.add_child(label)
 label.add_theme_font_override("font",CardFace.EnergyText.font_for(label.get_theme_font("font")))

# The one placement of the detail panel, clamped to `bounds`. A `place` is called here and the spot
# comes from the pure ui/battle/callout_layout.gd::detail_place (its rects are canvas rects of the
# picker's layout, which sits at the battle layout's origin, the space the anchor is moved into; why
# it is read here and how the spot is chosen: docs/spec/release-interface.md「脱缚选择界面」).
# Without one the panel goes `gap` right of the anchor rect handed in (past the drop panel when the
# anchor is in it; left when it overflows), as it always has.
func _position_term(anchor: Rect2, place: Callable=Callable()) -> void:
 if not is_instance_valid(term_popup): return
 anchor=layout.get_global_transform().affine_inverse()*anchor
 term_popup.size=term_popup.get_combined_minimum_size()
 var bounds=Rect2(20,74,1560,812);var gap=12.0
 var spot: Dictionary=place.call() if place.is_valid() else {}
 if not spot.is_empty():
  term_popup.position=CalloutLayout.detail_place(anchor,term_popup.size,spot,bounds,gap)
  return
 var x=anchor.end.x+gap
 if is_instance_valid(drop_panel) and is_instance_valid(term_anchor) and drop_panel.is_ancestor_of(term_anchor): x=drop_panel.position.x+drop_panel.size.x+10
 if x+term_popup.size.x>bounds.end.x: x=anchor.position.x-term_popup.size.x-gap
 term_popup.position=Vector2(clampf(x,bounds.position.x,maxf(bounds.position.x,bounds.end.x-term_popup.size.x)),clampf(anchor.position.y,bounds.position.y,maxf(bounds.position.y,bounds.end.y-term_popup.size.y)))

var _notice_key=[]

func _notice_presentation_key() -> Array:
 return [String(notice),bool(actor_targets.has("hero"))]

func _notice_key_hit(key) -> bool:
 if _notice_key!=key: return false
 if not is_instance_valid(layout) or not is_instance_valid(term_popup): return false
 if String(term_popup.name)!="TermExplanation": return false
 if not term_popup.is_inside_tree() or not layout.is_ancestor_of(term_popup): return false
 var live=0
 for node in layout.find_children("TermExplanation","",true,false):
  if is_instance_valid(node) and node.is_inside_tree() and String(node.name)=="TermExplanation": live+=1
 if live!=1: return false
 if not actor_targets.has("hero"): return false
 var hero=actor_targets.hero
 if not is_instance_valid(hero) or not is_instance_valid(term_anchor) or term_anchor!=hero: return false
 if term_popup.has_meta("drag_reason"): return false
 var text=""
 var pending: Array=[term_popup]
 while not pending.is_empty():
  var node=pending.pop_back()
  if node is Control and not node.is_visible_in_tree(): continue
  if node is Label: text+=String(node.text)
  for child in node.get_children(): pending.append(child)
 return text.contains(String(notice))

func _refresh_notice_section() -> void:
 var key=_notice_presentation_key()
 if _notice_key_hit(key):
  return
 _hide_term()
 _show_term(actor_targets.hero,{"label":"","detail":notice})
 if is_instance_valid(term_popup) and String(term_popup.name)=="TermExplanation":
  _notice_key=_notice_presentation_key()

var _speech_key=[]

func _speech_presentation_key() -> Array:
 var speech=view.get("speech",{})
 return [str(speech.get("id","")),str(speech.get("text","")),String(speech_id),int(speech_deadline)]

func _speech_key_hit(key) -> bool:
 if _speech_key!=key: return false
 if not is_instance_valid(layout): return false
 var groups=[]
 for node in layout.find_children("HeroSpeechGroup","",true,false):
  if is_instance_valid(node) and node.is_inside_tree(): groups.append(node)
 if groups.size()!=1: return false
 var speeches=0
 var texts=0
 for node in groups[0].find_children("HeroSpeech","",true,false):
  if is_instance_valid(node) and node.is_inside_tree(): speeches+=1
 for node in groups[0].find_children("HeroSpeechText","",true,false):
  if is_instance_valid(node) and node.is_inside_tree(): texts+=1
 return speeches==1 and texts==1

func _refresh_speech_section() -> void:
 var key=_speech_presentation_key()
 if _speech_key_hit(key):
  return
 _remove_local_panel("HeroSpeechGroup")
 _speech_bubble()

func _speech_bubble(point_to_hero: bool=true) -> void:
 if view.speech.is_empty(): return
 if _takeover_locked():
  _skip_hero_speech(view.speech);return
 if suppressed_hero_speech_id=="hero:"+str(view.speech.id): return
 if not _speech_visible("hero:"+str(view.speech.id)): return
 speech_group=Control.new();speech_group.name="HeroSpeechGroup";speech_group.mouse_filter=Control.MOUSE_FILTER_IGNORE
 speech_group.z_index=20;_place(speech_group,Rect2(0,0,0,0))
 var panel=_panel(Rect2(408,82,300,96));panel.name="HeroSpeech"
 panel.reparent(speech_group)
 var row=HBoxContainer.new();row.add_theme_constant_override("separation",12);panel.add_child(row)
 var portrait=TextureRect.new();portrait.name="HeroSpeechPortrait";portrait.custom_minimum_size=Vector2(50,50)
 var atlas=AtlasTexture.new();atlas.atlas=Arena.Art.HERO_POSES.stand;atlas.region=Arena.Art.HERO_FACE;atlas.filter_clip=true
 portrait.texture=atlas;portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;portrait.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
 row.add_child(portrait)
 var body=_label(view.speech.text,15,Palette.color(&"text.body"));body.name="HeroSpeechText"
 body.size_flags_horizontal=Control.SIZE_EXPAND_FILL;body.size_flags_vertical=Control.SIZE_EXPAND_FILL
 body.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;row.add_child(body)
 if point_to_hero:
  var center=HERO_STAGE_RECT.get_center().x
  var tail=Polygon2D.new();tail.polygon=PackedVector2Array([Vector2(center-8,177),Vector2(center+8,177),Vector2(center,192)]);tail.color=Palette.color(&"speech.bubble_tail");speech_group.add_child(tail)
 _ignore_mouse(speech_group)
 _speech_key=_speech_presentation_key()

func _guard_portrait(visual: String, minimum: Vector2) -> TextureRect:
 var portrait=TextureRect.new();portrait.name="PrisonGuardPortrait";portrait.custom_minimum_size=minimum
 portrait.texture=Arena.Art.GUARD_PORTRAITS.get(visual,Arena.Art.GUARD_PORTRAITS.guard_purple)
 portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 portrait.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR;portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return portrait

func _npc_speech_bubble() -> void:
 var entry=view.get("npc_speech",{})
 if entry.is_empty(): return
 var release_after_inspection=entry.get("cue","")=="prison.guard.release_pass" and view.get("tower_start_pending",false)
 if entry.get("phase","")!=view.phase and not release_after_inspection: return
 var speaker: Control
 if entry.has("encounter"):
  if show_route or not actor_targets.has("hero"): return
  var id=String(entry.get("speaker",""))
  if id.is_empty():
   # Older encounter lines only recorded the speaker's template.
   for enemy in view.enemies:
    if not enemy.gone and enemy.template==entry.get("visual",""):
     id=enemy.id;break
  if not actor_targets.has(id): return
  speaker=layout.enemies.get(id)
  if not is_instance_valid(speaker): return
 if not _speech_visible("npc:"+str(entry.id)): return
 speech_group=Control.new();speech_group.name="NpcSpeechGroup";speech_group.mouse_filter=Control.MOUSE_FILTER_IGNORE
 speech_group.z_index=20 if is_instance_valid(speaker) else 220
 _place(speech_group,Rect2(0,0,0,0),speaker)
 var body=_label(entry.text,15,Palette.color(&"text.body"));body.name="NpcSpeechText"
 if is_instance_valid(speaker):
  var font=body.get_theme_font("font")
  var width=minf(200,ceilf(font.get_string_size(body.text,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x))
  var frame=_style(Palette.color(&"speech.npc_bg"),Palette.color(&"speech.npc_border"))
  frame.set_content_margin_all(8);frame.shadow_size=2
  var bubble=_panel(Rect2(),speech_group);bubble.name="NpcSpeech"
  bubble.add_theme_stylebox_override("panel",frame)
  body.custom_minimum_size.x=width;bubble.add_child(body)
  bubble.reset_size()
  var art=speaker.get_child(0).get_rect()
  bubble.position=Vector2(minf(art.get_center().x+12,speaker.size.x-bubble.size.x-3),art.position.y+2)
  var tail=Polygon2D.new()
  tail.polygon=PackedVector2Array([Vector2(12,0),Vector2(25,0),Vector2(5,8)])
  tail.color=frame.bg_color
  bubble.add_child(tail);tail.position=Vector2(0,bubble.size.y-1)
  _ignore_mouse(speech_group)
  return
 var visual=entry.get("visual",game.Prison.PATROL_GUARD)
 var panel=_panel(Rect2(930,72,472,112),speech_group);panel.name="NpcSpeech"
 var row=HBoxContainer.new();row.add_theme_constant_override("separation",12);panel.add_child(row)
 var portrait=_guard_portrait(visual,Vector2(64,64))
 row.add_child(portrait)
 body.size_flags_horizontal=Control.SIZE_EXPAND_FILL;body.size_flags_vertical=Control.SIZE_EXPAND_FILL
 body.vertical_alignment=VERTICAL_ALIGNMENT_CENTER;row.add_child(body)
 _ignore_mouse(speech_group)

func _feedback_entry() -> void:
 var report_button=_button("问题与建议",feedback_report.open,Palette.color(&"accent.focus"));report_button.name="OpenFeedback"
 var rect=Rect2(_shop_origin()+ShopScreen.FEEDBACK.position,ShopScreen.FEEDBACK.size) if view.phase=="shop" else Rect2(1438,82,138,34)
 _place(report_button,rect);Palette.fit_button(report_button,rect.size.x,16,BUTTON_FONT_FLOOR)

# Where ui/main.gd::_service_screen put this render's shop page; its child rects are page-local.
# Its three users run after the page is built: render() calls _service_screen in its phase dispatch,
# then the shop branch places the flask capsule and the sidebar toggle, then _feedback_entry places
# the feedback entry; layout.begin_frame already dropped last render's page, so no stale page is found.
# A render that drew no shop page gets ZERO.
func _shop_origin() -> Vector2:
 var shop=layout.get_node_or_null("RoomServicePanel")
 return Vector2.ZERO if shop==null else shop.position

func _input(event: InputEvent) -> void:
 if _takeover_locked():
  get_viewport().set_input_as_handled();return
 var inspection=modal_region()
 if inspection!=null and inspection.has_method("dismiss") and event.is_action_pressed("ui_cancel"):
  inspection.dismiss();get_viewport().set_input_as_handled();return
 if is_instance_valid(keyboard_input) and keyboard_input.handle(event):
  get_viewport().set_input_as_handled();return
 if player_pick and event.is_action_pressed("ui_cancel"):
  get_viewport().set_input_as_handled()
  _clear_player_picker();selected_card="";render(view);return
 if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT: _dismiss_speech()
 if (show_tutorial or show_encyclopedia or show_deck or show_event_selection) and event.is_action_pressed("ui_cancel"):
  get_viewport().set_input_as_handled()
  _close_drawers();_refresh_drawers();return

func _deck_drawer() -> void:
 var powers_only=deck_zone=="powers"
 var cards={"deck":view.deck_cards,"draw":view.draw_cards,"discard":view.discard_cards,"powers":view.powers}[deck_zone]
 var title={"deck":"卡组一览","draw":"抽牌堆","discard":"弃牌堆","powers":"能力区"}[deck_zone]
 var v=_drawer_shell("能力区 · 本场战斗生效" if powers_only else "%s     /     %d张" % [title,cards.size()],Rect2(60,78,1480,780),Palette.color(&"accent.primary"))
 var browser=preload("res://ui/deck_browser.gd").new();v.add_child(browser);browser.setup(self,cards,powers_only,title+"为空。")

func _ignore_mouse(node: Node) -> void:
 if node is Control: node.mouse_filter=Control.MOUSE_FILTER_IGNORE
 for child in node.get_children(): _ignore_mouse(child)

func _shop_chatter(pool: Array) -> void:
 if pool.is_empty() or view.phase!="shop": return
 var choices=pool.filter(func(line):return line!=shop_last_chatter)
 if choices.is_empty(): choices=pool
 var line=str(choices[shop_chatter_rng.randi_range(0,choices.size()-1)])
 shop_last_chatter=line
 var bubble=find_child("ShopkeeperSpeech",true,false)
 var body=find_child("ShopkeeperSpeechText",true,false)
 if not is_instance_valid(bubble) or not is_instance_valid(body): return
 localization.write(body,&"text",line);bubble.show();speech_group=bubble
 speech_deadline=Time.get_ticks_msec()+5000

# 提交后开合的唯一判定（K5 ③／F-4）：归一化段的执行与需求计算共用本实现——相位变化或过载关抽屉、
# pack 开物品抽屉。入参＝提交结果与提交前 View：成功结果带 phase／overloaded 两个提交后标量（K7，
# 与 View.build 同源同值）；失败结果 state 未变、无节新开／关。只读：不写任何状态。
func _submit_opens(result: Dictionary, previous: Dictionary) -> Dictionary:
 if not bool(result.get("ok",false)): return {"close_drawers":false,"open_items":false}
 var phase=String(result.get("phase",""))
 return {"close_drawers":phase!=String(previous.get("phase","")) or bool(result.get("overloaded",false)),"open_items":phase=="pack"}

# 需求求值的单入口（K5 真源 3；plan §3 F 批；修复批 G2 分表）：产出提交后投影的声明需求（组名集合，经
# core/game.gd::fact_demand_groups 折算成闭包）。只读 UI 本地态与提交后标量，不含"哪些抽屉正开着"
# 这一维（design.md §K5 ④：需求按界面配置声明，覆盖任何可显示的节的读集）。
#  声明集合＝PRESENT_DEMAND 全节的并集（raw 并集不含 item；VIEW 承接组与 page 域组由闭包下限与
#  page 全组回落承载，不入声明）。在此之上，提交后新开／关的节由 _submit_opens（与归一化段
#  共用的同一实现）算出：pack 开物品抽屉 ⇒ item（raw 并集不含 item，该分支真实可达）；失败结果
#  不带两键 ⇒ PHASE_OPEN_DEMAND 按提交前相位作保守兜底（state 未变，多算不改变呈现）。
func _present_demand(result: Dictionary) -> Array:
 var groups=[]
 for section in PRESENT_SECTIONS:
  for group in PRESENT_DEMAND.get(section,[]):
   if group not in groups: groups.append(group)
 var opens=_submit_opens(result,view)
 if opens.open_items and "item" not in groups: groups.append("item")
 if not bool(result.get("ok",false)):
  var phase=String(view.get("phase",""))
  for group in PHASE_OPEN_DEMAND.get(phase,[]):
   if group not in groups: groups.append(group)
 return groups

# Submission compares existing section keys; no command-kind invalidation table.
func _submit_presentation_keys() -> Dictionary:
 if not is_instance_valid(layout) or view.is_empty(): return {}
 var header=layout.get_node_or_null("GameHeader")
 if not is_instance_valid(header): return {}
 return {
  "header":header._presentation_key(self), "relics":_relic_presentation_key(),
  "hand":_hand_presentation_key(), "actions":_action_presentation_key(),
  "posture":_posture_presentation_key(), "resources":_resource_presentation_key(),
  "show_log":_log_presentation_key(), "body_bar":layout.body._presentation_key(self) if is_instance_valid(layout.body) else [],
  "body_details":_body_details_presentation_key(), "pickers":_picker_presentation_key(),
  "speech":_speech_presentation_key(), "notice":_notice_presentation_key(),
  "drawers":_drawer_presentation_key(),
 }

func _submit_dirty(before: Dictionary, succeeded: bool, absent: Dictionary) -> Array:
 var after=_submit_presentation_keys()
 if before.is_empty() or after.is_empty(): return []
 var dirty=[]
 for section in PRESENT_SECTIONS:
  if section=="scene_instances":
   if succeeded: dirty.append(section)
   continue
  if not before.has(section) or before[section]==after[section]: continue
  # Omit optional overlays already unmounted before submit; structural fallbacks remain.
  # `speech` is deliberately absent from this list: a submit that introduces a speech is
  # exactly what its section mounts, while an emptied, locked or suppressed speech still
  # falls back to the full render through present's own predicate.
  if section in ["show_log","pickers","body_details","drawers"] and absent.get(section,false): continue
  if section=="notice" and notice=="": continue
  dirty.append(section)
 return dirty

func _submit(cmd: Dictionary, takeover: bool=false) -> void:
 # 提交执行段（docs/spec/candidate-removal.md「接口」提交入口的 UI 侧落点）：只由指令路由调用。
 if _takeover_locked() and not takeover: return
 var previous_keys=_submit_presentation_keys() if not show_home and not is_instance_valid(enemy_feedback) and String(view.get("phase",""))=="battle" else {}
 var previous_absent={}
 if not previous_keys.is_empty():
  for section in ["show_log","pickers","body_details","drawers"]:
   previous_absent[section]=_present_needs_full_render([section])
 surrender_version=-1
 if show_home or is_instance_valid(enemy_feedback): return
 if is_instance_valid(card_interaction): card_interaction.clear()
 # 显示数据（M-V）：判定行随提交结果返回（唯一判定出口直出）；不参与提交复核。
 var kind=String(cmd.get("kind",""))
 var previous=view
 var previous_cards=preload("res://ui/card_motion.gd").positions(self)
 var feedback_anchor=Vector2(560,250)
 if actor_targets.has("hero"):
  var bounds=actor_targets.hero.get_global_rect()
  feedback_anchor=Vector2(bounds.get_center().x,bounds.position.y)
 var result=game.dispatch(cmd,int(cmd.get("expected_version",-1)))
 var row=result.get("fact",{})
 var payload=row.get("payload",{}) if not row.is_empty() else {}
 # F 批接线（K5 现行设计；F-4）：局部重建可能的提交（前后均 battle 且节键可用）传声明需求
 # （_present_demand，精确开合经 _submit_opens 与归一化段共用同一实现；PHASE_OPEN_DEMAND 只在
 # result.ok==false 时退化兜底），其余路径取缺省全组。提交后相位＝成功结果的 phase（K7，与
 # View.build 同源同值）；失败提交 state 未变，相位即提交前相位。
 var local_rebuild: bool=String(previous.get("phase",""))=="battle" and not previous_keys.is_empty() and (String(result.get("phase",""))=="battle" if bool(result.get("ok",false)) else true)
 var updated=game.get_view(_present_demand(result) if local_rebuild else [])
 # Consume automated speech even when the last command has already ended takeover.
 if takeover: _skip_hero_speech(updated.speech)
 notice="" if result.ok else result.error
 if result.ok:
  preload("res://ui/shell/body_sidebar.gd").expand_applied(self,previous,updated)
  if payload.get("witch_action",false) and not payload.get("charge_action",false): _set_attack_form(String(payload.get("type","")),0)
  # docs/save-fixed-points.md「接口」：只有提交结果带非空 checkpoint 才写盘；
  # 不比较内容、不读快照，其余提交一律不写。
  if String(result.get("checkpoint",""))!="": _save_progress()
  if kind=="demo_continue": _reset_interface(updated)
  player_pick=false
  selected_card=""; selected_candidate=""; show_body=false
  _set_manual_pick_version(-1)
  # A committed action folds an open tree at once, whoever sent it (a key, a drawer, a leaf). Folding
  # rebuilds the two tree sections only, before the new View is compared with what the page shows.
  _set_action_menu(false)
  show_route=false
  # 归一化段（K5 ③）：开合决策经 _submit_opens——与 _present_demand 共用的同一实现。
  var opens=_submit_opens(result,previous)
  if opens.close_drawers: _close_drawers()
  if opens.open_items: show_items=true
  # The cards this commit owes a look at take the place of an open drawer.
  var noted=result.get("card_notices",[])
  if not noted.is_empty():
   _close_drawers();card_notices.append_array(noted)
 var dirty=[]
 if local_rebuild:
  view=updated
  dirty=_submit_dirty(previous_keys,result.ok,previous_absent)
 if not _present_needs_full_render(dirty,updated):
  present(dirty,updated)
 else:
  # Initial projection is key input only; every complete fallback receives a full-group view.
  if local_rebuild: updated=game.get_view()
  render(updated)
 if takeover and is_instance_valid(takeover_presenter): takeover_presenter.outcome(result,previous,updated,payload)
 if result.ok and kind=="demo_end":
  _return_home()
  return
 interaction_audio.consume(result,previous,updated)
 if result.ok:
  if not is_instance_valid(resource_feedback):
   resource_feedback=preload("res://ui/resource_feedback.gd").new();resource_feedback.host=self;add_child(resource_feedback)
  # 快感与精神集中由瞬时层呈现（粉滤镜／蓝边框），不再另出浮字：只有这两处在同一提交里各自展示一次。
  var instant_fields=["pressure","witch_focus"]
  if kind=="flask": instant_fields=["mana","flask_mana","pressure","witch_focus"]
  resource_feedback.enqueue(result.get("resource_feedback",[]),feedback_anchor,instant_fields)
  _impact_feedback(result.get("resource_feedback",[]),payload,updated)
  _animate_cards(result.get("card_feedback",[]),previous_cards)
  card_music.consume(result.get("music_feedback",[]),updated.phase,show_home)
  equipment_audio.consume(result.get("sound_feedback",[]))
  hero_voice.consume(result.get("sound_feedback",[]))
  CombatFeedback.play(self,previous,payload,result.get("sound_feedback",[]))
  if kind=="card": CombatFeedback.card_result(self,previous,payload,result)

func _demo_exit_screen() -> void:
 if is_instance_valid(card_motion): card_motion.clear()
 if is_instance_valid(resource_feedback):
  remove_child(resource_feedback);resource_feedback.queue_free();resource_feedback=null
 _clear_impact_feedback()
 # Tall enough for the exit actions, the finished-run menu button and the run review entry.
 var panel=_panel(Rect2(460,220,680,520));panel.name="DemoExitPanel"
 var column=VBoxContainer.new();column.add_theme_constant_override("separation",24);panel.add_child(column)
 var title=_label("感谢游玩这次demo",36,Palette.color(&"accent.primary"));title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;column.add_child(title)
 var subtitle=_label("第%s阶段完成" % ["一","二","三"][view.demo_cycle],22,Palette.color(&"accent.focus"));subtitle.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;column.add_child(subtitle)
 for c in TargetQueries.facts(view,"demo_exit"):
  _action_row(column,c)
 if RunReview.can_open(view.route):
  var review=_button(RunReview.title_text(self),func():_open_drawer("show_run_review"),Palette.color(&"accent.focus"))
  review.name="OpenRunReview";column.add_child(review)
 if view.demo_finished:
  column.add_child(_button("返回菜单",_return_home,Palette.color(&"accent.focus")))

func restart(seed_value: int, practice: bool=false, practice_kind: String="equipment") -> void:
 save_suspended=false
 game=game_factory.new(seed_value,practice,practice_kind,true,display_settings.chastity_locks_enabled and not display_settings.fixed_hero_portrait,display_settings.chastity_lock_chance,display_settings.cursed_plate_start,display_settings.cursed_plate_masochist_mode,selected_character,elite_magical_girl_start)
 var initial=game.get_view()
 _reset_interface(initial)
 _save_progress(true)
 render(initial)
 CombatFeedback.play_entry(self)
 _animate_cards(initial.hand.map(func(card):return {"kind":"draw","uid":card.uid,"type":card.type}),{})

func _animate_cards(events: Array, before: Dictionary) -> void:
 if events.is_empty(): return
 interaction_audio.transfers(events)
 if not is_instance_valid(card_motion):
  card_motion=preload("res://ui/card_motion.gd").new();card_motion.host=self;add_child(card_motion)
 card_motion.enqueue(events,before)

func _impact_feedback(events: Array, payload: Dictionary, snapshot: Dictionary) -> void:
 if not ImpactFeedback.will_play(events,payload): return
 if not is_instance_valid(impact_feedback):
  impact_feedback=ImpactFeedback.new();impact_feedback.host=self;add_child(impact_feedback)
 impact_feedback.play(events,payload,snapshot)

func _clear_impact_feedback() -> void:
 if not is_instance_valid(impact_feedback): return
 remove_child(impact_feedback)
 impact_feedback.queue_free()
 impact_feedback=null

func _reset_interface(initial: Dictionary) -> void:
 if is_instance_valid(interaction_audio): interaction_audio.stop_all()
 if is_instance_valid(equipment_audio): equipment_audio.stop()
 if is_instance_valid(hero_voice): hero_voice.stop()
 if is_instance_valid(card_interaction): card_interaction.clear()
 if is_instance_valid(card_music): card_music.stop_music()
 if is_instance_valid(keyboard_input): keyboard_input.clear()
 surrender_version=-1
 speech_id="";suppressed_hero_speech_id="";speech_deadline=0
 shop_payment="self"
 shop_sidebar_open=false
 shop_performance_seen=""
 shop_last_chatter=""
 show_reward_cards=false;show_reward_relics=false;reward_card_row=""
 show_enchantments=false;selected_enchantment=""
 attack_forms.clear()
 if is_instance_valid(card_motion):
  card_motion.clear();remove_child(card_motion);card_motion.queue_free();card_motion=null
 if is_instance_valid(resource_feedback):
  remove_child(resource_feedback);resource_feedback.queue_free();resource_feedback=null
 _clear_impact_feedback()
 event_read_page=""
 capture_intro_acknowledged=false
 show_home=false;session_started=true
 if is_instance_valid(enemy_feedback): enemy_feedback.finish()
 if is_instance_valid(battle_feed): battle_feed.clear()
 map_auto_travel=false;travel_log_scroll=-1;travel_log_count=0
 _clear_drop_targets()
 _close_drawers()
 card_notices=[]
 seed_text=str(initial.initial_seed)
 status_filter="all"
 selected_card=""; selected_candidate=""; selected_slot=initial.practice_focus if initial.practice else "wrist"; selected_enemy=""
 action_menu_open=false;_set_action_tree_category("","");_set_manual_pick_version(-1)
 notice=""; show_body=false;expanded_body_regions.clear(); show_route=false;prison_detail=""
 card_faces.clear()
 card_draw_serials.clear()
 selected_item=""
 route_focus=""; map_current_room=""; map_scroll_value=-1; map_overview=false
 map_drawings.clear()
 player_pick=false
 player_pick_data={}

func _unhandled_key_input(event: InputEvent) -> void:
 if _takeover_locked():
  get_viewport().set_input_as_handled();return
 if event.is_action_pressed("ui_cancel"):
  if DRAWERS.any(func(field):return bool(get(field))):
   _close_drawers();_refresh_drawers();return
  if show_enchantments:
   if selected_enchantment!="": selected_enchantment=""
   else: show_enchantments=false
   render(view);get_viewport().set_input_as_handled();return
  if show_reward_cards or show_reward_relics:
   show_reward_cards=false;show_reward_relics=false;render(view);get_viewport().set_input_as_handled();return
  _close_drawers()
  player_pick=false
  selected_card=""; selected_candidate=""; show_body=false; show_route=false;prison_detail=""
  render(view)

func _clear_drop_targets() -> void:
 if is_instance_valid(drop_panel):
  if is_instance_valid(term_anchor) and drop_panel.is_ancestor_of(term_anchor): _hide_term()
  drop_panel.hide()
  drop_panel.queue_free()
 drop_targets.clear()
 drop_panel=null
 drag_hover_key=""

func modal_region() -> Control:
 if not is_instance_valid(layout): return null
 for id in ["CardArtInspection","ShopPaymentPerformance"]:
  var panel=layout.get_node_or_null(id)
  if panel!=null and panel.is_visible_in_tree() and not panel.is_queued_for_deletion(): return panel
 return null

func _notification(what: int) -> void:
 # The check node is created in the field initializer, before the tree; a host freed without ever
 # entering the tree would orphan it, so the creator releases it (docs/spec/update-check.md).
 if what==NOTIFICATION_PREDELETE and is_instance_valid(update_check) and update_check.get_parent()==null: update_check.free()
 if what==NOTIFICATION_WM_GO_BACK_REQUEST and _takeover_locked(): return
 if what==NOTIFICATION_DRAG_BEGIN: _begin_target_drag.call_deferred()
 if what==NOTIFICATION_WM_GO_BACK_REQUEST:
  touch_input.cancel();_hide_term()
  if touch_input.dismiss_popup(): return
  if is_instance_valid(enemy_feedback) and not enemy_feedback.changes.is_empty():
   enemy_feedback.finish();return
  var modal=modal_region()
  if modal!=null:
   if modal.has_method("dismiss"): modal.dismiss();return
   modal.find_child("ShopPaymentContinue",true,false).pressed.emit();return
  if _dismiss_top_layer(): return
  if show_enchantments:
   if selected_enchantment!="": selected_enchantment=""
   else: show_enchantments=false
   render(view);return
  if show_reward_cards or show_reward_relics:
   show_reward_cards=false;show_reward_relics=false;render(view);return
  _open_drawer("show_menu")
 if what==NOTIFICATION_DRAG_END:
  if is_instance_valid(card_interaction) and not card_interaction.drag.is_empty() and not get_viewport().gui_is_drag_successful(): interaction_audio.request("cancel")
  DragTargets.clear(self)
  if is_instance_valid(term_popup) and term_popup.has_meta("drag_reason"): _hide_term()
  _clear_drop_targets()
  _refresh_body_details()

func _begin_target_drag() -> void:
 if not get_viewport().gui_is_dragging(): return
 var data=get_viewport().gui_get_drag_data()
 if data is Dictionary: DragTargets.begin(self,data)

func _show_drop_targets(slot: String, data: Dictionary, click_to_use: bool=false) -> void:
 if not body_buttons.has(slot): return
 var body=_body_at(slot)
 var choices=_part_rows(slot,data)
 if choices.is_empty():
  _clear_drop_targets()
  _remove_local_panel("EquipmentDetails")
  var reason=("请选择适用于%s的卡牌。" if data.has("card_uid") else "请选择适用于%s的动作。") % body.name
  if data.get("version",-1)!=view.version: reason="行动已失效，请重新选择。"
  _drag_rejection(body_buttons[slot],reason)
  return
 _drag_rejection(body_buttons[slot],"")
 var key=slot+str(data)
 if key==drag_hover_key: return
 _clear_drop_targets()
 _remove_local_panel("EquipmentDetails")
 drag_hover_key=key
 # A picked part shows its rows as click-to-use cells in the body overlay's detail column.
 var detail_area=BodyOverlay.detail_rect(battle_regions,_body_overlay_area())
 drop_panel=_panel(detail_area)
 drop_panel.name="EquipmentDropTargets"
 drop_panel.set_meta("body_id",_body_at(slot).id)
 drop_panel.add_theme_stylebox_override("panel",_style(Palette.color(&"drop.panel_bg"),Palette.color(&"line.border"),5))
 drop_panel.z_index=220
 var v=VBoxContainer.new();v.add_theme_constant_override("separation",6);drop_panel.add_child(v)
 v.add_child(_label(body.name,18,Palette.color(&"accent.primary")))
 var bind=_guard_bind_card_candidate(data) if data.has("card_uid") and not view.guard_bind.is_empty() else {}
 if not bind.is_empty():
  _guard_bind_row(v,bind)
 var scroller=_scroll(v)
 var targets=GridContainer.new();targets.add_theme_constant_override("h_separation",6);targets.add_theme_constant_override("v_separation",6);scroller.add_child(targets)
 var count=0
 choices.sort_custom(func(a,b):return body.targets.get(a.payload.target,{"sort_order":999}).sort_order<body.targets.get(b.payload.target,{"sort_order":999}).sort_order)
 # Columns follow the detail column's inner width (cells stay at least 100 wide) so a long target
 # list wraps instead of widening the panel past its column; five at most, as in the browse width.
 var inner=detail_area.size.x-drop_panel.get_theme_stylebox("panel").get_minimum_size().x-scroller.get_parent().get_v_scroll_bar().get_combined_minimum_size().x
 targets.columns=clampi(int((inner+6)/106),1,5)
 for c in choices:
  var reason=c.reason
  if data.has("card_uid") and c.payload.free!=data.free:
   if choices.any(func(other):return other.payload.free==data.free): continue
   var face_name=card_face_name(c.payload.type,c.payload.get("uid",""),c.payload.free)
   if face_name!="": reason="请右键切换到"+face_name+"。"
  if data.version!=view.version: reason="状态已变化，请重新拖牌。"
  var effect=reason
  if reason=="":
   if c.payload.has("preview"):
    var damage_type=preload("res://data/card_rules.gd").damage_type(c.payload.type,c.payload.free) if c.payload.kind=="card" else c.payload.get("damage_type",c.payload.get("mode",""))
    effect="%s点%s伤害" % [game.number(c.payload.preview.damage),{"strain":"挣扎","slip":"滑脱","cut":"切割"}.get(damage_type,"")]
   elif c.payload.has("after"): effect="耐久降至%s" % game.number(c.payload.after)
   elif c.payload.get("free",false): effect=detail_of(c)
   elif c.payload.get("mode","")=="unlock": effect="开锁"
   else: effect=detail_of(c)
   if not c.payload.get("tool_bonus",{}).is_empty(): effect+="\n另加%s点切割伤害" % game.number(c.payload.tool_bonus.damage)
   if c.payload.get("preview",{}).get("release",false): effect+="\n整件脱下"
  var tone=Palette.color(&"state.danger") if reason!="" or c.risk!="" else Palette.color(&"accent.focus")
  var target=_button("",func():
   if click_to_use and reason=="": command_router.emit(String(c.payload.get("kind","")),c,int(data.version)),tone,true)
  target.name="EquipmentDropCard_"+c.payload.target
  target.disabled=click_to_use and reason!=""
  target.custom_minimum_size=Vector2(100,88);target.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  var card=PanelContainer.new();card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  card.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
  card.add_child(target)
  var face=preload("res://ui/equipment_target_face.gd").new();face.accent=tone
  var title=body.name
  var detail=""
  if body.targets.has(c.payload.target):
   var equipment=body.targets[c.payload.target]
   face.equipment=equipment
   title=equipment.name
  card.add_child(face)
  card.modulate=Color.WHITE if reason=="" else Palette.color(&"drop.rejected_tint")
  target.set_meta("target_selectable",reason=="")
  detail+=effect
  if c.risk!="": detail+="\n"+c.risk
  target.set_meta("preview_detail",detail)
  var explain=func():
   if term_anchor!=target: _show_term(target,{"label":title,"detail":detail})
  target.mouse_entered.connect(explain)
  target.mouse_exited.connect(func():
   if term_anchor==target: _hide_term())
  # Blocked entries stay visible and hoverable so their reason remains readable.
  targets.add_child(card)
  drop_targets[TargetQueries.fact_key(c)]=target
  count+=1

func _actor_drop_area(rect: Rect2, parent: Control=null, interactive: bool=false) -> Button:
 var button=_button("",func(): pass,Palette.color(&"accent.focus"),true)
 for style in ["normal","pressed","focus"]: button.add_theme_stylebox_override(style,StyleBoxEmpty.new())
 button.add_theme_stylebox_override("hover",_style(Palette.color(&"drop.actor_hover_bg"),Palette.color(&"drop.actor_hover_border"),12) if interactive else StyleBoxEmpty.new())
 button.set_meta("idle_interactive",interactive)
 return _place(button,rect,parent)

func _attack_drop_candidate(data: Dictionary, enemy_id: String) -> Dictionary:
 if data.get("version",-1)!=view.version: return {}
 if data.has("card_uid"):
  return TargetQueries.find(view,"card",{"uid":data.card_uid,"free":data.get("free",false),"target":enemy_id,"mode":"enemy"})
 return TargetQueries.find(view,"attack",{"type":data.get("action_type",""),"form":data.get("form",0),"enemy":enemy_id})

# An enemy takes the drag's row on it. A drag with no row on this enemy but a battlefield
# receiver (a body, self-target or item card, the hook button) is released there instead
# (DragTargets.release_on_stage): over an enemy it lands as on blank battlefield, with no rejection.
func _configure_enemy_drop(button: Button, enemy_id: String) -> void:
 button.accepted_kind="any"
 button.hover_card=func(data):
  var c=_attack_drop_candidate(data,enemy_id)
  if c.is_empty() and DragTargets.stage_receiver(self,data)!=null: _drag_rejection(button,"");return
  _drag_rejection(button,"目标已离场或行动已失效。" if c.is_empty() else ("" if c.valid else c.reason))
 button.accept_card=func(data):
  var c=_attack_drop_candidate(data,enemy_id)
  if c.is_empty(): return DragTargets.stage_receiver(self,data)!=null
  return c.valid
 button.receive_card=func(data):
  var c=_attack_drop_candidate(data,enemy_id)
  if c.is_empty(): DragTargets.release_on_stage(self,data)
  elif c.valid: command_router.emit_deferred(String(c.payload.get("kind","")),c,int(data.version))

func _guard_bind_card_candidate(data: Dictionary) -> Dictionary:
 if data.get("version",-1)!=view.version or _card_is_free(data.get("card_uid",""),data.get("free",false)): return {}
 return TargetQueries.find(view,"card",{"uid":data.get("card_uid",""),"target":"guard_bind","free":data.get("free",false)})

func _drag_rejection(anchor: Control, reason: String) -> void:
 if reason=="":
  if is_instance_valid(term_popup) and term_popup.has_meta("drag_reason"): _hide_term()
  return
 if is_instance_valid(term_popup) and term_anchor==anchor and term_popup.get_meta("drag_reason","")==reason: return
 _show_term(anchor,{"label":"","detail":reason})
 if not is_instance_valid(term_popup): return
 term_popup.set_meta("drag_reason",reason)
 if not anchor.has_meta("drag_rejection_bound"):
  anchor.set_meta("drag_rejection_bound",true)
  anchor.mouse_exited.connect(func():
   if term_anchor==anchor and is_instance_valid(term_popup) and term_popup.has_meta("drag_reason"): _hide_term())

func _guard_bind_drop_target(rect: Rect2, node_name: String) -> Button:
 var target=_actor_drop_area(rect,null,true)
 target.custom_minimum_size=Vector2.ZERO;target.size=rect.size
 target.name=node_name;target.accepted_kind="card"
 target.tooltip_text=view.guard_bind.detail
 target.hover_card=func(data):
  var c=_guard_bind_card_candidate(data)
  _drag_rejection(target,"请选择可削减捕缚的卡牌。" if c.is_empty() else ("" if c.valid else c.reason))
 target.accept_card=func(data):return _guard_bind_card_candidate(data).get("valid",false)
 target.receive_card=func(data):
  var c=_guard_bind_card_candidate(data)
  if not c.is_empty() and c.valid: command_router.emit_deferred(String(c.payload.get("kind","")),c,int(data.version))
 target.pressed.connect(_activate_guard_bind_target)
 return target

func _activate_guard_bind_target() -> void:
 if selected_card=="": return
 var c=TargetQueries.find(view,"card",{"uid":selected_card,"target":"guard_bind","free":card_faces.get(selected_card,false)})
 if not c.is_empty() and c.valid: command_router.emit(String(c.payload.get("kind","")),c,int(view.version))
 elif not c.is_empty():
  notice=c.reason
  render(view)

# 姿态拖放的显示事实解析（姿态域，R3；批 R4 去掉行身份回落）：按钮按显示键（形状）携带。
func _self_action(data: Dictionary) -> Dictionary:
 var key=String(data.get("self_action_key",""))
 for f in TargetQueries.facts(view,"posture"):
  if display_key(f.payload)==key: return f
 return {}

# A drag the hero receiver resolves itself, by data shape only (a posture, or a fireball whose
# self-release enters the restraint picker: neither has a battlefield receiver); any other
# drag over the portrait, a card included, goes to the drag's battlefield receiver
# (DragTargets.stage_receiver / release_on_stage), the one a blank-stage release uses.
func _hero_owns_drag(data: Dictionary) -> bool:
 return data.has("self_action_key") or String(data.get("action_type",""))=="fireball"

func _can_drop_on_player(data: Dictionary) -> bool:
 if data.get("version",-1)!=view.version: return false
 if not _hero_owns_drag(data): return DragTargets.stage_receiver(self,data)!=null
 # A fireball lands when at least one of its self-release rows is usable.
 if data.has("action_type"): return _restraint_offers(data).any(func(c):return bool(c.valid))
 var c=_self_action(data)
 return not c.is_empty() and String(c.payload.get("kind",""))=="posture" and c.valid

# Posture hover over the hero: its rejection, or none when usable. A fireball shows none: each
# piece's reason shows on its frame in the picker.
func _player_drag_preview(data: Dictionary) -> void:
 if active_drag.is_empty(): _clear_drop_targets()
 if data.get("version",-1)!=view.version:
  _drag_rejection(actor_targets.hero,"行动已失效，请重新选择。")
  return
 if data.has("action_type"):
  _drag_rejection(actor_targets.hero,"");return
 var c=_self_action(data)
 _drag_rejection(actor_targets.hero,"行动已失效，请重新选择。" if c.is_empty() else ("" if c.valid else c.reason))

# Hero stage target of a posture (self_action_key): submits its row. A fireball enters the
# restraint picker (no command).
func _receive_player_drop(data: Dictionary) -> void:
 if not _can_drop_on_player(data): return
 if data.has("action_type"):
  _open_restraint_pick(data);return
 var row=_self_action(data)
 if not row.is_empty(): command_router.emit(String(row.payload.get("kind","")),row,int(data.version))

# The pick layer's only opener (a non-card source: the hook button's click and its page-body drop):
# the source intent becomes player_pick_data and the overlay renders in pick mode. Sends no command.
func _open_player_pick(data: Dictionary) -> void:
 player_pick_data=data.duplicate(true)
 selected_card="";selected_candidate=""
 player_pick=true
 show_log=false; show_deck=false
 render(view)

func _card_is_free(uid: String, second: bool) -> bool:
 for card in view.hand:
  if card.uid==uid: return card.free_faces["free" if second else "bound"]
 return false

# Free-face landing of a card dropped on the hero (drop domain): the card's free-face rows, last rejection kept as the fallback.
func _free_player_candidate(data: Dictionary) -> Dictionary:
 if not _card_is_free(data.get("card_uid",""),data.get("free",false)) or data.get("version",-1)!=view.version: return {}
 var fields={"uid":data.get("card_uid",""),"free":true}
 return TargetQueries.first_usable(TargetQueries.select(view,"card",fields),"last")

# M-I 内部：分类子路由的装配接口（本地选中态与显示行查询；不判定资格、不提交）。
# 版本取值、改道、装箱都经这些接口，保证提交面与显示面共用同一份判定结论与同一条投影。
func selecting_hand() -> bool:
 return _selecting_hand()

func card_is_free(uid: String, second: bool) -> bool:
 return _card_is_free(uid,second)

func hand_selection_source(uid: String) -> Dictionary:
 var choice=_hand_choice(uid)
 return choice.payload if not choice.is_empty() else {}

# 单面卡面的原文提示（点击链）：命中即给出提示并重绘，没有可提交的形状。
# A single-face card with rows on a body part (a body-group item) is a body-target card: the
# click goes on to the body menu (_activate_card) instead of this notice.
func single_face_notice(uid: String) -> bool:
 var card=view.hand.filter(func(c):return c.uid==uid)
 if card.is_empty() or not card[0].get("single_face",false): return false
 if not _card_parts(uid,false).is_empty(): return false
 notice=String(card[0].bound)
 render(view)
 return true

# 自由面意图 → 该牌自由面的显示行；没有可用部位时给出原文提示。
func free_card_source(source: Dictionary, expected_version: int) -> Dictionary:
 var data={"card_uid":String(source.get("uid","")),"free":bool(source.get("free",false)),"version":expected_version}
 var c=_free_player_candidate(data)
 if not c.is_empty() and bool(c.valid): return c.payload
 notice="需要对应部位自由。" if c.is_empty() else String(c.reason)
 render(view)
 return {}

# 手牌选择器（原提交前改道链的本地选中态部分，R2 起由分类子路由调用）：只切换界面状态，不提交。
func open_hand_selection(payload: Dictionary, expected_version: int) -> void:
 _set_action_menu(false)
 player_pick_data={"card_uid":String(payload.get("uid","")),"free":bool(payload.get("free",false)),"version":expected_version,"hand_selection":true,"target":String(payload.get("target","")),"slot":String(payload.get("slot",""))}
 if is_instance_valid(keyboard_input): keyboard_input.clear()
 selected_card=String(payload.get("uid",""));selected_candidate="";show_body=false;player_pick=true
 render(view)

func _activate_card(uid: String) -> void:
 if _selecting_hand():
  command_router.emit("card",{"kind":"card","uid":player_pick_data.card_uid,"free":player_pick_data.free,"hand_uid":uid},int(player_pick_data.version))
  return
 player_pick=false
 if not TargetQueries.find(view,"card",{"uid":uid,"free":card_faces.get(uid,false),"mode":"enemy"}).is_empty():
  selected_card=uid;selected_candidate="";show_body=false
  render(view)
  return
 # 卡牌意图的解析与改道在分类子路由（ui/command_routes.gd）；未解析时按默认显示转换处理。
 if command_router.emit("card",{"kind":"card","uid":uid,"free":card_faces.get(uid,false),"click":true},int(view.version)).handled: return
 # A card aiming at restraints enters the restraint picker (click, drag release, keyboard).
 if _open_restraint_pick({"card_uid":uid,"free":bool(card_faces.get(uid,false)),"version":int(view.version)}): return
 # The only entry of the body menu (body overlay card mode; mouse click, keyboard number key and
 # the touch second tap all come here). Entering sends no command; a part click picks
 # (_pick_player_part). A card with one usable part opens with that part focused.
 selected_card=uid; selected_candidate=""; show_body=true; show_route=false; show_log=false; show_deck=false
 var usable=_card_parts(uid,true)
 if usable.size()==1: selected_slot=usable[0]
 render(view)

func _player_picker() -> void:
 if player_pick_data.get("hand_selection",false):
  _hand_target_picker();return
 # Part buttons (PlayerPart_*) are the overlay's pick grid; this bar only carries the cancel.
 var area=BodyOverlay.pick_rect(battle_regions,_body_overlay_area())
 var row=BodyOverlay.row_height(battle_regions)
 var panel=_panel(Rect2(area.end.x-160,area.position.y-row-BodyOverlay.GAP,160,row))
 player_picker_panel=panel;panel.name="PlayerPickBar"
 panel.z_index=215
 var cancel=_button("取消",func(): player_pick=false; selected_card=""; render(view));cancel.name="PlayerPickCancel"
 cancel.custom_minimum_size.y=row-8;panel.add_child(cancel)

func _selecting_hand() -> bool:
 return player_pick and player_pick_data.get("hand_selection",false)

# 手牌选择态的显示读取（手牌域，R3）：从手牌显示事实里按形状取该组合，不再取候选行。
func _hand_choice(uid: String) -> Dictionary:
 for f in TargetQueries.facts(view,"card"):
  var p=f.payload
  if String(p.get("kind",""))!="card": continue
  if String(p.get("uid",""))!=String(player_pick_data.get("card_uid","")): continue
  if bool(p.get("free",false))!=bool(player_pick_data.get("free",false)): continue
  if String(p.get("hand_uid",""))!=uid: continue
  if String(p.get("target",""))!=String(player_pick_data.get("target","")): continue
  if String(p.get("slot",""))!=String(player_pick_data.get("slot","")): continue
  return f
 return {}

var _picker_key=[]

func _picker_presentation_key() -> Array:
 return [bool(player_pick),bool(player_pick_data.get("hand_selection",false)),String(player_pick_data.get("card_uid","")),bool(player_pick_data.get("free",false)),String(player_pick_data.get("target","")),String(player_pick_data.get("slot",""))]

func _picker_key_hit(key) -> bool:
 if _picker_key!=key: return false
 if not is_instance_valid(layout): return false
 var live=[]
 for node in layout.find_children("HandSelectionBar","",true,false):
  if is_instance_valid(node) and node.is_inside_tree(): live.append(node)
 if live.size()!=1: return false
 var n=0
 for node in live[0].find_children("HandTargetCancel","",true,false):
  if is_instance_valid(node) and node.is_inside_tree(): n+=1
 return n==1

func _refresh_picker_section() -> void:
 var key=_picker_presentation_key()
 if _picker_key_hit(key):
  return
 _remove_local_panel("HandSelectionBar")
 _hand_target_picker()

func _hand_target_picker() -> void:
 var panel=_panel(Rect2(560,564,770,48));panel.name="HandSelectionBar"
 var row=HBoxContainer.new();panel.add_child(row)
 var label=_label("选择一张手牌消耗",19,Palette.color(&"accent.focus"));label.size_flags_horizontal=Control.SIZE_EXPAND_FILL;row.add_child(label)
 var cancel=_button("取消",func():_clear_player_picker();selected_card="";render(view),Palette.color(&"text.muted"))
 cancel.name="HandTargetCancel";cancel.custom_minimum_size=Vector2(90,30);row.add_child(cancel)
 _picker_key=_picker_presentation_key()

func _clear_player_picker() -> void:
 player_pick=false
 if is_instance_valid(player_picker_panel): player_picker_panel.queue_free()

# 「使用挂钩」 is the hook's one source: a click (or a drag released on the page body) opens the
# pick layer with the hook's drop-family intent (its first row, no submit identity). Without a
# usable hook row the button is disabled and the first row's reason shows below it.
func _rest_controls() -> void:
 var panel=_panel(Rect2(803,166,735,325))
 var v=VBoxContainer.new(); panel.add_child(v)
 v.add_child(_label("墙边挂钩 · 剩余%d / 3次" % view.hook_uses,22,Palette.color(&"accent.focus")))
 var rows=TargetQueries.facts(view,"hook")
 var intent=DragTargets.intent(rows[0],view.version) if not rows.is_empty() else {}
 var usable=rows.any(func(c):return c.valid)
 var button=_button("使用挂钩",func():_open_player_pick(intent),Palette.color(&"accent.focus"),usable)
 button.name="OpenRestHook";button.disabled=not usable
 if usable: DragTargets.source(self,button,rows[0])
 v.add_child(button)
 if not usable and not rows.is_empty(): v.add_child(_label(String(rows[0].reason),14,Palette.color(&"state.danger")))
 v.add_child(_label("免费 · 紧度－1档",14,Palette.color(&"text.muted")))
 v.add_child(_label("剩余%d回合休息" % view.rest_left,22,Palette.color(&"accent.primary")))
 _place(_label("仅限拘束面 · 魔力由道具与卡牌补充"+(" · 练习工具已预置" if view.practice else ""),17,Palette.color(&"accent.focus")),Rect2(805,497,730,36))

func _pressure_drawer() -> void:
 var entries=view.statuses.filter(func(e):return status_filter=="all" or e.category==status_filter)
 var height=clampf(326+ceili(entries.size()/6.0)*72,398,560)
 var v=_drawer_shell("角色状态",Rect2(416,150,1132,height))
 var filters=HBoxContainer.new();filters.add_theme_constant_override("separation",8);v.add_child(filters)
 for spec in [["all","全部"],["body","身体"],["benefit","增益"],["limit","行动限制"],["pressure","快感"],["enemy","敌人"],["environment","环境与房间"]]:
  var tab=_button(spec[1],func():status_filter=spec[0];_refresh_drawers(),Palette.color(&"accent.focus") if status_filter==spec[0] else Palette.color(&"text.muted"))
  tab.toggle_mode=true;tab.button_pressed=status_filter==spec[0]
  tab.name="StatusFilter_"+spec[0];tab.add_theme_font_size_override("font_size",14);filters.add_child(tab)
 var content=_scroll(v)
 var grid=GridContainer.new();grid.name="StatusGrid";grid.columns=6;grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 grid.add_theme_constant_override("h_separation",8);grid.add_theme_constant_override("v_separation",8);content.add_child(grid)
 if not entries.any(func(e):return e.id==selected_status) and not entries.is_empty(): selected_status=entries[0].id
 for e in entries:
  grid.add_child(_status_control(e,false))
 if entries.is_empty(): content.add_child(_label("当前状态：0项。",16,Palette.color(&"text.muted")))
 else:
  var selected=entries.filter(func(e):return e.id==selected_status)[0]
  var detail_panel=PanelContainer.new();detail_panel.name="StatusDetail"
  var style=_style(Palette.color(&"pressure.row_bg"),Palette.color(&"accent.focus").darkened(0.7));style.shadow_size=0
  detail_panel.add_theme_stylebox_override("panel",style);v.add_child(detail_panel)
  var scroll=ScrollContainer.new();scroll.custom_minimum_size.y=164
  scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;detail_panel.add_child(scroll)
  var box=VBoxContainer.new();box.size_flags_horizontal=Control.SIZE_EXPAND_FILL;box.add_theme_constant_override("separation",6);scroll.add_child(box)
  box.add_child(_label(selected.name+" · "+selected.value,19,Palette.color(&"accent.focus")))
  box.add_child(_label(selected.detail,15,Palette.color(&"text.body")))
  box.add_child(_label("来源："+selected.source+"\n持续："+selected.duration,13,Palette.color(&"text.muted")))

func _items_drawer() -> void:
 var potions=_inventory_potion_actions()
 var rect=Rect2(600,170,620,448) if not view.items.is_empty() else Rect2(690,190,420,148)
 var v=_drawer_shell("道具 · %d / %d格" % [view.carried_items,view.capacity],rect)
 if view.items.is_empty() and potions.is_empty():
  v.add_child(_label("道具栏为空。",17,Palette.color(&"text.muted")))
  return
 var columns=HBoxContainer.new();columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
 columns.add_theme_constant_override("separation",18);v.add_child(columns)
 var list=_scroll(columns);list.name="InventoryList";list.get_parent().size_flags_horizontal=Control.SIZE_EXPAND_FILL
 for c in potions: _compact_action(list,c,"打出魔力药剂",false)
 if view.items.is_empty(): return
 var detail=VBoxContainer.new();detail.name="InventoryCardDetail";columns.add_child(detail)
 var flip=_button("翻面",func():detail.get_child(0).flip_requested.emit(),Palette.color(&"accent.focus"))
 flip.name="InventoryFlip"
 var heading=v.get_child(0);heading.add_child(flip);heading.move_child(flip,heading.get_child_count()-2)
 var select_item=func(item):
  selected_item=item.id
  _show_inventory_card(detail,item)
  flip.visible=not detail.get_child(0).single_face
 var group=ButtonGroup.new()
 if not view.items.any(func(item):return item.id==selected_item): selected_item=view.items[0].id
 var actions={}
 var reasons=[]
 for c in TargetQueries.facts(view,"item"):
  var id=String(c.payload.get("item",""))
  if not actions.has(id): actions[id]=[]
  actions[id].append(c)
  if not c.valid and c.reason!="" and c.reason not in reasons: reasons.append(c.reason)
 for item in view.items:
  _item_details(list,item,actions.get(item.id,[]),select_item,group)
  if item.id==selected_item: select_item.call(item)
 for reason in reasons: list.add_child(_label(reason,14,Palette.color(&"text.muted")))

func _item_details(list: VBoxContainer, item: Dictionary, actions: Array, select_item: Callable, group: ButtonGroup) -> void:
 var row=HBoxContainer.new();row.name="InventoryRow_"+item.id
 row.add_theme_constant_override("separation",8);list.add_child(row)
 var pick=_button(item.name,select_item.bind(item),Palette.color(&"accent.focus"))
 pick.name="ToolItem_"+item.id;pick.toggle_mode=true;pick.button_group=group
 pick.set_pressed_no_signal(item.id==selected_item);pick.alignment=HORIZONTAL_ALIGNMENT_LEFT
 pick.size_flags_horizontal=Control.SIZE_EXPAND_FILL;pick.custom_minimum_size.y=48;row.add_child(pick)
 for state in ["normal","pressed","hover","focus","disabled"]:
  pick.get_theme_stylebox(state).content_margin_left=54
 var icon=preload("res://ui/shop_glyph.gd").new();icon.name="ToolIcon_"+item.id
 icon.kind="tool";icon.symbol=item.type;icon.size=Vector2(80,80);icon.scale=Vector2(0.55,0.55)
 icon.position=Vector2(4,2);pick.add_child(icon)
 for c in actions:
  var discard=c.payload.kind=="item_discard"
  var action=_button("丢弃" if discard else c.label,func():command_router.emit(String(c.payload.kind),c),Palette.color(&"text.muted") if discard else Palette.color(&"accent.focus"))
  action.name=("ItemDiscard_" if discard else "ItemToHand_")+item.id
  action.custom_minimum_size=Vector2(68,48)
  action.disabled=not c.valid;action.tooltip_text=c.reason if not c.valid else ("丢弃将永久移除。" if discard else detail_of(c))
  row.add_child(action);candidate_buttons[TargetQueries.fact_key(c)]=action
 if selected_item==item.id: list.get_parent().call_deferred("ensure_control_visible",row)

func _show_inventory_card(detail: VBoxContainer, item: Dictionary) -> void:
 if detail.get_meta("item_id","")==item.id: return
 _hide_term()
 for child in detail.get_children():
  detail.remove_child(child);child.queue_free()
 detail.set_meta("item_id",item.id)
 var source=game.B.card_metadata(item.type)
 var effect=game.Cards.ItemCards.Presentation.card_effect(item.summary,item.uses)
 source.face_effects={"bound":effect,"free":effect}
 source.face_requirements=item.face_requirements
 game.Cards.ItemCards.Presentation.set_remove_terms(source.face_keywords,item.uses)
 _display_card(item.type,detail,Callable(),"inventory_"+item.id,CardFace.dimensions(360),"",false,source)

func _options_drawer() -> void:
 var content=_drawer_shell(_kept("ui.settings.title","设置"),Rect2(390,110,820,700) if options_tab=="keys" else Rect2(550,145,500,590))
 var tabs=HBoxContainer.new();content.add_child(tabs)
 for id in (["display","audio"] if display_settings.mobile else ["display","audio","keys"]):
  var tab=_button(_kept("ui.settings.tab."+id,{"display":"显示","audio":"声音","keys":"键位"}[id]),func():options_tab=id;keyboard_input.capture_id="";keyboard_input.binding_message="";_refresh_drawers(),Palette.color(&"accent.focus") if options_tab==id else Palette.color(&"accent.primary"))
  tab.name="SettingsTab_"+id;tab.set_meta("audio_cue","tab");tabs.add_child(tab)
 if options_tab=="audio":
  _audio_options(content);return
 if options_tab=="keys" and not display_settings.mobile:
  keyboard_input.settings.build(self,content,keyboard_input);return
 content=_scroll(content)
 content.get_parent().name="DisplayOptionsScroll"
 if display_settings.mobile:
  content.add_child(_label(_kept("ui.settings.mobile","横屏 · 长按查看详情／切换"),17,Palette.color(&"accent.primary")))
 else:
  content.add_child(_label(_kept("ui.settings.mode","显示模式"),17,Palette.color(&"accent.primary")))
  var mode=OptionButton.new();mode.name="DisplayMode"
  for index in range(display_settings.MODES.size()): localization.add_item(mode,_kept("ui.settings.mode."+["windowed","borderless","fullscreen"][index],display_settings.MODES[index]))
  mode.select(display_settings.mode)
  mode.item_selected.connect(func(index):display_settings.set_mode(index);_refresh_drawers())
  content.add_child(mode)
  content.add_child(_label(_kept("ui.settings.resolution","分辨率"),17,Palette.color(&"accent.primary")))
  var resolution=OptionButton.new();resolution.name="DisplayResolution"
  var sizes=display_settings.choices()
  if display_settings.mode==2:
   var native=DisplayServer.screen_get_size(get_window().current_screen)
   resolution.add_item("%d × %d" % [native.x,native.y]);resolution.select(0);resolution.disabled=true
  else:
   for dimensions in sizes: resolution.add_item("%d × %d" % [dimensions.x,dimensions.y])
   resolution.select(sizes.find(display_settings.resolution))
  resolution.item_selected.connect(func(index):display_settings.set_resolution(sizes[index]);_refresh_drawers())
  content.add_child(resolution)
  if display_settings.mode==2: content.add_child(_label(_kept("ui.settings.native_resolution","全屏使用显示器原生分辨率。"),14,Palette.color(&"text.muted")))
 content.add_child(_label(_kept("ui.settings.frame_limit","帧率上限"),17,Palette.color(&"accent.primary")))
 var frame_limit=OptionButton.new();frame_limit.name="FrameLimit"
 for value in display_settings.FRAME_LIMITS:
  localization.add_item(frame_limit,_kept("ui.settings.frame_unlimited","无上限") if value==0 else _kept("ui.settings.frame_value","{fps} 帧",{"fps":value}))
 frame_limit.select(display_settings.FRAME_LIMITS.find(display_settings.frame_limit))
 frame_limit.item_selected.connect(func(index):display_settings.set_frame_limit(display_settings.FRAME_LIMITS[index]);_refresh_drawers())
 content.add_child(frame_limit)
 var vsync=CheckButton.new();vsync.name="VSyncEnabled"
 localization.write(vsync,&"text",_kept("ui.settings.vsync","垂直同步"));vsync.button_pressed=display_settings.vsync_enabled
 vsync.toggled.connect(func(enabled):display_settings.set_vsync(enabled);_refresh_drawers())
 content.add_child(vsync)
 var motion=CheckButton.new();motion.name="ReducedCardMotion"
 localization.write(motion,&"text",_kept("ui.settings.reduced_card_motion","减弱动效"));motion.button_pressed=display_settings.reduced_card_motion
 motion.toggled.connect(func(enabled):
  display_settings.reduced_card_motion=enabled;display_settings.save()
  if is_instance_valid(card_interaction): card_interaction.clear()
  if action_menu_open: _raise_action_tree())
 var rings=CheckButton.new();rings.name="ActionTreeBothRings"
 localization.write(rings,&"text",_kept("ui.settings.action_tree_both_rings","默认展开行动"));rings.button_pressed=display_settings.action_tree_both_rings
 rings.toggled.connect(func(enabled):
  display_settings.action_tree_both_rings=enabled;display_settings.save()
  if action_menu_open: _build_action_rail())
 # The two motion preferences share one row so the tab keeps its height; a long translation is
 # trimmed with an ellipsis and stays readable in the tooltip.
 var motion_row=HBoxContainer.new();motion_row.name="MotionPreferences"
 for toggle in [motion,rings]:
  toggle.size_flags_horizontal=Control.SIZE_EXPAND_FILL;toggle.clip_text=true
  toggle.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;localization.write(toggle,&"tooltip_text",localization.standing(toggle,&"text"))
  motion_row.add_child(toggle)
 content.add_child(motion_row)
 content.add_child(_label(_kept("ui.settings.vsync_note","开启垂直同步可减少画面撕裂；即使选择无上限，帧率仍可能受显示器刷新率限制。"),13,Palette.color(&"text.muted")))
 # docs/spec/update-check.md「开关」: the same CheckButton pattern as the options
 # above; the note is the exact promise the player is asked to accept.
 var update=CheckButton.new();update.name="UpdateCheckEnabled"
 localization.write(update,&"text",_kept("ui.settings.update_check","启动时检查更新"))
 update.button_pressed=display_settings.update_check_enabled
 update.toggled.connect(func(enabled):display_settings.set_update_check(enabled);_refresh_drawers())
 content.add_child(update)
 var auto_download=CheckButton.new();auto_download.name="UpdateAutoDownload"
 localization.write(auto_download,&"text",_kept("ui.settings.update_auto_download","自动下载补丁"))
 auto_download.button_pressed=display_settings.update_auto_download
 auto_download.toggled.connect(func(enabled):display_settings.set_update_auto_download(enabled);_refresh_drawers())
 content.add_child(auto_download)
 content.add_child(_label(_kept("ui.settings.update_check_note","只匿名读取公开文件，不发送任何信息。"),13,Palette.color(&"text.muted")))
 var check_now=_button(_kept("ui.settings.update_now","立即检查"),_manual_update_check,Palette.color(&"accent.focus"))
 check_now.name="UpdateCheckNow";content.add_child(check_now)
 var status=_update_status_text()
 if not status.is_empty():
  var status_label=_label(localization.keep(status),13,Palette.color(&"text.muted"));status_label.name="UpdateCheckStatus";content.add_child(status_label)
 if display_settings.save_error!="": content.add_child(_label(display_settings.save_error,14,Palette.color(&"state.danger")))
 content.add_child(_label(_kept("ui.settings.feedback_speed","敌方行动展示速度"),17,Palette.color(&"accent.primary")))
 var speed=OptionButton.new();speed.name="FeedbackSpeed"
 for index in range(3): localization.add_item(speed,_kept("ui.settings.speed."+["fast","normal","slow"][index],["快速","标准","慢速"][index]))
 speed.select(0 if feedback_duration<1.0 else (1 if feedback_duration<1.6 else 2))
 speed.item_selected.connect(func(index):feedback_duration=[0.8,1.3,1.8][index])
 content.add_child(speed)
 var changes=CheckButton.new();changes.name="RestraintChangeShow"
 localization.write(changes,&"text",_kept("ui.settings.restraint_change_show","拘束变化演出"));changes.button_pressed=display_settings.restraint_change_show
 changes.toggled.connect(func(enabled):display_settings.restraint_change_show=enabled;display_settings.save())
 content.add_child(changes)

func _audio_options(content: Control) -> void:
 content=_scroll(content)
 content.get_parent().name="AudioOptionsScroll"
 _audio_option(content,{"name":"Master","key":"master","toggle_name":"MasterMuted","toggle_key":"master_muted","enabled_text":"全部静音","volume_text":"主音量 · {percent}%","enabled":display_settings.master_muted,"volume":display_settings.master_volume},func(muted,value):
  display_settings.set_master_audio(muted,value))
 _audio_option(content,{"name":"InteractionAudio","key":"interaction_audio","enabled_text":"交互音效","volume_text":"音效音量 · {percent}%","enabled":display_settings.interaction_audio_enabled,"volume":display_settings.interaction_audio_volume},func(enabled,value):
  display_settings.set_interaction_audio(enabled,value);interaction_audio.configure(enabled,value))
 _audio_option(content,{"name":"CardMusic","key":"music","enabled_text":"出牌音乐","volume_text":"音乐音量 · {percent}%","enabled":display_settings.card_music_enabled,"volume":display_settings.card_music_volume},func(enabled,value):
  display_settings.set_card_music(enabled,value);card_music.configure(enabled,value))
 _audio_option(content,{"name":"DoubaoVoice","key":"doubao_voice","enabled_text":"豆包语音","volume_text":"豆包语音音量 · {percent}%","enabled":display_settings.doubao_voice_enabled,"volume":display_settings.doubao_voice_volume},func(enabled,value):
  display_settings.set_doubao_voice(enabled,value);takeover_presenter.configure_voice())
 _audio_option(content,{"name":"EquipmentSound","key":"equipment_sound","enabled_text":"装备音效","volume_text":"装备音效音量 · {percent}%","enabled":display_settings.equipment_sound_enabled,"volume":display_settings.equipment_sound_volume},func(enabled,value):
  display_settings.set_equipment_sound(enabled,value);equipment_audio.configure(enabled,value))
 _audio_option(content,{"name":"HeroVoice","key":"hero_voice","enabled_text":"角色语音","volume_text":"角色语音音量 · {percent}%","enabled":display_settings.hero_voice_enabled,"volume":display_settings.hero_voice_volume},func(enabled,value):
  display_settings.set_hero_voice(enabled,value);hero_voice.configure(enabled,value))
 if display_settings.save_error!="": content.add_child(_label(display_settings.save_error,14,Palette.color(&"state.danger")))

# The switch is <name>Enabled / ui.settings.<key>_enabled unless spec names another (toggle_name, toggle_key),
# as the master mute does; update receives the switch state and the volume fraction either way.
func _audio_option(content: Control, spec: Dictionary, update: Callable) -> void:
 var toggle=CheckButton.new();toggle.name=spec.get("toggle_name",spec.name+"Enabled")
 localization.write(toggle,&"text",_kept("ui.settings."+spec.get("toggle_key",spec.key+"_enabled"),spec.enabled_text));toggle.button_pressed=spec.enabled
 content.add_child(toggle)
 var caption=_label(_kept("ui.settings."+spec.key+"_volume",spec.volume_text,{"percent":roundi(spec.volume*100)}),19,Palette.color(&"accent.primary"))
 caption.name=spec.name+"VolumeLabel";content.add_child(caption)
 var volume=HSlider.new();volume.name=spec.name+"Volume"
 volume.min_value=0;volume.max_value=100;volume.step=1;volume.value=spec.volume*100
 volume.custom_minimum_size=Vector2(0,44)
 toggle.toggled.connect(func(enabled):update.call(enabled,volume.value/100.0))
 volume.value_changed.connect(func(value):
  update.call(toggle.button_pressed,value/100.0)
  localization.write(caption,&"text",_kept("ui.settings."+spec.key+"_volume",spec.volume_text,{"percent":roundi(value)})))
 content.add_child(volume)

func _parsed_seed(value: String) -> Dictionary:
 var clean=value.strip_edges()
 if clean.length()>128 or not clean.is_valid_int(): return {}
 var negative=clean.begins_with("-")
 var digits=clean.trim_prefix("-").trim_prefix("+")
 while digits.length()>1 and digits.begins_with("0"): digits=digits.substr(1)
 var limit="9223372036854775808" if negative else "9223372036854775807"
 if digits.length()>19 or (digits.length()==19 and digits.casecmp_to(limit)>0): return {}
 return {"value":clean.to_int()}

func _start_seed_run(practice: bool=false, kind: String="equipment") -> void:
 var parsed=_parsed_seed(seed_text)
 if parsed.is_empty(): return
 restart(parsed.value,practice,kind)

func _settings_drawer() -> void:
 var shade=ColorRect.new(); shade.color=Palette.color(&"drawer.scrim"); shade.z_index=300
 _place(shade,Rect2(0,0,1600,900))
 var panel=_panel(Rect2(500,275,600,350) if settings_seed_only else Rect2(500,155,600,575)); panel.z_index=301
 panel.name="SeedEntryPanel"
 var content=VBoxContainer.new(); panel.add_child(content)
 content.add_theme_constant_override("separation",12)
 content.add_child(_label(_kept("ui.seed.open","种子开局") if settings_seed_only else "重新开始",25,Palette.color(&"accent.primary")))
 content.add_child(_label(_kept("ui.seed.help","从初始局面开始，使用当前角色与开局选项。新局会覆盖塔路存档。") if settings_seed_only else "相同种子生成相同初始局面。新塔路覆盖塔路存档；新练习只覆盖练习存档。",16))
 var row=HBoxContainer.new(); content.add_child(row)
 var caption=_label("种子",16); caption.custom_minimum_size.x=95; row.add_child(caption)
 seed_field=LineEdit.new(); seed_field.text=seed_text; seed_field.custom_minimum_size.x=195
 seed_field.name="SeedInput"
 seed_field.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 row.add_child(seed_field)
 var paste=_button(_kept("ui.seed.paste","粘贴"),func():
  seed_field.text=DisplayServer.clipboard_get().strip_edges().replace("\r"," ").replace("\n"," ").replace("\t"," ")
  seed_field.text_changed.emit(seed_field.text)
  seed_field.grab_focus();seed_field.caret_column=seed_field.text.length(),Palette.color(&"accent.focus"))
 paste.name="PasteSeed";row.add_child(paste)
 var tower_button=_button("从入口开始塔路",_start_seed_run)
 tower_button.name="StartSeedGame"
 content.add_child(tower_button)
 var start_buttons=[tower_button]
 if not settings_seed_only:
  var options=_scroll(content)
  for option in view.practice_options:
   var button=_button(option.label,func():_start_seed_run(true,option.id),Palette.color(&"accent.focus"))
   button.name=option.node
   options.add_child(button); start_buttons.append(button)
 var issue=_label("",14,Palette.color(&"state.danger")); content.add_child(issue)
 issue.name="SeedInputError"
 var invalid=_kept("ui.seed.invalid","请输入有效的整数种子。")
 for button in start_buttons: button.disabled=_parsed_seed(seed_text).is_empty()
 localization.write(issue,&"text",invalid if tower_button.disabled else "")
 seed_field.text_changed.connect(func(value):
  seed_text=value
  var valid=not _parsed_seed(value).is_empty()
  for button in start_buttons: button.disabled=not valid
  localization.write(issue,&"text","" if valid else invalid))
 seed_field.text_submitted.connect(func(_value):_start_seed_run())
 var back=_button("返回主页" if show_home else "返回当前游戏",func(): show_settings=false; _refresh_drawers())
 back.name="CloseSeedEntry";content.add_child(back)
 if settings_seed_only:
  seed_field.grab_focus.call_deferred()
  seed_field.select_all.call_deferred()

func _save_drawer() -> void:
 var shade=ColorRect.new();shade.color=Palette.color(&"drawer.scrim");shade.z_index=310
 _place(shade,Rect2(0,0,1600,900))
 var panel=_panel(Rect2(485,150,660,590));panel.z_index=311
 var content=VBoxContainer.new();panel.add_child(content)
 content.add_child(_label("存档与继续游戏",26,Palette.color(&"accent.primary")))
 content.add_child(_label(save_notice if save_notice!="" else preload("res://data/tutorial.gd").SAVE_HELP,16,Palette.color(&"state.danger") if save_failed else Palette.color(&"accent.focus")))
 content.add_child(_label("塔路与练习分别保存进度。",16))
 for slot in Game.Snapshot.SLOTS:
  var entry=save_summaries.get(slot,{"available":false,"text":"存档槽为空。"})
  var button=_button("继续塔路" if slot=="tower" else "继续练习",func(): _continue_save(slot),Palette.color(&"accent.primary"))
  button.name="ContinueTower" if slot=="tower" else "ContinuePractice"
  button.disabled=not entry.available
  content.add_child(button)
  content.add_child(_label(entry.text,15,Palette.color(&"text.muted") if entry.available else Palette.color(&"state.danger")))
 var retry=_button("保存场景起点",func(): _save_progress();_refresh_save_summaries();render(view),Palette.color(&"accent.focus"))
 retry.disabled=save_suspended or not session_started
 retry.name="SaveCurrent";content.add_child(retry)
 if save_suspended: content.add_child(_label("此进度需匹配版本读取。开始新游戏将替换原存档。",14,Palette.color(&"state.danger")))
 if save_suspended or not session_started:
  var home=_button("返回主界面",_return_home,Palette.color(&"accent.focus"));home.name="SaveReturnHome";content.add_child(home)
 else: content.add_child(_button("返回游戏",func(): show_saves=false;_refresh_drawers()))

func _event_screen() -> void:
 EventScreen.build(self)

func _chain_screen() -> void:
 var panel=_panel(_beside_bottle(Rect2(450,420,1060,325)))
 var content=_scroll(panel)
 var prompt=" · 选择要消耗的牌" if view.card_chain.get("selection",false) else " · 选择下一段目标"
 if view.card_chain.has("hand_source"): prompt=" · 从抽牌堆选1张" if view.card_chain.hand_source=="draw" else " · 从弃牌堆选1张"
 content.add_child(_label(view.card_chain.name+prompt,24,Palette.color(&"accent.primary")))
 for c in TargetQueries.facts(view,"chain"): _action_row(content,c)

func _service_screen() -> void:
 var shop=ShopScreen.new();shop.ui=self;shop.name="RoomServicePanel";shop.size=Vector2(1552,790)
 _place(shop,Rect2(24,84,1552,790))
