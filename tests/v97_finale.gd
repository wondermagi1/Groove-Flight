extends "res://tests/v96_endless_balance.gd"
var done=false

func gate(index: int) -> Dictionary:
	launch()
	game.wave=index-1
	game.begin_wave()
	var ships=game.enemies.filter(func(e):return e.kind=="boss")
	check(ships.size()==1 and not game.flagship_wave() and not game.mission.enabled,"Standalone gate "+str(index))
	return ships[0]

func clear_gate(boss: Dictionary) -> void:
	game.music.timeline=game.wave_start+game.wave_profile().seconds-.04
	game.hurt_enemy(boss,boss.max_hp,"pulse")
	game.check_wave()
	check(game.state=="reward" and game.boss_down and game.enemies.is_empty(),"Kill before deadline opens dock")
	check(game.enemy_bullets.is_empty() and game.endless_director.bombs.is_empty() and game.warnings.is_empty(),"Threats stop on clear")

func check_gates() -> void:
	var styles=[]
	for index in [5,10,15,20,25,30,35,40]:
		var boss=gate(index)
		styles.append(boss.machine_style)
		var limit=game.wave_profile().seconds
		check(limit>=60 and limit<=90 and boss.max_hp==game.wave_profile().boss_hp and boss.node_ids.size()>=2,"Gate setup "+str(index))
		game.music.timeline=boss.next_attack
		game.update_enemies(.05)
		var normal=boss.next_attack-game.music.timeline
		for i in 16:
			game.music.timeline=boss.next_attack
			game.update_enemies(.05)
		check(game.enemy_bullets.size()>0 and normal<game.LOADOUT.SEQUENCE_STEP_SECONDS,"Live attacks accelerated "+str(index))
		boss.hp=boss.max_hp*.4
		game.music.timeline=boss.next_attack
		game.update_enemies(.05)
		check(boss.phase==2 and boss.next_attack-game.music.timeline<normal,"Overload accelerates "+str(index))
		game.music.timeline=game.wave_start+limit-.01
		game.check_wave()
		check(game.state=="combat","Gate cannot auto-clear")
		game.music.timeline=game.wave_start+limit
		game.hurt_enemy(boss,boss.max_hp,"pulse")
		game.check_wave()
		check(game.state=="defeat" and "旗舰" in game.receipt.death_reason and not game.boss_down and not game.endless_cleared,"Timeout has priority "+str(index))
	check(_distinct(styles),"Eight different flagship patterns")
	facts.styles=styles

