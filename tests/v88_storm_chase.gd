extends "res://tests/v65_expedition_review.gd"

func verify_closing_distance() -> void:
	start("jupiter")
	solve_sector()
	var chase=game.mission.storm
	var distance=float(chase.pads[0])
	game.player=chase.curve.sample_baked(distance)
	game.mission.last_player=game.player
	ticks(.05)
	var initial=chase.traveled-distance
	for step in range(54):
		var speed=game.move_speed*chase.BOOST
		distance+=speed*.05
		game.player=chase.curve.sample_baked(distance)
		ticks(.05)
	var remaining=chase.traveled-distance
	check(initial>1000. and remaining<initial*.45 and elapsed<chase.boost_until,"A boosted pilot following the route rapidly closes the escape lead")
	facts.gap_before=roundi(initial)
	facts.gap_after=roundi(remaining)

func verify_starter_fire() -> void:
	start("jupiter")
	intercept_storm_guards()
	var begin=elapsed
	var serial=floori(begin/game.LOADOUT.SEQUENCE_STEP_SECONDS)
	var beats={}
	var origin: Vector2=game.mission.beacon
	while game.mission.done==0 and game.state=="combat" and elapsed<begin+game.mission.STORM.LIMIT+.1:
		ticks(.05)
		game.player=origin+Vector2.UP.rotated((elapsed-begin)*.65)*420.
		game.update_enemies(.05)
		game.rebuild_spatial()
		var current=floori(elapsed/game.LOADOUT.SEQUENCE_STEP_SECONDS)
		while serial<current:
			serial+=1
			for trigger in game.loadout.advance_step(serial%8,serial,beats):
				if trigger.family=="support" or bool(trigger.get("cadence_light",false)):continue
				trigger.rhythm_authorized=true
				trigger.rhythm_scored_auto=true
				trigger.rhythm_track=int(trigger.track)
				trigger.rhythm_ratio=.75
				trigger.deadline=elapsed
				game.dispatch_trigger(trigger)
		game.update_bullets(.05)
	check(game.mission.done==1,"Starter volleys at 75% ammo can defeat the first escort group on time")
	facts.first_screen_seconds=snappedf(elapsed-begin,.05)

func verify_blocked_deployment() -> void:
	start("jupiter")
	reach_storm_intercept()
	var chase=game.mission.storm
	game.player=chase.markers[0]
	ticks(1.3)
	var deadline: float=chase.deadline
	check(chase.phase==chase.Phase.DEFENSE and chase.guards.size()<chase.GUARDS[0],"Obstructed warning spots remain empty as the first enemies enter")
	for guard in chase.guards:
		check(game.player.distance_to(guard.at)>=chase.PLAYER_CLEARANCE,"Deployment preserves player clearance")
	game.player=chase.intercept+Vector2(0.,-650.)
	ticks(3.)
	check(chase_has_full_deployment() and chase.deadline==deadline,"Delayed enemies join without restarting the active minute")

func frame_at(point: Vector2,id: String) -> void:
	if DisplayServer.get_name()=="headless":return
	game.simulation_only=false
	game.camera.position=point
	game.camera.reset_smoothing()
	game.camera.force_update_scroll()
	game.background.set_shader_parameter("world_position",point)
	game.ui.root_control.show()
	game.ui.refresh()
	game.queue_redraw()
	await frames(4)
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://work/v89-"+id+".png")==OK,"Native combat screenshot / "+id)
	game.simulation_only=true

