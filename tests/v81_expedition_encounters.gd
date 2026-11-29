extends "res://tests/v65_expedition_review.gd"

func check_patrols() -> void:
	start("mars")
	var m=game.mission
	var patrol=m.patrols
	ticks(5.)
	check(patrol.markers.is_empty() and patrol.fighters.is_empty(),"Mars waits for approach")
	game.player=m.beacon+Vector2(0.,420.)
	ticks(.05)
	check(patrol.markers.size()==1 and patrol.fighters.is_empty(),"Only an entry warning precedes the first interceptor")
	if patrol.markers.is_empty():return
	game.player=patrol.markers[0]
	ticks(1.7)
	check(patrol.fighters.is_empty(),"Moving into a warning prevents materialization on the pilot")
	game.player=m.beacon+Vector2(0.,420.)
	ticks(2.1)
	if patrol.fighters.is_empty():
		check(false,"A safe warning is issued again")
		return
	var fighter: Dictionary=patrol.fighters[0]
	var origin: Vector2=fighter.at
	var ordinary=game.spawn_enemy("mote",origin+Vector2(760.,0.))
	ordinary.warned_entry=true
	var swarm=game.SWARM
	var first_plan=ceilf(float(game.music.timeline)*4.)*.25
	swarm.profile_enabled=true
	swarm.plan_individuals(game.enemies,first_plan,game.player)
	var sampled_time=float(swarm.last_profile.get("time",-1.))
	swarm.plan_individuals(game.enemies,first_plan+.05,game.player)
	check(sampled_time==first_plan and float(swarm.last_profile.time)==sampled_time,"A moving Mars elite cannot trigger an extra crowd solve within the same quarter second")
	swarm.profile_enabled=false
	ordinary.hp=0.
	game.player=origin+Vector2(0.,420.)
	game.music.timeline=fighter.patrol_next
	game.update_enemies(.016)
	var attack: Dictionary=fighter.patrol_attack
	check(not attack.is_empty() and attack.dash and fighter.at==origin,"Interceptor telegraphs from its actual hull")
	if attack.is_empty():return
	game.player=origin+Vector2(420.,0.)
	game.music.timeline=float(attack.due)-.05
	game.update_enemies(.016)
	check(fighter.at==origin,"Player movement cannot pull the committed dash off its warned path")
	game.music.timeline=attack.end
	game.update_enemies(.016)
	check(fighter.at==attack.to and m.MARS.exposed(fighter,game.music.timeline),"Dash ends at the locked destination and opens a recovery window")
	var hp=float(fighter.hp)
	game.hurt_enemy(fighter,40.,"pulse")
	check(is_equal_approx(float(fighter.hp),hp-50.),"Real weapon hits gain 25% damage during recovery")
	game.hurt_enemy(fighter,float(fighter.hp)+1.,"pulse")
	elapsed=float(game.music.timeline)
	game.player=m.beacon+Vector2(0.,410.)
	ticks(.05)
	check(m.done==0 and game.expedition.docks.is_empty(),"A partial clear cannot pay supply")
	ticks(3.7)
	if patrol.fighters.is_empty():
		check(false,"The cannon boat arrives after the first fighter")
		return
	var cannon: Dictionary=patrol.fighters[0]
	game.player=Vector2(cannon.at)+Vector2(420.,0.)
	game.music.timeline=cannon.patrol_next
	game.update_enemies(.016)
	var volley: Dictionary=cannon.patrol_attack
	check(not volley.is_empty() and not volley.dash,"Cannon boat telegraphs a firing sector")
	if volley.is_empty():return
	var count=game.enemy_bullets.size()
	game.music.timeline=volley.due
	game.update_enemies(.016)
	check(game.enemy_bullets.size()==count+5,"Warned sector fires exactly five live shots")
	game.update_enemies(.016)
	check(game.enemy_bullets.size()==count+5,"Same frame cannot duplicate an attack")
	game.hurt_enemy(cannon,float(cannon.hp)+1.,"pulse")
	elapsed=float(game.music.timeline)
	ticks(.05)
	check(m.done==1 and game.expedition.docks.size()==1 and game.expedition.boss_site==Vector2.INF,"Both kills award one dock without opening the flagship early")
	facts.mars_groups=m.MARS.GROUPS

