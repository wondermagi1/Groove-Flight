extends RefCounted
signal feedback(event: Dictionary)
const CHART=preload("res://scripts/rhythm_chart.gd")
const SCORE=preload("res://scripts/rhythm_score.gd")
const LOADOUT=preload("res://scripts/arsenal_loadout.gd")
const STEP=LOADOUT.SEQUENCE_STEP_SECONDS
const WINDOW=.250
const EXCELLENT=.200
const PERFECT=.150
const CENTER_MS=45
const LOOKAHEAD=2.9
const CHORD_SPREAD=EXCELLENT*2.
const ROLL_MIN_GAP=.095
const CAMPAIGN_ROLL_MIN_GAP=.055
const CAMPAIGN_PREVIEW_BONUS=.65
const CAMPAIGN_AMMO_FLOOR=.50
const CAMPAIGN_AMMO_MAX_DROP=.30
const LANES=3
const POINTS={"perfect":SCORE.PERFECT_POINTS,"excellent":SCORE.EXCELLENT_POINTS,"general":SCORE.GENERAL_POINTS}
const REWARDS=preload("res://scripts/rhythm_rewards.gd")
var score=SCORE.new()
var rewards=REWARDS.new()
var salvos: Array[Dictionary]=[]
var song_cursor: float=-1.
var last_grade: String=""
var last_points: int=0
var grade_counts={"perfect":0,"excellent":0,"general":0,"miss":0}
var music_chart: bool=false
var forgiving_input: bool=false
var stage: int=0
var song_rate: float=1.
var retime_salvos: bool=false
var chart_id: String="mercury"
var playlist
var offset_seconds: float=0.
var last_volley_at: float=-INF
var notes: Array[Dictionary]=[]
var down: Dictionary={}
var last_serial: int=-1
var cutoff: float=-1.
var combo: int=0
var best_combo: int=0
var hits: int=0
var misses: int=0
var wrong: int=0
var perfects: int=0
var judge_serial: int=0
var judged_lanes: Array=[]
var last_delta: float=0.
var last_success: bool=false
var last_result: String="三键合计 · 下一段弹量"
var result_at: float=-10.
var result_track: int=-1
func reset(now: float=0.,new_run: bool=false) -> void:
	notes.clear();salvos.clear();song_cursor=-1.;down.clear();cutoff=now-.00001 if new_run else now+.00001
	last_serial=maxi(-1,floori(now/STEP)-1)
	if new_run:
		rewards.reset();grade_counts={"perfect":0,"excellent":0,"general":0,"miss":0};combo=0;best_combo=0;hits=0;misses=0;wrong=0;perfects=0;judge_serial=0;judged_lanes.clear()
		if music_chart:score.reset(CAMPAIGN_AMMO_FLOOR,CAMPAIGN_AMMO_MAX_DROP)
		else:score.reset()
		set_stage(0)
	retime_salvos=false
	last_result="三键合计 · 下一段弹量";result_at=-10.;result_track=-1
	last_delta=0.;last_success=false;last_grade="";last_points=0
	last_volley_at=-INF
