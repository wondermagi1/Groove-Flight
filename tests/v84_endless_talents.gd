extends "res://tests/v65_expedition_review.gd"

func verify_talents() -> void:
	var talent=game.TALENTS
	var combat_ship=game.FLEET.ship("hex")
	var all_ids=talent.ROWS.map(func(row):return str(row.id))
	check(all_ids.size()==36 and _distinct(all_ids),"Thirty-six distinct talent identifiers")
	for branch in talent.BRANCHES:
		check(branch.size()==10,"Nine nodes in every branch")
		for id in branch.slice(1):
			var path=[]
			var parent=id
			while not parent.is_empty() and parent not in path:
				path.append(parent)
				parent=str(talent.node_spec(parent).requires)
			check(parent.is_empty() and path.size()<=4,"Reachable talent prerequisite chain / "+id)
	var old=talent.clean(["hull","armor","drive","tractor","drydock"],5)
	check(old==["hull","armor","drive","tractor","drydock"],"Existing saves retain their original nodes")
	var allocation=["hull","repair","medbay","sealant","tractor","drydock","refit","workshop"]
	var craft=talent.apply(combat_ship,allocation,10)
	check(is_equal_approx(craft.regen,.20) and craft.dock_repair==3.,"Runtime regeneration cap and larger dock repair")
	check(talent.apply(combat_ship,all_ids,36).dash_cooldown>=1.28,"Cooldown reduction has a separate talent cap")
	check(talent.clean(all_ids,2).size()==2,"Progression still limits the allocated point budget")

func verify_cues() -> void:
	var queue=game.PLAYLIST.new()
	queue.reset(["venus","mars","venus"])
	var first=queue.next_cue(0.)
	var switch=queue.starts[1]
	var next=queue.next_cue(switch)
	check(str(first.id).begins_with("0/0/") and str(next.id).begins_with("0/1/"),"Song identities and timestamps follow playlist order")
	check(is_equal_approx(float(next.song_due)-switch,float(queue.CHART.next_cue(0.,"mars").song_due)),"The second song keeps its own chart offset")
	check(str(queue.next_cue(queue.starts[2]).id).begins_with("0/2/"),"Repeating an item receives a distinct cue identity")
	check(str(queue.next_cue(queue.duration).id).begins_with("1/0/"),"Full queue wraps with an increasing cue timeline")
	queue.reset(["saturn"])
	check(str(queue.next_cue(queue.duration+.01).id).begins_with("1/0/"),"Single-song playlists also loop")
	for id in game.PLANET_MUSIC.track_ids():
		var row=game.PLANET_MUSIC.track(id)
		var stream=load(str(row.runtime)) as AudioStreamOggVorbis
		check(stream!=null and absf(float(row.duration)-stream.get_length())<.045,"A full playable OGG backs the chart / "+id)

func verify_menu() -> void:
	game.simulation_only=false
	game.ui.root_control.show()
	game.return_title()
	await frames(3)
	check(game.ui.title_flight.targets.has("endless"),"Title has a standalone Endless entry")
	game.ui.title_flight._activate("endless")
	await frames(3)
	var shell=game.ui.root_control.find_child("EndlessPlaylist",true,false)
	check(game.state=="endless_setup" and is_instance_valid(shell),"The playlist screen opens from the normal menu")
	if not is_instance_valid(shell):return
	shell.find_child("AddMars",true,false).pressed.emit()
	await frames(2)
	shell=game.ui.root_control.find_child("EndlessPlaylist",true,false)
	shell.find_child("AddSaturn",true,false).pressed.emit()
	await frames(2)
	shell=game.ui.root_control.find_child("EndlessPlaylist",true,false)
	shell.find_child("MoveUp2",true,false).pressed.emit()
	check(game.endless_order==["mercury","saturn","mars"],"Music order is editable through real controls")
	await frames(3)
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png("res://work/v84-playlist.png")==OK,"Captured the playlist menu")
	game.simulation_only=true

