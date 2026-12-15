extends "res://tests/v65_expedition_review.gd"
const BOOK=preload("res://scripts/flight_achievements.gd")
var completed=false

func legacy_records() -> void:
	var book=BOOK.new()
	var config=ConfigFile.new()
	book.restore(config,game)
	check(book.unlocked.is_empty() and book.total_count()==12,"A new pilot has twelve goals")
	config.set_value("planets","records",{
		"mercury":{"attempts":4,"clears":2,"hard_attempts":1,"hard_clears":1},
		"earth":{"attempts":1,"clears":1},"mars":{"attempts":4,"best_score":2000},
		"neptune":{"clears":"bad"},"unknown":{"attempts":1,"clears":1}})
	game.restore_planet_progress(config)
	game.endless_record.wave=6
	book.restore(config,game)
	check(book.stats.planets==2 and book.unlocked.has("first_clear") and book.unlocked.has("prism"),"Hard clear counts once per route")
	check(book.unlocked.has("wave6") and book.unlocked.size()==3 and book.recent.is_empty(),"Migrate prior waves silently, no invented play history")
	config.set_value(BOOK.SECTION,"used",["pulse","pulse","obsolete","m_bank_vanes",42])
	config.set_value(BOOK.SECTION,"arsenal",4)
	config.set_value(BOOK.SECTION,"combo",-50)
	config.set_value(BOOK.SECTION,"events",INF)
	config.set_value(BOOK.SECTION,"perfects","500")
	config.set_value(BOOK.SECTION,"bursts",[])
	book.restore(config,game)
	check(book.used=={"pulse":true} and book.stats.arsenal==1,"Unknown, duplicated, and non-weapon entries are not credited")
	check(book.unlocked.size()==3 and book.stats.perfects==0 and book.stats.combo==0,"Invalid fields ignored")
	for id in game.PLANETS.IDS:game.planet_records[id]={"clears":1,"attempts":1}
	book.restore(ConfigFile.new(),game)
	check(book.unlocked.has("all_clear"),"Eight different cleared planets")
	game.planet_records.clear()
	game.endless_record.wave=0

func checkpoints() -> void:
	var book=game.achievements
	start("mercury")
	game.rhythm.notes.assign([note("tap",[0],1.)])
	game.rhythm.salvos.clear()
	game.rhythm.press(0,1.,"J")
	game.rhythm.advance(1.)
	var target=game.spawn_enemy("mote",Vector2(0.,-380.))
	game.hurt_enemy(target,1.,"pulse",{"uid":1})
	game.receipt.hit("pulse",{"uid":2},1.,1.,false)
	game.receipt.shot({"kind":"beam","uid":3},3)
	game.receipt.hit("unknown",{"uid":4},1.,1.,false)
	game.receipt.hit("rail",{"uid":5},0.,1.,false)
	book.observe(game)
	check(book.stats.perfects==1 and book.used=={"pulse":true},"Actual note and effective hits only")
	check(not book.observe(game),"Sampling twice is idempotent")
	game.rhythm.perfects=270
	game.rhythm.best_combo=30
	game.overdrive.activations=1
	for id in ["beam","missile","scatter"]:game.receipt.hit(id,{},1.,1.,false)
	game.finish_run(true)
	check(book.unlocked.has("combo") and book.unlocked.has("burst") and book.unlocked.has("first_clear"),"Campaign victory records current clear and rhythm achievements")
	check(book.unlocked.has("quartet") and book.stats.perfects==270 and book.recent.size()==4,"Positive damage from four kinds in a single run")
	check(not book.observe(game) and book.recent.size()==4,"Same run does not reannounce")
	game.endless_order.assign(["mercury"])
	game.start_run(96,"",false,true)
	game.standard_music.stop()
	game.planet_music.stop()
	check(book.recent.is_empty() and book.used.size()==4,"New run clears new-unlock list, preserves lifetime history")
	game.wave=6
	game.rhythm.perfects=229
	game.endless_events.completed=1
	game.music.timeline=game.wave_start+float(game.wave_profile().seconds)+.01
	game.check_wave()
	check(game.state=="reward" and book.stats.perfects==499 and book.stats.events==1 and book.unlocked.has("wave6"),"End-of-wave checkpoint counts only the incremental marks")
	check(not book.observe(game) and book.stats.events==1,"Shop does not duplicate event credit")
	game.choose_endless_reward(0)
	check(game.continue_wave(),"Exit the wave six shop")
	game.rhythm.perfects=230
	game.finish_run(false)
	check(book.stats.perfects==500 and book.unlocked.has("perfect") and book.recent.size()==2,"Only one new mark at defeat")
	var stored=ConfigFile.new()
	book.store(stored)
	game.store_planet_progress(stored)
	var loaded=ConfigFile.new()
	check(loaded.parse(stored.encode_to_text())==OK,"Config round trip")
	var restored=BOOK.new()
	for i in 2:restored.restore(loaded,game)
	check(restored.stats==book.stats and restored.unlocked==book.unlocked and restored.used==book.used,"Restored ledger matches")
	check(restored.recent.is_empty() and not restored.observe(game),"Restoring twice never replays the previous run")
	restored.begin_run()
	game.free_music_run=true
	check(not restored.observe(game),"Practice is excluded")
	game.free_music_run=false
	game.is_preview=true
	check(not restored.observe(game),"Previews are excluded")
	game.is_preview=false
	for row in game.C.playable_weapons():game.receipt.hit(row.id,{},1.,1.,false)
	game.endless_events.completed=4
	game.wave=18
	restored.observe(game)
	check(restored.unlocked.has("events") and restored.unlocked.has("wave18"),"Lifetime events and highest wave tracked separately")
	check(restored.unlocked.has("collector") and restored.unlocked.has("complete") and restored.used.size()==game.C.playable_weapons().size(),"All active weapon IDs are reachable")