func forecast(loadout,now: float,song_time: float=-1.) -> void:
	var rate=song_rate if music_chart else 1.
	var raw=song_time if song_time>=0. else now
	var offset=now-raw/rate+(offset_seconds if music_chart else 0.)
	if music_chart:
		if retime_salvos:
			var pending=salvos.duplicate()
			salvos.clear()
			for salvo in pending:
				if bool(salvo.emitted):continue
				for event in salvo.events:
					_queue_song_event(event,int(salvo.track),offset,rate,maxf(now,float(event.deadline)))
			retime_salvos=false
		for note in notes+salvos:
			if note.has("song_due") and (str(note.status) in ["pending","holding","armed","rolling"] or (note.has("sustain_steps") and note.status=="miss")):
				note.due=float(note.song_due)/rate+offset
				var duration=float(note.get("song_duration",note.hold))/rate
				note.end=float(note.due)+duration
				if float(note.hold)>0.:note.hold=duration
	var end_serial=floori((now+lookahead())/STEP)
	last_serial=maxi(last_serial,floori((now-WINDOW)/STEP)-1)
	while last_serial<end_serial:
		last_serial+=1
		for event in loadout.schedule(last_serial):
			if str(event.family)=="support" or not bool(event.get("eligible",false)) or bool(event.get("cadence_light",false)):continue
			var charged=float(event.deadline)
			if charged<cutoff:continue
			# Equipment may gain an automatic D row. Input stays on J/K/L.
			var track=clampi(int(event.get("source_slot",event.slot))/LOADOUT.STEPS,0,(LOADOUT.MAX_TRACKS if music_chart else LANES)-1)
			if music_chart:
				_queue_song_event(event,track,offset,rate,charged)
				continue
			var id="%d:%d"%[track,roundi(charged*1000000.)]
			var found=false
			for note in notes:
				if str(note.id)==id:
					if str(note.status) in ["pending","holding","armed"]:note.events.append(event)
					found=true;break
			if not found:
				notes.append({"id":id,"track":track,"required":[track],"due":charged,"end":charged,"hold":0.,"kind":"tap","events":[event],"status":"pending","delta":0.,"pressed":{},"emitted":false,"scored":false})
	if music_chart:
		var song_now=(now-offset)*rate
		if song_cursor<0.:song_cursor=maxf(0.,song_now-hit_window()*rate)
		while true:
			var cue=_song_cue(song_cursor);var due=float(cue.song_due)/rate+offset
			if due>now+lookahead():break
			song_cursor=float(cue.song_due)+.0001
			if due<cutoff:continue
			if cue.get("sustain_part",false):continue
			# Keep the original cue for weapon scheduling and skip this input.
			if uses_mercury_cues() and stage>=1 and int(cue.beat)%4==3:continue
			var lane=int(cue.lane)
			var kind=_cue_kind(cue)
			if uses_mercury_cues() and forgiving_input and stage==0 and kind=="tap" and not bool(cue.accent) and int(cue.beat)%4==3:
				continue
			var required=[lane]
			var duration=_cue_duration(cue,kind)
			var hold=duration/rate if kind=="hold" else 0.
			if kind=="chord":
				var destination=lane+1 if lane<2 else 1
				if lane==1 and int(cue.measure)%2==1:destination=0
				required.append(int(cue.get("partner",destination)))
			var note={
				"id":"song:"+str(cue.id),"track":lane,"required":required,
				"due":due,"song_due":float(cue.song_due),"song_duration":duration,
				"end":due+duration/rate,"hold":hold,"kind":kind,"events":[],
				"status":"pending","delta":0.,"pressed":{},"emitted":true,"scored":false,
				"accent":bool(cue.get("accent",false)),"beat":int(cue.beat),
				"offbeat":cue.get("origin","")=="offbeat_audio_onset"
			}
			# The orange cross-lane gesture is now a single tap. Keep the
			# authored firing offset separate so a charge can still catch it.
			if _cue_kind(cue,true)=="roll":note.volley_offset=float(cue.roll)
			if cue.has("sustain_steps"):
				note.sustain_steps=cue.sustain_steps
				note.next_mark=0
			notes.append(note)
		salvos=salvos.filter(func(n):return now-float(n.end)<2.)
	for note in notes:
		if now-float(note.end)>=2.:
			if note.has("sustain_steps") and note.status in ["holding","armed"]:continue
			if str(note.status) in ["pending","holding","armed","rolling"]:_fail(note,"超时",now)
			_settle_sustain(note,now)
	notes=notes.filter(func(n):return now-float(n.end)<2. or (n.has("sustain_steps") and n.status in ["holding","armed"]))
	notes.sort_custom(func(a,b):return float(a.due)<float(b.due))
