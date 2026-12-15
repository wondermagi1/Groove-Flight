extends "res://tests/v51_music_chart_review.gd"
var page

func click(control: Control) -> void:
	for pressed in [true,false]:
		var event=InputEventMouseButton.new()
		event.position=control.get_global_rect().get_center()
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=pressed
		root.push_input(event,true)

func key(code: Key) -> void:
	for pressed in [true,false]:
		var event=InputEventKey.new()
		event.physical_keycode=code
		event.keycode=code
		event.pressed=pressed
		root.push_input(event,true)

func screenshot(tag: String) -> void:
	await frames(4)
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("res://work/v97-"+tag+".png")==OK,"Save "+tag)

func enter(target: String) -> void:
	var title=game.ui.title_flight
	title.set_process(false)
	check(not title.targets.has("hub") and title.targets.has("music_codex"),"No former entry, music index registered")
	if target=="solar":key(KEY_ENTER)
	else:click(title.targets[target])
	for i in 44:
		title._process(.05)
		if game.state!="title":break
	await frames(5)
	check(game.state==target,"Title interaction reaches "+target)

func layout() -> void:
	var view=root.get_visible_rect()
	check(view.encloses(page.body) and not page.details.intersects(page.scroll.get_global_rect()),"Two columns inside viewport")
	for control in [page.source,page.license_link,page.back,page.volume,page.position_slider]+page.transport:
		check(view.encloses(control.get_global_rect()),"Visible control "+control.name)
	check(page.source.get_global_rect().end.x<page.license_link.get_global_rect().position.x,"Separate source and attribution")
	facts[str(root.size)]={"catalogue":str(page.scroll.size),"player":str(page.details.size)}

func run() -> void:
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	root.size=Vector2i(1600,900)
	root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	root.add_child(game)
	current_scene=game
	await frames(8)
	game.settings.master=0.
	game.apply_audio()
	var initial_queue=game.endless_order.duplicate()
	check(game.menu_music.has_stream_playback() and game.menu_music.stream.loop,"Active looping menu theme")
	await screenshot("title")
	await enter("music_codex")
	page=game.ui.music_codex
	if page==null:
		quit(1)
		return
	check(not game.menu_music.has_stream_playback() and not game.planet_music.has_stream_playback(),"Music page stops both main transports")
	check(page.rows.size()==13 and page.list.get_child_count()==13,"Twelve charts and Filaments")
	check(page.player.bus==game.AUDIO.MUSIC and not page.player.playing,"Starts idle on music bus")
	check(Array(page.pulse_bins).max()>0.,"Chart visualization prepared")
	layout()
	click(page.transport[1])
	await create_timer(.17).timeout
	check(page.player.playing and page.position_slider.value>0.,"Real playback updates position")
	key(KEY_SPACE)
	check(page.player.stream_paused and page.player.has_stream_playback(),"Space retains stream")
	page.position_slider.value=43.5
	await frames(3)
	check(page.player.stream_paused and absf(page.player.get_playback_position()-43.5)<.3,"Seek while paused")
	# Changing music volume must never resume the track or affect other bus levels.
	var kill_volume=game.settings.kill
	page.volume.value=0.
	check(AudioServer.is_bus_mute(AudioServer.get_bus_index(game.AUDIO.MUSIC)) and game.settings.kill==kill_volume,"Mute music only")
	page.volume.value=.75
	check(not AudioServer.is_bus_mute(AudioServer.get_bus_index(game.AUDIO.MUSIC)) and page.player.stream_paused,"Volume change preserves pause")
	key(KEY_SPACE)
	await frames(5)
	check(page.player.playing and page.position_slider.value>=43.3,"Resume from seek")
	for i in page.rows.size():
		var song=page.list.get_child(i)
		page.scroll.ensure_control_visible(song)
		await frames(3)
		click(song)
		await frames(3)
		var row=page.rows[i]
		check(page.selected==i and page.player.playing and not page.player.stream.loop,"Play "+row.title)
		check(absf(page.player.stream.get_length()-float(row.duration))<.3,"Full duration "+row.title)
		check(page.source.tooltip_text==row.source_page and page.license_link.text==row.license and not row.artist.is_empty(),"Source and attribution "+row.title)
		check(not game.menu_music.has_stream_playback() and not game.planet_music.has_stream_playback(),"Exclusive "+row.title)
		if row.has("track_id"):
			check(is_equal_approx(page.player.volume_db,game.PLANET_MUSIC.playback_gain_db(row.track_id)),"Reuse loudness "+row.title)
			check(Array(page.pulse_bins).max()>0. and row.published_bpm>0,"Chart and tempo "+row.title)
	check(game.menu_music.stream.loop and page.player.stream!=game.menu_music.stream,"Menu preview preserves original looping stream")
	key(KEY_DOWN)
	check(page.selected==0,"Next wraps to first")
	key(KEY_UP)
	check(page.selected==12,"Previous wraps to last")
	click(page.transport[0])
	key(KEY_LEFT)
	check(page.selected==10,"Select Ripped Apart")
	page.position_slider.value=121.
	await screenshot("music")
	root.size=Vector2i(1280,720)
	root.content_scale_size=root.size
	await frames(6)
	check(page==game.ui.music_codex and page.selected==10 and page.player.playing and page.position_slider.value>=120.8,"Resize preserves playback and selected track")
	layout()
	await screenshot("music-compact")
	click(page.transport[2])
	check(not page.player.has_stream_playback() and page.position_slider.value==0.,"Stop resets transport")
	click(page.transport[3])
	await frames(3)
	check(page.selected==11 and page.player.playing,"Next starts new track")
	page.position_slider.value=page.position_slider.max_value-.09
	await create_timer(.35).timeout
	check(not page.player.playing and page.position_slider.value==0.,"Natural ending rewinds")
	key(KEY_ENTER)
	await frames(2)
	key(KEY_ESCAPE)
	await frames(5)
	check(game.state=="title" and not is_instance_valid(page) and game.menu_music.has_stream_playback(),"Escape restores menu")
	check(game.endless_order==initial_queue and game.PLANET_MUSIC.track_ids().size()==12,"Neither playlist nor playable catalogue changed")
	await enter("music_codex")
	page=game.ui.music_codex
	click(page.back)
	await frames(5)
	check(game.state=="title" and not is_instance_valid(page),"Mouse exits cleanly")
	await enter("solar")
	current_scene=null
	game.queue_free()
	await create_timer(.3).timeout
	print("V97_MUSIC ",JSON.stringify({"checks":checks,"facts":facts,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
