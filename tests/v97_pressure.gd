extends "res://tests/v95_endless_events.gd"
## Deterministic equipment fixtures, not a claim about human play or win rates.
var stress=false

func setup(index: int,active: bool=false) -> void:
	launch()
	var gear=game.loadout
	# One slot purchase per wave until the grid is populated, mixed offense and repair.
	var picks=["pulse","d_medkit","rail","d_regenerator","pulse","pulse","d_hunter_patch","rail","d_crystal_skin","pulse","d_salvage_pump","pulse","rail","d_regenerator","pulse","rail","pulse","pulse","pulse"]
	if active:
		# Guarded route: one dash shield and one extra purchase every few shops.
		gear.add_module("d_rescue_screen")
		gear.add_module("pulse")
		if index>=10:
			gear.add_module("d_medkit")
			gear.add_module("d_calm_seal")
		if index>=15:gear.add_module("d_medkit")
		game.endless_rewards.owned.assign(["entry_shield"])
		if index>=10:game.endless_rewards.owned.append("perfect_repair")
		if index>=15:game.endless_rewards.owned.append("armor_mesh")
		if index>=7:game.endless_rewards.mythic="redline_drive"
	for i in mini(index-1,picks.size()):
		gear.add_module(picks[i])
	for head in gear.heads():
		var entry=gear.find(gear.slots[head])
		if game.C.item(entry.kind).category=="weapon":entry.level=mini(4,1+int(index>=7)+int(index>=13)+int(index>=19))
	gear.attribute_grants["armor"]=minf(4.,floorf((index-1)/3.)*.65)
	gear.attribute_grants["bullet_multiplier"]=minf(.6,floorf((index-1)/3.)*.075)
	gear.attribute_grants["crit_chance"]=minf(.25,floorf((index-1)/4.)*.045)
	if stress:
		for item in ["d_regenerator","d_salvage_pump","d_hunter_patch","pulse","pulse","rail","d_medkit","d_crystal_skin","pulse","d_regenerator","pulse","d_hunter_patch","pulse","d_salvage_pump","pulse","pulse","pulse"]:
			gear.add_module(item)
		for module in gear.modules:module.level=4
		gear.attribute_grants["armor"]=4.
		gear.attribute_grants["bullet_multiplier"]=.44
	game.refresh_loadout_stats()
	game.health=game.stats_snapshot.max_health
	game.wave=index-1
	game.begin_wave()
	check(game.loadout.valid(),"Fixture "+str(index))

func fly(index: int,moving: bool,immortal: bool=false,active: bool=false) -> Dictionary:
	setup(index,active)
	var held={}
	var gate=game.wave_profile().gate
	var boss=game.enemies[0] if gate else {}
	var serial=0
	var peak=0
	var elapsed=0.
	var time_limit=game.wave_profile().seconds
	if immortal:game.invulnerable=10000.
	for frame in range(ceili(time_limit*20.)+2):
		elapsed=frame*.05
		game.music.timeline=game.wave_start+elapsed
		var now=game.music.timeline
		game.rhythm.score.advance(now)
		if not active:game.rhythm.score.ratio=.81
		game.invulnerable=maxf(0.,game.invulnerable-.05)
		if active:
			# Simulate precise keyboard play on the live chart. Dash protection is
			# applied on this fixed path without simulating dash displacement.
			for source in held.keys():
				if now>=held[source]:
					game.rhythm.release(game.rhythm.down.get(source,0),now,source)
					held.erase(source)
			for note in game.rhythm.notes:
				if note.due>now or note.status!="pending":continue
				for lane in note.required:
					var source=str(note.id)+"-"+str(lane)
					game.rhythm.press(lane,now,source)
					held[source]=maxf(note.end+.015,now+.05)
			if game.overdrive.ready():game.overdrive.activate(now)
			game.dash_cooldown=maxf(0.,game.dash_cooldown-.05)
			game.dash_left=maxf(0.,game.dash_left-.05)
			if game.invulnerable<=0. and now>=game.player_guard_until and game.dash_cooldown<=0.:
				var threatened=game.enemy_bullets.any(func(b):return Geometry2D.get_closest_point_to_segment(game.player,b.at,b.at+b.v*.125).distance_to(game.player)<26.)
				threatened=threatened or game.enemies.any(func(e):return e.hp>0. and e.at.distance_to(game.player)<e.radius+28.)
				if threatened:game.dash(Vector2.RIGHT)
		if moving:
			game.player=Vector2(560.*sin(elapsed*.54),360.*sin(elapsed*.65))
			game.camera.position=game.player
			game.camera.reset_smoothing()
			game.camera.force_update_scroll()
		while serial*game.LOADOUT.SEQUENCE_STEP_SECONDS<=elapsed:
			game.on_step(serial%8,serial,game.wave_start+serial*game.LOADOUT.SEQUENCE_STEP_SECONDS)
			serial+=1
		game._process(.05)
		game.fx._process(.05)
		peak=maxi(peak,game.enemies.size())
		if game.state!="combat":break
	var out={"secs":snappedf(elapsed,.05),"state":game.state,"guns":game.loadout.equipped_weapons(),"peak":peak,"kills":game.kills,"hits":snappedf(game.receipt.received,.1),"hp":snappedf(game.health,.1)}
	if gate:
		if active:out.perfects=game.rhythm.perfects
		out.left=snappedf(100.*maxf(0.,boss.hp)/boss.max_hp,.1)
		out.dps=roundi((boss.max_hp-maxf(0.,boss.hp))/maxf(elapsed,.01))
	return out

func run() -> void:
	root.size=Vector2i(1280,720);root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false);game.set_physics_process(false);game.fx.set_process(false)
	game.is_preview=false;game.bind_input();game.settings.master=0.;game.apply_audio()
	stress=true
	for wave in [7,8,9,12,18]:
		var loaded=fly(wave,false)
		print("FULL ",wave," ",JSON.stringify(loaded))
		check(loaded.hits>14. and loaded.hp<10.,"Even max-level repair stacking takes lasting damage "+str(wave))
	stress=false
	var samples=[3,4,5,6,7,8,9,10,12,15,18,20,21,25]
	if "--stress-only" in OS.get_cmdline_user_args():samples=[]
	for index in samples:
		var standing=fly(index,false)
		var moving=fly(index,true)
		var sample={"stand":standing,"move":moving}
		if game.BALANCE.endless_gate(index) or index in [8,9]:
			sample.defended=fly(index,true,false,true)
		if game.BALANCE.endless_gate(index):
			sample.dps_test=fly(index,true,true)
		facts[index]=sample
		print("WAVE ",index," ",JSON.stringify(sample))
		check(standing.state=="defeat" and standing.hits>0.,"Standing still is punished "+str(index))
		if index in [3,4,6,7,8]:check(moving.state=="reward","Mobile starter route remains viable "+str(index))
		if sample.has("defended") and index<=20:
			check(sample.defended.state=="reward","Rhythm and active defense route survives "+str(index))
		if sample.has("dps_test") and index<=20:
			check(sample.dps_test.state=="reward" and sample.dps_test.secs>30.,"On-tier offense can beat the timer but has to sustain fire "+str(index))
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null;game.queue_free()
	await create_timer(.55).timeout
	print("V97_PRESSURE ",JSON.stringify({"checks":checks,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
