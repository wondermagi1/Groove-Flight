extends "res://tests/v51_music_chart_review.gd"
var codex
var complete=false

func click(control: Control) -> void:
	var point=control.get_global_rect().get_center()
	for down in [true,false]:
		var event=InputEventMouseButton.new()
		event.position=point
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=down
		root.push_input(event,true)

func press_key(code: Key,character: int=0) -> void:
	for down in [true,false]:
		var event=InputEventKey.new()
		event.pressed=down
		event.physical_keycode=code
		event.keycode=code
		event.unicode=character
		root.push_input(event,true)

func capture(tag: String) -> void:
	await frames(4)
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://work"))
	check(root.get_texture().get_image().save_png("res://work/v96-"+tag+".png")==OK,"Save "+tag)

func enter_title_codex() -> void:
	var book=game.achievements
	var config=ConfigFile.new()
	config.set_value(book.SECTION,"used",["pulse","missile","rail"])
	book.restore(config,game)
	game.ui.root_control.show()
	game.ui.refresh()
	await frames(5)
	var flight=game.ui.title_flight
	flight.set_process(false)
	click(game.ui.root_control.find_child("TitleEntryCodex",true,false))
	for i in 40:
		flight._process(.05)
		if game.state=="weapon_codex":break
	await frames(5)
	check(game.state=="weapon_codex","Real title button opens the modal")
	codex=game.weapon_codex_overlay
	check(codex.cards.get_child_count()==38 and codex.selected_id=="pulse","All weapons selectable before any progress")
	check(codex.find_children("*","AudioStreamPlayer",true,false).is_empty(),"No instrument auditions")
	check(codex.cards.get_node("CodexCard_pulse").used and not codex.cards.get_node("CodexCard_beam").used,"Uses the saved combat record")
	await capture("codex")
	verify_layout()

func verify_layout() -> void:
	var rect=codex.frame.get_global_rect()
	check(root.get_visible_rect().encloses(rect),"Frame inside viewport")
	check(not codex._left.get_global_rect().intersects(codex._right.get_global_rect()),"Index and details do not overlap")
	check(codex._left.size.x>=360. and codex._right.size.x>=510.,"Space for labels and illustrations")
	check(codex.detail.size.x<=codex._right.size.x+.01 and codex.cards.size.x<=codex._left.size.x+.01,"Scroll areas fit")
	check(codex._right.size.y>460.,"Body has room for growth controls")
	check(codex.detail.size.y<=codex._right.size.y+.01,"Compact preview fits before expanding the mechanics")
	facts[str(root.size)]={"index":str(codex._left.size),"details":str(codex._right.size),"height":codex.detail.size.y}

func choose(dropdown: OptionButton,index: int) -> void:
	dropdown.select(index)
	dropdown.item_selected.emit(index)

func query(value: String) -> void:
	codex.search.text=value
	codex.search.text_changed.emit(value)

func exercise_filters() -> void:
	click(codex.search)
	press_key(KEY_M,109)
	press_key(KEY_I,105)
	press_key(KEY_S,115)
	await frames(3)
	check(codex.search.text=="mis" and codex.cards.get_child_count()==2,"Focused field receives keyboard text")
	query("  MISSILE_SKEIN  ")
	check(codex.cards.get_child_count()==1 and codex.selected_id=="missile_skein","Trimmed case-insensitive ID")
	query("回旋刃")
	check(codex.cards.get_child_count()==1 and codex.selected_id=="rebound_disc","Chinese name")
	query("能量")
	check(codex.cards.get_children().all(func(card):return card.row.attr=="energy" or "能量" in card.row.name or "能量" in codex.CLASSES[card.row.visual_class]),"Chinese attribute")
	query("")
	choose(codex.usage_filter,1)
	check(codex.cards.get_child_count()==3,"Only previously used weapons")
	choose(codex.class_filter,2)
	check(codex.cards.get_child_count()==1 and codex.selected_id=="missile","Combined class and history")
	choose(codex.charge_filter,3)
	check(codex.cards.get_child_count()==0 and codex.selected_id.is_empty() and codex.find_child("CodexPoints",true,false)==null,"Empty result removes stale data")
	await frames(4)
	click(codex.find_child("CodexClearEmpty",true,false))
	await frames(4)
	check(codex.cards.get_child_count()==38 and codex.search.text.is_empty(),"One-click recovery")
	click(codex.cards.get_node("CodexCard_beam"))
	await frames(4)
	check(codex.selected_id=="beam","Clicking the icon row selects its detail")
	var first=codex.find_child("WeaponMechanicsDetail",true,false)
	check(not first.visible,"Mechanics initially collapsed")
	codex.find_child("WeaponMechanics",true,false).pressed.emit()
	await frames(3)
	check(first.is_visible_in_tree() and first.text==game.C.weapon_description(game.C.item("beam")),"Mechanics from the live catalogue")
	check(codex._right.get_global_rect().intersects(first.get_global_rect()),"Description in view on expansion")

