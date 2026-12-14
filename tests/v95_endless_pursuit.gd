extends "res://tests/v65_expedition_review.gd"

func place_player(at: Vector2) -> void:
	game.player=at
	game.camera.position=at
	game.camera.reset_smoothing()
	game.camera.force_update_scroll()

func begin(index: int=1) -> void:
	game.simulation_only=true
	game.endless_order.assign(["mercury"])
	game.start_run(95,"",false,true)
	game.standard_music.stop()
	game.planet_music.stop()
	if index>1:
		game.wave=index-1
		game.begin_wave()
	game.invulnerable=100.
	place_player(Vector2.ZERO)

# Run an unarmed wave to isolate how many pursuers actually enter play.
func measure(index: int,origin: Vector2,velocity: Vector2) -> Dictionary:
	begin(index)
	var serial=0
	var duration: float=game.wave_profile().seconds
	var closest=INF
	var active=0
	var arrivals=0
	var max_wait=0.
	var last=0.
	var unsafe=false
	var min_separation=INF
	for i in ceili(duration*20.):
		var time=i*.05
		game.music.timeline=time
		place_player(origin+velocity*time)
		while serial*game.LOADOUT.SEQUENCE_STEP_SECONDS<=time:
			game.spawn_for_step(serial)
			serial+=1
		var count=int(game.spawned)
		game.update_spawn_telegraphs()
		if game.spawned>count:
			max_wait=maxf(max_wait,time-last)
			last=time
			arrivals+=1
		game.update_enemies(.05)
		var nearest=INF
		for enemy in game.enemies:
			if not game.SWARM.is_ordinary(enemy):continue
			var distance=Vector2(enemy.at).distance_to(game.player)
			if enemy.born==time and distance<game.ARRIVAL.PLAYER_CLEARANCE:unsafe=true
			nearest=minf(nearest,distance)
			if i%5==2:
				for other in game.enemies:
					if other.uid>=enemy.uid:break
					if not game.SWARM.is_ordinary(other):continue
					min_separation=minf(min_separation,enemy.at.distance_to(other.at)-enemy.radius-other.radius)
		closest=minf(closest,nearest)
		if nearest<600.:active+=1
	check(not unsafe and min_separation>=-.05,"Safe arrivals and separate hulls at "+str(origin))
	check(game.spawned==game.wave_profile().budget and arrivals>=6,"No missing or extra arrivals at "+str(origin))
	check(maxf(max_wait,duration-last)<5. and active*.05>8.,"No empty wave or long gap at "+str(origin))
	return {"spawned":game.spawned,"groups":arrivals,"near_seconds":active*.05,"closest":roundi(closest) if closest<INF else -1,"largest_gap":maxf(max_wait,duration-last),"unsafe":unsafe,"gap":snappedf(min_separation,.01)}

func verify_turn() -> void:
	begin()
	var pursuit=game.endless_pursuit
	game.spawn_wave_group(9,"battalion_grid")
	check(game.enemies.is_empty() and game.spawn_telegraphs.size()==1,"Forecast before appearance")
	var first=game.spawn_telegraphs[0]
	place_player(first.center)
	game.music.timeline=first.deadline
	game.update_spawn_telegraphs()
	check(game.enemies.is_empty() and game.spawn_telegraphs.size()==1 and game.spawn_telegraphs[0].deadline>game.music.timeline,"Moving inside the warning forces a fresh warning")
	game.music.timeline=game.spawn_telegraphs[0].deadline
	game.update_spawn_telegraphs()
	check(game.enemies.size()==9,"The replacement arrives once")
	var pos=game.player
	pursuit.start_wave(game)
	var before: Vector2=game.enemies[0].at
	for i in range(1,5):
		game.music.timeline+=.25
		place_player(pos+Vector2(100.*i,0.))
		game.update_enemies(.25)
	check(pursuit.velocity.x>300. and game.enemies[0].at!=before,"Direct pursuit uses measured motion")
	game.music.timeline+=.25
	place_player(pos+Vector2(300.,0.))
	game.update_enemies(.25)
	check(pursuit.velocity.x<0.,"Reversal updates lead within the next planning step")
	var point=game.enemies[0].at
	game.music.timeline+=.05
	game.update_enemies(.05)
	check(point.distance_to(game.enemies[0].at)<30.,"No jump when the player turns")
	start("mercury")
	check(game.endless_events.id=="" and not game.endless_run,"Reset to independent expedition rules")

func run() -> void:
	root.size=Vector2i(1280,720);root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false);game.set_physics_process(false);game.fx.set_process(false)
	game.is_preview=false;game.bind_input();game.settings.master=0.;game.apply_audio()
	facts.stationary=measure(1,Vector2.ZERO,Vector2.ZERO)
	facts.north=measure(1,Vector2(0.,-6080.),Vector2.ZERO)
	facts.moving=measure(1,Vector2(-5000.,0.),Vector2(400.,0.))
	facts.radial=measure(4,Vector2(-5000.,0.),Vector2(360.,0.))
	facts.corner=measure(1,Vector2(6080.,-6080.),Vector2.ZERO)
	facts.native=game.SWARM.native_available()
	if facts.native:
		game.SWARM.use_native=false
		var fallback=measure(1,Vector2(-5000.,0.),Vector2(400.,0.))
		game.SWARM.use_native=true
		check(fallback.spawned==facts.moving.spawned and fallback.groups==facts.moving.groups and absf(fallback.near_seconds-facts.moving.near_seconds)<.1,"Native and script pursuit agree on arrivals and contact time")
	verify_turn()
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null;game.queue_free()
	await create_timer(.5).timeout
	print("V95_ENDLESS_PURSUIT ",JSON.stringify({"checks":checks,"facts":facts,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