func check_fire() -> void:
	launch()
	game.wave=7
	game.begin_wave()
	var d=game.endless_director
	var ship=game.spawn_enemy("mote",Vector2(340.,0.))
	ship.ranged_at=0.
	game.music.timeline=game.wave_start+3.
	d.aim(game,ship)
	check(d.aiming.size()==1 and game.enemy_bullets.is_empty() and ship.ranged_at-game.music.timeline>=9.,"Long cooldown and telegraph")
	game.music.timeline+=.69
	game.player=Vector2(0,150)
	d.step(game)
	check(game.enemy_bullets.size()==1 and game.enemy_bullets[0].source=="舰队点射" and game.enemy_bullets[0].v.y==0.,"Aimed shot respects locked position")
	d.aim(game,ship)
	check(d.aiming.is_empty(),"No immediate second shot")
	game.music.timeline=d.next_barrage
	d.step(game)
	var before=game.health
	var wallet=game.dust
	check(d.bombs.size()==3 and game.health==before,"Barrage has warning")
	var mark={"at":game.music.timeline,"grade":"perfect","gesture":"tap","milestone":""}
	game._play_rhythm_feedback(mark)
	check(d.perfects==1 and d.bombs.size()==3,"First mark only")
	game._play_rhythm_feedback(mark)
	game._play_rhythm_feedback(mark)
	check(d.bombs.is_empty() and d.intercepted==1 and game.dust==wallet+6,"Interrupt and pay once")
	game.music.timeline=d.next_barrage
	d.step(game)
	game.music.timeline=d.impact_at
	game.invulnerable=0.
	d.step(game)
	check(game.health<before and game.last_damage_reason=="舰队轰炸","Direct hit damages")
	var damaged=game.health
	game._passive_repair(1.)
	check(game.health==damaged,"Instant passive healing is suppressed after hull damage")
	game.music.timeline+=1.21
	game._passive_repair(.1)
	check(is_equal_approx(game.health,damaged+.1),"Passive healing resumes after a safe interval")
	damaged=game.health
	game.music.timeline=d.next_barrage
	d.step(game)
	game.music.timeline=d.impact_at
	game.invulnerable=0.
	game.player+=Vector2(500,0)
	d.step(game)
	check(game.health==damaged,"Evaded blast is safe")
	game.collect_pickup({"heal":true,"amount":1},false)
	check(game.health==damaged,"Uncollected medkits cannot heal during docking")
	game.collect_pickup({"heal":true,"amount":1})
	check(game.health>damaged,"Active recovery is retained")
	check(game.BALANCE.endless_guard(3)<2. and game.BALANCE.endless_guard(8)<1. and game.BALANCE.endless_guard(21)<.8,"Guard falls across the run")
	check(game.BALANCE.endless_wave(3).budget>=180 and game.BALANCE.endless_wave(7).budget>=350 and game.BALANCE.endless_wave(21).budget>800,"Ordinary pressure")
	start("mercury")
	game.invulnerable=0.
	game.hurt_player(1.)
	check(is_equal_approx(game.player_guard_until-game.music.timeline,3.),"Campaign guard unchanged")

func snapshot(id: String) -> void:
	await frames(5)
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://work/v97-"+id+".png")==OK,"Snapshot "+id)

func tap(id: String) -> void:
	var button=game.ui.root_control.find_child(id,true,false)
	check(is_instance_valid(button) and button.is_visible_in_tree() and not button.disabled,"Action present "+id)
	if not is_instance_valid(button):return
	check(Rect2(Vector2.ZERO,Vector2(root.size)).encloses(button.get_global_rect()),"Action within window "+id)
	press(button)
	await frames(5)