func inspect_view() -> void:
	game.simulation_only=false
	game.return_title()
	game.ui.root_control.show()
	game.open_weapon_codex()
	var codex=game.weapon_codex_overlay
	codex.find_child("CodexAchievements",true,false).pressed.emit()
	await frames(6)
	var view=codex._achievements_view
	check(view.is_visible_in_tree() and view.grid.get_child_count()==12 and view.grid.columns==3,"Live codex achievement page")
	check(view.grid.size.x<=view.scroll.size.x+.5 and view.grid.size.y<=view.scroll.size.y+.5,"Standard viewport fits twelve goals")
	if DisplayServer.get_name()!="headless":
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://work"))
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png("res://work/v96-achievements.png")==OK,"Save rendered achievement page")
	view.filters.rhythm.pressed.emit()
	check(view.grid.get_child_count()==3,"Category filter")
	view.pending.button_pressed=true
	check(view.empty.visible and view.grid.get_child_count()==0,"Completed category shows its empty state")
	view.filters.weapons.pressed.emit()
	check(view.grid.get_child_count()==2,"Remaining goals in a different category")
	view.filters[""].pressed.emit()
	check(view.grid.get_child_count()==6,"Only remaining records across all categories")
	codex.show_weapons()
	codex.show_achievements()
	check(view.pending.button_pressed and view.grid.get_child_count()==6,"Switching pages preserves filters")
	codex.queue_free()
	await frames(3)
	root.size=Vector2i(1280,720)
	root.content_scale_size=root.size
	game.settings.text_scale=1.2
	game.open_weapon_codex()
	codex=game.weapon_codex_overlay
	codex.show_achievements()
	await frames(6)
	view=codex._achievements_view
	check(view.scroll.size.x+.5>=view.grid.size.x and view.scroll.size.y>300.,"Compact large-text page scrolls vertically without horizontal clipping")
	for card in view.grid.get_children():
		for label in card.find_children("*","Label",true,false):
			check(card.get_global_rect().encloses(label.get_global_rect()),"Label remains inside "+card.name)
	codex.queue_free()
	await frames(2)
	completed=true

func run() -> void:
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	root.size=Vector2i(1600,900)
	root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false);game.set_physics_process(false);game.fx.set_process(false)
	game.is_preview=false;game.bind_input();game.settings.master=0.;game.apply_audio()
	legacy_records()
	checkpoints()
	await inspect_view()
	check(completed and checks>70,"All model and UI scenarios reached")
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null;game.queue_free()
	await create_timer(.55).timeout
	print("V96_ACHIEVEMENTS ",JSON.stringify({"checks":checks,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
