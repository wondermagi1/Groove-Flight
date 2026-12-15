extends Node
const AUDIO=preload("res://scripts/audio_controls.gd")
const SEQUENCE=preload("res://scripts/arsenal_loadout.gd")
const RHYTHM_SFX=preload("res://scripts/rhythm_sfx.gd")
const RHYTHM_DB={"perfect":-1.5,"excellent":-2.8,"general":-4.5,"miss":-12.,"hold_head":-4.,"hold_tail":-2.5,"combo":-1.8,"perfect_reward":-1.,"accent_hit":-1.5,"chord":-1.5,"roll_head":-3.5,"roll_tail":-2.,"sustain_tick":-10.}
## Recorded low-drum kill feedback; bounded rolls and reserved shield/pickup voices.
const RATE=22050
var groups={"hit":[],"kill":[],"ui":[],"alert":[],"pickup":[],"shield":[],"rhythm":[]}
var samples: Dictionary={}
var rhythm_bank: Dictionary
var counters={"played":0,"aggregated":0,"limited":0,"stolen":0,"kill_hits":0}
var pending: Dictionary={}
var pending_combo: Dictionary={}
var elapsed: float=0.
var clock: float=0.
var drum_queue: Array=[]
var last_player: AudioStreamPlayer
var gain: float=.4
var low_dynamic: bool=false
const KILL_INTERVAL=SEQUENCE.SEQUENCE_STEP_SECONDS
const MAX_TAIL_HITS=2
const KILL_MAIN_DB=-3.
const KILL_TAIL_DB=-9.
var next_kill_at: float=-1.
var drum_index: int=0
var feedback_log: Array=[]
var feedback_active: bool=true
func _ready() -> void:
	AUDIO.ensure_buses()
	rhythm_bank=RHYTHM_SFX.bank()
	for group in groups:
		var bus_name="GrooveFlight_"+str(group)
		if AudioServer.get_bus_index(bus_name)<0:
			AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count-1,bus_name)
		for i in range(6 if group=="kill" else 4):
			var p=AudioStreamPlayer.new(); p.bus=bus_name; add_child(p); groups[group].append(p)
	for kind in ["kill","armor","elite","boss","impact","kill_kick","kill_snare","kill_hat"]: samples[kind]=_transient(kind)
	for kind in ["convoy_latch","relay_return","field_break"]:
		samples[kind]=_objective_sound(kind)
	for id in ["kill_low_strong","kill_low_soft","kill_low_round"]:
		var path=ProjectSettings.globalize_path("res://audio/authorized/feedback/"+id+".wav")
		var wav=AudioStreamWAV.load_from_file(path)
		assert(wav!=null,"Missing recorded feedback: "+path)
		samples[id]=_shape_drum(wav)

func _shape_drum(wav: AudioStreamWAV) -> AudioStreamWAV:
	# Add upper harmonics to the recorded 57–76 Hz attack, then leave the
	# natural decay alone. This runs once on loading, never per kill.
	if wav.format!=AudioStreamWAV.FORMAT_16_BITS:return wav
	var pcm=wav.data
	var channels=2 if wav.stereo else 1
	var frames=mini(int(wav.mix_rate*.145),pcm.size()/(channels*2))
	for frame in frames:
		var attack=1.-smoothstep(.04,.145,float(frame)/wav.mix_rate)
		for channel in channels:
			var index=(frame*channels+channel)*2
			var x=pcm.decode_s16(index)/32768.
			var shaped=x*(1.+attack*(.46-.85*x*x))
			pcm.encode_s16(index,roundi(shaped*32767.))
	wav.data=pcm
	return wav
