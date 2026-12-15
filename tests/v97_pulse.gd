extends SceneTree

const GATE=preload("res://scripts/rhythm_gate.gd")
const PLAYLIST=preload("res://scripts/endless_playlist.gd")
const MIXER=preload("res://scripts/event_mixer.gd")
const AUDIO=MIXER.AUDIO
var checks=0
var failures=[]
var facts={}

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:
		failures.append(message)
		push_error(message)

func play_medley() -> void:
	var queue=PLAYLIST.new()
	queue.reset(PLAYLIST.MUSIC.track_ids())
	var gate=GATE.new()
	gate.music_chart=true
	gate.playlist=queue
	gate.reset(0.,true)
	gate.stage=2
	var loadout=GATE.LOADOUT.new()
	var counts={"tap":0,"hold":0,"chord":0,"converted":0}
	for track in queue.tracks.size():
		var id=queue.tracks[track]
		var chart=PLAYLIST.CHART.data(id)
		var converted=0
		var volley_checked=false
		for index in chart.events.size():
			var source=chart.events[index]
			if source.get("sustain_part",false):continue
			var now=float(queue.starts[track])+float(source.t)
			gate.forecast(loadout,now,now)
			gate.advance(now)
			var note_id="song:0/%d/0:%d"%[track,index]
			var found=gate.notes.filter(func(n):return n.id==note_id)
			if found.size()!=1:
				check(false,"Missing or duplicate cue "+note_id)
				continue
			var note=found[0]
			if note.kind not in ["tap","hold","chord"]:
				check(false,"Unexpected gesture "+note_id)
				continue
			counts[note.kind]+=1
			if source.get("technique","")=="roll":
				check(note.kind=="tap" and note.required==[int(source.lane)] and is_equal_approx(note.due,note.end),"Single input finishes on the original head "+note_id)
				converted+=1
				if not volley_checked:
					var end=now+float(source.roll)
					var choice=gate._next_completion(end-.0001)
					check(choice.kind=="roll" and is_equal_approx(choice.cue.song_due+choice.duration,end),"Original auto-fire landing behind the tap "+id)
					volley_checked=true
			for lane in note.required:
				if not gate.press(lane,now,str(lane)):check(false,"Failed press "+note_id)
			gate.advance(note.end+.000001)
			for lane in note.required:gate.release(lane,note.end+.000002,str(lane))
		check(converted>0,"Exercised cross-lane conversion on "+id)
		counts.converted+=converted
	var expected=counts.tap+counts.hold+counts.chord
	check(gate.perfects==expected and gate.misses==0 and gate.wrong==0,"Full mixed playlist playable without a second roll input")
	check(gate.score.run_earned==gate.score.run_possible and is_equal_approx(gate.score.base_ratio,1.),"All three lanes feed the original six-second score")
	facts.playlist=counts

func check_tracks() -> void:
	var gate=GATE.new()
	gate.music_chart=true
	gate.reset(0.,true)
	var loadout=GATE.LOADOUT.new()
	check(loadout.unlock_extra_track(),"Fourth equipment row unlocks")
	var uid=loadout.add_module("pulse",24)
	gate.forecast(loadout,0.,0.)
	check(gate.notes.all(func(n):return n.required.all(func(lane):return lane in [0,1,2])),"Only J/K/L can be requested")
	var ready=gate.advance(gate.lookahead())
	check(ready.any(func(e):return e.uid==uid and e.rhythm_track==3),"D has its own automatic salvo identity")
	gate.score.record(3,4.,100)
	check(gate.score.total().earned==0 and gate.score.projectile_count(uid,3,3,10,.5)==1 and gate.score.projectile_count(uid,3,3,10,.5)==2,"No fourth input, normal carried projectile fractions")
	check(gate.score.projectile_count(uid,4,3)==0,"No accidental fifth row")

