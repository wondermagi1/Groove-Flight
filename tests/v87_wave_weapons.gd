extends "res://tests/v85_arsenal_expansion.gd"

const V87_IDS=["silk_wave","corona_fault"]

func verify_wave_catalogue() -> void:
	var active_ids=game.C.playable_weapons().map(func(row):return row.id)
	check(V87_IDS.all(func(id):return id in active_ids),"Both original wave weapons are active and selectable")
	var rng=RandomNumberGenerator.new();rng.seed=87
	for planet in [0,-1]:
		var seen={}
		for i in range(70):
			var offers=game.loadout.make_shop(rng,2,[],3,3,1.,"",planet)
			for offer in offers.slice(0,3):
				if offer.id in V87_IDS:seen[offer.id]=true
		check(seen.size()==2,"Both waves can be purchased in this shop mode")
	for id in V87_IDS:
		var row=game.C.item(id)
		var low=measure_salvo(id,.50)
		var full=measure_salvo(id,1.)
		var top=measure_salvo(id,1.20)
		check(low.count==floori(full.count*.50) and top.count==floori(full.count*1.20),"Wave quantities follow the rhythm resource budget: "+id)
		check(low.deadline==full.deadline and full.deadline==top.deadline,"Wave timing is not altered by accuracy: "+id)
		check(game.C.GROWTH.calculate(row,{row.attr:1000}).count==row.volley_cap and game.rhythm_voices.play_log.is_empty(),"Wave cap and silent fire: "+id)
		facts[id]={"salvos":[low.count,full.count,top.count],"class":row.visual_class,"cap":row.volley_cap}

func fire_one(id: String) -> Dictionary:
	var uid=combat_fixture(id)
	var trigger=game.loadout.item_stats(uid,8);trigger.crit_chance=0.
	trigger.count=1;trigger.rhythm_count_scaled=true
	game.fire_weapon(trigger)
	return game.bullets[0]

func verify_swept_front(id: String) -> void:
	var packet=fire_one(id)
	for i in range(24):game.update_bullets(.016)
	var front: PackedVector2Array=packet.wave_front
	var axis=Vector2(packet.v).normalized()
	var side=axis.orthogonal()
	var flank_point=front[1]+axis*58.
	var spatially_far=packet.at+axis*58.+side*370.
	var target=target_at(flank_point-game.player,200.)
	var missed=target_at(spatially_far-game.player,200.)
	check(absf((flank_point-Vector2(packet.at)).dot(side))>34.,"Aim beyond the centerline of the new form: "+id)
	check(target.hp==200.,"Cast does not hit a future point immediately: "+id)
	for i in range(13):
		game.rebuild_spatial()
		game.update_bullets(.016)
	check(target.hp<200. and packet.hit.size()==1,"Moving wave edge hits a hull once: "+id)
	check(missed.hp==200.,"Empty space beyond the wave stays safe: "+id)
	check(packet.wave_history.size()>=2 and packet.wave_history[-1]!=packet.wave_front,"Wave leaves actual sampled edges behind its current front: "+id)

func verify_retirement(id: String) -> void:
	var packet=fire_one(id)
	packet.range_limit=190.
	for i in range(60):
		if packet.retiring:break
		game.update_bullets(.016)
	check(packet.retiring and is_equal_approx(float(packet.travelled),190.),"Wave stops its sweep at exact travel limit: "+id)
	var at_limit: PackedVector2Array=packet.wave_front
	var target=target_at(Vector2(packet.at)-game.player+Vector2(packet.v).normalized()*48.,200.)
	game.rebuild_spatial()
	for i in range(40):game.update_bullets(.016)
	var shrinking: PackedVector2Array=packet.wave_front
	check(shrinking[0].distance_to(shrinking[-1])<at_limit[0].distance_to(at_limit[-1])*.80,"Visible contour contracts only during retirement: "+id)
	check(target.hp==200.,"Visible retirement is harmless: "+id)
	for i in range(65):game.update_bullets(.016)
	check(game.bullets.is_empty(),"Wave completely retires: "+id)

func verify_batches() -> void:
	var region=Rect2(-3000.,-3000.,6000.,6000.)
	for id in V87_IDS:
		var uid=combat_fixture(id)
		game.fire_weapon(game.loadout.item_stats(uid,8))
		check(game.bullets[0].launch_delay==0. and float(game.bullets[1].launch_delay)>0.,"First front is immediate and subsequent fronts deploy independently: "+id)
		check(not is_equal_approx(float(game.bullets[0].flight_mass),float(game.bullets[1].flight_mass)),"Independent wave inertia: "+id)
		if id=="corona_fault":
			var a: Dictionary=game.bullets[0];var b: Dictionary=game.bullets[1]
			var opening=absf(angle_difference(float(a.wave_heading),float(b.wave_heading)))
			check(opening>float(a.wave_span)+float(b.wave_span),"Neighboring corona arcs have real gaps at birth")
		for i in range(36):game.update_bullets(.016)
		var layer=game.weapon_renderer
		layer.update_projectiles(game.bullets,region,false)
		var front_segments=game.bullets.size()*(game.WAVES.FRONT_POINTS-1)
		check(layer.wave_batch.active_count>front_segments and layer.counts.all(func(value):return int(value)==0),"Wave fronts and their echoes use the dedicated non-pellet batch: "+id)
		layer.update_projectiles(game.bullets,region,true)
		check(layer.wave_batch.active_count==front_segments,"Reduced effects retains every damaging front: "+id)

func capture_wave(id: String) -> void:
	var uid=combat_fixture(id)
	game.simulation_only=false
	game.settings.reduced_fx=false
	game.ui.root_control.hide()
	game.player=Vector2.ZERO
	game.camera.position=Vector2.ZERO
	game.facing=Vector2.UP
	var trigger=game.loadout.item_stats(uid,8)
	trigger.count=10 if id=="silk_wave" else 12
	game.fire_weapon(trigger)
	for i in range(36):game.update_bullets(.016)
	game.queue_redraw()
	await frames(4)
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://work/v87-%s.png"%id)==OK,"Captured production shader "+id)

func run() -> void:
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	root.size=Vector2i(1280,720);root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false);game.set_physics_process(false);game.fx.set_process(false)
	game.is_preview=false;game.settings.master=0.;game.apply_audio()
	start("mercury");verify_wave_catalogue()
	for id in V87_IDS:
		verify_swept_front(id);verify_retirement(id)
	verify_batches()
	if DisplayServer.get_name()!="headless":
		for id in V87_IDS:await capture_wave(id)
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null;game.queue_free()
	await create_timer(.5).timeout
	print("V87_WAVE_WEAPONS ",JSON.stringify({"checks":checks,"facts":facts,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
