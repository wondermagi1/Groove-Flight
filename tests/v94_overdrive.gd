extends "res://tests/v65_expedition_review.gd"

const RESULTS=preload("res://scripts/run_results.gd")
const DRIVE=preload("res://scripts/rhythm_overdrive.gd")
const METER=preload("res://scripts/overdrive_meter.gd")
var report_complete=false

func key(code: Key,repeat: bool=false) -> void:
	for down in [true,false]:
		var event=InputEventKey.new()
		event.physical_keycode=code
		event.keycode=code
		event.pressed=down
		event.shift_pressed=code==KEY_SHIFT and down
		event.echo=down and repeat
		root.push_input(event,true)

func endless() -> void:
	game.simulation_only=true
	game.endless_order.assign(["lost_utopia","ripped_apart"])
	game.start_run(94,"",false,true)
	game.music.stop()
	game.music._running=false
	game.music._begin_pending=false
	game.music.hold(false)
	game.planet_music.stop()

func verify_judgements() -> void:
	start("mercury")
	var gate=game.rhythm
	var drive=game.overdrive
	gate.reset(0.,true)
	gate.notes.append(note("tap",[0],1.))
	gate.press(0,.94,"J")
	check(drive.energy==0,"An early contact does not charge twice")
	gate.advance(1.)
	gate.release(0,1.,"J")
	check(drive.energy==1,"Final tap Perfect awards once")
	var held=note("hold",[1],2.)
	held.end=4.;held.hold=2.;held.sustain_steps=[0.,1.,2.];held.next_mark=0
	gate.notes.append(held)
	gate.press(1,2.,"K")
	gate.advance(3.)
	check(drive.energy==1 and gate.score.run_possible==300,"Sustain ticks count as marks only")
	gate.advance(4.)
	gate.release(1,4.,"K")
	check(drive.energy==2 and gate.score.run_earned==400,"Perfect tail charges once")
	gate.notes.append(note("chord",[0,2],5.))
	gate.press(0,5.,"J")
	check(drive.energy==2,"Partial chord is not a Perfect")
	gate.press(2,5.,"L")
	gate.advance(5.)
	gate.release(0,5.,"J")
	gate.release(2,5.,"L")
	gate.notes.append(note("tap",[0],5.5))
	gate.press(0,5.5,"J");gate.advance(5.5);gate.release(0,5.5,"J")
	check(drive.energy==5 and gate.best_combo==4,"Fourth consecutive Perfect adds a bonus")
	gate.notes.append(note("tap",[0],6.))
	gate.advance(6.31)
	gate.notes.append(note("tap",[0],7.))
	gate.press(0,7.18,"J");gate.advance(7.18);gate.release(0,7.18,"J")
	check(drive.energy==5 and not game.activate_overdrive(),"Miss and Excellent preserve energy without charging")
	check(gate.score.run_earned==680 and gate.score.run_possible==800,"Accuracy counts all marks through the incomplete last window")
	gate.score.advance(18.)
	check(gate.score.ammo_history.size()==4 and is_equal_approx(gate.score.ammo_history[2],.7) and is_equal_approx(gate.score.ammo_history[3],.7),"Ammo carries an empty segment after the drop limit")
	gate.score.record(0,19.,100)
	gate.score.reward_bonus=.2
	gate.score.advance(24.)
	check(is_equal_approx(gate.score.ammo_history[-1],1.2),"Ammo curve includes the actual bonus")
	var damage=RESULTS.damage_breakdown({"a":{"kind":"pulse","damage":35.,"overkill":900.},"b":{"kind":"pulse","damage":25.},"c":{"kind":"beam","damage":40.},"d":{"kind":"chain","damage":0.}})
	check(damage.rows.size()==2 and damage.total==100. and damage.rows[0].kind=="pulse" and is_equal_approx(damage.rows[0].share,.6),"Merge UIDs and discard overkill and empty slots")
	check(RESULTS.damage_breakdown({}).rows.is_empty(),"No division by zero on an empty run")

