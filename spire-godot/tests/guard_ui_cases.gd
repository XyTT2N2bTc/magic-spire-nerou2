extends RefCounted
const Queries=preload("res://ui/target_queries.gd")
const Pointer=preload("res://tests/target_sidebar_ui_cases.gd")
const Pressure=preload("res://tests/pressure_cases.gd")
const Palette=preload("res://ui/visual_theme.gd")
const BattleMetrics=preload("res://ui/battle/battle_metrics.gd")
const PleasurePillar=preload("res://ui/battle/pleasure_pillar.gd")

static func run(t) -> void:
 await portrait_column_rows(t)
 await left_column_stands_apart(t)
 await pillar_states(t)
 await pillar_liquid(t)
 await pillar_palette(t)
 var ui=t.ui
 await t.start_practice("Practice_guard")
 t.check(ui.view.phase=="battle" and ui.view.enemies.size()==1 and ui.view.enemies[0].type=="guard" and ui.view.enemies[0].maximum==90,"GUARD UI practice starts real succubus guard")
 var enemy=ui.view.enemies[0].id
 var picture=ui.find_child("EnemyArt_"+enemy,true,false)
 var expected_path="res://assets/art/enemy-succubus-guards-v1/succubus-purple-v1.png" if picture.variant=="guard_purple" else "res://assets/art/enemy-succubus-guards-v1/succubus-brown-v1.png"
 t.check(picture.variant==ui.view.enemies[0].visual_variant and picture.enemy_sprite.texture.resource_path==expected_path and picture.enemy_sprite.texture!=ui.Arena.Art.GUARD_PORTRAITS[picture.variant],"GUARD UI uses the original succubus portrait variant without borrowing the prison guard art")
 var group=ui.find_child("EnemyGroup_"+enemy,true,false)
 var select=ui.find_child("EnemySelect_"+enemy,true,false)
 t.check(is_equal_approx(group.position.x+group.size.x/2.0,ui.ENEMY_STAGE_LEFT+ui.ENEMY_STAGE_WIDTH/2.0),"GUARD UI single enemy uses the full stage width without reserving action-log space")
 t.check(absf(picture.get_global_rect().get_center().x-select.get_global_rect().get_center().x)<1.0,"GUARD UI portrait is centered over its name, health and ground marker")
 var initial=ui.game.export_snapshot()
 t.check(ui.find_child("IntentIcon_"+enemy+"_bind",true,false)!=null and ui.find_child("IntentIcon_"+enemy+"_deadline",true,false)==null,"GUARD UI opening shows actual binding intent without removed deadline")
 t.check(ui.find_child("HeroGuardBind",true,false)==null and ui.game.export_snapshot()==initial,"GUARD UI bind meter stays hidden before application and projection is read-only")
 await t.capture("ui-34-guard-intent.png")

 t.check(await t.click("end") and ui.game._enemy(enemy).intent.kind=="bind_prepare","GUARD UI opening resolves before bind preparation")
 t.check(await t.click("end") and ui.game._enemy(enemy).intent.kind=="bind_apply","GUARD UI preparation occupies one enemy action")
 t.check(await t.click("end") and ui.view.guard_bind.value==50.0,"GUARD UI bind application starts at fifty")
 var move=t.action_button("WallMove_toward","node")
 t.check(move!=null and move.disabled and (await t.hover_detail(move)).contains("被捕缚时无法移动"),"GUARD UI capture visibly disables movement with its concrete reason")
 t.fold_action_tree()
 t.check(ui.find_child("HeroGuardBind",true,false)!=null and ui.find_child("HeroGuardBindValue",true,false).text=="50/100" and ui.actor_targets.has("guard_bind"),"GUARD UI compact bind meter appears below mana and accepts card targeting")
 t.check(ui.view.statuses.any(func(status):return status.id=="guard_bind"),"GUARD UI status panel receives the bind rules")
 var bind_bar=ui.find_child("HeroGuardBind",true,false)
 var bind_rect=bind_bar.get_global_rect()
 var snapshot=ui.game.export_snapshot()
 var navigation=preload("res://tests/interface_ui_cases.gd")
 await navigation.press(t,"OpenStatus")
 await preload("res://tests/status_ui_cases.gd").inspect(t,"guard_bind")
 var drawer=ui.find_child("InformationDrawer",true,false)
 for id in ["HeroGuardBindCaption","HeroGuardBind","HeroGuardBindValue","GuardBindTarget"]:
  var control=ui.find_child(id,true,false)
  t.check(control.z_index<drawer.z_index and not drawer.is_ancestor_of(control),"GUARD UI capture control stays below the status window: "+id)
 # Where the status window overlaps the capture row the window takes the input; elsewhere the
 # window's own centre is read.
 var row_point=ui.actor_targets.guard_bind.get_global_rect().get_center()
 var overlap=drawer.get_global_rect().intersection(ui.actor_targets.guard_bind.get_global_rect())
 var point=overlap.get_center() if overlap.has_area() else drawer.get_global_rect().get_center()
 await t.move_mouse(point)
 var hovered=t.root.gui_get_hovered_control()
 t.check(hovered!=null and (hovered==drawer or drawer.is_ancestor_of(hovered)),"GUARD UI capture target cannot intercept status-window input")
 await t.mouse_button(point,MOUSE_BUTTON_LEFT,true);await t.mouse_button(point,MOUSE_BUTTON_LEFT,false)
 t.check(ui.show_pressure and ui.game.export_snapshot()==snapshot and bind_bar.get_global_rect()==bind_rect,"GUARD UI reading over the capture meter changes neither its position nor game state")
 await t.move_mouse(Vector2(1550,60));await t.capture("ui-guard-status-layer.png")
 await navigation.press(t,"CloseDrawer")
 await t.move_mouse(row_point)
 t.check(t.root.gui_get_hovered_control()==ui.actor_targets.guard_bind and ui.find_child("HeroGuardBind",true,false)==bind_bar,"GUARD UI closing status restores the original capture drop target without rebuilding it")

 var cards=ui.view.hand.filter(func(card):return card.type=="strain")
 t.check(not cards.is_empty(),"GUARD UI has a real strain card for bind interaction")
 if not cards.is_empty():
  var before=float(ui.view.guard_bind.value)
  await t.drop_card_on_actor(cards[0].uid,"guard_bind")
  t.check(ui.view.guard_bind.value<before and ui.view.pressure.value>0,"GUARD UI native card drop damages bind and resolves paid-energy stimulation")
 await t.capture("ui-35-guard-bind.png")

 ui.game.state.guard_bind.progress=100.0
 ui.render();await t.frames()
 # A full bind is announced as capture on the next enemy plan (core/enemy_plans.gd required intent);
 # the plan announced before the bind filled runs first.
 if ui.game._enemy(enemy).intent.get("kind","")!="capture": t.check(await t.click("end"),"GUARD UI full bind announces capture on the next plan")
 var mana=ui.view.mana
 var deck=ui.view.deck_count
 t.check(await t.click("end") and ui.view.phase=="captured" and ui.view.security==1 and ui.view.reward_count==0 and ui.view.mana==maxf(0.0,mana-20.0) and ui.view.deck_count==deck,"GUARD UI next enemy action captures, milks once and grants no battle reward")
 if ui.find_child("PrisonCaptureIntroContinue",true,false)!=null: await preload("res://tests/interface_ui_cases.gd").press(t,"PrisonCaptureIntroContinue")
 t.check(ui.find_child("PrisonIntakePanel",true,false)!=null and ui.find_child("PrisonGuardPortrait",true,false).texture==ui.Arena.Art.GUARD_PORTRAITS.guard_brown and t.visible_text(ui.layout).contains("监狱收押") and t.visible_text(ui.layout).contains("榨取魔力 20") and t.visible_text(ui.layout).contains("登记台前") and not t.visible_text(ui.layout).contains("本次没有战后恢复"),"GUARD UI capture uses the current senior prison guard and one-time intake page with its real mana loss")

 await t.start_practice("Practice_double_guard")
 t.check(ui.view.enemies.size()==2 and ui.view.enemies[0].id!=ui.view.enemies[1].id,"GUARD UI double guards retain independent ids")
 for guard in ui.view.enemies:
  picture=ui.find_child("EnemyArt_"+guard.id,true,false)
  t.check(picture.variant==guard.visual_variant and guard.visual_variant in ["guard_purple","guard_brown"] and picture.enemy_sprite.texture==ui.Arena.Art.SUCCUBUS_GUARD_PORTRAITS[guard.visual_variant],"GUARD UI paired guard keeps its own original succubus portrait "+guard.id)
 var first_group=ui.find_child("EnemyGroup_"+ui.view.enemies[0].id,true,false)
 var last_group=ui.find_child("EnemyGroup_"+ui.view.enemies[-1].id,true,false)
 var row_right=last_group.position.x+last_group.size.x*last_group.scale.x
 t.check(is_equal_approx(first_group.position.x-ui.ENEMY_STAGE_LEFT,ui.ENEMY_STAGE_LEFT+ui.ENEMY_STAGE_WIDTH-row_right) and ui.find_child("ActionSidebar",true,false)==null,"GUARD UI enemy row stays centered across the stage with no scene action log overlay")
 var first=ui.view.enemies[0].id
 var second=ui.view.enemies[1].id
 var kick=ui.view.display_facts.filter(func(c):return c.payload.kind=="attack" and c.payload.type=="kick" and c.payload.form==0 and c.payload.enemy==second)[0]
 var second_health=ui.game._enemy(second).hp
 await t.drag_control_to(t.action_button("kick"),second)
 t.check(kick.valid and ui.game._enemy(first).hp==90 and ui.game._enemy(second).hp==second_health-kick.payload.damage and not ui.game._enemy(first).intent.delayed and ui.game._enemy(second).intent.delayed==kick.payload.interrupt,"GUARD UI direct attack applies the offered damage and interrupt only to the chosen guard")
 await t.capture("ui-36-double-guard.png")

 var brown_found=false
 for seed in range(12):
  ui.restart(seed,true,"guard");await t.frames()
  if ui.view.enemies[0].visual_variant=="guard_brown":
   picture=ui.find_child("EnemyArt_"+ui.view.enemies[0].id,true,false)
   brown_found=picture.enemy_sprite.texture.resource_path=="res://assets/art/enemy-succubus-guards-v1/succubus-brown-v1.png"
   await t.capture("ui-guard-brown-portrait.png")
   break
 t.check(brown_found,"GUARD UI registered brown portrait is reachable through formal seeded generation")
 await reinforcements(t)