func verify_endless() -> void:
	game.selected_planet="neptune"
	var records=game.planet_records.duplicate(true)
	var points=game.talent_points()
	game.start_endless()
	var queue=game.endless_playlist
	check(game.endless_run and not game.expedition.enabled and not game.mission.enabled and game.selected_planet=="neptune","Mode does not start a planet expedition or change selection")
	check(game.rhythm.score.ratio==1. and game.rhythm.song_rate==1. and game.rhythm.playlist==queue,"Shared rhythm scoring runs at original song tempo")
	game.rhythm.combo=23
	game.rhythm.hits=32
	game.rhythm.score.ratio=.64
	queue.started=true
	var clock=game.planet_music
	clock.play(clock.stream.get_length()-.22)
	var timeout=0
	while queue.index==0 and timeout<50:
		await create_timer(.03).timeout
		timeout+=1
	check(queue.index==1 and game.music_track_id()=="saturn","The real audio finished signal selects the next track")
	check(not queue.started and game.rhythm.chart_id=="saturn" and game.rhythm.combo==23 and game.rhythm.hits==32 and is_equal_approx(game.rhythm.score.ratio,.64),"Switching songs retains the active run, score window and combo")
	check(is_equal_approx(game.rhythm_song_absolute,queue.starts[1]),"The next song anchors to the preceding song's endpoint")
	var carrier=AudioStreamWAV.new()
	carrier.mix_rate=8000
	var silence=PackedByteArray()
	silence.resize(8000)
	carrier.data=silence
	carrier.loop_mode=AudioStreamWAV.LOOP_FORWARD
	carrier.loop_end=8000
	game.standard_music.stream=carrier
	game.standard_music._begin_pending=false
	game.standard_music.play()
	game._sync_screen_music()
	check(queue.started and clock.has_stream_playback(),"Next song starts through the normal music sync")
	game.pause_game();game._sync_screen_music()
	var playback=clock.get_stream_playback()
	check(clock.stream_paused and clock.has_stream_playback(),"Pause preserves next song playback")
	game.pause_game();game._sync_screen_music()
	check(not clock.stream_paused and clock.get_stream_playback()==playback,"Resume uses the same playback without rewinding")
	game.wave=game.wave_count()
	game.music.timeline=game.wave_profile().seconds+.1
	var checkpoint=game.music.timeline
	game.check_wave()
	check(game.state=="reward" and game.shop_offers.size()==6 and not game.flagship_wave(),"The old planet flagship wave ends in a normal endless shop")
	game._sync_screen_music()
	check(clock.stream_paused and clock.get_stream_playback()==playback,"Shop pauses both the music bed and current playlist position")
	check(game.choose_boon(0) and game.continue_wave(),"Choose a boon and continue without a ceiling on wave count")
	check(game.wave>game.wave_count() and game.endless_playlist.index==1 and game.music.timeline==checkpoint,"Shop preserves playlist index and combat time")
	game.score=420
	game.finish_run(false)
	check(game.state=="defeat" and game.endless_record.wave>game.wave_count() and game.endless_record.score==420,"Endless records its own result")
	check(game.planet_records==records and game.talent_points()==points,"Endless runs do not change planet records or award clear points")
	game.start_run(66,"mars")
	check(not game.endless_run and game.expedition.enabled and game.mission.enabled and game.rhythm.playlist==null and game.rhythm.chart_id=="mars","Planet entry restores standalone song and mission")

func run() -> void:
	if DisplayServer.get_name()!="headless":DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS,true)
	root.size=Vector2i(1280,720);root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false);game.set_physics_process(false);game.fx.set_process(false)
	game.is_preview=false;game.bind_input();game.settings.master=0.;game.apply_audio()
	verify_talents()
	verify_cues()
	await verify_menu()
	await verify_endless()
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null;game.queue_free()
	await create_timer(.5).timeout
	print("V84_ENDLESS ",JSON.stringify({"checks":checks,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