func uses_mercury_cues() -> bool:
	return music_chart and playlist==null and chart_id=="mercury"

func _song_cue(at: float) -> Dictionary:
	return playlist.next_cue(at) if playlist!=null else CHART.next_cue(at,chart_id)
func _cue_kind(cue: Dictionary,for_volley: bool=false) -> String:
	var technique=str(cue.get("technique",""))
	var authored=bool(cue.get("authored_techniques",false))
	if technique=="chord" and (stage>=1 or authored):return technique
	if technique=="roll":
		if not for_volley or (uses_mercury_cues() and int(cue.beat)%4==2):return "tap"
		if stage>=2 or authored:return technique
	return "hold" if float(cue.hold)>0. else "tap"
func _cue_duration(cue: Dictionary,kind: String) -> float:
	if cue.has("sustain_steps"):return float(cue.sustain_steps.back())
	if kind=="roll":return float(cue.roll)
	return float(cue.hold) if kind=="hold" else 0.
func _next_completion(song_from: float) -> Dictionary:
	# A charge can catch the end of an ongoing hold or roll. Pick the first
	# playable completion, including a tap that falls before another note's tail.
	var lookback=float(playlist.lookback) if playlist!=null else float(CHART.data(chart_id).max_gesture_duration)
	var cue=_song_cue(maxf(0.,song_from-lookback))
	var selected: Dictionary={}
	var best=INF
	while float(cue.song_due)<=best:
		var kind=_cue_kind(cue,true)
		var duration=_cue_duration(cue,kind)
		var note_id="song:"+str(cue.id)
		var tied=cue.has("sustain_steps") or cue.get("sustain_part",false)
		if tied:
			# The held phrase still has a musical firing point at each source cue.
			kind="tap"
			duration=0.
		else:
			for note in notes:
				if str(note.id)!=note_id:continue
				# A gesture already on screen keeps its shape when a sector changes.
				kind="roll" if note.has("volley_offset") else str(note.kind)
				duration=float(note.get("volley_offset",note.song_duration))
				break
		var ending=float(cue.song_due)+duration
		if ending+.000001>=song_from and ending<best:
			best=ending
			selected={"cue":cue,"kind":kind,"duration":duration}
		cue=_song_cue(float(cue.song_due)+.0001)
	return selected
func _queue_song_event(event: Dictionary,track: int,offset: float,rate: float,earliest: float) -> void:
	var song_from=maxf(0.,(earliest-offset)*rate)
	var choice=_next_completion(song_from)
	var cue: Dictionary=choice.get("cue",{})
	if cue.is_empty():cue=_song_cue(song_from)
	var id="%d:%s"%[track,str(cue.id)]
	for salvo in salvos:
		if str(salvo.id)==id:
			if not bool(salvo.emitted):salvo.events.append(event)
			return
	var due=float(cue.song_due)/rate+offset
	var kind=str(choice.get("kind",_cue_kind(cue,true)))
	var duration=float(choice.get("duration",_cue_duration(cue,kind)))
	salvos.append({"id":id,"track":track,"due":due,"song_due":float(cue.song_due),"song_duration":duration,"end":due+duration/rate,"hold":duration/rate if kind=="hold" else 0.,"kind":kind,"events":[event],"status":"pending","emitted":false})
func configure_pilot(id: String) -> void:rewards.pilot_id=id
func set_stage(value: int) -> void:
	var next=clampi(value,0,4)
	if stage!=next:retime_salvos=true
	stage=next
	song_rate=1.+.045*stage
func lookahead() -> float:
	var bonus=CAMPAIGN_PREVIEW_BONUS if music_chart else 0.
	if music_chart and forgiving_input:bonus+=.25
	return (float(rewards.profile().get("lookahead",LOOKAHEAD))+bonus)/song_rate