func verify_controls() -> void:
	endless()
	var drive=game.overdrive
	var score=game.rhythm.score
	check(game.binding_name("dash")=="Space" and game.binding_name("overdrive")=="Shift","Separate default dash and overdrive")
	check(score.ammo_history==[1.] and score.run_possible==0 and drive.energy==0,"New run resets all counters")
	for i in 20:drive.judge({"at":0.,"grade":"perfect"},i+1)
	check(drive.ready() and drive.energy==DRIVE.CAPACITY,"Full energy is capped and waits")
	game.music.timeline=2.
	game.pause_game()
	key(KEY_SHIFT)
	check(drive.ready() and drive.activations==0,"Pause blocks activation")
	game.pause_game()
	key(KEY_SHIFT,true)
	check(drive.ready(),"Key echo ignored")
	game.standard_music._begin_pending=true
	check(not game.activate_overdrive(),"No spending energy during load")
	game.standard_music._begin_pending=false
	key(KEY_SHIFT)
	check(drive.active(2.) and drive.activations==1 and drive.energy==0 and game.dash_cooldown==0.,"Real Shift event triggers once without dashing")
	key(KEY_SHIFT)
	drive.judge({"at":7.999,"grade":"perfect"},8)
	check(drive.energy==0 and drive.activations==1 and not drive.active(1.999) and drive.active(7.999) and not drive.active(8.),"Six-second half-open window, no stacking")
	check(drive.pulse([{"due":3.,"accent":true}],3.)==1. and drive.pulse([],3.8)==0.,"Visual pulse follows calibrated song cues")
	var sustained=[{"due":3.,"end":6.,"sustain_steps":[0.,1.,2.,3.]}]
	check(drive.pulse(sustained,4.)>.6 and drive.pulse(sustained,4.4)==0.,"Long sustain positions drive the same visual pulse")
	check(drive.pulse([{"kind":"roll","due":3.,"end":3.4}],3.4)>.6,"Roll completion pulses independently")
	game.pause_game()
	await frames(2)
	check(game.music.timeline==2. and drive.active(2.),"Pause does not consume remaining time")
	game.pause_game()
	for id in ["ripped_apart","lost_utopia"]:
		game.endless_playlist.started=true
		game._endless_track_finished()
		check(game.music_track_id()==id and drive.active(2.) and drive.activations==1,"Track switch and loop preserve the burst")
	drive.judge({"at":8.,"grade":"perfect"},1)
	check(drive.energy==1,"Charge resumes at expiry")
	game.music.timeline=8.
	game.capture_binding("overdrive")
	key(KEY_J)
	check(game.binding_capture=="overdrive" and game.binding_name("overdrive")=="Shift","Conflicting piano binding rejected")
	key(KEY_E)
	drive.energy=DRIVE.CAPACITY
	key(KEY_SHIFT)
	check(drive.ready() and game.binding_name("overdrive")=="E","Changing bindings retires the old action key")
	key(KEY_E)
	check(drive.active(8.) and drive.activations==2,"Rebound key can activate a new window")
	game.settings.input_bindings.overdrive=KEY_SHIFT
	game.apply_input_bindings()
	game.bind_input()
	game.settings.input_bindings={"dash":KEY_SHIFT}
	game.apply_input_bindings()
	check(game.binding_name("dash")=="Shift" and game.binding_name("overdrive")=="E","Existing remapped dash keeps Shift")
	game.settings.input_bindings.clear()
	game.bind_input()
	game.resync_pending()
	check(drive.active(8.) and drive.activations==2,"Rescheduling after edits preserves the burst")
	game.begin_wave()
	check(drive.active(8.) and drive.activations==2,"Following wave keeps state")

func verify_damage() -> void:
	endless()
	game.loadout.reset();game.loadout.modules.clear();game.loadout.slots.fill(-1)
	game.loadout.add_module("pulse",8)
	game.refresh_loadout_stats()
	var event: Dictionary=game.loadout.schedule(0)[0]
	event.merge({"rhythm_authorized":true,"rhythm_scored_auto":true,"rhythm_track":1,"rhythm_ratio":1.,"crit_chance":0.,"damage":10.},true)
	game.overdrive.energy=DRIVE.CAPACITY
	game.music.timeline=1.
	check(game.activate_overdrive(),"Endless activation")
	game.music.timeline=7.05
	for at in [.999,1.,6.999,7.]:
		event.deadline=at
		game.bullets.clear()
		game.dispatch_trigger(event)
		var expected=13. if at>=1. and at<7. else 10.
		check(not game.bullets.is_empty() and is_equal_approx(game.bullets[0].damage,expected),"Use scheduled landing, not delayed frame: "+str(at))
		check(game.bullets.size()==game.full_salvo_count(event) and event.damage==10.,"No extra bullets or mutation of source")
	game.endless_rewards.owned.assign(["steady_feed"])
	event.deadline=6.
	event.rhythm_ratio=.5
	game.bullets.clear()
	game.dispatch_trigger(event)
	check(is_equal_approx(game.bullets[0].damage,14.3) and game.bullets.size()==floori(game.full_salvo_count(event)*.5),"Steady feed stacks once and half ammo remains half")
	check(game.rhythm_voices.play_log.is_empty(),"No new weapon voice")