static func reinforcements(t) -> void:
 var ui=t.ui
 await preload("res://tests/prison_ui_cases.gd").enter(t)
 var g=ui.game
 for i in range(g.state.prison.left): t.check(await t.click("end"),"REINFORCEMENTS UI reach patrol through completed turns")
 preload("res://tests/prison_reinforcement_cases.gd").quiet(g);g.state.posture="stand"
 ui.render();await t.frames()
 t.check(await t.click("prison",{"action":"resist"}),"REINFORCEMENTS UI formal resistance starts field")
 var icon=ui.find_child("StatusIcon_prison_reinforcements",true,false)
 t.check(icon!=null and ui.view.statuses.any(func(row):return row.id=="prison_reinforcements" and row.value=="4回合后抵达"),"REINFORCEMENTS UI visible field badge at battle start")
 for i in range(4):
  preload("res://tests/prison_reinforcement_cases.gd").quiet(g);ui.render();await t.frames()
  t.check(await t.click("end"),"REINFORCEMENTS UI actual end button advances field")
 var reinforcement=g.state.enemies.back()
 var reinforcement_picture=ui.find_child("EnemyArt_"+reinforcement.id,true,false)
 t.check(ui.view.enemies.size()==2 and ui.actor_targets.has(reinforcement.id) and reinforcement_picture.enemy_sprite.texture==ui.Arena.Art.SUCCUBUS_GUARD_PORTRAITS[reinforcement.visual_variant] and ui.view.statuses.any(func(row):return row.id=="prison_reinforcements" and row.detail.contains("1／2")),"REINFORCEMENTS UI new guard is targetable, uses the original succubus art and updates the shared count")


