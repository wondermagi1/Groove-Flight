extends "res://tests/v95_endless_events.gd"
## Drive the live step, combat, shop and reward code through a complete bag.
## The ship follows a deterministic curve and is invulnerable. This checks
## encounter lifecycle and spawn budgets, not player difficulty or audio sync.

func play_waves() -> void:
	launch()
	game.invulnerable=10000.
	var serial=0
	var visited=[]
	var amounts=[]
	for index in range(1,21):
		var id=event.id
		if not id.is_empty():visited.append(id)
		var seen=false
		var settled=false
		var start=float(game.wave_start)
		var budget=int(game.wave_profile().budget)
		var gate=game.BALANCE.endless_gate(index)
		var deadline=start+game.wave_profile().seconds
		for frame in range(ceili(game.wave_profile().seconds*20.)+2):
			var t=start+.05*frame
			game.music.timeline=t
			game.player=Vector2(sin(t*.36)*800.,sin(t*.57)*405.)
			game.camera.position=game.player
			game.camera.reset_smoothing()
			game.camera.force_update_scroll()
			while serial*game.LOADOUT.SEQUENCE_STEP_SECONDS<=t:
				game.on_step(serial%8,serial,serial*game.LOADOUT.SEQUENCE_STEP_SECONDS)
				serial+=1
			# This lifecycle fixture deliberately finishes each gate just before timeout.
			# Damage and failure thresholds are covered by v97_finale.
			if gate and t>=deadline-.2:
				for ship in game.enemies:
					if ship.kind=="boss":game.hurt_enemy(ship,ship.max_hp,"pulse")
			game._process(.05)
			game.fx._process(.05)
			if event.active(t):
				match id:
					"meteor":seen=seen or not event.rocks.is_empty()
					"gravity":seen=seen or event.wells.size()==2
					"treasure":seen=seen or not event.gems.is_empty()
					"bounty":seen=seen or event.target_uid>=0
					"performance":seen=seen or event.possible>0
			settled=settled or event.resolved
			if game.state!="combat":break
		amounts.append(game.spawned)
		check(game.state=="reward" and game.wave==index,"Reached shop "+str(index))
		check(game.spawned==budget,"Full ordinary spawn budget "+str(index))
		check(event.id.is_empty() and event.attempted==floori(index/4.),"One encounter per fourth wave "+str(index))
		check((seen and settled) if index%4==0 else not (seen or settled),"Live event lifecycle "+str(index))
		if game.state!="reward":return
		if index==20:check(game.resolve_finale(true),"Choose extreme play after clear")
		if not game.endless_rewards.offers.is_empty():
			check(game.choose_endless_reward(0),"Claim exclusive choice "+str(index))
		elif not game.rewards.is_empty():
			check(game.choose_boon(0),"Claim regular choice "+str(index))
		if not game.continue_wave():
			check(false,"Leave shop "+str(index))
			return
		game.music.hold(false)
	facts.visited=visited
	facts.spawned=amounts
	facts.completed=event.completed
	facts.bonus=event.bonus_dust
	check(_distinct(visited) and visited.size()==5 and game.wave==21,"All five events seen before wave 21")
	check(event.completed>=2 and event.bonus_dust>=40,"Storm and gravity survival pay out")
	check(game.rhythm.score.run_possible>0 and game.kills>0,"Live chart and combat advanced")
	finished=true

func run() -> void:
	root.size=Vector2i(1280,720);root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false);game.set_physics_process(false);game.fx.set_process(false)
	game.is_preview=false;game.bind_input();game.settings.master=0.;game.apply_audio()
	event=game.endless_events
	play_waves()
	check(finished,"Twenty complete waves")
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null;game.queue_free()
	await create_timer(.55).timeout
	print("V95_RUN ",JSON.stringify({"checks":checks,"facts":facts,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
