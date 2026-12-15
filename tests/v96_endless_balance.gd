extends "res://tests/v95_endless_events.gd"
const RULES=preload("res://scripts/endless_progression.gd")
var passed=false

func dock() -> void:
	if game.BALANCE.endless_gate(game.wave):
		game.music.timeline=game.wave_start+float(game.wave_profile().seconds)-.1
		for ship in game.enemies:
			if ship.kind=="boss":game.hurt_enemy(ship,ship.max_hp,"pulse")
	else:game.music.timeline=game.wave_start+float(game.wave_profile().seconds)+.01
	game.check_wave()
	if game.finale_pending:check(game.resolve_finale(true),"Choose to shop after the final boss")

func check_loop() -> void:
	launch()
	var counts=[0,0,0]
	var least=999
	var most=0
	for index in range(1,121):
		dock()
		var offers=game.endless_rewards.offers
		var count=offers.size()+game.rewards.size()
		least=mini(least,count)
		most=maxi(most,count)
		check(game.wave==index and game.state=="reward" and count==3 and not game.continue_wave(),"Three choices required on wave "+str(index))
		if count!=3:return
		var rows=game.shop_offers
		check(rows.size()==6 and _distinct(rows.map(func(row):return row.id)),"Unique inventory "+str(index))
		check(rows[0].price+rows[4].price<=game.wave_supply and game.C.item(rows[4].id).category=="defense","Affordable weapon and defense pair "+str(index))
		if not offers.is_empty():
			counts[2 if index%6==0 else 1]+=1
			check(_distinct(offers) and game.choose_endless_reward(0) and not game.choose_endless_reward(1),"Exclusive choice once "+str(index))
		else:
			counts[0]+=1
			var initial=game.rewards.duplicate(true)
			check(initial.map(func(x):return x.group)==[0,1,2] and _distinct(initial.map(func(x):return x.id)),"All paths "+str(index))
			if index==1:
				var wallet=game.dust
				var state=game.rng.state
				check(game.redraw_endless_boons() and not game.redraw_endless_boons(),"One free redraw")
				check(game.rng.state==state and game.shop_offers==rows and game.dust==wallet,"Redraw independent of economy")
				for i in 3:check(initial[i].id!=game.rewards[i].id,"Fresh option "+str(i))
			var selected=game.rewards[index%3]
			var before=game.dust if selected.key=="dust" else game.stats_snapshot[selected.key]
			check(game.choose_boon(index%3) and not game.choose_boon(0),"Exactly one choice "+str(index))
			var after=game.dust if selected.key=="dust" else game.stats_snapshot[selected.key]
			check(is_equal_approx(float(after-before),selected.value),"Actual grant equals preview "+str(index))
		if index in [3,4]:check(rows[3].id=="westwind","Featured item preserved")
		check(game.continue_wave(),"Continue "+str(index))
		game.music.hold(false)
	facts.loop={"normal_special_mythic":counts,"min":least,"max":most}
	check(game.wave==121 and game.endless_rewards.owned.size()==12,"All twelve distinct buffs obtained")
	check(counts==[88,12,20],"After collecting all special buffs, normal choices resume")
	var clone=game.loadout.clone()
	check(clone.stats()==game.loadout.stats() and clone.endless_grants==game.loadout.endless_grants,"Clone preserves upgrades")
	start("mercury")
	check(game.loadout.endless_grants.is_empty() and game.endless_rewards.owned.is_empty(),"No campaign carryover")

func check_economy() -> void:
	launch()
	var stock={}
	var rng=RandomNumberGenerator.new()
	rng.seed=96
	var tags=RULES.equipment(game.loadout)
	var draws=0
	var best_pair=999
	var worst_pair=0
	for wave in [1,2,4,6,12,15,37,100]:
		var safe=true
		for turn in 40:
			var offers=game.loadout.make_shop(rng,wave,[],3,3,1.,"",-1,true)
			if offers.size()!=6:
				safe=false
				break
			var pair=offers[0].price+offers[4].price
			if wave==1:
				best_pair=mini(best_pair,pair)
				worst_pair=maxi(worst_pair,pair)
			if pair>RULES.supply(wave):safe=false
			for i in 6:
				var row=game.C.item(offers[i].id)
				if (row.category=="weapon")!=(i<3):safe=false
				if i==3 and row.category!="mod" or i==4 and row.category!="defense":safe=false
				if i==5 and row.category!=("core" if wave>=4 and wave%2==0 else "rhythm"):safe=false
				if not RULES.usable(row,tags) or RULES.price(row,wave)!=offers[i].price:safe=false
				if row.category=="weapon":stock[row.id]=true
			draws+=1
		check(safe,"Equipment roles, prices and useful parts on wave "+str(wave))
	facts.samples={"shops":draws,"opening_pair":[best_pair,worst_pair],"weapons":stock.size()}
	check(stock.size()==38,"All current weapons reachable without buying another type first")
	for id in ["r_coda","mod_pulse_6","r_double_time","r_triplet","r_pulse_clock","r_drone_chorus","mod_pulse_2","m_chain_inductor"]:
		check(not RULES.usable(game.C.item(id),tags),"Reject inactive or incompatible "+id)
	check(game.loadout.add_module("chain")>0 and RULES.usable(game.C.item("m_chain_inductor"),RULES.equipment(game.loadout)),"New loadout opens matching parts")
	for row in game.C.playable_weapons():
		check(RULES.price(row,100)==RULES.price(row,15) and RULES.price(row,100)<=RULES.supply(100),"Long-run price cap "+row.id)
	dock()
	game.choose_boon(0)
	game.dust=500
	game.toggle_offer_lock(0);game.toggle_offer_lock(3)
	var prior=game.shop_offers.duplicate(true)
	check(game.shop_reroll() and game.dust==488 and game.shop_reroll_cost==18,"Reroll charge and next cost")
	check(prior[0]==game.shop_offers[0] and prior[3]==game.shop_offers[3] and game.C.item(game.shop_offers[4].id).category=="defense","Lock preserves slots and role of replacements")
	for i in 5:game.shop_reroll()
	check(game.shop_reroll_cost==48,"Reroll cost bounded")
	var offer=game.shop_offers[4]
	var wallet=game.dust
	check(game.buy_offer(4) and game.dust==wallet-offer.price and not game.buy_offer(4),"Pay exact price once")