# Left column (the portrait, the "+", dropping on the capture row): the large portrait beside the stage
# hero, no capture row without a capture, the "+" opening the look at what is worn over the stage and taking
# the place of the density the page changes to, and the capture row submitting only capture cards, once each,
# stating what they leave of the capture and going with it.
static func portrait_column_rows(t) -> void:
 var ui=t.ui
 ui.restart(42,true,"guard")
 ui.game.state.pressure=0;ui.render();await t.frames()
 var column=ui.layout.body
 var portrait=column.get_node("Canvas/EquipmentPortrait")
 var plus=column.get_node("Canvas/BodyPlus")
 var stage_column: Rect2=ui.battle_regions.portrait_column
 t.check(portrait.is_visible_in_tree() and ui.layout.hero.is_visible_in_tree() and stage_column.encloses(column.get_global_rect()) and column.size.y>=600 and not column.get_global_rect().intersects(ui.layout.hero.get_global_rect()),"COLUMN large portrait and stage hero are both visible, the portrait inside the column")
 t.check(ui.find_children("BodyBadge_*","",true,false).is_empty() and ui.find_child("MainResourcePanel",true,false)==null and ui.find_child("ResourceToolsPanel",true,false)==null and ui.find_child("SidebarGuardBindTarget",true,false)==null,"COLUMN no region badge text and no left resource panel")
 t.check(ui.view.guard_bind.is_empty() and ["HeroGuardBindCaption","HeroGuardBind","HeroGuardBindValue","GuardBindTarget"].all(func(id):return ui.find_child(id,true,false)==null),"COLUMN no capture, no capture row")
 # The "+" opens the look at what is worn and stays pressable under its dim layer; the snapshot does not change.
 var frozen=ui.game.export_snapshot()
 await Pointer.press(t,plus)
 t.check(t.looking() and ui.game.export_snapshot()==frozen,"COLUMN + opens the look at what is worn without changing state")
 await Pointer.press(t,plus)
 t.check(ui.find_child("RestraintPicker",true,false)==null and ui.game.export_snapshot()==frozen,"COLUMN second + press closes it")
 # A page that changes its density keeps the panel's rect; the "+" goes to the other place, and back. Its
 # caption may need more height than the place has.
 var stands=[]
 for dpi in [92,405,92]:
  await set_density(t,dpi)
  var place: Rect2=ui._left_column().body_plus
  stands.append([ui.layout.body==column and plus.get_global_rect()==Rect2(place.position,place.size.max(plus.get_combined_minimum_size())),plus.get_global_rect(),place])
 await set_density(t,0)
 t.check(stands.all(func(at):return at[0]) and stands[0][1]!=stands[1][1] and stands[2][1]==stands[0][1],"COLUMN the + stands in the place of each density a run changes to: "+str(stands))
 # Capture row: the whole row receives drops and overlaps none of the left-column bottom controls.
 # Strain, slip and ease remove 12+12+16 progress, so the bind starts high enough to survive all three.
 preload("res://tests/guard_cases.gd").bind(ui.game,ui.game.state.enemies[0],60.0)
 ui.game.state.energy=5
 ui.game.state.draw.append_array(ui.game.state.hand);ui.game.state.hand.clear()
 for type in ["strain","slip","ease","unlock"]:preload("res://tests/curse_cases.gd").give(ui.game,type)
 ui.render();await t.frames()
 var row=ui.find_child("GuardBindTarget",true,false)
 t.check(row!=null and ui.actor_targets.get("guard_bind")==row and row.get_global_rect().encloses(ui.find_child("HeroGuardBind",true,false).get_global_rect()) and row.get_global_rect().encloses(ui.find_child("HeroGuardBindCaption",true,false).get_global_rect()) and stage_column.encloses(row.get_global_rect()),"COLUMN whole capture row accepts drops over its chain and meter: "+str([row.get_global_rect() if row!=null else null,ui.find_child("HeroGuardBind",true,false).get_global_rect(),ui.find_child("HeroGuardBindCaption",true,false).get_global_rect()]))
 var crossing=["EnergyMedallion","OpenPowers","DrawPileButton","ManaFlask","FlaskDeposit"].filter(func(name):var node=ui.find_child(name,true,false);return node==null or row.get_global_rect().intersects(node.get_global_rect()))
 t.check(crossing.is_empty(),"COLUMN capture row overlaps no bottom control and they all exist: "+str(crossing))
 # What the row states beside the committed capture, after each drop and after the refused one.
 var stated=[]
 var state_row=func(at: String) -> void:
  var bar=ui.find_child("HeroGuardBind",true,false);var amount=ui.find_child("HeroGuardBindValue",true,false)
  var bind=ui.view.guard_bind;var want=ui.game.number(bind.value)+"/"+ui.game.number(bind.maximum)
  if bar==null or amount==null or amount.text!=want or not is_equal_approx(bar.value,bind.value): stated.append([at,want,amount.text if amount!=null else null,bar.value if bar!=null else null])
 for type in ["strain","slip","ease"]:
  var card=ui.view.hand.filter(func(entry):return entry.type==type)[0]
  if ui.card_faces.get(card.uid,false):await t.flip(card.uid)
  var c=Queries.find(ui.view,"card",{"uid":card.uid,"target":"guard_bind","free":false})
  t.check(c.valid,"COLUMN capture row uses existing capture escape candidate "+type)
  frozen=ui.game.export_snapshot()
  var point=t.card_point(card.uid)
  await t.move_mouse(point);await t.mouse_button(point,MOUSE_BUTTON_LEFT,true);await t.move_mouse(point+Vector2(0,-42),true)
  row=ui.find_child("GuardBindTarget",true,false)
  t.check(t.root.gui_is_dragging() and row.has_meta("idle_normal"),"COLUMN capture row highlights for the dragged capture card")
  point=row.get_global_rect().position+Vector2(24,row.size.y/2) if type=="strain" else row.get_global_rect().get_center()
  await t.move_mouse(point,true)
  t.check(t.root.gui_get_hovered_control()==row,"COLUMN drag actually reaches the capture row: "+str(t.root.gui_get_hovered_control()))
  t.check(ui.game.export_snapshot()==frozen,"COLUMN capture row hover does not pay or change capture")
  await t.mouse_button(point,MOUSE_BUTTON_LEFT,false)
  t.check(is_equal_approx(ui.view.guard_bind.value,frozen.guard_bind.progress-c.payload.preview.damage) and ui.view.energy==frozen.energy-c.cost and not ui.view.hand.any(func(entry):return entry.uid==card.uid),"COLUMN native drop on the capture row applies formal damage and cost exactly once "+type+" "+str([ui.notice,ui.view.guard_bind.value,ui.view.energy,c.payload.preview.damage]))
  state_row.call(type)
 # Nearest counterexample: a card without a capture target dropped on the same row submits nothing.
 var card=ui.view.hand[0]
 if ui.card_faces.get(card.uid,false):await t.flip(card.uid)
 row=ui.find_child("GuardBindTarget",true,false)
 frozen=ui.game.export_snapshot()
 var point=t.card_point(card.uid)
 await t.move_mouse(point);await t.mouse_button(point,MOUSE_BUTTON_LEFT,true);await t.move_mouse(point+Vector2(0,-42),true)
 point=row.get_global_rect().get_center();await t.move_mouse(point,true)
 t.check(is_instance_valid(ui.term_popup) and t.visible_text(ui.term_popup).contains("请选择可削减捕缚的卡牌"),"COLUMN invalid capture row drag explains the actual incompatible target")
 await t.mouse_button(point,MOUSE_BUTTON_LEFT,false)
 t.check(ui.game.export_snapshot()==frozen,"COLUMN invalid capture row drop does not use card or resources")
 state_row.call("refused")
 t.check(stated.is_empty(),"COLUMN the bar and the number of the capture row follow every committed drop and a refused one leaves them: "+str(stated))
 var data={"card_uid":card.uid,"free":false,"version":ui.view.version-1}
 row=ui.find_child("GuardBindTarget",true,false)
 t.check(not row.accept_card.call(data),"COLUMN capture row rejects stale drag versions")
 row.receive_card.call(data);await t.frames()
 t.check(ui.game.export_snapshot()==frozen,"COLUMN stale receiver cannot bypass submission checks")
 ui.game.state.guard_bind={};ui.render();await t.frames()
 t.check(ui.find_child("GuardBindTarget",true,false)==null and ui.find_child("HeroGuardBind",true,false)==null and not ui.actor_targets.has("guard_bind"),"COLUMN capture row and its receiver disappear when capture is removed")
 # A full render empties the actor table by itself. A dropped card that ends the capture only refreshes the
 # sections it changed: the row must take its own entry along, or the keyboard's walk over the actors meets a
 # freed control.
 preload("res://tests/guard_cases.gd").bind(ui.game,ui.game.state.enemies[0],1.0);ui.game.state.energy=5
 card=preload("res://tests/curse_cases.gd").give(ui.game,"strain");ui.card_faces[card.uid]=false
 ui.render();await t.frames()
 var held=ui.actor_targets.has("guard_bind") and ui.find_child("GuardBindTarget",true,false)!=null
 await t.drop_card_on_actor(card.uid,"guard_bind")
 t.check(held and ui.view.guard_bind.is_empty() and ui.find_child("GuardBindTarget",true,false)==null and not ui.actor_targets.has("guard_bind"),"COLUMN a drop that ends the capture removes the row and its entry among the actors: "+str([held,ui.view.guard_bind,ui.actor_targets.keys()]))

