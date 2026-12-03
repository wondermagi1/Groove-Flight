extends "res://tests/v65_expedition_review.gd"

func verify_clock() -> void:
	start("mars")
	var timing=game.expedition.timing
	game.music.timeline=10.
	game.mission.patrols.markers.append(game.mission.beacon)
	game._sample_expedition()
	game.music.timeline=18.
	game._sample_expedition()
	game.run_shop_seconds=23.
	game.expedition.boss_site=game.player+Vector2(0.,-520.)
	game.check_wave()
	game.music.timeline=24.
	game._sample_expedition()
	# Exercise the actual local export using this test's isolated user directory.
	game.test_mode=false
	game.simulation_only=false
	game._record_expedition("defeat")
	game.test_mode=true
	game.simulation_only=true
	var result=timing.summary(game.run_shop_seconds)
	check(result.objective==8. and result.transit==10. and result.shop==23. and result.flagship==6. and result.total==47.,"Four categories add up to the total without double-counting shopping")
	check(result.events.any(func(event):return event.event=="flagship_enter"),"Entering the flagship writes a timeline marker")
	var stored=JSON.parse_string(FileAccess.get_file_as_string("user://expedition_reports/mars.json"))
	check(stored is Dictionary and stored.timing.total==47. and stored.timing.outcome=="defeat","A recent run is available as a local JSON report")
	game.music.timeline=30.
	game._sample_expedition()
	check(timing.summary(23.).total==47.,"A settled report no longer accumulates combat time")
	start("saturn")
	check(timing.outcome.is_empty() and timing.summary(0.).total==0. and timing.events.size()==1,"A new expedition starts a clean report")

func verify_gate() -> void:
	start("saturn")
	var m=game.mission
	var entry=m.gate_entrance(game)
	game.player=entry+Vector2(600.,0.)
	var far=game.spawn_enemy("mote",entry+Vector2(85.,0.))
	game.hurt_enemy(far,400.,"pulse")
	check(m.capture==0.,"An out-of-ring attacker kill cannot rush calibration")
	game.player=entry
	for index in range(20):
		var enemy=game.spawn_enemy("mote",entry+Vector2(90.,0.))
		game.hurt_enemy(enemy,400.,"pulse")
	var assist=m.gate_seconds()*game.BALANCE.SATURN_KILL_CREDIT_LIMIT
	check(is_equal_approx(m.capture,assist) and is_equal_approx(m.gate_assist,assist),"Defending the entrance advances calibration but cannot skip over 40 percent")
	ticks(m.gate_seconds()-assist+.1)
	var axis=m.gate_axis(game)
	game.player=m.beacon+axis*90.
	check(m.objective_position(game)==entry,"A pilot on the exit side is guided back to the entrance")
	game.player=m.beacon-axis*90.;ticks(.05)
	game.player=m.beacon+axis*90.;ticks(.05)
	finish_outer_minute()
	check(m.done==1 and m.gate_assist==0.,"A valid gate passage grants one sector and resets the assist")

func verify_mars() -> void:
	start("mars")
	var m=game.mission
	var patrol=m.patrols
	var plan={"rect":Rect2(-25.,-620.,50.,60.),"deployment":{"swept":Rect2(-25.,-620.,50.,60.)}}
	check(game.ARRIVAL.player_safe(game,plan),"Ordinary formation can claim a clear space")
	patrol.markers.append(Vector2(0.,-500.))
	check(not game.ARRIVAL.player_safe(game,plan),"An elite entry reserves clearance against a new formation")
	patrol.markers.clear()
	m.done=1
	patrol.group=1
	game.player=m.beacon+Vector2(0.,1360.)
	ticks(1.9)
	check(patrol.fighters.size()==2,"Second batch follows the local engagement without forcing a return to the original waypoint")
	if patrol.fighters.size()!=2:return
	var interceptor=patrol.fighters[0]
	var cannon=patrol.fighters[1]
	game.music.timeline=interceptor.patrol_next
	game.update_enemies(.016)
	var dash: Dictionary=interceptor.patrol_attack
	if dash.is_empty():
		check(false,"Interceptor locks on in the expected range")
		return
	game.music.timeline=cannon.patrol_next
	game.update_enemies(.016)
	check(cannon.patrol_attack.is_empty(),"A cannon boat cannot wind up while its partner is committed")
	game.music.timeline=float(dash.end)+.05
	game.update_enemies(.016)
	game.music.timeline+=.51
	game.update_enemies(.016)
	check(not cannon.patrol_attack.is_empty(),"The cannon attacks after the safe stagger")
	check(is_equal_approx(float(interceptor.patrol_exposed_until)-float(interceptor.patrol_released_at),1.65),"Second-area exposure follows the profile")
	facts.mars_attack_types=[dash.dash,cannon.patrol_attack.get("dash",true)]