func _transient(kind: String) -> AudioStreamWAV:
	var duration={"kill":.055,"armor":.095,"elite":.19,"boss":.42,"impact":.035,"kill_kick":.13,"kill_snare":.075,"kill_hat":.038}[kind]
	var nframes=int(RATE*duration); var bytes=PackedByteArray(); bytes.resize(nframes*2)
	var random=RandomNumberGenerator.new(); random.seed=absi(hash(kind)); var filter=0.
	for n in nframes:
		var t=float(n)/RATE; var noise=random.randf_range(-1.,1.); filter=lerpf(filter,noise,.18)
		var tone=sin(TAU*(80. if kind in ["boss","elite"] else 240.)*t)*exp(-t/(duration*.35))
		var v=((noise-filter)*.6+tone*.45)*exp(-t/(duration*.22))
		if kind=="kill_kick":
			var sweep=TAU*(42.*t+78.*.022*(1.-exp(-t/.022)))
			v=sin(sweep)*exp(-t/.115)+(noise-filter)*.16*exp(-t/.006)
		elif kind=="kill_snare":
			v=(noise-filter)*.72*exp(-t/.052)+sin(TAU*186.*t)*.24*exp(-t/.038)
		elif kind=="kill_hat":
			v=(noise-filter)*.44*exp(-t/.014)+sin(TAU*7400.*t)*.10*exp(-t/.009)
		bytes.encode_s16(n*2,int(clampf(v,-.9,.9)*26000))
	var wav=AudioStreamWAV.new(); wav.mix_rate=RATE; wav.format=AudioStreamWAV.FORMAT_16_BITS; wav.data=bytes
	return wav
func reset_feedback() -> void:
	pending.clear(); pending_combo.clear(); drum_queue.clear()
	clock=0.; elapsed=0.; next_kill_at=-1.; drum_index=0; feedback_log.clear()
	for player in groups.kill: player.stop(); player.stream_paused=false
	for player in groups.rhythm:player.stop()

func _objective_sound(kind: String) -> AudioStreamWAV:
	var duration=.27 if kind=="field_break" else .16
	var frames=roundi(duration*RATE)
	var bytes=PackedByteArray()
	bytes.resize(frames*2)
	var rng=RandomNumberGenerator.new()
	rng.seed=78
	for i in range(frames):
		var t=float(i)/RATE
		var v: float
		match kind:
			"convoy_latch":
				var follow=maxf(0.,t-.044)
				v=sin(TAU*319.*t)*exp(-t/.025)+.58*sin(TAU*713.*follow)*exp(-follow/.021)
			"relay_return":
				var reply=maxf(0.,t-.032)
				v=.75*sin(TAU*590.*t)*exp(-t/.020)+.68*sin(TAU*885.*reply)*exp(-reply/.034)
			_:
				v=sin(TAU*(70.*t+5.*(1.-exp(-t/.023))))*exp(-t/.074)
				v+=.64*rng.randf_range(-1.,1.)*exp(-t/.027)
		var edge=smoothstep(0.,.001,t)*smoothstep(0.,.010,duration-t)
		bytes.encode_s16(i*2,roundi(tanh(v)*.84*edge*32767.))
	var clip=AudioStreamWAV.new()
	clip.mix_rate=RATE
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	clip.data=bytes
	return clip
func set_combat_state(state: String) -> void:
	feedback_active=state=="combat"
	if not feedback_active:
		for player in groups.rhythm:
			if player.playing:player.stop()
	var paused=state in ["paused","editor","settings"]
	for player in groups.kill: player.stream_paused=paused
	if not feedback_active and not paused:
		pending.clear(); pending_combo.clear(); drum_queue.clear(); next_kill_at=clock
		for player in groups.kill: player.stop()

func rhythm_feedback(event: Dictionary) -> void:
	if not feedback_active:return
	var cue=str(event.grade)
	var gesture=str(event.gesture)
	if event.milestone in ["perfect","combo"]:
		cue="perfect_reward" if event.milestone=="perfect" else "combo"
	elif bool(event.get("contact_played",false)):
		return
	elif gesture in ["hold_head","roll_head","sustain_tick"]:
		cue=gesture
	elif gesture=="chord_head":
		cue="hold_head"
	else:
		if gesture=="early_contact":
			cue=str(event.cue_grade)
			gesture=str(event.contact_kind)
		if cue!="miss" and gesture=="chord":cue="chord"
		elif cue!="miss" and gesture in ["roll","roll_tail"]:cue="roll_tail"
		elif cue=="perfect" and gesture=="hold_tail":cue="hold_tail"
		elif cue=="perfect" and bool(event.get("accent",false)):cue="accent_hit"
	var stream: AudioStreamWAV=rhythm_bank.get(cue)
	var output=AudioServer.get_bus_index(AUDIO.RHYTHM)
	if stream==null or AudioServer.is_bus_mute(output):return
	var volume=float(RHYTHM_DB[cue])
	if bool(event.get("centered",false)) and cue in ["perfect","accent_hit","roll_tail","hold_tail","chord"]:
		volume+=1.2
	play(stream,"rhythm",volume-(3. if low_dynamic else 0.))
