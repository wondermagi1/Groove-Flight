extends "res://tests/v65_expedition_review.gd"

## Fixed-hit comparison of encounters. It isolates route travel and elite behavior
## from equipment RNG, ordinary reinforcements and human timing.
func measure(preset: String,hit: float) -> Dictionary:
	start("mars")
	var m=game.mission
	var events=[]
	var fights={}
	var step=.05
	var next_hit=0.
	var clearance=400.
	var entry=-1.
	var last_stage=-1
	var last_group=-1
	var early_kills=0
	while not m.complete() and elapsed<240.:
		var stage=int(m.done)
		var group=int(m.patrols.group)
		if stage!=last_stage or group!=last_group:
			entry=-1.
			last_stage=stage
			last_group=group
		var alive=m.patrols.fighters.filter(func(e):return e.hp>0.)
		var target=alive[0] if not alive.is_empty() else {}
		var waypoint: Vector2=m.beacon+Vector2(0.,clearance)
		if not target.is_empty():
			var orbit=Vector2.from_angle(elapsed*.92)*clearance
			waypoint=Vector2(target.at)+orbit
		game.player=Vector2(game.player).move_toward(waypoint,420.*step)
		game.invulnerable=2.
		ticks(step)
		game.update_enemies(step)
		game.update_enemy_bullets(step)
		if entry<0. and not m.patrols.fighters.is_empty():
			entry=elapsed
			fights["%d.%d"%[stage+1,group+1]]={"entered":snappedf(entry,.05),"first_attack":null}
		var key="%d.%d"%[stage+1,group+1]
		if fights.has(key) and fights[key].first_attack==null and m.patrols.fighters.any(func(e):return int(e.get("patrol_cycles",0))>0):
			fights[key].first_attack=snappedf(elapsed,.05)
		if not target.is_empty() and elapsed>=next_hit and game.player.distance_to(target.at)<=755.:
			next_hit=elapsed+.60
			game.hurt_enemy(target,hit,"pulse")
			if target.hp<=0. and int(target.get("patrol_cycles",0))==0:early_kills+=1
		if m.done>stage:events.append({"sector":m.done,"cleared":snappedf(elapsed,.05)})
	check(m.complete(),preset+" completes all Mars encounters under controlled input")
	return {"preset":preset,"hit_per_0_6s":hit,"first_attack_omitted_kills":early_kills,"groups":fights,"cleared":events,"ending_dust":game.dust}

func run() -> void:
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false)
	game.set_physics_process(false)
	game.fx.set_process(false)
	game.is_preview=false
	game.settings.master=0.
	game.apply_audio()
	var basic=measure("basic_fixed_damage",130.)
	var developed=measure("developed_fixed_damage",430.)
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null;game.queue_free()
	await create_timer(.5).timeout
	print("MARS_TIMING ",JSON.stringify({"cases":[basic,developed],"failures":failures}))
	quit(0 if failures.is_empty() else 1)