func final_flow() -> void:
	var prior=game.endless_clears
	var boss=gate(20)
	var records=game.planet_records.duplicate(true)
	check(not game.open_endless_market(),"Extreme market cannot open before boss")
	clear_gate(boss)
	check(game.finale_pending and game.endless_cleared and game.endless_clears==prior+1 and game.endless_record.wave>=20,"Completion saved at fork")
	check(not game.continue_wave() and not game.choose_boon(0) and not game.open_endless_market(),"Fork comes first")
	game.simulation_only=false
	game.ui.root_control.show()
	game.ui.refresh()
	await snapshot("clear")
	await tap("BankClear")
	check(game.state=="victory" and game.planet_records==records and game.receipt.waves.size()==1 and game.endless_clears==prior+1,"Single settlement and no campaign wins")
	await snapshot("results")
	game.simulation_only=true
	game.start_endless()
	check(game.state=="combat" and game.wave==1 and not game.endless_cleared,"Victory retry starts over")
	boss=gate(20)
	game.dust=740
	clear_gate(boss)
	game.simulation_only=false
	game.ui.refresh()
	await frames(6)
	await tap("ContinueExtreme")
	check(not game.finale_pending and not game.resolve_finale(true) and not game.open_endless_market(),"Claim boon before market")
	await tap("WaveBoon_0")
	check(game.reward_taken and game.ui.root_control.find_child("LabStart",true,false)==null,"No shop lab")
	await tap("EndlessMarketOpen")
	var market=game.endless_market
	check(market.opened and market.stock.slice(0,3)==["track","crit_chance","crit_damage"] and not game.continue_wave(),"Expansion and crit stats stocked")
	await snapshot("market")
	var before=game.stats_snapshot.duplicate(true)
	var cash=game.dust
	await tap("Buy_track")
	check(game.loadout.track_count()==4 and game.loadout.slots[24]>=0 and game.dust==cash-240 and not market.buy(game,0),"Pay for track exactly once")
	await tap("Buy_crit_chance")
	await tap("Buy_crit_damage")
	check(game.stats_snapshot.crit_chance>before.crit_chance and game.stats_snapshot.crit_damage>before.crit_damage,"Both crit bonuses effective")
	var left=game.dust
	await tap("RefreshExtreme")
	check(game.dust==left-30 and "track" not in market.stock and _distinct(market.stock),"Reroll costs and sold uniqueness")
	# Force the remaining unique offers to exercise the live purchase path.
	market.stock.assign(["overdrive","intercept"])
	game.dust=345
	check(game.overdrive_bonus_percent()==30 and market.buy(game,0) and game.overdrive_bonus_percent()==65,"Amplifier updates the actual volley bonus")
	check(market.buy(game,1) and game.dust==0 and game.endless_director.perfect_goal(game)==1,"Interception upgrade takes one Perfect")
	game.close_endless_market()
	await frames(4)
	game.simulation_only=true
	check(game.continue_wave() and game.wave==21 and game.loadout.track_count()==4 and game.endless_cleared,"Fourth track carries to extreme combat")
	game.simulation_only=false
	game.ui.refresh()
	await frames(4)
	var meter=game.ui.root_control.find_child("OverdriveMeter",true,false)
	check(is_instance_valid(meter) and "65%" in meter.tooltip_text,"Extreme HUD displays the bought bonus")
	game.simulation_only=true
	game.finish_run(false)
	check(game.state=="defeat" and game.endless_cleared and game.endless_clears==prior+2 and game.planet_records==records,"Later defeat keeps banked clear")
	launch()
	check(game.loadout.track_count()==3 and market.owned.is_empty() and market.stock.is_empty() and not game.endless_cleared,"New run clears market")
	check(game.overdrive_bonus_percent()==30 and game.endless_director.perfect_goal(game)==2,"Normal bonuses restored on new run")
	var config=ConfigFile.new()
	config.set_value("endless","clears",["invalid"])
	game.restore_endless_record(config)
	check(game.endless_clears==0,"Malformed clear history cannot prevent launch")
	config.set_value("endless","clears",2)
	game.restore_endless_record(config)
	check(game.endless_clears==2,"Saved clear count can be restored")
	done=true

func combat_art() -> void:
	root.size=Vector2i(1600,900);root.content_scale_size=root.size
	for index in [8,20]:
		launch()
		game.wave=index-1
		game.begin_wave()
		game.invulnerable=100.
		var serial=0
		for frame in range(126):
			var now=game.wave_start+.05*frame
			game.music.timeline=now
			while serial*game.LOADOUT.SEQUENCE_STEP_SECONDS<=now:
				game.on_step(serial%8,serial,serial*game.LOADOUT.SEQUENCE_STEP_SECONDS)
				serial+=1
			game._process(.05)
			game.fx._process(.05)
		game.simulation_only=false
		game.ui.refresh()
		game.queue_redraw()
		await snapshot("fleet" if index==8 else "boss")
		check(game.ui.boss_bar.visible==(index==20),"Boss HUD visibility")
		if index==20:check("秒内击破" in game.ui.boss_title.text and "伤害" in game.ui.boss_caption.text,"Countdown and remaining DPS")

func run() -> void:
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	root.size=Vector2i(1280,720);root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false);game.set_physics_process(false);game.fx.set_process(false)
	game.is_preview=false;game.bind_input();game.settings.master=0.;game.apply_audio()
	event=game.endless_events
	check_gates()
	check_fire()
	await final_flow()
	await combat_art()
	check(done,"All interactions completed")
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null;game.queue_free()
	await create_timer(.55).timeout
	print("V97_FINALE ",JSON.stringify({"checks":checks,"facts":facts,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
