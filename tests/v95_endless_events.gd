extends "res://tests/v65_expedition_review.gd"
const EVENTS=preload("res://scripts/endless_events.gd")
var event
var samples=0
var finished=false

func launch() -> void:
	game.simulation_only=true
	game.endless_order.assign(["lost_utopia","ripped_apart"])
	game.start_run(95,"",false,true)
	game.music.stop()
	game.music._running=false
	game.music._begin_pending=false
	game.music.hold(false)
	game.planet_music.stop()
	game.camera.position=game.player
	game.camera.reset_smoothing()
	game.camera.force_update_scroll()

func event_fixture(id: String,index: int=4) -> void:
	launch()
	game.wave=index-1
	event.bag=[id]
	game.begin_wave()
	check(event.id==id and game.wave==index,"Starts "+id+" on wave "+str(index))
	game.music.timeline=event.starts
	event.step(game,.016)

func rotation() -> Array:
	launch()
	var sequence=[]
	var previous=""
	for wave in range(1,41):
		if wave>1:game.begin_wave()
		check((event.id!="")== (wave%4==0),"Every fourth wave only "+str(wave))
		if event.id.is_empty():continue
		check(previous!=event.id,"No adjacent repeats")
		previous=event.id
		sequence.append(event.id)
		var rng_state=game.rng.state
		event.begin(game)
		check(event.id==previous and game.rng.state==rng_state,"Same wave cannot draw twice")
	check(_distinct(sequence.slice(0,5)) and _distinct(sequence.slice(5,10)),"Each bag uses all five events")
	return sequence

func verify_gameplay() -> void:
	var first=rotation()
	check(first==rotation(),"Event order reproducible for a run seed")
	facts.order=first
	event_fixture("performance",12)
	var score=game.rhythm.score
	score.record(1,event.starts-.001,0)
	score.record(0,event.starts,100)
	score.record(2,event.ends-.001,80)
	score.record(2,event.ends,0)
	check(event.earned==180 and event.possible==200,"Accuracy uses the half-open event interval")
	game.pause_game()
	var at=game.music.timeline
	event.step(game,20.)
	check(game.music.timeline==at and not event.resolved,"Paused event cannot expire")
	game.pause_game()
	game.endless_playlist.started=true
	game._endless_track_finished()
	check(game.music_track_id()=="ripped_apart" and event.possible==200 and event.attempted==1,"Track transition keeps this event")
	game.music.timeline=event.ends
	event.step(game,.016)
	event.step(game,.016)
	check(game.dust==36 and event.completed==1 and event.bonus_dust==36,"Exact threshold pays once")
	game.music.timeline=game.wave_start+game.wave_profile().seconds+.01
	game.check_wave()
	check(game.state=="reward" and game.endless_rewards.offers.size()==3 and game.dust==36+game.wave_supply,"Mythic offer and normal supply both preserved")
	check(game.choose_endless_reward(0) and game.continue_wave() and game.wave==13 and event.id.is_empty(),"Return from shop without re-rolling")
	event_fixture("performance")
	game.music.timeline=event.ends
	event.step(game,.01)
	check(game.dust==0 and event.completed==0,"Empty segment cannot grant a free bonus")
	event_fixture("performance")
	var hold=note("hold",[1],3.)
	hold.end=6.;hold.hold=3.;hold.sustain_steps=[0.,1.,2.,3.];hold.next_mark=0
	game.rhythm.notes.assign([hold]);game.rhythm.salvos.clear()
	game.rhythm.press(1,3.,"K")
	game.rhythm.advance(4.)
	game.rhythm.release(1,4.4,"K")
	game.rhythm.advance(6.4)
	check(event.earned==200 and event.possible==400,"Interrupted sustain retains two earned marks of four")
	game.music.timeline=event.ends
	event.step(game,.01)
	check(game.dust==0,"Below-target accuracy gets no payout")
	event_fixture("treasure")
	check(event.gems.size()==22 and game.pickups.is_empty(),"Treasure does not enter automatic pickup banking")
	game.player=event.gems[0];event.step(game,.01)
	check(game.dust==3 and game.picked==3 and event.collected==1,"Only flown-through tokens enter the wallet")
	game.music.timeline=event.ends
	event.step(game,.016)
	check(event.gems.is_empty() and event.bonus_dust==3 and game.dust==3,"Unclaimed tokens vanish")
	event_fixture("treasure")
	for gem in event.gems.duplicate():
		game.player=gem;event.step(game,.016)
	check(event.resolved and game.dust==66 and game.picked==66,"All tokens can be collected exactly once")
	event_fixture("meteor")
	var rock=event.rocks[0]
	var contact=rock.start+rock.velocity*.85
	game.invulnerable=0.
	game.player=contact
	var health=game.health
	game.music.timeline=rock.launch-.1
	event.step(game,.016)
	check(game.health==health and rock.at==rock.start,"Meteor preview is harmless")
	game.music.timeline=rock.launch+.5
	event.step(game,.016)
	game.music.timeline=rock.launch+1.2
	event.step(game,.016)
	check(game.health<health and game.receipt.death_reason=="陨石风暴","Swept meteor collision uses normal damage")
	game.music.timeline=event.ends
	event.step(game,.016)
	check(game.dust==20 and event.rocks.is_empty(),"Survive storm and clear hazards")
	event_fixture("gravity")
	var previous=event.wells[0]
	game.music.timeline=event.starts+3.
	event.step(game,.016)
	check(previous.distance_to(event.wells[0])>300.,"Gravity wells move")
	check(event.drift(game.player,game.music.timeline).length()>5.,"Passing wells do not cancel for a stationary ship")
	game.player=event.wells[0]+Vector2(65.,0.)
	var pull=event.drift(game.player,game.music.timeline)
	check(pull.x<0. and pull.length()<=190. and event.drift(Vector2(2000.,0.),game.music.timeline)==Vector2.ZERO,"Local bounded attraction leaves escape speed")
	var initial=game.player
	game._physics_process(.04)
	check(game.player.x<initial.x,"Actual flight path bends toward the moving well")
	game.dash(Vector2.RIGHT)
	initial=game.player
	game._physics_process(.04)
	check(is_equal_approx(game.player.x-initial.x,58.),"Dashing ignores gravity")
	game.finish_run(false)
	check(game.dust==0 and event.wells.is_empty() and event.completed==0,"Death cancels the bonus")
	event_fixture("bounty")
	var elite=game.spawn_enemy("elite",Vector2(0,-260))
	event.step(game,.016)
	check(event.target_uid<0 and not elite.has("bounty"),"Elite slot remains independent")
	var target=game.spawn_enemy("mote",Vector2(0.,-400.))
	var hp=target.hp
	event.step(game,.016)
	check(event.target_uid==target.uid and target.hp>hp and event.guide(game)==target.at,"Visible marked target and bearing")
	target.warned_entry=true
	game.endless_pursuit.track(game)
	check(absf(target.maneuver.endless_goal.x-game.player.x)>100.,"Marked target banks across the pilot's course")
	game.hurt_enemy(target,99999.,"pulse")
	game.hurt_enemy(target,99999.,"pulse")
	check(event.resolved and game.dust==36 and event.completed==1,"Only a real kill awards the bounty once")
	event_fixture("bounty")
	target=game.spawn_enemy("mote",Vector2(-375.,-140.))
	hp=target.max_hp
	event.step(game,.016)
	game.music.timeline=event.ends
	event.step(game,.016)
	check(not target.has("bounty") and target.max_hp==hp and game.dust==0,"Expired target returns to base stats")
	start("mercury")
	check(event.id.is_empty() and event.attempted==0 and event.bonus_dust==0,"New campaign has no Endless event state")

