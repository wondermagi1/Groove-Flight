extends "res://tests/v65_expedition_review.gd"

func press_interact(repeat: bool=false) -> void:
	var input=InputMap.action_get_events("interact")[0].duplicate() as InputEventKey
	input.pressed=true
	input.echo=repeat
	root.push_input(input,true)
	input=input.duplicate()
	input.echo=false
	input.pressed=false
	root.push_input(input,true)

func click_button(id: String) -> void:
	var button: Button=game.ui.arsenal.content.find_child(id,true,false)
	check(is_instance_valid(button) and not button.disabled,"Enabled button: "+id)
	if not is_instance_valid(button) or button.disabled:return
	var point=button.get_global_rect().get_center()
	var move=InputEventMouseMotion.new()
	move.position=point
	root.push_input(move,true)
	for pressed in [true,false]:
		var event=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.position=point
		event.pressed=pressed
		root.push_input(event,true)

func check_hud(dimensions: Vector2i) -> void:
	root.size=dimensions
	root.content_scale_size=dimensions
	for inventory in [false,true]:
		game.settings.combat_panel_inventory=inventory
		game.settings.combat_panel_buffs=true
		game.ui.refresh()
		await frames(3)
		var tiles=game.ui.piano_tiles
		var board: Rect2=tiles.get_global_rect()
		var view: Vector2=tiles.get_viewport_rect().size
		var sequence: Control=game.ui.arsenal.content.get_node("FlightSequencer")
		check(absf(board.get_center().x-view.x*.5)<=.5 and board.end.y==view.y-14.,"Runway anchored bottom center")
		check(board.position.y>view.y*.55 and tiles.frame_style.bg_color.a<.25,"Clear central flight area and transparent track")
		check(not board.intersects(sequence.get_global_rect()) and not board.intersects(game.ui.arsenal.panel_rects.buffs),"Rhythm panel clears sequencer and buffs")
		if inventory:check(not board.intersects(game.ui.arsenal.panel_rects.inventory),"Inventory clears the rhythm panel")
		for lane in range(3):
			var key: Rect2=tiles.key_rect(lane)
			check(key.get_center().x==tiles.lane_rect(lane).get_center().x and key.size.x>=50.,"Aligned readable receptor")
			var touch=InputEventScreenTouch.new()
			touch.index=lane
			touch.position=board.position+key.get_center()
			touch.pressed=true
			root.push_input(touch,true)
			check(game.rhythm.down.get("touch:%d"%lane,-1)==lane,"Screen-space tap reaches the matching lane")
			touch=touch.duplicate()
			touch.pressed=false
			root.push_input(touch,true)
	game.settings.combat_panel_inventory=false
	game.settings.combat_panel_buffs=false

func run() -> void:
	if DisplayServer.get_name()!="headless": DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	root.size=Vector2i(1280,720)
	root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true
	game.simulation_only=true
	root.add_child(game)
	current_scene=game
	await frames(3)
	game.set_process(false)
	game.set_physics_process(false)
	game.is_preview=false
	game.bind_input()
	game.settings.master=0.
	game.apply_audio()
	start("jupiter")
	game.standard_music.compose(game.loadout)
	game.standard_music.begin(game.loadout)
	game.standard_music.set_process(false)
	game._sync_screen_music()
	game.ui.root_control.show()
	for stage in range(3):
		solve_sector()
		game.player=game.expedition.charted_dock(stage)
		game.simulation_only=false
		var clock=game.music.get_stream_playback()
		var song=game.planet_music.get_stream_playback()
		var at: float=game.music.timeline
		press_interact()
		await frames(3)
		game._sync_screen_music()
		check(game.state=="reward" and game.music.stream_paused and game.planet_music.stream_paused,"Dock opens and both clocks pause")
		if game.state!="reward":break
		press_interact(true)
		check(game.state=="reward","Holding the docking key does not immediately exit")
		if stage==1:
			var wallet=int(game.dust)
			var price=int(game.shop_offers[0].price)
			check(game.buy_offer(0),"Buy equipment before departing")
			await frames(2)
			click_button("WaveBoon_0")
			await frames(2)
			check(game.reward_taken and game.dust==wallet-price,"Boons and purchases both apply")
		if stage==2:
			game.open_editor()
			game.move_module(game.loadout.slots[2],0)
			game.close_editor()
			await frames(2)
			check(game.state=="reward" and game.editing_changed,"Dock retains workshop edits")
			press_interact()
		else:click_button("ArsenalContinue")
		await frames(2)
		game._sync_screen_music()
		check(game.state=="combat" and game.mission.done==stage+1 and game.expedition.dock_at(game.player)<0,"Depart once at the same route stage")
		check(game.music.timeline==at and game.music.get_stream_playback()==clock and not game.music.stream_paused,"Original clock resumes in place")
		check(song!=null and game.planet_music.get_stream_playback()==song and not game.planet_music.stream_paused,"Original track resumes in place")
		check(game.rewards.is_empty() and not game.choose_boon(0),"Departed berth cannot pay a second boon")
		if game.state!="combat":break
		game.simulation_only=true
	if game.state=="combat":
		game.simulation_only=false
		await check_hud(Vector2i(1280,720))
		await check_hud(Vector2i(1920,1080))
		if DisplayServer.get_name()!="headless":
			start("jupiter")
			intercept_storm_guards()
			game.simulation_only=false
			game.rhythm.forecast(game.loadout,elapsed,elapsed)
			game.camera.position=game.player
			game.camera.reset_smoothing()
			game.camera.force_update_scroll()
			game.background.set_shader_parameter("world_position",game.player)
			game.queue_redraw()
			game.ui.refresh()
			await frames(3)
			await RenderingServer.frame_post_draw
			check(root.get_texture().get_image().save_png("res://work/v90-rhythm-hud.png")==OK,"Combat HUD capture")
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null
	game.queue_free()
	# Allow the dummy audio thread to release its last mixed buffers.
	await create_timer(.55).timeout
	print("V90_DOCK_HUD ",JSON.stringify({"checks":checks,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
