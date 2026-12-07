extends "res://tests/v65_expedition_review.gd"

const OPENINGS=["saturn","uranus","neptune"]

func verify_room_to_move() -> void:
	start("neptune")
	var mission=game.mission
	var center: Vector2=mission.beacon
	game.player=center+Vector2(270.,0.)
	ticks(1.)
	check(mission.capture>.9 and is_finite(mission.active_deadline()),"Scanning and the stage clock start within the expanded outer half")
	for i in range(80):
		game.player=center+Vector2.from_angle(float(i)*.13)*270.
		ticks(.05)
	check(mission.capture>4.9,"The pilot can keep scanning while circling the beacon")
	var captured=float(mission.capture)
	game.player=center+Vector2(310.,0.)
	ticks(1.)
	check(is_equal_approx(mission.capture,captured),"Leaving the drawn radius preserves progress and pauses scanning")
	game.player=center+Vector2(270.,0.)
	ticks(26.)
	check(mission.objective_secured and mission.done==0,"The stage keeps its thirty-second scan and sixty-second window")
	finish_outer_minute()
	check(mission.role()=="escort" and game.expedition.docks.size()==1,"The single supply dock leads to the next task")

func verify_first_formation(id: String,hard: bool) -> void:
	game.settings.difficulty=1 if hard else 0
	start(id)
	game.player=game.mission.objective_position(game)
	game.camera.position=game.player
	game.camera.reset_smoothing()
	game.camera.force_update_scroll()
	ticks(2.)
	var now=float(game.music.timeline)
	var route=game.expedition
	var profile: Dictionary=game.BALANCE.OUTER_OPENING[id]
	route.advance_incursion(game)
	check(game.spawn_telegraphs.size()==1,"A first warning is available at the intended range for "+id)
	if game.spawn_telegraphs.is_empty():return
	var plan: Dictionary=game.spawn_telegraphs[0]
	var swept: Rect2=plan.deployment.swept
	var zone: Dictionary=plan.opening_zone
	var closest=Vector2(game.player).clamp(swept.position,swept.end)
	var objective_edge=Vector2(zone.center).clamp(swept.position,swept.end)
	check(int(plan.count)==int(profile.batch)+int(hard) and is_equal_approx(route.next_incursion-now,float(profile.interval)),"Opening wave is smaller and spaced out for "+id)
	check(closest.distance_to(game.player)>=float(profile.birth_gap)-.01,"The full deployment hull starts clear of the player for "+id)
	check(objective_edge.distance_to(zone.center)>=float(zone.radius)+game.ARRIVAL.OPENING_OBJECTIVE_MARGIN,"The full deployment clears the mission area for "+id)
	var before=game.player
	game.player=plan.center
	game.music.timeline=plan.deadline
	game.update_spawn_telegraphs()
	check(game.enemies.is_empty(),"A player crossing a warning cancels the original birth for "+id)
	for warning in game.spawn_telegraphs:
		check(warning.deadline>=game.music.timeline+game.ARRIVAL.WARNING_SECONDS-.001 and game.ARRIVAL.player_safe(game,warning),"Replacement warns again and respects opening gaps")
	game.player=before
	game.spawn_telegraphs.clear()
	for i in range(int(profile.cap)+(4 if hard else 0)):
		game.spawn_enemy("mote",Vector2(4200.,-3500.)+Vector2(float(i)*60.,0.))
	game.music.timeline=now+float(profile.interval)+.1
	route.advance_incursion(game)
	check(game.spawn_telegraphs.is_empty(),"Enemies outside the view still count toward the early cap")
	game.enemies.clear();game.by_id.clear()
	game.music.timeline=now+49.
	route.advance_incursion(game)
	check(not game.spawn_telegraphs.is_empty() and game.spawn_telegraphs[0].count>plan.count,"Formations grow again near the end of the stage for "+id)

func verify_earlier_rings() -> void:
	game.settings.difficulty=0
	start("saturn")
	var mission=game.mission
	game.player=mission.gate_entrance(game)+Vector2(270.,0.)
	ticks(1.)
	check(mission.capture>.9 and mission.gate_scan_radius()==315.,"Saturn first calibration works beyond the old boundary")
	mission.done=1
	check(mission.gate_scan_radius()==mission.GATE_SCAN_RADIUS,"Later gates retain their existing calibrated approach")
	start("uranus")
	game.player=mission.resonance_position(game,0)+Vector2(225.,0.)
	game.rhythm.hits+=1
	ticks(.05)
	check(mission.resonance==1,"Uranus opening recognizes a hit near the new outer edge")
	var separation: float=mission.resonance_position(game,0).distance_to(mission.resonance_position(game,1))
	check(separation>mission.plate_radius()*2.,"Both resonators have distinct circles")
	mission.done=1
	check(mission.plate_radius()==mission.PLATE_RADIUS,"Later resonance zones retain their configured size")

func capture_neptune() -> void:
	start("neptune")
	game.player=game.mission.beacon+Vector2(190.,170.)
	game.camera.position=game.player
	game.camera.reset_smoothing()
	game.camera.force_update_scroll()
	ticks(2.)
	game.expedition.advance_incursion(game)
	game.invulnerable=20.
	for frame in range(130):
		ticks(.05)
		game.update_spawn_telegraphs()
		game.update_enemies(.05)
	game.expedition.advance_incursion(game)
	game.rhythm.forecast(game.loadout,elapsed,elapsed)
	game.background.set_shader_parameter("world_position",game.player)
	game.ui.root_control.show()
	game.simulation_only=false
	game.ui.refresh()
	game.queue_redraw()
	await frames(5)
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://work/v92-3-neptune.png")==OK,"Capture the widened scanner in combat")

func run() -> void:
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	root.size=Vector2i(1600,900);root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false);game.set_physics_process(false);game.fx.set_process(false)
	game.is_preview=false;game.bind_input();game.settings.master=0.;game.apply_audio()
	verify_room_to_move()
	for id in OPENINGS:
		verify_first_formation(id,false)
	verify_first_formation("neptune",true)
	verify_earlier_rings()
	if DisplayServer.get_name()!="headless":await capture_neptune()
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null;game.queue_free()
	await frames(6)
	await create_timer(.5).timeout
	print("V92_3_OPENING ",JSON.stringify({"checks":checks,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