func hit_window() -> float:return WINDOW
func tail_window(note: Dictionary) -> float:
	var hold_bonus=float(rewards.profile().get("tail_window",WINDOW))-WINDOW if float(note.hold)>0. else 0.
	return hit_window()+hold_bonus
func sync_reward(now: float) -> void:score.reward_bonus=rewards.bonus(now)
func held(lane: int) -> bool:
	return lane in down.values()
func resync_loadout(now: float) -> void:
	# Equipment changes invalidate only future weapon entitlements, never the song.
	salvos.clear();cutoff=now+.00001;last_serial=maxi(-1,floori(now/STEP)-1)
func _fail(note: Dictionary,label: String,now: float) -> void:
	_settle_sustain(note,now)
	if note.has("sustain_steps"):note.interrupted_at=now
	note.status="miss";misses+=1;grade_counts.miss+=1;last_grade="miss";last_points=0;combo=0;last_result="MISS · "+label+" · 0";result_at=now;result_track=int(note.track)
	judge_serial+=1;judged_lanes=note.required.duplicate()
	last_success=false;last_delta=0.
	var previous_notice=rewards.notice_serial
	_record_score(note,0);rewards.judge("miss",0,now);sync_reward(now)
	_settle_sustain(note,now)
	_emit_feedback(note,"miss",now,previous_notice)

func _emit_feedback(note: Dictionary,grade: String,now: float,previous_notice: int) -> void:
	var notice_kind=rewards.notice_kind if rewards.notice_serial!=previous_notice else ""
	var gesture=str(note.kind)
	if gesture=="hold":gesture="hold_tail"
	if gesture=="roll":gesture="roll_tail"
	var offset_ms=roundi(float(note.delta)*1000.)
	feedback.emit({
		"at":now, "lanes":note.required.duplicate(), "grade":grade,
		"gesture":gesture,
		"milestone":notice_kind,
		"offset_ms":offset_ms,
		"centered":grade=="perfect" and abs(offset_ms)<=CENTER_MS,
		"accent":bool(note.get("accent",false)), "contact_played":bool(note.get("contact_played",false)),
	})
func _grade(note: Dictionary,absolute_error: float=-1.) -> String:
	var error=absf(float(note.delta)) if absolute_error<0. else absolute_error
	var perfect_window=PERFECT
	var excellent_window=EXCELLENT
	if float(note.hold)>0.:
		perfect_window+=float(rewards.profile().get("hold_perfect",PERFECT))-PERFECT
		excellent_window+=float(rewards.profile().get("hold_excellent",EXCELLENT))-EXCELLENT
	return "perfect" if error<=perfect_window+.000001 else ("excellent" if error<=excellent_window+.000001 else "general")
func _record_score(note: Dictionary,points: int) -> void:
	if note.has("sustain_steps") or bool(note.get("scored",false)):return
	note.scored=true
	# Assign boundary notes by the END of their valid judgement, preserving the
	# full late/tail grace without changing an already active fire ratio.
	score.record(int(note.track),float(note.end)+tail_window(note),points)

static func sustain_mark_time(note: Dictionary,index: int) -> float:
	return lerpf(float(note.due),float(note.end),float(note.sustain_steps[index])/float(note.sustain_steps.back()))

func _settle_sustain(note: Dictionary,now: float) -> void:
	if not note.has("sustain_steps") or note.status=="pending":return
	var marks: Array=note.sustain_steps
	while int(note.next_mark)<marks.size():
		var i=int(note.next_mark)
		var at=sustain_mark_time(note,i)
		if now+.000001<at:return
		var points=0
		var deadline=at
		if i==0:
			points=int(note.get("head_points",0))
			deadline+=hit_window()
		elif i==marks.size()-1:
			if note.status not in ["miss","fired"]:return
			if note.status=="fired":points=POINTS[_grade(note,float(note.get("release_error",0.)))]
			deadline+=tail_window(note)
		elif note.status!="miss" and at<=float(note.get("released_at",INF))+.000001:
			points=SCORE.PERFECT_POINTS
			note.last_mark_at=at
			if note.status=="holding" and now-at<.065:
				feedback.emit({"at":now,"lanes":[int(note.track)],"grade":"","gesture":"sustain_tick","milestone":""})
		score.record(int(note.track),deadline,points)
		note.next_mark=i+1
