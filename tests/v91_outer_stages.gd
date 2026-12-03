extends "res://tests/v65_expedition_review.gd"

func check_missed_objective(id: String) -> void:
	start(id)
	var m=game.mission
	ticks(2.)
	check(is_inf(m.active_deadline()),id+" travel leaves the full minute available")
	game.player=m.objective_position(game)
	ticks(.05)
	var deadline: float=m.active_deadline()
	check(is_equal_approx(deadline-elapsed,60.),id+" arrival starts a full minute")
	game.player=Vector2.ZERO
	game.pause_game()
	var at: float=game.music.timeline
	game._process(.1)
	check(game.state=="paused" and game.music.timeline==at and m.active_deadline()==deadline,id+" pause preserves the mission clock")
	game.pause_game()
	elapsed=deadline+.02
	game.music.timeline=elapsed
	m.step(game)
	check(game.state=="defeat" and m.failed and m.done==0 and game.expedition.docks.is_empty(),id+" missed objective cannot unlock supply")
	check(game.receipt.death_reason.contains(m.TIMEOUT_REASONS[m.role()]),id+" results identify the missed objective")

func capture_berth() -> void:
	start("saturn")
	solve_sector()
	game.player=game.expedition.docks[0].at+Vector2(104.,71.)
	game.camera.position=game.player
	game.camera.reset_smoothing()
	game.camera.force_update_scroll()
	game.background.set_shader_parameter("world_position",game.player)
	game.simulation_only=false
	game.rhythm.forecast(game.loadout,elapsed,elapsed)
	game.ui.root_control.show()
	game.ui.refresh()
	game.queue_redraw()
	await frames(4)
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://work/v91-saturn-supply.png")==OK,"Capture the open landing deck and rhythm lanes")

func run() -> void:
	root.size=Vector2i(1600,900)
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
	for id in ["saturn","uranus","neptune"]:check_missed_objective(id)
	if DisplayServer.get_name()!="headless":await capture_berth()
	current_scene=null
	game.queue_free()
	await frames(5)
	print("V91_OUTER_STAGES ",JSON.stringify({"checks":checks,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