# The density of a desktop (hit 56) or a phone (hit 102) page, through the host's own table refresh.
static func set_density(t, dpi: int) -> void:
 t.ui.density_override=0.0 if dpi==0 else BattleMetrics.dp_per_logical(1080,dpi)
 t.ui.get_viewport().size_changed.emit();await t.frames(4)

# The picture the portrait draws, in page coordinates, and the height its lowest drawn row stands at. A bound
# picture is a torso with the legs in layers over it, so every layer on show counts.
static func portrait_picture(ui) -> Dictionary:
 var portrait=ui.layout.body.get_node("Canvas/EquipmentPortrait")
 var frame=portrait._base_frame()
 var rect=Rect2(portrait.get_global_rect().position+frame[1],portrait.texture.get_size()*frame[0])
 var lowest=func(texture: Texture2D, top: float, factor: float) -> float:
  var image: Image=texture.get_image()
  if image.is_compressed(): image.decompress()
  return top+image.get_used_rect().end.y*factor
 var feet=lowest.call(portrait.texture,rect.position.y,frame[0].y)
 for layer in portrait.get_children():
  if layer is Sprite2D and layer.is_visible_in_tree(): feet=maxf(feet,lowest.call(layer.texture,layer.global_position.y,layer.scale.y))
 return {"rect":rect,"feet":feet}