func advance(now: float) -> Array[Dictionary]:
	var ready: Array[Dictionary]=[]
	var window=hit_window()
	for note in notes:
		if str(note.status)=="holding" and now+.000001>=float(note.end):
			if held(int(note.track)):note.status="armed"
			else:_fail(note,"长按中断",now)
		if str(note.status)=="armed" and now+.000001>=float(note.end):
			note.status="fired";hits+=1;combo+=1;best_combo=maxi(best_combo,combo)
			last_grade=_grade(note)
			last_points=POINTS[last_grade]
			last_result={"perfect":"PERFECT 完美","excellent":"EXCELLENT 优秀","general":"GOOD 一般"}[last_grade]+" +"+str(last_points)
			grade_counts[last_grade]+=1
			if last_grade=="perfect":perfects+=1
			var previous_notice=rewards.notice_serial
			_record_score(note,last_points);rewards.judge(last_grade,combo,now)
			judge_serial+=1;judged_lanes=note.required.duplicate()
			last_success=true;last_delta=float(note.delta)
			result_at=now;result_track=int(note.track)
			_emit_feedback(note,last_grade,now,previous_notice)
		elif str(note.status)=="pending" and now>float(note.due)+window+.000001:_fail(note,"漏按",now)
		elif str(note.status)=="rolling" and now>float(note.end)+window+.000001:_fail(note,"连打未完成",now)
		_settle_sustain(note,now)
	sync_reward(now)
	for note in (salvos if music_chart else notes):
		if bool(note.get("emitted",false)) or now+.000001<float(note.end):continue
		note.emitted=true
		for source in note.events:
			var event: Dictionary=source.duplicate(true)
			event.charged_deadline=event.deadline;event.deadline=note.end;event.rhythm_authorized=true;event.rhythm_scored_auto=true
			event.rhythm_track=int(note.track);event.performed_at=now;event.rhythm_kind=note.kind;ready.append(event)
	if music_chart:ready.sort_custom(func(a,b):return float(a.deadline)<float(b.deadline) or (float(a.deadline)==float(b.deadline) and int(a.serial)<int(b.serial)))
	# A frame can dispatch salvos on both sides of a six-second boundary.
	# Stamp the quantity at the scheduled landing before moving to the next one.
	for event in ready:
		score.advance(float(event.deadline))
		event.rhythm_ratio=score.ratio
	score.advance(now)
	return ready
func accepts_lane(note: Dictionary,lane: int) -> bool:
	var status=str(note.status)
	if str(note.kind)=="roll":
		return (status=="pending" and lane==int(note.required[0])) or (status=="rolling" and lane==int(note.required[1]))
	return status=="pending" and lane in note.required and not note.pressed.has(lane)

func input_due(note: Dictionary) -> float:
	return float(note.end) if str(note.status)=="rolling" else float(note.due)

