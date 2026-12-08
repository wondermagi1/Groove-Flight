extends "res://tests/v65_expedition_review.gd"

const NEW_IDS=["rail_rift","missile_skein","nova_tide","orbit_shear","laser_gate","arc_relay"]
const V85_LEGACY_IDS=preload("res://scripts/v70_weapon_materials.gd").IDS

func verify_catalogue() -> void:
	var classes={}
	for row in game.C.playable_weapons():
		if str(row.id) not in V85_LEGACY_IDS and str(row.id) not in NEW_IDS:continue
		classes[row.visual_class]=int(classes.get(row.visual_class,0))+1
	check(classes=={"feather_projectile":16,"missile_shell":2,"energy_orb":2,"orbital_guard":2,"laser_beam":4,"electric_arc":4},"Thirty original active weapons across six classes")
	for id in NEW_IDS:
		var row=game.C.item(id)
		check(row.damage>0. and row.width in [2,3] and row.audio_status=="retired_weapon_voice" and not row.instrument_samples,"Live silent weapon: "+id)
	facts.classes=classes

func verify_shop() -> void:
	var rng=RandomNumberGenerator.new();rng.seed=85
	var observations={}
	for campaign in [true,false]:
		var seen={}
		for i in range(80):
			var offers=game.loadout.make_shop(rng,2,[],3,3,1.,"",0 if campaign else -1)
			check(offers.size()==6 and _distinct(offers.map(func(offer):return offer.id)),"Six distinct offers")
			check(offers.slice(0,3).all(func(offer):return game.C.item(offer.id).category=="weapon" and game.C.item(offer.id).rarity<=2),"Three eligible weapon slots")
			for offer in offers.slice(0,3):
				if offer.id in NEW_IDS: seen[offer.id]=true
		check(seen.size()==NEW_IDS.size(),"Every new weapon appears in the mixed shop pool")
		observations["campaign" if campaign else "endless"]=seen.keys()
	game.shop_offers=game.loadout.make_shop(rng,2,[],3,3,1.,"",0)
	game.expedition_shop_tier=2;game.state="reward";game.dust=1000
	check(game.toggle_offer_lock(0),"Lock a real weapon offer")
	var locked=game.shop_offers[0].duplicate()
	check(game.shop_reroll() and game.shop_offers[0]==locked and game.shop_offers.size()==6,"Reroll preserves the locked position and price")
	var bought=str(game.shop_offers[1].id)
	check(game.buy_offer(1) and game.loadout.find(game.selected_uid).kind==bought,"Shop purchase creates a real inventory module")
	facts.shops=observations

func combat_fixture(id: String) -> int:
	start("mercury")
	game.planet_music.stop()
	game.loadout.reset();game.loadout.modules.clear();game.loadout.slots.fill(-1)
	var uid=game.loadout.add_module(id,8)
	game.refresh_loadout_stats();game.rhythm.reset(0.,true);game.fire_log.clear()
	game.settings.aim_mode=2
	return uid

func measure_salvo(id: String,ratio: float) -> Dictionary:
	var uid=combat_fixture(id)
	check(uid>=0 and game.loadout.equipped_head(uid)==8,"Equip "+id+" on a live sequence track")
	game.rhythm.rewards.linger_bonus=maxf(0.,ratio-1.)
	game.rhythm.rewards.linger_until=12.
	for tick in range(1,481):
		game.music.timeline=tick*.025
		game.rhythm.score.advance(game.music.timeline)
		game.rhythm.score.base_ratio=sqrt(minf(ratio,1.))
		game.rhythm_tick()
		if not game.fire_log.is_empty():return game.fire_log[0].duplicate()
	check(false,"Chart did not fire "+id)
	return {"count":0,"full_count":0,"deadline":0.}

func verify_scheduled_salvos() -> void:
	var salvos={}
	for id in NEW_IDS:
		var minimum=measure_salvo(id,.50)
		var full=measure_salvo(id,1.)
		var bonus=measure_salvo(id,1.20)
		check(minimum.count==floori(full.count*.50) and full.count==full.full_count and bonus.count==floori(full.count*1.20),"Cue uses shared ammo ratio and rounding: "+id)
		check(is_equal_approx(float(minimum.deadline),float(full.deadline)) and is_equal_approx(float(full.deadline),float(bonus.deadline)),"Accuracy changes ammo without moving the cue: "+id)
		check(game.rhythm_voices.play_log.is_empty() and game.rhythm_voices.players.is_empty(),"No weapon instrument voices: "+id)
		salvos[id]=[minimum.count,full.count,bonus.count]
	facts.salvos=salvos

