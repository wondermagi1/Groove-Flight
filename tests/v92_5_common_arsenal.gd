extends "res://tests/v85_arsenal_expansion.gd"

const COMMON_CLASSES={
	"needle_braid":"feather_projectile", "rebound_disc":"returning_blade",
	"split_comet":"missile_shell", "sweep_laser":"laser_beam",
	"fork_arc":"electric_arc", "tide_wave":"ribbon_wave",
}

func open_first_shop(endless: bool) -> void:
	if endless:
		game.endless_order.assign(["mercury"])
		game.start_run(92,"",false,true)
		game.standard_music.stop()
		game.planet_music.stop()
		game.music.timeline=game.wave_start+float(game.wave_profile().seconds)+.02
		game.check_wave()
	else:
		start("mercury")
		game.planet_music.stop()
		solve_sector()
		game.player=game.expedition.docks[0].at
		check(game.open_expedition_dock() and game.expedition_shop_tier==1,"First Mercury supply station opens shop tier one")
	check(game.state=="reward" and game.shop_offers.size()==6 and (not endless or game.wave==1),"Real opening shop enters reward state")

func verify_opening_shop(endless: bool) -> void:
	open_first_shop(endless)
	var mode="endless" if endless else "campaign"
	var rng=RandomNumberGenerator.new()
	rng.seed=925
	var wallet=int(game.wave_supply)
	var stock={}
	for draw in range(100):
		var offers=game.loadout.make_shop(rng,1,[],3,3,1.95 if endless else 1.,game.featured_shop_item(),-1 if endless else 0)
		if offers.size()!=6 or not _distinct(offers.map(func(offer):return offer.id)):
			check(false,"Opening shop has six distinct offers: "+mode)
			return
		for index in range(3):
			var offer: Dictionary=offers[index]
			if offer.id in COMMON_CLASSES and int(offer.price)<=wallet and not stock.has(offer.id):
				stock[offer.id]={"offers":offers,"index":index}
		if stock.size()==COMMON_CLASSES.size():break
	check(stock.size()==COMMON_CLASSES.size(),"All new weapons are affordable on the first shop's supply: "+mode)
	for id in stock:
		var entry: Dictionary=stock[id]
		var index=int(entry.index)
		game.shop_offers=entry.offers.duplicate(true)
		game.dust=wallet
		var price=int(game.shop_offers[index].price)
		var bought: bool=game.buy_offer(index)
		check(bought and game.shop_offers[index].sold and game.dust==wallet-price,"Real shop purchase: %s / %s"%[mode,id])
		if not bought:continue
		var uid=int(game.selected_uid)
		check(game.loadout.find(uid).kind==id and game.loadout.equipped_head(uid)<0,"Purchase creates an unequipped weapon: "+id)
		game.move_module(uid,16)
		var row=game.C.item(id)
		var first=game.loadout.item_stats(uid,0)
		var second=game.loadout.item_stats(uid,8)
		check(game.loadout.equipped_head(uid)==16 and first.width==row.width and first.eligible==(row.charge==1) and second.eligible,"Equipped C1 weapon waits its displayed charge: "+id)
		check(game.unequip_module(uid),"Return equipped weapon to inventory: "+id)
	facts[mode]=stock.keys()

func verify_rhythm() -> void:
	var salvos={}
	for id in COMMON_CLASSES:
		var minimum=measure_salvo(id,.50)
		var full=measure_salvo(id,1.)
		var bonus=measure_salvo(id,1.20)
		check(minimum.count>0 and minimum.count==floori(full.count*.50) and full.count==full.full_count and bonus.count==floori(full.count*1.20),"Three-lane score scales the salvo: "+id)
		check(minimum.deadline==full.deadline and full.deadline==bonus.deadline and game.rhythm_voices.play_log.is_empty(),"Accuracy keeps cue timing and weapon voices remain silent: "+id)
		salvos[id]=[minimum.count,full.count,bonus.count]
	facts.salvos=salvos
	combat_fixture("needle_braid")
	var score=game.rhythm.score
	for track in range(3):score.record(track,2.+track,0)
	score.advance(5.999)
	check(score.ratio==1.,"Opening six seconds retain full ammo even after misses")
	for track in range(3):score.record(track,8.+track,0)
	score.advance(6.)
	check(score.previous.possible==300 and score.previous.earned==0 and score.ratio>=.50 and score.ratio<1.,"All three lanes settle together at six seconds")
	score.advance(12.)
	check(is_equal_approx(score.ratio,.50),"Repeated misses settle to the shared 50 percent floor")

func verify_materials() -> void:
	var active_ids=game.C.playable_weapons().map(func(row):return row.id)
	for id in COMMON_CLASSES:
		var row=game.C.item(id)
		check(id in active_ids and row.rarity==0 and row.damage>0. and row.visual_class==COMMON_CLASSES[id] and not row.instrument_samples,"Active common catalogue and visual class: "+id)
	for id in active_ids:
		var layer=game.weapon_renderer.definitions.get(id,{})
		check(not layer.is_empty() and layer.has("batch")==V85_LEGACY_IDS.has(id),"Historical projectile materials isolated by weapon ID: "+id)