func press(lane: int,now: float,source: String="") -> bool:
	if lane<0 or lane>=LANES:wrong+=1;combo=0;rewards.judge("wrong",0,now);sync_reward(now);return false
	if not source.is_empty():
		if down.has(source):return false
		down[source]=lane
	var target: Dictionary={};var distance=INF
	var window=hit_window()
	var waiting_for_tail=false
	for note in notes:
		if not accepts_lane(note,lane):continue
		var due=input_due(note)
		var delta=absf(now-due)
		if delta<=window+.000001 and delta<distance:target=note;distance=delta
		elif forgiving_input and str(note.status)=="rolling" and now<due-window:waiting_for_tail=true
	var premature_tail=target.is_empty() and waiting_for_tail
	if not target.is_empty() and str(target.status)=="rolling":
		var gap=CAMPAIGN_ROLL_MIN_GAP if music_chart else ROLL_MIN_GAP
		premature_tail=now-float(target.pressed[int(target.required[0])])<gap
	if premature_tail:
		if forgiving_input:
			feedback.emit({"at":now,"lanes":[lane],"grade":"","gesture":"roll_wait","milestone":""})
		else:_fail(target,"连打第二键太早",now)
		return false
	if not target.is_empty():
		var delta=now-input_due(target)
		var kind=str(target.kind)
		if kind=="chord" and not target.pressed.is_empty():
			var first=int(target.pressed.keys()[0])
			if (not source.is_empty() and not held(first)) or now-float(target.pressed[first])>CHORD_SPREAD+.000001:
				_fail(target,"双押间隔过长",now);return false
		last_grade="";last_points=0
		target.pressed[lane]=now
		if absf(delta)>absf(float(target.delta)):target.delta=delta
		if target.pressed.size()==target.required.size():target.status="holding" if float(target.hold)>0. else "armed"
		elif kind=="roll":target.status="rolling"
		last_result="持续按住到尾端" if str(target.status)=="holding" else "已击键"
		result_at=now;result_track=lane
		if str(target.status)=="holding":
			if target.has("sustain_steps"):target.head_points=POINTS[_grade(target)]
			feedback.emit({"at":now,"lanes":target.required.duplicate(),"grade":"","gesture":"hold_head","milestone":""})
		elif str(target.status)=="rolling":
			feedback.emit({"at":now,"lanes":[lane],"grade":"","gesture":"roll_head","milestone":""})
		elif kind=="chord" and str(target.status)=="pending":
			feedback.emit({"at":now,"lanes":[lane],"grade":"","gesture":"chord_head","milestone":""})
		elif str(target.status)=="armed" and now+.000001<float(target.end):
			target.contact_played=true
			var grade=_grade(target)
			var offset_ms=roundi(float(target.delta)*1000.)
			feedback.emit({"at":now,"lanes":target.required.duplicate(),"grade":"","gesture":"early_contact","milestone":"","cue_grade":grade,"offset_ms":offset_ms,"centered":grade=="perfect" and abs(offset_ms)<=CENTER_MS,"contact_kind":kind,"accent":bool(target.get("accent",false))})
		return true
	for note in notes:
		if lane not in note.required:continue
		if str(note.status)=="holding" and now<=float(note.end)+window:
			var distance_to_hold=absf(now-float(note.due))
			if distance_to_hold<distance:target=note;distance=distance_to_hold
		if str(note.status)!="pending":continue
		var delta=absf(now-float(note.due))
		if delta<=window+.000001 and delta<distance:target=note;distance=delta
	wrong+=1
	if forgiving_input:
		if not target.is_empty() and str(target.status)=="holding":return false
		if target.is_empty():
			var playable=notes.any(func(active):
				return str(active.status) in ["pending","rolling"] and absf(now-input_due(active))<=window+.000001)
			if not playable:return false
	combo=0
	if not target.is_empty():_fail(target,"重复击键",now)
	else:last_grade="";last_result="空击 · 此键无琴块";result_at=now;result_track=lane;rewards.judge("wrong",0,now);sync_reward(now)
	return false
func release(lane: int,now: float,source: String="",allow_success: bool=true) -> void:
	down.erase(source)
	if held(lane):return
	for note in notes:
		if str(note.status)=="holding" and lane in note.required:
			if not allow_success or now<float(note.end)-tail_window(note)-.000001:_fail(note,"长按中断",now)
			else:
				note.status="armed"
				var delta=minf(0.,now-float(note.end))
				note.released_at=now
				note.release_error=absf(delta)
				if absf(delta)>absf(float(note.delta)):note.delta=delta
		elif str(note.status)=="pending" and note.pressed.has(lane):_fail(note,"双键未同时按住",now)
