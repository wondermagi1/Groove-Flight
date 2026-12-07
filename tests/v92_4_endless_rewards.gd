extends "res://tests/v65_expedition_review.gd"

func start_endless() -> void:
	game.endless_order.assign(["mercury"])
	game.start_run(92,"",false,true)
	game.standard_music.stop()
	game.planet_music.stop()

func finish_wave(wave: int) -> void:
	game.wave=wave
	game.music.timeline=game.wave_start+float(game.wave_profile().seconds)+.02
	game.check_wave()

func verify_rewards() -> void:
	start_endless()
	var run=game.endless_rewards
	var data=game.ENDLESS_REWARDS
	check(data.BUFFS.size()==12 and data.MYTHICS.size()==8,"Twenty Endless-exclusive choices")
	finish_wave(3)
	check(game.state=="reward" and run.offers.size()==3 and _distinct(run.offers),"Wave three offers three different buffs")
	if run.offers.is_empty():return
	check(not game.continue_wave() and not game.choose_boon(0),"Standard shop waits for a special choice")
	var selected=run.offers[0]
	check(game.choose_endless_reward(0) and run.owned==[selected],"Normal modal action grants one buff")
	check(not game.choose_endless_reward(1),"One result per offer")
	check(game.rewards.is_empty() and game.shop_offers.size()==6 and game.continue_wave() and game.wave==4,"The special choice replaces the usual boon while the shop still opens")
	finish_wave(6)
	check(run.offers.size()==3 and run.offers.all(func(id):return data.MYTHICS.has(id)),"Wave six grants the first mythic choice")
	game.choose_endless_reward(0)
	var equipped=run.mythic
	check(data.MYTHICS.has(equipped) and run.owned.size()==1,"One distinct active mythic and persistent buffs")
	game.continue_wave()
	finish_wave(9)
	check(not run.offers.has(selected) and run.offers.size()==3,"Owned buffs do not recur")
	game.choose_endless_reward(0);game.continue_wave()
	finish_wave(12)
	check(run.offers[0]==equipped and run.offers.size()==3,"Later mythic rewards offer keep or replace")
	var replacement=run.offers[1]
	game.choose_endless_reward(1)
	check(run.mythic==replacement and run.mythic!=equipped,"A replacement activates exactly one mythic")
	game.continue_wave()
	check(run.owned.size()==2 and run.offers.is_empty(),"Chosen rewards carry to the next combat wave")
	start("neptune")
	check(run.owned.is_empty() and run.mythic.is_empty() and not game.choose_endless_reward(0),"Campaign resets the exclusive pool and effects")
	check(not game.spawn_enemy("elite",Vector2(400.,0.)).has("rapid_elite"),"Campaign elites keep their own attacks")