# The pleasure pillar, the portrait and the capture row keep to their own places in both density columns, for
# both characters, free and restrained: no two meet, the whole picture stands on the floor of its area,
# nothing but the "+" is drawn or takes a drop over it, and it stays there when the capture ends. A capture
# restrains by itself, so the free picture shows only once it is over; the free picture has an empty edge of
# its own below the feet, which is all the soles may differ by.
static func left_column_stands_apart(t) -> void:
 var ui=t.ui;var chosen=ui.selected_character
 var faults=[];var feet={}
 for dpi in [92,405]:
  await set_density(t,dpi)
  for who in ["original","witch"]:
   ui.selected_character=who;ui.restart(42,true,"guard")
   ui.game.state.pressure=50;preload("res://tests/guard_cases.gd").bind(ui.game,ui.game.state.enemies[0],60.0)
   for bound in [false,true]:
    var at=[dpi,who,bound]
    if bound:
     for slot in ["upper_arm","wrist","thigh","ankle"]: ui.game.add_fixture(slot,4,10)
    ui.render();await t.frames()
    var regions=BattleMetrics.left_column(ui.battle_regions,BattleMetrics.COLUMN_TOP)
    var header=ui.find_child("GameHeader",true,false).get_global_rect()
    var picture=portrait_picture(ui)
    var pillar=ui.find_child("HeroOverload",true,false).get_global_rect();var row=ui.find_child("GuardBindTarget",true,false).get_global_rect()
    var art: Rect2=ui.layout.body.get_node("Canvas/EquipmentPortrait").get_global_rect()
    if bool(ui.battle_regions.coarse)!=(dpi==405) or pillar!=regions.pleasure_pillar or row!=regions.column_foot or row.size.y<float(ui.battle_regions.hit): faults.append([at,"places",pillar,row])
    if [pillar,art,row].any(func(rect):return rect.intersects(header)): faults.append([at,"header",header])
    if pillar.intersects(art) or pillar.intersects(row) or art.intersects(row): faults.append([at,"meet",pillar,art,row])
    if not regions.portrait_art.grow(0.5).encloses(picture.rect) or absf(picture.rect.end.y-regions.portrait_art.end.y)>0.5: faults.append([at,"picture",picture.rect,regions.portrait_art])
    var over=ui.layout.find_children("*","Control",true,false).filter(func(node):return node.is_visible_in_tree() and (node is Label or node is BaseButton or node is Range or node is TextureRect) and node.get_global_rect().intersects(picture.rect) and not ui.layout.get_node("MoonlitGallery").is_ancestor_of(node) and not node==ui.layout.body.get_node("Canvas/EquipmentPortrait")).map(func(node):return String(node.name))
    over=over.filter(func(id):return id not in ["BodyPlus","BodyPlusHint"])
    if not over.is_empty(): faults.append([at,"covered",over])
    ui.game.CaptureBind.clear_bind(ui.game);ui.render();await t.frames()
    var after=portrait_picture(ui)
    var changes=who=="original" and not bound
    if (ui.layout.body.get_node("Canvas/EquipmentPortrait").variant<0)!=(changes or who=="witch"): faults.append([at,"base"])
    if ui.find_child("GuardBindTarget",true,false)!=null or ui.find_child("HeroOverload",true,false).get_global_rect()!=pillar or not is_equal_approx(after.rect.end.y,picture.rect.end.y) or (after!=picture and not changes): faults.append([at,"moved without capture",after,picture])
    if absf(after.feet-picture.feet)>6.0: faults.append([at,"feet",after.feet,picture.feet])
    feet[at]=[snappedf(picture.feet,0.1),snappedf(after.feet,0.1)]
    preload("res://tests/guard_cases.gd").bind(ui.game,ui.game.state.enemies[0],60.0)
 t.check(faults.is_empty(),"COLUMN left_column_stands_apart: pillar, portrait and capture row stand apart below the header, the whole picture on one floor line under nothing but the +, also without a capture: "+str(faults)+" feet="+str(feet))
 ui.selected_character=chosen;await set_density(t,0)
 ui.restart(42);await t.frames()