func exercise_growth() -> void:
	var loadout=game.loadout.modules.duplicate(true)
	var book=game.achievements.used.duplicate()
	for row in game.C.playable_weapons():
		codex.select_weapon(row.id)
		check(codex.selected_id==row.id,"Selectable "+row.id)
		var options=codex.find_child("CodexPoints",true,false)
		choose(options,options.get_item_index(40))
		for level in range(1,5):
			var calculated=game.C.GROWTH.calculate(row,{str(row.attr):40},level)
			var line=codex.find_child("CodexGrowth%d"%level,true,false)
			check(line.text=="%d %s"%[calculated.count,game.C.weapon_unit(row)],"Quality and cap "+row.id+" Lv."+str(level))
	check(game.loadout.modules==loadout and game.achievements.used==book,"Browsing never equips or unlocks a weapon")

func exercise_pages() -> void:
	choose(codex.usage_filter,2)
	query("弧")
	codex.select_weapon("fork_arc")
	await frames(4)
	var selected=codex.selected_id
	var points=codex.find_child("CodexPoints",true,false).get_selected_id()
	click(codex.find_child("CodexAchievements",true,false))
	await frames(4)
	check(codex._achievements_view.is_visible_in_tree() and not codex._body.visible,"Achievements own the body")
	check(game.state=="weapon_codex" and game.music._begin_held,"Page change keeps the clock held")
	click(codex.find_child("CodexWeapons",true,false))
	await frames(4)
	check(codex.search.text=="弧" and codex.usage_filter.selected==2 and codex.selected_id==selected,"Switching pages preserves filters and selection")
	check(codex.find_child("CodexPoints",true,false).get_selected_id()==points and codex._body.is_visible_in_tree(),"Preview remains active")
	click(codex.search)
	press_key(KEY_ESCAPE)
	await frames(5)
	check(game.state=="title" and not is_instance_valid(game.weapon_codex_overlay),"Escape from a focused search returns to title")

func exercise_editor() -> void:
	root.size=Vector2i(1280,720)
	root.content_scale_size=root.size
	game.settings.text_scale=1.2
	game.simulation_only=true
	game.start_run(96,"",false,true)
	game.standard_music.stop()
	game.standard_music._begin_pending=true
	game.planet_music.stop()
	game.simulation_only=false
	game.open_editor()
	await frames(6)
	check(game.state=="editor","Entered the live workshop")
	var at=game.music.timeline
	click(game.ui.arsenal.content.find_child("WeaponCodexOpen",true,false))
	await frames(5)
	check(game.state=="weapon_codex","Workshop entry")
	codex=game.weapon_codex_overlay
	query("电弧")
	codex.select_weapon("fork_arc")
	var preview=codex.find_child("CodexPoints",true,false)
	choose(preview,preview.get_item_index(10))
	await capture("codex-compact")
	verify_layout()
	root.size=Vector2i(1600,900)
	root.content_scale_size=root.size
	await frames(5)
	check(codex.selected_id=="fork_arc" and codex.frame.size.x>1500.,"Resize preserves detail")
	click(codex.find_child("WeaponCodexClose",true,false))
	await frames(5)
	check(game.state=="editor" and game.music._begin_held and game.music.timeline==at,"Close returns to the suspended workshop even while the music is preparing")
	complete=true

func run() -> void:
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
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
	game.fx.set_process(false)
	game.is_preview=false
	game.bind_input()
	game.settings.master=0.
	game.apply_audio()
	game.simulation_only=false
	await enter_title_codex()
	await exercise_filters()
	exercise_growth()
	await exercise_pages()
	await exercise_editor()
	check(complete and checks>215,"All codex scenarios completed")
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null
	game.queue_free()
	await create_timer(.5).timeout
	print("V96_CODEX ",JSON.stringify({"checks":checks,"facts":facts,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