func _emit_drum(amount: int,combo: int,tail: bool=false) -> void:
	var pattern=["kill_low_strong","kill_low_soft","kill_low_round","kill_low_soft"]
	var sample_id=str(pattern[drum_index%pattern.size()]); drum_index+=1
	var volume=(KILL_TAIL_DB if tail else KILL_MAIN_DB)+minf(2.,log(float(maxi(1,amount)))*.7)+minf(1.,combo*.04)
	if low_dynamic: volume-=2.
	play(samples[sample_id],"kill",volume,1.)
	counters.kill_hits+=1
	feedback_log.append({"at":clock,"sample":sample_id,"volume":volume,"pitch":1.,"tail":tail})
	if feedback_log.size()>192: feedback_log.pop_front()
	next_kill_at=clock+KILL_INTERVAL
func death(kind: String,combo: int=0) -> void:
	if not feedback_active: return
	var weight=8 if kind=="boss" else (4 if kind=="elite" else (2 if kind in ["armor","sentinel"] else 1))
	# An isolated kill sounds in the damage callback, without waiting for a
	# frame, a whole beat, or the aggregation window.
	if clock>=next_kill_at and drum_queue.is_empty() and pending.is_empty():
		_emit_drum(weight,combo)
	else:
		pending.kill=int(pending.get("kill",0))+weight
		pending_combo.kill=maxi(int(pending_combo.get("kill",0)),combo)
	if kind in ["boss","elite"]: play(samples[kind],"alert",-17.)
func play(stream: AudioStream,group: String,volume: float,pitch: float=1.) -> void:
	if stream==null or not groups.has(group): return
	var players: Array=groups[group]; var chosen=players[0]
	for player in players:
		if not player.playing: chosen=player; break
		if player.get_playback_position()>chosen.get_playback_position(): chosen=player
	if chosen.playing: counters.stolen+=1
	last_player=chosen
	chosen.stream=stream; chosen.pitch_scale=pitch
	var headroom=-1. if group=="rhythm" else -3.
	if group=="kill":headroom=AUDIO.KILL_CEILING_DB
	chosen.volume_db=minf(headroom,volume+linear_to_db(maxf(.0001,gain))-(3. if low_dynamic and group=="kill" else 0.)); chosen.play(); counters.played+=1
func _process(delta: float) -> void:
	if not feedback_active: return
	clock+=delta; elapsed+=delta
	if elapsed>=.04:
		elapsed=0.
		var amount=int(pending.get("kill",0)); var combo=int(pending_combo.get("kill",0))
		if amount>0:
			counters.aggregated+=maxi(0,amount-1)
			var wanted=clampi(1+floori(sqrt(float(amount))*.6),1,MAX_TAIL_HITS)
			if low_dynamic: wanted=mini(wanted,2)
			var at=maxf(clock,next_kill_at)
			if not drum_queue.is_empty(): at=maxf(at,float(drum_queue.back().at)+KILL_INTERVAL)
			for i in range(mini(wanted,MAX_TAIL_HITS-drum_queue.size())):
				drum_queue.append({"at":at+i*KILL_INTERVAL,"amount":amount,"combo":combo})
		pending.clear(); pending_combo.clear()
	if not drum_queue.is_empty() and float(drum_queue[0].at)<=clock and clock>=next_kill_at:
		var hit: Dictionary=drum_queue.pop_front()
		_emit_drum(int(hit.amount),int(hit.combo),true)
		# Never compress an overdue roll into a same-frame burst after a stall.
		for i in range(drum_queue.size()): drum_queue[i].at=maxf(float(drum_queue[i].at),clock+(i+1)*KILL_INTERVAL)
