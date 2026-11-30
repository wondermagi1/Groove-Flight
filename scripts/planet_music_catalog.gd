extends RefCounted
const PATH="res://audio/PLANET_MUSIC.json"
const ENDLESS_PATH="res://audio/ENDLESS_MUSIC.json"
const DEFAULT_TRACK="mercury"
static var _tracks: Dictionary={}

static func _load() -> void:
	if not _tracks.is_empty():return
	for path in [PATH,ENDLESS_PATH]:
		if not FileAccess.file_exists(path):continue
		var manifest: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
		for row in manifest.tracks:_tracks[str(row.get("planet",row.id))]=row

static func track(track_id: String=DEFAULT_TRACK) -> Dictionary:
	_load()
	return _tracks.get(track_id,_tracks[DEFAULT_TRACK])

static func track_ids() -> Array:
	_load()
	return _tracks.keys()

static func has_track(track_id: String) -> bool:
	_load()
	return _tracks.has(track_id)

static func credits() -> String:
	_load()
	var lines: PackedStringArray=[]
	for row in _tracks.values():lines.append("%s — %s · %s"%[row.title,row.artist,row.license])
	return "\n".join(lines)

static func playback_gain_db(planet: String) -> float:
	var row=track(planet)
	return minf(-22.-float(row.integrated_lufs),-3.-float(row.true_peak_dbtp))