func verify_scene() -> void:
	for id in EVENTS.NAMES:
		event_fixture(id)
		game.music.timeline=event.starts+.55
		game.rhythm_tick()
		game.spawn_wave_group(12,"radial_bloom")
		game.music.timeline=event.starts+1.5
		game._process(.05)
		if id=="gravity":
			game.music.timeline=event.starts+2.5
			game._process(.05)
		game.simulation_only=false
		game.ui.root_control.show()
		game.ui.refresh()
		await frames(5)
		var panels=game.ui.root_control.get_children().filter(func(child):return child.get_script()==preload("res://scripts/endless_event_view.gd") and child.is_visible_in_tree())
		check(panels.size()==1,"Exactly one in-game objective visible for "+id)
		var tiles=game.ui.piano_tiles
		check(tiles.frame_style.bg_color.a==0. and game.binding_name("rhythm_a")=="J" and game.binding_name("rhythm_c")=="L","Transparent piano and existing bindings")
		check(not event.resolved and event.active(game.music.timeline),"Timed event remains active")
		if id=="bounty":check(event.target_uid>=0 and game.by_id.has(event.target_uid),"Real warned group supplies the target")
		if DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://work"))
			check(root.get_texture().get_image().save_png("res://work/v95-"+id+".png")==OK,"Render "+id)
		if id=="bounty":
			game.pause_game()
			await frames(2)
			game.pause_game()
			await frames(3)
			check(event.attempted==1 and game.by_id.has(event.target_uid),"Resuming preserves the marked ship")
			game.hurt_enemy(game.by_id[event.target_uid],99999.,"pulse")
			game.finish_run(false)
			await frames(4)
			var labels=game.ui.root_control.find_children("*","Label",true,false)
			check(labels.any(func(label):return label.is_visible_in_tree() and label.text.contains("随机事件完成 1 / 1") and label.text.contains("星屑 +36")),"Real results show completed events and bonus")
		samples+=1
	finished=true

func run() -> void:
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	root.size=Vector2i(1600,900);root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false);game.set_physics_process(false);game.fx.set_process(false)
	game.is_preview=false;game.bind_input();game.settings.master=0.;game.apply_audio()
	event=game.endless_events
	verify_gameplay()
	await verify_scene()
	check(samples==5 and finished and checks>150,"All event scenarios completed")
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null;game.queue_free()
	await create_timer(.55).timeout
	print("V95_EVENTS ",JSON.stringify({"checks":checks,"facts":facts,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
