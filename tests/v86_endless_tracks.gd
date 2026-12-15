extends "res://tests/v84_endless_talents.gd"

const NEW_TRACKS=["lost_utopia","mental_corruption","ripped_apart","celebration_and_fear"]

func verify_arrangements() -> void:
	check(game.PLANET_MUSIC.track_ids().size()==12,"Eight expedition tracks plus four guest tracks")
	var queue=game.PLAYLIST.new()
	check(queue.clean(["unknown","mercury","lost_utopia","lost_utopia"])==["mercury","lost_utopia","lost_utopia"],"Saved mixed queues keep valid legacy IDs and repeated new tracks")
	for id in NEW_TRACKS:
		var row=game.PLANET_MUSIC.track(id)
		var chart=game.PLAYLIST.CHART.data(id)
		var stream=load(str(row.runtime)) as AudioStreamOggVorbis
		check(row.id==id and row.license=="CC0 1.0" and row.sha256==FileAccess.get_sha256(str(row.runtime)),"Recorded license and OGG hash: "+id)
		check(stream!=null and absf(stream.get_length()-float(chart.duration))<.045,"Audio and chart have matching lengths: "+id)
		queue.reset([id])
		var previous=-1.
		var position=0.
		var counts={"tap":0,"hold":0,"chord":0,"roll":0,"sustain":0}
		var lanes=[-1.,-1.,-1.]
		var earliest_gap=INF
		for event in chart.events:
			var cue=queue.next_cue(position)
			var due=float(cue.song_due)
			check(due>previous and is_equal_approx(due,float(event.t)),"New chart cues preserve their sorted time: "+id)
			position=due+.0001;previous=due
			if cue.get("sustain_part",false): continue
			var kind=game.rhythm._cue_kind(cue)
			counts[kind]+=1
			if cue.has("sustain_steps"):counts.sustain+=1
			var ends=due+game.rhythm._cue_duration(cue,kind)
			check(ends<float(row.duration),"Every gesture ends before its song: "+id)
			var lane=int(cue.lane)
			earliest_gap=minf(earliest_gap,due-float(lanes[lane]))
			lanes[lane]=ends if kind=="hold" else due
			if kind in ["chord","roll"]:
				var partner=int(cue.partner)
				check(partner!=lane and partner in [0,1,2],"Gesture uses two different playable keys: "+id)
				earliest_gap=minf(earliest_gap,ends-float(lanes[partner]))
				lanes[partner]=ends
		check(earliest_gap>=.23,"Authored hand changes leave release time on the same key: "+id)
		check(counts.tap>0 and counts.hold>0 and counts.chord>0 and counts.sustain>0 and counts.roll==0,"Chart keeps taps, holds, chords and multi-second sustains without cross-lane rolls: "+id)
		check(str(queue.next_cue(position).id).begins_with("1/0/"),"Single guest track loops across its final authored cue: "+id)
		facts[id]={"events":chart.events.size(),"duration":snappedf(float(row.duration),.01),"bpm":row.published_bpm,"playable":counts,"minimum_same_key_gap":snappedf(earliest_gap,.001)}

func verify_live_mix() -> void:
	game.simulation_only=false
	game.ui.root_control.show();game.return_title()
	await frames(3)
	game.ui.title_flight._activate("endless")
	await frames(3)
	for id in ["lost_utopia","celebration_and_fear"]:
		var screen=game.ui.root_control.find_child("EndlessPlaylist",true,false)
		var button=screen.find_child("Add"+id.capitalize(),true,false)
		check(is_instance_valid(button) and button.text.contains("BPM"),"New song is selectable with BPM from the real menu: "+id)
		button.pressed.emit();await frames(2)
	var screen=game.ui.root_control.find_child("EndlessPlaylist",true,false)
	screen.find_child("Remove0",true,false).pressed.emit()
	check(game.endless_order==["lost_utopia","celebration_and_fear"],"Normal controls compose a guest-only medley")
	game.simulation_only=true
	game.start_endless()
	check(game.endless_run and game.music_track_id()=="lost_utopia" and game.rhythm.song_rate==1.,"New track starts at original tempo in the normal endless mode")
	var queue=game.endless_playlist
	var player=game.planet_music
	game.rhythm.combo=26;game.rhythm.score.ratio=.67
	queue.started=true
	player.play(player.stream.get_length()-.17)
	for i in range(40):
		if queue.index==1:break
		await create_timer(.03).timeout
	check(queue.index==1 and game.rhythm.chart_id=="celebration_and_fear","Real OGG end signals load the next recording and chart")
	check(game.rhythm.combo==26 and is_equal_approx(game.rhythm.score.ratio,.67) and is_equal_approx(game.rhythm_song_absolute,queue.starts[1]),"Cross-track transition retains score and the continuous time origin")
	var opening=queue.next_cue(queue.starts[1])
	var now=float(queue.starts[1])+float(opening.t)
	game.rhythm.forecast(game.loadout,now,now)
	check(game.rhythm.notes.any(func(note):return str(note.id).begins_with("song:0/1/")),"Forecast draws notes from the second song after the transition")
	game.rhythm.forecast(game.loadout,now+18.,now+18.)
	check(game.rhythm.notes.any(func(note):return str(note.kind)=="chord") and not game.rhythm.notes.any(func(note):return str(note.kind)=="roll"),"Guest chords remain playable without reintroducing cross-lane rolls")

func run() -> void:
	root.size=Vector2i(1280,720);root.content_scale_size=root.size
	game=load("res://scenes/Main.tscn").instantiate()
	game.is_preview=true;game.simulation_only=true
	root.add_child(game);current_scene=game
	await frames(3)
	game.set_process(false);game.set_physics_process(false);game.fx.set_process(false)
	game.is_preview=false;game.bind_input();game.settings.master=0.;game.apply_audio()
	verify_arrangements()
	await verify_live_mix()
	for player in game.find_children("*","AudioStreamPlayer",true,false):player.stop()
	current_scene=null;game.queue_free()
	await create_timer(.5).timeout
	print("V86_ENDLESS_TRACKS ",JSON.stringify({"checks":checks,"facts":facts,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