func verify_campaign() -> void:
	start("mercury")
	solve_sector()
	game.player=game.expedition.docks[0].at
	var drive=game.overdrive
	var at=float(game.music.timeline)
	game.rhythm.score.record(0,at,80)
	drive.energy=DRIVE.CAPACITY
	check(game.activate_overdrive() and drive.active(at),"Campaign activation")
	check(game.open_expedition_dock(),"Enter the real campaign shop mid-burst")
	game._process(9.)
	check(game.music.timeline==at and drive.active(at) and game.run_shop_seconds==9.,"Shopping time excluded from burst")
	check(game.continue_wave() and drive.active(at) and game.rhythm.score.run_earned==80,"Campaign departure preserves timing and score")
	game.pause_game()
	game.simulation_only=false
	game.ui.root_control.show()
	game.show_settings()
	await frames(3)
	var binding=game.ui.binding_buttons.overdrive
	binding.pressed.emit()
	key(KEY_SPACE)
	check(game.binding_capture=="overdrive" and "已占用" in binding.text,"Settings reject the reserved dash key in place")
	key(KEY_E)
	check(game.binding_capture.is_empty() and binding.text.ends_with(" E"),"Settings reflect a new key immediately")
	game.ui.binding_buttons.dash.pressed.emit()
	key(KEY_E)
	check("已占用" in game.ui.binding_buttons.dash.text,"Other actions cannot silently take over the burst")
	key(KEY_ESCAPE)
	check(game.state=="settings" and game.binding_name("dash")=="Space","Cancel capture without closing settings")
	game.close_settings()
	check(game.state=="paused" and drive.active(at),"Returning from settings does not discard the burst")
	game.pause_game()
	await frames(3)
	check(ui_node("OverdriveMeter").key_name=="E","New binding displayed in battle")
	game.settings.input_bindings.clear()
	game.bind_input()

func capture(id: String) -> void:
	await frames(4)
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://work/v94-"+id+".png")==OK,"Render "+id)

func ui_node(id: String) -> Control:
	# On a refresh the previous HUD is hidden and queued for deletion for one
	# frame. Godot gives the new sibling a generated name in that case.
	if id=="OverdriveMeter":
		for child in game.ui.root_control.get_children():
			if child.get_script()==METER and child.visible:return child
	return game.ui.root_control.find_child(id,true,false)

func verify_report() -> void:
	var report=ui_node("RunResults")
	var bounds=report.get_parent().get_global_rect()
	var viewport=report.get_viewport_rect()
	check(viewport.grow(1.).encloses(bounds),"Report fits "+str(viewport.size))
	var actions=ui_node("ResultActions")
	for button in actions.get_children():
		check(bounds.encloses(button.get_global_rect()) and button.is_visible_in_tree(),"Action is immediately reachable: "+button.text)
	check(ui_node("ResultAccuracy").text==("暂无" if not game.rhythm.score.run_possible else "%.1f%%"%(100.*game.rhythm.score.run_earned/game.rhythm.score.run_possible)),"Accuracy matches the resolved score")
	check(ui_node("ResultBestCombo").text==str(game.rhythm.best_combo) and ui_node("ResultOverdrive").text=="%d 次"%game.overdrive.activations,"Run totals shown")
	check(ui_node("AmmoHistory").samples==game.rhythm.score.ammo_history,"All ammo samples rendered")
	check(is_equal_approx(float(ui_node("AmmoHistory").elapsed),game.run_total_seconds-game.run_shop_seconds),"Tail music cannot shift chart length")