func measure_ammo(accuracy: float) -> Dictionary:
	start("mars")
	var dummy=game.spawn_enemy("mote",Vector2(0.,-425.))
	dummy.hp=100000.;dummy.max_hp=dummy.hp;dummy.speed=0.
	var score=game.rhythm.score
	var base=maxf(.5,accuracy*accuracy)
	for tick in range(1,241):
		game.music.timeline=tick*.05
		score.advance(game.music.timeline)
		score.ratio=base
		game.rhythm_tick()
		game.flush_triggers()
		game.rebuild_spatial()
		game.energy_weapons.step(game,game.music.timeline)
		game.update_bullets(.05)
	var projectiles=0
	for shot in game.fire_log:projectiles+=int(shot.count)
	return {"accuracy_model":accuracy,"ammo":base,"projectiles":projectiles,"damage":snappedf(dummy.max_hp-dummy.hp,.01)}

func capture_mars() -> void:
	start("mars")
	game.player=game.mission.beacon+Vector2(0.,410.)
	ticks(1.9)
	if game.mission.patrols.fighters.is_empty():return
	var fighter=game.mission.patrols.fighters[0]
	game.player=Vector2(fighter.at)+Vector2(-24.,420.)
	game.music.timeline=fighter.patrol_next
	game.update_enemies(.016)
	var attack: Dictionary=fighter.patrol_attack
	if attack.is_empty():return
	game.music.timeline+=.38
	game.camera.position=game.player.lerp(fighter.at,.5)
	game.camera.reset_smoothing()
	game.camera.force_update_scroll()
	game.simulation_only=false;game.ui.root_control.show();game.ui.refresh()
	await capture_frame("mars-windup")
	game.music.timeline=float(attack.end)+.06
	game.player+=Vector2(250.,0.)
	game.update_enemies(.016)
	game.camera.position=game.player.lerp(fighter.at,.5)
	game.camera.reset_smoothing()
	game.camera.force_update_scroll()
	await capture_frame("mars-exposed")
	game.hurt_enemy(fighter,float(fighter.hp)*2.,"pulse")
	elapsed=float(game.music.timeline)
	ticks(3.)
	if game.mission.patrols.fighters.is_empty():return
	fighter=game.mission.patrols.fighters[0]
	game.player=Vector2(fighter.at)+Vector2(-80.,420.)
	game.music.timeline=fighter.patrol_next
	game.update_enemies(.016)
	game.music.timeline+=.35
	game.camera.position=game.player.lerp(fighter.at,.5)
	game.camera.reset_smoothing()
	game.camera.force_update_scroll()
	await capture_frame("mars-fan")

func measure_render() -> void:
	# Renderer-only repeatable comparison, not a campaign frame-rate test.
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	start("mars")
	game.player=Vector2.ZERO
	game.camera.position=game.player
	game.camera.reset_smoothing()
	game.camera.force_update_scroll()
	game.simulation_only=false
	for index in range(180):
		var pos=Vector2(float(index%20)*54.-513.,floorf(index/20.)*45.-460.)
		game.spawn_enemy("mote",pos)
	for i in range(450):
		var at=Vector2(float(i%30)*41.-600.,floorf(i/30.)*31.-360.)
		game.shot(at,Vector2.UP.rotated(.26),450.,8.,Color("9feee5"),"pulse",2.,0)
	facts.render_ms={}
	for reduced in [false,true]:
		game.fx.reduced=reduced
		game.settings.reduced_fx=reduced
		for i in range(12):
			game.queue_redraw()
			await RenderingServer.frame_post_draw
		var samples: Array[float]=[]
		var previous=Time.get_ticks_usec()
		for i in range(70):
			game.queue_redraw()
			await RenderingServer.frame_post_draw
			var now=Time.get_ticks_usec()
			samples.append((now-previous)/1000.)
			previous=now
		samples.sort()
		facts.render_ms["reduced" if reduced else "normal"]={"p95":snappedf(samples[66],.01),"p99":snappedf(samples[69],.01)}
	check(game.enemies.size()==180 and game.bullets.size()==450,"Both render modes share one dense fixture")
	facts.render_fixture={"enemies":game.enemies.size(),"projectiles":game.bullets.size(),"frames_per_mode":70}

func capture_frame(name: String) -> void:
	game.queue_redraw()
	await frames(5)
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://work/v82-%s.png"%name)==OK,"Captured "+name)

func run() -> void:
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	root.size=Vector2i(1280,720);root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false);game.set_physics_process(false);game.fx.set_process(false)
	game.is_preview=false;game.bind_input();game.settings.master=0.;game.apply_audio()
	verify_clock()
	verify_gate()
	verify_mars()
	var low=measure_ammo(.50)
	var medium=measure_ammo(.80)
	var high=measure_ammo(.95)
	check(low.projectiles<medium.projectiles and medium.projectiles<high.projectiles,"The same arsenal launches progressively denser volleys")
	check(low.damage<medium.damage and medium.damage<high.damage,"Real hit damage rises under the same trajectory and rhythm-output model")
	facts.ammo=[low,medium,high]
	if DisplayServer.get_name()!="headless":
		await capture_mars()
		await measure_render()
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null;game.queue_free()
	await create_timer(.5).timeout
	print("V82_PLAYABILITY ",JSON.stringify({"checks":checks,"facts":facts,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