func check_outer_routes() -> void:
	start("venus")
	var m=game.mission
	ticks(.05)
	var goal=m.escort_goal(game)
	m.escort_progress=.5
	m.beacon=m.escort_point(game,goal,.5)
	game.player=m.beacon
	ticks(.05)
	var tight=float(m.escort_progress)-.5
	m.escort_progress=.5
	m.beacon=m.escort_point(game,goal,.5)
	game.player=m.beacon+Vector2(315.,0.)
	ticks(.05)
	facts.bend_speed_ratio=snappedf((float(m.escort_progress)-.5)/maxf(.000001,tight),.001)
	check(float(m.escort_progress)-.5<tight*.65,"A close escort carries full speed through the bend")
	start("earth")
	game.player=m.beacon
	ticks(.75)
	check(not m.relay_counterattack(),"Relay opens before its counterattack")
	for i in range(ceili(m.defense_quota()*.5)):
		var attacker=game.spawn_enemy("mote",m.beacon+Vector2(0.,-285.))
		game.hurt_enemy(attacker,300.,"pulse")
	check(m.relay_counterattack() and game.expedition.docks.is_empty(),"Half quota escalates pressure without clearing the sector")
	start("jupiter")
	ticks(5.)
	check(target().is_empty(),"The quarry stays dormant until the pilot approaches its orbit")
	game.player=m.beacon+Vector2(0.,420.)
	ticks(1.35)
	var quarry=target()
	check(not quarry.is_empty(),"The approaching pilot gets a warned quarry")
	if not quarry.is_empty():
		var aim: Vector2=quarry.mission_target
		quarry.hp=float(quarry.max_hp)*.4
		ticks(2.)
		check(float(quarry.speed)==285. and Vector2(quarry.mission_target).distance_to(aim)>100.,"The wounded quarry follows its local orbit at higher speed")
	start("saturn")
	var axis=m.gate_axis(game)
	m.last_player=m.beacon-axis*65.
	game.player=m.beacon+axis*65.
	ticks(.05)
	check(m.done==0,"A gate cannot be skipped by crossing before calibration")
	game.player=m.gate_entrance(game)
	ticks(3.)
	var saved=float(m.capture)
	game.player=m.beacon+axis*500.
	ticks(3.)
	check(is_equal_approx(float(m.capture),saved),"Dodging out of the entry circle pauses and preserves calibration")
	game.player=m.gate_entrance(game)
	ticks(m.gate_seconds())
	m.last_player=m.beacon-axis*65.
	game.player=m.beacon+axis*65.
	ticks(.05)
	check(m.done==1,"Correct crossing opens a calibrated gate and its next sector")
	start("uranus")
	game.player=m.resonance_position(game,1)
	game.rhythm.hits+=m.resonance_quota()
	ticks(.05)
	check(m.resonance==0 and m.resonance_plate==0,"Inactive plate cannot receive rhythm progress")
	game.player=m.resonance_position(game,0)
	game.rhythm.hits+=m.resonance_quota()
	ticks(.05)
	check(m.resonance_plate==1 and m.resonance==0 and m.done==0,"First plate does not consume or skip the second")
	game.player=m.resonance_position(game,1)
	game.rhythm.hits+=m.resonance_quota()
	ticks(.05)
	check(m.done==1,"Second active plate completes the crystal")
	start("neptune")
	game.player=m.beacon
	ticks(11.5)
	check(m.done==0,"Deep-space scan does not complete before 12 seconds")
	ticks(.6)
	check(m.done==1 and m.role()=="escort","Scan transitions to the longer convoy")

func capture_mars() -> void:
	start("mars")
	var m=game.mission
	game.player=m.beacon+Vector2(0.,460.)
	ticks(1.85)
	if m.patrols.fighters.is_empty():return
	var fighter: Dictionary=m.patrols.fighters[0]
	game.player=Vector2(fighter.at)+Vector2(15.,420.)
	game.music.timeline=fighter.patrol_next
	game.update_enemies(.016)
	game.music.timeline+=.3
	game.camera.position=game.player.lerp(fighter.at,.5)
	game.camera.reset_smoothing()
	game.camera.force_update_scroll()
	game.simulation_only=false
	game.ui.root_control.show()
	game.ui.refresh()
	game.queue_redraw()
	await frames(6)
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://work/v81-mars-warning.png")==OK,"Mars warning rendered in the combat scene")

func run() -> void:
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	root.size=Vector2i(1280,720)
	root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true
	game.simulation_only=true
	root.add_child(game)
	current_scene=game
	await frames(3)
	game.set_process(false)
	game.set_physics_process(false)
	game.fx.set_process(false)
	game.bind_input()
	game.is_preview=false
	game.settings.master=0.
	game.apply_audio()
	check_patrols()
	check_outer_routes()
	if DisplayServer.get_name()!="headless":await capture_mars()
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null
	game.queue_free()
	await create_timer(.5).timeout
	print("V81_ENCOUNTERS ",JSON.stringify({"checks":checks,"failures":failures,"facts":facts}))
	quit(0 if failures.is_empty() else 1)