# The pillar stands at every amount and says what the rules say: no liquid and no number at 0, the plain frame
# up to four fifths, the pleasure colour and a pulsing gem above them, the danger colour and a full tube while
# the limit stands passed.
static func pillar_states(t) -> void:
 var ui=t.ui;var still=ui.display_settings.reduced_card_motion
 ui.restart(42);ui.display_settings.reduced_card_motion=false
 var read=func() -> Dictionary:
  var pillar=ui.find_child("HeroOverload",true,false)
  var numbers=["HeroOverloadValue","HeroOverloadMaximum"].map(func(id):var label=pillar.get_node(id);return label.text if label.is_visible_in_tree() else "")
  return {"stands":pillar.is_visible_in_tree() and pillar.get_global_rect()==ui._left_column().pleasure_pillar,"wet":snappedf(pillar.liquid().size.y/PleasurePillar.parts(pillar.size).tube.size.y,0.001),"numbers":numbers,"edge":String(pillar.edge()),"pulse":pillar.is_processing()}
 var faults=[]
 for state in [[0.0,0.0,["",""],"accent.primary",false],[1.0,0.01,["1","/100"],"accent.primary",false],[80.0,0.8,["80","/100"],"accent.primary",false],[81.0,0.81,["81","/100"],"resource.pleasure",true],[80.0,0.8,["80","/100"],"accent.primary",false]]:
  ui.game.state.pressure=state[0];ui.view=ui.game.get_view();ui.present(["resources"]);await t.frames()
  var now=read.call()
  if now!={"stands":true,"wet":state[1],"numbers":state[2],"edge":state[3],"pulse":state[4]}: faults.append([state,now])
 t.check(faults.is_empty(),"PILLAR pillar_states: the pillar stands at 0 without liquid and numbers, is plain at 80 and takes the pleasure colour and its pulse at 81 alone: "+str(faults))
 # The gem is dark at 0, lit in between, and moves only while it pulses; reduced motion keeps it lit.
 var gems=[]
 for state in [[0.0,false],[50.0,false],[81.0,false],[81.0,true]]:
  ui.display_settings.reduced_card_motion=state[1];ui.game.state.pressure=state[0];ui.render();await t.frames()
  var pillar=ui.find_child("HeroOverload",true,false);var first=pillar.gem()
  await t.frames(6)
  gems.append([pillar.gem()!=first,is_equal_approx(pillar.gem().get_luminance(),Palette.color(pillar.edge()).get_luminance())])
 t.check(gems==[[false,false],[false,true],[true,false],[false,true]],"PILLAR pillar_states: the gem is dark at 0, lit at 50, pulses at 81 and stands lit there with reduced motion: "+str(gems))
 ui.display_settings.reduced_card_motion=false
 # Hovering anywhere on it gives the amount and what the rules say about pleasure.
 ui.game.state.pressure=81;ui.render();await t.frames()
 var said=await t.hover_detail(ui.find_child("HeroOverload",true,false))
 t.check(said.contains("快感 81/100") and said.contains("快感达到100立即高潮"),"PILLAR pillar_states: the whole pillar answers a hover with the amount and the rule: "+said)
 # The amount stays and only what the rules say of it changes: the limit standing passed, then settled with
 # a lower stage. The pillar follows both, so it judges neither by the amount.
 var passed=[]
 for said_of_it in [[true,3],[false,2]]:
  ui.view.pressure.overloaded=said_of_it[0];ui.view.pressure.stage=said_of_it[1];ui.present(["resources"]);await t.frames()
  passed.append(read.call())
 t.check(passed[0]=={"stands":true,"wet":1.0,"numbers":["81","/100"],"edge":"state.danger","pulse":false} and passed[1]=={"stands":true,"wet":0.81,"numbers":["81","/100"],"edge":"accent.primary","pulse":false},"PILLAR pillar_states: a passed limit fills the tube in the danger colour over the real remainder until it is settled, and the stage is the one handed in: "+str(passed))
 ui.restart(42);await t.frames()
 t.check(read.call()=={"stands":true,"wet":0.0,"numbers":["",""],"edge":"accent.primary","pulse":false},"PILLAR pillar_states: a new run starts with an empty pillar and no pulse: "+str(read.call()))
 ui.display_settings.reduced_card_motion=still

