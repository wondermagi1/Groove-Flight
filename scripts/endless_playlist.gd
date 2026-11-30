extends RefCounted
const MUSIC=preload("res://scripts/planet_music_catalog.gd")
const CHART=preload("res://scripts/rhythm_chart.gd")
const LIMIT=16
var tracks: Array[String]=[]
var starts: Array[float]=[]
var duration=0.
var lookback=0.
var index=0
var cycle=0
var started=false

static func clean(value) -> Array[String]:
	var valid: Array[String]=[]
	if value is Array:
		for id in value:
			if MUSIC.has_track(str(id)):valid.append(str(id))
			if valid.size()==LIMIT:break
	return valid

func reset(value: Array) -> void:
	tracks=clean(value)
	starts.clear()
	duration=0.
	lookback=0.
	index=0
	cycle=0
	started=false
	for id in tracks:
		starts.append(duration)
		duration+=float(MUSIC.track(id).duration)
		lookback=maxf(lookback,float(CHART.data(id).max_gesture_duration))

func current() -> String:return tracks[index] if not tracks.is_empty() else MUSIC.DEFAULT_TRACK

func absolute(raw: float) -> float:
	return cycle*duration+starts[index]+clampf(raw,0.,float(MUSIC.track(current()).duration))

func advance() -> void:
	index+=1
	if index>=tracks.size():index=0;cycle+=1
	started=false

func next_cue(at: float) -> Dictionary:
	var loop=floori(maxf(0.,at)/duration)
	var local=maxf(0.,at)-loop*duration
	var track_index=0
	for i in range(1,starts.size()):
		if starts[i]>local:break
		track_index=i
	while true:
		var id=tracks[track_index]
		var track=MUSIC.track(id)
		var cue=CHART.next_cue(maxf(0.,local-starts[track_index]),id)
		if float(cue.song_due)<float(track.duration) and str(cue.id).begins_with("0:"):
			cue.id="%d/%d/%s"%[loop,track_index,cue.id]
			cue.song_due=loop*duration+starts[track_index]+float(cue.song_due)
			if not track.has("planet"):cue.authored_techniques=true
			return cue
		track_index+=1
		if track_index==tracks.size():track_index=0;loop+=1
		local=starts[track_index]
	return {}