func run() -> void:
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	root.size=Vector2i(1280,720)
	root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false);game.set_physics_process(false);game.fx.set_process(false)
	game.is_preview=false;game.bind_input();game.settings.master=0.;game.apply_audio()
	start("jupiter")
	var chase=game.mission.storm
	var route=game.expedition
	check(game.field().size==Vector2(26400,24800),"Expanded bounds are active in a campaign")
	game.player=route.charted_dock(0)
	check(not game.open_expedition_dock(),"Charted berth locked on arrival before completing objective")
	game.player=Vector2.ZERO
	game.mission.last_player=game.player
	var first=chase.objective(game.player)
	var axis=chase.heading
	game.mission.last_player=first-axis*155.
	game.player=first+axis*155.
	ticks(.05)
	check(chase.passed==1 and chase.boost_until>elapsed+3.,"Fast crossing registers even when both ends miss the pad")
	Input.action_press("right")
	var prev: Vector2=game.player
	game._physics_process(.05)
	var boosted: float=game.player.distance_to(prev)
	ticks(3.5)
	prev=game.player
	game._physics_process(.05)
	Input.action_release("right")
	check(is_equal_approx(boosted/game.player.distance_to(prev),chase.BOOST),"Actual controllable speed increases by 2.35 and expires")
	start("jupiter")
	chase=game.mission.storm
	check(chase.passed==0 and chase.boost_until<0.,"New run clears acceleration and objective state")
	game.player=chase.objective(game.player)
	await frame_at(chase.ship.lerp(game.player,.6),"flagship")
	for stage in range(3):
		check(chase.pads.size()==3+stage and game.field().has_point(route.charted_dock(stage)),"Ordered pads and authored berth / "+str(stage))
		game.player=chase.curve.sample_baked(chase.pads[-1])
		game.mission.last_player=game.player
		ticks(.05)
		check(chase.passed==0,"Entering a future pad cannot skip earlier gates")
		reach_storm_intercept()
		var anchor: Vector2=chase.intercept
		var warning_start=elapsed
		check(chase.phase==chase.Phase.WARNING and is_inf(chase.deadline),"Approach launches the escape before the timer runs")
		var early=game.spawn_enemy("mote",game.player+Vector2(145.,0.))
		game.hurt_enemy(early,float(early.hp)+1.,"pulse")
		ticks(.35)
		check(chase.ship.distance_to(anchor)>400. and chase.defeated==0,"Flagship pulls away before enemy entry; early kills are excluded")
		if stage==0:await frame_at(anchor.lerp(chase.ship,.55),"departure")
		for i in range(120):
			if chase_has_full_deployment():break
			ticks(.05)
		if chase.guards.is_empty():break
		check(absf(chase.deadline-elapsed-60.)<.001 and elapsed-warning_start>=1.25,"A full minute starts after the first deployment / "+str(stage))
		var elite=game.spawn_enemy("elite",game.player+Vector2(190.,0.))
		game.hurt_enemy(elite,float(elite.hp)+1.,"pulse")
		check(chase.defeated==0,"Elite kills do not advance the ordinary aircraft quota")
		var stray=game.spawn_enemy("mote",game.player+Vector2(220.,15.))
		game.hurt_enemy(stray,float(stray.hp)+10.,"pulse")
		check(chase.defeated==1,"Unmarked ordinary aircraft count / "+str(stage))
		if stage==1:
			var seen={}
			for guard in chase.guards:
				chase.steer_guard(guard,chase.ship+chase.heading*960.,elapsed)
				if guard.has("mission_target"):seen[signf(guard.storm_side)]=true
			check(seen.has(-1.) and seen.has(1.),"Two flanks converge on different approach points")
		if stage==0:await frame_at(anchor+Vector2(0,-75.),"guards")
		var quota=int(chase.QUOTAS[stage])
		for i in range(quota-2):
			var guard=chase.guards[i]
			game.hurt_enemy(guard,float(guard.hp)+1.,"pulse")
		ticks(.05)
		check(game.mission.done==stage and chase.defeated==quota-1 and route.docks.size()==stage,"Supply stays locked until the quota")
		var last=chase.guards[quota-2]
		var survivor=chase.guards[-1]
		if stage==2:
			ticks(.3)
			check(is_equal_approx(last.speed,last.storm_cruise*1.32),"Breaking the inner screen accelerates the final survivors")
		ticks(1.0)
		var departed_ship: Vector2=chase.ship
		game.hurt_enemy(last,float(last.hp)+1.,"pulse")
		ticks(.05)
		finish_outer_minute()
		check(game.mission.done==stage+1 and route.docks.size()==stage+1,"Exactly one supply and sector awarded")
		check(survivor.hp>0. and not survivor.has("storm_guard"),"Meeting the quota releases remaining enemies to ordinary pursuit")
		if stage<2:
			check(chase.ship.distance_to(departed_ship)<.01 and chase.traveled>=chase.ESCAPE_LEAD,"Next stage resumes at the actual escape position")
		if route.docks.size()<=stage:break
		var site=route.charted_dock(stage)
		check(route.docks[stage].at==site and route.dock_at(site)==stage,"Unlocked shop is at its premarked position")
		game.player=site
		check(game.open_expedition_dock() and game.shop_offers.size()==6,"Open the real shop")
		var price=int(game.shop_offers[0].price)
		var wallet=int(game.dust)
		check(game.buy_offer(0) and game.dust==wallet-price,"Buy at the charted station")
		check(game.choose_boon(0) and game.continue_wave() and not game.open_expedition_dock(),"Depart without repeating reward")
	check(game.mission.complete() and route.boss_site!=Vector2.INF,"All escort waves lead to the final flagship")
	if game.mission.complete():
		game.player=chase.curve.sample_baked(chase.pads[0])
		game.mission.last_player=game.player
		ticks(.05)
		check(chase.passed==1 and chase.boost_until>elapsed,"Final route also has working acceleration")
		game.player=route.boss_site+Vector2(0,520.)
		game.check_wave()
		check(game.flagship_wave(),"Physical approach triggers final combat")
		for enemy in game.enemies:
			if enemy.kind=="boss":
				check(enemy.machine_name=="风暴王冠" and enemy.node_ids.size()==3,"Command ship enters the existing combat system")
				game.hurt_enemy(enemy,float(enemy.hp)+1.,"pulse")
				break
		game.check_wave()
		check(game.state=="victory","Flagship elimination completes Jupiter")
	verify_starter_fire()
	verify_closing_distance()
	verify_blocked_deployment()
	start("jupiter")
	intercept_storm_guards()
	var limit=float(game.mission.storm.deadline)
	game.music.timeline=limit-.02
	game.mission.step(game)
	check(game.state=="combat","Interception remains active through the final seconds")
	game.music.timeline=limit+.02
	game.mission.step(game)
	check(game.state=="defeat" and game.mission.done==0 and route.docks.is_empty() and game.receipt.death_reason.contains("击坠数不足"),"Timeout gives explicit failure without paying")
	start("saturn")
	for stage in range(4):
		var site=route.charted_dock(stage)
		check(route.dock_at(site)<0,"Saturn berth starts locked")
		solve_sector()
		game.player=site
		if stage==0:await frame_at(site,"saturn-dock")
		check(route.dock_at(site)==stage and game.open_expedition_dock(),"Saturn gate opens its neighboring shop")
		if game.state=="reward":
			check(game.choose_boon(0) and game.continue_wave(),"Saturn supply returns to route")
	for audio_player in game.find_children("*","AudioStreamPlayer",true,false):audio_player.stop()
	current_scene=null;game.queue_free()
	await create_timer(.5).timeout
	print("V89_STORM_CHASE ",JSON.stringify({"checks":checks,"failures":failures,"facts":facts}))
	quit(0 if failures.is_empty() else 1)