func check_limits() -> void:
	launch()
	game.wave=40
	for key in RULES.UPGRADES:
		if key!="dust":
			game.loadout.endless_grants[key]={"count":RULES.UPGRADES[key][3],"value":0.,"temporary":0.,"name":key}
	game.stats_snapshot.crit_chance=.25
	var choices=RULES.choices(game)
	check(choices.size()==3 and choices[0].temporary and choices[1].temporary and choices[2].key=="dust","Capped groups retain usable options")
	var before=game.loadout.stats()
	RULES.grant(game,choices[0])
	check(is_equal_approx(game.loadout.stats().bullet_multiplier,before.bullet_multiplier+.2),"Temporary effect applied")
	RULES.expire(game.loadout)
	check(game.loadout.stats()==before,"Temporary effect expires")
	game.endless_rewards.owned.assign(game.ENDLESS_REWARDS.BUFFS.keys().slice(0,11))
	game.endless_rewards.offer_wave(69,game.rng)
	game.state="reward";game.health=8.;game.dust=0
	check(game.choose_endless_reward(2) and game.health==10. and game.dust==24,"Last special choices include actual repair and converted surplus")
	game.endless_rewards.offer_wave(6,game.rng,1)
	check(not game.endless_rewards.offers.has("phase_lattice"),"No cross-track mythic on a single track")
	var damaged=ConfigFile.new()
	damaged.set_value("endless","wave",["bad"])
	damaged.set_value("endless","score",INF)
	damaged.set_value("endless","seconds",12.25)
	game.restore_endless_record(damaged)
	check(game.endless_record=={"wave":0,"score":0,"seconds":12.25},"Legacy invalid record fields read independently")

func check_pressure() -> void:
	launch()
	var curves={}
	for index in [1,2,3,4,6,7,12,24,37,80,100]:
		game.wave=index
		game.planet_rules=game._endless_rules(index)
		var heavy=0
		for batch in 8:
			if RULES.arrival_kind(index,batch,95) not in ["mote","dart"]:heavy+=1
		var armor=game.spawn_enemy("armor",Vector2(0,-600))
		var hp=snappedf(float(armor.max_hp),.01)
		check(heavy==clampi(index-1,0,6),"Controlled heavy share "+str(index))
		check(is_equal_approx(float(armor.max_hp),86.*game.planet_rules.hp_scale),"Only one HP curve "+str(index))
		curves[index]=[heavy,hp,RULES.supply(index)]
	facts.pressure=curves
	check(curves[37][1]<curves[80][1] and curves[80]==curves[100],"Extreme endurance climbs past wave 37, then stabilizes")

func press(button: Control) -> void:
	var point=button.get_global_rect().get_center()
	for down in [true,false]:
		var click=InputEventMouseButton.new()
		click.position=point;click.button_index=MOUSE_BUTTON_LEFT;click.pressed=down
		root.push_input(click,true)

func snapshot_ui(id: String) -> void:
	await frames(5)
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://work"))
	check(root.get_texture().get_image().save_png("res://work/v96-"+id+".png")==OK,"Save "+id)

func verify_choices() -> void:
	launch()
	game.settings.text_scale=1.2
	game.simulation_only=false
	game.ui.root_control.show()
	dock()
	await snapshot_ui("boons-compact")
	var host=game.ui.root_control
	var refresh=host.find_child("RedrawBoons",true,false)
	check(is_instance_valid(refresh) and not refresh.disabled,"Redraw action ready")
	press(refresh)
	await frames(5)
	check(game.boon_redrawn and host.find_child("RedrawBoons",true,false).disabled,"Redraw consumed by mouse")
	for i in 3:
		var card=host.find_child("WaveBoon_%d"%i,true,false)
		for label in card.find_children("*","Label",true,false):
			check(card.get_global_rect().encloses(label.get_global_rect()),"Inside card "+label.text)
	game.settings.text_scale=1.
	root.size=Vector2i(1600,900);root.content_scale_size=root.size
	game.ui.refresh()
	await snapshot_ui("boons")
	var selected=game.rewards[1]
	press(host.find_child("WaveBoon_1",true,false))
	await snapshot_ui("shop")
	check(game.reward_taken and game.wave_choice==selected.detail and game.ui.arsenal.content.has_node("WaveChoice"),"Click applies selected stat and displays confirmation")
	check(is_instance_valid(host.find_child("ArsenalContinue",true,false)) and not host.find_child("ArsenalContinue",true,false).disabled,"Can continue from actual shop")
	passed=true

func run() -> void:
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	root.size=Vector2i(1280,720);root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false);game.set_physics_process(false);game.fx.set_process(false)
	game.is_preview=false;game.bind_input();game.settings.master=0.;game.apply_audio()
	check_loop()
	check_economy()
	check_pressure()
	check_limits()
	await verify_choices()
	check(passed and checks>800,"All scenarios finished")
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null;game.queue_free()
	await create_timer(.55).timeout
	print("V96_BALANCE ",JSON.stringify({"checks":checks,"facts":facts,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