# A commit that raises pleasure: the numbers state the committed amount at once, the liquid runs there from
# where it stood on the clock of the other numbers, over the top when the limit was passed, and the scale
# never moves. A commit that comes while the liquid is on its way takes it on from there, past a top still
# ahead of it. The posture a real click changes carries the gain; this check moves the presenter by hand.
static func pillar_liquid(t) -> void:
 var ui=t.ui;var still=ui.display_settings.reduced_card_motion
 var pillar=func():return ui.find_child("HeroOverload",true,false)
 var level=func() -> float:return snappedf(pillar.call().level,0.001)
 var number=func() -> String:return pillar.call().get_node("HeroOverloadValue").text+pillar.call().get_node("HeroOverloadMaximum").text
 # [start, gain, relics, reduced motion, committed amount, levels after none, half, one and two lengths]
 for run in [[50.0,23.0,[],false,73.0,[0.5,0.615,0.73,0.73]],[50.0,23.0,[],true,73.0,[0.73,0.73,0.73,0.73]],[95.0,10.0,[],false,5.0,[0.95,0.975,1.0,1.0]],[95.0,10.0,["lewd_silk_bodysuit"],false,50.0,[0.95,0.975,1.0,0.5]]]:
  var presenter=await pillar_page(t,run[0],run[1],run[2],run[3])
  var scale=[PleasurePillar.marks(pillar.call().size),pillar.call().parts(pillar.call().size)]
  var moved=await t.click("posture",{"dest":"sit","wall":false},false)
  var words=number.call();var levels=[level.call()]
  for part in [0.5,0.5,1.0]:
   presenter._process(presenter.duration*part);levels.append(level.call())
  var facts=ui.view.pressure
  t.check(moved and is_equal_approx(facts.value,run[4]) and words==ui.game.number(run[4])+"/"+ui.game.number(facts.maximum) and range(4).all(func(i):return is_equal_approx(levels[i],run[5][i])) and scale==[PleasurePillar.marks(pillar.call().size),pillar.call().parts(pillar.call().size)],"PILLAR pillar_liquid: "+str(run[0])+"+"+str(run[1])+" states the committed amount at once while the liquid runs from the old level, past a limit first to the top, at once with reduced motion: "+str([run,moved,facts.value,words,levels]))
  if not facts.overloaded: continue
  # The tube stays full while the limit stands passed and runs down to the remainder once it is settled.
  var full=[level.call(),String(pillar.call().edge())]
  ui.game.state.pressure_sources=[]
  var ended=await t.click("end")
  for part in 2: presenter._process(presenter.duration)
  t.check(full==[1.0,"state.danger"] and ended and not ui.view.pressure.overloaded and is_equal_approx(pillar.call().level,ui.view.pressure.value/ui.view.pressure.maximum) and pillar.call().level<0.5 and pillar.call().edge()==&"accent.primary","PILLAR pillar_liquid: the tube stays full until the turn is over, then falls to the remainder: "+str([full,ended,ui.view.pressure.value,level.call()]))
 # Two commits, the second after so many half lengths: [start, gain of each, relics, half lengths, amounts
 # committed, levels right before and after the second and then after every half length]. The top is still
 # ahead in the second and the third, where the second commit passes the limit again and the top stays one
 # stop; nearest counterexample, in the last it is behind.
 for run in [[50.0,10.0,[],1,[60.0,70.0],[0.55,0.55,0.625,0.7,0.7,0.7]],[95.0,10.0,["lewd_silk_bodysuit"],1,[50.0,60.0],[0.975,0.975,0.9875,1.0,0.8,0.6]],[95.0,60.0,["lewd_silk_bodysuit"],1,[50.0,50.0],[0.975,0.975,0.9875,1.0,0.75,0.5]],[95.0,10.0,["lewd_silk_bodysuit"],3,[50.0,60.0],[0.75,0.75,0.675,0.6,0.6,0.6]]]:
  var presenter=await pillar_page(t,run[0],run[1],run[2],false)
  var moved=[await t.click("posture",{"dest":"sit","wall":false},false)];var amounts=[ui.view.pressure.value]
  for i in run[3]: presenter._process(presenter.duration*0.5)
  var levels=[pillar.call().level]
  moved.append(await t.click("posture",{"dest":"lie","wall":false},false));amounts.append(ui.view.pressure.value)
  var words=number.call();levels.append(pillar.call().level)
  for i in 4:
   presenter._process(presenter.duration*0.5);levels.append(pillar.call().level)
  t.check(moved==[true,true] and range(2).all(func(i):return is_equal_approx(amounts[i],run[4][i])) and words==ui.game.number(run[4][1])+"/"+ui.game.number(ui.view.pressure.maximum) and range(6).all(func(i):return is_equal_approx(levels[i],run[5][i])),"PILLAR pillar_liquid: a second commit states its amount at once and takes the liquid on from the height it has, past a top still ahead, once: "+str([run,moved,amounts,words,levels]))
 ui.display_settings.reduced_card_motion=still
 ui.restart(42);await t.frames()