func verify_kit() -> void:
	start_endless()
	var run=game.endless_rewards
	run.owned.assign(game.ENDLESS_REWARDS.BUFFS.keys())
	game.health=5.0
	game.music.timeline=0.
	run.start_wave(game)
	check(is_equal_approx(game.health,5.9) and run.block(game) and not run.block(game),"Entry guard is single-use and medkit heals")
	check(is_equal_approx(run.flight_bonus(),.07) and is_equal_approx(run.pickup_multiplier(),1.25),"Thrusters and magnet have finite bonuses")
	check(is_equal_approx(run.damage_taken(10.),9.2),"Armor mesh reduces damage by the displayed amount")
	var dust=int(game.dust)
	for i in range(14):game.collect_pickup({"amount":1})
	check(game.dust==dust+26 and run.dividend_left==0,"Dividend stops after twelve pickups")
	game.dash_cooldown=1.
	run.judge(game,{"grade":"perfect","gesture":"hold_tail"})
	run.judge(game,{"grade":"perfect","gesture":"hold_tail"})
	check(is_equal_approx(game.dash_cooldown,.45),"Long-note cooldown can apply once per interval")
	for i in range(8):run.judge(game,{"grade":"perfect","gesture":"tap"})
	check(is_equal_approx(game.health,6.4),"Ten Perfect inputs trigger a small repair")
	game.state="reward"
	run.owned.erase("supply_cache")
	run.offers.assign(["supply_cache"])
	var saved=int(game.dust)
	check(game.choose_endless_reward(0) and game.dust==saved+38,"Supply cache credits the wallet exactly once")
	game.state="combat"
	var shot={"crit_chance":.1,"count":20,"damage":10.,"rhythm_ratio":.50}
	run.adjust_salvo(game,shot,0,32)
	check(is_equal_approx(shot.crit_chance,.16) and is_equal_approx(shot.damage,11.) and shot.endless_elite_bonus,"Sights, low-ammo bonus and elite bonus reach real salvo properties")

	run.mythic="reprise_engine"
	game.rhythm.score.record(0,1.,80);game.rhythm.score.advance(6.)
	shot={"crit_chance":.1,"count":20,"damage":10.,"rhythm_ratio":1.}
	run.adjust_salvo(game,shot,0,24)
	run.adjust_salvo(game,shot,0,32)
	check(shot.count==24,"Reprise observes the cap and triggers only once per six-second window")
	run.mythic="phase_lattice"
	run.adjust_salvo(game,shot,0,32)
	run.adjust_salvo(game,shot,1,32)
	run.adjust_salvo(game,shot,2,32)
	check(is_equal_approx(shot.damage,11.8),"Track switch triggers only once within its cooldown")
	run.mythic="aegis_core"
	game.health=3.
	run.start_wave(game);run.guard_until=-INF
	check(run.block(game) and not run.block(game),"Aegis grants one low-health block per wave")
	run.mythic="redline_drive"
	game.dash_cooldown=2.
	run.dash(game)
	check(is_equal_approx(game.dash_cooldown,1.52),"Redline applies the advertised dash cooldown")
	run.mythic="stardust_reactor"
	run.dust_charge=0
	var health=float(game.health)
	game.collect_pickup({"amount":16})
	game.collect_pickup({"amount":16})
	check(is_equal_approx(game.health,health+1.) and run.dust_charge==16,"Stardust stores one charge during its cooldown")
	run.mythic="relay_crown"
	for i in range(8):run.judge(game,{"grade":"perfect","gesture":"tap"})
	shot={"crit_chance":.1,"count":20,"damage":10.,"rhythm_ratio":1.}
	for i in range(3):run.adjust_salvo(game,shot,0,32)
	check(is_equal_approx(shot.damage,12.544) and run.relay_shots==0,"Relay expires after two boosted shots")

	run.mythic="breach_wings"
	game.dash_dir=Vector2.UP
	for i in range(7):
		var enemy=game.spawn_enemy("mote",Vector2(float(i-3)*8.,-220.))
		enemy.hp=100.
	run.dash(game)
	check(game.enemies.filter(func(enemy):return enemy.hp<100.).size()==6,"Dash shock obeys the six-hull limit")
	for enemy in game.enemies:enemy.hp=100.
	run.mythic="gravity_spool"
	run.dust_charge=0
	game.collect_pickup({"amount":10})
	check(game.enemies.filter(func(enemy):return enemy.hp<100.).size()==5 and is_equal_approx(run.pickup_multiplier(),2.),"Gravity pulse and pickup bonuses have bounded reach")

func verify_elite() -> void:
	start_endless()
	game.wave=6
	game.music.timeline=game.wave_start+float(game.wave_profile().seconds)*.45
	var serial=ceili(game.music.timeline/game.LOADOUT.SEQUENCE_STEP_SECONDS)
	for step in range(serial,serial+6):game.spawn_for_step(step)
	var elites=game.enemies.filter(func(enemy):return enemy.has("rapid_elite"))
	check(elites.size()==1,"Wave six adds one rapid elite through the real spawner")
	if elites.is_empty():return
	var elite: Dictionary=elites[0]
	elite.at=Vector2(0.,-460.)
	game.player=Vector2.ZERO
	elite.rapid_elite.ready_at=game.music.timeline
	game.update_enemies(.01)
	check(elite.rapid_elite.locked and game.enemy_bullets.is_empty(),"Warning locks before the first shot")
	var next=float(elite.rapid_elite.next_shot)
	for index in range(4):
		game.music.timeline=float(elite.rapid_elite.next_shot)
		game.update_enemies(.01)
		check(game.enemy_bullets.size()==index+1,"Rapid elite fires an individual shot")
	check(elite.rapid_elite.ready_at-game.music.timeline>=2. and game.music.timeline-next<.6,"Burst gives a longer recovery window")
	check(float(game._endless_rules(28).hp_scale)>float(game._endless_rules(6).hp_scale) and game.BALANCE.endless_wave(28).budget>game.BALANCE.endless_wave(6).budget,"Later waves increase endurance and formation budget")

func capture_selection() -> void:
	if DisplayServer.get_name()=="headless":return
	start_endless()
	finish_wave(6)
	game.ui.root_control.show()
	game.simulation_only=false
	game.ui.refresh()
	await frames(5)
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://work/endless-mythic-selection.png")==OK,"Live mythic selection capture")
	var choice: Button=game.ui.root_control.find_child("EndlessReward0",true,false)
	check(choice!=null,"The special reward has a real clickable card")
	if choice!=null:choice.pressed.emit()
	await frames(3)
	check(game.endless_rewards.offers.is_empty() and is_instance_valid(game.ui.arsenal),"Choosing a card opens the normal shop")

func run() -> void:
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	root.size=Vector2i(1280,720);root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false);game.set_physics_process(false);game.fx.set_process(false)
	game.is_preview=false;game.bind_input();game.settings.master=0.;game.apply_audio()
	verify_rewards()
	verify_kit()
	verify_elite()
	await capture_selection()
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null;game.queue_free()
	await create_timer(.5).timeout
	print("V92_4_ENDLESS_REWARDS ",JSON.stringify({"checks":checks,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