func verify_hud() -> void:
	endless()
	# Follow the first real chart until the player can activate the burst.
	for step in 600:
		game.music.timeline=step*.025
		game.rhythm_tick()
		for n in game.rhythm.notes.duplicate():
			if n.status not in ["pending","rolling"] or game.rhythm.input_due(n)>game.music.timeline:continue
			for lane in n.required:
				if game.rhythm.accepts_lane(n,lane):
					var source=str(n.id)+str(lane)
					game.rhythm_press(lane,source)
					if n.kind!="hold" and n.kind!="chord":game.rhythm_release(source)
					if n.kind=="roll":break
		for n in game.rhythm.notes.duplicate():
			if n.status in ["fired","miss"]:
				for lane in n.required:game.rhythm_release(str(n.id)+str(lane))
		if game.overdrive.ready():break
	check(game.overdrive.ready() and game.rhythm.perfects>=10,"Lost Utopia can charge via the production input path")
	game.bullets.clear()
	game.camera.position=game.player
	game.camera.reset_smoothing()
	game.camera.force_update_scroll()
	for i in 12:
		game.spawn_enemy("mote",Vector2.from_angle(i*TAU/12.)*(350.+i*6.))
	game._process(.016)
	game.simulation_only=false
	game.ui.root_control.show()
	game.ui.refresh()
	await capture("ready")
	var meter=ui_node("OverdriveMeter")
	check(not meter.get_global_rect().intersects(game.ui.piano_tiles.get_global_rect()),"Meter clears the piano")
	var point=meter.get_global_rect().get_center()
	for down in [true,false]:
		var click=InputEventMouseButton.new()
		click.button_index=MOUSE_BUTTON_LEFT;click.pressed=down;click.position=point
		root.push_input(click,true)
	check(game.overdrive.activations==1,"Clicking a full meter starts the burst")
	game.music.timeline+=.1
	game.rhythm_song_absolute=game.music.timeline
	game._process(.016)
	check(game.overdrive_pulse>.5 and game.background.get_shader_parameter("overdrive")>0.,"Ship, keys and stars receive the same cue")
	await capture("burst")
	game.settings.reduced_fx=true
	game._process(.016)
	check(game.overdrive_pulse==0.,"Reduced FX suppresses rhythmic flashes")
	game.settings.reduced_fx=false
	for dimensions in [Vector2i(1280,720),Vector2i(1920,1080)]:
		root.size=dimensions;root.content_scale_size=dimensions
		await frames(2)
		game.settings.combat_panel_inventory=true
		game.settings.combat_panel_buffs=true
		game.ui.refresh()
		await frames(4)
		var rect=ui_node("OverdriveMeter").get_global_rect()
		for panel in ["sequencer","buffs","inventory"]:
			check(not rect.intersects(game.ui.arsenal.panel_rects[panel]),"Meter clears "+panel)
	game.settings.combat_panel_inventory=false
	game.settings.combat_panel_buffs=false
	# Mixed result fixture. Feed real score and damage paths, including overkill.
	for i in range(game.rhythm.score.window,12):
		for lane in 3:
			var grade=["perfect","excellent","miss","perfect","general","perfect","excellent"][(i+lane)%7] if i<9 else "perfect"
			game.rhythm.grade_counts[grade]+=1
			game.rhythm.score.record(lane,i*6.+4.,GATE.POINTS.get(grade,0))
		game.rhythm.score.advance((i+1)*6.)
	game.music.timeline=74.2
	for i in 10:
		game.hurt_enemy(game.enemies[i],10000.,["pulse","missile","sweep_laser","pulse","beam"][i%5],{"uid":i})
	game.run_shop_seconds=14.
	game.finish_run(false)
	await capture("endless")
	verify_report()
	check(ui_node("ResultDamage").get_child_count()>4,"Multiple damage sources displayed")
	game.music.timeline+=3.
	root.size=Vector2i(1280,720);root.content_scale_size=root.size
	game.settings.text_scale=1.2
	game.ui.refresh()
	await capture("compact")
	verify_report()
	game.simulation_only=true
	key(KEY_R)
	check(game.state=="combat" and game.endless_run and game.overdrive.activations==0 and game.rhythm.score.run_possible==0,"Retry via R starts a fresh run")
	game.settings.text_scale=1.
	start("mercury")
	game.simulation_only=false
	var pending=note("hold",[1],0.)
	game.rhythm.notes.assign([pending])
	game.rhythm.press(1,0.,"K")
	game.finish_run(false)
	game.rhythm_release("K")
	await capture("empty")
	verify_report()
	check(game.rhythm.misses==0 and ui_node("ResultAccuracy").text=="暂无","Late release over the empty result does not fabricate a miss")
	game.simulation_only=true
	start("mercury")
	game.simulation_only=false
	game.finish_run(true)
	await capture("victory")
	verify_report()
	ui_node("ResultActions").get_child(0).pressed.emit()
	check(game.state in ["solar","doctrine","combat"],"Campaign victory advances to the next route")
	report_complete=true

func run() -> void:
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	root.size=Vector2i(1280,720);root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false);game.set_physics_process(false);game.fx.set_process(false)
	game.is_preview=false;game.bind_input();game.settings.master=0.;game.apply_audio()
	verify_judgements()
	await verify_controls()
	verify_damage()
	await verify_campaign()
	await verify_hud()
	check(report_complete,"Completed report navigation and all UI scenarios")
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null;game.queue_free()
	await create_timer(.4).timeout
	print("V94_OVERDRIVE ",JSON.stringify({"checks":checks,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