# A page with the pillar at `start`, a source that gives `gain` at every change of posture, and the presenter
# of its numbers, which only the check moves.
static func pillar_page(t, start: float, gain: float, relics: Array, reduced: bool) -> Control:
 var ui=t.ui
 ui.restart(42);ui.display_settings.reduced_card_motion=reduced
 ui.game.state.relics=relics.duplicate();ui.game.state.energy=9
 ui.game.state.pressure=start;ui.game.state.pressure_sources=[Pressure.source("pillar","posture",gain/ui.game.get_view().pressure.gain_multiplier)]
 ui.render();await t.frames()
 var presenter=preload("res://ui/resource_feedback.gd").new();presenter.host=ui;ui.add_child(presenter);presenter.set_process(false);ui.resource_feedback=presenter
 return presenter

# Read from the rendered page: the tube's frame takes the character's colour, the liquid keeps the one colour
# of the rules.
static func pillar_palette(t) -> void:
 var ui=t.ui;var chosen=ui.selected_character
 var seen={}
 for who in ["original","witch"]:
  ui.selected_character=who;ui.restart(42);ui.game.state.pressure=40;ui.render();await t.frames(4)
  var pillar=ui.find_child("HeroOverload",true,false)
  var image=t.root.get_texture().get_image()
  var to_page: Transform2D=pillar.get_viewport().get_final_transform()*pillar.get_global_transform_with_canvas()
  var tube: Rect2=PleasurePillar.parts(pillar.size).tube
  var wet: Rect2=pillar.liquid()
  var pixel=func(point: Vector2) -> Color:return image.get_pixelv(Vector2i(to_page*point))
  seen[who]=[pixel.call(Vector2(tube.position.x,tube.position.y+20)),pixel.call(wet.get_center())]
  var near=func(a: Color, b: Color) -> bool:return absf(a.r-b.r)<0.03 and absf(a.g-b.g)<0.03 and absf(a.b-b.b)<0.03
  var table=Palette.palette(StringName(who))
  t.check(near.call(seen[who][0],table[&"accent.primary"]) and near.call(seen[who][1],table[&"resource.pleasure"]),"PILLAR pillar_palette "+who+": the drawn frame has the character's colour and the liquid the pleasure colour: "+str(seen[who]))
 t.check(Palette.palette(&"original")[&"accent.primary"]!=Palette.palette(&"witch")[&"accent.primary"] and Palette.palette(&"original")[&"resource.pleasure"]==Palette.palette(&"witch")[&"resource.pleasure"],"PILLAR pillar_palette: the two characters differ in the frame and share the liquid")
 ui.selected_character=chosen;ui.restart(42);await t.frames()