func measure(capture: AudioEffectCapture) -> Dictionary:
	var frames=capture.get_buffer(capture.get_frames_available())
	var energy=0.
	var peak=0.
	for frame in frames:
		energy+=frame.length_squared()*.5
		peak=maxf(peak,maxf(absf(frame.x),absf(frame.y)))
	# Same fixed integration time, independent of driver block boundaries.
	return {"peak":peak,"rms":sqrt(energy/(.45*AudioServer.get_mix_rate()))}

func check_mix() -> void:
	var mixer=MIXER.new()
	root.add_child(mixer)
	mixer.gain=1.
	var settings=AUDIO.DEFAULTS.duplicate()
	settings.master=1.
	settings.kill=1.
	AUDIO.apply(settings)
	var bus=AudioServer.get_bus_index(AUDIO.BUSES.kill)
	var parent=AudioServer.get_bus_index(AUDIO.MASTER)
	var limiter=AudioServer.get_bus_effect(bus,0)
	check(limiter is AudioEffectHardLimiter and is_equal_approx(limiter.ceiling_db,-2.),"Dedicated kill ceiling")
	var capture=AudioEffectCapture.new()
	capture.buffer_length=2.
	AudioServer.add_bus_effect(parent,capture)
	await create_timer(.1).timeout
	capture.clear_buffer()
	var raw=AudioStreamWAV.load_from_file(ProjectSettings.globalize_path("res://audio/authorized/feedback/kill_low_strong.wav"))
	mixer.play(raw,"kill",-9.)
	await create_timer(.52).timeout
	var old=measure(capture)
	capture.clear_buffer()
	mixer.death("mote")
	await create_timer(.52).timeout
	var current=measure(capture)
	var increase=linear_to_db(current.rms/maxf(.000001,old.rms))
	check(old.rms>.01 and increase>6. and increase<10.,"Captured single-kill RMS gain in range")
	check(current.peak<.8 and current.peak>old.peak,"Transient strengthened without clipping")
	capture.clear_buffer()
	for i in 200:mixer.death("mote",i)
	await create_timer(.93).timeout
	var burst=measure(capture)
	check(burst.peak>0. and burst.peak<=db_to_linear(AUDIO.KILL_CEILING_DB)+.001,"Dense kill mix below its ceiling")
	var roll=mixer.feedback_log.slice(1)
	check(roll.size()==3 and not roll[0].tail and roll[1].tail and roll[2].tail,"Mass kill produces at most two tails")
	for i in range(1,roll.size()):
		check(float(roll[i].at)-float(roll[i-1].at)>=MIXER.KILL_INTERVAL-.00001 and roll[i].volume<roll[0].volume,"Quiet tails remain spaced")
	settings.kill=.5
	AUDIO.apply(settings)
	mixer.reset_feedback()
	await create_timer(.1).timeout
	capture.clear_buffer()
	mixer.death("mote")
	await create_timer(.52).timeout
	var half=measure(capture)
	check(absf(half.rms/maxf(.000001,current.rms)-.5)<.025,"The kill fader scales the captured audio independently")
	settings.kill=0.
	AUDIO.apply(settings)
	await create_timer(.1).timeout
	capture.clear_buffer()
	mixer.death("mote")
	await create_timer(.52).timeout
	check(measure(capture).peak<.00001 and not AudioServer.is_bus_mute(AudioServer.get_bus_index(AUDIO.MUSIC)),"Zero kill volume silences the drum while music stays enabled")
	check(AudioServer.get_bus_effect_count(bus)==1,"Repeated audio settings do not stack limiters")
	facts.mix={"gain_db":increase,"old":old,"new":current,"burst_peak":burst.peak,"half":half}
	AudioServer.remove_bus_effect(parent,AudioServer.get_bus_effect_count(parent)-1)
	mixer.queue_free()
	await process_frame

func run() -> void:
	play_medley()
	check_tracks()
	await check_mix()
	print("V97_PULSE ",JSON.stringify({"checks":checks,"facts":facts,"failures":failures}))
	quit(0 if failures.is_empty() else 1)