func verify_physical() -> void:
	for id in NEW_IDS.slice(0,4):
		var uid=combat_fixture(id)
		var trigger=game.loadout.item_stats(uid,8);trigger.crit_chance=0.
		game.fire_weapon(trigger)
		check(game.bullets.size()==int(trigger.count),"Launch never duplicates the entitlement: "+id)
		var first: Dictionary=game.bullets[0];var second: Dictionary=game.bullets[1]
		check(first.launch_delay==0. and second.launch_delay>0. and not is_equal_approx(float(first.flight_mass),float(second.flight_mass)),"Individual launches and masses: "+id)
		match id:
			"rail_rift":check(first.at.x*second.at.x<0. and first.at.x*first.v.x<0. and second.at.x*second.v.x<0.,"Separate wing muzzles converge")
			"missile_skein":check(first.at.x*first.v.x>0. and first.homing_after>.2 and first.flight_cruise>first.v.length(),"Missiles eject outward, then accelerate and home")
			"nova_tide":check(first.curve_rate*second.curve_rate<0. and second.launch_delay>=.22 and second.v.length()>first.v.length(),"Second ring opens later, faster and countercurved")
			"orbit_shear":check(first.orbit_rate*second.orbit_rate<0. and second.orbit_base_radius>first.orbit_base_radius and first.orbit_flatten<1.,"Distinct counter-rotating ellipses")
		var origin: Vector2=first.at
		for tick in range(36):game.update_bullets(.02)
		check(first.at.distance_to(origin)>25. and first.trail_points.size()>2 and game.VISUALS.life_scale(first)==1.,"Moves along a full-sized sampled path before expiry: "+id)
		for tick in range(310):game.update_bullets(.02)
		check(game.bullets.is_empty(),"Retires after range or orbit time: "+id)

func target_at(offset: Vector2,hp: float) -> Dictionary:
	var enemy=game.spawn_enemy("mote",game.player+offset)
	enemy.hp=hp;enemy.max_hp=hp
	return enemy

func verify_energy() -> void:
	var uid=combat_fixture("laser_gate")
	var trigger=game.loadout.item_stats(uid,8);trigger.crit_chance=0.
	var rays=game.ENERGY_WEAPONS.rays("laser_gate",game.player,Vector2.UP,int(trigger.count),float(trigger.spread),0.)
	check(rays[0].a.x!=rays[1].a.x and rays[0].delay==rays[1].delay and rays[2].delay>rays[1].delay,"Gate uses offset pairs and sequential pulses")
	check(int(trigger.refractions)>=1,"True laser gets initial refraction")
	var next_ray: Dictionary=rays[-2]
	var laser_target=target_at(next_ray.a-game.player+next_ray.axis*740.,500.)
	game.fire_weapon(trigger)
	check(game.energy_weapons.stats.rays==2 and laser_target.hp==500.,"Later ray has no immediate collision")
	game.energy_weapons.step(game,.35)
	check(game.energy_weapons.stats.rays==int(trigger.count) and laser_target.hp<500.,"Live optical pulse hits on its scheduled deadline")

	uid=combat_fixture("arc_relay")
	trigger=game.loadout.item_stats(uid,8);trigger.crit_chance=0.
	var root_target=target_at(Vector2(0,-1450),1.)
	var distant=target_at(Vector2(0,-2020),500.)
	var near=target_at(Vector2(-215,-1550),500.)
	var flank=target_at(Vector2(225,-1575),500.)
	game.fire_weapon(trigger)
	check(root_target.hp<=0. and game.energy_weapons.last_fork.targets.size()==3,"Root kill forks to three distinct neighbors")
	game.energy_weapons.step(game,.105)
	check(near.hp<500. and flank.hp<500. and distant.hp==500.,"Far jump resolves after nearer jumps")
	game.energy_weapons.step(game,.24)
	check(distant.hp<500. and game.energy_weapons.stats.edges==4,"Long-hop hit occurs once per victim")

func verify_codex() -> void:
	game.open_weapon_codex()
	var codex=game.weapon_codex_overlay
	check(codex.cards.get_child_count()==game.C.playable_weapons().size(),"Main codex shows all active weapons")
	codex.class_filter.select(2);codex.refresh_cards()
	var missiles=game.C.playable_weapons().filter(func(row):return row.visual_class=="missile_shell")
	check(codex.cards.get_child_count()==missiles.size() and codex.selected_id=="missile","Class filter updates the selected detail")
	codex.charge_filter.select(3);codex.refresh_cards()
	check(codex.cards.get_child_count()==1 and codex.selected_id=="missile_skein","Class and charge filters combine")
	codex.charge_filter.select(5);codex.refresh_cards()
	check(codex.cards.get_child_count()==0 and codex.selected_id.is_empty(),"Empty filter clears stale weapon details")
	codex.queue_free();await frames(3)

func run() -> void:
	root.size=Vector2i(1280,720);root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false);game.set_physics_process(false);game.fx.set_process(false)
	game.is_preview=false;game.settings.master=0.;game.apply_audio()
	start("mercury")
	verify_catalogue();verify_shop();verify_scheduled_salvos();verify_physical();verify_energy()
	await verify_codex()
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null;game.queue_free()
	await create_timer(.5).timeout
	print("V85_ARSENAL ",JSON.stringify({"checks":checks,"facts":facts,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