func verify_attack_paths() -> void:
	for id in ["needle_braid","rebound_disc","split_comet"]:
		var uid=combat_fixture(id)
		var trigger=game.loadout.item_stats(uid,8)
		game.fire_weapon(trigger)
		check(game.bullets.size()>=2,"Physical launch: "+id)
		if game.bullets.size()<2:continue
		var first: Dictionary=game.bullets[0]
		var second: Dictionary=game.bullets[1]
		check(first.launch_delay==0. and second.launch_delay>0. and first.flight_mass!=second.flight_mass,"Individual time and mass: "+id)
		if id=="split_comet":
			check(first.homing_after<second.homing_after and first.v.length()>second.v.length(),"First seeker turns earlier and launches faster")
		for tick in range(24):game.update_bullets(.016)
		check(first.trail_points.size()>2 and first.at!=second.at and game.VISUALS.life_scale(first)==1.,"Full-sized body follows a sampled trajectory: "+id)
		if id=="rebound_disc":
			for tick in range(30):game.update_bullets(.016)
			check(first.returning and game.player.distance_to(first.at)<game.player.distance_to(first.at-first.v*.016),"Returning blade bends back toward the hull")

	var uid=combat_fixture("sweep_laser")
	var laser=game.loadout.item_stats(uid,8)
	laser.crit_chance=0.
	var rays=game.ENERGY_WEAPONS.rays("sweep_laser",game.player,Vector2.UP,int(laser.count),float(laser.spread),0.)
	check(rays.size()>=2 and rays[0].a.x!=rays[1].a.x and rays[0].delay==0. and is_equal_approx(rays[1].delay,.105),"Twin laser leaves from separate sides 105 ms apart")
	var delayed=target_at(rays[1].a-game.player+rays[1].axis*820.,200.)
	delayed.radius=5.
	game.fire_weapon(laser)
	check(delayed.hp==200.,"Delayed optical lane cannot hit on the first deadline")
	game.energy_weapons.step(game,.104)
	check(delayed.hp==200. and game.energy_weapons.stats.rays==1,"Delayed optical lane remains harmless immediately before its deadline")
	game.energy_weapons.step(game,.105)
	check(delayed.hp<200. and not game.energy_weapons.visuals[0].v70_material,"Delayed optical lane hits with its own material")
	var delayed_hp=float(delayed.hp)
	game.energy_weapons.step(game,.25)
	check(delayed.hp==delayed_hp and game.energy_weapons.stats.rays==2,"A resolved ray cannot clip its target twice")

	uid=combat_fixture("sweep_laser")
	var centered=target_at(Vector2(0.,-520.),200.)
	game.fire_weapon(game.loadout.item_stats(uid,8))
	game.energy_weapons.step(game,.105)
	check(centered.hp<200.,"The base twin laser can hit an isolated target down the aim axis")

	uid=combat_fixture("fork_arc")
	var arc=game.loadout.item_stats(uid,8)
	arc.count=1;arc.rhythm_count_scaled=true;arc.crit_chance=0.
	var root_target=target_at(Vector2(0.,-370.),200.)
	var left=target_at(Vector2(-125.,-480.),200.)
	var right=target_at(Vector2(125.,-480.),200.)
	game.fire_weapon(arc)
	check(root_target.hp<200. and left.hp==200. and right.hp==200.,"Arc hits only the root on release")
	game.energy_weapons.step(game,.21)
	check(left.hp<200. and right.hp<200. and not game.energy_weapons.visuals[0].v70_material,"Arc forks to both distinct neighbors with its own material")

	uid=combat_fixture("tide_wave")
	var wave=game.loadout.item_stats(uid,8)
	wave.count=1;wave.rhythm_count_scaled=true;wave.crit_chance=0.
	game.fire_weapon(wave)
	var packet: Dictionary=game.bullets[0]
	for tick in range(24):game.update_bullets(.016)
	var front: PackedVector2Array=packet.wave_front
	var axis=Vector2(packet.v).normalized()
	var on_path=target_at(front[1]-game.player+axis*46.,200.)
	var off_path=target_at(front[1]-game.player+axis*46.+axis.orthogonal()*210.,200.)
	check(on_path.hp==200.,"Tide wave reaches targets through movement")
	for tick in range(16):
		game.rebuild_spatial()
		game.update_bullets(.016)
	check(on_path.hp<200. and off_path.hp==200. and packet.hit.size()==1,"Moving front hits once and leaves space beyond the ribbon clear")

func run() -> void:
	root.size=Vector2i(1280,720);root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false);game.set_physics_process(false);game.fx.set_process(false)
	game.is_preview=false;game.settings.master=0.;game.apply_audio()
	verify_opening_shop(false);verify_opening_shop(true)
	verify_materials();verify_rhythm();verify_attack_paths()
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null;game.queue_free()
	await create_timer(.5).timeout
	print("V92_5_COMMON_ARSENAL ",JSON.stringify({"checks":checks,"facts":facts,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
